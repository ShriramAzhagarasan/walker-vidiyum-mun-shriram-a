extends RefCounted
## One GOAP action: what must be true before it (preconditions), what becomes true after
## it (effects), and what it costs. States are Dictionaries of fact -> value; a fact that
## isn't in a state counts as false.

var name: String
var preconditions: Dictionary
var effects: Dictionary
var cost: float

func _init(action_name := "", pre := {}, eff := {}, action_cost := 1.0) -> void:
	name = action_name
	preconditions = pre
	effects = eff
	cost = action_cost
