extends CanvasLayer
## F9 (input action "debug_ai") shows Advay's goal, plan, current step and last replan.
## Exercise 4.

@export var agent_path: NodePath
@onready var panel: Control = $Panel
@onready var label: Label = $Panel/Label
var agent: Node

func _ready() -> void:
	agent = get_node_or_null(agent_path)
	panel.visible = false

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("debug_ai"):
		panel.visible = not panel.visible
	if panel.visible:
		refresh()

func refresh() -> void:
	if agent == null:
		label.text = "No agent"
		return
	var lines: Array[String] = ["GOAP: Advay", "Goal: %s" % agent.current_goal]
	var names: Array = agent.plan_names()
	lines.append("Plan (cost %d):" % int(agent.plan_cost()))
	for i in names.size():
		lines.append("%s %d. %s" % [">" if i == agent.step_index else " ", i + 1, names[i]])
	if names.is_empty():
		lines.append("  (no plan)")
	if agent.step_index >= names.size() and not names.is_empty():
		lines.append("Step: done")
	else:
		lines.append("Step: %d of %d" % [agent.step_index + 1, names.size()])
	lines.append("Last replan: %s" % agent.last_replan_reason)
	label.text = "\n".join(lines)
