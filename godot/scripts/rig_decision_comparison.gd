extends Node3D
## Unapproved diagnostic poses; no animation tracks or gameplay are created.
const PATHS := ["res://assets/toast_skin_repair_diagnostic_unapproved.glb", "res://assets/toast_replacement_rig_diagnostic_unapproved.glb"]
const PROBES := {
	"shoulder": [["Bone_023", "Trial_ArmPos", Vector3.RIGHT, 15.0]],
	"elbow": [["Bone_021", "Trial_ElbowPos", Vector3.RIGHT, 15.0]],
	"shoulder_other": [["Bone_028", "Trial_ArmNeg", Vector3.RIGHT, 15.0]],
	"elbow_other": [["Bone_026", "Trial_ElbowNeg", Vector3.RIGHT, 15.0]],
	"hip_other": [["Bone_015", "Trial_HipNeg", Vector3.RIGHT, 15.0]],
	"knee_other": [["Bone_014", "Trial_KneeNeg", Vector3.RIGHT, 15.0]],
	"hip": [["Bone_010", "Trial_HipPos", Vector3.RIGHT, 15.0]],
	"knee": [["Bone_009", "Trial_KneePos", Vector3.RIGHT, 15.0]],
	"torso": [["Bone_005", "Trial_Torso", Vector3.UP, 15.0]],
	"coordinated": [["Bone_010", "Trial_HipPos", Vector3.RIGHT, 10.0], ["Bone_015", "Trial_HipNeg", Vector3.RIGHT, -10.0], ["Bone_023", "Trial_ArmPos", Vector3.RIGHT, -8.0], ["Bone_028", "Trial_ArmNeg", Vector3.RIGHT, 8.0], ["Bone_005", "Trial_Torso", Vector3.UP, 5.0]],
}
var skeletons: Array[Skeleton3D] = []
var initial: Array = []
var selected := "shoulder"
var running := false
var elapsed := 0.0

func _ready() -> void:
	$Camera.look_at(Vector3(0, 0.85, 0), Vector3.UP)
	for i in range(2):
		var packed := load(PATHS[i]) as PackedScene
		if packed == null:
			push_error("Missing diagnostic asset: " + PATHS[i])
			return
		var visual := packed.instantiate()
		var holder: Node3D = $Original if i == 0 else $Candidate
		holder.add_child(visual)
		var sk := _find_skeleton(visual)
		if sk == null:
			push_error("Skeleton not imported")
			return
		skeletons.append(sk)
		var rests: Array[Quaternion] = []
		for j in range(sk.get_bone_count()): rests.append(sk.get_bone_pose_rotation(j))
		initial.append(rests)
	_update_label()

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D: return node as Skeleton3D
	for child in node.get_children():
		var sk := _find_skeleton(child)
		if sk != null: return sk
	return null

func reset_pose() -> void:
	for i in range(skeletons.size()):
		for j in range(skeletons[i].get_bone_count()):
			skeletons[i].set_bone_pose_rotation(j, initial[i][j])

func apply_probe(amount: float) -> void:
	reset_pose()
	for entry in PROBES[selected]:
		for side in range(2):
			var sk: Skeleton3D = skeletons[side]
			var bone := sk.find_bone(entry[side])
			if bone < 0:
				push_error("Probe bone missing: " + entry[side])
				continue
			var axis: Vector3 = sk.get_bone_global_rest(bone).basis.inverse() * entry[2]
			sk.set_bone_pose_rotation(bone, initial[side][bone] * Quaternion(axis.normalized(), deg_to_rad(entry[3] * amount)))

func _process(delta: float) -> void:
	if running and skeletons.size() == 2:
		elapsed += delta
		apply_probe(sin(TAU * elapsed / 6.0))

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1: selected = "shoulder"
			KEY_2: selected = "elbow"
			KEY_3: selected = "hip"
			KEY_4: selected = "knee"
			KEY_5: selected = "torso"
			KEY_6: selected = "coordinated"
			KEY_7: selected = "shoulder_other"
			KEY_8: selected = "elbow_other"
			KEY_9: selected = "hip_other"
			KEY_0: selected = "knee_other"
			KEY_SPACE: running = not running
			KEY_R: running = false
		elapsed = 0.0
		reset_pose()
		_update_label()

func _update_label() -> void:
	$Canvas/Instructions.text = "UNAPPROVED RIG COMPARISON — diagnostic poses, not animation quality\nLEFT: existing rig/partial weights  |  RIGHT: new 17-joint trial\n1-4 shoulder/elbow/hip/knee · 5 torso · 6 coordinated · 7-0 opposite limbs\nSPACE move · R neutral\n%s | %s" % [selected, "slow probe" if running else "neutral"]
