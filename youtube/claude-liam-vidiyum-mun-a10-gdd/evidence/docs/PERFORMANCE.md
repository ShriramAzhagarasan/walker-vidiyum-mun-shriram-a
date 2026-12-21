# PERFORMANCE: the finished build (A10)

*Measured by Claude on 2026-12-19 at commit `3be79e1`, the export build, on the machine below. Every figure links to
its log. Nothing is estimated; where a measurement failed or can't be read, this file says so.*

**Machine:** Apple M1 Pro, macOS (Darwin 25.6.0). **Engine:** Godot 4.7.2.stable.official.ed1daf0bf. **Renderer:**
Forward+ on Metal 4.0, device "Apple M1 Pro (Apple7)", as printed by the profile and by the exported app.

**Final revision: `797cd84`** (2026-12-20). The measurements below ran from 19:06 to 19:09
(`evidence/a10/performance/RUN-TIMES.txt`). No other Godot process was running when they started, and the film agents
were idle until 19:10. The measurements at `647055e` and `3be79e1` follow as history.

## 0. Final revision `797cd84`

**Whole-night profile** (windowed, 1280×720, vsync on at the 120 Hz display; scripted input, not a playtest;
`profile_level.{log,csv}`):

| Phase | Frames | Frame time mean | p95 | p99 | max | Draw calls mean / max | Video memory |
|---|---|---|---|---|---|---|---|
| 8 PM – midnight | 8,744 | 8.34 ms | 10.69 | 11.77 | 19.61 | 167 / 211 | 224.7 MB |
| midnight – 1:40 AM | 3,563 | 8.49 ms | 10.27 | 12.02 | 63.42 | 165 / 210 | 224.7 → 548 MB (see below) |
| 1:40 AM – dawn (F9 on) | 8,220 | 9.20 ms | 11.33 | 12.63 | 75.31 | 151 / 244 | 554.8 MB |
| **Whole night** | **20,527** | **8.71 ms** | 10.93 | **12.24** | 75.31 | 160 / 244 | |

- **Frame time:** p99 is 12.2 ms against the 16.7 ms budget at 60 fps. The worst single frames are 63 ms (midnight to
  1:40) and 75 ms (after 1:40). Both are single spikes; their cause isn't measured.
- **Video memory: one step of about +330 MB at 12:40 AM**, then flat to dawn. Read from the CSV:
  - flat at 224.7 MB until clock minute 1479.6;
  - 224.7 → 493.2 → 518.8 → 548.0 MB within 0.3 game minutes;
  - flat at about 555 MB to dawn.
  
  So it's one allocation, not a leak. It's new since `647055e`, where memory stayed at about 221 MB all night. 12:40 is
  about when the midnight beat ends, with Advay storming off (staging, run 8). That's a guess from the timing; the
  cause isn't identified.
- **Still not captured:** GPU time (it reads 0.000), as in the history sections below.

**A6 particle cost** (`cost_effects.gd`, 3 runs, µs per frame):

| Case | Run 1 | Run 2 | Run 3 |
|---|---|---|---|
| Empty | 5.4 | 5.4 | 5.6 |
| Slice, both effects off | 40.0 | 42.8 | 39.7 |
| Effect A, 4 bursts | 48.4 | 48.9 | 49.9 |
| Effect B, 3 emitters | 39.0 | 38.4 | 39.2 |

The slice itself now costs about 40 µs, against about 32 µs at `647055e`: the four guests and the staging logic.
Effect A adds +8.4, +6.1 and +10.2 µs, about 0.01 ms against its 0.15 ms budget.

**A9 AI cost** (`cost_goap.gd`, 3 runs):

| Measure | Run 1 | Run 2 | Run 3 | Budget |
|---|---|---|---|---|
| Worst decision step, mean / max | 0.119 / 0.135 ms | 0.121 / 0.168 ms | 0.122 / 0.181 ms | 0.5 ms |
| 4 agents, total max | 0.552 ms | 0.532 ms | 0.620 ms | 2 ms |

All three are within budget. Across all twelve runs on record, the worst step went over 0.5 ms in 2, both at `3be79e1`.

| Item | Budget | Final revision `797cd84` | Verdict |
|---|---|---|---|
| Whole level, 60 fps | 16.7 ms | p99 12.2 ms; max 75 ms (single frames) | met at p99; missed by single frames |
| A6 Effect A | 0.15 ms | about 0.008 ms | met |
| A9, per agent | 0.5 ms | max 0.135–0.181 ms here (2 of 12 over, overall) | met here; the tail is reported |
| A9, 4 agents | 2 ms | max 0.53–0.62 ms | met |

---

## 0b. Earlier revision `647055e` (history; before staging, guests and the caption fixes)

**Whole-night profile** (windowed, 1280×720, vsync on at the 120 Hz display; scripted input, not a playtest;
`evidence/a10/performance/profile_level.{log,csv}`):

| Phase | Frames | Frame time mean | p50 | p95 | p99 | max | Draw calls mean / max | Video memory |
|---|---|---|---|---|---|---|---|---|
| 8 PM – midnight | 8,710 | 8.38 ms | 8.27 | 11.74 | 13.49 | 20.92 | 165 / 206 | 220.4 MB |
| midnight – 1:40 AM | 3,598 | 8.41 ms | 8.28 | 11.84 | 13.25 | **125.06** | 161 / 206 | 220.5 MB |
| 1:40 AM – dawn (F9 on) | 9,025 | 8.38 ms | 8.25 | 11.72 | 13.41 | 23.18 | 170 / 238 | 221.6 MB |
| **Whole night** | **21,333** | **8.38 ms** | 8.26 | 11.75 | **13.43** | 125.06 | 166 / 238 | 220.9 MB |

**Against `3be79e1`:**
- **p99 frame time** rose from 12.11 ms to 13.43 ms.
- **Mean draw calls** rose from 108 to 166. That's most likely the A3 SUV model's meshes replacing one flat card. We
  inferred this from what changed; we didn't measure it per node.
- **One 125 ms frame** falls between midnight and 1:40. That window is where the first story captions draw, including
  the first Tamil glyphs. It's a single frame in 21,333, so it looks like a one-time hitch; the cause isn't measured.
- **Still not captured:** GPU time (0.000 throughout) and a trustworthy `TIME_PROCESS`, as in section 1.

**A6 particle cost** (`cost_effects.gd`, 3 runs, µs per frame; `cost_effects_run1-3.log`):

| Case | Run 1 | Run 2 | Run 3 |
|---|---|---|---|
| Empty | 6.1 | 5.8 | 5.2 |
| Slice, both effects off | 32.1 | 32.1 | 30.7 |
| Effect A, 4 bursts | 41.5 | 41.7 | 41.5 |
| Effect B, 3 emitters | 31.7 | 31.6 | 31.8 |

Effect A adds +9.4, +9.6 and +10.8 µs over off, about 0.01 ms against its 0.15 ms budget. Effect B is still
indistinguishable from off headless, by construction.

**A9 AI cost** (`cost_goap.gd`, 3 runs; `cost_goap_run1-3.log`):

| Measure | Run 1 | Run 2 | Run 3 | Budget |
|---|---|---|---|---|
| Worst decision step, mean / max | 0.123 / 0.211 ms | 0.123 / 0.253 ms | 0.117 / 0.170 ms | 0.5 ms per agent |
| 4 agents, total max | 0.623 ms | 0.548 ms | 0.504 ms | 2 ms |
| F9 rebuild, mean | 0.003 ms | 0.003 ms | 0.003 ms | (debug) |

All three runs at the final revision kept the worst step under 0.5 ms. Across all nine runs on record (six at
`3be79e1`, three here), the worst step went over 0.5 ms in **2 of 9**, both at `3be79e1` (section 3). So the tail is
real, and is reported, not averaged away.

**Final budget verdict:**

| Item | Budget | Final revision | Verdict |
|---|---|---|---|
| Whole level, 60 fps | 16.7 ms | p99 13.4 ms; max 125 ms (1 frame) | met at p99; missed by one frame |
| A6 Effect A | 0.15 ms | about 0.010 ms | met |
| A9, per agent | 0.5 ms | mean 0.12 ms; max under 0.5 ms in 3 of 3 here (2 of 9 over overall) | met on average; the tail is reported |
| A9, 4 agents | 2 ms | max 0.50–0.62 ms | met |

---

*History: measured at `3be79e1`, before the SUV model and the story captions.*

## 1. Whole-level profile (the A8 pitch's "will exist" item)

`godot --path godot --script res://tools/profile_level.gd -- 0 <csv>`, run **windowed**, so the GPU renders. Logs:
[`profile_level.log`](evidence/a10/performance/profile_level.log); every frame is in
[`profile_level.csv`](evidence/a10/performance/profile_level.csv).

- **What it played:** one whole night at 1×, from 8 PM to dawn, in `slice.tscn`. Hari walks a fixed square route
  through the normal input actions (W/A/S/D action presses), so the A6 footstep scuffs, the A7 walk cycle, the moths
  and the A5 materials are all live. F9 opens the GOAP overlay at 1:40. Advay plans at midnight and acts at 1:40 (loop
  1, so he takes the keys).
- **Window and vsync:** a 1280×720 window (the project default), with vsync on. The display refreshes at 120 Hz,
  which is why frames are about 8.3 ms.
- **Scripted input:** this is a scripted capture, not a playtest.

| Phase | Frames | Frame time mean | p50 | p95 | p99 | max | Draw calls mean / max | Primitives max | Video memory |
|---|---|---|---|---|---|---|---|---|---|
| 8 PM – midnight | 8,739 | 8.35 ms | 8.35 | 10.87 | 12.39 | 19.34 | 110 / 154 | 28,434 | 220.7 MB |
| midnight – 1:40 AM | 3,624 | 8.35 ms | 8.36 | 10.67 | 11.81 | 15.85 | 103 / 139 | 28,318 | 220.7 MB |
| 1:40 AM – dawn (F9 on) | 9,062 | 8.35 ms | 8.36 | 10.72 | 11.88 | 31.33 | 109 / 176 | 29,798 | 222.1 MB |
| **Whole night** | **21,425** | **8.35 ms** | 8.35 | 10.77 | **12.11** | 31.33 | 108 / 176 | 29,798 | 221.3 MB |

**Reading it:**
- Against the 60 fps target (16.7 ms), 99% of frames come in under 12.2 ms, so the game holds 120 Hz most of the time.
- The worst frame, 31.3 ms, falls after 1:40, when the overlay and Advay's walk start. One frame in 21,425 missed a
  60 fps deadline by that margin.
- Video memory is flat at about 221 MB all night, so nothing leaks per loop at this length.

**What this profile could not measure:**
- **GPU time.** `RenderingServer.viewport_get_measured_render_time_gpu()` returned 0.000 on every frame. The
  measurement wasn't enabled on the root window's viewport in time, so GPU time was **not captured**. Frame time
  includes GPU work through vsync; on its own it doesn't separate the two.
- **Godot's `TIME_PROCESS` monitor.** It averaged 12.6 ms, above the measured 8.35 ms frame interval, so it can't be
  a per-frame CPU cost here. It's left in the CSV but not interpreted.
- **A cold start.** `physics_ms` peaked at 325.7 ms in the first seconds, which is a load-time hitch, not steady play.
- **4K and repeatability.** It was one run, at 720p. The film's 4K capture runs at a different resolution.

## 2. A6 particle cost on the final build (`cost_effects.gd`, headless, 3 runs in fresh processes)

Logs: [`cost_effects_run1-3.log`](evidence/a10/performance/). Per-frame CPU time, n = 300 per case, in microseconds.

| Case | Run 1 | Run 2 | Run 3 | A6 (`a6`, TEST-REPORT A6.5) |
|---|---|---|---|---|
| Empty scene (control) | 5.4 | 5.3 | 5.2 | 5.8 |
| Slice, both effects off | 33.0 | 31.2 | 30.9 | 27.8 |
| Effect A, 4 bursts alive | 40.8 | 40.1 | 40.6 | 41.0 |
| Effect B, 3 emitters on | 31.7 | 30.5 | 30.4 | 31.1 |

- **The slice itself costs about 3–5 µs more per frame than at `a6`.** That's 30.9–33.0 µs against 27.8 µs, which is
  consistent with what A7–A10 added: the animation player, the GOAP owner, the pause menu and the save store.
- **Effect A** adds +7.8, +8.9 and +9.7 µs over "off" in the three runs, against +13.2 µs at A6. That's still about
  0.01 ms, against a 0.15 ms budget.
- **Effect B** is still indistinguishable from off headless, by construction: the dummy renderer runs no GPU particle
  process.
- **The script's own warnings:** in run 1 it printed WARN for A vs off, because the "off" case had one 218 µs outlier
  that widened its SD to 11.2 µs. In runs 2 and 3 the SDs were 2.1 and 4.0 µs.

## 3. A9 AI cost on the final build (`cost_goap.gd`, headless, 6 runs in fresh processes)

Logs: [`cost_goap_run1-6.log`](evidence/a10/performance/). Budget (CHANGE-BRIEF A9 D.4): 0.5 ms per agent per frame,
2 ms combined for 4 agents.

| Measure | Run 1 | Run 2 | Run 3 | Run 4 | Run 5 | Run 6 | A9 (`a9`, 3 runs) |
|---|---|---|---|---|---|---|---|
| A: real game, worst decision step, **mean** | 0.123 ms | 0.116 | 0.128 | 0.121 | 0.116 | 0.117 | (not published) |
| A: real game, worst decision step, **max** | 0.199 | 0.196 | **2.210** | **0.612** | 0.187 | 0.277 | 0.217 / 0.158 / 0.191 |
| B: 4 agents in one frame, total max | 0.573 | 0.445 | 0.583 | 0.508 | 0.490 | 1.348 | 0.512 / 0.557 / 0.601 |
| C: F9 overlay rebuild, mean | 0.003 | 0.003 | 0.003 | 0.003 | 0.003 | 0.003 | 0.003 |

*Runs 4–6 were added to see how often run 3's maximum recurs. B's total maximum also spiked once, to 1.348 ms in run 6 (mean unchanged at 0.42 ms), but stayed within its 2 ms combined budget.*

- **The finding: the maximum is noisy, and it broke the budget in 2 of 6 runs.**
  - The mean decision step is stable at 0.116–0.128 ms, a quarter of the budget.
  - But the single worst step went over 0.5 ms twice: **2.21 ms** in run 3 and **0.612 ms** in run 4. The script
    printed `[FAIL]` both times.
  - Disk isn't the cause: the save path is empty in this script, so no step writes a file.
  - A one-off spike in a 60-sample series, with an unchanged mean, looks like process scheduling or a memory
    allocation pause. That's an inference, not a measurement.
  - A9's three published maxima, all under 0.22 ms, were too few runs to show this tail.
- **Why it matters little in play:** Advay decides only at two clock events per night, not every frame (Part H2). So
  even a 2.2 ms step is one frame's cost, once, about 13% of a 60 fps frame. The budget as written ("per agent per
  frame") is met on average and missed at the tail. Both are reported.

## 4. Budget summary

| Item | Budget | Measured on the final build | Verdict |
|---|---|---|---|
| Whole level, 60 fps | 16.7 ms per frame | p99 12.1 ms, max 31.3 ms (1 frame) | met at p99; not met by the single worst frame |
| A6 Effect A (CPU particles) | 0.15 ms | about 0.009 ms | met |
| A9 Advay, per agent | 0.5 ms | mean 0.12 ms; max over 0.5 ms in 2 of 6 runs | met on average, not at the worst case |
| A9, 4 agents combined | 2 ms | max 0.45–1.35 ms over 6 runs | met |
