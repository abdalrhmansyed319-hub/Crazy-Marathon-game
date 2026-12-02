extends CharacterBody3D
## New user-supplied character; movement is controller-driven, not root-motion-driven.

@export var walk_speed := 2.1
@export var run_speed := 4.0
@export var acceleration := 14.0
@export var braking := 18.0
@export var air_control := 0.35
@export var jump_velocity := 5.4
@export var gravity := 15.0
@export var turn_speed := 12.0
@export var mouse_sensitivity := 0.003

@onready var inputs = $CharacterInput
@onready var visual: Node3D = $VisualRoot
@onready var yaw: Node3D = $CameraYaw
@onready var pitch: Node3D = $CameraYaw/CameraPitch
@onready var spring: SpringArm3D = $CameraYaw/CameraPitch/SpringArm3D
@onready var camera: Camera3D = $CameraYaw/CameraPitch/SpringArm3D/Camera3D
@onready var tree: AnimationTree = $AnimationTree
var animation_player: AnimationPlayer
var playback: AnimationNodeStateMachinePlayback
var clips: Dictionary = {}
var clip_names: PackedStringArray = []
var current_state := ""
var preview_mode := false
var message := "Loading character"
var ready_for_play := false

func _ready() -> void:
	spring.add_excluded_object(get_rid())
	var model := $VisualRoot.get_child(0)
	animation_player = _find_player(model)
	if animation_player == null:
		message = "ERROR: imported model has no AnimationPlayer"
		push_error(message)
		return
	for name in animation_player.get_animation_list():
		var key := String(name).get_file()
		clips[key] = name
		clip_names.append(key)
	for required in ["Idle", "Walking", "RunFast"]:
		if not clips.has(required):
			message = "ERROR: missing imported clip " + required
			push_error(message)
			return
	# Duplicate runtime animations so setting loop mode cannot modify the source file.
	# All imported clips are still available for explicit preview.
	for key in clips:
		var full: StringName = clips[key]
		var original := animation_player.get_animation(full)
		var copy := original.duplicate(true) as Animation
		copy.loop_mode = Animation.LOOP_LINEAR if key in ["Idle", "Walking", "Running", "RunFast", "Run_03", "Slow_Orc_Walk"] else Animation.LOOP_NONE
		var library_name := String(full).get_base_dir()
		if library_name == ".": library_name = ""
		var lib := animation_player.get_animation_library(library_name)
		lib.remove_animation(String(full).get_file())
		lib.add_animation(String(full).get_file(), copy)
	var machine := AnimationNodeStateMachine.new()
	for key in ["Idle", "Walking", "Running"]:
		var node := AnimationNodeAnimation.new()
		node.animation = clips["RunFast" if key == "Running" else key]
		machine.add_node(key, node)
	var names := ["Idle", "Walking", "Running"]
	for from in names:
		for to in names:
			if from == to: continue
			var transition := AnimationNodeStateMachineTransition.new()
			transition.xfade_time = 0.16
			machine.add_transition(from, to, transition)
	tree.tree_root = machine
	tree.anim_player = tree.get_path_to(animation_player)
	tree.active = true
	playback = tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	if playback == null:
		message = "ERROR: animation state machine failed"
		push_error(message)
		return
	playback.start("Idle")
	current_state = "Idle"
	ready_for_play = true
	message = "Jump/landing/attack clips not supplied; controls remain physical only"

func _find_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer: return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_player(child)
		if found != null: return found
	return null

func _physics_process(delta: float) -> void:
	if not ready_for_play: return
	if inputs.consume("reset"):
		global_position = Vector3(0, 0.1, 0)
		velocity = Vector3.ZERO
	if inputs.consume("attack"):
		message = "No unambiguous attack clip supplied; Boxing_Practice is preview-only"
	if preview_mode:
		velocity.x = 0.0
		velocity.z = 0.0
		velocity.y -= gravity * delta
		move_and_slide()
		return
	var on_ground := is_on_floor()
	var stick: Vector2 = inputs.move_vector()
	var forward := -camera.global_basis.z
	var right := camera.global_basis.x
	forward.y = 0.0; right.y = 0.0
	forward = forward.normalized(); right = right.normalized()
	var direction: Vector3 = (right * stick.x - forward * stick.y).limit_length(1.0)
	var speed: float = run_speed if inputs.running() else walk_speed
	var accel: float = acceleration if direction.length_squared() > 0.001 else braking
	if not on_ground: accel *= air_control
	velocity.x = move_toward(velocity.x, direction.x * speed, accel * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, accel * delta)
	if on_ground and inputs.consume("jump"):
		velocity.y = jump_velocity
		message = "Physical jump: no jump/air/landing animation supplied"
	else:
		# Consume in air too, so a buffered button does not fire after landing.
		if not on_ground: inputs.consume("jump")
		velocity.y -= gravity * delta
	if direction.length_squared() > 0.001:
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(direction.x, direction.z), minf(turn_speed * delta, 1.0))
	move_and_slide()
	if global_position.y < -10.0:
		global_position = Vector3(0, 0.1, 0)
		velocity = Vector3.ZERO
	var horizontal := Vector2(velocity.x, velocity.z).length()
	# No invented airborne clip: hold a plausible Idle pose until grounded.
	var desired := "Idle"
	if is_on_floor() and horizontal > 0.15:
		desired = "Running" if inputs.running() and horizontal > walk_speed * 0.9 else "Walking"
	if desired != current_state:
		playback.travel(desired)
		current_state = desired

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw.rotate_y(-event.relative.x * mouse_sensitivity)
		pitch.rotation.x = clampf(pitch.rotation.x - event.relative.y * mouse_sensitivity, deg_to_rad(-65), deg_to_rad(35))

func preview_clip(key: String) -> void:
	if not ready_for_play or not clips.has(key): return
	preview_mode = true
	tree.active = false
	animation_player.stop()
	animation_player.play(clips[key])
	message = "Preview: " + key + " (not a gameplay role)"

func resume_play() -> void:
	if not ready_for_play: return
	animation_player.stop()
	inputs.clear()
	preview_mode = false
	tree.active = true
	playback.start("Idle", true)
	current_state = "Idle"
	message = "Gameplay resumed; jump/attack animations unavailable"
