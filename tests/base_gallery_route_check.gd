extends SceneTree

const Harness = preload("res://scripts/organism_preview.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game := Harness.PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game._p81_preview = preload("res://scripts/campaign_3d_preview.gd").new()
	game.add_child(game._p81_preview)
	game._p81_preview.show_legend = false
	game.game_audio.set_enabled(false)
	game.game_audio.music_player.stop()
	game.game_audio.music_player.stream = null
	var args := OS.get_cmdline_user_args()
	assert(await game._new_world(int(args[1]) if args.size()>1 else 134027))
	await game._arrive_at_level_one()
	game.dev_mode = true
	game.revealed_mask.fill(1)
	var room: Dictionary = game.world.caves[game.world.entry]
	var base := game._biome_base_footprint(room)
	var anchor := (base[0]+base[2])*0.5
	print("BASE ", room.id, " ", base, " cell ", game.world.cell_size)
	assert(not game._segment_is_walkable(anchor,anchor,true))
	for offset in range(1,120):
		var point := anchor + Vector2.UP * offset
		if game._segment_is_walkable(point,point,true) and game._cave_at_position(point)==room.id:
			game.unit_position = point
			break
	print("PLAYER ",game.unit_position)
	game._focus_world_position(game.unit_position,6.0)
	game.ui_root.hide()
	game._p81_preview.set_active(true)
	for frame in 6:
		game._p81_preview.sync(game)
		game.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var tag := OS.get_cmdline_user_args()[0]
	root.get_texture().get_image().save_png("res://tmp/base_route_"+tag+".png")
	var total := 0
	var aligned := 0
	var blocked := 0
	var unsafe := 0
	for link in game.world.corridors:
		for id in [link.a,link.b]:
			var socket := game._v117_socket(link,id)
			var start: Vector2 = game.world.caves[id].position
			if not game._segment_is_walkable(start,start,true): start = game._arrival_point(id,link.id)
			game.unit_position = start
			var path := game._strict_gallery_path(id,link.id,Vector2.ZERO)
			total += 1
			if path.is_empty():
				blocked += 1
				continue
			var prev := start
			var centered := false
			for point in path:
				if not game._segment_is_walkable(prev,point,true):
					print("UNSAFE ",link.id," room ",id," ",prev," to ",point," mouth ",socket.center," start ",start)
					unsafe += 1
					break
				if point.is_equal_approx(socket.center) and prev.direction_to(point).dot(socket.outward)>0.999:
					aligned += 1
					centered = true
				prev = point
			if not centered: print("OFF ", link.id, " ", id, " ",socket.entry_inside," ",socket.center, " ",path.slice(0,5))
	print("ROUTES ", total," aligned ",aligned," blocked ",blocked," unsafe ",unsafe)
	assert(blocked == 0 and unsafe == 0)
	if args.size() == 1: assert(aligned == total)
	game.queue_free()
	await process_frame
	quit()
