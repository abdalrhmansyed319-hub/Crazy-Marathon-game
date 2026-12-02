extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene = load("res://RigDecisionComparison.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	if scene.skeletons.size() != 2 or scene.skeletons[0].get_bone_count() != 29 or scene.skeletons[1].get_bone_count() != 17:
		_fail("Missing expected skeletons")
		return
	var mesh_a := _find_mesh(scene.get_node("Original"))
	var mesh_b := _find_mesh(scene.get_node("Candidate"))
	if mesh_a == null or mesh_b == null or mesh_a.skin == null or mesh_b.skin == null:
		_fail("Imported mesh or skin missing")
		return
	var array_a := mesh_a.mesh.surface_get_arrays(0)
	var array_b := mesh_b.mesh.surface_get_arrays(0)
	if array_a[Mesh.ARRAY_VERTEX].size() != 47374 or array_b[Mesh.ARRAY_VERTEX].size() != 47374:
		_fail("Unexpected imported vertex counts")
		return
	if array_a[Mesh.ARRAY_VERTEX] != array_b[Mesh.ARRAY_VERTEX] or array_a[Mesh.ARRAY_TEX_UV] != array_b[Mesh.ARRAY_TEX_UV]:
		_fail("Imported geometry or UVs differ")
		return
	if array_b[Mesh.ARRAY_BONES].size() != 189496 or array_b[Mesh.ARRAY_WEIGHTS].size() != 189496 or mesh_b.skin.get_bind_count() != 17:
		_fail("Replacement skin arrays or binds missing")
		return
	print("Imported meshes: 47374 equal vertices and UVs; replacement: 17 skin binds")
	for name in scene.PROBES:
		scene.selected = name
		scene.apply_probe(1.0)
		for side in range(2):
			var bone: int = scene.skeletons[side].find_bone(scene.PROBES[name][0][side])
			if bone < 0 or scene.skeletons[side].get_bone_pose_rotation(bone).angle_to(scene.initial[side][bone]) < 0.01:
				_fail("Probe did not move: " + name)
				return
		scene.reset_pose()
		for side in range(2):
			for i in range(scene.skeletons[side].get_bone_count()):
				if scene.skeletons[side].get_bone_pose_rotation(i) != scene.initial[side][i]:
					_fail("Reset failed")
					return
	print("RIG_DECISION_SMOKE PASS: 29/17 joints, ten diagnostic pose controls, reset; no graphical review")
	quit(0)
func _fail(reason: String) -> void:
	push_error("RIG_DECISION_SMOKE FAIL: " + reason)
	quit(1)

func _find_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D: return node as MeshInstance3D
	for child in node.get_children():
		var found := _find_mesh(child)
		if found != null: return found
	return null
