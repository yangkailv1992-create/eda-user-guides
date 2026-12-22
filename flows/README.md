# flows

User-provided backend flow scripts (Tcl, Makefile, setup files) for Fusion Compiler / ICC2 and related tools.
The `fc_skill` Devin skill reads `flows/index.md` first and uses these scripts as the reference when writing or reviewing scripts.

## Layout
```
flows/
  index.md                     # one row per script
  <flow_name>/                 # e.g. fc_ref_flow, my_block_flow
    README.md                  # tool versions, how to run, stage order, required variables
    <NN_stage>.tcl             # e.g. 00_setup.tcl 02_floorplan.tcl 05_cts.tcl
    procs/ utils/              # shared procs, optional
```

## Rules
- Store scripts as provided; do not reformat. Fixes go in separate commits.
- Remove or replace confidential paths, PDK names and IP names before committing if required.
- Every new script gets a row in `index.md`.
