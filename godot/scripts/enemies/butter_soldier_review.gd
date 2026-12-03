extends Node3D
@onready var soldier = $ButterSoldier
@onready var container: VBoxContainer = $HUD/Panel/Rows
func _ready() -> void:
	soldier.preview_only = true
	for clip in ["Alert", "Walking", "Running", "Run_03", "Boxing_Practice", "Dead"]:
		var button := Button.new()
		button.text = clip
		button.disabled = not soldier.clips.has(clip)
		button.pressed.connect(soldier.preview_clip.bind(clip))
		container.add_child(button)
	var label := Label.new()
	label.text = "Source clips only • Boxing Practice is not used as an attack\nNo source Idle or hit reaction exists."
	container.add_child(label)
