extends SceneTree
## A10 Part H run 3 audit (CHANGE-BRIEF §1 decision 4, Part F prediction 1).
## Evidence table, not a pass/fail test: when a night starts from saved loop progress (Continue)
## instead of a fresh launch, do Advay's beliefs, plan, goal, step, departure_committed, the keys
## and the dawn outcome match what a player who played straight through would get?
##
## Four scenarios:
##   (a) straight: loop 1 to crash, loop 2 with the ask, through dawn, in one process.
##   (b) continue: save written across loop 1, fresh LoopState state, continue_saved(), then loop 2.
##   (c) continue: saved file says loop 2 but knowledge is missing KNOW_KEYS.
##   (d) continue in the middle of a session that already planned (quit-to-title then continue).
## Compares (a) and (b) at 8 PM, midnight, the line after 1:40, and dawn.
## Uses an injected save path under user://a10_test/; never the real one.
## Driven through the real LoopState timeline: test_setup, test_advance_to, finish_overhearing,
## ask_about_selvam, start_loop, continue_saved — never touches advay_ai internals directly.

const Store := preload("res://logic/progress_store.gd")
const ROOT := "user://a10_test/audit_goap_continue"
const PATH_B := "user://a10_test/audit_goap_continue/b_progress.json"
const PATH_C := "user://a10_test/audit_goap_continue/c_progress.json"
const PATH_D := "user://a10_test/audit_goap_continue/d_progress.json"
const PATH_E := "user://a10_test/audit_goap_continue/e_progress.json"
const MOMENTS := ["8 PM (loop 2 start)", "midnight (after Advay planned)", "line after 1:40", "dawn"]

var ls: Node
var story: Node
var _events: Array[String] = []
var _recording := false
var mismatches := 0

func _initialize() -> void:
	call_deferred("_run_audit")

func _run_audit() -> void:
	await process_frame
	ls = root.get_node_or_null("LoopState")
	story = root.get_node_or_null("Story")
	if ls == null or story == null:
		push_error("audit: missing LoopState/Story autoloads")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ROOT)
	_cleanup_files()
	_connect_event_hooks()
	ls.test_hold_clock = true

	print("=== audit_goap_continue: GOAP state, straight vs continue (CHANGE-BRIEF §1 decision 4) ===")
	print("Save paths under %s/; real user://progress.json never touched." % ROOT)
	print("")

	var straight := await _play_straight()
	var cont_b := await _play_continue_b()
	var cont_c := await _play_continue_c()
	var cont_d := await _play_continue_d()
	var cont_e := await _play_continue_e()

	# --- straight vs continue(b) full table ---------------------------------------------------
	print("--- straight vs continue(b): per-field comparison at 4 moments -----------------------")
	print("")
	for i in range(MOMENTS.size()):
		print("[%s]" % MOMENTS[i])
		var a: Dictionary = straight.snaps[i]
		var b: Dictionary = cont_b.snaps[i]
		for field in ["loop_index", "clock", "phase_name", "keys_holder", "flags", "knowledge",
				"notes", "completed", "beliefs", "goal_id", "plan_names", "plan_cost", "step",
				"departure_committed", "replans", "last_replan_reason", "f9_text"]:
			_print_row(field, a.get(field), b.get(field))
		print("")

	# --- event-order comparison ---------------------------------------------------------------
	print("--- loop-2 signal order (expect identical lists, no duplicates) ----------------------")
	print("  straight: %s" % str(straight.events))
	print("  continue: %s" % str(cont_b.events))
	_print_row("loop-2 signal list straight==continue", straight.events, cont_b.events)
	print("")

	# --- scenario (c): missing clue ----------------------------------------------------------
	print("--- (c) continue from saved loop 2 with KNOW_KEYS missing ----------------------------")
	print("    ask_about_selvam() requires both clues; expected return false.")
	for i in range(MOMENTS.size()):
		var c: Dictionary = cont_c.snaps[i]
		print("  [%s] loop=%d clock=%d phase=%s keys=%s goal=%s plan=%s dep=%s" % [MOMENTS[i],
			c.loop_index, c.clock, c.phase_name, c.keys_holder, c.goal_id, str(c.plan_names), c.departure_committed])
	print("  (c) ask_about_selvam() return = %s" % cont_c.ask_return)
	print("  (c) signals during loop 2: %s" % str(cont_c.events))
	print("")

	# --- scenario (d): quit-to-title mid-session, then continue ------------------------------
	print("--- (d) past-midnight quit-to-title, then continue -----------------------------------")
	print("    before quit: Advay had planned at midnight; after continue, state must match a fresh continue.")
	for i in range(MOMENTS.size()):
		var d: Dictionary = cont_d.snaps[i]
		print("  [%s] loop=%d clock=%d phase=%s keys=%s goal=%s plan=%s dep=%s" % [MOMENTS[i],
			d.loop_index, d.clock, d.phase_name, d.keys_holder, d.goal_id, str(d.plan_names), d.departure_committed])
	print("  (d) signals during loop 2 after continue: %s" % str(cont_d.events))
	var d_match := _scenarios_equal(cont_b.snaps, cont_d.snaps)
	_print_row("(d) state matches fresh continue(b)", d_match, true)
	print("")

	# --- scenario (e): save during loop 2 (after the ask) must survive a reload ---------------
	# Reload the file that the game wrote after ask_about_selvam(), and compare the resulting
	# `notes` to the in-memory notes the straight run had at the same moment (8 PM of loop 2
	# after the ask has already fired). The store's _notes_array filter is the only difference.
	print("--- (e) save written during loop 2 (after the ask) round-trips notes --------------")
	print("    straight loop-2 notes after the ask: %s" % str(cont_e.straight_notes_after_ask))
	print("    file on disk after the ask:          %s" % cont_e.file_contents_after_ask)
	print("    continue_saved status after reload:  %s" % cont_e.continue_status)
	print("    in-memory notes after continue:      %s" % str(cont_e.notes_after_continue))
	_print_row("(e) notes after reload match straight notes", cont_e.notes_after_continue, cont_e.straight_notes_after_ask)
	print("")

	_cleanup_files()
	print("RESULT: audit_goap_continue.gd: %d mismatches across straight-vs-continue(b)/(e)" % mismatches)
	quit(0)

# --- play scenarios ----------------------------------------------------------------------

## Straight run: fresh loop 1, overhear Selvam, Advay takes keys, crash,
## manually step to loop 2 (skipping the 4-second crash-reset wait), ask about Selvam, safe dawn.
func _play_straight() -> Dictionary:
	_reset_state("")
	ls.test_setup(1, {})
	ls.test_advance_to(ls.OVERHEAR_START + 2)
	ls.finish_overhearing()
	ls.test_advance_to(ls.ADVAY_TIME)
	ls.test_advance_to(ls.DAWN_TIME)              # phase -> CRASH
	ls.start_loop(ls.loop_index + 1)              # bridge to loop 2 (no 4-s real-time wait)
	return await _play_loop_2(true, false)

## Continue run (b): drive loop 1 to disk through the real save hooks, relaunch, continue_saved().
func _play_continue_b() -> Dictionary:
	_reset_state(PATH_B)
	_wipe_at(PATH_B)
	ls.test_setup(1, {})
	ls.test_advance_to(ls.OVERHEAR_START + 2)
	ls.finish_overhearing()
	ls.test_advance_to(ls.ADVAY_TIME)             # _learn("KNOW_KEYS") -> save fires
	ls.test_advance_to(ls.DAWN_TIME)
	ls.start_loop(ls.loop_index + 1)              # saves {loop:2, both, completed:false} to disk
	var saved_contents := FileAccess.get_file_as_string(PATH_B)
	print("--- (b) save file after loop-1 crash transition: %s ---" % saved_contents)
	_reset_state(PATH_B)
	var ok: bool = ls.continue_saved()
	if not ok:
		push_error("audit (b): continue_saved returned false; status=%s" % ls.progress.last_status)
	return await _play_loop_2(true, false)

## (c) Saved file says loop 2 but knowledge is missing KNOW_KEYS. ask_about_selvam() should refuse
## (needs both clues); Advay takes keys at 1:40; dawn crashes.
func _play_continue_c() -> Dictionary:
	_reset_state(PATH_C)
	_wipe_at(PATH_C)
	_write_at(PATH_C, JSON.stringify({
		"version": 1, "loop": 2,
		"knowledge": {"KNOW_SELVAM": true, "KNOW_KEYS": false},
		"notes": ["KNOW_SELVAM"], "completed": false
	}))
	var ok: bool = ls.continue_saved()
	if not ok:
		push_error("audit (c): continue_saved returned false; status=%s" % ls.progress.last_status)
	return await _play_loop_2(true, true)

## (d) Past-midnight quit-to-title, then continue. Play loop 2 past midnight (Advay planned),
## then simulate pause-menu Quit to title (running=false, state kept), then press Continue.
func _play_continue_d() -> Dictionary:
	_reset_state(PATH_D)
	_wipe_at(PATH_D)
	_write_at(PATH_D, JSON.stringify({
		"version": 1, "loop": 2,
		"knowledge": {"KNOW_SELVAM": true, "KNOW_KEYS": true},
		"notes": ["KNOW_SELVAM", "KNOW_KEYS"], "completed": false
	}))
	var ok1: bool = ls.continue_saved()
	if not ok1:
		push_error("audit (d): continue_saved(1) returned false; status=%s" % ls.progress.last_status)
	ls.test_advance_to(25 * 60)                    # 1:00 AM: Advay has planned at midnight
	# Simulate pause_menu Quit to title: pause cleared, running=false, title would call refresh.
	ls.set_paused(false)
	ls.running = false
	paused = false
	var ok2: bool = ls.continue_saved()
	if not ok2:
		push_error("audit (d): continue_saved(2) returned false; status=%s" % ls.progress.last_status)
	return await _play_loop_2(true, false)

## (e) Save written during loop 2 after ask_about_selvam() must round-trip `notes` across a reload
## (CHANGE-BRIEF Revision 2). Straight run: play loop 1 through to crash then loop 2 to the ask;
## capture the in-memory notes. Continue: reload the file the game wrote and compare.
func _play_continue_e() -> Dictionary:
	_reset_state("")
	ls.test_setup(1, {})
	ls.test_advance_to(ls.OVERHEAR_START + 2)
	ls.finish_overhearing()
	ls.test_advance_to(ls.ADVAY_TIME)
	ls.test_advance_to(ls.DAWN_TIME)
	ls.start_loop(ls.loop_index + 1)                 # straight: bridge to loop 2, no disk
	ls.test_advance_to(25 * 60 + 30)
	ls.ask_about_selvam()
	var straight_notes: Array = ls.notes.duplicate()

	_reset_state(PATH_E)
	_wipe_at(PATH_E)
	ls.test_setup(1, {})                             # all save hooks go to disk from here
	ls.test_advance_to(ls.OVERHEAR_START + 2)
	ls.finish_overhearing()
	ls.test_advance_to(ls.ADVAY_TIME)
	ls.test_advance_to(ls.DAWN_TIME)
	ls.start_loop(ls.loop_index + 1)
	ls.test_advance_to(25 * 60 + 30)
	ls.ask_about_selvam()                            # writes the save that scenario (e) reads
	var file_contents := FileAccess.get_file_as_string(PATH_E)
	_reset_state(PATH_E)
	var ok: bool = ls.continue_saved()
	return {
		"straight_notes_after_ask": straight_notes,
		"file_contents_after_ask": file_contents,
		"continue_status": ls.progress.last_status if ok else "failed:" + ls.progress.last_status,
		"notes_after_continue": ls.notes.duplicate(),
	}

## Play loop 2 from the current 8 PM state, taking snapshots at the 4 moments. If `ask` is true,
## Hari asks about Selvam before 1:40; otherwise no ask. Records every signal while active.
func _play_loop_2(ask: bool, record_ask_return: bool) -> Dictionary:
	_events.clear()
	_recording = true
	var snaps: Array = []
	snaps.append(_snap())                           # 8 PM, loop 2 start
	ls.test_advance_to(24 * 60)
	snaps.append(_snap())                           # midnight, after Advay planned
	ls.test_advance_to(25 * 60 + 30)
	var ask_return: Variant = null
	if ask:
		ask_return = ls.ask_about_selvam()
	ls.test_advance_to(ls.ADVAY_TIME)
	snaps.append(_snap())                           # line after 1:40
	ls.test_advance_to(ls.DAWN_TIME)
	snaps.append(_snap())                           # dawn
	_recording = false
	return {"snaps": snaps, "events": _events.duplicate(), "ask_return": ask_return}

# --- helpers -----------------------------------------------------------------------------

func _snap() -> Dictionary:
	var ai: RefCounted = ls.advay_ai
	return {
		"loop_index": ls.loop_index,
		"clock": int(ls.clock_minutes),
		"phase_name": _phase_name(ls.phase),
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
		"f9_text": ai.debug_text(),
	}

## Reset LoopState/Advay to a just-launched baseline, with the given save path (empty = no I/O).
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

func _print_row(label: String, a: Variant, b: Variant) -> void:
	var same: bool = _equal(a, b)
	if not same:
		mismatches += 1
	print("  %-32s %s | %-60s | %-60s" % [label, "==" if same else "!=", _short(str(a)), _short(str(b))])

func _short(s: String) -> String:
	return s if s.length() <= 120 else s.substr(0, 117) + "..."

func _equal(a: Variant, b: Variant) -> bool:
	return str(a) == str(b)

func _phase_name(p: int) -> String:
	match p:
		0: return "NIGHT"
		1: return "CRASH"
		2: return "SAFE_DAWN"
		3: return "ENDED"
		_: return str(p)

func _scenarios_equal(ref: Array, got: Array) -> bool:
	if ref.size() != got.size():
		return false
	for i in range(ref.size()):
		if not _equal(ref[i], got[i]):
			return false
	return true

# --- disk + event helpers ----------------------------------------------------------------

func _write_at(path: String, content: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(content)
	f.close()

func _wipe_at(path: String) -> void:
	for sibling in ["progress.json", "progress.json.tmp", "progress.corrupt.json", path.get_file()]:
		var p := path.get_base_dir().path_join(sibling)
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)

func _cleanup_files() -> void:
	for p in [PATH_B, PATH_C, PATH_D, PATH_E]:
		_wipe_at(p)
	if DirAccess.dir_exists_absolute(ROOT):
		DirAccess.remove_absolute(ROOT)

func _connect_event_hooks() -> void:
	ls.loop_started.connect(func(i: int) -> void:
		if _recording: _events.append("loop_started %d" % i))
	ls.phone_buzz.connect(func() -> void:
		if _recording: _events.append("phone_buzz"))
	ls.clue_saved.connect(func(id: String) -> void:
		if _recording: _events.append("clue_saved %s" % id))
	ls.keys_exchanged.connect(func(f: String, t: String) -> void:
		if _recording: _events.append("keys_exchanged %s->%s" % [f, t]))
	ls.advay_arrived.connect(func(took: bool) -> void:
		if _recording: _events.append("advay_arrived %s" % took))
	ls.safe_dawn.connect(func() -> void:
		if _recording: _events.append("safe_dawn"))
	ls.dawn_crash.connect(func() -> void:
		if _recording: _events.append("dawn_crash"))
