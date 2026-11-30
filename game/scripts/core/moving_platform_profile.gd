class_name MovingPlatformProfile
extends Resource

@export var travel_offset: Vector3 = Vector3(2.0, 0.0, 0.0)
@export_range(0.5, 20.0, 0.1) var round_trip_seconds: float = 4.0
@export_range(0.0, 1.0, 0.01) var phase_offset: float = 0.0


func validate() -> PackedStringArray:
	var errors := PackedStringArray()
	if round_trip_seconds <= 0.0:
		errors.append("round_trip_seconds must be positive")
	if travel_offset.length_squared() <= 0.0001:
		errors.append("travel_offset must be non-zero")
	return errors
