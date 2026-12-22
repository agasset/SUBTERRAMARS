extends SceneTree

const Harness = preload("res://scripts/organism_preview.gd")

func _initialize() -> void:
	_run.call_deferred()

func _summary(game) -> String:
	var lines := PackedStringArray()
	for label in game._transfer_summary.find_children("*","Label",true,false):
		lines.append(label.text)
	return "\n".join(lines)

func _run() -> void:
	root.size = Vector2i(1440, 900)
	var game = Harness.PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
	game._clear_profile_progress()
	assert(await game._new_world(134027))
	await process_frame
	var art = game.surface_base_art
	art._prepare_base_images()
	assert(game._hidden_surface_services().has("relics") and game._hidden_surface_services().has("portals"))
	for sample in [0, 1, 2]:
		assert(art.LANDSCAPES[art.landscape_index(sample)].get_width() > 0)
		art._prepare_rocks(sample)
		var layout := [art.terrain_focus, art.terrain_zoom, art.rocks.duplicate(true)]
		art._prepare_rocks(sample + 1)
		art._prepare_rocks(sample)
		assert(layout == [art.terrain_focus, art.terrain_zoom, art.rocks])
	game.base_facility_levels.refinery = 2
	game.base_facility_levels.storage = 4
	game.profile_storage = Vector4i(8, 3, 2, 5)
	game.known_martian_relics[0] = true
	game.collected_martian_relics[0] = true
	game.teleport_relic_analysis_done = true
	game.teleport_research_stage = game.TELEPORT_RESEARCH_PHASE_COUNT
	game.teleport_portals_installed[1] = true
	assert(game._hidden_surface_services().is_empty())
	var hatch: Vector2 = game._surface_hatch_center()
	for scale in [0.55, game._surface_art_scale(), 1.5, 2.2]:
		var area: Rect2 = art._shuttle_area(hatch, scale)
		assert(art.module_action_at(area.get_center(), hatch, scale) == "transfer")
		assert(art.module_action_at(area.position, hatch, scale) != "transfer")
		assert(art.module_action_at(art._label_rect(art.TRANSFER, hatch, scale).get_center(), hatch, scale) == "transfer")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = art._shuttle_area(hatch, game._surface_art_scale()).get_center()
	assert(not game._over_ui(click.position))
	game._input(click)
	assert(game.restart_run_dialog.visible)
	var warning := "Un cop abandonis el sector, ja no podràs recuperar el material que hi deixis."
	assert(_summary(game).contains(warning))
	assert(_summary(game).contains("Cap peça perdrà nivell."))
	game.restart_run_dialog.hide()
	game.restart_run_dialog.canceled.emit()
	await process_frame
	assert(game.seed_value == 134027 and not game.profiles_dialog.visible and game._transfer_seed == -1)
	# Desament anterior al 182 i dues morts seguides abans del trasllat.
	game.expedition_record.erase("surface_seed")
	art._prepare_rocks(game.seed_value)
	var original_rocks: Array = art.rocks.duplicate(true)
	var original_focus: Vector2 = art.terrain_focus
	for i in range(2):
		var before: int = game.seed_value
		game._end_expedition("Prova de superfície")
		await game._restart_after_death()
		assert(game.seed_value != before and game._surface_seed() == 134027)
		var snapshot: Dictionary = game._capture_saved_game().duplicate(true)
		art._prepare_rocks(game.seed_value)
		game._restore_saved_game(snapshot)
		await process_frame
		assert(game._surface_seed() == 134027)
		assert(art.decoration_seed == 134027 and art.rocks == original_rocks and art.terrain_focus == original_focus)
	print("PATCH_182_DEATH_OK")
	assert(game.death_corpses_by_biome.size() == 1)
	game.current_level = 4
	game._record_dead_explorer()
	game.current_level = 0
	var pending: Dictionary = game.death_corpses_by_biome.duplicate(true)
	assert(pending.size() == 2)
	game._input(click)
	assert(_summary(game).contains(warning))
	game.restart_run_dialog.hide()
	game.restart_run_dialog.canceled.emit()
	await process_frame
	assert(game.death_corpses_by_biome == pending)
	game.teleport_portals_installed[1] = true
	game.collected_martian_relics[0] = true
	game._input(click)
	var target: int = game._transfer_seed
	var sector: String = game._sector_name(target)
	assert(target >= 0 and sector != game._sector_name(134027))
	assert(art.landscape_index(target) != art.landscape_index(game._surface_seed()))
	assert(_summary(game).contains(game._sector_name(134027)))
	assert(_summary(game).contains(sector))
	game.restart_run_dialog.hide()
	await game._restart_current_run()
	assert(game.death_corpses_by_biome.is_empty())
	assert(game.seed_value == target and game.surface_mode)
	assert(game._surface_seed() == target)
	assert(game.action_notice_detail.text.contains("drons logístics"))
	assert(game.base_facility_levels.refinery == 2 and game.base_facility_levels.storage == 4)
	assert(game.profile_storage == Vector4i(8, 3, 2, 5))
	assert(game._hidden_surface_services().is_empty() and game._surface_portal_art_state() == 2)
	assert(game.teleport_portals_installed.is_empty() and game.collected_martian_relics.is_empty())
	assert(game.known_martian_relics.has(0) and game.teleport_relic_analysis_done)
	assert(game.teleport_research_stage == game.TELEPORT_RESEARCH_PHASE_COUNT)
	art._prepare_rocks(target)
	var focus: Vector2 = art.terrain_focus
	var saved: Dictionary = game._capture_saved_game().duplicate(true)
	game._restore_saved_game(saved)
	await process_frame
	assert(game.death_corpses_by_biome.is_empty())
	print("PATCH_183_RECOVERY_OK")
	assert(game.seed_value == target and art.terrain_focus == focus and game._hidden_surface_services().is_empty())
	assert(game.base_facility_levels.storage == 4 and game.base_facility_levels.refinery == 2)
	assert(game.profile_storage == Vector4i(8, 3, 2, 5))
	print("PATCH_181_BASE_OK")
	game._show_expedition_history()
	assert(game.history_text.text.contains(sector) and game.history_text.text.contains(game._sector_name(134027)))
	assert(game.history_text.text.count(game._sector_name(134027)) == 3)
	game.history_dialog.hide()
	print("PATCH_180_TRANSFER_OK ", sector, " ", art.SHUTTLE_SOURCE)
	var wear := {"suit_integrity":31.0, "helmet_integrity":42.0, "boots_integrity":65.0,
		"oxygen_tank_integrity":17.0, "mining_tool_integrity":0.0, "bio_scanner_integrity":11.0,
		"backpack_integrity":45.0, "supply_drone_integrity":21.0}
	for field in wear: game.set(field, wear[field])
	game.defence_state.weapon_integrity = 37.0
	game.suit_leak_active = true
	game.equipment_faults = {"mineria":true, "diposit":true}
	game.equipment_incident_seconds = 123.0
	for space in [20, 6, 0]:
		game.profile_storage = Vector4i(game._storage_capacity()-space,0,0,0)
		var before_storage: Vector4i = game.profile_storage
		game.materials_in_pack = 4
		game.quartz_in_pack = 3
		game.magnetite_in_pack = 2
		game.run_storage_research_delta = 6
		game.equipment_research_spent = 1
		assert(game._research_points() == 5)
		game._transfer_seed = game._next_expedition_seed()
		await game._restart_current_run()
		game._restore_saved_game(game._capture_saved_game().duplicate(true))
		await process_frame
		var deposit: Vector4i = game.profile_storage - before_storage
		assert(deposit == {20:Vector4i(4,3,2,5),6:Vector4i(4,2,0,0),0:Vector4i.ZERO}[space])
		var pack := Vector4i(game.materials_in_pack, game.quartz_in_pack, game.magnetite_in_pack, game._research_points())
		assert(pack + deposit == Vector4i(4,3,2,5))
		for field in wear: assert(game.get(field) == wear[field])
		assert(game.defence_state.weapon_integrity == 37.0 and game.suit_leak_active)
		assert(game.equipment_faults == {"mineria":true, "diposit":true})
		assert(game.equipment_incident_seconds == 123.0)
	game.expedition_record.outcome = "Mort"
	await game._restart_after_death()
	for field in wear: assert(game.get(field) == 100.0)
	assert(game.defence_state.weapon_integrity == 100.0 and not game.suit_leak_active)
	assert(game.equipment_faults.is_empty() and game._backpack_load() == 0)
	print("TRANSFER_CARGO_WEAR_OK")
	game.suit_tier = 4
	game.equipped_boots = 4
	game.bio_scanner_tier = 7
	game.mining_tool = 7
	game.materials_in_pack = 3
	game.profile_storage = Vector4i(game._storage_capacity()-28,0,0,0)
	game._confirm_run_restart()
	var plan: Dictionary = game._transfer_plan()
	assert(plan.changes == {"suit":Vector2i(5,3),"boots":Vector2i(5,3),"bio_scanner":Vector2i(8,6),"mining":Vector2i(8,6)})
	assert(plan.recovered == Vector3i(24,1,0) and plan.lost == Vector3i(0,0,1))
	assert(_summary(game).contains("Vestit espacial") and _summary(game).contains("24 Ferro"))
	assert(_summary(game).contains("Perdràs per falta d’espai"))
	assert(game.suit_tier == 4 and game._storage_used() == game._storage_capacity()-28)
	game.restart_run_dialog.hide()
	await game._restart_current_run()
	assert(game.suit_tier == 2 and game.equipped_boots == 2)
	assert(game.bio_scanner_tier == 5 and game.mining_tool == 5)
	assert(game.profile_storage == Vector4i(game._storage_capacity()-1,1,0,0))
	print("TRANSFER_PREVIEW_OK")
	game.queue_free()
	await process_frame
	quit()
