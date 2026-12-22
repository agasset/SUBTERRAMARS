extends AcceptDialog

# Each entry owns its tier and associated state. Rebuild both halves in the
# original save format so a later visit only sees the remaining items.
const CONDITION := {
	"suit":"suit_integrity", "boots":"boots_integrity", "mining":"mining_tool_integrity",
	"bio_scanner":"bio_scanner_integrity", "helmet_light":"helmet_integrity",
	"oxygen_tank":"oxygen_tank_integrity", "backpack":"backpack_integrity",
	"supply_drone":"supply_drone_integrity", "weapon":"weapon_integrity", "shield":"shield"
}
const RESOURCES := ["iron","quartz","magnetite","research_points"]
var choices := {}
var recommended := []
var collect: Button

static func pieces(game, equipment: Dictionary) -> Dictionary:
	var result := {}
	var defence: Dictionary = equipment.get("defence_state",{})
	var supplies: Dictionary = equipment.get("supply_tiers",{})
	for id in ["suit","boots","mining","bio_scanner","shield","weapon","helmet_light","oxygen_tank","backpack","beacon","medkit","repair_kit","ladder","supply_drone"]:
		var part := {}
		var condition: String = CONDITION.get(id,"")
		if id in ["shield","weapon"]:
			var tier_key: String = id + "_tier"
			if not defence.has(tier_key): continue
			var fields := {tier_key:defence[tier_key]}
			if defence.has(condition): fields[condition] = defence[condition]
			if id == "weapon":
				for field in ["energy","weapon_batteries"]:
					if defence.has(field): fields[field] = defence[field]
			part["defence_state"] = fields
		else:
			if game.CERTIFICATE_FIELDS.has(id):
				var field: String = game.CERTIFICATE_FIELDS[id]
				if not equipment.has(field): continue
				part[field] = equipment[field]
			else:
				if not supplies.has(id): continue
				part["supply_tiers"] = {id:supplies[id]}
			if equipment.has(condition): part[condition] = equipment[condition]
		result[id] = part
	var equipped: Dictionary = equipment.get("equipped_modifiers",{})
	var owned: Dictionary = equipment.get("owned_modifiers",{})
	for id in owned:
		if not owned[id] or not game.EQUIPMENT_MODIFIERS.has(id): continue
		var part := {"owned_modifiers":{id:true}}
		var slot = equipped.find_key(id)
		if slot != null: part["equipped_modifiers"] = {slot:id}
		result[id] = part
	return result

static func merge_piece(target: Dictionary, part: Dictionary) -> void:
	for key in part:
		if part[key] is Dictionary:
			if not target.has(key): target[key] = {}
			target[key].merge(part[key])
		else:
			target[key] = part[key]

func _choice(parent: Container, id: String, caption: String, art: Texture2D, available: bool) -> CheckBox:
	var box := CheckBox.new()
	box.name = id
	box.text = caption
	box.icon = art
	box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	box.add_theme_constant_override("icon_max_width",28)
	box.add_theme_font_size_override("font_size",14)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.disabled = not available
	parent.add_child(box)
	if available:
		choices[id] = box
		box.pressed.connect(_refresh)
	return box

func _refresh() -> void:
	var count := _selected().size()
	collect.disabled = count == 0
	collect.text = "Recupera la selecció (%d)" % count

func _selected() -> Array:
	var ids := []
	for id in choices:
		if choices[id].button_pressed: ids.append(id)
	return ids

func _recommend() -> void:
	for id in choices: choices[id].button_pressed = id in recommended
	_refresh()

func _equipment_row(game, grid: GridContainer, id: String, part: Dictionary, nearby: bool) -> void:
	var defence := id in ["shield","weapon"]
	var source: Dictionary = part.get("defence_state",part)
	var tier_key: String = game.CERTIFICATE_FIELDS.get(id,id+"_tier")
	var tier := int(source.get(tier_key,part.get("supply_tiers",{}).get(id,0)))
	var current: int = game._certificate_tier(id)
	var field: String = CONDITION.get(id,"")
	var better := tier > current
	var values := ["Nv. %d" % (current+1),"Nv. %d" % (tier+1)]
	if source.has(field):
		var now := float(game.defence_state.get(field,0) if defence else game.get(field))
		var found := float(source[field])
		var unit := "" if id == "shield" else "%"
		values[0] += " · %d%s" % [roundi(now),unit]
		values[1] += " · %d%s" % [roundi(found),unit]
		if found > now and (tier == current or id == "shield"): better = true
	var box := _choice(grid,id,game.TECHNOLOGY_EQUIPMENT[id],game._technology_equipment_icon(id),nearby)
	if id == "weapon":
		box.tooltip_text = "Energia %d → %d · Bateries %d → %d" % [game.defence_state.energy,source.get("energy",0),game.defence_state.weapon_batteries,source.get("weapon_batteries",0)]
		if source.get("energy",0) > game.defence_state.energy or source.get("weapon_batteries",0) > game.defence_state.weapon_batteries:
			better = true
	if better: recommended.append(id)
	game._add_equipment_label(grid,values[0],13,Color("dcecf0"))
	var mark := "↑ " if tier > current else ("↓ " if tier < current else "= ")
	var tint: Color = Color("78edb4") if better else (game.ORANGE if tier < current else Color("94aeb9"))
	game._add_equipment_label(grid,mark + values[1],13,tint)

func present(game, record: Dictionary, nearby: bool) -> void:
	title = "Contingut del cadàver"
	ok_button_text = "Tanca"
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation",8)
	add_child(body)
	var hint := "Tria què vols recuperar" if nearby else "Acosta’t al cadàver per recuperar-ne el contingut"
	game._add_equipment_label(body,game._dead_corpse_age(record)+" · "+hint,15,game.ORANGE)
	var resources := HBoxContainer.new()
	body.add_child(resources)
	for id in RESOURCES:
		var amount := int(record.get(id,0))
		if amount <= 0: continue
		var key: String = "points" if id == "research_points" else id
		var icon: TextureRect = game._technology_resource_icon(key)
		_choice(resources,id,"%s · %d" % [game.TECHNOLOGY_RESOURCE_NAMES[key],amount],icon.texture,nearby)
		icon.free()
		recommended.append(id)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation",24)
	list.add_child(grid)
	for heading in ["Equip","Portes","Cadàver"]:
		var label: Label = game._add_equipment_label(grid,heading,15,game.CYAN)
		label.custom_minimum_size.x = 150
	var parts := pieces(game,record.get("equipment",{}))
	var mods := GridContainer.new()
	mods.columns = 2
	for id in parts:
		if game.EQUIPMENT_MODIFIERS.has(id):
			var data: Array = game.EQUIPMENT_MODIFIERS[id]
			var known: bool = game.owned_modifiers.has(id)
			if not known or (parts[id].has("equipped_modifiers") and game.equipped_modifiers.get(data[0],"") == ""): recommended.append(id)
			_choice(mods,id,data[1]+(" · Ja el tens" if known else " · Nou"),null,nearby)
		else:
			_equipment_row(game,grid,id,parts[id],nearby)
	grid.visible = grid.get_child_count() > 3
	if mods.get_child_count() > 0:
		game._add_equipment_label(list,"Modificadors",15,game.CYAN)
	list.add_child(mods)
	if nearby:
		game._add_equipment_label(body,"Conserves el millor equip. Recuperar-ho tot buida el cadàver.",13,game.CYAN)
		var actions := HBoxContainer.new()
		actions.alignment = BoxContainer.ALIGNMENT_CENTER
		actions.add_theme_constant_override("separation",12)
		body.add_child(actions)
		for caption in ["Marca recursos i millores","Recupera la selecció","Recupera-ho tot"]:
			var button := Button.new()
			button.text = caption
			actions.add_child(button)
			if actions.get_child_count() == 1: button.pressed.connect(_recommend)
			elif actions.get_child_count() == 2:
				collect = button
				button.pressed.connect(_submit.bind(game,record.id,false))
			else: button.pressed.connect(_submit.bind(game,record.id,true))
		_refresh()
	popup_centered(Vector2i(760, min(740,game.get_viewport_rect().size.y-70)))

func _submit(game, corpse_id: int, all_items: bool) -> void:
	if not visible or game.dead_corpse_details != self: return
	var ids := choices.keys() if all_items else _selected()
	hide()
	game._recover_corpse_items(corpse_id,ids)
