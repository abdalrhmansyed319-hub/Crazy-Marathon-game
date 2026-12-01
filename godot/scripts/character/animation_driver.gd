extends Node
## One AnimationPlayer owns all pose tracks. All new clips are experimental.

const MOTION_ASSET := "res://assets/toast_core_motion_experimental.glb"
const EXPECTED := ["walk", "run", "jump_start", "jump_loop", "landing", "basic_attack"]
const LOOPED := ["walk", "run", "jump_loop"]
var player: AnimationPlayer
var skeleton: Skeleton3D
var character: CharacterBody3D
var current_clip: String = ""
var available := false
var error_text := ""

func configure(owner_character: CharacterBody3D) -> bool:
	character = owner_character
	player = character.get_node("AnimationPlayer") as AnimationPlayer
	skeleton = character.skeleton
	if player == null or skeleton == null:
		return _fail("Base character did not load")
	character.tree.active = false
	player.stop()
	var packed := load(MOTION_ASSET) as PackedScene
	if packed == null:
		return _fail("Experimental motion asset not imported")
	var source := packed.instantiate()
	character.get_node("AnimationSource").add_child(source)
	if source is Node3D:
		source.visible = false
	var source_player := character._find_type(source, "AnimationPlayer") as AnimationPlayer
	var source_skeleton := character._find_type(source, "Skeleton3D") as Skeleton3D
	if source_player == null or source_skeleton == null or not character._matching_skeletons(skeleton, source_skeleton):
		return _fail("Motion skeleton does not match the original")
	var library := player.get_animation_library("")
	var clips: Dictionary = {"idle_prototype": player.get_animation("idle_prototype")}
	if clips["idle_prototype"] == null:
		return _fail("Approved idle was not loaded")
	for name in EXPECTED:
		var found: StringName = &""
		# Godot's glTF importer strips the _loop suffix from the clip name.
		var imported_name: String = "jump" if name == "jump_loop" else name
		for item in source_player.get_animation_list():
			if String(item).get_file() == imported_name:
				found = item
				break
		if found == &"":
			return _fail("Missing experimental clip: %s; imported clips: %s" % [name, source_player.get_animation_list()])
		var clip := source_player.get_animation(found).duplicate(true) as Animation
		for track in range(clip.get_track_count()):
			var bone := String(clip.track_get_path(track).get_concatenated_subnames())
			if skeleton.find_bone(bone) < 0:
				return _fail("Unknown animation target: " + bone)
			clip.track_set_path(track, NodePath("%s:%s" % [character.get_path_to(skeleton), bone]))
		clip.loop_mode = Animation.LOOP_LINEAR if name in LOOPED else Animation.LOOP_NONE
		library.add_animation(name, clip)
		clips[name] = clip
	# Complete only the union of affected rotation tracks plus root position.
	# This prevents old clip poses leaking into a new clip or idle. The approved
	# idle keys remain untouched; constant reset tracks are added in memory only.
	var rotation_bones: Dictionary = {}
	for clip in clips.values():
		for t in range(clip.get_track_count()):
			if clip.track_get_type(t) == Animation.TYPE_ROTATION_3D:
				rotation_bones[String(clip.track_get_path(t).get_concatenated_subnames())] = true
	for clip in clips.values():
		for bone in rotation_bones.keys():
			var path := NodePath("%s:%s" % [character.get_path_to(skeleton), bone])
			if clip.find_track(path, Animation.TYPE_ROTATION_3D) < 0:
				var i := skeleton.find_bone(bone)
				var track: int = clip.add_track(Animation.TYPE_ROTATION_3D)
				clip.track_set_path(track, path)
				var rotation: Quaternion = character.initial_poses[i].basis.get_rotation_quaternion()
				clip.rotation_track_insert_key(track, 0.0, rotation)
				clip.rotation_track_insert_key(track, clip.length, rotation)
		var root := skeleton.find_bone("Bone_000")
		var root_path := NodePath("%s:Bone_000" % character.get_path_to(skeleton))
		if root < 0:
			return _fail("Root bone missing")
		if clip.find_track(root_path, Animation.TYPE_POSITION_3D) < 0:
			var track: int = clip.add_track(Animation.TYPE_POSITION_3D)
			clip.track_set_path(track, root_path)
			var origin: Vector3 = character.initial_poses[root].origin
			clip.position_track_insert_key(track, 0.0, origin)
			clip.position_track_insert_key(track, clip.length, origin)
	# The two temporary GLB instances were only needed to copy animation data.
	# Free them after copying so hidden meshes and skeletons do not stay active.
	for child in character.get_node("AnimationSource").get_children():
		child.queue_free()
	available = true
	play_clip("idle_prototype", true)
	return true

func play_clip(name: String, restart: bool = false) -> void:
	if not available or not player.has_animation(name):
		return
	if current_clip == name and not restart:
		return
	current_clip = name
	player.play(name, 0.12)

func reset_pose() -> void:
	if not available:
		return
	player.stop()
	current_clip = ""
	for i in range(character.initial_poses.size()):
		skeleton.set_bone_pose(i, character.initial_poses[i])

func _fail(reason: String) -> bool:
	error_text = reason
	push_error("CHARACTER ANIMATION: " + reason)
	return false
