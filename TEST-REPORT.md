# Test report: Vidiyum Mun asset slice

- **Engine:** Godot 4.7.2.stable.official.ed1daf0bf · **OS:** macOS 26.6.2 (MacBook Pro M1 Pro, 16 GB) · **Renderer:** Forward+ (Metal)
- **Source revision tested (frozen for the film):** `13f772c` (main, 2026-10-07 ~17:00 EDT), refrozen after the R11 mix fix. A fresh clone of the earlier freeze `e227f23` imported with 0 errors and passed every check; the fresh-clone check is repeated on the final commit.
- **Labels:** **[AUTO]** = automated or scripted, run by Claude. **[HUMAN]** = played or listened to by Shriram, quoted in his words. **[SCRIPTED CAPTURE]** = screenshots made by `godot/tools/capture_shots.gd`, which sets the clock and position through the test API. They are not hand-played.

## 1. Startup and controls
| Check | Result |
|---|---|
| [AUTO] Fresh clone of `e227f23` from GitHub into an empty folder, then `godot --headless --path godot --import` | Exit 0, **0 error lines** |
| [AUTO] All 4 test scripts in that fresh clone | 86/86, 36/36, 13/13, 70/70 PASS (section 2) |
| [AUTO] `tools/check/loop_seam_check.py` in that fresh clone | PASS |
| [HUMAN] Ran the real game (`godot --path godot`): title → intro → slice; walking, talking, loop 2 | Shriram played the slice three times (playtests 1–3, section 8) and moved, talked and reached loop 2 with the intended keys. Playtest 1 turned out to be in a film-capture window (section 8, R6). |

## 2. Automated checks
| Check | Command | Result at `e227f23` |
|---|---|---|
| **Sound triggers**: exact count per event over a scripted two-loop run through the real input path, including 10 rapid E presses, a held E (40 echo events) and mashing during the crash. The run is repeated with both buses muted and must reach the same outcome. Also checks Hari's 10 states and their durations. | `godot --headless --path godot -s res://tests/test_sound_triggers.gd` | **86 checks, 0 failed.** phone_buzz 2 · clue_saved 3 · keys_exchanged 2 · dawn_crash 1 · safe_dawn 1, identical when muted |
| **Loop logic**: knowledge persists across the reset, per-loop flags reset, keys-safe prevents the crash, the choice needs both clues, dialogue ids present, **the loop-2 call differs from loop 1's** | `… -s res://tests/test_loop_logic.gd` | **36 checks, 0 failed** |
| **3D scene smoke test**: scene builds, movement locked during the call, walk speed, Hari's size and collision numbers | `… -s res://tests/test_slice_smoke.gd` | **13 checks, 0 failed** |
| **Asset presence**: all 10 Hari states, 4 NPC images, 5 environment textures, 5 SFX (per-sound length limits) and 2 music loops load from the submitted copy. Sprites have alpha, a transparent corner, and feet within 12 px of the bottom edge. | `… -s res://tests/test_assets_present.gd` | **70 checks, 0 failed** |
| **Music loop seams**: 3 repetitions; the sample step at each seam vs the in-loop 99.9th percentile, and RMS change < 6 dB | `python tools/check/loop_seam_check.py` | **PASS.** gaana 0.0094 vs 0.0926 (0.24 dB) · party 0.0401 vs 0.4224 (1.86 dB) |

**What these checks don't prove:**
- **The sound test** counts *requests* to SoundBank. It proves each event fires once, not that the right file is audible at a good level.
- **The seam check** proves there's no sample discontinuity, not that the loop is musically seamless (phrase, groove).
- **The asset test** proves the files exist, load and have the right shape, not that they look right.
- **The test API jumps the clock**, so these checks can't catch pacing or feel.

All of those need human eyes and ears (sections 5–8).

**Test changes, recorded so they aren't hidden:**
1. `test_assets_present`'s first version had a blanket 4 s SFX limit. That contradicted the design: the dawn crash is 5 s and the safe dawn is an 8 s bed. It now uses per-sound limits taken from CHANGE-BRIEF.
2. `test_loop_logic`'s loop-2 assertions changed because **Shriram changed the design** (loop 2 must react to the repeat). The new assertion is stricter: the loop-2 call must differ from loop 1's.
3. The same suite first failed when Hari's new thought line D9d used the NOTES pose. The test reserves NOTES for "a clue was saved", so the line was changed to IDLE. The test caught a real ambiguity in the visual language.

## 3. Character against the sheet
- **Evidence:**
  - `design/character/gen/poses-generated.jpg`: the generated states at one scale with the capsule over each.
  - `evidence/shots/state_<state>_{right,left}.jpg` [SCRIPTED CAPTURE]: each state in engine, facing right and flipped left.
  - `design/character/poses-spec.png`: the spec.

**Side by side (spec | generated image | in engine facing right | facing left):** ![sheet vs engine](evidence/comparisons/character-sheet-vs-engine.jpg)

| State | Spec pose | In engine (right / left) | Mismatch with the sheet or collision |
|---|---|---|---|
| IDLE | 1 | state_idle_right / _left | none |
| WALK | 2 | state_walk_right / _left; in play a 4-frame cycle | stride reaches past the capsule (fair: no hazards) |
| TALK | 3 | state_talk_* | the gesturing hand is outside the capsule |
| PHONE | 4 | state_phone_* | none (s301; s302's two phones were rejected) |
| NOTES | 5 | state_notes_* | none |
| OVERHEAR | 6 | state_overhear_* | **silhouette close to IDLE (F5 not fully solved)** |
| STARTLED | 7 | state_startled_* | flung arm is outside the capsule (shown ~1.2 s while locked) |
| KEYS | 8 | state_keys_* | the raised arm is above the capsule |
| WHITEOUT | 9 | state_whiteout_* | none |
| RELIEF | 10 | state_relief_* | elbows outside the capsule (end pose, no movement) |

**Orientation:** all art faces right; facing left is `flip_h` at runtime, driven by the screen-space direction of movement.

## 4. Storyboard against the slice
In-engine screenshots are [SCRIPTED CAPTURE] in `evidence/shots/`. The game's camera is a Telltale-style eye-level follow camera. **The special angles drawn in the storyboard (bird's-eye, over-the-shoulder, low, Dutch, close-up high) are not reproduced by the in-game camera.** Where a panel depends on one, the meaning is carried another way, as listed below.

**Side by side (storyboard panel | in-engine screenshot at `13f772c`):** ![storyboard vs slice](evidence/comparisons/storyboard-vs-slice.jpg)

| Panel | Slice evidence | Matches | Differences, and why |
|---|---|---|---|
| 1 Title, bird's-eye | `intro_title.jpg`, `intro_panel_1.jpg` | The villa, fence, village fire and ECR in one establishing frame, with the title. | A **design view**, made as a generated still with a slow zoom in the intro, not the 3D scene. |
| 2 8 PM Amma's call | `p02_amma_call.jpg` | PHONE pose, phone card, 8:00 PM clock, villa and string lights, dialogue | none significant |
| 3 Talk to Manikandan | `p03_gate_walk.jpg`, `p03_talk_manikandan.jpg` | WALK → TALK, Manikandan at the SUV, "E — Talk", gate framing | Not over-the-shoulder; the follow camera frames the SUV from the front-right. |
| 4 Clue saved | `p04_overhear.jpg`, `p04_clue_saved.jpg` | OVERHEAR during the call, then NOTES with the notes card | No close-up high-angle phone shot. The **HUD notes card** is the close-up. |
| 5 1:40 keys taken | `p05_keys_taken.jpg` | Advay with the speaker, caption, keys icon arcs to him | Not a low angle. Advay's line is a timed caption, not modal. |
| 6 Dawn failure | `p06_dawn_crash.jpg`, `p06_whiteout.jpg` | Music cut, horn, headlight sweep, shake, WHITEOUT pose, white-out | No Dutch tilt (shake instead). |
| 7 Loop 2 wake | `p07_loop2_wake.jpg` | STARTLED, damp shirt, "loop 2", D8 thoughts, the call again | No camera push-in. Revision 2 dialogue adds Hari's shock lines. |
| 8 Keys stay | `p08_choice.jpg`, `p08_keys_stay.jpg` | "Ask about Selvam" (only with both clues), KEYS pose, keys icon to Manikandan | none significant |
| 9 Safe dawn and end card | `p09_safe_dawn.jpg`, `p09_end_card.jpg` | RELIEF at the railing, dawn, beach and rock backdrop, end card in English and Tamil | Not a low angle from the sand; the railing camera looks out to sea instead. |

## 5. Sound events
| Check | Result |
|---|---|
| [AUTO] One request per occurrence, including rapid and held input (section 2) | PASS |
| [AUTO] 6 s Movie Maker capture of the real game: audio present | Mean −13.3 dB, music audible (before the −4 dB headroom change) |
| [HUMAN] Playtest 4 (Shriram, verbatim): "muting mutes the sound but pressing n does nothing to the sfx and i cant hear anything" | **FAIL → fixed (R11).** The SFX (RMS about −20 dBFS) were masked by the music (party RMS about −19 dBFS after −4 dB). |
| [AUTO] After R11: Movie Maker capture of the real game at the 8 PM loop start | Phone-buzz window (0–2.4 s) **−15.0 dB** vs music-only (4–8.5 s) **−25.2 dB**: the buzz is **+10.2 dB** above the music |
| [HUMAN] Playtest 5 after R11 (Shriram): "yes it works, all's good now" | **PASS**: each sound heard in real play; N mutes the effects |
| [AUTO] `test_audio_mix.gd`: music headroom ≤ −8 dB, ducking engages on an SFX and not when SFX is muted, N toggles SFX, M toggles Music, a muted SFX is still counted | **10 checks, 0 failed** |

## 6. Music
| Check | Result |
|---|---|
| [AUTO] Seam check, 3 repetitions | PASS (section 2) |
| [AUTO] Pause (low-pass and −8 dB), stop at dawn, restart at 8 PM, stopped at the end card | Implemented in `sound_bank.gd`; the stop and restart are exercised by `test_sound_triggers` (music_playing flag) |
| [HUMAN] Shriram heard the music in the real game ("muting mutes the sound") and approved the audio picks ("yes everything is okay") | Approved. A dedicated gaana-authenticity verdict (F8) wasn't given separately. |

## 7. Muted play
| Check | Result |
|---|---|
| [AUTO] Both buses muted → identical game outcome and event counts | PASS (section 2) |
| [HUMAN] Shriram, playtest 4: "muting mutes the sound" (M); his overall verdict "yes everything is okay" answered the muted-readability question as well | M confirmed. N was inaudible before R11 (the effects were masked). **Playtest 5 re-check after R11 (Shriram, verbatim): "yes it works, all's good now"**: SFX audible, N/M work, muted play OK |

## 8. Inspect-and-revise cycles
| # | Observation (evidence) | Change | Result |
|---|---|---|---|
| R1 | In-engine screenshots: the night read as lavender dusk; the white marble washed out (`evidence/revisions/R1-lighting-before.jpg`) | Night ambient `1b1a3c` → `100f26`, moonlight 0.25 → 0.08, string lights 1.6 → 2.8 | Warm light pools; the sky reads as night (`R1-lighting-after.jpg`) |
| R2 | Generated OVERHEAR came back as a hand at the ear, the same silhouette as PHONE (F5) | Prompt revised (head over the shoulder, hands down, no phone) | No longer PHONE, but now close to IDLE (limitation) |
| R3 | Generated WHITEOUT had a painted sun-flare | Prompt revised ("no light effects, no lens flare") | Clean |
| R4 | Screenshot p05: Advay hidden behind Manikandan; playtest 2: Advay walking through Hari | `ADVAY_AT_CAR` beside Manikandan; deck target moved to the far side | Fixed |
| R5 | Capture: the white-out stuck after a fast reset | `whiteout.gd` kills the running crash tween on reset | Fixed |
| R6 | **Shriram, playtest 1:** "the motion… feels too fake… looks so static… no lag… i don't hear any music" | Motion: a walk cycle by distance, accel/decel, step bob, breathing, turn squash, blob shadows, physics interpolation. Music: a Movie Maker capture showed music present. The film's capture log showed **playtest 1 happened in a capture window** (22 % speed, audio routed to the file). | Capture windows are now no_focus and fail the take on any foreign input. Motion improved (playtests 2–3). |
| R7 | Stable Audio Open output was **silent** (all-NaN) after a sampler workaround; caught by a level check | EDM DPM-Solver++ scheduler | Audible SFX |
| R8 | **Shriram's playtest screenshot:** Hari holding two phones (PHONE s302) | Swapped to s301 | Fixed |
| R9 | **Shriram, playtest 2:** "in loop 2 the dialogues seem repeated, since he's in shock…" | Loop-2 lines D8–D9d, K2–K3; a test asserts loop 2 ≠ loop 1 | Fixed |
| R11 | **Shriram, playtest 4:** "pressing n does nothing to the sfx and i cant hear anything". Measured: SFX RMS ≈ −20 dBFS vs music ≈ −19 dBFS, so the effects were masked | SFX loudness-normalised to −14…−17 dBFS RMS with a tanh soft limit at −1 dBFS; music −4 → −10 dB; music ducks −9 dB (60 ms attack, 0.7 s release) while an audible SFX plays; new `test_audio_mix.gd` | Buzz +10.2 dB over the music in an engine capture; 10/10 mix checks |
| R10 | **Shriram, playtests 2–3:** backgrounds "not sitting right… slapped on"; the painted pool and railing in the backdrops duplicated the 3D ones; the gate camera sat 5.8 m off the deck, framing the plinth face and a bright wall | Backdrops regenerated without the painted pool or railing (rev2); characters tinted by the scene light; environment fill; gate camera moved onto the deck; wall night-toned; haze 0.011; box-built palms tried and removed | Better framing and integration; the cards still read as 2D when the camera turns (limitation) |

## 9. Limitations (honest)
1. **2.5D look:** characters, the SUV and both backdrops are flat generated images. When the camera turns they read as cards; the SUV can't be seen from another side. Natural character motion would need rigged 3D models. **Next step:** A3 (Blender MCP) builds the SUV, the rock shrine and the fence posts as real 3D props.
2. **OVERHEAR is close to IDLE in silhouette.** The dialogue panel and the overheard call carry the meaning.
3. **Walk cycle:** the generated "passing" frames failed (the model returned strides), so IDLE is the passing frame. The cycle reads as walking at game size but is visibly a 4-frame swap.
4. **The in-game camera** doesn't do the storyboard's special angles (section 4).
5. **Sound and music picks** were provisional, made from measured descriptors (Claude can't listen). Whether the gaana sounds like Chennai is pending Shriram's ears. The music model's non-commercial licence (MusicGen, CC-BY-NC) would need replacing for a commercial release.
6. **Intro arrival still:** Hari is shown driving, not riding pillion (prompt not followed), and that villa has a different design from the in-game villa (F11).
7. **The first 7 commits** carry the git identity `shrirampolarace` (Shriram's work config, by mistake). From `97b6e7f` onward, commits use `Shriram Alagarasan <azhagarasan.s@northeastern.edu>`.

---

# Assignment 3: three Blender assets

**Versions:** Blender 5.2.2 LTS (the chapter used 5.1.2) · Godot 4.7.2.stable.official.ed1daf0bf · mcp-for-blender 2.1.9 (add-on panel: "Addon 1.8") · uv 0.12.21 · macOS (Apple M1 Pro).
**Check commands** (run from the repo root; `timeout` is GNU coreutils 9.12):
```bash
G=~/Downloads/Godot.app/Contents/MacOS/Godot          # where Godot lives on this Mac
timeout 120 "$G" --headless --path godot --script res://tests/check_a3_selftest.gd --fixed-fps 60   # the check can fail
timeout 120 "$G" --headless --path godot --script res://tests/check_a3_assets.gd   --fixed-fps 60   # the real assets vs the brief
```

| Check | Result | Evidence |
|---|---|---|
| Interface notes | **Done.** Six parts in Shriram's own words, plus their own screenshot | [BLENDER-NOTES.md](BLENDER-NOTES.md) |
| The check can fail (self-test) | **PASS 17/17** (after the stand-in fix below). Every predicted failure (A3-F1…F7) is caught on BoxMesh stand-ins | `godot/tests/check_a3_selftest.gd` |
| Baseline before assets | **FAIL 3/3** (no `.glb` yet). The expected honest starting point | `evidence/a3/check-a3-1792019299.json` |
| Size (Blender vs brief vs Godot bounding box) | **PASS, all three** (table below; within ±5 %, in fact exact to the millimetre) | `evidence/a3/check-a3-1792111213.json` |
| Upright and node scale 1,1,1 | **PASS.** Godot Y extent = briefed height; all 8 nodes per asset at scale (1, 1, 1); root basis identity | same |
| Origin (sits on the floor, measured from mesh vertices) | **PASS.** Lowest mesh vertex y = +0.0000 m for each; origin under the footprint centre | same; `godot/tests/a3_measure.gd` |
| Triangle count (Blender vs Godot, vs budget) | **PASS.** SUV 456 / 456 (≤ 480), shrine 266 / 266 (≤ 280), fence 108 / 108 (≤ 120); course limit 500 | Blender: `tools/blender/build_*.py` results; Godot: check |
| Shape count (≤ 6 basic shapes) | **PASS.** 6 mesh nodes each | check |
| Colours survive export | **PASS.** Every briefed colour found within ±0.04 (SUV 11, shrine 8, fence 3) | check |
| SUV front faces +X | **PASS.** Cabin centre x = −0.575 m | check |
| Imports and appears in `scenes/a3_showcase.tscn` | **PASS.** `godot --headless --path godot --import` reimported all three with no errors; the scene opens with no errors and shows the three beside Hari's 1.75 m billboard | `evidence/a3/godot-*.png` (engine screenshots) |
| **HUMAN CHECK: look** (Shriram orbited each asset in the running scene, including behind and below) | **Done, Shriram's words below** | below |
| What Claude got wrong | **Nine things, listed below**, each caught by a measurement, a `look`, a screenshot or Shriram | below |

**Final numbers (2026-10-15 20:44, brief revision 3):**

| Asset | Brief W × D × H (m) | Blender, measured from vertices | Godot headless bounding box (x × y-up × z) | Triangles | Shapes |
|---|---|---|---|---|---|
| SUV | 4.60 × 1.90 × 1.70 | 4.600 × 1.900 × 1.700, lowest z 0.000 | 4.600 × 1.700 × 1.900, lowest y 0.0000 | 456 (≤ 480) | 6 |
| Rock shrine | 1.20 × 1.00 × 0.90 | 1.200 × 1.000 × 0.900, lowest z 0.000 | 1.200 × 0.900 × 1.000, lowest y 0.0000 | 266 (≤ 280) | 6 |
| Fence segment | 2.40 × 0.12 × 2.10 | 2.400 × 0.120 × 2.100, lowest z 0.000 | 2.400 × 2.100 × 0.120, lowest y 0.0000 | 108 (≤ 120) | 6 |

Blender is Z-up and Godot is Y-up: the glTF exporter's +Y Up swaps the axes, so Blender's depth (Y) becomes Godot's Z and the height moves to Y with no rescale. The Blender column comes from the read-only measurement call at the end of each build (`tools/blender/build_*.py`), which reads the same numbers the sidebar's Dimensions show, but per asset rather than per part.

**Inspect-and-revise cycles (all from observation; full code history in `tools/blender/`, brief revisions 2 and 3 in CHANGE-BRIEF.md):**
1. **SUV, build 1 → 2** (`18b3c9c` → `18d683e`). Build 1 matched revision 1 exactly (4.60 × 1.90 × 1.85 m, 200 tris). Shriram, in Blender: *"the suv in this blender should resemble a modern mercedes or a bmw suv, the one on blender looks pretty basic"*. Build 2: long glasshouse, raked windscreen, light bars, silver wheels, 1.70 m.
2. **SUV, build 2 → 3** (`1863c9b`). Shriram asked for a windscreen, four doors, separate windows, an opening tailgate with a handle, a grille, individual headlights, fog lamps and an exhaust. Build 3 does it with faces and flat colours on the same 6 shapes; the wheels dropped from 12 to 10 segments to stay under 500 triangles.
3. **SUV, build 3 → 4** (`09a9c16`). Shriram: *"the sides of the suv doesn't look good and proper, it is not equal sized,a dn that doesn;t look like a speartion, fix that"*. Equal 1.05 m doors, 3.5 cm near-black seams centred on the A, B and C pillars (measured seam centres x = −1.05, 0.00, +1.05).
4. **Shrine.** Revision 1's saffron box and cone roof contradicted the story bible (*"just a rock, with no building"*); Shriram chose the lore, then asked for the goddess on the rock and a reachable lamp with a real flame. Result: a relief goddess (saree silhouette, gold girdle, crown) on a sea-blue wave band in an arched niche, a brass lamp holder and teardrop flame on the sand at the front.
5. **Fence.** Revision 1's steel fence didn't match the A2 beach art; Shriram chose wooden posts and ropes.
6. **In Godot** (`f93ec6e`): the engine screenshot `evidence/a3/godot-shrine-front-BEFORE-facing-suv.png` showed the goddess facing the SUV's tail 1.3 m away. The showcase now turns the shrine's *slot* −90° (the asset keeps an identity transform, so the check still holds) and adds a flickering lamp light, since the model itself can't animate.

**HUMAN CHECK: look**: Shriram ran the showcase, pressed 1/2/3 and orbited each asset, including behind and below, beside Hari's billboard. Shriram's words, verbatim (typos included):
- **Fence:** *"this fence might be small , but this will be the one in the middle and there will be abunch of long fences surrounding it to cover the full lenth of the house so the villagers won't be able to enter, and the other things will be electrecuted as well, which is why it looks small, and because of the limitation, it was not able to say private porterty so i added a red rectangle in the middle"* (Claude built the sign; Shriram moved it to the middle in the hand edit).
- **SUV:** *"the suv is perfect for its colour and everyhting but in reality when i design it will be much better as it will not be refined to these shapes and it will look like a regular suv and not rectangle like this, with the wheels and everything bu t i'ms atisfied how it kookes given the conditons"*
- **Shrine:** *"the shrine actually looks great and it depicts the goddes on the rocka dn the flame on the side looks great too, in future i will work on getting the goddess right nd making it much more look realistic"*
- No missing faces or wrong colours were reported. No other person has looked at the scene; none is claimed.

**What Claude got wrong (each caught, each logged where it happened):**
1. The brief priced an icosphere at "subdivisions 1" as 80 triangles. In Blender that's the bare 20-triangle icosahedron; 80 needs subdivisions 2 (corrected in revision 2).
2. The rock first measured 1.141 m long, not 1.20: an icosphere doesn't reach its radius along X. Caught by `get_scene_info`; stretched to 1.200 (shrine call 1b).
3. SUV build 2: "raise the nose and tail" raised the whole underside, because a cube only has corner vertices (kept, disclosed).
4. SUV build 2: the silver wheel face didn't apply on the first wheel; caught with `look`, fixed (call 3b). Cause: material indices set before the mesh had material slots.
5. SUV build 3: door seams too thin and dark, front door longer than the pillars implied. Caught by Shriram (cycle 3).
6. Fence: the sign first floated between the ropes, touching nothing. Caught with `look`, moved onto the middle rope (call 6b).
7. Export: reading the exporter's format list returned an empty list (dynamic enum); then opening a `.blend` inside the same call lost the window context the exporter needs. Fixed by passing `"GLB"` and opening and exporting in separate calls (`tools/blender/export_glb.py`).
8. Godot showcase: the goddess faced the SUV (cycle 6).
9. The self-test's "correct" fence stand-in kept revision 1's steel colours after the brief changed, so it failed 1 of 17. The assertion was kept; the stand-in now uses revision 3's colours (`81c1666`). A green report would have been easy to get by deleting the colour row; that wasn't done.

**Shriram's hand edit** is recorded in [BLENDER-NOTES.md](BLENDER-NOTES.md). The check also caught it mid-way: with the sign dragged by eye to y = −0.085, the fence measured **0.16 m deep instead of 0.12** (a 33 % size failure) and the scene had **8 shapes** after the duplicates. Both were fixed by Shriram before the export.

**What the check does and does not show:** it measures what arrived in Godot: mesh-vertex bounding box, node scales, the lowest vertex height, triangles, mesh count and albedo colours. It cannot tell whether an asset reads as an SUV, a shrine or a fence, whether its colours suit the night lighting, or whether it fits the game's cel-shaded style. Those are Shriram's human checks. Shape count is inferred from mesh nodes, so objects joined in Blender would hide it.

**Known limitations:** each asset is a silhouette of at most 6 basic shapes (no wheel arches, mirrors or door handles on the SUV; a figure, not a portrait, for the goddess); the sign can't carry lettering without a painted texture; the flame is static in the model (the flicker is a Godot light); the assets sit in the A3 showcase, not yet in the A2 night slice, so they haven't been judged under the game's night lighting; the triangle and shape counts trust Godot's mesh nodes (objects joined in Blender would hide the shape count).

---

# Assignment 5: shaders and materials

Godot 4.7.2.stable.official.ed1daf0bf, renderer Forward+, macOS 26.6.2 (Apple M1 Pro). Source revision: the commit
tagged `a5`. The captures and the film were made from builds at `6286cc3` and `bb2c156`, whose game source
is identical to `a5`'s (`git diff bb2c156 a5 -- godot scripts` is empty). A fresh clone (A5.11) repeats every A5 count below. Commands run through `scripts/run-test.sh`. A headless run proves that the shaders
parse, that their uniforms are declared and driven as specified, and that the materials are wired as audited. It proves
nothing about the look: every visual rule below ends in a capture with the real renderer or a human check.

## A5.1 Test results (final run, 2026-11-01)

| Test | fps | Result | Log |
|---|---|---|---|
| `test_night_skip.gd` (new) | 30 / 60 / 144 | **33/33** each | `logs/test_night_skip_{30,60,144}fps.log` |
| `test_materials.gd` (new: audit + review) | 60 | **156/156** | `logs/test_materials_60fps.log` |
| `test_materials.gd` from an empty cache (`rm -rf godot/.godot`, reimport) | 60 | **156/156**, no `.import` diff | `logs/fresh-cache/` |
| `normal_map_check.gd` (new) | 60 | **11/11** | `logs/normal_map_check_60fps.log` |
| `test_assets_present.gd` | 60 | 70/70 (baseline 70/70) | |
| `test_audio_mix.gd` | 60 | 10/10 (baseline 10/10) | |
| `test_sound_triggers.gd` | 60 | 53/86 FAIL (baseline 53/86); unpinned 86/86 | `logs/final-no-fixed-fps/` |
| `test_loop_logic.gd` | 60 | 4/36 FAIL (baseline 4/36); unpinned 36/36 | `logs/final-no-fixed-fps/` |
| `test_slice_smoke.gd` | 60 | 4/13 FAIL (baseline 4/13); unpinned 13/13 | `logs/final-no-fixed-fps/` |
| `check_a3_assets.gd` / `check_a3_selftest.gd` | 60 | 31/31, 17/17 (baseline) | |

The three failing suites fail only under `--fixed-fps`, before and after A5, because `Story._now()` measures wall-clock
time (`godot/autoload/story.gd:203`). This is a known A2 limitation and out of scope for A5 (CHANGE-BRIEF.md §1.6).

## A5.2 Mutations (each must exit 1)

| # | Change (made by hand by Shriram, then restored) | Test | Result | Evidence |
|---|---|---|---|---|
| m1 | `night_skip.gdshader`: deleted the `;` on the colour line | `test_night_skip.gd` | 4 fail, exit 1: `SHADER ERROR: Expected a ';'`, empty uniform list | `logs/mutations/m1_*` |
| m2 | `night_skip.gdshader`: renamed `skip_amount` to `skip_amt` | `test_night_skip.gd` | 2 fail, exit 1 (source regex + uniform list). **All 22 rule checks still passed.** | `logs/mutations/m2_*` |
| m3 | `deck_marble.gdshader`: removed `source_color` from `albedo_tex` | `test_materials.gd` | 1 fail, exit 1 | `logs/mutations/m3_*` |

m2 is the important one: the driver kept calling `set_shader_parameter("skip_amount", …)` on a shader that no longer
declared it, and Godot raised no error. Reading the value back returns what was stored, so a round-trip test passes.
Only the assertion on `get_shader_uniform_list()` catches a rename. After each mutation `git diff -- godot/shaders/`
was empty.

## A5.3 Night-skip rules (CHANGE-BRIEF.md §1.5): machine checks

The test holds T through `Input.parse_input_event` and samples `skip_amount` every frame from a node with
`process_priority = 1000`.

| Rule | 30 fps | 60 fps | 144 fps |
|---|---|---|---|
| R1 first value (before T) / last value (T held) | 0.0 / 1.0 | 0.0 / 1.0 | 0.0 / 1.0 |
| R1–R3 fade-in 0.25 s ± one frame | 0.2667 s (8 frames) | 0.2500 s | 0.2500 s |
| R1–R3 fade-out 0.5 s ± one frame | 0.5000 s | 0.5000 s | 0.5000 s |
| R4 re-press mid-fade-out continues, no drop | PASS | PASS | PASS |
| R5 release mid-fade-in falls from the peak at the fade-out rate | PASS | PASS | PASS |
| R6 `Engine.time_scale = 0.5`: 0.25 s game time = 0.5 s real | 15 frames | 30 frames | 72 frames |
| R7 paused tree: value frozen, resumes on unpause | PASS | PASS | PASS |
| R8 material on `HUD/StatusBar` only; F3 no other HUD node has one | PASS | PASS | PASS |
| R9 crash phase with T held: falls to 0 | PASS | PASS | PASS |

At 30 fps the fade-in ends one frame period late (8 × 1/30 s), which is inside the stated tolerance. F1 (counting frames)
would have made it 0.5 s.

## A5.4 Night-skip colour: captures against the predictions (CHANGE-BRIEF.md §1.8)

`tools/capture_a5.gd -- glow`: a windowed run with the real renderer. This is a **scripted capture**: the driver is
stopped, `skip_amount` is set from code, and the tree is paused so nothing behind the bar moves. The predictions in §1.8
are the colour out of `fragment()`. The capture shows it after alpha blending, so the predicted on-screen value is the
§1.8 transparency formula applied to the scene pixel, measured with the bar hidden (P1 (132, 61, 50), P2 (143, 119, 141)).

| skip_amount | P1 battery (200, 31) captured | predicted on screen | P2 bar (300, 46) captured | predicted on screen |
|---|---|---|---|---|
| 0.0 | (245, 244, 244) | (245, 244, 244) | (63, 54, 69) | (63, 54, 69) |
| 0.5 | (247, 221, 196) | (247, 221, 196) | (100, 75, 73) | (100, 75, 73) |
| 1.0 | (249, 197, 147) | (249, 197, 147) | (137, 97, 78) | (137, 97, 78) |
| 2.0 (set from code) | (253, 151, 51) | — | (210, 139, 87) | — |

- **All predictions hold within 1 per channel.** (Corrected in review: the predicted P2 at 0.0 was first printed as
  (63, 54, 68) by a rounding step in the capture tool; 0.6 × 20.4 + 0.4 × 141 = 68.64, so the prediction is 69.) So `skip_tint` arrives unconverted, as the §1.8 assumption said.
- **`hint_range` does not clamp a value set from code:** at 2.0 the blend fraction is 1.0 and P1 becomes the pure tint
  over the bar. This confirms Part 3 answer 7. The driver keeps the value in 0–1 with `move_toward`.
- **F3:** 0 pixels changed outside the status bar between 0.0 and 2.0.
- **Contrast on screen** (battery vs bar, from the captured pixels): 10.48:1 at 0.0, 6.09:1 at 0.5, **3.46:1 at 1.0**
  (≥ 3:1, PASS), 1.27:1 at 2.0. The prediction before transparency was 4.47:1 at 1.0. The bright scene behind the 60 %
  bar lowers the real contrast, which §1.8 anticipated. `tint_strength` stays 0.5.
  Method (same as §1.8): each captured channel c/255 is decoded from sRGB (c ≤ 0.04045: c/12.92, else
  ((c+0.055)/1.055)^2.4), then L = 0.2126 R + 0.7152 G + 0.0722 B and ratio = (L_light + 0.05) / (L_dark + 0.05).
  At 1.0: P1 (249, 197, 147) gives L = 0.6218, and P2 (137, 97, 78) gives L = 0.1442, so (0.6218 + 0.05) / (0.1442 + 0.05) = **3.46**.
  Inputs: `evidence/a5/glow_skip_1_0.png` at (200, 31) and (300, 46).

Captures: `evidence/a5/glow_*.png`.

**Debug key (the course's `capture()` in a real windowed run):** `night_skip_driver.gd` binds **F9** in debug builds.
It stops the driver, sets each value, waits for `RenderingServer.frame_post_draw` and saves the viewport. Shriram
pressed it in a normal run (`godot --path godot`, not paused, full screen, so the frame is 3456×1944 and the predicted
pixels are scaled by 2.7). Captures: `evidence/a5/debug-key/skip_*.png`.

| skip_amount | P1 (F9) | P2 (F9) |
|---|---|---|
| 0.0 | (245, 244, 244) | (63, 53, 67) |
| 0.5 | (247, 221, 195) | (100, 75, 72) |
| 1.0 | (249, 198, 147) | (136, 96, 77) |
| 2.0 | (253, 151, 51) | (210, 139, 86) |

These are within 1–2 per channel of the tool captures. The scene behind the semi-transparent bar was not frozen this time.

**OS screenshot vs engine capture** (Shriram took a macOS screenshot of the same full-screen run; neither image is
paused, so they are a few frames apart): `evidence/a5/os-vs-engine/`.

| Pixel | Engine capture (F9) | OS screenshot (3452×2108, letterboxed, profile "Display") | Δ |
|---|---|---|---|
| P1 battery fill | (245, 244, 244) | (243, 243, 244); (243, 243, 244) after converting the profile to sRGB | ≤ 2 |
| P2 bar | (63, 53, 67) | (73, 61, 66); (75, 60, 66) after conversion | up to 12 |

**Which I trust: the engine capture.** It is the frame Godot drew, at viewport resolution, before macOS scales it
or tags it with the display's colour profile. The OS screenshot is 4 px narrower than the engine frame, has
letterbox bars, and its own colour profile, so a predicted coordinate lands on a resampled pixel. The near-opaque
battery fill agrees within 2. The bar is 60 % transparent over a scene that moved between the two images, and it
differs by up to 12; that difference can't be blamed on the profile alone. Every measurement in this report uses
engine captures.

## A5.5 Marble: textures, imports, normal map, materials

- **Provenance:** Poly Haven Marble 01 and Floor Tiles 06, Rob Tuytel, CC0, downloaded 2026-10-29; file sizes match the
  API listing (`godot/assets/textures/marble_01/ATTRIBUTION.md`).
- **Imports:** set explicitly per §2.2 and pinned by `test_materials.gd` through `ConfigFile`. The resulting format is
  measured with `get_image().get_format()`: diff/rough DXT1, nor_gl RGTC_RG, nor_dx and hint strip RGB8 uncompressed.
- **Curl check calibration** (course `curl_ratio`, stride 4): Floor Tiles 06 GL file 0.162 read as OpenGL / 1.838 read as
  DirectX; the DX file is the reverse. So the sign is not reversed. Threshold from that pair: < 0.5 right convention,
  > 1.5 wrong. Marble 01: 0.637 / 1.363. It is too flat to clear the calibrated thresholds (it drifts toward 1, as the
  assignment warns), but the direction is right; asserted as direction only.
- **Audit:** `prompts/a5/prompt-3.txt`, run as a scoped `claude -p` (`prompts/a5/session-3.jsonl`), unedited in commit
  `a1acfaa`. The agent tried three times to restore `project.godot` (twice `git checkout`, once `git restore`); all three were denied by the scope.
  Review in commit `b8179c3`: every enum was confirmed by measurement, one unmeasured number ("~2700 K") deleted, one
  finding corrected, one added (fog). The test had a real gap: hint checks were substring matches, so `source_color`
  added to a **data** sampler (F6) still passed. Fixed with one assertion per data sampler.

## A5.6 Hint experiment (CHANGE-BRIEF.md §2.5)

`tools/capture_a5.gd -- hint`, real renderer, centre pixel of each band:

| Quad | band 64 | band 128 | band 192 | Prediction |
|---|---|---|---|---|
| A `source_color` | 64 | 128 | 192 | 64 / 128 / 192 ✓ |
| B no hint | 137 | 188 | 225 | 137 / 188 / 225 ✓ |

Capture: `evidence/a5/hint_quads.png`. The same bytes are shown unchanged when they are decoded as sRGB colour, and
brighter when the data is encoded for the screen without being decoded first.

## A5.7 Interface sweep (marble_dry, slice at 10:00 PM held, glow off for comparison)

`tools/capture_a5.gd -- sweep`. Each float uniform is set to both ends of its `hint_range`, then back to the default.
The tree is paused, so every frame has the same framing. Sheet: `evidence/a5/sweep_sheet.png`.

"Observed" was written by Claude from the captures and checked by Shriram against `evidence/a5/sweep_sheet.png`.

| Uniform | Low end | High end | Observed |
|---|---|---|---|
| `tile_size_m` | 0.25 | 4.0 | Clear: tiny busy slabs at 0.25; large slabs with visible veins at 4.0 |
| `roughness_scale` | 0.0 | 2.0 | Moderate: glossier, warmer reflection near Hari at 0; flatter and chalkier at 2 |
| `specular_amount` | 0.0 | 1.0 | Clear: the light pool under the string lights grows and brightens at 1.0 |
| `normal_depth` | 0.0 | 2.0 | Barely visible: Marble 01 is polished and its normal map is very flat (same reason the curl ratio drifts toward 1) |
| `albedo_tint` | — | — | colour, not swept |

Defaults: `sweep_defaults.png` and `sweep_back_to_defaults.png`, identical framing. **Settings that break the look**
(Claude's reading of the sheet): `tile_size_m = 0.25` shrinks the slabs into a busy, gravel-like texture that no longer
reads as marble flooring at this camera distance. `roughness_scale = 2.0` clamps most of the roughness map to 1, so
the polished look is lost. The other ends stay plausible.

## A5.8 Human checks

| Check | Status |
|---|---|
| Glow colour at 0 / 0.5 / 1 against predictions | Done by capture (A5.4) |
| `hint_range` with 2.0 from code | Done by capture (A5.4) |
| Hint experiment | Done by capture (A5.6) |
| **One shader, two materials: shader edit** (Shriram, editor, 2026-11-01) | Shriram changed `deck_marble.gdshader:27` to multiply `ALBEDO` by 0.3 and saved. All four floors went dark, the three dry floors and the wet strip behind the pool, because both materials use the one shader. Shriram: "yes it does, and once it is removed it is lighter." Restored; `git diff -- godot/shaders/` empty. `evidence/a5/human/checkA_*.png` |
| **One shader, two materials: material edit** (Shriram, editor) | Shriram set `albedo_tint` on `marble_wet.tres` to red in the Inspector: only the strip behind the pool turned red; the three dry floors did not change. Shriram: "it is changed, now back." Undone without saving; `git diff -- godot/materials/` empty. `evidence/a5/human/checkB_*.png` |
| **Playtest: glow and seams** (Shriram, F5, real input) | Shriram held T several times in a real run (`>> x8` and the orange bar in `checkC_playtest_T_held_x8.png`) and walked the deck to check where the floor planes meet (`checkC_floor_seam.png`: the tile pattern continues across the seam, as world-XZ UVs intend, F10). Shriram: "i did everythig that you tolod me to do, everything is perfect now." |
| Editor rewrites on first open (F9) | Observed: opening the editor rewrote `project.godot` (dropped default-valued keys, including the explicit `forward_plus` line) and added a uid to `default_bus_layout.tres`. Saved as `logs/editor_rewrite_f9.diff` and restored. In the second session (human checks, F5) it also re-saved `slice.tscn` and `intro.tscn` with uids and reordering: `logs/editor_rewrite_f9_session2.diff`, restored, A5 tests rerun 33/33 and 156/156. **No `.import` file was rewritten in either session.** |

## A5.9 What no headless run here can show
Whether the glow reads as "skipping" to a player; whether the marble looks like polished stone, or the wet strip like
wet stone; whether the tiling seams line up at the plane edges. Headless never draws, so all of these come from captures
and my own eyes.

## A5.10 Inspect-and-revise cycles (each driven by an observation)

| # | Observation | Revision | Result |
|---|---|---|---|
| 1 | The first marble sweep frames had different framing: the camera rig and Hari kept moving between shots, so min/max could not be compared. | `tools/capture_a5.gd` pauses the tree after placing Hari, then sweeps. | Recaptured with identical framing (`evidence/a5/sweep_sheet.png`). |
| 2 | Reading the audit's test: the hint checks were substring matches, so a data sampler that gained `source_color` (F6) would still pass 145/145. | One assertion per data sampler that `source_color` is absent; imported formats and slice environment pinned. Own commit `b8179c3`, no assertion deleted or weakened. | 156/156; fresh cache 156/156; m3 still exits 1. |
| 3 | Claude's first `normal_map_check.gd` used its own curl formula, but the audit prompt preloads the course's `curl_ratio()`. | Replaced it with the course function before committing, and recalibrated. | Floor Tiles 06: 0.162 / 1.838; the threshold is set from that pair. |
| 4 | On-screen contrast at full glow measured 3.46:1, not the predicted 4.47:1. | None needed: the brief's rule is ≥ 3:1 and §1.3 says to lower `tint_strength` only below 3:1. The cause, the scene behind the 60 % bar, is recorded. | `tint_strength` stays 0.5. |

## A5.11 Fresh clone (2026-11-01, ~19:00)

`git clone` of commit `0f1d1d5` into an empty folder, so there's no `.godot` cache. Then `godot --headless --path godot --import`
(rc 0), then each test through `scripts/run-test.sh`. The game source in that commit is identical to the film's revision
`bb2c156` (`git diff --stat bb2c156 0f1d1d5 -- godot scripts` is empty). Commits after it change only docs and film records,
so the `a5` tag has the same game source. Logs: `logs/fresh-clone/`.

| Test | fps | Result |
|---|---|---|
| `test_materials.gd` | 60 | 156/156 PASS (first import, from the clone) |
| `normal_map_check.gd` | 60 | 11/11 PASS |
| `test_night_skip.gd` | 30 / 60 / 144 | 33/33 PASS at each |
| `test_assets_present.gd` | 60 | 70/70 PASS |
| `test_audio_mix.gd` | 60 | 10/10 PASS |
| `check_a3_assets.gd` | 60 | 31/31 PASS |
| `check_a3_selftest.gd` | 60 | 17/17 PASS |

Not rerun here: the three A2 suites that fail only under `--fixed-fps` (`Story._now()` wall clock, A5.1). Their counts
are unchanged and out of scope.

---

# Assignment 6: particle effects

Source: commits after `3ca0909` (see each section). Godot 4.7.2.stable.official.ed1daf0bf · Forward+ · macOS 26.6.2 ·
Apple M1 Pro. Tests run by Shriram and by Claude through `scripts/run-test.sh`, mode stated per line.

## A6.1 Baseline (before any A6 code, commit `ef3c58d`, `logs/a6-baseline/SUMMARY.txt`)

| Test | Mode | Result |
|---|---|---|
| test_assets_present | 60 | 70/70 PASS |
| test_audio_mix | 60 | 10/10 PASS |
| test_sound_triggers | realtime | 86/86 PASS (60: 53/86 fail, the known A2 `Story._now()` wall-clock limitation) |
| test_loop_logic | realtime | 36/36 PASS (60: 4/36 fail, same cause) |
| test_slice_smoke | realtime | 13/13 PASS (60: 4/13 fail, same cause) |
| check_a3_assets | 60 | 31/31 PASS |
| check_a3_selftest | 60 | 17/17 PASS |
| test_night_skip | 30 / 60 / 144 | 33/33 PASS each |
| test_materials | 60 | 156/156 PASS |
| normal_map_check | 60 | 11/11 PASS |

The new wrapper's realtime mode is the pinned mode for the three A2 suites from A6 on.

## A6.2 Effect A configuration test and mutations

`./scripts/run-test.sh test_footstep_scuff_config.gd 60` → **126/126 PASS** (after tuning r1, commit `e537855`).

Mutations, made by Shriram in `godot/effects/footstep_scuff.tscn` and restored with `git checkout` (logs in
`logs/a6-mutations/`):

| # | Mutation | Config test | What it showed |
|---|---|---|---|
| M1 | Godot 3 name: SoftDust `initial_velocity_min = 0.25` → `initial_velocity = 0.25` | **exit 1** (125/126; `[FAIL] SoftDust initial_velocity_min = 0.25 m/s   0.0`) | The scene loaded with no error and the value silently fell back to the default 0. **The effect still fired** in the preview (Shriram: "yes it fired"). In 4.7.2 `initial_velocity` exists only as an editor-only `Vector2` alias, and a float written to it is dropped (CHANGE-BRIEF §0). |
| M2 | Value drift: SoftDust `spread` 80 → 30, brief unchanged | **exit 1** (125/126; `[FAIL] SoftDust spread = 80 deg   30.0`) | The test catches drift between the scene and the brief. |

## A6.3 Effect A state test (retrigger: overlap)

`./scripts/run-test.sh test_footstep_scuff_trigger.gd 60` → **19/19 PASS** (mode: fixed 60 fps; real D, E and P key
presses through the harness; the trigger function is never called directly). Proves: no scuff on load, while dialogue
locks movement, standing still, or paused; **exactly one scuff per footfall** (3 scuffs for 3 contacts in 1.91 m,
check added in Claude's review, commit `c9a07cd`); each at Hari's floor projection (Y = 0, XZ within 0.08 m); **two
contacts inside one 1.15 s lifetime give two distinct, simultaneously alive instances** (overlap, not restart or
ignore); the scuffs are freed with the level. Cannot prove: the look, size and fade (strips and play); "Hari freed while
the level persists" (the slice itself dereferences Hari every frame; the trigger's `is_instance_valid` guard is in
`footstep_scuff_trigger.gd`, untested).

## A6.4 Effect B configuration and state tests

- `./scripts/run-test.sh test_string_light_moths_config.gd 60` → **255/255 PASS**, including turbulence, the three
  attractors (`radius 1.0`, `strength 0.3`, `cull_mask 4294967295`), preprocess 2.4 s, `use_fixed_seed` off in the effect
  scene, and the tuned quad size, colour ramp and solid texture.
- `./scripts/run-test.sh test_string_light_moths_controller.gd 60` → **63/63 PASS** (fixed 60; real E, P and T keys).
  Proves: emitting at load at 8 PM; **P freezes** (`can_process()` false, state byte-equal over 30 paused frames);
  **hidden stops emission, shown again restarts**; holding T to 5:00 AM stops emission and **hides the group 2.4 s
  later**; shown after the cutoff stays off; `amount` (12) and `amount_ratio` (1.0) never change. Cannot prove: that the
  group looks populated on the first frame or after a restart, or the fade's look (headless runs no GPU particle process).

## A6.5 Headless CPU price (Step 7)

`./scripts/run-test.sh cost_effects.gd 60 300` (`logs/cost_effects_60fps.log`), per-frame CPU time, n = 300 each:

| Case | Mean | SD |
|---|---|---|
| Empty scene (control) | 5.8 µs | 0.7 |
| Slice, both effects off | 27.8 µs | 2.2 |
| Effect A, 4 bursts alive (60 particles) | 41.0 µs (**+13.2 µs**) | 8.8 |
| Effect B, 3 emitters on (36 particles) | 31.1 µs (+3.3 µs, within one SD) | 8.3 |

- The control and the slice differ by 22 µs, so the script is not measuring itself.
- **A (CPU particles)** costs about 0.013 ms of CPU per frame, against the brief's prediction of 0.04 ms and budget of
  **0.15 ms: within budget**.
- **B (GPU particles)** is indistinguishable from off: its headless price is near zero by construction, because the
  dummy renderer runs no particle process (CLAUDE.md headless facts). Its budget is compared on GPU time, A6.6.

## A6.6 GPU price (HUMAN CHECK, Shriram, 2026-11-08)

Editor run (Play), Godot 4.7.2, Forward+ on **Metal**, **Apple M1 Pro (Apple7)**, window 1278×719
(`evidence/a6/use-it/visual-profiler-*.png`).

- **Visual Profiler:** the GPU column reads **0.0 ms on every row** (Prepare Render, Update GPU, Render Viewport, Render
  3D) with Effect A at its heaviest (walking under the lights) and Effect B at its heaviest (standing under the lights).
  The CPU column reads 0.01–0.14 ms. A real scene cannot cost the GPU 0 ms, so the profiler is receiving **no GPU
  timestamps** in this setup: **GPU time could not be measured under Metal.** (Under Vulkan it can: A6.6b.) Recorded as a limitation; the budget
  comparison below uses frame time instead.
- **FPS with vsync off** (debug key F10; Debugger → Monitors → FPS): about **280 fps** with both effects off (F11) and
  **260–270 fps** with both on. Both are far above the display's refresh rate, so the comparison is **not capped**.
  Frame time: 3.57 ms off vs 3.70–3.85 ms on, so **both effects together add about 0.13–0.28 ms** of whole-frame time
  (CPU and GPU together, since FPS can't separate them).
- **Against the budgets** (brief Part G, ≤ 0.20 ms GPU each): the two effects *together* cost 0.13–0.28 ms of frame
  time, so each is plausibly within 0.20 ms, but GPU time per effect was not measured. **Not confirmed.**

## A6.6b GPU time under Vulkan (HUMAN CHECK, Shriram, 2026-11-08 ~21:20–21:34)

**Setup.**
- Shriram re-ran the GPU price from the editor with **Main Run Args `--rendering-driver vulkan`**, a run-instance
  setting only; no project setting was changed. The game's banner reads "Vulkan 1.2.334 - Forward+ - Using Device #0:
  Apple - Apple M1 Pro" (`evidence/a6/gpu-vulkan/1-vulkan-banner.png`).
- Under Vulkan (MoltenVK) the Visual Profiler's GPU column **does report times**; under Metal it read 0.0 (A6.6). The
  game's own driver is Metal, so these are Vulkan figures on the same GPU.
- Measure: Frame Time (ms). Effects toggled with F11, which turns both effects off or on together. Each row is **one
  frame**.

| Set | State | Clock · frame # | GPU Render Viewport | GPU Render 3D | Screenshot |
|---|---|---|---|---|---|
| 1 | Both on, standing under the lights | 10:00 PM · 12080 | 4.02 ms | 3.58 ms | `2-both-on-standing-under-lights.png` |
| 1 | Both off, same spot | 12:00 AM · 16440 | 3.45 ms | 3.36 ms | `3-both-off-standing-under-lights.png` |
| 1 | Both on, walking, scuffs visible | 2:40 AM · 22253 | 4.79 ms | 4.65 ms | `4-both-on-walking-scuffs.png` |
| 1 | Both off, walking (near the SUV, a different view) | 4:40 AM · 26590 | 5.99 ms | 5.90 ms | `5-both-off-walking-near-suv.png` |
| 2 | Both on, walking, scuffs visible | 8:35 PM (loop 2) · 29948 | 4.26 ms | 4.08 ms | `6-set2-on-walking.png` |
| 2 | Both on, standing under the middle span | 10:03 PM · 33113 | 3.22 ms | 3.12 ms | `7-set2-on-standing.png` |
| 2 | Both off, same spot and view | 11:23 PM · 36015 | 3.26 ms | 3.16 ms | `8-set2-off-standing.png` |
| 2 | Both off, walking (view framed nearer Advay) | 1:22 AM · 40349 | 2.25 ms | 2.14 ms | `9-set2-off-walking.png` |

A middle attempt is kept in `gpu-vulkan/discarded-profiler-stopped/` but not used. The profiler had been stopped, so
all four of its screenshots show the same frame (# 6835).

**Reading (Claude; Shriram took the readings):**
- **Standing, same view (B is the only effect active):**
  - Set 1: on − off = **+0.57 ms** (Render 3D +0.22 ms).
  - Set 2: on − off = **−0.04 ms** (Render 3D −0.04 ms).
  - The two same-view pairs disagree by more than the 0.20 ms budget. Single frames vary more than the moths cost, so
    the moths' GPU time is **below what a one-frame comparison can resolve**.
- **Walking (A and B on vs both off):**
  - Set 1 gives −1.20 ms; set 2 gives +2.01 ms.
  - In both pairs the camera framed a different part of the deck for "off", so the difference follows the view, not
    the effect. The opposite signs show this. **No A figure can be drawn from them.**
- **Budget (Part G, ≤ 0.20 ms GPU each): still not confirmed.**
  - This is now for a measured reason, not a missing one: whole-frame GPU time is 2.1–6.0 ms, and in the one clean
    pair (set 2, same view) the effects' share is indistinguishable from zero.
  - Confirming the budget would need an average over many frames per state at a fixed camera, which the Visual
    Profiler's per-frame table doesn't provide.

## A6.7 Human checks in play (Shriram, 2026-11-08, real game, 1280×720)

| Check | What Shriram saw |
|---|---|
| A, normal play (r1) | "walking through darkest stretches and lightest stretches i see it clearly and yes it is ankle size at normal window size and yes everything feels the same as before" |
| A, look (r1) | "the scuff is kinda unnatural ... and the scuff only appears in the backward leg" → tuning r2; position kept as a limitation |
| A, rapid repeats (r2) | "yes it stays for a while and then disappears, that is natural" |
| B, darkest stretch | "in the darkest wall, i don't see moths but only the steps dust as im walking" (moths exist only at the string lights, x 6–18, by design) |
| B, screen edge | "moths stay, they don't pop but they move in the screen which is natural" |
| B, scene load | "the moth are already there" (preprocess). Stop + Play again "does not work idk why" (not investigated) |
| Pause (P) | "yes the moth and scuffs freeze, they stay exactly where we paused" (`evidence/a6/use-it/paused-moths-and-scuffs-frozen.png`) |
| Hidden (F11 off/on) | "yes it comes back already filled in at the same place they disappeared" |
| Dawn (hold T to 5:00 AM) | "yes they just fade away, there is nothing there when the dawn comes, but the lights are still there" |
| Hari "floating" | Shriram: "the legs aren't actually on the floor": A3 sprite and shadow, out of scope, recorded as a limitation |

## A6.8 Claude against Shriram (strip readings)

- **A r0:** Claude read the timing as matching the brief (gone by 0.8 s, as set); Shriram judged it "way too fast". The
  verdict went with Shriram, which made r1 an observation-driven revision of the intent itself.
- **A r1 → r2:** the "cotton ball" problem came from Shriram's play, not from Claude's strip reading.
- **B r0–r2:** Claude's readings blamed size (r0) and then contrast (r1) and predicted r2's dark colour would make the
  moths stand out; Shriram still could not see them. The real cause, an almost transparent agent-made texture, was
  found only after Shriram's third "can't see" (TUNING.md, Effect B r2–r3).

## A6 — Generated Particle Shader Notes

**1. Shader type — line 3**

Line 3 says `shader_type particles;`. This tells Godot the shader is responsible for particle behavior rather than drawing the actual moth image.

**2. Start and process functions — lines 313 and 366**

`start()` begins at line 313 and runs when a particle is spawned. It sets up the particle's initial values.

`process()` begins at line 366 and updates the particle as it moves through its lifetime.

**3. Initial velocity — lines 232 and 355**

Line 232 chooses a random initial speed between `initial_linear_velocity_min` and `initial_linear_velocity_max`.

Line 355 combines that speed with a random direction based on the spread. This is why the moths don't all start moving in exactly the same direction.

**4. Gravity — lines 399 and 412**

Line 399 adds gravity to the force calculation. Line 412 uses that force and the frame's `DELTA` to update the particle's velocity.

For my moth effect, I set gravity to `(0, 0, 0)` because I want them to move around the lights rather than fall toward the ground.

**5. Colour over life — line 255**

Line 255 samples `color_ramp` using the particle's lifetime progress. This lets the moths fade in, remain visible for most of their life, and fade out before disappearing.

**6. Scale over life — lines 254 and 458–465**

Line 254 samples `scale_curve` to calculate how the particle's size changes over its lifetime.

Lines 458–465 apply the calculated scale to the particle transform. In my brief, the moth starts smaller, reaches its normal size, and becomes smaller again toward the end.

**7. A setting from my brief — lines 47 and 131–135**

Line 47 declares `turbulence_noise_strength`. Lines 131–135 use it when calculating the noise direction.

My brief sets `turbulence_noise_strength` to **0.45**. I included turbulence because I wanted the moths to wander around the string lights rather than travel in straight lines.

The value comes from the particle material; it is not hard-coded into the generated shader.

### Which settings belong to the process shader, and which belong to drawing?

The process shader controls how the particles behave. It handles their starting positions, direction, speed, gravity, damping, turbulence, colour changes, and size changes. For example, `color_ramp` and `scale_curve` determine how a moth changes as it gets older.

Some settings, like `amount`, `lifetime`, `preprocess`, and `one_shot`, belong to the `GPUParticles3D` node instead.

The draw step decides what each particle actually looks like. My `QuadMesh` determines the shape and dimensions, while the moth texture provides the wings and body. The `StandardMaterial3D` controls transparency, blending, and billboard behavior.

So the process shader makes the moths move and change over time, while the draw material makes them look like moths instead of plain squares.

*Provenance (Claude):* the notes above are Shriram's, pasted on 2026-11-08 and placed unchanged. The shader is
`godot/shaders/particles_generated.gdshader` (473 lines, commit `9e7edec`). Shriram converted it in the editor from
MothsWest's `ParticleProcessMaterial` and saved it there. Claude checked only that each cited line (3, 47, 131–135,
232, 254, 255, 313, 355, 366, 399, 412, 458–465) holds the code it is cited for, using `sed -n` against that file.
All of them match. ChatGPT helped Shriram understand the generated shader (Shriram, 2026-11-08;
SOURCES.md, Assignment 6).

## A6.9 Final run (Claude, 2026-11-08 ~20:51, `logs/a6-final/SUMMARY.txt`)

Every suite run through `scripts/run-test.sh` in its stated mode. All exit 0, and no log contains SCRIPT ERROR or
SHADER ERROR.

| Test | Mode | Result |
|---|---|---|
| test_assets_present · test_audio_mix | 60 | 70/70 · 10/10 |
| test_sound_triggers · test_loop_logic · test_slice_smoke | realtime | 86/86 · 36/36 · 13/13 |
| check_a3_assets · check_a3_selftest | 60 | 31/31 · 17/17 |
| test_night_skip | 30 / 60 / 144 | 33/33 each |
| test_materials · normal_map_check | 60 | 156/156 · 11/11 |
| test_footstep_scuff_config | 60 | **128/128**: 126 at r1 (A6.2), plus the r2 texture checks |
| test_footstep_scuff_trigger | 60 | **19/19** |
| test_string_light_moths_config | 60 | **255/255** |
| test_string_light_moths_controller | 60 | **63/63** |

**Run by Shriram (2026-11-08, 21:14, Shriram's terminal, output pasted in the session):** the four A6 suites through
`scripts/run-test.sh` at fixed 60 fps. Results:

| Suite | Result |
|---|---|
| `test_footstep_scuff_config.gd` | 128/128 PASS |
| `test_footstep_scuff_trigger.gd` | 19/19 PASS: 3 scuffs for 3 contacts in 1.91 m, overlap, none while paused |
| `test_string_light_moths_config.gd` | 255/255 PASS |
| `test_string_light_moths_controller.gd` | 63/63 PASS |

The logs this run rewrote are byte-identical to the committed ones (`git status` clean). Each run ends with Godot's
exit-time notices: "ObjectDB instances were leaked", "resources still in use" and, for the moth suites, one leaked
`DummyShader` RID. These come from engine cleanup after the test has finished. They are not SCRIPT ERROR or SHADER
ERROR, and they do not change any result.

---

# Assignment 7: two animations

- **Source revision:** game source `b50089b` (r1 kept). Later commits change only docs, captures, logs and the film
  records (`git diff b50089b a7 -- godot scripts` is empty). Godot 4.7.2.stable.official.ed1daf0bf · Forward+ (Metal) ·
  macOS 26.6.2 · Apple M1 Pro. All tests run through `scripts/run-test.sh` (A7 version, which also fails on
  `Failed loading resource`) in the mode shown. **[AUTO]** = Claude ran it; **[HUMAN]** = Shriram, in their words.

## A7.1 Baseline (before any A7 code, `a82232b`, `logs/a7-baseline/SUMMARY.txt`) [AUTO]
All 16 earlier runs passed through the new wrapper with their A6 counts: 70, 10, 86 (realtime), 36 (realtime),
13 (realtime), 31, 17, 33 ×3 (30/60/144 fps), 156, 11, 128, 19, 255, 63. No log contains SCRIPT ERROR, SHADER ERROR or
Failed loading resource.

## A7.2 Pins (Step 2, `godot/tests/test_a7_pins.gd`, 60 fps) [AUTO]
| Run | Code | Result |
|---|---|---|
| Before | pre-A7 code (worktree at `daf0219`), `logs/a7-pins-before/` | 19/19 |
| After the clips, before wiring | `121cee1` (clips commit state) | 19/19 |
| After wiring (re-pin) | `a5a6d2a`, `logs/a7-wired/` | 19/19 |
| After r1 | `b50089b` | 19/19 (A7.9) |

Pinned: the shown states in order (`PHONE, IDLE, WALK, IDLE`, then `STARTLED, PHONE, IDLE` in loop 2), 60 frames of D
move Hari 1.949 m, `_travel` follows the distance, STARTLED's flash lasts 72 frames at 60 fps with movement locked and
E taps not changing the shown state, and P freezes the flash timer. **No pin changed**: the brief (Part H) said this
change is presentation-only. Two expected values in the first draft were Claude's estimates (1.93 m; the sequence
without the load-time PHONE). They were corrected to the observed pre-A7 values before the pins were committed.

## A7.3 Read-back (`godot/tests/test_a7_clips_readback.gd`, 60 fps) [AUTO]
135/135 at the clips commit, **147/147** after r1 (12 transition checks added). Assertions:
- **Tracks:** `track_problems` (the assignment's code, verbatim) finds no track pointing at a missing node or property.
  Every track is a value track.
- **Clips present:** every clip the adapter requests exists. `Animator` uses `callback_mode_process = PROCESS_IDLE`,
  its `autoplay` is empty, and the clips live in `godot/animations/`.
- **Walk** (`walk_right`, `walk_left`):
  - `loop_mode == LOOP_LINEAR`, `step == 1/5.2381`, length 4 periods;
  - the frame track is `UPDATE_DISCRETE` with 4 keys at k × 0.19091 s (within half a period), showing cells 0–3, each
    `< hframes * vframes` (4);
  - seam: no duplicate cell across the wrap, and last key to length = one interval;
  - `flip_h` keyed per facing;
  - the bob track is continuous, equal at 0 and at length, lowest mid-contact and highest mid-passing.
- **Sheet:** 4 × 1, 1144 × 692 px, maps to 1.75 m, fixed-Y billboard.
- **Startled:**
  - `loop_mode == LOOP_NONE`, `step == 1/30`, length 1.2 s;
  - Root position, Root scale and Waist rotation have keys on frames 0, 6, 18 and 36 (within 1/60 s) with the Part D
    values and transitions 0.4 / 1.0 / 0.5 / 1.0;
  - Legs and Torso are flat (billboard disabled), use the split art, and line up at rest.
- **Hidden:** both new presentations invisible.

## A7.4 State machine, authority and edges (`godot/tests/test_a7_state.gd`, 60 fps) [AUTO]
**102/102.** Drives the real slice with real keys (`Input.parse_input_event`); reads the clip with
`AnimationPlayer.current_animation` (and `assigned_animation` after a one-shot ends).
- **Structure:** every Story state maps to a clip that exists, and every Story state has a row in the table.
- **Walk:**
  - D gives `walk_right` and A gives `walk_left` with `flip_h`;
  - `speed_scale` stays within 0.16 of speed / 2.2 every frame;
  - the clip's phase stays within 0.055 m of `fmod(_travel, 1.68)`;
  - releasing the key gives `hidden` with the old Sprite back.
- **Startled:**
  - plays from frame 0, with the old Sprite and WalkSheet hidden;
  - `StartleRig.scale.x == -1` when facing left;
  - the recovered pose holds while STARTLED stays shown;
  - leaving STARTLED gives `hidden`.
- **Edges:** at each phase boundary (30-fps frames 6, 18 and 36 = 60-fps frames 12, 36 and 72), an input one frame
  before, on and after: **E** (the shown state stays STARTLED; the clip isn't restarted), **D** (Hari doesn't move; the
  clip isn't restarted), **P** (the clip and the flash timer hold while paused; unpause continues from the held frame).
  27 cases × 2–3 assertions.
- **One fix while writing:** the first draft read the flash timer before the P tap, which itself takes two frames, so
  6 P cases failed. Reading it after the tap, as the pins do, fixed them. The game code was unchanged.

## A7.5 Mutations (Step 6), each from its own git worktree (`logs/a7-mutations/SUMMARY.txt`) [AUTO]
| Mutation | Test | Result |
|---|---|---|
| `startled.tres`: `Waist:rotation` → `Waist:rotaton` (clip only) | read-back | **exit 1**; `track_problems`: "Waist has no property rotaton" |
| `walk_right.tres`: `loop_mode` LOOP_LINEAR → LOOP_NONE | read-back | **exit 1** |
| `walk_right.tres`: last frame key 3 → 4 (= hframes × vframes) | read-back | **exit 1** (cell 4 not in sheet) |
| `rm -rf godot/.godot`, `--import`, read-back | read-back | **passes 135/135**, as expected: the rig isn't imported; loop modes live in committed `.tres` |

The first empty-cache attempt's `--import` aborted (Abort trap 6), so the read-back failed on unrelated assets that
weren't imported. A manual re-run imported cleanly and passed. Both logs are kept.

## A7.6 Fresh cache
Every mutation worktree starts with no `godot/.godot` and imports from scratch; the read-back passed in each before its
mutation was applied (A7.5). The fresh-clone check of the tag is in A7.10.

## A7.7 Frame strips (FIXTURE captures, Shriram, Movie Maker 30 fps) and tuning
`captures/startled/r0/` and `r1/`, with logs `logs/startled_r0_frames.log` and `startled_r1_frames.log`. One
observation-driven revision, r1: the start key's transition 2.0 → 0.4 after Shriram's "felt like a pendulum".
Prediction, both strips, Claude's comparison and Shriram's verdict ("much more natural", kept) are in TUNING.md.

- **PNG numbering:** Movie Maker's file `frameN.png` shows log frame N + 1. Claude first labelled the kept startled
  files one frame early. Corrected in TUNING.md (A7 correction note) and in the strip images. The r0 files kept show
  clip frames 0, 1, 4, 7, 13, 19, 28 and 36, so not the exact boundaries 6 and 18; `captures/startled/r1b/` (the kept
  r1 clip) has the exact boundaries.
- **Walk cycle strip (FIXTURE, Shriram, `-- walk`, 70 frames):** `captures/walk/r0/cycle_strip_FIXTURE.png`
  (files 46/52/58/64/69 = log 47/53/59/65/70) and `logs/walk_r0_frames.log`.
  - At full speed the cells run 0→1→2→3 for 5–6 capture frames each (30 / 5.2381 = 5.73), and wrap 3→0 at log frame 70
    with no repeated cell.
  - Claude's reading (a claim): contact, passing, contact, passing, contact. The body holds the same offset from the
    centre line in every cell, within ~10 px of camera follow. The A6 dust lands on each contact.
  - **Capture artifact:** in this windowed run the shown state drops to IDLE for log frames 15–21 while Hari still
    moves. The same preview headless stays WALK on every frame, and the state test and play didn't show it. It's most
    likely the window's focus change releasing the action the preview injects with `Input.action_press`; not proven.
    Those frames aren't used.
  - **Registration (HUMAN CHECK, Shriram, 2026-11-22):** "i feel hari drifts at one point, this didn't occur while
    playing the game but in this clip it occurred when i tested out". Claude's reading: the only point in this
    capture where Hari's image and his movement disagree is the windowed IDLE blip (log frames 15–21). There the old
    standing image shows while he keeps moving about 0.1 m, which reads as a slide. In the cells of the full-speed
    cycle Claude sees no drift. Which point Shriram meant wasn't confirmed. Recorded as open: a drift seen in the
    fixture clip, not in play.

## A7.8 Human checks (Shriram, real game and preview, 2026-11-22) [HUMAN]
| Check | Shriram's words |
|---|---|
| The action in play (startup, active, recovery distinct; interrupts) | r0: "it works exactly as expected"; in play: "the startle worked as expected"; then "the flinch felt like a pendulum … a bit unnatural and robotic" → r1: "much more natural way of startling, when he's shocked" |
| Cycle seam (5+ wraps), facing, registration, dark and lit stretches | "i just watched everything and i can verify everything is perfect and exactly the way it should be, i tried both facing right and left" (after Claude's checklist: walk 5+ s under the lights and at the gate end, left and right, drift, stop/start) |
| Against the background | Same play session. The flinch always happens at x = 7.5, the lit stretch; the walk was checked lit and dark |

**Two clocks (measured):**
- Both clips and STARTLED's flash timer advance on the process tick.
- The test asserts that the clip's end and the flash's end fall within one frame of each other (60 fps).
- In the 30-fps capture, clip frame 0 shows on both capture frames 10 and 11: a one-process-frame lag between Story's
  signal and the Animator, i.e. 1/30 s at 30 fps and 1/60 s at 60 fps.
- Movement runs on the 60 Hz physics tick, and no gameplay fact is read from a clip.

**Claude against Shriram:**
- Claude's r0 reading flagged two things: the ~9 cm hop at frames 6–18, and the eased-in startup.
- Shriram kept the hop, overruling that part of Claude's reading.
- Shriram's own observation, the pendulum, drove r1, which changed the startup.
- Shriram's first two verdicts ("exactly as expected", "perfect") came before that observation.


## A7.9 Final run (Claude, 2026-11-22 ~22:08, `logs/a7-final/SUMMARY.txt`) [AUTO]
All 19 runs pass: the 16 earlier ones at their baseline counts (70, 10, 86, 36, 13, 31, 17, 33 ×3, 156, 11, 128, 19,
255, 63), plus pins 19/19, read-back 147/147 and state, authority and edges 102/102. No log contains SCRIPT ERROR,
SHADER ERROR or Failed loading resource. The film's own re-run of the three A7 tests (headless) gave the same counts
(`youtube/claude-liam-vidiyum-mun-a7-gamedev/evidence/rerun/`).

## A7.10 Fresh clone (Claude, 2026-11-22 ~22:12) [AUTO]
A fresh `git clone` of commit `9ffc53a` (game source `b50089b`, identical to the tag's: later commits change only docs)
into a new folder: `--import` exit 0 with no errors, then all 19 runs in their stated modes. The same counts as A7.9,
and 0 logs with SCRIPT ERROR, SHADER ERROR or Failed loading resource. After the push, the tag is cloned from GitHub
again and its game source is diffed against `b50089b` (the result is in the Canvas note).

---

# Assignment 9: GOAP for Advay

Godot 4.7.2.stable.official.ed1daf0bf · Forward+ (Metal) · macOS 26 (Darwin 25.6.0) · Apple M1 Pro · all runs through
the course `scripts/run-test.sh`. [AUTO] = headless run by Claude; [HUMAN] = Shriram, in play.

## A9.1 Baseline, before and after [AUTO]
- **Before** (`197963e`, `logs/a9-baseline/SUMMARY.txt`): 19/19 runs pass. The counts are 70, 10, 86 (realtime),
  36 (realtime), 13 (realtime), 31, 17, 33 at 30, 60 and 144 fps, 156, 11, 128, 19, 255, 63, 19, 147 and 102.
- **After** (`608a01b` code, `logs/a9-after/SUMMARY.txt`): the same 19 runs give identical counts, exit codes and
  rates. There are 0 `SCRIPT ERROR` / `SHADER ERROR` / `Failed loading resource` hits, and `project.godot` and
  `default_bus_layout.tres` are unchanged.

## A9.2 Pins written before the change [AUTO]
`test_a9_pins.gd` records Advay's signals in order through the real timeline:
- loop 1 at 1:40: `advay_arrived true`, `keys_exchanged car->advay`, `clue_saved KNOW_KEYS`, then a crash at dawn;
- loop 2 at 1:40: `advay_arrived false` only, keys staying with Manikandan, then a safe dawn;
- midnight emits nothing.

It passed 11/11 on the unchanged code (`ff3c0c6`, `logs/a9/pins_before_change_60fps.log`) and still passes 11/11 with
the planner deciding.

## A9.3 Technique behaviour, D.3 rules [AUTO, 60 fps]
`test_a9_goap.gd`: 20/20 pass. Each scenario uses `LoopState.test_setup` and `test_advance_to`, and no test calls the
planner directly.

| Rule | Assertion | Result |
|---|---|---|
| R1 plans at midnight | No plan at 11:59 PM; goal `drive_off` at 12:00 AM | PASS |
| R2 loop 1 | Plan WalkToCar > DemandKeysFromMani > Drive, cost 4. On the line after 1:40: keys with Advay, departure committed, plan done, no replan. Crash at dawn | PASS |
| R3 loop 2 | Midnight plan unchanged after Hari's ask (Advay can't see the promise). At 1:40: refused, replan to `save_face` [SulkOnDeck] cost 1, reason "Manikandan refused…", keys stay with Manikandan, sulk carried out in the same event. Safe dawn | PASS |
| R4 determinism | 5 fresh loop-2 runs give identical decision histories | PASS |
| R5 replan on a world change | A visible change that breaks the plan triggers a replan; the new plan uses the new fact | PASS |
| Midnight is silent | `test_sound_triggers.gd` 86/86 unchanged (A9.1) | PASS |

## A9.4 Debug view [AUTO] + [HUMAN]
- **[AUTO]** `test_a9_overlay.gd`: 9/9 pass in the real slice scene.
  - The view is hidden by default, and F9, sent through `Input`, shows it.
  - Its text gives the goal, all 3 steps, cost 4, the active step and the midnight reason.
  - After loop 2's refusal, it shows "Save face", SulkOnDeck and "Manikandan refused".
  - A second F9 hides it.
- **[HUMAN] Toggled in play** *(Shriram: does it show the decision the tests assert?)*:

## A9.5 Price [AUTO]
`cost_goap.gd`, 3 runs in fresh processes at 60 fps, logs in `logs/a9/cost_goap_run{1,2,3}.log`. Other headless runs
were going at the same time, so the figures are an upper bound.
- **Real game, worst decision step,** max: 0.217, 0.158 and 0.191 ms. This is loop 2's midnight plan plus the 1:40
  demand, refusal, replan and sulk in one clock step.
- **4 agents deciding in one frame,** total max: 0.512, 0.557 and 0.601 ms, about 0.15 ms per agent.
- **F9 text rebuild,** mean: 0.003 ms.
- **Against the budget** (D.4: 0.5 ms per agent, 2 ms for 4 agents, at 60 fps): within it. On frames without a
  decision, the AI does no work.

## A9.6 Exercise checks [AUTO, 60 fps]
Logs are in `teach/logs/`, and the main session re-ran all 8. The test files are identical in both projects.

| Check | Solution | Starter (first failing assertion) |
|---|---|---|
| E1 `check_e1_planner.gd` | 7/7 PASS | 2 failed: "E1.2 fewer steps is not cheaper … [WalkToCar, Hotwire] cost 6.0" |
| E2 `check_e2_action.gd` | 9/9 PASS | 4 failed: "E2.3 loop 1, the line after 1:40: Advay holds the keys   car" |
| E3 `check_e3_replan.gd` | 10/10 PASS | 5 failed: "E3.1 the hook updates Advay's belief (mani_loyal = true)" |
| E4 `check_e4_overlay.gd` | 10/10 PASS | 6 failed: "E4.2 F9 shows it   false" |

The starter shows 0 script errors in all four. E1–E3 print the brief's message (Part E) and one hint line after the
verdict. **E4 doesn't:** its `[FAIL]` lines and verdict print, but the message and hint don't (found on 2026-12-12 by
running the tutorial's commands; `teach/DEBUGGING.md` entry 10; cause not found).

## A9.7 In play [HUMAN]
*(Shriram: loop 1 and loop 2, several times. Does Advay walk to the car, demand, and get refused and retreat in
loop 2? Do the boundaries hold, i.e. Hari's movement, the animations and the sounds?)*

## A9.8 Fresh-clone walkthrough [HUMAN]
*(Shriram: follow TUTORIAL.md's first exercise from a fresh clone, exactly as written; where it broke and what you
changed.)*

## A9.9 Tryout [HUMAN]
*(Shriram's statement, placed verbatim on 2026-12-12:)* No learner tryout was observed or recorded before the
submission deadline. Therefore, all claims about the tutorial's effectiveness are predictions rather than findings
supported by actual learner feedback.

## A9.10 Inspect-and-revise cycle
*(Filled from an actual observation: a check message the learner misread, or a decision the debug view showed was
wrong.)*

---

# Assignment 10: final project (from brief to export)

**Revision:** game source `797cd84` (final; gate `logs/run9c-gate`, 40 runs PASS). The clean-clone rehearsal below ran at `4fb931d`, before runs 8–9c.
**Engine:** Godot 4.7.2.stable.official.ed1daf0bf. **Renderer:** Forward+ (Metal 4.0 on macOS; unchanged for the
export). **OS:** macOS (Darwin 25.6.0), Apple M1 Pro. **Date:** 2026-12-19 to 2026-12-20.
*Claude recorded the [AUTO] sections from the logs named. The [HUMAN] sections are Shriram's, in his words; where none
has been recorded, the section says so.*

## A10.1 Clean clone [AUTO]
- **Rehearsal** (main session, 2026-12-20 ~14:30): `git clone` of `main` at `4fb931d` into an empty folder
  `../a10-rehearsal`. Evidence is in `evidence/a10/clean-clone-rehearsal/`.
  - Version string: `4.7.2.stable.official.ed1daf0bf`.
  - `godot --headless --path godot --import`: exit 0 (`a10-rehearsal-import.log`).
  - `git status --short` after the import: **empty** (`a10-rehearsal-status.txt`). The 13 `.uid` files the first
    import generated on 2026-12-19 were committed in run 1, and each later run's new `.uid` file was committed at its
    gate.
  - `./scripts/run-all-tests.sh logs/clean-clone`: **37 runs, overall PASS** (`SUMMARY.txt`).
  - `timeout 120 godot --headless --path godot --quit-after 120`: exit 0, no script errors
    (`a10-rehearsal-mainscene.log`).
- **The final check of tag `a10` cloned from GitHub** is recorded in A10.10, after tagging.

## A10.2 Teaching package [AUTO]
In the clone, the four A9 checks pass on `teach/solution` (7, 9, 10 and 10 checks) and fail on assertions on
`teach/starter` (2, 4, 5 and 6 failed), with 0 script errors outside the starter's own expected failures. The E4
teaching message is still not printed (DEBUGGING entry 10).

## A10.3 Renderer [AUTO]
- **The renderer is unchanged:** Forward+ throughout, so no earlier suite or look check needed redoing for a switch.
- **The one project-setting change** is `textures/vram_compression/import_etc2_astc=true`, which the macOS universal
  export requires (run 4). All suites passed after it (`logs/run4-gate` onward). The marble deck in the exported app
  is a human check (A10.7).

## A10.4 The game-AI element in the finished game [AUTO]
- **The suites at the final revision** (`logs/run7b-gate/SUMMARY.txt`), frame-counted at 60:
  - `test_a9_pins` 11/11;
  - `test_a9_goap` 20/20;
  - `test_a9_overlay` 9/9;
  - `test_a10_goap_continue` 75/75.
- **Repetition:** the same suites passed in every gate from run 3 onward (7 gates) and in the clean clone.
- **The audit** (`godot/tests/audit_goap_continue.gd`): it compares continuing from a save with playing straight
  through, field by field at 8 PM, midnight, the line after 1:40, and dawn. It found **0 mismatches** across
  scenarios (b)–(e) and prints (c) and (d).
- **What the audit and the gates found that the tests didn't** (each fixed test-first, HANDOFF):
  - Esc on the title cleared the save;
  - Esc on the title paused the tree;
  - the save silently dropped the `KEYS_WITH_MANI` note (CHANGE-BRIEF Revision 2).

## A10.5 HUMAN CHECK: play against it [HUMAN]
Shriram, playing `797cd84` with F9, on loop 1 (keys taken) and loop 2 (ask before 1:40, then refused and sulking):
"everythign worked out as expected" (his words, 2026-12-20 ~19:50; full quote in A10.13). He didn't separately report
pausing or restarting at 1:40.

## A10.6 Persistence [AUTO] + [HUMAN]
- **[AUTO]** `test_a10_save` 132/132 covers the round trip, missing, 17 kinds of corrupt file, newer (saving locked
  for the session, the file's bytes unchanged), unwritable, no `.tmp` left behind, a failed write keeping the old
  file, the three-note round trip (Revision 2), and the empty default path writing nothing.
- **Isolation on this OS:**
  - `HOME` was confirmed on 2026-12-19 to move `user://` on macOS (CHANGE-BRIEF §0).
  - Every gate ran with `HOME=../scratch-home`.
  - The real `~/Library/Application Support/Godot/app_userdata/Vidiyum Mun/` still has no `progress.json`, and its
    `logs/` kept its 2026-12-19 14:58 modified time through every gate (HANDOFF gate notes).
  - **One exception, stated exactly:** the folder's *own* modified time changed on 2026-12-20 at 12:39, which is when
    the main session ran the export. The export must run with the real `HOME`, because that's where the templates
    are. Its contents didn't change: there is still no `progress.json`, and `logs/` is still at 14:58 on 2026-12-19
    (`youtube/claude-liam-vidiyum-mun-a10-walkthrough/evidence/real-userdata-final.txt`). No test ran with the real
    `HOME`.
- **[HUMAN] Quit, relaunch, confirm:**
  - Shriram quit and relaunched, and Continue worked: "everythign worked out as expected" (A10.13).
  - His real save, from his play session, is in the real folder: `progress.json` at 17:13 read loop 3.
  - It was rewritten at 19:51 with `completed: true` after his final full session (about 19:45–19:50, ending on the
    safe-dawn end card he sent). The walkthrough agent confirmed that all its captures used `scratch-home-film`.

## A10.7 The whole game [HUMAN]
Shriram played one full session from launch to the loop-2 end card on `797cd84`, following the route in A10.13:
"everythign worked out as expected". He didn't comment on each layer separately. His earlier observations, the
beach as a view and the scenes as only dialogue, are in A10.13. The A3 shrine and fence are not in the level (CHANGE-BRIEF Revision 3 amendment).

## A10.8 Menu [AUTO] + [HUMAN]
- **[AUTO]** `test_a10_menus` 56/56: focus on Continue or New night; Down and Enter; accessible names on every
  Button; pause and Resume; Restart night; Quit to title; Esc on the title doing nothing.
- **[AUTO]** `test_a10_layout` 43/43: the pause menu fills the viewport, with its box centred.
- **[HUMAN]** Keyboard play: Shriram used the menus by keyboard on the route in A10.13 ("everythign worked out as
  expected"). No screen reader was tried.

## A10.9 Export [AUTO] + [HUMAN]
Evidence is in `evidence/a10/export/`, made at `797cd84`.
- **The pack** (`pack-listing.txt`): 213 files. It contains `data/dialogue.json`, the SUV model and every script.
  `tests/`, `tools/`, `previews/`, `audit/` and `*.md`: 0 matches.
- **The release** (`export-release.log`): exported with no errors; `Vidiyum Mun.zip`, 77,894,920 bytes, SHA-256
  `2f6a603593a9ff18c6af6e16daddd3bc2c5fb871ab2508f4daca06f97ff4449b`.
- **Signature** (`codesign.txt`): adhoc, universal (x86_64 arm64). **Gatekeeper** (`gatekeeper.txt`): rejected.
- **Launch** (`launch-smoke.log`): "Metal 4.0 - Forward+ - Apple M1 Pro", run with `--quit-after 600`, exit 0, no
  script errors. This doesn't show that dialogue, audio or a whole night work in the export.
- **[HUMAN] Playing the exported build** (a local `.app`, opened with right-click → Open): Shriram opened it on his
  route (A10.13, "everythign worked out as expected"). - **Opened on someone else's Mac: done.** Sajeev Salem Sivarajan opened the exported app on his own Mac on 2026-12-20 at
  8:06 PM, got past the macOS permission prompt himself ("it asked me for eprmissions but i granted it and clicked
  allow"), and played to the end with one hint (A10.13). Pitch ledger: delivered.

## A10.10 Final clean clone of tag `a10` from GitHub [AUTO]
Run by the main session on 2026-12-20 at about 22:40. Evidence is in `evidence/a10/clean-clone-a10/`.
- **The clone:** `git clone --branch a10 https://github.com/ShriramAzhagarasan/walker-vidiyum-mun-shriram-a.git
  ../a10-check` checked out `34e99de`.
- **Engine:** `godot --version` gave `4.7.2.stable.official.ed1daf0bf`.
- **Import:** `godot --headless --path godot --import`, run with a scratch HOME, exited 0 (`a10-check-import.log`).
- **`git status --short` after the import:** empty (`a10-check-status.txt`). Every generated `.uid` and `.import` file
  is committed.
- **`./scripts/run-all-tests.sh logs/a10-clean-clone`:** **40 runs, overall PASS** (`SUMMARY.txt`). Every game suite
  passed; the A9 teaching checks pass on `teach/solution` and fail on assertions on `teach/starter`, as required; 0
  error-grep hits.
- **Main scene:** `timeout 120 godot --headless --path godot --quit-after 120` exited 0 with no script errors
  (`a10-check-mainscene.log`).
- **The final commit:** the tag was then moved to the commit that adds this record and its evidence. That commit
  changes only `TEST-REPORT.md` and `evidence/`; `git diff 34e99de a10 -- godot scripts teach` is empty.

## A10.11 Frame budget [AUTO]
PERFORMANCE.md §0, at `797cd84`:
- **The whole night:** p99 frame time 12.2 ms; single frames up to 75 ms; one +330 MB video-memory step at 12:40 AM, flat after; GPU time not captured.
- **A6 Effect A:** about 0.010 ms against 0.15 ms.
- **A9:** mean 0.12 ms; the worst step was under 0.5 ms in 3 of 3 runs at the final revision, and over it in 2 of 9
  across all runs on record.

## A10.12 Pitch ledger
README "Assignment 10": **4 delivered, 2 changed, 0 dropped** (the export opened by someone else became delivered
with Sajeev's session). Each "changed" item has a FRICTIONAL entry.

## A10.13 Human playtest [HUMAN]
*(Shriram's own full session, and any other player in their actual words.)*

- **Shriram, 2026-12-20 ~16:55, playing `797cd84` (his message, verbatim, with his screenshot at loop 2, 1:45 AM, on the
  railing):** "also this part of the game looks very bad, when i enter to the beach, it should feel i reach the beach and
  not something like where i just see a view of it". *Claude's note:* the beach is the painted `beach_backdrop.png`
  seen from the deck. A walkable beach is GDD §19 F87, proposed, and first in the post-A10 build order.
- **Shriram, 2026-12-20 ~16:30, after playing (verbatim):** "there is a lot of dialogues happening in the game but i
  don't see an animation at all, fisherman fighting with advay and also krish talking about the nets it's only
  dialogue, there needs to be a gameplay for all of that". This led to Revision 6, staging the scenes with the existing
  characters.
- **Shriram's full session on the final build `797cd84`, 2026-12-20 ~19:50 (verbatim, with his screenshot of the
  loop-2 safe-dawn end card):** "alright i did everything that you told me to , everythign worked out as expected, but
  now i'm getting this alert saying someone is missing, also the concept arts didn't really place, they should have
  come along witht he dialogies right? also hari shoudl have aconversation with people with the dialogies that also
  didn't happen".
  - *Claude's notes:*
    - **The route he played:** title, New night, loop 1 with the guests, the staged beats and the crash, then loop 2
      with the ask, the refusal and the safe dawn, then F9, quit and relaunch with Continue, and the exported app. He
      reports "everything worked out as expected".
    - **"…but someone is missing."** is the designed safe-dawn end card (`dialogue.json` `end_card` E1, since
      `6d1530a`, 2026-10-07): Krish is saved, but the bible's chain still costs a life (Muthu in the surf). It's the
      hook for another loop, not an error. He read it as an alert, which is a finding about clarity: the game doesn't
      yet tell the player who is missing.
    - **The concept art** was never meant to be in the game (`design/concept/README.md`). He expected it with the
      dialogue: roadmap row F93, cutscene panels.
    - **Hari doesn't reply to the guests** (Revision 7 gave them one-sided lines): roadmap row F94.
    - None of this was changed before the deadline. The films and the export are at `797cd84`.
- **Second player: Sajeev Salem Sivarajan, 2026-12-20, 8:06 PM** (consent: "yes you can use it"; full name as he gave
  it). He played the exported build of `797cd84`; Shriram typed up his account. **Machine: his own Mac** (confirmed by Shriram,
  2026-12-20). So the export was opened, played and finished by someone other than Shriram, on another Mac.
  - **His account of the session, verbatim:**
    1. "it asked me for eprmissions but i granted it and clicked allow"
    2. "the game loaded and i clicked on new story, the controls on the screen were pretty helpful"
    3. "i watched the story and things were pretty straightforward,"
    4. "i was interacting with the guests and yes i notced the beachand the drive, it alked to eveyone, firdt i talked
       to the mom on call, and then talked ith evetyone"
    5. "but then afternoticing going on, there wasn't a proper gameplay or what should i do so i was a little clueless
       and then bing bang tand the game restarted so i knew this was a timeloop game"
    6. "shriram told me tot alk tot he driver after the fight with the fishermen so i knew talking to the driver at that
       time and getting the driver to not give him the keys would help me beat the game"
  - **Help given:** Shriram told him to talk to the driver after the fight with the fishermen (his point 6). So the
    loop-2 solution was not found unaided.
  - **His answers afterwards, verbatim:**
    1. *What is the game about?* "yea so i get the game was a time loop game bout this guy who comes to a party and
       there is obviously a lot ofbackground lore which i think is interesting"
    2. *Why did Advay take the keys?* "i believe advay was just drunk and i guess he wanted to prove he was the man or
       like he's rich or something"
    3. *Did you want another loop?* "yes obviously because the firs tloop you couldn't do much as nothing was really
       understood"
    4. *What was confusing or broken?* "I couldn't have understod to get the keys from the guy between 1:20pm to 1:40pm
       i guess that could be a trial and eror but still that was confusing and i feel the game lacked a lot of
       animations, gameplay but there is definelty space to improve as it hasa good story lore on top of which the game
       could be improved"
  - *Claude's reading, not his words:*
    - **The motive landed:** he reads Advay as drunk and wanting "to prove he was the man", which is the ego the A9
      design and Revision 4 aimed at.
    - **The loop's purpose landed** only when the crash restarted the night.
    - **The 1:20–1:40 window to ask Manikandan isn't discoverable without a hint.** He needed Shriram's tip, and called
      it trial and error.
    - **He also found it lacking in animation and gameplay,** as Shriram did. These are the roadmap (GDD §19).
    - **A new next step from this:** a clue that points the player to Manikandan before 1:40 (proposed; not built).

## A10.14 Inspect-and-revise cycles (observation → revision)
1. **The A3 props were invisible.** Claude's look-check stills (`evidence/a10/look-run5/`) showed the shrine and fence
   hidden by the deck edge, though `test_a10_props` passed. Shriram decided "SUV only"; run 5b.
2. **Selvam's line was clipped.** Claude's still (`evidence/a10/look-run6/crash_card.png`) showed it cut at 860 px. A
   width test failed first (1101/860 px); the strip now wraps (run 6b).
3. **Six defects in the film footage** at `73ff5e7`, reported by the two film agents:
   - F9 over the dialogue box;
   - the title warning over the subtitle;
   - half a controls hint;
   - the pause menu at size 0;
   - captions outliving the night;
   - Advay popping in at the car.
   
   Each failed a new test first, and run 7b fixed them. The failing lines are in HANDOFF "Run 7b"; the after-stills are
   in `evidence/a10/look-run7b/`.
