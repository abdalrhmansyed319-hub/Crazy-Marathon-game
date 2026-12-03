extends SceneTree
## Scene-graph inventory only, not a GPU or device performance benchmark.
var mesh_nodes := 0
var mesh_surfaces := 0
var triangles := 0
var unique_meshes: Dictionary = {}
var batch_count := 0
var batch_instances := 0
var static_sculptures := 0
var static_sculptures_processing := 0
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var level = load("res://worlds/butter_kingdom/reference_world/ButterKingdomEnvironment.tscn").instantiate()
	root.add_child(level)
	for i in range(4): await physics_frame
	_count(level)
	print("REFERENCE_WORLD_INVENTORY mesh_nodes=%d surfaces=%d unique_meshes=%d triangles_excluding_multimeshes=%d multimeshes=%d multimesh_instances=%d static_sculptures=%d static_sculptures_processing=%d" % [mesh_nodes,mesh_surfaces,unique_meshes.size(),triangles,batch_count,batch_instances,static_sculptures,static_sculptures_processing])
	quit(0)
func _count(node: Node) -> void:
	if node.get_script() == load("res://worlds/butter_kingdom/art_production/scripts/sculpture.gd") and node.kind != "Churn":
		static_sculptures += 1
		if node.is_processing(): static_sculptures_processing += 1
	if node is MeshInstance3D and node.mesh != null:
		mesh_nodes += 1
		mesh_surfaces += node.mesh.get_surface_count()
		unique_meshes[node.mesh.get_instance_id()] = true
		for i in range(node.mesh.get_surface_count()):
			var arrays = node.mesh.surface_get_arrays(i)
			var indices = arrays[Mesh.ARRAY_INDEX]
			var vertices = arrays[Mesh.ARRAY_VERTEX]
			triangles += (indices.size() if indices != null and indices.size() > 0 else vertices.size()) / 3
	if node is MultiMeshInstance3D and node.multimesh != null:
		batch_count += 1
		batch_instances += node.multimesh.instance_count
		if node.multimesh.mesh != null: unique_meshes[node.multimesh.mesh.get_instance_id()] = true
	for child in node.get_children(): _count(child)
