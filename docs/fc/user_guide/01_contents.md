# Contents


<!-- page 3 -->

Feedback
Contents
New in This Release . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .30
Related Products, Publications, and Trademarks . . . . . . . . . . . . . . . . . . . . . . . . . . .30
Conventions . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .30
Customer Support . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 31
Statement on Inclusivity and Diversity . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 32
1.
Working With the Fusion Compiler  Tool . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .33
Physical Synthesis Design Flow Overview . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 34
Non-Physical Synthesis Design Flow Overview . . . . . . . . . . . . . . . . . . . . . . . . . . . . 35
Formal Verification . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .36
Place and Route Design Flow Overview . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 37
Fusion Compiler  Concepts . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 39
Power Intent Concepts . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 40
UPF Flows . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 41
Multiple-Patterning Concepts . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 43
Mask Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 45
Working With the 3DIC Compiler User Interfaces . . . . . . . . . . . . . . . . . . . . . . . . . . 46
Starting the CLI . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .47
Exiting the Fusion Compiler  Tool . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 48
Entering fc_shell  Commands . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 48
Interrupting or Terminating Command Processing . . . . . . . . . . . . . . . . . . . . . . . 49
Getting Information About Commands . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 49
Displaying Command Help . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .49
Using Application Options . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .50
Using Variables . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 50
Viewing Man Pages . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 51
Using Tcl Scripts . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 52
Adding Changes to a Script With Checkpoints . . . . . . . . . . . . . . . . . . . . . . . . . . . . .53
Defining Checkpoints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 55
Configuring Checkpoints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .56
Defining Checkpoint Behaviors . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 56
3

<!-- page 4 -->

Contents
Feedback
Associating Checkpoints and Checkpoint Behaviors . . . . . . . . . . . . . . . . . .58
Querying Checkpoints and Checkpoint Behaviors . . . . . . . . . . . . . . . . . . . . . . . 62
Viewing Your Checkpoint History . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 63
Using Setup Files . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 64
Using the Command Log File . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .65
Enabling Multicore Processing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 65
Configuring Multithreading . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 66
Configuring Distributed Processing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 68
Reporting Multicore Configurations . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 69
Removing Multicore Configurations . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 69
Running Tasks in Parallel . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .70
Running Commands in Parallel on Your Local Host . . . . . . . . . . . . . . . . . . . . . 71
Running Commands in the Background . . . . . . . . . . . . . . . . . . . . . . . . . . . 71
Running Commands in Parallel . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 72
2.
Preparing the Design . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 74
Defining the Search Path . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 75
Setting Up Libraries . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .75
Working With Design Libraries . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 76
Setting Up Reference Libraries . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 77
Library Configuration . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .78
Restricting Library Cell Usage . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 79
Restricting the Target Libraries Used . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 80
Specifying Library Subset Restrictions . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .82
Using Pin Access Checker Utility . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 83
Analyzing Libraries . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 85
Introduction to Redundancies, Outliers, Equivalences, and Gaps in Library Cell
Families . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .86
Identifying Redundancies, Outliers, Equivalences, and Gaps in Library Cell
Families . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .91
Comparing Libraries . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 95
Reading the Design . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .100
Reading RTL Files in SystemVerilog, Verilog, or VHDL Format . . . . . . . . . . . .101
Reading Designs Using the -autoread Option . . . . . . . . . . . . . . . . . . . . . . . . . 102
Reading Designs Using the VCS Command-line Options . . . . . . . . . . . . . . . . 103
Reading Verilog Gate-Level Netlist Files . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 103
Reading Mixed Gate-Level Netlists and RTL Files . . . . . . . . . . . . . . . . . . . . . .104
4

<!-- page 5 -->

Contents
Feedback
Embedding Tcl Commands in RTL Code . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 104
Mitigating Design Mismatches . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 105
Importing the Floorplan Information . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 105
Reading DEF Files . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 106
Fixing Site Name Mismatches . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 108
Validating DEF Files . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .108
Physical Constraints Extracted From the DEF File . . . . . . . . . . . . . . . . . . 108
Using Automatic Floorplanning . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .112
Creating Constraints for Auto Floorplanning . . . . . . . . . . . . . . . . . . . . . . . 113
Setting Up Multivoltage Designs . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .115
Applying the Multivoltage Power Intent . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 116
Loading and Applying UPF Information . . . . . . . . . . . . . . . . . . . . . . . . . . . 116
Using Incomplete UPF Information . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 117
Specifying UPF Constraints for Physical-Only Cells . . . . . . . . . . . . . . . . . 118
Saving UPF Information . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .118
Preparing the Power Network . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 119
Creating Logical Power and Ground Connections . . . . . . . . . . . . . . . . . . .119
Creating Floating Logical Supply Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . .121
Defining Voltage Areas . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 122
Merging Voltage Area Shapes . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 123
Resolving Overlapping Voltage Areas . . . . . . . . . . . . . . . . . . . . . . . . . . . . 124
Modifying the Stacking Order . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .126
Defining Guard Bands . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 126
Defining Gas Stations . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 128
Querying Voltage Areas . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 128
Modifying Voltage Areas . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 129
Controlling Physical-Feedthrough Nets in Voltage Areas . . . . . . . . . . . . . 129
Removing Voltage Areas . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 132
Inserting Multivoltage Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .133
Inserting Level Shifters . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .133
Inserting Isolation Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 133
Associating Power Strategies With Existing Multivoltage Cells . . . . . . . . . 134
Controlling the Placement of Multivoltage Cells . . . . . . . . . . . . . . . . . . . . . . . .134
Enabling Improved Buffering for Multivoltage Nets . . . . . . . . . . . . . . . . . . . . . 134
Analyzing Multivoltage Information . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .134
Specifying Timing Constraints and Settings . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 135
Specifying Logical Design Rule Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 136
Specifying Clock Gating Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .137
Specifying Physical Constraints for Placement and Legalization . . . . . . . . . . . . . . 139
Defining Keepout Margins . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 139
5

<!-- page 6 -->

Contents
Feedback
Defining an Outer Keepout Margin . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 140
Defining an Inner Keepout Margin . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .141
Defining Area-Based Placement Blockages . . . . . . . . . . . . . . . . . . . . . . . . . . .141
Defining a Hard Placement Blockage . . . . . . . . . . . . . . . . . . . . . . . . . . . . 142
Defining a Hard Macro Placement Blockage . . . . . . . . . . . . . . . . . . . . . . . 143
Defining a Soft Placement Blockage . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 143
Defining a Partial Placement Blockage . . . . . . . . . . . . . . . . . . . . . . . . . . . 144
Define a Blockage of a Predefined Category . . . . . . . . . . . . . . . . . . . . . . .144
Defining Blockages That Exclude Registers . . . . . . . . . . . . . . . . . . . . . . . 145
Defining Blockages That Exclude Relative Placement Groups . . . . . . . . . 146
Defining Blockages That Allow Relative Placement Cells Only . . . . . . . . . 146
Defining Blockages That Allow Buffers Only . . . . . . . . . . . . . . . . . . . . . . . 146
Querying Placement Blockages . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 147
Removing Placement Blockages . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 147
Defining Placement Bounds . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 147
Defining Move Bounds . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .148
Defining Group Bounds . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 150
Querying Placement Bounds . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 150
Removing Placement Bounds . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 151
Defining Placement Attractions . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .151
Specifying Locations for Unmapped Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . 152
Defining Cell Spacing Constraints for Legalization . . . . . . . . . . . . . . . . . . . . . 153
Reporting Cell Spacing Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 155
Removing Cell Spacing Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 155
Specifying Placement Settings . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 155
Performing Placement With Inaccurate Constraints at Early Stages . . . . . . . . 156
Generating Automatic Group Bounds for Clock Gating Cells . . . . . . . . . . . . . .156
Controlling the Placement Density . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 157
Controlling Congestion-Driven Restructuring During Placement . . . . . . . . . . . 158
Reducing Congestion . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 158
Considering Wide Cell Density During Placement . . . . . . . . . . . . . . . . . . . . . . 159
Considering the Effects of Cell Pins During Placement . . . . . . . . . . . . . . . . . . 159
Considering the Congestion Effects Due to the Nondefault Routing Rules of
Clock Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .160
Considering the Effects of Clock Gating Cells of Sequential Arrays During
Placement . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 160
Considering Legalization Effects During Placement . . . . . . . . . . . . . . . . . . . . .160
Considering DFT Connections During Placement . . . . . . . . . . . . . . . . . . . . . . 161
Considering the Dynamic Power QoR During Placement . . . . . . . . . . . . . . . . 161
Performing IR-Drop-Aware Placement . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 161
Controlling IR-Drop-Aware Placement . . . . . . . . . . . . . . . . . . . . . . . . . . . . 162
6

<!-- page 7 -->

Contents
Feedback
Spreading Repeater Cells During Placement . . . . . . . . . . . . . . . . . . . . . . . . . .164
Specifying Legalization Settings . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 164
Minimizing Large Displacements During Legalization . . . . . . . . . . . . . . . . . . . 165
Optimizing Pin Access During Legalization . . . . . . . . . . . . . . . . . . . . . . . . . . . 165
Enabling Concurrent Legalize and Detail Rroute . . . . . . . . . . . . . . . . . . . . . . . 165
Enabling Advanced PG Net Checks . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .166
Enabling Advanced Legalization Algorithms . . . . . . . . . . . . . . . . . . . . . . . . . . 166
Setting Up for Variant-Aware Legalization . . . . . . . . . . . . . . . . . . . . . . . . . . . . 167
Defining Equivalent Cell Groups . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 169
Enabling Variant-Aware Legalization . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 169
Checking if Library Cells Are Legally Placeable . . . . . . . . . . . . . . . . . . . . . . . .170
Controlling the Optimization of Cells, Nets, Pins, and Ports . . . . . . . . . . . . . . . . . .171
Resolving Multiple References With the Uniquify Process . . . . . . . . . . . . . . . .171
Preserving Cells and Nets During Optimization . . . . . . . . . . . . . . . . . . . . . . . . 172
Restricting Optimization to Cell Sizing Only . . . . . . . . . . . . . . . . . . . . . . . . . . .174
Preserving Networks During Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . 174
Marking the Clock Networks . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .175
Disabling Design Rule Checking (DRC) . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .175
Preserving Pin Names During Sizing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 176
Preserving Ports of Existing Hierarchies . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 177
Isolating Input and Output Ports . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .177
Fixing Multiple-Port Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .179
Controlling the Addition of New Cells to Modules, Hierarchical Cells, and Voltage
Areas . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .180
Specifying a Cell Name Prefix for Optimization . . . . . . . . . . . . . . . . . . . . . . . . 181
Specifying Settings for Preroute Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . 182
Specifying Parasitic Estimation Settings for the Preroute Optimization . . . . . . 182
Enabling Global-Route-Layer-Based (GRLB) Preroute Optimization . . . . .182
Enabling Route-Driven Estimation (RDE) for Preroute Optimization . . . . . 183
Specifying Automatic Via Ladder Insertion Settings for Preroute
Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 183
Specifying Via Ladder Candidates for Library Pins . . . . . . . . . . . . . . . . . . 184
Assigning Nondefault Routing Rules to Critical Nets . . . . . . . . . . . . . . . . . . . . 185
Enabling Area Recovery in Regions of High Utilization . . . . . . . . . . . . . . . . . . 186
Enabling Advanced Logic Restructuring . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .186
Setting Up for Power-Related Features . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 187
Annotating the Switching Activity . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 188
Using RTL Switching Activity With a Name-Mapping File . . . . . . . . . . . . . 188
Scaling the Switching Activity . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 190
7

<!-- page 8 -->

Contents
Feedback
Specifying Switching Probability for Supply Nets . . . . . . . . . . . . . . . . . . . .191
Enabling Leakage Power Optimization for the compile_fusion Command . . . . 191
Reporting Leakage Power . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 192
Enabling Power Optimization for the clock_opt Command . . . . . . . . . . . . . . . 193
Performing Conventional Leakage-Power Optimization . . . . . . . . . . . . . . .194
Performing Dynamic-Power Optimization . . . . . . . . . . . . . . . . . . . . . . . . . 194
Performing Total-Power Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . .194
Improving Yield By Limiting the Percentage of Low-Threshold-Voltage (LVT)
Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 195
Updating Activity for Improved Power Optimization . . . . . . . . . . . . . . . . . . . . . 196
Enabling the Power Integrity Features . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 199
Setting Up for Dynamic Power Shaping . . . . . . . . . . . . . . . . . . . . . . . . . . 200
Setting Up for Voltage-Drop-Aware Placement . . . . . . . . . . . . . . . . . . . . . 201
Manually Enabling Dynamic Power Shaping and Voltage-Drop-Aware
Placement . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .201
Specifying the Routing Resources . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 202
Specifying the Global Layer Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 202
Reporting Global Layer Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .203
Removing Global Layer Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 204
Specifying Net-Specific Layer Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . . . 204
Removing Net-Specific Routing Layer Constraints . . . . . . . . . . . . . . . . . . 205
Specifying Clock-Tree Layer Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 205
Enabling Level-Based Clock Nondefault Routing Rule . . . . . . . . . . . . . . . . . . 208
Setting the Preferred Routing Direction for Layers . . . . . . . . . . . . . . . . . . . . . 209
Handling Design Data Using the Early Data Check Manager . . . . . . . . . . . . . . . . 210
Applying Mega-Switch Command Settings . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .211
Applying Required Settings for Advanced Technology Nodes . . . . . . . . . . . . . 211
Applying Required Settings for High Performance Cores . . . . . . . . . . . . . . . . 212
Applying Required Settings for Improving Specific QoR Metrics . . . . . . . . . . . 213
3.
Physical Synthesis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 215
Performing Unified Physical Synthesis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 215
Using the compile_fusion Command . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 216
Performing Prechecks . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .218
Generating Verification Checkpoints During Compilation . . . . . . . . . . . . . . . . .220
Controlling Mapping and Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 220
Ungrouping or Preserving Hierarchies During Optimization . . . . . . . . . . . . . . .221
Controlling Boundary Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 222
8

<!-- page 9 -->

Contents
Feedback
Controlling Datapath Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 225
Datapath Extraction . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 225
Datapath Implementation . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 227
Optimizing Datapaths . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 228
Controlling MUX Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .229
Selecting and Multiplexing Logic . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 230
Library Requirements . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 232
Controlling Sequential Mapping . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 233
Mapping Sequential Elements Exactly as Described in RTL . . . . . . . . . . . 235
Mapping of Scan Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .235
Mapping of Synchronous Reset or Preset Registers . . . . . . . . . . . . . . . . .236
Specifying Synchronous Input Types for Library Cell Pins . . . . . . . . . . . . 238
Controlling Sequential Output Inversion . . . . . . . . . . . . . . . . . . . . . . . . . . .238
Preventing Connections to Register QN Pins . . . . . . . . . . . . . . . . . . . . . . 239
Mapping of Synchronous Enable Logic to a MUX . . . . . . . . . . . . . . . . . . . 239
Identification of Shift Registers . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 240
Controlling Register Replication . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 241
Endpoint Aware Register Replication . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .242
Enabling Endpoint Aware Register Replication . . . . . . . . . . . . . . . . . . . . . 243
Controlling Register Merging . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 244
Selectively Removing or Preserving Constant and Unloaded Registers . . . . . 245
Reporting Cross-Probing Information for Optimized Registers . . . . . . . . . . . . .247
Controlling High-Fanout-Net Synthesis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 248
Performing Multibit Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 248
Performing Integrated Multibit-Register Optimization . . . . . . . . . . . . . . . . . . . .249
Creating a Multibit Register Bank From Specific Single-Bit Registers . . . . . . . 252
Specifying Naming Styles for Multibit Registers . . . . . . . . . . . . . . . . . . . . . . . .253
Reporting Multibit Registers . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 254
Identifying Why Multibit Banking Is Not Performed . . . . . . . . . . . . . . . . . . . . . 255
Improving the Banking Ratio . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 256
Viewing Multibit Components in the GUI . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 257
Mapping Combinational Multibit Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 257
Running Concurrent Clock and Data Optimization . . . . . . . . . . . . . . . . . . . . . . . . . 260
Useful Skew . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 260
Controlling Concurrent Clock and Data Optimization . . . . . . . . . . . . . . . . . . . .261
Controlling Clock Latencies, Path Groups, and Boundary Paths . . . . . . . . . . . 261
Reducing Dynamic Voltage Drop . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 262
Specifying Optimization Targets at the Preroute Stage . . . . . . . . . . . . . . . . . . 262
Transferring to Back End . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 263
Performing Test Insertion and Scan Synthesis . . . . . . . . . . . . . . . . . . . . . . . . . . . .263
9

<!-- page 10 -->

Contents
Feedback
Scan Synthesis Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 264
Minimizing Glitches on Asynchronous Set and Reset Lines of Scan
Registers . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 265
Specifying Settings for Performance, Power, and Area Improvement . . . . . . . . . . 266
Enabling High-Effort Timing Mode . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 266
Enabling Enhanced Delay Optimization to Improve Total Negative Slack . . . . 266
Enabling High-Effort Area Mode . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .266
Enabling the Embedded Area Optimization Flow . . . . . . . . . . . . . . . . . . . . . . .267
Performing Design Analysis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 267
Reporting Commands and Examples . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .267
Reporting Logic Levels in Batch Mode . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .272
Querying Specific Message IDs . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 274
Measuring Quality of Results . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 274
Comparing QoR Data . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 276
Setting Your Baseline Run . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 279
Changing the QoR Display Style . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 280
Sorting and Filtering the Data . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 281
Exploring the Detailed Comparison Data . . . . . . . . . . . . . . . . . . . . . . . . . .286
Comparing and Summarizing Logfiles . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 289
Generating Logsum Reports . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .296
Setting the Paths to Runs and Logfiles . . . . . . . . . . . . . . . . . . . . . . . . . . . 297
Naming Runs and Logfiles . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .298
Matching Custom Regular Expression Patterns . . . . . . . . . . . . . . . . . . . . 299
4.
Non-Physical Synthesis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 301
Performing Non-Physical Synthesis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 301
5.
Clock Gating . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 302
Introduction to Clock Gating . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 303
Naming Convention for Tool-Inserted Clock Gates . . . . . . . . . . . . . . . . . . . . . 305
Clock Gating in the Compile Log File . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 306
Clock-Gate Levels and Stages . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .307
Clock-Gating Prerequisite Conditions . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 309
Clock-Gating Enable Condition . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .309
Clock-Gating Setup Condition . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 310
Setting Up Clock Gating . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 310
Setting the Clock-Gating Style . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 311
10

<!-- page 11 -->

Contents
Feedback
Setting Clock-Gating Options . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 312
Enabling or Disabling Clock Gating on Design Objects . . . . . . . . . . . . . . . . . . 312
Clock-Gating Enable Source Selection . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 313
User-Driven Enable Exclusion . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 314
Report Clock Gating Options . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 316
Clock Gating Flows . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 318
Inserting Clock Gates in Multivoltage Designs . . . . . . . . . . . . . . . . . . . . . . . . .319
Inserting Clock Gates in an RTL Design . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 319
Replacing Clock Gates . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 320
Controlling Clock-Gate Latencies . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 320
Integrated Clock-Gate Latency Estimation . . . . . . . . . . . . . . . . . . . . . . . . . . . . 321
User-Specified Clock-Gate Latency . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 322
Controlling the Number of Clock-Gate Levels . . . . . . . . . . . . . . . . . . . . . . . . . . . . 326
Clock-Gate Multilevel Expansion . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 327
Clock-Gate Collapsing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 328
Controlling Tool-Inserted Clock-Gate Levels . . . . . . . . . . . . . . . . . . . . . . . . . . 328
Activity-Based Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 329
Merging Clock Gates . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .330
Setting Clock Gating Transformations . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 331
Setting Routing Rules for Clock Gates . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .332
Clock Gating and Multibit Registers . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 333
Fanin-Based Sequential Clock Gating . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 333
Setting Sequential Clock Gating Options . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 335
Reporting Sequential Clock Gates . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 336
Reporting Clock-Gating Results . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 336
Reporting Clock-Gate Enable Signals . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 339
Clock Gate Efficiency Reporting . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 339
Self-Gating Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 344
Self-Gating Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 346
Library Requirements for Self-Gating . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .347
Setting Up for Self-Gating . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 348
Setting Self-Gating Options . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 348
Controlling the Selection of Self-Gating Objects . . . . . . . . . . . . . . . . . . . . 349
Setting Global Self-Gating Options . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 349
Reporting and Querying Self-Gating Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . 350
Special Naming and Querying for DFT Wrapper Clock Gates . . . . . . . . . . . . . . . . 351
11

<!-- page 12 -->

Contents
Feedback
6.
Clock Tree Synthesis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 355
Prerequisites for Clock Tree Synthesis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .355
Defining the Clock Trees . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .356
Deriving the Clock Trees . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 357
Identifying the Clock Roots . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 357
Identifying the Clock Endpoints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 359
Defining Clock Tree Exceptions . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 362
Defining Sink Pins . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 362
Defining Insertion Delay Requirements . . . . . . . . . . . . . . . . . . . . . . . . . . . 363
Defining Ignore Pins . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .364
Ensuring Clock Tree Exceptions are Valid . . . . . . . . . . . . . . . . . . . . . . . . .365
Restricting Optimization on the Clock Network . . . . . . . . . . . . . . . . . . . . . . . . 366
Setting Don’t Touch Settings . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 366
Setting Size-Only Settings . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 367
Copying Clock Tree Exceptions Across Modes . . . . . . . . . . . . . . . . . . . . . . . . 367
Deriving Clock Tree Exceptions From Ideal Clock Latencies . . . . . . . . . . . . . .368
Handling Endpoints With Balancing Conflicts . . . . . . . . . . . . . . . . . . . . . . . . . 369
Verifying the Clock Trees . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 371
Setting Clock Tree Design Rule Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 373
Specifying the Clock Tree Synthesis Settings . . . . . . . . . . . . . . . . . . . . . . . . . . . . 374
Specifying the Clock Tree References . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 375
Deriving Clock Tree References for Preexisting Gates . . . . . . . . . . . . . . . 376
Restricting the Target Libraries Used . . . . . . . . . . . . . . . . . . . . . . . . . . . . .376
Setting Skew and Latency Targets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .377
Enabling Local Skew Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 377
Specifying the Primary Corner for Clock Tree Synthesis . . . . . . . . . . . . . . . . . 378
Preventing Specific Clocks From Being Synthesized . . . . . . . . . . . . . . . . . . . .378
Preserving Preexisting Clock Trees . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 378
Enabling Clock Tree Power Reduction Techniques . . . . . . . . . . . . . . . . . . . . . 378
Enabling Wire Length Aware Power-Driven Relocation . . . . . . . . . . . . . . . . . . 379
Reducing Electromigration . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 379
Handling Inaccurate Constraints During Clock Tree Synthesis . . . . . . . . . . . . 380
Defining Clock Cell Spacing Rules . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .381
Creating Skew Groups . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 382
Defining a Name Prefix for Clock Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 382
Using the Global Router During Initial Clock Tree Synthesis . . . . . . . . . . . . . . 383
Specifying Constraints for Clock Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 383
Constructing Faster Clock Tree to Specific Endpoints . . . . . . . . . . . . . . . . . . . 383
12

<!-- page 13 -->

Contents
Feedback
Improving Latency-Driven Clock-Gate Splitting . . . . . . . . . . . . . . . . . . . . . . . . 385
Improving the Repeater Levels in Clock Tree . . . . . . . . . . . . . . . . . . . . . . . . . 385
Reducing Signal Integrity Effects on Clock Nets . . . . . . . . . . . . . . . . . . . . . . . 385
Specifying Settings for Clock Latency Adjustments . . . . . . . . . . . . . . . . . . . . . 386
Timing Driven Sink Transition Target . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 387
Reporting the Clock Tree Settings . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 387
Pre-CTS Latency Bottleneck Reporting . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 387
Reporting Auto Exceptions and Summary Tables . . . . . . . . . . . . . . . . . . . . . . 388
Dynamic Clock Power Improvement for Structural Multisource Clock Tree
Synthesis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .389
Enabling Target Latency for Skew Groups and ICDB Improvement . . . . . . . . .389
Debugging and Usability Improvement Using the check_clock_trees Command
and CTS Log File . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 390
Clock Routing Improvement Using Intelligent Minimum Layer Handling of Clock
Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .391
Implementing Clock Trees and Performing Post-CTS Optimization . . . . . . . . . . . . 392
Performing Standalone Clock Trees Synthesis . . . . . . . . . . . . . . . . . . . . . . . . 393
Synthesizing, Optimizing, and Routing Clock Trees With the clock_opt
Command . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 394
Considering Voltage Drop Information During Clock Tree Synthesis . . . . .394
Using Nondefault Routing Rules for Critical Nets During Optimization . . . 395
Performing Concurrent Clock and Data Optimization During the clock_opt
Command . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 395
Controlling Multibit Optimization Performed During the clock_opt
Command . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 396
Performing Power or Area Recovery on the Clock Network . . . . . . . . . . . 396
Performing IR-Drop-Aware Placement During the clock_opt Command . . 397
Clock Power Recovery . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .398
Controlling Concurrent Clock and Data Optimization . . . . . . . . . . . . . . . . . . . .398
Limiting the Latency Adjustment Values . . . . . . . . . . . . . . . . . . . . . . . . . . 399
Excluding Boundary Paths . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .399
Excluding Specific Path Groups . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .400
Excluding Specific Scenarios . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 400
Excluding Specific Sinks . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 401
Controlling Timing Optimization Effort . . . . . . . . . . . . . . . . . . . . . . . . . . . . 401
Controlling Hold Time Optimization Effort . . . . . . . . . . . . . . . . . . . . . . . . . 401
Controlling the Adjustment of I/O Clock Latencies . . . . . . . . . . . . . . . . . . .402
Performing Dynamic-Voltage-Drop-Driven Concurrent Clock and Data
Optimization During the route_opt Command . . . . . . . . . . . . . . . . . . . . . . 402
Specifying Optimization Targets at the Preroute Stage . . . . . . . . . . . . . . . 403
Specifying Optimization Targets at the Postroute Stage . . . . . . . . . . . . . . 404
Enabling Buffer Removal at the Postroute Stage . . . . . . . . . . . . . . . . . . . 405
13

<!-- page 14 -->

Contents
Feedback
Reporting Concurrent Clock and Data Timing . . . . . . . . . . . . . . . . . . . . . . 406
Scaling CCD Offsets to New Scenarios for Reporting Timing . . . . . . . . . . 408
Skewing Latch and Discrete Clock Gates . . . . . . . . . . . . . . . . . . . . . . . . . 408
Optimizing Power Using Data Path Aware CUS . . . . . . . . . . . . . . . . . . . . 408
Optimizing Timing Using Data Path Aware Clock Useful Skew . . . . . . . . . 409
Incremental Clock-Data Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . .410
Splitting Clock Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 410
Balancing Skew Between Different Clock Trees . . . . . . . . . . . . . . . . . . . . . . . 411
Defining the Interclock Delay Balancing Constraints . . . . . . . . . . . . . . . . . 412
Generating Interclock Delay Balancing Constraints Automatically . . . . . . .413
Running Interclock Delay Balancing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 413
Performing Global-Route-Based Optimization Using Machine Learning Data . 414
Routing Clock Trees . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 416
Inserting Via Ladders During Clock Tree Synthesis, Optimization, and Clock
Routing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 416
Marking Clocks as Propagated After Clock Tree Synthesis . . . . . . . . . . . . . . .417
Performing Postroute Clock Tree Optimization . . . . . . . . . . . . . . . . . . . . . . . . 417
Performing Voltage Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 418
Marking Clock Trees as Synthesized . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 419
Removing Clock Trees . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 420
Implementing Multisource Clock Trees . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .421
Introduction to Multisource Clock Trees Structures . . . . . . . . . . . . . . . . . . . . . 422
Implementing a Regular Multisource Clock Tree . . . . . . . . . . . . . . . . . . . . . . . 424
Implementing a Regular Multisource Clock Tree Using Integrated Tap
Assignment . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 425
Implementing a Regular Multisource Clock Tree With an H-Tree-Only Global
Clock Tree Structure . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .427
Implementing MSCTS Multiple H-Tree . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .428
Implementing Power Aware Flexible H-Tree . . . . . . . . . . . . . . . . . . . . . . . . . . 429
Implementing a Structural Multisource Clock Tree . . . . . . . . . . . . . . . . . . . . . .430
H-Tree Support in Physical Hierarchy Flat-First Section Designs . . . . . . . . . . 431
Implementing a Structural Multisource Clock Tree Using Integrated Subtree
Synthesis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .433
Improving the Correlation Between the SMSCTS and CCD . . . . . . . . . . . . . . 436
Inserting Clock Drivers . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 436
Inserting Clock Drivers for Designs With Multiple Levels of Physical
Hierarchy . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .439
Synthesizing the Global Clock Trees . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 439
Inserting Clock Drivers for Designs With Multiple Levels of Physical
Hierarchy . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .441
Creating Clock Straps . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .441
14

<!-- page 15 -->

Contents
Feedback
Routing to Clock Straps . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 445
Analyzing the Clock Mesh . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 449
Performing Automated Tap Insertion and H-Tree Synthesis . . . . . . . . . . . . . . 451
Specifying Tap Assignment Options and Settings . . . . . . . . . . . . . . . . . . . . . . 453
Building the Local Clock Subtree Structures . . . . . . . . . . . . . . . . . . . . . . . . . . 455
Performing Irregular Global Tree Synthesis . . . . . . . . . . . . . . . . . . . . . . . . . . . 458
Analyzing the Clock Tree Results . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .459
Generating Clock Tree QoR Reports . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 459
Reporting Clock Tree Power . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 461
Creating Collections of Clock Network Pins . . . . . . . . . . . . . . . . . . . . . . . . . . .462
Analyzing Clock Timing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 463
Analyzing Clock Trees in the GUI . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 463
7.
Routing and Postroute Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .464
Introduction to Zroute . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 465
Basic Zroute Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 467
Prerequisites for Routing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .468
Defining Vias . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 469
Reading Via Definitions from a LEF File . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 470
Creating a Via Definition . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .470
Defining Simple Vias . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 470
Defining Custom Vias . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .471
Inserting Via Ladders . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 472
Defining Via Ladder Rules . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 473
Generating Via Ladder Rules for Electromigration Via Ladders . . . . . . . . . . . .475
Generating Via Ladder Rules for Performance Via Ladders . . . . . . . . . . . . . . 477
Via Ladder Rule Files . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .479
Via Ladder Association File . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 479
Constraint-Based Via Ladder Insertion . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .480
Defining Via Ladder Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .481
Defining Global Via Ladder Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . .481
Defining Instance-Specific Via Ladder Constraints . . . . . . . . . . . . . . . . . . 482
Inserting Via Ladders . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 483
Protecting Via Ladders . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 485
Verifying Via Ladders . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 486
Updating Via Ladders . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 487
Manual Via Ladder Insertion . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .489
15

<!-- page 16 -->

Contents
Feedback
Querying Via Ladders . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .490
Removing Via Ladders . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 490
Checking Routability . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 490
Routing Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .496
Defining Routing Blockages . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 498
Reserving Space for Top-Level Routing . . . . . . . . . . . . . . . . . . . . . . . . . . 500
Querying Routing Blockages . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 500
Removing Routing Blockages . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 500
Defining Routing Guides . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .501
Using Routing Guides to Control the Routing Direction . . . . . . . . . . . . . . .502
Using Routing Guides to Limit Edges in the Nonpreferred Direction . . . . . 503
Using Routing Guides to Control the Routing Density . . . . . . . . . . . . . . . .504
Using Routing Guides to Prioritize Routing Regions . . . . . . . . . . . . . . . . . 504
Using Routing Guides to Encourage River Routing . . . . . . . . . . . . . . . . . .505
Querying Routing Guides . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .506
Removing Routing Guides . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 506
Deriving Routing Guides . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .506
Deriving Pin Access Routing Guides . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 507
Deriving Metal Cut Routing Guides . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 508
Controlling Routing Around the Block Boundary . . . . . . . . . . . . . . . . . . . . . . . 508
Inserting Metal Shapes in the Preferred Direction . . . . . . . . . . . . . . . . . . . 509
Inserting Routing Guides Along the Nonpreferred-Direction Edges . . . . . .513
Inserting Routing Blockages Along the Boundary Edges . . . . . . . . . . . . . .515
Removing Perimeter Constraint Objects . . . . . . . . . . . . . . . . . . . . . . . . . . 517
Routing Nets Within a Specific Region . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 517
Defining Routing Corridors . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .518
Assigning Nets to a Routing Corridor . . . . . . . . . . . . . . . . . . . . . . . . . . . . 519
Verifying Routing Corridors . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 520
Modifying Routing Corridors . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .520
Reporting Routing Corridors . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 521
Removing Routing Corridors . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 521
Using Nondefault Routing Rules . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 521
Defining Nondefault Routing Rules . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 522
Assigning Nondefault Routing Rules to Nets . . . . . . . . . . . . . . . . . . . . . . .533
Controlling Off-Grid Routing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 537
Preventing Off-Grid Routing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .537
Discouraging Off-Grid Routing for Vias . . . . . . . . . . . . . . . . . . . . . . . . . . . 539
Routing Must-Join Pins . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .539
Controlling Pin Connections . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 541
Controlling Pin Tapering . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 544
Specifying the Tapering Method . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .545
16

<!-- page 17 -->

Contents
Feedback
Controlling the Tapering Width . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .546
Controlling Via Ladder Connections . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .546
Setting the Rerouting Mode . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 547
Routing Application Options . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 547
Routing Clock Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 548
Routing Critical Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 549
Routing Secondary Power and Ground Pins . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 550
Verifying the Secondary Power and Ground Pin Attributes . . . . . . . . . . . . . . . 550
Setting the Routing Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 551
Routing the Secondary Power and Ground Pins . . . . . . . . . . . . . . . . . . . . . . . 552
Routing Signal Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 553
Global Routing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 554
Global Routing During Design Planning . . . . . . . . . . . . . . . . . . . . . . . . . . 557
Timing-Driven Global Routing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 557
Crosstalk-Driven Global Routing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 559
Incremental Global Routing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 559
Track Assignment . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 559
Detail Routing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 561
Routing Signal Nets by Using Automatic Routing . . . . . . . . . . . . . . . . . . . . . . 565
Shielding Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 567
Defining the Shielding Rules . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 568
Performing Preroute Shielding . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 569
Soft Shielding Rules During Signal Routing . . . . . . . . . . . . . . . . . . . . . . . . . . .572
Performing Postroute Shielding . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 573
Shielding Example . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 573
Performing Incremental Shielding . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .574
Reporting Shielding Information . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 574
Querying Shield Shapes . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 574
Reporting Shielding Statistics . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 575
Performing Shielding Checks . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 576
Performing Postroute Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 576
Performing Postroute Logic Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . .577
Performing Postroute Optimization Using the hyper_route_opt Command . . . 579
Fixing DRC Violations Caused by Pin Access Issues . . . . . . . . . . . . . . . . . . . 580
Analyzing and Fixing Signal Electromigration Violations . . . . . . . . . . . . . . . . . . . . 582
Loading the Signal Electromigration Constraints . . . . . . . . . . . . . . . . . . . . . . . 583
Analyzing Signal Electromigration . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 583
Fixing Signal Electromigration Violations . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 585
17

<!-- page 18 -->

Contents
Feedback
Performing ECO Routing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 586
Routing Nets in the GUI . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 588
Modifying Routed Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 589
Cleaning Up Routed Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 591
Analyzing the Routing Results . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 592
Generating a Congestion Report . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 592
Generating a Congestion Map . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 594
Performing Design Rule Checking Using Zroute . . . . . . . . . . . . . . . . . . . . . . . 597
Performing Signoff Design Rule Checking . . . . . . . . . . . . . . . . . . . . . . . . . . . . 600
Performing Design Rule Checking in an External Tool . . . . . . . . . . . . . . . . . . 601
Performing Layout-Versus-Schematic Checking . . . . . . . . . . . . . . . . . . . . . . . 601
Reporting the Routing Results . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 604
Reporting the Wire Length . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 604
Using the DRC Query Commands . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 605
Saving Route Information . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 606
Deriving Mask Colors . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 606
Inserting and Removing Cut Metal Shapes . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 607
8.
Chip Finishing and Design for Manufacturing . . . . . . . . . . . . . . . . . . . . . . . . . .609
Inserting Tap Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .609
Using the create_tap_cells Command . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 610
Using the create_cell_array Command . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 614
Inserting Exterior Tap Walls . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 616
Inserting Interior Tap Walls . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .617
Inserting Tap Meshes . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 619
Inserting Dense Tap Arrays . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 620
Performing Boundary Cell Insertion . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 621
Specifying the Boundary Cell Insertion Requirements . . . . . . . . . . . . . . . . . . . 621
Specifying the Library Cells for Boundary Cell Insertion . . . . . . . . . . . . . . 622
Specifying Boundary Cell Placement Rules . . . . . . . . . . . . . . . . . . . . . . . .624
Specifying the Naming Convention for Boundary Cells . . . . . . . . . . . . . . . 625
Creating Routing Guides During Boundary Cell Insertion . . . . . . . . . . . . . 625
Creating Placement Blockages During Boundary Cell Insertion . . . . . . . . 626
Reporting the Boundary Cell Insertion Requirements . . . . . . . . . . . . . . . . . . . 626
Removing Boundary Cell Insertion Requirements . . . . . . . . . . . . . . . . . . . . . . 627
Inserting Boundary Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .627
Verifying the Boundary Cell Placement . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 627
18

<!-- page 19 -->

Contents
Feedback
Finding and Fixing Antenna Violations . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 628
Defining Antenna Rules . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 629
Calculating the Maximum Antenna Ratio . . . . . . . . . . . . . . . . . . . . . . . . . .629
Calculating the Antenna Ratio for a Pin . . . . . . . . . . . . . . . . . . . . . . . . . . .640
Specifying Antenna Properties . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 644
Analyzing and Fixing Antenna Violations . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 645
Inserting Diodes During Detail Routing . . . . . . . . . . . . . . . . . . . . . . . . . . . 647
Inserting Diodes After Detail Routing . . . . . . . . . . . . . . . . . . . . . . . . . . . . .648
Inserting Redundant Vias . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 649
Inserting Redundant Vias on Clock Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 650
Inserting Redundant Vias on Signal Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . 650
Viewing the Default Via Mapping Table . . . . . . . . . . . . . . . . . . . . . . . . . . . 651
Defining a Customized Via Mapping Table . . . . . . . . . . . . . . . . . . . . . . . . 653
Postroute Redundant Via Insertion . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 654
Concurrent Soft-Rule-Based Redundant Via Insertion . . . . . . . . . . . . . . . .655
Near 100 Percent Redundant Via Insertion . . . . . . . . . . . . . . . . . . . . . . . . 657
Preserving Timing During Redundant Via Insertion . . . . . . . . . . . . . . . . . . 658
Reporting Redundant Via Rates . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 658
Optimizing Wire Length and Via Count . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 660
Reducing Critical Areas . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .660
Performing Wire Spreading . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 661
Performing Wire Widening . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 662
Inserting Metal-Insulator-Metal Capacitors . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 663
Inserting Filler Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .664
Standard Filler Cell Insertion . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 665
Controlling Standard Filler Cell Insertion . . . . . . . . . . . . . . . . . . . . . . . . . . 667
Checking for Filler Cell DRC Violations . . . . . . . . . . . . . . . . . . . . . . . . . . . 670
Fixing Remaining Mask Design Rule Violations . . . . . . . . . . . . . . . . . . . . 671
Abutting Standard Cells With Specific Filler Cells . . . . . . . . . . . . . . . . . . . 683
Threshold-Voltage-Based Filler Cell Insertion . . . . . . . . . . . . . . . . . . . . . . . . . 685
Controlling Threshold-Voltage-Based Filler Cell Insertion . . . . . . . . . . . . . 686
Removing the Threshold-Voltage Filler Cell Information . . . . . . . . . . . . . . 687
Removing Filler Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 687
Inserting Metal Fill . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .687
9.
IC Validator In-Design . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 688
Preparing to Run IC Validator In-Design Commands . . . . . . . . . . . . . . . . . . . . . . . 689
Setting Up the IC Validator Environment . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 689
19

<!-- page 20 -->

Contents
Feedback
Enabling IC Validator Multicore Processing . . . . . . . . . . . . . . . . . . . . . . . . . . . 689
Running IC Validator on Specific Hosts . . . . . . . . . . . . . . . . . . . . . . . . . . . 690
Running IC Validator Using a Job Scheduler . . . . . . . . . . . . . . . . . . . . . . .691
Running IC Validator Using Hybrid Multicore Processing . . . . . . . . . . . . . 692
Defining the Layer Mapping for IC Validator In-Design Commands . . . . . . . . . 692
Performing Signoff Design Rule Checking . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 693
Running the signoff_check_drc Command . . . . . . . . . . . . . . . . . . . . . . . . . . . .693
Setting Options for Signoff Design Rule Checking . . . . . . . . . . . . . . . . . . 695
Reading Blocks for Signoff Design Rule Checking . . . . . . . . . . . . . . . . . . 697
Signoff Design Rule Checking . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 698
Signoff DRC Results Files . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 700
Viewing the Violations in an ICV Heat Map . . . . . . . . . . . . . . . . . . . . . . . . . . . 701
Configuring an ICV Heat Map . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 704
Highlighting Violations From the Error Browser Onto an ICV Heat Map . . 710
Automatically Fixing Signoff DRC Violations . . . . . . . . . . . . . . . . . . . . . . . . . . 712
Creating an Autofix Configuration File . . . . . . . . . . . . . . . . . . . . . . . . . . . . 712
Setting Options for Signoff DRC Fixing . . . . . . . . . . . . . . . . . . . . . . . . . . . 713
Running the signoff_fix_drc Command . . . . . . . . . . . . . . . . . . . . . . . . . . . 715
Automatically Fixing Double-Patterning Odd-Cycle Violations . . . . . . . . . .719
Summary Report for Automatic Design Rule Fixing . . . . . . . . . . . . . . . . . 719
Checking Signoff Design Rules Interactively in the GUI . . . . . . . . . . . . . . . . . 721
Displaying Objects for Design Rule Checking . . . . . . . . . . . . . . . . . . . . . . 722
DRC Toolbar . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .723
Setting Options for Interactive Design Rule Checking . . . . . . . . . . . . . . . .726
Improving Instance Voltage Drop by Augmenting the Power Grid . . . . . . . . . . . . . 728
Standard Power Grid Augmentation . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .729
Setting Options for Power Grid Augmentation . . . . . . . . . . . . . . . . . . . . . .731
Timing-Driven Power Grid Augmentation . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 732
Guided Power Grid Augmentation . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 734
Removing PG Augmentation Shapes . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .735
ECO-Aware Removal of PG Augmentation Shapes . . . . . . . . . . . . . . . . . . . . .735
Performing Timing-Aware Trim PG Augmentation . . . . . . . . . . . . . . . . . . . . . . 736
PG Augmentation Advanced User Mode for Improved Ease of Use . . . . . . . . 737
Inserting Metal Fill With IC Validator In-Design . . . . . . . . . . . . . . . . . . . . . . . . . . . 739
Setting Options for Signoff Metal Fill Insertion . . . . . . . . . . . . . . . . . . . . . . . . .740
Performing Metal Fill Insertion . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 743
Pattern-Based Metal Fill Insertion . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 743
Track-Based Metal Fill Insertion . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .748
Using an IC Validator Parameter File . . . . . . . . . . . . . . . . . . . . . . . . . . . . .751
Typical Critical Dimension Metal Fill Insertion . . . . . . . . . . . . . . . . . . . . . . 756
Timing-Driven Metal Fill Insertion . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .756
20

<!-- page 21 -->

Contents
Feedback
Incremental Metal Fill Insertion . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 761
Foundry Fill and Track Fill Combined for Different Flows of Foundry . . . . 763
Signoff Metal Fill Result Files . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .764
Querying Metal Fill . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 764
Viewing Metal Fill in the GUI . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 765
Reporting the Metal Density . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .766
Viewing Density Heat Maps in the GUI . . . . . . . . . . . . . . . . . . . . . . . . . . . 769
Removing Metal Fill . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 771
Removing Metal Fill With the IC Validator Tool . . . . . . . . . . . . . . . . . . . . . 772
ECO-Aware Removal of Track Based Metal Fill Shapes . . . . . . . . . . . . . .773
Modifying Metal Fill . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .773
Performing Real Metal Fill Extraction . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .773
Automatically Fixing Isolated Vias . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 774
Setting Options for Fixing Isolated Vias . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 774
Running the signoff_fix_isolated_via Command . . . . . . . . . . . . . . . . . . . . . . . .775
Checking for Isolated Vias . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 775
Checking and Fixing Isolated Vias . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .776
10.
Routing Using Custom Router . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .778
Using Custom Router in the Fusion Compiler  Tool . . . . . . . . . . . . . . . . . . . . . . . . .779
Before Using Custom Router . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 780
Defining Routing Constraints . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 781
Defining the Bus Routing Style . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 782
Creating Differential Groups . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 784
Inserting Shields on the Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 785
Defining the Net Priority . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 787
Defining Minimum Wire Lengths . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .787
Defining Matching Wire Lengths . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 790
Managing Constraint Groups . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 795
Using Custom Routing Application Options . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 796
Bus Routing Options . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .798
Corner Type . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 798
Intra-shield Placement . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 799
Pin-Trunk Offset . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 800
Trunk Splitting . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .800
Tapoffs . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 801
Track Adherence Options . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .801
Differential-Pair Options . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 802
21

<!-- page 22 -->

Contents
Feedback
Shielding Options . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 802
Single-Loop Matching . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 803
Balance Mode Option . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 804
Voltage Area Aware Routing in Custom Router . . . . . . . . . . . . . . . . . . . . . . . . 805
Routing With the Custom Router . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 806
Shielding the Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .807
Checking the Routing Results . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .807
Using a Hybrid Routing Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 807
Using a DDR Routing Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .808
11.
Physical Datapath With Relative Placement . . . . . . . . . . . . . . . . . . . . . . . . . . . .813
Introduction to Physical Datapath With Relative Placement . . . . . . . . . . . . . . . . . .813
Benefits of Relative Placement . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 814
Relative Placement Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .815
Creating Relative Placement Groups . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 815
Adding Objects to a Group . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 817
Adding Leaf Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 817
Specifying Orientations for Leaf Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . 818
Adding Hard Macro Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 818
Adding Relative Placement Groups . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 818
Creating Hierarchical Relative Placement Groups . . . . . . . . . . . . . . . . . . .819
Using Hierarchical Relative Placement for Straddling . . . . . . . . . . . . . . . . 820
Using Hierarchical Relative Placement for Compression . . . . . . . . . . . . . .822
Adding Blockages . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 823
Adding Cells Within a Predefined Relative Placement Area . . . . . . . . . . . . . . 824
Specifying Options for Relative Placement Groups . . . . . . . . . . . . . . . . . . . . . . . . 824
Anchoring Relative Placement Groups . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .825
Aligning Leaf Cells Within a Column . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 828
Aligning by the Left Edges . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .828
Aligning by the Right Edges . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 828
Aligning by Pin Location . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .829
Overriding the Alignment When Adding Objects . . . . . . . . . . . . . . . . . . . . 831
Controlling the Tiling Within Relative Placement Groups . . . . . . . . . . . . . . . . .832
Applying Compression to Groups With Straddling Leaf Cells . . . . . . . . . . 833
Specifying the Orientation of Relative Placement Groups . . . . . . . . . . . . . . . . 834
Specifying a Keepout Margin . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 836
Handling Fixed Cells During Relative Placement . . . . . . . . . . . . . . . . . . . . . . .836
22

<!-- page 23 -->

Contents
Feedback
Allowing Nonrelative Placement Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 837
Controlling the Optimization of Relative Placement Cells . . . . . . . . . . . . . . . . 837
Controlling Movement When Legalizing Relative Placement Groups . . . . . . . 838
Handling Tap Columns and Relative Placement Group Overlaps . . . . . . . . . . 838
Changing the Structures of Relative Placement Groups . . . . . . . . . . . . . . . . . . . . 839
Generating Relative Placement Groups for Clock Sinks . . . . . . . . . . . . . . . . . . . . 840
Performing Placement and Legalization of Relative Placement Groups . . . . . . . . .841
Relative Placement in a Design Containing Obstructions . . . . . . . . . . . . . . . . 841
Legalizing Relative Placement Groups in a Placed Design . . . . . . . . . . . . . . . 842
Creating New Relative Placement Groups in a Placed Design . . . . . . . . . . . . 843
Analyzing Relative Placement Groups . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 844
Checking Relative Placement Groups Before Placement . . . . . . . . . . . . . . . . 844
Analyzing the Placeability of a Relative Placement Group . . . . . . . . . . . . . . . .845
Reporting Relative Placement Constraint Violations . . . . . . . . . . . . . . . . . . . . 845
Querying Relative Placement Groups . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 846
Analyzing Relative Placement in the GUI . . . . . . . . . . . . . . . . . . . . . . . . . . . . 846
Saving Relative Placement Information . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 847
Summary of Relative Placement Commands . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 847
12.
Hierarchical Implementation . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 849
Performing Hierarchical Synthesis Using Abstracts . . . . . . . . . . . . . . . . . . . . . . . . 850
Partitioning and Planning the Full Chip Design . . . . . . . . . . . . . . . . . . . . . . . . 850
Hierarchical Synthesis Flow When Floorplans are not Available . . . . . . . . 851
Hierarchical Synthesis Flow When Floorplans are Available . . . . . . . . . . . 853
Synthesizing a Subblock . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 854
Synthesizing the Top-Level . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .855
Performing Hierarchical Synthesis Using ETMs . . . . . . . . . . . . . . . . . . . . . . . . . . . 856
Running the Hierarchical Synthesis Feasibility Analysis Flow Using ETMs . . . 857
Running the Hierarchical Synthesis Flow Using ETMs . . . . . . . . . . . . . . . . . . 859
Example Script of Hierarchical Synthesis Using ETMs . . . . . . . . . . . . . . . . . . 861
Performing Prechecks for Hierarchical Synthesis Flows . . . . . . . . . . . . . . . . . . . . 861
Providing Block-Level Test Models . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 861
Specifying Block-Level Power Intent . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .862
Overview of Abstract Views . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 863
Creating Abstract Views . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 865
23

<!-- page 24 -->

Contents
Feedback
Creating Abstracts With Power Information . . . . . . . . . . . . . . . . . . . . . . . . . . . 866
Creating Abstracts for Signal Electromigration Analysis . . . . . . . . . . . . . . . . . 867
Handling Multiple Levels of Physical Hierarchy . . . . . . . . . . . . . . . . . . . . . . . . 867
Creating Abstracts for Minimum Pulse Width Analysis . . . . . . . . . . . . . . . . . . 868
Reporting Abstract Inclusion Reasons . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 868
Making Changes to a Block After Creating an Abstract . . . . . . . . . . . . . . . . . . . . . 869
Creating a Frame View . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 870
Linking to Abstract Views at the Top-Level . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .870
Changing the Block From Abstract to Design View . . . . . . . . . . . . . . . . . . . . . . . . 871
Linking to Subblocks With Multiple Labels . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 872
Specifying the Editability of Blocks From the Top-Level . . . . . . . . . . . . . . . . . . . . . 873
Preparing for Top-Level Closure With Abstracts . . . . . . . . . . . . . . . . . . . . . . . . . . .874
Checking Designs With Abstracts for Top-Level-Closure Issues . . . . . . . . . . . . . . 875
Handling Design Data Using the Early Data Check Manager . . . . . . . . . . . . . 878
Prerequisites for Handling Early Design Data . . . . . . . . . . . . . . . . . . . . . . . . . 878
Early Data Checks, Policies, and Strategies . . . . . . . . . . . . . . . . . . . . . . . . . . 879
Setting the Policy for Early Data Checks . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 882
Reporting Early Data Check Records . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 883
Generating a Report of Early Data Check Records . . . . . . . . . . . . . . . . . . . . . 885
Performing Top-Level Closure With Abstract Views . . . . . . . . . . . . . . . . . . . . . . . . 886
Creating ETMs and ETM Cell Libraries . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 887
Creating ETMs and ETM Cell Libraries in the Fusion Compiler  Tool . . . . . . . . 888
Creating ETMs in the PrimeTime Tool . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 888
Creating ETM Cell Libraries in the Library Manager Tool . . . . . . . . . . . . . . . . 890
Linking to ETMs at the Top Level . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .891
Performing Top-Level Closure With ETMs . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 892
Transparent Hierarchy Optimization . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 892
Accessing Libraries Before Enabling Transparent Hierarchy Optimization . . . .894
Setting up Transparent Hierarchy Optimization . . . . . . . . . . . . . . . . . . . . . . . . 895
Performing THO During compile_fusion  final_place Stage . . . . . . . . . . . . . . . 895
Performing THO During compile_fusion  final_opto Stage . . . . . . . . . . . . . . . . 897
Rebudgeting After compile_fusion . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 897
Performing THO During route_opt or hyper_route_opt . . . . . . . . . . . . . . . . . . 898
13.
Thermal Analysis Using Kelvin . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 899
24

<!-- page 25 -->

Contents
Feedback
Supporting Flows in Kelvin . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 899
Basic Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .899
Design Block With Macro Model . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 900
Compact Model Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 902
Multicorner-Multimode Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 903
Displaying Maps in GUI . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 905
Reporting Thermal Results . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 906
14.
RedHawk and RedHawk-SC Fusion . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 908
Running Rail Analysis Using RedHawk-SC Fusion . . . . . . . . . . . . . . . . . . . . . . . . 909
An Overview for RedHawk Fusion and RedHawk-SC Fusion . . . . . . . . . . . . . . . . 911
RedHawk Fusion and RedHawk-SC Fusion Data Flow . . . . . . . . . . . . . . . . . . 913
RedHawk/RedHawk-SC Fusion Analysis Flow . . . . . . . . . . . . . . . . . . . . . . . . .914
Running RedHawk Fusion Commands in the Background . . . . . . . . . . . . . . . 915
Setting Up the Executables . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .916
Specifying RedHawk and RedHawk-SC Working Directories . . . . . . . . . . . . . . . . .916
Preparing Design and Input Data for Rail Analysis . . . . . . . . . . . . . . . . . . . . . . . . 918
Generating Rail Analysis Script Files . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 921
Supporting RedHawk-SC Customized Python Script Files . . . . . . . . . . . . . . . 922
Specifying Ideal Voltage Sources as Taps . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 927
Validating the Taps and Finding Invalid Taps . . . . . . . . . . . . . . . . . . . . . . . . . . 929
Tap Attributes . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 930
Finding Invalid Taps . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 930
Finding Substitute Locations for Invalid Taps . . . . . . . . . . . . . . . . . . . . . . 931
Removing Taps . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 932
Missing Via and Unconnected Pin Checking . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 932
Setting Checking Options . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 933
Checking Missing Vias and Unconnected Pins . . . . . . . . . . . . . . . . . . . . . . . . 934
Viewing Error Data . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 935
Fixing Missing Vias . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .936
Running Rail Analysis with Multiple Rail Scenarios . . . . . . . . . . . . . . . . . . . . . . . . 937
Specifying a Design Scenario for Rail Analysis . . . . . . . . . . . . . . . . . . . . . . . . 938
Creating and Specifying Rail Scenarios for Rail Analysis . . . . . . . . . . . . . . . . 938
Performing Voltage Drop Analysis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 941
Viewing Voltage Drop Analysis Results . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 943
Performing Sigma Analysis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .945
25

<!-- page 26 -->

Contents
Feedback
Performing PG Electromigration Analysis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .947
Viewing PG Electromigration Analysis Results . . . . . . . . . . . . . . . . . . . . . . . . 948
Displaying the PG Electromigration Map . . . . . . . . . . . . . . . . . . . . . . . . . . 948
Checking PG Electromigration Violations . . . . . . . . . . . . . . . . . . . . . . . . . 949
Performing Minimum Path Resistance Analysis . . . . . . . . . . . . . . . . . . . . . . . . . . . 951
Viewing Minimum Path Resistance Analysis Results . . . . . . . . . . . . . . . . . . . .952
Tracing Minimum Path Resistance Using the Mouse Tool . . . . . . . . . . . . . . . . 954
Performing Effective Resistance Analysis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .957
Performing Distributed RedHawk Fusion Rail Analysis . . . . . . . . . . . . . . . . . . . . . 958
Voltage Driven Power Switch Cell Sizing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 961
Working With Macro Models . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .963
Generating Macro Models . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 963
Creating Block Contexts . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 965
Performing Signoff Analysis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 967
Writing Analysis and Checking Reports . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 968
Displaying Block-Level Rail Results . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 972
Generating Instance-Based Analysis Reports . . . . . . . . . . . . . . . . . . . . . . . . . 972
Generating Geometry-Based Analysis Reports . . . . . . . . . . . . . . . . . . . . . . . . 974
Displaying Maps in the GUI . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 975
Displaying ECO Shapes in the GUI . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 981
Voltage Hotspot Analysis . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 982
Generating Hotspots . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .983
Reporting Hotspots . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 984
Removing Hotspots . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .986
Voltage Hotspot Analysis Examples . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .987
Querying Attributes . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 989
15.
ECO Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 991
Generic ECO Flow for Timing or Functional Changes . . . . . . . . . . . . . . . . . . . . . . 992
Freeze Silicon ECO Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 993
Signoff ECO Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 994
Incremental Signoff ECO Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 995
ECO Fusion Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 997
ECO Fusion Power Integrity Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .998
26

<!-- page 27 -->

Contents
Feedback
Resolving RTL Mismatches in Power and Signal Elevation . . . . . . . . . . . . . . . . . . 999
Manually Instantiating Spare Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1000
Automatically Adding Spare Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .1002
Adding Programmable Spare Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .1004
Making ECO Changes Using the eco_netlist Command . . . . . . . . . . . . . . . . . . . 1005
Making ECO Changes Using Netlist Editing Commands . . . . . . . . . . . . . . . . . . . 1006
Using ECO Scripts for Netlist Editing . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .1006
Resizing Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1006
Reverting Changes Made During Resizing . . . . . . . . . . . . . . . . . . . . . . . . . . 1007
Adding Buffers on Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .1007
Adding Buffers on Routed Nets . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1008
Specifying the Net Names, Buffers Types, and Their Locations . . . . . . . . . . 1008
Adding Buffers in a Specified Configuration . . . . . . . . . . . . . . . . . . . . . . 1009
Adding Buffers at Specified Locations . . . . . . . . . . . . . . . . . . . . . . . . . . . 1009
Adding Buffers at a Specified Interval . . . . . . . . . . . . . . . . . . . . . . . . . . . 1010
Adding Buffers at an Interval That is a Ratio of the Net Length . . . . . . . .1011
Adding Buffers on a Bus in a Specified Pattern . . . . . . . . . . . . . . . . . . . .1011
Controlling How Buffers are Added . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1014
Specifying Settings for Multivoltage Designs . . . . . . . . . . . . . . . . . . . . . . . . . 1014
Specifying Settings for the Freeze Silicon ECO Flow . . . . . . . . . . . . . . . . . . 1015
Optimizing the Fanout of a Net . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .1015
Reporting Available Sites for Placing ECO Cells . . . . . . . . . . . . . . . . . . . . . . . . . 1016
Identifying and Reverting Nonoptimal ECO Changes . . . . . . . . . . . . . . . . . . . . . .1016
Placing ECO Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .1017
Controlling Placement When Using the place_eco_cells Command . . . . . . . 1017
Controlling Legalization When Using the place_eco_cells Command . . . . . . 1019
Placing ECO Cells With Minimal Physical Impact (MPI) . . . . . . . . . . . . . . . . 1021
Placing and Mapping ECO Cells to Spare Cells . . . . . . . . . . . . . . . . . . . . . . . . . 1021
Specifying Mapping Rules for Programmable Spare Cells . . . . . . . . . . . . . . .1022
Mapping ECO Cells to Specific Spare Cells . . . . . . . . . . . . . . . . . . . . . . . . . 1022
Mapping ECO Cells to Logically Equivalent Spare Cells . . . . . . . . . . . . . . . . 1023
Updating Supply Nets for ECO Cells . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1023
Recording the Changes Made to a Layout . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .1024
Performing Prerequisite Check for Group Repeater Insertion and Placement . . . 1024
Adding a Group of Repeaters . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .1025
Defining a group of repeaters . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .1026
27

<!-- page 28 -->

Contents
Feedback
Grouping a list of repeaters . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1027
Setting Constraints for a Group of Repeaters . . . . . . . . . . . . . . . . . . . . . . . . 1027
Adding Voltage Area Aware Group Repeaters . . . . . . . . . . . . . . . . . . . . . . . .1027
Reporting the Constraints Assigned to a Group of a Repeaters . . . . . . . . . . 1028
Removing Constraints for a Group of Repeaters . . . . . . . . . . . . . . . . . . . . . . 1028
Placing Group Repeaters Before Routing . . . . . . . . . . . . . . . . . . . . . . . . . . . 1028
Performing On Route Placement of Repeaters . . . . . . . . . . . . . . . . . . . . . . . 1029
Placing Group Repeaters For Multibit Registers . . . . . . . . . . . . . . . . . . . . . . 1029
Specifying Locations for Repeater Groups . . . . . . . . . . . . . . . . . . . . . . . . . . .1030
Allowing Repeater Groups Over Macros . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1030
Specifying Cut Space and Cut Distance for Repeater Groups . . . . . . . . . . . .1031
Specifying Horizontal and Vertical Spacing for Repeater Groups . . . . . . . . . 1031
Specifying Library Cells as Repeaters . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1031
Avoiding Overlapping Repeaters With Existing Tap Cells . . . . . . . . . . . . . . . 1031
Avoiding Crosstalk During Group Repeater Insertion . . . . . . . . . . . . . . . . . . .1031
Previewing Repeater Groups . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1032
Unplacing the Repeaters . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1033
Removing Repeater Groups . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .1033
Querying Group Repeater . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .1033
Performing Auto Grouping Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1034
Performing Manual Grouping Flow . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .1034
Cell Input Mode . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1035
Swapping Variant Cell . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .1035
Setting Constraints of Variant Cell . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1036
Setting Application Option . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1036
Grouping Variant Cell . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1037
Running and Placing Group Repeaters . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1043
Troubleshooting . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . .1043
Fixing Multivoltage Violations . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1050
Fixing Buffers . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1051
Fixing Diodes . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1052
Glossary . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1054
28
