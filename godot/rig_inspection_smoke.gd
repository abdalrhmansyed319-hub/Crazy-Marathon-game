extends SceneTree
## Exercises diagnostic controls and neutral restore, not rendering or anatomy.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://RigInspection.tscn") as PackedScene
	if packed == null:
		_fail("Cannot load RigInspection.tscn")
		return
	var scene = packed.instantiate()
	root.add_child(scene)
	await process_frame
	if scene.skeleton == null or scene.skeleton.get_bone_count() != 29:
		_fail("Original skeleton missing or wrong count")
		return
	if scene.row_to_bone.size() != 29 or scene.marker_nodes.size() != 29:
		_fail("Hierarchy or markers incomplete")
		return
	for row in range(29):
		scene._on_bone_selected(row)
		var bone: int = scene.selected_bone
		for axis in range(3):
			scene.axis_control.select(axis)
			scene._on_angle_changed(5.0)
			var difference: float = scene.skeleton.get_bone_pose_rotation(bone).angle_to(scene.neutral_rotations[bone])
			if abs(difference) < 0.01:
				_fail("Probe did not rotate bone %d axis %d" % [bone, axis])
				return
			scene.reset_neutral()
			for i in range(29):
				if scene.skeleton.get_bone_pose_position(i) != scene.neutral_positions[i] or scene.skeleton.get_bone_pose_rotation(i) != scene.neutral_rotations[i] or scene.skeleton.get_bone_pose_scale(i) != scene.neutral_scales[i]:
					_fail("Neutral reset differs on bone %d" % i)
					return
	await process_frame
	print("RIG_SMOKE PASS: 29 bones, 87 local-axis probes, exact stored-TRS resets; visuals not tested")
	quit(0)

func _fail(message: String) -> void:
	push_error("RIG_SMOKE FAIL: " + message)
	quit(1)
