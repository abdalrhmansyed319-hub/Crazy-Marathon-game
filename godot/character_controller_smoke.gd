extends SceneTree
## Headless behavioral tests: no claim of graphical or mobile-device validation.
var interactions := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://CharacterShowcase.tscn") as PackedScene
	if packed == null:
		_fail("Could not load showcase")
		return
	var scene = packed.instantiate()
	root.add_child(scene)
	await create_timer(0.4).timeout
	var actor = scene.get_node("PlayableToast")
	if not actor._enabled or not actor.animation.available:
		_fail("Character not initialized: " + actor.status_message)
		return
	if not actor.is_on_floor():
		_fail("Character did not land on floor")
		return
	var lengths := {"idle_prototype": 2.4, "walk": 1.2, "run": 0.8, "jump_start": 0.5, "jump_loop": 0.8, "landing": 0.6, "basic_attack": 0.7}
	for clip_name in lengths:
		var clip: Animation = actor.animation.player.get_animation(clip_name)
		if clip == null or abs(clip.length - lengths[clip_name]) > 0.01:
			_fail("Missing clip or wrong duration: " + clip_name)
			return
		var expected_loop: bool = clip_name in ["idle_prototype", "walk", "run", "jump_loop"]
		if (clip.loop_mode == Animation.LOOP_LINEAR) != expected_loop:
			_fail("Wrong loop mode: " + clip_name)
			return
	actor.inputs.desktop_enabled = true
	var key := InputEventKey.new()
	key.physical_keycode = KEY_SPACE
	key.pressed = true
	actor.inputs._unhandled_input(key)
	if not actor.inputs.consume("jump"):
		_fail("Desktop jump event did not reach shared input")
		return
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	actor.inputs._unhandled_input(click)
	if not actor.inputs.consume("attack"):
		_fail("Desktop attack event did not reach shared input")
		return
	actor.inputs.desktop_enabled = false
	actor.interaction_requested.connect(_on_interaction)
	actor.inputs.set_mobile_move(Vector2(0, -1))
	await create_timer(0.45).timeout
	if actor.animation.current_clip != "walk" or Vector2(actor.velocity.x, actor.velocity.z).length() < 0.10:
		_fail("Walk input did not produce movement and walk clip")
		return
	var walk_speed: float = Vector2(actor.velocity.x, actor.velocity.z).length()
	for stick in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		actor.inputs.set_mobile_move(stick)
		await create_timer(0.25).timeout
		var expected: Vector3 = actor._camera_relative_direction(stick)
		if Vector3(actor.velocity.x, 0, actor.velocity.z).dot(expected) < 0.08:
			_fail("Camera-relative direction failed for " + str(stick))
			return
	actor.inputs.set_mobile_move(Vector2(0, -1))
	actor.inputs.set_mobile_run(true)
	await create_timer(0.45).timeout
	var run_speed: float = Vector2(actor.velocity.x, actor.velocity.z).length()
	if actor.animation.current_clip != "run" or run_speed <= walk_speed + 0.08:
		_fail("Run input failed: walk=%f run=%f clip=%s" % [walk_speed, run_speed, actor.animation.current_clip])
		return
	actor.inputs.set_mobile_move(Vector2.ZERO)
	actor.inputs.set_mobile_run(false)
	await create_timer(0.4).timeout
	var hip: int = actor.skeleton.find_bone("Bone_010")
	if actor.skeleton.get_bone_pose_rotation(hip).angle_to(actor.initial_poses[hip].basis.get_rotation_quaternion()) > 0.002:
		_fail("Idle did not clear the prior locomotion pose")
		return
	actor.inputs.request_jump()
	await create_timer(0.27).timeout
	if actor.gameplay_state != "air" or actor.velocity.y <= 0 or actor.animation.current_clip != "jump_loop":
		_fail("Jump launch/air state failed: " + actor.gameplay_state)
		return
	await create_timer(1.5).timeout
	if not actor.is_on_floor():
		_fail("Jump did not land")
		return
	await create_timer(0.8).timeout
	if actor.gameplay_state != "ground" or actor.animation.current_clip != "idle_prototype":
		_fail("Landing did not recover to idle")
		return
	actor.inputs.request_attack()
	await create_timer(0.12).timeout
	if actor.gameplay_state != "attack" or actor.animation.current_clip != "basic_attack":
		_fail("Attack did not start")
		return
	actor.inputs.request_jump()
	await create_timer(0.15).timeout
	if actor.gameplay_state != "attack":
		_fail("Attack lock did not reject jump")
		return
	await create_timer(0.9).timeout
	if actor.gameplay_state != "ground" or actor.animation.current_clip != "idle_prototype":
		_fail("Attack did not recover")
		return
	actor.inputs.request_interact()
	await create_timer(0.1).timeout
	if interactions != 1:
		_fail("Interaction signal missing")
		return
	for clip in ["walk", "run", "jump_start", "jump_loop", "landing", "basic_attack"]:
		actor.preview_clip(clip)
		await create_timer(0.12).timeout
		if actor.animation.current_clip != clip or not actor.animation.player.is_playing():
			_fail("Preview did not play: " + clip)
			return
		var target_name: String = "Bone_023" if clip == "basic_attack" else "Bone_010"
		var target: int = actor.skeleton.find_bone(target_name)
		var before: Quaternion = actor.skeleton.get_bone_pose_rotation(target)
		await create_timer(0.16).timeout
		var after: Quaternion = actor.skeleton.get_bone_pose_rotation(target)
		if abs(before.angle_to(after)) < 0.0001:
			_fail("No observed target rotation during: " + clip)
			return
	actor.preview_neutral()
	if actor.gameplay_state != "neutral" or actor.animation.player.is_playing():
		_fail("Neutral preview failed")
		return
	for i in range(actor.skeleton.get_bone_count()):
		if not actor.skeleton.get_bone_pose(i).is_equal_approx(actor.initial_poses[i]):
			_fail("Neutral restore failed at bone %d" % i)
			return
	actor.resume_gameplay()
	actor.inputs.request_reset()
	await create_timer(0.1).timeout
	if actor.global_position.distance_to(actor._spawn) > 0.1:
		_fail("Reset position failed")
		return
	print("CONTROLLER_SMOKE PASS: floor, mobile move/run, jump/land, attack, interaction signal, clip previews, neutral, reset")
	quit(0)

func _on_interaction() -> void:
	interactions += 1

func _fail(message: String) -> void:
	push_error("CONTROLLER_SMOKE FAIL: " + message)
	quit(1)
