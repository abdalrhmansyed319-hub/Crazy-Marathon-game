extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var arena = load("res://NewToastArena.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	var player = arena.get_node("NewToastPlayer")
	if not player.ready_for_play: _fail("Player initialization: " + player.message); return
	if player.clip_names.size() != 12: _fail("Expected 12 imported clips; got " + str(player.clip_names)); return
	var sk := _find_skeleton(player)
	if sk == null or sk.get_bone_count() != 32: _fail("Expected 32-bone skeleton"); return
	var mesh := _find_mesh(player.get_node("VisualRoot"))
	if mesh == null or mesh.mesh == null or mesh.skin == null: _fail("Mesh/skin missing"); return
	var mat := mesh.mesh.surface_get_material(0)
	if mat == null or mat.albedo_texture == null or mat.normal_texture == null: _fail("Material/texture missing"); return
	var grid = arena.get_node("HUD/Panel/Margin/Rows/ClipButtons")
	if grid.get_child_count() != 12: _fail("Expected twelve separate buttons"); return
	for clip in player.clip_names:
		var button = grid.get_node_or_null(clip)
		if button == null or not button.visible or button.disabled: _fail("Missing visible button: " + clip); return
		button.pressed.emit()
		await process_frame
		if player.animation_player.current_animation != player.clips[clip]: _fail("Preview clip failed: " + clip); return
		player.animation_player.seek(0.0, true)
		var poses: Array[Transform3D] = []
		for i in range(sk.get_bone_count()): poses.append(sk.get_bone_pose(i))
		var duration: float = player.animation_player.current_animation_length
		player.animation_player.seek(minf(duration * 0.5, 0.23), true)
		var changed := false
		for i in range(sk.get_bone_count()):
			if not sk.get_bone_pose(i).is_equal_approx(poses[i]): changed = true
		if not changed: _fail("No bone pose changes while sampling " + clip); return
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
	var y: float = player.global_position.y
	player.inputs.request_jump()
	for i in range(12): await physics_frame
	if player.global_position.y <= y + 0.05: _fail("Jump failed"); return
	for i in range(90): await physics_frame
	if not player.is_on_floor(): _fail("Landing failed"); return
	arena._set_paused(true)
	if not paused: _fail("Pause failed"); return
	arena._set_paused(false)
	print("NEW_TOAST_SMOKE PASS: imported 12 clips/32 bones/materials; 12 button signals, reset, clip poses, input, walking, RunFast state, jump, landing, pause (headless only)")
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
