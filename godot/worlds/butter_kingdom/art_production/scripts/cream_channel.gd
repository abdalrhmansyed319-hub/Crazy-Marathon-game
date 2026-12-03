extends Node3D
## Batched rippling cream channel with irregular banks; decorative, no physics.
@export var extent := Vector2(25.0,3.3)
static var mesh_cache: Dictionary = {}
const PALETTE = preload("res://worlds/butter_kingdom/art_production/scripts/palette.gd")

func _ready() -> void:
	if mesh_cache.has(extent):
		_attach_mesh(mesh_cache[extent])
		return
	var stream := SurfaceTool.new()
	stream.begin(Mesh.PRIMITIVE_TRIANGLES)
	var banks := SurfaceTool.new()
	banks.begin(Mesh.PRIMITIVE_TRIANGLES)
	var slices := 36
	for i in range(slices):
		var a := float(i)/slices
		var b := float(i+1)/slices
		var left0 := _edge(a,-1.0)
		var right0 := _edge(a,1.0)
		var left1 := _edge(b,-1.0)
		var right1 := _edge(b,1.0)
		_quad(stream,left0,left1,right0,right1,Vector2(a*6.0,0),Vector2(b*6.0,1))
		for side in [-1.0,1.0]:
			var inner0 := _edge(a,side)
			var inner1 := _edge(b,side)
			var outer0 := inner0 + Vector3(0,0.2,side*(0.5 + 0.10*sin(a*27.0)))
			var outer1 := inner1 + Vector3(0,0.2,side*(0.5 + 0.10*sin(b*27.0)))
			_quad(banks,inner0,inner1,outer0,outer1,Vector2(a*6.0,0),Vector2(b*6.0,1))
	stream.generate_normals()
	stream.generate_tangents()
	var shader := Shader.new()
	shader.code = """shader_type spatial;
render_mode cull_disabled;
void vertex() { VERTEX.y += 0.025 * sin(UV.x * 5.5 - TIME * 0.9) * sin(UV.y * 3.14159); }
void fragment() {
 float fold = sin(UV.x * 7.0 - TIME * 0.8 + sin(UV.y * 6.0)) * 0.016;
 float ribbon = pow(max(0.0, sin(UV.x * 5.0 + UV.y * 9.0 - TIME * 0.55)), 8.0) * 0.035;
 ALBEDO = vec3(0.92, 0.83, 0.67) + fold + ribbon;
 ROUGHNESS = 0.31; SPECULAR = 0.38;
}"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	stream.set_material(mat)
	var mesh := stream.commit()
	banks.generate_normals()
	banks.generate_tangents()
	banks.set_material(PALETTE.get_material("aged_butter"))
	mesh = banks.commit(mesh)
	mesh_cache[extent] = mesh
	_attach_mesh(mesh)

func _attach_mesh(mesh: Mesh) -> void:
	var node := MeshInstance3D.new()
	node.name = "CreamChannelMesh"
	node.mesh = mesh
	add_child(node)

func _edge(t: float, side: float) -> Vector3:
	var x := lerpf(-extent.x*0.5, extent.x*0.5, t)
	var center := 0.20*sin(t*TAU*1.5) + 0.10*sin(t*TAU*3.0)
	var width := extent.y*0.5*(1.0 + 0.10*sin(t*TAU*2.0+1.0))
	return Vector3(x,0,center+side*width)

func _quad(st: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,d: Vector3,uv0: Vector2,uv1: Vector2) -> void:
	for item in [[a,uv0],[b,Vector2(uv1.x,uv0.y)],[c,Vector2(uv0.x,uv1.y)],[b,Vector2(uv1.x,uv0.y)],[d,uv1],[c,Vector2(uv0.x,uv1.y)]]:
		st.set_uv(item[1]); st.add_vertex(item[0])
