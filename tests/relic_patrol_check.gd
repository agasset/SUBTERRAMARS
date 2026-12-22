extends SceneTree

const Relics = preload("res://scripts/martian_relics.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game = preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.hide()
	game.ui_root.hide()
	var preview = preload("res://scripts/campaign_3d_preview.gd").new()
	game._p81_preview = preview
	game.add_child(preview)
	preview.show_legend = false
	game.game_audio.set_enabled(false)
	game._clear_profile_progress()
	assert(await game._new_world(134027))
	await game._descend_to_level_one()
	for depth in range(1,5):
		if depth > 1: await game._change_underground_level(depth,-1)
		print("DEPTH ",game.current_level," relic ",game.world.get("martian_relics_v1")," enemies ",game.world.get("predators_v1",{}).keys()," fauna ",game.fauna_sites.size())
		assert(game.current_level == depth and game.world.martian_relics_v1.size() == 1)
		var relic: Dictionary = game.world.martian_relics_v1[0]
		assert(relic.id == depth-1 and Relics._safe(game,game.world.caves[relic.cave_id],relic.position,[],true))
		if OS.get_cmdline_user_args().has("--shots"):
			game.show()
			game._p81_enabled = true
			game.analysis_mode = true
			game.current_cave_id = relic.cave_id
			game.selected_cave = relic.cave_id
			game.explored_caves[relic.cave_id] = true
			game.revealed_mask.fill(1)
			game.unit_position = relic.position + Vector2(32,0)
			game.explorer_facing = Vector2.LEFT
			game._set_helmet_light(true)
			game.zoom_level = 7.0
			game._focus_world_position(relic.position,game.zoom_level)
			await preview.prepare_stratum(game,relic.cave_id)
			preview.set_active(true)
			game._p94_sync_fog()
			for i in 6:
				preview.sync(game)
				game.queue_redraw()
				await process_frame
			await RenderingServer.frame_post_draw
			var shot := root.get_texture().get_image()
			shot.resize(720,450)
			shot.save_png("res://tmp/placement%d.png"%depth)
			preview.set_active(false)
			game.hide()
			game.current_cave_id = game.world.entry
			game.unit_position = game.world.caves[game.world.entry].position
		var actors: Dictionary = game.world.predators_v1
		var movers := []
		for actor in actors.values():
			if actor.has("roam_left"): movers.append(actor)
		var crossed := {}
		for step in range(900):
			game.defence_system._tick_predator_travel(game,actors,game.world.entry,0.1)
			for i in movers.size():
				if movers[i].has("previous_room") and movers[i].previous_room != movers[i].cave_id: crossed[i] = true
			if crossed.size() == 2: break
		print("PATROLS ",movers.size()," crossed ",crossed.size())
		assert(movers.size() == 2 and crossed.size() == 2)
		var rock: Dictionary = game.world.solid_room_rocks_v1[0]
		relic.position = rock.position
		relic.cave_id = rock.cave_id
		game.world.erase(Relics.CLEARANCE)
		game.world.martian_relics_clearance_v2 = true
		await game._ensure_martian_relics()
		assert(relic.position != rock.position and Relics._clear_of_rocks(game,game.world.caves[relic.cave_id],relic.position,true))
		var migrated: Vector2 = relic.position
		await game._ensure_martian_relics()
		assert(relic.position == migrated)
		print("RELIC_MIGRATION_OK ",depth)
	for depth in range(2,21):
		assert(game.defence_system.stats(depth).hp > game.defence_system.stats(depth-1).hp)
	print("DEPTH_SCALING_OK")
	game.queue_free()
	for i in 4: await process_frame
	quit()
