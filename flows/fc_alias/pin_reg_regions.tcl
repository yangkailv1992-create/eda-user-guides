# pin_reg_regions.tcl — for each die edge segment:
#   1. find registers directly connected to the pins on that segment
#      (all_fanout / all_fanin -flat -endpoints_only -only_cells)
#   2. create a region inside the core, within DIST um of the segment,
#      and constrain those registers into it
#
# Requires: pin_edge_utils.tcl sourced first (build_pin_edge_map must have run)
# Verified: NO — region/bound command names and fanout option spellings are
# version-dependent. Check: man create_bound / man create_region /
# man all_fanout / man move_bound / man create_bounds
#
# Tunables:
# region depth = PINREG_RATIO * perpendicular core dimension
# (vertical edges: ratio of core width; horizontal edges: ratio of core height)
# length along the edge always follows the pin segment's own length.
set PINREG_RATIO  0.2     ;# ~20% depth
set PINREG_DIST   {}      ;# optional absolute depth in um; overrides RATIO when set
set PINREG_PREFIX pinreg  ;# region name prefix

# ---------- helpers ----------
proc _in_core {x y core} {
    foreach {llx lly} [lindex $core 0] break
    foreach {urx ury} [lindex $core 1] break
    return [expr {$x >= $llx && $x <= $urx && $y >= $lly && $y <= $ury}]
}

# clamp segment into core and inset by DIST toward the die interior
# returns bbox {{llx lly} {urx ury}} for the region, or {} if empty
proc _region_bbox_for_segment {x1 y1 x2 y2 orient label core dist} {
    foreach {cllx clly} [lindex $core 0] break
    foreach {curx cury} [lindex $core 1] break
    if {$orient eq "vertical"} {
        # x fixed, y from min(y1,y2) to max(y1,y2); depth inward in x
        set xa $x1
        if {$label eq "left"} {
            set xlo $xa ; set xhi [expr {$xa + $dist}]
        } else {
            set xlo [expr {$xa - $dist}] ; set xhi $xa
        }
        set ylo [expr {min($y1,$y2)}] ; set yhi [expr {max($y1,$y2)}]
    } else {
        set ya $y1
        if {$label eq "bottom"} {
            set ylo $ya ; set yhi [expr {$ya + $dist}]
        } else {
            set ylo [expr {$ya - $dist}] ; set yhi $ya
        }
        set xlo [expr {min($x1,$x2)}] ; set xhi [expr {max($x1,$x2)}]
    }
    # clamp to core
    if {$xlo < $cllx} {set xlo $cllx} ; if {$xhi > $curx} {set xhi $curx}
    if {$ylo < $clly} {set ylo $clly} ; if {$yhi > $cury} {set yhi $cury}
    if {$xlo >= $xhi || $ylo >= $yhi} { return {} }
    return [list [list $xlo $ylo] [list $xhi $yhi]]
}

# ---------- step 1: find registers directly connected to a port ----------
# input port  -> all_fanout (data launched from outside into the die)
# output port -> all_fanin  (data captured and driven out)
# inout       -> both
proc regs_connected_to_port {port} {
    set dir [string tolower [get_attribute $port direction]]
    set regs {}
    if {$dir eq "in" || $dir eq "inout"} {
        set fo [all_fanout -from [get_object_name $port] -flat -endpoints_only -only_cells]
        foreach_in_collection c $fo { append_to_collection regs $c }
    }
    if {$dir eq "out" || $dir eq "inout"} {
        set fi [all_fanin -to [get_object_name $port] -flat -startpoints_only -only_cells]
        foreach_in_collection c $fi { append_to_collection regs $c }
    }
    # keep only real sequential cells (flip-flops / latches), drop icg/others
    set seq {}
    foreach_in_collection c $regs {
        if {[get_attribute $c is_sequential]} {
            append_to_collection seq $c
        }
    }
    return $seq
}

# ---------- step 2: per-segment region creation ----------
proc build_pin_regions {} {
    global _segs _seg2pins PINREG_DIST PINREG_RATIO PINREG_PREFIX
    if {![info exists _segs]} { build_pin_edge_map }

    set core [get_attribute [current_block] core_bbox]
    if {$core eq ""} { set core [get_attribute [current_block] die_bbox] }

    set summary {}
    foreach s $_segs {
        foreach {idx x1 y1 x2 y2 orient label} $s break
        if {![info exists _seg2pins($idx)]} continue
        if {[llength $_seg2pins($idx)] == 0} continue

        # collect registers of all pins on this segment
        set allregs {}
        foreach pn $_seg2pins($idx) {
            set p [get_ports $pn]
            if {[sizeof_collection $p] == 0} continue
            foreach_in_collection r [regs_connected_to_port $p] {
                append_to_collection allregs $r
            }
        }
        set nregs [sizeof_collection $allregs]
        if {$nregs == 0} {
            puts "seg$idx: no directly-connected registers, skip"
            continue
        }

        # region bbox: hug the segment, ratio/absolute depth, clamped into core
        foreach {cllx clly} [lindex $core 0] break
        foreach {curx cury} [lindex $core 1] break
        if {$PINREG_DIST ne ""} {
            set dist $PINREG_DIST
        } elseif {$orient eq "vertical"} {
            set dist [expr {($curx-$cllx) * $PINREG_RATIO}]
        } else {
            set dist [expr {($cury-$clly) * $PINREG_RATIO}]
        }
        set bbox [_region_bbox_for_segment $x1 $y1 $x2 $y2 $orient $label $core $dist]
        if {$bbox eq ""} {
            puts "seg$idx: region empty after core clamping, skip"
            continue
        }
        set rname "${PINREG_PREFIX}_seg${idx}"
        # remove stale region with the same name (rerun safety)
        if {[sizeof_collection [get_bounds -quiet $rname]] > 0} {
            remove_bounds [get_bounds $rname]
        }
        # create_bound = moving bound (cells pulled in during placement);
        # use create_region if your flow wants a region instead
        create_bound -name $rname -type soft -boundary $bbox $allregs
        lappend summary [list $idx $rname $nregs $bbox]
        puts [format "seg%-3d %-5s bound %-16s regs=%-5d bbox=%s" $idx $label $rname $nregs $bbox]
    }
    return $summary
}

proc report_pin_regions {} {
    foreach b [get_bounds -filter "name=~${::PINREG_PREFIX}_*"] {
        puts "[get_object_name $b] : [sizeof_collection [get_cells -of_objects $b]] cells"
    }
}

# usage:
#   source pin_edge_utils.tcl
#   source pin_reg_regions.tcl
#   build_pin_edge_map
#   build_pin_regions
