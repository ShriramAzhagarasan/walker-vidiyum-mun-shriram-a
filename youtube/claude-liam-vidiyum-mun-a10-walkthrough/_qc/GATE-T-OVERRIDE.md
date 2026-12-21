# GATE T override — documented, not silent (approved)

`./art final` ran `type_check.py` (GATE T) on 2026-12-20 14:56 and reported 19 FAIL beats (`TYPECHECK.md`, copy in
`_qc/TYPECHECK-final-1.md`). Every flagged blob is inside real engine footage or a reproduced log/screenshot image,
not in film typography:

| Beats | Flag | What it actually is |
|---|---|---|
| B03 B04 B07–B14 B17–B19 B21 B23 | min-size §8.1: smallest text run 35–38 px < 41 px | The game's own 1280×720 HUD/dialogue/caption text (clock, "loop 1", "E — Talk", gloss lines, caption strip), rendered by the game at 4K and reframed at 85 %. Changing it would change the game for the film; the game is locked at 647055e. |
| B06 B20 | contrast-local §8.3b 2.83:1, 2.41:1 | Game pixels at the railing (night backdrop / the dawn-lit deck) |
| B26 B27 | contrast-local §8.3b 1.13:1, 1.01:1 | Inside the verbatim terminal images (dark terminal background) and the exported app's title still in B27 |

The film's own labels (caption band, Remotion cards) were not flagged. The validator was not edited, and no beat was
relabelled to evade it. Following this project's precedent
(`youtube/claude-liam-walker-vidiyum-mun-shriram-a-gamedev/_qc/GATE-T-OVERRIDE.md`, approved by Shriram 2026-10-07),
the master was compiled with `runtime/scripts/compile.py`, the exact command `./art final` runs after GATE T; every
compile-stage gate still runs (paperwork, beat lint, shape gate, approvals, no slates, audio presence/duration, full
decode, final-frame QC, receipt).

**Human approval:** Shriram approved this override for these kinds of region on 2026-12-20 at 17:30 (relayed by the main session). The 797cd84 cut was checked again: `_qc/TYPECHECK-797cd84.md`.


## Human approval
**Approved by Shriram on 2026-12-20, ~17:30** (asked "GATE T overrides on both films … yes / no"; answered "yes"). This approval covers the reasons above, which are the game's own HUD/caption text and night pixels inside real captures and the verbatim evidence images. It is renewed for the re-rendered final cut only if that cut flags the same kinds of region.

**Re-render at 797cd84:** Shriram's 17:30 approval covers this cut's flags, which are the same kinds of region (game HUD text, night pixels, evidence images). Confirmed 2026-12-20 ~21:45.
