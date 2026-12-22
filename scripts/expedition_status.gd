extends CanvasLayer

# Above gameplay, below Godot's embedded dialog windows.
const DESIGN := Vector2(1440,810)
const CYAN := Color("5ee7f2")
const MUTED := Color("9abaca")
const LIGHT := Color("edf7fa")
const AMBER := Color("ffbf74")
const RED := Color("ff8980")
const GREEN := Color("71e7b6")
const GEAR := ["suit","helmet_light","oxygen_tank","boots","backpack","shield","weapon","mining","bio_scanner","beacon","ladder","repair_kit","medkit","supply_drone"]
const SLOTS := {"suit":"vestit","helmet_light":"casc","oxygen_tank":"oxigen","boots":"botes","shield":"escut","weapon":"arma","mining":"mineria","bio_scanner":"escaner"}
var game
var board := Control.new()
var background := ColorRect.new()
var icons := {}
var buttons := {}
var times: Dictionary
var tasks := RichTextLabel.new()
var gear_buttons := {}
var network_dialog: AcceptDialog
var relic_count := 0


func setup(owner_game) -> void:
	game = owner_game
	hide()
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	board.theme = game.menu_theme
	board.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visibility_changed.connect(game._update_game_pause)
	background.color = Color("050e15")
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(board)
	board.size = DESIGN
	board.draw.connect(_paint)
	var astronaut := AtlasTexture.new()
	astronaut.atlas = preload("res://assets/sprites/explorador_pixel_art_equipat.png")
	astronaut.region = Rect2(0,0,443,443)
	icons.astronaut = astronaut
	for id in GEAR + ["health","physical_energy","helmet_spare","oxygen_spare","pulse_spare","refinery","storage"]:
		icons[id] = game._technology_equipment_icon(id)
	icons.seal = load(game.P163_CERTIFICATE_PATH)
	for id in ["iron","quartz","magnetite","points"]:
		var art: TextureRect = game._technology_resource_icon(id)
		icons[id] = art.texture
		art.free()
	tasks.position = Vector2(1089,421)
	tasks.size = Vector2(314,164)
	tasks.add_theme_font_size_override("normal_font_size",13)
	tasks.add_theme_constant_override("line_separation",3)
	board.add_child(tasks)
	for i in range(GEAR.size()):
		var item := Button.new()
		item.position = _gear_position(i)
		item.size = Vector2(336,50)
		item.flat = true
		var hover := preload("res://scripts/interface_theme.gd").pixel_box()
		hover.bg_color = Color("5ee7f21c")
		item.add_theme_stylebox_override("hover",hover)
		item.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		item.pressed.connect(_inspect.bind(GEAR[i]))
		board.add_child(item)
		gear_buttons[GEAR[i]] = item
	_action("network","Veure xarxa de portals",1088,575,314,_open_network)
	buttons.network.hide()
	_action("close","Torna al joc   ·   Esc",1230,16,188,hide)
	_action("report","Diagnòstic",22,749,166,game._open_equipment_alert_dialog)
	_action("fix","Repara",198,749,150,game._open_field_repair_menu)
	_action("inventory","Inventari",370,749,141,game._open_inventory_tab.bind(0))
	_action("equipment","Equip i millores",520,749,180,game._open_inventory_tab.bind(3))
	_action("drone","Dron",709,749,130,game._open_supply_drone_orders)
	_action("research","Investigació",848,749,166,game._open_inventory_tab.bind(4))
	_action("catalog","Catàlegs",1023,749,132,game._open_inventory_tab.bind(2))
	_action("objectives","Progrés per profunditat",1164,749,254,game._show_depth_rewards)
	buttons["close"].shortcut = game._pause_shortcut([KEY_ESCAPE])
	game.get_viewport().size_changed.connect(_fit)

func _action(id: String, caption: String, x: int,y: int,w: int,action: Callable) -> void:
	var b := Button.new()
	b.text = caption
	b.position = Vector2(x,y)
	b.size = Vector2(w,42)
	b.add_theme_font_size_override("font_size",game.UI.BODY)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var art := {"report":"health","fix":"repair_kit","inventory":"backpack","equipment":"helmet_light","drone":"supply_drone","research":"points","catalog":"bio_scanner"}
	var skin: int = game.UI.ButtonSkin.MECHANICAL if art.has(id) else game.UI.ButtonSkin.TERMINAL
	game.UI.action(b,false,game.UI.ButtonSkin.COPPER if id=="fix" else skin)
	if art.has(id):
		b.icon = icons[art[id]]
		b.add_theme_constant_override("icon_max_width",24)
		b.add_theme_constant_override("h_separation",6)
		var px: int = game.UI.BODY
		var font: Font = game.menu_theme.get_font("font","Button")
		while px > 12 and font.get_string_size(caption,0,-1,px).x > w-54:
			px -= 1
		b.add_theme_font_size_override("font_size",px)
		var inset := floorf((w-30-font.get_string_size(caption,0,-1,px).x)*0.5)
		for state in ["normal","hover","pressed","hover_pressed","disabled"]:
			var frame := b.get_theme_stylebox(state)
			frame.set_content_margin(SIDE_LEFT,inset)
			frame.set_content_margin(SIDE_RIGHT,inset)
	board.add_child(b)
	buttons[id] = b
	b.pressed.connect(action)

func _inspect(id: String) -> void:
	if not game._can_use_workshop():
		game._show_repair_preview(id,true)
		return
	game._open_inventory_tab(3)
	game._open_inventory_equipment(id)

func set_dialog_open(open: bool) -> void:
	var blocked := board.process_mode == Node.PROCESS_MODE_DISABLED
	if open == blocked: return
	board.process_mode = Node.PROCESS_MODE_DISABLED if open else Node.PROCESS_MODE_INHERIT
	if not open: _refresh.call_deferred()

func _fit() -> void:
	if not visible: return
	var extent: Vector2 = game.get_viewport_rect().size
	board.scale = Vector2.ONE * minf(extent.x/DESIGN.x,extent.y/DESIGN.y)
	board.position = ((extent-DESIGN*board.scale)*0.5).round()

func present() -> void:
	show()
	_fit()
	_refresh()

func _refresh() -> void:
	if not visible: return
	game._update_level_progress()
	game._refresh_operational_status()
	times = game._vital_forecast()
	var details: Dictionary = game._equipment_supply_details(game._inventory_equipment_tiers())
	for id in GEAR:
		var mod_id: String = game.equipped_modifiers.get(SLOTS.get(id,""),"")
		var tip: String = game.TECHNOLOGY_EQUIPMENT[id]
		if id in ["supply_drone","shield","backpack"]: tip += "\n" + details[id]
		if game.EQUIPMENT_MODIFIERS.has(mod_id): tip += "\n" + game.EQUIPMENT_MODIFIERS[mod_id][1]
		gear_buttons[id].tooltip_text = tip + "\nObre la fitxa de l’equip"
	var room: int = game._hud_room_id()
	relic_count = game.MartianRelics.collected_total(game.known_martian_relics)
	var discovered: bool = relic_count >= game.TELEPORT_RESEARCH_START_RELICS or game._surface_portal_art_state()>0
	buttons.network.visible = discovered
	if discovered:
		icons.portal = game.surface_base_art.portal_texture(game._surface_portal_art_state())
	tasks.position.y = 349 if discovered else 421
	tasks.size.y = 93 if discovered else 164
	tasks.clear()
	if game.surface_mode:
		for depth in range(1,game.CAMPAIGN_DEPTH+1):
			var state: Dictionary = game._depth_state(depth)
			if state.get("visited_caves",{}).is_empty(): continue
			var pct := floori(game._overall_discovery(game._depth_discovery_counts(state)))
			tasks.push_color(percentage_color(pct))
			tasks.add_text("Estrat −%d · %s · %d%%\n" % [depth,game._profile_biome_name(depth),pct])
			tasks.pop()
		if tasks.get_parsed_text().is_empty(): tasks.add_text("Baixa a l’estrat −1 per començar.")
	elif room<0 or game.room_progress_label.text=="GALERIA":
		tasks.add_text(tr("Trànsit entre sales"))
	else:
		for line in game._room_detail_lines(room):
			tasks.push_color(GREEN if "complet" in line or "✓" in line else LIGHT)
			tasks.add_text(tr(line)+"\n")
			tasks.pop()
	tasks.scroll_to_line(0)
	buttons.fix.disabled = not game._can_use_repair_kit()
	buttons.drone.disabled = game.supply_drone_hud_button.disabled
	board.queue_redraw()

func _text(x: float,y: float,caption: String,px := 15,tint := LIGHT,width := -1,align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	board.draw_string(board.get_theme_default_font(),Vector2(x,y),tr(caption),align,width,px,tint)

func _frame(x: int,y: int,w: int,h: int,edge := Color("345966"),fill := Color("08151e")) -> void:
	game._draw_pixel_panel(board,Rect2(x,y,w,h),fill,edge)

func _art(id: String,x: int,y: int,extent: int) -> void:
	var icon: Texture2D = icons[id]
	if icon==null: return
	var dim := icon.get_size()
	var span := dim*(extent/maxf(dim.x,dim.y))
	board.draw_texture_rect(icon,Rect2(Vector2(x,y)+(Vector2.ONE*extent-span)*0.5,span),false)

func _bar(x: int,y: int,w: int,pct: float,col: Color) -> void:
	board.draw_rect(Rect2(x,y,w,7),game.UI.TRACK)
	board.draw_rect(Rect2(x,y,roundf(w*clampf(pct/100,0,1)),7),col)
	for i in range(1,10):
		board.draw_rect(Rect2(x+roundf(w*i/10.0),y,2,7),Color("091a22"))

static func card_fill(tint: Color, brightness := 0.28) -> Color:
	return Color.from_hsv(tint.h, 0.68, brightness)

func _tinted_frame(x: int,y: int,w: int,h: int,tint: Color) -> void:
	_frame(x,y,w,h,tint,card_fill(tint))

static func percentage_color(pct: float) -> Color:
	if pct >= 100: return GREEN
	if pct >= 75: return CYAN
	if pct >= 50: return Color("ffe165")
	if pct >= 25: return Color("ffac60")
	return RED

func _paint() -> void:
	if times.is_empty(): return
	for y in range(84,737,24):
		for x in range(6,1440,24): board.draw_rect(Rect2(x,y,1,1),Color("19313b"))
	for y in [0,739]:
		board.draw_rect(Rect2(0,y,1440,71),Color("091923"))
		board.draw_rect(Rect2(0,70 if y==0 else y,1440,1),Color("345966"))
	for i in 3:
		for step in 4:
			board.draw_rect(Rect2(28+i*11-step*2,12+step*3,7,3),Color("ffa65e"))
	var display := board.get_theme_font("title_font","Window")
	board.draw_string(display,Vector2(66,24),"SUBTERRA MARS",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("ff8735"))
	board.draw_string(display,Vector2(22,59),tr("CENTRE DE CONTROL"),HORIZONTAL_ALIGNMENT_LEFT,-1,31,Color("fff0da"))
	_text(960,26,"EXPEDICIÓ EN PAUSA",12,CYAN,248,HORIZONTAL_ALIGNMENT_RIGHT)
	_text(480,45,"BASE EXTERIOR" if game.surface_mode else game.level_title_label.text,21,LIGHT,480,HORIZONTAL_ALIGNMENT_CENTER)
	_text(968,51,"SUPERFÍCIE" if game.surface_mode else game.room_progress_label.text.get_slice(" · ",0),15,MUTED,240,HORIZONTAL_ALIGNMENT_RIGHT)
	_astronaut()
	_survival()
	_pack()
	_equipment()
	_exploration()

func _astronaut() -> void:
	_frame(22,82,326,160)
	_text(39,109,"ASTRONAUTA",15,CYAN)
	game.UI.draw_grid(board,Rect2(32,119,99,110))
	_art("astronaut",26,116,112)
	for i in range(2):
		var y := 120+i*55
		var value: float = game.health if i==0 else game.fatigue
		var tint := percentage_color(value)
		_tinted_frame(137,y-2,203,49,tint)
		_art("health" if i==0 else "physical_energy",141,y+4,36)
		_text(180,y+21,"Salut" if i==0 else "Energia",14)
		_text(250,y+22,"%d%%" % ceili(value),16,tint,80,HORIZONTAL_ALIGNMENT_RIGHT)
		_bar(180,y+31,149,value,tint)

func _survival() -> void:
	var critical: bool = times.limit<=120
	var fault: bool = game.suit_leak_active or game.equipment_faults.values().has(true)
	var color := RED if critical or fault else AMBER
	_frame(22,256,326,224,color,Color("221a1c") if critical else Color("191c20"))
	_text(39,284,"AVARIA ACTIVA" if fault else "SUPERVIVÈNCIA",16,color)
	if game.surface_mode:
		_text(39,322,"A LA BASE",24,GREEN)
		_text(39,352,"Consum aturat",16,LIGHT)
		if fault: _text(39,395,game._fault_summary(),14,RED,294)
		return
	_text(39,322,game._equipment_time_text(times.limit),30)
	_text(39,347,"Límit estimat · "+times.cause,14,color,296)
	var estimates := [
		["Oxigen amb reserves",game._equipment_time_text(times.oxygen)],
		["Energia física",game._equipment_time_text(times.energy) if times.energy<INF else "Sense consum"],
		["Propera comprovació",game._equipment_time_text(game.equipment_incident_seconds)]]
	if times.suit != times.limit and times.suit<INF:
		estimates.insert(1,["Integritat del vestit",game._equipment_time_text(times.suit)])
	for i in range(estimates.size()):
		_text(39,372+i*23,estimates[i][0],13,MUTED)
		_text(209,372+i*23,estimates[i][1],13,LIGHT,121,HORIZONTAL_ALIGNMENT_RIGHT)
	if fault: _text(39,464,game._fault_summary(),14,RED,294)

func _pack() -> void:
	var used: float = 100.0*game._backpack_load()/game._backpack_capacity()
	var space := percentage_color(100.0-used)
	_tinted_frame(22,494,326,235,space)
	_text(39,524,"MOTXILLA · ESPAI LLIURE",13,CYAN)
	_text(208,524,"%d / %d" % [game._backpack_capacity()-game._backpack_load(),game._backpack_capacity()],17,space,122,HORIZONTAL_ALIGNMENT_RIGHT)
	_bar(39,538,290,100.0-used,space)
	var amounts := [game.materials_in_pack,game.quartz_in_pack,game.magnetite_in_pack,game._research_points()]
	for i in range(4):
		var id: String = ["iron","quartz","magnetite","points"][i]
		var y := 580+i*40
		_art(id,38,y-23,32)
		_text(82,y,game.TECHNOLOGY_RESOURCE_NAMES[id])
		_text(249,y,str(amounts[i]),17,CYAN,80,HORIZONTAL_ALIGNMENT_RIGHT)

func _gear_position(i: int) -> Vector2i:
	return Vector2i(370+344*(i/7),112+55*(i%7))

func _equipment() -> void:
	_frame(362,82,696,419)
	_text(370,101,"ESTAT DE L’EQUIP",16,CYAN)
	_text(705,101,"Integritat   /   Nivell   /   Segell certificat",14,MUTED,345,HORIZONTAL_ALIGNMENT_RIGHT)
	var tiers: Dictionary = game._inventory_equipment_tiers()
	for i in range(GEAR.size()):
		var id: String = GEAR[i]
		var state: Dictionary = game._equipment_selector_condition(id)
		if id=="suit" and game.suit_leak_active: state.broken = true
		var pos := _gear_position(i)
		var x := pos.x
		var y := pos.y
		var tint := percentage_color(state.integrity)
		var level := int(tiers[id])+1
		var warning: String = game._supply_warning(id)
		var edge := Color("243f4c")
		if not warning.is_empty(): edge = RED if warning=="Esgotat" else AMBER
		if state.known:
			_tinted_frame(x,y,336,50,tint)
		elif not warning.is_empty():
			_tinted_frame(x,y,336,50,edge)
		else:
			_frame(x,y,336,50,edge)
		_art(id,x+4,y+4,42)
		_text(x+49,y+21,game.TECHNOLOGY_EQUIPMENT[id],14,RED if state.broken else LIGHT,204)
		_text(x+253,y+30,"Nv. %d" % level,12,MUTED)
		_art("seal",x+295,y+7,36)
		_text(x+295,y+30,str(game._p163_badge_level(id,level)),14,CYAN,36,HORIZONTAL_ALIGNMENT_CENTER)
		if state.broken:
			_text(x+49,y+40,"Avaria activa",12,RED)
		elif state.known:
			_bar(x+49,y+31,145,state.integrity,tint)
		elif not warning.is_empty():
			_text(x+49,y+40,warning,12,RED)
		else:
			_text(x+49,y+40,"Material de camp",11,MUTED)
		if state.known:
			_text(x+197,y+40,"%d%%" % ceili(state.integrity),13,tint,45,HORIZONTAL_ALIGNMENT_RIGHT)
	_supplies(tiers)

func _supplies(tiers: Dictionary) -> void:
	_frame(362,506,696,229)
	_text(370,526,"SUBMINISTRAMENTS",16,CYAN)
	var pulse := roundi(100.0 * float(game.defence_state.get("energy",0)) / game.defence_system.weapon_capacity(tiers.weapon))
	_text(730,526,"Càrrega actual i reserves",14,MUTED,320,HORIZONTAL_ALIGNMENT_RIGHT)
	var charge := [100.0*game.oxygen_seconds/game._oxygen_capacity(),game._flashlight_charge_percent(),pulse]
	var stock := [
		["oxygen_spare","Oxigen","oxygen_tank"],
		["helmet_spare","Bateria del casc","helmet_light"],
		["pulse_spare","Bateria de polsos","weapon"],
		["beacon","Unitats","beacon"],
		["ladder",game._ladder_uses_text(),"ladder"],
		["repair_kit","Reparacions","repair_kit"],
		["medkit","Dosis","medkit"]]
	for i in range(stock.size()):
		var entry: Array = stock[i]
		var equipment: String = game.TECHNOLOGY_EQUIPMENT[entry[2]]
		var count: int = maxi(0,game._equipment_reserves(entry[2]))
		var warning: String = game._supply_warning(entry[2])
		var edge := Color("325563") if count>0 else (RED if warning=="Esgotat" else AMBER)
		var pitch := 229 if i<3 else 172
		var x := 370 + pitch*(i if i<3 else i-3)
		var y := 535 if i<3 else 663
		var w := pitch-8
		if i<3:
			var amount: float = charge[i]
			var tint: Color = game._charge_color(entry[2],amount)
			_tinted_frame(x,y,w,119,tint)
			_art(entry[0],x+9,y+10,43)
			_text(x+59,y+20,entry[1],14)
			_text(x+59,y+36,equipment,12,MUTED,w-65)
			_text(x+12,y+62,"%d%%" % ceili(amount),17,tint)
			if i==1:
				_text(x+90,y+62,"Llum encesa" if game.flashlight_on else "Llum apagada",12,MUTED,w-103,HORIZONTAL_ALIGNMENT_RIGHT)
			_bar(x+13,y+69,w-26,amount,tint)
			y += 53
		else:
			_frame(x,y,w,66,edge,card_fill(edge) if count==0 else Color("0c202a"))
			_text(x,y+17,entry[1],13,LIGHT,w,HORIZONTAL_ALIGNMENT_CENTER)
			_text(x,y+32,equipment,12,MUTED,w,HORIZONTAL_ALIGNMENT_CENTER)
			y += 6
		if count==0:
			_text(x,y+48,warning,13,edge,w,HORIZONTAL_ALIGNMENT_CENTER)
			continue
		var step := mini(31,(w-8)/count)
		for j in range(count):
			_art(entry[0],x+(w-count*step)/2+j*step,y+28,step-1)

func _exploration() -> void:
	var show_network: bool = buttons.network.visible
	_frame(1072,82,346,219 if show_network else 286)
	_text(1089,113,"PROGRÉS DE L’ESTRAT −1" if game.surface_mode else "PROGRÉS DE L’ESTRAT",15,CYAN)
	for i in range(6):
		var y := 136+i*28 if show_network else 144+i*38
		var progress: float = game.level_progress_meters[i].value
		var tint := percentage_color(progress)
		_tinted_frame(1080,y-14,330,26 if show_network else 32,tint)
		_text(1089,y,["Descobert","Sales escanejades","Galeries recorregudes","Flora analitzada","Fauna observada","Vetes descobertes"][i],14)
		_text(1324,y,game.level_progress_values[i].text,14,tint,76,HORIZONTAL_ALIGNMENT_RIGHT)
		_bar(1089,y+3 if show_network else y+7,311,progress,tint)
	var top := 311 if show_network else 382
	var room_color: Color = game.room_details_status.get_theme_color("font_color")
	if not game.surface_mode and game.room_details_meter.visible:
		_tinted_frame(1072,top,346,141 if show_network else 215,room_color)
	else:
		_frame(1072,top,346,141 if show_network else 215)
	_text(1089,top+28,"ESTRATS VISITATS" if game.surface_mode else game.room_details_status.text,15,CYAN if game.surface_mode else room_color,310)
	if show_network: _portal_card()
	var base_y := 638 if show_network else 611
	var gap := 28 if show_network else 36
	_frame(1072,base_y,346,729-base_y)
	_text(1089,base_y+23,"BASE EXTERIOR",15,CYAN)
	for i in range(2):
		var y := base_y+gap*(i+1)+21
		_art("storage" if i==0 else "refinery",1088,y-21,gap)
		_text(1132,y,"Magatzem" if i==0 else "Refinadora",14)
		var value := "%d / %d" % [game._storage_used(),game._storage_capacity()] if i==0 else "Nv. %d" % (game._base_facility_level("refinery")+1)
		_text(1260,y,value,14,CYAN,140,HORIZONTAL_ALIGNMENT_RIGHT)

func _portal_card() -> void:
	_frame(1072,462,346,166)
	var active: bool = game._has_teleport_endpoint(game.current_level)
	_text(1089,486,"PORTALS",15,CYAN)
	var endpoint := "Superfície" if game.surface_mode else "Estrat −%d" % game.current_level
	_text(1170,486,endpoint + (" · Actiu" if active else " · Sense portal"),13,GREEN if active else MUTED,230,HORIZONTAL_ALIGNMENT_RIGHT)
	_art("portal",1087,492,77)
	_text(1176,510,"Relíquies conegudes",13)
	_text(1176,532,"Investigació",13)
	_text(1176,554,"Portals instal·lats",13)
	var quota: int = game._teleport_portal_quota()
	var totals := ["%d/20" % relic_count,"%d/%d" % [game.teleport_research_stage,game.TELEPORT_RESEARCH_PHASE_COUNT],"%d/%d" % [game._teleport_portal_count(),quota] if quota>0 else "—"]
	for i in range(3):
		_text(1330,510+22*i,totals[i],14,CYAN,70,HORIZONTAL_ALIGNMENT_RIGHT)

func _network_hint() -> String:
	if game.teleport_research_stage < game.TELEPORT_RESEARCH_PHASE_COUNT:
		if not game.teleport_relic_analysis_done:
			return "Analitza les relíquies a la base exterior."
		return "Propera fase · " + game.TELEPORT_RESEARCH_PHASE_NAMES[game.teleport_research_stage]
	var quota: int = game._teleport_portal_quota()
	if quota >= game.TELEPORT_MAX_PORTALS: return "Capacitat màxima desbloquejada"
	var remaining: int = (quota+1)*game.TELEPORT_RELICS_PER_PORTAL-relic_count
	return "Falta 1 relíquia per ampliar la capacitat." if remaining==1 else "Falten %d relíquies per ampliar la capacitat." % remaining

func _open_network() -> void:
	if not buttons.network.visible: return
	if not is_instance_valid(network_dialog):
		network_dialog = AcceptDialog.new()
		network_dialog.title = "XARXA DE PORTALS"
		network_dialog.ok_button_text = "TORNA A ESTAT"
		game.add_child(network_dialog)
	var old := network_dialog.get_node_or_null("Network")
	if old:
		network_dialog.remove_child(old)
		old.queue_free()
	var body := VBoxContainer.new()
	body.name = "Network"
	body.add_theme_constant_override("separation",10)
	network_dialog.add_child(body)
	var art := TextureRect.new()
	art.texture = icons.portal
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size.y = 92
	body.add_child(art)
	var installed: int = game._teleport_portal_count()
	var quota: int = game._teleport_portal_quota()
	game._add_equipment_label(body,"Portals instal·lats · %d/%d" % [installed,quota] if quota>0 else "Xarxa pendent d’activació",20,CYAN)
	if installed==0:
		game._add_equipment_label(body,"El primer portal connectarà amb la superfície.",15,MUTED)
	else:
		var list := VBoxContainer.new()
		game._workshop_equipment_frame(body).add_child(list)
		for depth in range(game.CAMPAIGN_DEPTH+1):
			if not game._has_teleport_endpoint(depth): continue
			var here: bool = depth==game.current_level
			var caption := "Superfície · Base exterior" if depth==0 else "Estrat −%d · %s" % [depth,game._profile_biome_name(depth)]
			game._add_equipment_label(list,caption+("   ·   AQUÍ" if here else ""),15,GREEN if here else LIGHT)
		if not game._has_teleport_endpoint(game.current_level):
			game._add_equipment_label(body,"L’estrat actual no està connectat.",14,AMBER)
	game._add_equipment_label(body,_network_hint(),16,AMBER)
	if quota>installed:
		var free := quota-installed
		game._add_equipment_label(body,"1 plaça lliure" if free==1 else "%d places lliures" % free,16,GREEN)
		game._add_equipment_label(body,"Cost per portal · Instal·lació des de la base exterior",13,MUTED)
		var costs := HBoxContainer.new()
		costs.alignment = BoxContainer.ALIGNMENT_CENTER
		body.add_child(costs)
		game._add_teleport_cost_icons(costs,game.TELEPORT_PORTAL_COST)
	network_dialog.reset_size()
	network_dialog.popup_centered(Vector2i(530,0))
