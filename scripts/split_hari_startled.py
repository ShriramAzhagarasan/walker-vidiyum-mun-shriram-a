#!/usr/bin/env python3
"""Split startled.png into the two cutout parts of Hari's StartleRig (A7, CHANGE-BRIEF Part D).

Both parts keep the full 296 x 692 canvas, so they line up exactly when drawn at the same place; only alpha differs.
- Torso: every row above the shirt hem (y < 372), plus the hanging right hand (x >= 215 and y < 400, a separate run
  of pixels down to y ~396), so the hand turns with the torso.
- Legs: every row from y = 362 down, except the hand. The 10 rows above the hem overlap the torso, so a lean never opens
  a gap; the rig draws the torso in front.
The waist pivot is at (134, 372): the body's horizontal centre at the hem. Needs Pillow. Run from the repository root:
    python3 scripts/split_hari_startled.py
"""
from pathlib import Path
from PIL import Image

ART = Path("godot/assets/art/hari")
HEM_Y = 372          # first row of jeans below the shirt
OVERLAP = 10         # legs start this many rows above the hem, hidden behind the torso
HAND_X = 215         # columns from here belong to the hanging right hand (body run ends at x 197)...
HAND_END_Y = 400     # ...down to here; below it the same columns are the right foot

src = Image.open(ART / "startled.png").convert("RGBA")
w, h = src.size
torso = Image.new("RGBA", (w, h), (0, 0, 0, 0))
legs = Image.new("RGBA", (w, h), (0, 0, 0, 0))
sp, tp, lp = src.load(), torso.load(), legs.load()
for y in range(h):
    for x in range(w):
        hand = x >= HAND_X and y < HAND_END_Y
        if y < HEM_Y or hand:
            tp[x, y] = sp[x, y]
        if y >= HEM_Y - OVERLAP and not hand:
            lp[x, y] = sp[x, y]
torso.save(ART / "startled_torso.png")
legs.save(ART / "startled_legs.png")
print(f"wrote startled_torso.png and startled_legs.png ({w}x{h}), hem {HEM_Y}, overlap {OVERLAP}, hand x >= {HAND_X}")
