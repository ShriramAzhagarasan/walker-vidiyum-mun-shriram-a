#!/usr/bin/env python3
"""Author beat_sheet.json and coverage.json for the Vidiyum Mun A10 walkthrough (godot-waikthrough, walker mode).

Resolved, not typed:
  * gameplay clip ranges come from capture/run-<X>-inputs.jsonl events (t = frame / 30);
    before the final takes exist, the headless dry-run logs capture/dry-<X>-inputs.jsonl are used for PLANNING ONLY;
  * build_id = content hash of godot/ (tools/source_snapshot.py); capture hashes from the actual files.
Typed facts are listed in FACTCHECK.md with their sources.

  python3 tools/author_sheet.py            # re-running keeps measured audio fields for unchanged narration
"""
import hashlib, json, sys
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
sys.path.insert(0, str(REEL / 'tools'))
from source_snapshot import snapshot  # noqa: E402

TITLE = "Vidiyum Mun: The Whole Night, Played and Saved"
SLUG = "claude-liam-vidiyum-mun-a10-walkthrough"
TOPIC = "WALKER · GODOT WALKTHROUGH"
BUILD, _rows = snapshot(REPO)
B8 = BUILD[:8]
REV = (REEL / 'evidence/capture-revision.txt').read_text().splitlines()[1].split()[3][:7]
LABEL = "SCRIPTED-INPUT CAPTURE · real engine · keyboard events · not a playtest"
TAKES = {'A': 'run-A', 'B': 'run-B', 'C': 'run-C', 'D': 'run-D'}

EV, SRC, FINAL = {}, {}, True
for k, take in TAKES.items():
    p = REEL / f'capture/{take}-inputs.jsonl'
    if not p.exists():
        p = REEL / f'capture/dry-{k}-inputs.jsonl'
        FINAL = False
    SRC[k] = p.name
    EV[k] = [json.loads(l) for l in p.read_text().splitlines() if l.strip()]
if not FINAL:
    print('PLANNING ONLY: some final takes are missing; ranges come from headless dry runs', file=sys.stderr)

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

def end(k):
    return EV[k][-1]['t']

A_CRASH = t('A', 'sfx_event', id='dawn_crash')
R = {  # beat -> (take, start_s, end_s)
    'title':     ('A', 0.0, t('A', 'input', key='Enter', pressed=True) + 1.0),
    'comic':     ('A', t('A', 'input', key='Enter', pressed=True) + 1.0, t('A', 'scene') + 0.6),
    'deck':      ('A', t('A', 'scene') + 0.6, t('A', 'walk_end', what='Krishna') + 0.4),
    'pause':     ('A', t('A', 'walk_end', what='Krishna') + 0.4, t('A', 'check', prefix='Resume unpaused') + 0.8),
    'railing':   ('A', t('A', 'check', prefix='Resume unpaused') + 0.8, t('A', 'route', prefix='story beat loop 1 10:30 PM') - 0.3),
    'argument1': ('A', t('A', 'route', prefix='story beat loop 1 10:30 PM') - 0.3, t('A', 'route', prefix='loop 1: hold T mid deck') - 0.3),
    'midnight1': ('A', t('A', 'route', prefix='loop 1: hold T mid deck') - 0.3, t('A', 'check', prefix='midnight plan') + 13.5),
    'overhear':  ('A', t('A', 'check', prefix='midnight plan') + 13.5, t('A', 'sfx_event', id='clue_saved', clue='KNOW_SELVAM') + 2.4),
    'keys1':     ('A', t('A', 'sfx_event', id='clue_saved', clue='KNOW_SELVAM') + 2.4, t('A', 'advay_arrived') + 10.9),
    'ff_dawn':   ('A', t('A', 'advay_arrived') + 10.9, t('A', 'route', prefix='story beat loop 1 4:45 AM') + 0.0),
    'fire1':     ('A', t('A', 'route', prefix='story beat loop 1 4:45 AM') + 0.0, A_CRASH - 1.5),
    'crash':     ('A', A_CRASH - 1.5, t('A', 'loop_started', loop=2) + 8.4),
    'restart':   ('A', t('A', 'loop_started', loop=2) + 8.4, t('A', 'check', prefix='Restart night: same loop') + 4.5),
    'quit1':     ('A', t('A', 'route', prefix='loop 2: pause, Quit to title') - 4.2, end('A')),
    'continue':  ('B', 0.0, t('B', 'scene') + 4.0),
    'disha':     ('B', t('B', 'route', prefix='loop 2: walk to Disha') - 0.2, t('B', 'route', prefix='loop 2: hold T, walk mid deck') + 0.0),
    'midnight2': ('B', t('B', 'route', prefix='story beat done loop 2 10:30 PM') - 0.3, t('B', 'route', prefix='loop 2: Ask about Selvam') - 0.2),
    'ask':       ('B', t('B', 'route', prefix='loop 2: Ask about Selvam') - 0.2, t('B', 'route', prefix='loop 2: hold T to 1:36') - 0.2),
    'replan':    ('B', t('B', 'route', prefix='loop 2: hold T to 1:36') - 0.2, t('B', 'input', key='F9', pressed=True, n=2) + 0.8),
    'fire2':     ('B', t('B', 'route', prefix='story beat loop 2 4:45 AM') + 0.0, t('B', 'sfx_event', id='safe_dawn') - 1.5),
    'safe':      ('B', t('B', 'sfx_event', id='safe_dawn') - 1.5, end('B')),
    'replay':    ('C', 0.0, t('C', 'scene') + 3.5),
    'restart_r': ('C', t('C', 'slice_ended') - 2.0, end('C')),
    'corrupt':   ('D', 0.0, end('D')),
}
R = {k: (tk, round(a * 30) / 30, round(b * 30) / 30) for k, (tk, a, b) in R.items()}

def remotion(pattern, props, show, **kw):
    return {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "show": show,
            "remotion": {"pattern": pattern, "props": props}, **kw}

def gameplay(key, show, note, label=LABEL, db=-20.0):
    tk, a, b = R[key]
    return {"type": "GAMEPLAY", "class": "SHOW", "source": "own", "treatment": "none",
            "capture": {"id": TAKES[tk], "start_s": a, "end_s": b, "method": "scripted-input"},
            "label": label, "game_audio_db": db,
            "hold_policy": "labeled final-frame hold (HELD FRAME) if narration outlasts the action",
            "show": show, "note": note}

def board(title, section, excerpt, source, status, label, cards, fracs):
    return remotion("GodotDesignBoard", {
        "title": title, "section": section, "excerpt": excerpt, "source": source, "status": status,
        "visualLabel": label, "layout": "cards", "cards": [{"label": a, "text": b} for a, b in cards],
        "cue_fracs": [{"frac": f, "card": i} for i, f in enumerate(fracs)], "cues": []},
        [{"at": str(f), "event": f"card {i + 1}: {cards[i][0]}"} for i, f in enumerate(fracs)])

def data_uri(rel, width=2400):
    import base64, io
    from PIL import Image
    im = Image.open(REEL / rel).convert('RGB')
    if im.width > width:
        im = im.resize((width, round(im.height * width / im.width)), Image.LANCZOS)
    buf = io.BytesIO(); im.save(buf, 'JPEG', quality=92)
    return 'data:image/jpeg;base64,' + base64.b64encode(buf.getvalue()).decode()

def figure(title, status, image, label, cards, fracs, source):
    return remotion("GodotDesignFigure", {
        "title": title, "status": status, "image": data_uri(image), "imageLabel": label, "excerpt": "",
        "source": source, "cards": [{"label": a, "text": b} for a, b in cards],
        "cue_fracs": [{"frac": f, "card": i} for i, f in enumerate(fracs)], "cues": []},
        [{"at": str(f), "event": f"card {i + 1}: {cards[i][0]}"} for i, f in enumerate(fracs)], image_source=image)

ASK = ("Please use Walker to convert my game design document about Vidiyum Mun, a time-loop mystery where Hari "
       "relives the last party on a fenced beach villa on ECR, Chennai, until dawn ends without a crash, into a "
       "playable Godot project: a title menu, the deck at night, an Advay who plans with GOAP at 1:40 AM, saved "
       "loop progress, and a macOS export someone else can open.")

# beat list: (key, act, narration, shot, extra)
B = []
def beat(key, act, text, shot, **extra):
    B.append({"key": key, "act": act, "narration_text": text, "shot": shot, **extra})

beat('ask', 'ASK',
     "Vanakkam, this is Liam, in for Bear. The prompt on screen is an illustrative reconstruction, not a transcript. "
     "Shriram's design document is a time-loop mystery on a Chennai beach. Walker's job: turn it into a Godot game "
     "that someone else can open, play, save and continue.",
     remotion("ClaudeComposerAsk", {
         "greeting": "Vanakkam, Liam", "topic": "ILLUSTRATIVE RECONSTRUCTION · NOT A TRANSCRIPT", "segment": "Vidiyum Mun",
         "command": ASK, "runningText": "what was actually built:", "folderLabel": "@NikBearBrown",
         "modelLabel": "Claude", "effortLabel": "High",
         "output": ["One deck, one night: a crash at dawn, then a safe dawn.",
                    "Advay plans with GOAP; F9 shows his goal, plan and replans.",
                    "Title and pause menus, saved loop progress, a macOS export."]},
         [{"at": "0.05", "event": "composer; greeting 'Vanakkam, Liam' (Tamil hello)"},
          {"at": "0.15", "event": "topic: ILLUSTRATIVE RECONSTRUCTION"}, {"at": "0.25", "event": "the Walker ask types"},
          {"at": "0.7", "event": "three result lines: what was actually built"}]),
     role_note="COLD OPEN + walker B00. Illustrative reconstruction, labelled; output lines = the actual built result.")

beat('bluf', 'BLUF',
     "Walker built one playable night, not the whole design. One deck, one night: you fail at dawn, loop back, "
     "and then save it. Menus, saves and a Mac export make it something you can hand to someone else.",
     remotion("BrutalistHesitantWriter", {
         "contextTitle": "What was built",
         "text": "Walker built everything.\nOne deck, one night: fail at dawn, loop, save it.\nMenus, saves and a Mac export make it shareable.",
         "triggerWords": "everything", "replacementWords": "one playable night",
         "fontSize": 84, "lineSpacing": 2.6, "align": "center", "seed": "vidiyum-a10-walk",
         "mistakeRate": 2, "hesitateWithin": 0, "hesitateBetween": 1, "charMs": 8,
         "ink": "#3D3929", "accent": "#D97757", "bg": "#FAF9F5"},
         [{"at": "0.08", "event": "'Walker built everything' types"},
          {"at": "0.3", "event": "'everything' deleted; 'one playable night' typed"},
          {"at": "0.55", "event": "lines two and three"}]),
     lead_silence_s=0.8, tail_hold_s=1.6,
     role_note="EXECUTIVE-SUMMARY LAW. Misconception: the GDD's whole open-world game; correction: one playable night, the slice's real limit.",
     qc={"sparse_by_design": True, "sparse_reason": "Hesitant-writer bookend: types token by token (EXECUTIVE-SUMMARY LAW)."})

beat('title', 'PLAY',
     "Real engine, scripted keyboard input, not a playtest. The title has real buttons now: focus starts on New night, "
     "and the arrows move it to Quit and back. The controls line is built from the actual key bindings, all four walk directions. "
     "No save yet, so no Continue.",
     gameplay('title', [{"at": "0.0", "event": "title: New night focused, Quit, controls hint; no Continue"},
                        {"at": "0.45", "event": "Down: focus to Quit; Up: back to New night"},
                        {"at": "0.9", "event": "Enter on New night"}], "Title menu, keyboard focus, controls hint."))

beat('comic', 'PLAY',
     "New night plays the motion comic: four generated stills with slow camera moves. East Coast Road, the fenced "
     "beach, Hari's lie to Amma, and a warning about dawn. On the last panel, Enter moves on, and Hari wakes at eight PM. Again.",
     gameplay('comic', [{"at": "0.0", "event": "panel 1: East Coast Road"}, {"at": "0.5", "event": "panels 2-4"},
                        {"at": "0.85", "event": "Enter; '…and Hari wakes up at 8 PM. Again.'"}], "Motion comic after New night."))

beat('deck', 'PLAY',
     "Eight PM, loop one. Amma calls, and Hari tells her he's studying at Krish's. Then he walks. The walk cycle "
     "follows real movement, scuffs kick off his feet, and moths circle the string lights over the marble. "
     "Top right, M and N mute the music and the sound effects, and the icons dim to show it.",
     gameplay('deck', [{"at": "0.0", "event": "8:00 PM loop 1; Amma's call, PHONE pose"},
                       {"at": "0.55", "event": "walk: A7 walk cycle, A6 scuffs, moths, A5 marble"},
                       {"at": "0.75", "event": "M then N: mute icons dim, then return"}], "The deck at 8 PM."))

beat('pause', 'PLAY',
     "Krish is the friend he's covering with. Then P: the pause menu dims the whole screen, with focus on Resume. "
     "The arrows walk down through Restart night and Quit to title, and back up. Enter on Resume, and the night carries on.",
     gameplay('pause', [{"at": "0.0", "event": "Krish talk (on screen 'Krish')"}, {"at": "0.45", "event": "P: pause menu, focus Resume"},
                        {"at": "0.6", "event": "Down, Down, Up, Up: focus moves"}, {"at": "0.92", "event": "Enter: resumed"}],
              "Pause menu focus and Resume."))

beat('railing', 'PLAY',
     "Then Lakshmi aunty, one of four guests you can now talk to. Vastav's grandmother used to pray at that rock with "
     "the village women, she says; there was no fence then. Then back to the middle of the deck.",
     gameplay('railing', [{"at": "0.15", "event": "walk to Lakshmi aunty"}, {"at": "0.35", "event": "E: lakshmi_talk, two lines"},
                          {"at": "0.8", "event": "walk back to mid deck"}], "A talkable guest: Lakshmi aunty (Rev 7)."))

beat('argument1', 'STORY',
     "Mid deck: T to ten twenty-five, then real time. At ten thirty, Vastav begs Advay for one quiet night, "
     "because officials come at seven. Advay: your dad bought this whole beach, and you're scared of fishermen?",
     gameplay('argument1', [{"at": "0.1", "event": "T held to 10:25 PM"}, {"at": "0.3", "event": "10:30 PM: A1 Vastav, A2 Advay"}],
              "10:30 PM: the argument (Rev 5)."))

beat('midnight1', 'STORY',
     "Holding T runs the clock eight times faster. I stop at eleven fifty and press F9: no plan yet. Then midnight, at "
     "normal speed. Advay walks to the deck edge and shouts at the village boys; Selvam tells him to go back to London. "
     "Both sides laugh, and Advay storms off: nobody laughs at him. In that same moment the overlay prints his reason, "
     "and the plan: walk to the car, demand the keys, drive. Cost four.",
     gameplay('midnight1', [{"at": "0.05", "event": "T held at the SUV: clock races"},
                            {"at": "0.2", "event": "11:50 PM, F9: 'Goal: none yet'"},
                            {"at": "0.35", "event": "12:00 AM: plan WalkToCar > DemandKeysFromMani > Drive, cost 4; reason 'midnight: Selvam made him look small…'"},
                            {"at": "0.4", "event": "captions M1-M4: Advay, Selvam (two lines), the laugh, 'Nobody laughs at me. Nobody.'"}],
              "Midnight: the humiliation captions and the plan, F9 open."))

beat('overhear', 'PLAY',
     "Back at the car, the SUV is the Blender model from assignment three; the shrine and fence models stay in the A3 "
     "showcase, since the painted backdrop already shows them. T to one twenty-one: Manikandan is on the phone with "
     "Selvam, Hari listens to the end, and the clue goes into his phone notes, with a chime.",
     gameplay('overhear', [{"at": "0.05", "event": "T held to 1:21 AM"}, {"at": "0.3", "event": "E: overhear the Selvam call"},
                           {"at": "0.85", "event": "clue saved: phone-notes card"}], "Overhearing the Selvam call."))

beat('keys1', 'PLAY',
     "One forty. Advay walks up to the car and carries out his plan inside that one clock event. He demands the keys, Manikandan hands them "
     "over, and the overlay ticks off each step. Hari gets his second clue, and Advay is now committed to driving at dawn.",
     gameplay('keys1', [{"at": "0.3", "event": "1:40: Advay at the car, keys move to Advay"},
                        {"at": "0.4", "event": "overlay: steps ticked, Drive done"}], "Loop 1: Advay takes the keys."))

beat('ff_dawn', 'PLAY',
     "F9 off, T held, and the night runs out on the deck.",
     gameplay('ff_dawn', [{"at": "0.1", "event": "F9 off, T held"}, {"at": "0.9", "event": "5:49 AM"}], "Fast-forward to dawn."))

beat('fire1', 'STORY',
     "T again, then real time from four forty. At four forty-five rockets hit the village boats; Krish runs to the deck "
     "edge and burns his arm beating at the flames. At five twenty-five Advay walks over, says he'll take him to the "
     "hospital, and the two hurry to the SUV. The game adds: he has been drinking since ten.",
     gameplay('fire1', [{"at": "0.05", "event": "4:45 AM fire glow; B1-B3: rockets, nets on fire, Krish burned"}, {"at": "0.55", "event": "5:25 AM: C1 Advay offers the drive, C2 (drinking since ten)"}],
              "4:45 and 5:25 AM, loop 1 (Rev 5)."))

beat('crash', 'FAIL',
     "That's the failure: headlights, a horn, a crash you never see, and a card. Five fifty, the casuarina bend on "
     "ECR. Advay was driving. Krish was in the passenger seat. Then eight PM again: loop two, and Hari still has both clues.",
     gameplay('crash', [{"at": "0.05", "event": "dawn_crash: headlights, shake, horn"},
                        {"at": "0.25", "event": "white-out + crash card: '5:50 AM. The casuarina bend on ECR.' / 'Advay was driving. Krish was in the passenger seat.'"},
                        {"at": "0.7", "event": "8:00 PM loop 2: STARTLED, the repeat call"}],
              "The dawn crash, the stakes card, the loop reset.", db=-10.0),
     lead_silence_s=2.5)

beat('restart', 'PLAY',
     "Mid-call I pause and pick Restart night. The same loop starts over at eight PM, so the counter still says loop two.",
     gameplay('restart', [{"at": "0.25", "event": "P; Down to Restart night; Enter"},
                          {"at": "0.7", "event": "8:00 PM, loop 2 again, the call restarts"}], "Restart night."))

beat('quit1', 'PLAY',
     "After the repeat call, Hari's own thought: the car, the keys, Selvam. Then Quit to title. The title now offers "
     "Continue, night two, with focus on it. Quit closes the game. That's the end of the first launch.",
     gameplay('quit1', [{"at": "0.05", "event": "loop-2 thought caption (Selvam variant)"}, {"at": "0.35", "event": "P; Down, Down to Quit to title; Enter"},
                        {"at": "0.5", "event": "title: 'Continue — night 2' focused"},
                        {"at": "0.9", "event": "Down to Quit; Enter: the process ends"}], "Quit to title and Quit."))

beat('continue', 'PLAY',
     "A second launch, a separate process, with the same scratch save folder. The save survived: Continue, night two, "
     "already focused. Enter skips the comic and starts loop two at eight PM, both clues still in his notes.",
     gameplay('continue', [{"at": "0.0", "event": "relaunch: 'Continue — night 2' focused"},
                           {"at": "0.6", "event": "Enter: loop 2 at 8 PM, STARTLED, the repeat call"}],
              "Relaunch and Continue.", label="SECOND LAUNCH · " + LABEL))

beat('disha', 'PLAY',
     "Second launch, a second guest: Disha, by the gate. You keep looking at the sea, she tells Hari, like it owes you something.",
     gameplay('disha', [{"at": "0.2", "event": "walk to Disha"}, {"at": "0.4", "event": "E: disha_talk, two lines"}],
              "A talkable guest: Disha (Rev 7).", label="SECOND LAUNCH · " + LABEL))

beat('midnight2', 'PLAY',
     "F9 is open again, mid deck. At midnight the fence scene plays again, and Advay plans exactly what he planned in "
     "loop one, because he can't see that Manikandan is loyal. Then back to the car.",
     gameplay('midnight2', [{"at": "0.0", "event": "loop-2 thought caption"}, {"at": "0.1", "event": "F9 on: 'none yet'"},
                            {"at": "0.3", "event": "T held to 11:56"}, {"at": "0.5", "event": "12:00 AM: same plan, cost 4; captions M1-M4"}], "Loop 2 midnight plan.",
              label="SECOND LAUNCH · " + LABEL))

beat('ask', 'PLAY',
     "Now the choice exists, because both clues are known. Ask about Selvam. Manikandan agrees to keep the keys: "
     "a keys pose, a jingle, a third note. The overlay doesn't change, and it shouldn't. From what Advay believes, his plan still works.",
     gameplay('ask', [{"at": "0.05", "event": "E: choice; cursor down and back; Ask about Selvam"},
                      {"at": "0.75", "event": "keys to Manikandan, KEYS pose, note"},
                      {"at": "0.9", "event": "overlay unchanged: last replan still midnight"}], "Ask about Selvam.",
              label="SECOND LAUNCH · " + LABEL))

beat('replan', 'RECOVER',
     "One forty. He demands, he's refused, and the refusal is new information. His plan breaks, he replans inside "
     "the same event, and the fallback goal wins: save face, sulk on the deck, cost one. The overlay prints the reason. "
     "Then he turns away from the car.",
     gameplay('replan', [{"at": "0.2", "event": "1:40: refused"},
                         {"at": "0.3", "event": "overlay: Save face, SulkOnDeck cost 1, reason 'Manikandan refused…'"},
                         {"at": "0.7", "event": "Advay walks to the deck"}], "Refusal, replan, sulk.",
              label="SECOND LAUNCH · " + LABEL))

beat('fire2', 'STORY',
     "Loop two, mid deck. The rockets and the fire happen again; asking about Selvam didn't stop them. But at five "
     "twenty-five it's Manikandan who walks Krish to the car, because he still has the keys.",
     gameplay('fire2', [{"at": "0.05", "event": "4:45 AM captions (Rev 5)"}, {"at": "0.55", "event": "5:25 AM: S1 Manikandan drives Krish"}],
              "4:45 and 5:25 AM, loop 2 (Rev 5).", label="SECOND LAUNCH · " + LABEL))

beat('safe', 'COMPLETE',
     "Fast-forward again. No headlights this time: a sunrise and the end card. The save now marks the night completed.",
     gameplay('safe', [{"at": "0.4", "event": "5:50 AM: safe dawn, sunrise"}, {"at": "0.75", "event": "end card"}],
              "Safe dawn and the end card.", label="SECOND LAUNCH · " + LABEL))

beat('replay', 'PLAY',
     "Third launch. The title knows the night was completed: Replay from the last night. That starts loop two "
     "again, with the clues. Here I tap through the call, ask, and fast-forward to the end.",
     gameplay('replay', [{"at": "0.0", "event": "relaunch: 'Replay from the last night' focused"},
                         {"at": "0.6", "event": "Enter: loop 2 at 8 PM"}], "Replay after completion.",
              label="THIRD LAUNCH · " + LABEL))

beat('restart_r', 'PLAY',
     "On the end card, R starts a new night: loop one, the clues cleared, and the save reset with them.",
     gameplay('restart_r', [{"at": "0.1", "event": "end card"}, {"at": "0.6", "event": "R: 8 PM, loop 1, Amma's first call"}],
              "R on the end card.", label="THIRD LAUNCH · " + LABEL))

beat('corrupt', 'FAIL',
     "Last launch. Before it, I overwrote the save file with broken JSON, outside the game. The title says it "
     "couldn't read the progress and will start fresh, with Continue hidden. Then Quit.",
     gameplay('corrupt', [{"at": "0.0", "event": "warning: 'Saved progress couldn't be read, starting fresh.'"},
                          {"at": "0.8", "event": "Down to Quit; Enter"}], "Corrupt save handling.",
              label="FOURTH LAUNCH · save corrupted beforehand, outside the game · scripted input · not a playtest"))

beat('cycle', 'REVISION',
     "Some of these screens were broken when I first filmed them, at the previous revision. The pause menu sat in the "
     "top-left corner at size zero, the save warning covered the subtitle, night captions outlived the dawn, and Advay "
     "popped in beside the car. Those were reported, and build run 7b wrote a test for each that failed first, these "
     "lines, then fixed them. What you just watched is the fixed build.",
     figure("Seen in the footage, fixed test-first", "RECORDED OUTPUT · run 7b's failing-first test lines (HANDOFF.md, Run 7b)",
            'evidence/cycle_terminal.png', "logs/run7b-see-fail-*/ and logs/run7b-gate, verbatim lines",
            [("Pause menu", "size 0, top-left → centred"), ("Save warning", "over subtitle → below menu"),
             ("Captions", "outlived dawn → cleared"), ("Advay at 1:40", "popped in → walks up")], [0.2, 0.35, 0.5, 0.62],
            "observed in this film's footage at 73ff5e7 (not shown) · fixed and gated at 647055e · HANDOFF.md Run 7b"))

GATE = 'logs/run9c-gate'   # the gate summary quoted on screen; switch to the gate of the captured revision
_gl = (REPO / GATE / 'SUMMARY.txt').read_text().splitlines()
RUNS = [l for l in _gl if ' exit=' in l]
N_RUNS = len(RUNS)
N_STARTER = sum(1 for l in RUNS if l.startswith('starter'))
OVERALL = next(l for l in _gl if l.startswith('overall:'))
AUDIT = next(l.split('RESULT: ', 1)[1] for l in RUNS if 'RESULT:' in l)
NUMW = {33: 'thirty-three', 34: 'thirty-four', 35: 'thirty-five', 36: 'thirty-six', 37: 'thirty-seven', 38: 'thirty-eight', 39: 'thirty-nine', 40: 'forty', 41: 'forty-one'}
beat('tests', 'EVIDENCE',
     f"What's checked, and how. The gate's summary lists {NUMW[N_RUNS]} test runs, overall pass. The {['', '', '', '', 'four'][N_STARTER]} teaching starter checks "
     "fail on purpose. An audit compared continuing from a save against a straight run, with zero mismatches. "
     "And a whole-night profile on this M1 Pro at this revision: ninety-nine percent of frames under twelve point two "
     "milliseconds at 720p, and one step of about three hundred thirty megabytes of video memory at twelve forty AM, "
     "flat after that, cause not identified. GPU time wasn't captured.",
     figure("What is checked, and how", "RECORDED OUTPUT · headless tests + one scripted windowed profile · not a playtest",
            'evidence/tests_terminal.png', f"{GATE}/SUMMARY.txt and profile_level.log, verbatim lines",
            [("Test runs", f"{N_RUNS} listed · {OVERALL.split(': ')[1]}"), ("Save vs straight audit", "0 mismatches"),
             ("Whole-night p99", "12.2 ms at 720p; VRAM +330 MB step"), ("GPU time", "not captured")], [0.12, 0.35, 0.6, 0.85],
            f"{GATE}/SUMMARY.txt · evidence/a10/performance/profile_level.log (797cd84) · PERFORMANCE.md §0"))

beat('export', 'EVIDENCE',
     "The Mac export was rebuilt at this same revision: a universal app, ad-hoc signed. Its title screen opens on this "
     "M1 Pro, and Gatekeeper rejects it, as the pitch predicted, so a stranger needs right-click, Open. Advay's worst "
     "decision step measured 0.135 to 0.181 milliseconds in three runs, under the half-millisecond budget. A day earlier, "
     "two of six runs went over, so that tail is noisy.",
     figure("The export, and the AI budget", "RECORDED OUTPUT · the export's title screen was captured; a full night in the export was not",
            'evidence/export_terminal.png', "evidence/a10/export and cost_goap logs, verbatim lines",
            [("macOS app", "universal · ad-hoc signed"), ("Gatekeeper", "rejected: right-click, Open"),
             ("Launch on M1 Pro", "Metal 4.0 · Forward+"), ("AI budget 0.5 ms", "max 0.135–0.181 ms, 3 runs")], [0.1, 0.3, 0.5, 0.75],
            "evidence/a10/export/{REVISION,codesign,gatekeeper}.txt, launch-smoke.log (export at 797cd84) · cost_goap_run1-3.log (797cd84) · PERFORMANCE.md §0"))

beat('verdict', 'VERDICT',
     "Let's recap with Claude. Working, in this capture: both menus with keyboard focus, the night's story beats staged "
     "on the deck, the crash card, a reset that keeps the clues, Advay's plan, refusal and replan, and a save that "
     "survives relaunches. Rough edges I saw: at the deck edge Advay and Krish come so close to the camera that they "
     "crowd the frame, the fire itself isn't in view from mid deck, and the SUV reads as a black silhouette at night. "
     "Untested: a whole night in the exported app, and any other Mac. Whether it's fun is a human's call.",
     remotion("ClaudeVerdictArtifact", {
         "artifactTitle": "Verdict", "artifactHeading": f"Vidiyum Mun, git {REV}, scripted capture.",
         "brandLabel": "@NikBearBrown",
         "artifactLines": ["Works (seen here): menus + focus, staged story beats, crash card, loop 2 keeps clues, GOAP plan / refusal / replan, save across relaunches.",
                           "Rough edges seen: Advay and Krish crowd the camera at the deck edge; the fire is out of view from mid deck; the SUV is a black silhouette at night.",
                           "Untested: a whole night in the exported app; a second Mac; fun (a human call).",
                           "Planned, not built: the rest of the GDD's ECR, driving, more loops."]},
         [{"at": "0.1", "event": "verdict card"}, {"at": "0.25", "event": "works"}, {"at": "0.5", "event": "rough edges"},
          {"at": "0.7", "event": "untested"}, {"at": "0.85", "event": "planned"}]),
     lead_silence_s=0.5)

YT = ("Here is my Godot game's save format and the planner that decides one NPC's actions. Write one scripted-input "
      "test that saves mid-night, quits, relaunches, continues, and then compares every planner field and the dawn "
      "outcome against a straight run. For each field, say why it could drift after a load.")
beat('yourturn', 'HANDOFF',
     "Your turn. Here is my Godot game's save format and the planner that decides one NPC's actions. Write one "
     "scripted-input test that saves mid-night, quits, relaunches, continues, and then compares every planner field and "
     "the dawn outcome against a straight run. For each field, say why it could drift after a load. Look for the field "
     "it forgets; that's usually your bug. Liam, in for Bear.",
     remotion("ClaudeComposerAsk", {
         "greeting": "Your turn.", "topic": TOPIC, "segment": "Your Save Test", "command": YT,
         "runningText": "paste this into Claude…", "folderLabel": "@NikBearBrown", "modelLabel": "Claude",
         "effortLabel": "High", "output": ["A save → quit → relaunch → continue test.", "Every planner field compared to a straight run.",
                                           "Why each field could drift: check it in your engine."], "animateTyping": True},
         [{"at": "0.05", "event": "'Your turn.'"}, {"at": "0.1", "event": "prompt types"}, {"at": "0.75", "event": "result lines"}]))

beat('outro', 'OUTRO', TITLE + ". At Nik Bear Brown.",
     remotion("ClaudeTitleOutro", {"title": TITLE, "slug": SLUG},
              [{"at": "0.0", "event": "title card"}, {"at": "0.3", "event": "@NikBearBrown + mascot"}]),
     kind="outro_voice", tail_hold_s=1.0,
     role_note="OUTRO-LOCK: ClaudeTitleOutro, exact title, @NikBearBrown, slug-seeded mascot, spoken never scored; no game audio.")

GAMEPLAY_QC = {
    "contrast_regions": [{"label": "capture caption band (film label)", "box": [0.074, 0.905, 0.62, 0.955]}],
    "contrast_reason": "Real engine footage reframed at 85 % inside title-safe. The film's essential text is the caption band under the footage; the game's own HUD, menu and dialogue text belongs to the footage and is inspected by eye in _qc frame samples, not by the contrast heuristic."}

ID = {}
beats = []
for i, b in enumerate(B):
    bid = f"B{i:02d}"
    ID[b.pop('key')] = bid
    b = {"beat_id": bid, **b}
    if b["shot"].get("type") == "GAMEPLAY":
        b["qc"] = GAMEPLAY_QC
        if ID.get('comic') == bid:
            b["qc"] = {**GAMEPLAY_QC, "sparse_by_design": True,
                       "sparse_reason": "The game's own black transition card ('...and Hari wakes up at 8 PM. Again.') ends the motion comic; real footage, not a film layout."}
        b["shot"]["evidence_media"] = f"media/{bid}.mp4"
    beats.append(b)

sheet_path = REEL / "beat_sheet.json"
old = {b["beat_id"]: b for b in json.loads(sheet_path.read_text()).get("beats", [])} if sheet_path.exists() else {}
for b in beats:
    b.setdefault("voice", "am_onyx"); b.setdefault("engine", "kokoro")
    prev = old.get(b["beat_id"])
    if prev and prev.get("narration_text") == b["narration_text"] and prev.get("shot", {}).get("capture") == b["shot"].get("capture"):
        for k in ("audio_file", "actual_duration_s", "speech_duration_s", "render_duration_s", "action_duration_s", "hold_s", "build"):
            if k in prev: b[k] = prev[k]
    if prev and prev.get("narration_text") == b["narration_text"] and b["shot"].get("type") != "GAMEPLAY":
        for k in ("audio_file", "actual_duration_s", "speech_duration_s", "render_duration_s", "build"):
            if k in prev: b[k] = prev[k]
        if prev.get("shot", {}).get("remotion", {}).get("props", {}).get("durationSeconds"):
            b["shot"]["remotion"]["props"]["durationSeconds"] = prev["shot"]["remotion"]["props"]["durationSeconds"]

sheet = {"metadata": {
    "title": TITLE, "slug": SLUG, "topic": TOPIC, "kind": "godot-waikthrough", "mode": "walker",
    "brand": "claude-liam", "register": "Teardown", "engine": "kokoro", "voice": "am_onyx", "voice_kokoro": "am_onyx",
    "palette": "claude", "style_preset": "claude", "ground": "#FAF9F5", "aspect_ratio": "16:9", "fit": "crop",
    "captions": False, "channel": "@NikBearBrown", "channel_title": "@NikBearBrown", "folderLabel": "@NikBearBrown",
    "greeting": "Vanakkam, Liam", "greeting_note": "hello lexicon: Vanakkam (Tamil), fits the Chennai setting.",
    "persona": "Liam (in for Bear)", "in_for_bear": True,
    "audience": "CSYE 7270 reviewers; a stranger deciding whether to open the build",
    "game": {"name": "walker-vidiyum-mun-shriram-a", "build_id": BUILD, "git_revision": REV,
             "engine": "Godot 4.7.2.stable.official.ed1daf0bf", "renderer": "Forward+ (Metal)"},
    "capture_logs": {k: f"capture/{v}" for k, v in SRC.items()}, "planning_only": not FINAL, "fps": 30},
  "beats": beats}
sheet_path.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n")

# ---- coverage.json -------------------------------------------------------------------------------
def sha(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for c in iter(lambda: f.read(1 << 20), b''):
            h.update(c)
    return h.hexdigest()

caps = {}
for k, take in TAKES.items():
    mp4 = REEL / f'capture/{take}.mp4'
    caps[take] = {"path": f"capture/{take}.mp4", "sha256": sha(mp4) if mp4.exists() else "MISSING",
                  "build_id": BUILD, "method": "scripted-input", "input_log": f"capture/{take}-inputs.jsonl"}

def ev(key, action_frac, obs, riff):
    tk, a, b = R[key]
    return {"capture": TAKES[tk], "beat_id": ID[key], "start_s": a, "action_s": round(a + (b - a) * action_frac, 3),
            "end_s": b, "observation": obs, "riff": riff}

F = [
 ("title-menu", [ev('title', 0.45, "Title shows New night and Quit (no save, no Continue); Down moves focus to Quit, Up back; Enter on New night.",
                    "Real Buttons with focus set on open replace a drawn title; keyboard-only works. Mouse not exercised.")]),
 ("controls-hint", [ev('title', 0.2, "Controls line under the menu lists Walk, Talk, Fast-forward, Pause, Mute keys.",
                       "Built from InputMap, so it can't drift from the bindings (source: intro.gd _controls_hint).")]),
 ("motion-comic", [ev('comic', 0.9, "Four panels play on their timers; Enter on the last panel goes to the 8 PM card and the deck.",
                      "Sets the stakes in 30 s; Esc-skip not exercised (DEBUGGING.md 6).")]),
 ("deck-8pm-phone-call", [ev('deck', 0.1, "8:00 PM loop 1, phone_buzz, incoming-call card, Amma/Hari lines advance on E.", "The loop's fixed start.")]),
 ("walk-cycle-scuffs-moths-marble", [ev('deck', 0.6, "Hari walks across the marble deck with the walk sheet, scuffs and moths visible.",
                                        "A5-A7 features live in one scene; whether motion reads is judged by eye in QC.")]),
 ("mute-toggles", [ev('deck', 0.85, "M dims the music icon then restores it; N dims SFX then restores it.", "Visual twin of an audio toggle.")]),
 ("talkable-guests", [ev('railing', 0.4, "E near Lakshmi aunty opens lakshmi_talk (two lines).", "Rev 7: four talkable guests."),
                      ev('disha', 0.5, "E near Disha opens disha_talk (two lines).", "Second guest, second launch.")]),
 ("a3-suv-model", [ev('overhear', 0.4, "Back at the SUV: the A3 Blender model in place of the flat card.", "Revision 3 amendment: SUV only; shrine and fence stay in the A3 showcase.")]),
 ("talk-krish", [ev('pause', 0.2, "E opens Krish's lines near him.", "Interaction is proximity + E.")]),
 ("pause-menu", [ev('pause', 0.6, "P opens PAUSED with Resume focused; Down/Down/Up/Up move focus; Enter on Resume unpauses.", "Real Buttons with focus on open."),
                 ev('restart', 0.4, "P mid-call, Down to Restart night, Enter: 8 PM again, loop 2.", "Restart keeps the loop number."),
                 ev('quit1', 0.4, "Pause, Quit to title: title returns with Continue — night 2 focused.", "Quit to title saves nothing extra; the loop-start save is what Continue reads.")]),
 ("fast-forward", [ev('midnight1', 0.2, "Holding T races the clock at the SUV.", "The game's own x8, not a test jump.")]),
 ("goap-debug-overlay", [ev('midnight1', 0.75, "F9 shows 'none yet' at 11:5x PM; at 12:00 AM the plan WalkToCar > DemandKeysFromMani > Drive, cost 4.",
                            "The overlay reads the planner, never writes it.")]),
 ("story-1030-argument", [ev('argument1', 0.6, "10:30 PM at 1x: A1 Vastav (one quiet night, officials at seven), A2 Advay (your dad bought this whole beach…).", "Rev 5: the first link of the chain, as captions.")]),
 ("story-445-fire-krish-burned", [ev('fire1', 0.25, "4:45 AM at 1x: B1 rockets at the boats, nets on fire; B2 Krish; B3 Krish's arm is burned.", "Rev 5: on the existing fire glow."),
                                  ev('fire2', 0.3, "Loop 2: the same 4:45 beat plays again.", "The ask doesn't stop the fire.")]),
 ("story-525-drive-by-key-holder", [ev('fire1', 0.8, "5:25 AM loop 1 (Advay has the keys): C1 'Get in, Krish…', C2 '(Advay has been drinking since ten.)', then the crash.", "The drive follows the key holder."),
                                    ev('fire2', 0.8, "5:25 AM loop 2 (keys with Manikandan): S1 Manikandan drives Krish.", "Same beat, other branch.")]),
 ("story-midnight-humiliation", [ev('midnight1', 0.45, "12:00 AM captions M1-M4 at the fence while F9 shows the midnight replan reason.", "Rev 4: Advay's motive on screen, not only in the bible.")]),
 ("overhear-clue", [ev('overhear', 0.85, "E at 1:2x AM: Manikandan's Selvam call; on close, the clue is saved to phone notes.", "Knowledge carries across loops.")]),
 ("goap-loop1-takes-keys", [ev('keys1', 0.35, "At 1:40 AM Advay demands and takes the keys; overlay ticks the steps.", "Decided within one clock event.")]),
 ("dawn-crash-failure", [ev('crash', 0.3, "5:50 AM: headlights, horn, white-out.", "The failure state.")]),
 ("story-crash-stakes-card", [ev('crash', 0.3, "During the white-out: '5:50 AM. The casuarina bend on ECR.' / 'Advay was driving. Krish was in the passenger seat.'", "Rev 4: the stakes, stated.")]),
 ("story-loop2-thought", [ev('quit1', 0.08, "After the repeat call: Hari (thinking) caption, Selvam variant (he knows KNOW_SELVAM).", "Rev 4 Beat 3: memory made visible.")]),
 ("loop-reset-recovery", [ev('crash', 0.85, "8:00 PM loop 2: STARTLED, the repeat call; knowledge kept.", "Recovery keeps the clues.")]),
 ("game-quit-button", [ev('quit1', 0.9, "Down to Quit, Enter: the game process ends (capture log ends; Movie Maker finalised).", "Quit is a real exit.")]),
 ("save-continue-across-relaunch", [ev('continue', 0.3, "New process: title shows Continue — night 2 focused; Enter starts loop 2 with both clues.",
                                       "Two separate launches; the save lives in user:// (scratch HOME).")]),
 ("goap-loop2-same-plan", [ev('midnight2', 0.8, "Loop 2 midnight plan identical to loop 1.", "He plans from beliefs; loyalty isn't visible.")]),
 ("ask-about-selvam", [ev('ask', 0.75, "Choice cursor down/up, Ask about Selvam; keys to Manikandan, KEYS pose, note; overlay unchanged.", "The player's lever.")]),
 ("goap-refusal-replan-sulk", [ev('replan', 0.3, "1:40 AM refused; overlay: Save face, SulkOnDeck cost 1, reason 'Manikandan refused…'; Advay walks off.",
                                  "Replan inside the same event.")]),
 ("safe-dawn-end-card", [ev('safe', 0.6, "5:50 AM sunrise, no crash; end card.", "Completion.")]),
 ("replay-after-completion", [ev('replay', 0.3, "Third launch: 'Replay from the last night' focused; Enter starts loop 2.", "Completion persists.")]),
 ("end-card-restart", [ev('restart_r', 0.6, "R on the end card: loop 1, 8 PM, first call.", "New night clears progress.")]),
 ("save-load-error-handling", [ev('corrupt', 0.2, "Corrupt file: warning line on the title; Continue hidden. (The newer-version and unwritable outcomes are NOT shown in this film; test_a10_save.gd covers them headless.)", "Failure handling on load.")]),
]
features = [{"id": fid, "status": "implemented", "evidence": e} for fid, e in F]
features += [
 {"id": "gdd-open-world-ecr-driving", "status": "planned", "evidence": [], "reason": "GAME-BIBLE §2 world beyond the villa deck; not built in this slice."},
]
cov = {"schema_version": 1, "game": {"name": "walker-vidiyum-mun-shriram-a", "build_id": BUILD}, "captures": caps, "features": features}
(REEL / 'coverage.json').write_text(json.dumps(cov, indent=1, ensure_ascii=False) + "\n")

words = sum(len(b['narration_text'].split()) for b in beats)
game = sum(b - a for _, a, b in R.values())
print(f"wrote beat_sheet.json ({len(beats)} beats, {words} words ~{words / 2.7:.0f} s) + coverage.json · gameplay {game:.1f} s · final={FINAL}")
for k, (tk, a, b) in R.items():
    print(f"  {ID[k]} {k:10s} {TAKES[tk]} {a:7.2f}-{b:7.2f} ({b - a:5.1f} s)")
