extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game := preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game._p81_preview = preload("res://scripts/campaign_3d_preview.gd").new()
	game.add_child(game._p81_preview)
	game.game_audio.set_enabled(false)
	game.game_audio.music_player.stop()
	game.game_audio.music_player.stream = null
	assert(await game._new_world(134027))
	game.surface_mode = false
	game.current_level = 4
	game.current_cave_id = game.world.entry
	game.unit_position = game.world.caves[game.world.entry].position
	game.visited_caves[game.world.entry] = true
	game.materials_in_pack = 2
	game.quartz_in_pack = 1
	game.run_storage_research_delta = 1
	game.known_martian_relics = {0:true,1:true,2:true,3:true}
	assert(game._portal_install_blocker(4) == "Completa primer la investigació")
	game.teleport_research_stage = game.TELEPORT_RESEARCH_PHASE_COUNT
	game.teleport_relic_analysis_done = true
	game.surface_mode = true
	game.current_level = 0
	game.known_martian_relics[4] = true
	game.teleport_portals_installed = {7:true}
	game._open_teleport_console()
	await _capture("surface")
	assert(game.teleport_next_portal.get_line_count() == 1)
	assert(game.teleport_next_portal.text.contains("3 relíquies"))
	assert(game.teleport_console_window.size.y < 650)
	game.teleport_console_window.hide()
	game.teleport_portals_installed.clear()
	game.known_martian_relics.erase(4)
	game.current_level = 4
	game.surface_mode = false
	assert(game._next_portal_hint(7,1).contains("1 relíquia"))
	assert(game._next_portal_hint(8,1).contains("desbloquejat"))
	assert(game._next_portal_hint(20,5) == "Límit de portals assolit")
	game._open_biome_base_menu()
	assert(game.biome_portals_button.visible)
	game.biome_base_menu.custom_action.emit(&"portals")
	assert(game.teleport_console_window.visible)
	game.teleport_destination_select.select(game.teleport_destination_select.get_item_index(4))
	game._refresh_teleport_console(false)
	assert(not game.teleport_buy_button.disabled)
	assert(not game.teleport_console_status.text.contains("Disponible a la base de superfície"))
	for depth in game.DEPTH_ZONE_NAMES:
		if depth >= game.CAMPAIGN_DEPTH: continue
		game.current_level = depth
		assert(game._portal_install_blocker(depth).is_empty())
	game.current_level = 4
	game.moving = true
	assert(game._portal_install_blocker(4)=="Atura’t a la base")
	game.moving = false
	var base := game.unit_position
	game.unit_position = game.world.caves[(int(game.world.entry)+1)%game.world.caves.size()].position
	assert(game._portal_install_blocker(4)=="Ves a una base per instal·lar")
	game._buy_teleport_portal()
	assert(game._teleport_portal_count()==0 and game.materials_in_pack==2)
	game.unit_position = base
	game.quartz_in_pack = 0
	game._refresh_teleport_console()
	assert(game.teleport_buy_button.disabled and game.teleport_buy_button.text=="Falten recursos a la motxilla")
	await _capture("quars")
	game.quartz_in_pack = 1
	game._refresh_teleport_console()
	await _capture("base")
	var points := game._research_points()
	game.teleport_buy_button.pressed.emit()
	assert(game._has_teleport_portal(4) and game._has_teleport_endpoint(0))
	assert(game.materials_in_pack==0 and game.quartz_in_pack==0 and game._research_points()==points-1)
	assert(game.teleport_buy_button.disabled and game.teleport_buy_button.text=="Ja instal·lat")
	game._buy_teleport_portal()
	assert(game.materials_in_pack==0)
	assert(game._supply_drone_base_distance() < game._supply_drone_range())
	game.teleport_portals_installed = {"1":true}
	game.inactive_levels[1] = game._level_snapshot()
	game.teleport_console_window.hide()
	game._open_teleport_console()
	assert(game.teleport_destination_select.get_selected_id() == 4)
	assert(game.teleport_buy_button.disabled and game._portal_install_blocker(4).contains("4/8"))
	assert(game.teleport_install_cost.visible and game.teleport_next_portal.text.contains("4 relíquies"))
	assert(game.teleport_thresholds[0].text.begins_with("✓") and not game.teleport_thresholds[1].text.begins_with("✓"))
	await _capture("next")
	game._buy_teleport_portal()
	assert(game._has_teleport_portal(1) and not game._has_teleport_portal(4))
	assert(game.materials_in_pack == 0 and game._teleport_portal_count() == 1)
	game.inactive_levels[4] = game._level_snapshot()
	game.surface_mode = true
	game.current_level = 0
	assert(game._portal_install_blocker(4).contains("4/8"))
	game.materials_in_pack = 2
	game.quartz_in_pack = 1
	game.run_storage_research_delta += 1
	for id in range(4,8): game.known_martian_relics[id] = true
	assert(game._portal_install_blocker(4).is_empty())
	game._refresh_teleport_console(true,4)
	game._buy_teleport_portal()
	assert(game._has_teleport_portal(1) and game._has_teleport_portal(4))
	assert(game.materials_in_pack == 0 and game.quartz_in_pack == 0)
	print("PORTAL_BASE_OK")
	game.queue_free()
	for i in 4: await process_frame
	quit()

func _capture(id: String) -> void:
	for i in 4: await process_frame
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.resize(1200,roundi(image.get_height()*1200.0/image.get_width()),Image.INTERPOLATE_LANCZOS)
	image.save_png("res://tmp/portal276_"+id+".png")
