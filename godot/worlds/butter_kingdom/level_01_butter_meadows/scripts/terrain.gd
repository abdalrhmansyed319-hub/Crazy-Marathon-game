extends StaticBody3D
## Reusable tessellated plateau: a gently undulating traversable crown and stratified cliff skirt.
@export var extent := Vector2(12, 12)
@export var depth := 3.0
@export var seed_phase := 0.0
@export var subdivisions := 16
const BUTTER = preload("res://worlds/butter_kingdom/level_01_butter_meadows/textures/butter.png")

func height_at(x: float, z: float) -> float:
	return 0.055 * sin(x * 0.55 + seed_phase) * cos(z * 0.43 - seed_phase) + 0.035 * sin(z * 0.32 + x * 0.21)

func _ready() -> void:
	var top := SurfaceTool.new()
	top.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := maxi(4, subdivisions)
	for z in range(count):
		for x in range(count):
			var x0 := -extent.x * 0.5 + extent.x * x / count
			var x1 := -extent.x * 0.5 + extent.x * (x + 1) / count
			var z0 := -extent.y * 0.5 + extent.y * z / count
			var z1 := -extent.y * 0.5 + extent.y * (z + 1) / count
			var a := Vector3(x0, height_at(x0,z0), z0)
			var b := Vector3(x1, height_at(x1,z0), z0)
			var c := Vector3(x0, height_at(x0,z1), z1)
			var d := Vector3(x1, height_at(x1,z1), z1)
			_vertex(top,a); _vertex(top,b); _vertex(top,c)
			_vertex(top,b); _vertex(top,d); _vertex(top,c)
	top.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = BUTTER
	mat.albedo_color = Color(1.0, 0.96, 0.82)
	mat.roughness = 0.85
	mat.uv1_scale = Vector3(1.8, 1.8, 1)
	top.set_material(mat)
	var mesh := top.commit()
	var side := SurfaceTool.new()
	side.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Four cliff faces taper outward in subtly irregular layers.
	for edge in range(4):
		for i in range(count):
			var p0 := _edge(edge, float(i)/count)
			var p1 := _edge(edge, float(i+1)/count)
			for layer in range(3):
				var h0 := float(layer) / 3.0
				var h1 := float(layer+1) / 3.0
				var a := _cliff_point(p0,h0,edge)
				var b := _cliff_point(p1,h0,edge)
				var c := _cliff_point(p0,h1,edge)
				var d := _cliff_point(p1,h1,edge)
				_side_vertex(side,a,h0); _side_vertex(side,b,h0); _side_vertex(side,c,h1)
				_side_vertex(side,b,h0); _side_vertex(side,d,h1); _side_vertex(side,c,h1)
	side.generate_normals()
	var strata := StandardMaterial3D.new()
	strata.albedo_texture = BUTTER
	strata.vertex_color_use_as_albedo = true
	strata.roughness = 0.92
	strata.cull_mode = BaseMaterial3D.CULL_DISABLED
	side.set_material(strata)
	mesh = side.commit(mesh)
	var visual := MeshInstance3D.new()
	visual.name = "ButterStrataMesh"
	visual.mesh = mesh
	add_child(visual)
	var collision := CollisionShape3D.new()
	collision.shape = mesh.create_trimesh_shape()
	add_child(collision)

func _vertex(st: SurfaceTool, p: Vector3) -> void:
	st.set_uv(Vector2(p.x / 4.0, p.z / 4.0))
	st.add_vertex(p)

func _side_vertex(st: SurfaceTool, p: Vector3, height_fraction: float) -> void:
	var shade := 1.0 - height_fraction * 0.18 + 0.035 * sin(height_fraction * 30.0)
	st.set_color(Color(shade, shade * 0.94, shade * 0.8))
	st.set_uv(Vector2((p.x+p.z)/4.0, p.y/2.0))
	st.add_vertex(p)

func _edge(which: int, t: float) -> Vector3:
	match which:
		0: return Vector3(lerpf(-extent.x/2,extent.x/2,t), 0, -extent.y/2)
		1: return Vector3(extent.x/2, 0, lerpf(-extent.y/2,extent.y/2,t))
		2: return Vector3(lerpf(extent.x/2,-extent.x/2,t), 0, extent.y/2)
		_: return Vector3(-extent.x/2, 0, lerpf(extent.y/2,-extent.y/2,t))

func _cliff_point(p: Vector3, fraction: float, edge: int) -> Vector3:
	var outward: Vector3 = [Vector3.FORWARD, Vector3.RIGHT, Vector3.BACK, Vector3.LEFT][edge]
	var bulge := fraction * (0.22 + 0.05*sin((p.x+p.z)*1.3 + fraction*5.0 + seed_phase))
	return p + outward*bulge + Vector3.UP*(height_at(p.x,p.z)*(1.0-fraction)-depth*fraction)
