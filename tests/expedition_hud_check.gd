extends SceneTree

const PixelFrame = preload("res://scripts/pixel_frame.gd")
var game
var preview
func _initialize() -> void: _run.call_deferred()

func _shot(id: String) -> void:
	for i in range(4):
		preview.sync(game)
		game.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.resize(1440,roundi(image.get_height()*1440.0/image.get_width()),Image.INTERPOLATE_LANCZOS)
	assert(image.save_png("res://tmp/hud255_"+id+".png")==OK)

func _click(button: Button) -> void:
	await _click_at(button.get_global_rect().get_center())

func _click_at(point: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = point
	root.push_input(motion,true)
	for pressed in [true,false]:
		var click := InputEventMouseButton.new()
		click.position = point
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		root.push_input(click,true)
	await process_frame
	await process_frame

func _run() -> void:
	game = preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game._install_pause_system()
	game.game_audio.set_enabled(false)
	preview = preload("res://scripts/campaign_3d_preview.gd").new()
	game._p81_preview = preview
	game.add_child(preview)
	preview.show_legend = false
	assert(await game._new_world(134027))
	game.current_level = 1
	game.dev_mode = true
	game.surface_mode = false
	game.analysis_mode = true
	game._ensure_solid_room_rocks()
	game.revealed_mask.fill(1)
	var id := 3
	game.current_cave_id = id
	game.selected_cave = id
	game.world["drone_lit_rooms"] = {id:true}
	game.explored_caves[id] = true
	game.unit_position = game.world.caves[id].position
	game.zoom_level = game._analysis_zoom_for_cave(id)
	game._focus_world_position(game.unit_position,game.zoom_level)
	await preview.prepare_stratum(game,id)
	preview.set_active(true)
	game.materials_in_pack = 28
	game.health = 50
	game.suit_integrity = 12
	game.helmet_integrity = 58
	game.backpack_integrity = 81
	game.oxygen_tank_integrity = 37
	game.bio_scanner_integrity = 74
	game.defence_state.weapon_integrity = 46
	game.supply_drone_integrity = 65
	game.fatigue = 90
	game.medkits = 1
	game.repair_kit_uses_spent = 0
	game.oxygen_seconds = game._oxygen_capacity()*0.33
	game.oxygen_cartridges = 4
	game.flashlight_spares = 1
	game.defence_state.weapon_batteries = 1
	game._record_dead_explorer()
	game.world.dead_explorer_v1 = {"id":game.death_corpses_by_biome[1].id,"biome":1,"position":game.unit_position+Vector2(12,4)}
	game._update_view_mode_ui()
	game._update_map_stats()
	game._update_equipment_display()
	game._refresh_operational_status()
	game._layout_panels()
	var hud = game.expedition_hud
	var tab := InputEventKey.new()
	tab.keycode = KEY_TAB
	tab.pressed = true
	assert(game.equipment_bar.visible and not hud.compact and not hud.mission_panel.visible and not hud.controls.weapon.visible)
	for pair in [[100,"71e7b6"],[99,"5ee7f2"],[75,"5ee7f2"],[74,"ffe165"],[50,"ffe165"],[49,"ffac60"],[25,"ffac60"],[24,"ff8980"],[0,"ff8980"]]:
		assert(hud.StatusScreen.percentage_color(pair[0])==Color(pair[1]))
		for i in range(6):
			var meter: ProgressBar = game.level_progress_meters[i]
			meter.value = pair[0]
			assert(meter.get_theme_stylebox("fill").bg_color == Color(pair[1]))
			assert(meter.get_parent().get_parent().get_meta("meter_fill").bg_color == Color(pair[1]))
			assert(game.level_progress_values[i].get_theme_color("font_color") == Color(pair[1]))
	for supply in ["helmet_light","oxygen_tank","weapon"]:
		assert(game._charge_color(supply,12)==game.CYAN)
	assert(game.inventory_strip_meters[game.STRIP_OXYGEN_SLOT].get_theme_stylebox("fill").bg_color==game.CYAN)
	var sample := [12,25,50,75,90,100]
	for i in range(6):
		game.level_progress_values[i].text = "%d%%" % sample[i]
		game.level_progress_meters[i].value = sample[i]
	await _shot("trams")
	game._update_level_progress()
	print("HUD_THRESHOLDS_OK")
	_check_card_colors()
	assert(game.inventory_strip_values[19].text.ends_with("46%"))
	assert(not game._equipment_selector_condition("weapon").critical)
	assert(game._equipment_selector_condition("suit").critical)
	await _shot("detall")
	var bottom: float = game.supply_drone_hud_card.get_global_rect().end.y
	for section in game.equipment_bar.get_child(0).get_children():
		for grid in section.find_children("*","GridContainer",true,false):
			# Resources stack vertically. Only their last row shares the equipment baseline.
			if section == game.hud_resources_section:
				assert(grid.columns == 1 and grid.get_child_count() == 4)
				assert(absf(grid.get_child(-1).get_global_rect().end.y-bottom)<1.5)
				continue
			for card in grid.get_children():
				if card is PanelContainer and card.is_visible_in_tree():
					assert(absf(card.get_global_rect().end.y-bottom)<1.5)
	assert(game.modifier_menus.size()==8)
	for gear: MenuButton in game.modifier_menus:
		assert(gear.has_meta("gear_color") and gear.text.is_empty())
		assert(gear.visible == (gear.get_popup().item_count > 0))
		if gear.visible:
			assert(absf(gear.get_rect().get_center().y - gear.get_parent().size.y + game.HUD_BADGE_BOTTOM) < 1)
		if gear.get_meta("equipment_slot") == "casc":
			var light_before: bool = game.flashlight_on
			await _click(gear)
			assert(gear.get_popup().visible and game.flashlight_on == light_before)
			gear.get_popup().hide()
			await process_frame
			var installed: String = game.equipped_modifiers.casc
			game.equipped_modifiers.erase("casc")
			game._update_modifier_menus()
			assert(gear.visible and gear.get_meta("gear_color") == Color("ffac60"))
			await _shot("modificadors")
			game.equipped_modifiers.casc = installed
			game._update_modifier_menus()
			assert(gear.visible and gear.get_meta("gear_color") == Color("72f5ad"))
	print("HUD_GEAR_OK")
	await _click(hud.controls.status)
	assert(hud.status_screen.visible and paused)
	assert(hud.status_screen.icons.pulse_spare == game.PULSE_SPARE_ICON)
	assert(game.PULSE_SPARE_ICON.get_width() == 96)
	await _shot("estat")
	var actions: Dictionary = hud.status_screen.buttons
	for key in ["inventory","equipment","drone","research","catalog","report","fix"]:
		var button: Button = actions[key]
		assert(button.icon != null)
		assert(button.get_theme_stylebox("normal").key_style == (PixelFrame.ButtonSkin.COPPER if key == "fix" else PixelFrame.ButtonSkin.MECHANICAL))
		assert(button.get_combined_minimum_size().x <= button.size.x)
	assert(actions.network.get_theme_stylebox("normal").key_style == PixelFrame.ButtonSkin.TERMINAL)
	assert(game.inventory_tabs.get_theme_stylebox("tab_selected").key_style == PixelFrame.ButtonSkin.TERMINAL)
	assert(game.game_audio._clip("key").get_length() > 0.05)
	assert(actions.inventory.button_down.is_connected(game.game_audio._key_sound))
	assert(game.inventory_tabs.get_tab_bar().tab_clicked.is_connected(game.game_audio._key_sound))
	var key_button: Button = actions.inventory
	var rest: PixelFrame = key_button.get_theme_stylebox("normal")
	var pressed: PixelFrame = key_button.get_theme_stylebox("pressed")
	assert(pressed.get_margin(SIDE_TOP) > rest.get_margin(SIDE_TOP))
	assert(key_button.get_theme_stylebox("disabled").key_state == "disabled")
	key_button.button_up.emit()
	var release: Tween = key_button.get_meta("key_return")
	release.custom_step(0.02)
	assert(rest.travel > 0.0 and rest.travel < 1.0)
	release.custom_step(0.12)
	assert(is_zero_approx(rest.travel))
	print("BUTTONS_OK")
	await _check_network(hud.status_screen)
	for item in hud.status_screen.gear_buttons.values():
		assert(item.visible)
		assert(item.position.y + item.size.y < 500)
	hud.status_screen.buttons["close"].pressed.emit()
	assert(not paused and not hud.compact)
	game._input(tab)
	game.defence_state.weapon_batteries = 2
	game.defence_state.energy = game.defence_system.weapon_capacity(game.defence_state.weapon_tier)*0.5
	hud._refresh()
	assert(hud.strip_bars.weapon.value==46 and hud.strip_bars.pulse_spare.value==50)
	assert(hud.controls.pulse_spare.disabled and hud.strip_values.pulse_spare.text.contains("+2"))
	for strip_key in hud.strip_bars:
		var strip_frame: PixelFrame = hud.controls[strip_key].get_theme_stylebox("normal")
		assert(strip_frame.border_color == hud.strip_bars[strip_key].get_theme_stylebox("fill").bg_color,strip_key)
		assert(strip_frame.bg_color == hud.StatusScreen.card_fill(strip_frame.border_color),strip_key)
	await _shot("camp")
	await _check_panel_editor()
	var saved_portals: Dictionary = game.teleport_portals_installed
	game.teleport_portals_installed = {1:true,2:true,3:true}
	game._refresh_depth_selector()
	await _shot("profunditat")
	_check_instruments()
	for level in range(4,21): game.teleport_portals_installed[level] = true
	game._refresh_depth_selector()
	for frame in range(4): await process_frame
	hud.center_depth(20)
	await _shot("llista")
	_check_instruments()
	assert(hud.depth_scroll.scroll_vertical > 0)
	var bounds: Rect2 = hud.depth_scroll.get_global_rect()
	var last: Rect2 = game.depth_rows[20].get_global_rect()
	assert(bounds.grow(0.01).encloses(last))
	game.teleport_portals_installed = saved_portals
	game._refresh_depth_selector()
	await _click(game.pause_button)
	assert(paused and game.pause_screen.is_visible_in_tree())
	game._layout_panels()
	await _shot("pausa")
	assert(game.pause_screen.get_global_rect().encloses(game.get_viewport_rect()))
	assert(game.pause_resume_button.get_global_rect().get_center().distance_to(game.get_viewport_rect().get_center())<110)
	await _click(game.pause_resume_button)
	assert(not paused and not game.pause_screen.visible)
	game.defence_state.energy = 0
	hud._refresh()
	await _click(hud.controls.pulse_spare)
	hud._refresh()
	assert(game.defence_state.weapon_batteries==1 and hud.strip_bars.pulse_spare.value==100)
	await _click(hud.controls.status)
	assert(hud.status_screen.visible and paused)
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	root.push_input(esc,true)
	await process_frame
	assert(not paused and hud.compact)
	await _click(hud.controls.status)
	var uses_before: int = game.repair_kit_uses_spent
	var helmet_before: float = game.helmet_integrity
	await _click(hud.status_screen.gear_buttons.helmet_light)
	assert(game.repair_preview.visible and not game.repair_preview.get_ok_button().disabled)
	await _shot("repara_o_inventari")
	game.repair_preview.get_ok_button().pressed.emit()
	await process_frame
	assert(game.repair_kit_uses_spent == uses_before+1 and game.helmet_integrity > helmet_before)
	assert(paused and hud.status_screen.visible and not game.repair_preview.visible)
	game.helmet_integrity = helmet_before
	game.repair_kit_uses_spent = game._repair_kit_capacity()
	await _click(hud.status_screen.gear_buttons.suit)
	assert(game.repair_preview.get_ok_button().disabled)
	game.repair_preview.get_cancel_button().pressed.emit()
	await process_frame
	assert(not game.field_repair_menu.visible and not game.repair_preview.visible)
	game.repair_kit_uses_spent = uses_before
	await _click(hud.status_screen.gear_buttons.suit)
	await process_frame
	assert(game.repair_preview.visible and game.repair_inventory_button.visible and paused)
	assert(game.repair_pending == game.FieldRepair.SUIT)
	game.repair_inventory_button.pressed.emit()
	await process_frame
	assert(game.repair_kit_uses_spent == uses_before)
	assert(game.equipment_sidebar_buttons[game.equipment_tabs.current_tab].get_meta("equipment_id") == "suit")
	print("STATUS_REPAIR_CHOICE_OK")
	assert(paused and hud.status_screen.visible and game.inventory_window.visible and game.inventory_tabs.current_tab==3)
	for button in game.equipment_sidebar_buttons:
		var id_key: String = button.get_meta("equipment_id")
		if id_key not in ["suit","weapon","helmet_light"]: continue
		var title: Label = button.get_meta("equipment_selector_name")
		assert(not title.text.begins_with("!"))
		var frame: PixelFrame = button.get_theme_stylebox("normal")
		assert(frame.border_color == hud.StatusScreen.percentage_color(game._equipment_selector_condition(id_key).integrity))
		assert(frame.border_width_top == (2 if id_key=="suit" else 1))
		if id_key=="helmet_light":
			game.equipment_faults["casc"] = true
			game._refresh_equipment_sidebar()
			assert(title.text.begins_with("!") and button.get_theme_stylebox("normal").border_width_top == 2)
			game.equipment_faults.erase("casc")
			game._refresh_equipment_sidebar()
			assert(not title.text.begins_with("!") and button.get_theme_stylebox("normal").border_width_top == 1)
	var control_font: Font = game.menu_theme.get_font("font","Button")
	assert(game.inventory_tabs.get_tab_bar().get_theme_font("font") == control_font)
	assert(game.inventory_window.get_ok_button().get_theme_font("font") == control_font)
	assert(hud.status_screen.buttons.report.get_theme_font("font") == control_font)
	assert(game.pause_button.get_theme_font("font") == game.UI.body_font())
	for symbol in "ÀÈÉÍÏÒÓÚÜÇ0123456789%→↑↓Ⅱ★☆○●◎⚠✚▧└─₂":
		assert(game.UI.body_font().has_char(symbol.unicode_at(0)),symbol)
	assert(game.level_title_label.get_theme_font("font") == game.UI.body_font())
	assert(hud.status_screen.tasks.get_theme_font("normal_font") == game.UI.body_font())
	await _shot("taller")
	game.inventory_window.hide()
	assert(paused)
	await process_frame
	assert(paused and hud.status_screen.visible)
	for key in ["report","fix","inventory","equipment","research","catalog","objectives","drone"]:
		var button: Button = hud.status_screen.buttons[key]
		if button.disabled: continue
		await _click(button)
		await process_frame
		assert(paused and hud.status_screen.visible)
		assert(hud.status_screen.board.process_mode == Node.PROCESS_MODE_DISABLED)
		if key == "report": await _shot("diagnostic")
		if key in ["inventory","drone","research","catalog"]: await _shot(key)
		var popup_window: Window
		for candidate in game.pause_windows:
			if is_instance_valid(candidate) and candidate.visible: popup_window = candidate
		assert(is_instance_valid(popup_window))
		popup_window.hide()
		await process_frame
		assert(paused and hud.status_screen.visible)
		assert(hud.status_screen.board.process_mode != Node.PROCESS_MODE_DISABLED)
		print("STATUS_RETURN_OK ", key)
	hud.status_screen.hide()
	assert(not paused)
	assert(hud.compact and not game.equipment_bar.visible and hud.controls.corpse.visible)
	assert(game._over_ui(hud.controls.medkit.get_global_rect().get_center()))
	assert(not game._over_ui(game.get_viewport_rect().size/2))
	_check_instruments()
	await _check_corpse_panel()
	await _click(hud.controls.corpse)
	assert(game.dead_corpse_details.visible and not game.dead_corpse_details.choices.is_empty())
	game.dead_corpse_details.hide()
	var saved_tool: float = game.mining_tool_integrity
	var saved_faults: Dictionary = game.equipment_faults
	game.equipment_faults = saved_faults.duplicate()
	game.equipment_faults[game.FIELD_REPAIR_FAULTS[game.FieldRepair.MINING_TOOL]] = true
	game.mining_tool_integrity = 0
	await _click(hud.controls.suit)
	assert(game.field_repair_menu.visible)
	await _shot("reparacions")
	assert(game.ui_root.theme != game.menu_theme and game.menu_shade.visible)
	var before_repair: int = game._repair_kit_uses_left()
	game.field_repair_buttons[game.FieldRepair.MINING_TOOL].pressed.emit()
	await process_frame
	assert(game.repair_preview.visible and not game.field_repair_menu.visible)
	await _shot("confirmacio")
	game.repair_preview.hide()
	game.repair_preview.canceled.emit()
	await process_frame
	await process_frame
	assert(game.field_repair_menu.visible and game._repair_kit_uses_left() == before_repair)
	for i in range(game.field_repair_meters.size()):
		var meter: ProgressBar = game.field_repair_meters[i]
		_check_color(game.field_repair_status[i],meter)
		assert(meter.get_theme_stylebox("fill").bg_color == hud.StatusScreen.percentage_color(meter.value))
		for state in ["normal","disabled","hover","pressed"]:
			var frame: PixelFrame = game.field_repair_buttons[i].get_theme_stylebox(state)
			assert(frame.border_color == meter.get_theme_stylebox("fill").bg_color)
			assert(is_equal_approx(frame.bg_color.h, frame.border_color.h))
			if i == game.FieldRepair.MINING_TOOL: assert(frame.border_width_top == 2)
	game.mining_tool_integrity = saved_tool
	game.equipment_faults = saved_faults
	for slot in game.equipment_overview_status:
		_check_color(game.equipment_overview_status[slot],game.equipment_overview_meters[slot].wear)
	print("REPAIR_COLORS_OK")
	game.field_repair_menu.hide()
	assert(game.navigation_panel.visible)
	_check_instruments()
	await _shot("nav")
	await _click(hud.controls.mode)
	assert(game.equipment_bar.visible and not hud.compact)
	game._input(tab)
	assert(hud.compact)
	_check_instruments()
	await _click(hud.controls.medkit)
	assert(game.health > 50 and game.medkits==0)
	game.oxygen_cartridges = 1
	game.oxygen_seconds = 15
	game.flashlight_spares = 1
	game.flashlight_charge = 10
	game._update_equipment_display()
	hud._refresh()
	assert(hud.strip_values.oxygen_spare.text.contains("+1") and hud.strip_values.helmet_spare.text.contains("+1"))
	assert(hud.controls.reserve.visible and hud.controls.spare.visible)
	await _shot("manual")
	_check_instruments()
	await _click(hud.controls.reserve)
	await _click(hud.controls.spare)
	assert(game.oxygen_cartridges==0 and game.flashlight_spares==0)
	assert(game.oxygen_seconds==game._oxygen_capacity() and game._flashlight_charge_percent()==100)
	game.defence_state.weapon_batteries = 0
	game.repair_kit_uses_spent = game._repair_kit_capacity()
	game.ladder_uses_spent = game._ladder_capacity()
	game.flashlight_charge = game._helmet_battery_duration()*0.9
	game.oxygen_seconds = game._oxygen_capacity()*0.33
	game._update_equipment_display()
	hud._refresh()
	assert(game._supply_warning("helmet_light")=="Sense reserves")
	for supply in ["helmet_light","oxygen_tank","weapon"]:
		assert(game._charge_color(supply,33)==Color("ffac60"))
	assert(game.inventory_strip_meters[5].get_theme_stylebox("fill").bg_color == Color("5ee7f2"))
	assert(game._supply_warning("repair_kit")=="Esgotat")
	assert(hud.supply_notices[0].visible and hud.supply_notices[1].visible)
	assert(hud.strip_values.oxygen_spare.text.contains("+0"))
	for key in ["ladder","repair_kit","medkit"]: assert(hud.strip_values[key].text=="Esgotat")
	assert(hud.pack.text.contains("taller"))
	await _shot("avisos_mini")
	assert(not hud.controls.pulse_spare.disabled and not hud.controls.medkit.disabled)
	await _click(hud.controls.pulse_spare)
	assert(game.action_notice_detail.text.contains("taller"))
	game.suit_integrity = 87
	game.equipment_faults["casc"] = true
	game.oxygen_cartridges = 4
	game.oxygen_seconds = game._oxygen_capacity()*0.03
	game.flashlight_spares = 1
	game.flashlight_charge = game._helmet_battery_duration()*0.11
	game._refresh_operational_status()
	hud._refresh()
	assert(hud.strip_values.helmet_light.text=="Esquerdat" and hud.strip_values.helmet_spare.text.contains("+1"))
	assert(hud.controls.helmet_light.get_meta("severity")==2)
	assert(hud.strip_bars.oxygen_spare.value==3 and hud.strip_bars.oxygen_tank.value==37)
	await _shot("avaria")
	_check_instruments()
	var old_load: int = game.materials_in_pack
	game.materials_in_pack = game._backpack_capacity()
	hud._refresh()
	assert(hud.strip_values.backpack.text=="Plena")
	await _shot("plena")
	await _click(hud.controls.backpack)
	assert(game.inventory_window.visible and game.inventory_tabs.current_tab==0)
	game.inventory_window.hide()
	await process_frame
	game.backpack_integrity = 0
	hud._refresh()
	assert(hud.strip_values.backpack.text=="Avariada")
	game.backpack_integrity = 81
	game.materials_in_pack = old_load
	game.repair_kit_uses_spent -= 1
	hud._refresh()
	await _click(hud.controls.helmet_light)
	assert(game.field_repair_menu.visible)
	game.field_repair_menu.hide()
	game.repair_kit_uses_spent += 1
	game.equipment_faults.erase("casc")
	game.suit_integrity = 12
	game.oxygen_cartridges = 0
	game.oxygen_seconds = game._oxygen_capacity()*0.33
	game.flashlight_spares = 0
	game.flashlight_charge = game._helmet_battery_duration()*0.9
	game._update_equipment_display()
	game._refresh_operational_status()
	hud._refresh()
	await _click(hud.controls.mode)
	_check_card_colors()
	await _shot("avisos")
	await _click(hud.controls.status)
	await _shot("reserves")
	assert(game.inventory_strip_meters[game.STRIP_OXYGEN_SLOT].get_theme_stylebox("fill").bg_color==Color("ffac60"))
	hud.status_screen.buttons.report.pressed.emit()
	await _shot("diagnostic")
	game.equipment_alert_dialog.hide()
	await process_frame
	hud.status_screen.hide()
	await _click(hud.controls.mode)
	game.flashlight_charge = 0
	assert(game._supply_warning("helmet_light")=="Esgotat")
	game.flashlight_spares = 1
	assert(game._supply_warning("helmet_light").is_empty())
	game.flashlight_on = true
	game.flashlight_charge = 0.1
	game.oxygen_cartridges = 2
	game.oxygen_seconds = 1.0
	game.defence_state.energy = 0
	game.defence_state.weapon_batteries = 1
	game._update_low_supply_warning(0.0)
	for slot in [game.STRIP_OXYGEN_SLOT,5,19]:
		assert(not game._low_charge_alarm(slot) and not game.warned_low_supplies.has(slot))
	game.game_audio.alarm_clock = 0
	game.game_audio._process(0.01)
	assert(game.game_audio.alarm_clock<=0)
	game.oxygen_cartridges = 0
	game.flashlight_spares = 0
	game.defence_state.weapon_batteries = 0
	for slot in [game.STRIP_OXYGEN_SLOT,5,19]: assert(game._low_charge_alarm(slot))
	game.game_audio._process(0.01)
	assert(game.game_audio.alarm_clock>0)
	game.flashlight_spares = 1
	game._update_flashlight_charge(1.0)
	assert(game.flashlight_charge == 0.1 and game.flashlight_spares == 1)
	game.explored_caves.erase(id)
	game._update_flashlight_charge(0.01)
	assert(game.flashlight_spares==1)
	game._update_flashlight_charge(0.2)
	assert(game.flashlight_on and game.flashlight_spares==0 and game._flashlight_charge_percent()==100)
	game.oxygen_cartridges = 2
	game.oxygen_seconds = 1.0
	assert(game._consume_oxygen(0.5)==0 and game.oxygen_cartridges==2)
	assert(game._consume_oxygen(0.5)==0 and game.oxygen_cartridges==1)
	game.defence_state.weapon_batteries = 3
	game.defence_state.energy = 0
	assert(game.defence_system.reload_weapon(game,true,false))
	assert(not game.defence_system.reload_weapon(game,true,false))
	assert(game.defence_state.weapon_batteries==2)
	assert(hud.auto_supplies.size()==3 and hud.auto_notice.is_visible_in_tree())
	hud._refresh()
	await _shot("canvis")
	_check_instruments()
	await _click(hud.controls.mode)
	assert(hud.detail_notice.is_visible_in_tree())
	await _shot("canvis_complet")
	await _click(hud.controls.mode)
	hud._process(7.0)
	assert(not hud.auto_notice.visible and hud.auto_supplies.is_empty())
	game.flashlight_charge = 0.1
	game._update_flashlight_charge(0.2)
	assert(not game.flashlight_on and game.flashlight_spares==0)
	game.flashlight_spares = 1
	game._update_flashlight_charge(0.1)
	assert(game.flashlight_spares==0 and game._flashlight_charge_percent()==100)
	game.explored_caves[id] = true
	var tunnel: Dictionary = game.world.corridors[0]
	game.current_cave_id = tunnel.a
	game.selected_cave = tunnel.a
	game.unit_position = tunnel.points[tunnel.points.size()/2]
	game.zoom_level = 6.0
	game._focus_world_position(game.unit_position,game.zoom_level)
	game._update_view_mode_ui()
	game._refresh_operational_status()
	game.cave_sonar.queue_redraw()
	for i in range(3): await process_frame
	hud._refresh()
	await _shot("galeria")
	_check_instruments()
	assert(game.cave_sonar_room < 0 and game.cave_sonar.visible)
	assert(game.room_progress_label.text == "GALERIA" and not game.room_details_scroll.visible)
	await _click(hud.controls.map)
	assert(not game.analysis_mode)
	await _shot("mapa")
	for extent in [Vector2i(1440,900),Vector2i(1024,768),Vector2i(1920,1080)]:
		root.size = extent
		root.content_scale_size = extent
		game._layout_panels()
		await process_frame
		for control in hud.controls.values():
			if control.visible: assert(game.get_viewport_rect().grow(1).encloses(control.get_global_rect()))
		_check_instruments()
		assert(not hud.controls.mode.get_global_rect().intersects(hud.controls.status.get_global_rect()))
	game.unit_position = game.world.caves[game.world.entry].position
	game.moving = true
	game.materials_in_pack = 12
	game.medkits = 0
	game._equipment_shortcut("medkit")
	game.moving = false
	var order: AcceptDialog
	for child in game.get_children():
		if child is AcceptDialog and child.visible and child.title == "DRON DE SUBMINISTRAMENTS":
			order = child
	assert(is_instance_valid(order))
	var quantities := order.find_children("*","SpinBox",true,false)
	assert(quantities[game.SUPPLY_DRONE_ORDERS.keys().find("medkit")].value == 1)
	assert(not game._supply_drone_pending and game.materials_in_pack == 12)
	await _shot("comanda")
	order.hide()
	await process_frame
	game.surface_mode = true
	game._update_view_mode_ui()
	game._layout_panels()
	assert(game.depth_diagram.get_parent()==game.depth_panel and not hud.depth_scroll.visible)
	assert(not hud.visible and game.equipment_bar.visible and game.hud_resources_section.is_visible_in_tree())
	game.helmet_integrity = 0
	game.flashlight_spares = 0
	game.repair_kit_uses_spent = 0
	game._update_equipment_display()
	for n in range(4): await process_frame
	await _shot("avaria_fitxa")
	var card_button: Button = game.equipment_shortcuts.helmet_light
	var point: Vector2 = card_button.get_parent().get_global_rect().get_center()
	point.y = card_button.get_parent().get_global_rect().end.y - (game.HUD_BADGE_BOTTOM + 36) * game.equipment_bar.scale.y
	await _click_at(point)
	assert(game.field_repair_menu.visible)
	game.field_repair_menu.hide()
	await process_frame
	game.helmet_integrity = 100
	game.materials_in_pack = 0
	game.profile_storage.x = 0
	game._update_equipment_display()
	await _click(game.equipment_shortcuts.helmet_light)
	assert(game.action_notice_detail.text.contains("ferro") and not game.inventory_window.visible)
	game.materials_in_pack = 12
	await _click(game.equipment_shortcuts.helmet_light)
	assert(game.inventory_window.visible and game.inventory_tabs.current_tab == 3)
	assert(game.equipment_sidebar_buttons[game.equipment_tabs.current_tab].get_meta("equipment_id")=="helmet_light")
	assert(game.materials_in_pack == 12 and game.flashlight_spares == 0)
	await _shot("compra_casc")
	game.inventory_window.hide()
	print("HUD_SHORTCUTS_OK")
	var cover := preload("res://scripts/title_screen.gd").new()
	cover.theme = game.menu_theme
	var title_layer := CanvasLayer.new()
	title_layer.layer = 90
	game.add_child(title_layer)
	game.ui_root.hide()
	title_layer.add_child(cover)
	await _shot("portada")
	title_layer.queue_free()
	print("EXPEDITION_HUD_OK")
	game.queue_free()
	for n in range(4): await process_frame
	quit()

func _check_corpse_panel() -> void:
	var editor = game.hud_layout
	var hud = game.expedition_hud
	for panel in [hud.controls.corpse,game.dead_corpse_notice]:
		assert(editor.panels.corpse == panel and panel.is_visible_in_tree())
		var initial: Rect2 = panel.get_global_rect()
		editor.begin()
		assert(editor.visible and editor.checks.corpse.button_pressed)
		editor._set_rect("corpse",Vector2(420,250),200)
		game._layout_panels()
		assert(panel.get_global_rect().position.distance_to(Vector2(420,250)) < 2)
		assert(absf(panel.get_global_rect().size.x-200)<2)
		editor.checks.corpse.button_pressed = false
		game._update_dead_corpse_notice()
		await process_frame
		assert(not panel.visible)
		editor.checks.corpse.button_pressed = true
		assert(panel.visible)
		editor.finish(false)
		assert(panel.get_global_rect().is_equal_approx(initial))
		hud.cycle()
		await process_frame
	print("HUD_CORPSE_OK")

func _check_panel_editor() -> void:
	var editor = game.hud_layout
	var radar: Control = game.proximity_radar
	var original := radar.get_global_rect()
	editor.begin()
	assert(editor.visible and paused)
	var start := original.end - Vector2(6,6)
	for pressed in [true,false]:
		var click := InputEventMouseButton.new()
		click.position = start if pressed else start + Vector2(32,24)
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		root.push_input(click,true)
		if pressed:
			var move := InputEventMouseMotion.new()
			move.position = start + Vector2(32,24)
			move.button_mask = MOUSE_BUTTON_MASK_LEFT
			root.push_input(move,true)
		await process_frame
	assert(radar.get_global_rect().size.x > original.size.x)
	editor.reset_layout()
	await process_frame
	assert(radar.get_global_rect().is_equal_approx(original))
	editor.toggle_panels.button_pressed = true
	for key in ["depth","radar","legend","record","catalog"]:
		editor.checks[key].button_pressed = not editor.checks[key].button_pressed
	await process_frame
	assert(not radar.visible and not game.depth_panel.visible)
	assert(game.expedition_hud.controls.session.is_visible_in_tree())
	assert(game.map_legend_panel.visible and game.room_details_panel.visible and game.catalogs_panel.visible)
	assert(not game.map_legend_panel.get_global_rect().intersects(game.room_details_panel.get_global_rect()))
	editor.finish(false)
	assert(radar.visible and game.depth_panel.visible and not game.map_legend_panel.visible)
	assert(not paused and not editor.visible)
	print("HUD_LAYOUT_OK")

func _check_instruments() -> void:
	assert(game.navigation_panel.is_visible_in_tree())
	var hud = game.expedition_hud
	assert(hud.mission_panel.is_visible_in_tree())
	var strip: Control = game.level_progress_strip
	var counts: Control = game.level_panel
	assert(strip.is_visible_in_tree() and counts.is_visible_in_tree())
	assert(game.get_viewport_rect().encloses(strip.get_global_rect()))
	assert(game.get_viewport_rect().encloses(counts.get_global_rect()))
	assert(strip.get_global_rect().position.y>=game.level_title_label.get_global_rect().end.y)
	assert(strip.get_global_rect().end.y<=game.room_progress_label.get_global_rect().position.y)
	assert(not strip.get_global_rect().intersects(hud.mission_panel.get_global_rect()))
	assert(not strip.get_global_rect().intersects(counts.get_global_rect()))
	assert(counts.get_global_rect().position.y>=game.pause_button.get_global_rect().end.y)
	for label in [game.cave_count_label,game.exit_count_label,game.blocked_exit_count_label]:
		assert(label.is_visible_in_tree() and not label.text.is_empty())
	for i in range(6):
		var meter: ProgressBar = game.level_progress_meters[i]
		var value: Label = game.level_progress_values[i]
		assert(meter.is_visible_in_tree() and value.is_visible_in_tree())
		assert(value.get_theme_color("font_color")==meter.get_theme_stylebox("fill").bg_color)
	var previous_end := 0.0
	for id in hud.GROUPS["DEFENSA"]:
		var card: Button = hud.controls[id]
		assert(card.position.y == hud.controls.health.position.y and hud.strip_panel.position.y + card.position.y>=hud.bottom)
		assert(card.get_child(0).texture!=null)
	for id in hud.strip_values:
		var b: Button = hud.controls[id]
		assert(b.is_visible_in_tree() and b.size.x>=66)
		assert(b.position.x>=previous_end,id)
		previous_end = b.position.x+b.size.x
		assert(b.size.x>=hud.strip_titles[id].position.x+hud.strip_titles[id].size.x,id)
		assert(b.size.x>=hud.strip_values[id].position.x+hud.strip_values[id].size.x,id)
	assert(previous_end<=hud.controls.map.position.x and hud.controls.map.size.x>=52)
	var occupied := [game.navigation_panel,hud.mission_panel,strip,counts]
	occupied.append_array(game.expedition_hud.controls.values())
	for panel in [game.depth_panel,game.depth_minimap_panel,game.proximity_radar,game.cave_sonar]:
		assert(panel.is_visible_in_tree())
		var rect: Rect2 = panel.get_global_rect()
		assert(game.get_viewport_rect().grow(1).encloses(rect))
		for other in occupied:
			if other.visible: assert(not rect.intersects(other.get_global_rect()),other.name)
		occupied.append(panel)

func _check_card_colors() -> void:
	for slot in [1,3,4,5,9,game.STRIP_BIO_SCANNER_SLOT,game.STRIP_OXYGEN_SLOT,19,20]:
		var bar: ProgressBar = game.equipment_condition_meters.get(slot,game.inventory_strip_meters[slot])
		_check_color(game.inventory_strip_values[slot],bar)
		if game.equipment_consumption_labels.has(slot):
			_check_color(game.equipment_consumption_labels[slot],game.inventory_strip_meters[slot])
	_check_color(game.backpack_hud_level_and_fill,game.backpack_wear_meters[0])
	_check_color(game.inventory_strip_values[game.SUPPLY_DRONE_SLOT],game.supply_drone_hud_wear)
	print("HUD_CARD_COLORS_OK")

func _check_color(label: Label, meter: ProgressBar) -> void:
	assert(label.get_theme_color("font_color")==meter.get_theme_stylebox("fill").bg_color,label.text)

func _check_network(screen) -> void:
	assert(not screen.buttons.network.visible)
	var previous: Dictionary = game.known_martian_relics
	var portals: Dictionary = game.teleport_portals_installed
	game.known_martian_relics = {}
	game.teleport_portals_installed = {}
	for i in range(2): game.known_martian_relics[i] = true
	screen._refresh()
	assert(not screen.buttons.network.visible)
	game.known_martian_relics[2] = true
	screen._refresh()
	assert(screen.buttons.network.visible and screen._network_hint().begins_with("Analitza"))
	await _click(screen.buttons.network)
	assert(screen.network_dialog.visible and screen.visible and paused)
	screen.network_dialog.hide()
	await process_frame
	game.teleport_relic_analysis_done = true
	game.teleport_research_stage = game.TELEPORT_RESEARCH_PHASE_COUNT
	screen._refresh()
	assert(screen._network_hint().begins_with("Falta 1 "))
	for i in range(3,8): game.known_martian_relics[i] = true
	game.teleport_portals_installed[1] = true
	screen._refresh()
	assert(screen._network_hint().begins_with("Falten 4 "))
	await _shot("portals")
	await _click(screen.buttons.network)
	assert(screen.network_dialog.visible and paused)
	await _shot("xarxa")
	screen.network_dialog.hide()
	await process_frame
	for i in range(8,20): game.known_martian_relics[i] = true
	for depth in range(2,6): game.teleport_portals_installed[depth] = true
	screen._refresh()
	assert(screen._network_hint().begins_with("Capacitat"))
	await _click(screen.buttons.network)
	await _shot("maxim")
	screen.network_dialog.hide()
	await process_frame
	game.teleport_portals_installed = portals
	game.known_martian_relics = previous
	game.teleport_research_stage = 0
	game.teleport_relic_analysis_done = false
	screen._refresh()
	assert(screen.visible and paused and not screen.buttons.network.visible)
	print("STATUS_NETWORK_OK")
