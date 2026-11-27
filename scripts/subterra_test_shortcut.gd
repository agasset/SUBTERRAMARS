extends Node
## F2 obre/tanca la prova de les dues coves des de qualsevol pantalla normal.
const TEST_SCENE := "res://scenes/test_two_oxidized_rooms.tscn"
const NORMAL_SCENE := "res://scenes/main.tscn"

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F2:
        var current := get_tree().current_scene
        var in_test: bool = current != null and current.scene_file_path == TEST_SCENE
        get_viewport().set_input_as_handled()
        get_tree().call_deferred("change_scene_to_file", NORMAL_SCENE if in_test else TEST_SCENE)
