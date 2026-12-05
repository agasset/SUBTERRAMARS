extends Node
## F2 obre/tanca la prova pixel art des de qualsevol pantalla normal.
const TEST_SCENE := "res://scenes/test_two_oxidized_rooms.tscn"
const PROCEDURAL_TEST_SCENE := "res://scenes/test_five_procedural_rooms.tscn"
const PREDEFINED_TEST_SCENE := "res://scenes/test_predefined_oxidized_room.tscn"
const NORMAL_SCENE := "res://scenes/main.tscn"

func _input(event: InputEvent) -> void:
    if not (event is InputEventKey and event.pressed and not event.echo):
        return
    var destination := ""
    var current := get_tree().current_scene
    var current_path := current.scene_file_path if current != null else ""
    if event.keycode == KEY_F8 and event.ctrl_pressed and not event.shift_pressed and not event.alt_pressed and not event.meta_pressed:
        destination = NORMAL_SCENE if current_path == PREDEFINED_TEST_SCENE else PREDEFINED_TEST_SCENE
    elif event.keycode == KEY_F2:
        destination = NORMAL_SCENE if current_path == PROCEDURAL_TEST_SCENE else PROCEDURAL_TEST_SCENE
    elif event.keycode == KEY_F7 and event.ctrl_pressed and event.shift_pressed and not event.alt_pressed and not event.meta_pressed:
        destination = NORMAL_SCENE if current_path == PROCEDURAL_TEST_SCENE else PROCEDURAL_TEST_SCENE
    if not destination.is_empty():
        if not ResourceLoader.exists(destination):
            push_warning("No s'ha trobat l'escena de test: " + destination)
            return
        get_viewport().set_input_as_handled()
        get_tree().call_deferred("change_scene_to_file", destination)
