# TYPECHECK.md — GATE T

Reel: `claude-liam-vidiyum-mun-a10-gdd`  |  Checked: 2026-12-20T21:42  |  Overall: **FAIL**  |  Beats checked: 39  |  FAILs: 11

Spec: `skills/make/kerning/reference/type-spec.md` §8.  Floor: 1.9% frame-height.  Contrast: 4.5:1 WCAG.  Kern threshold: 3.5× expected advance.  Wordy budget: 2 elements.

> **§8.7–§8.9 PLACEHOLDER / TRUNCATION — GATE BLOCKED:**
> Every item below must be fixed before `./art run` or `./art final`.
> Labels must be authored short phrases (2–5 words). Subs must add something real
> (≤8 words) or be omitted. 'see narration' and truncated strings must not reach
> a rendered surface.

> - §8.9 [B18/title] text ends truncated: 'The story the review asked for'

| beat | lane | polarity | worst finding | status | fix |
|------|------|----------|---------------|--------|-----|
| B00 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B01 | ? | light | min-size §8.1: min text-run height 51px >= floor 41px | PASS | — |
| B02 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B03 | ? | light | contrast-local §8.3b: per-blob contrast 1.02:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B04 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B05 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B06 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B07 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B08 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B09 | ? | dark | bbox-overlap §8.6b: text-run bbox overlap 100% >= 10% — two labels are printing on top of … | **FAIL** | Separate label positions — two text elements overlap |
| B10 | ? | dark | min-size §8.1: smallest text run 37px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B11 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B12 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B13 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B14 | ? | light | contrast-local §8.3b: per-blob contrast 1.44:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B15 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B15B | ? | light | contrast-local §8.3b: per-blob contrast 1.00:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B16 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B17 | ? | light | contrast-local §8.3b: per-blob contrast 1.02:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B18 | ? | light | contrast-local §8.3b: per-blob contrast 1.58:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B18B | ? | light | contrast-local §8.3b: per-blob contrast 1.06:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B19 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B20 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B21 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B21B | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B21C | ? | light | contrast-local §8.3b: per-blob contrast 1.10:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B22 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B23 | ? | light | no-wordy-card §8.5: pull-quote (7 words ≤ 12) | PASS | — |
| B24 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B25 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B26 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B26B | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B27 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B28 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B29 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B30 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B31 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| B32 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B33 | ? | light | min-size §8.1: min text-run height 43px >= floor 41px | PASS | — |

---

## Failures requiring action before cut

### SWEEP GATES §8.7–§8.12b (placeholder / truncation / code-card)

- **§8.9 [B18/title] text ends truncated: 'The story the review asked for'**

**Fix:** §8.7–§8.9: rewrite flagged labels/subs to authored words. §8.12: replace prose-comment code beat with FormACard or ClaudeVerdictArtifact. §8.12b: give ClaudeCodeBeat a real filename title (e.g. 'analysis.py').

### B03 (?)
- **contrast-local §8.3b**: per-blob contrast 1.02:1 < 3.0:1 — text unreadable on actual local background (blob@(1136,668)–(1190,701) fg≈(52, 25, 66) bg≈(50, 24, 63)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(973,671)–(2866,1581) ∩ blob@(1907,672)–(2866,1130) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(211,292)–(2329,464) h=172px (3.7×med), blob@(973,671)–(2866,1581) h=910px (19.4×med), blob@(1907,672)–(2866,1130) h=458px (9.7×med), blob@(1063,1355)–(2776,1568) h=213px (4.5×med)
- **Fix:** Use INK on cream; add backing plate under accent text

### B07 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.09:1 < 3.0:1 — text unreadable on actual local background (blob@(2930,1481)–(3095,1518) fg≈(203, 128, 68) bg≈(197, 121, 62)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1985,116)–(2109,180) ∩ blob@(329,116)–(3551,1518) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(329,116)–(3551,1518) h=1402px (33.8×med), blob@(1031,608)–(1503,804) h=196px (4.7×med), blob@(2405,1182)–(3551,1551) h=369px (8.9×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B09 (?)
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(288,116)–(2696,932) ∩ blob@(769,174)–(856,217) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(288,116)–(2696,932) h=816px (9.2×med), blob@(288,972)–(2707,1951) h=979px (11.0×med)
- **Fix:** Separate label positions — two text elements overlap

### B10 (?)
- **min-size §8.1**: smallest text run 37px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.09:1 < 3.0:1 — text unreadable on actual local background (blob@(2552,1393)–(2642,1427) fg≈(202, 129, 70) bg≈(187, 126, 79)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1985,116)–(2109,180) ∩ blob@(1682,116)–(3551,964) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(1682,116)–(3551,964) h=848px (20.4×med), blob@(2577,1188)–(3551,1551) h=363px (8.7×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B14 (?)
- **contrast-local §8.3b**: per-blob contrast 1.44:1 < 3.0:1 — text unreadable on actual local background (blob@(352,1036)–(3490,1314) fg≈(69, 50, 39) bg≈(23, 26, 35)); move label off its background or change text color
- **Fix:** Use INK on cream; add backing plate under accent text

### B15B (?)
- **contrast-local §8.3b**: per-blob contrast 1.00:1 < 3.0:1 — text unreadable on actual local background (blob@(1236,1100)–(1326,1137) fg≈(49, 28, 21) bg≈(33, 33, 40)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 59% >= 10% — two labels are printing on top of each other: blob@(1236,1100)–(1326,1137) ∩ blob@(1194,1115)–(1398,1199) (59% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(2375,963)–(3013,1281) h=318px (3.0×med)
- **Fix:** Use INK on cream; add backing plate under accent text

### B17 (?)
- **contrast-local §8.3b**: per-blob contrast 1.02:1 < 3.0:1 — text unreadable on actual local background (blob@(1612,1414)–(1698,1463) fg≈(33, 22, 33) bg≈(30, 20, 31)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(235,556)–(1888,1485) ∩ blob@(254,574)–(639,619) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(211,292)–(2329,464) h=172px (3.6×med), blob@(235,556)–(1888,1485) h=929px (19.6×med), blob@(1951,556)–(3532,1485) h=929px (19.6×med), blob@(2704,832)–(3057,919) h=87px (1.8×med), blob@(2877,1017)–(3599,1143) h=126px (2.7×med), blob@(314,1288)–(1810,1473) h=185px (3.9×med)
- **Fix:** Use INK on cream; add backing plate under accent text

### B18 (?)
- **contrast-local §8.3b**: per-blob contrast 1.58:1 < 3.0:1 — text unreadable on actual local background (blob@(1855,720)–(2057,786) fg≈(44, 34, 51) bg≈(75, 67, 70)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(322,1098)–(545,1189) ∩ blob@(322,1098)–(1233,1407) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(211,292)–(2329,464) h=172px (1.9×med), blob@(2840,517)–(3364,827) h=310px (3.4×med), blob@(322,565)–(778,810) h=245px (2.6×med), blob@(2453,566)–(2896,808) h=242px (2.6×med), blob@(664,594)–(1015,772) h=178px (1.9×med), blob@(322,1098)–(1233,1407) h=309px (3.3×med), blob@(1388,1098)–(2298,1390) h=292px (3.2×med), blob@(2840,1098)–(3364,1414) h=316px (3.4×med)
- **Fix:** Use INK on cream; add backing plate under accent text

### B18B (?)
- **contrast-local §8.3b**: per-blob contrast 1.06:1 < 3.0:1 — text unreadable on actual local background (blob@(1132,870)–(1240,906) fg≈(47, 43, 70) bg≈(41, 40, 64)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1024,517)–(2814,1523) ∩ blob@(2220,517)–(2442,628) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(211,292)–(2329,464) h=172px (2.2×med), blob@(1024,517)–(2814,1523) h=1006px (13.1×med)
- **Fix:** Use INK on cream; add backing plate under accent text

### B19 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.05:1 < 3.0:1 — text unreadable on actual local background (blob@(2640,1458)–(2835,1519) fg≈(190, 123, 91) bg≈(186, 119, 87)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1326,116)–(1462,171) ∩ blob@(923,116)–(3551,1038) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(923,116)–(3551,1038) h=922px (21.4×med), blob@(288,596)–(845,887) h=291px (6.8×med), blob@(1963,1151)–(3551,1611) h=460px (10.7×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B21C (?)
- **contrast-local §8.3b**: per-blob contrast 1.10:1 < 3.0:1 — text unreadable on actual local background (blob@(1742,822)–(1811,853) fg≈(63, 73, 96) bg≈(45, 68, 100)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(2523,577)–(3604,1073) ∩ blob@(2741,994)–(2869,1072) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(235,577)–(1270,1072) h=495px (6.6×med), blob@(2523,577)–(3604,1073) h=496px (6.7×med), blob@(2102,665)–(2440,870) h=205px (2.8×med), blob@(1399,858)–(2079,1072) h=214px (2.9×med), blob@(2020,860)–(2460,1073) h=213px (2.9×med)
- **Fix:** Use INK on cream; add backing plate under accent text

---

## Check summary

| Check | Beats checked | FAILs |
|-------|---------------|-------|
| no-wordy-card §8.5 | 27 | 0 |
| min-size §8.1 | 39 | 3 |
| overflow §8.2 | 39 | 0 |
| contrast §8.3 | 39 | 0 |
| contrast-local §8.3b | 39 | 10 |
| bbox-overlap §8.6b | 39 | 10 |
| card-clip §8.13 | 39 | 0 |
| kerning §8.4 | 0 | 0 |
| redundancy §8.10 (advisory) | 1 | 0 (advisory — no exit effect) |

---

*GATE T: any FAIL blocks `./art run` and `./art final`. Fix the flagged beats and re-run `scripts/type_check.py` until green.*
