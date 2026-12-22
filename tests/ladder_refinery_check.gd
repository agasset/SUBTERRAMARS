extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game := preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
	game._clear_profile_progress()
	assert(await game._new_world(134027))
	game.deepest_reached = 5
	game.supply_tiers["ladder"] = 3
	game._issue_starting_supplies()
	assert(game._ladder_count() == 1 and game._ladder_uses_left() == 4)
	game._use_ladder()
	var saved := game._capture_saved_game()
	game._use_ladder()
	await game._restore_saved_game(saved)
	assert(game._ladder_count() == 1 and game._ladder_uses_left() == 3)
	for i in 3: game._use_ladder()
	assert(game._ladder_count() == 0 and game._ladder_uses_left() == 0)
	saved.erase("ladder_wear")
	saved.ladder_uses_spent = 3
	await game._restore_saved_game(saved)
	assert(game._ladder_count() == 1 and game._ladder_uses_left() == 4)
	print("LADDER_OK")
	game.surface_mode = true
	game.materials_in_pack = 2
	game.profile_storage = Vector4i(4,3,7,0)
	game._convert_minerals(0,1,1)
	assert(game.materials_in_pack == 0 and game.quartz_in_pack == 1 and game.profile_storage.x == 3)
	game.materials_in_pack = game._backpack_free_space()
	game.profile_storage.x = game._storage_capacity() - 10
	assert(game._refinery_plan(1,0,1).error != "")
	game.profile_storage.x -= 1
	game._convert_minerals(1,0,1)
	assert(game.quartz_in_pack == 0 and game._storage_used() == game._storage_capacity())
	assert(game._backpack_free_space() == 0)
	game._convert_minerals(1,2,1)
	assert(game.profile_storage.y == 1 and game.profile_storage.z == 8)
	assert(game._refinery_plan(2,0,1).error != "")
	game.materials_in_pack = 0
	game.magnetite_in_pack = 1
	game._convert_minerals(2,0,1)
	assert(game.magnetite_in_pack == 0 and game.materials_in_pack == 4)
	game._convert_minerals(2,1,1)
	assert(game.profile_storage.z == 7 and game.quartz_in_pack == 2)
	game._convert_minerals(1,0,2)
	assert(game.quartz_in_pack == 0 and game.materials_in_pack == 8)
	game.materials_in_pack = 2
	game._open_mineral_refinery()
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	if DisplayServer.get_name() != "headless":
		root.get_texture().get_image().save_png("res://tmp/refinery_check.png")
	print("REFINERY_OK")
	game.queue_free()
	for i in 3: await process_frame
	quit()
