# FRICTIONAL: Assignment 8 pitch

*Dated entries, recorded as the work happened. The entries tagged [AI-recorded] were written by Claude about what
happened in the session. Shriram's own reflection, if they add one, goes under its own heading.*

## 2026-11-24 23:00 EST: started with about an hour left [AI-recorded]
- **The schedule:** the five-day shape (brief, beats, film, gates, Frictional) collapsed into one evening. Shriram began
  the assignment at 23:00, with the deadline the same night.
- **The trade-off:** speed over the full Brutalist `godot-gamedev` pipeline. That pipeline needs Remotion scenes, an
  evidence ledger and new captures, and it took hours for A7.
- **What Claude did instead:**
  - reused real captures that already exist, each labelled with its revision;
  - drew a constructed card for everything that doesn't exist;
  - assembled with ffmpeg;
  - ran Brutalist's standalone gates (master, loudness, sharpness) on the master.
- **The cost:**
  - no new capture of the game at the current commit; the newest is `b50089b` (A7);
  - the film shows no title screen from a build, because no build exists.

## 2026-11-24 23:01: the choices came from Shriram, the sentences from Claude [AI-recorded]
- **Shriram chose four things:** the project (vertical slice), the role (generalist), the comparable games they have
  played (Outer Wilds, Twelve Minutes, The Forgotten City, Night in the Woods, Life is Strange), and "a mix" for why.
- **Claude drafted the rest:** the seven answers and the narration, from those choices and the repo's records.
- **Kept in check:** the honesty rule shaped the draft. Each "exists" item names a tag, and each "will" item is labelled
  proposed on screen. The difference from the comparables is stated as a target to time, not as a result.

## 2026-11-24 23:05: what the fact check changed [AI-recorded]
- **No export yet:** `godot/export_presets.cfg` doesn't exist, and no Godot export templates are installed. So the
  pitch can't say a build exists, and "export first" became both the first piece and the main risk.
- **Brutalist checkout:** it sits on an unborn branch named `configg` (`git log` fails), but its files and scripts run.
  I didn't touch it.
- **Comparison table:** the brief's "Profiling" row says only A6's particle on/off comparison exists. No whole-level
  profile was ever run, so the film calls profiling the weak spot.

## 2026-11-24 23:13: the film, its gates and one label fix [AI-recorded]
- **The film:** 3:36 at 3840×2160 and 24 fps.
- **Gates:** Brutalist's master, loudness (-20.29 LUFS, true peak -2.00 dBTP) and sharpness gates all pass. The reports
  are in `gates/`.
- **Not run:** GATE T and the render-integrity check. They live inside `./art final`, which needs the full reel
  structure that wasn't built.
- **The label fix:** B10's first label read "REAL CAPTURE · Movie Maker frame strips". It didn't say the strips are of
  the A7 preview scene, not of play. Claude relabelled it, re-rendered, and re-ran all three gates; all passed again.
  The SHA in README is the re-render's.

## Shriram's reflection, 2026-11-24
*Written by Shriram, paraphrased with ChatGPT (SOURCES.md), and placed unchanged except for two edits Shriram approved
on 2026-11-24 (marked [E1] and [E2]) so that the text credits Claude for what Claude did. Claude also turned the three
section titles into headings.*

### Working under time pressure

I started A8 much later than I should have, with roughly an hour left before the deadline. Ideally, I would have followed the full five-day workflow, but that wasn't realistic anymore. I had to prioritize getting a complete and honest pitch together instead of spending most of the remaining time on the production pipeline.

Claude reused the real gameplay captures from my earlier assignments rather than record new ones, and I agreed with that. **[E1]** I know this means the film doesn't show the latest version of the game, but I would rather clearly label the older footage than make it seem like something was newly captured.

### What I realized while preparing the pitch

One thing that stood out to me was the difference between building features and presenting the game as something someone could actually play. Across the earlier assignments, I had focused on getting individual systems working, like the shaders, particles, and animations. But when I started thinking about the pitch, I realized that having working features isn't the same as having a finished vertical slice.

The biggest example was the playable build. I had been working inside Godot, but I hadn't actually prepared an export. That became an obvious gap once I had to explain what someone could download and play. I also realized that my profiling evidence was mostly limited to the particle effects, rather than the performance of the entire level.

### My decisions and what I would change

I chose to present myself as a generalist because I've worked across different parts of this game rather than specializing in just one area. Games like Outer Wilds, Twelve Minutes, and The Forgotten City influenced what I wanted the experience to feel like, especially the idea of learning more through repeated events. But I don't want to claim that my game already achieves the same experience.

Claude helped turn my choices into the pitch and narration, but I still had to decide what the project should be presented as, and Claude checked the claims against the repository. **[E2]**

If I were doing this again, I would start with the export and a full-level performance check before working on the film. That way, the pitch could be built around a version someone could actually play. My main takeaway is that a convincing pitch isn't just about making the project look good. It also needs to be clear about what exists, what is still planned, and what evidence supports the claims.
