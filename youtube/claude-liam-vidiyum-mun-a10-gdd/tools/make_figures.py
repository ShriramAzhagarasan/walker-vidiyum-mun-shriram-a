#!/usr/bin/env python3
"""Draw the film's explanatory figures and verbatim-log images (Pillow, 3300 px wide, Claude palette).

Every figure encodes a relation stated in a named file; the source is printed on the figure.
Dashed outline = proposed (not built). Solid = built. Fill colour is never the only cue: each box carries its label.
Terminal images copy lines verbatim from the named file (located by substring; a needle must match exactly one
line). Only change: runs of 2+ spaces collapsed to two, and lines longer than the image are wrapped with a
leading '  > ' (disclosed on the image).

  python3 tools/make_figures.py [gate dir, default logs/run5-gate]
"""
import re, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

R = Path(__file__).resolve().parents[1]
REPO = R.parents[1]
GATE = sys.argv[1] if len(sys.argv) > 1 else 'logs/run9c-gate'
FONTS = R.parents[2] / 'brutalist.art/runtime/fonts'
OUT = R / 'figures'
OUT.mkdir(exist_ok=True)

def F(name, size):
    hit = next((f for f in FONTS.rglob('*.ttf') if f.name == name), None)
    if hit is None:
        raise SystemExit(f'font {name} not found')
    return ImageFont.truetype(str(hit), size)

SERIF = lambda s: F('EBGaramond-Medium.ttf', s)
SERIF_B = lambda s: F('EBGaramond-Medium.ttf', s)
SANS = lambda s: F('Lato-Regular.ttf', max(s, 46))
SANS_B = lambda s: F('Lato-Bold.ttf', max(s, 46))
MONO = lambda s: F('PTMono-Regular.ttf', s)

BG = (255, 253, 248)
INK = (61, 57, 41)
SOFT = (115, 112, 95)
LINE = (169, 156, 135)
ACC = (217, 119, 87)        # the one terracotta accent
TESTED = (220, 230, 214)
IMPL = (240, 223, 190)
PEND = (232, 215, 206)
PROP = (255, 253, 248)
W = 3300


ARROWF = {}
def _af(font):
    sz = font.size
    if sz not in ARROWF:
        ARROWF[sz] = ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Unicode.ttf', int(sz * 1.25))
    return ARROWF[sz]

def tl(d, t, font):
    """textlength with '→' drawn as a vector arrow (Lato has no arrow glyph)."""
    parts = t.split('→')
    return sum(d.textlength(p, font=font) for p in parts) + (len(parts) - 1) * font.size * 1.0

def dt(d, xy, t, font, fill):
    x, y = xy
    parts = t.split('→')
    top = d.textbbox((0, 0), 'x', font=font)
    ym = y + (top[1] + top[3]) / 2
    for i, p in enumerate(parts):
        d.text((x, y), p, font=font, fill=fill)
        x += d.textlength(p, font=font)
        if i < len(parts) - 1:
            s_ = font.size
            d.line((x + s_ * 0.12, ym, x + s_ * 0.78, ym), fill=fill, width=max(3, s_ // 14))
            d.polygon([(x + s_ * 0.88, ym), (x + s_ * 0.62, ym - s_ * 0.17), (x + s_ * 0.62, ym + s_ * 0.17)], fill=fill)
            x += s_ * 1.0

def canvas(h):
    im = Image.new('RGB', (W, h), BG)
    return im, ImageDraw.Draw(im)

def dashed_rect(d, box, color, width=5, dash=26, gap=16, r=0):
    x0, y0, x1, y1 = box
    for (a, b, horiz, fixed) in ((x0, x1, True, y0), (x0, x1, True, y1), (y0, y1, False, x0), (y0, y1, False, x1)):
        p = a
        while p < b:
            q = min(p + dash, b)
            if horiz:
                d.line((p, fixed, q, fixed), fill=color, width=width)
            else:
                d.line((fixed, p, fixed, q), fill=color, width=width)
            p = q + gap

def box(d, xy, label, sub='', fill=TESTED, dashed=False, fsize=50, ssize=40, accent=False, align='center'):
    x0, y0, x1, y1 = xy
    if dashed:
        d.rounded_rectangle(xy, 18, fill=PROP)
        dashed_rect(d, xy, LINE)
    else:
        d.rounded_rectangle(xy, 18, fill=fill, outline=ACC if accent else LINE, width=8 if accent else 4)
    f, fs = SANS_B(fsize), SANS(ssize)
    lines = [(label, f)] + [(s, fs) for s in sub.split('\n') if s]
    hs = [d.textbbox((0, 0), t, font=ff)[3] - d.textbbox((0, 0), t, font=ff)[1] for t, ff in lines]
    total = sum(hs) + 14 * (len(lines) - 1)
    y = (y0 + y1) / 2 - total / 2
    for (t, ff), h in zip(lines, hs):
        w = tl(d, t, ff)
        if w > (x1 - x0) - 30:
            raise SystemExit(f'text too wide for box: {t!r} ({w:.0f} > {x1 - x0 - 30})')
        x = (x0 + x1) / 2 - w / 2 if align == 'center' else x0 + 28
        dt(d, (x, y - d.textbbox((0, 0), t, font=ff)[1]), t, ff, INK)
        y += h + 14

def arrow(d, a, b, color=INK, width=6, head=24):
    import math
    d.line((a, b), fill=color, width=width)
    ang = math.atan2(b[1] - a[1], b[0] - a[0])
    p1 = (b[0] - head * math.cos(ang - 0.45), b[1] - head * math.sin(ang - 0.45))
    p2 = (b[0] - head * math.cos(ang + 0.45), b[1] - head * math.sin(ang + 0.45))
    d.polygon([b, p1, p2], fill=color)

def text(d, xy, t, font, fill=INK, anchor='la'):
    if '→' in t and anchor == 'la':
        return dt(d, xy, t, font, fill)
    assert '→' not in t, t
    d.text(xy, t, font=font, fill=fill, anchor=anchor)

def source(d, h, t):
    pass   # sources are printed by the film's figure caption (props.source), large enough to read

def legend(d, x, y):
    items = [('tested', TESTED, False), ('implemented', IMPL, False), ('human decision pending', PEND, False), ('proposed (dashed)', PROP, True)]
    for lab, col, dash in items:
        if dash:
            d.rounded_rectangle((x, y, x + 60, y + 44), 8, fill=PROP)
            dashed_rect(d, (x, y, x + 60, y + 44), LINE, width=4, dash=12, gap=8)
        else:
            d.rounded_rectangle((x, y, x + 60, y + 44), 8, fill=col, outline=LINE, width=3)
        text(d, (x + 76, y + 22), lab, SANS(38), INK, 'lm')
        x += 100 + d.textlength(lab, font=SANS(38)) + 50

def save(im, name):
    p = OUT / f'{name}.png'
    im.save(p)
    print('wrote', p.relative_to(R), im.size)

# ---- B04 core loop: built (2 nights) vs designed (about 8) ------------------------------------------
def fig_loop():
    im, d = canvas(1190)
    text(d, (40, 40), 'Built: one night, as loop_state.gd runs it', SERIF_B(64))
    ys, ye = 150, 400
    steps = [('8:00 PM', "Amma's call\nsave progress"), ('1:20 AM', 'overhear\n→ KNOW_SELVAM'), ('12:00 AM', 'Advay plans\n(silent)'),
             ('1:40 AM', 'Advay acts\nloop 1: keys'), ('5:50 AM', 'dawn')]
    order = [0, 2, 1, 3, 4]   # clock order: 8 PM, midnight, 1:20, 1:40, dawn
    x, bw, gap = 40, 560, 85
    centers = []
    for i in order:
        t, s = steps[i]
        box(d, (x, ys, x + bw, ye), t, s, fill=TESTED, fsize=52, ssize=42, accent=(i == 3))
        centers.append(x + bw)
        x += bw + gap
    for i in range(4):
        x1 = 40 + (i + 1) * (bw + gap) - gap
        arrow(d, (x1 + 8, (ys + ye) / 2), (x1 + gap - 8, (ys + ye) / 2))
    dx = 40 + 4 * (bw + gap)
    # outcomes
    box(d, (dx - 640, 520, dx - 40, 700), 'crash', 'Advay committed\n→ loop N+1 after 4 s', fill=TESTED, fsize=50, ssize=40)
    box(d, (dx, 520, dx + bw, 700), 'safe dawn', '→ end card\n(EN + Tamil)', fill=TESTED, fsize=50, ssize=40)
    arrow(d, (dx + bw / 2, ye + 6), (dx - 340, 512))
    arrow(d, (dx + bw / 2, ye + 6), (dx + bw / 2, 512))
    # loop-back
    d.line((dx - 640, 610, 340, 610), fill=INK, width=6)
    arrow(d, (340, 610), (340, ye + 12))
    text(d, (380, 600), 'knowledge + phone notes carry over; flags, keys, clock, planner reset', SANS(40), INK, 'ls')
    text(d, (40, 790), 'Designed (GAME-BIBLE §6–8): about eight nights, each starting later', SERIF_B(58))
    x = 40
    for lab in ['8:00', '8:10', '8:25', '8:45', '9:10', '9:40 …']:
        dashed = lab != '8:00'
        box(d, (x, 870, x + 470, 1010), lab + ' PM', 'loop 1–2 built' if not dashed else 'proposed', fill=TESTED, dashed=dashed, fsize=48, ssize=38)
        x += 530
    legend(d, 40, 1060)
    source(d, 1190, 'Sources: godot/autoload/loop_state.gd (via GDD §4); GDD §8 and GAME-BIBLE §6. Solid = built and tested; dashed = proposed.')
    save(im, 'loop')

# ---- B08 GOAP ----------------------------------------------------------------------------------------
def fig_goap():
    im, d = canvas(1190)
    text(d, (40, 40), 'Advay plans from what he believes', SERIF_B(64))
    # beliefs
    box(d, (40, 150, 860, 560), 'Beliefs at midnight', 'keys_with_mani: true\nmani_loyal: false\nat_car: false\nhas_keys: false',
        fill=TESTED, fsize=50, ssize=44, align='left')
    text(d, (40, 610), 'keys_holder = "car" is read', SANS(40), SOFT)
    text(d, (40, 660), 'as "with Mani" (A9 D.1, Shriram)', SANS(40), SOFT)
    # goal drive_off plan
    text(d, (980, 160), 'Goal: drive_off', SANS_B(50))
    x = 980
    for name, c in (('WalkToCar', 1), ('DemandKeysFromMani', 2), ('Drive', 1)):
        w = 380 if name != 'DemandKeysFromMani' else 640
        box(d, (x, 230, x + w, 380), name, f'cost {c}', fill=TESTED, fsize=46, ssize=40)
        if name != 'Drive':
            arrow(d, (x + w + 6, 305), (x + w + 54, 305))
        x += w + 60
    text(d, (x - 40, 305), '= 4', SANS_B(56), INK, 'lm')
    text(d, (980, 440), 'Loop 1, 1:40: demand works → keys to Advay → departure committed → crash at dawn', SANS(42))
    # loop 2
    text(d, (980, 560), 'Loop 2, inside the same 1:40 event:', SANS_B(50))
    box(d, (980, 630, 1520, 790), 'Demand refused', 'Mani keeps the keys', fill=TESTED, fsize=46, ssize=40)
    arrow(d, (1526, 710), (1600, 710))
    box(d, (1606, 630, 2186, 790), 'learns', 'mani_loyal: true', fill=TESTED, fsize=46, ssize=42)
    arrow(d, (2192, 710), (2266, 710))
    box(d, (2272, 630, 2790, 790), 'plan invalid', 'replan', fill=TESTED, fsize=46, ssize=40)
    arrow(d, (2796, 710), (2866, 710))
    box(d, (2872, 630, 3260, 790), 'SulkOnDeck', 'save_face · cost 1', fill=TESTED, fsize=44, ssize=36, accent=True)
    text(d, (980, 870), 'Uniform-cost forward search; equal costs resolve by action order, so every run picks the same plan.', SANS(42))
    text(d, (980, 930), 'TakeKeysFromCar (cost 1) exists only in Exercise 1\'s fixture, as the competing route.', SANS(42), SOFT)
    legend(d, 40, 1060)
    source(d, 1190, 'Sources: godot/ai/advay_ai.gd, goap_planner.gd; design/briefs/CHANGE-BRIEF-A9.md D.1 (Shriram\'s rules and decisions); GDD M4. After Orkin, GDC 2006.')
    save(im, 'goap')

# ---- B15 systems ownership ---------------------------------------------------------------------------
def fig_systems():
    im, d = canvas(1190)
    text(d, (40, 40), 'One owner per system; presentation only reads', SERIF_B(64))
    box(d, (40, 170, 1100, 560), 'LoopState (autoload)', 'night clock · loop · keys · knowledge\nsignals: loop_started, keys_exchanged,\nadvay_arrived, dawn_crash, safe_dawn …',
        fill=TESTED, fsize=52, ssize=40)
    box(d, (120, 660, 560, 900), 'advay_ai', 'GOAP planner\nreset each loop', fill=TESTED, fsize=48, ssize=38)
    box(d, (600, 660, 1040, 900), 'progress', 'save store\nPart C + Rev. 2', fill=TESTED, fsize=48, ssize=38)
    arrow(d, (340, 562), (340, 654)); arrow(d, (820, 562), (820, 654))
    text(d, (40, 960), 'owned by LoopState: no new autoload', SANS(40), SOFT)
    box(d, (1240, 170, 2100, 440), 'Story (autoload)', "sole writer of Hari's shown state\n10 states · dialogue.json", fill=TESTED, fsize=50, ssize=40)
    box(d, (1240, 520, 2100, 760), 'SoundBank (autoload)', 'listens to LoopState\n5 SFX · 2 music loops', fill=TESTED, fsize=50, ssize=40)
    box(d, (2300, 170, 3260, 560), 'slice.gd + HUD', 'reads LoopState and Story\nnever writes game state', fill=IMPL, fsize=50, ssize=40)
    box(d, (2300, 660, 3260, 900), 'F9 overlay', 'reads the planner\noff by default', fill=TESTED, fsize=50, ssize=40)
    arrow(d, (1106, 300), (1234, 300)); arrow(d, (1106, 600), (1234, 640))
    text(d, (1170, 270), 'signals', SANS(34), SOFT, 'ms')
    arrow(d, (2106, 300), (2294, 300), SOFT, 5)
    text(d, (2200, 270), 'read by', SANS(34), SOFT, 'ms')
    box(d, (1240, 840, 2100, 1000), 'Collision layers', 'not audited (Q9)', dashed=True, fsize=46, ssize=40)
    legend(d, 40, 1060)
    source(d, 1190, 'Source: GDD §7 table (owners, signals, reset and save ownership), checked against godot/autoload/, godot/ai/, godot/logic/progress_store.gd.')
    save(im, 'systems')

# ---- B16 world: two look-check stills ----------------------------------------------------------------
def fig_world():
    a = Image.open(REPO / 'evidence/a10/look-run5/driveway_suv.png').convert('RGB')
    b = Image.open(REPO / 'evidence/a10/look-run5/railing_fence_shrine.png').convert('RGB')
    w = (W - 60) // 2
    h = round(w * 720 / 1280)
    im, d = canvas(h + 140)
    im.paste(a.resize((w, h), Image.LANCZOS), (0, 0))
    im.paste(b.resize((w, h), Image.LANCZOS), (w + 60, 0))
    f = SANS_B(42)
    text(d, (10, h + 20), 'driveway_suv.png: the A3 Blender SUV in the slice', f)
    text(d, (w + 70, h + 20), 'railing_fence_shrine.png: the shrine and fence are paint', f)
    text(d, (10, h + 80), 'LOOK-CHECK STILLS · Claude, build run 5, 1280×720, enlarged · not gameplay footage', SANS(38), SOFT)
    save(im, 'world')

# ---- B19 features: stacked bars ----------------------------------------------------------------------
def fig_features():
    rows = [l for l in (REPO / 'GDD.md').read_text().splitlines() if re.match(r'\| F\d+[a-z]? ', l)]
    cells = [[c.strip() for c in l.strip('|').split('|')] for l in rows]
    N = len(cells); NC = sum(c[2] == 'CORE' for c in cells); NF = N - NC
    order = [('tested', TESTED, False), ('partly tested', 'PART', False), ('implemented', IMPL, False), ('human decision pending', PEND, False), ('proposed', PROP, True)]
    known = {k for k, _, _ in order}
    assert all(c[3] in known for c in cells), sorted({c[3] for c in cells} - known)
    def counts(scope=None):
        return [sum(1 for c in cells if (scope is None or c[2] == scope) and c[3] == k) for k, _, _ in order]
    im, d = canvas(1190)
    text(d, (40, 40), f'{N} features, one label each', SERIF_B(64))
    x0, x1 = 520, 3220
    unit = (x1 - x0) / N
    for j, (lab, sc) in enumerate(((f'All {N}', None), (f'CORE {NC}', 'CORE'), (f'FULL {NF}', 'FULL'))):
        y = 210 + j * 260
        text(d, (40, y + 85), lab, SANS_B(56), INK, 'lm')
        x = x0
        for (k, col, dash), n in zip(order, counts(sc)):
            if n == 0:
                continue
            w = n * unit
            bx = (x, y, x + w - 6, y + 170)
            if dash:
                d.rectangle(bx, fill=PROP); dashed_rect(d, bx, LINE)
            elif col == 'PART':
                d.rectangle(bx, fill=TESTED); dashed_rect(d, bx, INK, width=5)
            else:
                d.rectangle(bx, fill=col, outline=LINE, width=3)
            t = str(n)
            if w > 70:
                text(d, ((bx[0] + bx[2]) / 2, y + 85), t, SANS_B(54), INK, 'mm')
            else:
                text(d, ((bx[0] + bx[2]) / 2, y - 8), t, SANS_B(48), INK, 'ms')
            x += w
    text(d, (520, 990), 'CORE = what the one finished level needs (A8 pitch §5 + the A10 decisions).  FULL = the rest of the bible.', SANS(40))
    if any(c[3] == 'partly tested' for c in cells):
        text(d, (520, 1050), '"partly tested" (dark dashed outline) is the GDD\'s own label for F20: some of the night\'s timeline is shown and tested, the rest proposed.', SANS(40), SOFT)
    legend(d, 40, 1060)
    source(d, 1190, 'Counted by Claude from the 82 F-rows of GDD §14 (Status column); matches the GDD\'s own "Label counts" line.')
    save(im, 'features')

# ---- B27 open questions chips ------------------------------------------------------------------------
def fig_open():
    im, d = canvas(1190)
    text(d, (40, 40), 'Where the document stops deciding', SERIF_B(64))
    g = (REPO / 'GDD.md').read_text()
    sec = g[g.index('## 18. Open questions'):g.index('## Appendix A')]
    dids = re.findall(r'^- \*\*(D\d+)\*\*', sec, re.M)
    resolved = set(re.findall(r'^- \*\*(D\d+)\*\*[^\n]*\*\*resolved', sec, re.M))
    hids = re.findall(r'^- \*\*(H\d+)\*\*', sec, re.M)
    qids = sorted(set(re.findall(r'\b(Q\d+)\b', sec[sec.index('**Open design questions:**'):])), key=lambda q: int(q[1:]))
    groups = [('Discrepancies, bible vs build', dids, PEND),
              ('Human decisions pending (Shriram)', hids, PEND),
              ('Open design questions', qids, PROP)]
    print('  §18 ids:', len(dids), len(hids), len(qids), 'resolved', sorted(resolved))
    y = 170
    for title, ids, col in groups:
        text(d, (40, y), title + f'  ·  {len(ids)}', SANS_B(50))
        y += 80
        x = 40
        for i in ids:
            bx = (x, y, x + 165, y + 120)
            if i in resolved:
                d.rounded_rectangle(bx, 14, fill=TESTED, outline=LINE, width=3)
                text(d, ((bx[0] + bx[2]) / 2, y + 150), 'resolved', SANS(34), SOFT, 'mm')
            elif col == PROP:
                d.rounded_rectangle(bx, 14, fill=PROP); dashed_rect(d, bx, LINE, dash=16, gap=10)
            else:
                d.rounded_rectangle(bx, 14, fill=col, outline=ACC if i == 'H1' else LINE, width=8 if i == 'H1' else 3)
            text(d, ((bx[0] + bx[2]) / 2, y + 60), i, SANS_B(48), INK, 'mm')
            x += 183
        y += 190
    text(d, (40, 950), 'e.g. D1: the bible\'s loop 2 is "a trap" (Muthu drowns); the build ends loop 2 at a safe dawn.  H1: approve or revise this GDD.', SANS(40))
    source(d, 1190, 'Source: GDD §18 (D1–D9, H1–H17, Q1–Q9). None of these is closed by a test.')
    save(im, 'open')

# ---- B28 acceptance tests grid -----------------------------------------------------------------------
def fig_accept():
    rows = [l for l in (REPO / 'GDD.md').read_text().splitlines() if re.match(r'\| AT\d\d ', l)]
    assert len(rows) == 20
    im, d = canvas(1190)
    text(d, (40, 40), 'Twenty acceptance tests; results only where a log exists', SERIF_B(64))
    x, y = 40, 180
    for i, l in enumerate(rows):
        c = [s.strip() for s in l.strip('|').split('|')]
        has = '*no result*' not in l
        bx = (x, y, x + 300, y + 300)
        if has:
            d.rounded_rectangle(bx, 16, fill=TESTED, outline=LINE, width=3)
        else:
            d.rounded_rectangle(bx, 16, fill=PROP); dashed_rect(d, bx, LINE)
        text(d, (x + 150, y + 90), c[0], SANS_B(56), INK, 'mm')
        text(d, (x + 150, y + 180), 'result' if has else 'no result', SANS(40), INK if has else SOFT, 'mm')
        req = c[1] if len(c[1]) <= 14 else ', '.join(c[1].split(', ')[:2]) + ' …'
        text(d, (x + 150, y + 240), req, SANS(32), SOFT, 'mm')
        x += 322
        if i == 9:
            x, y = 40, 540
    text(d, (40, 930), 'AT13–AT20 need a human or a run nobody has done yet: the exported app played, a second Mac, VoiceOver,', SANS(40))
    text(d, (40, 985), 'the mouse, a stranger\'s first 60 s, a fresh clone, the music crossfade, Advay watched in play.', SANS(40))
    source(d, 1190, 'Source: GDD Appendix A (20 rows; 12 with a result from a log or recorded measurement, 8 "no result").')
    save(im, 'accept')

# ---- B23/B25 pitch ledger table ----------------------------------------------------------------------
LEDGER = [
    ('A macOS desktop export, opened by someone other than me.', 'Changed', 'Sajeev opened it on his own Mac (Dec 20) and played to the end, with one hint.', 'DELIVERED · human check', TESTED),
    ('On-screen controls in the first minute.', 'Delivered', 'Controls line on the title, built from the bindings. A stranger\'s first 60 s: not timed.', 'IMPLEMENTED · 60 s PENDING', IMPL),
    ('A whole-level profile on the M1 Pro, with the machine and the numbers.', 'Delivered', 'One scripted night, windowed 720p: p99 12.1 ms. GPU time not captured.', 'DELIVERED · MEASURED', TESTED),
    ('Polish that turns the slice into a finished level.', 'Changed', 'Menus, save, the Blender SUV. Shrine + fence stay in the showcase. Look checks pending.', 'CHANGED, as predicted', IMPL),
    ('A test report a stranger can rerun against the build\'s commit.', 'Delivered', 'TEST-REPORT A10; clean-clone rehearsal 37/37, git status empty. Tag clone after tagging.', 'DELIVERED · tag clone next', TESTED),
    ('"No save system" (from Out)', 'Changed', 'Loop progress saved under Part C + Rev. 2; test_a10_save 132/132.', 'CHANGED · TESTED', TESTED),
]

def wrap(d, t, font, width):
    words, lines, cur = t.split(), [], ''
    for w_ in words:
        nxt = (cur + ' ' + w_).strip()
        if d.textlength(nxt, font=font) <= width:
            cur = nxt
        else:
            lines.append(cur); cur = w_
    lines.append(cur)
    return lines

def _p99():
    prof = (REPO / 'evidence/a10/performance/profile_level.log').read_text().splitlines()
    i = next(k for k, l in enumerate(prof) if '--- whole night' in l)
    return float(re.search(r'p99\s+([\d.]+)', prof[i + 1]).group(1))

def fig_ledger(focus, name, ledger=None):
    ledger = [list(r) for r in (ledger or LEDGER)]
    ledger[2][2] = f'One scripted night, windowed 720p: p99 {_p99():.1f} ms. GPU time not captured.'
    m = re.search(r'test_a10_save\.gd: (\d+) checks, (\d+) failed', (REPO / GATE / 'SUMMARY.txt').read_text())
    ledger[5][2] = f'Loop progress saved under Part C + Rev. 2; test_a10_save {int(m.group(1)) - int(m.group(2))}/{m.group(1)}.'
    im, d = canvas(1190)
    cols = [(40, 1010, 'A8 "will exist"'), (1030, 1400, 'Shriram predicted'), (1420, 2600, 'What happened (record)'), (2620, 3260, 'Status now')]
    for x0, x1, h in cols:
        text(d, (x0 + 14, 50), h, SANS_B(44))
    d.line((40, 112, 3260, 112), fill=INK, width=4)
    y = 122
    rh = 156
    for i, (item, pred, what, status, col) in enumerate(ledger):
        dim = i not in focus
        row = Image.new('RGB', (W, rh), BG)
        rd = ImageDraw.Draw(row)
        rd.rectangle((40, 4, 3260, rh - 8), fill=(250, 246, 238) if not dim else BG)
        f = SANS(38)
        for (x0, x1, _), t in zip(cols, (item, pred, what)):
            fb = SANS_B(40) if t == pred else f
            for k, ln in enumerate(wrap(rd, t, fb, x1 - x0 - 28)[:3]):
                rd.text((x0 + 14, 18 + k * 48), ln, font=fb, fill=INK)
        sx0, sx1 = cols[3][0], cols[3][1]
        rd.rounded_rectangle((sx0 + 6, 8, sx1, rh - 12), 14, fill=col, outline=LINE, width=3)
        sl = wrap(rd, status, SANS_B(38), sx1 - sx0 - 40)[:2]
        y0 = (rh - 4) / 2 - len(sl) * 26
        for k, ln in enumerate(sl):
            rd.text((sx0 + 24, y0 + k * 52), ln, font=SANS_B(38), fill=INK)
        rd.line((40, rh - 4, 3260, rh - 4), fill=LINE, width=2)
        if dim:   # never below ~40 % (legibility contract)
            row = Image.blend(row, Image.new('RGB', row.size, BG), 0.55)
        im.paste(row, (0, y))
        y += rh
    source(d, 1190, 'Items: pitch/PROJECT-BRIEF.md "Will exist" (+ "Out"). Predictions: CHANGE-BRIEF Part E (Shriram\'s). Outcomes: HANDOFF.md, evidence/a10/, PERFORMANCE.md, logs.')
    save(im, name)

# ---- terminal images ----------------------------------------------------------------------------------
def pick(rel, needles):
    lines = (REPO / rel).read_text(errors='replace').splitlines()
    out = []
    for nd in needles:
        hits = [l for l in lines if nd in l]
        if len(hits) != 1:
            raise SystemExit(f'{rel}: needle {nd!r} matched {len(hits)} lines')
        out.append(re.sub(r' {2,}', '  ', hits[0].rstrip()))
    return out

def terminal(name, blocks, size=40, h=1190):
    mono, pad, lh = MONO(size), 46, int(size * 1.42)
    im = Image.new('RGB', (W, h), (24, 27, 34))
    d = ImageDraw.Draw(im)
    maxw = W - 2 * pad
    rows = []
    for title, lines, hi in blocks:
        rows.append(('title', '$ ' + title))
        for i, l in enumerate(lines):
            first = True
            while l:
                n = len(l)
                while d.textlength(('' if first else '  > ') + l[:n], font=mono) > maxw:
                    n -= 1
                rows.append(('hi' if i in hi else 'line', ('' if first else '  > ') + l[:n]))
                l, first = l[n:], False
    # disclosure (verbatim; padding collapsed; '  > ' = wrapped) is printed in the film's figure caption
    if pad * 2 + lh * len(rows) > h:
        raise SystemExit(f'{name}: {len(rows)} rows do not fit in {h}px')
    y = pad
    for kind, t in rows:
        if kind == 'title':
            d.text((pad, y), t, font=mono, fill=(139, 199, 243))
        elif kind == 'hi':
            d.rectangle((pad - 12, y - 4, W - pad + 12, y + lh - 8), fill=(70, 52, 40))
            d.text((pad, y), t, font=mono, fill=(255, 214, 170))
        elif kind == 'line':
            d.text((pad, y), t, font=mono, fill=(232, 236, 242))
        elif kind == 'note':
            d.text((pad, y), t, font=mono, fill=(150, 160, 175))
        y += lh
    im.save(OUT / f'{name}.png')
    print('wrote', f'figures/{name}.png', im.size, len(rows), 'rows')

def fig_audit():
    a = f'{GATE}/godot_audit_goap_continue_60fps.log'
    txt = (REPO / a).read_text()
    same, diff = txt.count(' == | '), txt.count(' != | ')
    short = a.split('/')[-1]
    terminal('audit', [
        (f'grep -c " == | " {short}', [str(same)], set()),
        (f'grep -c " != | " {short}', [str(diff)], {0}),
        (f'grep -e "(c) signals" -e "(d) state" -e "(e) notes after" -e RESULT {short}', pick(a, [
            '(c) signals during loop 2:',
            '(d) state matches fresh continue(b) ==',
            '(e) notes after reload match straight notes ==',
            'RESULT: audit_goap_continue.gd']), {1, 2, 3}),
    ], size=50)

def fig_export():
    sha = [l.strip() for l in (REPO / 'evidence/a10/export/SHA256.txt').read_text().splitlines() if 'Vidiyum Mun.zip' in l]
    terminal('export', [
        ('grep "Mun.zip" SHA256.txt', sha, {0}),
        ('grep -e Format= -e Signature= codesign.txt', pick('evidence/a10/export/codesign.txt', ['Format=', 'Signature=']), {1}),
        ('cat gatekeeper.txt', pick('evidence/a10/export/gatekeeper.txt', ['rejected']), {0}),
        ('grep Metal launch-smoke.log', pick('evidence/a10/export/launch-smoke.log', ['Metal 4.0']), set()),
        ('grep dialogue.json pack-listing.txt', pick('evidence/a10/export/pack-listing.txt', ['data/dialogue.json']), set()),
    ], size=50)

# ---- B18 story: three frames from the same-build scripted capture run-A -------------------------------
def fig_story():
    import json, subprocess
    logs = {k: R / f'capture/run-{k}-inputs.jsonl' for k in 'AB'}
    if not all(p.exists() for p in logs.values()):
        print('  story: capture not copied yet; skipped'); return
    ev = {k: [json.loads(l) for l in p.read_text().splitlines() if l.strip()] for k, p in logs.items()}
    def at(k, event, **m):
        for e in ev[k]:
            if e['event'] == event and all(e.get(a) == b for a, b in m.items()):
                return e['t']
        return None
    want = [('A', 'caption', {'id': 'A2'}, 1.8, '10:30 beat: Advay mocks Vastav'),
            ('A', 'caption', {'id': 'M2'}, 2.0, 'Midnight: Selvam humiliates Advay'),
            ('A', 'caption', {'id': 'B3'}, 1.6, '4:45 beat: Krish burns his arm'),
            ('A', 'caption', {'id': 'C1'}, 1.6, '5:25 beat: Advay drives Krish'),
            ('A', 'crash_card', {}, 2.0, '5:50 AM: the stakes card'),
            ('B', 'caption', {'id': 'S1'}, 1.6, 'Loop 2: Manikandan drives')]
    picks = [(k, t + off, lab) for k, evn, m, off, lab in want if (t := at(k, evn, **m)) is not None]
    if len(picks) < 5:   # Revision 4 capture: the three beats that exist
        picks = [(k, t + off, lab) for k, evn, m, off, lab in [
            ('A', 'caption', {'id': 'M2'}, 2.0, 'Midnight: Selvam humiliates Advay (M2); F9 shows the reason'),
            ('A', 'crash_card', {}, 2.0, '5:50 AM: the stakes card'),
            ('A', 'caption', {'id': 'T1s'}, 1.6, 'Loop 2: Hari remembers (T1s)')] if (t := at(k, evn, **m)) is not None]
        boxes = [(0, 0, 1990, 1119), (2050, 0, 1240, 520), (2050, 600, 1240, 520)]
    else:
        boxes = [(c * 1100, r * 600, 1060, 530) for r in range(2) for c in range(3)]
    im, d = canvas(1190)
    for i, ((k, ts, lab), (x, y, w, h)) in enumerate(zip(picks, boxes)):
        fr = R / f'work/story_{i}.png'
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', f'{ts:.3f}', '-i', str(R / f'capture/run-{k}.mp4'), '-frames:v', '1', str(fr)], check=True)
        sw = round(h * 16 / 9)
        im.paste(Image.open(fr).convert('RGB').resize((sw, h), Image.LANCZOS), (x, y))
        lab2 = f'{lab} · run-{k} {ts:.0f} s'
        f = SANS_B(40)
        while d.textlength(lab2, font=f) > max(w, sw):
            lab2 = lab2[:-2]
        d.text((x + 4, y + h + 10), lab2, font=f, fill=INK)
    save(im, 'story')

def fig_vision():
    import json, subprocess
    cap, log = R / 'capture/run-A.mp4', R / 'capture/run-A-inputs.jsonl'
    if not (cap.exists() and log.exists()):
        print('  vision: capture not copied yet; skipped'); return
    ev = [json.loads(l) for l in log.read_text().splitlines() if l.strip()]
    t0 = next(e['t'] for e in ev if e['event'] == 'scene') + 9.0
    fr = R / 'work/vision.png'
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', f'{t0:.3f}', '-i', str(cap), '-frames:v', '1', str(fr)], check=True)
    a = Image.open(fr).convert('RGB')
    h = 1100
    w = round(h * 16 / 9)
    im, d = canvas(h + 90)
    im.paste(a.resize((w, h), Image.LANCZOS), ((W - w) // 2, 0))
    text(d, ((W - w) // 2 + 6, h + 22), f'Frame from the same-build scripted capture run-A, t = {t0:.1f} s: 8 PM on the deck, loop 1, the call from Amma', SANS(40), SOFT)
    save(im, 'vision')

# ---- B15b inspect-and-revise: before (73ff5e7 frames) vs after (final captures) -----------------------
REVISE = [  # label, before png, take, after-time rule, crop box (x, y, w, h) at 3840x2160
    ('F9 panel over the dialogue', 'runB_t58_full.png', 'B', ('route', 'loop 2: Ask about Selvam', 1.9), (0, 1240, 2600, 920)),
    ('Warning over the subtitle', 'runD_t5_full.png', 'D', (None, None, 5.0), (1100, 1000, 1640, 820)),
    ('Controls line: half the walk keys', 'runA_t5_full.png', 'A', (None, None, 5.0), (240, 1930, 3360, 170)),
]
def fig_revise():
    import json, subprocess
    before_sha = (R / 'evidence/before-7b/capture-sha256-73ff5e7.txt').read_text()
    now = (R / 'evidence/capture-sha256.txt').read_text() if (R / 'evidence/capture-sha256.txt').exists() else before_sha
    final = now != before_sha
    im, d = canvas(1190)
    colx = [0, 900, 2120]
    text(d, (colx[1], 10), 'Before: Film 1 footage at 73ff5e7', SANS_B(44))
    text(d, (colx[2], 10), 'After: run 7b, the final build' if final else 'After: (final capture pending)', SANS_B(44))
    def hint(path):
        e = next(json.loads(l) for l in path.read_text().splitlines() if '"event":"title"' in l)
        return e['controls_hint'].split('   ·   ')[0]
    for i, (lab, bpng, take, rule, (cx, cy, cw, ch)) in enumerate(REVISE):
        y0 = 90 + i * 370
        text(d, (colx[0], y0 + 40), lab, SANS_B(46))
        if take == 'A':   # the controls line, verbatim from each take's input log (legible, exact)
            text(d, (colx[0], y0 + 110), "from each take's input log", SANS(40), SOFT)
            text(d, (colx[1], y0 + 60), hint(R / 'evidence/before-7b/run-A-inputs-73ff5e7.jsonl'), MONO(54))
            if final:
                h2 = hint(R / 'capture/run-A-inputs.jsonl')
                parts, line, yy = h2.split(' / '), '', y0 + 30
                for k, tok in enumerate(parts):
                    cand = (line + ' / ' + tok) if line else tok
                    if d.textlength(cand, font=MONO(54)) > 1150:
                        text(d, (colx[2], yy), line + ' /', MONO(54)); yy += 72; line = tok
                    else:
                        line = cand
                text(d, (colx[2], yy), line, MONO(54))
            continue
        b = Image.open(R / 'evidence/before-7b' / bpng).convert('RGB').crop((cx, cy, cx + cw, cy + ch))
        sc = min(1180 / cw, 330 / ch)
        im.paste(b.resize((round(cw * sc), round(ch * sc)), Image.LANCZOS), (colx[1], y0))
        if final:
            ev = [json.loads(l) for l in (R / f'capture/run-{take}-inputs.jsonl').read_text().splitlines() if l.strip()]
            evn, step, off = rule
            t = off if evn is None else next(e['t'] for e in ev if e['event'] == evn and str(e.get('step', '')).startswith(step)) + off
            fr = R / f'work/revise_{i}.png'
            subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', f'{t:.3f}', '-i', str(R / f'capture/run-{take}.mp4'), '-frames:v', '1', str(fr)], check=True)
            a = Image.open(fr).convert('RGB').crop((cx, cy, cx + cw, cy + ch))
            im.paste(a.resize((round(cw * sc), round(ch * sc)), Image.LANCZOS), (colx[2], y0))
    save(im, 'revise')

# ---- B21b roadmap: GDD §19's mermaid level plan, redrawn (proposed = dashed) ----------------------------
def fig_roadmap():
    g = (REPO / 'GDD.md').read_text()
    if '## 19. Roadmap' not in g:
        print('  roadmap: no §19; skipped'); return
    im, d = canvas(1190)
    text(d, (40, 30), "Shriram's level plan (GDD §19), redrawn: proposed, not a map of the build", SERIF_B(60))
    chain = [('Entrance gate', ''), ('Front driveway', 'SUV, Manikandan,\nPerumal'), ('Main hall', 'party, DJ, open bar,\n10–15 guests'),
             ('Back: pool deck', 'built, as the slice'), ('Path down', ''), ('Beach', 'rock, fence, boats;\nthe fight'), ('Village side', 'Selvam, the\nfishermen, Muthu')]
    bw, gap, y0, y1 = 420, 42, 520, 800
    xs = [20 + i * (bw + gap) for i in range(len(chain))]
    for i, ((lab, sub), x) in enumerate(zip(chain, xs)):
        built = lab.startswith('Back')
        box(d, (x, y0, x + bw, y1), lab, sub, fill=TESTED, dashed=not built, fsize=46, ssize=40, accent=built)
        if i:
            d.line((xs[i - 1] + bw + 4, (y0 + y1) / 2, x - 4, (y0 + y1) / 2), fill=INK, width=6)
    hx = xs[2]
    box(d, (hx, 160, hx + bw, 330), 'First floor', 'locked rooms', dashed=True, fsize=46, ssize=40)
    box(d, (hx + 40, 370, hx + bw - 40, 470), 'Stairs', '', dashed=True, fsize=44, ssize=40)
    d.line((hx + bw / 2, 330, hx + bw / 2, 370), fill=INK, width=6); d.line((hx + bw / 2, 470, hx + bw / 2, y0), fill=INK, width=6)
    text(d, (20, 880), 'Depends on: new geometry, collisions and camera zones · generated art + Shriram\'s dialogue for each guest ·', SANS(44))
    text(d, (20, 945), 'a drink-effect screen shader Shriram writes · five licensed tracks · the fight staged as a scene.', SANS(44))
    text(d, (20, 1040), 'Solid = built today (the slice compresses the driveway SUV and the pool into one deck). Dashed = proposed (F84–F92).', SANS(40), SOFT)
    save(im, 'roadmap')

def _band(im, d, x, y, w, h, text_):
    band = Image.new('RGB', (w, 120), (20, 20, 28)); im.paste(band, (x, y + h - 120))
    a, b = text_.split(' · NOT')
    d.text((x + 14, y + h - 116), a, font=SANS_B(44), fill=(255, 253, 248))
    d.text((x + 14, y + h - 60), 'NOT' + b, font=SANS_B(44), fill=(255, 253, 248))

def fig_concept():
    names = [('a10-concept-fence-fight.png', 'Midnight: the fence fight (F87)'), ('a10-concept-nets-fire.png', '4:45: the nets fire (F87)'),
             ('a10-concept-hall-party.png', 'The hall party (F84, F88, F91)')]
    if not all((REPO / 'design/concept' / n).exists() for n, _ in names):
        print('  concept: missing'); return
    im, d = canvas(1190)
    w = 1060; h = round(w * 768 / 1344)
    for i, (n, lab) in enumerate(names):
        x = i * 1120
        im.paste(Image.open(REPO / 'design/concept' / n).convert('RGB').resize((w, h), Image.LANCZOS), (x, 120))
        _band(im, d, x, 120, w, h, 'AI CONCEPT ART · PROPOSED · NOT IN THE GAME')
        text(d, (x + 4, 120 + h + 20), lab, SANS_B(44))
    text(d, (0, 30), 'Generated with FLUX.2 [klein] 4B for the §19 roadmap; none of this is in the build (design/concept/README.md)', SANS(44), SOFT)
    text(d, (0, 1060), 'Shriram asked for an AI "gameplay video"; it was declined because it would misrepresent the build. He chose stage + concept art.', SANS(42), SOFT)
    save(im, 'concept')

def fig_playtest():
    a = REPO / 'evidence/a10/look-run9/guests_ingame.png'
    if not a.exists():
        print('  playtest: missing'); return
    im, d = canvas(1190)
    ha = 1040; wa = round(ha * 16 / 9)
    x = (W - wa) // 2
    im.paste(Image.open(a).convert('RGB').resize((wa, ha), Image.LANCZOS), (x, 0))
    text(d, (x, ha + 30), 'guests_ingame.png: Nila, KK, Lakshmi aunty, Disha (Revision 7, run 9) · LOOK-CHECK STILL, not gameplay footage', SANS(42), SOFT)
    save(im, 'playtest')

if __name__ == '__main__':
    fig_loop(); fig_goap(); fig_systems(); fig_world(); fig_features(); fig_open(); fig_accept()
    fig_ledger({0, 1, 2}, 'ledger1'); fig_ledger({3, 4, 5}, 'ledger2')
    fig_audit(); fig_export(); fig_story(); fig_vision(); fig_revise(); fig_roadmap(); fig_concept(); fig_playtest()
