extends SceneTree
## Read-only copy of the current save, with all profile writes disabled.
const Main=preload("res://scenes/main.tscn")
const Store=preload("res://scripts/local_save_store.gd")
func _initialize() -> void: call_deferred("check")
func check() -> void:
	var scene=Main.instantiate()
	scene._isolated_campaign_preview=true
	root.add_child(scene)
	current_scene=scene
	while scene.world.is_empty() or scene._generation_busy: await process_frame
	scene.set_process(false)
	var profile:=Store.read_profile(Store.active_slot(),scene._valid_saved_game)
	assert(not profile.is_empty(),"A valid read-only save is required")
	scene._restore_saved_game(profile.game.duplicate(true))
	scene._ensure_solid_room_rocks()
	scene.set_process(false)
	scene.death_dialog.hide()
	scene.victory_dialog.hide()
	paused=false
	scene.discovery_dialog.hide()
	scene.achievement_toast.hide()
	var known: Array=scene.completed_gallery_traces.keys()
	assert(not known.is_empty())
	var corridor: Dictionary=scene._corridor_by_id(int(known[-1]))
	var focus: Vector2=(Vector2(corridor.exit_a)+Vector2(corridor.exit_b))*0.5
	scene._focus_world_position(focus,2.4)
	var before:=hash([scene.world,scene.revealed_mask,scene.discovered_exits,scene.completed_gallery_traces,scene.unit_position])
	scene.queue_redraw()
	for frame in range(15): await process_frame
	assert(before==hash([scene.world,scene.revealed_mask,scene.discovered_exits,scene.completed_gallery_traces,scene.unit_position]))
	if OS.get_cmdline_user_args().has("--no-cutaways"):
		for painter in scene._scenery_image_nodes:
			if is_instance_valid(painter): painter.material.set_shader_parameter("mask_count",0)
	if OS.get_cmdline_user_args().has("--no-fog"):
		for child in scene.get_children():
			if child.get_script()==preload("res://scripts/cave_lighting.gd"): child.hide()
	assert(not scene._save_active_profile())
	print("LIVE_SAVE_VISUAL_OK read-only snapshot; room/route/discovery unchanged; profile writes blocked")
	if not OS.get_cmdline_user_args().has("--visual"):
		scene.game_audio.set_process(false)
		for player in scene.find_children("*","AudioStreamPlayer",true,false):
			player.stop()
			player.stream = null
		await create_timer(0.3).timeout
		scene.queue_free()
		await create_timer(0.3).timeout
		quit()
