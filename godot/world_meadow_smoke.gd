extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene = load("res://worlds/butter_kingdom/ButterMeadowsPrototype.tscn").instantiate()
	root.add_child(scene)
	for i in range(45): await physics_frame
	var player = scene.player
	if not player.ready_for_play or not player.is_on_floor(): _fail("player initialization or starting floor"); return
	var platform = null
	for node in scene.get_children():
		if node is AnimatableBody3D and node.travel != Vector3.ZERO:
			platform = node
			break
	if platform == null: _fail("moving platform missing"); return
	var first: Vector3 = platform.position
	for i in range(30): await physics_frame
	if platform.position.distance_to(first) < 0.01: _fail("moving platform did not move"); return
	player.global_position = Vector3(4, 0.1, -14)
	player.velocity = Vector3.ZERO
	for i in range(5): await physics_frame
	if scene.checkpoint.distance_to(Vector3(4, 0.15, -14)) > 0.1: _fail("checkpoint trigger"); return
	if scene.collected < 1: _fail("collectible trigger"); return
	player.global_position = Vector3(0, -5, 0)
	for i in range(3): await physics_frame
	if player.global_position.distance_to(scene.checkpoint) > 1.0: _fail("checkpoint respawn"); return
	player.global_position = Vector3(-4, 0.1, -15)
	player.velocity = Vector3.ZERO
	scene.controls.request_interact()
	for i in range(3): await physics_frame
	if not scene.activated: _fail("churn switch"); return
	player.global_position = Vector3(0, 0.1, -32)
	for i in range(3): await physics_frame
	if not scene.completed: _fail("level completion"); return
	print("MEADOW_SMOKE PASS: spawn, moving platform, collectible, checkpoint, respawn, switch and completion (headless)")
	quit(0)

func _fail(reason: String) -> void:
	push_error("MEADOW_SMOKE FAIL: " + reason)
	quit(1)
