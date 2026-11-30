extends SceneTree
## Staged visual review of the real installation panel; never saves a profile.
func _initialize() -> void:
	call_deferred("preview")
func preview() -> void:
	change_scene_to_file("res://scenes/test_five_procedural_rooms.tscn")
	for i in range(35): await process_frame
	var scene = current_scene
	scene.set_process(false)
	if OS.get_cmdline_user_args().has("--production"):
		scene._procedural_gallery_test=false
	for corridor in scene.world.corridors:
		if not scene.completed_gallery_traces.has(corridor.id): continue
		var lamps: Array = scene._gallery_light_sites(corridor)
		if lamps.is_empty(): continue
		var lamp: Dictionary = lamps[lamps.size()/2]
		scene.unit_position=lamp.position
		scene.current_cave_id=-1
		scene.inspection_corridor_id=corridor.id
		scene.isometric_passage_id=corridor.id
		scene.zoom_level=8.0
		scene._focus_world_position(scene.unit_position,8.0)
		if OS.get_cmdline_user_args().has("--installed"):
			scene.queue_redraw()
			return
		scene.completed_gallery_traces.erase(corridor.id)
		var job := lamp.duplicate()
		job["stop"]=lamp.position
		job["corridor_id"]=int(corridor.id)
		scene.moving=true
		scene._begin_gallery_light_install(job)
		scene._tick_gallery_light_install(0.32)
		scene.queue_redraw()
		return
