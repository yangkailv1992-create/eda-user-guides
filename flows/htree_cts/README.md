# htree_cts — FC H-tree (regular MSCTS) flow

H-tree-only global clock tree flow per FC User Guide W-2024.09-SP3 (CTS chapter p.427-453).

Structure: clock root → H-tree → tap drivers → local subtrees (regular CTS). No clock mesh.

## Usage
Edit the `<<< >>>` settings at the top of `htree_flow.tcl` (clock name, tap grid, lib cells,
layers, NDR), then source it after placement is complete:

```tcl
source htree_flow.tcl
```

## Key steps
1. NDR for H-tree routes
2. MV/EM app options (cts.multisource.*)
3. Restrict CTS lib cells to clock drivers
4. `set_regular_multisource_clock_tree_options` + `synthesize_regular_multisource_clock_trees`
   (two stages: tap_synthesis + htree_synthesis)
5. `set_multisource_clock_tap_options` + `synthesize_multisource_clock_taps` (sink redistribution)
6. `clock_opt -from build_clock -to route_clock` (local subtrees)
7. `report_clock_qor` analysis

## Verified: No (command names from manual; lib cell names/layers are placeholders)
