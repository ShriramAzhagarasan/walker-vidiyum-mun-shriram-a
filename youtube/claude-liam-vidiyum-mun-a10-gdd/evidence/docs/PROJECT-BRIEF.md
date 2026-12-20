# Project brief: Vidiyum Mun, one finished level

*2026-11-24. Shriram made the choices: the project (a vertical slice), the role (generalist), the comparable games
they have played, and "a mix" of new and existing skills. Claude drafted these sentences from those choices and the
repo's own records. Shriram reviews them before submitting. Tense rule: past tense only for what exists at a tag.*

**Stack:** Godot 4.7.2.stable.official, GDScript, Forward+ (Metal) renderer, macOS desktop export as the target.

## 1. What is it?
Vidiyum Mun ("Before Dawn") is a time-loop mystery set at the last party on a fenced private beach on Chennai's East
Coast Road. You play Hari, who keeps only what he learns from one night to the next. **When it's done it will be one
finished level**: a desktop build (macOS) that opens on the title screen and ends on the end card, plus a test report a
stranger can rerun from the repo.

## 2. Why would anyone care, and what makes it different?
- **What it gives the player:** in most time-loop games you are the hero. Here you're a broke student at a rich
  family's party, and the only thing that changes the night is paying attention to the people the party ignores: tthey
  driver, the watchman, the village across the fence.
- **Comparable games I've played** (Shriram): Outer Wilds and Twelve Minutes. (Shriram has also played The Forgotten City,
  Night in the Woods and Life is Strange.)
  - **Outer Wilds** keeps only knowledge between loops, as this game does, but its loop spans a solar system.
  - **Twelve Minutes** keeps its loop in one apartment.
- **The difference:** Vidiyum Mun's loop happens on one deck, and the whole puzzle is about people. It's set on ECR,
  with Tanglish dialogue and gaana music.
- **Not yet measured:** whether a stranger can follow one loop and see the change it causes in a single short session.
  That's a target I will time, not a result. I make no market claims.

## 3. Who opens it, and what do they do in the first sixty seconds?
- **Role:** generalist. **Reader:** a hiring manager at a small studio.
- **The first sixty seconds** (proposed): open the build, press Enter on the title, press Esc to skip the intro, and be
  walking Hari on the deck at 8 PM, with the controls shown on screen, without reading anything first.
- **Today**, that path runs only from the Godot editor or `godot --path godot`. No export exists yet.

## 4. What does it prove?
| Course skill | Evidence that exists | Evidence that will exist |
|---|---|---|
| Shaders and materials | tag `a5` (README §A5, `godot/MATERIALS.md`, tests) | the same materials in the exported build |
| Particle effects | tag `a6` (footstep scuff, string-light moths, on/off cost comparison) | — |
| Animation and state | tag `a7` (speed-matched walk cycle, cutout-rig flinch, `Story` state machine) | — |
| Profiling | the A6 on/off particle comparison only | a whole-level profile on my M1 Pro, machine named |
| Verification habits | 17 test suites (19 runs) pass from a fresh clone of `a7`; human play checks that changed the A7 flinch (TUNING r1); a scoped `claude -p` session (A7 FRICTIONAL) | the same suites, plus a smoke check, run against the exported build's commit |

**What a reviewer could fairly conclude:** I can build systems in Godot and verify them. Whether I can finish and ship a
level is what this project has to prove.

## 5. What's in, what's out, and what comes first?
- **In:** one level (the deck), two loops, title screen to end card, desktop build, test report.
- **Out:** no save system and no second location. The whole night happens on one deck.
- **First:** a macOS export of the slice as it is today.
- **How we'll know it ran:** someone other than me opens that build on their own Mac and reaches the end card, and the
  test suites pass on the same commit. Both results get recorded in TEST-REPORT.

## 6. What could sink it?
- **The renderer:** the game is built on Forward+, and Godot's web export runs only the Compatibility renderer, so the A5
  shaders and A6 particles might not survive a browser build. That's why the target is desktop, not web.
- **The remaining risk:** no export templates or `export_presets.cfg` exist yet (checked 2026-11-24), and an unsigned
  macOS app is blocked by Gatekeeper the first time a stranger opens it.
- **What I'll do:** export first, test the build on a second Mac, and write the open-anyway step into the README. If tthey
  build can't be made to open cleanly, the fallback is to run from the repo with Godot 4.7.2, and I'll say so.

## 7. Why this project?
A mix.
- **Showing off existing skills, each backed by a tag and a test report:** shaders and materials (`a5`), particles
  (`a6`), animation and state (`a7`), and the test habit throughout (TEST-REPORT.md).
- **New to me:** finishing a level end to end, exporting a build, and profiling a whole level on a real GPU.
- **Not known yet:** how long the export and the polish will take. I'll find out by doing the export first and logging
  it in FRICTIONAL.md.

## Exists today
- **The playable slice:** a title screen, the intro motion comic, the deck at 8 PM, the two-loop story and the end card.
  - Tag `a2` (`93b9142`).
- **Hari in 10 states,** with NPCs, sound effects, two music loops and the A2 tests. Tag `a2`.
- **Blender props** (SUV, rock shrine, fence). Tag `a3` (`731e3d2`).
- **Shaders and materials,** with tests. Tag `a5` (`64cbcd0`).
- **Particle effects** (footstep scuff and string-light moths), with tests and the on/off cost comparison. Tag `a6`
  (`ae1210f`).
- **Walk cycle and STARTLED cutout rig,** with pins, read-back and state tests. Tag `a7` (`32ad249`).
  - All 17 test suites pass from a fresh clone (19 runs; `logs/a7-fresh-clone/SUMMARY.txt`).
- **The captures shown in the film:**
  - `youtube/claude-liam-walker-vidiyum-mun-shriram-a-gamedev/capture/run-01.mp4` (revision `13f772c`);
  - the A5, A6 and A7 film captures (revisions `bb2c156`, `52fa183` and `b50089b`);
  - the frame strips in `captures/startled/r1b` and `captures/walk/r0`.

## Will exist
- A macOS desktop export, opened by someone other than me.
- On-screen controls in the first minute.
- A whole-level profile on the M1 Pro, with the machine and the numbers.
- Polish that turns the slice into a finished level.
- A test report a stranger can rerun against the build's commit.
