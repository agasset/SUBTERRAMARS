extends SceneTree

const Hall := preload("res://scripts/career_hall.gd")
const Ending := preload("res://scripts/mission_ending.gd")
const Store := preload("res://scripts/local_save_store.gd")

class TestGame extends "res://scripts/organism_preview.gd".PreviewGame:
	func _save_active_profile() -> bool:
		if world.is_empty(): return false
		var slot := active_profile_id if active_profile_id else LocalSaveStore.AUTOMATIC_SLOT
		return LocalSaveStore.write_profile(slot,active_profile_name,_capture_saved_game()) == OK

	func _play_memory(_dream: bool, _index: int, _sector := "", _seeds := Vector2i(-1,-1)) -> void:
		pass

func _initialize() -> void:
	_run.call_deferred()

func _capture(name: String) -> void:
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tmp/base_route_"+name+".png")

func _run() -> void:
	if not OS.get_user_data_dir().replace("\\","/").contains("/tmp/careertest"):
		quit(2)
		return
	var game := TestGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game._p81_preview = preload("res://scripts/campaign_3d_preview.gd").new()
	game.add_child(game._p81_preview)
	game.set_process(false)
	game._install_pause_system()
	game.game_audio.set_enabled(false)
	game.game_audio.music_player.stop()
	game.game_audio.music_player.stream = null
	assert(await game._new_world(134027))
	game.active_profile_name = "Exploració"
	game.active_profile_id = Store.profile_id(game.active_profile_name)
	assert(game._bind_astronaut("CREW_01"))
	assert(Hall.summary(game,game._capture_saved_game(),"pendent").is_empty())
	game.run_statistics.play_seconds = 5432
	game.expedition_record.play_seconds = 3200
	game.run_statistics.deaths = 2
	game.run_statistics.games = 3
	game.run_statistics.deepest = 20
	game.run_statistics.caves_scanned = 348
	game.biological_register = {"falguera":true,"escarabat":true}
	game.achievement_counters = {"mineral_veins":6,"mined_units":17,"mined_ferro":10,"mined_quars":5,"mined_magnetita":2}
	game._build_achievements_ui()
	game.surface_mode = false
	game.analysis_mode = true
	game.current_level = 20
	game.selected_cave = game.world.entry
	game.world.objective = game.selected_cave
	game.explored_caves[game.selected_cave] = true
	game.visited_caves[game.selected_cave] = true
	game.unit_position = game.world.caves[game.selected_cave].position
	for i in 20: game.collected_martian_relics[i] = true
	game.known_martian_relics = game.collected_martian_relics.duplicate()
	game.earth_reports.reports[1] = {"depth":1,"sector":"Ares","stage":Hall.Reports.Stage.GRANTED}
	for key in [2,3,-1,19]:
		game.earth_reports.reports[key] = {"depth":absi(key),"sector":"Ares","stage":Hall.Reports.Stage.GRANTED}
	game._complete_final_research()
	assert(game._intro_playing and game._story_winners().size()==1)
	var clip := game.get_child(-1).get_child(0) as Ending
	assert(clip != null and not clip.secret and clip.person == 0)
	clip._finish()
	assert(game.victory_dialog.visible)
	assert(game.run_statistics.has("finish_date") and game.achievements_unlocked.has("SM_MARS_CORE"))
	var first := Hall.entries(game)
	assert(Hall.winners(first).size() == 1 and first.front().medals[0] == 1)
	assert(first[0].finish == 3200 and first[0].deaths == 2 and first[0].veins == 6)
	assert(first[0].flora == 1 and first[0].fauna == 1 and first[0].relics == 20)
	assert(first[0].bonuses.research == 40)
	assert(first[0].bonuses.global[2] == "Extracció +5%" and first[0].bonuses.local.size() == 2)
	await _capture("victory")
	game.victory_dialog.hide()
	var saved := game._capture_saved_game()
	saved.run_statistics = saved.run_statistics.duplicate()
	saved.run_statistics.erase("finish_date")
	saved.run_statistics.erase("play_seconds")
	saved.run_statistics.erase("exploration")
	saved.erase("crew_archive")
	var full_profile := saved.duplicate()
	full_profile.crew_archive = {}
	for id in Hall.Crew.IDS:
		saved.astronaut_id = id
		if id != full_profile.astronaut_id:
			full_profile.crew_archive[id] = Hall.archive(game,saved)
	assert(Store.write_profile(Store.profile_id("Tripulació"),"Tripulació",full_profile) == OK)
	var rows := Hall.entries(game)
	assert(rows.size() >= 7 and Hall.winners(rows).size() == 6)
	assert(Hall.winners(Hall.profile_rows(game,full_profile,"Tripulació","test")).size() == 6)
	assert(game._story_winners().size()==1)
	var first_stats := game.run_statistics.duplicate(true)
	var first_record := game.expedition_record.duplicate(true)
	game.expedition_completed = false
	game.run_statistics.erase("finish_date")
	game.achievements_unlocked.erase("SM_MARS_CORE")
	game.crew_archive = full_profile.crew_archive
	assert(game._story_winners().size()==5)
	game._complete_final_research()
	assert(game._story_winners().size()==6)
	clip = game.get_child(-1).get_child(0) as Ending
	assert(not clip.secret)
	clip._finish()
	clip = game.get_child(-1).get_child(0) as Ending
	assert(clip.secret and game._intro_playing)
	clip._finish()
	game.victory_dialog.hide()
	game._open_journal()
	await process_frame
	assert(game._journal_dialog.visible and not game._intro_playing)
	var replays := game._journal_list.find_children("*","Button",true,false).filter(func(b): return b.is_visible_in_tree() and b.text==game.tr("Torna a veure"))
	assert(replays.size()>=7)
	replays[2].pressed.emit()
	assert(game._intro_playing)
	for layer in game.get_children():
		if layer is CanvasLayer and layer.get_child_count() and layer.get_child(0) is Ending:
			clip = layer.get_child(0)
	assert(clip.bound_id=="CREW_02" and game.astronaut_id=="CREW_01")
	clip._finish()
	game._journal_dialog.hide()
	game.crew_archive = {}
	game.run_statistics = first_stats
	game.expedition_record = first_record
	assert(game._save_active_profile())
	game._open_career_hall()
	await _capture("hall")
	game.hall_dialog.hide()
	var slot := game.active_profile_id
	game._open_profiles()
	assert(game.crew_cards.get_child_count() == 6 and not game.crew_cards.get_child(1).disabled)
	await _capture("crew_done")
	await game._switch_astronaut("CREW_02")
	assert(game.active_profile_id == slot and game.astronaut_id == "CREW_02")
	assert(game.run_statistics.play_seconds == 0 and not game.run_statistics.has("finish_date"))
	assert(game.earth_reports.reports.is_empty() and game.expedition_history.is_empty())
	assert(game.known_martian_relics.is_empty() and game.collected_martian_relics.is_empty())
	assert(not game.achievements_unlocked.has("SM_MARS_CORE"))
	var disk := Store.read_profile(slot,game._valid_saved_game)
	assert(disk.game.astronaut_id == "CREW_02" and disk.game.crew_archive.has("CREW_01"))
	game._restore_saved_game(disk.game)
	for i in 4: await process_frame
	for down in [true,false]:
		var click := InputEventMouseButton.new()
		click.position = game.health_portrait.get_global_rect().get_center()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = down
		root.push_input(click,true)
	assert(game.astronaut_dialog.visible and not game.profiles_dialog.visible)
	await _capture("hud_astronaut")
	var labels := PackedStringArray()
	for label in game.astronaut_dialog.find_children("*","Label",true,false): labels.append(label.text)
	assert("Elena Vidal" in labels and "Daniel Morgan" not in labels)
	game.astronaut_dialog.hide()
	await process_frame
	game._open_profiles()
	for card in game.crew_cards.get_children(): assert(card.disabled)
	await _capture("crew_active")
	game.profiles_dialog.find_child("CrewStatsButton",true,false).pressed.emit()
	assert(game.hall_dialog.visible)
	await _capture("crew_stats")
	game.hall_dialog.hide()
	await process_frame
	await process_frame
	game.profiles_dialog.find_child("CareerHallButton",true,false).pressed.emit()
	assert(game.hall_dialog.visible and not game.profiles_dialog.visible)
	await _capture("crew_hall")
	game.hall_dialog.hide()
	await process_frame
	await process_frame
	assert(game.profiles_dialog.visible)
	await game._switch_astronaut("CREW_03")
	assert(game.astronaut_id == "CREW_02")
	game.profiles_dialog.hide()
	game.expedition_completed = true
	game._finish_expedition_record("Completada")
	Hall.record_finish(game)
	await game._switch_astronaut("CREW_01")
	assert(game.astronaut_id == "CREW_01" and game.crew_archive.has("CREW_02"))
	assert(game.earth_reports.granted(1) and game.collected_martian_relics.size() == 20)
	assert(Hall.profile_rows(game,game._capture_saved_game(),"Test",slot).size() == 2)
	game.surface_mode = false
	game._confirm_run_restart()
	game.restart_run_dialog.hide()
	await game._restart_current_run()
	assert(game.seed_value != 134027 and not game.expedition_completed)
	assert(game.astronaut_id == "CREW_01" and game.run_statistics.has("finish_date"))
	assert(game.earth_reports.granted(1))
	assert(game.expedition_history.back().outcome == "Completada")
	assert(game.crew_archive.has("CREW_02"))
	assert(Store.read_profile(slot).game.astronaut_id == "CREW_01")
	print("CAREER HALL OK")
	quit()
