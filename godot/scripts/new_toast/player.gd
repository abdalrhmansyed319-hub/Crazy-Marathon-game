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
var jump_available := false
var jump_phase := "ground"
var phase_time := 0.0
var queued_jump := false
const ANTICIPATION_TIME := 0.12
const JUMP_CANDIDATE = preload("res://assets/new_toast/jump_candidate/toastie_jump_candidate.glb")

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
	# Import candidate clips into their own library on the ORIGINAL model's player.
	# The candidate is a duplicate with identical node/skeleton paths, never an overwrite.
	var jump_scene := JUMP_CANDIDATE.instantiate()
	var jump_player := _find_player(jump_scene)
	if jump_player != null:
		var jump_library := AnimationLibrary.new()
		for name in jump_player.get_animation_list():
			var key := String(name).get_file()
			# Godot's glTF importer strips the recognized _Loop suffix.
			if key == "Jump": key = "Jump_Loop"
			if key not in ["Jump_Start", "Jump_Loop", "Jump_Land"]: continue
			var clip := jump_player.get_animation(name).duplicate(true) as Animation
			clip.loop_mode = Animation.LOOP_LINEAR if key == "Jump_Loop" else Animation.LOOP_NONE
			jump_library.add_animation(key, clip)
		if jump_library.get_animation_list().size() == 3:
			animation_player.add_animation_library("custom_jump", jump_library)
			for key in ["Jump_Start", "Jump_Loop", "Jump_Land"]:
				clips[key] = StringName("custom_jump/" + key)
				clip_names.append(key)
			jump_available = true
	jump_scene.free()
	var machine := AnimationNodeStateMachine.new()
	var names := ["Idle", "Walking", "Running"]
	if jump_available: names.append_array(["Jump_Start", "Jump_Loop", "Jump_Land"])
	for key in names:
		var node := AnimationNodeAnimation.new()
		node.animation = clips["RunFast" if key == "Running" else key]
		machine.add_node(key, node)
	for from in names:
		for to in names:
			if from == to: continue
			var transition := AnimationNodeStateMachineTransition.new()
			transition.xfade_time = 0.08 if from.begins_with("Jump_") or to.begins_with("Jump_") else 0.16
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
	message = "Jump candidate is unapproved; attack animation unavailable" if jump_available else "Jump candidate unavailable; physical jump only"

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
		jump_phase = "ground"
		queued_jump = false
	if inputs.consume("attack"):
		message = "No unambiguous attack clip supplied; Boxing_Practice is preview-only"
	if preview_mode:
		inputs.consume("jump")
		velocity.x = 0.0
		velocity.z = 0.0
		velocity.y -= gravity * delta
		move_and_slide()
		return
	var on_ground := is_on_floor()
	var jump_pressed: bool = inputs.consume("jump")
	if jump_pressed and on_ground:
		if jump_phase == "land":
			queued_jump = true
		elif jump_phase == "ground":
			_begin_jump()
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
	phase_time += delta
	if jump_phase == "anticipation" and not on_ground:
		jump_phase = "air"
		phase_time = 0.0
	elif jump_phase == "anticipation" and phase_time >= ANTICIPATION_TIME:
		velocity.y = jump_velocity
		jump_phase = "start_air"
		phase_time = 0.0
	else:
		velocity.y -= gravity * delta
	if direction.length_squared() > 0.001:
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(direction.x, direction.z), minf(turn_speed * delta, 1.0))
	move_and_slide()
	if global_position.y < -10.0:
		global_position = Vector3(0, 0.1, 0)
		velocity = Vector3.ZERO
		jump_phase = "ground"
		queued_jump = false
	var now_grounded := is_on_floor()
	if not now_grounded and jump_phase == "ground":
		jump_phase = "air"
		phase_time = 0.0
	elif not now_grounded and jump_phase == "land":
		jump_phase = "air"
		phase_time = 0.0
	elif now_grounded and not on_ground and jump_phase in ["start_air", "air"]:
		jump_phase = "land" if jump_available else "ground"
		phase_time = 0.0
	elif jump_phase == "start_air" and phase_time >= maxf(0.0, _clip_length("Jump_Start") - ANTICIPATION_TIME):
		jump_phase = "air"
		phase_time = 0.0
	elif jump_phase == "land" and phase_time >= _clip_length("Jump_Land"):
		jump_phase = "ground"
		phase_time = 0.0
		if queued_jump and now_grounded:
			queued_jump = false
			_begin_jump()
	var horizontal := Vector2(velocity.x, velocity.z).length()
	var desired := "Idle"
	if jump_available and jump_phase in ["anticipation", "start_air"]:
		desired = "Jump_Start"
	elif jump_available and jump_phase == "air":
		desired = "Jump_Loop"
	elif jump_available and jump_phase == "land":
		desired = "Jump_Land"
	elif now_grounded and horizontal > 0.15:
		desired = "Running" if inputs.running() and horizontal > walk_speed * 0.9 else "Walking"
	if desired != current_state:
		playback.travel(desired)
		current_state = desired

func _begin_jump() -> void:
	queued_jump = false
	phase_time = 0.0
	if jump_available:
		jump_phase = "anticipation"
	else:
		velocity.y = jump_velocity
		jump_phase = "start_air"

func _clip_length(key: String) -> float:
	return animation_player.get_animation(clips[key]).length if clips.has(key) else 0.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw.rotate_y(-event.relative.x * mouse_sensitivity)
		pitch.rotation.x = clampf(pitch.rotation.x - event.relative.y * mouse_sensitivity, deg_to_rad(-65), deg_to_rad(35))

func preview_clip(key: String) -> void:
	if not ready_for_play or not clips.has(key): return
	preview_mode = true
	queued_jump = false
	jump_phase = "ground"
	tree.active = false
	animation_player.stop()
	animation_player.play(clips[key])
	message = "Preview: " + key + " (not a gameplay role)"

func resume_play() -> void:
	if not ready_for_play: return
	animation_player.stop()
	inputs.clear()
	jump_phase = "ground"
	phase_time = 0.0
	queued_jump = false
	preview_mode = false
	tree.active = true
	playback.start("Idle", true)
	current_state = "Idle"
	message = "Gameplay resumed; jump candidate remains unapproved" if jump_available else "Gameplay resumed; jump candidate unavailable"
