# fc_alias

Fusion Compiler commands aliased to Innovus-style names. `source fc_alias.tcl`
in fc_shell (or add to the fc_shell startup file) so Innovus habits keep working
in FC/ICC2.

- `fc_alias.tcl`: `alias` mappings for common FC commands + a few helper procs.
- Stage: utility (runs at any stage in fc_shell).
- Verified: NO — target command names (`gui_select_objects`, `gui_deselect_all`,
  `gui_zoom_*`, `get_selection`, ...) depend on FC version; run `info commands`
  after `gui_start` and adjust. GUI aliases only work in a GUI session.
