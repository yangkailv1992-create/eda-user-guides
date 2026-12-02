# fc_alias.tcl — Fusion Compiler commands aliased to Innovus-style names
# Source this in fc_shell (or add to your fc_shell startup file) so Innovus
# habits keep working in FC/ICC2.
# Verified target command names still depend on your FC version:
#   man <cmd> / info commands gui_*
# GUI commands (gui_select_objects etc.) only exist after `gui_start`/`-gui`.

# ---------- selection / view ----------
alias sel_obj        gui_select_objects
alias deselect_obj   gui_deselect_objects
alias deselectAll    gui_deselect_all
alias getSelected    get_selection
alias zoomSelected   gui_zoom_selected
alias zoomIn         gui_zoom_in
alias zoomOut        gui_zoom_out
alias fit            gui_zoom_fit
alias pan            gui_pan

# ---------- query ----------
alias dbGet          get_attribute
alias report_sel     report_attributes
alias lsObj          get_object_name
alias sizeof         sizeof_collection

# ---------- timing ----------
alias report_timing  report_timing
alias timeDesign     report_qor
alias report_constraint report_constraints
alias check_timing   check_timing

# ---------- placement / floorplan ----------
alias placeDesign    place_opt
alias floorPlan      initialize_floorplan
alias placeInstance  create_placement
alias unplaceInst    set_attribute    # use: set_attribute <inst> physical_status unplaced
alias placePin       place_pins
alias pinGuide       create_pin_guide
alias pinBlockage    create_pin_blockage

# ---------- CTS / route ----------
alias ccopt_design   clock_opt
alias routeDesign    route_auto
alias optDesign      route_opt
alias addIoFiller    create_stdcell_fillers

# ---------- save / io ----------
alias saveDesign     save_block
alias defOut         write_def
alias defIn          read_def
alias saveNetlist    write_verilog
alias writeFPlan     write_floorplan
alias restoreFPlan   source            # or read_floorplan, by version

# ---------- eco ----------
alias ecoPlace       place_eco_cells
alias ecoRoute       route_eco

# ---------- misc helpers (procs, not simple aliases) ----------
proc getPinSide {p} {
    # report which die edge a placed port/pin sits on (left/right/top/bottom)
    set bb [get_attribute $p bbox]
    if {$bb eq ""} { return "unplaced" }
    set x [expr {([lindex $bb 0 0]+[lindex $bb 1 0])/2.0}]
    set y [expr {([lindex $bb 0 1]+[lindex $bb 1 1])/2.0}]
    set die [get_attribute [current_block] die_bbox]
    foreach {llx lly} [lindex $die 0] break
    foreach {urx ury} [lindex $die 1] break
    set d [list [expr {$x-$llx}] [expr {$urx-$x}] [expr {$y-$lly}] [expr {$ury-$y}]]
    lindex {left right bottom top} [lsearch -exact $d [expr {min($x-$llx,$urx-$x,$y-$lly,$ury-$y)}]]
}
