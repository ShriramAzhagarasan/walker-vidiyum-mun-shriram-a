# Change brief: Assignment 10, final project — from brief to export

*Revision 1, 2026-12-19, committed before the first build run.*
*Authorship: Shriram made the four decisions in §1 on 2026-12-19 by choosing from options Claude laid out. Parts A, E
(predictions), F and G are Shriram's. Claude wrote §0 (project facts, each checked in the files or by running Godot),
the headings, the facts under each part, and drafted B, C, D and H for Shriram to approve. Later changes go in dated
revisions at the bottom; this text is not rewritten.*

The A9 brief is at tag `a9` and archived in `design/briefs/CHANGE-BRIEF-A9.md`; earlier briefs are in `design/briefs/`.

---

## 0. Project facts (Claude, checked 2026-12-19 at `b07faec`)

**Engine and machine.** Godot 4.7.2.stable.official.ed1daf0bf, Forward+ (`godot/project.godot:38`), on an Apple M1 Pro
running macOS. The main scene is `res://scenes/intro.tscn`. Autoloads: `LoopState`, `Story`, `SoundBank`, `Controls`.

**The flow today.**
- `intro.tscn` (`godot/scenes/intro.gd`): a title screen and a four-panel motion comic.
  - Enter, Space or E starts the comic or goes to the next panel. Esc skips to the game.
  - The title is drawn, not built from Controls, so it has no buttons, focus or accessible names.
- `slice.tscn`: the deck. `LoopState.begin_slice()` clears knowledge and starts loop 1.
- **Pause:** P or Esc (`input_setup.gd:13`) toggles `get_tree().paused` (`controls.gd:19-20`, `loop_state.gd:94-96`).
  The pause overlay is drawn with `draw_string` (`screen_cards.gd:102-105`), so it also has no buttons, focus or
  accessible names.
- **Ending:** a safe dawn leads to the end card. A crash resets to 8 PM of the next loop after 4 s.

**What already survives a loop (in memory only).**
- `LoopState.loop_index`, `knowledge` (`KNOW_SELVAM`, `KNOW_KEYS`) and `notes` (`loop_state.gd:34-36`) carry across
  loops in one session.
- `flags`, `keys_holder`, the clock and Advay's planner reset in `start_loop()` (`:79-90`).
- Nothing is written to disk. There is no `user://` save anywhere in the game (searched 2026-12-19). The A8 pitch put
  "no save system" under *Out* (`pitch/PROJECT-BRIEF.md:48`).

**The GOAP element (A9) already runs in the real game, not only in scenario scenes.**
- It lives in `godot/ai/`, is owned by `LoopState.advay_ai`, plans at the silent midnight event and acts at 1:40.
- `slice.gd` adds the F9 view and walks a sulking Advay away sooner.
- The tests that pin it are `test_a9_pins.gd`, `test_a9_goap.gd` and `test_a9_overlay.gd`.
- The teaching projects `teach/starter` and `teach/solution` are standalone copies.
- **The systems GOAP has never met:** a save that starts a night at loop N with knowledge already learned (no launch
  path does that today), a menu that restarts a night mid-way, and an exported build.

**Where `user://` is on this machine** (checked with a headless script on 2026-12-19):
- It is `~/Library/Application Support/Godot/app_userdata/Vidiyum Mun/`.
- With `HOME=<scratch>`, it moves to `<scratch>/Library/Application Support/Godot/app_userdata/Vidiyum Mun/`. So the
  HOME override works on this OS.
- The real folder already holds `logs/`, `shader_cache/`, `vulkan/` and `objectdb_snapshots/`. Godot's own file log
  writes `logs/` on *every* run, test or not, unless HOME is redirected. A "real save folder unchanged" check must
  therefore look at the save file itself, not the whole folder.

**Godot 4.7.2 API checked headless on 2026-12-19:**
- `Button` has `accessibility_name` and `accessibility_description`.
- `DirAccess.rename_absolute` exists.

**Export.**
- **Before today:** no `export_presets.cfg` existed. The pitch's risk section (`pitch/PROJECT-BRIEF.md:56-58`) names
  the missing templates and Gatekeeper blocking an unsigned app.
- **Templates (Shriram's decision, §1):** `Godot_v4.7.2-stable_export_templates.tpz` was downloaded on 2026-12-19
  (1,281,349,702 bytes, SHA-256 `f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011`). Only `macos.zip`
  and `version.txt` were installed, in `~/Library/Application Support/Godot/export_templates/4.7.2.stable/`.
- **Code that reads files directly**, which an export may not contain unless the preset includes them:
  - `story_data.gd:9` reads `res://data/dialogue.json` with `FileAccess`. A `.json` file isn't an imported resource,
    so the preset's include filter must list it.
  - `sound_bank.gd:104` and `screen_cards.gd:31` fall back to `FileAccess.file_exists` for raw files.

**Reproduction facts.**
- 13 tracked `.gd` files have no `.uid` beside them; the `teach/` projects are clean. Among them:
  - `godot/ai/advay_ai.gd`, `goap_action.gd` and `goap_planner.gd`;
  - `scenes/hari_anim_state.gd`;
  - the A7 and A9 tests.
- `.gitignore` ignores `*.wav` and `*token*`.
- There is no `a4` tag. The A4 GDD is `design/GAME-BIBLE.md`, approved by Shriram on 2026-10-19. `GDD.md`, `LICENSE`,
  `HANDOFF.md` and `PERFORMANCE.md` don't exist yet.

**Tests today** (all must keep passing unchanged):
- the 19 runs in `logs/a9-baseline/SUMMARY.txt`;
- the A9 pins (11), rules (20) and overlay (9);
- the 8 `teach/` check runs;
- the cost scripts `cost_effects.gd` (A6) and `cost_goap.gd` (A9).

**Brutalist.** The skills are installed at `../brutalist.art/skills/make/godot-waikthrough` (the folder's spelling;
it also answers to `godot-walkthrough`) and `godot-gdd`.

---

## 1. Shriram's decisions (2026-12-19, chosen from options Claude worded)

1. **Persisted data: loop progress.** Hari's memory survives a relaunch: the loop number, the clues learned and the
   phone notes. The title offers Continue. This changes the A8 pitch's "no save system" (a ledger entry).
2. **Export: macOS desktop, Forward+, with templates.** There is no renderer switch. Download the templates, export,
   play the exported build and record its SHA-256. Aim for *export-ready*.
3. **Front door: both.** A title menu (New night / Continue / Quit) and a pause menu (Resume / Restart night / Quit to
   title), both real Buttons with focus set on open and accessible names.
4. **The audit's predicted gap: continuing from a save.** When a night starts from saved loop progress instead of a
   fresh launch, are Advay's beliefs and plan reset, or does something carry over from the previous night?

## Part A — The element in the finished game
*(Shriram's text, placed 2026-12-19 unchanged; ChatGPT helped paraphrase it, SOURCES.md.)*

GOAP now works in Vidiyum Mun through Advay's decisions around the car keys. At the 1:40 AM event, he can plan to get
the keys and drive away, or replan and fall back to saving face when Manikandan refuses. For A10, I want that same
behavior to work inside a game someone else can open, play, save, and continue without needing to understand the
project. The menus, persistence, and export shouldn't change Advay's decisions, but they need to make the whole
experience reliable.

## Part B — Test contract
*(Drafted by Claude; approved by Shriram on 2026-12-19: "Tests may read project resources and isolated test fixtures, but
must not read or modify my real progress file or depend on my personal saved state.")*

- **GOAP tests read only:**
  - `LoopState.keys_holder`, `knowledge`, `loop_index`, `phase`, and the outcome signals;
  - Advay's `goal_id()`, `plan_names()`, `plan_cost()`, `step`, `last_replan_reason` and `departure_committed`;
  - the F9 label's `visible` and text.
- **They never read:** the planner's open list or visited set, or any private `_` member.
- **Time:** the clock is moved only by `test_advance_to()` with `test_hold_clock` set, and results are read on the line
  after the event. Frame-counted suites run at `--fixed-fps 60`; the three wall-clock A2 suites run `realtime`.
- **Save tests read only:**
  - the bytes of the save file at an injected path;
  - the public result of a load: `LoopState.loop_index`, `knowledge` and `notes`, plus the store's status (`ok`,
    `missing`, `corrupt`, `newer`, `unwritable`);
  - the real save file's existence, size and modified time before and after.
- **Menu tests:** they press keys through `harness.gd` (`Input.parse_input_event`) and read only which control has
  focus, buttons' `accessibility_name`, `get_tree().paused`, and the current scene's path.
- **The player** is moved only by scripted key input, printed in the log as a fixture.

## Part C — Save rules (written before any save code)
*(Drafted by Claude from §1 and the assignment's four rules; approved by Shriram on 2026-12-19.)*

- **What is saved:** loop progress only:

  | Field | Value |
  |---|---|
  | `loop` | int, 1–99 |
  | `knowledge` | object mapping each of `KNOW_SELVAM` and `KNOW_KEYS` to a bool |
  | `notes` | array of clue ids, each one of those two names, no repeats |
  | `completed` | bool, true once a safe dawn has been reached |

  Nothing about the current night is saved: not the clock, the keys or Advay's plan.
- **Path and format:**
  - The file is `user://progress.json`, UTF-8 JSON, one object.
  - Its first field is `"version": 1` (an int).
  - The game sets the real path at launch, from the title screen. The store's default path is empty, and an empty path
    saves nothing. That makes test sessions safe by construction: a test saves only if it sets a path.
- **When it saves:**
  - when a loop starts (after a crash);
  - when a clue is saved;
  - at the safe dawn (`completed: true`).
  
  Never every frame.
- **Loading order:**
  1. Parse. If the file isn't a JSON object, it's *corrupt*.
  2. Read `version` before any other field. If it's missing or not an int, it's *corrupt*. If it's greater than 1, it's
     *newer*.
  3. Only for version 1, validate every field above. If any field fails, the whole file is *corrupt*.
  4. Only after the whole file passes, copy it into `LoopState`. Live state is never changed by a partial file.
- **Each outcome:**

  | Outcome | What happens |
  |---|---|
  | Missing | No Continue button, no warning, a fresh night. |
  | Corrupt | A warning on the title ("Saved progress couldn't be read, starting fresh"). Continue is hidden. The file is renamed to `progress.corrupt.json` before the next save writes a new one. Play continues. |
  | Newer | A warning ("Progress was saved by a newer version"). Continue is hidden, and **saving is disabled for the whole session, so the newer file is never overwritten**, whatever else changes. Play continues. |
  | Unwritable | One warning toast. Progress stays in memory for the session, and play continues. |

- **Writing:**
  1. Write the whole object to `progress.json.tmp`.
  2. Close it.
  3. Rename it over `progress.json` with `DirAccess.rename_absolute`.
  4. If any step fails, the old file is left as it was and the result is *unwritable*.
- **New night vs Continue:**
  - **New night** clears progress and saves loop 1. If the file is *newer*, it saves nothing.
  - **Continue** starts at 8 PM of the saved loop, with the saved knowledge and notes.
  - **After `completed: true`,** the title shows Continue as "Replay from the last night".
- **Test isolation, on this OS:**
  - **Primary:** the empty default path above.
  - **Backstop:** every test run uses `HOME=<repo>/../scratch-home`, which §0 checked moves `user://` on macOS.
  - **Check:** a test records the real `progress.json` (existence, size, modified time) before and after the suite and
    asserts it is unchanged.

## Part D — Export target and renderer
*(Decision: Shriram, §1. Risk list: Claude.)*

- **Target and renderer:** macOS (Apple silicon), on Forward+ with Metal. Forward+ is what every earlier layer was
  built and checked on, so no renderer switch is needed and no earlier feature is put at risk by one.
- **Still at risk in an export (Claude's list, from §0):**
  - `dialogue.json` must be included by the preset;
  - raw-file fallbacks in `sound_bank.gd` and `screen_cards.gd`;
  - Gatekeeper on an unsigned or ad-hoc-signed app;
  - tests, previews and tools that shouldn't ship.
- **The preset:** named "macOS". It excludes `tests/*`, `previews/*` and `tools/*`, includes `data/*.json`, and is
  committed as `godot/export_presets.cfg`. `.godot/export_credentials.cfg` is never committed.
- **State expected** *(Shriram's text, placed 2026-12-19 unchanged; ChatGPT helped paraphrase it, SOURCES.md.)*

  My target is export-ready.

  I want to finish with a macOS build that launches properly, includes the dialogue, and allows the player to start or
  continue a game. However, I won't call it fully verified until the exported application has been tested, preferably
  on another Mac. If that doesn't happen, I'll report the actual result instead of claiming the export is complete.

## Part E — Pitch ledger
The "will exist" list, copied from `pitch/PROJECT-BRIEF.md:84-89`. Predictions and reasons *(Shriram's text, placed 2026-12-19 unchanged; ChatGPT helped paraphrase it, SOURCES.md.)*

| A8 "will exist" item | Prediction | Reason |
|---|---|---|
| A macOS desktop export, opened by someone other than me. | Changed | I expect to produce and test the export locally, but another person's verification isn't guaranteed. |
| On-screen controls in the first minute. | Delivered | This is achievable with a small controls screen or overlay, without changing gameplay. |
| A whole-level profile on the M1 Pro, with the machine and the numbers. | Delivered | I expect to capture a real performance measurement of the whole level, not just the A6 particle effects. |
| Polish that turns the slice into a finished level. | Changed | I can improve the presentation and fix obvious problems, but I don't want to claim the entire level is fully polished. |
| A test report a stranger can rerun against the build's commit. | Delivered | I'll document the commands, environment, results, and limitations so someone else can repeat the checks. |
| *(From "Out": "no save system", now replaced by loop progress, §1; Claude's row.)* | Changed | §1 decision 1. |

## Part F — Predictions
*(Shriram's text, placed 2026-12-19 unchanged; ChatGPT helped paraphrase it, SOURCES.md.)*

1. **Continuing a night from a save.** I predict the audit will find at least one place where the restored story state
   and GOAP state could disagree. My main concern is that loading during a night might replay an event or rebuild
   Advay's plan from the wrong information. I'll check that key ownership, loop progress, and the outcome at dawn
   remain consistent after loading.
2. **Existing tests and persistence.** I expect the existing tests to use Godot's normal user:// location unless the
   environment or save path is explicitly isolated. Since changing HOME redirects that location on this Mac, I want
   tests to run with a temporary home and an empty save path by default. They shouldn't create or overwrite my actual
   progress file. Godot logs are separate from the save-file check.
3. **Fresh-clone import.** I expect a fresh clone to generate .godot import data and the missing .uid files for the 13
   scripts identified in the audit. The UID files should be checked and committed where appropriate, while the
   generated cache remains excluded. I'll verify that the imported project still runs the same tests.
4. **Export commands.** I expect --export-release with the macOS preset to produce a runnable application, assuming the
   preset and templates are correct. --export-pack should produce a .pck containing the game data, not a standalone
   macOS application. I also predict that dialogue.json will be missing unless it is explicitly included in the export
   configuration.

*Claude's note on the code (fact, not a change):* under Part C, a save is only ever loaded at the start of a night
(Continue starts at 8 PM of the saved loop); nothing loads mid-night. The save written at 1:40 comes from the
`KNOW_KEYS` clue, so "save after 1:40, reload" in Part G means continuing the next launch from that file.

## Part G — Predicted failure cases (at least three, each with how it will be checked)
*(Shriram's text, placed 2026-12-19 unchanged; ChatGPT helped paraphrase it, SOURCES.md.)*

| Predicted failure | How I'll check it |
|---|---|
| Loading a save causes an event to repeat or Advay to use the wrong plan | Save before and after the 1:40 AM event, reload, and compare the resulting states and dawn outcome. |
| Tests accidentally modify my real save | Record the original progress.json hash and contents, run tests with isolated HOME, and confirm the original file is unchanged. |
| Export launches but dialogue is missing | Inspect the exported data and play through a dialogue interaction in the exported app. |
| Fresh clone creates missing UID files or fails resource references | Import from a clean clone and compare generated files and test results. |
| Menu buttons work visually but are not accessible or behave incorrectly | Check accessibility_name values and test keyboard and mouse navigation. |
| Whole-level performance is worse than the earlier effect-only measurements suggested | Profile the running level on the M1 Pro and record the measured results rather than estimating them. |

## Part H — Run plan (Tool Orchestration)
*(Drafted by Claude; approved by Shriram on 2026-12-19: "I want to verify that saving works before adding the menu
flow, and that the existing GOAP behavior remains correct before packaging the game.")*

Each run is a scoped `claude -p` session with the assignment's allowed-tools list. It starts by reading CLAUDE.md,
this brief and HANDOFF.md and rerunning every test HANDOFF.md lists. It ends by writing HANDOFF.md. Between runs, the
main session reads the final result event, the diff and HANDOFF.md, runs `godot --headless --path godot --import`,
reruns every test through `scripts/run-test.sh` (save-touching ones with `HOME=../scratch-home`), and commits.

1. **Persistence:** `godot/logic/progress_store.gd`, owned by `LoopState` like `advay_ai`, so no new autoload is
   needed. Tests cover the round trip, missing, corrupt, newer, unwritable, and the real file left unchanged.
2. **Menus:** the title's Button menu (New night / Continue / Quit) and the pause menu (Resume / Restart night / Quit
   to title). Focus is set on open, and every button has an accessible name. They replace the two drawn overlays.
3. **GOAP in the finished game:** the audit for §1 decision 4 (`godot/audit/`). Then fix only what it finds, without
   weakening any test.
4. **Export:** the preset, `--export-pack` inspected, then `--export-release`, with the `.app` launched and played.

This order puts persistence and the menu first because the audit's gap (continuing from a save) can't be probed
until Continue exists. No renderer run is needed (Part D).

---

## Revision 2 — 2026-12-19 (Claude; a correction of Claude's own Part C draft, found by the gate after run 3)

Part C said each `notes` entry is "one of those two names" (`KNOW_SELVAM`, `KNOW_KEYS`). That was a factual error in
Claude's draft. The game saves **three** phone-note ids: the two clues, plus `KEYS_WITH_MANI` when Hari asks about
Selvam (`loop_state.gd:203`, `dialogue.json:297`). Under the original rule, `progress_store.gd` silently dropped
`KEYS_WITH_MANI` on every save, so a player who continued after the ask lost that note. A file that contained it would
also have been rejected as corrupt.

**Corrected rule:**
- `notes` is an array of distinct ids, each one of the phone-note ids the game can save: `KNOW_SELVAM`, `KNOW_KEYS`,
  `KEYS_WITH_MANI`.
- `knowledge` is unchanged: exactly `KNOW_SELVAM` and `KNOW_KEYS`.
- Everything else in Part C stands, including the version, which stays 1. No file with this note can have been
  written before the fix, because the store dropped it; so no migration is needed.

Shriram is shown this revision before tag `a10`.

---

## Revision 3 — 2026-12-19 (Claude; found while writing GDD.md, before the films)

**Finding:** the three A3 Blender models (`godot/assets/models/suv.glb`, `rock_shrine.glb`, `fence_segment.glb`) appear
only in `scenes/a3_showcase.tscn`. The night slice still shows A2's flat SUV card (`slice.tscn` node `SUV`,
`art_path = suv.png`), and the shrine and fence exist only as paint in the beach backdrop (`art3d.gd:133-160`).

**Why that's a gap:** A10 requires the finished build to contain the A3 Blender assets "working together" with the
other layers. And the A3 brief, approved by Shriram (`design/briefs/CHANGE-BRIEF-A2-A3.md` A3-1 to A3-3), already
said where each goes:
- the SUV "replaces A2's flat SUV card … at the existing `SUV` node in `slice.tscn`";
- the shrine goes "on the beach past the railing, near the fence line";
- the fence goes "along the beach edge, repeated end to end".

**Change (build run 5, before export and films are redone):** place the three models in the slice exactly as the
A3 brief says.
- The SUV's collider, headlights and the phone-anchor position stay where they are.
- The models aren't edited, and the A3 checks stay unchanged.
- The run adds a test for the placement. What it looks like is a human check.
- The export, profile and cost runs are repeated on the new revision, because the scene changed.

Shriram is shown this revision before tag `a10`.

### Revision 3, amendment — 2026-12-20 (Shriram's decision, chosen from options Claude worded)

Run 5 placed all three models. Claude's look-check stills (`evidence/a10/look-run5/`) showed:
- the SUV reads well at the driveway;
- the shrine and fence can't be seen. On the sand 3 m below the deck camera, the deck edge hides them; at z = 12, only
  one fence post shows.

The beach the player sees is the painted `beach_backdrop.png`, which already shows both. A 3D copy placed where the
camera could see it would double them.

**Shriram's decision ("SUV only, explain"):**
- The SUV model stays in the game, replacing A2's flat card.
- The shrine and fence stay in `a3_showcase.tscn` only. The hidden placements are removed. The README and GDD say
  what was integrated, what wasn't, and why.

---

## Revision 4 — 2026-12-20: the story pass and Krish (Shriram's decision; lines drafted by Claude and approved)

**Why.** The A8 review said: "the game lives or dies on the story … Make the characters and what is at stake
compelling enough that the player wants to do another loop." The slice hides three links of the story bible's own
chain (STORY-BIBLE-v1 §7, "one chain, not three tragedies"):
1. why Advay takes the keys (the midnight humiliation is silent, GDD D5);
2. what the crash costs;
3. why Hari lives the night again.

Claude drafted three caption beats in English. Shriram approved them on 2026-12-20 ("approve"). Shriram asked Claude
to write rough Tamil, posh Chennai Tamil for Advay and the local dialect for the village, and to **rename Krishna to
Krish in the game**, as in STORY-BIBLE-v3. The Tamil below is Claude's rough translation (labelled in SOURCES.md and
LANGUAGE-NOTES.md). Shriram may correct it.

**Beat 1: midnight, the humiliation, shown (every loop).** A caption exchange at midnight, from the fence:

| id | speaker | text | gloss |
|---|---|---|---|
| M1 | advay | Oi! Idhu yaaroda beach-nu theriyuma, bro? Go home, da! | Oi! Do you know whose beach this is, bro? Go home! |
| M2 | selvam | Indha paara-la enga aaya-ngo kumbtaanga, un mama mannu vaangradhukku munnaadiye. London-ukke thirumbi po, thambi. | Our grandmothers prayed at that rock before your uncle bought the sand. Go back to London, thambi. |
| M3 | *(narration)* | *(Both sides of the fence laugh.)* | |
| M4 | advay | Yaarum ennai paathu sirikka koodadhu. Yaarum. | Nobody laughs at me. Nobody. |

**Beat 2: dawn, the stakes (every crash).** A card during the white-out, before the loop resets:
- **Title:** "5:50 AM. The casuarina bend on ECR."
- **Line:** "Advay was driving. Krish was in the passenger seat."
- **Tamil:** "Advay dhaan ottinaan. Pakkathu seat-la Krish."

**Beat 3: why replay (loop 2 onward, after Amma's call closes).** Hari's thought, with the speaker shown as "Hari
(thinking)":
- **If Hari knows Selvam (`KNOW_SELVAM`):** "Amma call… marupadiyum. Car. Keys. Manikandan anna phone-la yaaro kitta
  pesittu irundhaaru — Selvam." Gloss: "Amma's call. Again. … The car. The keys. Manikandan was on the phone with
  someone — Selvam."
- **Otherwise:** "Amma call… marupadiyum. Car. Keys. Advay." Gloss: "Amma's call. Again. … The car. The keys.
  Advay."

**Krish:** every on-screen "Krishna" becomes "Krish": the speaker name, the two Amma-call lines and their glosses, and
intro panel 3. Internal ids and node names (`krishna`, `$Krishna`) stay, so nothing else breaks.

**Boundaries:**
- Presentation only: captions and cards. No new `LoopState` signal, so `test_a9_pins` holds; midnight stays
  sound-free. No new art or sound, and the mechanics are unchanged.
- D4a–c and D7a–c are unchanged (A9 D.2). Every existing test and expected value is unchanged.
- A new test pins the three beats and the rename.
- The films are captured after this revision is gated.

*Correction to Revision 4 (Claude, 2026-12-20): `LANGUAGE-NOTES.md` is the A5 shader language notes, not a Tamil file. The rough Tamil is labelled in SOURCES.md only.*

---

## Revision 5 — 2026-12-20: complete the chain (Shriram's decision; lines drafted by Claude and approved as drafted)

**Why.** Revision 4 showed the midnight humiliation and the crash, but not the links between them. The player can't
tell why Krish is in the car. The story bible's chain (STORY-BIBLE-v1 §7: "the humiliation becomes the rockets → the
rockets become the fire → the fire becomes the drowning and the crash") is completed on the existing deck. Shriram
chose "Yes, as drafted" on 2026-12-20. As in Revision 4, the Tamil is Claude's rough translation at Shriram's request.
**This is the last build change before `a10`.**

**Beat A: 10:30 PM, the argument (every loop, once, when the clock passes 22:30).** Captions:

| id | speaker | text | gloss |
|---|---|---|---|
| A1 | vastav ("Vastav") | Advay, please da. Kaalaila ezhu manikku officials varaanga. Oru naal amaidhiya irukkattum. | Advay, please. Officials come at seven. One quiet night, da. |
| A2 | advay | Un appa indha full beach-ae vaangittaaru, nee meenavanga-kitta bayapadriya? | Your dad bought this whole beach and you're scared of fishermen? |

**Beat B: 4:45 AM, the rockets and the fire (every loop, once, on the existing `fire_glow` signal / fire glow).**
Captions:

| id | speaker | text | gloss |
|---|---|---|---|
| B1 | narration | (Rockets streak toward the village boats. The drying nets catch fire.) | |
| B2 | krishna | Dei — valai! Thanni, thanni! | Dei — the nets! Water, water! |
| B3 | narration | (Krish beats at the flames. His arm is burned.) | |

**Beat C: 5:30 AM, the drive (every loop, once, when the clock passes 29:30). The variant depends on who holds the
keys:**
- **`keys_holder == "advay"`** (the night ends in the crash):

  | id | speaker | text | gloss |
  |---|---|---|---|
  | C1 | advay | Ukkaaru, Krish. Naan unna hospital-ku kootittu poren. | Get in, Krish. I'm taking you to the hospital. |
  | C2 | narration | (Advay has been drinking since ten.) | |

- **Otherwise** (the keys are safe; the night ends in a safe dawn):

  | id | speaker | text | gloss |
  |---|---|---|---|
  | S1 | manikandan | Thambi, ukkaaru. Naan hospital-ku kootittu poren. | Sit, son. I'll take you to the hospital. |

**Boundaries:** the same as Revision 4.
- Presentation only. No new `LoopState` signal: the existing `fire_glow` and the clock are read, not added to.
- No new sound, art or mechanics. The outcome logic is unchanged: the crash still depends only on
  `departure_committed`.
- Every existing test and expected value is unchanged. A new test pins the beats; the caption width check covers the
  new lines.

### Revision 5, amendment — 2026-12-20 (Claude; from defects seen in the walkthrough film's footage at `73ff5e7`)

Presentation fixes only, made in build run 7b. The story lines and outcomes are unchanged.
- **Beat C moves from 5:30 to 5:25.** Caption lines last 3.2 real seconds each, which is about 10 game minutes at 1×,
  so C1 and C2 starting at 5:30 would run into the 5:50 crash and white-out. At 5:25 they finish before dawn.
- **Captions don't outlive their night:** the caption queue is cleared when a loop starts and when the night ends
  (crash or safe dawn). The footage showed "Advay: Anna, keys." still on screen at 5:55 AM after a safe dawn.
- **Advay is seen arriving:** at 1:40 he walks to the car instead of appearing beside it (A9 D.1: "the player sees
  Advay approach the car"). He doesn't leave the car until his 1:40 lines have finished.
- **The pause menu fills the screen,** with a dim behind a centred box. The footage showed it at size 0 in the
  top-left corner, over the clock.
- **Run 7b's earlier list stays:** the F9 panel never covers the dialogue box, the title warning never covers the
  subtitle, and the controls hint lists all four walk directions.

---

## Revision 6 — 2026-12-20, ~16:45: stage the chain with the existing characters (Shriram's decision)

**Why.** Shriram, after playing the captions: "there is a lot of dialogues happening in the game but I don't see an
animation at all … there needs to be a gameplay for all of that." Real interactive scenes (fighting the fire, the
beach fight) need new art and mechanics and are roadmap (GDD §19). Shriram asked whether an AI-generated video could
stand in for gameplay. Claude said no, because it would misrepresent the build. Shriram chose "Stage + concept art":
stage the scenes in the real game with the characters already there, and, only if time remains, add labelled AI
concept stills of the roadmap scenes to the GDD film.

**Staging (presentation only, `slice.gd`; existing characters, sprites and lights; no new art, sound, signal or
mechanic):**
1. **Midnight, with M1–M4:**
   - Advay walks to the railing on the beach side and faces the beach.
   - On M1 his sprite lurches forward in a throw.
   - He holds through M2 and M3.
   - On M4 he turns and storms back across the deck, then leaves view, so he is again absent until 1:40.
2. **4:45, with B1–B3:**
   - The existing fire light over the beach flares.
   - Krish runs to the railing.
   - On B3 he recoils and shakes, as if burned, then walks back slowly, still visibly shaken. He stays at his own spot
     after that.
3. **5:25, with Beat C:**
   - **If Advay holds the keys:** Advay walks to Krish, both walk to the SUV, and the SUV's headlights switch on.
   - **If the keys are safe:** Manikandan does the same instead.
   - Then the existing dawn: the crash card, or the safe dawn.

**Fallback.** If this isn't gated by 18:15, the submission stays at `647055e` with the current films.

**Boundaries:** as Revisions 4–5.
- No change to the outcome logic, Advay's planner, the 1:40 emission order or the A7 authority table (Hari isn't
  moved).
- Every existing test and expected value is unchanged, including `test_a10_layout`'s 1:40 walk-in and
  `test_a10_story`.

---

## Revision 7 — 2026-12-20, ~17:20: four party guests to talk to (Shriram's decision; lines drafted by Claude and approved)

**Why.** Shriram, after playing: the party feels "way too bland … keep at least 10–15 people in the party I can talk
to." The full guest list is roadmap (GDD §19, F88). Shriram chose "Yes, add 4 guests" from STORY-BIBLE-v3 §5. The art
is generated with A2's exact character recipe (FLUX.2 klein, the same style line, then the rembg cutout; logged in
`gen/log.jsonl` and `gen/edit_log.jsonl`). Shriram approved the lines below on 2026-12-20 ("approve the guest
lines"). Tamil is Claude's rough translation.

| Guest | id | Lines (text — gloss) |
|---|---|---|
| **Nila**, 24, photographer | nila | N1 "Smile for 'the last night on the beach.' … Kidding. I'm not here for the party." · N2 "That fence went up last year. Every post of it is in my camera roll now, with a timestamp." · N3 "Whatever happens on that sand tonight, I'll have it on camera." |
| **KK**, 27, startup founder | kk | K1 "Hari, right? Engineering? Bro, I'm hiring. Equity, not salary." · K2 "Advay owes me three lakhs. His dad cut him off. So I keep his glass full. He signs things when he's happy." |
| **Lakshmi aunty**, 70s | lakshmi ("Lakshmi aunty") | L1 "Vastav-oda paati indha paara-la village ponnungaloda sendhu kumbiduvaa. Appo fence-ae illa." — "Vastav's grandmother used to pray at that rock with the village women. There was no fence then." · L2 "Indha beach ellaarukkum dhaan, kanna." — "This beach belongs to everyone, dear." |
| **Disha**, 22, architecture student | disha | D1 "You keep looking at the sea like it owes you something." · D2 "Disha. Architecture. I came with Nila. I draw buildings that don't exist yet." |

**Scope.** Each guest is a billboard NPC on the deck, placed out of the existing walk paths, the 1:40 walk-in and the
Revision 6 staging routes. Hari talks to them with E/Space like Manikandan and Krish, using the same conversation
system. They're short conversations, not quests.
- **What may change:** `Story`'s interactable dispatch, to add the four ids. Hari's state machine, the flash timer
  and every existing conversation stay unchanged.
- **Unchanged:** no new sound or mechanic; every existing test and expected value.

**Fallback.** If not gated by 19:45, the submission uses the last gated revision.

**Shriram's approvals, 2026-12-20 ~17:30** (asked four yes/no questions; he answered "yes, yes, yes, yes"):
1. the GATE T overrides on both films;
2. the licence: MIT for code and CC BY 4.0 for writing;
3. Revisions 2–7;
4. tagging `a10` and pushing tonight, once everything is placed and checked.

### Revision 7, amendment — 2026-12-20 ~17:50 (Claude; from the main session's look check of run 8)

A windowed look check that played the night with T held (`evidence/a10/look-run8/`, script `look_stage2.gd`) showed
the story captions falling hours behind the clock under fast-forward. Each line lasts 3.2 real seconds, about 80 game
minutes at ×8.
- At 4:47 the screen still showed the 1:40 line "Anna, keys kudunga".
- At 5:38 it showed the 4:45 rockets line.
- Advay waited at the car until 5:29, because he waits for his 1:40 lines to finish (run 7b).

**Change (build run 9b):** a caption sequence remembers the game minute its beat started. A line that comes up more
than 15 game minutes after that is dropped, along with the rest of its sequence, instead of being shown late. Starting
a new beat drops any older leftover sequence.
- At 1×, every line still shows: four lines take about 40 game minutes, so the 15-minute window is measured per line
  from when the previous line ended.
- The clock itself isn't slowed, so `test_night_skip` stays unchanged.
