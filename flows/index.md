# Flow Script Index

| Flow | Stage | File | Purpose | Key commands / app options | Tool version | Verified |
|---|---|---|---|---|---|---|
| fc_alias | utility | `flows/fc_alias/fc_alias.tcl` | FC→Innovus command aliases + getPinSide helper | alias, gui_select_objects, gui_zoom_*, get_selection | W-2024.09-SP3 | No |
| fc_alias | floorplan/pin | `flows/fc_alias/pin_edge_utils.tcl` | group pins by die edge segments, supports rectilinear dies | pin_segment, get_pins_on_segment, get_pins_by_side, report_pin_edges | W-2024.09-SP3 | No |
| fc_alias | floorplan | `flows/fc_alias/pin_reg_regions.tcl` | per-edge registers: fanout/fanin to pins + 100um regions via create_bound | all_fanout, all_fanin -endpoints_only, create_bound | W-2024.09-SP3 | No |
| fc_alias | timing/gui | `flows/fc_alias/highlight_path.tcl` | highlight_path: highlight data path / launch+capture clock path of a timing path (-from/-to/-datapath/-clockpath/-gui) | get_timing_paths, gui_change_highlight, define_proc_attributes | W-2024.09-SP3 | No |
| fc_alias | floorplan/pin | `flows/fc_alias/group_ports.tcl` | group_ports: group all ports by name (bus -> trunk name) into E/W/N/S, npu<N> (noc2npu/npu2noc), soc clock/reset/dft/cfg/other; gp_ports <group> returns ports; place_ports: place keyword-matched ports from a start point cw/ccw along the edge, vertical edge D1/D3/D5, horizontal edge D2/D4/D6, every 2nd track, buses contiguous | get_ports, get_tracks (no -layer), set_individual_pin_constraints, place_pins, define_proc_attributes | W-2024.09-SP3 | No |
| htree_cts | cts | `flows/htree_cts/htree_flow.tcl` | H-tree-only regular MSCTS flow (tap insertion + htree + tap assignment + subtrees) | synthesize_regular_multisource_clock_trees, synthesize_multisource_clock_taps, clock_opt | W-2024.09-SP3 | No |
