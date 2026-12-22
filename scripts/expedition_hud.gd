extends Control

# Panels remain children of ui_root so their own drawing and input keep
# working. Positions in this control use a 1440-wide reference viewport.
enum Mode { DETAIL, MINIMAL }
const ENERGY_HINT := "Atura’t per recuperar energia fins al 30% i tornar a córrer. Descansa a la base per arribar al 100%."
const StatusScreen = preload("res://scripts/expedition_status.gd")
var status_screen: StatusScreen
const CYAN := Color("60e9ef")
const WHITE := Color("e4f2f5")
const AMBER := Color("ffbe62")
const RED := Color("ff8580")
const DIM := Color("a4bfca")
const STRIP_HEIGHT := 106
const GROUPS := {
	"SUPERVIVÈNCIA":["health","physical_energy","suit","helmet_light","oxygen_tank","boots","backpack"],
	"SUBMINISTRAMENTS":["oxygen_spare","helmet_spare","medkit","repair_kit"],
	"EXPLORACIÓ":["mining","bio_scanner","beacon","ladder"],
	"DEFENSA":["shield","weapon","pulse_spare"]
}
const TITLES := {"shield":"Escut","weapon":"Polsos","pulse_spare":"Bat. polsos","backpack":"Motxilla",
	"health":"Salut","physical_energy":"Energia","suit":"Vestit","helmet_light":"Casc","oxygen_tank":"Dipòsit","boots":"Botes",
	"oxygen_spare":"Oxigen","helmet_spare":"Bateria","medkit":"Farmaciola","repair_kit":"Repara",
	"mining":"Pic","bio_scanner":"Escàner","beacon":"Balisa","ladder":"Escala"
}
const FAULTS := {"backpack":"Avariada","suit":"Perforat","helmet_light":"Esquerdat","oxygen_tank":"Fuita","boots":"Malmeses","mining":"Malmès","bio_scanner":"Avariat"}
var game
var backdrop := Control.new()
var strip_panel := Control.new()
var mode := Mode.DETAIL
var compact := false
var side_offset := 0.0
var risk_seconds := INF
var risk_cause := ""
var cause_label := Label.new()
var manual_row := HBoxContainer.new()
var supply_notices := []
var mission_panel := PanelContainer.new()
var time_left := Label.new()
var pack := Label.new()
var supply_ok := Label.new()
var auto_notice := Label.new()
var detail_notice := Label.new()
var auto_supplies := {}
var notice_seconds := 0.0

const SUPPLY_NAMES := {"oxygen_tank":"O₂","helmet_light":"Casc","weapon":"Polsos","beacon":"Balises","ladder":"Escales","repair_kit":"Reparacions","medkit":"Farmaciola"}
var controls := {}
var strip_values := {}
var strip_bars := {}
var strip_titles := {}
var group_labels := {}
var h := 810.0
const SONAR_SCALE := 0.78
var depth_scroll := ScrollContainer.new()
var shown_depth := -1
var bottom := 674.0
var tick := 0.0


func setup(owner_game) -> void:
	game = owner_game
	depth_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	depth_scroll.follow_focus = true
	depth_scroll.hide()
	game.depth_panel.add_child(depth_scroll)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game.ui_root.add_child(backdrop)
	game.ui_root.move_child(backdrop,0)
	backdrop.draw.connect(_draw_backdrop)
	name = "ExpeditionHUD"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	_button("mode","Tab · Minimalista",cycle)
	_button("status","ESTAT",open_status)
	_button("session","PARTIDA",game._open_profiles)
	controls.status.add_theme_color_override("font_color",CYAN)
	strip_panel.size = Vector2(1440,STRIP_HEIGHT)
	strip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(strip_panel)
	strip_panel.draw.connect(func() -> void:
		var rect := Rect2(Vector2.ZERO,strip_panel.size)
		strip_panel.draw_rect(rect,Color("061117"),true)
		strip_panel.draw_rect(rect,Color("315462"),false,1))
	_button("map","Mapa",_map).reparent(strip_panel,false)
	_button("corpse","Cadàver",game._open_dead_corpse_details)
	controls.corpse.icon = game.DEAD_EXPLORER_SPRITE
	controls.corpse.add_theme_constant_override("icon_max_width",62)
	_button("photo","Fotografia",game._photograph_subject)
	_button("sample","Recull mostra",game._collect_flora_sample)
	_button("reserve","Reserva O₂",game._use_oxygen_cartridge)
	_button("spare","Canvia bateria",game._replace_helmet_battery)
	_setup_mission_panel()
	_setup_strip()
	controls.shield.tooltip_text = "Protecció de l’escut · Obre el diagnòstic"
	controls.weapon.tooltip_text = "Integritat del projector de polsos · Obre el diagnòstic"
	controls.physical_energy.tooltip_text = ENERGY_HINT
	controls.helmet_spare.tooltip_text = "Encén o apaga la llum del casc. + indica les bateries de recanvi."
	controls.oxygen_spare.tooltip_text = "+ indica les reserves d’oxigen disponibles."
	controls.ladder.tooltip_text = "Confirma el descens quan siguis al costat de l’accés"
	controls.mode.tooltip_text = "Tab · Alterna entre el HUD complet i el minimalista"

const RESERVE_EQUIPMENT := {"oxygen_spare":"oxygen_tank","helmet_spare":"helmet_light","pulse_spare":"weapon"}

func _strip_action(id: String, normal: Callable) -> void:
	var source: String = RESERVE_EQUIPMENT.get(id,id)
	if not game._shortcut_kind(source).is_empty():
		game._equipment_shortcut(source)
	else:
		normal.call()

func _setup_strip() -> void:
	var actions := {"pulse_spare":game._replace_pulse_battery,"helmet_spare":game._toggle_flashlight,"beacon":game._deploy_beacon,
		"ladder":_ladder,"repair_kit":game._open_field_repair_menu,"medkit":game._use_medkit}
	for group in GROUPS:
		var header := Label.new()
		header.text = group
		header.add_theme_font_size_override("font_size",12)
		header.add_theme_color_override("font_color",CYAN)
		header.mouse_filter = Control.MOUSE_FILTER_IGNORE
		strip_panel.add_child(header)
		group_labels[group] = header
		for id in GROUPS[group]:
			var action: Callable = actions.get(id,game._open_equipment_alert_dialog)
			if id in FAULTS: action = _equipment_action.bind(id)
			var b := _button(id,"",_strip_action.bind(id,action))
			b.reparent(strip_panel,false)
			var width := _card_width(id)
			var icon := TextureRect.new()
			icon.texture = game._technology_equipment_icon(id)
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(icon)
			icon.position = Vector2((width-26)*0.5,3)
			icon.size = Vector2(26,26)
			var title := Label.new()
			title.text = TITLES[id]
			title.position = Vector2(1,29)
			title.add_theme_font_size_override("font_size",12)
			strip_titles[id] = title
			var value := Label.new()
			value.position = Vector2(1,45)
			value.size = Vector2(width-2,20)
			value.add_theme_font_size_override("font_size",14)
			strip_values[id] = value
			for label in [title,value]:
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				label.mouse_filter = Control.MOUSE_FILTER_IGNORE
				b.add_child(label)
			title.size = Vector2(width-2,17)
			if id in ["beacon","ladder","repair_kit","medkit"]: continue
			var bar: ProgressBar = game._new_resource_meter(100,CYAN)
			b.add_child(bar)
			bar.position = Vector2(6,67)
			bar.size = Vector2(width-12,5)
			strip_bars[id] = bar

func _card_width(id: String) -> int:
	match id:
		"backpack": return 86
		"medkit": return 84
		"helmet_light","boots": return 82
		"oxygen_spare","helmet_spare","pulse_spare": return 78
		_: return 66

func _layout_strip() -> void:
	strip_panel.position = Vector2(0,bottom)
	strip_panel.scale = Vector2.ONE
	var x := 8
	for group in GROUPS:
		var label: Label = group_labels[group]
		label.position = Vector2(x, 2)
		label.show()
		for id in GROUPS[group]:
			_put(id,x,21,_card_width(id),77)
			x += _card_width(id)+2
		x += 6
	_put("map",x,21,1432-x,77)

func _equipment_action(id: String) -> void:
	var state: Dictionary = game._equipment_selector_condition(id)
	if state.broken or (state.critical and id not in ["mining","bio_scanner"]):
		if game._repair_kit_uses_left()>0: game._open_field_repair_menu()
		else: game._open_equipment_alert_dialog()
	elif id=="backpack": game._open_inventory(false)
	elif id=="mining": game._collect_material()
	elif id=="bio_scanner": game._interact_with_flora()
	else: game._open_equipment_alert_dialog()

func _setup_mission_panel() -> void:
	var frame := preload("res://scripts/interface_theme.gd").pixel_box()
	frame.bg_color = Color("061117ef")
	frame.border_color = Color("386371")
	frame.set_border_width_all(1)
	frame.set_content_margin_all(10)
	mission_panel.add_theme_stylebox_override("panel",frame)
	mission_panel.position = Vector2(12,80)
	mission_panel.custom_minimum_size.x = 280
	add_child(mission_panel)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation",3)
	mission_panel.add_child(rows)
	var heading := Label.new()
	heading.text = "SUPERVIVÈNCIA · ESTIMACIÓ"
	heading.add_theme_color_override("font_color",CYAN)
	supply_ok.text = "Subministraments disponibles"
	supply_ok.add_theme_color_override("font_color",DIM)
	for tint in [AMBER,DIM]:
		var notice := Label.new()
		notice.add_theme_color_override("font_color",tint)
		notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		supply_notices.append(notice)
	auto_notice.hide()
	auto_notice.add_theme_color_override("font_color",CYAN)
	detail_notice.hide()
	detail_notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail_notice.add_theme_color_override("font_color",CYAN)
	detail_notice.add_theme_font_size_override("font_size",14)
	detail_notice.add_theme_stylebox_override("normal",frame)
	detail_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(detail_notice)
	var equipment := Label.new()
	equipment.text = "MATERIAL I RESERVES"
	equipment.add_theme_color_override("font_color",CYAN)
	for row in [heading,time_left,cause_label,equipment,pack,supply_notices[0],supply_notices[1],supply_ok,auto_notice]:
		row.add_theme_font_size_override("font_size",13)
		if row==equipment: rows.add_child(HSeparator.new())
		rows.add_child(row)
	time_left.add_theme_font_size_override("font_size",22)
	cause_label.add_theme_color_override("font_color",DIM)
	rows.add_child(manual_row)
	for button in [controls.reserve,controls.spare]:
		button.reparent(manual_row,false)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 30
		button.add_theme_font_size_override("font_size",12)
		button.tooltip_text = "Canvi manual opcional. Al 0% es farà automàticament."
	controls.reserve.text = "Canvia O₂"
	rows.minimum_size_changed.connect(mission_panel.reset_size)
	mission_panel.resized.connect(_fit_mission_panel)

func _fit_mission_panel() -> void:
	# Deixa marge al radar fins i tot si coincideixen diversos canvis automàtics.
	if not compact or mission_panel.size.y<=0: return
	var radar_top: float = (game.proximity_radar.position.y-position.y)/scale.y
	var available := radar_top-mission_panel.position.y-8.0
	if available>0:
		mission_panel.scale = Vector2.ONE * minf(1.0,available/mission_panel.size.y)

func notify_auto_supply(id: String, remaining: int) -> void:
	var item: String = {"oxygen_tank":"Oxigen","helmet_light":"Bateria del casc","weapon":"Bateria de polsos"}[id]
	auto_supplies[id] = item + (" · Últim recanvi" if remaining==0 else " · En queda 1" if remaining==1 else " · En queden %d" % remaining)
	notice_seconds = 6.0
	auto_notice.text = "CANVI AUTOMÀTIC\n" + "\n".join(auto_supplies.values())
	detail_notice.text = auto_notice.text
	_sync_auto_notice()

func _sync_auto_notice() -> void:
	auto_notice.visible = compact and notice_seconds>0
	detail_notice.visible = not compact and notice_seconds>0
	if detail_notice.visible:
		detail_notice.reset_size()
		detail_notice.position = Vector2((1440-detail_notice.size.x)/2,180)

func open_status() -> void:
	if not available(true) or game._shaft_transition_active: return
	if not is_instance_valid(status_screen):
		status_screen = StatusScreen.new()
		game.add_child(status_screen)
		status_screen.setup(game)
	status_screen.present()

func _button(key: String, caption: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = caption
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size",14)
	b.pressed.connect(action)
	b.clip_text = true
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_child(b)
	controls[key] = b
	return b

func available(allow_surface := false) -> bool:
	return (allow_surface or not game.surface_mode) and not game.world.is_empty() and not game._procedural_gallery_test and not is_instance_valid(game.title_screen) and not get_tree().paused and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED

func cycle() -> void:
	mode = Mode.MINIMAL if mode == Mode.DETAIL else Mode.DETAIL
	game._layout_panels()

func _ladder() -> void:
	if game._at_lower_level_access() and not game.lower_level_button.disabled:
		game.lower_level_button.pressed.emit()

func _map() -> void:
	if game.analysis_mode: game._exit_inspection()
	else: game._focus_selected_cave()

func configure() -> void:
	var underground: bool = not game.surface_mode and not game.world.is_empty() and not game._procedural_gallery_test
	var was_compact := compact
	compact = underground and mode != Mode.DETAIL
	visible = underground
	game.profiles_button.visible = not compact
	backdrop.visible = compact
	strip_panel.visible = compact
	game.dead_corpse_notice.visible = not compact and underground and not game.dead_corpse_notice_record.is_empty()
	if compact and not was_compact:
		game.depth_diagram.reparent(depth_scroll,false)
		game.depth_diagram.scale = Vector2.ONE
		game.depth_rewards_button.position.x = 268-game.depth_rewards_button.size.x
		depth_scroll.show()
	if was_compact and not compact:
		game.depth_diagram.reparent(game.depth_panel,false)
		game.depth_rewards_button.position.x = 180
		depth_scroll.hide()
		shown_depth = -1
		for node in [game.equipment_bar,game.catalogs_panel,game.map_legend_panel,game.depth_panel]:
			node.show()
		for node in [game.level_panel,game.level_progress_strip,game.room_details_panel,game.level_title_label,game.room_progress_label]:
			node.visible = underground
		game.depth_panel.position = Vector2(0,8)
		game.depth_panel.scale = Vector2.ONE * game.SIDE_PANEL_SCALE
		game.room_progress_label.scale = Vector2.ONE
		game.level_title_label.scale = Vector2.ONE
		if is_instance_valid(game.pause_button): game.pause_button.scale = Vector2.ONE
	if not underground:
		notice_seconds = 0.0
		auto_supplies.clear()
		return
	_sync_auto_notice()
	if get_index()!=game.ui_root.get_child_count()-1: game.ui_root.move_child(self,-1)
	var viewport := get_viewport_rect().size
	scale = Vector2.ONE * minf(game.display_options.panel_width(viewport.x)/1440.0,viewport.y/760.0)
	position = Vector2((viewport.x-1440*scale.x)*0.5,0)
	h = viewport.y/scale.y
	side_offset = position.x / scale.x if viewport.aspect() > 2.4 else 0.0
	mission_panel.position = Vector2(12-side_offset,80)
	bottom = h-STRIP_HEIGHT
	backdrop.position = position
	backdrop.scale = scale
	if not compact:
		for label in group_labels.values(): label.hide()
		mission_panel.hide()
		for key in controls:
			if key not in ["status","mode"]: controls[key].hide()
	if compact: _put("session",1208,10,110,36)
	_put("status",16 if compact else 260,10,90,36)
	_put("mode",114 if compact else 358,10,142,36,"Tab · Complet" if compact else "Tab · Minimalista")
	backdrop.queue_redraw()

func _put(key: String, x: float,y: float,w: float,height: float,caption := "") -> void:
	var b: Button = controls[key]
	b.position = Vector2(x,y)
	b.size = Vector2(w,height)
	if not caption.is_empty(): b.text = caption
	b.show()

func _place(node: Control,x: float,y: float,factor := 1.0) -> void:
	node.scale = scale * factor
	node.position = position + Vector2(x,y)*scale

func place_navigation() -> void:
	var panel: Control = game.navigation_panel
	panel.show()
	var factor := minf(1.0,894.0/panel.size.x)
	_place(panel,304+(894-panel.size.x*factor)*0.5,bottom-12-panel.size.y*factor,factor)

func layout_depth() -> void:
	var panel: Control = game.depth_panel
	var sonar_top: float = bottom-12-game.cave_sonar.size.y*SONAR_SCALE
	var y: float = 80+game.level_panel.size.y+8
	var available := sonar_top-y-8-depth_scroll.position.y-12
	var height: float = game.depth_diagram.get_combined_minimum_size().y
	depth_scroll.size = Vector2(260,minf(height,floorf(available)))
	panel.size.y = depth_scroll.position.y+depth_scroll.size.y+12
	panel.show()
	_place(panel,1148+side_offset,y)
	if shown_depth != game.current_level:
		shown_depth = game.current_level
		await get_tree().process_frame
		if compact and shown_depth >= 0:
			center_depth(shown_depth)

func center_depth(level: int) -> void:
	var row: Control = game.depth_rows[level]
	depth_scroll.scroll_vertical = maxi(0,roundi(row.position.y+(row.size.y-depth_scroll.size.y)*0.5))

func arrange() -> void:
	game.equipment_bar.hide()
	# Extra panels are off by default in the compact layout.
	var extra_y := 148.0
	var extras: Array[Control] = []
	var total_height := 0.0
	for key in ["legend", "record", "catalog"]:
		var panel: Control = game.hud_layout.panels[key]
		panel.visible = game.hud_layout.enabled(key)
		if panel.visible and not game.hud_layout.layout.has(key):
			extras.append(panel)
			total_height += panel.size.y
	var extra_scale := minf(0.78, (bottom-64-extra_y-8*extras.size())/maxf(1,total_height))
	for panel in extras:
		_place(panel,320,extra_y,extra_scale)
		extra_y += panel.size.y*extra_scale+8
	game.equipment_bar.position.y = bottom*scale.y
	_place(game.level_title_label,480,3)
	# La vista completa i la minimalista comparteixen percentatges, colors i comptadors.
	var progress: Control = game.level_progress_strip
	progress.show()
	var extent := progress.size.max(progress.get_combined_minimum_size())
	var factor := minf(1.0,832.0/maxf(1.0,extent.x))
	_place(progress,(1440-extent.x*factor)*0.5,38,factor)
	var room_y := 42+extent.y*factor
	_place(game.room_progress_label,549,room_y,0.9)
	game.level_panel.show()
	_place(game.level_panel,1148+side_offset,80)
	if is_instance_valid(game.pause_button): _place(game.pause_button,1327,15)
	game.low_supply_label.position.y = (room_y+74)*scale.y
	if is_instance_valid(game.biome_exit_hud):
		game.biome_exit_hud.position.y = game.low_supply_label.position.y + 30
	# Compartim els instruments interactius amb la vista completa.
	var mini: Control = game.depth_minimap_panel
	var radar: Control = game.proximity_radar
	var sonar: Control = game.cave_sonar
	var base_y := bottom - 12
	var radar_scale := 1.25
	layout_depth()
	mini.show()
	radar.show()
	sonar.show()
	_place(mini,12-side_offset,base_y-mini.size.y)
	_place(radar,12-side_offset,base_y-mini.size.y-8-radar.size.y*radar_scale,radar_scale)
	_place(sonar,1440+side_offset-12-sonar.size.x*SONAR_SCALE,base_y-sonar.size.y*SONAR_SCALE,SONAR_SCALE)
	mission_panel.show()
	_fit_mission_panel()
	place_navigation()
	_layout_strip()
	_refresh()
	backdrop.queue_redraw()

func _process(delta: float) -> void:
	if not is_visible_in_tree() or game.surface_mode or game.world.is_empty(): return
	if notice_seconds>0:
		notice_seconds -= delta
		if notice_seconds<=0:
			auto_supplies.clear()
			_sync_auto_notice()
	if not compact: return
	tick -= delta
	if tick > 0: return
	tick = 0.2
	_refresh()

func _refresh() -> void:
	var missing := [PackedStringArray(),PackedStringArray()]
	for id in SUPPLY_NAMES:
		var warning: String = game._supply_warning(id)
		if not warning.is_empty():
			missing[0 if warning=="Esgotat" else 1].append(SUPPLY_NAMES[id])
	time_left.text = game._equipment_time_text(risk_seconds) if is_finite(risk_seconds) else "Sense límit previst"
	cause_label.text = "Risc principal · " + risk_cause
	cause_label.visible = is_finite(risk_seconds) and not risk_cause.is_empty()
	time_left.add_theme_color_override("font_color",RED if risk_seconds<=120 else (AMBER if risk_seconds<=300 else WHITE))
	pack.text = "Motxilla · %d / %d espais" % [game._backpack_load(),game._backpack_capacity()] if game.backpack_integrity>0 else "Motxilla avariada"
	pack.add_theme_color_override("font_color",AMBER if game._backpack_free_space()==0 else WHITE)
	supply_ok.visible = missing[0].is_empty() and missing[1].is_empty()
	for i in range(2):
		var notice: Label = supply_notices[i]
		notice.visible = not missing[i].is_empty()
		if notice.visible:
			notice.text = ("Esgotat · " if i==0 else "Sense reserves · ") + " · ".join(missing[i])
	var y := bottom-166
	controls.corpse.visible = game.hud_layout.enabled("corpse") and not game.dead_corpse_notice_record.is_empty()
	if not game.hud_layout.layout.has("corpse"): controls.corpse.scale = Vector2.ONE
	if controls.corpse.visible:
		var record: Dictionary = game.dead_corpse_notice_record
		var nearby: bool = game._corpse_in_reach(record.id)
		var caption: String = "Cadàver · Consulta\n"+game._dead_corpse_age(record)
		if nearby:
			var body: Vector2 = game.world.dead_explorer_v1.position
			var direction: String = game.defence_system.RADAR_BEARINGS[game.defence_system._radar_direction(game,body)]
			caption = "Revisa · %d u · %s\n%s" % [roundi(game.unit_position.distance_to(body)),direction,game._dead_corpse_age(record)]
		controls.corpse.visible = nearby
		if controls.corpse.visible: _put("corpse",576,y,288,54,caption)
	controls.reserve.visible = game._can_use_oxygen_cartridge()
	controls.spare.visible = game._can_replace_helmet_battery() and game._flashlight_charge_percent() <= 20
	manual_row.visible = controls.reserve.visible or controls.spare.visible
	if not game.field_camera_button.disabled: _put("photo",514,y-50,180,40)
	else: controls.photo.hide()
	if not game.collect_flora_button.disabled: _put("sample",702,y-50,180,40)
	else: controls.sample.hide()
	controls.map.text = "Mapa" if game.analysis_mode else "Sala"
	controls.beacon.disabled = game.beacon_card_button.disabled
	controls.beacon.tooltip_text = game.beacon_card_button.tooltip_text
	controls.medkit.disabled = game.medkit_button.disabled
	controls.repair_kit.disabled = not game._can_use_repair_kit()
	var here: bool = game.analysis_mode and game.selected_cave >= 0 and game.current_cave_id == game.selected_cave
	controls.mining.disabled = not here or not game._material_is_visible(game.selected_cave)
	controls.bio_scanner.disabled = not here or not ((game.selected_flora == game.selected_cave and not game.analyzed_flora.has(game.selected_cave)) or (game.selected_fauna == game.selected_cave and not game._fauna_target_scanned(game.selected_cave)))
	controls.ladder.disabled = not game._at_lower_level_access() or game.lower_level_button.disabled
	_refresh_strip()

func _refresh_strip() -> void:
	var free: int = game._backpack_free_space()
	var capacity: int = game._backpack_capacity()
	var defence: Dictionary = game.defence_state
	var condition: Dictionary = game._workshop_equipment_condition()
	controls.pulse_spare.disabled = not game.defence_system.can_reload_weapon(game,false)
	controls.pulse_spare.tooltip_text = game.pulse_battery_supply_display.tooltip_text
	var charge := {"pulse_spare":ceili(100.0*float(defence.energy)/game.defence_system.weapon_capacity(int(defence.weapon_tier))),
		"oxygen_spare":ceili(100*game.oxygen_seconds/game._oxygen_capacity()),"helmet_spare":game._flashlight_charge_percent()}
	var values := {"shield":roundi(condition.escut),"weapon":ceili(condition.arma),"health":ceili(game.health),"physical_energy":game.energy_percent()}
	var needs_repair := false
	for id in strip_values:
		var b: Button = controls[id]
		var label: Label = strip_values[id]
		var color := DIM if b.disabled else CYAN
		var critical := false
		var broken := false
		var pct := 0
		if id in FAULTS:
			var state: Dictionary = game._equipment_selector_condition(id)
			pct = ceili(state.integrity)
			critical = state.critical
			broken = state.broken
			needs_repair = needs_repair or broken or critical
			color = StatusScreen.percentage_color(pct)
			label.text = "%d%%" % pct
			b.tooltip_text = "%s · Integritat %d%%" % [TITLES[id],pct]
			if id in ["mining","bio_scanner"]:
				var progress: float = game.field_action_progress.get(game.STRIP_MINING_SLOT if id=="mining" else game.STRIP_BIO_SCANNER_SLOT,-1.0)
				if progress>=0 and not broken:
					pct = roundi(progress*100)
					label.text = "%d%%" % pct
					color = StatusScreen.percentage_color(pct)
			if broken:
				b.disabled = false
				label.text = FAULTS[id] if state.integrity>0 else "Avariat"
				color = RED
			if broken or (critical and id not in ["mining","bio_scanner"]):
				b.tooltip_text += "\nObre les reparacions" if game._repair_kit_uses_left()>0 else "\nCal anar al taller · Obre el diagnòstic"
			if id=="backpack":
				pct = roundi(100.0*free/maxi(1,capacity))
				color = StatusScreen.percentage_color(pct)
				critical = critical or free==0
				label.text = "Avariada" if broken else ("Plena" if free==0 else ("%d lliure" if free==1 else "%d lliures") % free)
				b.tooltip_text += "\n%d de %d espais lliures" % [free,capacity]
		elif id in charge:
			var source: String = RESERVE_EQUIPMENT[id]
			pct = charge[id]
			label.text = "%d%%  +%d" % [pct,game._equipment_reserves(source)]
			color = game._charge_color(source,pct)
			critical = game._low_charge_alarm({"oxygen_spare":game.STRIP_OXYGEN_SLOT,"helmet_spare":5,"pulse_spare":19}[id])
		elif id in values:
			pct = values[id]
			color = StatusScreen.percentage_color(pct)
			label.text = "%d%%" % pct
			critical = pct<=25
			if id=="shield" and not defence.enabled: label.text = "Inactiu"
		else:
			var count: int = game._equipment_reserves(id)
			label.text = game._ladder_uses_text() if id == "ladder" else _uses(count)
			if count==0:
				label.text = "Esgotat"
				color = RED
			elif (id=="repair_kit" and game.repair_kit_urgent) or (id=="medkit" and game.health<=65):
				color = AMBER
		var equipment_id: String = RESERVE_EQUIPMENT.get(id,id)
		var shortcut: String = game._shortcut_kind(equipment_id)
		if not shortcut.is_empty():
			b.disabled = false
			b.tooltip_text = ("Repara · " if shortcut == "repair" else "Reposa · ") + game.TECHNOLOGY_EQUIPMENT[equipment_id]
		label.add_theme_color_override("font_color",color)
		strip_titles[id].add_theme_color_override("font_color",RED if broken else (DIM if b.disabled else WHITE))
		if strip_bars.has(id):
			var bar: ProgressBar = strip_bars[id]
			bar.value = pct
			bar.get_theme_stylebox("fill").bg_color = color
		var severity := 2 if broken else (1 if critical else 0)
		var tint := color if strip_bars.has(id) or color in [AMBER,RED] else Color.TRANSPARENT
		if b.get_meta("severity",0)!=severity or b.get_meta("card_tint",Color.TRANSPARENT)!=tint:
			b.set_meta("severity",severity)
			b.set_meta("card_tint",tint)
			for style in ["normal","hover","pressed","disabled"]:
				if tint == Color.TRANSPARENT:
					b.remove_theme_stylebox_override(style)
				else:
					var fill := StatusScreen.card_fill(tint,0.35 if style in ["hover","pressed"] else 0.28)
					var box := preload("res://scripts/interface_theme.gd").flat(fill,tint)
					box.set_border_width_all(2 if severity>0 else 1)
					b.add_theme_stylebox_override(style,box)
	if game.health<=25:
		cause_label.text = "Salut baixa · Utilitza la farmaciola" if game.medkits>0 else "Salut baixa · Torna a la base"
		cause_label.visible = true
	elif game._low_charge_alarm(game.STRIP_OXYGEN_SLOT):
		cause_label.text = "Oxigen baix · Torna a la base"
		cause_label.visible = true
	elif risk_seconds<=0 and not game.flashlight_on:
		cause_label.text = "Encén el llum del casc" if game.flashlight_charge>0 else "Busca una zona amb llum"
		cause_label.visible = true
	cause_label.add_theme_color_override("font_color",RED if game.health<=25 or risk_seconds<=120 or game._low_charge_alarm(game.STRIP_OXYGEN_SLOT) else DIM)
	if needs_repair and game._repair_kit_uses_left()==0:
		pack.text = "Sense eines · Repara al taller"
		pack.add_theme_color_override("font_color",AMBER)

func _uses(count: int) -> String:
	return "1 ús" if count==1 else "%d usos" % count

func covers(point: Vector2) -> bool:
	return overlaps(Rect2(point,Vector2.ONE))

func overlaps(area: Rect2) -> bool:
	if not is_visible_in_tree(): return false
	if compact:
		if mission_panel.get_global_rect().intersects(area): return true
		var local := Rect2((area.position-position)/scale,area.size/scale)
		if local.end.x>0 and local.position.x<1440 and local.position.y<=68: return true
	for child in get_children():
		if child.visible and child.get_global_rect().intersects(area): return true
	return false

func _draw_backdrop() -> void:
	if not compact: return
	var rect := Rect2(0,0,1440,68)
	backdrop.draw_rect(rect,Color("061117"),true)
	backdrop.draw_rect(rect,Color("315462"),false,1)
