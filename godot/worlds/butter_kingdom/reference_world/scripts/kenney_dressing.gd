extends Node3D
## Hand-placed edge dressing. Each source mesh is shared via MultiMesh; no blocking collision.
const BASE := "res://assets/external/kenney/"
const ITEMS := [
	["nature-kit/flower_yellowA.glb", [[-3.5,-2.5,2.0],[-4.2,-4.4,2.5],[3.8,-5.8,2.1],[-3.7,-27.4,2.3]]],
	["nature-kit/flower_yellowB.glb", [[-3.0,-4.4,2.2],[4.2,-2.5,2.2],[-3.7,-13.0,2.4],[4.0,-27.5,2.1]]],
	["nature-kit/flower_purpleA.glb", [[-4.0,-3.0,1.8],[3.5,-14,1.9],[-3.5,-28.2,2.0]]],
	["nature-kit/mushroom_tanGroup.glb", [[-3.9,-6.0,1.7],[4.4,-12.5,1.5],[-4.0,-29,1.6]]],
	["nature-kit/plant_bushDetailed.glb", [[4.4,-3.5,1.1],[-4.2,-12.5,1.1],[4.3,-29.5,1.2]]],
	["nature-kit/grass_leafsLarge.glb", [[-3.5,-1.5,1.4],[3.7,-6,1.4],[-3.8,-16,1.5],[4,-25.5,1.4]]],
	["nature-kit/rock_largeB.glb", [[-4.5,-1.5,0.9],[4.2,-17.5,0.8],[-4.4,-30,0.9]]],
	["nature-kit/tree_oak_fall.glb", [[-10.0,-3.8,1.7],[10.9,-17.0,1.4]]],
	["fantasy-town-kit/prepared/lantern.glb", [[4.5,-7.0,1.0],[4.6,-13.0,1.0],[4.7,-25.0,1.0]]],
	["fantasy-town-kit/prepared/cart.glb", [[10.1,-16.0,1.1]]],
	["fantasy-town-kit/prepared/fence-broken.glb", [[-4.2,-4.5,1.4],[4.2,-28.0,1.4]]]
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
