class_name ThrowableProp
extends RigidBody3D

@export var profile: ThrowableProfile

var _source_parent: Node3D
var _saved_collision_layer: int = 0
var _saved_collision_mask: int = 0
var _is_held: bool = false


func _ready() -> void:
	if profile == null:
		push_error("ThrowableProp requires a ThrowableProfile")
		freeze = true
		return
	var errors := profile.validate()
	if not errors.is_empty():
		push_error("Invalid ThrowableProfile: " + str(errors))
		freeze = true
		return
	mass = profile.mass_kg


func try_pick_up(hold_socket: Marker3D) -> bool:
	if _is_held or profile == null or hold_socket == null:
		return false
	_source_parent = get_parent() as Node3D
	if _source_parent == null:
		return false
	_saved_collision_layer = collision_layer
	_saved_collision_mask = collision_mask
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	freeze = true
	sleeping = true
	collision_layer = 0
	collision_mask = 0
	reparent(hold_socket, false)
	transform = Transform3D.IDENTITY
	_is_held = true
	return true


func throw_from_hold(throw_origin: Transform3D, direction: Vector3) -> void:
	if not _is_held or _source_parent == null or profile == null:
		return
	var world_parent := _source_parent
	reparent(world_parent, true)
	global_transform = throw_origin
	collision_layer = _saved_collision_layer
	collision_mask = _saved_collision_mask
	freeze = false
	sleeping = false
	apply_central_impulse(direction.normalized() * profile.throw_impulse)
	_source_parent = null
	_is_held = false


func is_held() -> bool:
	return _is_held
