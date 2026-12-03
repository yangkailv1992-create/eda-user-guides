# 14 RedHawk and RedHawk-SC Fusion


<!-- page 908 -->

Feedback
14
RedHawk and RedHawk-SC Fusion
The RedHawk™ and RedHawk-SC™ power integrity solution is integrated with the
implementation flow through the RedHawk Fusion and RedHawk-SC Fusion interface. You
can use the RedHawk Fusion and RedHawk-SC Fusion feature for rail analysis at different
points in the physical implementation flow after power planning and initial placement are
completed. This enables you to detect potential power network issues before you perform
detail routing and thus significantly reduce the turnaround time of the design cycle.
When placement is complete and the PG mesh is available, use RedHawk Fusion or
RedHawk-SC Fusion to perform voltage drop analysis on the power and ground network
to calculate power consumption and to check for voltage drop violations. You can perform
voltage drop analysis at other stages in the design flow, such as after detail routing.
When chip finishing is complete, use RedHawk Fusion or RedHawk-SC to perform PG
electromigration analysis to check for current density violations.
This chapter describes how to use the RedHawk Fusion or RedHawk-SC Fusion feature
to perform rail analysis in the environment. For a detailed description about the RedHawk
or RedHawk-SC analysis flows and commands, see the RedHawk User Manual  or
RedHawk-SC User Manual.
This chapter includes the following topics:
•
Running Rail Analysis Using RedHawk-SC Fusion
•
An Overview for RedHawk Fusion and RedHawk-SC Fusion
•
Setting Up the Executables
•
Specifying RedHawk and RedHawk-SC Working Directories
•
Preparing Design and Input Data for Rail Analysis
•
Specifying Ideal Voltage Sources as Taps
•
Missing Via and Unconnected Pin Checking
•
Running Rail Analysis with Multiple Rail Scenarios
•
Performing Voltage Drop Analysis
•
Performing PG Electromigration Analysis
Fusion Compiler™ User Guide
W-2024.09-SP3
908

<!-- page 909 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Running Rail Analysis Using RedHawk-SC Fusion
Feedback
•
Performing Minimum Path Resistance Analysis
•
Performing Effective Resistance Analysis
•
Performing Distributed RedHawk Fusion Rail Analysis
•
Voltage Driven Power Switch Cell Sizing
•
Working With Macro Models
•
Performing Signoff Analysis
•
Writing Analysis and Checking Reports
•
Displaying Maps in the GUI
•
Displaying ECO Shapes in the GUI
•
Voltage Hotspot Analysis
•
Querying Attributes
Running Rail Analysis Using RedHawk-SC Fusion
Similar to the RedHawk Fusion capability, RedHawk-SC Fusion supports gate-level rail
analysis and checking capabilities in the Fusion Compiler  environment. To enable the
RedHawk-SC Fusion capability, you need to enable the rail.enable_redhawk_sc 
application option and disable the rail.enable_redhawk  application option at the same
time.
For more information about RedHawk-SC Fusion, see Setting Up the Executables  and
Specifying RedHawk and RedHawk-SC Working Directories.
RedHawk Fusion and RedHawk-SC share the same set of analysis and checking
commands for rail analysis, and the same GUI for examining the analysis results, except
for some limitations. Table 70  compares the analyze_rail  options that are supported in
either or both of RedHawk Fusion and RedHawk-SC Fusion.
Table 70
Comparing Analysis Features Between RedHawk Fusion and RedHawk-SC
Fusion
RedHawk Fusion
RedHawk-SC Fusion
-redhawk_script_file
Supported
Supported
-voltage_drop
Supported
Supported
-switching_activity
Supported
Supported
Fusion Compiler™ User Guide
W-2024.09-SP3
909

<!-- page 910 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Running Rail Analysis Using RedHawk-SC Fusion
Feedback
Table 70
Comparing Analysis Features Between RedHawk Fusion and RedHawk-SC
Fusion  (Continued)
RedHawk Fusion
RedHawk-SC Fusion
-electromigration
Supported
Supported
-power_analysis
Supported
Supported
-result_name
Supported
Supported
-script_only
Supported
Supported
-bg
Supported
Supported
-min_path_resistance
Supported
Supported together with the
-voltage_drop  option only
-effective_resistance
Supported
Supported together with the
-voltage_drop  -option only
-check_missing_via
Supported
Supported together with the
-voltage_drop  option only
Displaying missing via check results
does not honor the IR threshold
setting.
-extra_gsr_option_file
Supported
Not supported
-multiple_script_files
Supported
Not supported
-submit_to_other_machines
Supported
Not supported
Before performing rail analysis using the RedHawk-SC Fusion capability, you must specify
the location of the libraries and the required input files as described in Preparing Design
and Input Data for Rail Analysis. The following two application options are available only in
RedHawk-SC Fusion:
rail.toggle_rate:
Specify toggle rates for different cell types for rail analysis.
For example:
fc_shell> set_app_options -name rail.toggle_rate  \
   -value {clock 2.0 data 0.2 combinational 0.15 \
   sequential 0.15}
Fusion Compiler™ User Guide
W-2024.09-SP3
910

<!-- page 911 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
An Overview for RedHawk Fusion and RedHawk-SC Fusion
Feedback
rail.em_only_tech_file:
Specify the electromigration rule file for performing PG electromigration analysis.
Use this option when the electromigration rule information is defined in a
separate technology file other than the one specified by the rail.tech_file 
application option.
For example,
fc_shell> set_app_options -name rail.em_only_tech_file \
   -value EM_ONLY.rule
An Overview for RedHawk Fusion and RedHawk-SC Fusion
Both RedHawk Fusion and RedHawk-SC Fusion support gate-level rail analysis
capabilities, including static and dynamic rail analysis.  You can use RedHawk Fusion and
RedHawk-SC Fusion to perform the following types of checking and analysis in the Fusion
Compiler  environment:
•
Missing via and unconnected pin shape checking
To check for missing vias or unconnected pin shapes in the design, you first configure
the checking-related settings by using the set_missing_via_check_options 
command, and then perform the check by using the analyze_rail 
-check_missing_via  command.
For more information, see Missing Via and Unconnected Pin Checking.
•
Voltage drop analysis
To perform voltage drop analysis, use the analyze_3d_rail -voltage_drop 
-electromigration  command.
To perform voltage drop analysis, use the analyze_rail -voltage_drop  command or
choose Rail > Analyze Rail and select “Voltage drop analysis” in the GUI.
Set the -voltage_drop  option to static, dynamic, dynamic_vcd, or
dynamic_vectorless  to choose the type of analysis you want to perform.
For more information, see Performing Voltage Drop Analysis.
•
PG electromigration analysis
To perform PG electromigration analysis, use the analyze_rail -electromigration 
command.
For more information, see Performing PG Electromigration Analysis.
Fusion Compiler™ User Guide
W-2024.09-SP3
911

<!-- page 912 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
An Overview for RedHawk Fusion and RedHawk-SC Fusion
Feedback
•
Minimum path resistance analysis
To perform minimum path resistance analysis, use the analyze_rail 
-min_path_resistance  command.
In the RedHawk-SC analysis flow, you must use the -voltage_drop  option together
with the -min_path_resistance  option for minimum path resistance analysis.
For more information, see Performing Minimum Path Resistance Analysis.
Depending on the type of analysis you run, the tool generates visual displays (maps)
of the results that you can view in the Fusion Compiler  GUI, as well as error data that
you can display in the Fusion Compiler  error browser. These maps and error data help
you discover problem areas and determine corrective action without leaving the Fusion
Compiler  environment.
Note:
RedHawk Fusion in the Fusion Compiler  tool does not support RedHawk
signoff analysis features, such as hierarchical analysis or dynamic analysis with
lumped or SPICE packages. For more information, see Preparing Design and
Input Data for Rail Analysis.
By default, RedHawk Fusion analyzes only the current design scenario when
analyzing a multicorner-multimode design. For more information about how to
create and specify a rail scenario for rail analysis, see Running Rail Analysis
with Multiple Rail Scenarios.
Figure 208  shows where you would use these analysis capabilities in a typical design flow.
Figure 208
Using RedHawk Fusion in the Fusion Compiler  Design Flow
Find missing vias
Design planning
place_opt
Initial placement
Static voltage
clock_opt
Static voltage
Filler cell insertion
drop analysis
drop analysis
Power-switch cell insertion
Dynamic voltage
drop analysis
route_opt
PG electromigration
analysis and fixing
Fusion Compiler™ User Guide
W-2024.09-SP3
912

<!-- page 913 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
An Overview for RedHawk Fusion and RedHawk-SC Fusion
Feedback
RedHawk Fusion and RedHawk-SC Fusion Data Flow
The RedHawk/RedHawk-SC Fusion feature allows you to perform rail analysis during
the implementation stage. With the required input files, the Fusion Compiler  tool creates
the RedHawk run script and the Global System Requirements (GSR) configuration
file for invoking the RedHawk tool (or the RedHawk-SC Python script for invoking the
RedHawk-SC tool) to run PG net extraction, power analysis, voltage drop analysis, and
PG electromigration analysis.
When analysis is complete, the Fusion Compiler  tool generates analysis reports and maps
using the results calculated by the RedHawk or RedHawk-SC tool. You can then check
for hotspots graphically in the Fusion Compiler  GUI. Error data and ASCII reports are also
available to check for locations where limits are violated.
Figure 209  illustrates the data flow when using RedHawk Fusion or RedHawk-SC Fusion
to perform rail analysis in the Fusion Compiler  environment.
Fusion Compiler™ User Guide
W-2024.09-SP3
913

<!-- page 914 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
An Overview for RedHawk Fusion and RedHawk-SC Fusion
Feedback
Figure 209
RedHawk Fusion and RedHawk-SC Fusion Data Flow
RedHawk/RedHawk-SC Fusion Analysis Flow
When you have specified the necessary input and design data, you can perform voltage
drop and PG electromigration analyses on the design.
Figure 210  illustrates the steps in a basic static rail analysis flow.
Fusion Compiler™ User Guide
W-2024.09-SP3
914

<!-- page 915 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
An Overview for RedHawk Fusion and RedHawk-SC Fusion
Feedback
Figure 210
Required Steps for a Basic Rail Analysis Using RedHawk and RedHawk-SC
Fusion
Run rail analysis
analyze_rail -voltage_drop
Run PG electromigration analysis
Check current violations
Check rail analysis results
Set application options
set_app_options
Read design data
open_lib, open_block
Specify ideal voltage sources
create_taps
analyze_rail -electromigration
Running RedHawk Fusion Commands in the Background
By default, when you execute the analyze_rail  command to perform rail analysis, the
RedHawk or RedHawk-SC tool is invoked to perform the specified analysis types with the
input data and then load the analysis results back to the rail database when rail analysis is
finished. You cannot run any Fusion Compiler  commands unless the RedHawk Fusion or
RedHawk-SC Fusion process is finished.
To perform layout editing tasks while the tool is running in the background, run the
analyze_rail -bg  command. When analysis is completed, run the open_rail_result 
-back_annotate  command to upload the analysis results to the rail database.
By default, RedHawk or RedHawk-SC loads the analysis results back to the rail database
when analysis is completed. However, when you specify the -bg  option with the
analyze_rail  command, you need to run the open_rail_result -back_annotate 
command to reconstruct rail database and create the new RAIL_DATABASE file from the
latest analysis results.
Fusion Compiler™ User Guide
W-2024.09-SP3
915

<!-- page 916 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Setting Up the Executables
Feedback
Note:
When back-annotating the analysis results from the previous run after moving
nets in the design, the instance-based map reflects the updated instance
location change, but the parasitic map does not.
When opening rail results, the tool does not detect if the result is generated with
or without the -bg  option. The command might not work correctly if you run the
open_rail_result -back_annotate  command to open the rail result that is
generated without the -bg  option, or vice versa.
Reporting and Checking the Status of the Background Process
When the RedHawk or RedHawk-SC Fusion process is finished, the tool issues the
following message:
Info: Running REDHAWK_BINARY in background with log file: LOG_FILE
The LOG_FILE file is saved in the PWD directory.
To check if the background analyze_rail  process is active, use the
report_background_jobs  command.
Setting Up the Executables
To run RedHawk Fusion or RedHawk-SC Fusion features, enable the features and specify
the location of the RedHawk or RedHawk-SC executable by setting the rail.product 
and rail.redhawk_path  application options.
For example,
fc_shell> set_app_options -name rail.product -value redhawk|redhawk_sc
fc_shell> set_app_options -name rail.redhawk_path \
    -value /tools/RedHawk_Linux64e5_V19.0.2p2/bin
You must ensure that the specified executable is compatible with the Fusion Compiler
version that you are using.
See Also
•
Specifying RedHawk and RedHawk-SC Working Directories
Specifying RedHawk and RedHawk-SC Working Directories
During rail analysis, RedHawk/RedHawk-SC Fusion creates a working directory to store
the generated files, including analysis logs, scripts, and various output data. By default,
Fusion Compiler™ User Guide
W-2024.09-SP3
916

<!-- page 917 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Specifying RedHawk and RedHawk-SC Working Directories
Feedback
the RedHawk or RedHakw-SC working directory is named RAIL_DATABASE. To use a
different name for the working directory, use the rail.database  application option.
The following figure shows the data structures:
•
RAIL_CHECKING_DIR: The directory where RedHawk Fusion saves report files on the
missing information during rail analysis.
For example, the tool generates the following report files in the RAIL_CHECKING_DIR
directory when static rail analysis is run:
◦
libcell.apl_current
◦
libcell.apl_cap
◦
libcell.missing_liberty
•
RAIL_DATABASE: The directory where the tool saves and retrieves results and log
files that are generated during power calculation and rail analysis.
This directory contains the following sub-directories:
◦
in-design.redhawk or in-design.redhawk_sc: The directory that contains the
following sub-directory:
design_name.result: The directory where RedHawk or RedHawk-SC saves the
analysis result files.
◦
design_name: The directory where RedHawk or RedHawk-SC writes analysis
results for the Fusion Compiler  tool to retrieve for map display and data query.
For example, running the open_rail_result  command loads the data in this
design_name  directory for displaying maps in the GUI.
Fusion Compiler™ User Guide
W-2024.09-SP3
917

<!-- page 918 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Preparing Design and Input Data for Rail Analysis
Feedback
If you finish the analysis and want to keep the data for later retrieval, you need to save
the existing rail data to another working directory by using the rail.database  application
option before proceeding to another analyze_rail  run.
For example,
fc_shell> set_app_options -name rail.database \
   -value RAIL_DATABASE_STATIC_RUN
Otherwise, the RedHawk/RedHawk-SC tool overwrites the previously generated rail data
with the new data, and issues the following warning message:
Warning: Rail result still open! Will be overwritten!
To avoid the warning message, run the close_rail_result  command to remove all rail
data from memory before proceeding to another analyze_rail  command run.
Preparing Design and Input Data for Rail Analysis
Before analyzing voltage drop and current density violations in a design using the
RedHawk/RedHawk-SC Fusion capability, use the set_app_options  command to specify
the location of the libraries and the required input files.
Table 71  lists the application options for specifying design and input data for running
RedHawk/RedHawk-SC rail analysis within the Fusion Compiler  environment.
Table 71
Application Options for Specifying Design and Input Data
Application Option
Description
rail.lib_files
Specifies the library files in .lib format.
For example,
fc_shell> set_app_options \
     -name rail.lib_files \
     -value {test1.lib test2.lib}
rail.tech_file
Specifies the Apache technology file for performing PG extraction
and PG electromigration analysis.
For example,
fc_shell> set_app_options \
   -name rail.tech_file \
   -value ChipTop.tech
Specifies the dies that are included in detailed analysis.
For example,
fc_shell> set_app_options \
     -name rail.3dic_enable_die\
     -value {DIE1 true DIE2 true ...}
Fusion Compiler™ User Guide
W-2024.09-SP3
918

<!-- page 919 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Preparing Design and Input Data for Rail Analysis
Feedback
Table 71
Application Options for Specifying Design and Input Data  (Continued)
Application Option
Description
Specifies user-defined Instance Power File (IPF) for providing
power to pins.
For example,
fc_shell> set_app_options \
     -name rail.instance_power_file\
     -value {E1 FILE1 DIE2 FILE2 ...}
rail.apl_files
Specifies the Apache APL files, which contain current waveforms
and intrinsic parasitics for performing dynamic rail analysis.
For example,
fc_shell> set_app_options \
   -name rail.apl_files -value \
   {cell.current current \
   cell.cdev cap}
rail.switch_model_files
Specifies the RedHawk switch cell model files for performing
dynamic rail analysis.
For example,
fc_shell> set_app_options \
   -name rail.switch_model_files \
   -value {switch.model}
rail.macro_models
Specifies the macro model files.
For example,
fc_shell> set_app_options \
   -name rail.macro_models \
   -value {gds_cell1 mm_dir1 \
   gds_cell2 mm_dir2}
rail.lef_files
(Optional) Specifies a list of LEF files. When not specified, the
tool generates one using the data in the design library.
rail.def_files
(Optional) Specifies a list of DEF files. When not specified, the
tool generates one using the data in the design library.
rail.pad_files
(Optional) Specifies a list of pad location files. When not
specified, you need to specify the ideal voltage sources by
running the create_taps  command.
rail.sta_file
(Optional) Specifies the static timing file (STA), which contains
the final slew and delay information. When not specified, the tool
generates the static timing window information using the data in
the design library.
rail.spef_files
(Optional) Specifies a list of SPEF files, which contain the
detailed parasitic resistive and capacitive loading data of the
signal nets. When not specified, the Fusion Compiler  tool
generates the SPEF file using the data in the design library.
Fusion Compiler™ User Guide
W-2024.09-SP3
919

<!-- page 920 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Preparing Design and Input Data for Rail Analysis
Feedback
Table 71
Application Options for Specifying Design and Input Data  (Continued)
Application Option
Description
rail.effective_resistance_
instance_file
(Optional) Specifies the instance file, which lists the cell instances
for effective resistance calculation.
rail.generate_file_type
(Optional) Specifies the type of the script file to generate for
RedHawk Fusion or RedHawk-SC Fusion rail analysis. The
available file types are:
• tcl  (default): Generates the file in Tcl format. The default file
name is set_user_input.tcl.
• python: Generates the file in python format. The default file
name is input_files.py. The python script file is supported only
in RedHawk-SC Fusion rail analysis flow.
This application option is required when you run the
RedHawk-SC rail analysis with a customized python script file.
For more information, see Supporting RedHawk-SC Customized
Python Script Files.
Example:
fc_shell> set_app_options \
  -name rail.generate_file_type -value python
rail.generate_file_variab
les
This application option is supported in RedHawk-SC only.
Specifies the preferred user variables when a customized python
script file is used for RedHawk-SC rail analysis. This application
option is required when the script contains non-standard
collateral python variable names. See Supporting RedHawk-SC
Customized Python Script Files  for details.
Supported file types are:
• LEF
• DEF
• SPEF
• TWF
• PLOC
Example:
fc_shell> set_app_options \
   -name rail.generate_file_variables -value \
   {PLOC ploc LEF lef_files DEF def_files \
   SPEF spef_files TWF tw_files}
rail.custom_script_variab
les
Specifies the variable names for all the scenarios in a multiple rail
scenario. Example:
fc_shell> set_app_options -name\
 rail.custom_script_variables \
 -value {create_desgin_view dv DEF test_def_files GPD
 gpd123}
rail.enable_new_rail_scena
rio
(Optional) Enables RedHawk Fusion or RedHawk-SC Fusion
rail analysis with multiple rail scenario. The default is false. See
Running Rail Analysis with Multiple Rail Scenarios  for details.
Fusion Compiler™ User Guide
W-2024.09-SP3
920

<!-- page 921 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Preparing Design and Input Data for Rail Analysis
Feedback
Table 71
Application Options for Specifying Design and Input Data  (Continued)
Application Option
Description
rail.enable_parallel_run_r
ail_scenario
(Optional) Enables distributed RedHawk Fusion or RedHawk SC
Fusion analysis within the analysis flow. The default is true.
rail.scenario_name
(Optional) Specifies the scenario for RedHawk or RedHawk-SC
Fusion rail analysis. The tool honors the specified design
scenario for the IR-driven features in power integrity flow,
such as IR-driven placement, IR-driven concurrent clock and
data optimization, and IR-driven optimizationSee Running Rail
Analysis with Multiple Rail Scenarios  for details..
rail.dump_icc2_results_st
yle -value 2.0
Specifies how to load the results with the new Ansys map style.
Generating Rail Analysis Script Files
You can run the analyze_rail -script_only  command to generate the settings
required for running rail analysis based on the information in the design library without
actually executing the analysis run.
The analyze_rail -script_only  command writes data to the working directory. The
output files that are saved to the directory are
Table 72
Output data when running analyze_rail -script_only
File Name
Description
RedHawk
RedHawk-SC
RedHawk GSR file
Contains configuration
settings for running
RedHawk Fusion rail
analysis
Yes
No
LEF/DEF, SPEF, and
STA files
Generated if you do
not specify these input
files before running
the analyze_rail 
command
Yes
Yes
RedHawk Fusion
run script file
(analyze_rail.tcl)
Includes the commands
that are required for
running rail analysis
Yes
No
RedHawk-SC
Fusion run script file
(analyze_rail.py)
Includes the python
commands that are
required for running rail
analysis
No
Yes
Fusion Compiler™ User Guide
W-2024.09-SP3
921

<!-- page 922 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Preparing Design and Input Data for Rail Analysis
Feedback
Supporting RedHawk-SC Customized Python Script Files
RedHawk-SC Fusion provides application options and commands to read in user-
customized python script files. The tool generates all design collateral (including
DEF, LEF, SPEF, TWF, PLOC, and GPD) from the design library and adds them to
the user-customized python script to run voltage drop analysis in a single iteration of
analyze_rail. The user-customized python script file is supported in rail analysis with
multiple rail scenarios, as well as other IR-driven features, such as IR-driven placement or
IR-driven concurrent clock and data optimization.
To use a customized python script file for RedHawk-SC Fusion rail analysis,
1. Set the following application options for tech file, RedHawk path, and library files:
set_app_options -name rail.tech_file -value $TECH
set_app_options -name rail.redhawk_path -value $RHSC_PATH
set_app_options -name rail.lib_files -value $LIB
2. Set the rail.custom_script_variables  application option to set variable names
for all the rail scenarios in a multi-rail-scenario rail analysis. For single scenario rail
analysis, use the -custom_script_variables  option with the set_rail_scenario 
command. You do not need to set this application option if the customized python script
file uses the same values as in RedHawk-SC Fusion.
Note:
SPEF and GPD files are mutually exclusive.
The set_rail_scenario  command supports electromigration and minimum path
resistance analysis as well. For example:
set_rail_scenario -electromigration -min_path_resistance
The following table shows the default variable names in Fusion Compiler  and
RedHawk-SC for the python script.
DEF File
LEF File
SPEF File
TWF File
GPD File
PLOC File
Default name in
fc_shell
DEF
LEF
SPEF
TWF
GPD
PLOC
Default variable
name in
RedHawk-SC
Fusion
def_files
lef_files
spef_files tw_files
gpd_files
ploc
For example, when the customized python uses a different variable called test_def  for
DEF  which is different from default variable (def_files) in RHSC,
set_app_option -name rail.custom_script_variables -value DEF test_def
Fusion Compiler™ User Guide
W-2024.09-SP3
922

<!-- page 923 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Preparing Design and Input Data for Rail Analysis
Feedback
3. Create and specify rail scenarios for generating the necessary input files to add to the
customized python script.
Run the create_rail_scenario  command to create a rail scenario and associate it
with a design scenario in the current design. You can create multiple rail scenarios and
associate them with the same scenario in the current design.
Then, run the set_rail_scenario -generate_file {LEF | TWF | DEF | SPEF | 
GPD}  command to specify the rail scenario and the type of input files to generate from
the design library.
Note:
The tool automatically generates the PLOC (Pad Location) file, you do not
have to explicitly define it using the set_rail_scenario -generate_file 
command.
4. Use the -pad_files  option with the set_rail_scenario  command to specify the
required pad files for the rail analysis. For example:
set_rail_scenario –pad_files TAPs.ploc
The input file for the pad file needs to be in RedHawk format. For example:
Tap_146 100 200 M6 VDD
Tap_148 120 220 M6 VDD
Note:
The rail.pad_files  application option provides the same functionality, but
the -pad_files  option in set_rail_scenario  command takes priority if
both are specified.
5. Use the -custom_script_file  option with set_rail_scenario  to provide your
customized python file.
Note:
When running rail analysis using multicorner-multimode technology, you
must create rail scenarios using the create_rail_scenario  command
before the set_rail_scenario  command.
The following example creates the T_low and T_high rail scenarios and generates
input files for them:
fc_shell> create_rail_scenario -name T_low \
   -scenario func_cbest
fc_shell> set_rail_scenario -name T_low \
   -generate_file { DEF SPEF|GPD TWF LEF} \
   -custom_script_file ./customized.py
fc_shell> create_rail_scenario -name T_high \
   -scenario func_cbest
Fusion Compiler™ User Guide
W-2024.09-SP3
923

<!-- page 924 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Preparing Design and Input Data for Rail Analysis
Feedback
fc_shell> set_rail_scenario -name T_high \
   -generate_file { DEF SPEF|GPD TWF LEF} \
   -custom_script_file ./customized.py
You can then use the customized.py file for multi-rail-scenario rail analysis or other IR-
driven features, such as IR-driven placement or IR-driven concurrent clock and data
optimization.
Examples
The following example uses a customized python script for multi-rail-scenario rail analysis
on a grid system.
 
 
Specify the below options to enable multi-rail-scenario rail analysis.
 
#Use user-defined test_def_files for DEF variable to match
#with customized python.
set_app_options -name rail.generate_file_variables \
   -value {DEF test_def_files }
 
create_rail_scenario -name func.ss_125c -scenario func.ss_125c
set_rail_scenario -name func.ss_125c -voltage_drop dynamic
 
create_rail_scenario -name func.ff_125c_ -scenario func.ff_125c
set_rail_scenario -name func.ff_125c \
   -generate_file {PLOC DEF SPEF TWF LEF} \
   -custom_script_file ./customized.py
 
set_host_options -target Redhawk -submit_protocol sge \
   -submit_command {qsub -V -notify -b y \
   -cwd -j y -P bnormal -l mfree=16G}
 
analyze_rail -rail_scenario {func.ss_125c func.ff_125c} \
   -submit_to_other_machine
The following example uses a customized python script for multi-rail-scenario rail analysis
on a local machine.
#Required. Specify the below options to enable multi-rail-scenario rail 
 analysis.
set_app_options -list {
            rail.enable_new_rail_scenario true
            rail.enable_parallel_run_rail_scenario true
}
 
#Required. Set the type of the script file to python.
set_app_options -name rail.generate_file_type -value python
 
#Use user-defined test_def_files for DEF variable to match
#with customized python.
Fusion Compiler™ User Guide
W-2024.09-SP3
924

<!-- page 925 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Preparing Design and Input Data for Rail Analysis
Feedback
set_app_options -name rail.generate_file_variables \
   -value {DEF test_def_files }
 
create_rail_scenario -name func.ss_125c -scenario func.ss_125c
set_rail_scenario -name func.ss_125c -voltage_drop dynamic
 
create_rail_scenario -name func.ff_125c_ -scenario func.ff_125c
set_rail_scenario -name func.ff_125c \
   -generate_file {PLOC DEF SPEF TWF LEF} \
   -custom_script_file ./customized.py
 
set_host_options -target Redhawk  -submit_command {local}
 
analyze_rail -rail_scenario {func.ss_125c func.ff_125c}
The following example uses a customized python script for single-scenario rail analysis on
a grid system.
Required. Specify the below options to enable multi-rail-scenario rail 
 analysis.
set_app_options -list {
            rail.enable_new_rail_scenario true
            rail.enable_parallel_run_rail_scenario true
}
 
#Required. Set the type of the script file to python.
set_app_options -name rail.generate_file_type -value python
 
#Use user-defined test_def_files for DEF variable to match
#with customized python.
set_app_options -name rail.generate_file_variables \
   -value {DEF test_def_files }
 
create_rail_scenario -name func.ff_125c_ -scenario func.ff_125c
set_rail_scenario -name func.ff_125c \
   -generate_file {PLOC DEF SPEF TWF LEF} \
   -custom_script_file ./customized.py
 
set_host_options -submit_protocol sge \
   -submit_command {qsub -V -notify -b y \
   -cwd -j y -P bnormal -l mfree=16G}
 
analyze_rail -rail_scenario {func.ff_125c} \
   -submit_to_other_machine
The following example uses a customized python script for IR-driven placement on a grid
system.
Required. Specify the below options to enable multi-rail-scenario rail 
 analysis.
set_app_options -list {
            rail.enable_new_rail_scenario true
            rail.enable_parallel_run_rail_scenario true
Fusion Compiler™ User Guide
W-2024.09-SP3
925

<!-- page 926 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Preparing Design and Input Data for Rail Analysis
Feedback
}
 
#Required. Set the type of the script file to python.
set_app_options -name rail.generate_file_type -value python
 
#Use user-defined test_def_files for DEF variable to match
#with customized python.
set_app_options -name rail.generate_file_variables \
   -value {DEF test_def_files }
 
create_rail_scenario -name func.ss_125c -scenario func.ss_125c
set_rail_scenario -name func.ss_125c -voltage_drop dynamic
 
create_rail_scenario -name func.ff_125c_ -scenario func.ff_125c
set_rail_scenario -name func.ff_125c \
   -generate_file {PLOC DEF SPEF TWF LEF} \
   -custom_script_file ./customized.py
 
set_host_options -submit_protocol sge \
   -submit_command {qsub -V -notify -b y \
   -cwd -j y -P bnormal -l mfree=16G}
# Enable IR-driven placement before running clock_opt -from final_opto
set_app_options -name opt.common.power_integrity -value true
 
clock_opt -from final_opto
The following example uses a customized python script for concurrent clock and data
optimization on a multicorner and multimode design on a grid system.
#Required. Specify the below options to enable MCMM-based optimization.
set_app_options -list {
            rail.enable_new_rail_scenario true
            rail.enable_parallel_run_rail_scenario true
}
set_app_options -name rail.generate_file_type -value python
 
#Use user-defined test_def_files for DEF variable to match
#with customized python
set_app_options -name rail.generate_file_variables \
   -value {DEF test_def_files }
 
create_rail_scenario -name func.ss_125c -scenario func.ss_125c
set_rail_scenario -name func.ss_125c -voltage_drop dynamic
 
create_rail_scenario -name func.ff_125c_ -scenario func.ff_125c
set_rail_scenario -name func.ff_125c \
   -generate_file {PLOC DEF SPEF TWF LEF} \
   -custom_script_file ./customized.py
 
set_host_options -submit_protocol sge \
   -submit_command {qsub -V -notify -b y -cwd -j y \
   -P bnormal -l mfree=16G}
Fusion Compiler™ User Guide
W-2024.09-SP3
926

<!-- page 927 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Specifying Ideal Voltage Sources as Taps
Feedback
# Enable IR-driven CCD analysis before running route_opt
set_app_options -name opt.common.power_integrity -value true
route_opt
See Also
•
Specifying RedHawk and RedHawk-SC Working Directories
Specifying Ideal Voltage Sources as Taps
Taps are used to model the external voltage source environment in which the device under
analysis operates; they are not part of the design itself, but can be thought of as virtual
models of voltage sources. The locations of the ideal voltage sources and the ideal power
supplies in the design are required to achieve accurate rail analysis results.
To create a tap, use the create_taps  command. You can create multiple taps by running
multiple create_taps  commands.
To specify a name for the created tap, use the -name  option. If the specified name is
already present in the design, the tool issues a warning message, and replaces the
original tap with the new one. When you create multiple taps by a single invocation of the
create_taps  command, all of the created taps are named by using the tap_name_NNN
naming convention, where NNN is a unique integer identifier and tap_name  is the string
argument to the -name  option.
You can create taps in any of the following ways:
•
Treating top-level PG pins as taps
Use the -top_pg  option when the block does not have physical pad or bump
information available.
Use the -supply_net  option to explicitly associate a tap to the supply (either power
or ground) net connected to the object from which the tap was defined. To implicitly
associate a tap with the supply net, run the create_taps  command without the
-supply_net  option.
The following example creates taps for all the top-level supply pins.
fc_shell> create_taps -supply_net VDD -top_pg
•
Creating taps at absolute coordinates
Use the -layer  and -point  options to create taps at the specified coordinates. If
there is no supply net, supply pin, or via shape at the specified location, which means
there is no conductive path to the supply network, the tap has no effect on rail analysis
despite being present.
Fusion Compiler™ User Guide
W-2024.09-SP3
927

<!-- page 928 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Specifying Ideal Voltage Sources as Taps
Feedback
If you define a tap in a location where a tap already exists, the tool issues a warning
message and replaces the original tap with the new one.
You must specify the supply net with which this tap is associated by using the
-supply_net option.
Note:
When you use the -point  option with the -of_objects  option, the location
is relative to the origin of the specified object. Otherwise, it is relative to the
origin of the current top-level block.
The following example creates a tap using absolute coordinates. The command checks
whether the coordinate location touches any layout shape.
fc_shell> create_taps -supply_net VDD \
   -layer 3 -point {100.0 200.0}
Warning: Tap point (100.0, 200.0) on layer 3 for net VDD does not
touch any polygon (RAIL-305)
•
Using existing instances as taps
To create taps on specified objects, use the create_taps -of_objects  command.
Each item in the object list can be a cell or a library cell, or a collection of cells and
library cells. By default, the tool creates the taps on the power and ground pins of the
objects. If you specify the -point  option, the tool creates the taps at the specified
physical location relative to the origin of each object.
Use existing instances for creating taps when analyzing a top-level design where pad
cells are instantiated physically.
Use the -supply_net  option to explicitly associate a tap to the supply (either power
or ground) net connected to the object from which the tap was defined. To implicitly
associate a tap with the supply net, run the create_taps  command without the
-supply_net  option.
The following example creates taps for each instance of the some_pad_cell library cell.
The tool creates one tap per instance on the metal1 layer at a location of {30.4 16.3}
relative to the origin of the cell instance.
fc_shell> create_taps -of_objects [get_lib_cell */some_pad_cell]\
   -layer metal1 -point {30.4 16.3}
The following example creates taps on all power and ground pins of all cell instances
that match the *power_pad_cell* pattern.
fc_shell> create_taps -of_objects [get_cells -hier \
   *power_pad_cell*]
•
Importing a tap file
Fusion Compiler™ User Guide
W-2024.09-SP3
928

<!-- page 929 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Specifying Ideal Voltage Sources as Taps
Feedback
If you are working with a block that does not yet have pins defined, or if the location or
design of the pad cells is not finalized, you can define tap locations, layer numbers, and
supply nets in an ASCII file and then import it into the tool by using the create_taps 
-import  command.
The supported tap file format is as follows:
net_name layer_number [X-coord Y-coord]
Lines starting with semicolon (;) or pound (#) symbols are treated as comments. The x-
coordinate and y-coordinate values are specified in microns.
For example,
fc_shell> exec cat tap_file
   VDD 3 500.000 500.000
   VSS 5 500.000 500.000
fc_shell> create_taps -import tap_file
•
Creating taps with packages
A simple package RLC (resistance-inductance-capacitance) model provides a fixed
set of electrical characteristics assigned to all power and ground pads. To use simple
package RLC models for rail analysis, you need to specify the pad location file which
defines the simple RLC model by using rail.pad_files  application option.
For a detailed description about simple package RLC models, see the related section
in the RedHawk User Manual.
Note:
Before creating taps with simple package RLC models, you
must enable the RedHawk signoff license key using the
rail.allow_redhawk_license_checkout  application option.
Validating the Taps and Finding Invalid Taps
When creating taps, by default the create_taps  command verifies that the created taps
are inserted in valid locations. The tool issues a warning message if the tap does not touch
any layout shape. To place taps outside a shape without issuing a warning message,
disable the checking by using the -nocheck  option.
The following command creates a tap with the -nocheck  option enabled. No warning
message is issued.
fc_shell> create_taps -supply_net VDD -layer 3 \
   -point {100.0 200.0} -nocheck
Fusion Compiler™ User Guide
W-2024.09-SP3
929

<!-- page 930 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Specifying Ideal Voltage Sources as Taps
Feedback
Tap Attributes
During validation checking, the tool marks each inserted tap object with the
is_valid_location  attribute to indicate its validity. When validation checking is enabled,
the attribute value is true  for the valid taps and false  for the invalid taps. When the
-nocheck  option is used, the attribute value is unknown  for all taps.
The tool updates the tap attributes in subsequent voltage drop and minimum path
resistance analyses. Each tap belonging to the PG nets is checked against the extracted
shape. When the analysis is complete, the tool updates the tap validity status based on
the rail analysis results.
The following example first lists the attributes of tap objects that are added to the block in
this command run, and then checks if the Tap_1437 tap passes the validation checking.
fc_shell> list_attributes -application -class tap
...
Properties:
    A - Application-defined
    U - User-defined
    I - Importable from design/library (for user-defined)
    S - Settable
    B - Subscripted
 
Attribute Name            Object     Type       Properties  Constraints
-------------------------------------------------------------------------
-------
context                   tap        string     A           integrity, 
 rail,
                                                            session
full_name                 tap        string     A
is_valid_location         tap        boolean    A
layer_name                tap        string     A
layer_number              tap        int        A
net                       tap        string     A
object_class              tap        string     A
parasitics                tap        string     A
position                  tap        coord      A
static_current            tap        double     A
type                      tap        string     A          
 absolute_coord,
auto_pg, cell_coord, cell_pg, lib_cell_coord, lib_cell_pg, signal, 
 terminal,
top_pg
fc_shell> get_attribute [get_taps Tap_1437] is_valid_location
true
Finding Invalid Taps
To find taps that fail the validity checking, use the get_taps  command to report the taps
that have is_valid_location  attribute set to false.
Fusion Compiler™ User Guide
W-2024.09-SP3
930

<!-- page 931 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Specifying Ideal Voltage Sources as Taps
Feedback
For example,
fc_shell> get_attribute [ get_taps Tap_1437 ] is_valid_location
false
Finding Substitute Locations for Invalid Taps
If the specified location for a tap is invalid, use the -snap_distance  option of the
create_taps  command to find a substitute location for the tap. The command searches
the nearby layout shapes within the specified snap distance both horizontally and vertically
on the same layer as defined by the -layer  option. The tap is reinserted at the corner of a
valid shape which is within the minimum distance to the specified location.
Note:
You can search for a substitute location only for the invalid taps that are
specified by the -point  and -layer  options. For example,
fc_shell> create_taps -point {50,50} -layer {M1} \
   -snap_distance 100
Snap tap point from original location (50.000, 50.000) to new 
 location (90.000, 65.910)
As shown in Figure 211, the specified tap location does not touch any layout shape. The
red rectangle is the shape closest to the specified location and its lower-right corner has
the minimum distance among all the other rectangles. The tool reinserts the tap at the
lower-right corner of the red rectangle.
Figure 211
Finding a Substitute Location for an Invalid Tap
Original {x,y}
100
100
100
100
Snapped tap
Fusion Compiler™ User Guide
W-2024.09-SP3
931

<!-- page 932 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Missing Via and Unconnected Pin Checking
Feedback
Removing Taps
To remove taps that were previously created using the create_taps  command, use
the remove_taps  command. To remove specific taps, use the -filter  option with the
get_taps  command. The following example removes all the supply pin taps that are of the
type top_pg:
fc_shell> remove_taps [get_taps -filter type==top_pg]
To remove all the taps in the block, run the following command:
fc_shell> remove_taps
Missing Via and Unconnected Pin Checking
Note:
Missing via and unconnected pin checking is supported in both RedHawk
Fusion and RedHawk-SC Fusion analysis flows.
Before you check for missing vias and unconnected pins, make sure you have the
required input files as described in Preparing Design and Input Data for Rail Analysis.
Check for missing vias or unconnected pins in the block during voltage drop analysis or
in a separate run. For example, you can perform the checking after completing the power
structure and before running the place_opt  command. This allows you to find power
network errors in the design before rail analysis.
By default, RedHawk/RedHawk-SC Fusion detects the following types of power network
errors:
•
Unconnected pin shapes: Pin shapes that are not contiguously and physically
connected to an ideal voltage source.
•
Missing vias: If two overlapping metal shapes do not contain a via within their
overlapping area, it is considered a potential missing via error.
To check for and fix missing vias or unconnected pins,
1. Define configuration options by using the set_missing_via_check_options 
command, as described in Setting Checking Options.
2. Save the block by using the save_block  command.
3. Perform the checking by using the analyze_rail -check_missing_via  command,
as described in Checking Missing Vias and Unconnected Pins. In the RedHawk-SC
Fusion flow, you must specify the -check_missing_via  option together with the
-voltage_drop  option.
Fusion Compiler™ User Guide
W-2024.09-SP3
932

<!-- page 933 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Missing Via and Unconnected Pin Checking
Feedback
4. Examine the checking results by opening the generated error files in the error browser
or writing the checking results to an output file, as described in Viewing Error Data  and
Writing Analysis and Checking Reports.
5. Insert PG vias to fix the reported missing vias, as described in Fixing Missing Vias.
Setting Checking Options
Before checking for missing vias or unconnected pins in the design, use the
set_missing_via_check_options  command to specify the necessary options.
To check or remove the option settings, use the report_missing_via_check_options  or
remove_missing_via_check_options  command, respectively.
Table 73  lists the commonly used options for the set_missing_via_check_options 
command. For a detailed description about each option, see the man page.
Table 73
Commonly Used Options for the set_missing_via_check_options Command
Option
Description
-redhawk_script_file
Uses an existing RedHawk script file for the missing via check.
-exclude_stack_via
Excludes stacked vias from the missing via check. By default, the
tool includes stacked vias during analysis.
-check_valid_vias
Reports if the metal overlap can accommodate a valid via model.
-exclude_cell /
-exclude_instance
Excludes the area covered by all instances of the specified cell, or
by a list of cell instances from the missing via check. By default, the
tool performs checking at the full-chip level.
-exclude_regions
Specifies rectangular regions to exclude from the missing via check.
-sort_by_hot_inst
Sorts missing vias by voltage drop values. By default, the tool sorts
by the average delta voltage between defined layers.
-threshold
Sets a voltage threshold that triggers a missing via check. Set the
option to -1 to disable voltage check filtering. The default is 1 V. This
option is valid only when the checking is run during voltage drop
analysis.
-min_width
Ignores segments smaller than the specified width.
-pitch
Specifies the pitch for missing vias on parallel wires crossing or
touching GDSII blocks.
Fusion Compiler™ User Guide
W-2024.09-SP3
933

<!-- page 934 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Missing Via and Unconnected Pin Checking
Feedback
Table 73
Commonly Used Options for the set_missing_via_check_options Command
(Continued)
Option
Description
-gds
Flags missing vias that are inside the GDSII block region and are in
routes across the GDSII blocks. By default, the missing via check
ignores items that are inside or overlap a block that has been
processed by the GDS2DEF or GDSMMX utility.
-ignore_inter_met,
-toplayer, -bottomlayer
Ignores wires on all layers between the specified top and bottom
layers.
Checking Missing Vias and Unconnected Pins
Use the analyze_rail  -check_missing_via  command to check for missing
vias and unconnected pins in the block based on the settings specified by the
set_missing_via_check_options  command.
Use the -voltage_drop  option if you want to run missing via and unconnected pin
checks together with voltage drop analysis. The tool then reports all missing vias
found in the geometry with voltage values in the missing via report. To set a voltage
threshold across layers for filtering the report, use the -threshold  option of the
set_missing_via_check_options  command. You can set multiple threshold values in a
missing via check.
Note:
In the RedHawk-SC Fusion flow, you must specify the -check_missing_via 
option together with the -voltage_drop  option.
In cases you want to report missing vias with and without setting a voltage threshold in
one analyze_rail  run, first set the desired threshold value (for example, 0.001) and then
reset the value to -1. Setting -threshold  option to -1 disables voltage checking.
When the missing via check is completed, open the generated error data to examine the
errors in the error browser. For details, see Viewing Error Data.
Example 48
fc_shell> set_missing_via_check_options -exclude_stack_via \
   -threshold 0.0001
fc_shell> analyze_rail -voltage_drop static -check_missing_via \
   -nets {VDD VSS}
The above example sets the threshold value to 0.0001 and compares voltages across
two ends of a via, excluding stack vias. It then runs the missing via check during static rail
analysis.
Fusion Compiler™ User Guide
W-2024.09-SP3
934

<!-- page 935 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Missing Via and Unconnected Pin Checking
Feedback
The RedHawk script file includes the following commands:
perform extraction -power -ground
perform analysis -static
mesh vias -report_missing -exclude_stack_via -threshold 0.0001 \
  -o apache.missingVias1
Example 49
fc_shell> set_missing_via_check_options -exclude_stack_via \
   -threshold -1
fc_shell> analyze_rail -voltage_drop -check_missing_via \
   -nets {VDD VSS}
The above example sets the threshold value to -1 to disable the voltage checking, and
runs the missing via check.
The RedHawk script file includes the following commands:
perform extraction -power -ground
mesh vias -report_missing -exclude_stack_via -threshold -1 \
 -o apache.missingVias1.nothreshold
Example 50
fc_shell> set_missing_via_check_options -exclude_stack_via \
   -threshold 0.001
fc_shell> set_missing_via_check_options -exclude_stack_via \
   -threshold 0.002
fc_shell> set_missing_via_check_options -exclude_stack_via \
   -threshold -1
fc_shell> analyze_rail -voltage_drop static -check_missing_via \
   -nets {VDD VSS}
fc_shell> report_rail_result -type missing_vias -supply_nets \
   {VDD VSS} rpt.missing_vias
  Information: writing rpt.missing_vias.no_threshold done
  Information: writing rpt.missing_vias done
In the above example, three different threshold values are set for a missing via check.
The tool generates two missing via reports: rpt.missing_vias.no_threshold includes all
missing vias found in the geometry, while rpt.missing_vias includes the vias whose voltage
difference across two ends is less than 0.001 and 0.002.
Viewing Error Data
RedHawk or RedHawk-SC  Fusion saves the checking error data file, named
missing_via.supplyNetName.err, in the working directory. The tool generates one error
data file for each supply net. Before you quit the current session, be sure to save the block
to keep the generated error data in the block.
Fusion Compiler™ User Guide
W-2024.09-SP3
935

<!-- page 936 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Missing Via and Unconnected Pin Checking
Feedback
To open an error data file in the error browser, choose File > Open ... from the Error
Browser dialog box, and then select the error data file to open in the Open Error Data
dialog box (see Figure 212).
For more information about the error browser, see “Using the Error Browser” in the Fusion
Compiler  Graphical User Interface User Guide.
Figure 212
Opening Error Data from the Error Browser
See Also
•
Specifying RedHawk and RedHawk-SC Working Directories
Fixing Missing Vias
To fix the missing vias by inserting PG vias based on the specified DRC error objects
written by the analyze_rail  command, use the fix_pg_missing_vias  command.
When the tool inserts a PG via for a missing via error object, it sets the status of the error
object to fixed  in the error browser (see Figure 213). This allows you to quickly check if
all the missing vias are fixed.
Fusion Compiler™ User Guide
W-2024.09-SP3
936

<!-- page 937 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Running Rail Analysis with Multiple Rail Scenarios
Feedback
Figure 213
Error Status After Inserting PG Vias for Missing Vias
The tool marks the error object as fixed
The following example inserts PG vias for all error objects of the VDD nets reported by the
analyze_rail -check_missing_via  command:
fc_shell> set errdm [open_drc_error_data rail_miss_via.VDD.err]
fc_shell> set errs [get_drc_errors -error_data $errdm]
fc_shell> fix_pg_missing_vias -error_data $errdm $errs
Running Rail Analysis with Multiple Rail Scenarios
To control scenarios for RedHawk Fusion or RedHawk-SC Fusion rail analysis:
•
Use the rail.scenario_name  application option to specify a different design scenario
for rail analysis.
For details, see Specifying a Design Scenario for Rail Analysis.
Fusion Compiler™ User Guide
W-2024.09-SP3
937

<!-- page 938 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Running Rail Analysis with Multiple Rail Scenarios
Feedback
•
You can create rail scenarios and associate them with a design scenario in the
current design. This allows you to identify possible power integrity issues by running
optimization and rail analysis on one or more rail scenarios.
For details, see Creating and Specifying Rail Scenarios for Rail Analysis.
Specifying a Design Scenario for Rail Analysis
By default, RedHawk or RedHawk-SC Fusion analyzes only the current design scenario
for a multicorner-multimode design. To specify a different design scenario for rail analysis,
use the rail.scenario_name  application option. The tool honors the specified design
scenario for the IR-driven features in power integrity flow, such as IR-driven placement, IR-
driven concurrent clock and data optimization, and IR-driven optimization.​
Here is a script example:
open_lib 
open_block 
 
set_app_option -name rail.technology -value 7 
set_app_options -name rail.tech_file -value  ./Apache.tech 
set_app_options -name rail.lib_files -value {\ 
   A.lib \ 
   B.lib } 
set_app_options -name rail.switch_model_files -value 
 {./switch_cells.txt } 
source ./test_taps.tcl 
 
current_scenario func_max
set_app_options -name rail.scenario_name -value func_typ
 
analyze_rail -voltage_drop
Creating and Specifying Rail Scenarios for Rail Analysis
You can create multiple rail scenarios and associate them with a design scenario in the
current design. The created rail scenarios are saved in the design library.
To run rail analysis on multiple rail scenarios:
1. Specify the following application options to enable multi-rail-scenario rail analysis:
fc_shell> set_app_options -list {
    rail.enable_new_rail_scenario true
    rail.enable_parallel_run_rail_scenario true
}
Fusion Compiler™ User Guide
W-2024.09-SP3
938

<!-- page 939 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Running Rail Analysis with Multiple Rail Scenarios
Feedback
2. Run the set_scenario_status -ir_drop  command to enable rail analysis for the
specified design scenario.
fc_shell> set_scenario_status func_cbest -ir_drop true
3. Create a rail scenario and associate it with an existing design scenario. Specify rail
attributes for the created rail scenario with the set_rail_scenario  command. You can
create multiple rail scenarios for different purposes and associate them with an existing
design scenario.
fc_shell> create_rail_scenario -name T_low \
   -scenario func_cbest
fc_shell> set_rail_scenario -name T_low \
   -voltage_drop dynamic -extra_gsr_option_file extra.gsr \
   -nets {VDD VSS}
fc_shell> create_rail_scenario -name T_high \
   -scenario func_cbest
fc_shell> set_rail_scenario -name T_high \
   -voltage_drop dynamic -extra_gsr_option_file extra2.gsr \
   -nets {VDD VSS}
To create Timing Window file (TWF) and Instance Power file (IPF), use the
-twf_generation  and -ipf_generation  options respectively, with the
set_rail_scenario  command. The values for these commands are icc2  and pt.
Use icc2  to create the files using the IC Compiler II tool. Use pt  as the input value to
create the files using pt_shell  and PrimePower.
During IPF generation using PrimePower tool, you can use a PrimePower script file to
identify the valid commands in the script and write them out in the post_script_file.
This option can only be used along with the -ipf_generation <pt>  option.
4. Specify the multicore processing setting with the set_host_options  command. For
example, to run rail analysis on a local host, use the following command:
fc_shell> set_host_options -submit_command {local}
To run analysis on a grid system, use the following command:
fc_shell> set_host_options -submit_protocol sge \
   -submit_command {qsub -V -b y -cwd -P bnormal -l mfree=16G}
5. Run rail analysis with the analyze_rail  command.
fc_shell> analyze_rail -rail_scenario {T_high T_low} \
   -submit_to_other_machines
Note:
To use the multi-rail-scenario rail analysis capability for IR-driven placement or
IR-driven concurrent clock and data optimization, you must set the following
Fusion Compiler™ User Guide
W-2024.09-SP3
939

<!-- page 940 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Running Rail Analysis with Multiple Rail Scenarios
Feedback
application option before the clock_opt -from final_opto  or route_opt 
command:
fc_shell> set_app_options \
   -name opt.common.power_integrity -value true
For more information about power integrity analysis, see the Enabling the
Power Integrity Features  section.
Examples
The following example runs rail analysis on multiple rail scenarios.
# Specify options for multi-rail-scenario rail analysis
set_app_options -list {
    rail.enable_new_rail_scenario true
    rail.enable_parallel_run_rail_scenario true
}
 
set_host_options -submit_protocol sge \
    -submit_command {qsub -V -notify -b y -cwd -j y \
    -P bnormal -l mfree=16G}
 
# Custom RedHawk-SC Fusion python script to specify user-defined
# toggle rate for scenario T_custom
create_rail_scenario -name T_custom -scenario func_cbest
set_rail_scenario -name T_custom -custom_script_file custom_sc.py
 
# Default RedHawk-SC Fusion toggle rate for scenario T_def
create_rail_scenario -name T_def -scenario func_cbest
set_rail_scenario -name T_def -voltage_drop dynamic -nets {VDD VSS}
 
# Run RedHawk-SC Fusion rail analysis on the specified rail scenario
analyze_rail -rail_scenario {T_custom T_def} -submit_to_other_machines
 
# (Optional) Open and examine the generated rail results
open_rail_result {T_custom T_def}
The following example runs multi-rail-scenario rail analysis in the power integrity flow.
## Specify RedHawk/RedHawk-SC based options 
set_app_options -name rail.enable_redhawk -value true 
set_app_options -name rail.enable_redhawk_sc -value false 
set_app_options -name rail.redhawk_path -value /test/bin 
set_app_options -name rail.tech_file -value design_data/tech/rh.tech 
set_app_options -name rail.lib_files -value { 
inputs/test/CCSP_test.lib 
} 
set_host_options -submit_protocol sge -submit_command {qsub -V \
   -notify -b y -cwd -j y -P bnormal -l mfree=16G} 
 
## Specify options for running optimization  on multiple rail scenarios
set_app_options -list { 
Fusion Compiler™ User Guide
W-2024.09-SP3
940

<!-- page 941 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Voltage Drop Analysis
Feedback
    rail.enable_new_rail_scenario true 
    rail.enable_parallel_run_rail_scenario true 
} 
## Enable IR drop flag for a given scenario 
set_scenario_status [current_scenario] -ir_drop true 
## Create a rail scenario and specify associated options 
create_rail_scenario -name T_low -scenario func_cbest 
set_rail_scenario -name T_low -voltage_drop dynamic \
   -extra_gsr_option_file extra.gsr -nets {VDD VSS} 
 
create_rail_scenario -name T_high -scenario func_cbest 
set_rail_scenario -name T_high -voltage_drop dynamic \
   -extra_gsr_option_file extra2.gsr -nets {VDD VSS} 
 
## Enable power integrity flow 
set_app_options -name opt.common.power_integrity -value true 
Performing Voltage Drop Analysis
Note:
Before running the analyze_rail  command to calculate voltage drops and
current violations, ensure you have provided the input files required by each
analysis mode.
For more information about preparing input files, see Preparing Design and
Input Data for Rail Analysis.
Voltage drop analysis is supported in both RedHawk Fusion and RedHawk-SC
Fusion analysis flows.
To invoke the RedHawk/RedHawk-SC tool for calculating voltage drops of the specified
power and ground networks, use the analyze_rail  command with the following options:
•
Use the -voltage_drop  option to specify the analysis mode.
◦
static: Performs static voltage drop analysis.
◦
dynamic: Performs dynamic voltage drop analysis.
◦
dynamic_vectorless: Performs dynamic voltage drop analysis without Verilog
Change Dump (VCD) inputs.
◦
dynamic_vcd: Performs dynamic voltage drop analysis with VCD inputs. When
enabled, use the -switching_activity  option to specify a switching activity file.
•
Use the -nets  option to specify the power and ground supply nets to analyze. The
tool considers all the switched or internal power nets of the specified power nets in the
analysis. You do not need to explicitly specify the internal power nets.
Fusion Compiler™ User Guide
W-2024.09-SP3
941

<!-- page 942 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Voltage Drop Analysis
Feedback
•
(Optional) Use the -switching_activity  option to specify a switching activity file.
The supported file formats are: VCD, SAIF, and ICC_ACTIVITY. When not specified, by
default the tool uses the toggle rate for rail analysis.
Note:
If you are using the dynamic vector-free mode, you do not need to provide
switching activity information.
To specify a switching activity file, use the -switching_activity  option by using the
following syntax:
-switching_activity {type file_name  [strip_path] [start_time
   end_time]}
◦
VCD: Specifies a VCD file that is generated from a gate-level simulation. By default,
rail analysis reads and uses all time values in the VCD file.
To specify the time window to read from the VCD file, use the optional start_time
and end_time  arguments with the -switching_activity  option. When specified,
the tool reads all time values from the VCD file, but uses only the specified time
window for rail analysis.
◦
SAIF: Specifies one or more SAIF files generated from a gate-level simulation.
◦
icc_activity: Runs the Fusion Compiler  write_saif  command to generate
a SAIF file that contains the user-annotated and simulated switching activity
(including state-dependent and path-dependent information) for the complete
design without running the propagation engine.
The strip_path  argument removes the specified string from the beginning of the object
names. Using this option modifies the object names in the VCD or SAIF file to make
them compatible with the object names in the block. The strip_path  argument is case-
sensitive.
•
(Optional)Use the -generate_file  option to generate the Timing Window File (TWF)
and the Instance Power File (IPF) files, which are necessary input collateral for the
RedHawk fusion flow. The file extensions are .sta  and .pwr  respectively. By default,
these two files are generated by the IC Compiler II tool.
You can also opt to generate the TWF and IPF files using either the IC Compiler II tool
or the PrimePower tool.
◦
To generate the TWF file, use the -twf_generation <icc2 | pt>  option. If
you provide, icc2  as the value of this option, the TWF file is generated by the IC
Compiler II tool. If you provide pt  as the value, the TWF file is generated by the
PrimePower tool via pt_shell.
Fusion Compiler™ User Guide
W-2024.09-SP3
942

<!-- page 943 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Voltage Drop Analysis
Feedback
◦
To generate the IPF file, use the -ipf_generation <icc2 | pt>  option. You can
provide icc2  or pt  as the value to generate the IPF file using the IC Compiler II tool
or the PrimePower tool respectively.
Note:
You can use the -twf_generation  and -ipf_generation  options
independent of each other. If you do not specify either of these options,
the RedHawk tool honors the default icc2  option.
•
(Optional) Use the -primepower_script_file  option to pass a script file for
PrimePower and the tool identifies valid commands in the script and writes them out in
thepost_script_file.
Note:
This option is only for the in-design PrimePower flow, and thus works only
with the -ipf_generation pt option.
For example,
analyze_rail -voltage_drop {VDD VSS} -ipf_generation pt 
 -primepower_script_file <script_file> 
•
(Optional) By default, the analyze_rail  command automatically generates a GSR
file for running RedHawk rail analysis. To specify an external GSR file to append to the
GSR file generated in the current run, use the -extra_gsr_option_file  option.
•
(Optional) Use the -redhawk_script_file  option to specify an existing RedHawk
script file generated in an earlier analyze_rail  run.
When using an existing script file for rail analysis, the tool honors the settings in
this file and ignores all other currently enabled options. For example, if you run the
analyze_rail -voltage_drop static  -redhawk_script_file myscript.tcl 
command, the tool ignores the -voltage_drop  option setting.
When the -redhawk_script_file  option is not specified, you must specify the nets to
analyze by using the -nets  option.
The following example performs static voltage drop analysis on the VDD and VSS nets
with the optional settings defined in a GSR configuration file.
fc_shell> analyze_rail -voltage_drop static -nets {VDD VSS} \
   -extra_gsr_option_file add_opt.gsr
Viewing Voltage Drop Analysis Results
When analysis is complete, the tool saves the analysis results and logs in the working
directory. For more information about the working directories, see Specifying RedHawk
and RedHawk-SC Working Directories.
Fusion Compiler™ User Guide
W-2024.09-SP3
943

<!-- page 944 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Voltage Drop Analysis
Feedback
The analyze_rail  command generates the following files to invoke the RedHawk tool for
running rail analysis:
•
The RedHawk run script (analyze_rail.tcl)
•
The RedHawk GSR configuration file (*.gsr)
The analyze_rail  command generates the following file to invoke the RedHawk-SC tool
for running rail analysis:
•
The RedHawk-SC Python script (analyze_rail.py)
The RedHawk or RedHawk-SC tool generates the following files in the in-
design.redhawk/design_name.result (or in-design.redhawk_sc/design_name.result in
RedHawk-SC flow) directory when rail analysis is complete:
•
The RedHawk analysis log (analyze_rail.log.*)
•
Timing window file (*.sta)
•
Signal SPEF files (*.spef)
•
DEF/LEF files (*.def, *.lef) for the full-chip analysis
When voltage drop analysis is complete, the tool saves the analysis results (*.result) in
the design_name  directory under the working directory. The rail analysis results are used
to display maps and query attributes to determine the problem areas with large voltage
drops.
•
To reload the rail results for displaying maps in the GUI, use the open_rail_result 
command.
For example,
fc_shell> open_rail_result
REDHAWK_RESULT
For more information about displaying maps, see Displaying Maps in GUI.
•
To write out the rail analysis results, use the report_rail_result  command. You
must specify the result type with the -type  option. For example, to write out the voltage
drop values for the current block, set the -type  option with the voltage_drop_or_rise
argument.
For more information, see Writing Analysis and Checking Reports.
•
To query the results stored in the current rail results cache, use the get_attribute 
commands.
For more information, see Querying Attributes.
Fusion Compiler™ User Guide
W-2024.09-SP3
944

<!-- page 945 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Voltage Drop Analysis
Feedback
Note:
RedHawk Fusion does not support results that are generated by the RedHawk
tool outside of the Fusion Compiler  environment. The RedHawk dump 
icc2_result  command works only within the Fusion Compiler  session.
Performing Sigma Analysis
Sigma Technology revolutionizes Dynamic Voltage Drop (DVD) Analysis by enabling early
detection and resolution of design weaknesses, even with preliminary and noisy data such
as non-final placement or incomplete static timing analysis (STA). It minimizes late-stage
engineering change orders (ECOs), reduces design effort, and ensures higher-quality,
robust, and efficient integrated circuits.
Sigma Technology integrates seamlessly with add-ons like Sigma Placement Directives
(SigmaPD) and Sigma Analysis View (SigmaAV), fundamentally transforming PG analysis.
Note:
Cells impacted by IR-drop are termed victims, while the cells causing the power
draw are termed aggressors.
•
SigmaDvD: Computes local noise from the simultaneous switching of nearby cells,
along with the self-drop caused by the victim cell itself. It does not replace transient
simulation but identifies design-related issues that leads to a large number of DVD
failures.
•
SigmaPD: Extends the analysis of SigmaDvD by incorporating spacing rule
recommendations to mitigate IR-drop. These rules ensure proper spacing between
components, improving the power delivery network and reducing resistance-related
voltage drops.
•
SigmaAV: Directly correlates with IR-drop by identifying areas in the design where
average voltage levels are significantly impacted. It highlights critical regions that
require targeted mitigation, enabling to address IR-drop issues more effectively by
focusing on the most affected areas.
Note:
Simultaneous analysis of the following are not supported:
•
Sigma rail scenarios and non-sigma rail scenarios.
•
Different sigma rail scenarios.
Fusion Compiler™ User Guide
W-2024.09-SP3
945

<!-- page 946 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Voltage Drop Analysis
Feedback
The following are the necessary steps to perform voltage drop rail analysis:
•
To perform voltage drop rail analysis, you can use the analyze_rail  command with
the following options:
Note:
Sigma flow cannot support the input files generated by the
-ipf_generation  and -twf_generation  options.
◦
-voltage_drop {sigma_dvd | sigma_pd | sigma_av}: specifies the type of
voltage drop analysis to be performed.
◦
-nets <net_list>: Specifies the power and ground nets to analyze (For example,
VDD, VSS).
Use the following syntax:
analyze_rail -voltage_drop {sigma_dvd | sigma_pd | sigma_av} -nets 
<net_list>
For example:
analyze_rail -voltage_drop sigma_dvd -nets {VDD VSS}
•
The results are saved in the rail database and are inspected using the
open_rail_result -voltage_drop {sigma_dvd | sigma_pd | sigma_av} 
command. For example:
open_rail_result -voltage_drop sigma_av
You can specify the path to the report file using the rail.result_file  application
option before invoking the open_rail_result  command.
Note:
You cannot load multiple text reports as input.
Use the following syntax:
set_app_options -name rail.result_file -value <RESULT_FILE>
open_rail_result -voltage_drop {sigma_dvd | sigma_av}
For example:
set_app_options -name rail.result_file -value 
 GOLD/dump/GPU_TOP_DG.sav_drop.rpt
open_rail_result -voltage_drop sigma_av
•
You can configure rail scenario for voltage drop analysis using the
set_rail_scenario -voltage_drop {sigma_dvd | sigma_pd | sigma_av} 
command.
Fusion Compiler™ User Guide
W-2024.09-SP3
946

<!-- page 947 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing PG Electromigration Analysis
Feedback
•
You can also configure the following application options to customize the analysis:
◦
rail.sigma_dvd_top_n_victims: Specifies the maximum number of victim cells
to be printed during dynamic voltage drop (SigmaDvD) analysis.
The default is 1000000, you can also reduce or increase this value to focus on a
smaller or bigger number. For example:
set_app_options -name rail.sigma_dvd_top_n_victims -value 10000
◦
rail.sigma_av_drop_threshold: Specifies a threshold value for average voltage
drop (SigmaAV) analysis to identify and report areas of the design where the
average voltage drop exceeds the specified value. The default is "", meaning
empty string, that is, no threshold is set by default.
You can specify a threshold value to filter out less significant voltage drops and
focus on critical violations. For example:
set_app_options -name rail.sigma_av_drop_threshold -value {VDD VSS 
0.02}
Performing PG Electromigration Analysis
Note:
PG electromigration analysis is supported in both RedHawk Fusion and
RedHawk-SC Fusion analysis flows.
To analyze the current density on PG nets and identify the segments with potential
electromigration issues, run the analyze_rail -electromigration  command. The
analysis results are saved in the working directory.
To perform electromigration analysis,
1. Set the rail.tech_file  application option to specify the Apache technology file
(*.tech) that defines the layer-by-layer current density limits.
For example,
fc_shell> set_app_options -name rail.tech_file \
   -value design_data/tech/test.tech
2. Run the analyze_rail  command with the following options:
◦
Use the -voltage_drop  and -electromigration  options to enable
electromigration analysis.
◦
Use the -nets  option to specify the power and ground supply nets to analyze. The
tool considers all the switched or internal power nets of the specified power nets in
the analysis. You do not need to explicitly specify the internal power nets.
Fusion Compiler™ User Guide
W-2024.09-SP3
947

<!-- page 948 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing PG Electromigration Analysis
Feedback
◦
(Optional) By default, the analyze_rail  command automatically generates a GSR
file for running RedHawk rail analysis. To specify an external GSR file to append
to the GSR file generated in the current run, use the -extra_gsr_option_file 
option.
◦
(Optional) To specify an existing RedHawk script file that was generated in an
earlier analyze_rail  run, use the -redhawk_script_file  option.
When using an existing script file for rail analysis, the tool honors the settings
in this script file and ignores all other currently enabled options. For example, if
you run the analyze_rail -voltage_drop static  -redhawk_script_file 
myscript.tcl  command, the tool ignores the -voltage_drop  option.
When the -redhawk_script_file  option is not specified, you must specify the
nets to analyze by using the -nets  option.
3. Check the analysis results, as described in Viewing PG Electromigration Analysis
Results.
Viewing PG Electromigration Analysis Results
When PG electromigration analysis is complete, you can check for current violations
by displaying a PG electromigration map or checking the generated errors in the error
browser.
•
Displaying the PG Electromigration Map
•
Checking PG Electromigration Violations
Displaying the PG Electromigration Map
A PG electromigration map is a visual display of the color-coded electromigration values
overlaid on the physical supply nets.
For static analysis, the map displays average electromigration values. For dynamic
analysis, the map displays average electromigration values, peak electromigration values,
or root mean square electromigration values.
Figure 214  shows an example of the electromigration map in which problem areas
are highlighted in different colors. Use the options to investigate the problem areas by
selecting layers or nets to display. For example, to examine the current value of one
specific net, deselect all the nets and then select the net to display from the list. To analyze
only the shapes on a layer, select the layer from the list.
For a detailed procedure about how to display an electromigration map, see Displaying
Maps in GUI.
Fusion Compiler™ User Guide
W-2024.09-SP3
948

<!-- page 949 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing PG Electromigration Analysis
Feedback
Figure 214
Displaying a PG Electromigration Map
Checking PG Electromigration Violations
When PG electromigration analysis is complete, you can check the generated error files in
the error browser or write the generated errors to an output file.
The tool does not write the generated errors to the working directory, meaning the error
data is deleted if you exit the tool without saving the block. Ensure that you save the block
to keep the generated error data if you want to examine the errors in another session.
You can examine the generated error files in the error browser or write the generated
errors to an output ASCII file.
•
To examine the generated errors in the error browser,
1. Choose View > Error Browser from the GUI.
2. In the Open Error Data dialog box, select the errors to examine and click Open
Selected.
3. Check the details of the errors in the Error Browser (see Figure 215).
Fusion Compiler™ User Guide
W-2024.09-SP3
949

<!-- page 950 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing PG Electromigration Analysis
Feedback
Figure 215
Opening Generated Errors in the Error Browser
•
To write errors to an ASCII file, use the following script:
set fileName "errors.txt"
set fd [open $fileName w]
set dm [open_drc_error_data rail_pg_em.VDD.err]
set all_errs [get_drc_errors -error_data $dm *]
foreach_in_collection err $all_errs {
   set info [ get_attribute $err error_info];
   puts $fd $info }
close $fd
Fusion Compiler™ User Guide
W-2024.09-SP3
950

<!-- page 951 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Minimum Path Resistance Analysis
Feedback
Here is an example of the output error file:
M1 (414.000,546.584 414.344,546.584) em ratio 23585.9% width 0.06 
 blech
 length 0.000 um current 0.0024963
M1 (414.344,546.584 416.168,546.584) em ratio 23401.3% width 0.06 
 blech
 length 0.000 um current 0.0024768
M1 (416.168,546.584 416.776,546.584) em ratio 23241.7% width 0.06 
 blech
 length 0.000 um current 0.0024599
M1 (416.776,546.584 417.992,546.584) em ratio 23082.2% width 0.06 
 blech
 length 0.000 um current 0.0024430
M1 (417.992,546.584 419.208,546.584) em ratio 22897.7% width 0.06 
 blech
 length 0.000 um current 0.0024235
M1 (419.208,546.584 419.512,546.584) em ratio 22731.1% width 0.06 
 blech
 length 0.000 um current 0.0024059
M1 (419.512,546.584 421.184,546.584) em ratio 22564.4% width 0.06 
 blech
 length 0.000 um current 0.0023882
M1 (421.184,546.584 421.488,546.584) em ratio 22349% width 0.06 blech
 length 0.000 um current 0.0023654
M1 (421.488,546.584 423.160,546.584) em ratio 22133.5% width 0.06 
 blech
 length 0.000 um current 0.0023426
M1 (423.160,546.584 423.616,546.584) em ratio 21967.2% width 0.06 
 blech
 length 0.000 um current 0.0023250
Performing Minimum Path Resistance Analysis
Note:
Minimum path resistance analysis is supported in both RedHawk Fusion and
RedHawk-SC Fusion analysis flows.
Perform minimum path resistance analysis to quickly detect power and ground network
weaknesses in the design. The minimum path resistance value of a node is the resistance
value on the smallest resistive path to the ideal voltage source locations (taps). The ideal
voltage sources can be power or ground pins, user-defined taps, or packages. Because
this value represents only the resistance on a single path, it is not necessarily same as the
effective resistance value from the node to the supply or ground; instead, it represents an
upper bound on the effective resistance of a node to the supply or ground.
Fusion Compiler™ User Guide
W-2024.09-SP3
951

<!-- page 952 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Minimum Path Resistance Analysis
Feedback
To perform minimum path resistance analysis, run the analyze_rail 
-min_path_resistance  command. You must specify the power and ground nets to
analyze by using the -nets  option.
Note:
In RedHawk-SC rail analysis flow, you must specify both the -voltage_drop 
and -min_path_resistance  options for minimum path resistance calculation.
You can perform minimum path resistance analysis before or during voltage drop analysis.
When the analysis is completed, the tool writes the minimum path resistance values and
the voltage drop results into the same rail result.
The following example performs voltage drop analysis and minimum path resistance
calculation at the same time.
fc_shell> analyze_rail -nets {VDD VSS} \
   -min_path_resistance -voltage_drop static
The following example performs only minimum path resistance analysis.
fc_shell> analyze_rail -nets {VDD VSS} -min_path_resistance
Viewing Minimum Path Resistance Analysis Results
When the analysis is complete, run the report_rail_result -type 
minimum_path_resistance  command to display a minimum path resistance map, write
the results to an output file, or query the attributes on the cell instances or pins.
The following example writes the calculated minimum path resistances for the VDD net to
an output file called minres.rpt.
fc_shell> open_rail_result
fc_shell> report_rail_result -type minimum_path_resistance \
   -supply_nets { vdd } minres.rpt
fc_shell> sh cat minres.rpt
FEED0_14/vbp 518.668
INV61/vdd 158.268
ARCR0_1/vbp 145.582
FEED0_5/vdd 156.228
INV11/vbp 518.669
The output minres.rpt report includes the entire resistance information.
fc_shell> sh cat minres.rpt
FEED0_14/vbp 518.668
INV61/vdd 158.268
ARCR0_1/vbp 145.582
FEED0_5/vdd 156.228
INV11/vbp 518.669
Fusion Compiler™ User Guide
W-2024.09-SP3
952

<!-- page 953 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Minimum Path Resistance Analysis
Feedback
To write out a detailed minimum resistance path report for a cell instance, run the
report_rail_minimum_path  command and specify the net and the cell to report. To see
the segment-by-segment resistance of that minimum resistance path shown in the GUI,
use the -error_cell  option of the report_rail_minimum_path  command to save the
geometries on the path of the minimum path resistance to an error cell. You can then open
the error cell in an error browser and check the minimum resistance path from the pin of
the cell to the nearest tap and trace each go-through geometries.
In the following example, all geometries on the minimum resistance path are traced and
written to the error cell named test.err.
fc_shell> open_rail_result
fc_shell> report_rail_minimum_path -cell U19 -net VDD -error_cell
Shown in Figure 216, each geometry is classified by layer in the error browser. Click a
geometry to check for detailed information, such as IR drop, resistance, bounding box,
and so on. In the GUI, the traced path is highlighted in yellow in the design layout (see
Figure 217).
Figure 216
Displaying Error Cells in the Error Browser
Fusion Compiler™ User Guide
W-2024.09-SP3
953

<!-- page 954 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Minimum Path Resistance Analysis
Feedback
Figure 217
Traced Segment is Highlighted in the Design Layout
See Also
•
Displaying Maps in GUI
•
Writing Analysis and Checking Reports
•
Querying Attributes
Tracing Minimum Path Resistance Using the Mouse Tool
Use the minimum path resistance (MPR) mouse tool to interactively trace the path with
the least resistance from the specified power or ground net to the boundary nodes in the
design.
To trace the calculated minimum path resistance with the MPR interactive tracing tool,
1. In the GUI, choose Task > Rail and then select Analysis Tools from the task list to open
the Task Assistant window (see Figure 218).
2. In the Task Assistant - Rail window that opens, click MPR Mouse Tool.
3. Specify the nets to analyze. Click OK.
Fusion Compiler™ User Guide
W-2024.09-SP3
954

<!-- page 955 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Minimum Path Resistance Analysis
Feedback
The MPR interactive mouse tool, which is shown in Figure 219, provides the following
features:
•
Zoom in and out to review the traces
•
Provide two operation modes: the Add mode to trace multiple paths in the map, and the
Replace mode to trace one path at a time in the map
•
Use the standard query tool to show tracing information
•
Select a region to trace multiple cells at a time
•
Document the interactive actions by scripts
Figure 218
Invoking the MPR Mouse Tool
Fusion Compiler™ User Guide
W-2024.09-SP3
955

<!-- page 956 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Minimum Path Resistance Analysis
Feedback
Figure 219
Tracing the Path With the Least Resistance
Click to hide all
objects from showing
in the map
Then select Cell
Fusion Compiler™ User Guide
W-2024.09-SP3
956

<!-- page 957 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Effective Resistance Analysis
Feedback
Performing Effective Resistance Analysis
Note:
Effective resistance analysis is supported in both RedHawk Fusion and
RedHawk-SC Fusion analysis flows.
To calculate effective resistance for the specified power and ground nets, use the
analyze_rail -effective_resistance  command.
To specify a list of cell instances for effective resistance calculation,
describe the target instances in a text file. Then specify this text file with the
rail.effective_resistance_instance_file  application option.
For example,
fc_shell> sh cat cell_list.txt
u_GS_PRO_65
u_GS_PRO_64
ChipTop_U_compressor_mode/U3
 
fc_shell> set_app_options \
   -name rail.effective_resistance_instance_file \
   -value cell_list.txt
fc_shell> analyze_rail -nets {VDD VSS} -effective_resistance
You can perform effective resistance analysis before or during voltage drop analysis.
When the analysis is completed, the tool writes the effective resistance values into the
same rail result with the voltage drop results.
Note:
In the RedHawk-SC rail analysis flow, you must specify both the
-effective_resistance  and -voltage_drop  options for effective resistance
calculation.
When the calculation is complete, the tool saves the results in the working directory.
To write the effective resistance values to a text file, use the report_rail_result 
-type effective_resistance  command. To query the resistance value, use the
get_attribute  command.
For example,
fc_shell> get_attribute [get_pins u_GS_PRO_65/VDD] \
   effective_resistance
Fusion Compiler™ User Guide
W-2024.09-SP3
957

<!-- page 958 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Distributed RedHawk Fusion Rail Analysis
Feedback
See Also
•
Specifying RedHawk and RedHawk-SC Working Directories
•
Writing Analysis and Checking Reports
Performing Distributed RedHawk Fusion Rail Analysis
Note:
The distributed rail analysis feature is supported only in the RedHawk Fusion
analysis flow.
By default, the analyze_rail  command uses a single process to perform RedHawk
rail analysis. To reduce memory usage and total runtime, use the distributed processing
method to run RedHawk Fusion on a machine other than the one on which the Fusion
Compiler  tool is run.
You can submit multiple RedHawk jobs to the target farm machines and run the jobs in
parallel in the same Fusion Compiler  session. This allows you to run multiple RedHawk
analyses with only one Fusion Compiler  license. Each of the RedHawk jobs requires one
SNPS_INDESIGN_RH_RAIL license key.
To examine the generated analysis result, first run the open_rail_result  command
to load the result that is saved in the directory you specify. You can then investigate the
problematic areas in the map and check for violations in a text file or in an error view.
You can open one result context at a time. To load the rail context generated in another
analysis run, first close the current rail result using the close_rail_result  command,
and then open the desired rail result (see Displaying Maps in GUI).
License Requirement
By default, the number of required licenses is the number of script files or configurations
specified with the -multiple_script_files  option during distributed processing mode. If
the number of available licenses is less than the number of script files at the time when the
analyze_rail  command is run, the command stops with an error message.
To check for available SNPS_INDESIGN_RH_RAIL licenses continuously during
the analyze_rail  run, set the rail.license_checkout_mode  application option to
wait. If the tool detects that a license becomes available, the tool reuses or checks
out the license and submits a script to a farm machine immediately. By default, the
rail.license_checkout_mode  application option is set to nowait.
When the analysis is finished, run the remove_licenses  command to release the
SNPS_INDESIGN_RH_RAIL licenses.
fc_shell> remove_licenses SNPS_INDESIGN_RH_RAIL
Fusion Compiler™ User Guide
W-2024.09-SP3
958

<!-- page 959 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Distributed RedHawk Fusion Rail Analysis
Feedback
In Figure 220, the rail.license_checkout_mode  application option is set to
wait. There are six scripts to submit to the farm machines with only two available
SNPS_INDESIGN_RH_RAIL licenses. In this case, the tool first checks out two licenses
and waits for other licenses to become available. When a script finishes the job, the tool
reuses its license immediately to submit other scripts.
Figure 220
Waiting for Available Licenses During Distributed RedHawk Fusion Run
Invoke analyze_rail
Check the number of
available licenses
Script 1
Script 2
license 1
license 2
Script 3
Script 4
Script 5
Script 6
1
3
5
2
4
6
Set rail.license_checkout_mode to wait
The tool first submits two scripts
to the farm machines, because there
are only two licenses available.
2
3
...
The tool checks for available licenses
during the analyze_rail run. When
a license becomes available, the tool
reuses it.
1
Steps to Enable Distributed Processing
To enable distributed processing for RedHawk Fusion,
1. Define the distributed processing configuration by using the set_host_options 
command. You can specify one or more of the following options:
Option
Description
-submit_protocol
Specifies the protocol to submit jobs, such as LSF, GRD, or
SGE.Note: Before job submission, run the rsh  command to
check if the target farm machine supports the rsh protocol to
accept distributed processing from on a remote machine.
-target
Specifies to submit jobs for RedHawk only.
-timeout
Specifies the job submission timeout value.
Fusion Compiler™ User Guide
W-2024.09-SP3
959

<!-- page 960 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Distributed RedHawk Fusion Rail Analysis
Feedback
Option
Description
-submit_command
Specifies the full path name of the LSF, GRD, SGE, or custom
job submission program along with other options as needed,
such as qsub or bsub.
-max_cores
Controls the number of cores each distributed worker job can
use. The default is 1.
2. Run the analyze_rail  command with the following options:
Option
Description
-submit_to_other_machines
Enables RedHawk job submission to the target farm machines.
-multiple_script_files\
directory_name  script_name
Specifies the RedHawk scripts and the directories for saving
analysis results.
Example 51
%> rsh myMachine ls
test1
CSHRC
DESKTOP
> set_host_options "myMachine" -target RedHawk \
   -max_cores 2 -timeout 100
> analyze_rail -submit_to_other_machines \
   -voltage_drop static -nets {VDD VDDG VDDX VDDY VSS}
The above example first checks if the machine myMachine supports the rsh protocol,
and then enables job submission to the myMachine machine for RedHawk Fusion only.
Timeout value is 100 and the number of cores to use is 2.
Example 52
> set_host_options -submit_protocol sge \
   -submit_command { qsub -P normal }
> analyze_rail -submit_to_other_machines -voltage_drop \
   static -nets {VDD VSS}
The above example enables job submission to a machine on the SGE farm machine.
Example 53
> set_host_options -submit_protocol lsf \
   -submit_command {bsub}
> analyze_rail -submit_to_other_machines \
   -multiple_script_files {{result1 RH1.tcl} {result2 RH2.tcl}}
 
> open_rail_result result1
Fusion Compiler™ User Guide
W-2024.09-SP3
960

<!-- page 961 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Voltage Driven Power Switch Cell Sizing
Feedback
> close_rail_result
> open_rail_result result2
The above example submits two RedHawk jobs with two RedHawk scripts to the LSF
farm machines and specifies the directories for saving the analysis results as result1 and
result2.
Example 54
> set_app_options -name rail.license_checkout_mode \
   -value wait
> set_host_options -submit_protocol sge \
   -submit_command {qsub}
> analyze_rail -submit_to_other_machines \
   -multiple_script_files {{ result1 RH1.tcl} {result2 RH2.tcl} \
   {result3 RH3.tcl}}
The above example submits three RedHawk scripts to the SGE farm machines and waits
for an available license during the analyze_rail  run.
Voltage Driven Power Switch Cell Sizing
The Fusion Compiler  tool can resize power switch cells to reduce total power and
to mitigate the voltage drop in the design. Power switch cells have different voltage
thresholds (VT) and are classified as high, standard, low, and ultra-low. For a power cell
with high threshold voltage, the power consumption and leakage current is low, but the
timing is also slow with a smaller drive strength. For a power cell with a low threshold
voltage, the timing is faster but the power consumption and leakage current is high. With
power switch cell sizing, the tool supports different drive strength and voltage threshold to
reduce IR (voltage) drop in the design.
Note:
When the tool switches power cells (swapping), it can only swap cells with the
same footprint but with different threshold voltages. This means, the cell cannot
be swapped if the cell size and pin shapes are different.
To perform power switch cell swapping, you can use the size_power_switches  command
to set the maximum IR drop target. To meet this target when swapping power cells, the
tool tries to find another cell with higher VT, but lower RON  value, so that it can reduce
the IR drop. You can set the ON resistance (RON) value to be considered by the tool for
swapping using the set_power_switch_resistance  command. Based on the IR drop
target and the set RON  value of the power cell, the tool tries to replace power cells to meet
the targeted voltage drop.
Fusion Compiler™ User Guide
W-2024.09-SP3
961

<!-- page 962 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Voltage Driven Power Switch Cell Sizing
Feedback
Note:
If the tool does not find any suitable power cell that matches the targeted
voltage drop and RON  value, it skips cell resizing.
To perform voltage driven cell sizing,
1. Perform a voltage drop analysis using RH Fusion to get the maximum voltage drop
of the cells driven by the power switch in question. Refer Performing Voltage Drop
Analysis  for more information.
2. Set the RON value limit to be considered for cell switching using the
set_power_switch_resistance  command. Provide the following values as input,
◦
Lib cell name - specifies the name of the library cell.
◦
On resistance value - specifies the RON value limit to be considered for cell sizing.
You can get this information from the switch model files.
For example,
fc_shell> set_power_switch_resistance
 saed32hvt_pg_ss0p_v125c/HEAD2X2_HVT 0.015
3. Run the size_power_switches  command to perform cell size switching. Provide the
value for-max_irdrop  option which specifies the allowed maximum effective voltage
drop on supply nets for standard cells driven by switches. This is a mandatory input.
For example,
fc_shell> size_power_switches -max_irdop 0.05
For the other non-mandatory inputs to further refine the command action, see the man
page for the size_power_switches  command.
The tool also provides the following commands to further help with power switch
resistance:
•
get_power_switch_resistance  - This command fetches the RON  value of a power
switch cell.
•
reset_power_switch_resistance  - This command resets the RON  value specified for
a power switch cell.
•
report_power_switch_resistance  - This command reports all power switch library
cells with a set RON. Use the -verbose option with the command to display the group of
cells with the same footprint, the Ron  value and the number of cells instantiated in the
design. When using the -verbose  option, you can also use -same_vt  option to report
power switch cells and their RON  value from current library with same VT but different
driving strength cells.
Fusion Compiler™ User Guide
W-2024.09-SP3
962

<!-- page 963 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Working With Macro Models
Feedback
Working With Macro Models
Memory and macro cells are used in designs with advanced process technologies to
reduce memory usage and improve the rail analysis performance. Macro models are
supported in both RedHawk Fusion and RedHawk-SC Fusion analysis flows.
To learn about working with macro models, see the following topics:
•
Generating Macro Models
•
Creating Block Contexts
Generating Macro Models
To consider current and power distribution inside the memory blocks when analyzing
hierarchical designs, use the exec_gds2rh  command to generate RedHawk macro
models for memory blocks. The command invokes the RedHawk gds2rh  utility under
the hood and extracts power grids and current sources from the memory blocks with
varying levels of abstraction―from fully detailed models for accurate block-level analysis
to abstract models for full-chip dynamic analysis.
Note:
To create RedHawk macro models using the RedHawk gds2rh  utility, you must
specify the path to the RedHawk executable with the rail.redhawk_path 
application option before running the exec_gds2rh  command.
The generated macro models are saved in the current working directory or the one you
specify in the configuration file. To run rail analysis with the generated macro models, set
the rail.macro_models -value {cell1 path1}  application option before running the
analyze_rail  command.
For more information about how to run the RedHawk gds2rh  utility, see the RedHawk
User Manual.
Required Configuration File
To generate a RedHawk macro model using the gds2rh  utility, you must provide a
configuration file that includes the following information:
•
GDS II files
•
Top design name
•
Layer mapping file
•
Power and ground net names
Fusion Compiler™ User Guide
W-2024.09-SP3
963

<!-- page 964 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Working With Macro Models
Feedback
Specify one configuration file per memory. Make sure the configuration file contains the
correct syntax for macro model generation. Otherwise, the tool issues an error message
and terminates the model generation process.
The following is an example of the configuration file:
LEF_FILE {
  ./lef/saed32sram.lef
}
GDS_FILE ./gds/SRAMLP2RW128x16.gds
GDS_MAP_FILE ./redhawk.gdslayermap
OUTPUT_DIRECTORY SRAMLP2RW128x16_output
 
USE_LEF_PINS_FOR_TRACING   1
 
VDD_NETS {
 VDD
}
GND_NETS {
   VSS
}
TOP_CELL SRAMLP2RW128x16
Examples
The following example generates RedHawk macro models for the SRAMLP2RW128x16,
SRAMLP2RW32x4, SRAMLP2RW64x32 and SRAMLP2RW64x8 memories:
## Specify the path to the RedHawk executable ##
set_app_options -name rail.redhawk_path -value $env(REDHAWK_IMAGE)/bin
 
## Specify one configuration file per memory ##
exec_gds2rh -config_file SRAMLP2RW128x16.config
exec_gds2rh -config_file SRAMLP2RW32x4.config
exec_gds2rh -config_file SRAMLP2RW64x32.config
exec_gds2rh -config_file SRAMLP2RW64x8.config
The following example runs top-level rail analysis with the macro models that are
generated in the previous example:
## Run rail analysis at top level ##
 
open_lib
open_block top
link_block
 
## Specify rail analysis setting ##
create_taps
set_app_options -name rail.tech_file -value test.tech
set_app_options -name rail.lib_files -value test.lib
…
## Set macro model file ##
set_app_options -name rail.macro_models \
Fusion Compiler™ User Guide
W-2024.09-SP3
964

<!-- page 965 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Working With Macro Models
Feedback
  -value { SRAMLP2RW128x16 ./data_ SRAMLP2RW128x16
           SRAMLP2RW32x4 ./data_SRAMLP2RW32x4
           SRAMLP2RW64x32 ./data_SRAMLP2RW64x32
           SRAMLP2RW64x8 ./data_ SRAMLP2RW64x8
         }
 
## Run rail analysis ##
analyze_rail -voltage_drop static -all_nets
 
## Check rail results ##
open_rail_result
gui_start
Creating Block Contexts
Macro models are used to reduce total turnaround time for designs with advanced process
technology. When violations are reported in the macros during full-chip signoff voltage
drop analysis, it might be time-consuming to fix the violations at the block level and then
rerun full-chip analysis to verify the fix.
To reduce the turnaround time, you can create a context model for the macro block.
A context model depicts the relationship between the block and the full-chip design,
including both physical and electrical information, and enables you to verify the fixes by
running block-level analysis rather than full-chip analysis.
To create a context model, use the create_context_for_sub_block  command.
To run voltage drop analysis with the generated block contexts, set the rail.pad_files 
and rail.block_context_model_file  application options before running the
analyze_rail  command.
Note:
Creating full-chip contexts for blocks is supported only in RedHawk Fusion.
The following figure shows that a fix in the block can effectively improve the performance
of the top design.
Fusion Compiler™ User Guide
W-2024.09-SP3
965

<!-- page 966 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Working With Macro Models
Feedback
Figure 221
Fixing Violations in Block Contexts
Content of Block Contexts
The create_context_for_sub_block  command models the full-chip context of a block,
including physical models and electrical models.
•
Physical model, which describes the locations of the connections between the block
and full-chip design. These tap locations are derived by tracing the RedHawk parasitics
data. The physical model is generated when the create_context_for_sub_block 
command process is complete, in the .ploc format.
•
Electrical model, which is an effective resistance- and capacitance-based model. The
tool uses the native resistance engine to calculate the effective resistance, which is
used to calculate equivalent current during peak dynamic voltage drop analysis. By
default, the tool models the full-chip context for the specified block. The capacitance
data is derived by the RedHawk extraction engine.
To create an electrical model for the specified block, specify the
-electric_model_file  option with the create_context_for_sub_block  command.
The electrical model is written in the .context format.
Fusion Compiler™ User Guide
W-2024.09-SP3
966

<!-- page 967 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Performing Signoff Analysis
Feedback
Examples
The following example creates a block context for the top/cell_inst_1 block. The generated
physical and electrical models are block.ploc and block.context, respectively.
##Create block context in top block ##
open_block top
create_context_for_sub_block \
    -block_instance top/cell_inst_1 block.ploc \
    -nets {VDD_TOP VSS_TOP} \
    -electric_model_file block.context
close_block
 
##Run IR analysis with block context information in block-level design ##
open_block block
set_app_options -name rail.pad_files -value block.ploc
set_app_options -name rail.block_context_model_file \
    -value block.context
analyze_rail -nets {VDD_BLOCK VSS_BLOCK} \
     -voltage_drop static -extra_gsr_option_file extra.gsr
...
The following example creates only a physical model for the top/cell_inst_1 block.
##Create block context in top block ##
open_block top
create_context_for_sub_block \
  -block_instance top/cell_inst_1 block.ploc \
  -nets {VDD_TOP VSS_TOP}
close_block
 
##Run IR analysis with block context information in block-level design ##
open_block block
set_app_options -name rail.pad_files -value block.ploc
analyze_rail -nets {VDD_BLOCK VSS_BLOCK} \
     -voltage_drop static -extra_gsr_option_file extra.gsr
...
Performing Signoff Analysis
RedHawk Fusion or RedHawk-SC Fusion does not support RedHawk signoff
analysis capabilities, such as signal electromigration or inrush current analysis. If
you have the RedHawk signoff licenses, you can enable the following RedHawk
signoff analysis features in the Fusion Compiler  environment by using the
rail.allow_redhawk_license_checkout  application option. Signoff analysis features
not included in the following list can only be run with the RedHawk standalone tool.
Fusion Compiler™ User Guide
W-2024.09-SP3
967

<!-- page 968 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Writing Analysis and Checking Reports
Feedback
•
Dynamic analysis with custom macro models
•
Dynamic analysis with package models
•
Analysis with RTL-level VCD files
To perform RedHawk signoff analysis,
1. Modify your GSR file or RedHawk run script to include the related configuration
settings.
2. Set the following application option to enable the RedHawk signoff features:
fc_shell> set_app_options \
 -name rail.allow_redhawk_license_checkout -value true
Setting the rail.allow_redhawk_license_checkout  application option to true 
allows the RedHawk tool to retrieve the related RedHawk licenses for performing
signoff features inside the Fusion Compiler  tool. The default is off.
3. Run the analyze_rail  command with the -extra_gsr_option_file  or
-redhawk_script_file  option to perform the analysis defined in the GSR or
RedHawk script file. Specify other settings as necessary.
Note:
You cannot display the RedHawk signoff analysis results in the Fusion
Compiler  GUI.
4. Proceed to other steps in the analysis flow.
See Also
•
An Overview for RedHawk Fusion and RedHawk-SC Fusion
Writing Analysis and Checking Reports
When the checking or analysis is complete, run the report_rail_result  command to
write the analysis or checking results to a text file. The power unit in the report file is watts,
the current unit is amperes, and the voltage unit is volts.
To display block-level rail results from top-level RAIL_DATABASE for debugging purposes,
use the-top_design  and -block_instance  options. For more information, see Displaying
Block-Level Rail Results.
To write rail results for the cells or geometries in the hotspot area only, use the
get_instance_result  and get_geometry_result  commands. For more information,
see Generating Instance-Based Analysis Reports  and Generating Geometry-Based
Analysis Reports.
Fusion Compiler™ User Guide
W-2024.09-SP3
968

<!-- page 969 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Writing Analysis and Checking Reports
Feedback
To specify the data or error types to report, use the -type  option. Table 74 lists the
supported data and error types.
To limit the number of the elements to report, use the -limit  option. Set the value to zero
to write all elements to the output file in descending order.
To filter the data to write to the report file, use the -threshold  option. The tool writes the
data greater than the specified threshold to the output file. The option is valid only for the
following data types:
•
pg_pin_power
•
voltage_drop_or_rise
•
effective_voltage_drop
To restrict the report to the specified supply nets, use the -supply_nets  option. This
option is valid only for the following data types:
•
effective_voltage_drop
•
instance_minimum_path_resistance
•
minimum_path_resistance
•
pg_pin_power
•
voltage_drop_or_rise
Table 74
Supported Data and Error Types for report_rail_result
Type
Description
effective_voltage_drop
The effective voltage values, in volts.
effective_resistance
The effective resistance values.
instance_minimum_path_resistance
The minimum path resistance value on each instance.
instance_power
The power value on each instance, in watts.
minimum_path_resistance
The minimum path resistance value on each power or
ground pin.
missing_vias
Overlaps of supply net routing on different layers that
do not have vias connected.
pg_pin_power
The power value on each power or ground pin, in watts.
unconnected_instances
Instances that are not connected to any ideal voltage
drop sources.
Fusion Compiler™ User Guide
W-2024.09-SP3
969

<!-- page 970 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Writing Analysis and Checking Reports
Feedback
Table 74
Supported Data and Error Types for report_rail_result  (Continued)
Type
Description
voltage_drop_or_rise
The dynamic voltage drop or rise violations, in volts.
In the output report file, the tool lists the data in different formats. For example:
•
For the effective_voltage_drop  type,
◦
When reporting the static analysis results, the format is
cell_instance_pg_pin_name mapped_pg_pin_name supply_net_name
   effective_voltage_drop
◦
When reporting the dynamic analysis results, the format is
cell_instance_pg_pin_name mapped_pg_pin_name supply_net_name
   average_effective_voltage_drop_in_tw
   max_effective_voltage_drop_in_tw
   min_effective_voltage_drop_in_tw
   max_effective_voltage_drop
•
For the instance_minimum_path_resistance  type, the result is sorted by the
Total_R  value in the following format:
Supply_net Total_R(ohm) R_to_power(ohm) R_to_ground(ohm)
   Location Pin_name Instance_name
•
For the minimum_path_resistance  type, the format is
full_path_cell_instance_name/pg_pin_name resistance
•
For the missing_vias  type, the format is
net_name via_location_x_y top_metal_layer bottom_via_layer
   delta_voltage
•
For the pg_pin_power  type, the format is
full_path_cell_instance_name pg_pin_name power
•
For the voltage_drop_or_rise  type, the format is
full_path_cell_instance_name/pg_pin_name voltage
•
For the unconnected_instances  error type, the format depends on the error condition.
◦
When either or both of power and ground nets are physically disconnected from
ideal voltage sources, the format is
unconnected_type {net_names} instance_name instance bbox
Fusion Compiler™ User Guide
W-2024.09-SP3
970

<!-- page 971 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Writing Analysis and Checking Reports
Feedback
◦
When the power or ground nets are either floating or logically floating but physically
connected to ideal voltage sources, the format is
unconnected_type {net_names} instance_name:pin_name instance bbox
The following example writes a file containing the top five PG pin power values to an
output file called power.rpt.
fc_shell> open_rail_result
fc_shell> report_rail_result -type pg_pin_power -limit 5 \
   -supply_nets { VSS } power.rpt
fc_shell> sh cat power.rpt
FI2/vss 4.81004e-06
FI6/vss 4.80959e-06
FI3/vss 4.79702e-06
FI4/vss 4.79684e-06
FI1/vss 4.79594e-06
...
The following example writes the calculated effective voltage drop values for the VDD and
VSS nets to an output file called inst_effvd.rpt.
fc_shell> open_rail_result
fc_shell> report_rail_result -type effective_voltage_drop \
   -supply_nets { VDD VSS } inst_effvd.rpt
fc_shell> sh cat inst_effvd.rpt
 
#cell_instance_pg_pin_name mapped_pg_pin_name supply_net_name
#average_effective_voltage_drop_in_tw
#max_effective_voltage_drop_in_tw min_effective_voltage_drop_in_tw
#max_effective_voltage_drop
 
S32_reg_14_/VDD VSS VDD -7.750034332e-03 -1.017999649e-02
-5.850076675e-03 -1.029992104e-02
 
S32_reg_15_/VDD VSS VDD -7.709980011e-03 -1.013994217e-02
-5.810022354e-03 -1.026010513e-02
 
S46_reg_8_/VDD VSS VDD -7.179975510e-03 -9.490013123e-03 -5.330085754e-03
-1.021003723e-02
...
The following example writes the minimum path resistance values of cell instances to an
output file called inst_minres.rpt.
fc_shell> open_rail_result
fc_shell> report_rail_result -type instance_minimum_path_resistance \
   -supply_nets { VDD VSS } inst_minres.rpt
fc_shell> sh cat inst_minres.rpt
 
Rmax(ohm) = 162.738
Fusion Compiler™ User Guide
W-2024.09-SP3
971

<!-- page 972 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Writing Analysis and Checking Reports
Feedback
Rmin(ohm) = 4.418
======================================================================
Supply_net Total_R(ohm) R_to_power(ohm) R_to_ground(ohm)
Location Pin_name Instance_name
======================================================================
VDD 162.738 152.686 10.052 586.000,
496.235 VDDL dataout_44_u
VSS 156.266 137.963 18.303 544.000,
613.235 VSS GPRs/U2317
VDD 156.266 137.963 18.303 544.000,
613.235 TVDD GPRs/U2317
VDD 152.690 135.223 17.467 602.400,
467.435 VDDL dataout_33_u
Displaying Block-Level Rail Results
After you perform rail analysis on the top-level design, the tool saves the analysis results
in the top-level rail database. To locate issues that are reported in a block-level design, run
the open_rail_result  command with the -top_design  and -block_instance  options
to excerpt block-level instance data from the top-level rail database. The tool then displays
maps for the specified block instances based on the extracted block-level rail analysis
data.
Note:
The excerpt of the block-level rail results is saved in memory and is deleted
when you exit the current session.
The following example opens the rail result named REDHAWK_RESULT in the ./
RAIL_DATABASE directory; the result is the rail analysis result for the top design named
bit_coin. The example then creates an excerpt of rail analysis data for the block instance
slice_5. Note that in this example, the block design of instance slice_5 has to be opened,
not the top-level design.
fc_shell> open_lib block.nlib
fc_shell> open_block block
fc_shell> set_app_options -name rail.database -value RAIL_DATABASE
fc_shell> open_rail_result REDHAWK_RESULT \
   -top_design bit_coin \
   -block_instance slice_5
fc_shell> report_rail_result
Generating Instance-Based Analysis Reports
Use the get_instance_result  command to write the cell instances with rail data to an
output text file, in the units defined with the report_units  command.
Fusion Compiler™ User Guide
W-2024.09-SP3
972

<!-- page 973 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Writing Analysis and Checking Reports
Feedback
To specify which analysis or checking types to report, use the -type  option. The supported
analysis types are: effective_voltage_drop, current, effective_resistance,
min_path_resistance, and power.
Here are commonly used options of the get_instance_result  command:
Option
Description
-net
(Optional) Specifies the net to report. When not specified, the
command reports data for all power nets.
-touching
(Optional) Reports cell instances that touch the specified rectangle
region in the format of {{x1 y1} {x2 y2}}.
-top value
(Optional) Reports cell instances with the top N voltage drop
values.
-threshold
(Optional) Reports cell instances with voltage drop values that are
greater than the specified threshold. This option is supported by all
analysis types.
-percentage
(Optional) Reports cell instances with voltage drop values that
are greater than specified percentage of the ideal voltage drop
value. This option is supported only by the voltage_drop  type.
The default is 0.1, meaning 10% of the ideal supply voltage.
-histogram
(Optional) Includes a histogram that shows the average voltage
drop value per net in the report.
-collection
(Optional) Reports cell instances as a cell collection rather than a
column-based text report.
Example
The following example reports instance voltage drop results within the specified area:
fc_shell> get_instance_result -net VDD -type voltage_drop \
   -touching {{1610 1968} {1620 1969}}
Isw2/Isw2_pktpro/U179070 -0.053533
Isw2/Isw2_pktpro/U64076 -0.0535949
Isw2/Isw2_pktpro/U83035 -0.0535949
Isw2/Isw2_pktpro/U181017 -0.0535949
Isw2/Isw2_pktpro/U103335 -0.05366
Isw2/Isw2_pktpro/U181049 -0.05366
Isw2/Isw2_pktpro/U98988 -0.05366
Isw2/Isw2_pktpro/U201986 -0.053713
Isw2/Isw2_pktpro/U181064 -0.053719
Isw2/Isw2_pktpro/U79791 -0.053809
Isw2/Isw2_pktpro/U179052 -0.054007
Isw2/Isw2_pktpro/U4120 -0.054073
Isw2/Isw2_pktpro/U20408 -0.054287
Fusion Compiler™ User Guide
W-2024.09-SP3
973

<!-- page 974 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Writing Analysis and Checking Reports
Feedback
See Also
•
Voltage Hotspot Analysis
Generating Geometry-Based Analysis Reports
Use the get_geometry_result  command to write the geometry information with rail
results to an output file, in the units defined with the report_units  command.
You can specify one net at a time. When more than one net is specified, an error message
is displayed. To specify which analysis or checking types to report, use the -type  option.
The supported analysis types are: voltage_drop  and min_path_resistance.
The report is in the following format:
geometry bbox_value
Here are commonly used options of the get_geometry_result  command:
Option
Description
-layer
(Optional) Specifies the name or number of the layer to report.
When not specified, all layers are reported.
-touching
(Optional) Specifies a rectangular region in the format of {{x1 y1} 
{x2 y2}}  in which all geometry layers that touch the specified
region are reported.
-top value
(Optional) Reports the geometry layers with the top N voltage drop
values.
-threshold
(Optional) Specifies a threshold value. Reports geometry layers with
voltage drop values that are greater than specified threshold.
-percentage
(Optional) Specifies a percentage value. Reports geometry layers
with voltage drop values that are greater than the specified percent
of the ideal supply voltage. For example, if the percentage is set to
0.1, geometries with voltage drop values greater than 10% of the
ideal supply voltage are reported.
-histogram
(Optional) Includes a histogram that shows the average voltage drop
value per net in the report.
Example
The following example writes geometry data with voltage drop values that are within the
specified area:
fc_shell> get_geometry_result -net VDD -type voltage_drop \
   -touching {{1610 1968} {1620 1969}}
Fusion Compiler™ User Guide
W-2024.09-SP3
974

<!-- page 975 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Displaying Maps in the GUI
Feedback
{ { 1616.475 1967.000 } { 1617.525 1969.800 } } metal5 0.00448
{ { 1608.810 1946.000 } { 1611.190 1974.000 } } metal7 0.00446
{ { 1608.000 1946.000 } { 1612.000 1974.000 } } metal9 0.00446
See Also
•
Voltage Hotspot Analysis
Displaying Maps in the GUI
When analysis is complete, the tool saves the design data and analysis results (*.result)
in the in-design.redhawk/design_name.result directory under the RedHawk working
directory. You must run the open_rail_result  command to load the analysis results
before displaying a map in the Fusion Compiler  GUI.
Table 75  lists the map types that are supported in the RedHawk Fusion analysis flow.
Table 75
Analysis Maps Supported in RedHawk Fusion Flow
Map Type
Description
Rail voltage drop map
Displays the voltage drop map, which is a color-coded display of voltage
drop values overlaid on the physical supply nets. For static analysis, the
map displays average voltage drop values. For dynamic analysis, the
map displays peak voltage drop values, average voltage drop values, or
peak voltage rise values.
Note:
The tool shows all the layers in the LEF or DEF file on the voltage
drop map even if the layers are absent in the Fusion Compiler  library
file.
Rail parasitics map
Shows parasitic resistance of a given supply net in the block when
voltage drop analysis is complete. It shows the resistance for any given
shape of the net.
Rail power map
Displays instance-based power map or power density map for the block
when voltage drop analysis is complete, based on the RedHawk power
calculation results. Instance-based power map: Shows power values of
the cell instances in the block Power density map: Shows power density
values for area in the block
Rail current map
Displays current distribution for the block when voltage drop analysis is
complete.
Rail minimal path
resistance map
Shows minimum path resistance values for a selected net when minimal
path resistance analysis is complete.
Rail electromigration
map
Shows current violations for the block when static or dynamic
electromigration analysis is complete.
Fusion Compiler™ User Guide
W-2024.09-SP3
975

<!-- page 976 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Displaying Maps in the GUI
Feedback
Table 75
Analysis Maps Supported in RedHawk Fusion Flow  (Continued)
Map Type
Description
Rail instance peak
current map
Shows peak current values for different instances or areas in the block.
Rail instance effective
voltage drop map
Shows effective voltage values of a given instance in the block when
voltage drop analysis is complete.
Rail instance effective
resistance map
Shows effective resistance values of a given instance in the block when
effective resistance analysis is complete.
Rail instance switch cell
Displays current, effective voltage, and voltage difference maps for
switch cells in the block when dynamic analysis is complete and switch
cell model input files are available. If no switch model input file is
available, the tool treats these switch cells as black boxes and no rail
map is displayed. Instance-based current map: This map shows how
current flows through the selected switch cell.Instance-based effective
voltage map: This map shows the effective voltage at the selected switch
cell.Instance-based voltage difference map: This map shows the voltage
difference across the selected switch cell.
To display maps in the Fusion Compiler  GUI,
1. To load the rail analysis result using the GUI, choose Task > Rail Analysis > 2D Rail
Analysis. The Block Level 2D Rail Analysis window appears. In the window, click the
open_rail_result  link.
Alternatively, run the open_rail_result  command to load the design data and
analysis results (*.result) saved in the design_name  directory under the RedHawk
working directory when analysis is complete.
2. In the GUI layout window, choose View > Map  and select the map to display.
In the map, problem areas are highlighted in different colors. Move the pointer over
an instance to view more information in the InfoTip. By default, the tool displays
information for all instances in the block. To examine information of one specific
instance, deselect all the instances and then select the instance to display from the list.
Use the options in the map panel to change map display:
◦
Value: Sets the type of map to display
◦
Bins: Changes the number of unique bins used to display the map
◦
From: and To: Sets the range of density values displayed in the power density map
◦
Text: Displays the calculated values in the layout; if the values are not visible, zoom
in to view them
Fusion Compiler™ User Guide
W-2024.09-SP3
976

<!-- page 977 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Displaying Maps in the GUI
Feedback
Examples
The following examples show how to display various types of maps in the GUI:
Figure 222  shows how to display a rail instance effective voltage drop map and check for
hotspots in the instance effective voltage drop map.
Figure 223  shows how to display a rail map for the switch cells in the block and examine
the voltage information of the selected switch cell.
Figure 224  shows how to display a power density map for the block.
Fusion Compiler™ User Guide
W-2024.09-SP3
977

<!-- page 978 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Displaying Maps in the GUI
Feedback
Figure 222
Displaying a Rail Instance Effective Voltage Drop Map
Hover over the red spot to
see the voltage drop
number on the instance
Select the instance to display
Choose Rail Instance Effective
Voltage Drop
Click “Zoom to Critical”
to examine the critical area
Histogram for the range of
map values (in volts)
Options for map
display control
Fusion Compiler™ User Guide
W-2024.09-SP3
978

<!-- page 979 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Displaying Maps in the GUI
Feedback
Figure 223
Displaying Maps for Switch Cells
Choose Rail Instance Switch Cell.
Select the instance to
Choose the type of map
to display
The tool shows the switch cells
display
on the selected power domain
in the map.
In the map, hover over
a switch cell to examine
its voltage information
Fusion Compiler™ User Guide
W-2024.09-SP3
979

<!-- page 980 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Displaying Maps in the GUI
Feedback
Figure 224
Displaying a Power Density Map
Choose Rail Power
Choose Density to display
power density values
See Also
•
Specifying RedHawk and RedHawk-SC Working Directories
Fusion Compiler™ User Guide
W-2024.09-SP3
980

<!-- page 981 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Displaying ECO Shapes in the GUI
Feedback
Displaying ECO Shapes in the GUI
When you use the RedHawk mesh add  command to add virtual PG meshes in the
top block for the current subblock, by default the virtual PG meshes created by the
RedHawk mesh add  command are not shown as layout objects in the GUI. Therefore,
these GUI shapes cannot be queried using layout object collection commands (such as,
get_shapes), and are not saved to the design library when you save the block.
To save ECO shapes along with rail results and display them in the GUI, enable the
rail.display_eco_shapes  application option, like
set_app_options -name rail.display_eco_shapes -value true
Note:
The mesh add  command is available only in RedHawk, not in RedHawk
SC. Therefore, the tool issues an error message when you enable both the
rail.enable_redhawk_sc  and rail.display_eco_shapes  application
options.
To display ECO shapes in GUI, you must first enable the RedHawk signoff
license key by setting the rail.allow_redhawk_license_checkout 
application option to true. Otherwise, an error message is issued.
To add virtual PG meshes and display the created ECO shapes in the GUI,
1. Prepare a script file (such as, mesh.tcl) that contains the mesh add  command.
2. Run design setup with the mesh.tcl script file.
fc_shell> set_rail_command_options -script_file mesh.tcl \
   -command setup_design -order after_the_command
The tool generates the RedHawk script file and sources the mesh.tcl file after design
setup.
3. Perform rail analysis using the following command:
fc_shell> analyze_rail -nets -voltage_drop
4. Run the open_rail_result  command to load the design data and analysis results.
5. Run the gui_start  command to open the Fusion Compiler  GUI. In the GUI layout
window, choose View > Map and select the map to display.
You can now display and query the ECO shapes that are created by the RedHawk
mesh add  command in the GUI.
Script Examples
Fusion Compiler™ User Guide
W-2024.09-SP3
981

<!-- page 982 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Voltage Hotspot Analysis
Feedback
The following script displays ECO shapes in the GUI by using the
set_rail_command_option  command.
## Open design ##
open_block
link_block
## Specify taps ##
create_taps
## Specify RedHawk Fusion input files or variables ##
set_app_options -name rail.enable_redhawk -value 1
set_app_options -name rail.redhawk_path -value
set_app_options -name rail.disable_timestamps -value true
set_app_options -name rail.display_eco_shapes -value true
set_rail_command_options -script_file mesh.tcl -command \
   setup_design ...
## Analyze##
analyze_rail -voltage_drop ... -nets {VDD VSS}
## Check GUI ##
open_rail_result
The following script displays ECO shapes in the GUI by using a RedHawk script.
## Open design ##
open_block
link_block
## Specify taps ##
create_taps
## Specify RedHawk Fusion input files or variables ##
set_app_options -name rail.enable_redhawk -value 1
set_app_options -name rail.redhawk_path -value
set_app_options -name rail.disable_timestamps -value true
set_app_options -name rail.display_eco_shapes -value true
## Analyze ##
analyze_rail -voltage_drop ... -nets {VDD VSS} -script_only
## Modify the script.tcl containing mesh add command ##
analyze_rail -redhawk_script_file
## Check GUI ##
open_rail_result
Voltage Hotspot Analysis
When rail analysis is complete, there might be hundreds to thousands of voltage drop
violations reported in the analysis report, which might make it difficult to identify the root
causes for the violations.
Use the voltage hotspot analysis capability to generate hotspots for a power or ground
net by dividing the whole chip into small grid boxes, and report rail-related information
for the generated grid boxes. In addition, you can query cell- or geometry-based rail
results only for the specific analysis type by using the get_instance_result  and
get_geometry_result  commands.
Fusion Compiler™ User Guide
W-2024.09-SP3
982

<!-- page 983 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Voltage Hotspot Analysis
Feedback
Hotspot analysis provides the following features:
•
Identify the root cause of aggressors with high voltage drop, such as large current from
the aggressor itself or from the neighboring cells due to simultaneous switching by the
overlapping timing windows.
•
Determine which design technique to use for fixing voltage violations based on the
report, such as choosing a candidate reference cell for cell sizing replacement, moving
or relocating cells to reduce voltage drops, or applying PG augmentation to solve a
voltage drop issue.
This section contains the following topics:
•
Generating Hotspots
•
Reporting Hotspots
•
Removing Hotspots
•
Voltage Hotspot Analysis Examples
To write rail results only for the cell instances or geometries that reside in the hotspot
area, use the get_instance_result  and get_geometry_result  commands. For more
information, see Generating Instance-Based Analysis Reports and Generating Geometry-
Based Analysis Reports.
Generating Hotspots
To generate voltage drop hotspots for a power or ground net, use the
generate_hot_spots  command. This command divides the whole chip area into multiple
grids in terms of rows and columns, such as 100x100. The grid boxes are sorted by the
maximum effective voltage drop value in each grid box and are indexed with an integer
number starting from 0.
To create rows based on standard cell site rows, and columns by using vertical PG straps
on the lowest metal layers, use the -site_row  option. Alternatively, you can specify the
number of rows and columns for dividing the whole region with the -row  and -column 
options.
The command creates error cells for the grids with voltage drop values greater than the
specified percentage of the ideal voltage drop. The default is 0.1, meaning that error cells
are created for the grids with voltage drop values greater than 10% of the ideal supply
voltage. The error cell type is effective voltage drop.
To examine the content of the generated error cells, open the error cells in the error
browser. To examine the content of the grid box, use the report_hot_spots  command.
To remove the generated voltage hotspot data from memory, use the remove_hot_spots 
command.
Fusion Compiler™ User Guide
W-2024.09-SP3
983

<!-- page 984 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Voltage Hotspot Analysis
Feedback
Option
Description
-net
Specifies the net name for generating hotspots. When not specified, all
power nets are used.
-percentage
Specifies the percentage used to generate hotspot error cells. The
default is 0.1.
-site_row integer
By default, the command uses the standard site row height to divide
the whole region into multiple rows, and the lowest PG net vertical
straps to divide the whole region into multiple columns.
To use a multiple of the site row height for creating grid rows, specify
the -site_row  option with an integer. For example, when the
-site_row  option is set to 2, the command uses twice the site row
height to construct grid rows; that is, a row is constructed for every two
site rows.
-row
Specifies the number of rows into which to divide the whole region.
-column
Specifies the number of columns into which to divide the whole region.
See Also
•
Reporting Hotspots
•
Removing Hotspots
•
Voltage Hotspot Analysis Examples
Reporting Hotspots
After you generate hotspots on the block using the generate_hot_spots  command, run
the report_hot_spots  command to report cells with voltage-related cell attributes for
a hotspot grid box. The voltage-related cell attributes are: current, overlap_current,
effective_resistance, timing_ window, slack, output_load  and static_power.
Use these voltage-related cell attributes to identify root causes of voltage violations. For
example, you can
•
Use the current and output loading capacitance information to determine if a cell’s high
peak is caused by too much load. If this is the case, splitting the output might be an
effective approach to reduce high voltage drops.
•
Check and compare the timing windows in the current hotspot to those of the
neighboring grids to determine if a cell can be moved to other grids (targets). Doing so
reduces the voltage drop of the original grid without increasing the voltage drop of the
target grid.
Fusion Compiler™ User Guide
W-2024.09-SP3
984

<!-- page 985 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Voltage Hotspot Analysis
Feedback
•
Compare slew and load capacitance among all cells in the region to determine if high
peak current is caused by sharp slew or large load capacitance.
•
Find cells that have overlapping timing windows to identify cells that might switch at the
same time during dynamic rail analysis.
Here are commonly used options of the report_hot_spots  command:
Option
Description
-index
Lists the hotspot grids by index.
-summary
Reports a summary for all grids, such as the number of grids created,
the number of instances in the block, and the number of grids whose
voltage drop values are higher than the specified percentage of the
ideal voltage drop value.
-object
Specifies the name of the object to report. Lists the hotspot grid that
contains the specified cell instance object.
-verbose
Prints a detailed report.
Listing Voltage Grid Boxes by Index
By default, the tool searches three rows up and down and three columns left and right to
determine the neighboring grids of the current one. Use the -index  option to specify the
index used to report voltage hotspot grids.
The grid box with the smallest index number has the highest effective voltage drop
values. This allows you to determine the size of the hotspot area. For example, if all the
surrounding grids have bigger index numbers and only a few central grids have much
smaller numbers, this voltage drop hotspot is assumed to be an island.
Accumulating Current
For an instance in a grid box, the overlap current is estimated by accumulating the timing-
window-based current across its neighboring cells.
The command scans all timing windows from smallest to biggest, and accumulates current
on the way as time passes by. Use the information to determine how many cells are
switching simultaneously and how much time shift to apply when shifting timing windows
for voltage drop reduction.
Fusion Compiler™ User Guide
W-2024.09-SP3
985

<!-- page 986 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Voltage Hotspot Analysis
Feedback
Assume the design has three instances with current as follows:
As shown in the following report, the accumulated current on point 2.0 is from inst2 and
inst3, and does not include the current from inst1.
inst1 [0.0 2.0] current 0.11
inst2 [1.0 2.5] current 0.22
inst3 [2.0 3.0] current 0.33
See Also
•
Generating Hotspots
•
Removing Hotspots
•
Voltage Hotspot Analysis Examples
Removing Hotspots
The tool saves the generated hotspot data in memory. If you want to generate hotspots
for other nets in another run, you need to remove the previously generated hotspot data
from memory with the remove_hot_spots  command before proceeding to another hotspot
analysis run.
For example, if you have run the generate_hot_spots  command on the VDD net, you
must first remove the hotspot data for the VDD net before generating hotspots for other
nets.
Fusion Compiler™ User Guide
W-2024.09-SP3
986

<!-- page 987 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Voltage Hotspot Analysis
Feedback
See Also
•
Generating Hotspots
•
Reporting Hotspots
•
Voltage Hotspot Analysis Examples
Voltage Hotspot Analysis Examples
This topic provides examples about how to use the hotspot analysis capability to identify
the root cause of voltage violations.
Cells with overlapping timing windows might switch at the same time, leading to high
voltage drops. Figure 225  shows how to identify if the cell has overlapping timing windows.
Fusion Compiler™ User Guide
W-2024.09-SP3
987

<!-- page 988 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Voltage Hotspot Analysis
Feedback
Figure 225
Checking High Voltage Drop Caused by Overlapping Timing Window (I)
Next, run the report_hot_spots  command with the -index  option to find which grid
has overlapping timing windows that contribute to large current. As shown in Figure 226,
when the -index  option is set to 5, the grid 5 is reported with small total current. When
the -index  option is set to 2, the grid 2 is reported with large total current. In this case,
overlapping time windows contribute to the high effective voltage drop in grid 2.
Fusion Compiler™ User Guide
W-2024.09-SP3
988

<!-- page 989 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Querying Attributes
Feedback
Figure 226
Checking High Voltage Drop Caused by Overlapping Timing Window (II)
See Also
•
Generating Hotspots
•
Reporting Hotspots
•
Removing Hotspots
Querying Attributes
When rail analysis or missing via checking is complete, use the get_attribute  attribute
to query the results stored in the RedHawk working directory. You can query the attributes
shown in Table 76, which are specific to the rail analysis results.
Table 76
Rail Result Object Attributes
Object
Attributes
Cell
static_power
Fusion Compiler™ User Guide
W-2024.09-SP3
989

<!-- page 990 -->

Chapter 14: RedHawk and RedHawk-SC Fusion
Querying Attributes
Feedback
Table 76
Rail Result Object Attributes  (Continued)
Object
Attributes
Pin
static_current
peak_current
static_power
switching_power
leakage_power
internal_power
min_path_resistance
voltage_drop
average_effective_voltage_drop_in_tw
max_effective_voltage_drop
(=effective_voltage_drop)
max_effective_voltage_drop_in_tw
min_effective_voltage_drop_in_tw
effective_resistance
The following example retrieves the effective_voltage_drop  attribute for the cellA/VDD
pin.
fc_shell> get_attribute [get_pins cellA/VDD] effective_voltage_drop
-0.02812498807907104
The following example retrieves the static_power  attribute for the cellA cell.
fc_shell> get_attribute [get_cells cellA] static_power
2.014179968645724e-05
Fusion Compiler™ User Guide
W-2024.09-SP3
990
