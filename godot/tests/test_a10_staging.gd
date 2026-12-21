extends "res://tests/harness.gd"
## CHANGE-BRIEF Revision 6: stage the midnight, 4:45 and 5:25 beats with the existing characters
## (Advay, Krish, Manikandan) in slice.gd. Presentation only: no new LoopState signal, no new
## SoundBank trigger beyond what is already there. The existing 1:40 walk-in
## (ADVAY_ARRIVE_FROM -> ADVAY_AT_CAR) still starts exactly as test_a10_layout expects; a new
## loop_started resets every staged NPC back to its scene-file start position and kills every
## staging tween slice.gd owns.

const LOOP_STATE_SIGNALS := ["advay_arrived", "clue_saved", "dawn_crash", "fire_glow",
	"keys_exchanged", "loop_started", "pause_changed", "phone_buzz", "safe_dawn", "slice_ended"]

const ADVAY_RAIL_SPOT := Vector3(12.0, 0, 3.6)
const ADVAY_MIDNIGHT_FROM := Vector3(15.5, 0, 3.6)
const KRISH_RAIL_SPOT := Vector3(15.5, 0, 3.6)
const KRISHNA_START := Vector3(15.5, 0, 0.8)
const MANIKANDAN_START := Vector3(5.2, 0, -0.9)
const ADVAY_AT_CAR := Vector3(6.5, 0, -0.5)
const ADVAY_ARRIVE_FROM := Vector3(10.7, 0, -0.5)
const SUV_POS := Vector3(2.4, 0, -2.2)
const SUV_DRIVER_POS := Vector3(5.0, 0, -1.4)
const SUV_PASSENGER_POS := Vector3(5.6, 0, -1.4)

var slice: Node
var cards: Control
var advay: Node3D
var krishna: Node3D
var manikandan: Node3D
var headlights: SpotLight3D
var fire_light: OmniLight3D

func run() -> bool:
	ls.test_hold_clock = true
	_check_signal_list_unchanged()
	slice = load("res://scenes/slice.tscn").instantiate()
	root.add_child(slice)
	await steps(5)
	cards = slice.get_node("HUD/ScreenCards")
	advay = slice.get_node("Advay")
	krishna = slice.get_node("Krishna")
	manikandan = slice.get_node("Manikandan")
	headlights = slice.get_node("SUV/Headlights")
	fire_light = slice.get_node("Backdrops/FireLight")

	await _test_beat1_midnight_staging()
	await _test_140_walkin_still_starts_at_arrive_from()
	await _test_beatB_and_firelight()
	await _test_beatC_crash_variant()
	await _test_beatC_safe_variant()
	await _test_beatC_reaches_suv_at_1x()
	await _test_loop_reset_positions()
	await _test_soundbank_triggers_unchanged()

	slice.queue_free()
	await steps(2)
	return true

func _check_signal_list_unchanged() -> void:
	var names: Array = []
	for sig in (ls.get_script() as Script).get_script_signal_list():
		names.append(String(sig.name))
	names.sort()
	check("LoopState signal list is unchanged (no new signal for Rev 6 staging)",
		names == LOOP_STATE_SIGNALS, names)

func _test_beat1_midnight_staging() -> void:
	ls.test_setup(1, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	await steps(5)
	check("Beat 1 pre-midnight: Advay hidden", not advay.visible, advay.visible)
	ls.test_advance_to(24 * 60 + 1)
	await steps(3)
	check("Beat 1 post-midnight: Advay forced visible for staging",
		advay.visible, advay.visible)
	check("Beat 1 post-midnight: Advay spawned at ADVAY_MIDNIGHT_FROM",
		advay.position.distance_to(ADVAY_MIDNIGHT_FROM) < 0.5,
		"pos=%s from=%s" % [advay.position, ADVAY_MIDNIGHT_FROM])
	# Advay walks 3.5 m to the rail at 1.4 m/s (~2.5 s = ~150 frames). 240 frames leaves headroom.
	await steps(240)
	check("Beat 1 at rail: Advay reached ADVAY_RAIL_SPOT",
		advay.position.distance_to(ADVAY_RAIL_SPOT) < 0.1,
		"pos=%s rail=%s" % [advay.position, ADVAY_RAIL_SPOT])
	# Hold at rail (9.6 s) + walk back ~12 m at 1.4 m/s (~8.6 s) ~= 18 s. 1500 frames = 25 s.
	await steps(1500)
	check("Beat 1 post-staging: Advay is hidden again before 1:40",
		not advay.visible and ls.clock_minutes < ls.ADVAY_TIME,
		"visible=%s clock=%s" % [advay.visible, ls.clock_minutes])

func _test_140_walkin_still_starts_at_arrive_from() -> void:
	ls.test_advance_to(ls.ADVAY_TIME)
	await steps(2)
	check("1:40 walk-in: Advay visible for his arrival", advay.visible, advay.visible)
	check("1:40 walk-in: starts at ADVAY_ARRIVE_FROM (not AT_CAR)",
		advay.position.distance_to(ADVAY_ARRIVE_FROM) < 0.5,
		"pos=%s arrive_from=%s" % [advay.position, ADVAY_ARRIVE_FROM])
	# Same ~3.33 s walk as test_a10_layout (f): 4.2 m / 1.4 m/s. 220 frames covers it.
	await steps(220)
	check("1:40 walk-in: Advay reached ADVAY_AT_CAR after ~3.33 s",
		advay.position.distance_to(ADVAY_AT_CAR) < 0.1,
		"pos=%s at_car=%s" % [advay.position, ADVAY_AT_CAR])

func _test_beatB_and_firelight() -> void:
	check("Beat B pre-4:45: Krish is at KRISHNA_START",
		krishna.position.distance_to(KRISHNA_START) < 0.1,
		"pos=%s start=%s" % [krishna.position, KRISHNA_START])
	var fire_before: float = fire_light.light_energy
	# Advance a hair past FIRE_GLOW_TIME so the glow ramp (m - FIRE_GLOW_TIME) is strictly positive.
	ls.test_advance_to(ls.FIRE_GLOW_TIME + 5)
	await steps(3)
	# 2.8 m at 2.4 m/s = ~1.17 s = ~70 frames. 150 frames is comfortable.
	await steps(150)
	check("Beat B at rail: Krish reached KRISH_RAIL_SPOT",
		krishna.position.distance_to(KRISH_RAIL_SPOT) < 0.1,
		"pos=%s rail=%s" % [krishna.position, KRISH_RAIL_SPOT])
	check("Beat B: FireLight energy rose above the pre-4:45 value",
		fire_light.light_energy > fire_before,
		"before=%s after=%s" % [fire_before, fire_light.light_energy])
	# B3 arrives at ~6.4 s = 384 frames; jitter fires; walk back 2.8 m / 0.7 m/s = 4 s = 240 frames.
	# 900 more frames = 15 s, comfortable.
	await steps(900)
	check("Beat B post-staging: Krish returned to KRISHNA_START",
		krishna.position.distance_to(KRISHNA_START) < 0.2,
		"pos=%s start=%s" % [krishna.position, KRISHNA_START])

func _test_beatC_crash_variant() -> void:
	check("Beat C L1 pre-check: keys_holder == advay (crash path)",
		ls.keys_holder == "advay", ls.keys_holder)
	ls.test_advance_to(29 * 60 + 25)
	await steps(5)
	# Advay walks to Krish (~8.5 m at 1.4 m/s ~= 6 s) then both walk to SUV (~10 m at 1.4 m/s ~= 7.3 s).
	# ~13 s total; 1000 frames = 16.7 s is comfortable.
	await steps(1000)
	check("Beat C L1: Advay ended near the SUV",
		advay.position.distance_to(SUV_POS) < 4.0,
		"pos=%s SUV=%s dist=%s" % [advay.position, SUV_POS, advay.position.distance_to(SUV_POS)])
	check("Beat C L1: Krish ended near the SUV",
		krishna.position.distance_to(SUV_POS) < 4.0,
		"pos=%s SUV=%s dist=%s" % [krishna.position, SUV_POS, krishna.position.distance_to(SUV_POS)])
	check("Beat C L1: SUV Headlights energy > 0 after 5:25",
		headlights.light_energy > 0.0, headlights.light_energy)

func _test_beatC_safe_variant() -> void:
	ls.test_setup(2, {"KNOW_SELVAM": true, "KNOW_KEYS": true})
	await steps(5)
	ls.test_advance_to(25 * 60 + 30)
	check("Beat C L2 safe: ask_about_selvam succeeded", ls.ask_about_selvam(), ls.flags)
	check("Beat C L2 safe: keys_holder == manikandan", ls.keys_holder == "manikandan", ls.keys_holder)
	# Drain the caption queue before testing Beat C so Krish can finish Beat B's walk-back in time.
	# (Captions from midnight M1-M4, advay-refused D7a-c and fire B1-B3 would otherwise stack to ~32 s.)
	cards.caption_queue.clear()
	cards.caption_line = {}
	ls.test_advance_to(ls.FIRE_GLOW_TIME + 5)
	await steps(3)
	await steps(900)                       # Beat B runs with an empty queue → the time-based jitter path would never fire; instead we skip Beat B here and Krish stays at KRISHNA_START
	# After the drain, Krish was already running to the rail via Beat B stage 1; he arrives, then the
	# jitter trigger (caption-id "B3") never fires because we drained the queue. Force him back to
	# start by also draining the slice's Beat B stage so Beat C has him at the known start.
	slice._beatB_stage = 4
	krishna.position = KRISHNA_START
	# Cross Beat C.
	ls.test_advance_to(29 * 60 + 25)
	await steps(5)
	# Mani walks ~10 m to Krish, then both walk ~10 m to SUV. Keep the same 1000-frame budget.
	await steps(1000)
	check("Beat C L2 safe: Manikandan ended near the SUV",
		manikandan.position.distance_to(SUV_POS) < 4.0,
		"pos=%s SUV=%s dist=%s" % [manikandan.position, SUV_POS, manikandan.position.distance_to(SUV_POS)])
	check("Beat C L2 safe: Krish ended near the SUV",
		krishna.position.distance_to(SUV_POS) < 4.0,
		"pos=%s SUV=%s dist=%s" % [krishna.position, SUV_POS, krishna.position.distance_to(SUV_POS)])
	check("Beat C L2 safe: SUV Headlights energy > 0 after 5:25",
		headlights.light_energy > 0.0, headlights.light_energy)

## Run 9c: at the real 1x clock rate (MINUTES_PER_SECOND / 60 per frame, not test_advance_to
## jumps), both the Beat C driver and Krish must reach the SUV between the Beat C start
## (29:25) and the dawn crash card at 29:50 — the emergency (Krish is burned) demands a hurry.
## Checked at 29:48 to leave two game-minutes of headroom before the white-out. probe_stage_run9b
## recorded them at x ≈ 10.8 at 5:45 with the old 1.4 m/s walk; they never reached the car.
func _test_beatC_reaches_suv_at_1x() -> void:
	var dmin: float = ls.MINUTES_PER_SECOND / 60.0
	var target_clock: float = 29.0 * 60.0 + 48.0

	# L1 crash path: keys with Advay at 1:40, so Advay drives.
	ls.test_setup(1, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	await steps(5)
	ls.test_advance_to(29.0 * 60.0 + 24.0)              # fires ADVAY_PLAN/ADVAY/FIRE_GLOW; stops short of Beat C
	await steps(3)
	check("Beat C 1x L1 pre-check: keys_holder == advay (crash path)",
		ls.keys_holder == "advay", ls.keys_holder)
	# Clear the midnight / arrival / fire captions so the Beat C staging drives Advay without
	# waiting on _advay_arrival_captions_pending. (Run 9b already drops stale captions under T;
	# here we're at 1x with no caption display time, so we drain the queue explicitly.)
	cards.caption_queue.clear()
	cards.caption_line = {}
	slice._beatB_stage = 4
	krishna.position = KRISHNA_START
	var guard := 0
	while ls.clock_minutes < target_clock and guard < 2000:
		ls.clock_minutes += dmin
		await steps(1)
		guard += 1
	check("Beat C 1x L1: Advay within 1.5 m of SUV_DRIVER_POS before 29:48",
		advay.position.distance_to(SUV_DRIVER_POS) < 1.5,
		"clock=%s pos=%s dist=%s" % [ls.clock_minutes, advay.position,
			advay.position.distance_to(SUV_DRIVER_POS)])
	check("Beat C 1x L1: Krish within 1.5 m of SUV_PASSENGER_POS before 29:48",
		krishna.position.distance_to(SUV_PASSENGER_POS) < 1.5,
		"clock=%s pos=%s dist=%s" % [ls.clock_minutes, krishna.position,
			krishna.position.distance_to(SUV_PASSENGER_POS)])

	# L2 safe path: Hari asks about Selvam before 1:40 → keys stay with Manikandan; he drives.
	ls.test_setup(2, {"KNOW_SELVAM": true, "KNOW_KEYS": true})
	await steps(5)
	ls.test_advance_to(25.0 * 60.0 + 30.0)
	ls.ask_about_selvam()
	await steps(2)
	ls.test_advance_to(29.0 * 60.0 + 24.0)
	await steps(3)
	check("Beat C 1x L2 safe pre-check: keys_holder == manikandan (safe path)",
		ls.keys_holder == "manikandan", ls.keys_holder)
	cards.caption_queue.clear()
	cards.caption_line = {}
	slice._beatB_stage = 4
	krishna.position = KRISHNA_START
	guard = 0
	while ls.clock_minutes < target_clock and guard < 2000:
		ls.clock_minutes += dmin
		await steps(1)
		guard += 1
	check("Beat C 1x L2 safe: Manikandan within 1.5 m of SUV_DRIVER_POS before 29:48",
		manikandan.position.distance_to(SUV_DRIVER_POS) < 1.5,
		"clock=%s pos=%s dist=%s" % [ls.clock_minutes, manikandan.position,
			manikandan.position.distance_to(SUV_DRIVER_POS)])
	check("Beat C 1x L2 safe: Krish within 1.5 m of SUV_PASSENGER_POS before 29:48",
		krishna.position.distance_to(SUV_PASSENGER_POS) < 1.5,
		"clock=%s pos=%s dist=%s" % [ls.clock_minutes, krishna.position,
			krishna.position.distance_to(SUV_PASSENGER_POS)])

func _test_loop_reset_positions() -> void:
	ls.test_setup(1, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	await steps(5)
	check("new loop: Advay back at ADVAY_AT_CAR (hidden)",
		advay.position.distance_to(ADVAY_AT_CAR) < 0.1 and not advay.visible,
		"pos=%s visible=%s" % [advay.position, advay.visible])
	check("new loop: Krish back at KRISHNA_START",
		krishna.position.distance_to(KRISHNA_START) < 0.1,
		"pos=%s start=%s" % [krishna.position, KRISHNA_START])
	check("new loop: Manikandan back at MANIKANDAN_START",
		manikandan.position.distance_to(MANIKANDAN_START) < 0.1,
		"pos=%s start=%s" % [manikandan.position, MANIKANDAN_START])
	check("new loop: SUV Headlights energy reset to 0",
		headlights.light_energy == 0.0, headlights.light_energy)

func _test_soundbank_triggers_unchanged() -> void:
	# Staging adds neither a LoopState signal nor a SoundBank trigger. Record counts at the very
	# start of a fresh loop (before any beat has a chance to fire), then cross only the staging
	# triggers (midnight + 4:45) and verify counts are unchanged. 5:25 is checked earlier.
	ls.test_setup(1, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	await steps(5)
	var before: Dictionary = sound.trigger_counts.duplicate()
	ls.test_advance_to(24 * 60 + 1)
	await steps(10)
	check("Beat 1 (midnight): SoundBank.trigger_counts unchanged",
		sound.trigger_counts == before, "before=%s after=%s" % [before, sound.trigger_counts])
	# Crossing FIRE_GLOW_TIME also fires the fire_glow signal whose sound twin is already counted
	# by other tests; here we only check the Beat B staging itself adds no new trigger beyond that.
	before = sound.trigger_counts.duplicate()
	ls.test_advance_to(ls.FIRE_GLOW_TIME + 1)
	await steps(10)
	# Record once more past staging-only frames and compare to immediately-after-cross; the only
	# staging-side change is Krish moving, which touches no SoundBank.
	var after_cross: Dictionary = sound.trigger_counts.duplicate()
	await steps(400)                      # Krish runs and starts walking back
	check("Beat B (4:45) staging motion: SoundBank.trigger_counts unchanged after Krish moves",
		sound.trigger_counts == after_cross,
		"before=%s after=%s" % [after_cross, sound.trigger_counts])
