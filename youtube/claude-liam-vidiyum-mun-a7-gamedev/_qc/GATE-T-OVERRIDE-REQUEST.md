# GATE T override: REQUESTED, NOT APPLIED (needs Shriram's approval)

`type_check.py` (GATE T, which `./art final` runs before `compile.py`) reports **2 FAIL beats out of 22: B11 and B13**
(`TYPECHECK.md`, `_qc/typecheck.log`, 2026-11-22 ~20:05). No final export has been written; the validator was not
edited; no override was applied.

Both beats' flagged blobs are inside the **SCRIPTED INPUT Movie Maker capture** of the real game (`capture/a7_play.avi`),
on the mid-beat frame type_check samples (boxes in magenta: `_qc/gate-t/gt_B11.png`, `gt_B13.png`). Located with
type_check's own blob functions: every flagged run sits at y 725–1598 of the 4K frame, inside the capture panel
(y 116–1952), not in the film's caption band (y ≥ 1974).

| Beat | Flags | What the flagged pixels are |
|---|---|---|
| B11 | min-size 35 px; contrast-local 1.13:1; bbox-overlap | the villa windows / chairs and the marble deck behind Hari walking right (capture rows ~D held) |
| B13 | min-size 36 px; contrast-local 1.14:1; bbox-overlap | the same windows and deck, run 3 of the flinch (recovery), HUD dialogue box |

The checker's fixes (larger font, ink on cream, backing plate) can't apply to captured game pixels without altering
the evidence. Every film-made label, code view, board and log still passes (20 of 22 beats PASS); two film-text flags
found on the way (B18 card text, B11 sheet-annotation footer) were fixed in the film, not overridden.

Precedent: the A5 and A6 films (`../claude-liam-vidiyum-mun-a6-gamedev/_qc/GATE-T-OVERRIDE.md`), same kind of flags on
captured pixels, approved by Shriram.

**If Shriram approves**, the command (from `$B`, with the Python 3.13 shim on PATH; every other gate inside compile.py,
including Gate V / final_frame_check, still runs):
```
PATH=<scratchpad>/bin:$PATH python3 runtime/scripts/compile.py $REEL --height 2160 --fps 30 --out $REEL/exports/landscape
```
Note: with this machine's default `python3` (Homebrew 3.15, no Pillow/numpy), `./art final` would print "GATE T skipped
— missing deps" and compile anyway. That silent skip is not an approval; the shim keeps GATE T running.
