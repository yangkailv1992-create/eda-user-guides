# About This User Guide


<!-- page 29 -->

Feedback
About This User Guide
The Synopsys Fusion Compiler  tool provides a complete netlist-to-GDSII or netlist-to-
OASIS® design solution, which combines proprietary design planning, physical synthesis,
clock tree synthesis, and routing for logical and physical design implementation throughout
the design flow.
This guide describes the Fusion Compiler  implementation and integration flow. For more
information about the Fusion Compiler  tool, see the following companion volumes:
•
Library Manager User Guide
•
Fusion Compiler  Design Planning User Guide
•
Fusion Compiler  Data Model User Guide
•
Fusion Compiler  Timing Analysis User Guide
•
Fusion Compiler  Graphical User Interface User Guide
•
Fusion Compiler  Multivoltage User Guide
•
Fusion Compiler  Power Analysis User Guide
This user guide is for design engineers who use the Fusion Compiler  tool to implement
designs.
To use the Fusion Compiler  tool, you need to be skilled in physical design and synthesis
and be familiar with the following:
•
Physical design principles
•
The Linux operating system
•
The tool command language (Tcl)
This preface includes the following sections:
•
New in This Release
•
Related Products, Publications, and Trademarks
•
Conventions
•
Customer Support
•
Statement on Inclusivity and Diversity
Fusion Compiler™ User Guide
W-2024.09-SP3
29

<!-- page 30 -->

About This User Guide
New in This Release
Feedback
New in This Release
Information about new features, enhancements, and changes, known limitations, and
resolved Synopsys Technical Action Requests (STARs) is available in the Fusion Compiler
Release Notes on the SolvNetPlus site.
Related Products, Publications, and Trademarks
For additional information about the Fusion Compiler  tool, see the documentation on the
Synopsys SolvNetPlus support site at the following address:
https://solvnetplus.synopsys.com
You might also want to see the documentation for the following related Synopsys products:
•
Design Compiler®
•
IC Validator
•
PrimeTime®  Suite
•
StarRC™
Conventions
The following conventions are used in Synopsys documentation.
Convention
Description
Courier
Indicates syntax, such as write_file
Courier italic
Indicates a user-defined value in syntax, such as
write_file design_list
Courier bold
Indicates user input—text you type verbatim—in examples, such
as
prompt> write_file top
Purple
• Within an example, indicates information of special interest.
• Within a command-syntax section, indicates a default, such as
include_enclosing = true  | false
[ ]
Denotes optional arguments in syntax, such as
write_file [-format fmt]
Fusion Compiler™ User Guide
W-2024.09-SP3
30

<!-- page 31 -->

About This User Guide
Customer Support
Feedback
Convention
Description
...
Indicates that arguments can be repeated as many times as
needed, such as
pin1  pin2 ... pinN.
|
Indicates a choice among alternatives, such as
low | medium | high
\
Indicates a continuation of a command line.
/
Indicates levels of directory structure.
Bold
Indicates a graphical user interface (GUI) element that has an
action associated with it.
Edit > Copy
Indicates a path to a menu command, such as opening the Edit
menu and choosing Copy.
Ctrl+C
Indicates a keyboard combination, such as holding down the Ctrl
key and pressing C.
Customer Support
Customer support is available through SolvNetPlus.
Accessing SolvNetPlus
The SolvNetPlus site includes a knowledge base of technical articles and answers to
frequently asked questions about Synopsys tools. The SolvNetPlus site also gives you
access to a wide range of Synopsys online services including software downloads,
documentation, and technical support.
To access the SolvNetPlus site, go to the following address:
https://solvnetplus.synopsys.com
If prompted, enter your user name and password. If you do not have a Synopsys user
name and password, follow the instructions to sign up for an account.
If you need help using the SolvNetPlus site, click REGISTRATION HELP in the top-right
menu bar.
Contacting Customer Support
To contact Customer Support, go to https://solvnetplus.synopsys.com.
Fusion Compiler™ User Guide
W-2024.09-SP3
31

<!-- page 32 -->

About This User Guide
Statement on Inclusivity and Diversity
Feedback
Statement on Inclusivity and Diversity
Synopsys is committed to creating an inclusive environment where every employee,
customer, and partner feels welcomed. We are reviewing and removing exclusionary
language from our products and supporting customer-facing collateral. Our effort also
includes internal initiatives to remove biased language from our engineering and working
environment, including terms that are embedded in our software and IPs. At the same
time, we are working to ensure that our web content and software applications are usable
to people of varying abilities. You may still find examples of non-inclusive language in our
software or documentation as our IPs implement industry-standard specifications that are
currently under review to remove exclusionary language.
Fusion Compiler™ User Guide
W-2024.09-SP3
32
