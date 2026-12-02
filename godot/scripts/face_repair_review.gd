extends Node3D
## Comparison of unapproved skin and rejected clips; not gameplay content.
const PATHS := ["res://assets/toast_skin_repair_diagnostic_unapproved.glb", "res://assets/toast_face_weight_trial_unapproved.glb"]
const PROBES := {
	"shoulder": [["Bone_023", "Bone_023", Vector3.RIGHT, 15.0]],
	"elbow": [["Bone_021", "Bone_021", Vector3.RIGHT, 15.0]],
	"shoulder_other": [["Bone_028", "Bone_028", Vector3.RIGHT, 15.0]],
	"elbow_other": [["Bone_026", "Bone_026", Vector3.RIGHT, 15.0]],
	"hip_other": [["Bone_015", "Bone_015", Vector3.RIGHT, 15.0]],
	"knee_other": [["Bone_014", "Bone_014", Vector3.RIGHT, 15.0]],
	"hip": [["Bone_010", "Bone_010", Vector3.RIGHT, 15.0]],
	"knee": [["Bone_009", "Bone_009", Vector3.RIGHT, 15.0]],
	"torso": [["Bone_005", "Bone_005", Vector3.UP, 15.0]],
	"wrist_candidate": [["Bone_020", "Bone_020", Vector3.RIGHT, 15.0]],
	"wrist_other_candidate": [["Bone_025", "Bone_025", Vector3.RIGHT, 15.0]],
	"ankle_candidate": [["Bone_008", "Bone_008", Vector3.RIGHT, 15.0]],
	"ankle_other_candidate": [["Bone_013", "Bone_013", Vector3.RIGHT, 15.0]],
	"pelvis_candidate": [["Bone_001", "Bone_001", Vector3.UP, 15.0]],
	"coordinated": [["Bone_010", "Bone_010", Vector3.RIGHT, 10.0], ["Bone_015", "Bone_015", Vector3.RIGHT, -10.0], ["Bone_023", "Bone_023", Vector3.RIGHT, -8.0], ["Bone_028", "Bone_028", Vector3.RIGHT, 8.0], ["Bone_005", "Bone_005", Vector3.UP, 5.0]],
}
var skeletons: Array[Skeleton3D] = []
var players: Array[AnimationPlayer] = []
var camera_view := 0
const CAMERA_ANGLES := [0.0, PI / 4.0, PI / 2.0, PI]
var idle_mode := false
var clip_mode := ""
const REJECTED := ["walk", "run", "jump_start", "jump_loop", "landing", "basic_attack"]
var initial: Array = []
var initial_positions: Array = []
var initial_scales: Array = []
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
		var positions: Array[Vector3] = []
		var scales: Array[Vector3] = []
		for j in range(sk.get_bone_count()):
			rests.append(sk.get_bone_pose_rotation(j))
			positions.append(sk.get_bone_pose_position(j))
			scales.append(sk.get_bone_pose_scale(j))
		initial.append(rests)
		initial_positions.append(positions)
		initial_scales.append(scales)
	if not _install_idle():
		push_error("Approved idle could not be bound; review is incomplete")
	if players.size() == 2 and not _install_rejected():
		push_error("Rejected diagnostic clips unavailable; not production content")
	_update_label()

func _install_idle() -> bool:
	var packed := load("res://assets/toast_idle_prototype.glb") as PackedScene
	if packed == null: return false
	var source := packed.instantiate()
	add_child(source)
	var source_player := _find_player(source)
	var source_skeleton := _find_skeleton(source)
	if source_player == null or source_skeleton == null: source.queue_free(); return false
	var source_name: StringName = &""
	for item in source_player.get_animation_list():
		if String(item).get_file() == "idle_prototype": source_name = item
	if source_name == &"": source.queue_free(); return false
	for sk in skeletons:
		if sk.get_bone_count() != source_skeleton.get_bone_count(): source.queue_free(); return false
		for i in range(sk.get_bone_count()):
			if sk.get_bone_name(i) != source_skeleton.get_bone_name(i) or sk.get_bone_parent(i) != source_skeleton.get_bone_parent(i) or not sk.get_bone_rest(i).is_equal_approx(source_skeleton.get_bone_rest(i)):
				source.queue_free(); return false
		var player := AnimationPlayer.new()
		add_child(player)
		var clip := source_player.get_animation(source_name).duplicate(true) as Animation
		for track in range(clip.get_track_count()):
			var bone := String(clip.track_get_path(track).get_concatenated_subnames())
			if sk.find_bone(bone) < 0: source.queue_free(); return false
			clip.track_set_path(track, NodePath("%s:%s" % [player.get_path_to(sk), bone]))
		clip.loop_mode = Animation.LOOP_LINEAR
		var lib := AnimationLibrary.new(); lib.add_animation("idle", clip); player.add_animation_library("", lib)
		player.root_node = NodePath(".")
		players.append(player)
	source.queue_free()
	return true

func _install_rejected() -> bool:
	# These are the previously rejected clips, included ONLY to inspect defects
	# on the new skin. They are not approved motion and not a replacement set.
	var packed := load("res://assets/toast_core_motion_experimental.glb") as PackedScene
	if packed == null: return false
	var source := packed.instantiate(); add_child(source)
	var source_player := _find_player(source)
	var source_skeleton := _find_skeleton(source)
	if source_player == null or source_skeleton == null: source.queue_free(); return false
	for side in range(2):
		var sk: Skeleton3D = skeletons[side]
		if sk.get_bone_count() != source_skeleton.get_bone_count(): source.queue_free(); return false
		for i in range(sk.get_bone_count()):
			if sk.get_bone_name(i) != source_skeleton.get_bone_name(i) or sk.get_bone_parent(i) != source_skeleton.get_bone_parent(i) or not sk.get_bone_rest(i).is_equal_approx(source_skeleton.get_bone_rest(i)):
				source.queue_free(); return false
		var player: AnimationPlayer = players[side]
		var lib := player.get_animation_library("")
		for clip_name in REJECTED:
			var imported: String = "jump" if clip_name == "jump_loop" else clip_name
			var found: StringName = &""
			for item in source_player.get_animation_list():
				if String(item).get_file() == imported: found = item
			if found == &"": source.queue_free(); return false
			var clip := source_player.get_animation(found).duplicate(true) as Animation
			for track in range(clip.get_track_count()):
				var bone := String(clip.track_get_path(track).get_concatenated_subnames())
				if sk.find_bone(bone) < 0: source.queue_free(); return false
				clip.track_set_path(track, NodePath("%s:%s" % [player.get_path_to(sk), bone]))
			clip.loop_mode = Animation.LOOP_LINEAR if clip_name in ["walk", "run", "jump_loop"] else Animation.LOOP_NONE
			lib.add_animation(clip_name, clip)
		# Fill missing rotation channels so changing clips cannot leave stale poses.
		var rotation_bones := {}
		for name in lib.get_animation_list():
			var clip := lib.get_animation(name)
			for track in range(clip.get_track_count()):
				if clip.track_get_type(track) == Animation.TYPE_ROTATION_3D:
					rotation_bones[String(clip.track_get_path(track).get_concatenated_subnames())] = true
		for name in lib.get_animation_list():
			var clip := lib.get_animation(name)
			for bone in rotation_bones:
				var path := NodePath("%s:%s" % [player.get_path_to(sk), bone])
				if clip.find_track(path, Animation.TYPE_ROTATION_3D) < 0:
					var track := clip.add_track(Animation.TYPE_ROTATION_3D)
					clip.track_set_path(track, path)
					var q: Quaternion = initial[side][sk.find_bone(bone)]
					clip.rotation_track_insert_key(track, 0.0, q)
					clip.rotation_track_insert_key(track, clip.length, q)
			var root_path := NodePath("%s:Bone_000" % player.get_path_to(sk))
			var root := sk.find_bone("Bone_000")
			if root < 0: source.queue_free(); return false
			if clip.find_track(root_path, Animation.TYPE_POSITION_3D) < 0:
				var track := clip.add_track(Animation.TYPE_POSITION_3D)
				clip.track_set_path(track, root_path)
				var origin: Vector3 = initial_positions[side][root]
				clip.position_track_insert_key(track, 0.0, origin)
				clip.position_track_insert_key(track, clip.length, origin)
	source.queue_free()
	return true

func play_diagnostic_clip(name: String) -> void:
	if players.size() != 2: return
	for player in players:
		if not player.has_animation(name): return
	running = false
	idle_mode = name == "idle"
	clip_mode = name
	for player in players: player.play(name, 0.12)
	_update_label()

func _find_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer: return node as AnimationPlayer
	for child in node.get_children():
		var p := _find_player(child)
		if p != null: return p
	return null

func play_idle() -> void:
	play_diagnostic_clip("idle")

func set_camera_view(index: int) -> void:
	camera_view = posmod(index, CAMERA_ANGLES.size())
	var angle: float = CAMERA_ANGLES[camera_view]
	$Camera.position = Vector3(sin(angle) * 4.5, 1.5, cos(angle) * 4.5)
	var right := Vector3(cos(angle), 0.0, -sin(angle))
	$Original.position = -0.95 * right
	$Candidate.position = 0.95 * right
	$Camera.look_at(Vector3(0, 0.85, 0), Vector3.UP)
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
			skeletons[i].set_bone_pose_position(j, initial_positions[i][j])
			skeletons[i].set_bone_pose_rotation(j, initial[i][j])
			skeletons[i].set_bone_pose_scale(j, initial_scales[i][j])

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
		if event.keycode == KEY_I:
			play_idle()
			return
		if event.keycode >= KEY_F1 and event.keycode <= KEY_F6:
			play_diagnostic_clip(REJECTED[event.keycode - KEY_F1])
			return
		if event.keycode == KEY_C:
			set_camera_view(camera_view + 1)
			return
		idle_mode = false
		clip_mode = ""
		for player in players: player.stop()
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
			KEY_F7: selected = "wrist_candidate"
			KEY_F8: selected = "wrist_other_candidate"
			KEY_F9: selected = "ankle_candidate"
			KEY_F10: selected = "ankle_other_candidate"
			KEY_F11: selected = "pelvis_candidate"
			KEY_SPACE: running = not running
			KEY_R: running = false
		elapsed = 0.0
		reset_pose()
		_update_label()

func _update_label() -> void:
	var mode := "slow probe" if running else "neutral"
	if clip_mode != "":
		mode = "approved idle" if idle_mode else "REJECTED " + clip_mode
	$Canvas/Instructions.text = "UNAPPROVED SKIN COMPARISON — NOT FINISHED ANIMATION\nLEFT partial weights | RIGHT face trial; approved Idle unchanged\n1-4 shoulder/elbow/hip/knee · 5 torso · 6 coordinated · 7-0 opposite limbs\nSPACE probe · R neutral · I approved Idle · C camera · F1-F6 REJECTED clips\nF7-F10 wrist/ankle candidates · F11 pelvis candidate (names uncertain)\n%s | %s | camera %d" % [selected, mode, camera_view + 1]
