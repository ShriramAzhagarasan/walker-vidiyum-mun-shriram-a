# Sources, credits and terms

## Started from
- **An empty Godot 4.7.2 project.** GDScript conventions and the headless test pattern were borrowed from Shriram's Assignment 1 repo [walker-jumpman-shriram-a](https://github.com/ShriramAzhagarasan/walker-jumpman-shriram-a), itself based on [nikbearbrown/walker-jumpman](https://github.com/nikbearbrown/walker-jumpman) by Nik Bear Brown. No A1 art, levels or characters are reused.

## Generative models (all run locally on a MacBook Pro M1 Pro, 16 GB; no paid services)
| Model | Version / revision | Used for | Ran with | License / terms |
|---|---|---|---|---|
| FLUX.2 [klein] 4B (Black Forest Labs) | HF `black-forest-labs/FLUX.2-klein-4B` @ `e7b7dc2` | character reference, poses (reference editing), environments | mflux 0.20.0 (MLX) | Apache 2.0 |
| Z-Image-Turbo (Tongyi-MAI) | HF `Tongyi-MAI/Z-Image-Turbo` @ `f332072` | comparison generations for the reference (2 rejected; none used) | mflux 0.20.0 | Apache 2.0 |
| Stable Audio Open 1.0 (Stability AI) | HF `stabilityai/stable-audio-open-1.0` @ `f21265c` | sound effects | diffusers 0.40.0, PyTorch 2.14.1 (MPS), EDMDPMSolverMultistepScheduler (the default sampler failed; see FRICTIONAL) | Stability AI Community License (free for non-commercial use and for organisations under US$1M annual revenue; attribution required) |
| MusicGen stereo-medium (Meta) | HF `facebook/musicgen-stereo-medium` @ `2747e61` | music loops | transformers 5.18.0, PyTorch 2.14.1 (MPS) | **CC-BY-NC 4.0, non-commercial**: acceptable for coursework; a commercial release of the game would need replacement music |
| rembg 2.0.85 with isnet-anime and BiRefNet-general | — | background removal | onnxruntime (CPU) | MIT (rembg); model weights per their repos (Apache 2.0 / MIT) |

**Prompt rules followed:** no named artists, copyrighted characters, brands, real people's likenesses, or existing songs or recordings in any prompt or reference. Every image prompt asks for a solid flat background, which is removed afterwards.

## Which model made which asset in the slice
| Asset | Model |
|---|---|
| Hari (10 states plus 2 walk frames), all derived from reference B | FLUX.2 [klein] 4B (reference edit) |
| Manikandan (2), Advay, Krishna | FLUX.2 [klein] 4B (Manikandan's phone pose edited from his idle image) |
| Villa, beach view, marble, fire, SUV | FLUX.2 [klein] 4B |
| Intro stills 1, 2, 4 / still 3 | FLUX.2 [klein] 4B / FLUX.2 [klein] 4B reference edit from Hari's reference |
| Phone buzz, clue chime, keys, dawn horn and screech, waves and crows | Stable Audio Open 1.0 |
| Party loop, gaana loop | MusicGen stereo-medium |
| Background removal on every character and SUV cutout | rembg (isnet-anime; BiRefNet-general for the SUV) |
| Code-built geometry (deck, pool walls, plinth, compound wall, railing, lights) | none: written by Claude in GDScript |
| Storyboard thumbnails and character-sheet spec drawings | none: code-drawn by Claude (Pillow) |

## Tools
- Godot 4.7.2.stable.official (macOS)
- Python 3.12 (uv virtual environments), Pillow, librosa, soundfile, ffmpeg
- Claude Code (Claude Opus 5.5): planning, code, prompts, docs, code-drawn design sketches
- Brutalist (course-provided `godot-gamedev` skill, walker modifier): the explainer film

## Who did what
| Area | Shriram (human) | Claude (AI assistant) | Generative models |
|---|---|---|---|
| Game idea, story, characters, setting, tone | Wrote and decided (`design/input/`) | Proposed the twist, loop rules, timeline and secondary characters; Shriram adopted them ("1. yes") | — |
| Design docs | Reviewed and approved | Drafted CONCEPT, STORYBOARD, CHARACTER-SHEET, CHANGE-BRIEF; code-drew the storyboard and spec sheets | — |
| Dialogue | Delegated, reviews | Drafted `DIALOGUE.md` | — |
| Assets | Chose Hari's reference (B) and the style target; caught defects in play (two phones, static motion, flat backdrops) that led to regenerations; reviews Claude's provisional picks (see ASSET-LOG "by" column) | Wrote prompts and scripts, ran generations, cut audio, removed backgrounds | Produced every art, SFX and music asset (see ASSET-LOG) |
| Code | Approved the 2.5D plan; played it 3 times and reported what felt wrong | Wrote the Godot project, tests and capture tools (some through Claude subagents) | — |
| Film | Reviews the final export | Wrote the script, capture driver and beat sheet; Liam narration via local Kokoro TTS (Brutalist) | — |

## Git identity note
The first 7 commits (up to `4e665a4`) were authored as `shrirampolarace <sazhagarasan@polarace.gg>`: Shriram's global git config from work, picked up by this new repo by mistake. They were pushed to his student GitHub account `ShriramAzhagarasan`. Shriram chose to keep them as they are (2026-10-07). From `97b6e7f` onward, the repo-local identity is `Shriram Alagarasan <azhagarasan.s@northeastern.edu>`.

## Asset log
See [ASSET-LOG.md](ASSET-LOG.md): one row per kept or seriously considered generation, with the exact prompt, seed, settings, outcome and edits.

## Assignment 3 (three Blender assets)
| Tool | Version | Use |
|---|---|---|
| Blender | 5.2.2 LTS (Homebrew cask `blender`) | modelling the SUV, rock shrine and fence from basic shapes; glTF export |
| MCP for Blender (community project named in the syllabus) | `mcp-for-blender` 2.1.9 via `uvx`; add-on panel shows "Addon 1.8" | lets Claude Code run Blender Python in Shriram's open session over a localhost socket (127.0.0.1:9876) |
| uv / uvx | 0.12.21 | runs the MCP server |
| GNU coreutils `timeout` | 9.12 | bounds the headless Godot checks |
| Godot | 4.7.2.stable.official | import, the showcase scene, the headless check |

**Switched off and unused:** Poly Haven, Sketchfab, Poly Pizza, Hyper3D Rodin, Hunyuan3D, Tripo, and the MCP tools `generate_3d`, `search_assets`, `import_asset`. Every mesh is built from Blender's basic shapes; no downloaded or AI-generated mesh is used. Telemetry was disabled with `DISABLE_TELEMETRY=true`. No credentials are committed.
**Colours:** the SUV body `#333738` was sampled from the A2 SUV art (`godot/assets/art/env/suv.png`); the fence's wood and rope match the A2 beach art; every other hex value was chosen in the A3 brief (revisions 1–3 in CHANGE-BRIEF.md). No colour or material comes from an outside source.
**Who did what (A3):**
| Area | Shriram (human) | Claude (AI) |
|---|---|---|
| Assets and brief | Chose the three assets; approved the brief; chose the lore-faithful shrine and the wooden fence; set the SUV's look (modern luxury SUV, doors, windows, lights, tailgate, exhaust) | Drafted the brief's numbers from the game's code; spotted the brief/lore and brief/art conflicts; wrote revisions 2–3 from Shriram's words |
| Blender | "Learn the window" notes and screenshot; enabled and connected the add-on; approved each plan; judged every build (rejected SUV builds 1–3); the hand edit on the fence sign | All Blender Python run through the MCP (`tools/blender/`), measurements after each object, the glTF export code |
| Godot | The look check, orbiting each asset including behind and below | The showcase scene and its two revisions, the headless check and self-test, the screenshot capture script |
| Film | Recorded the Blender session (`blendersession.mov`); watches and uploads the film | Beat sheet, script, narration, edit (Brutalist `godot-gamedev`, walker) |
| Docs | Interface notes, hand-edit paragraph (approved as their own), look-check words, reflection | TEST-REPORT, FRICTIONAL AI-recorded entries, SOURCES, README |

## Assignment 5 (shaders and materials)
### AI assistance outside Claude Code (Shriram's disclosure, 2026-10-28)
- **Tool:** OpenAI ChatGPT, the latest model offered in the ChatGPT app at the time (Shriram, 2026-11-01: "whatever is
  the latest chatgpt model"). The exact version wasn't noted.
- **Purpose (Shriram's words):** "I provided the shader requirements, initial pixel values, blending formula, uniform
  parameters, and colour-space experiment setup. I used ChatGPT to help calculate and verify the expected RGB values, explain
  sRGB decoding and encoding, and organize the mathematical working. I reviewed the outputs against the assignment
  requirements."
- **Used for:** the predictions in CHANGE-BRIEF.md §1.8 (pixel values, transparency, contrast ratios) and §2.5 (hint
  experiment). Claude recomputed every value independently on 2026-10-28 and they match.
- **Also used for (2026-10-29):** writing `godot/shaders/deck_marble.gdshader` and `godot/shaders/hint_experiment.gdshader`.
  Shriram's words: "i used chatgpt's help as i'm learning all of this for the first time." Claude Code gave a slot-by-slot
  outline (names, hints and built-ins from CHANGE-BRIEF.md §2.3 and §2.5) and reviewed both files in prose. It did not
  write or edit either file. `night_skip.gdshader` (commit `51e18aa`) is separate from this note: Shriram typed that
  file themself. Its colour line is the one from CHANGE-BRIEF.md §1.4, which Shriram worked out with ChatGPT's help
  on the maths and wording (Shriram, 2026-11-01: answer "a" to "did ChatGPT help write the shader file?").
- **LANGUAGE-NOTES.md (2026-11-01):** rewritten by Shriram in their own words on 2026-11-01; an earlier draft was
  paraphrased by ChatGPT. That earlier draft (commit `bd1c458`) had Shriram's answers and reasoning, with ChatGPT used
  only to paraphrase the wording ("i had to be sure so i used it for just paraphrasing but the thought and everything
  was done by me"). For the final version, which adds the annotation of the generated shader, Shriram said: "i wrote it".
  Claude Code checked every line reference in both versions (four were wrong in the first draft and Shriram corrected
  them). In the final version it pointed out two accuracy slips without supplying wording. It did not write or change
  any answer.
- **FRICTIONAL.md A5 reflection (2026-11-01):** written by Shriram, with ChatGPT paraphrasing the wording (Shriram: "i
  used chatgpt for paraphrasing from everything that i wrote"). Claude placed it unchanged and labelled it so.

### Textures (A5)
| Asset | Author | Licence | Source | Used for |
|---|---|---|---|---|
| Marble 01 (`marble_01`), 2K PNG: diff, rough, nor_gl, nor_dx | Rob Tuytel | CC0 1.0 | <https://polyhaven.com/a/marble_01> | the deck floors (`marble_dry`, `marble_wet`); nor_dx only for the curl check |
| Floor Tiles 06 (`floor_tiles_06`), 2K PNG: nor_gl, nor_dx | Rob Tuytel | CC0 1.0 | <https://polyhaven.com/a/floor_tiles_06> | curl-check calibration only (`godot/tests/data/curl/`) |
| `hint_strip_3x1.png` | written by `godot/tools/write_hint_strip.gd` | project file | this repo | the hint experiment |

Downloaded 2026-10-29 through the Poly Haven API, unmodified. Credits also in `godot/assets/textures/marble_01/ATTRIBUTION.md`.

### Who did what in A5
- **Shriram:**
  - chose the state (night skip on T), the object (the phone status bar), the colour (sodium orange), both fade
    times, the re-press and pause rules, the time scale, the marble, where it goes, and wet vs dry;
  - wrote the colour line, the pixel and hint predictions and the Part 3 answers (maths with ChatGPT, above);
  - hand-wrote `night_skip.gdshader`; wrote `deck_marble.gdshader` and `hint_experiment.gdshader` with ChatGPT's help;
    converted the StandardMaterial3D for Step 4 in the editor; wrote LANGUAGE-NOTES.md in their own words (an earlier draft was paraphrased by ChatGPT);
  - ran all three shader mutations by hand;
  - did the human checks (shader edit, material edit, playtest, seams, sweep check);
  - approved the driver plan and the docs.
- **Claude Code.** Models, read from the transcripts: the CLAUDE.md draft (`prompts/a5/session-1.jsonl`) and the
  audit (`session-3.jsonl`) ran as `claude -p` on `claude-opus-4-7`; the interactive session that did everything else
  ran on Claude Opus 5.5 (`claude-opus-5-5`). Claude Code drafted CLAUDE.md (reviewed and corrected) and wrote:
  - the status-bar split, the driver and `test_night_skip.gd`;
  - the texture downloads and import settings, the materials and floor wiring, the hint strip script, scene and
    materials;
  - `normal_map_check.gd` (around the course's `curl_ratio`) and the capture tool;
  - the audit review and corrections, the TEST-REPORT, README and FRICTIONAL drafts, and the film (beat sheet, script,
    Kokoro "Liam" narration, render).

  It reviewed Shriram's shaders in prose only, and never edited a `.gdshader`.
- **Audit agent** (a scoped `claude -p` run of the course prompt, `prompts/a5/session-3.jsonl`): wrote `godot/MATERIALS.md`
  and `godot/tests/test_materials.gd`. Committed unedited, then reviewed by Claude: one invented number removed, one
  finding corrected, one test gap closed.

### Starting point, tools and further AI contributions (A5)
- **Starting point:** this repository at tag `a3` (Assignment 3). A5 is the commits after it (`git log a3..a5`).
- **Narration model:** Kokoro-82M v1.0 (ONNX, via `kokoro-onnx`), Apache-2.0, run locally by the course-provided
  Brutalist pipeline; voice `am_onyx` ("Liam"). No paid or cloud voice service.
- **Film tooling:** the course-provided Brutalist `godot-gamedev` skill with the walker modifier (`../brutalist.art`),
  Remotion for the scene renders. Details are in the film's own records under `youtube/claude-liam-vidiyum-mun-a5-gamedev/`.
- **Claude's part in the brief and in Shriram's learning** (in addition to the list above):
  - Claude offered the options for each decision in the chat. Shriram chose from them, then accepted Claude's six
    recommendations for the rest (FRICTIONAL.md, 2026-10-28).
  - Claude organized Shriram's decisions into CHANGE-BRIEF.md and filled in the project facts (brief header).
  - Claude explained `mix()` with worked examples before Shriram wrote the colour line.
  - Claude gave the slot outline for the two Part 2 shaders.
  - Claude reviewed CLAUDE.md (`1ccf2ff`) and the audit (`b8179c3`). Shriram approved the CLAUDE.md review. Their own
    checks are the human checks in TEST-REPORT A5.8.

## Assignment 6 (particle effects)

- **ChatGPT (same app model as A5; the exact version wasn't noted):** Shriram wrote CHANGE-BRIEF.md Parts A–H with
  ChatGPT's help on **the wording and structure** and on **the price predictions** in Part G (Shriram, 2026-11-08:
  "chatgpt helped me with the wordings and structuring of thing and also helped with price predictions"). Shriram named
  only those two areas; Shriram chose the effects and the retrigger rule from options Claude laid out. Claude
  placed the text unchanged apart from edits Shriram dictated (see the brief's header).
- **ChatGPT, later uses (Shriram, 2026-11-08, in the FRICTIONAL.md A6 reflection):** ChatGPT "helped me plan the
  effect settings and explain the generated process shader", and the A6 reflection "was drafted with ChatGPT
  assistance using the available screenshots and reported debugging observations". The process-shader notes in
  TEST-REPORT.md are Shriram's, written after ChatGPT's explanation of the shader. Claude checked only their line numbers.
- **ChatGPT, FRICTIONAL.md A6 addendum (Vulkan GPU run):** written by Shriram with ChatGPT's help (Shriram, 2026-11-08).
  One clause was changed at Shriram's request to credit Claude with spotting the stopped profiler.
- **Claude Code (Claude Opus 5.5, Northeastern access):** wrote §0 of the brief (project facts), ran the scoped
  `claude -p` build sessions (`prompts/a6/`), and wrote the CLAUDE.md revision, effect scenes, previews, trigger code,
  tests and cost script, as recorded per step in TEST-REPORT.md and TUNING.md.
- **A6 film:** made by Claude Code through the course-provided Brutalist `godot-gamedev` skill (walker modifier).
  Narration is Kokoro-82M v1.0 `am_onyx` ("Liam"), Apache-2.0, run locally. Records are in
  `youtube/claude-liam-vidiyum-mun-a6-gamedev/`. Shriram approved the GATE T override and the B12 wording, and watched
  the final.
- **A6 textures: procedural, no external images.** The scuff's soft dots are `GradientTexture2D` resources in
  `godot/effects/footstep_scuff.tscn`. The moth silhouette `godot/effects/moth.png` is generated by `godot/tools/moth_texture.gd`
  (agent-written in Step 5, revised by Claude at B r3; regenerate with `write_moth_texture.gd`). No licence applies.

## Assignment 7 (animation)

- **ChatGPT (same app model as A5/A6; the exact version wasn't noted):** Shriram drafted CHANGE-BRIEF.md Parts A–L with
  ChatGPT's assistance, "subject to my review and approval" (Shriram, 2026-11-22, in the brief's authorship line).
- **ChatGPT, FRICTIONAL.md A7 reflection:** the initial draft is Shriram's; ChatGPT helped with the formatting
  (Shriram, 2026-11-22: "chatgpt helped me with formatting but the inital draft was mine").
- **Flinch reference (viewed, not committed or shown):** "Woman Gets Startled by Stranger and Screams || ViralHog",
  https://www.youtube.com/watch?v=-VEN64Wzg5U (ViralHog, uploaded 2022-06-02, 30 fps), chosen by Shriram. Claude
  downloaded it to a scratch folder only to make contact sheets for counting frames. It couldn't be measured (CHANGE-BRIEF
  Part D), and no frame of it is in the repository or the film.
- **Hari's walk sheet and startled cutout parts:** derived by committed scripts from Hari's existing FLUX.2 [klein] art
  (A2 rules; ASSET-LOG.md, rows above). No new generated or downloaded art.

## Assignment 9 (teach one game-AI technique: GOAP for Advay)

- **ChatGPT (same app model as A5–A7; the exact version wasn't noted):** Shriram wrote CHANGE-BRIEF.md Parts A–H
  (except D.2 and D.3, below) with ChatGPT's help (Shriram, 2026-12-12, answering "Yes, ChatGPT helped" to "Did ChatGPT
  draft or reword any of A–H?"; no parts were excluded). Part A's reference ended in a ChatGPT citation label
  ("GDC Vault+1"), which Claude removed when placing it. Shriram chose the technique, Advay's motive, the domain edit
  (SulkOnDeck), the budget, the exercises and the predictions. Shriram also made two design decisions from options
  Claude worded after its fact check (brief D.1).
- **Claude Code (Claude Opus 5.5, Northeastern access):** wrote §0 of the brief (project facts). It drafted D.2 and D.3
  from Shriram's D.1, G and H; Shriram approved both on 2026-12-12. It also added the notes marked as Claude's in the
  brief.
- **teach/TUTORIAL.md:** written by Shriram with ChatGPT's help (Shriram, 2026-12-12: "chatgpt helped with the
  tutorial"). Claude reviewed it against the starter by running every command and checking each file, line number,
  key and link. Claude suggested three factual corrections, and Shriram made them in the second version: the starter's
  clock is `World._process()`, not `LoopState._process()`; the real clone URL; and the E4 failure message isn't
  printed (DEBUGGING entry 10). Claude also pointed out that Diagram 2 implied Advay sees Manikandan's loyalty change;
  Shriram redrew it. Claude wrote none of the tutorial's text.
- **Claude Code, the build:** the game's planner and wiring (`godot/ai/`, `loop_state.gd`, the F9 overlay), the tests
  and cost script, the starter and solution projects with their checks, DEBUGGING.md (from real failures), the drafts
  of REPORT §2 and TEST-REPORT A9.1–A9.6, and the film (beat sheet, narration script, capture driver and render; a
  Claude agent and the main session). The narration voice is Kokoro (`am_onyx`), run locally.
- **Source cited for the technique:** Jeff Orkin, "Three States and a Plan: The A.I. of F.E.A.R.", Game Developers
  Conference 2006.

## Assignment 10 (final project: from brief to export)

- **ChatGPT (same app model as A5–A9; the exact version wasn't noted):** helped Shriram paraphrase CHANGE-BRIEF.md
  Parts A, D (expected state), E (predictions), F and G and the approvals of B, C and H (Shriram, 2026-12-19: "chatgpt
  helped me paraphrase this prompt for better results"). The decisions in §1 were made by Shriram choosing from options
  Claude worded.
- **Claude Code (Claude Opus 5.5, Northeastern access):** wrote §0 of the brief (project facts, checked by running
  Godot), drafted B, C, D's risk list and H, and placed Shriram's parts verbatim.
- **Godot 4.7.2 export templates:** `Godot_v4.7.2-stable_export_templates.tpz` from the official 4.7.2-stable release
  (MIT, Godot Engine contributors), SHA-256 `f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011`;
  only `macos.zip` installed.
- **Story pass (CHANGE-BRIEF Revision 4):** Claude drafted the three new caption beats in English from the story
  bible's chain: the midnight humiliation at the fence, the crash stakes card, and Hari's loop-2 thought. Shriram
  approved them ("approve", 2026-12-20). **The Tamil lines (M1–M4, the crash card's Tamil, both Beat 3 variants) are
  Claude's rough translations**, written at Shriram's request: "posh Chennai Tamil" for Advay and a local dialect for
  the village. They haven't been checked by a native speaker; Shriram may correct them. Shriram also decided to
  rename Krishna to Krish on screen.
- **Build runs:** six scoped `claude -p` sessions, plus follow-ups 2b, 3b and 5b. The CLI reported its model as
  `claude-opus-4-7[1m]`, its default. Each run's prompt is in `prompts/a10/`, and each session's excerpt is in
  `evidence/a10/sessions/`. The main session (Claude Opus 5.5) gated and committed every run.
- **Background agents in the main session:** `GDD.md` was drafted from `design/GAME-BIBLE.md` and the repo evidence,
  using the Walker `zelda-gdd.md` prompt; Shriram's approval is pending. Two Brutalist film agents made the
  `godot-waikthrough` and `godot-gdd` films. The GDD agent also found that the A3 props weren't in the slice.
- **Completing the chain (CHANGE-BRIEF Revision 5):** Claude drafted the 10:30 argument, the 4:45 rockets and fire,
  and the 5:30 drive beats from STORY-BIBLE-v1 §7. A2 ("Your dad bought this whole beach and you're scared of
  fishermen?") is the bible's own line. Shriram approved them "as drafted" (2026-12-20). The Tamil is again Claude's
  rough translation, unchecked by a native speaker.
- **The two A10 films** (Brutalist, course-provided, `nikbearbrown/brutalist.art`; skills
  `skills/make/godot-waikthrough` and `skills/make/godot-gdd`, walker mode). Each was made by a Claude agent that read
  the skill and followed it. Narration is Liam, voiced locally by Kokoro `am_onyx`. The game footage is real engine
  captures at `797cd84`, with scripted keyboard input labelled as such; it isn't a playtest.
  - **Walkthrough:** `claude-liam-vidiyum-mun-a10-walkthrough.mp4`, 8:31, SHA-256
    `cf2684f29ccd4f85b6194d63e7c29e8ef826d3a2af4d98a82e049757b576acc6` (final, at `797cd84`).
  - **GDD defence:** `claude-liam-vidiyum-mun-a10-gdd.mp4`, 13:50, SHA-256
    `916b0dea9ec556ec9131faa3e974152394f396031ea3d2401ca5a92a84a8cf7b` (final, at `797cd84`). It reuses the walkthrough's captures by hash.
  - **The text-size gate (GATE T) override** in each reel's `_qc/GATE-T-OVERRIDE.md` is approved by Shriram (17:30, extended
    at 21:45).
  - Both agents also reported defects in the game footage at `73ff5e7` that no test caught; run 7b fixed them.
- **Approvals (2026-12-20):** Shriram approved the GATE T overrides on both films, the licence (MIT for code, CC BY 4.0
  for writing) and Revisions 2–7, and gave his OK to tag `a10`.
- **The five Supervisory Capacities (FRICTIONAL.md, final wording):** Shriram's moments and judgements, worded with
  ChatGPT's help (Shriram, 2026-12-20: "yes chatgpt helped me with the wording"). His first, unassisted PA and IJ notes
  are kept above them in FRICTIONAL.md.
- **The A10 reflection (FRICTIONAL.md, 2026-12-20):** written by Shriram without ChatGPT (asked whether ChatGPT helped with the wording, he answered "not at all").

### A10 labour-separation disclosure (syllabus): who did what, the stage reached, the five capacities

**Stage reached.** We read "stage" as the Walker cycle the assignment names (Game brief → Build → Playtest → Inspect →
Revise → Export); the syllabus's own stage names aren't in this repo. **We reached Export:** export-ready on this
machine, not verified on another Mac (README "Assignment 10"; `evidence/a10/export/`). Every earlier stage has its own
record:
- **brief:** CHANGE-BRIEF, `93e6a8d`;
- **build:** HANDOFF runs 1–9c;
- **playtest:** TEST-REPORT A10.13;
- **inspect and revise:** Revisions 2–7 and their amendments.

| Area | Shriram (human) | Claude (AI) | Generative models |
|---|---|---|---|
| Scope and decisions | §1 decisions; Parts A, D, E, F, G (wording with ChatGPT's help); approved B, C, H; "SUV only"; Revisions 4–7; declined an AI video as gameplay; chose to roadmap the full house | §0 facts; drafted B, C, H and the revision texts; laid out the options | — |
| Story lines (Revisions 4, 5, 7) | Approved every line; renamed Krish | Drafted the English from the story bible; rough Tamil at Shriram's request | — |
| Code and tests | — | About 20 scoped `claude -p` build runs, gated by the main session (HANDOFF) | — |
| Playtesting and judgement | Played the game; his observations drove Revision 6 and roadmap rows F87, F93–F95 | Look-check stills and probes (`evidence/a10/look-*`); film agents' footage | — |
| Guest portraits | Approved the guests and lines | Prompts with A2's recipe; picked the seeds; cutouts | FLUX.2 [klein] 4B (Apache 2.0), via mflux; rembg isnet-anime |
| Concept art | Chose "Stage + concept art" | Prompts; picked the seeds; labelled not-in-game | FLUX.2 [klein] 4B |
| Docs | Reflection (his own, without ChatGPT); five capacities (wording with ChatGPT's help); approvals | GDD, PERFORMANCE, README, TEST-REPORT, SUBMISSION, HANDOFF; AI-recorded FRICTIONAL entries | — |
| Films | Approved the GATE T overrides; uploads | Two Brutalist film agents (capture, narration, render, gates) | Kokoro `am_onyx` (narration) |

**The five Supervisory Capacities:** Shriram's own moments, with evidence, are in FRICTIONAL.md, "The five
capacities, Shriram's final wording". In brief:
- **PA:** the scenes were only dialogue; Revision 6.
- **PF:** the A10 brief's priorities and the continue-from-save audit (`93e6a8d`).
- **TO:** persistence → menus → audit → export, each run starting from HANDOFF.md.
- **IJ:** the A8 review led to Revisions 4–5, and he renamed Krish.
- **EI:** one deck and two loops, carried from A2 to A10.

### A10 generated assets
| File | Asset id(s) | Model, seed | Use | Licence |
|---|---|---|---|---|
| `godot/assets/art/npc/nila.png` | NPC-NILA s501 | FLUX.2 [klein] 4B; rembg isnet-anime cutout | guest Nila, in game | Apache 2.0 (model) |
| `godot/assets/art/npc/kk.png` | NPC-KK s512 | same | guest KK, in game | Apache 2.0 |
| `godot/assets/art/npc/lakshmi.png` | NPC-LAKSHMI s521 | same | guest Lakshmi aunty, in game | Apache 2.0 |
| `godot/assets/art/npc/disha.png` | NPC-DISHA s532 | same | guest Disha, in game | Apache 2.0 |
| `design/concept/a10-concept-*.png` (3 files) | CONCEPT-A10-FENCE-FIGHT s22, NETS-FIRE s21, HALL-PARTY s22 | FLUX.2 [klein] 4B | GDD §19 roadmap and the GDD film; **not in the game** | Apache 2.0 |

Prompts, seeds and commands for every image are in `gen/log.jsonl`; cutout steps are in `gen/edit_log.jsonl`.
- **Playtester:** Sajeev Salem Sivarajan played the exported build on 2026-12-20 at 8:06 PM and agreed to be quoted
  ("yes you can use it"). His words are in TEST-REPORT A10.13.
