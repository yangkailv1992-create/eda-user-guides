# 9 IC Validator In-Design


<!-- page 688 -->

Feedback
9
IC Validator In-Design
The IC Validator In-Design feature provides the ability to use the IC Validator tool to
perform physical implementation and verification tasks within the Fusion Compiler  tool.
You can use IC Validator In-Design to perform the following tasks:
•
Signoff design rule checking (the signoff_check_drc  command)
•
Fixing the violations detected during signoff design rule checking (the
signoff_fix_drc  command)
•
Augmenting the power grid based on voltage drop information (the
signoff_create_pg_augmentation  command)
•
Inserting metal fill (the signoff_create_metal_fill  command)
•
Fixing isolated vias (the signoff_fix_isolated_via  command)
Note:
An IC Validator license is required to run the IC Validator In-Design functions.
To learn about using these IC Validator In-Design functions, see the following topics:
•
Preparing to Run IC Validator In-Design Commands
•
Performing Signoff Design Rule Checking
•
Automatically Fixing Signoff DRC Violations
•
Improving Instance Voltage Drop by Augmenting the Power Grid
•
Inserting Metal Fill With IC Validator In-Design
•
Automatically Fixing Isolated Vias
Fusion Compiler™ User Guide
W-2024.09-SP3
688

<!-- page 689 -->

Chapter 9: IC Validator In-Design
Preparing to Run IC Validator In-Design Commands
Feedback
Preparing to Run IC Validator In-Design Commands
The following topics describe the tasks you must perform before you run the IC Validator
In-Design commands:
•
Setting Up the IC Validator Environment
•
Enabling IC Validator Multicore Processing
•
Defining the Layer Mapping for IC Validator In-Design Commands
Setting Up the IC Validator Environment
To run an IC Validator In-Design command, you must specify the location of the
IC Validator executable by setting the ICV_HOME_DIR  environment variable. You can set
this variable in your .cshrc file. To specify the location of the IC Validator executable, use
commands similar to those shown in the following example:
setenv ICV_HOME_DIR /root_dir/icv
set path = ($path $ICV_HOME_DIR/bin/LINUX.64)
You must ensure that the version of the IC Validator executable that you specify is
compatible with the Fusion Compiler  version that you are using. To report the version
compatibility, use the report_versions  command.
For more information about the IC Validator tool, see the IC Validator documentation,
which is available on SolvNet.
Enabling IC Validator Multicore Processing
By default, the IC Validator In-Design commands use a single process to perform design
rule checking. To reduce the turnaround time for design rule checking, use multicore
processing, which includes multithreading, distributing processing, and parallel command
execution. After you specify how many cores to use on different hosts, the IC Validator
tool determines exactly how to take advantage of multithreading and parallel command
execution to achieve the fastest runtimes.
To enable multicore processing, you must define the configuration by using the
set_host_options  command. By default, the configuration applies to all Fusion Compiler
commands that support multicore processing. To define a configuration that applies only to
the IC Validator In-Design commands, use the -target ICV  option.
Fusion Compiler™ User Guide
W-2024.09-SP3
689

<!-- page 690 -->

Chapter 9: IC Validator In-Design
Preparing to Run IC Validator In-Design Commands
Feedback
You can enable multicore processing on specific hosts, by using a job scheduler such
as the Load Sharing Facility (LSF), or by using a combination of these methods. The
following topics describe these methods:
•
Running IC Validator on Specific Hosts
•
Running IC Validator Using a Job Scheduler
•
Running IC Validator Using Hybrid Multicore Processing
For general information about the set_host_options  command, see Enabling Multicore
Processing.
Running IC Validator on Specific Hosts
To enable IC Validator multicore processing on one or more specific hosts, use the
set_host_options  command to specify the following information:
•
The host names
If you do not specify a host name or submit protocol, the IC Validator tool runs on the
host on which the Fusion Compiler  tool is currently running.
•
The number of cores
Use the -num_processes  or -max_cores  options to specify the number of cores. If you
use both options, the IC Validator tool uses the product of the settings as the number of
cores.
The specified number of cores applies to each specified host.
For example, to enable the IC Validator tool to use 4 cores on the current host, use the
following command:
fc_shell> set_host_options -target ICV -num_processes 4
To enable the IC Validator tool to use 16 cores (8 cores each on machineA and
machineB), use the following command:
fc_shell> set_host_options -target ICV \
   -num_processes 2 -max_cores 4 {machineA machineB}
Fusion Compiler™ User Guide
W-2024.09-SP3
690

<!-- page 691 -->

Chapter 9: IC Validator In-Design
Preparing to Run IC Validator In-Design Commands
Feedback
Running IC Validator Using a Job Scheduler
To enable IC Validator multicore processing using a job scheduler, use the
set_host_options  command to specify the following information:
•
The submit protocol
◦
To use LSF, use the -submit_protocol lsf  option.
The LSF bsub  command must be in your Linux path.
◦
To use the Univa Grid Engine (UGE) job scheduler, which was previously
known as SGE (Sun Grid Engine) or GRD (Global Resource Directory), use the
-submit_protocol grid  option.
The Grid qsub  command must be in your Linux path.
If you do not specify a host name or submit protocol, the IC Validator tool runs on the
host on which the Fusion Compiler  tool is currently running.
•
The number of hosts to use
Use the -num_processes  option to specify the number of hosts.
•
The number of cores to use on each host
Use the -max_cores  option to specify the number of cores per host.
•
(Optional) Extra arguments needed for the submit command
Use the -submit_command  option to specify the submit command with the extra
arguments.
For example, to enable 4 hosts to be acquired by LSF, each of which can use 8 cores (for
a total of 32 cores), use the following command:
fc_shell> set_host_options -submit_protocol lsf -target ICV \
   -num_processes 4 -max_cores 8
To set the memory requirement of the jobs in the previous example to 1000M, use the
following command:
fc_shell> set_host_options -submit_protocol lsf -target ICV \
   -num_processes 4 -max_cores 8 \
   -submit_command {bsub -R rusage[mem=1000]}
To enable 4 hosts to be acquired by the Grid Engine, each of which can use 8 cores (for a
total of 32 cores), use the following command:
fc_shell> set_host_options -submit_protocol grid -target ICV \
   -num_processes 4 -max_cores 8
Fusion Compiler™ User Guide
W-2024.09-SP3
691

<!-- page 692 -->

Chapter 9: IC Validator In-Design
Preparing to Run IC Validator In-Design Commands
Feedback
To set the process name of the jobs in the previous example to bnormal, use the following
command:
fc_shell> set_host_options -submit_protocol grid -target ICV \
   -num_processes 4 -max_cores 8 -submit_command "qsub -P bnormal"
Running IC Validator Using Hybrid Multicore Processing
If you are using LSF, you can specify both specific hosts and an LSF configuration for
adding additional hosts as they become available. To use this method,
•
Specify the configuration for the specific hosts as described in Running IC Validator on
Specific Hosts.
•
Specify the LSF configuration as described in Running IC Validator Using a Job
Scheduler, but use the -add_hosts  option in addition to the other command options.
This configuration represents both optional resources and maximum resources – the
resources can be given to the IC Validator tool at the beginning, middle, or end of the
run, or not given at all.
For example, to use four cores on the current host and potentially acquire up to four more
hosts from LSF, use the following commands:
fc_shell> set_host_options -target ICV -max_cores 4
fc_shell> set_host_options -target ICV -add_hosts \
   -submit_protocol lsf -num_processes 4
Defining the Layer Mapping for IC Validator In-Design Commands
A layer mapping file maps the technology layers to the layers used in the
runset file. You specify the location of the layer mapping file by setting the
signoff.physical.layer_map_file  application option.
Each line in the layer mapping file specifies a layer in the technology file and the
corresponding layer in the runset file using the following syntax:
tf_layer[:tf_purpose][:use_type][:mask_type]
      runset_layer[:runset_data_type]
Each line can contain the following items:
•
tf_layer  – Layer number in the technology file, a required item
•
tf_purpose  – Purpose number in the technology file
•
use_type  – Fusion Compiler  usage of the geometries in the design
Fusion Compiler™ User Guide
W-2024.09-SP3
692

<!-- page 693 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Valid values are power, ground, signal, clock, boundary,
hard_placement_blockage, soft_placement_blockage, routing_blockage,
area_fill, and track.
•
mask_type  – Multiple-patterning mask constraint of the geometries
Valid values for metal layers are mask_one, mask_two, mask_three, and mask_same.
Via layers support the additional values MASK_FOUR  through MASK_FIFTEEN.
•
runset_layer  – Layer number in the runset file, a required item
•
runset_data_type  – Layer data type number in the runset file
Any text in a line that comes after a semicolon character (;) is considered a comment and
has no effect on layer mapping.
Performing Signoff Design Rule Checking
IC Validator In-Design signoff design rule checking (DRC) runs the IC Validator tool within
the Fusion Compiler  tool to check the routing design rules defined in the foundry signoff
runset.
You can perform signoff design rule checking by
•
Running the signoff_check_drc  command
•
Using the Live DRC feature in the Fusion Compiler  GUI
After place and route, use the signoff_check_drc  command to perform signoff design
rule checking on the entire block. After engineering change orders (ECO), use either
method to perform incremental signoff design rule checking on the modified portions of the
block.
See Also
•
Automatically Fixing Signoff DRC Violations
Running the signoff_check_drc Command
To perform signoff design rule checking by running the signoff_check_drc  command,
1. Set up the IC Validator environment as described in Setting Up the IC Validator
Environment.
2. (Optional) Enable distributed processing by using the set_host_options  command,
as described in Enabling IC Validator Multicore Processing.
Fusion Compiler™ User Guide
W-2024.09-SP3
693

<!-- page 694 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
3. Set the application options for signoff design rule checking.
At a minimum, you must specify the foundry runset to use for design rule checking by
setting the signoff.check_drc.runset  application option.
For information about the options for command-based signoff design rule checking, see
Setting Options for Signoff Design Rule Checking.
4. Save the block to disk.
When you run signoff design rule checking, the IC Validator tool uses the on-
disk information for the block, not the information in memory. To ensure accurate
information, use the save_block  command to save the current state of the block
before running signoff design rule checking.
5. Run signoff design rule checking by using the signoff_check_drc  command.
By default, the signoff_check_drc  command performs the following tasks:
1. Loads the block into the IC Validator tool, as described in Reading Blocks for Signoff
Design Rule Checking
2. Performs signoff design rule checking, as described in Signoff Design Rule Checking
3. Generates an error data file and IC Validator results files, as described in Signoff DRC
Results Files
You can use the results files to view the violations in the error browser, as described
in Using the Error Browser, or to perform automatic design rule fixing, as described in
Automatically Fixing Signoff DRC Violations.
You can use the following methods to analyze the DRC violations reported by the
signoff_check_drc  command:
•
View the violations in the error browser, as described in Using the Error Browser.
•
View the density of violations in a heat map, as described in Viewing the Violations in
an ICV Heat Map.
See Also
•
Checking Signoff Design Rules Interactively in the GUI
Fusion Compiler™ User Guide
W-2024.09-SP3
694

<!-- page 695 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Setting Options for Signoff Design Rule Checking
Before you run the signoff_check_drc  command, configure the run by setting
the application options shown in Table 47. To set the application options, use the
set_app_options  command. To see the current settings, use the report_app_options 
command.
Table 47
Application Options for Signoff Design Rule Checking
Application option
Default
Description
signoff.check_drc.runset
(required)
N/A
Specifies the foundry runset to use for
design rule checking.
signoff.check_drc.
auto_eco_threshold_value
20
Specifies the maximum percentage of
change to the block to perform incremental
design rule checking using the -auto_eco 
true  option.
signoff.check_drc.
excluded_cell_types
{}
Specifies the cell types to exclude from
checking. You can specify one or more of
the following values: lib_cell  (standard
cells), macro  (macro cells), pad  (I/O pad
cells), and filler  (filler cells).
signoff.check_drc.
fill_view_data
read_if_uptodate
Controls whether the IC Validator tool reads
the fill data. By default, it reads the fill data
only if its timestamp is newer than the
timestamp of the design view. To read the
fill data regardless of its timestamp, set this
application option to (read). To never read
the fill data, set this application option to
discard.
signoff.check_drc.
ignore_blockages_in_cells
true
Controls whether the IC Validator tool reads
only the pin information from the frame view
(true) or both the blockages and the pin
information (false).
signoff.check_drc.
ignore_child_cell_errors
false
Controls whether the IC Validator tool
reports both top-level and child-level errors
to the error data file (false) or only top-level
errors (true).
signoff.check_drc.
max_errors_per_rule
1000
Specifies the maximum number of errors to
report per rule.
signoff.check_drc.
read_design_views
{}
Specifies the reference cells for which the
IC Validator tool reads the design view
instead of the frame view. Using the design
view can expose problems that are masked
by the frame view abstraction.
Fusion Compiler™ User Guide
W-2024.09-SP3
695

<!-- page 696 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Table 47
Application Options for Signoff Design Rule Checking  (Continued)
Application option
Default
Description
signoff.check_drc.
read_layout_views
{}
Specifies the reference cells for which
the IC Validator tool reads the layout view
instead of the frame view. Using the layout
view can expose problems that are masked
by the frame view abstraction.
signoff.check_drc.
run_dir
signoff_check_drc_run
Specifies the run directory, which
contains the files generated by the
signoff_check_drc  command.
You can specify either a relative path, in
which case the directory is created under
the current working directory, or an absolute
path.
signoff.check_drc.
user_defined_options
(none)
Specifies additional options for the
IC Validator command line.
The string that you specify in this option is
added to the command line used to invoke
the IC Validator tool. The Fusion Compiler
tool does not perform any checking on the
specified string.
signoff.physical.
layer_map_file
(none)
Specifies the name of the layer mapping file.
If the technology file and the foundry runset
file used by the IC Validator tool do not
use the same layer numbers, you must
supply a layer mapping file to map the
technology layers to the layers used in the
runset file. For details about the format of
the layer mapping file, see Defining the
Layer Mapping for IC Validator In-Design
Commands.
signoff.physical.
merge_exclude_libraries
(none)
Specifies the cell libraries whose cells are
excluded from replacement with the cell
data in the stream files specified in the
signoff.physical. merge_stream_files 
application option.
signoff.physical.
merge_stream_files
(none)
Specifies the stream (GDSII or OASIS) files
to merge into the current block for signoff
design rule checking.
When you use this option, the GDSII or
OASIS data replaces the cell library data for
the cells defined in the specified stream files.
Fusion Compiler™ User Guide
W-2024.09-SP3
696

<!-- page 697 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Reading Blocks for Signoff Design Rule Checking
By default, the IC Validator tool reads the design view for the top-level block and library
cell instances, and the pin information from the frame view for the macro cell and I/O pad
cell instances.
•
To read both the pin information and the routing blockages
from the frame view for macro cells and I/O pad cells, set the
signoff.check_drc.ignore_blockages_in_cells  application option to false.
•
To read the GDSII or OASIS data for specific reference cells, specify the stream files by
setting the signoff.physical.merge_stream_files  application option.
When you use this option, the GDSII or OASIS data replaces the cell library view
for the cells defined in the specified stream files, except for cells in the cell libraries
specified in the signoff.physical.merge_exclude_libraries  application option.
•
To read the layout view for specific reference cells, specify the cells by setting the
signoff.check_drc.read_layout_views  application option.
The layout view is identical to the GDSII or OASIS data that was used to create it, but
reduces the runtime for signoff design rule checking.
Note:
By default, layout views are not included in the cell libraries. To save the
layout views, you must set the lib.workspace.save_layout_views 
application option to true  during library preparation, as described in the
Library Manager User Guide.
•
To read the design view for specific reference cells, specify the cells by setting the
signoff.check_drc.read_design_views  application option.
Note:
By default, design views are not included in the cell libraries. To save the
design views, you must set the lib.workspace.save_design_views 
application option to true  during library preparation, as described in the
Library Manager User Guide.
The order of precedence for child cell data is
1. GDSII or OASIS data specified with the signoff.physical.merge_stream_files 
application option
2. Layout views specified with the signoff.check_drc.read_layout_views  application
option
If the IC Validator tool cannot find a layout view and the cell is specified in the
signoff.check_drc.read_design_views  application option, it reads the design view.
Fusion Compiler™ User Guide
W-2024.09-SP3
697

<!-- page 698 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Otherwise, it reads the frame view. If it cannot find the frame view, the cell is ignored
during design rule checking.
3. Design views specified with the signoff.check_drc.read_design_views  application
option
If the IC Validator tool cannot find a design view, it reads the frame view instead. If it
cannot find the frame view, the cell is ignored during design rule checking.
4. Frame views
For example, to read the design view for all blocks, use the following commands:
fc_shell> set_app_options \
   -name signoff.check_drc.read_design_views -value {*}
fc_shell> signoff_check_drc
To read the design view for the top-level block and all instances of reference cells whose
name start with mc, and the frame view for all other child blocks, use the following
commands:
fc_shell> set_app_options \
   -name signoff.check_drc.read_design_views -value {mc*}
fc_shell> signoff_check_drc
Signoff Design Rule Checking
By default, signoff design rule checking has the following default behavior:
•
Performs checking on all cell types (standard cells, filler cells, macro cells, and I/O pad
cells)
To exclude certain cell types from design rule checking, set the signoff.check_drc. 
excluded_cell_types  application option. Specify one or more of the following values:
lib_cell  (standard cells), filler  (filler cells), macro  (macro cells), and pad  (I/O pad
cells).
•
Performs design rule checking on the entire block
◦
To perform design rule checking only on those areas of the block that have been
modified since the last run, use the -auto_eco  option.
Note:
You can use this option only if you have previously run the
signoff_check_drc  command and the percentage of change to the
block since that run is less than the change threshold. The default
change threshold is 20 percent; to modify the change threshold, set the
signoff.check_drc.auto_eco_threshold_value  application option.
Fusion Compiler™ User Guide
W-2024.09-SP3
698

<!-- page 699 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
By default, the tool compares the current block to the version used for the previous
signoff_check_drc  run. To compare the current block to a different block, use
the -pre_eco_design  option to specify the comparison block. The tool gets the
information required for incremental change detection from the error data file named
block_sdrc.err, where block  is either the current block name or the name specified
by the -pre_eco_design  option.
By default, the DRC violations reported after performing incremental
signoff design rule checking represent only the DRC violations detected
in the changed areas of the block. To merge the initial DRC violations
with the DRC violations detected during the incremental run, set the
signoff.check_drc.merge_incremental_error_data  application option to true 
before running the signoff_check_drc -auto_eco  command. By default, the
command reads the initial DRC violations from the signoff_check_drc.err file. To
read the initial DRC violations from a different error data file, specify the file name
with the signoff.check_drc.merge_base_error_name  application option.
◦
To perform design rule checking only in specific regions, use the -coordinates 
option, the -excluded_coordinates  option, or both. You can specify one or more
regions for both options. If you specify both options, the command does not check
design rules in the overlapping regions.
To specify the coordinates, use the following format:
{{x1  y1} {x2  y2} ... {xn  yn}}
Note that there must be a space between each set of coordinates.
•
Performs design rule checking for all rules specified in the foundry runset
◦
To check only specific rules, use the -select_rules  option. Specify the rules by
specifying a matching pattern for the rule names. The rule names are specified in
the COMMENT section in the runset file.
◦
To prevent checking of specific rules, use the -unselect_rules  option. Specify
the rules by specifying a matching pattern for the rule names. The rule names are
specified in the COMMENT section in the runset file.
Note:
You can use this option with the -select_rules  option to customize
the set of rules checked by the signoff_check_drc  command.
For example, to restrict the signoff_check_drc  command to route
validation, select the metal layer rules and exclude the metal density
rules.
Fusion Compiler™ User Guide
W-2024.09-SP3
699

<!-- page 700 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
•
Performs design rule checking for all routing layers
◦
To perform design rule checking only on specific routing layers, use the
-select_layers  option. Specify the routing layers by using the layer names from
the technology file.
◦
To perform design rule checking on all runset layers, including nonrouting layers,
use the -check_all_runset_layers true  option.
You would typically use this setting to perform a quick design rule check on the
entire block after you complete design rule checking on the routing layers. When
you use this option, the block information comes from the design view and the
validation tool checks all layers, including the nonrouting layers.
•
Reports a maximum of 1000 errors for each rule, including both top-level and child-
level violations
◦
To override the maximum error count, set the
signoff.check_drc.max_errors_per_rule  application option.
◦
To ignore child-level violations, set the
signoff.check_drc.ignore_child_cell_errors  application option to true.
The signoff_check_drc  command uses the options that you specify to generate
the command used to invoke signoff design rule checking in the IC Validator tool.
You can specify additional options for the IC Validator command line by setting the
signoff.check_drc.user_defined_options  application option. The string that you
specify in this option is added to the command line used to invoke the IC Validator tool.
The Fusion Compiler  tool does not perform any checking on the specified string.
Generating Input for the Automatic Fixing Flow
If you plan to use the signoff DRC results as input to the automatic fixing flow, set the
signoff.check_drc.ignore_child_cell_errors  application option to true  before you
run the signoff_check_drc  command. Zroute can fix only top-level violations; using this
option ensures that signoff design rule checking reports only fixable violations.
Signoff DRC Results Files
The signoff_check_drc  command writes its output files to the run directory,
which is specified by the signoff.check_drc.run_dir  application option (or the
signoff_check_drc_run directory if you do not use this option). The following files are
written to the run directory:
•
The error data file
By default, the error data generated by the signoff_check_drc  command is saved in
a file named signoff_check_drc.err, which is stored in the design library. To specify the
name for the error data file, use the -error_data  option. The error data shows child-
Fusion Compiler™ User Guide
W-2024.09-SP3
700

<!-- page 701 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
level errors on only one of the cell instances, which makes it easier to identify lower-
level errors.
You can use the error data file to report or display the DRC violations in the error
browser. For information about using the error browser, see Using the Error Browser.
•
The IC Validator results files
You can use the following IC Validator results files for debugging the signoff DRC
results:
◦
block.LAYOUT_ERRORS
This file contains details about the errors detected during the signoff_check_drc 
run.
◦
block.RESULTS
This file contains a summary of the signoff_check_drc  run results.
◦
signoff_check_drc.log
This file contains a summary of the signoff_check_drc  run environment.
◦
icv_config_out
This file contains the paths to the top-level block and the cell libraries.
◦
icv_sdrc.conclude
This file contains an error summary report.
◦
layer.map
This file contains the layer mapping file generated by the signoff_check_drc 
command.
◦
signoff_check_drc.rc
This file contains the IC Validator runset environment variables.
◦
./run_details directory
This directory contains all the data generated by the IC Validator tool for the signoff
DRC run.
For more information about these files, see the IC Validator documentation.
Viewing the Violations in an ICV Heat Map
An ICV heat map displays the density of signoff DRC violations in a block. You can use the
heat map to locate problematic areas in your design.
Fusion Compiler™ User Guide
W-2024.09-SP3
701

<!-- page 702 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Note:
This feature requires version P-2019.06 or later of the IC Validator tool and an
IC Validator NXT license.
To view the ICV heat map,
1. Enable the ICV heat map by setting the
signoff.check_drc.enable_icv_explorer_mode  application option to true.
fc_shell> set_app_options -name
 signoff.check_drc.enable_icv_explorer_mode \
   -value true
2. Perform signoff design rule checking as described in Running the signoff_check_drc
Command.
3. In the GUI, choose View > Map > ICV Heatmap.
Figure 144  shows an ICV heat map.
Fusion Compiler™ User Guide
W-2024.09-SP3
702

<!-- page 703 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Figure 144
ICV Heat Map
Fusion Compiler™ User Guide
W-2024.09-SP3
703

<!-- page 704 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Configuring an ICV Heat Map
You can select or unselect violation types from the heat map, as shown in figure
Figure 145  and Figure 146.
Figure 145
Violation Type
Fusion Compiler™ User Guide
W-2024.09-SP3
704

<!-- page 705 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Figure 146
Violation Type in ICV Heat Map
To control the opacity of the heat map squares, adjust the Alpha percentage value. Set this
percentage to 100% to create a completely filled block. The lower you set the percentage,
the more transparent the block becomes, as shown in Figure 147  and Figure 148.
Figure 147
Completely Filled Block
Fusion Compiler™ User Guide
W-2024.09-SP3
705

<!-- page 706 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Figure 148
You can adjust the range of colored squares by modifying the Bins value, as shown in
Figure 149  and Figure 150.
Figure 149
Bins Value Set to 5
Fusion Compiler™ User Guide
W-2024.09-SP3
706

<!-- page 707 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Figure 150
Bins Value Set to 8
You can select or unselect layers from the heat map, as shown in Figure 151  and
Figure 152.
Figure 151
Selecting Layers
Fusion Compiler™ User Guide
W-2024.09-SP3
707

<!-- page 708 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Figure 152
Selecting Layers in the ICV Heatmap
You can modify the squares of the heat map by right-clicking the colored squares and
selecting Set Style. See Figure 153 and Figure 154.
Fusion Compiler™ User Guide
W-2024.09-SP3
708

<!-- page 709 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Figure 153
Set Style
Figure 154
Select Style
Fusion Compiler™ User Guide
W-2024.09-SP3
709

<!-- page 710 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Highlighting Violations From the Error Browser Onto an ICV Heat
Map
To highlight violations from the Error Browser:
1. In the GUI, choose View > Error Browser.
2. Select the error data generated from the DRC run.
3. Select violations from the Error Browser to automatically highlight them on the heat
map.
Fusion Compiler™ User Guide
W-2024.09-SP3
710

<!-- page 711 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Fusion Compiler™ User Guide
W-2024.09-SP3
711

<!-- page 712 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Automatically Fixing Signoff DRC Violations
Zroute can use the signoff DRC results generated by the signoff_check_drc  command
to automatically fix the detected design rule violations.
To perform automatic fixing of the signoff DRC violations,
1. Set up the IC Validator environment as described in Setting Up the IC Validator
Environment.
2. Set up the physical signoff options as described in Setting Options for Signoff Design
Rule Checking.
3. (Optional) Generate a configuration file that aids in the fixing process.
The configuration file defines the layer-to-DRC-rule mapping. The signoff_fix_drc 
command processes only those rules that are specified in the configuration file.
By default, the signoff_fix_drc  command automatically generates the configuration.
You can manually generate a configuration file, as described in Creating an Autofix
Configuration File.
4. Set the application options for signoff DRC fixing.
For information about the options for signoff DRC fixing, see Setting Options for Signoff
Design Rule Checking.
5. Save the block to disk.
When you run the signoff_fix_drc  command, the IC Validator tool uses the on-
disk information for the block, not the information in memory. To ensure accurate
information, use the save_block  command to save the current state of the block
before running the signoff_fix_drc  command.
6. Run signoff DRC fixing by using the signoff_fix_drc  command as described in
Running the signoff_fix_drc Command.
If your block uses double-patterning technology, first perform signoff DRC fixing for all
other routing design rules, and then perform signoff DRC fixing for only the double-
patterning rules, as described in Automatically Fixing Double-Patterning Odd-Cycle
Violations.
Creating an Autofix Configuration File
The autofix configuration file has the following format:
"mask_layer_name" "full_IC_Validator_DRC_rule_comment"
You can put comments in the configuration file by starting the line with the pound sign (#).
Fusion Compiler™ User Guide
W-2024.09-SP3
712

<!-- page 713 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
If you have already run the signoff_check_drc  command, you can generate a
configuration file by running the $ICV_HOME_DIR/contrib/generate_layer_rule_map.pl
script. This script has the following syntax:
generate_layer_rule_map.pl
   -dplog IC_Validator_log_file
   -tech_file technology_file
   -o config_file_name
The IC Validator log file that you specify in the -dplog  option is the log file that was
generated by the previous signoff_check_drc  run. This file is called runset.dp.log and
is located in the run_details subdirectory of the signoff_drc_run directory (or the directory
specified by the signoff.check_drc.run_dir  application option.
To specify the location of the configuration file you created, use the
signoff.fix_drc.config_file  application option.
Setting Options for Signoff DRC Fixing
Before you run the signoff_fix_drc  command, configure the run by setting
the application options shown in Table 48. To set the application options, use the
set_app_options  command. To see the current settings, use the report_app_options 
command.
Table 48
Application Options for Signoff DRC Fixing
Application option
Default
Description
signoff.fix_drc. 
advanced_guidance_for_rules
all
Controls whether signoff DRC fixing uses
advanced routing guidance.
By default, the signoff_fix_drc 
command uses advanced routing
guidance (all). To disable this feature, set
the application option to off.
signoff.fix_drc.check_drc
local
Controls whether signoff DRC checking
is performed only on those portions of
the block affected by signoff DRC fixing
(local, which is the default) or on the
entire block (global).
signoff.fix_drc. 
custom_guidance
(none)
Enables a signoff DRC fixing run that
targets double-patterning odd-cycle
violations when it is set to dpt. For
information about fixing double-patterning
odd-cycle violations, see Automatically
Fixing Double-Patterning Odd-Cycle
Violations.
Fusion Compiler™ User Guide
W-2024.09-SP3
713

<!-- page 714 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Table 48
Application Options for Signoff DRC Fixing  (Continued)
Application option
Default
Description
signoff.fix_drc. 
fix_detail_route_drc
global
Controls whether the signoff_fix_drc 
command fixes routing DRC violations
for the entire block (global) or only in
the areas near the signoff DRC violations
(local).
signoff.fix_drc. 
init_drc_error_db
(none)
Specifies the location of the signoff DRC
results from the previous run.
By default, the signoff_fix_drc 
command runs the signoff_check_drc 
command to generate the initial signoff
DRC results.
signoff.fix_drc. 
last_run_full_chip
false
Controls whether the signoff DRC
checking in the final repair loop runs only
on those portions of the block affected by
signoff DRC fixing (false) or on the whole
block (true).
signoff.fix_drc. 
max_detail_route_iterations
5
Specifies the maximum number of search
and repair loops to run after signoff DRC
fixing.
signoff.fix_drc. 
max_errors_per_rule
1000
Specifies the maximum number of DRC
violations to fix per rule.
signoff.fix_drc.run_dir
signoff_fix_drc_run
Specifies the run directory, which
contains the files generated by the
signoff_fix_drc  command.
You can specify either a relative path,
in which case the directory is created
under the current working directory, or an
absolute path.
signoff.fix_drc. 
target_clock_nets
false
Controls whether signoff DRC fixing
targets data nets (false) or clock nets
(true).
signoff.fix_drc. 
user_defined_options
(none)
Specifies additional options for the
IC Validator command line.
The string that you specify in this option is
added to the command line used to invoke
the IC Validator tool. The Fusion Compiler
tool does not perform any checking on the
specified string.
Fusion Compiler™ User Guide
W-2024.09-SP3
714

<!-- page 715 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Running the signoff_fix_drc Command
By default, the signoff_fix_drc  command performs the following tasks:
1. Runs the signoff_check_drc  command to generate the initial signoff DRC results, as
described in Checking for DRC Violations
If you have already run the signoff_check_drc  command, you can use the existing
signoff DRC results instead of rerunning signoff design rule checking. To reuse
the existing results, specify the directory that contains the results by setting the
signoff.fix_drc.init_drc_error_db  application option. You can specify either
a relative path or an absolute path. If you specify a relative path, it is relative to the
current working directory.
For example, to use the results from the default signoff_check_drc  run directory, use
the following commands:
fc_shell> set_app_options \
   -name signoff.fix_drc.init_drc_error_db \
   -value signoff_check_drc_run
fc_shell> signoff_fix_drc
Note:
To use existing signoff DRC results as input to the signoff_fix_drc 
command, you must use the signoff DRC application options described in
Generating Input for the Automatic Fixing Flow.
2. Runs two repair loops to fix the DRC violations
In each repair loop, the signoff_fix_drc  command performs the following tasks;
a. Tries to fix the DRC violations detected in the previous IC Validator signoff DRC run,
as described in Fixing DRC Violations
b. Runs IC Validator signoff design rule checking on the modified block, as described
in Checking for DRC Violations
To change the number of repair loops, use the -max_number_repair_loop  option; you
can specify an integer between 1 and 10. If no signoff DRC violations remain after a
loop, the tool does not perform additional repair loops.
As the repair loop number increases, so does the physical scope of the rerouting
performed by that repair loop. To change the scope, increase the number of the initial
repair loop by using the -start_repair_loop  option. Note that increasing the initial
loop number might cause a greater disturbance to the block, which would require
additional design rule checking and fixing by Zroute.
Fusion Compiler™ User Guide
W-2024.09-SP3
715

<!-- page 716 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
3. Writes a summary report of the results
For information about the summary report, see Summary Report for Automatic Design
Rule Fixing.
Fixing DRC Violations
In each repair loop, the signoff_fix_drc  command tries to fix the DRC violations
detected in the previous signoff DRC run.
•
For the first loop, the tool uses the IC Validator data in the directory specified by the
signoff.fix_drc.init_drc_error_db  application option (or the signoff_drc_run_init
directory if you do not use this option).
•
For successive loops, the tool uses the IC Validator DRC data from the previous loop,
which is stored in the directory specified by the signoff.fix_drc.run_dir  application
option (or the signoff_fix_drc_run directory if you do not use this option).
When fixing DRC violations, the signoff_fix_drc  command has the following default
behavior:
•
Tries to fix all design rule violations detected in the previous signoff DRC run except
those design rules that have more than 1000 violations
•
Performs DRC fixing on data nets for the whole block
To modify the regions for design rule fixing, use one or both of the following options:
◦
-coordinates
This option restricts design rule fixing to the specified regions.
◦
-excluded_coordinates
This option prevents design rule fixing in the specified regions. If you specify this
option with the -coordinates  option, the command does not fix design rules in the
overlapping regions.
To specify the coordinates, use the following format:
{{x1  y1} {x2  y2} ... {xn  yn}}
Note that there must be a space between each set of coordinates.
Fusion Compiler™ User Guide
W-2024.09-SP3
716

<!-- page 717 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
To prevent fixes that might impact timing-critical nets, use one or both of the following
options:
◦
-nets
This option explicitly specifies the critical nets.
◦
-timing_preserve_setup_slack_threshold
This option enables the tool to automatically determine the critical nets based on a
setup slack threshold. The unit for the slack threshold setting is the library time unit.
•
Performs five iterations of detail routing after DRC fixing to fix any DRC violations
introduced during DRC fixing
•
Saves the modified block in a design view named block_ADR_#
To change the default behavior, use the following options:
•
signoff.fix_drc.max_errors_per_rule
This application option specifies the error threshold for ignoring a design rule.
•
signoff.fix_drc.fix_detail_route_drc
This application option controls the scope of DRC fixing. To reduce runtime by
performing DRC fixing only in areas near the signoff DRC violations, set this application
option to local.
•
signoff.fix_drc.target_clock_nets
This application option controls whether DRC fixing targets data nets or clock nets. To
target clock nets, set this application option to true.
•
signoff.fix_drc.max_detail_route_iterations
This application option specifies the number of detail routing iterations; you can specify
an integer between 0 and 1000.
Checking for DRC Violations
When performing signoff design rule checking, the signoff_fix_drc  command has the
following default behavior:
•
Reads the design view for the top-level block and library cell instances, and the pin
information from the frame view for the macro cell and I/O pad cell instances
For information about changing the view used for specific cells, see Reading Blocks for
Signoff Design Rule Checking.
•
After the initial run, performs design rule checking only on those portions of the design
affected by design rule fixing
Fusion Compiler™ User Guide
W-2024.09-SP3
717

<!-- page 718 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
To perform signoff design rule checking on the entire block for the last repair loop, set
the signoff.fix_drc.last_run_full_chip  application option to true. Setting this
option to true  increases accuracy but also increases runtime.
To perform signoff design rule checking on the entire block for all repair loops, set the
signoff.fix_drc.check_drc  application option to global. Setting this option to
global  increases accuracy but can greatly increase runtime.
•
Does not check for violations in child blocks
•
Excludes rules that are not suitable for automatic design rule fixing
To explicitly specify the design rules checked by the IC Validator tool, set the
-select_rules rules  and -unselect_rules rules  application options.
•
Stores the IC Validator results in the signoff_fix_drc_run directory
To use a different run directory, set the signoff.fix_drc.run_dir  application option.
Note:
The IC Validator results for the initial signoff DRC run are stored in the
signoff_drc_run_init directory.
In addition, you can specify options to add to the IC Validator command line by setting the
signoff.fix_drc.user_defined_options  application option.
See Also
•
Performing Signoff Design Rule Checking
Fusion Compiler™ User Guide
W-2024.09-SP3
718

<!-- page 719 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Automatically Fixing Double-Patterning Odd-Cycle Violations
If your block uses double-patterning technology, you must perform separate signoff DRC
fixing runs for the non-double-patterning routing rules and the double-patterning routing
rules.
To perform automatic fixing of the signoff DRC violations for a block that uses double-
patterning technology,
1. Perform automatic fixing for the non-double-patterning signoff DRC violations by using
the process described in Automatically Fixing Signoff DRC Violations.
When you run the signoff_check_drc  and signoff_fix_drc  commands, use the
-unselect_rules  option to ignore the double-patterning rules during signoff design
rule checking.
fc_shell> signoff_check_drc -unselect_rules {list_of_dpt_rules}
Note:
To determine the double-patterning rules for your technology, see the design
rule manual (DRM) provided by your vendor.
2. Perform automatic fixing for the double-patterning odd-cycle violations by using the
process described in Automatically Fixing Signoff DRC Violations.
Before you run the signoff_fix_drc  command, set the
signoff.fix_drc.custom_guidance  application option to dpt.
fc_shell> set_app_options \
   -name signoff.fix_drc.custom_guidance -value dpt
When you run the signoff_check_drc  and signoff_fix_drc  commands, use the
-select_rules  option to consider only the double-patterning rules during signoff
design rule checking.
fc_shell> signoff_check_drc -select_rules {list_of_dpt_rules}
3. Perform signoff design rule checking to verify the results by using the process
described in Performing Signoff Design Rule Checking.
Summary Report for Automatic Design Rule Fixing
The signoff_fix_drc  command writes a summary report file, result_summary.rpt, to the
current working directory. Example 30 shows an example of this report.
Example 30
result_summary.rpt Example
Input DRC Error Database............ ./inputs/signoff_check_drc_run
Limit to Cell....................... my_design
Maximum Errors/Command.............. 1000
 
Fusion Compiler™ User Guide
W-2024.09-SP3
719

<!-- page 720 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
SIGNOFF AUTOFIX DRC SUMMARY:
               :       :           :          : REMAINING :        :
               : TOTAL : PROCESSED : TARGETED : TARGETED  :  FIX   :
DRC NAME       :   DRC :       DRC :      DRC : DRC       :  RATE  : COMMENT
M0.W.3 :
Maximum width  :      1 :         1 :        0 :         0 :   --   : 1 
 ignored: <#1>
M4.L.3         :
Edge length wi :      4 :         4 :         0 :         0 :   --   : 4 ignor
ed: <#2>
M4.L.5:2 :
Edge length     :     2 :         2 :        0 :         0 :   --   : 2 
 ignored: <#2>
M4.W.3 :
Maximum width   :     1 :         1 :        0 :         0 :   --   : 1 
 ignored: <#1>
VIA1.S.10.3 :
Space of       :    10 :        10 :        2 :         0 : 100.0% : 8 
 ignored: <#2>
TOTAL          :       :           :        2 :         0 : 100.0% :
 
NOTE:
Reasons : Detail Info
   #1 : size of error shapes greater than threshold
   #2 : shapes associated with error are not Zroute modifiable
The following table describes each of the columns in the summary report:
Table 49
Definitions of Columns in result_summary.rpt
Column heading
Description
DRC NAME
Name of the design rule from the runset
TOTAL DRC
Total number of DRC violations detected by the
signoff_check_drc  run
PROCESSED DRC
Total number of the detected DRC violations that went through
the filtering process to determine whether they can be targeted
TARGETED DRC
Number of DRC violations that automatic DRC fixing will
attempt to fix after the filtering process
REMAINING TARGETED DRC
Number of DRC violations that remain after automatic DRC
fixing
FIX RATE
The ratio of remaining targeted DRC violations to targeted DRC
violations
COMMENT
Explanation for ignored DRC violations; the detailed reason
codes are provided in the NOTES section of the report
Fusion Compiler™ User Guide
W-2024.09-SP3
720

<!-- page 721 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Checking Signoff Design Rules Interactively in the GUI
The Live DRC feature performs interactive signoff design rule checking in the Fusion
Compiler  GUI.
Note:
This feature requires version P-2019.06 or later of the IC Validator tool.
To perform interactive signoff design rule checking using Live DRC,
1. Set up the IC Validator environment as described in Setting Up the IC Validator
Environment.
2. Set the application options for interactive signoff design rule checking.
At a minimum, you must specify the following information:
◦
The foundry runset to use for design rule checking by setting the
signoff.check_drc_live.runset  application option
◦
The layer mapping file that maps the technology file layers to the runset layers by
setting the signoff.physical.layer_map_file  application option
For information about the options for interactive signoff design rule checking, see
Setting Options for Interactive Design Rule Checking.
3. Ensure that the layout window displays the objects on which you want to perform
design rule checking.
By default, interactive design rule checking uses the frame view of each cell. If
you want more detail than what is provided in the frame view, use the GDSII or
OASIS view for specific cells by specifying the files containing the cells in the
signoff.physical.merge_stream_files  application option. For example,
fc_shell> set_app_options \
   -name signoff.physical.merge_stream_files \
   -value {stdcell.gds macro.oas}
For information about controlling the objects displayed for design rule checking, see
Displaying Objects for Design Rule Checking.
4. Display the DRC toolbar by right-clicking in the GUI menu bar and selecting DRC
Tools.
For details about the icons in the DRC toolbar, see DRC Toolbar.
5. Configure the rules to use for design rule checking by choosing Edit > Options > ICV-
Live or by clicking the gear icon (
) in the DRC toolbar.
Fusion Compiler™ User Guide
W-2024.09-SP3
721

<!-- page 722 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
To exclude all density or connectivity rules from design rule checking, set
thesignoff.check_drc_live.exclude_command_class  application option.
6. Run design rule checking by choosing Edit > ICV > Run ICV-Live on Current View or by
clicking the ICV Run button (
) in the DRC toolbar.
The first time that you run Live DRC, the tool performs the following initialization steps,
which can take a couple of minutes:
•
Processes the IC Validator runset to get the list of available rules and caches the
runset
•
Processes the GDSII or OASIS files specified in the
signoff.physical.merge_stream_files  application option
Unless the layers, rules, or stream files change, subsequent runs do not perform this
caching and therefore are much quicker. To reduce the initial runtime, you can perform this
initialization before running Live DRC by using the signoff_init_live_drc  command.
The tool displays the design rule checking results in the error browser. You can select
errors in the error browser and then fix them interactively. For information about using the
error browser, see Using the Error Browser
See Also
•
Running the signoff_check_drc Command
Displaying Objects for Design Rule Checking
When you run interactive design rule checking, the IC Validator tool performs design
rule checking on what is displayed in the layout window, plus an extension of 1 micron.
You can modify the size of the extension by setting the signoff.check_drc_live.halo 
application option.
Use the View Settings and Hierarchy Settings panels to control the layers, levels, and cell
types displayed in the layout window.
•
Display the View Settings panel by clicking the View Settings icon (
) in the panel
area.
◦
Specify the number of levels to display in the Level field.
◦
Select the Layers tab and enable visibility for the desired layers.
•
Display the Hierarchy Settings panel by clicking the Hierarchy Settings icon (
) in the
View Settings panel or the menu bar.
Fusion Compiler™ User Guide
W-2024.09-SP3
722

<!-- page 723 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
◦
Specify the number of view levels in the “View level” field.
◦
Select Standard, “Fill Cell,” and Block in the “Expanding cell types” section.
Figure 155shows the View Settings and Hierarchy Settings panels used to control the
layout window display for design rule checking.
Figure 155
Settings Used to Display Objects for Design Rule Checking
DRC Toolbar
The DRC toolbar provides buttons that you can use to configure and run interactive design
rule checking with Live DRC, and to view the reported DRC violations in the layout view.
Fusion Compiler™ User Guide
W-2024.09-SP3
723

<!-- page 724 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Figure 156  shows the DRC toolbar for ICV mode, and Figure 157  shows the DRC toolbar
for ICVP mode.
Figure 156
ICV DRC Toolbar
Figure 157
ICVP DRC Toolbar
Table 50
DRC Toolbar Buttons
Button
Description
Runs design rule checking using Live DRC.
Runs design rule checking using Live DRC in
parallel.
Stops the execution of ICVP. This button is
enabled only when the ICVP is running.
Opens the dialog box to view and sets the Live
DRC application options.
Opens the dialog box to configure the rules to
use for design rule checking .
Selects the region in which to perform design
rule checking.
Resets the design rule checking region to that
used in the previous Live DRC run.
Enables or disables the error environment
overlay of GDSII or OASIS shapes from lower
level cells that contribute to DRC errors.
The error environment overlay
is available only when the
signoff.physical.merge_stream_files 
application option is set before doing DRC
checking.
Clears or highlights all DRC violations detected
by Live DRC.
Iterates through the DRC violations for the
current rule from Live DRC.
Fusion Compiler™ User Guide
W-2024.09-SP3
724

<!-- page 725 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Table 50
DRC Toolbar Buttons  (Continued)
Button
Description
Controls zoom or pan when iterating through the
DRC violations.
Shows the design rule being highlighted.
Fusion Compiler™ User Guide
W-2024.09-SP3
725

<!-- page 726 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Setting Options for Interactive Design Rule Checking
Before you run interactive design rule checking, configure the run by setting the
application options shown in Table 51. To set the application options, use the
set_app_options  command. To see the current settings, use the report_app_options 
command.
Table 51
Application Options for Interactive Design Rule Checking
Application option
Default
Description
signoff.check_drc_live.
check_only_visible_layers
all_layers
Controls whether Live DRC includes the
rules defined on non-displayed layers. By
default, Live DRC includes the rules for
all layers. Valid values are all_layers,
visible_involved, and visible_only.
signoff.check_drc_live.
default_layers
(none)
Specifies the layers with color masks to
write into the default layers for Live DRC.
signoff.check_drc_live.
exclude_command_class
{{density true}
 {connectivity true}}
Specifies the types of rules to exclude from
DRC checking by Live DRC. By default, the
density and connectivity rules are excluded.
signoff.check_drc_live.
halo
Specifies the distance in microns by which
to expand the region in which Live DRC
performs checking.
signoff.check_drc_live.
hierarchy_level
visible
Specifies the maximum hierarchical depth
processed by Live DRC..
signoff.check_drc_live.
keep_enclosing_results
false
Specifies whether to keep DRC violations
that are outside of the checking region.
By default, Live DRC keeps only those
violations that are fully within the checking
region.
If you set this application option to true,
Live DRC keeps the DRC violations
that are fully inside the trim region. The
trim region is the checking region plus
half of the distance specified by the
signoff.check_drc_live.haloapplication
option.
Violations that are fully outside the trim
region are always discarded.
Fusion Compiler™ User Guide
W-2024.09-SP3
726

<!-- page 727 -->

Chapter 9: IC Validator In-Design
Performing Signoff Design Rule Checking
Feedback
Table 51
Application Options for Interactive Design Rule Checking  (Continued)
Application option
Default
Description
signoff.check_drc_live.
run_dir
signoff_check_drc_live_run
Specifies the run directory, which contains
the files generated by the interactive signoff
design rule checking.
You can specify either a relative path, in
which case the directory is created under
the current working directory, or an absolute
path.
signoff.check_drc_live.
runset
(required)
(none)
Specifies the foundry runset to use for
design rule checking.
signoff.check_drc_live.
user_defined_options
(none)
Specifies additional options for the
IC Validator command line.
The string that you specify in this option is
added to the command line used to invoke
the IC Validator tool. The Fusion Compiler
tool does not perform any checking on the
specified string.
signoff.physical.
layer_map_file
(required)
(none)
Specifies the name of the layer mapping file
that maps the layer names in the technology
file to those in the foundry runset.
For details about the format of the layer
mapping file, see Defining the Layer
Mapping for IC Validator In-Design
Commands.
signoff.physical.
merge_stream_files
(none)
Specifies the stream (GDSII or OASIS)
files to merge into the current block for
interactive design rule checking.
When you use this option, the GDSII or
OASIS data replaces the cell library data
for the cells defined in the specified stream
files.
Fusion Compiler™ User Guide
W-2024.09-SP3
727

<!-- page 728 -->

Chapter 9: IC Validator In-Design
Improving Instance Voltage Drop by Augmenting the Power Grid
Feedback
Improving Instance Voltage Drop by Augmenting the Power Grid
Power grid augmentation is a technique used to improve the instance voltage drop. When
you augment the power grid, the added metal shapes act as parallel resistors, which
reduces the resistance of the power grid as seen by the standard cells. Figure 158  shows
an example of power grid augmentation and how it lowers the power grid resistance.
Figure 158
Power Grid Augmentation
The Fusion Compiler  tool supports the following methods of power grid augmentation:
•
Standard power grid augmentation, which inserts as many PG augmentation shapes as
possible to lower the instance voltage drop
•
Timing-driven power grid augmentation, which inserts PG augmentation shapes in the
specified regions of the block, except around timing-critical nets
•
Guided power grid augmentation, which inserts PG augmentation shapes only from
cells with IR violations to their tap with the minimum path resistance
Each method uses RedHawk Fusion analysis to drive the power grid augmentation and
uses the IC Validator tool to insert the PG augmentation shapes. For detailed information
about performing power grid augmentation, see the topic associated with the method you
want to use.
See Also
•
RedHawk and RedHawk-SC Fusion
Fusion Compiler™ User Guide
W-2024.09-SP3
728

<!-- page 729 -->

Chapter 9: IC Validator In-Design
Improving Instance Voltage Drop by Augmenting the Power Grid
Feedback
Standard Power Grid Augmentation
Standard power grid augmentation inserts as many PG augmentation shapes as possible
to lower the instance voltage drop.
To perform standard power grid augmentation,
1. Ensure that the block is fully routed with very few or no DRC violations.
2. Run voltage drop analysis using RedHawk Fusion, as described in Performing Voltage
Drop Analysis.
The IC Validator tool uses the results of this voltage drop analysis to drive the power
grid augmentation.
3. Set up the IC Validator environment as described in Setting Up the IC Validator
Environment.
4. (Optional) Enable distributed processing by using the set_host_options  command,
as described in Enabling IC Validator Multicore Processing.
5. Set the application options for performing power grid augmentation, as described in
Setting Options for Power Grid Augmentation.
At a minimum, you must define the power and ground nets on which to perform PG
augmentation.
◦
To specify the power net, set the
signoff.create_pg_augmentation.power_net_name  application option.
◦
To specify the ground net, set the
signoff.create_pg_augmentation.ground_net_name  application option.
If your design contains more than one power net, you must perform PG augmentation
once for each power net.
6. Save the block to disk.
When you run the signoff_create_pg_augmentation  command, the IC Validator tool
uses the on-disk information for the block, not the information in memory. To ensure
accurate information, use the save_block  command to save the current state of the
block before running the signoff_create_pg_augmentation  command.
7. Perform power grid augmentation by using the signoff_create_pg_augmentation 
command.
When you run this command, you must specify the technology node for which to
perform the augmentation by using the -node  option.
Fusion Compiler™ User Guide
W-2024.09-SP3
729

<!-- page 730 -->

Chapter 9: IC Validator In-Design
Improving Instance Voltage Drop by Augmenting the Power Grid
Feedback
If you must perform incremental PG augmentation because your design contains more
than one power net, use the -mode add  command on subsequent runs to append the
PG augmentation shapes to the existing shapes.
8. Run voltage drop analysis using RedHawk Fusion, as described in Performing Voltage
Drop Analysis.
This second voltage drop analysis run measures the voltage drop after power grid
augmentation.
During standard PG augmentation, the signoff_create_pg_augmentation  command
performs the following tasks:
1. Inserts PG augmentation shapes for the specified regions
When the IC Validator tool inserts the PG augmentation shapes, it considers the
routing design rules to ensure that it does not create design rule violations.
By default, the command performs PG augmentation for the entire block. To specify the
regions for PG augmentation, use one or more of the following options:
◦
-coordinates_ground
This option restricts PG augmentation for the ground net to the specified regions.
◦
-excluded_coordinates_ground
This option prevents PG augmentation for the ground net in the specified regions. If
you specify this option with the -coordinates_ground  option, the command does
not perform PG augmentation in the overlapping regions.
◦
-coordinates_power
This option restricts PG augmentation for the power net to the specified regions.
◦
-excluded_coordinates_power
This option prevents PG augmentation for the power net in the specified regions. If
you specify this option with the -coordinates_power  option, the command does
not perform PG augmentation in the overlapping regions.
The shapes added during PG augmentation have a shape_use  attribute of
pg_augmentation. You can use this attribute to query the shapes added during PG
augmentation. For example,
fc_shell> get_shapes -filter {shape_use=~pg_augmentation}
Fusion Compiler™ User Guide
W-2024.09-SP3
730

<!-- page 731 -->

Chapter 9: IC Validator In-Design
Improving Instance Voltage Drop by Augmenting the Power Grid
Feedback
2. Generates a summary report that shows the following information for each PG net:
◦
The distribution of power grid augmentation shapes added on each layer
◦
The total number of metal shapes added, the total number of via shapes added,
and the total number of all shapes added
3. Saves the updated block to disk
See Also
•
Timing-Driven Power Grid Augmentation
•
Guided Power Grid Augmentation
•
Removing PG Augmentation Shapes
Setting Options for Power Grid Augmentation
Before you run the signoff_create_pg_augmentation  command, configure the run by
setting the application options shown in Table 52. To set the application options, use the
set_app_options  command. To see the current settings, use the report_app_options 
command.
Table 52
Application Options for Power Grid Augmentation
Application option
Default
Description
signoff. 
create_pg_augmentation. 
ground_net_name
(required)
(none)
Specifies the name of the ground
net.
signoff. 
create_pg_augmentation.po
wer_net_name
(required)
(none)
Specifies the name of the power net.
signoff. 
create_pg_augmentation. 
run_dir
signoff_create_pg_
augmentation_run
Specifies the run directory, which
contains the files generated by the
signoff_create_pg_augmentation 
command.
You can specify either a relative
path, in which case the directory is
created under the current working
directory, or an absolute path.
Fusion Compiler™ User Guide
W-2024.09-SP3
731

<!-- page 732 -->

Chapter 9: IC Validator In-Design
Improving Instance Voltage Drop by Augmenting the Power Grid
Feedback
Table 52
Application Options for Power Grid Augmentation (Continued)
Application option
Default
Description
signoff. 
create_pg_augmentation. 
user_defined_options
(none)
Specifies additional options for the
IC Validator command line.
The string that you specify in this
option is added to the command
line used to invoke the IC Validator
tool. The Fusion Compiler  tool does
not perform any checking on the
specified string.
Timing-Driven Power Grid Augmentation
Timing-driven power grid augmentation inserts PG augmentation shapes in the specified
regions of the block, except around timing-critical nets. By default, the tool does not
perform timing-driven PG augmentation.
To perform timing-driven power grid augmentation,
1. Ensure that the block is fully routed with very few or no DRC violations.
2. Run voltage drop analysis using RedHawk Fusion, as described in Performing Voltage
Drop Analysis.
The IC Validator tool uses the results of this voltage drop analysis to drive the power
grid augmentation.
3. Set up the IC Validator environment as described in Setting Up the IC Validator
Environment.
4. (Optional) Enable distributed processing by using the set_host_options  command,
as described in Enabling IC Validator Multicore Processing.
5. Set the application options for performing power grid augmentation, as described in
Setting Options for Power Grid Augmentation.
At a minimum, you must define the power and ground nets on which to perform PG
augmentation.
◦
To specify the power net, set the
signoff.create_pg_augmentation.power_net_name  application option.
◦
To specify the ground net, set the
signoff.create_pg_augmentation.ground_net_name  application option.
If your design contains more than one power net, you must perform PG augmentation
once for each power net.
Fusion Compiler™ User Guide
W-2024.09-SP3
732

<!-- page 733 -->

Chapter 9: IC Validator In-Design
Improving Instance Voltage Drop by Augmenting the Power Grid
Feedback
6. Save the block to disk.
When you run the signoff_create_pg_augmentation  command, the IC Validator tool
uses the on-disk information for the block, not the information in memory. To ensure
accurate information, use the save_block  command to save the current state of the
block before running the signoff_create_pg_augmentation  command.
7. Perform timing-driven power grid augmentation by using the
signoff_create_pg_augmentation  command with one or both of the following
options:
◦
-nets
This option explicitly specifies the critical nets.
◦
-timing_preserve_setup_slack_threshold
This option enables the tool to automatically determine the critical nets based on a
setup slack threshold. The unit for the slack threshold setting is the library time unit.
You must also specify the technology node for which to perform the augmentation by
using the -node  option.
If you must perform incremental PG augmentation because your design contains more
than one power net, use the -mode add  command on subsequent runs to append the
PG augmentation shapes to the existing shapes.
8. Run voltage drop analysis using RedHawk Fusion, as described in Performing Voltage
Drop Analysis.
This second voltage drop analysis run measures the voltage drop after power grid
augmentation.
During timing-driven PG augmentation, the signoff_create_pg_augmentation 
command
1. Performs timing analysis, including multicorner-multimode analysis, to minimize timing
impact
2. Identifies timing-critical nets based on the options you specify
3. Removes existing PG augmentation shapes
By default, the command removes the PG augmentation shapes from the entire block.
To keep the existing PG augmentation shapes, use the -mode add  option.
4. Inserts PG augmentation shapes for the specified regions, except in the areas around
the critical nets
Fusion Compiler™ User Guide
W-2024.09-SP3
733

<!-- page 734 -->

Chapter 9: IC Validator In-Design
Improving Instance Voltage Drop by Augmenting the Power Grid
Feedback
5. Saves the updated block to disk
6. Generates a summary report
See Also
•
Standard Power Grid Augmentation
•
Guided Power Grid Augmentation
•
Removing PG Augmentation Shapes
Guided Power Grid Augmentation
Guided power grid augmentation inserts PG augmentation shapes only near cells with
IR violations. For each candidate cell, guided PG augmentation inserts PG augmentation
shapes in the region from the cell to its tap with the minimum path resistance. Because the
shapes are added only in specific regions, guided PG augmentation inserts fewer metal
shapes and uses less routing area, which decreases the coupling capacitance impacts.
To perform guided power grid augmentation,
1. Ensure that the block is fully routed with very few or no DRC violations.
2. Run voltage drop and minimum path resistance analysis using RedHawk Fusion,
as described in Performing Voltage Drop Analysis  and Performing Minimum Path
Resistance Analysis.
The IC Validator tool uses the results of these analyses to drive the power grid
augmentation.
3. Set up the IC Validator environment as described in Setting Up the IC Validator
Environment.
4. (Optional) Enable distributed processing by using the set_host_options  command,
as described in Enabling IC Validator Multicore Processing.
5. Save the block to disk.
When you run the fix_pg_wire  command, the IC Validator tool uses the on-
disk information for the block, not the information in memory. To ensure accurate
information, use the save_block  command to save the current state of the block
before running the fix_pg_wire  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
734

<!-- page 735 -->

Chapter 9: IC Validator In-Design
Improving Instance Voltage Drop by Augmenting the Power Grid
Feedback
6. Perform guided power grid augmentation by using the fix_pg_wire  command with
one or both of the following options:
◦
-number_pins
This option specifies the number of worst IR-drop violators for which to perform PG
augmentation.
◦
-voltage_drop_threshold
This option enables the tool to automatically determine the cells to process based
on a voltage drop threshold.
In addition, you must specify
◦
The power and ground nets on which to perform PG augmentation by using the
-supply_nets  option
◦
The technology node for which to perform the augmentation by using the -node 
option
For information about the fix_pg_wire  command, see the man page.
7. Run voltage drop analysis using RedHawk Fusion, as described in Performing Voltage
Drop Analysis.
This second voltage drop analysis run measures the voltage drop after power grid
augmentation.
See Also
•
Standard Power Grid Augmentation
•
Timing-Driven Power Grid Augmentation
•
Removing PG Augmentation Shapes
Removing PG Augmentation Shapes
To remove PG augmentation shapes, use the -mode remove  option with the
signoff_create_pg_augmentation  command. When you use this command, the
IC Validator tool removes all PG augmentation shapes from the current block.
ECO-Aware Removal of PG Augmentation Shapes
To automatically remove PG augmentation shapes that are causing DRC
violations after ECO, use the -mode remove_by_drc_auto  option with the
signoff_create_pg_augmentation  command. This action removes DRC violating
Fusion Compiler™ User Guide
W-2024.09-SP3
735

<!-- page 736 -->

Chapter 9: IC Validator In-Design
Improving Instance Voltage Drop by Augmenting the Power Grid
Feedback
PG augmentation metal shapes or vias from design, including any floating connections
created due to removal of DRC violating shape. For example,
fc_shell> signoff_create_pg_augmentation -node <nodename> -mode
 remove_by_drc_auto
Performing Timing-Aware Trim PG Augmentation
Timing-aware trim power grid augmentation (PG augmentation) inserts PG augmentation
with maximum density without impacting timing QOR. After inserting the PG augmentation,
the tool accesses the timing impact and trims it back to maintain its original timing
performance.
The signoff.create_pg_augmentation.timing_driven  and
signoff.create_pg_augmentation.timing_iterations  application option support the
timing-aware trim PG augmentation solution.
To perform timing-aware PG augmentation,
1. Run PG augmentation without timing protection and generate maximum PG
augmentation.
Note:
In this step, clock net protection is turned on.
The maximum PG augmentation inserted might affect timing QoR due to the PG
augmentation added close to the critical nets. To improve the timing QoR, you need PG
augmentation trimming. Set the signoff.create_pg_augmentation.timing_driven 
application option to true .
set_app_options -name signoff.create_pg_augmentation.timing_driven 
-value true;
2. Run the timer and get critical nets after PG augmentation. Timing data gets updated
with the RC impact of the PG augmentation shapes. Protecting nets below slack 0  is
recommended to maintain timing close to what it was before PG augmentation. Picking
nets or paths below slack 0  is sufficient since the impact of PG augmentation is already
considered. Set the signoff.create_pg_augmentation.timing_iterations 
application option to 1  and 2.
1=> PGA with max insertion + PGA trim
2=> PGA with max insertion + PGA trim + PGA shape removal
The signoff.create_pg_augmentation.timing_iterations  application option
shows the number of timer runs and post PG augmentation removal stages. The
default for timer runs is 1  and the maximum recommended value is 2 .
Fusion Compiler™ User Guide
W-2024.09-SP3
736

<!-- page 737 -->

Chapter 9: IC Validator In-Design
Improving Instance Voltage Drop by Augmenting the Power Grid
Feedback
Note:
The number of iterations takes precedence.
3. Define blockage around nets.
4. Perform smart removal.
◦
Removal on the same layer
Remove PG augmentation around the critical net blocking region by trimming that
PG augmentation shape on the same layer over the blocking region. For most
cases, part of the shape and vias that are outside are preserved.
◦
Removal on the adjacent layer
Remove PG augmentation around the critical net blocking region by trimming
that PG augmentation shape on the adjacent layer over the blocking region. The
blockage is created by sizing the critical net shapes. It leaves at least one adjacent
track empty next to these critical net shapes.
See Also
•
Standard Power Grid Augmentation
•
Guided Power Grid Augmentation
•
Removing PG Augmentation Shapes
PG Augmentation Advanced User Mode for Improved Ease of Use
To enhance the usability of power grid augmentation (PG Augmentation), including
validation checks and automatic setting of PG augmentation values, the Fusion Compiler
tool improves robustness in advanced or custom modes. You can modify the PG
augmentation width and spacing recipe using a parameter file.
The PG augmentation parameter file checker verifies whether the syntax of the parameter
file is defined correctly. If the syntax is incorrect, the checker issues either a warning or
an error message during PG augmentation. You can enable the parameter file checker
by setting the signoff.create_pg_augmentation.parameter_file_check_mode 
application option.
fc_shell> set_app_options -name
 signoff.create_pg_augmentation.parameter_file_check_mode  -value
 [off|warn|error]
Fusion Compiler™ User Guide
W-2024.09-SP3
737

<!-- page 738 -->

Chapter 9: IC Validator In-Design
Improving Instance Voltage Drop by Augmenting the Power Grid
Feedback
•
By default, the checker is set to off.
•
If you set the value to warn  or error, the tool issues a warning or an error message,
respectively.
Note:
When the checker is enabled, it adds description for each parameter file syntax
in the track_fill_params.rh  file located in the PG augmentation directory.
The tool implements validation checks to detect invalid parameter values early. If you
provide incorrect values, the tool immediately generates an error message instead of
proceeding to IC Validator (ICV) and producing undesired PG augmentation results. These
checks ensure that all possible parameters used in PG augmentation are validated.
The following table outlines the parameters that require validation:
Table 53
PG Augmentation Parameters
PG Augmentation Parameters
Types of Validation Check
mx_pga2route_side_spacing = double_val;
Advanced mode to specify side spacing to keep
from route shapes by PG augmentation shapes.
mx_pga2power_side_spacing = double_val;
Advanced mode to specify PGA-to-PGA side
spacing for power net.
mx_pga2gound_side_spacing = double_val;
Advanced mode to specify PGA-to-PGA side
spacing for ground net.
mx_pga2pga_side_spacing = double_val;
Advanced mode to specify PGA-to-PGA side
spacing for both power and ground nets.
mx_pg_augmentation_disable_layer = 1 | 
0; // default 0
Option to disable PGA on a particular layer.
Generally used to block PGA on lower most or
upper most metal layers only
Note:
Substitute mx_  by m1_, m2_, and so on, for the respective layer to which the
parameter applies.
Fusion Compiler™ User Guide
W-2024.09-SP3
738

<!-- page 739 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Inserting Metal Fill With IC Validator In-Design
After routing, you can fill the empty spaces in the block with fill shapes to meet the metal
density rules required by most fabrication processes. Before inserting metal and via fill, the
block should be close to meeting timing and have only a very few or no DRC violations.
To insert metal fill,
1. Set up the IC Validator environment as described in Setting Up the IC Validator
Environment.
2. (Optional) Enable distributed processing by using the set_host_options  command,
as described in Enabling IC Validator Multicore Processing.
3. Set the application options for metal fill insertion.
For information about the metal fill insertion options, see Setting Options for Signoff
Metal Fill Insertion.
4. Save the block to disk.
When you run the signoff_create_metal_fill  command, the IC Validator tool
uses the on-disk information for the block, not the information in memory. To ensure
accurate information, use the save_block  command to save the current state of the
block before running the signoff_create_metal_fill  command.
5. Perform metal fill insertion by using the signoff_create_metal_fill  command as
described in Performing Metal Fill Insertion.
The signoff_create_metal_fill  command respects routing blockages defined
by the create_routing_blockage  command and does not insert metal fill
in the blockages; however, it does not respect routing guides created by the
create_routing_guide  command.
Note:
If you are performing pattern-based metal fill insertion and the blockage
layer numbers differ between the technology file and the foundry runset file,
you must provide a layer mapping file, as described in Defining the Layer
Mapping for IC Validator In-Design Commands.
When the IC Validator tool performs metal fill insertion, it creates an internal subdesign
named block.FILL in the design view of the block and inserts the fill cells in this internal
subdesign. The fill cells are named FILL_INST_#. To query the fill cells, use the
get_fill_cells  command.
For information about the result files generated by the signoff_create_metal_fill 
command, see Signoff Metal Fill Result Files.
Fusion Compiler™ User Guide
W-2024.09-SP3
739

<!-- page 740 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
After you insert metal fill, you can
•
Display the added metal fill in the layout view in the GUI, as described in Viewing Metal
Fill in the GUI
•
Modify the metal fill, as described in Modifying Metal Fill
•
Perform extraction for timing analysis using the real metal fill, as described in
Performing Real Metal Fill Extraction
Setting Options for Signoff Metal Fill Insertion
Before you run the signoff_create_metal_fill  command, configure the run by
setting the application options shown in Table 54. To set the application options, use the
set_app_options  command. To see the current settings, use the report_app_options 
command.
Table 54
Application Options for Signoff Metal Fill Insertion
Application option
Default
Description
Options that apply to all flows
signoff.create_metal_fill. 
apply_nondefault_rules
false
Controls whether metal fill insertion honors
nondefault routing rules.
signoff.create_metal_fill. 
auto_eco_threshold_value
20
Specifies the maximum percentage of change
to the block to perform incremental metal fill
insertion using the -auto_eco true  option.
signoff.create_metal_fill. 
flat
false
Controls whether the IC Validator tool uses the
metal fill mode specified in the runset file (false)
or uses the flat metal fill mode (true).
signoff.create_metal_fill. 
read_design_views
{}
Specifies the reference cells for which the
IC Validator tool reads the design view instead
of the frame view. Using the design view can
expose problems that are masked by the frame
view abstraction.
signoff.create_metal_fill. 
read_layout_views
{}
Specifies the reference cells for which the
IC Validator tool reads the layout view instead of
the frame view. Using the layout view can expose
problems that are masked by the frame view
abstraction.
Fusion Compiler™ User Guide
W-2024.09-SP3
740

<!-- page 741 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Table 54
Application Options for Signoff Metal Fill Insertion  (Continued)
Application option
Default
Description
signoff.create_metal_fill. 
run_dir
signoff_fill_run
Specifies the run directory, which
contains the files generated by the
signoff_create_metal_fill  command.
You can specify either a relative path, in which
case the directory is created under the current
working directory, or an absolute path.
signoff.create_metal_fill. 
user_defined_options
(none)
Specifies additional options for the IC Validator
command line.
The string that you specify in this option is
added to the command line used to invoke the
IC Validator tool. The Fusion Compiler  tool does
not perform any checking on the specified string.
signoff.physical. 
merge_exclude_libraries
(none)
Specifies the cell libraries whose cells are
excluded from replacement with the cell
data in the stream files specified in the
signoff.physical. merge_stream_files 
application option.
signoff.physical. 
merge_stream_files
(none)
Specifies the stream (GDSII or OASIS) files
to merge into the current block for metal fill
insertion.
When you use this option, the GDSII or OASIS
data replaces the cell library data for the cells
defined in the specified stream files.
Options that apply only to pattern-based metal fill insertion
signoff.create_metal_fill. 
runset
N/A
Specifies the foundry runset to use for
pattern-based metal fill insertion. This application
option is not used for track-based metal fill
insertion
signoff.physical. 
layer_map_file
(none)
Specifies the name of the layer mapping file.
In general, the technology file and the foundry
runset file used by the IC Validator tool use the
same layer numbers. If they do not, you must
supply a layer mapping file to map the technology
layers to the layers used in the runset file (for
details about the format of the layer mapping file,
see Defining the Layer Mapping for IC Validator
In-Design Commands.
Options that apply only to track-based metal fill insertion
Fusion Compiler™ User Guide
W-2024.09-SP3
741

<!-- page 742 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Table 54
Application Options for Signoff Metal Fill Insertion  (Continued)
Application option
Default
Description
signoff.create_metal_fill. 
max_density_threshold
(none)
Specifies the maximum density threshold value
for a track fill layer. Use the following format to
specify this information for each layer:
{layer_name max_density}
This application option applies only to
track-based metal fill insertion and does not apply
when you use the -mode add  option.
Options that apply only to timing-driven metal fill insertion (pattern-based or track-based)
signoff.create_metal_fill. 
fill_over_net_on_adjacent_la
yer
false
Controls whether the IC Validator tool inserts
metal fill within the minimum spacing in the
vertical extension of the net on the adjacent
layers when performing timing-driven metal fill
insertion.
signoff.create_metal_fill. 
fill_shielded_clock
false
Controls whether the IC Validator tool inserts
metal fill for shielded clock nets when performing
timing-driven metal fill insertion.
signoff.create_metal_fill. 
fix_density_errors
false
Controls whether the IC Validator tool performs
density error fixing during timing-driven metal fill
insertion.
signoff.create_metal_fill. 
space_to_clock_nets
Two times the
minimum spacing
specified in the
technology file
Specifies the minimum spacing between metal
fill and a clock net on the same layer. Note that
you must specify clock nets by using the -nets 
option.
Any unspecified layers use the default spacing.
signoff.create_metal_fill. 
space_to_nets
Two times the
minimum spacing
specified in the
technology file
Specifies the minimum spacing between metal fill
and a timing-critical net on the same layer.
Any unspecified layers use the default spacing.
signoff.create_metal_fill. 
space_to_nets_on_adjacent_la
yer
Two times the
minimum spacing
specified in the
technology file
Specifies the minimum spacing between metal fill
and a timing-critical net on an adjacent layer.
Any unspecified layers use the default spacing.
Fusion Compiler™ User Guide
W-2024.09-SP3
742

<!-- page 743 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Performing Metal Fill Insertion
You can use the signoff_create_metal_fill  command to perform the following tasks:
•
Pattern-Based Metal Fill Insertion
•
Track-Based Metal Fill Insertion
•
Using an IC Validator Parameter File
•
Typical Critical Dimension Metal Fill Insertion
•
Timing-Driven Metal Fill Insertion
•
Incremental Metal Fill Insertion
•
Foundry Fill and Track Fill Combined for Different Flows of Foundry
Pattern-Based Metal Fill Insertion
Pattern-based metal fill insertion is the default mode for the signoff_create_metal_fill 
command. It inserts metal and via fill by using a foundry runset. Before running the
signoff_create_metal_fill  command, you must specify the runset by setting the
signoff.create_metal_fill.runset  application option.
During pattern-based metal fill insertion, the signoff_create_metal_fill  command
performs the following tasks:
1. Loads the block into the IC Validator tool, as described in Reading Blocks for Signoff
Metal Fill Insertion
2. Removes existing metal and via fill
By default, the command removes the metal and via fill from the entire block. For
information about performing incremental metal fill insertion, see Incremental Metal Fill
Insertion.
3. Inserts metal and via fill in the empty regions
By default, the command uses the spacing rules defined in the technology file
to perform metal fill insertion on all metal and via layers for the entire block. The
Fusion Compiler™ User Guide
W-2024.09-SP3
743

<!-- page 744 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
command uses the metal fill mode specified in the runset file, which is either
hierarchical or flat.
To modify the default behavior,
◦
Set one or more of the following application options before running the
signoff_create_metal_fill  command:
▪
signoff.create_metal_fill.apply_nondefault_rules
To enable the use of nondefault spacing rules in addition to the spacing rules
defined in the technology file, set this application option to true.
▪
signoff.create_metal_fill.flat
To force the use of the flat metal fill mode, set this application option to true.
◦
Use one or more of the following command options with the
signoff_create_metal_fill  command:
▪
-select_layers  or -all_runset_layers
To restrict the layers on which to insert metal fill, use these options, as described
in Specifying the Layers for Metal Fill Insertion.
▪
-coordinates  and -excluded_coordinates
To restrict the regions on which to insert metal fill, use these options, as
described in Specifying the Regions for Metal Fill Insertion.
4. Removes floating via fill from the specified via layers and from the via layers associated
with the specified metal layers
Floating via fill is via fill that does not have both an upper and lower metal enclosure.
5. Saves the fill data in the design view
6. Writes the result files to the run directory
For information about the generated result files, see Signoff Metal Fill Result Files.
See Also
•
Timing-Driven Metal Fill Insertion
Fusion Compiler™ User Guide
W-2024.09-SP3
744

<!-- page 745 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Reading Blocks for Signoff Metal Fill Insertion
By default, the IC Validator tool reads the design view for the top-level block and the library
cell instances, and the pin information from the frame view for the macro cell and I/O pad
cell instances.
•
To read the GDSII or OASIS data for specific reference cells, specify the stream files by
setting the signoff.physical.merge_stream_files  application option.
When you use this option, the GDSII or OASIS data replaces the cell library view
for the cells defined in the specified stream files, except for cells in the cell libraries
specified with the signoff.physical.merge_exclude_libraries  application option.
•
To read the layout view for specific reference cells, specify the cells by setting the
signoff.create_metal_fill.read_layout_views  application option.
The layout view is identical to the GDSII or OASIS data that was used to create them,
but reduces the runtime for signoff design rule checking.
Note:
By default, layout views are not included in the cell libraries To save the
layout views, you must set the lib.workspace.save_layout_views 
application option to true  during library preparation, as described in the
Library Manager User Guide.
•
To read the design view for specific reference cells, specify the cells by setting the
signoff.create_metal_fill.read_design_views  application option.
Note:
By default, design views are not included in the cell libraries To save the
design views, you must set the lib.workspace.save_design_views 
application option to true  during library preparation, as described in the
Library Manager User Guide.
The order of precedence for child cell data is
1. GDSII or OASIS data specified with the signoff.physical.merge_stream_files 
application option
2. Layout views specified with the signoff.create_metal_fill.read_layout_views 
application option
If the IC Validator tool cannot find a layout view and the cell is specified in the
signoff.check_drc.read_design_views  application option, it reads the design view.
Otherwise, it reads the frame view. If it cannot find the frame view, the cell is ignored
during design rule checking.
Fusion Compiler™ User Guide
W-2024.09-SP3
745

<!-- page 746 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
3. Design views specified with the signoff.create_metal_fill.read_design_views 
application option
If the IC Validator tool cannot find a design view, it reads the frame view instead. If it
cannot find the frame view, the cell is ignored during design rule checking.
4. Frame views
Specifying the Layers for Metal Fill Insertion
By default, the signoff_create_metal_fill  command inserts metal fill on all the metal
routing layers and via fill on all the via layers. To modify the layers for metal fill insertion,
use one of the following options:
•
-select_layers metal_fill_layers
This option restricts metal fill insertion to the specified set of metal and via layers.
•
-all_runset_layers true
This option enables metal fill insertion on all the fill layers specified in the runset. This
option applies only to pattern-based metal fill insertion.
When you specify the layers for metal fill insertion, the signoff_create_metal_fill 
command
1. Removes the existing metal and via fill from the block
By default, the command removes all existing metal and via fill. For incremental metal
fill insertion, the command removes metal and via fill only from the specified layers.
2. Inserts metal and via fill only on the specified layers
3. Removes floating via fill from the specified via layers and from the via layers associated
with the specified metal layers
For example, if you specify -select_layers {M2}, the tool removes floating via fill
from the V1 and V2 layers.
Fusion Compiler™ User Guide
W-2024.09-SP3
746

<!-- page 747 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Specifying the Regions for Metal Fill Insertion
By default, the signoff_create_metal_fill  command inserts metal and via fill for the
whole chip. To modify the regions for metal fill insertion, use one or both of the following
options:
•
-coordinates
This option restricts metal fill insertion to the specified regions.
Note:
The bounding box coordinates passed to the IC Validator tool in the
METAL_FILL_SELECT_WINDOW  parameter are enlarged by 1 um to avoid
DRC violations on the boundary of the specified regions during metal fill
insertion. The actual metal fill insertion occurs within the regions specified by
the -coordinates  option.
In addition, when you use the -coordinates  option, the
signoff_create_metal_fill  command always uses the flat metal fill
mode.
•
-excluded_coordinates
This option prevents metal fill insertion in the specified regions. If you specify this
option with the -coordinates  option, the command does not perform metal fill
insertion in the overlapping regions.
To specify the coordinates, use the following format:
{{x1  y1} {x2  y2} ... {xn  yn}}
Note that there must be a space between each set of coordinates.
When you specify the regions for metal fill insertion, the signoff_create_metal_fill 
command
1. Removes all existing metal and via fill from the block
For standard metal fill insertion, the command removes all existing metal and via fill.
For incremental metal fill insertion, the command removes metal and via fill only from
the specified regions.
2. Inserts metal and via fill only on the specified regions
3. Removes floating via fill from the specified regions
For example, to remove all metal fill from the block and then fill all empty regions outside
the bounding box with corners at (100,150) and (300,200), use the following command:
fc_shell> signoff_create_metal_fill \
   -excluded_coordinates {{100 150} {300 200}}
Fusion Compiler™ User Guide
W-2024.09-SP3
747

<!-- page 748 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Track-Based Metal Fill Insertion
Track-based metal fill insertion inserts metal and via fill by using a runset derived from the
attributes and rules in the technology file to create fill shapes aligned to tracks. It does not
use the runset specified by the signoff.create_metal_fill.runset  application option.
Track-based metal fill insertion offers the following benefits as compared to pattern-based
metal fill insertion:
•
Higher density
•
Better control of density
•
Well-balanced mask distribution for double-patterning layers
To perform track-based metal fill insertion, set the -track_fill  option of the
signoff_create_metal_fill  command to a value other than off. Track-based metal fill
insertion supports three modes:
•
Sparse
This is the default mode. In this mode, track-based metal fill insertion skips one track
between signal shapes and fill shapes.
•
Dense
To enable this mode, use the -fill_all_tracks true  option. In this mode, track-
based metal fill insertion does not skip tracks between signal shapes and fill shapes.
Note:
If your block uses double-patterning technology, using this option increases
runtime if the block is not precolored.
•
Mixed
To use sparse mode for some layers and dense mode for other layers, you must set
the appropriate parameters in a parameter file, as described in Using an IC Validator
Parameter File.
During track-based metal fill insertion, the signoff_create_metal_fill  command
performs the following tasks:
1. Loads the block into the IC Validator tool, as described in Reading Blocks for Signoff
Metal Fill Insertion
2. Removes existing metal and via fill
By default, the command removes the metal and via fill from the entire block. For
information about performing incremental metal fill insertion, see Incremental Metal Fill
Insertion.
Fusion Compiler™ User Guide
W-2024.09-SP3
748

<!-- page 749 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
3. Inserts metal and via fill in the empty regions
By default, the command uses the design rules defined in the technology file to insert
fill shapes on-track on all metal and via layers for the entire block. The fill shapes have
a length of 5 microns and a width equal to the defaultWidth  attribute defined for the
layer in the technology file.
You can modify the default behavior by using
◦
Application options set before running the signoff_create_metal_fill 
command:
▪
signoff.create_metal_fill.apply_nondefault_rules
To enable the use of nondefault spacing rules in addition to the spacing rules
defined in the technology file, set this application option to true.
◦
Command options used with the signoff_create_metal_fill  command:
▪
-track_fill foundry_node
To enable foundry-specific design rules, use the appropriate foundry keyword
with the -track_fill  option. To see the list of supported keywords, use the
following command:
fc_shell> signoff_create_metal_fill -track_fill list
▪
-select_layers
To restrict the layers on which to insert metal fill, use this option, as described in
Specifying the Layers for Metal Fill Insertion.
▪
-coordinates  and -excluded_coordinates
To restrict the regions on which to insert metal fill, use these options, as
described in Specifying the Regions for Metal Fill Insertion.
◦
Parameters set in the IC Validator parameter file:
▪
mx_fill_width, mx_min_fill_length, and mx_max_fill_length
To change the size of the fill shapes, set these parameters, as described in
Using an IC Validator Parameter File.
4. Removes floating via fill from the specified via layers and from the via layers associated
with the specified metal layers
Floating via fill is via fill that does not have both an upper and lower metal enclosure.
Fusion Compiler™ User Guide
W-2024.09-SP3
749

<!-- page 750 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
5. (Optional) Trims the metal fill for each layer to try to meet the maximum density
threshold defined by the signoff.create_metal_fill.max_density_threshold 
application option
The metal fill is trimmed only for those layers specified in the application option. If you
do not set this option, the metal fill is not trimmed.
6. Saves the fill data in the design view
By default,
◦
The IC Validator tool assigns a data type of 0 to the fill shapes
To use different data type values, set the mx_fill_datatype  and
viax_fill_datatype  parameters in the IC Validator parameter file.
◦
The IC Validator tool does not set mask constraints on the fill shapes
If your block uses double-patterning technology, use the -output_colored_fill 
true  option to set mask constraints on the fill shapes.
If your block uses double-patterning technology, use the -output_colored_fill 
option to set mask constraints on the fill shapes. When you use this
option, the IC Validator tool assigns a data type of 235 for fill shapes with
a mask_one  mask constraint and 236 for fill shapes with a mask_two  mask
constraint. To assign different data types for the colored fill, set the following
parameters in the IC Validator parameter file: mx_fill_datatype_color1,
viax_fill_datatype_color1, mx_fill_datatype_color2, and
viax_fill_datatype_color2.
◦
The IC Validator tool does not write exclude layers
If your foundry uses exclude layers, define the data types for the exclude layers by
setting the mx_exclude_layer_datatype  parameters in the IC Validator parameter
file. The IC Validator tool outputs the exclude layers that have defined data types.
For information about using an IC Validator parameter file, see Using an IC Validator
Parameter File.
7. Writes the result files to the run directory
In addition to the standard output files generated by signoff metal fill insertion, when
you perform track-based metal fill insertion, you can output detailed density and density
gradient reports by using the -report_density  option. When you enable this option,
the signoff_create_metal_fill  command writes the following report files:
◦
prefix_color_balance_and_density_report.txt
◦
prefix_fill_density_gradient_report.txt
Fusion Compiler™ User Guide
W-2024.09-SP3
750

<!-- page 751 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
You can specify either on  (in which case the tool uses “track_fill” as the prefix) or the
prefix string. For example, to perform track-based metal fill insertion and use a prefix
of my_prefix for the detailed density and density gradient reports, use the following
command:
fc_shell> signoff_create_metal_fill -track_fill true \
   -report_density my_prefix
For information about the generated result files, see Signoff Metal Fill Result Files.
See Also
•
Timing-Driven Metal Fill Insertion
Using an IC Validator Parameter File
You can customize the metal fill insertion by using an IC Validator parameter file.
•
For pattern-based metal fill insertion, you pass the parameter file to the IC Validator
tool by setting the signoff.create_metal_fill.user_defined_options  application
option.
fc_shell> set_app_options \
   -name signoff.create_metal_fill.user_defined_options \
   -value {-D INDESIGN_USER_DEFINED_PARAM_FILE=file_name}
•
For track-based metal fill insertion, you pass the parameter file to the IC
Validator tool by using the-track_fill_parameter_file  option with the
signoff_create_metal_fill  command.
fc_shell> signoff_create_metal_fill -track_fill true \
   -track_fill_parameter_file file_name
When you run track-based metal fill insertion, the IC Validator tool writes a parameter
file named track_fill_params.rh  into the run directory. This file contains the default
settings for the supported parameters. You can modify this file as necessary and use it
on subsequent signoff_create_metal_fill  runs.
Note:
In some cases, the IC Validator behavior can be controlled by either an
IC Validator parameter or an application option. In these cases, if both are
specified, the IC Validator parameter setting overrides the application option
setting.
Table 55  shows the commonly used parameters supported in the parameter file. Unless
otherwise specified, these parameters apply only to track-based metal fill insertion. The
mx  or vx  prefix in the parameters refers to the mask name, which can be found in the layer
section of the technology file.
Fusion Compiler™ User Guide
W-2024.09-SP3
751

<!-- page 752 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
For example, if layer M11  has the mask name metal12  in the technology file, the prefix
m12  would replace mx  in the parameters below. Therefore, the M11 layer would have the
parameters m12_spare_fill, m12_fill_staggering, and so on.
Table 55
IC Validator Metal Fill Insertion Parameters
Parameter
Default
Description
Metal fill insertion mode parameters
mx_sparse_fill
1
Controls whether metal fill insertion uses sparse
mode (1) or dense mode (0) for the specified metal
layer.
Note:
If you use the -fill_all_tracks true  option,
the default changes to 0.
mx_fill_staggering
0.075 microns
Controls staggering for fill patterns.
mx_ignore_route_guide
0
Controls whether the IC Validator tool honors (0)
or ignores (1) routing guides on the specified layer
during metal fill insertion.
mx_ignore_system_blockage 0
Controls whether the IC Validator tool honors (0) or
ignores (1) system blockages on the specified layer
during metal fill insertion.
mx_via_enclosure
Derived from
ContactCode 
section
Specifies the minimum metal enclosure values for
vias.
Fill size and spacing parameters
mx_fill_width
defaultWidth9
Specifies the width of the metal fill shapes.
mx_min_fill_length
Derived from
minArea9
Specifies the minimum length of the metal fill shapes.
mx_max_fill_length
5 microns
Specifies the maximum length of the metal fill
shapes.
Decreasing this value can increase the via density at
the expense of decreasing the metal density.
mx_fill2fill_side_ 
spacing
Specifies the minimum spacing between fill shapes.
mx_fill2route_side_ 
spacing
Specifies the minimum spacing between metal fill and
net shapes.
9.
Attribute setting from the Layer section of the technology file
Fusion Compiler™ User Guide
W-2024.09-SP3
752

<!-- page 753 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Table 55
IC Validator Metal Fill Insertion Parameters (Continued)
Parameter
Default
Description
mx_fill2fill_end_ spacing
Specifies the minimum end-to-end spacing between
fill shapes.
mx_fill2route_end_ 
spacing
Specifies the minimum end-to-end spacing between
metal fill and net shapes.
mx_fill2Blockage_x
mx_fill2Blockage_y
Specifies the minimum spacing between fill shapes
and blockages.
mx_fill2routeGuide_x
mx_fill2routeeGuide_y
Specifies the minimum spacing between fill shapes
and routing guides.
mx_fill2chipBoundary_x
mx_fill2chipBoundary_y
Specifies the minimum spacing between fill shapes
and the chip boundary.
mx_min_area_with_via
Specifies the minimum fill area on which vias can be
created.
mx_EXCLUDED_CELLS_ 
OVERSIZE_VALUE
0.2 microns
Specifies the minimum spacing between the macros
specified in the mx_EXCLUDED_CELLS  parameter and
fill shapes.
mx_EXCLUDED_CELLS
{}
Specifies the macros that use the spacing defined
in the mx_EXCLUDED_CELLS_OVERSIZE_VALUE 
parameter.
vx_iso_via_distance
3.0 microns
Specifies the maximum distance within which a
neighboring via must exist.
vx_min_spacing
minSpacing  9
Specifies the minimum spacing between vias.
Be careful when changing the value of these
parameters. A value smaller than the default can
cause DRC violations, while a value larger than the
default negatively impacts the via density.
vx_per_metal
1
Specifies the maximum number of via fill shapes
contained in a metal fill shape.
You can use this parameter to increase the via
density. However, changing the default can cause
many metal fill shapes to be connected to each other,
which can increase the overall capacitance for the
nearby signal nets.
Exclude layer parameters
Fusion Compiler™ User Guide
W-2024.09-SP3
753

<!-- page 754 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Table 55
IC Validator Metal Fill Insertion Parameters (Continued)
Parameter
Default
Description
mx_exclude_layer_ 
datatype
-1
Creates an exclude layer with the specified data type.
The default setting of -1 prevents the creation of an
exclude layer.
Fill output mode parameters
mx_compress_fill
vx_compress_fill
0
Controls whether the fill is compressed (1) or
uncompressed (0) for the specified layer.
Note:
If you use the -mode add  option, compression
is not performed regardless of the setting of this
parameter.
mx_fill_datatype
vx_fill_datatype
0
Specifies the data type of the inserted fill shapes.
output_colored_fill
0
Controls whether fill shapes are assigned mask
constraints in blocks that use double-patterning
technology.
Note:
If you use the -output_colored_fill true 
option, the default changes to 1.
mx_fill_datatype_ color1
vx_fill_datatype_ color1
mx_fill_datatype_ color2
vx_fill_datatype_ color2
0
Specifies the data type of the inserted colored fill
shapes.
Note:
This parameter is used only colored fill is
enabled.
Density calculation parameters
exclude_bounding_box_
blockage_for_density_
computation
1
Controls whether the regions specified by the
-excluded_coordinates  option are excluded from
the density computation.
exclude_route_guides_
for_density_computation
0
Controls whether routing guides are excluded from
the density computation.
exclude_system_metal_
blockages_for_density_
computation
0
Controls whether system metal blockages are
excluded from the density computation.
Fusion Compiler™ User Guide
W-2024.09-SP3
754

<!-- page 755 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Table 55
IC Validator Metal Fill Insertion Parameters (Continued)
Parameter
Default
Description
mx_density_gradient_
window 10
windowSize  9
Specifies the window size used for density gradient
checking.
You can also control the window size by setting the
signoff.report_metal_density.gradient_windo
w_size  application option.
Note:
If the windowSize  attribute is not
specified in the technology file and the
signoff.report_metal_density.gradient_wi
ndow_size  application option is not set, the tool
uses a default of 50 microns.
mx_max_density_window
50 microns
Specifies the window size used for maximum density
checking.
mx_max_open_area_rule  10
Specifies the maximum size of a square area that
contains no polygons and does not interact with any
polygons.
mx_min_density  10
minDensity  9
Specifies the minimum percentage of metal allowed
in the window.
You can also control the window size by setting the
signoff.report_metal_density.min_density 
application option.
Note:
If the minDensity  attribute is not
specified in the technology file and the
signoff.report_metal_density.min_density 
application option is not set, the tool uses a
default of 10 percent.
mx_min_density_window  10
windowSize  9
Specifies the window size used for minimum density
checking.
You can also control the window size by setting the
signoff.report_metal_density.density_window 
application option.
Note:
If the windowSize  attribute is not
specified in the technology file and the
signoff.report_metal_density.density_win
dow  application option is not set, the tool uses a
default of 50 microns.
10.
This parameter applies to timing-driven metal fill insertion, whether pattern-based or track-based.
Fusion Compiler™ User Guide
W-2024.09-SP3
755

<!-- page 756 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Table 55
IC Validator Metal Fill Insertion Parameters (Continued)
Parameter
Default
Description
mx_window_step_size
Half the window
size
Specifies the step size in the x- and y-directions used
for density checking. The first value is the x-direction
step size. The second value is the y-direction step
size. These can be the same or different values.
You can also control the step size by setting the
signoff.report_metal_density.density_window
_step  application option. When you use this
application option, it uses the specified value for the
step size in both the x- and y-directions.
Typical Critical Dimension Metal Fill Insertion
Typical critical dimension (TCD) structures can improve yield for designs. These structures
are made up of marker and fill layers, both of which are added to the block during TCD
metal fill insertion.
To enable TCD metal fill insertion, set the signoff.create_metal_fill.tcd_fill 
application option to true  before running the signoff_create_metal_fill  command.
By default, the command inserts TCD structures on all metal and via layers for the entire
block. To modify the default behavior, use the following options:
•
-select_layers
To restrict the layers on which to insert metal fill, use this option, as described in
Specifying the Layers for Metal Fill Insertion.
•
-coordinates  and -excluded_coordinates
To restrict the regions on which to insert metal fill, use these options, as described in
Specifying the Regions for Metal Fill Insertion.
Note:
You cannot use timing-driven metal fill insertion with TCD metal fill insertion.
See Also
•
Removing Metal Fill
Timing-Driven Metal Fill Insertion
Timing-driven metal fill insertion inserts metal and via fill in the specified regions of the
block, except around timing-critical nets. Timing-driven metal fill insertion is supported
Fusion Compiler™ User Guide
W-2024.09-SP3
756

<!-- page 757 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
for both pattern-based and track-based metal fill insertion. By default, the tool does not
perform timing-driven metal fill insertion.
To perform timing-driven metal fill insertion, use one or both of the following options with
the signoff_create_metal_fill  command:
•
-nets
This option explicitly specifies the critical nets.
•
-timing_preserve_setup_slack_threshold
This option enables the tool to automatically determine the critical nets based on a
setup slack threshold. The unit for the slack threshold setting is the library time unit.
Be careful when choosing the threshold value; using a large threshold value can result
in too many critical nets, which could reduce the metal density and create large empty
areas.
During timing-driven metal fill insertion, the signoff_create_metal_fill  command
1. Performs timing analysis, including multicorner-multimode analysis, to minimize timing
impact
2. Identifies timing-critical nets based on the options you specify
3. Removes existing metal and via fill
By default, the command removes the metal and via fill from the entire block. For
information about performing incremental metal fill insertion, see Incremental Metal Fill
Insertion.
4. Inserts metal and via fill in the empty regions for the specified regions, except in the
areas around the critical nets
To enable fill insertion for shielded timing-critical clock nets, set the
signoff.create_metal_fill.fill_shielded_clock  application option to true.
5. Invokes the IC Validator tool to perform metal fill insertion
By default, the minimum spacing between the metal fill and the net shapes of the
critical nets is two times the minimum spacing specified in the technology file. This
spacing requirement also applies to the vertical extension of the critical net on the
adjacent layers. To modify these requirements, set the appropriate application options,
as described in Specifying the Spacing Requirements for Timing-Driven Metal Fill
Insertion.
Note:
You can restrict the regions in which to perform timing-driven metal fill
insertion, as described in Specifying the Regions for Metal Fill Insertion
Fusion Compiler™ User Guide
W-2024.09-SP3
757

<!-- page 758 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
and Performing Metal Fill Insertion Only in Modified Regions; however, you
cannot specify the layers. When performing timing-driven metal fill insertion,
the signoff_create_metal_fill  command inserts metal fill on all routing
layers (or all changed layers, if you perform metal fill insertion only in the
changed regions).
6. (Optional) Fixes density errors
In some cases, the spacing requirements for timing-driven metal fill insertion might
cause density errors. To fix these errors automatically during timing-driven metal fill
insertion, set the signoff.create_metal_fill.fix_density_errors  application
option to true  (the default is false). For information about the density design rules,
see Defining the Density Design Rules.
7. Stores the metal fill data as fill cell objects in the design view
8. Writes the result files to the run directory
For information about the generated result files, see Signoff Metal Fill Result Files.
See Also
•
Pattern-Based Metal Fill Insertion
•
Track-Based Metal Fill Insertion
Specifying the Spacing Requirements for Timing-Driven Metal Fill Insertion
By default, the minimum spacing between the metal fill and the net shapes of the critical
nets is based on the minimum spacing specified in the technology file.
•
For metal fill on the same layer as the net shape, the default minimum spacing is two
times the minimum spacing value specified for the layer in the technology file.
•
For metal fill on layers adjacent to the net shape, the default minimum spacing is the
minimum spacing value specified for the layer in the technology file.
For example, assume that the red rectangle in Figure 159  is a critical net shape. The
yellow regions indicate where fill cannot be inserted and the gray regions indicate the
inserted fill.
Figure 159
Minimum Spacing From Metal Fill to Critical Net Shape
Fusion Compiler™ User Guide
W-2024.09-SP3
758

<!-- page 759 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
To override the default spacing requirements for timing-driven metal fill insertion, set the
following application options:
•
signoff.create_metal_fill.space_to_nets
This application option defines the same-layer minimum spacing requirements between
metal fill and a net shape of a timing-critical net.
•
signoff.create_metal_fill.space_to_clock_nets
This application option defines the same-layer minimum spacing requirements between
metal fill and a net shape of a user-defined clock net that is specified in the -nets 
option.
•
signoff.create_metal_fill.space_to_nets_on_adjacent_layer
This application option defines the adjacent-layer minimum spacing requirements
between metal fill and a net shape of a timing-critical net.
•
signoff.create_metal_fill.space_to_clock_nets_on_adjacent_layer
This application option defines the adjacent-layer minimum spacing requirements
between metal fill and a net shape of a user-defined clock net that is specified in the
-nets  option.
For each of these application options, use the following syntax to specify the spacing to
use for each layer:
{ {layer1 value1} ... {layern valuen} }
You can specify the spacing value either as a multiple of the minimum spacing (nx) or a
distance in microns.
For example, to set the minimum spacing between metal fill and a timing-critical net on the
same layer to four times the minimum spacing for the M2 and M3 layers, use the following
command:
fc_shell> set_app_options \
   -name signoff.create_metal_fill.space_to_nets \
   -value {{M2 4x} {M3 4x}}
To set the minimum spacing between metal fill and a timing-critical net on the same layer
to 0.125 microns for the M2 layer and 0.133 microns for the M3 layer, use the following
command:
fc_shell> set_app_options \
   -name signoff.create_metal_fill.space_to_nets \
   -value {{M2 0.125} {M3 0.133}}
Fusion Compiler™ User Guide
W-2024.09-SP3
759

<!-- page 760 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Defining the Density Design Rules
The IC Validator tool can check and fix the following density design rules:
•
Minimum density, which specifies the minimum percentage of metal allowed in the
density checking window
This rule is checked when you enable density error fixing by setting the
signoff.create_metal_fill.fix_density_errors  application option to true.
By default, the IC Validator tool uses the setting defined for the minDensity  attribute
in the DensityRule  sections of the technology file. If this attribute is not defined for a
layer, the IC Validator tool uses a default of 10 percent. To override the default, define
the mx_min_density  parameter in the IC Validator parameter file.
•
Density gradient, which specifies the maximum percentage difference between the fill
density of adjacent density checking windows
This rule is checked if it is defined in the technology file and you enable density error
fixing by setting the signoff.create_metal_fill.fix_density_errors  application
option to true.
The IC Validator tool uses the setting defined for the maxGradientDensity  attribute
in the DensityRule  sections of the technology file. If this attribute is not defined for a
layer, the IC Validator tool does not check this rule.
•
Maximum open area, which specifies the maximum size of a square area that contains
no polygons and does not interact with any polygons
This rule is checked if it is defined.
The maximum open area rule is defined in an IC Validator parameter file. Use the
following syntax to define the maximum open area rule for each metal layer:
mn_max_open_area_rule = value;
where n  is the metal layer number and value  is the side length of the square in
microns.
For more information about the IC Validator parameter file, see Using an IC Validator
Parameter File.
For more information about the technology file, see the Synopsys Technology File and
Routing Rules Reference Manual.
Fusion Compiler™ User Guide
W-2024.09-SP3
760

<!-- page 761 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Incremental Metal Fill Insertion
If you have already used the signoff_create_metal_fill  command to performed metal
fill insertion on a block, you can use incremental metal fill insertion to perform the following
tasks:
•
Insert additional metal and via fill to specific layers or regions, as described in Adding
to Existing Metal and Via Fill.
•
Replacing existing metal and via fill in specific locations, as described in Replacing
Existing Metal and Via Fill.
•
Replacing existing metal and via fill in modified regions, as described in Performing
Metal Fill Insertion Only in Modified Regions.
Adding to Existing Metal and Via Fill
To insert metal and via fill without first removing the existing metal fill, use the -mode add 
option with the signoff_create_metal_fill  command. When you use this mode, you
can control where the metal fill insertion occurs by using one or more of the following
options:
•
-select_layers, which restricts the layers on which to perform metal fill insertion, as
described in Specifying the Layers for Metal Fill Insertion
•
-coordinates  or -excluded_coordinates, which restrict the regions on which
to perform metal fill insertion, as described in Specifying the Regions for Metal Fill
Insertion.
When you use these options with the -mode add  option, the
tool does not fix density errors regardless of the setting of the
signoff.create_metal_fill.fix_density_errors  application option.
See Also
•
Pattern-Based Metal Fill Insertion
•
Track-Based Metal Fill Insertion
Replacing Existing Metal and Via Fill
To remove and insert metal and via fill only for the specified locations, use the -mode 
replace  option with the signoff_create_metal_fill  command. You would typically
Fusion Compiler™ User Guide
W-2024.09-SP3
761

<!-- page 762 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
use this mode after ECO changes. When you use this mode, you must also specify one or
more of the following options:
•
-select_layers, which restricts the layers on which to perform metal fill insertion
For example, to remove all metal fill on the M1 and M3 layers and refill those two layers
without affecting the metal fill on other layers, use the following command:
fc_shell> signoff_create_metal_fill -mode replace \
   -select_layers {M1 M3}
For more information about this option, see Specifying the Layers for Metal Fill
Insertion.
•
-coordinates  or -excluded_coordinates, which restrict the regions on which to
perform metal fill insertion
For more information about these options, see Specifying the Regions for Metal Fill
Insertion.
•
-nets  or -timing_preserve_setup_slack_threshold, which restricts the nets on
which to perform metal fill insertion
For more information about these options, see Timing-Driven Metal Fill Insertion.
See Also
•
Pattern-Based Metal Fill Insertion
•
Track-Based Metal Fill Insertion
•
Timing-Driven Metal Fill Insertion
Performing Metal Fill Insertion Only in Modified Regions
If you have previously run the signoff_create_metal_fill  command on a block, you
can use the -auto_eco true  option to restrict the metal fill insertion to those regions of
the block that have been modified since the last run.
Note:
You can use this option only if the percentage of change to the block since the
previous signoff_create_metal_fill  run is less than the change threshold.
The default change threshold is 20 percent; to modify the change threshold, set
the signoff.create_metal_fill.auto_eco_threshold_value  application
option.
When you use the -auto_eco true  option, the tool automatically determines the modified
regions and layers, and then removes the existing metal fill and redoes metal fill insertion
only in those locations; all other existing metal fill is retained.
Fusion Compiler™ User Guide
W-2024.09-SP3
762

<!-- page 763 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
By default, the tool compares the current block to the version used for the previous
signoff_create_metal_fill  run. To compare the current block to a different block, use
the -pre_eco_design  option to specify the comparison block.
Note:
A change on a metal layer triggers metal fill removal and insertion on the
adjacent via layers to ensure that no floating or hanging vias remain when the
metal shapes are removed from the ECO area. If a cell instance changes, the
tool takes a conservative approach and considers changes on all layers.
For example, to remove the metal fill from the regions modified since the last time you ran
the signoff_create_metal_fill  command and then fill only those regions using the
pattern-based mode, use the following command:
fc_shell> signoff_create_metal_fill -auto_eco true
You can use the -select_layers  option to specify the layers on which to perform metal
fill insertion; however, the tool performs metal fill insertion on a specified layer only if it is
one of the automatically detected changed layers. You cannot use the -coordinates  or
-excluded_coordinates  options to restrict the metal fill insertion regions.
When you use the -auto_eco true  option,
•
You cannot use the -mode, -all_runset_layers, and -report_density  options
•
The tool does not insert dense fill on the double-patterning layers regardless of the
setting of the -fill_all_tracks  option
•
The tool does not fix density errors regardless of the setting of the
signoff.create_metal_fill.fix_density_errors  application option
See Also
•
Pattern-Based Metal Fill Insertion
•
Track-Based Metal Fill Insertion
•
Timing-Driven Metal Fill Insertion
Foundry Fill and Track Fill Combined for Different Flows of
Foundry
To support designs that require combined foundry fill and track fill in the Fusion Compiler
tool, you can use the -mode add  option with the signoff_create_metal_fill  command.
fc_shell> signoff_create_metal_fill -mode add
For a few advanced nodes, you can add foundry fill on top of track fill, which is the default
methodology to create fill on some special layers.
Fusion Compiler™ User Guide
W-2024.09-SP3
763

<!-- page 764 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
You can use the all_runset_layers  option with the signoff_create_metal_fill 
command. Set the all_runset_layers  option to true  to insert fill for all output fill layers
defined in the runset settings. By default, this option is set to false  and inserts fill only for
the routing layers (metal and via layers).
Signoff Metal Fill Result Files
The signoff_create_metal_fill  command stores the output files in the run directory
specified by the signoff.create_metal_fill.run_dir  application option (or the
signoff_fill_run directory if you do not use this option). For each fill run, the command
creates a subdirectory named icv_run_# that contains the files generated for that run.
When you perform metal fill insertion, the tool writes the following files to the output
directory:
•
block.LAYOUT_ERRORS, which contains details about the detected errors
•
block.RESULTS, which contains a summary of the run results
•
signoff_create_metal_fill.log, which contains a summary of the run environment
•
icv_config_out, which contains the paths to the top-level block and the cell libraries
•
layer.map, which contains the generated layer mapping file
•
metal_fill_params.rh, which contains the metal fill parameters and options that you
specified
•
metal_fill_compress_params.rh, which contains the storage commands and indicates
whether the compression mode was flat (NONE) or hierarchical (AUTO)
•
./run_details directory, which contains all the data generated by the IC Validator tool for
the metal fill insertion run
Querying Metal Fill
Metal fill shapes are stored in fill cells, which use the following naming convention:
FILL_INST_#.
•
To query the fill cells in the block, use the get_fill_cells  command.
By default, this command reports only the fill cells in the top-level design. To report all
of the fill cells in the hierarchy, use the -hierarchical  option.
•
To query the fill shapes, use the get_shapes -include_fill  command.
To return only the fill shapes associated with specific fill cells, use the -of_objects 
option to specify the fill cells.
Fusion Compiler™ User Guide
W-2024.09-SP3
764

<!-- page 765 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Viewing Metal Fill in the GUI
To view the metal fill shapes in the layout view of the GUI,
1. Display the View Settings panel by clicking the View Settings icon (
) in the panel
area.
◦
Set the Level to 1.
◦
Select the Objects tab and enable visibility for Fill Cell objects and Area Fill metal
shapes (if you do not see Area Fill in the object list, expand the Route object and
Shape Use attribute).
2. Display the Hierarchy Settings panel by clicking the Hierarchy Settings icon (
) in the
View Settings panel or the menu bar.
◦
Set the “View level” to 1.
◦
Select “Fill Cell” in the “Expanding cell types” section.
Figure 160  shows the View Settings and Hierarchy Settings panels with the required
settings for displaying fill shapes.
Fusion Compiler™ User Guide
W-2024.09-SP3
765

<!-- page 766 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Figure 160
Settings Used to Display Fill Shapes in the GUI
Reporting the Metal Density
To report the metal density information, run the signoff_report_metal_density 
command.
Fusion Compiler™ User Guide
W-2024.09-SP3
766

<!-- page 767 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
To calculate the metal density information for a metal layer, the tool requires the following
information:
•
The density rule for the layer
The tool determines the density rule for each layer by using the following settings, in
order of priority:
1. The setting of the mx_min_density  parameter in the IC Validator parameter file
specified by the signoff.report_metal_density.user_defined_options 
application option
2. The setting of the signoff.report_metal_density.min_density  application
option
3. The setting of the minDensity  attribute in the DensityRule  section of the
technology file
4. 10 percent
•
The grid sizes for the layer
The tool determines the grid sizes for each layer by using the following settings, in
order of priority:
1. The setting of the mx_min_density_window  or mx_density_gradient_window 
parameter in the IC Validator parameter file specified by the
signoff.report_metal_density.user_defined_options  application option
2. The setting of the signoff.report_metal_density.density_window  or
signoff.report_metal_density.gradient_window_size  application option
3. The setting of the windowSize  attribute in the DensityRule  section of the
technology file
4. 50 microns
For information about defining the metal density and density gradient rules in the
technology file, including the windowSize  attribute, see the Synopsys Technology File and
Routing Rules Reference Manual.
By default, the signoff_report_metal_density  command
•
Uses the fill data for the metal density calculation
◦
To use the design view if its timestamp is newer than the fill data, set the
signoff.report_metal_density.fill_view_data  application option to
read_if_uptodate.
◦
To use the design view regardless of its timestamp, set the
signoff.report_metal_density.fill_view_data  application option to discard.
Fusion Compiler™ User Guide
W-2024.09-SP3
767

<!-- page 768 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
•
Creates the density and gradient windows starting from the lower-left corner of the chip
boundary using a step size of half the window size
◦
To change the starting point for creating the windows, use the -starting_point 
option with the signoff_report_metal_density  command.
◦
To change the step size, set the
signoff.report_metal_density.density_window_step  application option or the
mx_window_step_size  parameter in the IC Validator parameter file specified by the
signoff.report_metal_density.user_defined_options  application option. If
you specify both, the IC Validator parameter overrides the application option.
•
Computes the metal density for the entire block
To compute the metal density for specific regions, use the -coordinates  option with
the signoff_report_metal_density  command. When you use this option, the
command combines the specified regions when reporting the metal density; it does not
report the metal density individually for each specified region.
To specify the coordinates, use the following format:
{{x1  y1} {x2  y2} ... {xn  yn}}
Note that there must be a space between each set of coordinates.
•
Computes the metal density for each metal layer from the minimum routing layer to the
maximum routing layer
To compute the metal density for specific layers, use the -select_layers  option with
the signoff_report_metal_density  command.
•
Does not generate heat maps
To generate heat maps to enable viewing of the metal density information in the GUI,
set the signoff.report_metal_density.create_heat_maps  application option to
true. For information about viewing the heat maps, see Viewing Density Heat Maps in
the GUI.
•
Writes the report files to a directory named signoff_report_metal_density_run under the
current working directory
To change the name of the IC Validator working directory, set the
signoff.report_metal_density.run_dir  application option.
By default, the report files are named report_metal_density.txt and
gradient_density_report.txt. To change the file names, use the -output  option with the
signoff_report_metal_density  command. When you use this option, the density
report has the specified file name, while the gradient density report adds a .gradient
file extension. For example, if you specify -output density.rpt, the density report is
named density.rpt and the gradient density report is named density.rpt.gradient.
Fusion Compiler™ User Guide
W-2024.09-SP3
768

<!-- page 769 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
The signoff_report_metal_density  command uses the options that you
specify to generate the command line to invoke the IC Validator tool. You can
specify additional options for the IC Validator command line by setting the
signoff.report_metal_density.user_defined_options  application option. The string
that you specify in this option is added to the command line used to invoke metal density
reporting in the IC Validator tool. The Fusion Compiler  tool does not perform any checking
on the specified string.
See Also
•
Using an IC Validator Parameter File
Viewing Density Heat Maps in the GUI
After running the signoff_report_metal_density  command, you can view heat maps in
the GUI for both the minimum density and gradient density reports.
Note:
The signoff_report_metal_density  command generates the heat maps
only when the signoff.report_metal_density.create_heat_maps 
application option is set to true.
•
To display the minimum density heat map, choose View > Map > ICV Metal Fill
Density.
Figure 161  shows a minimum density heat map. In this heat map, each colored tile
corresponds in size to the density window step. To customize or standardize the
density values in the heat map, set the bin range, which is indicated by a red oval in the
figure.
Fusion Compiler™ User Guide
W-2024.09-SP3
769

<!-- page 770 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Figure 161
Minimum Density Heat Map
•
To display the density gradient heat map, choose View > Map > ICV Metal Fill
Gradient.
Fusion Compiler™ User Guide
W-2024.09-SP3
770

<!-- page 771 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Figure 162  shows a density gradient heat map. In this heat map, each colored bar
corresponds in size to the gradient window size.
Figure 162
Density Gradient Heat Map
Removing Metal Fill
The method you use to remove metal fill depends on the extent of the metal fill removal:
•
To remove all metal fill from a block, specific layers of a block, or specific regions of a
block, use the signoff_create_metal_fill  command with the -mode remove  option.
This command uses the IC Validator tool to remove metal fill from the current block, as
described in Removing Metal Fill With the IC Validator Tool.
•
To remove specific fill shapes, use the remove_shapes  or remove_fill_cells 
commands.
You would typically use this method when manually fixing DRC violations related to
the metal fill. You might also be able to fix the DRC violation by modifying the metal fill
shapes, as described in Modifying Metal Fill.
Fusion Compiler™ User Guide
W-2024.09-SP3
771

<!-- page 772 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
Removing Metal Fill With the IC Validator Tool
By default, when you use the signoff_create_metal_fill -mode remove  command,
the IC Validator tool removes all metal and via fill from the current block, including the
typical critical dimension (TCD) structures.
•
To remove the metal fill only from specific regions, use the -coordinates  option, as
described in Specifying the Regions for Metal Fill Insertion.
•
To remove the metal fill only from specific layers, use the -select_layers  option, as
described in Specifying the Layers for Metal Fill Insertion.
By default, when you use this option, the IC Validator tool does not remove the TCD
structures. To remove the TCD structures in addition to the metal and via fill, set the
signoff.create_metal_fill.tcd_fill  application option to true  before running the
signoff_create_metal_fill  command.
•
To remove the metal fill only over critical nets, use one or both of the -nets  and
-timing_preserve_setup_slack_threshold  options to identify the critical nets.
Note:
The existing fill is not considered when determining the critical nets for
pattern-based metal fill, but not for track-based metal fill.
•
To honor certain rules when removing the metal fill, use the -remove_by_rule  option.
You can specify one or more of the following rules:
◦
Nondefault routing rules (ndr)
This rule applies to both pattern-based and track-based metal fill.
◦
Maximum density rules (max_density_threshold)
This rule applies only to track-based metal fill. When you enable this
rule, metal fill removal honors the maximum density threshold set by the
signoff.create_metal_fill.max_density_threshold  application option.
For example, to honor nondefault routing rules during fill removal, use the following
command:
fc_shell> signoff_create_metal_fill -mode remove \
   -remove_by_rule {ndr}
See Also
•
Specifying the Layers for Metal Fill Insertion
•
Specifying the Regions for Metal Fill Insertion
Fusion Compiler™ User Guide
W-2024.09-SP3
772

<!-- page 773 -->

Chapter 9: IC Validator In-Design
Inserting Metal Fill With IC Validator In-Design
Feedback
ECO-Aware Removal of Track Based Metal Fill Shapes
To automatically remove track based metal fill shapes that are causing DRC
violations after ECO, use the -remove_by_rule drc_auto  option with the
signoff_create_metal_fill  command. This action removes DRC violating track based
metal fill shapes or vias from design, including any floating connections created due to
removal of DRC violating shape. For example,
fc_shell> signoff_create_metal_fill -remove_by_rule drc_auto
Modifying Metal Fill
In some cases, you might find that you can manually fix a DRC violation by changing the
boundary of metal fill shapes, adding metal fill shapes, or removing metal fill shapes.
•
To change the boundary of a metal fill shape, use the set_attribute  command to
modify its bbox  attribute.
•
To add a metal fill shape in the top-level fill cell, use the create_shape -shape_use 
area_fill  command.
•
To add a metal fill shape in a specific fill cell, use the create_shape -fill_cell 
command.
•
To remove a metal fill shape, use the remove_shapes  command.
You can also modify metal fill shapes in the GUI. To select or modify fill shapes in the GUI,
1. Select “Multiple Levels Active” (
) in the View Settings panel.
2. In the “Hierarchy Settings” panel, set “View level” to a minimum of 2 and select “Fill
Cell” in “Expanding cell types.”
Performing Real Metal Fill Extraction
To enable
metal fil extractionrealreal metal fill extraction,
1. Associate non-emulation TLUPlus files with the timing corners by using the
set_parasitic_parameters  command, as described in the Fusion Compiler  Timing
Analysis User Guide.
2. Enable real metal fill extraction by using the following command:
fc_shell> set_extraction_options \
   -real_metalfill_extraction floating
For more information about performing extraction in the Fusion Compiler  tool, see the
Fusion Compiler  Timing Analysis User Guide.
Fusion Compiler™ User Guide
W-2024.09-SP3
773

<!-- page 774 -->

Chapter 9: IC Validator In-Design
Automatically Fixing Isolated Vias
Feedback
Automatically Fixing Isolated Vias
An isolated via is a via that does not have neighboring vias close enough to meet the
requirements of the technology.
To check for and fix isolated vias,
1. Set up the IC Validator environment as described in Setting Up the IC Validator
Environment.
2. (Optional) Enable distributed processing by using the set_host_options  command,
as described in Enabling IC Validator Multicore Processing.
3. Set the application options for fixing isolated vias.
At a minimum, you must define the maximum distance within which a neighboring via
must exist so that a via is not considered an isolated via. To define this information
for each via layer, set the signoff.fix_isolated_via.isolated_via_max_range 
application option, which has the following syntax:
{ {via_layer1 distance1} ... {via_layern  distancen} }
where the via_layer  argument uses the mask names, such as via1, and the distance
argument is in microns.
For information about the options available for fixing isolated vias, see Setting Options
for Fixing Isolated Vias.
4. Run isolated via checking and fixing by using the signoff_fix_isolated_via 
command as described in Running the signoff_fix_isolated_via Command.
Setting Options for Fixing Isolated Vias
Before you run the signoff_fix_isolated_via  command, configure the run by
setting the application options shown in Table 56. To set the application options, use the
set_app_options  command. To see the current settings, use the report_app_options 
command.
Fusion Compiler™ User Guide
W-2024.09-SP3
774

<!-- page 775 -->

Chapter 9: IC Validator In-Design
Automatically Fixing Isolated Vias
Feedback
Table 56
Application Options for Signoff Isolated Via Fixing
Application option
Default
Description
signoff. 
fix_isolated_via. 
isolated_via_max_range
(required)
N/A
Specifies the distance in microns
within which a neighboring via must
exist on each via layer.
If a neighboring via is not found
within this distance, a via is
considered an isolated via and the
command tries to add a fixing via
within the specified distance.
signoff. 
fix_isolated_via. 
avoid_net_types
{clock pg}
Specifies the types of nets to avoid
when fixing isolated vias. Specify
a list that contains one or more of
the following values: clock, pg, and
none.
signoff. 
fix_isolated_via. 
run_dir
signoff_fix_isolated_via_run
Specifies the run directory, which
contains the files generated by
the signoff_fix_isolated_via 
command.
You can specify either a relative
path, in which case the directory is
created under the current working
directory, or an absolute path.
signoff. 
fix_isolated_via. 
user_defined_options
(none)
Specifies additional options for the
IC Validator command line.
The string that you specify in this
option is added to the command
line used to invoke the IC Validator
tool. The Fusion Compiler  tool does
not perform any checking on the
specified string.
Running the signoff_fix_isolated_via Command
You can use the signoff_fix_isolated_via  command either to check for isolated vias
only, or to check for and fix the isolated vias.
Checking for Isolated Vias
To check for isolated vias without fixing them, run the signoff_fix_isolated_via 
command with the -check_only true  option.
fc_shell> signoff_fix_isolated_via -check_only true
Fusion Compiler™ User Guide
W-2024.09-SP3
775

<!-- page 776 -->

Chapter 9: IC Validator In-Design
Automatically Fixing Isolated Vias
Feedback
When run you run the signoff_fix_isolated_via  command in check-only mode, it
generates a summary report that specifies the number of isolated vias detected on each
via layer.
Checking and Fixing Isolated Vias
By default, the signoff_fix_isolated_via  command both checks for and fixes isolated
vias.
The command performs the following tasks:
1. Checks for isolated vias by using the ranges defined in the
signoff.fix_isolated_via.isolated_via_max_range  application option
2. (Optional) Performs track-based metal fill insertion to insert dummy fill shapes within
the specified range around each detected isolated via
◦
By default, the signoff_fix_isolated_via  command ignores the existing fill data
and performs track-based metal fill insertion to insert the fill shapes to use for fixing
the isolated vias.
The fill shapes are inserted on-track following the design rules defined in the
technology file. Some foundries have additional design rules, which you enable
by setting the appropriate TRACK_FILL_FOUNDARY_name  IC Validator variable. To
set this variable, set the signoff.create_metal_fill.user_defined_options 
application option, as shown in the following example:
fc_shell> set_app_options \
   -name signoff.create_metal_fill.user_defined_options \
   -value {-D TRACK_FILL_FOUNDARY_name}
◦
If you have already performed track-based metal fill insertion, you can use the
existing fill shapes to fix isolated vias by using the -update_track_fill true 
option.
When you use this option, you must use the -track_fill_runset_include_file 
option to specify the parameter file used for the initial track-based metal fill
insertion. This parameter file is named track_fill_params.rh and is located in the run
directory for the initial run. For example, if the run directory for the initial track-based
metal fill insertion run is named init_fill, use the following command to fix isolated
vias using the existing fill shapes:
fc_shell> signoff_fix_isolated_via -update_track_fill true \
   -track_fill_runset_include_file init_fill/track_fill_params.rh
For information about performing track-based metal fill insertion, see Track-Based
Metal Fill Insertion.
Fusion Compiler™ User Guide
W-2024.09-SP3
776

<!-- page 777 -->

Chapter 9: IC Validator In-Design
Automatically Fixing Isolated Vias
Feedback
3. Inserts fixing vias within the specified range by using one of the following methods, in
order of priority:
a. Inserting a via between an existing non-wide net shape and a fill shape
b. Extending the line end of an existing non-wide net shape and inserting a via
between the extension and a fill shape
c. Inserting a via between a wide metal shape and a fill shape
When inserting the fixing vias, the tool considers the routing rules, including double-
patterning rules and nondefault spacing rules, to prevent the introduction of DRC
violations.
Note:
If the block is either very congested or very sparse, the
signoff_fix_isolated_via  command might not be able to fix all isolated
vias.
4. Removes the unused dummy fill shapes
5. (Optional) Saves the updated block to disk
◦
By default, the signoff_fix_isolated_via  command does not save the updated
block to disk. After running the command, you must use the save_block  command
to save the updated block to disk.
◦
To save the block at the end of the signoff_fix_isolated_via  run, use the
-save_design true  option with the signoff_fix_isolated_via  command.
6. Saves the results to disk
The signoff_fix_isolated_via  command generates the following results files:
◦
A summary report
This report specifies the number of isolated vias for each via layer before and after
fixing.
◦
An error data file
By default, the error data generated by the signoff_fix_isolated_via  command
is saved in a file named signoff_fix_isolated_via.err. To specify the name for the
error data file, use the -error_data  option. To report or display the information
in the error data file, use the error browser, as described in the Fusion Compiler
Graphical User Interface User Guide.
Fusion Compiler™ User Guide
W-2024.09-SP3
777
