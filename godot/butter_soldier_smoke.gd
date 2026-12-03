extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var review = load("res://scenes/enemies/ButterSoldierReview.tscn").instantiate()
	root.add_child(review)
	await process_frame
	var soldier = review.get_node("ButterSoldier")
	if soldier.disabled or soldier.clips.size() != 6: _fail("imported clips " + str(soldier.clips)); return
	var grid = review.get_node("HUD/Panel/Rows")
	var sk = _find_skeleton(soldier)
	if sk == null or sk.get_bone_count() != 28: _fail("expected 28-bone skeleton"); return
	for clip in ["Alert", "Walking", "Running", "Run_03", "Boxing_Practice", "Dead"]:
		var button: Button = null
		for item in grid.get_children():
			if item is Button and item.text == clip: button = item
		if button == null or button.disabled: _fail("preview button " + clip); return
		button.pressed.emit()
		await process_frame
		if soldier.player.current_animation != soldier.clips[clip]: _fail("preview " + clip); return
		soldier.player.seek(0.0, true)
		var poses: Array[Transform3D] = []
		for i in range(sk.get_bone_count()): poses.append(sk.get_bone_pose(i))
		soldier.player.seek(minf(soldier.player.current_animation_length * 0.5, 0.23), true)
		var changed := false
		for i in range(sk.get_bone_count()):
			if not sk.get_bone_pose(i).is_equal_approx(poses[i]): changed = true
		if not changed: _fail("no changing skeleton pose " + clip); return
	review.queue_free()
	await process_frame
	var meadow = load("res://worlds/butter_kingdom/ButterMeadowsPrototype.tscn").instantiate()
	root.add_child(meadow)
	for i in range(45): await physics_frame
	if meadow.soldiers.size() != 5: _fail("encounter count"); return
	var enemy = meadow.soldiers[0]
	if enemy.disabled or not enemy.is_on_floor(): _fail("soldier import or ground collision"); return
	var initial: Vector3 = enemy.global_position
	for i in range(50): await physics_frame
	if enemy.global_position.distance_to(initial) < 0.05: _fail("patrol movement"); return
	meadow.player.global_position = enemy.global_position + Vector3(0, 0, 3.0)
	meadow.player.velocity = Vector3.ZERO
	var start_distance: float = enemy.global_position.distance_to(meadow.player.global_position)
	for i in range(20): await physics_frame
	if enemy.global_position.distance_to(meadow.player.global_position) >= start_distance - 0.1 or enemy.current_clip != "Running": _fail("detection / pursuit"); return
	meadow.player.global_position = enemy.global_position + Vector3(0, 0, 1)
	meadow.player.velocity = Vector3.ZERO
	var health: int = meadow.player_health
	var saw_telegraph := false
	for i in range(75):
		await physics_frame
		if enemy.state == "windup" and enemy.telegraph.visible and meadow.player_health == health: saw_telegraph = true
	if not saw_telegraph or meadow.player_health >= health: _fail("enemy attack telegraph or damage"); return
	if enemy.cooldown <= 0.0: _fail("enemy attack cooldown missing"); return
	meadow.player.global_position = enemy.global_position + Vector3(0, 0, 1)
	for hit in range(3):
		meadow.player.global_position = enemy.global_position + Vector3(0, 0, 1)
		meadow.player.velocity = Vector3.ZERO
		meadow.attack_cooldown = 0
		meadow.controls.request_attack()
		for i in range(20): await physics_frame
	if enemy.state != "dead": _fail("player damage / death"); return
	for i in range(230): await physics_frame
	if is_instance_valid(enemy): _fail("death removal"); return
	print("BUTTER_SOLDIER_SMOKE PASS: 6 source clips, patrol, detection/chase, telegraph, player damage, enemy damage/death/removal, meadow encounters (headless only)")
	quit(0)
func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D: return node
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null: return found
	return null
func _fail(reason: String) -> void:
	push_error("BUTTER_SOLDIER_SMOKE FAIL: " + reason)
	quit(1)
