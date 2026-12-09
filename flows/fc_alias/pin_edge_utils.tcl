# pin_edge_utils.tcl — group pins by die edge, supporting rectilinear (irregular) dies
# Usage:
#   source pin_edge_utils.tcl
#   set groups [group_pins_by_edge]        ;# returns edge-indexed array as a dict-like list
#   get_pins_on_segment <seg_index>        ;# pins on one boundary segment
#   report_pin_edges                       ;# printable summary
#
# Verified: NO — attribute names (boundary/die_bbox, port bbox) depend on FC version.
# Check with: list_attributes -class block -application / -class port -application

# ---------- geometry helpers ----------
proc _pt_seg_dist {px py x1 y1 x2 y2} {
    # distance from point (px,py) to segment (x1,y1)-(x2,y2)
    set dx [expr {$x2-$x1}] ; set dy [expr {$y2-$y1}]
    set len2 [expr {$dx*$dx+$dy*$dy}]
    if {$len2 == 0} { return [expr {hypot($px-$x1,$py-$y1)}] }
    set t [expr {(($px-$x1)*$dx+($py-$y1)*$dy)/$len2}]
    if {$t < 0} { set t 0 } elseif {$t > 1} { set t 1 }
    return [expr {hypot($px-($x1+$t*$dx),$py-($y1+$t*$dy))}]
}

proc _seg_orientation {x1 y1 x2 y2} {
    if {$x1 == $x2} { return "vertical" }
    if {$y1 == $y2} { return "horizontal" }
    return "diagonal"
}

# ---------- boundary -> segments ----------
proc get_die_segments {} {
    # returns list of segments: {index x1 y1 x2 y2 orient label}
    # label like "left"/"right"/"bottom"/"top" for axis-aligned segs, else "diag"
    set bnd [get_attribute [current_block] boundary]
    if {$bnd eq ""} { set bnd [get_attribute [current_block] die_bbox] }
    if {$bnd eq ""} { error "no boundary/die_bbox attribute on current_block - check attr names" }
    # flatten point list: boundary formats vary by version:
    #   {{x y} {x y} ...} | {x1 y1 x2 y2 ...} | "x1,y1,x2,y2,...,flag"
    # normalize: commas -> spaces, braces stripped by llength iteration below
    set flat [string map {, " "} $bnd]
    set nums {}
    foreach tok [concat {*}$flat] {
        if {[string is double -strict $tok]} { lappend nums $tok }
    }
    # if odd count, trailing tokens are likely integer flags (not coords): drop them
    while {[llength $nums] % 2 == 1} {
        set nums [lrange $nums 0 end-1]
    }
    set pts $nums
    set n [expr {[llength $pts]/2}]
    if {$n < 2} { error "boundary has fewer than 2 points" }
    # die extents for edge labeling
    set xs {} ; set ys {}
    for {set i 0} {$i < $n} {incr i} {
        lappend xs [lindex $pts [expr {2*$i}]]
        lappend ys [lindex $pts [expr {2*$i+1}]]
    }
    set xmin [lindex $xs 0] ; set xmax [lindex $xs 0]
    set ymin [lindex $ys 0] ; set ymax [lindex $ys 0]
    foreach v $xs { if {$v < $xmin} {set xmin $v} ; if {$v > $xmax} {set xmax $v} }
    foreach v $ys { if {$v < $ymin} {set ymin $v} ; if {$v > $ymax} {set ymax $v} }
    set segs {}
    for {set i 0} {$i < $n} {incr i} {
        set j [expr {($i+1)%$n}]
        set x1 [lindex $pts [expr {2*$i}]]   ; set y1 [lindex $pts [expr {2*$i+1}]]
        set x2 [lindex $pts [expr {2*$j}]]   ; set y2 [lindex $pts [expr {2*$j+1}]]
        set ori [_seg_orientation $x1 $y1 $x2 $y2]
        set mx [expr {($x1+$x2)/2.0}] ; set my [expr {($y1+$y2)/2.0}]
        if {$ori eq "vertical"} {
            set label [expr {$mx <= ($xmin+$xmax)/2.0 ? "left" : "right"}]
        } elseif {$ori eq "horizontal"} {
            set label [expr {$my <= ($ymin+$ymax)/2.0 ? "bottom" : "top"}]
        } else {
            set label "diag"
        }
        lappend segs [list $i $x1 $y1 $x2 $y2 $ori $label]
    }
    return $segs
}

# ---------- pin -> nearest segment ----------
proc pin_segment {p segs} {
    set bb [get_attribute $p bbox]
    if {$bb eq ""} { return -1 }
    set x [expr {([lindex $bb 0 0]+[lindex $bb 1 0])/2.0}]
    set y [expr {([lindex $bb 0 1]+[lindex $bb 1 1])/2.0}]
    set best -1 ; set bestd 1e18
    foreach s $segs {
        foreach {idx x1 y1 x2 y2 ori label} $s break
        set d [_pt_seg_dist $x $y $x1 $y1 $x2 $y2]
        if {$d < $bestd} { set bestd $d ; set best $idx }
    }
    return $best
}

# cache: _pin2seg(port_name) = segment index, _segs = segment list
proc build_pin_edge_map {} {
    global _pin2seg _segs _seg2pins
    set _segs [get_die_segments]
    array unset _pin2seg  ; array unset _seg2pins
    array set _seg2pins {}
    # NOTE: [all_inputs; all_outputs] is NOT a union in Tcl - it returns only
    # the last command's result. Use get_ports * to cover inputs, outputs,
    # inout and PG pins (filter afterwards if needed).
    foreach_in_collection p [get_ports *] {
        set nm [get_object_name $p]
        set si [pin_segment $p $_segs]
        set _pin2seg($nm) $si
        lappend _seg2pins($si) $nm
    }
    puts "mapped [array size _pin2seg] pins onto [llength $_segs] segments"
}

proc get_pins_on_segment {idx} {
    global _seg2pins
    if {![info exists _seg2pins]} { build_pin_edge_map }
    if {[info exists _seg2pins($idx)]} {
        return [get_ports $_seg2pins($idx)]
    }
    return {}
}

# group by orientation label: left/right/top/bottom (merging collinear segments)
proc get_pins_by_side {side} {
    global _segs _seg2pins
    if {![info exists _segs]} { build_pin_edge_map }
    set out {}
    foreach s $_segs {
        foreach {idx x1 y1 x2 y2 ori label} $s break
        if {$label eq $side && [info exists _seg2pins($idx)]} {
            foreach nm $_seg2pins($idx) { append_to_collection out [get_ports $nm] }
        }
    }
    return $out
}

proc report_pin_edges {} {
    global _segs _seg2pins
    if {![info exists _segs]} { build_pin_edge_map }
    foreach s $_segs {
        foreach {idx x1 y1 x2 y2 ori label} $s break
        set cnt 0
        if {[info exists _seg2pins($idx)]} { set cnt [llength $_seg2pins($idx)] }
        puts [format "seg %-3d %-6s %-10s (%g,%g)-(%g,%g)  pins=%d" $idx $label $ori $x1 $y1 $x2 $y2 $cnt]
    }
}
