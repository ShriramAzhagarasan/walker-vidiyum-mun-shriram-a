#!/usr/bin/env python3
"""A8 pitch film: beat_sheet.json + mp3/ (Kokoro) -> exports/shriram-vidiyum-mun-a8-pitch.mp4.

Real-capture beats: the named capture, scaled to 3840x2160 (looped when shorter than the beat, and then the label
says so), with its own audio dropped. Constructed beats: a drawn PIL card. Every beat carries its label band
top-left; the bottom-left stays clear. Each beat lasts exactly its narration (actual_duration_s), so the film
length equals the sheet total that master_check compares against.
Run from the repo root:  python3 pitch/tools/make_film.py
"""
import json
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

P = Path(__file__).resolve().parent.parent
R = P.parent
W, H, FPS = 3840, 2160, 24
WORK = P / "work"
OUT = P / "exports" / "shriram-vidiyum-mun-a8-pitch.mp4"
FONT_B = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"
FONT_R = "/System/Library/Fonts/Supplemental/Arial.ttf"
BG = (14, 22, 48)
WARM = (244, 184, 96)
INK = (240, 236, 226)
DIM = (160, 170, 195)
B01_START = 14.0  # run-01: intro panels into the deck at 8 PM


def font(size, bold=False):
    return ImageFont.truetype(FONT_B if bold else FONT_R, size)


def label_band(img, label, question):
    d = ImageDraw.Draw(img, "RGBA")
    f1, f2 = font(60, True), font(48)
    w1 = d.textlength(label, font=f1)
    w2 = d.textlength(question, font=f2)
    real = label.startswith("REAL")
    d.rectangle([60, 60, 60 + max(w1, w2) + 80, 260], fill=(0, 0, 0, 190))
    d.rectangle([60, 60, 76, 260], fill=(90, 200, 120, 255) if real else WARM + (255,))
    d.text((100, 80), label, font=f1, fill=INK)
    d.text((100, 170), question, font=f2, fill=DIM)


def lights(d, y=380):
    d.line([(160, y), (W - 160, y)], fill=(60, 70, 100), width=4)
    for x in range(200, W - 120, 160):
        d.ellipse([x - 14, y - 2, x + 14, y + 26], fill=WARM)


def card(beat):
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    lights(d)
    t, b, s = font(120, True), font(78), font(64)
    bid = beat["beat_id"]

    def col(x, y, head, lines, colour=INK):
        d.text((x, y), head, font=font(92, True), fill=WARM)
        y += 150
        for ln in lines:
            d.text((x, y), "•  " + ln, font=b, fill=colour)
            y += 118

    if bid == "B02":
        col(220, 520, "EXISTS  (tag)", [
            "Deck, Hari in 10 states (a2)", "Two loops, sound, music (a2)", "Blender props (a3)",
            "Shaders and materials (a5)", "Particles (a6)", "Walk + flinch animation (a7)",
            "17 test suites pass from a fresh clone (a7)"])
        col(2200, 520, "WILL EXIST", [
            "Desktop export", "Whole-level profile on the M1 Pro", "Finishing polish",
            "Rerunnable test report for the build"], colour=DIM)
    elif bid == "B04":
        cols = [("Outer Wilds", ["Loop across a solar system", "You keep knowledge"]),
                ("Twelve Minutes", ["Loop inside one apartment"]),
                ("Vidiyum Mun", ["Loop on one deck", "The puzzle is people", "Chennai's East Coast Road",
                                 "Tanglish, gaana music"])]
        for i, (head, lines) in enumerate(cols):
            x = 220 + i * 1200
            d.text((x, 560), head, font=font(96, True), fill=WARM if i == 2 else INK)
            for j, ln in enumerate(lines):
                d.text((x, 740 + j * 120), ln, font=b, fill=INK if i == 2 else DIM)
        d.text((220, 1500), "Games I have played. Text only: no footage or art from them.", font=s, fill=DIM)
        d.text((220, 1620), "Target, not a result: a stranger follows one loop in one short session.", font=s,
               fill=WARM)
    elif bid == "B05":
        d.text((220, 520), "The first minute (proposed)", font=t, fill=INK)
        steps = [("0 s", "Open the build"), ("5 s", "Title screen: Enter"), ("10 s", "Esc skips the intro"),
                 ("15 s", "Walking Hari on the deck, 8 PM")]
        for i, (tm, what) in enumerate(steps):
            x = 220 + i * 880
            d.ellipse([x, 900, x + 60, 960], fill=WARM)
            if i < 3:
                d.line([(x + 60, 930), (x + 880, 930)], fill=WARM, width=6)
            d.text((x, 1010), tm, font=font(96, True), fill=WARM)
            d.multiline_text((x, 1140), what.replace(": ", ":\n").replace("Hari on", "Hari\non"), font=b,
                             fill=INK, spacing=20)
        d.text((220, 1640), "Controls on screen; nothing to read first.  Today: only from the Godot editor.",
               font=s, fill=DIM)
    elif bid == "B08":
        boxes = [("IN", ["One level: the deck", "Two loops", "Title screen to end card"]),
                 ("OUT", ["No save system", "No second location"]),
                 ("FIRST", ["macOS export of today's slice", "Ran = someone else opens it,", "reaches the end card;",
                            "tests pass on that commit"])]
        for i, (head, lines) in enumerate(boxes):
            x = 200 + i * 1170
            d.rounded_rectangle([x, 520, x + 1090, 1800], 30, outline=WARM if i == 2 else DIM, width=6)
            d.text((x + 60, 580), head, font=font(110, True), fill=WARM if i == 2 else INK)
            for j, ln in enumerate(lines):
                d.text((x + 60, 780 + j * 120), ln, font=font(70), fill=INK)
    elif bid == "B09":
        d.text((220, 520), "What could sink it", font=t, fill=INK)
        rows = [("Renderer", "Built on Forward+; a web export runs only Compatibility  →  target desktop"),
                ("Not yet", "Export templates are not installed"),
                ("Stranger's Mac", "An unsigned app is blocked on first open"),
                ("Plan", "Export first; test on a second machine before saying it works")]
        for i, (k, v) in enumerate(rows):
            y = 820 + i * 230
            d.text((220, y), k, font=font(84, True), fill=WARM)
            d.text((1050, y + 6), v, font=b, fill=INK)
    elif bid == "B11":
        d.text((220, 640), "Vidiyum Mun", font=font(200, True), fill=INK)
        d.text((220, 900), "Final project pitch  ·  Shriram Alagarasan", font=font(96), fill=WARM)
        d.text((220, 1080), "github.com/ShriramAzhagarasan/walker-vidiyum-mun-shriram-a  ·  tag a8", font=s,
               fill=DIM)
        d.text((220, 1300), "Running footage: real, from the revisions on screen.", font=b, fill=INK)
        d.text((220, 1420), "Everything else: a plan.", font=b, fill=INK)
    return img


def montage():
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    a = Image.open(R / "captures/startled/r1b/strip_FIXTURE.png").convert("RGB")
    b = Image.open(R / "captures/walk/r0/cycle_strip_FIXTURE.png").convert("RGB")
    a = a.resize((int(a.width * 1500 / a.height), 1500), Image.LANCZOS)
    img.paste(a, (160, 420))
    bx = 160 + a.width + 120
    bw = W - bx - 120                            # the walk strip fills the width left beside the flinch strip
    b = b.resize((bw, int(b.height * bw / b.width)), Image.LANCZOS)
    img.paste(b, (bx, 420))
    d.text((160, 1950), "STARTLED flinch, strip r1b", font=font(64, True), fill=WARM)
    d.text((bx, 420 + b.height + 40), "Walk cycle, strip r0", font=font(64, True), fill=WARM)
    return img


def run(cmd):
    subprocess.run(cmd, check=True)


def main():
    sheet = json.loads((P / "beat_sheet.json").read_text())
    WORK.mkdir(exist_ok=True)
    OUT.parent.mkdir(exist_ok=True)
    segs, labels = [], {}
    enc = ["-c:v", "libx264", "-preset", "veryfast", "-crf", "20", "-pix_fmt", "yuv420p", "-r", str(FPS), "-an"]
    for beat in sheet["beats"]:
        bid, dur = beat["beat_id"], float(beat["actual_duration_s"])
        v = beat["visual"]
        label = v["label"]
        seg = WORK / f"{bid}.mp4"
        if v["kind"] == "constructed" or bid == "B10":
            img = card(beat) if v["kind"] == "constructed" else montage()
            label_band(img, label, beat["question"])
            png = WORK / f"{bid}.png"
            img.save(png)
            run(["ffmpeg", "-v", "error", "-y", "-loop", "1", "-framerate", str(FPS), "-i", str(png), "-t", f"{dur}",
                 "-vf", "scale=out_range=tv,format=yuv420p", *enc, str(seg)])
        else:
            src = R / v["source"]
            src_dur = float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                                                     "-of", "csv=p=0", str(src)]).decode())
            start = B01_START if bid == "B01" else 0.0
            looped = src_dur - start < dur
            if looped:
                label += " · looped"
            over = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            label_band(over, label, beat["question"])
            png = WORK / f"{bid}_band.png"
            over.save(png)
            pre = ["-stream_loop", "-1"] if looped else ["-ss", f"{start}"]
            run(["ffmpeg", "-v", "error", "-y", *pre, "-i", str(src), "-i", str(png), "-filter_complex",
                 f"[0:v]fps={FPS},scale={W}:{H}:force_original_aspect_ratio=decrease:flags=lanczos,"
                 f"pad={W}:{H}:(ow-iw)/2:(oh-ih)/2[v];[v][1:v]overlay=0:0,scale=out_range=tv,format=yuv420p", "-t", f"{dur}", *enc, str(seg)])
        labels[bid] = label
        segs.append(seg)
    (WORK / "concat.txt").write_text("".join(f"file '{s}'\n" for s in segs))
    run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", str(WORK / "concat.txt"), "-c", "copy",
         str(WORK / "video.mp4")])
    wavs = []
    for b in sheet["beats"]:  # each beat's audio cut or padded to exactly its video length, so nothing drifts
        wav = WORK / f"{b['beat_id']}.wav"
        run(["ffmpeg", "-v", "error", "-y", "-i", str(P / b["audio_file"]), "-af", "apad", "-t",
             f"{float(b['actual_duration_s'])}", "-ar", "48000", "-ac", "2", str(wav)])
        wavs.append(wav)
    (WORK / "audio.txt").write_text("".join(f"file '{m}'\n" for m in wavs))
    run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", str(WORK / "audio.txt"),
         "-ar", "48000", "-ac", "2", str(WORK / "narration.wav")])
    run(["ffmpeg", "-v", "error", "-y", "-i", str(WORK / "video.mp4"), "-i", str(WORK / "narration.wav"),
         "-af", "loudnorm=I=-20:TP=-2:LRA=11", "-ar", "48000", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k",
         "-shortest", "-movflags", "+faststart", str(OUT)])
    (WORK / "labels.json").write_text(json.dumps(labels, indent=2))
    print(OUT)


if __name__ == "__main__":
    main()
