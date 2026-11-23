# Components covered (see gamedev-evidence.json)

| Component | Beats | Files (godot/) |
|---|---|---|
| walk (sprite clip, loops) | B02, B10, B11 | assets/art/hari/walk_sheet.png, walk_1..4.png, animations/walk_right.tres, walk_left.tres, hari_clips.tres, tools/bake_hari_clips.gd, scenes/slice.tscn |
| flinch (rig clip, commits) | B02, B08, B09, B14, B15 | assets/art/hari/startled*.png, animations/startled.tres, hari_clips.tres, tools/bake_hari_clips.gd, previews/hari_anim_preview.*, scenes/slice.tscn |
| state (adapter, authority, clocks) | B05, B06, B07, B12, B13 | scenes/hari_anim_state.gd, scenes/hari.gd, autoload/story.gd, scenes/slice.gd, animations/hidden.tres, scenes/slice.tscn |
| tests | B03, B04, B16 | tests/test_a7_clips_readback.gd, test_a7_state.gd, test_a7_pins.gd, tests/harness.gd |

Outside godot/ and shown by name only: `scripts/pack_hari_walk.py`, `scripts/split_hari_startled.py` (the art scripts),
`logs/a7-*` (recorded runs), `captures/startled/r0|r1/` (Shriram's FIXTURE strips). Everything else under godot/ is an
earlier-assignment file, listed as an exclusion with its reason.
