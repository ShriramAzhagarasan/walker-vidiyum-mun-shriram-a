# GATE T override — documented, not silent (APPROVED by Shriram, 2026-12-20 17:30, as relayed by the main session)

`./art final` ran `type_check.py` (GATE T) on 2026-12-20 15:35 and blocked with 10 FAIL beats. One was the film's own
text (B23: the ExecutedData note had 24 words, over the 12-word limit); it was **fixed at the source** (note shortened to
11 words, beat re-rendered). The re-run at 15:45 (`_qc/TYPECHECK-final.md`) reports 9 FAIL beats, every flagged blob
inside real engine footage or an evidence image, not in film typography:

| Beats | Flag | What the flagged pixels are |
|---|---|---|
| B07 B09 B10 B19 | min-size §8.1: smallest text run 35–38 px < 41 px | The game's own 1280×720 HUD / F9 overlay / dialogue / caption text in the same-build scripted capture (647055e), rendered at 4K and reframed at 85 %. Changing it would change the locked game. B12, B13, B25 (same caption band) pass, so the band itself is not the flagged text. |
| B03 B17 B18 B15B | contrast-local §8.3b 1.01–1.16:1 (+ bbox-overlap) | Inside the capture frames and look-check stills shown in GodotDesignFigure (blob boxes lie within the image box, y ≈ 116–1581 at 4K): night deck, title art, caption strips. |
| B14 | contrast-local §8.3b 1.44:1 | Inside the verbatim terminal image (dark terminal background). |

The validator was not edited and no beat was relabelled to evade it. Following this project's precedents
(`youtube/claude-liam-vidiyum-mun-a7-gamedev/_qc/GATE-T-OVERRIDE.md`, approved by Shriram 2026-11-22, and Film 1's
`claude-liam-vidiyum-mun-a10-walkthrough/_qc/GATE-T-OVERRIDE.md`), the master is compiled with
`runtime/scripts/compile.py $REEL --height 2160 --fps 30 --out $REEL/exports/landscape`, the exact command `./art final`
runs after GATE T; every compile-stage gate still runs (paperwork, beat lint, shape gate, approvals, no slates,
audio presence/duration, full decode, final-frame QC, receipt).

**Human approval:** approved by Shriram at 17:30 on 2026-12-20, relayed to this agent by the main session (the approval itself is in the main session's record, not written by this agent). It covers the documented scope: captured game pixels and evidence images only; any new film-text failure must still be fixed at the source.


## Human approval
**Approved by Shriram on 2026-12-20, ~17:30** (asked "GATE T overrides on both films … yes / no"; answered "yes"). This approval covers the reasons above, which are the game's own HUD/caption text and night pixels inside real captures and the verbatim evidence images. It is renewed for the re-rendered final cut only if that cut flags the same kinds of region.

## Final render at 797cd84 (2026-12-20 21:42, `_qc/TYPECHECK-final.md`)
11 FAIL beats: the 9 above (same kind), plus two beats added after the 17:30 approval, flagged the same way:
- **B18B** contrast-local 1.06:1, blob at (1132,870)–(1240,906) inside the run-9 look-check still (dark game pixels).
- **B21C** contrast-local 1.10:1, blob at (1742,822)–(1811,853) inside the AI concept art image.
No film text was flagged (B26B, the new text board, passes). These two are in the approved scope (pixels inside evidence
images), but they postdate the approval; the main session may want Shriram to confirm they are covered.

**Extended by Shriram on 2026-12-20, ~21:45** ("yes the gate t approval covers them too"): the approval also covers the two beats added after 17:30, B18B (look-check still) and B21C (concept art), flagged the same way.
