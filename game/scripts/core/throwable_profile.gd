class_name ThrowableProfile
extends Resource

@export_range(0.1, 100.0, 0.1) var mass_kg: float = 2.0
@export_range(0.1, 40.0, 0.1) var throw_impulse: float = 9.0
@export_range(0.1, 4.0, 0.05) var pickup_range: float = 2.2


func validate() -> PackedStringArray:
	var errors := PackedStringArray()
	if mass_kg <= 0.0:
		errors.append("mass_kg must be positive")
	if throw_impulse <= 0.0:
		errors.append("throw_impulse must be positive")
	if pickup_range <= 0.0:
		errors.append("pickup_range must be positive")
	return errors
