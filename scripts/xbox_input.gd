extends CanvasLayer

const UI = preload("res://scripts/interface_theme.gd")
const PATH := "user://xbox.cfg"
const LT := 100
const RT := 101
const KEYS := [JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_X,JOY_BUTTON_Y,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER,LT,RT,JOY_BUTTON_LEFT_STICK,JOY_BUTTON_RIGHT_STICK,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_BACK,JOY_BUTTON_START]
const NAMES := ["A","B","X","Y","LB","RB","LT","RT","LS","RS","Amunt","Avall","Esquerra","Dreta","Vista","Menú"]
const ACTIONS := ["Interactua","Enrere","Utilitza l’eina","Escaneja","Eina anterior","Eina següent / radial","Activa l’escut","Dispara","Córrer","Vista del casc","Llum","Repara","Farmaciola","Balisa","Centre de control","Pausa"]
const TOOLS := ["mining","bio_scanner","beacon","ladder","medkit","repair_kit","helmet_spare","backpack"]
const LABELS := ["Pic","Escàner","Balisa","Escala","Farmaciola","Repara","Llum","Inventari"]
var game
var bindings := KEYS.duplicate()
var device := -1
var axes := [0.0,0.0,0.0,0.0]
var held := {}
var sensitivity := 1.0
var vibrate := true
var running := false
var tool := 0
var wheel := false
var hold_time := -1.0
var hint_time := 0.0
var pointer := Vector2.ZERO
var pointing := false
var dragging := false
var screen := Control.new()
var windows: Array[Window] = []
var cursor_window: Window
var rebinding := -1
var key_buttons: Array[Button] = []
var last_health := -1.0
var last_shield := -1.0
var last_contacts := 0
var radar_timer := 0.0
var mining := false

func setup(owner_game, options: VBoxContainer) -> void:
	game = owner_game
	layer = 150
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -5
	game.add_child(self)
	add_child(screen)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.draw.connect(_paint)
	var cfg := ConfigFile.new()
	if not game._isolated_campaign_preview and cfg.load(PATH)==OK:
		sensitivity = clampf(cfg.get_value("pad","speed",1.0),0.4,2.0)
		vibrate = cfg.get_value("pad","vibrate",true)
		var saved: Array = cfg.get_value("pad","keys",[])
		if saved.size()==KEYS.size() and KEYS.all(func(k): return k in saved):
			bindings = saved
	var entry: Button = game._button("Comandament Xbox",Vector2.ZERO,Vector2(300,34),true)
	entry.custom_minimum_size.y = 34
	options.add_child(entry)
	entry.pressed.connect(_settings)
	for node in game.find_children("*","Window",true,false): _watch(node)
	get_tree().node_added.connect(_watch)
	Input.joy_connection_changed.connect(_connection)
	get_window().focus_exited.connect(_focus_lost)

class WindowRelay extends Node:
	var pad
	func _input(event: InputEvent) -> void:
		if is_instance_valid(pad): pad._receive(event,get_window())

func _watch(node: Node) -> void:
	if not node is Window or node is PopupPanel or not game.is_ancestor_of(node): return
	var win := node as Window
	if win.visibility_changed.is_connected(_track.bind(win)):
		_track(win)
		return
	var relay := WindowRelay.new()
	relay.pad = self
	relay.process_mode = Node.PROCESS_MODE_ALWAYS
	win.add_child.call_deferred(relay,false,Node.INTERNAL_MODE_BACK)
	win.visibility_changed.connect(_track.bind(win))
	win.tree_exiting.connect(windows.erase.bind(win))
	_track(win)

func _track(win: Window) -> void:
	windows.erase(win)
	if win.visible: windows.append(win)

func _target() -> Window:
	return get_window() if windows.is_empty() else windows.back()

func _connection(id: int, connected: bool) -> void:
	if not connected and device==id: _reset()

func _focus_lost() -> void:
	if not DisplayServer.window_is_focused(): _reset()

func _reset() -> void:
	if is_instance_valid(popup_cursor):
		popup_cursor.queue_free()
		popup_cursor = null
	if dragging: _mouse(MOUSE_BUTTON_LEFT,false)
	if wheel: _close_wheel()
	tip = ""
	held.clear()
	axes.fill(0.0)
	running = false
	hold_time = -1
	pointing = false
	device = -1
	hint_time = 0
	last_health = -1
	screen.queue_redraw()

func _input(event: InputEvent) -> void:
	_receive(event,get_window())

func _receive(event: InputEvent, win: Window) -> void:
	if event is InputEventMouse or event is InputEventKey:
		if not event.has_meta("xbox") and event.device >= 0 and device>=0 and (not event is InputEventMouseMotion or event.relative.length()>1):
			_reset()
		return
	if not (event is InputEventJoypadButton or event is InputEventJoypadMotion): return
	win.set_input_as_handled()
	var code: int
	var down: bool
	if event is InputEventJoypadMotion:
		if event.axis <= JOY_AXIS_RIGHT_Y:
			if event.axis<0 or (device!=event.device and absf(event.axis_value)<0.23): return
			_activate(event.device)
			axes[event.axis] = event.axis_value
			return
		if event.axis not in [JOY_AXIS_TRIGGER_LEFT,JOY_AXIS_TRIGGER_RIGHT]: return
		code = LT if event.axis==JOY_AXIS_TRIGGER_LEFT else RT
		down = event.axis_value > (0.32 if held.has(code) else 0.58)
	else:
		code = event.button_index
		down = event.pressed
	if code not in KEYS or (not down and device!=event.device): return
	_activate(event.device)
	if held.has(code)==down: return
	if down: held[code] = true
	else: held.erase(code)
	_button(code,down)
	win.set_input_as_handled()

func _activate(id: int) -> void:
	if device==id: return
	_reset()
	device = id
	hint_time = 4
	pointer = _extent()*0.5
	cursor_window = _target()

func _stick(offset: int) -> Vector2:
	var raw := Vector2(axes[offset],axes[offset+1]).limit_length()
	return raw.normalized()*maxf(0,(raw.length()-0.21)/0.79)

func _menu() -> bool:
	return not windows.is_empty() or is_instance_valid(game.title_screen) or game.surface_mode or game.world.is_empty() or (get_tree().paused and not wheel)

func _helmet() -> bool:
	return game._p81_active() and is_instance_valid(game._p81_preview) and game._p81_preview.helmet_mode

func movement() -> Vector2:
	if device<0 or wheel or _menu() or game._rest_phase!=0 or game._shaft_transition_active or game._procedural_gallery_test: return Vector2.ZERO
	return _stick(0)

func _extent() -> Vector2:
	return _target().get_visible_rect().size

func _sync_target() -> void:
	if cursor_window != _target():
		cursor_window = _target()
		pointer = _extent()*0.5
		dragging = false
		pointing = false

func _push(event: InputEvent) -> void:
	var win := _target()
	# Route embedded clicks through the parent so Godot updates GUI focus and hover.
	if win!=get_window() and win.is_embedded():
		if event is InputEventMouse:
			event.position = get_window().get_screen_transform().affine_inverse() * (win.get_screen_transform() * event.position)
			event.global_position = event.position
		win = get_window()
	win.push_input(event,true)

func _motion(delta: Vector2) -> void:
	var old := pointer
	pointer = (pointer+delta).clamp(Vector2.ONE,_extent()-Vector2.ONE)
	pointing = true
	var motion := InputEventMouseMotion.new()
	motion.device = -8
	motion.position = pointer
	motion.global_position = pointer
	motion.relative = pointer-old
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT if dragging else 0
	_target().notify_mouse_entered()
	_push.call_deferred(motion)

func _mouse(index: MouseButton, down: bool) -> void:
	if index==MOUSE_BUTTON_LEFT: dragging = down
	var click := InputEventMouseButton.new()
	click.device = -8
	click.position = pointer
	click.global_position = pointer
	click.button_index = index
	click.pressed = down
	click.button_mask = MOUSE_BUTTON_MASK_LEFT if dragging else 0
	_push.call_deferred(click)

func _key(code: Key) -> void:
	var win := _target()
	for pressed in [true,false]:
		if not is_instance_valid(win): return
		var event := InputEventKey.new()
		event.set_meta("xbox",true)
		event.keycode = code
		event.pressed = pressed
		_push.call_deferred(event)

func _button(code: int, down: bool) -> void:
	_sync_target()
	if not down:
		if code==JOY_BUTTON_A and dragging: _mouse(MOUSE_BUTTON_LEFT,false)
		if code==bindings[5] and hold_time>=0:
			hold_time = -1
			if wheel: _close_wheel()
			elif not _menu(): _select(tool+1)
		return
	if rebinding>=0:
		var old := bindings.find(code)
		bindings[old] = bindings[rebinding]
		bindings[rebinding] = code
		rebinding = -1
		_save()
		return
	if wheel:
		if code in [LT,RT] and not _helmet():
			game._zoom_at(game._view_rect().get_center(),1.16 if code==RT else 1.0/1.16)
		if code==JOY_BUTTON_B:
			_select(previous_tool)
			_close_wheel()
		return
	if _menu():
		hold_time = -1
		running = false
		match code:
			JOY_BUTTON_A:
				_motion(Vector2.ZERO)
				_mouse(MOUSE_BUTTON_LEFT,true)
			JOY_BUTTON_B:
				if not windows.is_empty(): _key(KEY_ESCAPE)
				elif game.hud_layout.visible: game.hud_layout.finish(false)
				elif game._status_is_open(): game.expedition_hud.status_screen.hide()
				elif game.manually_paused: game._toggle_manual_pause()
				else: _key(KEY_ESCAPE)
			JOY_BUTTON_START:
				if game.manually_paused: game._toggle_manual_pause()
				elif game.surface_mode and windows.is_empty() and not is_instance_valid(game.title_screen): game._open_profiles()
			JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_DPAD_UP: _scroll(true)
			JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_DPAD_DOWN: _scroll(false)
			JOY_BUTTON_DPAD_LEFT: _key(KEY_LEFT)
			JOY_BUTTON_DPAD_RIGHT: _key(KEY_RIGHT)
		return
	var action := bindings.find(code)
	if game._rest_phase!=0:
		if action==1: _key(KEY_ESCAPE)
		return
	if game._shaft_transition_active or game._procedural_gallery_test or game._p81_preparing: return
	if _helmet() and action in [14,15,11]: game._p81_preview._exit_helmet()
	match action:
		0:
			if pointing and not _helmet():
				if game._over_ui(pointer):
					_mouse(MOUSE_BUTTON_LEFT,true)
					_mouse(MOUSE_BUTTON_LEFT,false)
				else: game._handle_world_left_click(pointer)
			elif not game.analysis_mode: game._focus_selected_cave()
			elif not game.dead_corpse_notice_record.is_empty() and game._corpse_in_reach(game.dead_corpse_notice_record.id): game._open_dead_corpse_details()
			elif game._can_collect_flora_sample(): game._collect_flora_sample()
			elif game._can_use_selected_level_access(): game._use_selected_level_access()
			elif game._can_use_workshop(): game._open_biome_base_menu()
			else: game._handle_world_left_click(game._world_to_screen(game.unit_position))
		1:
			if _helmet(): game._p81_preview._exit_helmet()
			elif game.mining_cave>=0: game._cancel_mining()
			elif game.bio_scan_room>=0: game._cancel_bio_scan()
			elif pointing: pointing = false
			else: game.expedition_hud._map()
		2: _use(tool)
		3: _scan()
		4: _select(tool-1)
		5: hold_time = 0
		6:
			if not game.defence_state.enabled: game.defence_system.toggle_shield(game)
			_tip(tr("Escut")+" · "+str(roundi(game.defence_state.shield)))
		7:
			var enemy: Dictionary = game.defence_system.enemy_at_screen(game,pointer) if pointing and not _helmet() else {}
			if game.defence_system.fire(game,enemy): _rumble(0.35,0.18,0.1)
		8: running = not running
		9:
			if not game.analysis_mode: game._focus_selected_cave()
			if game._p81_active() and is_instance_valid(game._p81_preview): _key(KEY_F11)
			pointing = false
		10: _use(6)
		11: _use(5)
		12: _use(4)
		13: _use(2)
		14: game.expedition_hud.open_status()
		15: game._toggle_manual_pause()

func _scroll(up: bool) -> void:
	var index := MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
	_motion(Vector2.ZERO)
	_mouse(index,true)
	_mouse(index,false)

func _scan() -> void:
	if not game.analysis_mode: game._focus_selected_cave()
	if not game.analysis_mode or game.selected_cave<0: return
	var room: int = game.selected_cave
	var origin: Vector2 = pointer if pointing else game._world_to_screen(game.unit_position)
	var points: Array[Vector2] = []
	if game._flora_is_visible() and not game.analyzed_flora.has(room): points.append(game._world_to_screen(game.flora_sites[room]))
	if game._fauna_is_visible() and not game.analyzed_fauna.has(room): points.append(game._world_to_screen(game._fauna_position(room)))
	if points.size()==2 and origin.distance_to(points[1])<origin.distance_to(points[0]): points.reverse()
	if points.is_empty(): _tip("Sense objectius visibles")
	else: game._select_flora(points[0])

func _use(index: int) -> void:
	if _helmet() and index in [5,7]: game._p81_preview._exit_helmet()
	match index:
		0: game._collect_material()
		1: _scan()
		2: game._deploy_beacon()
		3: game.expedition_hud._ladder()
		4: game._use_medkit()
		5: game._open_field_repair_menu()
		6: game._toggle_flashlight()
		7: game._open_inventory(false)
var previous_tool := 0
var tip := ""
var popup_cursor: Node2D

func _tip(label: String) -> void:
	tip = tr(label)
	hint_time = 2.0

func _select(index: int) -> void:
	tool = wrapi(index,0,TOOLS.size())
	_tip(LABELS[tool])

func _close_wheel() -> void:
	wheel = false
	hold_time = -1
	game._update_game_pause()
	_select(tool)

func _rumble(weak: float, strong: float, seconds: float) -> void:
	if vibrate and device in Input.get_connected_joypads():
		Input.start_joy_vibration(device,weak,strong,seconds)

func _feedback() -> void:
	radar_timer -= get_process_delta_time()
	if radar_timer<=0:
		radar_timer = 0.4
		var band := int(game.defence_system.radar_hint(game).get("band",0))
		if band in [1,2] and last_contacts not in [1,2]: _rumble(0.25,0.12,0.15)
		last_contacts = band
	var shield: float = game.defence_state.shield
	if last_health>=0 and (game.health<last_health or shield<last_shield): _rumble(0.45,0.65,0.2)
	elif game.mining_cave>=0 and not mining: _rumble(0.28,0.35,0.18)
	mining = game.mining_cave>=0
	last_health = game.health
	last_shield = shield

func _process(delta: float) -> void:
	if device<0: return
	_sync_target()
	var menu := _menu()
	var right := _stick(2)
	hint_time = maxf(0,hint_time-delta)
	if menu:
		if wheel: _close_wheel()
		hold_time = -1
		running = false
		if _stick(0).length()>right.length(): right = _stick(0)
	elif hold_time>=0:
		hold_time += delta
		if not wheel and hold_time>=0.28:
			previous_tool = tool
			wheel = true
			game._update_game_pause()
	if wheel:
		if right.length()>0.45: tool = wrapi(roundi((right.angle()+PI/2)*4/PI),0,8)
	elif not menu and _helmet():
		game._p81_preview.helmet_yaw += right.x*delta*2.7*sensitivity
		game._p81_preview.helmet_pitch = clampf(game._p81_preview.helmet_pitch-right.y*delta*1.9*sensitivity,-1.35,1.35)
		pointing = false
	elif not right.is_zero_approx() and hold_time<0:
		var displacement := right*right.length()*minf(delta,0.05)*sensitivity*maxf(720,_extent().y)
		var before := pointer
		_motion(displacement)
		if not menu and not game.analysis_mode:
			var pan := before+displacement-pointer
			if pan.length_squared()>0.01:
				game.center_map_during_move = false
				game.camera_offset -= pan
				game.queue_redraw()
	elif not menu and not movement().is_zero_approx():
		pointing = false
		pointer = game._world_to_screen(game.unit_position)
	if not menu and not wheel and not game.defence_state.is_empty(): _feedback()
	if is_instance_valid(popup_cursor) and (windows.is_empty() or popup_cursor.get_parent()!=cursor_window):
		popup_cursor.queue_free()
		popup_cursor = null
	if not windows.is_empty():
		if not is_instance_valid(popup_cursor):
			popup_cursor = Node2D.new()
			popup_cursor.z_index = 4095
			cursor_window.add_child(popup_cursor,false,Node.INTERNAL_MODE_BACK)
			popup_cursor.draw.connect(_cross.bind(popup_cursor,Vector2.ZERO))
		popup_cursor.position = pointer
	screen.queue_redraw()

func _cross(canvas: CanvasItem, at: Vector2) -> void:
	for dir in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
		canvas.draw_line(at+dir*4,at+dir*13,Color("061219"),5)
		canvas.draw_line(at+dir*5,at+dir*12,UI.ACCENT,3)
	canvas.draw_rect(Rect2(at-Vector2.ONE,Vector2(3,3)),Color.WHITE)

func _paint() -> void:
	if device<0 or not windows.is_empty(): return
	var mid := (screen.size*0.5).round()
	if wheel:
		screen.draw_rect(Rect2(Vector2.ZERO,screen.size),Color(0,0.02,0.04,0.54))
		screen.draw_circle(mid,160,Color("071823"))
		screen.draw_arc(mid,159,0,TAU,64,UI.LINE,2)
		for i in TOOLS.size():
			var at := (mid+Vector2.UP.rotated(i*PI/4)*112).round()
			game._draw_pixel_panel(screen,Rect2(at-Vector2(34,34),Vector2(68,68)),Color("165261") if i==tool else UI.PANEL,UI.ACCENT if i==tool else UI.LINE)
			var art: Texture2D = game._technology_equipment_icon(TOOLS[i])
			if art: screen.draw_texture_rect(art,Rect2(at-Vector2(26,26),Vector2(52,52)),false)
		_text(mid+Vector2(0,4),tr(LABELS[tool]),16)
		_text(mid+Vector2(0,28),tr(NAMES[KEYS.find(bindings[2])]),14)
		if not _helmet(): _text(mid+Vector2(0,187),"LT / RT · "+tr("Zoom"),14)
		return
	if _menu() or pointing: _cross(screen,pointer)
	if hint_time>0 and not _menu():
		var at := Vector2(mid.x,mid.y+118)
		game._draw_pixel_panel(screen,Rect2(at-Vector2(167,20),Vector2(334,40)))
		var label: String = tip if not tip.is_empty() else tr(NAMES[KEYS.find(bindings[5])]) + " · " + tr("Mantén per triar eina")
		_text(at+Vector2(0,5),label,15)

func _text(at: Vector2, label: String, px: int) -> void:
	screen.draw_string(UI.body_font(),at-Vector2(155,0),label,HORIZONTAL_ALIGNMENT_CENTER,310,px,Color.WHITE)

func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("pad","speed",sensitivity)
	cfg.set_value("pad","vibrate",vibrate)
	cfg.set_value("pad","keys",bindings)
	if not game._isolated_campaign_preview and cfg.save(PATH)!=OK: push_warning("Xbox settings could not be saved")
	for i in key_buttons.size():
		if is_instance_valid(key_buttons[i]): key_buttons[i].text = NAMES[KEYS.find(bindings[i])]

func _settings() -> void:
	var dialog := AcceptDialog.new()
	dialog.theme = game.menu_theme
	dialog.title = "Comandament Xbox"
	dialog.ok_button_text = "Tanca"
	var box := VBoxContainer.new()
	dialog.add_child(box)
	var row := HBoxContainer.new()
	box.add_child(row)
	game._add_equipment_label(row,"Sensibilitat",15,UI.ACCENT)
	var speed := HSlider.new()
	speed.custom_minimum_size = Vector2(180,30)
	speed.min_value = 0.4
	speed.max_value = 2.0
	speed.step = 0.1
	speed.value = sensitivity
	row.add_child(speed)
	speed.value_changed.connect(func(value): sensitivity = value; _save())
	var rumble := CheckButton.new()
	rumble.text = "Vibració"
	rumble.button_pressed = vibrate
	rumble.toggled.connect(func(on): vibrate = on; _save())
	row.add_child(rumble)
	var reset: Button = game._button("Restableix",Vector2.ZERO,Vector2(122,34),true)
	row.add_child(reset)
	reset.pressed.connect(func():
		rebinding = -1
		bindings = KEYS.duplicate()
		speed.value = 1
		rumble.button_pressed = true
		_save())
	game._add_equipment_label(box,"LS · Moviment     RS · Cursor / mirada",14,UI.TEXT)
	game._add_equipment_label(box,"Menús · A selecciona · B torna · LB / RB desplaça",13,UI.TEXT)
	game._add_equipment_label(box,"Tria un botó i prem el nou al comandament",13,UI.ACCENT)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation",10)
	box.add_child(grid)
	key_buttons.clear()
	for i in ACTIONS.size():
		var key: Button = game._button(NAMES[KEYS.find(bindings[i])],Vector2.ZERO,Vector2(88,34),true)
		key.custom_minimum_size = Vector2(98,34)
		grid.add_child(key)
		key_buttons.append(key)
		var label: Label = game._add_equipment_label(grid,ACTIONS[i],14,UI.TEXT)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.custom_minimum_size.x = 202
		key.pressed.connect(func():
			if rebinding>=0: key_buttons[rebinding].text = NAMES[KEYS.find(bindings[rebinding])]
			rebinding = i
			key.text = "…")
	dialog.visibility_changed.connect(func():
		if not dialog.visible:
			rebinding = -1
			key_buttons.clear()
			dialog.queue_free())
	game._popup_over_existing_windows(dialog)
