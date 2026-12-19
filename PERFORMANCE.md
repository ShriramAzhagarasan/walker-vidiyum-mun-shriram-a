# PERFORMANCE: the finished build (A10)

*Measured by Claude on 2026-12-19 at commit `3be79e1`, the export build, on the machine below. Every figure links to
its log. Nothing is estimated; where a measurement failed or can't be read, this file says so.*

**Machine:** Apple M1 Pro, macOS (Darwin 25.6.0). **Engine:** Godot 4.7.2.stable.official.ed1daf0bf. **Renderer:**
Forward+ on Metal 4.0, device "Apple M1 Pro (Apple7)", as printed by the profile and by the exported app.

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
