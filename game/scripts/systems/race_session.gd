class_name RaceSession
extends Node

signal race_state_changed(state_id: int, status_text: String)
signal race_finished(elapsed_seconds: float)
signal pause_changed(is_paused: bool)

enum RaceState { WAITING, COUNTDOWN, RUNNING, FINISHED, TIMEOUT }

@export var runner: RunnerMotor
@export var start_marker: Marker3D
@export var rules_profile: RaceRulesProfile

var _state: RaceState = RaceState.WAITING
var _countdown_remaining: float = 0.0
var _elapsed_seconds: float = 0.0
var _is_paused: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if runner == null or start_marker == null or rules_profile == null:
		push_error("RaceSession requires runner, start marker, and rules profile")
		set_process(false)
		return
	var errors := rules_profile.validate()
	if not errors.is_empty():
		push_error("Invalid RaceRulesProfile: " + str(errors))
		set_process(false)
		return
	runner.set_checkpoint(start_marker.global_transform)
	_countdown_remaining = rules_profile.countdown_seconds
	_set_state(RaceState.COUNTDOWN)


func _process(delta: float) -> void:
	if _is_paused:
		return
	match _state:
		RaceState.COUNTDOWN:
			_countdown_remaining = maxf(0.0, _countdown_remaining - delta)
			if _countdown_remaining <= 0.0:
				_set_state(RaceState.RUNNING)
		RaceState.RUNNING:
			_elapsed_seconds += delta
			if _elapsed_seconds >= rules_profile.time_limit_seconds:
				_set_state(RaceState.TIMEOUT)


func try_finish(body: Node3D) -> void:
	if _state != RaceState.RUNNING or body != runner:
		return
	_set_state(RaceState.FINISHED)
	race_finished.emit(_elapsed_seconds)


func toggle_pause() -> void:
	if _state != RaceState.COUNTDOWN and _state != RaceState.RUNNING:
		return
	_is_paused = not _is_paused
	get_tree().paused = _is_paused
	pause_changed.emit(_is_paused)


func is_paused() -> bool:
	return _is_paused


func is_running() -> bool:
	return _state == RaceState.RUNNING and not _is_paused


func is_terminal() -> bool:
	return _state == RaceState.FINISHED or _state == RaceState.TIMEOUT


func get_elapsed_seconds() -> float:
	return _elapsed_seconds


func get_status_text() -> String:
	if _is_paused:
		return "PAUSED"
	var status_text := "READY"
	match _state:
		RaceState.COUNTDOWN:
			status_text = "STARTS IN %d" % int(ceil(_countdown_remaining))
		RaceState.RUNNING:
			status_text = "GO!"
		RaceState.FINISHED:
			status_text = "FINISHED"
		RaceState.TIMEOUT:
			status_text = "TIME UP"
	return status_text


func _set_state(next_state: RaceState) -> void:
	if _state == next_state:
		return
	_state = next_state
	race_state_changed.emit(int(_state), get_status_text())


func _exit_tree() -> void:
	if _is_paused and get_tree() != null:
		get_tree().paused = false
