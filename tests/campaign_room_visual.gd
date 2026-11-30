extends SceneTree
## Isolated production renderer review. No profile load/save.
func _initialize() -> void:
	call_deferred("preview")
func preview() -> void:
	change_scene_to_file("res://scenes/test_five_procedural_rooms.tscn")
	for i in range(40): await process_frame
	var scene = current_scene
	scene.set_process(false)
	scene._procedural_gallery_test=false
	if OS.get_cmdline_user_args().has("--biome-four"): scene.current_level=4
	scene._joined_room_wall_data.clear()
	for view in scene._joined_room_wall_views.values():
		if is_instance_valid(view): view.queue_free()
	scene._joined_room_wall_views.clear()
	scene.selected_cave=scene._procedural_test_room_order[1 if OS.get_cmdline_user_args().has("--room-two") else 4]
	scene.current_cave_id=scene.selected_cave
	scene.unit_position=scene.world.caves[scene.selected_cave].position
	scene.zoom_level=8.0 if OS.get_cmdline_user_args().has("--explorer-closeup") else 4.0
	scene._focus_world_position(scene.unit_position,scene.zoom_level)
	scene.queue_redraw()
