extends RefCounted
## Advay's goal-oriented planner (CHANGE-BRIEF A9 D.1). Owned by LoopState and driven only by its timeline:
## - midnight (Selvam has just humiliated him): plan from what he believes;
## - any world change LoopState reports: re-read what he can see, replan if his plan no longer holds;
## - 1:40 AM: carry out the plan, synchronously, inside the same clock event (§0 consequence).
## He doesn't know Manikandan has promised Hari the keys until he asks and is refused (D.1 decision 2);
## the refusal teaches him, his plan breaks, and he replans to his fallback goal.
## Never touches presentation; LoopState emits every signal, exactly as before (test_a9_pins.gd).

const Action := preload("res://ai/goap_action.gd")
const Planner := preload("res://ai/goap_planner.gd")

const GOALS := [
	{"id": "drive_off", "label": "Drive off at dawn (prove nobody controls him)", "facts": {"departure_committed": true}},
	{"id": "save_face", "label": "Save face (retreat to the deck)", "facts": {"saved_face": true}},
]

var actions: Array = [
	Action.new("WalkToCar", {}, {"at_car": true}, 1),
	Action.new("TakeKeysFromCar", {"at_car": true, "keys_in_car": true}, {"has_keys": true, "keys_in_car": false}, 1),
	Action.new("DemandKeysFromMani", {"at_car": true, "keys_with_mani": true, "mani_loyal": false}, {"has_keys": true, "keys_with_mani": false}, 2),
	Action.new("Drive", {"has_keys": true}, {"departure_committed": true}, 1),
	Action.new("SulkOnDeck", {}, {"saved_face": true}, 1),
]

var beliefs: Dictionary = {}
var goal: Dictionary = {}
var plan: Array = []
var step := 0                       ## index of the action being (or next to be) carried out
var last_replan_reason := ""
var last_replan_clock := -1.0
var replans := 0
var departure_committed := false
var history: Array[String] = []     ## every decision, in order (debug view and tests)

func reset() -> void:
	beliefs = {"at_car": false, "keys_in_car": false, "keys_with_mani": false, "mani_loyal": false, "has_keys": false}
	goal = {}
	plan = []
	step = 0
	last_replan_reason = ""
	last_replan_clock = -1.0
	replans = 0
	departure_committed = false
	history.clear()

## What Advay can see. keys_holder "car" reads as "keys with Mani": Mani is the driver and the keys are in
## his car (D.1 decision 1). Whether Mani is loyal to Hari is NOT visible; only a refusal reveals it.
func observe(keys_holder: String) -> void:
	beliefs.keys_with_mani = keys_holder == "car" or keys_holder == "manikandan"
	beliefs.has_keys = keys_holder == "advay"

func replan(reason: String, clock: float) -> void:
	goal = {}
	plan = []
	step = 0
	for g in GOALS:
		var found: Array = Planner.plan(beliefs, g.facts, actions)
		if not found.is_empty() or Planner.satisfies(beliefs, g.facts):
			goal = g
			plan = found
			break
	last_replan_reason = reason
	last_replan_clock = clock
	replans += 1
	history.append("%s: %s -> %s [%s] cost %s" % [_clock_text(clock), reason, goal.get("id", "none"), " > ".join(plan_names()), plan_cost()])

## LoopState reports a world change. Replan only if the plan he is following no longer holds.
func on_world_changed(keys_holder: String, what: String, clock: float) -> void:
	if goal.is_empty():
		return
	observe(keys_holder)
	if not _plan_still_valid():
		replan("world changed: " + what, clock)

## 1:40 AM. `world` is LoopState: it owns the keys and emits the signals.
func act(world: Object, clock: float) -> void:
	observe(world.keys_holder)
	if goal.is_empty():
		replan("1:40, no plan yet", clock)
	var guard := 0
	while step < plan.size() and guard < 16:
		guard += 1
		var action: Object = plan[step]
		if not action.usable_in(beliefs):
			replan("%s no longer possible" % action.name, clock)
			continue
		match action.name:
			"DemandKeysFromMani":
				if world.manikandan_refuses():
					beliefs.mani_loyal = true
					world.advay_refused()
					replan("Manikandan refused: he is keeping the keys for Hari", clock)
					continue
				world.advay_takes_keys()
			"Drive":
				departure_committed = true
		beliefs = action.applied_to(beliefs)
		step += 1

func plan_names() -> Array[String]:
	return Planner.names(plan)

func plan_cost() -> float:
	return Planner.plan_cost(plan)

func goal_id() -> String:
	return goal.get("id", "")

func sulking() -> bool:
	return goal_id() == "save_face"

## Text for the F9 debug view (ui/goap_debug_overlay.gd).
func debug_text() -> String:
	if goal.is_empty():
		return "ADVAY · GOAP   [F9]\nGoal:  none yet (he plans at midnight, after Selvam humiliates him)"
	var steps: Array[String] = []
	for i in plan.size():
		var marker := "▶ " if i == step else ("✓ " if i < step else "  ")
		steps.append(marker + plan[i].name)
	return "ADVAY · GOAP   [F9]\nGoal:  %s\nPlan (cost %d):\n%s\nStep:  %s\nLast replan (%s): %s" % [
		goal.label, plan_cost(), "\n".join(steps) if not steps.is_empty() else "  (goal already met)",
		"%d/%d %s" % [step + 1, plan.size(), plan[step].name] if step < plan.size() else "done",
		_clock_text(last_replan_clock), last_replan_reason]

func _plan_still_valid() -> bool:
	var state := beliefs.duplicate()
	for i in range(step, plan.size()):
		if not plan[i].usable_in(state):
			return false
		state = plan[i].applied_to(state)
	return Planner.satisfies(state, goal.facts)

static func _clock_text(minutes: float) -> String:
	if minutes < 0:
		return "--"
	var m := int(minutes) % (24 * 60)
	var h := m / 60
	return "%d:%02d %s" % [12 if h % 12 == 0 else h % 12, m % 60, "AM" if h < 12 else "PM"]
