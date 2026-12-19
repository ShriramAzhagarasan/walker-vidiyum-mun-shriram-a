extends "res://tests/harness.gd"
## A10 Part H run 3 regression test (CHANGE-BRIEF §1 decision 4, Part F prediction 1).
## Pins the audit finding: a continue-from-save night produces the same GOAP state as a straight
## playthrough, at 8 PM, midnight, the line after 1:40, and dawn. If this equality ever breaks,
## this test catches it. The audit script `audit_goap_continue.gd` prints the full table.
## Frame counts only (test_hold_clock); uses an injected save path under user://a10_test/; the real
## save file is never touched (default empty path keeps the store inert).

const Store := preload("res://logic/progress_store.gd")
const ROOT := "user://a10_test/test_a10_goap_continue"
const PATH := "user://a10_test/test_a10_goap_continue/progress.json"

var events: Array[String] = []
var _recording := false

func run() -> bool:
	ls.test_hold_clock = true
	_wipe()
	DirAccess.make_dir_recursive_absolute(ROOT)
	_connect_hooks()

	var straight := await _play_straight()
	var cont := await _play_continue()

	# --- 8 PM: loop 2 just started, Advay fully reset --------------------------------------
	_compare_snaps("8 PM", straight[0], cont[0])
	# --- midnight: Advay planned, drive_off goal, same plan --------------------------------
	_compare_snaps("midnight", straight[1], cont[1])
	# --- line after 1:40: refused, replanned to save_face [SulkOnDeck] ---------------------
	_compare_snaps("1:40", straight[2], cont[2])
	# --- dawn: safe_dawn, completed true ---------------------------------------------------
	_compare_snaps("dawn", straight[3], cont[3])

	# --- signal order ----------------------------------------------------------------------
	check("loop-2 signal order straight==continue", straight[4] == cont[4],
		"straight=%s continue=%s" % [str(straight[4]), str(cont[4])])

	# --- no event fires twice in either run ------------------------------------------------
	for label in [["straight", straight[4]], ["continue", cont[4]]]:
		var name: String = label[0]
		var ev: Array = label[1]
		var seen := {}
		var dupes := false
		for e in ev:
			if seen.get(e, false):
				dupes = true
				break
			seen[e] = true
		check("%s: loop-2 signals are unique (no event fires twice)" % name, not dupes, ev)

	# --- the real save file is never touched (Part B) --------------------------------------
	check("real progress.json never created by this suite",
		not FileAccess.file_exists("user://progress.json"),
		FileAccess.file_exists("user://progress.json"))

	# --- CHANGE-BRIEF Revision 2: a save written during the ask must round-trip the note ----
	await _notes_keys_with_mani_round_trip()

	_cleanup()
	return true

# --- play scenarios ----------------------------------------------------------------------

## (a) straight: loop 1 to crash, loop 2 with the ask, through dawn, in one process, no disk I/O.
func _play_straight() -> Array:
	_reset_state("")                             # inert store: no I/O for the straight run
	ls.test_setup(1, {})
	ls.test_advance_to(ls.OVERHEAR_START + 2)
	ls.finish_overhearing()
	ls.test_advance_to(ls.ADVAY_TIME)
	ls.test_advance_to(ls.DAWN_TIME)             # phase -> CRASH
	ls.start_loop(ls.loop_index + 1)             # bridge to loop 2
	return await _play_loop_2()

## (b) continue: write loop 1's save hooks to disk, relaunch (reset state), continue_saved(), loop 2.
func _play_continue() -> Array:
	_reset_state(PATH)
	ls.test_setup(1, {})
	ls.test_advance_to(ls.OVERHEAR_START + 2)
	ls.finish_overhearing()
	ls.test_advance_to(ls.ADVAY_TIME)
	ls.test_advance_to(ls.DAWN_TIME)
	ls.start_loop(ls.loop_index + 1)             # saves {loop:2, ...} to disk
	_reset_state(PATH)                           # simulate a relaunch
	var ok: bool = ls.continue_saved()
	check("continue_saved() returned true", ok, ls.progress.last_status)
	return await _play_loop_2()

func _play_loop_2() -> Array:
	events.clear()
	_recording = true
	var snaps: Array = []
	snaps.append(_snap())                         # 8 PM
	ls.test_advance_to(24 * 60)
	snaps.append(_snap())                         # midnight
	ls.test_advance_to(25 * 60 + 30)
	ls.ask_about_selvam()
	ls.test_advance_to(ls.ADVAY_TIME)
	snaps.append(_snap())                         # 1:40
	ls.test_advance_to(ls.DAWN_TIME)
	snaps.append(_snap())                         # dawn
	_recording = false
	snaps.append(events.duplicate())              # index 4: event list
	return snaps

# --- Revision 2 regression: continue after the ask keeps the KEYS_WITH_MANI phone note ------

func _notes_keys_with_mani_round_trip() -> void:
	# CHANGE-BRIEF Revision 2: the save hook that fires inside ask_about_selvam() must persist
	# KEYS_WITH_MANI, so a player who continues after the ask (or after the safe dawn) still has
	# Hari's "keys with Mani" note.
	_wipe()
	_reset_state(PATH)
	ls.test_setup(2, {"KNOW_SELVAM": true, "KNOW_KEYS": true})
	ls.test_advance_to(25 * 60 + 30)
	var asked: bool = ls.ask_about_selvam()
	check("rev2: ask_about_selvam succeeded", asked, asked)
	check("rev2: in-memory notes include KEYS_WITH_MANI after the ask",
		ls.notes.has("KEYS_WITH_MANI"), ls.notes)
	_reset_state(PATH)
	var ok: bool = ls.continue_saved()
	check("rev2: continue_saved ok after the save-at-ask", ok, ls.progress.last_status)
	check("rev2: reloaded notes include KEYS_WITH_MANI",
		ls.notes.has("KEYS_WITH_MANI"), ls.notes)
	_wipe()

# --- helpers -----------------------------------------------------------------------------

func _snap() -> Dictionary:
	var ai: RefCounted = ls.advay_ai
	return {
		"loop_index": ls.loop_index,
		"clock": int(ls.clock_minutes),
		"phase": ls.phase,
		"keys_holder": ls.keys_holder,
		"flags": ls.flags.duplicate(),
		"knowledge": ls.knowledge.duplicate(),
		"notes": ls.notes.duplicate(),
		"completed": ls.completed,
		"beliefs": ai.beliefs.duplicate(),
		"goal_id": ai.goal_id(),
		"plan_names": ai.plan_names(),
		"plan_cost": ai.plan_cost(),
		"step": ai.step,
		"departure_committed": ai.departure_committed,
		"replans": ai.replans,
		"last_replan_reason": ai.last_replan_reason,
	}

func _compare_snaps(label: String, a: Dictionary, b: Dictionary) -> void:
	for field in ["loop_index", "clock", "phase", "keys_holder", "flags", "knowledge", "notes",
			"completed", "beliefs", "goal_id", "plan_names", "plan_cost", "step",
			"departure_committed", "replans", "last_replan_reason"]:
		check("%s: %s equal in straight and continue" % [label, field],
			str(a.get(field)) == str(b.get(field)),
			"straight=%s | continue=%s" % [str(a.get(field)), str(b.get(field))])

func _reset_state(path: String) -> void:
	ls.running = false
	ls.loop_index = 1
	ls.clock_minutes = float(ls.NIGHT_START)
	ls.phase = ls.Phase.NIGHT
	ls.keys_holder = "car"
	ls.completed = false
	ls.talking = false
	ls.fast_forward = false
	ls.flags = {"KEYS_SAFE": false, "ADVAY_PLANNED": false, "ADVAY_DONE": false, "FIRE_GLOW_DONE": false, "DAWN_DONE": false}
	ls.knowledge = {"KNOW_SELVAM": false, "KNOW_KEYS": false}
	ls.notes = [] as Array[String]
	ls.advay_ai.reset()
	ls.progress = Store.new()
	ls.progress.path = path
	if path.is_empty():
		return
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	ls.refresh_progress()

func _connect_hooks() -> void:
	ls.loop_started.connect(func(i: int) -> void:
		if _recording: events.append("loop_started %d" % i))
	ls.phone_buzz.connect(func() -> void:
		if _recording: events.append("phone_buzz"))
	ls.clue_saved.connect(func(id: String) -> void:
		if _recording: events.append("clue_saved %s" % id))
	ls.keys_exchanged.connect(func(f: String, t: String) -> void:
		if _recording: events.append("keys_exchanged %s->%s" % [f, t]))
	ls.advay_arrived.connect(func(took: bool) -> void:
		if _recording: events.append("advay_arrived %s" % took))
	ls.safe_dawn.connect(func() -> void:
		if _recording: events.append("safe_dawn"))
	ls.dawn_crash.connect(func() -> void:
		if _recording: events.append("dawn_crash"))

func _wipe() -> void:
	for sibling in ["progress.json", "progress.json.tmp", "progress.corrupt.json"]:
		var p := ROOT.path_join(sibling)
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)

func _cleanup() -> void:
	_wipe()
	if DirAccess.dir_exists_absolute(ROOT):
		DirAccess.remove_absolute(ROOT)
