extends Node3D
## CHANGE-BRIEF Revision 3, amendment (2026-12-20, Shriram's decision "SUV only, explain"):
## only the SUV model is placed in the night slice. Run 5's look-check stills
## (evidence/a10/look-run5/) showed the rock_shrine and fence_segment can't be seen from any
## camera (the deck edge hides the sand 3 m below at the deck camera; at z = 12 only one post
## shows). The beach backdrop (beach_backdrop.png) already paints both. The shrine and fence
## stay in a3_showcase.tscn only. Placing them here where no camera sees them would just double
## what the painting already shows, so this script leaves them out on purpose.
##
## The SUV stays: suv.glb goes on the existing SUV node, replacing A2's flat card. SUV node
## position, its Headlights SpotLight3D child and Deck/Bounds/Suv collider are untouched.
## A2's flat card is hidden rather than removed: if suv.glb is missing, fallback_prop.gd's
## card stays visible.

const SUV_GLB := "res://assets/models/suv.glb"

func _ready() -> void:
	_place_suv()

func _place_suv() -> void:
	var suv_node := get_parent().get_node_or_null("SUV") as Node3D
	if suv_node == null or not ResourceLoader.exists(SUV_GLB):
		return                      # missing .glb: fallback_prop.gd's flat card stays visible
	for child in suv_node.get_children():
		if child is MeshInstance3D:
			(child as MeshInstance3D).visible = false
	var model := (load(SUV_GLB) as PackedScene).instantiate() as Node3D
	model.name = "Model"
	suv_node.add_child(model)
