#!/usr/bin/env python3
"""Author beat_sheet.json for "Vidiyum Mun: The Design, Against the Build" (godot-gdd, walker mode, A10 Film 2).

Resolved, not typed:
  * GDD excerpts are located by an anchor substring (must match exactly one line) and copied verbatim with their
    one-based line numbers (verify_gdd.py re-checks them against GDD.md);
  * gameplay clip ranges come from the A10 walkthrough's same-build captures, copied into capture/ with their input
    logs (t = frame / 30). Before the final takes exist, the walkthrough's headless dry-run logs are used for
    PLANNING ONLY (metadata.planning_only = true);
  * figures are drawn by tools/make_figures.py and embedded as JPEG data URIs;
  * the capacities beat reads tools/capacities.json (draft until Shriram's wording arrives).
Re-running keeps measured audio fields for beats whose narration did not change.

  python3 tools/author_sheet.py
"""
import base64, io, json, sys
from pathlib import Path
from PIL import Image

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
WT = REPO / 'youtube/claude-liam-vidiyum-mun-a10-walkthrough'
sys.path.insert(0, str(REEL / 'tools'))
from source_snapshot import snapshot  # noqa: E402

import os
GATE = os.environ.get("GATE", "logs/run9c-gate")
TITLE = "Vidiyum Mun: The Design, Against the Build"
SLUG = "claude-liam-vidiyum-mun-a10-gdd"
TOPIC = "WALKER · GODOT GDD · A10"
BUILD, _rows = snapshot(REPO)
REVF = REEL / 'evidence/game-revision.txt'
import re as _re
_m = _re.search(r'godot last changed: ([0-9a-f]{7,40})', REVF.read_text()) if REVF.exists() else None
REV = _m.group(1)[:7] if _m else 'unset'
GDD = (REPO / 'GDD.md').read_text().splitlines()
RUNS = sum('exit=' in l for l in (REPO / GATE / 'SUMMARY.txt').read_text().splitlines())
_U = 'zero one two three four five six seven eight nine'.split()
RUNS_W = ('thirty' if RUNS < 40 else 'forty') + ('' if RUNS % 10 == 0 else '-' + _U[RUNS % 10])
assert 30 <= RUNS < 50, RUNS
README_GK = 'Open Anyway' in (REPO / 'README.md').read_text()
GDD_F80_PROPOSED = any(l.startswith('| F80 ') and '| proposed |' in l for l in GDD)
_ONES = 'zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen'.split()
_TENS = 'x x twenty thirty forty fifty sixty seventy eighty ninety'.split()
def words(n):
    if n >= 100:
        h, r = divmod(n, 100)
        return _ONES[h] + ' hundred' + ('' if r == 0 else ' and ' + words(r))
    return _ONES[n] if n < 20 else _TENS[n // 10] + ('' if n % 10 == 0 else '-' + _ONES[n % 10])

import collections as _co
FROWS = [[c.strip() for c in l.strip('|').split('|')] for l in GDD if _re.match(r'\| F\d+[a-z]? ', l)]
FC = _co.Counter(c[3] for c in FROWS)
FCORE = _co.Counter(c[3] for c in FROWS if c[2] == 'CORE')
_lc = next(l for l in GDD if l.startswith('**Label counts'))
_m2 = _re.search(r'proposed (\d+) · implemented (\d+) · tested (\d+) · human decision pending (\d+)', _lc)
SUMMARY_LAGS = bool(_m2) and (int(_m2.group(1)), int(_m2.group(2)), int(_m2.group(3)), int(_m2.group(4))) != (FC['proposed'], FC['implemented'], FC['tested'], FC['human decision pending'])
_sec18 = '\n'.join(GDD[next(i for i, l in enumerate(GDD) if l.startswith('## 18.')):next(i for i, l in enumerate(GDD) if l.startswith('## Appendix A'))])
D_IDS = _re.findall(r'^- \*\*(D\d+)\*\*', _sec18, _re.M)
D_RES = _re.findall(r'^- \*\*(D\d+)\*\*[^\n]*\*\*resolved', _sec18, _re.M)
H_IDS = _re.findall(r'^- \*\*(H\d+)\*\*', _sec18, _re.M)
Q_IDS = sorted(set(_re.findall(r'\b(Q\d+)\b', _sec18[_sec18.index('**Open design questions:**'):])))

CORE_PCT = round(100 * sum(FCORE.values()) / len(FROWS))
_cw = _re.search(r'it was \d+ / \d+ = (\d+) %', next(l for l in GDD if l.startswith('**CORE ratio')))
CORE_WAS = int(_cw.group(1)) if _cw else 0
_CH = {}
for _l in (REPO / GATE / 'SUMMARY.txt').read_text().splitlines():
    _mm = _re.search(r'(\w+)\.gd: (\d+) checks, (\d+) failed', _l)
    if _mm and _l.startswith('godot'):
        _CH[_mm.group(1)] = f"{int(_mm.group(2)) - int(_mm.group(3))}/{_mm.group(2)}"
def CH(name):
    return _CH[name]

F79_DONE = any(l.startswith('| F79 ') and '| tested |' in l for l in GDD)
CAP = json.loads((REEL / 'tools/capacities.json').read_text())
STORY = json.loads((REEL / 'tools/story_state.json').read_text())
REV4 = STORY['rev4_gated']
FIXED7B = STORY.get('run7b_fixed', False)
LABEL = "SCRIPTED-INPUT CAPTURE · real engine · keyboard events · not a playtest · reused from Film 1"

# ---- gameplay ranges (same event logic as the walkthrough film, so the clips are the same actions) ----
TAKES = {'A': 'run-A', 'B': 'run-B', 'C': 'run-C', 'D': 'run-D'}
EV, SRC, FINAL = {}, {}, True
for k, take in TAKES.items():
    p = REEL / f'capture/{take}-inputs.jsonl'
    if not p.exists():
        p = WT / f'capture/dry-{k}-inputs.jsonl'
        FINAL = False
    SRC[k] = str(p.relative_to(REPO))
    EV[k] = [json.loads(l) for l in p.read_text().splitlines() if l.strip()]
if not FINAL:
    print('PLANNING ONLY: final takes not copied yet; ranges come from the walkthrough dry runs', file=sys.stderr)

def t(k, event, n=1, prefix=None, **match):
    c = 0
    for e in EV[k]:
        if e['event'] != event or not all(e.get(a) == b for a, b in match.items()):
            continue
        if prefix and not str(e.get('step', e.get('name', ''))).startswith(prefix):
            continue
        c += 1
        if c == n:
            return e['t']
    raise SystemExit(f'{k}: event {event} {prefix or ""} {match} #{n} not in {SRC[k]}')

def _first(k, prefixes):
    for pf in prefixes:
        try:
            return t(k, 'route', prefix=pf)
        except SystemExit:
            pass
    raise SystemExit(f'{k}: none of {prefixes}')

def _replan_end():
    try:
        return t('B', 'input', key='F9', pressed=True, n=2) + 0.8
    except SystemExit:
        return _first('B', ['loop 2: walk mid deck', 'loop 2: hold T, walk to the railing']) - 0.2

def end(k):
    return EV[k][-1]['t']

RG = {
    'title':     ('A', 0.0, t('A', 'input', key='Enter', pressed=True) - 0.1),   # end on the title, before the comic
    'deck':      ('A', t('A', 'scene') + 0.6, t('A', 'walk_end', what='Krishna') + 0.4),
    'midnight1': ('A', _first('A', ['loop 1: hold T mid deck', 'loop 1: hold T at the SUV']) - 0.3, t('A', 'caption', id='M4') + 3.3),
    'keys1':     ('A', t('A', 'sfx_event', id='clue_saved', clue='KNOW_SELVAM') + 2.4, t('A', 'advay_arrived') + 10.9),
    'continue':  ('B', 0.0, t('B', 'scene') + 4.0),
    'ask':       ('B', t('B', 'route', prefix='loop 2: Ask about Selvam') - 0.2, t('B', 'route', prefix='loop 2: hold T to 1:36') - 0.2),
    'replan':    ('B', t('B', 'route', prefix='loop 2: hold T to 1:36') - 0.2, _replan_end()),
    'corrupt':   ('D', 0.0, end('D')),
}
RG = {k: (tk, round(a * 30) / 30, round(b * 30) / 30) for k, (tk, a, b) in RG.items()}

# ---- helpers ----------------------------------------------------------------------------------------
LEDGER_EX = []

def ex(anchor, n=1):
    hits = [i for i, l in enumerate(GDD) if anchor in l]
    if len(hits) != 1:
        raise SystemExit(f'GDD anchor {anchor!r} matched {len(hits)} lines')
    s = hits[0]
    return {'start_line': s + 1, 'end_line': s + n, 'text': '\n'.join(GDD[s:s + n])}

def img(name, q=88):
    im = Image.open(REEL / f'figures/{name}.png').convert('RGB')
    buf = io.BytesIO()
    im.save(buf, 'JPEG', quality=q, optimize=True)
    return 'data:image/jpeg;base64,' + base64.b64encode(buf.getvalue()).decode()

def remotion(pattern, props, show, **kw):
    return {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "show": show,
            "remotion": {"pattern": pattern, "props": props}, **kw}

def cuesh(fracs, labels):
    return [{"at": str(f), "event": f"card lit: {l}"} for f, l in zip(fracs, labels)]

def board(title, section, e, status, visual, cards, fracs, layout='cards'):
    props = {"title": title, "section": section, "excerpt": e['text'] if e else '', "source": (f"GDD.md line {e['start_line']}" if e['start_line'] == e['end_line'] else f"GDD.md lines {e['start_line']}–{e['end_line']}") + " (verbatim) · GDD r1, approval pending" if e else '',
             "status": status, "visualLabel": visual, "layout": layout,
             "cards": [{"label": a, "text": b} for a, b in cards],
             "cue_fracs": [{"frac": f, "card": i} for i, f in enumerate(fracs)], "cues": []}
    return remotion("GodotDesignBoard", props, [{"at": "0.02", "event": "excerpt + status banner"}] + cuesh(fracs, [c[0] for c in cards])), e

def figure(title, status, image, e, image_label, source, cards, fracs):
    props = {"title": title, "status": status, "image": img(image), "imageLabel": image_label,
             "excerpt": e['text'] if e else '', "source": source,
             "cards": [{"label": a, "text": b} for a, b in cards],
             "cue_fracs": [{"frac": f, "card": i} for i, f in enumerate(fracs)], "cues": []}
    return remotion("GodotDesignFigure", props, [{"at": "0.02", "event": f"figure {image}.png + status banner"}] + cuesh(fracs, [c[0] for c in cards]),
                    image_source=f"figures/{image}.png"), e

def play(key, show, note, audio_db=-22.0):
    tk, a, b = RG[key]
    return {"type": "GAMEPLAY", "class": "SHOW", "source": "own", "treatment": "none",
            "capture": {"id": TAKES[tk], "start_s": a, "end_s": b, "method": "scripted-input"},
            "label": LABEL, "game_audio_db": audio_db,
            "hold_policy": "labeled final-frame hold (HELD FRAME) if narration outlasts the action",
            "show": show, "note": note, "evidence_media": None}, None

QC_FIG = {"contrast_regions": [{"label": "figure title (film text)", "box": [0.05, 0.035, 0.62, 0.12]},
                                {"label": "source caption (film text)", "box": [0.05, 0.925, 0.62, 0.975]}],
          "contrast_reason": "Figure beats: a full-width explanatory diagram or verbatim log image whose pale status fills (tested/implemented/pending) dominate the frame average. The film's own text is the title and source caption, measured here; text inside the figure is sized ≥ 46 px at 3300 px and inspected by eye in _qc frame samples."}
QC_PLAY = {"contrast_regions": [{"label": "capture caption band (film label)", "box": [0.074, 0.905, 0.62, 0.955]}],
           "contrast_reason": "Real engine footage reframed at 85 % inside title-safe. The film's essential text is the caption band; the game's own HUD, menu and dialogue text belongs to the footage and is inspected by eye in _qc frame samples."}

B = []
def beat(bid, act, status, narration, shot_e, role, **kw):
    shot, e = shot_e
    b = {"beat_id": bid, "act": act, "role_note": role, "narration_text": narration, "shot": shot}
    if status:
        b["design_status"] = status
    if shot.get('type') == 'GAMEPLAY':
        shot['evidence_media'] = f'media/{bid}.mp4'
        b['qc'] = QC_PLAY
    elif shot.get('remotion', {}).get('pattern') == 'GodotDesignFigure':
        b['qc'] = QC_FIG
    b.update(kw)
    if e:
        LEDGER_EX.append({"beat_id": bid, **e})
    B.append(b)

# ---- bookends ---------------------------------------------------------------------------------------
beat("B00", "ASK", None,
     "Hola, this is Liam, in for Bear. The prompt on screen is a reconstruction, not a transcript. Assignment ten for Vidiyum Mun: its game design document, walked section by section against the finished build, and the pitch's promises settled one by one.",
     (remotion("ClaudeComposerAsk", {
        "greeting": "Hola, Liam", "topic": "ILLUSTRATIVE RECONSTRUCTION · NOT A TRANSCRIPT", "segment": "Vidiyum Mun · A10 GDD",
        "command": "Please use Walker to convert my game design document about Vidiyum Mun, a time-loop mystery at the last party on a fenced beach on Chennai's East Coast Road, into a film. Walk every section against the finished build, keep proposed, implemented, tested and human-decision-pending apart, and settle the A8 pitch ledger with evidence.",
        "runningText": "reading GDD.md, CHANGE-BRIEF.md and logs/…", "folderLabel": "@NikBearBrown", "modelLabel": "Claude", "effortLabel": "High",
        "output": ["GDD r1 · 23 sections · Shriram's approval pending.",
                   f"{len(FROWS)} features: {FC['proposed']} proposed · {FC['implemented']} implemented · {FC['tested']} tested · {FC['human decision pending']} pending.",
                   "Pitch ledger: 6 rows, Shriram's predictions from Part E."]},
        [{"at": "0.05", "event": "composer; greeting"}, {"at": "0.15", "event": "topic: ILLUSTRATIVE RECONSTRUCTION"},
         {"at": "0.25", "event": "the Walker ask types"}, {"at": "0.7", "event": "three result lines"}]), None),
     "Walker B00. Illustrative reconstruction of the ask (labelled), never a transcript.")

beat("B01", "BLUF", None,
     "Vidiyum Mun's design document, checked against the build. Not approved: labelled. Every line is proposed, implemented, tested, or waiting on a human. Then the pitch's promises, settled one by one.",
     (remotion("BrutalistHesitantWriter", {
        "contextTitle": "What this film shows",
        "text": "Vidiyum Mun's design document,\nchecked against the build.\nEvery line of it is approved.",
        "triggerWords": "approved", "replacementWords": "labelled", "fontSize": 80, "lineSpacing": 2.6, "align": "center",
        "seed": "vidiyum-a10-gdd", "mistakeRate": 2, "hesitateWithin": 0, "hesitateBetween": 1, "charMs": 8,
        "ink": "#3D3929", "accent": "#D97757", "bg": "#FAF9F5", "cues": []},
        [{"at": "0.08", "event": "lines type"}, {"at": "0.55", "event": "'approved' struck; 'labelled' typed"}]), None),
     "Hesitant writer; single-word correction 'approved' -> 'labelled' (GDD r1 is not approved; every row is labelled).",
     lead_silence_s=0.8, qc={"sparse_by_design": True, "sparse_reason": "Hesitant-writer bookend."})

# ---- body ---------------------------------------------------------------------------------------------
beat("B02", "METADATA", "pending",
     "Section one says who owns what. Shriram owns the story, the cast and every decision. Claude drafted this revision from the game bible Shriram approved in October, and his approval of this draft is still pending. Every feature then carries one of four labels. Proposed: written, not built. Implemented: in the code, unchecked. Tested: a named check passed. Pending: a human hasn't looked yet.",
     board("Who wrote it, and what counts as proof", "§1 Metadata and decision status", ex('| **proposed** |', 4),
           "HUMAN DECISION PENDING · approval of GDD r1 (H1) · four labels kept apart", "Owners and the four labels (GDD §1)",
           [("Design owner · Shriram", "story, setting, cast, decisions, approvals"),
            ("Drafting · Claude (AI)", "this GDD r1, 2026-12-19, from the approved bible"),
            ("Base · GAME-BIBLE", "approved by Shriram 2026-10-19 (cda28cc)"),
            ("Four labels", "proposed · implemented · tested · human decision pending")], [0.08, 0.25, 0.42, 0.66]),
     "§1: ownership, approval status, the four labels.")

beat("B03", "VISION", "comparison",
     "The vision is the bible's, unchanged: you are Hari, a broke engineering student at the last party on an illegally fenced beach, and every dawn ends in tragedy. The theme is being seen. Claude derived five pillars from the bible's own lines: memory is the only progress, the unseen hold the answers, one chain of cause, playable muted, and characters who act from motive. Their wording still needs Shriram.",
     figure("Before Dawn: the promise", "PROPOSED: the bible's whole game · BUILT: one deck · PILLAR WORDING PENDING (H16)",
            "vision" if (REEL / 'figures/vision.png').exists() else "world",
            ex('- **Theme (bible §1):**'), "", "GDD §2 Vision, §3 Pillars · " + ("frame from the same-build scripted capture run-A (not a playtest)" if (REEL / 'figures/vision.png').exists() else "stills: evidence/a10/look-run5 (look-check stills, not footage)"),
            [("P1 Memory", "the only progress"), ("P2 The unseen", "hold the answers"), ("P3 One chain", "not three tragedies"), ("P5 Motive", "not a timer (A9)")],
            [0.45, 0.58, 0.7, 0.86]),
     "§2 Vision, §3 Pillars.")

beat("B04", "LOOP", "comparison",
     "The core loop, as built. Eight PM, Amma calls. At midnight Advay plans, silently. At one twenty, Hari can overhear Manikandan. At one forty, Advay acts. At five fifty, dawn: a crash sends you into the next loop with your clues; a safe dawn ends the night. Built, that loop is two nights long. The bible's is about eight, each starting later. Those stay proposed.",
     figure("The loop: built vs designed", f"TESTED: the two-night loop (test_loop_logic {CH("test_loop_logic")}) · PROPOSED: ~8 nights, later starts", "loop",
            ex("The built loop is two nights long"), "", "GDD §4 Core loop, §8 Progression · godot/autoload/loop_state.gd",
            [("Loop 1", "crash at dawn"), ("Loop 2", "safe dawn, end card"), ("Carries", "knowledge + notes"), ("Proposed", "8 nights, later starts")],
            [0.1, 0.45, 0.62, 0.85]),
     "§4 Core loop, §8 Progression.")

beat("B05", "GOALS", "pending",
     "Section five is the honest one. Each player-experience goal is a hypothesis, and only Shriram has played. One goal is checked: the game reads muted, tested and confirmed in his fifth playtest. The rest wait on someone else. Does Advay read as ego? Does anyone want another loop? That last one is what the A eight review said the game lives or dies on: the story. Appendix B traces each goal to its tests, and for that one, no headless test is possible.",
     board("Six goals, one checked by a human", "§5 Player-experience goals · Appendix B", ex('Each goal is a hypothesis about players.'),
           "HYPOTHESES · 1 of 6 confirmed (PX4) · 5 HUMAN DECISION PENDING", "Each goal, and the check that would settle it",
           [("PX4 · playable muted", "TESTED + Shriram's playtest 5: \"yes it works\""),
            ("PX1, PX2 · knowledge carries; a change changes the dawn", "PENDING · no stranger playtest"),
            ("PX3 · Advay reads as ego", "PENDING · AT20 has no result"),
            ("PX5, PX6 · someone else can play; wants another loop", "PENDING · none possible headless")], [0.25, 0.45, 0.62, 0.8]),
     "§5 Player-experience goals; Appendix B Traceability.")

beat("B06", "MECHANICS", "observed",
     "The mechanics that exist are written in full. The night clock runs eight PM to five fifty-five in three real minutes, eight times faster while T is held. A clue saves once, and only when it's new. And the payoff: from loop two, with both clues, before one forty, Hari can ask Manikandan about Selvam. The bible's other verbs, the battery, connecting notes, driving, are listed as proposed, not invented.",
     board("Built mechanics, written in full", "§6 Mechanics · M3 \"Ask about Selvam\"", ex('- **Rules:** available only in loop ≥ 2', 3),
           f"TESTED · test_loop_logic {CH("test_loop_logic")} · test_night_skip {CH("test_night_skip")} at 30/60/144 fps · sound_triggers {CH("test_sound_triggers")}", "M1–M3 built; the rest proposed",
           [("M1 Night clock", "8 PM–5:55 AM in 180 s; ×8 while T is held · TESTED"),
            ("M2 Overhear", "a clue saves once, only when new · TESTED"),
            ("M3 Ask about Selvam", "loop ≥ 2, both clues, before 1:40 · TESTED"),
            ("Proposed (bible §7)", "stay unnoticed, battery, Connect, Show, drive")], [0.08, 0.35, 0.5, 0.8]),
     "§6 Mechanics M1–M3.")

beat("B07", "PLAY", "observed",
     "Here it is in the build: loop two, both clues saved. Hari asks Manikandan about Selvam, the keys stay with him, and a phone note says Advay can't drive. " + ("Scripted keyboard input from the walkthrough's capture, not a playtest." if FIXED7B else "One thing the capture shows: with the F nine overlay on, its panel covers the dialogue and the choice itself. It's a debug view, off by default, but no test reads that layout. Scripted input, not a playtest."),
     play('ask', [{"at": "0.1", "event": "choice cursor; Ask about Selvam"}, {"at": "0.6", "event": "keys to Manikandan; note saved"}],
          "M3 in play (take B)."),
     "Gameplay evidence for M3.")

beat("B08", "TECHNIQUE", "observed",
     "This is the technique the game is built to teach: goal-oriented action planning, after Jeff Orkin's talk on the AI of Fear. At midnight, Advay plans from what he believes, and he believes Manikandan will hand over the keys. The cheapest way to drive off: walk to the car, demand the keys, drive. Cost four. In loop two the demand is refused. He learns Manikandan is loyal, the plan is invalid, and he replans to sulk on the deck, all inside the one-forty event.",
     figure("GOAP: Advay decides from beliefs", f"TESTED · test_a9_pins {CH("test_a9_pins")} · test_a9_goap {CH("test_a9_goap")} · decided inside one clock event", "goap",
            ex('- **Scope boundary:** Advay only;'), "", "GDD M4 · godot/ai/ · A9 brief D.1 (Shriram's rules) · Orkin, GDC 2006",
            [("Midnight", "plans from beliefs"), ("Loop 1, 1:40", "keys taken, cost 4"), ("Loop 2, 1:40", "refused → replan"), ("Ties", "go to action order")],
            [0.2, 0.45, 0.68, 0.9]),
     "Technique: GOAP as it works in the finished game (M4, F47).")

beat("B09", "PLAY", "observed",
     ("In the game, with the F nine overlay on. Before midnight it says he has no goal yet. At twelve the plan appears: walk to the car, demand the keys, drive, cost four, with its reason: Selvam made him look small. Then the fence, in captions: Selvam tells him to go back to London, and both sides laugh. The overlay only reads the planner; it never writes to it."
      if REV4 else "In the game, with the F nine overlay on. Before midnight the overlay says he has no goal yet. At twelve the plan appears: walk to the car, demand the keys, drive, cost four. The overlay only reads the planner; it never writes to it."),
     play('midnight1', [{"at": "0.2", "event": "T held; F9 'none yet'"}, {"at": "0.75", "event": "12:00 AM plan, cost 4"}], "Midnight plan (take A)."),
     "Gameplay: the midnight plan.")

beat("B10", "PLAY", "observed",
     "Loop two, one forty. He walks to the car and demands the keys. Refused. The overlay switches goal to saving face, one step, sulk on the deck, and records why: Manikandan refused. Same clock event, no extra frame.",
     play('replan', [{"at": "0.3", "event": "1:40 refused"}, {"at": "0.6", "event": "Save face · SulkOnDeck · reason"}], "Refusal, replan, sulk (take B)."),
     "Gameplay: refusal -> replan -> SulkOnDeck.")

beat("B11", "SAVE", "observed",
     "The save is Hari's memory made durable, and its rules were written before any save code. Read the version first: a newer file locks saving for the whole session, so it's never overwritten. Validate the whole file before touching live state; one bad field and it's corrupt, renamed aside. Write to a temp file, close it, rename it over. And the default path is empty, so a test can't touch the real save.",
     board("Save rules, written before the code", "§6 M5 Loop progress survives a relaunch", ex('- **Edge cases (Part C outcomes):**', 2),
           f"TESTED · test_a10_save {CH("test_a10_save")} · real progress.json asserted unchanged", "CHANGE-BRIEF Part C + Revision 2, in order",
           [("1 · Version first", "newer than 1 → saving locked for the session"),
            ("2 · Whole-file validation", "any field fails → corrupt, renamed aside"),
            ("3 · Atomic write", "progress.json.tmp → close → DirAccess.rename_absolute"),
            ("4 · Isolation", "empty default path · tests run with HOME=../scratch-home")], [0.15, 0.4, 0.62, 0.82], layout='flow'),
     "Technique: save rules (Part C, Revision 2).")

beat("B12", "PLAY", "observed",
     "A second launch, a new process. The title offers Continue, night two, already focused. Enter, and loop two starts with both clues known.",
     play('continue', [{"at": "0.2", "event": "Continue — night 2 focused"}, {"at": "0.6", "event": "loop 2 starts"}], "Continue across relaunch (take B)."),
     "Gameplay: Continue across a relaunch.")

beat("B13", "PLAY", "observed",
     "And the failure case. Before this launch, the capture script truncated the save file, outside the game. The title warns that saved progress couldn't be read, and Continue is hidden. " + ("The store's status is tested; the label itself is checked only by eye, as the document's F sixty-seven row says." if FIXED7B else "But look closely: the warning is drawn over the subtitle. The store's status is tested; the label isn't, exactly as the document's F sixty-seven row says."),
     play('corrupt', [{"at": "0.2", "event": "corrupt warning; Continue hidden"}], "Corrupt save (take D, setup outside the game)."),
     "Gameplay: corrupt-save outcome.")

beat("B14", "AUDIT", "observed",
     "Shriram predicted that continuing from a save would make the story and the planner disagree. The audit drove the real loop state both ways and compared every field at eight PM, midnight, one forty and dawn. Seventy-one comparisons, zero differences: the same plan, refusal and safe dawn. The counter-case, one clue missing, crashes as designed. And the note Hari saves after asking now survives the round trip.",
     figure("Continue vs a straight run: the audit", f"TESTED · audit_goap_continue: 0 mismatches, (b) and (e) · test_a10_goap_continue {CH("test_a10_goap_continue")}", "audit",
            None, "verbatim log lines (padding collapsed; '>' marks a wrap)", f"{GATE}/godot_audit_goap_continue_60fps.log · CHANGE-BRIEF §1 decision 4, Part F.1 (Shriram's prediction) · GDD F69",
            [("(b) continue", "0 mismatches"), ("(c) one clue missing", "crash, by design"), ("(d) quit past midnight", "matches"), ("(e) the third note", "survives reload")],
            [0.3, 0.6, 0.72, 0.88]),
     "Technique: the continue-from-save audit.")

beat("B15", "GATE", "observed",
     "What the gate found that the green suites missed. Esc on the title started a new night, and a new night deletes the save; forty-nine menu checks passed, because none pressed Esc on a title with a save. Esc also froze the title, and the run's own test quietly unpaused it. And Claude's own save rules dropped Hari's third phone note. All three were fixed test-first, with the failing lines recorded.",
     board("Found by reading, not by pass lines", "§6 M6 Front door: title and pause menus", ex('- **Edge cases:** (1) Esc on the title must not clear the save', 2),
           f"NOW TESTED · test_a10_menus {CH("test_a10_menus")} · test_a10_save {CH("test_a10_save")} · each fix seen failing first", "Three gate findings (FRICTIONAL.md, A10 runs 2b–3b)",
           [("Esc cleared the save", "49/49 menu checks passed: none pressed Esc on a title with a save"),
            ("Esc froze the title", "the run's test reset paused = false and stayed green"),
            ("KEYS_WITH_MANI dropped", "Claude's Part C allowed two note ids · Revision 2"),
            ("Recorded failures", "\"Esc deleted the save (status: missing, 0 bytes)\"")], [0.1, 0.42, 0.62, 0.86]),
     "Technique: what the gate found that tests missed.")

beat("B15B", "REVISE", "observed",
     "One more round of finding, this time by watching. The two films' footage at the locked revision showed six things no test read. "
     "This film's three are on screen: the debug panel covering the dialogue and its choice, the same kind of clash the A nine film once caught over the clock; "
     "the corrupt-save warning drawn over the subtitle; and a controls line naming only left and up. "
     "Film one's agent found three more: captions still on screen after dawn, the pause menu shrunk into a corner, and Advay appearing at the car instead of walking to it. "
     + ("Build run seven b fixed all six, test-first." if FIXED7B else "All six went to build run seven b, test-first."),
     figure("Found by watching the footage", (f"OBSERVED in the films' footage at 73ff5e7 → FIXED in run 7b · test_a10_layout {CH('test_a10_layout')}, seen failing first" if FIXED7B
            else "OBSERVED in the films' footage at 73ff5e7 → handed to build run 7b"), "revise", None,
            "before: frames from the superseded 73ff5e7 captures (evidence/before-7b)",
            "evidence/before-7b/ (73ff5e7 frames + log) · CHANGE-BRIEF Revision 5 amendment · A9 precedent: f7188a3 (panel over the clock HUD)",
            [("This film: 3", "panel, warning, hint"), ("Film 1: 3", "captions, pause, Advay"), ("Precedent", "A9 f7188a3"), ("Fix", "run 7b, test-first" if FIXED7B else "run 7b")],
            [0.15, 0.62, 0.3, 0.9]),
     "Inspect-and-revise: six layout defects seen in the films' footage, not by tests; fixed in run 7b.")

beat("B16", "SYSTEMS", "implemented",
     "Section seven is the contract that keeps the layers apart. LoopState owns the night, the keys and knowledge, and it holds Advay's planner and the save store, so no new autoload was needed. Story alone writes Hari's shown state. The slice and the F nine overlay read, and never write. One thing the document admits it didn't audit: collision layers.",
     figure("The implementation contract", "IMPLEMENTED · owners read from source · collision layers NOT AUDITED (Q9)", "systems",
            ex('**Collision categories** were not audited'), "", "GDD §7 · godot/autoload/, godot/ai/, godot/logic/progress_store.gd",
            [("LoopState", "night, keys, save"), ("Story", "Hari's state only"), ("slice.gd + F9", "read, never write"), ("Q9", "collision not audited")],
            [0.12, 0.5, 0.65, 0.88]),
     "§7 Systems and the Godot implementation contract.")

beat("B17", "WORLD", "comparison",
     "The bible's world is two kilometres of East Coast Road. The build is one pool deck. These are Claude's look-check stills from build run five. The Blender SUV now replaces the flat card on the driveway. The shrine and fence were placed too, but on the sand below the deck the edge hid them, and the painted backdrop already shows both. Shriram's call: the SUV only, and say why.",
     figure("The world: one deck of the bible's two kilometres", "BUILT: the pool deck · TESTED: SUV placement (test_a10_props) · PROPOSED: the rest of ECR", "world",
            None, "LOOK-CHECK STILLS · Claude, run 5 · not gameplay footage", "GDD §9 · CHANGE-BRIEF Revision 3 + amendment (Shriram's decision, 2026-12-20)",
            [("Bible", "~2 km of ECR"), ("Built", "the pool deck"), ("A3 SUV", "in the slice"), ("Shrine + fence", "showcase only")],
            [0.08, 0.2, 0.45, 0.7]),
     "§9 World.")

REV5 = STORY.get('rev5_gated', False)
if REV5:
    B18_N = ("The review of the pitch said the game lives or dies on the story, and the slice hid most of its own chain. "
             "Revisions four and five, Shriram's decisions, put the chain on the deck, in captions. "
             "Ten thirty: Vastav begs Advay for one quiet night. Midnight: Selvam humiliates him at the fence, and the planner records why. "
             "Four forty-five: rockets hit the village nets, and Krish burns his arm. Five twenty-five: Advay drives him to hospital, drunk; or, with the keys kept, Manikandan does. "
             "The mechanics didn't change. Whether the chain now lands is a human call.")
    B18_STATUS = "TESTED (Revisions 4 + 5, test_a10_story) · whether the chain lands: HUMAN DECISION PENDING (H10)"
    B18_CARDS = [("10:30 PM", "the argument (A1–A2)"), ("Midnight", "the humiliation (M1–M4)"), ("4:45 AM", "fire; Krish burned"), ("5:25 AM", "the drive, two ways")]
elif REV4:
    B18_N = ("The review of the pitch said the game lives or dies on the story, and the slice hid three links of its own chain. "
             "Revision four, Shriram's decision, shows them. At midnight, Selvam humiliates Advay at the fence, in captions, and the planner's overlay now gives the reason: Selvam made him look small; he wants control back. "
             "At the crash, a card: Advay was driving, Krish beside him. In loop two, Hari remembers. "
             "The mechanics didn't change. Whether the story now lands is a human call.")
    B18_STATUS = "TESTED (Revision 4, runs 6 + 6b, test_a10_story) · whether it lands: HUMAN DECISION PENDING"
    B18_CARDS = [("Midnight, shown", "Advay humiliated by Selvam at the fence: captions (was silent, D5)"),
                 ("Dawn, the stakes", "\"Advay was driving. Krish was in the passenger seat.\""),
                 ("Loop 2, memory", "Hari (thinking): Amma's call, again. The car. The keys."),
                 ("Krish", "renamed on screen (was Krishna, D2) · mechanics unchanged")]
else:
    B18_N = ("The review of the pitch said the game lives or dies on the story. The bible's night is one chain: Advay is humiliated at midnight, takes the keys at one forty, and the dawn drive kills. "
             "The build plays the one-forty and dawn links; midnight is a silent planning event, so his motive never reaches the player. "
             "Revision four, Shriram's story pass, shows it in captions; it is being built now, and this beat is updated once it's gated.")
    B18_STATUS = "COMPARISON · bible §5 vs build · Revision 4 story pass: IN BUILD (run 6), not yet gated"
    B18_CARDS = [("Built", "8 PM call · 1:20 overhear · 1:40 keys · dawn"),
                 ("Silent", "midnight: Advay's humiliation never shown (D5, R6)"),
                 ("Revision 4", "midnight captions · dawn stakes card · Hari remembers · Krish (D2)"),
                 ("Proposed", "the argument, rockets, Muthu, the drive, four endings")]
B18_SHOT = (figure("The story the review asked for", B18_STATUS, "story", ex(STORY['b18_anchor']), "",
                   "frames from the same-build scripted captures run-A and run-B (not a playtest) · CHANGE-BRIEF Revisions 4–5 · GDD §10, §11",
                   B18_CARDS if REV5 else [("Midnight", "shown, in captions"), ("Dawn", "the stakes card"), ("Loop 2", "Hari remembers"), ("Krish", "renamed on screen")],
                   [0.18, 0.45, 0.62, 0.8])
            if REV4 and (REEL / 'figures/story.png').exists() else
            board("The story the review asked for", "§10 Narrative · §11 Characters", ex(STORY['b18_anchor']),
                  B18_STATUS, "Bible chain vs build (CHANGE-BRIEF Revision 4)", B18_CARDS, [0.12, 0.4, 0.6, 0.8]))
beat("B18", "NARRATIVE", "comparison", B18_N, B18_SHOT,
     "§10 Narrative, §11 Characters; the A8 review's story-vs-mechanics thread; Revision 4 (switch: tools/story_state.json).")

beat("B18B", "PLAYTEST", "observed",
     "Then Shriram played it himself, and found what no test reads. His words: there is a lot of dialogue happening in the game, but I don't see an animation at all. "
     "Revision six staged the chain with the characters already on the deck: Advay at the fence, Krish recoiling from the fire, someone walking Krish to the car. "
     "Revision seven added four guests to talk to. Each run went in test-first. His other note, that the beach should feel reached, not just seen, went to the roadmap.",
     figure("Shriram played it", "HUMAN CHECK (Shriram, TEST-REPORT A10.13) → Revisions 6–7, runs 8–9c, each test-first", "playtest", None,
            "LOOK-CHECK STILL · Claude, run 9 · not gameplay footage",
            "TEST-REPORT A10.13 (Shriram's messages, verbatim) · CHANGE-BRIEF Revisions 6–7 · HANDOFF.md runs 8–9c",
            [("His note", "\"only dialogue\""), ("Revision 6", "staged, existing cast"), ("Revision 7", "four guests"), ("The beach", "roadmap, F87")],
            [0.15, 0.4, 0.62, 0.85]),
     "Human playtest → Revisions 6–7 (PA as a human check).")

beat("B19", "ART", "observed",
     "Art and sound, as they play: painted characters on a 3D deck, the marble floor, footstep scuffs, moths, the walk cycle. Every character still was generated with FLUX two klein, and the music was generated too, under a non-commercial licence, so a commercial release would need new music. Whether the gaana sounds like Chennai is for Shriram's ears.",
     play('deck', [{"at": "0.2", "event": "8 PM deck; call"}, {"at": "0.6", "event": "walk: marble, scuffs, moths"}], "Art and sound in play (take A).", audio_db=-18.0),
     "§12 Art direction, §13 Sound and music (gameplay evidence).")

_part = FC.get('partly tested', 0)
B20_N = (f"Section fourteen is the ledger of the whole game: {words(len(FROWS))} features, each with one label. "
         f"{words(FC['tested']).capitalize()} tested, {words(FC['implemented'])} implemented, {words(FC['human decision pending'])} waiting on a human, {words(FC['proposed'])} proposed"
         + (f", and {words(_part)} the document now calls partly tested: the night's timeline, shown in captions. " if _part else ". ")
         + "Split by scope, the shape is clear: almost everything the one finished level needs is built, and almost everything else in the bible is not. "
         + ("One catch: the document's own summary line still gives the old counts; its rows moved and the summary didn't. " if SUMMARY_LAGS else "")
         + "And tested isn't liked: the planner's rows still carry the question of whether Advay reads as ego.")
beat("B20", "FEATURES", "comparison", B20_N,
     figure(f"{words(len(FROWS)).capitalize()} features, counted",
            f"COUNTED FROM THE §14 ROWS · CORE {sum(FCORE.values())}: {FCORE['tested']} tested, {FCORE['implemented']} implemented, {FCORE['human decision pending']} pending, {FCORE['proposed']} proposed", "features",
            None, f"Claude's count of the {len(FROWS)} F-rows",
            "GDD §14 Features (per-feature status table) · " + ("its \"Label counts\" summary line lags the rows" if SUMMARY_LAGS else "matches its own Label counts line"),
            [("Tested", str(FC['tested'])), ("Implemented", str(FC['implemented'])), ("Pending", str(FC['human decision pending'])), ("Proposed", str(FC['proposed']) + (f" (+{_part} partly)" if _part else ""))],
            [0.2, 0.28, 0.34, 0.41]),
     "§14 Features.")

beat("B21", "SCOPE", "pending",
     f"Scope. The method Claude followed warns when core rows pass forty percent of the table; here they're {words(CORE_PCT)}." + (f" It was {words(CORE_WAS)} until today's roadmap rows; the document says why the ratio fell: those rows record Shriram's direction, not padding" + ("; the only core addition is the four guests now built." if any('F88a' in l and l.startswith('**CORE ratio') for l in GDD) else ", and the core scope is unchanged.") if CORE_WAS else " The document shows the warning instead of hiding it, and argues the count is honest: nothing optional was added to dilute it.") + " Out of scope: a second location, 3D characters, driving, the endings, web export, notarisation. Whether the rest becomes a roadmap or the next slice is Shriram's decision.",
     board("A warning, shown instead of hidden", "§15 Scope and out of scope", ex('**CORE ratio (zelda-gdd.md', 2),
           "WARNING, NOT A VERDICT · scope choice: HUMAN DECISION PENDING", "What is in, what is out, who decides",
           [("CORE ratio", f"{sum(FCORE.values())} / {len(FROWS)} = {CORE_PCT} %, above the 40 % line"),
            ("Out of scope", "second location, 3D characters, driving, endings, web, notarisation"),
            ("Cheapest next test", "F82: a fresh clone of the A10 commit"),
            ("Shriram decides", "a post-course roadmap, or one FULL slice next (e.g. F19)")], [0.1, 0.45, 0.7, 0.85]),
     "§15 Scope.")

HAS19 = any(l.startswith('## 19. Roadmap') for l in GDD)
if HAS19:
    beat("B21B", "ROADMAP", "proposed",
         "Section nineteen is new today, and it's Shriram's: the game he means this slice to become. A whole house: a gate and a driveway, "
         "the party in the hall with ten to fifteen guests to talk to, a bar, a DJ, locked rooms upstairs, and a path from the pool down to the beach, "
         "where the fight with the fishermen happens. He chose to roadmap it rather than rush it before the deadline. All of it is proposed; "
         "the deck you've seen is the one piece that's built.",
         figure("The game this slice is meant to become", "PROPOSED · Shriram's roadmap (\"Roadmap it\", 2026-12-20) · F84–F92 · none of it built", "roadmap",
                ex('> "currently the rest of the house cannot be explored'), "", "GDD §19 (Shriram's direction, recorded by Claude) · level plan redrawn from its mermaid diagram",
                [("Suggested 1", "beach path + the fight"), ("Suggested 2", "the hall, 5 guests"), ("Suggested 3", "bar + drink shader"), ("Order", "Claude's; Shriram decides")],
                [0.25, 0.5, 0.62, 0.8]),
         "§19 Roadmap (Shriram's direction): the full house and party, proposed.")

if HAS19 and (REEL / 'figures/concept.png').exists():
    beat("B21C", "CONCEPT", "proposed",
         "What that roadmap might look like, labelled on every frame: AI concept art, proposed, not in the game. "
         "Shriram asked for an AI-generated gameplay video; that was declined, because it would misrepresent the build. "
         "He chose to stage the scenes in the real game instead, and keep the concept art here, with the roadmap.",
         figure("Concept art for the roadmap", "AI CONCEPT ART · PROPOSED · NOT IN THE GAME (design/concept/README.md)", "concept", None,
                "FLUX.2 [klein] 4B, seeds logged in gen/log.jsonl", "design/concept/README.md · GDD §19 F84, F87, F88, F91 · CHANGE-BRIEF Revision 6",
                [("Fence fight", "F87, proposed"), ("Nets fire", "F87, proposed"), ("Hall party", "F84, F88, F91"), ("In the game", "none of it")],
                [0.15, 0.3, 0.45, 0.8]),
         "§19 concept art, labelled; Shriram's choice of stage + concept art over an AI gameplay video.")

beat("B22", "EXPORT", "comparison",
     "The export. One preset named macOS: it ships the dialogue file, which the game reads raw, and leaves out tests, tools and every markdown file. The app is universal, because the template has no arm-only binary, and ad-hoc signed. It launched on this M one Pro, Metal, Forward plus. Gatekeeper rejects it, as the pitch predicted. " + ("Tonight a second player ran it on his own Mac and played it to the end." if F79_DONE else "A whole night inside the app, and any other Mac, are still unchecked."),
     figure("The export, and what it proves", ("TESTED: built, packed, launched · HUMAN CHECK: Sajeev, his own Mac, to the end (F79)" if F79_DONE else "TESTED: built, packed, launched here · HUMAN DECISION PENDING: a night in the app (H2), another Mac (H4)"), "export",
            ex('- The template archive is universal-only;'), "", "verbatim lines from evidence/a10/export/ (SHA256.txt as recorded at render time; padding collapsed) · HANDOFF.md run 4 + gate",
            [("Pack", "dialogue in, tests out"), ("Binary", "universal, ad-hoc"), ("Launch", "Metal 4.0, exit 0"), ("Gatekeeper", "rejected")],
            [0.08, 0.32, 0.55, 0.72]),
     "Technique/ledger: export state with evidence.")

# ---- B23: numbers parsed from the logs PERFORMANCE.md links (re-read at every authoring run) ----
PERF = REPO / 'evidence/a10/performance'
_prof = (PERF / 'profile_level.log').read_text().splitlines()
_i = next(i for i, l in enumerate(_prof) if '--- whole night' in l)
_fm = _re.search(r'p99\s+([\d.]+)\s+max\s+([\d.]+)', _prof[_i + 1])
P99, PMAX = float(_fm.group(1)), float(_fm.group(2))
_gpu = _re.search(r'max\s+([\d.]+)', next(l for l in _prof[_i:_i + 8] if 'gpu_ms' in l))
GPU_ZERO = float(_gpu.group(1)) == 0.0
_cost = [_re.search(r'mean ([\d.]+) ms\s+max ([\d.]+) ms', next(l for l in f.read_text().splitlines() if 'A real game, worst decision step' in l))
         for f in sorted(PERF.glob('cost_goap_run*.log'))]
GMEAN = sum(float(m.group(1)) for m in _cost) / len(_cost)
GMAX = max(float(m.group(2)) for m in _cost)
GOVER = sum(float(m.group(2)) > 0.5 for m in _cost)
_ptxt = (REPO / 'PERFORMANCE.md').read_text()
_pc = _re.search(r'\*\*Final revision:? `([0-9a-f]{7})`', _ptxt) or _re.search(r'final game revision \*\*`([0-9a-f]{7})`', _ptxt) or _re.search(r'at commit `([0-9a-f]{7})`', _ptxt)
_vm = _re.search(r'one step of about \+(\d+) MB at ([\d:]+) AM', _ptxt)
PCOMMIT = _pc.group(1) if _pc else '?'
def say(x, nd=1):
    w, f = f'{x:.{nd}f}'.split('.')
    return words(int(w)) + ' point ' + ' '.join(_ONES[int(c)] for c in f)
PERF_NOTE = (f"MEASURED at {PCOMMIT}" + (" · no GPU time" if GPU_ZERO else "")
             + (" · upper bound (PERFORMANCE.md)" if 'Treat the figures below as an upper bound' in _ptxt else ""))
beat("B23", "PROFILE", "observed",
     "And the profile the pitch promised: a whole scripted night, windowed, on the M one Pro. "
     f"Ninety-nine percent of frames came in under {say(P99)} milliseconds, against sixteen point seven for sixty frames per second. "
     + (f"The worst single frame took {words(round(PMAX))} milliseconds; the file says its cause isn't measured. " if PMAX > 50 else f"The single worst frame took {words(round(PMAX))} milliseconds. ")
     + (f"Video memory steps up once, by about {words(int(_vm.group(1)))} megabytes, at " + words(int(_vm.group(2).split(':')[0])) + " " + words(int(_vm.group(2).split(':')[1])) + ", then stays flat: one allocation, not a leak, cause not identified. " if _vm else "") + ("GPU time wasn't captured, and the file says so. " if GPU_ZERO else "")
     + "Advay's decision step averages " + ("about a quarter" if 0.2 <= GMEAN / 0.5 <= 0.3 else f"{words(round(GMEAN / 0.5 * 100))} percent") + " of its half-millisecond budget"
     + (f", but in {words(GOVER)} of {words(len(_cost))} runs the worst step broke it." if GOVER else f", and in all {words(len(_cost))} runs the worst step stayed under it.")
     + (" The file says to treat these numbers as an upper bound." if 'Treat the figures below as an upper bound' in _ptxt else ""),
     (remotion("ExecutedData", {"title": "Measured: the whole night, and Advay's step", "mode": "table",
        "rows": [{"label": "Frame time p99, ms", "value": round(P99, 2), "at": 3.5}, {"label": "Worst frame, ms", "value": round(PMAX, 2), "at": 7.0},
                 {"label": "Advay step, mean ms", "value": round(GMEAN, 2), "at": 11.0}, {"label": "Advay step, worst ms", "value": round(GMAX, 2), "at": 13.5}],
        "note": PERF_NOTE, "columnLabels": ["Measure", "Value"]},
        [{"at": "0.15", "event": "row: p99"}, {"at": "0.35", "event": "row: worst frame"}, {"at": "0.65", "event": "rows: Advay mean, worst"}]), None),
     "Ledger item 3 evidence: PERFORMANCE.md §1, §3 (numbers parsed from its logs).")

beat("B24", "LEDGER", "comparison",
     "Now the pitch ledger. The A eight pitch listed what will exist, and Shriram predicted each outcome before the build. " + ("The export, opened by someone else: he predicted changed, and it was delivered. Tonight Sajeev Salem Sivarajan opened it on his own Mac, got past the macOS prompt himself, and played to the end with one hint. " if F79_DONE else "The export, opened by someone else: he predicted changed. It's exported and launched here, but nobody else has opened it, so the row is pending. ") + "On-screen controls in the first minute: predicted delivered. The line is on the title; a stranger's first sixty seconds haven't been timed. The whole-level profile: predicted delivered, and delivered.",
     figure("Pitch ledger, rows 1–3", "A8 \"WILL EXIST\" · predictions: Shriram's (CHANGE-BRIEF Part E) · outcomes: the record", "ledger1",
            None, "pitch/PROJECT-BRIEF.md · CHANGE-BRIEF Part E", "pitch/PROJECT-BRIEF.md \"Will exist\" · CHANGE-BRIEF Part E · HANDOFF.md · PERFORMANCE.md",
            [("Export, someone else", "DELIVERED" if F79_DONE else "PENDING (H4)"), ("Controls, first minute", "IMPLEMENTED"), ("Whole-level profile", "DELIVERED"), ("Rows 4–6", "next")],
            [0.22, 0.55, 0.85, 0.99]),
     "Pitch ledger rows 1–3.")

beat("B25", "PLAY", "observed",
     ("Here's that title: real buttons, focus on New night, and the controls line beneath, read from the actual bindings, now naming every walk key. Whether a stranger is walking within sixty seconds is the test still to run." if FIXED7B else "Here's that title: real buttons, focus on New night, and the controls line beneath, read from the actual bindings. One thing the capture shows: the walk keys listed are A, W and the left and up arrows; D, S and the other two arrows aren't named. Whether a stranger is walking within sixty seconds is the test still to run."),
     play('title', [{"at": "0.1", "event": "title: buttons, focus, controls line"}, {"at": "0.5", "event": "focus moves; Enter"}], "Ledger row 2 evidence (take A)."),
     "Ledger row 2 evidence: the title and its controls line.")

beat("B26", "LEDGER", "comparison",
     "Polish into a finished level: predicted changed, and changed. Menus, a save and the Blender SUV went in; the shrine and fence didn't, and the look checks are Shriram's. A test report a stranger can rerun: predicted delivered, and delivered: TEST-REPORT has its A10 section, and a clean-clone rehearsal passed thirty-seven runs with nothing left untracked. The clone of the final tag comes after tagging. And no save system: changed, built and tested.",
     figure("Pitch ledger, rows 4–6", "A8 \"WILL EXIST\" + \"OUT\" · predictions: Shriram's · README tally: 4 delivered, 2 changed, 0 dropped", "ledger2",
            ex('- **D7** Progress now persists to disk'), "", f"{GATE}/SUMMARY.txt ({RUNS} runs, counted) · scripts/run-all-tests.sh · test_a10_save {CH("test_a10_save")}",
            [("Rows 1–3", "above"), ("Polish", "CHANGED"), ("Test report", "DELIVERED (rehearsal)"), ("No save system", "CHANGED · TESTED")],
            [0.0, 0.1, 0.45, 0.88]),
     "Pitch ledger rows 4–6.")

if F79_DONE:
    beat("B26B", "STRANGER", "observed",
         "And the first player who isn't Shriram, in his own words. On the controls: the controls on the screen were pretty helpful. On Advay: I believe Advay was just drunk, and I guess he wanted to prove he was the man. "
         "That's the ego the planner was built to show, read back by a player. And the honest part: he couldn't have worked out to get the keys between one twenty and one forty without a hint, "
         "and he felt the game lacked animation and gameplay, though the story lore had room to grow.",
         board("A second player, on his own Mac", "§14 F79 · the pitch's \"someone other than me\"", ex('| F79 | Someone else opens the export'),
               "HUMAN CHECK · Sajeev Salem Sivarajan, 2026-12-20 8:06 PM, consent to quote · one hint given", "His words, verbatim (TEST-REPORT A10.13)",
               [("Controls", "\"the controls on the screen were pretty helpful\""),
                ("Advay", "\"i believe advay was just drunk and i guess he wanted to prove he was the man\""),
                ("The puzzle", "\"I couldn't have understod to get the keys from the guy between 1:20pm to 1:40pm\""),
                ("The gap", "\"the game lacked a lot of animations, gameplay\" · \"a good story lore\"")],
               [0.12, 0.3, 0.62, 0.82]),
         "Second player (Sajeev): PX3/PX5 evidence from a human, with the hint disclosed.")

beat("B27", "RISKS", "comparison",
     "Constraints and risks, each with its evidence. The constraint that matters most is about proof: headless runs draw nothing, so no look or feel claim can come from them. The risks: a stranger's Mac blocks the app" + (", and the README now gives the open-anyway steps, though the document still lists them as proposed. " if (README_GK and GDD_F80_PROPOSED) else (", and the README gives the open-anyway steps. " if README_GK else ", and the README steps that would help are still only proposed. ")) + "" + ("The planner's worst step broke its budget in two of six earlier runs" + (", but not in the final three. " if GOVER == 0 else ". ")) + "" + ("Advay's motive is now shown, but whether it lands is untested. " if REV4 else "Advay's motive never reaches the player. ") + "And the music can't ship commercially.",
     board("Constraints and risks", "§16 Technical constraints · §17 Risks", ex('- Headless draws nothing:'),
           "RISKS · evidence cited · mitigations mostly PROPOSED or HUMAN DECISION PENDING", "Four of the eight risks (R1, R4, R6, R7)",
           [(("R1 Gatekeeper blocks a stranger", "README now has the open-anyway steps; GDD F80 still says proposed") if (README_GK and GDD_F80_PROPOSED)
             else ("R1 Gatekeeper blocks a stranger", "README open-anyway steps" + (" (F80)" if README_GK else ": PROPOSED (F80)"))),
            ("R4 GOAP tail over 0.5 ms", f"2 of 6 runs at 3be79e1; {GOVER} of {len(_cost)} at {PCOMMIT} · H13"),
            (("R6 Advay's motive", "midnight captions (Revision 4) · lands? HUMAN DECISION PENDING") if REV4 else ("R6 Advay's motive never shown", "Revision 4 captions IN BUILD (run 6)")),
            ("R7 Music licence", "CC-BY-NC 4.0: replace for any commercial release")], [0.38, 0.6, 0.75, 0.88]),
     "§16 Technical constraints, §17 Risks.")

_open_d = len(D_IDS) - len(D_RES)
def _andjoin(xs):
    return xs[0] if len(xs) == 1 else ', '.join(xs[:-1]) + ' and ' + xs[-1]
B28_N = ("Section eighteen is where the document stops deciding. "
         f"{words(len(D_IDS)).capitalize()} places where the approved bible and the build disagree, reported, not silently resolved"
         + (f"; {words(len(D_RES))} of them, " + _andjoin([{'D2': 'Krish', 'D5': 'the midnight scene', 'D9': 'the README'}.get(d, d) for d in D_RES]) + ", were resolved today. Still open: " if D_RES else ": ")
         + "the bible calls loop two's win a trap, but the build ends it at a safe dawn. "
         f"{words(len(H_IDS)).capitalize()} decisions for Shriram, starting with approving this document at all. {words(len(Q_IDS)).capitalize()} open design questions. No row here is closed by a test.")
beat("B28", "OPEN", "pending", B28_N,
     figure("Open questions and human decisions",
            f"HUMAN DECISION PENDING · {len(D_IDS)} discrepancies ({len(D_RES)} resolved) · {len(H_IDS)} decisions · {len(Q_IDS)} questions", "open",
            ex('- **H1** Approve or revise this GDD revision.'), "", "GDD §18",
            [(f"D1–D{len(D_IDS)}", f"{_open_d} open, {len(D_RES)} resolved"), (f"H1–H{len(H_IDS)}", "Shriram's calls"), (f"Q1–Q{len(Q_IDS)}", "open questions"), ("Tests", "close none of them")],
            [0.1, 0.55, 0.75, 0.9]),
     "§18 Open questions and human decisions pending.")

beat("B29", "ACCEPTANCE", "comparison",
     "Appendix A turns requirements into acceptance tests: setup, action, expected result, measurement. Twelve have results, every one from a log or a recorded measurement. Eight have none, and the table leaves them empty rather than guessing: a night in the exported app, another Mac, VoiceOver, the mouse, a stranger's first minute, a fresh clone, the music crossfade, and Advay watched in play.",
     figure("Acceptance tests: results only from logs", "12 WITH RESULTS (logs, measurements) · 8 NO RESULT · nothing prefilled", "accept",
            None, "GDD Appendix A", "GDD Appendix A — Acceptance tests (AT01–AT20)",
            [("AT01–AT12", "results"), ("AT13–AT17", "need a human"), ("AT18", "a fresh clone"), ("AT19–AT20", "crossfade, Advay")],
            [0.15, 0.5, 0.75, 0.85]),
     "Appendix A Acceptance tests.")

beat("B30", "PROVENANCE", "comparison",
     "The last appendices keep provenance: the bible Shriram approved, each brief, the build records, and the method, applied without interaction, so approval stays pending and no scope is chosen for him. The revision history ends in a correction note: the draft quoted thirty-seven test runs, copied from a gate note. The file has thirty-four. The exit lines were counted, and the document corrects itself in its own text.",
     board("Who wrote what, and when", "Appendix C Provenance · D Revision history · Correction note", ex('- **Run counts:** this draft quoted', 2),
           "PROVENANCE · approvals cited only where a dated record exists · GDD r1: PENDING", "The revision chain (Appendix D)",
           [("2026-10-19", "GAME-BIBLE, approved by Shriram (cda28cc)"),
            ("2026-12-11/12 · 12-19", "A9 brief (GOAP) · A10 brief r1, committed before any run (93e6a8d)"),
            ("2026-12-19", "A10 brief r2 + r3 (Claude) · GDD r1 (Claude)"),
            ("2026-12-20", "r3 amendment (Shriram's decision) · correction note: 37 → 34 runs")], [0.1, 0.3, 0.45, 0.7], layout='flow'),
     "Appendix C Provenance, Appendix D Revision history, Correction note.")

# ---- verdict, handoff, outro ----------------------------------------------------------------------------
beat("B31", "VERDICT", None, CAP['narration'] + (" And the honest next step is in the document itself: Shriram's roadmap of the whole house. Claude suggests starting with the path to the beach and the fight; the order is his to choose." if HAS19 else ""),
     (remotion("ClaudeVerdictArtifact", {"artifactTitle": "Verdict", "artifactHeading": CAP['heading'], "brandLabel": "@NikBearBrown",
               "artifactLines": CAP['lines'] + (["Next (GDD §19): Shriram's roadmap of the full house; Claude's suggested first step, the beach path and the fight, is his to choose."] if HAS19 else [])},
               [{"at": "0.1", "event": "verdict card"}, {"at": "0.2", "event": "PA"}, {"at": "0.38", "event": "PF"},
                {"at": "0.48", "event": "TO"}, {"at": "0.62", "event": "IJ"}, {"at": "0.75", "event": "EI"}]), None),
     f"Verdict: five Supervisory Capacities, status={CAP['status']} (tools/capacities.json).", lead_silence_s=0.4,
     capacities_status=CAP['status'])

HANDOFF_PROMPT = ("Here is one player-experience hypothesis from my game's design document and the feature it depends on. "
                  "Rewrite it as an acceptance test: setup, action, expected result, measurement, and who has to run it. "
                  "Mark which parts a headless check can prove and which need a human, and leave the result empty.")
beat("B32", "HANDOFF", None,
     "Your turn. " + HANDOFF_PROMPT + " Pick the hypothesis you're least sure of. Then look at whether Claude keeps the human part human, and leaves the result blank until someone actually runs it. Liam, in for Bear.",
     (remotion("ClaudeComposerAsk", {"greeting": "Your turn.", "topic": TOPIC, "segment": "One Hypothesis, One Test",
        "command": HANDOFF_PROMPT, "runningText": "paste this into Claude…", "folderLabel": "@NikBearBrown", "modelLabel": "Claude",
        "effortLabel": "High", "output": ["You pick the hypothesis.", "Claude writes setup, action, measurement.", "The result stays empty until a run."],
        "animateTyping": True},
        [{"at": "0.05", "event": "'Your turn.'"}, {"at": "0.1", "event": "prompt types"}, {"at": "0.75", "event": "result lines"}]), None),
     "Your Turn: bounded prompt read aloud verbatim; revise one hypothesis and specify its test; signs off.")

beat("B33", "OUTRO", None, f"{TITLE}. At Nik Bear Brown.",
     (remotion("ClaudeTitleOutro", {"title": TITLE, "slug": SLUG}, [{"at": "0.0", "event": "title card"}, {"at": "0.3", "event": "@NikBearBrown + mascot"}]), None),
     "OUTRO-LOCK: ClaudeTitleOutro, exact title, @NikBearBrown, slug-seeded mascot; spoken, no jingle.",
     kind="outro_voice", tail_hold_s=1.0)

for b in B:
    b.update({"voice": "am_onyx", "engine": "kokoro"})

# keep measured audio for unchanged narration
sheet_path = REEL / 'beat_sheet.json'
old = {b['beat_id']: b for b in json.loads(sheet_path.read_text())['beats']} if sheet_path.exists() else {}
for b in B:
    prev = old.get(b['beat_id'])
    if prev and prev.get('narration_text') == b['narration_text'] and prev.get('shot', {}).get('type') == b['shot'].get('type'):
        for k in ("audio_file", "actual_duration_s", "speech_duration_s", "render_duration_s", "action_duration_s", "hold_s"):
            if k in prev:
                b[k] = prev[k]
        pp = prev.get('shot', {}).get('remotion', {}).get('props', {})
        if pp.get('durationSeconds') and b['shot'].get('remotion'):
            b['shot']['remotion']['props']['durationSeconds'] = pp['durationSeconds']

sheet = {"metadata": {
    "title": TITLE, "slug": SLUG, "topic": TOPIC, "kind": "godot-gdd", "mode": "walker",
    "brand": "claude-liam", "register": "Teardown", "engine": "kokoro", "voice": "am_onyx", "voice_kokoro": "am_onyx",
    "palette": "claude", "style_preset": "claude", "ground": "#FAF9F5", "aspect_ratio": "16:9", "fit": "crop",
    "captions": False, "channel": "@NikBearBrown", "channel_title": "@NikBearBrown", "folderLabel": "@NikBearBrown",
    "greeting": "Hola, Liam", "greeting_note": "hello lexicon: Hola (Spanish); Vanakkam is used by Film 1 in the same batch.",
    "persona": "Liam (in for Bear)", "in_for_bear": True,
    "audience": "CSYE 7270 reviewers; a stranger deciding whether the design and its evidence hold up",
    "gdd": {"path": "GDD.md", "revision": "GDD r1 (2026-12-19) + correction note 2026-12-20", "approval": "human decision pending (H1)"},
    "game": {"name": "walker-vidiyum-mun-shriram-a", "build_id": BUILD, "git_revision": REV,
             "engine": "Godot 4.7.2.stable.official.ed1daf0bf", "renderer": "Forward+ (Metal)"},
    "capture_logs": SRC, "planning_only": not FINAL, "capacities_status": CAP['status'], "story_rev4_gated": REV4, "fps": 30},
  "beats": B}
sheet_path.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n")
(REEL / 'work/excerpts.json').write_text(json.dumps(LEDGER_EX, indent=1, ensure_ascii=False) + "\n")
words = sum(len(b['narration_text'].split()) for b in B)
print(f"wrote beat_sheet.json ({len(B)} beats, {words} words ~{words / 2.7:.0f} s), {len(LEDGER_EX)} excerpts, final={FINAL}, capacities={CAP['status']}")
for k, (tk, a, b) in RG.items():
    print(f"  {k:10s} {TAKES[tk]} {a:7.2f}-{b:7.2f} ({b - a:5.1f} s)")
