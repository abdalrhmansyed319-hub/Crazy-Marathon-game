extends Node3D
## Reusable procedural landmark assembly; visuals only. Gameplay collisions remain explicit.
@export_enum("GreatTree", "Creamfall", "OldChurn", "Cottage", "ButterFlower", "Mushroom", "Bridge", "Ruins", "Pipe", "Crystal", "Fence") var kind := "GreatTree"
const WOOD = preload("res://worlds/butter_kingdom/level_01_butter_meadows/textures/wood.png")
const STONE = preload("res://worlds/butter_kingdom/level_01_butter_meadows/textures/stone.png")
var butter: StandardMaterial3D
var cream: StandardMaterial3D
var wood: StandardMaterial3D
var leaf: StandardMaterial3D
var stone: StandardMaterial3D
var teal: StandardMaterial3D
var metal: StandardMaterial3D
var crank: Node3D
var operating := false

func _ready() -> void:
	butter = _material(Color("f1c965"), 0.68)
	cream = _material(Color("fff0cd"), 0.3)
	wood = _material(Color.WHITE, 0.88, WOOD)
	leaf = _material(Color("c8a54d"), 0.88)
	stone = _material(Color.WHITE, 0.9, STONE)
	teal = _material(Color("69a69a"), 0.68)
	metal = _material(Color("bb9051"), 0.42)
	metal.metallic = 0.48
	match kind:
		"GreatTree": _great_tree()
		"Creamfall": _creamfall()
		"OldChurn": _churn()
		"Cottage": _cottage()
		"ButterFlower": _flower()
		"Mushroom": _mushroom()
		"Bridge": _bridge()
		"Ruins": _ruins()
		"Pipe": _pipe()
		"Crystal": _crystal()
		"Fence": _fence()

func _material(color: Color, roughness: float, texture: Texture2D = null) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = roughness
	result.albedo_texture = texture
	return result

func _part(mesh: Mesh, at: Vector3, material: Material, scale_by: Vector3 = Vector3.ONE, rotation_by: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.material_override = material
	inst.position = at
	inst.scale = scale_by
	inst.rotation = rotation_by
	add_child(inst)
	return inst

func _sphere(at: Vector3, scale_by: Vector3, material: Material) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 20
	mesh.rings = 10
	_part(mesh, at, material, scale_by)

func _box(at: Vector3, size: Vector3, material: Material, rotation_by: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _part(mesh, at, material, Vector3.ONE, rotation_by)

func _cylinder(at: Vector3, radius: float, height: float, material: Material, rotation_by: Vector3 = Vector3.ZERO, top: float = -1.0) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top < 0 else top
	mesh.height = height
	mesh.radial_segments = 20
	return _part(mesh, at, material, Vector3.ONE, rotation_by)

func _tube(height: float, radius: float, material: Material) -> void:
	# Curved, tapered and twisted rings give the tree/churn prop non-primitive silhouettes.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 18
	var segments := 16
	for i in range(rings):
		for j in range(segments):
			var a := _tube_point(i,j,height,radius,rings,segments)
			var b := _tube_point(i,j+1,height,radius,rings,segments)
			var c := _tube_point(i+1,j,height,radius,rings,segments)
			var d := _tube_point(i+1,j+1,height,radius,rings,segments)
			for p in [a,b,c,b,d,c]:
				st.set_uv(Vector2(atan2(p.z,p.x) / TAU + 0.5,p.y / 3.0))
				st.add_vertex(p)
	st.generate_normals()
	st.set_material(material)
	var node := MeshInstance3D.new()
	node.mesh = st.commit()
	add_child(node)

func _tube_point(i: int, j: int, height: float, radius: float, rings: int, segments: int) -> Vector3:
	var t := float(i)/rings
	var angle := TAU*float(j)/segments
	var r := radius*(1.0-0.46*t)*(1.0+0.10*sin(angle*3.0+t*7.0))
	return Vector3(sin(t*4.0)*radius*0.32 + cos(angle)*r, t*height, cos(t*3.2)*radius*0.18+sin(angle)*r)

func _great_tree() -> void:
	_tube(7.5, 1.25, wood)
	for i in range(10):
		var angle := TAU*i/10.0
		_sphere(Vector3(cos(angle)*2.2,7.6 + 0.4*sin(angle*3.0),sin(angle)*1.7), Vector3(1.9,1.3,1.55), butter if i%2 == 0 else leaf)
	_sphere(Vector3(0,8.5,0), Vector3(2.5,1.7,2.15), cream)
	for i in range(8):
		var angle := TAU*i/8.0
		_sphere(Vector3(cos(angle)*1.15, 0.28, sin(angle)*1.1), Vector3(1.4,0.35,0.28), wood)

func _creamfall() -> void:
	# Tiered shelf and milky ribbons, visible from the playable route.
	for i in range(4):
		_sphere(Vector3(0, 0.7+i*1.2, -0.4), Vector3(3.0-i*0.25,1.2,1.6), butter)
	for i in range(7):
		var x := (i-3)*0.48
		_sphere(Vector3(x,2.4,-1.95+0.1*sin(i)), Vector3(0.28,2.3,0.16), cream)
	_sphere(Vector3(0,0.12,-2.0), Vector3(4.0,0.13,2.6), cream)
	for i in range(8):
		var angle := TAU*i/8.0
		_sphere(Vector3(cos(angle)*2.8,0.26,-2+sin(angle)*1.4), Vector3(0.55,0.28,0.42), cream)

func _churn() -> void:
	_cylinder(Vector3(0,2.5,0),2.1,5.0,wood,Vector3.ZERO,1.8)
	for y in [0.55, 2.3, 4.35]:
		_cylinder(Vector3(0,y,0),2.16,0.22,metal)
	_cylinder(Vector3(0,5.1,0),2.05,0.28,cream)
	_cylinder(Vector3(0,5.9,0),0.25,1.6,wood)
	crank = Node3D.new()
	crank.position = Vector3(0,6.6,0)
	add_child(crank)
	var handle_mesh := BoxMesh.new()
	handle_mesh.size = Vector3(2.3,0.25,0.25)
	handle_mesh.material = wood
	var handle := MeshInstance3D.new()
	handle.mesh = handle_mesh
	handle.position.x = 1.1
	crank.add_child(handle)
	var end_mesh := CylinderMesh.new()
	end_mesh.top_radius = 0.18
	end_mesh.bottom_radius = 0.18
	end_mesh.height = 1.0
	end_mesh.material = metal
	var end := MeshInstance3D.new()
	end.mesh = end_mesh
	end.position = Vector3(2.2,-0.5,0)
	crank.add_child(end)
	# Gear-like spokes tell the player this machine can be operated.
	for i in range(8):
		var a := TAU*i/8.0
		_box(Vector3(0.8*cos(a),1.3,2.2+0.8*sin(a)),Vector3(0.18,0.18,1.65),teal,Vector3(0,a,0))

func _cottage() -> void:
	_box(Vector3(0,1,0),Vector3(2.8,2,2.3),stone)
	for side in [-1.0,1.0]:
		_box(Vector3(side*0.7,2.2,0),Vector3(1.8,0.18,2.8),wood,Vector3(0,0,side*-0.45))
	_box(Vector3(0,0.7,1.17),Vector3(0.65,1.4,0.1),wood)
	_sphere(Vector3(-0.85,1.3,1.18),Vector3(0.28,0.28,0.05),teal)
	_cylinder(Vector3(0.8,2.9,-0.5),0.22,1.0,stone)

func _flower() -> void:
	_tube(1.3,0.09,wood)
	for i in range(6):
		var angle := TAU*i/6.0
		_sphere(Vector3(cos(angle)*0.42,1.5+sin(angle)*0.42,0),Vector3(0.34,0.22,0.11),cream)
	_sphere(Vector3(0,1.5,0.1),Vector3(0.21,0.21,0.16),butter)

func _mushroom() -> void:
	_cylinder(Vector3(0,0.5,0),0.23,1,cream,Vector3.ZERO,0.3)
	_sphere(Vector3(0,1,0),Vector3(0.8,0.33,0.8),butter)
	for i in range(5):
		var angle := TAU*i/5.0
		_sphere(Vector3(cos(angle)*0.42,1.24,sin(angle)*0.42),Vector3(0.13,0.05,0.13),cream)

func _bridge() -> void:
	for i in range(9): _box(Vector3(0,0,float(i)*0.36-1.45),Vector3(2.8,0.15,0.30),wood)
	for x in [-1.25,1.25]:
		for z in [-1.3,1.3]: _cylinder(Vector3(x,0.45,z),0.08,0.9,wood)
		_box(Vector3(x,0.8,0),Vector3(0.1,0.1,3),wood)

func _ruins() -> void:
	for x in [-1.3,1.3]:
		_box(Vector3(x,1.2,0),Vector3(0.5,2.4,0.65),stone)
		_box(Vector3(x,2.5,0),Vector3(0.7,0.2,0.8),cream)
	_box(Vector3(0,2.65,0),Vector3(3.3,0.3,0.8),stone)
	_box(Vector3(-1.3,0.4,0.37),Vector3(0.52,0.1,0.09),metal)
	_box(Vector3(1.3,0.4,0.37),Vector3(0.52,0.1,0.09),metal)

func _pipe() -> void:
	_cylinder(Vector3(0,0.6,0),0.30,3.0,teal,Vector3(0,0,PI/2))
	for x in [-1.3,1.3]:
		_cylinder(Vector3(x,0.6,0),0.38,0.15,metal,Vector3(0,0,PI/2))
		_cylinder(Vector3(x,0.3,0),0.12,0.6,wood)

func _crystal() -> void:
	for i in range(4):
		var a := TAU*i/4.0
		var spike := CylinderMesh.new()
		spike.bottom_radius = 0.22
		spike.top_radius = 0.0
		spike.height = 1.1 + i*0.18
		spike.radial_segments = 6
		_part(spike,Vector3(cos(a)*0.3,spike.height*0.5,sin(a)*0.3),cream,Vector3.ONE,Vector3(sin(a)*0.15,0,cos(a)*0.15))

func _fence() -> void:
	for x in [-1.1,1.1]:
		_cylinder(Vector3(x,0.6,0),0.12,1.2,wood)
		_sphere(Vector3(x,1.25,0),Vector3(0.14,0.14,0.14),cream)
	for y in [0.42,0.85]:
		_box(Vector3(0,y,0),Vector3(2.4,0.12,0.14),wood)

func _process(delta: float) -> void:
	if operating and crank != null:
		crank.rotate_y(delta * 0.7)
