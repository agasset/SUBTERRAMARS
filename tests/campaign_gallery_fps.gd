extends SceneTree

# Full campaign scene, isolated from the player's profiles. No simulated delta.
const MainScene = preload("res://scenes/main.tscn")

func _initialize() -> void:
	run.call_deferred()

func report(label: String, frames: Array[float]) -> void:
	if frames.is_empty(): return
	frames.sort()
	var total := 0.0
	var slow := 0
	var over20 := 0
	for ms in frames:
		if ms > 20.0: over20 += 1
		total += ms
		if ms > 1000.0/60: slow += 1
	print("PLAY ",label," frames=",frames.size()," fps=%.2f median=%.2f p95=%.2f max=%.2f slow=%d" % [frames.size()*1000.0/total,frames[frames.size()/2],frames[ceili(frames.size()*0.95)-1],frames[-1],slow])

	print("OVER20 ",label," ",over20)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var hosted := "--host" in args
	var scene = preload("res://scenes/game.tscn").instantiate() if hosted else MainScene.instantiate()
	var game = scene.get_node("Image/SubterraMars") if hosted else scene
	game._isolated_campaign_preview = true
	game.seed_value = 134050 if "--alternate" in args else 134027
	root.add_child(scene)
	current_scene = scene
	var requested := Vector2i.ZERO
	if "--4k" in args or "--2k" in args:
		requested = Vector2i(3840,2160) if "--4k" in args else Vector2i(2560,1440)
		# Use the actual fullscreen settings without saving them to display.cfg.
		game.display_options.mode.select(1)
		game.display_options.selected = requested
		game.display_options._apply()
		if hosted: game.display_options.settings_changed.emit()
	print("REFRESH_HZ ",DisplayServer.screen_get_refresh_rate(root.current_screen))
	if "--sync-display" in args:
		Engine.max_fps = 0
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	elif "--uncapped" in args:
		Engine.max_fps = 0
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	elif "--cap60" in args or "--cap30" in args:
		var cap := 30 if "--cap30" in args else 60
		var picker: OptionButton = game.display_options.frame_limit
		picker.select(picker.get_item_index(cap))
		game.display_options._apply_frame_limit()
		assert(Engine.max_fps == cap)
	while game.world.is_empty() or game._generation_busy: await process_frame
	await game._descend_to_level_one()
	# Isolated scenes skip the campaign's loading screen. Run its normal
	# preparation explicitly, without enabling profile IO or the intro.
	game._p81_preparing = true
	await game._p81_preview.prepare_stratum(game,game.current_cave_id)
	game._p81_preparing = false
	game.discovery_dialog.hide()
	game.achievement_toast.hide()
	game.flashlight_on = true
	# Keep the selected route open across repeated timing runs.
	game.rockfall_cooldown = 120.0
	game.analysis_mode = true
	game._focus_world_position(game.unit_position,game.zoom_level)
	var quality := 2 if "--low" in args else (1 if "--medium" in args else 0)
	if "--economy" in args: quality = 3
	if "--profiles" in args:
		for preset in [0,1,2,3,0]:
			game.display_options.quality.select(preset)
			game.display_options.settings_changed.emit()
			for i in 8: await RenderingServer.frame_post_draw
			print("PROFILE ",preset," 3D=",game._p81_preview.vp.size," stride=",game._dust_stride)
			assert(game._dust_stride == 1 << preset)
			if requested == Vector2i(3840,2160):
				assert(game._p81_preview.vp.size == [requested,Vector2i(2880,1620),Vector2i(1920,1080),Vector2i(960,540)][preset])
				if hosted: assert(scene.image.size == (root.size if preset == 3 else requested))
			assert(root.get_texture().get_image().save_png("res://tmp/quality_%d.png" % preset) == OK)
	game.display_options.quality.select(quality)
	game.display_options.settings_changed.emit()
	for i in 45: await process_frame
	print("LIVE ",root.size," world=",game._p81_preview.vp.size," zoom=",game.zoom_level," room=",game.current_cave_id," active=",game._p81_active()," cap=",Engine.max_fps," vsync=",DisplayServer.window_get_vsync_mode())
	assert(game.is_processing() and game.ui_root.visible and game._p81_active())
	if hosted:
		print("HOST viewport=",scene.image.size)
		if requested != Vector2i.ZERO: assert(scene.image.size == (root.size if quality == 3 else requested))
	var expected_size := Vector2i(960,540) if quality == 3 else Vector2i((Vector2(requested)*float(game.display_options.SCALES[quality])).round())
	if requested != Vector2i.ZERO and game._p81_preview.vp.size != expected_size:
		push_error("Unexpected 3D viewport for requested resolution %s" % requested)
		quit(1)
		return
	if "--tremor" in OS.get_cmdline_user_args():
		await measure_tremor(game)
	var exits = game._visible_exits_for_cave(game.current_cave_id)
	assert(not exits.is_empty())
	var corridor: Dictionary = game._corridor_by_id(exits[0].corridor_id)
	var origin: int = game.current_cave_id
	var neighbor: int = corridor.b if corridor.a == origin else corridor.a
	assert(not game.completed_gallery_traces.has(corridor.id))
	var socket: Dictionary = game._v117_socket(corridor,origin)
	var frames: Array[float] = []
	var changed: Array[float] = []
	var unchanged: Array[float] = []
	var approach: Array[float] = []
	var middle: Array[float] = []
	var arrival: Array[float] = []
	var transition: Array[float] = []
	var max_camera_error := 0.0
	var settled := 0
	var check_doors := "--doors" in OS.get_cmdline_user_args()
	var destination: Vector2 = corridor.exit_b if corridor.b == neighbor else corridor.exit_a
	var saw_install := false
	var previous_key: int = game._p81_preview.fog_key
	await RenderingServer.frame_post_draw
	var last := Time.get_ticks_usec()
	game._handle_move_order(game._world_to_screen(socket.center))
	print("ORDER ",origin," -> ",neighbor," moving=",game.moving," id=",game.inspection_corridor_id)
	if not game.moving:
		push_error("Order rejected: "+game.status_label.text)
		quit(1)
		return
	for frame in 2400:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		var ms := (now-last)*0.001
		last = now
		frames.append(ms)
		if check_doors:
			if game.room_entry_camera_transition_active:
				transition.append(ms)
				if game.room_entry_screen_anchor != Vector2.INF:
					var t: float = game.room_entry_camera_elapsed / game.ROOM_ENTRY_CAMERA_SECONDS
					var expected: Vector2 = game._view_rect().get_center() + game._tremor_offset + game.room_entry_screen_anchor * (1.0 - smoothstep(0.0, 1.0, t))
					max_camera_error = maxf(max_camera_error, expected.distance_to(game._world_to_screen(game.unit_position)))
			if game.current_cave_id == neighbor or game.unit_position.distance_to(destination) < 40.0:
				arrival.append(ms)
			elif game.unit_position.distance_to(socket.center) < 40.0:
				approach.append(ms)
			else:
				middle.append(ms)
			if ms > 24.0: print("DOOR ",frame," ",ms," pos=",game.unit_position," room=",game.current_cave_id," zoom=",game.zoom_level)
		if not game._gallery_light_job.is_empty(): saw_install = true
		var key: int = game._p81_preview.fog_key
		if key != previous_key: changed.append(ms)
		else: unchanged.append(ms)
		previous_key = key
		if ms > 40.0: print("SPIKE ",frame," ",ms," pos=",game.unit_position," room=",game.current_cave_id)
		if not game.moving and game._gallery_light_job.is_empty():
			if not check_doors: break
			if not game.room_entry_camera_transition_active: settled += 1
			if settled >= 90: break
	if check_doors:
		assert(not approach.is_empty() and not arrival.is_empty() and settled >= 90)
		report("entrance",approach)
		if not middle.is_empty(): report("middle",middle)
		report("arrival",arrival)
		assert(not transition.is_empty() and max_camera_error < 0.1)
		print("ENTRY_FRAME_MS ",transition[0])
		report("transition",transition)
		print("CAMERA_ERROR_PX ",max_camera_error)
	report("total",frames)
	report("fog",changed)
	report("steady",unchanged)
	print("ARRIVAL ",game._cave_at_position(game.unit_position)," completed=",game.completed_gallery_traces.has(corridor.id))
	assert(not game.moving and game._cave_at_position(game.unit_position) == neighbor)
	assert(game.completed_gallery_traces.has(corridor.id))
	var sites: Array = game._gallery_light_sites(corridor)
	var installed: Dictionary = game.gallery_lights_installed.get(corridor.id,{})
	print("LAMPS ",installed.size(),"/",sites.size()," paused=",saw_install)
	assert(sites.is_empty() or saw_install)
	for site in sites: assert(installed.has(site.index))
	print("CAMPAIGN_FPS_OK")
	game.set_process(false)
	game.game_audio.set_process(false)
	for player in game.find_children("*","AudioStreamPlayer",true,false):
		player.stop()
		player.stream = null
	await create_timer(0.3).timeout
	game.queue_free()
	await create_timer(0.3).timeout
	quit()

func measure_tremor(game) -> void:
	# Same stationary camera before, during and after a full seismic event.
	for phase in ["quiet","tremor","recovery"]:
		var frames: Array[float] = []
		var shake: Array[float] = []
		var changes := 0
		await RenderingServer.frame_post_draw
		var key: int = game._p81_preview.prop_clip_key
		var last := Time.get_ticks_usec()
		if phase == "tremor":
			game._start_oxide_tremor(game.current_cave_id,707)
			print("SITE ",game._tremor_site," arc=",game._arc_anchor)
		while game._tremor_room >= 0 if phase == "tremor" else frames.size() < 100:
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			var ms := (now-last)*0.001
			last = now
			frames.append(ms)
			if game._tremor_offset != Vector2.ZERO: shake.append(ms)
			if key != game._p81_preview.prop_clip_key: changes += 1
			key = game._p81_preview.prop_clip_key
		report(phase, frames)
		print("CLIP_CHANGES ",changes)
		if phase == "tremor":
			assert(not shake.is_empty())
			report("shake",shake)
