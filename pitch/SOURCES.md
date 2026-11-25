# Sources: Assignment 8 pitch

## What I (Shriram) decided
- **The project:** Vidiyum Mun taken to one finished level, as a vertical slice.
- **The target role:** generalist; the reader is a hiring manager.
- **The comparable games**, all ones I have played: Outer Wilds, Twelve Minutes, The Forgotten City, Night in the Woods
  and Life is Strange. The film names two: Outer Wilds and Twelve Minutes.
- **Why this project:** a mix of skills I'm showing off and skills I'm learning.
- **The game itself** (story, art direction, every assignment's brief and verdicts): see the root `SOURCES.md`,
  `ASSET-LOG.md` and `design/input/`.

## What ChatGPT contributed
- **My FRICTIONAL.md reflection:** I wrote the content; ChatGPT paraphrased it.

## What Claude (Claude Code, Opus 5.5) contributed, 2026-11-24
- **Drafted text**, built from my four choices and the repo's records:
  - `PROJECT-BRIEF.md`;
  - the narration and visual plan in `beat_sheet.json`;
  - this folder's `README.md`, `BUILD-PROMPT.md` and `FRICTIONAL.md` entries.
- **Fact checks:**
  - the tags and commits;
  - which captures exist and at which revision;
  - that no export preset or export templates exist yet.
- **The film:** a Claude Code subagent built it with the tools in `tools/`:
  - Kokoro narration, generated locally;
  - PIL-drawn constructed cards;
  - ffmpeg assembly;
  - Brutalist's gate scripts.

## Footage and images in the film
Every capture is real play from this repo, recorded with Godot's Movie Maker and driven by scripted input. Each one is
labelled on screen with its revision.

| Capture | Revision |
|---|---|
| `youtube/claude-liam-walker-vidiyum-mun-shriram-a-gamedev/capture/run-01.mp4` | `13f772c` (A2) |
| `youtube/claude-liam-vidiyum-mun-a5-gamedev/capture/glow_motion.avi` | `bb2c156` (A5) |
| `youtube/claude-liam-vidiyum-mun-a6-gamedev/capture/walk_effects.avi` | `52fa183` (A6) |
| `youtube/claude-liam-vidiyum-mun-a7-gamedev/capture/a7_play.avi` | `b50089b` (A7) |
| frame strips in `captures/startled/r1b` and `captures/walk/r0`: Movie Maker captures of the A7 preview scene, not play | committed at `24dd0d5`; I captured them |

- **Game art:** the art inside those captures was generated under Assignment 2's rules (FLUX.2 [klein] 4B; models,
  terms and prompts in the root `SOURCES.md` and `ASSET-LOG.md`).
- **Game music:** MusicGen, CC-BY-NC, so it's fine for coursework.
- **The constructed cards** (the exists/will split, comparison, first minute, scope, risk and end card) were drawn by
  code and are labelled CONSTRUCTED on screen.
- **No footage, art or logos from other games** appear. Outer Wilds and Twelve Minutes are only named.

## Tools
- **Brutalist** (`nikbearbrown/brutalist.art`, local checkout): `runtime/scripts/generate_audio_kokoro.py`,
  `master_check.py`, `loudness_check.py` and `sharpness_check.py`. Free pipeline only: no API keys and no paid
  generation.
- **Kokoro-82M** (Apache-2.0) through `kokoro-onnx` 0.6.1, voice `am_onyx`. The narration speaks as me, not as any
  instructor persona.
- **Also used:** ffmpeg, Pillow and Godot 4.7.2 (the captures).
