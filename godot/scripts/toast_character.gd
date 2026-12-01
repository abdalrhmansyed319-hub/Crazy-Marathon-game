extends CharacterBody3D
## Diagnostic only: visible geometry comes from the byte-identical original GLB.
## The second, hidden GLB supplies the experimental animation, not the mesh.

var visual: Node
@onready var tree: AnimationTree = $AnimationTree
@onready var player: AnimationPlayer = $AnimationPlayer
var skeleton: Skeleton3D
var inspection_status: String = "Initializing"
var is_ready: bool = false
var initial_poses: Array[Transform3D] = []
var playback: AnimationNodeStateMachinePlayback

func _ready() -> void:
	var original := load("res://assets/toast_original.glb") as PackedScene
	if original == null:
		_fail("Cannot load the original GLB; check Godot's import and debugger output")
		return
	visual = original.instantiate()
	$VisualRoot.add_child(visual)
	skeleton = _find_type(visual, "Skeleton3D") as Skeleton3D
	if skeleton == null:
		_fail("Original GLB has no imported Skeleton3D")
		return
	for i in range(skeleton.get_bone_count()):
		initial_poses.append(skeleton.get_bone_pose(i))
	if skeleton.find_bone("Bone_017") < 0:
		_fail("Original skeleton lacks Bone_017")
		return
	var packed := load("res://assets/toast_idle_prototype.glb") as PackedScene
	if packed == null:
		_fail("Cannot load prototype GLB")
		return
	var source := packed.instantiate()
	$AnimationSource.add_child(source)
	if source is Node3D:
		source.visible = false
	var source_player := _find_type(source, "AnimationPlayer") as AnimationPlayer
	var source_skeleton := _find_type(source, "Skeleton3D") as Skeleton3D
	if source_player == null or source_skeleton == null:
		_fail("Prototype is missing AnimationPlayer or Skeleton3D")
		return
	if not _matching_skeletons(skeleton, source_skeleton):
		_fail("Original and prototype skeletons differ; refusing to bind")
		return
	var animation_name: StringName = &""
	for candidate in source_player.get_animation_list():
		if String(candidate).get_file() == "idle_prototype":
			animation_name = candidate
			break
	if animation_name == &"":
		_fail("idle_prototype not found. Imported clips: %s" % [source_player.get_animation_list()])
		return
	var animation := source_player.get_animation(animation_name).duplicate(true) as Animation
	var track_bones: Array[String] = []
	for i in range(animation.get_track_count()):
		var old_path: NodePath = animation.track_get_path(i)
		var bone_name := String(old_path.get_concatenated_subnames())
		if skeleton.find_bone(bone_name) < 0:
			_fail("Unrecognized prototype animation target: %s" % old_path)
			return
		track_bones.append(bone_name)
		animation.track_set_path(i, NodePath("%s:%s" % [get_path_to(skeleton), bone_name]))
	if not track_bones.has("Bone_017"):
		_fail("Prototype does not contain a Bone_017 track")
		return
	animation.loop_mode = Animation.LOOP_LINEAR
	var library := AnimationLibrary.new()
	library.add_animation("idle_prototype", animation)
	player.add_animation_library("", library)
	player.root_node = NodePath("..")
	var state := AnimationNodeStateMachine.new()
	var idle := AnimationNodeAnimation.new()
	idle.animation = &"idle_prototype"
	state.add_node("Idle", idle, Vector2(250, 100))
	var entry := AnimationNodeStateMachineTransition.new()
	state.add_transition("Start", "Idle", entry)
	tree.tree_root = state
	tree.anim_player = tree.get_path_to(player)
	tree.active = true
	playback = tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	if playback == null:
		_fail("AnimationTree playback unavailable")
		return
	is_ready = true
	playback.start("Idle")
	inspection_status = "IDLE | %d bones | animation tracks: %s" % [skeleton.get_bone_count(), ", ".join(track_bones)]
	print(inspection_status)

func show_neutral() -> void:
	if not is_ready:
		return
	tree.active = false
	player.stop()
	for i in range(initial_poses.size()):
		skeleton.set_bone_pose(i, initial_poses[i])
	inspection_status = "NEUTRAL | original imported pose | %d bones" % skeleton.get_bone_count()
	print(inspection_status)

func show_idle() -> void:
	if not is_ready:
		return
	tree.active = true
	playback.start("Idle", true)
	inspection_status = "IDLE | looping diagnostic animation | %d bones" % skeleton.get_bone_count()
	print(inspection_status)

func _matching_skeletons(a: Skeleton3D, b: Skeleton3D) -> bool:
	if a.get_bone_count() != b.get_bone_count():
		return false
	for i in range(a.get_bone_count()):
		if a.get_bone_name(i) != b.get_bone_name(i) or a.get_bone_parent(i) != b.get_bone_parent(i):
			return false
		if not a.get_bone_rest(i).is_equal_approx(b.get_bone_rest(i)):
			return false
	return true

func _fail(message: String) -> void:
	inspection_status = "ERROR: " + message
	push_error(inspection_status)

func _find_type(node: Node, type_name: String) -> Node:
	if node.is_class(type_name):
		return node
	for child in node.get_children():
		var found := _find_type(child, type_name)
		if found != null:
			return found
	return null
