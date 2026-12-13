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
	# TODO (Exercise 4, part 1): when the "debug_ai" action (F9) is just pressed, flip
	# panel.visible. While the panel is visible, call refresh() every frame.
	pass

func refresh() -> void:
	# TODO (Exercise 4, part 2): write Advay's planning state into label.text, one item per line:
	#   "Goal: <agent.current_goal>"
	#   "Plan (cost <agent.plan_cost()>):" then each of agent.plan_names() as " 1. WalkToCar",
	#      with ">" instead of the leading space on the step at agent.step_index
	#   "Step: <step_index + 1> of <plan size>", or "Step: done" once every step has run
	#   "Last replan: <agent.last_replan_reason>"
	pass
