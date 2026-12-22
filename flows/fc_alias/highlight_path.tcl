# highlight_path.tcl — highlight the data path and/or clock path of a timing path
#
#   source highlight_path.tcl
#   highlight_path -from A_reg -to B_reg -datapath  -gui
#   highlight_path -from A_reg -to B_reg -clockpath -gui
#   highlight_path -from A_reg -to B_reg -datapath -clockpath -gui -delay_type min
#   highlight_path -from A_reg -to B_reg -clockpath          ;# no -gui: print only
#   highlight_path -clear                                     ;# remove all highlight
#   highlight_path ... -max_net_fanout 200                    ;# override HP_NET_FANOUT_LIMIT
#   highlight_path -group {reg2reg in2reg} -max_paths 5 -datapath -gui
#                  ;# worst 5 paths of each listed path group (-max_paths default 1)
#   highlight_path ... -full_nets   ;# also highlight the whole nets (all fanout branches)
#
# By default only the cells and pins ON the path are highlighted, and a line is
# drawn from each driver pin to the next load pin of the path (GUI annotation),
# so the other fanout branches of the nets are not shown.
#
# colors: data path i uses HP_PATH_COLORS(i mod n) (path 1 = yellow);
#         launch clock = green, capture clock = blue (see HP_COLOR)
#
# How the paths are found:
#   data path   : points of [get_timing_paths ...] (same options as report_timing);
#                 nets = nets driven by the output pins on the path
#   clock path  : walk backwards from the launch / capture register clock pin,
#                 net -> driver pin -> its clock input pin -> ..., until a port or
#                 a non-ICG sequential cell (generated clock source) is reached.
#                 Only the actual tree branch is collected (no ICG enable logic).
#
# Version-sensitive (not verified on your FC): attributes points/object,
# is_clock_pin, clocks; get_pins -leaf; gui_change_highlight -collection -color.
# Check with: man get_timing_paths / list_attributes -class timing_path -application

array set HP_COLOR {data yellow launch green capture blue}
set HP_PATH_COLORS {yellow orange red purple light_blue light_green}   ;# per-path data colors
set HP_CLK_PIN_NAMES {CK CLK CP CLKIN CPN CKN GCK I A}   ;# fallback clock-pin names
set HP_MAX_LEVELS 500
# nets with more leaf pins than this are not highlighted as a whole (pre-CTS
# ideal clock net / pre-HFNS net would light up thousands of flylines);
# only the driver pin and the sink pin on this path are highlighted instead.
set HP_NET_FANOUT_LIMIT 64

proc _hp_attr {obj name} {
    if {[catch {set v [get_attribute -quiet $obj $name]}]} { return "" }
    return $v
}

proc _hp_true {v} { return [string is true -strict $v] }

# clock input pin of a cell (register, ICG, clock buffer/inverter/mux)
proc _hp_clock_in_pin {cell} {
    global HP_CLK_PIN_NAMES
    set ins {}
    foreach_in_collection p [get_pins -quiet -of_objects $cell] {
        set d [string tolower [_hp_attr $p direction]]
        if {$d eq "in" || $d eq "inout"} { lappend ins $p }
    }
    if {[llength $ins] == 0} { return "" }
    if {[llength $ins] == 1} { return [lindex $ins 0] }
    foreach p $ins { if {[_hp_true [_hp_attr $p is_clock_pin]]} { return $p } }
    foreach p $ins { if {[_hp_attr $p clocks] ne ""} { return $p } }
    foreach nm $HP_CLK_PIN_NAMES {
        foreach p $ins {
            if {[string equal -nocase $nm [_hp_attr $p name]]} { return $p }
        }
    }
    return ""
}

proc _hp_leaf_pins_of_net {net} {
    if {[catch {set r [get_pins -quiet -leaf -of_objects $net]}]} {
        set r [get_pins -quiet -of_objects $net]
    }
    return $r
}

# net is "big" when its leaf pin count exceeds the fanout limit
proc _hp_big_net {net} {
    global HP_NET_FANOUT_LIMIT
    set n [sizeof_collection [_hp_leaf_pins_of_net $net]]
    if {$n > $HP_NET_FANOUT_LIMIT} { return $n }
    return 0
}

# backward trace from a clock sink pin to the clock source.
# returns {pins cells nets hlpins bignets}
#   hlpins : driver/sink pins highlighted in place of big (ideal) nets
#   bignets: {net fanout ...} of the skipped big nets
proc _hp_trace_clock {sinkpin} {
    global HP_MAX_LEVELS
    set pins {} ; set cells {} ; set nets {} ; set hlpins {} ; set bignets {}
    append_to_collection pins $sinkpin
    set cur $sinkpin
    for {set lv 0} {$lv < $HP_MAX_LEVELS} {incr lv} {
        set net [get_nets -quiet -of_objects $cur]
        if {[sizeof_collection $net] == 0} break
        set fo [_hp_big_net $net]
        if {$fo} {
            lappend bignets [get_object_name $net] $fo
            append_to_collection hlpins $cur
        } else {
            append_to_collection nets $net
        }
        set drv ""
        foreach_in_collection p [_hp_leaf_pins_of_net $net] {
            if {[string tolower [_hp_attr $p direction]] eq "out"} { set drv $p ; break }
        }
        if {$drv eq ""} {
            # driven by a top port: clock source reached
            foreach_in_collection pt [get_ports -quiet -of_objects $net] {
                append_to_collection pins $pt
                if {$fo} { append_to_collection hlpins $pt }
            }
            break
        }
        if {$fo} { append_to_collection hlpins $drv }
        append_to_collection pins $drv
        set c [get_cells -quiet -of_objects $drv]
        append_to_collection cells $c
        # generated-clock register (divider etc.) = source of this clock
        if {[_hp_true [_hp_attr $c is_sequential]] \
            && ![_hp_true [_hp_attr $c is_integrated_clock_gating_cell]] \
            && ![_hp_true [_hp_attr $c clock_gating_integrated_cell]]} { break }
        set cin [_hp_clock_in_pin $c]
        if {$cin eq ""} break
        append_to_collection pins $cin
        set cur $cin
    }
    return [list $pins $cells $nets $hlpins $bignets]
}

proc _hp_report_bignets {side bignets} {
    global HP_NET_FANOUT_LIMIT
    foreach {n fo} $bignets {
        puts [format "   note: %s net %s has %d pins (> %d), not highlighted as a whole; only its driver/sink pins on this path" \
            $side $n $fo $HP_NET_FANOUT_LIMIT]
    }
}

# register clock pin for a path start/end pin (or the pin itself if it is a clock pin)
proc _hp_reg_clock_pin {pin} {
    if {[_hp_attr $pin object_class] eq "port"} { return "" }
    if {[_hp_true [_hp_attr $pin is_clock_pin]]} { return $pin }
    set c [get_cells -quiet -of_objects $pin]
    if {[sizeof_collection $c] == 0} { return "" }
    if {![_hp_true [_hp_attr $c is_sequential]]} { return "" }
    return [_hp_clock_in_pin $c]
}

proc _hp_print {title pins {reverse 0}} {
    puts "---- $title ([sizeof_collection $pins] pins/ports)"
    set lst {}
    foreach_in_collection p $pins { lappend lst $p }
    if {$reverse} { set lst [lreverse $lst] }
    foreach p $lst {
        set c ""
        if {[_hp_attr $p object_class] ne "port"} {
            set cc [get_cells -quiet -of_objects $p]
            if {[sizeof_collection $cc] > 0} { set c [_hp_attr $cc ref_name] }
        }
        puts [format "   %-60s %s" [get_object_name $p] $c]
    }
}

# pin/port center {x y}: pin/port bbox, else the cell bbox
proc _hp_xy {o} {
    set bb [_hp_attr $o bbox]
    if {[llength $bb] != 2} {
        set c [get_cells -quiet -of_objects $o]
        if {[sizeof_collection $c]} { set bb [_hp_attr $c bbox] }
    }
    if {[llength $bb] != 2} { return "" }
    lassign $bb ll ur
    return [list [expr {([lindex $ll 0] + [lindex $ur 0]) / 2.0}] \
                 [expr {([lindex $ll 1] + [lindex $ur 1]) / 2.0}]]
}

# driver side of a net: output pin, or input port
proc _hp_is_driver {o} {
    set d [string tolower [_hp_attr $o direction]]
    if {[_hp_attr $o object_class] eq "port"} { return [expr {$d eq "in" || $d eq "inout"}] }
    return [expr {$d eq "out" || $d eq "inout"}]
}

# draw driver -> next-load lines along an ordered (source -> sink) Tcl list of pins
set _hp_anno_warned 0
proc _hp_draw_lines {pins color} {
    global _hp_anno_warned
    if {![llength [info commands gui_add_annotation]]} {
        if {!$_hp_anno_warned} { puts "Warning: gui_add_annotation not available, path lines not drawn" ; set _hp_anno_warned 1 }
        return
    }
    set w ""
    catch {set w [gui_get_current_window -types Layout -mru]}
    set lst $pins
    for {set k 0} {$k < [llength $lst] - 1} {incr k} {
        set a [lindex $lst $k] ; set b [lindex $lst [expr {$k + 1}]]
        if {![_hp_is_driver $a]} continue
        set p1 [_hp_xy $a] ; set p2 [_hp_xy $b]
        if {$p1 eq "" || $p2 eq ""} continue
        set opt [list -type line -color $color -width 2]
        if {$w ne ""} { set opt [linsert $opt 0 -window $w] }
        if {[catch {gui_add_annotation {*}$opt -group highlight_path [list $p1 $p2]} err] \
            && [catch {gui_add_annotation {*}$opt [list $p1 $p2]} err]} {
            if {!$_hp_anno_warned} { puts "Warning: gui_add_annotation failed ($err), path lines not drawn" ; set _hp_anno_warned 1 }
            return
        }
    }
}

proc _hp_highlight {objs color} {
    if {![llength [info commands gui_change_highlight]]} {
        puts "Warning: gui_change_highlight not available (start the GUI with gui_start)"
        return
    }
    if {[sizeof_collection $objs] == 0} return
    gui_change_highlight -collection $objs -color $color
}

proc highlight_path {args} {
    global HP_COLOR HP_NET_FANOUT_LIMIT _hp_full_nets
    set fo_limit $HP_NET_FANOUT_LIMIT
    set full_nets 0
    set from "" ; set to "" ; set thr "" ; set groups ""
    set do_data 0 ; set do_clk 0 ; set gui 0 ; set clear 0
    set dtype max ; set maxp 1

    if {[llength [info commands parse_proc_arguments]]} {
        parse_proc_arguments -args $args opt
        foreach {k v} [array get opt] {
            switch -- $k {
                -from       { set from $v }
                -to         { set to $v }
                -through    { set thr $v }
                -group      { set groups $v }
                -max_paths  { set maxp $v }
                -datapath   { set do_data $v }
                -clockpath  { set do_clk $v }
                -gui        { set gui $v }
                -clear      { set clear $v }
                -delay_type { set dtype $v }
                -max_net_fanout { set fo_limit $v }
                -full_nets  { set full_nets $v }
            }
        }
    } else {
        for {set i 0} {$i < [llength $args]} {incr i} {
            set a [lindex $args $i]
            switch -- $a {
                -from       { set from [lindex $args [incr i]] }
                -to         { set to   [lindex $args [incr i]] }
                -through    { set thr  [lindex $args [incr i]] }
                -group      { set groups [lindex $args [incr i]] }
                -max_paths  { set maxp [lindex $args [incr i]] }
                -delay_type { set dtype [lindex $args [incr i]] }
                -max_net_fanout { set fo_limit [lindex $args [incr i]] }
                -datapath   { set do_data 1 }
                -clockpath  { set do_clk 1 }
                -gui        { set gui 1 }
                -clear      { set clear 1 }
                -full_nets  { set full_nets 1 }
                default     { error "highlight_path: unknown option '$a'" }
            }
        }
    }

    if {$clear} {
        if {[llength [info commands gui_change_highlight]]} {
            gui_change_highlight -remove -all_colors
        }
        if {[catch {gui_remove_annotations -group highlight_path}]} {
            catch {gui_remove_all_annotations}
        }
        return
    }
    if {$from eq "" && $to eq "" && $thr eq "" && $groups eq ""} {
        error "highlight_path: give -from/-to/-through and/or -group"
    }
    if {!$do_data && !$do_clk} { error "highlight_path: give -datapath and/or -clockpath" }
    if {$dtype ni {max min}} { error "highlight_path: -delay_type must be max or min" }
    if {![string is integer -strict $maxp] || $maxp < 1} {
        error "highlight_path: -max_paths must be a positive integer"
    }
    if {![string is integer -strict $fo_limit] || $fo_limit < 1} {
        error "highlight_path: -max_net_fanout must be a positive integer"
    }
    if {$groups ne ""} {
        set bad {}
        foreach g $groups {
            if {[llength [info commands get_path_groups]] \
                && [sizeof_collection [get_path_groups -quiet $g]] == 0} { lappend bad $g }
        }
        if {[llength $bad]} { error "highlight_path: unknown path group(s): $bad" }
    }
    set _hp_full_nets $full_nets
    set saved_limit $HP_NET_FANOUT_LIMIT
    set HP_NET_FANOUT_LIMIT $fo_limit
    set rc [catch {_hp_run $from $to $thr $groups $maxp $dtype $do_data $do_clk $gui} result]
    set HP_NET_FANOUT_LIMIT $saved_limit
    if {$rc} { error $result }
    return $result
}

# data path objects of one timing path -> {pins objs}
proc _hp_data_objs {tp {pins_var ""}} {
    global _hp_full_nets
    if {$pins_var ne ""} { upvar 1 $pins_var pins }
    set pins {} ; set cells {} ; set nets {} ; set hlpins {} ; set bignets {}
    set prev_big 0
    foreach_in_collection pt [_hp_attr $tp points] {
        set o [_hp_attr $pt object]
        if {$o eq ""} continue
        append_to_collection pins $o
        if {$prev_big} { append_to_collection hlpins $o ; set prev_big 0 }
        set cls [_hp_attr $o object_class]
        set d [string tolower [_hp_attr $o direction]]
        if {$cls ne "port"} {
            append_to_collection cells [get_cells -quiet -of_objects $o]
        }
        if {$cls eq "port" || $d eq "out"} {
            set n [get_nets -quiet -of_objects $o]
            if {[sizeof_collection $n] == 0} continue
            set fo [_hp_big_net $n]
            if {$fo} {
                lappend bignets [get_object_name $n] $fo
                append_to_collection hlpins $o
                set prev_big 1
            } else {
                append_to_collection nets $n
            }
        }
    }
    _hp_print "data path" $pins
    set objs $cells
    if {$_hp_full_nets} {
        _hp_report_bignets data $bignets
        append_to_collection objs $nets ; append_to_collection objs $hlpins
    } else {
        append_to_collection objs $pins
    }
    return $objs
}

proc _hp_run {from to thr groups maxp dtype do_data do_clk gui} {
    global HP_COLOR HP_PATH_COLORS _hp_full_nets

    # -max_paths applies per path group (same as report_timing); -nworst 1
    # keeps one path per endpoint so N paths = N different endpoints
    set cmd [list get_timing_paths -max_paths $maxp -nworst 1 -delay_type $dtype]
    if {$groups ne ""} { lappend cmd -groups $groups }
    if {$from ne ""} { lappend cmd -from $from }
    if {$thr  ne ""} { lappend cmd -through $thr }
    if {$to   ne ""} { lappend cmd -to $to }
    set tps [eval $cmd]
    set np [sizeof_collection $tps]
    if {$np == 0} { error "highlight_path: no timing path found ($cmd)" }
    puts "highlight_path: $np path(s)  ($cmd)"

    set result {}
    set i 0
    foreach_in_collection tp $tps {
        incr i
        set grp [_hp_attr $tp path_group]
        if {$grp ne ""} { set grp [get_object_name $grp] }
        set dcol [lindex $HP_PATH_COLORS [expr {($i - 1) % [llength $HP_PATH_COLORS]}]]
        if {$np == 1} { set dcol $HP_COLOR(data) }
        puts [format "\n==== path %d/%d  group=%s  %s -> %s  slack=%s (%s)%s" $i $np $grp \
            [get_object_name [_hp_attr $tp startpoint]] [get_object_name [_hp_attr $tp endpoint]] \
            [_hp_attr $tp slack] $dtype [expr {$gui && $do_data ? "  data color=$dcol" : ""}]]

        if {$do_data} {
            set objs [_hp_data_objs $tp dpins]
            if {$gui} {
                _hp_highlight $objs $dcol
                if {!$_hp_full_nets} {
                    set dl {}
                    foreach_in_collection p $dpins { lappend dl $p }
                    _hp_draw_lines $dl $dcol
                }
            }
            lappend result "path$i.data" $objs
        }
        if {$do_clk} {
            foreach {side pin} [list launch [_hp_attr $tp startpoint] capture [_hp_attr $tp endpoint]] {
                set ck [_hp_reg_clock_pin $pin]
                if {$ck eq ""} {
                    puts "---- $side clock path: [get_object_name $pin] is not a register pin, skip"
                    continue
                }
                foreach {pins cells nets hlpins bignets} [_hp_trace_clock $ck] break
                _hp_print "$side clock path (source -> [get_object_name $ck])" $pins 1
                if {[llength $bignets]} {
                    puts "   note: clock tree not built yet (pre-CTS ideal clock?)"
                    if {$_hp_full_nets} { _hp_report_bignets $side $bignets }
                }
                set objs $cells
                if {$_hp_full_nets} {
                    append_to_collection objs $nets ; append_to_collection objs $hlpins
                } else {
                    append_to_collection objs $pins
                }
                if {$gui} {
                    _hp_highlight $objs $HP_COLOR($side)
                    if {!$_hp_full_nets} {
                        set src2sink {}
                        foreach_in_collection p $pins { set src2sink [linsert $src2sink 0 $p] }
                        _hp_draw_lines $src2sink $HP_COLOR($side)
                    }
                }
                lappend result "path$i.$side" $objs
            }
        }
    }
    return $result
}

if {[llength [info commands define_proc_attributes]]} {
    define_proc_attributes highlight_path \
        -info "Highlight data path and/or launch/capture clock path of timing paths" \
        -define_args {
            {-from       "startpoint (pin/cell/port/clock)"   "from"    string  optional}
            {-to         "endpoint (pin/cell/port/clock)"     "to"      string  optional}
            {-through    "through pins"                       "through" string  optional}
            {-group      "path group(s), e.g. {reg2reg in2reg}" "groups" list   optional}
            {-max_paths  "number of worst paths per group (default 1)" "count" int optional}
            {-datapath   "highlight/print the data path"      ""        boolean optional}
            {-clockpath  "highlight/print launch + capture clock path" "" boolean optional}
            {-gui        "highlight in the layout GUI"        ""        boolean optional}
            {-delay_type "max (setup) or min (hold), default max" "type" one_of_string {optional value_help {values {max min}}}}
            {-clear      "remove all highlight (and path lines)" ""     boolean optional}
            {-full_nets  "also highlight whole nets incl. all fanout branches" "" boolean optional}
            {-max_net_fanout "nets with more pins are not highlighted as a whole (default HP_NET_FANOUT_LIMIT)" "pins" int optional}
        }
}
