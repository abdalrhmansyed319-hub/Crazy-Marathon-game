extends SceneTree
## Tests controls and pose restoration, not graphical deformation quality.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene = load("res://AnatomicalDiagnosis.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	if scene.skeleton == null or scene.row_to_bone.size() != 29:
		_fail("Missing skeleton or hierarchy")
		return
	for row in range(29):
		scene._on_bone_selected(row)
		var bone: int = scene.selected_bone
		for axis in range(3):
			scene.axis_control.select(axis)
			scene._on_angle_changed(5.0)
			if scene.skeleton.get_bone_pose_rotation(bone).angle_to(scene.neutral_rotations[bone]) < 0.01:
				_fail("Rotation did not apply")
				return
			for other in range(29):
				if other != bone and scene.skeleton.get_bone_pose_rotation(other) != scene.neutral_rotations[other]:
					_fail("Probe changed another local bone pose")
					return
			scene.reset_neutral()
			for i in range(29):
				if scene.skeleton.get_bone_pose_position(i) != scene.neutral_positions[i] or scene.skeleton.get_bone_pose_rotation(i) != scene.neutral_rotations[i] or scene.skeleton.get_bone_pose_scale(i) != scene.neutral_scales[i]:
					_fail("Reset differs")
					return
	var first: int = scene.row_to_bone.find(scene.skeleton.find_bone("Bone_021"))
	scene._on_bone_selected(first)
	scene._compare_side()
	if scene.skeleton.get_bone_name(scene.selected_bone) != "Bone_026":
		_fail("Opposite-side selection failed")
		return
	scene._compare_side()
	if scene.skeleton.get_bone_name(scene.selected_bone) != "Bone_021":
		_fail("Reverse opposite-side selection failed")
		return
	scene._on_slow_toggled(true)
	scene._process(1.0)
	if scene.skeleton.get_bone_pose_rotation(scene.selected_bone).angle_to(scene.neutral_rotations[scene.selected_bone]) < 0.01:
		_fail("Slow probe did not move")
		return
	scene.reset_neutral()
	if scene.slow_enabled or scene.skeleton.get_bone_pose_rotation(scene.selected_bone) != scene.neutral_rotations[scene.selected_bone]:
		_fail("Slow probe did not reset")
		return
	for view in range(4):
		scene.camera_index = view
		scene._update_camera()
	print("ANATOMY_SMOKE PASS: 29 joints, 87 probes, exact resets, opposite candidates, slow probe and four camera calls; no visual validation")
	quit(0)

func _fail(message: String) -> void:
	push_error("ANATOMY_SMOKE FAIL: " + message)
	quit(1)
