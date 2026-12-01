extends Node
## Desktop and future mobile UI feed the same controller interface.
## Virtual joystick calls set_mobile_move(Vector2), buttons call request_*().

var mobile_move := Vector2.ZERO
var mobile_running := false
var desktop_enabled := true
var _jump := false
var _attack := false
var _interact := false
var _reset := false

func set_mobile_move(value: Vector2) -> void:
	mobile_move = value.limit_length(1.0)

func set_mobile_run(value: bool) -> void:
	mobile_running = value

func request_jump() -> void:
	_jump = true

func request_attack() -> void:
	_attack = true

func request_interact() -> void:
	_interact = true

func request_reset() -> void:
	_reset = true

func move_vector() -> Vector2:
	var desktop := Vector2.ZERO
	if desktop_enabled:
		desktop.x = float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
		desktop.y = float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	return (desktop + mobile_move).limit_length(1.0)

func running() -> bool:
	return mobile_running or (desktop_enabled and Input.is_physical_key_pressed(KEY_SHIFT))

func consume(action: String) -> bool:
	match action:
		"jump":
			var result := _jump
			_jump = false
			return result
		"attack":
			var result := _attack
			_attack = false
			return result
		"interact":
			var result := _interact
			_interact = false
			return result
		"reset":
			var result := _reset
			_reset = false
			return result
	return false

func clear() -> void:
	mobile_move = Vector2.ZERO
	mobile_running = false
	_jump = false
	_attack = false
	_interact = false
	_reset = false

func _unhandled_input(event: InputEvent) -> void:
	if not desktop_enabled:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_SPACE: request_jump()
			KEY_E: request_interact()
			KEY_R: request_reset()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		request_attack()
