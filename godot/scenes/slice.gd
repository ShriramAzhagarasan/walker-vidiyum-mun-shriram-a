extends Node3D
## 2.5D presentation of the slice. Shows LoopState/Story through their signals and queries,
## and feeds back only the thin interface: Story.player_x (from Hari), Story.nearby_target.
## Swapping this scene for another presentation leaves the logic and tests untouched.

const Spec = preload("res://logic/hari_spec.gd")
const StoryData = preload("res://logic/story_data.gd")
const HariBody = preload("res://scenes/hari.gd")
const CameraRig = preload("res://scenes/camera_rig.gd")
const Surface = preload("res://scenes/textured_surface.gd")
const Billboard = preload("res://scenes/billboard_art.gd")
const ScreenCards = preload("res://ui/screen_cards.gd")
const NotesToast = preload("res://ui/notes_toast.gd")
const Whiteout = preload("res://ui/whiteout.gd")

const HARI_START := Vector3(7.5, 0, 1.0)
const ADVAY_AT_CAR := Vector3(6.5, 0, -0.5)        # beside Manikandan, not in front of him (seen overlapping in shot p05)
const ADVAY_ON_DECK := Vector3(17.0, 0, -0.6)        # far side of the deck, not through Hari (playtest 2 screenshot)
# Run 7b (A9 D.1 amendment): at 1:40 the player sees Advay approach the car instead of popping
# in beside it. He starts 4.2 m away along x (3 real seconds at the existing 1.4 m/s walk speed)
# and walks to ADVAY_AT_CAR. The arrival captions D4a-c / D7a-c (3 lines × 3.2 s = 9.6 s) must
# finish before he leaves, so the leave logic is also gated on the arrival captions clearing.
const ADVAY_ARRIVE_FROM := Vector3(10.7, 0, -0.5)
const ADVAY_ARRIVAL_IDS := ["D4a", "D4b", "D4c", "D7a", "D7b", "D7c"]
const ADVAY_LEAVES_CAR_AFTER := 12.0       ## game minutes after 1:40
const ADVAY_SULK_LEAVES_AFTER := 4.0       ## A9: refused, he retreats to the deck sooner (game minutes)
const KEYS_MOVE_SECONDS := 0.6
const CRASH_FLASH_SECONDS := 1.4
const CRASH_WHITE_SECONDS := 1.2
# Clock colour stops: [minutes, sky top, sky horizon, ambient, light colour, light energy].
const SKY_KEYS := [
	[1200.0, Color("1d1b4f"), Color("4a3f86"), Color("1c1a3a"), Color("8fa0ff"), 0.16],
	[1290.0, Color("0b0a2a"), Color("1d2055"), Color("100f26"), Color("7f8fe0"), 0.08],
	[1680.0, Color("0b0a2a"), Color("1d2055"), Color("100f26"), Color("7f8fe0"), 0.08],
	[1740.0, Color("23235e"), Color("6b4a7d"), Color("3a3058"), Color("b090c0"), 0.3],
	[1775.0, Color("4a4682"), Color("c98a86"), Color("4c4458"), Color("f0b8a0"), 0.32],
	[1795.0, Color("e98f9a"), Color("ffc477"), Color("a07068"), Color("ffc890"), 0.8],
]
const SUNRISE := [Color("ffb38a"), Color("ffe6a8"), Color("c09080"), Color("fff0d0"), 1.4]

@onready var env: Environment = $WorldEnvironment.environment
@onready var sky_light: DirectionalLight3D = $SkyLight
@onready var hari: HariBody = $Hari
@onready var rig: CameraRig = $CameraRig
@onready var manikandan: Node3D = $Manikandan
@onready var advay: Node3D = $Advay
@onready var krishna: Node3D = $Krishna
@onready var keys_icon: Node3D = $KeysIcon
@onready var suv: Node3D = $SUV
@onready var headlights: SpotLight3D = $SUV/Headlights
@onready var manikandan_sprite: Billboard = $Manikandan/Sprite
@onready var beach: Surface = $Backdrops/BeachBackdrop
@onready var fire_glow: Surface = $Backdrops/FireGlow
@onready var fire_light: OmniLight3D = $Backdrops/FireLight
@onready var toast: NotesToast = $HUD/NotesToast
@onready var cards: ScreenCards = $HUD/ScreenCards
@onready var whiteout: Whiteout = $HUD/Whiteout

var sunrise := 0.0
var _keys_path: Array[String] = []
var _keys_from := Vector3.ZERO
var _keys_t := 0.0
var _lit_key := Vector2(-1, -1)
# Rev 4 Beats 1 and 3: once-per-loop guards; no new LoopState signal (it stays silent at midnight).
var _beat1_shown := false
var _beat3_shown := false
# Rev 5 Beats A/B/C: once-per-loop guards. Beat A at 10:30 PM and Beat C at 5:25 AM poll the clock
# in _process (no new signal); Beat B rides the existing fire_glow signal connected in _ready.
var _beatA_shown := false
var _beatB_shown := false
var _beatC_shown := false
# Run 7b: Advay's 1:40 approach. _advay_arriving is true while he walks from ADVAY_ARRIVE_FROM
# to ADVAY_AT_CAR; leaving is gated on the arrival captions clearing from the strip too.
var _advay_arriving := false
const BEAT_A_MINUTES := 22 * 60 + 30            ## 10:30 PM: Vastav's plea, Advay's retort
# Run 7b (CHANGE-BRIEF Revision 5 amendment): Beat C moved from 29:30 to 29:25 so the two
# captions (3.2 s each at 1x = ~21 game-minutes) finish before the 5:50 dawn/crash card.
const BEAT_C_MINUTES := 29 * 60 + 25            ## 5:25 AM: the drive (variant by keys_holder)

func _ready() -> void:
	hari.camera = rig.camera
	# Nodes moved per frame in _process are not physics-interpolated (only Hari's body is).
	for n in [rig, rig.camera, advay, keys_icon, manikandan, krishna]:
		n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for npc in [manikandan, advay, krishna]:
		npc.add_child(preload("res://scenes/blob_shadow.gd").new())
	add_child(preload("res://scenes/environment_fill.gd").new())       # plinth, sand, compound wall (no void past the deck)
	add_child(preload("res://scenes/a3_props.gd").new())               # CHANGE-BRIEF Rev 3: A3 Blender models placed in the slice
	add_child(preload("res://ui/goap_debug_overlay.gd").new())         # A9: F9 shows Advay's goal, plan, step, last replan
	$HUD.add_child(preload("res://ui/pause_menu.gd").new())            # A10 Part H run 2: Control-based pause menu
	LoopState.loop_started.connect(_on_loop_started)
	LoopState.phone_buzz.connect(cards.show_phone)                       # visual twin: incoming-call card
	LoopState.clue_saved.connect(_on_clue_saved)
	LoopState.keys_exchanged.connect(_on_keys_exchanged)
	LoopState.advay_arrived.connect(_on_advay_arrived)
	LoopState.fire_glow.connect(_on_fire_glow)                           # Rev 5 Beat B: rides the existing signal
	LoopState.dawn_crash.connect(_on_dawn_crash)
	LoopState.safe_dawn.connect(_on_safe_dawn)
	LoopState.slice_ended.connect(cards.show_end_card.bind(true))
	LoopState.pause_changed.connect(cards.set_paused)
	Story.dialogue_closed.connect(_on_dialogue_closed)
	# A10 run 2: when the title has already started a night (via start_new_night or continue_saved),
	# LoopState.running is true and we must not restart loop 1 here (that would overwrite the save).
	# Tests and direct launches of slice.tscn leave running false, so we still start loop 1 for them.
	if not LoopState.running:
		LoopState.begin_slice()

func _process(delta: float) -> void:
	Story.nearby_target = _nearest_interactable()
	_update_npcs(delta)
	_update_keys_icon(delta)
	_update_lighting()
	# Rev 4 Beat 1: the midnight humiliation caption strip, once per loop. ADVAY_PLANNED
	# flips true inside LoopState._set_clock at ADVAY_PLAN_TIME and stays true for the loop.
	if not _beat1_shown and LoopState.flags.get("ADVAY_PLANNED", false):
		_beat1_shown = true
		cards.show_caption("midnight_humiliation")
	# Rev 5 Beat A: 10:30 PM argument, once per loop. Clock is read, never written.
	if not _beatA_shown and LoopState.clock_minutes >= BEAT_A_MINUTES:
		_beatA_shown = true
		cards.show_caption("argument_1030")
	# Rev 5 Beat C: 5:30 AM drive, once per loop; the variant depends on who holds the keys.
	if not _beatC_shown and LoopState.clock_minutes >= BEAT_C_MINUTES:
		_beatC_shown = true
		cards.show_caption("drive_530_advay" if LoopState.keys_holder == "advay" else "drive_530_safe")

func _nearest_interactable() -> String:
	var best := ""
	var best_d := Spec.INTERACT_RANGE
	for npc in [manikandan, krishna]:
		var d := Vector2(npc.global_position.x - hari.global_position.x, npc.global_position.z - hari.global_position.z).length()
		if npc.visible and d <= best_d:
			best_d = d
			best = npc.name.to_lower()
	return best

# --- LoopState signals -------------------------------------------------------------

func _on_loop_started(_index: int) -> void:
	cards.clear()
	whiteout.clear_white(0.8)
	sunrise = 0.0
	headlights.light_energy = 0.0
	hari.position = HARI_START
	hari.velocity = Vector3.ZERO
	hari.reset_physics_interpolation()               # teleport: don't interpolate from the old spot
	advay.position = ADVAY_AT_CAR
	_keys_path.clear()
	_beat1_shown = false
	_beat3_shown = false
	_beatA_shown = false
	_beatB_shown = false
	_beatC_shown = false
	_advay_arriving = false
	rig.snap()

func _on_dialogue_closed(id: String) -> void:
	if id.begins_with("amma"):
		cards.hide_phone()
	# Rev 4 Beat 3: Hari's thought after Amma's loop-2 call closes, once per loop. Loop-start _close
	# fires before slice's loop_started handler, but cards.clear() in that handler wipes a stray
	# queue; the loop_index >= 2 and _beat3_shown guards keep it from doubling.
	if id == "amma_call_repeat" and LoopState.loop_index >= 2 and not _beat3_shown:
		_beat3_shown = true
		var variant := "loop2_hari_thought_selvam" if LoopState.knowledge.get("KNOW_SELVAM", false) else "loop2_hari_thought_advay"
		cards.show_caption(variant)

func _on_clue_saved(id: String) -> void:
	toast.push(StoryData.clue(id))                                       # visual twin: notes card

func _on_keys_exchanged(from: String, to: String) -> void:
	_keys_from = _anchor(from)                                           # visual twin: keys travel
	_keys_path.assign(["hari", to] if to == "manikandan" else [to])
	_keys_t = 0.0

func _on_advay_arrived(took_keys: bool) -> void:
	# Run 7b (A9 D.1 amendment): the player sees Advay walk from ADVAY_ARRIVE_FROM to the car.
	# _update_npcs drives the walk at the existing 1.4 m/s; he reaches the car in ~3 real seconds.
	advay.position = ADVAY_ARRIVE_FROM
	_advay_arriving = true
	cards.show_caption("advay_takes_keys" if took_keys else "advay_refused")

## Rev 5 Beat B: 4:45 AM rockets/fire captions ride the existing fire_glow signal (one per loop).
func _on_fire_glow() -> void:
	if _beatB_shown:
		return
	_beatB_shown = true
	cards.show_caption("fire_445")

func _on_dawn_crash() -> void:
	# visual twins: headlight sweep from the SUV, camera shake, then the white-out
	rig.shake = CRASH_FLASH_SECONDS
	whiteout.play_crash(CRASH_FLASH_SECONDS, CRASH_WHITE_SECONDS)
	cards.clear_captions()                                               # Run 7b: no night caption may outlive its night
	cards.show_crash_card(true)                                          # Rev 4 Beat 2: the stakes card
	var tween := create_tween()
	tween.tween_property(headlights, "light_energy", 14.0, 0.3)
	tween.parallel().tween_property(headlights, "rotation_degrees:y", -60.0, CRASH_FLASH_SECONDS).from(-120.0)

func _on_safe_dawn() -> void:
	cards.clear_captions()                                               # Run 7b: no night caption may outlive its night
	create_tween().tween_property(self, "sunrise", 1.0, 2.5)            # visual twin: sunrise

# --- presentation ------------------------------------------------------------------

func _update_npcs(delta: float) -> void:
	var on_phone: bool = LoopState.manikandan_on_phone()
	manikandan_sprite.set_art("res://assets/art/npc/manikandan_phone.png" if on_phone else "res://assets/art/npc/manikandan.png", "phone" if on_phone else "")
	advay.visible = LoopState.advay_present()
	if advay.visible:
		# Run 7b (A9 D.1 amendment): first, if he's walking in from ADVAY_ARRIVE_FROM, finish
		# the approach (same 1.4 m/s as his existing walk between the car and the deck).
		if _advay_arriving:
			advay.position = advay.position.move_toward(ADVAY_AT_CAR, 1.4 * delta)
			if advay.position.distance_to(ADVAY_AT_CAR) < 0.02:
				_advay_arriving = false
			return
		# A9: refused and sulking, he turns away from the car sooner (reads the planner, never writes it).
		var after: float = ADVAY_SULK_LEAVES_AFTER if LoopState.advay_ai.sulking() else ADVAY_LEAVES_CAR_AFTER
		# Run 7b: don't start walking back to the deck while the arrival captions are still on the strip.
		var captions_pending: bool = _advay_arrival_captions_pending()
		var leave: bool = not captions_pending and LoopState.clock_minutes >= LoopState.ADVAY_TIME + after
		advay.position = advay.position.move_toward(ADVAY_ON_DECK if leave else ADVAY_AT_CAR, 1.4 * delta)

## Run 7b: true while any of D4a-c (took keys) or D7a-c (refused) is on the strip or queued.
## Used by _update_npcs to hold Advay at the car until his 1:40 exchange has finished speaking.
func _advay_arrival_captions_pending() -> bool:
	if String(cards.caption_line.get("id", "")) in ADVAY_ARRIVAL_IDS:
		return true
	for c in cards.caption_queue:
		if String(c.get("id", "")) in ADVAY_ARRIVAL_IDS:
			return true
	return false

func _update_keys_icon(delta: float) -> void:
	if _keys_path.is_empty():
		keys_icon.position = _anchor(LoopState.keys_holder)
		return
	_keys_t += delta / KEYS_MOVE_SECONDS
	var target := _anchor(_keys_path[0])
	var t := smoothstep(0.0, 1.0, minf(_keys_t, 1.0))
	keys_icon.position = _keys_from.lerp(target, t) + Vector3(0, sin(t * PI) * 0.4, 0)
	if _keys_t >= 1.0:
		_keys_from = target
		_keys_path.pop_front()
		_keys_t = 0.0

func _anchor(holder: String) -> Vector3:
	match holder:
		"manikandan": return manikandan.position + Vector3(0.25, 1.0, 0.1)
		"advay": return advay.position + Vector3(0.3, 1.0, 0.1)
		"hari": return hari.position + Vector3(0.35, 1.0, 0.1)
		_: return suv.position + Vector3(0.6, 1.3, 1.0)                 # on the SUV's dashboard

func _update_lighting() -> void:
	var m: float = LoopState.clock_minutes
	var key := Vector2(snappedf(m, 0.5), snappedf(sunrise, 0.02))
	if key == _lit_key:
		_tint_characters(m)
		return                                  # sky material is costly to update; only on change
	_lit_key = key
	var c: Array = SKY_KEYS[0].duplicate()
	for i in range(1, SKY_KEYS.size()):
		var a: Array = SKY_KEYS[i - 1]
		var b: Array = SKY_KEYS[i]
		if m >= a[0]:
			var t := clampf((m - a[0]) / (b[0] - a[0]), 0.0, 1.0)
			for k in range(1, 5):
				c[k] = a[k].lerp(b[k], t)
			c[5] = lerpf(a[5], b[5], t)
	for k in range(1, 5):
		c[k] = c[k].lerp(SUNRISE[k - 1], sunrise)
	c[5] = lerpf(c[5], SUNRISE[4], sunrise)
	var sky_mat := env.sky.sky_material as ProceduralSkyMaterial
	sky_mat.sky_top_color = c[1]
	sky_mat.sky_horizon_color = c[2]
	sky_mat.ground_horizon_color = Color("0c0b16")            # below the horizon reads as dark land, never a flat colour field
	sky_mat.ground_bottom_color = Color("07070d")
	env.ambient_light_color = c[3]
	env.fog_light_color = c[2].darkened(0.3)
	sky_light.light_color = c[4]
	sky_light.light_energy = c[5]
	beach.set_tint(Color(0.45, 0.5, 0.75).lerp(Color.WHITE, clampf((m - 1720.0) / 75.0, 0.0, 1.0)).lerp(Color.WHITE, sunrise))
	# Fire on the village side rises from 4:45 AM, every loop.
	var glow := clampf((m - LoopState.FIRE_GLOW_TIME) / 20.0, 0.0, 1.0)
	fire_glow.set_tint(Color(1, 1, 1, glow))
	fire_light.light_energy = glow * 4.0
	_tint_characters(m)

## Characters are unshaded billboards (the cel colours stay true), so the scene's light is applied as a tint:
## cool and dim at night, warm under the deck's string lights, warm-neutral at dawn. Playtest 2: they glowed.
func _tint_characters(m: float) -> void:
	var night := Color(0.74, 0.75, 0.88)
	var dawn := Color(1.0, 0.93, 0.88)
	var t_dawn := clampf((m - 1740.0) / 60.0, 0.0, 1.0)
	# Hari's A7 walk sheet and startled cutout parts take the same tint as his Sprite (modulate only, never keyed).
	var hari_sprites := [hari.get_node("Sprite"), hari.get_node("WalkSheet"), hari.get_node("StartleRig/Root/Legs"), hari.get_node("StartleRig/Root/Waist/Torso")]
	for pair in [[hari, hari_sprites], [manikandan, [manikandan_sprite]], [advay, [advay.get_node("Sprite")]], [krishna, [krishna.get_node("Sprite")]]]:
		var x: float = pair[0].global_position.x
		var warm := smoothstep(4.0, 6.0, x) * (1.0 - smoothstep(19.0, 21.0, x))   # under the string lights
		var lit := night.lerp(Color(1.0, 0.94, 0.84), warm * 0.85)
		for sprite: Sprite3D in pair[1]:
			sprite.modulate = lit.lerp(dawn, t_dawn).lerp(Color.WHITE, sunrise)
