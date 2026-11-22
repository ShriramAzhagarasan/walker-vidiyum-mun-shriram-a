extends Node3D
## A7 frame-strip preview (CHANGE-BRIEF Part J). FIXTURE: loads the real slice (level art, lights, Hari, the in-game
## camera rig), hides the HUD, and on the trigger frame (10):
##   startled (default): starts loop 2, as a crash does 4 s after impact, so Story shows STARTLED and the real
##     adapter plays the flinch at HARI_START (x = 7.5, under the string lights). Clip frame k is capture frame 10 + k.
##   walk: presses move_right (move_left with `left`) for 3 s, so the real adapter plays the walk cycle.
## Variants after `--`:  walk | dark (the gate end, x = 3.5) | left (Hari faces left)
## Prints one log line per frame (frame, state, clip, clip time, pose) so frame N of the capture lines up with log line N.
## Written by the preview only: Hari's position and facing, the held clock and the trigger; never a clip or its keys.

const SLICE := preload("res://scenes/slice.tscn")
const TRIGGER_FRAME := 10
const HARI_DARK_GATE := Vector3(3.5, 0.0, 1.0)   # §0: the darkest stretch is the gate end (x < 5)
const WALK_FRAMES := 90                           # 3 s at 30 fps: about 4 cycles

var slice: Node3D
var hari: CharacterBody3D
var animator: AnimationPlayer
var walk := false
var dark := false
var left := false
var _frame := 0

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	walk = "walk" in args
	dark = "dark" in args
	left = "left" in args
	slice = SLICE.instantiate()
	add_child(slice)                              # slice._ready() starts loop 1 at 8:00 PM
	LoopState.test_hold_clock = true
	slice.get_node("HUD").visible = false
	hari = slice.get_node("Hari")
	animator = hari.get_node("Animator")
	if walk:
		_close_call()
		_place()

func _process(_delta: float) -> void:
	_frame += 1
	if _frame == TRIGGER_FRAME:
		if walk:
			Input.action_press("move_left" if left else "move_right")
		else:
			LoopState.start_loop(2)               # Story: STARTLED flash + Amma's repeat call (story.gd:176-183)
			_place()
	if walk and _frame == TRIGGER_FRAME + WALK_FRAMES:
		Input.action_release("move_left" if left else "move_right")
	var root3d: Node3D = hari.get_node("StartleRig/Root")
	print("frame %d | state %s | clip %s @ %.4f s (clip frame %.1f) | sheet frame %d | root y %.4f sy %.3f | waist %.1f deg | x %.2f" % [
		_frame, Story.hari_state, animator.assigned_animation, animator.current_animation_position,
		animator.current_animation_position * (30.0 if animator.assigned_animation == &"startled" else 2.2 / 0.42),
		hari.get_node("WalkSheet").frame, root3d.position.y, root3d.scale.y,
		rad_to_deg(hari.get_node("StartleRig/Root/Waist").rotation.z), hari.global_position.x])

func _place() -> void:
	if dark:
		hari.position = HARI_DARK_GATE
	hari._facing_left = left
	hari.reset_physics_interpolation()
	slice.get_node("CameraRig").snap()

## The walk variant needs Hari free to move: close Amma's first call the way Story does on a normal end.
func _close_call() -> void:
	Story._close(true)
