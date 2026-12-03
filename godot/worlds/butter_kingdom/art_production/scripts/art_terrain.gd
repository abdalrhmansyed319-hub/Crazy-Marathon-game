extends "res://worlds/butter_kingdom/level_01_butter_meadows/scripts/terrain.gd"
const PALETTE = preload("res://worlds/butter_kingdom/art_production/scripts/palette.gd")

func height_at(x: float, z: float) -> float:
	# Keep walkable slopes while providing actual modeled terrain relief.
	return 0.12*sin(x*0.42+seed_phase)*cos(z*0.35-seed_phase) + 0.055*sin(z*0.70+x*0.32)

func _ready() -> void:
	super._ready()
	var visual: MeshInstance3D = get_node("ButterStrataMesh")
	var tangent_mesh := ArrayMesh.new()
	for surface in range(visual.mesh.get_surface_count()):
		var builder := SurfaceTool.new()
		builder.create_from(visual.mesh, surface)
		builder.generate_tangents()
		builder.commit(tangent_mesh)
	visual.mesh = tangent_mesh
	visual.set_surface_override_material(0, PALETTE.get_material("fresh_butter"))
	visual.set_surface_override_material(1, PALETTE.get_material("aged_butter"))
