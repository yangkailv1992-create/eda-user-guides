# 13 Thermal Analysis Using Kelvin


<!-- page 899 -->

Feedback
13
Thermal Analysis Using Kelvin
Kelvin is a thermal solution that provides flexibility and customization in thermal analysis.
It allows you to control the trade-off between accuracy and runtime by specifying the
number of grids, making it adaptable to different design requirements and computational
resources. Additionally, Kelvin supports multi-scenario thermal analysis, enabling
evaluation of thermal behaviors across various operating conditions.
Supporting Flows in Kelvin
The availability of multiple flows ensures that the tool caters to a wide range of design
requirements, from simple to highly complex designs. Each flow is optimized for specific
scenarios, which helps achieve the best performance, power, and area (PPA) while
meeting thermal and timing constraints.
Basic Flow
•
Opening the Library and Block:
open_lib
open_block
•
Setting Application Options:
Note:
The following application options have defaults and do not need to be
explicitly set unless customization is required.
◦
Thermal Engine:
set_app_options -name thermal.engine -value helios(default) /compact
◦
Grid Resolution:
set_app_options -name thermal.grid_resolution -value {100 100}
The unit of grid-size is Micrometer.
◦
Heat Transfer Rate:
set_app_options –name thermal.heat_transfer_rate –value {10000.0 0}
Fusion Compiler™ User Guide
W-2024.09-SP3
899

<!-- page 900 -->

Chapter 13: Thermal Analysis Using Kelvin
Supporting Flows in Kelvin
Feedback
◦
Thermal Database:
set_app_options –name thermal.database –value THERMAL_DATABASE
◦
Thermal Tech File:
Note:
The thermal.tech_file  must be provided. It wont be generated in
memory.
set_app_options –name thermal.tech_file –value TECH_FILE
•
If the following files are available, they can be specified. Otherwise, they are generated
in memory (Optional):
◦
Power Profile:
set_app_options –name thermal.power_profile –value POWER_PROFILE
◦
Metal Profile:
set_app_options –name thermal.metal_profile –value METAL_PROFILE
•
Running Thermal Analysis:
analyze_thermal
Design Block With Macro Model
This flow builds upon the basic flow and includes additional options for design block with
macro model.
•
Opening the Library and Block:
open_lib
open_block
•
Setting Application Options:
Note:
The following application options have defaults and do not need to be
explicitly set unless customization is required.
◦
Thermal Engine:
set_app_options -name thermal.engine -value helios (default)/Compact
◦
Grid Resolution:
set_app_options -name thermal.grid_resolution -value {100 100}
Fusion Compiler™ User Guide
W-2024.09-SP3
900

<!-- page 901 -->

Chapter 13: Thermal Analysis Using Kelvin
Supporting Flows in Kelvin
Feedback
The unit of grid-size is Micrometer.
◦
Heat Transfer Rate:
set_app_options –name thermal.heat_transfer_rate –value {10000.0 0}
Note:
Providing a customized heat transfer rate is recommended, even though
the tool defaults to predefined settings.
◦
Thermal Database:
set_app_options –name thermal.database –value THERMAL_DATABASE
◦
Thermal Tech File:
Note:
The thermal.tech_file  must be provided. It wont be generated in
memory.
set_app_options –name thermal.tech_file –value TECH_FILE
•
If the following files are available, they can be specified. Otherwise, they are generated
in memory (Optional):
◦
Power Profile:
set_app_options –name thermal.power_profile –value POWER_PROFILE
◦
Metal Profile:
set_app_options –name thermal.metal_profile –value METAL_PROFILE
•
Static Thermal Analysis with Macro Model:
For the block design with macro model, you can specify additional application options
for block-level power and metal profiles:
◦
Specifying power values for all macros on design:
Note:
Unit is watt.
set_app_options –name thermal.hier_block_power_profile –value "
Instance-Block-A 0.01 \
Instance-Block-B 0.03 \
.
"
Fusion Compiler™ User Guide
W-2024.09-SP3
901

<!-- page 902 -->

Chapter 13: Thermal Analysis Using Kelvin
Supporting Flows in Kelvin
Feedback
◦
Specifying metal density for all macros on design:
Note:
Full metal density is 1.
set_app_options –name thermal.hier_block_metal_profile –value "
MASTER_BLOCK_x 0.1 \ #metal density 10%
MASTER_BLOCK_Y 0.3 \ #metal density 30%
•
Running Thermal Analysis:
analyze_thermal
Compact Model Flow
The compact model flow for thermal analysis is designed for scenarios where a simplified
thermal model is sufficient. This flow uses a compact thermal model file and provides
options for customization, while some settings have defaults.
Note:
Ensure you have the appropriate compact model file to proceed with this flow.
•
Opening the Library and Block:
open_lib
open_block
•
Setting Application Options:
◦
Thermal Engine:
set_app_options -name thermal.engine -value compact
◦
Thermal Database:
set_app_options –name thermal.database –value THERMAL_DATABASE
•
If the following files are available, they can be specified. Otherwise, they are generated
in memory (Optional):
◦
Power Profile:
set_app_options –name thermal.power_profile –value POWER_PROFILE
Fusion Compiler™ User Guide
W-2024.09-SP3
902

<!-- page 903 -->

Chapter 13: Thermal Analysis Using Kelvin
Supporting Flows in Kelvin
Feedback
•
Setting Compact Model-Specific Options:
◦
Compact Model File (Mandatory):
set_app_options -name thermal.compact_model_file -value 
COMPACT_TECH_FILE
◦
Use Layout Information:
set_app_options -name thermal.use_layout -value true / false
•
Running Thermal Analysis:
analyze_thermal
Note:
•
The thermal.compact_model_file  application option is mandatory for this
flow and must be specified.
•
The thermal.use_layout  application option determines whether layout
information is used in the analysis. It is:
◦
set to true  to include layout information.
◦
set to false  to exclude layout information.
•
This flow does not require a metal profile, grid resolution, and heat transfer
rate application options, thereby simplifying the setup compared to other
thermal analysis flows.
Multicorner-Multimode Flow
The Multicorner-Multimode (MCMM) flow for thermal analysis is designed to handle
different combinations of modes and corners, providing flexibility and accuracy for complex
designs.
•
Opening the Library and Block:
open_lib
open_block
•
Setting Application Options:
Note:
The following application options have defaults and do not need to be
explicitly set unless customization is required.
Fusion Compiler™ User Guide
W-2024.09-SP3
903

<!-- page 904 -->

Chapter 13: Thermal Analysis Using Kelvin
Supporting Flows in Kelvin
Feedback
◦
Thermal Engine:
set_app_options -name thermal.engine -value helios (default)/compact
◦
Grid Resolution:
set_app_options -name thermal.grid_resolution -value {100 100}
The unit of grid-size is Micrometer.
◦
Heat Transfer Rate:
set_app_options –name thermal.heat_transfer_rate –value {10000.0 0}
Note:
Providing a customized heat transfer rate is recommended, even though
the tool defaults to predefined settings.
◦
Thermal Database:
set_app_options –name thermal.database –value THERMAL_DATABASE
•
Defining Modes, Corners, and Scenarios.
Create the modes, corners, and scenarios for the MCMM flow:
◦
Create Mode M1 and Corner C1, then combine them into Scenario S1:
create_mode M1
create_corner C1
create_scenario -name S1 -mode M1 -corner C1
◦
Create Mode M2 and Corner C2, then combine them into Scenario S2:
create_mode M2
create_corner C2
create_scenario -name S2 -mode M2 -corner C2
•
Setting Current Scenarios and Loading Constraints:
◦
Set the current scenario to S1 and load its corresponding SDC file:
current_scenario S1
read_sdc S1.sdc
◦
Set the current scenario to S2 and load its corresponding SDC file:
current_scenario S2
read_sdc S2.sdc
•
Setting Thermal Scenario Status
Fusion Compiler™ User Guide
W-2024.09-SP3
904

<!-- page 905 -->

Chapter 13: Thermal Analysis Using Kelvin
Displaying Maps in GUI
Feedback
Activate the thermal scenarios for analysis:
set_scenario_status –thermal true [get_scenarios S1] -active true
set_scenario_status –thermal true [get_scenarios S2] -active true
•
Setting Thermal Scenario Details:
Specify additional details for each thermal scenario, such as power profile, metal
profile, and ITF file:
Note:
Only power_profile  and metal_profile  are optional; the -itf  is required.
◦
For Scenario S1:
set_thermal_scenario -name S1 -power_profile XXX.pwr -metal_profile 
XXX.metal -itf XXX.itf
◦
For Scenario S2:
set_thermal_scenario -name S2 -power_profile XXX.pwr -metal_profile 
XXX.metal -itf XXX.itf
•
Running Thermal Analysis:
◦
Analyze specific scenarios:
analyze_thermal -scenarios { S1 S2 }
◦
Analyze all scenarios:
analyze_thermal
Displaying Maps in GUI
The .spr  file is a specific file format used to store thermal profile data, which is used for
visualization in the GUI as a thermal profile map. The process involves loading the .spr 
file into the GUI and displaying the thermal map.
Execute the following commands to perform the respective functionalities:
•
Start the GUI using the start_gui  command.
•
Display the Thermal Profile Map by executing the following command:
gui_show_map -window [gui_get_current_window -types Layout -mru] -map 
{thermal_profile} -show {true}
Fusion Compiler™ User Guide
W-2024.09-SP3
905

<!-- page 906 -->

Chapter 13: Thermal Analysis Using Kelvin
Reporting Thermal Results
Feedback
or by selecting Thermal Profile from the Map Mode in the GUI as shown:
•
You can also use the analyze_thermal  command to perform thermal analysis and
load the resulting thermal profile map into the GUI.
To reopen an existing THERMAL_DATABASE  and support reopening a single scenario after
running the MCMM flow, you can use the open_fusion_thermal_result  command with
the -result  option to specify the required scenario.
For example:
open_fusion_thermal_result -result {S1}
Reporting Thermal Results
You can use the report_thermal_qor  command to generate a report of the thermal
analysis results for a design.
Given is the syntax:
report_thermal_qor –threshold Temperature_Value –scenario {scenario_name}
Fusion Compiler™ User Guide
W-2024.09-SP3
906

<!-- page 907 -->

Chapter 13: Thermal Analysis Using Kelvin
Reporting Thermal Results
Feedback
•
-threshold Temperature_Value:Specifies the temperature threshold in Celsius.
Only results with temperatures above this threshold are included in the report.
•
-scenario {scenario_name}: Specifies the scenario for which the thermal results are
to be reported. A scenario typically represents a specific operating condition or mode of
the design.
The following is an example:
report_thermal_qor –threshold 35.9 -scenario FUNC_0.85V_SETUP
The tool now processes the thermal analysis results and generates a report based on the
specified threshold and scenario. This helps identify hotspots or areas of concern in the
design.
If you want to include detailed information about specific instances in the design, add the
-instance  option. For example:
report_thermal_qor –threshold 35.9 -scenario FUNC_0.85V_SETUP -instance
This provides a more granular view of the thermal results, showing data for individual
instances.
Fusion Compiler™ User Guide
W-2024.09-SP3
907
