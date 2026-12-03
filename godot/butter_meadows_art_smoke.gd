extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var level = load("res://worlds/butter_kingdom/level_01_butter_meadows/ButterMeadows.tscn").instantiate()
	root.add_child(level)
	for i in range(45): await physics_frame
	if not level.player.ready_for_play or not level.player.is_on_floor(): _fail("spawn or terrain collision: pos=%s floor=%s ready=%s" % [level.player.global_position, level.player.is_on_floor(), level.player.ready_for_play]); return
	var terrain_count := 0
	var landmarks := []
	var plant_batches := 0
	var vent: Area3D = null
	for child in level.get_children():
		if child.get_script() == load("res://worlds/butter_kingdom/level_01_butter_meadows/scripts/terrain.gd"):
			terrain_count += 1
			if child.get_child_count() < 2: _fail("terrain mesh/collision missing"); return
		if child.get_script() == load("res://worlds/butter_kingdom/level_01_butter_meadows/scripts/landmark.gd"):
			if child.kind == "GreatTree": landmarks.append("tree")
			if child.kind == "Creamfall": landmarks.append("waterfall")
			if child.kind == "OldChurn": landmarks.append("churn")
		if child is MultiMeshInstance3D: plant_batches += 1
		if child.get_script() == load("res://worlds/butter_kingdom/level_01_butter_meadows/scripts/timed_hazard.gd"): vent = child
	if terrain_count != 3 or not landmarks.has("tree") or not landmarks.has("waterfall") or not landmarks.has("churn") or plant_batches == 0 or vent == null:
		_fail("terrain / landmarks / vegetation / vent missing"); return
	if level.soldiers.size() != 5: _fail("soldiers missing"); return
	# Run the shared mobile input API against a soldier in this level.
	var soldier = level.soldiers[0]
	level.player.global_position = soldier.global_position + Vector3(0,0,1.0)
	level.player.velocity = Vector3.ZERO
	var enemy_hp: int = soldier.health
	level.controls.request_attack()
	for i in range(4): await physics_frame
	if soldier.health != enemy_hp - 1: _fail("shared attack input"); return
	level.player.global_position = vent.global_position + Vector3(0,0.15,0)
	level.player.velocity = Vector3.ZERO
	level.invulnerable = 0.0
	vent.elapsed = vent.cycle - vent.active_for - 0.1
	var hp_before: int = level.player_health
	for i in range(20): await physics_frame
	if level.player_health >= hp_before: _fail("timed vent damage"); return
	level.player.global_position = Vector3(0,0.15,0)
	level.player.velocity = Vector3.ZERO
	var bridge: AnimatableBody3D = null
	for child in level.get_children():
		if child is AnimatableBody3D and child.travel != Vector3.ZERO:
			bridge = child
			break
	if bridge == null: _fail("moving bridge missing"); return
	var initial: Vector3 = bridge.position
	for i in range(30): await physics_frame
	if bridge.position.distance_to(initial) < 0.01: _fail("bridge motion"); return
	level.player.global_position = Vector3(4, 0.15, -14)
	level.player.velocity = Vector3.ZERO
	for i in range(5): await physics_frame
	if level.checkpoint.distance_to(Vector3(4,0.15,-14)) > 0.1 or level.collected < 1: _fail("checkpoint or collectible"); return
	level.player.global_position = Vector3(0,-5,0)
	for i in range(3): await physics_frame
	if level.player.global_position.distance_to(level.checkpoint) > 1: _fail("respawn"); return
	level.player.global_position = Vector3(-4,0.2,-15)
	level.controls.request_interact()
	for i in range(3): await physics_frame
	if not level.activated or not level.churn_visual.get("operating"): _fail("churn switch or visual activation"); return
	level.player.global_position = Vector3(0,0.2,-32)
	for i in range(3): await physics_frame
	if not level.completed: _fail("completion trigger"); return
	print("BUTTER_MEADOWS_ART_SMOKE PASS: terrain, landmarks, vegetation, vent, soldiers, shared attack, timed vent damage, bridge, checkpoint, crumb, respawn, switch and exit (headless only)")
	quit(0)
func _fail(reason: String) -> void:
	push_error("BUTTER_MEADOWS_ART_SMOKE FAIL: " + reason)
	quit(1)
