#!/usr/bin/env python3
"""A9 film: beat_sheet.json + mp3/ (Kokoro) + capture/a9_goap.avi -> exports/shriram-vidiyum-mun-a9-goap.mp4.

Beat kinds (visual.kind):
  constructed  a drawn card (card() below), label CONSTRUCTED
  code         lines read from the repo file at render time, label CODE with the revision
  capture      a window of the windowed Movie Maker capture, cut between two logged events of
               evidence/a9_goap_frames.txt (frame / 30 fps), label SCRIPTED-INPUT CAPTURE with the revision;
               if the window is shorter than the narration, its last frame is held and the label says so
  terminal     real check output: the last lines of each log in visual.files, label REAL OUTPUT
Each beat lasts max(narration, clip); narration is padded with silence to match. Run from anywhere:
  /opt/homebrew/opt/python@3.13/bin/python3.13 tools/make_a9_film.py
"""
import json
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

P = Path(__file__).resolve().parent.parent
R = P.parent.parent
W, H, FPS = 3840, 2160, 30
CAP_FPS = 30
WORK = P / "work"
OUT = P / "exports" / "shriram-vidiyum-mun-a9-goap.mp4"
AVI = P / "capture" / "a9_goap.avi"
FRAMES = P / "evidence" / "a9_goap_frames.txt"
FONT_B = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"
FONT_R = "/System/Library/Fonts/Supplemental/Arial.ttf"
MONO = "/System/Library/Fonts/Menlo.ttc"
BG = (14, 22, 48)
WARM = (244, 184, 96)
INK = (240, 236, 226)
DIM = (160, 170, 195)
GREEN = (110, 210, 140)
RED = (235, 110, 100)


def font(size, bold=False):
    return ImageFont.truetype(FONT_B if bold else FONT_R, size)


def mono(size):
    return ImageFont.truetype(MONO, size)


def revision():
    f = P / "evidence" / "capture_revision.txt"
    return f.read_text().splitlines()[0].replace("revision: ", "").strip() if f.exists() else "unknown"


def label_band(img, label, question, bottom=False):
    # Captures (bottom=True): a smaller band at the top, right of the game's clock HUD, so neither the HUD
    # nor the F9 panel (bottom-left since f7188a3) is covered. Cards: the usual top-left band.
    d = ImageDraw.Draw(img, "RGBA")
    f1, f2 = (font(44, True), font(36)) if bottom else (font(56, True), font(46))
    w = max(d.textlength(label, font=f1), d.textlength(question, font=f2))
    x0, top, h = (1000, 40, 150) if bottom else (60, 60, 190)
    d.rectangle([x0, top, x0 + w + 80, top + h], fill=(0, 0, 0, 200))
    colour = {"S": GREEN, "C": WARM, "R": GREEN}.get(label[:1], WARM)
    if label.startswith("CODE"):
        colour = (120, 170, 255)
    d.rectangle([x0, top, x0 + 16, top + h], fill=colour + (255,))
    d.text((x0 + 40, top + 14), label, font=f1, fill=INK)
    d.text((x0 + 40, top + h * 0.56), question, font=f2, fill=DIM)


def lights(d, y=330):
    d.line([(160, y), (W - 160, y)], fill=(60, 70, 100), width=4)
    for x in range(200, W - 120, 160):
        d.ellipse([x - 12, y - 2, x + 12, y + 22], fill=WARM)


def bullets(d, x, y, lines, size=72, gap=112, colour=INK, mark="•  "):
    for ln in lines:
        d.text((x, y), mark + ln, font=font(size), fill=colour)
        y += gap
    return y


def box(d, x, y, w, h, title, lines, accent=WARM):
    d.rounded_rectangle([x, y, x + w, y + h], 26, outline=accent, width=6, fill=(22, 32, 64))
    d.text((x + 40, y + 30), title, font=font(64, True), fill=accent)
    yy = y + 130
    for ln in lines:
        d.text((x + 40, yy), ln, font=mono(44), fill=INK)
        yy += 64


def card(beat, rev):
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    lights(d)
    bid = beat["beat_id"]
    T = font(130, True)
    if bid == "B00":
        d.text((220, 520), "Teaching GOAP with Advay", font=font(190, True), fill=INK)
        d.text((220, 780), "Vidiyum Mun  ·  Assignment 9  ·  Explain → Show → Try", font=font(90), fill=WARM)
        bullets(d, 220, 1020, ["Before: Advay was a timer. 1:40 AM, he takes the keys, every loop.",
                               "Now: he has a goal, plans the cheapest way to it, and replans when refused.",
                               "Shown in the real game with the F9 debug view; then an exercise to try."], 70, 120)
        d.text((220, 1560), f"Game revision: {rev}", font=mono(56), fill=DIM)
    elif bid == "E01":
        d.text((220, 440), "GOAP: actions, a goal, the cheapest plan", font=T, fill=INK)
        acts = [("WalkToCar", "—", "at_car", 1), ("TakeKeysFromCar", "at_car, keys_in_car", "has_keys", 1),
                ("DemandKeysFromMani", "at_car, keys_with_mani, NOT mani_loyal", "has_keys", 2),
                ("Drive", "has_keys", "departure_committed", 1), ("SulkOnDeck", "—", "saved_face", 1)]
        y = 720
        d.text((220, y), "Action", font=font(62, True), fill=WARM)
        d.text((1220, y), "Preconditions", font=font(62, True), fill=WARM)
        d.text((2600, y), "Effects", font=font(62, True), fill=WARM)
        d.text((3420, y), "Cost", font=font(62, True), fill=WARM)
        for i, (a, pre, eff, c) in enumerate(acts):
            yy = y + 120 + i * 120
            d.text((220, yy), a, font=mono(58), fill=INK)
            d.text((1220, yy), pre, font=mono(46), fill=DIM)
            d.text((2600, yy), eff, font=mono(50), fill=INK)
            d.text((3460, yy), str(c), font=mono(58), fill=WARM)
        d.text((220, 1560), "Goal: departure_committed   ·   fallback goal: saved_face", font=font(70, True), fill=INK)
        d.text((220, 1700), "The planner searches world states, cheapest total cost first, until one meets the goal.",
               font=font(64), fill=DIM)
    elif bid == "E02":
        d.text((220, 440), "Why games use it", font=T, fill=INK)
        d.text((220, 680), "Jeff Orkin, “Three States and a Plan: The A.I. of F.E.A.R.”", font=font(84, True), fill=WARM)
        d.text((220, 800), "Game Developers Conference 2006 (paper and talk)", font=font(70), fill=DIM)
        bullets(d, 220, 1000, ["F.E.A.R.'s soldiers chose actions with a planner,",
                               "on top of a state machine of only three states.",
                               "A planner adapts when the world changes; a timer or hand-wired state machine doesn't.",
                               "Godot 4.7.2 has no planner built in: this one is written from scratch."], 70, 125)
    elif bid == "E03":
        d.text((220, 440), "Why Advay  (Shriram, CHANGE-BRIEF Part A)", font=T, fill=INK)
        q = ["“I want Advay's behaviour to be driven by his ego. After being humiliated",
             "by Selvam at midnight, he wants to prove that nobody can control him.",
             "Driving away is his way of reclaiming control. If Manikandan refuses to give",
             "him the keys, Advay retreats to the deck to save face.”"]
        y = 720
        for ln in q:
            d.text((220, y), ln, font=font(76), fill=INK)
            y += 120
        d.text((220, 1400), "Midnight: he plans.    1:40 AM: he acts.    Refused: he replans.", font=font(80, True), fill=WARM)
    elif bid == "E04":
        d.text((220, 440), "The learner and the objectives  (Parts B, C)", font=T, fill=INK)
        d.text((220, 650), "Basic programming: functions, conditions, data structures; basic graph search, no A* needed.",
               font=font(60), fill=DIM)
        d.text((220, 740), "No prior GOAP, GDScript or Godot process tick.", font=font(60), fill=DIM)
        obj = ["C1  implement a planner that selects the lowest-cost valid action sequence  →  E1",
               "C2  define an action using preconditions and effects  →  E2",
               "C3  trigger replanning when a relevant world-state fact changes  →  E3",
               "C4  display and inspect an NPC's planning decisions using a debug overlay  →  E4"]
        d.text((220, 920), "After the tutorial, the learner can …", font=font(72, True), fill=WARM)
        bullets(d, 220, 1060, obj, 64, 130, mark="")
    elif bid == "S08":
        d.text((220, 440), "The price  (budget: CHANGE-BRIEF D.4)", font=T, fill=INK)
        rows = [("Budget", "0.5 ms per agent per frame · up to 4 agents · 2 ms total · 60 fps"),
                ("Per frame", "0 ms: Advay decides only on clock events (midnight, 1:40, world changes)"),
                ("Real game, worst step", "max 0.217 / 0.158 / 0.191 ms  (3 fresh runs, 300 timed each)"),
                ("4 agents, one frame", "max 0.512 / 0.557 / 0.601 ms total  ≈ 0.15 ms per agent"),
                ("F9 overlay text", "mean 0.003 ms per frame (debug only)")]
        for i, (k, v) in enumerate(rows):
            y = 720 + i * 170
            d.text((220, y), k, font=font(68, True), fill=WARM)
            d.text((1400, y + 4), v, font=font(64), fill=INK)
        d.text((220, 1650), "Apple M1 Pro, macOS · godot/tests/cost_goap.gd · other runs shared the machine: upper bounds.",
               font=font(58), fill=DIM)
    elif bid in ("TRY", "TRYOUT"):
        d.text((220, 700), "PLACEHOLDER", font=font(240, True), fill=RED)
        d.text((220, 1000), beat["question"], font=font(100, True), fill=INK)
        d.text((220, 1180), "Filled after " + ("the exercise checks run" if bid == "TRY" else "the real tryout"),
               font=font(80), fill=DIM)
    elif bid == "C01":
        box(d, 220, 520, 1640, 1240, "The checks prove", [
            "Same 1:40 and dawn outcomes as before", "(pins 11/11 before and after)",
            "Plans at midnight, not before", "Refused → replans → SulkOnDeck,", "inside the same clock event",
            "Same decisions every run", "F9 view shows what tests assert", "Starter checks FAIL, solution PASS"], GREEN)
        box(d, 1980, 520, 1640, 1240, "They don't prove", [
            "That a learner understood GOAP", "That a player reads Advay's ego",
            "in what he does", "", "Those are human checks:", "the tryout, and playing it"], RED)
    elif bid == "C02":
        d.text((220, 440), "Next step · who did what · revision", font=T, fill=INK)
        d.text((220, 660), "Next: give a second character a goal, so two plans collide on one night.", font=font(70), fill=WARM)
        d.text((220, 840), "Shriram", font=font(76, True), fill=INK)
        bullets(d, 220, 950, ["chose the technique; wrote brief Parts A–H with ChatGPT's help",
                              "Advay's motive, objectives, exercises, predictions; writes the tutorial"], 62, 100)
        d.text((220, 1200), "Claude (Claude Code, Opus 5.5)", font=font(76, True), fill=INK)
        bullets(d, 220, 1310, ["project facts (§0), planner, tests, cost script",
                               "starter and solution projects, this film (Kokoro narration)"], 62, 100)
        d.text((220, 1620), f"Game revision shown: {rev}", font=mono(60), fill=DIM)
    elif bid == "V01":
        d.text((220, 700), "Verdict", font=font(200, True), fill=WARM)
        d.text((220, 1000), "Advay used to be a timer.", font=font(110), fill=INK)
        d.text((220, 1160), "Now he wants something, and when the world says no,", font=font(110), fill=INK)
        d.text((220, 1320), "you can watch him change his mind.", font=font(110), fill=INK)
    elif bid == "Y01":
        d.text((220, 640), "Your turn", font=font(200, True), fill=WARM)
        d.text((220, 940), "git clone github.com/ShriramAzhagarasan/walker-vidiyum-mun-shriram-a", font=mono(62), fill=INK)
        d.text((220, 1060), "GODOT_PROJECT=teach/starter scripts/run-test.sh check_e1_planner.gd 60", font=mono(62), fill=INK)
        d.text((220, 1220), "Watch it fail. Read the message. Make it pass.  (teach/TUTORIAL.md)", font=font(84), fill=DIM)
    elif bid == "O01":
        d.text((220, 820), "Vidiyum Mun · Assignment 9", font=font(150, True), fill=INK)
        d.text((220, 1060), "@NikBearBrown", font=font(120, True), fill=WARM)
        d.text((220, 1240), "github.com/ShriramAzhagarasan/walker-vidiyum-mun-shriram-a", font=font(72), fill=DIM)
    return img


def code_card(beat, rev):
    v = beat["visual"]
    img = Image.new("RGB", (W, H), (10, 14, 28))
    d = ImageDraw.Draw(img)
    chunks = [(v["file"], v["lines"])]
    if v.get("file2"):
        chunks.append((v["file2"], v["lines2"]))
    y = 330
    total = sum(b - a + 1 for _, (a, b) in chunks)
    size = 50 if total <= 22 else 42
    widest = max(len(l.replace("\t", "    ")) for path, (a, b) in chunks
                 for l in (R / path).read_text().splitlines()[a - 1:b])
    while size > 24 and 340 + mono(size).getlength("x" * widest) > W - 120:
        size -= 2                                  # shrink until the longest line fits
    gap = int(size * 1.42)
    for path, (a, b) in chunks:
        lines = (R / path).read_text().splitlines()[a - 1:b]
        d.text((160, y), f"{path}:{a}-{b}", font=font(56, True), fill=(120, 170, 255))
        y += 90
        for i, ln in enumerate(lines):
            d.text((160, y), f"{a + i:>4}", font=mono(size), fill=(90, 100, 130))
            d.text((340, y), ln.replace("\t", "    "), font=mono(size), fill=INK)
            y += gap
        y += 60
    return img, f"CODE · read from the file at render · revision {rev}"


def terminal_card(beat):
    v = beat["visual"]
    img = Image.new("RGB", (W, H), (8, 10, 16))
    d = ImageDraw.Draw(img)
    x0, y = 160, 330
    for f in v["files"]:
        path = R / f
        lines = [l for l in path.read_text().splitlines() if l.strip()][-int(v.get("tail", 9)):]
        d.text((x0, y), f, font=font(52, True), fill=WARM)
        y += 80
        for ln in lines:
            c = RED if "FAIL" in ln else GREEN if "PASS" in ln else INK
            d.text((x0, y), ln[:150], font=mono(40), fill=c)
            y += 58
        y += 50
    return img


def frame_of(event_substr, after=0):
    for line in FRAMES.read_text().splitlines()[1:]:
        cols = line.split("\t")
        if int(cols[0]) >= after and event_substr in cols[1]:
            return int(cols[0])
    raise SystemExit(f"event not in capture log: {event_substr}")


def last_frame():
    return int(FRAMES.read_text().splitlines()[-1].split("\t")[0])


def run(cmd):
    subprocess.run(cmd, check=True)


def main():
    sheet = json.loads((P / "beat_sheet.json").read_text())
    rev = revision()
    WORK.mkdir(exist_ok=True)
    OUT.parent.mkdir(exist_ok=True)
    segs, labels, durs = [], {}, {}
    enc = ["-c:v", "libx264", "-preset", "veryfast", "-crf", "20", "-pix_fmt", "yuv420p", "-r", str(FPS), "-an"]
    cursor = 0
    for beat in sheet["beats"]:
        bid, narr = beat["beat_id"], float(beat["actual_duration_s"])
        v = beat["visual"]
        seg = WORK / f"{bid}.mp4"
        dur = narr
        if v["kind"] in ("constructed", "code", "terminal"):
            if v["kind"] == "code":
                img, label = code_card(beat, rev)
            elif v["kind"] == "terminal":
                img, label = terminal_card(beat), v.get("label", "REAL OUTPUT · scripts/run-test.sh logs")
            else:
                img, label = card(beat, rev), "CONSTRUCTED · drawn card"
            label_band(img, label, beat["question"])
            png = WORK / f"{bid}.png"
            img.save(png)
            run(["ffmpeg", "-v", "error", "-y", "-loop", "1", "-framerate", str(FPS), "-i", str(png), "-t", f"{dur}",
                 "-vf", "scale=out_range=tv,format=yuv420p", *enc, str(seg)])
        else:
            f0 = frame_of(v["from_event"], cursor)
            f1 = last_frame() if v["to_event"] == "END" else frame_of(v["to_event"], f0 + 1)
            cursor = f0
            t0, clip = f0 / CAP_FPS, (f1 - f0) / CAP_FPS
            label = f"SCRIPTED-INPUT CAPTURE · real slice, F9 on · keys + test hooks · revision {rev}"
            hold = max(0.0, narr - clip)
            if hold > 0.05:
                label += f" · last frame held {hold:.1f} s"
            dur = max(narr, clip)
            over = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            label_band(over, label, beat["question"], bottom=True)
            png = WORK / f"{bid}_band.png"
            over.save(png)
            run(["ffmpeg", "-v", "error", "-y", "-ss", f"{t0:.3f}", "-t", f"{clip:.3f}", "-i", str(AVI), "-i", str(png),
                 "-filter_complex",
                 f"[0:v]fps={FPS},scale={W}:{H}:flags=lanczos,tpad=stop_mode=clone:stop_duration={hold + 0.5:.3f}[v];"
                 f"[v][1:v]overlay=0:0,scale=out_range=tv,format=yuv420p", "-t", f"{dur:.3f}", *enc, str(seg)])
            labels[bid + "_frames"] = [f0, f1]
        labels[bid] = label
        durs[bid] = dur
        segs.append(seg)
    (WORK / "concat.txt").write_text("".join(f"file '{s}'\n" for s in segs))
    run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", str(WORK / "concat.txt"), "-c", "copy",
         str(WORK / "video.mp4")])
    wavs = []
    for b in sheet["beats"]:
        wav = WORK / f"{b['beat_id']}.wav"
        run(["ffmpeg", "-v", "error", "-y", "-i", str(P / b["audio_file"]), "-af", "apad", "-t",
             f"{durs[b['beat_id']]}", "-ar", "48000", "-ac", "2", str(wav)])
        wavs.append(wav)
    (WORK / "audio.txt").write_text("".join(f"file '{m}'\n" for m in wavs))
    run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", str(WORK / "audio.txt"),
         "-ar", "48000", "-ac", "2", str(WORK / "narration.wav")])
    run(["ffmpeg", "-v", "error", "-y", "-i", str(WORK / "video.mp4"), "-i", str(WORK / "narration.wav"),
         "-af", "loudnorm=I=-20:TP=-2:LRA=11", "-ar", "48000", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k",
         "-shortest", "-movflags", "+faststart", str(OUT)])
    (P / "evidence" / "render_labels.json").write_text(json.dumps({"revision": rev, "labels": labels,
                                                                   "durations_s": durs,
                                                                   "total_s": round(sum(durs.values()), 2)}, indent=2))
    print(OUT, round(sum(durs.values()), 2), "s")


if __name__ == "__main__":
    main()
