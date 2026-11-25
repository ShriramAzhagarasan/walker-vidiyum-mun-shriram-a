# BUILD-PROMPT: rebuild the pitch film

## The prompt that started it
Shriram, 2026-11-24, to Claude Code (Opus 5.5) in this repo: the full Assignment 8 text, then "hey this is due in like
an hour, could you prepare something?".

Shriram's choices, which came from Claude's questions:
- project: vertical slice;
- role: generalist;
- comparables played: Outer Wilds, Twelve Minutes, The Forgotten City, Night in the Woods, Life is Strange;
- why: a mix.

Claude wrote `beat_sheet.json`. A Claude Code subagent then built the film with the commands below.

## Commands
Variables:
- `R` is this repository.
- `B` is a local checkout of `nikbearbrown/brutalist.art`.
- `python3` must be Python 3.13 with `kokoro-onnx` 0.6.1 and Pillow (here, a shim to
  `/opt/homebrew/opt/python@3.13/bin/python3.13`).
- ffmpeg is on `PATH`.

Free pipeline only: no API keys, no paid generation, no upload.

```bash
# 1. Narration: Kokoro am_onyx, local. Writes pitch/mp3/beat-*.mp3 (git-ignored) and actual_duration_s into the sheet.
cd $B && python3 runtime/scripts/generate_audio_kokoro.py $R/pitch
cd $B && python3 runtime/scripts/generate_audio_kokoro.py $R/pitch --only B02   # after the 17-suites correction

# 2. Film: draws the CONSTRUCTED cards, conforms the REAL CAPTURE clips, labels every beat, concatenates and loudnorms.
cd $R && python3 pitch/tools/make_film.py        # -> pitch/exports/shriram-vidiyum-mun-a8-pitch.mp4

# 3. Brutalist gates, unmodified. sharpness_check looks for the master under mp4/, so link it there.
mkdir -p $R/pitch/mp4 && ln -sf ../exports/shriram-vidiyum-mun-a8-pitch.mp4 $R/pitch/mp4/shriram-vidiyum-mun-a8-pitch.mp4
M=$R/pitch/exports/shriram-vidiyum-mun-a8-pitch.mp4
cd $B/runtime/scripts
python3 master_check.py $R/pitch --mp4 $M
python3 loudness_check.py $R/pitch --mp4 $M
python3 sharpness_check.py $R/pitch
mv $R/pitch/{MASTERCHECK,LOUDNESS,SHARPNESS}.md $R/pitch/gates/

# 4. QC: one frame from the middle of each beat -> pitch/gates/qc/<beat>.png (960 px wide), checked by eye.
shasum -a 256 $M
```

## Rendered at
- **Captures:** they come from earlier revisions, listed in `SOURCES.md`.
- **Pitch materials:** written at `32ad249` (tag `a7`). The commit that adds this folder is tagged `a8`.

## Not run
Brutalist's GATE T and its render-integrity check run inside `./art final`, which needs the full `godot-gamedev` reel
structure. That pipeline wasn't used because of the deadline (FRICTIONAL.md).
