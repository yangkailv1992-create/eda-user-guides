# 2 Preparing the Design


<!-- page 74 -->

Feedback
2
Preparing the Design
The Fusion Compiler  tool uses a design library to store your design and its associated
library information. This topic describes how to create a design library and how to prepare
and save your design.
These steps are explained in the following topics:
•
Defining the Search Path
•
Setting Up Libraries
•
Using Pin Access Checker Utility
•
Analyzing Libraries
•
Reading the Design
•
Mitigating Design Mismatches
•
Importing the Floorplan Information
•
Setting Up Multivoltage Designs
•
Specifying Timing Constraints and Settings
•
Specifying Logical Design Rule Constraints
•
Specifying Clock Gating Constraints
•
Specifying Physical Constraints for Placement and Legalization
•
Specifying Placement Settings
•
Specifying Legalization Settings
•
Controlling the Optimization of Cells, Nets, Pins, and Ports
•
Specifying Settings for Preroute Optimization
•
Setting Up for Power-Related Features
•
Specifying the Routing Resources
Fusion Compiler™ User Guide
W-2024.09-SP3
74

<!-- page 75 -->

Chapter 2: Preparing the Design
Defining the Search Path
Feedback
•
Handling Design Data Using the Early Data Check Manager
•
Applying Mega-Switch Command Settings
Defining the Search Path
The Fusion Compiler  tool uses a search path to look for files that are specified with a
relative path or with no path.
To specify the search path, use the set_app_var  command to set the search_path 
application variable to the list of directories, in order, in which to look for files. When
the tool looks for a file, it starts searching in the leftmost directory specified in the
search_path  variable and uses the first matching file it finds.
You can also use the Tcl lappend  command to add your directories to the default search
path, which is the directory from which you invoked the tool. For example,
fc_shell> lappend search_path ./mylibdir
Setting Up Libraries
A block  is a container for physical and functional design data. A design library  is a
collection of related blocks, together with technology data that applies to the block
collection. A chip design  consists of one or more blocks, often stored in different design
libraries. A design library uses instances of blocks defined in lower-level libraries, called
reference libraries. A design library can serve as a reference library for another design
library.
To learn about setting up libraries, see the following topics:
•
Working With Design Libraries
•
Setting Up Reference Libraries
•
Library Configuration
•
Restricting Library Cell Usage
•
Restricting the Target Libraries Used
•
Specifying Library Subset Restrictions
Fusion Compiler™ User Guide
W-2024.09-SP3
75

<!-- page 76 -->

Chapter 2: Preparing the Design
Setting Up Libraries
Feedback
Working With Design Libraries
You can create, open, query, save, or close a design library, using an absolute path, a
relative path, or no path, by using the following commands:
•
create_lib
This command creates the library in memory and sets it as the current library. When
you run this command to create a new design library, you must specify the library
name. Slash (/) and colon (:) characters are not allowed in library names. The following
command creates the my_libA library using a relative path:
fc_shell> create_lib ../my_lib_dir/my_libA
{my_libA}
•
open_lib
This command opens the specified library, makes that library the current library, and
opens all its associated reference libraries. Opening a library means loading it into
memory and making its blocks accessible. The following example opens the my_libA
library saved on disk:
fc_shell> open_lib my_libA
Information: Loading library file '/usr/lib/StdCells.ndm' (FILE-007)
Information: Loading library file '/usr/lib/RAMs.ndm' (FILE-007)
Information: Loading library file 
 '/usr/lib/PhysicalOnly.ndm' (FILE-007)
{my_libA}
•
current_lib
By default, the library most recently opened is the current library. You can explicitly
set any open library to be the current library by using the current_lib  command. For
example,
fc_shell> current_lib my_libA
{my_libA}
•
save_lib
When you create or change a library, the changes are stored in memory only. To save
a library to disk, use this command. For example,
fc_shell> save_lib lib_A
Saving library 'lib_A'
1
•
close_lib
Fusion Compiler™ User Guide
W-2024.09-SP3
76

<!-- page 77 -->

Chapter 2: Preparing the Design
Setting Up Libraries
Feedback
When you no longer need access to data in a library, you can close it by using the
close_lib  command. Be sure to save the changes in the library before you close it.
For example,
fc_shell> close_lib
Closing library 'lib_A'
1
In addition, you can use the current_lib, get_libs, and report_lib  commands to
query design libraries.
For more information, see the Design Libraries  topic in the Fusion Compiler  Data Model
User Guide.
Setting Up Reference Libraries
You can specify a reference library list for a design library when you create the design
library by using the -ref_libs  option of the create_lib  command. You can also change
the reference library list at any time by using the set_ref_libs  command.
Use the following commands to specify, rebind, and report reference libraries:
•
create_lib -ref_libs
You can specify a relationship between a new design library and its lower-level
reference libraries by using the create_lib  command. For example,
fc_shell> create_lib lib_B \
   -ref_libs {../LIBS/lib_c ../STND/stdhvt.ndm} ...
{lib_B}
•
set_ref_libs -ref_libs
For an existing design library, open the library and then use the set_ref_libs 
command to specify the reference libraries. For example,
fc_shell> current_lib
{lib_B}
fc_shell> set_ref_libs \
   -ref_libs {../LIBS/lib_C ../STND/stdhvt.ndm}
../LIBS/lib_C ../STND/stdhvt.ndm
•
report_ref_libs
To report the reference libraries of a design library, use the report_ref_libs 
command.
Fusion Compiler™ User Guide
W-2024.09-SP3
77

<!-- page 78 -->

Chapter 2: Preparing the Design
Setting Up Libraries
Feedback
For example,
fc_shell> create_lib lib_A -ref_libs \
   {../libs/SCLL.ndm ../libs/SCHH.ndm ../BLOCKS/MACROS}
{lib_A}
fc_shell> report_ref_libs...
Name Path Location
---------------------------------------------------------------
*+ SCLL ../libs/SCLL.ndm /remote/project/libs/SCLL.ndm
*+ SCHH ../libs/SCHH.ndm /remote/project/libs/SCHH.ndm
* MACROS ../BLOCKS/MACROS /remote/project/BLOCKS/MACROS
"*" = Library currently open
"+" = Library has technology information
•
set_ref_libs -rebind
When you make a change that invalidates the reference library list, such as moving a
reference library to a new location, you need to rebind the reference libraries. To do
so, use the -rebind  option, which rebinds each reference library path specified by the
search_path  variable to libraries that are currently loaded in memory. For example,
fc_shell> current_lib
{lib_A}
fc_shell> set_app_var search_path {. ../REFLIBS ../CLIBS}
. ../LIBS ../BLOCKs
fc_shell> set_ref_libs -rebind
../REFLIBS/lib_C ../REFLIBS/lib_D ../CLIBS/stdhvt.ndm}
Rebinding a library does not affect the bindings of blocks already existing in the design
library. To rebind these blocks using an updated reference library list, use the -rebind 
option with the link_block  command.
Library Configuration
Library configuration allows you to specify which vendor libraries to use as reference
libraries for the current design. You specify the technology file, physical libraries, and logic
libraries by using the search_path  and link_library  variables, and then you use the
create_lib  or set_ref_libs  command to assemble the cell libraries.
Fusion Compiler™ User Guide
W-2024.09-SP3
78

<!-- page 79 -->

Chapter 2: Preparing the Design
Setting Up Libraries
Feedback
During library configuration,
•
The Fusion Compiler  tool automatically calls the Library Manager tool without user
intervention to generate cell libraries, as shown in the following figure:
.frame
files
ASCII
technology
file
.db
files
Cell
libraries
Synthesis
•
The tool saves the generated cell libraries to disk and adds them to the reference
library list of the design library.
•
These cell libraries are the same as when the cell libraries are created during library
preparation in the Library Manager tool.
For more information, see the Configuring Cell Libraries  topic in the Fusion Compiler  Data
Model User Guide.
Restricting Library Cell Usage
By default, the Fusion Compiler  tool can use all of the library cells available in the cell
libraries when performing optimization or clock tree synthesis on the block. To restrict the
cell usage, use the set_lib_cell_purpose  command after the block is in memory. The
command has a block scope and is persistent across tool sessions. The specified settings
are restored when the block is reopened.
To specify how the tool can or cannot use library cells, use the -include  and -exclude 
options with the set_lib_cell_purpose  command. Both of these options accept one or
more of the following values: all, cts, hold, optimization, none.
•
The -include  option sets the included_purposes  attribute on the specified library
cells.
•
The -exclude  option sets the excluded_purposes  attribute on the specified library
cells.
Fusion Compiler™ User Guide
W-2024.09-SP3
79

<!-- page 80 -->

Chapter 2: Preparing the Design
Setting Up Libraries
Feedback
Note:
If a library cell has a dont_use  attribute, it is excluded from all uses, which is
the same as if you specified set_lib_cell_purpose -include none  for that
cell.
When the tool performs optimization, which includes setup, hold, and logical DRC fixing,
it can use library cells that have an included purpose of optimization, hold, or both.
When the tool performs clock tree synthesis, it can use library cells that have an included
purpose of cts.
For example, to disallow the use of a set of library cells for all uses, use the following
command:
fc_shell> set_lib_cell_purpose -include none lib_cells
To allow a set of library cells to be used only for clock tree synthesis, use the following
commands:
fc_shell> set_lib_cell_purpose -include none lib_cells
fc_shell> set_lib_cell_purpose -include cts lib_cells
To allow a set of library cells to be used for all uses except clock tree synthesis, use the
following command:
fc_shell> set_lib_cell_purpose -exclude cts lib_cells
To use the asterisk wildcard character (*) to query a collection of cells, you must use the
get_lib_cells  command. However, the set_lib_cell_purpose  command excludes
synthetic modules by default. Therefore, you should use the set_synlib_dont_use 
command to exclude synthetic modules. For example,
fc_shell> set_lib_cell_purpose \
   -include none [get_lib_cells */*01_*_AB]
Warning: The 'set_lib_cell_purpose' command cannot be used on synthetic
library cell 'standard:*OPMOD.DW01_ADD_AB.timing'. (NDMUI-511)
0
Restricting the Target Libraries Used
By default, the tool can select any library cell from the target library during optimization. In
some cases, you might want to restrict the library cells used for clock tree synthesis and
optimization. For example, you might want to exclude specific double-height cells from the
target library for some design blocks during optimization.
To restrict the library cells used for clock tree synthesis and optimization,
1. Specify the library subset by using the set_target_library_subset  command.
By default, the library subset restriction applies to
Fusion Compiler™ User Guide
W-2024.09-SP3
80

<!-- page 81 -->

Chapter 2: Preparing the Design
Setting Up Libraries
Feedback
◦
The top block and all its subblocks
To set it for a specific subblock, use the -objects  option.
◦
Both clock and data paths.
To set it for only the clock or data paths, use the -clock  or -data  option.
You can further restrict the target library subset setting as follows:
◦
Specify a list of cells from the libraries that should not be used by using the
-dont_use  option.
◦
Specify that these libraries cannot be used for any other objects, other than the
specified objects, by using the -only_here  option.
2. Enable the use of the target library subset by setting the
opt.common.enable_target_library_subset_opt  application option to 1.
When you set target library subsets, remember the following points:
•
The subset restriction applies to hierarchical cells but not to leaf cells.
•
The command enforces the subset restriction on the specified blocks and their
subdesigns in the hierarchy, except those subdesigns where a different subset
restriction is set.
•
A subset specified at a lower level supersedes any subset specified at a higher level.
Figure 8
Logic Hierarchy of Design
Fusion Compiler™ User Guide
W-2024.09-SP3
81

<!-- page 82 -->

Chapter 2: Preparing the Design
Setting Up Libraries
Feedback
For example, assume your design has a logic hierarchy as shown in Figure 8 and you
want to implement the following library restrictions during optimization and clock tree
synthesis:
•
Use only the cells from the library named LVT_lib for the Sub1 block and its subblocks,
SubA and SubB.
•
Do not use the cells from this library anywhere else in the design.
To do so, use the following settings:
fc_shell> set_target_library_subset -objects {top/Sub1} \
   -only_here [get_lib_cells LVT_lib/*] [get_libs LVT_lib]
fc_shell> set_app_options \
   -name opt.common.enable_target_library_subset_opt -value 1
In addition to these settings, assume you specify the following setting:
fc_shell> set_lib_cell_purpose -include cts \
   {HVT_lib/buf1 HVT_lib/buf2 LVT_lib/buf1 LVT_lib/buf2}
Then, when adding buffers on the clock network during clock tree synthesis, the tool uses
•
The buf1 and buf2 cells from the LVT_lib library for the block named Sub1 and its
subblocks
•
The buf1 and buf2 cells from the HVT_lib library for the rest of the design
Reporting Target Library Subsets
To find out which target library subsets have been defined for a top block or hierarchical
cell, use the report_target_library_subset  command.
Reports that are generated by reporting commands, such as report_cells  and
report_timing, show the td  attribute attached to the cells that are specified by the
-dont_use  or -only_here  option.
Removing Target Library Subsets
To remove a target library subset restriction from a top block or hierarchical cell, use the
remove_target_library_subset  command.
Specifying Library Subset Restrictions
You can restrict the mapping and optimization of sequential cells and instantiated
combinational cells to a subset of reference libraries and library cells. To specify one or
more library subset restrictions, use the define_libcell_subset  command followed by
the set_libcell_subset  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
82

<!-- page 83 -->

Chapter 2: Preparing the Design
Using Pin Access Checker Utility
Feedback
Note:
The library subset restrictions apply to leaf cells, but not to hierarchical cells.
To set library subset restrictions on leaf cells,
1. Define a subset of library cells by using the define_libcell_subset  command.
After the library cells are grouped into a subset, they are not available for general
mapping during optimization, but for sequential cells and instantiated combinational
cells only.
2. Restrict the optimization of sequential and instantiated combinational cells by using the
set_libcell_subset  command.
During optimization, the tool uses the library subset defined in step 1 to optimize
sequential cells (both mapped and unmapped) and mapped combinational cells.
In the following example, the define_libcell_subset  command groups the
SDFLOP1 and SDFLOP2 library cells into a subset called special_flops, and then the
set_libcell_subset  command restricts the mapping of the LEAF1 leaf cell to the
special_flops library subset.
fc_shell> define_libcell_subset \
   -libcell_list "SDFLOP1 SDFLOP2" -family_name special_flops
fc_shell> set_libcell_subset \
   -object_list "HIER1/LEAF1" -family_name special_flops
Reporting Library Subset Restrictions
To report library subsets specified for sequential cells and instantiated combinational cells,
use the report_libcell_subset  command.
Removing Library Subset Restrictions
To remove library subsets, use the remove_libcell_subset  command.
Using Pin Access Checker Utility
The pin access checker (PAC) utility helps you to identify the pin accessibility issues in the
library development stage. This helps you to enhance the cell layout as you cannot modify
the cell layout later, after the library is finalized and released to the Place and Route group.
The routing DRCs identify the pin access issues after routing. When the cells are abutted
or placed too close, two or multiple adjacent pins compete for common routing resources
and causes routing DRCs.
Fusion Compiler™ User Guide
W-2024.09-SP3
83

<!-- page 84 -->

Chapter 2: Preparing the Design
Using Pin Access Checker Utility
Feedback
The benefits of PAC utility are listed as follows:
•
Produces a place and route database with various permutations of abutted cell
placement.
•
Generates a place and route database and assesses the ability to place and pin
accessibility of the library created based on the reports.
The PAC performs various checks listed as follows:
•
Placement of cells
•
Number of accessible tracks for each library cell’s pins
•
Legalization check after placement
•
Design rule check after routing
•
All the earlier listed checks with PG routes
You can use the create_pin_check_lib  command to create or open a new library based
on the input technology and reference libraries. PAC creates and stores blocks in this
library. You must provide minimum three inputs by using the following application options
with the create_pin_check_lib  command:
•
Technology file: Use the -technology  option to provide the technology file information.
•
Reference library: Use the -ref_libs  option to provide the reference library
information.
•
Routing direction for metal layers: Use the set_attribute [get_layers 
Mx] routing_direction horizontal/vertical  command to define routing
direction in Tcl script. You must specify the name of the script using the
pin_check.place.preplace_option_file  application option.
To enable the pin access check utility, you can use the check_libcell_pin_access 
command. You can use this command and the pin_check.*  application option to enable
the following pin access checks:
•
Legalization
•
Router
•
Automatic derivation of cell spacing rule
Use the -mode  option with the check_libcell_pin_access  command to perform multiple
checks by specifying different modes.
create_pin_check_lib myTest.nlib -ref_libs ../lib/refLib.ndm 
 -technology ../tf/refTech.tf
 
Fusion Compiler™ User Guide
W-2024.09-SP3
84

<!-- page 85 -->

Chapter 2: Preparing the Design
Analyzing Libraries
Feedback
set_app_options -as_user_default -name 
 pin_check.place.preplace_option_file -value
 
check_libcell_pin_access -mode analyze_lib_cell
 
check_libcell_pin_access -mode analyze_lib_pin
 
check_libcell_pin_access -mode design_under_test
If you have been using the earlier Tcl based version, you can translate your old scripts into
new Fusion Compiler  commands by using the translate_pin_check_ui  command.
translate_pin_check_ui -from old_script.tcl -to new_script.tcl
To enable reporting pin access by router, set the
pin_check.analyze.analyze_lib_pin_check_routability  application option to true.
When set to false, it generates report of pin access by the report_cell_pin_access 
command.
Analyzing Libraries
The Fusion Compiler  tool provides the following library analysis capabilities, which can
help achieve the performance, power, and area goals of your design:
•
Identify redundant, outlier, and equivalent cells in library cell families, which you can
exclude from optimization during the subsequent steps in the implementation flow.
•
Identify gaps in library cell families, which you can provide as feedback to your library
vendor with the goal of improving the reference libraries.
•
Compare the delay, power, area, and other characteristics of equivalent cells in
different libraries or different versions of the same library, which can help you identify
the appropriate libraries to use for design implementation.
A family of library cells is a collection of cells that share some common properties. The tool
can identify a family of library cells based on
•
User-identified library cells properties, such function, threshold voltage, and so on
•
User-defined library cells lexical attributes and settings
•
User-specified custom library cell families
The following figure shows the high-level flow for performing library analysis.
Fusion Compiler™ User Guide
W-2024.09-SP3
85

<!-- page 86 -->

Chapter 2: Preparing the Design
Analyzing Libraries
Feedback
Figure 9
Library Analysis Flow
For more information about the different types of library analysis flows, see the following
topics:
•
Introduction to Redundancies, Outliers, Equivalences, and Gaps in Library Cell
Families
•
Identifying Redundancies, Outliers, Equivalences, and Gaps in Library Cell Families
•
Comparing Libraries
Introduction to Redundancies, Outliers, Equivalences, and Gaps
in Library Cell Families
When a family of cells with the same function is ordered in terms of increasing drive
strength, specific cell property values should be monotonically increasing or decreasing.
For example, when a family is ordered in terms of increasing drive strength, the area of
cells should be monotonically increasing, power should be increasing, and delay (for the
same output load and input slew) should be decreasing.
Fusion Compiler™ User Guide
W-2024.09-SP3
86

<!-- page 87 -->

Chapter 2: Preparing the Design
Analyzing Libraries
Feedback
The following figure shows a monotonic distribution of cell area versus timing for a family
of cells with the same function.
Figure 10
Monotonic Distribution in Library Cell Family
Fusion Compiler™ User Guide
W-2024.09-SP3
87

<!-- page 88 -->

Chapter 2: Preparing the Design
Analyzing Libraries
Feedback
A cell is considered redundant if all its metrics, such as area, delay, power, and so on, are
equal or worse than another cell, as shown in the following plot of cell area versus timing
for a family of cells with the same function.
Figure 11
Redundant Cell in Library Cell Family
Fusion Compiler™ User Guide
W-2024.09-SP3
88

<!-- page 89 -->

Chapter 2: Preparing the Design
Analyzing Libraries
Feedback
A cell is considered an outlier if its metrics has a very large deviation from the expected
values, as shown in the following plot of cell area versus timing for a family of cells with the
same function.
Figure 12
Outlier Cell in Library Cell Family
Fusion Compiler™ User Guide
W-2024.09-SP3
89

<!-- page 90 -->

Chapter 2: Preparing the Design
Analyzing Libraries
Feedback
Cells are considered equivalent if all their properties are the same for all process, voltage,
and temperature (PVT) values, as shown in the following plot of cell area versus timing for
a family of cells with the same function.
Figure 13
Equivalent Cells in Library Cell Family
Fusion Compiler™ User Guide
W-2024.09-SP3
90

<!-- page 91 -->

Chapter 2: Preparing the Design
Analyzing Libraries
Feedback
A gap is when there is a large difference between two successive drive strengths, as
shown in the following plot of cell area versus timing for a family of cells with the same
function.
Figure 14
Gap in Library Cell Family
Identifying Redundancies, Outliers, Equivalences, and Gaps in
Library Cell Families
To identify redundancies, outliers, equivalences, and gaps in cell families, perform the
following steps:
1. Create a collection of the libraries you want to analyze, which is known as a libset, by
using the create_libset  command, as shown in the following example:
fc_shell> create_libset -name myLibset -libs {abcd1 abcd2}
When you perform library analysis, you can specify the libset name, instead of
specifying a list of libraries. In addition, the tool uses the libset name, instead of using a
list of the library names, when it generates reports, plots, and so on during analysis.
You can include a cell library in more then one libset.
2. Set up the library analysis environment by using the create_environment  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
91

<!-- page 92 -->

Chapter 2: Preparing the Design
Analyzing Libraries
Feedback
The create_environment  command associates a predefined libset with a process
label, process number, voltage, and temperature, which is then used for analyzing the
libraries.
You can specify the process label, process number, voltage, and temperature of the
analysis environment by using one of the following methods:
◦
Specify the process label, process number, voltage, and temperature values by
using the -ppvt  option, as shown in the following example:
fc_shell> create_environment -name env1 -libset myLibset \
   -ppvt {{SS1p, 1.0, 0.6, 125}}
◦
Specify a predefined operating condition from the reference library by using the
-op_conds  option, as shown in the following example:
fc_shell> create_environment -name env2 -libset myLibset \
   -op_conds SS1p6125
◦
Specify corners from which to infer the process label, process number, voltage,
and temperature values by using the -corners  option, as shown in the following
example:
fc_shell> create_environment -name env3 -libset myLibset \
   -corners nworst
◦
Specify that the tool infers the process label, process number, voltage, and
temperature values from the scenario and UPF associated with the current design
by using the -auto_infer_design  option, as shown in the following example:
fc_shell> create_environment -name env4 -libset myLibset \
   -auto_infer_design
3. (Optional) Specify a naming convention for library cells and perform lexical
classification by using lexical attributes.
A library cell naming convention can help the tool identify cell families in the
subsequent steps of the flow.
For example, assume a cell in your library is named AND2D4WSULVT. This name
is the concatenation of the AND2, D4, WS, and ULVT string, which represent cell
characteristics that are associated to a lexical attribute, as shown in the following table:
Table 2
Lexical Attributes for the Naming Convention of an Example Library
Column
Lexical Attribute
Allowed Pattern
Values for Example
Cell
1
lexical_cell_prefix_name
[a-zA-Z0-9]*
AND2
Fusion Compiler™ User Guide
W-2024.09-SP3
92

<!-- page 93 -->

Chapter 2: Preparing the Design
Analyzing Libraries
Feedback
Column
Lexical Attribute
Allowed Pattern
Values for Example
Cell
2
lexical_drive1_name
D[0-9]*
D4
3
lexical_well_substrate_bias_arch
itecure
WS
WS
4
lexical_device_threshold_voltage ULVT | SVT | LVT
| MVT
ULVT
You can specify the naming convention for this library by using the
set_lib_cell_naming_convention  command, as shown in the following example:
fc_shell> set_lib_cell_naming_convention -library $lib \
   -column 1 -pattern {[a-zA-Z0-9]*} -attribute
 "lexical_cell_prefix_name"
fc_shell> set_lib_cell_naming_convention -library $lib \
   -column 2 -pattern {D[0-9]*} -attribute "lexical_drive1_name"
fc_shell> set_lib_cell_naming_convention -library $lib \
   -column 3 -pattern {WS} -attribute
 "lexical_well_substrate_bias_architecure"
fc_shell> set_lib_cell_naming_convention -library $lib \
   -column 4 -pattern {ULVT|SVT|LVT|MVT} -attribute
 "lexical_device_threshold_voltage"
Note:
For a list of all the predefined lexical attributes, see the man page for the
set_lib_cell_naming_convention  command.
After you specify the naming convention, perform lexical classification by using the
classify_lib_cell_attributes  command, as shown in the following example:
fc_shell> classify_lib_cell_attributes -libset myLibset
To report the lexical classification results, use the
report_lib_cell_classification_attributes  command.
To report the library cells which are not lexical classified under the given naming
convention, use the report_lexical_unclassified_lib_cells  command. If there
are lexically unclassified cells, specify additional naming conventions and rerun lexical
classification.
4. (Optional) Exclude specific cells from library analysis by using the
set_use_for_library_analysis  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
93

<!-- page 94 -->

Chapter 2: Preparing the Design
Analyzing Libraries
Feedback
By default, the tool excludes physical-only cells during library analysis. However, you
can exclude additional cells, such as library cells with a dont_use  setting, as shown in
the following example:
fc_shell> set exclude_cells [filter_collection [get_lib_cells $libs/*]
 \
   "dont_use == true"]
fc_shell> set_use_for_library_analysis $exclude_cells false
To report the cells that are excluded, use the report_lexical_ignored_lib_cells 
command.
5. Identify all library cell families by using the identify_lib_cell_families  command.
To report the tool-identified library cell families, use the report_lib_cell_families 
-all_initial  command.
To manually define library cell families, use the define_lib_cell_family  command.
To report these user-defined cell families, use the report_lib_cell_families 
-all_userdef  command.
6. Analyze the libraries by using the run_library_analysis  command, as shown in the
following example:
fc_shell> run_library_analysis -name myLibset_run1 -environment env1
The name of the environment you specify with the -environment  option
must correspond to an environment you previously created by using the
create_environment  command.
7. Identify redundancies in library cell families by using the find_library_redundancies 
command, as shown in the following example:
fc_shell> find_library_redundancies -analysis myLibset_run1
The name of the analysis you specify with the -analysis  option must
correspond to the name of an analysis you previously performed by using the
run_library_analysis  command.
In addition to redundant cells, the find_library_redundancies  command also
identifies outlier and equivalent cells in library families.
8. Identify gaps in library cell families by using the find_library_gaps  command, as
shown in the following example:
fc_shell> find_library_gaps -analysis myLibset_run1
The name of the analysis you specify with the -analysis  option must
correspond to the name of an analysis you previously performed by using the
run_library_analysis  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
94

<!-- page 95 -->

Chapter 2: Preparing the Design
Analyzing Libraries
Feedback
9. Report the library cell gaps, redundancies, outliers, and equivalence identified during
library analysis by using the report_library_analysis  command, as shown in the
following example:
fc_shell> report_library_analysis -analysis myLibset_run1 \
   -analysis_type redundancy -detail
fc_shell> report_library_analysis -analysis myLibset_run1 \
   -analysis_type outlier -detail
fc_shell> report_library_analysis -analysis myLibset_run1 \
   -analysis_type equivalent -detail
fc_shell> report_library_analysis -analysis myLibset_run1 \
   -analysis_type gap -detail
10. Generate plots by using the gui_plot_lib_cells_attributes  command, as shown
in the following example:
fc_shell> gui_plot_lib_cells_attributes -libset myLibset \
  -lib_cell_type all -x_attrib_name leakage -y_attrib_name
 avgsl_fall_delay \
  -chart_type scatter
Comparing Libraries
To compare libraries, perform the following steps:
1. Create a collection of the libraries you want to analyze, which is known as a libset, by
using the create_libset  command, as shown in the following example:
fc_shell> create_libset -name myLibset -libs {abcd1.db abcd2.db}
When you perform library analysis, you can specify the libset name, instead of
specifying a list of libraries. In addition, the tool uses the libset name, instead of using a
list of the library names, when it generates reports, plots, and so on during analysis.
You can include a cell library in more then one libset.
2. Set up the library analysis environment by using the create_environment  command.
The create_environment  command associates a predefined libset with a process
label, process number, voltage, and temperature, which is then used for analyzing the
libraries.
You can specify the process label, process number, voltage, and temperature of the
analysis environment by using one of the following methods:
◦
Specify the process label, process number, voltage, and temperature values by
using the -ppvt  option, as shown in the following example:
fc_shell> create_environment -name env1 -libset myLibset \
   -ppvt {{SS1p, 1.0, 0.6, 125}}
Fusion Compiler™ User Guide
W-2024.09-SP3
95

<!-- page 96 -->

Chapter 2: Preparing the Design
Analyzing Libraries
Feedback
◦
Specify a predefined operating condition from the reference library by using the
-op_conds  option, as shown in the following example:
fc_shell> create_environment -name env2 -libset myLibset \
   -op_conds SS1p6125
◦
Specify corners from which to infer the process label, process number, voltage,
and temperature values by using the -corners  option, as shown in the following
example:
fc_shell> create_environment -name env3 -libset myLibset \
   -corners nworst
◦
Specify that the tool infers the process label, process number, voltage, and
temperature values from the scenario and UPF associated with the current design
by using the -auto_infer_design  option, as shown in the following example:
fc_shell> create_environment -name env4 -libset myLibset \
   -auto_infer_design
3. (Optional) Specify a naming convention for library cells and perform lexical
classification by using lexical attributes.
A library cell naming convention can help the tool identify cell families in the
subsequent steps of the flow.
For example, assume a cell in your library is named AND2D4WSULVT. This name
is the concatenation of the AND2, D4, WS, and ULVT strings, which represent cell
characteristics that are associated to a lexical attribute as shown in the following table:
Table 3
Lexical Attributes for the Naming Convention of an Example Library
Column
Lexical Attribute
Allowed Pattern
Values for Example
Cell
1
lexical_cell_prefix_name
[a-zA-Z0-9]*
AND2
2
lexical_drive1_name
D[0-9]*
D4
3
lexical_well_substrate_bias_arch
itecure
WS
WS
4
lexical_device_threshold_voltage ULVT | SVT | LVT
| MVT
ULVT
Fusion Compiler™ User Guide
W-2024.09-SP3
96

<!-- page 97 -->

Chapter 2: Preparing the Design
Analyzing Libraries
Feedback
You can specify the naming convention for this library by using the
set_lib_cell_naming_convention  command, as shown in the following example:
fc_shell> set_lib_cell_naming_convention -library $lib \
   -column 1 -pattern {[a-zA-Z0-9]*} -attribute
 "lexical_cell_prefix_name"
fc_shell> set_lib_cell_naming_convention -library $lib \
   -column 2 -pattern {D[0-9]*} -attribute "lexical_drive1_name"
fc_shell> set_lib_cell_naming_convention -library $lib \
   -column 3 -pattern {WS} -attribute
 "lexical_well_substrate_bias_architecure"
fc_shell> set_lib_cell_naming_convention -library $lib \
   -column 4 -pattern {ULVT|SVT|LVT|MVT} -attribute
 "lexical_device_threshold_voltage"
Note:
For a list of all the predefined lexical attributes, see the man page for the
set_lib_cell_naming_convention  command.
After you specify the naming convention, perform lexical classification, by using the
classify_lib_cell_attributes  command as shown in the following example:
fc_shell> classify_lib_cell_attributes -libset myLibset
To report the lexical classification results, use the
report_lib_cell_classification_attributes  command.
To report the library cells which are not lexical classified under the given naming
convention, use the report_lexical_unclassified_lib_cells  command. If there
are lexically unclassified cells, specifies addition naming conventions and rerun lexical
classification.
4. (Optional) Exclude specific cells from library analysis by using the
set_use_for_library_analysis  command.
By default, the tool excludes physical-only cells during library analysis. However, you
can exclude additional cells, such as library cells with a dont_use  setting, as shown in
the following example:
fc_shell> set exclude_cells [filter_collection [get_lib_cells $libs/*]
 \
   "dont_use == true"]
fc_shell> set_use_for_library_analysis $exclude_cells false
To report the cells that are excluded, use the report_lexical_ignored_lib_cells 
command.
5. Identify all library cell families by using the identify_lib_cell_families  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
97

<!-- page 98 -->

Chapter 2: Preparing the Design
Analyzing Libraries
Feedback
To report the tool-identified library cell families, use the report_lib_cell_families 
-all_initial  command.
To manually define library cell families, use the define_lib_cell_family  command,
and to report these user-defined cell families, use the report_lib_cell_families 
-all_userdef  command.
6. Analyze the libraries by using the run_library_analysis  command, as shown in the
following example:
fc_shell> run_library_analysis -name myLibset_run1 -environment env1
The name of the environment you specify with the -environment  option
must correspond to an environment you previously created by using the
create_environment  command.
7. Compare libraries by using the compare_libraries  command.
When doing so, you must specify the two libraries you want to compare by using the
-ref_lib  and -target_lib  options. In addition, you must specify the name of the
library analysis runs, performed by using the run_library_analysis  command in the
previous step, for each of these libraries. To do so use the -ref_lib_analysis  and
-target_lib_analysis  options, as shown in the following example:
fc_shell> compare_libraries -ref_lib $rvt_lib -ref_lib_analysis sa \
   -target_lib $lvt_lib -target_lib_analysis sa -verbose -plot
When comparing libraries, you might encounter the following situations related to name
matching between the cells of the reference and target libraries:
◦
The cell names in the reference and target libraries can be an exact match, as in
the case when it is two different versions of the same library. If so, additional lexical
classification is not required.
◦
The reference and target libraries can have the same naming convention, except
less lexical attributes in one library.
For example, assume a cell named ND2D1SVT in the reference library matches
a cell named ND2D1 in the target library. In this case, the target library cell names
do not contain a lexical_device_threshold_voltage  attribute, as shown in the
following table.
Table 4
Reference and Target Library Lexical Attribute Differences
Lexical Attribute
Reference Library Target Library
lexical_cell_prefix_name
ND2
ND2
lexical_drive1_name
D1
D1
Fusion Compiler™ User Guide
W-2024.09-SP3
98

<!-- page 99 -->

Chapter 2: Preparing the Design
Analyzing Libraries
Feedback
Lexical Attribute
Reference Library Target Library
lexical_device_threshold_voltage
SVT
-
In this situation, you should ignore the lexical_device_threshold_voltage 
attribute when comparing the two libraries. To do so, use the following application
option settings before you run the compare_libraries  command:
fc_shell> set_app_options -name libra.complib.match_full_cell_name
 -value false
fc_shell> set_app_options -name
 libra.complib.match_lexical_device_threshold_voltage -value false
fc_shell> compare_libraries -ref_lib $rvt_lib -ref_lib_analysis sa \
   -target_lib $lvt_lib -target_lib_analysis sa -verbose -plot
Note:
For a complete list of application options you can use to control
name matching during library comparison, see the man page for the
compare_libraries  command.
◦
The reference and target libraries can have a similar naming convention, but the
lexical attributes values might not identical.
For example, assume a cell named ND2D1SVT in the reference library matches
a cell named nand2_svth_x1 in the target library. In this case, the reference and
target libraries have the same lexical attributes, which have similar but not the same
values, as shown in the following table.
Table 5
Reference and Target Library Lexical Attribute Differences
Lexical Attribute
Reference Library Target Library
lexical_cell_prefix_name
ND2
nand2
lexical_drive1_name
D1
x1
lexical_device_threshold_voltage
SVT
svth
In this situation, you must create a lexical attribute mapping file that contains the
following information:
lexical_cell_prefix_name      ND2  nand2
lexical_drive1_name               D1   x1
lexical_device_threshold_voltage  SVT  svth
Fusion Compiler™ User Guide
W-2024.09-SP3
99

<!-- page 100 -->

Chapter 2: Preparing the Design
Reading the Design
Feedback
Then, when you run the compare_libraries  command, you must specify this
lexical attribute mapping file by using the -lex_attr_mapping  option, as shown in
the following example:
fc_shell> set_app_options -name libra.complib.match_full_cell_name
 -value false
fc_shell> compare_libraries -ref_lib $rvt_lib -ref_lib_analysis sa \
   -target_lib $lvt_lib -target_lib_analysis sa \
   -lex_attr_mapping attribute_map_file -verbose -plot
◦
The reference and target library naming convention is completely different.
In this situation, you must create a custom mapping file that contains the cell pairs
you want to compare, as shown in the following example:
INVD2BWP     INVD1BWPHVT
INVD2BWP     BUFFD4BWPHVT
ND2D2BWP     ND2D4BWPHVT
DFQD4BWP     SDFQD4BWPHVT
Then, when you run the compare_libraries  command, you must specify this
mapping file, by using the -custom_pairs  option, as shown in the following
example:
fc_shell> set_app_options -name libra.complib.match_full_cell_name
 -value false
fc_shell> compare_libraries -ref_lib $rvt_lib -ref_lib_analysis sa \
   -target_lib $lvt_lib -target_lib_analysis sa \
   -custom_pairs custom_map_file -verbose -plot
Reading the Design
Before you read a design, you must create or open the design library associated with the
design, as described in Setting Up Libraries.
The tool can read RTL designs in SystemVerilog, Verilog, or VHDL and gate-level netlists
in Verilog format.
Use the following methods to read designs:
•
Reading RTL Files in SystemVerilog, Verilog, or VHDL Format
•
Reading Designs Using the -autoread Option
•
Reading Designs Using the VCS Command-line Options
•
Reading Verilog Gate-Level Netlist Files
•
Reading Mixed Gate-Level Netlists and RTL Files
Fusion Compiler™ User Guide
W-2024.09-SP3
100

<!-- page 101 -->

Chapter 2: Preparing the Design
Reading the Design
Feedback
By default, when the tool reads the RTL or gate-level netlist files, it creates a block in the
current design library and increments its open count. The tool determines the top-level
module of the block by identifying the module that is not instantiated by any other modules
in the specified files and uses the top-level module name as the block name.
Use the following commands to work with blocks:
•
create_block: Creates a block
•
open_block: Opens an existing block
•
current_block: Sets or reports the current block
•
save_block: Saves a block
•
close_blocks: Closes a block
See Also
•
Blocks
•
Working With Design Libraries
Reading RTL Files in SystemVerilog, Verilog, or VHDL Format
Use the analyze  and elaborate  commands followed by the set_top_module  command.
The analyze  command automatically creates HDL template libraries on disk based on
the name of the library provided by the -hdl_library  option. The location of the HDL
template libraries is controlled by the hdlin.hdl_library.default_dirname  application
option. When the -hdl_library  option is not specified, the default library name is WORK.
To specify a different default library name, use the hdlin.hdl_library.default_name 
application option.
Note:
All of the application options that control the RTL reading behavior have the
hdlin  prefix.
The elaborate  command builds the module specified without linking the rest of the
design. Design linking can be performed only after the entire design is in memory, so
linking is not performed by the elaborate  command. This allows multiple elaborate 
commands to be run before performing the single linking of the entire design. The top-level
module must be one of the modules that is elaborated.
Linking of the design and setting the top-level module is done using the set_top_module 
command. The top-level module is given as an argument to the set_top_module 
command. The top-level module must be a module that was previously elaborated with the
elaborate  command. The set_top_module  command sets the specified module to be
Fusion Compiler™ User Guide
W-2024.09-SP3
101

<!-- page 102 -->

Chapter 2: Preparing the Design
Reading the Design
Feedback
the top-level design, links the entire design, and creates a single block to be used for the
remainder of the synthesis flow.
The following script reads VHDL files using template libraries and creates a block called
top. You do not need to specify the location of the template libraries on disk, which is
automatically created by the analyze  command based on the -hdl_library  option.
analyze -format vhdl -hdl_library BOT_HDL_LIB bot.vhd
analyze -format vhdl -hdl_library MID_HDL_LIB mid.vhd
analyze -format vhdl top.vhd
elaborate top
set_top_module top
If the top-level design is analyzed to an HDL template library other than the default library,
you should provide the HDL template library name for the top-level design using the
-hdl_library  option. For example,
analyze -format vhdl -hdl_library BOT_HDL_LIB bot.vhd
analyze -format vhdl -hdl_library MID_HDL_LIB mid.vhd
analyze -format vhdl -hdl_library TOP_HDL_LIB top.vhd
elaborate -hdl_library TOP_HDL_LIB top
set_top_module top
You can optionally specify the location of the HDL template libraries on disk by using the
define_hdl_library  command. For example,
define_hdl_library BOT_HDL_LIB -path ./TEMPLATES/BOT_HDL_LIB
define_hdl_library MID_HDL_LIB -path ./TEMPLATES/MID_HDL_LIB
define_hdl_library WORK -path ./TEMPLATES/WORK
analyze -format vhdl -hdl_library BOT_HDL_LIB bot.vhd
analyze -format vhdl -hdl_library MID_HDL_LIB mid.vhd
analyze -format vhdl top.vhd
elaborate top
set_top_module top
Reading Designs Using the -autoread Option
To enable the tool to automatically read a list of RTL files, specify the -autoread 
option with the analyze  command, as shown in the following example. When this
option is specified, the RTL language used to analyze the RTL files is automatically
determined by the file name extension. To control the file name extensions,
use the following application options: hdlin.autoread.verilog_extensions,
hdlin.autoread.sverilog_extensions, hdlin.autoread.vhdl_extensions, and
hdlin.autoread.exclude_extensions.
set DESIGN_NAME top
analyze -autoread -top ${DESIGN_NAME} ${RTL_FILE_LIST}
elaborate ${DESIGN_NAME}
elaborate -hdl_library TOP_HDL_LIB top
set_top_module ${DESIGN_NAME}
Fusion Compiler™ User Guide
W-2024.09-SP3
102

<!-- page 103 -->

Chapter 2: Preparing the Design
Reading the Design
Feedback
Reading Designs Using the VCS Command-line Options
The analyze  command with the VCS command-line options provides compatibility with
VCS simulation scripts and makes reading large designs easier. When you use the VCS
command-line options, the tool automatically resolves references for instantiated designs
by searching the referenced designs in the specified libraries and then loading these
referenced designs.
To read designs containing many HDL source files and libraries, specify the -vcs  option
with the analyze  command. You must enclose the VCS command-line options in double
quotation marks.
For example,
analyze -vcs "-verilog -y mylibdir1 +libext+.v -v myfile1 \
   +incdir+myincludedir1 -f mycmdfile2" top.v
elaborate ${DESIGN_NAME}
set_top_module ${DESIGN_NAME}
To read SystemVerilog files with a specified file extension and Verilog files in one analyze 
command, use the -vcs "+systemverilogext+ext"  option. When you do so, the files
must not contain any Verilog 2001 styles.
For example, the following command analyzes SystemVerilog files with the .sv file
extension and Verilog files:
analyze -format verilog -vcs "-f F +systemverilogext+.sv
elaborate ${DESIGN_NAME}
set_top_module ${DESIGN_NAME}
Reading Verilog Gate-Level Netlist Files
Use the read_verilog  command to read Verilog netlist files using a specialized Verilog
netlist reader. This command cannot be used to read Verilog RTL files. Only the analyze 
and elaborate  commands should be used to read RTL files. Use the set_top_module 
command after reading the netlist to specify the top-level module and link the design to
create the block.
read_verilog top.netlist.v
set_top_module top
When the file has multiple independent modules, use the -top  option to identify the top-
level module. For example,
read_verilog -top top2 netlists.v
set_top_module top2
Fusion Compiler™ User Guide
W-2024.09-SP3
103

<!-- page 104 -->

Chapter 2: Preparing the Design
Reading the Design
Feedback
To specify a new block name other than top_module_name.design, use the -design 
option. For example,
read_verilog -top my_top -design desA ../my_data/my_des.v
set_top_module my_top
Reading Mixed Gate-Level Netlists and RTL Files
You can read a combination of Verilog netlists and RTL files. Use the read_verilog 
command to read the Verilog netlists. Use the analyze  and elaborate  commands to read
the RTL files. After all the netlist files and RTL files have been read into the tool, use the
set_top_module  command to link the designs to create the block for synthesis.
The following example shows how you can read a mix of netlist and RTL files. As shown
in this example, when you elaborate the top-level module with parameters, the top-
level module name also contains the parameterized module name. You can control
the naming style for parameterized modules using the following application options:
hdlin.naming.template_naming_style, hdlin.naming.template_parameter_style,
and hdlin.naming.template_separator_style.
# Read netlist files
read_verilog NETLIST/bot.v
# Analyze design files
analyze -format sverilog -hdl_library MID RTL/mid.sv
analyze -format sverilog                  RTL/top.svd
# Elaborate top design module
elaborate -parameters "N=8,M=3" top
# Set the top level module to resolve references
set_top_module top_N8_M3
Embedding Tcl Commands in RTL Code
To embed Tcl command in RTL code, use the fc_tcl_script_begin  and
fc_tcl_script_end  directives. The following Tcl commands can be embedded in an RTL
design:
•
set_attribute
•
set_ungroup
•
set_size_only
•
set_dont_touch
•
set_dont_retime
•
set_implementation
•
set_optimize_registers
Fusion Compiler™ User Guide
W-2024.09-SP3
104

<!-- page 105 -->

Chapter 2: Preparing the Design
Mitigating Design Mismatches
Feedback
•
get_modules
•
get_cells
•
get_pins
•
get_nets
•
get_ports
The following RTL example contains an embedded Tcl command that applies a size_only 
setting on all the registers with the iPort1.dout_reg name prefix:
module bot ( myIntf1.datIn iPort1 );
  always @(posedge iPort1.clk or negedge iPort1.rst)
  begin
    if (iPort1.rst == 1'b0)
    begin
      iPort1.dout <= '0;
    end else begin
      iPort1.dout <= iPort1.iData1 + iPort1.iData2;
    end
  end
// synopsys fc_tcl_script_begin
// set_size_only [get_cells iPort1.dout_reg*]
// synopsys fc_tcl_script_end
endmodule
Mitigating Design Mismatches
During early design development, frequent design updates can cause incomplete or
inconsistent data, such as pin mismatches between a block-level design and the reference
to it from a top-level design. To enable the tool to successfully link a block even if it has
certain types of design mismatch, set a mismatch configuration for the block.
By default, the tool cannot link any block with inconsistent or mismatching data. When
you set mismatch configurations, the tool either ignores or fixes several different types of
mismatching data and continues the linking process. Blocks linked with mismatching data
can be used only for feasibility analysis.
To learn how to mitigate design mismatches, see the Fusion Compiler  Data Model User
Guide.
Importing the Floorplan Information
A floorplan contains physical constraints such as the core area and shape, port locations,
macro locations and orientations, and so on, which are required for performing physical
synthesis and optimization.
Fusion Compiler™ User Guide
W-2024.09-SP3
105

<!-- page 106 -->

Chapter 2: Preparing the Design
Importing the Floorplan Information
Feedback
If you have a floorplan for your block, read in the floorplan as a DEF file, as described in
Reading DEF Files.
If you do not have a floorplan for your block, you can perform design planning and
generate a floorplan as described in the Fusion Compiler  Design Planning User Guide.
During the early stages of design process, you can use automatically-generated floorplan
information to run physical synthesis, as described in Using Automatic Floorplanning.
Reading DEF Files
To read the floorplan information from a DEF file, use the read_def  command.
fc_shell> read_def block.def
Note:
When possible, use DEF v5.8 or later, as this version supports more types of
physical objects and obstructions than previous versions.
By default, the read_def  command
•
Annotates the floorplan information onto the current block
To annotate the information onto a different block, use the -design  option to specify
the block name.
•
Preserves the existing floorplan information
In incremental mode,
◦
The placement area is imported based on the current core area and site rows in the
DEF files
◦
Physical constraints that can have only one value are overwritten by the value from
the latest DEF file; for example, port location and macro location are overwritten.
◦
Physical constraints that can have accumulated values are recomputed; that
is, core area can be recomputed based on the existing value and the site row
definitions in the latest DEF file. Placement keepouts from different DEF files
are accumulated and the final keepout geometry is computed internally during
synthesis.
To remove the existing floorplan information before annotating the floorplan information
from the DEF file, use the -no_incremental  option. In this mode, the placement area
is imported based on the site rows in the DEF files.
•
Uses rule-based name matching for macros and ports
Fusion Compiler™ User Guide
W-2024.09-SP3
106

<!-- page 107 -->

Chapter 2: Preparing the Design
Importing the Floorplan Information
Feedback
Rule-based name matching automatically resolves name differences by using the tool’s
intelligent name matching capability. By default, when rule-based name matching is
enabled, the following characters are considered equivalent:
◦
Hierarchical separators { / _ . }
For example, a cell named a.b_c/d_e is automatically matched with the string
a/b_c.d/e in the DEF file.
◦
Bus notations { [ ] __ ( ) }
For example, a cell named a [4] [5] is automatically matched with the string
a_4__5_ in the DEF file.
To disable rule-based name matching and require exact name matches between the
DEF file and the block, set the file.def.rule_based_name_matching  application
option to false.
For more information, see “Rule-Based Name Matching” in the Fusion Compiler  Data
Model User Guide.
•
Ignores any objects in the DEF file that do not exist in the block, except for PG objects
To allow new non-PG objects to be created from the DEF file, use the
-add_def_only_objects  option to specify the types of objects to create. Specify one
or more of the following keywords:
◦
cells
The tool creates the cells that exist only in the DEF file and connects their power
and ground pins as defined in the DEF file; it does not connect the signal, clock, or
tie pins even if these connections are defined in the DEF file. The tool also does not
create new hierarchical cells; any hierarchy specified in the DEF file must already
exist in the block.
◦
nets
The tool creates the signal, clock, and tie nets that exist only in the DEF file
and connects them to the ports specified in the DEF PINS section; it does not
connect the nets to any other ports or pins in the netlist even if these connections
Fusion Compiler™ User Guide
W-2024.09-SP3
107

<!-- page 108 -->

Chapter 2: Preparing the Design
Importing the Floorplan Information
Feedback
are defined in the DEF file. The tool does not create new hierarchical nets; any
hierarchy specified in the DEF file must already exist in the block.
◦
ports
The tool creates the signal, clock, and tie ports that exist only in the DEF file and
connects them to the nets specified in the DEF PINS section.
◦
all
The tool creates the non-PG cells, nets, and ports that exist only in the DEF file, as
if you had specified cells, nets, and ports.
Fixing Site Name Mismatches
If the site names used in the DEF file do not match the site names defined in the
technology file, use the -convert_sites  option to specify the site name mapping. For
example, if the DEF file uses a site named CORE, but the technology file defines only a
site named unit, use the following command to convert the site names when reading the
DEF file:
fc_shell> read_def -convert_sites { {CORE unit} } block.def
Validating DEF Files
To analyze the input DEF files before annotating the floorplan information on the block,
enable check-only mode by using the -syntax_only  option. The check-only mode
provides diagnostic information about the correctness and integrity of the DEF file. The
check-only mode does not annotate any floorplan information onto the block.
fc_shell> read_def -syntax_only block.def
 
fc_shell> check_duplicates -remove
The check_duplicates -remove  command ensures that no duplicate shapes and vias
are present in the block due to the execution of the read_def  command.
Physical Constraints Extracted From the DEF File
The read_def  command extracts physical constraint information from DEF files and
annotates it on the block. However, only the following physical constraints are extracted
and annotated:
•
Placement Area
•
Port Locations
•
Cell Locations
•
Placement Blockages
Fusion Compiler™ User Guide
W-2024.09-SP3
108

<!-- page 109 -->

Chapter 2: Preparing the Design
Importing the Floorplan Information
Feedback
•
Site Rows
•
Routing Tracks
•
Placement Bounds
•
Routing Blockages
•
Preroutes
To visually inspect the extracted physical constraints, use the layout view in the GUI. All
physical constraints extracted from the DEF file are automatically added to the layout view.
Placement Area
Placement area is computed based on the site array information.
Port Locations
For each port with the location specified in the DEF file, the tool sets the location on the
corresponding port in the block.
Note:
If the DEF file does not contain port-location information, the tool inherits the
port locations from the locations of the pad cells, as described in .
Example 1
DEF Port Location Information
PINS 2 ;
    -Out1 + NET Out1 + DIRECTION OUTPUT + USE SIGNAL +
        LAYER M3 (0 0) (4200 200) + PLACED (80875 0) N;
    -Sel0 + NET Sel0 + DIRECTION INPUT + USE SIGNAL +
        LAYER M4 (0 0)(200 200) + PLACED (135920 42475) N;
END PINS
Ports with changed names and multiple layers are supported.
Example 2
DEF Port Locations With Changed Names and Multiple Layers
PINS 2 ;
    - sys_addr\[23\].extra2 + NET sys_addr[23] + DIRECTION INPUT +USE 
 SIGNAL
    + LAYER METAL4 ( 0 0 ) ( 820 5820 ) + FIXED ( 1587825 2744180 ) N ;
    - sys_addr[23] + NET sys_addr[23] + DIRECTION INPUT + USE SIGNAL + 
 LAYER
    METAL3 ( 0 0 ) ( 820 5820 ) + FIXED ( 1587825 2744180 ) N ;
END PINS
Example 3
DEF Port Orientation Information
PINS 1;
    - OUT + NET OUT + DIRECTION INPUT + USE SIGNAL
        + LAYER m4 ( -120 0 ) ( 120 240 )
Fusion Compiler™ User Guide
W-2024.09-SP3
109

<!-- page 110 -->

Chapter 2: Preparing the Design
Importing the Floorplan Information
Feedback
        + FIXED ( 4557120 1726080 ) S ;
END PINS
Cell Locations
For each cell with a location and the FIXED attribute specified in the DEF file, the tool
sets the location on the corresponding cell in the block. Example 4 shows DEF macro
location and orientation information, where the letters E and W denote east rotation and
west rotation respectively.
Example 4
DEF Cell Location Information
COMPONENTS 2 ;
    - macro_cell_abx2 + FIXED ( 4350720 8160 ) E ;
    - macro_cell_cdy1 + FIXED ( 4800 8160 ) W ;
END COMPONENTS
Placement Blockages
The read_def  command imports hard, soft, and partial placement blockages defined in
the DEF file.
Note:
DEF versions before version 5.7 did not support partial blockages. In addition,
if your floorplanning tool creates a DEF file with DEF version 5.6, you need to
manually add the #SNPS_SOFT_BLOCKAGE  pragma to specify a soft blockage, as
shown in Example 7.
Example 5
DEF Hard Placement Blockage Information
BLOCKAGES 50 ;
...
    - PLACEMENT RECT ( 970460 7500 ) ( 3247660 129940 )
...
END BLOCKAGES
Example 6
DEF Version 5.7 Soft Placement Blockage Information
BLOCKAGES 50 ;
...
- PLACEMENT + SOFT RECT ( 970460 7500 ) ( 3247660 129940 ) ;
...
END BLOCKAGES
Example 7
DEF Version 5.6 Soft Placement Blockage Information
BLOCKAGES 50 ;
...
- PLACEMENT RECT ( 970460 7500 ) ( 3247660 129940 ) ; #SNPS_SOFT_BLOCKAGE
...
END BLOCKAGES
Fusion Compiler™ User Guide
W-2024.09-SP3
110

<!-- page 111 -->

Chapter 2: Preparing the Design
Importing the Floorplan Information
Feedback
Example 8
DEF Partial Placement Blockage Information
BLOCKAGES 50 ;
...
- PLACEMENT + PARTIAL 80 RECT ( 970460 7500 ) ( 3247660 129940 ) ;
...
END BLOCKAGES
Site Rows
Site row information in the DEF file defines the placement area.
Example 9
DEF Site Row Information
ROW ROW_0 core 0 0 N DO 838 BY 1 STEP 560 0;
Routing Tracks
The track information in the DEF file defines the routing grid for designs based on
standard cells. This information can be used during routing, and track support can
enhance congestion evaluation and reporting to make it match more closely with the
routing results.
Example 10
DEF Routing Track Information
TRACKS X 330 DO 457 STEP 660 LAYER METAL1 ;
TRACKS Y 280 DO 540 STEP 560 LAYER METAL1 ;
Placement Bounds
If REGIONS defining bounds exist in the DEF file, the read_def  command imports those
placement bounds. Also, if any cells in the related GROUP are attached to the region,
fuzzy cell matching occurs between these cells and the ones in the block.matched cells
are attached to the bounds in the following ways:
•
If there are regions in the block with the same name as in the DEF, the cells in the
related group are attached to the region by the add_to_bound  command in incremental
mode.
•
If the region does not exist in the block, it is created with the same name as in the DEF
file by applying the create_bound  command; matched cells in the related group are
also attached.
Example 11
DEF Placement Bound Information
REGIONS 1 ;
- c20_group ( 201970 40040 ) ( 237914 75984 ) + TYPE FENCE ;
END REGIONS
GROUPS 1 ;
- c20_group
     cell_abc1
     cell_sm1
     cell_sm2
Fusion Compiler™ User Guide
W-2024.09-SP3
111

<!-- page 112 -->

Chapter 2: Preparing the Design
Importing the Floorplan Information
Feedback
    + SOFT
    + REGION c20_group ;
END GROUPS
Routing Blockages
Routing blockages are extracted similar to the way that placement blockages are
extracted.
Preroutes
The tool extracts preroutes that are defined in the DEF file.
Example 12
DEF Preroute Information
SPECIALNETS 2 ;
- vdd
 + ROUTED METAL3 10000 + SHAPE STRIPE ( 10000 150000 ) ( 50000 * )
 + USE POWER ;
...
END SPECIALNETS
Using Automatic Floorplanning
During early design stages, a design often undergoes many iterations due to changes
such as adding features and macros; as a result, the floorplan contains limited or no
physical information.
Automatic floorplanning can generate high-quality floorplans and create missing physical
information early in the design cycle, which allows you to
•
Achieve better correlation between the results of RTL synthesis and design
implementation
•
Identify and fix design issues early in the design cycle
•
Generate a better starting point for place and route, eliminating costly iterations
During automatic floorplanning , the compile_fusion  command performs the following
tasks:
•
Creates the die, rows, and tracks
•
Shapes and places  voltage areas
•
Places macros
•
Places pins and I/Os
By default, the top-level floorplan is created with a core utilization of 0.7. For information
about setting constraints for automatic floorplanning, see Creating Constraints for Auto
Floorplanning.
Fusion Compiler™ User Guide
W-2024.09-SP3
112

<!-- page 113 -->

Chapter 2: Preparing the Design
Importing the Floorplan Information
Feedback
Creating Constraints for Auto Floorplanning
Use the commands and application options described in this topic to create constraints for
auto floorplanning.
Commands
Use the following two commands to set and report auto floorplanning constraints. These
two commands do not affect explicit floorplanning.
•
set_auto_floorplan_constraints
The command sets constraints, such as utilization of the floorplan to be created during
compile. For example,
fc_shell> set_auto_floorplan_constraints -core_utilization 0.8
•
report_auto_floorplan_constraints
The command reports the constraints set by the set_auto_floorplan_constraints 
command.
To specify macro placement, pin placement, and voltage area shaping constraints, use the
following commands:
•
Macro placement constraints
set_macro_constraints, create_macro_array, create_keepout_margin
•
Pin placement constraints
set_block_pin_constraints, set_individual_pin_constraints
•
Voltage area shaping constraints
set_shaping_options
Application Options
Use these application options to set up auto floorplanning.
•
compile.auto_floorplan.initialize  (default: auto)
◦
auto: Creates missing floorplan information.
The tool exits with an error when inconsistent information is provided.
◦
true: Always creates the core and boundary.
◦
false: Never creates the core and boundary; uses only existing information.
The tool exits with an error when encountering missing or inconsistent information.
Fusion Compiler™ User Guide
W-2024.09-SP3
113

<!-- page 114 -->

Chapter 2: Preparing the Design
Importing the Floorplan Information
Feedback
By default, the following objects are preserved:
◦
Existing placement of fixed macros
◦
Existing placement of pins and pads
◦
Existing shaping of voltage areas
•
compile.auto_floorplan.place_pins  (default: unplaced)
compile.auto_floorplan.place_ios  (default: unplaced)
compile.auto_floorplan.place_hard_macros  (default: unplaced)
compile.auto_floorplan.shape_voltage_areas  (default: unshaped)
◦
all: Always places and shapes objects even if they are fixed.
Unplaced and unshaped objects will always be placed and shaped.
◦
unfixed: Places and shapes objects that are not fixed.
Use the fixed information from DEF files or a Tcl floorplan, and use the
set_fixed_objects  command to modify. Unplaced and unshaped objects will
always be placed and shaped.
◦
unplaced, unshaped: Never places or shapes objects when they are already
placed.
Unplaced and unshaped objects will always be placed and shaped.
◦
none: Never places or shapes objects even if they are not already placed.
This table summarizes how the tool handles fixed, placed, and unplaced objects for
each setting of these four application options during auto floorplanning.
Application option
setting
Fixed objects
Placed objects
Unplaced objects
all
Placed and shaped
Placed and shaped
Placed and shaped
unfixed
Kept
Placed and shaped
Placed and shaped
unplaced, unshaped
Kept
Kept
Placed and shaped
none
Kept
Kept
Kept
•
compile.auto_floorplan.keep_bounds  (default: auto)
Fusion Compiler™ User Guide
W-2024.09-SP3
114

<!-- page 115 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
◦
auto: Removes existing bounds if either of the following two application options is
set to all.
compile.auto_floorplan.place_hard_macros,
compile.auto_floorplan.shape_voltage_areas
◦
true: Keeps existing bounds.
◦
false: Removes existing bounds.
•
compile.auto_floorplan.keep_placement_blockages  (default: auto)
◦
auto: Removes existing placement blockages if either of the following two
application options is set to all.
compile.auto_floorplan.place_hard_macros,
compile.auto_floorplan.shape_voltage_areas
◦
true: Keeps existing placement blockages.
◦
false: Removes existing placement blockages.
Automatic Floorplanning Example
The following example specifies constraints for automatic floorplanning:
# Application options with default settings
# set_app_options -name compile.auto_floorplan.initialize -value auto
# set_app_options -name compile.auto_floorplan.place_pins -value unplaced
# set_app_options -name compile.auto_floorplan.place_ios -value unplaced
# set_app_options -name compile.auto_floorplan.place_hard_macros \
#    -value unplaced
# set_app_options -name compile.auto_floorplan.shape_voltage_areas \
#    -value unshaped
 
# Constraint settings for automatic floorplanning
set_auto_floorplan_constraints -core_utilization 0.75 -side_ratio {1 2}
set_macro_constraints -preferred_location {0 0} RAM0
set_block_pin_constraints -self -sides {1 3}
set_individual_pin_constraints -ports [get_ports reset] -side 1
set_shaping_options -guard_band_size 2
Setting Up Multivoltage Designs
The following topics describe the tasks you need to perform when setting up multivoltage
designs:
•
Applying the Multivoltage Power Intent
•
Preparing the Power Network
Fusion Compiler™ User Guide
W-2024.09-SP3
115

<!-- page 116 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
•
Defining Voltage Areas
•
Inserting Multivoltage Cells
•
Controlling the Placement of Multivoltage Cells
•
Enabling Improved Buffering for Multivoltage Nets
•
Analyzing Multivoltage Information
Applying the Multivoltage Power Intent
To learn about applying the multivoltage power intent, see
•
Loading and Applying UPF Information
•
Using Incomplete UPF Information
•
Specifying UPF Constraints for Physical-Only Cells
•
Saving UPF Information
Loading and Applying UPF Information
To load the power intent and apply it to a multivoltage design,
1. Read the UPF file by using the load_upf  command.
fc_shell> load_upf block.upf
2. If you are using the golden UPF flow and have a name-mapping file, read the file by
using the read_name_map  command.
fc_shell> read_name_map block.nmf
3. (Optional) Verify the UPF consistency and identify any PG conflicts among the netlist,
floorplan, and power intent.
To verify the UPF consistency and identify PG conflicts, use the resolve_pg_nets 
-check_only  command. This command identifies any issues and reports the changes
that are made to resolve these issues when you commit the power intent. If you prefer
to resolve the issues differently, you can use manual editing commands to resolve the
issues before running the commit_upf  command.
4. Commit the power intent by using the commit_upf  command.
fc_shell> commit_upf
The commit_upf  command performs global checks for UPF consistency; resolves PG
conflicts among the netlist, floorplan, and UPF specification; and associates power
strategies with existing multivoltage cells. For more information about associating
Fusion Compiler™ User Guide
W-2024.09-SP3
116

<!-- page 117 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
power strategies with existing multivoltage cells, see Associating Power Strategies
With Existing Multivoltage Cells.
5. Report the associations made for the multivoltage cells by using the report_mv_path 
command.
If the tool failed to associate any multivoltage cells, the command reports the causes
for these failures. You must successfully commit the power intent before you continue
with the design flow.
Note:
After successfully running the commit_upf  command, the tool issues an
error message if you try to use additional UPF commands, except for the
set_related_supply_net, connect_supply_net, set_design_attributes,
set_port_attributes, find_objects, and set_scope  commands. To modify
the power intent after running the commit_upf  command, you must remove the
existing UPF specification by using the reset_upf  command and then reload
the power intent.
Using Incomplete UPF Information
The Early Data Check Manager allows you to check designs for power and multivoltage
issues early in the design cycle. You can configure different error conditions in different
ways. The tool provides comprehensive reports about the data checks. The general flow is
as follows:
1. Use the set_early_data_check_policy  command to define the global violation
handling policy for data checks.
2. Proceed with your tool flow. The tool detects and responds to violations throughout the
flow.
3. Use the report_early_data_checks  command to obtain a report about all violations
or specific data checks.
4. Use the get_early_data_check_records  command to get a Tcl collection of
violations that can be used in other commands.
5. Use the write_early_data_check_config  command to save the settings in a file for
future use.
6. Use the remove_early_data_check_records  command to clear the data in
preparation for another iteration.
For more information about the Early Data Check Manager, see the Fusion Compiler Data
Model User Guide.
For a list of power and multivoltage data checks, see the Fusion Compiler Multivoltage
User Guide.
Fusion Compiler™ User Guide
W-2024.09-SP3
117

<!-- page 118 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
Specifying UPF Constraints for Physical-Only Cells
The UPF constraints for physical-only cells can cause issues when the UPF file is
read into other tools that do not support physical-only cells, such as verification tools.
Therefore, surround the UPF constraints for physical-only cells with the syntax shown in
the following example:
if {[info exists snps_handle_physical_only] && \
                          $snps_handle_physical_only} {
 
  /* Supply net connections for filler cells */
   connect_supply_net VDDS -ports [get_pins FILLER*/VDD]
 
}
By default, the snps_handle_physical_only  variable is set to true  in the Fusion
Compiler  tool. Therefore, when you load and commit the UPF file, the constraints are
applied to the physical-only cells.
When you save a UPF file with the save_upf  command, the tool uses the same
syntax for the user-specified and tool-derived UPF constraints for physical-only cells.
Therefore, these UPF constraints are ignored by any tool that does not have the
snps_handle_physical_only  variable set to true.
To create a UPF file that contains commands only for specific types of cells, use the
-include  or -exclude  option with the save_upf  command. These options accept
arguments such as diode_cells, pad_cells, and physical_only_cells. See the
save_upf  command man page for the complete list of arguments.
Command filtering for specified cell types applies to the connect_supply_net,
set_related_supply_net, create_power_domain, and set_isolation  commands. You
can apply command filtering to both block-level and full-chip UPF files.
Saving UPF Information
During physical implementation, the tool updates the power intent of the design. To
generate an updated UPF file, use the save_upf  command. You can use this UPF file in
the subsequent steps of the design flow.
The save_upf  command separates the UPF commands based on the input UPF file, and
adds a comment indicating the input UPF file and the time it was loaded.
Assume you load, commit, and save UPF information as shown in the following example
script:
load_upf top_1.upf
load_upf top_2.upf
load_upf top_3.upf
commit_upf
save_upf top.upf
Fusion Compiler™ User Guide
W-2024.09-SP3
118

<!-- page 119 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
The resulting top.upf file contains the following information:
## Start - load_upf top_1.upf on Wed Oct 26 17:03:18 2016
…
…
## End - load_upf
## Start - load_upf top_2.upf on Wed Oct 26 17:03:49 2016
…
…
## End - load_upf
## Start - load_upf top_3.upf on Wed Oct 26 17:04:22 2016
…
…
## End - load_upf
Preparing the Power Network
To learn about preparing the power network for physical implementation, see
•
Creating Logical Power and Ground Connections
•
Creating Floating Logical Supply Nets
Creating Logical Power and Ground Connections
After you read in the design, you must ensure that there are logical connections
between the power and ground nets and the power, ground, and tie-off pins on the
cells in your design. If your design does not already have these connections, use the
connect_pg_net  command to create them. This command creates the logical power and
ground connections for leaf cells, hierarchical cells, and physical-only cells in both single-
voltage and multivoltage designs.
Before creating the logical power and ground connections, you must resolve any PG
conflicts among the netlist, floorplan, and UPF specification.
•
For multivoltage designs, the conflicts are resolved when you commit the power intent,
as described in Loading and Applying UPF Information.
•
For single-voltage designs, you must run the resolve_pg_netx  command to resolve
the conflicts. Note that the UPF specification for a single-voltage design is the default
power domain generated by the read_verilog  command.
If your design contains unmapped instances, the tool issues an information message to
indicate that only mapped instances are connected.
Fusion Compiler™ User Guide
W-2024.09-SP3
119

<!-- page 120 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
The connect_pg_net  command operates in two modes:
•
Automatic
In automatic mode, the command derives all power and ground nets, power and
ground pins, tie-off pins, and connections from the UPF specification. If the supply nets
do not exist, the tool creates them.
To create the logical power and ground connections in automatic mode, use the
-automatic  option with the connect_pg_net  command.
•
Manual
In manual mode, the command makes the connections that you specify. If a specified
pin or port has an existing connection, the tool removes the existing connection and
then creates the specified connection. The tool verifies that the connections match
the power intent. If it finds a mismatch, the tool issues a warning but still creates the
connection.
To create logical power and ground connections in manual mode, use the -net  option
to specify the power or ground net and specify the pins and ports to be connected to
that net as an argument to the command. For example, to connect the VDD power net
to all pins named vdd and the VSS ground net to all pins named vss, use the following
commands:
fc_shell> connect_pg_net -net VDD [get_pins */vdd]
fc_shell> connect_pg_net -net VSS [get_pins */vss]
To connect PG nets to power and ground pins only, use the -pg  option. To connect PG
nets to tie-off pins only, use the -tie  option. By default, if neither option is specified,
the tool makes connections to all power, ground, and tie-off pins. These options cannot
be used with an object list or with the -create_nets_only  and -net  options.
Regardless of the command options used, the tool always creates connections
required to build a complete PG netlist structure, such as top-level PG ports and
intermediate hierarchical PG pins.
Fusion Compiler™ User Guide
W-2024.09-SP3
120

<!-- page 121 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
Creating Floating Logical Supply Nets
A floating logical supply net is a power or ground net that is not connected to any logical
pin or port in the block. For example, a power feedthrough net created during power
planning is a floating supply net.
To create a floating supply net with the connect_pg_net  command, use the following
steps:
1. Specify the supply net type in the UPF file by using the supply_net_pg_type  attribute,
as shown in the following UPF file example:
…
create_supply_net VDD
…
…
set_design_attributes -elements VDD \
   -attribute supply_net_pg_type power
…
2. Enable floating supply nets by setting the mv.pg.create_floating_pg  application
option to true  before you create supply nets with the connect_pg_net  command, as
shown in the following script example:
…
…
# Apply the UPF
load_upf  $upf_input_file_name
commit_upf
…
…
# create logical supply nets
set_app_options  -as_user_default \
    -name mv.pg.create_floating_pg -value true
connect_pg_net -automatic
…
check_mv_design
The tool creates the logical supply nets in the topmost hierarchy of the current UPF scope
for domain-independent supply nets. For domain-dependent supply nets, the tool creates
the logical supply nets in the topmost hierarchy of the domain.
The tool does not create a logical supply net in the following situations:
•
There is a conflict between the connection and the supply net type specified with the
supply_net_pg_type  attribute.
•
The supply net is connected to a PG pin of an instance.
•
The connect_pg_net  command is not specified in the current or parent physical
hierarchy.
Fusion Compiler™ User Guide
W-2024.09-SP3
121

<!-- page 122 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
Defining Voltage Areas
A voltage area is a physical placement area for the cells associated with a power domain.
For multivoltage designs, the power domains are defined in the UPF specification. For
single-voltage designs, the tool creates a default power domain when you read the Verilog
netlist and associates it with a default voltage area, which comprises the core area of the
block.
The placer treats a voltage area the same as an exclusive move bound; it must place the
cells in a voltage area within a specified region and it must place all other cells outside of
the voltage area. Voltage areas can be rectangular or rectilinear. In addition, they can be
disjoint, nested, or overlapping. For overlapping voltage areas, the effective shape of each
voltage area is determined by the stacking order of the voltage area shapes.
To define a voltage area, use the create_voltage_area  command. When you define
a voltage area, at a minimum, you must specify the power domains associated with the
voltage area. To specify the power domains, use the -power_domains  option. You can
specify one or more power domains; however, all specified power domains must have the
same primary supply net. If you specify a single power domain, the name of the voltage
area is derived from the name of the power domain. If you specify multiple power domains,
you must specify a name for the voltage area by using the -name  option.
A voltage area consists of one or more rectangular or rectilinear shapes, which can
be abutted, disjoint, or overlapping. To define the boundaries of these shapes, use
the -region  option with the create_voltage_area  command (if you are creating a
new voltage area) or the create_voltage_area_shape  command (if you are adding
shapes to an existing voltage area). Note that you can specify one or more shapes
when using the create_voltage_area  command, but only a single shape in each
create_voltage_area_shape  command.
•
To specify the boundary of a rectangle shape, use the following format to specify its
lower-left and upper-right corners:
{{llx lly} {urx ury}}
•
To specify the boundary of a rectilinear shape, use the following format to specify the
coordinates of its vertices:
{{x1 y1} {x2 y2} {x3 y3} {x4 y4} ...}
If a voltage area consists of multiple abutting or overlapping shapes, you can merge the
shapes into a minimum set of disjoint shapes based on the stacking order of the shapes.
For information about how to merge the voltage area shapes, see Merging Voltage Area
Shapes.
The tool also uses the stacking order to resolve overlapping shapes from different
voltage areas. For information about resolving overlapping voltage areas, see Resolving
Overlapping Voltage Areas.
Fusion Compiler™ User Guide
W-2024.09-SP3
122

<!-- page 123 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
To ensure that no shorts occur at the boundaries of the voltage areas, you can define
guard bands for the voltage areas, which act as hard keepout margins surrounding the
voltage areas. If you define guard bands for a voltage area shape, the guard bands are
included in the effective boundary of the shape; however, they are not included in the
effective placement area of the voltage area. For information about defining guard bands,
see Defining Guard Bands.
To modify an existing voltage area, use the set_voltage_area  command, as described in
Modifying Voltage Areas.
Multivoltage designs typically have power domains that are shut down and powered up
during the operation of the chip while other power domains remain powered up. When
dealing with shutdown domains, there can be some situations in which certain cells in the
shutdown portion need to continuously stay active, such as for implementing retention
registers, isolation cells, retention control paths, and isolation enable paths. These cells
are referred to as always-on cells. To define a special placement area for always-on cells
(an always-on well) within a voltage area, define an exclusive move bound within the
boundary of the voltage area. For information about defining exclusive move bounds, see
Defining Move Bounds.
After creating the voltage areas, run the check_mv_design  command to verify that the
design does not have any multivoltage violations.
Merging Voltage Area Shapes
To merge the voltage area shapes into a minimum set of disjoint shapes, use the
-merge_regions  option with the create_voltage_area, create_voltage_area_shape,
or set_voltage_area  command.
•
When you use the create_voltage_area -merge_regions  command, the merges
the shapes specified with the -region  option.
•
When you use the create_voltage_area_shape -merge_regions  command, the
merges the shape specified with the -region  option and the existing shapes of the
specified voltage area.
•
When you use the set_voltage_area -merge_regions  command, the tool merges
all existing shapes of the specified voltage area.
The tool merges the voltage area shapes based on their stacking order. By default, the
stacking order is the order in which you define the shapes, with the last shape defined on
top. The merged shape replaces the top shape of a set of abutting or overlapping shapes;
the other shapes in the set are removed and are no longer associated with the voltage
area.
Fusion Compiler™ User Guide
W-2024.09-SP3
123

<!-- page 124 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
For example, assume that you use the following command to create a voltage area
comprising three rectangle shapes, as shown on the left side of Figure 15.
fc_shell> create_voltage_area -power_domains {PD1} \
   -region { {{0 0} {10 10}} {{10 0} {30 10}} {{15 5} {35 15}} }
{PD1}
fc_shell> get_voltage_area_shapes -of_objects PD1
{VOLTAGE_AREA_SHAPE_1 VOLTAGE_AREA_SHAPE_2 VOLTAGE_AREA_SHAPE_3}
After you use the -merge_regions  option to merge these shapes, the voltage area
consists of a single rectilinear shape, as shown on the right side of Figure 15. The merged
voltage area shape is named VOLTAGE_AREA_SHAPE_3, which was the last voltage
area shape defined when the voltage area was created.
fc_shell> set_voltage_area PD1 -merge_regions
Information: Merging abutted and overlapping shapes in voltage_area 
 'PD1'. (NDMUI-154)
1
fc_shell> get_voltage_area_shapes -of_objects PD1
{VOLTAGE_AREA_SHAPE_3}
Figure 15
Merging Voltage Area Shapes
To report the stacking order of the voltage area shapes, use the report_voltage_areas 
-verbose  command.
To modify the stacking order of the voltage area shapes, use the
set_voltage_area_shape  command, as described in Modifying the Stacking Order.
Resolving Overlapping Voltage Areas
If voltage area shapes from two or more voltage areas overlap, either completely or
partially, the tool uses the stacking order of the shapes to determine the effective shapes
of the voltage areas. By default, the stacking order is the order in which you define the
shapes, with the last shape defined on top. The tool assigns the overlapped region to the
voltage area associated with the top shape. Unlike merging shapes within a voltage area,
when the tool resolves overlapping shapes from different voltage areas, it does not remove
any shapes; only the interpretation of the shapes changes.
Fusion Compiler™ User Guide
W-2024.09-SP3
124

<!-- page 125 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
For example, assume you want to create nested voltage areas, as shown in Figure 16.
Figure 16
Nested Voltage Areas
To generate these effective voltage areas, you must specify the outer voltage area first,
followed by the inner voltage area, so that the voltage area shape for the inner voltage
area is on top:
fc_shell> create_voltage_area -power_domains PD1 \
   -region { {0 0} {30 30} }
{PD1}
fc_shell> create_voltage_area -power_domains PD2 \
   -region { {10 10} {20 20} }
{PD2}
fc_shell> get_attribute -objects [get_voltage_areas PD2] \
   -name effective_shapes
{{10.0000 10.0000} {20.0000 20.0000}}
fc_shell> get_attribute -objects [get_voltage_areas PD1] \
   -name effective_shapes
{{0.0000 0.0000} {10.0000 0.0000} {10.0000 20.0000} {20.0000 20.0000} 
 {20.0000 10.0000} {10.0000 10.0000} {10.0000 0.0000} {30.0000 0.0000} 
 {30.0000 30.0000} {0.0000 30.0000}}
If you specify the inner voltage area first, the shape for the outer voltage area is on top
and it masks the inner voltage area, so it is ignored by the tool, as shown in the following
example:
fc_shell> create_voltage_area -power_domains PD2 \
   -region { {10 10} {20 20} }
{PD2}
fc_shell> create_voltage_area -power_domains PD1 \
   -region { {0 0} {30 30} }
{PD1}
fc_shell> get_attribute -objects [get_voltage_areas PD2] \
   -name effective_shapes
fc_shell> get_attribute -objects [get_voltage_areas PD1] \
Fusion Compiler™ User Guide
W-2024.09-SP3
125

<!-- page 126 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
   -name effective_shapes
{{0.0000 0.0000} {30.0000 30.0000}}
To report the stacking order of the voltage area shapes, use the report_voltage_areas 
-verbose  command.
To modify the stacking order of the voltage area shapes, use the
set_voltage_area_shape  command, as described in Modifying the Stacking Order.
Modifying the Stacking Order
You can modify the stacking order of the voltage area shapes by using the
set_voltage_area_shape  command.
•
To raise a voltage area shape one position, use the -raise  option.
•
To lower a voltage area shape one position, use the -lower  option.
•
To move a voltage area shape to the top, use the -top  option.
•
To move a voltage area shape to the bottom, use the -bottom  option.
•
To move a voltage area shape directly above another shape, use the -above  option.
•
To move a voltage area shape directly below another shape, use the -below  option.
Defining Guard Bands
Guard bands define hard keepout margins surrounding the voltage areas in which no cells,
including level shifters and isolation cells, can be placed. The guard bands guarantee
that the cells in different voltage areas are separated so that power planning does not
introduce shorts.
By default, voltage areas do not have guard bands. To define guard bands, use the
-guard_band  option with the create_voltage_area  or create_voltage_area_shape 
command to specify the horizontal and vertical guard band width for each shape specified
in the -region  option. The horizontal guard band width applies to all vertical edges of
the voltage area, while the vertical guard band width applies to all horizontal edges of the
voltage area.
Note:
If you also use the -merge_regions  option, you must specify the guard band
widths for each disjoint shape after merging. You would typically use this option
only when all the shapes to be merged are abutted or overlapping and therefore
merge into a single shape.
The effective boundary of a voltage area shape includes its guard band; however, the
effective placeable area of the shape does not.
Fusion Compiler™ User Guide
W-2024.09-SP3
126

<!-- page 127 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
For example, Figure 17  shows the guard band around the PD1 voltage area that is defined
by the following command:
fc_shell> create_voltage_area -power_domains PD1 \
  -region {{0 0} {30 0} {30 10} {40 10} {40 30} {20 30} {20 25} {0 25}} \
  -guard_band { {3 1} }
Figure 17
Voltage Area Guard Band
To determine the effective guard bands for abutting or overlapping shapes associated with
the same voltage area, the tool merges the shapes as described in Merging Voltage Area
Shapes and then applies the guard bands defined for the top shape to the merged shape.
For example, assume that you use the following command to define guard bands for the
voltage area shapes shown on the right side of Figure 15:
fc_shell> create_voltage_area -power_domains {PD1} \
   -region { {{0 0} {10 10}} {{10 0} {30 10}} {{15 5} {35 15}} } \
   -guard_band { {1 1} {3 3} {3 1} }
{PD1}
In this case, the effective guard band is the same as the guard band shown in Figure 17,
which is the guard band defined for the merged shape.
To determine the effective placement areas and guard bands for overlapping shapes
associated with different voltage areas, the tool uses the effective boundaries to resolve
the shapes as described in Resolving Overlapping Voltage Areas. The top shape retains
it placement area and guard band; the effective placement area and guard bands of lower
shapes does not include the overlapping region. Note that if abutting shapes have guard
bands, they are no longer abutting, but overlapping, due to the effective boundary that
includes the guard bands.
For example, assume that you use the following commands to define guard bands for the
voltage areas shown in Figure 16:
fc_shell> create_voltage_area -power_domains PD1 \
   -region {{0 0} {30 30}} -guard_band { {2 2} }
{PD1}
fc_shell> create_voltage_area -power_domains PD2 \
   -region {{10 10} {20 20}} -guard_band { {2 2} }
{PD2}
Fusion Compiler™ User Guide
W-2024.09-SP3
127

<!-- page 128 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
In this case, the effective placement area of PD1 is reduced by the effective boundary of
PD2, which includes its guard band, as shown in Figure 18.
Figure 18
Effective Boundaries of Overlapping Voltage Areas
Defining Gas Stations
Gas stations are small voltage areas that are created for the purpose of minimizing the
use of dual-rail buffers on physical feedthrough paths. Only single-rail repeaters are
allowed in gas stations, and only optimization steps can add cells to gas stations.
You create gas stations by using the create_voltage_area  command during the design
planning stage. The tool recognizes gas stations automatically and uses them by trading
off the cost of a routing detour with the cost of using a dual-rail cell.
Use the -nwell  and -pwell  options of the create_voltage_area  command to specify
n-well and p-well supply nets for a voltage area. Defining well supplies for gas station
voltage areas provides flexibility for using gas stations for different design styles. If you do
not use these options for a voltage area, the well bias values are assumed to be the same
as the domain supply values.
The report_voltage_areas  command lists the n-well and p-well supply nets regardless
of whether they are explicitly set.
Querying Voltage Areas
You can query the following information about voltage areas:
•
The voltage areas in the current block
To create a collection of voltage areas in the current block, including the default voltage
area, use the get_voltage_areas  command.
•
Detailed information about the voltage areas
Fusion Compiler™ User Guide
W-2024.09-SP3
128

<!-- page 129 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
To display detailed information about voltage areas, including the default voltage area,
use the report_voltage_areas  command.
To include information about the voltage area shapes that comprise each voltage area,
use the -verbose  option with the report_voltage_areas  command.
•
Effective placement area of a voltage area
To display the effective placement area of a voltage area, query the
effective_shapes  attribute of the voltage area.
•
Effective guard bands of a voltage area
To display the effective guard bands of a voltage area, query the
effective_guard_band_boundaries  attribute of the voltage area. Note that you can
also query this attribute for individual voltage area shapes.
Modifying Voltage Areas
After you have created voltage areas, you can make the following modifications to a
voltage area:
•
Change the power domains associated with the voltage area
To change the power domains associated with a voltage area, use the
-add_power_domains  and -remove_power_domains  options with the
set_voltage_area  command.
•
Change the voltage area name
To change the name of the voltage area, use the -name  option with the
set_voltage_area  command.
•
Change the voltage area region
To add shapes to a voltage area, use the create_voltage_area_shape  command.
To remove shapes from a voltage area, use the remove_voltage_area_shapes 
command.
Controlling Physical-Feedthrough Nets in Voltage Areas
A net is considered to be native to a voltage area if one or more segments of that net are
in a logical hierarchy of that voltage area. If a net must physically route over a nonnative
voltage area, then it is a physical feedthrough net of that voltage area, as shown in the
following figure.
Fusion Compiler™ User Guide
W-2024.09-SP3
129

<!-- page 130 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
Figure 19
Physical-Feedthrough Nets of Voltage Areas
VA0 (PD0 )
VA1 (PD1)
N1
Top (PD0)
Block1 (PD1)
N1
Physical view
Logical view
By default, physical-feedthrough nets are allowed in voltage areas. To prevent
physical-feedthrough nets in a voltage area, define a voltage area rule using the
create_voltage_area_rule -allow_pass_through false  command, as shown in the
following example:
fc_shell> create_voltage_area_rule -allow_pass_through false \
   -name VA1_rule -voltage_areas VA1
With this rule, the N1 net detours around the VA1 voltage area, as shown in Figure 20.
Figure 20
Physical-Feedthrough Nets Disabled for a Voltage Area
VA0
N1
VA1
By default, optimization does not insert buffers on physical-feedthrough nets of voltage
areas. Inserting a buffer on a physical-feedthrough net can cause a mismatch between the
Fusion Compiler™ User Guide
W-2024.09-SP3
130

<!-- page 131 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
logical and physical view of the buffer. The tool resolves such mismatches by supporting
the following types of optimization for such nets:
•
Physical-feedthrough buffering
During physical-feedthrough buffering the tool performs the following:
1. Inserts buffers in the logical hierarchy of its drivers or loads and applies the power
domain of the nonnative voltage area on the buffer using power-domain-on-instance
(PDOI) constraints
2. Places the buffers within the nonnative voltage area
To allow physical-feedthrough buffering, use the create_voltage_area_rule 
-allow_physical_feedthrough true  command, as shown in the following example:
fc_shell> create_voltage_area_rule \
   -allow_physical_feedthrough true \
   -name VA1_rule -voltage_areas VA1
•
Logical-feedthrough buffering
During logical-feedthrough the tool performs the following:
1. Adds buffers in the logical hierarchy corresponding to the nonnative voltage area
2. Places the buffers within the nonnative voltage area
To allow logical-feedthrough buffering, use the create_voltage_area_rule 
-allow_logical_feedthrough true  command. To specify
logical hierarchies in which feedthrough buffers are allowed or not
allowed, use the -include_logical_feedthrough_hierarchy  or
-exclude_logical_feedthrough_hierarchy  option, respectively.
The following example enables logical-feedthrough buffering for the VA1 voltage area
and limits the feedthrough buffers to only the U1 and U2 hierarchical cells:
fc_shell> create_voltage_area_rule \
   -allow_logical_feedthrough true \
   -include_logical_feedthrough_hierarchy {U1 U2}\
   -name VA1_rule -voltage_areas VA1
The following example enables logical-feedthrough buffering for the VA2 voltage area
and excludes the U3 hierarchical cell from feedthrough buffering:
fc_shell> create_voltage_area_rule \
   -allow_logical_feedthrough true \
   -exclude_logical_feedthrough_hierarchy {U3}\
   -name VA2_rule -voltage_areas VA2
Fusion Compiler™ User Guide
W-2024.09-SP3
131

<!-- page 132 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
Note:
To add a logical-feedthrough buffer to a lower-level block, the tool has to
add new boundary ports to that block. Therefore, freezing the boundary of
a block by using the set_freeze_ports  command prevents the tool from
adding a logical-feedthrough buffer to that block.
Figure 21
Difference in the Logical View After Physical- and Logical-Feedthrough Buffering
To create a default rule that applies to all voltage areas that do not have a specific rule,
use the create_voltage_area_rule  command with the -default_rule  option, as
shown in the following example:
fc_shell> create_voltage_area_rule -default_rule \
   -allow_physical_feedthrough true
If a voltage area does not have a specific rule, and there is no default
rule, feedthrough buffering for that voltage area is controlled by the
opt.common.allow_physical_feedthrough  application option setting.
To report voltage area rules, use the report_voltage_area_rules  command. To remove
voltage area rules, use the remove_voltage_area_rules  command.
Removing Voltage Areas
To remove voltage areas from a block, use the
remove_placement_blockage comandcomandsremove_placement_blockageremove_voltage_areas  command. To
remove all voltage areas from a block, use the -all  option. To remove specific voltage
areas from a block, specify the voltage area names.
Fusion Compiler™ User Guide
W-2024.09-SP3
132

<!-- page 133 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
Inserting Multivoltage Cells
A multivoltage design requires special multivoltage cells, such as level shifters and
isolation cells, at the interface between power domains. Level shifters are required
between power domains that operate at different voltage levels, while isolation cells
are required between power domains that are in different states (powered-down versus
always-on or powered-up).
Inserting Level Shifters
Level-shifter cells function as the interface between power domains that operate at
different voltage levels. These cells ensure that the output transition of a driver can cause
the receiving cell to switch even though the receiver is operating at a different voltage
level.
To insert level shifters in the current block, use the create_mv_cells  command. The
tool inserts the level shifters using the cell mapping and strategy defined in the UPF
specification. When the tool inserts a level shifter, it sets a
atributesize_onlysize_only atributesize_only  attribute on the level
shifter and a
atributesdont_touchdont_touch atributedont_touch  attribute on the port-to-level-shifter net.
By default, the command inserts cells only from the generic library. If you use the -mapped 
option with the create_mv_cells  command, the command inserts cells only from the
user-provided logic library and issues an error if a suitable cell is not available.
If the tool does not insert a level-shifter cell, you can use the analyze_mv_design 
-level_shifter  command to obtain more information. If you specify a net or pin with the
-through  option, the report lists the power domains and related supplies for the driver
and load sides of the net or pin, along with error messages that indicate why a level-shifter
cell was not inserted. The report includes errors about the specific insertion point as well
as errors that are applicable to the entire path through the net or pin specified with the
-through  option.
Inserting Isolation Cells
Isolation cells are used to selectively shut off the input side of the voltage interface of a
power domain; they do not shift the voltage. Isolation cells should be instantiated at the
RTL level to prevent formal verification errors. However, you can also insert them using the
Fusion Compiler  tool.
To insert isolation cells in the current block, use the create_mv_cells  command. The
tool inserts the isolation shifters using the cell mapping and strategy defined in the UPF
specification. When the tool inserts an isolation cell, it sets a
atributesize_onlysize_only atributesize_only  attribute on the
level shifter and a
atributesdont_touchdont_touch atributedont_touch  attribute on the port-to-level-shifter net.
By default, the command inserts cells only from the generic library. If you use the -mapped 
option with the create_mv_cells  command, the command inserts cells only from the
user-provided logic library and issues an error message if a suitable cell is not available.
Fusion Compiler™ User Guide
W-2024.09-SP3
133

<!-- page 134 -->

Chapter 2: Preparing the Design
Setting Up Multivoltage Designs
Feedback
Associating Power Strategies With Existing Multivoltage Cells
The Fusion Compiler  tool automatically associates power strategies with existing
multivoltage cells when you run the associate_mv_cells  or commit_upf  command. If
this automatic association is not correct, you can manually modify the associations by
using the set_power_strategy_attribute  command. To determine the power strategies
for a power domain, use the get_power_strategies  command.
Controlling the Placement of Multivoltage Cells
A net that connects a multivoltage cell, such as a level-shifter cell or an isolation cell, to
at least one cell in another voltage area is referred to as a multivoltage net. To reduce the
length of multivoltage nets, enable advanced multivoltage cell placement by setting the
place.coarse.enable_advanced_mv_cell_placement  application option to true.
When you enable this feature, the tool reduces the length of the multivoltage nets
by placing the multivoltage cells closer to the voltage area boundaries. To optimize
multivoltage nets, the tool uses dual-rail buffers. By reducing the length of multivoltage
nets, the tool can reduce the number of dual-rail buffers used during optimization and
prevent unoptimized multivoltage nets due to the unavailability of dual-rail buffers.
Enabling Improved Buffering for Multivoltage Nets
Multivoltage nets are nets that logically or physically cross over more than one
voltage area. You can enable the use of improved buffering techniques for fixing
logical DRC violations on such nets during preroute optimization by setting the
opt.buffering.enable_hierarchy_mapping  application option to true.
This application option affects the compile_fusion  and clock_opt  commands. Enabling
this feature reduces the number of buffers used to fix logical DRC violations. However, it
can slightly increase the total negative slack or number of hold violations.
Analyzing Multivoltage Information
To ensure that the design does not have any multivoltage design violations, use the
check_mv_design  command.
You can restrict the types of rules to check with the check_mv_design  command. For
example, the -isolation  option specifies to check isolation strategy and isolation cell
rules, while the -pg_pin  option specifies to check rules associated with PG pins.
To report multivoltage information for your design, use the commands shown in the
following table.
Fusion Compiler™ User Guide
W-2024.09-SP3
134

<!-- page 135 -->

Chapter 2: Preparing the Design
Specifying Timing Constraints and Settings
Feedback
Table 6
Commands for Reporting Multivoltage Information
To do this
Use this command
Report a summary of multivoltage information
report_mv_design
Report information about the multivoltage cells
report_mv_cells
Report information about the multivoltage library cells
report_mv_lib_cells
Report paths with multivoltage constraints and the
associated multivoltage cells
report_mv_path
Report the power domains
report_power_domains
Check whether the specified power domains are
equivalent
check_equivalent_power_domains
Display a list of equivalent power domains
get_equivalent_power_domains
Report the voltage areas
report_voltage_areas
Specifying Timing Constraints and Settings
Timing constraints describe the timing requirements of a design. An essential part of
timing constraints are accurately specified clocks and clock effects, such as latency and
uncertainty. When you specify clocks, the tool automatically constrains the paths between
the registers driven by these clocks. However, you can change the default behavior of
these timing paths by specifying timing exceptions such as paths that should not be
analyzed (false paths), paths that require multiple clock cycles (multicycle paths), and so
on. In addition, you can constrain the boundary timing paths by specifying input and output
delays for input and output ports.
The Fusion Compiler  tool uses on-chip variation (OCV) mode to perform timing analysis,
which models the effects of variation in operating conditions across the chip. This mode
performs a conservative timing analysis that allows both minimum and maximum delays to
apply to different paths at the same time. For a setup check, it uses maximum delays for
the launch clock path and data path and minimum delays for the capture clock path. For a
hold check, it uses minimum delays for the launch clock path and data path and maximum
delays for the capture clock path.
A block might operate under several different conditions, such as different temperatures
and voltages, and might operate in several different functional modes. For timing analysis,
each set of conditions is represented by a corner  and each functional mode is represented
by a mode. A scenario  is a combination of a corner and mode used to perform timing
analysis and optimization. Before you start working with a block, you must define the
modes, corners, and scenarios that are used for the block, as well as the delay calculation
Fusion Compiler™ User Guide
W-2024.09-SP3
135

<!-- page 136 -->

Chapter 2: Preparing the Design
Specifying Logical Design Rule Constraints
Feedback
model and routing layers to use. The routing layer information you specify is used for RC
estimation during timing analysis.
For detailed information about specifying
•
Clock and clock effects, see the “Defining Clocks” topic in the Fusion Compiler  Timing
Analysis User Guide.
•
Exceptions for timing paths and constraints for boundary paths, see the “Constraining
Timing Paths” topic in the Fusion Compiler  Timing Analysis User Guide.
•
Modes, corners, and scenarios, see the “Defining Modes, Corners, and Scenarios”
topic in the Fusion Compiler  Timing Analysis User Guide.
•
Operating conditions and on-chip variation (OCV) related settings, see the “Specifying
Operating Conditions” topic in the Fusion Compiler  Timing Analysis User Guide.
•
Parasitic information for RC estimation and extraction, see the “Performing Parasitic
Extraction” topic in the Fusion Compiler  Timing Analysis User Guide.
•
Routing layers, see Specifying the Routing Resources.
Specifying Logical Design Rule Constraints
Minimum capacitance, maximum capacitance, and maximum transition are logical design
rule constraints that your design must meet to function as intended. They are technology-
specific restrictions that are specified in the logic libraries. However, you can specify more
restrictive design rule constraints by using the constraint commands given in Table 7.
During optimization, the Fusion Compiler  tries to meet the design rule constraints, even if
it means violating optimization constraints such as timing, power, and area goals; these
design rule constraints have a higher priority. After optimization, you can use the reporting
commands given in Table 7 to identify design rule constraint violations in a block.
Table 7
Design Rule Commands
To do this
Use this command
Specify the minimum allowed capacitance for input ports,
library cell pins, leaf cell pins, clocks, or blocks
set_min_capacitance
Specify the maximum allowed capacitance for input ports,
library cell pins, leaf cell pins, clocks, or blocks
set_max_capacitance
Specify the maximum allowed signal transition time for
input ports, library cell pins, leaf cell pins, clocks, or blocks
set_max_transition
Remove a user-specified minimum capacitance constraint
remove_min_capacitance
Fusion Compiler™ User Guide
W-2024.09-SP3
136

<!-- page 137 -->

Chapter 2: Preparing the Design
Specifying Clock Gating Constraints
Feedback
Table 7
Design Rule Commands  (Continued)
To do this
Use this command
Remove a user-specified maximum capacitance constraint
remove_max_capacitance
Remove a user-specified maximum transition constraint
remove_max_transition
Report minimum capacitance constraint violations
report_constraints -min_capacitance
Report maximum capacitance constraint violations
report_constraints -max_capacitance
Report maximum transition constraint violations
report_constraints -max_transition
Specify the connection requirements for the network that is
connected to the specified ports or library cell pins
For ports:
   set_connection_class
For pins:
   set_attribute \
      -name connection_class
Note:
The maximum fanout design rule constraint is not honored by the Fusion
Compiler  tool. However, you can specify a maximum fanout for the data paths
in a block by using the opt.common.max_fanout  application option. This is a
soft optimization constraint. During optimization the tool tries to ensure that data
path cells do not drive more than the specified maximum fanout.
Specifying Clock Gating Constraints
By default, the tool identifies preexisting clock-gating cells during the execution of the
analyze  and elaborate  commands. During compile, the tool inserts one more level of
clock-gating cells at the leaf level and implements clock-gating logic using the default
Fusion Compiler™ User Guide
W-2024.09-SP3
137

<!-- page 138 -->

Chapter 2: Preparing the Design
Specifying Clock Gating Constraints
Feedback
clock-gating settings if you do not specify any clock-gating constraints. You cannot disable
clock gating.
Before you set up clock-gating constraints, load your design and libraries in memory and
then use the following commands to set up the constraints:
•
The set_clock_gate_style  command
To select the type of integrated clock-gating cell, specify the following options:
Option
Description
-test_point
Specifies the test control position with respect the to integrated
clock-gating cell. The valid values are none, before, and after.
-observation_output
Specifies the observation output pin.
-target
Specifies the target sequential elements to be clock-gated. The
valid values are pos_edge_flip_flop  and neg_edge_flip_flop
-objects
Specifies the objects to which the clock gate applies.
•
The set_clock_gating_options  command
To define the netlist structure of the inserted clock-gating cells, specify the following
options:
Option
Description
minimum_bitwidth
Specifies the minimum number of bits to gate together. The default
is three.
max_fanout
Specifies the maximum number of cells gated by the same
clock-gating cell. The default is infinite.
•
The set_clock_gating_objects  command
To control clock gating for specified objects and override the default clock-gating
behavior that is set during compile, specify the following options. An object can be a
hierarchical cell, register, power domain, or module.
Option
Description
-include
Specifies a list of objects to gate as per the clock-gating style and
clock-gating options.
-exclude
Specifies a list of objects to exclude from clock gating.
Fusion Compiler™ User Guide
W-2024.09-SP3
138

<!-- page 139 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
Option
Description
-clear
Specifies to remove all clock-gating inclusion or exclusion for the
specified list of objects.
-reset
Specifies to remove all criteria previously set by the
set_clock_gating_objects  command.
•
The default
During clock-gating optimization, the tool uses the following setup defaults:
Setup
Default
Maximum fanout
Infinite
Minimum bit-width
Three
Clock-gating cell
Latch-based cells for both positive-edge and negative-edge
triggered flip-flops. If only one type of cell is available, the tool
inserts inverters on both sides of the clock-gating cell.
For more information, see Setting Up Clock Gating.
Specifying Physical Constraints for Placement and Legalization
During placement and legalization, the floorplan information dictates where cells are
placed. The following topics describe how to specify additional physical constraints that
affect placement and legalization:
•
Defining Keepout Margins
•
Defining Area-Based Placement Blockages
•
Defining Placement Bounds
•
Defining Placement Attractions
•
Specifying Locations for Unmapped Cells
•
Defining Cell Spacing Constraints for Legalization
Defining Keepout Margins
A keepout margin is a region (the shaded portions in Figure 22) around the boundary of
fixed cells in a block in which no other cells are placed.
Fusion Compiler™ User Guide
W-2024.09-SP3
139

<!-- page 140 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
Figure 22
Placement Keepout Margins
left
bottom
right
top
Outer keepout margin
Fixed cell
left
bottom
right
top
Inner keepout margin
Fixed cell
An outer keepout margin is a region outside the cell boundary, while an inner keepout
margin is a region inside the cell boundary. The width of the keepout margin on each
side of the fixed cell can be the same or different, depending on how you define the
keepout margin. In addition, keepout margins can be defined as hard or soft. Keeping the
placement of cells out of such regions avoids congestion and net detouring and produces
better QoR.
kepout marginscel-specific, setingTo define a keepout margin, use the
set_kepout_margin comandcomandset_kepout_margincreate_keepout_margin  command. By default, the
command creates a hard keepout margin. To create a soft keepout margin, use the -type 
soft  option.
Defining an Outer Keepout Margin
You can define an outer keepout margin on a hard macro, a hierarchical cell, or a leaf cell.
When you define an outer keepout margin, you can either specify the keepout distance
explicitly or, for hard macros, you can have the tool derive the keepout distance based on
the macro pin count.
To explicitly specify an outer keepout margin, use the -outer  option to specify the margin
distance for each side. You specify the left, bottom, right, and top margins using the
following format: {lx by rx ty}. A value of 0 results in no keepout margin for that side.
For example, to create a hard outer keepout margin with a margin of 10 on each side for a
macro named my_macro, use the following command:
fc_shell> create_keepout_margin -outer {10 10 10 10} my_macro
To have the tool derive the outer keepout distance for a hard macro based on its pin count,
use the -tracks_per_macro_pin  option to specify the track-to-pin ratio. When you use
this option, the tool calculates the keepout margin from the track width, the number of
macro pins, and the specified track-to-pin ratio, which is typically set to a value near 0.5. A
larger value results in larger keepout margins. The derived keepout margin is always hard;
the -type  setting is ignored. The derived margins are subject the minimum and maximum
Fusion Compiler™ User Guide
W-2024.09-SP3
140

<!-- page 141 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
values specified by the -min_padding_per_macro  and -max_padding_per_macro 
options.
For example, to have the tool derive the outer keepout margin for a macro named
my_macro by using a track-to-pin ratio of 0.6 with a minimum keepout distance of 0.1 and
a maximum keepout distance of 0.2, use the following command:
fc_shell> create_keepout_margin -tracks_per_macro_pin 0.6 \
   -min_padding_per_macro 0.1 -max_padding_per_macro 0.2 my_macro
Defining an Inner Keepout Margin
You can define an inner keepout margin on a hierarchical cell, but not on a hard macro
or a leaf cell. When you define an inner keepout margin, you must specify the keepout
distance explicitly.
To explicitly specify an inner keepout margin, use the -inner  option to specify the margin
distance for each side. You specify the left, bottom, right, and top margins using the
following format: {lx by rx ty}. A value of 0 results in no keepout margin for that side.
For example, to create a hard inner keepout margin with a margin of 10 on each side for a
hierarchical cell named my_hcell, use the following command:
fc_shell> create_keepout_margin -inner {10 10 10 10} my_hcell
Defining Area-Based Placement Blockages
An area-based placement blockage is a rectangular region in which cells cannot be placed
or in which the types or number of cells is limited. The Fusion Compiler  tool supports the
following types of area-based placement blockages:
•
Hard
A hard blockage prevents the placement of standard cells and hard macros within the
specified area during coarse placement, optimization, and legalization.
Fusion Compiler™ User Guide
W-2024.09-SP3
141

<!-- page 142 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
•
Hard macro
A hard macro blockage prevents the placement of hard macros within the specified
area during coarse placement, optimization, and legalization.
•
Soft
A soft blockage prevents the placement of standard cells and hard macros within the
specified area during coarse placement, but allows optimization and legalization to
place cells within the specified area.
•
Partial
A partial blockage limits the cell density in the specified area during coarse placement,
but has no effect during optimization and legalization.
get_placement_blockages comandcomandsget_placement_blockagesTo define placement blockages, use the create_placement_blockage  command. At
a minimum, you must specify the coordinates of the placement blockage. To create a
rectangular placement blockage, use the -boundary  option to specify the lower-left and
upper-right coordinates of the rectangle. To create a rectilinear placement blockage, use
the -boundary  option to specify the coordinates of the polygon. You can also create
multiple placement blockages by specifying the boundary polygon as a geo_mask or a
collection of physical objects. If the resulting area resolves to multiple, noncontiguous
polygons, the command creates multiple placement blockages, one corresponding to each
polygon.
By default, the create_placement_blockage  command creates a hard placement
blockage. To create another type of placement blockage, use the -type  option to specify
the blockage type. A single create_placement_blockage  command can create just one
type of placement blockage.
You can optionally assign a name to a placement blockage by using the -name  option. You
can then reference that blockage by name to query or remove the placement blockage.
Defining a Hard Placement Blockage
To define a hard placement blockage, specify the boundary and optionally a name for the
placement blockage.
For example, to create a hard placement blockage in the area enclosed by a rectangle
with corners at (10, 20) and (100, 200), use the following command:
create_placement_blockage -boundary {10 20 100 200}
Note:
Hard placement blockages are honored during placement, legalization,
optimization, and clock tree synthesis.
Fusion Compiler™ User Guide
W-2024.09-SP3
142

<!-- page 143 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
Hard placement blockages can also be defined in the DEF as shown in Example 13.
Example 13
Placement Blockages in DEF
BLOCKAGES 2 ;
 - PLACEMENT
  RECT ( 0 327600 ) ( 652740 327660 ) ;
 - PLACEMENT
  RECT ( 0 327600 ) ( 652740 327660 ) ;
END BLOCKAGES
1
Defining a Hard Macro Placement Blockage
To define a hard macro blockage, specify the boundary, type (-type hard_macro  option),
and optionally the name for the placement blockage.
For example, to define a hard macro blockage enclosed by a rectangle with corners at
(120, 75) and (230, 200), use the following command:
create_placement_blockage -boundary {120 75 230 200} \
   -type hard_macro
Note:
Hard macro placement blockages are honored during placement, legalization,
and optimization. This is the only type of placement blockage that is honored by
hard macro placement.
Defining a Soft Placement Blockage
To define a soft blockage, specify the boundary, type (-type soft  option), and optionally
the name for the placement blockage.
For example, to define a soft blockage enclosed by a rectangle with corners at (120, 75)
and (230, 200), use the following command:
create_placement_blockage -boundary {120 75 230 200} \
   -type soft
A soft blockage prevents the initial placement from placing cells within the specified area,
but allows legalization, optimization, and clock tree synthesis to do so. However, after
placement and optimization, during subsequent incremental placement, the tool can move
the cells added during legalization, optimization, and clock tree synthesis out of the soft
blockage area. To prevent this, use the following application option setting:
set_app_options -name place.coarse.enable_enhanced_soft_blockages \
   -value true
Fusion Compiler™ User Guide
W-2024.09-SP3
143

<!-- page 144 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
Note:
Soft placement blockages are honored during placement, but not during
legalization, optimization, or clock tree synthesis.
Defining a Partial Placement Blockage
To define a partial blockage, specify the boundary, type (-type partial  option), blockage
percentage (-blocked_percentage  option), and optionally the name for the placement
blockage.
For example, to define a partial blockage with a maximum allowed cell density of 60
percent (a blocked percentage of 40), enclosed by the rectangle with corners at (10, 20)
and (100, 200), use the following command:
create_placement_blockage -boundary {10 20 100 200} \
   -type partial -blocked_percentage 40
To allow unlimited usage of a partial blockage area, specify a blockage percentage of zero
(-blocked_percentage 0  option).
Note:
Partial placement blockages are honored during placement, but not during
legalization, optimization, or clock tree synthesis.
Define a Blockage of a Predefined Category
A category blockage is a special type of partial blockage that controls the placement of a
predefined category of cells within the partial blockage.
To create a category blockage,
1. Create the cell category by defining a user attribute for the category by using the
define_user_attribute  command and applying it to the affected cell references or
instances by using the set_attribute  command.
To prevent the cell from being placed in the category blockage, set the attribute to
true. To allow the cell in the category blockage, set the attribute to false.
When defining and applying attributes, observe the following rules:
◦
A blockage can only be controlled by a single attribute.
◦
Multiple blockages can be controlled by the same attribute.
◦
A cell can have multiple attributes, which could impact its placement in multiple
category blockages.
Fusion Compiler™ User Guide
W-2024.09-SP3
144

<!-- page 145 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
◦
The same attribute can be applied to a reference and an instance.
◦
If a cell instance and its reference have different attributes, the attribute on the cell
instance takes precedence.
2. Create the category blockage by using the create_placement_blockage  command
with the -type category, -blocked_percentage, and -category  options. The
argument to the -category  option is the name of the user attribute.
The following example defines a blockage that prevents a certain category of cells from
being placed within it:
define_user_attribute -type boolean \
   -classes lib_cell dr_cells
set_attribute [get_lib_cells mylib/dr*] dr_cells true
create_placement_blockage -boundary {{4300 2400} {4500 2700}} \
   -type category -blocked_percentage 45 -category dr_cell
The following example defines a blockage that allows only a certain category of cells to be
placed within it:
define_user_attribute -type boolean \
  -classes lib_cell non_iso
set_attribute [get_lib_cells mylib/*] non_iso true
set_attribute [get_lib_cells mylib/iso*] non_iso false
create_placement_blockage -boundary {{4300 2400}{4500 2700}} \
   -type category -blocked_percentage 30 -category non_iso
Note:
Category blockages are honored during placement, but not during legalization,
optimization, or clock tree synthesis.
Defining Blockages That Exclude Registers
To define partial blockages that exclude registers, specify the boundary, type (-type 
register  option), blockage percentage (-blocked_percentage  option), and optionally
the name for the placement blockage.
For example, to define a partial blockage that excludes registers, but allows a cell density
of 50 percent for other cells, use the following commands:
create_placement_blockage -boundary {{10 20} {100 200}} \
   -type register -blocked_percentage 50
Note:
Register blockages are honored during placement, but not during legalization,
optimization, or clock tree synthesis.
Fusion Compiler™ User Guide
W-2024.09-SP3
145

<!-- page 146 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
Defining Blockages That Exclude Relative Placement Groups
To define partial blockages that exclude relative placement groups, specify the boundary,
type (-type rp_group  option), blockage percentage (-blocked_percentage  option), and
optionally the name for the placement blockage.
For example, to define a partial blockage that excludes relative placement groups, but
allows a cell density of 100 percent for all other cells, use the following commands:
create_placement_blockage -boundary {{10 20} {100 200}} \
   -type rp_group -blocked_percentage 0
Note:
Relative placement group blockages are honored during placement, but not
during legalization, optimization, or clock tree synthesis.
Defining Blockages That Allow Relative Placement Cells Only
To define partial blockages that allow relative placement cells only, specify the boundary,
type (-type allow_rp_only  option), blockage percentage (-blocked_percentage 
option), and optionally the name for the placement blockage.
For example, to defines a partial blockage that allows relative placement cells only, with a
maximum allowed cell density of 80 percent (a blocked percentage of 20), and enclosed
by the rectangle with corners at (10, 20) and (100,200), use the following command:
create_placement_blockage -name rp_only  -type allow_rp_only \
   -boundary {10 20 100 200}  -blocked_percentage 20
These blockages allows the tool to place relative placement groups, which are usually
large structures, without disturbing the placement of other cells. After the tool places and
legalizes the relative placement groups, you can remove these blockages and allow the
tool to place other cells in them.
Note:
Relative-placement-cells-only blockages are honored during placement, but not
during legalization, optimization, or clock tree synthesis.
Defining Blockages That Allow Buffers Only
To define a partial blockage that allows buffers only, specify the boundary, type (-type 
allow_buffer_only  option), blockage percentage (-blocked_percentage  option), and
optionally the name for the placement blockage.
For example, to define a partial blockage that allows only the placement of buffers and
inverters, with a cell density of 30 percent, use the following commands:
create_placement_blockage -boundary {{10 20} {100 200}} \
   -type allow_buffer_only -blocked_percentage 70
Fusion Compiler™ User Guide
W-2024.09-SP3
146

<!-- page 147 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
Note:
Buffer-only blockages are honored during placement, but not during
legalization, optimization, or clock tree synthesis.
Querying Placement Blockages
To return a collection of placement blockages in the current block that match certain
criteria, use the
get_placement_blockages comandcomandsget_placement_blockagesget_placement_blockages  command.
Removing Placement Blockages
To remove placement blockages from a block, use the
remove_placement_blockage comandcomandsremove_placement_blockageremove_placement_blockages 
command. To remove all placement blockages from a block, use the -all  option. To
remove specific placement blockages from a block, specify the placement blockage
names.
Defining Placement Bounds
A placement bound is a constraint that controls the placement of groups of cells. It allows
you to group cells to minimize wire length and place the cells at the most appropriate
locations. For example, you might want to define a bound for clock-gating cells or
extremely timing-critical groups of cells that you want to guarantee will not be disrupted for
placement by other logic.
Table 8  lists the types of placement bounds supported by the Fusion Compiler  tool.
Table 8
Types of Placement Bounds
Bound type
Description
Soft move bound
The tool tries to place the cells in the move bound within a specified
region, during coarse placement. However, there is no guarantee that
the cells are placed inside the bounds.
Soft move bounds are honored during coarse placement, but not
legalization.
Hard move bound
The tool must place the cells in the move bound within a specified
region.
Hard move bounds are honored during both coarse placement,and
legalization. However, they are not honored during clock tree synthesis.
Fusion Compiler™ User Guide
W-2024.09-SP3
147

<!-- page 148 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
Table 8
Types of Placement Bounds (Continued)
Bound type
Description
Exclusive move bound
The tool must place the specified cells within the specified region and
place all other cells outside of the exclusive move bounds, during both
coarse placement and legalization.
The placement of newly added buffers in
exclusive move bounds is controlled by the
opt.buffering.exclusive_hard_bound_buffering_mode  application
option. By default, during buffering, the tool can add new cells to an
exclusive hard move bound if it improves the QoR. If you set this
application option to 0, the tool honors the exclusive hard move bound.
Soft group bound
The tool tries to place the cells in the group bound within a floating
region; however, there is no guarantee that the cells are placed inside
the bounds.
Hard group bound
The tool must place the cells in the group bound within a floating region,
whose actual coordinates are determined by the tool.
Dimensionless group
bound
The tool determines the shape and location of the group bound based
on the effort used to bring cells closer inside the group bound.
To define a placement bound, use the
create_bounds comandcomandscreate_boundscreate_bound  command. When you define a
bound, you must use the -name  option to specify its name.
In general, you also specify the cells and ports to be included in the bound. If a
hierarchical cell is included, all cells in the subdesign belong to the bound. However,
you can create an empty bound and specify the contents of the bound later by using
the add_to_bound  command. You can remove objects from a bound by using the
remove_from_bound  command.
You must also specify the options required for the specific type of bound you want to
create. The following topics describe how to create the various types of move bounds:
•
Defining Move Bounds
•
Defining Group Bounds
•
Querying Placement Bounds
•
Removing Placement Bounds
Defining Move Bounds
A move bound is a fixed region within which to place a set of cells. It comprises one or
more rectangular or rectilinear shapes, which can be abutted, disjoint, or overlapping. To
define the boundaries of these shapes, use the -boundary  option with the create_bound 
command (if you are creating a new move bound) or the create_bound_shape  command
Fusion Compiler™ User Guide
W-2024.09-SP3
148

<!-- page 149 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
(if you are adding shapes to an existing move bound). Note that you can specify one or
more shapes when using the create_bound  command, but only a single shape in each
create_bound_shape  command.
•
To specify the boundary of a rectangle shape, use the following format to specify its
lower-left and upper-right corners:
{{llx lly} {urx ury}}
•
To specify the boundary of a rectilinear shape, use the following format to specify the
coordinates of its vertices:
{{x1 y1} {x2 y2} {x3 y3} {x4 y4} ...}
Move bounds can be hard, soft, or exclusive.
•
To define a soft move bound, use the following syntax:
create_bound -name name  [-type soft] [-effort effort_level] \
   -boundary {coordinates} [bound_objects]
The default effort is ultra; you can also specify low, medium, or high.
For example, to define a rectangular soft move bound for the INST_1 cell instance
with its lower-left corner at (100, 100) and its upper-right corner at (200, 200), use the
following command:
fc_shell> create_bound -name b1 -boundary {100 100 200 200} INST_1
•
To define a hard move bound, use the following syntax:
create_bound -name name  -type hard -boundary {coordinates}\
   [bound_objects]
For example, to define a rectangular hard move bound for the INST_1 cell instance
with its lower-left corner at (100, 100) and its upper-right corner at (200, 200), use the
following command:
fc_shell> create_bound -name b2 -type hard \
   -boundary {100 100 200 200} INST_1
•
To define an exclusive move bound, use the following syntax:
create_bound -name name  -exclusive -boundary {coordinates} \
   [bound_objects]
For example, to define a rectangular exclusive move bound for the INST_1 cell
instance with its lower-left corner at (100, 100) and its upper-right corner at (200, 200),
use the following command:
fc_shell> create_bound -name b3 -exclusive \
   -boundary {100 100 200 200} INST_1
Fusion Compiler™ User Guide
W-2024.09-SP3
149

<!-- page 150 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
To add shapes to an existing move bound, use the create_bound_shape  command. To
remove shapes from an existing move bound, use the remove_bound_shapes  command.
Defining Group Bounds
move boundcreatingA group bound is a floating region within which to place a set of cells. Group bounds can
be hard, soft, or dimensionless.
•
To define a soft group bound, use the following syntax:
create_bound -name name  [-type soft] [-effort effort_level] \
   [-dimensions {width height} bound_objects]
The default effort is ultra; you can also specify low, medium, or high.
For example, to define a soft group bound for the INST_1 and INST_2 cell instances
with a width of 100 and a height of 100, use the following command:
fc_shell> create_bound -name b4 -dimensions {100 100} \
    {INST_1 INST_2}
•
To define a hard group bound, use the following syntax:
create_bound -name name  -type hard -dimensions {width height} \
   [bound_objects]
For example, to define a hard group bound for the INST_1 and INST_2 cell instances
with a width of 100 and a height of 100, use the following command:
fc_shell> create_bound -name b5 -type hard -dimensions {100 100} \
   {INST_1 INST_2}
•
To define a dimensionless group bound, use the following syntax:
create_bound -name name  [-effort effort_level] \
   [bound_objects]
The default effort is medium; you can also specify low, high, or ultra.
For example, to define a dimensionless group bound for the INST_1 and INST_2 cell
instances in which the tool uses a high level of effort to place the cells closer within the
group bound, use the following command:
fc_shell> create_bound -name b6 -effort high {INST_1 INST_2}
Querying Placement Bounds
To report the placement bounds in a block, use the
report_bounds comandcomandsreport_boundsmove boundreportingreport_bounds  command.
To return a collection of placement bounds in the current block that match certain criteria,
use the
get_bounds comandcomandsget_boundsget_bounds  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
150

<!-- page 151 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
To return a collection of bound shapes associated with one or more move bounds, use the
get_bound_shapes  command.
Removing Placement Bounds
To remove placement bounds from a block, use the
remove_placement_blockage comandcomandsremove_placement_blockageremove_bounds  command. To remove
all placement bounds from a block, use the -all  option. To remove specific placement
bounds from a block, specify the placement bound names.
Defining Placement Attractions
A placement attraction is a constraint that you can use to specify that a large group of cells
be placed together in the same vicinity of the placement area. It is a soft constraint that
the tool considers during initial placement. However, it has less effect during subsequent
incremental placement stages. To specify a more restrictive placement constraint for a
smaller group of cells, create a move bound or group bound by using the create_bound 
command.
To define a placement attraction, use the create_placement_attraction  command. For
example, to specify that the cells from the subblocks named add1 and mult1 be placed in
the same vicinity, use the following command:
fc_shell> set add1_cells [get_flat_cells add1/*]
fc_shell> set mult1_cells [get_flat_cells mult1/*]
fc_shell> create_placement_attraction -name add1_mult1 \
   "$add1_cells $mult1_cells"
You can use the -region  option to specify
•
A region in which to place the cells
To do so, specify the lower-left and upper-right coordinates of the region, as shown in
the following example:
fc_shell> set U1_cells [get_flat_cells U1/*]
fc_shell> create_placement_attraction -name U1 \
   -region {{0 0} {2000 1500}} $U1_cells
•
A straight line along which to place the cells, such as an edge of a macro cell
To do so, specify the coordinates of the two ends of the line, as shown in the following
example:
fc_shell> set U2_cells [get_flat_cells U2/*]
fc_shell> create_placement_attraction -name U2 \
   -region {{1000 200} {1000 800}} $U2_cells
Fusion Compiler™ User Guide
W-2024.09-SP3
151

<!-- page 152 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
•
A location around which to place the cells, such as a port location
To do so, specify the coordinates of the location, as shown in the following example:
fc_shell> set U3_cells [get_flat_cells U3/*]
fc_shell> create_placement_attraction -name U3 \
   -region {{0 700}} $U3_cells
The following table shows additional commands available for changing, reporting, and
removing placement attractions. For more information, see the command man pages.
Table 9
Commands Related to Placement Attractions
To do this
Use this command
Define a placement attraction
create_placement_attraction
Add cells to an existing placement attraction
add_to_placement_attraction
Remove cells from an existing placement attraction
remove_from_placement_attraction
Report placement attractions
report_placement_attractions
Find existing placement attractions
get_placement_attractions
Remove existing placement attractions
remove_placement_attractions
See Also
•
Defining Move Bounds
Specifying Locations for Unmapped Cells
You can specify fixed locations for unmapped leaf cells, so the tool does not move these
cells during compile. To do so, specify the location coordinates for leaf cells by using the
set_cell_location  command.
To prevent the tool from moving a cell during compile, specify a fixed location for the
cell by using the -fixed  option with the set_cell_location  command to set the
physical_status  attribute to fixed  on the cell. To change the location of a cell marked
with fixed placement status, specify the -ignore_fixed  option with the command. The
specified coordinates indicate the lower-left corner of the cell boundary. After you run the
set_cell_location  command, the unmapped cell gets the specified location in memory,
but the location is not reflected in the layout view before compile. To view the placement of
the cell, run the compile_fusion  command.
This example sets the lower-left corner of the out1_reg cell to (20 10) and sets the fixed
physical placement status to prevent the tool from moving the cell during compile.
Fusion Compiler™ User Guide
W-2024.09-SP3
152

<!-- page 153 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
fc_shell> set_cell_location -coordinates { 20 10 } out1_reg -fixed
Defining Cell Spacing Constraints for Legalization
Cell spacing constraints control the spacing between a standard cell and another standard
cell or a boundary (the chip boundary, a hard macro, a hard macro keepout margin, a hard
placement blockage, or a voltage area guard band). You assign library cells to groups (the
boundaries are in a predefined group named SNPS_BOUNDARY), and then define the
required spacing between cells in these groups.
By default, there are no spacing constraints between standard cells during legalization.
To enhance yield, you can define the valid spacing between standard cells or between a
standard cell and a boundary.
Note:
The support for spacing constraints between standard cells and power
or ground nets depends on how the net is represented in the block. If the
power or ground net is defined as a complete blockage, the legalizer and the
check_legality  command ignore spacing rule violations between standard
cells and the power or ground net. If the power or ground net is defined as a
partial blockage, the legalizer and the check_legality  command check for
spacing rule violations between standard cells and the power or ground net.
Cell spacing constraints are implemented by attaching labels, which are similar to
attributes, to the left and right sides of library cells, assuming that the cell is in its north
orientation, and specifying the invalid spacings between these labels.
To define cell spacing constraints,
intercel spacing rules, defining
1. Add labels to the library cells that have spacing constraints by using the
set_lib_cel_spacing_label
comandcomandset_lib_cel_spacing_label
set_placement_spacing_label  command.
You must specify the following information for each label:
◦
The label name (the -name  option)
◦
The library cells to which to apply the label (the -lib_cells  option)
◦
The sides of the library cells to which to apply the label (the -side  option, which
can take a value of right, left, or both)
The label definitions are additive; you can specify the same label to be used on the
right side of some cells and the left side of other cells. For example, to assign a label
named X to the right side of the cellA library cell and the left side of the cellB and cellC
library cells, use the following commands:
fc_shell> set_placement_spacing_label -name X \
   -lib_cells {cellA} -side right
Fusion Compiler™ User Guide
W-2024.09-SP3
153

<!-- page 154 -->

Chapter 2: Preparing the Design
Specifying Physical Constraints for Placement and Legalization
Feedback
fc_shell> set_placement_spacing_label -name X \
   -lib_cells {cellB cellC} -side left
You can assign multiple labels to a side of a library cell. For example, to assign labels
named Y and Z to the right side of the cellB library cell, use the following commands:
fc_shell> set_placement_spacing_label -name Y \
   -lib_cells {cellB} -side right
fc_shell> set_placement_spacing_label -name Z \
   -lib_cells {cellB} -side right
2. Define the spacing requirements between the labels by using the
set_spacing_label_rule
comandcomandset_spacing_label_rule
set_placement_spacing_rule  command.
You must specify the following information for each rule:
◦
The labels being constrained (the -labels  option)
You must specify exactly two labels in each
set_spacing_label_rule comandcomandset_spacing_label_ruleset_placement_spacing_rule 
command. You can specify any of the labels defined by the
set_lib_cel_spacing_label
comandcomandset_lib_cel_spacing_label
set_placement_spacing_label  command or the predefined SNPS_BOUNDARY
label, which includes the chip boundary, hard macro boundaries, a hard macro
keepout margins, hard placement blockages, and voltage area guard bands. The
two labels can be the same or different.
◦
The range of invalid spacings, in number of unit tiles
For example, to specify that there must be at least one unit tile between labels X and Y
(they cannot abut), use the following command:
fc_shell> set_placement_spacing_rule -labels {X Y} {0 0}
To specify that there must be at least one unit tile between X labels and any boundary,
use the following command:
fc_shell> set_placement_spacing_rule \
     -labels {X SNPS_BOUNDARY} {0 0}
To specify that two X labels cannot have a spacing of two unit tiles, use the following
command:
fc_shell> set_placement_spacing_rule -labels {X X} {2 2}
To specify that labels X and Z must have a spacing of less than two unit tiles or more
than four unit tiles, use the following command:
fc_shell> set_placement_spacing_rule -labels {X Z} {2 4}
Fusion Compiler™ User Guide
W-2024.09-SP3
154

<!-- page 155 -->

Chapter 2: Preparing the Design
Specifying Placement Settings
Feedback
Caution:
The cell spacing constraints are not saved with the block; they apply only to the
current session and must be redefined in each session.
Reporting Cell Spacing Constraints
To report the cell spacing rules, use the
report_spacing_rules comandcomandsreport_spacing_rulesreport_placement_spacing_rules  command.
This command reports the cell spacing labels defined in the current session, the library
cells (and their sides) to which they apply, and the rules defined for them.
Removing Cell Spacing Constraints
To remove spacing rules, use the
remove_al_spacing_rules comandcomandsremove_al_spacing_rulesremove_placement_spacing_rules  command. You
must specify which rules to remove.
•
To remove all spacing rules, use the -all  option.
•
To remove a specific label and all rules associated with that label, use the -label 
option to specify the label.
•
To remove a rule between labels, use the -rule  option to specify two labels associated
with the rule.
Specifying Placement Settings
The tool performs coarse placement at various points during the preroute stage of the
design flow. The following topics describe settings for controlling coarse placement:
•
Performing Placement With Inaccurate Constraints at Early Stages
•
Generating Automatic Group Bounds for Clock Gating Cells
•
Controlling the Placement Density
•
Controlling Congestion-Driven Restructuring During Placement
•
Reducing Congestion
•
Considering Wide Cell Density During Placement
•
Considering the Effects of Cell Pins During Placement
•
Considering the Congestion Effects Due to the Nondefault Routing Rules of Clock Nets
•
Considering the Effects of Clock Gating Cells of Sequential Arrays During Placement
•
Considering Legalization Effects During Placement
•
Considering DFT Connections During Placement
Fusion Compiler™ User Guide
W-2024.09-SP3
155

<!-- page 156 -->

Chapter 2: Preparing the Design
Specifying Placement Settings
Feedback
•
Considering the Dynamic Power QoR During Placement
•
Performing IR-Drop-Aware Placement
•
Spreading Repeater Cells During Placement
Performing Placement With Inaccurate Constraints at Early
Stages
During the early stages of a design cycle, placement constraints can be inaccurate
causing the tool to exit during coarse placement. To continue with placement when a
region is overutilized due to it being too small or being covered by blockages, set the
place.coarse.handle_early_data  application option to true. When you do so, the tool
issues warning messages as shown in the following example output:
Warning: Utilization of move_bound_0 is 109%. (PLACE-089)
Warning: Placement continues with over utilized regions in the design. 
 (PLACE-083)
Warning: Overutilized regions for move_bound_0 are modified by removal of 
 partial and full blockages. (PLACE-084)
When you enable this feature, the tool prints a warning message if the
utilization of a region is more that 90 percent. To change this threshold, use the
place.coarse.utilization_warning_threshold  application option.
Generating Automatic Group Bounds for Clock Gating Cells
The tool can automatically generate group bounds for integrated clock gating cells and the
sequential cells they drive. To do so, use the following application option setting:
fc_shell> set_app_options -name place.coarse.icg_auto_bound  \
 -value true
When you enable this feature, the tool creates the automatic group bounds at the
beginning of placement and removes them at the end of placement. The tool does not
include cells that already belong to another group bound in the automatic group bounds.
To limit the maximum number of fanouts that can be included in an automatic bound, use
the icg_auto_bound_fanout_limit  application option setting, as shown in the following
example:
fc_shell> set_app_options \
   -name place.coarse.icg_auto_bound_fanout_limit -value 30
The default fanout limit is 40.
Fusion Compiler™ User Guide
W-2024.09-SP3
156

<!-- page 157 -->

Chapter 2: Preparing the Design
Specifying Placement Settings
Feedback
Controlling the Placement Density
You can control the placement density of a block as described in the following table.
Table 10
Application Options for Controlling Placement Density
To do this
Use this application option
Specify a maximum density that controls
how densely the tool can place cells during
non-congestion-driven placement
place.coarse.auto_density_control
(Default is -enhanced, and the tool follows
a preset schedule during the flow if
place.coarse.auto_density_control 
is not set to false. Disabling
place.coarse.auto_density_control  or manually
setting place.coarse.max_density  to 0  causes
uniform spreading of the cells in the core area)
Specify a maximum utilization that controls how
densely the tool can place cells in less congested
areas that surround highly congested areas, so that
the cells in the congested areas can be spread out
to reduce the congestion
place.coarse.congestion_driven_max_util
(Default is 0.93)
When specifying the maximum density or maximum utilization, choose a value between
1 and the overall utilization of the block. For example, if the utilization of a block is 40
percent, you can choose values between 1 and 0.4, as shown in the following example:
fc_shell> set_app_options -name place.coarse.max_density -value 0.6
fc_shell> set_app_options \
   -name place.coarse.congestion_driven_max_util -value 0.8
If you do not specify a value for the maximum density or maximum utilization, the tool
automatically derives a value for the maximum density and maximum utilization based
on the stage of the design flow, considering the place.coarse.auto_density_control 
application option is not set to false.
By default, the place.coarse_auto_density_control  application option is enabled and
set to enhanced. This improves the total power and wire length for the design.
Note:
It is not necessary to disable the place.coarse.auto_density_control 
application option to override the max_density  and
congestion_driven_max_util  values. User settings always take precedence
over the tool derived values.
Throughout placement, the tool prints PLACE-027 information messages indicating the
values it uses for these settings.
Fusion Compiler™ User Guide
W-2024.09-SP3
157

<!-- page 158 -->

Chapter 2: Preparing the Design
Specifying Placement Settings
Feedback
Information: Automatic density control has selected the following 
 settings: max_density 0.60, congestion_driven_max_util 0.77. (PLACE-027)
The tool applies the maximum density and congestion-driven maximum utilization settings
independently to each placeable area such as a voltage area or exclusive move bound,
rather than taking an average over the entire block.
Controlling Congestion-Driven Restructuring During Placement
By default, the tool restructures nets to reduce congestion during
•
The create_placement  command, except when you use the -timing_driven  option
•
The initial_place  stage of the compile_fusion  command
You can control the congestion-driven restructuring as follows:
•
Specify an effort level by setting the place.coarse.cong_restruct_effort 
application option to low, medium  (default), high, or ultra.
•
Prevent the tool from increasing the path depth by more than three levels of logic by
setting the place.coarse.cong_restruct_depth_aware  application option to true.
Reducing Congestion
To reduce the congestion of your block, use the following settings:
•
Consider the congestion of each layer separately and improve the
accuracy of congestion reduction in coarse placement by setting the
place.coarse.congestion_layer_aware  application option to true.
By default, the tool combines the congestion information of all layers during placement.
By considering the congestion of each layer separately, the tool can identify and fix
areas with high pin densities that have insufficient resources on the lower layers for
making pin connections.
•
Expand the virtual area of cells during placement based on the local routing resource
needs by setting the place.coarse.increased_cell_expansion  application option to
true.
By increasing the virtual area of cells in areas where there is a shortage of routing
resources, the tool can minimize the cell density and congestion.
By default, the tool expands the cells in the horizontal direction, which helps reduce
congestion in the vertical routing layers. For designs with congestion mainly in the
horizontal routing layers, set the place.coarse.congestion_expansion_direction 
application option to both. The default is horizontal.
Fusion Compiler™ User Guide
W-2024.09-SP3
158

<!-- page 159 -->

Chapter 2: Preparing the Design
Specifying Placement Settings
Feedback
By default, the tool uses the uses global route congestion map to identify highly
congested areas that need cell expansion. However, the tool does not consider the
congestion due to soft routing rules. To consider the congestion effects of soft routing
rules, set the route.global.export_soft_congestion_maps  application option to
true.
Considering Wide Cell Density During Placement
If a cell cannot straddle the vertical power straps and the width of the cell is more than
half the pitch of the power straps, only one such cell can be placed between the power
straps. Therefore, during placement, the tool must minimize the density of such wide cells
to ensure that they can be placed and legalized without large displacements.
For advanced technology nodes with wide cells, enable wide-cell modeling during
placement by setting the place.coarse.wide_cell_use_model  application option to
true.
Considering the Effects of Cell Pins During Placement
When you specify a technology node setting of 7, 7+, 5, s5, or s4  by using the
set_technology -node  command, you can specify that the tool uses a technology-
specific pin-cost model during placement by setting the place.coarse.pin_cost_aware 
application option to true. The default is false. When you enable this feature, during
placement, the tool tries to improve pin accessibility by using a technology-specific model
to predict the routing resources required to access each pin.
For all other technology nodes, you can control the maximum local pin density during
placement by setting the place.coarse.pin_density_aware  application option to true.
The default is false.
Table 11
Settings for Controlling the Effects of Pins During Placement
set_technology
-node
place.coarse.
pin_cost_aware
place.coarse.
pin_density_aware
The tool does this
7, 7+, 5, s5, or s4
true
true  or false
Performs technology-specific
pin-cost-aware placement
7, 7+, 5, s5, or s4
false
true
Performs pin-density-aware
placement
7, 7+, 5, s5, or s4
false
false
Does not consider the effects of
cell pins during placement
Any other setting
true  or false
true
Performs pin-density-aware
placement
Fusion Compiler™ User Guide
W-2024.09-SP3
159

<!-- page 160 -->

Chapter 2: Preparing the Design
Specifying Placement Settings
Feedback
Table 11
Settings for Controlling the Effects of Pins During Placement (Continued)
set_technology
-node
place.coarse.
pin_cost_aware
place.coarse.
pin_density_aware
The tool does this
Any other setting
true  or false
false
Does not consider the effects of
cell pins during placement
Considering the Congestion Effects Due to the Nondefault
Routing Rules of Clock Nets
To improve timing and reduce crosstalk, nondefault routing rules are used extensively for
routing clock nets. However, these nondefault routing rules require additional space, which
can increase the congestion after clock routing.
To consider the effects of the nondefault routing rules of the clock nets during placement,
set the place.coarse.ndr_area_aware  application option to true.
Considering the Effects of Clock Gating Cells of Sequential
Arrays During Placement
A sequential array, which is commonly used in storage devices, is a group of registers that
are arranged as a two-dimensional array. The clock pins of the registers along a row of a
sequential array are usually driven by a single clock-gating cell.
To consider the clock-gating cells of a sequential array during placement, set the
place.coarse.seq_array_icg_aware  application option to true. Doing so can reduce
the congestion caused by the clock nets.
Considering Legalization Effects During Placement
To minimize many cells from being displaced during legalization, the tool should be aware
of legalization limits and restrictions during coarse placement. For example, the tool
should be aware that it cannot place a wide cell in a specific location due to the position of
the power straps at that location.
To consider legalization effects during placement, set the
place.coarse.enhanced_legalizer_driven_placement  application option to true.
Use this feature for blocks that have many cells with small to medium displacements
during legalization and use the RMS displacement values reported during legalization to
see if it reduces the displacement.
Fusion Compiler™ User Guide
W-2024.09-SP3
160

<!-- page 161 -->

Chapter 2: Preparing the Design
Specifying Placement Settings
Feedback
Considering DFT Connections During Placement
To improve the DFT logic placement by enhancing the tool's awareness
of DFT connectivity, while still optimizing for functional placement, set the
place.coarse.enable_dft_modeling  application option to auto. The default is false.
Considering the Dynamic Power QoR During Placement
To consider the dynamic power QoR during placement, perform the following steps:
1. Annotate switching activity on the design, as described in Annotating the Switching
Activity.
2. Ensure that at least one scenario is enabled for dynamic-power optimization by using
the set_scenario_status -dynamic_power true  command.
3. Enable power-driven placement for the create_placement, refine_placement,
compile_fusion, or clock_opt  command by using one of the following methods:
◦
Enable dynamic-power-driven placement by setting the
place.coarse.enhanced_low_power_effort  application option to none, low,
medium, or high. The default is low.
During dynamic-power-driven placement, the tool tries to improve both the timing
and power of timing-critical nets and the power of the other nets. This improves the
power QoR without affecting the timing QoR.
Performing IR-Drop-Aware Placement
During placement, the tool can use the voltage (IR) drop values of cells to identify areas of
high power density and spread the cells with high voltage drop values, which reduces the
power density of such areas.
To perform IR-drop-aware placement, use the following steps:
1. Place and legalize the block.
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
161

<!-- page 162 -->

Chapter 2: Preparing the Design
Specifying Placement Settings
Feedback
4. (Optional) Specify additional settings for IR-drop-aware placement, as described in
Controlling IR-Drop-Aware Placement.
5. Rerun placement.
Note:
To perform IR-drop-aware placement, you must have Digital-AF and
SNPS_INDESIGN_RH_RAIL license keys.
Controlling IR-Drop-Aware Placement
When you enable IR-drop-aware placement by setting the place.coarse.ir_drop_aware 
application option to true, the tool creates three categories of cells based on the total
number of cells.
Figure 23
Default Cell Categories for IR-Drop-Aware Placement
By default, the tool selects cells for the three categories by using the criteria shown in
Figure 23.
•
The upper category consists of the top one percent of the total number of cells with the
highest voltage drop values. During placement, the tool spreads these cells the most.
•
The middle category consists of the next five percent of the cells. During placement,
the tool spreads these cells less than those in the upper category.
•
The lower category consists of the rest of the cells. The tool does not spread these
cells.
Fusion Compiler™ User Guide
W-2024.09-SP3
162

<!-- page 163 -->

Chapter 2: Preparing the Design
Specifying Placement Settings
Feedback
You can change the percentage of cells in the upper and middle categories by
using the place.coarse.ir_drop_default_target_high_percentage  and
place.coarse.ir_drop_default_target_low_percentage  application options.
The following example puts the top 2 percent of cells in the upper category and the next 6
percent of cells in the middle category:
fc_shell> set_app_options \
   -name place.coarse.ir_drop_default_target_high_percentage \
   -value 2.0
fc_shell> set_app_options \
   -name place.coarse.ir_drop_default_target_low_percentage \
   -value 6.0
Instead of using a percentage of the total number of cells to define the cell
categories, you can use the cell voltage drop as a percentage of supply voltage
by setting the place.coarse.ir_drop_default_target_high_population  and
place.coarse.ir_drop_default_target_low_population  application options to
false. They are true  by default.
The following example puts cells with a voltage drop larger than 8 percent of the supply
voltage into the upper category and cells with a voltage drop between 4 to 8 percent of the
supply voltage into the middle category:
fc_shell> set_app_options \
   -name place.coarse.ir_drop_default_target_high_population \
   -value false
fc_shell> set_app_options \
   -name place.coarse.ir_drop_default_target_high_percentage \
   -value 8.0
fc_shell> set_app_options \
   -name place.coarse.ir_drop_default_target_low_population \
   -value false
fc_shell> set_app_options \
   -name place.coarse.ir_drop_default_target_low_percentage \
   -value 4.0
You can specify a percentage of the total number of cells to define the upper category and
cell voltage drop as a percentage of supply voltage to define the middle category, or vice
versa.
The following example puts the top 2 percent of the total cells in the upper category, and
the next cells that have a voltage drop larger than 4 percent of supply voltage in the middle
category:
fc_shell> set_app_options \
   -name place.coarse.ir_drop_default_target_high_population \
   -value true
fc_shell> set_app_options \
   -name place.coarse.ir_drop_default_target_high_percentage \
Fusion Compiler™ User Guide
W-2024.09-SP3
163

<!-- page 164 -->

Chapter 2: Preparing the Design
Specifying Legalization Settings
Feedback
   -value 2.0
fc_shell> set_app_options \
   -name place.coarse.ir_drop_default_target_low_population \
   -value false
fc_shell> set_app_options \
   -name place.coarse.ir_drop_default_target_low_percentage \
   -value 4.0
You can set constraints for specific voltage areas by using the
set_placement_ir_drop_target  command. The following example puts the top 1.5
percent of the cells in the VA1 voltage area into the upper category and the next 4.5
percent of the cells into the middle category:
fc_shell> set_placement_ir_drop_target VA1 high 1.5
fc_shell> set_placement_ir_drop_target VA1 low 4.5
The following example puts the cells with a voltage drop larger than 10 percent of the
supply voltage in the VA2 voltage area into the upper category and the cells with a voltage
drop between 5 and 10 percent of the supply voltage into the middle category:
fc_shell> set_placement_ir_drop_target VA2 high 10 -irdrop
fc_shell> set_placement_ir_drop_target VA2 low 5 -irdrop
To get, report, and reset the voltage-area-based constraints, use the
get_placement_ir_drop_target, report_placement_ir_drop_target, and
reset_placement_ir_drop_target  commands.
Spreading Repeater Cells During Placement
If a block has many chains of repeater cells (buffers, inverters, or pipelined registers) along
the edges or corners of macro cells or blockages, the tool might clump the cells along the
edges or corners, increasing congestion. You can reduce this congestion by setting the
place.coarse.spread_repeater_paths  application option to true  before you run the
create_placement, compile_fusion, or clock_opt  command. Then, the tool reduces
congestion along the edges and corners by spreading the repeater cells in an orthogonal
direction.
Specifying Legalization Settings
The tool performs legalization at various points during the design flow. The following topics
describe settings for controlling legalization:
•
Minimizing Large Displacements During Legalization
•
Optimizing Pin Access During Legalization
•
Enabling Concurrent Legalize and Detail Rroute
Fusion Compiler™ User Guide
W-2024.09-SP3
164

<!-- page 165 -->

Chapter 2: Preparing the Design
Specifying Legalization Settings
Feedback
•
Enabling Advanced PG Net Checks
•
Enabling Advanced Legalization Algorithms
•
Setting Up for Variant-Aware Legalization
•
Checking if Library Cells Are Legally Placeable
Minimizing Large Displacements During Legalization
To minimize large displacements of cells during legalization, enable
•
Orientation optimization by setting the place.legalize.optimize_orientations 
application option to true.
When you do so, the tool considers flipping the orientations of cells to reduce the
displacements during legalization.
•
Stream placement by setting the place.legalize.stream_place  application option to
true.
When you do so, the tool moves many cells a small distance, to avoid moving
a single cell a large distance during legalization. You can further control
stream placement by using the place.legalize.stream_effort  and
place.legalize.stream_effort_limit  application options.
Optimizing Pin Access During Legalization
For advanced technology nodes, to improve the routability of areas with high pin densities
by redistributing the cells, enable pin optimization during legalization by setting the
place.legalize.optimize_pin_access_using_cell_spacing  application option to
true.
Enabling Concurrent Legalize and Detail Rroute
Concurrent Legalize and Detail Rroute (CLDR) is a DRC convergence application to fix pin
access DRC. To enable the CLDR integration to improve DRC convergence after RO or
HRO, set the place.legalize.enable_cldr  application option to true.
Example:
set_app_options -name place.legalize.enable_cldr -value true
Fusion Compiler™ User Guide
W-2024.09-SP3
165

<!-- page 166 -->

Chapter 2: Preparing the Design
Specifying Legalization Settings
Feedback
Enabling Advanced PG Net Checks
For advanced technology nodes, such as 12 nanometer, 7 nanometer,
or smaller technology nodes, you can enable advanced physical
DRC checks between cells and prerouted PG nets by setting the
place.legalize.enable_advanced_prerouted_net_check  application option to true.
When you enable this feature, you can further control the accessibility checks performed
for standard cell pins by using the place.legalize.advanced_layer_access_check  and
place.legalize.advanced_libpin_access_check  application options. However, the
default behavior of this feature is suitable for most designs.
Enabling Advanced Legalization Algorithms
To enable advanced legalization algorithms for 2D rule checking and cell interaction, which
can reduce legalization runtime, set the place.legalize.enable_advanced_legalizer 
application option to true.
To specify additional advanced legalization rules that are not automatically detected, set
the place.legalize.enable_advanced_legalizer_rules  application option.
When you enable the advanced legalization algorithms, by default, the tool aligns
vertical pin shapes during pin access optimization to improve routability. However,
you can specify additional strategies for pin access optimization by setting the
place.legalize.optimize_pin_access_strategies  application option as shown in the
following table.
Table 12
Settings for the place.legalize.optimize_pin_access_strategies Application Option
To do this
Use this setting
Align horizontal pin shapes
horizontal_align
Move cells away from areas of high pin
density
avoid_high_pin_density
Align horizontal pin shapes and move
cells away from areas of high pin density
horizontal_align avoid_high_pin_density
During advanced legalization and legality checking, the tool can simultaneously check for
DRC violations between multiple cells and PG net shapes. To enable this feature, set the
place.legalize.enable_multi_cell_pnet_checks  application option to true.
To enable multi cell checks at the last run of route_opt  command or after the route_auto 
command, set the following application options to true. This helps to improve the
Fusion Compiler™ User Guide
W-2024.09-SP3
166

<!-- page 167 -->

Chapter 2: Preparing the Design
Specifying Legalization Settings
Feedback
runtime for QoR considerations. To enable the following application options, set the
place.legalize.enable_multi_cell_pnet_checks  application option to true:
•
place.legalize.enable_multi_cell_access_check: considers impact on a cell's
pin access due to presence of abutting neighbor cells and any prerouted net PG net
shapes in the vicinity. Default is false.
•
place.legalize.enable_multi_cell_track_capacity_check: analyzes the track
capacity of the cell's pins and abutting neighbor cells. Track capacity estimates the
sufficiency of routing tracks in the area to access all the specified pins. To enable this
application option, set the place.legalize.enable_multi_cell_access_check 
application option to true. Default is false.
To enable multithreaded advanced legalization, perform the following steps:
1. Enable multithreaded advanced legalization algorithms by setting the
place.legalize.enable_threaded_advanced_legalizer  application option to
true.
2. Configure for multithreading as described in Configuring Multithreading.
To perform multithreaded advanced legality checking,
1. Enable advanced legalization algorithms by setting the
place.legalize.enable_advanced_legalizer  application option to true.
2. Configure for multithreading as described in Configuring Multithreading.
3. Perform legality checking using the check_legality  command.
Setting Up for Variant-Aware Legalization
Some libraries provide sets of functionally equivalent cells that can be legalized in different
locations. This allows the tool to legalize a cell by replacing it with a variant, instead of
moving the cell.
The following figure shows functionally equivalent cells with varying pin locations. With
variant-aware legalization, if a cell pin does not align with a track, the tool can try using its
variant to align the cell pin to the track.
Fusion Compiler™ User Guide
W-2024.09-SP3
167

<!-- page 168 -->

Chapter 2: Preparing the Design
Specifying Legalization Settings
Feedback
Figure 24
Equivalent Cells With Different Pin Locations
The following figure shows functionally equivalent cells with different pin colors, which
need to be aligned to a track of the same color. With variant-aware legalization, if a cell pin
does not align with the corresponding colored track, the tool can try using its variant with a
different colored pin and try aligning it to the appropriately colored track.
Figure 25
Equivalent Cells With Pins of Different Colors
Fusion Compiler™ User Guide
W-2024.09-SP3
168

<!-- page 169 -->

Chapter 2: Preparing the Design
Specifying Legalization Settings
Feedback
The following topics describe the tasks you need to perform to set up the reference
libraries and design for variant-aware legalization:
•
Defining Equivalent Cell Groups
•
Enabling Variant-Aware Legalization
Defining Equivalent Cell Groups
The Library Compiler tool supports creating variant-ready libraries from the Liberty source
files. The physical_variant_cells  attribute in the Liberty source defines the variants
of a cell. When the physical_variant_cells  attribute exists in the logic libraries, the
compiled library is variant ready.
If you logic library is not variant ready, you can define the equivalent cell variants during
the library preparation stage in the Library Manager tool. To do so, create equivalent
cell groups by using the create_cell_groups  command. The following example adds
equivalent cell groups to an existing reference library in the Library Manager tool:
lm_shell> create_workspace -flow edit LIB.ndm
lm_shell> create_cell_group -name A [get_lib_cells MY_LIB/A_*]
lm_shell> create_cell_group -name B [get_lib_cells MY_LIB/B_*]
lm_shell> check_workspace
lm_shell> commit_workspace
You can report the equivalent cell groups in a library by using the report_cell_groups 
command in either the Library Manager tool or the Fusion Compiler  tool. This command
reports equivalent cell groups that are defined in Liberty source files of variant-ready logic
libraries as well as those defined by using the create_cell_groups  command in the
Library Manager tool.
Enabling Variant-Aware Legalization
To enable variant-aware legalization, set the place.legalize.enable_variant_aware 
application option to true.
When variant-aware legalization is enabled, the tool tries to fix legalization DRC violations
by swapping the violating cell with a variant, rather than moving it. If the cell has no
variants, it is moved to a legal location.
For pin-track and pin-color alignment during variant-aware legalization, set the following
application options to true:
•
place.legalize.enable_prerouted_net_check
•
place.legalize.enable_pin_color_alignment_check
In addition, you must specify the layers to be aligned by using the
place.legalize.pin_color_alignment_layers  application option.
Fusion Compiler™ User Guide
W-2024.09-SP3
169

<!-- page 170 -->

Chapter 2: Preparing the Design
Specifying Legalization Settings
Feedback
Checking if Library Cells Are Legally Placeable
After you specify all your placement and legalization constraints and settings, you
can check if specific library cells can be legally placed in the block by using the
analyze_lib_cell_placement -lib_cells  command.
•
To limit the analysis to a specific region of the core area, use the -region  option. By
default, the command searches the entire core area.
•
To limit the analysis to a specific number of sites, use the -trials  option. By default,
the command analyzes 1000 random sites to see if the specified library cells can be
placed. If you specify a value of 0, the command analyzes all free sites, which can
increase runtime
•
To ignore physical design constraints or advanced design rules during placement
analysis, use the -no_pdc  or -no_adv  option.
•
To report only the relative placement groups that do not meet a specific threshold, use
the -threshold  option. The tool reports a cell only if the percentage of sites the cell
can be placed, relative to the total number of sites analyzed, is less than the specified
threshold.
•
To limit the report to a maximum number of cells, use the -max_cells  option. The
default is 100, starting with the library cell with the worst pass rate.
If your block contains library cells that have a very low pass rate, they will cause large
displacements and increased runtime during legalization. In such cases, review the power
plan, cell layout, and the legalization settings to improve the pass rate.
The following example analyzes all the library cells that have instances in the current
block:
fc_shell> analyze_lib_cell_placement -lib_cells [add_to_collection \
 -unique "" [get_attribute [get_cells -physical_context] ref_phys_block]]
 
Analyzing 215 lib cell(s).
Warning: Routing direction of metal layer PO is neither "horizontal" nor 
 "vertical".  PDC checks will not be performed on this layer. (PDC-003)
 
PDC app_options settings =========
        place.legalize.enable_prerouted_net_check: 1
        place.legalize.num_tracks_for_access_check: 1
        place.legalize.use_eol_spacing_for_access_check: 0
        place.legalize.allow_touch_track_for_access_check: 1
        place.legalize.reduce_conservatism_in_eol_check: 0
        place.legalize.preroute_shape_merge_distance: 0.0
 
Layer M1: cached 0 shapes out of 869 total shapes.
Layer M2: cached 773 shapes out of 773 total shapes.
Cached 41757 vias out of 99466 total vias.
Fusion Compiler™ User Guide
W-2024.09-SP3
170

<!-- page 171 -->

Chapter 2: Preparing the Design
Controlling the Optimization of Cells, Nets, Pins, and Ports
Feedback
0.0%...2.0%...4.0%...6.0%...8.0%...10.0%........
 
  Lib Cell                              Pass Rate
  ----------------------------------    ---------
  saed32_lvt_lsup:LSUPX1_LVT.frame      0.4450
  saed32_lvt_lsup:LSUPX8_LVT.frame      0.4780
  saed32_lvt_lsup:LSUPX2_LVT.frame      0.4810
  saed32_lvt_lsup:LSUPX4_LVT.frame      0.5040
  ..............
  ..............
  ..............
  saed32_rvt_std:HADDX1_RVT.frame       0.8600
  saed32_lvt_std:OA21X1_LVT.frame       0.8610
Controlling the Optimization of Cells, Nets, Pins, and Ports
The following topics describe how you can control the optimization of cells, nets, pins, and
ports:
•
Resolving Multiple References With the Uniquify Process
•
Preserving Cells and Nets During Optimization
•
Restricting Optimization to Cell Sizing Only
•
Preserving Networks During Optimization
•
Marking the Clock Networks
•
Disabling Design Rule Checking (DRC)
•
Preserving Pin Names During Sizing
•
Preserving Ports of Existing Hierarchies
•
Isolating Input and Output Ports
•
Fixing Multiple-Port Nets
•
Controlling the Addition of New Cells to Modules, Hierarchical Cells, and Voltage Areas
•
Specifying a Cell Name Prefix for Optimization
Resolving Multiple References With the Uniquify Process
The uniquify  command resolves multiple references, except those with the dont_touch 
attribute, throughout the hierarchy in the current design.
The uniquify process copies and renames any multiply referenced design so that each
instance references a unique design. The process removes the original design from
Fusion Compiler™ User Guide
W-2024.09-SP3
171

<!-- page 172 -->

Chapter 2: Preparing the Design
Controlling the Optimization of Cells, Nets, Pins, and Ports
Feedback
memory after it creates the new and unique designs. The original design and any
collections that contain it or its objects are no longer accessible. After this process
finishes, the tool optimizes each design copy based on the unique context of its cell
instance.
To control the names of the reference copies, use the design.uniquify_naming_style 
application option. The default is %s_%d, where %s  denotes the name of the existing
reference and %d  denotes the smallest integer value that forms a unique design name.
This example creates unique reference copies of the specified cells A1, A2, and A3.
fc_shell> uniquify {A1 A2 A3}
3
This example creates unique reference copies for the filtered cells A and B.
fc_shell> uniquify [get_cells {A B}]
2
Preserving Cells and Nets During Optimization
To preserve design objects during optimization, use the set_dont_touch  command. The
command places the dont_touch  attribute on cells, nets, references, and subdesigns
in the current design to prevent these objects from being modified or replaced during
optimization.
This table shows how the tool preserves the design objects during optimization.
Design objects
Tool behavior
Cells
Excludes the cells from optimization.
Nets
Preserves the connectivity of all pins to the nets.
Modules, designs, library cells
Prevents optimization of all instances that reference them.
Hierarchical cells or modules
Excludes the cells and all child cells from optimization.
When you use the set_dont_touch  command, keep the following in mind:
•
The command prevents the ungrouping of hierarchy.
•
A child cell must inherit the same dont_touch  attribute from its parent module. For
example, you cannot remove the dont_touch  attribute from a child cell when its parent
module is marked with the dont_touch  attribute.
Fusion Compiler™ User Guide
W-2024.09-SP3
172

<!-- page 173 -->

Chapter 2: Preparing the Design
Controlling the Optimization of Cells, Nets, Pins, and Ports
Feedback
•
Use the command on fully mapped logic only, including cells, modules, and designs, as
well as nets with fully mapped surrounding logic.
•
The dont_touch  attribute has higher precedence over the boundary_optimization 
and the size_only  attributes.
To report design objects marked with the dont_touch  attribute, use the
report_dont_touch  command.
This command sets the dont_touch  attribute on cell A.
fc_shell> set_dont_touch [get_cells A] true
To remove the dont_touch  attribute, use the remove_attributes  command or the
set_dont_touch  command set to false, as shown in the following two commands:
fc_shell> remove_attributes [get_cells A] dont_touch
fc_shell> set_dont_touch [get_cells A] false
The following table summaries the commands that you can use to set, remove, or report
the dont_touch  attribute on design objects, including modules, cells, nets, and library
cells. Yes denotes the command operation of the dont_touch  attribute is supported, while
No denotes the command operation is not supported.
Table 13
Command Support for the dont_touch Attribute on Design Objects
Command
Module
Cell
(Instance)
Net
Library cell
set_dont_touch
Yes
Yes
Yes
Yes
set_attribute
Yes
Yes
Yes
Yes
define_user_attribute
No
No
No
No
get_attribute
Yes
Yes
Yes
Yes
remove_attributes
Yes
Yes
Yes
Yes
report_dont_touch
Yes
Yes
Yes
No
set_dont_touch 
unmapped_object
No
No
Yes
NA
Fusion Compiler™ User Guide
W-2024.09-SP3
173

<!-- page 174 -->

Chapter 2: Preparing the Design
Controlling the Optimization of Cells, Nets, Pins, and Ports
Feedback
Restricting Optimization to Cell Sizing Only
To allow only sizing on cells or instances during optimization, use the set_size_only 
command. The command places the size_only  attribute on specified cells or instances to
prevent them from being modified or replaced except cell sizing.
To query the size_only  attribute, use the report_attributes, get_attribute, or
report_cells  command. To remove the attribute, use the remove_attributes  command
or the set_size_only  command set to false.
This example sets the size_only  attribute on a specific cell.
fc_shell> set_size_only [get_cells cell_name] true
This example queries the size_only  attribute on the cell_name cell.
fc_shell> get_attribute [get_cells cell_name] size_only
This example reports all the size_only  information on design objects in the current
design.
fc_shell> report_size_only -all
Preserving Networks During Optimization
You can preserve networks, such as clock trees, during optimization by using the
set_dont_touch_network  command. The command places the dont_touch  attribute
on the clocks, pins, or ports to prevent the cells and nets in the transitive fanout of the
network from being modified or replaced.
By default, the command preserves both clock paths and clock as data paths and
propagates the dont_touch  attribute throughout the hierarchy of the network. To preserve
clock paths only, specify the -clock_only  option. To remove the dont_touch  attribute
from the network, specify the -clear  option.
This example sets the dont_touch  attribute on the CLK clock network.
fc_shell> set_dont_touch_network [get_clocks CLK]
This example sets the dont_touch  attribute on the CLK clock paths only.
fc_shell> set_dont_touch_network [get_clocks CLK] -clock_only
This example removes the dont_touch  attribute from the CLK clock network.
fc_shell> set_dont_touch_network [get_clocks CLK] -clear
Fusion Compiler™ User Guide
W-2024.09-SP3
174

<!-- page 175 -->

Chapter 2: Preparing the Design
Controlling the Optimization of Cells, Nets, Pins, and Ports
Feedback
Marking the Clock Networks
If a block does not contain clock trees, you should perform optimization using ideal clocks.
To mark all clock networks as ideal, use the following command:
foreach_in_collection mode [all_modes] {
 current_mode $mode
 set_ideal_network [all_fanout -flat -clock_tree]
}
To model the clock tree effects for placement, you should also define the uncertainty,
latency, and transition constraints for each clock by using the set_clock_uncertainty,
set_clock_latency, and set_clock_transition  commands.
Before performing clock tree synthesis, you must use the remove_ideal_network 
command to remove the ideal setting on the fanout of the clock trees.
Disabling Design Rule Checking (DRC)
You can disable design rule checking (DRC) on clock, constant, scan enable, and scan
clock nets by using the set_auto_disable_drc_nets  command.
To control design rule checking on specific nets in the current design, use the options with
the set_auto_disable_drc_nets  command as shown in Table 14.
Table 14
Options for the set_auto_disable_drc_nets Command
Use this option
To do this
-none
Enable DRC for all nets.
-all
Disable DRC on all clock, constant, scan enable, and
scan clock nets.
-constant true | false
Disable (set to true) or enable (set to false) DRC on
constant nets.
-on_clock_network true | false
Disable (set to true) or enable (set to false) DRC on
clock networks.
-scan true | false
Disable (set to true) or enable (set to false) DRC on
scan enable and scan clock nets.
For example, to enable design rule checking for all clock, constant, scan enable, and scan
clock nets, specify the -none  option:
fc_shell> set_auto_disable_drc_nets -none
Fusion Compiler™ User Guide
W-2024.09-SP3
175

<!-- page 176 -->

Chapter 2: Preparing the Design
Controlling the Optimization of Cells, Nets, Pins, and Ports
Feedback
To disable design rule checking on nets connecting to clocks and constants, set the
-on_clock_network  and -constant  options to true, as shown in the following example
and figure:
fc_shell> set_auto_disable_drc_nets \
   -on_clock_network true -constant true
Figure 26
DRC Disabled Clock and Constant Nets Highlighted
clkA
clkB
clkC
clksel
clkD
in
logic 1
const_sel
clkE
DRC disabled clock net
DRC disabled constant net
Preserving Pin Names During Sizing
By default, optimization can change the pin names of leaf cells during sizing if the
functionality of the resulting circuit is equivalent. The Fusion Compiler  tool automatically
updates its version of the internal constraints to reflect the new pin name if the pin is
part of an exception constraint. If this occurs, it means that the original constraints used
to constrain the block in the Fusion Compiler  tool cannot be used for signoff purposes;
instead, you must write out the constraints from the Fusion Compiler  tool and include
these constraints with the resulting block.
Fusion Compiler™ User Guide
W-2024.09-SP3
176

<!-- page 177 -->

Chapter 2: Preparing the Design
Controlling the Optimization of Cells, Nets, Pins, and Ports
Feedback
This behavior provides the optimization engine with the most flexibility to select cells and
improve the cost functions. You can restrict this sizing capability so that the constraints
remain unchanged through optimization by setting the opt.common.preserve_pin_names 
application option. This application option defaults to the setting of never, and accepts
values of either never  or always.
To restrict sizing to pin-name equivalent cells, use the following command:
fc_shell> set_app_options \
   -name opt.common.preserve_pin_names -value always
To restore the default behavior, use the following command:
fc_shell> set_app_options \
   -name opt.common.preserve_pin_names -value never
Preserving Ports of Existing Hierarchies
During optimization and clock tree synthesis, the tool can create new ports on existing
hierarchical blocks. To prevent the tool from doing so, use the set_freeze_ports 
command and set the freeze_clock_port  attribute to true  on the corresponding cell
instance.
You can prevent the tool from adding clock ports, data ports, or both by using the -clock,
-data, or -all  option. For example, to prevent the tool from creating additional clock ports
on the MBX22 cell instance, use the following command:
fc_shell> set_freeze_ports -clock [get_cells MBX22] true
To report the freeze-port settings, use the report_freeze_ports  command.
Isolating Input and Output Ports
You can isolate input and output ports to improve the accuracy of timing models. To insert
isolation logic at specified input or output ports, use the set_isolate_ports  command.
Isolation logic can be either a buffer or a pair of inverters; by default, the command places
buffers to isolate
•
An input port from its fanout networks
•
An output port from its driver
When you specify the -force  option with the set_isolate_ports  command, the tool
ensures that the library cells specified by the -driver  option are not sized.
Fusion Compiler™ User Guide
W-2024.09-SP3
177

<!-- page 178 -->

Chapter 2: Preparing the Design
Controlling the Optimization of Cells, Nets, Pins, and Ports
Feedback
Note that the tool does not place isolation logic on the following ports:
•
Bidirectional ports
•
Ports defined as clock sources or power pins
•
Ports connected to nets that are marked with the dont_touch  attribute
Example
The following commands insert isolation logic to
•
Input port in3 with a buffer
•
Output port out1 with a buffer
•
Output port out3 with the LIBCELL_BUFF library cell
•
Output port out4 with a pair of inverters
fc_shell> set_isolate_ports {in3 out1}
fc_shell> set_isolate_ports -driver LIBCELL_BUFF out3 -force
fc_shell> set_isolate_ports -type inverter out4
The following figures show the design without and with the isolation logic inserted by the
set_isolate_ports  commands, including buffers and an inverter pair:
Q
D
Q
D
Q
D
Without port isolation
Q
D
Q
D
Q
D
After running the port isolation commands
in1
clk
out3
rst
in3
in2
out4
out2
out1
out1
out2
out3
out4
in1
clk
rst
in2
in3
LIBCELL_BUFF
Fusion Compiler™ User Guide
W-2024.09-SP3
178

<!-- page 179 -->

Chapter 2: Preparing the Design
Controlling the Optimization of Cells, Nets, Pins, and Ports
Feedback
Fixing Multiple-Port Nets
Multiple-port nets include
•
Feedthrough nets, where an input port feeds into an output port
•
Nets connected to multiple output ports, logically equivalent outputs
Feedthrough net
Logically equivalent outputs
Multiple-port nets, which are represented with the assign  statement in the gate-level
netlist, might cause design rule violations further in the design flow. By default, the tool
does not fix multiple-port nets during optimization.
You can enable multiple-port-net fixing for
•
The logic_opto  and initial_drc  stages, which are earlier stages of the
compile_fusion  command, by using the set_fix_multiple_port_nets  command
This command sets the fix_multiple_port_nets  attribute on the specified objects.
•
The initial_opto  and final_opto  stages, which are later stages of the
compile_fusion  command, by setting the opt.port.eliminate_verilog_assign 
application option to true
This application option is false  by default.
If you want to fix multiple-port nets, use the set_fix_multiple_port_nets  command and
fix these issues during the early stages of the compile_fusion  command, when the tool
can perform more optimization techniques.
If you do not explicitly specify a multiple-port-net setting using
the set_fix_multiple_port_nets  command, but you set the
opt.port.eliminate_verilog_assign  application option to true, the tool
issues the following message and uses the set_fix_multiple_port_nets -all 
-buffer_constants  command setting to fix multiple-port nets during the logic_opto  and
initial_drc  stages of the compile_fusion  command:
Information: The opt.port.eliminate_verilog_assign application option has 
 been
set to true. The tool will run set_fix_multiple_port_nets -all 
 -buffer_constant by
Fusion Compiler™ User Guide
W-2024.09-SP3
179

<!-- page 180 -->

Chapter 2: Preparing the Design
Controlling the Optimization of Cells, Nets, Pins, and Ports
Feedback
internally enabling MPN fixing due to the absence of explicit 
 set_fix_multiple_port_nets
constraint. (MPN-0004)
However, if you explicitly specify a multiple-port-net setting using the
set_fix_multiple_port_nets  command, the tool honors it. For example, the following
settings enable multiple-port-net fixing for feedthrough nets during the logic_opto  and
initial_drc  stages and all nets during the initial_opto  and final_opto  stages of the
compile_fusion  command:
fc_shell> set_fix_multiple_port_nets -feedthroughs
fc_shell> set_app_options \
   -name opt.port.eliminate_verilog_assign  -value true
The following settings disable multiple-port-net fixing for all nets during the logic_opto 
and initial_drc  stages and enables it for all nets during the initial_opto  and
final_opto  stages of the compile_fusion  command:
fc_shell> set_fix_multiple_port_nets -default
fc_shell> set_app_options \
   -name opt.port.eliminate_verilog_assign  -value true
During multiple-port-net fixing, the tool performs the following tasks in sequence:
1. Rewires the connections to ensure that each net is connected to one hierarchical port,
if possible.
The tool first performs rewiring to avoid unnecessary buffering. The tool also rewires
across the hierarchy because boundary optimization is enabled by default.
2. Inserts buffers or inverters to the nets that are not fixed by rewiring.
Controlling the Addition of New Cells to Modules, Hierarchical
Cells, and Voltage Areas
To control the addition of new cells to
•
Modules or hierarchical cells, use the set_allow_new_cells  command
•
Voltage areas, use the -allow_new_cells  option with the
create_voltage_area_rule  command
You can use these settings to prevent new cells from being added to the top-level
hierarchies and voltage areas of abutted designs. These settings are saved in the design
library and honored by the tool throughout the implementation flow.
The following example prevents new cells from being added to the top-level module:
fc_shell> set_allow_new_cells \
   [get_attribute [current_block] top_module] false
Fusion Compiler™ User Guide
W-2024.09-SP3
180

<!-- page 181 -->

Chapter 2: Preparing the Design
Controlling the Optimization of Cells, Nets, Pins, and Ports
Feedback
The following example prevents new cells from being added to the M1 module:
fc_shell> set_allow_new_cells [get_modules M1] false
The following example prevents new cells from being added to the U22 hierarchical cell:
fc_shell> set_allow_new_cells [get_cells U22] false
The following example prevents new cells from being added to the VA1 voltage area:
fc_shell> create_voltage_area_rule -name VA1_rule \
   -allow_new_cells false -voltage_areas VA1
Specifying a Cell Name Prefix for Optimization
You can specify a name prefix for the cells added on the data nets during optimization by
using the opt.common.user_instance_name_prefix  application option.
The following example specifies a name prefix of
•
CF_ for the cells added on the data nets during the compile_fusion  command
•
CO_ for the cells added on the data nets during the clock_opt  command
•
RO_ for the cells added on the data nets during the route_opt  command
fc_shell> set_app_options \
   -name opt.common.user_instance_name_prefix -value "CF_"
fc_shell> compile_fusion
 
fc_shell> set_app_options \
   -name opt.common.user_instance_name_prefix -value "CO_"
fc_shell> clock_opt
fc_shell> set_app_options \
   -name opt.common.user_instance_name_prefix -value "PO_"
fc_shell> route_opt
To specify a name prefix for the cells added on the clock network during clock tree
synthesis, use the cts.common.user_instance_name_prefix  application option, as
described in Defining a Name Prefix for Clock Cells.
Fusion Compiler™ User Guide
W-2024.09-SP3
181

<!-- page 182 -->

Chapter 2: Preparing the Design
Specifying Settings for Preroute Optimization
Feedback
Specifying Settings for Preroute Optimization
Optimizing the design for performance, power, and area (PPA) is one of the primary goals
of the tool. The following topics describe how to specify settings for performance, power,
and area optimization at the preroute stage:
•
Specifying Parasitic Estimation Settings for the Preroute Optimization
•
Specifying Automatic Via Ladder Insertion Settings for Preroute Optimization
•
Assigning Nondefault Routing Rules to Critical Nets
•
Enabling Area Recovery in Regions of High Utilization
•
Enabling Advanced Logic Restructuring
Specifying Parasitic Estimation Settings for the Preroute
Optimization
The following topics describe how you can control parasitic estimation during the preroute
stage of the design flow:
•
Enabling Global-Route-Layer-Based (GRLB) Preroute Optimization
•
Enabling Route-Driven Estimation (RDE) for Preroute Optimization
Enabling Global-Route-Layer-Based (GRLB) Preroute
Optimization
To improve correlation with the postroute stage of the design flow, you can enable
global-route-layer-based RC estimation during the compile_fusion  and clock_opt 
commands. With this feature, the tool uses global routes for all nets and identifies the
layers with the most appropriate per-unit resistance values. The nets are then constrained
to minimum and maximum layers for preroute RC estimation.
To enable this feature, use the opt.common.use_route_aware_estimation  application
option. If you set it to
•
auto, the feature is enabled only when there is a variation in the per-unit resistance
value of the different routing layers
•
true, the feature is enabled irrespective of the variation in the per-unit resistance value
of the different routing layers
If you enable this feature, use the remove_route_aware_estimation  command to
remove all global route based estimation before you perform routing.
Fusion Compiler™ User Guide
W-2024.09-SP3
182

<!-- page 183 -->

Chapter 2: Preparing the Design
Specifying Settings for Preroute Optimization
Feedback
Enabling Route-Driven Estimation (RDE) for Preroute
Optimization
To improve correlation with the postroute stage of the design flow, the tool can perform
global routing, perform extraction based on the global routes, and use this parasitic
information when performing optimization.
If the tool detects that the technology used by the design is an advanced technology
node that is less than 16 nm, the tool enables this feature by default. To enable it for any
technology, set the opt.common.enable_rde  application option to true.
When enabled, the tool performs route-driven parasitic estimation during the final_opt 
stage of the compile_fusion  and clock_opt  commands. The parasitic information is
stored in the design library and used during subsequent optimization steps. If you enable
this feature, you should enable it for all subsequent preroute optimization steps in the
design flow.
During route-driven estimation, the tool honors the capacitance and resistance scaling
factors specified with the -early_cap_scale, -late_cap_scale, -early_res_scale,
and -late_res_scale  options of the set_extraction_options  command.
When route-driven estimation is enabled, the tool ignores the setting of the
opt.common.use_route_aware_estimation  application option, which enables global-
route-layer-based (GRLB) RC estimation.
Specifying Automatic Via Ladder Insertion Settings for Preroute
Optimization
A via ladder is a stacked via that starts from the pin layer and extends into the upper
routing layers. Using via ladders during optimization improves the performance and
electromigration robustness of a design. The tool can automatically insert via ladders for
cell pins on timing-critical paths during the compile_fusion  and clock_opt  commands.
To perform via ladder insertion during preroute optimization,
1. Ensure that the via ladder rules are defined as described in Defining Via Ladder Rules.
2. Specify the via ladders that can be used for specific library pins by using the
set_via_ladder_candidate  command, as described in Specifying Via Ladder
Candidates for Library Pins.
Fusion Compiler™ User Guide
W-2024.09-SP3
183

<!-- page 184 -->

Chapter 2: Preparing the Design
Specifying Settings for Preroute Optimization
Feedback
3. (Optional) Enable high-performance and electromigration via ladder insertion for critical
paths by setting the opt.common.enable_via_ladder_insertion  application option
to true.
4. (Optional) Enable the insertion of global-route-based via ladders on pins with via ladder
constraints by setting the route.global.insert_gr_via_ladders  application option
to true.
5. Perform optimization using the compile_fusion  or clock_opt  command.
Specifying Via Ladder Candidates for Library Pins
To specify the valid via ladders that can be used for a given library pin during preroute
optimization, use the set_via_ladder_candidate  command. You can specify only one
via ladder each time you use the set_via_ladder_candidate  command. To specify
multiple via ladder candidates for a library pin, use the command multiple times, as shown
in the following example:
fc_shell> set_via_ladder_candidate [get_lib_pins lib1/AND2/A1] \
   -ladder_name "VP4"
fc_shell> set_via_ladder_candidate [get_lib_pins lib1/AND2/A1] \
   -ladder_name "VP2"
The order in which you specify multiple via ladders for the same library pin indicates the
priority to use when selecting a via ladder to insert for that pin. Specify the via ladder
candidates starting with the highest priority. In the previous example, the tool gives the
VP4 via ladder priority over the VP2 via ladder.
Note:
If both the pattern_must_join  attribute and a via ladder candidate apply
to a pin, the via ladder has a higher priority than the pattern-based must-join
connection when both methods have the same estimated delay.
To specify that a library pin requires an electromigration via ladder, set the
is_em_via_ladder_required  pin attribute to true, as shown in the following example:
fc_shell> set_attribute [get_lib_pins lib1/INV4/A] \
   is_em_via_ladder_required true
If you set the is_em_via_ladder_required  pin attribute to true  for a specific
library pin, you must specify an electromigration via ladder as a candidate with the
set_via_ladder_candidate  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
184

<!-- page 185 -->

Chapter 2: Preparing the Design
Specifying Settings for Preroute Optimization
Feedback
A via ladder can be identified as an electromigration via ladder by using one of the
following methods:
•
By using the forElectromigration=1  construct when defining the via rule in the
technology file, as shown in the following example:
ViaRule "EMVP1" {
   ...
   ...
   ...
   forElectromigration=1
}
•
By setting the for_electro_migration  attribute to true, as shown in the following
example:
fc_shell> set_attribute [get_via_rules EMVP1] \
   for_electro_migration true
See Also
•
Defining Via Ladder Rules
Assigning Nondefault Routing Rules to Critical Nets
To improve timing QoR, you can enable the tool to automatically assign nondefault routing
rules to nets with critical timing.
When you enable this feature, the tool
•
Chooses candidate nets based on slack and length
•
Uses timing-driven optimization to assign nondefault routing rules to the nets
•
Optimizes buffering for these nets
To enable the feature, follow these steps.
1. Define nondefault routing rules by using the create_routing_rule  command.
For details, see Defining Nondefault Routing Rules.
2. Report routing rules by using the report_routing_rules  command.
3. Specify a prioritized list of nondefault routing rules for automatic assignment by using
the opt.common.optimize_ndr_user_rule_names  application option.
4. Enable the automatic assignment of nondefault routing rules during optimization by
setting the compile.flow.optimize_ndr  application option.
Fusion Compiler™ User Guide
W-2024.09-SP3
185

<!-- page 186 -->

Chapter 2: Preparing the Design
Specifying Settings for Preroute Optimization
Feedback
The following script example creates two nondefault routing rules, ndr_1w2s and
ndr_2w3s, and automatically assigns these nondefault routing rules to timing-critical nets
during optimization:
create_routing_rule "ndr_1w2s" -multiplier_spacing 2
create_routing_rule "ndr_2w3s" -multiplier_spacing 3 -multiplier_width 2
# Enables feature, defines priority
set opt.common.optimize_ndr_user_rule_names { ndr_1w2s ndr_2w3s }
set compile.flow.optimize_ndr
compile_fusion
Controlling Nondefault Routing Rule Assignment
To specify a critical range for nondefault routing rule for optimization, set the
compile.flow.optimize_ndr_critical_range  application option to a value between
0 and 1. The default is 0.05. The specified value y, as shown in the following example,
is used to calculate the slack range [y*WNS, WNS] where WNS is the worst negative
slack. Nets in the timing paths that have a slack value within the range are considered for
nondefault routing rule assignment.
fc_shell> set_app_options \
   -name compile.flow.optimize_ndr_critical_range -value y
To set the maximum number of nets considered for automatic nondefault routing rules
assignment, set the compile.flow.optimize_ndr_max_nets  application option to an
integer. The default is 2000. For example,
fc_shell> set_app_options \
   -name compile.flow.optimize_ndr_max_nets -value 5000
When both the compile.flow.optimize_ndr_critical_range  and
compile.flow.optimize_ndr_max_nets  application options are specified, the stricter
constraint has priority.
Enabling Area Recovery in Regions of High Utilization
For designs that cannot be legalized due to areas of high utilization, you can specify
that the tool perform area recovery in regions where the utilization is high by setting the
opt.common.small_region_area_recovery  application option to true.
When you enable this feature, the tool performs the area recovery during the
compile_fusion  and clock_opt  commands. However, doing so can slightly degrade the
timing QoR.
Enabling Advanced Logic Restructuring
To improve the area, timing, and power QoR, you can enable advanced logic restructuring.
To enable this feature for the final_opto  stage of the compile_fusion  and clock_opt 
Fusion Compiler™ User Guide
W-2024.09-SP3
186

<!-- page 187 -->

Chapter 2: Preparing the Design
Setting Up for Power-Related Features
Feedback
commands, use the opt.common.advanced_logic_restructuring_mode  application
option, as shown in the following table.
Table 15
Settings for the opt.common.advanced_logic_restructuring_mode Application
Option
To do this
Use this setting
Perform no restructuring
none  (default)
Perform restructuring to improve the area QoR
area
Perform restructuring to improve the timing QoR
timing
Perform restructuring to improve the power QoR
power
Perform restructuring to improve the area and timing QoR
area_timing
Perform restructuring to improve the timing and power QoR
timing_power
Perform restructuring to improve the area and power QoR
area_power
Perform restructuring to improve the area, timing, and power QoR
area_timing_power
When restructuring, the tool does not
•
Restructure across logical hierarchy
•
Consider cells with dont_touch, size_only, or fixed  attributes
•
Accept the results if it increases the wire length
However, if your design does not have congestion or routing issues, you can specify
that the tool accepts the restructuring results even if it increases the wire length by
setting the opt.common.advanced_logic_restructuring_wirelength_costing 
application option to medium  or none. The default is high.
Setting Up for Power-Related Features
The following topics describe the tasks you need to perform for setting up a design for
power-related features:
•
Annotating the Switching Activity
•
Enabling Leakage Power Optimization for the compile_fusion Command
•
Enabling Power Optimization for the clock_opt Command
•
Improving Yield By Limiting the Percentage of Low-Threshold-Voltage (LVT) Cells
Fusion Compiler™ User Guide
W-2024.09-SP3
187

<!-- page 188 -->

Chapter 2: Preparing the Design
Setting Up for Power-Related Features
Feedback
•
Updating Activity for Improved Power Optimization
•
Enabling the Power Integrity Features
Annotating the Switching Activity
When performing low-power placement and dynamic-power optimization, you obtain better
power savings if you annotate switching activity on the design. You can annotate the
switching activity in the following ways:
•
Read a switching activity file (SAIF) by using the read_saif  command.
The switching activity is scenario specific. So, when you use this command, ensure
that the current scenario is enabled for dynamic power optimization.
•
Set the switching activity by using the set_switching_activity  command.
When you use this command, you can set the switching activity for a specific mode,
corner, or scenario by using the -mode, -corner, or -scenario  options. When doing
so, ensure that the scenarios you specify or the scenarios corresponding to the modes
and corners you specify are enabled for dynamic power optimization.
If you do not specify the switching activity, the tool applies the default toggle rate to the
primary inputs and black box outputs and then propagates it throughout the design.
To report the switching activity of a block, use the report_activity  command. To
remove switching activity of specific nets, pins, ports, or the entire block, use the
reset_switching_activity  command.
Using RTL Switching Activity With a Name-Mapping File
To use an RTL SAIF file in the Fusion Compiler  tool, use the following steps:
1. After reading and elaborating the design, use the saif_map -start  command, which
creates a name-mapping database during synthesis that the tool then uses for power
analysis and optimizaiton.
2. (Optional) Manually change the name mapping as described in Controlling the Name
Mapping.
3. Read in the same RTL SAIF file by using the read_saif  command. Reading an RTL
SAIF file does not affect the name-mapping database.
4. Perform optimization and other design changes.
5. Generate a binary name-mapping file that maps RTL object names to gate-level
objects by using the saif_map -write_map  command, which is needed if you want
to continue the flow using ASCII files in a later Fusion Compiler  session. In the
Fusion Compiler™ User Guide
W-2024.09-SP3
188

<!-- page 189 -->

Chapter 2: Preparing the Design
Setting Up for Power-Related Features
Feedback
subsequent session, use the saif_map -read_map  command to read the saved file
and begin tracking further changes to object names.
6. (Optional) Generate an ASCII name-mapping file for use with the PrimePower tool by
using the saif_map -write_map -type primepower -essential  command.
Controlling the Name Mapping
In the SAIF-map flow, the name-mapping database tracks the changes to pin, port, cell,
and net names that occur during optimization. It contains the original name for each
object, so that the original SAIF can be applied even after optimization.
You can manually control the name mapping in the database by using the saif_map 
command as shown in the following table.
Table 16
Options for Manually Controlling the Name Mapping
To do this
Use this option of the
saif_map command
Specify a name mapping for an object and overwrite the
name mapping that might exist in the database
-set_name
Add a name mapping to the existing mapping in the
database
-add_name
Apply the name mapping specified with the -set_name  or
-add_name  option to the logically inverted object
-inverted, with -set_name  or
-add_name
Change an object name using a name rule, when reading in
the SAIF file
-change_name
Report all manual name-mapping settings specified
-report
Remove the name mapping settings for specific objects
-remove_name
Reset the name-mapping settings by clearing all manually
created name mappings and name rules
-reset
Retrieve name-mapping settings from the database
-get_saif_names,
-get_object_names
Fusion Compiler™ User Guide
W-2024.09-SP3
189

<!-- page 190 -->

Chapter 2: Preparing the Design
Setting Up for Power-Related Features
Feedback
Scaling the Switching Activity
If the clock frequency used in the SAIF file is different from the clock frequency used in
the Fusion Compiler  tool, you can scale the switching activity by performing the following
steps:
1. Read in the SAIF file by using the read_saif  command.
2. Enable scaling by setting the power.use_generated_clock_scaling_factor 
application option to on.
3. Scale the switching activity by using the set_power_clock_scaling  command.
When you use this command, you must specify the following:
◦
The clock objects associated with the switching activity you want to scale
◦
The clock period used in the SAIF file by using the -period  option or the ratio
between the clock period used in the SAIF file and the clock period used in the
Fusion Compiler  tool by using the -ratio  option
In addition, you can specify the scenario for which to apply the scaling by using the
-scenario  option.
The following example reads in a SAIF file, enables scaling, scales the switching activity
associated with clocks named CLK1 and CLK2 by a ratio of five, and scales the switching
activity associated with clock named CLK3 by a ratio of two:
fc_shell> read_saif top.saif
fc_shell> set_app_options -list \
  {power.use_generated_clock_scaling_factor true}
fc_shell> set_power_clock_scaling -ratio 5 {CLK1 CLK2}
fc_shell> set_power_clock_scaling -ratio 2 {CLK3}
If you run the set_power_clock_scaling  command again for the same clock, the tool
scales the already scaled switching activity.
When you use the set_power_clock_scaling  command, the tool scales only the
switching activity applied with the read_saif  command. The tool does not scale the
following:
•
Switching activity applied with the set_switching_activity  command
•
Switching activity within block abstracts
The scaled switching activity is persistent in the design. You can write it out by using the
write_saif  command and use it in the subsequent steps of the design flow.
Fusion Compiler™ User Guide
W-2024.09-SP3
190

<!-- page 191 -->

Chapter 2: Preparing the Design
Setting Up for Power-Related Features
Feedback
Specifying Switching Probability for Supply Nets
The leakage power of a block is scaled based on the switching probability of its
supply nets, which represents the fraction of time a supply net is in the on state.
You can specify the switching probability for one or more supply nets by using the
set_supply_net_probability -static_probability  command. By default, the
switching probability is applied to the current scenario and the corresponding mode and
corner. To specify modes, corners, or scenarios in which to apply the setting, use the
-modes, -corners, or -scenarios  option. To get the switching probability of a supply
net, use the get_supply_net_probability  command, and to reset the value, use the
reset_supply_net_probability  command.
By default, the tool propagates supply net activity through power switches and determines
the static probability of the switched supply net based on the UPF power switch constraint.
For example, consider the following UPF power switch constraint:
create_power_switch my_switch \
   -output_supply_port {vout VDDS} \
   -input_supply_port {vin VDD} \
   -control_port {ms_sel ctrl1} \
   -control_port {ms_ctrl ctrl2} \
   -on_state {on vin {ms_ctrl && !ms_sel}}
The tool derives the static probability of the supply net named VDDS, which is connected
to the output of the power switch, based on the probability of the power switch being on.
This is derived based on the following:
•
The Boolean function specified with the -on_state  option, which is ms_ctrl && !
ms_sel, and the switching activity (static probability) of the nets connected to the
corresponding control ports, which are nets named ctrl1 and ctrl2.
•
The switching probability of the supply net connected to the input supply port specified
with the -on_state  option, which is the supply net named VDD.
The following application options control whether dynamic and leakage power are scaled
based on the supply switching activity:
•
The power.scale_dynamic_power_at_power_off  option controls whether dynamic
power is scaled. The default is false  (no scaling).
•
The power.scale_leakage_power_at_power_off  option controls whether leakage
power is scaled. The default is true  (scaling is performed).
Enabling Leakage Power Optimization for the compile_fusion
Command
By default, the tool performs leakage power optimization during compile. To produce
optimal leakage power optimization, use libraries with multithreshold voltage group cells.
Fusion Compiler™ User Guide
W-2024.09-SP3
191

<!-- page 192 -->

Chapter 2: Preparing the Design
Setting Up for Power-Related Features
Feedback
To set up leakage optimization,
1. Enable at least one scenario for leakage power by using the set_scenario_status 
-leakage_power true  command.
For example,
fc_shell> set_scenario_status -leakage_power true SC1
If the block has multiple scenarios enabled for leakage power, the tool uses the worst-
case leakage value of all the specified scenarios.
2. Set the threshold_voltage_group  attribute on the reference library cells.
For example,
fc_shell> set_attribute [get_lib_cells -quiet lib1_name/*] \
   threshold_voltage_group HVT
3. Set the threshold_voltage_group  attribute to one of the three built-in threshold
voltage group types: high, normal, or low threshold voltage.
If there are more than three threshold-voltage groups, you should group them into the
three voltage group types as follows:
fc_shell> set_threshold_voltage_group_type \
-type high_vt {HVT HVTX}
fc_shell> set_threshold_voltage_group_type \
-type low_vt {LVT LVTX}
fc_shell> set_threshold_voltage_group_type \
-type normal_vt {RVT RVTX}
Reporting Leakage Power
To check your leakage power, use the report_power  command. By default, state-
dependent leakage power is used to calculate leakage power. To change the leakage
power calculation mode, set the power.leakage_mode  application option. For example, to
set the application option to average  do the following:
fc_shell> set_app_options -name power.leakage_mode -value average
To report threshold voltage usage, use the report_threshold_voltage_groups 
command. Classification is based on the threshold_voltage_group  attribute from the
reference library cells or the default_threshold_voltage_group  attribute on the library.
You can also set the attributes on the objects by using the set_attribute  command.
You can generate several types of reports with the report_threshold_voltage_groups 
command. For example, the summary report (using the -summary  option) lists the
number, area, and percentage of cells in each threshold voltage group. The default report
(without using any options) shows the cell count and area based on the following groups:
repeater, combinational, register, sequential, clock network, and physical-only cells. For
Fusion Compiler™ User Guide
W-2024.09-SP3
192

<!-- page 193 -->

Chapter 2: Preparing the Design
Setting Up for Power-Related Features
Feedback
the repeater, register, and clock network cell groups, you can obtain additional information
by using the -detailed  option.
The -hierarchy  option of the report_threshold_voltage_groups  command generates
a report based on the design hierarchy. The report shows the cell count, area, and
area ratio for a top-level block and its subblocks. The -hierarchy  option is mutually
exclusive with the other report types, but can be used with the -datapath_cells_only 
and -standard_cells_only  options.
You can restrict the hierarchy-based report to specific threshold voltage groups by using
the -hier_vt_groups  option. You can also specify to report only the top-level cells that
contain more than a specified number of constituent cells by using the -hier_threshold 
option. These options must be used with the -hierarchy  option.
If you specify a cell list, a separate report is created for each top-level cell in the list.
Enabling Power Optimization for the clock_opt Command
The Fusion Compiler  tool can optimize both dynamic and static (leakage) power.
•
Dynamic power
This is the energy dissipated due to the voltage or logic transitions in the design
objects, such as cells, pins, and nets. The dynamic power consumption is directly
proportional to the number and frequency of transitions in the design.
•
Static (leakage) power
This is the energy dissipated even when there are no transitions in the circuit. This is
also known as leakage power and depends on the device characteristics. The main
contributor to leakage power is the sub-threshold-voltage leakage in the device. At
lower technology nodes, leakage power consumption contributes significantly to the
total power consumption of the circuit.
The following topics describe how to enable the different types of power optimization the
tool performs:
•
Performing Conventional Leakage-Power Optimization
•
Performing Dynamic-Power Optimization
•
Performing Total-Power Optimization
Fusion Compiler™ User Guide
W-2024.09-SP3
193

<!-- page 194 -->

Chapter 2: Preparing the Design
Setting Up for Power-Related Features
Feedback
Performing Conventional Leakage-Power Optimization
To set up for conventional leakage-power optimization during the preroute optimization
stage, perform the following:
1. Ensure that at least one scenario is enabled for leakage-power optimization by
using the set_scenario_status -leakage_power true  command and the
set_qor_strategy -metric leakage_power | total_power  command for deciding
the target of power flow.
2. (Optional) Change the effort level for power optimization by setting the
set_qor_strategy -mode  command to balanced  or extreme_power. The default is
balanced. This effort control for the power flow.
When you use these settings, the tool performs conventional leakage-power optimization
during the clock_opt  command. However, it does not perform any dynamic-power
optimization.
Performing Dynamic-Power Optimization
To set up for dynamic-power optimization during the preroute optimization stage, perform
the following:
1. Annotate switching activity on the design, as described in Annotating the Switching
Activity.
2. Ensure that at least one scenario is enabled for dynamic-power optimization by using
the set_scenario_status -dynamic_power true  command.
When you use these settings, the tool performs dynamic-power optimization during the
clock_opt  command. However, it does not perform any leakage-power optimization.
Performing Total-Power Optimization
Total power optimization considers the combined leakage- and dynamic-power cost during
optimization. To setup for total-power optimization,
1. Setup for leakage-power optimization by performing the following steps:
a. Ensure that at least one scenario is enabled for leakage-power optimization by
using the set_scenario_status -leakage_power true  command.
2. Setup for dynamic-power optimization by performing the following steps:
a. Annotate switching activity on the design, as described in Annotating the Switching
Activity.
b. Ensure that at least one scenario is enabled for dynamic-power optimization by
using the set_scenario_status -dynamic_power true  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
194

<!-- page 195 -->

Chapter 2: Preparing the Design
Setting Up for Power-Related Features
Feedback
When you use this setting, the tool performs total-power optimization during the
clock_opt  command.
Improving Yield By Limiting the Percentage of
Low-Threshold-Voltage (LVT) Cells
The Fusion Compiler  tool can perform percentage-LVT-based optimization. By limiting the
percentage of LVT cells in a block, you can improve yield of your design. You can also use
this feature during the early design phases to get an idea of the quality of the RTL.
To set up for percentage-LVT-based optimization,
1. Specify the LVT library cell group as shown in the following example:
fc_shell> remove_attributes -quiet  \
 [get_lib_cells -quiet */*] threshold_voltage_group
fc_shell> set_attribute [get_lib_cells -quiet *lvt*/*] \
   threshold_voltage_group LVT
fc_shell> set_threshold_voltage_group_type \
   -type low_vt LVT
Ensure that the LVT library cells you specify
◦
Have a valid purpose defined by using the set_lib_cell_purpose  command
and are included in the appropriate target-library subsets defined by using the
set_target_library_subset  command
◦
Do not have a dont_touch  or dont_use  attribute setting
2. Specify the percentage limit for LVT cells by using the set_multi_vth_constraint 
-low_vt_percentage  command.
To specify the limit as a percentage of the
◦
Cell count, use the -cost cell_count  option
◦
Cell area, use the -cost area  option
To reset this constraint, use the reset_multi_vth_constraint  command, and to
report it, use the report_multi_vth_constraint  command.
After you set up percentage-LVT-based optimization, when you run the compile_fusion,
clock_opt, or route_opt  command, the tool uses the specified LVT cell percentage
constraint for the data path cells in the block. However, to minimize QoR disturbance,
the tool limits the percentage-LVT-based optimization performed during the route_opt 
command. Therefore, it is important to enable this feature earlier in the design flow.
Fusion Compiler™ User Guide
W-2024.09-SP3
195

<!-- page 196 -->

Chapter 2: Preparing the Design
Setting Up for Power-Related Features
Feedback
Note:
LVT cells have a smaller cell delay, but higher leakage power dissipation.
Therefore, limiting the number of LVT cells reduces leakage-power dissipation.
However, to further reduce leakage power, enable leakage power optimization
for the different stages of the design flow.
Updating Activity for Improved Power Optimization
The PrimePower In-Design flow in the Fusion Compiler  tool uses input waveform
information from the RTL FSDB file and performs time-based analysis to update the
activity for enhanced power estimation accuracy. Figure 27  shows the PrimePower in-
design flow in the Fusion Compiler  tool, indicating points in the flow where you can run
the PrimePower tool. For the best correlation with standalone PrimePower time-based
analysis results, run the PrimePower tool after the route_opt  command.
Figure 27
The PrimePower In-Design Flow
Use the set_indesign_primepower_options  command to set PrimePower analysis
options for the In-Design flow. You must specify the RTL activity file with the -fsdb  option
and the path to the PrimePower executable with the -pwr_shell  option. Other options
allow you to specify details about the FSDB file, settings for distributed or concurrent
processing, settings for scenarios and libraries, and output files.
Fusion Compiler™ User Guide
W-2024.09-SP3
196

<!-- page 197 -->

Chapter 2: Preparing the Design
Setting Up for Power-Related Features
Feedback
Use the update_indesign_activity  command to perform the analysis, which includes
the following tasks:
•
Invokes the PrimePower tool and reads the design data which includes the netlist,
libraries, PVT settings, constraints, parasitics, essential name mapping data, UPF, and
so on. Library details come from the design database stored in the Fusion Compiler
tool memory.
•
Reads the RTL FSDB file into the PrimePower tool and performs time-based analysis
to generate a gate-level SAIF.
•
Reads the gate-level SAIF back into the Fusion Compiler  tool.
Set the power scenario as the current scenario before starting analysis with the
update_indesign_activity  command. Activity is refreshed for the current scenario.
If you specify multiple scenarios using the -scenarios  option of the
set_indesign_primepower_options  command, the refreshed gate-level SAIF from
the PrimePower tool is read back into the Fusion Compiler  tool for all of the specified
scenarios.
The PrimePower In-Design UI allows you to pass input waveforms using the native
ZeBu database (ZTDB). The -ztdb  option of the set_indesign_primepower_options 
command sets up PrimePower In-Design to create a script using the
update_indesign_activity  command. This script uses the PrimePower read_ztdb 
command to perform time-based analysis and issues a gate-level SAIF file that is
automatically back-annotated into the Fusion Compiler  tool.
Specifying Distributed Analysis
For faster runtime, use distributed analysis, which is disabled by default in the PrimePower
tool.
To enable distributed analysis in the PrimePower tool, specify the following options with
the set_indesign_primepower_options  command:
•
-num_processes: Use this option to specify the number of hosts to launch. The value
must be greater than 1.
•
-submit_command  or -host_names: Use either of these options to specify the
configuration of host machines.
•
-max_cores: Use this option to specify the maximum number of cores. The default is 4.
The tool prints the following message if valid options are specified:
Information: PrimePower is being called in distributed mode
Fusion Compiler™ User Guide
W-2024.09-SP3
197

<!-- page 198 -->

Chapter 2: Preparing the Design
Setting Up for Power-Related Features
Feedback
Using Multiple FSDBs
PrimePower In-Design can run multiple FSDBs or ZTDBs, generating gate-level SAIF files
to be merged during activity refresh. These files must be specified as a list with the -fsdbs 
or -ztdbs  options.
Delaying Shifted Timing Analysis
Use the -delay_shifted_event_analysis  option to perform glitch activity estimation
and delay-shifted timing analysis with PrimePower In-Design. Delay-shifted power analysis
shifts all the events by a delay factor associated with the corresponding pin or cell.
Using delay shifting, you can model glitch power consumption using RTL vectors without
running gate-level simulation completely.
Application Options for PrimePower In-Design
The following table shows the application options effective for PrimePower In-Design:
Table 17
Application Options for PrimePower In-Design
Application Options
Effect on InDesign PrimePower
time.delay_calc_waveform_analysis_mode
When you set this application
option to full_design, the
delay_calc_waveform_analysis_mode 
application variable is also set to
full_design.
power.built_in_name_mapping_mode
When you set the value of this application
option to 1  or 2, the tool runs the
set_power_name_mapping_options 
command with the -effort_level  option
set to 1.
power.indesign_primepower_use_capp
When you enable the older
cycle-accurate-peak-power (CAPP) flow
engine over C-CAPP, you can perform
PrimePower activity propagation.
Fusion Compiler™ User Guide
W-2024.09-SP3
198

<!-- page 199 -->

Chapter 2: Preparing the Design
Setting Up for Power-Related Features
Feedback
Enabling the Power Integrity Features
The Fusion Compiler  tool provides the following techniques for ensuring power integrity of
the design:
•
Dynamic power shaping (DPS), which reduces transient power by utilizing concurrent
clock and data optimization (useful skew) techniques.
•
Voltage-drop-aware placement, which use the voltage (IR) drop values of cells to
identify areas of high power density and spread the cells with high voltage drop values
to reduce the power density of such areas.
To set up for the recommended power integrity flow, perform the following steps:
1. Enable the power integrity flow by setting the opt.common.power_integrity 
application option to true.
When you do so, the Fusion Compiler  uses the following techniques during the
different stages of the design flow:
a. Dynamic power shaping (DPS) during the final_opto  stage of the
compile_fusion  command
b. Voltage-drop-aware placement during the clock_opt  command
2. (Optional) Specify that the tool should not reduce the voltage drop at the expense
of the timing QoR by reducing the power integrity effort level by setting the
opt.common.power_integrity_effort  application option to low.
The default is high, and by default the tool tries to reduce the voltage drop to less than
eight percent of the supply voltage at the expense of the timing QoR.
3. (Optional) Specify a maximum voltage drop threshold by using the
opt.common.ir_drop_threshold  application option.
The default is eight percent of the supply voltage. If you change the default effort level
by setting the opt.common.power.integrity_effort  application option to low,
the tool ignores the threshold specified with the opt.common.ir_drop_threshold 
application option.
4. Specify settings for dynamic power shaping as described in Setting Up for Dynamic
Power Shaping.
5. Specify settings for voltage-drop-aware placement as described in Setting Up for
Voltage-Drop-Aware Placement.
6. (Optional) Enable IR-driven sizing, which uses the RedHawk dynamic voltage drop
analysis results to identify cells involved in voltage drop violations, and then tries to
Fusion Compiler™ User Guide
W-2024.09-SP3
199

<!-- page 200 -->

Chapter 2: Preparing the Design
Setting Up for Power-Related Features
Feedback
replace those cells with cells having smaller leakage current. To enable this feature, set
the clock_opt.flow.enable_irdrivenopt  application option to true, in addition to
setting the opt.common.power_integrity  application option to true.
Instead of using the recommended power integrity flow setting, you can manually enable
dynamic power shaping or voltage-drop-aware placement for the compile_fusion  or
clock_opt  commands as described in Manually Enabling Dynamic Power Shaping and
Voltage-Drop-Aware Placement
Setting Up for Dynamic Power Shaping
To set up for dynamic power shaping, perform the following steps:
1. Ensure UPF settings are specified for multiple-power nets.
2. Ensure both setup and hold scenarios are created and are active.
3. (Optional) Control the power analysis and optimization performed during dynamic
power shaping as follows:
◦
Specify the scenarios to focus on by setting the ccd.dps.focus_power_scenario 
application option.
By default, the tool focuses on all active scenarios. When the design has many
active scenarios, specifying one or two scenarios, as shown in this example, can
reduce the runtime.
fc_shell> set_app_options -name \
 -name ccd.dps.focus_power_scenario -value {{S1 S2}}
◦
Control the type of internal power analysis performed by setting the
ccd.dps.use_case_type  application option.
By default, this application option is set to autovector. With this setting, the tool
runs internal power analysis with a 20 percent probability of toggling a flip-flop and
all flip-flops are effectively clocked every cycle. However, the clock gating is not
modeled.
If you set this application option to activity, the tool chooses probability of
toggling a flip-flop and the clock-gating model based on the activity.
◦
Define the overall dynamic power optimization goal by setting the
ccd.dps.optimize_power_target_modes  application option.
▪
To reduce the global peak current, where the optimization goal is to reduce the
total peak current, set this application option to global_peak.
▪
To reduce the local peak current in windows stepped across the design, where
the optimization goal is to reduce voltage drop violations, set this application
option to stepped_psgs, which is the default.
Fusion Compiler™ User Guide
W-2024.09-SP3
200

<!-- page 201 -->

Chapter 2: Preparing the Design
Setting Up for Power-Related Features
Feedback
◦
Specify the tradeoff between power and setup timing during dynamic power shaping
by setting the ccd.dps.optimize_setup_tradeoff_level  application option to
low, medium  (default), or high.
◦
Specify the tradeoff between power and hold timing during dynamic power shaping
by setting the ccd.dps.optimize_hold_tradeoff_level  application option to
low, medium  (default), or high.
You can further control the power analysis and optimization performed during
dynamic power shaping by using application options such as ccd.dps.use_cases,
ccd.dps.auto_targets, and ccd.dps.auto_target_constraint_parameters,
which are more complex to use. For more information on these application options, see
the corresponding man pages.
Setting Up for Voltage-Drop-Aware Placement
To set up for voltage-drop-aware placement, perform the following steps:
1. Specify the voltage-drop-analysis type by using the rail.analysis_type  application
option.
The valid values are static, dynamic  (default), dynamic_vcd, and
dynamic_vectorless.
2. Specify settings required to perform RedHawk voltage drop analysis, as described in
Performing Voltage Drop Analysis.
Manually Enabling Dynamic Power Shaping and
Voltage-Drop-Aware Placement
To manually enable
•
Dynamic power shaping for the compile_fusion  command, use the following settings:
fc_shell> set_app_option  -name opt.common.power_integrity \
  -value false
fc_shell> set_app_option  -name compile.flow.enable_dps \
  -value true
•
Voltage-drop-aware placement for the compile_fusion  command, use the following
settings:
fc_shell> set_app_option  -name opt.common.power_integrity \
  -value false
fc_shell> set_app_option  -name compile.flow.enable_irap \
  -value true
Fusion Compiler™ User Guide
W-2024.09-SP3
201

<!-- page 202 -->

Chapter 2: Preparing the Design
Specifying the Routing Resources
Feedback
•
Voltage-drop-aware placement for the clock_opt  command, use the following settings:
fc_shell> set_app_option  -name opt.common.power_integrity \
  -value false
fc_shell> set_app_option  -name clock_opt.flow.enable_irap \
  -value true
Specifying the Routing Resources
You can specify the minimum and maximum routing layers both for the block (global layer
constraints), for specific nets (net-specific layer constraints), and for unsynthesized clock
nets (clock-tree layer constraints). If you specify both global layer constraints and net-
specific layer constraints, the net-specific constraints override the global constraints.
In addition to constraining the routing layers, you can also specify a preferred routing
direction for each layer. The routing layer constraints are used by RC estimation,
congestion analysis, and routing. Because these constraints affect RC estimation and
congestion analysis as well as routing, you should set these constraints before performing
placement on the block.
The following topics describe how to specify routing layer constraints, preferred routing
direction, and via ladders :
•
Specifying the Global Layer Constraints
•
Specifying Net-Specific Layer Constraints
•
Specifying Clock-Tree Layer Constraints
•
Enabling Level-Based Clock Nondefault Routing Rule
•
Setting the Preferred Routing Direction for Layers
Specifying the Global Layer Constraints
To specify the global layer constraints, use the set_ignored_layers  command. By
default, the global layer constraints are used for RC estimation, congestion analysis, and
as soft constraints for routing. Use the following options to set the constraints and change
the default behavior.
•
To specify the minimum and maximum routing layers, use the -min_routing_layer 
and -max_routing_layer  options. Specify the routing layers by using the layer names
from the technology file.
For example, to use layers M2 through M7 for routing, RC estimation, and congestion
analysis, use the following command:
fc_shell> set_ignored_layers \
   -min_routing_layer M2 -max_routing_layer M7
Fusion Compiler™ User Guide
W-2024.09-SP3
202

<!-- page 203 -->

Chapter 2: Preparing the Design
Specifying the Routing Resources
Feedback
•
To allow the use of layers beyond the minimum or maximum routing layer
only for pin connections, set the route.common.global_min_layer_mode 
and route.common.global_max_layer_mode  application options to
allow_pin_connection.
•
To change the constraints to hard constraints, set
the route.common.global_min_layer_mode  and
route.common.global_max_layer_mode  application options to hard.
•
To specify additional layers to be ignored for RC estimation and congestion analysis,
use the -rc_congestion_ignored_layers  option.
The specified layers must be between the minimum and maximum routing layers. For
example, to use layers M2 through M7 for routing and layers M3 through M7 for RC
estimation and congestion analysis, use the following command:
fc_shell> set_ignored_layers \
   -min_routing_layer M2 -max_routing_layer M7 \
   -rc_congestion_ignored_layers {M2}
•
To change an existing layer constraint setting, simply reset that option.
When you reset an option, it overrides the existing value of only that option; the other
option settings remain unchanged.
For example, assume that you used the previous command to set the minimum routing
layer to M2 and the maximum routing layer to M7. To change the maximum routing
layer from M7 to M8, but keep the other settings, use the following command:
fc_shell> set_ignored_layers -max_routing_layer M8
Reporting Global Layer Constraints
To report the ignored layers, use the report_ignored_layers  command. For example,
fc_shell> report_ignored_layers
****************************************
Report : Ignored Layers
Design : my_design
Version: J-2014.12
Date   : Wed Oct 22 15:58:23 2014
****************************************
Layer Attribute                 Value
-----------------------------------------------------------------------
Min Routing Layer               M2
Max Routing Layer               M7
RC Estimation Ignored Layers    PO M1 M2 M8 M9 MRDL
1
Fusion Compiler™ User Guide
W-2024.09-SP3
203

<!-- page 204 -->

Chapter 2: Preparing the Design
Specifying the Routing Resources
Feedback
Removing Global Layer Constraints
To remove the global layer constraints, use the remove_ignored_layers  command. You
must specify one or more of the following options:
•
-min_routing_layer
This option removes the minimum routing layer setting. When you remove the
minimum routing layer setting, it also removes the ignored layers for RC estimation and
congestion analysis that are below the minimum routing layer.
•
-max_routing_layer
This option removes the maximum routing layer setting. When you remove the
maximum routing layer setting, it also removes the ignored layers for RC estimation
and congestion analysis that are above the maximum routing layer.
•
-all
This option removes the ignored layers for RC estimation and congestion analysis that
are between the minimum and maximum routing layers.
•
-rc_congestion_ignored_layers layer_list
This option removes the specified ignored layers for RC estimation and congestion
analysis. The specified layers must be between the minimum and maximum routing
layers.
Specifying Net-Specific Layer Constraints
To specify net-specific layer constraints, use the set_routing_rule  command. To
specify the minimum and maximum routing layers, use the -min_routing_layer  and
-max_routing_layer  options. Specify the routing layers by using the layer names from
the technology file.
For example, to use layers M2 through M7 when routing the n1 net, use the following
command:
fc_shell> set_routing_rule [get_nets n1] \
   -min_routing_layer M2 -max_routing_layer M7
Fusion Compiler™ User Guide
W-2024.09-SP3
204

<!-- page 205 -->

Chapter 2: Preparing the Design
Specifying the Routing Resources
Feedback
By default, net-specific minimum layer constraints are soft constraints, while net-specific
maximum layer constraints are hard constraints. You can change the default behavior as
follows:
•
To change the default constraint strength for all net-specific layer constraints, set the
route.common.net_min_layer_mode  and route.common.net_max_layer_mode 
application options.
Set these application options to soft  to specify a soft constraint,
allow_pin_connection  to allow the use of lower layers only for pin connections, or
hard  to specify a hard constraint.
•
To change the constraint strength for a single net-specific layer constraint, use the
-min_layer_mode  and -max_layer_mode  options when you define the constraint with
the set_routing_rule  command.
Set these options to soft  to specify a soft constraint, allow_pin_connection  to allow
the use of lower layers only for pin connections, or hard  to specify a hard constraint.
•
To set the cost of violating soft constraints for all net-specific layer
constraints, set the route.common.net_min_layer_mode_soft_cost  and
route.common.net_max_layer_mode_soft_cost  application options.
Set these application options to low, medium  (the default), or high. The cost setting
controls the effort expended by the router to avoid violations. The high  setting can
reduce violations at a cost of increased runtime. The low  setting can reduce runtime at
a cost of increased violations.
•
To set the cost of violating soft constraints for a single net-specific layer constraint, use
the -min_layer_mode_soft_cost  and -max_layer_mode_soft_cost  options when
you define the constraint with the set_routing_rule  command.
Set these options to low, medium  (the default), or high. The cost setting controls
the effort expended by the router to avoid violations. The high  setting can reduce
violations at a cost of increased runtime. The low  setting can reduce runtime at a cost
of increased violations.
Removing Net-Specific Routing Layer Constraints
To remove net-specific routing layer constraints, use the set_routing_rule -clear 
command. Note that when you use this command, it also removes any nondefault routing
rules assigned to the specified nets.
Specifying Clock-Tree Layer Constraints
To specify clock-tree layer constraints, use the set_clock_routing_rules  command.
To specify the minimum and maximum routing layers, use the -min_routing_layer  and
Fusion Compiler™ User Guide
W-2024.09-SP3
205

<!-- page 206 -->

Chapter 2: Preparing the Design
Specifying the Routing Resources
Feedback
-max_routing_layer  options. Specify the routing layers by using the layer names from
the technology file.
By default, the set_clock_routing_rules  command assigns the specified layer
constraints to all clock trees. Table 18 shows the options used to restrict the layer
constraints.
Table 18
Restricting Clock-Tree Layer Constraints
To assign a layer constraint to
Use this option
Specific clock trees
-clocks clocks
Nets connected to the clock root1
-net_type root
Nets connected to one or more clock sinks1
-net_type sink
Internal nets in the clock tree (all nets except the root
and sink nets)1
-net_type internal
Specific clock nets
-nets nets
Figure 28  shows the root, internal, and sink nets of a clock tree after clock tree synthesis.
By default, the root-net layer constraints are applied to all the single-fanout clock nets
starting from the clock root up to the point where the clock tree branches out to a fanout
of more than one. Internal-net layer constraints are applied to the nets from this point until
the sink nets.
Figure 28
Root, Internal, and Sink Clock Net Types
1.
You can use this option with the -clocks  option to further restrict the assignment. This option is not valid with the
-nets  option.
Fusion Compiler™ User Guide
W-2024.09-SP3
206

<!-- page 207 -->

Chapter 2: Preparing the Design
Specifying the Routing Resources
Feedback
For example, to use layers M4 through M7 when routing the root nets of the CLK1 clock,
use the following command:
fc_shell> set_clock_routing_rules -clocks CLK1 -net_type root \
    -min_routing_layer M4 -max_routing_layer M7
To specify a transitive fanout limit to use when identifying root nets, use the
set_clock_tree_options -root_ndr_fanout_limit  command. For example, to
specify that any clock net with a transitive fanout of more than 300 sinks be considered as
a root net, use the following command:
fc_shell> set_clock_tree_options -root_ndr_fanout_limit 300
Figure 29  shows the root, internal, and sink nets of the same clock tree when a transitive
fanout limit of 300 is specified for identifying the clock root nets.
Figure 29
Using a Fanout Limit for Selecting Root Nets
When calculating the transitive fanout of clock nets for the purpose of identifying root nets,
the tool includes only the valid clock sinks; It does not include the ignore pins. If a net
identified as a root net is less than 10 microns, the tool uses internal-net layer constraints
for that net.
Note:
Specifying a smaller value with the set_clock_tree_options 
-root_ndr_fanout_limit  command increases the number of clock nets
that are assigned the root-net layer constraints, which can increase routing
congestion.
To remove the transitive fanout limit specified with the set_clock_tree_options 
-root_ndr_fanout_limit  command, use the remove_clock_tree_options 
-root_ndr_fanout_limit  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
207

<!-- page 208 -->

Chapter 2: Preparing the Design
Specifying the Routing Resources
Feedback
Enabling Level-Based Clock Nondefault Routing Rule
During clock tree synthesis, you can assign continuous nondefault routing rule to nets
based on different levels of the clock tree. The tool implements the changes only during
the initial clock tree synthesis and assigns nondefault routing rule in the following ways:
•
Nets connected to pure sink carry sink nondefault routing rule
•
Nets connected to both sink and intermediate cells (repeaters or clock gates) must
receive internal nondefault routing rule
•
Nets at root level until the branching point downstream must get root nondefault routing
rule
Figure 30
Level-Based Clock Nondefault Routing Rule
Fusion Compiler™ User Guide
W-2024.09-SP3
208

<!-- page 209 -->

Chapter 2: Preparing the Design
Specifying the Routing Resources
Feedback
As shown in the figure, after clock tree synthesis:
•
Without the level-based clock nondefault routing rule: The n1 and n3 nets must get sink
nondefault routing rule after compiling the clock tree because they are connected to at
least one sink. These nets leave the discontinuous nondefault routing rules applied at
different levels.
•
With the level-based clock nondefault routing rule: All the nondefault routing rules in a
clock tree path must be in a topologically sorted order from clock root to sinks, that is,
Root nondefault routing rule > Internal nondefault routing rule > Sink nondefault routing
rule. Therefore, n1 and n2 nets are assigned with internal nondefault routing rule while
net n3 is assigned to a sink nondefault routing rule.
To enable the level-based clock nondefault routing rule application, use the following
application option:
fc_shell> set_app_options -list {cts.compile.topological_ndr true}
Setting the Preferred Routing Direction for Layers
The Fusion Compiler  tool requires that the preferred routing direction is specified for the
routing layers defined in the technology file. Typically this information is defined in the cell
library. To set or change the preferred routing direction for a layer, use the following syntax
to set its routing_direction  attribute:
set_attribute -objects layers
   -name routing_direction
   -value vertical | horizontal
Specify the routing layers by using the layer names from the technology file.
The layer direction set with this attribute applies only to the current block.
For example, to set the preferred routing direction to vertical for the M5 and M7 layers, use
the following command:
fc_shell> set_attribute -objects [get_layers {M5 M7}] \
   -name routing_direction -value vertical
Note:
Settings made with the create_routing_guide 
-switch_preferred_direction  command, which changes the preferred
direction within the area that is covered by the routing guide, override the
routing_direction  attribute settings.
To report the user-defined preferred routing direction for one or more routing layers, use
the get_attribute  command. To remove the user-defined preferred routing direction for
one or more routing layers, use the remove_attributes  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
209

<!-- page 210 -->

Chapter 2: Preparing the Design
Handling Design Data Using the Early Data Check Manager
Feedback
See Also
•
Preparing Routing Layers
Handling Design Data Using the Early Data Check Manager
During the early iterations of a design cycles, the design data might be incomplete or
incorrect. This can prevent you from implementing the design for exploration purposes and
so on. The Fusion Compiler  Early Data Check Manager allows you to specify how the tool
should handle the data checks it performs during the following implementation tasks:
•
Design planning
•
Multivoltage design implementation
•
Optimization
•
Placement
•
Legalization
•
Hierarchical implementation of designs with physical hierarchy
The following table shows the Early Data Check Manager commands available for
controlling how the tool handles the data checks and for generating related information.
Table 19
Early Data Check Manager Commands
To do this
Use this command
Specify the policy for handling one or more data checks
set_early_data_check_policy
Obtain a report about data check violations
report_early_data_checks
Get a Tcl collection of violations that can be used in other
commands
get_early_data_check_records
Save the settings in a file for future use
write_early_data_check_config
Clear the data check settings in preparation for another
iteration
remove_early_data_check_records
You should specify the policies for handling the data checks before you begin
implementation.
The following example specifies that the tool should be strict when checking for the
SCANDEF information. Therefore, the tool does not proceed with the create_placement 
command because the SCANDEF information is missing.
Fusion Compiler™ User Guide
W-2024.09-SP3
210

<!-- page 211 -->

Chapter 2: Preparing the Design
Applying Mega-Switch Command Settings
Feedback
fc_shell> set_early_data_check_policy -policy strict \
   -check place.coarse.missing_scan_def
fc_shell> create_placement
Information: Policy for early data check 'place.coarse.missing_scan_def' 
 is 'error'. (EDC-001)
Error: No valid scan def found. (PLACE-042)
Information: Ending 'create_placement' (FLW-8001)
fc_shell> report_early_data_checks -check place.coarse.missing_scan_def
Check                           Policy  Strategy  Fail Count
-------------------------------------------------------------
place.coarse.missing_scan_def   error             1
-------------------------------------------------------------
The following example specifies that the tool should be lenient with regards to all
data checks related to coarse placement. Therefore, the tool proceeds with the
create_placement  command without the SCANDEF information.
fc_shell> set_early_data_check_policy -policy lenient \
   -check place.coarse.*
fc_shell> create_placement
Information: Policy for early data check 'place.coarse.missing_scan_def' 
 is 'tolerate'. (EDC-001)
Continuing without valid scan def.
Start transferring placement data.
Creating placement from scratch.
...
...
For more information about the Early Data Check Manager, see the Fusion Compiler  Data
Model User Guide.
Applying Mega-Switch Command Settings
You can use mega-switch commands to apply setting for different stages of the tool flow
that are applicable for specific situations with the use of a single command.
•
Applying Required Settings for Advanced Technology Nodes
•
Applying Required Settings for High Performance Cores
•
Applying Required Settings for Improving Specific QoR Metrics
Applying Required Settings for Advanced Technology Nodes
To apply placement, legalization, routing, and extraction setting specific to 12 or 7
nanometer technology nodes, use the set_technology  command with the -node 12  or
-node 7  option.
Fusion Compiler™ User Guide
W-2024.09-SP3
211

<!-- page 212 -->

Chapter 2: Preparing the Design
Applying Mega-Switch Command Settings
Feedback
When using this command, perform the following steps before placement, optimization,
and routing:
1. Load and link the design.
2. Apply the settings required for the technology nodes by using the set_technology 
-node  command, as shown in the following example:
fc_shell> set_technology -node 7
3. (Optional) Report the technology-node settings by using the set_technology 
-report_only  command.
4. Apply your design-specific application option or command settings to override the
generic setting of the set_technology  command.
When you save the design library with the save_lib  command, the technology-node
setting is saved.
Note:
After you specify a technology node with the set_technology  command, you
cannot change it.
For more information about which ASIC technologies are supported by this command,
contact Synopsys Support.
Applying Required Settings for High Performance Cores
You can apply tool settings required for achieving the best QoR for high performance
cores by using the set_hpc_options  command. The applied settings affect placement,
legalization, optimization, clock tree synthesis, routing, extraction, and timing analysis.
To
•
List the supported high performance core types and implementation stages, use the
-list  option
•
Specify the type of high performance core, use the -core  option
•
Specify the stage of the implementation flow, use the -stage  option
If your design uses a 12 or 7 nanometer technology node, apply the node-specific tool
settings by using the set_technology  command before you run the set_hpc_options 
command, as shown in the following example script:
set_technology -node 7
set_hpc_options -core A72 -stage clock_opt_cts
...
clock_opt -from build_clock -to route_clock
...
Fusion Compiler™ User Guide
W-2024.09-SP3
212

<!-- page 213 -->

Chapter 2: Preparing the Design
Applying Mega-Switch Command Settings
Feedback
set_hpc_options -core A72 -stage clock_opt_opto
...
clock_opt -from final_opto
...
set_hpc_options -core A72 -stage route_auto
...
route_auto
...
set_hpc_options -core A72 -stage route_opt
...
route_opt
...
Applying Required Settings for Improving Specific QoR Metrics
To apply tool settings required for improving specific QoR metrics, use the
set_qor_strategy -stage synthesis  command.
To specify the QoR metrics to improve, use the -metric  option. To optimize the block for
the best
•
Timing, use the timing  setting
•
Leakage power and timing, use the leakage_power  setting
•
Total power and timing, use the total_power  setting.
To further improve total power, at the expense of runtime, you can use the -mode 
extreme_power  option, with the -metric total_power  option.
To specify a target mode for the design flow, use the -mode  option. The supported values
for this option are:
•
balanced, which is the default mode that optimizes the design for the target metrics
specified with the -metric  option.
•
early_design, which is suitable for the early stages of the design flow, when the
emphasis is on short turnaround time for prototyping purposes.
With this mode, you can reduce runtime at the expense of QoR.
•
extreme_power, which is recommended for further improvement of total power at the
expense of runtime.
This mode should only be specified along with the -metric leakage_power  or
-metric total_power  option. If you specify this mode with the -metric timing 
option, the tool ignores the specified mode setting and uses the balanced  mode.
Fusion Compiler™ User Guide
W-2024.09-SP3
213

<!-- page 214 -->

Chapter 2: Preparing the Design
Applying Mega-Switch Command Settings
Feedback
When you use this command, the tool applies application option settings that affect
synthesis, optimization, placement, legalization, clock tree synthesis, routing, extraction,
and timing analysis.
To review the required setting, use one of the following methods:
•
Generate a Tcl script that contains the settings by using the -output  option
•
Report the settings by using the -report_only  option
•
Report only the settings that are not set to their required values by using the
-diff_only  option
Fusion Compiler™ User Guide
W-2024.09-SP3
214
