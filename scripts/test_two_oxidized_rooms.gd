extends Node2D

func _ready() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://scenes/test_five_procedural_rooms.tscn")
