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
# CHANGE-BRIEF Revision 6: staging positions and speeds for the midnight, 4:45 and 5:25 beats. Presentation only.
# Beach-side railing midpoint, in the camera's railing-zone framing; Advay walks in from along the rail (east),
# the exit sends him back across the deck and out of view. Krish's rail spot sits straight forward from his start.
const ADVAY_RAIL_SPOT := Vector3(12.0, 0, 3.6)
const ADVAY_MIDNIGHT_FROM := Vector3(15.5, 0, 3.6)
const ADVAY_MIDNIGHT_EXIT := Vector3(23.0, 0, 0.0)
const KRISH_RAIL_SPOT := Vector3(15.5, 0, 3.6)
const KRISHNA_START := Vector3(15.5, 0, 0.8)
const MANIKANDAN_START := Vector3(5.2, 0, -0.9)
const SUV_DRIVER_POS := Vector3(5.0, 0, -1.4)
const SUV_PASSENGER_POS := Vector3(5.6, 0, -1.4)
const NPC_WALK_SPEED := 1.4
const KRISH_RUN_SPEED := 2.4
const KRISH_WALK_BACK_SPEED := 0.7
# Run 9c: Beat C is an emergency (Krish is burned), so the driver and Krish hurry. At the 1x
# clock rate the window between Beat C (29:25) and the dawn crash card (29:50) is only ~7.5 real
# seconds; the 1.4 m/s walk left them at x ≈ 10.8 at 5:45 in probe_stage_run9b, nowhere near the
# SUV. 3.5 m/s is a jog, enough to clear both legs in L1 (14.5 m) and L2 safe (20 m).
const BEAT_C_HURRY_SPEED := 3.5
const BEAT1_RAIL_SECONDS := 9.6
const HEADLIGHTS_STAGE_ENERGY := 3.0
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
# Rev 6: staged NPC movement state. Each stage drives the matching NPC in _update_npcs; the tweens
# are owned here and killed in _on_loop_started so a new loop starts clean. No new signal is added.
# Beat 1 (midnight): 0 idle, 1 walking in to rail, 2 held at rail, 3 walking back to exit, 4 done.
# Beat B (4:45):    0 idle, 1 running to rail, 2 at rail, 3 walking back to start, 4 done.
# Beat C (5:25):    0 idle, 1 driver walks to Krish, 2 driver+Krish walk to SUV, 3 done.
var _advay_forced_visible := false
var _beat1_stage := 0
var _beat1_wait_t := 0.0
var _beat1_lurched := false
var _beatB_stage := 0
var _beatB_jittered := false
var _beatC_stage := 0
var _beatC_driver: Node3D = null
var _lurch_tween: Tween
var _jitter_tween: Tween
var _headlights_tween: Tween
const BEAT_A_MINUTES := 22 * 60 + 30            ## 10:30 PM: Vastav's plea, Advay's retort
# Run 7b (CHANGE-BRIEF Revision 5 amendment): Beat C moved from 29:30 to 29:25 so the two
# captions (3.2 s each at 1x = ~21 game-minutes) finish before the 5:50 dawn/crash card.
const BEAT_C_MINUTES := 29 * 60 + 25            ## 5:25 AM: the drive (variant by keys_holder)
# CHANGE-BRIEF Revision 7: four party guests as talkable NPCs on the deck. Node names lower-case
# to Story.INTERACTABLES ids; conversations are nila_talk / kk_talk / lakshmi_talk / disha_talk
# (Story.press_interact dispatch). Positions are clear of Hari's start, Manikandan/SUV, Krish,
# Advay's 1:40 walk-in path (ADVAY_ARRIVE_FROM → ADVAY_AT_CAR → ADVAY_ON_DECK), the Rev 6 staging
# routes (midnight railing walk-in/exit, Krish's 4:45 run to rail, Beat C to the SUV) and the pool.
const GUESTS := [
	{"id": "Nila", "art": "res://assets/art/npc/nila.png", "height": 1.66, "pos": Vector3(24.0, 0, 3.0)},
	{"id": "KK", "art": "res://assets/art/npc/kk.png", "height": 1.78, "pos": Vector3(20.0, 0, -3.5)},
	{"id": "Lakshmi", "art": "res://assets/art/npc/lakshmi.png", "height": 1.55, "pos": Vector3(17.5, 0, -3.5)},
	{"id": "Disha", "art": "res://assets/art/npc/disha.png", "height": 1.66, "pos": Vector3(2.5, 0, 3.0)},
]

var guests: Array[Node3D] = []

func _ready() -> void:
	hari.camera = rig.camera
	# Nodes moved per frame in _process are not physics-interpolated (only Hari's body is).
	for n in [rig, rig.camera, advay, keys_icon, manikandan, krishna]:
		n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for npc in [manikandan, advay, krishna]:
		npc.add_child(preload("res://scenes/blob_shadow.gd").new())
	_build_guests()                                                    # Rev 7: four talkable guests on the deck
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
	_update_beat_staging(delta)
	# Rev 4 Beat 1: the midnight humiliation caption strip, once per loop. ADVAY_PLANNED
	# flips true inside LoopState._set_clock at ADVAY_PLAN_TIME and stays true for the loop.
	if not _beat1_shown and LoopState.flags.get("ADVAY_PLANNED", false):
		_beat1_shown = true
		cards.show_caption("midnight_humiliation")
		# Rev 6: start the midnight staging only if there's time before 1:40; a clock-jump that lands
		# past ADVAY_TIME leaves the captions on the strip but doesn't stage any NPC movement.
		if LoopState.clock_minutes < LoopState.ADVAY_TIME:
			_beat1_stage = 1
			_advay_forced_visible = true
			advay.position = ADVAY_MIDNIGHT_FROM
	# Rev 5 Beat A: 10:30 PM argument, once per loop. Clock is read, never written.
	if not _beatA_shown and LoopState.clock_minutes >= BEAT_A_MINUTES:
		_beatA_shown = true
		cards.show_caption("argument_1030")
	# Rev 5 Beat C: 5:30 AM drive, once per loop; the variant depends on who holds the keys.
	if not _beatC_shown and LoopState.clock_minutes >= BEAT_C_MINUTES:
		_beatC_shown = true
		var advay_variant: bool = LoopState.keys_holder == "advay"
		cards.show_caption("drive_530_advay" if advay_variant else "drive_530_safe")
		# Rev 6: start Beat C staging. Driver walks to Krish, then both walk to the SUV.
		_beatC_stage = 1
		_beatC_driver = advay if advay_variant else manikandan
		if advay_variant:
			_advay_forced_visible = true

func _nearest_interactable() -> String:
	var best := ""
	var best_d := Spec.INTERACT_RANGE
	var candidates: Array[Node3D] = [manikandan, krishna]
	candidates.append_array(guests)                                      # Rev 7: four party guests are talkable like Mani/Krish
	for npc in candidates:
		var d := Vector2(npc.global_position.x - hari.global_position.x, npc.global_position.z - hari.global_position.z).length()
		if npc.visible and d <= best_d:
			best_d = d
			best = npc.name.to_lower()
	return best

## Rev 7: four talkable billboard NPCs on the deck (Node3D + Sprite "Sprite" via billboard_art, blob shadow),
## positioned clear of every existing NPC, Hari's start, the pool, SUV, the 1:40 walk-in and the Rev 6 staging
## routes. Lower-case node name maps to Story.INTERACTABLES id; _tint_characters reads `guests` for the night tint.
func _build_guests() -> void:
	for info in GUESTS:
		var root := Node3D.new()
		root.name = info.id
		root.position = info.pos
		var sprite: Billboard = Billboard.new()
		sprite.name = "Sprite"
		sprite.art_path = info.art
		sprite.height_m = info.height
		sprite.placeholder_kind = String(info.id).to_lower()
		root.add_child(sprite)
		root.add_child(preload("res://scenes/blob_shadow.gd").new())
		add_child(root)
		guests.append(root)

# --- LoopState signals -------------------------------------------------------------

func _on_loop_started(_index: int) -> void:
	cards.clear()
	whiteout.clear_white(0.8)
	sunrise = 0.0
	headlights.light_energy = 0.0
	hari.position = HARI_START
	hari.velocity = Vector3.ZERO
	hari.reset_physics_interpolation()               # teleport: don't interpolate from the old spot
	# Rev 6: kill any staging tweens still running and reset sprite offsets/flips before repositioning.
	_kill_tween(_lurch_tween); _lurch_tween = null
	_kill_tween(_jitter_tween); _jitter_tween = null
	_kill_tween(_headlights_tween); _headlights_tween = null
	_reset_sprite(advay.get_node("Sprite"))
	_reset_sprite(krishna.get_node("Sprite"))
	_reset_sprite(manikandan_sprite)
	advay.position = ADVAY_AT_CAR
	krishna.position = KRISHNA_START                 # Rev 6 Beat B may have moved him
	manikandan.position = MANIKANDAN_START           # Rev 6 Beat C may have moved him
	_keys_path.clear()
	_beat1_shown = false
	_beat3_shown = false
	_beatA_shown = false
	_beatB_shown = false
	_beatC_shown = false
	_advay_arriving = false
	_advay_forced_visible = false
	_beat1_stage = 0
	_beat1_wait_t = 0.0
	_beat1_lurched = false
	_beatB_stage = 0
	_beatB_jittered = false
	_beatC_stage = 0
	_beatC_driver = null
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
	# Rev 6: if the midnight staging is still running (clock-jump case), end it now so the 1:40
	# walk-in owns Advay cleanly. In normal play Beat 1 has already finished by this point.
	if _beat1_stage in [1, 2, 3]:
		_beat1_stage = 4
		_advay_forced_visible = false
	cards.show_caption("advay_takes_keys" if took_keys else "advay_refused")

## Rev 5 Beat B: 4:45 AM rockets/fire captions ride the existing fire_glow signal (one per loop).
func _on_fire_glow() -> void:
	if _beatB_shown:
		return
	_beatB_shown = true
	cards.show_caption("fire_445")
	# Rev 6: start Beat B staging (Krish runs to the rail, recoils on B3, walks back slowly).
	_beatB_stage = 1

func _on_dawn_crash() -> void:
	# visual twins: headlight sweep from the SUV, camera shake, then the white-out
	# Rev 6: kill the staging headlights tween first so it doesn't fight the crash sweep's ramp to 14.0.
	_kill_tween(_headlights_tween); _headlights_tween = null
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
	# Rev 6: advay may be forced visible for the midnight staging even before his 1:40 arrival.
	advay.visible = LoopState.advay_present() or _advay_forced_visible
	_update_advay(delta)
	_update_krishna(delta)
	_update_manikandan(delta)

## Rev 6: Advay's movement, prioritised: Beat C (drive) > Beat 1 (midnight) > the existing 1:40 arrival/leave logic.
func _update_advay(delta: float) -> void:
	if _beatC_stage > 0 and _beatC_driver == advay:
		_tick_beatC(advay, SUV_DRIVER_POS, delta)
		return
	if _beat1_stage == 1:
		if _step_toward(advay, ADVAY_RAIL_SPOT, NPC_WALK_SPEED, delta):
			_beat1_stage = 2
			_beat1_wait_t = 0.0
		return
	if _beat1_stage == 2:
		return                                                           # held at rail; wait timer ticks in _update_beat_staging
	if _beat1_stage == 3:
		if _step_toward(advay, ADVAY_MIDNIGHT_EXIT, NPC_WALK_SPEED, delta):
			_beat1_stage = 4
			_advay_forced_visible = false
		return
	if not advay.visible:
		return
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

## Rev 6: Krish's movement. Beat C (walk to SUV) takes priority over Beat B (rail / return).
func _update_krishna(delta: float) -> void:
	if _beatC_stage == 2:
		_step_toward(krishna, SUV_PASSENGER_POS, BEAT_C_HURRY_SPEED, delta)
		return
	if _beatC_stage == 1:
		return                                                           # waiting for the driver to reach him
	if _beatB_stage == 1:
		if _step_toward(krishna, KRISH_RAIL_SPOT, KRISH_RUN_SPEED, delta):
			_beatB_stage = 2
		return
	if _beatB_stage == 2:
		return                                                           # held at rail; jitter + transition handled in _update_beat_staging
	if _beatB_stage == 3:
		if _step_toward(krishna, KRISHNA_START, KRISH_WALK_BACK_SPEED, delta):
			_beatB_stage = 4

## Rev 6: Manikandan's movement. He only moves for Beat C's safe variant (he becomes the driver).
func _update_manikandan(delta: float) -> void:
	if _beatC_stage > 0 and _beatC_driver == manikandan:
		_tick_beatC(manikandan, SUV_DRIVER_POS, delta)

## Rev 6: Beat C per-driver tick. Stage 1 walks the driver to Krish's current spot; stage 2 walks both
## of them to the SUV. On both arriving, the SUV headlights' light_energy tweens up. The crash sweep
## (if the night ends in a crash) kills this tween and ramps energy to 14.0 unchanged.
func _tick_beatC(driver: Node3D, driver_target: Vector3, delta: float) -> void:
	if _beatC_stage == 1:
		var approach := krishna.position
		approach.x -= 0.6                                                # stand beside Krish, not on top of him
		if _step_toward(driver, approach, BEAT_C_HURRY_SPEED, delta):
			_beatC_stage = 2
		return
	if _beatC_stage == 2:
		var driver_arrived := _step_toward(driver, driver_target, BEAT_C_HURRY_SPEED, delta)
		if driver_arrived and krishna.position.distance_to(SUV_PASSENGER_POS) < 0.1:
			_beatC_stage = 3
			_raise_headlights()

## Rev 6: once-per-frame updates for the staging timers and sprite tweens.
func _update_beat_staging(delta: float) -> void:
	# If the 1:40 event has fired (jump-the-clock in tests), end any still-running midnight staging.
	if LoopState.flags.get("ADVAY_DONE", false) and _beat1_stage in [1, 2, 3]:
		_beat1_stage = 4
		_advay_forced_visible = false
	# Beat 1 lurch: fire when M1 is on the strip (he lurches forward in a throw).
	if _beat1_stage in [1, 2] and not _beat1_lurched:
		if String(cards.caption_line.get("id", "")) == "M1":
			_beat1_lurched = true
			_play_advay_lurch()
	# Beat 1 hold-at-rail timer: after a wait roughly spanning M1..M3, start walking back.
	if _beat1_stage == 2:
		_beat1_wait_t += delta
		if _beat1_wait_t >= BEAT1_RAIL_SECONDS:
			_beat1_stage = 3
	# Beat B jitter: fire when B3 is on the strip (recoil + shake), then start walking back.
	if _beatB_stage == 2 and not _beatB_jittered:
		if String(cards.caption_line.get("id", "")) == "B3":
			_beatB_jittered = true
			_play_krish_jitter()
			_beatB_stage = 3

## Rev 6: move an NPC toward target at `speed` m/s; flip its sprite along x the way billboard_art's
## flip_h convention does. Returns true if the NPC is within 0.02 m of the target.
func _step_toward(npc: Node3D, target: Vector3, speed: float, delta: float) -> bool:
	var before := npc.position
	npc.position = npc.position.move_toward(target, speed * delta)
	var dx := npc.position.x - before.x
	if absf(dx) > 0.0001:
		(npc.get_node("Sprite") as Sprite3D).flip_h = dx < 0.0
	return npc.position.distance_to(target) < 0.02

func _play_advay_lurch() -> void:
	_kill_tween(_lurch_tween)
	var sprite: Sprite3D = advay.get_node("Sprite")
	sprite.offset = Vector2.ZERO
	_lurch_tween = create_tween()
	_lurch_tween.tween_property(sprite, "offset:y", -24.0, 0.12)
	_lurch_tween.tween_property(sprite, "offset:y", 0.0, 0.22)

func _play_krish_jitter() -> void:
	_kill_tween(_jitter_tween)
	var sprite: Sprite3D = krishna.get_node("Sprite")
	sprite.offset = Vector2.ZERO
	_jitter_tween = create_tween()
	for i in 6:
		var ox: float = 8.0 if i % 2 == 0 else -8.0
		_jitter_tween.tween_property(sprite, "offset:x", ox, 0.07)
	_jitter_tween.tween_property(sprite, "offset:x", 0.0, 0.1)

func _raise_headlights() -> void:
	_kill_tween(_headlights_tween)
	_headlights_tween = create_tween()
	_headlights_tween.tween_property(headlights, "light_energy", HEADLIGHTS_STAGE_ENERGY, 0.6)

func _reset_sprite(sprite: Sprite3D) -> void:
	sprite.flip_h = false
	sprite.offset = Vector2.ZERO

func _kill_tween(t: Tween) -> void:
	if t != null and t.is_valid():
		t.kill()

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
	var pairs: Array = [[hari, hari_sprites], [manikandan, [manikandan_sprite]], [advay, [advay.get_node("Sprite")]], [krishna, [krishna.get_node("Sprite")]]]
	for g in guests:
		pairs.append([g, [g.get_node("Sprite")]])                        # Rev 7: guests get the same night/dawn tint as the existing NPCs
	for pair in pairs:
		var x: float = pair[0].global_position.x
		var warm := smoothstep(4.0, 6.0, x) * (1.0 - smoothstep(19.0, 21.0, x))   # under the string lights
		var lit := night.lerp(Color(1.0, 0.94, 0.84), warm * 0.85)
		for sprite: Sprite3D in pair[1]:
			sprite.modulate = lit.lerp(dawn, t_dawn).lerp(Color.WHITE, sunrise)
