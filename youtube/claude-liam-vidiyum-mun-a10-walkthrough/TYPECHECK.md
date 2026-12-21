# TYPECHECK.md — GATE T

Reel: `claude-liam-vidiyum-mun-a10-walkthrough`  |  Checked: 2026-12-20T20:45  |  Overall: **FAIL**  |  Beats checked: 32  |  FAILs: 20

Spec: `skills/make/kerning/reference/type-spec.md` §8.  Floor: 1.9% frame-height.  Contrast: 4.5:1 WCAG.  Kern threshold: 3.5× expected advance.  Wordy budget: 2 elements.

| beat | lane | polarity | worst finding | status | fix |
|------|------|----------|---------------|--------|-----|
| B00 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B01 | ? | light | min-size §8.1: min text-run height 51px >= floor 41px | PASS | — |
| B02 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B03 | ? | dark | min-size §8.1: no text-run blobs above noise threshold — the filter discarded every candid… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B04 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B05 | ? | dark | min-size §8.1: min text-run height 102px >= floor 41px | PASS | — |
| B06 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B07 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B08 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B09 | ? | dark | min-size §8.1: smallest text run 37px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B10 | ? | dark | min-size §8.1: smallest text run 37px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B11 | ? | dark | min-size §8.1: smallest text run 36px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B12 | ? | dark | min-size §8.1: smallest text run 36px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B13 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B14 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B15 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B16 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B17 | ? | dark | min-size §8.1: smallest text run 37px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B18 | ? | dark | min-size §8.1: smallest text run 36px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B19 | ? | dark | min-size §8.1: smallest text run 36px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B20 | ? | dark | min-size §8.1: smallest text run 36px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B21 | ? | dark | min-size §8.1: smallest text run 36px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B22 | ? | dark | contrast-local §8.3b: per-blob contrast 2.51:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B23 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B24 | ? | dark | min-size §8.1: smallest text run 37px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B25 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B26 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B27 | ? | light | contrast-local §8.3b: per-blob contrast 1.14:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B28 | ? | light | contrast-local §8.3b: per-blob contrast 1.01:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B29 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeVerdictArtifact) — §8.1 hachure/crossbar fragment… | PASS | — |
| B30 | ? | light | min-size §8.1: hand-drawn pattern (ClaudeComposerAsk) — §8.1 hachure/crossbar fragments ar… | PASS | — |
| B31 | ? | dark | min-size §8.1: min text-run height 44px >= floor 41px | PASS | — |

---

## Failures requiring action before cut

### B03 (?)
- **min-size §8.1**: no text-run blobs above noise threshold — the filter discarded every candidate, which is what sub-floor type looks like; cannot verify (SHOW-LESS.md)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B04 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.12:1 < 3.0:1 — text unreadable on actual local background (blob@(2943,1559)–(3077,1595) fg≈(181, 122, 96) bg≈(173, 113, 87)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1326,116)–(1462,171) ∩ blob@(923,116)–(3551,1038) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(923,116)–(3551,1038) h=922px (22.0×med), blob@(288,596)–(845,887) h=291px (6.9×med), blob@(1964,1151)–(3551,1611) h=460px (11.0×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B06 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.83:1 < 3.0:1 — text unreadable on actual local background (blob@(1917,1524)–(1988,1553) fg≈(195, 140, 96) bg≈(135, 100, 73)); move label off its background or change text color
- **Fix:** Increase font_size in scenes.py or Remotion component

### B07 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.02:1 < 3.0:1 — text unreadable on actual local background (blob@(1492,1538)–(1599,1573) fg≈(173, 125, 101) bg≈(172, 123, 99)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(288,116)–(2696,932) ∩ blob@(769,174)–(856,217) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(288,116)–(2696,932) h=816px (5.5×med), blob@(288,972)–(1910,1587) h=615px (4.1×med), blob@(1978,1119)–(2707,1458) h=339px (2.3×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B08 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.00:1 < 3.0:1 — text unreadable on actual local background (blob@(2845,1301)–(2946,1336) fg≈(204, 128, 67) bg≈(198, 131, 75)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(288,116)–(2696,932) ∩ blob@(769,174)–(856,217) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(288,116)–(2696,932) h=816px (9.3×med), blob@(288,975)–(2707,1951) h=976px (11.1×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B09 (?)
- **min-size §8.1**: smallest text run 37px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.07:1 < 3.0:1 — text unreadable on actual local background (blob@(2894,1482)–(3058,1520) fg≈(202, 128, 67) bg≈(197, 122, 62)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1926,116)–(2060,174) ∩ blob@(329,116)–(3551,1518) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(329,116)–(3551,1518) h=1402px (32.6×med), blob@(970,605)–(1454,805) h=200px (4.7×med), blob@(3391,868)–(3551,965) h=97px (2.3×med), blob@(2340,1183)–(3551,1551) h=368px (8.6×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B10 (?)
- **min-size §8.1**: smallest text run 37px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.00:1 < 3.0:1 — text unreadable on actual local background (blob@(3141,1496)–(3252,1533) fg≈(201, 126, 65) bg≈(201, 126, 64)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1926,116)–(2060,174) ∩ blob@(1636,116)–(3551,962) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(1636,116)–(3551,962) h=846px (21.7×med), blob@(3391,868)–(3551,965) h=97px (2.5×med), blob@(2542,1189)–(3551,1551) h=362px (9.3×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B11 (?)
- **min-size §8.1**: smallest text run 36px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.03:1 < 3.0:1 — text unreadable on actual local background (blob@(3164,1634)–(3308,1671) fg≈(176, 124, 98) bg≈(174, 122, 94)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(701,116)–(3551,1147) ∩ blob@(758,174)–(856,226) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(701,116)–(3551,1147) h=1031px (23.7×med), blob@(2085,820)–(2402,944) h=124px (2.9×med), blob@(2174,1032)–(3551,1674) h=642px (14.8×med), blob@(1563,1189)–(2047,1471) h=282px (6.5×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B12 (?)
- **min-size §8.1**: smallest text run 36px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.01:1 < 3.0:1 — text unreadable on actual local background (blob@(2787,1484)–(2851,1515) fg≈(188, 122, 88) bg≈(187, 121, 88)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(288,116)–(2883,930) ∩ blob@(2596,116)–(2690,153) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(288,116)–(2883,930) h=814px (17.9×med), blob@(2687,368)–(2835,450) h=82px (1.8×med), blob@(2061,783)–(2990,930) h=147px (3.2×med), blob@(1116,784)–(1875,930) h=146px (3.2×med), blob@(1862,835)–(2041,938) h=103px (2.3×med), blob@(1929,973)–(3323,1567) h=594px (13.1×med), blob@(288,1120)–(1861,1649) h=529px (11.6×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B13 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.16:1 < 3.0:1 — text unreadable on actual local background (blob@(2311,1486)–(2407,1518) fg≈(189, 124, 91) bg≈(178, 112, 79)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1326,116)–(1462,171) ∩ blob@(923,116)–(3551,1038) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(923,116)–(3551,1038) h=922px (18.8×med), blob@(288,596)–(845,887) h=291px (5.9×med), blob@(1750,1015)–(1962,1116) h=101px (2.1×med), blob@(439,1074)–(3551,1933) h=859px (17.5×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B14 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.14:1 < 3.0:1 — text unreadable on actual local background (blob@(2713,1486)–(2834,1519) fg≈(191, 127, 93) bg≈(182, 116, 84)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1326,116)–(1462,171) ∩ blob@(923,116)–(3551,1038) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(923,116)–(3551,1038) h=922px (18.8×med), blob@(288,596)–(845,887) h=291px (5.9×med), blob@(1750,1015)–(1962,1116) h=101px (2.1×med), blob@(439,1151)–(3551,1933) h=782px (16.0×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B17 (?)
- **min-size §8.1**: smallest text run 37px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.05:1 < 3.0:1 — text unreadable on actual local background (blob@(3416,1450)–(3531,1484) fg≈(192, 121, 80) bg≈(187, 118, 77)); move label off its background or change text color
- **Fix:** Increase font_size in scenes.py or Remotion component

### B18 (?)
- **min-size §8.1**: smallest text run 36px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.01:1 < 3.0:1 — text unreadable on actual local background (blob@(2859,1229)–(2966,1281) fg≈(205, 130, 68) bg≈(198, 132, 77)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(288,116)–(2703,930) ∩ blob@(2593,116)–(2685,152) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(288,116)–(2703,930) h=814px (15.7×med), blob@(2053,783)–(2983,930) h=147px (2.8×med), blob@(1106,784)–(1875,930) h=146px (2.8×med), blob@(329,1111)–(2857,1951) h=840px (16.2×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B19 (?)
- **min-size §8.1**: smallest text run 36px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.01:1 < 3.0:1 — text unreadable on actual local background (blob@(3124,1493)–(3293,1534) fg≈(201, 126, 65) bg≈(200, 125, 63)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1985,116)–(2109,180) ∩ blob@(329,116)–(3551,1518) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(329,116)–(3551,1518) h=1402px (34.2×med), blob@(1031,608)–(1503,804) h=196px (4.8×med), blob@(2312,1178)–(3551,1551) h=373px (9.1×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B20 (?)
- **min-size §8.1**: smallest text run 36px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.02:1 < 3.0:1 — text unreadable on actual local background (blob@(3124,1493)–(3259,1529) fg≈(201, 126, 65) bg≈(200, 124, 63)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1985,116)–(2109,180) ∩ blob@(1682,116)–(3551,964) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(1682,116)–(3551,964) h=848px (21.2×med), blob@(2577,1188)–(3551,1551) h=363px (9.1×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B21 (?)
- **min-size §8.1**: smallest text run 36px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.03:1 < 3.0:1 — text unreadable on actual local background (blob@(2623,1537)–(2743,1584) fg≈(185, 120, 91) bg≈(182, 118, 89)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(288,116)–(2893,932) ∩ blob@(769,174)–(856,217) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(288,116)–(2893,932) h=816px (17.4×med), blob@(2065,783)–(3006,932) h=149px (3.2×med), blob@(1108,784)–(1875,932) h=148px (3.1×med), blob@(1862,835)–(2045,938) h=103px (2.2×med), blob@(1929,973)–(3285,1587) h=614px (13.1×med), blob@(288,1120)–(1861,1674) h=554px (11.8×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B22 (?)
- **contrast-local §8.3b**: per-blob contrast 2.51:1 < 3.0:1 — text unreadable on actual local background (blob@(2616,116)–(2698,147) fg≈(173, 155, 157) bg≈(100, 91, 84)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(288,116)–(3019,933) ∩ blob@(770,175)–(856,217) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(288,116)–(3019,933) h=817px (1.9×med)
- **Fix:** Use INK on cream; add backing plate under accent text

### B24 (?)
- **min-size §8.1**: smallest text run 37px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **Fix:** Increase font_size in scenes.py or Remotion component

### B27 (?)
- **contrast-local §8.3b**: per-blob contrast 1.14:1 < 3.0:1 — text unreadable on actual local background (blob@(1781,855)–(1871,895) fg≈(42, 42, 50) bg≈(31, 32, 38)); move label off its background or change text color
- **Fix:** Use INK on cream; add backing plate under accent text

### B28 (?)
- **contrast-local §8.3b**: per-blob contrast 1.01:1 < 3.0:1 — text unreadable on actual local background (blob@(350,1035)–(499,1070) fg≈(60, 35, 23) bg≈(59, 36, 26)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(334,948)–(571,1072) ∩ blob@(350,1035)–(499,1070) (100% of smaller); separate label positions in scenes.py or Remotion component
- **Fix:** Use INK on cream; add backing plate under accent text

---

## Check summary

| Check | Beats checked | FAILs |
|-------|---------------|-------|
| no-wordy-card §8.5 | 3 | 0 |
| min-size §8.1 | 32 | 17 |
| overflow §8.2 | 32 | 0 |
| contrast §8.3 | 32 | 0 |
| contrast-local §8.3b | 32 | 18 |
| bbox-overlap §8.6b | 32 | 15 |
| card-clip §8.13 | 32 | 0 |
| kerning §8.4 | 0 | 0 |
| redundancy §8.10 (advisory) | 1 | 0 (advisory — no exit effect) |

---

*GATE T: any FAIL blocks `./art run` and `./art final`. Fix the flagged beats and re-run `scripts/type_check.py` until green.*
