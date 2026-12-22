extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game = preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	assert(await game._new_world(134027))
	game.suit_tier = 19
	game.suit_integrity = 46.0
	game.mining_tool = 5
	game.base_facility_levels.refinery = 2
	game.base_facility_levels.storage = 2
	game._certificate_capture_current()
	game.materials_in_pack = 28
	game.quartz_in_pack = 3
	game.magnetite_in_pack = 2
	game.run_storage_research_delta = 5
	for depth in [0,1,0]:
		game.current_level = depth
		game.surface_mode = depth == 0
		game._update_view_mode_ui()
		game._update_inventory_screen()
		game._refresh_equipment_alerts()
		game._layout_panels()
		for n in range(4): await process_frame
		var cards: GridContainer = game.resource_gain_cards[0].get_parent()
		assert(cards.columns == 1 and cards.get_child_count() == 4)
		assert(game.hud_resources_section.size.x < 190)
		var prev := 0.0
		for slot in [0,game.STRIP_QUARTZ_SLOT,game.STRIP_MAGNETITE_SLOT,6]:
			var card: PanelContainer = game.resource_gain_cards[slot]
			assert(card.get_parent() == cards and card.position.y >= prev)
			prev = card.position.y + card.size.y
		assert(game.inventory_strip_values[0].text == "28")
		assert(game.inventory_strip_values[game.STRIP_QUARTZ_SLOT].text == "3")
		assert(game.inventory_strip_values[game.STRIP_MAGNETITE_SLOT].text == "2")
		assert(game.inventory_strip_values[6].text == "5")
		assert(game.helmet_light_card.size.x >= game.HUD_INVENTORY_CARD_WIDTH)
		assert(game._p163_badge_level("suit",20) == 20)
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			var screen := root.get_texture().get_image()
			var y := floori(game.equipment_bar.position.y * screen.get_height()/game.get_viewport_rect().size.y)
			screen.get_region(Rect2i(0,y-6,screen.get_width(),screen.get_height()-y+6)).save_png("res://tmp/hud266_%d.png" % depth)
		game._open_mineral_refinery()
		if depth != 0:
			game._convert_minerals(0,1,1)
			assert(game.materials_in_pack == 28)
		await process_frame
		var opened := false
		for node in root.find_children("*","AcceptDialog",true,false):
			if node is Window and node.title == "Refinadora de minerals" and node.visible:
				opened = true
				node.hide()
				node.queue_free()
		assert(opened == game.surface_mode)
	assert(not game.survival_oxygen.visible and not game.survival_battery.visible)
	game.surface_mode = false
	game.current_level = 1
	game.oxygen_cartridges = 1
	game.oxygen_seconds = 10.0
	game.equipment_faults["casc"] = true
	game.repair_kit_uses_spent = 0
	game._refresh_operational_status()
	assert(not game.survival_supplies.oxygen_tank.visible)
	assert(game.survival_faults.casc.visible)
	assert(game.survival_time.text == game._equipment_time_text(game._vital_forecast().limit))
	game.survival_faults.casc.pressed.emit()
	assert(game.field_repair_menu.visible)
	game.field_repair_menu.hide()
	game.oxygen_cartridges = 0
	game.equipment_faults["casc"] = false
	game._refresh_operational_status()
	assert(game.survival_frame.border_color == game.expedition_hud.StatusScreen.RED)
	assert(game.survival_supplies.oxygen_tank.visible and not game.survival_faults.casc.visible)
	game.surface_mode = true
	game.current_level = 0
	game.materials_in_pack = 0
	game.profile_storage.x = 0
	game.survival_supplies.oxygen_tank.pressed.emit()
	assert(game.action_notice_detail.text.contains("ferro"))
	print("FACILITY_HUD_OK")
	game.queue_free()
	for n in range(4): await process_frame
	quit()
