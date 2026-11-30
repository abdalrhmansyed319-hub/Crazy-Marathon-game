class_name RunnerCameraProfile
extends Resource

@export_range(0.1, 6.0, 0.1) var spring_length: float = 4.5
@export_range(0.5, 3.0, 0.05) var follow_height: float = 1.45
@export_range(1.0, 30.0, 0.5) var follow_response: float = 14.0
@export_range(0.0005, 0.01, 0.0001) var mouse_sensitivity: float = 0.0025
@export_range(0.1, 5.0, 0.1) var stick_radians_per_second: float = 2.0
@export_range(-80.0, 0.0, 1.0) var minimum_pitch_degrees: float = -35.0
@export_range(0.0, 80.0, 1.0) var maximum_pitch_degrees: float = 50.0
