extends "res://tests/harness.gd"
## CHANGE-BRIEF Revision 3 + its 2026-12-20 amendment: only the SUV model is placed in the
## night slice (the shrine and fence stayed invisible from every camera at run 5, see the
## amendment). Loads slice.tscn and checks placement from scene state only (frame-counted;
## headless draws nothing, so the look check is Shriram's). Verifies: exactly one suv.glb
## instance, no rock_shrine.glb or fence_segment.glb instance anywhere in the slice (so a
## hidden copy cannot come back unnoticed), the SUV's scale is (1, 1, 1), its lowest mesh y
## sits on the floor (y = 0 ± 0.02 m), its mesh AABB centre on x/z matches the SUV collider
## within 0.05 m, A2's flat SUV card is hidden, and the Headlights child of SUV still exists.

const SUV_GLB := "res://assets/models/suv.glb"
const SHRINE_GLB := "res://assets/models/rock_shrine.glb"
const FENCE_GLB := "res://assets/models/fence_segment.glb"
const FLOOR_TOL := 0.02
const CENTRE_TOL := 0.05

func run() -> bool:
	ls.test_hold_clock = true
	var slice: Node = load("res://scenes/slice.tscn").instantiate()
	root.add_child(slice)
	await steps(3)
	var instances := _find_glb_instances(slice, {})
	var suvs: Array = instances.get(SUV_GLB, [])
	var shrines: Array = instances.get(SHRINE_GLB, [])
	var fences: Array = instances.get(FENCE_GLB, [])
	check("exactly one suv.glb instance in the slice", suvs.size() == 1, "%d instances" % suvs.size())
	check("no rock_shrine.glb instance in the slice (amendment: shrine stays in a3_showcase only)",
		shrines.size() == 0, "%d instances" % shrines.size())
	check("no fence_segment.glb instance in the slice (amendment: fence stays in a3_showcase only)",
		fences.size() == 0, "%d instances" % fences.size())
	if suvs.size() == 1:
		var suv_node: Node3D = slice.get_node("SUV")
		var suv_collider: CollisionShape3D = slice.get_node("Deck/Bounds/Suv")
		check("SUV node at the brief position (2.4, 0, -2.2) (unchanged by this run)",
			suv_node.position.is_equal_approx(Vector3(2.4, 0, -2.2)), str(suv_node.position))
		check("Headlights child of SUV is still a SpotLight3D (dawn white-out unchanged)",
			suv_node.get_node_or_null("Headlights") is SpotLight3D, suv_node.get_node_or_null("Headlights"))
		var visible_cards := 0
		var hidden_cards := 0
		for c in suv_node.get_children():
			if c is MeshInstance3D:
				if (c as MeshInstance3D).visible:
					visible_cards += 1
				else:
					hidden_cards += 1
		check("the flat A2 SUV card (direct MeshInstance3D child of SUV) is not visible",
			visible_cards == 0, "%d visible, %d hidden" % [visible_cards, hidden_cards])
		_check_suv(suvs[0], Vector2(suv_collider.position.x, suv_collider.position.z))
	slice.queue_free()
	await steps(1)
	return true

func _find_glb_instances(node: Node, out: Dictionary) -> Dictionary:
	for child in node.get_children():
		if child is Node3D and child.scene_file_path != "":
			var path: String = child.scene_file_path
			if path == SUV_GLB or path == SHRINE_GLB or path == FENCE_GLB:
				if not out.has(path):
					out[path] = []
				(out[path] as Array).append(child)
		_find_glb_instances(child, out)
	return out

func _check_suv(model: Node3D, centre_xz: Vector2) -> void:
	check("suv node scale = (1, 1, 1)", model.scale.is_equal_approx(Vector3.ONE), str(model.scale))
	var aabb := _mesh_aabb_world(model)
	check("suv has a mesh (AABB non-empty)", aabb.size.y > 0.0, "size=%s" % aabb.size)
	check("suv lowest mesh y ≈ 0.0 m ± %.2f m (on the deck floor)" % FLOOR_TOL,
		absf(aabb.position.y - 0.0) <= FLOOR_TOL, "min_y = %+.4f" % aabb.position.y)
	var cx := (aabb.position.x + aabb.end.x) / 2.0
	var cz := (aabb.position.z + aabb.end.z) / 2.0
	check("suv centred on the SUV collider x/z within %.2f m" % CENTRE_TOL,
		absf(cx - centre_xz.x) <= CENTRE_TOL and absf(cz - centre_xz.y) <= CENTRE_TOL,
		"centre = (%.3f, %.3f) vs collider (%.3f, %.3f)" % [cx, cz, centre_xz.x, centre_xz.y])

func _mesh_aabb_world(root_node: Node3D) -> AABB:
	var lo := Vector3(INF, INF, INF)
	var hi := Vector3(-INF, -INF, -INF)
	var hit := false
	for n in _walk(root_node, []):
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var mi := n as MeshInstance3D
			for s in mi.mesh.get_surface_count():
				var arrays: Array = mi.mesh.surface_get_arrays(s)
				var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				for v in verts:
					var w := mi.global_transform * v
					lo = lo.min(w)
					hi = hi.max(w)
					hit = true
	if not hit:
		return AABB()
	return AABB(lo, hi - lo)

func _walk(node: Node, out: Array) -> Array:
	out.append(node)
	for c in node.get_children():
		_walk(c, out)
	return out
