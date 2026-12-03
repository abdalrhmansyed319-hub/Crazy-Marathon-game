extends Node3D
## Batched authored parametric meshes: each material becomes one draw surface.
@export_enum("Tree", "Cascade", "Churn", "Cottage", "Plants", "Sign", "Debris", "Ridge", "Mushroom", "Barrel", "Bridge") var kind := "Tree"
@export var variant := 0
const PALETTE = preload("res://worlds/butter_kingdom/art_production/scripts/palette.gd")
static var sculpt_cache: Dictionary = {}
var surfaces: Dictionary = {}
var operating := false
var crank: Node3D

func _ready() -> void:
	var cache_key := kind + ":" + str(variant)
	if kind != "Churn" and sculpt_cache.has(cache_key):
		for entry in sculpt_cache[cache_key]:
			var visual := MeshInstance3D.new()
			visual.name = entry[0]
			visual.mesh = entry[1]
			add_child(visual)
		set_process(false)
		return
	match kind:
		"Tree": _tree()
		"Cascade": _cascade()
		"Churn": _churn()
		"Cottage": _cottage()
		"Plants": _plants()
		"Sign": _sign()
		"Debris": _debris()
		"Ridge": _ridge()
		"Mushroom": _mushroom()
		"Barrel": _barrel()
		"Bridge": _bridge()
	_finish()
	if kind != "Churn":
		var entries: Array = []
		for child in get_children():
			if child is MeshInstance3D: entries.append([child.name,child.mesh])
		sculpt_cache[cache_key] = entries
	# Only the churn animates; all static sculpture nodes need no idle callback.
	set_process(kind == "Churn")

func _surface(material: String) -> SurfaceTool:
	if not surfaces.has(material):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		surfaces[material] = st
	return surfaces[material]

func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ua: Vector2, ub: Vector2, uc: Vector2) -> void:
	st.set_uv(ua); st.add_vertex(a)
	st.set_uv(ub); st.add_vertex(b)
	st.set_uv(uc); st.add_vertex(c)

func _quad(st: SurfaceTool, a: Vector3,b: Vector3,c: Vector3,d: Vector3, u0: Vector2, u1: Vector2) -> void:
	_tri(st,a,b,c,u0,Vector2(u1.x,u0.y),Vector2(u0.x,u1.y))
	_tri(st,b,d,c,Vector2(u1.x,u0.y),u1,Vector2(u0.x,u1.y))

func _finish() -> void:
	for key in surfaces:
		var st: SurfaceTool = surfaces[key]
		st.generate_normals()
		st.generate_tangents()
		st.set_material(PALETTE.get_material(key))
		var visual := MeshInstance3D.new()
		visual.name = "Sculpt_" + key
		visual.mesh = st.commit()
		add_child(visual)
	surfaces.clear()

func _tube(material: String, points: Array, radii: Array, segments := 10) -> void:
	var st := _surface(material)
	for i in range(points.size()-1):
		var p: Vector3 = points[i]
		var q: Vector3 = points[i+1]
		var axis: Vector3 = (q-p).normalized()
		var right := axis.cross(Vector3.UP).normalized()
		if right.length_squared() < 0.01: right = Vector3.RIGHT
		var forward := axis.cross(right).normalized()
		for j in range(segments):
			var a := TAU*float(j)/segments
			var b := TAU*float(j+1)/segments
			var va := right*cos(a)+forward*sin(a)
			var vb := right*cos(b)+forward*sin(b)
			_quad(st,p+va*radii[i],p+vb*radii[i],q+va*radii[i+1],q+vb*radii[i+1],Vector2(float(j)/segments,float(i)/2),Vector2(float(j+1)/segments,float(i+1)/2))

func _blob(material: String, center: Vector3, size: Vector3, phase: float = 0.0) -> void:
	var st := _surface(material)
	var rings := 8
	var seg := 14
	for i in range(rings):
		for j in range(seg):
			var a := _blob_point(center,size,i,j,rings,seg,phase)
			var b := _blob_point(center,size,i,j+1,rings,seg,phase)
			var c := _blob_point(center,size,i+1,j,rings,seg,phase)
			var d := _blob_point(center,size,i+1,j+1,rings,seg,phase)
			_quad(st,a,b,c,d,Vector2(float(j)/seg,float(i)/rings),Vector2(float(j+1)/seg,float(i+1)/rings))

func _blob_point(center: Vector3,size: Vector3,i: int,j: int,rings: int,seg: int,phase: float) -> Vector3:
	var lat := PI*float(i)/rings
	var lon := TAU*float(j)/seg
	var n := 1.0+0.08*sin(lon*3.0+phase)*sin(lat)*sin(lat)+0.035*sin(lon*7.0+lat*3.0+phase)*sin(lat)
	return center+Vector3(cos(lon)*sin(lat)*size.x*n,cos(lat)*size.y,sin(lon)*sin(lat)*size.z*n)

func _leaf(material: String, base: Vector3, tip: Vector3, width: float) -> void:
	var st := _surface(material)
	var along := tip-base
	var side := along.cross(Vector3.UP).normalized()
	if side.length_squared() < 0.01: side = Vector3.RIGHT
	var mid := base+along*0.52+Vector3.UP*width*0.35
	var left := mid-side*width
	var right := mid+side*width
	_tri(st,base,left,mid,Vector2(0.5,0),Vector2(0,0.5),Vector2(0.5,0.5))
	_tri(st,base,mid,right,Vector2(0.5,0),Vector2(0.5,0.5),Vector2(1,0.5))
	_tri(st,left,tip,mid,Vector2(0,0.5),Vector2(0.5,1),Vector2(0.5,0.5))
	_tri(st,mid,tip,right,Vector2(0.5,0.5),Vector2(0.5,1),Vector2(1,0.5))

func _tree() -> void:
	var trunk := [Vector3.ZERO,Vector3(0.3,1.5,0),Vector3(-0.4,3,0.2),Vector3(0.2,4.7,0),Vector3(-0.2,6.4,0.1),Vector3(0,7.5,0)]
	_tube("bark",trunk,[1.2,0.95,0.8,0.64,0.48,0.18],16)
	# Twisting toasted cambium traces make the trunk read as a single landmark.
	for strand in range(3):
		var points := []
		var widths := []
		for step in range(11):
			var t := float(step)/10.0
			var angle := t*PI*2.2 + TAU*strand/3.0
			var radius := 1.05-0.55*t
			points.append(Vector3(cos(angle)*radius+0.1*sin(t*8),0.35+t*5.4,sin(angle)*radius))
			widths.append(0.055*(1.0-t*0.6))
		_tube("wood",points,widths,6)
	for i in range(9):
		var a := TAU*i/9.0
		var dir := Vector3(cos(a),0,sin(a))
		_tube("bark",[dir*0.6+Vector3.UP*0.4,dir*1.6+Vector3.UP*0.16,dir*2.8+Vector3.UP*0.04],[0.45,0.23,0.02])
	for i in range(11):
		var a := TAU*i/11.0
		var dir := Vector3(cos(a),0,sin(a))
		var base := Vector3(0,4.3+0.2*(i%3),0)
		var end := dir*(2.3+0.25*(i%3))+Vector3.UP*(6.8+0.25*(i%2))
		_tube("bark",[base,base.lerp(end,0.5)+Vector3.UP*0.4,end],[0.38,0.22,0.06])
		_blob("leaf" if i%3==0 else "fresh_butter",end,Vector3(1.7,0.75,1.25),a)
		for k in range(4):
			var leaf_base := end+Vector3.UP*0.45
			var leaf_tip := leaf_base+Vector3(cos(a+k*1.6),0.4,sin(a+k*1.6))*1.2
			_leaf("leaf",leaf_base,leaf_tip,0.28)
	_blob("cream",Vector3(0,7.7,0),Vector3(2,0.85,1.65),1.3)

func _cascade() -> void:
	# Layered shelves support distinct curved ribbons and a foamy receiving basin.
	for i in range(4):
		_blob("aged_butter",Vector3(0,0.35+i*1.25,-0.15+i*0.2),Vector3(3.7-i*0.32,1.0,1.65),float(i))
	for strip in range(8):
		var x := (strip-3.5)*0.55
		var st := _surface("cream")
		for i in range(12):
			var t := float(i)/12.0
			var u := float(i+1)/12.0
			var p := Vector3(x+0.08*sin(t*7+strip),5.05-t*4.8,-1.05-0.58*sin(t*PI*0.5))
			var q := Vector3(x+0.08*sin(u*7+strip),5.05-u*4.8,-1.05-0.58*sin(u*PI*0.5))
			_quad(st,p+Vector3.LEFT*0.24,p+Vector3.RIGHT*0.24,q+Vector3.LEFT*0.24,q+Vector3.RIGHT*0.24,Vector2(0,t*3),Vector2(1,u*3))
	# Whipped lips accent each shelf without transparent particles or extra materials.
	for layer in range(3):
		var points := []
		var widths := []
		for i in range(13):
			var x := -2.3+float(i)*0.38
			points.append(Vector3(x,1.25+layer*1.22+0.07*sin(float(i)*1.4),-1.58+layer*0.1))
			widths.append(0.10+0.025*sin(float(i)*2.0))
		_tube("cream",points,widths,6)
	_blob("cream",Vector3(0,0.18,-2),Vector3(4.1,0.18,2.25),1)
	for i in range(18):
		var a := TAU*i/18
		_blob("cream",Vector3(cos(a)*2.8,0.34,-2+sin(a)*1.4),Vector3(0.38,0.14,0.22),a)

func _churn() -> void:
	# Staved vessel, metal hoops, pipework, paddles and a freely rotating crank.
	for i in range(20):
		var a := TAU*i/20
		var dir := Vector3(cos(a),0,sin(a))
		_tube("wood",[dir*1.75+Vector3.UP*0.3,dir*2.0+Vector3.UP*2.3,dir*1.82+Vector3.UP*4.6],[0.27,0.31,0.25],6)
	for y in [0.65,2.3,4.25]:
		var points := []
		var radii := []
		for i in range(25):
			var a := TAU*i/24
			points.append(Vector3(cos(a)*2.05,y,sin(a)*2.05)); radii.append(0.11)
		_tube("metal",points,radii,6)
	_tube("metal",[Vector3(1.4,1.1,0),Vector3(2.7,1.1,0),Vector3(3.0,0.8,0),Vector3(3.0,0.2,0)],[0.26,0.26,0.25,0.25])
	for i in range(10):
		var a := TAU*i/10
		_tube("metal",[Vector3(0,1.5,2.1),Vector3(cos(a)*0.95,1.5+sin(a)*0.95,2.1)],[0.08,0.08],6)
	# A rim and central hub complete the front gear; all parts share the metal surface.
	var gear_rim := []
	var gear_width := []
	for i in range(25):
		var angle := TAU*float(i)/24.0
		gear_rim.append(Vector3(cos(angle)*0.98,1.5+sin(angle)*0.98,2.1))
		gear_width.append(0.065)
	_tube("metal",gear_rim,gear_width,6)
	_blob("metal",Vector3(0,1.5,2.1),Vector3(0.22,0.22,0.12),0)
	_tube("wood",[Vector3(0,4.6,0),Vector3(0,6,0)],[0.22,0.22])
	crank = Node3D.new()
	crank.position = Vector3(0,6,0)
	add_child(crank)
	var handle := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.height = 2.5
	cylinder.top_radius = 0.12
	cylinder.bottom_radius = 0.12
	cylinder.material = PALETTE.get_material("wood")
	handle.mesh = cylinder
	handle.rotation.z = PI/2
	handle.position.x = 1.15
	crank.add_child(handle)
	_blob("cream",Vector3(0,4.68,0),Vector3(1.7,0.14,1.7),1)

func _cottage() -> void:
	# Cob-like walls and overlapping shingle leaves avoid a plain cubic roof.
	_blob("stone",Vector3(0,1.0,0),Vector3(1.55,1.25,1.25),0.2)
	for row in range(5):
		for col in range(7):
			var x := (col-3)*0.45 + (row%2)*0.18
			var y := 1.75 + row*0.22
			var z := 1.2-row*0.25
			_leaf("wood",Vector3(x,y,z+0.4),Vector3(x,y+0.28,z-0.15),0.26)
			_leaf("wood",Vector3(x,y,-z-0.4),Vector3(x,y+0.28,-z+0.15),0.26)
	_tube("wood",[Vector3(-0.45,0,1.18),Vector3(-0.45,1.25,1.18)],[0.10,0.10])
	_tube("wood",[Vector3(0.45,0,1.18),Vector3(0.45,1.25,1.18)],[0.10,0.10])
	_blob("fabric",Vector3(0,0.65,1.2),Vector3(0.4,0.65,0.08),0)
	_tube("stone",[Vector3(0.8,2,0),Vector3(0.8,3.1,0)],[0.25,0.22])

func _plants() -> void:
	for i in range(7):
		var a := TAU*i/7.0 + variant*0.4
		var end := Vector3(cos(a)*(0.7+0.1*(i%2)),0.65+0.12*(i%3),sin(a)*(0.7+0.1*(i%2)))
		_leaf("leaf",Vector3.ZERO,end,0.19)
		_tube("leaf",[Vector3.ZERO,end*0.7],[0.045,0.02],6)
	if variant%2 == 0:
		_blob("cream",Vector3(0,0.45,0),Vector3(0.48,0.34,0.44),variant)
	else:
		_tube("bark",[Vector3.ZERO,Vector3(0.1,1.3,0)],[0.08,0.04],6)
		for i in range(7):
			var a := TAU*i/7
			_leaf("cream",Vector3(0.1,1.3,0),Vector3(0.1+cos(a)*0.55,1.3+sin(a)*0.55,0),0.17)
		_blob("caramel",Vector3(0.1,1.3,0.05),Vector3(0.14,0.14,0.12),0)

func _sign() -> void:
	_tube("bark",[Vector3.ZERO,Vector3(0,2.1,0)],[0.12,0.09])
	var panel := _surface("fabric")
	_quad(panel,Vector3(-0.9,1.4,0),Vector3(1.05,1.43,0),Vector3(-0.9,2.0,0),Vector3(1.05,2.03,0),Vector2.ZERO,Vector2.ONE)
	_tube("wood",[Vector3(-0.9,1.65,0),Vector3(1.05,1.7,0)],[0.05,0.05],6)

func _debris() -> void:
	for i in range(5):
		var a := TAU*i/5
		_blob("stone" if i%2==0 else "aged_butter",Vector3(cos(a)*0.55,0.12,sin(a)*0.45),Vector3(0.25,0.14,0.18),a)
	_tube("wood",[Vector3(-0.6,0.16,0),Vector3(0.7,0.13,0.1)],[0.08,0.06],6)

func _process(delta: float) -> void:
	if operating and crank != null: crank.rotate_y(delta*0.7)

func _ridge() -> void:
	for i in range(4):
		_blob("aged_butter" if i < 3 else "fresh_butter",Vector3(0,float(i)*0.48,0),Vector3(2.3-float(i)*0.18,0.46,1.1-float(i)*0.1),float(i)*1.3+variant)
	for i in range(5):
		var a := TAU*i/5.0
		_blob("stone",Vector3(cos(a)*1.7,0.2,sin(a)*0.7),Vector3(0.5,0.36,0.45),a)

func _mushroom() -> void:
	var tall := 0.9 + 0.16*(variant%3)
	_tube("cream",[Vector3.ZERO,Vector3(0.08,tall*0.6,0),Vector3(0,tall,0)],[0.2,0.17,0.25],10)
	_blob("fresh_butter",Vector3(0,tall,0),Vector3(0.7,0.27,0.7),variant)
	for i in range(7):
		var a := TAU*i/7
		_blob("cream",Vector3(cos(a)*0.43,tall+0.2,sin(a)*0.43),Vector3(0.09,0.025,0.09),a)

func _barrel() -> void:
	for i in range(12):
		var a := TAU*i/12
		var d := Vector3(cos(a),0,sin(a))
		_tube("wood",[d*0.4,d*0.48+Vector3.UP*0.55,d*0.4+Vector3.UP*1.1],[0.12,0.13,0.12],6)
	for y in [0.2,0.9]:
		var points := []
		var radii := []
		for i in range(17):
			var a := TAU*i/16
			points.append(Vector3(cos(a)*0.5,y,sin(a)*0.5)); radii.append(0.04)
		_tube("metal",points,radii,6)

func _bridge() -> void:
	# Decorative rail posts sit above the existing moving collision deck.
	for side in [-1.0,1.0]:
		var points := []
		var widths := []
		for i in range(7):
			var z := -1.5+float(i)*0.5
			_tube("wood",[Vector3(side*1.4,0,z),Vector3(side*1.4,0.82,z)],[0.075,0.06],6)
			points.append(Vector3(side*1.4,0.84-0.12*sin(PI*float(i)/6),z))
			widths.append(0.055)
		_tube("bark",points,widths,6)
	for i in range(8):
		var z := -1.4+float(i)*0.4
		_tube("wood",[Vector3(-1.48,0,z),Vector3(1.48,0,z)],[0.13,0.13],6)
