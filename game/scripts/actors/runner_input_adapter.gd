class_name RunnerInputAdapter
extends Node

@export var runner: RunnerMotor
@export var camera_rig: ThirdPersonCameraRig
@export var race_session: RaceSession

var _intent: CharacterIntent = CharacterIntent.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if runner == null or camera_rig == null or race_session == null:
		push_error(
			"RunnerInputAdapter requires RunnerMotor, camera rig, and RaceSession references"
		)
		set_process(false)
		return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(_delta: float) -> void:
	if runner == null or camera_rig == null or race_session == null:
		return
	var allow_race_input := race_session.is_running()
	_intent.movement = (
		Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		if allow_race_input
		else Vector2.ZERO
	)
	_intent.sprint_requested = allow_race_input and Input.is_action_pressed("sprint")
	_intent.jump_pressed = allow_race_input and Input.is_action_just_pressed("jump")
	_intent.slide_pressed = allow_race_input and Input.is_action_just_pressed("slide")
	_intent.shove_pressed = allow_race_input and Input.is_action_just_pressed("shove")
	_intent.interact_pressed = allow_race_input and Input.is_action_just_pressed("interact")
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()
		return
	if Input.is_action_just_pressed("pause"):
		if race_session.is_terminal():
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			race_session.toggle_pause()
			Input.mouse_mode = (
				Input.MOUSE_MODE_VISIBLE if race_session.is_paused() else Input.MOUSE_MODE_CAPTURED
			)
	if race_session.is_paused() or not race_session.is_running():
		_intent.movement = Vector2.ZERO
		_intent.sprint_requested = false
		_intent.clear_edge_actions()
	if race_session.is_paused():
		camera_rig.set_look_intent(Vector2.ZERO)
	else:
		camera_rig.set_look_intent(
			Input.get_vector("look_left", "look_right", "look_up", "look_down")
		)
	runner.set_intent(_intent)


func _unhandled_input(event: InputEvent) -> void:
	if camera_rig == null:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_rig.add_mouse_delta((event as InputEventMouseMotion).relative)
	elif event is InputEventMouseButton and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
