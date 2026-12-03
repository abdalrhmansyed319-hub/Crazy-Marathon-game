extends "res://scripts/world/meadow.gd"
## A separate playable environment pass. The original prototype remains untouched.
const ROOT := "res://worlds/butter_kingdom/level_01_butter_meadows/"
const TERRAIN = preload("res://worlds/butter_kingdom/level_01_butter_meadows/scenes/ButterTerrain.tscn")
const GREAT_TREE = preload("res://worlds/butter_kingdom/level_01_butter_meadows/scenes/GreatTree.tscn")
const CREAMFALL = preload("res://worlds/butter_kingdom/level_01_butter_meadows/scenes/Creamfall.tscn")
const CHURN = preload("res://worlds/butter_kingdom/level_01_butter_meadows/scenes/OldChurn.tscn")
const COTTAGE = preload("res://worlds/butter_kingdom/level_01_butter_meadows/scenes/Cottage.tscn")
const FLOWER = preload("res://worlds/butter_kingdom/level_01_butter_meadows/scenes/ButterFlower.tscn")
const MUSHROOM = preload("res://worlds/butter_kingdom/level_01_butter_meadows/scenes/Mushroom.tscn")
const BRIDGE = preload("res://worlds/butter_kingdom/level_01_butter_meadows/scenes/Bridge.tscn")
const RUINS = preload("res://worlds/butter_kingdom/level_01_butter_meadows/scenes/Ruins.tscn")
const PIPE = preload("res://worlds/butter_kingdom/level_01_butter_meadows/scenes/Pipe.tscn")
const CRYSTAL = preload("res://worlds/butter_kingdom/level_01_butter_meadows/scenes/Crystal.tscn")
const FENCE = preload("res://worlds/butter_kingdom/level_01_butter_meadows/scenes/Fence.tscn")
const VENT = preload("res://worlds/butter_kingdom/level_01_butter_meadows/scenes/TimedCreamVent.tscn")
var churn_visual: Node3D
var _finish_announced := false

func _ready() -> void:
	super._ready()
	var heading: Label = status.get_parent().get_child(0)
	heading.text = "BUTTER MEADOWS | THE GOLDEN DAIRY WILDS"
	status.text = "Find the teal churn lever. Golden crumbs mark the way."

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if is_instance_valid(churn_visual): churn_visual.set("operating", activated)
	if completed and not _finish_announced:
		_finish_announced = true
		status.text = "Meadow lookout reached! %d / 5 golden crumbs. Next region is not yet available." % collected

func _build_world() -> void:
	_environment()
	_terrain(Vector3(0,0,-3), Vector2(12,12), 0.3)
	_terrain(Vector3(0,0,-15), Vector2(12,9), 1.1)
	_terrain(Vector3(0,0,-28), Vector2(12,12), 2.2)
	_river(Vector3(0,-2.8,-10), Vector2(25,3.3))
	_river(Vector3(0,-2.8,-21), Vector2(25,3.3))
	# Collision-bearing kinematic decks retain the prototype's tested movement behavior.
	_moving_bridge(Vector3(0,-0.16,-9.4), Vector3(0,0,1.7))
	_moving_bridge(Vector3(0,-0.16,-20.5), Vector3(0,0,1.5))
	# The visible low-risk first jump and optional stepped lookout.
	_platform(Vector3(3.8,0.22,-6), Vector3(1.8,0.42,1.8), Color("dcb973"))
	_platform(Vector3(4.4,0.68,-7.2), Vector3(1.7,0.42,1.7), Color("e8c881"))
	_platform(Vector3(-4.7,0.24,-29.5), Vector3(2,0.48,2), Color("e9d293"))
	_platform(Vector3(-5.0,0.72,-31.4), Vector3(1.8,0.48,1.8), Color("f3dfaa"))
	_place(GREAT_TREE, Vector3(-11,-2.4,-7), Vector3(1.15,1.15,1.15))
	_place(CREAMFALL, Vector3(10,-2.9,-10), Vector3(1.1,1.2,1.1))
	churn_visual = _place(CHURN, Vector3(-9,-1.5,-15), Vector3(0.9,0.9,0.9))
	_place(COTTAGE, Vector3(8.8,0,-4), Vector3(1.0,1.0,1.0))
	_place(COTTAGE, Vector3(9.0,0,-29), Vector3(0.85,0.85,0.85))
	_place(RUINS, Vector3(0,0,-32.7), Vector3(0.8,0.8,0.8))
	_place(RUINS, Vector3(7,-1,-21), Vector3(1.2,1.2,1.2))
	_place(PIPE, Vector3(-6.5,0,-15), Vector3.ONE)
	for pos in [Vector3(5,0,-11),Vector3(-5.3,0,-25),Vector3(5.4,0,-32)]:
		_place(CRYSTAL,pos,Vector3.ONE*0.7)
	for pos in [Vector3(-5.2,0,0),Vector3(5.2,0,-5),Vector3(-5.3,0,-17),Vector3(5.2,0,-24)]:
		_place(FENCE,pos,Vector3.ONE)
	# Flowers and mushrooms frame sections rather than obscuring the main travel line.
	for point in [Vector3(-5,0,-2), Vector3(-5,0,-5), Vector3(4.8,0,0), Vector3(-4.7,0,-12), Vector3(5.3,0,-18), Vector3(-5.0,0,-27), Vector3(4.9,0,-31)]:
		_place(FLOWER, point, Vector3.ONE * (0.65 if point.z < -20 else 0.8))
	for point in [Vector3(5.2,0,-3),Vector3(-5.3,0,-7.7),Vector3(5.0,0,-13),Vector3(-5.0,0,-19),Vector3(5.1,0,-27)]:
		_place(MUSHROOM, point, Vector3.ONE * 0.7)
	_plant_beds()
	_gate_and_puzzle()
	var vent = VENT.instantiate()
	vent.position = Vector3(-3.0,0,-7.0)
	add_child(vent)
	# Checkpoint and crumb anchors align with the established gameplay contract.
	_round(Vector3(4,0.55,-14),0.35,1.1,Color("54c4b4"))
	_trigger(Vector3(4,0.7,-14), 1.1, func(body):
		if body == player:
			checkpoint = Vector3(4,0.15,-14)
			status.text = "Checkpoint saved. Turn the glowing teal churn wheel.")
	for pos in [Vector3(2,0.7,-3),Vector3(-3,0.7,-6),Vector3(4,0.7,-15),Vector3(-4,0.7,-18),Vector3(3,0.7,-29)]: _crumb(pos)
	_round(Vector3(0,0.12,-32),1.0,0.24,Color("f8e1a6"))
	# One instanced distant ridgeline frames the play space without extra physics.
	_distant_hills()

func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("a4ced1")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("f8e9ca")
	env.ambient_light_energy = 0.76
	env.fog_enabled = true
	env.fog_light_color = Color("c7dcda")
	env.fog_density = 0.007
	var node := WorldEnvironment.new()
	node.environment = env
	add_child(node)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-32,0)
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	add_child(sun)

func _terrain(pos: Vector3, extent: Vector2, phase: float) -> void:
	var node = TERRAIN.instantiate()
	node.position = pos
	node.extent = extent
	node.seed_phase = phase
	add_child(node)

func _place(scene: PackedScene, pos: Vector3, size: Vector3) -> Node3D:
	var node := scene.instantiate() as Node3D
	node.position = pos
	node.scale = size
	add_child(node)
	return node

func _moving_bridge(pos: Vector3, travel: Vector3) -> void:
	var bridge = PLATFORM.instantiate()
	bridge.position = pos
	bridge.size = Vector3(3.3,0.25,2.8)
	bridge.tint = Color("9b724b")
	bridge.travel = travel
	bridge.period = 3.0
	var decorative := BRIDGE.instantiate()
	decorative.position.y = 0.2
	bridge.add_child(decorative)
	add_child(bridge)

func _river(pos: Vector3, size: Vector2) -> void:
	var shader := Shader.new()
	shader.code = "shader_type spatial; render_mode cull_disabled; void fragment(){ float w=sin(UV.x*38.0+TIME*1.3+sin(UV.y*8.0))*0.03; ALBEDO=vec3(0.96,0.84,0.62)+w; ROUGHNESS=0.24; SPECULAR=0.46; }"
	var mat := ShaderMaterial.new()
	mat.shader = shader
	var mesh := PlaneMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = pos
	add_child(node)

func _gate_and_puzzle() -> void:
	# Switch at the existing interaction coordinate; the landmark is separate from physics.
	_round(Vector3(-4,0.65,-15),0.65,1.3,Color("785435"))
	_round(Vector3(-4,1.4,-15),0.46,0.18,Color("50bcb3"))
	gate = _box(Vector3(0,1.3,-24),Vector3(4.5,2.6,0.4),Color("a17b3c"))
	_box(Vector3(-4.25,1.3,-24),Vector3(3.5,2.6,0.4),Color("dfc681"))
	_box(Vector3(4.25,1.3,-24),Vector3(3.5,2.6,0.4),Color("dfc681"))
	_box(Vector3(-2.5,1.5,-24),Vector3(0.5,3,0.7),Color("fff0c6"))
	_box(Vector3(2.5,1.5,-24),Vector3(0.5,3,0.7),Color("fff0c6"))

func _plant_beds() -> void:
	# One MultiMesh draw per blade family, with deterministic clumps along island edges.
	var blade := QuadMesh.new()
	blade.size = Vector2(0.10,0.75)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("9d9b54")
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	blade.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = blade
	mm.instance_count = 144
	var rng := RandomNumberGenerator.new()
	rng.seed = 70031
	for i in range(mm.instance_count):
		var section := floori(float(i) / 48.0)
		var center_z: float = [-3.0,-15.0,-28.0][section]
		var x := (-1.0 if i % 2 == 0 else 1.0)*rng.randf_range(4.4,5.65)
		var z: float = center_z + rng.randf_range(-3.6,3.6)
		var angle := rng.randf_range(0,TAU)
		var size := rng.randf_range(0.45,0.95)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*size),Vector3(x,0.3*size,z)))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	add_child(node)

func _distant_hills() -> void:
	var sphere := SphereMesh.new()
	sphere.radius = 1
	sphere.height = 2
	sphere.radial_segments = 18
	sphere.rings = 9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("c7b67a")
	material.roughness = 1.0
	sphere.material = material
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = sphere
	multi.instance_count = 8
	for i in range(8):
		var x := -22.0 if i % 2 == 0 else 22.0
		var z := -float(floori(float(i) / 2.0)) * 12.0
		var shape := Vector3(7.0,3.5 + float(i % 3),8.0)
		multi.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(shape),Vector3(x,-3.8,z)))
	var batch := MultiMeshInstance3D.new()
	batch.multimesh = multi
	add_child(batch)
