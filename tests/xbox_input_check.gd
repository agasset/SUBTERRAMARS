extends SceneTree

var game
var pad

func _initialize() -> void: _run.call_deferred()

func _press(code: JoyButton, down := true) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 23
	event.button_index = code
	event.pressed = down
	root.push_input(event,true)

func _tap(code: JoyButton) -> void:
	_press(code)
	_press(code,false)

func _axis(axis: JoyAxis,value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = 23
	event.axis = axis
	event.axis_value = value
	root.push_input(event,true)

func _shot(id: String) -> void:
	for i in range(4): await process_frame
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.resize(1200,roundi(image.get_height()*1200.0/image.get_width()),Image.INTERPOLATE_LANCZOS)
	image.save_png("res://tmp/xbox_"+id+".png")

func _run() -> void:
	game = preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game._install_pause_system()
	game.game_audio.set_enabled(false)
	pad = game.xbox
	pad.bindings = pad.KEYS.duplicate()
	assert(await game._new_world(134027))
	game.current_level = 1
	game.dev_mode = true
	var preview := preload("res://scripts/campaign_3d_preview.gd").new()
	game._p81_preview = preview
	game.add_child(preview)
	preview.show_legend = false
	game.surface_mode = false
	game.analysis_mode = true
	game.revealed_mask.fill(1)
	game.current_cave_id = 3
	game.selected_cave = 3
	game.world["drone_lit_rooms"] = {3:true}
	game.explored_caves[3] = true
	game.unit_position = game.world.caves[3].position
	game.zoom_level = game._analysis_zoom_for_cave(3)
	game._focus_world_position(game.unit_position,game.zoom_level)
	await preview.prepare_stratum(game,3)
	preview.set_active(true)
	preview.sync(game)
	game._update_view_mode_ui()
	game._layout_panels()
	for i in 4: await process_frame
	for id in Input.get_connected_joypads(): print("XBOX_CONNECTED ",Input.get_joy_name(id))
	_axis(JOY_AXIS_LEFT_X,0.12)
	assert(pad.movement()==Vector2.ZERO)
	_axis(JOY_AXIS_LEFT_X,1.0)
	assert(pad.movement()==Vector2.RIGHT)
	var start: Vector2 = game.unit_position
	for i in 6: game._process_gameplay(0.016)
	assert(game.unit_position.x>start.x and game.moving)
	_axis(JOY_AXIS_LEFT_X,0)
	game._process_gameplay(0.016)
	assert(not game.moving)
	_tap(JOY_BUTTON_RIGHT_SHOULDER)
	assert(pad.tool==1)
	_press(JOY_BUTTON_RIGHT_SHOULDER)
	pad._process(0.34)
	_axis(JOY_AXIS_RIGHT_X,1)
	await _shot("wheel")
	assert(pad.wheel and paused and pad.tool==2)
	_press(JOY_BUTTON_RIGHT_SHOULDER,false)
	_axis(JOY_AXIS_RIGHT_X,0)
	assert(not paused and not pad.wheel)
	_tap(JOY_BUTTON_START)
	assert(paused and game.manually_paused)
	_tap(JOY_BUTTON_B)
	assert(not paused)
	_tap(JOY_BUTTON_BACK)
	assert(game._status_is_open())
	_tap(JOY_BUTTON_B)
	assert(not paused)
	game.defence_state.enabled = false
	_axis(JOY_AXIS_TRIGGER_LEFT,1)
	assert(game.defence_state.enabled)
	_axis(JOY_AXIS_TRIGGER_LEFT,0)
	_axis(JOY_AXIS_TRIGGER_RIGHT,1)
	assert(pad.held.has(pad.RT))
	_axis(JOY_AXIS_TRIGGER_RIGHT,0)
	assert(not pad.held.has(pad.RT))
	_tap(JOY_BUTTON_RIGHT_STICK)
	for i in 3: await process_frame
	assert(preview.helmet_mode)
	var yaw: float = preview.helmet_yaw
	_axis(JOY_AXIS_RIGHT_X,0.8)
	pad._process(0.1)
	assert(preview.helmet_yaw>yaw)
	_axis(JOY_AXIS_RIGHT_X,0.0)
	_tap(JOY_BUTTON_RIGHT_STICK)
	for i in 3: await process_frame
	assert(not preview.helmet_mode)
	print("XBOX_PLAY_OK")
	game.map_options_window.popup_centered()
	for i in 4: await process_frame
	var entry: Button = game.map_options_window.find_children("*","Button",true,false).filter(func(node): return node.text=="Comandament Xbox")[0]
	pad.pointer = entry.get_global_rect().get_center()
	_tap(JOY_BUTTON_A)
	for i in 3: await process_frame
	await _shot("settings")
	var win: Window = pad._target()
	assert(win!=root and win!=game.map_options_window)
	pad.pointer = pad.key_buttons[0].get_global_rect().get_center()
	_press(JOY_BUTTON_A)
	await process_frame
	_press(JOY_BUTTON_A,false)
	await process_frame
	assert(pad.rebinding==0)
	_tap(JOY_BUTTON_X)
	assert(pad.bindings[0]==JOY_BUTTON_X and pad.bindings[2]==JOY_BUTTON_A)
	pad.bindings = pad.KEYS.duplicate()
	pad._save()
	_tap(JOY_BUTTON_B)
	for i in 3: await process_frame
	assert(pad._target()==game.map_options_window)
	_tap(JOY_BUTTON_B)
	for i in 3: await process_frame
	assert(not paused)
	game.hud_layout.begin()
	assert(game.hud_layout.visible)
	_tap(JOY_BUTTON_B)
	assert(not paused and not game.hud_layout.visible)
	_axis(JOY_AXIS_LEFT_X,1)
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(11,10)
	root.push_input(motion,true)
	assert(pad.device==-1 and pad.movement()==Vector2.ZERO)
	_axis(JOY_AXIS_LEFT_X,1)
	pad._connection(23,false)
	assert(pad.movement()==Vector2.ZERO)
	print("XBOX_OPTIONS_OK")
	game.queue_free()
	for i in 4: await process_frame
	quit()
