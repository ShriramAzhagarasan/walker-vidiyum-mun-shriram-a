extends CanvasLayer
## A9 debug view: F9 shows Advay's current goal, plan (with cost), active step and last replan reason,
## read from LoopState.advay_ai every frame while visible. Hidden by default; reads state, never writes it.
## The `debug_ai` action is registered here (not in input_setup.gd, which A9 leaves untouched, D.2).

const ACTION := "debug_ai"

var panel: PanelContainer
var label: Label

func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not InputMap.has_action(ACTION):
		InputMap.add_action(ACTION)
		var event := InputEventKey.new()
		event.physical_keycode = KEY_F9
		InputMap.action_add_event(ACTION, event)
	panel = PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.03, 0.04, 0.08, 0.82)
	box.border_color = Color(1.0, 0.78, 0.35)
	box.set_border_width_all(2)
	box.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", box)
	label = Label.new()
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.8))
	panel.add_child(label)
	add_child(panel)
	# Bottom-left, growing upward: the top-left holds the clock HUD and the dialogue captions, which the
	# first placement covered (seen on the A9 film's QC sheet; TEST-REPORT A9.10).
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 16)
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	visible = false

## Run 7b: while a dialogue is open, the dialogue box sits at y=566 (dialogue_panel.gd:14). Raise the
## panel so its bottom edge is above that y (shift the bottom-left preset upward by TALKING_SHIFT).
const DIALOGUE_TOP := 566.0
const BASE_MARGIN := 16.0

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(ACTION) and not event.is_echo():
		visible = not visible
		refresh()
		get_viewport().set_input_as_handled()

func _process(_delta: float) -> void:
	if visible:
		refresh()
		_reposition()

func refresh() -> void:
	label.text = LoopState.advay_ai.debug_text()

func _reposition() -> void:
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, BASE_MARGIN)
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	if LoopState.talking:
		var viewport_h: float = get_viewport().get_visible_rect().size.y
		# shift bottom edge from (viewport_h - BASE_MARGIN) up to (DIALOGUE_TOP - BASE_MARGIN).
		var shift: float = (DIALOGUE_TOP - BASE_MARGIN) - (viewport_h - BASE_MARGIN)
		panel.offset_top += shift
		panel.offset_bottom += shift
