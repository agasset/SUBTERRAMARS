extends CanvasLayer

const UI = preload("res://scripts/interface_theme.gd")
const NAMES := ["Vestit espacial", "Salut", "Oxigen", "Bateria del casc", "Integritat del casc"]
const HELMET := 4
const TITLES := ["", "Avís vital", "Perill", "Risc de mort"]
const COLORS := [Color.WHITE, Color("ffbf64"), Color("ff857b"), Color("ff625a")]
var stages := [0, 0, 0, 0, 0]
var remaining := [0.0, 0.0, 0.0, 0.0, 0.0]
var severity := 0
var panel := PanelContainer.new()
var heading := Label.new()
var details := Label.new()
var edge := Panel.new()
var last_state := []

func _ready() -> void:
	layer = 118
	hide()
	add_child(edge)
	edge.hide()
	edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var border := UI.flat(Color.TRANSPARENT, COLORS[3])
	border.set_border_width_all(4)
	edge.add_theme_stylebox_override("panel", border)
	add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	column.add_child(heading)
	column.add_child(details)
	for node in [edge, panel, column, heading, details]:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for label in [heading, details]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	heading.add_theme_font_size_override("font_size", 23)
	details.add_theme_font_size_override("font_size", 17)
	details.add_theme_color_override("font_color", UI.TEXT)

func reset() -> void:
	edge.hide()
	stages.fill(0)
	remaining.fill(0.0)
	severity = 0
	last_state.clear()
	hide()

func update_alert(game, delta: float) -> void:
	if game.surface_mode or game.world.is_empty() or game.health <= 0 or game.suit_integrity <= 0:
		if severity or stages.max(): reset()
		return
	var values := [ceili(game.suit_integrity), ceili(game.health),
		ceili(game.oxygen_seconds * 100.0 / game._oxygen_capacity()) if game.oxygen_cartridges <= 0 else 100,
		game._flashlight_charge_percent() if game.flashlight_spares <= 0 and (game.flashlight_on or game.flashlight_charge <= 0) else 100,
		ceili(game.helmet_integrity)]
	var cracked := bool(game.equipment_faults.get("casc", false))
	var entered := false
	severity = 0
	for i in values.size():
		var value: int = values[i]
		var stage := 3 if value <= 5 else (2 if value <= 10 else (1 if value <= 25 else 0))
		if stage > stages[i]:
			entered = true
			remaining[i] = 7.0
		else:
			remaining[i] = maxf(0.0, remaining[i] - delta) if stage == stages[i] else 0.0
		stages[i] = stage
		if stage >= 2 or remaining[i] > 0 or (i == HELMET and cracked and stage > 0):
			severity = maxi(severity, stage)
		else:
			values[i] = -1
	var urgent_helmet: bool = stages[HELMET] >= 2 or (cracked and stages[HELMET] > 0)
	if urgent_helmet:
		severity = maxi(2, severity)
	edge.visible = severity == 3 or urgent_helmet
	edge.modulate.a = 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.005) if urgent_helmet else 1.0
	visible = severity > 0
	if not visible:
		last_state.clear()
		return
	if entered and is_instance_valid(game.game_audio):
		game.game_audio.play("alarm")
		game.game_audio.alarm_clock = 6.0
	var extent := get_viewport().get_visible_rect().size
	var state := [values, extent, game._repair_kit_uses_left() > 0, game.medkits > 0, TranslationServer.get_locale(), cracked]
	if state == last_state: return
	last_state = state
	var hints := ["Repara el vestit amb la caixa d’eines" if state[2] else "Repara el vestit al taller",
		"Fes servir la farmaciola" if state[3] else "Sense dosis · Torna a la base",
		"Última càrrega · Reposa oxigen" if values[2] > 0 else "Asfíxia · Necessites oxigen",
		"Busca una zona il·luminada",
		"Repara el casc amb la caixa d’eines" if state[2] else "Torna a la base per reparar el casc"]
	var lines := PackedStringArray()
	for rank in range(severity, 0, -1):
		for i in values.size():
			if stages[i] == rank and values[i] >= 0:
				lines.append("%s %d%%  ·  %s" % [tr(NAMES[i]), values[i], tr(hints[i])])
	panel.theme = game.menu_theme
	heading.text = tr(TITLES[severity])
	if urgent_helmet and maxi(stages[0], maxi(stages[1], stages[2])) < severity:
		heading.text = tr("casc esquerdat").to_upper() if cracked else tr("Casc en estat crític")
	heading.add_theme_color_override("font_color", COLORS[severity])
	details.text = "\n".join(lines)
	var style := UI.flat(Color("321419") if severity >= 2 else Color("302317"), COLORS[severity])
	style.set_border_width_all(2)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", style)
	panel.reset_size()
	var factor := minf(clampf(extent.y / 900.0, 0.85, 3.0), extent.x * 0.94 / panel.size.x)
	panel.scale = Vector2.ONE * factor
	panel.position = Vector2((extent.x - panel.size.x * factor) / 2.0, extent.y * 0.34 - panel.size.y * factor / 2.0).round()
