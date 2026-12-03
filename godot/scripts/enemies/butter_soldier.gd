extends CharacterBody3D
## One original Butter Brigade model. No animation or mesh edits are made to source.
signal defeated(soldier: Node)
signal attack_landed(soldier: Node, target: Node)
@export var patrol_offset := Vector3(1.5, 0, 0)
@export var detection_range := 5.0
@export var attack_range := 1.45
@export var leash_range := 6.0
@export var speed := 1.5
@export var max_health := 3
@export var preview_only := false
@onready var visual: Node3D = $Visual
@onready var telegraph: MeshInstance3D = $Telegraph
var target: Node3D
var player: AnimationPlayer
var clips: Dictionary = {}
var state := "patrol"
var health := 0
var home := Vector3.ZERO
var patrol_goal := false
var cooldown := 0.0
var phase_time := 0.0
var attack_hit := false
var current_clip := ""
var disabled := false

func _ready() -> void:
	health = max_health
	home = global_position
	telegraph.visible = false
	player = _find_player(visual)
	if player == null:
		push_error("Butter soldier model has no AnimationPlayer")
		disabled = true
		return
	for full in player.get_animation_list():
		var key := String(full).get_file()
		clips[key] = full
		var original := player.get_animation(full)
		var copy := original.duplicate(true) as Animation
		copy.loop_mode = Animation.LOOP_LINEAR if key in ["Alert", "Walking", "Running", "Run_03"] else Animation.LOOP_NONE
		var lib_name := String(full).get_base_dir()
		if lib_name == ".": lib_name = ""
		var library := player.get_animation_library(lib_name)
		library.remove_animation(key)
		library.add_animation(key, copy)
	if not clips.has("Alert") or not clips.has("Walking") or not clips.has("Running") or not clips.has("Dead"):
		push_error("Butter soldier: missing expected source clips " + str(clips.keys()))
		disabled = true
		return
	_play("Alert")

func _find_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer: return node as AnimationPlayer
	for child in node.get_children():
		var result := _find_player(child)
		if result != null: return result
	return null

func _play(name: String) -> void:
	if current_clip == name or not clips.has(name): return
	current_clip = name
	player.play(clips[name], 0.15)

func _physics_process(delta: float) -> void:
	if disabled or preview_only: return
	cooldown = maxf(0.0, cooldown - delta)
	phase_time += delta
	if state == "dead":
		if phase_time >= player.get_animation(clips["Dead"]).length + 0.4:
			defeated.emit(self)
			queue_free()
		return
	if state == "stagger":
		velocity.x = move_toward(velocity.x, 0, 12 * delta)
		velocity.z = move_toward(velocity.z, 0, 12 * delta)
		velocity.y -= 15 * delta
		move_and_slide()
		if phase_time >= 0.25:
			state = "patrol"
			phase_time = 0
		return
	if state == "windup":
		velocity.x = 0; velocity.z = 0
		velocity.y -= 15 * delta
		move_and_slide()
		if phase_time >= 0.65:
			telegraph.visible = false
			if is_instance_valid(target) and absf(target.global_position.y - global_position.y) <= 1.5 and _distance_to(target.global_position) <= attack_range + 0.25:
				attack_landed.emit(self, target)
			cooldown = 2.0
			state = "patrol"
			phase_time = 0
		return
	var goal := home + (patrol_offset if patrol_goal else Vector3.ZERO)
	var is_chasing := false
	if is_instance_valid(target) and absf(target.global_position.y - global_position.y) <= 1.8 and _distance_to(target.global_position) <= detection_range and _distance_to_home(target.global_position) <= leash_range:
		goal = target.global_position
		is_chasing = true
		if _distance_to(goal) <= attack_range and cooldown <= 0:
			state = "windup"
			phase_time = 0
			telegraph.visible = true
			_play("Alert") # standing alert, not mislabeled as a strike
			return
	var direction := goal - global_position
	direction.y = 0
	if not is_chasing and direction.length() < 0.3:
		patrol_goal = not patrol_goal
		_play("Alert")
		velocity.x = 0; velocity.z = 0
	else:
		direction = direction.normalized()
		var current_speed := speed * (1.35 if is_chasing else 1.0)
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(direction.x, direction.z), minf(8.0 * delta, 1.0))
		_play("Running" if is_chasing else "Walking")
	# Do not voluntarily walk off island edges while pursuing the player.
	if Vector2(velocity.x, velocity.z).length() > 0.01:
		var ahead := global_position + Vector3(velocity.x, 0, velocity.z).normalized() * 0.5
		var ray := PhysicsRayQueryParameters3D.create(ahead + Vector3.UP * 0.35, ahead + Vector3.DOWN * 0.8, 1, [get_rid()])
		if get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			velocity.x = 0
			velocity.z = 0
			if not is_chasing: patrol_goal = not patrol_goal
	velocity.y -= 15 * delta
	move_and_slide()

func _distance_to(pos: Vector3) -> float:
	return Vector2(global_position.x - pos.x, global_position.z - pos.z).length()

func _distance_to_home(pos: Vector3) -> float:
	return Vector2(home.x - pos.x, home.z - pos.z).length()

func receive_damage(amount: int) -> void:
	if state == "dead" or state == "stagger" or disabled: return
	health = maxi(0, health - maxi(0, amount))
	telegraph.visible = false
	phase_time = 0
	if health == 0:
		state = "dead"
		collision_layer = 0
		collision_mask = 0
		velocity = Vector3.ZERO
		_play("Dead")
	else:
		state = "stagger"
		_play("Alert") # no hit-reaction clip is supplied

func preview_clip(key: String) -> void:
	if not clips.has(key): return
	preview_only = true
	telegraph.visible = false
	current_clip = ""
	player.stop()
	_play(key)
