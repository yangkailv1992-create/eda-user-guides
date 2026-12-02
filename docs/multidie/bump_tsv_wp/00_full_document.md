# full_document


<!-- page 1 -->

WHITE PAPER
synopsys.com
Overview
Multi-die design along with advanced packaging have become critically important to meet
challenging PPA requirements for AI, HPC, and automotive chips. Multi-die design requires
additional specialized methodologies and design steps in comparison to single-die design.
One of the most critical steps in design implementation is interconnectivity planning.
Multi-die designs require large numbers of high-speed signal connections between dies,
often involving standardized interfaces such as high-bandwidth memory (HBM) and universal
chiplet interconnect express (UCIe). In addition to the standard die-to-die interfaces through
interposers, there are hundreds of thousands to millions of connections between stacked dies and
die-interposer boundaries, along with the interposer-substrate boundary.  As the number of dies in
a complex design increases, the die-to-die connectivity correspondingly increases in complexity.
In a multi-die design logical and physical interconnectivity between dies (or a die and interposer
or other substrate) is achieved through microbumps or hybrid bonding pads between contacting
dies. Today’s multi-die designs can have hundreds of thousands or millions of bumps, and
this number will be increasing dramatically in the future, as hybrid bonding technology greatly
reduces the pitch between connections, allowing for a greater number of inter-die connections.
This white paper explains how Synopsys’ 3DIC Compiler streamlines and automates bump and
TSV planning, visualization, and analysis for complex multi-die designs, enabling design teams
to efficiently manage millions of interconnects, improve productivity, and accelerate time-to-
market for advanced AI, HPC, and automotive chips.
Bump Planning Challenges
The planning of large numbers of bumps and die-to-die connectivity has traditionally been manual,
tedious, time-consuming, and error prone. It is difficult to make modifications as the design
changes during development, as any changes to a bump plan impacts not only the die containing
the bump, but also its contacting die. A bump change in one die not propagating through the
design to other dies/interposers may not be caught until it's too late. And, when part of a silicon
interposer or organic substrate design bump plan changes, it can impact die-to-die routability,
routing quality of results (QoR), or design rules.
Bump planning consists of:
•	 Creation
•	 Placement
•	 Signal or power/ground (PG) net connections
•	 Copying die bumps to a contacting die (completing die-to-die connectivity)
•	 Design rule checking
Author
Frank Malloy
How to Create Efficient Bump and
TSV Plans for Multi-Die Designs

<!-- page 2 -->

2
In EDA tools, bumps are typically represented as special standard cells. They reside on either the front side of a die (typically
connecting to other dies) or the back side of a die (typically connecting to a package substrate).
In addition to planning bumps, through silicon vias (TSVs) that connect packages to base dies through back side bumps must also
be planned. Finally, sufficient power and ground bumps must be planned and connected to power delivery networks (PDNs) to ensure
sufficient power delivery to the dies, meeting IR-drop constraints.
As designs progress, bump planning inevitably becomes an iterative process.
Many designers still use basic graphical tools such as Excel or Visio to plan their bumps. This worked well for single-die
flip-chip designs with at most a few thousand connections but cannot scale to million-bump multi-die designs. Figure 1 illustrates
spreadsheet-based bump planning, showing bumps defined as spreadsheet cell data, along with the resulting die bumps created
in an EDA software tool.
Figure 1: Spreadsheet-based bump planning
Automated Bump Planning
For modern and future multi-die designs, more advanced planning capabilities in EDA tools are required. Instead of planning
bumps after die implementations are complete or close to complete, planning ideally should occur during early design exploration
or prototyping. This is critical, since bump plans for each die can help determine the optimal multi-die physical floorplan–how dies
are placed relative to each other as well as their orientation. Having a solid bump plan before detailed implementation and place and
route can also help in the logical and physical design; for example, assisting an automatic placer to place the driver and load logic
close to the pre-placed bumps, reducing resistance-capacitance (RC) delays and improving routability and overall routing QoR.
To scale a multi-die design to include millions of bump connections requires a more automated planning solution, which is ideally
part of a unified design and implementation platform instead of a simple planning tool. Since bump planning needs to be part of
the die prototyping process, engineers should be able to plan bumps and bump connectivity without requiring logically or physically
complete die designs, or even foundry technology-specific data. Bump plans can then be reused or applied to different designs
regardless of the silicon technology used.
Die and multi-die designers need to plan large numbers of bumps quickly and efficiently, and provide initial bump input specifications
in a flexible way, supporting multiple formats:
•	 Interactively, through a GUI
•	 Excel spreadsheet
•	 Column-separated values (CSV) table
•	 Design Exchange Format (DEF)
•	 3Dblox

<!-- page 3 -->

3
Conversely, bump plans should be able to be exported in multiple output formats as well. Figure 2 illustrates exporting an existing
bump map from an EDA tool to a CSV table and Excel spreadsheet.
Graphical Excel Spreadsheet
Output Bump CSV/Table
Bump Creation
Figure 2: Bump data import/export
Bump Region Planning
Bumps in a multi-die design reside on each die, contacting corresponding bumps on a facing die, interposer, or package substrate.
Bumps typically reside within defined regions–rectilinear areas on a die.  A separate region is often created based on a common
function of bumps within it, such as an IP PHY interface, and UCIe and HBM channel bump maps, etc. There may also be separate
regions for power and ground bumps. A die often contains many regions of varied sizes and shapes.
Regions can be efficiently planned as single units, with all member bumps in the region optionally following the same repeating
pattern, consisting of the constraints:
•	 Pitch value between bumps in the X and Y directions
•	 Bump stagger value by rows or columns
•	 Bump size
If a pattern is defined for a region, the bump planner can automatically create bumps to fill the defined region, complying with the
specified pattern constraints. If the location of a region changes during the design process, the bump locations within the region are
automatically and dynamically updated, whether it contains 100 or 500,000 bumps. If the default pitch or stagger is changed,
all bumps are instantly updated to reflect the new value.  A compact and efficient database model allows large numbers of bumps
to be created, removed, modified, and displayed quickly in a GUI window.
A bump region’s size or shape can be modified during the design process. With a powerful dynamic self-healing capability, bumps
contained within a resized region will always fill the region, with bumps removed or added as necessary to remain within the region’s
defined boundary. This is possible using an “infinite canvas” of bumps approach, where a region acts as a window into the bump
canvas. Figure 3 shows an example of a bump planning infinite canvas and a defined bump region.

<!-- page 4 -->

4
Pattern
Infinite canvas
Bump region (window)
Figure 3: Example of a bump region window
Bump regions do not always contain bumps that follow a specific and repeatable pattern. Designers must be able to create regions
of unstructured bumps–importing bumps with pre-defined specific coordinate locations per bump instead of repeating pattern
definitions. Both pattern-based and unstructured bump regions can be used as needed in creating a multi-die design, depending
on the design’s specific requirements.
Bump Assignment and Editing
Once bump regions are created on a die, a critical step in the design process is the optimal assignment of signals to the bumps.
After assignment, the physical design tool routes the actual signal nets between the bump and its connected logic. The logical
assignment of signals to bumps can be done manually by the die or multi-die designer, or through constraint-driven automatic
assignment, which considers routability and wirelength, not only within the target die, but also involving complete cross-die
paths. This can only be achieved when the assignment “sees” the complete multi-die design instead of only the die containing
the target bumps.
Figure 4 shows an example bump plan with 45-degree RDL routing to the bumps.
Figure 4: Example bump plan with 45-degree RDL routing

<!-- page 5 -->

5
While automatic bump-signal assignment is an important capability in an EDA tool, in many design scenarios explicit assignments
need to be made by the designer. Engineers need powerful and efficient manual assignment capabilities. Examples of these required
capabilities include:
•	 Assigning bus bit signals to sequential bumps by row or column
•	 Assigning repeating patterns of signals, such as an array of alternating power and ground assignments
•	 Copying/pasting assignment patterns
In addition to signal assignments, multi-die designers need to be able to quickly make edits to bump regions as designs are refined
and modified as part of normal feasibility, prototyping, and design implementation. Examples of common changes to bumps
within a region:
•	 Adding or deleting bumps
•	 Moving, copying, pasting bumps
•	 Modifying the pitch/spacing
•	 Modifying the assignments
For region changes:
•	 Growing/shrinking the size
•	 Changing the shape
•	 Changing the orientation (rotation)
•	 Moving the region
•	 Anchoring the region to a design object
Another key capability for planning bumps is the ability to push bump regions up or down the logical or physical hierarchy contained
within the die. This is important because bumps often are planned and included as part of IP designs (for example an HBM PHY),
and when instantiated in a die it is helpful to propagate the bumps to the die’s top level. Conversely, sometimes it’s best to plan
bumps from a die top-level perspective, then push the bump regions into a lower-level hierarchical block.
Mirroring Bumps
A silicon die is one part of a multi-die design. When bumps on a die have been planned, the designer must ensure that every bump
makes proper physical and electrical contact to the corresponding bump on its contacting die (or interposer or package).
The designer needs to consider the exact placement and orientation of the dies to ensure proper die-to-die bump alignment.
Managing this for hundreds of thousands or millions of bumps is error prone. If a die’s placement is changed during the design
process, the bump locations on the contacting die are out of date must be moved accordingly.
Automatic bump mirroring ensures perfect bump-to-bump alignment by copying (“mirroring”) bumps from a die to its contacting die,
computing the correct coordinates for each bump on the target die, considering the source die bump patterns. This is possible as the
mirroring function has visibility into the entire multi-die design and die-to-die connectivity. Automatic mirroring provides a “correct by
construction” solution, guaranteeing error-free bump alignment.
ECO and Bump Rule Checking
In addition to the initial planning of bump regions, designers need engineering change order (ECO) capabilities to make and track
changes to bump plans. This is especially important because a multi-die design involves a team of designers, including die designers,
package designer(s), and architect(s). A change in the bump plan for one die can impact other dies, die-to-die routing, and the
package, so it’s critical to be able to document and track bump ECOs and efficiently communicate ECOs to other designers, so the
design components all stay in sync.

<!-- page 6 -->

6
When making ECO changes to a bump plan, it’s important to track:
•	 Newly added bumps
•	 Removed bumps
•	 Bump location changes (moves)
•	 Signal assignment changes
Powerful and intuitive visualization of ECOs simplifies the tracking and verification of ECO changes made throughout a design cycle.
Figure 5 shows both a graphical visualization of bump changes and a spreadsheet-like table of changes, both employing color coding
to highlight the type of change.
Figure 5: Bump ECO graphical visualization and spreadsheet-like table
A last, critical step in bump planning is performing multi-die bump-related design rule checking, which includes:
•	 Bump-to-bump alignment within a specified tolerance
•	 Missing contacting bump
•	 Logical-physical consistency–bump signal connections must match the golden netlist
•	 Unconnected bump
•	 Bump metal layer correctness
This checking must be performed at the multi-die top level and not at the single die level, as all die-to-die connectivity, die placement
and orientation, etc. must be visible to the analysis tool.
A comprehensive, integrated multi-die-aware bump design rule check (DRC) capability in a multi-die physical implementation tool
is crucial to creating functionally correct designs. Catching bump errors early during design exploration and prototyping as well as
detailed implementation avoids potentially costly errors at later stages in the flow, such as during signoff physical verification,
where they are much more difficult and time consuming to correct.
TSV Planning
TSVs in a silicon die enable the connection of signals and power/ground from backside C4 bumps through the silicon substrate
to the device and routing layers of the die. TSVs are typically implemented in silicon interposer dies, with the backside contacting
the package, and the frontside contacting the top dies. Basically, TSVs enable package to multi-die design connectivity. Planning
TSVs is as important as planning bumps. TSVs can be planned concurrently with bumps or separately, depending on the designers’
methodology and design requirements.
Planning TSVs can be especially challenging, due to several factors:
•	 TSVs can be relatively large compared to normal silicon vias
•	 The insertion of TSVs during fabrication causes mechanical stress around active devices/standard cells close to the TSVs
•	 The minimum pitch required between TSVs is relatively large
•	 The overall allowed TSV density is limited

<!-- page 7 -->

7
Typical strategies for planning TSVs are to place them in pre-defined regular row patterns or plan concurrently with backside C4
bumps, aligning the bump and TSV to minimize backside routing. Designers have also created standard cells that contain both C4
and TSV, simplifying the C4 and TSV planning and guaranteeing consistent alignment. Design tools need to be able to plan TSVs,
either concurrently or separately from bumps, and need to ensure correct C4-TSV connectivity.
Since TSVs are fairly large and require a cell and routing keep-out zone around them, they occupy significant area from a die’s
standard cell placement area, so it’s important to plan them carefully to minimize their impact on a die’s placement, timing QoR, etc.
The Synopsys Unified Exploration-to-Signoff Platform for Multi-Die Bump and TSV Planning
Synopsys’ 3DIC Compiler, built on the industry’s leading digital implementation platform and using a common fusion data model,
enables seamless migration to 2.5D and 3D heterogeneous integration. In a single environment, the platform allows analysis-
driven feasibility exploration, multi-die partitioning, and foundry technology selection for prototyping and floorplanning, with golden
signoff verification.
3DIC Compiler provides a powerful and comprehensive approach to bump and TSV planning. Through a philosophy of performing
early bump planning during the prototyping and design exploration phases, combined with a lightweight in-memory virtual model for
bumps and TSVs, designers can plan, create, and edit/modify millions of bumps quickly and visualize them instantly in 3D from the
full multi-die design perspective.
Automated bump mirroring and bump signal assignment capabilities in 3DIC Compiler mean less work for multi-die designers, and
guarantee correct-by-construction bump plans. 3DIC Compiler provides a built-in, dedicated multi-die design checker to catch over 60
types of violations early in the design flow, without having to go to an external signoff tool. Violations can be identified and highlighted
graphically in 2D and 3D views, with cross-probing between views.
3DIC Compiler provides flexibility in importing and exporting existing bump plans, whether it’s from a HBM or UCIe bump map, or
a reused design block or die. Bumps can be imported or exported through DEF, CSV, or Excel spreadsheets. Combined with powerful
ECO creation and reporting/visualization capabilities, it’s easy for multiple designers in a multi-die design team to collaborate and
share interconnect plans and accommodate changes across multiple dies.
Figure 6 shows a UCIe signal color-coded bump plan in 2D and 3D created in 3DIC Compiler.
Figure 6: UCIe bump planning in 3DIC Compiler

<!-- page 8 -->

07/02/25.SNPS1695350219--bump-tsv-planning-for-multi-die-designs-WP.
©2025 Synopsys, Inc. All rights reserved. Synopsys is a trademark of Synopsys, Inc. in the United States and other countries. A list of Synopsys trademarks is
available at http://www.synopsys.com/copyright.html . All other names mentioned herein are trademarks or registered trademarks of their respective owners.
Summary
Bump and TSV planning for a multi-die design is a critical, but tedious, time-consuming, iterative, and error prone step faced with
multiple challenges. Creating optimal, DRC-correct bump maps and die-to-die connectivity plans for millions of bumps over multiple
dies involving multiple designers is complex and critical to meet PPA targets and design schedules.
Synopsys’ 3DIC Compiler, a unified exploration-to-signoff platform, meets those challenges with powerful bump planning,
visualization, and analysis capabilities, increasing design engineer productivity and drastically cutting design time.
