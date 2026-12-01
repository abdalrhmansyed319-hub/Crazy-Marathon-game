extends "res://scripts/toast_character.gd"
## Development controller; animation clips besides approved idle are experimental.

signal interaction_requested

# Preliminary calibration from measured foot-centroid excursion / half-cycle.
# These values do not guarantee foot locking; visual review is still required.
@export var walk_speed := 0.144
@export var run_speed := 0.259
@export var acceleration := 10.0
@export var air_control := 0.35
@export var jump_strength := 4.2
@export var gravity := 10.0
@export var turn_speed := 10.0

@onready var inputs = $CharacterInput
@onready var animation = $CharacterAnimation
var gameplay_state: String = "ground"
var status_message: String = ""
var _phase_time := 0.0
var _spawn := Vector3.ZERO
var _enabled := false

func _ready() -> void:
	super._ready()
	_spawn = global_position
	if not is_ready or not animation.configure(self):
		status_message = "Animation setup failed: " + animation.error_text
		return
	$CollisionShape3D.disabled = false
	_enabled = true
	status_message = "Experimental motion; visual review required"

func _physics_process(delta: float) -> void:
	if not _enabled:
		return
	if inputs.consume("reset"):
		reset_character()
		return
	if inputs.consume("interact"):
		interaction_requested.emit()
		status_message = "Interaction requested; no interaction animation or gameplay target"
	if gameplay_state == "preview" or gameplay_state == "neutral":
		velocity.x = 0.0
		velocity.z = 0.0
		velocity.y -= gravity * delta
		move_and_slide()
		return
	var jump_requested: bool = inputs.consume("jump")
	var attack_requested: bool = inputs.consume("attack")
	var grounded_before := is_on_floor()
	if jump_requested and grounded_before and gameplay_state == "ground":
		gameplay_state = "anticipation"
		_phase_time = 0.16
		animation.play_clip("jump_start", true)
	elif attack_requested and grounded_before and gameplay_state == "ground":
		gameplay_state = "attack"
		_phase_time = 0.7
		animation.play_clip("basic_attack", true)

	if gameplay_state == "anticipation":
		_phase_time -= delta
		if _phase_time <= 0.0:
			velocity.y = jump_strength
			gameplay_state = "air"
			animation.play_clip("jump_loop", true)
	elif gameplay_state == "attack" or gameplay_state == "landing":
		_phase_time -= delta
		if _phase_time <= 0.0:
			gameplay_state = "ground" if grounded_before else "air"

	var direction := _camera_relative_direction(inputs.move_vector())
	var target_speed: float = run_speed if inputs.running() else walk_speed
	var rate := acceleration if grounded_before else acceleration * air_control
	if gameplay_state == "attack" or gameplay_state == "landing" or gameplay_state == "anticipation":
		direction = Vector3.ZERO
	velocity.x = move_toward(velocity.x, direction.x * target_speed, rate * delta)
	velocity.z = move_toward(velocity.z, direction.z * target_speed, rate * delta)
	if not grounded_before or gameplay_state == "air":
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = -0.05
	if direction.length_squared() > 0.0001:
		$VisualRoot.rotation.y = lerp_angle($VisualRoot.rotation.y, atan2(direction.x, direction.z), minf(1.0, turn_speed * delta))
	move_and_slide()
	var grounded_after := is_on_floor()
	if gameplay_state == "air" and grounded_after and velocity.y <= 0.0:
		gameplay_state = "landing"
		_phase_time = 0.6
		animation.play_clip("landing", true)
	elif gameplay_state == "ground" and not grounded_after:
		gameplay_state = "air"
		animation.play_clip("jump_loop")
	if gameplay_state == "ground":
		if direction.length_squared() < 0.001:
			animation.play_clip("idle_prototype")
		elif inputs.running():
			animation.play_clip("run")
		else:
			animation.play_clip("walk")
	elif gameplay_state == "air":
		animation.play_clip("jump_loop")

func _camera_relative_direction(stick: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3(stick.x, 0.0, stick.y).limit_length(1.0)
	var right := camera.global_basis.x
	var forward := -camera.global_basis.z
	right.y = 0.0
	forward.y = 0.0
	right = right.normalized()
	forward = forward.normalized()
	return (right * stick.x - forward * stick.y).limit_length(1.0)

func preview_clip(name: String) -> void:
	if not _enabled or not animation.player.has_animation(name):
		return
	gameplay_state = "preview"
	animation.play_clip(name, true)
	status_message = "Manual preview: " + name

func preview_neutral() -> void:
	if not _enabled:
		return
	gameplay_state = "neutral"
	animation.reset_pose()
	status_message = "Neutral pose; press I to resume gameplay"

func resume_gameplay() -> void:
	if not _enabled:
		return
	gameplay_state = "ground" if is_on_floor() else "air"
	animation.play_clip("idle_prototype", true)
	status_message = "Experimental motion; visual review required"

func reset_character() -> void:
	global_position = _spawn
	velocity = Vector3.ZERO
	$VisualRoot.rotation = Vector3.ZERO
	inputs.clear()
	gameplay_state = "ground"
	_phase_time = 0.0
	animation.reset_pose()
	animation.play_clip("idle_prototype", true)
	status_message = "Character reset"
