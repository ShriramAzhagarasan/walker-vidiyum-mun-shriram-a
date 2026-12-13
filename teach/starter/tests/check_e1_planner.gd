extends "res://tests/harness.gd"
## Exercise 1: the planner picks the cheapest valid plan, not the shortest.
## Fixtures are made-up action sets with competing routes; Advay plans them through the
## real midnight event.

const A := preload("res://ai/goap_action.gd")

func run() -> bool:
	failure_message = "Planner did not select the lowest-cost valid action sequence."
	hint = "keep the open list ordered by total cost so far (add each action's cost), " \
		+ "not by number of steps, and skip states you have already expanded."

	# Fixture 1: two three-step routes; the cheaper one is listed second.
	var routes := [
		A.new("WalkToCar", {}, {"at_car": true}, 1),
		A.new("BribeValet", {"at_car": true}, {"has_keys": true}, 2),
		A.new("TakeKeysFromCar", {"at_car": true, "keys_in_car": true}, {"has_keys": true, "keys_in_car": false}, 1),
		A.new("Drive", {"has_keys": true}, {"departure_committed": true}, 1),
	]
	new_night(1, routes, {"keys_in_car": true})
	world.test_advance_to(world.MIDNIGHT)
	check("E1.1 equal length: picks WalkToCar > TakeKeysFromCar > Drive (cost 3) over the bribe (cost 4)",
		agent.plan_names() == ["WalkToCar", "TakeKeysFromCar", "Drive"] and agent.plan_cost() == 3.0,
		"%s cost %s" % [agent.plan_names(), agent.plan_cost()])

	# Fixture 2: a two-step route that costs more than a three-step one.
	var shortcut := [
		A.new("WalkToCar", {}, {"at_car": true}, 1),
		A.new("Hotwire", {"at_car": true}, {"departure_committed": true}, 5),
		A.new("TakeKeysFromCar", {"at_car": true, "keys_in_car": true}, {"has_keys": true, "keys_in_car": false}, 1),
		A.new("Drive", {"has_keys": true}, {"departure_committed": true}, 1),
	]
	new_night(1, shortcut, {"keys_in_car": true})
	world.test_advance_to(world.MIDNIGHT)
	check("E1.2 fewer steps is not cheaper: 3 steps (cost 3) beat Walk > Hotwire (2 steps, cost 6)",
		agent.plan_names() == ["WalkToCar", "TakeKeysFromCar", "Drive"] and agent.plan_cost() == 3.0,
		"%s cost %s" % [agent.plan_names(), agent.plan_cost()])

	# Same night five times: identical plans (deterministic tie-breaking and search).
	var seen := {}
	for i in 5:
		new_night(1, routes, {"keys_in_car": true})
		world.test_advance_to(world.MIDNIGHT)
		seen[str(agent.plan_names())] = true
	check("E1.3 five identical nights give one identical plan", seen.size() == 1, seen.keys())

	# Equal cost: the action listed first wins.
	var tie := [
		A.new("WalkToCar", {}, {"at_car": true}, 1),
		A.new("TakeSpareKeys", {"at_car": true}, {"has_keys": true}, 1),
		A.new("TakeKeysFromCar", {"at_car": true}, {"has_keys": true}, 1),
		A.new("Drive", {"has_keys": true}, {"departure_committed": true}, 1),
	]
	new_night(1, tie, {})
	world.test_advance_to(world.MIDNIGHT)
	check("E1.4 equal-cost tie resolves by action order (TakeSpareKeys is listed first)",
		agent.plan_names() == ["WalkToCar", "TakeSpareKeys", "Drive"], agent.plan_names())

	# Unreachable: no action ever gives keys or a way to save face.
	new_night(1, [A.new("WalkToCar", {}, {"at_car": true}, 1)], {})
	world.test_advance_to(world.MIDNIGHT)
	check("E1.5 unreachable goal: empty plan, no crash", agent.plan_names().is_empty(), agent.plan_names())

	new_night(1)   # leave the game's own actions in place
	return true
