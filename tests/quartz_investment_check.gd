extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game := preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
	assert(await game._new_world(134027))
	game._enter_surface_base()
	for frame in 5: await process_frame
	game.deepest_reached = 18
	game._open_inventory_tab(4)
	await process_frame
	var ui: Dictionary = game.technology_research_rows.suit.resources.quartz
	for scenario in [[11,0,1,35,2],[11,1,0,36,1],[17,0,3,33,3],[17,0,1,0,1]]:
		var level: int = scenario[0]
		var paid: int = scenario[1]
		var amount: int = scenario[4]
		game.quartz_in_pack = scenario[2]
		game.profile_storage.y = scenario[3]
		game.permanent_technology_progress["suit"] = {}
		game.permanent_technology_minerals["suit"] = {}
		for i in range(2,level+1):
			game.permanent_technology_progress.suit[str(i)] = game._technology_cost(i)
			var minerals := {}
			for mineral in ["iron","quartz","magnetite"]:
				minerals[mineral] = game._technology_mineral_cost(i,mineral)
			game.permanent_technology_minerals.suit[str(i)] = minerals
		game.permanent_technology_minerals.suit[str(level)].quartz = paid
		game._refresh_permanent_technology_tab()
		assert(not ui.button.disabled and ui.button.text == "Invertir %d" % amount)
		ui.button.pressed.emit()
		assert(game._technology_mineral_paid("suit",level,"quartz") == paid+amount)
		assert(game.quartz_in_pack+game.profile_storage.y == scenario[2]+scenario[3]-amount)
		assert(game._technology_unlocked("suit",level) == (amount+paid == game._technology_mineral_cost(level,"quartz")))
		if scenario[3] == 0: assert(ui.button.disabled)
		game._undo_research_action()
		assert(game.quartz_in_pack == scenario[2] and game.profile_storage.y == scenario[3])
		assert(game._technology_mineral_paid("suit",level,"quartz") == paid)
		print("QUARTZ OK ",scenario)
	game.inventory_window.hide()
	game.queue_free()
	for frame in 5: await process_frame
	quit()
