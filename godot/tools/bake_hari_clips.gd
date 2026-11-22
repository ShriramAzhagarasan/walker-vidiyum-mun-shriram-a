extends SceneTree
## A7: bakes Hari's clips from CHANGE-BRIEF.md into committed resources (the "baked from code" cutout route).
## The tables below are the brief's, in frames; every key time is frame / fps, so a phase-table change is made
## here and re-baked, never by editing the keys. Run once, headless; nothing builds clips at runtime:
##   godot --headless --path godot --script res://tools/bake_hari_clips.gd
## Writes godot/animations/{walk_right,walk_left,startled,hidden}.tres and hari_clips.tres (the library
## Hari/Animator loads). Track paths are relative to Hari (Animator's root_node is "..").

const OUT_DIR := "res://animations/"

# --- Walk cycle, Part C: 4 frames at 2.2 / 0.42 frames/s, LOOP_LINEAR, discrete frame track ----------------
const WALK_FPS := 2.2 / 0.42                     ## 5.2381 frames/s: one frame per 0.42 m at 2.2 m/s
const WALK_FRAMES := [0, 1, 2, 3]                ## sheet cells in play order: walk_1, walk_2, walk_3, walk_4
const SPRITE_Y := 0.875                          ## sprite centre: height 1.75 m / 2, feet at Hari's origin
const BOB_M := 0.035                             ## hari.gd:12; lowest mid-contact (0.5, 2.5), highest mid-passing

# --- Startled flinch, Part D: 36 frames at 30 fps, LOOP_NONE ---------------------------------------------------
const FLINCH_FPS := 30.0
const FLINCH_LENGTH := 36                        ## frames; = STARTLED's 1.2 s flash (story.gd:17)
const HEIGHT_M := 1.75
## Part D motion keys: [frame, jolt (character heights), scale x, scale y, waist lean (degrees backward)].
const FLINCH_KEYS := [
	[0, 0.0, 1.0, 1.0, 0.0],
	[6, 0.05, 1.04, 0.93, 11.0],                 ## Active begins: peak jolt and lean
	[18, 0.04, 1.02, 0.96, 8.0],                 ## Recovery begins
	[36, 0.0, 1.0, 1.0, 0.0],
]
## Key transitions (Godot easing exponents; < 1 eases out, fastest at the key): snap out of the start key (TUNING
## r1: 2.0 eased in and swung through the peak like a pendulum), near-even through Active, settle through Recovery.
const FLINCH_TRANSITIONS := [0.4, 1.0, 0.5, 1.0]

func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var library := AnimationLibrary.new()
	library.add_animation(&"walk_right", _save(_walk(false), "walk_right"))
	library.add_animation(&"walk_left", _save(_walk(true), "walk_left"))
	library.add_animation(&"startled", _save(_startled(), "startled"))
	library.add_animation(&"hidden", _save(_hidden(), "hidden"))
	var err := ResourceSaver.save(library, OUT_DIR + "hari_clips.tres")
	print("hari_clips.tres: ", error_string(err))
	quit(0 if err == OK else 1)

func _walk(left: bool) -> Animation:
	var a := Animation.new()
	var interval := 1.0 / WALK_FPS
	a.length = WALK_FRAMES.size() * interval     ## the last frame holds one full interval before the wrap
	a.step = interval
	a.loop_mode = Animation.LOOP_LINEAR
	var t := _value(a, "WalkSheet:frame", Animation.UPDATE_DISCRETE)
	for i in WALK_FRAMES.size():
		a.track_insert_key(t, i * interval, WALK_FRAMES[i])
	_value_key(a, "WalkSheet:flip_h", 0.0, left)
	_value_key(a, "WalkSheet:visible", 0.0, true)
	_value_key(a, "StartleRig/Root:visible", 0.0, false)
	t = _value(a, "WalkSheet:position:y", Animation.UPDATE_CONTINUOUS)
	a.track_set_interpolation_type(t, Animation.INTERPOLATION_CUBIC)
	for half in [0, 1, 3, 5, 7, 8]:              ## half-intervals: mid at 0 and length, low at 1 and 5, high at 3 and 7
		var lift := 0.5 if half in [0, 8] else (0.0 if half in [1, 5] else 1.0)
		a.track_insert_key(t, half * interval / 2.0, SPRITE_Y + lift * BOB_M)
	return a

func _startled() -> Animation:
	var a := Animation.new()
	a.length = FLINCH_LENGTH / FLINCH_FPS
	a.step = 1.0 / FLINCH_FPS
	a.loop_mode = Animation.LOOP_NONE
	_value_key(a, "WalkSheet:visible", 0.0, false)
	_value_key(a, "StartleRig/Root:visible", 0.0, true)
	var pos := _value(a, "StartleRig/Root:position", Animation.UPDATE_CONTINUOUS)
	var scl := _value(a, "StartleRig/Root:scale", Animation.UPDATE_CONTINUOUS)
	var rot := _value(a, "StartleRig/Root/Waist:rotation", Animation.UPDATE_CONTINUOUS)
	for i in FLINCH_KEYS.size():
		var k: Array = FLINCH_KEYS[i]
		var time: float = k[0] / FLINCH_FPS
		a.track_insert_key(pos, time, Vector3(0.0, k[1] * HEIGHT_M, 0.0), FLINCH_TRANSITIONS[i])
		a.track_insert_key(scl, time, Vector3(k[2], k[3], 1.0), FLINCH_TRANSITIONS[i])
		## Hari's art faces +x; backward is toward -x, a positive turn about z (the rig mirrors as a whole).
		a.track_insert_key(rot, time, Vector3(0.0, 0.0, deg_to_rad(k[4])), FLINCH_TRANSITIONS[i])
	return a

## Every state the clips don't cover: both new presentations hidden, the old Sprite shows (hari.gd).
func _hidden() -> Animation:
	var a := Animation.new()
	a.length = 1.0 / FLINCH_FPS
	a.step = 1.0 / FLINCH_FPS
	a.loop_mode = Animation.LOOP_NONE
	_value_key(a, "WalkSheet:visible", 0.0, false)
	_value_key(a, "StartleRig/Root:visible", 0.0, false)
	return a

func _value(a: Animation, path: String, update: Animation.UpdateMode) -> int:
	var t := a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(t, NodePath(path))
	a.value_track_set_update_mode(t, update)
	return t

func _value_key(a: Animation, path: String, time: float, value: Variant) -> void:
	a.track_insert_key(_value(a, path, Animation.UPDATE_DISCRETE), time, value)

func _save(a: Animation, clip_name: String) -> Animation:
	var path := OUT_DIR + clip_name + ".tres"
	var err := ResourceSaver.save(a, path)
	print(clip_name, ".tres: ", error_string(err))
	a.take_over_path(path)                       ## the library then references the file instead of embedding it
	return a
