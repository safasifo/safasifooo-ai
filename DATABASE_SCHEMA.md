# Database

SQLite through Drift, schema version 2, in `lib/data/db.dart`. Foreign keys are on. Times are microseconds. Video and pictures are files; `media.relative_path` points to them.

| Table | Holds |
|---|---|
| `trip` | One recording, survey or photo. `active_run_id` names the results in use. `is_demo` marks samples. |
| `segment` | One video clip. `start_us` is its place on the trip timeline. `continuity_id` joins clips recorded without a break. |
| `clock_anchor` | Pairs of host clock and UTC time per clip |
| `media` | File paths, size, rotation, status |
| `fix` | GPS positions. Rejected ones stay, marked `valid = 0`. |
| `model` | Model name, version, SHA-256, labels, licence |
| `analysis_run` | One pass of a model over a trip, with its settings |
| `frame` | Each analysed video frame, also when nothing was found |
| `track` | One object followed over frames |
| `detection` | One box, normalised 0 to 1 in the upright picture |
| `observation` | An object linked to the **camera position**, with method, age and quality |
| `asset_revision` | Manual corrections. Only ever added to, so undo and history work. |
| `event` | Pause, notes, waypoints, warnings |
| `import_cursor` | How far each journal has been read |
| `pending_delete` | Files still to remove after a trip is deleted |
| `preference` | Settings |

A new analysis writes a new run. The trip switches to it in one transaction when it is complete, so old results stay until then. Corrections are kept apart from runs.

To change the schema, raise `schemaVersion`, add a step to `onUpgrade` and run `dart run build_runner build`.
