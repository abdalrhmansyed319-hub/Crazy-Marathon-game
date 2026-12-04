extends "res://worlds/butter_kingdom/art_production/scripts/art_meadows.gd"
## Environment-only review scene. The earlier playable scenes remain untouched.
const KENNEY_DRESSING = preload("res://worlds/butter_kingdom/reference_world/scenes/KenneyDressing.tscn")
const HERO_DRESSING = preload("res://worlds/butter_kingdom/reference_world/scenes/HeroDressing.tscn")
const CAPSULE = preload("res://worlds/butter_kingdom/reference_world/scenes/TraversalCapsule.tscn")
const WINDMILL = preload("res://worlds/butter_kingdom/reference_world/scenes/Windmill.tscn")
const CASTLE = preload("res://worlds/butter_kingdom/reference_world/scenes/Castle.tscn")
const HOUSE = preload("res://worlds/butter_kingdom/reference_world/scenes/VillageHouse.tscn")
const PALETTE = preload("res://worlds/butter_kingdom/art_production/scripts/palette.gd")
var finish_message := false

func _ready() -> void:
	_build_world()
	player = CAPSULE.instantiate()
	player.position = checkpoint
	add_child(player)
	controls = player.get_node("CharacterInput")
	_build_review_hud()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if DisplayServer.is_touchscreen_available() else Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	invulnerable = maxf(0.0,invulnerable-delta)
	if is_instance_valid(churn_visual): churn_visual.set("operating",true)
	if player.global_position.y < -4.0:
		player.global_position = checkpoint
		player.velocity = Vector3.ZERO
	if checkpoint.z < -10.0: player.checkpoint = checkpoint
	if not finish_message and player.global_position.distance_to(Vector3(0,0,-32)) < 2.2:
		finish_message = true
		completed = true
		status.text = "Meadow lookout reached. Explore the village or return to the tree."

func _spawn_encounters() -> void:
	pass

func _gate_and_puzzle() -> void:
	# Open route: this environmental review deliberately has no combat or puzzle gate.
	_art(RUINS,Vector3(0,0,-24),Vector3(1.1,1.1,1.1))

func _build_world() -> void:
	super._build_world()
	# Green meadow crowns with the same mapped sculpted collision below.
	var turf := PALETTE.get_material("leaf").duplicate() as StandardMaterial3D
	turf.albedo_color = Color("c9d6a1")
	for child in get_children():
		if child.get_script() == load("res://worlds/butter_kingdom/art_production/scripts/art_terrain.gd"):
			child.get_node("ButterStrataMesh").set_surface_override_material(0,turf)
		elif child.get_script() == load("res://worlds/butter_kingdom/art_production/scripts/sculpture.gd"):
			if child.kind == "Tree": child.position.y = -0.1
			if child.kind == "Churn": child.position.y = -0.1
			_animate_landmark(child)
	# Connected left shoulders make the great tree and machinery explorable.
	for shoulder in [Vector3(-8.5,-0.18,-6),Vector3(-8.5,-0.18,-15)]:
		_terrain(shoulder,Vector2(8.2,8.0),1.1)
		var left_island := get_child(get_child_count()-1)
		left_island.get_node("ButterStrataMesh").set_surface_override_material(0,turf)
	# Village shoulder connects to the middle meadow: matching ground heights and collision.
	_terrain(Vector3(8.8,-0.18,-15),Vector2(8.6,10.0),1.1)
	var island := get_child(get_child_count()-1)
	island.get_node("ButterStrataMesh").set_surface_override_material(0,turf)
	# Low inclined stone causeways keep the side areas reachable in both directions.
	for causeway in [Vector3(5.8,-0.035,-15),Vector3(-5.8,-0.035,-6),Vector3(-5.8,-0.035,-15)]:
		var ramp := _box(causeway,Vector3(3.8,0.12,2.4),Color("d7c9a5"))
		ramp.rotation.z = -0.045 if causeway.x > 0 else 0.045
	_art(HOUSE,Vector3(9.7,0,-13),Vector3.ONE*0.85)
	_art(HOUSE,Vector3(11.5,0,-18),Vector3.ONE*0.75)
	_art(WINDMILL,Vector3(14.5,-0.6,-16),Vector3.ONE*0.9)
	# Castle on its own terraced hillside is a landmark, not an implied accessible exit.
	_terrain(Vector3(0,2.6,-50),Vector2(25,12),2.8)
	var rear := get_child(get_child_count()-1)
	rear.get_node("ButterStrataMesh").set_surface_override_material(0,turf)
	_art(CASTLE,Vector3(0,2.65,-49),Vector3.ONE*0.85)
	for p in [Vector3(-14,-3,-38),Vector3(13,-3,-41),Vector3(-18,-4,-50),Vector3(18,-4,-54)]:
		_art(ART_RIDGE,p,Vector3(2.3,3.0,2.6))
	_path(Vector3(0,0,-3),12,0.3,1.4)
	_path(Vector3(0,0,-15),9,1.1,1.4)
	_path(Vector3(0,0,-28),12,2.2,1.4)
	_path(Vector3(8.8,-0.18,-15),10,1.1,1.0)
	add_child(KENNEY_DRESSING.instantiate())
	add_child(HERO_DRESSING.instantiate())

func _terrain(pos: Vector3, extent: Vector2, phase: float) -> void:
	# Only the walkable crown collides. The decorative vertical skirt must not
	# become an invisible wall where two connected terrain shoulders overlap.
	super._terrain(pos,extent,phase)
	var terrain := get_child(get_child_count()-1)
	var visual: MeshInstance3D = terrain.get_node("ButterStrataMesh")
	var top := SurfaceTool.new()
	top.create_from(visual.mesh,0)
	var crown := top.commit()
	for child in terrain.get_children():
		if child is CollisionShape3D:
			child.shape = crown.create_trimesh_shape()
			break

func _path(center: Vector3, length: float, phase: float, width: float) -> void:
	# Slightly elevated stone ribbon follows the terrain height and leaves the route clear.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segments := 30
	for i in range(segments):
		var z0 := -length*0.5+0.35+(length-0.7)*float(i)/segments
		var z1 := -length*0.5+0.35+(length-0.7)*float(i+1)/segments
		var x0 := 0.30*sin(z0*0.65+phase)
		var x1 := 0.30*sin(z1*0.65+phase)
		var a := _path_vertex(center,x0-width,z0,phase)
		var b := _path_vertex(center,x0+width,z0,phase)
		var c := _path_vertex(center,x1-width,z1,phase)
		var d := _path_vertex(center,x1+width,z1,phase)
		for item in [[a,Vector2(0,float(i)/3)],[b,Vector2(1,float(i)/3)],[c,Vector2(0,float(i+1)/3)],[b,Vector2(1,float(i)/3)],[d,Vector2(1,float(i+1)/3)],[c,Vector2(0,float(i+1)/3)]]:
			st.set_uv(item[1]); st.add_vertex(item[0])
	st.generate_normals(); st.generate_tangents()
	st.set_material(PALETTE.get_material("stone"))
	var visual := MeshInstance3D.new()
	visual.name = "StonePath"
	visual.add_to_group("reference_stone_paths")
	visual.mesh = st.commit()
	add_child(visual)

func _path_vertex(center: Vector3,x: float,z: float,phase: float) -> Vector3:
	var y := 0.14*sin(x*0.42+phase)*cos(z*0.35-phase)+0.055*sin(z*0.70+x*0.32)
	return center+Vector3(x,y+0.055,z)

func _build_review_hud() -> void:
	var canvas := CanvasLayer.new(); add_child(canvas)
	var panel := PanelContainer.new(); panel.position = Vector2(16,16); canvas.add_child(panel)
	var rows := VBoxContainer.new(); panel.add_child(rows)
	var title := Label.new(); title.text = "BUTTER KINGDOM · ENVIRONMENT REVIEW"; rows.add_child(title)
	var help := Label.new(); help.text = "WASD move · Shift run · Space jump · R checkpoint · Tab release mouse"; rows.add_child(help)
	status = Label.new(); status.text = "Cross the cream channels to the lookout. Visit the village on the right."; rows.add_child(status)
	health_label = Label.new(); health_label.text = "Health: 5 / 5"; rows.add_child(health_label)
	if DisplayServer.is_touchscreen_available(): _review_touch(canvas)

func _review_touch(canvas: CanvasLayer) -> void:
	var ui := Control.new(); ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); ui.mouse_filter = Control.MOUSE_FILTER_IGNORE; canvas.add_child(ui)
	var joystick := Control.new(); joystick.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); joystick.position = Vector2(30,-240); joystick.size = Vector2(210,210); joystick.mouse_filter = Control.MOUSE_FILTER_STOP; ui.add_child(joystick)
	var pad := ColorRect.new(); pad.color = Color(0.1,0.3,0.3,0.45); pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); pad.mouse_filter = Control.MOUSE_FILTER_IGNORE; joystick.add_child(pad)
	joystick.gui_input.connect(func(event): _joystick_input(event,joystick))
	var jump := Button.new(); jump.text = "JUMP"; jump.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); jump.position = Vector2(-140,-125); jump.size = Vector2(100,80); jump.pressed.connect(controls.request_jump); ui.add_child(jump)
	var run := Button.new(); run.text = "RUN"; run.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); run.position = Vector2(-255,-125); run.size = Vector2(100,80); run.button_down.connect(func(): controls.set_mobile_run(true)); run.button_up.connect(func(): controls.set_mobile_run(false)); ui.add_child(run)

func _animate_landmark(landmark: Node3D) -> void:
	if landmark.kind == "Tree":
		for child in landmark.get_children():
			if child is MeshInstance3D and child.name in ["Sculpt_leaf","Sculpt_fresh_butter"]:
				var mat := ShaderMaterial.new()
				var shader := Shader.new()
				shader.code = """shader_type spatial; render_mode cull_disabled;
uniform sampler2D color_map : source_color;
void vertex(){ VERTEX.x += 0.035*sin(TIME*1.2+VERTEX.y*0.7+VERTEX.z); }
void fragment(){ ALBEDO=texture(color_map,UV).rgb; ROUGHNESS=0.85; }"""
				mat.shader = shader
				mat.set_shader_parameter("color_map",child.mesh.surface_get_material(0).albedo_texture)
				child.material_override = mat
	elif landmark.kind == "Cascade":
		for child in landmark.get_children():
			if child is MeshInstance3D and child.name == "Sculpt_cream":
				var mat := ShaderMaterial.new()
				var shader := Shader.new()
				shader.code = """shader_type spatial; render_mode cull_disabled;
uniform sampler2D color_map : source_color, repeat_enable;
void vertex(){ VERTEX.z += 0.015*sin(TIME*1.4+VERTEX.y*3.0); }
void fragment(){ vec2 flow=UV+vec2(0.0,-TIME*0.08); float gleam=0.025*sin(UV.y*28.0-TIME*2.0); ALBEDO=texture(color_map,flow).rgb+gleam; ROUGHNESS=0.32; SPECULAR=0.4; }"""
				mat.shader = shader
				mat.set_shader_parameter("color_map",PALETTE.get_material("cream").albedo_texture)
				child.material_override = mat
