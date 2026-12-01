extends SceneTree
## Headless runtime checks; not visual, material-fidelity or ground-contact validation.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene := load("res://CharacterTest.tscn") as PackedScene
	if scene == null:
		_fail("Failed to load CharacterTest")
		return
	var test_scene := scene.instantiate()
	root.add_child(test_scene)
	await process_frame
	var toast = test_scene.get_node("ToastCharacter")
	if not toast.is_ready:
		_fail("Initialization: " + toast.inspection_status)
		return
	var skel: Skeleton3D = toast.skeleton
	if skel.get_bone_count() != 29:
		_fail("Expected 29 bones, got %d" % skel.get_bone_count())
		return
	toast.show_neutral()
	var bone := skel.find_bone("Bone_017")
	var original := skel.get_bone_pose(bone)
	var root_transform: Transform3D = toast.transform
	var poses: Array[Transform3D] = []
	for i in range(skel.get_bone_count()):
		poses.append(skel.get_bone_pose(i))
	toast.show_idle()
	await create_timer(0.6).timeout
	await process_frame
	var animated := skel.get_bone_pose(bone)
	var angle := original.basis.get_rotation_quaternion().angle_to(animated.basis.get_rotation_quaternion())
	print("SMOKE bone angle delta radians=", angle)
	if abs(angle) < 0.0001:
		_fail("Bone_017 did not change")
		return
	if not original.origin.is_equal_approx(animated.origin) or not root_transform.is_equal_approx(toast.transform):
		_fail("Unexpected target-bone or character root translation")
		return
	for i in range(skel.get_bone_count()):
		if i != bone and not poses[i].is_equal_approx(skel.get_bone_pose(i)):
			_fail("Unexpected local pose change: " + skel.get_bone_name(i))
			return
	toast.show_neutral()
	await process_frame
	if not original.is_equal_approx(skel.get_bone_pose(bone)):
		_fail("Neutral did not restore original pose")
		return
	toast.show_idle()
	await create_timer(2.6).timeout
	await process_frame
	print("SMOKE playback state=", toast.playback.get_current_node(), " position=", toast.playback.get_current_play_position())
	if toast.playback.get_current_node() != &"Idle" or toast.playback.get_current_play_position() > 1.0:
		_fail("Idle did not loop as expected")
		return
	print("SMOKE PASS: import, skeleton, target movement, neutral, no local root drift, loop")
	quit(0)

func _fail(message: String) -> void:
	push_error("SMOKE FAIL: " + message)
	quit(1)
