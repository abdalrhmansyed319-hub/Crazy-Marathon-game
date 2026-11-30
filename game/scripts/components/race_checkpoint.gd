class_name RaceCheckpoint
extends Area3D

signal checkpoint_reached(checkpoint_id: StringName)

@export var checkpoint_id: StringName = &"checkpoint"
@export var spawn_marker: Marker3D

var _activated: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	var runner := body as RunnerMotor
	if runner == null or spawn_marker == null:
		return
	runner.set_checkpoint(spawn_marker.global_transform)
	if not _activated:
		_activated = true
		checkpoint_reached.emit(checkpoint_id)
