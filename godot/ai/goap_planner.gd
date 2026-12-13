extends RefCounted
## Forward uniform-cost search over world states (Dijkstra; GOAP's planner, Orkin 2006, searches the same
## space). Nodes are world states, edges are usable actions, edge weight is the action's cost.
## Deterministic: no randomness, and equal-cost ties go to the node pushed first, i.e. to the earlier
## action in the list. Returns the cheapest action sequence that satisfies `goal`, or [] if none does.

const MAX_EXPANSIONS := 2000

static func plan(start: Dictionary, goal: Dictionary, actions: Array) -> Array:
	if satisfies(start, goal):
		return []
	var open: Array = [{"state": start, "cost": 0.0, "order": 0, "path": []}]
	var best_cost := {key_of(start): 0.0}
	var pushed := 1
	var expansions := 0
	while not open.is_empty() and expansions < MAX_EXPANSIONS:
		var i := _cheapest(open)
		var node: Dictionary = open[i]
		open.remove_at(i)
		if satisfies(node.state, goal):
			return node.path
		expansions += 1
		for action in actions:
			if not action.usable_in(node.state):
				continue
			var next: Dictionary = action.applied_to(node.state)
			var cost: float = node.cost + action.cost
			var key := key_of(next)
			if best_cost.has(key) and best_cost[key] <= cost:
				continue                     # visited at the same or lower cost
			best_cost[key] = cost
			open.append({"state": next, "cost": cost, "order": pushed, "path": node.path + [action]})
			pushed += 1
	return []

static func plan_cost(plan_actions: Array) -> float:
	var total := 0.0
	for action in plan_actions:
		total += action.cost
	return total

static func names(plan_actions: Array) -> Array[String]:
	var out: Array[String] = []
	for action in plan_actions:
		out.append(action.name)
	return out

static func satisfies(state: Dictionary, conditions: Dictionary) -> bool:
	for fact in conditions:
		if state.get(fact, false) != conditions[fact]:
			return false
	return true

## Canonical key for the visited set: true facts only, sorted, so equal states share one key.
static func key_of(state: Dictionary) -> String:
	var facts: Array = []
	for fact in state:
		if state[fact]:
			facts.append(fact)
	facts.sort()
	return ",".join(facts)

static func _cheapest(open: Array) -> int:
	var best := 0
	for i in range(1, open.size()):
		var a: Dictionary = open[i]
		var b: Dictionary = open[best]
		if a.cost < b.cost or (a.cost == b.cost and a.order < b.order):
			best = i
	return best
