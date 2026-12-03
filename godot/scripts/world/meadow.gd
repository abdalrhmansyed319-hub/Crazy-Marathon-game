extends Node3D
## First-world vertical slice. This scene is intentionally not a campaign release.
const PLATFORM = preload("res://scenes/world/Platform.tscn")
const PLAYER = preload("res://NewToastPlayer.tscn")
const SOLDIER = preload("res://scenes/enemies/ButterSoldier.tscn")
var player: CharacterBody3D
var checkpoint := Vector3(0, 0.12, 0)
var collected := 0
var activated := false
var completed := false
var gate: StaticBody3D
var status: Label
var controls
var player_health := 5
var invulnerable := 0.0
var attack_cooldown := 0.0
var health_label: Label
var soldiers: Array[Node] = []
var _touch_id := -1
var _touch_origin := Vector2.ZERO

func _ready() -> void:
	_build_world()
	player = PLAYER.instantiate()
	player.position = checkpoint
	add_child(player)
	controls = player.get_node("CharacterInput")
	_build_hud()
	_spawn_encounters()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if DisplayServer.is_touchscreen_available() else Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	invulnerable = maxf(0.0, invulnerable - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if controls.consume("attack") and attack_cooldown <= 0:
		_attack()
	if player.global_position.y < -4.0:
		_respawn()
	if controls.consume("interact"):
		if player.global_position.distance_to(Vector3(-4, 0, -15)) < 3.0 and not activated:
			activated = true
			gate.queue_free()
			status.text = "Churn opened the meadow gate!"
		else:
			status.text = "Move close to the teal churn switch."
	if not completed and activated and player.global_position.distance_to(Vector3(0, 0, -32)) < 2.2:
		completed = true
		status.text = "Meadow prototype complete! %d / 5 golden crumbs. The next level is not built yet." % collected

func _respawn() -> void:
	player.global_position = checkpoint
	player.velocity = Vector3.ZERO
	player_health = 5
	invulnerable = 1.0
	if health_label != null: health_label.text = "Health: %d / 5" % player_health
	player.jump_phase = "ground"
	player.queued_jump = false
	controls.clear()
	status.text = "Returned to checkpoint."

func _spawn_encounters() -> void:
	# Deliberate island-based routes; no guards stand on narrow moving bridges.
	_spawn_soldier(Vector3(3.2, 0.08, -5.2), Vector3(-2.0, 0, 0), 3.5)
	_spawn_soldier(Vector3(-2.8, 0.08, -16.5), Vector3(1.0, 0, 0), 3.5)
	_spawn_soldier(Vector3(2.8, 0.08, -17.0), Vector3(0, 0, 1.4), 3.2)
	_spawn_soldier(Vector3(-2.8, 0.08, -28.0), Vector3(1.2, 0, 0), 4.0)
	_spawn_soldier(Vector3(2.8, 0.08, -30.0), Vector3(-1.2, 0, 0), 4.0)

func _spawn_soldier(pos: Vector3, patrol: Vector3, detect: float) -> void:
	var soldier = SOLDIER.instantiate()
	soldier.position = pos
	soldier.patrol_offset = patrol
	soldier.detection_range = detect
	soldier.leash_range = 4.2
	soldier.target = player
	soldier.attack_landed.connect(_on_soldier_attack)
	soldiers.append(soldier)
	add_child(soldier)

func _attack() -> void:
	attack_cooldown = 0.65
	var nearest: Node3D = null
	var best := 1.9
	for soldier in soldiers:
		if not is_instance_valid(soldier) or soldier.state == "dead": continue
		var delta: Vector3 = soldier.global_position - player.global_position
		if absf(delta.y) > 1.1: continue
		delta.y = 0
		if delta.length() < best:
			best = delta.length()
			nearest = soldier
	if nearest != null:
		nearest.call("receive_damage", 1)
		status.text = "Hit! Soldier health: %d" % int(nearest.get("health"))
	else:
		status.text = "Attack missed. Get closer to a soldier."

func _on_soldier_attack(_soldier: Node, victim: Node) -> void:
	if victim != player or invulnerable > 0: return
	player_health -= 1
	invulnerable = 1.2
	health_label.text = "Health: %d / 5" % player_health
	status.text = "Toastie was hit! Move away from the red warning circle."
	if player_health <= 0:
		_respawn()
		status.text = "Defeated — returned to checkpoint."

func _platform(pos: Vector3, size: Vector3, color: Color, travel := Vector3.ZERO, duration := 4.0) -> void:
	var platform = PLATFORM.instantiate()
	platform.position = pos
	platform.size = size
	platform.tint = color
	platform.travel = travel
	platform.period = duration
	add_child(platform)

func _box(pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	var mesh := BoxMesh.new()
	mesh.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.8
	mesh.material = mat
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	body.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	return body

func _round(pos: Vector3, radius: float, height: float, color: Color, top_radius: float = -1.0) -> void:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top_radius < 0.0 else top_radius
	mesh.height = height
	mesh.radial_segments = 12
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.72
	mesh.material = mat
	node.mesh = mesh
	node.position = pos
	add_child(node)

func _tree(pos: Vector3, scale_factor: float) -> void:
	_round(pos + Vector3(0, 0.9 * scale_factor, 0), 0.18 * scale_factor, 1.8 * scale_factor, Color("80542e"))
	for i in range(3):
		var blob := MeshInstance3D.new()
		var shape := SphereMesh.new()
		shape.radius = (0.65 - i * 0.12) * scale_factor
		shape.height = shape.radius * 1.5
		var mat := StandardMaterial3D.new()
		mat.albedo_color = [Color("f2cd67"), Color("fae49b"), Color("fff1ba")][i]
		mat.roughness = 0.9
		shape.material = mat
		blob.mesh = shape
		blob.position = pos + Vector3(0, (2.0 + i * 0.45) * scale_factor, 0)
		add_child(blob)

func _trigger(pos: Vector3, radius: float, action: Callable) -> void:
	var area := Area3D.new()
	area.position = pos
	area.collision_layer = 0
	area.collision_mask = 1
	var shape := SphereShape3D.new()
	shape.radius = radius
	var collision := CollisionShape3D.new()
	collision.shape = shape
	area.add_child(collision)
	add_child(area)
	area.body_entered.connect(action)

func _crumb(pos: Vector3) -> void:
	var holder := Node3D.new()
	holder.position = pos
	add_child(holder)
	var mesh := SphereMesh.new()
	mesh.radius = 0.2
	mesh.height = 0.4
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("ffd14e")
	mat.emission_enabled = true
	mat.emission = Color("bc6d12")
	mesh.material = mat
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	holder.add_child(visual)
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 1
	var shape := SphereShape3D.new()
	shape.radius = 0.8
	var collider := CollisionShape3D.new()
	collider.shape = shape
	area.add_child(collider)
	holder.add_child(area)
	area.body_entered.connect(func(body):
		if body == player and is_instance_valid(holder) and not holder.is_queued_for_deletion():
			collected += 1
			status.text = "Golden crumbs: %d / 5" % collected
			holder.queue_free())

func _build_world() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("9bd2db")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("fff0ce")
	environment.ambient_light_energy = 0.8
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -30, 0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	add_child(sun)
	# Three safe islands and a deliberately wide moving bridge over the butter stream.
	_platform(Vector3(0, -0.3, -3), Vector3(12, 0.6, 12), Color("dbc277"))
	_platform(Vector3(0, -0.3, -15), Vector3(12, 0.6, 9), Color("e8ca7b"))
	_platform(Vector3(0, -0.3, -28), Vector3(12, 0.6, 12), Color("e0c17a"))
	_platform(Vector3(0, -0.15, -9.4), Vector3(3.5, 0.35, 2.5), Color("93643b"), Vector3(0, 0, 1.7), 3.0)
	_platform(Vector3(0, -0.15, -20.5), Vector3(3.5, 0.35, 2.8), Color("9a6839"), Vector3(0, 0, 1.5), 3.0)
	# A shallow visible stream sits below the play surface. Falling in resets the player.
	_round(Vector3(0, -3.2, -10), 8, 0.2, Color("eeb94f"))
	_round(Vector3(0, -3.2, -21), 8, 0.2, Color("eeb94f"))
	for x in [-7.0, 7.0]:
		for z in [-3.0, -15.0, -28.0]: _tree(Vector3(x, 0, z), 1.1)
	# Optional raised lookout on the first island: no required jump to proceed.
	_platform(Vector3(3.6, 0.25, -6.0), Vector3(1.7, 0.5, 1.7), Color("efd99a"))
	_platform(Vector3(4.2, 0.75, -7.0), Vector3(1.7, 0.5, 1.7), Color("f5dfa3"))
	_round(Vector3(4.3, 1.3, -7.1), 0.20, 0.6, Color("53b5ad"))
	# Cream banks and a distant wrapped-butter landmark frame the route.
	for x in [-5.2, 5.2]:
		_round(Vector3(x, 0.20, -3.5), 0.35, 0.4, Color("fff1c5"))
		_round(Vector3(x, 0.20, -27), 0.35, 0.4, Color("fff1c5"))
	_box(Vector3(9.0, 1.2, -30), Vector3(3.0, 2.4, 2.4), Color("eabf61"))
	_box(Vector3(9.0, 2.45, -30), Vector3(3.1, 0.12, 2.5), Color("fff2ca"))
	_round(Vector3(-4, 0.65, -15), 0.65, 1.3, Color("785435"))
	_round(Vector3(-4, 1.4, -15), 0.46, 0.18, Color("50bcb3"))
	gate = _box(Vector3(0, 1.3, -24), Vector3(4.5, 2.6, 0.4), Color("a17b3c"))
	_box(Vector3(-4.25, 1.3, -24), Vector3(3.5, 2.6, 0.4), Color("dfc681"))
	_box(Vector3(4.25, 1.3, -24), Vector3(3.5, 2.6, 0.4), Color("dfc681"))
	_box(Vector3(-2.5, 1.5, -24), Vector3(0.5, 3, 0.7), Color("fff0c6"))
	_box(Vector3(2.5, 1.5, -24), Vector3(0.5, 3, 0.7), Color("fff0c6"))
	_round(Vector3(4, 0.55, -14), 0.35, 1.1, Color("54c4b4"))
	_trigger(Vector3(4, 0.7, -14), 1.1, func(body):
		if body == player:
			checkpoint = Vector3(4, 0.15, -14)
			status.text = "Checkpoint saved. Find the teal churn switch." )
	for pos in [Vector3(2, 0.6, -3), Vector3(-3, 0.6, -6), Vector3(4, 0.6, -15), Vector3(-4, 0.6, -18), Vector3(3, 0.6, -29)]: _crumb(pos)
	_round(Vector3(0, 0.65, -32), 1.2, 1.3, Color("f2dfae"))

func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var panel := PanelContainer.new()
	panel.position = Vector2(16, 16)
	panel.custom_minimum_size = Vector2(520, 0)
	canvas.add_child(panel)
	var rows := VBoxContainer.new()
	panel.add_child(rows)
	var title := Label.new()
	title.text = "BUTTER MEADOWS — EARLY VERTICAL SLICE"
	rows.add_child(title)
	var help := Label.new()
	help.text = "WASD move · Shift run · Space jump · E use · click attack · mouse camera\nCross the stream, save the checkpoint, turn the teal churn."
	rows.add_child(help)
	health_label = Label.new()
	health_label.text = "Health: 5 / 5"
	rows.add_child(health_label)
	status = Label.new()
	status.text = "Collect golden crumbs and find the gate switch."
	rows.add_child(status)
	if DisplayServer.is_touchscreen_available():
		_add_touch_buttons(canvas)

func _add_touch_buttons(canvas: CanvasLayer) -> void:
	var ui := Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(ui)
	var joystick := Control.new()
	joystick.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.position = Vector2(30, -240)
	joystick.size = Vector2(210, 210)
	joystick.mouse_filter = Control.MOUSE_FILTER_STOP
	ui.add_child(joystick)
	var pad := ColorRect.new()
	pad.color = Color(0.1, 0.3, 0.3, 0.45)
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joystick.add_child(pad)
	joystick.gui_input.connect(func(event): _joystick_input(event, joystick))
	var names := ["JUMP", "USE", "RUN", "ATTACK"]
	for i in range(names.size()):
		var button := Button.new()
		button.text = names[i]
		button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		button.position = Vector2(-410 + i * 100, -125)
		button.size = Vector2(90, 80)
		ui.add_child(button)
		if i == 0: button.pressed.connect(controls.request_jump)
		if i == 1: button.pressed.connect(controls.request_interact)
		if i == 3: button.pressed.connect(controls.request_attack)
		if i == 2:
			button.button_down.connect(func(): controls.set_mobile_run(true))
			button.button_up.connect(func(): controls.set_mobile_run(false))

func _joystick_input(event: InputEvent, joystick: Control) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_id == -1:
			_touch_id = event.index
			_touch_origin = event.position
		elif not event.pressed and event.index == _touch_id:
			_touch_id = -1
			controls.set_mobile_move(Vector2.ZERO)
	elif event is InputEventScreenDrag and event.index == _touch_id:
		controls.set_mobile_move(((event.position - _touch_origin) / 70.0).limit_length(1.0))

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_R:
		_respawn()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.5:
		player.yaw.rotate_y(-event.relative.x * player.mouse_sensitivity)
		player.pitch.rotation.x = clampf(player.pitch.rotation.x - event.relative.y * player.mouse_sensitivity, deg_to_rad(-65), deg_to_rad(35))
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
