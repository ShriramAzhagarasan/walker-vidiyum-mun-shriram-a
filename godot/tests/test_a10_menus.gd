extends "res://tests/harness.gd"
## A10 Part H run 2: the title menu and pause menu.
## Frame counts only; keys are injected through Input.parse_input_event (harness.key/tap).
## Each sub-test uses an injected save path under user://a10_test/ and never touches the real file.
## Reads only the state CHANGE-BRIEF Part B names: focus owner, Button accessibility_name,
## SceneTree.paused, loop_index, clock_minutes, and the current scene's file path. The harness
## extends SceneTree, so `root` is the Window (which is the Viewport that owns GUI focus) and
## `paused` / `current_scene` are properties on `self`.

const Store := preload("res://logic/progress_store.gd")
const ROOT := "user://a10_test"
const INTRO_SCENE := "res://scenes/intro.tscn"
const SLICE_SCENE := "res://scenes/slice.tscn"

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

func _buttons(intro: Node) -> Array:
	var box: Node = intro.get_node_or_null("MenuBox")
	if box == null or box.get_child_count() < 3:
		return []
	return [box.get_child(0), box.get_child(1), box.get_child(2)]

func _find_pause_menu(parent: Node) -> Control:
	var hud: Node = parent.get_node_or_null("HUD")
	if hud == null:
		return null
	for c in hud.get_children():
		if c.get_script() and c.get_script().resource_path.ends_with("pause_menu.gd"):
			return c as Control
	return null

func _pm_buttons(pm: Control) -> Array:
	var box: Node = pm.get_node_or_null("VBox")
	if box == null:
		return []
	# VBox layout: [Label "PAUSED", Resume, Restart, Quit to title, Label hint]
	var out: Array = []
	for c in box.get_children():
		if c is Button:
			out.append(c)
	return out

func run() -> bool:
	ls.test_hold_clock = true
	DirAccess.make_dir_recursive_absolute(ROOT)

	await _title_no_save()
	await _title_with_save()
	await _title_completed_save()
	await _title_accessibility_names()
	await _title_keyboard_down_enter_presses_new_night()
	await _title_esc_does_not_clear_save()
	await _slice_load_after_new_night_keeps_loop_1()
	await _slice_load_after_continue_keeps_saved_loop()
	await _pause_focus_and_resume()
	await _pause_restart_night()
	await _pause_quit_to_title()

	_cleanup_root()
	return true

# --- title menu --------------------------------------------------------------------

func _title_no_save() -> void:
	var p := _sub("title_no_save")
	_wipe(p)
	ls.progress = Store.new()
	ls.progress.path = p
	ls.refresh_progress()
	var intro: Node = load(INTRO_SCENE).instantiate()
	root.add_child(intro)
	await steps(6)
	var btns := _buttons(intro)
	check("no save: MenuBox has 3 Buttons", btns.size() == 3, btns.size())
	if btns.size() == 3:
		var new_btn: Button = btns[0] as Button
		var cont_btn: Button = btns[1] as Button
		var quit_btn: Button = btns[2] as Button
		check("no save: button texts", new_btn.text == "New night" and quit_btn.text == "Quit", "%s/%s/%s" % [new_btn.text, cont_btn.text, quit_btn.text])
		check("no save: Continue button hidden", not cont_btn.visible, cont_btn.visible)
		check("no save: New night and Quit visible", new_btn.visible and quit_btn.visible, "%s %s" % [new_btn.visible, quit_btn.visible])
		check("no save: New night has focus (no continuable save)", new_btn.has_focus(), root.gui_get_focus_owner())
	intro.queue_free()
	await steps(2)
	ls.progress = Store.new()
	_wipe(p)

func _title_with_save() -> void:
	var p := _sub("title_with_save")
	_write(p, JSON.stringify({"version": 1, "loop": 3, "knowledge": {"KNOW_SELVAM": true, "KNOW_KEYS": false}, "notes": ["KNOW_SELVAM"], "completed": false}))
	ls.progress = Store.new()
	ls.progress.path = p
	ls.refresh_progress()
	var intro: Node = load(INTRO_SCENE).instantiate()
	root.add_child(intro)
	await steps(6)
	var btns := _buttons(intro)
	check("with save: 3 Buttons present", btns.size() == 3, btns.size())
	if btns.size() == 3:
		var cont_btn: Button = btns[1] as Button
		check("with save: Continue visible", cont_btn.visible, cont_btn.visible)
		check("with save: Continue text names the loop", cont_btn.text == "Continue — night 3", cont_btn.text)
		check("with save: Continue has focus (continuable save)", cont_btn.has_focus(), root.gui_get_focus_owner())
	intro.queue_free()
	await steps(2)
	ls.progress = Store.new()
	_wipe(p)

func _title_completed_save() -> void:
	var p := _sub("title_completed")
	_write(p, JSON.stringify({"version": 1, "loop": 2, "knowledge": {"KNOW_SELVAM": true, "KNOW_KEYS": true}, "notes": ["KNOW_SELVAM", "KNOW_KEYS"], "completed": true}))
	ls.progress = Store.new()
	ls.progress.path = p
	ls.refresh_progress()
	var intro: Node = load(INTRO_SCENE).instantiate()
	root.add_child(intro)
	await steps(6)
	var btns := _buttons(intro)
	if btns.size() == 3:
		var cont_btn: Button = btns[1] as Button
		check("completed save: Continue reads 'Replay from the last night'", cont_btn.text == "Replay from the last night", cont_btn.text)
	intro.queue_free()
	await steps(2)
	ls.progress = Store.new()
	_wipe(p)

func _title_accessibility_names() -> void:
	ls.progress = Store.new()
	ls.progress.path = ""
	ls.refresh_progress()
	var intro: Node = load(INTRO_SCENE).instantiate()
	root.add_child(intro)
	await steps(6)
	var btns := _buttons(intro)
	for b in btns:
		var btn: Button = b as Button
		check("title: accessibility_name non-empty for '%s'" % btn.text, btn.accessibility_name != "", "'%s' -> '%s'" % [btn.text, btn.accessibility_name])
	intro.queue_free()
	await steps(2)

func _title_keyboard_down_enter_presses_new_night() -> void:
	# No save: New night starts focused. Enter presses it, which clears progress and moves to the panels phase.
	var p := _sub("title_press_new")
	_wipe(p)
	ls.progress = Store.new()
	ls.progress.path = p
	ls.refresh_progress()
	var intro: Node = load(INTRO_SCENE).instantiate()
	root.add_child(intro)
	await steps(6)
	check("before press: phase is 'title'", intro.get("_phase") == "title", intro.get("_phase"))
	await tap(KEY_ENTER)
	await steps(3)
	check("after Enter on New night: phase moved to 'panels'", intro.get("_phase") == "panels", intro.get("_phase"))
	intro.queue_free()
	await steps(2)
	ls.progress = Store.new()
	_wipe(p)

# --- A10 run 3: Esc on title must not clear a continuable save (HANDOFF gate finding) --------

func _title_esc_does_not_clear_save() -> void:
	# A player with saved progress presses Esc (a natural "back" key) on the title. The save must
	# stay on disk and the phase must stay on the title — the player hasn't chosen a button.
	var p := _sub("title_esc_save")
	_write(p, JSON.stringify({"version": 1, "loop": 3, "knowledge": {"KNOW_SELVAM": true, "KNOW_KEYS": false}, "notes": ["KNOW_SELVAM"], "completed": false}))
	var before_bytes := FileAccess.get_file_as_bytes(p)
	ls.progress = Store.new()
	ls.progress.path = p
	ls.refresh_progress()
	check("esc/save: title read a continuable save at loop 3", ls.can_continue() and ls.continuable_loop() == 3, ls.continuable_loop())
	var intro: Node = load(INTRO_SCENE).instantiate()
	root.add_child(intro)
	await steps(6)
	check("esc/save: phase is 'title' before Esc", intro.get("_phase") == "title", intro.get("_phase"))
	await tap(KEY_ESCAPE)
	await steps(6)
	check("esc/save: phase stays 'title' after Esc (no auto-start)", intro.get("_phase") == "title", intro.get("_phase"))
	check("esc/save: save file still exists", FileAccess.file_exists(p), p)
	var after_bytes := FileAccess.get_file_as_bytes(p) if FileAccess.file_exists(p) else PackedByteArray()
	check("esc/save: save file bytes unchanged by Esc", before_bytes == after_bytes, "before=%d bytes, after=%d bytes" % [before_bytes.size(), after_bytes.size()])
	var reloaded := Store.new()
	reloaded.path = p
	var r := reloaded.load_progress()
	check("esc/save: reloaded save still at loop 3", r.status == "ok" and int(r.data.loop) == 3, r)
	# A10 run 3b (HANDOFF gate after run 3, finding 2): Esc on the title must not pause the tree.
	# KEY_ESCAPE is bound to the "pause" action (input_setup.gd:13), but the title has no pause
	# menu, so controls.gd must leave the tree un-paused while no night is running.
	check("esc/title: Esc on title did not pause the tree (no pause menu on title)", not paused, paused)
	intro.queue_free()
	await steps(2)
	ls.progress = Store.new()
	_wipe(p)

# --- the gate-after-run-1 fix: title's choice is not overwritten by slice ---

func _slice_load_after_new_night_keeps_loop_1() -> void:
	# After start_new_night, slice.gd must NOT call begin_slice (which would re-save loop 1 and clear state).
	# But the save content should still be loop 1 (written by start_new_night itself).
	var p := _sub("slice_after_new")
	_wipe(p)
	ls.progress = Store.new()
	ls.progress.path = p
	ls.start_new_night()
	check("after start_new_night: running, loop 1", ls.running and ls.loop_index == 1, "%s %d" % [ls.running, ls.loop_index])
	var slice: Node = load(SLICE_SCENE).instantiate()
	root.add_child(slice)
	await steps(6)
	check("slice load after start_new_night: still loop 1", ls.loop_index == 1, ls.loop_index)
	var reloaded := Store.new()
	reloaded.path = p
	var r := reloaded.load_progress()
	check("save file reads loop 1 after slice load", r.status == "ok" and int(r.data.loop) == 1, r)
	slice.queue_free()
	await steps(2)
	ls.running = false
	ls.progress = Store.new()
	_wipe(p)

func _slice_load_after_continue_keeps_saved_loop() -> void:
	# After continue_saved, slice.gd must NOT call begin_slice; the saved loop (2) must remain.
	var p := _sub("slice_after_continue")
	_write(p, JSON.stringify({"version": 1, "loop": 2, "knowledge": {"KNOW_SELVAM": true, "KNOW_KEYS": false}, "notes": ["KNOW_SELVAM"], "completed": false}))
	ls.progress = Store.new()
	ls.progress.path = p
	ls.refresh_progress()
	var ok: bool = ls.continue_saved()
	check("continue_saved returned true", ok, ok)
	check("after continue_saved: loop 2", ls.loop_index == 2, ls.loop_index)
	var slice: Node = load(SLICE_SCENE).instantiate()
	root.add_child(slice)
	await steps(6)
	check("slice load after continue_saved: loop stays 2", ls.loop_index == 2, ls.loop_index)
	var reloaded := Store.new()
	reloaded.path = p
	var r := reloaded.load_progress()
	check("save file still reads loop 2 (slice didn't overwrite)", r.status == "ok" and int(r.data.loop) == 2, r)
	slice.queue_free()
	await steps(2)
	ls.running = false
	ls.progress = Store.new()
	_wipe(p)

# --- pause menu ---------------------------------------------------------------------

func _pause_focus_and_resume() -> void:
	ls.progress = Store.new()
	ls.running = false
	change_scene_to_file(SLICE_SCENE)
	await steps(6)
	var slice: Node = current_scene
	check("pause/resume: slice is the current scene", slice != null and slice.scene_file_path == SLICE_SCENE, slice.scene_file_path if slice else "null")
	check("pause/resume: not paused on load", not paused, paused)
	var pm := _find_pause_menu(slice)
	check("pause/resume: pause_menu added to HUD", pm != null, pm)
	check("pause/resume: pause_menu hidden initially", pm != null and not pm.visible, pm.visible if pm else null)
	await tap(KEY_ESCAPE)
	await steps(4)
	check("pause/resume: Esc paused the tree", paused, paused)
	check("pause/resume: pause_menu visible after pause", pm.visible, pm.visible)
	var buttons := _pm_buttons(pm)
	check("pause/resume: three Buttons in pause menu", buttons.size() == 3, buttons.size())
	for b in buttons:
		var btn: Button = b as Button
		check("pause: accessibility_name non-empty for '%s'" % btn.text, btn.accessibility_name != "", "'%s' -> '%s'" % [btn.text, btn.accessibility_name])
	check("pause/resume: Resume has focus", buttons.size() > 0 and buttons[0].has_focus(), root.gui_get_focus_owner())
	await tap(KEY_ENTER)
	await steps(4)
	check("pause/resume: Enter on Resume unpaused the tree", not paused, paused)
	check("pause/resume: pause_menu hidden after Resume", not pm.visible, pm.visible)

func _pause_restart_night() -> void:
	ls.progress = Store.new()
	ls.running = false
	change_scene_to_file(SLICE_SCENE)
	await steps(6)
	var slice: Node = current_scene
	# Simulate being deep into loop 2.
	ls.test_setup(2, {"KNOW_SELVAM": true, "KNOW_KEYS": true})
	await steps(2)
	ls.test_advance_to(25 * 60 + 30)
	await steps(2)
	check("pause/restart: pre-pause loop 2, clock past 1:30", ls.loop_index == 2 and ls.clock_minutes > 25 * 60, "%d %.0f" % [ls.loop_index, ls.clock_minutes])
	var pm := _find_pause_menu(slice)
	await tap(KEY_ESCAPE)
	await steps(4)
	check("pause/restart: paused and menu visible", paused and pm != null and pm.visible, "%s %s" % [paused, pm.visible if pm else null])
	# Resume is focused; Down moves to Restart night (index 1).
	await tap(KEY_DOWN)
	await steps(2)
	var buttons := _pm_buttons(pm)
	check("pause/restart: Restart night now has focus", buttons.size() > 1 and buttons[1].has_focus(), root.gui_get_focus_owner())
	await tap(KEY_ENTER)
	await steps(4)
	check("pause/restart: unpaused after Restart", not paused, paused)
	check("pause/restart: loop_index kept (2)", ls.loop_index == 2, ls.loop_index)
	check("pause/restart: clock back to 8 PM", is_equal_approx(ls.clock_minutes, float(ls.NIGHT_START)), ls.clock_minutes)
	check("pause/restart: knowledge preserved", ls.knowledge.KNOW_SELVAM and ls.knowledge.KNOW_KEYS, ls.knowledge)

func _pause_quit_to_title() -> void:
	ls.progress = Store.new()
	ls.running = false
	change_scene_to_file(SLICE_SCENE)
	await steps(6)
	var slice: Node = current_scene
	check("pause/quit: slice loaded", slice != null and slice.scene_file_path == SLICE_SCENE, slice.scene_file_path if slice else "null")
	await tap(KEY_ESCAPE)
	await steps(4)
	check("pause/quit: paused", paused, paused)
	# Resume focused -> Down -> Restart -> Down -> Quit -> Enter
	await tap(KEY_DOWN)
	await steps(2)
	await tap(KEY_DOWN)
	await steps(2)
	var pm := _find_pause_menu(slice)
	var buttons := _pm_buttons(pm) if pm else []
	check("pause/quit: Quit to title has focus", buttons.size() > 2 and buttons[2].has_focus(), root.gui_get_focus_owner())
	await tap(KEY_ENTER)
	await steps(8)
	var cs: Node = current_scene
	check("pause/quit: current scene is intro.tscn", cs != null and cs.scene_file_path == INTRO_SCENE, cs.scene_file_path if cs else "null")
	check("pause/quit: tree not paused after Quit to title", not paused, paused)
	ls.running = false

# --- cleanup ------------------------------------------------------------------------

func _cleanup_root() -> void:
	var stack: Array = [ROOT]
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
	dirs.reverse()
	for d in dirs:
		DirAccess.remove_absolute(d)
