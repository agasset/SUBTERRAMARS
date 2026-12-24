extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _settle() -> void:
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw

func _pick(picker: OptionButton, index: int) -> void:
	picker.select(index)
	picker.item_selected.emit(index)
	await _settle()

func _run() -> void:
	# Use an isolated user directory. This exercises the native OS window.
	var host = preload("res://scenes/game.tscn").instantiate()
	root.add_child(host)
	var game = host.game
	await _settle()
	var controls = game.display_options
	var original_design: Vector2i = controls.design_size
	var dialog: Window = game.map_options_window
	dialog.popup_centered()
	await _settle()
	for interval in [15,30,120,60]:
		await _pick(controls.autosave,controls.autosave.get_item_index(interval))
		assert(game._autosave_interval() == interval)
	for sync in [0,1]:
		await _pick(controls.vsync,sync)
		for limit in [30,60,0,120]:
			await _pick(controls.frame_limit, controls.FRAME_LIMITS.find(limit))
			assert(Engine.max_fps == limit)
			assert(DisplayServer.window_get_vsync_mode() == (DisplayServer.VSYNC_ENABLED if sync else DisplayServer.VSYNC_DISABLED))
			print("FRAME_LIMIT_OK ",limit," sync=",sync)
	await _pick(controls.mode, 1)
	assert(root.mode == Window.MODE_FULLSCREEN)
	await _pick(controls.resolution, 0)
	var logical := root.get_visible_rect().size
	var native := DisplayServer.screen_get_size(root.current_screen)
	for i in controls.resolution.item_count:
		var preset: Vector2i = controls.resolution.get_item_metadata(i)
		if preset == Vector2i.ZERO: continue
		await _pick(controls.resolution, i)
		assert(root.get_visible_rect().size.is_equal_approx(logical))
		var world: Vector2i = controls.world_render_size(logical)
		assert(host.image.get_texture().get_size() == Vector2(world))
		assert(host.image.get_visible_rect().size.is_equal_approx(logical))
		assert(world.x <= preset.x and world.y <= preset.y)
		assert(world.x == preset.x or world.y == preset.y)
		assert(absf(Vector2(world).aspect() - logical.aspect()) < 0.003)
		print("PRESET ", preset, " WORLD ", world, " LOGICAL ", logical)
	var target := Vector2i(1280,720)
	var index := -1
	for i in controls.resolution.item_count:
		if controls.resolution.get_item_metadata(i) == target: index = i
	assert(index > 0)
	await _pick(controls.resolution, index)
	var image := root.get_texture().get_image()
	print("FULL ",root.size," RENDER ",image.get_size()," OPTIONS ",dialog.position," ",dialog.size)
	assert(image.get_size() == native)
	assert(root.get_visible_rect().size.is_equal_approx(logical))
	assert(dialog.visible and Rect2i(Vector2i.ZERO,Vector2i(logical)).encloses(Rect2i(dialog.position,dialog.size)))
	assert(image.save_png("res://tmp/display259.png") == OK)
	for preset in [0,2,3,1]:
		await _pick(controls.quality,preset)
		assert(controls.cave_render_size(logical) == [target,Vector2i(960,540),Vector2i(640,360),Vector2i(640,360)][preset])
		assert(host.image.size == (root.size if controls.economy() else target))
		if controls.economy():
			assert(root.get_texture().get_image().save_png("res://tmp/options_economy.png") == OK)
		print("QUALITY_OK ",preset)
	var cfg := ConfigFile.new()
	assert(cfg.load(controls.PATH) == OK and cfg.get_value("video","resolution") == target)
	# Start a fresh main scene against the saved configuration.
	dialog.hide()
	host.queue_free()
	await _settle()
	host = preload("res://scenes/game.tscn").instantiate()
	root.add_child(host)
	game = host.game
	await _settle()
	controls = game.display_options
	assert(controls.frame_limit.get_selected_id() == 120 and Engine.max_fps == 120)
	assert(controls.quality.selected == 1 and controls.vsync.selected == 1)
	assert(game._autosave_interval() == 60)
	print("AUTOSAVE_INTERVAL_RESTORE_OK")
	assert(DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_ENABLED)
	print("FRAME_LIMIT_RESTORE_OK")
	dialog = game.map_options_window
	assert(controls.selected == target and root.mode == Window.MODE_FULLSCREEN)
	assert(root.get_visible_rect().size.is_equal_approx(logical))
	assert(root.get_texture().get_image().get_size() == native)
	assert(host.image.get_texture().get_image().get_size() == controls.world_render_size(logical))
	print("DISPLAY_RESTORE_OK")
	var original := root.current_screen
	for i in DisplayServer.get_screen_count():
		await _pick(controls.monitor_picker, i)
		print("MONITOR ", i, " TARGET ",DisplayServer.screen_get_position(i)," ACTUAL ", root.current_screen, " ", root.position, " ",root.size)
		assert(root.current_screen == i and root.mode == Window.MODE_FULLSCREEN)
	await _pick(controls.monitor_picker, original)
	if not controls.mode.is_item_disabled(controls.SPAN):
		if not controls.mode.is_item_disabled(controls.WIDE_32):
			await _pick(controls.mode, controls.WIDE_32)
			assert(root.borderless and root.size.x * 9 == root.size.y * 32)
			assert(root.position + root.size / 2 == controls.span.get_center())
			for i in range(1, controls.resolution.item_count):
				var preset: Vector2i = controls.resolution.get_item_metadata(i)
				assert(preset.x * 9 == preset.y * 32)
			print("32:9 ", root.position, " ", root.size)
		await _pick(controls.mode, controls.SPAN)
		print("SPAN ", root.position, " ", root.size, " ", root.get_visible_rect())
		assert(root.borderless and Rect2i(root.position, root.size) == controls.span)
		await _pick(controls.mode, 1)
		assert(not root.borderless and root.current_screen == original)
		await _pick(controls.resolution, index)
	dialog.popup_centered()
	await _settle()
	await _pick(controls.mode, 2)
	print("WINDOW ",root.size," OPTIONS ",dialog.position," ",dialog.size)
	assert(root.mode == Window.MODE_WINDOWED)
	if controls.selected == target: assert(root.size == target)
	await _pick(controls.mode, 0)
	await _pick(controls.resolution, 0)
	assert(root.mode == Window.MODE_MAXIMIZED)
	assert(root.content_scale_size == original_design and root.content_scale_mode == Window.CONTENT_SCALE_MODE_CANVAS_ITEMS)
	dialog.hide()
	host.queue_free()
	await _settle()
	print("DISPLAY_OPTIONS_OK")
	quit()
