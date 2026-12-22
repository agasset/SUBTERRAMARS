extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game := preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
	assert(await game._new_world(134027))
	game._enter_surface_base()
	for i in 5: await process_frame
	assert(game.surface_status_button.is_visible_in_tree())
	assert(not game.surface_status_button.get_global_rect().intersects(game.hud_catalog_button.get_global_rect()))
	game.surface_status_button.pressed.emit()
	await process_frame
	assert(game.expedition_hud.status_screen.visible)
	game.expedition_hud.status_screen.gear_buttons.suit.pressed.emit()
	assert(game.inventory_window.visible and not is_instance_valid(game.repair_preview))
	game.inventory_window.hide()
	game.expedition_hud.status_screen.hide()
	var layer := CanvasLayer.new()
	game.add_child(layer)
	game._shaft_transition_active = true
	game._animate_lift_departure(layer,false)
	var boarded := false
	var lowered := false
	for frame in 600:
		await process_frame
		if game._lift_boarding > 0.0: boarded = true
		if game._lift_departure_step > 0.0:
			assert(game._lift_boarding == 1.0)
			lowered = true
		if lowered and game._lift_boarding == 0.0: break
	assert(boarded and lowered and game._lift_departure_step == 0.0)
	game._shaft_transition_active = false
	game.current_level = 1
	game.surface_mode = false
	game._update_view_mode_ui()
	assert(not game.surface_status_button.visible)
	game.unit_position = game.world.caves[game.world.entry].position
	game.moving = false
	assert(game._can_use_workshop())
	game.expedition_hud.status_screen.present()
	game.expedition_hud.status_screen.gear_buttons.helmet_light.pressed.emit()
	assert(game.inventory_window.visible and not is_instance_valid(game.repair_preview))
	print("BOTH_BASES_DIRECT_INVENTORY_OK")
	print("SURFACE_STATUS_AND_LIFT_OK")
	game.queue_free()
	for i in 4: await process_frame
	quit()
