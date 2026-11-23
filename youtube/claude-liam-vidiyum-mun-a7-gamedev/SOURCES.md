# Sources and provenance

Game source shown: git `b50089b`, the last commit touching godot/ or scripts/ (`git log -1 --format=%h -- godot scripts`,
recorded in `evidence/source-revision.txt`); godot/ content snapshot in beat_sheet.json `metadata.game.build_id`
(`tools/source_snapshot.py`). Later commits (2132c04, 9eda74e, be57779) change only docs, captures and logs. The
working tree's `godot/project.godot` and `godot/default_bus_layout.tres` were clean before the capture and after every
windowed and headless run of this film (`_qc/pre-capture-gitstatus.txt`; `git status --short` printed by
`tools/run_captures.sh` and `tools/rerun_a7_tests.sh`).

## Engine evidence
| File | Label in film | How it was made |
|---|---|---|
| `capture/a7_play.avi` (sha256 in `_qc/capture_sha256.txt`) | SCRIPTED INPUT | `tools/capture_a7_play.gd` (this film): the real `slice.tscn`, real Story, adapter, Animator and clips; E / D / A / P pressed and released with `Input.parse_input_event`; loop 2 started by the script call `LoopState.start_loop(2)` (labelled); windowed Movie Maker 30 fps, 1920×1080, Forward+ (Metal), no `--rendering-driver`. Per-frame log `evidence/a7_play_frames.txt`; AVI frame n lines up with log row n+1 (measured: AVI frame 177 is the first frame with the PAUSED overlay, log row 178 the first `paused true` row). Shown at the labelled speed (half speed in B11/B13). |
| `captures/startled/r0/strip_FIXTURE.png`, `captures/startled/r1/compare_r0_r1_FIXTURE.png` | FIXTURE, captured by Shriram | `godot/previews/hari_anim_preview.tscn` over the real slice, Movie Maker 30 fps (TUNING.md A7; commits 874d180, 2132c04). Shown as committed. |
| `logs/startled_r0_frames.log`, `logs/startled_r1_frames.log` | log lines, verbatim | the preview's per-frame print during Shriram's Movie Maker runs |
| `logs/test_a7_*`, `logs/a7-*` | HEADLESS LOG | recorded test runs (TEST-REPORT.md A7.1–A7.5) |
| `evidence/rerun/test_a7_*_60fps.log` | HEADLESS LOG, "re-run for this film" | `tools/rerun_a7_tests.sh`: the godot command of `scripts/run-test.sh`, headless, `--fixed-fps 60`, logs written into the reel so the repo's `logs/` is untouched. 19/19, 147/147, 102/102. |
| `evidence/terminal_*.png`, `evidence/table_*.png` | verbatim | `tools/make_media.py`: lines copied from the files above and rows from CHANGE-BRIEF.md / TUNING.md / TEST-REPORT.md / CLAUDE.md / startled.tres, located by anchor, with line numbers; capture-log rows show selected columns (labelled). |
| `evidence/sheet_sliced.png`, `evidence/rig_parts.png` | FILM ANNOTATION (Claude) | the committed `walk_sheet.png` with cell lines drawn by the film; the committed `startled_legs.png` / `startled_torso.png` apart and composited (torso in front). |

No frame of the ViralHog reference clip (CHANGE-BRIEF Part D, SOURCES.md A7) is in this film; it is mentioned only as
"could not be measured, and isn't shown".

## Who did what (A7)
- **Shriram:** chose both clips (from options Claude laid out); wrote CHANGE-BRIEF.md Parts A–L with ChatGPT's help
  ("subject to my review and approval"); approved E1–E5 after Claude's engine check; chose the step bob and start phase;
  captured every frame strip (startled r0, r1, r1b; walk r0); gave every verdict and play check, including the "pendulum" observation that drove r1;
  kept the hop Claude's r0 reading had flagged.
- **Claude Code:** brief §0 and headings; the Step 1 `claude -p` session (stopped at max turns) and the review that fixed
  its CLAUDE.md draft; `scripts/pack_hari_walk.py`, `scripts/split_hari_startled.py`, `godot/tools/bake_hari_clips.gd`,
  the clips, the adapter and the hari.gd/slice.gd wiring; every A7 test; the preview; the mutations; the r1 proposal and
  prediction. **This film** (scripts in `tools/`, the capture script, narration text and annotations) is Claude's.
- **Art:** the walk sheet and the rig parts are derived by committed scripts from Hari's FLUX.2 [klein] 4B art made
  under A2's rules (ASSET-LOG.md; SOURCES.md, model table: Apache 2.0). No new generated or downloaded art.
- **Voice:** Kokoro-82M `am_onyx` ("Liam"), local, $0. **Toolkit:** brutalist.art `godot-gamedev` (walker mode).
