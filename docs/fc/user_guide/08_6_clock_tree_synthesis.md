# 6 Clock Tree Synthesis


<!-- page 355 -->

Feedback
6
Clock Tree Synthesis
To learn how to perform clock tree synthesis in the Fusion Compiler  tool, see the following
topics:
•
Prerequisites for Clock Tree Synthesis
•
Defining the Clock Trees
•
Verifying the Clock Trees
•
Setting Clock Tree Design Rule Constraints
•
Specifying the Clock Tree Synthesis Settings
•
Implementing Clock Trees and Performing Post-CTS Optimization
•
Implementing Multisource Clock Trees
•
Analyzing the Clock Tree Results
Prerequisites for Clock Tree Synthesis
This topic details the prerequisites required before running the clock tree synthesis.
Before you run clock tree synthesis on a block, it should meet the following requirements:
•
The clock sources are identified with the create_clock  or create_generated_clock 
commands.
•
The block is placed and optimized.
Use the check_legality -verbose  command to verify that the placement is legal.
Running clock tree synthesis on a block that does not have a legal placement might
result in long runtimes and reduced QoR.
The estimated QoR for the block should meet your requirements before you start clock
tree synthesis. This includes acceptable results for
◦
Congestion
If congestion issues are not resolved before clock tree synthesis, the addition of
clock trees can increase congestion. If the block is congested, you can rerun the
Fusion Compiler™ User Guide
W-2024.09-SP3
355

<!-- page 356 -->

Chapter 6: Clock Tree Synthesis
Defining the Clock Trees
Feedback
create_placement  command with the -congestion  and -congestion_effort 
high  options, but the runtime can be long.
◦
Timing
◦
Maximum capacitance
◦
Maximum transition time
•
The power and ground nets are prerouted.
•
High-fanout nets, such as scan enables, are synthesized with buffers.
•
The active scenarios are defined.
By default, the Fusion Compiler  tool synthesizes and optimizes all clocks in all active
scenarios that are enabled for setup or hold analysis.
Defining the Clock Trees
This section details the information required to analyze and define each clock tree before
running clock tree synthesis.
Before you run clock tree synthesis, analyze each clock tree in the block and determine
•
What the clock root is
•
What the required clock sinks and clock tree exceptions are
•
Whether the clock tree contains preexisting cells, such as clock-gating cells
•
Whether the clock tree converges, either with itself (a
convergent clock path, definedclockconvergentconvergent clock path) or with
another clock tree (an
overlaping clock path, definedclockoverlapingoverlapping clock path)
•
Whether the clock tree has timing relationships with other clock trees in the block, such
as interclock skew requirements
Use this information to define the clock trees and validate that the tool has the correct
clock tree definitions.
The Fusion Compiler  tool derives the clock trees based on the clocks defined in the block.
If the derived clock trees do not meet your requirements, you can define clock trees as
described in the following topics:
•
Deriving the Clock Trees
•
Defining Clock Tree Exceptions
•
Restricting Optimization on the Clock Network
•
Copying Clock Tree Exceptions Across Modes
Fusion Compiler™ User Guide
W-2024.09-SP3
356

<!-- page 357 -->

Chapter 6: Clock Tree Synthesis
Defining the Clock Trees
Feedback
•
Deriving Clock Tree Exceptions From Ideal Clock Latencies
•
Handling Endpoints With Balancing Conflicts
Deriving the Clock Trees
The Fusion Compiler  tool derives the clock trees by tracing through the transitive fanout
from the clock roots to the clock endpoints. In general, the tracing terminates when it finds
a clock pin of a sequential cell or macro; however, the tool traces through sequential cells
if they are integrated clock-gating (ICG) cells or their fanout drives a generated clock.
If the clock-gating logic uses a non-unate cell, such as an XOR or XNOR gate, the tool
uses both the positive-unate timing arc and the negative-unate timing arc when tracing
the clock path. If this does not correspond to the functional mode of the block, use the
set_case_analysis  command to hold all nonclock inputs of the cell at a constant value,
which forces the cell into the required functional mode for clock tree synthesis.
For example, suppose a block has the gating logic shown in Figure 80.
Figure 80
Non-Unate Gated Clock
To force the XOR gate (U0) into functional mode for timing analysis, use the following
command:
fc_shell> set_case_analysis 0 U0/B
Identifying the Clock Roots
The Fusion Compiler  tool uses the clock sources defined by the create_clock  command,
which can be either input ports or internal hierarchical pins, as the clock roots.
For nested clock trees with generated clocks, which are defined by the
create_generated_clock  command, the tool considers the master-clock source to be
the clock root, and the clock endpoints of the nested clock tree are considered endpoints
of the master-clock source.
For example, for the netlist shown in Figure 81, the tool considers the CLK port to be the
clock root for the genclk1 generated clock.
Fusion Compiler™ User Guide
W-2024.09-SP3
357

<!-- page 358 -->

Chapter 6: Clock Tree Synthesis
Defining the Clock Trees
Feedback
Figure 81
Nested Clock Tree With a Generated Clock
D
Q
CLK
QN
clk1
genclk1
If the block contains generated clocks, ensure that the master-clock sources are correctly
defined, as incorrect definitions can result in poor skew and timing QoR. In particular,
•
If the tool cannot trace back to the master-clock source, it cannot balance the sink pins
of the generated clock with the sink pins of its source.
•
If the master-clock source is not a clock source defined by the create_clock  or
create_generated_clock  command, the tool cannot synthesize a clock tree for the
generated clock or its source.
Use the check_clock_trees  command to verify that your master-clock sources are
correctly defined, as described in Verifying the Clock Trees.
Specifying the Clock Root Timing Characteristics
To get realistic clock tree synthesis results, you must ensure that the timing characteristics
of the clock roots are correctly modeled.
•
If the clock root is an input port without an I/O pad cell, you must accurately specify the
driving cell of the input port.
If you specify a weak driving cell, the tool might insert extra buffers to try to meet the
clock tree design rule constraints, such as maximum transition time and maximum
capacitance.
If you do not specify a driving cell (or drive strength), the tool assumes that the port has
infinite drive strength.
For example, if the CLK1 port is the root of the CLK1 clock tree, use the following
command to set its driving cell as the CLKBUF cell in the mylib cell library:
fc_shell> set_driving_cell -lib_cell mylib/CLKBUF [get_ports CLK1]
•
If the clock root is an input port with an I/O pad cell, you must accurately specify the
input transition time of the input port.
Fusion Compiler™ User Guide
W-2024.09-SP3
358

<!-- page 359 -->

Chapter 6: Clock Tree Synthesis
Defining the Clock Trees
Feedback
For example, if the CLK1 port is the root of the CLK1 clock tree and the I/O pad cell
has already been inserted, use the following commands to set its input transition time
to 0.3 for rising delays and 0.2 for falling delays:
fc_shell> set_input_transition -rise 0.3 [get_ports CLK1]
fc_shell> set_input_transition -fall 0.2 [get_ports CLK1]
Identifying the Clock Endpoints
When expanding the clock trees, the tool identifies two types of clock nodes:
•
Sink pins
clock tre synthesistop pindefinedexceptions for clock tre synthesistop pinsclock tre exceptionstop pinclock tre sinksdefiningSink pins are the clock endpoints that are used for delay balancing. The tool assumes
an insertion delay of zero to all sink pins and uses this delay during delay balancing.
During clock tree synthesis, the tool uses the clock network to the sink pins in
calculations and optimizations for both design rule constraints and clock tree timing
(skew and insertion delay).
Sink pins are also referred to as balancing pins.
•
Ignore pins
clock tre synthesisexclude pindefinedexceptions for clock tre synthesisexclude pinsclock tre exceptionsexclude pinIgnore pins are clock nodes that are excluded from clock tree timing calculations
and optimizations for skew and insertion delay. The tool uses ignore pins only in
calculations and optimizations for design rule constraints.
During clock tree synthesis, the tool isolates ignore pins from the clock tree by inserting
a guide buffer before the ignore pin. Beyond the ignore pin, the tool never performs
skew or insertion delay optimization, but does perform design rule fixing.
The tool identifies the following clock endpoints as sink pins:
•
A clock pin on a sequential cell (a latch or flip-flop), unless that cell drives a generated
clock
•
A clock pin on a macro cell
Fusion Compiler™ User Guide
W-2024.09-SP3
359

<!-- page 360 -->

Chapter 6: Clock Tree Synthesis
Defining the Clock Trees
Feedback
The tool identifies the following clock endpoints as
clock tre synthesisimplicitexclude pinignore pins:
•
Source pins of clock trees in the fanout of another clock
For example, in Figure 82, the source pin of the driven clock (clk2) is an ignore pin of
the driving clock (clk1). Sinks of the driven clock are not considered sinks of the driving
clock.
Figure 82
Cascaded Clock With Two Source Clocks
CLK
clk1
clk2
•
Nonclock input pins of sequential cells
•
Three-state enable pins
•
Output ports
•
Incorrectly defined clock pins (for example, the clock pin does not have trigger edge
information or does not have a timing arc to the output pin)
•
Buffer or inverter input pins that are held constant by using the set_case_analysis 
command
Note:
The tool does not synthesize a clock tree if its source is held constant by
using the set_case_analysis  command.
•
Input pins of combinational cells or integrated clock-gating cells that do not have any
fanout or that do not have any enabled timing arcs
To verify that the tool has correctly identified the sink pins and ignore pins, examine the
clock trees in the GUI, as described in Analyzing Clock Trees in the GUI.
If the default sink and ignore pins are correct, you are done with the clock tree definition.
Otherwise, first identify any timing settings, such as disabled timing arcs and case analysis
settings, that affect the clock tree traversal.
Fusion Compiler™ User Guide
W-2024.09-SP3
360

<!-- page 361 -->

Chapter 6: Clock Tree Synthesis
Defining the Clock Trees
Feedback
•
To identify disabled timing arcs in the block, use the report_disable_timing 
command
•
To identify case analysis settings in the block, use the report_case_analysis 
command
Note:
Remove any timing settings that cause an incorrect clock tree definition.
If necessary, you can override the default balancing and ignore pin settings by using the
set_clock_balance_points  command, as described in Defining Clock Tree Exceptions.
The implicit ignore on an intermediate pin can be inferred by any of the following reasons:
•
All the register pins in the fanout are EXPLICIT IGNORE
•
Disabled path on a MUX input is caused by the set_case_analysis  command
•
Disabled timing arc on a downstream pin is set by the set_disable_timing,
set_false_path  commands, disable timing due to conditional arcs.
•
set_sense -stop_propogation  constraint on a downstream pin
•
Dangling pin in the downstream path
•
Downstream path goes to a data pin of a register or a subblock
•
Downstream path has an unconstrained output port without any
set_clock_balance_point -consider_for_balancing true  setting
•
Downstream path has a constrained set_output_delay  output port
•
Pins on the path to cascaded create_clock  definition
Note:
This implicit or explicit ignore does not essentially mean that the clock
endpoints are completely excluded from clock tree calculations. Explicit
ignore means, the endpoints are not considered for skew balancing with other
endpoints of the clock, but the portion is considered for DRC fixing in clock tree.
Fusion Compiler™ User Guide
W-2024.09-SP3
361

<!-- page 362 -->

Chapter 6: Clock Tree Synthesis
Defining the Clock Trees
Feedback
Defining Clock Tree Exceptions
Clock tree exceptions are user-defined changes to the default endpoints (balancing and
ignore pins) derived by the tool for a specific clock.
The Fusion Compiler  tool supports the following types of clock tree exceptions:
•
User-defined sink pins
These exceptions define sink pins in addition to those derived by the tool for a clock
tree. For example, you might define a tool-derived ignore pin as a clock sink.
For information about defining sink pins, see Defining Sink Pins.
•
User-defined insertion delay requirements
These exceptions specify special insertion delay requirements for a sink pin (either
derived or user-specified).
For information about defining insertion delay requirements, see Defining Insertion
Delay Requirements.
•
User-defined ignore pins
These exceptions exclude clock endpoints that were derived as sink pins by the tool.
For example, you might define an ignore pin to exclude all branches of the clock tree
that fan out from some combinational logic or to exclude a tool-derived sink pin.
For information about defining ignore pins, see Defining Ignore Pins.
Defining Sink Pins
To define one or more pins as sink pins, use the following syntax:
set_clock_balance_points
   -clock clock
   -consider_for_balancing true
   -balance_points pins
   [-corners corners]
The -clock  option is not required. If you do not use it, the sink pin applies to all clocks.
By default, the insertion delay for the user-specified sink pins is 0. For information about
overriding the default insertion delay, see Defining Insertion Delay Requirements.
When you define sink pins, by default, they apply to all corners. To apply the definition to
specific corners, use the -corners  option.
Fusion Compiler™ User Guide
W-2024.09-SP3
362

<!-- page 363 -->

Chapter 6: Clock Tree Synthesis
Defining the Clock Trees
Feedback
For example, to specify pin U2/A as a sink pin for the CLK clock in the current corner, use
the following command:
fc_shell> set_clock_balance_points -clock [get_clocks CLK] \
   -consider_for_balancing true -balance_points [get_pins U2/A]
To report the user-defined sink pins, use the
remove_clock_tre_exceptions comand-stop_pinscomandsremove_clock_tre_exceptions-stop_pinsreport_clock_balance_points  command.
This command reports both the user-defined sink pins and the user-defined ignore pins.
To remove the sink pin definition from a pin, use the
remove_clock_tre_exceptions comand-stop_pinscomandsremove_clock_tre_exceptions-stop_pinsremove_clock_balance_points 
command.
For example, to remove the sink pin definition from the U2/A pin for the CLK clock, use the
following command:
fc_shell> remove_clock_balance_points -clock [get_clocks CLK] \
   -balance_points [get_pins U2/A]
Defining Insertion Delay Requirements
To override the default phase delay of zero for sink pins (derived or user-specified),
use the -delay  option with the set_clock_balance_points  command to specify the
insertion delay requirements. The tool adds the specified delay (positive or negative) to the
calculated insertion delay up to the specified sink pin.
The syntax to define the insertion delay requirement for one or more sink pins is
set_clock_balance_points
   [-clock clock]
   -delay delay
   [-rise] [-fall] [-early] [-late]
   -balance_points pins
   [-corners corners]
The -clock  option is not required. If you do not use it, the insertion delay requirement
applies to all clocks.
Clock tree synthesis uses the specified delay value for the path delay calculations used to
build the clock tree. By default, the specified delay value is used for both longest-path and
shortest-path calculations for both rising-edge and falling-edge paths. To control when the
specified delay value is used, use the -rise, -fall, -early, and -late  options.
When you define insertion delay requirements, by default, they apply to all corners. To
apply the definition to specific corners, use the -corners  option.
For example, to specify that clock tree synthesis should use an insertion delay of 2.0 ns for
rising-edge shortest-path calculations for the U2/CLK pin for the CLK clock in the current
corner, use the following command:
fc_shell> set_clock_balance_points -clock [get_clocks CLK] \
   -rise -early -delay 2.0 -balance_points [get_pins U2/CLK]
Fusion Compiler™ User Guide
W-2024.09-SP3
363

<!-- page 364 -->

Chapter 6: Clock Tree Synthesis
Defining the Clock Trees
Feedback
To report the user-defined insertion delay for sink pins, use the
remove_clock_tre_exceptions
comand-stop_pinscomandsremove_clock_tre_exceptions-stop_pins
report_clock_balance_points  command. This command reports the user-defined sink
pins, the derived sink pins with user-specified insertion delay, and the user-defined ignore
pins.
Defining Ignore Pins
To define one or more pins as ignore pins, use the following syntax:
set_clock_balance_points
   [-clock clock]
   -consider_for_balancing false
   -balance_points pins
The -clock  option is not required. If you do not use it, all user-defined ignore pins apply to
all clocks.
For the CLK clock tree shown in Figure 83, assume that you want to ignore all branches of
the clock tree beyond the U2 cell. To do so, you would use the following command:
fc_shell> set_clock_balance_points -clock [get_clocks CLK] \
   -consider_for_balancing false -balance_points [get_pins U2/A]
Figure 83
User-Defined Ignore Pin
CLK
A
B
U2
To report the user-defined ignore pins, use the
remove_clock_tre_exceptions comand-stop_pinscomandsremove_clock_tre_exceptions-stop_pinsreport_clock_balance_points 
command. This command reports both the user-defined sink pins and the user-defined
ignore pins.
During clock tree synthesis, the tool adds guide buffers and isolates ignore pins from the
rest of the clock network. During subsequent data path optimization, the tool fixes any
existing DRC violations beyond the guide buffers.
To remove the ignore pin definition from a pin, use the
remove_clock_tre_exceptions comand-stop_pinscomandsremove_clock_tre_exceptions-stop_pinsremove_clock_balance_points 
command.
Fusion Compiler™ User Guide
W-2024.09-SP3
364

<!-- page 365 -->

Chapter 6: Clock Tree Synthesis
Defining the Clock Trees
Feedback
For example, to remove the ignore pin definition from pin U2/CLK for the CLK clock, use
the following command:
fc_shell> remove_clock_balance_points -clock [get_clocks CLK] \
   -balance_points [get_pins U2/CLK]
Ensuring Clock Tree Exceptions are Valid
To identify pins on the clock network, the tool checks if the is_clock_is_used_as_clock 
pin attribute is true  during clock tree synthesis. If you use the
set_clock_balance_points  command to specify a clock tree exception on a pin for
which the is_clock_is_used_as_clock  attribute is false, the tool accepts the exception,
but ignores it during clock tree synthesis.
Consider the clock network in the following figure.
Figure 84
Specifying Exceptions on Pins Beyond the Clock Network
CLK
A
B
U2
D
FF3
Y
n5
By default, the tool sets
•
The is_clock_is_used_as_clock  attribute of the U2/A, U2/Y, and FF3/D pins to
false  and considers the network beyond the U2/A pin as part of the data network
•
The U2/A pin as an ignore pin and excludes the network beyond this from clock tree
synthesis
During clock tree synthesis, the tool adds a guide buffer and isolates the U2/A pin from the
rest of the clock network. During subsequent data path optimization, the tool can fix any
existing DRC violations beyond the guide buffer.
Assume you want clock tree synthesis to fix DRC violations up to the FF3/D pin using
clock tree constraints. To do so, you must
1. Specify the FF3/D pin as an explicit ignore pin as follows:
fc_shell> set_clock_balance_points -clock [get_clocks CLK] \
    -consider_for_balancing false -balance_points [get_pins FF3/D]
Fusion Compiler™ User Guide
W-2024.09-SP3
365

<!-- page 366 -->

Chapter 6: Clock Tree Synthesis
Defining the Clock Trees
Feedback
2. Force clock tree synthesis to consider the FF3/D pin as a pin on the clock network by
using the set_sense -clock_leaf  command as follows:
fc_shell> set_sense -clock_leaf [get_pins FF3/D]
The set_sense -clock_leaf  command sets
◦
The is_clock_used_as_clock  attribute to true  for all the pins of the clock
branches that fanin to the pin specified as the clock leaf
◦
The is_clock_used_as_clock  attribute to false  for all the pins in the fanout from
the pin specified as the clock leaf, and the tool does not propagate the clock beyond
this pin
To check the value of the is_clock_used_as_clock  pin attribute, use the
get_attribute  command, as shown in the following example:
fc_shell> get_attribute [get_pins FF3/D] is_clock_used_as_clock
Restricting Optimization on the Clock Network
You can restrict the optimization on portions of the clock network by specifying
•
Don’t touch settings
These settings identify parts of the clock tree on which clock tree synthesis and
optimization is not performed. You can use don’t touch settings to prevent the
modification of a clock network beyond a specific pin, the buffering of specific nets, or
the sizing of specific cells.
For information about defining don’t touch settings, see Setting Don’t Touch Settings.
•
Size-only settings
These settings identify clock tree cells for which the tool can perform only cell sizing.
Note that these cells can be moved, unless they have a placement status of fixed.
For information about defining size-only settings, see Setting Size-Only Settings.
Setting Don’t Touch Settings
To set a don't touch setting on a clock tree, use the set_dont_touch_network  command.
fc_shell> set_dont_touch_network -clock_only [get_pins pin_name]
The -clock_only  option sets the don't touch setting only on the clock network. If you do
not specify the -clock_only  option, the don't touch setting is set on both the data path
and the clock path.
Fusion Compiler™ User Guide
W-2024.09-SP3
366

<!-- page 367 -->

Chapter 6: Clock Tree Synthesis
Defining the Clock Trees
Feedback
To remove the don't touch setting from a clock tree, use the -clear  option with the
set_dont_touch_network  command.
fc_shell> set_dont_touch_network -clock_only [get_pins pin_name] -clear
You can also set don't touch settings on specific objects in the clock network by using the
set_dont_touch  command.
The following commands set a don't touch setting on a cell and a net:
fc_shell> set_dont_touch [get_cells cell_name] true
fc_shell> set_dont_touch [get_nets -segments net_name] true
To report all the don't touch settings set on the current block, use the report_dont_touch 
command.
fc_shell> report_dont_touch -all
Note:
If a cell has a placement status of fixed, it is treated like a don’t touch cell during
clock tree synthesis.
Setting Size-Only Settings
To set a size-only setting on a cell, use the set_size_only  command.
The following command sets a size-only setting on a cell:
fc_shell> set_size_only [get_cells cell_name] true
To report all the size-only settings set on the current block, use the report_size_only 
command.
fc_shell> report_size_only -all
Copying Clock Tree Exceptions Across Modes
You can specify that the tool copies clock tree exceptions from one mode to one or
more equivalent modes by using the set_clock_tree_options  command with the
-copy_exceptions_across_modes, -from_mode, and -to_mode  options.
The following example specifies that during clock tree synthesis the clock tree exceptions
in the mode name M1 should be copied to the modes name M2 and M3:
fc_shell> set_clock_tree_options -copy_exceptions_across_modes \
   -from_mode M1 -to_mode {M2 M3}
Fusion Compiler™ User Guide
W-2024.09-SP3
367

<!-- page 368 -->

Chapter 6: Clock Tree Synthesis
Defining the Clock Trees
Feedback
Deriving Clock Tree Exceptions From Ideal Clock Latencies
If you have set ideal clock latencies for specific sinks in your design, you can use the
derive_clock_balance_points  command to convert these ideal latency settings to clock
tree exceptions.
The derive_clock_balance_points  command converts ideal latencies specified with
the set_clock_latency  command on clock sink pins to set_clock_balance_points 
commands. Use the derive_clock_balance_points  command before clock tree
synthesis, when the design has ideal clocks.
By default, the derive_clock_balance_points  command
•
Generates balance point constraints for all ideal primary clocks of all active scenarios
that are enabled for setup analysis, hold analysis, or both. It does not generate balance
points for generated clocks.
To generate the balance points for
◦
Specific primary clocks, use the -clocks  option.
◦
All active scenarios of specific corners, use the -corners  option.
•
Calculates a reference latency for each primary ideal clock, which is the sum of the
ideal source and network latency specified on the clock with the set_clock_latency 
command.
To specify a different reference latency value, use the -reference_latency  option.
•
Applies the derived clock balance point constraints to the design.
To generate an output file containing set_clock_balance_points  commands, instead
applying it to the design, use the -output  option.
Balance points that the tool derives are clock and corner specific. Ensure that appropriate
set_clock_latency  constraints are set for all clocks for all modes used for clock tree
synthesis in at least the worst corner.
The tool uses the following formula to derive the delay values for the corresponding
set_clock_balance_points  commands:
(Clock balance point delay value at the sink) =
(Reference latency of the clock) - (Total ideal clock latency at the sink)
The total ideal clock latency at the sink is the sum of the source latency of the clock and
the ideal network latency for the sink.
Fusion Compiler™ User Guide
W-2024.09-SP3
368

<!-- page 369 -->

Chapter 6: Clock Tree Synthesis
Defining the Clock Trees
Feedback
For example, assume you have the following timing constraint settings:
fc_shell> set_clock_latency -source 0.5 [get_clocks clk]
fc_shell> set_clock_latency 1.0 [get_clocks clk]
fc_shell> set_clock_latency 1.5 [get_pins reg1/CK]
fc_shell> set_clock_latency 0.5 [get_pins reg2/CK]
If you run the derive_clock_balance_points  command, the tool derives the following
clock balance point constraints:
fc_shell> set_clock_balance_points -delay -0.5 \
   -balance_points [get_pins reg1/CK] -clock clk -corners worst
fc_shell> set_clock_balance_points -delay 0.5 \
   -balance_points [get_pins reg2/CK] -clock clk -corners worst
To avoid conflicts, do not manually apply any clock balance points for a clock that you
derive balance points with the derive_clock_balance_points  command.
Handling Endpoints With Balancing Conflicts
In some blocks, the clocks have endpoints that are structurally impossible to balance.
The Fusion Compiler  tool can automatically detect endpoints with balancing conflicts and
derive an ignore pin to resolve the conflict. This capability is enabled by default for the
synthesize_clock_trees  and clock_opt  commands. To disable this capability, set the
cts.common.enable_auto_exceptions  application option to false.
Fusion Compiler™ User Guide
W-2024.09-SP3
369

<!-- page 370 -->

Chapter 6: Clock Tree Synthesis
Defining the Clock Trees
Feedback
With this capability, the tool detects and fixes the following types of balancing conflicts:
•
Internal sink pins of modules that have a combinational clock path
If a module contains both internal sink pins and combinational clock paths, it is
impossible to balance the internal sink pins. To resolve the balancing conflict, the tool
defines the internal sink pins as ignore pins.
For example, assume that you have a module that contains a combinational path in
the clock network, as shown in figure (a) in Figure 85, which is represented by the
extracted timing model (ETM) shown in figure (b).
Figure 85
Module With Combinational Clock Path
Q
Clk_out
D
Clk
(a) Netlist
(b) ETM with check pin
Clk
D
Q
Clk_out
Clk_check_pin_1
Combinational delay
In this case, the internal check pin inside the ETM has delays coming from the ETM
timing library; these delays are considered by clock tree synthesis as sinks and are
balanced with other sinks at the top level. If the path to the check pin is the shortest
path, top-level clock tree synthesis cannot insert buffers on the shortest path and
therefore leaves a large skew at the top level. Setting the internal check pin as an
ignore pin resolves the skew issue coming from the ETM.
•
Sink pins that cannot be balanced simultaneously
If a block contains two clocks that drive common sinks, one of which is a clock
pin that is the parent of another sink, due to a generated clock, it is impossible to
simultaneously balance the parent and child clock pins with another common sink. To
resolve the balancing conflict, the tool defines the parent clock pin as an ignore pin.
For example, in Figure 86, FF_gen/CLK and FF0_1-10/CLK are sinks of clkb,
FF1_1-10/CLK and FF0_1-10/CLK are sinks of clka, and FF_gen/CLK is the parent of
Fusion Compiler™ User Guide
W-2024.09-SP3
370

<!-- page 371 -->

Chapter 6: Clock Tree Synthesis
Verifying the Clock Trees
Feedback
FF1_1-10/CLK. In this case, the tool defines FF_gen/CLK as an ignore pin for clkb to
resolve the balancing conflict.
Figure 86
Clock Pins That Cannot Be Balanced Simultaneously
Verifying the Clock Trees
Before you synthesize the clock trees, use the
check_clock_tre comandcomandscheck_clock_trecheck_clock_trees  command to verify
that the clock trees are properly defined. For example, to verify that the CLK clock tree is
properly defined, use the following command:
fc_shell> check_clock_trees -clocks [get_clocks CLK]
If you do not specify the -clock  option, the tool checks all clocks in the current block.
The check_clock_trees  command checks for the following issues:
•
Clock (master or generated) with no sinks
•
Loops in the clock network
•
Multiple clocks reach the same register because of overlapping clocks, but multiple-
clocks-per-register propagation is not enabled
•
Ignored clock tree exceptions
•
Stop pin or float pin defined on an output pin
•
Buffers with multiple timing arcs used in clock tree references
•
Situations that cause an empty buffer list
Fusion Compiler™ User Guide
W-2024.09-SP3
371

<!-- page 372 -->

Chapter 6: Clock Tree Synthesis
Verifying the Clock Trees
Feedback
•
Generated clock without a valid master clock source
A generated clock does not have a valid master-clock source in the following situations:
◦
The master clock specified in create_generated_clock  does not exist
◦
The master clock specified in create_generated_clock  does not drive the source
pin of the generated clock
◦
The source pin of the generated clock is driven by multiple clocks, and some of the
master clocks are not specified with create_generated_clock.
For example, in Figure 87, the GEN_REG/Q pin is driven by both CLKA and
CLKB. If only CLKA is specified as a master clock in a create_generated_clock 
command, GEN_CLK does not have a valid master clock source.
Figure 87
Generated Clock With Invalid Master Clock Source
D
Q
0
1
REG1
REG2
D
Q
D
Q
GEN_REG
CLKA
CLKB
GEN_CLK
For multicorner-multimode designs, the check_clock_trees  command checks all active
scenarios for the following issues:
•
Conflicting per-clock exception settings
•
Conflicting balancing settings
Before you implement the clock trees, you should manually fix the reported issues. Each
message generated by the check_clock_trees  command has a detailed man page that
describes how to fix the identified issue. You can improve the clock tree and timing QoR by
fixing all the issues identified by the check_clock_trees  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
372

<!-- page 373 -->

Chapter 6: Clock Tree Synthesis
Setting Clock Tree Design Rule Constraints
Feedback
Setting Clock Tree Design Rule Constraints
The Fusion Compiler  tool supports the following design rule constraints for clock tree
synthesis:
•
clock tre synthesismaximum capacitanceclock tre design rule constraintmaximum capacitanceMaximum capacitance
To specify maximum capacitance constraints for clock tree synthesis, use the
-clock_path  option with the set_max_capacitance  command.
If you do not specify this constraint, the clock tree synthesis default is 0.6 pF.
•
clock tre synthesismaximum transition timeclock tre design rule constraintmaximum transition timeMaximum transition time
To specify maximum transition time constraints for clock tree synthesis, use the
-clock_path  option with the set_max_transition  command.
If you do not specify this constraint, the clock tree synthesis default is 0.5 ns.
By default, these constraints apply to all corners associated with the current mode. To set
the constraint for a specific mode, use the -mode  option with the get_clocks  command to
identify the clocks. To set the constraint for specific corners associated with the specified
mode, use the -corners  option with the constraint command. Be careful to apply the
correct constraints across all the modes and their associated corners.
For example, to set a maximum transition time of 0.20 ns on all pins in the CLK clock path
for all corners of the current mode, use the following command:
fc_shell> set_max_transition 0.20 -clock_path [get_clocks CLK]
To set different maximum transition time constraints for different corners associated with a
specific mode, use the -mode  option with the get_clocks  command to specify the mode
and use the -corners  option to specify the corner.
For example, to set the maximum transition time to 0.15 ns for corner1 in mode1 and 0.10
ns for corner2 in mode1, use the following commands:
fc_shell> set_max_transition 0.15 -corners corner1 \
   -clock_path [get_clocks -mode mode1]
fc_shell> set_max_transition 0.10 -corners corner2 \
   -clock_path [get_clocks -mode mode1]
To set the same maximum capacitance constraint for different corners associated with a
specific mode, use the following command:
fc_shell> set_max_capacitance 0.6 \
    -clock_path [get_clocks -mode mode2] \
   -corners [get_corner \
      [get_attribute [get_modes mode2] associated_corners]]
Fusion Compiler™ User Guide
W-2024.09-SP3
373

<!-- page 374 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
Specifying the Clock Tree Synthesis Settings
The clock tree synthesis options guide the implementation of the clock trees. The following
topics describe how to set these options:
•
Specifying the Clock Tree References
•
Setting Skew and Latency Targets
•
Enabling Local Skew Optimization
•
Specifying the Primary Corner for Clock Tree Synthesis
•
Preventing Specific Clocks From Being Synthesized
•
Preserving Preexisting Clock Trees
•
Enabling Clock Tree Power Reduction Techniques
•
Enabling Wire Length Aware Power-Driven Relocation
•
Reducing Electromigration
•
Handling Inaccurate Constraints During Clock Tree Synthesis
•
Defining Clock Cell Spacing Rules
•
Creating Skew Groups
•
Defining a Name Prefix for Clock Cells
•
Using the Global Router During Initial Clock Tree Synthesis
•
Specifying Constraints for Clock Nets
•
Constructing Faster Clock Tree to Specific Endpoints
•
Improving Latency-Driven Clock-Gate Splitting
•
Improving the Repeater Levels in Clock Tree
•
Reducing Signal Integrity Effects on Clock Nets
•
Specifying Settings for Clock Latency Adjustments
•
Timing Driven Sink Transition Target
•
Reporting the Clock Tree Settings
•
Pre-CTS Latency Bottleneck Reporting
•
Reporting Auto Exceptions and Summary Tables
Fusion Compiler™ User Guide
W-2024.09-SP3
374

<!-- page 375 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
•
Dynamic Clock Power Improvement for Structural Multisource Clock Tree Synthesis
•
Enabling Target Latency for Skew Groups and ICDB Improvement
•
Debugging and Usability Improvement Using the check_clock_trees Command and
CTS Log File
•
Clock Routing Improvement Using Intelligent Minimum Layer Handling of Clock Nets
Specifying the Clock Tree References
The buffer and inverter cells that can be used to build a clock tree and the reference
cells of the preexisting gates of the clock tree are referred to as clock tree references.
To specify the clock tree references, use the set_lib_cell_purpose -include cts 
command.
Ensure that the list of cells you specify as clock tree references meets the following
criteria:
•
The list contains at least one buffer or one inverter
•
The list contains the library cells of the preexisting gates
If they are not included in the list, the tool is unable to resize these preexisting gates
during clock tree synthesis and optimization. You can automatically derive equivalent
cells for all the preexisting clock tree cells that are not buffers or inverters and specify
them as clock references by using the derive_clock_cell_references  command, as
described in Deriving Clock Tree References for Preexisting Gates.
•
For multivoltage designs with always-on buffering requirements, the list contains
always-on cells
•
The library cells in the reference list do not have a dont_touch  attribute
If library cells have the dont_touch  attribute set on them, they are not used by clock
tree synthesis even if you specify them as clock tree references.
To ensure that clock tree synthesis uses only the specified set of cells and that these cells
are not used by any optimization step other than clock tree synthesis, run the following
commands:
fc_shell> set cts_cells list_of_cells
fc_shell> set_lib_cell_purpose -exclude cts [get_lib_cells]
fc_shell> set_lib_cell_purpose -include none [get_lib_cells $cts_cells]
fc_shell> set_lib_cell_purpose -include cts [get_lib_cells $cts_cells]
Fusion Compiler™ User Guide
W-2024.09-SP3
375

<!-- page 376 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
Deriving Clock Tree References for Preexisting Gates
To ensure that the tool resize preexisting gates in the clock network during clock tree
synthesis and optimization, you must specify equivalent cells as clock references. Not
specifying a complete list of equivalent cells for preexisting gates can affect clock tree
QoR.
You can automatically derive equivalent cells for all the preexisting clock tree cells
and specify them as clock references by using the derive_clock_cell_references 
command.
When you run this command, the tool sets the valid_purpose  attribute to true  on
equivalent library cells of the preexisting clock tree cells that are not buffers or inverters.
This command does not derive equivalent library cells for preexisting buffers and inverters,
Therefore, you must manually specify the buffers and inverters to use for clock tree
synthesis, as shown in the following example:
fc_shell> set_lib_cell_purpose -include cts \
   {tech_lib/clk_buf* tech_lib/clk_inv*}
fc_shell> derive_clock_cell_references
fc_shell> synthesize_clock_trees
Instead of automatically specifying the equivalent library cells of the preexisting clock tree
cells as clock tree references, you can generate a Tcl script that specifies the equivalent
library cells of the preexisting clock tree cells as clock tree references. To do so, use the
-output  option.
fc_shell> derive_clock_cell_references -output cts_leq_cells.tcl
You can edit the output file, source it, and then run clock tree synthesis, as shown in the
following example:
fc_shell> set_lib_cell_purpose -include cts \
   {tech_lib/clk_buf* tech_lib/clk_inv*}
fc_shell> source cts_leq_cells.tcl
fc_shell> synthesize_clock_trees
Restricting the Target Libraries Used
You can restrict the libraries used during clock tree synthesis for the top level or a lower
level of the logical hierarchy of a design by using the set_target_library_subset 
-clock  command. To enable the use of the target library subset, you must set the
opt.common.enable_target_library_subset_opt  application option to 1.
The following example specifies the buf1 and buf2 cells from the HVT_lib and LVT_lib
libraries as clock tree references. However, it restricts the lower-level block named
TSK_BLK to use only the cells from the LVT_lib library for its clock nets. Therefore, only
buf1 and buf2 cells from the LVT_lib library are used as clock references for that block.
Fusion Compiler™ User Guide
W-2024.09-SP3
376

<!-- page 377 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
fc_shell> set_lib_cell_purpose -include cts \
   {HVT_lib/buf1 HVT_lib/buf2 LVT_lib/buf1 LVT_lib/buf2}
fc_shell> set_target_library_subset -clock {LVT_lib} \
       -objects [TOP/TSK_BLK]
fc_shell> set_app_options \
  -name opt.common.enable_target_library_subset_opt -value 1
Setting Skew and Latency Targets
By default, clock tree synthesis tries to achieve the best skew and latency for all clocks.
However, this can lead to area, power, and runtime overhead for low frequency clocks,
which have relaxed skew and latency targets.
•
To specify a skew target, use the -target_skew  option with the
set_clock_tree_options  command.
•
To specify a latency target, use the -target_latency  option with the
set_clock_tree_options  command.
By default, when you define skew and latency targets, they apply to all clocks in all
corners. To define targets for specific clocks, use the -clocks  option. To define targets for
specific corners, use the -corners  option.
To report the user-defined skew and latency targets, use the
report_clock_tree_options  command.
To remove user-defined skew or latency targets, use the remove_clock_tree_options 
command. To remove all skew and latency targets, use the -all  option; otherwise, use
the appropriate -target_skew, -target_latency, -clocks, and -corners  options to
remove the specific targets.
Enabling Local Skew Optimization
During clock tree synthesis, by default, the tool tries to minimize the global skew, which
is the difference between the longest and shortest clock paths. If there is no timing path
between the registers with the longest and shortest clock paths, optimizing global skew
does not improve the timing QoR of the design. However, by optimizing the local skew,
which is the worst skew between launch and capture registers of timing paths, you can
improve the timing QoR of the design. During local skew optimization, the tool works on
improving local skew of all violating setup and hold timing paths.
To enable local skew optimization during the clock tree synthesis and clock tree
optimization stages of the synthesize_clock_trees  and clock_opt  commands, set the
cts.compile.enable_local_skew  and cts.optimize.enable_local_skew  application
options to true.
Fusion Compiler™ User Guide
W-2024.09-SP3
377

<!-- page 378 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
fc_shell> set_app_options -list {cts.compile.enable_local_skew true}
fc_shell> set_app_options -list {cts.optimize.enable_local_skew true}
When you enable local skew optimization using the previous settings, by default, the tool
derives skew targets that help improve the timing QoR, and ignores the target skew you
specify with the set_clock_tree_options -target_skew  command. To prevent the tool
from deriving skew targets, use the following application option setting:
fc_shell> set_app_options \
 -name cts.common.enable_auto_skew_target_for_local_skew -value false
Specifying the Primary Corner for Clock Tree Synthesis
During initial clock tree synthesis, by default, the tool identifies the corner with the worst
clock delays and inserts buffers to balance the clock delays in all modes of this corner.
To identify a specific corner as the primary corner for initial clock tree synthesis, use the
cts.compile.primary_corner  application option.
Preventing Specific Clocks From Being Synthesized
By default, the tool synthesizes all clocks defined with the create_clock  and
create_generated_clock  commands. To prevent the tool from synthesizing a specific
clock, specify it by using the cts.common.skip_cts_clocks  application option.
fc_shell> set_app_options \
   -name cts.common.skip_cts_clocks -value CK_B
Preserving Preexisting Clock Trees
When you perform clock tree synthesis, by default, the tool removes all
preexisting clock buffers and inverters. You can prevent this by setting the
cts.compile.remove_existing_clock_trees  application option to false.
To preserve specific preexisting clock buffers or inverters, apply a don’t touch or size-only
exception on them.
Enabling Clock Tree Power Reduction Techniques
You can enable clock tree power reduction techniques by using the
cts.compile.power_opt_mode  application option as shown in the following table.
Fusion Compiler™ User Guide
W-2024.09-SP3
378

<!-- page 379 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
Table 29
Settings for the cts.compile.power_opt_mode Application Option
To do this
Use this setting
Relocate clock-gating cells closer to their drivers to reduce the length of
input nets of the clock-gating cells, which have high switching activity
gate_relocation
Use clustering techniques to improve power
low_power_targets
Use both clock-gate relocation and clustering techniques to improve
power
all
Enabling Wire Length Aware Power-Driven Relocation
The Fusion Compiler  tool supports improved activity driven clock gate relocation by
controlling the amount of wire length degradation and considering the power impact before
performing the clock gate relocation. To enable activity driven clock gate relocation, set the
cts.compile.power_opt_mode  application option to all  or gate_relocation.
The clock gates are not relocated or moved if:
•
Relocating an integrated clock gate (ICG) has a minor power benefit or degrades
power while degrading wire length.
•
Moving the clock gate has a significant wire length impact for a less power benefit.
Reducing Electromigration
Clock cells consume more power than cells that are not in the clock network. Clock cells
that are clustered together in a small area increase the current densities for the power
and ground rails, which increases the potential for electromigration problems. One way
to avoid the problem is to set spacing requirements between clock cells to prevent local
clumping of the clock cells along a standard cell power rail between the perpendicular
straps.
To use this method to reduce electromigration in the block,
1. Define clock cell spacing rules for the inverters, buffers, and integrated clock-gating
cells in the clock network by using the set_clock_cell_spacing  command, as
described in Defining Clock Cell Spacing Rules.
2. Perform clock tree synthesis by using the synthesize_clock_trees  command,
as described in Performing Standalone Clock Trees Synthesis, or the clock_opt 
command, as described in Synthesizing, Optimizing, and Routing Clock Trees With the
clock_opt Command.
Fusion Compiler™ User Guide
W-2024.09-SP3
379

<!-- page 380 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
Note:
The clock cell spacing rules are also honored by the
balance_clock_groups  command. For information about using this
command, see Balancing Skew Between Different Clock Trees.
3. Check clock cell spacing rule violations by using the check_legality -verbose 
command.
You should not see any violations if you set the appropriate clock cell spacing
constraints.
Handling Inaccurate Constraints During Clock Tree Synthesis
In the early stages of the implementation of a design, the constraints can be inaccurate or
too restrictive. Running clock tree synthesis on such a design can lead to long runtime or
poor clock tree QoR.
You can run clock tree synthesis on such a design, but still get usable results in a
reasonable runtime. To do so, set the following application variable before you begin clock
tree synthesis:
fc_shell> set_app_options \
   -name cts.common.enable_dirty_design_mode -value true
When you use this application option setting, the tool
•
Ignores dont_touch  and dont_touch_network  attribute settings on clock nets.
•
Removes maximum transition and maximum capacitance constraints if they are too
tight.
•
Removes the maximum net length constraint if it is less than 50 microns.
•
Ignores clock cell spacing rules if the horizontal spacing requirement is more than three
times the site height and the vertical spacing requirement is more than twenty times the
site height.
•
Ignores nondefault routing rules if the width plus the spacing requirement of the routing
rule is more than ten times the default width plus the default spacing.
•
Reports balance point delay values that are large enough to cause an increase in clock
insertion delay.
Fusion Compiler™ User Guide
W-2024.09-SP3
380

<!-- page 381 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
Defining Clock Cell Spacing Rules
To define clock cell spacing rules, use the set_clock_cell_spacing  command. At a
minimum, you must specify the minimum spacing in the x-direction or the y-direction;
typically you would specify the minimum spacing in both directions.
To specify the minimum spacing in microns in the
•
X-direction, set the -x_spacing  option to a nonzero value
This value is usually dependent on the library cell’s drive strength and clock frequency.
•
Y-direction, set the -y_spacing  option to a nonzero value
This value is usually less than half a row height.
Note:
Using a large spacing value increases the skew because the cells are spaced
further away from the intended clusters of sinks.
By default, the specified cell spacing requirements apply to all clock cells. To restrict the
clock cell spacing rules to specific
•
Library cells, use the -lib_cells  option
•
Clocks, use the -clocks  option
If adjoining clock cells both have cell spacing rules for a given direction, the sum
of the spacing values applies. For example, if two adjoining clock cells both have a
minimum cell spacing of 5 microns in the x-direction, they are placed at least 10 microns
apart in the x-direction. You can relax the adjoining cell spacing rule by setting the
cts.placement.cell_spacing_rule_style  application option to maximum, in which
case the tool uses the larger of the spacing settings between two adjoining cells instead of
the sum of the spacing settings. For example, the clock cells in the previous example are
placed at least 5 microns apart in the x-direction, instead of 10 microns.
The clock cell spacing rules defined by the set_clock_cell_spacing  command are
honored by the synthesize_clock_trees, balance_clock_groups,  and clock_opt 
commands.
To report clock cell spacing rules, use the report_clock_cell_spacings  command.
To remove clock cell spacing rules, use the remove_clock_cell_spacings  command. By
default, this command removes all clock cell spacing rules. To remove specific clock cell
spacing rules, use the -lib_cells  option.
Fusion Compiler™ User Guide
W-2024.09-SP3
381

<!-- page 382 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
Creating Skew Groups
During clock tree synthesis, you might want to balance a group of sinks only among
each other, and not the rest of the sinks. To do so, define a skew group by using the
create_clock_skew_group  command.
When you use this command, specify the sinks you want to group, by using the -objects 
option.
Optionally, you can specify the following:
•
A clock or generated clock for which to create the skew group by using the -clock 
option.
•
A mode for which to create the skew group by using the -mode  option.
By default, the tool creates the skew group for the current mode.
•
A name for the skew group by using the -name  option.
The following example creates a skew group named sg1 consisting of sinks reg1/CP, reg2/
CP, and reg3/CP:
fc_shell> create_clock_skew_group -name sg1 \
   -objects {reg1/CP reg2/CP reg3/CP}
To report skew groups, use the report_clock_skew_groups  command. To remove skew
groups, use the remove_clock_skew_groups  command.
Defining a Name Prefix for Clock Cells
You can specify a name prefix for the cells added on the clock network during clock tree
synthesis by using the cts.common.user_instance_name_prefix  application option.
The following example specifies CTS_ as the name prefix for the cells added on the clock
network during clock tree synthesis:
fc_shell> set_app_options \
   -name cts.common.user_instance_name_prefix -value "CTS_"
To specify a name prefix for the cells added on the data nets during optimization, including
during the clock_opt  command, use the opt.common.user_instance_name_prefix 
application option, as described in Specifying a Cell Name Prefix for Optimization.
Fusion Compiler™ User Guide
W-2024.09-SP3
382

<!-- page 383 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
Using the Global Router During Initial Clock Tree Synthesis
By default, initial clock tree synthesis uses the virtual router to build the clock trees. For
designs with complex floorplans, this can introduce congestion hotspots and degrade
clock QoR after clock routing.
The tool can use the global router during the initial clock tree synthesis stage of the
synthesize_clock_trees  and clock_opt  commands. To enable this feature, set the
cts.compile.global_route_aware_buffering  application option to true.
Specifying Constraints for Clock Nets
By default, the Fusion Compiler  tool uses the default routing rule and any available routing
layers to route the clock trees.
You can specify the minimum and maximum routing layers for clock nets as described in
Specifying the Routing Resources. These routing layer constraints are used during RC
estimation, congestion analysis, and routing.
To reduce the wire delays in the clock trees, you can use wide wires and higher metal
layers instead.
routing rulenondefault, definedWide wires are represented by nondefault routing rules. To use nondefault
routing rules on the clock nets, you must first define the routing rules and assign them to
the clock nets as described in Using Nondefault Routing Rules.
Constructing Faster Clock Tree to Specific Endpoints
The Fusion Compiler  tool enables you to construct a faster clock tree to specified
endpoints without any additional detouring or delay balancing. This improves clock latency
to the specified endpoints. To achieve a faster clock tree to specific endpoints, you must
create a user skew group for the required endpoints. To create a skew group for a specific
endpoint, use the following command before running the synthesize_clock_tree  or the
build_clock  stage of the clock_opt  command:
fc_shell> create_clock_skew_group -objects <endpoints>
Note:
•
If there is a balancing requirement between the fast endpoints, you must put
them in the same skew group.
•
If there is no balancing requirement between the endpoints, you must create
separate skew groups for each endpoint.
The upstream clock logic of the required skew group endpoints is shared with
the endpoints of the default group or other user skew groups. This leads to
Fusion Compiler™ User Guide
W-2024.09-SP3
383

<!-- page 384 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
detouring for balancing among the endpoints of the default group or other user
skew group.
Figure 88
Faster Clock Tree to Specific Endpoints
If a gate drives both skew group and non-skew group endpoints, the skew
group endpoints might be delayed due to the balancing requirements of the
non-skew group endpoints. In such cases, in addition to creating skew groups,
you must also completely isolate the skew group endpoints from the rest of the
clock tree by cloning the gates along the path to these endpoints. To create a
separate clock path from the clock source to the required endpoints, use the
-to  option with the split_clock_cells  command before clock tree synthesis,
that is, before using the synthesize_clock_trees  or the build_clock  stage
of the clock_opt  command.
fc_shell> split_clock_cells -to $endpoints
The Fusion Compiler  tool enables you to construct a faster clock tree by identifying the
optimal cloning solution to achieve the best latency for the group of specified sinks.
To achieve a fast clock tree to certain endpoints, use the split_clock_cells -to <
$sinks> -latency_driven  command. The endpoints must also be created as part of the
user skew group using the create_clock_skew_group  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
384

<!-- page 385 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
Improving Latency-Driven Clock-Gate Splitting
The latency-driven clock-gate (CG) splitting now automatically identifies and evaluates
different CG cloning moves. This improves clock insertion delay to meet the maximum
level constraint.
To enable level driven CG splitting, set the cts.icg.latency_driven_cloning 
application option to true.
Figure 89
Latency Driven Clock-Gate Splitting
Improving the Repeater Levels in Clock Tree
The clock level improvement ensures that the tool considers level improvement as a
metric while building the clock trees. This also considers buffering solutions that helps to
improve the repeater levels. With lesser buffer trees chosen the level improvement takes
place locally, which further helps to improve the metric for overall clock tree.
Figure 90
Improving the Repeater Levels in Clock Tree
To enable clock level improvement, set the
cts.buffering.reduce_clock_level_effort  application option to high  before the
build_clock  stage of the clock_opt  command.
Reducing Signal Integrity Effects on Clock Nets
The timing of a design can be improved by reducing signal integrity issues on clock nets.
To do so, the tool can derive nondefault routing rules with larger spacing requirements and
assign them to the clock nets in regions without routing congestion.
Fusion Compiler™ User Guide
W-2024.09-SP3
385

<!-- page 386 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
To enable this feature, use the following application option setting:
fc_shell> set_app_options \
   -name cts.optimize.enable_congestion_aware_ndr_promotion -value true
When the tool derives a new nondefault routing rule for a clock net, the new spacing
requirement is dependent on the spacing requirement of the existing routing rule of that
net. If the existing routing rule is
•
A nondefault routing rule with a spacing requirement of less than or equal to two times
the default spacing, the spacing requirement is doubled
The name of this new nondefault rule is the original name with an _ext_spacing postfix.
•
A nondefault routing rule with a spacing requirement of more than two times the default
spacing, the spacing requirement is increased by one default spacing
The name of this new nondefault rule is the original name with an _ext_spacing postfix.
•
The default routing rule, the spacing requirement is doubled
The name of this new nondefault rule is default_rule_equivalent_ndr_double_spacing.
Specifying Settings for Clock Latency Adjustments
I/O ports are usually constrained using real or virtual clocks. After clock tree synthesis,
the latencies of the clocks constraining the I/O ports need to be updated to ensure
that the boundary constraints are accurate. When you run clock tree synthesis with
the clock_opt  command, the tool automatically updates the latencies of the clocks
constraining the I/O ports. You can control these latency adjustments by using the
set_latency_adjustment_options  command.
The following example specifies that the clock latencies of the VCLK1 and VCLK2 clocks
should be updated based on the latency of the PC_CLK clock, and that the latency of the
VCLK3 clock should not be updated:
fc_shell> set_latency_adjustment_options \
   -reference_clock PC_CLK -clocks_to_update {VCLK1 VCLK2} \
   -exclude_clocks VCLK3
If you perform clock tree synthesis with the synthesize_clock_trees  command,
the tool does not automatically update the clock latencies. To do so, use the
compute_clock_latency  command after clock tree synthesis. This command honors the
settings you specify with the set_latency_adjustment_options  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
386

<!-- page 387 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
Timing Driven Sink Transition Target
The tool supports the setup and hold timing on critical endpoints by achieving a sharper
transition on the critical launch and capture clock pins. The tool populates the ideal timing
information from the and uses it to identify the critical endpoints. A transition target tighter
than the specified max_transition  is applied for the clock pins of timing critical endpoints
and the clock tree is built considering the tightened transition which helps to improve the
timing.
To enable timing driven sink transition target, set the
cts.compile.timing_driven_sink_transition  application option to true  before the
compile_fusion  stage.
Reporting the Clock Tree Settings
To report the settings that are used by clock tree synthesis, use the
report_clock_settings  command. By default, the commands reports the clock tree
configuration, including the design rule constraints, target skew, and target latency; the
clock tree references; the clock cell spacing rules; and the nondefault routing rules for all
clocks in the current block.
To report the settings for specific clocks, use the -clock  option to specify the clocks of
interest. To report specific information, use the -type  option with the appropriate keyword.
•
To report the clock tree design rule constraints, target skew, and target latency, use
-type configurations.
•
To report the clock tree references, use -type references.
•
To report the clock cell spacing rules, use -type spacing_rules.
•
To report the nondefault routing rule used for the clock nets, use -type 
routing_rules.
Pre-CTS Latency Bottleneck Reporting
After executing clock tree synthesis (CTS), the longest critical paths can only be identified
using the report_clock_qor  command or cts.compile.report_latency_bottleneck 
application option. It is challenging to identify the latency critical paths before running CTS.
To identify the longest latency bottleneck paths even before running clock tree synthesis,
run the report_estimated_clock_latency  command along with the following switches.
Fusion Compiler™ User Guide
W-2024.09-SP3
387

<!-- page 388 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
Table 30
Report Estimated Clock Latency Switches and Their Descriptions
Switches
Description
[-clocks clock_name]
Reports the longest path only for the specified
clock.
[-corner corner_name]
Reports longest paths for the specified corner.
By default, it is reported for the primary corner.
[-longest longest]
Specifies the number of longest paths to be
reported per clock.
[-through through_pin_name]
Reports the longest path passing through the
specified pin or driver.
[-unique_gate_levels 
unique_gate_levels]
Specifies the number of driver levels that must
be unique to each reported sink. Usually used
with -longest.
Note:
The report_estimated_clock_latency  is a standalone command and can be
used independently of the synthesize_clock_trees  command.
By default, pre-CTS latency bottleneck analysis reports one longest path per
clock for the primary corner.
The effect of integrated clock gating (ICG) relocation on latency during the
synthesize_clock_trees  command is not considered since this is pre-CTS
reporting.
Reporting Auto Exceptions and Summary Tables
Currently, the auto exceptions are handled in clock tree synthesis during the clock tree
initialization step. The check_clock_trees  command is enhanced to report the auto
exceptions beforehand, which are derived during clock tree synthesis.
Note:
A file with the naming convention
check_clock_trees_clock_auto_exceptions*.tcl  is dumped in the current
working directory. This feature does not make changes to the current database.
To print summary table before and after each step in multithreaded clock tree optimization
(MTCTO), set the cts.optimize.print_qor_summary_table  application option to true.
This enables you to have a clear view of clock QoR.
Fusion Compiler™ User Guide
W-2024.09-SP3
388

<!-- page 389 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
fc_shell> set_app_options -name cts.optimize.print_qor_summary_table
 -value true
Note:
The QoR summary tables are printed for each clock, corner, and mode.
To report all the H-tree drivers, use the is_mscts_global_driver_object  attribute.
fc_shell> get_clock_tree_pins -clock$clock -filter
 is_mscts_global_driver_object
Note:
This feature works for multitap driver setup as well.
To report all the concurrent clock and data (CCD) boundary pins in the design, use the
is_on_boundary_register  attribute.
fc_shell> get_clock_tree_pins –filter is_on_boundary_register
Dynamic Clock Power Improvement for Structural Multisource
Clock Tree Synthesis
Switching activity interchange format (SAIF) awareness enhances the structural
multisource clock tree synthesis (SMSCTS) flow to improve clock dynamic power. This
approach reduces the wire length of high toggle rate nets by relocating cells and clusters
of cells having high input toggle rate towards their driver. This improves the overall clock
dynamic power. It provides an accept or reject mechanism after each power aware
relocation so that the Fusion Compiler  tool only accepts moves where dynamic power is
improved.
To enable SAIF awareness in both standalone and integrated SMSCTS flows, set the
cts.multisource.enable_activity_aware_relocation  application option to true.
fc_shell> set_app_options -name
 cts.multisource.enable_activity_aware_relocation -value true
Enabling Target Latency for Skew Groups and ICDB Improvement
By default, the Fusion Compiler  tool aims to achieve the best possible latency for all clocks
during clock tree synthesis (CTS). You can apply a target latency constraint to achieve
a latency greater than the one the tool has already achieved. So, during the target delay
insertion step, the tool aims to achieve the user-defined latency target.
You can set the target latency on skew groups during the target latency insertion step in
the build_clock  stage of the clock_opt  stage. To specify target latency for a specific
Fusion Compiler™ User Guide
W-2024.09-SP3
389

<!-- page 390 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
skew group, you can use the -target_latency  option along with the -skew_groups 
option with the set_clock_tree_options  command as follows:
fc_shell> set_clock_tree_options –skew_groups $SG –target_latency $value
Currently, the Fusion Compiler  tool does not add repeaters to nets that have a derived
size_only  constraint and searches for an alternative valid driver. Recent enhancements
to the target latency insertion and inter clock delay balancing (ICDB) steps improve the
implementation of intended delays. These enhancements include:
•
Improved handling of nets with the derived size_only  constraints.
•
An enhanced driver search algorithm to search for valid drivers.
To enable the handling of nets with the derived size_only  constraint, set the
cts.optimize.delay_insertion_enhancements  application option to true  as follows:
fc_shell> set_app_options –name cts.optimize.delay_insertion_enhancements
 –value true [Default : false]
Note:
When this application option is enabled, the tool adds repeaters to the net
regardless of the derived size_only  constraint on the nets.
Additionally, since the target latency insertion and ICDB steps use the same engine, the
tool uses multithreading to speed up runtime when adding buffer chains. During ICDB, the
tool balances two clock domains against each other.
Debugging and Usability Improvement Using the
check_clock_trees Command and CTS Log File
The check_clock_trees  command and the clock tree synthesis (CTS) log file provide the
following usability and debugging improvements:
•
Printing warnings indicating restrictions on logical hierarchical pins: The
check_clock_trees  command does not provide information about restrictions
on logical hierarchical pins, and you need to manually check the log file for the
corresponding gate-levels to identify these restrictions. With this enhancement, the
check_clock_trees  command prints the exact reasons for restrictions on logical
hierarchical pins, along with a CTS-076 warning message. This eliminates the need for
manual log inspection.
•
Printing progress heartbeat messages during all the multithreaded clock tree
optimization (MTCTO) steps in the CTS log file: The Fusion Compiler  tool prints
progress heartbeat messages during all MTCTO steps in the CTS log file. This helps to
Fusion Compiler™ User Guide
W-2024.09-SP3
390

<!-- page 391 -->

Chapter 6: Clock Tree Synthesis
Specifying the Clock Tree Synthesis Settings
Feedback
track the progress of a run, in cases of high runtime issues. The heartbeat messages
include:
◦
Initial design rule check (DRC) fixing
◦
Path-based global latency and skew optimization
◦
Area recovery
◦
Final DRC fixing
Note:
Heartbeat messages are printed every 20 minutes or after processing more
than 1000 batches, whichever occurs first.
•
Automatic handling of output ports during CTS: In some designs, feedthrough
clock nets exist from one input to one output without any sinks. The tool reports a
CTS-905 warning message for clocks with no sinks. These feedthrough clock nets
are considered part of the design rule check (DRC) fixing beyond exceptions and are
not optimized for skew and latency. To address this, the tool automatically identifies
output ports driven by a clock as clock sinks. This eliminates the need to manually
find these ports and set them as balance points using the set_clock_balance_point 
-consider_for_balancing  command.
Auto exception derivation during CTS automatically identifies the output ports and sets
a balance point constraint to true. To automatically identify the output ports, set the
cts.common.auto_exception_output_ports_balance_point  application option to true 
as follows:
fc_shell> set_app_options -list
 {cts.common.auto_exception_output_ports_balance_point true}
Note:
This information is captured in the auto exception derivation file, the
check_clock_trees_clock_auto_exceptions*.tcl  file which gets created
in the current working directory. This does not make any changes to the current
database.
Clock Routing Improvement Using Intelligent Minimum Layer
Handling of Clock Nets
The existing clock routing behavior provides only extreme cases of control with different
min_layer_mode  values:
•
soft: The net uses too many lower layers, impacting delays.
•
allow_pin_connection: The net tries hard to stay on the higher layers, causing
wirelength to increase.
Fusion Compiler™ User Guide
W-2024.09-SP3
391

<!-- page 392 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
Currently, when higher layers are used for routing a net, the tool does not differentiate if
the parts or segments are close to the driver or close to the sinks.
With the intelligent minimum layer handling enhancement, the tool routes the portions of
the net close to the driver on higher layers while routing the portions of the net close to
the sinks on the lower layers. Since resistance on the driver side has a greater impact
on net delay, this helps to maintain delay while improving wirelength closer to the sinks,
especially for high fanout nets.
You can achieve better clock routing quality with improved clock wirelength,
convergence, and neutral or improved latency using intelligent minimum layer
handling of clock nets. To enable the intelligent minimum layer handling, set the
route.global.enable_clock_clustering  application option to true  as follows:
fc_shell> set_app_options –name route.global.enable_clock_clustering
 –value true
Implementing Clock Trees and Performing Post-CTS Optimization
Before you perform clock tree synthesis, you should save the block. This allows you to
refine the clock tree synthesis goals and rerun clock tree synthesis with the same starting
point, if necessary.
The following topics describe the different methods available for implementing clock trees:
•
Performing Standalone Clock Trees Synthesis
•
Synthesizing, Optimizing, and Routing Clock Trees With the clock_opt Command
•
Controlling Concurrent Clock and Data Optimization
•
Splitting Clock Cells
•
Balancing Skew Between Different Clock Trees
•
Performing Global-Route-Based Optimization Using Machine Learning Data
•
Routing Clock Trees
•
Inserting Via Ladders During Clock Tree Synthesis, Optimization, and Clock Routing
•
Marking Clocks as Propagated After Clock Tree Synthesis
•
Performing Postroute Clock Tree Optimization
•
Performing Voltage Optimization
•
Marking Clock Trees as Synthesized
•
Removing Clock Trees
Fusion Compiler™ User Guide
W-2024.09-SP3
392

<!-- page 393 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
Performing Standalone Clock Trees Synthesis
To perform standalone clock tree synthesis, use the synthesize_clock_trees  command,
as shown in the following example:
fc_shell> synthesize_clock_trees
When you use this command, the tool performs the following tasks:
1. Clock tree synthesis
Before clock tree synthesis, the tool performs virtual routing of the clock nets and uses
RC estimation to determine the clock net timing.
2. Clock tree optimization
Before clock tree optimization, the tool performs global routing on the clock nets and
uses RC extraction to determine the clock net timing. During clock tree optimization,
the tool performs incremental global routing on clock nets modified during optimization.
Note:
This command does not detail route the clock trees.
By default, this command works on all clocks in all active scenarios that are enabled for
setup or hold analysis. You can specify the clocks to be built by using the -clock  option.
For example, to build only the CLK clock tree, use the following command:
fc_shell> synthesize_clock_trees -clocks [get_clocks CLK]
After clock tree synthesis, the tool sets the clocks in all modes of all active scenarios as
propagated.
Fusion Compiler™ User Guide
W-2024.09-SP3
393

<!-- page 394 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
Synthesizing, Optimizing, and Routing Clock Trees With the
clock_opt Command
To synthesize the clock trees, route the clock nets, and further optimize the design by
using a single command, use the clock_opt  command.
The clock_opt  command consist of the following stages:
1. The build_clock  stage, during which the tool synthesizes and optimizes the clock
trees for all clocks in all modes of all active scenarios. After clock tree synthesis, the
tool sets the synthesized clocks as propagated.
2. The route_clock  stage, during which the tool detail routes the synthesized clock nets.
3. The final_opto  stage, during which the tool performs further optimization, timing-
driven placement, and legalization. It then global routes the block and performs
extensive global-route-based optimization, which includes incremental legalization and
route patching.
You can limit the clock_opt  command to one or more contiguous stages by using the
-from  option to specify the stage from which you want to begin and the -to  option to
specify the stage after which you want to end. If you do not specify the -from  option, the
tool begins from the build_clock  stage. Similarly, if you do not specify the -to  option, the
tool continues until the final_opto  stage is completed.
For example, to synthesize and optimize the clock trees and detail route the clock nets
only, limit the execution to the build_clock  and route_clock  stages by use the following
command:
fc_shell> clock_opt -to route_clock
Because the tool performs global routing during the final_opto  stage, you should specify
all router related settings, such as routing rules, route guides, application option settings
required for the technology node, and so on, before you run the clock_opt  command.
You should run the final_opto  only one time for each block. After this stage is
completed, all the signal routes in the block are global routed. Therefore, when
subsequently run any routing command, such as the route_auto,route_global, or
route_group  command, the tool skips global routing. To avoid errors during subsequent
track assignment and detail routing, do not change any global route shapes after you run
the clock_opt  command.
Considering Voltage Drop Information During Clock Tree
Synthesis
By default, the clock_opt  command does not consider voltage drop information when
inserting clock buffers. Therefore, the tool might place clock buffers in locations with
high PG resistance, which increases the voltage drop. To prevent this, you can use the
Fusion Compiler™ User Guide
W-2024.09-SP3
394

<!-- page 395 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
RedHawk Fusion feature to analyze the PG network and use this information with the
clock_opt  command, as shown in the following flow:
1. Use the RedHawk Fusion feature to analyze the PG network by using the
analyze_rail -min_path_resistance  command.
2. Load the RedHawk Fusion results by using the open_rail_result  command.
3. Enable voltage-drop-aware clock tree synthesis by setting the
clock_opt.flow.enable_voltage_drop_aware  application option to true.
4. Run the clock_opt  command.
Using Nondefault Routing Rules for Critical Nets During
Optimization
To improve timing QoR, the tool can use nondefault routing rules on timing critical nets
during preroute optimization. In addition, the tool can guide the router to honor these
nondefault rule assignments as soft constraints.
To enable this capability for the clock_opt  command, set the
clock_opt.flow.optimize_ndr  application option to true.
fc_shell> set_app_options -name clock_opt.flow.optimize_ndr \
    -value true
Performing Concurrent Clock and Data Optimization During the
clock_opt Command
Applying useful skew techniques during datapath optimization to improve the timing QoR
by taking advantage of the positive slack and adjusting the clock arrival times of registers
is referred to as concurrent clock and data (CCD) optimization.
By default, the tool performs concurrent clock and data optimization during the clock_opt 
command.
To disable concurrent clock and data optimization for the clock_opt  command, set the
clock_opt.flow.enable_ccd  application option to false.
You can change the default behavior of concurrent clock and data optimization during the
clock_opt  command by performing any of the following optional steps:
1. (Optional) Limit the latency adjustment values for concurrent clock and data
optimization as described in Limiting the Latency Adjustment Values.
2. (Optional) Control the latency adjustment of boundary registers for concurrent clock
and data optimization as described in Excluding Boundary Paths.
3. (Optional) Ignore specific path groups during concurrent clock and data optimization as
described in Excluding Specific Path Groups.
Fusion Compiler™ User Guide
W-2024.09-SP3
395

<!-- page 396 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
4. (Optional) Ignore specific scenarios during concurrent clock and data optimization as
described in Excluding Specific Scenarios.
5. (Optional) Ignore specific sinks during concurrent clock and data optimization as
described in Excluding Specific Sinks.
6. (Optional) Control the effort of timing optimization performed during concurrent clock
and data optimization as described in Controlling Timing Optimization Effort.
7. (Optional) Control the effort of hold timing optimization performed during concurrent
clock and data optimization as described in Controlling Hold Time Optimization Effort.
8. (Optional) Control the adjustment of I/O clock latencies performed during concurrent
clock and data optimization as described in Controlling the Adjustment of I/O Clock
Latencies.
9. (Optional) Analyze the effects of concurrent clock and data optimization as described in
Reporting Concurrent Clock and Data Timing.
Controlling Multibit Optimization Performed During the clock_opt
Command
The following topics describe how you can control the multibit optimization performed
during the clock_opt  command:
•
Enabling the Rewiring of Mixed-Drive-Strength Multibit Cells
•
Enabling Post-Clock-Tree-Synthesis Multibit Debanking
Enabling the Rewiring of Mixed-Drive-Strength Multibit Cells
Some logic libraries have mixed-drive-strength multibit cells where some bits have a
higher drive strength than others. For designs that use such cells, if a violating path goes
through a lower-drive-strength bit, the tool can rewire the mixed-drive-strength multibit cell
such that the violating path goes through a higher-drive-strength bit. To enable this feature
for the clock_opt  command, set the clock_opt.flow.enable_multibit_rewiring 
application option to true.
Enabling Post-Clock-Tree-Synthesis Multibit Debanking
To improve the timing QoR, the clock_opt  command can debank multibit registers during
the final_opt  stage, if doing so does not introduce hold timing violations. To enable this
feature, set the clock_opt.flow.enable_multibit_debanking  application option to
true  before you run the final_opt  stage of the clock_opt  command.
Performing Power or Area Recovery on the Clock Network
If you enable concurrent clock and data optimization for the clock_opt  command, the tool
performs clock power recovery on clock cells and registers during the final_opt  stage.
Fusion Compiler™ User Guide
W-2024.09-SP3
396

<!-- page 397 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
If you do not enable concurrent clock and data optimization, you can enable clock power
recovery by using the following application option setting:
fc_shell> set_app_options \
   -name clock_opt.flow.enable_clock_power_recovery \
   -value power
Before you perform power recovery using this technique, you must
1. Enable scenarios for dynamic, leakage, or total power optimization by using the
-dynamic_power  and -leakage_power  options of the set_scenario_status 
command
2. (Optional) Provide a switching activity by using the read_saif  command
If you do not provide switching activity, the tool uses default switching activity for
dynamic power recovery.
Instead of power recovery, you can enable area recovery on the clock cells and registers
during the final_opt  stage clock_opt  command by using the following application
option setting:
fc_shell> set_app_options \
   -name clock_opt.flow.enable_clock_power_recovery \
   -value area
Performing IR-Drop-Aware Placement During the clock_opt
Command
During placement, the tool can use the voltage (IR) drop values of cells to identify areas of
high power density and spread the cells with high voltage drop values, which reduces the
power density of such areas.
To perform IR-drop-aware placement during the clock_opt  command, use the following
steps:
1. Run the clock_opt  command through the route-clock stage by using the clock_opt 
-to route_clock  command.
2. Set up for RedHawk Fusion and perform static or dynamic voltage drop analysis
by using the analyze_rail -voltage_drop  command as shown in the following
example:
fc_shell> source redhawk_setup.tcl
fc_shell> analyze_rail -voltage_drop static -nets {VDD VSS}
For more information, see Performing Voltage Drop Analysis.
3. Enable IR-drop-aware placement by setting the place.coarse.ir_drop_aware 
application option to true.
Fusion Compiler™ User Guide
W-2024.09-SP3
397

<!-- page 398 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
4. (Optional) Specify additional settings for IR-drop-aware placement, as described in
Controlling IR-Drop-Aware Placement.
5. Run the final optimization stage of the clock_opt  command by using the clock_opt 
-from final_opto  command.
Clock Power Recovery
In multithreaded clock tree optimization (MTCTO), metrics such as design rule check
(DRC), latency, global skew, and area are used to improve quality of results (QoR) of the
clock tree, but power is never used as a metric for QoR improvements.
In the Fusion Compiler  tool, QoR improvements are achieved using area recovery,
followed by an additional clock tree synthesis step called Power Optimization. Power
optimization happens after area recovery and before the final DRC fixing step to have
improved clock power. It uses buffer removal and sizing to reduce power without
degrading latency and global skew.
To control the power optimization, set the
cts.optimize.enable_cto_power_optimization  application option to true .
fc_shell> set_app_options -list
 {cts.optimize.enable_cto_power_optimization true}
Note:
If the power optimization option is off by default, return to the current behavior
for area recovery.
Controlling Concurrent Clock and Data Optimization
Applying useful skew techniques during datapath optimization to improve the timing QoR
by taking advantage of the positive slack and adjusting the clock arrival times of registers
is referred to as concurrent clock and data (CCD) optimization.
Concurrent clock and data optimization is enabled by default for the compile_fusion 
and clock_opt  commands. To enabled it for the route_opt  command, set the
route_opt.flow.enable_ccd  application option to true.
You can change the default behavior of concurrent clock and data optimization by
•
Limiting the Latency Adjustment Values
•
Excluding Boundary Paths
•
Excluding Specific Path Groups
•
Excluding Specific Scenarios
•
Excluding Specific Sinks
Fusion Compiler™ User Guide
W-2024.09-SP3
398

<!-- page 399 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
•
Controlling Timing Optimization Effort
•
Controlling Hold Time Optimization Effort
•
Controlling the Adjustment of I/O Clock Latencies
•
Performing Dynamic-Voltage-Drop-Driven Concurrent Clock and Data Optimization
During the route_opt Command
•
Specifying Optimization Targets at the Preroute Stage
•
Specifying Optimization Targets at the Postroute Stage
•
Enabling Buffer Removal at the Postroute Stage
•
Reporting Concurrent Clock and Data Timing
•
Scaling CCD Offsets to New Scenarios for Reporting Timing
•
Skewing Latch and Discrete Clock Gates
•
Optimizing Power Using Data Path Aware CUS
•
Optimizing Timing Using Data Path Aware Clock Useful Skew
•
Incremental Clock-Data Optimization
Limiting the Latency Adjustment Values
You can limit the latency adjustment values for concurrent clock and data optimization
performed during the place_opt, clock_opt, and route_opt  commands as follows:
•
Limit the amount that the clock latencies are advanced by using the ccd.max_prepone 
application option.
•
Limit the amount that the clock latencies are delayed by using the ccd.max_postpone 
application option.
There is no default for these application options. Specify these values in the library timing
units. The following example sets a limit of 0.2 for advancing and 0.1 for delaying clock
latencies:
fc_shell> set_app_options -list {ccd.max_prepone 0.2}
fc_shell> set_app_options -list {ccd.max_postpone 0.1}
Excluding Boundary Paths
By default, the tool performs concurrent clock and data optimization on all paths in a block.
However, you might want to exclude paths that are connected to boundary registers,
which are registers in the transitive fanout of input ports and transitive fanin of output
ports. To exclude boundary paths from concurrent clock and data optimization, set the
ccd.optimize_boundary_timing  application option to false.
Fusion Compiler™ User Guide
W-2024.09-SP3
399

<!-- page 400 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
When you do so, you can selectively ignore the boundary paths
of some ports during boundary path exclusion by using the
ccd.ignore_ports_for_boundary_identification  application option. The following
example disables concurrent clock and data optimization for all boundary paths except for
those connected to the ports named IN_A and OUT_A:
fc_shell> set_app_options -name ccd.optimize_boundary_timing \
   -value false
fc_shell> set_app_options \
   -name ccd.ignore_ports_for_boundary_identification \
   -value {IN_A OUT_A}
Even when you disable concurrent clock and data optimization on boundary registers,
the tool can still optimize the clock tree fanin cone of these boundary registers, when
doing so improves the timing QoR of other internal registers that share the same clock
paths. To prevent the clock tree fanin of boundary registers from changing, set the
ccd.optimize_boundary_timing_upstream  application option to false. However, doing
so heavily restricts the scope of concurrent clock and data optimization.
These application option settings affect concurrent clock and data optimization performed
during the place_opt, clock_opt, and route_opt  commands.
Excluding Specific Path Groups
To exclude a specific path group from concurrent clock and data optimization, use the
ccd.skip_path_groups  application option and specify the name of the path group you
want ignored.
You can ignore a path group for all scenarios or a specific scenario. For example, to ignore
the path group named CLK1 for all scenarios and CLK2 for the scenario named scnA, use
the following command:
fc_shell> set_app_options -name ccd.skip_path_groups \
   -value {CLK1 {CLK2 scnA}}
This setting affects concurrent clock and data optimization performed during the
place_opt, clock_opt, and route_opt  commands.
Excluding Specific Scenarios
To exclude a specific scenarios from concurrent clock and data optimization, use the
ccd.ignore_scenarios  application option and specify the name of the scenarios you
want to ignore.
For example, to ignore the scenario named scnB, use the following command:
fc_shell> set_app_options -name ccd.ignore_scenarios \
   -value {scnB}}
Fusion Compiler™ User Guide
W-2024.09-SP3
400

<!-- page 401 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
This setting affects concurrent clock and data optimization performed during the
place_opt, clock_opt, and route_opt  commands.
Excluding Specific Sinks
To exclude a specific sink from concurrent clock and data optimization,
1. Apply a cts_fixed_balance_pin  attribute on the sink pin by using the
set_attribute  command as shown in the following example:
fc_shell> set_attribute -objects reg21/CK \
   -name cts_fixed_balance_pin -value true
2. Set the ccd.respect_cts_fixed_balance_pins  application option to true.
These setting prevents the tool from adjusting the latencies of the sinks that have a
cts_fixed_balance_pin  attribute set to true. However, changes in the clock tree
due to concurrent clock and data optimization performed on other sinks can change
the latencies of the sinks that have a cts_fixed_balance_pin  attribute set to true.
To prevent the tool from making any changes to the clock paths between the sinks
that have a cts_fixed_balance_pin  attribute set to true  and the clock root, set the
ccd.respect_cts_fixed_balance_pins  application option to upstream  instead of
true.
This application option setting affects concurrent clock and data optimization performed
during the place_opt, clock_opt, and route_opt  commands.
Controlling Timing Optimization Effort
By default, the tool focuses on improving the timing and power QoR during concurrent
clock and data optimization. You can change the effort level for timing optimization by
setting the ccd.timing_effort  application option to low  or high. The default is medium.
This setting affects concurrent clock and data optimization performed during the
final_opt  stage of the clock_opt  command and the route_opt  command.
Controlling Hold Time Optimization Effort
By default, the tool focuses on fixing setup violations during concurrent clock and data
optimization. However, if your design has hold violations that are difficult to fix, you can
increase the effort for hold fixing by setting the ccd.hold_control_effort  application
option to medium, high, or ultra. The default is low.
Increasing the priority of hold violations reduces the number of setup violations that are
fixed. Therefore, the hold priority should be increased only if the hold timing is critical. This
setting affects concurrent clock and data optimization performed during the final_opt 
stage of the clock_opt  command and the route_opt  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
401

<!-- page 402 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
Controlling the Adjustment of I/O Clock Latencies
By default, the tool adjusts the latencies of the I/O clocks, which are the clocks that
constrain the boundary ports, when it performs concurrent clock and data optimization
during the clock_opt  command. The tool also uses concurrent clock and data
optimization techniques to adjust the I/O clock latencies when you subsequently run the
compute_clock_latency  command.
The tool does not update the I/O clock latencies
•
For the entire block when you disable this feature by setting the
ccd.adjust_io_clock_latency  to false  or when you disable concurrent clock and
data optimization for boundary paths by setting the ccd.optimize_boundary_timing 
application option to false
•
For specific I/O paths when you exclude the corresponding path groups from
concurrent clock and data optimization by using the ccd.skip_path_groups 
application option
•
For specific I/O clocks when you disable latency adjustment those I/O clocks by using
the set_latency_adjustment_options -exclude_clocks  command
Performing Dynamic-Voltage-Drop-Driven Concurrent Clock and
Data Optimization During the route_opt Command
The concurrent clock and data optimization performed during the route_opt  command
can reduce the peak dynamic voltage drop without affecting the timing QoR. To enable this
feature, set the route_opt.flow.enable_voltage_drop_opt_ccd  application option to
true.
When you enable this feature, during the route_opt  command, the tool uses the
RedHawk Fusion feature to identify dynamic-voltage-drop hotspots and cells rows where
the cells from the hotspots can be relocated. Then, during optimization, the tool relocates
or downsizes the cells in the hotspots to reduce the peak dynamic voltage drop without
hurting the timing QoR.
You can specify one of the following thresholds for selecting cells for optimization:
•
A threshold for the cell voltage drop, as a percentage of the supply voltage, by using
the ccd.voltage_drop_voltage_threshold  application option.
Any cell with a voltage drop that exceeds this threshold is selected for optimization.
•
A threshold for the number of cells, as a percentage of the total number of cells, by
using the ccd.voltage_drop_population_threshold  application option.
Cells are selected starting with the worst violator.
Fusion Compiler™ User Guide
W-2024.09-SP3
402

<!-- page 403 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
During postroute optimization, the tool can perform RedHawk dynamic voltage drop
analysis to identify cells involved in voltage drop violations, and then use optimization
techniques on those cells to improve the dynamic voltage drop.
You can further improve the dynamic voltage drop by enabling IR-driven
sizing, which uses the RedHawk dynamic voltage drop analysis results to
identify cells involved in voltage drop violations, and then tries to replace those
cells with cells having smaller leakage current. To enable this feature, set the
route_opt.flow.enable_irdrivenopt  application option to true, in addition to setting
the route_opt.flow.enable_voltage_drop_opt_ccd  application option to true.
Specifying Optimization Targets at the Preroute Stage
When performing concurrent clock and data optimization using the place_opt  or
clock_opt  command, you can give a higher priority to the WNS optimization of
•
Certain path groups by specifying them by using the ccd.targeted_ccd_path_groups 
application option, as shown in the following example:
fc_shell> set_app_options -name ccd.targeted_ccd_path_groups \
   -value {PG1 PG2}
If a path group you specify with this application option is also specified as a path group
to skip with the ccd.skip_path_groups  application option, the path group is skipped
during concurrent clock and data optimization.
•
Certain endpoints by specifying a file containing the endpoints by using the
ccd.targeted_ccd_end_points_file  application option, as shown in the following
example:
fc_shell> set_app_options -name ccd.targeted_ccd_end_points_file \
   -value endpoint_targets.tcl
If you specify both path groups and endpoints, the tool optimizes only the specified
endpoints that are in the specified paths groups.
•
The worst 300 timing paths by setting the ccd.enable_top_wns_optimization 
application option to true
Fusion Compiler™ User Guide
W-2024.09-SP3
403

<!-- page 404 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
Specifying Optimization Targets at the Postroute Stage
At the final stages of your design flow, you can use the route_opt  command to perform
concurrent clock and data optimization on specific critical path groups or endpoints by
using the following steps:
1. Enable targeted concurrent clock and data optimization for the route_opt  command
by setting the route_opt.flow.enable_targeted_ccd_wns_optimization 
application option to true.
2. Specify the optimization target by using one or both of the following settings:
◦
Specify the path groups to optimize by using the ccd.targeted_ccd_path_groups 
application option
Note:
If a path group you specify with this application option is also specified
as a path group to skip by using the ccd.skip_path_groups  application
option, the path group is skipped during targeted concurrent clock and
data optimization.
◦
Specify the endpoints to optimize by using the
ccd.targeted_ccd_end_points_file  application option
You must specify at least one of these settings. If you specify both, the tool optimizes
the specified endpoints of the specified paths groups.
3. (Optional) Specify the type of optimization to perform by using the
ccd.targeted_ccd_select_optimization_moves  application option.
The valid values are
◦
auto, the default, which enables all optimization types, including buffering
◦
size_only, which enables sizing only
◦
equal_or_smaller_sizing, which enables sizing only to cells that are the same
size or smaller
◦
footprint_sizing, which enables sizing only to cells with the same footprint
4. (Optional) Specify an optimization effort by using the
ccd.targeted_ccd_wns_optimization_effort  application option.
The valid values are high  (default), medium, and low. The higher the effort, the more
timing QoR improvement you will see in the targeted paths, but at the expense of the
timing QoR of other paths.
Fusion Compiler™ User Guide
W-2024.09-SP3
404

<!-- page 405 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
5. (Optional) Specify a threshold beyond which the slack for the
path groups that are not targeted can be degraded by using the
ccd.targeted_ccd_threshold_for_nontargeted_path_groups  application option.
By default, if the path groups that are not targeted have positive slack, the tool can
degrade this slack until it reaches zero.
For the route_opt  command, you can enable both regular concurrent clock
and data optimization by using the route_opt.flow.enable_ccd  application
option and targeted concurrent clock and data optimization by using the
route_opt.flow.enable_targeted_ccd_wns_optimization  application option. If
you enable both, the tool performs regular concurrent clock and data optimization first,
followed by targeted concurrent clock and data optimization.
The following script performs targeted concurrent clock and data optimization on a block
that has already undergone routing and postroute optimization:
open_lib design1
open_block blk.post_route
 
#Disable regular CCD optimization, which was previously performed
set_app_options \
  -name route_opt.flow.enable_ccd -value false
 
#Enable targeted CCD optimization
set_app_options \
  -name route_opt.flow.enable_targeted_ccd_wns_optimization \
  -value true
 
#Specify the path group and endpoints to target
set_app_options -name ccd.targeted_ccd_path_groups -value clkA
set_app_options -name ccd.targeted_ccd_end_points_file \
   -value clkA_ep.txt
 
#Specify the optimization type and effort
set_app_options \
   -name ccd.targeted_ccd_select_optimization_moves -value size_only
set_app_options -name ccd.targeted_ccd_wns_optimization_effort \
   -value medium
 
# Perform the targeted CCD optimization
route_opt
Enabling Buffer Removal at the Postroute Stage
To improve QoR by removing buffers or pairs of inverters when concurrent
clock and data optimization is performed during route_opt  command, set the
Fusion Compiler™ User Guide
W-2024.09-SP3
405

<!-- page 406 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
ccd.post_route_buffer_removal  application option to true, as shown in the following
example:
fc_shell> set_app_options -name route_opt.flow.enable_ccd \
   -value true
fc_shell> set_app_options -name ccd.post_route_buffer_removal \
   -value true
fc_shell> route_opt
Reporting Concurrent Clock and Data Timing
You analyze the timing effects of concurrent clock and data optimization by using the
report_ccd_timing  command. By default, it reports the setup and hold slack of the worst
capture (D-slack) and launch (Q-slack) paths of the five most critical endpoint registers in
the block, as shown in the following example report:
fc_shell> report_ccd_timing
...
...
----------------------------------------------------------------
   Setup                     Hold
----------------------------------------------------------------
 D-slack    Q-slack       D-slack    Q-slack     Pin
----------------------------------------------------------------
-0.567710  -0.173974      0.524202   0.167434    sink2/CP
-0.175268   0.125309      0.168582   0.077625    sink3e/CP
-0.173974   0.126836      0.167434   0.076277    sink3a/CP
-0.033271  -0.175268      0.068856   0.168582    sink3d/CP
 0.017364  -0.033271     -0.022138   0.068856    sink3c/CP
To control the type of report generated, use the -type  option as follows:
•
To report information for the paths in the fanin or fanout of the most critical endpoints,
use the -type fanin  or -type fanout  option.
•
To report information for the previous, current, and next path stages of the most critical
endpoints, use the -type stage  option.
•
To report information for all the previous, current, and next path stages of the most
critical endpoints, use the -type chain  option. Figure 91  shows the previous, current,
and next stages for an endpoint register.
Fusion Compiler™ User Guide
W-2024.09-SP3
406

<!-- page 407 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
Figure 91
Previous, Current, and Next Path Stages
By default, the command reports setup slacks at D and Q pins of registers. To report the
hold slacks at these pins, use the -hold  option.
By default, the command analyzes timing paths across all active scenarios and reports
the worst D and Q slacks across scenarios. To analyze and report the slack for specific
scenarios use the -scenarios  option.
To report the information for specific path endpoints, specify the corresponding clock pins
by using the -pins  option.
You can analyze the effects latency adjustments performed during concurrent clock and
data optimization by increasing or decreasing the clock arrival of a specific endpoint
using the -prepone  or -postpone  option with the -pins  option as shown in the following
example:
fc_shell> report_ccd_timing -pins Reg11/clk -postpone 0.02
You can also see the effects of changing specific cell and net delay values by using the
-annotate_cell_delay  and -annotate_net_delay  options, as shown in the following
example:
fc_shell> report_ccd_timing -annotate_cell_delay {{U1/a U1/y 0.2}} \
   -pin I2/d -type stage
The delay values you specify with these options are used only for analyzing and reporting
the concurrent clock and data timing. They are not saved and used during subsequent
concurrent clock and data optimization.
Debugging Concurrent Clock and Data QoR
Debugging concurrent clock and data (CCD) QoR for timing improvement is always
challenging. Individual timing paths are analyzed to check if CCD has used its full
potential. Debugging CCD QoR for timing improvement becomes difficult because this is a
manual process that makes it error-prone.
The report_ccd_timing  command only reports the launch flip-flop on the most critical
path. Reporting the most critical path does not ensure if the endpoint violation can be
fixed. This helps to prepone the debuggability.
Fusion Compiler™ User Guide
W-2024.09-SP3
407

<!-- page 408 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
•
Reporting the subcritical path: To report the subcritical path with a smaller
D-slack margin in the previous stage, which impacts preponing, use the
-consider_subcritical_registers  option with the report_ccd_timing  command.
fc_shell> report_ccd_timing –consider_subcritical_registers
•
Reporting clock arrival and skew information: To report the clock arrival and skew
information, use the -clock_timing  option with the report_ccd_timing  command.
fc_shell> report_ccd_timing –consider_subcritical_registers
 -clock_timing
Note:
The -clock_timing  option simplifies the process of correlating clock timings
with slacks.
Scaling CCD Offsets to New Scenarios for Reporting Timing
To copy concurrent clock and data (CCD) offsets to the new scenarios for consistent
timing or QoR reports, use the copy_useful_skew  command. During CCD, when a pin's
CTS balance point offsets are derived in only a subset of the active scenarios, use this
command to copy the offsets to the in-active scenarios and active scenarios that do not
have the CCD offsets.
The copy_useful_skew  command also ensures that the corresponding constraints of
the set_clock_latency  command are set on all the pins and scenarios, where a new
offset value is computed. The average value of the offset is computed across all scenarios,
where a balance point offset is defined. The average value is then scaled back in each
active scenario using the scaling factor of the scenario corner.
Skewing Latch and Discrete Clock Gates
To skew latches and discrete clock gates together, set the
ccd.skew_opt_merge_dcg_cells_by_driver  application option to true  before
compile_fusion  or place_opt final_opto. By default, the application option is set to
false. Setting the ccd.skew_opt_merge_dcg_cells_by_driver  application option to
true  enhances the concurrent clock and data optimization to skew latches and gating
element by the same offset. This ensures the latch and gate are at the same level and
improves hold timing of discrete clock gates.
fc_shell> set_attribute
   -name ccd.skew_opt_merge_dcg_cells_by_driver -value true
Optimizing Power Using Data Path Aware CUS
The Fusion Compiler  tool uses CUS for power optimization to increase positive slack
at startpoints and endpoints. These startpoints and endpoints are driven by logic cones
having power potential.
Fusion Compiler™ User Guide
W-2024.09-SP3
408

<!-- page 409 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
Compute useful skew (CUS) changes the launch and capture clock arrival times to move
slack from pipeline stages having zero power potential to the stages that have some
power potential. As a result, the stages with power potential are now also available with
some timing potential and can be viewed and optimized by further data optimization.
To control the CUS behavior, set the compile.flow.enable_dpa_ccd_power  application
option to true .
For example
fc_shell> set_app_options –list {compile.flow.enable_dpa_ccd_power true}
Optimizing Timing Using Data Path Aware Clock Useful Skew
The current pre-CTS concurrent clock and data optimization (CCD) follows sequential calls
of CCD and data optimization for achieving better timing quality of results (QoR). It derives
offset by considering the scope of prepone or postpone available and implementation.
However, the offsets derived by CCD in the compile_fusion  stage are not data path
aware (DPA).
When the timing is optimized on a timing path and zero slack is achieved, the path cannot
be disturbed further for slack borrowing for its fanin or fanout paths, even if the other paths
are critical for timing. This leaves the extra timing potential for zero slack path, which limits
the design frequency.
Delay potential of an endpoint is computed dynamically based on sizing potential of the
cells.
After computing the delay potential value of the endpoint, a negative path margin
proportionate to the delay potential is applied.
•
No path margins are applied for endpoints with delay potential less than 0.4.
•
For the rest of the endpoints, the applied path margin is multiplication of the delay
potential of that endpoint by the max_path_margin  (maximum of design worse
negative slack (WNS) and -50  ps) value.
Note:
The path margin is applied at the final call of CUS and removed while exiting
the CUS call. The path margin is not applied to all the endpoints but applied
only to the endpoints having paths with available delay potential.
To enable the data path aware (DPA) clock useful skew (CUS) along with
dynamic delay potential computation in the compile_fusion  stage, set the
compile.flow.enable_dpa_ccd_timing_with_delay_potential  application option
to true.
For example
Fusion Compiler™ User Guide
W-2024.09-SP3
409

<!-- page 410 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
fc_shell> set_app_options –list
 {compile.flow.enable_dpa_ccd_timing_with_delay_potential true}
DPA CUS for timing feature improves the design frequency by over optimizing the
paths having positive slack. It provides extra borrowable slack for paths with limiting
frequency.
Note:
This feature impacts final calls of CUS in the compile_fusion final_opto 
stage.
Incremental Clock-Data Optimization
Pre-CTS concurrent clock and data optimization (CCD) contributes to approximately
10% of overall compile_fusion  stage runtime. This runtime primarily comes from the
medium and high-effort calls of compute useful skew (CUS) in the compile_fusion 
initial_opto  and the compile_fusion final_opto  stage.
With incremental clock data (ICD) optimization, one call of the global CUS call is reduced
in the final_opto  stage of the compile_fusion  stage. Instead, it introduces two local
CUS calls, which focus on optimizing only certain critical endpoints for CUS. These CUS
calls are not runtime intensive and result in overall runtime improvement.
To enable ICD in the compile_fusion  flow, set the
compile.flow.enable_fast_cus_in_final_opto  application option to true.
For example
fc_shell> set_app_options -name
 compile.flow.enable_fast_cus_in_final_opto -value true [default : false]
Splitting Clock Cells
You can manually split clock cells that have DRC violations by using the
split_clock_cells -cells  command, as shown in the following example:
fc_shell> split_clock_cells -cells [get_cells U1/ICG*]
The tool does not split the specified cells if
•
They do not have DRC violations
•
They have don’t-touch, size-only, or fixed-placement attribute settings
•
It is necessary to punch ports on the boundaries of power domains or blocks that have
been identified with the set_freeze_ports  command
Fusion Compiler™ User Guide
W-2024.09-SP3
410

<!-- page 411 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
After splitting a cell, the tool
•
Names the new cells using the <original_cell_name>_split_<integer> naming
convention
•
Copies all the settings and constraints from the original cell to the newly created cells
Instead of specifying the cells to split, you can specify one or more collection of loads
that are driven by the same driver by using the -loads  option, as shown in the following
example:
fc_shell> set loads1 [get_pins I1/reg*/CK]
fc_shell> set loads2 [get_pins I2/reg*/CK]
fc_shell> split_clock_cells -loads [list $load1 $load2]
After splitting, each set of loads is driven by a newly created driver.
Balancing Skew Between Different Clock Trees
The Fusion Compiler  tool can automatically balance the skew between a group of clocks.
The set of clocks considered during delay balancing is referred to as a clock balance
group. You can define multiple clock balance groups. For each clock balance group, you
can define a delay offset between the clocks. Together, the clock balance groups and their
delay offset settings are referred to as interclock delay balancing constraints.
Note:
The tool cannot balance skew between a generated clock and other clocks.
To balance multiple clocks, perform the following steps:
1. Generate the interclock delay balancing constraints either by
Manually defining the clock balance groups and their delay offsets, as described in
Defining the Interclock Delay Balancing Constraints
Having the tool generate them as described in Generating Interclock Delay Balancing
Constraints Automatically
2. Balance the interclock delays as described in Running Interclock Delay Balancing.
Fusion Compiler™ User Guide
W-2024.09-SP3
411

<!-- page 412 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
Defining the Interclock Delay Balancing Constraints
To define interclock delay balancing constraints, use the create_clock_balance_group 
command. At a minimum, you must specify a name for the clock balance group and the
clocks in the group.
•
To specify a name for the clock balance group, use the -name  option.
•
To specify the clock trees in the group, use the -objects  option with the get_clocks 
command. By default, the clock balance group is defined for the clocks in the current
mode. To define a clock balance group for the clocks of a specific mode, use the
-objects  option with the get_clocks -mode  command.
For example, to define a clock balance group named group1 that contains the clocks
named clk1 and clk2 in the current mode, use the following command:
fc_shell> create_clock_balance_group -name group1 \
   -objects [get_clocks {clk1 clk2}]
To define a clock balance group named group2 that contains all the clocks in the mode
named m2, use the following command:
fc_shell> create_clock_balance_group -name group2 \
   -objects [get_clocks -mode m2]
By default, the tool has a goal of zero delay offset between clocks. All clocks are balanced
with the same insertion delay which usually is the longest insertion delay among the
clocks. To specify a delay offset between clocks in the group, use the -offset_latencies 
option. By default, the delay offset applies to the current corner. To apply the delay offset
to a specific corner, use the -corner  option.
For example, assume the design has three clocks named clk1, clk2, and clk3. If you want
the insertion delay of clk1 and clk2 to be the same and the insertion delay of clk3 to be
100 less than that of clk1 and clk2, use the following command:
fc_shell> create_clock_balance_group -name group3 \
   -objects [get_clocks {clk1 clk2 clk3}] \
   -offset_latencies {0 0 -100}
Reporting Clock Balance Groups
To report clock balance groups, use the report_clock_balance_groups  command. The
report lists the clock balance groups for all modes in all active scenarios.
Removing Clock Balance Groups
To remove clock balance groups, use the remove_clock_balance_groups  command. You
can either remove specific clock balance groups by specifying the clock balance groups
or all clock balance groups by using the -all  option. If you specify the clock balance
groups to remove, they are removed from the current mode. However, if a specified group
Fusion Compiler™ User Guide
W-2024.09-SP3
412

<!-- page 413 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
does not exist in the current mode, but does exist in another mode, it is removed from that
mode. If you use the -all  option, the clock balance groups are removed from all modes.
For example, to remove a previously defined clock balance group named group1 from the
current mode, use the following command:
fc_shell> remove_clock_balance_groups group1
To remove all clock balance groups from all modes, use the following command:
fc_shell> remove_clock_balance_groups -all
Generating Interclock Delay Balancing Constraints Automatically
The Fusion Compiler  tool can automatically generate the interclock delay balancing
constraints based on the timing relationships between the clocks. To automatically
generate the interclock delay balancing constraints, use the following command:
fc_shell> derive_clock_balance_constraints
This command identifies clocks that have interclock timing paths and places
them in the same balance group. After running this command, use the
report_clock_balance_groups  command to report the generated interclock delay
balancing constraints, as described in Reporting Clock Balance Groups. If necessary,
you can modify the clock balance groups as described in Defining the Interclock Delay
Balancing Constraints.
By default, the tool considers all timing paths when identifying the timing relationships
between the clocks. To consider only those timing paths with slack less than a specified
value, use the -slack_less_than  option with the derive_clock_balance_constraints 
command.
For example, to generate interclock balancing constraints only for paths with slack less
than -0.2 ns, use the following command:
fc_shell> derive_clock_balance_constraints -slack_less_than -0.2
Assume you run this command on a block for which clock A has a timing relationship only
with clock B and the worst negative slack (WNS) of this group of timing paths is -0.1 ns
and clock C has a timing relationship only to clock D and the WNS of this group of timing
paths is -0.3 ns. The command considers only those timing paths with slack less than -0.2
ns, so it defines a single balance group that contains clocks C and D. Clocks A and B are
not constrained because the timing paths between them have slack greater than -0.2 ns.
Running Interclock Delay Balancing
Before you perform interclock delay balancing, you must generate the interclock delay
balancing constraints as described in Defining the Interclock Delay Balancing Constraints.
Fusion Compiler™ User Guide
W-2024.09-SP3
413

<!-- page 414 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
interclock delay balancingruningTo perform interclock delay balancing, use the
balance_inter_clock_delay comandcomandsbalance_inter_clock_delaybalance_clock_groups  command. For
multicorner-multimode designs, the tool performs interclock delay balancing on all active
scenarios.
fc_shell> balance_clock_groups
Performing Global-Route-Based Optimization Using Machine
Learning Data
For designs with poor timing correlation between the preroute and postroute stages, you
can improve the correlation by performing optimization after clock tree synthesis using
machine learning (ML) data derived after detail routing.
The machine learning concept uses the following terminology:
•
Labels, which are the outputs you are trying to predict
•
Features, which are the inputs that affect the outputs
•
Model, which is the relationship between the features (inputs) and the labels (outputs)
•
Training, which is the process of learning the relationship between the features (inputs)
and the labels (outputs), based on the data collected
To perform global-route-based optimization using machine learning (ML) data derived from
the postroute stage,
1. Collect machine learning features and labels, and train the model by performing the
following steps in a specific iteration, iteration N:
a. Perform clock tree synthesis and clock routing by completing the build_clock  and
route_clock  stages of the clock_opt  command.
b. Specify the output directory for the machine learning data by using the new
est_delay.ml_delay_opto_dir  application option.
fc_shell> set_application_option \
   -name est_delay.ml_delay_opto_dir -value ./ML
c. Enable integrated feature extraction by setting the new
est_delay.ml_delay_gre_mode  application option to feature.
fc_shell> set_application_option \
   -name est_delay.ml_delay_gre_mode -value feature
d. Perform global-route-based optimization by using the clock_opt -from 
final_opt  command.
e. Perform detail routing.
Fusion Compiler™ User Guide
W-2024.09-SP3
414

<!-- page 415 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
f. Collect labels associated with the features that were previously collected during
the clock_opt -from final_opt  command by using the estimate_delay 
-training_labels  command, as shown in the following example:
fc_shell> estimate_delay -training_labels "label_1" \
   -output_dir ./ML
The labels must be collected after detail routing, but before postroute optimization.
g. Train the machine learning model for the collected features and label by using the
estimate_delay -train_model  command as shown in the following example:
fc_shell> estimate_delay -train_model "features_1 label_1" \
   -output_dir ./ML
h. Continue with postroute optimization and the rest of the steps in the implementation
flow.
2. Use the machine learning data to improve correlation by performing the following steps
in the subsequent iteration, iteration N+1:
a. Perform clock tree synthesis and clock routing by completing the build_clock  and
route_clock  stages of the clock_opt  command.
b. Specify the output directory for the machine learning data by using the new
est_delay.ml_delay_opto_dir  application option.
fc_shell> set_application_option \
   -name est_delay.ml_delay_opto_dir -value ./ML
c. Enable the machine learning model, which was derived in the previous iteration, by
setting the new est_delay.ml_delay_gre_mode  application option to enable.
fc_shell> set_application_option \
   -name est_delay.ml_delay_gre_mode -value enable
d. Perform global-route-based optimization with the machine learning data by using
the clock_opt -from final_opto  command.
e. Perform detail routing.
f. Disable the machine learning model after you complete all the detail routing steps
by using the estimate_delay -disable_model  command, as shown in the
following example:
fc_shell> estimate_delay -disable_model -output_dir ./ML
g. Continue with postroute optimization and the rest of the steps in the implementation
flow.
When using this feature, ensure that
Fusion Compiler™ User Guide
W-2024.09-SP3
415

<!-- page 416 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
•
The same scenarios are active at each step and each iteration of the flow
•
The machine learning model is re-created if there are changes to the design, its
environment, or the flow
Routing Clock Trees
After synthesizing and optimizing the clocks, you can detail route the clock nets by using
the route_group  command, as shown in the following example:
fc_shell> route_group -all_clock_nets -reuse_existing_global_route true
When you set the -reuse_existing_global_route  option of the route_group  command
to true, the detail router uses the existing clock global routes, which ensures better
correlation.
Alternatively, you can detail route the clock nets by using the clock_opt  command, as
shown in the following example:
fc_shell> clock_opt -from route_clock -to route_clock
Inserting Via Ladders During Clock Tree Synthesis, Optimization,
and Clock Routing
A via ladder is a stacked via that starts from the pin layer and extends into an upper layer
where the router connects to it. Via ladders reduce the via resistance, which can improve
performance and electromigration robustness.
The via ladder insertion flow during clock tree synthesis, optimization, and clock routing
consists of the following steps:
1. Ensure that the via ladder rules are defined as described in Defining Via Ladder Rules.
2. Specify the via ladders that can be used for specific library pins by using the
set_via_ladder_candidate  command, as described in Specifying Via Ladder
Candidates for Library Pins.
3. Define the via ladder constraints by using the set_via_ladder_rules  command, as
described in Defining Via Ladder Constraints.
Fusion Compiler™ User Guide
W-2024.09-SP3
416

<!-- page 417 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
4. Enable high-performance and electromigration via ladder insertion
for critical paths during the clock_opt  command by setting the
opt.common.enable_via_ladder_insertion  application option to true.
5. Perform clock tree synthesis and optimization by using the clock_opt -to 
build_clock  command.
6. Insert the via ladders by using the insert_via_ladders  command, as described in
Inserting Via Ladders.
7. Route the clock nets by using the clock_opt -from route_clock  command.
Marking Clocks as Propagated After Clock Tree Synthesis
If you run the synthesize_clock_trees  or clock_opt  command, after clock tree
synthesis, the tool removes the ideal setting from all the synthesized clocks of all active
scenarios and sets all the corresponding register clock pins as propagated.
If your block has scenarios that were not set as active before clock tree synthesis,
set these scenarios as active by using the set_scenario_status -active true 
command and mark all clocks as propagated by using the synthesize_clock_trees 
-propagate_only  command, as shown in the following example:
fc_shell> set_scenario_status -active true [all_scenarios]
fc_shell> synthesize_clock_trees -propagate_only
The synthesize_clock_trees -propagate_only  command removes the ideal setting
from the clocks; it does not perform clock tree synthesis.
Performing Postroute Clock Tree Optimization
When you detail route the clock nets of a block, its clock tree QoR can degrade due to the
differences between the clock global routes used during clock tree synthesis and the clock
detail routes. Clock tree QoR can further degrade when you detail route the signal nets
due to coupling capacitance and crosstalk effects.
You can perform clock tree optimization on a postroute design by using the
synthesize_clock_trees -postroute  command. When you do so, you should specify
the type of routing performed on the design by using the -routed_clock_stage  option.
For example, to perform clock tree optimization on a design that has completed clock
routing, use the following command:
fc_shell> synthesize_clock_trees -postroute \
   -routed_clock_stage detail
Fusion Compiler™ User Guide
W-2024.09-SP3
417

<!-- page 418 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
To perform clock tree optimization on a design that has completed both clock and signal
routing, use the following command:
fc_shell> synthesize_clock_trees -postroute \
   -routed_clock_stage detail_with_signal_routes
Note:
When you enable concurrent clock and data optimization, including power or
area recovery that uses this technique, the tool does not optimize the clock
latency or skew during postroute clock tree optimization; it only fixes the logical
DRC violations on the clock network.
Performing Voltage Optimization
The voltage level of a design is determined by the technology node (at device level) and
the performance requirement. The Fusion Compiler  tool can perform voltage optimization,
which tries to achieve better performance, power, and area (PPA) at a lower voltage level.
To perform voltage optimization, you need
•
Scaled library panes
Voltage optimization works on the fundamental principle of scaling the voltage,
Therefore, scaled library panes with different voltages are required.
•
A signoff methodology with a scaled library setup
The voltage optimization flow consists of the following high-level steps:
1. Perform physical synthesis at the original design voltage using the compile_fusion 
command.
2. Perform clock tree synthesis and optimization at the original design voltage by using
the clock_opt  command.
3. Associate a set of related library panes to form a scaling group by using the
define_scaling_lib_group  command.
4. Specify voltage ranges for specific corners by using the set_vopt_range  command,
as shown in the following example:
fc_shell> set_vopt_range -corner C1 \
            -low_voltage 0.81 -high_voltage 1.0
fc_shell> set_vopt_range -corner C2 \
            -low_voltage 0.81 -high_voltage 1.0
5. Specify a total negative slack (TNS) and power target and tolerance for voltage
optimization by using the set_vopt_target  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
418

<!-- page 419 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
The following example specifies a total negative slack target for voltage optimization
and specifies that I/O paths should be excluded from the total negative slack costing:
fc_shell> set_vopt_target -tns -1.0 -excludeIO
6. Perform voltage optimization by using the voltage_opt  command.
7. Perform routing at the optimized voltage by using the route_auto  command.
8. Perform postroute optimization at the optimized voltage by using the route_opt 
command.
Marking Clock Trees as Synthesized
To prevent the Fusion Compiler  tool from modifying them, you can mark existing clock
trees in your design as synthesized clock tree by using the mark_clock_trees  command
as shown in Table 31.
Table 31
Using the mark_clock_trees Command
To do this
Use this option
Mark only the clock trees of specific clocks
By default, the command marks all clocks defined by
the create_clock  and create_generated_clock 
commands in all modes of all active scenarios
-clocks clock_list
Mark the clock tree as synthesized
This is the default behavior
-synthesized
Remove the synthesized attribute settings from the
clock trees
-clear
Apply the dont_touch  attribute setting on the clock
trees
-dont_touch
Remove the dont_touch  attribute settings from the
clock trees
-clear  -dont_touch
Propagate the nondefault clock routing rules specified
by the set_clock_routing_rules  command
-routing_rules
Propagate the clock cell spacing rules specified by
the set_clock_cell_spacing  command
-clock_cell_spacing
Mark the clock sinks as fixed
-fix_sinks
Freeze the routing of the clock nets
-freeze_routing
Fusion Compiler™ User Guide
W-2024.09-SP3
419

<!-- page 420 -->

Chapter 6: Clock Tree Synthesis
Implementing Clock Trees and Performing Post-CTS Optimization
Feedback
The tool traverses the clock trees and marks the clock trees as specified. Clock tree
traversal continues until it finds an exception pin or a default sink pin.
Removing Clock Trees
To remove the buffers and inverters on a clock tree, use the
remove_clock_tre comandcomandsremove_clock_treremove_clock_trees 
command. The remove_clock_trees  commands traverses the clock tree from its root
to its sinks and removes all buffers and inverters, except those with dont_touch  or
size_only  attributes. Cells beyond clock tree exceptions are considered part of the clock
tree, but cells beyond a clock-to-data pin are considered part of the data path and are
not removed. In addition to removing the buffers and inverters, the remove_clock_trees 
command resets the attributes related to clock tree synthesis.
Note:
The remove_clock_trees  command does not support clock mesh nets.
By default, this command removes the buffers and inverters from all clock trees in all
modes. To remove the buffers and inverters from specific clock trees, use the -clocks 
option to specify the clock trees. By default, when you use the -clocks  option, the clocks
are selected from the current mode. To select clocks from a specific mode, use the
get_clocks -mode  command to select the clocks.
For example, to remove only the clock tree in the current mode named my_clk, use the
following command:
fc_shell> remove_clock_trees -clocks [get_clocks my_clk]
Table 32  shows how clock tree removal is affected by the structure of the clock tree.
Table 32
Clock Tree Removal Behavior
Object
Impact on clock tree removal
Boundary cell
Removed.
Cells on don’t touch net
Preserved.
Don’t touch cell
Preserved.
Fixed cell
Preserved.
Generated clock
Preserved, if generated clock is defined on
buffer/inverter pin. Traversal and clock tree removal
continue past the generated clock.
Guide buffer
Removed.
Integrated clock-gating (ICG) cell Preserved. Traversal (and clock tree removal)
continues past the integrated clock-gating cell.
Fusion Compiler™ User Guide
W-2024.09-SP3
420

<!-- page 421 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
Table 32
Clock Tree Removal Behavior  (Continued)
Object
Impact on clock tree removal
Block abstraction model
Preserved. Traversal (and clock tree removal)
continues past the block abstraction model.
Inverter
Removed in pairs only. If a clock tree contains a single
inverter, it is not removed.
Isolation cell
Preserved.
Level shifter
Preserved.
Three-state buffer
Preserved. Traversal (and clock tree removal) stops at
the three-state buffer.
Buffer or inverter added beyond
exception
Removed.
By default, the remove_clock_trees  command removes the detail route shapes of the
clock nets it removes. However, you can preserve the route shapes of the clock nets by
setting the shape_use  attribute of the clock nets to user_route.
Implementing Multisource Clock Trees
The following topics introduce the different types of multisource clock trees and provides
detailed information about the different multisource clock tree implementation flows and
steps:
•
Introduction to Multisource Clock Trees Structures
•
Implementing a Regular Multisource Clock Tree
•
Implementing a Regular Multisource Clock Tree Using Integrated Tap Assignment
•
Implementing a Regular Multisource Clock Tree With an H-Tree-Only Global Clock
Tree Structure
•
Implementing MSCTS Multiple H-Tree
•
Implementing Power Aware Flexible H-Tree
•
Implementing a Structural Multisource Clock Tree
•
H-Tree Support in Physical Hierarchy Flat-First Section Designs
•
Implementing a Structural Multisource Clock Tree Using Integrated Subtree Synthesis
Fusion Compiler™ User Guide
W-2024.09-SP3
421

<!-- page 422 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
•
Improving the Correlation Between the SMSCTS and CCD
•
Inserting Clock Drivers
•
Synthesizing the Global Clock Trees
•
Creating Clock Straps
•
Routing to Clock Straps
•
Analyzing the Clock Mesh
•
Performing Automated Tap Insertion and H-Tree Synthesis
•
Specifying Tap Assignment Options and Settings
•
Building the Local Clock Subtree Structures
•
Performing Irregular Global Tree Synthesis
Introduction to Multisource Clock Trees Structures
A multisource clock tree is a custom clock structure that has more tolerance to on-chip
variation and has better performance across corners than traditional clock tree structures.
These custom clock trees consist of
•
A global clock structure, which includes
◦
The clock root
◦
A global clock tree, which is usually an H-tree structure
◦
Clock mesh drivers
◦
A clock mesh
•
Local subtrees that can be driven
◦
By a predefined set of drivers, called tap drivers, that are connected to the clock
mesh, as shown in Figure 92.
Because the subtrees are built using regular clock tree synthesis commands such
as the synthesize_clock_trees  or clock_opt  command, such a structure is
called a regular multisource clock tree.
◦
Directly from multiple points of the clock mesh, as shown in Figure 93.
Because the subtrees are built preserving the user-defined structure and optimized
by merging and splitting the clock cells, such a structure is called a structural
multisource clock tree.
Fusion Compiler™ User Guide
W-2024.09-SP3
422

<!-- page 423 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
Figure 92
Regular Multisource Clock Tree
Clock root

Global clock tree

Clock mesh

Mesh drivers

Clock gates
Tap drivers

and sinks
Global clock structure
Local subtrees
Figure 93
Structural Multisource Clock Tree
Clock root

Global clock tree

Clock mesh

Mesh drivers

Clock gates
and sinks
Global clock structure
Local subtrees
Fusion Compiler™ User Guide
W-2024.09-SP3
423

<!-- page 424 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
Implementing a Regular Multisource Clock Tree
To implement a regular multisource clock tree, use the following steps:
1. Specify your clock tree constraints and settings.
2. Perform the following steps for multivoltage designs:
a. Enable multivoltage support by setting the
cts.multisource.enable_full_mv_support  application option to true.
b. Enable the addition of physical feedthrough cells, which belong
to a voltage area physically but not logically, by setting the
opt.common.allow_physical_feedthrough  application option to true.
c. Run the check_mv_design  command and fix all multivoltage issues.
3. Enable cell electromigration fixing by setting the cts.multisource.cell_em_aware 
application option to true.
4. Insert the tap drivers by using the create_clock_drivers  command, as described in
Inserting Clock Drivers.
5. Create the clock mesh by using the create_clock_straps  command, as described in
Creating Clock Straps.
6. Insert the mesh drivers by using the create_clock_drivers  command, as described
in Inserting Clock Drivers.
7. Build the global clock tree structure by using the
synthesize_multisource_global_clock_trees  command, as described in
Synthesizing the Global Clock Trees.
8. Route the connections between the clock mesh and the tap drivers by using the
route_clock_straps  command, as described in Routing to Clock Straps.
9. Analyze the clock mesh by using the analyze_subcircuit  command, as described in
Analyzing the Clock Mesh.
10. Specify options and settings for tap assignment as described in Specifying Tap
Assignment Options and Settings.
Fusion Compiler™ User Guide
W-2024.09-SP3
424

<!-- page 425 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
11. Perform tap assignment by using the synthesize_multisource_clock_taps 
command, which
◦
Merges equivalent clock cells to remove any artificial boundaries between clusters
of sinks
◦
Assigns endpoints to the closest tap driver and split cells along the path honoring
any sink groups defined
◦
Copies the UPF and SDC constraints and the user-specified attributes onto the
newly created cells across the active scenarios
12. Synthesize the entire clock tree, from the clock root, by using the following command:
fc_shell> clock_opt -from build_clock -to route_clock
During this step, the tool builds the local subtrees that are driven by the tap drivers.
It also fixes DRC violations beyond ignore exceptions of the multisource clock tree, if
applicable. You can also synthesize other clocks in the design that are not synthesized.
For more information about the clock_opt  command, see Synthesizing, Optimizing,
and Routing Clock Trees With the clock_opt Command.
13. Analyze the clock tree results as described in Analyzing the Clock Tree Results.
Implementing a Regular Multisource Clock Tree Using Integrated
Tap Assignment
A regular multisource clock tree has tap drivers that are driven by a clock mesh and
drive clock-gating cells and sinks. If you insert these tap drivers before you run the
compile_fusion  command, the tool can assign sinks to these drivers such that it
improves the overall timing QoR of the block. It also allows the tool to improve the timing
of clock-gating paths.
To perform regular multisource clock tree synthesis integrated with placement and
optimization, use the following steps:
1. Specify the placement and optimization constraints and settings.
2. Specify the clock tree constraints and settings.
Fusion Compiler™ User Guide
W-2024.09-SP3
425

<!-- page 426 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
3. Perform the following steps for multivoltage designs:
a. Enable multivoltage support by setting the
cts.multisource.enable_full_mv_support  application option to true.
b. Enable the addition of physical feedthrough cells, which belong
to a voltage area physically but not logically, by setting the
opt.common.allow_physical_feedthrough  application option to true.
c. Run the check_mv_design  command and fix all multivoltage issues.
4. Enable cell electromigration fixing by setting the cts.multisource.cell_em_aware 
application option to true.
5. Insert the tap drivers by using the create_clock_drivers  command, as described in
Inserting Clock Drivers.
6. Create the clock mesh by using the create_clock_straps  command, as described in
Creating Clock Straps.
7. Insert the mesh drivers by using the create_clock_drivers  command, as described
in Inserting Clock Drivers.
8. Build the global clock tree structure by using the
synthesize_multisource_global_clock_trees  command, as described in
Synthesizing the Global Clock Trees.
9. Route the connections between the clock mesh and the tap drivers by using the
route_clock_straps  command, as described in Routing to Clock Straps.
10. Analyze the clock mesh by using the analyze_subcircuit  command, as described in
Analyzing the Clock Mesh.
11. Specify options and settings for tap assignment as described in Specifying Tap
Assignment Options and Settings.
12. Enable integrated tap assignment by setting the
compile.flow.enable_multisource_clock_trees  application option to true  and
run the compile_fusion -from initial_place  command.
fc_shell> set_app_options \
   -name compile_flow.flow.enable_multisource_clock_trees -value true
fc_shell> compile_fusion -initial_place
13. Synthesize the entire clock tree, from the clock root, by using the following command:
fc_shell> clock_opt -from build_clock -to route_clock
During this step, the tool builds the local subtrees that are driven by the tap drivers.
It also fixes DRC violations beyond ignore exceptions of the multisource clock tree, if
applicable. You can also synthesize other clocks in the design that are not synthesized.
Fusion Compiler™ User Guide
W-2024.09-SP3
426

<!-- page 427 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
For more information about the clock_opt  command, see Synthesizing, Optimizing,
and Routing Clock Trees With the clock_opt Command.
14. Analyze the clock tree results as described in Analyzing the Clock Tree Results.
Implementing a Regular Multisource Clock Tree With an
H-Tree-Only Global Clock Tree Structure
The following figure shows a regular multisource clock where the global clock structure
does not have a clock mesh. The global clock structure consists only of an H-tree, which
directly drives the tap drivers.
Figure 94
Regular Multisource Clock Tree With an H-Tree-Only Global Clock Structure
To implement a regular multisource clock tree structure with an H-tree-only global clock
tree structure,
1. Specify your clock tree constraints and settings.
2. Perform the following steps for multivoltage designs:
a. Enable multivoltage support by setting the
cts.multisource.enable_full_mv_support  application option to true.
b. Enable the addition of physical feedthrough cells, which belong
to a voltage area physically but not logically, by setting the
opt.common.allow_physical_feedthrough  application option to true.
c. Run the check_mv_design  command and fix all multivoltage issues.
3. Enable cell electromigration fixing by setting the cts.multisource.cell_em_aware 
application option to true.
4. Specify the required settings by using the
set_regular_multisource_clock_tree_options  command and
Fusion Compiler™ User Guide
W-2024.09-SP3
427

<!-- page 428 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
perform tap insertion and global clock tree (H-tree) synthesis by using the
synthesize_regular_multisource_clock_trees  command, as described in
Performing Automated Tap Insertion and H-Tree Synthesis.
5. Specify options and settings for tap assignment, as described in Specifying Tap
Assignment Options and Settings.
6. Perform tap assignment by using the synthesize_multisource_clock_taps 
command, which
◦
Merges equivalent clock cells to remove any artificial boundaries between clusters
of sinks
◦
Assigns endpoints to the closest tap driver and splits cells along the path honoring
any sink groups defined
◦
Copies the UPF and SDC constraints and the user-specified attributes onto the
newly created cells across the active scenarios
7. Synthesize the entire clock tree, from the clock root, by using the following command:
fc_shell> clock_opt -from build_clock -to route_clock
During this step, the tool builds the local subtrees that are driven by the tap drivers.
It also fixes DRC violations beyond ignore exceptions of the multisource clock tree, if
applicable. You can also synthesize other clocks in the design that are not synthesized.
For more information about the clock_opt  command, see Synthesizing, Optimizing,
and Routing Clock Trees With the clock_opt Command.
8. Analyze the clock tree results, as described in Analyzing the Clock Tree Results.
Implementing MSCTS Multiple H-Tree
To improve clock QoR, latency, and skew, you can build multiple global trees in
different sections of the floorplan by using the -htree_sections  option with the
set_regular_multisource_clock_tree_options  command.
The following figure shows a regular multisource clock where the global clock structure
does not have a clock mesh. The global clock structure consists only of an H-tree, which
directly drives the tap drivers.
Fusion Compiler™ User Guide
W-2024.09-SP3
428

<!-- page 429 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
Figure 95
MSCTS Multiple H-Tree
You can define the different sections in the floorplan by using a symmetric configuration of
tap drivers or only tap locations by coordinates, as shown in the following example:
set_regular_multisource_clock_tree_options - htree_sections [ list \
[list -section_name “sectionA_name” -tap_boundary {{315.8800 1275.8000} 
 {1750.0400 2187.1000}} -prefix “sectionA” -tap_boxes {4 4}] \
[list -section_name “sectionB_name” -tap_locations {{700472} {1350 472}} 
 -prefix “section”]]
Figure 96
MSCTS Multiple H-Tree
Implementing Power Aware Flexible H-Tree
The tool derives tap driver configurations by adding power awareness in the flexible
H-Tree synthesis flow, which is optimal in terms of total clock power and overall clock
latency.
Fusion Compiler™ User Guide
W-2024.09-SP3
429

<!-- page 430 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
This requires at least one of the dynamic power scenarios to be defined and active during
H-tree Synthesis. In case of multiple scenarios, the worst active scenario is considered for
power costing.
The initial tap configurations are generated based on floorplan shape, size, sink
distribution, placement, routing constraints, and or each tap configuration. This helps
to estimate the latency and power for each subtree, and then tabulates and compares
the results of different tap configurations to determine the best solution for power aware
flexible H-Tree synthesis.
To enable power aware flexible H-tree synthesis, set the
cts.multisource.power_aware_flexible_htree_synthesis  application option to
true.
Implementing a Structural Multisource Clock Tree
In a structural multisource clock tree, the subtrees are driven directly by the clock mesh
or through predefined drivers. These drivers are in turn driven by global clock distribution
structure such as a clock mesh and H-tree. The local subtrees of a structural multisource
clock tree are optimized by clock cell merging, splitting, sizing, and relocation, while
preserving the levels of the user-defined clock tree structure.
To implement a structural multisource clock tree, perform the following steps:
1. Specify your clock tree constraints and settings.
2. For multivoltage designs,
◦
Enable multivoltage support by using the following application option setting:
fc_shell> set_app_options \
   -name cts.multisource.enable_full_mv_support -value true
◦
Enable the addition of physical feedthrough cells, which belong to a voltage area
physically but not logically, by using the following application option setting:
fc_shell> set_app_options \
   -name opt.common.allow_physical_feedthrough -value true
◦
Run the check_mv_design  command and fix all multivoltage issues
3. Enable cell electromigration fixing by setting the cts.multisource.cell_em_aware 
application option to true.
4. Create the clock mesh by using the create_clock_straps  command, as described in
Creating Clock Straps.
5. Insert the mesh drivers by using the create_clock_drivers  command, as described
in Inserting Clock Drivers.
Fusion Compiler™ User Guide
W-2024.09-SP3
430

<!-- page 431 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
6. Build the global clock tree structure by using the
synthesize_multisource_global_clock_trees  command, as described in
Synthesizing the Global Clock Trees.
7. Model the delays of the mesh nets using set_annotated_delay  and
set_annotated_transition  commands.
The loads of the clock mesh are not finalized until the local subtrees are synthesized
in step 6 and routed to the mesh in step 7. Therefore the clock mesh can only be
analyzed after you complete those steps. However, to prevent the tool from seeing
a very large delay through the clock mesh when synthesizing the local subtrees,
annotate a realistic delay and transition value on the clock mesh net.
8. Build the local subtrees by using the synthesize_multisource_clock_subtrees 
command, as described in Building the Local Clock Subtree Structures.
9. Route the connections between the clock mesh and the local subtrees by using the
route_clock_straps  command, as described in Routing to Clock Straps.
10. Analyze the clock mesh by using the analyze_subcircuit  command, as described in
Analyzing the Clock Mesh.
11. Synthesize the entire clock tree, from the clock root, by using the clock_opt -from 
build_clock -to route_clock  command.
During this step, the tool fixes DRC violations beyond ignore exceptions of the
multisource clock tree, if applicable. You can also synthesize other clocks in the design
that are not synthesized.
12. Analyze the clock tree results as described in Analyzing the Clock Tree Results.
H-Tree Support in Physical Hierarchy Flat-First Section Designs
To support H-tree in the flat first physical hierarchy flow, use
the -uncommitted_hierarchy_boundary  option with the
set_regular_multisource_clock_tree_options  command. You can define H-tree
sections spanning over multiple uncommitted physical hierarchies.
For example:
fc_shell> set_regular_multisource_clock_tree_options -clock clk -net
 [get_nets clk] \
-tap_boxes { 4 4} \
-uncommitted_hierarchy_boundary {{"BlockA_LogHierName " {{1500 500} {1500
 3000} {3000 3000} {3000 500}}} {"BlockB_LogHierName" {{3100 1000}{3100
 4200}{4100 4200}{4100 1000}}} } \
-tap_lib_cells [get_lib_cells abc/libcell1] \
-htree_lib_cells [get_lib_cells def/libcell2] \
-topology {htree_only} \
Fusion Compiler™ User Guide
W-2024.09-SP3
431

<!-- page 432 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
-htree_sections [list \
[list -section_name A -prefix "SA" -tap_boundary $A_bndry -tap_boxes{2
 2} ] \
[list -section_name B -prefix "SB" -tap_boundary $B_bndry -tap_boxes{2
 2} ]
fc_shell> synthesize_regular_multisource_clock_trees
In flat first H-tree flow, the set_regular_multisource_clock_tree_options  command
uses this information to insert clock drivers in the correct logical hierarchies corresponding
to physical hierarchies while the design remains flat. The tool identifies the overlap of tap
cells and H-tree repeaters with their respective physical blocks, which are introduced later
in the flow based on the specified coordinates of uncommitted blocks. The tool inserts the
cells and nets of the global tree in logical hierarchies based on the physical boundaries of
the top-level design. Cells that do not overlap with any physical hierarchy boundary are
inserted in the top-level hierarchy.
Ensure that the provided H-tree sections are reasonable in terms of physical hierarchy,
connectivity, clock, and timing quality of results (QoR). Unreasonable input might lead
to non-optimal tap locations. The tool does not optimize tap locations across multiple
sections for better clock or timing QoR.
By default, the tool constructs H-trees by generating solutions for each level, selecting a
repeater that is sufficient to meet the design rule check (DRC). It then builds the entire
solution tree in a bottom-up manner. Among these solutions, the tool selects the one with
the lowest latency. However, this approach does not guarantee the solution with the lowest
delay.
Additionally, to achieve targeted H-tree QoR improvements, you can enable
the cts.multisource.htree_explore_all_repeater_solutions  and
cts.multisource.htree_single_repeater_at_node  application options, which are
independent of each other:
•
H-tree improvement using all repeater solution: To evaluate all repeaters for each
node and generate a solution if the repeater meets the DRC constraints, set the
cts.multisource.htree_explore_all_repeater_solutions  application option to
true  as follows:
fc_shell> set_app_options –name
 cts.multisource.htree_explore_all_repeater_solutions –value true
This ensures that all possible solutions with all repeaters are available at the top-level.
Using this application option, the tool selects the solution with the least H-tree latency
at the top-level, thereby ensuring latency-wise best solution.
Note:
Runtime degradation is expected when a larger number of library cells are
specified in the H-tree library cell collection.
Fusion Compiler™ User Guide
W-2024.09-SP3
432

<!-- page 433 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
•
H-tree improvement using a single repeater solution: By default, the tool constructs H-
trees considering logical DRC, latency metrics, and the number of levels in the H-tree.
The repeaters per level depend on these metrics.
During H-tree synthesis, the tool computes all viable DRC-compliant solutions for
building the H-tree to the tap drivers and selects the one with minimal latency. As a
result, the H-tree can be synthesized with levels that include two repeaters at one
steiner node, placed adjacently, each driving loads in separate directions of the
downstream tree.
To avoid routing issues at the reference cell pins and avoid
placing two H-tree repeaters at the same node, set the
cts.multisource.htree_single_repeater_at_node  application option to true  as
follows:
fc_shell> set_app_options –name
 cts.multisource.htree_single_repeater_at_node –value true
Note:
Placing a single repeater at each node may increase the number of levels in
the H-tree to ensure DRC, which may affect the H-tree latency.
Implementing a Structural Multisource Clock Tree Using
Integrated Subtree Synthesis
In a structural multisource clock tree, the subtrees are driven directly by the clock mesh or
through predefined drivers. These drivers are, in turn, driven by a global clock distribution
structure such as a clock mesh or an H-tree. By using the compile_fusion  command to
synthesize and optimize the local subtrees of a structural multisource clock tree, you can
improve the timing QoR of the design.
To implement a structural multisource clock tree using the integrated subtree synthesis
capabilities, perform the following steps:
1. Specify your clock tree constraints and settings.
2. For multivoltage designs,
◦
Enable multivoltage support by using the following application option setting:
fc_shell> set_app_options \
   -name cts.multisource.enable_full_mv_support -value true
Fusion Compiler™ User Guide
W-2024.09-SP3
433

<!-- page 434 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
◦
Enable the addition of physical feedthrough cells, which belong to a voltage area
physically but not logically, by using the following application option setting:
fc_shell> set_app_options \
   -name opt.common.allow_physical_feedthrough -value true
◦
Run the check_mv_design  command and fix all multivoltage issues
3. Enable multicorner optimization by setting the
cts.multisource.enable_multi_corner_support  application option to true. The
default is false.
By default, the tool uses the worst corner associated with the mode in which the
subtree options are defined. When you enable this feature, the tool considers all
corners associated with the mode in which the subtree options are defined.
4. Enable cell electromigration fixing by setting the cts.multisource.cell_em_aware 
application option to true.
5. Create the clock mesh by using the create_clock_straps  command, as described in
Creating Clock Straps.
6. Insert the mesh drivers by using the create_clock_drivers  command, as described
in Inserting Clock Drivers.
7. Build the global clock tree structure by using the
synthesize_multisource_global_clock_trees  command, as described in
Synthesizing the Global Clock Trees.
8. Model the delays of the mesh nets by using the set_annotated_delay  and
set_annotated_transition  commands.
9. Specify settings for local subtree synthesis by using the
set_multisource_clock_subtree_options  command.
You must specify
◦
The clock for synthesizing the subtrees by using the -clock  option
◦
The drivers of the subtrees to be synthesized by using the -driver_objects  option
Optionally you can
◦
Prevent the tool from merging specific clock tree cells by using the
-dont_merge_cells  option
◦
Balance the levels of the local subtree by using the -balance_levels true  option
and specify a target number of levels, which applies to all sinks of the local subtree,
by using the -target_level  option
Fusion Compiler™ User Guide
W-2024.09-SP3
434

<!-- page 435 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
Optionally, you can apply a different target number of levels
to specific sink pins and clock balance points by using the
set_multisource_clock_subtree_constraints  command with the -pins  and
-target_level  options.
◦
Specify a maximum total wire delay from any subtree driver to any of its sinks by
using the -max_total_wire_delay  option and the corner it applies to by using the
-corner  option
◦
Enable the reordering of clock-gating cells by using the -enable_icg_reordering 
true  option
When you enable this feature, the tool swaps the position of a clock-gating cell with
the buffer that is driving the clock-gating cell. Then, the buffer is gated by the clock-
gating cell, thereby reducing the dynamic power consumption.
To perform reordering, you must
▪
Enable the scenarios used for structural multisource clock tree synthesis
▪
Annotate the switching activity for the enable pins of the clock-gating cells
You can prevent specific clock-gating cells from being reordered by using the
set_multisource_clock_subtree_constraints  command with the -cells  and
-ignore_for_icg_reordering  options.
To report the settings you specified, use the
report_multisource_clock_subtree_options  command. To remove the settings
you specified, use the remove_multisource_clock_subtree_options  command.
10. Enable integrated structural multisource clock tree synthesis by setting the
compile.flow.enable_multisource_clock_trees  application option to true,
and build the local subtree by running the compile_fusion -from initial_place 
command.
fc_shell> set_app_options \
   -name compile_flow.flow.enable_multisource_clock_trees -value true
fc_shell> compile_fusion -from initial_place
11. Route the connections between the clock mesh and the local subtrees by using the
route_clock_straps  command, as described in Routing to Clock Straps.
12. Analyze the clock mesh by using the analyze_subcircuit  command, as described in
Analyzing the Clock Mesh.
13. Enable integrated structural multisource clock tree synthesis by setting the
clock_opt.flow.enable_multisource_clock_trees  application option to true,
and synthesize the entire clock tree from the clock root by using the clock_opt -from 
build_clock -to route_clock  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
435

<!-- page 436 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
fc_shell> set_app_options \
   -name clock_opt.flow.enable_multisource_clock_trees -value true
fc_shell> clock_opt -from build_clock -to route_clock
During this step, the tool incrementally optimizes the existing subtrees.
14. Analyze the clock tree results as described in Analyzing the Clock Tree Results.
Improving the Correlation Between the SMSCTS and CCD
To improve the correlation between the structural multisource clock tree synthesis
(SMSCTS) and concurrent clock and data (CCD), the Fusion Compiler  tool supports
the enhanced CCD engine with more SMSCTS specific offsets. This improves the CCD
balance point implementation and timing after the SMSCTS step in the clock_opt 
command.
To enable the improved correlation between the SMSCTS and CCD in the
compile_fusion  command and build_clock  stage of the clock_opt  command, set the
cts.multisource.enable_subtree_synthesis_aware_ccd  application option to true.
The improved correlation between the SMSCTS and CCD:
•
Improves the overall latency implementation after SMSCTS in the clock_opt 
command.
•
Reduces long and short path violations.
•
Improves timing after the clock_opt  command with CCD offsets.
Inserting Clock Drivers
Before you insert clock drivers,
•
Specify all clock tree synthesis settings, including clock routing rules
•
Specify that the inserted clock drivers should be aligned with the clock straps of the
mesh structure by setting the cts.multisource.enable_clock_driver_snapping 
application option to true
During multisource clock tree synthesis, you can use the create_clock_drivers 
command for the following:
•
Insert mesh drivers for both regular or structural multisource clock trees.
•
Tap drivers for regular multisource clock trees.
Fusion Compiler™ User Guide
W-2024.09-SP3
436

<!-- page 437 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
When you insert mesh or tap drivers,
•
Specify the loads to drive by using the -loads  option. The load can be a net or a set of
pins or ports connected to the same net.
•
Specify where to add the clock drivers as exact locations by using the -location 
option.
Alternatively, you can add the clock drivers in an X by Y grid pattern over the entire
core area by using the -boxes  option. You can limit the X by Y grid pattern to a specific
area by using the -boundary  option with the -boxes  option.
•
Specify a list of cells that can be used as clock drivers by using the -lib_cells  option.
You can specify both single-rail and dual-rail library cells.
Alternatively, you can select the existing driver of the load net as a template for the
clock drivers by using the -template  option. If the template cell you specify is a buffer
or inverter, you can also specify different versions of this buffer or inverter as clock
drivers by using the -lib_cells  option with the -template  option.
When you insert mesh drivers, to specify that the outputs of all the clock drivers must be
connected together to drive the mesh net, use the -short_outputs  option.
The following example creates a grid of eight by eight mesh drivers, places them in a
regular pattern that covers the full core area, shorts the outputs of the clock drivers and
connects to the net named clk_mesh, and transfers preexisting routing shapes and vias
from the net named clk to this net:
fc_shell> create_clock_drivers -loads [get_nets clk1_mesh] \
    -boxes {8 8} -lib_cells [get_lib_cells my_lib/CKBUF8X] \
    -short_outputs -output_net_name clk_mesh \
    -transfer_wires_from [get_nets clk]
The following example creates a grid of five by five tap drivers that are placed within the
rectangle bounded at the lower-left by (200, 200) and upper right by (1000, 1000).
fc_shell> create_clock_drivers -loads [get_nets clkA]  \
    -lib_cells [get_lib_cells my_lib/CKBUF8X] \
    -boxes {5 5} -boundary [list {{200 200} {1000 1000}} ]
In this example, one of the tap drivers drives all the loads of the original clock
net named clkA. To distribute the loads among all the clock drivers, you must
subsequently perform automated multisource tap assignment by using the
synthesize_multisource_clock_taps  command, as described in Specifying Tap
Assignment Options and Settings.
You can use the create_clock_drivers  to add multiple levels of clock drivers by using
the -configuration  option and specifying the configuration of drivers at each level.
Fusion Compiler™ User Guide
W-2024.09-SP3
437

<!-- page 438 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
The following example inserts three levels of clock drivers. The first level consists of one
buffer, the second level consists of four inverters in a 2x2 grid, and the third level consists
of 16 inverters in a 4x4 grid.
fc_shell> create_clock_drivers -loads [get_nets clk] \
   -configuration [list \
                  [list -level 1  -boxes {1 1} -lib_cells buf32x ] \
                  [list -level 2  -boxes {2 2} -lib_cells inv16x ] \
                  [list -level 3  -boxes {4 4} -lib_cells inv8x ]]
For this example, because there is no bounding box specified at any level, the drivers at
each level are evenly distributed in the core area. The buffer in the first level is placed at
the center of the core area, the four buffers in the next level are placed at the center of the
four quadrants of the core area, and so on, resulting in an evenly placed clock drivers that
can be routed to form an H-tree structure as shown in Figure 97
Figure 97
Clock Drivers Placed in an H-Tree Structure
After it inserts the clock drivers, the tool marks the clock drivers that it inserts as fixed
and don’t touched. The tool avoids overlapping the clock drivers with other fixed cells,
blockages, and macros. However, the clock drivers can overlap with cells that are not
fixed. The create_clock_drivers  command does not legalize the design. To do so, run
the legalize_placement  command. If you run the create_clock_drivers  command
multiple times, to reduce runtime, run the legalize_placement  command one time, after
you complete all the create_clock_drivers  command runs.
When routing the H-trees, the tool uses the highest routing layers available, based on the
routing rules specified for the clock nets. These same layers can contain prerouted nets
such as power and ground nets. To prevent placing clock drivers under these preroutes,
which can cause pin accessibility issues, the create_clock_drivers  command creates
temporary placement blockages for the preroutes on the same layers it uses for routing.
After it completes routing, it removes these temporary placement blockages, as shown in
the following example output.
...
Net: clk; Rule: htree_ndr; Min Layer: M8; Max Layer: M9
...
Fusion Compiler™ User Guide
W-2024.09-SP3
438

<!-- page 439 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
Information: Using routing H/V layer pair 'M9'/'M8' for net 'clk'. 
 (CTS-659)
...
Converting metal shapes in horizontal layer M9 and vertical layer M8 into 
 placement blockages.
In total 703 placement blockages created.
...
Successfully deleted all temporary placement blockages and the cell map.
If you specify multirow-height cells with the -lib_cell  option of the
create_clock_drivers  command, the tool might not be able to place them due
to the temporary placement blockages it creates for the preroutes. If so, you can
prevent the tool from creating the temporary placement blockages by setting the
cts.multisource.enable_pin_accessibility_for_global_clock_trees  application
option to false.
To remove clock drivers inserted by the create_clock_drivers  command, use the
remove_clock_drivers  command.
Inserting Clock Drivers for Designs With Multiple Levels of
Physical Hierarchy
To insert clock drivers from the top level of a design with multiple levels of physical
hierarchy,
1. Enable the lower-level physical blocks for editing by using the set_editability 
command.
2. Enable clock driver insertion for multiple levels of physical hierarchy by setting the
cts.multisource.enable_mlph_flow  application option to true.
3. Insert clock drivers by using the create_clock_drivers  command.
4. Route the inserted clock drivers by using the
synthesize_multisource_global_clock_trees -roots -leaves 
-use_zroute_for_pin_connections  command.
When inserting clock drivers to lower-level blocks, the tool reuses existing clock ports. If
there are no existing clock ports, the tool creates new ports, if it is allowed. You can allow
new ports to be added to a block by using use the set_freeze_ports  command.
Synthesizing the Global Clock Trees
Before you insert clock drivers, ensure that all clock tree synthesis settings, including clock
routing rules, are specified.
To perform clock tree synthesis and detail routing to build an H-tree style global clock tree,
use the synthesize_multisource_global_clock_trees  command. When building the
Fusion Compiler™ User Guide
W-2024.09-SP3
439

<!-- page 440 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
H-tree, the tool tries to minimize the skew between the endpoints, which is essential for
multisource clock tree synthesis.
When you use this command to synthesize and detail route a global clock tree, you must
specify
•
The clock net to synthesize by using the -nets  option.
•
The library cells to use by using the -lib_cells  option. You can specify both single-
rail and dual-rail library cells.
By default, the tool uses the Custom Router to route the H-tree structure and connect to
the pins of the clock tree cells. If the Custom Router is unable to resolve all routing DRC
violation when making pin connections, use the Zroute to make the pin connections by
using the -use_zroute_for_pin_connections  options. To stop the routes at the highest
available metal layer close to the pin shape, use the -skip_pin_connections  option.
The following example synthesizes and detail routes a global clock tree for the clock net
named clkA.
fc_shell> synthesize_multisource_global_clock_trees \
    -nets [get_nets clkA] -lib_cells [get_lib_cells my_lib/CKBUF8X] \
    -use_zroute_for_pin_connections
You can also use the synthesize_multisource_global_clock_trees  command to
only perform clock detail routing for an H-tree style clock structure that has already been
synthesized.
When doing so, you must specify
•
The startpoint of the global clock structure, by using the -roots  option.
•
The endpoints of the global clock structure by using the -leaves  option.
The following example detail routes an existing H-tree style clock structure. The startpoint
is the port named clk1 and the endpoints are the inputs of a group of mesh drivers.
fc_shell> synthesize_multisource_global_clock_trees \
    -roots [get_ports clk1] -leaves [get_pins mesh_buf*/A] \
    -use_zroute_for_pin_connections
When routing the H-trees, the tool uses the highest routing layers available,
based on the routing rules specified for the clock nets. These same layers can
contain prerouted nets such as power and ground nets. To prevent placing clock
drivers under these preroutes, which can cause pin accessibility issues, the
synthesize_multisource_global_clock_trees  command creates temporary
placement blockages for the preroutes on the same layers it uses for routing. After it
completes routing, it removes these temporary placement blockages, as shown in the
following example output.
Fusion Compiler™ User Guide
W-2024.09-SP3
440

<!-- page 441 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
...
Net: clk; Rule: htree_ndr; Min Layer: M8; Max Layer: M9
...
Information: Using routing H/V layer pair 'M9'/'M8' for net 'clk'. 
 (CTS-659)
...
Converting metal shapes in horizontal layer M9 and vertical layer M8 into 
 placement blockages.
In total 703 placement blockages created.
...
Successfully deleted all temporary placement blockages and the cell map.
If you specify multirow-height cells with the -lib_cell  option of the
synthesize_multisource_global_clock_trees  command, the tool might not be able
to place them due to the temporary placement blockages it creates for the preroutes. If so,
you can prevent the tool from creating the temporary placement blockages by setting the
cts.multisource.enable_pin_accessibility_for_global_clock_trees  application
option to false.
To remove a clock structure created by the
synthesize_multisource_global_clock_trees  command, use the
remove_multisource_global_clock_trees  command.
Inserting Clock Drivers for Designs With Multiple Levels of
Physical Hierarchy
To insert clock drivers from the top level of a design with multiple levels of physical
hierarchy,
1. Enable the lower-level physical blocks for editing by using the set_editability 
command.
2. Enable clock driver insertion for multiple levels of physical hierarchy by setting the
cts.multisource.enable_mlph_flow  application option to true.
3. Insert clock drivers by using the create_clock_drivers  command.
When inserting clock drivers to lower-level blocks, the tool reuses existing clock ports. If
there are no existing clock ports, the tool creates new ports, if it is allowed. You can allow
new ports to be added to a block by using use the set_freeze_ports  command.
Creating Clock Straps
You can create clock straps, which are straight metal shapes in a single routing layer, by
using the create_clock_straps  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
441

<!-- page 442 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
You can use this command to implement
•
A clock mesh, which is a two-dimensional grid in a horizontal and a vertical layer,
where the straps are connected by vias at the intersection points, as shown in
Figure 98.
•
A clock spine, which can be either a one- or two-dimensional structures.
One-dimensional spines are straps in a single direction. Two-dimensional spines
consists of one-dimensional spines connected to multiple stripes in the orthogonal
direction. Stripes connected to one spine do not connect to stripes of a different spine
and the minimum distance between the stripes of different spines is called the backoff,
as shown in Figure 99
Figure 98
Clock Mesh Structure
Boundary of clock mesh
Start distance for
Incremental step for
subsequent straps
(0,0)
Start distance for
Incremental step for
subsequent straps
first vertical strap
first horizontal strap
End distance for
last vertical strap
End distance for
last horizontal strap
Fusion Compiler™ User Guide
W-2024.09-SP3
442

<!-- page 443 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
Figure 99
Clock Spine Structure
Boundary of clock spine
(0,0)
Backoff
Stripes
Spine
The horizontal and vertical

start, end, and step
distances are applicable for

clock spine structures too.
When you use the create_clock_straps  command,
•
To specify the clock net for which to create the structure, use the -net  option.
•
To specify the bounding box to confine the structure, use the -boundary  option.
•
To specify keepouts, use the -keepouts  option.
If part of a strap is over a keepout, by default, the tool splits the strap and creates the
portions that are outsides the keepouts. However, you can disable splitting and specify
that the tool not create a strap if it is over a keepout by using the -allow_splitting 
false  option.
•
To specify the layers on which create the straps, use the -layers  option.
The tool determines the direction of the straps based on the metal layer you specify. To
create straps in both directions, specify a layer for each direction.
•
To specify the width of the straps, use the -width  option.
Fusion Compiler™ User Guide
W-2024.09-SP3
443

<!-- page 444 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
•
To specify where to create the straps, use the -grid  option as follows:
◦
To create a single horizontal or vertical strap, specify the distance from the x- or y-
axis.
◦
To create a multiple straps in a single direction, specify an iterator list consisting
of the start distance to the first strap, the end distance to the last strap, and the
incremental distance between straps.
◦
To create a multiple straps in a both the horizontal and vertical directions, specify an
iterator list for each direction, starting with the horizontal direction.
Use the -grid  option to create multiple straps for both the clock mesh and clock spine
structures.
•
To specify a margin within which the tool can move a strap from the position it derives
based on the -grid  option settings, use the -margins  option.
If the tool cannot create a strap within the specified margin, due to obstructions or
keepouts, it does not create the strap. By default, the tool uses a margin of zero and
only creates the strap if it can do so at the exact position it derives.
•
To create straps on the boundary specified with the -boundary option, use the
-create_ends  option.
•
To allow straps that are unconnected to orthogonal straps, use the -allow_floating 
true  option.
By default, the tool does not allow orthogonal straps that are unconnected.
•
To specify the type of straps to create, use the -type  option and specify user_route,
stripe, or detect.
When you create straps in both direction, specify a list of two values starting with the
type for the horizontal direction.
You can specify detect  as the type only when you are creating a clock spine structure
and want the tool to detect and use existing spines. When you do so, you must specify
a list consisting of the type for the orthogonal stripes and detect, with the type for the
horizontal direction specified first in the list. In addition, when the tool detects existing
spine, you can specify a minimum length for the spine, by using the -detect_length 
option.
•
To specify the maximum length of the orthogonal stripes, when creating a clock spine
structure, use the -length  option.
•
To specify the backoff distance between stripes of different spines, when creating a
clock spine structure, use the -backoff  option.
Fusion Compiler™ User Guide
W-2024.09-SP3
444

<!-- page 445 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
•
To specify the direction of the spines, when creating a clock spine structure and the tool
is not detecting and using existing spines, use the -spine_direction  option.
•
To shield the straps with power and ground nets, use the -bias  option.
•
To shield the straps with specific nets, use the -bias_to_nets  with the list of nets.
•
To specify the distance from the shielding nets, use the -bias_margins  option.
•
To remove the straps of a specific clock net, use the -clear  option.
For example, the following command creates a clock mesh for the net named clk1_mesh
that is bounded by coordinates (0,0) and (1200, 980). The straps are on layers M7 and
M8 with a width of 2.4 units and of type stripe. The horizontal straps on layer M7 start at a
distance of 20 units from the x-axis and repeat every 100 units, until they reach 1200 units
from the x-axis. The vertical straps on layer M8 start at a distance of 60 units from the y-
axis and repeat every 150 units, until they reach 980 units from the x-axis.
fc_shell> create_clock_straps -nets [get_nets clk1_mesh] \
   -layers {M7 M8} -widths {2.4 2.4} -types {stripe stripe} \
   -grids {{20 1200 100} {60 980 150}}-boundary {{0 0} {1200 980}}
The following example creates a two-dimensional spine structure that has spines on the
vertical layer M8 with a width of 3.6 units and of type user_route  and stripes on the
horizontal layer M7 with a width of 2.4 units and of type stripe. The vertical spines on
layer M8 start at a distance of 60 units from the y-axis and repeat every 150 units, until
they reach 980 units from the x-axis. The horizontal stripes on layer M7 have a length of
120 units and they start at a distance of 20 units from the x-axis and repeat every 100
units, until they reach 1200 units from the x-axis. The minimum distance (backoff) between
stripes of different spines is 5 units.
fc_shell> create_clock_straps -nets [get_nets clk1_mesh] \
   -layers {M7 M8} -widths {2.4 3.6} -types {stripe user_route} \
   -grids {{20 1200 100} {60 980 150}} -length 120 -backoff 5
Routing to Clock Straps
After you create clock straps for a clock net by using the create_clock_straps 
command, you can route the drivers and loads of the clock net to the clock straps by using
the route_clock_straps  command and specify the clock net name by using the -nets 
option. The tool connects the drivers and the loads only to clock straps with the shape_use 
attribute setting of stripe. It does not connect to clock straps with the shape_use  attribute
setting of user_route.
Fusion Compiler™ User Guide
W-2024.09-SP3
445

<!-- page 446 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
To specify a topology for connecting the clock drivers and sinks to the clock straps, use the
-topology  option as follows:
•
To create a fishbone routing topology, the default topology, use the -topology 
fishbone  option.
In a fishbone topology, each driver pin is individually connected to the nearest stripe. To
minimize wire length, multiple load pins are connected using comb routing to a single
finger, which is connected to the stripe, as shown in Figure 100.
Figure 100
Fishbone Topology
Fanout
Clock mesh strap (shape_use = user_route)
Clock mesh strap (shape_use = stripe)
Comb route

Driver pins
Load pins
Finger route
If you are using a fishbone topology, you can specify
◦
A maximum fanout for the loads of a finger, as shown in Figure 101, by using
-fishbone_fanout  option.
Figure 101
Fanout of a Finger of the Fishbone Topology
Finger
Fanout
◦
A maximum span between any two loads connected to a finger, as shown in
Figure 102, by using -fishbone_span  option.
Fusion Compiler™ User Guide
W-2024.09-SP3
446

<!-- page 447 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
The span is measured orthogonal to the direction of the finger.
Figure 102
Span and Subspan of the Fishbone Topology
Subspan

Span
Subfinger
Finger
◦
A maximum subspan between any two loads connected to a subfinger, as shown in
Figure 102, by using -fishbone_sub_span  option.
The subspan is measured orthogonal to the direction of the subfinger.
◦
The layers to use for routing the fingers and subfingers by using the
-fishbone_layers  option.
•
To create a comb routing topology, use the -topology comb  option.
In a comb topology, each driver and load pin is directly routed to the nearest stripe.
However, if the Manhattan distance from a pin to the nearest stripe is more than
the comb distance, the tool routes the pin to the nearest net shape using a Steiner
topology, as shown in Figure 103. The default comb distance is two global routing cells.
To change the comb distance, use the route.common.comb_distance  application
option.
Fusion Compiler™ User Guide
W-2024.09-SP3
447

<!-- page 448 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
Figure 103
Comb Topology
Load pins
Driver pins

Clock mesh strap (shape_use = stripe)
Clock mesh strap (shape_use = user_route)
Comb route
Pin that is further than
the comb distance
Comb routing is suitable when there are a large number of driver and load pins directly
under the clock-mesh stripes. The tool uses stacked vias to connect the pins to the
stripes, which are usually in the higher routing layers. However, this can contribute to
physical DRC violations due to many adjacent stacked vias, as shown in Figure 104.
Figure 104
Vias in the Comb Topology
Driver and load pins
Clock mesh strap on
Stacked vias

higher routing layer
•
To create a substrap routing topology, use the -topology sub_strap  option.
In a substrap topology, additional straps that are parallel to the stripes are created on
intermediate routing layers. This reduces the number of stacked vias, as compared to
the comb topology.
Fusion Compiler™ User Guide
W-2024.09-SP3
448

<!-- page 449 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
Figure 105
Vias in the Substrap Topology
Driver and load pins
Clock mesh stripe on
Substrap on intermediate

higher routing layer
routing layers
For the substrap topology, you
◦
Must specify the layers in which to create the substrap by using the
-sub_strap_layers  option
◦
Can specify the maximum RC delay allowed for the substrap by using the
-sub_strap_max_delay  option
The default is 2 ps. This delay constrains the length and the number of loads
connected to the substrap.
Analyzing the Clock Mesh
To reduce skew variation, clock mesh structures require higher timing accuracy than
traditional clock structures. Therefore, to analyze a clock mesh structures, use the
analyze_subcircuit  command, which performs transistor level circuit simulation for the
clock mesh and back-annotates accurate timing information.
Before you run the analyze_subcircuit  command, you must
•
Detail route the clock mesh net.
•
Have a circuit-level model for each of the gates in your clock tree and a transistor
model for each of the transistors in the circuit-level models.
•
Have access to a SPICE simulator such, as NanoSim, FineSim, or HSPICE.
Fusion Compiler™ User Guide
W-2024.09-SP3
449

<!-- page 450 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
For the analyze_subcircuit  command, you must specify
•
The clock mesh net you want to simulate by using the -net  option.
Alternatively, you can specify the sinks of the mesh net by using the -to  option.
If multiple clocks reach the net or the sinks you specify, use the -clock  option to
distinguish the clock you want to analyze.
•
A name by using the -name  option.
This name is used to construct the circuit elements. It is also used in the name of the
output files and the directory where the output is stored.
Optionally you can specify an annotated transition on the clock port or the start point of
your clock mesh. If you do so, the clock must be specified as propagated by using the
set_propagated_clock  command.
When you run the analyze_subcircuit  command, the tool performs the following steps:
1. Performs RC extraction and generates parasitic files.
You can run extraction as a standalone step by using the -extraction  option.
2. Generates SPICE files for simulating the clock mesh, using the parasitic files from the
previous step as input.
You can generate the SPICE files as a standalone step by using the
-create_spice_deck  option. When you do so, you can use parasitic files generated
by a different extraction tool. If these parasitic files have a different naming convention,
you can specify the appropriate file suffix by using the -spef_input_file_suffix  and
-rc_include_file_suffix  options.
3. Runs SPICE simulation, using the SPICE files generated in the previous step as input.
By default, the tool uses the NanoSim simulator. You can use the FineSim or HSPICE
simulators by using the finesim  or hspice  setting with the -simulator  option.
You must specify the location of the circuit-level and transistor-level models by using
the -driver_subckt_files  and -spice_header_files  options. You customize these
settings by specifying different files for the maximum and minimum conditions within
each scenario by using the -configuration  option.
You can run simulation as a standalone step by using the -run_simulation  option.
4. Generates timing annotation files containing set_disable_timing,
set_annotated_delay, and set_annotated_transition  commands, using the
simulation results as input.
Fusion Compiler™ User Guide
W-2024.09-SP3
450

<!-- page 451 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
For clock mesh nets, which have multiple drivers, the set_disable_timing  command
is used to disable all except one of the drivers, which is called the anchor driver. The
annotated net delay arcs are defined from the anchor driver.
You can generate the timing annotation files as a standalone step by using the
-write_annotation  option.
5. Applies the annotation files generated in the previous step.
You can apply the annotation files as a standalone step by using the
-apply_annotation  option.
If you want to run some of the steps of the mesh analysis flow, such as extraction or
SPICE simulation, using other tools, you can do so and run the rest of the steps of the flow
using the standalone options of the analyze_subcircuit  command, following the same
sequence.
The following example analyzes the clock mesh net named clk_mesh using the HSPICE
simulator. It customizes the simulation by using different files for the minimum and
maximum conditions of each scenario.
fc_shell> analyze_subcircuit -net clk_mesh \
   -driver_subckt_files max_spice_model \
   -spice_header_files header_file \
   -configuration { \
      {-scenario_name scenario1 \
         -max_driver_subckt_files max_file1 \
         -max_spice_header_files header_max1 \
         -min_driver_subckt_files min_file1 \
         -min_spice_header_files header_min1} \
      {-scenario_name scenario2 \
         -max_driver_subckt_files max_file2 \
         -max_spice_header_files header_max2 \
         -min_driver_subckt_files min_file2 \
         -min_spice_header_files header_min2}}
   -simulator hspice \
   -name clk_mesh_analysis
Performing Automated Tap Insertion and H-Tree Synthesis
To perform this task, you must
1. Specify the required settings by using the
set_regular_multisource_clock_tree_options  command as follows:
◦
The clock name by using the -clock  option
◦
The topology for the global clock tree by using the -topology htree_only  option
Fusion Compiler™ User Guide
W-2024.09-SP3
451

<!-- page 452 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
◦
The number of rows and columns of tap cells to insert by using the -tap_boxes 
option
◦
A list of library cells to use as tap drivers by using the -tap_lib_cells  option
The library cells you specify must be enabled for clock tree synthesis by using the
set_lib_cell_purpose -include cts  command.
◦
A list of library cells to use for synthesizing the global clock tree (H-tree) by using
the -htree_lib_cells  option
The library cells you specify must be enabled for clock tree synthesis by using the
set_lib_cell_purpose -include cts  command.
By default, the tool uses
◦
The net connected to the clock root to insert the tap drivers and build the clock
structure
You can specify a different net of the clock network by using the -net  option.
◦
The locations of the sinks to determine the boundary within which to insert the tap
cells
You can control this boundary by using the -tap_boundary  option. You can also
specify keepout areas within which tap cells should not be inserted by using the
-keepouts  option.
◦
The layers and routing rules specified by the clock tree synthesis settings to route
the H-tree
You can specify the layers and routing rules for the H-tree by using the
-htree_layers  and -htree_routing_rule  options.
You can report the options you specified by using the
report_regular_multisource_clock_tree_options  command, and remove them
by using the remove_regular_multisource_clock_tree_options  command.
2. (Optional) Enable flexible H-tree synthesis by setting the
cts.multisource.flexible_htree_synthesis  application option to true.
When you enable this feature, the tool identifies the best count, configuration, and
placement of tap drivers for minimum clock tree insertion delay.
To specify that the tool derives a symmetric configuration of tap drivers, set the
cts.multisource.tap_selection  application option to symmetric. The default
is user, and by default the tool uses the configuration specified by the -tap_boxes 
option of the set_regular_multisource_clock_tree_options  command for the tap
drivers.
Fusion Compiler™ User Guide
W-2024.09-SP3
452

<!-- page 453 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
3. Insert the tap drivers and build the H-tree by using the
synthesize_regular_multisource_clock_trees  command, which consists of the
following two stages:
◦
tap_synthesis, during which the tool inserts the tap drivers
◦
htree_synthesis, during which the tool builds the H-tree that drives the tap drivers
By default, the tool performs both stages. You can perform only one of these stages by
using the -to  or -from  option.
The following example script inserts tap drivers in four columns and two rows and builds
the H-tree:
## Include only tap driver and H-tree library cell for CTS
set cts_references [get_lib_cells -filter valid_purposes=~*cts*]
set_lib_cell_purpose -exclude cts [get_lib_cells $cts_references]
set_lib_cell_purpose -include cts { LIB1/BUF1 LIB1/BUF2}
 
## Set up and insert tap drivers and build H-tree
set_regular_multisource_clock_tree_options \
   -clock clk -topology htree_only -tap_boxes {4 2} \
   -tap_lib_cells [get_lib_cells */CKBUF*] \
   -htree_lib_cells [get_lib_cells */CKINV*] \
   -htree_layers "m9 m10" -htree_routing_rule "htree_ndr"
synthesize_regular_multisource_clock_trees
 
## Reapply CTS library cell list as required for the subsequent steps
set_lib_cell_purpose -include cts [get_lib_cells $cts_references]
Specifying Tap Assignment Options and Settings
Before you can perform automated tap assignment by using the
synthesize_multisource_clock_taps  command, you must perform the following steps:
1. Remove dont_touch, size_only, fixed, and locked  attributes setting on the clock
cells that are not required. These settings prevent the tool from merging or splitting
clock cells during tap assignment, if necessary.
2. Specify settings for automated tap assignment by using the
set_multisource_clock_tap_options  command.
You must specify
◦
The clock for tap assignment by using the -clock  option.
All the sinks reachable from the given clock are considered for redistribution.
◦
The tap drivers among which the sinks are redistributed by using the
-driver_objects  option.
Fusion Compiler™ User Guide
W-2024.09-SP3
453

<!-- page 454 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
◦
The number of taps that the sinks are redistributed among by using the -num_taps 
option.
Currently, the number of taps specified with this option must be equal to the number
of drivers specified with the -driver_objects  option.
To prevent the tool from merging specific clock tree cells, specify the instance names
using the -dont_merge_cells  option.
To report the settings you specify for automated tap assignment,
use the report_multisource_clock_tap_options  command. To
remove the settings you specify for automated tap assignment, use the
remove_multisource_clock_tap_options  command.
3. (Optional) Create multisource sink groups for tap assignment by using the
create_multisource_clock_sink_group  command.
Skew groups defined for the clock can be distributed among different taps. To retain the
objects of a skew group under the same tap, create a corresponding multisource sink
group.
Use the following commands to remove, report, or manipulate multisource sink groups:
◦
remove_multisource_clock_sink_groups
◦
report_multisource_clock_sink_groups
◦
get_multisource_clock_sink_groups
◦
add_to_multisource_clock_sink_group
◦
remove_from_multisource_clock_sink_group
4. (Optional) Specify name prefixes and suffixes to use when merging and splitting clock
cells during tap assignment by using the following application options:
◦
cts.multisource.subtree_merge_cell_name_prefix
◦
cts.multisource.subtree_merge_cell_name_suffix
◦
cts.multisource.subtree_split_cell_name_prefix
◦
cts.multisource.subtree_split_cell_name_suffix
◦
cts.multisource.subtree_split_net_name_prefix
◦
cts.multisource.subtree_split_net_name_suffix
Fusion Compiler™ User Guide
W-2024.09-SP3
454

<!-- page 455 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
Building the Local Clock Subtree Structures
In a structural multisource clock tree, the local subtrees are directly driven
by the clock mesh. You can synthesize these local subtrees by using the
synthesize_multisource_clock_subtrees  command.
Before you synthesize the local subtrees, you must
1. Build the global clock distribution structure.
2. Model the clock mesh net with a realistic annotated delay and transition values using
the set_annotated_delay  and set_annotated_transition  commands.
3. Remove dont_touch, size_only, fixed, and locked  attributes setting
on the clock cells that are not required. These settings prevent the
synthesize_multisource_clock_subtrees  command from merging or splitting clock
cells, if necessary.
4. Specify settings for local subtree synthesis by using the
set_multisource_clock_subtree_options  command.
You must specify
◦
The clock for synthesizing the subtrees by using the -clock  option.
◦
The drivers of the subtrees to be synthesized by using the -driver_objects 
option.
The clock specified with the -clock  option should pass through each drivers
specified with the -driver_objects  option.
Optionally you can
◦
Prevent the tool from merging specific clock tree cells by using the
-dont_merge_cells  option.
◦
Balance the levels of the local subtree by using the -balance_levels true  option
and specify a target number of levels, which applies to all sinks of the local subtree,
by using the -target_level  option.
Optionally, you can apply a different target number of levels
to specific sink pins and clock balance points by using the
set_multisource_clock_subtree_constraints  command with the -pins  and
-target_level  options.
◦
Specify a maximum total wire delay from any subtree driver to any of its sinks by
using the -max_total_wire_delay  option and the corner it applies to by using the
-corner  option.
Fusion Compiler™ User Guide
W-2024.09-SP3
455

<!-- page 456 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
◦
Enable the reordering of clock-gating cells by using the -enable_icg_reordering 
true  option.
When you enable this feature, the tool swaps the position of a clock-gating cell with
the buffer that is driving the clock-gating cell. Then, the buffer is gated by the clock-
gating cell, thereby reducing the dynamic power consumption.
To perform reordering, you must
▪
Enable scenarios used for structural multisource clock tree synthesis for
dynamic power optimization
▪
Annotate switching activity for the enable pins of the clock-gating cells
You can prevent specific clock-gating cells from being reordered by using the
set_multisource_clock_subtree_constraints  command with the -cells  and
-ignore_for_icg_reordering  options.
To report the settings you specified, use the
report_multisource_clock_subtree_options  command. To remove the settings
you specified, use the remove_multisource_clock_subtree_options  command.
5. (Optional) Enable multicorner optimization by setting the
cts.multisource.enable_multi_corner_support  application option to true. The
default is false.
By default, the tool uses the worst corner associated with the mode in which the
subtree options are defined. When you enable this feature, the tool considers all
corners associated with the mode in which the subtree options are defined.
6. (Optional) Ignore the maximum capacitance, maximum fanout, or both constraints of
the clock drivers by using the cts.multisource.ignore_drc_on_subtree_driver 
application option.
When you synthesize multisource clock subtrees, by default, the tool considers the
maximum transition, capacitance, and fanout constraints of the clock drivers you
specify. However, the clock drivers typically have relaxed or no maximum capacitance
or maximum fanout constraint, which can affect the multisource clock tree QoR.
The following example ignores both the maximum capacitance and maximum fanout
constraints of the clock drivers:
fc_shell> set_app_options \
  -name cts.multisource.ignore_drc_on_subtree_driver \
  -value "max_fanout max_capacitance"
7. (Optional) Enable fishbone routing for the subtree clock nets by using the
cts.multisource.subtree_routing_mode  application option.
Fusion Compiler™ User Guide
W-2024.09-SP3
456

<!-- page 457 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
fc_shell> set_app_options \
   -name cts.multisource.subtree_routing_mode -value fishbone
8. (Optional) Specify name prefixes and suffixes to use when merging and splitting clock
cells during local subtree synthesis by using the following application options:
◦
cts.multisource.subtree_merge_cell_name_prefix
◦
cts.multisource.subtree_merge_cell_name_suffix
◦
cts.multisource.subtree_split_cell_name_prefix
◦
cts.multisource.subtree_split_cell_name_suffix
◦
cts.multisource.subtree_split_net_name_prefix
◦
cts.multisource.subtree_split_net_name_suffix
When you run the synthesize_multisource_clock_subtrees  command the tool
performs the following steps:
1. Merges equivalent clock cells to remove any artificial boundaries between clusters of
sinks.
2. Optimizes the subtree by splitting, sizing, and relocating the clock cells, and snaps the
first level of clock cells to the clock straps.
3. Routes the clock nets.
By default, it global routes the nets. However, if you enable fishbone routing by using
the cts.multisource.subtree_routing_mode  application option, the tool creates a
mix of detail routed fishbone trunks and fingers, and global comb routes to connect the
net loads to the fishbone fingers, as shown in Figure 106.
You can control the fishbone routing by using the following application options:
◦
cts.routing.fishbone_max_tie_distance
◦
cts.routing.fishbone_max_sub_tie_distance
◦
cts.routing.fishbone_bias_threshold
◦
cts.routing.fishbone_bias_window
◦
cts.routing.fishbone_horizontal_bias_spacing
◦
cts.routing.fishbone_vertical_bias_spacing
4. Refines the clock trees by sizing and relocating cells based on the routing.
Fusion Compiler™ User Guide
W-2024.09-SP3
457

<!-- page 458 -->

Chapter 6: Clock Tree Synthesis
Implementing Multisource Clock Trees
Feedback
Figure 106
Detail Fishbone Routes and Global Comb Routes
Global comb route
Fishbone trunk
Fishbone finger
You can run specific steps of the synthesize_multisource_clock_subtrees  command
by using the -from  and -to  options and specifying merge, optimize, route_clock, or
refine.
Structural subtrees that you build by using the
synthesize_multisource_clock_subtrees  command are not changed or removed
when you subsequently run any clock tree synthesis command.
Performing Irregular Global Tree Synthesis
Automated global trees can only be created for symmetrically inserted tap drivers,
distributed evenly across the layout. This results in floorplan and global tree complexities
that require manual global tree insertion.
Irregular Global Tree Synthesis automatically constructs multilevel design rule check
(DRC) clean global trees to non-symmetric, unevenly inserted tap drivers without tight on-
chip variation (OCV) issues or common path requirements.
In irregular global tree synthesis, global trees are created using multilevel buffer trees in a
non-H-tree style, ensuring minimum latency for all tap drivers. You can use the global tree
style to construct a global tree for irregularly placed tap drivers at the block or even to build
a global distribution of clock to block inputs in top-level channels.
Fusion Compiler™ User Guide
W-2024.09-SP3
458

<!-- page 459 -->

Chapter 6: Clock Tree Synthesis
Analyzing the Clock Tree Results
Feedback
Analyzing the Clock Tree Results
After synthesizing the clock trees, analyze the clock tree results to verify that they meet
your requirements. Typically, the analysis process consists of the following tasks:
•
Analyzing the clock tree quality of results (QoR) (as described in Generating Clock
Tree QoR Reports)
•
Analyzing the clock tree timing (as described in Analyzing Clock Timing)
•
Verifying the placement of the clock instances, using the GUI (as described in
Analyzing Clock Trees in the GUI)
Generating Clock Tree QoR Reports
To generate clock tree QoR reports, use the report_clock_qor  command.
The report_clock_qor  command can generate the following types of reports:
•
Summary
By default, this command reports a summary of the clock tree QoR, which includes the
latency, skew, DRC violations, area, and buffer count.
•
Latency
To report the longest and shortest path for each clock, use the -type latency  option.
•
DRC violators
To report the maximum transition and capacitance constraint violators, use the -type 
drc_violators  option.
•
Robustness
To report the robustness of each sink, use the -type robustness  option. The
robustness of a sink is the ratio between its latency for the corner for which the report
is being generated and its latency for the corner specified by the -robustness_corner 
option. The mode use for both latency values is the mode for which the report is
being generated. When you use the-type robustness  option, you must specify a
corresponding robustness corner by using the -robustness_corner  option.
•
Clock-balance groups QoR
To report a clock QoR summary for each clock-balance group, use the -type 
balance_groups  option. It also reports the clock latency offset values specified with
the -offset_latencies  option of the create_clock_balance_group  command and
the actual latency offset values.
Fusion Compiler™ User Guide
W-2024.09-SP3
459

<!-- page 460 -->

Chapter 6: Clock Tree Synthesis
Analyzing the Clock Tree Results
Feedback
•
Local skew
To report the QoR summary and the worst local skew for each clock or skew group,
use the -type local_skew  option. It also reports the five largest and five smallest
local skew values and the corresponding endpoints.
•
Clock tree power
To report a summary of the leakage, internal, sink, net switching, dynamic,
and total power per clock per scenario, use the -type power  option. If the
power.clock_network_include_clock_sink_pin_power  application option is set to
off, the sink power is not reported.
When you use the -type  option, you can generate the output as a comma separated
values (CSV) file by using the -csv  option and specifying the output file name using the
-output  option.
The report_clock_qor  command can also generate the following types of histograms:
•
Latency histogram
To report the latency of each sink in a histogram format, use the -histogram_type 
latency  option.
•
Transition histogram
To report the transition time of each sink in a histogram format, use the
-histogram_type transition  option.
•
Capacitance histogram
To report the capacitance of each sink in a histogram format, use the
-histogram_type capacitance  option.
•
Local skew histogram
To report the local skew in a histogram, use the -histogram_type local_skew 
option.
•
Robustness histogram
To report the robustness of each sink, with respect to a robustness corner
specified by using the -robustness_corner  option, in a histogram format, use the
-histogram_type robustness  option.
•
Wire delay fraction histogram
To report the ratio between the wire delay and the total delay for each logic stage of the
clock tree in a histogram format, use the -histogram_type wire_delay_fraction 
option.
Fusion Compiler™ User Guide
W-2024.09-SP3
460

<!-- page 461 -->

Chapter 6: Clock Tree Synthesis
Analyzing the Clock Tree Results
Feedback
By default, the tool generates a report for all clock trees in all active modes and corners in
all active scenarios. You can limit the report to specific
•
Portions of a clock network by using the -from, -to, and -through  options
•
Clock trees by using the -clock  option
•
Skew groups by using the -skew_group  option
•
Modes by using the -mode  option
•
Corners by using the -corner  option
•
Scenarios by using the -scenario  option
If you use the -scenario  option, you cannot use the -mode  and -corner  options.
Reporting Clock Tree Power
To report the power of a clock tree, use the report_clock_power  command. By default,
it reports the power for all clock trees in all modes and corners of all active scenarios. To
report the power
•
Only for specific clocks, use the -clocks  option
•
Only for specific modes, use the -modes  option
•
Only for specific corners, use the -corners  option
•
Only for specific scenarios, use the -scenario  option
•
On a per-segment or per-subtree basis, use the -type per_segment  or -type 
per_subtree  option
◦
A segment is the clock buffer tree from one integrated-clock-gating (ICG) cell to the
next ICG cells or sinks in its fanout
For example, in the following figure, the buffer tree from the output of the ICG1 cell
to the inputs of the ICG2, ICG3, and ff2 cells is considered a segment.
◦
A subtree is a clock tree from an ICG cell all the way to the sinks in its fanout.
For example, in the following figure, the clock tree from the output of the ICG1 cell
to the inputs of the ff1, ff2, and ff3 cells is considered a subtree.
Fusion Compiler™ User Guide
W-2024.09-SP3
461

<!-- page 462 -->

Chapter 6: Clock Tree Synthesis
Analyzing the Clock Tree Results
Feedback
Figure 107
Segments and Subtrees of a Clock Tree
Creating Collections of Clock Network Pins
You can create a collection of the pins on a clock network by using the
get_clock_tree_pins  command. By default, this command returns all the pins on all the
clock networks of all scenarios.
You can limit the selection by using one of the following methods
•
Limit it to specific clock by using the -clocks  option.
•
Limit it to specific scenario, scenarios of modes, or scenarios of corners by using the
-scenarios, -modes, or -corners  option.
You can further limit the selection by
•
Considering only the clock paths that go from, through, and to specific pins by using
the -from, -through,  and -to  options.
•
Filtering the pins based on their attributes by using the -filter  option.
For more information about all the available options and all the supported pin attributes,
see the man page for the get_clock_tree_pins  command.
The following example creates a collection named clk1_icg_pins, which consists of the
pins of integrated-clock-gating cells that are on the clock network of the clock named clk1:
fc_shell> set clk1_icg_pin \
   [get_clock_tree_pins -filter is_on_ICG -clocks clk1]
Fusion Compiler™ User Guide
W-2024.09-SP3
462

<!-- page 463 -->

Chapter 6: Clock Tree Synthesis
Analyzing the Clock Tree Results
Feedback
Analyzing Clock Timing
The timing characteristics of the clock network are important in any high-performance
design. To obtain detailed information about the clock networks in the current block, use
the
report_clock_timing comandcomandsreport_clock_timingreport_clock_timing  command.
You must use the -type  option to specify the type of report to generate. The
report_clock_timing  command can generate the following types of reports:
•
Single-clock local skew
To generate a single-clock local skew report, use the -type skew  option.
•
Interclock skew
To generate an interclock skew report, use the -type interclock_skew  option.
•
Latency
To generate a latency report, use the -type latency  option.
•
Transition
To generate a transition time report, use the -type transition  option.
Analyzing Clock Trees in the GUI
The Fusion Compiler  GUI provides the Clock Tree Visual Mode to help you visualize
and analyze the clock trees in your design. In this mode, you can overlay the clock tree
information to the layout view, or view the clock tree structure in the schematic view.
For more information about analyzing clock tree information in the GUI, see the Using Map
and Visual Modes  topic in the Fusion Compiler  Graphical User Interface User Guide.
Fusion Compiler™ User Guide
W-2024.09-SP3
463
