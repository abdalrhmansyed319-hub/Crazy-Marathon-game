extends Node3D
## Fixed-camera animation comparison, not a gameplay scene.
@onready var toast = $PlayableToast
@onready var camera: Camera3D = $Camera3D
@onready var label: Label = $CanvasLayer/Status

func _ready() -> void:
	camera.position = Vector3(0, 1.35, 4.5)
	camera.look_at(Vector3(0, 0.85, 0), Vector3.UP)
	# Allow the imported character to initialize before entering preview mode.
	await get_tree().process_frame
	toast.inputs.desktop_enabled = false
	toast.preview_neutral()

func _process(_delta: float) -> void:
	label.text = "ANIMATION REVIEW — DEFECTIVE EXPERIMENT / DO NOT USE\nN neutral · I approved idle · 1 walk · 2 run · 3 jump start · 4 jump loop · 5 landing · 6 attack\nPress a key again to replay one-shots. Fixed camera and lighting; inspect in a graphical Godot build.\nClip: %s" % toast.animation.current_clip

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_N: toast.preview_neutral()
			KEY_I: toast.preview_clip("idle_prototype")
			KEY_1: toast.preview_clip("walk")
			KEY_2: toast.preview_clip("run")
			KEY_3: toast.preview_clip("jump_start")
			KEY_4: toast.preview_clip("jump_loop")
			KEY_5: toast.preview_clip("landing")
			KEY_6: toast.preview_clip("basic_attack")
