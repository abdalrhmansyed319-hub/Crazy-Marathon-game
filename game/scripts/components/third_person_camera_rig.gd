class_name ThirdPersonCameraRig
extends Node3D

@export var target: Node3D
@export var pitch_pivot: Node3D
@export var spring_arm: SpringArm3D
@export var camera_profile: RunnerCameraProfile

var _look_stick: Vector2 = Vector2.ZERO
var _yaw: float = 0.0
var _pitch: float = deg_to_rad(-12.0)


func _ready() -> void:
	if target == null or pitch_pivot == null or spring_arm == null or camera_profile == null:
		push_error("ThirdPersonCameraRig requires target, pitch pivot, spring arm, and profile")
		set_process(false)
		return
	spring_arm.spring_length = camera_profile.spring_length
	_yaw = global_rotation.y
	global_position = target.global_position + Vector3.UP * camera_profile.follow_height
	_pitch = clampf(
		_pitch,
		deg_to_rad(camera_profile.minimum_pitch_degrees),
		deg_to_rad(camera_profile.maximum_pitch_degrees)
	)


func set_look_intent(look: Vector2) -> void:
	_look_stick = look


func add_mouse_delta(mouse_delta: Vector2) -> void:
	_yaw -= mouse_delta.x * camera_profile.mouse_sensitivity
	_pitch -= mouse_delta.y * camera_profile.mouse_sensitivity
	_clamp_pitch()


func _process(delta: float) -> void:
	if target == null:
		return
	_yaw -= _look_stick.x * camera_profile.stick_radians_per_second * delta
	_pitch -= _look_stick.y * camera_profile.stick_radians_per_second * delta
	_clamp_pitch()
	var follow_target := target.global_position + Vector3.UP * camera_profile.follow_height
	var response := 1.0 - exp(-camera_profile.follow_response * delta)
	global_position = global_position.lerp(follow_target, response)
	global_rotation = Vector3(0.0, _yaw, 0.0)
	pitch_pivot.rotation.x = _pitch
	_look_stick = Vector2.ZERO


func _clamp_pitch() -> void:
	_pitch = clampf(
		_pitch,
		deg_to_rad(camera_profile.minimum_pitch_degrees),
		deg_to_rad(camera_profile.maximum_pitch_degrees)
	)
