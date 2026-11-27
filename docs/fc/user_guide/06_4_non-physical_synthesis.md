# 4 Non-Physical Synthesis


<!-- page 301 -->

Feedback
4
Non-Physical Synthesis
The Fusion Compiler  tool supports non-physical synthesis. This flow is similar to the
Design Compiler's (DC) non-topographical synthesis. It eliminates the need for physical
inputs such as technology files, LEF files, floorplans, or TLUPlus files during compilation.
This allows you to perform quick synthesis.
During compilation, the Fusion Compiler  tool performs logic-based optimizations like
ungrouping, constant propagation, RTL clock gate insertion, RTL multibit banking, high
fanout buffering, sizing, port isolation, MPN fixing, MV violation fixing, and so on. For
timing optimization, it uses a zero wire-load delay model. All non physical reporting
commands are supported with the Fusion Compiler  non physical flow.
Topics in this section include
•
Performing Non-Physical Synthesis
Performing Non-Physical Synthesis
To enable non-physical flow synthesis, you must set fc_shell  to non-physical mode using
the set_non_physical_mode  command. It is recommended to execute this as the first
command in the script. When the tool enters the non-physical mode, you cannot revert it to
the physical mode.
You can optimize the design in non-physical mode using the compile_logical  command.
The compile_logical  command maps the generic cells to library cells and performs logic
optimization. The compile_logical  command supports breakpoints at initial_map,
logic_opto, and initial_opto.
The following are major steps in the compile_fusion  flow:
•
Design mapping and minimum area logic optimization
•
Logic-based delay optimization
•
Logical DRC fixing and incremental delay optimization
Fusion Compiler™ User Guide
W-2024.09-SP3
301
