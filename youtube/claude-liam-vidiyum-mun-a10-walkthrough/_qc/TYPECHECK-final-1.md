# TYPECHECK.md — GATE T

Reel: `claude-liam-vidiyum-mun-a10-walkthrough`  |  Checked: 2026-12-20T14:56  |  Overall: **FAIL**  |  Beats checked: 31  |  FAILs: 19

Spec: `skills/make/kerning/reference/type-spec.md` §8.  Floor: 1.9% frame-height.  Contrast: 4.5:1 WCAG.  Kern threshold: 3.5× expected advance.  Wordy budget: 2 elements.

| beat | lane | polarity | worst finding | status | fix |
|------|------|----------|---------------|--------|-----|
| B00 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B01 | ? | light | min-size §8.1: min text-run height 51px >= floor 41px | PASS | — |
| B02 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B03 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B04 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B05 | ? | dark | min-size §8.1: min text-run height 102px >= floor 41px | PASS | — |
| B06 | ? | dark | contrast-local §8.3b: per-blob contrast 2.83:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B07 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B08 | ? | dark | min-size §8.1: smallest text run 38px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B09 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B10 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B11 | ? | dark | min-size §8.1: smallest text run 36px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B12 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B13 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B14 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B15 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B16 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B17 | ? | dark | min-size §8.1: smallest text run 37px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B18 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B19 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B20 | ? | dark | contrast-local §8.3b: per-blob contrast 2.41:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B21 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B22 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B23 | ? | dark | min-size §8.1: smallest text run 37px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B24 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B25 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B26 | ? | light | contrast-local §8.3b: per-blob contrast 1.13:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B27 | ? | light | contrast-local §8.3b: per-blob contrast 1.01:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B28 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| B29 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B30 | ? | dark | min-size §8.1: min text-run height 44px >= floor 41px | PASS | — |

---

## Failures requiring action before cut

### B03 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.13:1 < 3.0:1 — text unreadable on actual local background (blob@(2705,572)–(2813,628) fg≈(158, 127, 113) bg≈(143, 120, 103)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(2705,572)–(2813,628) ∩ blob@(2613,572)–(2885,741) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(1331,361)–(1676,516) h=155px (2.2×med), blob@(2613,572)–(2885,741) h=169px (2.4×med), blob@(1390,650)–(1654,796) h=146px (2.1×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B04 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.13:1 < 3.0:1 — text unreadable on actual local background (blob@(2943,1559)–(3077,1597) fg≈(182, 122, 96) bg≈(173, 113, 87)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1326,116)–(1462,171) ∩ blob@(923,116)–(3551,1038) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(923,116)–(3551,1038) h=922px (22.0×med), blob@(288,596)–(845,887) h=291px (6.9×med), blob@(1963,1151)–(3551,1612) h=461px (11.0×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B06 (?)
- **contrast-local §8.3b**: per-blob contrast 2.83:1 < 3.0:1 — text unreadable on actual local background (blob@(2218,1095)–(2263,1124) fg≈(113, 118, 170) bg≈(51, 50, 84)); move label off its background or change text color
- **Fix:** Use INK on cream; add backing plate under accent text

### B07 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.07:1 < 3.0:1 — text unreadable on actual local background (blob@(2907,1487)–(3082,1526) fg≈(202, 128, 67) bg≈(197, 122, 61)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1947,116)–(2065,174) ∩ blob@(1563,116)–(3551,1263) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(1563,116)–(3551,1263) h=1147px (27.6×med), blob@(3402,869)–(3551,966) h=97px (2.3×med), blob@(2310,1183)–(3551,1556) h=373px (9.0×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B08 (?)
- **min-size §8.1**: smallest text run 38px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.07:1 < 3.0:1 — text unreadable on actual local background (blob@(2907,1487)–(3082,1526) fg≈(202, 128, 67) bg≈(197, 122, 61)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1932,116)–(2065,174) ∩ blob@(1642,116)–(3551,963) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(1642,116)–(3551,963) h=847px (16.8×med), blob@(2006,845)–(2240,942) h=97px (1.9×med), blob@(3402,869)–(3551,966) h=97px (1.9×med), blob@(2439,1187)–(3551,1555) h=368px (7.3×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B09 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.07:1 < 3.0:1 — text unreadable on actual local background (blob@(2907,1487)–(3082,1526) fg≈(202, 128, 67) bg≈(197, 122, 61)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1932,116)–(2065,174) ∩ blob@(329,116)–(3551,1518) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(329,116)–(3551,1518) h=1402px (33.8×med), blob@(978,606)–(1460,806) h=200px (4.8×med), blob@(3402,869)–(3551,966) h=97px (2.3×med), blob@(2310,1183)–(3551,1556) h=373px (9.0×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B10 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.08:1 < 3.0:1 — text unreadable on actual local background (blob@(2907,1487)–(3082,1526) fg≈(203, 128, 67) bg≈(197, 122, 61)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1932,116)–(2065,174) ∩ blob@(1642,116)–(3551,963) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(1642,116)–(3551,963) h=847px (19.7×med), blob@(3402,869)–(3551,966) h=97px (2.3×med), blob@(2519,1191)–(3551,1556) h=365px (8.5×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B11 (?)
- **min-size §8.1**: smallest text run 36px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.06:1 < 3.0:1 — text unreadable on actual local background (blob@(2985,1509)–(3120,1555) fg≈(197, 126, 70) bg≈(192, 121, 68)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(970,116)–(3551,1070) ∩ blob@(1933,727)–(1992,764) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(970,116)–(3551,1070) h=954px (20.7×med), blob@(304,591)–(890,889) h=298px (6.5×med), blob@(1679,855)–(2111,944) h=89px (1.9×med), blob@(2175,1183)–(3551,1637) h=454px (9.9×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B12 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.03:1 < 3.0:1 — text unreadable on actual local background (blob@(1040,1566)–(1176,1610) fg≈(187, 121, 88) bg≈(185, 119, 87)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(696,116)–(3551,935) ∩ blob@(769,174)–(856,217) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(696,116)–(3551,935) h=819px (17.6×med), blob@(1862,784)–(2647,939) h=155px (3.3×med), blob@(1691,849)–(1875,934) h=85px (1.8×med), blob@(1959,1111)–(3551,1661) h=550px (11.8×med), blob@(288,1120)–(1861,1619) h=499px (10.7×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B13 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.14:1 < 3.0:1 — text unreadable on actual local background (blob@(2713,1486)–(2834,1519) fg≈(191, 127, 94) bg≈(182, 116, 84)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1326,116)–(1462,170) ∩ blob@(923,116)–(3551,1038) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(923,116)–(3551,1038) h=922px (19.0×med), blob@(288,596)–(845,887) h=291px (6.0×med), blob@(1750,1015)–(1962,1116) h=101px (2.1×med), blob@(439,1151)–(3551,1933) h=782px (16.1×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B14 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.14:1 < 3.0:1 — text unreadable on actual local background (blob@(2713,1486)–(2834,1519) fg≈(191, 127, 93) bg≈(182, 116, 84)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1326,116)–(1462,171) ∩ blob@(923,116)–(3551,1038) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(923,116)–(3551,1038) h=922px (18.8×med), blob@(288,596)–(845,887) h=291px (5.9×med), blob@(1750,1015)–(1962,1116) h=101px (2.1×med), blob@(439,1151)–(3551,1933) h=782px (16.0×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B17 (?)
- **min-size §8.1**: smallest text run 37px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.01:1 < 3.0:1 — text unreadable on actual local background (blob@(3106,1495)–(3279,1535) fg≈(201, 126, 65) bg≈(200, 125, 63)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1954,116)–(2090,177) ∩ blob@(1665,116)–(3551,963) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(1665,116)–(3551,963) h=847px (20.2×med), blob@(2001,845)–(2259,975) h=130px (3.1×med), blob@(2382,1183)–(3551,1553) h=370px (8.8×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B18 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.01:1 < 3.0:1 — text unreadable on actual local background (blob@(3106,1495)–(3279,1535) fg≈(201, 126, 65) bg≈(200, 125, 63)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1954,116)–(2090,177) ∩ blob@(329,116)–(3551,1518) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(329,116)–(3551,1518) h=1402px (35.0×med), blob@(1007,607)–(1484,805) h=198px (5.0×med), blob@(2382,1183)–(3551,1553) h=370px (9.2×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B19 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.07:1 < 3.0:1 — text unreadable on actual local background (blob@(2539,1396)–(2632,1426) fg≈(202, 130, 69) bg≈(188, 128, 79)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1954,116)–(2090,177) ∩ blob@(1665,116)–(3551,963) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(1665,116)–(3551,963) h=847px (20.7×med), blob@(2537,1189)–(3551,1553) h=364px (8.9×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B20 (?)
- **contrast-local §8.3b**: per-blob contrast 2.41:1 < 3.0:1 — text unreadable on actual local background (blob@(1861,787)–(2535,1075) fg≈(144, 133, 148) bg≈(86, 72, 91)); move label off its background or change text color
- **Fix:** Use INK on cream; add backing plate under accent text

### B21 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.12:1 < 3.0:1 — text unreadable on actual local background (blob@(1981,681)–(2525,824) fg≈(143, 129, 120) bg≈(136, 121, 107)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(288,1333)–(3551,1951) ∩ blob@(2000,1370)–(2261,1503) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(1898,732)–(3551,1199) h=467px (4.2×med), blob@(1912,1073)–(2260,1303) h=230px (2.1×med), blob@(3032,1186)–(3551,1532) h=346px (3.1×med), blob@(288,1333)–(3551,1951) h=618px (5.6×med), blob@(2599,1506)–(3111,1727) h=221px (2.0×med), blob@(3020,1604)–(3551,1845) h=241px (2.2×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B23 (?)
- **min-size §8.1**: smallest text run 37px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **Fix:** Increase font_size in scenes.py or Remotion component

### B26 (?)
- **contrast-local §8.3b**: per-blob contrast 1.13:1 < 3.0:1 — text unreadable on actual local background (blob@(1781,855)–(1871,895) fg≈(41, 41, 49) bg≈(31, 32, 38)); move label off its background or change text color
- **Fix:** Use INK on cream; add backing plate under accent text

### B27 (?)
- **contrast-local §8.3b**: per-blob contrast 1.01:1 < 3.0:1 — text unreadable on actual local background (blob@(350,1035)–(499,1070) fg≈(60, 35, 23) bg≈(59, 36, 26)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(334,948)–(571,1072) ∩ blob@(350,1035)–(499,1070) (100% of smaller); separate label positions in scenes.py or Remotion component
- **Fix:** Use INK on cream; add backing plate under accent text

---

## Check summary

| Check | Beats checked | FAILs |
|-------|---------------|-------|
| no-wordy-card §8.5 | 3 | 0 |
| min-size §8.1 | 31 | 15 |
| overflow §8.2 | 31 | 0 |
| contrast §8.3 | 31 | 0 |
| contrast-local §8.3b | 31 | 18 |
| bbox-overlap §8.6b | 31 | 15 |
| card-clip §8.13 | 31 | 0 |
| kerning §8.4 | 0 | 0 |
| redundancy §8.10 (advisory) | 1 | 0 (advisory — no exit effect) |

---

*GATE T: any FAIL blocks `./art run` and `./art final`. Fix the flagged beats and re-run `scripts/type_check.py` until green.*
