extends Node3D
## Separate temporary controller test arena. Not a campaign level.
@onready var player = $NewToastPlayer
@onready var status: Label = $HUD/Panel/Margin/Rows/Status
@onready var chooser: OptionButton = $HUD/Panel/Margin/Rows/ClipPicker
@onready var pause_label: Label = $HUD/PauseLabel
var paused := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	_build_arena()
	$HUD/Panel/Margin/Rows/Preview.pressed.connect(_preview)
	$HUD/Panel/Margin/Rows/Resume.pressed.connect(_resume_gameplay)
	await get_tree().process_frame
	for clip in player.clip_names:
		chooser.add_item(clip)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(_delta: float) -> void:
	if not is_instance_valid(player): return
	status.text = "State: %s | speed %.2f | grounded %s\n%s" % [player.current_state, Vector2(player.velocity.x, player.velocity.z).length(), str(player.is_on_floor()), player.message]

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_set_paused(not paused)
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB and not paused:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()

func _set_paused(value: bool) -> void:
	paused = value
	get_tree().paused = value
	pause_label.visible = value
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED

func _preview() -> void:
	if chooser.item_count == 0: return
	player.preview_clip(chooser.get_item_text(chooser.selected))

func _resume_gameplay() -> void:
	player.resume_play()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_arena() -> void:
	# The floor and all obstacles have matching collision and visible geometry.
	_box("Ground", Vector3(0, -0.2, 0), Vector3(24, 0.4, 24), Color("62806e"))
	_box("Low step", Vector3(3.1, 0.22, -2.0), Vector3(2.2, 0.44, 2.2), Color("bd8a56"))
	_box("Middle platform", Vector3(5.5, 0.48, -2.0), Vector3(2.2, 0.96, 2.2), Color("d39a5e"))
	_box("High platform", Vector3(7.9, 0.74, -2.0), Vector3(2.2, 1.48, 2.2), Color("e1ae6c"))
	_box("Ramp", Vector3(-4.0, 0.64, -2.0), Vector3(2.2, 0.25, 4.5), Color("c69d70"), -0.26)
	_box("Ramp landing", Vector3(-4.0, 1.20, -5.0), Vector3(2.4, 2.4, 1.7), Color("bd8a56"))
	_box("Obstacle one", Vector3(-2, 0.55, 3), Vector3(0.8, 1.1, 0.8), Color("ead096"))
	_box("Obstacle two", Vector3(2, 0.45, 4), Vector3(1.3, 0.9, 0.8), Color("d4aa69"))
	for x in [-11.8, 11.8]: _box("Boundary", Vector3(x, 1.0, 0), Vector3(0.4, 2, 24), Color("53685b"))
	for z in [-11.8, 11.8]: _box("Boundary", Vector3(0, 1.0, z), Vector3(24, 2, 0.4), Color("53685b"))

func _box(label: String, location: Vector3, size: Vector3, tint: Color, angle_x: float = 0.0) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = location
	body.rotation.x = angle_x
	add_child(body)
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.95
	mesh.material = material
	var visible := MeshInstance3D.new()
	visible.mesh = mesh
	body.add_child(visible)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
