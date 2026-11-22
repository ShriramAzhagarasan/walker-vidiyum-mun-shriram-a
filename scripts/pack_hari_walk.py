#!/usr/bin/env python3
"""Pack Hari's four walk frames into one 4x1 sprite sheet (A7, CHANGE-BRIEF Part B).

Cell 286 x 692 px, frame order walk_1..walk_4, each frame centred horizontally in its cell without resizing
(offsets 2, 17, 0, 17 px). The frames are already "centred on legs, feet 4 px above bottom" (ASSET-LOG.md), so
centring keeps the feet registered. Needs Pillow. Run from the repository root:
    python3 scripts/pack_hari_walk.py
"""
from pathlib import Path
from PIL import Image

ART = Path("godot/assets/art/hari")
CELL_W, CELL_H = 286, 692
FRAMES = ["walk_1.png", "walk_2.png", "walk_3.png", "walk_4.png"]
OUT = ART / "walk_sheet.png"

sheet = Image.new("RGBA", (CELL_W * len(FRAMES), CELL_H), (0, 0, 0, 0))
for i, name in enumerate(FRAMES):
    frame = Image.open(ART / name).convert("RGBA")
    w, h = frame.size
    assert h == CELL_H and w <= CELL_W, f"{name} is {w}x{h}, does not fit a {CELL_W}x{CELL_H} cell"
    offset = (CELL_W - w) // 2
    sheet.paste(frame, (i * CELL_W + offset, 0))
    print(f"cell {i}: {name} {w}x{h}, offset {offset} px")
sheet.save(OUT)
print(f"wrote {OUT} {sheet.size[0]}x{sheet.size[1]}")
