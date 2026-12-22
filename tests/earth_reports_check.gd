extends SceneTree

const Harness = preload("res://scripts/organism_preview.gd")
const Reports = preload("res://scripts/earth_reports.gd")
const Store := preload("res://scripts/local_save_store.gd")

func _initialize() -> void:
	_run.call_deferred()

func _shot(id: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	if DisplayServer.get_name() != "headless":
		var shot := root.get_texture().get_image()
		if id in ["ready","pending","sent"]:
			shot.resize(1440,roundi(1440.0*shot.get_height()/shot.get_width()))
			shot = shot.get_region(Rect2i(320,60,800,230))
		shot.save_png("res://tmp/earth_"+id+".png")

func _run() -> void:
	var font := Reports.UI.body_font()
	for key in range(1,21) + [-1,-4,-7,-10,-13,-16]:
		var clue := Reports.Transmission.finding(key)
		var bounds := font.get_multiline_string_size(clue,HORIZONTAL_ALIGNMENT_CENTER,712,19)
		assert(not clue.is_empty() and bounds.y <= 3*font.get_height(19)+1,clue)
		var spoken := Reports.Transmission.fragment(key)
		assert(font.get_multiline_string_size(spoken,HORIZONTAL_ALIGNMENT_CENTER,712,17).y <= 2*font.get_height(17)+1,spoken)
	print("26 CLUES FIT")
	var game := Harness.PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game._p81_preview = preload("res://scripts/campaign_3d_preview.gd").new()
	game.add_child(game._p81_preview)
	assert(await game._new_world(134027))
	game.astronaut_id = "CREW_02"
	game.current_level = 1
	game.surface_mode = false
	game.current_cave_id = game.world.entry
	game.unit_position = game.world.caves[game.world.entry].position
	await game._ensure_martian_relics()
	game.game_audio.enabled = true
	var reports := game.earth_reports
	var counts: Array[Vector2i] = [Vector2i(1,2),Vector2i.ONE,Vector2i.ONE,Vector2i.ZERO,Vector2i.ONE]
	assert(not reports.register(game,1,counts))
	counts[0] = Vector2i.ONE
	var oxygen := game._equipment_oxygen_rate()
	var wear := game._equipment_durability_factor(1)
	var duration := game._mining_duration(0)
	var scan := game._bio_scan_duration(0)
	for cave in game.world.caves: game.explored_caves[cave.id] = true
	game.visited_caves[game.world.entry] = true
	game._refresh_depth_selector()
	assert("Premi disponible" in game.depth_rows[1].tooltip_text)
	assert(not game.depth_award_checks[1].visible)
	for corridor in game.world.corridors: game.completed_gallery_traces[corridor.id] = true
	for site in game.flora_sites: game.analyzed_flora[site] = true
	for site in game.fauna_sites: game.analyzed_fauna[site] = true
	for enemy in game.world.get("predators_v1", {}).values():
		if enemy.has("roam_seed"): enemy.patrol_observed = true
	game.moving = true
	reports.tick(game,0.2)
	assert(reports.reports[1].stage == Reports.Stage.READY)
	await create_timer(0.45).timeout
	await _shot("ready")
	assert(reports.banner.visible and reports.banner.size.x >= 600)
	assert(reports.banner.size.y <= 140)
	assert(absf(reports.banner.get_global_rect().get_center().x-game.get_viewport_rect().size.x*0.5) <= 1.0)
	reports.tick(game,10.5)
	await _shot("pending")
	assert(reports.banner.visible and reports.banner.size.x < 500)
	game.moving = false
	for id in [2,3]:
		assert(reports.register(game,id,counts))
		assert(not reports.register(game,id,counts))
	reports.tick(game,0.2)
	assert(reports.reports[1].stage == Reports.Stage.SENT)
	await create_timer(0.45).timeout
	await _shot("sent")
	for id in [1,2,3,-1]:
		reports.tick(game,6.0)
		assert(game._intro_playing and paused and reports.granted(id))
		assert(not is_instance_valid(reports.banner))
		var clip = game.get_child(-1).get_child(-1)
		assert(clip.key == id)
		clip.elapsed = 5.2
		await _shot(str(id))
		clip._finish()
		await process_frame
	assert(game.profile_storage.w+reports.credit == 30)
	assert(game._equipment_oxygen_rate() < oxygen and game._equipment_durability_factor(1) < wear)
	assert(game._mining_duration(0) < duration and game._bio_scan_duration(0) < scan)
	assert(game.depth_rows[1].icon != null)
	assert(game.depth_award_checks[1].visible)
	assert("Avantatge permanent" in game.depth_rows[1].tooltip_text)
	assert("+10 punts" not in game.depth_rows[1].tooltip_text)
	game.analysis_mode = false
	game._fit_discovered_map()
	game.queue_redraw()
	await _shot("map_locator")
	var saved := game._capture_saved_game()
	var slot := Store.profile_id("earth_test_"+str(Time.get_ticks_usec()))
	var error := Store.write_profile(slot,"Test",saved)
	assert(error == OK)
	var profile := Store.read_profile(slot,game._valid_saved_game)
	Store.delete_profile(slot)
	assert(not profile.is_empty())
	game._restore_saved_game(profile.game)
	assert(reports.granted(-1) and not reports.register(game,1,counts))
	game._open_journal()
	await process_frame
	var pages: TabContainer = game._journal_list.get_child(-1)
	pages.current_tab = 1
	for frame in 4: await process_frame
	var buttons := game._journal_list.find_children("*","Button",true,false)
	buttons[0].button_pressed = true
	await _shot("journal")
	var decode := buttons.filter(func(b): return b.text == game.tr("Desxifra"))
	assert(decode.size() == 4)
	decode[0].pressed.emit()
	await create_timer(0.9).timeout
	await _shot("signal")
	await create_timer(1.1).timeout
	assert(not decode[0].visible and reports.reports[-1].decoded)
	assert(not reports.reports[1].get("decoded",false))
	var copy := Reports.new()
	copy.restore(reports.snapshot())
	assert(copy.reports[-1].decoded)
	await _shot("decoded")
	buttons[1].pressed.emit()
	await process_frame
	assert(game._intro_playing)
	game.get_child(-1).get_child(-1)._finish()
	await process_frame
	assert(game._journal_dialog.visible and game.profile_storage.w+reports.credit == 30)
	game._journal_dialog.hide()
	game._open_inventory(false)
	game.inventory_tabs.current_tab = 6
	for i in 4: await process_frame
	await _shot("inventory")
	var all_buttons := game.inventory_awards.find_children("*","Button",true,false)
	assert(all_buttons.filter(func(b): return b.text == game.tr("Desxifra")).size() == 3)
	var replays := all_buttons.filter(func(b): return b.text == game.tr("Torna a veure"))
	assert(replays.size() == 4)
	replays[0].pressed.emit()
	await process_frame
	assert(game._intro_playing and not game.inventory_window.visible)
	game.get_child(-1).get_child(-1)._finish()
	await process_frame
	assert(game.inventory_window.visible and game.inventory_tabs.current_tab == 6)
	assert(game.profile_storage.w+reports.credit == 30)
	game.inventory_window.hide()
	game.current_level = 4
	var first := Reports.key_for(game,4)
	game.profile_storage.x = game._storage_capacity()-game.profile_storage.w
	var pending := reports.credit
	assert(reports.register(game,4,counts))
	reports._grant(game,first)
	assert(reports.credit == pending+10 and is_equal_approx(game._earth_bonus(0),0.10))
	game.profile_storage.x -= 10
	reports._deposit(game)
	assert(reports.credit == pending)
	var swap: int = game.campaign_biome_order[2]
	game.campaign_biome_order[2] = first
	game.campaign_biome_order[1] = swap
	assert(not reports.register(game,7,counts))
	game._refresh_depth_selector()
	assert(game.depth_rows[7].icon != null and game.depth_rows[4].icon == null)
	game.current_level = 1
	assert(is_equal_approx(game._earth_bonus(0),0.10))
	for key in range(1,19):
		reports.reports[key] = {"stage":Reports.Stage.GRANTED,"depth":key,"sector":"Test"}
	for perk in 3: assert(is_equal_approx(game._earth_bonus(perk),0.30))
	for biome in [4,7,10,13,16]:
		reports.reports[-biome] = {"stage":Reports.Stage.GRANTED,"depth":biome,"sector":"Test"}
		assert(not game._biome_distinction(biome))
		game.current_level = 1+3*game.campaign_biome_order.find(biome)
		assert(game._biome_distinction(biome) and not game._biome_distinction(1))
		game.current_level = 1
	game._end_expedition("PROVA")
	await game._restart_after_death()
	assert(game.earth_reports.granted(-1) and game.earth_reports.granted(first))
	game._clear_profile_progress()
	assert(game.earth_reports.reports.is_empty())
	game._open_inventory_tab(6)
	assert(game.inventory_awards.find_children("*","Button",true,false).is_empty())
	game.inventory_window.hide()
	print("EARTH_REPORTS_OK")
	game.queue_free()
	for i in 4: await process_frame
	quit()
