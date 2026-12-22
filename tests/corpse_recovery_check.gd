extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game = preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	assert(await game._new_world(134027))
	game.hide()
	game.surface_mode = false
	game.current_level = 1
	game.unit_position = game.world.caves[0].position
	game.revealed_mask.fill(1)
	game.materials_in_pack = 7
	game.quartz_in_pack = 4
	game.magnetite_in_pack = 1
	game.suit_tier = 5
	game.mining_tool = 3
	game.equipped_boots = 2
	game.boots_integrity = 93
	game.defence_state.weapon_tier = 3
	game.defence_state.shield_tier = 2
	for id in game.SUPPLY_UPGRADES:
		if id != "oxygen_reserve": game.supply_tiers[id] = 2
	game.owned_modifiers["boots_ice"] = true
	game.equipped_modifiers["botes"] = "boots_ice"
	game._record_dead_explorer()
	var record: Dictionary = game.death_corpses_by_biome[1]
	record.research_points = 9
	var uid: int = record.id
	game.world.dead_explorer_v1 = {"id":uid,"biome":1,"position":game.unit_position}
	game.suit_tier = 2
	game.mining_tool = 6
	game.boots_integrity = 43
	game.defence_state.weapon_tier = 1
	game.defence_state.shield_tier = 0
	game.supply_tiers.oxygen_tank = 0
	game.owned_modifiers.erase("boots_ice")
	game.equipped_modifiers.erase("botes")
	game.materials_in_pack = 0
	game.quartz_in_pack = 0
	game.magnetite_in_pack = 0
	var research: int = game.run_storage_research_delta
	var pos: Vector2 = game.unit_position
	game.unit_position += Vector2(50,0)
	game._open_dead_corpse_details()
	assert(game.dead_corpse_details.choices.is_empty())
	game.dead_corpse_details.hide()
	game._recover_corpse_items(uid,["iron"])
	assert(game.materials_in_pack == 0)
	game.unit_position = pos
	assert(game._try_recover_dead_explorer(game._dead_explorer_hit_rect(game.world.dead_explorer_v1).get_center()))
	var dialog = game.dead_corpse_details
	assert(dialog.collect.disabled)
	dialog._recommend()
	assert(dialog._selected().has("suit") and not dialog._selected().has("mining") and dialog._selected().has("boots"))
	for key in dialog.choices:
		dialog.choices[key].button_pressed = key in ["suit","boots","iron","weapon","oxygen_tank"]
	dialog._refresh()
	for n in range(5): await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/corpse216.png")
	dialog.collect.pressed.emit()
	assert(game.materials_in_pack == 7 and game.quartz_in_pack == 0 and game.run_storage_research_delta == research)
	assert(game.suit_tier == 5 and game.boots_integrity == 93 and game.mining_tool == 6)
	assert(game.defence_state.weapon_tier == 3 and game.defence_state.shield_tier == 0)
	assert(game.supply_tiers.oxygen_tank == 2 and not game.owned_modifiers.has("boots_ice"))
	var saved: Dictionary = game._capture_saved_game()
	assert(saved.death_corpses_by_biome[1].iron == 0 and not saved.death_corpses_by_biome[1].equipment.has("suit_tier"))
	assert(game._valid_saved_game(saved))
	game.death_corpses_by_biome.clear()
	game._restore_saved_game(saved)
	assert(game.death_corpses_by_biome[1].id == uid)
	game._update_dead_corpse_notice()
	game._open_dead_corpse_details()
	dialog = game.dead_corpse_details
	for id in ["suit","boots","iron","weapon","oxygen_tank"]: assert(not dialog.choices.has(id))
	assert(dialog.choices.has("shield") and dialog.choices.has("mining"))
	dialog._submit(game,uid,true)
	game._recover_corpse_items(uid,["iron","quartz","research_points"])
	assert(game.materials_in_pack == 7 and game.quartz_in_pack == 4 and game.magnetite_in_pack == 1)
	assert(game.run_storage_research_delta == research+9 and game.mining_tool == 6)
	assert(game.defence_state.shield_tier == 2 and game.owned_modifiers.has("boots_ice"))
	assert(not game.world.has("dead_explorer_v1") and not game.death_corpses_by_biome.has(1))
	for n in range(5): await process_frame
	print("CORPSE_RECOVERY_OK")
	game.queue_free()
	for n in range(4): await process_frame
	quit()
