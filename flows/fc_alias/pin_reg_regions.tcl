# pin_reg_regions.tcl — for each die edge segment:
#   1. find registers directly connected to the DATA pins on that segment
#      (clock ports are excluded, see _collect_clock_ports)
#      (all_fanout / all_fanin -flat -endpoints_only -only_cells)
#   2. create a soft bound inside the core near the segment and constrain
#      those registers into it
#
# Geometry rules (per user request, 2026-12-10):
#   - along-edge length follows the PIN DISTRIBUTION SPAN on that segment
#     (not the full segment length), so port -> first-register wires stay short
#   - depth into the core is NOT fixed: it is derived so that
#     sum(register area) / region area ~= PINREG_DENSITY (default 30%)
#   - depth is clamped to [PINREG_DEPTH_MIN, PINREG_DEPTH_MAX]
#   - the band starts PINREG_INSET um inside the core from the edge
#
# Requires: pin_edge_utils.tcl sourced first (build_pin_edge_map must have run)
# Verified: create_bound syntax confirmed against the user's version
#           (trailing [cell_and_port_and_group_list] OK, no -utilization option)
#
set PINREG_INSET     100.0  ;# um: gap between edge and region start (default of -region_pin_dis)
set PINREG_DENSITY   0.3    ;# target utilization inside the region (default of -density)
set PINREG_DEPTH_MIN 20.0   ;# um: never thinner than this
set PINREG_DEPTH_MAX 500.0  ;# um: never thicker than this
set PINREG_MARGIN    20.0   ;# um: margin beyond the pin span at both ends
set PINREG_TRIM      0.05   ;# fraction of outlier pins trimmed at each end of
                            ;# the span (5%): a few scattered pins no longer
                            ;# stretch the region across the whole edge
set PINREG_PREFIX pinreg    ;# region name prefix
set PINREG_ICG_REF_PATTERNS  {*CKGT* *ICG* *CKLNQ* *CKLHQ* *CLKGATE*} ;# lib cell (ref_name)
                            ;# patterns treated as ICG -> never bounded (adjust to your lib)
set PINREG_SYNC_REF_PATTERNS {*SYNC*}  ;# lib cell patterns treated as synchronizer cells
set PINREG_SYNC_NAME_PATTERNS {}       ;# optional instance name patterns, e.g. {*sync_reg* *_meta_reg*}
set PINREG_RPT_DIR .        ;# where the pinreg_*.rpt detail reports are written
set PINREG_EXCLUDE_PORTS {} ;# extra port name patterns to skip (e.g. {*clk* *CLK*}),
                            ;# for clock ports not defined by create_clock in this mode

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

# center coordinate of a port along the axis parallel to its edge:
# vertical edges  -> the pin's y ; horizontal edges -> the pin's x
proc _pin_edge_coord {p orient} {
    set bb [get_attribute $p bbox]
    if {$bb eq ""} { return {} }
    if {$orient eq "vertical"} {
        return [expr {([lindex $bb 0 1]+[lindex $bb 1 1])/2.0}]
    }
    return [expr {([lindex $bb 0 0]+[lindex $bb 1 0])/2.0}]
}

# total area of a collection of cells (um^2); falls back to bbox w*h
proc _cells_area {cells} {
    set total 0.0
    foreach_in_collection c $cells {
        if {![catch {set a [get_attribute $c area]}] && $a ne ""} {
            set total [expr {$total + $a}]
        } elseif {![catch {set bb [get_attribute $c bbox]}] && $bb ne ""} {
            set w [expr {[lindex $bb 1 0]-[lindex $bb 0 0]}]
            set h [expr {[lindex $bb 1 1]-[lindex $bb 0 1]}]
            set total [expr {$total + $w*$h}]
        }
    }
    return $total
}

# region band bbox for a segment.
#  - perpendicular: starts INSET um inside the core, extends depth um inward
#  - parallel:      covers the pin span [ps_lo, ps_hi] plus margin
# returns bbox {{llx lly} {urx ury}} or {} if empty
proc _region_bbox_for_segment {x1 y1 orient label core inset depth ps_lo ps_hi} {
    foreach {cllx clly} [lindex $core 0] break
    foreach {curx cury} [lindex $core 1] break
    if {$orient eq "vertical"} {
        set xa $x1
        if {$label eq "left"} {
            set xlo [expr {$xa + $inset}] ; set xhi [expr {$xa + $inset + $depth}]
        } else {
            set xhi [expr {$xa - $inset}] ; set xlo [expr {$xa - $inset - $depth}]
        }
        set ylo $ps_lo ; set yhi $ps_hi
    } else {
        set ya $y1
        if {$label eq "bottom"} {
            set ylo [expr {$ya + $inset}] ; set yhi [expr {$ya + $inset + $depth}]
        } else {
            set yhi [expr {$ya - $inset}] ; set ylo [expr {$ya - $inset - $depth}]
        }
        set xlo $ps_lo ; set xhi $ps_hi
    }
    # clamp to core
    if {$xlo < $cllx} {set xlo $cllx} ; if {$xhi > $curx} {set xhi $curx}
    if {$ylo < $clly} {set ylo $clly} ; if {$yhi > $cury} {set yhi $cury}
    if {$xlo >= $xhi || $ylo >= $yhi} { return {} }
    return [list [list $xlo $ylo] [list $xhi $yhi]]
}

# ---------- clock port exclusion ----------
# clock ports fan out to register CK pins through the clock network; tracing them
# would drag every register of that clock into the region. Only data ports are
# traced. Clock ports = port sources of all defined clocks (create_clock /
# create_generated_clock) + PINREG_EXCLUDE_PORTS name patterns.
proc _collect_clock_ports {} {
    global _pinreg_clkports PINREG_EXCLUDE_PORTS
    array unset _pinreg_clkports
    foreach_in_collection clk [get_clocks -quiet *] {
        if {[catch {set src [get_attribute $clk sources]}] || $src eq ""} continue
        foreach_in_collection s $src {
            if {[get_attribute $s object_class] eq "port"} {
                set _pinreg_clkports([get_object_name $s]) 1
            }
        }
    }
    foreach pat $PINREG_EXCLUDE_PORTS {
        foreach_in_collection p [get_ports -quiet $pat] {
            set _pinreg_clkports([get_object_name $p]) 1
        }
    }
    set n [array size _pinreg_clkports]
    puts "pinreg: $n clock port(s) excluded from tracing: [lsort [array names _pinreg_clkports]]"
    return $n
}

proc _is_clock_port {pn} {
    global _pinreg_clkports
    return [info exists _pinreg_clkports($pn)]
}

# ---------- step 1: find registers directly connected to a port ----------
# "icg" / "sync" if the cell must not be bounded, "" otherwise
proc _excluded_reg_type {c} {
    global PINREG_ICG_REF_PATTERNS PINREG_SYNC_REF_PATTERNS PINREG_SYNC_NAME_PATTERNS
    if {![catch {set v [get_attribute -quiet $c is_integrated_clock_gating_cell]}] \
        && [string is true -strict $v]} { return icg }
    set ref ""
    catch {set ref [get_attribute $c ref_name]}
    foreach pat $PINREG_ICG_REF_PATTERNS  { if {[string match -nocase $pat $ref]} { return icg } }
    foreach pat $PINREG_SYNC_REF_PATTERNS { if {[string match -nocase $pat $ref]} { return sync } }
    set nm [get_object_name $c]
    foreach pat $PINREG_SYNC_NAME_PATTERNS { if {[string match $pat $nm]} { return sync } }
    return ""
}

# input port  -> all_fanout (data launched from outside into the die)
# output port -> all_fanin  (data captured and driven out)
# inout       -> both
# Returns the bound-able registers (FF/latch, not ICG/sync) as a list of
# {name cell_object}. Side effects (globals):
#   _pinreg_noconn(port) = "no sinks" | "no sources" | "no sinks/no sources"
#   _pinreg_excl(cell)   = icg | sync
proc regs_connected_to_port {port} {
    global _pinreg_noconn _pinreg_excl
    set pn  [get_object_name $port]
    set dir [string tolower [get_attribute $port direction]]
    set cells {}
    set nc {}
    if {$dir eq "in" || $dir eq "inout"} {
        set fo {}
        if {[catch {set fo [all_fanout -from $pn -flat -endpoints_only -only_cells]}] \
            || [sizeof_collection $fo] == 0} {
            lappend nc "no sinks"
        } else {
            foreach_in_collection c $fo { lappend cells $c }
        }
    }
    if {$dir eq "out" || $dir eq "inout"} {
        set fi {}
        if {[catch {set fi [all_fanin -to $pn -flat -startpoints_only -only_cells]}] \
            || [sizeof_collection $fi] == 0} {
            lappend nc "no sources"
        } else {
            foreach_in_collection c $fi { lappend cells $c }
        }
    }
    # inout: only "no connection" if both directions are empty
    if {[llength $nc] > 0 && [llength $cells] == 0} {
        set _pinreg_noconn($pn) [join $nc /]
        return {}
    }
    set out {}
    foreach c $cells {
        if {![string is true -strict [get_attribute $c is_sequential]]} continue
        set t [_excluded_reg_type $c]
        if {$t ne ""} { set _pinreg_excl([get_object_name $c]) $t ; continue }
        lappend out [list [get_object_name $c] $c]
    }
    return $out
}

# "reg : seg2 {portA portB} | seg3 {portC}" for a shared register
proc _shared_reg_line {rn} {
    global _pinreg_shared _pinreg_regports
    set parts {}
    foreach sg $_pinreg_shared($rn) {
        set ports {}
        if {[info exists _pinreg_regports($rn)]} {
            foreach sp $_pinreg_regports($rn) {
                if {[lindex $sp 0] == $sg} { lappend ports [lindex $sp 1] }
            }
        }
        if {[llength $ports] == 0} { set ports {?} }
        lappend parts "seg$sg \{[join [lsort -unique $ports] { }]\}"
    }
    return [format "%-50s : %s" $rn [join $parts " | "]]
}

proc _write_rpt {fname lines} {
    global PINREG_RPT_DIR
    set f [file join $PINREG_RPT_DIR $fname]
    if {[catch {set fh [open $f w]}]} { return "" }
    foreach l $lines { puts $fh $l }
    close $fh
    return $f
}

# ---------- step 2: per-segment region creation ----------
# build_pin_regions -all | -segment {i j ...} [-region_pin_dis um] [-density ratio]
#   -all             : create a region for every segment that has pins
#   -segment {1 2 3} : only the listed segment indices (see report_pin_ranges)
#   -region_pin_dis  : distance from the pin edge to the region start, um
#                      (default PINREG_INSET)
#   -density         : target register density inside the region, 0..1
#                      (default PINREG_DENSITY)
proc _build_pin_regions_usage {} {
    return "usage: build_pin_regions -all | -segment {i j ...} \[-region_pin_dis um\] \[-density 0..1\]"
}

proc build_pin_regions {args} {
    global _segs _seg2pins PINREG_INSET PINREG_DENSITY PINREG_DEPTH_MIN PINREG_DEPTH_MAX PINREG_MARGIN PINREG_PREFIX

    # ---- argument parsing ----
    set use_all 0
    set seg_sel {}
    set inset   $PINREG_INSET
    set density $PINREG_DENSITY
    if {[llength [info commands parse_proc_arguments]]} {
        # fc_shell: options declared by define_proc_attributes (Tab-completable)
        parse_proc_arguments -args $args opt
        if {[info exists opt(-all)]}            { set use_all $opt(-all) }
        if {[info exists opt(-segment)]}        { set seg_sel $opt(-segment) }
        if {[info exists opt(-region_pin_dis)]} { set inset   $opt(-region_pin_dis) }
        if {[info exists opt(-density)]}        { set density $opt(-density) }
    } else {
        # plain tclsh fallback (offline testing)
        set n [llength $args]
        for {set i 0} {$i < $n} {incr i} {
            set a [lindex $args $i]
            switch -- $a {
                -all            { set use_all 1 }
                -segment        { set seg_sel [lindex $args [incr i]] }
                -region_pin_dis { set inset   [lindex $args [incr i]] }
                -density        { set density [lindex $args [incr i]] }
                default         { error "unknown option '$a'\n[_build_pin_regions_usage]" }
            }
        }
    }
    if {$use_all && [llength $seg_sel] > 0} {
        error "-all and -segment are mutually exclusive\n[_build_pin_regions_usage]"
    }
    if {!$use_all && [llength $seg_sel] == 0} {
        error "specify -all or -segment {i j ...}\n[_build_pin_regions_usage]"
    }
    if {![string is double -strict $inset] || $inset < 0} {
        error "-region_pin_dis must be a number >= 0, got '$inset'"
    }
    if {![string is double -strict $density] || $density <= 0 || $density > 1} {
        error "-density must be in (0,1], got '$density'"
    }
    foreach k $seg_sel {
        if {![string is integer -strict $k]} { error "-segment index '$k' is not an integer" }
    }

    if {![info exists _segs]} { build_pin_edge_map }
    if {!$use_all} {
        set valid {}
        foreach s $_segs { lappend valid [lindex $s 0] }
        foreach k $seg_sel {
            if {[lsearch -exact $valid $k] < 0} { error "segment $k does not exist (valid: $valid)" }
        }
    }
    puts [format "build_pin_regions: segments=%s region_pin_dis=%g density=%g" \
        [expr {$use_all ? "all" : $seg_sel}] $inset $density]

    # core_bbox/die_bbox are not block attributes in this FC version;
    # derive the extents from the die boundary instead
    set core [_bbox_from_boundary]
    _collect_clock_ports

    global _pinreg_noconn _pinreg_excl _pinreg_owner _pinreg_shared _pinreg_regports
    array unset _pinreg_noconn ; array unset _pinreg_excl
    # _pinreg_regports(reg) = {{seg port} ...}: which ports of which segments
    # reach the reg. Entries of segments processed in this run are refreshed.
    if {![info exists _pinreg_regports] || $use_all} {
        array unset _pinreg_regports ; array set _pinreg_regports {}
    } else {
        foreach rn [array names _pinreg_regports] {
            set keep {}
            foreach sp $_pinreg_regports($rn) {
                if {[lsearch -exact $seg_sel [lindex $sp 0]] < 0} { lappend keep $sp }
            }
            if {[llength $keep]} { set _pinreg_regports($rn) $keep } else { unset _pinreg_regports($rn) }
        }
    }
    if {![info exists _pinreg_owner]}  { array set _pinreg_owner {} }
    if {![info exists _pinreg_shared]} { array set _pinreg_shared {} }
    # -all is a full rebuild: forget shared-reg decisions of earlier runs
    if {$use_all} { array unset _pinreg_shared ; array set _pinreg_shared {} }

    # ===== pass 1: per segment, pin span + bound-able registers =====
    set run_segs {}
    foreach s $_segs {
        foreach {idx x1 y1 x2 y2 orient label} $s break
        if {!$use_all && [lsearch -exact $seg_sel $idx] < 0} continue
        if {![info exists _seg2pins($idx)]} continue
        if {[llength $_seg2pins($idx)] == 0} continue

        # pin distribution span along the edge axis.
        # use percentile trimming instead of raw min/max: a few outlier pins
        # scattered far from the main cluster must not stretch the region
        # into a thin full-edge strip
        global PINREG_TRIM
        set coords {}
        foreach pn $_seg2pins($idx) {
            if {[_is_clock_port $pn]} continue
            set p [get_ports -quiet $pn]
            if {[sizeof_collection $p] == 0} continue
            set c [_pin_edge_coord $p $orient]
            if {$c eq ""} continue
            lappend coords $c
        }
        if {[llength $coords] == 0} {
            puts "seg$idx: no placed pins found, skip"
            continue
        }
        set coords [lsort -real $coords]
        set n [llength $coords]
        set lo_i [expr {int(floor($n * $PINREG_TRIM))}]
        set hi_i [expr {$n - 1 - $lo_i}]
        if {$hi_i < $lo_i} {set hi_i $lo_i}
        set ps_lo [lindex $coords $lo_i]
        set ps_hi [lindex $coords $hi_i]
        set raw_lo [lindex $coords 0] ; set raw_hi [lindex $coords end]
        if {$raw_lo < $ps_lo || $raw_hi > $ps_hi} {
            puts [format "seg%d: span trimmed %.1f..%.1f -> %.1f..%.1f (trimmed %d pins at each end)" \
                $idx $raw_lo $raw_hi $ps_lo $ps_hi $lo_i]
        }
        set span($idx) [list [expr {$ps_lo - $PINREG_MARGIN}] [expr {$ps_hi + $PINREG_MARGIN}]]
        set geo($idx)  [list $x1 $y1 $orient $label]

        # registers of all data pins on this segment (unique per segment)
        set regs($idx) {}
        set nc_cnt 0
        foreach pn $_seg2pins($idx) {
            if {[_is_clock_port $pn]} continue
            set p [get_ports -quiet $pn]
            if {[sizeof_collection $p] == 0} continue
            foreach r [regs_connected_to_port $p] {
                foreach {rn robj} $r break
                lappend _pinreg_regports($rn) [list $idx $pn]
                if {[info exists seen($idx,$rn)]} continue
                set seen($idx,$rn) 1
                set cellobj($rn) $robj
                lappend regs($idx) $rn
            }
            if {[info exists _pinreg_noconn($pn)]} {
                puts [format "seg%-3d port %-40s : %s (ignored)" $idx $pn $_pinreg_noconn($pn)]
                incr nc_cnt
            }
        }
        set noconn_cnt($idx) $nc_cnt
        lappend run_segs $idx
        # this segment's bound is rebuilt: drop its old ownership records
        foreach rn [array names _pinreg_owner] {
            if {$_pinreg_owner($rn) == $idx} { unset _pinreg_owner($rn) }
        }
    }

    # ===== shared registers: talk to pins of more than one segment =====
    # -> removed from every pinreg bound and left unconstrained
    foreach idx $run_segs {
        foreach rn $regs($idx) { lappend reg_segs($rn) $idx }
    }
    set shared_lines {}
    foreach rn [array names reg_segs] {
        set segs $reg_segs($rn)
        # owned by a bound from an earlier run (segment not rebuilt now)
        if {[info exists _pinreg_owner($rn)]} {
            set old $_pinreg_owner($rn)
            lappend segs $old
            set ob [get_bounds -quiet "${PINREG_PREFIX}_seg${old}"]
            if {[sizeof_collection $ob] > 0} {
                if {[catch {remove_from_bound $ob $cellobj($rn)} err]} {
                    puts "Warning: remove_from_bound failed for $rn from seg$old: $err"
                }
            }
            unset _pinreg_owner($rn)
        }
        if {[llength $segs] > 1 || [info exists _pinreg_shared($rn)]} {
            if {[info exists _pinreg_shared($rn)]} {
                set segs [lsort -unique -integer [concat $segs $_pinreg_shared($rn)]]
            }
            set _pinreg_shared($rn) [lsort -unique -integer $segs]
            lappend shared_lines [_shared_reg_line $rn]
        }
    }
    if {[llength $shared_lines]} {
        puts "shared registers (pins on more than one segment -> no bound):"
        foreach l [lsort $shared_lines] { puts "  $l" }
    }

    # ===== pass 2: create bounds =====
    set summary {}
    foreach idx $run_segs {
        foreach {x1 y1 orient label} $geo($idx) break
        foreach {ps_lo ps_hi} $span($idx) break
        set allregs {}
        set names {}
        set nshared 0
        foreach rn $regs($idx) {
            if {[info exists _pinreg_shared($rn)]} { incr nshared ; continue }
            append_to_collection allregs $cellobj($rn)
            lappend names $rn
        }
        set nregs [llength $names]
        set rname "${PINREG_PREFIX}_seg${idx}"
        # remove stale region with the same name (rerun safety)
        if {[sizeof_collection [get_bounds -quiet $rname]] > 0} {
            remove_bounds [get_bounds $rname]
        }
        if {$nregs == 0} {
            puts "seg$idx: no bound-able registers (shared=$nshared no_conn_ports=$noconn_cnt($idx)), skip"
            continue
        }

        # depth derived from target density:
        #   region_area = length * depth ; total_cell_area / region_area = density
        #   => depth = total_cell_area / (length * density)
        set length [expr {$ps_hi - $ps_lo}]
        set cellarea [_cells_area $allregs]
        if {$length > 0 && $cellarea > 0} {
            set depth [expr {$cellarea / ($length * $density)}]
        } else {
            set depth $PINREG_DEPTH_MIN
        }
        if {$depth < $PINREG_DEPTH_MIN} {set depth $PINREG_DEPTH_MIN}
        if {$depth > $PINREG_DEPTH_MAX} {set depth $PINREG_DEPTH_MAX}

        set bbox [_region_bbox_for_segment $x1 $y1 $orient $label $core $inset $depth $ps_lo $ps_hi]
        if {$bbox eq ""} {
            puts "seg$idx: region empty after core clamping, skip"
            continue
        }
        # verified on user's FC version via create_bound -help:
        #   - trailing [cell_and_port_and_group_list] IS supported
        #   - there is NO -utilization option; density is inherent in the
        #     depth sizing above (region area ~ cell area / density)
        create_bound -name $rname -type soft -boundary $bbox $allregs
        foreach rn $names { set _pinreg_owner($rn) $idx }
        lappend summary [list $idx $rname $nregs $bbox]
        puts [format "seg%-3d %-6s bound %-16s regs=%-6d shared_out=%-5d depth=%.1f len=%.1f bbox=%s" \
            $idx $label $rname $nregs $nshared $depth $length $bbox]
    }

    # ===== summary + detail reports =====
    set nc_lines {}
    foreach pn [lsort [array names _pinreg_noconn]] {
        lappend nc_lines [format "%-50s %s" $pn $_pinreg_noconn($pn)]
    }
    set ex_lines {}
    set n_icg 0 ; set n_sync 0
    foreach cn [lsort [array names _pinreg_excl]] {
        lappend ex_lines [format "%-60s %s" $cn $_pinreg_excl($cn)]
        if {$_pinreg_excl($cn) eq "icg"} {incr n_icg} else {incr n_sync}
    }
    set f1 [_write_rpt pinreg_noconn_ports.rpt $nc_lines]
    set f2 [_write_rpt pinreg_excluded_cells.rpt $ex_lines]
    set f3 [_write_rpt pinreg_shared_regs.rpt [lsort $shared_lines]]
    puts [format "pinreg summary: no-sink/no-source ports=%d  icg excluded=%d  sync excluded=%d  shared regs (no bound)=%d" \
        [llength $nc_lines] $n_icg $n_sync [llength $shared_lines]]
    puts "pinreg reports: $f1 $f2 $f3"
    return $summary
}

# Synopsys-style option declaration: enables Tab completion of -all/-segment/
# -region_pin_dis/-density and "help -verbose build_pin_regions" in fc_shell.
# -all/-segment exclusivity and value ranges are checked inside the proc.
if {[llength [info commands define_proc_attributes]]} {
    define_proc_attributes build_pin_regions \
        -info "Create soft bounds for registers directly connected to pins of die edge segments" \
        -define_args {
            {-all            "create regions on all segments that have pins" ""         boolean optional}
            {-segment        "segment indices to process, e.g. {1 2 3}"     "seg_list" list    optional}
            {-region_pin_dis "distance from pin edge to region start (um)"  "um"       float   optional}
            {-density        "target register density in region (0..1]"     "ratio"    float   optional}
        }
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
#   build_pin_regions -all -region_pin_dis 100 -density 0.3
#   build_pin_regions -segment {2 3 7} -region_pin_dis 100 -density 0.3
