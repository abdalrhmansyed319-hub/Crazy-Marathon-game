extends "res://worlds/butter_kingdom/level_01_butter_meadows/scripts/terrain.gd"
## Art-only terrain: one continuous warped grid and a matching terraced cliff skirt.
## The center of each shore remains in place for existing bridge collision and AI.
const PALETTE = preload("res://worlds/butter_kingdom/art_production/scripts/palette.gd")

func height_at(x: float, z: float) -> float:
	return 0.14*sin(x*0.42+seed_phase)*cos(z*0.35-seed_phase) + 0.055*sin(z*0.70+x*0.32)

func _ground_point(u: float, v: float) -> Vector3:
	var au := absf(u)
	var av := absf(v)
	# Rounded corners and irregular sides, with the center approach untouched.
	var rounded_x := 1.0 - 0.19*pow(av, 4.0)*pow(au, 2.0)
	var rounded_z := 1.0 - 0.17*pow(au, 4.0)*pow(av, 2.0)
	var side_wave := 0.045*sin(v*5.3+seed_phase)*pow(au, 3.0)
	var shore_wave := 0.025*sin(u*7.0+seed_phase)*pow(av, 4.0)*au
	var x := extent.x * 0.5 * (u*rounded_x + side_wave)
	var z := extent.y * 0.5 * (v*rounded_z + shore_wave)
	var shoulder := 0.16*pow(maxf(0.0,au-0.5),2.0) + 0.08*pow(maxf(0.0,av-0.6),2.0)
	return Vector3(x, height_at(x,z)+shoulder, z)

func _perimeter(edge: int, t: float) -> Vector3:
	match edge:
		0: return _ground_point(lerpf(-1,1,t),-1)
		1: return _ground_point(1,lerpf(-1,1,t))
		2: return _ground_point(lerpf(1,-1,t),1)
		_: return _ground_point(-1,lerpf(1,-1,t))

func _cliff(p: Vector3, fraction: float, _edge_index: int) -> Vector3:
	# A shared radial direction keeps adjacent cliff faces watertight at corners.
	var outward := Vector3(p.x/extent.x,0,p.z/extent.y).normalized()
	# Shelf profiles project outwards below the playable lip; seams coincide exactly at the crown.
	var step := 0.12*sin(fraction*PI*5.0) + 0.10*sin((p.x+p.z)*1.2+seed_phase+fraction*4.0)
	var profile := fraction * (0.32 + step)
	return p + outward*profile + Vector3.DOWN*(depth*fraction)

func _add(st: SurfaceTool, point: Vector3, uv: Vector2) -> void:
	st.set_uv(uv)
	st.add_vertex(point)

func _ready() -> void:
	var count := maxi(20, subdivisions)
	var ground := SurfaceTool.new()
	ground.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(count):
		for x in range(count):
			var u0 := -1.0 + 2.0*float(x)/count
			var u1 := -1.0 + 2.0*float(x+1)/count
			var v0 := -1.0 + 2.0*float(z)/count
			var v1 := -1.0 + 2.0*float(z+1)/count
			var a := _ground_point(u0,v0)
			var b := _ground_point(u1,v0)
			var c := _ground_point(u0,v1)
			var d := _ground_point(u1,v1)
			for p in [a,b,c,b,d,c]: _add(ground,p,Vector2(p.x/4.0,p.z/4.0))
	ground.generate_normals()
	ground.generate_tangents()
	ground.set_material(PALETTE.get_material("fresh_butter"))
	var mesh := ground.commit()
	var cliff := SurfaceTool.new()
	cliff.begin(Mesh.PRIMITIVE_TRIANGLES)
	var layers := 6
	for edge in range(4):
		for i in range(count):
			var p0 := _perimeter(edge,float(i)/count)
			var p1 := _perimeter(edge,float(i+1)/count)
			for layer in range(layers):
				var f0 := float(layer)/layers
				var f1 := float(layer+1)/layers
				var a := _cliff(p0,f0,edge)
				var b := _cliff(p1,f0,edge)
				var c := _cliff(p0,f1,edge)
				var d := _cliff(p1,f1,edge)
				var u0 := (p0.x if edge%2 == 0 else p0.z)/4.0
				var u1 := (p1.x if edge%2 == 0 else p1.z)/4.0
				_add(cliff,a,Vector2(u0,f0*depth/3.0)); _add(cliff,b,Vector2(u1,f0*depth/3.0)); _add(cliff,c,Vector2(u0,f1*depth/3.0))
				_add(cliff,b,Vector2(u1,f0*depth/3.0)); _add(cliff,d,Vector2(u1,f1*depth/3.0)); _add(cliff,c,Vector2(u0,f1*depth/3.0))
	cliff.generate_normals()
	cliff.generate_tangents()
	cliff.set_material(PALETTE.get_material("aged_butter"))
	mesh = cliff.commit(mesh)
	var visual := MeshInstance3D.new()
	visual.name = "ButterStrataMesh"
	visual.mesh = mesh
	add_child(visual)
	var collision := CollisionShape3D.new()
	collision.shape = mesh.create_trimesh_shape()
	add_child(collision)
