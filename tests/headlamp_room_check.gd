extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game = preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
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
	var samples := []
	game.flashlight_charge = 45.0
	game.flashlight_spares = 1
	game.explored_caves.erase(id)
	game._update_automatic_helmet_light(game.unit_position)
	game._update_flashlight_charge(1.0,game._helmet_free_room)
	assert(game.flashlight_on and game.flashlight_charge < 45.0)
	var charge: float = game.flashlight_charge
	var integrity: float = game.helmet_integrity
	game.explored_caves[id] = true
	game._update_automatic_helmet_light(game.unit_position)
	game._update_flashlight_charge(120.0,game._helmet_free_room)
	assert(game.flashlight_on and game.flashlight_charge == charge)
	assert(game.flashlight_spares == 1 and game.helmet_integrity == integrity)
	for enabled in [false,true]:
		game._set_helmet_light(enabled)
		game._update_automatic_helmet_light(game.unit_position)
		assert(game.flashlight_on == enabled)
		for i in 5:
			preview.sync(game)
			game.queue_redraw()
			await process_frame
		await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		shot.save_png("res://tmp/beam_%s.png" % enabled)
		var point: Vector2 = game._world_to_screen(game.unit_position)
		var scale := Vector2(shot.get_size()) / root.get_visible_rect().size
		var total := 0.0
		for x in range(90,330,3):
			for y in range(-48,48,3):
				var pixel := Vector2i((point + Vector2(-x,y))*scale)
				total += shot.get_pixelv(pixel).get_luminance()
		samples.append(total/2560.0)
		print("BEAM ",enabled," mean=",samples.back()," radius=",game._flashlight_radius()," center=",point)
	assert(samples[1] > samples[0]*1.3)
	# Turning in place must refresh the sprite mask even outside the near fill.
	var axis := Vector2(1,0.28).normalized()
	var rock: Vector2 = game.unit_position+axis*32.0
	var foot: Vector2 = game._world_to_screen(rock)
	var targets: Array[Dictionary] = [{"room_id":id,"flat":rock,"screen_foot":foot,
		"screen_rect":Rect2(foot-Vector2(45,90),Vector2(90,90)),"upright":true,"light_from_scene":true}]
	var levels := []
	for facing in [-axis,axis]:
		game.explorer_facing = facing
		for i in 3:
			preview.sync(game)
			game.queue_redraw()
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/beam_rock_%d.png" % levels.size())
		# Isolate the headlamp from any entrance beam crossing this probe.
		var mouths: int = preview.mouth_sent
		var lamps: int = preview.lamp_sent
		preview.mouth_sent = 0
		preview.lamp_sent = 0
		preview.sync_prop_clip(game,targets,game.zoom_level)
		preview.mouth_sent = mouths
		preview.lamp_sent = lamps
		var mask: Image = preview.prop_clip_texture.get_image()
		var pixel := Vector2i((foot-Vector2(0,45))*Vector2(mask.get_size())/root.get_visible_rect().size)
		levels.append(mask.get_pixelv(pixel).a)
	print("ROCK_BEAM ",levels)
	assert(levels[1] > levels[0]+0.5)
	game.explored_caves.erase(id)
	game._update_automatic_helmet_light(game.unit_position)
	game._update_flashlight_charge(1.0,game._helmet_free_room)
	assert(game.flashlight_charge < charge)
	print("FREE_ROOM_BEAM_OK")
	game.queue_free()
	for i in 4: await process_frame
	quit()
