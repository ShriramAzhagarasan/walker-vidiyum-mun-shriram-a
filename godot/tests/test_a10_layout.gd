extends "res://tests/harness.gd"
## Run 7b: on-screen layout / timing defects seen in the walkthrough film at 73ff5e7.
## (a) F9 GOAP panel must not overlap the dialogue box or the caption strip.
## (b) Title save-warning Label must not overlap the "Before Dawn" subtitle or the MenuBox.
## (c) Title's controls hint must list every move_* action's key.
## (d) Pause menu Control must fill the viewport and centre its box there.
## (e) A night's caption queue must not survive a crash or safe dawn (clear on both).
## (f) Advay walks from ADVAY_ARRIVE_FROM to ADVAY_AT_CAR over ~3 real seconds and stays at the
##     car while his arrival captions (D4a-c or D7a-c) are on the strip.

const Store := preload("res://logic/progress_store.gd")
const ROOT := "user://a10_test"
const INTRO_SCENE := "res://scenes/intro.tscn"
const SLICE_SCENE := "res://scenes/slice.tscn"
const DIALOGUE_RECT := Rect2(60.0, 566.0, 1160.0, 146.0)
const CAPTION_STRIP_RECT := Rect2(200.0, 200.0, 880.0, 62.0)
const STATUS_BAR_RECT := Rect2(14.0, 12.0, 300.0, 38.0)
# Slice const values (not preloaded as a script to keep test compile order free of autoload timing).
const ADVAY_AT_CAR := Vector3(6.5, 0.0, -0.5)
const ADVAY_ARRIVE_FROM := Vector3(10.7, 0.0, -0.5)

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

func _find_overlay(slice: Node) -> CanvasLayer:
	for child in slice.get_children():
		if child is CanvasLayer and child.get_script() and child.get_script().resource_path.ends_with("goap_debug_overlay.gd"):
			return child
	return null

func _find_dialogue_panel(slice: Node) -> Control:
	var hud: Node = slice.get_node_or_null("HUD")
	if hud == null:
		return null
	return hud.get_node_or_null("Dialogue") as Control

func _find_pause_menu(slice: Node) -> Control:
	var hud: Node = slice.get_node_or_null("HUD")
	if hud == null:
		return null
	for c in hud.get_children():
		if c.get_script() and c.get_script().resource_path.ends_with("pause_menu.gd"):
			return c as Control
	return null

func _panel_rect(overlay: CanvasLayer) -> Rect2:
	var p: Control = overlay.panel
	return Rect2(p.global_position, p.size)

func run() -> bool:
	ls.test_hold_clock = true
	DirAccess.make_dir_recursive_absolute(ROOT)

	await _goap_overlay_no_overlap()
	await _title_warning_no_overlap()
	await _title_controls_hint_lists_all_four_moves()
	await _pause_menu_fills_viewport_and_centres_box()
	await _captions_cleared_on_safe_dawn()
	await _captions_cleared_on_crash()
	await _advay_arrival_walk()

	_cleanup_root()
	return true

# --- (a) F9 panel vs dialogue box and caption strip --------------------------------

func _goap_overlay_no_overlap() -> void:
	ls.progress = Store.new()
	ls.running = false
	var slice: Node = load(SLICE_SCENE).instantiate()
	root.add_child(slice)
	await steps(8)
	var overlay: CanvasLayer = _find_overlay(slice)
	check("(a) overlay in slice", overlay != null, overlay)
	var dialogue: Control = _find_dialogue_panel(slice)
	check("(a) dialogue panel in slice HUD", dialogue != null, dialogue)
	# Loop 1 opens with amma_call_first, so LoopState.talking is true.
	check("(a) LoopState.talking is true (amma_call_first open)", ls.talking, "talking=%s active_id=%s" % [ls.talking, story.conversation_id])
	# F9 shows the overlay; _process then calls _reposition so the panel is above the dialogue.
	await tap(KEY_F9)
	await steps(5)
	check("(a) F9 shows overlay", overlay.visible, overlay.visible)
	var rect := _panel_rect(overlay)
	check("(a) overlay panel bottom sits above the dialogue box top (y < 566)",
		rect.position.y + rect.size.y <= DIALOGUE_RECT.position.y, "panel_rect=%s" % rect)
	check("(a) overlay panel rect does not intersect the dialogue box rect",
		not rect.intersects(DIALOGUE_RECT), "panel_rect=%s dlg=%s" % [rect, DIALOGUE_RECT])
	check("(a) overlay panel rect does not intersect the caption strip rect",
		not rect.intersects(CAPTION_STRIP_RECT), "panel_rect=%s caption=%s" % [rect, CAPTION_STRIP_RECT])
	# Hide the overlay to leave input in its usual state for the next test.
	await tap(KEY_F9)
	await steps(2)
	slice.queue_free()
	await steps(2)

# --- (b) Title warning Label vs subtitle and MenuBox -------------------------------

func _title_warning_no_overlap() -> void:
	var p := _sub("title_warning")
	_wipe(p)
	# Write a corrupt save so the title shows the "Saved progress couldn't be read" warning.
	_write(p, "this is not JSON")
	ls.progress = Store.new()
	ls.progress.path = p
	ls.refresh_progress()
	var intro: Node = load(INTRO_SCENE).instantiate()
	root.add_child(intro)
	await steps(6)
	var warning: Label = intro.get_node_or_null("WarningLabel") as Label
	var menu_box: VBoxContainer = intro.get_node_or_null("MenuBox") as VBoxContainer
	check("(b) corrupt save: WarningLabel present", warning != null, warning)
	check("(b) corrupt save: MenuBox present", menu_box != null, menu_box)
	check("(b) corrupt save: warning text non-empty", warning != null and warning.text != "", warning.text if warning else "")
	check("(b) corrupt save: warning visible", warning != null and warning.visible, warning.visible if warning else null)
	var size_v: Vector2 = intro.get_viewport_rect().size
	var warning_rect := Rect2(warning.position, warning.size)
	# "Before Dawn" subtitle is drawn at baseline y = size_v.y * 0.36 + 108, font size 20.
	# Approximate its screen rect as roughly y_base-18 .. y_base+6 with a generous horizontal span.
	var subtitle_baseline: float = size_v.y * 0.36 + 108.0
	var subtitle_rect := Rect2(0.0, subtitle_baseline - 18.0, size_v.x, 24.0)
	var menu_rect := Rect2(menu_box.position, menu_box.size)
	check("(b) WarningLabel rect does not intersect the 'Before Dawn' subtitle",
		not warning_rect.intersects(subtitle_rect), "warning=%s subtitle=%s" % [warning_rect, subtitle_rect])
	check("(b) WarningLabel rect does not intersect the MenuBox",
		not warning_rect.intersects(menu_rect), "warning=%s menu=%s" % [warning_rect, menu_rect])
	intro.queue_free()
	await steps(2)
	ls.progress = Store.new()
	_wipe(p)

# --- (c) Controls hint lists every key bound to every move_* action ----------------

func _title_controls_hint_lists_all_four_moves() -> void:
	ls.progress = Store.new()
	ls.progress.path = ""
	ls.refresh_progress()
	var intro: Node = load(INTRO_SCENE).instantiate()
	root.add_child(intro)
	await steps(6)
	var label: Label = intro.get_node_or_null("ControlsLabel") as Label
	check("(c) ControlsLabel present", label != null, label)
	var hint: String = label.text if label else ""
	var move_actions := ["move_up", "move_left", "move_down", "move_right"]
	for action in move_actions:
		var keys: Array = []
		for ev in InputMap.action_get_events(action):
			var key_ev := ev as InputEventKey
			if key_ev == null:
				continue
			var s: String = OS.get_keycode_string(key_ev.physical_keycode)
			if s != "":
				keys.append(s)
		for key in keys:
			check("(c) controls hint contains '%s' key for %s" % [key, action], hint.contains(key), "hint='%s'" % hint)
	intro.queue_free()
	await steps(2)

# --- (d) Pause menu fills viewport, box centred, clear of the status bar -----------

func _pause_menu_fills_viewport_and_centres_box() -> void:
	ls.progress = Store.new()
	ls.running = false
	change_scene_to_file(SLICE_SCENE)
	await steps(8)
	var slice: Node = current_scene
	var pm: Control = _find_pause_menu(slice)
	check("(d) pause menu present in HUD", pm != null, pm)
	# Esc opens the pause menu. The size and position tests happen after pause.
	await tap(KEY_ESCAPE)
	await steps(6)
	check("(d) Esc paused the tree", paused, paused)
	check("(d) pause menu visible", pm != null and pm.visible, pm.visible if pm else null)
	var viewport_size: Vector2 = pm.get_viewport_rect().size
	check("(d) pause menu size equals the viewport size",
		pm.size.is_equal_approx(viewport_size), "pm.size=%s viewport=%s" % [pm.size, viewport_size])
	var box: VBoxContainer = pm.get_node_or_null("VBox") as VBoxContainer
	check("(d) pause menu VBox present", box != null, box)
	var centre: Vector2 = box.global_position + box.size * 0.5
	var viewport_centre: Vector2 = viewport_size * 0.5
	check("(d) pause menu box centre is within 2 px of the viewport centre",
		(centre - viewport_centre).length() <= 2.0, "centre=%s viewport_centre=%s" % [centre, viewport_centre])
	var box_rect := Rect2(box.global_position, box.size)
	check("(d) pause menu box rect does not intersect the phone status bar rect",
		not box_rect.intersects(STATUS_BAR_RECT), "box_rect=%s status=%s" % [box_rect, STATUS_BAR_RECT])
	# Resume to leave the tree un-paused for the next tests.
	await tap(KEY_ENTER)
	await steps(4)
	check("(d) Enter on Resume unpaused the tree", not paused, paused)

# --- (e) Caption queue cleared on dawn_crash and safe_dawn -------------------------

func _captions_cleared_on_safe_dawn() -> void:
	ls.progress = Store.new()
	ls.running = false
	change_scene_to_file(SLICE_SCENE)
	await steps(8)
	var slice: Node = current_scene
	var cards: Control = slice.get_node("HUD/ScreenCards")
	# Loop 2 safe path: ask Mani about Selvam before 1:40 so he holds the keys; night ends at dawn safely.
	ls.test_hold_clock = true
	ls.test_setup(2, {"KNOW_SELVAM": true, "KNOW_KEYS": true})
	await steps(5)
	ls.test_advance_to(25 * 60 + 30)
	await steps(3)
	check("(e-safe) keys_holder=manikandan after ask", ls.ask_about_selvam() and ls.keys_holder == "manikandan", ls.keys_holder)
	# Cross Beat C (5:25 AM) so slice._process queues S1 on its next tick.
	ls.test_advance_to(29 * 60 + 26)
	await steps(5)
	check("(e-safe) Beat C S1 queued before dawn",
		not cards.caption_queue.is_empty() or String(cards.caption_line.get("id", "")) == "S1",
		"queue=%d line=%s" % [cards.caption_queue.size(), cards.caption_line])
	# Cross DAWN_TIME: slice._on_safe_dawn runs cards.clear_captions. Beat C guard is already set.
	ls.test_advance_to(ls.DAWN_TIME)
	await steps(5)
	check("(e-safe) caption queue empty after safe_dawn",
		cards.caption_queue.is_empty() and String(cards.caption_line.get("id", "")) == "",
		"queue=%d line=%s" % [cards.caption_queue.size(), cards.caption_line])
	ls.running = false

func _captions_cleared_on_crash() -> void:
	ls.progress = Store.new()
	ls.running = false
	change_scene_to_file(SLICE_SCENE)
	await steps(8)
	var slice: Node = current_scene
	var cards: Control = slice.get_node("HUD/ScreenCards")
	ls.test_hold_clock = true
	ls.test_setup(1, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	await steps(5)
	# Cross 1:40 so Advay takes the keys (crash path).
	ls.test_advance_to(ls.ADVAY_TIME)
	await steps(3)
	check("(e-crash) keys_holder=advay after 1:40", ls.keys_holder == "advay", ls.keys_holder)
	# Cross Beat C so slice._process queues C1/C2 on its next tick.
	ls.test_advance_to(29 * 60 + 26)
	await steps(5)
	check("(e-crash) Beat C C1/C2 queued before dawn",
		cards.caption_queue.size() + (1 if String(cards.caption_line.get("id", "")) in ["C1", "C2"] else 0) >= 1,
		"queue=%d line=%s" % [cards.caption_queue.size(), cards.caption_line])
	# Cross DAWN_TIME: slice._on_dawn_crash runs cards.clear_captions. Beat C guard is already set.
	ls.test_advance_to(ls.DAWN_TIME)
	await steps(5)
	check("(e-crash) caption queue empty after dawn_crash",
		cards.caption_queue.is_empty() and String(cards.caption_line.get("id", "")) == "",
		"queue=%d line=%s" % [cards.caption_queue.size(), cards.caption_line])
	ls.running = false

# --- (f) Advay walks from ADVAY_ARRIVE_FROM to ADVAY_AT_CAR, holds during captions --

func _advay_arrival_walk() -> void:
	ls.progress = Store.new()
	ls.running = false
	change_scene_to_file(SLICE_SCENE)
	await steps(8)
	var slice: Node = current_scene
	var advay: Node3D = slice.get_node("Advay")
	var cards: Control = slice.get_node("HUD/ScreenCards")
	ls.test_hold_clock = true
	ls.test_setup(1, {"KNOW_SELVAM": false, "KNOW_KEYS": false})
	await steps(5)
	# Fire the 1:40 event: advay_arrived handler sets position to ADVAY_ARRIVE_FROM and starts the walk.
	ls.test_advance_to(ls.ADVAY_TIME)
	await steps(2)
	var at_car: Vector3 = ADVAY_AT_CAR
	var arrive_from: Vector3 = ADVAY_ARRIVE_FROM
	check("(f) just after 1:40 Advay is NOT at ADVAY_AT_CAR (he's walking in)",
		advay.position.distance_to(at_car) > 0.1, "pos=%s at_car=%s" % [advay.position, at_car])
	check("(f) just after 1:40 Advay is near ADVAY_ARRIVE_FROM",
		advay.position.distance_to(arrive_from) < 0.5, "pos=%s arrive_from=%s" % [advay.position, arrive_from])
	# Walk takes ~3 real seconds (4.2 m at 1.4 m/s). At --fixed-fps 60, 200 process frames cover ~3.33 s.
	await steps(220)
	check("(f) after the walk-in Advay has reached ADVAY_AT_CAR",
		advay.position.distance_to(at_car) < 0.1, "pos=%s at_car=%s" % [advay.position, at_car])
	# Arrival captions (D4a/b/c, keys crash path) still on the strip: Advay stays at the car for more frames.
	check("(f) arrival captions still on the strip after the walk-in",
		slice._advay_arrival_captions_pending(), "line=%s queue_size=%d" % [cards.caption_line, cards.caption_queue.size()])
	await steps(120)
	check("(f) Advay still at ADVAY_AT_CAR while captions are showing",
		advay.position.distance_to(at_car) < 0.1 and slice._advay_arrival_captions_pending(),
		"pos=%s captions_pending=%s" % [advay.position, slice._advay_arrival_captions_pending()])
	ls.running = false

# --- cleanup ----------------------------------------------------------------------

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
	for dr in dirs:
		DirAccess.remove_absolute(dr)
