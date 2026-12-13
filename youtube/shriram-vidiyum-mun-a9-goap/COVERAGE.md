# Coverage: which evidence backs each beat

Film `exports/shriram-vidiyum-mun-a9-goap.mp4` (git-ignored; OneDrive), 363.69 s, 3840×2160, 30 fps.
Game revision in the capture and code cards: `171812d` (`evidence/capture_revision.txt`; `git status --porcelain godot` was empty).
The capture is one windowed Movie Maker run at 30 fps, 1280×720 (the window's size; upscaled to 4K), driven by
`tools/capture_a9_goap.gd` (keys through `Input.parse_input_event`; LoopState test hooks logged per frame).

| Beat | Title | Seconds | On-screen label | Source |
|---|---|---|---|---|
| B00 | Walker opening | 29.28 | CONSTRUCTED · drawn card | drawn card |
| E01 | EXPLAIN · What GOAP is | 28.50 | CONSTRUCTED · drawn card | drawn card |
| E02 | EXPLAIN · Why games use it | 27.30 | CONSTRUCTED · drawn card | Orkin, GDC 2006 (SOURCES.md) |
| E03 | EXPLAIN · Why Advay | 20.39 | CONSTRUCTED · drawn card | CHANGE-BRIEF.md Parts A / B / C (quoted) |
| E04 | EXPLAIN · The learner and the objectives | 32.72 | CONSTRUCTED · drawn card | CHANGE-BRIEF.md Parts A / B / C (quoted) |
| S01 | SHOW · Loop 1: the midnight plan | 22.91 | SCRIPTED-INPUT CAPTURE · real slice, F9 on · keys + test hooks · revision 171812d · last frame held 11.9 s | capture/a9_goap.avi frames 34-365 (1.13-12.17 s); log rows in evidence/a9_goap_frames.txt |
| S02 | SHOW · Loop 1: 1:40 and dawn | 14.38 | SCRIPTED-INPUT CAPTURE · real slice, F9 on · keys + test hooks · revision 171812d · last frame held 0.4 s | capture/a9_goap.avi frames 365-785 (12.17-26.17 s); log rows in evidence/a9_goap_frames.txt |
| S03 | SHOW · Key lines: cheapest first | 17.88 | CODE · read from the file at render · revision 171812d | godot/ai/goap_planner.gd:14-33 |
| S04 | SHOW · Loop 2: Hari's promise | 14.57 | SCRIPTED-INPUT CAPTURE · real slice, F9 on · keys + test hooks · revision 171812d · last frame held 2.5 s | capture/a9_goap.avi frames 785-1147 (26.17-38.23 s); log rows in evidence/a9_goap_frames.txt |
| S05 | SHOW · Key lines: the refusal | 14.68 | CODE · read from the file at render · revision 171812d | godot/ai/advay_ai.gd:21-21 + godot/ai/advay_ai.gd:84-100 |
| S06 | SHOW · Loop 2: refused, replan, sulk | 16.19 | SCRIPTED-INPUT CAPTURE · real slice, F9 on · keys + test hooks · revision 171812d · last frame held 1.7 s | capture/a9_goap.avi frames 1147-1581 (38.23-52.70 s); log rows in evidence/a9_goap_frames.txt |
| S07 | SHOW · Key lines: same clock event | 19.95 | CODE · read from the file at render · revision 171812d | godot/autoload/loop_state.gd:169-175 + godot/autoload/loop_state.gd:186-189 |
| S08 | SHOW · The price | 28.77 | CONSTRUCTED · drawn card | logs/a9/cost_goap_run1-3.log (numbers as printed by godot/tests/cost_goap.gd) |
| TRY | TRY · PLACEHOLDER | 10.62 | CONSTRUCTED · drawn card | PLACEHOLDER (not yet filled) |
| C01 | What the checks prove | 18.52 | CONSTRUCTED · drawn card | logs/a9-after (pins 11/11, rules 20/20, overlay 9/9) |
| TRYOUT | TRYOUT · PLACEHOLDER | 8.19 | CONSTRUCTED · drawn card | PLACEHOLDER (not yet filled) |
| C02 | Next step · who did what · revision | 21.21 | CONSTRUCTED · drawn card | drawn card |
| V01 | Verdict | 7.96 | CONSTRUCTED · drawn card | drawn card |
| Y01 | Your turn | 8.28 | CONSTRUCTED · drawn card | drawn card |
| O01 | Outro | 1.39 | CONSTRUCTED · drawn card | drawn card |
