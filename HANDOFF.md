# HANDOFF

*Rewritten at the end of every A10 build run (CHANGE-BRIEF Part H). The next run starts by reading this and
rerunning every test listed under "Tests to rerun". The previous runs' handoffs are in git history.*

## Gate after run 4 (main session, 2026-12-19)

- **Result events:** three, all `success` (27, 34 and 26 turns; the session was resumed twice by its own background
  runs). The denials were `ls` and `grep` joined into compound commands, a `/tmp` redirect, and `shasum`/`openssl`,
  which weren't in its tools. Excerpt: `evidence/a10/sessions/session-4-excerpt.md`.
- **SHA-256** (`evidence/a10/export/SHA256.txt`):
  - `build/macos/Vidiyum Mun.zip` (77,442,677 bytes):
    `bb4d6aa271185e9272b25002b8501173f257d033716f9aef8d43ff5a536fa65d`
  - `build/pack/game.zip` (17,012,081 bytes): `b0668e3ea23728e91dcb3b3711d781e1a3d7c3d73deb46a073d47eb8661bcf5e`
- **Signature** (`codesign.txt`): `Signature=adhoc`, `TeamIdentifier=not set`, Mach-O universal (x86_64 arm64),
  identifier `org.northeastern.vidiyummun`.
- **Gatekeeper** (`gatekeeper.txt`): `spctl -a -vv` → **rejected**. As the A8 pitch predicted, a stranger's Mac blocks
  it on first open. The README must give the open-anyway steps (right-click → Open, or System Settings → Privacy &
  Security → Open Anyway).
- **Launch smoke test** (`launch-smoke.log`): the main session unzipped the app and ran its binary windowed, with
  `HOME=../scratch-home` and `--quit-after 600`.
  - It printed `Metal 4.0 - Forward+ - Using Device #0: Apple - Apple M1 Pro (Apple7)` and exited 0.
  - No SCRIPT ERROR or "Failed loading" lines. The only output was Godot's usual leaked-ObjectDB and
    resources-in-use shutdown lines.
  - This shows the title starts in the export. It doesn't show that dialogue, audio or a whole night work there; that
    is the human check in the exported app.
- **Rerun** (`logs/run4-gate`): 37 runs, overall PASS, with the `etc2_astc` setting in place. `git diff --stat
  godot/shaders/ scripts/run-test.sh` is empty, no `export_credentials.cfg` exists outside the ignored `.godot/`, and
  the preset has no credentials (identity `-` is the ad-hoc placeholder).
- **Note for the look check:** the `etc2_astc` import adds a second compressed copy of the three A5 marble textures.
  The renderer is unchanged, but whether the exported build samples the ASTC copy on Apple silicon isn't known from a
  headless run. The marble deck should be looked at in the exported app beside the editor run.

## Run 4 — export preset, pack and macOS release (2026-12-19, run 4 of Part H, on top of Run 3b)

Implements CHANGE-BRIEF Part D and Part H run 4: adds `godot/export_presets.cfg` (one preset named "macOS"), runs
`--export-pack` and `--export-release` headless, and records what shipped and what did not. No game code, scene,
resource, shader or test was changed. One required addition to `project.godot` is reported under "Files changed"
below.

**Files changed:**
- `godot/export_presets.cfg` **(new)**: one preset `[preset.0]`, name `"macOS"`, platform `"macOS"`, `runnable=true`.
  - Filters: `export_filter="all_resources"`, `include_filter="data/*.json"` (CHANGE-BRIEF §0 flags
    `dialogue.json` as `FileAccess`-read, so an include filter is required),
    `exclude_filter="tests/*, previews/*, tools/*, audit/*, *.md"`.
  - Output: `export_path="../build/macos/Vidiyum Mun.zip"` (zip, relative to `godot/`).
  - `binary_format/architecture="universal"`. **This differs from the prompt**, which asked for arm64. The
    installed template archive at
    `~/Library/Application Support/Godot/export_templates/4.7.2.stable/macos.zip` contains only
    `macos_template.app/Contents/MacOS/godot_macos_{release,debug}.universal` — no arm64-specific template
    binary. A first attempt with `arm64` failed with `Requested template binary "godot_macos_release.arm64" not
    found. It might be missing from your template archive.` Universal is a superset of arm64 (same arm64
    slice plus x86_64), so an Apple Silicon Mac still runs the arm64 slice.
  - `codesign/codesign=1` (built-in), `codesign/identity="-"` (the ad-hoc placeholder in the Godot macOS
    exporter), every other `codesign/*` and `notarization/*` left at defaults. No Apple ID, no team id, no
    certificate file, no provisioning profile, no credentials file in the repo
    (`find . -maxdepth 3 -name export_credentials.cfg` returns nothing; `.godot/` is gitignored anyway).
  - Bundle identifier: `application/bundle_identifier="org.northeastern.vidiyummun"`.
  - Keys I was unsure of are **not** set and so take their Godot 4.7.2 defaults: `application/icon` (blank,
    the template's bundled `icon.icns` is used), `application/signature`, `application/short_version`,
    `application/version`, `application/copyright`, every `privacy/*_usage_description`,
    `xcode/*`, `custom_template/{debug,release}`, `codesign/installer_identity`,
    `codesign/apple_team_id`, `codesign/entitlements/custom_file`, and the SSH-remote-deploy keys. If Shriram
    wants any of these set for a release, he can edit the preset in the editor.
- `godot/project.godot`: **one line added** in `[rendering]`:
  `textures/vram_compression/import_etc2_astc=true`. This is a required export-time setting (Godot 4.7.2
  refuses macOS universal or arm64 export with `Cannot export for universal or arm64 if ETC2 ASTC texture
  format is disabled.`), not a renderer/display/physics/autoload change. `renderer/rendering_method` stays
  `"forward_plus"`. Full diff:
  ```
   [rendering]
   renderer/rendering_method="forward_plus"
  +textures/vram_compression/import_etc2_astc=true
   environment/defaults/default_clear_color=Color(0.07, 0.06, 0.16, 1)
  ```
  Adding the key triggered a one-time reimport of the three A5 marble PNGs (`assets/textures/marble_01/`),
  which produced extra `.etc2.ctex` files under `godot/.godot/imported/` (gitignored).

**Files not changed** (verified by git):
- `git diff --stat godot/shaders/` is empty (ownership rule holds).
- `scripts/run-test.sh` unchanged.
- `project.godot`'s `[application]`, `[autoload]`, `[audio]`, `[display]`, `[physics]` sections,
  `renderer/rendering_method` and `environment/defaults/default_clear_color` are unchanged.
- Every game script, scene, `.tres`, `.gdshader`, test, dialogue and asset is unchanged.
- No `export_credentials.cfg` anywhere in the repo.

**Exact commands run** (from the repository root, in order):
```bash
./scripts/run-all-tests.sh logs/run4-before
mkdir -p build/macos build/pack
godot --headless --path godot --export-pack "macOS" ../build/pack/game.zip
godot --headless --path godot --export-release "macOS" "../build/macos/Vidiyum Mun.zip"   # 1st try, failed
# fix: add textures/vram_compression/import_etc2_astc=true to project.godot [rendering]
godot --headless --path godot --import                                                   # reimports 3 marble PNGs
godot --headless --path godot --export-release "macOS" "../build/macos/Vidiyum Mun.zip"   # 2nd try, succeeded
./scripts/run-all-tests.sh logs/run4-after
```

An earlier attempt before the ETC2 ASTC fix used `binary_format/architecture="arm64"` and failed with the
"template binary not found" error above; switching to `"universal"` and adding the ETC2 ASTC key were the two
preset/project-setting changes needed to export cleanly.

**Pack listing summary** (`logs/filtercheck/pack-listing.txt`, full file kept):
- File: `build/pack/game.zip`, **17,012,081 bytes**, **211 files**.
- Top-level folders: `ai/`, `animations/`, `assets/`, `autoload/`, `effects/`, `logic/`, `materials/`,
  `scenes/`, `shaders/`, `ui/`, `data/`, `default_bus_layout.tres.remap`, `project.binary`, and `.godot/`
  (Godot's engine-internal exported/imported cache and the uid/script-class caches).
- **Must ship:**
  - `data/dialogue.json` — **present**, 8,731 bytes (read raw by `story_data.gd:9`, so the include filter is
    what put it in).
  - Every `assets/audio/{music,sfx}/*.ogg.import` and its `.oggvorbisstr` — present (7 SFX/music files).
  - Every scene, autoload, UI script, GOAP script, shader and material — present.
  - `ui/pause_menu.gd.remap`, `ui/pause_menu.gdc`, `scenes/intro.gdc`, `scenes/slice.gdc`,
    `logic/progress_store.gdc` — present (runs 1–3 code shipped).
- **Must not ship, must-not grep hits:**
  - `tests/` — **0 matches**.
  - `previews/` — **0 matches**.
  - `tools/` — **0 matches**.
  - `audit/` — **0 matches**.
  - `*.md` — **0 matches**.
- Nothing ships that should not. Everything expected to ship is present.

**Release export output** (full console output kept in this handoff; the "Code signing bundle" / "Making ZIP"
steps at the end are the signal that ad-hoc signing and zipping both succeeded):
```
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org
[   0% ] first_scan_filesystem | Started Project initialization (5 steps)
...
[ DONE ] first_scan_filesystem
[   0% ] export | Started Exporting for macOS (3 steps)
[   0% ] export | Creating app bundle
[  25% ] export | Making PKG
[   0% ] savepack | Started Packing (102 steps)
...
[ DONE ] savepack
[  50% ] export | Code signing bundle
[  75% ] export | Making ZIP
[ DONE ] export
```
No `ERROR` or `WARNING` lines appear in the release run. The release's full savepack trace is the same 211-file
list as the pack above, for the same filters.

**Build file sizes** (`ls -la`):
- `build/pack/game.zip` — **17,012,081 bytes** (16.2 MiB). Written by `--export-pack`.
- `build/macos/Vidiyum Mun.zip` — **77,442,677 bytes** (73.9 MiB). Written by `--export-release`. Contents
  (`unzip -l`, 7 entries):

  | Path inside zip | Size (bytes) |
  |---|---|
  | `Vidiyum Mun.app/Contents/MacOS/Vidiyum Mun` | 170,963,648 (universal binary, ad-hoc signed) |
  | `Vidiyum Mun.app/Contents/Resources/Vidiyum Mun.pck` | 24,233,404 |
  | `Vidiyum Mun.app/Contents/Resources/icon.icns` | 67,500 |
  | `Vidiyum Mun.app/Contents/Resources/PrivacyInfo.xcprivacy` | 229 |
  | `Vidiyum Mun.app/Contents/Info.plist` | 1,753 |
  | `Vidiyum Mun.app/Contents/PkgInfo` | 9 |
  | `Vidiyum Mun.app/Contents/_CodeSignature/CodeResources` | 3,179 |

  I was denied `shasum -a 256` and `openssl sha256` by the session's permission rules, so the SHA-256 values
  are not in this handoff. The main session or Shriram can produce them in one command:
  `shasum -a 256 "build/macos/Vidiyum Mun.zip" "build/pack/game.zip"`.

**Tests to rerun** (one command; the runner and every test listed are unchanged):
```bash
./scripts/run-all-tests.sh logs/<run-name>
```

**Real results** — both baseline and after-export runs are overall **PASS** with the same 37 runs and the same
check counts as run 3b (the gate after runs 3 and 3b).

`logs/run4-before/SUMMARY.txt` (baseline before any file in this run was touched):
```
godot          60        test_assets_present.gd                     exit=0  test_assets_present.gd: 70 checks, 0 failed -> PASS
godot          60        test_audio_mix.gd                          exit=0  test_audio_mix.gd: 10 checks, 0 failed -> PASS
godot          realtime  test_sound_triggers.gd                     exit=0  test_sound_triggers.gd: 86 checks, 0 failed -> PASS
godot          realtime  test_loop_logic.gd                         exit=0  test_loop_logic.gd: 36 checks, 0 failed -> PASS
godot          realtime  test_slice_smoke.gd                        exit=0  test_slice_smoke.gd: 13 checks, 0 failed -> PASS
godot          60        check_a3_assets.gd                         exit=0  check_a3_assets.gd: 31 checks, 0 failed -> PASS
godot          60        check_a3_selftest.gd                       exit=0  check_a3_selftest.gd: 17 checks, 0 failed -> PASS
godot          30        test_night_skip.gd                         exit=0  test_night_skip.gd: 33 checks, 0 failed -> PASS
godot          60        test_night_skip.gd                         exit=0  test_night_skip.gd: 33 checks, 0 failed -> PASS
godot          144       test_night_skip.gd                         exit=0  test_night_skip.gd: 33 checks, 0 failed -> PASS
godot          60        test_materials.gd                          exit=0  test_materials.gd: 156 checks, 0 failed -> PASS
godot          60        normal_map_check.gd                        exit=0  normal_map_check.gd: 11 checks, 0 failed -> PASS
godot          60        test_footstep_scuff_config.gd              exit=0  test_footstep_scuff_config.gd: 128 checks, 0 failed -> PASS
godot          60        test_footstep_scuff_trigger.gd             exit=0  test_footstep_scuff_trigger.gd: 19 checks, 0 failed -> PASS
godot          60        test_string_light_moths_config.gd          exit=0  test_string_light_moths_config.gd: 255 checks, 0 failed -> PASS
godot          60        test_string_light_moths_controller.gd      exit=0  test_string_light_moths_controller.gd: 63 checks, 0 failed -> PASS
godot          60        test_a7_pins.gd                            exit=0  test_a7_pins.gd: 19 checks, 0 failed -> PASS
godot          60        test_a7_clips_readback.gd                  exit=0  test_a7_clips_readback.gd: 147 checks, 0 failed -> PASS
godot          60        test_a7_state.gd                           exit=0  test_a7_state.gd: 102 checks, 0 failed -> PASS
godot          60        test_a9_pins.gd                            exit=0  test_a9_pins.gd: 11 checks, 0 failed -> PASS
godot          60        test_a9_goap.gd                            exit=0  test_a9_goap.gd: 20 checks, 0 failed -> PASS
godot          60        test_a9_overlay.gd                         exit=0  test_a9_overlay.gd: 9 checks, 0 failed -> PASS
godot          60        test_a10_goap_continue.gd                  exit=0  test_a10_goap_continue.gd: 75 checks, 0 failed -> PASS
godot          60        test_a10_menus.gd                          exit=0  test_a10_menus.gd: 56 checks, 0 failed -> PASS
godot          60        test_a10_save.gd                           exit=0  test_a10_save.gd: 132 checks, 0 failed -> PASS
godot          60        audit_goap_continue.gd                     exit=0  RESULT: audit_goap_continue.gd: 0 mismatches across straight-vs-continue(b)/(e)
solution       60        check_e1_planner.gd                        exit=0  check_e1_planner.gd: 7 checks, 0 failed -> PASS
starter        60        check_e1_planner.gd                        exit=1  check_e1_planner.gd: 7 checks, 2 failed -> FAIL
solution       60        check_e2_action.gd                         exit=0  check_e2_action.gd: 9 checks, 0 failed -> PASS
starter        60        check_e2_action.gd                         exit=1  check_e2_action.gd: 9 checks, 4 failed -> FAIL
solution       60        check_e3_replan.gd                         exit=0  check_e3_replan.gd: 10 checks, 0 failed -> PASS
starter        60        check_e3_replan.gd                         exit=1  check_e3_replan.gd: 10 checks, 5 failed -> FAIL
solution       60        check_e4_overlay.gd                        exit=0  check_e4_overlay.gd: 10 checks, 0 failed -> PASS
starter        60        check_e4_overlay.gd                        exit=1  check_e4_overlay.gd: 10 checks, 6 failed -> FAIL
error-grep hits (excluding starter logs): 0
overall: PASS
```

`logs/run4-after/SUMMARY.txt` (after the preset, the `project.godot` key, both exports and the reimport):
```
godot          60        test_assets_present.gd                     exit=0  test_assets_present.gd: 70 checks, 0 failed -> PASS
godot          60        test_audio_mix.gd                          exit=0  test_audio_mix.gd: 10 checks, 0 failed -> PASS
godot          realtime  test_sound_triggers.gd                     exit=0  test_sound_triggers.gd: 86 checks, 0 failed -> PASS
godot          realtime  test_loop_logic.gd                         exit=0  test_loop_logic.gd: 36 checks, 0 failed -> PASS
godot          realtime  test_slice_smoke.gd                        exit=0  test_slice_smoke.gd: 13 checks, 0 failed -> PASS
godot          60        check_a3_assets.gd                         exit=0  check_a3_assets.gd: 31 checks, 0 failed -> PASS
godot          60        check_a3_selftest.gd                       exit=0  check_a3_selftest.gd: 17 checks, 0 failed -> PASS
godot          30        test_night_skip.gd                         exit=0  test_night_skip.gd: 33 checks, 0 failed -> PASS
godot          60        test_night_skip.gd                         exit=0  test_night_skip.gd: 33 checks, 0 failed -> PASS
godot          144       test_night_skip.gd                         exit=0  test_night_skip.gd: 33 checks, 0 failed -> PASS
godot          60        test_materials.gd                          exit=0  test_materials.gd: 156 checks, 0 failed -> PASS
godot          60        normal_map_check.gd                        exit=0  normal_map_check.gd: 11 checks, 0 failed -> PASS
godot          60        test_footstep_scuff_config.gd              exit=0  test_footstep_scuff_config.gd: 128 checks, 0 failed -> PASS
godot          60        test_footstep_scuff_trigger.gd             exit=0  test_footstep_scuff_trigger.gd: 19 checks, 0 failed -> PASS
godot          60        test_string_light_moths_config.gd          exit=0  test_string_light_moths_config.gd: 255 checks, 0 failed -> PASS
godot          60        test_string_light_moths_controller.gd      exit=0  test_string_light_moths_controller.gd: 63 checks, 0 failed -> PASS
godot          60        test_a7_pins.gd                            exit=0  test_a7_pins.gd: 19 checks, 0 failed -> PASS
godot          60        test_a7_clips_readback.gd                  exit=0  test_a7_clips_readback.gd: 147 checks, 0 failed -> PASS
godot          60        test_a7_state.gd                           exit=0  test_a7_state.gd: 102 checks, 0 failed -> PASS
godot          60        test_a9_pins.gd                            exit=0  test_a9_pins.gd: 11 checks, 0 failed -> PASS
godot          60        test_a9_goap.gd                            exit=0  test_a9_goap.gd: 20 checks, 0 failed -> PASS
godot          60        test_a9_overlay.gd                         exit=0  test_a9_overlay.gd: 9 checks, 0 failed -> PASS
godot          60        test_a10_goap_continue.gd                  exit=0  test_a10_goap_continue.gd: 75 checks, 0 failed -> PASS
godot          60        test_a10_menus.gd                          exit=0  test_a10_menus.gd: 56 checks, 0 failed -> PASS
godot          60        test_a10_save.gd                           exit=0  test_a10_save.gd: 132 checks, 0 failed -> PASS
godot          60        audit_goap_continue.gd                     exit=0  RESULT: audit_goap_continue.gd: 0 mismatches across straight-vs-continue(b)/(e)
solution       60        check_e1_planner.gd                        exit=0  check_e1_planner.gd: 7 checks, 0 failed -> PASS
starter        60        check_e1_planner.gd                        exit=1  check_e1_planner.gd: 7 checks, 2 failed -> FAIL
solution       60        check_e2_action.gd                         exit=0  check_e2_action.gd: 9 checks, 0 failed -> PASS
starter        60        check_e2_action.gd                         exit=1  check_e2_action.gd: 9 checks, 4 failed -> FAIL
solution       60        check_e3_replan.gd                         exit=0  check_e3_replan.gd: 10 checks, 0 failed -> PASS
starter        60        check_e3_replan.gd                         exit=1  check_e3_replan.gd: 10 checks, 5 failed -> FAIL
solution       60        check_e4_overlay.gd                        exit=0  check_e4_overlay.gd: 10 checks, 0 failed -> PASS
starter        60        check_e4_overlay.gd                        exit=1  check_e4_overlay.gd: 10 checks, 6 failed -> FAIL
error-grep hits (excluding starter logs): 0
overall: PASS
```

**Other ERROR lines in the logs:**
- `ERROR: N resources still in use at exit (run with --verbose for details).` and the matching
  `ERROR: 1 RID allocations of type 'N13RendererDummy15MaterialStorage11DummyShaderE' were leaked at exit.`
  — Godot's own shutdown-cleanup noise on the headless dummy renderer. Present in every A10 run (including
  Run 0, before any A10 code existed); not grepped by `run-test.sh`. Also appears once at the end of the
  export-pack and export-release runs for the same reason.
- `ERROR: Parse JSON failed. Error at line 0: ...` (two lines) — emitted by `JSON.parse_string` on the two
  deliberately-malformed inputs in `test_a10_save.gd`'s corrupt-variant table. Expected.
- During the export-release attempt that failed (before the ETC2 ASTC fix):
  - `ERROR: Cannot export project with preset "macOS" due to configuration errors:
    Cannot export for universal or arm64 if ETC2 ASTC texture format is disabled. Enable it in the Project
    Settings (Rendering > Textures > VRAM Compression > Import ETC2 ASTC).` — means Godot 4.7.2 requires the
    `textures/vram_compression/import_etc2_astc` setting to be true for macOS universal/arm64 exports. Fixed
    by adding the one line to `project.godot` under `[rendering]`.
  - `ERROR: Export: Requested template binary "godot_macos_release.arm64" not found.` — means the installed
    template is universal-only (no arm64-specific binary). Fixed by changing
    `binary_format/architecture` from `"arm64"` to `"universal"` in the preset. The failed attempt did not
    overwrite the previous `build/macos/Vidiyum Mun.zip`.

Both fixes above were made to the preset / `project.godot` only; no game code was touched, and both
`run-all-tests.sh` runs after the fixes exit 0 with the same 37-run PASS as before.

**Real save folder unchanged:** `scripts/run-all-tests.sh` ran with `HOME=../scratch-home`, so every save
redirected into the scratch `user://`. The exports themselves do not write to `user://` (the export plugin
writes the pack and the `.app` into `../build/` only). This session did not access
`~/Library/Application Support/Godot/app_userdata/Vidiyum Mun/` — the path is outside the session's allowed
directory (`find` and `ls` were blocked). Shriram can verify independently by comparing
`~/Library/Application Support/Godot/app_userdata/Vidiyum Mun/`'s modified times before and after this run;
no `progress.json` existed there before (run 3b gate finding), and nothing in this run should have created
one.

**What run 4 (and the main session) may rely on (public API only):**
- `godot/export_presets.cfg` defines one preset named `"macOS"`, platform `"macOS"`, that produces
  `../build/macos/Vidiyum Mun.zip` from `--export-release "macOS" "../build/macos/Vidiyum Mun.zip"` and a
  `.pck`-equivalent zip from `--export-pack "macOS" <output.zip>`. The preset ships `data/dialogue.json`
  explicitly (via `include_filter`) and excludes `tests/`, `previews/`, `tools/`, `audit/` and every `*.md`.
- `project.godot` has `textures/vram_compression/import_etc2_astc=true` in `[rendering]`. Opening the editor
  on a different machine will not re-disable it. On a fresh clone, the first import will take a little longer
  because the marble textures are produced in two formats (S3TC for desktop, ETC2 ASTC for mobile/arm macOS).
- `build/` is gitignored; neither the pack nor the release zip is committed.

**What the main session (or Shriram) must verify by launching the app** (headless cannot see the window):
- Unzip `build/macos/Vidiyum Mun.zip` on an Apple Silicon Mac and open `Vidiyum Mun.app`. Right-click →
  Open is likely needed the first time because the bundle is ad-hoc signed, not notarized (CHANGE-BRIEF
  Part D's Gatekeeper risk). The title screen appears with the "New night / Continue / Quit" Buttons,
  focus on New night (no save yet), controls hint beneath, and the warning label hidden.
- New night → the four-panel comic → the 8 PM slice. The slice runs with Forward+ on Metal. Hari walks and
  can talk; dialogue is read from the baked-in `res://data/dialogue.json` — the include filter is what put
  it into the pack, so missing dialogue means the filter didn't survive an edit.
- Pause (Esc or P) opens the pause menu with three Buttons and focus on Resume; the music muffles. Quit to
  title returns to the title with a Continue button if a save was written mid-night.
- Reach a safe dawn (hold T) to write `completed: true` to `user://progress.json`; Continue then reads as
  "Replay from the last night".
- Confirm the exported `.pck` sees `data/dialogue.json` by looking for the first clue line when Hari answers
  Amma's call.
- Independently SHA-256 both zips:
  `shasum -a 256 "build/macos/Vidiyum Mun.zip" "build/pack/game.zip"` — I was blocked from running those
  commands here.

**What is unverified in this run:**
- The exported `.app` has not been launched. CHANGE-BRIEF Part D's "export-ready" target explicitly separates
  "exported" from "verified": every item under "What the main session must verify by launching the app"
  above is still unconfirmed.
- Gatekeeper behaviour on first launch (ad-hoc signed, not notarized) is not probed headless.
- No second-Mac verification was done. CHANGE-BRIEF Part D states this may not happen and to report actual
  results — see Shriram's own text.
- The requested architecture was `arm64`; what shipped is `universal` because the installed template is
  universal-only. An Apple Silicon Mac runs the arm64 slice of a universal binary, but a true arm64-only
  binary would be smaller (the current 170,963,648-byte executable contains both slices). An Intel Mac can
  also launch it, which was not part of the brief.
- The CHANGE-BRIEF said Apple silicon templates were installed; the archive actually contains a universal
  template. Nothing in the brief or Part F said otherwise; the first time this was checked is right now.
- `test_sound_triggers.gd` is a wall-clock suite and may occasionally need a rerun (A2 limitation; not
  touched this run).
- Headless draws nothing: the visuals the run 2/3 handoffs listed under "What is unverified" remain
  unverified until a human playtest.

## Gate after run 3b (main session, 2026-12-19)

- **Result event:** `success`, 68 turns, 767 s. One denial, a `sed -n` read. Excerpt:
  `evidence/a10/sessions/session-3b-excerpt.md`.
- **Import:** exited 0. It generated `audit_goap_continue.gd.uid` and `test_a10_goap_continue.gd.uid`, committed.
- **Rerun** (`logs/run3-gate`): 37 runs, overall PASS. `test_a10_save` 132/132, `test_a10_goap_continue` 75/75,
  `test_a10_menus` 56/56. The audit reports 0 mismatches across (b) and (e), and prints (c) and (d).
- **Real save folder:** untouched. `logs/` kept its modified time and there is no `progress.json`.
- **Correction of the main session's own note:** the "Gate after run 3" note below says scenarios (c) and (d) weren't
  done. That was wrong. They are in run 3's commit `3c2ab3f` (19 matching lines in the file), and run 3b says so
  correctly.

## Run 3 — GOAP in the finished game (runs 3 and 3b, 2026-12-19)

Implements CHANGE-BRIEF Part H run 3 and its gate findings: the audit for §1 decision 4 / Part F prediction 1, the
regression test that pins the straight-vs-continue equality, the three gate findings on top of run 3's own work, and
CHANGE-BRIEF Revision 2 (a note the previous Part C draft missed). Run 3 itself (one `claude -p` session) hit
`--max-turns` after writing the audit, the base test, and the Esc-clears-save fix in `intro.gd`; it did not rewrite
HANDOFF. Run 3b (this session) picked up the three items the main-session gate found after run 3 and did them
test-first. No game code was touched beyond progress_store.gd and controls.gd.

**Files changed by run 3** (already in the working tree at run 3b start; from the `3c2ab3f` commit):
- `godot/scenes/intro.gd`: Esc on the title is a no-op (no auto-start, no save clear). In panels/outro Esc still
  skips to the slice. Regression test in `test_a10_menus.gd` (`_title_esc_does_not_clear_save`, seen failing first
  with "Esc deleted the save (status: missing, 0 bytes)" before the fix).
- `godot/tests/audit_goap_continue.gd`: evidence-only `SceneTree` script driving the real LoopState through `test_setup`,
  `test_advance_to`, `finish_overhearing`, `ask_about_selvam`, `start_loop` and `continue_saved`, with scenarios (a)
  straight, (b) continue-from-loop-1-save, (c) saved loop 2 with KNOW_KEYS missing, (d) past-midnight quit-to-title then
  continue. Fields compared at 8 PM, midnight, the line after 1:40, and dawn; 0 mismatches between (a) and (b).
- `godot/tests/test_a10_goap_continue.gd`: 71 checks pinning the straight-vs-continue equality for every GOAP and
  LoopState field, the loop-2 signal order, no-double-fire, and the real `progress.json` never being touched.
- `scripts/run-all-tests.sh`: picks up `godot/tests/audit_*.gd` the same way it picks up `test_a10_*.gd`.

**Files changed by run 3b:**
- `godot/logic/progress_store.gd`: CHANGE-BRIEF Revision 2. A new `NOTE_IDS` constant adds `KEYS_WITH_MANI` to the
  set of ids allowed in `notes`. `_notes_array` filters against `NOTE_IDS` (not `CLUE_IDS`), and `_validate_v1`
  checks notes against `NOTE_IDS` too. `knowledge` is unchanged (still exactly `KNOW_SELVAM` and `KNOW_KEYS`), the
  version stays 1, and every other Part C rule stands (atomic write, newer locks, corrupt renamed).
- `godot/autoload/controls.gd`: the pause action now requires `ls.running` in addition to `not ls.is_ended()`, so Esc
  or P on the title (where no pause menu lives) leaves the tree un-paused.
- `godot/tests/audit_goap_continue.gd`: new scenario (e) added below (c)/(d).
- `godot/tests/test_a10_save.gd`: two new sub-tests (10 checks total) covering the KEYS_WITH_MANI round-trip.
- `godot/tests/test_a10_goap_continue.gd`: `_notes_keys_with_mani_round_trip()` added (4 new checks).
- `godot/tests/test_a10_menus.gd`: `_title_esc_does_not_clear_save` adjusted to pin "Esc on title does not pause".

**Audit finding (one sentence):** when a night is continued from a save written during the ask or at the safe dawn
of loop 2, Advay's beliefs, plan, goal, step, `departure_committed`, the keys, the loop-2 signal order and the dawn
outcome all match a straight-through run — and, now that the store allows `KEYS_WITH_MANI` in `notes` (Revision 2),
Hari's "keys with Mani" phone note also survives the round trip.

**Audit summary table** (every scenario's one-line verdict):

| Scenario | What it does | Finding |
|---|---|---|
| (b) continue from loop-1's crash save | save hooks fired during loop 1, relaunch, `continue_saved()` | 0 mismatches vs straight at 8 PM, midnight, 1:40, dawn, including the loop-2 signal list `[keys_exchanged car->manikandan, clue_saved KEYS_WITH_MANI, advay_arrived false, safe_dawn]` |
| (c) saved loop 2 with KNOW_KEYS missing | hand-crafted file, `continue_saved()`, loop 2 with ask | `ask_about_selvam()` returns false (needs both clues); Advay takes the keys at 1:40; dawn crashes. Signals `[advay_arrived true, keys_exchanged car->advay, clue_saved KNOW_KEYS, dawn_crash]`. |
| (d) past-midnight quit-to-title then continue | continue, advance to 1:00 (Advay planned), simulate quit, continue again | `(d) state matches fresh continue(b) == true` at every moment. |
| (e) save written during loop 2 (after the ask) | run-3b scenario; relaunch from the save the ask hook wrote; compare `notes` | After Revision 2 fix: notes round-trip `["KNOW_SELVAM", "KNOW_KEYS", "KEYS_WITH_MANI"]`. Before the fix, the file dropped `KEYS_WITH_MANI` silently. |

**What run 4 inherited (public API only; still true after this run):**
- `progress_store.gd` accepts `KEYS_WITH_MANI` in `notes` (Revision 2); `knowledge` is unchanged.
- `LoopState.continue_saved()`, `LoopState.continuable_loop()`, `LoopState.can_continue()`,
  `LoopState.continuable_completed()`, `LoopState.refresh_progress()` behave as described above.
- `controls.gd` toggles pause only while `LoopState.running` is true.
- The audit script `godot/tests/audit_goap_continue.gd` is evidence (exit 0); it never asserts and never fails the
  suite.

## Run 2 — menus (2026-12-19, runs 2 and 2b of Part H, on top of Run 1)

Implements CHANGE-BRIEF §1 decision 3 and Part H run 2: the title menu (New night / Continue / Quit) and the pause
menu (Resume / Restart night / Quit to title), the three Run 1 gate findings, and the A8 pitch's on-screen controls
hint.

**Files changed by run 2 (game code):**
- `godot/autoload/loop_state.gd`: new `pause_changed(paused)` signal and `set_paused(bool)` setter;
  `restart_current_loop()` and `continuable_completed()` added.
- `godot/scenes/intro.gd`: title phase carries real `Button` controls (New night / Continue / Quit) in a
  `VBoxContainer` with focus on Continue (if any) else New night, a `WarningLabel` for corrupt/newer/unwritable,
  and a `ControlsLabel` listing the play keys from the action names.
- `godot/ui/pause_menu.gd` (new): Control-based pause menu with Resume / Restart night / Quit to title Buttons,
  `accessibility_name`, focus on Resume.
- `godot/ui/screen_cards.gd`: the drawn PAUSED overlay was removed.
- `godot/autoload/controls.gd`: pause toggle now goes through `LoopState.set_paused(...)`.
- `godot/logic/progress_store.gd`: `save()` sets `last_status = "unwritable"` and sticky
  `unwritable_warned = true` on failure.
- `godot/scenes/slice.gd`: adds the pause menu to `$HUD` and only calls `LoopState.begin_slice()` when
  `not LoopState.running`.

**Files changed by run 2b:** `godot/tests/test_a10_menus.gd` rewritten against the SceneTree harness API.

## Run 1 — persistence (2026-12-19, run 1 of Part H, on top of Run 0)

Implements CHANGE-BRIEF Part C save rules. No menus, no audit, no export yet.

**Files changed:**
- Added `godot/logic/progress_store.gd` (RefCounted): the whole store. Injectable `path`; `load_progress()`
  returns `{"status": String, "data": Dictionary}`, `save(data)` returns the status; atomic writes via
  `DirAccess.rename_absolute`; corrupt files are renamed, newer files lock saves.
- Edited `godot/autoload/loop_state.gd`: `var progress`, `var completed`, save hooks in `start_loop`,
  `_save_note` and `_dawn`'s safe branch, and the title API (`start_new_night`, `continue_saved`,
  `refresh_progress`, `can_continue`, `continuable_loop`).
- Edited `godot/scenes/intro.gd`: sets the real save path from the title.
- Added `godot/tests/test_a10_save.gd` (122 checks initially, later 132).

## Run 0 — baseline (main session, 2026-12-19)

**Files added:**
- `scripts/run-all-tests.sh`: runs every documented check through `scripts/run-test.sh`, with `HOME` set to
  `../scratch-home`. Picks up any `godot/tests/test_a10_*.gd` and `godot/tests/audit_*.gd` automatically.
- `HANDOFF.md`, `prompts/a10/run-{1..4}-*.txt`, `prompts/walker/zelda-gdd.md`.

**Baseline result** (`logs/a10-baseline/SUMMARY.txt`): 34 runs, overall PASS. The error-grep hits (excluding
starter logs) were 0.
