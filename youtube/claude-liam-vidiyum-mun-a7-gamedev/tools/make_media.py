#!/usr/bin/env python3
"""Conform audio + build the film's own media (no retiming of narration). Adapted from the A6 reel's make_media.py for A7.

  python3 tools/make_media.py [--only B04 ...]

* Log stills (evidence/terminal_*.png): lines copied verbatim from the recorded logs in logs/ and this reel's
  evidence/ (selected by substring; long lines wrapped, never truncated; nothing typed by hand). Header rows name the
  file. Rows of this film's capture log show selected columns, as labelled.
* Table stills (evidence/table_*.png): rows copied verbatim from CHANGE-BRIEF.md / TUNING.md / TEST-REPORT.md /
  startled.tres, located by anchor, with their line numbers.
* Annotated stills: evidence/sheet_sliced.png (cell lines over walk_sheet.png) and evidence/rig_parts.png (the two
  committed cutout PNGs), labelled as the film's annotation. Shriram's fixture strips are shown as committed.
* Movie-maker clips: capture/a7_play.avi (SCRIPTED INPUT, tools/capture_a7_play.gd), cut by frame range,
  played at the labelled speed. If narration outlasts the media, the last frame is held and labelled HELD FRAME.
Writes media/<B>.mp4 (exact frames), mp3/conformed/<B>.wav, actual_duration_s; resolves Remotion cue_fracs.
"""
import json, math, subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
FPS = 30
FONTS = REPO.parents[0] / 'brutalist.art/runtime/fonts'
MONO = str(FONTS / 'PT_Mono/PTMono-Regular.ttf')
BOLD = str(FONTS / 'Lato/static/Lato-Bold.ttf')
SYMBOLS = '/System/Library/Fonts/Supplemental/Arial Unicode.ttf'
FRAME_W, FRAME_H, FRAME_X, FRAME_Y = 3264, 1836, 288, 116
BG = '0x07080c'
DURATION_PATTERNS = ('BrutalistHesitantWriter', 'GodotDevWorkbench', 'GodotDesignFigure', 'GodotDesignBoard')

def sh(*cmd):
    subprocess.run([str(c) for c in cmd], check=True)

def dur(p):
    return float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', str(p)],
                                capture_output=True, text=True, check=True).stdout)

def frames_of(p):
    return int(subprocess.run(['ffprobe', '-v', 'error', '-count_frames', '-select_streams', 'v:0', '-show_entries',
                               'stream=nb_read_frames', '-of', 'csv=p=0', str(p)], capture_output=True, text=True, check=True).stdout.strip())

# ---------- verbatim text stills ----------
def text_png(rows, out, title, max_size=56):
    W, H = FRAME_W, FRAME_H
    im = Image.new('RGB', (W, H), (16, 17, 22))
    d = ImageDraw.Draw(im)
    tf = ImageFont.truetype(BOLD, 44)
    d.rectangle((0, 0, W, 86), fill=(36, 38, 46))
    d.text((40, 18), title, font=tf, fill=(235, 235, 240))
    size = min(max_size, int((H - 150) / max(len(rows), 1) / 1.32))
    f = ImageFont.truetype(MONO, size)
    fb = ImageFont.truetype(SYMBOLS, size)          # PT Mono has no ✓; draw that glyph from a fallback font
    # wrap long verbatim lines (continuations indented with '↳'), never truncate
    wrapped = []
    for t, col in rows:
        first = True
        while d.textlength(t, font=f) > W - 96:
            k = len(t)
            while d.textlength(t[:k], font=f) > W - 96:
                k -= 1
            sp = t.rfind(' ', 0, k)
            k = sp if sp > 20 else k
            wrapped.append((t[:k], col)); t = '    ' + t[k:].lstrip(); first = False
        wrapped.append((t, col))
    rows = wrapped
    size2 = min(size, int((H - 150) / max(len(rows), 1) / 1.32))
    if size2 < size:
        size = size2; f = ImageFont.truetype(MONO, size); fb = ImageFont.truetype(SYMBOLS, size)
    y = 120
    for t, col in rows:
        x = 48
        for k, part in enumerate(t.split('✓')):
            if k:
                d.text((x, y), '✓', font=fb, fill=col)
                x += d.textlength('✓', font=fb)
            d.text((x, y), part, font=f, fill=col)
            x += d.textlength(part, font=f)
        y += int(size * 1.32)
    im.save(REEL / out)
    print(f'text still {out}: {len(rows)} rows at {size} px', flush=True)

def colour(t):
    if t.startswith('=='):
        return (240, 190, 110)
    if t.startswith('('):
        return (150, 150, 160)
    if '[PASS]' in t or '-> PASS' in t:
        return (120, 220, 140)
    if 'FAIL' in t or 'SHADER ERROR' in t:
        return (240, 120, 110)
    return (225, 225, 230)

def pick(log, needles, first_only=()):
    """Lines of a recorded log that contain any needle, verbatim, in file order (needles in first_only: first hit only)."""
    out, seen = [], set()
    for l in (REPO / log).read_text().splitlines():
        for n in needles:
            if n in l and not (n in first_only and n in seen):
                out.append(l.rstrip()); seen.add(n); break
    return out

def text_rows(log, needles, first_only=()):
    return [(l, None) for l in pick(log, needles, first_only)]

RL = 'youtube/claude-liam-vidiyum-mun-a7-gamedev/'     # reel path relative to the repo (for pick / doc_rows)
WHITE = (225, 225, 230)

def doc_rows(rel, anchor, n, offset=0):
    lines = (REPO / rel).read_text().splitlines()
    hits = [i for i, l in enumerate(lines) if anchor in l]
    assert len(hits) == 1, (rel, anchor, len(hits))
    s = hits[0] + offset
    return s + 1, lines[s:s + n]

def block(rel, anchor, n, label, offset=0):
    s, rows = doc_rows(rel, anchor, n, offset)
    rng = f'line {s}' if n == 1 else f'lines {s}–{s + n - 1}'
    return [(f'== {rel} {rng} ({label})', colour('=='))] + [(r, WHITE) for r in rows]

def logrows(log, needles, label, first_only=()):
    return [(f'== {log}   ({label})', colour('=='))] + [(l, colour(l)) for l in pick(log, needles, first_only)]

CAPLOG = RL + 'evidence/a7_play_frames.txt'

def caprows(frames, cols=(0, 1, 2, 4, 8, 9)):
    """Rows of this film's per-frame capture log, by frame number; the selected columns, tab-joined as two spaces."""
    rows = [l.split('\t') for l in (REPO / CAPLOG).read_text().splitlines()]
    head, body = rows[0], {r[0]: r for r in rows[1:]}
    out = [('  '.join(head[c] for c in cols), (150, 150, 160))]
    for f in frames:
        r = body[str(f)]
        out.append(('  '.join(r[c] for c in cols), colour(r[2]) if r[2] != '-' else WHITE))
    return out

def make_text_stills():
    sub = 'logs/a7-mutations/subname.log'
    rows = (logrows('logs/a7-mutations/subname.diff.txt', ['-tracks/4/path', '+tracks/4/path'], 'the mutation, startled.tres only')
            + [('', WHITE)]
            + logrows(sub, ['is a value track', '[FAIL]', 'checks,', 'exit='], 'read-back on the mutated clip; selected lines', first_only=())
            + [('', WHITE), (f'== grep -n rotaton {sub}   (run for this film: every line that names it)', colour('=='))]
            + [(f'{i}:{l}', colour(l)) for i, l in enumerate((REPO / sub).read_text().splitlines(), 1) if 'rotaton' in l])
    # keep only the track-4 value-track PASS line from the 'is a value track' needle
    rows = [r for r in rows if not ('is a value track' in r[0] and 'rotaton' not in r[0])]
    text_png(rows, 'evidence/terminal_subname.png', 'Mutation 1: one misspelt subname   (recorded output, verbatim)', 56)

    r0 = 'logs/startled_r0_frames.log'
    rows = (logrows(r0, ['frame 9 |', 'frame 10 |', 'frame 11 |', 'frame 12 |'], "Shriram's FIXTURE run, Movie Maker 30 fps; log frames")
            + [('', WHITE)]
            + logrows('logs/test_a7_state_60fps.log', ['the clip ends and the flash ends'], 'state test, 60 fps; [clip end, flash end] frames')
            + [('', WHITE), (f"== {CAPLOG}   (this film's SCRIPTED INPUT capture, run 1; columns selected)", colour('=='))]
            + caprows([176, 177, 178, 179, 197, 198, 199, 200]))
    text_png(rows, 'evidence/terminal_clocks.png', 'Two clocks, measured   (log lines, verbatim)', 54)

    rows = []
    for log, lab in [('logs/test_a7_clips_readback_60fps.log', 'read-back, after r1'),
                     ('logs/test_a7_state_60fps.log', 'state, authority and edges'),
                     ('logs/a7-pins-before/test_a7_pins_60fps.log', 'pins on the pre-A7 code, worktree at daf0219'),
                     ('logs/a7-wired/test_a7_pins_60fps.log', 'pins after wiring')]:
        rows += logrows(log, ['checks,'], lab)
    rows.append((f'== {RL}evidence/rerun/*.log   (re-run for this film at b50089b: the godot command of scripts/run-test.sh)', colour('==')))
    for t in ('test_a7_pins', 'test_a7_clips_readback', 'test_a7_state'):
        rows += [(l, colour(l)) for l in pick(f'{RL}evidence/rerun/{t}_60fps.log', ['checks,'])]
    text_png(rows, 'evidence/terminal_counts.png', 'What the tests proved   (log lines, verbatim)', 54)
    s, lines = doc_rows('logs/a7-mutations/SUMMARY.txt', '1 subname', 10)
    rows = [(f'== logs/a7-mutations/SUMMARY.txt lines {s}–{s + 9}', colour('=='))] + [(l, colour(l)) for l in lines]
    rows.append(('', WHITE))
    rows += block('CLAUDE.md', '- A headless run advances clips and reads their structure.', 2, 'what headless cannot show')
    text_png(rows, 'evidence/terminal_mutations.png', 'Three mutations, the empty cache, and the limit   (verbatim)', 54)

    frames = []
    body = [l.split('\t') for l in (REPO / CAPLOG).read_text().splitlines()[1:]]
    seen36 = set()
    for r in body:
        f = int(r[0])
        if not 170 <= f <= 500:
            continue
        if r[1] != '-' and r[2] != '-' and 'close call' not in r[2]:
            frames.append(f)
        run = 1 if f < 300 else (2 if f < 420 else 3)
        if r[8] == '36.0' and run not in seen36:
            seen36.add(run); frames.append(f)
    text_png(caprows(sorted(frames), cols=(0, 1, 2, 4, 8, 9, 12)), 'evidence/terminal_runs.png',
             "Interrupts in each phase: this film's per-frame log   (rows verbatim, columns selected)", 54)


def log_clip(log, frame):
    """The preview log's line for `frame` (verbatim) and its clip / sheet fields."""
    for l in (REPO / log).read_text().splitlines():
        if l.startswith(f'frame {frame} |'):
            return l
    raise SystemExit(f'no frame {frame} in {log}')

def fixture_strip(out, title, rows, crop, note, tw=None):
    """rows: [(row label, dir, [png numbers], log)]; each tile labelled PNG N · log N+1 · <field from that log line>.
    Movie Maker's frameN.png shows log frame N+1 (coordinator's correction, checked here against the logs)."""
    W, H = FRAME_W, FRAME_H
    im = Image.new('RGB', (W, H), (16, 17, 22)); d = ImageDraw.Draw(im)
    d.rectangle((0, 0, W, 86), fill=(36, 38, 46))
    d.text((40, 14), title, font=ImageFont.truetype(BOLD, 56), fill=(235, 235, 240))
    x0, y0, x1, y1 = crop
    n = max(len(r[2]) for r in rows); gap = 14
    tw = (W - 80 - gap * (n - 1)) // n
    th = round(tw * (y1 - y0) / (x1 - x0))
    avail = H - 86 - 110 - len(rows) * (76 + 150)
    if th * len(rows) > avail:
        th = avail // len(rows); tw = round(th * (x1 - x0) / (y1 - y0))
    lf = ImageFont.truetype(BOLD, 60); cf = ImageFont.truetype(BOLD, 50)
    y = 110
    for rlabel, dr, pngs, log, field in rows:
        d.text((40, y), rlabel, font=lf, fill=(240, 190, 110)); y += 76
        x = 40
        for k in pngs:
            line = log_clip(log, k + 1)
            val = line.split(field)[1].split(')')[0].split('|')[0].strip() if field in line else '?'
            tile = Image.open(REPO / dr / f'frame{k:08d}.png').convert('RGB').crop(crop).resize((tw, th), Image.LANCZOS)
            im.paste(tile, (x, y))
            d.text((x, y + th + 8), f'PNG {k} · log {k + 1}', font=cf, fill=(200, 200, 210))
            d.text((x, y + th + 72), f'{field.strip()} {val}', font=cf, fill=(235, 235, 240))
            x += tw + gap
        y += th + 150
    nf = ImageFont.truetype(MONO, 50)
    while d.textlength(note, font=nf) > W - 80:
        nf = ImageFont.truetype(MONO, nf.size - 1)
    d.text((40, H - 80), note, font=nf, fill=(200, 200, 210))
    im.save(REEL / out)

def make_fixture_strips():
    S = (470, 220, 790, 610)
    note = 'Labels from the preview logs: PNG N shows log frame N+1 (clip frame k = log 11+k). The repo strip labels were one frame off.'
    fixture_strip('evidence/strip_r1b_boundaries.png', "FIXTURE · Shriram's strip at each phase boundary · captures/startled/r1b/",
                  [('startup 0-5 · active begins 6', 'captures/startled/r1b', [10, 13, 16, 22], 'logs/startled_r1b_frames.log', 'clip frame'),
                   ('recovery begins 18 · end 36', 'captures/startled/r1b', [28, 37, 45, 46], 'logs/startled_r1b_frames.log', 'clip frame')], S,
                  'Labels from logs/startled_r1b_frames.log: PNG N shows log frame N+1 (clip frame k = log 11+k). Current build (r1).')
    fixture_strip('evidence/compare_r0_r1_relabelled.png', "FIXTURE · Shriram's r0 and r1 frames, same clip frames, relabelled",
                  [('r0 · start key eases in (2.0)', 'captures/startled/r0', [10, 11, 14, 17, 29], 'logs/startled_r0_frames.log', 'clip frame'),
                   ('r1 · start key snaps out (0.4)', 'captures/startled/r1', [10, 11, 14, 17, 29], 'logs/startled_r1_frames.log', 'clip frame')], S, note)
    fixture_strip('evidence/walk_cycle_relabelled.png', "FIXTURE · Shriram's walk cycle frames · captures/walk/r0/",
                  [('one cycle, then the wrap', 'captures/walk/r0', [46, 52, 58, 64, 69], 'logs/walk_r0_frames.log', 'sheet frame')],
                  (440, 180, 1180, 640), 'Labels from logs/walk_r0_frames.log: PNG N shows log frame N+1; "sheet frame" is the WalkSheet cell shown.')

def make_table_stills():
    rows = (block('CHANGE-BRIEF.md', '| Phase | Frames (begins on)', 5, "Part D phase table, Shriram's")
            + [('', WHITE)]
            + block('CHANGE-BRIEF.md', '| Frame | Root position / scale | Waist rotation |', 6, 'Part D motion keys'))
    text_png(rows, 'evidence/table_phase.png', "Shriram's phase table and motion keys   (verbatim)", 54)
    rows = (block('godot/animations/startled.tres', 'tracks/2/path = NodePath("StartleRig/Root:position")', 2, 'Root position key times, as baked', offset=4)
            + [('', WHITE)]
            + logrows('logs/test_a7_clips_readback_60fps.log', ['StartleRig/Root:position key'], 'read-back: each key on its frame'))
    text_png(rows, 'evidence/table_keys.png', 'The key times built from it, read back   (verbatim)', 54)
    rows = (block('TUNING.md', "- **Claude's prediction, before the capture:**", 4, "r1 prediction, Claude's")
            + logrows('logs/startled_r0_frames.log', ['frame 14 |', 'frame 15 |'], 'r0, clip frames 3 and 4')
            + logrows('logs/startled_r1_frames.log', ['frame 14 |', 'frame 15 |'], 'r1, clip frames 3 and 4'))
    text_png(rows, 'evidence/table_tuning.png', "r1: Claude's prediction and the logs   (verbatim)", 54)
    rows = (block('TEST-REPORT.md', "- Claude's r0 reading flagged two things", 2, 'Claude against Shriram')
            + [('', WHITE)]
            + block('TUNING.md', "- **Shriram's verdict in play:**", 1, 'verdict'))
    text_png(rows, 'evidence/table_verdict.png', "The overruled reading and Shriram's verdict   (verbatim)", 56)

def make_strips():
    W, H = FRAME_W, FRAME_H
    art = REPO / 'godot/assets/art/hari'
    # the sheet, sliced 4 x 1 (film annotation over the committed PNG)
    sheet = Image.open(art / 'walk_sheet.png').convert('RGBA')
    im = Image.new('RGB', (W, H), (16, 17, 22)); d = ImageDraw.Draw(im)
    tf = ImageFont.truetype(BOLD, 60); lf = ImageFont.truetype(BOLD, 54); mf = ImageFont.truetype(MONO, 46)
    d.text((60, 40), 'walk_sheet.png · 1144 × 692 · hframes 4 × vframes 1 · cell 286 × 692 px', font=tf, fill=(235, 235, 240))
    k = 1.9
    sw, shh = round(sheet.width * k), round(sheet.height * k)
    x0, y0 = (W - sw) // 2, 150
    bg = Image.new('RGBA', (sw, shh), (58, 60, 70, 255))
    bg.alpha_composite(sheet.resize((sw, shh), Image.LANCZOS))
    im.paste(bg.convert('RGB'), (x0, y0))
    names = [('cell 0', 'walk_1 · contact'), ('cell 1', 'walk_2 · passing'), ('cell 2', 'walk_3 · contact'), ('cell 3', 'walk_4 · passing')]
    cw = 286 * k
    for i in range(5):
        x = round(x0 + i * cw)
        d.line((x, y0, x, y0 + shh), fill=(217, 119, 87), width=6)
    lf = ImageFont.truetype(BOLD, 62)
    for i, pair in enumerate(names):
        for j, n in enumerate(pair):
            tw = d.textlength(n, font=lf)
            d.text((round(x0 + i * cw + (cw - tw) / 2), y0 + shh + 18 + j * 74), n, font=lf, fill=(240, 190, 110))
    mf = ImageFont.truetype(MONO, 58)
    d.text((60, H - 84), 'Order: CHANGE-BRIEF.md:147, 152 · packed by scripts/pack_hari_walk.py · lines: this film',
           font=mf, fill=(200, 200, 210))
    im.save(REEL / 'evidence/sheet_sliced.png')
    # the rig's two parts (committed PNGs), apart and together
    legs = Image.open(art / 'startled_legs.png').convert('RGBA')
    torso = Image.open(art / 'startled_torso.png').convert('RGBA')
    both = legs.copy(); both.alpha_composite(torso)
    im = Image.new('RGB', (W, H), (16, 17, 22)); d = ImageDraw.Draw(im)
    k = 2.05
    pw, ph = round(legs.width * k), round(legs.height * k)
    gap = (W - 3 * pw) // 4
    labs = ['startled_legs.png', 'startled_torso.png', 'together, torso in front']
    lf = ImageFont.truetype(BOLD, 62)
    for i, img in enumerate([legs, torso, both]):
        x = gap + i * (pw + gap)
        bgp = Image.new('RGBA', (pw, ph), (58, 60, 70, 255)); bgp.alpha_composite(img.resize((pw, ph), Image.LANCZOS))
        im.paste(bgp.convert('RGB'), (x, 120))
        tw = d.textlength(labs[i], font=lf)
        d.text((x + (pw - tw) / 2, 120 + ph + 20), labs[i], font=lf, fill=(240, 190, 110))
    d.text((60, H - 84), 'Cut at the shirt hem (y 372), 10-row overlap: scripts/split_hari_startled.py:4-9',
           font=ImageFont.truetype(MONO, 58), fill=(200, 200, 210))
    im.save(REEL / 'evidence/rig_parts.png')

# ---------- captions ----------
def caption_png(path, text, held=False):
    im = Image.new('RGBA', (3840, 2160), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    y = FRAME_Y + FRAME_H + 22
    f = ImageFont.truetype(BOLD, 50)
    w = d.textlength(text, font=f)
    if w > FRAME_W - 40:
        f = ImageFont.truetype(BOLD, int(50 * (FRAME_W - 40) / w))
    d.text((FRAME_X, y), text, font=f, fill=(255, 255, 255, 255))
    if held:
        tag = 'HELD FRAME · last frame of the clip'
        tw = d.textlength(tag, font=f)
        d.rounded_rectangle((FRAME_X + FRAME_W - tw - 40, y - 12, FRAME_X + FRAME_W, y + 68), 14, fill=(217, 119, 87, 255))
        d.text((FRAME_X + FRAME_W - tw - 20, y), tag, font=f, fill=(255, 255, 255, 255))
    im.save(path)

FIT = (f"scale={FRAME_W}:{FRAME_H}:force_original_aspect_ratio=decrease:flags=lanczos,"
       f"pad={FRAME_W}:{FRAME_H}:(ow-iw)/2:(oh-ih)/2:color={BG},pad=3840:2160:{FRAME_X}:{FRAME_Y}:color={BG}")

def enc(out):
    return ['-r', FPS, '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '14', '-pix_fmt', 'yuv420p', out]

def crop_f(s):
    if 'crop' not in s:
        return ''
    x0, y0, x1, y1 = s['crop']
    return f'crop={x1 - x0}:{y1 - y0}:{x0}:{y0},'

def src_path(s):
    p = REPO / s['src']
    return p if p.exists() else REEL / s['src']

def build_own(b, total_frames):
    bid, shot = b['beat_id'], b['shot']
    work = REEL / '_qc/labels'; work.mkdir(parents=True, exist_ok=True)
    segs = shot['segments']
    clip_frames = {i: round((s['end_frame'] - s['start_frame']) / s['speed'])
                   for i, s in enumerate(segs) if s['kind'] == 'clip'}
    still_idx = [i for i, s in enumerate(segs) if s['kind'] == 'still']
    rest = max(total_frames - sum(clip_frames.values()), sum(round(segs[i].get('min', 2.0) * FPS) for i in still_idx))
    alloc, acc = {}, 0
    ws = [segs[i].get('w', 1.0) for i in still_idx]
    for k, i in enumerate(still_idx):
        n = rest - acc if k == len(still_idx) - 1 else round(rest * ws[k] / sum(ws))
        alloc[i] = n; acc += n
    parts, hold = [], 0
    for i, s in enumerate(segs):
        cap = work / f'{bid}-{i}.png'; caption_png(cap, s.get('label', shot['label']))
        part = work / f'{bid}-{i}.mp4'
        src = src_path(s)
        if s['kind'] == 'clip':
            n = clip_frames[i]
            # frames [start_frame, end_frame) of the 30 fps capture, slowed by the labelled factor (no retiming of speech)
            sh('ffmpeg', '-v', 'error', '-y', '-i', src, '-i', cap, '-filter_complex',
               f"[0:v]trim=start_frame={s['start_frame']}:end_frame={s['end_frame']},setpts=(PTS-STARTPTS)/{s['speed']},"
               f"fps={FPS},{crop_f(s)}{FIT}[g];[g][1:v]overlay=0:0,format=yuv420p[v]",
               '-map', '[v]', '-frames:v', n, *enc(part))
            got = frames_of(part)
            if got < n:
                hold += n - got
                tmp = work / f'{bid}-{i}-pad.mp4'
                sh('ffmpeg', '-v', 'error', '-y', '-i', part, '-vf', f'tpad=stop_mode=clone:stop={n - got}', *enc(tmp))
                tmp.replace(part)
        else:
            sh('ffmpeg', '-v', 'error', '-y', '-loop', '1', '-framerate', FPS, '-i', src, '-i', cap, '-filter_complex',
               f'[0:v]{crop_f(s)}{FIT}[g];[g][1:v]overlay=0:0,format=yuv420p[v]', '-map', '[v]', '-frames:v', alloc[i], *enc(part))
        parts.append(part)
    made = sum(frames_of(p) for p in parts)
    if made < total_frames:
        last = work / f'{bid}-last.png'
        sh('ffmpeg', '-v', 'error', '-y', '-sseof', '-0.1', '-i', parts[-1], '-frames:v', '1', '-update', '1', last)
        hp = work / f'{bid}-held.png'; caption_png(hp, '', held=True)
        held = work / f'{bid}-held.mp4'
        sh('ffmpeg', '-v', 'error', '-y', '-loop', '1', '-framerate', FPS, '-i', last, '-i', hp, '-filter_complex',
           '[0:v][1:v]overlay=0:0,format=yuv420p[v]', '-map', '[v]', '-frames:v', total_frames - made, *enc(held))
        parts.append(held); hold += total_frames - made
    lst = work / f'{bid}.txt'
    lst.write_text(''.join(f"file '{p}'\n" for p in parts))
    sh('ffmpeg', '-v', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', lst, '-c', 'copy', REEL / f'media/{bid}.mp4')
    return frames_of(REEL / f'media/{bid}.mp4'), hold

def resolve_cues(shot, total):
    rem = shot.get('remotion') or {}
    props = rem.get('props')
    if props is None or rem.get('pattern') not in DURATION_PATTERNS:
        return
    props['durationSeconds'] = total
    if 'cue_fracs' in props:
        props['cues'] = [{**{k: v for k, v in c.items() if k != 'frac'}, 'at': round(c['frac'] * total, 2)} for c in props['cue_fracs']]

def main():
    only = set(a for a in sys.argv[sys.argv.index('--only') + 1:] if not a.startswith('--')) if '--only' in sys.argv else None
    sheet_path = REEL / 'beat_sheet.json'
    sheet = json.loads(sheet_path.read_text())
    for d in ('mp3/conformed', 'media', '_qc/labels'):
        (REEL / d).mkdir(parents=True, exist_ok=True)
    make_text_stills()
    make_table_stills()
    make_strips()
    make_fixture_strips()
    for b in sheet['beats']:
        bid, shot = b['beat_id'], b['shot']
        if only and bid not in only:
            continue
        lead, tail = float(b.get('lead_silence_s', 0)), float(b.get('tail_hold_s', 0))
        speech_file = REEL / f'mp3/beat-{bid}.mp3'
        speech = dur(speech_file)
        frames = math.ceil((lead + speech + tail + (0.5 if shot.get('source') == 'own' else 0.3)) * FPS)
        if shot.get('source') == 'own':
            got, hold = build_own(b, frames)
            frames = max(frames, got)
            b['hold_s'] = round(hold / FPS, 3)
        total = frames / FPS
        wav = REEL / f'mp3/conformed/{bid}.wav'
        delay = round(lead * 1000)
        sh('ffmpeg', '-v', 'error', '-y', '-i', speech_file, '-af',
           f'aresample=48000,aformat=channel_layouts=stereo,adelay={delay}|{delay},apad', '-t', f'{total:.6f}',
           '-ar', '48000', '-c:a', 'pcm_s16le', wav)
        b['audio_file'] = f'mp3/conformed/{bid}.wav'
        b['speech_duration_s'] = round(speech, 3)
        b['actual_duration_s'] = total
        b['render_duration_s'] = total
        resolve_cues(shot, total)
        print(bid, frames, round(total, 2), round(speech, 2), b.get('hold_s', ''), flush=True)
    sheet_path.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + '\n')
    print('total', round(sum(b.get('actual_duration_s', 0) for b in sheet['beats']), 2))

if __name__ == '__main__':
    main()
