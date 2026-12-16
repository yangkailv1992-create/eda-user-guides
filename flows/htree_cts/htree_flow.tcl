# htree_flow.tcl — Fusion Compiler H-tree (regular MSCTS, htree_only) flow
# Source: FC User Guide W-2024.09-SP3, Clock Tree Synthesis chapter,
#   "Implementing a Regular Multisource Clock Tree With an H-Tree-Only
#    Global Clock Tree Structure" (p.427) and
#   "Performing Automated Tap Insertion and H-Tree Synthesis" (p.451-453)
#
# Structure:  clock root -> H-tree -> tap drivers -> local subtrees (built by CTS)
#             (no clock mesh; the H-tree drives the tap drivers directly)
#
# Prerequisites before running:
#   - placement done (place_opt / compile_fusion final_opto), block saved
#   - clock tree NDR created and lib cell purposes set (see section 1)
#   - MV/UPF checks clean if multivoltage design
#
# Adjust the <<< >>> marked values to your design/library.

# ----------------------------------------------------------------------
# 0. user settings
# ----------------------------------------------------------------------
set HT_CLOCK        clk          ;# <<< clock name to build H-tree for
set HT_TAP_BOXES    {4 2}        ;# <<< tap driver grid columns x rows
set HT_TAP_LIBS     [get_lib_cells */CKBUF*]  ;# <<< tap driver lib cells
set HT_HTREE_LIBS   [get_lib_cells */CKINV*]  ;# <<< htree repeater lib cells
set HT_LAYERS       "M9 M10"     ;# <<< htree routing layers (upper metals)
set HT_NDR          htree_ndr    ;# <<< NDR name for htree routes

# ----------------------------------------------------------------------
# 1. NDR for the H-tree global routes (wider + shielded recommended)
#    create_routing_rule syntax varies; verify with man create_routing_rule
# ----------------------------------------------------------------------
if {[sizeof_collection [get_routing_rules -quiet $HT_NDR]] == 0} {
    create_routing_rule $HT_NDR \
        -widths {M9 0.4 M10 0.4} \
        -spacings {M9 0.4 M10 0.4}
    # for shielded htree, add shielding options per your foundry flow
}

# ----------------------------------------------------------------------
# 2. MV / EM preparation (manual p.427 steps 2-3)
# ----------------------------------------------------------------------
set_app_options -name cts.multisource.enable_full_mv_support -value true
set_app_options -name opt.common.allow_physical_feedthrough  -value true
# check_mv_design   ;# uncomment: fix all MV issues before continuing
set_app_options -name cts.multisource.cell_em_aware -value true

# optional: power-aware flexible htree (needs an active dynamic power scenario)
# set_app_options -name cts.multisource.power_aware_flexible_htree_synthesis -value true

# ----------------------------------------------------------------------
# 3. restrict CTS lib cells to clock drivers only (manual example p.453)
#    snap H-tree drivers onto grid
# ----------------------------------------------------------------------
set cts_refs [get_lib_cells -filter "valid_purposes=~*cts*"]
set_lib_cell_purpose -exclude cts [get_lib_cells $cts_refs]
set_lib_cell_purpose -include cts [concat $HT_TAP_LIBS $HT_HTREE_LIBS]

set_app_options -name cts.multisource.enable_clock_driver_snapping -value true

# ----------------------------------------------------------------------
# 4. configure H-tree + run tap insertion & htree synthesis (manual p.427 step 4)
#    synthesize_regular_multisource_clock_trees has two stages:
#      tap_synthesis   - inserts the tap drivers
#      htree_synthesis - builds the H-tree driving them
#    use -from/-to to run them separately if you want checkpoints in between
# ----------------------------------------------------------------------
set_regular_multisource_clock_tree_options \
    -clock $HT_CLOCK -topology htree_only -tap_boxes $HT_TAP_BOXES \
    -tap_lib_cells   $HT_TAP_LIBS \
    -htree_lib_cells $HT_HTREE_LIBS \
    -htree_layers    $HT_LAYERS \
    -htree_routing_rule $HT_NDR
# optional: multiple htree sections for large/irregular floorplans (p.428)
# set_regular_multisource_clock_tree_options -htree_sections [list \
#     [list -section_name secA -tap_boundary {{x1 y1} {x2 y2}} -prefix secA -tap_boxes {4 4}]]

save_block -as pre_htree
synthesize_regular_multisource_clock_trees
save_block -as htree_done

# restore full CTS lib cell list for the subtree build (manual p.453)
set_lib_cell_purpose -include cts [get_lib_cells $cts_refs]

# ----------------------------------------------------------------------
# 5. tap assignment setup (manual p.453): sink redistribution among tap drivers
#    remove attributes that block merging/splitting first
# ----------------------------------------------------------------------
# remove dont_touch/size_only/fixed/locked from clock cells that don't need them
foreach_in_collection c [get_cells -hier -filter "is_clock_network_cell==true"] {
    foreach attr {dont_touch size_only} {
        catch {set_attribute $c $attr false}
    }
}

# driver_objects: the tap cells inserted by step 4 (names carry the prefix
# used during insertion; default prefix is tool-generated - verify with
#   get_cells -filter is_mscts_tap_driver_object==true   (attribute name: check list_attributes)
set tap_drivers [get_cells -hier -filter "is_mscts_tap_driver_object==true"]
if {[sizeof_collection $tap_drivers] == 0} {
    puts "WARN: no tap drivers found by attribute; falling back to name pattern"
    set tap_drivers [get_cells -hier *tap*]
}
set ntaps [sizeof_collection $tap_drivers]

set_multisource_clock_tap_options \
    -clock $HT_CLOCK \
    -driver_objects $tap_drivers \
    -num_taps $ntaps
report_multisource_clock_tap_options

# ----------------------------------------------------------------------
# 6. perform tap assignment: merge/split clock cells, redistribute sinks (step 6)
# ----------------------------------------------------------------------
synthesize_multisource_clock_taps
save_block -as htree_taps_assigned

# ----------------------------------------------------------------------
# 7. build local subtrees + route clock nets (manual step 7)
# ----------------------------------------------------------------------
clock_opt -from build_clock -to route_clock
save_block -as clock_done

# ----------------------------------------------------------------------
# 8. analysis
# ----------------------------------------------------------------------
report_clock_qor        ;# latency / skew / DRC summary per clock
report_clock_tree       ;# tree structure statistics
# skew per skew group:
# report_clock_qor -type latency -clock [get_clocks $HT_CLOCK]
# GUI:  Clock > Clock Tree Visual / Clock Tree Analysis window
puts "H-tree flow done. Check report_clock_qor for $HT_CLOCK latency and skew."
