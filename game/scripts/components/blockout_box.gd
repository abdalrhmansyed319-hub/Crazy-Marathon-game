@tool
class_name BlockoutBox
extends StaticBody3D

@export var dimensions: Vector3 = Vector3.ONE:
	set(value):
		dimensions = value
		if is_inside_tree():
			_apply_dimensions()

@export var surface_material: StandardMaterial3D:
	set(value):
		surface_material = value
		if is_inside_tree():
			_apply_material()

@onready var _collision_shape: CollisionShape3D = %CollisionShape3D
@onready var _mesh_instance: MeshInstance3D = %MeshInstance3D


func _ready() -> void:
	_apply_dimensions()
	_apply_material()


func _apply_dimensions() -> void:
	if not is_instance_valid(_collision_shape) or not is_instance_valid(_mesh_instance):
		return
	if dimensions.x <= 0.0 or dimensions.y <= 0.0 or dimensions.z <= 0.0:
		push_error("BlockoutBox dimensions must be positive")
		return
	var box_shape := _collision_shape.shape as BoxShape3D
	var box_mesh := _mesh_instance.mesh as BoxMesh
	if box_shape == null or box_mesh == null:
		push_error("BlockoutBox requires BoxShape3D and BoxMesh children")
		return
	box_shape.size = dimensions
	box_mesh.size = dimensions


func _apply_material() -> void:
	if is_instance_valid(_mesh_instance):
		_mesh_instance.material_override = surface_material
