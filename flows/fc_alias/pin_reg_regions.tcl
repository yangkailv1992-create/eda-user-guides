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
# Region geometry: the band is offset PINREG_INSET um into the core from the
# edge, extends PINREG_DEPTH um further inward; its length always follows the
# pin segment's own length/width. Cells are constrained at PINREG_DENSITY
# utilization inside the region.
set PINREG_INSET   100.0  ;# um: gap between edge and region start
set PINREG_DEPTH   100.0  ;# um: region thickness beyond the inset
set PINREG_DENSITY 0.2    ;# 20% utilization target for the bound
set PINREG_PREFIX pinreg  ;# region name prefix

# ---------- helpers ----------
proc _in_core {x y core} {
    foreach {llx lly} [lindex $core 0] break
    foreach {urx ury} [lindex $core 1] break
    return [expr {$x >= $llx && $x <= $urx && $y >= $lly && $y <= $ury}]
}

# bounding box {{llx lly} {urx ury}} derived from the die boundary attribute
# (core_bbox/die_bbox do not exist on the block class in some FC versions)
proc _bbox_from_boundary {} {
    set bnd [get_attribute [current_block] boundary]
    if {$bnd eq ""} { error "no boundary attribute on current_block" }
    set flat [string map {, " "} $bnd]
    set nums {}
    foreach tok [concat {*}$flat] {
        if {[string is double -strict $tok]} { lappend nums $tok }
    }
    set xmin {} ; set xmax {} ; set ymin {} ; set ymax {}
    foreach {x y} $nums {
        if {$xmin eq "" || $x < $xmin} {set xmin $x}
        if {$xmax eq "" || $x > $xmax} {set xmax $x}
        if {$ymin eq "" || $y < $ymin} {set ymin $y}
        if {$ymax eq "" || $y > $ymax} {set ymax $y}
    }
    return [list [list $xmin $ymin] [list $xmax $ymax]]
}

# region band: starts INSET um inside the core from the edge, extends DEPTH um
# further inward; length along the edge follows the segment. clamped to core.
# returns bbox {{llx lly} {urx ury}} for the region, or {} if empty
proc _region_bbox_for_segment {x1 y1 x2 y2 orient label core inset depth} {
    foreach {cllx clly} [lindex $core 0] break
    foreach {curx cury} [lindex $core 1] break
    if {$orient eq "vertical"} {
        set xa $x1
        if {$label eq "left"} {
            set xlo [expr {$xa + $inset}] ; set xhi [expr {$xa + $inset + $depth}]
        } else {
            set xhi [expr {$xa - $inset}] ; set xlo [expr {$xa - $inset - $depth}]
        }
        set ylo [expr {min($y1,$y2)}] ; set yhi [expr {max($y1,$y2)}]
    } else {
        set ya $y1
        if {$label eq "bottom"} {
            set ylo [expr {$ya + $inset}] ; set yhi [expr {$ya + $inset + $depth}]
        } else {
            set yhi [expr {$ya - $inset}] ; set ylo [expr {$ya - $inset - $depth}]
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
    # ports with no connected sink/source make fanout/fanin print "No Sinks"/
    # "No Sources" warnings; catch keeps the loop going and empty results skipped
    if {$dir eq "in" || $dir eq "inout"} {
        if {![catch {set fo [all_fanout -from [get_object_name $port] -flat -endpoints_only -only_cells]}]} {
            if {[info exists fo] && [sizeof_collection $fo] > 0} {
                foreach_in_collection c $fo { append_to_collection regs $c }
            }
        }
    }
    if {$dir eq "out" || $dir eq "inout"} {
        if {![catch {set fi [all_fanin -to [get_object_name $port] -flat -startpoints_only -only_cells]}]} {
            if {[info exists fi] && [sizeof_collection $fi] > 0} {
                foreach_in_collection c $fi { append_to_collection regs $c }
            }
        }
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
    global _segs _seg2pins PINREG_INSET PINREG_DEPTH PINREG_DENSITY PINREG_PREFIX
    if {![info exists _segs]} { build_pin_edge_map }

    # core_bbox/die_bbox are not block attributes in this FC version;
    # derive the extents from the die boundary instead
    set core [_bbox_from_boundary]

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

        # region bbox: band starting INSET um inside the core, DEPTH um thick,
        # length follows the segment
        set bbox [_region_bbox_for_segment $x1 $y1 $x2 $y2 $orient $label $core $PINREG_INSET $PINREG_DEPTH]
        if {$bbox eq ""} {
            puts "seg$idx: region empty after core clamping, skip"
            continue
        }
        set rname "${PINREG_PREFIX}_seg${idx}"
        # remove stale region with the same name (rerun safety)
        if {[sizeof_collection [get_bounds -quiet $rname]] > 0} {
            remove_bounds [get_bounds $rname]
        }
        # create_bound argument syntax differs across FC versions:
        # some take a trailing object collection and -utilization, some neither.
        # try the richest form first and degrade gracefully.
        if {[catch {
            create_bound -name $rname -type soft -boundary $bbox \
                -utilization $PINREG_DENSITY $allregs
        }]} {
            if {[catch {
                create_bound -name $rname -type soft -boundary $bbox $allregs
            }]} {
                # minimal form: boundary only, then try to attach cells + density
                create_bound -name $rname -type soft -boundary $bbox
                if {[catch {add_to_bound $rname $allregs} e1]} {
                    if {[catch {set_bounds -name $rname -add $allregs} e2]} {
                        puts "seg$idx: WARN bound created but cell attach failed - check 'create_bound -help'"
                        puts "  attach errors: $e1 | $e2"
                    }
                }
            }
            # density: option not supported in this version, try attribute
            catch {set_attribute [get_bounds $rname] utilization $PINREG_DENSITY}
        }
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
