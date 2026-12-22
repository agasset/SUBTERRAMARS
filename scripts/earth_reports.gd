extends RefCounted

const Rules := preload("res://scripts/campaign_rules.gd")
const Transmission := preload("res://scripts/earth_transmission.gd")
const UI := preload("res://scripts/interface_theme.gd")
enum Stage { READY, SENT, GRANTED }
var reports := {}
var credit := 0
var delay := 0.0
var check_saved := true
var last_depth := 0
var poll := 0.0
var banner: PanelContainer
var banner_time := 0.0

func clear_banner() -> void:
	if is_instance_valid(banner):
		banner.hide()
		banner.queue_free()
	banner = null
	banner_time = 0.0

func _show_banner(game, key: int, compact := false) -> void:
	clear_banner()
	var sent: bool = reports[key].stage == Stage.SENT
	var color := UI.ACCENT if sent else Transmission.GOLD
	banner = PanelContainer.new()
	banner.name = "EarthReportNotice"
	banner.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	game.ui_root.add_child(banner)
	var style := UI.flat(Color("061620fa"),color)
	style.set_content_margin_all(6 if compact else 14)
	style.set_border_width_all(2)
	banner.add_theme_stylebox_override("panel",style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",10 if compact else 18)
	banner.add_child(row)
	var badge := TextureRect.new()
	badge.texture = Transmission.badge(key)
	badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	badge.custom_minimum_size = Vector2.ONE * (32 if compact else 84)
	row.add_child(badge)
	var lines := VBoxContainer.new()
	lines.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(lines)
	var title: String = game.tr("Estrat −%d al 100%%") % reports[key].depth
	var detail: String = game.tr("Torna a la base per enviar l’informe a la Terra.")
	if sent:
		detail = game.tr("Informe enviat. Esperant resposta de la Terra.")
	for i in (1 if compact else 2):
		var line := Label.new()
		line.text = game.tr("Informe pendent · Torna a la base") if compact else (title if i == 0 else detail)
		line.add_theme_font_override("font",UI.body_font())
		line.add_theme_font_size_override("font_size",17 if compact else (32 if i == 0 else 19))
		line.add_theme_color_override("font_color",color if i == 0 else Color("fff4df"))
		lines.add_child(line)
	banner.custom_minimum_size.x = 404.0 if compact else 676.0
	banner.reset_size()
	_position_banner(game)
	if compact: return
	banner_time = 10.0
	banner.modulate.a = 0.0
	banner.create_tween().tween_property(banner,"modulate:a",1.0,0.2)

func _position_banner(game) -> void:
	var width: float = game.get_viewport_rect().size.x
	var top := 104.0
	if is_instance_valid(game.action_notice_panel) and game.action_notice_panel.visible:
		top = game.action_notice_panel.get_rect().end.y + 8.0
	banner.position = Vector2((width-banner.size.x)*0.5,top).round()

func _remind_pending(game) -> void:
	for key in reports:
		if reports[key].stage == Stage.READY:
			_show_banner(game,key,true)
			return

# Positive keys identify a layer within its biome, even after a sector shuffle.
# Negative keys are the separate biome distinctions.
static func key_for(game, depth: int) -> int:
	return game._biome_at_depth(depth) + depth - Rules.block_start(depth)

func granted(key: int) -> bool:
	return reports.has(key) and reports[key].stage == Stage.GRANTED

func global_percent(slot: int) -> int:
	var total := 0
	for key in range(1+slot,19,3):
		if granted(key): total += 5
	return total

func snapshot() -> Dictionary:
	return {"reports":reports.duplicate(true),"credit":credit}

func restore(data: Variant) -> void:
	clear_banner()
	reports = {}
	credit = 0
	delay = 0
	check_saved = true
	last_depth = 0
	poll = 0.0
	if not data is Dictionary or not data.get("reports") is Dictionary: return
	for key in data.reports:
		if not key is int or (key not in range(1,21) and key not in [-1,-4,-7,-10,-13,-16]): continue
		var item = data.reports[key]
		if not item is Dictionary or item.get("stage") not in [Stage.READY,Stage.SENT,Stage.GRANTED]: continue
		if not item.get("depth") is int or item.depth < 1 or item.depth > 20: continue
		if not item.get("sector") is String: continue
		reports[key] = item.duplicate()
	credit = clampi(int(data.get("credit",0)),0,200)

func register(game, depth: int, counts: Array[Vector2i]) -> bool:
	if depth < 1 or depth > 20 or counts.size() != 5 or counts[0].y <= 0: return false
	var key := key_for(game,depth)
	if reports.has(key): return false
	for count in counts:
		if count.x < count.y: return false
	reports[key] = {"depth":depth,"stage":Stage.READY,"sector":game._sector_name(game._surface_seed())}
	game._journal_unread = true
	game._refresh_health_crew()
	_show_banner(game,key)
	game.game_audio.play("complete")
	game._save_active_profile()
	return true

func _deposit(game) -> void:
	var amount := mini(credit,maxi(0,game._storage_capacity()-game._storage_used()))
	if amount == 0: return
	game.profile_storage.w += amount
	credit -= amount
	game._update_research_panel()

func _grant(game, key: int) -> void:
	var item: Dictionary = reports[key]
	item.stage = Stage.GRANTED
	if key > 0:
		credit += 10
		_deposit(game)
		var biome := Rules.block_start(key)
		if biome <= 16 and granted(biome) and granted(biome+1) and granted(biome+2) and not reports.has(-biome):
			reports[-biome] = {"depth":item.depth,"stage":Stage.SENT,"sector":item.sector}
	game._journal_unread = true
	game._refresh_health_crew()
	game._refresh_depth_selector()
	if not game._save_active_profile():
		game._action_notice("No s’ha pogut desar la condecoració. Torna a desar la partida.",true)

func tick(game, delta: float) -> void:
	if game._generation_busy or game._intro_playing or game.world.is_empty() or game.health <= 0: return
	poll -= delta
	if last_depth != game.current_level or poll <= 0:
		if last_depth != game.current_level and last_depth > 0: _check(game,last_depth)
		last_depth = game.current_level
		poll = 0.5
		if last_depth > 0: _check(game,last_depth)
	if check_saved:
		check_saved = false
		for d in range(1,21):
			_check(game,d)
		if not is_instance_valid(banner):
			_remind_pending(game)
	if is_instance_valid(banner):
		_position_banner(game)
		if banner_time > 0.0:
			banner_time -= delta
			if banner_time <= 0.0:
				clear_banner()
				_remind_pending(game)
	if reports.is_empty() or game.moving or game.mining_cave >= 0 or game.bio_scan_room >= 0: return
	if not game.surface_mode and (game.current_cave_id != game.world.entry or not game._can_use_workshop()): return
	if credit > 0: _deposit(game)
	var sent := false
	var next := 0
	for key: int in reports:
		var item: Dictionary = reports[key]
		if item.stage == Stage.READY:
			item.stage = Stage.SENT
			sent = true
		if next == 0 and item.stage == Stage.SENT: next = key
	if sent:
		_show_banner(game,next)
		game.game_audio.play("ui")
		game._save_active_profile()
		delay = 5.0
		return
	if next == 0: return
	delay -= delta
	if delay > 0 or is_instance_valid(game._oxide_notice): return
	clear_banner()
	_grant(game,next)
	delay = 3.0
	play(game,next)

func _check(game, d: int) -> void:
	if reports.has(key_for(game,d)): return
	var state: Dictionary = game._depth_state(d)
	if state.is_empty() or state.get("visited_caves",{}).is_empty(): return
	if state.explored_caves.size() < state.world.caves.size(): return
	register(game,d,game._depth_discovery_counts(state))

func play(game, key: int) -> void:
	var clip := Transmission.new()
	clip.key = key
	clip.decoded = reports[key].get("decoded",false)
	clip.depth = reports[key].depth
	clip.biome_name = game.tr(game.DEPTH_ZONE_NAMES[Rules.block_start(absi(key))])
	clip.audio_enabled = game.game_audio.enabled
	if clip.audio_enabled:
		clip.voice.stream = game.game_audio._effect_clip("echo_radio")
		clip.chime.stream = game.game_audio._effect_clip("complete")
	await game._play_story_clip(clip)

func journal(game, parent: VBoxContainer, expanded := false) -> void:
	if reports.is_empty(): return
	var fold := Button.new()
	var earned := 0
	for key in reports:
		if granted(key): earned += 1
	fold.text = "Condecoracions · Terra · %d" % earned
	if earned < reports.size(): fold.text += " · Informes pendents"
	fold.toggle_mode = true
	fold.custom_minimum_size.y = 36
	parent.add_child(fold)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation",10)
	parent.add_child(content)
	content.hide()
	fold.toggled.connect(content.set_visible)
	fold.button_pressed = expanded
	game._journal_line(content,"Avantatges permanents · Autonomia d’oxigen +%d%% · Desgast de l’equip −%d%% · Velocitat d’extracció +%d%%" % [global_percent(0),global_percent(1),global_percent(2)],game.CYAN)
	_entries(game,content,false)

func inventory(game, content: VBoxContainer) -> void:
	var earned := 0
	for key in reports:
		if granted(key): earned += 1
	var title: String = game.tr("Condecoracions de la Terra")+" · "+str(earned)
	if game.astronaut_id in game.MissionIntro.IDS:
		title = game.MissionIntro.crew_name(game.astronaut_id)+"  ·  "+title
	game._add_equipment_label(content,title,21,Color("ffbf64"))
	game._journal_line(content,game.tr("Les condecoracions del perfil es conserven entre expedicions."),Color("c8dde3"))
	var totals := HBoxContainer.new()
	totals.add_theme_constant_override("separation",12)
	content.add_child(totals)
	var labels := ["Autonomia d’oxigen","Desgast de l’equip","Velocitat d’extracció"]
	for slot in 3:
		var card: VBoxContainer = game._drone_order_section(totals,game.tr(labels[slot]))
		var amount := global_percent(slot)
		var sign := "" if amount == 0 else ("−" if slot == 1 else "+")
		game._add_equipment_label(card,sign+str(amount)+"%",24,Color("78efa8") if amount else game.MUTED)
	if reports.is_empty():
		game._journal_line(content,game.tr("Completa un estrat al 100% i torna a la base per enviar l’informe a la Terra."),Color.WHITE)
		return
	_entries(game,content,true)

func _entries(game, content: VBoxContainer, in_inventory: bool) -> void:
	var gold := Color("ffbf64")
	if credit > 0:
		game._journal_line(content,"%d punts de recerca pendents d’espai al magatzem" % credit,gold)
	var keys := reports.keys()
	keys.reverse()
	for key: int in keys:
		var item: Dictionary = reports[key]
		content.add_child(HSeparator.new())
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",12)
		content.add_child(row)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if granted(key):
			row.add_child(game._drone_order_icon(Transmission.badge(key),72))
		row.add_child(info)
		var title: String = game.tr(game.DEPTH_ZONE_NAMES[Rules.block_start(absi(key))])
		title += (" · Estrat −%d" % item.depth if key > 0 else " · Bioma complet") + " · 100%"
		game._journal_line(info,title+" · "+item.sector,game.CYAN)
		if not granted(key):
			game._journal_line(info,"Informe pendent d’enviar des de la base" if item.stage == Stage.READY else "Informe enviat · Esperant resposta",gold)
			continue
		game._journal_line(info,Transmission.rank_name(key)+" · "+Transmission.reward(key),gold)
		var actions := VBoxContainer.new()
		actions.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		actions.add_theme_constant_override("separation",6)
		row.add_child(actions)
		var replay: Button = game._button("Torna a veure",Vector2.ZERO,Vector2(145,36))
		replay.custom_minimum_size = Vector2(145,36)
		actions.add_child(replay)
		_hidden_message(game,key,info,actions)
		if in_inventory:
			replay.pressed.connect(game._replay_inventory_award.bind(key,replay))
		else:
			replay.pressed.connect(game._replay_memory.bind(play.bind(game,key),replay))

func _hidden_message(game, key: int, info: VBoxContainer, actions: VBoxContainer) -> void:
	var text: String = game.tr(Transmission.finding(key))
	var decoded: bool = reports[key].get("decoded",false)
	var heading: String = game.tr("Missatge desxifrat") + " · "
	game._journal_line(info,heading + text if decoded else game.tr("Missatge ocult") + "   " + _signal(key,0),Color.WHITE if decoded else game.CYAN)
	if decoded: return
	var line := info.get_child(-1) as Label
	var reveal: Button = game._button("Desxifra",Vector2.ZERO,Vector2(145,36))
	reveal.custom_minimum_size = Vector2(145,36)
	actions.add_child(reveal)
	reveal.pressed.connect(func() -> void:
		if reveal.disabled or not granted(key): return
		reveal.disabled = true
		reports[key]["decoded"] = true
		if not game._save_active_profile():
			game._action_notice("No s’ha pogut desar el missatge. Torna a desar la partida.",true)
		game.game_audio.play("radar_ping")
		var tween := line.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_method(_reveal_step.bind(line,reveal,key,heading,text),0,24,1.8))

# Decorative radio static. Keep this independent of the campaign's random sequence.
static func _signal(key: int, frame: int) -> String:
	var symbols := "0123456789ABCDEF"
	var result := ""
	for i in 16:
		if i > 0 and i%4 == 0: result += "  "
		result += symbols[posmod(hash([key,frame,i]),symbols.length())]
	return result

func _reveal_step(frame: int, line: Label, button: Button, key: int, heading: String, text: String) -> void:
	if frame >= 24:
		line.text = heading + text
		line.add_theme_color_override("font_color",Color.WHITE)
		button.hide()
		return
	var count := floori(text.length()*frame/24.0)
	button.text = "%d%%" % floori(100.0*frame/24.0)
	line.text = text.left(count) + "  " + _signal(key,frame).left(mini(22,text.length()-count))
