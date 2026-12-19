extends "res://tests/harness.gd"
## A10 Part C: the progress_store rules and LoopState's title-screen API.
## Frame counts only; each sub-test uses its own path under user://a10_test/ and removes it at the end.
## Read only the observable state Part B names: the file's bytes, the store's status, and
## LoopState.loop_index / knowledge / notes.

const Store := preload("res://logic/progress_store.gd")
const ROOT := "user://a10_test"
const SAFE_DATA := {
	"loop": 2,
	"knowledge": {"KNOW_SELVAM": true, "KNOW_KEYS": true},
	"notes": ["KNOW_SELVAM", "KNOW_KEYS"],
	"completed": false,
}

func _sub(name: String) -> String:
	var dir := ROOT.path_join(name)
	DirAccess.make_dir_recursive_absolute(dir)
	return dir.path_join("progress.json")

func _wipe(path: String) -> void:
	for sibling in ["progress.json", "progress.json.tmp", "progress.corrupt.json"]:
		var p := path.get_base_dir().path_join(sibling)
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)

func _write(path: String, content: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(content)
	f.close()

func _fresh(path: String) -> Object:
	var s: Object = Store.new()
	s.path = path
	return s

func run() -> bool:
	ls.test_hold_clock = true
	DirAccess.make_dir_recursive_absolute(ROOT)

	await _round_trip()
	await _missing()
	await _corrupt_variants()
	await _corrupt_rename_before_next_save()
	await _newer_locks_saves()
	await _unwritable_bad_parent()
	await _no_tmp_left_after_good_save()
	await _failed_write_leaves_old_intact()
	await _loopstate_continue_api()
	await _save_hooks_write_on_events()
	await _empty_default_path_writes_nothing()
	await _notes_keys_with_mani_round_trip()
	await _save_after_ask_keeps_keys_with_mani()

	# Final cleanup: remove the whole a10_test dir (every sub-test wiped its own path too).
	_cleanup_root()
	return true

# --- fresh-store tests --------------------------------------------------------------

func _round_trip() -> void:
	var p := _sub("round_trip")
	var store: Object = _fresh(p)
	var status: String = store.save(SAFE_DATA)
	check("round trip: save ok", status == "ok", status)
	check("round trip: file created", FileAccess.file_exists(p), p)
	var reloaded: Object = _fresh(p)
	var result: Dictionary = reloaded.load_progress()
	check("round trip: status ok", result.status == "ok", result.status)
	var d: Dictionary = result.data
	check("round trip: loop", int(d.loop) == 2, d.loop)
	check("round trip: knowledge",
		d.knowledge.KNOW_SELVAM == true and d.knowledge.KNOW_KEYS == true, d.knowledge)
	check("round trip: notes", d.notes == ["KNOW_SELVAM", "KNOW_KEYS"], d.notes)
	check("round trip: completed", d.completed == false, d.completed)
	_wipe(p)

func _missing() -> void:
	var p := _sub("missing")
	# Make sure no file is there even if an earlier run left one.
	_wipe(p)
	var store: Object = _fresh(p)
	var r: Dictionary = store.load_progress()
	check("missing: status", r.status == "missing", r.status)
	check("missing: data empty", r.data.is_empty(), r.data)
	check("missing: store.last_status", store.last_status == "missing", store.last_status)
	# Empty path is treated the same as missing: no I/O, status "missing".
	var empty: Object = _fresh("")
	var r2: Dictionary = empty.load_progress()
	check("empty path: status missing", r2.status == "missing", r2.status)
	check("empty path: save returns missing", empty.save(SAFE_DATA) == "missing", "")
	check("empty path: clear returns missing", empty.clear() == "missing", "")
	_wipe(p)

func _corrupt_variants() -> void:
	var cases := [
		["not_json", "not json at all"],
		["array", "[1, 2, 3]"],
		["null", "null"],
		["missing_version", JSON.stringify({"loop": 1, "knowledge": {"KNOW_SELVAM": false, "KNOW_KEYS": false}, "notes": [], "completed": false})],
		["version_not_int", JSON.stringify({"version": "1", "loop": 1, "knowledge": {"KNOW_SELVAM": false, "KNOW_KEYS": false}, "notes": [], "completed": false})],
		["version_fractional", JSON.stringify({"version": 1.5, "loop": 1, "knowledge": {"KNOW_SELVAM": false, "KNOW_KEYS": false}, "notes": [], "completed": false})],
		["loop_out_of_range", JSON.stringify({"version": 1, "loop": 200, "knowledge": {"KNOW_SELVAM": false, "KNOW_KEYS": false}, "notes": [], "completed": false})],
		["loop_zero", JSON.stringify({"version": 1, "loop": 0, "knowledge": {"KNOW_SELVAM": false, "KNOW_KEYS": false}, "notes": [], "completed": false})],
		["loop_not_int", JSON.stringify({"version": 1, "loop": "two", "knowledge": {"KNOW_SELVAM": false, "KNOW_KEYS": false}, "notes": [], "completed": false})],
		["unknown_clue_in_knowledge", JSON.stringify({"version": 1, "loop": 1, "knowledge": {"KNOW_SELVAM": false, "KNOW_KEYS": false, "SOMETHING_ELSE": true}, "notes": [], "completed": false})],
		["unknown_clue_in_notes", JSON.stringify({"version": 1, "loop": 1, "knowledge": {"KNOW_SELVAM": false, "KNOW_KEYS": false}, "notes": ["UNKNOWN"], "completed": false})],
		["duplicate_note", JSON.stringify({"version": 1, "loop": 1, "knowledge": {"KNOW_SELVAM": true, "KNOW_KEYS": false}, "notes": ["KNOW_SELVAM", "KNOW_SELVAM"], "completed": false})],
		["completed_wrong_type", JSON.stringify({"version": 1, "loop": 1, "knowledge": {"KNOW_SELVAM": false, "KNOW_KEYS": false}, "notes": [], "completed": "no"})],
		["knowledge_wrong_type", JSON.stringify({"version": 1, "loop": 1, "knowledge": "all", "notes": [], "completed": false})],
		["notes_wrong_type", JSON.stringify({"version": 1, "loop": 1, "knowledge": {"KNOW_SELVAM": false, "KNOW_KEYS": false}, "notes": "none", "completed": false})],
		["knowledge_missing_key", JSON.stringify({"version": 1, "loop": 1, "knowledge": {"KNOW_SELVAM": false}, "notes": [], "completed": false})],
		["knowledge_bool_as_int", JSON.stringify({"version": 1, "loop": 1, "knowledge": {"KNOW_SELVAM": 1, "KNOW_KEYS": 0}, "notes": [], "completed": false})],
	]
	for case in cases:
		var name: String = case[0]
		var content: String = case[1]
		var p := _sub("corrupt_" + name)
		_write(p, content)
		var store: Object = _fresh(p)
		var r: Dictionary = store.load_progress()
		check("corrupt (%s): status" % name, r.status == "corrupt", r.status)
		check("corrupt (%s): data empty" % name, r.data.is_empty(), r.data)
		check("corrupt (%s): not save_locked" % name, not store.save_locked, store.save_locked)
		_wipe(p)

func _corrupt_rename_before_next_save() -> void:
	var p := _sub("corrupt_rename")
	_write(p, "garbage not json")
	var corrupt_sibling := p.get_base_dir().path_join("progress.corrupt.json")
	var store: Object = _fresh(p)
	var r: Dictionary = store.load_progress()
	check("rename: status corrupt", r.status == "corrupt", r.status)
	check("rename: not yet renamed", FileAccess.file_exists(p) and not FileAccess.file_exists(corrupt_sibling), "")
	var save_status: String = store.save(SAFE_DATA)
	check("rename: next save returns ok", save_status == "ok", save_status)
	check("rename: original moved to .corrupt.json", FileAccess.file_exists(corrupt_sibling), "")
	var moved := FileAccess.get_file_as_string(corrupt_sibling)
	check("rename: moved bytes are the original garbage", moved == "garbage not json", moved)
	check("rename: a fresh progress.json now holds the new data", FileAccess.file_exists(p), "")
	var reloaded: Object = _fresh(p)
	var r2: Dictionary = reloaded.load_progress()
	check("rename: reload reads the new data", r2.status == "ok" and int(r2.data.loop) == 2, r2)
	_wipe(p)

func _newer_locks_saves() -> void:
	var p := _sub("newer")
	var newer_bytes := JSON.stringify({"version": 2, "loop": 7, "knowledge": {"KNOW_SELVAM": true, "KNOW_KEYS": true}, "notes": ["KNOW_SELVAM", "KNOW_KEYS"], "completed": true, "future_field": "hello"})
	_write(p, newer_bytes)
	var before := FileAccess.get_file_as_string(p)
	var store: Object = _fresh(p)
	var r: Dictionary = store.load_progress()
	check("newer: status", r.status == "newer", r.status)
	check("newer: save_locked set", store.save_locked == true, store.save_locked)
	check("newer: data empty on load", r.data.is_empty(), r.data)
	var save_status: String = store.save(SAFE_DATA)
	check("newer: save attempt returns 'newer'", save_status == "newer", save_status)
	check("newer: bytes unchanged after save attempt", FileAccess.get_file_as_string(p) == before, "")
	var clear_status: String = store.clear()
	check("newer: clear returns 'newer'", clear_status == "newer", clear_status)
	check("newer: bytes unchanged after clear attempt", FileAccess.get_file_as_string(p) == before, "")
	# Simulate "new night" on the same locked store: still protected.
	store.save(SAFE_DATA)
	check("newer: bytes unchanged after 'new night' attempt", FileAccess.get_file_as_string(p) == before, "")
	# And a fresh store that loads it is still locked.
	var fresh: Object = _fresh(p)
	fresh.load_progress()
	check("newer: a fresh store that reads the file is also locked", fresh.save_locked == true, fresh.save_locked)
	check("newer: fresh store save attempt still returns 'newer'", fresh.save(SAFE_DATA) == "newer", "")
	check("newer: bytes still unchanged after fresh-store attempt", FileAccess.get_file_as_string(p) == before, "")
	_wipe(p)

func _unwritable_bad_parent() -> void:
	# A path whose parent directory does not exist and is NOT created by the store.
	var bad := ROOT.path_join("unwritable_no_parent/missing_dir/progress.json")
	# Make sure the intermediate doesn't exist.
	var intermediate := ROOT.path_join("unwritable_no_parent/missing_dir")
	if DirAccess.dir_exists_absolute(intermediate):
		DirAccess.remove_absolute(intermediate)
	# Only create the outer leaf so the DEEPER parent is missing.
	DirAccess.make_dir_recursive_absolute(ROOT.path_join("unwritable_no_parent"))
	var store: Object = _fresh(bad)
	var status: String = store.save(SAFE_DATA)
	check("unwritable: save returns 'unwritable'", status == "unwritable", status)
	check("unwritable: no file at target", not FileAccess.file_exists(bad), bad)
	check("unwritable: no tmp left either", not FileAccess.file_exists(bad + ".tmp"), "")
	# Cleanup the outer dir we created.
	DirAccess.remove_absolute(ROOT.path_join("unwritable_no_parent"))

func _no_tmp_left_after_good_save() -> void:
	var p := _sub("tmp_cleanup")
	var store: Object = _fresh(p)
	store.save(SAFE_DATA)
	check("good save: no .tmp left", not FileAccess.file_exists(p + ".tmp"), "")
	check("good save: progress.json present", FileAccess.file_exists(p), "")
	_wipe(p)

func _failed_write_leaves_old_intact() -> void:
	var p := _sub("fail_keeps_old")
	var store: Object = _fresh(p)
	store.save(SAFE_DATA)
	var before := FileAccess.get_file_as_string(p)
	# Sabotage: put a directory where the .tmp file would be opened, so FileAccess.open(WRITE) fails.
	var tmp_path := p + ".tmp"
	DirAccess.make_dir_absolute(tmp_path)
	var sabotaged_status: String = store.save({"loop": 5, "knowledge": {"KNOW_SELVAM": true, "KNOW_KEYS": false}, "notes": ["KNOW_SELVAM"], "completed": true})
	check("fail-keeps-old: save returns 'unwritable'", sabotaged_status == "unwritable", sabotaged_status)
	check("fail-keeps-old: original file bytes unchanged", FileAccess.get_file_as_string(p) == before, "")
	# Cleanup the sabotage directory before wiping.
	DirAccess.remove_absolute(tmp_path)
	_wipe(p)

# --- LoopState-integration tests ----------------------------------------------------

func _loopstate_continue_api() -> void:
	# Write a save file, point LoopState.progress at it, and exercise can_continue / continue_saved.
	var p := _sub("ls_continue")
	# Hand-craft the file with only KNOW_SELVAM learned, loop 3.
	var data := {"version": 1, "loop": 3, "knowledge": {"KNOW_SELVAM": true, "KNOW_KEYS": false}, "notes": ["KNOW_SELVAM"], "completed": false}
	_write(p, JSON.stringify(data))
	# Fresh LoopState progress state for this test.
	ls.progress = Store.new()
	ls.progress.path = p
	ls.refresh_progress()
	check("ls: can_continue is true", ls.can_continue(), ls.can_continue())
	check("ls: continuable_loop is 3", ls.continuable_loop() == 3, ls.continuable_loop())
	# continue_saved restores state and starts the saved loop at 8 PM.
	var ok: bool = ls.continue_saved()
	check("ls: continue_saved returns true", ok, ok)
	check("ls: loop_index restored", ls.loop_index == 3, ls.loop_index)
	check("ls: knowledge restored", ls.knowledge.KNOW_SELVAM == true and ls.knowledge.KNOW_KEYS == false, ls.knowledge)
	check("ls: notes restored", ls.notes.size() == 1 and ls.notes[0] == "KNOW_SELVAM", ls.notes)
	check("ls: clock at 8 PM after continue", is_equal_approx(ls.clock_minutes, ls.NIGHT_START), ls.clock_minutes)
	check("ls: keys reset to car on continue", ls.keys_holder == "car", ls.keys_holder)
	check("ls: flags reset on continue", not ls.flags.KEYS_SAFE and not ls.flags.ADVAY_DONE, ls.flags)
	check("ls: file still exists after continue", FileAccess.file_exists(p), "")
	# start_new_night wipes to loop 1 and (unless locked) writes a fresh save.
	ls.start_new_night()
	check("ls: new night -> loop 1", ls.loop_index == 1, ls.loop_index)
	check("ls: new night -> no knowledge", not ls.knowledge.KNOW_SELVAM and not ls.knowledge.KNOW_KEYS, ls.knowledge)
	check("ls: new night -> no notes", ls.notes.is_empty(), ls.notes)
	check("ls: new night -> completed false", ls.completed == false, ls.completed)
	check("ls: new night wrote loop 1 to disk", FileAccess.file_exists(p), "")
	var reloaded: Object = _fresh(p)
	var r: Dictionary = reloaded.load_progress()
	check("ls: file now reads loop 1", r.status == "ok" and int(r.data.loop) == 1 and not r.data.knowledge.KNOW_SELVAM, r)
	# Done: reset LoopState.progress to a neutral empty-path store for other tests.
	ls.progress = Store.new()
	_wipe(p)

func _save_hooks_write_on_events() -> void:
	# A scripted loop 1 -> crash -> loop 2 -> clue -> safe dawn, with the save path set, writes after
	# loop start, after each clue, and once at safe_dawn (completed: true).
	var p := _sub("events")
	ls.progress = Store.new()
	ls.progress.path = p
	# Start at loop 1: begin_slice triggers start_loop(1) -> _save_progress()
	ls.begin_slice()
	var after_loop1: Dictionary = _load(p)
	check("events: loop 1 saved at start", after_loop1.status == "ok" and int(after_loop1.data.loop) == 1 and not after_loop1.data.completed, after_loop1)
	# Overhear at 1:30 (learns KNOW_SELVAM -> saves).
	ls.test_advance_to(25 * 60 + 30)
	ls.finish_overhearing()
	var after_clue1: Dictionary = _load(p)
	check("events: clue KNOW_SELVAM saved", after_clue1.status == "ok" and after_clue1.data.knowledge.KNOW_SELVAM and after_clue1.data.notes == ["KNOW_SELVAM"], after_clue1)
	# 1:40 Advay takes the keys -> KNOW_KEYS saves.
	ls.test_advance_to(ls.ADVAY_TIME)
	var after_clue2: Dictionary = _load(p)
	check("events: clue KNOW_KEYS saved", after_clue2.data.knowledge.KNOW_KEYS and after_clue2.data.notes.size() == 2, after_clue2)
	# Dawn crash -> loop 2. Loop 2's start_loop writes loop:2 to disk.
	ls.test_advance_to(ls.DAWN_TIME)
	ls.test_skip_sequence()
	check("events: after crash LoopState is loop 2", ls.loop_index == 2, ls.loop_index)
	var after_loop2: Dictionary = _load(p)
	check("events: loop 2 saved after crash reset", int(after_loop2.data.loop) == 2 and after_loop2.data.knowledge.KNOW_SELVAM and after_loop2.data.knowledge.KNOW_KEYS, after_loop2)
	check("events: completed still false after crash", not after_loop2.data.completed, after_loop2.data.completed)
	# Loop 2: Ask about Selvam -> safe dawn.
	ls.test_advance_to(25 * 60)
	ls.ask_about_selvam()
	ls.test_advance_to(ls.ADVAY_TIME)
	ls.test_advance_to(ls.DAWN_TIME)
	check("events: phase is SAFE_DAWN", ls.phase == ls.Phase.SAFE_DAWN, ls.phase)
	var after_safe: Dictionary = _load(p)
	check("events: safe dawn saves completed=true", after_safe.data.completed == true, after_safe.data)
	ls.test_skip_sequence()
	# Reset for other tests.
	ls.progress = Store.new()
	_wipe(p)

func _empty_default_path_writes_nothing() -> void:
	# Full scripted loop with a clue and a crash, but the store's path is empty: no files
	# must appear anywhere under the test directory from these operations.
	ls.progress = Store.new()
	check("empty: path is empty by default", ls.progress.path == "", ls.progress.path)
	var sentinel_dir := ROOT.path_join("empty_path_sentinel")
	DirAccess.make_dir_recursive_absolute(sentinel_dir)
	var before_count := _count_files(sentinel_dir)
	check("empty: sentinel dir empty before", before_count == 0, before_count)
	ls.begin_slice()
	ls.test_advance_to(25 * 60 + 30)
	ls.finish_overhearing()
	ls.test_advance_to(ls.ADVAY_TIME)
	ls.test_advance_to(ls.DAWN_TIME)
	ls.test_skip_sequence()
	check("empty: still loop 2 after the scripted run", ls.loop_index == 2, ls.loop_index)
	check("empty: path still empty", ls.progress.path == "", ls.progress.path)
	check("empty: sentinel dir still empty", _count_files(sentinel_dir) == 0, _count_files(sentinel_dir))
	# The game's real path should also not exist — no scene has set it in this test session.
	check("empty: user://progress.json was NOT created", not FileAccess.file_exists("user://progress.json"), "")
	check("empty: user://progress.json.tmp was NOT created", not FileAccess.file_exists("user://progress.json.tmp"), "")
	DirAccess.remove_absolute(sentinel_dir)

# --- Revision 2 regression: notes may hold KEYS_WITH_MANI ---------------------------

func _notes_keys_with_mani_round_trip() -> void:
	# CHANGE-BRIEF Revision 2: notes is an array of distinct phone-note ids: KNOW_SELVAM,
	# KNOW_KEYS, KEYS_WITH_MANI. A file holding all three must load as "ok", and both the saved
	# notes and the reloaded notes must contain KEYS_WITH_MANI.
	var p := _sub("notes_keys_with_mani")
	var data := {"loop": 2, "knowledge": {"KNOW_SELVAM": true, "KNOW_KEYS": true}, "notes": ["KNOW_SELVAM", "KNOW_KEYS", "KEYS_WITH_MANI"], "completed": false}
	var store: Object = _fresh(p)
	var status: String = store.save(data)
	check("notes-km: save ok", status == "ok", status)
	var reloaded: Object = _fresh(p)
	var r: Dictionary = reloaded.load_progress()
	check("notes-km: status ok", r.status == "ok", r.status)
	check("notes-km: notes round-trip includes KEYS_WITH_MANI",
		r.data.notes == ["KNOW_SELVAM", "KNOW_KEYS", "KEYS_WITH_MANI"], r.data.notes)
	# A hand-crafted file with KEYS_WITH_MANI loads ok too.
	_wipe(p)
	_write(p, JSON.stringify({"version": 1, "loop": 2, "knowledge": {"KNOW_SELVAM": true, "KNOW_KEYS": true}, "notes": ["KEYS_WITH_MANI"], "completed": false}))
	var reloaded2: Object = _fresh(p)
	var r2: Dictionary = reloaded2.load_progress()
	check("notes-km: hand-crafted file with KEYS_WITH_MANI is ok", r2.status == "ok", r2.status)
	var r2_notes: Array = r2.data.get("notes", []) if typeof(r2.data) == TYPE_DICTIONARY else []
	check("notes-km: hand-crafted notes preserved", r2_notes == ["KEYS_WITH_MANI"], r2_notes)
	_wipe(p)

func _save_after_ask_keeps_keys_with_mani() -> void:
	# The save hook that fires inside ask_about_selvam() must preserve the KEYS_WITH_MANI note on
	# disk. Before Revision 2 the store silently dropped it; a player who continued after the ask
	# would therefore lose Hari's "keys with Mani" phone note.
	var p := _sub("km_save_hook")
	ls.progress = Store.new()
	ls.progress.path = p
	ls.test_setup(2, {"KNOW_SELVAM": true, "KNOW_KEYS": true})
	check("km-hook: in-memory notes empty after test_setup", ls.notes == [], ls.notes)
	ls.test_advance_to(25 * 60 + 30)
	var asked: bool = ls.ask_about_selvam()
	check("km-hook: ask_about_selvam succeeded", asked, asked)
	check("km-hook: in-memory notes include KEYS_WITH_MANI", ls.notes.has("KEYS_WITH_MANI"), ls.notes)
	var r: Dictionary = _load(p)
	check("km-hook: file status ok", r.status == "ok", r.status)
	check("km-hook: file notes include KEYS_WITH_MANI", r.data.notes.has("KEYS_WITH_MANI"), r.data.notes)
	ls.progress = Store.new()
	_wipe(p)

# --- helpers -----------------------------------------------------------------------

func _load(path: String) -> Dictionary:
	var s: Object = Store.new()
	s.path = path
	return s.load_progress()

func _count_files(dir: String) -> int:
	var d := DirAccess.open(dir)
	if d == null:
		return 0
	d.list_dir_begin()
	var n := 0
	var name := d.get_next()
	while name != "":
		if name != "." and name != "..":
			n += 1
		name = d.get_next()
	d.list_dir_end()
	return n

func _cleanup_root() -> void:
	# Remove every sibling file left behind, then the dirs we created.
	var stack: Array = [ROOT]
	# depth-first, children first
	var dirs: Array = []
	while not stack.is_empty():
		var cur: String = stack.pop_back()
		var d := DirAccess.open(cur)
		if d == null:
			continue
		dirs.append(cur)
		d.list_dir_begin()
		var name := d.get_next()
		while name != "":
			if name != "." and name != "..":
				var child: String = cur.path_join(name)
				if d.current_is_dir():
					stack.push_back(child)
				else:
					DirAccess.remove_absolute(child)
			name = d.get_next()
		d.list_dir_end()
	# remove deepest dirs first
	dirs.reverse()
	for d in dirs:
		DirAccess.remove_absolute(d)
