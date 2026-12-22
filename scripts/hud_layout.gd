extends Control

const PATH := "user://hud_layout.cfg"
const EDGE := Color("60e9ef")
const HANDLE := 16.0
const GROUP_KEYS := ["health", "resources", "defence", "gear", "field", "operation"]
var game
var hud
var panels := {}
var config := ConfigFile.new()
var profile := ""
var layout := {}
var original := {}
var toolbar := HBoxContainer.new()
var drag := ""
var start := Vector2.ZERO
var initial := Rect2()
var resizing := false

const LABELS := {
	"map":"Minimapa", "radar":"Radar de proximitat", "sonar":"Sonar de galeries",
	"route":"Navegació", "depth":"Profunditat", "counts":"Sales i sortides",
	"progress":"Progrés", "legend":"Llegenda del mapa", "record":"Registre d’expedició",
	"catalog":"Inventari i catàlegs", "report":"Informe d’expedició", "strip":"Barra inferior",
	"health":"Salut", "resources":"Recursos", "defence":"Defensa", "gear":"Equip",
	"field":"Material de camp", "operation":"Supervivència", "corpse":"Astronauta mort"
}
const MINI_OFF := ["legend","record","catalog"]
var hidden_keys: Array = []
var previous_hidden: Array = []
var chooser := PanelContainer.new()
var checks := {}
var toggle_panels: Button

func _build_chooser() -> void:
	toggle_panels = game._button("Panells", Vector2.ZERO, Vector2(124,38), true)
	toggle_panels.custom_minimum_size = Vector2(124,38)
	toggle_panels.toggle_mode = true
	toolbar.add_child(toggle_panels)
	toggle_panels.toggled.connect(func(on: bool) -> void:
		chooser.visible = on
		if on:
			chooser.reset_size()
			_center_toolbar())
	chooser.hide()
	chooser.add_theme_stylebox_override("panel", preload("res://scripts/interface_theme.gd").frame())
	add_child(chooser)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",16)
	chooser.add_child(grid)
	for key in LABELS:
		var check := CheckButton.new()
		check.text = LABELS[key]
		check.custom_minimum_size = Vector2(276,34)
		check.add_theme_font_size_override("font_size",14)
		grid.add_child(check)
		checks[key] = check
		check.toggled.connect(_toggle_panel.bind(key))

func _sync_checks() -> void:
	for key in checks:
		var check: CheckButton = checks[key]
		check.visible = key not in GROUP_KEYS if hud.compact else key not in ["report","strip"]
		check.set_pressed_no_signal(enabled(key))

func enabled(key: String) -> bool:
	return key not in hidden_keys

func _toggle_panel(on: bool, key: String) -> void:
	if on:
		hidden_keys.erase(key)
		panels[key].show()
	elif enabled(key):
		hidden_keys.append(key)
		panels[key].hide()
	game._layout_panels()
	queue_redraw()

func _restore_hidden() -> void:
	for key in hidden_keys:
		if panels.has(key): panels[key].show()
	hidden_keys.clear()

func _defaults() -> Array:
	return MINI_OFF.duplicate() if hud.compact else []

func setup(owner_game, entry: Button) -> void:
	game = owner_game
	theme = game.menu_theme
	hud = game.expedition_hud
	var layer := CanvasLayer.new()
	layer.layer = 126
	game.add_child(layer)
	layer.add_child(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hide()
	config.load(PATH)
	panels = {"map":game.depth_minimap_panel, "radar":game.proximity_radar,
		"sonar":game.cave_sonar, "route":game.navigation_panel, "depth":game.depth_panel,
		"legend":game.map_legend_panel, "record":game.room_details_panel,
		"counts":game.level_panel, "catalog":game.catalogs_panel, "progress":game.level_progress_strip,
		"report":hud.mission_panel, "strip":hud.strip_panel, "corpse":game.dead_corpse_notice}
	var groups: HBoxContainer = game.equipment_bar.get_child(0)
	for i in GROUP_KEYS.size():
		panels[GROUP_KEYS[i]] = groups.get_child(i)
	# Only fade the backing plate. Labels and map markers stay fully opaque.
	game.depth_minimap_panel.get_child(0).self_modulate.a = 0.70
	add_child(toolbar)
	toolbar.add_theme_constant_override("separation", 8)
	var tip := Label.new()
	tip.text = "Arrossega per moure · Cantonada o roda per ajustar la mida"
	tip.add_theme_font_size_override("font_size", 14)
	toolbar.add_child(tip)
	_build_chooser()
	for action in [["Restableix", reset_layout], ["Cancel·la", finish.bind(false)], ["Desa", finish.bind(true)]]:
		var button: Button = game._button(action[0],Vector2.ZERO,Vector2(122,38),action[0]!="Desa")
		button.custom_minimum_size = Vector2(122,38)
		toolbar.add_child(button)
		button.pressed.connect(action[1])
	toolbar.resized.connect(_center_toolbar)
	resized.connect(_center_toolbar)
	game.map_options_window.about_to_popup.connect(func() -> void:
		entry.visible = hud.is_visible_in_tree() and not game._status_is_open() and not game.manually_paused)
	entry.pressed.connect(func() -> void:
		game.map_options_window.hide()
		begin.call_deferred())
	# Container sorting and the navigation/status refreshes may restore default transforms.
	RenderingServer.frame_pre_draw.connect(apply_layout)

func _center_toolbar() -> void:
	toolbar.position = Vector2(roundf((size.x-toolbar.size.x)*0.5),12)
	chooser.position = Vector2(roundf((size.x-chooser.size.x)*0.5),toolbar.get_rect().end.y+12)

func before_layout() -> void:
	if profile == "": return
	# These two controls don't otherwise get a new transform on every layout.
	if layout.has("depth"):
		game.depth_panel.position = Vector2(0,8)
		game.depth_panel.scale = Vector2.ONE * game.SIDE_PANEL_SCALE
	if layout.has("report"):
		hud.mission_panel.scale = Vector2.ONE

func select_profile() -> void:
	var extent := get_viewport_rect().size
	var next := ""
	if hud.visible:
		next = ("mini_" if hud.compact else "full_") + str(roundi(100 * extent.aspect()))
	if profile != next:
		if visible:
			hide()
			drag = ""
			game._update_game_pause()
		# Restore the previous profile before the normal layout hides compact-only controls.
		for key in hidden_keys:
			if panels.has(key) and key not in ["report","strip","corpse"]: panels[key].show()
		panels.corpse = hud.controls.corpse if hud.compact else game.dead_corpse_notice
		profile = next
		hidden_keys = config.get_value(profile,"hidden",_defaults()).duplicate() if profile != "" else []
		layout = config.get_value(profile,"panels",{}).duplicate() if profile != "" else {}
		game.equipment_bar.get_child(0).queue_sort()
	if not enabled("corpse"): panels.corpse.hide()
	if hud.visible and not hud.compact and not enabled("depth"):
		hud._put("session",16,10,110,36)

func apply_layout() -> void:
	if not hud.visible: return
	for key in hidden_keys:
		if panels.has(key) and panels[key].visible: panels[key].hide()
	if layout.is_empty(): return
	var extent := get_viewport_rect().size
	for key in layout:
		if not panels.has(key): continue
		var panel: Control = panels[key]
		if not panel.is_visible_in_tree() or panel.size.x <= 0 or panel.size.y <= 0: continue
		var data: Vector3 = layout[key]
		var factor := minf(data.z/panel.size.x, minf(extent.x/panel.size.x, extent.y/panel.size.y))
		var parent_scale := panel.get_parent_control().get_global_transform().get_scale()
		var target := Vector2.ONE * factor / parent_scale
		if not panel.scale.is_equal_approx(target): panel.scale = target
		var pos := (extent-panel.size*factor) * Vector2(data.x,data.y)
		if not panel.global_position.is_equal_approx(pos): panel.global_position = pos

func begin() -> void:
	if visible or not hud.available() or not hud.is_visible_in_tree(): return
	original = layout.duplicate()
	previous_hidden = hidden_keys.duplicate()
	toggle_panels.button_pressed = false
	_sync_checks()
	show()
	game._update_game_pause()
	toolbar.reset_size()
	_center_toolbar()
	queue_redraw()

func reset_layout() -> void:
	drag = ""
	before_layout()
	layout.clear()
	_restore_hidden()
	hidden_keys = _defaults()
	_sync_checks()
	game.equipment_bar.get_child(0).queue_sort()
	game._layout_panels()
	queue_redraw()

func finish(save: bool) -> void:
	hide()
	drag = ""
	if save:
		config.set_value(profile,"panels",layout.duplicate())
		config.set_value(profile,"hidden",hidden_keys.duplicate())
		if config.save(PATH) != OK: push_warning("Could not save HUD layout")
	else:
		before_layout()
		_restore_hidden()
		hidden_keys = previous_hidden.duplicate()
		layout = original.duplicate()
		game.equipment_bar.get_child(0).queue_sort()
		game._layout_panels()
	game._update_game_pause()

func _input(event: InputEvent) -> void:
	if not visible: return
	if event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_ESCAPE: finish(false)
			elif event.keycode in [KEY_ENTER,KEY_F12]: finish(true)
		get_viewport().set_input_as_handled()

func _at(point: Vector2) -> String:
	var keys := panels.keys()
	keys.reverse()
	for key in keys:
		var panel: Control = panels[key]
		if panel.is_visible_in_tree() and panel.get_global_rect().has_point(point): return key
	return ""

func _set_rect(key: String, pos: Vector2, width: float) -> void:
	var panel: Control = panels[key]
	var extent := get_viewport_rect().size
	var ratio := panel.size.aspect()
	var maximum := minf(extent.x,extent.y*ratio)
	width = clampf(width,minf(64,maximum),maximum)
	var free := (extent - Vector2(width,width/ratio)).max(Vector2.ZERO)
	var fraction := pos.clamp(Vector2.ZERO,free)/free.max(Vector2.ONE)
	layout[key] = Vector3(fraction.x,fraction.y,width)
	apply_layout()
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if not event.pressed:
			if event.button_index == MOUSE_BUTTON_LEFT: drag = ""
			queue_redraw()
			return
		if chooser.visible:
			toggle_panels.button_pressed = false
			accept_event()
			return
		var key := _at(event.position)
		if key == "": return
		var rect: Rect2 = panels[key].get_global_rect()
		if event.button_index == MOUSE_BUTTON_LEFT:
			start = event.position
			drag = key
			initial = rect
			resizing = Rect2(rect.end-Vector2.ONE*HANDLE,Vector2.ONE*HANDLE).has_point(start)
		elif event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var factor := 1.1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0/1.1
			_set_rect(key,rect.get_center()-rect.size*factor*0.5,rect.size.x*factor)
	elif event is InputEventMouseMotion and drag == "":
		var key := _at(event.position)
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		if key != "":
			var end: Vector2 = panels[key].get_global_rect().end
			mouse_default_cursor_shape = Control.CURSOR_FDIAGSIZE if Rect2(end-Vector2.ONE*HANDLE,Vector2.ONE*HANDLE).has_point(event.position) else Control.CURSOR_MOVE
	elif event is InputEventMouseMotion and drag != "":
		var delta: Vector2 = event.position-start
		if resizing:
			_set_rect(drag,initial.position,initial.size.x*(1+delta.dot(initial.size)/initial.size.length_squared()))
		else:
			_set_rect(drag,initial.position+delta,initial.size.x)
	accept_event()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.01,0.04,0.07,0.18))
	for key in panels:
		var panel: Control = panels[key]
		if not panel.is_visible_in_tree(): continue
		var rect := panel.get_global_rect()
		var tint := Color("ffbe62") if drag == key else EDGE
		draw_rect(rect,tint,false,2)
		draw_rect(Rect2(rect.end-Vector2.ONE*HANDLE,Vector2.ONE*HANDLE),tint)
	draw_rect(toolbar.get_rect().grow(7),Color("081923"))
	draw_rect(toolbar.get_rect().grow(7),EDGE,false,1)
