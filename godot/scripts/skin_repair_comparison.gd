extends Node3D
## Diagnostic only: compare the same isolated bone on both skins.
## Not a locomotion animation or approved character.
const PATHS := ["res://assets/toast_original.glb", "res://assets/toast_skin_repair_diagnostic_unapproved.glb"]
var skeletons: Array[Skeleton3D] = []
var rests: Array[Quaternion] = []
var elapsed := 0.0
var bone_name := "Bone_010"
var running := false

func _ready() -> void:
	$Camera.look_at(Vector3(0, 0.85, 0), Vector3.UP)
	for i in range(PATHS.size()):
		var packed := load(PATHS[i]) as PackedScene
		if packed == null:
			push_error("Skin comparison asset missing: " + PATHS[i])
			return
		var visual := packed.instantiate()
		var holder: Node3D = $Original if i == 0 else $Candidate
		holder.add_child(visual)
		var skeleton := _find_skeleton(visual)
		if skeleton == null:
			push_error("Skin comparison skeleton missing")
			return
		skeletons.append(skeleton)
	_select("Bone_010")
	_update_label()

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

func _select(next_name: String) -> void:
	_reset()
	bone_name = next_name
	rests.clear()
	for sk in skeletons:
		var index := sk.find_bone(bone_name)
		if index < 0:
			push_error("Missing bone " + bone_name)
			return
		rests.append(sk.get_bone_pose_rotation(index))
	elapsed = 0.0
	_update_label()

func _reset() -> void:
	if rests.size() != skeletons.size():
		return
	for i in range(skeletons.size()):
		var index := skeletons[i].find_bone(bone_name)
		if index >= 0:
			skeletons[i].set_bone_pose_rotation(index, rests[i])

func _process(delta: float) -> void:
	if not running or rests.size() != 2:
		return
	elapsed += delta
	var radians := deg_to_rad(10.0 * sin(TAU * elapsed / 6.0))
	for i in range(skeletons.size()):
		var index := skeletons[i].find_bone(bone_name)
		skeletons[i].set_bone_pose_rotation(index, rests[i] * Quaternion(Vector3.RIGHT, radians))

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1: _select("Bone_010")
			KEY_2: _select("Bone_015")
			KEY_SPACE:
				running = not running
				if not running: _reset()
				_update_label()
			KEY_R:
				running = false
				_reset()
				_update_label()

func _update_label() -> void:
	$Canvas/Instructions.text = "DIAGNOSTIC ONLY — not an approved repair or animation\nLEFT: original   |   RIGHT: unapproved skin-weight trial\n1 Bone_010 · 2 Bone_015 · Space slow isolated rotation · R neutral\nSelected: %s  |  %s" % [bone_name, "moving" if running else "neutral"]
