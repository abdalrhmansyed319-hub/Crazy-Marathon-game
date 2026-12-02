extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene = load("res://FaceRepairReview.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	if scene.skeletons.size() != 2 or scene.players.size() != 2:
		_fail("Missing skeletons or Idle players"); return
	for sk in scene.skeletons:
		if sk.get_bone_count() != 29: _fail("Unexpected skeleton"); return
	for side in range(2):
		for name in ["idle", "walk", "run", "jump_start", "jump_loop", "landing", "basic_attack"]:
			if not scene.players[side].has_animation(name): _fail("Missing review clip " + name); return
	for name in scene.PROBES:
		scene.selected = name; scene.apply_probe(1.0)
		for side in range(2):
			var bone: int = scene.skeletons[side].find_bone(scene.PROBES[name][0][side])
			if bone < 0 or scene.skeletons[side].get_bone_pose_rotation(bone).angle_to(scene.initial[side][bone]) < 0.01:
				_fail("Probe did not move " + name); return
	for i in range(4): scene.set_camera_view(i)
	for name in ["idle", "walk", "run", "jump_start", "jump_loop", "landing", "basic_attack", "idle"]:
		scene.play_diagnostic_clip(name)
		await process_frame
		for player in scene.players:
			if player.current_animation != name: _fail("Clip did not start " + name); return
	print("FACE_REPAIR_REVIEW_SMOKE PASS: two 29-bone skins, approved idle, REJECTED clips for comparison, probes and camera; no graphical validation")
	quit(0)
func _fail(reason: String) -> void:
	push_error("FACE_REPAIR_REVIEW_SMOKE FAIL: " + reason)
	quit(1)
