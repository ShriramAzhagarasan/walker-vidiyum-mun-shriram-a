extends Control
## Title screen + intro "motion comic" (Shriram's request, 2026-10-07): generated stills with slow
## camera moves and story captions, then a cut to the game at 8 PM. The title now shows the A10
## run-2 front door: real Buttons (New night / Continue / Quit) with focus set in code and a
## controls hint listing the play keys. The motion comic itself still plays for "New night"; it is
## skipped for "Continue".
## Enter / E / Space: on title, press the focused Button; on a panel, go to the next one.  Esc: skip.

const ScreenCards = preload("res://ui/screen_cards.gd")
const InputSetup = preload("res://logic/input_setup.gd")
const SLICE := "res://scenes/slice.tscn"
const PANEL_SECONDS := 6.5
const FADE := 0.9
## [image, caption, english-or-empty, camera move: start zoom, end zoom, pan from, pan to (fractions)]
const PANELS := [
	["res://assets/art/intro/intro_1.png", "East Coast Road, Chennai.", "The last night before the beach goes back to the people.", 1.0, 1.12, Vector2(0.5, 0.5), Vector2(0.56, 0.44)],
	["res://assets/art/intro/intro_2.png", "Vastav's father fenced off the sand,", "and the rock the fishermen have always prayed to.", 1.12, 1.0, Vector2(0.45, 0.55), Vector2(0.5, 0.5)],
	["res://assets/art/intro/intro_3.png", "Hari came for one thing: a referral.", "He told Amma he was at Krish's place, studying.", 1.0, 1.1, Vector2(0.4, 0.5), Vector2(0.55, 0.5)],
	["res://assets/art/intro/intro_4.png", "At dawn, something terrible happens on ECR.", "", 1.0, 1.25, Vector2(0.5, 0.5), Vector2(0.5, 0.5)],
]
const MUSIC := "res://assets/audio/music/gaana_loop.ogg"
const DAWN_SFX := "res://assets/audio/sfx/dawn_crash.ogg"

var _phase := "title"            ## title -> panels -> outro -> (scene change)
var _index := 0
var _t := 0.0
var _textures: Array = []
var _tamil: Font
var _music: AudioStreamPlayer
var _sfx: AudioStreamPlayer
var _leaving := false
# A10 run 2 — title menu built in code as children of this Control.
var _menu_box: VBoxContainer
var _new_night_button: Button
var _continue_button: Button
var _quit_button: Button
var _warning_label: Label
var _controls_label: Label

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_tamil = ScreenCards.make_tamil_font()
	for p in PANELS:
		_textures.append(load(p[0]) if ResourceLoader.exists(p[0]) else null)
	# A10 Part C: only the real title sets the real save path. Tests may inject a path on
	# LoopState.progress before adding this scene; we respect that and never overwrite it.
	if LoopState.progress.path.is_empty():
		LoopState.progress.path = "user://progress.json"
	LoopState.refresh_progress()
	_build_menu()
	_music = _player(MUSIC, "Music", -9.0)
	_sfx = _player(DAWN_SFX, "SFX", -4.0)
	if _music.stream is AudioStreamOggVorbis:
		_music.stream.loop = true
	_music.play()

func _player(path: String, bus: String, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	p.volume_db = db
	if ResourceLoader.exists(path):
		p.stream = load(path)
	add_child(p)
	return p

func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.keycode == KEY_ESCAPE:
		# A10 run 3: Esc on the title must not clear or overwrite a continuable save (HANDOFF.md
		# gate finding after runs 2/2b). "Skip" is only valid once a choice has moved past the
		# title — in panels or outro Esc still skips straight to the slice.
		if _phase != "title":
			_go_to_game()
	elif k.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E]:
		# On the title, the focused Button handles Enter/Space via ui_accept; we don't intercept.
		if _phase == "panels":
			_next_panel()
		elif _phase == "outro":
			_go_to_game()

func _build_menu() -> void:
	var size_v := get_viewport_rect().size
	_menu_box = VBoxContainer.new()
	_menu_box.name = "MenuBox"
	_menu_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_menu_box.add_theme_constant_override("separation", 8)
	_menu_box.position = Vector2(size_v.x * 0.5 - 140.0, size_v.y * 0.56)
	_menu_box.size = Vector2(280, 150)
	add_child(_menu_box)

	_new_night_button = _make_button("New night", "Start a new night", "Clears saved progress and plays the opening comic before loop 1 begins.")
	_continue_button = _make_button("Continue", "Continue the saved night", "Loads the saved loop and starts it at 8 PM. Hidden when no save can be continued.")
	_quit_button = _make_button("Quit", "Quit the game", "Closes the window and ends the session.")
	_menu_box.add_child(_new_night_button)
	_menu_box.add_child(_continue_button)
	_menu_box.add_child(_quit_button)

	_warning_label = Label.new()
	_warning_label.name = "WarningLabel"
	_warning_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_warning_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_warning_label.add_theme_font_size_override("font_size", 14)
	_warning_label.modulate = Color(1.0, 0.85, 0.7, 0.95)
	# Run 7b: y=0.48 drew over "Before Dawn" (size_v.y*0.36 + 108). Move below the menu box
	# (menu top y=size_v.y*0.56, height 150) and above the controls hint at y=size_v.y*0.92.
	_warning_label.position = Vector2(size_v.x * 0.5 - 300.0, size_v.y * 0.80)
	_warning_label.size = Vector2(600, 40)
	add_child(_warning_label)

	_controls_label = Label.new()
	_controls_label.name = "ControlsLabel"
	_controls_label.text = _controls_hint()
	_controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_controls_label.add_theme_font_size_override("font_size", 14)
	_controls_label.modulate = Color(1, 1, 1, 0.65)
	_controls_label.position = Vector2(0.0, size_v.y * 0.92)
	_controls_label.size = Vector2(size_v.x, 20)
	add_child(_controls_label)

	_new_night_button.pressed.connect(_on_new_night_pressed)
	_continue_button.pressed.connect(_on_continue_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)

	_refresh_menu()

func _make_button(text: String, accessible_name: String, accessible_description: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(240, 36)
	b.accessibility_name = accessible_name
	b.accessibility_description = accessible_description
	return b

## Build the hint line from the same action names controls.gd reads, so it stays in sync with the bindings.
func _controls_hint() -> String:
	var want := [
		["Walk", "move_left", "move_up", "move_down", "move_right"],
		["Talk", "interact"],
		["Fast-forward (hold)", "fast_forward"],
		["Pause", "pause"],
		["Mute music", "mute_music"],
		["Mute sfx", "mute_sfx"],
	]
	var parts: Array[String] = []
	for row in want:
		var keys: Array[String] = []
		for i in range(1, row.size()):
			var action: String = row[i]
			if not InputMap.has_action(action):
				continue
			for ev in InputMap.action_get_events(action):
				var key_ev := ev as InputEventKey
				if key_ev == null:
					continue
				var label: String = OS.get_keycode_string(key_ev.physical_keycode)
				if label != "" and not (label in keys):
					keys.append(label)
		if not keys.is_empty():
			parts.append("%s: %s" % [row[0], " / ".join(keys)])
	return "   ·   ".join(parts)

func _refresh_menu() -> void:
	# Continue button text and visibility reflect the save file.
	if LoopState.can_continue():
		_continue_button.visible = true
		_continue_button.disabled = false
		if LoopState.continuable_completed():
			_continue_button.text = "Replay from the last night"
			_continue_button.accessibility_name = "Replay from the last night"
		else:
			_continue_button.text = "Continue — night %d" % LoopState.continuable_loop()
			_continue_button.accessibility_name = "Continue — night %d" % LoopState.continuable_loop()
	else:
		_continue_button.visible = false
	# Warning label: Part C outcomes + sticky unwritable warning from a failed save.
	var status: String = LoopState.progress.last_status
	var warn := ""
	if status == "corrupt":
		warn = "Saved progress couldn't be read, starting fresh."
	elif status == "newer":
		warn = "Progress was saved by a newer version. Saving is disabled for this session."
	elif LoopState.progress.unwritable_warned:
		warn = "Progress couldn't be saved."
	_warning_label.text = warn
	_warning_label.visible = warn != ""
	# Focus: Continue when it's there, else New night.
	var target: Button = _continue_button if _continue_button.visible else _new_night_button
	target.grab_focus.call_deferred()

func _menu_visible(v: bool) -> void:
	if _menu_box == null:
		return
	_menu_box.visible = v
	_warning_label.visible = v and _warning_label.text != ""
	_controls_label.visible = v

func _on_new_night_pressed() -> void:
	# Clear the save upfront so the panels play against a fresh file; slice.gd then starts loop 1.
	LoopState.progress.clear()
	_start_panels()

func _on_continue_pressed() -> void:
	if not LoopState.continue_saved():
		# Save read as missing / corrupt / newer between refresh and press: refresh and bail out.
		LoopState.refresh_progress()
		_refresh_menu()
		return
	# Skip the comic: the night is already running; go straight to the slice.
	_leaving = true
	_menu_visible(false)
	_music.stop()
	get_tree().change_scene_to_file(SLICE)

func _on_quit_pressed() -> void:
	get_tree().quit()

func _start_panels() -> void:
	_phase = "panels"
	_index = 0
	_t = 0.0
	_menu_visible(false)

func _next_panel() -> void:
	_index += 1
	_t = 0.0
	if _index == 3 and _sfx.stream:                 # the dawn panel: the music cuts, the highway takes over
		_music.stop()
		_sfx.play()
	if _index >= PANELS.size():
		_phase = "outro"
		_music.stop()

func _go_to_game() -> void:
	if _leaving:
		return
	_leaving = true
	get_tree().change_scene_to_file(SLICE)

func _process(delta: float) -> void:
	_t += delta
	if _phase == "panels" and _t >= PANEL_SECONDS:
		_next_panel()
	elif _phase == "outro" and _t >= 3.2:
		_go_to_game()
	queue_redraw()

func _draw() -> void:
	var size_v := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, size_v), Color.BLACK)
	if _phase == "title":
		_draw_image(_textures[0], 1.04 + 0.02 * sin(_t * 0.3), Vector2(0.5, 0.5), 0.45)
		_center(_tamil, "விடியும் முன்", size_v.y * 0.36, 86, Color(1, 0.92, 0.8))
		_center(_tamil, "VIDIYUM MUN", size_v.y * 0.36 + 70, 34, Color(1, 1, 1, 0.92))
		_center(_tamil, "Before Dawn", size_v.y * 0.36 + 108, 20, Color(0.85, 0.85, 0.95, 0.85))
		# The "Press Enter to begin" line and the key hint were replaced by the A10 title menu
		# (New night / Continue / Quit Buttons and the controls Label beneath them).
	elif _phase == "panels":
		var p: Array = PANELS[_index]
		var k := clampf(_t / PANEL_SECONDS, 0.0, 1.0)
		var alpha := clampf(minf(_t / FADE, (PANEL_SECONDS - _t) / FADE), 0.0, 1.0)
		_draw_image(_textures[_index], lerpf(p[3], p[4], k), p[5].lerp(p[6], k), alpha)
		var ca := clampf((_t - 0.8) / 0.8, 0.0, 1.0) * alpha
		draw_rect(Rect2(0, size_v.y - 130, size_v.x, 130), Color(0, 0, 0, 0.55 * ca))
		_center(_tamil, p[1], size_v.y - 78, 28, Color(1, 1, 1, ca))
		if p[2] != "":
			_center(_tamil, p[2], size_v.y - 40, 20, Color(0.88, 0.88, 0.94, ca))
		_center(_tamil, "Enter: next  ·  Esc: skip", 26, 12, Color(1, 1, 1, 0.35))
	else:
		var a := clampf(_t / 0.8, 0.0, 1.0)
		_center(_tamil, "…and Hari wakes up at 8 PM.", size_v.y * 0.46, 30, Color(1, 1, 1, a))
		_center(_tamil, "Again.", size_v.y * 0.46 + 44, 30, Color(1, 0.85, 0.7, clampf((_t - 1.0) / 0.6, 0.0, 1.0)))

func _draw_image(tex: Texture2D, zoom: float, focus: Vector2, alpha: float) -> void:
	var size_v := get_viewport_rect().size
	if tex == null:
		draw_rect(Rect2(Vector2.ZERO, size_v), Color(0.1, 0.1, 0.2, alpha))
		return
	var tsize := tex.get_size()
	var cover := maxf(size_v.x / tsize.x, size_v.y / tsize.y) * zoom
	var dsize := tsize * cover
	var pos := size_v / 2.0 - (dsize * focus)
	pos.x = clampf(pos.x, size_v.x - dsize.x, 0.0)
	pos.y = clampf(pos.y, size_v.y - dsize.y, 0.0)
	draw_texture_rect(tex, Rect2(pos, dsize), false, Color(1, 1, 1, alpha))

func _center(font: Font, text: String, y: float, size_px: int, color: Color) -> void:
	var w := get_viewport_rect().size.x
	draw_string(font, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, w, size_px, color)
