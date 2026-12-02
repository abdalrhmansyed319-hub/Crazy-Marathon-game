extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var arena = load("res://NewToastArena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	var player = arena.get_node("NewToastPlayer")
	if not player.ready_for_play: _fail("Player initialization: " + player.message); return
	if player.clip_names.size() != 15: _fail("Expected 12 imported plus 3 candidate clips; got " + str(player.clip_names)); return
	var sk := _find_skeleton(player)
	if sk == null or sk.get_bone_count() != 32: _fail("Expected 32-bone skeleton"); return
	var mesh := _find_mesh(player.get_node("VisualRoot"))
	if mesh == null or mesh.mesh == null or mesh.skin == null: _fail("Mesh/skin missing"); return
	var mat := mesh.mesh.surface_get_material(0)
	if mat == null or mat.albedo_texture == null or mat.normal_texture == null: _fail("Material/texture missing"); return
	var grid = arena.get_node("HUD/Panel/Margin/Rows/ClipButtons")
	if grid.get_child_count() != 15: _fail("Expected fifteen separate buttons"); return
	for clip in player.clip_names:
		var button = grid.get_node_or_null(clip)
		if button == null or not button.visible or button.disabled: _fail("Missing visible button: " + clip); return
		button.pressed.emit()
		await process_frame
		if player.animation_player.current_animation != player.clips[clip]: _fail("Preview clip failed: " + clip); return
		var body_before: Vector3 = player.global_position
		player.animation_player.seek(0.0, true)
		var poses: Array[Transform3D] = []
		for i in range(sk.get_bone_count()): poses.append(sk.get_bone_pose(i))
		var duration: float = player.animation_player.current_animation_length
		player.animation_player.seek(minf(duration * 0.5, 0.23), true)
		if not player.global_position.is_equal_approx(body_before): _fail("Animation moved physics body: " + clip); return
		var changed := false
		for i in range(sk.get_bone_count()):
			if not sk.get_bone_pose(i).is_equal_approx(poses[i]): changed = true
		if not changed: _fail("No bone pose changes while sampling " + clip); return
	# Verify every imported candidate track resolves to an actual bone on the ORIGINAL model.
	var animation_root = player.animation_player.get_node(player.animation_player.root_node)
	for clip in ["Jump_Start", "Jump_Loop", "Jump_Land"]:
		var anim: Animation = player.animation_player.get_animation(player.clips[clip])
		if anim.get_track_count() == 0: _fail("Candidate has no tracks: " + clip); return
		for t in range(anim.get_track_count()):
			var path: NodePath = anim.track_get_path(t)
			var target = animation_root.get_node_or_null(NodePath(String(path.get_concatenated_names())))
			var bone_name := String(path.get_concatenated_subnames())
			if target == null or not target is Skeleton3D or target.find_bone(bone_name) < 0:
				_fail("Candidate track does not resolve on source skeleton: " + str(path)); return
	var reset_button = arena.get_node("HUD/Panel/Margin/Rows/Resume")
	reset_button.pressed.emit()
	if player.preview_mode or not player.tree.active or player.current_state != "Idle": _fail("Reset did not resume gameplay in Idle"); return
	for i in range(45): await physics_frame
	if not player.is_on_floor(): _fail("Did not land on test floor"); return
	var start: Vector3 = player.global_position
	player.inputs.set_mobile_move(Vector2(0, -1))
	for i in range(45): await physics_frame
	if player.global_position.distance_to(start) < 0.1 or player.current_state != "Walking": _fail("Walking motion/state failed"); return
	player.inputs.set_mobile_run(true)
	for i in range(45): await physics_frame
	if player.current_state != "Running": _fail("Running state failed: " + player.current_state); return
	var run_node = player.tree.tree_root.get_node("Running")
	if run_node.animation != player.clips["RunFast"]: _fail("Run state does not use RunFast"); return
	if player.playback.get_current_node() != "Running": _fail("Run state machine did not transition"); return
	player.inputs.set_mobile_move(Vector2.ZERO)
	player.inputs.set_mobile_run(false)
	for i in range(45): await physics_frame
	if not player.is_on_floor(): _fail("Ground lost before jump"); return
	if not player.jump_available: _fail("Jump candidate failed to import"); return
	var y: float = player.global_position.y
	player.inputs.request_jump()
	await physics_frame
	await physics_frame
	if player.jump_phase != "anticipation" or player.current_state != "Jump_Start": _fail("Jump_Start anticipation missing"); return
	if player.global_position.y > y + 0.02: _fail("Physics launched before anticipation"); return
	for i in range(24): await physics_frame
	if player.global_position.y <= y + 0.05: _fail("Jump failed"); return
	if player.jump_phase != "air" or player.current_state != "Jump_Loop" or player.playback.get_current_node() != "Jump_Loop": _fail("Jump_Loop missing"); return
	var landed := false
	for i in range(100):
		await physics_frame
		if player.jump_phase == "land":
			landed = true
			break
	if not landed or player.current_state != "Jump_Land": _fail("Jump_Land missing"); return
	player.inputs.request_jump()
	for i in range(8): await physics_frame
	if player.jump_phase != "land" or not player.queued_jump or player.playback.get_current_node() != "Jump_Land": _fail("Landing interrupted, not playing or jump not buffered"); return
	var repeated := false
	for i in range(50):
		await physics_frame
		if player.jump_phase == "anticipation" or player.jump_phase == "start_air":
			repeated = true
			break
	if not repeated: _fail("Queued repeated jump failed"); return
	for i in range(120): await physics_frame
	if not player.is_on_floor() or player.jump_phase != "ground": _fail("Repeated jump failed to recover"); return
	# Enter the airborne state via a short fall rather than a jump.
	player.global_position = Vector3(0, 0.3, 0)
	player.velocity = Vector3(0, -1, 0)
	player.jump_phase = "air"
	player.phase_time = 0.0
	var short_landing := false
	for i in range(40):
		await physics_frame
		if player.jump_phase == "land":
			short_landing = true
			break
	if not short_landing: _fail("Short fall did not enter landing"); return
	for i in range(45): await physics_frame
	# A long fall must continue using the loop rather than finish a one-shot.
	player.global_position = Vector3(0, 12, 0)
	player.velocity = Vector3.ZERO
	for i in range(40): await physics_frame
	if player.jump_phase != "air" or player.current_state != "Jump_Loop": _fail("Long fall did not use Jump_Loop"); return
	for i in range(180): await physics_frame
	if not player.is_on_floor() or player.jump_phase != "ground": _fail("Long fall did not land and recover"); return
	arena._set_paused(true)
	if not paused: _fail("Pause failed"); return
	arena._set_paused(false)
	print("NEW_TOAST_SMOKE PASS: 15 clips/32 bones/materials; 15 button signals, reset, clip poses, walking, RunFast, jump phases, buffered jump, short/long falls, pause (headless only)")
	quit(0)
func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D: return node
	for child in node.get_children():
		var result := _find_skeleton(child)
		if result != null: return result
	return null
func _find_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D: return node
	for child in node.get_children():
		var result := _find_mesh(child)
		if result != null: return result
	return null
func _fail(message: String) -> void:
	push_error("NEW_TOAST_SMOKE FAIL: " + message)
	quit(1)
