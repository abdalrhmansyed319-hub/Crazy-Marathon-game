extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene = load("res://AnimationReview.tscn").instantiate()
	root.add_child(scene)
	await create_timer(0.3).timeout
	var actor = scene.get_node("PlayableToast")
	if not actor._enabled or actor.gameplay_state != "neutral":
		push_error("Review scene did not enter neutral")
		quit(1)
		return
	for entry in [[KEY_I, "idle_prototype"], [KEY_1, "walk"], [KEY_2, "run"], [KEY_3, "jump_start"], [KEY_4, "jump_loop"], [KEY_5, "landing"], [KEY_6, "basic_attack"]]:
		var clip: String = entry[1]
		var event := InputEventKey.new()
		event.keycode = entry[0]
		event.pressed = true
		scene._unhandled_input(event)
		if actor.animation.current_clip != clip:
			push_error("Review clip unavailable: " + clip)
			quit(1)
			return
	actor.preview_neutral()
	if actor.gameplay_state != "neutral":
		push_error("Review neutral failed")
		quit(1)
		return
	print("Animation review scene smoke passed (headless only)")
	quit(0)
