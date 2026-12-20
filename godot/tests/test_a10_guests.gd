extends "res://tests/harness.gd"
## CHANGE-BRIEF Revision 7: four party guests (Nila, KK, Lakshmi aunty, Disha) live as talkable
## Node3D children of the slice, each with a Sprite "Sprite" (billboard_art) and a blob shadow.
## They are inside Deck/Bounds, clear of every existing NPC / Hari's start / the pool / the SUV
## / the 1:40 walk-in path / the Run 8 staging routes, and reachable by Hari's normal walking.
## _nearest_interactable picks each when Hari stands next to it; pressing E opens the correct
## conversation (nila_talk / kk_talk / lakshmi_talk / disha_talk) with the brief's first line.
## Guest talks add no LoopState signal and no SoundBank trigger.

const LOOP_STATE_SIGNALS := ["advay_arrived", "clue_saved", "dawn_crash", "fire_glow",
	"keys_exchanged", "loop_started", "pause_changed", "phone_buzz", "safe_dawn", "slice_ended"]

# Mirrors of slice.gd constants (values pinned here so any drift in slice.gd that moves a staging
# route onto a guest is caught by this test, not papered over by reading slice.gd back).
const HARI_START := Vector3(7.5, 0, 1.0)
const ADVAY_AT_CAR := Vector3(6.5, 0, -0.5)
const ADVAY_ON_DECK := Vector3(17.0, 0, -0.6)
const ADVAY_ARRIVE_FROM := Vector3(10.7, 0, -0.5)
const ADVAY_RAIL_SPOT := Vector3(12.0, 0, 3.6)
const ADVAY_MIDNIGHT_FROM := Vector3(15.5, 0, 3.6)
const ADVAY_MIDNIGHT_EXIT := Vector3(23.0, 0, 0.0)
const KRISH_RAIL_SPOT := Vector3(15.5, 0, 3.6)
const KRISHNA_START := Vector3(15.5, 0, 0.8)
const MANIKANDAN_START := Vector3(5.2, 0, -0.9)
const SUV_DRIVER_POS := Vector3(5.0, 0, -1.4)
const SUV_PASSENGER_POS := Vector3(5.6, 0, -1.4)
# Deck/Bounds walls (from slice.tscn): the interior is x in (0, 26), z in (-4, 4).
const DECK_INTERIOR := Rect2(0.0, -4.0, 26.0, 8.0)
const POOL_RECT := Rect2(9.0, -3.2, 7.0, 2.4)
const SUV_RECT := Rect2(0.1, -3.15, 4.6, 1.9)
const MIN_SEPARATION := 1.2

const EXPECTED_GUESTS := [
	{"name": "Nila", "texture": "res://assets/art/npc/nila.png", "conv": "nila_talk", "first_id": "N1"},
	{"name": "KK", "texture": "res://assets/art/npc/kk.png", "conv": "kk_talk", "first_id": "K1"},
	{"name": "Lakshmi", "texture": "res://assets/art/npc/lakshmi.png", "conv": "lakshmi_talk", "first_id": "L1"},
	{"name": "Disha", "texture": "res://assets/art/npc/disha.png", "conv": "disha_talk", "first_id": "D1"},
]

var slice: Node
var hari: CharacterBody3D
var manikandan: Node3D
var krishna: Node3D
var advay: Node3D
var guest_nodes: Dictionary = {}

func run() -> bool:
	ls.test_hold_clock = true
	_check_signal_list_unchanged()
	_check_story_interactables()
	slice = load("res://scenes/slice.tscn").instantiate()
	root.add_child(slice)
	await steps(5)
	hari = slice.get_node("Hari")
	manikandan = slice.get_node("Manikandan")
	krishna = slice.get_node("Krishna")
	advay = slice.get_node("Advay")
	for info in EXPECTED_GUESTS:
		guest_nodes[info.name] = slice.get_node_or_null(info.name)

	_test_guests_exist_with_textures()
	_test_inside_deck_bounds()
	_test_separation()
	_test_clear_of_staging_paths()
	var sound_before: Dictionary = sound.trigger_counts.duplicate()
	await _test_close_amma()
	await _test_nearest_picks_each_guest()
	await _test_pressing_e_opens_conversations()
	_test_soundbank_unchanged_by_guest_talk(sound_before)

	slice.queue_free()
	await steps(2)
	return true

func _check_signal_list_unchanged() -> void:
	var names: Array = []
	for sig in (ls.get_script() as Script).get_script_signal_list():
		names.append(String(sig.name))
	names.sort()
	check("LoopState signal list unchanged (no new signal for Rev 7 guests)",
		names == LOOP_STATE_SIGNALS, names)

func _check_story_interactables() -> void:
	var want := ["manikandan", "krishna", "nila", "kk", "lakshmi", "disha"]
	var got: Array = (story.INTERACTABLES as Array).duplicate()
	got.sort()
	want.sort()
	check("Story.INTERACTABLES contains Mani, Krish and the four Rev 7 guests",
		got == want, got)

func _test_guests_exist_with_textures() -> void:
	for info in EXPECTED_GUESTS:
		var node: Node3D = guest_nodes.get(info.name)
		check("guest '%s' exists as a child of the slice" % info.name,
			node != null, node)
		if node == null:
			continue
		var sprite := node.get_node_or_null("Sprite") as Sprite3D
		check("guest '%s' has a Sprite child" % info.name, sprite != null, sprite)
		if sprite == null:
			continue
		var tex: Texture2D = sprite.texture
		check("guest '%s' loaded texture %s" % [info.name, info.texture],
			tex != null and tex.resource_path == info.texture,
			tex.resource_path if tex else "<null>")
		var has_shadow := false
		for c in node.get_children():
			if c is MeshInstance3D:
				has_shadow = true
				break
		check("guest '%s' has a blob shadow (MeshInstance3D child)" % info.name,
			has_shadow, has_shadow)

func _test_inside_deck_bounds() -> void:
	for info in EXPECTED_GUESTS:
		var node: Node3D = guest_nodes.get(info.name)
		if node == null:
			continue
		var p := Vector2(node.position.x, node.position.z)
		check("guest '%s' inside Deck/Bounds interior" % info.name,
			DECK_INTERIOR.has_point(p), "pos=%s interior=%s" % [p, DECK_INTERIOR])
		check("guest '%s' not inside the pool collider" % info.name,
			not POOL_RECT.has_point(p), "pos=%s pool=%s" % [p, POOL_RECT])
		check("guest '%s' not inside the SUV collider" % info.name,
			not SUV_RECT.has_point(p), "pos=%s suv=%s" % [p, SUV_RECT])

func _test_separation() -> void:
	var fixed: Array = [
		{"name": "Hari start", "pos": Vector2(HARI_START.x, HARI_START.z)},
		{"name": "Manikandan", "pos": Vector2(manikandan.position.x, manikandan.position.z)},
		{"name": "Krishna", "pos": Vector2(krishna.position.x, krishna.position.z)},
		{"name": "Advay at car", "pos": Vector2(ADVAY_AT_CAR.x, ADVAY_AT_CAR.z)},
	]
	var guests_pos: Array = []
	for info in EXPECTED_GUESTS:
		var node: Node3D = guest_nodes.get(info.name)
		if node == null:
			continue
		guests_pos.append({"name": info.name, "pos": Vector2(node.position.x, node.position.z)})
	for g in guests_pos:
		for other in fixed:
			var d: float = g.pos.distance_to(other.pos)
			check("guest '%s' is >= %.1f m from %s" % [g.name, MIN_SEPARATION, other.name],
				d >= MIN_SEPARATION, "d=%.2f" % d)
	for i in range(guests_pos.size()):
		for j in range(i + 1, guests_pos.size()):
			var a: Dictionary = guests_pos[i]
			var b: Dictionary = guests_pos[j]
			var d: float = a.pos.distance_to(b.pos)
			check("guest '%s' is >= %.1f m from guest '%s'" % [a.name, MIN_SEPARATION, b.name],
				d >= MIN_SEPARATION, "d=%.2f" % d)

func _test_clear_of_staging_paths() -> void:
	# Each segment is the full route from Run 8 Rev 6 staging + the 1:40 walk-in and Advay's
	# post-1:40 walk back to the deck. _min_distance_to_segment samples the closest point.
	var segs: Array = [
		{"name": "midnight walk-in (MIDNIGHT_FROM -> RAIL_SPOT)", "a": ADVAY_MIDNIGHT_FROM, "b": ADVAY_RAIL_SPOT},
		{"name": "midnight exit (RAIL_SPOT -> MIDNIGHT_EXIT)", "a": ADVAY_RAIL_SPOT, "b": ADVAY_MIDNIGHT_EXIT},
		{"name": "1:40 walk-in (ARRIVE_FROM -> AT_CAR)", "a": ADVAY_ARRIVE_FROM, "b": ADVAY_AT_CAR},
		{"name": "Advay leaves (AT_CAR -> ON_DECK)", "a": ADVAY_AT_CAR, "b": ADVAY_ON_DECK},
		{"name": "Krish to rail (KRISHNA_START -> KRISH_RAIL)", "a": KRISHNA_START, "b": KRISH_RAIL_SPOT},
		{"name": "Beat C Mani walks (MANIKANDAN_START -> Krish)", "a": MANIKANDAN_START, "b": KRISHNA_START},
		{"name": "Beat C Krish to SUV (KRISHNA_START -> SUV_PASSENGER)", "a": KRISHNA_START, "b": SUV_PASSENGER_POS},
		{"name": "Beat C driver to SUV (AT_CAR -> SUV_DRIVER)", "a": ADVAY_AT_CAR, "b": SUV_DRIVER_POS},
	]
	for info in EXPECTED_GUESTS:
		var node: Node3D = guest_nodes.get(info.name)
		if node == null:
			continue
		var gp := Vector2(node.position.x, node.position.z)
		for seg in segs:
			var nearest: float = _min_distance_to_segment(gp, seg.a, seg.b)
			check("guest '%s' is >= %.1f m from %s" % [info.name, MIN_SEPARATION, seg.name],
				nearest >= MIN_SEPARATION, "d=%.2f" % nearest)

func _min_distance_to_segment(p: Vector2, a: Vector3, b: Vector3) -> float:
	var a2 := Vector2(a.x, a.z)
	var b2 := Vector2(b.x, b.z)
	var ab := b2 - a2
	var t: float = 0.0
	if ab.length_squared() > 0.0001:
		t = clampf((p - a2).dot(ab) / ab.length_squared(), 0.0, 1.0)
	var closest := a2 + ab * t
	return p.distance_to(closest)

func _test_close_amma() -> void:
	# Loop 1 begins with amma_call_first open; press_interact would only advance it. Close it
	# so a later press_interact can open the guest conversation.
	await _close_conv()
	check("loop 1 amma_call_first closed before guest tests",
		not story.dialogue_active, "active=%s id=%s" % [story.dialogue_active, story.conversation_id])

func _wait_wall(ms: int) -> void:
	var deadline := Time.get_ticks_msec() + ms
	while Time.get_ticks_msec() < deadline:
		await steps(1)

func _close_conv(max_taps := 20) -> void:
	for i in max_taps:
		if not story.dialogue_active:
			break
		await _wait_wall(170)
		await tap(KEY_E)
	await wait_until(func() -> bool: return not story.flash_active(), 5.0)
	await steps(5)

func _test_nearest_picks_each_guest() -> void:
	for info in EXPECTED_GUESTS:
		var node: Node3D = guest_nodes.get(info.name)
		if node == null:
			continue
		var fixture_pos: Vector3 = node.position + Vector3(0.6, 0, 0.0)
		hari.velocity = Vector3.ZERO
		hari.position = fixture_pos
		hari.reset_physics_interpolation()
		print("[FIXTURE] moved Hari to %s next to guest '%s' at %s" % [fixture_pos, info.name, node.position])
		await steps(4)
		check("standing next to '%s' (%s), _nearest_interactable picks '%s'" % [info.name, fixture_pos, info.name.to_lower()],
			story.nearby_target == info.name.to_lower(),
			"nearby_target=%s" % story.nearby_target)

func _test_pressing_e_opens_conversations() -> void:
	for info in EXPECTED_GUESTS:
		var node: Node3D = guest_nodes.get(info.name)
		if node == null:
			continue
		var fixture_pos: Vector3 = node.position + Vector3(0.6, 0, 0.0)
		hari.velocity = Vector3.ZERO
		hari.position = fixture_pos
		hari.reset_physics_interpolation()
		print("[FIXTURE] opening '%s' at Hari pos %s" % [info.conv, fixture_pos])
		# Honour Story.INTERACT_COOLDOWN (0.35 s wall clock) after the previous close.
		await _wait_wall(400)
		await steps(3)
		await tap(KEY_E)
		await steps(3)
		check("pressing E next to '%s' opens '%s'" % [info.name, info.conv],
			story.dialogue_active and story.conversation_id == info.conv,
			"active=%s id=%s" % [story.dialogue_active, story.conversation_id])
		var first_line: Dictionary = story.current_line()
		check("'%s' first line id is '%s'" % [info.conv, info.first_id],
			String(first_line.get("id", "")) == info.first_id, first_line.get("id"))
		await _close_conv()

func _test_soundbank_unchanged_by_guest_talk(before: Dictionary) -> void:
	# Opening amma_call_first (before this test group) already touched sound (loop_started -> music).
	# The important invariant is that opening each guest talk fires no new trigger. We compare the
	# counts captured just before the talks began (post-slice-add) against counts after all four.
	check("SoundBank.trigger_counts unchanged across the four guest talks",
		sound.trigger_counts == before,
		"before=%s after=%s" % [before, sound.trigger_counts])
