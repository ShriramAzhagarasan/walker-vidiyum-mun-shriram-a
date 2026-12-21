extends SceneTree
## SCRIPTED-INPUT capture driver for the A10 walkthrough film (lives in the reel, copied into the isolated
## capture-project; it is NOT part of the game source).
##
## It instantiates the project's real main scene (res://scenes/intro.tscn) and plays only through keyboard
## events (Input.parse_input_event with InputEventKey): arrows + Enter for the menus, W/A/S/D to walk,
## E to talk/advance, W/S for the choice cursor, P to pause, T held for the game's own fast-forward (x8),
## F9 for the GOAP debug view, M/N for the mute toggles, R on the end card. Esc is never sent
## (teach/DEBUGGING.md entry 6). It OBSERVES positions, the clock, focus and state to decide when to press,
## but never teleports, sets the clock, sets state, or calls any test_* API or LoopState method.
##
## Every input and observed event is logged against the rendered frame (t = frame / 30 under --fixed-fps 30)
## to ../capture/<take>-inputs.jsonl. Each route asserts its outcome and prints "CAPTURE OK" (exit 0) or
## "CAPTURE FAIL: <reason>" (exit 1). Routes A and D end with the game's own Quit button.
##
## It refuses to run unless user:// is inside the scratch HOME (so the player's real save is never touched).
##
##   HOME=<scratch-home-film> godot --path capture-project --script res://capture_driver.gd \
##     --write-movie ../capture/<take>.avi --fixed-fps 30 -- take=<take> route=A|B|C|D [probe=<s>]

const FPS := 30.0
const KEYS := {"left": KEY_A, "right": KEY_D, "up": KEY_W, "down": KEY_S, "interact": KEY_E,
	"ff": KEY_T, "pause": KEY_P, "enter": KEY_ENTER, "ui_up": KEY_UP, "ui_down": KEY_DOWN,
	"f9": KEY_F9, "mute_music": KEY_M, "mute_sfx": KEY_N, "restart": KEY_R}
const LINE_HOLD := 3.0
const WALK_TOL := 0.22
const SCRATCH_MARK := "scratch-home-film"
const SLICE_PATH := "res://scenes/slice.tscn"
const INTRO_PATH := "res://scenes/intro.tscn"

var ls: Node
var story: Node
var sound: Node
var slice: Node3D
var hari: Node3D
var cam: Camera3D
var overlay: CanvasLayer
var pause_menu: Control
var cards: Node
var frame := 0
var take := "run"
var route := "A"
var probe_s := -1.0
var log_file: FileAccess
var held := {}
var sustained := {}
var reasserts := 0
var states_seen := {}
var failed := ""
var expected_events: Array = []
var foreign_events := 0
var checks: Array = []                 ## [name, bool, detail]
var _finished := false

class InputMonitor extends Node:
	var driver
	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
	func _input(event: InputEvent) -> void:
		if event is InputEventKey:
			var pair := [event.physical_keycode, event.pressed]
			var i: int = driver.expected_events.find(pair)
			if i >= 0 and not event.echo:
				driver.expected_events.remove_at(i)
				return
			driver.foreign(event)
		elif event is InputEventMouseButton:
			driver.foreign(event)

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("take="):
			take = a.substr(5)
		elif a.begins_with("route="):
			route = a.substr(6)
		elif a.begins_with("probe="):
			probe_s = float(a.substr(6))
	var out_dir := ProjectSettings.globalize_path("res://").path_join("../capture")
	DirAccess.make_dir_recursive_absolute(out_dir)
	log_file = FileAccess.open(out_dir.path_join(take + "-inputs.jsonl"), FileAccess.WRITE)
	# Safety first: the player's real save lives under the real HOME. Refuse to run anywhere else.
	var udir := OS.get_user_data_dir()
	if not SCRATCH_MARK in udir:
		_log("fail", {"reason": "user data dir not in scratch HOME: " + udir})
		print("CAPTURE FAIL: user data dir not in scratch HOME: " + udir)
		quit(1)
		return
	ls = root.get_node("LoopState")
	story = root.get_node("Story")
	sound = root.get_node("SoundBank")
	_connect_observers()
	var monitor := InputMonitor.new()
	monitor.driver = self
	root.add_child(monitor)
	var intro: Node = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(intro)
	current_scene = intro
	process_frame.connect(func() -> void: frame += 1)
	_log("setup", {"route": route, "take": take, "user_data_dir": udir,
		"engine": Engine.get_version_info().string,
		"renderer": ProjectSettings.get_setting("rendering/renderer/rendering_method"),
		"save_before": _save_text()})
	match route:
		"A": _route_a()
		"B": _route_b()
		"C": _route_c()
		"D": _route_d()
		_: _fail("unknown route " + route)

# --- observers (read-only) ------------------------------------------------------

func _connect_observers() -> void:
	ls.loop_started.connect(func(i: int) -> void: _log("loop_started", {"loop": i, "knowledge": ls.knowledge.duplicate(), "notes": ls.notes.duplicate()}))
	ls.phone_buzz.connect(func() -> void: _log("sfx_event", {"id": "phone_buzz"}))
	ls.clue_saved.connect(func(id: String) -> void: _log("sfx_event", {"id": "clue_saved", "clue": id}))
	ls.keys_exchanged.connect(func(f: String, t: String) -> void: _log("sfx_event", {"id": "keys_exchanged", "from": f, "to": t}))
	ls.advay_arrived.connect(func(took: bool) -> void: _log("advay_arrived", {"took_keys": took, "overlay": _overlay_text()}))
	ls.fire_glow.connect(func() -> void: _log("fire_glow", {}))
	ls.dawn_crash.connect(func() -> void: _log("sfx_event", {"id": "dawn_crash"}))
	ls.safe_dawn.connect(func() -> void: _log("sfx_event", {"id": "safe_dawn"}))
	ls.slice_ended.connect(func() -> void: _log("slice_ended", {}))
	ls.pause_changed.connect(func(p: bool) -> void: _log("pause_changed", {"paused": p}))
	story.hari_state_changed.connect(_on_state)
	story.dialogue_line.connect(func(line: Dictionary) -> void: _log("dialogue_line", {"conversation": story.conversation_id, "line": line.get("id", ""), "speaker": line.get("speaker", ""), "text": line.get("text", "")}))
	story.dialogue_closed.connect(func(id: String) -> void: _log("dialogue_closed", {"conversation": id}))

func _on_state(st: String) -> void:
	states_seen[st] = true
	_log("hari_state", {"state": st})

func _clock_text() -> String:
	var total := int(ls.clock_minutes)
	var hour := (total / 60) % 24
	var h12 := hour % 12
	if h12 == 0:
		h12 = 12
	return "%d:%02d %s" % [h12, total % 60, "AM" if hour < 12 else "PM"]

func _hari_ok() -> bool:
	return hari != null and is_instance_valid(hari)

func _log(kind: String, data: Dictionary) -> void:
	var row := {"frame": frame, "t": snappedf(frame / FPS, 0.001), "event": kind,
		"clock": _clock_text() if ls else "", "loop": ls.loop_index if ls else 0,
		"x": snappedf(hari.global_position.x, 0.01) if _hari_ok() else 0.0,
		"z": snappedf(hari.global_position.z, 0.01) if _hari_ok() else 0.0}
	row.merge(data)
	log_file.store_line(JSON.stringify(row))
	log_file.flush()

func _save_text() -> String:
	var p := "user://progress.json"
	return FileAccess.get_file_as_string(p) if FileAccess.file_exists(p) else "<no progress.json>"

func _overlay_text() -> String:
	if overlay == null or not is_instance_valid(overlay):
		return ""
	return ("[visible] " if overlay.visible else "[hidden] ") + str(overlay.label.text)

func _focus_text() -> String:
	var f: Control = root.gui_get_focus_owner()
	if f == null:
		return "<none>"
	if f is Button:
		return "%s (accessibility_name: %s)" % [f.text, f.accessibility_name]
	return f.name

func _check(name: String, ok: bool, detail := "") -> void:
	checks.append([name, ok, detail])
	_log("check", {"name": name, "ok": ok, "detail": detail})
	if not ok:
		_fail("check failed: %s (%s)" % [name, detail])

# --- keyboard -----------------------------------------------------------------------

func _key(name: String, pressed: bool, sustain := true) -> void:
	if held.get(name, false) == pressed:
		return
	held[name] = pressed
	sustained[name] = pressed and sustain
	var e := InputEventKey.new()
	e.physical_keycode = KEYS[name]
	e.keycode = KEYS[name]
	e.pressed = pressed
	expected_events.append([KEYS[name], pressed])
	Input.parse_input_event(e)
	_log("input", {"key": OS.get_keycode_string(KEYS[name]), "pressed": pressed})

func _tap(name: String) -> void:
	_key(name, true, false)
	await _frames(3)
	_key(name, false)
	await _frames(1)

func _release_moves() -> void:
	for k in ["left", "right", "up", "down"]:
		_key(k, false)

func _frames(n: int) -> void:
	for i in n:
		await process_frame
		_observe_cards()
		_reassert()
		_check_probe()

var _last_caption := ""
var _last_crash := false
func _observe_cards() -> void:
	if cards == null or not is_instance_valid(cards):
		return
	var cap: String = str(cards.caption_line.get("id", "")) if cards.caption_time > 0.0 else ""
	if cap != _last_caption:
		_last_caption = cap
		if cap != "":
			_log("caption", {"id": cap, "speaker": cards.caption_line.get("speaker", ""), "text": cards.caption_line.get("text", ""), "overlay": _overlay_text()})
	if cards.crash_shown != _last_crash:
		_last_crash = cards.crash_shown
		_log("crash_card", {"shown": _last_crash})

func _reassert() -> void:
	for name in sustained:
		if sustained[name] and not Input.is_physical_key_pressed(KEYS[name]):
			var e := InputEventKey.new()
			e.physical_keycode = KEYS[name]
			e.keycode = KEYS[name]
			e.pressed = true
			expected_events.append([KEYS[name], true])
			Input.parse_input_event(e)
			reasserts += 1
			_log("input_reassert", {"key": OS.get_keycode_string(KEYS[name]), "pressed": true})

func _secs(s: float) -> void:
	await _frames(int(round(s * FPS)))

func _check_probe() -> void:
	if probe_s > 0.0 and frame >= int(probe_s * FPS) and not _finished:
		_finished = true
		_log("probe_end", {})
		print("PROBE OK frames=%d" % frame)
		quit(0)

func _until(cond: Callable, timeout_s: float, what: String) -> bool:
	var limit := frame + int(timeout_s * FPS)
	while not cond.call():
		if frame > limit:
			_fail("timed out waiting for " + what)
			return false
		if failed != "":
			return false
		await _frames(1)
	return true

func _walk_to(x: float, z: float, what: String) -> void:
	var target := Vector2(x, z)
	var best := INF
	var stuck := 0
	_log("walk_start", {"to": [x, z], "what": what})
	while failed == "":
		var p := Vector2(hari.global_position.x, hari.global_position.z)
		var d := target - p
		if d.length() < WALK_TOL:
			break
		if d.length() < best - 0.02:
			best = d.length()
			stuck = 0
		else:
			stuck += 1
			if stuck > int(4.0 * FPS):
				_release_moves()
				_fail("stuck walking to " + what)
				return
		var r := Vector2(cam.global_basis.x.x, cam.global_basis.x.z).normalized()
		var f := Vector2(-cam.global_basis.z.x, -cam.global_basis.z.z).normalized()
		var dn := d.normalized()
		var ix := dn.dot(r)
		var iy := -dn.dot(f)
		_key("right", ix > 0.38)
		_key("left", ix < -0.38)
		_key("down", iy > 0.38)
		_key("up", iy < -0.38)
		await _frames(1)
	_release_moves()
	_log("walk_end", {"what": what})

## Advance every line of the open conversation with E, holding each line on screen for `hold` seconds.
func _read_dialogue(hold: float) -> void:
	var guard := 0
	while story.dialogue_active and guard < 14 and failed == "":
		await _secs(hold)
		OS.delay_msec(200)            # wall clock past Story.MIN_LINE_SECONDS (headless dry runs are faster than real time)
		var before: int = story.line_index
		var conv: String = story.conversation_id
		await _tap("interact")
		await _frames(2)
		if story.dialogue_active and story.line_index == before and story.conversation_id == conv:
			_fail("E did not advance " + conv)
			return
		guard += 1

func _open_talk(expect: String) -> void:
	OS.delay_msec(450)                # wall clock past Story.INTERACT_COOLDOWN
	await _tap("interact")
	await _frames(2)
	_check("E opened " + expect, story.conversation_id == expect and story.dialogue_active,
		"got %s active=%s" % [story.conversation_id, story.dialogue_active])

func foreign(event: InputEvent) -> void:
	foreign_events += 1
	_log("foreign_input", {"event": event.as_text()})
	_fail("foreign input reached the game: " + event.as_text())

func _fail(reason: String) -> void:
	if failed == "":
		failed = reason
		_log("fail", {"reason": reason})
		_finish()

# --- scene helpers ---------------------------------------------------------------------

func _scene_path() -> String:
	return current_scene.scene_file_path if current_scene != null and is_instance_valid(current_scene) else ""

func _bind_slice() -> void:
	await _until(func() -> bool: return _scene_path() == SLICE_PATH, 60.0, "slice scene")
	if failed != "":
		return
	await _frames(3)                  # nodes added in slice._ready() exist after a few frames (DEBUGGING.md 7)
	slice = current_scene
	hari = slice.get_node("Hari")
	cam = slice.get_node("CameraRig/Camera")
	overlay = null
	pause_menu = null
	for c in slice.get_children():
		if c is CanvasLayer and c.get_script() and c.get_script().resource_path.ends_with("goap_debug_overlay.gd"):
			overlay = c
	for c in slice.get_node("HUD").get_children():
		if c.get_script() and c.get_script().resource_path.ends_with("pause_menu.gd"):
			pause_menu = c
	cards = slice.get_node("HUD/ScreenCards")
	_check("slice has GOAP overlay and pause menu", overlay != null and pause_menu != null)
	_check("not paused on the slice's first frames", not paused, "paused=%s" % paused)
	_log("scene", {"scene": "slice", "loop": ls.loop_index, "knowledge": ls.knowledge.duplicate(), "notes": ls.notes.duplicate()})

func _title_state() -> Dictionary:
	var intro: Node = current_scene
	var box: Node = intro.get_node_or_null("MenuBox")
	var buttons := []
	if box:
		for b in box.get_children():
			if b is Button:
				buttons.append({"text": b.text, "visible": b.visible, "accessibility_name": b.accessibility_name})
	var warn: Label = intro.get_node_or_null("WarningLabel")
	var hint: Label = intro.get_node_or_null("ControlsLabel")
	return {"buttons": buttons, "focus": _focus_text(), "warning": warn.text if warn and warn.visible else "",
		"controls_hint": hint.text if hint and hint.visible else ""}

func _bind_title() -> void:
	await _until(func() -> bool: return _scene_path() == INTRO_PATH, 30.0, "title scene")
	await _frames(4)                  # focus is grabbed deferred
	var st := _title_state()
	_log("title", st)

## Revision 5 story beats are captions on the clock: stop fast-forward 5 game minutes before the event, let it
## happen at 1x, and wait until its caption lines have played (or the night has ended), as a reading player would.
func _story_stop(event_min: float, label: String) -> void:
	_log("route", {"step": "story beat " + label})
	_key("ff", true)
	await _until(func() -> bool: return ls.clock_minutes >= event_min - 5.0 or ls.phase != ls.Phase.NIGHT, 90.0, label + " minus 5 min")
	_key("ff", false)
	await _until(func() -> bool: return ls.clock_minutes >= event_min or ls.phase != ls.Phase.NIGHT, 12.0, label)
	await _frames(3)
	await _until(func() -> bool: return (cards.caption_time <= 0.0 and cards.caption_queue.is_empty()) or ls.phase != ls.Phase.NIGHT, 60.0, label + " captions done")
	await _secs(0.8)
	_log("route", {"step": "story beat done " + label})

func _toggle_f9(want: bool) -> void:
	await _tap("f9")
	await _frames(2)
	_check("F9 overlay visible == %s" % want, overlay.visible == want, _overlay_text())
	_log("overlay", {"text": _overlay_text()})

func _pause_open() -> void:
	await _tap("pause")
	await _frames(3)
	_check("P opened the pause menu", paused and pause_menu.visible, "paused=%s visible=%s" % [paused, pause_menu.visible])
	_log("focus", {"focus": _focus_text()})
	_check("pause menu focus on Resume", _focus_text().begins_with("Resume"), _focus_text())

func _focus_step(key: String, expect_prefix: String, hold: float) -> void:
	await _tap(key)
	await _frames(2)
	_log("focus", {"focus": _focus_text()})
	_check("focus -> " + expect_prefix, _focus_text().begins_with(expect_prefix), _focus_text())
	await _secs(hold)

# --- routes ------------------------------------------------------------------------------

## Launch A: fresh scratch HOME. Title (New night / Quit; no save), comic, loop 1 (call, Krishna, mute keys,
## pause menu focus + Resume, fast-forward, F9 at midnight, overhear, Advay takes the keys, crash), loop 2
## (wake-up, Restart night from the pause menu, the repeat call), Quit to title (Continue — night 2), Quit.
func _route_a() -> void:
	await _frames(2)
	await _bind_title()
	var st := _title_state()
	_check("title: no save, Continue hidden", st.buttons.size() == 3 and not st.buttons[1].visible, str(st.buttons))
	_check("title focus on New night", st.focus.begins_with("New night"), st.focus)
	_check("controls hint shown", st.controls_hint != "", st.controls_hint)
	await _secs(5.5)
	await _focus_step("ui_down", "Quit", 2.5)
	await _focus_step("ui_up", "New night", 2.0)
	_log("route", {"step": "Enter on New night -> motion comic (panels run on their own timers)"})
	await _tap("enter")
	await _frames(2)
	_check("comic started", current_scene.get("_phase") == "panels", str(current_scene.get("_phase")))
	await _until(func() -> bool: return current_scene.get("_index") == 3, 40.0, "comic panel 4")
	await _secs(3.0)
	_log("route", {"step": "Enter on the last panel -> 'wakes up at 8 PM. Again.'"})
	await _tap("enter")
	await _bind_slice()
	if failed != "":
		return
	_check("loop 1 at 8 PM", ls.loop_index == 1 and int(ls.clock_minutes) == ls.NIGHT_START)
	_log("save", {"text": _save_text()})
	_log("route", {"step": "loop 1: Amma's 8 PM call"})
	await _read_dialogue(LINE_HOLD)
	await _secs(1.0)

	_log("route", {"step": "loop 1: walk to Krishna, mute toggles on the way, talk"})
	await _walk_to(10.5, 1.2, "toward Krishna")
	await _tap("mute_music")
	await _secs(1.6)
	await _tap("mute_music")
	await _secs(0.6)
	await _tap("mute_sfx")
	await _secs(1.4)
	await _tap("mute_sfx")
	await _walk_to(14.3, 1.0, "Krishna")
	await _secs(0.8)
	await _open_talk("krishna_ambient")
	await _read_dialogue(3.2)
	await _secs(0.8)

	_log("route", {"step": "loop 1: pause menu, keyboard focus, Resume"})
	await _pause_open()
	await _secs(1.6)
	await _focus_step("ui_down", "Restart night", 1.1)
	await _focus_step("ui_down", "Quit to title", 1.1)
	await _focus_step("ui_up", "Restart night", 0.8)
	await _focus_step("ui_up", "Resume", 1.0)
	await _tap("enter")
	await _frames(3)
	_check("Resume unpaused", not paused and not pause_menu.visible)
	await _secs(0.8)

	_log("route", {"step": "loop 1: walk to Lakshmi aunty and talk"})
	await _walk_to(17.3, -2.3, "Lakshmi aunty")
	await _secs(0.6)
	await _open_talk("lakshmi_talk")
	await _read_dialogue(3.4)
	await _secs(0.6)
	_log("route", {"step": "loop 1: mid deck"})
	await _walk_to(13.5, 1.2, "mid deck")
	await _secs(0.5)
	await _story_stop(22 * 60 + 30, "loop 1 10:30 PM")
	_log("route", {"step": "loop 1: hold T mid deck, release at 11:50 PM"})
	_key("ff", true)
	await _until(func() -> bool: return ls.clock_minutes >= 23 * 60 + 50, 40.0, "11:50 PM")
	_key("ff", false)
	await _secs(0.4)
	await _toggle_f9(true)
	_check("overlay: no plan before midnight", ls.advay_ai.goal_id() == "", ls.advay_ai.goal_id())
	await _until(func() -> bool: return ls.clock_minutes >= ls.ADVAY_PLAN_TIME, 10.0, "midnight")
	await _frames(2)
	_log("overlay", {"text": _overlay_text()})
	_check("midnight plan Walk > Demand > Drive, cost 4", " > ".join(ls.advay_ai.plan_names()) == "WalkToCar > DemandKeysFromMani > Drive" and int(ls.advay_ai.plan_cost()) == 4, _overlay_text())
	await _secs(13.5)                         # Rev 4 Beat 1: the four midnight captions (4 x 3.2 s) at 1x
	_log("route", {"step": "loop 1: walk to Manikandan at the SUV, then hold T, release at 1:21 AM"})
	await _walk_to(5.4, 0.5, "Manikandan")
	_key("ff", true)
	await _until(func() -> bool: return ls.clock_minutes >= 25 * 60 + 21, 20.0, "1:21 AM")
	_key("ff", false)
	_check("fast-forward stopped before 1:40", ls.clock_minutes < ls.ADVAY_TIME, _clock_text())
	await _secs(1.0)
	_log("route", {"step": "loop 1: overhear the Selvam call"})
	await _open_talk("mani_overhear")
	await _read_dialogue(4.2)
	await _until(func() -> bool: return ls.knowledge.KNOW_SELVAM, 5.0, "KNOW_SELVAM")
	_log("save", {"text": _save_text()})
	_log("route", {"step": "loop 1: wait at 1x for 1:40, Advay takes the keys"})
	await _until(func() -> bool: return ls.clock_minutes >= ls.ADVAY_TIME, 20.0, "1:40 AM")
	await _frames(1)
	_check("1:40 loop 1: keys to Advay", ls.keys_holder == "advay" and ls.advay_ai.departure_committed, ls.keys_holder)
	_log("overlay", {"text": _overlay_text()})
	await _secs(10.5)
	await _toggle_f9(false)
	await _secs(1.0)

	_log("route", {"step": "loop 1: hold T on the deck, story beats at 4:45 and 5:25 at 1x, then dawn at 1x"})
	_key("ff", true)
	await _walk_to(13.5, 1.2, "mid deck")
	await _story_stop(28 * 60 + 45, "loop 1 4:45 AM")
	await _story_stop(29 * 60 + 25, "loop 1 5:25 AM")
	_log("route", {"step": "loop 1: dawn at 1x"})
	await _until(func() -> bool: return ls.phase == ls.Phase.CRASH, 30.0, "dawn crash")
	await _until(func() -> bool: return ls.loop_index == 2, 8.0, "loop 2")
	if failed != "":
		return
	_check("loop 2 keeps both clues", ls.knowledge.KNOW_SELVAM and ls.knowledge.KNOW_KEYS, str(ls.knowledge))
	_log("save", {"text": _save_text()})

	_log("route", {"step": "loop 2: wake-up, then Restart night from the pause menu mid-call"})
	await _until(func() -> bool: return story.dialogue_active, 5.0, "repeat call")
	await _secs(9.0)
	await _pause_open()
	await _secs(1.0)
	await _focus_step("ui_down", "Restart night", 1.2)
	await _tap("enter")
	await _frames(3)
	_check("Restart night: same loop, 8 PM, unpaused", ls.loop_index == 2 and int(ls.clock_minutes) == ls.NIGHT_START and not paused, "loop %d %s" % [ls.loop_index, _clock_text()])
	await _read_dialogue(2.4)
	await _secs(4.0)                          # Rev 4 Beat 3: Hari's loop-2 thought caption (3.2 s)

	_log("route", {"step": "loop 2: pause, Quit to title"})
	await _pause_open()
	await _secs(0.8)
	await _focus_step("ui_down", "Restart night", 0.8)
	await _focus_step("ui_down", "Quit to title", 1.0)
	await _tap("enter")
	await _bind_title()
	st = _title_state()
	_check("title shows Continue — night 2 with focus", st.buttons[1].visible and st.buttons[1].text == "Continue — night 2" and st.focus.begins_with("Continue — night 2"), str(st))
	_log("save", {"text": _save_text()})
	await _secs(3.5)
	await _focus_step("ui_down", "Quit", 1.2)
	_quit_via_game()

## Launch B: second process, same scratch HOME. Title shows Continue — night 2; Continue; loop 2 with the clues
## kept; F9; midnight plan; Ask about Selvam; 1:40 refusal and replan; sulk; safe dawn; end card.
func _route_b() -> void:
	await _frames(2)
	await _bind_title()
	var st := _title_state()
	_check("relaunch: Continue — night 2 focused", st.buttons[1].visible and st.focus.begins_with("Continue — night 2"), str(st))
	await _secs(7.0)
	_log("route", {"step": "Enter on Continue -> loop 2 at 8 PM, no comic"})
	await _tap("enter")
	await _bind_slice()
	if failed != "":
		return
	_check("continued loop 2 with both clues and notes", ls.loop_index == 2 and ls.knowledge.KNOW_SELVAM and ls.knowledge.KNOW_KEYS and ls.notes.size() == 2, "%s %s" % [ls.knowledge, ls.notes])
	await _read_dialogue(2.4)
	await _secs(0.8)
	await _toggle_f9(true)
	await _secs(1.5)
	_log("route", {"step": "loop 2: walk to Disha near the gate and talk"})
	await _walk_to(3.0, 2.2, "Disha")
	await _secs(0.6)
	await _open_talk("disha_talk")
	await _read_dialogue(3.4)
	await _secs(0.6)
	_log("route", {"step": "loop 2: hold T, walk mid deck, release before midnight"})
	_key("ff", true)
	await _walk_to(13.5, 1.2, "mid deck")
	await _story_stop(22 * 60 + 30, "loop 2 10:30 PM")
	_key("ff", true)
	await _until(func() -> bool: return ls.clock_minutes >= 23 * 60 + 56, 40.0, "11:56 PM")
	_key("ff", false)
	await _until(func() -> bool: return ls.clock_minutes >= ls.ADVAY_PLAN_TIME, 10.0, "midnight")
	await _frames(2)
	_log("overlay", {"text": _overlay_text()})
	_check("loop 2 midnight plan is the same as loop 1 (he can't see loyalty)", " > ".join(ls.advay_ai.plan_names()) == "WalkToCar > DemandKeysFromMani > Drive", _overlay_text())
	await _secs(13.5)                         # the midnight captions again
	_log("route", {"step": "loop 2: walk to Manikandan at the SUV"})
	await _walk_to(5.4, 0.5, "Manikandan")
	await _secs(0.4)
	_log("route", {"step": "loop 2: Ask about Selvam"})
	await _open_talk("mani_choice")
	await _secs(2.5)
	await _tap("down")
	await _secs(1.2)
	await _tap("up")
	await _secs(1.3)
	_check("cursor on Ask about Selvam", story.choice_index == 0, str(story.choice_index))
	OS.delay_msec(200)
	await _tap("interact")
	await _frames(2)
	_check("ask opened", story.conversation_id == "mani_ask_selvam", story.conversation_id)
	await _read_dialogue(3.0)
	await _until(func() -> bool: return ls.keys_holder == "manikandan", 5.0, "keys to Manikandan")
	await _frames(2)
	_log("overlay", {"text": _overlay_text()})
	_check("plan unchanged after the ask (no replan)", ls.advay_ai.replans == 1, "replans=%d" % ls.advay_ai.replans)
	_log("save", {"text": _save_text()})
	await _secs(4.0)
	_log("route", {"step": "loop 2: hold T to 1:36, then 1:40 at 1x (refused, replan, sulk)"})
	_key("ff", true)
	await _until(func() -> bool: return ls.clock_minutes >= 25 * 60 + 36, 20.0, "1:36 AM")
	_key("ff", false)
	await _until(func() -> bool: return ls.clock_minutes >= ls.ADVAY_TIME, 10.0, "1:40 AM")
	await _frames(1)
	_log("overlay", {"text": _overlay_text()})
	_check("1:40 loop 2: keys stay, replanned to save_face", ls.keys_holder == "manikandan" and ls.advay_ai.goal_id() == "save_face" and not ls.advay_ai.departure_committed, _overlay_text())
	await _secs(11.0)
	await _toggle_f9(false)
	await _secs(0.8)
	_log("route", {"step": "loop 2: walk mid deck, story beats at 4:45 and 5:25 at 1x, dawn at 1x"})
	await _walk_to(13.5, 1.2, "mid deck")
	await _story_stop(28 * 60 + 45, "loop 2 4:45 AM")
	await _story_stop(29 * 60 + 25, "loop 2 5:25 AM")
	_log("route", {"step": "loop 2: dawn at 1x"})
	await _until(func() -> bool: return ls.phase == ls.Phase.SAFE_DAWN, 30.0, "safe dawn")
	await _until(func() -> bool: return ls.is_ended(), 8.0, "end card")
	await _frames(2)
	_log("save", {"text": _save_text()})
	_check("save marks completed", "\"completed\":true" in _save_text().replace(" ", ""), _save_text())
	await _secs(5.0)
	_finish()

## Launch C: third process. Title shows "Replay from the last night"; replay loop 2 quickly (a returning player
## taps through the repeat call); ask; fast-forward to a safe dawn; R on the end card starts a new night.
func _route_c() -> void:
	await _frames(2)
	await _bind_title()
	var st := _title_state()
	_check("relaunch after a safe dawn: Replay from the last night", st.buttons[1].visible and st.buttons[1].text == "Replay from the last night" and st.focus.begins_with("Replay"), str(st))
	await _secs(6.5)
	await _tap("enter")
	await _bind_slice()
	if failed != "":
		return
	_check("replay starts loop 2 with clues", ls.loop_index == 2 and ls.knowledge.KNOW_SELVAM and ls.knowledge.KNOW_KEYS)
	await _read_dialogue(1.0)
	await _walk_to(5.4, 0.5, "Manikandan")
	await _open_talk("mani_choice")
	await _secs(1.2)
	OS.delay_msec(200)
	await _tap("interact")
	await _frames(2)
	_check("ask opened", story.conversation_id == "mani_ask_selvam", story.conversation_id)
	await _read_dialogue(1.2)
	await _secs(1.0)
	_key("ff", true)
	await _until(func() -> bool: return ls.clock_minutes >= 29 * 60 + 44, 40.0, "5:44 AM")
	_key("ff", false)
	await _until(func() -> bool: return ls.phase == ls.Phase.SAFE_DAWN, 10.0, "safe dawn")
	await _until(func() -> bool: return ls.is_ended(), 8.0, "end card")
	await _secs(3.5)
	_log("route", {"step": "R on the end card: new night"})
	await _tap("restart")
	await _frames(3)
	_check("R started a new night at loop 1", ls.loop_index == 1 and not ls.is_ended() and not ls.knowledge.KNOW_SELVAM, "loop %d" % ls.loop_index)
	_log("save", {"text": _save_text()})
	await _secs(4.0)
	_finish()

## Launch D: the save file was overwritten with invalid JSON before launch (setup step in run_capture.sh,
## outside the game). Title shows the corrupt-save warning, Continue hidden; Quit.
func _route_d() -> void:
	await _frames(2)
	await _bind_title()
	var st := _title_state()
	_check("corrupt save: warning shown, Continue hidden", st.warning != "" and not st.buttons[1].visible, str(st))
	await _secs(7.5)
	await _focus_step("ui_down", "Quit", 2.0)
	_quit_via_game()

## Press the game's own Quit button. The summary is written first, because the game ends the process.
func _quit_via_game() -> void:
	if failed != "":
		return
	_write_summary(true)
	print("CAPTURE OK (quitting through the game's Quit button) frames=%d seconds=%.2f" % [frame, frame / FPS])
	await _tap("enter")
	await _secs(2.0)
	_fail("the game's Quit button did not end the process")

func _write_summary(quitting: bool) -> void:
	_log("summary", {"route": route, "counts": sound.trigger_counts.duplicate(), "states_seen": states_seen.keys(),
		"ended": ls.is_ended(), "failed": failed, "foreign_events": foreign_events, "reasserts": reasserts,
		"unmatched_driver_events": expected_events.size(), "checks_passed": checks.filter(func(c): return c[1]).size(),
		"checks_total": checks.size(), "quitting_via_game": quitting, "save_after": _save_text()})

func _finish() -> void:
	if _finished:
		return
	_finished = true
	for k in held.keys():
		_key(k, false)
	_write_summary(false)
	if failed == "":
		print("CAPTURE OK frames=%d seconds=%.2f checks=%d" % [frame, frame / FPS, checks.size()])
		quit(0)
	else:
		print("CAPTURE FAIL: " + failed)
		quit(1)
