# FACTCHECK — Vidiyum Mun: The Design, Against the Build

Every typed fact in the narration or on screen, with where it was checked. Checked by Claude (Opus 5.5, film agent),
2026-12-20, against the working tree. Items marked **REFRESH** are re-read at the final render (see BUILD-PROMPT.md).

## Document and approval
| Claim | Source checked | Note |
|---|---|---|
| GDD r1 is Claude's draft (2026-12-19); Shriram's approval is pending | `GDD.md:3-7`, §1 table row "Approval of this revision · human decision pending" | Never called approved anywhere in the film. |
| Base design: GAME-BIBLE approved by Shriram 2026-10-19, commit `cda28cc` | `GDD.md:21,44`; `git log -- design/GAME-BIBLE.md` | |
| Four labels: proposed / implemented / tested / human decision pending | `GDD.md:31-38` | Shown verbatim (B02, L35–38). |
| 23 top-level sections | `grep '^## ' GDD.md` | incl. Appendices A–D and the 2026-12-20 correction note. |
| 82 features: 44 tested, 9 implemented, 4 pending, 25 proposed | counted by `tools/make_figures.py` from the 82 `\| Fnn` rows; matches `GDD.md:431` | CORE 56 = 42 tested + 9 implemented + 4 pending + 1 proposed (F80); FULL 26 = 2 tested + 24 proposed. |
| CORE ratio 56/82 = 68 %, 40 % warning line | `GDD.md:436-437` | |
| 20 acceptance tests, 12 with results, 8 "no result" | counted from Appendix A rows | |
| 9 discrepancies, 17 human decisions, 9 open questions | parsed from GDD §18 by `make_figures.py` | **REFRESH**: Revision 4 updates D2/D5 rows; recount before final. |
| Correction note: draft said 37 runs, file has 34 | `GDD.md:579-581`; `grep -c 'exit=' logs/run4-gate/SUMMARY.txt` = 34 | |

## Run counts (counted, not copied)
`grep -c 'exit=' logs/<gate>/SUMMARY.txt`: a10-baseline **30**, run1-gate **31**, run2-gate **32**, run3-gate **34**,
run4-gate **34**, run5-gate **35**, run6-gate **36**, run6b-gate **36** (the locked revision `73ff5e7`), all `overall: PASS` (2026-12-20). HANDOFF.md and FRICTIONAL.md say 34/35/36/37/38 in
places; those earlier notes overstate and are not quoted. The film speaks the counted number for the gate it cites (`logs/run6b-gate`, thirty-six, B26); the four starter checks exit 1 by design.

## Technique (GOAP, save, audit, gate findings)
| Claim | Source |
|---|---|
| Plans at a silent midnight event, acts inside the 1:40 event; refusal → learns loyal → replan → SulkOnDeck | `GDD.md:155-159`; `godot/ai/advay_ai.gd`; A9 brief D.1 decisions 1–2 (Shriram) |
| Plan WalkToCar(1) → DemandKeysFromMani(2) → Drive(1) = cost 4; SulkOnDeck cost 1; TakeKeysFromCar in Exercise 1 fixture only | A9 brief D.1; audit log (c)/(d) plan lists |
| Beliefs at midnight: keys_with_mani true, mani_loyal false, at_car false, has_keys false | `logs/run5-gate/godot_audit_goap_continue_60fps.log`, [midnight] beliefs row (also keys_in_car false, not drawn) |
| keys_holder "car" read as "with Mani" | A9 brief D.1 decision 1 (Shriram); GDD D6 |
| Ties resolve by action order (uniform-cost search) | `GDD.md:159`; CLAUDE.md A9 |
| Source: Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R.", GDC 2006 | GDD M4; A9 brief §0 (the only external source cited) |
| pins 11/11, rules 20/20, overlay 9/9, continue 75/75, save 132/132, menus 56/56, story 62/62, loop_logic 36/36, night_skip 33/33 ×3, sound_triggers 86/86 | `logs/run6b-gate/SUMMARY.txt` (re-checked 10:55) |
| Audit (run6b-gate log): 71 lines compared `==`, 0 `!=`; RESULT "0 mismatches across straight-vs-continue(b)/(e)"; (c) one clue missing → crash; (d) matches fresh continue; (e) KEYS_WITH_MANI survives | audit log (counted with grep; `!=` is the script's mismatch marker, `audit_goap_continue.gd:290`) | The film says "(b) and (e)" for zero mismatches; (c) is a deliberate counter-case, (d) a match check. |
| Save rules: version first, newer locks saving, whole-file validation, tmp → close → rename_absolute, empty default path, HOME=../scratch-home | CHANGE-BRIEF Part C + Revision 2; GDD M5 |
| Esc on title deleted the save; 49/49 menu checks passed; Esc froze the title and the run's test reset `paused`; KEYS_WITH_MANI dropped by Claude's Part C; fixed test-first; "Esc deleted the save (status: missing, 0 bytes)" | `FRICTIONAL.md:620-653`; `HANDOFF.md` run 3/3b |

## Export and performance
| Claim | Source |
|---|---|
| Preset "macOS"; ships data/dialogue.json; excludes tests/previews/tools/audit/*.md; 213 files in the export redone at `73ff5e7` (211 at `3be79e1`) | `evidence/a10/export/pack-listing.txt`; HANDOFF run 4 |
| Universal (template has no arm64 binary), ad-hoc signed, TeamIdentifier not set | `codesign.txt`; HANDOFF run 4 |
| Launched: "Metal 4.0 - Forward+ - Using Device #0: Apple - Apple M1 Pro (Apple7)" | `launch-smoke.log` |
| Gatekeeper: rejected | `gatekeeper.txt` |
| SHA-256 | `evidence/a10/export/SHA256.txt`, read at render time. Redone at the locked revision `73ff5e7` (commit `6d185d8`): `Vidiyum Mun.zip` `c8546f93…53e4c`, `game.zip` `ae53ea8e…d8d544`; the run-4 values (`bb4d6aa2…`) are superseded. Read again at render. |
| p99 12.113 ms, max 31.334 ms, 21,425 frames, windowed 1280×720, vsync, gpu_ms 0.000 (not captured) | `evidence/a10/performance/profile_level.log`; PERFORMANCE.md §1 (measured at `3be79e1`, before the SUV) **REFRESH** |
| GOAP worst step mean 0.116–0.128 ms; max 2.210 (run 3) and 0.612 ms (run 4) over 0.5 ms; "2 of 6 runs" | PERFORMANCE.md §3; `cost_goap_run3.log`, `run4.log` |

## Pitch ledger
Items: `pitch/PROJECT-BRIEF.md:84-89` ("Will exist") and `:48` ("no save system"). Predictions: CHANGE-BRIEF Part E,
Shriram's text (ChatGPT-paraphrased, SOURCES.md). Outcomes:
1. Export opened by someone else — predicted Changed. Exported and launched on this Mac only; no second-Mac record
   (GDD F79, H4; AT14 no result). **Pending.**
2. On-screen controls in the first minute — predicted Delivered. `ControlsLabel` on the title (`intro.gd:110-115`,
   built from InputMap by `_controls_hint`, `:135-151`); not asserted by a test (F73); stranger's first 60 s untimed (H9,
   AT17). Observation from the capture log: the Walk entry lists only `move_left`/`move_up` keys ("A / Left / W / Up").
3. Whole-level profile — predicted Delivered. PERFORMANCE.md §1 exists with machine and numbers. **Delivered** (GPU time
   not captured, stated).
4. Polish into a finished level — predicted Changed. Menus, save, the A3 SUV (Revision 3); shrine/fence not integrated
   (Revision 3 amendment, Shriram); human look checks H3/H5/H6 pending. **Changed.**
5. Test report a stranger can rerun — predicted Delivered. `scripts/run-all-tests.sh` + gate SUMMARY logs exist; no A10
   fresh-clone run (F82, AT18 no result); no stranger rerun; `TEST-REPORT.md` has no A10 section at 10:00 2026-12-20
   **REFRESH**. **Pending.**
6. "No save system" → Changed (§1 decision 1); `test_a10_save` 132/132.

## World, story, Revision 4
| Claim | Source |
|---|---|
| SUV model in the slice; shrine and fence hidden by the deck edge, painted backdrop shows both; Shriram's "SUV only, explain" | CHANGE-BRIEF Revision 3 amendment; `evidence/a10/look-run5/` (Claude's stills, labelled) |
| The A8 review: "the game lives or dies on the story …" | quoted in CHANGE-BRIEF A9 §0 (archived) and Revision 4 |
| Revision 4: midnight captions (Advay/Selvam), dawn stakes card, loop-2 memory thought, Krishna → Krish on screen; presentation only | CHANGE-BRIEF Revision 4 (2026-12-20). **REFRESH**: B18/B27 switch to the gated wording only after run 6's gate (tools/story_state.json). |
| FLUX.2 [klein] 4B for character/environment stills; MusicGen music CC-BY-NC 4.0 | GDD §12–13; SOURCES.md |

## Supervisory Capacities (B31) — DRAFT
Candidate moments, factual and cited, **awaiting Shriram's own wording**: PA `f7188a3` (FRICTIONAL A9 21:20 "the
observation" — the record does not say who made it; worded without attribution) and `evidence/a10/look-run5`; PF
`93e6a8d`; TO FRICTIONAL A10 run 2 (four HOME= denials → one-test filter); IJ `6cbc5a4` (A9 brief, D.1 decision 2);
EI the build itself. No human approval or quote is invented.

## Added 2026-12-20, 12:10 (Revisions 4–5, GDD updates, footage defects)
| Claim | Source |
|---|---|
| Feature counts, CORE ratio, §18 ids/resolved, §19 presence | parsed from `GDD.md` at authoring time by `tools/author_sheet.py` / `make_figures.py` (rows `\| F<n>[a-z]? `; never typed). At 12:00: 92 features, 46 tested · 9 implemented · 33 proposed · 4 pending; CORE 57/92 = 62 % (69 % before F84–F92); D2, D5, D9 resolved. |
| Revision 4 captions M1–M4, F9 reason "midnight: Selvam made him look small; he wants control back", crash card, T1s; Krish on screen | CHANGE-BRIEF Revision 4; seen in run-A frames at 73ff5e7 (`figures/story.png`, `_qc/pilot/runA.png`) |
| Revision 5: 10:30 argument A1–A2, 4:45 rockets/fire B1–B3 (Krish burned), drive C1–C2 / S1 (moved to 5:25 by the amendment) | CHANGE-BRIEF Revision 5 + amendment. **REFRESH**: B18 narrates the full chain only with `rev5_gated` and frames from the run-7 captures. |
| §19 roadmap: Shriram's direction ("Roadmap it"), level plan, F84–F92 proposed; the suggested order is Claude's | GDD §19 (italic note and "Suggested order … Claude's suggestion, for Shriram to decide") |
| Six layout defects seen in the films' footage at 73ff5e7: F9 panel over the dialogue; warning over the subtitle; controls hint "Walk: A / Left / W / Up" (this film); captions after dawn; pause menu at size 0; Advay appearing at the car (Film 1) | `evidence/before-7b/` frames + log (this film's three); CHANGE-BRIEF Revision 5 amendment (all six). **REFRESH**: "fixed, test-first" is said only after the run-7b gate and final footage confirm it (`run7b_fixed`). |
| A9 precedent for the F9 clash | `f7188a3` (panel moved off the clock HUD and the 1:40 caption) |

## Final revision values (re-read 2026-12-20 ~14:40; these supersede the REFRESH rows above)
- Game: final revision `647055e` (run 7b, "FINAL GAME REVISION"); build id dcea03f8ce570a50…; captures copied from Film 1 at that revision, byte-identical (`evidence/capture-sha256.txt`).
- Gate: `logs/run7b-gate/SUMMARY.txt`, 37 `exit=` lines, overall PASS; test_a10_layout 43/43, seen failing first in `logs/run7b-see-fail-{a,bcef,d}` (8, 2 and 1 failed); story 99/99.
- Export at 647055e: `Vidiyum Mun.zip` 0a2dfb0b2ebe65cf…, `game.zip` 950473be822fd81d…; 213 files; launched on Metal; Gatekeeper rejected.
- Performance at 647055e (PERFORMANCE.md §0): p99 13.43 ms, max 125.06 ms (one frame, midnight–1:40, cause not measured), GPU time not captured; GOAP worst step 0.170–0.253 ms over 3 runs (none over 0.5 ms; 2 of 6 over at 3be79e1).
- GDD: 92 features (46 tested · 9 implemented · 33 proposed · 4 pending), CORE 57/92 = 62 % (69 % before F84–F92); §18 D2, D5, D9 resolved; §19 roadmap. Approval still pending (H1).
- TEST-REPORT.md has no A10 section at 14:40: ledger row 5 stays pending.
- Story chain frames in `figures/story.png` are from the final run-A/run-B; the caption beats fire after the clock passes their time, so the HUD clock in a frame can read later than the beat's nominal time (e.g. B3 at 5:11).

## Final revision 797cd84 (re-read 2026-12-20 ~19:45)
- Gate `logs/run9c-gate/SUMMARY.txt`: 40 `exit=` lines, PASS; new suites test_a10_staging 36, test_a10_guests 100, test_a10_caption_staleness 7; existing counts unchanged from run 7b.
- Revisions 6 (staging with existing characters) and 7 (four guests: Nila, KK, Lakshmi aunty, Disha), amendments (stale captions dropped under T; the drive hurries): CHANGE-BRIEF; runs 8, 9, 9b, 9c in HANDOFF.md, each with a failing-first test.
- Shriram's playtest quotes (B18B): TEST-REPORT A10.13, verbatim ("there is a lot of dialogues happening in the game but i don't see an animation at all…"; the beach "should feel i reach the beach and not … a view of it"); the narration paraphrases the first in plain grammar.
- Ledger row 5 (B26): TEST-REPORT A10.1 clean-clone rehearsal at 4fb931d: import exit 0, `git status --short` empty, 37 runs PASS; A10.10 (clone of tag a10) is recorded after tagging.
- Performance at 797cd84 (PERFORMANCE.md §0, measured 19:06–19:09, film agents idle until 19:10): p99 12.24 ms, worst frames 63 and 75 ms (cause not measured), one +330 MB video-memory step at 12:40 AM then flat, GPU time not captured; GOAP worst step 0.135–0.181 ms over 3 runs. The earlier "upper bound" sentence no longer applies and is not shown.
- Export SHA-256 re-read from `evidence/a10/export/SHA256.txt` (redone at 797cd84, commit a5cceba).
- GATE T override: approved by Shriram 17:30 (relayed by the main session).
- Second player (B24, B26B, B22): Sajeev Salem Sivarajan, his own Mac, 2026-12-20 8:06 PM, exported build of 797cd84; consent to be quoted ("yes you can use it"); one hint from Shriram (talk to the driver after the fence fight). Quotes verbatim from TEST-REPORT A10.13 (spelling kept on screen; narration reads them in plain grammar). GDD F79 now tested; ledger 4 delivered / 2 changed / 0 dropped (README). F78 (a whole night, save/continue in the export) and H9 (timed first 60 s) remain as the GDD states them.
