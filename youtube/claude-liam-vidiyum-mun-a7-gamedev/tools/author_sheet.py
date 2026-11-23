#!/usr/bin/env python3
"""Author beat_sheet.json for the A7 film "Vidiyum Mun, Walk and Flinch" (godot-gamedev, walker mode).
Adapted from the A6 reel's author_sheet.py. Code excerpts (godot/...) are located by an anchor line and copied
verbatim (GodotDevWorkbench beats, hash-checked by verify_gamedev.py); each is followed by its result beat
(code-then-result-v1). Board excerpts from root docs are copied verbatim by anchor, with their line numbers.
Re-running keeps measured audio fields for beats whose narration did not change.
"""
import json, sys
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
GODOT = REPO / 'godot'
sys.path.insert(0, str(REEL / 'tools'))
from source_snapshot import snapshot  # noqa: E402

TITLE = "Vidiyum Mun, Walk and Flinch"
SLUG = "claude-liam-vidiyum-mun-a7-gamedev"
TOPIC = "WALKER · GODOT GAMEDEV · A7 ANIMATION"
PROJECT = "Vidiyum Mun"
BUILD, _rows = snapshot(REPO)
REV = (REEL / 'evidence/source-revision.txt').read_text().split()[0]
SAY = {'0': 'oh', '1': 'one', '2': 'two', '3': 'three', '4': 'four', '5': 'five', '6': 'six', '7': 'seven',
       '8': 'eight', '9': 'nine', 'a': 'A', 'b': 'B', 'c': 'C', 'd': 'D', 'e': 'E', 'f': 'F'}
REV_SPOKEN = ' '.join(SAY[c] for c in REV)
FIX = "FIXTURE · godot/previews/hari_anim_preview.tscn over the real slice · Movie Maker 30 fps · captured by Shriram"
SCRIPTED = "SCRIPTED INPUT · real slice.tscn, keys sent as input events · Movie Maker 30 fps · current build"
HEADLESS = "HEADLESS LOG · recorded test output, lines verbatim · not engine footage"
ANNOT = "FILM ANNOTATION (Claude) over the committed PNG"

def excerpt(root, rel, anchor, n, offset=0):
    lines = (root / rel).read_text().splitlines()
    hits = [i for i, l in enumerate(lines) if anchor in l]
    if len(hits) != 1:
        raise SystemExit(f'anchor {anchor!r} matched {len(hits)} lines in {rel}')
    s = hits[0] + offset
    return {'path': rel, 'start_line': s + 1, 'end_line': s + n, 'text': '\n'.join(lines[s:s + n])}

def line_of(ex, needle):
    for i, l in enumerate(ex['text'].split('\n')):
        if needle in l:
            return ex['start_line'] + i
    raise SystemExit(f'{needle!r} not in excerpt {ex["path"]}')

def doc(rel, anchor):
    ex = excerpt(REPO, rel, anchor, 1)
    return ex['start_line'], ex['text'].strip()

EX = {
    'B03': excerpt(GODOT, 'tests/test_a7_clips_readback.gd', 'Animation.TYPE_BLEND_SHAPE:', 8),
    'B06': excerpt(GODOT, 'autoload/story.gd', 'func _process(delta: float) -> void:', 10),
    'B08': excerpt(GODOT, 'tools/bake_hari_clips.gd', 'const FLINCH_FPS := 30.0', 10),
    'B10': excerpt(GODOT, 'animations/walk_right.tres', 'length = 0.7636363636363634', 14),
    'B12': excerpt(GODOT, 'scenes/hari_anim_state.gd', 'func _on_state(state: String) -> void:', 11),
    'B14': excerpt(GODOT, 'animations/startled.tres', 'tracks/2/path = NodePath("StartleRig/Root:position")', 12, offset=-3),
}
A1O = doc('CHANGE-BRIEF.md', '- **Object:** `Hari/WalkSheet`, a `Sprite3D`.')
A1B = doc('CHANGE-BRIEF.md', '- **Behavior:** Loops while WALK is shown')
A2O = doc('CHANGE-BRIEF.md', '- **Object:** `Hari/StartleRig`.')
A2B = doc('CHANGE-BRIEF.md', '- **Behavior:** Plays once on entry')
AUTH = doc('CLAUDE.md', '## One authority')
AUTH_WS = doc('CLAUDE.md', '| `Hari/WalkSheet` `frame`')
AUTH_MOD = doc('CLAUDE.md', '| `modulate` of `Sprite`')
AUTH_SEL = doc('CLAUDE.md', '| Clip selection and `AnimationPlayer.speed_scale`')
SWAP = doc('CHANGE-BRIEF.md', 'The old distance-based texture swap is removed')
HIDE = doc('godot/scenes/hari.gd', 'sprite.visible = not state in ANIMATED_STATES')
F1 = doc('FRICTIONAL.md', '- **Step 1, interrupted session.**')
F2 = doc('FRICTIONAL.md', 'The first torso/legs split put the tip of the right slipper')
T1 = doc('TEST-REPORT.md', 'change is presentation-only. Two expected values in the first draft were Claude')
T2 = doc('TEST-REPORT.md', '- **One fix while writing:** the first draft read the flash timer before the P tap')
M4 = doc('logs/a7-mutations/SUMMARY.txt', 'first attempt: --import aborted')
OV = doc('TEST-REPORT.md', "- Shriram kept the hop, overruling that part of Claude's reading.")
CB4 = doc('CHANGE-BRIEF.md', 'Parts A–L drafted with ChatGPT assistance')
S179 = doc('SOURCES.md', "- **Hari's walk sheet and startled cutout parts:** derived by committed scripts")
S9 = doc('SOURCES.md', '| FLUX.2 [klein] 4B (Black Forest Labs)')
REF = doc('CHANGE-BRIEF.md', 'not measurements; the frame strip and play will test them.')

def remotion(pattern, props, show, **kw):
    return {"type": "GRAPHIC", "class": "SHOW", "source": "remotion", "show": show,
            "remotion": {"pattern": pattern, "props": props}, **kw}

def workbench(bid, title, notes, cues, font=26):
    ex = EX[bid]
    return remotion("GodotDevWorkbench", {
        "mode": "code", "title": title, "project": PROJECT, "path": "godot/" + ex['path'],
        "source": f"Godot editor reconstruction · godot/{ex['path']} lines {ex['start_line']}–{ex['end_line']} · git {REV}",
        "code": ex['text'], "startLine": ex['start_line'], "codeFontSize": font,
        "inspectorLabel": "Source notes — not Inspector values", "notes": notes,
        "cue_fracs": [{"frac": f, "line": line_of(ex, needle), "label": lab} for f, needle, lab in cues],
        "cues": [], "output": [f"Godot editor reconstruction · git {REV}"]},
        [{"at": str(f), "event": f"line highlight: {lab}"} for f, _, lab in cues])

def board(title, section, excerpt_text, status, visual, cards, card_fracs, show):
    return remotion("GodotDesignBoard", {
        "title": title, "section": section, "excerpt": excerpt_text, "source": "", "status": status,
        "visualLabel": visual, "layout": "cards", "cards": cards,
        "cue_fracs": [{"frac": f, "card": i} for i, f in enumerate(card_fracs)], "cues": []}, show)

def own(bid, label, show, note, segments):
    """Own media built by tools/make_media.py from real captures, Shriram's strips and recorded logs."""
    return {"type": "GAMEPLAY", "class": "SHOW", "source": "own", "treatment": "none", "label": label,
            "segments": segments, "evidence_media": f"media/{bid}.mp4", "show": show, "note": note}

def still(src, label, w=1.0, crop=None):
    s = {"kind": "still", "src": src, "w": w, "label": label}
    if crop: s["crop"] = crop
    return s

def clip(src, a, b, label, speed=1.0, crop=None):
    s = {"kind": "clip", "src": src, "start_frame": a, "end_frame": b, "speed": speed, "label": label}
    if crop: s["crop"] = crop
    return s

CAP = "capture/a7_play.avi"

beats = [
 {"beat_id": "B00", "act": "ASK",
  "role_note": "Walker B00. Illustrative reconstruction of the ask (labelled), never a transcript.",
  "narration_text": "Vanakkam, this is Liam, in for Bear. The prompt on screen is a reconstruction, not a transcript. Assignment seven for Vidiyum Mun: two animations, what drives them, and how they were checked.",
  "shot": remotion("ClaudeComposerAsk", {
      "greeting": "Vanakkam, Liam", "topic": "ILLUSTRATIVE RECONSTRUCTION · NOT A TRANSCRIPT", "segment": "Vidiyum Mun · A7",
      "command": "Please use Walker to convert my game design document about Vidiyum Mun, a time-loop mystery at a beach party on ECR, Chennai, into two animations for Hari: a looping walk cycle from his own sprite sheet, and a one-shot startled flinch on a cutout rig. Add read-back tests, state tests and a frame strip.",
      "runningText": "reading CHANGE-BRIEF.md and godot/…", "folderLabel": "@NikBearBrown", "modelLabel": "Claude", "effortLabel": "High",
      "output": ["walk_right · walk_left · startled · read-back 147/147.", "state, authority and edges 102/102 · pins 19/19.",
                 "Three mutations: each exit 1."]},
      [{"at": "0.05", "event": "composer; greeting"}, {"at": "0.15", "event": "topic: ILLUSTRATIVE RECONSTRUCTION"},
       {"at": "0.25", "event": "the Walker ask types"}, {"at": "0.7", "event": "three result lines"}])},
 {"beat_id": "B01", "act": "BLUF", "lead_silence_s": 0.6,
  "role_note": "Hesitant writer; single-word correction 'repeats' -> 'commits'.",
  "narration_text": "Two clips for Hari. A walk cycle that loops for as long as he walks, and a startled flinch that plays once and commits. Then four questions, the tests that read the clips back, and what only eyes could judge.",
  "shot": remotion("BrutalistHesitantWriter", {
      "contextTitle": "What this film shows",
      "text": "Two clips for Hari.\nA walk that loops.\nA flinch that repeats.",
      "triggerWords": "repeats", "replacementWords": "commits",
      "fontSize": 84, "lineSpacing": 2.6, "align": "center", "seed": "vidiyum-a7",
      "mistakeRate": 2, "hesitateWithin": 0, "hesitateBetween": 1, "charMs": 8,
      "ink": "#3D3929", "accent": "#D97757", "bg": "#FAF9F5"},
      [{"at": "0.08", "event": "lines one and two type"}, {"at": "0.5", "event": "'repeats' struck; 'commits' typed"}])},
 {"beat_id": "B02", "act": "SETUP",
  "role_note": "Game, both clips, routes, loop vs commit, the commits that built them (CHANGE-BRIEF A.1, A.2).",
  "narration_text": "Vidiyum Mun is a 3D narrative walker in Godot four point seven point two: a time loop at a beach party in Chennai. Clip one, a sprite clip: four cells of Hari's own art on a Sprite 3D called Walk Sheet, looping while he walks. Clip two, a cutout rig: two flat parts, legs and torso, that flinch once at the start of every loop from loop two, complete their one point two seconds, and hold the last pose.",
  "shot": board("One game, two clips",
      f"CHANGE-BRIEF.md lines {A1O[0]}, {A1B[0]}, {A2O[0]}, {A2B[0]} (verbatim) · git {REV}",
      f"{A1O[0]}: {A1O[1]}\n{A1B[0]}: {A1B[1]}\n\n{A2O[0]}: {A2O[1]}\n{A2B[0]}: {A2B[1]}",
      "SPEC · Shriram's brief, written before the first setup prompt", "Two clips, two routes",
      [{"label": "Game", "text": "Vidiyum Mun · Godot 4.7.2 · Forward+ · 3D narrative walker"},
       {"label": "Sprite clip · loops", "text": "Hari/WalkSheet · walk_right / walk_left · LOOP_LINEAR"},
       {"label": "Rig clip · commits", "text": "StartleRig/Root: Legs + Waist/Torso · startled · LOOP_NONE"},
       {"label": "Commits", "text": "clips 121cee1 · wiring a5a6d2a · r1 b50089b"}],
      [0.1, 0.3, 0.6, 0.88],
      [{"at": "0.05", "event": "spec excerpt"}, {"at": "0.3", "event": "sprite clip"}, {"at": "0.6", "event": "rig clip"}])},
 {"beat_id": "B03", "act": "CODE",
  "role_note": "Q1: what a clip is; track_problems resolves each track's subname. Paired result B04 (subname mutation).",
  "narration_text": "Question one: what is a clip? A list of tracks, each a path to a node and a property, with keys in time. Name a property that doesn't exist, and Godot plays nothing on that track, without an error. So the read-back test walks every track, finds its node, and for a property track asks one thing: is the subname a property of that node? If not, it's a problem.",
  "shot": workbench("B03", "Question 1 · What a clip is",
                    [{"label": "a track", "value": "node path : property"},
                     {"label": "missing property", "value": "plays nothing, no error"},
                     {"label": "this test", "value": "sub in node?"}],
                    [(0.45, '_:', 'a property track'),
                     (0.65, 'if not (sub in node):', 'does the node have it?'),
                     (0.85, 'has no property %s', 'a problem')], font=28)},
 {"beat_id": "B04", "act": "RESULT",
  "role_note": "Result of B03: the recorded subname mutation (diff, FAIL lines, exit 1); grep shows no engine message.",
  "narration_text": "Claude broke it on purpose, in a separate worktree: rotation, spelt rotaton, in the startled clip. No engine message: every line that names rotaton is the test's own. Even the check that it is a value track passed. Only track problems caught it: Waist has no property rotaton. Exit one.",
  "shot": own("B04", HEADLESS,
              [{"at": "0.0", "event": "diff, FAIL lines, exit 1"}],
              "Recorded mutation output, verbatim.",
              [still("evidence/terminal_subname.png", f"{HEADLESS} · logs/a7-mutations/subname.*", 1)])},
 {"beat_id": "B05", "act": "QUESTION",
  "role_note": "Q2: one authority (CLAUDE.md table, verbatim), the removed swap, hari.gd hiding Sprite, slice.gd tint as a second writer.",
  "narration_text": "Question two: one authority. Exactly one script writes each animated property. The Animator writes Walk Sheet's frame, flip and bob, and the rig's root and waist. The adapter is the only caller of play. Hari's script keeps the old sprite, and hides it during walk and startled. With two writers, two presentations fight, which is why the old distance-driven texture swap was removed. One honest exception: slice dot g d tints the new sprites' modulate for the lamp light, a second writer of a property no clip keys.",
  "shot": board("Question 2 · One authority",
      f"CLAUDE.md lines {AUTH_WS[0]}, {AUTH_SEL[0]}, {AUTH_MOD[0]} · hari.gd:{HIDE[0]} (verbatim) · git {REV}",
      f"{AUTH_WS[0]}: {AUTH_WS[1]}\n{AUTH_SEL[0]}: {AUTH_SEL[1]}\n{AUTH_MOD[0]}: {AUTH_MOD[1]}\nhari.gd:{HIDE[0]}: {HIDE[1]}",
      "RULE · CLAUDE.md, reviewed by Claude", "Who writes what",
      [{"label": "Hari/Animator", "text": "WalkSheet frame, flip_h, visible, bob · Root, Waist"},
       {"label": "Hari/AnimState", "text": "the only play() caller · speed_scale"},
       {"label": "hari.gd", "text": f"legacy Sprite, hidden in WALK/STARTLED · old distance swap removed (CHANGE-BRIEF.md:{SWAP[0]})"},
       {"label": "slice.gd (second writer)", "text": "modulate tint, never keyed"}],
      [0.15, 0.3, 0.42, 0.82],
      [{"at": "0.05", "event": "table rows"}, {"at": "0.82", "event": "the modulate exception"}])},
 {"beat_id": "B06", "act": "CODE",
  "role_note": "Q3: two clocks. Story's flash timer in _process (story.gd:45-54). Paired result B07.",
  "narration_text": "Question three: two clocks. Story's flash timer counts down by delta in underscore process, the process tick, and pops the flash when it reaches zero. The Animator advances on the process tick too, its default mode, which the read-back pins. Movement runs on the sixty hertz physics tick, and the game reads no gameplay fact from a clip.",
  "shot": workbench("B06", "Question 3 · Two clocks",
                    [{"label": "flash timer", "value": "process tick"},
                     {"label": "Animator", "value": "process tick (PROCESS_IDLE)"},
                     {"label": "movement", "value": "physics tick, 60 Hz"}],
                    [(0.15, 'func _process(delta: float) -> void:', 'process tick'),
                     (0.4, '_flashes[0][1] -= delta', 'counts down by delta'),
                     (0.6, '_flashes.pop_front()', 'flash ends')], font=30)},
 {"beat_id": "B07", "act": "RESULT",
  "role_note": "Result of B06: r0 frame log (one-frame hold at 10-11), the state test's end alignment, this film's pause rows.",
  "narration_text": "Measured. In Shriram's fixture run, the log shows clip frame zero on both log frames ten and eleven: Story's signal and the Animator are one process frame apart, a thirtieth of a second at thirty. The state test asserts that the clip and the flash end within one frame, and both ended on frame seventy-one. And in this film's capture, the frame that pauses lets Story tick once more than the clip; the frame that unpauses evens them again.",
  "shot": own("B07", HEADLESS,
              [{"at": "0.0", "event": "frame log, state test, pause rows"}],
              "Recorded logs, verbatim lines (capture rows: columns selected).",
              [still("evidence/terminal_clocks.png", f"{HEADLESS} · logs/startled_r0_frames.log (Movie Maker run) · test_a7_state · this film's capture log", 1)])},
 {"beat_id": "B08", "act": "CODE",
  "role_note": "Q4: feel in frames. The bake tool's constants copy Part D's table. Paired result B09.",
  "narration_text": "Question four: designing feel in frames. Shriram's brief counts the flinch at thirty frames a second: startup, frames zero to five; active, six to seventeen; recovery, eighteen to thirty-five. The bake tool copies its keys. Frame six: the peak, a jolt of five hundredths of his height, and an eleven degree lean back. Frame eighteen: recovery begins. Thirty-six frames in all, the STARTLED flash's one point two seconds.",
  "shot": workbench("B08", "Question 4 · Feel in frames",
                    [{"label": "rate", "value": "30 fps · 36 frames = 1.2 s"},
                     {"label": "peak (frame 6)", "value": "jolt 0.05 h · lean 11°"},
                     {"label": "recovery (18)", "value": "jolt 0.04 h · lean 8°"}],
                    [(0.12, 'const FLINCH_FPS := 30.0', '30 fps'),
                     (0.45, '[6, 0.05, 1.04, 0.93, 11.0]', 'frame 6: peak'),
                     (0.65, '[18, 0.04, 1.02, 0.96, 8.0]', 'frame 18: recovery'),
                     (0.85, 'const FLINCH_LENGTH := 36', '36 frames')], font=25)},
 {"beat_id": "B09", "act": "RESULT",
  "role_note": "Result of B08: phase table beside the baked key times and read-back; the rig's two parts; r0 strip at phase boundaries.",
  "narration_text": "Side by side: the brief's phase table, the key times as baked, zero, point two, point six and one point two seconds, and the read-back, each key on its frame. The rig is two flat parts, cut from Hari's startled art at the shirt hem by a committed script. Then Shriram's fixture strip at each phase boundary, clip frames zero, three, six, twelve, eighteen, twenty-seven, thirty-five and thirty-six, recaptured after the first strip's labels proved one frame off. The counts are design targets, not measurements: the reference clip could not be measured, and isn't shown.",
  "shot": own("B09", FIX,
              [{"at": "0.0", "event": "table vs key times"}, {"at": "0.45", "event": "rig parts"}, {"at": "0.6", "event": "r0 strip"}],
              "Verbatim brief rows, resource line and log lines; the committed parts; Shriram's fixture strip.",
              [still("evidence/table_phase.png", "CHANGE-BRIEF.md Part D, Shriram's table · lines verbatim", 0.9),
               still("evidence/table_keys.png", "godot/animations/startled.tres · logs/test_a7_clips_readback_60fps.log · lines verbatim", 0.7),
               still("evidence/rig_parts.png", f"{ANNOT}s · startled_legs.png, startled_torso.png (scripts/split_hari_startled.py)", 0.8),
               still("evidence/strip_r1b_boundaries.png", f"{FIX} · r1b, commit 24dd0d5 · tiles labelled from logs/startled_r1b_frames.log", 1.2)])},
 {"beat_id": "B10", "act": "CODE",
  "role_note": "The sheet's frame track: walk_right.tres (baked). Paired result B11 (sheet slicing + walk in play).",
  "narration_text": "Now the sprite clip itself, as the bake tool wrote it. Length point seven six four seconds. Loop mode one, linear: it wraps. Step: one frame period, point one nine one seconds. Track zero keys Walk Sheet's frame, with update one, discrete, so each cell holds until the next key. Four keys: cells zero, one, two, three.",
  "shot": workbench("B10", "The frame track that reads the sheet",
                    [{"label": "loop_mode 1", "value": "LOOP_LINEAR"},
                     {"label": "update 1", "value": "UPDATE_DISCRETE"},
                     {"label": "keys", "value": "cells 0–3, every 0.19091 s"}],
                    [(0.12, 'length = 0.7636363636363634', 'length'),
                     (0.25, 'loop_mode = 1', 'loops'),
                     (0.38, 'step = 0.19090909', 'one frame period'),
                     (0.55, 'tracks/0/path = NodePath("WalkSheet:frame")', 'WalkSheet:frame'),
                     (0.72, '"update": 1,', 'discrete'),
                     (0.88, '"values": [0, 1, 2, 3]', 'cells 0–3')], font=23)},
 {"beat_id": "B11", "act": "RESULT",
  "role_note": "Result of B10: the sheet and its 4x1 slicing (annotated), then the walk in real play (SCRIPTED INPUT).",
  "narration_text": "The sheet: walk one to four, Hari's own FLUX two Klein art from assignment two, packed by a committed script into four cells of two eighty-six by six ninety-two pixels. Contact, passing, contact, passing. In real play, with D and then A held through input events, the cells advance with his steps, and the clip's speed follows his speed. Turning left switches to walk left at the same position, with flip h keyed in that clip. And Shriram's fixture frames across one cycle: cells zero, one, two, three, then zero after the wrap.",
  "shot": own("B11", SCRIPTED,
              [{"at": "0.0", "event": "sheet sliced 4 x 1"}, {"at": "0.35", "event": "D held: walk_right"}, {"at": "0.75", "event": "A held: walk_left"}],
              "Annotated sheet, the scripted capture, then Shriram's walk FIXTURE frames.",
              [still("evidence/sheet_sliced.png", f"{ANNOT} · godot/assets/art/hari/walk_sheet.png · 1144 × 692, hframes 4, vframes 1", 1),
               clip(CAP, 30, 108, f"{SCRIPTED} · D held: walk_right · HALF SPEED", speed=0.5),
               clip(CAP, 108, 160, f"{SCRIPTED} · A held: walk_left, flip_h keyed · real time"),
               still("evidence/walk_cycle_relabelled.png", f"{FIX} · walk · captures/walk/r0/ · tiles labelled from logs/walk_r0_frames.log", 0.6)])},
 {"beat_id": "B12", "act": "CODE",
  "role_note": "The adapter: listens to Story.hari_state_changed; WALK / STARTLED / hidden. Paired result B13.",
  "narration_text": "The state machine stays in Story. This adapter only listens. On hari state changed: walk plays walk right or walk left, seeked to the phase Hari's walked distance already implies. Startled plays the flinch from frame zero. Every other state plays hidden, and the old sprite returns. A state that doesn't change emits nothing, so nothing restarts.",
  "shot": workbench("B12", "The state machine plays the clips",
                    [{"label": "connected (line 13) to", "value": "Story.hari_state_changed"},
                     {"label": "writes", "value": "play(), seek(), speed_scale"},
                     {"label": "never writes", "value": "game state"}],
                    [(0.1, 'func _on_state(state: String) -> void:', 'on hari_state_changed'),
                     (0.3, '_play_walk(fmod(hari._travel, CYCLE_M) / Spec.WALK_SPEED)', 'walk, in phase'),
                     (0.55, 'animator.play(&"startled")', 'startled'),
                     (0.65, 'animator.seek(0.0, true)', 'from frame 0'),
                     (0.8, 'animator.play(&"hidden")', 'every other state')], font=25)},
 {"beat_id": "B13", "act": "RESULT",
  "role_note": "Result of B12: SCRIPTED INPUT capture, interrupts in startup / active / recovery (evidence/a7_play_frames.txt).",
  "narration_text": "Real play, scripted input. Loop two is started by a script call, as a crash does. Run one, facing left, in startup: E advances Amma's line under the flash, and P freezes the flinch on clip frame four. Run two, facing right, in active: E, then P freezes frame fourteen. Run three, in recovery: E, then D held, and Hari doesn't move; P freezes frame thirty-two. Each time the flinch plays through once, and holds its last pose until the dialogue moves on.",
  "shot": own("B13", SCRIPTED,
              [{"at": "0.0", "event": "run 1 startup"}, {"at": "0.3", "event": "run 2 active"}, {"at": "0.55", "event": "run 3 recovery"}, {"at": "0.85", "event": "frame log"}],
              "Scripted capture at half speed, then the per-frame log rows.",
              [clip(CAP, 172, 240, f"{SCRIPTED} · run 1, STARTUP: E on clip frame 2, P freezes clip frame 4 · HALF SPEED", speed=0.5),
               clip(CAP, 301, 372, f"{SCRIPTED} · run 2, ACTIVE: E on clip frame 10, P freezes clip frame 14 · HALF SPEED", speed=0.5),
               clip(CAP, 420, 500, f"{SCRIPTED} · run 3, RECOVERY: E, D held (locked), P freezes clip frame 32 · HALF SPEED", speed=0.5),
               still("evidence/terminal_runs.png", "evidence/a7_play_frames.txt · this film's per-frame log · rows verbatim, columns selected", 1)])},
 {"beat_id": "B14", "act": "CODE",
  "role_note": "Tuning r1: the start key's transition, as baked in startled.tres. Paired result B15.",
  "narration_text": "One tuning change. Shriram, in play: the flinch felt like a pendulum. Claude traced it to its own choice in the bake tool, not the brief's: the start key eased in, transition two. Revision one makes it zero point four, fastest on frame zero. Here's the baked Root position track: transitions zero point four, one, zero point five, one.",
  "shot": workbench("B14", "Revision r1: snap out of frame 0",
                    [{"label": "start key", "value": "transition 2.0 → 0.4"},
                     {"label": "unchanged", "value": "keys 0/6/18/36, values"},
                     {"label": "approved", "value": "Shriram: \"Approve 0.4\""}],
                    [(0.3, 'tracks/2/path = NodePath("StartleRig/Root:position")', 'Root position'),
                     (0.55, '"times": PackedFloat32Array(0, 0.2, 0.6, 1.2),', 'key times'),
                     (0.75, '"transitions": PackedFloat32Array(0.4, 1, 0.5, 1),', '0.4 at frame 0')], font=26)},
 {"beat_id": "B15", "act": "RESULT",
  "role_note": "Result of B14: r0 vs r1 compare strip (FIXTURE), Claude's prediction vs the r1 log, Shriram's verdict.",
  "narration_text": "Claude predicted eighty-two percent of the way to the peak at clip frame three, against twenty-five in r zero. The r one log read eighty-two: seven point two centimetres and nine point one degrees. In Shriram's frames at clip four, r one already leans and lifts; from clip seven on, the two match. Claude's r zero reading had also flagged the nine centimetre hop. Shriram kept it. Shriram's verdict: now I feel this is much more natural way of startling. Kept.",
  "shot": own("B15", FIX,
              [{"at": "0.0", "event": "r0 / r1 strip"}, {"at": "0.5", "event": "prediction, log, verdict"}],
              "Shriram's fixture comparison strip, then verbatim TUNING.md lines and log lines.",
              [still("evidence/compare_r0_r1_relabelled.png", f"{FIX} · r0 top / r1 bottom · tiles relabelled from the r0 / r1 logs", 1.1),
               still("evidence/table_tuning.png", "TUNING.md · logs/startled_r0_frames.log · logs/startled_r1_frames.log · lines verbatim", 1),
               still("evidence/table_verdict.png", "TEST-REPORT.md · TUNING.md · lines verbatim", 0.8)])},
 {"beat_id": "B16", "act": "PROOF",
  "role_note": "What the read-backs proved; the three mutations and the empty-cache run; what no headless run shows.",
  "narration_text": "What the tests proved. Read-back: one forty-seven of one forty-seven. State, authority and edges: one oh two of one oh two. The pins: nineteen of nineteen on the code before assignment seven, and nineteen after. Re-run for this film, the same counts. Three mutations each exited one: the misspelt subname, walk right set to no loop, and a frame key past the sheet's last cell. An empty-cache import passed, after one aborted attempt. And no headless run draws a frame: whether the motion reads took strips and Shriram's eyes.",
  "shot": own("B16", HEADLESS,
              [{"at": "0.0", "event": "counts"}, {"at": "0.45", "event": "mutations"}, {"at": "0.85", "event": "headless limit"}],
              "Recorded output, verbatim.",
              [still("evidence/terminal_counts.png", f"{HEADLESS} · logs/ and this film's re-run (evidence/rerun/)", 1),
               still("evidence/terminal_mutations.png", f"{HEADLESS} · logs/a7-mutations/SUMMARY.txt · CLAUDE.md", 1.1)])},
 {"beat_id": "B17", "act": "LIMITS",
  "role_note": "Agent mistakes caught (FRICTIONAL, TEST-REPORT, mutations SUMMARY); the strip reading Shriram overruled.",
  "narration_text": "What went wrong, and how it was caught. The step one agent stopped at its turn limit, after forty-one turns and four permission denials. Its draft named the node wrongly, said the clips were editor-authored, and called Animated Sprite 3D a Godot three name. Claude's review fixed them. Claude's own: the first cutout put the right slipper's tip in the torso; two pin values were estimates, corrected to observed ones; the state test read the flash timer before the P tap; and one empty-cache import aborted, then passed on a re-run.",
  "shot": board("What the agents got wrong",
      f"Quoted verbatim from FRICTIONAL.md, TEST-REPORT.md and logs/a7-mutations/SUMMARY.txt · git {REV}",
      f"FRICTIONAL.md:{F1[0]}: {F1[1][:96]}…\nFRICTIONAL.md:{F2[0]}: {F2[1][:86]}…\nTEST-REPORT.md:{T2[0]}: {T2[1][:92]}…\nTEST-REPORT.md:{OV[0]}: {OV[1]}",
      "REVIEW · each fix came from a review, a preview, a failing run or Shriram's eyes", "Caught, and by what",
      [{"label": "Step 1 agent", "text": "max turns: wrong node name, 'editor-authored', AnimatedSprite3D"},
       {"label": "Claude", "text": "slipper tip in the torso · two estimated pins · timer read too early"},
       {"label": "Mutation 4", "text": "first --import aborted; re-run passed"},
       {"label": "Overruled", "text": "Claude flagged the ~9 cm hop; Shriram kept it"}],
      [0.12, 0.45, 0.8, 0.92],
      [{"at": "0.05", "event": "mistakes"}, {"at": "0.92", "event": "overruled reading"}])},
 {"beat_id": "B18", "act": "CREDITS",
  "role_note": "Who did what; the sheet's source and licence; the revision shown.",
  "narration_text": f"Who did what. Shriram chose both clips, wrote the brief's parts A to L with ChatGPT's help, approved the edits E one to E five, captured every strip, and gave every verdict. Claude wrote section zero, reviewed CLAUDE dot M D, and built the art scripts, the bake tool, the clips, the adapter, every test, the preview and the mutations. The sheet is Hari's own FLUX two Klein four B art, Apache two point oh, packed by a committed script. Game source revision {REV_SPOKEN}.",
  "shot": board("Who did what",
      f"Quoted verbatim from CHANGE-BRIEF.md and SOURCES.md · game source git {REV}",
      f"CHANGE-BRIEF.md:{CB4[0]}: …{CB4[1][CB4[1].index('In Shriram'):]}…\nSOURCES.md:{S179[0]}: {S179[1][:94]}…\nSOURCES.md:{S9[0]}: {S9[1][:39]} … {S9[1][S9[1].rindex('|', 0, -1):]}",
      f"CREDITS · source revision {REV}", "Who did what in A7",
      [{"label": "Shriram (ChatGPT helped draft Parts A–L)", "text": "both clips; brief A–L; approved E1–E5; captured every strip; every verdict"},
       {"label": "Claude Code", "text": "brief §0; the rules-file review; art scripts, bake tool, clips, adapter, tests, preview, mutations; this film"},
       {"label": "Sheet · revision", "text": f"Hari's FLUX.2 [klein] 4B art (Apache 2.0) · git {REV}"}],
      [0.05, 0.45, 0.8],
      [{"at": "0.05", "event": "Shriram"}, {"at": "0.45", "event": "Claude Code"}, {"at": "0.8", "event": "sheet, revision"}])},
 {"beat_id": "B19", "act": "VERDICT", "lead_silence_s": 0.4,
  "role_note": "Verdict: checked / uncertain / next.",
  "narration_text": "Let's recap with Claude. Checked: both clips' structure, every state edge, pause, and the two clocks to within a frame. Uncertain: the reason for flat rig parts, that a billboard ignores its parent's rotation, is engine maths seen only in strips; the phase counts are design targets; and the walk was judged only by Shriram's eyes, who saw Hari drift at one point in the walk preview, not in play. That stays open. Next: film a side-on startle, measure it, and retime the phase table from it.",
  "shot": remotion("ClaudeVerdictArtifact", {
      "artifactTitle": "Verdict", "artifactHeading": f"Vidiyum Mun A7 animation, git {REV}.", "brandLabel": "@NikBearBrown",
      "artifactLines": ["Checked: read-back 147, states and edges 102, pins 19, pause, two clocks.",
                        "Uncertain: billboard maths seen only in strips; phase counts are targets.",
                        "Open: a drift Shriram saw once in the walk preview, not in play.",
                        "Next: measure a side-on startle and retime the phase table."]},
      [{"at": "0.1", "event": "verdict card"}, {"at": "0.25", "event": "checked"}, {"at": "0.45", "event": "uncertain"},
       {"at": "0.85", "event": "next"}])},
 {"beat_id": "B20", "act": "HANDOFF",
  "role_note": "Your Turn: prompt read aloud; one bounded change + prediction; signs off.",
  "narration_text": "Your turn. Pick one action in your game, and write its phase table in frames before any key exists. Ask Claude to bake the clip from that table, with a test that reads every track back. Then misspell one property, and predict the exit code. Liam, in for Bear.",
  "shot": remotion("ClaudeComposerAsk", {
      "greeting": "Your turn.", "topic": TOPIC, "segment": "Your One Action",
      "command": "Here is my phase table for one action, in frames at 30 fps. Bake the clip from it with a tool script, and write a headless read-back test that checks every track resolves to a real property and every key lands on its frame. I predict a misspelt property will fail it with exit 1.",
      "runningText": "paste this into Claude…", "folderLabel": "@NikBearBrown", "modelLabel": "Claude", "effortLabel": "High",
      "output": ["You write the table, in frames.", "Claude bakes the clip + test.", "Misspell one property: it must fail."],
      "animateTyping": True},
      [{"at": "0.05", "event": "'Your turn.'"}, {"at": "0.1", "event": "prompt types"}, {"at": "0.75", "event": "result lines"}])},
 {"beat_id": "B21", "act": "OUTRO", "kind": "outro_voice", "tail_hold_s": 1.0,
  "role_note": "OUTRO-LOCK: ClaudeTitleOutro, exact title, @NikBearBrown, slug-seeded mascot; spoken, no jingle.",
  "narration_text": TITLE + ". At Nik Bear Brown.",
  "shot": remotion("ClaudeTitleOutro", {"title": TITLE, "slug": SLUG},
      [{"at": "0.0", "event": "title card"}, {"at": "0.3", "event": "@NikBearBrown + mascot"}])},
]

OWN_QC = {
    "contrast_regions": [{"label": "caption band (film label)", "box": [0.074, 0.905, 0.62, 0.955]}],
    "contrast_reason": "Real captures, Shriram's fixture strips and recorded logs reframed inside title-safe; the film's essential text is the caption band. Text inside the evidence is inspected by eye in _qc frame samples."}
for b in beats:
    if b["shot"].get("source") == "own":
        b["qc"] = OWN_QC
    if b["beat_id"] == "B01":
        b["qc"] = {"sparse_by_design": True, "sparse_reason": "Hesitant-writer bookend."}

sheet_path = REEL / "beat_sheet.json"
old = {b["beat_id"]: b for b in json.loads(sheet_path.read_text()).get("beats", [])} if sheet_path.exists() else {}
for b in beats:
    b.setdefault("voice", "am_onyx"); b.setdefault("engine", "kokoro")
    prev = old.get(b["beat_id"])
    if prev and prev.get("narration_text") == b["narration_text"]:
        for k in ("audio_file", "actual_duration_s", "speech_duration_s", "render_duration_s", "hold_s"):
            if k in prev: b[k] = prev[k]
    rem, prem = b["shot"].get("remotion"), (prev or {}).get("shot", {}).get("remotion")
    strip = lambda p: {k: v for k, v in (p or {}).items() if k not in ("durationSeconds", "cues")}
    if rem and prem and "rendered" in prem and strip(rem["props"]) == strip(prem.get("props")) \
            and prev.get("narration_text") == b["narration_text"]:
        rem["rendered"] = prem["rendered"]
        if "durationSeconds" in prem.get("props", {}):
            rem["props"]["durationSeconds"] = prem["props"]["durationSeconds"]
            rem["props"]["cues"] = prem["props"].get("cues", [])

sheet = {"metadata": {
    "title": TITLE, "slug": SLUG, "topic": TOPIC, "kind": "godot-gamedev", "mode": "walker",
    "brand": "claude-liam", "register": "Teardown", "engine": "kokoro", "voice": "am_onyx", "voice_kokoro": "am_onyx",
    "palette": "claude", "style_preset": "claude", "ground": "#FAF9F5", "aspect_ratio": "16:9", "fit": "crop",
    "captions": False, "channel": "@NikBearBrown", "channel_title": "@NikBearBrown", "folderLabel": "@NikBearBrown",
    "greeting": "Vanakkam, Liam", "greeting_note": "hello lexicon: Vanakkam (Tamil), fits the Chennai setting.",
    "persona": "Liam (in for Bear)", "in_for_bear": True,
    "audience": "CSYE 7270 reviewers and makers building their first Godot animation clips",
    "source_revision": REV,
    "game": {"name": "walker-vidiyum-mun-shriram-a", "build_id": BUILD, "engine": "Godot 4.7.2.stable.official.ed1daf0bf",
             "renderer": "Forward+ (Metal)", "git": REV},
    "fps": 30},
  "beats": beats}
sheet_path.write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n")
words = sum(len(b['narration_text'].split()) for b in beats)
print(f"wrote {sheet_path.name} · {len(beats)} beats · {words} words (~{words / 2.7:.0f} s) · git {REV}")
for k, e in EX.items():
    print(f"  {k}: godot/{e['path']} {e['start_line']}–{e['end_line']}")
