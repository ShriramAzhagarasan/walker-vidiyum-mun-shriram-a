# Vidiyum Mun (விடியும் முன், "Before Dawn"): Game Design Document

> **Written by Claude (AI) on 2026-12-19** from the approved Assignment 4 GDD (`design/GAME-BIBLE.md`, "Approved by
> Shriram, 2026-10-19") and the evidence in this repository, following the reusable prompt
> `prompts/walker/zelda-gdd.md` (MIT, nikbearbrown/walker).
> **Shriram's approval of this revision is pending (human decision pending).** Nothing in this file is approved by
> Shriram unless a dated record elsewhere in the repo says so; those records are cited where they exist.

---

## 1. Metadata and decision status

| Field | Value | Source |
|---|---|---|
| Title | Vidiyum Mun (விடியும் முன், "Before Dawn") | `design/GAME-BIBLE.md` title |
| Design owner | Shriram Alagarasan (story, setting, cast, decisions, approvals) | GAME-BIBLE header; `SOURCES.md` "Who did what" |
| Drafting | Claude (AI): this document, earlier drafts, the build runs | this header; `SOURCES.md` |
| Engine | Godot 4.7.2.stable.official.ed1daf0bf, GDScript | `godot/project.godot`; `CHANGE-BRIEF.md` §0 |
| Renderer | Forward+ (Metal 4.0 on the M1 Pro, as printed by the exported app) | `CHANGE-BRIEF.md` Part D; `evidence/a10/export/launch-smoke.log` |
| Target platform | macOS desktop export, preset "macOS", universal binary, ad-hoc signed | `godot/export_presets.cfg`; `HANDOFF.md` run 4 |
| Base design revision | GAME-BIBLE at commit `cda28cc` ("GAME-BIBLE: approved by Shriram") | `git log -- design/GAME-BIBLE.md` |
| Repo revision read | `974e2d5` (main, 2026-12-19), latest full test run `logs/run4-gate/SUMMARY.txt` | `git log` |
| This revision | GDD r1, 2026-12-19 | this file |
| Approval of this revision | **human decision pending** | — |

**Evidence vocabulary (zelda-gdd.md, "From rough idea to detailed GDD" step 4).** This document keeps five things
apart: *source observation* (what a file says), *proposed design* (in the bible or a brief, not built), *approved
design* (with a dated human record), *implemented behaviour* (in source and scenes), and *verified behaviour* (a named
check whose latest run passed, or a recorded measurement or human check).

**The four status labels** used on every feature row (§14), as Assignment 10 names them:

| Label | Meaning in this document |
|---|---|
| **proposed** | In the GAME-BIBLE or a brief, not built in this repo. |
| **implemented** | Present in source and scenes; no automated test or recorded check of that behaviour. |
| **tested** | Implemented and covered by a named test or check whose latest run passed (cited, usually `logs/run4-gate/SUMMARY.txt`, 34 runs, overall PASS, 2026-12-19), or a recorded measurement. |
| **human decision pending** | Needs Shriram's judgement or a human check that has not been recorded. |

Where a feature is tested but its player-experience hypothesis is not, the row carries the stricter proven fact as its
label and names the open hypothesis in the note (and in §18).

**Human approval records that exist in the repo** (the only ones this document relies on):
- GAME-BIBLE: "Approved by Shriram, 2026-10-19 ("approved"), including the five new details listed below."
- A9 brief (`design/briefs/CHANGE-BRIEF-A9.md`): Shriram's Parts A–H; D.2 and D.3 "approved by Shriram on 2026-12-12".
- A10 brief (`CHANGE-BRIEF.md`): §1 decisions by Shriram 2026-12-19; Parts B, C, H "approved by Shriram on 2026-12-19".
  Revision 2 says "Shriram is shown this revision before tag `a10`"; no record that he has been shown it yet.
- Human play records: `TEST-REPORT.md` §1, §5–8 (A2 playtests 1–5), A5.8, A6.7, A7.8, and `TUNING.md` (A6, A7 r1).

---

## 2. Vision

GAME-BIBLE §1, unchanged in intent: "You are **Hari**, a broke final-year engineering student at the last party on a
rich family's illegally fenced beach on East Coast Road, Chennai. Every dawn ends in tragedy and you wake at 8 PM
again, keeping only what you remember."

- **Genre (bible §1):** "a third-person, story-driven time-loop mystery: a Telltale-style plot in a small, dense open
  world you can walk and drive."
- **Theme (bible §1):** "*seen*. Being invisible isn't the same as being unimportant."
- **What exists (source observation):** one level, the pool deck, in 2.5D (painted characters in a 3D deck), playing
  two loops from title to end card, with save/continue, menus and a macOS export (`pitch/PROJECT-BRIEF.md` §5;
  `CHANGE-BRIEF.md` §1). The full game in the bible is proposed.

## 3. Pillars

Derived by Claude from the bible's own statements; the wording of these pillars is not approved (human decision
pending).

| ID | Pillar | Bible anchor |
|---|---|---|
| P1 | **Memory is the only progress.** Hari keeps what he learns; the world resets. | §6 "only Hari remembers. His phone notes carry over; nothing else does." |
| P2 | **Attention to the unseen changes the night.** The people the party ignores hold the answers. | §1 theme; §4 Manikandan: "Nobody at this party has ever asked about his life." |
| P3 | **One chain, not separate tragedies.** Every outcome traces to a cause the player can find. | §5 "One chain, two hands" |
| P4 | **Readable without sound.** | §12 "Every sound has a visual twin, so the game can be played muted." |
| P5 | **Characters act from motive, not script.** (Added by A9 for Advay.) | A9 brief Part A: "make his personality visible through his actions" |

## 4. Core loop

**Designed (bible §6–7):** night starts at 8 PM with Amma's call → walk, talk, overhear, note, connect, show, drive →
dawn: someone is lost → wake at 8 PM keeping only notes → use what you know earlier and better → until a dawn with no
one lost.

**Built (source observation, `godot/autoload/loop_state.gd`):**
1. 8:00 PM, loop N: `start_loop()` (`:138-150`) resets flags, keys (`"car"`), clock and Advay's planner; emits
   `loop_started` and `phone_buzz` (Amma's call); saves progress.
2. 1:20–1:40 AM: Hari can overhear Manikandan's call → clue `KNOW_SELVAM` (`:188-189`).
3. Midnight (silent): Advay plans; 1:40 AM: he acts (`:227-247`). Loop 1: takes the keys → clue `KNOW_KEYS`.
4. Loop ≥ 2 with both clues, before 1:40: "Ask about Selvam" keeps the keys with Manikandan (`:191-206`).
5. 5:50 AM `_dawn()` (`:262-271`): Advay committed to driving → crash → 4 s later loop N+1; otherwise safe dawn →
   end card.

The built loop is two nights long; the bible's loop is about eight (§6). See §15 for scope.

## 5. Player-experience goals

Each goal is a hypothesis about players. None has been checked with a player other than Shriram.

| ID | Goal | Linked mechanics | Status of the hypothesis |
|---|---|---|---|
| PX1 | The player understands that knowledge, not items, carries across loops. | M1, M2 | human decision pending (no stranger playtest; `pitch/PROJECT-BRIEF.md` §2 "Not yet measured") |
| PX2 | The player sees a change they caused in loop 2 change the dawn. | M2, M3 | human decision pending (same) |
| PX3 | Advay's choices read as ego, not a timer. | M4 | human decision pending (A9 D.3 "My eyes"; `TEST-REPORT.md` A9.7 is empty) |
| PX4 | The game can be played muted. | M7 | tested for outcome equivalence and confirmed by Shriram (`TEST-REPORT.md` §7, playtest 5: "yes it works, all's good now") |
| PX5 | Someone else can open, play, save and continue without understanding the project. | M5, M6, F72 | human decision pending (A10 Part A; no second-Mac run recorded) |
| PX6 | The player wants to do another loop. | all | human decision pending (A8 instructor review quoted in A9 brief §0) |

## 6. Mechanics

Built mechanics are written in full; proposed ones are listed with what is missing instead of being invented.

### M1 — Night clock and the loop
- **Purpose:** the pressure of a fixed night, and the reset that makes memory matter (P1).
- **Inputs:** time; hold T (`fast_forward`, `godot/logic/input_setup.gd:12`).
- **State:** `clock_minutes`, `phase` ∈ {NIGHT, CRASH, SAFE_DAWN, ENDED}, `loop_index`, per-loop `flags`, persistent
  `knowledge` and `notes` (`loop_state.gd:34-42`).
- **Rules:** 8:00 PM → 5:55 AM in `NIGHT_REAL_SECONDS = 180` s at 1×, ×8 while T is held (`:21-25`); the clock stops
  while a dialogue is open (`:64`); each timeline event is latched by a flag and fires once per loop (`:227-244`).
- **Outputs:** signals `loop_started`, `phone_buzz`, `fire_glow`, `dawn_crash`, `safe_dawn`, `slice_ended`.
- **Edge cases:** (1) T held through 1:40 must still run the event exactly once (latched flag; `test_night_skip.gd`
  "reached the dawn crash with T held (real clock, ×8)"); (2) a dialogue open at an event time freezes the clock, so
  events cannot fire mid-conversation; (3) R after the end card restarts loop 1 with knowledge cleared
  (`test_loop_logic.gd:44`); (4) pause freezes the tree (`set_paused`, `:152-154`).
- **Scope boundary:** no later start per loop, no night limit (bible §6; proposed).
- **Evidence:** `test_loop_logic.gd` 36/36, `test_night_skip.gd` 33/33 at 30, 60 and 144 fps (`logs/run4-gate/SUMMARY.txt`).

### M2 — Overhear and clues (phone notes)
- **Purpose:** earn knowledge by being in the right place at the right time (P2).
- **Inputs:** E/Space near Manikandan between 1:20 and 1:40 (`interact`).
- **State:** `knowledge.KNOW_SELVAM`, `KNOW_KEYS`; `notes` (also `KEYS_WITH_MANI`).
- **Rules:** a clue is saved once, only when new (`_learn`, `:273-278`); saving a note emits `clue_saved` and saves
  progress (`:280-285`).
- **Outputs:** the clue chime, the notes toast, the NOTES pose flash (`Story.FLASH_SECONDS`).
- **Edge cases:** (1) overhearing again teaches nothing (`test_loop_logic.gd:16`); (2) clue chime only for new
  knowledge (`test_sound_triggers.gd`, clue_saved 3 over two loops); (3) a clue saved at 1:40 writes a save that a later
  launch continues from (A10 Part F, Claude's note).
- **Scope boundary:** the bible's distance-based fragments, battery cost and "Connect" are proposed (§7 table).
- **Evidence:** `test_loop_logic.gd`, `test_sound_triggers.gd` 86/86.

### M3 — "Ask about Selvam": keeping the keys
- **Purpose:** the payoff of loop 1's knowledge (PX2).
- **Inputs:** the dialogue choice "Ask about Selvam" (W/S, E).
- **Rules:** available only in loop ≥ 2, with both clues, before 1:40, once (`ask_selvam_available`, `:191-193`); sets
  `KEYS_SAFE`, moves `keys_holder` to `"manikandan"`, saves note `KEYS_WITH_MANI`, and tells Advay's planner the world
  changed (`:196-206`).
- **Edge cases:** (1) one clue only: the choice is not shown (`test_loop_logic.gd:68`); (2) "Just getting some air"
  leaves `KEYS_SAFE` false (`:80`); (3) cannot ask twice (`:36`); (4) after 1:40 it is unavailable (gating table `:58`).
- **Scope boundary:** the bible's consequence of this fix (Advay walks to the kuppam; §6, §8.2) is not built (§16, D1).
- **Evidence:** `test_loop_logic.gd` 36/36.

### M4 — Advay decides with GOAP (A9)
- **Purpose:** Advay's ego as behaviour (P5, PX3). Source: Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R.",
  GDC 2006 (A9 brief §0).
- **State:** beliefs, goal, plan, `step`, `last_replan_reason`, `departure_committed` (`godot/ai/advay_ai.gd:26-34`).
- **Rules (A9 D.1, Shriram's):** actions WalkToCar (1), TakeKeysFromCar (1, exercise fixture only),
  DemandKeysFromMani (2, needs "Mani not loyal"), Drive (1), SulkOnDeck (1); goals drive_off, then save_face
  (`advay_ai.gd:13-23`). Plans at a silent midnight event; acts inside the 1:40 clock event; a refusal teaches him
  Manikandan is loyal, invalidates the plan, and he replans to SulkOnDeck in the same event. Uniform-cost forward
  search, ties to action order (`godot/ai/goap_planner.gd`).
- **Edge cases:** (1) the decision must complete within the 1:40 event, read on the next line (A9 §0;
  `test_a9_pins.gd`); (2) equal-cost plans resolve the same way every time (A9 D.3); (3) continuing from a save must
  give the same plan as a straight run (`test_a10_goap_continue.gd`); (4) no randomness anywhere (A9 D.2).
- **Scope boundary:** Advay only; Krishna and Manikandan stand in place.
- **Evidence:** `test_a9_pins.gd` 11/11, `test_a9_goap.gd` 20/20, `test_a9_overlay.gd` 9/9,
  `test_a10_goap_continue.gd` 75/75, `audit_goap_continue.gd` 0 mismatches (`logs/run4-gate/SUMMARY.txt`).

### M5 — Loop progress survives a relaunch (A10)
- **Purpose:** Hari's memory, made durable (A10 §1 decision 1).
- **Rules:** `CHANGE-BRIEF.md` Part C and Revision 2, implemented in `godot/logic/progress_store.gd`, owned by
  `LoopState.progress` (no new autoload). Saved fields: `version` 1, `loop` 1–99, `knowledge` (exactly `KNOW_SELVAM`,
  `KNOW_KEYS`), `notes` (distinct ids from `KNOW_SELVAM`, `KNOW_KEYS`, `KEYS_WITH_MANI`; Revision 2), `completed`.
  Nothing about the current night is saved. Saves when a loop starts, when a note is saved, and at the safe dawn; never
  every frame. Write to `.tmp`, close, `DirAccess.rename_absolute`.
- **Edge cases (Part C outcomes):** missing → no Continue; corrupt → warning, renamed to `progress.corrupt.json`;
  newer → warning, saving disabled for the session; unwritable → one warning, play continues.
- **Test isolation:** empty default path (the title sets `user://progress.json`, `godot/scenes/intro.gd:47-48`);
  `HOME=../scratch-home` in `scripts/run-all-tests.sh`; real file asserted unchanged.
- **Evidence:** `test_a10_save.gd` 132/132 (`logs/run4-gate/SUMMARY.txt`).

### M6 — Front door: title and pause menus (A10)
- **Rules (A10 §1 decision 3):** title Buttons New night / Continue / Quit (`intro.gd:93-95`); Continue reads
  "Continue — night N" or, after `completed`, "Replay from the last night" (`:163-172`); focus on Continue if present,
  else New night (`:186-188`). Pause menu Resume / Restart night / Quit to title (`godot/ui/pause_menu.gd:42-44`), focus
  on Resume. Every Button sets `accessibility_name`. Esc on the title does nothing (run 3/3b fixes).
- **Edge cases:** (1) Esc on the title must not clear the save or pause the tree; (2) loading the slice after Continue
  must keep the saved loop, not restart loop 1; (3) Restart night keeps `loop_index`.
- **Evidence:** `test_a10_menus.gd` 56/56.

### M7 — Sound as information
- **Rules:** five SFX on game events, each requested once per event; two music loops crossfading with Hari's position,
  party music thinning after 3 AM, muffled on pause, stopped at dawn (`godot/autoload/sound_bank.gd:63-68,154`).
- **Evidence:** `test_sound_triggers.gd` 86/86 (also with both buses muted), `test_audio_mix.gd` 10/10.

### Proposed mechanics (bible §7), not specified enough to build
Stay unnoticed; battery-costed notes and torch; Connect two notes; Show a note as evidence; Drive the SUV; trust that
resets nightly; fixes that collide. Each needs inputs, numbers and edge cases that the bible does not give; they are
listed as open questions (§18) rather than filled in here.

## 7. Systems and the Godot implementation contract

| System | Owner (script / node) | Signals / API | Reset and save ownership |
|---|---|---|---|
| Night, loop, keys, knowledge | `LoopState` autoload (`godot/autoload/loop_state.gd`) | `loop_started`, `phone_buzz`, `clue_saved`, `keys_exchanged`, `advay_arrived`, `fire_glow`, `dawn_crash`, `safe_dawn`, `slice_ended`, `pause_changed` | `start_loop()` resets flags, keys, clock, planner; knowledge/notes persist; `_save_progress()` |
| Hari's shown state, dialogue | `Story` autoload (`godot/autoload/story.gd`); data `godot/data/dialogue.json` via `godot/logic/story_data.gd` | `hari_state_changed(state)`; 10 `STATES` (`story.gd:16`) | Story is sole writer of `hari_state` (CLAUDE.md authority table) |
| Input | `godot/logic/input_setup.gd` (actions); `Controls` autoload | actions in §10 | — |
| Audio | `SoundBank` autoload | listens to LoopState | — |
| Advay's planner | `LoopState.advay_ai` (`godot/ai/`) | `goal_id()`, `plan_names()`, `plan_cost()`, `step`, `last_replan_reason`, `departure_committed` | `advay_ai.reset()` in `start_loop()` |
| Save store | `LoopState.progress` (`godot/logic/progress_store.gd`) | `load_progress()`, `save()`, `last_status` | Part C, Revision 2 |
| Presentation | `res://scenes/slice.tscn` + `slice.gd`; HUD under `$HUD` | reads LoopState/Story | never writes game state |
| Hari | `CharacterBody3D` `Hari` (`godot/scenes/hari.gd`), 0.28 × 1.70 m capsule; animation via `Hari/Animator` (`AnimationPlayer`) and `Hari/AnimState` | — | movement on the 60 Hz physics tick |
| Effects | `godot/effects/` scenes (footstep scuff, string-light moths) | — | particle settings in scenes, not code |
| Debug | F9 `godot/ui/goap_debug_overlay.gd` (registers `debug_ai`); F10/F11 `godot/effects/effects_debug_keys.gd` | — | off by default |

**Collision categories** were not audited for this document (open question Q9).

## 8. Progression

- **Built:** loop 1 → loop 2. Progress is knowledge (`KNOW_SELVAM`, `KNOW_KEYS`) and phone notes, saved to disk since
  A10. Loop 2 opens with Hari's shock lines and people repeating themselves (`test_loop_logic.gd:109-110`).
- **Proposed (bible §6, §8):** about eight loops in an intended order (loop 3 the beach, 4 the rockets, 5 the sea,
  6 the chappal, 7 the root, final loop); each night starts later (8:00, 8:10, 8:25, 8:45, 9:10, 9:40…); Hari's
  physical cost; *The Drowned* when nights run out.

## 9. World

- **Bible §2 (proposed as a whole):** about 2 km of ECR: the villa (gate, driveway, pool deck, kitchen, guest rooms,
  terrace, study), the fenced private beach with the Manimekala rock, the wired fence, the kuppam, and the ECR drive
  (tea stall, petrol bunk, checkpoint, casuarina bend, hospital turn).
- **Built:** the pool deck only (`slice.tscn`), with code-built geometry, A5 marble floors, string lights, and painted
  backdrops of the beach, rock, fence and boats. The A3 Blender SUV replaces A2's flat SUV card in the night slice since
  build run 5 (`godot/scenes/a3_props.gd`, `test_a10_props.gd`). The rock shrine and fence segment stay in
  `godot/scenes/a3_showcase.tscn` only: placed on the sand they were hidden by the deck edge, and the painted backdrop
  already shows both (CHANGE-BRIEF Revision 3 and its 2026-12-20 amendment, Shriram's decision; stills in
  `evidence/a10/look-run5/`).

## 10. Narrative

**Lore and premise (bible §2–3), carried unchanged:** Vastav's father fenced the public beach to own the goddess at the
Manimekala rock; officials come at 7 AM to unseal it. Hari already drowned once saving Muthu; "She can't undo his
drowning, so she gives him the night back, until it ends with no one lost."

**The night (bible §5), with build status:**

| Time | Bible event | In the build |
|---|---|---|
| 8:00 PM | Amma's call | built (phone buzz, call dialogue) |
| 8:30–11:00 | Disha, toast, biryani, Vastav–Advay argument, cable carried | the 10:30 argument is shown as captions (A1–A2, CHANGE-BRIEF Revision 5); the rest isn't built |
| 12:00 AM | Advay's bottles; Selvam humiliates him | shown as captions at the fence (M1–M4, Revision 4), while Advay plans (F9 shows "midnight: Selvam made him look small") |
| 1:20 | Manikandan on the phone to Selvam | built (overhear) |
| 1:40 | Advay takes the keys from Manikandan | built (GOAP; keys start "car", read as "with Mani", A9 D.1 decision 1) |
| 2:00–4:00 | Nila, Perumal dozes, Raghavan, boats | not built (music thins from 3:00 is built) |
| 4:45 | Rockets; Saravanan aims one at the nets; fire | fire glow on the backdrop, plus captions: the rockets, the nets catch, Krish burns his arm (B1–B3, Revision 5); in the build Advay's rockets aren't attributed to Saravanan |
| 5:15–5:30 | Muthu in the surf; fence shock; the drive and crash | the 5:30 drive as captions: Advay takes burned Krish (C1–C2) or, with the keys safe, Manikandan does (S1), Revision 5; the crash card at 5:50 names Advay and Krish (Revision 4); Muthu and the fence shock aren't built |
| ~5:55 | Dawn, white-out, reset | built |

**Endings (bible §9):** Before Dawn, The Hollow Dawn, The Witness, The Drowned: all proposed. The build has one safe
dawn and an end card in English and Tamil (`test_loop_logic.gd:104`).

**Cutscenes (bible §11):** of ten, the build has the intro (a four-panel motion comic, `intro.gd`), Amma's call, the
1:40 keys caption and the crash heard at dawn. The rest are proposed.

## 11. Characters

| Character | Bible | In the build |
|---|---|---|
| Hari | §4 | 10 states (IDLE, WALK, TALK, PHONE, NOTES, OVERHEAR, STARTLED, KEYS, WHITEOUT, RELIEF), A7 walk cycle and startle rig |
| Manikandan | §4 | 2 states, dialogue, the keys choice |
| Advay | §4 | GOAP decisions, walks car ↔ deck |
| Krish | §4 ("Krish") | appears as **Krishna** (`dialogue.json:9`, `slice.gd:41`); STORY-BIBLE-v3:214 planned the rename for A4; not done |
| Amma | §4 | voice on the phone call |
| Vastav, Raghavan, Saravanan, Perumal, Disha, Nila, Revathi, DJ Ro, KK, Lakshmi aunty, the ordinary guests, Selvam, Muthu, Jothi, Kannan, Ponnamma paati, Murugan, Ilango, SI Kalaiselvi | §4 | not built (Selvam is heard about, not seen) |

## 12. Art direction

- **Direction (bible §12, Shriram's):** "a 3D, Telltale / *Life is Strange*-style narrative game. Today's slice is
  2.5D (painted characters in a 3D deck); the full game moves to 3D characters." Warm villa light against indigo night,
  sodium ECR, cyan pool, pink washed-out dawn. "Not: glossy luxury ads, anime idols, a cartoon village, brand logos,
  or real people's likenesses."
- **Real art in this repo (labelled):**
  - `evidence/comparisons/character-sheet-vs-engine.jpg`: spec drawing (code-drawn reference) | generated image |
    **in-engine scripted capture** at `13f772c` (A2).
  - `evidence/comparisons/storyboard-vs-slice.jpg`: storyboard thumbnails (**mock-up**, code-drawn by Claude) beside
    **in-engine scripted captures** at `13f772c`.
  - `evidence/shots/p02_amma_call.jpg`, `p05_keys_taken.jpg`, `p09_end_card.jpg`: **in-engine scripted captures**
    (A2, before the A5 marble, A6 particles and A7 animation).
  - `captures/walk/r0/cycle_strip_FIXTURE.png`, `captures/startled/r1b/`: **in-engine** Movie Maker fixture captures (A7).
- **Generated assets:** every character, environment and intro still was **generated** with FLUX.2 [klein] 4B
  (Apache 2.0); backgrounds removed with rembg. Marble textures: Poly Haven Marble 01, CC0
  (`godot/assets/textures/marble_01/ATTRIBUTION.md`). Blender props built through the Blender MCP (A3). Full log:
  `SOURCES.md`, `ASSET-LOG.md`.
- **Shaders:** `godot/shaders/` are Shriram's (hand-written, or written with ChatGPT's help, disclosed in `SOURCES.md`).

## 13. Sound and music

- **Direction (bible §12):** two musics across one fence (party dance loop, village gaana) crossfading as you walk;
  party music thins after 3 AM; both stop at dawn; the crash heard, never seen; the true dawn is waves and crows.
- **Built:** five **generated** SFX (Stable Audio Open 1.0, Stability AI Community License): phone buzz, clue chime,
  keys, dawn horn and screech, waves and crows. Two **generated** music loops (MusicGen stereo-medium,
  **CC-BY-NC 4.0, non-commercial**: a commercial release would need replacement music; `SOURCES.md`).
- **Not built:** road sounds (SUV engine, tea-stall radio, lorries).

## 14. Features (per-feature status table)

Scope column: **CORE** = needed for the A8 pitch's one finished level ("one level (the deck), two loops, title screen
to end card, desktop build, test report", `pitch/PROJECT-BRIEF.md` §5) plus the three A10 §1 decisions (save, menus,
export). **FULL** = the whole game in the bible. Gate log = `logs/run4-gate/SUMMARY.txt` (2026-12-19, 34 runs, overall
PASS, Godot 4.7.2.stable.official.ed1daf0bf).

### 14.1 Loop and time

| ID | Feature | Scope | Status | Evidence | Note |
|---|---|---|---|---|---|
| F01 | Night clock 8:00 PM–5:55 AM, 180 s at 1× | CORE | tested | `loop_state.gd:21-23`; `test_loop_logic.gd` 36/36, gate log | |
| F02 | Hold T: fast-forward ×8 | CORE | tested | `test_night_skip.gd` 33/33 at 30/60/144 fps, gate log | |
| F03 | Clock stops while a dialogue is open | CORE | implemented | `loop_state.gd:64` | no assertion found for this rule |
| F04 | Crash → reset to 8 PM of the next loop after 4 s | CORE | tested | `test_loop_logic.gd:28`, gate log | |
| F05 | Knowledge and notes carry across loops; per-loop flags reset | CORE | tested | `test_loop_logic.gd:29-30`, gate log | |
| F06 | Amma's call opens every loop | CORE | tested | `test_sound_triggers.gd` (phone_buzz 2), `test_loop_logic.gd:109`, gate log | |
| F07 | Loop 2 is not a replay: Hari's shock lines | CORE | tested | `test_loop_logic.gd:109-110`, gate log | |
| F08 | Each loop starts later (8:00, 8:10, 8:25…) | FULL | proposed | bible §6 (new detail 3) | `start_loop()` always uses `NIGHT_START` |
| F09 | About eight nights; *The Drowned* when they run out | FULL | proposed | bible §6, §9 | save allows loop 1–99 |
| F10 | Hari's physical cost (colder, coughing seawater) | FULL | proposed | bible §6 | |
| F11 | R after the end card restarts loop 1 | CORE | tested | `test_loop_logic.gd:44`, gate log | |

### 14.2 Story events and outcomes

| ID | Feature | Scope | Status | Evidence | Note |
|---|---|---|---|---|---|
| F12 | Overhear the 1:20 call → `KNOW_SELVAM` | CORE | tested | `test_loop_logic.gd:15-16`, gate log | |
| F13 | 1:40: Advay takes the keys in loop 1 → `KNOW_KEYS` | CORE | tested | `test_loop_logic.gd:19`, `test_a9_pins.gd` 11/11, gate log | |
| F14 | "Ask about Selvam" (loop ≥ 2, both clues, before 1:40) | CORE | tested | `test_loop_logic.gd:34-36,58,68-80`, gate log | |
| F15 | Dawn: crash if Advay committed, else safe dawn → end card | CORE | tested | `test_loop_logic.gd:26,40,42`; `test_sound_triggers.gd`, gate log | |
| F16 | End card in English and Tamil | CORE | tested | `test_loop_logic.gd:104`, gate log | |
| F17 | Crash heard, never shown (horn, screech, headlights, shake, white-out) | CORE | tested | `test_sound_triggers.gd` (dawn_crash 1), gate log; `ui/whiteout.gd` | visuals not asserted; seen in scripted capture `p06_whiteout.jpg` |
| F18 | 4:45 fire glow on the backdrop, with the rockets and fire captions | CORE | tested | `loop_state.gd:30,236-238`; `slice.gd`; `test_a10_story.gd` (Beat B), run 7 gate log | the glow's look is a human check |
| F19 | Loop 2 "trap": keys kept → Advay to the kuppam, Selvam arrested, Muthu lost | FULL | proposed | bible §6, §8.2 | build ends loop 2 at a safe dawn (D1) |
| F20 | The night's chain shown as captions: the 10:30 argument, the midnight humiliation, the 4:45 rockets and fire, the 5:30 drive | CORE | tested | Revisions 4–5; `slice.gd`; `test_a10_story.gd`, run 7 gate log | whether the captions make the chain compelling is H10 |
| F20b | The rest of the night's timeline: the cable, Muthu in the surf, Disha, the toast, the fence shock | FULL | proposed | bible §5 | |
| F21 | Loops 3–8 and the second mystery (Raghavan, Saravanan, the cable) | FULL | proposed | bible §8 | |
| F22 | Four endings with Disha's epilogues | FULL | proposed | bible §9 | |
| F23 | Cutscenes 3–10 as staged scenes | FULL | proposed | bible §11 | |

### 14.3 Verbs and controls

| ID | Feature | Scope | Status | Evidence | Note |
|---|---|---|---|---|---|
| F24 | Walk (WASD/arrows, camera-relative), movement locked during the call | CORE | tested | `test_slice_smoke.gd` 13/13, gate log | 2.5D deck, not the 3D world of bible §7 |
| F25 | Run (hold Shift) | FULL | proposed | bible §10 | no action in `input_setup.gd` |
| F26 | Mouse look | FULL | proposed | bible §10 | follow camera only (`scenes/camera_rig.gd`) |
| F27 | Talk with choices (E/Space, W/S); knowledge-gated choices | CORE | tested | `test_loop_logic.gd:68-89`, gate log | |
| F28 | Overhear by distance (fragments farther away, music masking) | FULL | proposed | bible §7 | built overhear is a conversation in range |
| F29 | Stay unnoticed (Advay moves if caught twice) | FULL | proposed | bible §7 | |
| F30 | Phone notes: saved-note toast and notes card | CORE | tested | `test_sound_triggers.gd` (clue_saved 3), `test_loop_logic.gd:29`, gate log | |
| F31 | Battery: 23 %, drained by notes and torch | FULL | proposed | bible §7 | a static battery is drawn (`ui/status_bar.gd:36`) |
| F32 | Connect two notes into conclusions | FULL | proposed | bible §7 | |
| F33 | Show a note as evidence | FULL | proposed | bible §7 | the both-clues gate on F14 is the nearest built analogue |
| F34 | Drive the SUV (`VehicleBody3D`) along ECR | FULL | proposed | bible §7, §13 phase 2 | |
| F35 | Trust that resets every night | FULL | proposed | bible §6 | |
| F36 | Fixes collide | FULL | proposed | bible §6 | |
| F37 | Soft failures (walked out by Perumal, held at the checkpoint) | FULL | proposed | bible §7 | |
| F38 | Mute music (M) / effects (N) | CORE | tested | `test_audio_mix.gd` 10/10, gate log | |

### 14.4 World and characters

| ID | Feature | Scope | Status | Evidence | Note |
|---|---|---|---|---|---|
| F39 | The pool deck level (`slice.tscn`) builds with all nodes | CORE | tested | `test_slice_smoke.gd` 13/13, gate log | |
| F40 | Villa interiors, beach, kuppam, ECR | FULL | proposed | bible §2 | |
| F41 | A3 Blender props (SUV, rock shrine, fence) | FULL | tested | `check_a3_assets.gd` 31/31, `check_a3_selftest.gd` 17/17, `test_a10_props.gd` (run 5b gate) | SUV in the slice since run 5; shrine and fence in `a3_showcase.tscn` only (Revision 3 amendment) |
| F42 | Hari: 10 generated states, facing flip, capsule | CORE | tested | `test_assets_present.gd` 70/70, `test_sound_triggers.gd`, gate log | |
| F43 | NPCs in the slice: Manikandan, Advay, Krish | CORE | tested | `test_assets_present.gd` 70/70; `test_a10_story.gd` checks no on-screen "Krishna" | renamed on screen in Revision 4; the internal id `krishna` stays |
| F44 | The rest of the cast (§4) | FULL | proposed | bible §4 | |
| F45 | Ordinary guests repeating lines; Hari finishes them from loop 3 | FULL | proposed | bible §4 | |
| F46 | Disha's track | FULL | proposed | bible §9 | |

### 14.5 Advay's AI (A9)

| ID | Feature | Scope | Status | Evidence | Note |
|---|---|---|---|---|---|
| F47 | GOAP plan at midnight; act at 1:40; refuse → replan → sulk, inside one event | CORE | tested | `test_a9_pins.gd` 11/11, `test_a9_goap.gd` 20/20, gate log | open hypothesis PX3: does it read as ego? |
| F48 | F9 debug overlay: goal, plan, cost, step, last replan; off by default | CORE | tested | `test_a9_overlay.gd` 9/9, gate log | 4K readability and in-play toggle not recorded (H6) |
| F49 | Advay walks car ↔ deck; retreats sooner when refused | CORE | implemented | `slice.gd:17-20` | A9.7 in-play check empty |
| F50 | GOAP cost within 0.5 ms per agent | CORE | tested | `PERFORMANCE.md` §3, `evidence/a10/performance/cost_goap_run1-6.log` | measured: mean 0.12 ms; max over 0.5 ms in 2 of 6 runs (H13) |
| F51 | Teaching projects: 4 checks pass on solution, fail on starter | FULL | tested | gate log (8 teach runs) | learner tryout not observed (`TEST-REPORT.md` A9.9) |

### 14.6 Animation, materials, effects (A5–A7)

| ID | Feature | Scope | Status | Evidence | Note |
|---|---|---|---|---|---|
| F52 | Speed-matched 4-frame walk cycle (`WalkSheet`) | CORE | tested | `test_a7_pins.gd` 19/19, `test_a7_clips_readback.gd` 147/147, `test_a7_state.gd` 102/102, gate log | human check recorded, `TEST-REPORT.md` A7.8 |
| F53 | STARTLED cutout-rig flinch | CORE | tested | same tests; `TUNING.md` r1 | Shriram: "much more natural" (A7.8) |
| F54 | Night-skip glow on the phone status bar while T is held | CORE | tested | `test_night_skip.gd` ×3, gate log | human check A5.8 |
| F55 | Marble deck, dry and wet materials | CORE | tested | `test_materials.gd` 156/156, `normal_map_check.gd` 11/11, gate log | look in the export not checked (H3) |
| F56 | Footstep scuff particles | CORE | tested | `test_footstep_scuff_config.gd` 128/128, `_trigger.gd` 19/19, gate log | human check A6.7 |
| F57 | String-light moths | CORE | tested | `test_string_light_moths_config.gd` 255/255, `_controller.gd` 63/63, gate log | |

### 14.7 Sound and music

| ID | Feature | Scope | Status | Evidence | Note |
|---|---|---|---|---|---|
| F58 | Five SFX, one request per event, also when muted | CORE | tested | `test_sound_triggers.gd` 86/86, gate log | |
| F59 | Music headroom, ducking under SFX, stop at dawn, restart at 8 PM | CORE | tested | `test_audio_mix.gd` 10/10, `test_sound_triggers.gd`, gate log | |
| F60 | Party ↔ gaana crossfade by position; thinning after 3 AM; low-pass on pause | CORE | implemented | `sound_bank.gd:63-68,154` | no assertion on the crossfade curve found |
| F61 | The gaana sounds like Chennai | CORE | human decision pending | `TEST-REPORT.md` §9 item 5 | "pending Shriram's ears" |
| F62 | Readable when muted (visual twin for every sound) | CORE | tested | `test_sound_triggers.gd` muted run; `TEST-REPORT.md` §7 playtest 5 | |
| F63 | Road sounds (SUV engine, tea-stall radio, lorries) | FULL | proposed | bible §12 | |

### 14.8 Front door, persistence, export (A10)

| ID | Feature | Scope | Status | Evidence | Note |
|---|---|---|---|---|---|
| F64 | Title + four-panel intro motion comic | CORE | implemented | `scenes/intro.gd`, `intro.tscn` | A2 human playtest ran title → intro → slice (`TEST-REPORT.md` §1); comic not re-checked since the A10 menu |
| F65 | Save loop progress to `user://progress.json` (Part C, Revision 2) | CORE | tested | `test_a10_save.gd` 132/132, gate log | |
| F66 | Missing / corrupt / newer / unwritable outcomes; atomic write | CORE | tested | `test_a10_save.gd` (`_corrupt_variants`, `_newer_locks_saves`, `_unwritable_bad_parent`, `_failed_write_leaves_old_intact`), gate log | |
| F67 | Warning label on the title for corrupt / newer / unwritable | CORE | implemented | `intro.gd:100-108,175-185` | the store's status is tested; the label's text is not |
| F68 | Tests never touch the real save | CORE | tested | `test_a10_save.gd:290-308`, `test_a10_goap_continue.gd:52`, `scripts/run-all-tests.sh` (HOME), gate log; `HANDOFF.md` gate after run 3b | |
| F69 | Continue: GOAP state equals a straight run | CORE | tested | `test_a10_goap_continue.gd` 75/75, `audit_goap_continue.gd` 0 mismatches, gate log | |
| F70 | Title menu: Buttons, focus on open, accessible names, "Replay from the last night" | CORE | tested | `test_a10_menus.gd` 56/56, gate log | |
| F71 | Pause menu: Resume / Restart night / Quit to title | CORE | tested | `test_a10_menus.gd` (`_pause_*`), gate log | |
| F72 | Esc on the title neither clears the save nor pauses | CORE | tested | `test_a10_menus.gd` (`_title_esc_does_not_clear_save`), gate log | |
| F73 | On-screen controls on the title | CORE | implemented | `intro.gd:111` (`ControlsLabel`) | not asserted; whether a stranger is walking within 60 s is H9 |
| F74 | Menus announced by a screen reader | CORE | human decision pending | tests read `accessibility_name` only | |
| F75 | Menus by mouse | CORE | implemented | Buttons in `intro.gd`, `pause_menu.gd` | tests press keys only; A10 Part G row 5 asks for mouse too |
| F76 | macOS preset: ships `dialogue.json`, excludes tests/previews/tools/audit/md | CORE | tested | `evidence/a10/export/pack-listing.txt` (211 files; 0 must-not hits); `HANDOFF.md` run 4 | recorded check |
| F77 | Exported app launches (Metal, Forward+) | CORE | tested | `evidence/a10/export/launch-smoke.log`; SHA-256 in `SHA256.txt` | shows the title starts only |
| F78 | A whole night, dialogue, audio and save/continue in the exported app | CORE | human decision pending | `HANDOFF.md` run 4 "What the main session (or Shriram) must verify" | |
| F79 | Someone else opens the export on their Mac and reaches the end card | CORE | tested | Human check recorded: Sajeev Salem Sivarajan, his own Mac, 2026-12-20 8:06 PM (TEST-REPORT A10.9, A10.13) | he needed one hint to find the 1:20–1:40 window |
| F80 | README open-anyway steps for Gatekeeper | CORE | implemented | `README.md` "Run it" (added in the A10 README rewrite) | not yet followed by a stranger (F79) |
| F81 | Whole-level profile on the M1 Pro | CORE | tested | `PERFORMANCE.md` §1, `evidence/a10/performance/profile_level.{log,csv}` | p99 12.1 ms; GPU time not captured |
| F82 | Fresh clone imports and passes the same tests (A10) | CORE | implemented | 13 `.uid` files committed (`FRICTIONAL.md`, run 1 gate) | no A10 fresh-clone run recorded; last one A7.10 |

**Roadmap rows (Shriram's direction, 2026-12-20; all proposed, none built for A10):**

| ID | Feature | Scope | Status | Evidence | Note |
|---|---|---|---|---|---|
| F84 | A bigger villa: the party in the main hall, the pool at the back, the house explorable | FULL | proposed | §19 roadmap (Shriram, 2026-12-20) | the build is the pool deck only |
| F85 | A front driveway, walkable from the house to the entrance gate | FULL | proposed | §19 | the SUV moves to the driveway |
| F86 | A first floor with locked rooms | FULL | proposed | §19 | which rooms unlock, and with what, is human decision pending |
| F87 | A path from the pool down to a walkable beach, where the fishermen fight with Advay happens | FULL | proposed | §19; bible §7 midnight | the beach is a painted backdrop today |
| F88 | 10–15 party guests Hari can talk to | FULL | proposed | §19; bible §5 cast (Nila, KK, Lakshmi aunty, Disha and others) | each needs art and dialogue written by Shriram |
| F88a | Four party guests Hari can talk to: Nila, KK, Lakshmi aunty, Disha (bible §5), placed on the deck | CORE | tested | Revision 7; `slice.gd`, `story.gd`; `test_a10_guests` 100/100 (run 9 gate); `evidence/a10/look-run9/` | one-sided lines (F94); 6–11 more guests are still F88 |
| F89 | An open bar: pick a drink and drink it | FULL | proposed | §19 | |
| F90 | Drinking blurs Hari's vision and makes him buzzed, more with each drink | FULL | proposed | §19 | needs a screen shader, which only Shriram writes (CLAUDE.md ownership) |
| F91 | A DJ who plays music; the player picks from 5 songs | FULL | proposed | §19 | 5 tracks with licences; the A2 mix and ducking rules apply |
| F92 | Fishermen Hari can talk to before and after the fight | FULL | proposed | §19; bible §6 (Selvam and the village boys) | state-dependent dialogue across the loop |
| F93 | The story beats as cutscene panels: illustrated stills shown in game with the midnight, 4:45 and 5:25 captions, like the intro motion comic | FULL | proposed | Shriram's final playtest, 2026-12-20 (TEST-REPORT A10.13) | the concept stills in `design/concept/` are references, not in game |
| F94 | Hari replies to the party guests: two-sided conversations | FULL | proposed | Shriram's final playtest (A10.13) | Revision 7's guest lines are one-sided |
| F95 | The safe-dawn end card ("…but someone is missing") tells the player who is missing (Muthu) and points to the next loop | FULL | proposed | Shriram's final playtest (A10.13): he read the card as an alert | the card has existed since `6d1530a` |

**Label counts (96 features, recounted from the rows on 2026-12-20):** proposed 36 · implemented 9 · tested 48 · human decision pending 3. Human checks that
sit inside tested rows (H3, H6, H9, H13 and PX3) are listed in §18.

## 15. Scope and out of scope

**CORE ratio (zelda-gdd.md "Design and approval boundaries").** CORE rows / all rows = **58 / 96 = 60 %** (it was 57 / 83 = 69 % before the roadmap rows F84–F92 were added on 2026-12-20; they record Shriram's direction, not extra features to dilute the ratio, which zelda-gdd.md forbids — the CORE scope was 57 then; F88a, the four built guests, made it 58), above the
40 % warning line. This is a visible warning, not proof of bad design:
- The denominator counts only features the bible or a brief names; no optional feature was added to dilute it.
- 55 of the 58 CORE rows are implemented or tested (46 tested). The other 3 are human checks (F61, F74, F78). Among the implemented ones, F82 (an A10 fresh-clone run) is the
  cheapest to turn into a test.
- **Effort uncertainty:** the FULL rows (35 of 92, including the roadmap rows F84–F92) are the bible's whole game; bible §13 calls "rigged, animated 3D
  characters" the biggest single job. None of the four bible phases (§13) has started.
- **For Shriram to decide (not chosen here):** keep the shipped scope as "one finished level" and move the FULL rows
  to a post-course roadmap; or name one FULL slice (for example F19, the loop-2 trap) as the next build.

**Out of scope for this build** (source: pitch §5, A10 brief): a second location, 3D characters, driving, the second
mystery, the endings, web export (the pitch's renderer risk: Forward+ only), signing and notarisation, upload to any
store (zelda-gdd.md: uploading needs separate authorisation).

## 16. Technical constraints

- Godot 4.7.2 names only: `AnimationPlayer.speed_scale`, `Animation.loop_mode`, `Sprite3D`, `Button.accessibility_name`,
  `DirAccess.rename_absolute`, `VehicleBody3D` (proposed use).
- Forward+ only; the export needs `textures/vram_compression/import_etc2_astc=true` (`project.godot`, run 4).
- The template archive is universal-only; the preset is `universal`, not arm64 (`HANDOFF.md` run 4).
- `dialogue.json` is read with `FileAccess` (`story_data.gd:9`), so the preset must include `data/*.json`.
- Clocks: game clock and Animator on the process tick; movement on the 60 Hz physics tick (CLAUDE.md).
- Ownership rules: agents never edit `godot/shaders/`; one writer per animated property (CLAUDE.md authority table).
- Tests run through `scripts/run-test.sh` / `scripts/run-all-tests.sh` with `HOME=../scratch-home`; the three A2
  wall-clock suites run `realtime`.
- Headless draws nothing: no look, readability or feel claim can come from a headless run (CLAUDE.md "Headless facts").

## 17. Risks

| ID | Risk | Evidence | Mitigation (status) |
|---|---|---|---|
| R1 | A stranger's Mac blocks the ad-hoc app | `evidence/a10/export/gatekeeper.txt`: rejected | README open-anyway steps (F80, implemented) |
| R2 | Dialogue, audio or a night fail only in the export | `HANDOFF.md` run 4 unverified list | human play of the exported app (F78) |
| R3 | ASTC marble copy looks different in the export | `HANDOFF.md` gate after run 4 | look check beside the editor (H3) |
| R4 | GOAP worst-case step exceeds 0.5 ms | `PERFORMANCE.md` §3: 2.21 ms and 0.612 ms in 2 of 6 runs | decides twice per night; accept or revise the budget (H13) |
| R5 | `test_sound_triggers.gd` wall-clock jitter | `FRICTIONAL.md` run 1 (failed once, passed on rerun) | rerun; known A2 limitation |
| R6 | Advay's motive never reaches the player (midnight is silent) | A9 brief §0 "Advay's motive never reaches the player" | the midnight scene is now shown (Revision 4); whether it reads as ego is still H5 |
| R7 | Music licence is non-commercial | `SOURCES.md` (MusicGen CC-BY-NC 4.0) | replace for any commercial release |
| R8 | The bible and the build tell different loop-2 stories | §10, D1 | Shriram decides which is authoritative (Q1) |

## 18. Open questions and human decisions pending

**Discrepancies between the approved bible and the build** (zelda-gdd.md step 8: reported, not silently resolved):
- **D1** Loop 2: bible §8.2 "The 'win' was a trap" (Muthu drowns); the build ends loop 2 at a safe dawn and the end card
  (`loop_state.gd:262-271`; A9 D.1 "Loop 2 (KEYS_SAFE) … Safe dawn").
- **D2** "Krish" (bible §4; STORY-BIBLE-v3:73): **resolved 2026-12-20.** Shriram chose Krish; it's renamed on screen (Revision 4). Internal ids stay `krishna`.
- **D3** 2.5D on one deck vs a 3D third-person world (bible §12 itself flags this as today's slice).
- **D4** Controls (bible §10, new detail 5): Shift run, mouse look, Tab phone, F car, Space handbrake are not built;
  Space is bound to *interact*; P, R, F9, F10, F11 exist but are not in the bible.
- **D5** The midnight humiliation: **resolved 2026-12-20.** It's shown as captions at the fence (Revision 4). Visually it is still a caption strip, not a staged scene with Selvam present.
- **D6** The 1:40 keys start in the car (`keys_holder = "car"`) and are read as "with Mani" (A9 D.1 decision 1, Shriram's).
- **D7** Progress now persists to disk (A10 §1 decision 1), replacing the pitch's "no save system".
- **D8** None of bible §13's phases 1–4 was built; A4–A10 went to materials, particles, animation, AI and export.
- **D9** README: **resolved 2026-12-20.** It names A10 as the current submission and gives the Gatekeeper open-anyway steps.

**Human decisions pending (Shriram):**
- **H1** Approve or revise this GDD revision.
- **H2** Play the exported app: dialogue, audio, a whole night, save, Quit to title, Continue (F78).
- **H3** Look at the marble deck in the export beside the editor run.
- **H4** Have someone else open the export on their Mac and reach the end card (F79; pitch §5; A10 Part D).
- **H5** In play, loops 1 and 2: does Advay approach, demand and retreat, and read as ego-driven? (PX3; A9.7 empty.)
- **H6** F9 overlay toggled in play and readable at 4K (A9.4 human row empty).
- **H7** Screen reader announces the menu Buttons (F74).
- **H8** Mouse navigation of both menus (F75; A10 Part G row 5).
- **H9** First sixty seconds: can a stranger be walking Hari with the controls on screen without reading anything? (pitch §3).
- **H10** Is it fun; does the player want another loop? (PX6.)
- **H11** Tutorial effectiveness: no learner tryout was observed (`TEST-REPORT.md` A9.9, Shriram's statement).
- **H12** Gaana authenticity (F61).
- **H13** Accept the GOAP tail over budget, or revise D.4 (F50).
- **H14** Resolve D1 and D2: change the bible or the build.
- **H15** Show Shriram CHANGE-BRIEF Revision 2 before tag `a10`, as it says.
- **H16** The pillar wording in §3 and the CORE/FULL split in §14.
- **H17** A9.8 fresh-clone tutorial walkthrough (empty in `TEST-REPORT.md`).

**Open design questions:** Q1 which loop-2 story is canon; Q2 numbers for battery, trust and "noticed" meters;
Q3 how Connect and Show are presented; Q4 night count and start-time table; Q5 the driving model and the checkpoint
rule; Q6 whether Advay's GOAP extends to other NPCs (A9 D.4 allows 4 agents); Q7 Krishna's role beyond ambient lines;
Q8 the in-fiction meaning of "Replay from the last night"; Q9 collision layers.

---

## 19. Roadmap: the full house and party (Shriram's direction, 2026-12-20)

*Shriram's words, from a message on 2026-12-20, summarised by Claude. Shriram decided to record this as the roadmap
instead of building it before the A10 deadline: "Roadmap it". None of it is built; rows F84–F92 are proposed.*

> "currently the rest of the house cannot be explored, and we want more characters in this game who we can just
> interact with … we want the house to be much bigger, the party happening in the hall and the pool's gotta be in the
> backside, and there gotta be a driveway which is in front of the house and we can explore until the entrance, and
> from the pool we should be allowed to walk off to the beach and that is where the fisherman fight will happen with
> Advay and rest of the story, and keep at least 10–15 people in the party I can talk to … we should be allowed to go
> to the first floor and there will be locked rooms, there will be an open bar where you could go and select a drink
> and have it but having more alcohol keeps your vision and things buzzed … you could go to the DJ … select which
> music you want from the 5 selected songs, also interact with the fishermen people before and after the incident"

**Level plan (proposed; a diagram of the intended relations, not a map of the build):**

```mermaid
flowchart LR
    Gate[Entrance gate] --- Drive[Front driveway: SUV, Manikandan, Perumal]
    Drive --- Hall[Main hall: the party, DJ, open bar, 10–15 guests]
    Hall --- Stairs[Stairs] --- First[First floor: locked rooms]
    Hall --- Pool[Back: pool deck]
    Pool --- Path[Path down] --- Beach[Beach: the rock, the fence, the boats]
    Beach --- Village[Village side: Selvam, the fishermen, Muthu]
```

**What each piece depends on:**
- **The level:** new geometry, collisions and camera zones; every A5, A6 and A7 placement rechecked.
- **Guests and fishermen:** generated art for each, plus dialogue that Shriram writes (the story is his).
- **The drink effect:** a screen shader, which Shriram writes himself.
- **The DJ:** five licensed tracks.
- **The fight:** staged as a scene, not as captions.

**Suggested order, after A10** (Claude's suggestion, for Shriram to decide):
1. the beach path and the fight, because it's the story's core;
2. the hall with 5 guests;
3. the bar and the drink effect;
4. the DJ;
5. the driveway and the gate;
6. the first floor.

## Appendix A — Acceptance tests

Proposed tests carry ID, setup, action, expected result, measurement and linked requirement. A result is filled in
only where a real log exists; no result is prefilled. All results below: Godot 4.7.2.stable.official.ed1daf0bf,
headless, macOS on the M1 Pro, run 4 gate, 2026-12-19 (`logs/run4-gate/SUMMARY.txt`) unless stated.

| ID | Requirement | Setup | Action | Expected | Measurement | Result (evidence) |
|---|---|---|---|---|---|---|
| AT01 | F01, F04, F05, F12–F16 | fresh `LoopState` | `test_advance_to` through 1:20, 1:40, 5:50 over two loops | outcomes per `test_loop_logic.gd` | checks passed | 36/36 PASS (gate log) |
| AT02 | F06, F30, F58, F62 | scripted two-loop run through real input | count SoundBank requests, then repeat muted | phone_buzz 2, clue_saved 3, keys_exchanged 2, dawn_crash 1, safe_dawn 1 | counts | 86/86 PASS, realtime (gate log) |
| AT03 | F02, F54 | slice at 30/60/144 fps | real T presses | glow fades by delta; crash reached at ×8 | checks | 33/33 PASS ×3 (gate log) |
| AT04 | F47 | loop 1 and loop 2 | advance to 1:40, read on the next line | plan Walk → Demand → Drive cost 4; loop 2 refuse → SulkOnDeck | checks | pins 11/11, rules 20/20 PASS (gate log) |
| AT05 | F48 | slice scene | F9 through `harness.gd` | hidden by default; text shows goal, plan, step, reason | label `visible`, text | 9/9 PASS (gate log) |
| AT06 | F65, F66, F68 | injected save path | round trip, missing, corrupt, newer, unwritable | Part C outcome table | store status, file bytes | 132/132 PASS (gate log) |
| AT07 | F69 | straight run vs continue | compare at 8 PM, midnight, 1:40, dawn | equal | field diff | 75/75 PASS; audit 0 mismatches (gate log) |
| AT08 | F70–F72 | title and slice scenes | keys through `harness.gd` | focus, `accessibility_name`, pause, scene path per menu rules | checks | 56/56 PASS (gate log) |
| AT09 | F76 | `--export-pack "macOS"` | list the pack | `data/dialogue.json` present; 0 tests/previews/tools/audit/md | listing | 211 files, dialogue 8,731 bytes, 0 must-not hits (`evidence/a10/export/pack-listing.txt`) |
| AT10 | F77 | unzipped release app, `HOME=../scratch-home`, `--quit-after 600` | launch windowed | Metal Forward+, no SCRIPT ERROR, exit 0 | console | as expected (`evidence/a10/export/launch-smoke.log`) |
| AT11 | F81 | windowed 1280×720, vsync on | scripted whole night | p99 under 16.7 ms | frame times | p99 12.11 ms, max 31.33 ms (`PERFORMANCE.md` §1) |
| AT12 | F50 | `cost_goap.gd`, fresh processes | 6 runs | worst decision step ≤ 0.5 ms | max per run | mean 0.116–0.128 ms; max 2.210 and 0.612 ms in runs 3–4 (`PERFORMANCE.md` §3) |
| AT13 | F78 | exported app, scratch HOME | play a whole night, save, Quit to title, Continue | dialogue shown, audio heard, Continue resumes the loop | Shriram's notes | *no result* |
| AT14 | F79 | a second Mac, someone else | open the zip, open-anyway, play to the end card | reaches the end card | their words, time | *no result* |
| AT15 | F74 | VoiceOver on | Tab through both menus | each Button's name is announced | heard names | *no result* |
| AT16 | F75 | title and pause menus | click each Button | same result as the key path | scene path, `paused` | *no result* |
| AT17 | F73, PX1 | a stranger, the export | first 60 s, no instructions | walking Hari by 60 s | stopwatch | *no result* |
| AT18 | F82 | `git clone` of the A10 commit into an empty folder | `--import`, then `run-all-tests.sh` | every run in SUMMARY.txt PASS (starter checks FAIL as required), no new `.uid` files | SUMMARY.txt | *no result* |
| AT19 | F60 | slice, Hari walked from deck to the fence end | read bus gains | party falls, gaana rises with position | gain vs x | *no result* |
| AT20 | PX3, F49 | windowed play, loops 1 and 2 | watch Advay at 1:40 | approach → demand → keys / refuse → retreat | Shriram's words | *no result* |

## Appendix B — Traceability

| Goal | Mechanics | Features | Tests |
|---|---|---|---|
| PX1 knowledge carries | M1, M2 | F05, F12, F13, F30, F65 | AT01, AT06, AT17 |
| PX2 a change changes the dawn | M3 | F14, F15 | AT01, AT02 |
| PX3 Advay reads as ego | M4 | F47, F48, F49 | AT04, AT05, AT20 |
| PX4 playable muted | M7 | F58, F62 | AT02 |
| PX5 someone else can play, save, continue | M5, M6 | F65–F82 | AT06–AT10, AT13–AT18 |
| PX6 wants another loop | all | — | none possible headless |

## Appendix C — Provenance

- Base design: `design/GAME-BIBLE.md` (Shriram's story and decisions, Claude's write-up; approved 2026-10-19).
- Briefs: `design/briefs/CHANGE-BRIEF-A2-A3.md`, `-A5.md`, `-A6.md`, `-A7.md`, `-A9.md`; A10 `CHANGE-BRIEF.md`.
- Build records: `HANDOFF.md`, `FRICTIONAL.md`, `TEST-REPORT.md`, `PERFORMANCE.md`, `TUNING.md`, `pitch/PROJECT-BRIEF.md`.
- Credits and licences: `SOURCES.md`, `ASSET-LOG.md`, `godot/assets/textures/marble_01/ATTRIBUTION.md`.
- Method: `prompts/walker/zelda-gdd.md` (MIT, nikbearbrown/walker), in non-interactive mode: assumptions recorded,
  approval left pending, no requirement cut and no scope chosen.

## Appendix D — Revision history

| Revision | Date | Author | Change and reason |
|---|---|---|---|
| GAME-BIBLE | 2026-10-19 | Claude wrote, Shriram approved (`cda28cc`) | the A4 GDD: story bible v1–v3 and how the game plays |
| A8 pitch | 2026-11-24 | Shriram's choices, Claude's draft | scope set to one finished level; "no save system" |
| A9 brief | 2026-12-11/12 | Shriram (A–H), Claude (§0, D.2, D.3 approved) | Advay decides with GOAP; loop 2 refusal and replan |
| A10 brief r1 | 2026-12-19 | Shriram (§1, A, D, E, F, G), Claude (§0, B, C, H approved) | save, menus, export |
| A10 brief r2 | 2026-12-19 | Claude | `notes` may hold `KEYS_WITH_MANI` (correction of Claude's Part C) |
| GDD r1 | 2026-12-19 | Claude | this document: the bible restated as an auditable GDD, every feature labelled; approval pending |


## Correction note — 2026-12-20 (Claude)
- **Run counts:** this draft quoted "37 runs" for `logs/run4-gate/SUMMARY.txt`, copied from the main session's gate
  notes. The file has 34 runs (count its `exit=` lines). The verdict (overall PASS) is unchanged.
- **A3 props:** F41 and §11 are updated for build run 5 and 5b (the SUV integrated; the shrine and fence not, with the
  reason).
- **Story pass (Revisions 4 and 5, 2026-12-20):** the timeline rows for 10:30, midnight, 4:45 and 5:30, and rows F18,
  F20 and F43, are updated. D2 and D5 are resolved. The A8 review's point ("the game lives or dies on the story") is
  why these were built; whether they make a player want another loop is H10, Shriram's playtest.
