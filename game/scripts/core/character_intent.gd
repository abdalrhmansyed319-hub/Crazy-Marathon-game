class_name CharacterIntent
extends RefCounted

var movement: Vector2 = Vector2.ZERO
var sprint_requested: bool = false
var jump_pressed: bool = false
var slide_pressed: bool = false
var shove_pressed: bool = false
var interact_pressed: bool = false


func clear_edge_actions() -> void:
	jump_pressed = false
	slide_pressed = false
	shove_pressed = false
	interact_pressed = false
