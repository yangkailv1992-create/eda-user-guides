# 16 Glossary


<!-- page 1054 -->

Feedback
16
Glossary
ABOR
Add Buffer On Route. Typically used as an Engineering Change Order operation
where the default buffering results are insufficient. Refers to adding buffers with
locations based on existing routing topology to avoid excessive disturbance to routing
during postroute optimization. Can also be used to buffer special higher priority paths
before the rest are done.
Active edge
The low-to-high or high-to-low transition of a clock signal that causes data to be
latched into a flip-flop.
ADC
Automatic Density Control
ADCe
Automatic density control value enhanced
Aggressor net
A net that causes undesirable crosstalk effects on another net (called the victim net)
due to parasitic cross-capacitance between the two nets.
AL
Advanced Legalizer
ANDR
Auto non-default-rules (NDR), non-default rules are created automatically by the tool
during preroute or global-route based optimization, for the purposes of improving
timing on a path or power on that net.
AO
The characteristic of a cell, circuit, or power domain that is on while a reference logic
is shut down. For example, a logic cell used for isolation or retention is an always-
Fusion Compiler™ User Guide
W-2024.09-SP3
1054

<!-- page 1055 -->

Chapter 16: Glossary
AOCV
Feedback
on cell. The cell must have separate power supply pins for operation during power-
down.
(always-on)
AOCV
Advanced on-chip variation, a technique to improve timing accuracy by applying
derates to cells to model process variation. Less pessimistic than traditional on-chip
variation, by using different derates based on cell type and path depth.
Arc
Short for timing arc. A representation of the timing relationship between two pins or
ports in a circuit.
ASR
Automatic Scenario Reduction, a technique used during optimization to improve timer
runtime by reducing the number of active scenarios.
Associated internal clocks
A set of one or more user-defined internal clocks in a clock network, each of which is
the root of a skew subdomain within its parent clock network.
ATE
Automated Test Equipment, industrial equipment used to test semiconductor devices
by applying input stimuli, observing the device response, and comparing it against the
expected response.
ATPG
Automated Test Pattern Generation, the generation of scan data sequences used for
scan testing, with the goal of achieving as much test coverage as possible using the
smallest possible number of patterns. The test patterns contain nonfunctional data
selected to detect faults on nets in the design.
Attribute
Represents properties of objects in the NDM database. Query the attributes of
objects using the get_attribute  command. Set attributes on objects using the
set_attribute  command. Filter collections of objects based on their attribute values
using the filter_collection  command or the get_* -filter  command for that
object class (for example, get_cells -filter  for cell objects).
BAP
Buffering-Aware Placement
Fusion Compiler™ User Guide
W-2024.09-SP3
1055

<!-- page 1056 -->

Chapter 16: Glossary
Behavioral view
Feedback
Behavioral view
The set of Verilog statements that describe the behavior of a design by using
sequential statements. These statements are similar in expressive capability to those
found in many other programming languages. See also the data flow view, sequential
statement, and structural view definitions.
BIST
Built-in self-test, design-for-test logic where both the scan data generation and the
scan data comparison logic are included in the design.
Bit-width
The width of a variable, signal, or expression in bits. For example, the bit-width of the
constant 5 is 3 bits.
BSD
Boundary Scan Design, which refers to test logic that implements IEEE Std 1149.1.
BTSR
Boundary Track Supply Reduction
Burn-in mode
A mode that continuously runs autonomous self-test. The scan and capture activity
stresses the tested logic and causes continuous power draw during self-test. Burn-in
operation can be configured to stop or continue if self-test fails.
Bubble register
The internal part of a retention register that is always supplied with power and retains
data during power-down; is constructed of higher-threshold transistors to minimize
leakage current. Also called the shadow register.
(bubble register)
CBT
create_buffer_tree, this command builds buffer trees for the specified driver pins or
nets.
cBuf
Post-route buffering engine
Fusion Compiler™ User Guide
W-2024.09-SP3
1056

<!-- page 1057 -->

Chapter 16: Glossary
CCD
Feedback
CCD
Concurrent Clock and Data Optimization. Refers to useful skew techniques applied
after clock tree synthesis to improve timing.
CDR
Core Data Register, an optional register in an IEEE 1500 implementation that can
be loaded with a value after loading a corresponding instruction into the wrapper
instruction register (WIR).
Cell
A component within an integrated circuit with known functional and timing
characteristics, which can be used as an element in building a larger circuit.
CGPL
Conjugate Gradient Placer (coarse placer engine)
CL
Classic Legalizer
CLO
Concurrent Legalization and Optimization
Clock
A periodic signal that latches data into sequential elements. You define a signal
to be a clock and specify its timing characteristics by using the create_clock  or
create_generated_clock  command.
Clock chain
A special scan chain segment associated with an on-chip clocking (OCC) controller
whose scanned-in values control the pulse sequence of a controlled clock.
Clock gating
A method of reducing power by shutting off clocks to circuits that are not being used.
Clock gating is typically done using integrated clock gating cells (ICGs).
Coarse-grain switching
A power-switching strategy that switches power on and off for a block as a whole,
with all the transistors in the block sharing a single power switch.
(coarse-grain switching)
Fusion Compiler™ User Guide
W-2024.09-SP3
1057

<!-- page 1058 -->

Chapter 16: Glossary
Codec
Feedback
Codec
The combination of the decompressor and compressor in a compressed scan
flow. A single design can have multiple codecs, but each codec consists of its own
decompressor/compressor pair.
Collection
A set of objects taken from the loaded design. For example, the set mylist
[get_clocks "CLK\*"]  command creates a collection of clocks and sets a variable
called mylist  to the collection. You can use commands such as remove_clock 
$mylist  that operate on the collection. Additionally, you can also generate
and operate on a collection within a single command, such as remove_clock 
[get_clocks "CLK\*"].
Compressed scan
A scan methodology that uses more scan chains (called compressed scan chains)
than scan-in/scan-out pairs. A decompressor decompresses the scan-in data to drive
the greater number of scan chains. A compressor compresses the scan chain data
to drive the lesser number of scan-outs. The combination of the decompressor and
compressor wrapped around the scan chains is called the codec.
Compressed scan chains
In a compressed scan flow, the scan chains that are driven by the decompressor and
drive the compressor. There are a greater number of compressed scan chains than
scan-in/scan-out pairs.
Compressor
In a compressed scan flow, the part of a codec that compresses the scan chain data to
drive the lesser number of scan-outs.
Core
A design block that is DFT-inserted and has CTL model information about the inserted
DFT structures. Cores are used in hierarchical scan synthesis flows.
Core wrapping
See wrapped core.
CPU time
The total CPU processing time for a task. This is in contrast to elapsed time, which
represents the actual amount of time that has elapsed during a task. When CPU time
exceeds elapsed time, multithreaded commands or engines benefit from speedup that
allows the work to be finished faster than if it were single threaded.
Fusion Compiler™ User Guide
W-2024.09-SP3
1058

<!-- page 1059 -->

Chapter 16: Glossary
Crowbar current
Feedback
Crowbar current
The current that flows from the power supply to the ground current through a PMOS-
NMOS stack during a logic transition, when both the PMOS and NMOS transistors
are conducting for a brief period of time.
(crowbar current)
CTL model
Core Test Language model, describes the characteristics of a DFT-inserted design in
STIL (IEEE Std 1450) format. This model includes information such as: DFT signals,
scan chains, test clocks and clock control, and test modes.
Current Design
The active design (the design being worked on). Most commands are specific to the
current design; they operate within the context of the current design. You specify the
current design with the current_design  command.
Current instance
The instance (hierarchical cell) in a design hierarchy on which instance-specific
commands operate by default. Set the current instance with the current_instance 
command, which works like the cd  command in Linux.
CUS
Compute Useful skew. Refer to the compute_useful_skew  command, or any useful
skew optimization done by the tool before clock trees are inserted. Contrast with CCD,
which uses helpful skew operations on a clock tree that has already been constructed.
DCDP
Direct Congestion Driven Placement
DCLS
Dual Core Lock Step
Decompressor
In a compressed scan flow, the part of a codec that decompresses the scan-in data to
drive the greater number of scan chains.
Design Constraints
A set of restrictions placed on the design to drive optimization goals like timing, power,
and area. Timing constraints use SDC format. Many other types of constraints exist to
Fusion Compiler™ User Guide
W-2024.09-SP3
1059

<!-- page 1060 -->

Chapter 16: Glossary
DFT
Feedback
drive engines like clock tree synthesis (max skew), placement (bounds), optimization
(low VT limits), and routing (non-default rules). Design constraints can be hard,
meaning that they must be met or they are reported as a violation. They can also
be soft, meaning that they are a best effort constraint to encourage the engine to do
something if possible.
DFT
Design-for-Test, pertains to logic that helps the testability of a design. It involves
incorporating specific design features and methodologies to ensure that the design can
be effectively tested for faults and defects. DFT techniques are used to improve the
ease and thoroughness of testing integrated circuits and systems.
DFTMAX scan compression
Scan compression implemented by the TestMAX DFT tool that uses combinational
codecs to yield high scan compression ratios.
DFTMAX Ultra scan compression
Scan compression implemented by DFTMAX Ultra compression that uses streaming
(sequential) codecs to yield very high scan compression ratios, even down to a single
scan-in/scan-out pair.
DFT partition
A DFT specification that allows the sequential cells in a design to be separated into
multiple independent partitions for the purpose of DFT insertion.
DMM
Design Mismatch Manager
DRC
Design Rule Check. A check or constraint used to ensure correct operation of the
integrated circuit. DRC might refer to several different things, including routing DRCs
that indicate violations in the routing topologies like shorts or different net spacing
rules, logical DRCs that indicate problems with the timing characteristics of the circuit
like maximum transition or capacitance value.
DRO
Dynamic Rule Ordering for Legalization
DTDP
Direct Timing Driven Placement
Fusion Compiler™ User Guide
W-2024.09-SP3
1060

<!-- page 1061 -->

Chapter 16: Glossary
Dynamic Power
Feedback
Dynamic Power
Dynamic power is the energy consumed by CMOS circuits during switching
(changing of logic states). It consists of two main components: switching power and
internal power.
(dynamic power)
Dynamic Voltage and Frequency Scaling
Dynamic voltage and frequency scaling is a speed-versus-power adjustment
technique based on changing the supply voltage and operating frequency during
operation to meet the current workload requirements. DVFS techniques are very
effective in reducing power, since lowering the voltage has a squared effect on active
power consumption. DVFS optimizes both the frequency and the voltage, it is one of
the only techniques that is highly effective on both dynamic and static power.
DVFS (Dynamic Voltage and Frequency Scaling)
DVFS
Electronic Design Automation
Electronic design automation is the process of using advanced software tools to
design integrated circuits.
EDA
EDC
Early Data Check
EDO
Enhanced Delay Optimization
eLPP
Enhanced Low Power Placement
Enable Level Shifter
A logic cell that performs both level-shifting and isolation functions, required where
power domains can operate at different voltages and can be powered down.
(enable level shifter)
Fusion Compiler™ User Guide
W-2024.09-SP3
1061

<!-- page 1062 -->

Chapter 16: Glossary
Endpoint
Feedback
Endpoint
The place in a design where a timing path ends. This is where data gets captured by a
clock edge or where the data must be available at a specific time. Every endpoint must
be either a register data input pin or an output port.
EPI
Enable Power Improvement
ERI
Enable Runtime Improvements. Refers to the enable_runtime_improvements 
command, which enables code changes for runtime improvement that will be on-by-
default in a future release.
EWI
Enable Wireopt Improvements. Refers to the enable_wireopt_improvements 
command, which enables wire optimization techniques like ANDR (auto-NDR) and
layer promotion to improve timing and power, mostly during global-route based
optimization in the clock_opt  command.
Extent
The set of cells in a design that belong to a power domain.
(extent)
EXTEST mode
Outward-facing test mode used to test logic external to (outside) a core, independent
of the logic inside the core. It uses the wrapper chain to drive scan-controllable values
at the output wrapper cells and capture the values at the input wrapper cells.
False path
A path that exists in a design that should not be analyzed for timing, such as a path
between two multiplexed blocks that are never enabled at the same time. A false path
is constrained using the set_false_path  SDC command.
Fanin
The cone of logic leads to a particular pin, port, net, or cell. Fanin means different
things in different contexts. A fanin on a timing path is all of the logic on that path
leading to a particular point. A fanin in a general timing context is all of the logic that
can be traced in the timing graph upstream of that point. A fanin in the logical context
is all of the logic that can be traced through the logical netlist connected to that point. A
fanin in the context of a net is all of the pins or ports directly driving that net.
Fusion Compiler™ User Guide
W-2024.09-SP3
1062

<!-- page 1063 -->

Chapter 16: Glossary
Fine-grain switching
Feedback
Fine-grain switching
A power-switching strategy that switches power on and off for individual library cells,
thereby allowing the power supply to each cell to be controlled individually.
(fine-grain switching)
Flip-flop
A memory element controlled by an edge-sensitive clock input. Typically, a flip-flop
has an input D, and output Q, a clock input, and possibly asynchronous set and clear
inputs. When the active edge occurs on the clock input, the value on the input D is
latched and then held constant at the output Q. The active edge can be either rising or
falling, depending on the type of flip-flop.
FLL
Find Legal Location
Footer switch
A power supply switch that connects the GND power supply to the GND supply pins
of the switchable cells on the chip.
(footer switch)
FSM
Finite state machine, a logic construct that moves through states (like navigating
elements in a flowchart diagram) to implement a certain logic behavior.
FTB
Feedthrough Buffering
FuSa
Functional Safety
Gate leakage
The current that flows between the gate and the source or drain of a transistor,
caused by quantum-effect tunneling of electrons through the thin gate insulator.
(gate leakage)
GDS
Graphic Design System
Fusion Compiler™ User Guide
W-2024.09-SP3
1063

<!-- page 1064 -->

Chapter 16: Glossary
Generated clock
Feedback
Generated clock
A clock signal that is generated internally by the integrated circuit itself; a clock that
does not come directly from an external source. An example of a generated clock is a
divide-by-2 clock generated from the system clock. You define a generated clock with
the create_generated_clockcommand.
Golden UPF
In the golden UPF flow or mode, the same original golden  UPF script file is used
throughout the synthesis, physical implementation, and verification flow. Typically,
this one same UPF file is referred to as the golden  UPF. A more common flow is the
UPF' or UPF prime flow, where the UPF file is modified across the flow with all the
changes that the implementation front end and back end tools include.
(golden UPF)
GRO
Global Route Optimization. Refers to global-route based optimization. See also GRE.
GROPTO
Global Route based Optimization in HFS
GUI
Graphical User Interface. A graphical interface for interacting with a software package.
In the context of the tool, the GUI is launched with the gui_start  command and
enables many features for interactive editing and seeing the layout, schematic, or other
views of the design.
HAB
Hold Area Budgeting
HAP
Hybrid (site-row) Aware Placement
hBuf
Hold Buffering Engine
HEA
High Effort Area
Fusion Compiler™ User Guide
W-2024.09-SP3
1064

<!-- page 1065 -->

Chapter 16: Glossary
Header switch
Feedback
Header switch
A power supply switch that connects the supply VDD of the chip to the VDD pins of
the switchable cells on the chip.
(header switch)
HEC
High Effort Congestion for set_qor_strategy  (SQS) mega switch
HET
High Effort Timing
HFNS
High Fanout Net Synthesis
Hierarchical DFT insertion
Refers to a flow that performs DFT insertion in a lower level block (known as a core),
then incorporates that block’s scan structures into a higher level.
This term pertains to how DFT insertion is performed in the tool flow. Do not confuse
this term with hierarchical testing, which pertains to how manufacturing test is run on
the ATE.
Hierarchical testing
Refers to the process of testing different hierarchy levels of the design independently.
Wrapped cores are often used to enable hierarchical testing.
This term pertains to how manufacturing test is run on the ATE. Do not confuse this
term with hierarchical DFT insertion, which pertains to how DFT insertion is performed.
Hold time
Hold time is the minimum amount of time that a signal on the data pin endpoint must
remain stable after the active edge of the clock. The hold time creates a minimum
delay requirement for paths leading to the data pin of the cell.
HPC
High Performance Core
HPWL
Half Perimeter Wire Length
Fusion Compiler™ User Guide
W-2024.09-SP3
1065

<!-- page 1066 -->

Chapter 16: Glossary
HRO
Feedback
HRO
hyper_route_opt. Also called as HROPT.
ICC2
IC Compiler II
ICG
Integrated Clock Gate. A clockgate with the latch mechanism built-in to the standard
cell.
ICV
The IC Validator product from Synopsys
Ideal net
Ideal net is a network of cells that are assigned for ideal timing conditions. The timer
does not compute arrival and transition times for these nets. Instead, ideal latency,
transition, and capacitance constraints are applied. Ideal nets are typically used to
model high-fanout nets before they are buffered, including very high-fanout data nets
early in the synthesis flow (like scan nets), and clock trees before running clock tree
synthesis, that is, latency, transition time, and capacitance are assigned a value of
zero. The set_ideal_net command can constraint a net as ideal.
Inout pin
An inout pin is a bidirectional pin of a cell that can function both as an input and an
output.
Input delay
A constraint that specifies the minimum or maximum amount of delay from a clock
edge to the arrival of a signal at a specified input port. Use the set_input_delay 
command to set the input delay on a pin or input port relative to a specified clock
signal.
Instance
An instance refers to a specific occurrence in a circuit of a reference (a library
component or design) loaded in memory. Each instance has a unique name. A design
can contain multiple instances where each instance points to the same reference but
has a unique name to distinguish it from other instances. An instance is also known as
a cell.
Fusion Compiler™ User Guide
W-2024.09-SP3
1066

<!-- page 1067 -->

Chapter 16: Glossary
Internal chains
Feedback
Internal chains
The scan chains inside a block (uncompressed or compressed), as opposed to other
kinds of chains, such as boundary scan chains or core-wrapping chains.
Internal clock
A scan clock, defined on an internal pin in the design, that is the root driver of a skew
subdomain. Internal clocks can be automatically determined by the tool at multi-input
gate outputs or specified manually at associated internal clock pins within the clock
network.
INTEST mode
Inward-facing test mode used to test logic internal to (inside) a core, independent of
the logic outside the core. It uses the wrapper chain to drive scan-controllable values
at the input wrapper cells and capture the resulting values at the output wrapper cells.
Internal power
Power consumed as a result of the short-circuit (crowbar) current through a PMOS-
NMOS stack during a logic transition; is a type of dynamic power.
(internal power)
Insulated well
Usually refers to the N-well inside a cell that has some physical insulation that
prevents physical abutment with its surrounding bias, allowing to be powered by a
supply which behaves differently than the supply that powers the abutted N-wells in
the physical area where the cell is going to be located.
(insulated well)
Inward-facing test mode
See INTEST mode.
Isolation cell
A logic cell that can isolate a power-down domain from a domain that is not powered
down. The cell operates as a buffer when the input and output sides of the cell are
both powered up, but provides a known, constant output signal when the input side is
powered down.
(isolation cell)
Fusion Compiler™ User Guide
W-2024.09-SP3
1067

<!-- page 1068 -->

Chapter 16: Glossary
LAP
Feedback
LAP
Latency Aware Placement
LDP
Latency Driven Placement
Leading edge
The first edge of a clock waveform definition. It is a rising edge for a return-to-zero
clock, and it is a falling edge for a return-to-one clock.
Leaf Cell
A fundamental unit of logic design. A leaf cell cannot be broken into smaller logic units.
Examples are NAND gates and inverters. For example, standard cells and macro cells
defined in a library are leaf cells. Contrast to a hierarchical cell.
LEE
Line End Extension
LEQ
Logic equivalency. Refers to checking done by any optimization engine that
transforms netlist logic through operations like sizing and remapping. Ensures that
the transformed cone of logic is logically equivalent to the same cone of logic before
transformation.
Level shifter
A circuit or library cell that converts signals from one voltage level to another to make
the signal compatible with the supply voltage of the power domain at the output.
(level shifter)
LFSR
Linear feedback shift register, a shift register whose next data word is a linear XOR
function of its current data word. The PRPG uses an LSFR to generate pseudorandom
data.
Library Compiler
A Synopsys tool used to create library databases for Fusion Compiler, PrimeTime,
Design Compiler, and other tools. Library Compiler reads the description of an ASIC
library from a text file in Liberty (.lib) format and compiles the description into a
database in .db format for synthesis and analysis.
Fusion Compiler™ User Guide
W-2024.09-SP3
1068

<!-- page 1069 -->

Chapter 16: Glossary
LSF
Feedback
LSF
Load Sharing Facility. A software package that handle scheduling and running jobs on
a compute cluster. Many such software packages exist, LSF is often used as a generic
term to refer to them.
MIB
Multiply Instantiated Block
MIM
Multiple Instantiated Modules
MISR
Multiple-input signature register, a recirculating shift register that XORs scan-captured
data values into the loop. After capturing all values, the MISR contains a signature
value for that test.
MLGR
Using Machine Learning technology to perform global route extraction
MSCTS
Multisource Clock Tree Synthesis, technique where a regular structure like an H-tree
or clock mesh is used to drive the initial parts of the clock tree. The tool supports two
main multisource CTS approaches such as structured multisource CTS (SMSCTS)
and regular multisource CTS (RMSCTS)
Multiple-Threshold CMOS
Multiple-Threshold CMOS is a feature of a process technology that supports
transistors having different threshold voltages. High-threshold transistors can be
used where leakage reduction is important, while low-threshold transistors are used
where switching speed is important.
MTCMOS (Multiple-Threshold CMOS)
MTCMOS
Multiplexer
An N:1 multiplexer is a combinational circuit that connects any one input line, out
of multiple N input lines, to the single output line based on its control input signal
or selection lines. Usually, for n selection lines, there are N = 2n  input lines. The
nomenclature N:1 denotes it has N input lines and one output line.
Fusion Compiler™ User Guide
W-2024.09-SP3
1069

<!-- page 1070 -->

Chapter 16: Glossary
Multivoltage
Feedback
MUX (Multiplexer)
MUX
Multivoltage
Multivoltage. Refers to a design technique where multiple power supplies are used
as a power reduction technique. It can be different voltage or some power supplies
that are fully switched off in certain conditions. Also, this refers to many techniques
used in the tool to enable the multivoltage design. Multivoltage design constraints are
written in a standard format called UPF.
MV
Multivoltage violation
Violations of multivoltage-related electrical rules of the design. This includes
violations of rules related to power strategies: isolation, level shifter, retention, and
repeater; violations of rules related with voltage thresholds in the design; violations
derived from Power State Table (PST) analysis, among others.
(multivoltage violation)
MUXEO
Mux Extraction and Optimization
N-type Metal Oxide Semiconductor
Is a type of transistor consisting of an N-type source and N-type drain separated
by a P-type channel. Applying a positive voltage on the gate induces an N-type
conducting channel between the source and drain.
NMOS (N-type Metal Oxide Semiconductor)
NMOS
NDM
New Data Model
NDR
Non-Default Routing Rule
Fusion Compiler™ User Guide
W-2024.09-SP3
1070

<!-- page 1071 -->

Chapter 16: Glossary
Netlist
Feedback
Netlist
A file in ASCII or binary format that describes a circuit schematic, the netlist contains
a list of circuit elements and interconnections in a design. Netlist transfer is the most
common way of moving design information from one design system or tool to another.
Non-Linear Delay Model
Is a highly accurate timing model derived from SPICE characterizations. Most cell
libraries use look-up table models to specify the delay and timing checks for the
various timing arcs of the cell. The table model is referred to as an NLDM and are
used for calculating the delay, output slew, or other timing checks. The table gives
the delay through the cell for various combinations of input transition time at the cell
input pin and total output capacitance at the cell output. An NDLM delay model is
represented in two-dimensional form, with two independent variables namely the
input transition time and the output load capacitance and the entries in the table
denote the delay.
NLDM (Non-Linear Delay Model)
NLDM
OBD
On By Default. A tool feature is on-by-default, so that there is no need to adjust an
application option or other setting to enable it.
OCC controller
On-chip clocking controller, a DFT design structure that controls a free-running on-chip
clocking source (such as a PLL output clock) in test mode.
Output delay
A constraint that specifies the minimum or maximum amount of delay from an output
port to the sequential element that captures data from the output port. This constraint
establishes the times at which signals must be available at the output port to meet the
setup and hold requirements of the sequential element. Use the set_output_delay 
command to set the output delay on a pin or output port relative to a specified clock
signal.
Outward-facing test mode
See EXTEST.
PAC
Pin Access Checker
Fusion Compiler™ User Guide
W-2024.09-SP3
1071

<!-- page 1072 -->

Chapter 16: Glossary
Pad cell
Feedback
Pad cell
A special cell at the chip boundaries that allows communication with other integrated
circuits outside the chip, as opposed to an internal core cell, which makes up the core
of an integrated circuit.
Parasitic Capacitance
Capacitance of a net due to the physical proximity between the net interconnections
and adjacent nets or the substrate; or due to charge storage effects of p-n junctions in
the net.
Parasitic Resistance
Resistance of an interconnection or net due to the finite conductivity of the interconnect
material.
PBPAC
Pattern Based Pin Access Checker
PG pin
A power or ground pin of a cell, as specified in the library definition of the cell.
(PG pin)
Pin
A part of a cell that provides input and output connections. Pins can be bidirectional.
The ports of a sub-design are pins within the parent design.
Pipelined scan data
A feature that inserts additional scan registers, called pipeline registers, at the scan-in
and scan-out ports of the design to accommodate long wires between the scan chain
input and the first flip-flop and between the last flip-flop and the scan chain output.
Pipeline registers inserted at the scan-in and scan-out ports are called head  and tail
pipeline registers, respectively.
Pipelined scan enable
A feature that adds a pipeline register to the scan-enable signal. It is used for transition
delay testing by making use of launch-on-extra-shift (LOES). This method of transition
delay testing requires additional circuitry to manipulate the scan-enable signals.
Fusion Compiler™ User Guide
W-2024.09-SP3
1072

<!-- page 1073 -->

Chapter 16: Glossary
PLL
Feedback
PLL
Phase-locked loop, an analog design block that creates a stable on-chip latency-
adjusted clock from a free-running (and possibly less stable) input clock.
P-type Metal Oxide Semiconductor
Is a type of transistor consisting of a P-type source and P-type drain separated by an
N-type channel. Applying a negative voltage on the gate induces a P-type conducting
channel between the source and drain.
PMOS (P-type Metal Oxide Semiconductor)
PMOS
Port
A signal declared in the interface list of an entity.
Port punching
The automatic creation of a power supply port by a synthesis or implementation tool,
which makes a power connection from one hierarchical level to the next.
(port punching)
Port state
A possible state of a power supply port. Each state has a name and an associated
condition. The condition can be either a single voltage value, a set of three voltage
values (minimum, nominal, and maximum), or the off  state. The state names are
used in power state tables.
(port state)
Post-DFT DRC
DRC checking run after DFT insertion, evaluates the implemented DFT functionality of
the design for correct operation.
power
The rate of energy usage, usually expressed in watts (joules per second) and
calculated as current (amps) multiplied by voltage drop (volts).
(power)
Fusion Compiler™ User Guide
W-2024.09-SP3
1073

<!-- page 1074 -->

Chapter 16: Glossary
Power domain
Feedback
Power domain
A group of elements in the design that share a common power supply distribution
network. The set of cells belonging to the power domain is called the extent of the
power domain. All of these cells share the same set of power supply rails. The level
of hierarchy where the power domain exists is called the scope of the power domain.
A power domain must have one primary supply net and one primary ground net, and
might optionally have additional supply nets, supply ports, and power switches.
(power domain)
Power domain boundary
Each design element, typically pins and ports, that is at the interface of two power
domains. Power strategies are usually defined and applied at power domain
boundaries.
(power domain boundary)
Power down
The process of shutting off the power to a part of the chip by turning off a power
switch.
(power down)
Power intent
Equivalent to the functional intent of a design, the power intent is specified in a UPF
file. The power intent specifies the power distribution architecture (power domains,
supply rails, and shutdown control), the power states of a design (through voltage
definitions and possible states of supplies according to the Power State Tables)
and the usage of power management cells such as the isolation cells, level shifters,
power switches, and retention registers.
(power intent)
Power State Table
A list of the allowed combinations of voltage values and states of the power switches,
for all power domains in the design.
PST (Power State Table)
Fusion Compiler™ User Guide
W-2024.09-SP3
1074

<!-- page 1075 -->

Chapter 16: Glossary
Power strategy
Feedback
PST
Power strategy
A rule specified by the user, that specifies where and how to apply isolation, level-
shifting, state retention, and buffering in the implementation of the power intent.
(power strategy)
Power switch
A transistor or transistor array that can switch the power on and off for a portion
of the chip, either at the VDD power supply (header switch) or at GND (footer
switch), thereby cutting off power to parts of the chip during periods of inactivity.
Conceptually, it is a device that turns on and turns off power for a supply net. A
switch has an input supply net, an output supply net that can be switched on or off,
and at least one input signal to control the switching. The switch can optionally have
multiple input control signals and one or more output acknowledge signals.
(power switch)
Pre-DFT DRC
DRC checking run before DFT insertion, evaluates the readiness of the design for
DFT insertion. Certain types of pre-DFT DRC violations will result in scan cells being
excluded from scan chains.
Primary supply
The supply net connections inferred for all instances in the power domain, unless
overridden.
(primary supply)
Procedure (Tcl)
A procedure in the Tcl language is defined by the proc command, and is the same as
what is called a function in most other programming languages.
Process, Voltage, and Temperature
To make chips to work in all the possible conditions after fabrication, they are
simulated at different process, voltage, and temperature conditions. These conditions
are called corners. All these three parameters directly affect the delay of the cell.
PVT (Process, Voltage, and Temperature)
Fusion Compiler™ User Guide
W-2024.09-SP3
1075

<!-- page 1076 -->

Chapter 16: Glossary
PRPG
Feedback
PVT
PRPG
Pseudo-random pattern generator, uses an LSFR and an XOR phase shifter to
generate a stream of pseudorandom data values that have the appearance of random
values, but are actually a function of a seed value.
RDE
Route Driven Estimation. An extraction engine to predict parasitics for a pre-routed
design.
Receiver supply
For a receiver that is the gate of a transistor, the supply connected to the source
or drain of that transistor. For a receiver that is the input to an inverter, the pair
of supplies connected to the source or drain of the transistor pair comprising the
inverter. For a receiver that is part of an active component, the primary supply of
the power domain to which that receiver belongs or, in some cases, the secondary
supply of the component if it has a secondary supply.
(receiver supply)
Reference
A library component or design that can be used as an element in building a larger
circuit. The structure of the reference might be a simple logic gate or a more complex
design (RAM core or CPU). A design can contain multiple occurrences of a reference;
each occurrence is an instance. See also instance.
Register Transfer Level
Is a high-level description of a digital circuit expressed in terms of the data transfers
between the registers and the logical operations performed on the data. The RTL
description is written in a hardware description language such as Verilog or VHDL.
RTL (Register Transfer Level)
RTL
Related supply net
Supply net that is associated to a signal port or pin. In the case of a lib-pin, the
association happens through the relations of signal pins and PG-pins of a lib-
cell. In UPF, hierarchical pins can also have a related supply, which happens
through the specification of UPF constraints (such as in power domain definitions,
Fusion Compiler™ User Guide
W-2024.09-SP3
1076

<!-- page 1077 -->

Chapter 16: Glossary
Related supply set
Feedback
set_port_attributes -driver_supply  command, or set_port_attributes 
receiver_supply  command).
(related supply net)
Related supply set
Supply set that is associated to a signal port or pin. In the case of a lib-pin, the
association happens through the relations of signal pins and PG-pins of a lib-
cell. In UPF, hierarchical pins can also have a related supply, which happens
through the specification of UPF constraints (such as in power domain definitions,
set_port_attributes -driver_supply  command, or set_port_attributes 
receiver_supply  command).
(related supply set)
Return-to-one clock
A clock whose value is normally high, with an active-low pulse during the clock period.
Return-to-zero clock
A clock whose value is normally low, with an active-high pulse during the clock period.
Retention register
A memory register that retains data during power-down periods by keeping the data
in a shadow register having an always-on power supply.
(retention register)
Reused supply net
A supply net that spans different domains and passes through a supply port.
(reused supply net)
Root cell
A cell defined as belonging to a power domain by the -elements  option of the
create_power_domain  command, or specified as the scope with the -scope  option
of the command.
(root cell)
Fusion Compiler™ User Guide
W-2024.09-SP3
1077

<!-- page 1078 -->

Chapter 16: Glossary
RSPF
Feedback
RSPF
Reduced Standard Parasitic Format, a format used to store circuit parasitic information
for back-annotation. This format is defined by Cadence Design Systems, Inc.
Scan cell
A sequential cell that has both functional and scan-shift modes of operation.
Scan compression
See compressed scan.
SCANDEF
A DEF file that uses a set of scan-specific constructs to describe how a design’s scan
chains can be reordered and repartitioned by a layout tool.
Scan group
A group of scan cells to be kept together in a scan chain.
SCO
Structural Congestion Optimization
Scope
The level of a design hierarchy where a power domain exists.
(scope)
Seed value
The initial value loaded into a PRPG. Different seed values result in different
pseudorandom value sequences.
Shadow register
The internal part of a retention register that is always supplied with power and retains
data during power-down. It is constructed using higher-threshold transistors to
minimize leakage current. Is also called the bubble register.
(shadow register)
Shadow wrapper
A “wrapper” around an untestable block or macrocell that allows surrounding logic
to be tested. Known values are forced at the outputs, and to improve coverage, the
Fusion Compiler™ User Guide
W-2024.09-SP3
1078

<!-- page 1079 -->

Chapter 16: Glossary
Shared well
Feedback
values at the inputs are captured. It can be easily inserted using automatic test point
insertion.
Shared well
Usually refers to the N-well inside a cell that is physically abutted with the N-well of
other cells in the surrounding region and shares electrical characteristics with them.
(shared well)
Shared codec I/O
A feature that allows the scan-in and scan-out connections of DFTMAX cores or
codecs to be shared to reduce scan I/O requirements.
Shift register
A sequence of sequential cells in the design whose functional operation is to shift
bits through the register like a scan chain. Shift registers only need their first (head)
element scan-replaced to be stitched into a scan chain.
Skew subdomain
Part of a parent clock network that is considered to have different clock skew
characteristics than the rest of the clock network. Lock-up latches are inserted
whenever a scan chain crosses a skew subdomain boundary. A skew subdomain is
driven by an internal clock  pin.
Slack
A value that represents the difference between the actual arrival time and the required
arrival time of data at the timing path endpoint. Slack values can be positive, negative,
or zero. A positive slack value represents the amount by which the delay of a path
can be increased without violating any timing constraints. A negative slack value
represents the amount by which the delay of a path must be reduced to meet its timing
constraints.
SPEF
Standard Parasitic Exchange Format, a format used to store circuit parasitic
information for back-annotation. This format is defined by Open Verilog International
(OVI).
SPF
STIL Protocol File, a file written out by DFT Compiler to describe DFT aspects of the
design, such as: test ports, test clocks, primary input constraints, scan chains, codecs,
and test modes. It is used by TestMAX ATPG (or other ATPG tool) for DRC and ATPG.
Fusion Compiler™ User Guide
W-2024.09-SP3
1079

<!-- page 1080 -->

Chapter 16: Glossary
SQS
Feedback
SQS
This set_qor_strategy  command is one of the mega switches in the tool for
changing many engine configurations simultaneously. This command allows you to
specify their primary design targets, whether that is timing, leakage power, total power,
area, or congestion.
Standard scan
A scan methodology in which there is a one-to-one relationship between each scan-
in/scan-out pair and each scan chain.
STIL
Standard Test Interface Language, documented in IEEE Std 1450, which is a language
used to describe the DFT capabilities of a design. It is a standard for simplifying the
number of test vector formats that automated test equipment (ATE) vendors and
computer-aided engineering (CAE) tool vendors must support.
Static power
The power consumed even when the circuit is not switching, consisting of reverse-
biased P-N junction leakage, sub-threshold leakage, and gate leakage.
(static power)
Sub-threshold leakage
The small amount of current that flows between the source and drain of a transistor
when the gate voltage is below what is considered the threshold voltage.
(sub-threshold leakage)
Supplemental UPF
In the golden UPF mode, a supplemental UPF file contains only the UPF changes
made by the tool during the implementation session, such as tool-derived power
intent and addition of power management cells. In the golden UPF flow, a
supplemental UPF is required as the original golden UPF script file that is used
throughout the synthesis, physical implementation and verification flow is used
without incorporating any changes to it.
(supplemental UPF)
Fusion Compiler™ User Guide
W-2024.09-SP3
1080

<!-- page 1081 -->

Chapter 16: Glossary
Supply net
Feedback
Supply net
An abstract representation of a power or ground net in the design, representing a
contiguous conductor that carries a supply voltage or ground connection.
(supply net)
Supply port
A power supply connection point between two adjacent levels of a design hierarchy.
A supply net that crosses from one level of the design hierarchy to the next passes
through a supply port.
(supply port)
Supply set
An abstract representation of a bundle of supply nets that is specific to a power
domain and that has a power and a ground function definition.
(supply set)
Supply set handle
An abstract supply set created for a power domain, which lets you synthesize a
design even before you create any supply sets, supply nets, or supply ports for the
domain.
(supply set handle)
Switch
A power switch; a device that turns on and turns off power for a supply net.
(switch)
Switching activity
The relative presence or absence of logic transitions occurring on nets over a period
of time, which affects the amount of dynamic power consumed during that period of
time.
(switching activity)
Fusion Compiler™ User Guide
W-2024.09-SP3
1081

<!-- page 1082 -->

Chapter 16: Glossary
Switching power
Feedback
Switching power
The power consumed as a result of charging and discharging the external capacitive
load on the output of a cell.
(switching power)
Switching Activity Interchange Format
A SAIF file is an ASCII file which captures the toggle rate of the signals in the design
and is used for analyzing the power consumption in the design. SAIF is developed by
Synopsys to facilitate the interchange of information between EDA simulation tools
and Synopsys power tools. SAIF file can be generated from the Value Change Dump
(VCD) file which is defined in the IEEE standard 1364-2001 to support the logging of
signal and direction. VCD files are generated by the EDA simulation tools.
SAIF (Switching Activity Interchange Format)
SAIF
Tcl
Tool Command Language. The tool shell is based on the standard scripting language
Tcl. Newer versions (U-2022.12-SP5 or later) of the tool also support Python shell to
communicate with the tool.
TCM
Test control module, a DFT design structure that selects the current test mode. The
input is a vector of test-mode selection signals that can have binary, one-hot, or user-
defined encodings. The output is a set of decoded one-hot enable signals, one for
each test mode encoding.
TDS
Timing Driven Structuring. Refers to logic restructuring steps in the optimization flow
that target improving timing.
TEP
Targeted Endpoint Optimization. An option with route_opt  to work only on a
subset of the endpoints in the design. You can specify this option by using the
set_route_opt_target_endpoints  command.
THO
Transparent Hierarchy Optimization
Fusion Compiler™ User Guide
W-2024.09-SP3
1082

<!-- page 1083 -->

Chapter 16: Glossary
Threshold Voltage
Feedback
Threshold Voltage
The gate-to-source voltage at which the transistor begins conducting between the
source and drain.
(threshold voltage)
Timing Path
A chain of logic through which data propagates. Data is launched by a clock edge at
a startpoint, propagated through combinational logic elements, and captured at an
endpoint by another clock edge. The startpoint of a timing path is an input port or clock
pin of a sequential element. The endpoint of a timing path is an output port or a data
pin of a sequential element.
TMCDR
Test-mode core data register, a special core data register (CDR) in an IEEE 1500
implementation that takes the place of traditional port-driven test-mode signals.
TNS
Total Negative Slack
tpLR
Total Power Logic Restructuring
TPO
Total Power Optimization
Trailing edge
The last edge of a clock waveform definition. It is a falling edge for a return-to-zero
clock, and it is a rising edge for a return-to-one clock.
Transition time
The amount of time it takes for a signal to change from low to high or from high to low.
Transparent
The state of a level sensitive latch while the gate input is asserted. During this time,
signals pass from input to output and the device operates like a buffer.
Type
In Verilog, the mechanism by which objects are restricted in the assigned values and
the operations that can be applied to them.
Fusion Compiler™ User Guide
W-2024.09-SP3
1083

<!-- page 1084 -->

Chapter 16: Glossary
UI
Feedback
UI
User Interface
Unified Power Format
Refers to a standard set of commands used to specify the low-power design intent
for electronic systems. Is an alternative name of the IEEE 1801™ Standard for
Design and Verification of Low-Power, Energy-Aware Electronic Systems.
UPF (Unified Power Format)
UPF
Unified Power Format prime
In the traditional UPF flow used in synthesis tools, the UPF' file refers to the UPF file
to which the save_upf  command writes out a full set of UPF commands reflecting
the changes made by the tool to the UPF power intent of the design. The file also
includes the UPF commands run during the tool session.
UPF' (Unified Power Format prime)
UPF'
UPS
Unified Physical Synthesis. This refers to the optimization flow in the compile_fusion 
command. UPS brings advanced physically aware optimization earlier into the
synthesis flow, and sophisticated logic restructuring techniques deeper into the place-
and-route flow.
VDD
A name typically given to a power supply net or pin having a positive voltage.
(VDD)
VHDL
VHSIC Hardware Description Language. This language is used to model the behavior
and structure of digital systems at multiple levels of abstraction, ranging from the
system level down to the logic gates.
Victim net
A net that receives crosstalk effects due to parasitic cross-capacitance by another net
(called the aggressor net).
Fusion Compiler™ User Guide
W-2024.09-SP3
1084

<!-- page 1085 -->

Chapter 16: Glossary
Virtual Clock
Feedback
Virtual Clock
A clock that exists on the chip but does not have a physical clock tree in this block.
Typically used for I/O constraints, for example, a path might be launched by this virtual
clock outside the block and come in one of its input ports. That input port's delay or
clock latency might be constrained using this virtual clock.
Voltage area
A physically contiguous area of the chip belonging to a single power domain and
using the same power supply distribution network.
(voltage area)
VSS
A name typically given to a ground-voltage supply net or pin.
(VSS)
Vt
The threshold voltage of a PMOS or NMOS transistor; the gate-to-source voltage at
which the transistor begins conducting between the source and drain. Standard cell
libraries typically have cells of multiple different Vt classes. Low Vt cells have a lower
threshold voltage which makes them faster but have higher leakage power. High
Vt cells have a higher threshold voltage which makes them slower but with better
(lower) leakage power.
(Vt)
Weighted capture groups
An OCC-based capture method that uses comparator logic to enable one capture
group in each pattern, based on user-specified probabilities.
WIR
Wrapper instruction register, a required register in an IEEE 1500 implementation that
controls what data register is selected for access.
WNS
Worst Negative Slack
Fusion Compiler™ User Guide
W-2024.09-SP3
1085

<!-- page 1086 -->

Chapter 16: Glossary
Worker Process
Feedback
Worker Process
In multithreaded jobs, one of a set of processes that performs distributed analysis
work. The worker processes are controlled by the manager processes.
Wrapped core
A core that has a wrapper chain along the I/O boundary of the design. Wrapped cores
are used to implement hierarchical testing capability, which allows different hierarchy
levels of the design to be tested independently.
Wrapper chain
A special scan chain in a core-wrapped design that consists of wrapper cells along the
I/O boundary of the design. It can operate in inward-facing or outward-facing modes
during testing to isolate the logic inside the core from logic outside the core.
ZRT
Zroute, which is the detailed router. Most of the router logfile messages use ZRT in the
message tag.
Fusion Compiler™ User Guide
W-2024.09-SP3
1086
