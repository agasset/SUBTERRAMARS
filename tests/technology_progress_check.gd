extends SceneTree
const Rules = preload("res://scripts/campaign_rules.gd")

func _initialize():
	run.call_deferred()

func stock(game) -> Array:
	return [game.oxygen_cartridges, game.flashlight_spares, game.defence_state.weapon_batteries,
		game._beacons_remaining(), game.medkits, game._repair_kit_uses_left(), game._ladder_count()]

func run():
	var game := preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
	game.game_audio.music_player.stop()
	game.game_audio.music_player.stream = null
	game.known_martian_relics = {0:true,1:true,2:true,3:true}
	game.collected_martian_relics = {1:true}
	game.teleport_relic_analysis_done = true
	game.teleport_research_stage = game.TELEPORT_RESEARCH_PHASE_COUNT
	game.teleport_portals_installed = {1:true}
	game._clear_profile_progress()
	assert(await game._new_world(134027))
	game._refresh_martian_relic_catalog()
	assert(game.known_martian_relics.is_empty() and game.collected_martian_relics.is_empty())
	assert(game.teleport_research_stage == 0 and not game.teleport_relic_analysis_done)
	assert(game.teleport_portals_installed.is_empty() and not game._portal_research_frame.visible)
	assert("portals" in game._hidden_surface_services())
	assert(stock(game) == [1,1,1,1,1,1,1])
	assert(game.oxygen_seconds == game._oxygen_capacity() and game.flashlight_charge == game._helmet_battery_duration())
	for depth in range(1,21):
		assert(Rules.equipment_level_cap(depth) == mini(20,ceili(depth/3.0)*3) if depth <= 18 else Rules.equipment_level_cap(depth) == depth)
		game.deepest_reached = depth
		game._issue_starting_supplies()
		for value in stock(game):
			assert(value == [1,1,1,1,1,1,2,2,2,3,3,3,4,4,4,5,5,5,5,5][depth-1])
	assert(game.certified_equipment.is_empty())
	game.deepest_reached = 5
	game.current_level = 5
	game.surface_mode = false
	game._end_expedition("PROVA")
	await game._restart_after_death()
	assert(game._certificate_tier("ladder") == 0 and game._certificate_tier("repair_kit") == 0)
	assert(stock(game) == [1,1,1,1,1,1,1])
	game.deepest_reached = 7
	assert(stock(game) == [1,1,1,1,1,1,1])
	game.certified_equipment = {"oxygen_tank":3,"helmet_light":6,"weapon":9,"beacon":12,"medkit":15,"ladder":18,"repair_kit":6}
	game.deepest_reached = 20
	assert(await game._new_world(134028,true))
	assert(stock(game) == [5,5,5,5,5,5,5])
	game.ladder_uses_spent += 1
	game.repair_kit_uses_spent += 1
	game.medkits -= 1
	var saved := game._capture_saved_game()
	await game._restore_saved_game(saved)
	assert(stock(game) == [5,5,5,5,4,4,4])
	game.crafted_beacons = 1
	game._restore_supply_stock_format({"starting_rewards_depth":19})
	assert(game._beacons_remaining() == 4)
	for depth in [0,1,3,7,18,19,20,4,5]:
		game.deepest_reached = depth
		game._show_depth_rewards()
		assert(game.depth_reward_cards.get_child_count() == Rules.STARTS.filter(func(d): return d <= depth).size())
		if depth in [4,5]:
			assert(game.depth_reward_cards.get_child(1).get_child(0).get_child(0).text.ends_with("−4 … −6"))
		if depth != 5: game.rewards_dialog.hide()
	var row := game.depth_reward_cards.get_child(1).get_child(0)
	assert(game.depth_reward_record.text.ends_with("−5"))
	assert(game.depth_reward_cards.get_child(0).get_child(0).get_child(2).text.ends_with("× 1"))
	assert(row.get_child(2).text.ends_with("× 1"))
	assert(row.get_child(1).text == game.tr("Investigació fins al nivell %d") % 6)
	for i in 5: await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		shot.resize(1200,roundi(1200.0*shot.get_height()/shot.get_width()))
		shot.save_png("res://tmp/progress284.png")
	game.rewards_dialog.hide()
	print("TECHNOLOGY_PROGRESS_OK")
	game.queue_free()
	for i in 4: await process_frame
	quit()
