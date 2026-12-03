extends AnimatableBody3D
## Reusable physics-synchronized platform. Offset zero makes a stationary platform.
@export var size := Vector3(3.0, 0.4, 3.0)
@export var tint := Color("f4d475")
@export var travel := Vector3.ZERO
@export var period := 4.0
var origin: Vector3
var elapsed := 0.0

func _ready() -> void:
	origin = position
	sync_to_physics = true
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.86
	mesh.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	add_child(instance)
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	add_child(collision)

func _physics_process(delta: float) -> void:
	if travel == Vector3.ZERO or period <= 0.0: return
	elapsed += delta
	position = origin + travel * (0.5 - 0.5 * cos(TAU * elapsed / period))
