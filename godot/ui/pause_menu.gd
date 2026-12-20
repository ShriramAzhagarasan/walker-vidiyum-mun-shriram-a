extends Control
## A10 Part H run 2: Control-based pause menu, replacing the drawn PAUSED overlay in screen_cards.gd.
## Real Button nodes (Resume / Restart night / Quit to title) with focus on Resume when it opens.
## Keyboard navigation uses Godot's built-in ui_up / ui_down / ui_accept. Esc and P still toggle
## pause through controls.gd; this menu only reacts to LoopState.pause_changed.

const INTRO_SCENE := "res://scenes/intro.tscn"

var resume_button: Button
var restart_button: Button
var quit_button: Button

func _ready() -> void:
	# The menu must respond while the tree is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Run 7b: set_anchors_preset(FULL_RECT) alone kept the Control at size (0, 0) because
	# _ready runs with the default (0,0,0,0) rect; the preset's anchors applied but the
	# offsets stayed at the pre-preset values. set_anchors_and_offsets_preset forces both,
	# and that is enough: with full-rect anchors + zero offsets, the Control fills the
	# parent viewport on every layout pass. Run 9: setting `size` here while the opposite
	# anchors differ raised the "size overridden after _ready()" warning; the preset is
	# authoritative, so we drop the belt-and-braces stamp.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build()
	LoopState.pause_changed.connect(_on_pause_changed)

func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.02, 0.06, 0.65)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	var box := VBoxContainer.new()
	box.name = "VBox"
	# Run 7b: PRESET_CENTER alone (without KEEP_SIZE/MINSIZE) would keep the current (0,0,0,0)
	# rect, parking the top-left at the viewport centre. Grow both directions so the box
	# stays centred around the viewport centre as its content sets its minimum size.
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	add_child(box)

	var title := Label.new()
	title.text = "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	box.add_child(title)

	resume_button = _make_button("Resume", "Resume the night", "Continues the current loop at the current time.")
	restart_button = _make_button("Restart night", "Restart the current loop", "Restarts the current loop at 8 PM. Loop number stays the same.")
	quit_button = _make_button("Quit to title", "Quit to the title screen", "Unpauses and goes back to the title menu.")
	box.add_child(resume_button)
	box.add_child(restart_button)
	box.add_child(quit_button)

	var hint := Label.new()
	hint.text = "M  music      N  sfx      hold T  fast-forward      P / Esc  resume"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 14)
	hint.modulate = Color(1, 1, 1, 0.75)
	box.add_child(hint)

	resume_button.pressed.connect(_on_resume)
	restart_button.pressed.connect(_on_restart)
	quit_button.pressed.connect(_on_quit_to_title)

	# Explicit focus neighbours, so Down / Up wrap through the three choices.
	resume_button.focus_neighbor_bottom = resume_button.get_path_to(restart_button)
	restart_button.focus_neighbor_top = restart_button.get_path_to(resume_button)
	restart_button.focus_neighbor_bottom = restart_button.get_path_to(quit_button)
	quit_button.focus_neighbor_top = quit_button.get_path_to(restart_button)

func _make_button(text: String, accessible_name: String, accessible_description: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(240, 36)
	b.accessibility_name = accessible_name
	b.accessibility_description = accessible_description
	return b

func _on_pause_changed(is_paused: bool) -> void:
	visible = is_paused
	if is_paused and resume_button:
		resume_button.grab_focus.call_deferred()

func _on_resume() -> void:
	LoopState.set_paused(false)

func _on_restart() -> void:
	LoopState.set_paused(false)
	LoopState.restart_current_loop()

func _on_quit_to_title() -> void:
	LoopState.set_paused(false)
	LoopState.running = false                       # so the title's "New night" / "Continue" don't skip begin_slice
	get_tree().change_scene_to_file(INTRO_SCENE)
