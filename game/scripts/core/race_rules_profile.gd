class_name RaceRulesProfile
extends Resource

@export_range(0.0, 10.0, 0.1) var countdown_seconds: float = 3.0
@export_range(30.0, 600.0, 1.0) var time_limit_seconds: float = 180.0


func validate() -> PackedStringArray:
	var errors := PackedStringArray()
	if countdown_seconds < 0.0:
		errors.append("countdown_seconds cannot be negative")
	if time_limit_seconds <= 0.0:
		errors.append("time_limit_seconds must be positive")
	return errors
