# group_ports.tcl — group all block ports by name for early pin placement
#
#   source group_ports.tcl
#   group_ports                         ;# print groups + write group_ports.rpt
#   group_ports -file my.rpt -detail    ;# -detail: also list every bit name
#   gp_ports E                          ;# collection of all ports of a group
#   gp_ports npu3                       ;#   (group names: see the printed report)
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
