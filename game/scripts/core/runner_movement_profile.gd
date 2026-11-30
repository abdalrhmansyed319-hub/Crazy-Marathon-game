class_name RunnerMovementProfile
extends Resource

@export_range(0.1, 12.0, 0.1) var walk_speed: float = 4.0
@export_range(0.1, 16.0, 0.1) var run_speed: float = 6.5
@export_range(0.1, 20.0, 0.1) var sprint_speed: float = 9.0
@export_range(0.1, 60.0, 0.1) var ground_acceleration: float = 18.0
@export_range(0.1, 60.0, 0.1) var ground_braking: float = 22.0
@export_range(0.1, 30.0, 0.1) var air_acceleration: float = 6.0
@export_range(0.1, 50.0, 0.1) var gravity: float = 18.0
@export_range(0.1, 20.0, 0.1) var jump_speed: float = 7.2
@export_range(0.0, 0.3, 0.01) var jump_buffer_seconds: float = 0.10
@export_range(0.0, 0.3, 0.01) var coyote_seconds: float = 0.10
@export_range(0.1, 2.0, 0.01) var slide_duration_seconds: float = 0.70
@export_range(0.1, 10.0, 0.1) var slide_minimum_speed: float = 4.5
@export_range(0.1, 20.0, 0.1) var slide_friction: float = 2.5
@export_range(0.0, 12.0, 0.1) var slide_steering: float = 3.0
@export_range(0.1, 1.8, 0.01) var standing_capsule_height: float = 1.8
@export_range(0.1, 1.8, 0.01) var sliding_capsule_height: float = 0.95
@export_range(0.1, 0.8, 0.01) var capsule_radius: float = 0.35
@export_range(0.1, 30.0, 0.1) var turn_response: float = 14.0
@export var fall_reset_height: float = -15.0


func validate() -> PackedStringArray:
	var errors := PackedStringArray()
	if walk_speed <= 0.0 or run_speed <= 0.0 or sprint_speed <= 0.0:
		errors.append("movement speeds must be positive")
	if walk_speed > run_speed:
		errors.append("walk_speed must not exceed run_speed")
	if run_speed > sprint_speed:
		errors.append("run_speed must not exceed sprint_speed")
	if capsule_radius <= 0.0:
		errors.append("capsule_radius must be positive")
	if sliding_capsule_height <= 0.0 or standing_capsule_height <= 0.0:
		errors.append("capsule heights must be positive")
	if sliding_capsule_height < capsule_radius * 2.0:
		errors.append("sliding_capsule_height must be at least the capsule diameter")
	if standing_capsule_height < sliding_capsule_height:
		errors.append("standing_capsule_height must be at least the sliding height")
	return errors
