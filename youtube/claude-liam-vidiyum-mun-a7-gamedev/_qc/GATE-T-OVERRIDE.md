# GATE T override: APPLIED (GATE T only)

**Approval.** Shriram, 2026-11-22 ~20:25, answering the coordinator's question ("Approve the override for B11 and B13,
so the final 4K export can render?"): **"Approve override"**.

**Scope.** GATE T (`type_check.py`) only, for beats B11 and B13. `./art final` runs `type_check.py` and then
`compile.py`; this override runs the same `compile.py` command directly. Every gate inside compile.py (beat_lint,
gate_shape, approvals, Gate V / final_frame_check) still runs. If any of them fails, nothing is overridden.

**What was flagged** (the coordinator checked `_qc/gate-t/gt_B11.png` and `gt_B13.png` before asking):

| Beat | Flag(s) | What the flagged pixels are |
|---|---|---|
| B11 | min-size 35–36 px; contrast-local ~1.13:1; bbox-overlap | the SCRIPTED INPUT walk capture: villa windows and chairs, the deck tiles, Hari |
| B13 | min-size; contrast-local ~1.14:1; bbox-overlap | the SCRIPTED INPUT flinch capture: window chairs, Hari's shirt and hand, the deck, the game's own dialogue box |

The film's caption lines (white on black, below the frame) are outside every flagged box. The validator wasn't edited.
The other 20 beats pass GATE T.
