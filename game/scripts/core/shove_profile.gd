class_name ShoveProfile
extends Resource

@export_range(0.0, 1.0, 0.01) var windup_seconds: float = 0.18
@export_range(0.1, 5.0, 0.1) var cooldown_seconds: float = 2.4
@export_range(0.25, 3.0, 0.05) var range_meters: float = 1.4
@export_range(0.0, 15.0, 0.1) var knockback_speed: float = 4.0
@export_range(0.0, 8.0, 0.1) var upward_speed: float = 1.2
@export_range(0.0, 2.0, 0.05) var stagger_seconds: float = 0.55
@export_range(0.0, 3.0, 0.05) var hit_immunity_seconds: float = 1.2
@export_range(0.1, 20.0, 0.1) var prop_impulse: float = 5.0
