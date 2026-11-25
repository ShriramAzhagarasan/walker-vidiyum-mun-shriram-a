# Final project pitch: Vidiyum Mun, one finished level

**CSYE 7270 Fall 2026 · Assignment 8, Final Project Pitch Film · tag `a8`**

- **Name:** Shriram Alagarasan (azhagarasan.s@northeastern.edu)
- **Working title:** *Vidiyum Mun* (விடியும் முன், "Before Dawn"): one finished level
- **Target role:** generalist (reader: a hiring manager at a small studio)
- **Runtime:** Godot 4.7.2.stable.official, GDScript, Forward+ (Metal). The export target is macOS desktop (proposed; no
  export exists yet).
- **Repository:** https://github.com/ShriramAzhagarasan/walker-vidiyum-mun-shriram-a (this folder: `pitch/`)

## The film
- **Link (Northeastern OneDrive):** [shriram-vidiyum-mun-a8-pitch.mp4](https://northeastern-my.sharepoint.com/:v:/g/personal/azhagarasan_s_northeastern_edu/IQB0wqsvEtTKRprz7fp7RiAAAcabtSO-wHtKrfFb89EPqk0?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=brskEx)
- **File:** `shriram-vidiyum-mun-a8-pitch.mp4` · 3840×2160, 24 fps, H.264 + AAC, 3:36 (216.25 s)
- **SHA-256:** `8a1f8a13b8fdd04026ddf7a743e121ab60ff91f440058124d1312546adfd0082`
- **Narration:** Kokoro `am_onyx`, generated locally. It speaks as me.
- **On-screen labels:** every shot carries one of two labels:
  - **REAL CAPTURE**: footage from this repo, with its revision. It is play driven by scripted input, except B10, which
    shows frame strips of the A7 preview scene and says so on screen;
  - **CONSTRUCTED**: a drawn card for something that doesn't exist yet.

## What's here
| File | What it is |
|---|---|
| [PROJECT-BRIEF.md](PROJECT-BRIEF.md) | The seven answers, then "exists today" (with tags) and "will exist" |
| [beat_sheet.json](beat_sheet.json) | The narration and visual plan, one beat per question |
| [BUILD-PROMPT.md](BUILD-PROMPT.md) | The commands that rebuild the film |
| [SOURCES.md](SOURCES.md) | What I decided, what Claude contributed, every capture with its revision, and the tools and their licences |
| [FRICTIONAL.md](FRICTIONAL.md) | Dated entries from the work |
| [gates/](gates/) | Brutalist's gate reports on the master, plus one QC frame per beat |
| [tools/](tools/) | The scripts that drew the cards and assembled the film |

## Rebuild the film
See [BUILD-PROMPT.md](BUILD-PROMPT.md). It needs:
- a local Brutalist checkout;
- Python 3.13 with `kokoro-onnx` and Pillow;
- ffmpeg.

The `.mp4`, the narration MP3s and the work files are git-ignored; the film is stored on OneDrive only.
