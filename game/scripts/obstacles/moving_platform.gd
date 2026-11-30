class_name MovingPlatform
extends AnimatableBody3D

@export var profile: MovingPlatformProfile

var _origin: Vector3 = Vector3.ZERO
var _phase: float = 0.0


func _ready() -> void:
	if profile == null:
		push_error("MovingPlatform requires a MovingPlatformProfile")
		set_physics_process(false)
		return
	var errors := profile.validate()
	if not errors.is_empty():
		push_error("Invalid MovingPlatformProfile: " + str(errors))
		set_physics_process(false)
		return
	_origin = position
	_phase = profile.phase_offset


func _physics_process(delta: float) -> void:
	_phase = fposmod(_phase + 2.0 * delta / profile.round_trip_seconds, 2.0)
	var travel_fraction := _phase if _phase <= 1.0 else 2.0 - _phase
	position = _origin.lerp(_origin + profile.travel_offset, travel_fraction)
