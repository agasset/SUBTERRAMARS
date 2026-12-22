extends "res://scripts/mission_intro.gd"

const FLIGHTS := ["He tornat a sentir la interferència de l’arribada a Mart.","He sentit la meva veu per ràdio. El micròfon estava apagat.","La base ja ens enviava senyals abans d’aterrar."]
const PERSONAL := ["He comptat set respostes quan he passat llista.","Una llum bategava sota les roques. La veia pel finestral.","He apagat el radar. El punt seguia avançant.","He entelat el vidre amb l’alè. Algú ha fet el mateix des de fora.","Tothom dormia. Els sis cors bategaven alhora.","He deixat anar els comandaments. La nau ha girat tota sola."]
const STAGES := ["Tanquem la base. Tothom a bord.","Enlairament","En ruta","Descens","Base operativa"]
var dream := false
var memory := -1
var sector := ""
var surface_seeds := Vector2i.ZERO
var surface_scale := 1.0
var surface_hatch := Vector2.ZERO
var ground := ART.new()
var lines: Array = []
var reflection: TextureRect
# Eye centres and half-extents in each 512 px crew portrait.
const EYES := [
	[Vector4(167,170,22,9),Vector4(254,157,24,9)],
	[Vector4(272,169,28,10),Vector4(357,182,21,10)],
	[Vector4(264,167,23,9),Vector4(346,178,19,9)],
	[Vector4(291,184,28,10),Vector4(373,204,19,9)],
	[Vector4(247,156,25,9),Vector4(338,170,21,9)],
	[Vector4(268,174,27,11),Vector4(354,188,21,10)],
]
const DREAM_WALL := preload("res://assets/arches/cave_rock_detail_v1.png")
const RUBBLE := preload("res://scripts/cave_rubble.gd")

func _bloom(at: Vector2, radius: Vector2, color: Color) -> void:
	var halo := preload("res://scripts/cave_visual_style.gd").contact_mesh()
	draw_mesh(halo,null,Transform2D(Vector2(radius.x,0),Vector2(0,radius.y),at),color)

func _draw_veins(power: float) -> void:
	# Fractures are fixed in the rock. Only the light travels outwards.
	var rng := RandomNumberGenerator.new()
	rng.seed = 871
	var source := Vector2(606,246)
	_bloom(source,Vector2(212,100),Color(0.13,0.12,0.66,0.46*power))
	for arm: Vector3 in [Vector3(-134,-37,5),Vector3(98,36,6),Vector3(-65,76,4),Vector3(109,-52,11),Vector3(-208,65,21)]:
		var count := absi(int(arm.x)) >> 1
		var offset := 0.0
		for i in count:
			var t := float(i)/count
			offset = offset*0.94+rng.randf_range(-1.5,1.5)
			var p := (source+Vector2(arm.x,arm.y)*t+Vector2(0,offset+sin(t*16)*5)).snapped(Vector2(2,2))
			var width := ceilf(arm.z*(1.0-t)*rng.randf_range(0.65,1.15)*(0.77+0.23*cos(t*31)))
			var light := power*(0.78+0.22*cos(t*9-elapsed*7))
			if i%6 == 0:
				_bloom(p,Vector2(38,28)+Vector2.ONE*width,Color(0.02,0.48,1,0.28*light*(1-t)))
			draw_rect(Rect2(p.x,p.y-width,2,width*1.6+1),Color("180e28"))
			draw_rect(Rect2(p.x,p.y-width*0.8,2,width*1.35),Color(0.05,0.46,1,0.32+0.68*light))
			draw_rect(Rect2(p.x,p.y-width*0.41,2,width*0.87),Color(0.12,1,0.96,light))
			if width > 3:
				draw_rect(Rect2(p.x,p.y-width*0.2,2,width*0.4),Color(0.93,1,1,light))
	_bloom(source,Vector2(85,48),Color(0.05,0.97,1,power*0.48))
	_bloom(source,Vector2(42,19),Color(0.76,1,1,power*0.82))
	_bloom(source,Vector2(84,3),Color(0.65,1,1,power*0.70))
	for i in 36:
		var age := fposmod(elapsed*0.26+float(i)*0.618,1.0)
		var x := rng.randf_range(-131,70)
		var p := (source+Vector2(x+sin(i+elapsed)*5,-x*0.32-age*68)).round()
		var intensity := sin(age*PI)*power
		_bloom(p,Vector2(7,7),Color(0.06,0.82,1,intensity*0.65))
		draw_rect(Rect2(p,Vector2(2,2)),Color(0.72,1,1,intensity))

func _draw_geologist_dream() -> void:
	# All coordinates are in the cockpit's 1280 × 720 reference frame.
	var drift := Vector2(-elapsed*3.1,3.0*sin(elapsed*0.68))
	var beat := fposmod(elapsed,1.65)
	var pulse := exp(-pow((beat-0.31)/0.15,2.0))+0.55*exp(-pow((beat-0.67)/0.17,2.0))
	var power := 0.21+0.79*pulse
	draw_set_transform_matrix(_view()*Transform2D(0.0,drift))
	draw_texture_rect(DREAM_WALL,Rect2(-20,-260,1360,1060),false,Color("ab7864"))
	_draw_veins(power)
	var regions := RUBBLE.regions()
	for stone: Vector3 in [Vector3(2,346,460),Vector3(5,912,448),Vector3(0,649,340)]:
		var src: Rect2 = regions[int(stone.x)]
		var extent := src.size*(stone.z/src.size.x)
		var foot := Vector2(stone.y,371.0 if stone.x == 0 else 356.0)
		var tint := Color("bd8c79").lerp(Color("93eeff"),power*0.42)
		draw_texture_rect_region(RUBBLE.ATLAS,Rect2(foot-extent*Vector2(0.5,1.0),extent),src,tint)
	_bloom(Vector2(633,217),Vector2(107,39),Color(0.08,0.67,1,power*0.32))
	draw_set_transform_matrix(_view())

static func captions(context: Node, crew: String, is_dream: bool, index: int) -> Array:
	if index < 0: return []
	if not is_dream: return [context.tr(FLIGHTS[index])]
	var person := IDS.find(crew)
	match index:
		0: return [context.tr("He tornat a la cabina. Els sis érem al nostre lloc."), context.tr(PERSONAL[person])]
		1: return [context.tr("La ràdio de la nau s’ha encès en plena nit."), context.tr("«%s… encara em sents?»") % CREW[person][0]]
		_: return [context.tr("He parpellejat davant del finestral de la nau."), context.tr("El meu reflex ha parpellejat uns segons més tard.")]

func _ready() -> void:
	super._ready()
	globe.hide()
	lines = captions(self, bound_id, dream, memory)
	if dream and memory == 2:
		var person := IDS.find(bound_id)
		reflection = TextureRect.new()
		reflection.texture = PORTRAITS
		reflection.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		reflection.mouse_filter = MOUSE_FILTER_IGNORE
		reflection.show_behind_parent = true
		var glass := ShaderMaterial.new()
		glass.shader = preload("res://shaders/dream_reflection.gdshader")
		glass.set_shader_parameter("tile",portrait_region(person).position)
		glass.set_shader_parameter("eye_a",EYES[person][0])
		glass.set_shader_parameter("eye_b",EYES[person][1])
		reflection.material = glass
		add_child(reflection)

func _draw_reflection(view: Transform2D) -> void:
	var ease := smoothstep(0.0,7.8,elapsed)
	var extent := 325.0 + 92.0 * ease
	var eyes := (Vector2(EYES[IDS.find(bound_id)][0].x,EYES[IDS.find(bound_id)][0].y) + Vector2(EYES[IDS.find(bound_id)][1].x,EYES[IDS.find(bound_id)][1].y))*0.5
	var focus := Vector2(640 + 16*sin(elapsed*0.68),232 + 3*sin(elapsed*1.6))
	reflection.position = view * (focus - eyes * extent/512.0)
	reflection.size = Vector2.ONE * extent * view.x.x
	var glass := reflection.material as ShaderMaterial
	glass.set_shader_parameter("clock",elapsed)
	var shut := smoothstep(5.1,5.43,elapsed) - smoothstep(6.34,6.65,elapsed)
	glass.set_shader_parameter("shut",shut)
	for star in stars:
		var distance := (star-focus).length()
		draw_circle(star + Vector2(0,elapsed*2),1.2,Color(AQUA,0.6*smoothstep(155,300,distance)))
	_bloom(focus,Vector2(390,172),Color(0.17,0.65,0.83,0.08+0.07*shut))

func _draw_blink(frame: Rect2) -> void:
	# The viewer blinks first. Only the image in the glass blinks later.
	var shut := smoothstep(2.42,2.58,elapsed) - smoothstep(2.69,2.94,elapsed)
	if shut <= 0.0: return
	for side in [-1,1]:
		var lid := PackedVector2Array()
		for i in 41:
			var x := i / 40.0
			var gap := 330.0 * (1.0-shut) * (1.0-0.44*pow(x*2.0-1.0,2)) - 2
			lid.append(Vector2(x*frame.size.x,frame.get_center().y+side*gap))
		var edge := frame.get_center().y + float(side)*340.0
		lid.append(Vector2(frame.end.x,edge))
		lid.append(Vector2(0,edge))
		draw_colored_polygon(lid,INK)
	draw_rect(frame,Color(INK,shut*0.64))

func _process(delta: float) -> void:
	var actor := IDS.find(bound_id)
	if actor>=0 and memory>=0:
		var split := 5.16 if reflection != null else 4.0
		if dream:
			dub.play(self,Dub.dream(actor,memory,int(elapsed>=split)))
			if dub.active() and elapsed+delta>=(split if elapsed<split else 9.0): return
		elif elapsed>=5 and elapsed<9:
			dub.play(self,Dub.key(Dub.CREW[actor],"trasllat",memory))
			if dub.active() and elapsed+delta>=9: return
	elapsed += delta
	if elapsed >= (9.0 if dream else 14.0):
		_finish()
	else:
		queue_redraw()

func _draw_transfer_ground(frame: Rect2) -> void:
	# El pla de cabina acaba amb el mateix enquadrament que el descens.
	var approach := 1.0 - smoothstep(5.0,9.0,elapsed) if elapsed >= 5 else 0.0
	var zoom := maxf(frame.size.x / size.x, frame.size.y / size.y) * (1.0 + 0.36 * approach)
	var offset := frame.get_center() - size * zoom * 0.5 + Vector2(206 * approach,0)
	draw_set_transform_matrix(_view() * Transform2D(0,Vector2.ONE*zoom,0,offset))
	ground.draw_ground(self, size, surface_hatch, surface_scale, surface_seeds.x if elapsed < 5 else surface_seeds.y)
	draw_set_transform_matrix(_view())

func _draw() -> void:
	var view := _view()
	if reflection == null:
		draw_rect(Rect2(Vector2.ZERO,size),INK)
	draw_set_transform_matrix(view)
	var frame := Rect2(0,90,1280,490)
	var caption: String
	if dream:
		var pulse := 0.5 - 0.5*cos(elapsed*3)
		var geologist := memory == 0 and bound_id == IDS[1]
		if reflection != null:
			_draw_reflection(view)
		elif geologist:
			_draw_geologist_dream()
		else:
			for star in stars:
				draw_circle(star + Vector2(0,elapsed*2),1.5,AQUA)
			for i in 12:
				draw_circle(Vector2(640,209),12+i*7,Color(0.35,0.93,1,0.07*pulse))
		_draw_cockpit(memory == 1 and elapsed > 4)
		if reflection != null:
			draw_rect(frame,Color(0.01,0.06,0.17,0.18))
			_draw_blink(frame)
		else:
			draw_rect(frame,Color(0.01,0.06,0.17,0.23 if geologist else 0.4+0.12*pulse))
		caption = lines[0 if elapsed < (5.16 if reflection != null else 4.0) else 1]
	else:
		var stage := 0 if elapsed < 2 else 1 if elapsed < 5 else 2 if elapsed < 9 else 3 if elapsed < 12 else 4
		caption = tr(STAGES[stage])
		_draw_transfer_ground(frame)
		if stage == 2:
			var t := (elapsed-5)/4
			if memory >= 0 or t >= 0.5:
				_draw_cockpit(memory >= 0 and t > 0.15 and t < 0.85)
				if memory >= 0: caption = lines[0]
			else:
				_fly(Angle.SIDE,Vector2(290+1300*t,310+24*sin(t*TAU)),420,0.05*cos(t*TAU))
		else:
			var arrival := stage >= 3
			ground._draw_ground_contact(self,Vector2(857,464),285,1.0)
			draw_texture_rect_region(ART.BASE_ATLAS,Rect2(715,140,285,340),ART.MODULE_ENTRIES[0].source)
			var lift := 1.0-smoothstep(9,12,elapsed) if arrival else smoothstep(2,5,elapsed)
			ground._draw_ground_tint(self,Vector2(430,448),Vector2(210,66)*(1.0-0.4*lift),Color(Color("220f1c"),0.7*(1.0-lift)))
			_ship(Vector2(430,350-480*lift),415-90*lift)
	var duration := 9.0 if dream else 14.0
	draw_rect(frame,Color(INK,1.0-smoothstep(0,0.6,minf(elapsed,duration-elapsed))))
	var pad := view.origin/view.x.x
	for x in [-pad.x,1280.0]:
		draw_rect(Rect2(x,-pad.y,pad.x,720+2*pad.y),INK)
	draw_rect(Rect2(0,-pad.y,1280,90+pad.y),INK)
	draw_rect(Rect2(0,580,1280,140+pad.y),INK)
	_text("Somni" if dream else "Trasllat de la base",Vector2(250,60),25,AQUA,450,true)
	_text(crew_name(bound_id) if dream else sector,Vector2(738,60),23,Color.WHITE,484)
	draw_rect(SKIP, Color("173343"))
	_text("ESC  ·  "+tr("Salta"),SKIP.get_center()+Vector2(0,8),22,Color.WHITE,192)
	_text(caption,Vector2(640,652),31,Color("fff0da"),1190)
	draw_rect(Rect2(40,690,1200,4),Color("214152"))
	draw_rect(Rect2(40,690,elapsed*1200/duration,4),AQUA)
