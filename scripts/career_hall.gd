extends RefCounted

const Crew := preload("res://scripts/mission_intro.gd")
const Store := preload("res://scripts/local_save_store.gd")
const Reports := preload("res://scripts/earth_reports.gd")
const UI := preload("res://scripts/interface_theme.gd")
const GOLD := Color("ffc477")
const GREEN := Color("79eab7")

# Keep the result with the profile. A later death or transfer can replace
# the current expedition, but never the record of reaching the core.
static func exploration(game, levels: Dictionary) -> int:
	var total := 0.0
	for depth in range(1,game.CAMPAIGN_DEPTH+1):
		var state: Dictionary = levels.get(depth,{})
		if not state.get("visited_caves",{}).is_empty():
			total += game._overall_discovery(game._depth_discovery_counts(state))
	return floori(total / game.CAMPAIGN_DEPTH)

static func record_finish(game) -> void:
	var levels: Dictionary = game.inactive_levels.duplicate()
	levels[game.current_level] = game._level_snapshot()
	game.run_statistics.finish_date = game.expedition_record.get("ended","")
	game.run_statistics.finish_seconds = int(game.expedition_record.get("play_seconds",-1))
	game.run_statistics.finish_partial = game.expedition_record.get("partial_time",false)
	game.run_statistics.exploration = exploration(game,levels)

static func summary(game, data: Dictionary, profile: String, include_active := false) -> Dictionary:
	var id: String = data.get("astronaut_id","")
	if id not in Crew.IDS: return {}
	var stats: Dictionary = data.get("run_statistics",{})
	var history: Array = data.get("expedition_history",[])
	var current: Dictionary = data.get("expedition_record",{})
	var date: String = stats.get("finish_date","")
	if date.is_empty():
		date = str(data.get("achievements_unlocked",{}).get("SM_MARS_CORE",""))
	if date.is_empty():
		for item in history + [current]:
			if item.get("outcome") == "Completada": date = item.get("ended","")
	if not include_active and date.is_empty() and not data.get("expedition_completed",false): return {}
	var percent: int = stats.get("exploration",-1)
	if percent < 0 and data.get("expedition_completed",false):
		var levels: Dictionary = data.get("inactive_levels",{}).duplicate()
		if data.get("current_level",0)>0: levels[data.current_level] = data.level
		percent = exploration(game,levels)
	var rewards := bonuses(game,data.get("earth_reports",{}))
	var flora := 0
	var fauna := 0
	for species in data.get("biological_register",{}):
		var family := str(species).get_slice("~",0)
		if game.FLORA_SPECIES.has(family): flora += 1
		elif game.FAUNA_SPECIES.has(family): fauna += 1
	var counts: Dictionary = data.get("achievement_counters",{})
	var minerals := ""
	if counts.has("mined_units") or not counts.get("mineral_veins",0):
		minerals = "Ferro %d   ·   Quars %d   ·   Magnetita %d" % [counts.get("mined_ferro",0),counts.get("mined_quars",0),counts.get("mined_magnetita",0)]
		if counts.get("partial_mining",0): minerals += " (parcial)"
	return {"id":id,"profile":profile,"date":date.left(10),"percent":percent,"medals":rewards.medals,"bonuses":rewards,
		"flora":flora,"fauna":fauna,"photos":data.get("biological_photos",{}).size(),
		"minerals":minerals,"veins":counts.get("mineral_veins",0),"rooms":stats.get("caves_scanned",0),
		"deepest":stats.get("deepest",0),"relics":data.get("known_martian_relics",{}).values().count(true),
		"finish":stats.get("finish_seconds",-1),"finish_partial":stats.get("finish_partial",false),
		"current":not data.get("expedition_completed",false),"elapsed":int(current.get("play_seconds",-1)),"elapsed_partial":current.get("partial_time",false),
		"seconds":int(stats.get("play_seconds",-1)),"partial":stats.get("partial_time",false),
		"games":maxi(history.size()+1,stats.get("games",1)),"deaths":stats.get("deaths",0)}

# Archives contain a single career, never another copy of the roster.
static func archive(game, data: Dictionary) -> Dictionary:
	var single := data.duplicate()
	single.erase("crew_archive")
	var bytes := var_to_bytes(single)
	return {"summary":summary(game,single,""),"size":bytes.size(),
		"save":bytes.compress(FileAccess.COMPRESSION_ZSTD)}

static func unpack(item: Dictionary) -> Dictionary:
	var bytes: PackedByteArray = item.get("save",PackedByteArray())
	if bytes.is_empty() or int(item.get("size",0)) <= 0: return {}
	var raw := bytes.decompress(item.size,FileAccess.COMPRESSION_ZSTD)
	if raw.size() != item.size: return {}
	var data = bytes_to_var(raw)
	return data if data is Dictionary else {}

static func archived_summary(game, item: Dictionary) -> Dictionary:
	var row: Dictionary = item.summary
	if not row.has("bonuses"):
		var restored := summary(game,unpack(item),"")
		if not restored.is_empty():
			item.summary = restored
			return restored
	return row

static func profile_rows(game, data: Dictionary, profile: String, slot: String, include_active := false) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var current := summary(game,data,profile,include_active)
	if not current.is_empty():
		current.slot = slot
		result.append(current)
	var archive_data: Dictionary = data.get("crew_archive",{})
	for id in archive_data:
		var row := archived_summary(game,archive_data[id]).duplicate()
		if row.is_empty(): continue
		row.profile = profile
		row.slot = slot
		result.append(row)
	return result

static func entries(game) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var directory := ProjectSettings.globalize_path(Store.DIRECTORY)
	if not DirAccess.dir_exists_absolute(directory): return result
	var seen := {}
	for file in DirAccess.get_files_at(directory):
		if file.get_extension() not in ["sav","bak"]: continue
		var slot := file.get_basename()
		if seen.has(slot): continue
		seen[slot] = true
		var profile := Store.read_profile(slot,game._valid_saved_game)
		if profile.is_empty(): continue
		result.append_array(profile_rows(game,profile.game,profile.name,slot))
	result.sort_custom(func(a,b): return a.date > b.date)
	return result

static func winners(rows: Array[Dictionary]) -> Dictionary:
	var ids := {}
	for row in rows:
		if row.id in Crew.IDS: ids[row.id] = true
	return ids

static func _portrait(id: String) -> AtlasTexture:
	var portrait := AtlasTexture.new()
	portrait.atlas = Crew.PORTRAITS
	portrait.region = Crew.portrait_region(Crew.IDS.find(id))
	portrait.filter_clip = true
	return portrait

static func _image(parent: Control, texture: Texture2D, side: int) -> TextureRect:
	var image := TextureRect.new()
	image.texture = texture
	image.custom_minimum_size = Vector2.ONE * side
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(image)
	return image

static func _label(parent: Control, content: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = content
	label.add_theme_font_override("font",UI.body_font())
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	parent.add_child(label)
	return label

static func _panel(parent: Control, edge: Color) -> HBoxContainer:
	var panel := PanelContainer.new()
	var style := UI.flat(UI.PANEL,edge)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel",style)
	parent.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",16)
	panel.add_child(row)
	return row

static func _duration(seconds: int, partial: bool) -> String:
	if seconds < 0: return "—"
	return "%dh %02dmin %02ds" % [seconds/3600,(seconds/60)%60,seconds%60] + (" (parcial)" if partial else "")

static func _card(parent: Control, data: Dictionary, personal := false) -> void:
	var row := _panel(parent,UI.LINE)
	_image(row,_portrait(data.id),168 if personal else 112)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(details)
	var name_line := HBoxContainer.new()
	details.add_child(name_line)
	_label(name_line,Crew.crew_name(data.id),22,UI.ACCENT)
	var profile := _label(name_line,"  ·  "+data.profile,16,UI.MUTED)
	profile.clip_text = true
	profile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	profile.tooltip_text = data.profile
	_label(name_line,data.date,15,GOLD)
	if personal:
		var i := Crew.IDS.find(data.id)
		_label(details,Crew.CREW[i][2]+"   ·   "+Crew.TRAITS[i],17,GOLD)
		details.add_child(HSeparator.new())
	var time := _duration(data.seconds,data.partial)
	var percent := "—" if data.percent < 0 else "%d%%" % data.percent
	_label(details,"Temps de joc  %s     ·     Expedicions  %d     ·     Morts  %d" % [time,data.games,data.deaths],16,UI.TEXT)
	if data.has("bonuses"):
		if data.current: _label(details,"Expedició en curs  ·  "+_duration(data.elapsed,data.elapsed_partial),16,UI.ACCENT)
		if not data.date.is_empty() or not data.current:
			_label(details,"Fins al Nucli  "+_duration(data.finish,data.finish_partial)+"   ·   Exploració  "+percent,16,GREEN)
		_label(details,"Sales escanejades %d   ·   Profunditat màxima %d   ·   Relíquies %d/20" % [data.rooms,-data.deepest,data.relics],15,UI.TEXT)
		_label(details,"Espècies catalogades  ·  Flora %d   ·   Fauna %d   ·   Fotos %d" % [data.flora,data.fauna,data.photos],15,UI.TEXT)
		_label(details,"Vetes explotades %d   ·   %s" % [data.veins,data.minerals if data.minerals else "Quantitats no registrades"],15,UI.TEXT)
	var medals := HBoxContainer.new()
	medals.add_theme_constant_override("separation",8)
	details.add_child(medals)
	for i in 4:
		var key: int = [1,2,3,-1][i]
		_image(medals,Reports.Transmission.badge(key),32).modulate.a = 1.0 if data.medals[i] else 0.35
		_label(medals,"%s  %d   " % [Reports.Transmission.rank_name(key),data.medals[i]],14,UI.TEXT if data.medals[i] else UI.MUTED)
	if data.has("bonuses"):
		var rewards: Dictionary = data.bonuses
		if not rewards.global.is_empty(): _label(details,"   ·   ".join(rewards.global),16,GREEN)
		if rewards.research > 0:
			var pending := "  ·  %d pendents de dipòsit" % rewards.pending if rewards.pending else ""
			_label(details,"Recerca concedida per la Terra  +%d" % rewards.research + pending,15,GOLD)
		for effect in rewards.local:
			var line := _label(details,effect,15,UI.ACCENT)
			line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

static func bonuses(game, snapshot: Dictionary) -> Dictionary:
	var medals := [0,0,0,0]
	var reports := Reports.new()
	reports.restore(snapshot)
	var local := PackedStringArray()
	var research := 0
	for key in reports.reports:
		if not reports.granted(key): continue
		medals[Reports.Transmission.rank_index(key)] += 1
		if key > 0: research += 10
		if key >= 19: local.append("Estrat −%d  ·  Extracció +5%%" % key)
		if key < 0:
			var effect := Reports.Transmission.reward(key).get_slice(" · ",1).trim_suffix(" al bioma")
			if key == -7: effect = "−10% de fatiga"
			local.append(str(game.DEPTH_ZONE_NAMES[-key])+"  ·  "+effect)
	var totals := PackedStringArray()
	for i in 3:
		var amount := reports.global_percent(i)
		if amount > 0: totals.append(["Oxigen +","Desgast −","Extracció +"][i]+str(amount)+"%")
	return {"medals":medals,"global":totals,"local":local,"research":research,"pending":reports.credit}

static func roster(parent: GridContainer, active: String, completed: Dictionary, choose: Callable, awards: Dictionary) -> void:
	for old in parent.get_children():
		parent.remove_child(old)
		old.queue_free()
	for i in Crew.IDS.size():
		var id: String = Crew.IDS[i]
		var current := id == active
		var done := completed.has(id)
		var enabled := choose.is_valid() and not current
		var card := Button.new()
		card.name = id
		card.disabled = not enabled
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(150,372)
		card.tooltip_text = Crew.crew_name(id)+" · "+Crew.TRAITS[i]
		if enabled:
			card.tooltip_text += "\nLa tripulació comparteix la recerca i els nivells d’equipament."
			if not done: card.tooltip_text += "\nComençaràs amb coves noves, sense relíquies ni reserves del magatzem."
		var edge := GOLD if done else (UI.ACCENT if current else UI.LINE)
		card.add_theme_stylebox_override("disabled",UI.flat(Color("153f45") if current else UI.PANEL,edge))
		card.add_theme_stylebox_override("normal",UI.flat(UI.PANEL,edge))
		card.add_theme_stylebox_override("hover",UI.flat(Color("153f45"),UI.ACCENT))
		if enabled: card.pressed.connect(choose.bind(id))
		parent.add_child(card)
		var column := VBoxContainer.new()
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		column.add_theme_constant_override("separation",4)
		card.add_child(column)
		column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var portrait := _image(column,_portrait(id),134)
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not current: portrait.modulate = Color(0.82,0.88,0.92,0.88 if done or enabled else 0.62)
		var status := "EN MISSIÓ" if current else "EN ESPERA"
		if done: status = "✓ COMPLETAT"
		if enabled: status = "REPRÈN" if done else "COMENÇA"
		var name_label := _label(column,Crew.crew_name(id),15,UI.TEXT)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var benefit := String(Crew.TRAITS[i])
		var percent := benefit.get_slice(" ",0)
		_label(column,percent,19,GREEN).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var detail := _label(column,benefit.trim_prefix(percent+" ").trim_prefix("de "),14,UI.TEXT)
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detail.custom_minimum_size.y = 40
		detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var medals := HBoxContainer.new()
		medals.name = "Medals"
		medals.mouse_filter = Control.MOUSE_FILTER_IGNORE
		medals.alignment = BoxContainer.ALIGNMENT_CENTER
		medals.add_theme_constant_override("separation",2)
		column.add_child(medals)
		var reward: Dictionary = awards.get(id,{})
		var counts: Array = reward.get("medals",[0,0,0,0])
		for rank in 4:
			var key: int = [1,2,3,-1][rank]
			var badge := _image(medals,Reports.Transmission.badge(key),24)
			badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			badge.modulate.a = 1.0 if counts[rank] else 0.3
			_label(medals,str(counts[rank]),13,GOLD if counts[rank] else UI.MUTED)
			card.tooltip_text += "\n%s  %d" % [Reports.Transmission.rank_name(key),counts[rank]]
		var lines: PackedStringArray = reward.get("global",PackedStringArray())
		var improvements := _label(column,"\n".join(lines) if not lines.is_empty() else "—",13,GREEN if not lines.is_empty() else UI.MUTED)
		improvements.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		improvements.custom_minimum_size.y = 64
		for effect in reward.get("local",[]): card.tooltip_text += "\n"+effect
		_label(column,status,13,GOLD if done else (UI.ACCENT if current or enabled else UI.MUTED)).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

static func present_personal(dialog: AcceptDialog, data: Dictionary) -> void:
	var content := _content(dialog)
	_card(content,data,true)
	var height := ceili(content.get_combined_minimum_size().y) + 108
	dialog.popup_centered_clamped(Vector2i(928,maxi(400,height)),0.93)

static func _content(dialog: AcceptDialog) -> VBoxContainer:
	var old := dialog.get_node_or_null("Careers")
	if old:
		dialog.remove_child(old)
		old.queue_free()
	var scroll := ScrollContainer.new()
	scroll.name = "Careers"
	dialog.add_child(scroll)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation",12)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.custom_minimum_size.x = 730
	scroll.add_child(content)
	return content

static func present(dialog: AcceptDialog, rows: Array[Dictionary], victory: Dictionary = {}, statistics := false) -> void:
	var content := _content(dialog)
	if not victory.is_empty():
		_label(content,"NUCLI INVESTIGAT  ·  ESTRAT −20",22,GOLD)
		_card(content,victory)
		_label(content,"Pots tornar a veure els finals desbloquejats al diari.",15,UI.ACCENT)
	if statistics:
		if rows.is_empty(): _label(content,"Tria un astronauta per començar la missió.",17,UI.TEXT)
		for row in rows: _card(content,row)
	elif not victory.is_empty():
		_progress(content,rows)
		_label(content,"Nova expedició  ·  Canvia de sector i conserva els avantatges de l’astronauta.",16,UI.TEXT)
		_label(content,"Tripulació  ·  Tria un altre astronauta dins del mateix perfil. La missió es conserva.",16,UI.TEXT)
	elif rows.is_empty():
		_progress(content,rows)
		_label(content,"Completa la investigació de l’estrat −20 per entrar al Saló de la Fama.",17,UI.TEXT)
	else:
		var groups := {}
		for row in rows:
			if not groups.has(row.slot):
				var group: Array[Dictionary] = []
				groups[row.slot] = group
			groups[row.slot].append(row)
		for group in groups.values():
			_label(content,group[0].profile,20,UI.ACCENT)
			_progress(content,group)
			for row in group: _card(content,row)
	dialog.popup_centered_clamped(Vector2i(900,700 if not victory.is_empty() or statistics else mini(720,280+rows.size()*300)),0.93)

static func _progress(content: Control, rows: Array[Dictionary]) -> void:
	var ids := winners(rows)
	var complete := ids.size() == Crew.IDS.size()
	var crew := _panel(content,GOLD if complete else UI.LINE)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	crew.add_child(info)
	var heading := "ORDE DE MART"
	_label(info,heading + "  ·  %d/%d" % [ids.size(),Crew.IDS.size()],20,GOLD if complete else UI.ACCENT)
	_label(info,"Tota la tripulació ha assolit el Nucli." if complete else "Arriba al Nucli amb cada astronauta.",14,UI.TEXT)
	_image(crew,Reports.Transmission.badge(-1),52).modulate.a = 1.0 if complete else 0.35
	for id in Crew.IDS:
		var portrait := _image(crew,_portrait(id),48)
		portrait.tooltip_text = Crew.crew_name(id) + (" · Missió completada" if ids.has(id) else " · Pendent")
		if not ids.has(id): portrait.modulate = Color(0.44,0.54,0.6,0.55)
