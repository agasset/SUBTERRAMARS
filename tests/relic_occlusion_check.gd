extends SceneTree

const Preview = preload("res://scripts/organism_preview.gd")
class Probe extends Preview.PreviewGame:
	var faded := false
	var original := false
	func _rock_relic_alpha(box: Rect2) -> float:
		var alpha := super._rock_relic_alpha(box)
		if alpha < 0.9: faded = true
		return 1.0 if original else alpha
	func _save_active_profile() -> bool:
		return true

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game = Probe.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
	game.game_audio.music_player.stop()
	game.game_audio.music_player.stream = null
	var preview = preload("res://scripts/campaign_3d_preview.gd").new()
	game._p81_preview = preview
	game.add_child(preview)
	preview.show_legend = false
	assert(await game._new_world(134027))
	game.ui_root.hide()
	game.current_level = 1
	game.surface_mode = false
	game.analysis_mode = true
	game._p81_enabled = true
	game._ensure_solid_room_rocks()
	game.world["drone_lit_rooms"] = {}
	game.revealed_mask.fill(1)
	var id := 3
	game.current_cave_id = id
	game.selected_cave = id
	game.explored_caves[id] = true
	game.unit_position = game.world.caves[id].position
	game.explorer_facing = Vector2.LEFT
	game.zoom_level = 10.0
	game._focus_world_position(game.unit_position,game.zoom_level)
	await preview.prepare_stratum(game,id)
	preview.set_active(true)
	game._p94_sync_fog()
	var point: Vector2 = game.unit_position + Vector2(22,0)
	game.world.martian_relics_v1 = [{"id":0,"position":point,"cave_id":id}]
	game.world.solid_room_rocks_v1.append({"position":point+Vector2(0,12),"cave_id":id,"visual_radius":12.0,"radius":6.0,"variant":0,"oxide_art_v4":"res://assets/sprites/environment_hd/oxidized/rock_07.png","rock_visible_width_v3":30.0})
	game._set_helmet_light(true)
	game.explorer_facing = Vector2.RIGHT
	for mode in ["before","visible","collected"]:
		game.original = mode == "before"
		if mode == "collected":
			assert(game._try_collect_martian_relic(game._world_to_screen(point)))
			assert(game.collected_martian_relics.get(0,false))
		game.faded = false
		for i in 6:
			preview.sync(game)
			game.queue_redraw()
			await process_frame
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			var shot := root.get_texture().get_image()
			shot.resize(1440,roundi(1440.0*shot.get_height()/shot.get_width()))
			shot.save_png("res://tmp/relic420_"+mode+".png")
		print(mode," faded=",game.faded)
		assert(game.faded == (mode != "collected"))
	game.queue_free()
	for i in 5: await process_frame
	quit()
