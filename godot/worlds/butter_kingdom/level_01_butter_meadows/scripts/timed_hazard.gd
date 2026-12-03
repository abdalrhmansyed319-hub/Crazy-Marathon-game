extends Area3D
## A visible timed steam vent: only damages on the bright active phase.
@export var cycle := 3.6
@export var active_for := 0.7
var elapsed := 0.0
var active := false
var struck := false
var plume: MeshInstance3D
var glow: StandardMaterial3D

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var shape := CylinderShape3D.new()
	shape.radius = 0.7
	shape.height = 2.0
	var collider := CollisionShape3D.new()
	collider.position.y = 1.0
	collider.shape = shape
	add_child(collider)
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.34
	cylinder.bottom_radius = 0.55
	cylinder.height = 1.8
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0,0.72,0.23,0.75)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cylinder.material = material
	glow = material
	plume = MeshInstance3D.new()
	plume.position.y = 0.9
	plume.mesh = cylinder
	plume.visible = false
	add_child(plume)
	var base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.bottom_radius = 0.65
	base_mesh.top_radius = 0.55
	base_mesh.height = 0.16
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color("9f7752")
	iron.metallic = 0.35
	base_mesh.material = iron
	base.mesh = base_mesh
	base.position.y = 0.08
	add_child(base)

func _physics_process(delta: float) -> void:
	elapsed = fposmod(elapsed + delta, cycle)
	var now := elapsed >= cycle - active_for
	if now != active:
		active = now
		struck = false
	var warning := elapsed >= cycle - active_for - 0.6
	plume.visible = warning
	glow.albedo_color = Color(1.0, 0.34, 0.08, 0.78) if active else Color(1.0, 0.85, 0.48, 0.30)
	if active and not struck:
		for body in get_overlapping_bodies():
			if body == get_parent().player:
				struck = true
				get_parent()._on_soldier_attack(self, body)
				break
