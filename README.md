# walker-vidiyum-mun-shriram-a: Vidiyum Mun (விடியும் முன், "Before Dawn")

**CSYE 7270 Fall 2026 · current submission: Assignment 10, Final Project: From Brief to Export (tag `a10`; see
["Assignment 10"](#assignment-10-final-project-from-brief-to-export-tag-a10)).** Earlier tags: `a2` (art, sound, music),
`a3` (Blender models), `a5` (shaders and materials), `a6` (particles), `a7` (animation), `a8` (pitch film, see
[pitch/](pitch/README.md)), `a9` (GOAP for Advay, taught in [teach/](teach/)).
**Student:** Shriram Alagarasan · **Engine:** Godot 4.7.2.stable.official.ed1daf0bf (macOS) · **Renderer:** Forward+
(Metal on macOS; unchanged for export) · **Licence:** [LICENSE](LICENSE) (MIT for code, CC BY 4.0 for writing; third-party
and generated assets keep their own terms, see [SOURCES.md](SOURCES.md))

A time-loop mystery at the last party on a rich family's illegally fenced beach on ECR, Chennai. You play Hari, a
middle-class engineering student. Every dawn ends in tragedy and he wakes at 8 PM again, keeping only what he learned.
The finished build is **one level, two loops**: the pool deck from 8 PM to dawn, a title menu, a pause menu, saved
progress, and a macOS export. Advay decides with goal-oriented action planning (GOAP): he plans at midnight, after the
village boys humiliate him at the fence, and at 1:40 he goes for the car keys. Loop 1 ends in the crash; in loop 2 Hari
uses what he learned to keep the keys with Manikandan.

## Run it
**From source (any Mac with Godot 4.7.2):**
1. Install [Godot 4.7.2](https://godotengine.org/download) (standard build, no .NET needed).
2. Clone and import once (this builds the `.godot/` cache, which isn't committed):
   ```bash
   git clone https://github.com/ShriramAzhagarasan/walker-vidiyum-mun-shriram-a.git
   cd walker-vidiyum-mun-shriram-a
   GODOT=/Applications/Godot.app/Contents/MacOS/Godot   # or `godot` if it is on your PATH
   "$GODOT" --headless --path godot --import
   ```
3. Run: `"$GODOT" --path godot`, or open `godot/project.godot` in the editor and press **F5**. The title menu has
   **New night** (plays the ~30 s motion comic, then 8 PM), **Continue** (shown only when a save can be continued) and
   **Quit**. Arrow keys or Tab move the focus; Enter or Space presses.

**The exported macOS app** (Apple silicon or Intel; built from tag `a10`, see "Export" below):
1. Unzip `Vidiyum Mun.zip` and move `Vidiyum Mun.app` anywhere.
2. It is ad-hoc signed, not notarised, so macOS **Gatekeeper blocks the first open** (`spctl` reports "rejected",
   `evidence/a10/export/gatekeeper.txt`). Right-click the app → **Open** → **Open**. On newer macOS versions, if that
   offers no Open button: try to open it once, then System Settings → Privacy & Security → **Open Anyway**.
3. Saved progress lives in `~/Library/Application Support/Godot/app_userdata/Vidiyum Mun/progress.json`.

## Controls
| Key | Action |
|---|---|
| **W A S D** / arrow keys | Walk (camera-relative) |
| **E** / **Space** | Talk, advance dialogue, pick a choice (W/S to move between choices) |
| **Hold T** | Fast-forward the night (×8) |
| **Esc** / **P** | Pause menu during the night: **Resume**, **Restart night**, **Quit to title** (music is muffled while paused). On the title, Esc does nothing (it can't erase a save). |
| **M** / **N** | Mute or unmute music / sound effects |
| **R** | After the end card: a new night from loop 1 (clears the saved progress) |
| **Title menu** | Up/Down or Tab to move, Enter or Space to press; the play keys are listed on the title |
| **F9** | Debug view of Advay's planner: goal, plan (with cost), active step, last replan reason. On a Mac: **fn+F9** |
| **F10** / **F11** (debug builds) | Vsync on/off; both A6 particle effects off/on (for the A6 comparisons). On a Mac: **fn+F10 / fn+F11** |

## What the game does
- **The night:** 8 PM to 5:55 AM in three real minutes (hold T for ×8). Amma's call opens every loop.
- **The story the player sees:**
  - At midnight Advay throws his weight around at the fence, and Selvam, from the village side, makes him look small.
  - At 1:40 Advay comes for the keys.
  - At dawn, the crash at the casuarina bend, with Advay driving and Krish beside him.
  - In loop 2 Hari remembers. If he has learned who Manikandan was talking to, he can ask about Selvam and keep the
    keys safe, and the dawn is safe.
- **Advay's AI (GOAP, A9):** he plans from what he *believes*, and learns that Manikandan is loyal to Hari only when he
  is refused. Then he replans and sulks off to the deck. F9 shows his reasoning.
- **Saved progress (A10):** the loop number, the clues and the phone notes survive a relaunch. The title offers
  Continue. The save rules are in [CHANGE-BRIEF.md](CHANGE-BRIEF.md) Part C and Revision 2.
- **Every earlier layer in the one build:**
  - generated art, sound and two music loops (A2);
  - the Blender SUV (A3);
  - the marble deck shader and material (A5);
  - footstep scuffs and string-light moths (A6);
  - Hari's walk cycle and startle flinch (A7);
  - Advay's planner (A9).

  The A3 rock shrine and fence are **not** in the level: the beach is a painted backdrop, and 3D copies were hidden
  by the deck edge or would double the painted ones. They stay in `scenes/a3_showcase.tscn` (CHANGE-BRIEF Revision 3
  amendment).

## Tests
Every documented check, in its time mode, with `user://` redirected to a scratch folder so no test touches your real
save (verified on macOS: `HOME` moves `user://`):
```bash
./scripts/run-all-tests.sh logs/my-run        # writes logs/my-run/SUMMARY.txt; exits 1 on any failure
```
It runs each suite through `scripts/run-test.sh <file> <fps|realtime>`. Time modes:
- **realtime (wall clock):** `test_sound_triggers`, `test_loop_logic`, `test_slice_smoke`.
- **frame-counted at 60:** every other game suite, plus `test_night_skip` at 30, 60 and 144, and the A10 suites:
  `test_a10_save`, `test_a10_menus`, `test_a10_goap_continue`, `test_a10_props`, `test_a10_story` and the audit
  `audit_goap_continue`.
- **The A9 teaching checks** run against both `teach/solution` (must PASS) and `teach/starter` (must FAIL on an
  assertion).

Cost scripts (not pass/fail): `./scripts/run-test.sh cost_effects.gd 60 300`, `./scripts/run-test.sh cost_goap.gd 60`.
Whole-level profile (windowed): `godot --path godot --script res://tools/profile_level.gd -- 0 <out.csv>`. Results:
[TEST-REPORT.md](TEST-REPORT.md), [PERFORMANCE.md](PERFORMANCE.md).

## Assignment 10: final project, from brief to export (tag `a10`)
The brief is [CHANGE-BRIEF.md](CHANGE-BRIEF.md), committed before the first build run (`93e6a8d`).
- **Its parts:** Shriram's §1 decisions and Parts A, D, E, F and G; Claude's §0 facts and the drafts of B, C and H,
  which Shriram approved.
- **Its dated revisions:**
  1. Revision 2: the save keeps all three phone notes.
  2. Revision 3: the A3 SUV in the level.
  3. Revision 4: the story pass and the Krish rename.
  4. Revision 5: completing the chain.
  5. Revision 6: staging the scenes with the characters.
  6. Revision 7: four party guests.
  7. Amendments from defects seen in the film footage and in look checks.
- **The build runs:** scoped `claude -p` sessions (runs 1–9 with follow-ups 2b, 3b, 5b, 6b, 7b, 9b and 9c), each
  gated by the main session. The record is [HANDOFF.md](HANDOFF.md), with the prompts in `prompts/a10/` and session excerpts
  in `evidence/a10/sessions/`.

**Game-source revision shown in both films: `797cd84`.** The commits after it change only docs, evidence and film
records.

| A10 piece | What it is | Evidence |
|---|---|---|
| GOAP in the finished game | Advay plans at midnight from beliefs and acts at 1:40. The audit compares continuing from a save with playing straight through. | `test_a10_goap_continue` 75/75; `audit_goap_continue`: 0 mismatches across scenarios (b)–(e) |
| Persistence | `user://progress.json` holds the loop, clues, notes and completion. Rules: version read first, a newer file never overwritten, the whole file validated, temp then rename, an empty default path in tests. | `test_a10_save` 132/132; real save folder unchanged in every gate (HANDOFF) |
| Front door | Title menu (New night / Continue / Quit) and pause menu (Resume / Restart night / Quit to title). Real Buttons with focus and `accessibility_name`. | `test_a10_menus` 56/56; `test_a10_layout` 43/43 |
| Story | Shown in captions **and staged with the characters**, in order: the 10:30 argument; the midnight humiliation (Advay strides to the deck edge, shouts and storms off); the 4:45 rockets and fire (Krish runs to the edge and is burned); the 5:25 drive (Advay, or in the safe loop Manikandan, hurries Krish to the SUV); the crash card; and Hari's loop-2 thought. Captions keep pace when fast-forwarding. Krish is renamed on screen. | `test_a10_story` 99/99, `test_a10_staging` 36/36, `test_a10_caption_staleness` 7/7; stills in `evidence/a10/look-run6*`, `look-run7b`, `look-run8` |
| Party guests | Four people to talk to, from the story bible: Nila (photographer), KK (founder), Lakshmi aunty, Disha. Each has a portrait in the game's style and short lines that seed the mystery. | `test_a10_guests` 100/100; `evidence/a10/look-run9/` |
| A3 SUV in the level | `suv.glb` replaces the flat SUV card. The shrine and fence stay in the A3 showcase, with the reason given. | `test_a10_props` 12/12; `evidence/a10/look-run5/` |
| Export | macOS preset, universal, ad-hoc signed; excludes tests, tools, previews, audit and `.md`; includes `dialogue.json`. | `evidence/a10/export/` (pack listing, 221 files; SHA-256; codesign; Gatekeeper; launch log) |
| Performance | Whole-night profile on the M1 Pro; A6 and A9 cost scripts at the final revision. | [PERFORMANCE.md](PERFORMANCE.md) §0 |
| GDD | [GDD.md](GDD.md): 92 features, each labelled proposed, implemented, tested or human decision pending, plus §19's roadmap of the full house and party. | Claude's draft from the approved Game Bible; Shriram's approval is pending |

**State claimed: export-ready, verified on two Macs.** It was built and launched here, and a second player opened and
finished it on his own Mac.
- **What's verified:**
  - The release export built from the final revision with templates installed (`export-release.log`).
  - The `.app` launched on the M1 Pro: "Metal 4.0 - Forward+", exit 0 (`launch-smoke.log`).
  - Its pack contains everything the game reads (`pack-listing.txt`).
- **What isn't:**
  - Gatekeeper rejects the ad-hoc signature (`gatekeeper.txt`), so a stranger must use Open Anyway.
  - The second Mac is one machine, one player. Other macOS versions and Intel Macs are untested.
- **The export package:**
  - File: `Vidiyum Mun.zip` (77,894,920 bytes, built at `797cd84`).
  - SHA-256: `2f6a603593a9ff18c6af6e16daddd3bc2c5fb871ab2508f4daca06f97ff4449b`
  - Kept out of git, as course media.

**Pitch ledger** (the A8 `pitch/PROJECT-BRIEF.md` "Will exist" list, plus the "Out" item that changed):

| A8 "will exist" | Shriram's prediction (Part E) | Outcome | Evidence or reason |
|---|---|---|---|
| A macOS desktop export, opened by someone other than me | changed | **delivered** | Sajeev Salem Sivarajan opened the exported app on his own Mac (2026-12-20, 8:06 PM), got past the macOS prompt himself, and played to the end with one hint. TEST-REPORT A10.9 and A10.13. |
| On-screen controls in the first minute | delivered | **delivered** | The title lists every play key (`test_a10_layout` check (c)); the pause menu repeats the music, sfx and fast-forward keys. |
| A whole-level profile on the M1 Pro, with the machine and the numbers | delivered | **delivered** | PERFORMANCE.md §0, with the GPU-time gap stated. |
| Polish that turns the slice into a finished level | changed | **changed** | The story chain, menus, save, SUV model and fixes from the film footage were added. The full house and party is roadmap (GDD §19), not built. FRICTIONAL 2026-12-20. |
| A test report a stranger can rerun against the build's commit | delivered | **delivered** | `./scripts/run-all-tests.sh`; TEST-REPORT A10; the clean-clone run of tag `a10`. |
| *(Out: "no save system")* | changed | **changed** | Loop progress is saved (CHANGE-BRIEF §1 decision 1, Part C). |

Totals: **4 delivered, 2 changed, 0 dropped.**

**Films:**
- **Walkthrough** (`godot-waikthrough`, walker mode): [claude-liam-vidiyum-mun-a10-walkthrough.mp4](https://northeastern-my.sharepoint.com/:v:/g/personal/azhagarasan_s_northeastern_edu/IQCqJEvbkmqhTI1VdkydeW_rAfPgWUft08zmydpPQS5g2qk?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=fJcrLs) (Northeastern
  OneDrive), 3840×2160, 30 fps, 8:31, SHA-256 `cf2684f29ccd4f85b6194d63e7c29e8ef826d3a2af4d98a82e049757b576acc6`. Records: [youtube/claude-liam-vidiyum-mun-a10-walkthrough/](youtube/claude-liam-vidiyum-mun-a10-walkthrough/).
- **GDD defence** (`godot-gdd`, walker mode): [claude-liam-vidiyum-mun-a10-gdd.mp4](https://northeastern-my.sharepoint.com/:v:/g/personal/azhagarasan_s_northeastern_edu/IQAlZ1FbeBbbSaY5UmbyHCSzAaYwFM3zmUJc_8L1plrn-v8?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=jKFbvZ) (Northeastern OneDrive),
  3840×2160, 30 fps, 13:50, SHA-256 `916b0dea9ec556ec9131faa3e974152394f396031ea3d2401ca5a92a84a8cf7b`. Records: [youtube/claude-liam-vidiyum-mun-a10-gdd/](youtube/claude-liam-vidiyum-mun-a10-gdd/).
- **Both films show the game-source revision `797cd84`.** Their text-size gate (GATE T) override is approved by Shriram,
  with the reasons in each reel's `_qc/GATE-T-OVERRIDE.md`.

**Licence:** [LICENSE](LICENSE). Shriram's code is MIT, and his writing and design are CC BY 4.0. Generated and
third-party assets keep their own terms (SOURCES.md). Nothing from the unlicensed walker-jumpman is relicensed.

**Known limitations:**
- **Not built:** the full game (the house, beach, guests, bar and DJ: GDD §19).
- **Not verified:**
  - the export beyond the second Mac;
  - GPU time (not captured);
  - a screen reader (accessible names are set, but nothing has been tested with one).
- **Rough translation:** the story captions' Tamil is Claude's rough translation, unchecked by a native speaker.
- **The A3 shrine and fence** aren't in the level.
- **One A9 cost-script tail:** 2 of 9 runs went over 0.5 ms at `3be79e1`.
- **Human checks:** the human results are in TEST-REPORT A10.

## Assignment 3: three Blender assets (tag `a3`)
Three game assets built from Blender's basic shapes by directing Claude through the **Blender MCP**, then exported as `.glb` and shown together in `godot/scenes/a3_showcase.tscn` beside Hari's 1.75 m billboard:
  - **The SUV:** 4.60 × 1.90 × 1.70 m, 456 triangles.
  - **The rock shrine:** the sea goddess in relief, with a brass lamp; 1.20 × 1.00 × 0.90 m, 266 triangles.
  - **A fence segment:** wooden posts and ropes; 2.40 × 0.12 × 2.10 m, 108 triangles.

  Each is at most 6 shapes. The final sizes come from brief revisions 2–3, which were driven by my inspection in Blender.
- **Versions:** Blender 5.2.2 LTS · Godot 4.7.2 · mcp-for-blender 2.1.9 · macOS.
- **Brief (committed before building):** [CHANGE-BRIEF.md](CHANGE-BRIEF.md), the "Assignment 3" section, plus `godot/tests/data/a3_brief.json`. Interface notes: [BLENDER-NOTES.md](BLENDER-NOTES.md).
- **Open the scene:** `"$GODOT" --path godot res://scenes/a3_showcase.tscn`. Drag or arrow keys orbit (including from behind and below), scroll zooms, 1/2/3 focus each asset, 0 shows all, H toggles Hari, L toggles labels.
- **Run the check:** `timeout 120 "$GODOT" --headless --path godot --script res://tests/check_a3_assets.gd --fixed-fps 60`, and its self-test `check_a3_selftest.gd`. Results: [TEST-REPORT.md](TEST-REPORT.md), section "Assignment 3".
- **Blender sources:** `blender/<asset>.blend` and the exact code Claude ran in `tools/blender/build_<asset>.py` (plus `export_glb.py`).
- **What this assignment added:** the three models and their sources, `scenes/a3_showcase.tscn` (with a flickering lamp light), the headless check `tests/check_a3_assets.gd` (**31/31 PASS**) and its self-test (**17/17**), and the A3 sections of every doc. My hand edit is in BLENDER-NOTES.md.
- **A3 film:** [claude-liam-vidiyum-mun-a3-gamedev.mp4](https://northeastern-my.sharepoint.com/:v:/g/personal/azhagarasan_s_northeastern_edu/IQA4dYF_0V_BSpYUUXYgVdkjAaIpfKV-HliF7n9IKG8jTEc?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=xe2yTl) (Northeastern OneDrive), 3840×2160, 30 fps, 4:21, SHA-256 `40e99c7d4e55ecb2b7e004f608e3c55bd43010fd8776b86c66e2f8ed66b3a91e`. It shows game source `81c1666`. Records: [youtube/claude-liam-vidiyum-mun-a3-gamedev/](youtube/claude-liam-vidiyum-mun-a3-gamedev/).
- **A3 known limitations:**
  - The assets are silhouettes, with no lettering on the sign.
  - The flame is static in the model; the flicker is a Godot light.
  - They aren't in the night slice yet.

  Full list in TEST-REPORT.md.

## Assignment 5: shaders and materials (tag `a5`)
Two shaders added to the night slice (`scenes/slice.tscn`), plus a hint experiment. The specification and Shriram's
predictions are in [CHANGE-BRIEF.md](CHANGE-BRIEF.md), written before any shader existed.
- **"The night is slipping"** (`godot/shaders/night_skip.gdshader`, `canvas_item`, hand-written by Shriram): while you
  **hold T** at night, Hari's phone status bar glows sodium orange, fading in over 0.25 s and out over 0.5 s.
  `ui/night_skip_driver.gd` sets `skip_amount` from `LoopState.fast_forward` and the phase, stepping by `delta`. The bar
  is now its own node (`ui/status_bar.gd`), so only it glows.
- **Marble deck** (`godot/shaders/deck_marble.gdshader`, `spatial`, written by Shriram with ChatGPT's help, disclosed in
  SOURCES.md): Poly Haven Marble 01 (CC0) as colour (`source_color`), roughness and an OpenGL normal map as data,
  world-XZ tiling, and 5 Inspector uniforms in 2 groups.
  - `materials/marble_dry.tres` (defaults) is on three deck floors.
  - `materials/marble_wet.tres` (roughness 0.3, specular 0.8: glossier) is on the strip at the pool's back edge.
- **Hint experiment:** `scenes/hint_experiment.tscn` shows one 3×1 grey strip (`tools/write_hint_strip.gd`) read with and
  without `source_color`. Captured 64/128/192 and 137/188/225, exactly as predicted.
- **Language notes:** [LANGUAGE-NOTES.md](LANGUAGE-NOTES.md), on `godot/shaders/standard_generated.gdshader`
  (a StandardMaterial3D converted in the editor; unused by the game).
- **Tests** (Godot on PATH; each writes `logs/<name>_<fps>fps.log`):
  ```bash
  ./scripts/run-test.sh test_night_skip.gd 30    # also 60 and 144: 33/33 each, real T presses, fades timed by delta
  ./scripts/run-test.sh test_materials.gd 60     # 156/156: hints, uniforms, materials, imports, formats, wiring
  ./scripts/run-test.sh normal_map_check.gd 60   # 11/11: curl-ratio convention check, calibrated on Floor Tiles 06
  ```
  Three mutations (deleted `;`, renamed uniform, removed `source_color`) each make their test exit 1. Results:
  [TEST-REPORT.md](TEST-REPORT.md), "Assignment 5".
- **Captures** (windowed, real renderer, scripted): `godot --path godot -s res://tools/capture_a5.gd -- <glow|hint|marble|sweep>`
  writes to `evidence/a5/` and prints measured pixels next to the predictions.
- **Docs:** [MATERIALS.md](godot/MATERIALS.md) (audit + review) · texture credits in
  [ATTRIBUTION.md](godot/assets/textures/marble_01/ATTRIBUTION.md).
- **A5 known limitations:**
  - Marble 01's normal map is very flat, so `normal_depth` barely changes the look (and the curl ratio is 0.637, not near 0).
  - The glow's on-screen contrast at full strength is 3.46:1. It passes 3:1, but it depends on the scene behind the
    semi-transparent bar.
  - The three A2 wall-clock tests still fail under `--fixed-fps` (unchanged, out of scope).
  - Opening the editor rewrites `project.godot`; this is restored after every session (TEST-REPORT A5.8).
- **Next step:** let the battery icon drain from orange to red as dawn approaches (Shriram's idea from the planning
  session), so the phone also warns how little night is left.
- **A5 film:** Brutalist `godot-gamedev` explainer (walker mode, Kokoro `am_onyx` "Liam" narration, local),
  3840×2160, 30 fps, **7:29**.
  - **Link (Northeastern OneDrive, added 2026-11-08 after tag `a5`):** [claude-liam-vidiyum-mun-a5-gamedev.mp4](https://northeastern-my.sharepoint.com/:v:/g/personal/azhagarasan_s_northeastern_edu/IQD90q52VjdmRJBluIZAo9vUAU37pY9d2Zg27ZZYxSRy7Yc?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=Utb4QS)
  - **File:** `claude-liam-vidiyum-mun-a5-gamedev.mp4` · **SHA-256:**
    `fb0d6a3800f34e313c3bd62bb0ad86bc43f766a50552657474c1d986ab196e46`
  - **Game-source revision shown:** `bb2c156`. Later commits change only docs and film records:
    `git diff bb2c156 a5 -- godot scripts` is empty.
  - **Film records:** [youtube/claude-liam-vidiyum-mun-a5-gamedev/](youtube/claude-liam-vidiyum-mun-a5-gamedev/): beat
    sheet, prompts, fact check, evidence and QC. `./art godot-gamedev --check` **PASS** (35 files, 7 exact excerpts, 7
    code→result pairs). Gate V on the final candidate: 0 BLOCKER, 0 MAJOR.
  - **Text-legibility gate (GATE T):** it flagged three beats where the "text" is inside real captures: petals and the
    orange bar in the `skip_amount = 2.0` capture, chairs in the playtest screenshot, and the light gizmo in the editor
    screenshot. Changing those pixels would alter the evidence, so the film was compiled directly. Approved by Shriram;
    reasons and boxed frames in `_qc/GATE-T-OVERRIDE.md`.
  - **Known flaws:** in B09 one code line is half cut off at the bottom of the code panel; B15's panel keeps the
    toolkit's fixed "GDD · DOCUMENT EXCERPT" label over shader lines (its subtitle says "Shader lines, verbatim").
  - **Revision 2 of the film (2026-11-01, ~20:20):** an independent grading pass found that B00 and B01 called all three
    shaders "hand-written", which overstated authorship (two were written with ChatGPT's help; see SOURCES.md). They
    now say "three shaders", and the B15 footer was un-clipped. The superseded export (SHA-256 `613d4ed5…af8`) is
    not the submitted film.

## Assignment 6: particle effects (tag `a6`)
Two particle effects added to the night slice (`scenes/slice.tscn`). Shriram's intent, values, predictions and budgets
are in [CHANGE-BRIEF.md](CHANGE-BRIEF.md), committed before the first build step. Every tuning revision, with its strips,
Claude's prediction and Shriram's verdict, is in [TUNING.md](TUNING.md).
- **Effect A, sand scuff on footsteps** (`effects/footstep_scuff.tscn`): two `CPUParticles3D`, SoftDust (10) and
  FineGrit (5), one-shot, 1.15 s.
  - **Event:** each foot contact while Hari walks. `effects/footstep_scuff_trigger.gd` reads Hari's walked distance
    (contact when `_travel / 0.42` crosses 2k + 0.5: one footfall per 0.84 m, about every 0.38 s at his 2.2 m/s walk) and
    never writes it. It never fires on load, while
    standing, in dialogue or while paused.
  - **Retrigger, overlap:** each footfall gets a new instance at Hari's floor position, freed after 1.15 s. At most 4
    are alive at once (60 particles).
- **Effect B, moths around the string lights** (`effects/string_light_moths.tscn`): three `GPUParticles3D` (12 each),
  each with a `GPUParticlesAttractorSphere3D`.
  - **Job:** ambience.
  - **Condition:** `LoopState.phase == NIGHT` and `clock_minutes < 1740` (before 5:00 AM).
    `effects/string_light_moths_controller.gd` polls it each frame and only reads game state.
  - **Features Effect A doesn't use:** turbulence, attractors, and a 2.4 s preprocess, so the group is already
    populated on its first frame.
  - **When the condition ends:** emission stops and the group is hidden 2.4 s later.
  - **Pause and hide:** pause freezes the moths. Hiding the group stops emission; showing it again restarts emission.
- **Textures:** procedural only.
  - The scuff uses `GradientTexture2D` resources inside the scene.
  - The moth is `effects/moth.png`, written by `tools/moth_texture.gd`. Regenerate it with
    `godot --headless --path godot -s res://tools/write_moth_texture.gd`.
- **Process shader:** `shaders/particles_generated.gdshader`, converted by Shriram in the editor from MothsWest's
  `ParticleProcessMaterial`; the game doesn't use it. Shriram's line references are in TEST-REPORT.md.
- **Tests** (`scripts/run-test.sh <file> <fps|realtime> [timeout]`, Godot on PATH; results in TEST-REPORT.md,
  "Assignment 6"):
  ```bash
  ./scripts/run-test.sh test_footstep_scuff_config.gd 60          # A: every emission/process/draw value read back
  ./scripts/run-test.sh test_footstep_scuff_trigger.gd 60         # A: real D/E/P keys; one scuff per footfall, overlap, never otherwise
  ./scripts/run-test.sh test_string_light_moths_config.gd 60      # B: turbulence, attractors, preprocess, draw, texture
  ./scripts/run-test.sh test_string_light_moths_controller.gd 60  # B: night/cutoff, pause, hide/show, real E/P/T keys
  ./scripts/run-test.sh cost_effects.gd 60 300                    # headless CPU price with an empty-scene control
  ./scripts/run-test.sh test_sound_triggers.gd realtime           # the three A2 wall-clock suites run in realtime mode
  ```
  Mutations: a Godot 3 name (`initial_velocity`) and a spread drift each make the configuration test exit 1.
- **Frame strips** (fixtures: the real slice, seeded, HUD hidden; a window opens):
  ```bash
  godot --path godot res://previews/footstep_scuff_preview.tscn --write-movie "$PWD/captures/x/frame.png" --fixed-fps 30 --quit-after 60 -- lit retrigger
  godot --path godot res://previews/string_light_moths_preview.tscn --write-movie "$PWD/captures/y/frame.png" --fixed-fps 30 --quit-after 150
  ```
  The kept strips are in `captures/footstep_scuff/` and `captures/string_light_moths/`.
- **Price** (TEST-REPORT A6.5–A6.6):
  - **Headless CPU:** Effect A at 4 bursts costs +13.2 µs per frame against the 0.15 ms budget. Effect B costs about 0,
    as expected for a GPU effect, because the headless renderer runs no particle process.
  - **GPU:** the Visual Profiler's GPU column read 0.0 ms on Metal / Apple M1 Pro. Under Vulkan (run argument
    `--rendering-driver vulkan`) it reports 2.1–6.0 ms per frame. Effects on vs off at the same view differ by −0.04
    and +0.57 ms in two single-frame pairs, which is less than the frame-to-frame variation (TEST-REPORT A6.6b).
  - **FPS with vsync off:** about 280 with both effects off and 260–270 with both on, which is about 0.13–0.28 ms of
    whole-frame time (CPU and GPU together, not GPU time) for the two effects together. Whether each effect is within its
    0.20 ms budget is not confirmed.
- **A6 known limitations:**
  - GPU time per effect was not resolved: Metal reports 0.0, and Vulkan's single frames vary more than the effects cost.
  - The scuff lands at Hari's centre, which reads as behind his front foot. Shriram kept this (brief revision 3).
  - Stopping the game in the editor and pressing Play again "does not work" (Shriram's play check, TEST-REPORT A6.7). Not investigated.
  - Hari looks slightly above the floor: this is the A3 sprite and its shadow, out of scope for A6.
  - At r3 the moths read as pale grey, not the dark umber the r2 colour predicted (TUNING.md, Effect B).
  - The "Hari freed while the level persists" rule is not tested headless, because the slice itself needs Hari every
    frame.
  - Some Movie Maker strips stopped early when the window was closed; the kept frames are named in TUNING.md.
  - Opening the editor rewrites `project.godot` and `default_bus_layout.tres`; they were restored after every session.
- **A6 film:** Brutalist `godot-gamedev` explainer (walker mode, Kokoro `am_onyx` "Liam" narration, local),
  3840×2160, 30 fps, **7:19** (revision 2, see below).
  - **Link (Northeastern OneDrive):** [claude-liam-vidiyum-mun-a6-gamedev.mp4](https://northeastern-my.sharepoint.com/:v:/g/personal/azhagarasan_s_northeastern_edu/IQD-_tQc93iLSqzHbQAkjnUaAW4PEBWZnDnymrgELmo0oRQ?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=ax9uid)
  - **File:** `claude-liam-vidiyum-mun-a6-gamedev.mp4` · **SHA-256:**
    `e823205ef799c340a6f9b8289dd2fe038107ca0f95ad1e373af2b003ef99e547`
  - **Game-source revision shown:** `52fa183`. Later commits change only docs, evidence and film records:
    `git diff 52fa183 a6 -- godot scripts` is empty.
  - **Film records:** [youtube/claude-liam-vidiyum-mun-a6-gamedev/](youtube/claude-liam-vidiyum-mun-a6-gamedev/): beat
    sheet, prompts, fact check, shot list, evidence ledger, capture tools and QC.
    - `./art godot-gamedev --check` **PASS** (10 excerpts, 10 code→result pairs).
    - Gate V on the final: 0 BLOCKER, 0 MAJOR.
    - Loudness −24.4 LUFS.
  - **Text-legibility gate (GATE T):** it flagged 7 beats (B06, B08, B10, B12, B14, B18, B24). In every one, the
    flagged "text" is inside a real capture or one of Shriram's screenshots: the pool, the window chairs, the
    flip-flops, and the game view in the profiler screenshot. Changing those pixels would alter the evidence. Shriram
    approved compiling past this gate only; every other gate ran (`_qc/GATE-T-OVERRIDE.md`).
  - **Known flaws:**
    - B21's panel header reads "GDD · DOCUMENT EXCERPT" over shader and scene lines. The excerpt itself is verbatim with
      line numbers.
    - B03 and B11 narrate settings that sit just below the excerpt shown on screen.
    - B06's "up to three at once" comes from the film's scripted capture log, not from play; the brief's maximum is
      four.
  - **Revision 2 of the film (2026-11-08, ~21:57):**
    - Shriram watched revision 1 (7:11, SHA-256 `5a5e381b…0a29f85`) and called it "all good". It is superseded and is
      not the submitted film.
    - Revision 2 changes only B24. Its narration and stills add Shriram's Vulkan GPU measurement (TEST-REPORT A6.6b) to
      the Metal result. Shriram approved this change.

## Assignment 9: teaching GOAP with Advay (tag `a9`)

- **What changed:** Advay was a 1:40 AM timer. Now he plans with goal-oriented action planning (Orkin, GDC 2006).
- **Goal:** drive off at dawn, to prove nobody controls him after Selvam humiliated him at midnight. The fallback goal
  is to save face on the deck.
- **When he decides:** he plans at midnight. At 1:40 he walks to the car and demands the keys from Manikandan. If
  Manikandan has promised Hari (loop 2, "Ask about Selvam"), Advay is refused, learns, replans, and sulks off to the
  deck. Everything happens inside the 1:40 clock event, so every earlier test passes unchanged.
- **The brief:** [CHANGE-BRIEF.md](CHANGE-BRIEF.md), with Shriram's Parts A–H and Claude's §0, D.2 and D.3.
- **Code:** `godot/ai/` (planner, actions, Advay's agent), wired into `LoopState`; the F9 view is `godot/ui/goap_debug_overlay.gd`.
- **Teaching projects:** [teach/](teach/) contains [TUTORIAL.md](teach/TUTORIAL.md) (Shriram's),
  [DEBUGGING.md](teach/DEBUGGING.md), [REPORT.md](teach/REPORT.md) and [TRYOUT-RECORD.md](teach/TRYOUT-RECORD.md).
  `teach/starter/` and `teach/solution/` each open on their own. Run the four checks against both:
  ```bash
  for c in check_e1_planner check_e2_action check_e3_replan check_e4_overlay; do
    GODOT_PROJECT=teach/solution scripts/run-test.sh $c.gd 60   # PASS
    GODOT_PROJECT=teach/starter  scripts/run-test.sh $c.gd 60   # FAIL, on an assertion, with a teaching message
  done
  ```
- **Tests:** `test_a9_pins.gd` (written before the change), `test_a9_goap.gd` and `test_a9_overlay.gd`. The cost
  script is `cost_goap.gd`. Results are in [TEST-REPORT.md](TEST-REPORT.md) (A9).
- **Known limitations:** [teach/REPORT.md](teach/REPORT.md) §2, "Limits".
- **Film (Explain → Show → Try):** [shriram-vidiyum-mun-a9-goap.mp4](https://northeastern-my.sharepoint.com/:v:/g/personal/azhagarasan_s_northeastern_edu/IQC69HOM5nvfQZZPwQWLMa73AT8FkNGOeNXlH5N9kVMZF6s?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=rwRMrr)
  (Northeastern OneDrive), 3840×2160, 30 fps, 6:26, SHA-256
  `d243c36c590a913803aaffcf67354bbd14549c55bf52c7dfd7a04dc14600befe`. It was captured at `f7188a3`. The tryout segment is
  a placeholder, because no tryout happened (teach/REPORT.md §3). Records: [youtube/shriram-vidiyum-mun-a9-goap/](youtube/shriram-vidiyum-mun-a9-goap/).

## Assignment 7: two animations (tag `a7`)

The brief is [CHANGE-BRIEF.md](CHANGE-BRIEF.md): Shriram's Parts A–L, Claude's §0, edits E1–E5 and Revision 2. Both clips
play on Hari in `godot/scenes/slice.tscn`, through one `AnimationPlayer`, `Hari/Animator`. Its clips are baked into
`godot/animations/` by `godot/tools/bake_hari_clips.gd` from the brief's tables, and nothing builds them at runtime.

| | Walk cycle | Startled flinch |
|---|---|---|
| Loops or commits | loops (`LOOP_LINEAR`) | commits (`LOOP_NONE`): startup 0–5, active 6–17, recovery 18–35 at 30 fps |
| Route | `Sprite3D` + AnimationPlayer frame track | cutout rig keyed by a baked clip |
| Node | `Hari/WalkSheet` (clips `walk_right` / `walk_left`) | `Hari/StartleRig/Root/{Legs, Waist/Torso}` (clip `startled`) |
| Frame rate | 5.2381 frames/s (one frame per 0.42 m at 2.2 m/s); `speed_scale` follows speed | 30 fps, 36 frames = STARTLED's 1.2 s flash |
| Art | `walk_sheet.png`, 4×1 cells of 286×692, packed by `scripts/pack_hari_walk.py` from `walk_1..4.png` | `startled_legs.png` / `startled_torso.png`, cut by `scripts/split_hari_startled.py` from `startled.png` |
| Plays on | Story's shown state WALK | Story's shown state STARTLED (every loop from loop 2) |

- **The one authority:** `Hari/AnimState` (`godot/scenes/hari_anim_state.gd`) is the only thing that calls
  `Animator.play()`. It reads `Story.hari_state_changed`, Hari's speed, facing and `_travel`, and writes no game state.
  `Animator` is the only writer of every keyed property. `hari.gd` keeps the old `Sprite`, hides it in WALK and
  STARTLED, and mirrors `StartleRig` for facing. `slice.gd` tints every character sprite's `modulate` for the lamps,
  which is never keyed. The full table is in CLAUDE.md, "One authority".
- **Art provenance:** both clips use Hari's own FLUX.2 [klein] 4B art made under A2's rules (SOURCES.md,
  ASSET-LOG.md). The originals stay committed beside the derived images, and the scripts are committed.
- **Tests:**
  ```bash
  scripts/run-test.sh test_a7_pins.gd 60             # 19/19 before and after: presentation-only change
  scripts/run-test.sh test_a7_clips_readback.gd 60   # 147/147: tracks, key times, step, loop_mode, frame range, seams
  scripts/run-test.sh test_a7_state.gd 60 300        # 102/102: state table, authority, 27 phase-boundary edges
  ```
- **Mutations** (each in a git worktree; `logs/a7-mutations/`): a broken subname, a flipped loop mode and an
  out-of-sheet cell each fail the read-back. An empty import cache passes, as it should for a rig that isn't imported.
- **Frame strips (fixtures):** `godot/previews/hari_anim_preview.tscn`. You capture them yourself:
  ```bash
  godot --path godot res://previews/hari_anim_preview.tscn --write-movie "$PWD/captures/startled/rN/frame.png" --fixed-fps 30 --quit-after 60
  ```
  Use `-- walk`, `-- dark` or `-- left` for the other variants.
- **Tuning:** one observation-driven revision. Shriram saw "a pendulum" in r0, so r1 changed the start key's
  transition 2.0 → 0.4, and Shriram's verdict was "much more natural" (TUNING.md, A7).
- **See it in play:** hold **T** to fast-forward to dawn and let the crash happen. Loop 2 starts with the flinch.
- **Known limitations:**
  - The flinch's frame counts are design targets: the reference clip couldn't be measured (brief, Part D).
  - The flinch always plays at x = 7.5, the lit stretch.
  - The walk's bob amplitude no longer scales with speed (the old code did), and the turn squash isn't shown during
    WALK.
  - The billboard reasoning behind E1/E2 is from Godot's billboard maths, confirmed only by eye in the strips.
  - Headless tests prove structure and state, not how the motion reads.
- **Film:** https://northeastern-my.sharepoint.com/:v:/g/personal/azhagarasan_s_northeastern_edu/IQCGnfG962lCSaHwK2UGfPhcAQaULybvzCL8MO5gN5KHsKY?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=X9ZNu8 · `claude-liam-vidiyum-mun-a7-gamedev.mp4`, 3840×2160, 30 fps, 7:57 (476.6 s), SHA-256 `901652b310224c3e4b643e805be4d2042e436d650bba0b5855b5e0c1f6a21b4b`. Game-source revision shown: `b50089b`. Brutalist `godot-gamedev` with the walker
  modifier and Kokoro "Liam" narration, built by a Claude subagent. Shriram approved the GATE T override for B11 and B13,
  whose flags are all inside game footage (`_qc/GATE-T-OVERRIDE.md`). Records are in
  `youtube/claude-liam-vidiyum-mun-a7-gamedev/` (no media). Known flaws: the shared component labels CLAUDE.md quotes
  "GDD · DOCUMENT EXCERPT"; loop 2 in the scripted capture is started by a script call (labelled).

## Docs
[CONCEPT](CONCEPT.md) · [STORYBOARD](STORYBOARD.md) · [CHARACTER-SHEET](CHARACTER-SHEET.md) · [CHANGE-BRIEF](CHANGE-BRIEF.md) (A6; the earlier briefs are in [design/briefs/](design/briefs/)) · [TUNING](TUNING.md) · [DIALOGUE](DIALOGUE.md) · [ASSET-LOG](ASSET-LOG.md) · [SOURCES](SOURCES.md) · [FRICTIONAL](FRICTIONAL.md) · [TEST-REPORT](TEST-REPORT.md) · [MATERIALS](godot/MATERIALS.md) · [LANGUAGE-NOTES](LANGUAGE-NOTES.md) · my original story and decisions: [design/input/](design/input/)

## Known limitations
- **2.5D:** characters, the SUV and the backdrops are flat generated images in a 3D deck, so they read as cards when the camera turns. Natural character motion would need rigged 3D models. **Next step, written for A2:** build the SUV, the rock shrine and the fence as Blender models (done in A3).
- OVERHEAR's silhouette is close to IDLE. The walk cycle is a 4-frame swap (IDLE serves as the passing frame).
- The in-game camera doesn't reproduce the storyboard's special angles (see TEST-REPORT, section 4).
- Music (MusicGen) is CC-BY-NC: fine for coursework, not for a commercial release.
- Full list: [TEST-REPORT.md, section 9](TEST-REPORT.md).

## Film (Assignment 2)
Brutalist `godot-gamedev` explainer (walker mode, Liam narration), 3840×2160, 30 fps, **6:18**.
- **Link (Northeastern OneDrive):** [claude-liam-walker-vidiyum-mun-shriram-a-gamedev.mp4](https://northeastern-my.sharepoint.com/:v:/g/personal/azhagarasan_s_northeastern_edu/IQCsgk2bE-sbTo2EHyuUU-r5AQHG8865pDMU0TWLaO7khVw?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=YVnmag)
- **File:** `claude-liam-walker-vidiyum-mun-shriram-a-gamedev.mp4` · **SHA-256:** `e948a875752d4e1f3745054ad4fc0921d9d2dfd81313ed0e5b832db8b06502fe`
- **Source revision shown:** `13f772c` (the game source is unchanged after it; later commits are docs and film records only)
- **Film records:** [youtube/claude-liam-walker-vidiyum-mun-shriram-a-gamedev/](youtube/claude-liam-walker-vidiyum-mun-shriram-a-gamedev/), containing the beat sheet, script and prompts (`PROMPTS.md`, `RIFF.md`), `FACTCHECK.md`, `SHOTLIST.md`, the evidence ledger (`gamedev-evidence.json`), capture logs, the capture driver and QC.
- `./art godot-gamedev --check` **PASS** (110 source files, 4 exact excerpts, 4 code→result pairs).
- **Text-legibility gate (GATE T):** it flagged small text that sits *inside* real game footage and reproduced generated images (the game's own HUD, raw generations, R1 screenshots), not the film's captions. The final compile ran the same `compile.py` step with every other gate on, and the reasons are documented in `youtube/claude-liam-walker-vidiyum-mun-shriram-a-gamedev/_qc/GATE-T-OVERRIDE.md`.
