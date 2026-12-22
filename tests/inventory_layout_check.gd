extends SceneTree
func _initialize() -> void: _run.call_deferred()

func _run() -> void:
	var game = preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game._install_pause_system()
	assert(await game._new_world(134027))
	game.current_level = 0
	game.surface_mode = true
	for id in game.EQUIPMENT_MODIFIERS:
		game.owned_modifiers[id] = true
	game.helmet_integrity = 19
	game.suit_integrity = 6
	game._update_view_mode_ui()
	game._update_equipment_display()
	game._layout_panels()
	var dialog: Window = game.inventory_window
	var tabs: TabContainer = game.inventory_tabs
	game.equipment_tabs.current_tab = 1
	for i in [3,0,1,2,4,5]:
		if not dialog.visible: game._open_inventory_tab(i)
		else: tabs.current_tab = i
		for n in range(7):
			await process_frame
			assert(dialog.size == game._inventory_tab_size(i))
			if n in [0,6]: print("TAB ",i," frame ",n," ",dialog.position," ",dialog.size," target ",game._inventory_tab_size(i)," min ",tabs.get_combined_minimum_size()," page ",game.equipment_tabs.get_combined_minimum_size())
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			image.resize(1440,roundi(image.get_height()*1440.0/image.get_width()),Image.INTERPOLATE_LANCZOS)
			image.save_png("res://tmp/menu220_%d.png"%i)
	_check(game)
	var storage: Vector4i = game.profile_storage
	game.profile_storage = Vector4i(11, 12, 13, 14)
	for outside in [true, false, true]:
		game.surface_mode = outside
		game.current_level = 0 if outside else 1
		game._update_inventory_screen()
		game._refresh_inventory_overview()
		game._refresh_permanent_technology_tab()
		var source: String = game.tr("Motxilla + base exterior" if outside else "Motxilla").to_upper()
		assert(game.workshop_materials_balance.text == source)
		assert(game.technology_research_summary.text.split(" · ")[0] == source)
		var summary: String = game.inventory_overview_resources.text
		assert(summary.to_upper().begins_with(source + (" · " if outside else " ")))
		var expected := Vector4i(game.materials_in_pack, game.quartz_in_pack, game.magnetite_in_pack, game._research_points())
		if outside: expected += game.profile_storage
		for i in 4:
			var key: String = ["iron", "quartz", "magnetite", "points"][i]
			assert(game._p166_workshop_totals[key].text.begins_with(str(expected[i]) + " "))
			assert(game.technology_resource_totals[key].text.begins_with(str(expected[i]) + " "))
			assert(summary.split("\n")[0].split(" · ")[i+1].ends_with(" " + str(expected[i])))
	game.profile_storage = storage
	for extent in [Vector2i(1440,900),Vector2i(1024,768),Vector2i(1920,1080)]:
		root.size = extent
		root.content_scale_size = extent
		game._layout_panels()
		await process_frame
		for i in [0,1,2,4,5,3]:
			tabs.current_tab = i
			for n in range(4): await process_frame
			_check(game)
		for index in range(game.equipment_tabs.get_tab_count()):
			game.equipment_tabs.current_tab = index
			for n in range(3): await process_frame
			_check(game)
			assert(game.equipment_sidebar_buttons[index].button_pressed)
			for button: Button in game.modifier_buttons.values():
				if not button.is_visible_in_tree(): continue
				var tile: Control = button.get_child(0)
				assert(button.get_global_rect().grow(1).encloses(tile.get_global_rect()), button.tooltip_text)
				for child in tile.get_children():
					if child is Label and child.visible:
						assert(tile.get_global_rect().grow(1).encloses(child.get_global_rect()), child.text)
	print("INVENTORY_LAYOUT_OK")
	dialog.hide()
	game.queue_free()
	for n in range(4): await process_frame
	quit()

func _check(game) -> void:
	var dialog: Window = game.inventory_window
	var tabs: TabContainer = game.inventory_tabs
	assert(dialog.size == game._inventory_tab_size(tabs.current_tab))
	assert(dialog.position.y + dialog.size.y <= game.equipment_bar.position.y)
	assert(tabs.scale.x >= 0.65, "Scale %s at %s, page %d, min %s" % [tabs.scale,dialog.size,game.equipment_tabs.current_tab,tabs.get_combined_minimum_size()])
	assert(tabs.get_parent().get_global_rect().grow(1).encloses(tabs.get_global_rect()))
