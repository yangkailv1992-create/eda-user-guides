# 15 ECO Flow


<!-- page 991 -->

Feedback
15
ECO Flow
An engineering change order (ECO) is an incremental change made to a complete or
nearly complete design. You can use ECOs to fix functional, timing, noise, and crosstalk
violations without synthesizing, placing and routing the entire design. You can also use
ECOs to implement late-arriving design changes while maintaining design performance.
The following topics describe the various ECO flows supported in the Fusion Compiler
tool, and tasks you perform in these flows:
•
Generic ECO Flow for Timing or Functional Changes
•
Freeze Silicon ECO Flow
•
Signoff ECO Flow
•
Incremental Signoff ECO Flow
•
ECO Fusion Flow
•
ECO Fusion Power Integrity Flow
•
Resolving RTL Mismatches in Power and Signal Elevation
•
Manually Instantiating Spare Cells
•
Automatically Adding Spare Cells
•
Adding Programmable Spare Cells
•
Making ECO Changes Using the eco_netlist Command
•
Making ECO Changes Using Netlist Editing Commands
•
Resizing Cells
•
Adding Buffers on Nets
•
Adding Buffers on Routed Nets
•
Optimizing the Fanout of a Net
•
Reporting Available Sites for Placing ECO Cells
•
Identifying and Reverting Nonoptimal ECO Changes
Fusion Compiler™ User Guide
W-2024.09-SP3
991

<!-- page 992 -->

Chapter 15: ECO Flow
Generic ECO Flow for Timing or Functional Changes
Feedback
•
Placing ECO Cells
•
Placing and Mapping ECO Cells to Spare Cells
•
Updating Supply Nets for ECO Cells
•
Recording the Changes Made to a Layout
•
Performing Prerequisite Check for Group Repeater Insertion and Placement
•
Adding a Group of Repeaters
•
Querying Group Repeater
•
Swapping Variant Cell
•
Fixing Multivoltage Violations
Generic ECO Flow for Timing or Functional Changes
Use this flow to incorporate timing or functional ECO changes when you have the flexibility
to add new cells and move or delete existing cells. This flow is recommended if you have
not taped out your design.
The unconstrained ECO flow consists of the following steps:
1. Update the design with the ECO changes by using one of the following methods:
◦
Using the eco_netlist  command, as described in Making ECO Changes Using
the eco_netlist Command
◦
Using netlist editing Tcl commands, as described in Making ECO Changes Using
Netlist Editing Commands.
2. Update the placement by using the place_eco_cells  command, as described in
Placing ECO Cells.
3. Add filler cells to the empty spaces in the site array, as described in Inserting Filler
Cells.
Fusion Compiler™ User Guide
W-2024.09-SP3
992

<!-- page 993 -->

Chapter 15: ECO Flow
Freeze Silicon ECO Flow
Feedback
To reduce runtime, use the -post_eco  option when you
◦
Insert metal filler cells with the create_stdcell_fillers  command, and the tool
marks the inserted filler cells as post-ECO cells.
◦
Remove filler cells with DRC violations with the
remove_stdcell_fillers_with_violation  command, and the tool performs
DRC checking only for the post-ECO cells.
4. Update the routing by using the route_eco  command, as described in Performing
ECO Routing, or by manually rerouting the affected nets.
Freeze Silicon ECO Flow
Use this flow if your cell placement is fixed, and you can only change the metal and via
mask patterns. This flow is recommended if you have taped out your design and you want
to avoid the expense of generating a whole new mask set.
To perform the freeze silicon ECO flow, your block must contain spare cells. You can
add spare cells to a block, anytime during the design flow, by using one of the following
methods:
•
Manually instantiate spare cells, as described in Manually Instantiating Spare Cells.
•
Automatically add spare cells after placement by using the add_spare_cells 
command, as described in Automatically Adding Spare Cells.
•
Add programmable spare cells during the chip finishing stage by using the
create_stdcell_fillers, as described in Adding Programmable Spare Cells.
The freeze silicon ECO flow consists of the following steps:
1. Enable ECO changes in the freeze silicon mode by setting the
design.eco_freeze_silicon_mode  application option to true.
2. Update the design with the ECO changes by using one of the following methods:
◦
Using the eco_netlist  command, as described in Making ECO Changes Using
the eco_netlist Command
◦
Using netlist editing Tcl commands, as described in Making ECO Changes Using
Netlist Editing Commands.
3. Analyze the mapping of ECO cells to spare cells by using the check_freeze_silicon 
command.
4. Automatically map all the ECO changes to spare cells by using the
place_freeze_silicon  command or manually map each ECO cell to a specific
Fusion Compiler™ User Guide
W-2024.09-SP3
993

<!-- page 994 -->

Chapter 15: ECO Flow
Signoff ECO Flow
Feedback
spare cell by using the map_freeze_silicon  command, as described in Placing and
Mapping ECO Cells to Spare Cells.
5. Update the routing by using the route_eco  command, as described in Performing
ECO Routing, or by manually rerouting the affected nets.
Signoff ECO Flow
After you perform place and route in the Fusion Compiler  tool, if your design has timing
or design rule violations, you can fix these violations in the PrimeTime tool. You can also
perform power or area recovery in the PrimeTime tool.
If you make changes to your design in the PrimeTime tool, you can generate an ECO
change list file and incorporate those changes into the design by using the Fusion
Compiler  ECO capabilities, as shown in Figure 227.
Figure 227
Signoff ECO Flow
Fusion Compiler ECO
Yes
No
StarRC parasitic extraction
ECO change list file
PrimeTime timing ECO
Violations?
PrimeTime timing and signal
integrity analysis
PrimeTime area and
power recovery
ECO change list file
Fusion Compiler ECO
Fusion Compiler™ User Guide
W-2024.09-SP3
994

<!-- page 995 -->

Chapter 15: ECO Flow
Incremental Signoff ECO Flow
Feedback
To incorporate the PrimeTime ECO changes, use the following steps:
1. Update the design by sourcing the PrimeTime ECO change list file, which is a Tcl file
containing netlist editing commands.
2. Update the placement by using the place_eco_cells  command as shown in the
following example:
place_eco_cells -legalize_mode minimum_physical_impact \
   -eco_changed_cells -legalize_only -displacement_threshold 10
For more information about the place_eco_cells  command, see Placing ECO Cells.
3. Add filler cells to the empty spaces in the site array, as described in Inserting Filler
Cells.
To reduce runtime, use the -post_eco  option when you
◦
Insert metal filler cells with the create_stdcell_fillers  command, and the tool
marks the inserted filler cells as post ECO cells
◦
Remove filler cells with DRC violations with the
remove_stdcell_fillers_with_violation  command, and the tool performs
DRC checking only for the post ECO cells
4. Update the routing by using the route_eco  command, as described in Performing
ECO Routing, or by manually rerouting the affected nets.
Incremental Signoff ECO Flow
When you make ECO changes in the PrimeTime tool and incorporate these changes
by performing the Fusion Compiler  unconstrained ECO flow, it might be necessary to
iterate multiple times between the tools to meet the required QoR goals. To reduce the
overall turnaround time for the flow, you can reduce the runtime of each iteration by using
the incremental signoff ECO flow. This flow generates incremental design data from the
Fusion Compiler  tool, which enables you to perform incremental extraction in the StarRC
tool and incremental timing analysis and ECO in the PrimeTime tool, as shown in the
following figure.
Fusion Compiler™ User Guide
W-2024.09-SP3
995

<!-- page 996 -->

Chapter 15: ECO Flow
Incremental Signoff ECO Flow
Feedback
Figure 228
Incremental Signoff ECO Flow
StarRC incremental
parasitic extraction
ECO change list file
Fusion Compiler incremental
signoff ECO flow
PrimeTime timing ECO
ECO change list file
Incremental
parasitics
Incremental design
data
PrimeTime incremental timing
analysis and ECO
To perform the incremental signoff ECO flow within the Fusion Compiler  tool, use the
record_signoff_eco_changes  command. This command incorporates the PrimeTime
ECO into the design library, tracks all the changes made to the design, and generates the
incremental files that are required to run StarRC incremental extraction and PrimeTime
incremental timing analysis and ECO.
The Fusion Compiler  incremental signoff ECO flow consists of the following steps:
1. Open the design library by using the open_block  command.
2. Incorporate the PrimeTime ECO changes and begin tracking the ECO changes to the
design by using the record_signoff_eco_changes -start -input  command as
shown in the following example:
fc_shell> record_signoff_eco_changes -start -input pt_eco.tcl
3. (Optional) Perform additional timing ECO changes to the design by using netlist editing
commands.
Do not perform functional ECO changes to the design. If you do so, the tool stops
tracking the ECO changes being performed on the design.
Fusion Compiler™ User Guide
W-2024.09-SP3
996

<!-- page 997 -->

Chapter 15: ECO Flow
ECO Fusion Flow
Feedback
4. Place the ECO cells by using the place_eco_cells  command.
5. Update the routing by using the route_eco  command, as described in Performing
ECO Routing, or by manually rerouting the affected nets.
6. Stop tracking the ECO changes and complete the incremental signoff ECO flow by
using the record_signoff_eco_changes -stop  command as shown in the following
example:
fc_shell> record_signoff_eco_changes -stop
ECO Fusion Flow
The Fusion Compiler  ECO Fusion flow allows you to use the PrimeTime physically aware
ECO capabilities and the StarRC extraction capabilities (In-Design signoff extraction)
within the Fusion Compiler  tool. You can use this flow to fix timing and DRC violations and
improve area and power QoR at the very late stages of the implementation flow.
The Fusion Compiler  ECO Fusion flow consists of the following steps:
1. Specify the settings required to run the PrimeTime ECO capabilities within the Fusion
Compiler  tool by using the set_pt_options  command.
The following example specifies the path to the PrimeTime executable and the settings
for distributed processing:
fc_shell> set_host_options -name pteco_host_option \
   -submit_command "/lsf/bin/bsub -R \"rusage\[mem=$MEM\]\""
fc_shell> set_pt_options -pt_exec /snps_tools/PT/pt_shell \
   -host_option pteco_host_option
If there is a .synopsys_pt.setup file in the current working directory, the Fusion
Compiler  tool uses the information in this file. However, you can specify additional
PrimeTime settings by using the -pre_link_script  and -post_link_script  options
of the set_pt_options  command.
For more information, see the man page for the set_pt_options  command.
2. Set up StarRC extraction as follows:
a. Ensure that StarRC extraction is enabled.
StarRC extraction is controlled by the extract.starrc_mode  application option.
The default is fusion_adv. You can also set the value to in-design  or none.
To use the native extractor, set the value to none.
b. Specify a configuration file for running StarRC extraction by using the
set_starrc_options -config  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
997

<!-- page 998 -->

Chapter 15: ECO Flow
ECO Fusion Power Integrity Flow
Feedback
3. Perform optimization by using the eco_opt  command.
By default, the eco_opt  command fixes timing (setup and hold) and DRC violations,
removes redundant buffers, and improves the total power QoR by using PrimeTime
ECO capabilities. It then incorporates the ECO changes by using the Fusion Compiler
ECO place and route capabilities. However, you can control the type of optimization by
using the -type  option.
The following example uses the eco_opt  command to fix only timing and DRC
violations using exhaustive path-based analysis:
fc_shell> eco_opt -pba_mode exhaustive -types {timing drc}
The following example uses the eco_opt  command to improve the leakage power
QoR. However, it does not incorporate the ECO changes. Instead, it generates a file
containing the ECO changes.
fc_shell> eco_opt -pba_mode exhaustive -types {timing drc} \
   -write_change_file_only
For more information, see the man page for the eco_opt  command.
4. Analyze the PrimeTime QoR by using the check_pt_qor  command.
For more information, see the man page for the check_pt_qor  command.
Note:
When you run the eco_opt  command, the Fusion Compiler  tool specifies the
PrimeTime settings based on the Fusion Compiler  timing analysis settings, such
as derating factors, on-chip-variation settings, and so on. Therefore, for optimal
convergence, ensure that the Fusion Compiler  timing analysis settings at the
postroute stage are consistent with the PrimeTime timing analysis settings. You
can identify the differences in the Fusion Compiler  and PrimeTime settings by
using the check_consistency_settings  command.
ECO Fusion Power Integrity Flow
The Fusion Compiler  ECO Fusion power integrity flow allows you to use the RedHawk
Fusion rail analysis feature to identify power integrity issues and the PrimeTime physically
aware ECO capabilities to fix them.
Fusion Compiler™ User Guide
W-2024.09-SP3
998

<!-- page 999 -->

Chapter 15: ECO Flow
Resolving RTL Mismatches in Power and Signal Elevation
Feedback
The Fusion Compiler  ECO Fusion power integrity flow consists of the following steps:
1. Specify the path for saving the RedHawk Fusion rail analysis results by setting the
rail.database  application option.
2. Perform dynamic-vectorless or dynamic-vector-based voltage-drop analysis by using
the analyze_rail -voltage_drop dynamic_vcd  or analyze_rail -voltage_drop 
dynamic_vectorless  command.
3. Specify the settings required to run the PrimeTime ECO capabilities within the Fusion
Compiler  tool by using the set_pt_options  command.
4. Fix the identified power integrity issues by using the eco_opt -type 
power_integrity  command.
To fix power integrity (voltage drop) violations, the tool downsizes aggressor cells while
considering the timing and DRC QoR. However, for this optimization to be effective,
•
The aggressor cells should not be timing- or DRC-critical
•
The cell library should have smaller versions of the aggressor cells without dont_use 
or dont_touch  attribute settings.
The following is an example script for running the ECO Fusion power integrity flow:
set_app_options -name rail.database -value RAIL_DATABASE_BASELINE
analyze_rail -voltage_drop dynamic_vcd -all_nets \
   -switching_activity {VCD ./top.vcd top}
set_pt_options -pt_exec /snps_tools/PT/pt_shell
eco_opt -type power_integrity
Resolving RTL Mismatches in Power and Signal Elevation
Power Elevation Using elevate_pg_nets
The elevate_pg_nets  command inserts power elevation tie cells at regular intervals and
promotes their outputs to ports. This process ensures proper power elevation by creating a
structured and consistent connection between the power elevation tie cells and the ports.
To resolve RTL mismatches in power elevation, use the -rtl_mode  option with the
elevate_pg_nets  command. The -rtl_mode  option is mutually exclusive with the -pitch 
and -bbox  options.
fc_shell> elevate_pg_nets -lib_cells {TIEHI TIELO} -rtl_mode
This command creates tie cells in the specified power domains and connects them to the
RTL-defined power ports.
Fusion Compiler™ User Guide
W-2024.09-SP3
999

<!-- page 1000 -->

Chapter 15: ECO Flow
Manually Instantiating Spare Cells
Feedback
Signal Elevation Using elevate_signals
There are three types of signal elevation:
•
Specified Signals: Signals are elevated with a buffer to the port, and a terminal is
created on the specified layer.
•
Signal Elevation Pins on Macros (IP): If signal elevation pins on macros exist, signals
are automatically elevated to the port, and a terminal is created on the specified layer.
•
Existing RTL Ports: If RTL ports for the signals already exist, the signals are
automatically elevated with a buffer to the RTL port.
If you use this command to elevate a signal with a buffer, the buffer output is connected to
a newly created port, and terminal is created. For the signals elevated without a buffer, a
new port and a new terminal are also created.
The elevate_signals  command elevates specified signals to be accessible through
ports. This command can either buffer the signals using a specified library cell or create
terminals for the signals at a specified routing layer. If you use this command to elevate a
signal with a buffer, the buffer output is connected to a newly created port, and terminal is
created. For the signals elevated without a buffer, a new port and a new terminal are also
created. You can use this command to make certain signals available at higher levels of
the design hierarchy for debugging or other purposes. The elevate_signals  command
automatically connects elevated signals to predefined RTL ports, eliminating the need for
manual modifications.
fc_shell> elevate_signals -nets {clk net1 net2} -lib_cell NBUFFX2_LVT
This command promotes the specified nets to top-level ports and connects them using SE
buffers.
Manually Instantiating Spare Cells
You can manually instantiate spare cells in a block by using one of the following methods:
•
Instantiating them in the Verilog netlist
•
Adding them by using netlist editing commands such as create_cell, connect_pins,
and so on
When manually instantiating spare cells, you should
•
Evenly distribute the spare cells through the logical hierarchy to better handle ECO
changes anywhere in the block
•
Tie their inputs to power or ground, as appropriate, to prevent the spare cells from
creating noise and consuming power
Fusion Compiler™ User Guide
W-2024.09-SP3
1000

<!-- page 1001 -->

Chapter 15: ECO Flow
Manually Instantiating Spare Cells
Feedback
If a cell meets the following criteria, the tool automatically identifies it as a spare cell:
•
It is not a physical-only cell
•
All inputs except for the clock pin are unconnected or tied to a logic constant
The clock pin of the spare cell, if any, can be connected to the clock network.
•
All outputs are unconnected
If you instantiate the spare cells before you perform physical synthesis on a block,
the tool places and legalizes the spare cells during the subsequent physical synthesis
steps. However, if you instantiate the spare cells in a block that is optimized, placed and
legalized, you must place and legalize the spare cells by using the following steps:
1. Spread the spare cells by using the spread_spare_cells  command.
By default, this command distributes and places all the spare cells evenly throughout
the core area.
You can specify the spare cells to place by using one of the following two methods:
◦
To place specific spare cells, use the -cells  option.
◦
To place all the spare cells that belong to specific voltage areas, use the
-voltage_areas  option.
You can control the placement of the spare cells as follows:
◦
Specify an area within which to place the spare cells by using the -boundary 
option.
◦
Ignore specific types of placement blockages by using the
-ignore_blockage_types  option. By default, the add_spare_cells  command
honors all placement blockage types.
◦
Ignore the current cell density and place the spare cells randomly by using the
-random_distribution  option.
◦
Specify a percentage of spare cells to be placed based on the cell density
distribution by using the -density_aware_ratio  option. The rest of the spare
cells are placed randomly throughout the design. By default, all the spare cells are
placed based on the cell density distribution.
For example, if you specify a setting of -density_aware_ratio 80, the tool places
80 percent of the spare cells based on the cell density distribution and 20 percent
randomly across the design.
2. Legalize the spare cells by using the place_eco_cells -legalize_only -cells 
command.
Fusion Compiler™ User Guide
W-2024.09-SP3
1001

<!-- page 1002 -->

Chapter 15: ECO Flow
Automatically Adding Spare Cells
Feedback
Automatically Adding Spare Cells
After placement and optimization, you can add spare cells and legalize them by using the
following steps:
1. Add spare cells by using the add_spare_cells  command and specify the following
information:
◦
A name prefix for the spare cells by using the -cell_name  option
◦
The type and number of spare cells to insert by using one of the following two
methods:
▪
Specify the library cells to use for the spare cell and the number of instances of
each library cell by using the -lib_cell  and -num_instances  options
For example, to insert 250 instances each of the AND2 and OR2 library cells,
use the following command:
fc_shell> add_spare_cells -cell_name spare \
   -lib_cell {AND2 OR2} -num_instances 250
▪
Specify the library cells and a different number of instances for each library cell
by using the -num_cells  option
For example, to insert 200 instances of the NAND2 library cell and 150
instances of the NOR2 library cell, use the following command:
fc_shell> add_spare_cells -cell_name spare \
   -num_cells {NAND2 200 NOR 150}
◦
(Optional) A repetitive placement window in which to add the spare cells by using
the -repetitive_window  option
For example, to add 15 instances each of the AND2 and OR2 library cells in a 20 by
20 micron window that is repeated throughout the placement area, use the following
command:
fc_shell> add_spare_cells -cell_name spare \
  -lib_cell {AND2 OR2} -num_instances 15 \
  -repetitive_window {20 20}
To add 20 instances of the NAND2 and 15 instances of the NOR2 library cells in a
25 by 20 micron window that is repeated throughout the placement area, use the
following command:
fc_shell> add_spare_cells -cell_name spare \
   -num_cells {NAND2 20 NOR 15} -repetitive_window {25 20}
Fusion Compiler™ User Guide
W-2024.09-SP3
1002

<!-- page 1003 -->

Chapter 15: ECO Flow
Automatically Adding Spare Cells
Feedback
By default, the add_spare_cells  command distributes the spare cells evenly
throughout the entire design. To distribute the spare cells within a specific
◦
Hierarchical block, use the -hier_cell  option.
When you use this option, the tool distributes the spare cells in a rectangular area
that encloses all of the cells that belong to the specified hierarchical block.
◦
Bounding box, use the -boundary  option.
◦
Voltage areas, use the -voltage_areas  option.
You can further control the placement of the spare cells as follows:
◦
Ignore specific types of placement blockages by using the
-ignore_blockage_types  option. By default, the add_spare_cells  command
honors all placement blockage types.
◦
Ignore the current cell density and place the spare cells randomly by using the
-random_distribution  option.
◦
Specify a percentage of spare cells to be placed based on the cell density
distribution by using the -density_aware_ratio  option. The rest of the spare
cells are placed randomly throughout the design. By default, all the spare cells are
placed based on the cell density distribution.
For example, if you specify a setting of -density_aware_ratio 80, the tool places
80 percent of the spare cells based on the cell density distribution and 20 percent
randomly across the design.
◦
Specify the type of connection for the input pins of the spare cells by using the
-input_pin_connect_type  option. The valid values are tie_low, tie_high, or
open.
2. Legalize the spare cells by using the place_eco_cells -legalize_only -cells 
command.
Fusion Compiler™ User Guide
W-2024.09-SP3
1003

<!-- page 1004 -->

Chapter 15: ECO Flow
Adding Programmable Spare Cells
Feedback
Adding Programmable Spare Cells
The Fusion Compiler  tool supports programmable spare cells, also known as gate array
filler cells, if they are provided by your vendor. These cells can be programmed by metal
mask changes for ECO implementation, reducing mask costs and time-to-results.
To insert programmable spare cells, use the following steps:
1. Specify the programmable spare cell that a standard cell can map to by setting the
same psc_type_id  attribute setting on the corresponding library cell for the standard
cell and the programmable spare cell.
The following example specifies that
◦
The standard cells named BUF1 and INV1 can map to the programmable spare cell
named fill1x by setting the psc_type_id  attribute to 1  for the corresponding library
cells.
◦
The standard cells named NAND2 and NOR2 can map to the programmable spare
cell named fill2x by setting the psc_type_id  attribute to 2  for the corresponding
library cells.
fc_shell> set_attribute [get_lib_cells fill_lib/fill1x] \
   psc_type_id 1
fc_shell> set_attribute [get_lib_cells stdcell_lib/BUF1] \
   psc_type_id 1
fc_shell> set_attribute [get_lib_cells stdcell_lib/INV1] \
   psc_type_id 1
fc_shell> set_attribute [get_lib_cells fill_lib/fill2x] \
   psc_type_id 2
fc_shell> set_attribute [get_lib_cells stdcell_lib/NAND2] \
   psc_type_id 2
fc_shell> set_attribute [get_lib_cells stdcell_lib/NOR2] \
   psc_type_id 2
2. Insert the programmable spare cells by using the create_stdcell_fillers 
command.
The following example inserts programmable spare cells named fill1x and fill2x:
fc_shell> create_stdcell_fillers \
        -lib_cells {fill_lib/fill1x fill_lib/fill2x}
During the ECO flow, the tool swaps an ECO cell with a programmable spare cell based
on the psc_type_id  attribute setting, cell width, and voltage area. If the tool removes an
ECO cell from the design, it can reuse the corresponding programmable spare cell.
Fusion Compiler™ User Guide
W-2024.09-SP3
1004

<!-- page 1005 -->

Chapter 15: ECO Flow
Making ECO Changes Using the eco_netlist Command
Feedback
Making ECO Changes Using the eco_netlist Command
You can make ECO changes to a block by using the eco_netlist  command.
If you are using the freeze silicon ECO flow, enable ECO changes in the freeze silicon
mode by setting the design.eco_freeze_silicon_mode  application option to true,
before you run the eco_netlist  command.
When you use the eco_netlist  command, use one of the following two methods to make
the ECO changes:
•
Specify a golden Verilog netlist that includes the ECO changes by using the
-by_verilog_file  option
•
Specify a golden block that includes the ECO changes by using the -block  option
When you use the -block  option, by default,
◦
The tool assumes the golden block is in the current design library.
To specify a different design library, use the -golden_lib  option.
◦
The tool makes the ECO changes to the current design.
To make the ECO changes to a different design, use the -working_block 
option. To specify the design library that contains the design specified by the
-working_block  option, use the -working_lib  option.
The tool compares the working design to the input Verilog netlist or the golden design
and generates a change file containing netlist editing Tcl commands that implements
the functional changes. You must specify the name of the output file by using the
-write_changes  option.
By default, the tool ignores the following:
•
Differences in the physical-only cells
To consider the differences in the physical-only cells, use the
-compare_physical_only_cells  option.
•
Timing ECO changes, such as cells that are resized or repeaters that are added or
removed.
To consider the timing ECO changes, in addition to the functional ECO changes, use
the -extract_timing_eco_changes  option.
•
Differences in power and ground objects.
Fusion Compiler™ User Guide
W-2024.09-SP3
1005

<!-- page 1006 -->

Chapter 15: ECO Flow
Making ECO Changes Using Netlist Editing Commands
Feedback
To make the ECO changes to the working design, source the change file that the
eco_netlist  command generates, as shown in the following example:
fc_shell> eco_netlist -by_verilog_file eco.v \
   -compare_physical_only_cells  -write_changes eco_changes.tcl
fc_shell> source eco_changes.tcl
Making ECO Changes Using Netlist Editing Commands
If the ECO changes are minimal, you can update the design by using netlist editing
commands given. If you are using the freeze silicon ECO flow, enable ECO changes in the
freeze silicon mode by setting the design.eco_freeze_silicon_mode  application option
to true, before you run the netlist editing commands.
For a list of netlist editing commands, see the Common Design Objects  topic in the Fusion
Compiler  Data Model User Guide.
Using ECO Scripts for Netlist Editing
The Fusion Compiler  tool supports using ECO scripts to make changes in the netlist
during design planning. You can use the
•
write_split_net_eco  command to push up the branching of a physical multiple-
fanout net to the top level
•
write_push_down_eco  command to push down a tree of standard cells one level
•
write_spare_ports_eco  command to create spare ports and nets on a child block
For more information, see the Generating ECO Scripts for Netlist Editing  topic in the
Fusion Compiler  Design Planning User Guide.
Resizing Cells
You can resize a cell by using the size_cell  command, as shown in the following
example:
fc_shell> size_cell U21 -lib_cell AND2X4
If you enable the freeze silicon mode by setting the design.eco_freeze_silicon_mode 
application option to true, by default, the size_cell  command checks if a compatible
Fusion Compiler™ User Guide
W-2024.09-SP3
1006

<!-- page 1007 -->

Chapter 15: ECO Flow
Adding Buffers on Nets
Feedback
spare cell is available within a distance of five times the unit site height before sizing the
cell. If a compatible spare cell is not available, the tool does not size the cell.
•
To control this distance, use the -max_distance_to_spare_cell  option.
•
To disable this feature, use the -not_spare_cell_aware  option.
Reverting Changes Made During Resizing
To revert the ECO changes made with the size_cell  command, use the
revert_cell_sizing  command. To include the sized cells that are adjacent to the
specified cell in the same row, use the -include_adjacent_sized_cells  option.
When you use this option, by default, the tool also reverts the cells that abut the
specified cell on either side, if they are also sized cells. However, if you use the
-adjacent_cell_distance  option, the tool recursively reverts the sized cells that are
adjacent to sized cells within the specified distance in the same row.
Adding Buffers on Nets
To add buffers on nets connected to specified pins, use the add_buffer  command.
Specify the following options when using the add_buffer  command:
•
-new_net_names: Specifies the names of the new nets to add. You must specify one
net name per buffer when adding buffers, and two net names per inverter pair when
adding inverter pairs.
•
-new_cell_names: Specifies the names of the new cells to be added. You must specify
one cell name per buffer when adding buffers, and two cell names per inverter pair
when adding inverter pairs.
•
-inverter_pair: Adds inverter pairs instead of buffer cells. If you specify this option,
you must supply a library cell that has an inverting output.
•
-respect_voltage_areas: Inserts buffers within the hierarchy of the voltage area
such that the buffer is physically in the layout. This option is mutually exclusive with the
-snap  option.
•
-no_of_cells: Specifies the number of buffer cells or inverter pairs to be inserted per
net.
•
-object_list: Specifies a list of nets, pins, or ports that must be buffered. The new
buffer cells or inverter pairs are placed close to the specified pins or ports if their cells
are placed.
Fusion Compiler™ User Guide
W-2024.09-SP3
1007

<!-- page 1008 -->

Chapter 15: ECO Flow
Adding Buffers on Routed Nets
Feedback
•
-lib_cell: Specifies the library cell to be used as buffer. In this case, the object is
either a named library cell or a library cell collection. This is a required option. This
option is mutually exclusive with buffer_lib_cell.
•
-snap: Puts the new buffer cells next to the target cell, then snaps the buffer cells to
the closest site, and flips the buffer cells when needed.
Adding Buffers on Routed Nets
To add buffers or pairs of inverters on a fully routed net, use the add_buffer_on_route 
command as described in the following topics:
•
Specifying the Net Names, Buffers Types, and Their Locations
•
Controlling How Buffers are Added
•
Specifying Settings for Multivoltage Designs
•
Specifying Settings for the Freeze Silicon ECO Flow
Specifying the Net Names, Buffers Types, and Their Locations
When you use the add_buffer_on_route  command, you must specify the following:
•
The net on which to add buffers
•
The type of buffers to add and where to add them on the net by using one of the
following methods:
◦
Adding Buffers in a Specified Configuration
◦
Adding Buffers at Specified Locations
◦
Adding Buffers at a Specified Interval
◦
Adding Buffers at an Interval That is a Ratio of the Net Length
◦
Adding Buffers on a Bus in a Specified Pattern
Fusion Compiler™ User Guide
W-2024.09-SP3
1008

<!-- page 1009 -->

Chapter 15: ECO Flow
Adding Buffers on Routed Nets
Feedback
Adding Buffers in a Specified Configuration
To add buffers in an exact configuration, specify the configuration of cells and their
locations by using the -user_specified_buffers  option.
With the -user_specified_buffers  option, you can add cells only on one net at a time.
You can insert different types of buffers or inverter pairs by using this option, but you
cannot combine both buffers and inverter pairs.
For each cell you add, use the {instance_name library_cell_name x y layer_name... }
format with the -user_specified_buffers  option to specify the
•
Instance name
•
Library cell to use
•
Coordinates of the exact location
•
Layer at that location with an existing routing shape to connect to
Instead of specifying the routing layer, you can have the tool automatically detect the
closest routing shape to that location by using the -detect_layer  option.
The following example adds two cells named ECO1 and ECO2 on net n22. The ECO1 cell
is of type BUF2, at location (100, 70), connecting to a routing shape on the M3 layer. The
ECO2 cell is of type BUF4, at location (150, 70), also connecting to a routing shape on the
M3 layer.
fc_shell> add_buffer_on_route net22 \
   -user_specified_buffers {ECO1 BUF2 100 70 M3 ECO2 BUF4 150 70 M3}
Adding Buffers at Specified Locations
To add buffers at specific locations of a net, specify
•
A list of one or more library cells to select from by using the -lib_cell  option
•
The exact locations by using the -location  option
With the -location  option, you must specify the x- and y-coordinates and a layer with
an existing routing shape at that location by using the {x1 y1 layer1 ....} format. Instead
of specifying the routing layer, you can have the tool automatically detect the closest
routing shape to that location by using the -detect_layer  option.
With this method, you can add cells only on one net at a time.
The following example adds the BUF1 library cell on the net1 net at location (100, 200)
and connects it to an existing route shape on the M4 layer.
fc_shell> add_buffer_on_route net1 -lib_cell BUF1 \
   -location {100 200 M4}
Fusion Compiler™ User Guide
W-2024.09-SP3
1009

<!-- page 1010 -->

Chapter 15: ECO Flow
Adding Buffers on Routed Nets
Feedback
By default, the tool uses eco_cell and eco_net as the name prefix of all new cells and
nets. To specify a name prefix for the new cells and nets, use the -cell_prefix  and
-net_prefix  options, respectively.
Adding Buffers at a Specified Interval
To add buffers to one or more nets at a specified interval, specify
•
A list of one or more library cells to select from by using the -lib_cell  option
•
The distance between the driver of the net and the first buffer by using the
-first_distance  option
•
The distance between the load pin of the net and the last buffer by using the
-last_distance  option
You must use the -last_distance  option with the -repeater_distance  option or the
-repeater_distance_length_ratio  option. You can also use the -last_distance 
option with the -first_distance  option. However, you cannot use it with the following
options:
◦
-location
◦
-user_specified_buffers
◦
-user_specified_bus_buffers
Note:
When you use the -last_distance  option, the value of the
eco.add_buffer_on_route.min_distance_buffer_to_load  application
option is ignored.
•
The interval between the buffers by using the -repeater_distance  option
Optionally, you can scale the distance between the buffers by
◦
Specifying a different scaling factor for each layer using the -scaled_by_layer 
option
◦
Using the ratio between the default width for the layer and the actual route width as
the scaling factor by specifying the -scaled_by_width  option
The following example adds the BUF1 library cell on the nets n2 and n5 at an interval of
150 microns. The distance between the driver and the first repeater cell is 100 microns.
fc_shell> add_buffer_on_route {n2 n5} -lib_cell BUF1 \
  -first_distance 100 -repeater_distance 150
Fusion Compiler™ User Guide
W-2024.09-SP3
1010

<!-- page 1011 -->

Chapter 15: ECO Flow
Adding Buffers on Routed Nets
Feedback
The following example adds the BUF2 library cell on the net n1 at an interval of 100
microns. The distance between the driver and the first repeater cell is 50 microns and the
last distance is 20 microns.
fc_shell> add_buffer_on_route -repeater_distance 100 \
  -first_distance 50 -last_distance 20 net1 -lib_cell BUF2
By default, the tool uses eco_cell and eco_net as the name prefix of all new cells and
nets. To specify a name prefix for the new cells and nets, use the -cell_prefix  and
-net_prefix  options, respectively.
Adding Buffers at an Interval That is a Ratio of the Net Length
To add buffers at an interval that is a ratio of the total net length, specify
•
A list of one or more library cells to select from by using the -lib_cell  option
•
The distance between the driver and the first buffer as a ratio of the total net length by
using the -first_distance_length_ratio  option
•
The distance between the buffers as a ratio of the total net length by using the
-repeater_distance_length_ratio  option
The following example adds the BUF1 library cell on the nets n3, n21, and n41 at an
interval that is 20 percent of the total net length. The distance between the driver and the
first repeater cell is 10 percent of the total net length.
fc_shell> add_buffer_on_route {n3 n21 n41} -lib_cell mylib/BUF1 \
  -first_distance_length_ratio 0.1 \
  -repeater_distance_length_ratio 0.2
By default, the tool uses eco_cell and eco_net ad the name prefix of all new cells and
nets. To specify a name prefix for the new cells and nets, use the -cell_prefix  and
-net_prefix  options, respectively.
Adding Buffers on a Bus in a Specified Pattern
To add buffers to the individual nets of a bus in a specific pattern, use the following steps:
1. Define buffer patterns for the nets of a bus by using the
create_eco_bus_buffer_pattern  command.
This command allows you to define patterns for staggering buffers on bused nets,
which prevent clumping and overlapping of buffers.
Table 77
Commands Associated With Bus Patterns
To do this
Use this command
Create bus patterns
create_eco_bus_buffer_pattern
Fusion Compiler™ User Guide
W-2024.09-SP3
1011

<!-- page 1012 -->

Chapter 15: ECO Flow
Adding Buffers on Routed Nets
Feedback
To do this
Use this command
Report information about bus patterns
report_eco_bus_buffer_patterns
Get a collection of buffer patterns
get_eco_bus_buffer_patterns
Remove bus patterns
remove_eco_bus_buffer_patterns
The following example creates the buffer pattern shown in Figure 229  for a horizontal
bus, where the first buffer is placed on the topmost net. The buffers are staggered
by a distance of 2, starting from the left, and the pattern is repeated after every three
buffers.
fc_shell> create_eco_bus_buffer_pattern -name top_left \
 -first_buffer top -measure_from left -distance 2 -repeat_after 3
Figure 229
Buffer Patterns for a Horizontal Bus
2
2
First buffer
The following example creates the buffer pattern shown in Figure 230  for a vertical bus,
where the first buffer is placed on the rightmost net. Starting from the top, the second
buffer is staggered by a distance of 2 from the first, the third a distance of 3 from the
second, and the fourth a distance 2 from the third. After that, the pattern is repeated.
fc_shell> create_eco_bus_buffer_pattern -name right_top \
   -first_buffer right -measure_from top \
   -user_specified_distance {2 3 2}
Fusion Compiler™ User Guide
W-2024.09-SP3
1012

<!-- page 1013 -->

Chapter 15: ECO Flow
Adding Buffers on Routed Nets
Feedback
Figure 230
Buffer Patterns for a Vertical Bus
2
3
First buffer
2
2. Add buffers on the nets of the bus by using the add_buffer_on_route 
-user_specified_bus_buffers  command.
For each group of buffers that you add on the bused nets, use the
{buffer_pattern_name library_cell_name x y .... } format with the
-user_specified_bus_buffers  option to specify the
◦
Name of the buffer pattern that you defined using the
create_eco_bus_buffer_pattern  command
◦
Library cell to use
◦
Coordinates of the location of the first buffer in the pattern
The following example adds a group of buffers of type BUF2 on the bus named data_A,
using a buffer pattern named BP1. The first buffer of the pattern is placed at location
(100, 70).
fc_shell> add_buffer_on_route [get_net data_A*] \
   -user_specified_bus_buffers {BP1 BUF2 100 70}
Fusion Compiler™ User Guide
W-2024.09-SP3
1013

<!-- page 1014 -->

Chapter 15: ECO Flow
Adding Buffers on Routed Nets
Feedback
Controlling How Buffers are Added
By default, the add_buffer_on_route  command
•
Adds buffers over all placement blockages, soft macros, and hard macros.
To prevent buffers from being placed over specific macro cells, use the
-dont_allow_insertion_over_cell  option.
Alternatively, you can prevent the buffers from being placed over all blockages and
macro cells by using the -respect_blockages  option. When you use this option,
you can specify a list of macro cells over which buffers are allowed by using the
-allow_insertion_over_cell  option.
•
Adds buffers on both global routed and detail routed nets.
To add buffers only on nets that are global routed only, without assigned tracks or detail
routing, use the -only_global_routed_nets  option.
•
Adds buffers at the lowest common level of hierarchy of the pins being driven by the
buffers.
To add the buffers on the highest possible level of hierarchy, use the
-on_top_hierarchy  option.
•
Does not add buffers on a route segment if it is necessary to create new ports because
of a difference in the logical and physical topology of the net.
To add buffers on such route segments by creating new ports, use the -punch_port 
option.
Specifying Settings for Multivoltage Designs
For multivoltage designs, to
•
Ensure that primary and secondary voltage areas are honored and cells are added
in logical hierarchies that are physically in the corresponding voltage areas, use the
-respect_voltage_areas  option with the add_buffer_on_route  command.
•
Specify different library cells for different voltage areas, use the
-voltage_area_specific_lib_cells  option and specify the list of library cells using
the {va1 lib_cell1 va2 lib_cell2 ...} format.
When you use this option, you must also use the -lib_cell  option.
•
Specify different single-rail and dual-rail library cells for different voltage areas, use
the -select_mv_buffers  option and specify the list of library cells by using the {va1
single_rail_lib_cell1 dual_rail_lib_cell1 va2 single_rail_lib_cell2 dual_rail_lib_cell2 ...}
format.
Fusion Compiler™ User Guide
W-2024.09-SP3
1014

<!-- page 1015 -->

Chapter 15: ECO Flow
Optimizing the Fanout of a Net
Feedback
When you use this option, you must also use the -lib_cell  option. For voltage areas
that you do not specify with this option, the tool uses library cells specified with the
-lib_cell  option. For the default voltage area, specify DEFAULT_VA as the voltage
area name.
•
Allow buffers on physical feedthrough nets of a voltage area, specify the voltage areas
with the -allow_physical_feedthrough_buffer  option.
This option can only be used with the -respect_voltage_areas  or
-voltage_area_specific_lib_cells  option, and the voltage area you specify must
be a primary voltage area.
After you run the add_buffer_on_route  command with this option, update
the supply net and power domain setting for the added buffers by using the
set_eco_power_intention  command.
•
Add cells within gas stations of specified supply nets, use the -respect_gas_station 
option and specify the supply net.
Gas stations are areas with a constant power supply. These areas used for buffering
nets that go through power domains that are powered down.
To specify the maximum allowed distance from the gas station to the added buffer, use
the -max_distance_route_to_gas_station  option.
Specifying Settings for the Freeze Silicon ECO Flow
When you set the design.eco_freeze_silicon_mode  application option to true  and run
the add_buffer_on_route  command in the freeze silicon mode, the tool checks if a spare
cell is available within a distance of five times the unit site height before adding a buffer. If
a spare cell is not available, the tool does not add the buffer.
•
To control this distance, use the -max_distance_to_spare_cell  option.
•
To disable this feature, use the -not_spare_cell_aware  option.
Optimizing the Fanout of a Net
During the timing ECO flow, you can add buffers to a net and optimize its fanout by using
the split_fanout  command.
With this command, you must specify
•
The net to optimize by specifying its name by using the -net  option or its driver by
using the -driver  option
•
The library cell to use by using the -lib_cell  option
Fusion Compiler™ User Guide
W-2024.09-SP3
1015

<!-- page 1016 -->

Chapter 15: ECO Flow
Reporting Available Sites for Placing ECO Cells
Feedback
•
The method in which to optimize the net by specifying one of the following:
◦
A maximum fanout constraints for the net by using the -max_fanout  option
◦
The load pins or ports to buffer by using the -load  option
When you use this option, you can specify the logical hierarchy to add the buffer by
using the -hierarchy  option.
In addition, you can
•
Add the buffers on the existing route topology of the net by using the -on_route  option
If you use this option with the -load  option, you cannot specify the -hierarchy  option.
•
Split the fanout of a routed net that is not fully connected to the terminals of the driver
or loads of the net by specifying a maximum distance between terminals of the driver or
load pins and the incomplete route using the -max_distance_for_incomplete_route 
option.
If the tool is unable to find a routed segment or finds more than one routed segment
within the specified distance from the unconnected terminal, it issues an error
message.
•
Avoid placement blockages and macro cells when placing buffers by using the
-respect_blockages  option
•
Specify a name prefix for the new cells and nets by using -cell_prefix  and
-net_prefix  options
By default, the tool uses eco_cell and eco_net as the name prefix for the new cells and
nets.
Reporting Available Sites for Placing ECO Cells
You can report sites available for placing ECO cells by using the
report_cell_feasible_space  command. By default, the tool reports the available
sites in the entire block. You can restrict the report to specific voltage areas by using
the -voltage_areas  option or to a specific rectangle or rectilinear area by using the
-boundary  option.
Identifying and Reverting Nonoptimal ECO Changes
You can identify if ECO changes made with the size_cell, add_buffer, and
add_buffer_on_route  commands can cause large displacements during ECO placement
and legalization by using the report_eco_physical_changes  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
1016

<!-- page 1017 -->

Chapter 15: ECO Flow
Placing ECO Cells
Feedback
You can revert the nonoptimal ECO changes made by the size_cell, add_buffer, and
add_buffer_on_route  commands by using the revert_eco_changes  command. To
specify the cells for which to revert the ECO changes, use the -cells  option.
Placing ECO Cells
For the unconstrained ECO flow, place the ECO cells by using the place_eco_cells 
command. This command derives the placement of each ECO cell based on the
connectivity and the delays associated with the cell. The tool then legalizes each ECO cell
to the closest unoccupied site. The existing cells are untouched to minimize the impact to
their placement.
To place
•
All unplaced cells, use the -unplaced_cells  option.
•
Specific cells, use the -cells  option.
•
Only the cells that have changed due to ECO operations, use the
-eco_changed_cells  option.
A cell is considered changed if the eco_change_status  attribute of the cell has one of
the following values:
◦
create_cell
◦
change_link
◦
add_buffer
◦
size_cell
When you run the eco_netlist  command, the tool automatically sets the
eco_change_status  attribute on the changed cells. If you update the design without
using the eco_netlist  command, you can manually set the eco_change_status 
attribute by using the set_attribute  command.
Controlling Placement When Using the place_eco_cells Command
The place_eco_cells  command places and legalizes each ECO cell based on the
connectivity and the delays associated with the cell.
You can control the placement of the ECO cells as follows:
•
To use the channels areas between macro cells for ECO placement, use the
-channel_aware  option.
By default, the command avoids channel areas during ECO placement.
Fusion Compiler™ User Guide
W-2024.09-SP3
1017

<!-- page 1018 -->

Chapter 15: ECO Flow
Placing ECO Cells
Feedback
•
To place ECO cells closer to fixed points, such as I/O pads or macro cells,
specify a weight for the nets connected to the fixed cells by using the
-fixed_connection_net_weight  option.
By default, nets connected to fixed cells have a weight of one. To place ECO cells
closer to fixed points, specify an integer value greater than one for the corresponding
net.
•
To prioritize specific nets during ECO placement by specifying net weights,
1. Specify net weights by using the set_eco_placement_net_weight  command.
2. Specify that the tool honors the net weights by using the -honor_user_net_weight 
option with the place_eco_cells  command.
To report the net weights you specify, use the report_eco_placement_net_weight 
command.
•
To create virtual connections for ECO cells and use them during ECO placement,
instead of the actual connections,
1. Create virtual connections by using the create_virtual_connection  command
2. Use these virtual connections during ECO placement by using the
-use_virtual_connection  option with the place_eco_cells  command.
The following example creates virtual connections for the inputs and output of the cell
named ECO17 and performs ECO placement using these virtual connections:
fc_shell> create_virtual_connection -name VC_0 \
   -pins {U1/Y ECO17/A}
fc_shell> create_virtual_connection -name VC_1 \
   -pins {U2/Y ECO17/B}
fc_shell> create_virtual_connection -name VC_2 \
   -pins {ECO17/Y D17_OUT} -weight 3
fc_shell> place_eco_cells -cells ECO17 -use_virtual_connection
To remove virtual connections you have created, use the
remove_virtual_connections  command. To query virtual connections, use the
get_virtual_connections  command.
•
To ignore high-fanout nets connected to ECO cells that exceed a specific threshold,
use the -max_fanout  option with the place_eco_cells  command.
•
To ignore the connections of specific pins on ECO cells, use the
-ignore_pin_connection  option with the place_eco_cells  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
1018

<!-- page 1019 -->

Chapter 15: ECO Flow
Placing ECO Cells
Feedback
Controlling Legalization When Using the place_eco_cells
Command
After placing the ECO cells, the place_eco_cells  command legalizes each ECO cell to
the closest unoccupied site. The existing cells are untouched to minimize the impact to
their placement.
You can control the legalization of the ECO cells by using one of the following methods:
•
To not legalize the cells after ECO placement, use the -no_legalize  option.
•
To perform legalization only, use the -legalize_only  option.
•
To specify the mode in which to legalize, use the -legalize_mode  option with one of
the following settings:
◦
free_site_only
When you specify this setting, the default, the tool legalizes the ECO cells on free
sites without moving preexisting cells. An ECO cells can have a large displacement,
if a free site is unavailable nearby.
◦
allow_move_other_cells
When you specify this setting, the tool legalizes the ECO cells to the nearest legal
location by moving preexisting cells.
◦
minimum_physical_impact
When you specify this setting, the tool first legalizes the ECO cells the can be
legalized to a free site nearby without moving preexisting cells. For the ECO cells
that do not have a free site nearby, the tool legalizes them by moving preexisting
cells.
•
To specify a displacement threshold for legalization, use the
-displacement_threshold  option.
When you use the -displacement_threshold  option, you can also use the
-max_displacement_threshold  option to specify a second displacement threshold
that is larger than the value specified with the -displacement_threshold  option.
How the tool uses these displacement thresholds depends on the setting you use for
the -legalize_mode  option as follows:
◦
free_site_only
When you specify this setting, the tool legalizes the ECO cells that have available
free sites within the specified displacement threshold.
Fusion Compiler™ User Guide
W-2024.09-SP3
1019

<!-- page 1020 -->

Chapter 15: ECO Flow
Placing ECO Cells
Feedback
If the displacement of an ECO cell exceeds this threshold, the tool does not legalize
the cell. It creates a collection named epl_legalizer_rejected_cells that consists of
such ECO cells that are not legalized.
You can subsequently legalize the ECO cells in the epl_legalizer_rejected_cells
collection by using the following command:
fc_shell> place_eco_cells
   -legalize_mode allow_move_other_cells \
   -legalize_only -cells $epl_legalizer_rejected_cells
This command moves existing cells to find legal locations for the ECO cells in the
collection named epl_legalizer_rejected_cells.
If you also specify the -max_displacement_threshold  option with
-displacement_threshold  option, the tool also creates a collection named
epl_max_displacement_cells that consists of ECO cells with a displacement larger
than that specified by this option. The collection epl_max_displacement_cells is
a subset of the collection epl_legalizer_rejected_cells and its cells are also not
legalized.
You can use the -max_displacement_threshold  option to identify ECO cells with
a very large displacement, for which you want to reject the ECO changes.
◦
allow_move_other_cells
When you specify this setting, you cannot specify the -displacement_threshold 
and -max_displacement_threshold  options.
◦
minimum_physical_impact
When you specify this setting, the tool first legalizes the ECO cells that have
available free sites within the specified displacement threshold.
If the displacement of an ECO cell exceeds this threshold, the tool legalizes them
by moving preexisting cells.
If you also specify the -max_displacement_threshold  option, the tool does not
legalize the cells that exceed this maximum displacement threshold specified with
this option and the tool creates a collection named epl_max_displacement_cells
that consists of ECO cells with a displacement larger than that specified by this
option. You can use the -max_displacement_threshold  option to identify ECO
cells with a very large displacement, for which you want to reject the ECO changes.
•
To specify the types of filler cells that can be removed during legalization, use the
-remove_filler_references  option.
Fusion Compiler™ User Guide
W-2024.09-SP3
1020

<!-- page 1021 -->

Chapter 15: ECO Flow
Placing and Mapping ECO Cells to Spare Cells
Feedback
When you use this option, the filler cells are removed if they do not have a fixed
placement and they overlap with ECO cells. By default, the tool does not remove any
filler cells when legalizing ECO cells.
•
To enable Advanced Legalizer and remove the filler cells that have violations, set the
place.legalize.enable_advanced_legalizer  application option to true.
When you specify this setting, the filler cells that have violations are removed after
legalizing ECO cells. Using the -remove_filler_references  option with this
application option set to true  results in the legalizer engine removing only those fillers
that are specified by this option.
The -min_filler_distance  option is ignored when you use the
place.legalize.enable_advanced_legalizer  application option.
Placing ECO Cells With Minimal Physical Impact (MPI)
To minimize the disturbance to the existing placement during ECO placement, use the
following options with the place_eco_cells  command:
•
-legalize_mode minimum_physical_impact
•
-max_displacement_threshold
•
-remove_filler_references
Placing and Mapping ECO Cells to Spare Cells
For the freeze silicon ECO flow, place and map the ECO cells to spare cells by using the
place_freeze_silicon  command. By default, this command places and maps all ECO
cells. To place and map specific ECO cells, use the -cells  option. The following example
places and maps the ECO cells named ECO1, ECO2, and ECO3:
fc_shell> place_freeze_silicon -cells {ECO1 ECO2 ECO3}
This command places each ECO cell and maps it to the nearest matching spare cell. Cells
that are deleted as a result of the ECO changes are not removed from the design. They
are converted to spare cells and remain in the design.
When you use the place_freeze_silicon  command, you can
•
Place the ECO cells by the target spare cells, but not map them to the spare cells, by
using the -no_spare_cell_swapping  option
This feature allows you to place the ECO cells and analyze the QoR before you map
them.
Fusion Compiler™ User Guide
W-2024.09-SP3
1021

<!-- page 1022 -->

Chapter 15: ECO Flow
Placing and Mapping ECO Cells to Spare Cells
Feedback
•
Map the spare cells that are already placed by the target spare cells by using the
-map_spare_cells_only  option.
•
Generate an ECO cell to spare cell mapping file by using the -write_map_file 
command.
You can edit the mapping file, if necessary, and map the ECO cells by using the
map_freeze_silicon  command.
•
Specify a minimum distance between ECO cells that are mapped to programmable
filler cells by using the -min_filler_distance  option.
Specifying Mapping Rules for Programmable Spare Cells
You can define mapping rules for programmable spare cells to control the
•
Overlapping of spare cells and PG nets
•
Splitting of multiple-height and merging of single-height spare cells
•
Compatibility of the different types of spare cells
To do so, use the set_programmable_spare_cell_mapping_rule  command before you
run the place_freeze_silicon  command.
To report or remove the mapping rules you specify, use the
report_programmable_spare_cell_mapping_rule  command.
Mapping ECO Cells to Specific Spare Cells
To map an ECO cell to a specific spare cell, use the map_freeze_silicon  command.
Specify the ECO cell name and the corresponding spare cell name by using the
-eco_cell  and -spare_cell  options. The following example maps the ECO cell named
ECO1 to the spare cell named spare_1:
fc_shell> map_freeze_silicon -eco_cell ECO1 -spare_cell spare_1
You can specify the ECO cell to spare cell mapping by using a map file and specifying this
map file name by using the -map_file  option with the map_freeze_silicon  command.
The map file has the following format:
ECO_cell_1   spare_cell_1
ECO_cell_2   spare_cell_2
...      ...
Fusion Compiler™ User Guide
W-2024.09-SP3
1022

<!-- page 1023 -->

Chapter 15: ECO Flow
Updating Supply Nets for ECO Cells
Feedback
Mapping ECO Cells to Logically Equivalent Spare Cells
When the tool maps an ECO cell, it looks for a spare cell with the same library cell name.
If it is unable to find such a spare cell, the ECO cells remains unmapped. To identify and
map such ECO cells to logically equivalent (LEQ) spare cells, use the following steps:
1. Identify the ECO cells that do not have matching spare cells by using the
check_freeze_silicon  command.
2. Find logically equivalent spare cells for these ECO cells by using the
create_freeze_silicon_leq_change_list  command.
Specify
◦
The names of the unmapped ECO cells by using the -cells  option
◦
A name for the output file by using the -output  option
This output file is a Tcl script with netlist editing commands. The commands replace
each ECO cell with logically equivalent spare cells, which can be a
▪
Single spare cell with the same logical functionality, but a different library cell
name
▪
Combination of up to two spare cells that give the same logical functionality
3. View the output Tcl file to ensure that the ECO mapping is satisfactory, and edit it if
necessary.
4. Source the Tcl file in the tool to replace the ECO cells with their logical equivalents.
Updating Supply Nets for ECO Cells
To update the supply nets for ECO cells, use the eco_update_supply_net  command.
By default, it updates the supply nets for all cell added by using the following ECO
commands:
•
size_cell  in freeze-silicon mode
•
add_buffer
•
add_eco_repeater
•
split_fanout
•
add_buffer_on_route
To update the supply nets for specific cells, use the eco_update_supply_net -cells 
command.
Fusion Compiler™ User Guide
W-2024.09-SP3
1023

<!-- page 1024 -->

Chapter 15: ECO Flow
Recording the Changes Made to a Layout
Feedback
Recording the Changes Made to a Layout
You can record the changes you make to a layout and generate a Tcl file containing the
changes by using the record_layout_editing  command, as shown in the following
example:
fc_shell> record_layout_editing -start
fc_shell> remove_shapes RECT_32_0
fc_shell> record_layout_editing -stop -output layout_changes1.tcl
You can make the following layout changes:
•
Create or remove layout objects by using Tcl commands
•
Set attributes by using the set_attribute  command
•
Move or resize objects by using the GUI
With this feature, multiple users can make ECO changes to different parts of a layout in
parallel. Each user can output a Tcl file that contains the layout changes they make by
using the record_layout_editing  command, and all the Tcl files can be applied to the
original layout.
Performing Prerequisite Check for Group Repeater Insertion and
Placement
Use the -check_prerequisites  option of the place_group_repeaters  or
add_group_repeaters  command to perform a prerequisite check for a design. This
prerequisite check detects the design errors at the beginning of the command flow.
•
For the place_group_repeaters  command, use the -check_prerequisites  option
with the following options to provide necessary information for the check:
place_group_repeaters
   -cells | -repeater_groups
   [-lib_cell_input]
   [-lib_cell_output]
   -check_prerequisites
•
For the add_group_repeaters  command, use the -check_prerequisites  option with
the following options to provide necessary information for the check:
add_group_repeaters
   -nets | -bundles
   [-lib_cell_input]
   [-lib_cell_output]
   -check_prerequisites
Fusion Compiler™ User Guide
W-2024.09-SP3
1024

<!-- page 1025 -->

Chapter 15: ECO Flow
Adding a Group of Repeaters
Feedback
•
The prerequisite check validates the following in a design and search region:
◦
Site rows are present in the design.
◦
Each net has only one driver and can have multiple loads.
◦
Locations of pins or ports are assigned.
◦
For pins on standard cells, the standard cells are placed.
◦
Supernets must be routed.
◦
Route ends must not be more than 5 μm away from the driver, load pins, or ports in
the search region.
◦
The routes are defined for a driver or load in the search region.
◦
Load is connected to a driver.
◦
When the end of a route is open, no other route of the same net is present in the
vicinity of the pin or port.
◦
Routes must be assigned to the net of the supernet driver pin.
◦
Vias must be created for routes.
◦
Repeaters have a physical library cell.
The following example shows the usage of -check_prerequisites  option using the
add_group_repeaters  command:
fc_shell> add_group_repeaters -bundles bundle_wo_load \
   -lib_cell ref_lib1/libCell1 -lib_cell_input A -lib_cell_output X \
   -repeater_distance 10 -check_prerequisite
Error: The net net_wo_load does not have loads. (ECO-329)
Error: The cell driver1 of the pin driver1/X is not placed. (ECO-331)
Error: 0
        Use error_info for more info. (CMD-013)
Adding a Group of Repeaters
To add a group of repeaters, use the add_group_repeaters  command as described in the
following sections:
•
Defining a group of repeaters
•
Grouping a list of repeaters
•
Setting Constraints for a Group of Repeaters
•
Adding Voltage Area Aware Group Repeaters
Fusion Compiler™ User Guide
W-2024.09-SP3
1025

<!-- page 1026 -->

Chapter 15: ECO Flow
Adding a Group of Repeaters
Feedback
•
Reporting the Constraints Assigned to a Group of a Repeaters
•
Removing Constraints for a Group of Repeaters
•
Placing Group Repeaters Before Routing
•
Performing On Route Placement of Repeaters
•
Placing Group Repeaters For Multibit Registers
•
Specifying Locations for Repeater Groups
•
Allowing Repeater Groups Over Macros
•
Specifying Cut Space and Cut Distance for Repeater Groups
•
Specifying Horizontal and Vertical Spacing for Repeater Groups
•
Specifying Library Cells as Repeaters
•
Avoiding Overlapping Repeaters With Existing Tap Cells
•
Avoiding Crosstalk During Group Repeater Insertion
•
Previewing Repeater Groups
•
Unplacing the Repeaters
•
Removing Repeater Groups
Defining a group of repeaters
To define a group of repeaters for cutline support, use the set_repeater_group  or
create_repeater_groups  command.
The following examples show the command usage.
set_repeater_group -group_id group_id \
   -check_connection  \
   [-cells cell_list] \
   [-cutline { {{x1 y} {x2 y}} | {{x y1} {x y2}} }] \
   [-driver_group_id group_id] \
   [-path_drivers pin_port_list] \
   [-path_loads pin_port_list] \
   [-override]
   [-lib_cell_input string]
   [-lib_cell_output string]
   [-clear]
Fusion Compiler™ User Guide
W-2024.09-SP3
1026

<!-- page 1027 -->

Chapter 15: ECO Flow
Adding a Group of Repeaters
Feedback
Grouping a list of repeaters
To automatically group a list of repeaters or repeaters of supernets, use the
create_repeater_groups  command.
This command takes a list of repeaters, a list of supernets, or bundles of supernets and
returns a list of repeater groups created by the set_repeater_group  command.
The command supports both single load and multiple loads supernets.
create_repeater_groups -supernets supernet_list | \
   -supernet_bundles supernet_bundle_list | \
   -cells cell_list \
   -lib_cells lib_cell_list \
   [-lib_cell_input lib_pin] \
   [-lib_cell_output lib_pin] \
   [-group_pin_spacing spacing] \
   [-ignore_pin_layers]
Setting Constraints for a Group of Repeaters
To define the constraints for a group of repeaters, use the
set_repeater_group_constraints  command.
The set_repeater_group_constraints  command has a lower priority
than the corresponding command options in the add_group_repeaters  and
place_group_repeaters  commands.
set_repeater_group_constraints -type type_list \
   [-horizontal_repeater_spacing spacing] \
   [-vertical_repeater_spacing spacing] \
   [-layer_cutting_distance layer_scale_list]
Adding Voltage Area Aware Group Repeaters
Voltage area aware group repeaters choose legal library cells for repeaters based on the
corresponding voltage area and updates supply nets for repeaters to meet multivoltage
constraints. You can use the add_group_repeaters  command with specific options to
add voltage area aware group repeaters in three different ways, depending on the design
methodology:
•
When the design is single-rail buffer only, use the -va_aware  option
fc_shell> add_group_repeaters -lib_cell <lib_cell> -va_aware
•
When the design is single-rail buffer based on voltage area, use the
-voltage_area_specific_lib_cell  option
Fusion Compiler™ User Guide
W-2024.09-SP3
1027

<!-- page 1028 -->

Chapter 15: ECO Flow
Adding a Group of Repeaters
Feedback
fc_shell> add_group_repeaters -lib_cell <default_lib_cell> \
   -voltage_area_specific_lb_cell {{VA1 libcell1}} {{VA2 libcell2}}
•
When the design is single- and dual-rail buffers, use the -select_mv_buffer  option
fc_shell> add_group_repeaters -lib_cell <default_lib_cell> \
   -select_mv_buffer {{VA1 SingleRail1 DualRail1}} \
   {{VA1 SingleRail2 DualRail2}}
Voltage area aware group repeaters help resolve multivoltage violations by choosing the
library cell based on voltage area and repeater location.
Reporting the Constraints Assigned to a Group of a Repeaters
To report the constraints that were assigned to a group of repeaters
using the place_group_repeaters, add_group_repeaters,
or set_repeater_group_constraints  commands, use the
report_repeater_group_constraints  command. For example:
fc_shell> report_repeater_group_constraints
Removing Constraints for a Group of Repeaters
To remove the constraints that were assigned to a group of repeaters, use
remove_repeater_group_constraints  command. For example:
fc_shell> remove_repeater_group_constraints -type type_list
Placing Group Repeaters Before Routing
Use the preplace_group_repeaters  command to place the group repeaters before the
routing. This command places the group repeaters either in an ascending or descending
order, default is ascending. The ascending order means that the command places the cells
in a group from the lowest or left-most available track to the highest or right-most track.
Note:
A FAA-Base-Beta license is required to run the preplace_group_repeaters 
command.
You must specify either the cell collections or group IDs of the group repeaters.
The following example places group repeaters when the cell collections are specified.
fc_shell> preplace_group_repeaters     \
   -repeater_group_locations { { $cellGroup1, M2, {720 363.5}, \
    north, descending} {$cellGroup2, M2, {920 363.5}, east, ascending} \
Fusion Compiler™ User Guide
W-2024.09-SP3
1028

<!-- page 1029 -->

Chapter 15: ECO Flow
Adding a Group of Repeaters
Feedback
   {$cellGroup3, M2, {1230 328.5}, east, ascending} \
   {$cellGroup4, M2, {1430 328.5}}, east}
The following example places group repeaters when the group ID is specified.
fc_shell> preplace_group_repeaters \
   -repeater_group_locations { { 1,M2, {720 363.5}, south, ascending} \
   {2, M2, {920 363.5},west, ascending} {3, M2, {1230 328.5}, \
   south, ascending} {4, M2, {1430 328.5}, west, descending}}
Performing On Route Placement of Repeaters
To perform on route placement of interconnect repeaters, use the
place_group_repeaters  command.
place_group_repeaters \
   -cells cell_list | -repeater_groups group_id_list \
   [-lib_cell_input pin_name] \
   [-lib_cell_output pin_name] \
   [-max_distance_for_incomplete_route distance] \
   [-first_distance distance] \
   [-last_distance distance] \
   [-blockage_aware] \
   [-horizontal_repeater_spacing spacing] \
   [-vertical_repeater_spacing spacing] \
   [-layer_cutting_distance layer_scale_list]
   [-verbose]
Placing Group Repeaters For Multibit Registers
To place group repeaters for multibit registers, use the create_repeater_groups 
command with the -multi_bit  option with the following command options:
create_repeater_groups
 -cells | -supernet_bundles | -supernets
 -multi_bit
 -pin_mapping {{lib_cell1 {inp1 outp1} {inp2 outp2}…}
The -multi_bit  option determines the order of a multibit repeater based on the path
driver and creates the repeater groups for the multibit repeaters. In a design, when a net
has no route defined, this option places the group repeaters based on their location.
To verify the support for multibit register placement, use the following command:
fc_shell> preplace_group_repeater
   -repeater_group_locations repeater_group_location_list
The format for the repeater_group_location_list  argument is
Fusion Compiler™ User Guide
W-2024.09-SP3
1029

<!-- page 1030 -->

Chapter 15: ECO Flow
Adding a Group of Repeaters
Feedback
{ {cell_collection, layer, location, potential routing direction, placing 
 order} ...}
or
 { {group_id, layer, location, potential routing direction, placing 
 order} ...}.
Specifying Locations for Repeater Groups
Use one of the following mutually exclusive options to control repeater group location:
•
-repeater_distance  specifies the distance between repeater groups. This option
supports the following additional options:
◦
-first_distance  specifies the distance between the driver and the center of the
first repeater group.
◦
-min_distance_repeater_to_load  specifies the minimum distance between the
last repeater group and the load. The default is one half of the value specified for
the -repeater_distance  option.
◦
-tolerance  specifies the maximum delta distance over the value specified for
-repeater_distance. The default is 5 μm.
•
-relative_distance  specifies the distance between the driver and the first repeater
group, the distance between the first and second repeater groups, the distance
between the second and third repeater group, and so on.
•
-location  specifies the location of the center of each repeater group.
•
-number_of_repeater_groups  specifies the total number of repeater groups to be
inserted evenly along the route.
•
-cutlines  specifies the location pairs that define the cutlines. Cutlines must be
perpendicular to the routes and the repeater groups are centered around the cutlines.
Allowing Repeater Groups Over Macros
Use the -allow_insertion_over_block  option to allow repeater groups to be added on
top of soft or hard macros.
Note:
If the repeater cell is an inverter, you are responsible for ensuring logical
correctness.
Fusion Compiler™ User Guide
W-2024.09-SP3
1030

<!-- page 1031 -->

Chapter 15: ECO Flow
Adding a Group of Repeaters
Feedback
Specifying Cut Space and Cut Distance for Repeater Groups
Use one of the following mutually exclusive options to control cutting for repeater groups:
•
-layer_cutting_spacing  specifies the cut space of the routes to the driver pin. The
cut starts from the driver side.
•
-layer_cutting_distance  specifies the cut distance from the repeater center to the
input and output routes.
Specifying Horizontal and Vertical Spacing for Repeater Groups
Use one of the following mutually exclusive options to control spacing for repeater groups:
•
-horizontal_repeater_spacing  specifies the horizontal spacing between repeaters
by cell site width.
•
-vertical_repeater_spacing  specifies the vertical spacing between repeaters by
site row height.
Specifying Library Cells as Repeaters
Use the -lib_cell  option to specify a library cell as a repeater. This option supports the
following additional options:
•
-lib_cell_input  specifies the input pin of the library cell to connect, if it has multiple
inputs.
•
-lib_cell_output  specifies the output pin of the library cell to connect, if it has
multiple outputs.
Avoiding Overlapping Repeaters With Existing Tap Cells
Use the -honor_special_cell  option to avoid overlapping with existing tap cells when
inserting repeaters.
Avoiding Crosstalk During Group Repeater Insertion
The crosstalk management is only supported in the create_group_repeaters_guidance 
and add_group_repeaters  commands flow.
Fusion Compiler™ User Guide
W-2024.09-SP3
1031

<!-- page 1032 -->

Chapter 15: ECO Flow
Adding a Group of Repeaters
Feedback
The flow to avoid crosstalk during group repeater insertion is as follows:
1. Use the following command to query interleaving groups:
create_group_repeaters_guidance -net 
 -number_of_interleaving_groups number
By default, the number  argument is set to 1.
For example, if the value of the number  is 2, one net group is separated into two
interleaving net groups.
2. Use the following command to manage crosstalk during group repeater insertion:
add_group_releaters
   -nets | -bundles
   -first_distance_of_net_groups
       { {group_id1 $first_dist1} {group_id2
   $first_dist2} …}
     -repeater_distance $dist
or
add_group_releaters
    -nets | -bundles
    -cutlines_of_net_groups
       { {group_id1 $cutline_list1} {group_id2 $cutline_list2} …}
◦
If the option -first_distance_of_net_groups  is specified, the command groups
the nets based on the existing group IDs on nets and inserts repeaters based on
the specified first distance for the various net groups. The repeater distance is same
for all net groups.
◦
If the option -cutlines_of_net_groups  is specified, the command groups the
nets based on the existing group IDs of the nets and inserts repeaters based on the
cutlines for the various net groups.
Previewing Repeater Groups
Use the -preview  option to preview repeater group locations before insertion. The
repeaters are represented by annotation objects at the same locations where they are to
be inserted, with the same width and height as a repeater lib cell, and with the group ID
eco_preview_id.
Note:
Before previewing the repeater groups again, you must first remove
the annotation objects using either the gui_remove_annotations  or
gui_remove_all_annotations  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
1032

<!-- page 1033 -->

Chapter 15: ECO Flow
Querying Group Repeater
Feedback
Unplacing the Repeaters
To unplace the previous placement of repeaters, use the unplace_group_repeaters 
command.
unplace_group_repeaters \
   -cells cell_list | -repeater_groups group_id_list \
   [-lib_cell_input pin_name] \
   [-lib_cell_output pin_name]
Removing Repeater Groups
To remove a group of repeaters, use the remove_eco_repeater  command. The nets are
restored to their original names and routes shapes.
Querying Group Repeater
The group repeater query commands provide improved ease of use for interconnect
repeater while planning. The group repeater query
•
Provides capability to query group repeater path info
•
Supports cross-session query operation
•
Supports query operation before group repeater placement
To query the group repeater during planning, you must be familiar with the following key
information
•
Cells of a repeater group
•
Cutline of a repeater group
•
Group virtual connection
If a group has either driver group or path drivers, then it is categorized as group virtual
connection. Cell connection between groups depend on cell order in a group.
The following topics describe the steps in this flow
•
Performing Auto Grouping Flow
•
Performing Manual Grouping Flow
•
Cell Input Mode
Fusion Compiler™ User Guide
W-2024.09-SP3
1033

<!-- page 1034 -->

Chapter 15: ECO Flow
Querying Group Repeater
Feedback
Performing Auto Grouping Flow
Auto repeater group creation allows you to derive virtual connections for register
paths. For repeater group input mode, place_group_repeaters  applies cutline based
placement. You must specify cutline for each group. Repeaters are placed based on the
intersection point between cutline and route.
Build connectivity based on real connections for target cells.
1. To group a list of repeaters or repeaters of supernets, use the
create_repeater_groups  command. Also, specify the constraint option.
The command automatically performs cell grouping and groups virtual connection with
the following attributes:
◦
group_repeater_driver
◦
group_repeater_loads
◦
pin_pair
◦
group_id
2. Verify the path with the get_attribute, report_repeater_group, and
get_repeater_path_info  commands. The get_attribute  command reports the
attributes of the group_repeater_driver  or group_repeater_loads  command.
The command report_repeater_groups  reports group information for specified
groups or all groups, and reports repeater paths for all groups if -verbose  is on. The
get_repeater_paths_info  command returns cells on repeater paths that include
input cells.
3. Specify the cutline for a group manually with the set_repeater_group -group_id-
cutline  command.
4. Place interconnect repeaters on route with cutline for input repeater groups.
Performing Manual Grouping Flow
Auto grouping is based on the create_repeater_groups  command. Use manual
grouping in case the auto grouping command result does not meet the requirement.
Check your target cell connection before placement. Perform the following steps for
manual grouping:
1. Group your cells by -cells, cell order intends the cell connection.
2. Define group virtual connection by -driver_group_id or -path_drivers.
3. Specify the cutline by -cutline.
Fusion Compiler™ User Guide
W-2024.09-SP3
1034

<!-- page 1035 -->

Chapter 15: ECO Flow
Swapping Variant Cell
Feedback
1. To define register path connections (virtual connection) for each set of repeater groups,
use the set_repeater_group  command.
◦
To check cell connection before placement, use the set_repeater_group 
-check_connection  command. If the cell connection is not placed as expected,
repeat a reset repeater group for desired cell connection. It also adds new options
to record pin pair for the -check_connection  option. The pin_pair  option is used
to find cell real connection based on specified lib cell pin name.
2. Verify the path with the get_attribute, report_repeater_group, and
get_repeater_path_info  commands. The get_attribute  command reports the
attributes of the group_repeater_driver  or group_repeater_loads  commands. The
report_repeater_groups  command reports group information for specified groups or
all groups, and reports repeater paths for all groups if -verbose  is on. The command
get_repeater_paths_info  returns cells on repeater paths that include input cells.
3. Check and report invalid paths based on real connection with the
set_repeater_group -check connection  command.
4. Place interconnect repeaters on route with cutline for input repeater groups.
Cell Input Mode
Cell input mode enables to set distance based on route placement. By default, repeaters
are placed based on even distance on route for one repeater path. This mode allows you
to set the -first_distance  or -last_distance  option to control the distance at driver
side or load side.
1. Use the place_group_repeaters -cells -blockage_aware  command, to
internally enable auto grouping . To internally enable auto grouping use the
create_repeater_groups -cells  command and derive cutline based on distance.
Then, define repeater group by using the set_repeater_group -group_id -cutline 
command,
After placing group repeaters, you can query repeater groups using the
report_repeater_groups  command and repeater paths info using the
get_repeater_paths_info  command.
2. To establish cell connection based on real connection and apply distance based
placement, use the place_group_repeaters -cells  command. No repeater group is
created.
Swapping Variant Cell
The add_group_repeater  and place_group_repeater  commands support variant cell in
group repeater insertion and placement.
Fusion Compiler™ User Guide
W-2024.09-SP3
1035

<!-- page 1036 -->

Chapter 15: ECO Flow
Swapping Variant Cell
Feedback
The following topics describe the steps in this flow
•
Setting Constraints of Variant Cell
•
Setting Application Option
•
Grouping Variant Cell
•
Running and Placing Group Repeaters
•
Troubleshooting
Setting Constraints of Variant Cell
To set the constraints of variant cell:
1. Use the set_repeater_group_constraints -type variant_cell_swapping 
command to set the variant for cell swapping.
2. Use the report_repeater_group_constraints  command to view the report of the
repeater group constraint settings, after setting the variant for cell swapping. The report
provides the
◦
Track pattern of the variant cell group
◦
Variant site ids
◦
Honor cell group not sharing timing
◦
First track alignment
3. Use the remove_repeater_group_constraints  command to remove the constraints
and reset the settings based on the report.
Setting Application Option
To set application option before using the add group repeaters  and
place_group_repeaters  commands, use the set_app_option -name 
eco.placement.variant_cell_swapping -value true  command.
Based on the requirement, you can plan the variant cell flow. The rules of variant reference
swapping differ in various variant cell flows. By default, the variant cell support in the
eco_change_legal_reference  command detects the variant mode and settings
automatically.
The eco_change_legal_reference  command checks whether the current reference of
the cell is legal or illegal for the placed location. If it is illegal, the command attempts to find
a legal reference from its variant cell group defined to swap with the illegal one.
Fusion Compiler™ User Guide
W-2024.09-SP3
1036

<!-- page 1037 -->

Chapter 15: ECO Flow
Swapping Variant Cell
Feedback
To use the variant cell features directly for other cells, use the
eco_change_legal_reference  command.
For complicated scenarios, you can switch the variant mode and tune the settings
manually. Following are the new application options for variant cell support:
•
To set variant mode for different customers and different design flows, use the
set_app_options -name eco.placement.variant_cell_group_mode -value 
command.
•
To honor the variant cell groups, which are not sharing
timing view, use the set_app_options -name 
eco.placement.honor_cell_group_not_sharing_timing -value  command.
Grouping Variant Cell
In the same variant cell group, the library cell variants differ from the master-variant only in
mask color (or small geometry), while the timing data is same for these variants.
The variant cell feature supports the following
•
track_pattern mode
•
siteId_based mode
track_pattern mode
To specify the first metal layer for track alignment checking in track_pattern mode, use the
set_app_options -name eco.placement.first_track_alignment_layer -value 
name  command.
Figure 231  shows the cell group with two variants.
Fusion Compiler™ User Guide
W-2024.09-SP3
1037

<!-- page 1038 -->

Chapter 15: ECO Flow
Swapping Variant Cell
Feedback
Figure 231
Cell Group With Two Variants
Based on the first track offset of library cells and the pitch value, you can define and derive
the variant library cell types, which start from 0.
Figure 232  shows variant type id definition.
Figure 232
Variant Type id Definition
Fusion Compiler™ User Guide
W-2024.09-SP3
1038

<!-- page 1039 -->

Chapter 15: ECO Flow
Swapping Variant Cell
Feedback
You can detect the variant type id for target cell current location. You can also check if
the current reference is legal or illegal. If it is not legal, select the legal reference from cell
group and swap it.
Figure 233  shows the check and swap with legal reference for target cell.
Figure 233
Check and Swap With Legal Reference for Target Cell.
siteId_based mode
The variant mapping and flipped mapping information are defined in the cell group.
Following is an example of the report_cell_groups  command.
Figure 234  shows the cell group definition for mapping id and flipped mapping id.
Fusion Compiler™ User Guide
W-2024.09-SP3
1039

<!-- page 1040 -->

Chapter 15: ECO Flow
Swapping Variant Cell
Feedback
Figure 234
Cell Group Definition for Mapping id and Flipped Mapping id
There are two sub flows for siteId_based mode: 2-Variants and N-Variant.
Figure 235  shows the 2-Variants and N-Variants sub flows in siteId_based mode
Fusion Compiler™ User Guide
W-2024.09-SP3
1040

<!-- page 1041 -->

Chapter 15: ECO Flow
Swapping Variant Cell
Feedback
Figure 235
2-Variants and N-Variants Sub Flows in siteId_based Mode
Each variant reference has both legal mapping id and flipped mapping id.
Figure 236  shows the variant mapping and flipped mapping id.
Fusion Compiler™ User Guide
W-2024.09-SP3
1041

<!-- page 1042 -->

Chapter 15: ECO Flow
Swapping Variant Cell
Feedback
Figure 236
Variant Mapping and Flipped Mapping id
For variant siteId, you can get the cycle  and offset  from site rows first, then use the cell
placed location to do the calculation.
Figure 237  shows the calculation for variant siteId
Fusion Compiler™ User Guide
W-2024.09-SP3
1042

<!-- page 1043 -->

Chapter 15: ECO Flow
Swapping Variant Cell
Feedback
Figure 237
Calculation for Variant siteId
Running and Placing Group Repeaters
Use the add_group_repeaters  and place_group_repeaters  commands to display the
summary report for variant cell swapping in command cell collections.
Troubleshooting
Table 78  lists the messages of group repeater placement and insertion for the problems
encountered during defining the group repeaters.
Table 78
Group Repeater Placement and Insertion Troubleshooting
Command
Error Code
Message
Troubleshooting
Tips
place_group_repeat
ers
ECOUI-136
Error: The repeater group 
(%d) is invalid.
Check if the input
group id exists
by running the
report_repeater_g
roups  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
1043

<!-- page 1044 -->

Chapter 15: ECO Flow
Swapping Variant Cell
Feedback
Table 78
Group Repeater Placement and Insertion Troubleshooting  (Continued)
Command
Error Code
Message
Troubleshooting
Tips
place_group_repeat
ers
ECO-220
Warning: Failed to 
connect to route for %d 
object: {%s }.
Check the pin shape
of object and route
shapes. The object
as driver or load can
be port, macro pin,
and placed cell.
place_group_repeat
ers
ECO-224
Error: The option 
-repeater_groups 
cannot be used when 
the app option 
eco.placement.eco_enable_
pipeline_register_placer 
is false.
Check the pin shape
of object and route
shapes. The object
as driver or load can
be port, macro pin,
and placed cell.
place_group_repeat
ers
ECO-227
Warning: Failed to place 
%d repeaters for %d 
drivers in collection 
(%s), and failed cells 
are in collection (%s).
Check the failed
drivers by running
the query_objects,
get_ports,
get_pins  and
get_cells 
commands. The
driver can be port,
macro pin, and
placed cell.
place_group_repeat
ers
ECO-228
Warning: Some repeaters 
from path driver (%s) 
have same repeater group 
id. The cells belonging 
to the path are {%s}.
Check if the group
id of cells are on
the same path.
The command
skips to place some
repeaters. The group
id of cells on one
path should be
different.
place_group_repeat
ers
ECO-229
Warning: Failed to find 
intersection of cutline 
%s and route for cell 
{%s}.
place_group_repeat
ers
ECO-231
Error: The repeater group 
(%d) has no cutline or 
invalid cutline.
Check the right
cutline for this group.
Set right cutline for
this group using the
set_repeater_gr
oup  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
1044

<!-- page 1045 -->

Chapter 15: ECO Flow
Swapping Variant Cell
Feedback
Table 78
Group Repeater Placement and Insertion Troubleshooting  (Continued)
Command
Error Code
Message
Troubleshooting
Tips
place_group_repeat
ers
ECO-232
Error: Cutline {{%s} 
{%s}} is invalid.
Check the format of
the cutline. The valid
format of cutline is
{{x1 y} {x2 y}} or {{x
y1} {x y2}}.
place_group_repeat
ers 
unplace_group_repeat
ers
ECO-233
Error: The cells in 
collection (%s) are 
invalid since they have 
no target input pin name 
(%s) and output pin name 
(%s).
Check the input
and output pin
name. The input pin
name and output
pin name can be
specified by using the
-lib_cell_input 
and
-lib_cell_output 
options if needed,
or filter out invalid
cells from input. The
default value for
-lib_cell_input 
is D. The
default value for
-lib_cell_output 
is Q.
place_group_repeat
ers
ECO-234
Warning: There is no 
repeater to be placed for 
the path driver (%s).
place_group_repeat
ers
ECO-235
Warning: There is no 
route on driver net (%s).
place_group_repeat
ers
ECO-236
Warning: There is no 
target load for path 
driver (%s).
place_group_repeat
ers
ECO-237
Warning: Some cell to be 
placed has no load for 
path driver (%s).
place_group_repeat
ers
ECO-239
Info:%s.
Check the place and
connection mode.
Show the place mode
(cutline/distance)
and connection
mode (virtual
connection/real
connection) on this
command.
Fusion Compiler™ User Guide
W-2024.09-SP3
1045

<!-- page 1046 -->

Chapter 15: ECO Flow
Swapping Variant Cell
Feedback
Table 78
Group Repeater Placement and Insertion Troubleshooting  (Continued)
Command
Error Code
Message
Troubleshooting
Tips
place_group_repeat
ers 
unplace_group_repeat
ers
ECO-240
Error: The option 
-cells cannot be used 
when the app option 
eco.placement.eco_enable_
virtual_connection is 
true.
Check the command
for virtual connection.
Specify the
-repeater_groups 
command if you
need to use virtual
connection.
place_group_repeat
ers
ECO-241
Warning: The distance 
based placement does not 
support multi-fanout path 
driver(%s).
Check the cutline
based placement for
the multi-fanout path
driver.
place_group_repeat
ers 
unplace_group_repeat
ers
ECO-242
Warning: The cell (%s) 
has no driver or load 
(number of driver: %d, 
number of load: %d).
place_group_repeat
ers
ECO-243
Error: The cells in 
collection (%s) are 
invalid since they have 
no driver or load.
Check for invalid
cells. Ensure the cell
that is placed has
both driver and load.
Else, remove such
cells from input.
place_group_repeat
ers
ECO-244
Warning: The %s %s has no 
shape.
Check if the top port
or macro pin has
shape.
place_group_repeat
ers
ECO-246
Warning: Skip the path 
driver (%s) since the 
driver or load for the 
path has no shape.
place_group_repeat
ers
ECO-251
Info: Place group 
repeaters successfully.
Check if all the input
cells are placed
successfully.
place_group_repeat
ers
ECO-252
Warning: Failed to place 
repeaters for repeater 
path which driver is %s.
place_group_repeat
ers
ECO-253
Warning: The cutline 
information %s for cell 
%s is not on valid route.
Fusion Compiler™ User Guide
W-2024.09-SP3
1046

<!-- page 1047 -->

Chapter 15: ECO Flow
Swapping Variant Cell
Feedback
Table 78
Group Repeater Placement and Insertion Troubleshooting  (Continued)
Command
Error Code
Message
Troubleshooting
Tips
place_group_repeat
ers
ECO-254
Warning: Failed to cut 
route for cell %s.
Check if the
command failed to
cut route for cell.
place_group_repeat
ers
ECO-255
Warning: Gap %s between 
driver and nearest route 
is larger than placing 
distance %s
Check if the route
to the nearest pin
distance is larger
than placing distance
for driver or load.
place_group_repeat
ers
ECO-256
Warning: The first 
distance (%s) specified 
by command option is 
shorter than the gap (%s) 
between pin and route for 
driver (%s). (warning) 
The last distance (%s) 
specified by command 
option is shorter than 
the gap (%s) between pin 
and route for load (%s).
Check if the
-first_distance 
or -last_distance 
option specified is
shorter than the gap
between pin and
route for driver or
load.
place_group_repeat
ers
ECO-257
Warning: Cannot find 
cutline information for 
cell %s.
place_group_repeat
ers
ECO-258
Info: The app option 
about virtual connection 
is turned on. Please 
make sure the cells in 
repeater group keep in 
order.
Check if the
eco.placement.eco
_enable_virtual_c
onnection  option is
set to true and the
place_group_repea
ters 
-repeater_groups 
option is specified.
place_group_repeat
ers 
unplace_group_repeat
ers
ECO-259
Warning: The number of 
cells from repeater group 
(%d) is not consistent 
with the number of 
drivers from driver group 
(%s).
place_group_repeat
ers 
unplace_group_repeat
ers
ECO-260
Warning: The number of 
cells from repeater group 
(%d) is not consistent 
with the number of loads 
from load group (%s).
Fusion Compiler™ User Guide
W-2024.09-SP3
1047

<!-- page 1048 -->

Chapter 15: ECO Flow
Swapping Variant Cell
Feedback
Table 78
Group Repeater Placement and Insertion Troubleshooting  (Continued)
Command
Error Code
Message
Troubleshooting
Tips
place_group_repeat
ers 
unplace_group_repeat
ers
ECO-261
Warning: The number of 
path loads is less than 
the number of cells in 
group (%d), so skip these 
path loads.
place_group_repeat
ers 
unplace_group_repeat
ers
ECO-262
Warning: The number of 
path loads is not an 
integral multiple of the 
number of cells in group 
(%d), so use path loads 
in order.
place_group_repeat
ers
ECO-265
Warning: The pin shape 
{%s} of %s (%s) is 
projected to route %s 
{%s}.
Check if the route is
far away from driver
or loads. The tool
projects the closest
pin shape to the
route.
unplace_group_repeat
ers
ECO-266
Warning: The cells in 
collection %s which 
are not placed before 
cannot be unplaced by 
unplace_group_repeaters.
Check if the cells are
not placed. The cells
that are not placed
cannot be unplaced.
Also, only the
cells added by the
add_group_repeat
ers  command
and placed by the
placed_group_repe
aterscommand can
be unplaced by the
unplace_group_rep
eaters  command.
unplace_group_repeat
ers
ECO-267
Error: Input and output 
routes are not merged 
after unplacing repeater 
%s since the routes are 
not aligned or not at the 
same layer.
Check if the routes
are merged after
unplacing repeaters.
This error occurs
when the routes are
not aligned or not at
the same layer since
they are not merged.
Fusion Compiler™ User Guide
W-2024.09-SP3
1048

<!-- page 1049 -->

Chapter 15: ECO Flow
Swapping Variant Cell
Feedback
Table 78
Group Repeater Placement and Insertion Troubleshooting  (Continued)
Command
Error Code
Message
Troubleshooting
Tips
place_group_repeat
ers
ECO-268
Error: The cells in 
collection (%s) are 
invalid since they 
are placed before. 
Apply the command 
unplace_group_repeaters 
to unplace them.
Check if the cells
were placed before
and added by the
add_group_repeat
ers  command
or placed the by
place_group_repea
ters  command.
add_group_repeaters 
place_group_repeat
ers
ECO-269
Error: Unable to check 
the current reference of 
cell '%s': %s.
Check the reported
reason and other
printed messages
for more details.
Use the appropriate
command to check if
the current reference
of cell is legal
or illegal for the
reported issue.
add_group_repeaters 
place_group_repeat
ers
ECO-270
Error: Unable to find 
swappable variant 
reference for cell '%s': 
%s.
Check if the current
reference of cell
is illegal for the
reported issue.
add_group_repeaters 
place_group_repeat
ers
ECO-271
Error: Candidate 
reference '%s' and 
reference (%s) of cell 
(%s) are not in the same 
variant cell group.
Check errors
for compatible
issues between
the candidate and
current reference of
cell. Error also occurs
if they do not belong
to the same variant
cell group.
unplace_group_repeat
ers
ECO-272
Error: The mixed 
input cells are not 
supported, which includes 
the cells added by 
add_group_repeaters 
and the cells placed by 
place_group_repeaters.
unplace_group_repeat
ers
ECO-273
Error: There are no 
placed cells to be 
unplaced. Please double 
check the cell status.
Check if there are
placed cells that are
not qualified.
Fusion Compiler™ User Guide
W-2024.09-SP3
1049

<!-- page 1050 -->

Chapter 15: ECO Flow
Fixing Multivoltage Violations
Feedback
Table 78
Group Repeater Placement and Insertion Troubleshooting  (Continued)
Command
Error Code
Message
Troubleshooting
Tips
ECO-274
Warning: You are 
deleting cell %s with 
eco_repeater_group_id %d.
Check if you are
trying to delete a
cell belonging to a
repeater group.
place_group_repeat
ers
ECO-275
Error: Failed to traverse 
cutlines. The nets may 
have too many blockages.
Check the location
to insert cell
groups. Remove
blockages or find
cutlines and use the
-repeater_group 
option.
add_group_repeaters
ECO-276
Warning: Unable to find 
free area for repeater on 
net (%s) at location (%s) 
within range {%s}.
Check if
checkerboard
snapping service can
find free space for a
repeater
set_repeater_group
ECO-277
Warning: You are trying 
to override cells of 
repeater group %d. Use 
-override if you have to 
override cells.
Check if you are
trying to override
cells without using
the -override 
option.
create_repeater_gro
ups
ECO-278
Error: Get 0 transparent 
cells from all supernets.
Check if the input
supernets have no
transparent cells to
group.
create_repeater_gro
ups
ECO-279
Error: %s has 
multiple(%lu) inputs.
Check if a cell or load
has multiple inputs.
Fixing Multivoltage Violations
Design changes in the ECO flow sometimes result in isolation or voltage violations. The
fix_mv_design  command can identify and fix violations for buffer trees and diodes.
You must use either the -buffer  or -diode  option with the fix_mv_design  command. For
more information, see the following topics:
•
Fixing Buffers
•
Fixing Diodes
Fusion Compiler™ User Guide
W-2024.09-SP3
1050

<!-- page 1051 -->

Chapter 15: ECO Flow
Fixing Multivoltage Violations
Feedback
If the UPF has not already been committed, the fix_mv_design  command automatically
commits the UPF before performing any operations.
Netlist changes that the tool makes as a result of the fix_mv_design  command are not
guaranteed to be placement or timing legal. You must check the design after running the
fix_mv_design  command.
Fixing Buffers
The -buffer  option of the fix_mv_design  command fixes isolation violations and illegal
library cells in buffer trees throughout the design. The command can perform the following
changes:
•
Minimize the number of dual-rail buffers or inverters
•
Fix isolation violations in buffer trees
•
Fix buffers and inverters that have illegal settings, as follows:
◦
Process, voltage, and temperature settings
◦
Library cell purpose or subset settings
◦
Target library subset settings
◦
Bias voltages
•
Fix a mismatch between a buffer's power domain and the voltage area in which the
buffer or inverter is physically placed
The command can change the netlist as follows:
•
Swap buffer library cells to fix illegal settings
•
Swap single-rail buffers for dual-rail buffers
•
Swap dual-rail buffers for single-rail buffers
•
Change the backup supplies of dual-rail buffers and inverters
•
Change the input or output supplies of level shifters
•
Fix a mismatch between a buffer's power domain and a voltage area by using a
physical or logical feedthrough
•
Fix a mismatch between a buffer's power domain and a gas station voltage area by
using a physical or logical feedthrough
The fix_mv_design  command keeps the placement of the original buffers or inverters and
honors the repeater strategies associated with existing buffers and inverters. In addition,
Fusion Compiler™ User Guide
W-2024.09-SP3
1051

<!-- page 1052 -->

Chapter 15: ECO Flow
Fixing Multivoltage Violations
Feedback
the command only uses supplies that are available in the voltage area or voltage area
region.
The fix_mv_design  command does not insert isolation cells or level-shifter cells to fix
existing isolation or voltage violations. Netlist changes caused by the command do not
introduce new isolation or voltage violations.
To specify a buffer tree, use the -from  option with the name of a net or driver pin. If you
specify a net name, its driver pin is used. In both cases, the driver pin defines a full or
partial buffer tree. Wildcards are supported.
The -lib_cells  option specifies a list of single-rail and dual-rail buffer or inverter library
cells that the fix_mv_design  command can use as replacement cells. By default, the
command does not swap dual-rail and single-rail cells if the swap is not necessary to fix
isolation violations. However, if you also specify the -minimize_dual_rail  option, the
tool tries to minimize the usage of dual-rail buffers to save area.
If the tool inserts a new library cell as a result of the fix_mv_design  command, the new
cell is chosen according to the following rules, in priority order:
•
A cell from the same library as the original library cell
•
A cell from a library with a name similar to the original library
•
A cell with a name similar to the original library cell name
By default, buffer trees stop at level-shifter cells. Specify the -level_shifter  option to
allow the fix_mv_design  command to modify the input or output supplies of level-shifter
cells. However, the command does not change level-shifter library cells.
To report the changes that the tool recommends without making any netlist changes, use
the -report_only  option.
Fixing Diodes
The -diode  option of the fix_mv_design  command fixes mismatches between power
domains and voltage areas for diodes throughout the design. The fix_mv_design 
-diode  command examines all diodes, including diodes inserted by the create_cell,
create_diodes, and add_port_protection_diodes  commands, as well as several
routing commands that insert diodes to fix antenna violations.
If a power domain and voltage area mismatch for a diode is found, the tool uses the
voltage area to explicitly assign a corresponding power domain. If multiple power domains
exist in a single voltage area, the tool picks one of the available power domains. Any of the
available power domains is acceptable because all diode cells are single-rail cells and all
power domains in the same voltage area have the same primary supply.
Fusion Compiler™ User Guide
W-2024.09-SP3
1052

<!-- page 1053 -->

Chapter 15: ECO Flow
Fixing Multivoltage Violations
Feedback
To obtain a report of the changes that the tool recommends without making any netlist
changes, use the -report_only  option. To obtain detailed information in the report, use
the -verbose  option. These are the only two options that you can use with the -diode 
option.
Fusion Compiler™ User Guide
W-2024.09-SP3
1053
