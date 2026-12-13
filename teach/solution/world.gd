extends Node
## World: owns the night's clock and the facts Advay plans about. Autoload "World".
## A small copy of the game's LoopState timeline: every event fires inside _set_clock(),
## in order, so a test that jumps the clock sees each event's result on the next line.

signal fact_changed(fact: String, value: Variant)
signal keys_exchanged(from_holder: String, to_holder: String)
signal dawn(crashed: bool)

const NIGHT_START := 20 * 60               ## 8:00 PM
const NIGHT_END := 29 * 60 + 55            ## 5:55 AM
const NIGHT_REAL_SECONDS := 180.0          ## real seconds for the whole night at 1x
const FAST_FORWARD := 8.0                  ## hold T
const MIDNIGHT := 24 * 60                  ## 12:00 AM: Selvam humiliates Advay; Advay plans
const ADVAY_TIME := 25 * 60 + 40           ## 1:40 AM: Advay acts on his plan
const DAWN_TIME := 29 * 60 + 50            ## 5:50 AM: crash if Advay committed to driving

var clock_minutes := float(NIGHT_START)
var loop_index := 1
var facts := {}                            ## keys_holder: car / manikandan / advay; mani_loyal; departure_committed
var flags := {}
var outcome := ""                          ## "", "crash" or "safe"
var fast_forward := false
var test_hold_clock := false               ## tests stop the clock and move it with test_advance_to()
var agent: Node = null                     ## AdvayAgent registers itself here

func _ready() -> void:
	_ensure_debug_action()
	start_loop(1)

## F9 toggles the GOAP debug overlay. Defined in code so both teaching projects share it.
func _ensure_debug_action() -> void:
	if InputMap.has_action("debug_ai"):
		return
	InputMap.add_action("debug_ai")
	var ev := InputEventKey.new()
	ev.keycode = KEY_F9
	InputMap.action_add_event("debug_ai", ev)

func start_loop(index: int) -> void:
	loop_index = index
	clock_minutes = float(NIGHT_START)
	facts = {"keys_holder": "car", "mani_loyal": false, "departure_committed": false}
	flags = {"MIDNIGHT_DONE": false, "ADVAY_DONE": false, "DAWN_DONE": false}
	outcome = ""
	if agent:
		agent.reset()

func _process(delta: float) -> void:
	if test_hold_clock or outcome != "":
		return
	var rate := (NIGHT_END - NIGHT_START) / NIGHT_REAL_SECONDS
	_set_clock(clock_minutes + delta * rate * (FAST_FORWARD if fast_forward else 1.0))

func test_advance_to(minutes: float) -> void:
	_set_clock(minutes)

func _set_clock(minutes: float) -> void:
	clock_minutes = minf(minutes, NIGHT_END)
	if clock_minutes >= MIDNIGHT and not flags.MIDNIGHT_DONE:
		flags.MIDNIGHT_DONE = true
		if agent:
			agent.plan_now("Midnight: Selvam humiliated him")
	if clock_minutes >= ADVAY_TIME and not flags.ADVAY_DONE:
		flags.ADVAY_DONE = true
		if agent:
			agent.execute_plan()
	if clock_minutes >= DAWN_TIME and not flags.DAWN_DONE:
		flags.DAWN_DONE = true
		clock_minutes = DAWN_TIME
		outcome = "crash" if facts.departure_committed else "safe"
		dawn.emit(outcome == "crash")

## The world-state update hook. `witnessed` is false for things Advay can't see,
## such as Hari's private talk with Manikandan.
func set_fact(fact: String, value: Variant, witnessed := true) -> void:
	if facts.get(fact) == value:
		return
	facts[fact] = value
	fact_changed.emit(fact, value)
	if witnessed and agent:
		agent.on_fact_changed(fact, value)

## Moves the keys and records who had them before ("update the previous ownership").
func give_keys(to_holder: String) -> void:
	var from_holder: String = facts.keys_holder
	facts.keys_holder = to_holder
	keys_exchanged.emit(from_holder, to_holder)

## Loop 2 onwards, before 1:40: Hari asks Manikandan about Selvam. Manikandan keeps the keys.
## Advay doesn't see this happen.
func ask_about_selvam() -> bool:
	if loop_index < 2 or clock_minutes >= ADVAY_TIME or facts.mani_loyal:
		return false
	set_fact("mani_loyal", true, false)
	if facts.keys_holder != "manikandan":
		give_keys("manikandan")
	return true

func clock_text() -> String:
	var m := int(clock_minutes) % (24 * 60)
	var h := m / 60
	var suffix := "AM" if h < 12 else "PM"
	var h12 := h % 12
	if h12 == 0:
		h12 = 12
	return "%d:%02d %s" % [h12, m % 60, suffix]
