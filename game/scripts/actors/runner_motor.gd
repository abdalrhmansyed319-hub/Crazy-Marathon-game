class_name RunnerMotor
extends CharacterBody3D

signal grounded_changed(is_grounded: bool)
signal jumped
signal landed(floor_normal: Vector3)
signal posture_changed(is_sliding: bool)
signal shove_requested
signal interact_requested
signal respawned

@export var movement_profile: RunnerMovementProfile
@export var collision_shape: CollisionShape3D
@export var stand_clearance: ShapeCast3D
@export var view_basis: Node3D

var _intent: CharacterIntent = CharacterIntent.new()
var _capsule_shape: CapsuleShape3D
var _checkpoint_transform: Transform3D = Transform3D.IDENTITY
var _has_checkpoint: bool = false
var _is_sliding: bool = false
var _slide_remaining: float = 0.0
var _slide_direction: Vector3 = Vector3.FORWARD
var _jump_buffer_remaining: float = 0.0
var _coyote_remaining: float = 0.0
var _stagger_remaining: float = 0.0
var _hit_immunity_remaining: float = 0.0
var _was_grounded: bool = false
var _visual_base_scale: Vector3 = Vector3.ONE

@onready var _visual_root: Node3D = %VisualRoot
@onready var _visual_mesh: MeshInstance3D = $VisualRoot/RunnerBody


func _ready() -> void:
	if movement_profile == null:
		push_error("RunnerMotor requires a RunnerMovementProfile")
		set_physics_process(false)
		return
	var errors := movement_profile.validate()
	if not errors.is_empty():
		push_error("Invalid RunnerMovementProfile: " + str(errors))
		set_physics_process(false)
		return
	if (
		collision_shape == null
		or stand_clearance == null
		or _visual_root == null
		or _visual_mesh == null
	):
		push_error("RunnerMotor requires collision, stand-clearance, and visual-root references")
		set_physics_process(false)
		return
	var source_shape := collision_shape.shape as CapsuleShape3D
	var source_clearance := stand_clearance.shape as CapsuleShape3D
	var source_mesh := _visual_mesh.mesh as CapsuleMesh
	if source_shape == null or source_clearance == null or source_mesh == null:
		push_error("RunnerMotor requires capsule collision, clearance, and visual shapes")
		set_physics_process(false)
		return
	_capsule_shape = source_shape.duplicate() as CapsuleShape3D
	_capsule_shape.radius = movement_profile.capsule_radius
	collision_shape.shape = _capsule_shape
	var clearance_shape := source_clearance.duplicate() as CapsuleShape3D
	clearance_shape.radius = movement_profile.capsule_radius
	clearance_shape.height = movement_profile.standing_capsule_height
	stand_clearance.shape = clearance_shape
	stand_clearance.position.y = movement_profile.standing_capsule_height * 0.5 + 0.05
	var visual_capsule := source_mesh.duplicate() as CapsuleMesh
	visual_capsule.radius = movement_profile.capsule_radius
	visual_capsule.height = movement_profile.standing_capsule_height
	_visual_mesh.mesh = visual_capsule
	_visual_base_scale = _visual_root.scale
	_set_capsule_height(movement_profile.standing_capsule_height)


func set_intent(intent: CharacterIntent) -> void:
	if intent != null:
		_intent = intent


func set_checkpoint(spawn_transform: Transform3D) -> void:
	_checkpoint_transform = spawn_transform
	_has_checkpoint = true


func get_forward_direction() -> Vector3:
	var forward := -global_transform.basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.0001:
		return Vector3.FORWARD
	return forward.normalized()


func get_aim_direction() -> Vector3:
	if view_basis == null:
		return get_forward_direction()
	var aim_direction := -view_basis.global_transform.basis.z
	if aim_direction.length_squared() < 0.0001:
		return get_forward_direction()
	return aim_direction.normalized()


func is_sliding() -> bool:
	return _is_sliding


func receive_shove(impulse: Vector3, stagger_seconds: float, immunity_seconds: float) -> void:
	if _hit_immunity_remaining > 0.0:
		return
	velocity += impulse
	_stagger_remaining = maxf(_stagger_remaining, stagger_seconds)
	_hit_immunity_remaining = maxf(_hit_immunity_remaining, immunity_seconds)


func _physics_process(delta: float) -> void:
	if movement_profile == null:
		return
	_hit_immunity_remaining = maxf(0.0, _hit_immunity_remaining - delta)
	_stagger_remaining = maxf(0.0, _stagger_remaining - delta)
	_process_edge_intents()
	_update_jump_buffer(delta)
	_update_slide_timer(delta)
	if global_position.y < movement_profile.fall_reset_height:
		_respawn_at_checkpoint()
		return

	var was_on_floor := is_on_floor()
	if was_on_floor:
		_coyote_remaining = movement_profile.coyote_seconds
	else:
		_coyote_remaining = maxf(0.0, _coyote_remaining - delta)

	var move_direction := _get_move_direction()
	if _stagger_remaining > 0.0:
		move_direction = Vector3.ZERO
	if _intent.jump_pressed:
		_intent.jump_pressed = false

	if _jump_buffer_remaining > 0.0 and (was_on_floor or _coyote_remaining > 0.0):
		if not _is_sliding and _stagger_remaining <= 0.0:
			velocity.y = movement_profile.jump_speed
			_jump_buffer_remaining = 0.0
			_coyote_remaining = 0.0
			jumped.emit()

	var input_strength := clampf(_intent.movement.length(), 0.0, 1.0)
	var target_speed := movement_profile.walk_speed
	if input_strength > 0.01:
		target_speed = lerpf(
			movement_profile.walk_speed, movement_profile.run_speed, input_strength
		)
		if _intent.sprint_requested:
			target_speed = lerpf(
				movement_profile.run_speed, movement_profile.sprint_speed, input_strength
			)
	var target_horizontal := move_direction * target_speed
	var horizontal_velocity := Vector3(velocity.x, 0.0, velocity.z)

	if _is_sliding:
		if move_direction.length_squared() > 0.0001:
			var steering := clampf(movement_profile.slide_steering * delta, 0.0, 1.0)
			_slide_direction = _slide_direction.lerp(move_direction, steering).normalized()
		var slide_speed := maxf(
			0.0, horizontal_velocity.length() - movement_profile.slide_friction * delta
		)
		if _slide_remaining <= 0.0 and move_direction.length_squared() > 0.0001:
			if slide_speed <= 0.5:
				_slide_direction = move_direction
			slide_speed = move_toward(
				slide_speed,
				movement_profile.walk_speed,
				movement_profile.ground_acceleration * delta
			)
		horizontal_velocity = _slide_direction * slide_speed
	else:
		var acceleration := movement_profile.air_acceleration
		if was_on_floor:
			acceleration = movement_profile.ground_acceleration
			if input_strength <= 0.01:
				acceleration = movement_profile.ground_braking
		if _stagger_remaining > 0.0:
			target_horizontal = Vector3.ZERO
		horizontal_velocity = horizontal_velocity.move_toward(
			target_horizontal, acceleration * delta
		)

	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.z
	if not was_on_floor:
		velocity.y -= movement_profile.gravity * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0

	_update_facing(move_direction, delta)
	move_and_slide()
	var on_floor_after_move := is_on_floor()
	if not was_on_floor and on_floor_after_move:
		landed.emit(get_floor_normal())
	if on_floor_after_move != _was_grounded:
		_was_grounded = on_floor_after_move
		grounded_changed.emit(on_floor_after_move)
	if on_floor_after_move:
		_coyote_remaining = movement_profile.coyote_seconds


func _process_edge_intents() -> void:
	if _intent.slide_pressed:
		_intent.slide_pressed = false
		_try_start_slide()
	if _intent.shove_pressed:
		_intent.shove_pressed = false
		shove_requested.emit()
	if _intent.interact_pressed:
		_intent.interact_pressed = false
		interact_requested.emit()


func _update_jump_buffer(delta: float) -> void:
	if _intent.jump_pressed:
		_jump_buffer_remaining = movement_profile.jump_buffer_seconds
		_intent.jump_pressed = false
	else:
		_jump_buffer_remaining = maxf(0.0, _jump_buffer_remaining - delta)


func _update_slide_timer(delta: float) -> void:
	if not _is_sliding:
		return
	_slide_remaining = maxf(0.0, _slide_remaining - delta)
	if _slide_remaining <= 0.0 and _can_stand():
		_set_sliding(false)


func _try_start_slide() -> void:
	if _is_sliding or not is_on_floor() or _stagger_remaining > 0.0:
		return
	var horizontal_velocity := Vector3(velocity.x, 0.0, velocity.z)
	if horizontal_velocity.length() < movement_profile.slide_minimum_speed:
		return
	_slide_direction = horizontal_velocity.normalized()
	_slide_remaining = movement_profile.slide_duration_seconds
	_set_sliding(true)


func _set_sliding(value: bool, force: bool = false) -> void:
	if value == _is_sliding:
		return
	if not value and not force and not _can_stand():
		return
	_is_sliding = value
	var desired_height := (
		movement_profile.sliding_capsule_height
		if value
		else movement_profile.standing_capsule_height
	)
	_set_capsule_height(desired_height)
	posture_changed.emit(_is_sliding)


func _set_capsule_height(height: float) -> void:
	if _capsule_shape == null or collision_shape == null:
		return
	_capsule_shape.height = height
	collision_shape.position.y = height * 0.5
	if _visual_root != null and movement_profile.standing_capsule_height > 0.0:
		var height_ratio := height / movement_profile.standing_capsule_height
		_visual_root.scale = _visual_base_scale * Vector3(1.0, height_ratio, 1.0)


func _can_stand() -> bool:
	if stand_clearance == null:
		return true
	stand_clearance.force_shapecast_update()
	return not stand_clearance.is_colliding()


func _get_move_direction() -> Vector3:
	var input_vector := _intent.movement
	if input_vector.length_squared() < 0.0001:
		return Vector3.ZERO
	var camera_forward := Vector3.FORWARD
	var camera_right := Vector3.RIGHT
	if view_basis != null:
		var basis := view_basis.global_transform.basis
		camera_forward = -basis.z
		camera_right = basis.x
	camera_forward.y = 0.0
	camera_right.y = 0.0
	if camera_forward.length_squared() < 0.0001:
		camera_forward = Vector3.FORWARD
	else:
		camera_forward = camera_forward.normalized()
	if camera_right.length_squared() < 0.0001:
		camera_right = Vector3.RIGHT
	else:
		camera_right = camera_right.normalized()
	var direction := camera_right * input_vector.x + camera_forward * -input_vector.y
	if direction.length_squared() < 0.0001:
		return Vector3.ZERO
	return direction.normalized()


func _update_facing(direction: Vector3, delta: float) -> void:
	if direction.length_squared() < 0.0001 or _is_sliding:
		return
	var target_yaw := atan2(-direction.x, -direction.z)
	var response := 1.0 - exp(-movement_profile.turn_response * delta)
	rotation.y = lerp_angle(rotation.y, target_yaw, response)


func _respawn_at_checkpoint() -> void:
	if not _has_checkpoint:
		return
	global_transform = _checkpoint_transform
	velocity = Vector3.ZERO
	_jump_buffer_remaining = 0.0
	_coyote_remaining = 0.0
	_stagger_remaining = 0.0
	if _is_sliding:
		_set_sliding(false, true)
	respawned.emit()
