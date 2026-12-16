# 3 Physical Synthesis


<!-- page 215 -->

Feedback
3
Physical Synthesis
The Fusion Compiler  tool synthesizes the RTL descriptions into optimized gate-level
designs, optimizes them to achieve the best quality of results (QoR) in speed, area, and
power, and allows early design exploration and prototyping.
Topics in this section include
•
Performing Unified Physical Synthesis
•
Controlling Mapping and Optimization
•
Performing Multibit Optimization
•
Running Concurrent Clock and Data Optimization
•
Performing Test Insertion and Scan Synthesis
•
Specifying Settings for Performance, Power, and Area Improvement
•
Performing Design Analysis
Performing Unified Physical Synthesis
The Fusion Compiler  tool performs unified physical synthesis. The benefits of unified
physical synthesis include
•
Reduced runtime
Unified physical synthesis streamlines the iterations of placement and optimization, and
utilizes the initial placement and buffer trees built during synthesis to achieve the best
runtime.
•
Improved quality of results (QoR)
The unified preroute optimization framework uses consistent costs in optimization
algorithms to improve QoR. The best technologies, such as logic restructuring,
concurrent clock and data optimization, multibit mapping, and advanced legalizer, are
shared throughout the preroute flow.
The Fusion Compiler  compilation includes both top-down and bottom-up (hierarchical)
compile strategies. In a top-down compile, all environment and constraint settings are
Fusion Compiler™ User Guide
W-2024.09-SP3
215

<!-- page 216 -->

Chapter 3: Physical Synthesis
Performing Unified Physical Synthesis
Feedback
defined with respect to the top-level design. Top-down compile provides a push-button
approach and handles interblock dependencies automatically, but it requires that all
designs must reside in memory at the same time. In a hierarchical compile flow, you
start optimization of design subblocks using a top-down approach and then continue
incorporating the subblocks into higher-level blocks until the top-level design is complete.
The following topics describe how perform unified physical synthesis:
•
Using the compile_fusion Command
•
Performing Prechecks
•
Generating Verification Checkpoints During Compilation
Using the compile_fusion Command
To perform unified physical synthesis, use the compile_fusion  command.
The compile_fusion  command consists of the following stages:
1. initial_map
During this stage, the tool maps the design and performs area optimization.
2. logic_opt
During this stage, the tool performs logic-based delay optimization.
3. initial_place
During this stage, the tool merges the clock-gating logic and performs coarse
placement.
4. initial_drc
During this stage, the tool removes existing buffer trees and performs high-fanout-net
synthesis and electrical DRC violation fixing.
5. initial_opto
During this stage, the tool performs physical optimization and incremental placement.
6. final_place
During this stage, the tool performs final placement to improve timing and congestion.
7. final_opto
During this stage, the tool performs final optimization and legalization to improve
timing, power, and logical DRCs.
Fusion Compiler™ User Guide
W-2024.09-SP3
216

<!-- page 217 -->

Chapter 3: Physical Synthesis
Performing Unified Physical Synthesis
Feedback
When you run the compile_fusion  command, by default, the tool runs all stages. To run
only some of these stages, use the -from  option to specify the stage from which you want
to begin and the -to  option to specify the stage after which you want to end. If you do not
specify the -from  option, the tool begins from the initial_place  stage. Similarly, if you
do not specify the -to  option, the tool continues until the final_opto  stage is completed.
Breaking the compile_fusion  command in to stages allows you to perform different
tasks between the stages, such as changing constraints or settings, generating reports
for analysis, performing other implementation tasks such as design planning or DFT
insertion, and so on. If you make manual changes to the design between stages, ensure
the changes honor the expected state of the design. For example, the design is expected
to be mapped after the initial_map  stage. Therefore, do not introduce unmapped logic
to the design after this stage.
You can repeat a stage; however, ensure that you run all stages in the correct sequence.
The following example runs the compile_fusion  command until it completes the
initial_opto  stage, performs analysis, changes an application option setting, and
restarts by running the initial_opto  stage again.
fc_shell> compile_fusion -to initial_opto
fc_shell> report_qor
fc_shell> set_app_option \
   -name opt.common.advanced_logic_restructuring_mode -value timing
fc_shell> compile_fusion -from initial_opto
In the following situations, the design can contain unmapped cells after the
compile_fusion  command:
•
Missing the required cells in the library
•
User-specified restrictions on the required library cells
When a design contains unmapped cells, the compile_fusion  command continues the
compilation and provides an estimated area for the unmapped cells.
Unmapped cells are marked with the is_unmapped  attribute. To query unmapped cells in a
netlist, use the following command:
fc_shell> get_cells -hierarchical -filter "is_unmapped==true"
Note the following limitations:
•
DesignWare operators are not mitigated.
•
Only placement information is stored in the database after mitigation; routing
information is not saved.
Fusion Compiler™ User Guide
W-2024.09-SP3
217

<!-- page 218 -->

Chapter 3: Physical Synthesis
Performing Unified Physical Synthesis
Feedback
Performing Prechecks
Fusion Compiler  can perform compile prechecks to prevent compile failures and allow
the compile_fusion  command to quickly exit with error messages when incomplete (or
inconsistent) setup or constraint issues are encountered. This capability is on by default,
but these checks can also be enabled by the compile_fusion -check_only  command.
The compile_fusion  command and the compile_fusion  -check_only  command
perform the prechecks listed in the following table and issue error messages accordingly.
A check mark (X) indicates the precheck is performed.
Table 20
Prechecks Performed During the Compile Flow
Code
Message
Default compile
prechecks
compile_fusion
-check_only
OPT-3000
Design is not linked or has link issues.
X
X
OPT-3001
Cell  is not resolved after linking.
X
X
OPT-3002
Cell  is physical hierarchy and not allowed in
compile.
X
X
OPT-3003
Cell  is logical hierarchy and not allowed in compile.
X
X
OPT-3005
Design is not present.
X
X
OPT-3006
Current instance hierarchy  is not the top.
X
X
OPT-2001
Could not initialize scenario settings.
X
OPT-2002
Missing parasitic information for corners or missing
TLUPlus information.
X
OPT-4000
Design does not have a floorplan or a valid
floorplan.
X
X
OPT-4001
Design does not have a valid die area.
X
X
OPT-4002
Macro  does not have placement. information.
X
X
OPT-4004
Design port  does not have placement information.
X
X
OPT-4010
Pad  connected to port  does not have placement
information.
X
X
OPT-4008
Design has no site rows defined.
X
X
OPT-4009
Design has no tracks defined.
X
X
OPT-1008
Layer  does not have a preferred direction.
X
Fusion Compiler™ User Guide
W-2024.09-SP3
218

<!-- page 219 -->

Chapter 3: Physical Synthesis
Performing Unified Physical Synthesis
Feedback
Table 20
Prechecks Performed During the Compile Flow  (Continued)
Code
Message
Default compile
prechecks
compile_fusion
-check_only
OPT-1006
Library analysis failure - cannot find buffers and
inverters.
X
X
OPT-1007
Library analysis failure - No technology data.
X
X
OPT-4012
Design has 1 duplicate. Run check_duplicates  for
more details.
X
Compile Precheck Examples
The following two examples show the compile logs with and without compile prechecks.
When the -check_only  option is set, the compile_fusion  command issues error
messages for any failed precheck condition.
Example 14
Compile Log With Compile Prechecks
------------------------- Begin compile flow ----------------------- 
 (FLW-3001)
->Compile in progress:    1.0%                 (FLW-3778)
Error: Layer M1 does not have a preferred direction (OPT-1008)
...
Error: Layer MRDL does not have a preferred direction (OPT-1008)
...
Warning: Technology layer 'M1' setting 'routing-direction' is not valid 
 (NEX-001)
...
Warning: Technology layer 'MRDL' setting 'routing-direction' is not valid 
 (NEX-001)
Example 15
Compile Log Without Compile Prechecks
---------------------- End logic optimization -------------------- 
 (FLW-3001)
->Compile in progress:   27.0%                 (FLW-3778)
->Compile in progress:   28.0%                 (FLW-3778)
->Compile in progress:   28.5%                 (FLW-3778)
Information: Corner max_corner: no PVT mismatches. (PVT-032)
Warning: Technology layer 'M1' setting 'routing-direction' is not valid 
 (NEX-001)...
Warning: Technology layer 'MRDL' setting 'routing-direction' is not valid 
 (NEX-001)
Information: Design Average RC for design top  (NEX-011)
Fusion Compiler™ User Guide
W-2024.09-SP3
219

<!-- page 220 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
Generating Verification Checkpoints During Compilation
You can generate intermediate verification checkpoints during the compile_fusion 
command, which you can use in the Formality tool to provide a netlist snapshot of the
synthesis design state and verify the intermediate netlists. Verification checkpointing
allows the Fusion Compiler  and Formality tools to synchronize on an intermediate netlist
and in turn results in higher completion rates and better QoR.
To enable verification checkpointing, use the set_verification_checkpoints  command
as shown in the following example:
fc_shell> set_verification_checkpoints
Enabling checkpoint "ckpt_logic_opt"
Enabling checkpoint "ckpt_pre_map"
When you enable this feature, by default, the compile_fusion  command generates
verification checkpoints before mapping and during logic optimization, and the
corresponding verification-checkpoint stages are named ckpt_pre_map  and
ckpt_logic_opt. You can enable verification checkpointing at only one stage as shown in
the following example:
fc_shell> set_verification_checkpoints {ckpt_logic_opt}
Disabling checkpoint "ckpt_pre_map"
Enabling checkpoint "ckpt_logic_opt"
At each verification checkpoint, the tool automatically generates a checkpoint netlist and
the guide_checkpoint  command in the .svf file that is used by the Formality tool during
verification.
Controlling Mapping and Optimization
The following topics describe how you can customize and control the mapping and
optimization that is performed during the initial_map, logic_opto, and initial_drc 
stages of the compile_fusion  command:
•
Ungrouping or Preserving Hierarchies During Optimization
•
Controlling Boundary Optimization
•
Controlling Datapath Optimization
•
Controlling MUX Optimization
•
Controlling Sequential Mapping
•
Controlling Register Replication
•
Endpoint Aware Register Replication
Fusion Compiler™ User Guide
W-2024.09-SP3
220

<!-- page 221 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
•
Controlling Register Merging
•
Selectively Removing or Preserving Constant and Unloaded Registers
•
Reporting Cross-Probing Information for Optimized Registers
•
Controlling High-Fanout-Net Synthesis
Ungrouping or Preserving Hierarchies During Optimization
Ungrouping merges subdesigns of a given level of the hierarchy into the parent cell
or design. It removes hierarchical boundaries and allows Fusion Compiler  to improve
timing by reducing the levels of logic and to improve area by sharing logic. By default, the
compile_fusion  command automatically ungroups logical hierarchies that do not have a
dont_touch  attribute setting.
During optimization, the compile_fusion  command performs the following types of
automatic grouping:
•
Area-based automatic ungrouping
Before initial mapping, the command estimates the area for unmapped hierarchies and
removes small subdesigns. Because the command performs automatic ungrouping
at an early stage, it has a better optimization context. Additionally, datapath extraction
is enabled across ungrouped hierarchies. These factors improve the area and timing
quality of results.
•
Delay-based automatic ungrouping
The command ungroups hierarchies along the critical path and is used essentially for
timing optimization.
For ungrouping of DesignWare and datapath cells, see Datapath Implementation.
You can disable automatic ungrouping by setting the compile.flow.autoungroup 
application option to false. The default is true. However, doing do can affect the QoR.
Therefore, it is better to limit ungrouping, rather than disabling it, using the following
methods:
Controlling the Automatic Ungrouping of Specific Types of Hierarchies
To control the automatic ungrouping of specific types of hierarchies, use the
set_autoungroup_options  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
221

<!-- page 222 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
The following example specifies that parent hierarchies of blocks with UPF and SDC
constraints should preserved and that automatic ungrouping of other hierarchies should
begin from the third level:
fc_shell> set_autoungroup_options -keep_parent_hierarchies UPF
fc_shell> set_autoungroup_options -keep_parent_hierarchies SDC
fc_shell> set_autoungroup_options -start_level 3
The set_autoungroup_options  command is cumulative and the settings are saved in the
design library.
To report information about the hierarchies that are automatically ungrouped or preserved,
use the report_ungroup  command.
Controlling the Automatic Ungrouping of Specific Objects
To force or prevent specific cell instances or modules being ungrouped during
optimization, use the set_ungroup  command with the true  or false  setting. The
set_ungroup  command sets the ungroup  attribute to the appropriate value for the
specified objects. If you set the attribute on a module, all cells that reference the module
are affected.
Note:
The set_ungroup  command has a higher priority than the
set_autoungroup_options  command.
The following example script sets specific modules to be ungrouped and specific cell
instances to be preserved during optimization:
# Set modules A and B to be ungrouped
set_ungroup [get_modules {A B}] true
# Set cells u_C and u_D to be preserved
set_ungroup [get_cells {u_C u_D}] false
# Query the ungroup attribute
get_attribute -name ungroup -objects [get_modules {A B}]
get_attribute -name ungroup -objects [get_cells {u_C u_D}]
compile_fusion
Controlling Boundary Optimization
You can control boundary optimization across user-specified logical boundaries and
match the interface boundary of a physical block with the RTL module interface. Boundary
optimization allows you to use RTL floorplanning DEF files during block implementation.
The following figure shows how constants, equal-opposite logic, logic phase, and
unloaded ports are propagated through the logical boundaries without and with boundary
optimization.
Fusion Compiler™ User Guide
W-2024.09-SP3
222

<!-- page 223 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
0
Constant propagation
0
Phase inversion
Unloaded propagation
Equal-opposite logic propagation
Disabled
Enabled
Disabled
Disabled
Disabled
Enabled
Enabled
Enabled
Disabled: without boundary optimization
Enabled:  with boundary optimization
Global Control
By default, all types of boundary optimization are enabled during compile. To control
boundary optimization globally, use the compile.flow.boundary_optimization 
application option.
When you set the compile.flow.boundary_optimization  application option to false,
•
The tool disables propagation of equal-opposite logic and phase inversion.
•
Constants and unloaded ports continue to propagate across hierarchies.
To disable constant propagation and unloaded propagation globally, set the
compile.flow.constant_and_unloaded_propagation_with_no_boundary_opt 
application option to false. The default is true. The setting does not affect object-level
specifications.
Controlling Specific Types of Boundary Optimization
To control the level of boundary optimization for hierarchical cell pins, hierarchical cells,
or blocks, use the set_boundary_optimization  command. The tool uses the following
order of precedence to determine the setting to use during optimization:
1. Setting applied on pins of hierarchical cell instances
2. Setting applied on hierarchical cell instances, which applies to its pins as well
3. Setting applied on modules, which applies to all its cells and pins as well
Fusion Compiler™ User Guide
W-2024.09-SP3
223

<!-- page 224 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
The following table shows the level of boundary optimization you can specify with the
set_boundary_optimization  command and the types of boundary optimization that are
enabled for each level.
Table 21
Levels of Boundary Optimization and the Corresponding Types of
Boundary Optimization Performed
Level of boundary
optimization
Constant
propagation
Unloaded
propagation
Equal-opposite
logic propagation
Phase
inversion
all
Enabled
Enabled
Enabled
Enabled
auto
Enabled
Enabled
Disabled
Disabled
none
Disabled
Disabled
Disabled
Disabled
You can control the specific types of boundary optimization allowed for an
object by using the -constant_propagation, -unloaded_propagation,
-equal_opposite_propagation, and -phase_inversion  options. These options are
mutually exclusive with the boundary optimization level specified by using all, auto, or
none  and cannot be used on the same object in a single command invocation. If you use
the set_boundary_optimization  command multiple times on the same object, the effect
is additive.
Based on the types of boundary optimization you enable or disable, the tool sets the
constant_propagation, unloaded_propagation, equal_opposite_propagation, and
phase_inversion  read-only attributes of the specified object to true  or false. If you
•
Enable all four types, the tool sets the boundary_optimization  read-only attribute to
true
•
Disable at least one type, the tool sets the boundary_optimization  read-only attribute
to false
To report boundary optimization settings, use the report_boundary_optimization 
command. To remove them, use the remove_boundary_optimization  command.
The following example
•
Disables all boundary optimization for the U1 cell instance
•
Disables equal-opposite logic propagation and phase inversion for the U2 cell instance
•
Disables constant propagation and phase inversion for the U3/in1 cell pin
fc_shell> set_boundary_optimization [get_cells U1] none
fc_shell> set_boundary_optimization [get_cells U2] auto
fc_shell> set_boundary_optimization [get_pins U3/in1] \
-constant_propagation false
Fusion Compiler™ User Guide
W-2024.09-SP3
224

<!-- page 225 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
fc_shell> set_boundary_optimization [get_pins U3/in1] \
-phase_inversion false
Controlling Phase Inversion
To prevent boundary optimization from moving inverters across hierarchical boundaries,
set the compile.optimization.enable_hierarchical_inverter  application option
to false. By default, the application option is set to true  to allow phase inversion. This
application option is only effective when boundary optimization is enabled.
Controlling Datapath Optimization
Datapath design is commonly used in applications that contain extensive data
manipulation, such as 3-D, multimedia, and digital signal processing (DSP). By default,
when you run the compile_fusion  command, datapath optimization is enabled and both
standard and DesignWare Foundation libraries are automatically linked.
During datapath optimization, the tool performs the following tasks:
•
Shares (or reverses the sharing) of datapath operators
•
Uses the carry-save arithmetic technique
•
Extracts the data path
•
Performs high-level arithmetic optimization on the extracted data path
•
Explores better solutions that might involve a different resource-sharing configuration
•
Makes tradeoffs between resource sharing and datapath optimization
Topics in this section
•
Datapath Extraction
Transforms arithmetic operators, such as addition, subtraction, and multiplication, into
datapath blocks.
•
Datapath Implementation
Uses a datapath generator to generate the best implementations for the extracted
components.
•
Optimizing Datapaths
Datapath Extraction
Datapath extraction transforms arithmetic operators, such as addition, subtraction, and
multiplication, into datapath blocks to be implemented by a datapath generator. This
transformation improves the quality of results (QoR) by using carry-save arithmetic.
Fusion Compiler™ User Guide
W-2024.09-SP3
225

<!-- page 226 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
Carry-save arithmetic does not fully propagate carries but stores results in an intermediate
form. The carry-save adders are faster than the conventional carry-propagate adders
because the carry-save adder delay is independent of bit-width. These adders use
significantly less area than carry-propagate adders because they do not use full adders for
the carry.
The following example shows the code for the a * b + c + d = z expression. As shown in
Figure 31, the conventional implementation of the expression use three carry-propagate
adders, whereas the carry-save arithmetic requires only one carry-propagate adder and
two carry-save adders. The figure also shows the timing and area numbers for both
implementations.
module dp (a, b, c, d, e);   input  [15:0] a, b;
   input  [31:0] c, d;
   output [31:0] Z;
assign Z = (a * b) + c + d;
endmodule
Figure 31
Conventional Carry-Propagate Adder Versus Carry-Save Adder
Fusion Compiler™ User Guide
W-2024.09-SP3
226

<!-- page 227 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
The tool supports extraction of the following components:
•
Arithmetic operators that can be merged into one carry-save arithmetic tree
•
Operators extracted as part of a datapath: *, +, -, >, <, <=, >=, ==, !=, and MUXes
•
Variable shift operators (<<, >>, <<<, >>> for Verilog and sll, srl, sla, sra, rol, ror for
VHDL)
•
Operations with bit truncation
The datapath flow can extract these components only if they are directly connected to
each other, that is, no nonarithmetic logic between components. Keep the following points
in mind:
•
Extraction of mixed signed and unsigned operators is allowed only for adder trees
•
Instantiated DesignWare components cannot be extracted
Datapath Implementation
All the extracted datapath elements and the synthetic operators are implemented by the
DesignWare datapath generator in Fusion Compiler. The DesignWare datapath generator
uses the smart generation technology to perform the following tasks:
•
Implement datapath blocks using context-driven optimizations
•
Revisit high-level optimization decisions for a given timing context
•
Consider logic library characteristics
Use these commands and application option for datapath implementation:
•
set_datapath_architecture_options
This command controls the strategies used to generate the datapath cells for
arithmetic and shift operators. The following example specifies to use Booth-encoded
architectures to generate multiplexers:
fc_shell> set_datapath_architecture_options -booth_encoding true
•
set_implementation
This command specifies the implementation to use for dividers and synthetic library
cell instances with a specified name. The following example specifies to use the cla3
implementation for the instantiated DesignWare cell U1.
fc_shell> set_implementation cla3 U1
•
set_synlib_dont_use
Fusion Compiler™ User Guide
W-2024.09-SP3
227

<!-- page 228 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
This command prevents using specific implementation. The following example
specifies not to use the rpl implementation.
fc_shell> set_synlib_dont_use \
   {dw_foundation/DW_div/cla standard/DW_div/rpl}
•
compile.datapath.ungroup
By default, all DesignWare cells and datapath blocks are ungrouped during timing
optimization. To disable the ungrouping, set the compile.datapath.ungroup 
application option to false, changing from its default of true. For example,
fc_shell> set_app_options \
   -name compile.datapath.ungroup -value false
Optimizing Datapaths
Th following script disables the ungrouping of the DP_OP cell with datapath gating
element add_3:
# Disable ungrouping of DP_OP with datapath gating
set_datapath_gating_options -ungroup false [get_cells add_3]
Analyzing Datapath Extraction
To get the best QoR results from datapath optimization, ensure that the biggest
possible datapath blocks are extracted from the RTL code during compile. To examine
how the datapath blocks will be extracted from your RTL before compile, use the
analyze_datapath_extraction  command. The command analyzes the arithmetic
contents of the design and provides feedback, so you can improve the RTL code as
needed.
The following example shows a datapath report:
Cell : DP_OP_123_2304_10297_J1
--------------------------------
   Current Implementation :  str(area,speed)
   Contained Operations  :  add_30(test.v:30) add_30_2(test.v:30)
       mult_36(test.v:36)
   Multiplier Arch       :  benc_radix4
 
               Data
 Var     Type  Class     Width  Expression
-------------------------------------------------------------------------
 PI_0    PI    Unsigned      6
 PI_1    PI    Unsigned      1
 PI_2    PI    Unsigned     24
 T16     IFO   Unsigned      7  PI_0 + PI_1  (test.v:30)
 PO_0    PO    Unsigned     30  PI_2 * T16 (test.v:36)
Fusion Compiler™ User Guide
W-2024.09-SP3
228

<!-- page 229 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
To report the resources and datapath blocks used in the design, use the
report_resources  command. To report the implementation overview, specify the
-summary  with the report_resources  command. For example,
fc_shell> report_resources -hierarchy
Controlling Datapath Gating
The following figure shows signal transitions of the inputs of a DP_OP cell that is
generated during datapath gating optimization. To control datapath gating, use the
set_datapath_gating_options  command.
The following script disables datapath gating on the datapath element add_3:
# Disable datapath gating on particular operator
set_datapath_gating_options -enable false [get_cells add_3]
Controlling MUX Optimization
The Fusion Compiler  tool can map combinational logic representing multiplexers in the
HDL code directly to a single multiplexer (MUX) or a tree of multiplexer cells from the
target logic library.
Multiplexers are commonly modeled with if and case statements. To implement the
mutliplexer logic, the HDL Compiler uses SELECT_OP cells, which the Fusion Compiler
tool map to combinational logic or multiplexers in the logic library.
Fusion Compiler™ User Guide
W-2024.09-SP3
229

<!-- page 230 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
User-specified
Tool evaluated
Implemented using
MUX gates
Implemented using MUX or
non MUX gates based on area
costing
analyze 
elaborate 
Infers Select_OP cells
compile_fusion
Selecting and Multiplexing Logic
The Fusion Compiler  tool infers SELECT_OP cells for logic that selects data signals based
on control signals. SELECT_OP cells are mapped to combinational logic.
The following topics describe SELECT_OP inferences:
•
Inferring SELECT_OPs
Inferring SELECT_OPs
HDL Compiler uses SELECT_OP components to implement conditional operations implied
by if and case statements. An example of a SELECT_OP cell implementation for an 8-bit
data signal is shown in Figure 32.
Fusion Compiler™ User Guide
W-2024.09-SP3
230

<!-- page 231 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
Figure 32
SELECT_OP Implementation for an 8-bit Data Signal
Figure 33
Verilog Output—SELECT_OP and Selection Logic
Fusion Compiler™ User Guide
W-2024.09-SP3
231

<!-- page 232 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
Depending on the design constraints, Fusion Compiler  implements the SELECT_OP with
either combinational logic or multiplexer cells from the logic library. For more information
on SELECT_OP inference, see the HDL Compiler documentation.
Library Requirements
You need to have multiplexer cells in the logic library and also require to use multiplexing
logic from the cell library.
The following section describes library requirements to implement multiplexer cells for
multiplexer optimization or to implement multiplexing logic from the cell library to control
MUX mapping:
•
Understanding Library Cell Requirements for Multiplexer Optimization
•
Implementing Multiplexing Logic From Cell Library
Understanding Library Cell Requirements for Multiplexer Optimization
The multiplexer optimization requires the presence of at least a 2:1 multiplexer cell in the
logic library. The inputs or outputs of this cell can be inverted. If a 2:1 multiplexer primitive
cell does not exist in the library, you see the following warning message:
Warning: Target library does not contain any 2-1 multiplexer.
(OPT-853)
An implementation of the MUX_OP cell from the target library is created, but it might not
be the best implementation possible. All multiplexer cells in the target library can be used
to construct the implementation of the MUX_OP cell except
•
Enabled multiplexer cells
•
Bused output multiplexer
•
Multiplexers larger than 32 : 1
For Fusion Compiler  to make the best use of the multiplexer cells available in your logic
library, recompile the library or obtain a library compiled with version V3.4a or later from
your ASIC vendor.
Implementing Multiplexing Logic From Cell Library
During logic synthesis, the tool implements multiplexing logic from the cell library using
one of the following methods:
•
AND, OR, and INV gates
•
MUX gates
The tool evaluates the area effect of both methods and selects the solution with the
smallest area.
Fusion Compiler™ User Guide
W-2024.09-SP3
232

<!-- page 233 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
You can specify that the tool uses MUX gates to implement specific multiplexing logic by
applying the map_to_mux  attribute on the corresponding SELECT_OP WVGTECH cells in
the block, as shown in Example 16.
Example 16
Using map_to_mux attribute to implement specific multiplexing logic
# Apply the map_to_mux attribute on the SELECT_OP cell named C10
set_attribute -objects [get_cells C10] -name map_to_mux -value true
 
# Query if the attribute is set as required on C10
get_attribute -objects [get_cells C10] -name map_to_mux
 
#Run the compile step
compile_fusion
 
#Identify the cell created using the map_to_mux attribute
get_cells -hier -filter "map_to_mux==true && !infer_mux_override"
Controlling Sequential Mapping
The sequential mapping phase consists of two steps: register inferencing and technology
mapping. The term register refers to both edge-triggered registers and level-sensitive
latches.
Register inferencing is the process by which the RTL description of a register is translated
into a technology-independent representation called a SEQGEN. SEQGENs are created
during elaboration and are usually mapped to flip-flops during compile. Technology
mapping is the process by which a SEQGEN is mapped to gates of a specified target
logic library. Both of these steps are performed by the compile_fusion  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
233

<!-- page 234 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
Both registers and latches are represented by a SEQGEN cell, which is a technology-
independent model of a sequential element as shown in the following figure:
clear
preset
next_state
clocked_on
data_in
enable
synch_clear
synch_preset
synch_toggle
synch_enable
Q
QN
SEQGEN
This table lists the pins of a SEQGEN cell. Only a subset of these pins is used depending
on the type of cell that is inferred. Unused pins are tied to zero.
Direction
Name
Description
Cell type
Input
clear
Asynchronous reset
Flip-flop or latch
preset
Asynchronous preset
Flip-flop or latch
next_state
Synchronous data
Flip-flop
clocked_on
Clock
Flip-flop
data_in
Asynchronous data
Latch
enable
Clock or asynchronous enable
Latch
synch_clear
Synchronous reset
Flip-flop
synch_preset
Synchronous preset
Flip-flop
synch_toggle
Synchronous toggle
Flip-flop
synch_enable
Synchronous enable
Flip-flop
Output
Q
Non-inverting output
Flip-flop or latch
Fusion Compiler™ User Guide
W-2024.09-SP3
234

<!-- page 235 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
Direction
Name
Description
Cell type
QN
Inverting output
Flip-flop or latch
During technology mapping, the tool uses the SEQGEN as the starting point for mapping.
The sequential mapper checks the connections to the pins and the information present in
the library cell descriptions when it maps to a logic library register.
Topics in this section
•
Mapping Sequential Elements Exactly as Described in RTL
•
Mapping of Scan Cells
•
Mapping of Synchronous Reset or Preset Registers
•
Specifying Synchronous Input Types for Library Cell Pins
•
Controlling Sequential Output Inversion
•
Preventing Connections to Register QN Pins
•
Mapping of Synchronous Enable Logic to a MUX
•
Identification of Shift Registers
Mapping Sequential Elements Exactly as Described in RTL
To specify that the tool maps sequential elements exactly as described in the RTL, set the
compile.seqmap.exact_map  application option to true. When this feature is enabled, the
tool disables mapping to sequential library cells with inverted outputs or unused ports.
Mapping of Scan Cells
During test-ready compile, the tool replaces regular flip-flops with flip-flops that contain
logic for testability. The following figure shows an example of how a D flip-flop is replaced
with a scan register during test-ready compile. This type of architecture, a multiplexed flip-
flop, incorporates a 2-input MUX at the input of the D flip-flop. The select line of the MUX
enables two modes—functional mode (normal data input) and test mode (scanned data
input). In this example, the scan-in pin is si, the scan-enable pin is se, and the scan-out
pin, so, is shared with the functional output pin, Q.
Fusion Compiler™ User Guide
W-2024.09-SP3
235

<!-- page 236 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
D
si
D
Clk
se
1
0
Q/so
When you run the compile_fusioncommand,
•
The tool maps all sequential cells directly to scan registers in your library
•
The scan pins, such as scan enable and scan out, are unconnected
•
The scan output pin of a scan register is used for scan connections
Use the seqmap.bind_scan_pins  application option to hold the scan enable pin inactive
If the library contains no scan registers, the tool uses nonscan cells for mapping and
issues a warning. Set the dont_use  attribute on all scan registers in the library to map to
nonscan cells
Mapping of Synchronous Reset or Preset Registers
Fusion Compiler  does not infer synchronous reset or preset flip-flops by default.
To infer registers with synchronous reset or preset pins, use the sync_set_reset 
Synopsys compiler directive in the RTL. HDL Compiler then connects these signals to the
synch_clear and synch_preset pins on the SEQGEN WVGTECH cell to communicate to
the mapper that these are the synchronous control signals and they should be kept as
close to the register as possible.
To enable the tool to infer synchronous reset or preset flip-flops or preserve the
synchronous reset or preset logic close to the flip-flop, use either of the following two
methods:
•
The sync_set_reset  directive
Specify the //synopsys sync_set_reset  directive in the RTL.
•
The hdlin.elaborate.ff_infer_sync_set_reset  application option
When the RTL does not contain the directive, set the
hdlin.elaborate.ff_infer_sync_set_reset  application option to true. The default
is false.
Fusion Compiler™ User Guide
W-2024.09-SP3
236

<!-- page 237 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
During compile, the tool performs the following mapping based on the registers in your
library:
•
The library containing registers with synchronous reset (or preset) pins
The tool connects the reset (or preset) net to the reset (or preset) pin of a register with
a dedicated reset pin.
•
The library containing no registers with synchronous reset (or preset) pins
The tool adds extra logic to the data input to generate the reset (or preset) condition
on a register without a reset (or preset) pin. The tool also attempts to map the logic as
close as possible to the data pin.
This figure shows examples of mapping to registers with and without a synchronous reset
pin.
D
Q
___
RST
D
Using a reset pin
D
Q
___
RST
D
Using a gate on the data pin
If your library has registers with synchronous reset (or preset) pins, you must still use
the sync_set_reset  directive in the RTL so that the tool can distinguish the reset
(or preset) signals from other data signals and connect the reset signal as close to
the register as possible. To connect the reset signal close to the register, set the
compile.seqmap.honor_sync_set_reset  application option to true.
Note:
Synchronous reset and preset signals are not inferred for level-sensitive
latches. A synchronous reset or preset coding style on a latch always results
in combinational logic on the data signal even if the library has latches with
synchronous reset or preset pins.
Mapping of Asynchronous Reset or Preset Registers
To enable the tool to map to registers with asynchronous reset or preset signals, you must
•
Describe the registers correctly in the RTL
•
Ensure the library contain the corresponding cells
•
Ensure the hdlin.elaborate.ff_infer_async_set_reset  application option is set
to true  (the default)
Fusion Compiler™ User Guide
W-2024.09-SP3
237

<!-- page 238 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
If the library does not contain this type of registers, the tool leaves the cells unmapped.
Specifying Synchronous Input Types for Library Cell Pins
When mapping sequential cells, the tool uses the nextstate_type  attribute of a library
cell pin to identify its synchronous pin type. The valid values for this attribute are data,
preset, clear, load, scan_in, and scan_enable.
If this attribute is not specified or is incorrectly specified in the logic library, you can
manually specify it by using the set_attribute  command, as shown in the following
example:
fc_shell> set_attribute [get_lib_pins my_lib/dffsrst/RN] \
nextstate_type clear
Controlling Sequential Output Inversion
By default, the compile_fusion  command can map a register to a sequential library cell
with an output that is opposite to that of the register, if it improves QoR. This is known as
sequential output inversion.
Sequential output inversion is also useful when mapping to a target library with sequential
cells that have only one type of asynchronous inputs (either set or reset). In this case, the
only way to map a register that uses the missing asynchronous inputs is to use a library
cell with the opposite type of asynchronous input and invert the output of that cell, as
shown in the following figure.
This figure shows an example of sequential output inversion during mapping.
Q
___
SET
D
Q
D
___
RST
QN
D
___
RST
Fusion Compiler™ User Guide
W-2024.09-SP3
238

<!-- page 239 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
Note:
Information about inverted registers is written to the verification guidance (.svf)
file. You must include the .svf file in the Formality tool when verifying blocks with
sequential output inversion.
To control sequential output inversion for
•
The entire block, use the compile.seqmap.enable_output_inversion  application
option.
The default is true.
•
Specific hierarchical or leaf cells, use the set_register_output_inversion 
command.
An instance-specific sequential output inversion setting specified with the
set_register_output_inversion  command overrides a block-specific setting specified
with the compile.seqmap.enable_output_inversion  application option.
The compile_fusion  command allows the mapping of sequential elements in the design
to sequential library cells whose output phase is inverted. In certain cases, the tool might
infer a register that has one type of asynchronous control, but your library has the opposite
type of pin. In such cases, the tool maps to the opposite type of register and inverts all the
data inputs and outputs.
Preventing Connections to Register QN Pins
During sequential mapping, the tool can map registers to library cells that have both Q and
QN pins, if doing so improves the QoR. However, you can prevent the tool from using the
QN pin of such registers by setting the compile.seqmap.disable_qn_usage  application
option to true.
Mapping of Synchronous Enable Logic to a MUX
When the RTL contains synchronous enable logic, the compile_fusion  command maps
the enable logic to library cells with a synchronous enable pin. When the library cells with
a synchronous enable pin are not available, the compile_fusion  command maps the
pushed-out synchronous logic to a MUX, as shown in this figure.
Fusion Compiler™ User Guide
W-2024.09-SP3
239

<!-- page 240 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
To enable the mapping to MUXs, set the map_sync_enable_to_mux  attribute on the
SEQGEN cells before compile. For example,
fc_shell> set_attribute "A1/B/reg[30] mid/sub1/Q_reg[0]" \
   -name map_sync_enable_to_mux -value true
fc_shell> set_attribute "mid3/apbif_reg/Q_reg[4]" \
   -name map_sync_enable_to_mux -value true
fc_shell> compile_fusion
Identification of Shift Registers
During compile, the tool can automatically identify shift registers in the design. The
compile_fusion -to initial_opto  command maps the first register to a scan cell and
the other cells to nonscan cells, as shown in this figure.
Q
D
___
RST
D
SI
SE
CLK
Q
Q
D
Q
D
Q
SO
This capability improves the sequential design area and reduces congestion
because of fewer scan-signals for routing. To disable this capability, set the
compile.seqmap.identify_shift_registers  application option to false. The default is
true.
Fusion Compiler™ User Guide
W-2024.09-SP3
240

<!-- page 241 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
Controlling Register Replication
You can perform logic optimization by running the compile_fusion -to logic_opto 
command. To identify registers that you want the tool to replicate during logic
optimization, use the set_register_replication  command. This command sets the
register_replication  attribute on the specified registers and improves the timing by
balancing fanout. During logic optimization, the specified registers are replicated and the
loads of the original registers are evenly distributed among the new replicated registers
when the -num_copies  option is used. When you use the -max_fanout  option, the tool
computes the number of copies and attempts to distribute loads evenly without violating
the maximum fanout constraints.
You can control the number of copies that are created by using one of the following
methods:
•
Specify the total number of registers after replication, including the original, by using
the -num_copies  option.
•
Specify the maximum fanout of the replicated registers by using the -max_fanout 
option.
If you specify both options, the -max_fanout  option is ignored.
The following example specifies that the tool should replicate the regA and regB registers
by creating one additional copy of each register:
fc_shell> set_register_replication -num_copies 2 regA
fc_shell> set_register_replication -num_copies 2 regB
Figure 34  shows the regA and regB registers before and after optimization.
Figure 34
Before and After Register Replication
r1
r2
r3
Out1

Out2
r1
r2
r3
RegB
regA
RegA
regB
regA
regB
Out2
Out1
Fusion Compiler™ User Guide
W-2024.09-SP3
241

<!-- page 242 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
You can include logic in the fanin or fanout of the specified register by using the
-include_fanin_logic  or -include_fanout_logic  option. You can specify any
startpoint in the fanin or endpoint in the fanout of the register.
The following example specifies that the tool should replicate the A_reg register and the
logic in the path from this register to the U1 cell:
fc_shell> set_register_replication -num_copies 2 A_reg \
   -include_fanout_logic U1
To specify endpoint registers or primary output ports that must be driven
by the original register after replication, as shown in Figure 35, use the
-driven_by_original_register  option.
The following example specifies that after replication, the r0 register must drive the r1, r2,
and r3 registers:
fc_shell> set_register_replication -num_copies 3  r0 \
    -driven_by_original_register {r1 r2 r3}
Figure 35
Using the -driven_by_original_register Option
r0
r1
r2
r3
Out1

Out2

Out3
r0
r1
r2
r3
Out1

Out2

Out2
r0_rep1
r0_rep2
Endpoint Aware Register Replication
The duplicate_logic  command enables you to replicate registers based on their timing
endpoints and replicates the combinational paths between a register's output pin and its
timing endpoints. The existing set_register_replication  command only considers
the immediate loads of parent register for replication, but with the duplicate_logic 
command, you can replicate the register according to the timing endpoints. It is
Fusion Compiler™ User Guide
W-2024.09-SP3
242

<!-- page 243 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
recommended to use the duplicate_logic  command after the logic_opto  stage and
before the insert_dft  step to ensure that replicated registers can be properly added to
the scan chains during the DFT process.
The benefits of using the duplicate_logic  command are as follows:
•
Unlike the set_register_replication  command, which is a compile directive, you
can execute the duplicate_logic  command at any compile breakpoint, offering
greater flexibility.
•
It duplicates the entire fanout cone of a register, including all timing endpoints, rather
than just immediate loads.
•
Enables independent optimization of duplicated logic cones, improving design
performance.
•
Allows you to divide timing endpoints into clusters for targeted duplication.
fc_shell> duplicate_logic -num_copies <number> [-endpoints
 <list_of_ports/pins>] [get_pins <register_pin>]
There are certain scenarios where the duplicate_logic  command is not supported.
•
Scan-stitched Registers: Copies are not added to scan chains. If this limitation is
encountered, an error message is displayed.
•
Multibit Cells: Replication of multibit cells is not supported. An error message indicates
this limitation when it occurs.
•
Clock Gates in the Fanout Cone: Clock gates are treated as timing endpoints, and the
registers driven by the clock gates are not considered for duplication. Cloning of clock
gates is not supported.
•
Unified Power Format (UPF) Boundaries: If a logic cone crosses a Unified Power
Format (UPF) boundary, the duplication process is terminated and an error message is
displayed.
•
ECO Regions: New ports cannot be added within ECO hierarchies. If a fanout cone
includes an ECO port, the duplication process is terminated.
•
dont_touch  Nets: Duplication gets terminated if any dont_touch  nets are found in the
fanout cone.
•
Size-Only dont_touch  Cells: Duplication is not allowed for size-only combinational
cells or registers unless the compile.seqmap.replicate_size_only_registers 
option is explicitly set to true.
Enabling Endpoint Aware Register Replication
You can use the get_pins  command to specify the register pin to be duplicated.
Fusion Compiler™ User Guide
W-2024.09-SP3
243

<!-- page 244 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
fc_shell> get_pins R/q
You can use the following options with the duplicate_logic  command to enable logic
duplication:
•
Use the -num_copies  option to define the number of copies to create.
fc_shell> duplicate_logic -num_copies 2 [get_pins R/q]
•
Use the -endpoints  option to specify a subset of timing endpoints for duplication.
fc_shell> duplicate_logic -num_copies 2 -endpoints {pin1 pin2 pin3}
 [get_pins R/q]
•
Use the following command to assign specific endpoints to each copy. Here each
endpoint list specified is driven by one exclusive copy. In this example, endpoint A
is driven by one copy and endpoint B and endpoint C together are driven by another
copy.
duplicate_logic -num_copies 1 -endpoints {endpoint A} -endpoints 
 {endpoint B, endpoint C}  { [get_pins R/q]
Controlling Register Merging
By default, the tool performs register merging during optimization. To disable register
merging, set the compile.seqmap.enable_register_merging  application option to
false. The default is true. Information about which registers are being merged is stored
in the .svf file, and the output log file shows information messages about register merging.
You can also control register merging based on the attribute setting by using the
set_register_merging  command. To enable register merging during optimization,
specify a true  value to set the register merging attribute on the specified object list. To
disable register merging, specifies a false  value for the specified object list. The objects
can include leaf cells, hierarchical cells, and modules.
This example specifies not to merge registers that have the u1/count_reg string in the
instance names:
fc_shell> set_register_merging "u1/count_reg*" false
This example specifies not to merge all flip-flops of u1 instance name:
fc_shell> set_register_merging "u1" false
Fusion Compiler™ User Guide
W-2024.09-SP3
244

<!-- page 245 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
Selectively Removing or Preserving Constant and Unloaded
Registers
To optimize the design by reducing area, the tool can automatically detect and remove
constant registers and unloaded registers. You can control this behavior as described in
the following topics:
Removing Constant Registers
Certain registers in a design might never change state because they have constant values
on one or more input pins. These constant values can either be directly at the input or
result from the optimization of fanin logic that eventually leads to a constant input of the
register. Eliminating such registers can improve area significantly.
By default, the compile_fusion  command removes constant registers and prints an
information message in the compile log file. This table lists cases in which a sequential
element can be eliminated.
Type of register
Data
Preset
Reset
Simple, constant data
1 or 0
Preset and constant data 1
1
X
Constant preset
X
1
Reset and constant data 0
0
X
Constant reset
X
1
Preset, reset, and constant data 1; reset
always inactive
1
X
0
Preset, reset, and constant data 0; preset
always inactive
0
0
X
2-input XOR gate where one input is 0
X
Retention register where D and Q pins
are directly connected
1 or 0
To disable constant register removal for the entire block you are synthesizing, set the
compile.seqmap.remove_constant_registers  application option to false, changing it
from its default of true. To control constant register removal for a specific cell or module ,
use the set_constant_register_removal  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
245

<!-- page 246 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
For example, the following settings prevent the tool from removing the constant register
named reg11:
fc_shell> set_constant_register_removal reg11 false
The following settings globally disables constant register removal for the entire block
except for the module named sub5 :
fc_shell> set_app_option -name compile.seqmap.remove_constant_registers
 -value false
 
fc_shell> set_constant_register_removal [get_module sub5] true
Information about removed constant registers is written to the verification guidance .svf file
and the compile log file. To report the constant registers removed during compile, use the
report_constant_registers  command.
Removing Unloaded Registers
During optimization, the tool deletes registers with outputs that do not drive any load. The
combinational logic cone associated with the input of the register can also be deleted
if the cell is not used in the design. Register outputs can become unloaded because of
redundancy in the circuit or as a result of constant propagation. In some designs where
the registers have been instantiated, the outputs might already be unloaded.
By default, the compile_fusion  command removes unloaded registers in the design and
prints an information message in the compile log file. To disable this capability for the block
you are synthesizing, set the compile.seqmap.remove_unloaded_registers  application
option to false, changing it from its default of true. To control unloaded register removal
for a specific cell or module , use the set_unloaded_register_removal  command.
For example, the following settings prevent the tool from removing the unloaded register
named reg22:
fc_shell> set_unloaded_register_removal reg22 false
The following settings globally disables unloaded register removal for the entire block
except for the module named sub5 :
fc_shell> set_app_option -name compile.seqmap.remove_unloaded_registers
 -value false
 
fc_shell> set_unloaded_register_removal [get_module sub5] true
To report the unloaded registers that were removed during compile, use the
report_unloaded_registers  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
246

<!-- page 247 -->

Chapter 3: Physical Synthesis
Controlling Mapping and Optimization
Feedback
Reporting Cross-Probing Information for Optimized Registers
The compile_fusion  command mergers registers and removes constant and
unloaded registers during register optimization. To print the RTL file name and
line number of these optimized register in the compile_fusion  command log
file and in the report_transformed_registers  command output, set the
compile.seqmap.print_cross_probing_info_for_removed_registers  application
option to true.
The following table shows the messages printed out during the different types of register
optimization.
Table 22
Cross-Probing Information Messages Printed During Register Optimization
Register Optimization
Information Message
Constant register removal
Information: The register 'a/b_reg 
{ {/user/test/design.v:49} }' is removed as 
constant 0 (SQM-4100)
Unloaded register removal
Information: The register 
'a/c_reg{ {/user/test/design.v:193} }' is removed 
because it is unloaded. (SQM-4101)
Register merging
Information: The register 'a_reg[1] 
{ {/user/testcases/top.v:113} }' is removed because 
it is merged to 'a_reg[0]'. (SQM-4102)
The following example output shows the cross probing information that is reported by the
report_transformed_registers  command:
Legend:
        c0r - Constant 0 Register Removed
        c1r - Constant 1 Register Removed
        ul  - Unloaded Removed
        inv - Inverted
        rep - Replicated
        mrg - Merged register
        mb  - Mutibit
        mbd - Mutibit debanked
Register                         Transformation                 Filename: 
 Line number
-------------------------------------------------------------------------
-------
mega_shift_reg                   c0r                           
 {{a/b/test1.v:112}}
Carry_Flag_reg                   ul                            
 {{a/b/test2.v:117}}
Fusion Compiler™ User Guide
W-2024.09-SP3
247

<!-- page 248 -->

Chapter 3: Physical Synthesis
Performing Multibit Optimization
Feedback
mega_shift_reg[10]               mrg (mega_shift_reg[31])      
 {{a/b/test3.v:121 }}
Controlling High-Fanout-Net Synthesis
The tool performs high-fanout-net synthesis during the initial_drc  stage
of the compile-fusion command. To use globally routed nets to determine
the topology for the buffers inserted during high-fanout synthesis, set the
compile.initial_drc.global_route_based  application option to true. After high-
fanout synthesis, which is performed during the DRC fixing stage of the compile_fusion 
command, the global routes are deleted.
Global-route-based buffering benefits designs with high congestion in routing channels
such as the channels between banks of macros. This feature increases the runtime of the
compile_fusion  command. Therefore, you should enable it only for designs with highly
congested routing channels.
Performing Multibit Optimization
The Fusion Compiler  tool can combine (bank) single-bit registers or smaller multibit
registers and replace them with equivalent larger multibit registers. For example, the tool
can combine eight 1-bit registers or four 2-bit register banks and replace them with one
8-bit register bank or two 4-bit register banks. The tool merges single-bit registers only if
they have the same timing constraints, and it copies the timing constraints to the resulting
multibit register.
Figure 36
Replacing Multiple Single-Bit Register Cells With a Multibit Register Cell
Two 1-bit register cells
One 2-bit register cell
Replace with
D
Q
D
Q
2
2
D
Q
SI
SE
SI
SE
SI
SE
Fusion Compiler™ User Guide
W-2024.09-SP3
248

<!-- page 249 -->

Chapter 3: Physical Synthesis
Performing Multibit Optimization
Feedback
Replacing single-bit registers with multibit registers reduces
•
Area due to shared transistors and optimized transistor-level layout
•
The total clock tree net length
•
The number of clock tree buffers and clock tree power
The tool can also split (debank) large multibit registers into smaller multibit registers or
single-bit registers, if it improves the total negative slack.
Some logic libraries have mixed-drive-strength multibit registers where some bits have a
higher drive strength than others. For designs that use such cells, if a violating path goes
through a lower-drive-strength bit, the tool can rewire the mixed-drive-strength multibit cell
such that the violating path goes through a higher-drive-strength bit.
Performing Integrated Multibit-Register Optimization
To perform integrated multibit register optimization during the compile_fusion  command,
1. Enable multibit register optimization by setting the compile.flow.enable_multibit 
application option to true.
When you do so, by default, the tool performs the following multibit optimizations during
different stages of the compile_fusion  command:
◦
Combines single registers or smaller register banks at the RTL level to create larger
register banks during the initial_map  stage
To disable this feature, set the compile.flow.enable_rtl_multibit_banking 
application option to false.
◦
Splits multibit register banks created at the RTL level if the register bank includes
registers on critical timing paths during the logic_opto  stage
To disable this feature, set the compile.flow.enable_rtl_multibit_debanking 
application option to false.
◦
Creates multibit register banks considering placement during the initial_opto 
stage
To disable this feature, set the
compile.flow.enable_physical_multibit_banking  application option to false.
You can enable placement-based multibit banking during the final_place  stage
of the compile_fusion  command, instead of the initial_opto  stage, by setting
the compile.flow.enable_second_pass_multibit_banking  application option
to true  and the compile.flow.enable_physical_multibit_banking  application
option to false.
Fusion Compiler™ User Guide
W-2024.09-SP3
249

<!-- page 250 -->

Chapter 3: Physical Synthesis
Performing Multibit Optimization
Feedback
You should enable placement-based multibit banking either during the
initial_opto  stage or the final_place  stage; not both.
◦
Splits multibit register banks, if it improves total negative slack (TNS), during the
initial_opto  and final_opto  stages
To disable this feature, set the compile.flow.enable_multibit_debanking 
application option to false.
2. (Optional) .
3. Specify settings for multibit register banking by using the set_multibit_options 
command.
For example, the following command excludes the reg[1] cell from multibit optimization
during the RTL-banking stage:
fc_shell> set_multibit_options -exclude [get_cells "reg[1]"] \
   -stage rtl
The following command specifies that during the physical-banking stage, the tool banks
only registers that are connected to the same bus:
fc_shell> set_multibit_options  -bus_registers_only \
   -stage physical
4. (Optional) Control multibit register optimization using application options as shown in
the following table.
Table 23
General Application Options for Controlling Multibit Register Optimization
To do this
Set this application option
Ignore scan flip-flops that are not included in
the SCANDEF information during banking
multibit.banking.enable_strict_scan_check  to
true
Consider multibit register library cells with
multiple scan-in pins and internal scan-in pins
during banking
multibit.banking.lcs_consider_multi_si_cells  to
true
Enable banking of registers driven by
equivalent integrated-clock-gating (ICG) cells
When you enable this feature,the tool might
loose nondefault routing rules applied to
the nets connected to the clock-gating cells.
Therefore, check and reapply these nondefault
routing rules after optimization.
multibit.banking.across_equivalent_icg  to true
Fusion Compiler™ User Guide
W-2024.09-SP3
250

<!-- page 251 -->

Chapter 3: Physical Synthesis
Performing Multibit Optimization
Feedback
To do this
Set this application option
Enable timing-driven banking of power
management cells
The tool skips fixed cells and cells marked
with dont_touch, legalize_only, and
user-specified size_only  attributes
mv.cells.enable_multibit_pm_cells  to true
Include cells with user-specified size_only 
settings during physical banking and
debanking
multibit.common.exclude_size_only_cells  to
false
Enable multibit register rewiring for
thecompile_fusion  command
compile.flow.enable_multibit_rewiring  to true
Consider the toggle rate when performing
RTL-based multibit reordering at the
logic_opto  stage
compile.flow.enable_toggle_aware_rtl_multibit_
reordering  to true
Enable site aware debanking, clock useful
skew (CUS), driver sizing, and early debanking
of bottleneck multibit registers
Multibit debanking features
impact the debanking in the
initial_opto (compile_fusion),
the final_place, and the final_opto 
(compile_fusion/place_opt)stages.
Multibit debanking doesn’t impact RTL
debanking, which is enabled in the
logic_opto  stage of the compile_fusion 
command.
opt.common.enable_multibit_feature  to true
Specify the type of timing constraints set on
scan pins of the registers, to ignore them
during multibit banking
multibit.banking.ignore_scan_cstr_list  to true
5. (Optional) Create a multibit register bank from specific single-bit registers as described
in Creating a Multibit Register Bank From Specific Single-Bit Registers.
6. (Optional) Control the naming style used for multibit banking as described in Specifying
Naming Styles for Multibit Registers.
7. Perform optimization by using the compile_fusion  command.
8. (Optional) Report multibit information.
To report the multibit register banks inferred by the tool, use the
report_transformed_registers -multibit  command, as described in Reporting
Multibit Registers.
Fusion Compiler™ User Guide
W-2024.09-SP3
251

<!-- page 252 -->

Chapter 3: Physical Synthesis
Performing Multibit Optimization
Feedback
To report multibit statistics such as the total number of single-bit and multibit registers,
the multibit banking ratio, and so on, use the report_multibit  command.
For more information about how to determine why multibit register banking is not
performed for specific cells, see Identifying Why Multibit Banking Is Not Performed.
9. (Optional) Analyze the multibit banking components in the GUI as described in Viewing
Multibit Components in the GUI.
Creating a Multibit Register Bank From Specific Single-Bit
Registers
Before you run the compile_fusion  command on an RTL design, you can create
a multibit bus consisting of specific unmapped single-bit registers by using the
create_multibit  command. Then, when you run the compile_fusion  command,
during the initial_map  stage, the tool maps the single-bit cells of the bus created by the
create_multibit  command into a multibit register bank.
The single-bit registers you specify with the create_multibit -sort  command must
•
Be unmapped
•
Be of the same type
•
Be in the same logical hierarchy
•
Not be part of an existing bus
In the following example, the single-bit cells are combined in alphanumeric descending
order, which is reg4, reg3, reg2, and reg1:
fc_shell> set_app_option -name compile.flow.enable_multibit -value true
fc_shell> create_multibit {reg2 reg4 reg1 reg3} -sort descending
fc_shell> compile_fusion
In the following example the single-bit cells are combined in alphanumeric ascending
order, which is reg1, reg2, reg3, and reg4:
fc_shell> set_app_option -name compile.flow.enable_multibit -value true
fc_shell> create_multibit {reg2 reg4 reg1 reg3} -sort ascending
fc_shell> compile_fusion
In the following example, the single-bit cells are combined in the specified order, which is
reg2, reg4, reg1, and reg3:
fc_shell> set_app_option -name compile.flow.enable_multibit -value true
fc_shell> create_multibit {reg2 reg4 reg1 reg3} -sort none
fc_shell> compile_fusion
Fusion Compiler™ User Guide
W-2024.09-SP3
252

<!-- page 253 -->

Chapter 3: Physical Synthesis
Performing Multibit Optimization
Feedback
Note:
You must set the compile.flow.enable_multibit  application option to
true  before you run the create_multibit  command on unmapped single bit
registers. If not, the tool issues the following error message:
Error: create_multibit command failed: multibit flow is 
 disabled. (MBIT-068)
Specifying Naming Styles for Multibit Registers
Fusion Compiler  allows you to customize the naming styles for multibit registers. You can
use the application options described in this topic to modify the default naming styles to
match the requirements of your design flow or a third-party tool.
Specifying a Name Separator
When creating the name for a multibit register, the tool concatenates the names of the
single-bit registers and uses the _ character as the name separator. For example, when
the tool combines the single-bit registers named reg1 and reg2, the multibit register is
named reg1_reg2.
To change the default name separator, use the
multibit.naming.multiple_name_separator_style  application option.
Specifying a Name Prefix
To specify a prefix for the multibit register name, use the multibit.naming.name_prefix 
application option.
Compacting Hierarchical Names
When combining single-bit registers with hierarchical names, the tool uses the full
hierarchical names of the single-bit registers for the concatenated multibit register name.
For example, when the tool combines the single-bit registers named A/B/P/reg1 and A/B/
Q/reg2, the multibit register is named A/B/P/reg1_A/B/Q/reg2.
To make the multibit register name more compact, specify that
common hierarchical names should not be repeated by setting the
multibit.naming.compact_hierarchical_name  application option to true. If you do
so, when the tool combines the single-bit registers named A/B/P/reg1 and A/B/Q/reg2, the
multibit register is named A/B/P/reg1_Q/reg2.
Specifying a Range Separator for Contiguous Bits of a Bused Register
When combining contiguous bits of a bused register, the tool uses the : character as the
range separator. For example, when the tool combines single-bit bused registers named
regA[0], regA[1], and regA[2], the multibit register is named regA[2:0].
Fusion Compiler™ User Guide
W-2024.09-SP3
253

<!-- page 254 -->

Chapter 3: Physical Synthesis
Performing Multibit Optimization
Feedback
To change the range separator, use the multibit.naming.range_separator_style 
application option.
Specifying an Element Separator for Noncontiguous Bits of a Bused Register
When combining noncontiguous bits of a bused register, the tool uses the , character as
the element separator. For example, when the tool combines the single-bit bused registers
named regA[1] and regA[3], the multibit register is named regA[3,1].
To change the element separator, use the multibit.naming.element_separator_style 
application option.
Specifying the Expanded Naming Styles When Combining Elements of a
Multidimensional Register Array
To specify the expanded naming styles for the multibit registers created
by combining elements of a multidimensional register array, use the
multibit.naming.expanded_name_style  application option. For more information on
this application option, see the man page.
Reporting Multibit Registers
After you run the compile_fusion  command, you can report the registers
that are transformed due to multibit banking and debanking by using the
report_transformed_registers -multibit  command.
The following example shows a portion of a report generated by the
report_transformed_registers -multibit  command.
fc_shell> report_transformed_registers -multibit
...
****************************************
Attributes:
mb  - multibit
mbd - multibit debanked
...
Register      Optimization
-----------------------------------
MB_2_MB_1     mb (source:MB_2, MB_1)
MB_0_MB_3     mb (source:MB_0, MB_3)
MB_5, MB_6    mbd (source: MB_5_MB_6)
Fusion Compiler™ User Guide
W-2024.09-SP3
254

<!-- page 255 -->

Chapter 3: Physical Synthesis
Performing Multibit Optimization
Feedback
Identifying Why Multibit Banking Is Not Performed
To report a summary of the multibit banking ratio, a list of reasons for not banking or
debanking cells, and the number of cells for each reason, use the report_multibit 
command, as shown in the following example:
fc_shell> report_multibit
****************************************
Report : report_multibit
...
...
 
****************************************
 
Total number of sequential cells:                       4020
Number of single-bit flip-flops:                        3149
Number of single-bit latches:                           29
Number of multi-bit flip-flops:                         842
Number of multi-bit latches:                            0
 
Total number of single-bit equivalent cells:            853
(A)   Single-bit flip-flops:                            3149
(B)   Single-bit latches:                               29
(C)   Multi-bit flip-flops:                             5352
(D)   Multi-bit latches:                                0
 
Sequential cells banking ratio ((C+D)/(A+B+C+D)):       62.74%
Flip-flop cells banking ratio ((C)/(A+C)):              62.96%
BitsPerflop:                                            2.13
 
Reasons for sequential cells not mapping to multibit during RTL Banking:
 
Explanations:
   r12: Cell is single bit because its parent multibit cell was debanked 
 due to improve timing (Number of cells: 91)
   r31: Cell cannot be banked to multibit because it is assigned to use 
 single-bit lib cell (Number of cells: 63)
 
 
Reasons for multibit sequential cells not debanking to single bit cells 
 during RTL Debanking:
 
Explanations::
   r45: Multibit cell cannot be debanked because it is not critical 
 enough (Number of cells: 478)
To report all the cells that are ignored during banking and debanking, use the
-ignored_cells  option with the report_multibit  command.
To report the compatible multibit and single-bit library cells that can be used for banking
and debanking, use the check_multibit_library  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
255

<!-- page 256 -->

Chapter 3: Physical Synthesis
Performing Multibit Optimization
Feedback
The following example generates a compatible library cell report for RTL banking and
debanking:
fc_shell> check_multibit_library -stage RTL \
   -banking -debanking
****************************************
Report : check_multibit_library
Flow   : RTL BANKING
****************************************
----------------------------------------------------------------
Single bit Lib cell      Compatibility       Multi bit Lib cell
----------------------------------------------------------------
SB_reg1       PIN ORDER MISMATCH  MB_reg1
SB_reg2                  COMPATIBLE          MB_reg2
----------------------------------------------------------------
Singlebit with NO Multibit Equivalents
----------------------------------------------------------------
SB_reg3
 
****************************************
Report : check_multibit_library
Flow   : RTL DEBANKING
****************************************
----------------------------------------------------------------
Multi bit Lib cell      Compatibility       Single bit Lib cell
----------------------------------------------------------------
MB_reg2                 COMPATIBLE          SB_reg2
MB_reg1                 PIN ORDER MISMATCH  SB_reg1
----------------------------------------------------------------
Multibit with NO Singlebit Equivalents
----------------------------------------------------------------
MB_reg3
Improving the Banking Ratio
During the initial_mapping  stage, the tool can prioritize the use of
sequential library cells that have functionally equivalent multibit library cells.
After you run the compile_fusion  command, if the report_multibit 
-ignored_cells  command indicates that many cells were not banked due to
a lack of multibit cells in the library, you can enable this feature by setting the
compile.seqmap.prefer_registers_with_multibit_equivalent  application option to
true  and rerunning the compile_fusion  command. However, enabling this feature might
degrade the design QoR.
Fusion Compiler™ User Guide
W-2024.09-SP3
256

<!-- page 257 -->

Chapter 3: Physical Synthesis
Performing Multibit Optimization
Feedback
Viewing Multibit Components in the GUI
Fusion Compiler  uses the WordView infrastructure to map multibit components. To view
multibit components in the GUI, you must complete the following requirements:
•
Ensure the library contains multibit components in .ndm format.
•
Enable multibit component mapping by setting the compile.flow.enable_multibit 
application option as follows:
fc_shell> set_app_options -name compile.flow.enable_multibit \
 -value true
Follow these steps to view multibit components in WordView:
1. Read the RTL by using the analyze  and elaborate  commands.
2. Run the compile_fusion -to initial_opto  command.
The tool maps the bused registers to multibit components during compile.
3. (Optional) Check the multibit component mapping information by using the
report_cells  command. For example,
The RTL contains the reg_state bused register.
module top (...);
output [2:0] reg_state;
always @(posedge clk)
   reg_state <= next_reg_state;
endmodule
The report shows that the reg_state bus register is mapped to the MB_DFF multibit
component.
fc_shell> report_cells [get_cells *reg_state_reg* -hierarchical]
...
Cell                 Reference     Library        Attributes
---------------------------------------------------------------
reg_state_reg[2:0]   MB_DFF        my_mb_lib      n
Mapping Combinational Multibit Cells
Combinational multibit cells are library cells, where a single cell implements multiple logic
functions. The Fusion Compiler  tool:
•
Banks single-bit combinational cells to multibit combinational cells.
•
Debanks multibit combinational cells as needed to improve QoR.
Fusion Compiler™ User Guide
W-2024.09-SP3
257

<!-- page 258 -->

Chapter 3: Physical Synthesis
Performing Multibit Optimization
Feedback
Figure 37
Combinational Multibit Library Cells
To enable combinational multibit mapping during the initial_opto  and final_opto 
stages, use the opt.common.enable_multibit_combinational_cells  application
option with the set_app_options  command:
fc_shell> set_app_options -name
 opt.common.enable_multibit_combinational_cells -value true
Note:
By default, the tool debanks the multibit combinational cells.
Fusion Compiler™ User Guide
W-2024.09-SP3
258

<!-- page 259 -->

Chapter 3: Physical Synthesis
Performing Multibit Optimization
Feedback
Figure 38
Combinational Multibit Library Cell Flow
To print the combinational multibit cells created for each library reference, use the
-combinational  option with the report_multibit  command, as shown in the following
example:
fc_shell> report_multibit -combinational
---------------------------------------------------------------------
#Outputs  Reference            Number of instances   Single-bit
                                                     Equivalent
---------------------------------------------------------------------
2        combo_mbit_lib_cell1       257                 514
4        combo_mbit_lib_cell2        57                 228
---------------------------------------------------------------------
To check the compatible single-bit equivalent cell of combinational multibit library cells, use
the -combinational  option with the check_multibit_library  command, as shown in
the following example:
fc_shell> check_multibit_library -combinational
------------------------------------------------------------------------
Combinational          Compatibility         Equivalent Singlebit
Multibit LibCell                                    LibCell
------------------------------------------------------------------------
combo_mbit_lib_cell1    Compatible              combo_sbit_lib_cell1
                        Don't use Mismatch      combo_sbit_lib_cell2
combo_mbit_lib_cell2    PVT mismatch            combo_sbit_lib_cell3
------------------------------------------------------------------------
Fusion Compiler™ User Guide
W-2024.09-SP3
259

<!-- page 260 -->

Chapter 3: Physical Synthesis
Running Concurrent Clock and Data Optimization
Feedback
Running Concurrent Clock and Data Optimization
Changing clock latencies can balance the slack in successive timing path stages to
optimize clock and data paths. This capability is called concurrent clock and data (CCD)
optimization, which can reduce total negative slacks (TNS), worst negative slacks
(WNS), area, and leakage power. In addition, it can improve correlation between physical
synthesis and place-and-route.
Useful Skew
This figure shows how concurrent clock and data optimization allows for clock skew to
remove negative slack and potential area and leakage recovery.
Fusion Compiler™ User Guide
W-2024.09-SP3
260

<!-- page 261 -->

Chapter 3: Physical Synthesis
Running Concurrent Clock and Data Optimization
Feedback
Controlling Concurrent Clock and Data Optimization
By default, the tool performs concurrent clock and data optimization during the
compile_fusion  command. You can disable it by setting the compile.flow.enable_ccd 
application option to false. The default is true.
During concurrent clock and data optimization,
•
The tool uses ideal clock tree, and it updates clock latencies and balance points for all
active scenarios.
•
The tool adjusts the register latencies within the delayed and advanced latency settings
for the most critical sequential elements in the design.
By default, the maximum delayed latency is 100 ps, and the maximum advanced
latency is 300 ps.
•
All path groups are considered for useful skew computation.
•
All boundary timing paths are considered during concurrent clock and data
optimization.
Note:
In an incremental compile, enabling concurrent clock and data optimization has
no effect.
For best results, you should also do the following:
•
Enable the hold scenario even during compile to reduce hold violations that are caused
by clock latency insertions during concurrent clock and data optimization.
The tool considers the hold scenario only for concurrent clock and data optimization,
but not for other optimization steps.
•
Enable concurrent clock and data optimization for the clock_opt  command.
Controlling Clock Latencies, Path Groups, and Boundary Paths
To specify a maximum delayed latency for useful skew computation, set the
ccd.max_postpone  application option to a specific value, as shown in the following
example:
fc_shell> set_app_options \
   ccd.max_postpone 50
Fusion Compiler™ User Guide
W-2024.09-SP3
261

<!-- page 262 -->

Chapter 3: Physical Synthesis
Running Concurrent Clock and Data Optimization
Feedback
To specify a maximum advanced latency for useful skew computation, set the
ccd.max_prepone  application option to a specific value, as shown in the following
example:
fc_shell> set_app_options \
   ccd.max_prepone 100
To omit useful skew computation for specific path groups, specify one or more path groups
with the ccd.skip_path_groups  application option as follows:
fc_shell> set_app_options ccd.skip_path_groups path_group_list
To disable concurrent clock and data optimization for boundary timing paths, set the
ccd.optimize_boundary_timing  application to false, changing it from its default
of true. All optimization on I/O paths and latencies for boundary registers will not be
adjusted to improve register to register timing.
fc_shell> set_app_options ccd.optimize_boundary_timing false
Reducing Dynamic Voltage Drop
When running the compile_fusion  command, you can reduce dynamic voltage
drop across a block by enabling dynamic power shaping optimization by setting the
compile.flow.enable_dps  application option to true. The tool performs dynamic power
shaping optimization during the final_opto  stage of the compile_fusion  command.
When you enable this feature, the tool performs power analysis and uses useful
skew techniques to reduce dynamic voltage drop. Optionally, you can customize the
power analysis performed during dynamic power shaping optimization by using the
ccd.dps.use_case  application option.
Specifying Optimization Targets at the Preroute Stage
When performing concurrent clock and data optimization using the compile_fusion 
command, you can give a higher priority to the WNS optimization of
•
Certain path groups by specifying them by using the ccd.targeted_ccd_path_groups 
application option, as shown in the following example:
fc_shell> set_app_options -name ccd.targeted_ccd_path_groups \
   -value {PG1 PG2}
If a path group you specify with this application option is also specified as a path group
to skip with the ccd.skip_path_groups  application option, the path group is skipped
during concurrent clock and data optimization.
Fusion Compiler™ User Guide
W-2024.09-SP3
262

<!-- page 263 -->

Chapter 3: Physical Synthesis
Performing Test Insertion and Scan Synthesis
Feedback
•
Certain endpoints by specifying a file containing the endpoints by using the
ccd.targeted_ccd_end_points_file  application option, as shown in the following
example:
fc_shell> set_app_options \
   -name ccd.targeted_ccd_end_points_file \
   -value endpoint_targets.tcl
If you specify both path groups and endpoints, the tool optimizes only the specified
endpoints that are in the specified path groups.
•
The worst 300 timing paths by setting the ccd.enable_top_wns_optimization 
application option to true
Transferring to Back End
To transfer the clock latencies and balance points from the front-end tool to the back-end
tool, use the write_ascii_files  command. The command writes the design.MCMM
directory, which contains timing contexts in Tcl files for . For example,
The design.MCMM/scenario_scenario.tcl file contains the following clock latency settings:
set_clock_latency -clock [get_clocks {CLK}] -0.3 [get_pins {d_reg[4]/CP}]
set_clock_latency -clock [get_clocks {CLK}] 0.1 [get_pins {d_reg[7]/CP}]
The design.MCMM/mode_mode.tcl file contains the following balance points:
set_clock_balance_points -clock [get_clocks {CLK}] \
   -balance_points [get_pins {d_reg[4]/CP}] \
   -consider_for_balancing true \
   -rise -delay 0.3 -corners [get_corners {default}]
set_clock_balance_points -clock [get_clocks {CLK}] \
   -balance_points [get_pins {d_reg[7]/CP}] \
   -consider_for_balancing true
   -rise -delay -0.1 -corners [get_corners {default}]
Performing Test Insertion and Scan Synthesis
Fusion Compiler  test synthesis solution enables transparent implementation of DFT
capabilities into the Synopsys synthesis flow without interfering with functional, timing,
signal integrity, or power requirements.
The test solution for Fusion Compiler  consists of two stages:
•
Scan Synthesis Flow
•
Minimizing Glitches on Asynchronous Set and Reset Lines of Scan Registers
Fusion Compiler™ User Guide
W-2024.09-SP3
263

<!-- page 264 -->

Chapter 3: Physical Synthesis
Performing Test Insertion and Scan Synthesis
Feedback
Benefits of two-stage test insertion include
•
Better timing, area, power, and congestion QoR for logic and DFT synthesis at the
same time
•
Better integration of power intent and DFT logic
•
Improved congestion optimization that considers the placement for compressor and
decompressor (codec) test logic
•
Eliminating the incremental compile step to synthesize and place the DFT logic
Scan Synthesis Flow
Specifying synthesis constraints specific to DFT insertion for certain registers must be
mapped to non-scan versions and the core wrapper reuse threshold. To specify the DFT
configurations:
1. Execute compile_fusion -from initial_map -to logic_opto.
2. Specify the DFT configurations such as DFT signals, chain counts, test modes, and so
on.
3. Complete the DFT insertion. For more information about DFT insertion, see the
TestMAX DFT User Guide.
4. Execute compile_fusion -from initial_place.
Note:
You must create scan test and scan in and scan out ports before importing
floorplan information. In addition, the floorplan must contain the physical
locations of the test and scan ports.
Scan-Only Script Example
# Set up the library
...
# Read the design
...
# Specify any registers that should not be mapped to scan equivalent, and 
 also to be excluded from any scan chains
set_scan_element false <registers that should not be mapped to scan 
 equivalent>
# Run compile_fusion to logic_opto step
compile_fusion -to logic_opto
# DFT Specifications:
# Scan chain setup
set_scan_configuration -chain_count sc
# DFT signals
# Clocks and asynchronous resets
Fusion Compiler™ User Guide
W-2024.09-SP3
264

<!-- page 265 -->

Chapter 3: Physical Synthesis
Performing Test Insertion and Scan Synthesis
Feedback
set_dft_signal -view existing -type ScanClock \
   -port clk -timing [list 45 55]
set_dft_signal -view existing -type Reset \
   -port reset_n -active_state0
# Scan in, scan out, scan enable
set_dft_signal -view spec -type ScanDataIn -port SI
set_dft_signal -view spec -type ScanDataOut -port SO
set_dft_signal -view spec -type ScanEnable -port SE
# Scan Synthesis steps
create_test_protocol
dft_drc
preview_dft
insert_dft
# Continue from initial_place step
compile_fusion -from initial_place -to initial_opto
# Perform post dft_drc
dft_drc -test_mode Internal_scan
# Generate post dft_drc verbose report
report_dft_drc_violations -test_mode Internal_scan -rule all
# Write out Scandef
write_scan_def design.scan.def
# Write out test model
write_test_model -output design.ctl
# Save output for TetraMAX
write_test_protocol -output design.scan.spf  \
   -test_mode Internal_scan
write_verilog -hierarchy all design.v
Minimizing Glitches on Asynchronous Set and Reset Lines of
Scan Registers
When a design switches between the functional and scan modes, glitches might occur
on asynchronous set and reset lines of scan registers, which can reset the state of these
registers. The tool can prevent this by adding gating logic to the asynchronous set and
reset lines.
To enable this feature, you must specify a top-level port to control the gating logic by using
the set_register_async_gating_pin -port  command. This control port must be a
predefined port in the RTL that is not connected to any other net. To get information about
such gated scan registers, run the report_async_gated_registers  command after
physical synthesis.
The added gating logic can be an AND or OR gate, depending on the polarity of the
asynchronous pins on the scan registers. When gating logic is added, the Formality tool
requires additional information to verify the design and the Fusion Compiler tool generates
an appropriate .svf file that disables the gating logic in the functional mode.
Note:
This feature is supported only for the in-compile DFT flow.
Fusion Compiler™ User Guide
W-2024.09-SP3
265

<!-- page 266 -->

Chapter 3: Physical Synthesis
Specifying Settings for Performance, Power, and Area Improvement
Feedback
Specifying Settings for Performance, Power, and Area
Improvement
The following topics provide information settings you can use to improve performance,
power, and area (PPA) of a design:
•
Enabling High-Effort Timing Mode
•
Enabling Enhanced Delay Optimization to Improve Total Negative Slack
•
Enabling High-Effort Area Mode
•
Enabling the Embedded Area Optimization Flow
Enabling High-Effort Timing Mode
In most cases, you can achieve better timing QoR by enabling high-effort timing mode for
compile. To enable this mode, set the compile.flow.high_effort_timing  application
option to 1.
Running high-effort timing mode during compile can increase runtime because the tool
performs multiple passes of placement and optimization to obtain optimal timing results.
Enabling Enhanced Delay Optimization to Improve Total Negative
Slack
You can improve the total negative slack of a block by using path groups to focus the
tool on fixing more violating paths during optimization. However,using this technique can
increase the runtime and degrade the area and power QoR.
To enable enhanced delay optimization techniques that improve total negative slack, set
the compile.flow.enhanced_delay_opto_for_pg  application option to 1. This feature
has better runtime and better area and power QoR, as compared to the extensive use of
path groups to improve total negative slack.
Enabling High-Effort Area Mode
On designs that need further reduction of area, set the compile.flow.high_effort_area 
application option to true.
Running high-effort area mode during compile might increase runtime because the tool
performs multiple passes of placement and optimization to obtain optimal area results.
Fusion Compiler™ User Guide
W-2024.09-SP3
266

<!-- page 267 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
Enabling the Embedded Area Optimization Flow
During the logic_opto  stage of the compile_fusion  command, as an initial step, the tool
performs timing optimization and DesignWare reselection and ungrouping. After this initial
step, the tool can perform an optional embedded area optimization flow before moving on
to other optimization techniques performed during the logic_opto  stage.
The embedded area optimization flow consists of dedicated ungrouping, fast area-
driven logic restructuring, and light timing optimization. To enable this feature, set the
compile.flow.areaResynthesis  application option to true.
This feature can reduce the area of blocks with many DesignWare hierarchies.
Performing Design Analysis
Use the reports generated by Fusion Compiler  to analyze and debug your design. You
can generate reports before and after you compile your design. Generate reports before
compile to check that you have set attributes, constraints, and design rules properly.
Generate reports after compile to analyze the results and debug your design.
This section includes the following topics:
•
Reporting Commands and Examples
•
Reporting Logic Levels in Batch Mode
•
Querying Specific Message IDs
•
Measuring Quality of Results
•
Comparing QoR Data
•
Comparing and Summarizing Logfiles
•
Generating Logsum Reports
Reporting Commands and Examples
This table shows some reporting commands to report QoR, timing, area, and so on.
Use this command
To do this
report_area
Report area information of the current design.
- Area is based on physical libraries.
- Numbers of ports and nets are not reported.
Fusion Compiler™ User Guide
W-2024.09-SP3
267

<!-- page 268 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
Use this command
To do this
report_qor
Report QoR information and statistics for the current design.
- Information is based on physical libraries.
report_timing
Report the timing information of the current design.
report_power
Calculate and report dynamic and static power of the design or
instance.
report_clock_gating
Report total clock-gating statistics of the design.
report_logic_levels
Report logic levels of the design.
report_area Example
fc_shell> report_area -designware -hierarchy -physical
****************************************
Report : area
Design : test
...
****************************************
Information: Base Cell (com): cell XNOR2ELL, w=3300, h=6270 (npin=3)
Information: Base Cell (seq): cell LPSDFE2, w=10560, h=6270 (npin=5)
Number of cells:                      8
Number of combinational cells:        4
Number of sequential cells:           4
Number of macros/black boxes:         0
Number of buf/inv                     0
Number of references                  2
Combinational area:               49.66
Buf/Inv area:                      0.00
Noncombinational area:           231.74
Macro/Black box area:              0.00
Total cell area:                 281.40
____________________________________________________________________
 
Hierarchical area distribution
------------------------------
                       Global cell area            Local cell area
                       ---------------------------------------------
Hierarchical cell      Absolute  Percent  Combi-   Noncombi-  Black-
                       Total     Total    national national   boxes
Design
--------------------------------------------------------------------
test                   281.40    100.0    37.24    231.74     0.00
test
mult_10                 12.41      4.4    12.41      0.00     0.00
DW_mult_uns_J1_H3_D1
--------------------------------------------------------------------
Total                                     49.66    231.74     0.00
Fusion Compiler™ User Guide
W-2024.09-SP3
268

<!-- page 269 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
 
Area of detected synthetic parts
----------------------------------
                                            Perc.of
Module       Implem.   Count       Area   cell area
----------------------------------------------------
DW_mult_uns  pparch        1       12.41       4.4%
----------------------------------------------------
Total:                     1       12.41       4.4%
 
Estimated area of ungrouped synthetic parts
-------------------------------------------
                               Estimated   Perc. of
Module       Implem.   Count        area  cell area
----------------------------------------------------
DW_mult_uns  pparch        3       48.28      17.2%
----------------------------------------------------
Total:                     3       48.28      17.2%
 
Total synthetic cell area:         60.69   21.6% (estimated)
____________________________________________________________
 
Core Area:                          1767
Aspect Ratio:                     1.0902
Utilization Ratio:                0.1593
 
The above information was from the logic library.
The following information was from the physical library:
 
Total moveable cell area:          281.4
Total fixed cell area:               0.0
Total physical cell area:          281.4
Core area:                         0.000, 0.000, 40.260, 43.890
report_qor Example
fc_shell> report_qor
***********************************************
Report : qor
Design : top
...
***********************************************
Scenario              'SC1'
Timing Path Group     'clk'
-----------------------------------------------
Levels of Logic:                             6
Critical Path Length:                     0.28
Critical Path Slack:                     -0.19
Critical Path Clk Period:                 0.30
Total Negative Slack:                    -0.80
No. of Violating Paths:                     11
Worst Hold Violation:                    -0.07
Total Hold Violation:                    -0.13
Fusion Compiler™ User Guide
W-2024.09-SP3
269

<!-- page 270 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
No. of Hold Violations:                  32.00
-----------------------------------------------
 
Cell Count
-----------------------------------------------
Hierarchical Cell Count:                     2
Hierarchical Port Count:                    24
Leaf Cell Count:                           287
Buf/Inv Cell Count:                         45
Buf Cell Count:                              4
Inv Cell Count:                             41
CT Buf/Inv Cell Count:                       0
Combinational Cell Count:                  208
Sequential Cell Count:                      79
Macro Count:                                 1
-----------------------------------------------
 
Area
-----------------------------------------------
Combinational Area:                     419.34
Noncombinational Area:                  736.26
Buf/Inv Area:                            67.60
Total Buffer Area:                        9.66
Total Inverter Area:                     57.94
Macro/Black Box Area:                  2337.90
Net Area:                                    0
Net XLength:                                 0
Net YLength:                                 0
-----------------------------------------------
Cell Area (netlist):                   3493.49
Cell Area (netlist and physical only): 3493.49
Net Length:                                  0
 
Design Rules
-----------------------------------------------
Total Number of Nets:                      363
Nets With Violations:                        0
Max Trans Violations:                        0
Max Cap Violations:                          0
-----------------------------------------------
report_transformed_registers Example
The report_transformed_registers  command reports the following information about
registers that are modified or removed during compile:
•
Sequential output ports inversion
•
Constant registers that are removed and the constant values
•
Constant registers that are preserved by users
•
Unloaded registers that are removed
Fusion Compiler™ User Guide
W-2024.09-SP3
270

<!-- page 271 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
•
Unloaded registers that are removed during elaboration and compile
•
Unloaded registers that are preserved by users
•
Register merging
•
Register replication
•
Shift registers
•
Multibit registers
•
Summary of register optimizations
•
Unloaded registers that are removed during the elaboration stage
Use the report_transformed_registers  command only on a mapped design generated
by compile or incremental compile. If you run the command on an unmapped design, the
report_transformed_registers  command reports no information. The information of
transformed or optimized registers is stored in the design library, so you can query the
same information by using the report_transformed_registers  command in different
sessions.
For example,
fc_shell> report_transformed_registers
****************************************
Report: report_transformed_registers
Version: ...
Date: ...
****************************************
Legend:
C0p - constant 0 register preserved
C1p - constant 1 register preserved
C0r - constant 0 register removed
C1r - constant 1 register removed
ulp - preserved unloaded register
ulr - removed unloaded register
mrg - merged register
srh - shift register head
srf - shift register flop
mb  - multibit
rep - replicated
inv - inverted
 
 
Register                                                  Optimization
--------------------------------------------------------- ------------
I_RISC_CORE/I_DATA_PATH/PSWL_Carry_reg                    C0r
I_RISC_CORE/I_STACK_TOP/I3_STACK_MEM/Stack_Mem_reg[0][0]  C0r
I_RISC_CORE/I_STACK_TOP/I3_STACK_MEM/Stack_Mem_reg[1][0]  C0r
Fusion Compiler™ User Guide
W-2024.09-SP3
271

<!-- page 272 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
To report the count of each type of register transformation, specify the -summary  option as
shown in the following example:
fc_shell> report_transformed_registers -summary
****************************************
Report: report_transformed_registers
Version: ...
Date: ...
****************************************
Legend:
C0p - constant 0 register preserved
C1p - constant 1 register preserved
C0r - constant 0 register removed
C1r - constant 1 register removed
ulp - preserved unloaded register
ulr - removed unloaded register
mrg - merged register
srh - shift register head
srf - shift register flop
mb  - multibit
rep - replicated
inv - inverted
 
Register                                Count
----------------------------------------------------------------------
Constant Registers Deleted              12
Constant Registers Preserved            1
Unloaded Registers Deleted              101
Unloaded Registers Preserved            38
Shift Registers                         170
Merged                                  12
Multibit                                10
Inverted                                15
Replicated                              4
Reporting Logic Levels in Batch Mode
As an alternative to displaying logic-level histograms in the GUI, you can report logic levels
by using the report_logic_levels  command on the command line or in a script (batch
mode).
Note:
You must have a mapped design to run logic-level reporting.
You can use the command to report logic levels of
•
The entire design or a selected path group
•
All types of paths, including same-clock paths, cross-clock paths, infeasible paths, and
multicycle paths in all scenarios
Fusion Compiler™ User Guide
W-2024.09-SP3
272

<!-- page 273 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
The report contains logic distribution and timing information in the summary, logic-level
distribution, and logic-level path report sections. By default, buffers and inverters are not
reported.
To report logic levels,
1. (Optional) Set a specific logic-level threshold other than the default by using the
set_analyze_rtl_logic_level_threshold  command.
By default, the tool derives the logic-level threshold based on the delay values required
for the paths.
◦
To set a logic-level threshold for the entire design, enter
fc_shell> set_analyze_rtl_logic_level_threshold threshold_value
◦
To set a logic-level threshold for a specific path group, enter
fc_shell> set_analyze_rtl_logic_level_threshold \
   -group path_group threshold_value
The path group setting overrides the global threshold of the entire design.
◦
To reset all threshold values, enter
fc_shell> set_analyze_rtl_logic_level_threshold -reset
◦
To reset a specific group setting, enter
fc_shell> set_analyze_rtl_logic_level_threshold \
   -group path_group -reset
2. (Optional) Specify the fields in the summary section of the report by setting the
shell.synthesis.logic_level_report_summary_format  application option. The
default contains five fields: "group period wns num_paths max_level". You can
specify up to eight fields. For example,
fc_shell> set_app_options \
   -name shell.synthesis.logic_level_report_summary_format \
   -value "group num_paths max_level min_level avg_level"
...
3. (Optional) Specify the fields in the path group section of the report by setting the
shell.synthesis.logic_level_report_group_format  application option. The
default contains five fields: "slack ll llthreshold startpoint endpoint". You
can specify up to ten fields. For example,
fc_shell> set_app_options \
   -name shell.synthesis.logic_level_report_group_format \
Fusion Compiler™ User Guide
W-2024.09-SP3
273

<!-- page 274 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
   -value "slack ll ll_buf_inv clockcycles startclk endclk"
...
4. Report logic levels by using the report_logic_levels  command. The following
example generates a logic-level report of the clk_i path group:
fc_shell> report_logic_levels -group clk_i
Querying Specific Message IDs
To query specific information, warning, or error message IDs that occurred during the
previous command step, you can use the check_error  command.
Follow these steps to set up and query the message IDs:
1. Specify the message IDs to query by using the global scope application option,
shell.common.check_error_list.
fc_shell> set_app_options -name shell.common.check_error_list \
   -value {DES-001 CMD-005}
shell.common.check_error_list {DES-001 CMD-005}
2. Use the link  command as an example for the previous command step.
fc_shell> link
Error: Current block is not defined. (DES-001)
3. Query the specified message IDs that were issued during the link  command step by
using the check_error  command.
fc_shell> check_error -verbose
{DES-001}
1
The result shows that the DES-001 message ID was issued during the link  command
step. If none of the specified message IDs was issued, the check_error  command
returns 0.
Measuring Quality of Results
To measure the quality of results (QoR) of the design in the current state and store the
quality information in a set of report files, use the create_qor_snapshot  command. You
can capture the QoR information using different optimization strategies or at different
stages of the design and compare the quality of results.
The create_qor_snapshot  command measures and reports the quality of the design
in terms of timing, design rules, area, power, congestion, and so on. It stores the
quality information into a set of snapshot files in a directory named snapshot under the
Fusion Compiler™ User Guide
W-2024.09-SP3
274

<!-- page 275 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
current working directory. To store the quality information in a different directory, use the
time.snapshot_storage_location  application option.
The following example generates a QoR snapshot named r1 using zero wire load for
timing paths in the snapshot directory:
fc_shell> create_qor_snapshot -name r1 -zero_wire_load
...
No. of scenario = 4
s1 = function
s2 = function_min
s3 = test
s4 = test_min
------------------------------------------------------------------------
---
WNS of each timing group:       s1       s2       s3       s4
-------------------------------------------------------------------------
REGIN                        -0.34        -        -        -
fref_clk0                     2.34     3.25        -        -
pld_clk                       0.65     1.65        -        -
pll_fixed_clk_central         0.61     1.65        -        -
REGOUT                        0.39     0.44     1.18     1.72
...
-------------------------------------------------------------------------
Setup WNS:                   -0.34     0.44     1.02     1.10     -0.34
Setup TNS:                 -130.82     0.00     0.00     0.00   -130.82
Number of setup violations:   1152        0        0        0      1152
Hold WNS:                    -0.55    -0.78    -0.30    -1.28     -1.28
...
-------------------------------------------------------------------------
Area:                                                       1200539.606
Cell count:                                                      562504
Buf/inv cell count:                                              145920
Std cell utilization:                                              0.24
...
Querying QoR Snapshots
To retrieve and report the snapshots created by the create_qor_snapshot  command,
use the query_qor_snapshot  command. The query_qor_snapshot  command analyzes
the QoR timing reports previously generated and displays the results in HTML format
according to the specified filters.
In this example, the query_qor_snapshot  command analyzes the placeopt snapshot that
is stored in the snapshot directory and then reports the timing paths with worst negative
slack values between -2.0 ns and -1.0 ns:
fc_shell> create_qor_snapshot -name placeopt
fc_shell> query_qor_snapshot -name placeopt -filters "-wns -2.0,-1.0"
Fusion Compiler™ User Guide
W-2024.09-SP3
275

<!-- page 276 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
Reporting QoR Snapshots
To display QoR information and statistics for the current design, use the report_qor 
command. For example, the following command displays the r1 QoR snapshot that is
stored in the snapshot directory:
fc_shell> report_qor_snapshot -name r1 -display
Removing QoR Snapshots
To remove an existing QoR snapshot from the directory specified by the
time.snapshot_storage_location  application option, use the remove_qor_snapshot 
command. For example, the following command removes the preroute QoR snapshot that
is stored in the snapshot directory:
fc_shell> remove_qor_snapshot -name preroute
Comparing QoR Data
You can generate a web-based report to view and compare your QoR data with a
QORsum report by performing the following steps:
1. (Optional) Configure the QoR data, which is captured and displayed in the subsequent
steps, by using the set_qor_data_options  command.
◦
To specify the most critical power scenarios in your design, use the
-leakage_scenario  and -dynamic_scenario  options.
The tool uses the power scenarios you specify to generate the high-level summary
of the power QoR in the QORsum report. If you do not specify these options, it uses
the active power scenario with the highest total power for both the leakage and
dynamic scenario for the power QoR summary.
These settings are only used for the power QoR summary. The tool uses the power
information of all active power scenarios to capture and report the detailed power
information in the QORsum report.
◦
To specify the most critical clock name and clock scenario, use the -clock_name 
and -clock_scenario  options.
The tool uses the clock name and scenario you specify to generate the high-level
summary of the clock QoR in the QORsum report. If you do not specify these
options, the tool identifies the most critical clock and uses it for the clock QoR
summary.
These settings are only used for the clock QoR summary. The tool uses all clocks to
generate the detailed clock QoR information in the QORsum report.
Fusion Compiler™ User Guide
W-2024.09-SP3
276

<!-- page 277 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
◦
To specify a name to identify the run in the QORsum report, use the -run_name 
option.
By default, the tool names each run with a number, such as Run1, Run2, and so
on. You can use this option to give a more meaningful name to each run. You can
also specify the run name by using the -run_names  option when you generate the
QORsum report by using the compare_qor_data  command in step 3. If you do so,
the tool ignores the run name specify by the set_qor_data_options -run_name 
command.
The following example specifies the leakage-power scenario, dynamic-power scenario,
clock scenario, and the clock to use for the corresponding summary in the QORsum
report:
fc_shell> set_qor_data_options \
   -leakage_scenario S1 -dynamic_scenario S2 \
   -clock_scenario S3 -clock_name sys_clk
2. Collect the QoR data for your report by using the write_qor_data  command. The
write_qor_data  command captures QoR data related to timing, power, runtime, and
other metrics.
You can run the write_qor_data  command multiple times, at each stage of the design
flow at which you want to capture QoR data. Use the -label  and specify a value to
indicate at which stage of the flow you are capturing the data.
By default, the write_qor_data  command captures data relevant to a placed and
optimized design. You can specify the -report_group  option with any of the five
supported value (unmapped, mapped, placed, cts, routed) to tune the set of reports
being captured, based on the state of the flow where you are capturing the data. For
finer-grain control, use the -report_list  option to explicitly specify each report you
want to generate.
The write_qor_data  command captures a standard set of QoR data to disk from
most of the common tool reports like the report_qor  and report_power. If there
is additional custom data to capture that is not part of the command collection, use
the capture_qor_data  command to capture fully custom QoR data or GUI layout
images to include in the web-based QORsum report. This can be used to supplement
the standard QoR data captured by the write_qor_data  command, or to create fully
custom QORsum reports. Related commands include define_qor_data_panel,
that lets you create a new panel in the QORsum report for viewing QoR data, and
set_qor_data_metric_properties, that lets you customize the properties of any
metric column in any QORsum report panel, so you can control things like the style of
coloring, or the thresholds for coloring when comparing data.
3. Generate the QORsum report by using the compare_qor_data  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
277

<!-- page 278 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
This command takes the data captured by one or more runs of the write_qor_data 
command and creates a web-based report for viewing and comparing those results.
You must specify the location of the output of each of the write_qor_data  runs from
the previous step by using -run_locations  option. Each path location corresponds to
the run result that you want to compare.
You can assign a specific name to identify the run in the QORsum report by using the
-run_names  option. If you do so, the tool ignores the run name specify by using the
set_qor_data_options -run_name  command. By default, the tool names each run
by a number, such as run1, run2, and so on.
You can specify the output directory by using the -output  option. By default, the tool
writes the report to a directory named compare_qor_data. To overwrite exiting output
data, use the -force  option. By default, the tool does not overwrite existing output
data.
4. View the generated QORsum report by using the view_qor_data  command.
Figure 39
QORsum Report
For more information about exploring the comparison data, see the following topics:
•
Setting Your Baseline Run
•
Changing the QoR Display Style
Fusion Compiler™ User Guide
W-2024.09-SP3
278

<!-- page 279 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
•
Sorting and Filtering the Data
•
Exploring the Detailed Comparison Data
Setting Your Baseline Run
By default, the first row of data is your baseline run against which all other runs are
compared. The name of the baseline run is highlighted in gold to mark it as the “golden,”
or baseline, result.
The shading of non-baseline cells indicates the direction and degree by which the data
differs from the baseline:
•
Red indicates a degradation  compared to the baseline; green indicates an
improvement compared to the baseline
•
Lighter shading represents a smaller difference compared to the baseline; darker
shading represents a larger difference compared to the baseline
To view the delta thresholds corresponding to each shade, hover the cursor over the
column headers:
Fusion Compiler™ User Guide
W-2024.09-SP3
279

<!-- page 280 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
To change your baseline run, click the Runs button and select a new run as the baseline
from the Baseline Run column, as shown in the following figure:
See Also
•
Changing the QoR Display Style
•
Sorting and Filtering the Data
•
Exploring the Detailed Comparison Data
Changing the QoR Display Style
By default, the comparison tables show the QoR values for all runs. For example, the NVE
number for the following run is 2374:
To cycle through different display styles of the data, right-click anywhere in the table. You
can view the data
•
as a percentage delta against the baseline
•
as an absolute delta against the baseline (shown in italic)
Fusion Compiler™ User Guide
W-2024.09-SP3
280

<!-- page 281 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
For example, as a percentage delta, the NVE number shows 2.7% fewer failing endpoints
than the baseline:
As an absolute delta, the NVE number shows 65 fewer failing endpoints than the baseline:
See Also
•
Sorting and Filtering the Data
•
Exploring the Detailed Comparison Data
Sorting and Filtering the Data
You can sort and filter the run data to reveal patterns in the results and determine the
parameters you want to explore further.
To sort and filter the data, see the following topics:
•
Sorting the Data
•
Filtering Metrics
•
Filtering Runs
•
Example Analysis
See Also
•
Exploring the Detailed Comparison Data
Fusion Compiler™ User Guide
W-2024.09-SP3
281

<!-- page 282 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
Sorting the Data
Click any column header to sort the data using that metric. The first click performs an
ascending sort, while the second click performs a descending sort.
For example, to show the worst TNS numbers at the top of the table and the best TNS
numbers at the bottom, click the TNS column header:
Click the TNS column header again to show the best  TNS numbers at the top and the
worst at the bottom:
Fusion Compiler™ User Guide
W-2024.09-SP3
282

<!-- page 283 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
Filtering Metrics
To control which metrics are displayed in the table, click the Metrics button and select or
deselect the metrics from the Metrics dialog box accordingly.
For example, to show only the setup timing, netlist area, and cell counts, select the metrics
as shown in Figure 40.
Figure 40
Metrics Dialog Box
Filtering Runs
To control which runs are displayed in the table, click the Runs button and select or
deselect the exploration runs accordingly from the Visible Runs (Summary) column.
For example, to display only the first four runs in a table, select the runs as shown in
Figure 41.
Figure 41
Choose Baseline and Visible Runs Dialog Box
Fusion Compiler™ User Guide
W-2024.09-SP3
283

<!-- page 284 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
Example Analysis
The following example demonstrates how you might sort and filter your data to narrow
down the runs you would like to explore further.
Suppose you open the comparison report shown in Figure 42  and set the
util60_aspect1%1_layerM9 run as the base run.
Figure 42
Comparison Report
You could look at your TNS numbers first and sort the data from best TNS to worst TNS,
as shown in the following figure:
Notice that the best TNS runs have the M9 top layer, and the worst have the M7 top layer.
This suggests that restricting the metal layers significantly impacts timing.
Fusion Compiler™ User Guide
W-2024.09-SP3
284

<!-- page 285 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
You could then restrict your analysis to your M9 runs by turning off the visibility of your M7
runs, as shown in the following figure:
Now that you have your best TNS runs, you could compare their congestion by sorting
the GRCOverflow column to show the worst overflow at the top, as shown in the following
figure:
Notice that your higher-utilization runs have more congestion than your lower-utilization
runs. You could restrict your analysis to your lower-utilization runs by turning off the
Fusion Compiler™ User Guide
W-2024.09-SP3
285

<!-- page 286 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
visibility of your higher-utilization runs as shown in Figure 43, leaving you with a
manageable subset of exploration runs that better meet your timing and congestion goals.
Figure 43
Displaying Lower-Utilization Runs
Exploring the Detailed Comparison Data
When you launch the QORsum report, the application opens the QOR Summary table,
which summarizes high-level timing, power, and congestion metrics for each of your runs.
This and other summary views help you sort and filter the data to pinpoint the runs you
want to explore further.
Detailed table panels provide deeper insight into your data than can be found on the
summary tables. For example, a summary table might give a high-level overview of design
timing (WNS, TNS, NVE) at each major stage in the flow. A detailed table might show
more in-depth path-group based timing information, showing the timing numbers for each
separate scenario and path group in the design. This is only one example. There are many
detailed table panels in the QORsum report, that shows information like statistics about
each library cell instantiated in the design (number of instances, type of cell, total, area), or
information about how much wirelength is on each routed metal layer.
A detailed table lets you view this information for up to six different datasets at once. A
dataset is a set of data captured for a specific run and stage/label in the flow. For example,
you might view the route_opt  command results for three different runs at once. Or you
might view one run, but looking at the progression of results across different stages in the
design flow (place_opt, clock_opt, route_opt), as shown in the following figure.
Fusion Compiler™ User Guide
W-2024.09-SP3
286

<!-- page 287 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
Figure 44
Path Group Details
The flows are shown side by side as columns under each metric. For example, the WNS
column group (and the column group of each metric) shows the same six columns labeled
1, 2, 5, 6, 9, 10. These columns represent the results of each flow, and are given a flow
ID number, rather than showing the full flow name, to prevent the columns from being too
wide. The first column under each metric is the baseline, and the other five are the test
flows being compared to that baseline. A legend is shown above the table with the flow ID
number in a gold box (for the baseline) or a blue box (for the test flows), followed by the
flow name. You can expand or collapse the legend by clicking the Legend button. You can
also see the flow ID numbers in the “Choose Baseline and Visible Runs” dialog box, which
is opened by clicking the Runs button.
The detailed table views can display up to six runs at one time (your baseline run, plus
the first five other runs selected in the Choose Baseline and Visible Runs dialog box). To
change the runs that are displayed,
1. Click the Runs button to open the Choose Baseline and Visible Runs dialog box.
2. From the Visible Runs (Summary) column, select or deselect the runs accordingly. This
selects and deselects those runs from the Visible flows (Detailed) column.
Because a detailed table may show hundreds or even thousands of lines of data, it is
not possible to view more than six datasets at a time. But if you want to see more details
about these metrics across all runs and all flow stages/labels loaded into the QORsum
report, there is an alternate view that shows this. This is called the Focused View. It can
be accessed either by clicking the Focused View toggle button at the top of the report (see
Figure 1), or by clicking on the frozen columns on the left side of the detailed table. In the
focused view, you can see the results for all runs and all flow stages for a specific row of
data from a detailed table. For example, in a path-group based timing detailed table, you
might want to focus on the information only for path_group1 in scenarioA. To see this, click
on the row in the detailed table for that path group and scenario. The Focused View for it
opens.
Fusion Compiler™ User Guide
W-2024.09-SP3
287

<!-- page 288 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
Using the same path-group timing example, the focused view shows one path group at a
time. You can change the focus to a different path group by selecting a different scenario
or path group name in the drop-down menus at the top of the report. See Figure 45
Figure 45
Focused View Drop-down Menu
Filtering the Detailed Data
Detailed views offer filters to focus on specific data. Some views have default filters that
are shown automatically. For example, the following detailed views have default scenario
and path group filters: Path Type Details, Path Group Details, and Logic Level Details.
You can modify the default filters by
•
Removing the filter by clicking the X symbol before the filter name
•
Changing the filter value
•
Enable and disable the filter by clicking anywhere on the filter but the X symbol or value
field
You can also apply custom filters to the detailed data. To create a custom filter,
1. Click the Filter button to display the Add Filter fields, which are shown in the following
figure:
2. Define the filter by defining the filter criteria and selecting the datasets to include in the
results.
Fusion Compiler™ User Guide
W-2024.09-SP3
288

<!-- page 289 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
To define the filter, select the column and comparison type, and then specify the
comparison value.
◦
To perform a numeric comparison, select one of the following comparison types: =,
!=, <, <=, >, or >=  and specify a numeric value in the Value field.
◦
To perform a string comparison, select the contains  comparison type and specify a
string value in the Value field.
◦
To perform a regular expression comparison, select the regexp  comparison type
and specify a regular expression in the Value field.
◦
To filter based on the available values of the selected column, select the enum 
comparison type, which populates the Value field with a drop-down menu that
contains the available values, and then enable one or more of the displayed values.
When a value is enabled, a check mark is displayed before the value.
To enable or disable a value, highlight the value by clicking it or navigating to it
by using the Up and Down arrows, and then press Enter, which toggles the value
status. You can also type a string in the Value field to filter the available values in
the drop-down menu. To dismiss selected values, click the X symbol.
3. Apply the filter by clicking the green check mark.
Comparing and Summarizing Logfiles
You can generate an interactive, web-based summary and comparison report to view and
compare your essential logfile data using logsum. This report excludes less useful and
repetitive logfile messaging so that you can focus on what is important, allowing you to
quickly understand full flow logfile results. The logsum report provides sophisticated logfile
comparison to identify the critical differences between runs.
The benefits of using the logsum report for comparing logfiles are:
•
Quick and Easy Access to logfile Data
•
Clear Outline of the Flow
•
Easy Comparison of logfile Data and Messages
•
Extensive Data Capture From Tool Engines
•
Access to Insights Through Filters
Quick and Easy Access to Logfile Data
You can create a single logsum report that provides quick access to all logfile data from as
many Fusion Compiler  runs as you want. You can choose any one logfile to view, or two
logfiles to compare at one time.
Fusion Compiler™ User Guide
W-2024.09-SP3
289

<!-- page 290 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
1. Click Choose Runs  to select the runs you want to view. You can select any runs
loaded into the logsum report. Use the Visible Runs  check boxes to select one run
to view or two runs to compare. Use the Baseline Run option to select which of the
two runs is used as the baseline. The other run is compared to the baseline. Figure 46
shows a comparison of two logfiles.
Figure 46
Comparing Logfiles of Runs
2. From the Logfiles  panel, select a logfile stage to view. Each logfile stage has its own
panel. Typically, a logfile stage corresponds to one Fusion Compiler  session that runs
a major flow step, such as compile_fusion  or clock_opt. When you click Flow
and Runtime, the tool generates a report that shows all major flow steps executed in
Fusion Compiler™ User Guide
W-2024.09-SP3
290

<!-- page 291 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
the flow, as well as their runtime, scalability, memory, and starting and ending lines.
Figure 47  shows the flow and runtime overview.
Figure 47
Flow and Runtime Details
Clear Outline of the Flow
When viewing plain text logfiles, it is difficult to identify the flow stage that you are
viewing. Figure 48  shows how logsum clearly indicates the major flow steps in purple in a
hierarchical structure indicating substeps within a step. For example, the initial_opto 
substep of place_opt  has an optimization phase, which invokes RDE Capture, which in
turn invokes a Congestion Map Update. The logsum report clearly illustrates this hierarchy
of steps and substeps.
Figure 48
Identifying Flow Steps
Fusion Compiler™ User Guide
W-2024.09-SP3
291

<!-- page 292 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
When you view a plain text logfile, or even the logsum report, you might lose track of
the step in the flow that you are currently viewing. logsum has a feature to let you know
the exact step of the row you are looking at. When you hover the mouse over a row, for
example, the row with the blue box in Figure 48, the Flow Step  readout at the top of the
report shows the full flow step hierarchy to that row.
It is also common for one logfile to contain steps that are absent in another logfile, either
due to changes in application option settings or because one logfile is incomplete. When
flow steps are missing from one logfile, this is clearly indicated on both the purple step
rows as well as within the subtables of data where the brown shading shows which logfile
did not have that data, as shown by the red box.
Easy Comparison of Logfile Data and Messages
The logsum report allows you to easily compare logfile data and messages through the
use of various color codes and shades. The colors used to compare metrics are listed in
Table 24. You can also toggle between three display modes for data - values, percentage
delta from the baseline, or an absolute delta form the baseline by clicking the Metric
Display Mode  button. Figure 49  shows the color codes and how the same data appears in
the three display modes.
Table 24
Color Codes for Logfile Data
Color
What it Indicates
Three, increasingly darker shades of green
Increasingly significant improvement in metrics
Three, increasingly darker shades of red
Increasingly significant degradation in metrics
Blue
Important non-numeric difference between runs
Figure 49
Display Modes for Logfile Data
Fusion Compiler™ User Guide
W-2024.09-SP3
292

<!-- page 293 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
Logfile messages are the information, warning, and error messages that appear in the
logfile. These messages use color-coding to indicate their severity. The coloring in the first
column of logfile message rows is shown in the Table 25. The first column displays the
name of the message or a message tag. The second set of columns in the message rows
shows a count of those messages. This count may be colored red or green to indicate
whether significantly more or fewer of those messages appear in one logfile compared to
the other.
Table 25
Color Codes for Logfile Messages
Color
What it Indicates
Orange
Warning messages
For each unique tag, an example message and
a count of that message inside this logfile step
are shown.
Red
Error messages
For each unique tag, an example message and
a count of that message inside this logfile step
are shown.
Blue
Information messages
Each instance of these messages is shown and
the text from both logfiles is shown if there is a
difference between them.
Green
Custom regular expression patterns
Figure 50  shows how easy it is to identify logfile messages based on their color coding.
Figure 50
Logfile Messages
By default, logsum provides a concise view of the logfile to help you focus on the most
important data. When comparing two logfiles, only differences in information and warning
messages are displayed. For example, if an information message indicates a different
placement engine configuration in each run, it is shown. Similarly, if a warning message
Fusion Compiler™ User Guide
W-2024.09-SP3
293

<!-- page 294 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
appears 10 times in one logfile but 1000 times in another, it is highlighted. Error messages
are shown by default for both logfiles, even if they are the same in each. You can change
this by toggling the Informational Messages  subtable filters. Access to Insights Through
Filters provides more information about adjusting subtable filters.
Extensive Data From Tool Engines
You can use the logsum report to view all the essential data from various tool engines
including optimization, placement, routing, legalization, and Clock Tree Synthesis (CTS).
The logsum report organizes this data into separate subtables, presented in chronological
order. Each subtable contains a unique set of reported metrics relevant to the specific tool
engine. Figure 51  shows six different subtables of data covering steps such as high fanout
synthesis, multivoltage cell insertion, optimization and placement.
Figure 51
Viewing Data From Various Tool Engines
Access to Insights Through Filters
Many subtables in the logsum report include filters that allow you to hide or show more
detailed data. You can access all available filters by clicking the Adjust Filters  button, as
shown in Figure 52. The primary purpose of these filters is to provide a high-level overview
of the logfile results by default, while also enabling you to delve deeper into specific areas
of interest.
The default setting of all filters provides an initial logfile view that provides a high-level
overview of the most important logfile data. By disabling or reducing filters, you can view
more detailed information, allowing you to delve deeper into specific areas of interest.
Fusion Compiler™ User Guide
W-2024.09-SP3
294

<!-- page 295 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
Figure 52
Adjusting Filters
Fusion Compiler™ User Guide
W-2024.09-SP3
295

<!-- page 296 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
For example, in Figure 53, the default global route congestion view displays only the last
phase of global routing, showing the total, horizontal, and vertical congestion for that
phase. In this example, the red coloring indicates a degradation of GRCs compared to
the baseline, particularly on the vertical routing layers. By adjusting the filters to view
congestion per layer, you can reveal that the wirelength has shifted from the lower to
upper layers, causing the congestion, especially on the vertical layer M13.
Figure 53
Subtable Before and After Adjusting Filters
Some subtables do not display QoR metrics but, instead, show tool configurations. For
example, they may include informational messages indicating whether optimization is
running in timing or total power mode, or they may list important settings for the placer,
router, or CTS application options. When comparing two log files, these subtables are, by
default, filtered to show only the rows that differ between the runs. This filtering helps to
ignore settings that are common and likely the same in every run, allowing you to focus on
the potentially important differences in tool settings.
Generating Logsum Reports
You can generate a web-based report to view and compare your log files using the logsum 
command, which is executed from the Linux command line. The logsum  utility is located
in the tool release area, specifically in the same ./bin  directory where you find fc_shell.
You can use this command on any Fusion Compiler  log files from version T-2022.03 or
later versions. Additionally, you can run the logsum  command on both completed logfiles
Fusion Compiler™ User Guide
W-2024.09-SP3
296

<!-- page 297 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
and logfiles for runs that are still in progress. The syntax for using the logsum  command is
as follows:
logsum
    -logs         log1_path       log2_path       ...
   [-runs         rundir1_path    rundir2_path    ...]
   [-log_labels   log1_stage_name log2_stage_name ...]
   [-run_labels   run1_name       run2_name       ...]
   [-regex        'pattern1'      'pattern2'      ...]
   [-regex_labels regex_name1     regex_name2     ...]
To specify the paths to your runs and the paths to your logfiles for each run, use the -runs 
and -logs  options, respectively. Setting the Paths to Runs and Logfiles  provides detailed
information about using these options.
To name your logfiles and runs in the report, use the -log_labels  and -run_labels 
options respectively. Naming Runs and Logfiles  provides detailed information about using
these options.
To search for patterns using a regular expression, use the -regex  option. To specify a
name for each regular expression pattern in the report, use the -regex_labels  option.
Matching Custom Regular Expression Patterns  provides detailed information about using
these options.
Setting the Paths to Runs and Logfiles
To configure the paths to your log files, you can use the -runs  and -logs  options. The
-runs  option, which is optional, specifies the directory containing the log files for each run.
The -logs  option, which is required, specifies the individual log files.
When you use the logsum  command with the -runs  and -logs  options, the tool searches
for log files at every combination of <run>/<log>.
The structure of your directory can affect the paths to your run and log files. Here are
examples of different directory structures and their corresponding run and log file paths.
Simple directory structure
Directory structure
rundir/
   logs/
      place.log
      clock.log
      route.log
Run and logfile paths
logsum –runs ./rundir1/logs ./rundir2/logs \
       –logs place.log clock.log route.log
Fusion Compiler™ User Guide
W-2024.09-SP3
297

<!-- page 298 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
Nested directory structure
Directory structure
rundir/
   place/
      logs/
         place.log
   clock/
      logs/
         clock.log
   route/
      logs/
         route.log
Run and logfile paths
logsum –runs ./rundir1 ./rundir2 \
       –logs place/logs/place.log \
             clock/logs/clock.log \
             route/logs/route.log
You can use the -logs  option without the -runs  option in a couple of specific scenarios.
The first scenario is when you want to generate a logfile report for logfiles from a single
run. In this case, point to each log file using the -logs  option. The second scenario is
when you want to generate a logsum report for a single logfile stage across multiple
runs. Again, point to each log file using the -logs  option. The logsum  utility automatically
determines the appropriate case to organize your logfile data correctly. For example, if
each logfile has a different name (compile.log, clock_opt.log, route_opt.log), it
assumes these are different stages of one run. Conversely, if each log file has the same
name (place.log, place.log, place.log), it assumes these are the same stage for
different runs.
Naming Runs and Logfiles
By default, the logsum  command automatically derives run names from the run directory
paths and logfile stages from the logfile names. If the logsum  command cannot derive
these names from the directory paths, it uses generic names such as Run1, Run2, and so
on for runs and Logfile1, Logfile2, and so on for log files. The logsum  command prints
the names that it uses for each run and logfile stage.
For example, if the -runs  paths are ./runs/high_effort_timing  and ./runs/
extreme_power, the tool derives the run names as high_effort_timing  and
extreme_power. Similarly, if the logfile names are place_opt.log, clock_opt.log,
and route_opt.log, it derives the logfile stage names as place_opt, clock_opt, and
route_opt.
Optionally, you can name the run and log files by using the -run_labels  and
-log_labels  options.
Fusion Compiler™ User Guide
W-2024.09-SP3
298

<!-- page 299 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
Here is an example of a directory structure.
runA/
   place/
      run.log
   clock/
      run.log
runB/
   place/
      run.log
   clock/
      run.log
In this example, the run directory names runA  and runB  do not clearly identify the purpose
of the runs. Similarly, the logfile for each stage is named run.log, which does not allow
logsum  to derive a unique logfile name for each stage. You can use the -run_labels  and
-log_labels  options to explicitly label these runs and logfiles as shown here.
logsum -runs ./runA ./runB \
       -logs place/run.log clock/run.log \
       -run_labels high_eff_timing high_eff_cong
       -log_labels place clock
By using the -run_labels  and -log_labels  options, you can provide meaningful names
to your runs and log files, making it easier to identify and manage them in the logsum
report.
Matching Custom Regular Expression Patterns
The logsum  command reports extensive logfile data by default. However, there may be
instances where you need specific lines that are not included in the default capture. The
-regex  option allows you to specify one or more regular expression patterns to show
these lines. Any line in the logfile that matches any of the specified patterns is included in
the logsum  report.
To prevent shell interpretation of special characters, each pattern must be enclosed
in single quotes. Each line matched by a regular expression pattern is labeled in the
first column of the logsum  report. By default, these labels are named user_regex1,
user_regex2, and so on. For more meaningful labels, you can use the -regex_labels 
option to assign custom names to each regular expression pattern.
For example, Figure 54  shows the logsum  report after you run the following command:
logsum –logs compile.log \
    -regex '^RM-info' '^source ' \
    -regex_labels "RM-info" "Script sourced"
Fusion Compiler™ User Guide
W-2024.09-SP3
299

<!-- page 300 -->

Chapter 3: Physical Synthesis
Performing Design Analysis
Feedback
Figure 54
The Logsum Report After Using the -regex Option
Fusion Compiler™ User Guide
W-2024.09-SP3
300
