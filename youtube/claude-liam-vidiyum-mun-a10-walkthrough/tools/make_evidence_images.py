#!/usr/bin/env python3
"""Render verbatim log lines as terminal-style evidence images for the two evidence beats.

Every line is copied from the named file and located by a substring (the script fails if a needle doesn't match
exactly one line). The only change: runs of 2+ spaces (column padding) are collapsed to two spaces, disclosed on the
image. Usage: python3 tools/make_evidence_images.py <gate dir, e.g. logs/run5-gate>
"""
import re, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

R = Path(__file__).resolve().parents[1]
REPO = R.parents[1]
GATE = sys.argv[1] if len(sys.argv) > 1 else 'logs/run5-gate'
FONTS = R.parents[2] / 'brutalist.art/runtime/fonts'

def font(names, size):
    for n in names:
        hit = next((f for f in FONTS.rglob('*.ttf') if n in f.name), None)
        if hit:
            return ImageFont.truetype(str(hit), size)
    return ImageFont.truetype('/System/Library/Fonts/Menlo.ttc', size)

MONO = font(['JetBrainsMono-Regular', 'IBMPlexMono-Regular', 'DejaVuSansMono.ttf'], 44)
MONO_B = font(['JetBrainsMono-Bold', 'IBMPlexMono-Bold', 'DejaVuSansMono-Bold'], 44)

def pick(rel, needles):
    lines = (REPO / rel).read_text(errors='replace').splitlines()
    out = []
    for nd in needles:
        hits = [l for l in lines if nd in l]
        if len(hits) != 1:
            raise SystemExit(f'{rel}: needle {nd!r} matched {len(hits)} lines')
        out.append(re.sub(r' {2,}', '  ', hits[0].rstrip()))
    return out

def render(path, blocks, width=3400, fs=44):
    global MONO, MONO_B
    MONO = ImageFont.truetype('/System/Library/Fonts/Menlo.ttc', fs); MONO_B = MONO
    lh, pad = int(fs * 1.41), 48
    rows = []
    for title, lines, hi in blocks:
        rows.append(('title', title))
        for i, l in enumerate(lines):
            rows.append(('hi' if i in hi else 'line', l))
        rows.append(('gap', ''))
    rows.append(('note', 'verbatim lines from the named files; only column padding collapsed to two spaces'))
    h = pad * 2 + lh * len(rows)
    im = Image.new('RGB', (width, h), (24, 27, 34))
    d = ImageDraw.Draw(im)
    y = pad
    for kind, text in rows:
        if kind == 'title':
            d.text((pad, y), '$ ' + text, font=MONO_B, fill=(139, 199, 243))
        elif kind == 'hi':
            d.rectangle((pad - 12, y - 6, width - pad + 12, y + lh - 10), fill=(70, 52, 40))
            d.text((pad, y), text, font=MONO_B, fill=(255, 214, 170))
        elif kind == 'line':
            d.text((pad, y), text, font=MONO, fill=(232, 236, 242))
        elif kind == 'note':
            d.text((pad, y), text, font=MONO, fill=(150, 160, 175))
        y += lh
    # nothing may be clipped at the right edge
    for kind, text in rows:
        w = d.textlength(('$ ' if kind == 'title' else '') + text, font=MONO_B)
        if w > width - 2 * pad:
            raise SystemExit(f'line too wide for {path.name}: {text[:60]}… ({w:.0f}px)')
    im.save(path)
    print('wrote', path.relative_to(R), im.size)

S = f'{GATE}/SUMMARY.txt'
prof = (REPO / 'evidence/a10/performance/profile_level.log').read_text().splitlines()
i = next(k for k, l in enumerate(prof) if '--- whole night' in l)
whole = [re.sub(r' {2,}', '  ', l.rstrip()) for l in (prof[i], prof[i + 1], prof[i + 4])]
render(R / 'evidence/tests_terminal.png', [
    (f'cat {S}   (selected lines)', pick(S, ['test_a10_save.gd', 'test_a10_goap_continue.gd',
                                            'test_a10_props.gd', 'audit_goap_continue.gd', 'starter        60        check_e1_planner',
                                            'overall:']), {3, 5}),
    ('grep -A6 "whole night" evidence/a10/performance/profile_level.log   (3 of the lines; measured at 647055e)', whole, {1, 2}),
])

render(R / 'evidence/export_terminal_text.png', width=2050, fs=31, blocks=[
    ('cat evidence/a10/export/REVISION.txt', pick('evidence/a10/export/REVISION.txt', ['revision']), {0}),
    ('cat evidence/a10/export/codesign.txt   (selected lines)',
     pick('evidence/a10/export/codesign.txt', ['Format=', 'Signature=']), {1}),
    ('cat evidence/a10/export/gatekeeper.txt', pick('evidence/a10/export/gatekeeper.txt', ['rejected']), {0}),
    ('grep Metal evidence/a10/export/launch-smoke.log', pick('evidence/a10/export/launch-smoke.log', ['Metal 4.0']), set()),
    ('grep "worst decision step within" evidence/a10/performance/cost_goap_run{1,2,3}.log',
     [pick(f'evidence/a10/performance/cost_goap_run{k}.log', ['A real worst decision step within'])[0] for k in (1, 2, 3)], set()),
])

# Exported app title (capture redone at 647055e), Movie Maker at its own 1280x720 window, beside the verbatim lines.
txt = Image.open(R / 'evidence/export_terminal_text.png')
shot = Image.open(R / 'evidence/export-title-frame.png').convert('RGB').resize((1280, 720))
W, H = 1280 + 40 + txt.width, max(txt.height, 720 + 80)
im = Image.new('RGB', (W, H), (24, 27, 34))
im.paste(shot, (0, 0)); im.paste(txt, (1320, 0))
d = ImageDraw.Draw(im)
d.text((8, 735), 'exported .app (' + (REPO / 'evidence/a10/export/REVISION.txt').read_text().split()[1] + '), its title screen', font=ImageFont.truetype('/System/Library/Fonts/Menlo.ttc', 30), fill=(232, 236, 242))
d.text((8, 775), 'Movie Maker, 1280x720 window, not upscaled', font=ImageFont.truetype('/System/Library/Fonts/Menlo.ttc', 26), fill=(150, 160, 175))
im.save(R / 'evidence/export_terminal.png'); print('wrote evidence/export_terminal.png', im.size)

# Observation -> revision cycle: the failing-first lines run 7b recorded (HANDOFF.md "Run 7b").
L = 'logs/run7b-see-fail-{}/godot_test_a10_layout_60fps.log'
def cut(lines, n=150):
    return [l if len(l) <= n else l[:n] + ' …[line cut]' for l in lines]
render(R / 'evidence/cycle_terminal.png', width=3400, fs=30, blocks=[
    ('grep FAIL ' + L.format('d'), pick(L.format('d'), ['[FAIL] (d) pause menu box centre']), {0}),
    ('grep FAIL ' + L.format('bcef') + '   (3 of the lines)',
     cut(pick(L.format('bcef'), ["[FAIL] (b) WarningLabel rect does not intersect", '[FAIL] (e-safe) caption queue empty after safe_dawn',
                             "[FAIL] (f) just after 1:40 Advay is NOT at ADVAY_AT_CAR"])), {0, 1, 2}),
    ('grep FAIL ' + L.format('a'), pick(L.format('a'), ['[FAIL] (a) overlay panel rect does not intersect']), {0}),
    ('grep -E "test_a10_layout|overall" logs/run7b-gate/SUMMARY.txt', pick('logs/run7b-gate/SUMMARY.txt', ['test_a10_layout.gd', 'overall:']), set()),
])
