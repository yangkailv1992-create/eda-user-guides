# group_ports.tcl — group all block ports by name for early pin placement
#
#   source group_ports.tcl
#   group_ports                         ;# print groups + write group_ports.rpt
#   group_ports -file my.rpt -detail    ;# -detail: also list every bit name
#   gp_ports E                          ;# collection of all ports of a group
#   gp_ports npu3                       ;#   (group names: see the printed report)
#   place_ports -ports ch0_xp01_tx* -start {0 1200} -dir cw -dry_run   ;# see place_ports below
#
# Bus bits a[0] .. a[31] are merged into one trunk "a[31:0]".
# Group rules (first match wins, patterns are case-insensitive, edit below):
#   1. NPU : name contains noc2npu / npu2noc -> group "npu<N>", N = first number
#            after the keyword (noc2npu_cfg3_x -> npu3 = u_npu_type3); no number
#            -> "npu_x". Place by NPU location on the chip.
#   2. DIR : *_e_* / *_w_* / *_n_* / *_s_*  -> groups E / W / N / S
#            (noc mesh east/west/north/south). Name matching several
#            directions -> first one in GP_DIR_ORDER, flagged with "(multi)".
#   3. SOC : everything else, sub-grouped: soc_clock / soc_reset / soc_dft /
#            soc_cfg / soc_other. Place where the block connects to soc top.
# PG ports (port_type power/ground) are skipped.

set GP_DIR_ORDER {E W N S}
array set GP_DIR_PATTERNS {
    E {*_e_*}
    W {*_w_*}
    N {*_n_*}
    S {*_s_*}
}
set GP_NPU_REGEXP {(noc2npu|npu2noc)\D*?(\d+)}   ;# group 2 = npu number
set GP_SOC_ORDER {soc_clock soc_reset soc_dft soc_cfg}
array set GP_SOC_PATTERNS {
    soc_clock {*clk* *clock*}
    soc_reset {*rst* *reset*}
    soc_dft   {*scan* *dft* *test* *bist* *jtag* *tck* *tms* *tdi* *tdo* *_se *_si *_so *shift*}
    soc_cfg   {*cfg* *config* *apb* *_reg_* *strap* *mode*}
}

proc _gp_attr {obj name} {
    if {[catch {set v [get_attribute -quiet $obj $name]}]} { return "" }
    return $v
}

proc _gp_match_any {name pats} {
    foreach p $pats { if {[string match -nocase $p $name]} { return 1 } }
    return 0
}

# trunk name + index string ("" for scalar): a[3] -> {a 3}, a[2][5] -> {a 2][5}
proc _gp_split_bus {name} {
    if {[regexp {^(.*?)((\[\d+\])+)$} $name -> trunk idx]} {
        return [list $trunk [string range $idx 1 end-1]]
    }
    return [list $name ""]
}

# {31 30 ... 16 7 ... 0} -> "31:16,7:0"
proc _gp_ranges {idx} {
    set idx [lsort -integer -decreasing -unique $idx]
    set out {} ; set hi [lindex $idx 0] ; set prev $hi
    foreach i [lrange $idx 1 end] {
        if {$i == $prev - 1} { set prev $i ; continue }
        lappend out [expr {$hi == $prev ? $hi : "$hi:$prev"}]
        set hi $i ; set prev $i
    }
    lappend out [expr {$hi == $prev ? $hi : "$hi:$prev"}]
    return [join $out ,]
}

proc _gp_classify {trunk} {
    global GP_NPU_REGEXP GP_DIR_ORDER GP_DIR_PATTERNS GP_SOC_ORDER GP_SOC_PATTERNS
    if {[regexp -nocase {noc2npu|npu2noc} $trunk]} {
        if {[regexp -nocase $GP_NPU_REGEXP $trunk -> kw n]} { return [list npu$n ""] }
        return [list npu_x ""]
    }
    set hit {}
    foreach d $GP_DIR_ORDER {
        if {[_gp_match_any $trunk $GP_DIR_PATTERNS($d)]} { lappend hit $d }
    }
    if {[llength $hit] == 1} { return [list [lindex $hit 0] ""] }
    if {[llength $hit] > 1}  { return [list [lindex $hit 0] "(multi: [join $hit /])"] }
    foreach g $GP_SOC_ORDER {
        if {[_gp_match_any $trunk $GP_SOC_PATTERNS($g)]} { return [list $g ""] }
    }
    return [list soc_other ""]
}

proc group_ports {args} {
    global GP_DIR_ORDER GP_SOC_ORDER _gp_members
    set file group_ports.rpt
    set detail 0
    for {set i 0} {$i < [llength $args]} {incr i} {
        switch -- [lindex $args $i] {
            -file   { set file [lindex $args [incr i]] }
            -detail { set detail 1 }
            default { error "group_ports: unknown option '[lindex $args $i]' (use -file <rpt> -detail)" }
        }
    }

    # ---- collect ports, merge bus bits into trunks
    array unset _gp_members ; array set _gp_members {}
    set trunks {} ; set npg 0 ; set nport 0
    foreach_in_collection p [get_ports -quiet *] {
        set pt [string tolower [_gp_attr $p port_type]]
        if {$pt in {power ground}} { incr npg ; continue }
        incr nport
        set name [get_object_name $p]
        lassign [_gp_split_bus $name] trunk idx
        if {![info exists bits($trunk)]} { lappend trunks $trunk ; set bits($trunk) {} ; set dirs($trunk) {} }
        lappend bits($trunk) $name
        if {$idx ne ""} { lappend idxs($trunk) $idx }
        set d [string tolower [_gp_attr $p direction]]
        if {$d ni $dirs($trunk)} { lappend dirs($trunk) $d }
    }

    # ---- classify trunks
    foreach t [lsort -dictionary $trunks] {
        lassign [_gp_classify $t] g note
        set n [llength $bits($t)]
        set disp $t
        if {[info exists idxs($t)]} {
            if {[string first "\]\[" [lindex $idxs($t) 0]] >= 0} {
                set disp "$t\[*\]\[*\]"
            } else {
                set disp "$t\[[_gp_ranges $idxs($t)]\]"
            }
        }
        lappend rows($g) [list $disp $n [join $dirs($t) /] $note $bits($t)]
        lappend _gp_members($g) {*}$bits($t)
    }

    # ---- report (screen + file)
    set npu_groups [lsort -dictionary [lsearch -all -inline [array names rows] npu*]]
    set order [concat $GP_DIR_ORDER $npu_groups $GP_SOC_ORDER soc_other]
    array set title {E "rule1 east (*_e_*)" W "rule1 west (*_w_*)" N "rule1 north (*_n_*)" S "rule1 south (*_s_*)"
        soc_clock "rule3 soc clock" soc_reset "rule3 soc reset" soc_dft "rule3 soc dft"
        soc_cfg "rule3 soc config" soc_other "rule3 soc other"}
    set lines {}
    lappend lines [format "group_ports: %d ports (%d PG skipped), %d trunks" $nport $npg [llength $trunks]]
    lappend lines [format "%-10s %8s %8s" group trunks bits]
    foreach g $order {
        if {![info exists rows($g)]} continue
        lappend lines [format "%-10s %8d %8d" $g [llength $rows($g)] [llength $_gp_members($g)]]
    }
    foreach g $order {
        if {![info exists rows($g)]} continue
        set tt [expr {[info exists title($g)] ? $title($g) : "rule2 [string map {npu {u_npu_type}} $g] (noc2npu/npu2noc)"}]
        lappend lines "" "==== $g : $tt  ([llength $rows($g)] trunks, [llength $_gp_members($g)] bits)"
        foreach r $rows($g) {
            lassign $r disp n dir note bl
            lappend lines [format "  %-60s %5d  %-8s %s" $disp $n $dir $note]
            if {$detail && $n > 1} {
                foreach b [lsort -dictionary $bl] { lappend lines "      $b" }
            }
        }
    }
    foreach l $lines { puts $l }
    if {$file ne ""} {
        set fh [open $file w]
        puts $fh [join $lines \n]
        close $fh
        puts "\ngroup_ports: report written to $file  (gp_ports <group> returns the ports)"
    }
    return [llength $trunks]
}

# all ports of one group (E W N S npu<N> npu_x soc_clock soc_reset soc_dft soc_cfg soc_other)
proc gp_ports {group} {
    global _gp_members
    if {![info exists _gp_members($group)]} {
        error "gp_ports: no group '$group' (run group_ports first; groups: [lsort [array names _gp_members]])"
    }
    return [get_ports $_gp_members($group)]
}

# =============================================================================
# place_ports — place ports matching a keyword along the die edge
#
#   source pin_edge_utils.tcl ; source group_ports.tcl
#   place_ports -ports ch0_xp01_tx* -start {0 1200} -dir cw  -dry_run   ;# plan only
#   place_ports -ports ch0_xp01_tx* -start {0 1200} -dir cw             ;# place
#   place_ports -group E -start {2027.76 100} -dir ccw                  ;# a group_ports group
#   place_ports_reset                       ;# forget slots used by earlier place_ports calls
#
# Rules:
#   - -start {x y} is snapped onto the nearest die boundary segment; ports are
#     placed from there along the boundary, clockwise (cw) or counter-clockwise
#     (ccw), continuing around corners if one edge is not enough.
#   - vertical edge   -> layers PP_LAYERS_V (default D1 D3 D5)
#     horizontal edge -> layers PP_LAYERS_H (default D2 D4 D6)
#     on every layer one port every PP_TRACK_STEP (2) tracks, i.e. one free track
#     between two ports. Slots of all layers are merged in walking order, so
#     consecutive ports go D1, D3, D5, D1, ... (same position on different layers
#     is allowed, they are different metals).
#   - ports are placed in the order of the -ports keywords (all ports of the 1st
#     keyword, then the 2nd, ...; a port matching several keywords goes with the
#     first). Inside one keyword: bus by bus (trunk name order), bits by index
#     (-msb_first to reverse), so every bus stays contiguous. A bus that has to wrap around a
#     corner is reported with a warning.
#   - slots used by OTHER ports in earlier place_ports calls of this session are
#     skipped (printed as "Note: skipped N slots"); re-running the same ports
#     reuses their own slots. place_ports_reset forgets everything.
#   - PP_CORNER_KEEPOUT um next to each corner is left empty.
# Output: <prefix>.rpt (port layer x y segment) and <prefix>_cmd.tcl (the
# commands), the cmd file is sourced unless -dry_run.
# Track pitch/offset: PP_TRACK(<layer>) {offset pitch} if set, else the tracks
# from get_tracks whose layer matches (attributes start/space), else layer
# attribute pitch with offset 0 — the source used is printed; check it before
# placing. (get_tracks has no -layer option in the user's version.)
# Requires pin_edge_utils.tcl (get_die_segments). Verified: NO.
# =============================================================================
set PP_LAYERS_V {D1 D3 D5}
set PP_LAYERS_H {D2 D4 D6}
set PP_TRACK_STEP 2
set PP_CORNER_KEEPOUT 2.0
set PP_PIN_DEPTH 0.5              ;# um, pin shape length into the die (shape mode only)
set PP_PIN_WIDTH_DEFAULT 0.05     ;# um, used when the layer min_width is unknown
# array set PP_TRACK {D1 {0.0 0.064} D3 {0.0 0.08}}   ;# optional override {offset pitch}
# placement command template, placeholders %PORT% %LAYER% %X% %Y% %BBOX%
set PP_PLACE_CMD  {set_individual_pin_constraints -ports [get_ports {%PORT%}] -allowed_layers %LAYER% -location {%X% %Y%}}
set PP_COMMIT_CMD {place_pins -self -ports $_pp_ports}
# alternative: draw the pin shape directly (then set PP_COMMIT_CMD "")
# set PP_PLACE_CMD {create_shape -shape_type rect -layer %LAYER% -boundary %BBOX% -port [get_ports {%PORT%}]}

array set _pp_used {}
array set _pp_port2key {}
proc place_ports_reset {} {
    global _pp_used _pp_port2key
    array unset _pp_used ; array set _pp_used {}
    array unset _pp_port2key ; array set _pp_port2key {}
}

proc _pp_track {layer} {
    global PP_TRACK
    if {[info exists PP_TRACK($layer)]} { return [concat $PP_TRACK($layer) "PP_TRACK override"] }
    global _pp_all_tracks
    if {![info exists _pp_all_tracks]} {
        set _pp_all_tracks ""
        catch {set _pp_all_tracks [get_tracks -quiet]}
    }
    set trs {}
    foreach_in_collection t $_pp_all_tracks {
        set ln [_gp_attr $t layer_name]
        if {$ln eq ""} {
            set lo [_gp_attr $t layer]
            if {$lo ne ""} { catch {set ln [get_object_name $lo]} }
        }
        if {$ln eq $layer} { append_to_collection trs $t }
    }
    if {[sizeof_collection $trs]} {
        set res ""
        foreach_in_collection t $trs {
            set s  [_gp_attr $t start] ; set sp [_gp_attr $t space]
            if {[string is double -strict $s] && [string is double -strict $sp] && $sp > 0} {
                set src "get_tracks start/space"
                if {[sizeof_collection $trs] > 1} { append src " (first of [sizeof_collection $trs] track sets)" }
                set res [list $s $sp $src]
                break
            }
        }
        if {$res ne ""} { return $res }
    }
    set lo ""
    catch {set lo [get_layers -quiet $layer]}
    if {$lo ne ""} {
        set p [_gp_attr $lo pitch]
        if {[string is double -strict $p] && $p > 0} {
            return [list 0.0 $p "layer pitch, offset assumed 0 -- check list_attributes -application -class track or set PP_TRACK($layer)"]
        }
    }
    error "place_ports: no track info for layer $layer (set PP_TRACK($layer) {offset pitch})"
}

proc _pp_width {layer} {
    global PP_PIN_WIDTH_DEFAULT
    set w ""
    catch {set w [_gp_attr [get_layers -quiet $layer] min_width]}
    if {[string is double -strict $w] && $w > 0} { return $w }
    return $PP_PIN_WIDTH_DEFAULT
}

# slots on one segment walked from u_from to u_to: list of {u layer}
proc _pp_seg_slots {ori fixed u_from u_to layers} {
    global PP_TRACK_STEP PP_CORNER_KEEPOUT _pp_used _pp_trk _pp_cur _pp_skipped
    set sgn [expr {$u_to >= $u_from ? 1 : -1}]
    set lo [expr {min($u_from, $u_to)}] ; set hi [expr {max($u_from, $u_to)}]
    set slots {}
    set li 0
    foreach L $layers {
        lassign $_pp_trk($L) off pitch
        set step [expr {$pitch * $PP_TRACK_STEP}]
        if {$sgn > 0} { set k [expr {int(ceil(($lo - $off) / $pitch - 1e-6))}] } \
        else          { set k [expr {int(floor(($hi - $off) / $pitch + 1e-6))}] }
        set u [expr {$off + $k * $pitch}]
        while {$u >= $lo - 1e-6 && $u <= $hi + 1e-6} {
            set key "$L,$ori,[format %.4f $fixed],[format %.4f $u]"
            if {![info exists _pp_used($key)] || [info exists _pp_cur($_pp_used($key))]} {
                lappend slots [list $u $li $L $key]
            } else {
                incr _pp_skipped
            }
            set u [expr {$u + $sgn * $step}]
        }
        incr li
    }
    if {$sgn > 0} { return [lsort -real -index 0 [lsort -integer -index 1 $slots]] }
    return [lsort -real -decreasing -index 0 [lsort -integer -index 1 $slots]]
}

proc place_ports {args} {
    global PP_LAYERS_V PP_LAYERS_H PP_CORNER_KEEPOUT PP_PIN_DEPTH PP_PLACE_CMD PP_COMMIT_CMD _pp_used _pp_trk _gp_members _pp_all_tracks _pp_cur _pp_skipped _pp_port2key
    unset -nocomplain _pp_all_tracks
    array unset _pp_cur
    set _pp_skipped 0
    set pat "" ; set grp "" ; set start "" ; set dir "" ; set dry 0 ; set msb 0 ; set prefix place_ports
    for {set i 0} {$i < [llength $args]} {incr i} {
        set a [lindex $args $i]
        switch -- $a {
            -ports     { set pat    [lindex $args [incr i]] }
            -group     { set grp    [lindex $args [incr i]] }
            -start     { set start  [lindex $args [incr i]] }
            -dir       { set dir    [string tolower [lindex $args [incr i]]] }
            -file      { set prefix [lindex $args [incr i]] }
            -dry_run   { set dry 1 }
            -msb_first { set msb 1 }
            default    { error "place_ports: unknown option '$a'" }
        }
    }
    if {($pat eq "") == ($grp eq "")} { error "place_ports: give one of -ports <keyword> or -group <group_ports group>" }
    if {[llength $start] != 2} { error "place_ports: -start {x y} required" }
    if {$dir ni {cw ccw}} { error "place_ports: -dir cw|ccw required" }
    if {![llength [info commands get_die_segments]]} { error "place_ports: source pin_edge_utils.tcl first" }

    # ---- ports: keyword by keyword in the given order, inside a keyword bus by bus
    if {$grp ne ""} { set kws [list $grp] } else { set kws $pat }
    set order {} ; set trunks {} ; set nkw 0
    array unset seen
    foreach kw $kws {
        incr nkw
        if {$grp ne ""} { set ports [gp_ports $grp] } else { set ports [get_ports -quiet $kw] }
        set kt {} ; array unset bits
        set cnt 0
        foreach_in_collection p $ports {
            if {[string tolower [_gp_attr $p port_type]] in {power ground}} continue
            set nm [get_object_name $p]
            if {[info exists seen($nm)]} continue
            set seen($nm) $nkw
            incr cnt
            lassign [_gp_split_bus $nm] t idx
            if {![info exists bits($t)]} { lappend kt $t ; set bits($t) {} }
            lappend bits($t) [list $nm [lindex [split $idx "\]\["] 0]]
        }
        if {!$cnt} { puts "  Warning: keyword $nkw '$kw' matches no (new) port" ; continue }
        puts [format "  keyword %d %-30s %6d ports %4d buses/scalars" $nkw $kw $cnt [llength $kt]]
        foreach t [lsort -dictionary $kt] {
            set l [lsort -dictionary -index 0 $bits($t)]
            if {[string is integer -strict [lindex $l 0 1]]} {
                set l [lsort -integer -index 1 $l]
            }
            if {$msb} { set l [lreverse $l] }
            foreach b $l { lappend order [list [lindex $b 0] $t] }
            if {$t ni $trunks} { lappend trunks $t }
        }
    }
    if {![llength $order]} { error "place_ports: no port matches '$pat$grp'" }
    set n [llength $order]
    # slots held by these same ports (re-running a command) are free again
    foreach o $order { set _pp_cur([lindex $o 0]) 1 }

    # ---- boundary walk
    set segs {}
    foreach s [get_die_segments] { if {[lindex $s 5] ne "diagonal"} { lappend segs $s } }
    set area 0.0
    foreach s $segs { lassign $s - x1 y1 x2 y2 ; set area [expr {$area + $x1*$y2 - $x2*$y1}] }
    set fwd [expr {($area > 0) == ($dir eq "ccw")}]
    lassign $start sx sy
    set best -1 ; set bd 1e18
    for {set k 0} {$k < [llength $segs]} {incr k} {
        lassign [lindex $segs $k] - x1 y1 x2 y2
        set d [_pt_seg_dist $sx $sy $x1 $y1 $x2 $y2]
        if {$d < $bd} { set bd $d ; set best $k }
    }
    set ns [llength $segs]
    foreach L [lsort -unique [concat $PP_LAYERS_V $PP_LAYERS_H]] {
        set _pp_trk($L) [_pp_track $L]
        puts [format "  track %-4s offset=%-10s pitch=%-8s (%s)" $L {*}$_pp_trk($L)]
    }

    set slots {}
    for {set c 0} {$c <= $ns && [llength $slots] < $n} {incr c} {
        set k [expr {($best + ($fwd ? $c : -$c) + $ns) % $ns}]
        lassign [lindex $segs $k] sid x1 y1 x2 y2 ori label
        if {!$fwd} { lassign [list $x2 $y2 $x1 $y1] x1 y1 x2 y2 }
        if {$ori eq "vertical"} {
            set fixed $x1 ; set ua $y1 ; set ub $y2 ; set layers $PP_LAYERS_V ; set us $sy
        } else {
            set fixed $y1 ; set ua $x1 ; set ub $x2 ; set layers $PP_LAYERS_H ; set us $sx
        }
        set sg [expr {$ub >= $ua ? 1 : -1}]
        set ua2 [expr {$ua + $sg * $PP_CORNER_KEEPOUT}] ; set ub2 [expr {$ub - $sg * $PP_CORNER_KEEPOUT}]
        if {$c == 0} {
            set ua2 [expr {$sg > 0 ? max($ua2, $us) : min($ua2, $us)}]
            puts [format "  start {%s %s} -> seg%s (%s) at %s=%.4f, walking %s" $sx $sy $sid $label \
                [expr {$ori eq "vertical" ? "y" : "x"}] $ua2 $dir]
        }
        if {($ub2 - $ua2) * $sg < 0} continue
        # inward normal: interior is left of the walking direction for ccw walks
        set dxn [expr {$x2 - $x1}] ; set dyn [expr {$y2 - $y1}]
        set len [expr {hypot($dxn, $dyn)}]
        set lw [expr {($dir eq "ccw") ? 1 : -1}]
        set nx [expr {-$lw * $dyn / $len}] ; set ny [expr {$lw * $dxn / $len}]
        foreach s [_pp_seg_slots $ori $fixed $ua2 $ub2 $layers] {
            lappend slots [list {*}$s $sid $ori $fixed $nx $ny]
        }
    }
    if {[llength $slots] < $n} {
        error "place_ports: $n ports but only [llength $slots] free slots around the whole boundary"
    }

    # ---- assign + write files
    set rpt {} ; set cmds {} ; set names {}
    lappend rpt [format "# place_ports %s  start={%s} dir=%s  %d ports" $pat$grp $start $dir $n]
    lappend rpt [format "%-50s %-5s %12s %12s  %s" port layer x y seg]
    for {set i 0} {$i < $n} {incr i} {
        lassign [lindex $order $i] pn t
        lassign [lindex $slots $i] u - L key sid ori fixed nx ny
        if {$ori eq "vertical"} { set x $fixed ; set y $u } else { set x $u ; set y $fixed }
        set w [expr {[_pp_width $L] / 2.0}]
        set ex [expr {$x + $nx * $PP_PIN_DEPTH}] ; set ey [expr {$y + $ny * $PP_PIN_DEPTH}]
        if {$ori eq "vertical"} {
            set bb [list [list [expr {min($x,$ex)}] [expr {$y - $w}]] [list [expr {max($x,$ex)}] [expr {$y + $w}]]]
        } else {
            set bb [list [list [expr {$x - $w}] [expr {min($y,$ey)}]] [list [expr {$x + $w}] [expr {max($y,$ey)}]]]
        }
        set xs [format %.4f $x] ; set ys [format %.4f $y]
        lappend rpt [format "%-50s %-5s %12s %12s  seg%s" $pn $L $xs $ys $sid]
        lappend cmds [string map [list %PORT% $pn %LAYER% $L %X% $xs %Y% $ys %BBOX% [list $bb]] $PP_PLACE_CMD]
        lappend names $pn
        lappend tsegs($t) $sid
        if {!$dry} {
            if {[info exists _pp_port2key($pn)] && [info exists _pp_used($_pp_port2key($pn))] \
                    && $_pp_used($_pp_port2key($pn)) eq $pn} { unset _pp_used($_pp_port2key($pn)) }
            set _pp_used($key) $pn
            set _pp_port2key($pn) $key
        }
    }
    foreach t [lsort -dictionary $trunks] {
        set u [lsort -unique $tsegs($t)]
        if {[llength $u] > 1} { puts "  Warning: bus $t wraps around a corner: segments [join $u {, }]" }
    }
    if {$PP_COMMIT_CMD ne ""} {
        lappend cmds "set _pp_ports \[get_ports {$names}\]" $PP_COMMIT_CMD
    }
    set fh [open $prefix.rpt w] ; puts $fh [join $rpt \n] ; close $fh
    set fh [open ${prefix}_cmd.tcl w] ; puts $fh [join $cmds \n] ; close $fh
    lassign [lindex $slots 0] - - L0 - s0
    lassign [lindex $slots [expr {$n - 1}]] - - L1 - s1
    puts [format "place_ports: %d ports (%d buses/scalars) -> %s.rpt, %s_cmd.tcl" $n [llength $trunks] $prefix $prefix]
    if {$_pp_skipped} {
        puts "  Note: skipped $_pp_skipped slots already used by other ports in earlier place_ports calls (place_ports_reset to clear)"
    }
    foreach r [lrange $rpt 2 3] { puts "  first: $r" }
    puts "  last : [lindex $rpt end]"
    if {$dry} {
        puts "  -dry_run: nothing placed; check the rpt, then rerun without -dry_run"
    } else {
        uplevel #0 [list source ${prefix}_cmd.tcl]
    }
    return $n
}

if {[llength [info commands define_proc_attributes]]} {
    define_proc_attributes place_ports \
        -info "Place keyword-matched ports along the die edge from a start point (cw/ccw), every 2nd track, buses contiguous" \
        -define_args {
            {-ports     "port name keyword, e.g. ch0_xp01_tx*"        "pattern" string  optional}
            {-group     "a group_ports group instead, e.g. E npu3"    "group"   string  optional}
            {-start     "location {x y} of the first port"            "xy"      list    required}
            {-dir       "walking direction along the edge"            "dir"     one_of_string {required value_help {values {cw ccw}}}}
            {-file      "output prefix for .rpt/_cmd.tcl (default place_ports)" "prefix" string optional}
            {-dry_run   "only write the rpt/cmd files, place nothing" ""        boolean optional}
            {-msb_first "place bus bits from the highest index"       ""        boolean optional}
        }
    define_proc_attributes place_ports_reset -info "Forget the slots used by earlier place_ports calls"
    define_proc_attributes group_ports \
        -info "Group all ports by name rules (E/W/N/S, npu<N>, soc_*), buses merged to trunks" \
        -define_args {
            {-file   "report file (default group_ports.rpt)" "file" string  optional}
            {-detail "also list every bus bit"                ""     boolean optional}
        }
}
