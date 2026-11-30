class_name RaceHUD
extends CanvasLayer

@export var race_session: RaceSession

var _refresh_remaining: float = 0.0

@onready var _status_label: Label = %StatusLabel
@onready var _timer_label: Label = %TimerLabel
@onready var _message_label: Label = %MessageLabel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if race_session == null:
		push_error("RaceHUD requires an explicit RaceSession reference")
		set_process(false)
		return
	race_session.race_state_changed.connect(_on_race_state_changed)
	race_session.race_finished.connect(_on_race_finished)
	race_session.pause_changed.connect(_on_pause_changed)
	_status_label.text = race_session.get_status_text()
	_update_timer()


func _process(delta: float) -> void:
	_refresh_remaining -= delta
	if _refresh_remaining > 0.0:
		return
	_refresh_remaining = 0.1
	if not race_session.is_terminal():
		_status_label.text = race_session.get_status_text()
	if race_session.is_running():
		_update_timer()


func _on_race_state_changed(_state_id: int, status_text: String) -> void:
	_status_label.text = status_text


func _on_race_finished(elapsed_seconds: float) -> void:
	_status_label.text = "FINISH!"
	_message_label.text = "TIME  " + _format_time(elapsed_seconds)


func _on_pause_changed(is_paused: bool) -> void:
	_status_label.text = "PAUSED" if is_paused else race_session.get_status_text()


func _update_timer() -> void:
	_timer_label.text = _format_time(race_session.get_elapsed_seconds())


func _format_time(seconds: float) -> String:
	var minutes := int(seconds / 60.0)
	var remainder := fmod(seconds, 60.0)
	return "%02d:%05.2f" % [minutes, remainder]
