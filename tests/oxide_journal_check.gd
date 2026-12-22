extends SceneTree

const Harness = preload("res://scripts/organism_preview.gd")
const SignalPanel = preload("res://scripts/oxide_clue.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	assert(SignalPanel.clip_size(Vector2i(3840,2160)) == Vector2i(2560,1440))
	assert(SignalPanel.clip_size(Vector2i(1920,1080)) == Vector2i(1920,1080))
	assert(SignalPanel.clip_size(Vector2i(960,540)) == Vector2i(960,540))
	assert(SignalPanel.clip_size(Vector2i(3440,1440)) == Vector2i(2560,1072))
	var game = Harness.PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.astronaut_id = game.MissionIntro.IDS[0]
	game.game_audio.enabled = true
	game._isolated_campaign_preview = false
	game.surface_mode = false
	game.current_level = 1
	game.world = {"entry":0}
	game.current_cave_id = 1
	game.selected_cave = 1
	game.analysis_mode = false
	game._oxide_wait = 2.0
	game._tick_oxide_story(10.0)
	assert(game._oxide_wait == 2.0 and game._memories.is_empty())
	game.analysis_mode = true
	game.room_entry_camera_transition_active = true
	game._tick_oxide_story(1.0)
	assert(game._oxide_wait == 2.0)
	game.room_entry_camera_transition_active = false
	game._tick_oxide_story(1.0)
	assert(game._oxide_wait == 1.0)
	var shadow = game._show_oxide_signal(1,game.ui_root)
	shadow.record_into({},game._oxide_view_active)
	shadow._process(1.55)
	game.analysis_mode = false
	shadow._capture_frame()
	shadow._process(5.0)
	assert(not shadow.visible and shadow.voice.stream_paused and shadow.next_cue == 1)
	assert(shadow.elapsed == 1.55 and shadow.sample_time < 0)
	game.analysis_mode = true
	shadow._process(0.6)
	assert(shadow.visible and not shadow.voice.stream_paused and shadow.next_cue == 2)
	shadow.free()
	game.world = {}
	game.surface_mode = true
	game.current_level = 0
	game.current_cave_id = -1
	game.selected_cave = -1
	game.analysis_mode = false
	game._isolated_campaign_preview = true
	print("OXIDE_MAP_PAUSE_OK")
	for index in SignalPanel.CLUES.size():
		game._memories.append({"oxide":index,"depth":1,"room":12,"sector":"Tharsis"})
	if DisplayServer.get_name() != "headless":
		var live = game._show_oxide_signal(0,game.ui_root)
		live.record_into(game._memories[0])
		await live.tree_exited
		await process_frame
		var store = preload("res://scripts/local_save_store.gd")
		var slot = store.profile_id("test_recording_"+str(Time.get_ticks_usec()))
		var err = store.write_profile(slot,"test_recording",{"memories":game._memories})
		assert(err == OK)
		game._memories = store.read_profile(slot).game.memories
		store.delete_profile(slot)
		var clip = game._memories[0].clip
		print("CLIP ",clip.size()," frames ",var_to_bytes(clip).size()," bytes")
		assert(clip.size() >= 2)
		var legacy := SignalPanel.new()
		legacy.setup(0,960)
		var backdrop := Control.new()
		var old_frame := Image.create_empty(960,540,false,Image.FORMAT_RGB8)
		legacy.replay_from({"clip":[[0.0,old_frame.save_webp_to_buffer(true,0.78)]]},backdrop)
		assert(legacy.screen.texture.get_width() == 960)
		legacy.free()
		backdrop.free()
		print("LEGACY_CLIP_OK")
		for i in range(1,clip.size()): assert(clip[i][0] > clip[i-1][0])
	var initial := hash(game._memories)
	game._open_journal()
	for frame in 4: await process_frame
	var pages: TabContainer = game._journal_list.get_child(-1)
	assert(pages.get_tab_count() == 3 and pages.current_tab == 0)
	assert(pages.size.y > 300)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tmp/base_route_journal503.png")
	var buttons = game._journal_list.find_children("*","Button",true,false)
	assert(buttons.size() == SignalPanel.CLUES.size())
	for i in buttons.size():
		buttons[i].pressed.emit()
		await process_frame
		assert(game._intro_playing and paused and not game._journal_dialog.visible)
		var layer = game.get_child(-1)
		var panel = layer.get_child(-1)
		assert(panel is SignalPanel and panel.index == buttons.size()-1-i)
		if panel.index == 0 and DisplayServer.get_name() != "headless":
			var expected := SignalPanel.clip_size(Vector2i(root.get_texture().get_size()))
			assert(panel.screen.texture != null and Vector2i(panel.screen.texture.get_size()) == expected)
			print("CLIP_SIZE_OK ",expected)
			panel.elapsed = 4.0
			panel._process(0.0)
			assert(panel.cursor > 0 and panel.modulate.a == 0)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://recorded_signal.png")
		assert(panel.voice.stream != null and panel.voice.stream.get_length() > 0.0)
		for cue in SignalPanel.CUES[panel.index]:
			panel.elapsed = cue
			panel._tick_signal()
			assert(panel.voice.playing and not panel.voice.stream_paused)
		assert(panel.next_cue == SignalPanel.CUES[panel.index].size())
		panel.elapsed = 8.0
		await process_frame
		await process_frame
		assert(not game._intro_playing and game._journal_dialog.visible and hash(game._memories) == initial)
	print("JOURNAL_OK ",buttons.size())
	game._journal_dialog.hide()
	var dream := preload("res://scripts/mission_memory.gd").new()
	dream.theme = game.menu_theme
	game.queue_free()
	await process_frame
	dream.bound_id = "CREW_02"
	dream.dream = true
	dream.memory = 0
	root.add_child(dream)
	dream.set_process(false)
	for t in [5.26,6.1]:
		dream.elapsed = t
		dream.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		if DisplayServer.get_name() != "headless":
			root.get_texture().get_image().save_png("user://dream%d.png" % int(t))
	dream.queue_free()
	await process_frame
	quit()
