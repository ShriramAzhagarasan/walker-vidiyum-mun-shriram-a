# TYPECHECK.md — GATE T

Reel: `claude-liam-vidiyum-mun-a10-gdd`  |  Checked: 2026-12-20T15:45  |  Overall: **FAIL**  |  Beats checked: 36  |  FAILs: 9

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
| B03 | ? | light | contrast-local §8.3b: per-blob contrast 1.11:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B04 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B05 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B06 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B07 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B08 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B09 | ? | dark | min-size §8.1: smallest text run 38px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B10 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B11 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B12 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B13 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B14 | ? | light | contrast-local §8.3b: per-blob contrast 1.44:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B15 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B15B | ? | light | contrast-local §8.3b: per-blob contrast 1.01:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B16 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B17 | ? | light | contrast-local §8.3b: per-blob contrast 1.02:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B18 | ? | light | contrast-local §8.3b: per-blob contrast 1.16:1 < 3.0:1 — text unreadable on actual local b… | **FAIL** | Use INK on cream; add backing plate under accent text |
| B19 | ? | dark | min-size §8.1: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a capt… | **FAIL** | Increase font_size in scenes.py or Remotion component |
| B20 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B21 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B21B | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B22 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B23 | ? | light | no-wordy-card §8.5: pull-quote (11 words ≤ 12) | PASS | — |
| B24 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
| B25 | ? | dark | min-size §8.1: min text-run height 101px >= floor 41px | PASS | — |
| B26 | ? | light | no-wordy-card §8.5: no prose payload found | PASS | — |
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
- **contrast-local §8.3b**: per-blob contrast 1.11:1 < 3.0:1 — text unreadable on actual local background (blob@(1988,1042)–(2110,1123) fg≈(37, 35, 55) bg≈(29, 26, 47)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(973,850)–(2271,1581) ∩ blob@(1959,998)–(2062,1058) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(211,292)–(2329,464) h=172px (1.9×med), blob@(2316,720)–(2829,1051) h=331px (3.7×med), blob@(973,850)–(2271,1581) h=731px (8.1×med)
- **Fix:** Use INK on cream; add backing plate under accent text

### B07 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.01:1 < 3.0:1 — text unreadable on actual local background (blob@(3106,1495)–(3279,1535) fg≈(201, 126, 65) bg≈(200, 125, 63)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1954,116)–(2090,177) ∩ blob@(329,116)–(3551,1518) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(329,116)–(3551,1518) h=1402px (35.0×med), blob@(1007,607)–(1484,805) h=198px (5.0×med), blob@(2382,1183)–(3551,1553) h=370px (9.2×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B09 (?)
- **min-size §8.1**: smallest text run 38px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.07:1 < 3.0:1 — text unreadable on actual local background (blob@(2907,1487)–(3082,1526) fg≈(202, 128, 67) bg≈(197, 122, 61)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1932,116)–(2065,174) ∩ blob@(1642,116)–(3551,963) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(1642,116)–(3551,963) h=847px (16.8×med), blob@(2007,845)–(2240,942) h=97px (1.9×med), blob@(3402,869)–(3551,966) h=97px (1.9×med), blob@(2439,1187)–(3551,1555) h=368px (7.3×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B10 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.07:1 < 3.0:1 — text unreadable on actual local background (blob@(2539,1396)–(2632,1426) fg≈(202, 130, 69) bg≈(188, 128, 79)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1954,116)–(2090,177) ∩ blob@(1665,116)–(3551,963) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(1665,116)–(3551,963) h=847px (20.7×med), blob@(2537,1189)–(3551,1553) h=364px (8.9×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

### B14 (?)
- **contrast-local §8.3b**: per-blob contrast 1.44:1 < 3.0:1 — text unreadable on actual local background (blob@(352,1036)–(3490,1314) fg≈(69, 50, 39) bg≈(23, 26, 35)); move label off its background or change text color
- **Fix:** Use INK on cream; add backing plate under accent text

### B15B (?)
- **contrast-local §8.3b**: per-blob contrast 1.01:1 < 3.0:1 — text unreadable on actual local background (blob@(1236,1100)–(1306,1132) fg≈(50, 29, 21) bg≈(33, 33, 40)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(2375,963)–(3013,1281) ∩ blob@(2416,1100)–(2581,1201) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(2375,963)–(3013,1281) h=318px (3.0×med)
- **Fix:** Use INK on cream; add backing plate under accent text

### B17 (?)
- **contrast-local §8.3b**: per-blob contrast 1.02:1 < 3.0:1 — text unreadable on actual local background (blob@(1612,1414)–(1698,1463) fg≈(33, 22, 33) bg≈(30, 20, 31)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(235,556)–(1888,1485) ∩ blob@(254,574)–(639,619) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(211,292)–(2329,464) h=172px (3.6×med), blob@(235,556)–(1888,1485) h=929px (19.6×med), blob@(1951,556)–(3532,1485) h=929px (19.6×med), blob@(2704,832)–(3057,919) h=87px (1.8×med), blob@(2877,1017)–(3599,1143) h=126px (2.7×med), blob@(314,1288)–(1810,1473) h=185px (3.9×med)
- **Fix:** Use INK on cream; add backing plate under accent text

### B18 (?)
- **contrast-local §8.3b**: per-blob contrast 1.16:1 < 3.0:1 — text unreadable on actual local background (blob@(1399,801)–(1833,846) fg≈(58, 34, 24) bg≈(31, 26, 31)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(322,1098)–(1233,1410) ∩ blob@(465,1240)–(541,1284) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(211,292)–(2329,464) h=172px (2.2×med), blob@(2453,517)–(3364,830) h=313px (4.0×med), blob@(630,546)–(1233,833) h=287px (3.6×med), blob@(1866,578)–(2299,833) h=255px (3.2×med), blob@(599,799)–(1223,1029) h=230px (2.9×med), blob@(322,1098)–(1233,1410) h=312px (3.9×med), blob@(2453,1098)–(3364,1610) h=512px (6.5×med)
- **Fix:** Use INK on cream; add backing plate under accent text

### B19 (?)
- **min-size §8.1**: smallest text run 35px < floor 41px (1.9% of 2160px logical); likely a caption/label too small — increase font_size or check if this is a data label needing §7 treatment
- **contrast-local §8.3b**: per-blob contrast 1.12:1 < 3.0:1 — text unreadable on actual local background (blob@(2943,1559)–(3077,1597) fg≈(181, 122, 95) bg≈(173, 113, 86)); move label off its background or change text color
- **bbox-overlap §8.6b**: text-run bbox overlap 100% >= 10% — two labels are printing on top of each other: blob@(1326,116)–(1462,171) ∩ blob@(923,116)–(3551,1038) (100% of smaller); separate label positions in scenes.py or Remotion component | §8.6c ADVISORY: possible fused run(s) — blob@(923,116)–(3551,1038) h=922px (22.5×med), blob@(288,596)–(845,887) h=291px (7.1×med), blob@(1963,1151)–(3551,1612) h=461px (11.2×med)
- **Fix:** Increase font_size in scenes.py or Remotion component

---

## Check summary

| Check | Beats checked | FAILs |
|-------|---------------|-------|
| no-wordy-card §8.5 | 24 | 0 |
| min-size §8.1 | 36 | 4 |
| overflow §8.2 | 36 | 0 |
| contrast §8.3 | 36 | 0 |
| contrast-local §8.3b | 36 | 9 |
| bbox-overlap §8.6b | 36 | 8 |
| card-clip §8.13 | 36 | 0 |
| kerning §8.4 | 0 | 0 |
| redundancy §8.10 (advisory) | 1 | 0 (advisory — no exit effect) |

---

*GATE T: any FAIL blocks `./art run` and `./art final`. Fix the flagged beats and re-run `scripts/type_check.py` until green.*
