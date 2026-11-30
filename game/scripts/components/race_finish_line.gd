class_name RaceFinishLine
extends Area3D

@export var race_session: RaceSession


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if race_session == null:
		push_error("RaceFinishLine requires an explicit RaceSession reference")


func _on_body_entered(body: Node3D) -> void:
	if race_session == null:
		return
	race_session.try_finish(body)
