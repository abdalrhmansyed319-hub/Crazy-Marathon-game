class_name PickupThrowComponent
extends Node3D

const MAX_PICKUP_RAY_DISTANCE: float = 4.0

@export var owner_runner: RunnerMotor
@export var interaction_ray: RayCast3D
@export var hold_socket: Marker3D

var _held_prop: ThrowableProp


func _ready() -> void:
	if owner_runner == null or interaction_ray == null or hold_socket == null:
		push_error("PickupThrowComponent requires runner, ray, and hold socket")
		set_process(false)
		return
	interaction_ray.add_exception(owner_runner)
	owner_runner.interact_requested.connect(_on_interact_requested)


func _on_interact_requested() -> void:
	call_deferred("_process_interaction")


func _process_interaction() -> void:
	if _held_prop != null and is_instance_valid(_held_prop):
		_held_prop.throw_from_hold(hold_socket.global_transform, owner_runner.get_aim_direction())
		_held_prop = null
		return
	var world_aim := owner_runner.get_aim_direction()
	var local_aim := interaction_ray.global_transform.basis.inverse() * world_aim
	interaction_ray.target_position = local_aim.normalized() * MAX_PICKUP_RAY_DISTANCE
	interaction_ray.force_raycast_update()
	if not interaction_ray.is_colliding():
		return
	var collider: Object = interaction_ray.get_collider()
	if collider is ThrowableProp:
		var candidate := collider as ThrowableProp
		if candidate.profile == null:
			return
		var hit_distance := interaction_ray.global_position.distance_to(
			interaction_ray.get_collision_point()
		)
		if hit_distance > candidate.profile.pickup_range:
			return
		if candidate.try_pick_up(hold_socket):
			_held_prop = candidate
