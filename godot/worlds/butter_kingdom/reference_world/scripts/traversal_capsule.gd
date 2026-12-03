extends CharacterBody3D
## Temporary environment-review controller; no character assets or combat.
@onready var controls = $CharacterInput
@onready var yaw: Node3D = $CameraYaw
@onready var pitch: Node3D = $CameraYaw/CameraPitch
@onready var camera: Camera3D = $CameraYaw/CameraPitch/SpringArm3D/Camera3D
var mouse_sensitivity := 0.003
var jump_phase := "ground"
var queued_jump := false
var ready_for_play := true
var checkpoint := Vector3(0,0.3,0)
var completed := false

func _ready() -> void:
	$CameraYaw/CameraPitch/SpringArm3D.add_excluded_object(get_rid())

func _physics_process(delta: float) -> void:
	if controls.consume("reset"):
		global_position = checkpoint
		velocity = Vector3.ZERO
	var stick: Vector2 = controls.move_vector()
	var forward := -camera.global_basis.z
	var right := camera.global_basis.x
	forward.y = 0; right.y = 0
	forward = forward.normalized(); right = right.normalized()
	var direction: Vector3 = (right*stick.x-forward*stick.y).limit_length(1.0)
	var speed := 4.0 if controls.running() else 2.4
	velocity.x = move_toward(velocity.x, direction.x*speed, 14.0*delta)
	velocity.z = move_toward(velocity.z, direction.z*speed, 14.0*delta)
	if controls.consume("jump") and is_on_floor(): velocity.y = 5.4
	velocity.y -= 15.0*delta
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw.rotate_y(-event.relative.x * 0.003)
		pitch.rotation.x = clampf(pitch.rotation.x-event.relative.y*0.003,deg_to_rad(-65),deg_to_rad(35))
	elif event is InputEventKey and event.pressed and event.physical_keycode == KEY_TAB:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
