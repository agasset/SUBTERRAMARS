extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _shift(down: bool, physical: bool) -> void:
	var key := InputEventKey.new()
	if physical:
		key.physical_keycode = KEY_SHIFT
	else:
		key.keycode = KEY_SHIFT
	key.pressed = down
	key.shift_pressed = down
	Input.parse_input_event(key)
	Input.flush_buffered_events()

func _click(button: Button) -> void:
	var center := button.get_global_rect().get_center()
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = center
		event.global_position = center
		event.pressed = down
		root.push_input(event,true)

func _run() -> void:
	var game = preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game._install_pause_system()
	game.game_audio.set_enabled(false)
	assert(await game._new_world(134027))
	game.current_level = 1
	game.surface_mode = false
	game.unit_position = game.world.caves[game.world.entry].position
	game.moving = true
	var walk: float = game._movement_speed()
	game._update_view_mode_ui()
	await process_frame
	var run: Button = game.run_navigation_button
	assert(run.is_visible_in_tree() and not run.disabled)
	_click(run)
	assert(run.button_pressed and game._running_now() and game._movement_speed() > walk*2.0)
	_click(run)
	assert(not run.button_pressed and game._movement_speed() == walk)
	print("MOUSE_RUN_OK")
	for physical in [true,false]:
		_shift(true, physical)
		print("SHIFT physical=",physical," walk=",walk," sprint=",game._movement_speed())
		assert(game._running_now() and game._movement_speed() > walk * 2.0)
		assert(game._base_fatigue_rate() == 1.0)
		_shift(false, physical)
		assert(not game._running_now() and game._movement_speed() == walk)
	game.fatigue = 10.1
	_click(run)
	assert(run.button_pressed)
	_shift(true, false)
	assert(game._movement_speed() > walk * 1.2)
	game._tick_expedition_fatigue(0.2)
	assert(game._run_locked and not game._running_now())
	assert(run.disabled and not run.button_pressed)
	game.moving = false
	game.fatigue = 8.0
	game._run_locked = true
	assert(game._can_use_workshop())
	game._tick_expedition_fatigue(1.0)
	assert(game.fatigue == 10.0 and game._run_locked)
	game.unit_position = game.world.caves[0 if game.world.entry != 0 else 1].position
	assert(not game._can_use_workshop())
	game._tick_expedition_fatigue(9.75)
	assert(game.fatigue == 29.5 and game._run_locked and game.energy_percent() == 29)
	game._tick_expedition_fatigue(0.25)
	assert(game.fatigue == 30.0 and not game._run_locked and game.energy_percent() == 30)
	assert(not run.disabled and not run.button_pressed)
	assert(game._running_now() and game._movement_speed() > walk * 1.5)
	_shift(false, false)
	game._tick_expedition_fatigue(60.0)
	assert(game.fatigue == 30.0)
	game.fatigue = 18.0
	game.mining_cave = 0
	game._tick_expedition_fatigue(1.0)
	assert(game.fatigue < 18.0)
	game.mining_cave = -1
	game.fatigue = 8.0
	game.moving = true
	game._tick_expedition_fatigue(1.0)
	assert(game.fatigue < 8.0)
	game.moving = false
	game.surface_mode = true
	game.fatigue = 8.0
	game._rest_at_base()
	game._tick_immersive_rest(10.0)
	game._tick_immersive_rest(1.0)
	assert(game._rest_phase == 3 and game.fatigue == 8.0)
	game._tick_immersive_rest(3.0)
	assert(game.fatigue == 32.0 and not game._run_locked)
	var cancel := InputEventKey.new()
	cancel.keycode = KEY_ESCAPE
	cancel.pressed = true
	game._input(cancel)
	game._tick_immersive_rest(1.0)
	assert(game._rest_phase == 0)
	game._tick_expedition_fatigue(60.0)
	assert(game.fatigue == 32.0)
	game._rest_at_base()
	game._tick_immersive_rest(10.0)
	game._tick_immersive_rest(1.0)
	game._tick_immersive_rest(10.0)
	assert(game.fatigue == 100.0)
	print("REST ENERGY OK")
	game.queue_free()
	for i in 4: await process_frame
	quit()
