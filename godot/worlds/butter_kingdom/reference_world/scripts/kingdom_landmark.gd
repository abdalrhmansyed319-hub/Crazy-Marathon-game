extends "res://worlds/butter_kingdom/art_production/scripts/sculpture.gd"
## Reusable landmark assemblies built with the shared textured SurfaceTool library.
@export_enum("Windmill", "Castle", "VillageHouse", "Tower") var landmark := "Windmill"
var rotor: Node3D

func _ready() -> void:
	match landmark:
		"Windmill": _windmill()
		"Castle": _castle()
		"VillageHouse": _house(Vector3.ZERO,1.0)
		"Tower": _tower(Vector3.ZERO,1.0,4.5)
	_finish()
	set_process(rotor != null)

func _tower(origin: Vector3, radius: float, height: float) -> void:
	_tube("stone",[origin,origin+Vector3.UP*height],[radius,radius*0.82],16)
	_tube("wood",[origin+Vector3.UP*(height-0.15),origin+Vector3.UP*(height+0.08)],[radius*1.05,radius*1.05],16)
	_tube("caramel",[origin+Vector3.UP*(height+0.08),origin+Vector3.UP*(height+radius*1.8)],[radius*1.16,0.03],16)
	for i in range(3):
		var y := height*0.23+float(i)*height*0.22
		_blob("fabric",origin+Vector3(0,y,radius*0.91),Vector3(radius*0.18,radius*0.30,0.07),i)
	_tube("metal",[origin+Vector3.UP*(height+radius*1.8),origin+Vector3.UP*(height+radius*2.1)],[0.04,0.04],6)

func _house(origin: Vector3, size: float) -> void:
	# Arched plaster walls, timber framing, textured individual roof tiles.
	_blob("stone",origin+Vector3(0,size,0),Vector3(1.5,1.2,1.05)*size,0.3)
	for side in [-1.0,1.0]:
		for row in range(6):
			for col in range(8):
				var x := (float(col)-3.5)*0.37*size + (row%2)*0.12*size
				var y := (1.65+row*0.18)*size
				var z: float = side*(1.15-float(row)*0.18)*size
				_leaf("caramel",origin+Vector3(x,y,z+side*0.24*size),origin+Vector3(x,y+0.25*size,z-side*0.12*size),0.21*size)
	for x in [-1.0,1.0]:
		_tube("wood",[origin+Vector3(x*size,0,1.0*size),origin+Vector3(x*size,1.9*size,1.0*size)],[0.08*size,0.08*size],6)
	_tube("wood",[origin+Vector3(-1.1,1.4,1.06)*size,origin+Vector3(1.1,1.4,1.06)*size],[0.08*size,0.08*size],6)
	_blob("wood",origin+Vector3(0,0.55,1.06)*size,Vector3(0.34,0.56,0.1)*size,0)
	for x in [-0.75,0.75]:
		_blob("cream",origin+Vector3(x,1.05,1.06)*size,Vector3(0.20,0.22,0.07)*size,0)
		_tube("wood",[origin+Vector3(x-0.18,1.05,1.15)*size,origin+Vector3(x+0.18,1.05,1.15)*size],[0.025*size,0.025*size],6)
	_tube("stone",[origin+Vector3(0.7,1.9,0)*size,origin+Vector3(0.7,3.0,0)*size],[0.22*size,0.18*size])

func _windmill() -> void:
	_tower(Vector3.ZERO,1.35,6.5)
	_tube("wood",[Vector3(-1.5,1.2,0),Vector3(1.5,1.2,0)],[0.13,0.13],8)
	rotor = Node3D.new()
	rotor.position = Vector3(0,5.25,1.35)
	add_child(rotor)
	# Four timber sails, geometry lives in the rotating local plane.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(4):
		var angle := TAU*float(i)/4.0
		var along := Vector3(cos(angle),sin(angle),0)
		var side := Vector3(-sin(angle),cos(angle),0)
		var a := along*0.55 - side*0.09
		var b := along*3.5 - side*0.35
		var c := along*0.55 + side*0.09
		var d := along*3.5 + side*0.35
		_quad(st,a,b,c,d,Vector2.ZERO,Vector2.ONE)
	st.generate_normals(); st.generate_tangents()
	st.set_material(PALETTE.get_material("wood"))
	var blades := MeshInstance3D.new()
	blades.mesh = st.commit()
	rotor.add_child(blades)
	var hub := SphereMesh.new()
	hub.radius = 0.25; hub.height = 0.5
	hub.material = PALETTE.get_material("metal")
	var node := MeshInstance3D.new(); node.mesh = hub; rotor.add_child(node)

func _castle() -> void:
	# Several independent 3D turrets and a deep central keep; backdrop, not walkable.
	_tower(Vector3(0,0,0),2.2,8.5)
	_tower(Vector3(-4,0,0.8),1.3,6.4)
	_tower(Vector3(4,0,0.8),1.3,6.4)
	_tower(Vector3(-2.5,0,-3.4),1.25,7.4)
	_tower(Vector3(2.5,0,-3.4),1.25,7.4)
	_tube("stone",[Vector3(-4,2.0,0.8),Vector3(4,2.0,0.8)],[1.2,1.2],12)
	for x in [-3.0,-1.5,1.5,3.0]:
		_tube("metal",[Vector3(x,3.1,1.55),Vector3(x,4.2,1.55)],[0.07,0.07],6)
		_leaf("fabric",Vector3(x,4.0,1.55),Vector3(x+0.8,3.7,1.55),0.28)

func _process(delta: float) -> void:
	if rotor != null: rotor.rotate_z(-delta*0.25)
