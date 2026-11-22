extends "res://tests/harness.gd"
## A7 read-back for every clip on Hari/Animator (CHANGE-BRIEF Parts B, C, D, F; the assignment's read-back list):
## every track resolves to a real node and property (track_problems, verbatim from the assignment); key times, step,
## length and loop_mode match the brief (key times compared within half a frame period, never with ==); frame
## tracks are discrete and never key a cell past the sheet's last; each cycle's seam follows the rule for its
## track type. Reads the committed resources through the real scene; it proves structure, never that the motion
## reads (that is the frame strip and play). Run:  ./scripts/run-test.sh test_a7_clips_readback.gd 60

const SCENE := "res://scenes/slice.tscn"
const WALK_FPS := 2.2 / 0.42                      ## Part C
const WALK_FRAMES := [0, 1, 2, 3]                 ## Part B frame order: walk_1..walk_4
const SPRITE_Y := 0.875
const BOB_M := 0.035
const FLINCH_FPS := 30.0                          ## Part D
const FLINCH_LENGTH := 36
## Part D motion keys: [frame, jolt (character heights), scale x, scale y, waist lean (degrees backward)].
const FLINCH_KEYS := [[0, 0.0, 1.0, 1.0, 0.0], [6, 0.05, 1.04, 0.93, 11.0], [18, 0.04, 1.02, 0.96, 8.0], [36, 0.0, 1.0, 1.0, 0.0]]
const HEIGHT_M := 1.75
## Key transitions on the three flinch tracks (TUNING r1: the start key snaps out, 0.4, instead of easing in, 2.0).
const FLINCH_TRANSITIONS := [0.4, 1.0, 0.5, 1.0]
## Every clip name the adapter (hari_anim_state.gd) requests.
const REQUESTED := [&"walk_right", &"walk_left", &"startled", &"hidden"]

# Every track in every clip resolves to a real node, and to a real
# property, bone or blend shape where the track names one.
static func track_problems(player: AnimationPlayer) -> Array[String]:
	var problems: Array[String] = []
	var root := player.get_node_or_null(player.root_node)
	if root == null:
		problems.append("root_node %s resolves to nothing" % player.root_node)
		return problems
	for clip_name in player.get_animation_list():
		var clip := player.get_animation(clip_name)
		for t in clip.get_track_count():
			var path := clip.track_get_path(t)
			var node := root.get_node_or_null(NodePath(path.get_concatenated_names()))
			if node == null:
				problems.append("%s track %d: no node at %s" % [clip_name, t, path])
				continue
			if path.get_subname_count() == 0:
				continue
			var sub := path.get_subname(0)
			match clip.track_get_type(t):
				Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D:
					var skeleton := node as Skeleton3D
					if skeleton == null or skeleton.find_bone(sub) == -1:
						problems.append("%s track %d: no bone %s on %s" % [clip_name, t, sub, node.name])
				Animation.TYPE_BLEND_SHAPE:
					var mesh := node as MeshInstance3D
					if mesh == null or mesh.find_blend_shape_by_name(sub) == -1:
						problems.append("%s track %d: no blend shape %s on %s" % [clip_name, t, sub, node.name])
				_:
					if not (sub in node):
						problems.append("%s track %d: %s has no property %s" % [clip_name, t, node.name, sub])
	return problems

func run() -> bool:
	ls.test_hold_clock = true
	var slice: Node = load(SCENE).instantiate()
	root.add_child(slice)
	await steps(1)
	var hari: Node3D = slice.get_node("Hari")
	var player := hari.get_node_or_null("Animator") as AnimationPlayer
	check("Hari/Animator is an AnimationPlayer", player != null, player)
	if player == null:
		return true

	var problems := track_problems(player)
	check("every track resolves to a real node and property (track_problems)", problems.is_empty(), problems)
	for clip_name in REQUESTED:
		check("clip '%s' exists (requested by the adapter)" % clip_name, player.has_animation(clip_name), player.get_animation_list())
	check("Animator advances on the process tick (Part F)", player.callback_mode_process == AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE, player.callback_mode_process)
	check("Animator autoplay is empty (only the adapter calls play)", player.autoplay == "", player.autoplay)
	check("Animator root_node is Hari", player.get_node(player.root_node) == hari, player.root_node)
	check("clips live in godot/animations/ (Ownership)", player.get_animation(&"startled").resource_path == "res://animations/startled.tres", player.get_animation(&"startled").resource_path)

	# Every value track: update mode as the brief says. Update mode exists only on value tracks.
	for clip_name in player.get_animation_list():
		var clip := player.get_animation(clip_name)
		for t in clip.get_track_count():
			check("%s track %d (%s) is a value track" % [clip_name, t, clip.track_get_path(t)], clip.track_get_type(t) == Animation.TYPE_VALUE, clip.track_get_type(t))

	var sheet := hari.get_node("WalkSheet") as Sprite3D
	check("WalkSheet sliced 4 x 1 (Part B)", sheet.hframes == 4 and sheet.vframes == 1, [sheet.hframes, sheet.vframes])
	check("walk_sheet.png is 1144 x 692: four 286 x 692 cells", sheet.texture.get_size() == Vector2(1144, 692), sheet.texture.get_size())
	check("WalkSheet image height maps to 1.75 m", is_equal_approx(sheet.pixel_size * sheet.texture.get_height(), HEIGHT_M), sheet.pixel_size)
	check("WalkSheet is a fixed-Y billboard", sheet.billboard == BaseMaterial3D.BILLBOARD_FIXED_Y, sheet.billboard)
	for clip_name in [&"walk_right", &"walk_left"]:
		_walk(player.get_animation(clip_name), clip_name, sheet)

	_startled(player.get_animation(&"startled"), hari)

	var hidden := player.get_animation(&"hidden")
	check("hidden: LOOP_NONE", hidden.loop_mode == Animation.LOOP_NONE, hidden.loop_mode)
	check("hidden: keys both new presentations invisible", _first_value(hidden, "WalkSheet:visible") == false and _first_value(hidden, "StartleRig/Root:visible") == false, "")

	slice.queue_free()
	await steps(2)
	return true

func _walk(clip: Animation, clip_name: String, sheet: Sprite3D) -> void:
	var interval := 1.0 / WALK_FPS
	var tol := 0.5 / WALK_FPS
	check("%s: loop_mode LOOP_LINEAR" % clip_name, clip.loop_mode == Animation.LOOP_LINEAR, clip.loop_mode)
	check("%s: step is one frame period (1/%.4f s)" % [clip_name, WALK_FPS], is_equal_approx(clip.step, interval), clip.step)
	check("%s: length is 4 frame periods" % clip_name, absf(clip.length - 4.0 * interval) < tol, clip.length)
	var t := clip.find_track(NodePath("WalkSheet:frame"), Animation.TYPE_VALUE)
	check("%s: has a WalkSheet:frame track" % clip_name, t != -1, t)
	if t == -1:
		return
	check("%s: frame track is discrete" % clip_name, clip.value_track_get_update_mode(t) == Animation.UPDATE_DISCRETE, clip.value_track_get_update_mode(t))
	check("%s: 4 frame keys" % clip_name, clip.track_get_key_count(t) == WALK_FRAMES.size(), clip.track_get_key_count(t))
	for k in mini(clip.track_get_key_count(t), WALK_FRAMES.size()):
		var time := clip.track_get_key_time(t, k)
		var cell: int = clip.track_get_key_value(t, k)
		check("%s: key %d at frame period %d (%.5f s)" % [clip_name, k, k, k * interval], absf(time - k * interval) < tol, time)
		check("%s: key %d shows cell %d (Part B order)" % [clip_name, k, WALK_FRAMES[k]], cell == WALK_FRAMES[k], cell)
		check("%s: key %d cell %d is in the sheet (< hframes * vframes)" % [clip_name, k, cell], cell < sheet.hframes * sheet.vframes, sheet.hframes * sheet.vframes)
	var last := clip.track_get_key_count(t) - 1
	check("%s seam: no duplicate across the wrap (last cell != first cell)" % clip_name, clip.track_get_key_value(t, last) != clip.track_get_key_value(t, 0), [clip.track_get_key_value(t, last), clip.track_get_key_value(t, 0)])
	check("%s seam: last key to length = one key interval" % clip_name, absf((clip.length - clip.track_get_key_time(t, last)) - interval) < tol, clip.length - clip.track_get_key_time(t, last))
	check("%s: flip_h keyed %s (facing, E2)" % [clip_name, clip_name == &"walk_left"], _first_value(clip, "WalkSheet:flip_h") == (clip_name == &"walk_left"), _first_value(clip, "WalkSheet:flip_h"))
	check("%s: shows WalkSheet, hides StartleRig/Root" % clip_name, _first_value(clip, "WalkSheet:visible") == true and _first_value(clip, "StartleRig/Root:visible") == false, "")
	var b := clip.find_track(NodePath("WalkSheet:position:y"), Animation.TYPE_VALUE)
	check("%s: has the bob track WalkSheet:position:y" % clip_name, b != -1, b)
	if b == -1:
		return
	check("%s: bob track is continuous" % clip_name, clip.value_track_get_update_mode(b) == Animation.UPDATE_CONTINUOUS, clip.value_track_get_update_mode(b))
	var y0: float = clip.value_track_interpolate(b, 0.0)
	var y_end: float = clip.value_track_interpolate(b, clip.length)
	check("%s bob seam: value at 0 equals value at length (continuous rule)" % clip_name, is_equal_approx(y0, y_end), [y0, y_end])
	for half in [1, 5]:
		check("%s bob: lowest (%.3f) mid-contact, half-interval %d" % [clip_name, SPRITE_Y, half], is_equal_approx(clip.value_track_interpolate(b, half * interval / 2.0), SPRITE_Y), clip.value_track_interpolate(b, half * interval / 2.0))
	for half in [3, 7]:
		check("%s bob: highest (%.3f) mid-passing, half-interval %d" % [clip_name, SPRITE_Y + BOB_M, half], is_equal_approx(clip.value_track_interpolate(b, half * interval / 2.0), SPRITE_Y + BOB_M), clip.value_track_interpolate(b, half * interval / 2.0))

func _startled(clip: Animation, hari: Node3D) -> void:
	var tol := 0.5 / FLINCH_FPS
	check("startled: loop_mode LOOP_NONE (commits once)", clip.loop_mode == Animation.LOOP_NONE, clip.loop_mode)
	check("startled: step is one frame period at 30 fps", is_equal_approx(clip.step, 1.0 / FLINCH_FPS), clip.step)
	check("startled: length 36 frames = STARTLED's 1.2 s flash", absf(clip.length - FLINCH_LENGTH / FLINCH_FPS) < tol, clip.length)
	check("startled: hides WalkSheet, shows StartleRig/Root", _first_value(clip, "WalkSheet:visible") == false and _first_value(clip, "StartleRig/Root:visible") == true, "")
	var tracks := {
		"StartleRig/Root:position": func(k: Array) -> Variant: return Vector3(0.0, k[1] * HEIGHT_M, 0.0),
		"StartleRig/Root:scale": func(k: Array) -> Variant: return Vector3(k[2], k[3], 1.0),
		"StartleRig/Root/Waist:rotation": func(k: Array) -> Variant: return Vector3(0.0, 0.0, deg_to_rad(k[4])),
	}
	for path: String in tracks:
		var t := clip.find_track(NodePath(path), Animation.TYPE_VALUE)
		check("startled: has track %s" % path, t != -1, t)
		if t == -1:
			continue
		check("startled: %s is continuous" % path, clip.value_track_get_update_mode(t) == Animation.UPDATE_CONTINUOUS, clip.value_track_get_update_mode(t))
		check("startled: %s has a key at every phase boundary (4 keys)" % path, clip.track_get_key_count(t) == FLINCH_KEYS.size(), clip.track_get_key_count(t))
		for k in mini(clip.track_get_key_count(t), FLINCH_KEYS.size()):
			var row: Array = FLINCH_KEYS[k]
			var frame: int = row[0]
			check("startled: %s key %d on frame %d (%.4f s)" % [path, k, frame, frame / FLINCH_FPS], absf(clip.track_get_key_time(t, k) - frame / FLINCH_FPS) < tol, clip.track_get_key_time(t, k))
			var want: Vector3 = tracks[path].call(row)
			var got: Vector3 = clip.track_get_key_value(t, k)
			check("startled: %s value on frame %d is %s" % [path, frame, want], got.is_equal_approx(want), got)
			check("startled: %s transition on frame %d is %.1f" % [path, frame, FLINCH_TRANSITIONS[k]], is_equal_approx(clip.track_get_key_transition(t, k), FLINCH_TRANSITIONS[k]), clip.track_get_key_transition(t, k))
	# Two parts that move independently (Part D): the waist turns the torso, the root moves both.
	var legs := hari.get_node_or_null("StartleRig/Root/Legs") as Sprite3D
	var torso := hari.get_node_or_null("StartleRig/Root/Waist/Torso") as Sprite3D
	check("rig: Legs under Root and Torso under Waist are Sprite3D parts", legs != null and torso != null, [legs, torso])
	if legs and torso:
		check("rig: parts are flat, billboard disabled (E1)", legs.billboard == BaseMaterial3D.BILLBOARD_DISABLED and torso.billboard == BaseMaterial3D.BILLBOARD_DISABLED, [legs.billboard, torso.billboard])
		check("rig: parts use the split art", legs.texture.resource_path.ends_with("startled_legs.png") and torso.texture.resource_path.ends_with("startled_torso.png"), [legs.texture.resource_path, torso.texture.resource_path])
		check("rig: parts' height maps to 1.75 m", is_equal_approx(legs.pixel_size * legs.texture.get_height(), HEIGHT_M) and is_equal_approx(torso.pixel_size * torso.texture.get_height(), HEIGHT_M), legs.pixel_size)
		check("rig: at rest the torso lines up with the legs (same centre)", legs.global_position.is_equal_approx(torso.global_position - Vector3(0, 0, 0.002)), [legs.global_position, torso.global_position])

func _first_value(clip: Animation, path: String) -> Variant:
	var t := clip.find_track(NodePath(path), Animation.TYPE_VALUE)
	return clip.track_get_key_value(t, 0) if t != -1 and clip.track_get_key_count(t) > 0 else null
