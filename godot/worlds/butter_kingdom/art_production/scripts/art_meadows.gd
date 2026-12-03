extends "res://worlds/butter_kingdom/level_01_butter_meadows/scripts/meadows.gd"
## Art-only replacement hooks. Base level remains a rollback scene and owns gameplay.
const ART_TERRAIN = preload("res://worlds/butter_kingdom/art_production/scenes/ArtTerrain.tscn")
const ART_TREE = preload("res://worlds/butter_kingdom/art_production/scenes/Tree.tscn")
const ART_CASCADE = preload("res://worlds/butter_kingdom/art_production/scenes/Cascade.tscn")
const ART_CHURN = preload("res://worlds/butter_kingdom/art_production/scenes/Churn.tscn")
const ART_COTTAGE = preload("res://worlds/butter_kingdom/art_production/scenes/Cottage.tscn")
const ART_PLANTS = preload("res://worlds/butter_kingdom/art_production/scenes/Plants.tscn")
const ART_SIGN = preload("res://worlds/butter_kingdom/art_production/scenes/Sign.tscn")
const ART_RIDGE = preload("res://worlds/butter_kingdom/art_production/scenes/Ridge.tscn")
const ART_MUSHROOM = preload("res://worlds/butter_kingdom/art_production/scenes/Mushroom.tscn")
const ART_BARREL = preload("res://worlds/butter_kingdom/art_production/scenes/Barrel.tscn")
const ART_BRIDGE = preload("res://worlds/butter_kingdom/art_production/scenes/Bridge.tscn")
const ART_DEBRIS = preload("res://worlds/butter_kingdom/art_production/scenes/Debris.tscn")

func _build_world() -> void:
	super._build_world()
	# Composition stays outside the main combat lane and avoids physics obstacles.
	_plant_art_batches()
	for pos in [Vector3(5,0,-1),Vector3(-5,0,-13),Vector3(5,0,-26),Vector3(-4,0,-30)]:
		_art(ART_DEBRIS,pos,Vector3.ONE)
	_art(ART_SIGN,Vector3(3.9,0,-1),Vector3.ONE*0.8)
	_art(ART_SIGN,Vector3(4.6,0,-22),Vector3.ONE*0.8)
	for pos in [Vector3(-7,-1.4,-3),Vector3(7,-1.5,-8),Vector3(-7,-1.4,-18),Vector3(7,-1.4,-27),Vector3(-7,-1.2,-31)]:
		_art(ART_RIDGE,pos,Vector3(1.1,1.0,1.4))
	for pos in [Vector3(7.2,0,-4),Vector3(7.4,0,-28),Vector3(-7,0,-15)]:
		_art(ART_BARREL,pos,Vector3.ONE*0.8)

func _terrain(pos: Vector3, extent: Vector2, phase: float) -> void:
	var node = ART_TERRAIN.instantiate()
	node.position = pos
	node.extent = extent
	node.seed_phase = phase
	add_child(node)

func _place(scene: PackedScene, pos: Vector3, size: Vector3) -> Node3D:
	var replacement := scene
	if scene == GREAT_TREE: replacement = ART_TREE
	elif scene == CREAMFALL: replacement = ART_CASCADE
	elif scene == CHURN: replacement = ART_CHURN
	elif scene == COTTAGE: replacement = ART_COTTAGE
	elif scene == MUSHROOM: replacement = ART_MUSHROOM
	return _art(replacement,pos,size)

func _art(scene: PackedScene, pos: Vector3, size: Vector3) -> Node3D:
	var node := scene.instantiate() as Node3D
	node.position = pos
	node.scale = size
	add_child(node)
	return node

func _environment() -> void:
	var env := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("7299a6")
	sky_mat.sky_horizon_color = Color("e2d9be")
	sky_mat.ground_bottom_color = Color("777f75")
	sky_mat.ground_horizon_color = Color("d7cead")
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b9cbd1")
	env.ambient_light_energy = 0.64
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.92
	env.fog_enabled = true
	env.fog_light_color = Color("bacdcc")
	env.fog_density = 0.004
	var environment := WorldEnvironment.new()
	environment.environment = env
	add_child(environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-32,0)
	sun.light_color = Color("ffebce")
	sun.light_energy = 0.95
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 32
	add_child(sun)

func _river(pos: Vector3, size: Vector2) -> void:
	var shader := Shader.new()
	shader.code = "shader_type spatial; render_mode cull_disabled; void fragment(){ float flow=sin(UV.x*27.0+sin(UV.y*8.0)-TIME*0.65)*0.018+sin(UV.x*65.0-UV.y*5.0-TIME)*0.006; ALBEDO=vec3(0.93,0.83,0.65)+flow; ROUGHNESS=0.32; SPECULAR=0.4; }"
	var mat := ShaderMaterial.new()
	mat.shader = shader
	var mesh := PlaneMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = pos
	add_child(node)

func _moving_bridge(pos: Vector3, travel: Vector3) -> void:
	var bridge = PLATFORM.instantiate()
	bridge.position = pos
	bridge.size = Vector3(3.3,0.25,2.8)
	bridge.tint = Color("76533d")
	bridge.travel = travel
	bridge.period = 3.0
	var detail := ART_BRIDGE.instantiate()
	detail.position.y = 0.2
	bridge.add_child(detail)
	add_child(bridge)

func _plant_art_batches() -> void:
	# Two authored forms, each material surface instanced across the path edges.
	for variant in range(2):
		var sample := ART_PLANTS.instantiate()
		sample.variant = variant
		add_child(sample)
		var transforms: Array[Transform3D] = []
		for i in range(14):
			if i % 2 != variant: continue
			var side := -1.0 if i%2==0 else 1.0
			var z := -1.0 - floori(float(i)/2.0)*4.5
			if not (z > -8.5 or (z < -11 and z > -19) or z < -23): continue
			var size := 0.65+float(i%3)*0.12
			var basis := Basis(Vector3.UP,float(i)*1.23).scaled(Vector3.ONE*size)
			transforms.append(Transform3D(basis,Vector3(side*(4.1+float(i%3)*0.3),0.03,z)))
		for piece in sample.get_children():
			if not piece is MeshInstance3D or piece.mesh == null: continue
			var multi := MultiMesh.new()
			multi.transform_format = MultiMesh.TRANSFORM_3D
			multi.mesh = piece.mesh
			multi.instance_count = transforms.size()
			for i in range(transforms.size()): multi.set_instance_transform(i,transforms[i])
			var batch := MultiMeshInstance3D.new()
			batch.multimesh = multi
			add_child(batch)
		sample.queue_free()
