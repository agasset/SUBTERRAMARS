extends SceneTree

const Harness = preload("res://scripts/organism_preview.gd")
const Rules = preload("res://scripts/campaign_rules.gd")
const Store = preload("res://scripts/local_save_store.gd")

func _initialize() -> void:
	_run.call_deferred()

func _check_icons(game, biome: int) -> void:
	var icons = game._p174_biome_detail.find_children("ActiveModifier", "TextureRect", true, false)
	var required := Rules.required_modifiers(biome)
	assert(icons.size() == required.size())
	for i in range(required.size()):
		var id = required[i]
		var slot = game.EQUIPMENT_MODIFIERS[id][0]
		if game.equipped_modifiers.get(slot) == id:
			var expected = game._modifier_texture(game.EQUIPMENT_MODIFIERS.keys().find(id))
			assert(icons[i].texture != null and icons[i].texture.region == expected.region and expected.region.has_area())
		else:
			assert(icons[i].texture == null)

func _check_access_orders(game) -> void:
	var order: Array = game.campaign_biome_order
	var equipped: Dictionary = game.equipped_modifiers.duplicate()
	var owned: Dictionary = game.owned_modifiers.duplicate()
	var scanner: int = game.bio_scanner_tier
	# A pending scan from the current biome must not become an entry requirement.
	game.campaign_biome_order = [1,10,4,7,13,16,19,20]
	game.inactive_levels[3] = game._level_snapshot().duplicate(true)
	game.inactive_levels[3].world.next_biome_exit_announced_v1 = true
	var room: int = game.world.entry
	var explored: Dictionary = game.explored_caves.duplicate()
	var flora: Dictionary = game.flora_sites.duplicate()
	var species: Dictionary = game.flora_species_by_room.duplicate()
	game.explored_caves[room] = true
	game.flora_sites[room] = game.world.caves[room].position
	game.flora_species_by_room[room] = "molsa_ferrica"
	assert(game._modifiers_needed_in_discovered_rooms().has("scanner_ferric"))
	game._p174_filter_selected(1)
	for id in game.modifier_buttons:
		assert(game.modifier_buttons[id].visible == (id in ["helmet_water", "suit_water", "boots_water"]))
	game.explored_caves.assign(explored)
	game.flora_sites.assign(flora)
	game.flora_species_by_room.assign(species)
	game.inactive_levels.erase(3)
	game._p174_filter_selected(0)
	print("GARDEN_FILTER_OK")
	game.bio_scanner_tier = 2
	var expected := {4:"crystalline", 7:"gel", 10:"aigua", 13:"calent", 16:"abyssal", 19:"threshold", 20:"core"}
	for id in game.EQUIPMENT_MODIFIERS:
		game.owned_modifiers[id] = true
	var middle := [10, 4, 7, 13, 16]
	for rotation in range(5):
		game.campaign_biome_order = [1] + middle + [19,20]
		for boundary in [3,6,9,12,15,18,19]:
			var biome: int = game.campaign_biome_order[Rules.STARTS.find(boundary + 1)]
			game.inactive_levels[boundary] = game._level_snapshot().duplicate(true)
			game.inactive_levels[boundary].world.next_biome_exit_announced_v1 = true
			assert(game._p173_next_boundary() == boundary)
			assert(not Rules.requirement_met(game, biome))
			assert(game._biome_transition_ready(boundary))
			var helmet: String = Rules.required_modifiers(biome)[0]
			game.owned_modifiers.erase(helmet)
			assert(not game._biome_transition_ready(boundary))
			game.owned_modifiers[helmet] = true
			game._notice_biome_exit_requirement(boundary)
			assert(game._p174_selected_depth == boundary + 1)
			assert(game.inventory_window.visible and game.inventory_tabs.current_tab == 5)
			assert(game._p174_biome_detail.get_child(0).text == game.DEPTH_ZONE_NAMES[biome])
			game.inventory_window.hide()
			var plan: Dictionary = game._preparation_plan(boundary + 1)
			assert(plan.biome == biome)
			for slot in ["casc","vestit","botes"]:
				var id: String = plan.changes[slot]
				assert(game.EQUIPMENT_MODIFIERS[id][3] == expected[biome])
				assert(game._p173_required(boundary).has(id))
			game.equipped_modifiers.merge(plan.changes, true)
			assert(game._biome_transition_ready(boundary))
			game.inactive_levels.erase(boundary)
		middle.push_back(middle.pop_front())
	game.campaign_biome_order = order
	game.equipped_modifiers.assign(equipped)
	game.owned_modifiers.assign(owned)
	game.bio_scanner_tier = scanner
	game._p174_selected_depth = 1
	print("BIOME_ACCESS_35_OK")

func _run() -> void:
	root.size = Vector2i(1440, 900)
	var game = Harness.PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
	if OS.get_cmdline_user_args().has("--saved-copy"):
		assert(game._resume_autosave())
		print("PROFILE depth=", game.current_level, " order=", game.campaign_biome_order, " equipped=", game.equipped_modifiers)
		for id in Rules.required_modifiers(1):
			assert(game.owned_modifiers.has(id))
	game._clear_profile_progress()
	assert(await game._new_world(134027))
	assert(Rules.requirement_met(game, 1))
	_check_access_orders(game)
	assert(game._preparation_plan(4).is_empty())
	game._p174_refresh_biomes()
	var list = game._p174_biome_list
	_check_icons(game, 1)
	assert(list.get_child_count() == 2 and list.get_child(1).text == game.DEPTH_ZONE_NAMES[1])
	var original: Dictionary = game.equipped_modifiers.duplicate()
	var saved: Dictionary = game._capture_saved_game().duplicate(true)
	saved.erase("discovered_biomes")
	saved.deepest_reached = 20
	saved.owned_modifiers = {"helmet_hot": true}
	saved.equipped_modifiers = {"casc": "helmet_hot"}
	game._restore_saved_game(saved)
	game._p174_refresh_biomes()
	assert(list.get_child_count() == 2 and game.deepest_reached == 20)
	assert(game.equipped_modifiers.casc == "helmet_hot" and game.owned_modifiers.has("helmet_oxide"))
	game._apply_equipment_modifier("helmet_oxide")
	assert(game.equipped_modifiers == original)
	var biome: int = game._biome_at_depth(4)
	var ids := Rules.required_modifiers(biome)
	game.profile_storage = Vector4i(3,0,0,1)
	game._apply_equipment_modifier(ids[0])
	assert(game.equipped_modifiers == original and game.owned_modifiers.has(ids[0]))
	assert(game.profile_storage == Vector4i.ZERO)
	game.inactive_levels[3] = {"world": {"next_biome_exit_announced_v1": true}}
	game._p174_refresh_biomes()
	assert(list.get_child_count() == 3 and list.get_child(2).text == game.DEPTH_ZONE_NAMES[biome] + " · Proper")
	assert(game._preparation_plan(4).changes.size() == 1)
	assert(game._preparation_plan(7).is_empty())
	game.inactive_levels.erase(3)
	game.discovered_biomes[biome] = true
	var sizes := {}
	for pass_id in range(2):
		for tab in [1, 3, 4, 0, 2, 5]:
			game._open_inventory_tab(tab)
			for i in range(5): await process_frame
			assert(game.inventory_tabs.current_tab == tab)
			if pass_id == 0: sizes[tab] = game.inventory_window.size
			else: assert(sizes[tab] == game.inventory_window.size)
			game.inventory_window.hide()
	print("TABS ", sizes)
	game._open_inventory_tab(5)
	game._p174_select_biome(4)
	_check_icons(game, biome)
	game._p174_filter_selected(2)
	game._p174_open_equipment("vestit")
	assert(game.equipment_tabs.current_tab == game.equipment_modifier_pages.vestit)
	assert(game.modifier_buttons[ids[1]].visible)
	game._open_inventory_tab(5)
	var resources: Vector4i = game.profile_storage
	for confirm in [false, true, true]:
		game._preview_preparation(4)
		var popup = game.inventory_window.get_child(-1)
		assert(popup is ConfirmationDialog)
		popup.hide()
		if confirm: popup.confirmed.emit()
		else: popup.canceled.emit()
		await process_frame
		_check_icons(game, biome)
		if not confirm:
			assert(game.equipped_modifiers == original)
		elif not game.owned_modifiers.has(ids[1]):
			assert(game.equipped_modifiers.casc == ids[0] and not Rules.requirement_met(game, biome))
			for id in ids: game.owned_modifiers[id] = true
	assert(game.profile_storage == resources and Rules.requirement_met(game, biome))
	var helmet_checked := false
	for menu in game.modifier_menus:
		if menu.get_meta("equipment_slot") == "casc":
			helmet_checked = menu.get_meta("gear_color") == Color("72f5ad") and menu.tooltip_text.contains(game.EQUIPMENT_MODIFIERS[ids[0]][1])
	assert(helmet_checked)
	print("PATCH_179_ICONS_OK")
	game.inventory_window.hide()
	var snapshot: Dictionary = game._capture_saved_game().duplicate(true)
	if OS.get_cmdline_user_args().has("--saved-copy"):
		assert(OS.get_user_data_dir().replace("\\", "/").contains("/tmp/p177/"))
		var slot := Store.profile_id("Prova 177")
		assert(Store.write_profile(slot, "Prova 177", snapshot) == OK)
		snapshot = Store.read_profile(slot, game._valid_saved_game).game
	game._restore_saved_game(snapshot)
	assert(Rules.requirement_met(game, biome))
	print("PREPARATION OK ", biome)
	# PreviewGame omet el renderitzador de campanya. Prova la lògica dels trajectes.
	game.hide()
	for zone in Rules.STARTS:
		game.equipped_modifiers.clear()
		game.bio_scanner_tier = 2 if zone == 19 else 0
		for id in Rules.required_modifiers(zone):
			assert(not Rules.requirement_met(game, zone))
			game.equipped_modifiers[game.EQUIPMENT_MODIFIERS[id][0]] = id
		assert(Rules.requirement_met(game, zone))
		game.suit_integrity = 0
		assert(not Rules.requirement_met(game, zone))
		game.suit_integrity = 100
	game.equipped_modifiers.assign(original)
	await game._descend_to_level_one()
	for depth in [2, 3]: await game._change_underground_level(depth, -1)
	game.discovered_biomes.erase(biome)
	game.deepest_reached = 3
	var arrivals: Array[int] = []
	node_added.connect(func(node: Node) -> void:
		if node.get_script() == preload("res://scripts/biome_arrival.gd"):
			arrivals.append(game.current_level)
	)
	game.selected_cave = game.descent_access
	game.current_cave_id = game.descent_access
	game.unit_position = game._level_access_position(game.descent_access)
	game.explored_caves[game.descent_access] = true
	game.moving = false
	game.analysis_mode = true
	# Aïllem el requisit del bioma.
	game.ladder_uses_spent = game._ladder_capacity() - 1
	game.ladder_wear = 0
	var spent: int = game.ladder_uses_spent
	game.owned_modifiers.erase(ids[0])
	game.world.erase("next_biome_exit_announced_v1")
	await game._descend_to_lower_level()
	assert(game.current_level == 3 and game.ladder_uses_spent == spent)
	assert(game.inventory_window.visible and game.inventory_tabs.current_tab == 5)
	assert(game._p174_selected_depth == 4 and game.depth_trip_target == -1)
	game.inventory_window.hide()
	game.owned_modifiers[ids[0]] = true
	assert(game._can_descend_to_lower_level())
	await game._descend_to_lower_level()
	assert(game.depth_trip_dialog.visible and game.equipped_modifiers == original)
	game.depth_trip_dialog.hide()
	game.depth_trip_dialog.canceled.emit()
	assert(game.current_level == 3 and game.ladder_uses_spent == spent and game.equipped_modifiers == original)
	await game._descend_to_lower_level()
	game.depth_trip_dialog.hide()
	await game.pending_depth_action.call()
	assert(game.current_level == 4 and Rules.requirement_met(game, biome))
	assert(arrivals == [4] and not game._shaft_transition_active)
	await game._finish_return_to_entry()
	assert(arrivals == [4])
	assert(game.current_level == 3 and Rules.requirement_met(game, 1))
	print("SHAFT OK")
	game.teleport_portals_installed.assign({1:true, 4:true})
	await game._change_underground_level(4, -1, false, game._preparation_plan(4).changes)
	var oxygen: float = game.oxygen_seconds
	await game._perform_fast_travel(1, 18, 6)
	assert(game.current_level == 4 and game.oxygen_seconds == oxygen)
	assert(game.inventory_window.visible and game.inventory_tabs.current_tab == 5)
	assert(game._p174_selected_depth == 1)
	game.inventory_window.hide()
	for destination in [1, 4, 0]:
		if destination > 0: game.equipped_modifiers.merge(game._preparation_plan(destination).changes, true)
		game._request_fast_travel(destination)
		assert(game.depth_trip_dialog.visible)
		game.depth_trip_dialog.hide()
		await game.pending_depth_action.call()
		assert(game.current_level == destination)
	print("PORTALS OK")
	game._p174_refresh_biomes()
	assert(list.get_child_count() == 3 and list.get_child(2).text == game.DEPTH_ZONE_NAMES[biome])
	await game._restart_current_run()
	game._p174_refresh_biomes()
	assert(list.get_child_count() == 2)
	assert(game.owned_modifiers.has(ids[0]) and Rules.requirement_met(game, 1))
	game.expedition_record.outcome = "Mort"
	await game._restart_after_death()
	assert(game.owned_modifiers.has(ids[0]) and Rules.requirement_met(game, 1))
	assert(game._preparation_plan(4).is_empty())
	game._p174_refresh_biomes()
	assert(list.get_child_count() == 2)
	print("PATCH_178_BIOMES_OK")
	print("PATCH_177_OK")
	game.queue_free()
	await process_frame
	await process_frame
	quit()
