extends Control

signal finished

const Dub := preload("res://scripts/dubbing.gd")
var dub := Dub.new()

const ART := preload("res://scripts/surface_base_art.gd")
const SUIT := preload("res://assets/sprites/explorador_pixel_art_equipat.png")
const UI := preload("res://scripts/interface_theme.gd")
const CUTS := [0, 4, 8, 18, 22, 26, 32, 35, 42, 48, 53, 57, 60]
const CAPTIONS := [
	"Terra, aquí Subterra. Ens autoritzeu a sortir?",
	"Teniu llum verda. Bon viatge, Subterra.",
	"Sis a bord. Tots els sistemes operatius.",
	"Després de mesos de viatge, per fi el veiem.",
	"Mart. A sota hi ha les coves que venim a explorar.",
	"Entrem a l’atmosfera. Agafeu-vos fort.",
	"Terra, em rebeu? Terra…",
	"He recuperat el control. Prepareu-vos per aterrar.",
	"Contacte amb la superfície.",
	"Obro els ulls. Ja soc a la base.",
	"La primera entrada és a les Coves oxidades.",
]
const PORTRAITS := preload("res://assets/ui/crew_portraits.png")
# Row-major atlas, in CREW_01 through CREW_06 order.
const CREW := [
	["Daniel", "Morgan", "Comandant"],
	["Elena", "Vidal", "Geòloga"],
	["Kenji", "Nakamura", "Enginyer"],
	["Amara", "Okafor", "Astrobiòloga"],
	["Gabriel", "Costa", "Metge"],
	["Maya", "Laurent", "Pilot"],
]
const AQUA := Color("75e4eb")
const IDS := ["CREW_01","CREW_02","CREW_03","CREW_04","CREW_05","CREW_06"]
const TRAITS := [
	"−10% de consum d’oxigen",
	"+15% de minerals extrets",
	"−10% de consum de bateria del casc",
	"+15% de punts de recerca",
	"−10% de fatiga",
	"+10% de velocitat",
]
const CONFIRM := Rect2(902,604,340,82)
var bind_crew: Callable
var profile_name := ""
var choosing := false
var skip_after_choice := false
var candidate := -1
var save_error := false
var bound_id := ""

static func crew_name(id: String) -> String:
	var index := IDS.find(id)
	if index < 0: return ""
	return CREW[index][0]+" "+CREW[index][1]
const INK := Color("060e19")
const SKIP := Rect2(1030, 23, 214, 52)
var elapsed := 0.0
var stars := PackedVector2Array()
const FLIGHT := preload("res://assets/sprites/intro_flight.png")
const COCKPIT := preload("res://assets/ui/intro_cockpit.png")
var cover := Control.new()
enum Angle { FRONT, SIDE, CHASE, REAR }
var globe := ColorRect.new()
var sphere := ShaderMaterial.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var rng := RandomNumberGenerator.new()
	rng.seed = 286
	for i in 310:
		stars.append(Vector2(rng.randf_range(0,1280), rng.randf_range(90,575)))
	sphere.shader = preload("res://shaders/intro_planet.gdshader")
	sphere.set_shader_parameter("maps", preload("res://assets/textures/intro_planets.png"))
	globe.material = sphere
	globe.mouse_filter = MOUSE_FILTER_IGNORE
	globe.show_behind_parent = true
	add_child(globe)
	var sky := ColorRect.new()
	sky.color = INK
	sky.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(sky)
	sky.show_behind_parent = true
	move_child(sky,0)
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(cover)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.mouse_filter = MOUSE_FILTER_IGNORE
	cover.hide()
	preload("res://scripts/title_screen.gd").add_cover(cover)

func _process(delta: float) -> void:
	if choosing: return
	var scene := 0
	while scene<CAPTIONS.size() and elapsed>=CUTS[scene+1]: scene += 1
	if scene<CAPTIONS.size():
		dub.play(self,Dub.opening(IDS.find(bound_id),scene))
		if dub.active() and elapsed+delta>=CUTS[scene+1]: return
	elapsed += delta
	if bind_crew.is_valid() and elapsed >= CUTS[2]:
		_choose(false)
		return
	if elapsed >= CUTS.back():
		_finish()
	else:
		queue_redraw()

func _finish() -> void:
	dub.stop()
	if bind_crew.is_valid():
		_choose(true)
		return
	set_process(false)
	set_process_input(false)
	finished.emit()

func _view() -> Transform2D:
	var s := minf(size.x/1280, size.y/720)
	return Transform2D(Vector2(s,0), Vector2(0,s), (size - Vector2(1280,720)*s)*0.5)

func _input(event: InputEvent) -> void:
	get_viewport().set_input_as_handled()
	if choosing:
		_choice_input(event)
		return
	if not event.is_pressed() or event.is_echo(): return
	if event is InputEventKey and event.keycode in [KEY_ESCAPE,KEY_SPACE,KEY_ENTER]:
		_finish()
	elif event is InputEventJoypadButton and event.button_index in [JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_START]:
		_finish()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and SKIP.has_point(_view().affine_inverse()*event.position):
		_finish()

func _choose(skip: bool) -> void:
	dub.stop()
	choosing = true
	skip_after_choice = skip
	elapsed = CUTS[2]+2.0
	queue_redraw()

func _card(index: int) -> Rect2:
	return Rect2(Vector2(32,119)+Vector2(index%3,floori(index/3.0))*Vector2(410,224),Vector2(396,208))

func _choice_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo(): return
	var next := candidate
	var confirm := false
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var point: Vector2 = _view().affine_inverse()*event.position
		for i in CREW.size():
			if _card(i).has_point(point): next = i
		confirm = CONFIRM.has_point(point)
	elif event is InputEventKey or event is InputEventJoypadButton:
		var pad := event is InputEventJoypadButton
		var code: int = event.button_index if pad else event.keycode
		if code == (JOY_BUTTON_A if pad else KEY_ENTER):
			confirm = candidate >= 0
			if not confirm: next = 0
		elif code == (JOY_BUTTON_DPAD_LEFT if pad else KEY_LEFT):
			next = posmod(candidate-1,6) if candidate >= 0 else 0
		elif code == (JOY_BUTTON_DPAD_RIGHT if pad else KEY_RIGHT):
			next = (candidate+1)%6
		elif code in ([JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN] if pad else [KEY_UP,KEY_DOWN]):
			next = (candidate+3)%6 if candidate >= 0 else 0
		elif code == (JOY_BUTTON_B if pad else KEY_ESCAPE):
			next = -1
	if candidate != next:
		candidate = next
		save_error = false
	if confirm and candidate >= 0:
		save_error = not bind_crew.call(IDS[candidate])
		if not save_error:
			bound_id = IDS[candidate]
			bind_crew = Callable()
			choosing = false
			elapsed = CUTS[3]-1.5
			if skip_after_choice: _finish()
	queue_redraw()

func _draw_choice() -> void:
	_text("Tria el teu astronauta",Vector2(640,57),32,Color("fff0da"),1160,true)
	_text(tr("Perfil")+" · "+profile_name,Vector2(640,94),23,AQUA,1160)
	if candidate < 0:
		_text("Selecciona un retrat per veure l’avantatge",Vector2(640,620),28,AQUA,1180)
		_text("Quan completis la missió podràs triar un altre astronauta.",Vector2(640,669),24,Color.WHITE,1180)
		return
	_text(TRAITS[candidate],Vector2(456,622),29,AQUA,845)
	_text("No s’ha pogut desar. Torna-ho a provar." if save_error else "Quan completis la missió podràs triar un altre astronauta.",Vector2(456,666),23,Color("ffbb75"),846)
	draw_rect(CONFIRM,Color("16454e"))
	draw_rect(CONFIRM,AQUA,false,3)
	_text("Confirma la tria",CONFIRM.get_center()+Vector2(0,9),24,Color.WHITE,312,true)

func _text(value: String, center: Vector2, height: int, color: Color, width: float, title := false) -> void:
	var font := theme.get_font("title_font","Window") if title else UI.body_font()
	var line := tr(value)
	var length := font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,height).x
	if length > width: height = floori(height*width/length)
	draw_string(font,center-Vector2(width/2,0),line,HORIZONTAL_ALIGNMENT_CENTER,width,height,color)

func _ship(pos: Vector2, w: float) -> void:
	var extent := Vector2(w,w/ART.SHUTTLE_SOURCE.size.aspect())
	draw_texture_rect_region(ART.SHUTTLE,Rect2(pos-extent/2,extent),ART.SHUTTLE_SOURCE)

func _fly(angle: Angle, pos: Vector2, width: float, bank: float) -> void:
	var tile := FLIGHT.get_size()/Vector2(2,2)
	var grid := Vector2(angle%2, floori(angle/2.0))
	var scale_factor := width/tile.x
	draw_set_transform_matrix(_view()*Transform2D(bank, Vector2.ONE*scale_factor, 0, pos))
	# Engine positions in the local coordinates of each camera angle.
	if angle == Angle.SIDE or angle == Angle.CHASE:
		var ports := [Vector2(76,182),Vector2(76,288)] if angle == Angle.SIDE else [Vector2(149,330),Vector2(248,383)]
		var axis := Vector2.LEFT if angle == Angle.SIDE else Vector2(-1,0.54).normalized()
		for port: Vector2 in ports:
			var start := port-tile/2
			var reach := 148.0+7.0*sin(elapsed*19)
			for j in 4:
				var spread := axis.orthogonal()*(32-7*j)
				var tip := start+axis*(reach-28*j)
				draw_colored_polygon(PackedVector2Array([start-spread,tip,start+spread]),Color(0.26,0.94,1.0,0.12+j*0.08))
	draw_texture_rect_region(FLIGHT,Rect2(-tile/2,tile),Rect2(grid*tile,tile))
	draw_set_transform_matrix(_view())

func _person(pos: Vector2, h: float, frame: int) -> void:
	var cell := SUIT.get_size()/Vector2(4,2)
	var extent := Vector2(h*cell.aspect(),h)
	draw_texture_rect_region(SUIT,Rect2(pos-extent/2,extent),Rect2(Vector2(frame%4,frame/4)*cell,cell))

static func portrait_region(index: int) -> Rect2:
	var tile := PORTRAITS.get_size()/Vector2(3,2)
	return Rect2(Vector2(index%3, floori(index/3.0))*tile,tile)

func _draw_crew(t: float) -> void:
	for i in CREW.size():
		var frame := _card(i)
		var origin := frame.position
		var active := choosing or t*7.5 >= i
		var accent := AQUA if active else Color("476371")
		var selected: bool = candidate == i if choosing else bound_id == IDS[i]
		draw_rect(frame,Color("493124") if selected else Color("102532"))
		draw_rect(frame,Color("ffae60") if selected else Color("365968"),false,4 if selected else 2)
		draw_texture_rect_region(PORTRAITS,Rect2(origin+Vector2(8,8),Vector2(192,192)),portrait_region(i))
		var anchor := origin+Vector2(298,0)
		_text("✓" if selected else "0%d" % (i+1),anchor+Vector2(0,40),20,accent,170)
		_text(CREW[i][0],anchor+Vector2(0,89),27,Color("fff0da"),180,true)
		_text(CREW[i][1],anchor+Vector2(0,121),27,Color("fff0da"),180,true)
		_text(CREW[i][2],anchor+Vector2(0,174),24,AQUA,178)
		draw_rect(Rect2(origin,Vector2(64,4)),accent)
		draw_rect(Rect2(frame.end-Vector2(64,4),Vector2(64,4)),accent)

func _draw_cockpit(interference: bool) -> void:
	var shake := Vector2(sin(elapsed*31),cos(elapsed*23))*2.0 if interference else Vector2.ZERO
	var origin := Vector2(-4,88)+shake
	draw_texture_rect(COCKPIT,Rect2(origin,Vector2(1288,495)),false)
	# Live sweep and signal loss on the centre display.
	var radar := origin+Vector2(644,342)
	draw_rect(Rect2(radar-Vector2(62,40),Vector2(124,80)),Color("002024"))
	for i in 4:
		draw_arc(radar,9+i*9,0,TAU,48,Color("136361"),1.5)
	for axis in [Vector2.RIGHT*60,Vector2.DOWN*39]:
		draw_line(radar-axis,radar+axis,Color("24948b"),1.5)
	for i in 12:
		var ray := Vector2.RIGHT.rotated(elapsed*2.35-i*0.04)
		draw_line(radar,radar+ray*37,Color(0.1,1,0.86,0.85-i*0.065),2)
	if interference:
		for i in 13:
			var y := fposmod(elapsed*90+i*17,76)
			draw_rect(Rect2(radar+Vector2(-61,y-38),Vector2(122,2)),Color("ffaf6477"))
		for x in [186,1102]:
			draw_circle(origin+Vector2(x,17),30,Color(1,0.25,0.04,0.18+0.12*sin(elapsed*7)))

func _draw() -> void:
	var view := _view()
	draw_set_transform_matrix(view)
	var scene := 0
	while scene < CUTS.size()-2 and elapsed >= CUTS[scene+1]: scene += 1
	var t := inverse_lerp(CUTS[scene],CUTS[scene+1],elapsed)
	cover.visible = scene == 11
	if cover.visible:
		globe.hide()
		cover.modulate.a = smoothstep(0.0,0.65,elapsed-CUTS[11])
		return
	var earth := scene < 2
	globe.visible = scene in [0,1,3,4,5,6,7]
	var radius := 268.0-elapsed*19 if earth else 164.0+pow((elapsed-18)/24.0,2)*1200.0
	var center := Vector2(335-elapsed*22,345) if earth else Vector2(922-13*(elapsed-18),332+maxf(0,radius-225)*0.82)
	var cockpit := scene in [4,5,6]
	if cockpit:
		var approach := inverse_lerp(22.0,35.0,elapsed)
		radius = 91.0+510.0*approach*approach
		center = Vector2(776-174*approach,256+0.74*(radius-91.0))
	if globe.visible:
		globe.position = view*(center-Vector2.ONE*radius*1.08)
		globe.size = view.get_scale()*radius*2.16
		sphere.set_shader_parameter("earth",earth)
		sphere.set_shader_parameter("tilt",0.30 if earth else -0.22)
		sphere.set_shader_parameter("longitude",0.45+elapsed*0.01 if earth else 0.30+(elapsed-18)*0.006)
	for i in stars.size():
		var pt := Vector2(fposmod(stars[i].x-elapsed*(3+i%7),1280),stars[i].y)
		if globe.visible and pt.distance_to(center)<radius*1.02: continue
		draw_rect(Rect2(pt,Vector2.ONE*(1+i%3)), Color("b0d7ec",0.26+0.12*(i%5)))
	match scene:
		0:
			_fly(Angle.FRONT,Vector2(684+280*t,280+104*t),446+160*t,-0.13*t)
		1:
			_fly(Angle.SIDE,Vector2(552+508*t,374-116*t),595-290*t,-0.07-0.10*t)
		2:
			_draw_crew(t)
		3,4,5,6,7:
			if cockpit:
				_draw_cockpit(scene == 6)
			else:
				if scene == 3:
					_fly(Angle.CHASE,Vector2(305+264*t,410-90*t),527-228*t,0.08*t)
				else:
					_fly(Angle.REAR,Vector2(510+220*t,245+160*t),488-186*t,0.18*cos(t*PI))
		8,9,10:
			draw_texture_rect(ART.LANDSCAPES[0],Rect2(0,90,1280,490),false,Color("dba895"))
			var drop: float = 235*pow(1-t,2) if scene == 8 else 0.0
			draw_ellipse_shadow(Vector2(430,448))
			_ship(Vector2(430,350-drop),415)
			if scene >= 9:
				draw_texture_rect_region(ART.BASE_ATLAS,Rect2(715,140,285,340),ART.MODULE_ENTRIES[0].source)
				_person(Vector2(675,475),115,0)
				var lid := 245*(1-smoothstep(0,0.65,t)) if scene == 9 else 0.0
				draw_rect(Rect2(0,90,1280,lid),INK)
				draw_rect(Rect2(0,580-lid,1280,lid),INK)
	draw_rect(Rect2(0,0,1280,90),INK)
	draw_rect(Rect2(0,580,1280,140),INK)
	if choosing:
		_draw_choice()
	else:
		_draw_flight_labels(scene,cockpit)
	# Mask the sides of the film on wider displays.
	for x in [-size.x/view.x.x,1280.0]:
		draw_rect(Rect2(x,-size.y/view.x.x,size.x/view.x.x,3*size.y/view.x.x),INK)
	var extra := view.origin.y/view.x.x
	draw_rect(Rect2(0,-extra,1280,extra),INK)
	draw_rect(Rect2(0,720,1280,extra),INK)

func _draw_flight_labels(scene: int, cockpit: bool) -> void:
	_text("Registre de vol",Vector2(202,60),26,AQUA,350,true)
	_text("T + 00:%02d" % int(elapsed),Vector2(640,60),23,Color.WHITE,260)
	draw_rect(SKIP, Color("173343"))
	_text("ESC  ·  "+tr("Salta"),SKIP.get_center()+Vector2(0,8),22,Color.WHITE,192)
	if scene < CAPTIONS.size():
		_text(CAPTIONS[scene],Vector2(640,652),32,Color("fff0da"),1190)
	draw_rect(Rect2(40,690,1200,4),Color("214152"))
	draw_rect(Rect2(40,690,elapsed*20,4),AQUA)
	var fade := 1.0-smoothstep(0,0.45,minf(elapsed-CUTS[scene],CUTS[scene+1]-elapsed))
	if cockpit:
		fade = 1.0-smoothstep(0,0.45,minf(elapsed-22,35-elapsed))
	if scene == 10:
		draw_rect(Rect2(0,0,1280,720),Color(INK,smoothstep(56.5,57,elapsed)))
	draw_rect(Rect2(0,90,1280,490),Color(INK,fade))

func draw_ellipse_shadow(pos: Vector2) -> void:
	draw_set_transform_matrix(_view()*Transform2D(0,Vector2(1,0.28),0,pos))
	draw_circle(Vector2.ZERO,186,Color("220f1c99"))
	draw_set_transform_matrix(_view())
