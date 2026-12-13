extends Node3D
## Greybox scene: clock and outcome HUD, plus the keys a player needs.
## Space: ask Manikandan about Selvam (loop 2+, before 1:40). Hold T: x8. R: next loop. F9: GOAP view.

@onready var hud: Label = $HudLayer/Hud

func _process(_delta: float) -> void:
	World.fast_forward = Input.is_physical_key_pressed(KEY_T)
	if Input.is_action_just_pressed("ui_accept"):
		World.ask_about_selvam()
	if Input.is_physical_key_pressed(KEY_R) and World.outcome != "":
		World.start_loop(World.loop_index + 1)
	var line := "Loop %d   %s   keys: %s" % [World.loop_index, World.clock_text(), World.facts.keys_holder]
	if World.outcome == "crash":
		line += "\nDAWN: Advay drove. The car crashed on ECR.  (R: loop again)"
	elif World.outcome == "safe":
		line += "\nDAWN: the keys stayed with Manikandan. Safe.  (R: loop again)"
	line += "\nSpace: ask Manikandan about Selvam (loop 2+)   T: hold x8   F9: GOAP view"
	hud.text = line
