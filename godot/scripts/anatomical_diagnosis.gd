extends Node3D
## Temporary, reversible single-joint inspector. Never writes to the GLB.

@onready var camera: Camera3D = $Camera3D
@onready var message: Label = $CanvasLayer/Panel/Margin/Rows/Status
@onready var hierarchy: ItemList = $CanvasLayer/Panel/Margin/Rows/Hierarchy
@onready var axis_control: OptionButton = $CanvasLayer/Panel/Margin/Rows/AxisRow/Axis
@onready var slider: HSlider = $CanvasLayer/Panel/Margin/Rows/Angle
@onready var angle_text: Label = $CanvasLayer/Panel/Margin/Rows/AngleText
@onready var lines: MeshInstance3D = $RigLines
@onready var markers: Node3D = $Markers

var skeleton: Skeleton3D
var neutral_positions: Array[Vector3] = []
var neutral_rotations: Array[Quaternion] = []
var neutral_scales: Array[Vector3] = []
var row_to_bone: Array[int] = []
var marker_nodes: Array[Node3D] = []
var labels: Array[Label3D] = []
var selected_bone: int = -1
var camera_index := 0
var angles := [0.0, PI / 2.0, PI, PI / 4.0]
var slow_time := 0.0
var slow_enabled := false
const PAIRS := {"Bone_010":"Bone_015", "Bone_009":"Bone_014", "Bone_008":"Bone_013", "Bone_007":"Bone_012", "Bone_006":"Bone_011", "Bone_023":"Bone_028", "Bone_022":"Bone_027", "Bone_021":"Bone_026", "Bone_020":"Bone_025", "Bone_019":"Bone_024"}
var line_mesh := ImmediateMesh.new()
var line_material: StandardMaterial3D

func _ready() -> void:
	_update_camera()
	var packed := load("res://assets/toast_original.glb") as PackedScene
	if packed == null:
		_fail("Original GLB failed to load. See Output / Debugger.")
		return
	var visual := packed.instantiate()
	$Character.add_child(visual)
	skeleton = _find_skeleton(visual)
	if skeleton == null:
		_fail("Imported original has no Skeleton3D.")
		return
	for i in range(skeleton.get_bone_count()):
		neutral_positions.append(skeleton.get_bone_pose_position(i))
		neutral_rotations.append(skeleton.get_bone_pose_rotation(i))
		neutral_scales.append(skeleton.get_bone_pose_scale(i))
		_create_marker(i)
	for i in range(skeleton.get_bone_count()):
		if skeleton.get_bone_parent(i) < 0:
			_add_hierarchy(i, 0)
	axis_control.add_item("Local X")
	axis_control.add_item("Local Y")
	axis_control.add_item("Local Z")
	axis_control.item_selected.connect(_on_axis_selected)
	hierarchy.item_selected.connect(_on_bone_selected)
	slider.value_changed.connect(_on_angle_changed)
	$CanvasLayer/Panel/Margin/Rows/Reset.pressed.connect(reset_neutral)
	$CanvasLayer/Panel/Margin/Rows/Slow.toggled.connect(_on_slow_toggled)
	$CanvasLayer/Panel/Margin/Rows/Compare.pressed.connect(_compare_side)
	$CanvasLayer/Panel/Margin/Rows/ShowNames.toggled.connect(_on_names_toggled)
	line_material = StandardMaterial3D.new()
	line_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line_material.vertex_color_use_as_albedo = true
	line_material.no_depth_test = true
	lines.mesh = line_mesh
	if not row_to_bone.is_empty():
		hierarchy.select(0)
		_on_bone_selected(0)
	message.text = "Loaded %d bones. Pick one; rotate one axis, then reset." % skeleton.get_bone_count()
	print("RIG_INSPECTOR_READY bones=", skeleton.get_bone_count())

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

func _add_hierarchy(index: int, depth: int) -> void:
	var parent := skeleton.get_bone_parent(index)
	var parent_name := "<root>" if parent < 0 else skeleton.get_bone_name(parent)
	hierarchy.add_item("  ".repeat(depth) + skeleton.get_bone_name(index) + "  ← " + parent_name)
	row_to_bone.append(index)
	for child in range(skeleton.get_bone_count()):
		if skeleton.get_bone_parent(child) == index:
			_add_hierarchy(child, depth + 1)

func _create_marker(index: int) -> void:
	var marker := Node3D.new()
	markers.add_child(marker)
	var sphere := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.012
	mesh.height = 0.024
	sphere.mesh = mesh
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(1.0, 0.82, 0.15)
	material.no_depth_test = true
	sphere.material_override = material
	marker.add_child(sphere)
	var label := Label3D.new()
	label.text = skeleton.get_bone_name(index)
	label.font_size = 28
	label.pixel_size = 0.0016
	label.position = Vector3(0.02, 0.02, 0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	marker.add_child(label)
	marker_nodes.append(marker)
	labels.append(label)

func _process(delta: float) -> void:
	if skeleton == null or line_material == null:
		return
	if slow_enabled:
		slow_time += delta
		var angle := 10.0 * sin(TAU * slow_time / 6.0)
		slider.set_value_no_signal(angle)
		_on_angle_changed(angle)
	line_mesh.clear_surfaces()
	line_mesh.surface_begin(Mesh.PRIMITIVE_LINES, line_material)
	for i in range(skeleton.get_bone_count()):
		var point := to_local(skeleton.to_global(skeleton.get_bone_global_pose(i).origin))
		marker_nodes[i].position = point
		var parent := skeleton.get_bone_parent(i)
		if parent >= 0:
			var other := to_local(skeleton.to_global(skeleton.get_bone_global_pose(parent).origin))
			_draw_line(other, point, Color(1.0, 0.82, 0.15))
	if selected_bone >= 0:
		var pose := skeleton.get_bone_global_pose(selected_bone)
		var origin := to_local(skeleton.to_global(pose.origin))
		# Display the selected joint's current local axes in scene space.
		var basis := global_transform.basis.inverse() * skeleton.global_transform.basis * pose.basis
		_draw_line(origin, origin + basis.x.normalized() * 0.18, Color.RED)
		_draw_line(origin, origin + basis.y.normalized() * 0.18, Color.GREEN)
		_draw_line(origin, origin + basis.z.normalized() * 0.18, Color(0.2, 0.5, 1.0))
	line_mesh.surface_end()

func _draw_line(a: Vector3, b: Vector3, color: Color) -> void:
	line_mesh.surface_set_color(color)
	line_mesh.surface_add_vertex(a)
	line_mesh.surface_add_vertex(b)

func _restore() -> void:
	if skeleton == null:
		return
	for i in range(neutral_positions.size()):
		skeleton.set_bone_pose_position(i, neutral_positions[i])
		skeleton.set_bone_pose_rotation(i, neutral_rotations[i])
		skeleton.set_bone_pose_scale(i, neutral_scales[i])

func reset_neutral() -> void:
	slow_enabled = false
	$CanvasLayer/Panel/Margin/Rows/Slow.set_pressed_no_signal(false)
	slider.set_value_no_signal(0.0)
	_restore()
	angle_text.text = "Angle: 0° (neutral)"
	message.text = "Neutral restored. No asset was modified."

func _on_bone_selected(row: int) -> void:
	reset_neutral()
	selected_bone = row_to_bone[row]
	message.text = "Selected %s. Test X, Y and Z separately." % skeleton.get_bone_name(selected_bone)

func _on_axis_selected(_index: int) -> void:
	reset_neutral()

func _on_angle_changed(value: float) -> void:
	if selected_bone < 0:
		return
	_restore()
	var axis: Vector3 = [Vector3.RIGHT, Vector3.UP, Vector3.BACK][axis_control.selected]
	var base := neutral_rotations[selected_bone]
	skeleton.set_bone_pose_rotation(selected_bone, base * Quaternion(axis, deg_to_rad(value)))
	angle_text.text = "Angle: %.1f°" % value
	message.text = "%s, local %s: %.1f°. Compare with neutral." % [skeleton.get_bone_name(selected_bone), ["X", "Y", "Z"][axis_control.selected], value]

func _on_slow_toggled(enabled: bool) -> void:
	slow_enabled = enabled
	slow_time = 0.0
	if not enabled:
		reset_neutral()

func _compare_side() -> void:
	if selected_bone < 0:
		return
	var name := skeleton.get_bone_name(selected_bone)
	var opposite: String = PAIRS.get(name, "")
	if opposite.is_empty():
		for key in PAIRS:
			if PAIRS[key] == name:
				opposite = key
	if opposite.is_empty():
		message.text = "%s has no proposed opposite-side partner." % name
		return
	var target := skeleton.find_bone(opposite)
	var row := row_to_bone.find(target)
	if row >= 0:
		hierarchy.select(row)
		_on_bone_selected(row)

func _on_names_toggled(enabled: bool) -> void:
	for label in labels:
		label.visible = enabled

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_4:
			camera_index = event.keycode - KEY_1
			_update_camera()
		elif event.keycode == KEY_R:
			reset_neutral()

func _update_camera() -> void:
	var angle: float = angles[camera_index]
	camera.position = Vector3(sin(angle) * 3.8, 2.05, cos(angle) * 3.8)
	camera.look_at(Vector3(0, 0.85, 0), Vector3.UP)

func _fail(reason: String) -> void:
	message.text = "ERROR: " + reason
	push_error(message.text)
