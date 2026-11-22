extends Node
## A7 presentation adapter (CHANGE-BRIEF Parts E, G): the only caller of Hari/Animator.play() and the only writer
## of its speed_scale. Plays the clip for Story's shown state; reads Hari's speed, facing and _travel; writes no
## game state. Story stays the state machine: a shown state that doesn't change emits nothing, so nothing restarts.

const Spec = preload("res://logic/hari_spec.gd")
const CYCLE_M := 4 * 0.42                    ## one walk cycle: 4 frames, one per STRIDE_M (hari.gd:11)

@onready var hari: CharacterBody3D = get_parent()
@onready var animator: AnimationPlayer = get_node("../Animator")

func _ready() -> void:
	Story.hari_state_changed.connect(_on_state)
	_on_state(Story.hari_state)

func _on_state(state: String) -> void:
	match state:
		"WALK":
			_play_walk(fmod(hari._travel, CYCLE_M) / Spec.WALK_SPEED)   # Part C start phase: same frame as _travel
		"STARTLED":
			animator.speed_scale = 1.0
			animator.play(&"startled")
			animator.seek(0.0, true)             # from frame 0 even if a startled clip was already loaded
		_:
			animator.speed_scale = 1.0
			animator.play(&"hidden")

## Part C: the cycle's rate follows Hari's speed, and its clip follows his facing at the same playback position.
func _process(_delta: float) -> void:
	if Story.hari_state != "WALK":
		return
	animator.speed_scale = Vector2(hari.velocity.x, hari.velocity.z).length() / Spec.WALK_SPEED
	if animator.current_animation != _walk_clip():
		_play_walk(animator.current_animation_position)

func _play_walk(position: float) -> void:
	animator.play(_walk_clip())
	animator.seek(position, true)

func _walk_clip() -> StringName:
	return &"walk_left" if hari._facing_left else &"walk_right"
