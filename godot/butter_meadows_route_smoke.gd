extends SceneTree
## Continuous movement, no teleports. Damage suppressed to isolate traversal.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var level = load("res://worlds/butter_kingdom/art_production/ButterMeadowsArt.tscn").instantiate()
	root.add_child(level)
	for i in range(45): await physics_frame
	level.controls.desktop_enabled = false
	level.invulnerable = 9999.0
	var channels: Array[Node] = []
	var terrain: Node
	var mushrooms: Array[Node] = []
	for child in level.get_children():
		if child.get_script() == load("res://worlds/butter_kingdom/art_production/scripts/cream_channel.gd"): channels.append(child)
		if child.get_script() == load("res://worlds/butter_kingdom/art_production/scripts/art_terrain.gd") and terrain == null: terrain = child
		if child.get_script() == load("res://worlds/butter_kingdom/art_production/scripts/sculpture.gd") and child.kind == "Mushroom": mushrooms.append(child)
	if channels.size() != 2 or channels[0].get_child(0).mesh != channels[1].get_child(0).mesh:
		_fail("channel geometry/material not shared"); return
	if mushrooms.size() < 2 or mushrooms[0].get_child(0).mesh != mushrooms[1].get_child(0).mesh:
		_fail("repeated sculpture meshes not shared"); return
	if mushrooms[0].is_processing(): _fail("static sculpture idle processing"); return
	if terrain == null or absf(terrain._ground_point(0,-1).z + terrain.extent.y*0.5) > 0.001:
		_fail("bridge approach altered"); return
	var corner: Vector3 = terrain._ground_point(1,1)
	if corner.x >= terrain.extent.x*0.45 or corner.z >= terrain.extent.y*0.45:
		_fail("terrain corners are not rounded"); return
	if terrain._cliff(corner,0.8,1).distance_to(terrain._cliff(corner,0.8,2)) > 0.0001:
		_fail("cliff corner seam"); return
	for destination in [Vector2(0,-7.0), Vector2(0,-11.5), Vector2(4,-14)]:
		if not await _walk_to(level,destination): _fail("checkpoint route: " + str(destination)); return
	if level.checkpoint.z > -10 or not level.objective_label.text.contains("2 / 3"):
		_fail("checkpoint/objective"); return
	if not await _walk_to(level,Vector2(-4,-15)): _fail("switch route"); return
	level.controls.request_interact()
	for i in range(5): await physics_frame
	if not level.activated or not level.objective_label.text.contains("3 / 3"):
		_fail("switch/objective"); return
	for destination in [Vector2(0,-18.0),Vector2(0,-22.6),Vector2(0,-28),Vector2(0,-32)]:
		if not await _walk_to(level,destination): _fail("lookout route: " + str(destination)); return
	if not level.completed: _fail("exit"); return
	print("BUTTER_MEADOWS_ROUTE PASS: continuous input from spawn to checkpoint, switch, both bridges and exit; damage suppressed (headless)")
	quit(0)

func _walk_to(level: Node, dest: Vector2) -> bool:
	var frames := 0
	while frames < 750:
		var p: Vector3 = level.player.global_position
		if Vector2(p.x-dest.x,p.z-dest.y).length() < 0.65:
			level.controls.set_mobile_move(Vector2.ZERO)
			for i in range(12): await physics_frame
			return true
		if p.y < -2.0: return false
		var direction := (dest-Vector2(p.x,p.z)).normalized()
		level.controls.set_mobile_move(direction)
		# Make the same deliberate jump input a player can use when approaching a gap.
		if frames % 55 == 0 and level.player.is_on_floor() and ((p.z < -7.7 and p.z > -11.7) or (p.z < -18.7 and p.z > -23.0)):
			level.controls.request_jump()
		await physics_frame
		frames += 1
	print("ROUTE stopped at ",level.player.global_position," target ",dest)
	return false

func _fail(reason: String) -> void:
	push_error("BUTTER_MEADOWS_ROUTE FAIL: " + reason)
	quit(1)
