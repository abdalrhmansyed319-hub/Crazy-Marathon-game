extends Node3D
## Candidate large-scale assets, shared via MultiMesh, with no blocking collision.
const BASE := "res://assets/external/"
# Low-poly foreground trees and one 1K PBR boulder; non-colliding edge dressing.
const ITEMS := [
 ["kaykit-forest/prepared/Tree_1_C_Color1.glb", [[-11.0,-3.5,1.15], [11.0,-13.0,1.05]]],
 ["kaykit-forest/prepared/Tree_2_D_Color1.glb", [[-11.0,-14.0,1.1], [11.0,-18.5,1.0]]],
 ["kaykit-forest/prepared/Tree_3_C_Color1.glb", [[-7.6,-18.0,1.2], [7.5,-19.0,1.1]]],
 ["polyhaven-boulder-01/prepared/boulder_01.glb", [[-11.5,-9.0,1.8]]]
]
var integration_report: Dictionary = {}
var batch_count := 0
var placed_count := 0

func _ready() -> void:
	# Physics-backed grounding is deferred until terrain bodies have registered.
	await get_tree().physics_frame
	for item in ITEMS:
		var packed = load(BASE + item[0]) as PackedScene
		if packed == null:
			push_error("External asset unavailable: " + str(item[0]))
			continue
		var sample := packed.instantiate() as Node3D
		add_child(sample)
		var meshes: Array = []
		_gather(sample, Transform3D.IDENTITY, meshes)
		var placements: Array[Transform3D] = []
		for i in range(item[1].size()):
			var row: Array = item[1][i]
			var x: float = row[0]; var z: float = row[1]; var size: float = row[2]
			var query := PhysicsRayQueryParameters3D.create(Vector3(x,4,z),Vector3(x,-1.0,z),1)
			var hit := get_world_3d().direct_space_state.intersect_ray(query)
			if hit.is_empty(): continue
			var origin: Vector3 = hit.position
			var basis := Basis(Vector3.UP,float(i)*1.91).scaled(Vector3.ONE*size)
			placements.append(Transform3D(basis,origin))
			placed_count += 1
		var textured_surfaces := 0
		for entry in meshes:
			var mesh: Mesh = entry[0]
			for surface in range(mesh.get_surface_count()):
				var material = mesh.surface_get_material(surface)
				if material is BaseMaterial3D and material.albedo_texture != null: textured_surfaces += 1
		integration_report[item[0]] = {"placements": placements.size(), "mesh_parts": meshes.size(), "textured_surfaces": textured_surfaces}
		for entry in meshes:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = entry[0]
			mm.instance_count = placements.size()
			for i in range(placements.size()): mm.set_instance_transform(i, placements[i] * entry[1])
			var batch := MultiMeshInstance3D.new()
			batch.multimesh = mm
			batch.name = "DressingBatch"
			add_child(batch)
			batch_count += 1
		sample.queue_free()

func _gather(node: Node3D, parent_transform: Transform3D, result: Array) -> void:
	var local := parent_transform * node.transform
	if node is MeshInstance3D and node.mesh != null: result.append([node.mesh,local])
	for child in node.get_children():
		if child is Node3D: _gather(child,local,result)
