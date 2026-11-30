extends SceneTree

var _failures: int = 0
var _assertions: int = 0


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_test_runner_movement_profile()
	_test_race_rules_profile()
	_test_throwable_profile()
	print("Tests: %d assertions, %d failures" % [_assertions, _failures])
	quit(1 if _failures > 0 else 0)


func _test_runner_movement_profile() -> void:
	var valid_profile := RunnerMovementProfile.new()
	_expect(valid_profile.validate().is_empty(), "default movement profile is valid")
	valid_profile.walk_speed = 10.0
	_expect(not valid_profile.validate().is_empty(), "walk speed above run speed is rejected")
	valid_profile.walk_speed = 4.0
	valid_profile.sliding_capsule_height = 0.5
	_expect(not valid_profile.validate().is_empty(), "slide capsule below diameter is rejected")
	valid_profile.sliding_capsule_height = 0.95
	valid_profile.capsule_radius = 0.0
	_expect(not valid_profile.validate().is_empty(), "non-positive capsule radius is rejected")


func _test_race_rules_profile() -> void:
	var valid_profile := RaceRulesProfile.new()
	_expect(valid_profile.validate().is_empty(), "default race rules are valid")
	valid_profile.time_limit_seconds = 0.0
	_expect(not valid_profile.validate().is_empty(), "zero race time limit is rejected")


func _test_throwable_profile() -> void:
	var valid_profile := ThrowableProfile.new()
	_expect(valid_profile.validate().is_empty(), "default throwable profile is valid")
	valid_profile.mass_kg = 0.0
	_expect(not valid_profile.validate().is_empty(), "non-positive throwable mass is rejected")


func _expect(condition: bool, test_name: String) -> void:
	_assertions += 1
	if condition:
		return
	_failures += 1
	push_error("FAIL: " + test_name)
