extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene = load("res://SkinRepairComparison.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	if scene.skeletons.size() != 2 or scene.rests.size() != 2:
		_fail("Both skeletons were not loaded")
		return
	var original: Skeleton3D = scene.skeletons[0]
	var candidate: Skeleton3D = scene.skeletons[1]
	if original.get_bone_count() != 29 or candidate.get_bone_count() != 29:
		_fail("Wrong skeleton size")
		return
	for i in range(29):
		if original.get_bone_name(i) != candidate.get_bone_name(i) or original.get_bone_parent(i) != candidate.get_bone_parent(i) or not original.get_bone_rest(i).is_equal_approx(candidate.get_bone_rest(i)):
			_fail("Skeleton hierarchy or rest transform differs")
			return
	var original_mesh := _find_mesh(scene.get_node("Original"))
	var candidate_mesh := _find_mesh(scene.get_node("Candidate"))
	if original_mesh == null or candidate_mesh == null:
		_fail("Imported mesh missing")
		return
	var before := original_mesh.mesh.surface_get_arrays(0)
	var after := candidate_mesh.mesh.surface_get_arrays(0)
	if before[Mesh.ARRAY_VERTEX].size() != 47374 or after[Mesh.ARRAY_VERTEX].size() != 47374 or before[Mesh.ARRAY_WEIGHTS].size() != 189496 or after[Mesh.ARRAY_WEIGHTS].size() != 189496:
		_fail("Imported skin arrays have unexpected size")
		return
	var differences := 0
	for i in range(before[Mesh.ARRAY_WEIGHTS].size()):
		if abs(before[Mesh.ARRAY_WEIGHTS][i] - after[Mesh.ARRAY_WEIGHTS][i]) > 0.00001:
			differences += 1
	if differences == 0:
		_fail("Godot imported no changed weights")
		return
	print("Imported skin-weight entries differing: ", differences)
	for bone in ["Bone_010", "Bone_015"]:
		scene._select(bone)
		scene.running = true
		scene._process(1.0)
		for i in range(2):
			var sk: Skeleton3D = scene.skeletons[i]
			if sk.get_bone_pose_rotation(sk.find_bone(bone)).angle_to(scene.rests[i]) < 0.01:
				_fail("Bone probe did not move")
				return
		scene.running = false
		scene._reset()
		for i in range(2):
			var sk: Skeleton3D = scene.skeletons[i]
			if sk.get_bone_pose_rotation(sk.find_bone(bone)) != scene.rests[i]:
				_fail("Reset failed")
				return
	print("SKIN_COMPARISON_SMOKE PASS: both skeletons, two isolated probes and reset; no graphical validation")
	quit(0)
func _fail(reason: String) -> void:
	push_error("SKIN_COMPARISON_SMOKE FAIL: " + reason)
	quit(1)

func _find_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for child in node.get_children():
		var found := _find_mesh(child)
		if found != null:
			return found
	return null
