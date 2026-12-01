extends Node3D
## Development-only review scene. Hold right mouse and drag to orbit.

@onready var toast = $PlayableToast
@onready var camera: Camera3D = $Camera3D
@onready var label: Label = $CanvasLayer/Status
var yaw := PI
var pitch := 0.38
var distance := 4.7
var orbiting := false

func _ready() -> void:
	_update_camera()

func _process(_delta: float) -> void:
	_update_camera()
	label.text = "SUPER TOAST — DEFECTIVE EXPERIMENTAL MOTION / DO NOT USE\nWASD move · Shift run · Space jump · LMB attack · E interact · R reset\nRight-drag orbit · 1 walk  2 run  3 jump start  4 air  5 land  6 attack · N neutral · I resume\nState: %s | Clip: %s\n%s" % [toast.gameplay_state, toast.animation.current_clip, toast.status_message]

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		orbiting = event.pressed
	elif event is InputEventMouseMotion and orbiting:
		yaw -= event.relative.x * 0.008
		pitch = clampf(pitch + event.relative.y * 0.006, 0.1, 1.1)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1: toast.preview_clip("walk")
			KEY_2: toast.preview_clip("run")
			KEY_3: toast.preview_clip("jump_start")
			KEY_4: toast.preview_clip("jump_loop")
			KEY_5: toast.preview_clip("landing")
			KEY_6: toast.preview_clip("basic_attack")
			KEY_N: toast.preview_neutral()
			KEY_I: toast.resume_gameplay()

func _update_camera() -> void:
	var target: Vector3 = toast.global_position + Vector3(0.0, 0.85, 0.0)
	var horizontal := cos(pitch) * distance
	camera.global_position = target + Vector3(sin(yaw) * horizontal, sin(pitch) * distance, cos(yaw) * horizontal)
	camera.look_at(target, Vector3.UP)
