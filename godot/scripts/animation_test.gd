extends Node3D

@onready var camera: Camera3D = $Camera3D
@onready var toast = $ToastCharacter
@onready var status: Label = $CanvasLayer/Status
var camera_index := 0
var angles := [0.0, PI / 2.0, PI, -PI / 2.0]

func _ready() -> void:
	_update_camera()

func _process(_delta: float) -> void:
	status.text = "SUPER TOAST — DIAGNOSTIC IDLE (NOT APPROVED)\nI: idle   N: neutral   1–4: camera angle\n" + toast.inspection_status

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_4:
			camera_index = event.keycode - KEY_1
			_update_camera()
		elif event.keycode == KEY_I:
			toast.show_idle()
		elif event.keycode == KEY_N:
			toast.show_neutral()

func _update_camera() -> void:
	var angle: float = angles[camera_index]
	camera.position = Vector3(sin(angle) * 3.8, 2.05, cos(angle) * 3.8)
	camera.look_at(Vector3(0, 0.85, 0), Vector3.UP)
