extends SceneTree
## Input-driven environment route without soldiers or teleports.
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var level = load("res://worlds/butter_kingdom/reference_world/ButterKingdomEnvironment.tscn").instantiate()
	root.add_child(level)
	for i in range(45): await physics_frame
	level.controls.desktop_enabled = false
	level.controls.set_mobile_run(true)
	level.invulnerable = 9999.0
	if not level.player.is_on_floor(): _fail("spawn collision"); return
	if level.soldiers.size() != 0 or level.player.name != "TraversalCapsule": _fail("environment-only content"); return
	var mill: Node3D = null
	var castles := 0
	var paths := 0
	var dressing: Node = null
	var hero: Node = null
	for child in level.get_children():
		if child.get_script() == load("res://worlds/butter_kingdom/reference_world/scripts/kingdom_landmark.gd"):
			if child.landmark == "Windmill": mill = child
			if child.landmark == "Castle": castles += 1
		if child.is_in_group("reference_stone_paths"): paths += 1
		if child.get_script() == load("res://worlds/butter_kingdom/reference_world/scripts/kenney_dressing.gd"): dressing = child
		if child.get_script() == load("res://worlds/butter_kingdom/reference_world/scripts/hero_dressing.gd"): hero = child
	if hero == null or hero.integration_report.size() != 4: _fail("hero assets did not load"); return
	for asset in hero.integration_report:
		var report: Dictionary = hero.integration_report[asset]
		if report["placements"] < 1 or report["mesh_parts"] < 1 or report["textured_surfaces"] < 1: _fail("hero missing placement, mesh or texture: " + asset); return
	if dressing == null or dressing.integration_report.size() != 11 or dressing.placed_count < 20:
		_fail("external dressing did not load/place"); return
	for name in dressing.integration_report:
		var report: Dictionary = dressing.integration_report[name]
		if report["placements"] < 1 or report["mesh_parts"] < 1: _fail("missing external asset: " + name); return
		if name.begins_with("fantasy-town-kit/") and report["textured_surfaces"] < 1: _fail("missing imported texture: " + name); return
	if mill == null or mill.rotor == null or castles != 1 or paths < 4:
		_fail("landmark or path missing: mill=%s castles=%d paths=%d" % [mill,castles,paths]); return
	var initial_angle: float = mill.rotor.rotation.z
	for i in range(15): await process_frame
	if is_equal_approx(initial_angle,mill.rotor.rotation.z): _fail("windmill animation"); return
	for destination in [Vector2(-4,-4),Vector2(-8,-6),Vector2(-11,-6),Vector2(-4,-5),Vector2(0,-7),Vector2(0,-11.5),Vector2(4,-14),Vector2(8,-15),Vector2(10,-15),Vector2(4,-15),Vector2(0,-18),Vector2(0,-22.6),Vector2(0,-28),Vector2(0,-32)]:
		if not await _walk_to(level,destination): _fail("route failed: " + str(destination)); return
	if level.checkpoint.z > -10 or not level.completed: _fail("checkpoint or exit"); return
	print("REFERENCE_WORLD_SMOKE PASS: capsule route including village, two bridges, checkpoint and exit; windmill animation; 11 decorative and 4 candidate hero assets; no soldiers (headless, damage suppressed)")
	quit(0)
func _walk_to(level: Node, dest: Vector2) -> bool:
	for frame in range(900):
		var p: Vector3 = level.player.global_position
		if Vector2(p.x-dest.x,p.z-dest.y).length() < 0.65:
			level.controls.set_mobile_move(Vector2.ZERO)
			for i in range(12): await physics_frame
			return true
		if p.y < -2: print("fell at ", p, " target ",dest); return false
		level.controls.set_mobile_move((dest-Vector2(p.x,p.z)).normalized())
		if frame%55 == 0 and level.player.is_on_floor() and ((p.z < -7.7 and p.z > -11.7) or (p.z < -18.7 and p.z > -23.0) or absf(p.x) > 5.5):
			level.controls.request_jump()
		await physics_frame
	print("route position ",level.player.global_position," destination ",dest," collisions ",level.player.get_slide_collision_count())
	for i in range(level.player.get_slide_collision_count()):
		var hit = level.player.get_slide_collision(i)
		print("HIT ", hit.get_collider(), " pos=",hit.get_collider().global_position," parent=",hit.get_collider().get_parent()," normal=",hit.get_normal()," shape=",hit.get_collider().get_children())
	return false
func _fail(message: String) -> void:
	push_error("REFERENCE_WORLD_SMOKE FAIL: "+message)
	quit(1)
