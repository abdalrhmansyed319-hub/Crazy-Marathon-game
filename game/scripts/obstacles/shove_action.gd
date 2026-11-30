class_name ShoveAction
extends Node3D

@export var owner_runner: RunnerMotor
@export var shape_cast: ShapeCast3D
@export var profile: ShoveProfile

var _cooldown_remaining: float = 0.0
var _windup_remaining: float = 0.0


func _ready() -> void:
	if owner_runner == null or shape_cast == null or profile == null:
		push_error("ShoveAction requires owner, ShapeCast3D, and ShoveProfile")
		set_physics_process(false)
		return
	shape_cast.add_exception(owner_runner)
	owner_runner.shove_requested.connect(_on_shove_requested)


func _physics_process(delta: float) -> void:
	_cooldown_remaining = maxf(0.0, _cooldown_remaining - delta)
	if _windup_remaining <= 0.0:
		return
	_windup_remaining = maxf(0.0, _windup_remaining - delta)
	if _windup_remaining <= 0.0:
		_resolve_shove()


func _on_shove_requested() -> void:
	if _cooldown_remaining > 0.0 or _windup_remaining > 0.0:
		return
	_cooldown_remaining = profile.cooldown_seconds
	_windup_remaining = profile.windup_seconds
	if _windup_remaining <= 0.0:
		_resolve_shove()


func _resolve_shove() -> void:
	shape_cast.target_position = Vector3(0.0, 0.0, -profile.range_meters)
	shape_cast.force_shapecast_update()
	for index in range(shape_cast.get_collision_count()):
		var collider: Object = shape_cast.get_collider(index)
		if collider == owner_runner:
			continue
		var forward := owner_runner.get_forward_direction()
		var hit_velocity := forward * profile.knockback_speed + Vector3.UP * profile.upward_speed
		if collider is RunnerMotor:
			(collider as RunnerMotor).receive_shove(
				hit_velocity, profile.stagger_seconds, profile.hit_immunity_seconds
			)
			return
		if collider is RigidBody3D:
			(collider as RigidBody3D).apply_central_impulse(forward * profile.prop_impulse)
			return
