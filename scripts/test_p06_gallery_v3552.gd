extends Node2D
# V35.52: two calibrated rooms, one continuous procedural gallery.
const ENDPOINT = preload("res://scripts/p06_gallery_endpoint_v3552.gd")
const CALIBRATION = preload("res://scripts/p06_calibration_v3550.gd")
const PATH = "res://assets/biomes/oxidized/rooms/p06_tall_v3523/"
const SIZE = Vector2(1536,1024)
const STEPS = 64
var world: Node2D
var overlay: Node2D
var room_a
var room_b
var floor_tex: Texture2D
var wall_tex: Texture2D
var rim_tex: Texture2D
var info: Label
var route_mode: int = 0
var width_px: float = 170.0
var height_px: float = 180.0
var walls_visible: bool = true
var contours_visible: bool = false
var debug_portals: bool = false
var ready_ok: bool = false
var centerline := PackedVector2Array()
var lengths := PackedFloat32Array()
# Each contour contains a left and right open rail. No end caps.
var ib_far := PackedVector2Array()
var ib_near := PackedVector2Array()
var ob_far := PackedVector2Array()
var ob_near := PackedVector2Array()
var it_far := PackedVector2Array()
var it_near := PackedVector2Array()
var ot_far := PackedVector2Array()
var ot_near := PackedVector2Array()

func _ready() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	info = Label.new()
	ui.add_child(info)
	info.position = Vector2(16,12)
	info.add_theme_font_size_override("font_size",19)
	var buttons := HBoxContainer.new()
	ui.add_child(buttons)
	buttons.position = Vector2(16,72)
	buttons.add_theme_constant_override("separation",8)
	_button(buttons,"Recta",_select_route.bind(0))
	_button(buttons,"Diagonal",_select_route.bind(1))
	_button(buttons,"Corba",_select_route.bind(2))
	_button(buttons,"Parets ON/OFF",_toggle_walls)
	_button(buttons,"Contorns ON/OFF",_toggle_contours)
	_button(buttons,"Boques ON/OFF (diag.)",_toggle_debug)
	_button(buttons,"Reiniciar",_reset)
	var tex := load(PATH+"P06.png") as Texture2D
	var mask_tex := load(PATH+"P06_floor_mask.png") as Texture2D
	if tex == null or mask_tex == null:
		info.text = "Falten els recursos P06 del paquet."
		return
	if ResourceLoader.exists("res://assets/biomes/oxidized/textures/terra_01.png"):
		floor_tex = load("res://assets/biomes/oxidized/textures/terra_01.png") as Texture2D
	var image := tex.get_image()
	if floor_tex == null:
		floor_tex = ImageTexture.create_from_image(image.get_region(Rect2i(610,620,300,200)))
	# Reuse actual room rock pixels, not a new artwork file.
	wall_tex = _mirrored_rock(image,Rect2i(530,165,420,310))
	rim_tex = _mirrored_rock(image,Rect2i(650,210,210,200))
	var calibrated: Array[PackedVector2Array] = [CALIBRATION.inner_base(),CALIBRATION.outer_base(),CALIBRATION.inner_top(),CALIBRATION.outer_top()]
	var profile: ImageTexture = CALIBRATION.make_surface_map(calibrated[0],calibrated[1],calibrated[2],calibrated[3])
	world = Node2D.new()
	world.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	add_child(world)
	world.draw.connect(_draw_gallery)
	room_a = ENDPOINT.new()
	room_b = ENDPOINT.new()
	world.add_child(room_a)
	world.add_child(room_b)
	room_a.setup(tex,mask_tex,floor_tex,profile,calibrated)
	room_b.setup(tex,mask_tex,floor_tex,profile,calibrated)
	overlay = Node2D.new()
	overlay.z_index = 10
	world.add_child(overlay)
	overlay.draw.connect(_draw_contours)
	ready_ok = true
	get_viewport().size_changed.connect(_layout)
	_rebuild()

# Mirror the original rock crop in memory so adjacent repeats share edges.
func _mirrored_rock(source: Image, region: Rect2i) -> ImageTexture:
	var tile: Image = source.get_region(region)
	tile.convert(Image.FORMAT_RGBA8)
	var mirrored: Image = tile.duplicate() as Image
	mirrored.flip_x()
	var result: Image = Image.create(region.size.x*2,region.size.y,false,Image.FORMAT_RGBA8)
	result.blit_rect(tile,Rect2i(Vector2i.ZERO,region.size),Vector2i.ZERO)
	result.blit_rect(mirrored,Rect2i(Vector2i.ZERO,region.size),Vector2i(region.size.x,0))
	return ImageTexture.create_from_image(result)

func _button(parent: HBoxContainer, caption: String, action: Callable) -> void:
	var btn := Button.new()
	btn.text = caption
	btn.focus_mode = Control.FOCUS_NONE
	parent.add_child(btn)
	btn.pressed.connect(action)

func _select_route(mode: int) -> void:
	route_mode = mode
	_rebuild()

func _toggle_walls() -> void:
	walls_visible = not walls_visible
	world.queue_redraw()

func _toggle_contours() -> void:
	contours_visible = not contours_visible
	overlay.queue_redraw()

func _toggle_debug() -> void:
	debug_portals = not debug_portals
	_rebuild()

func _reset() -> void:
	route_mode = 0
	width_px = 170.0
	height_px = 180.0
	walls_visible = true
	contours_visible = false
	debug_portals = false
	_rebuild()

func _unhandled_key_input(event: InputEvent) -> void:
	if not ready_ok or not event is InputEventKey or not event.pressed:
		return
	match event.keycode:
		KEY_Q: width_px = maxf(90.0,width_px-10.0)
		KEY_E: width_px = minf(280.0,width_px+10.0)
		KEY_UP: height_px = minf(260.0,height_px+10.0)
		KEY_DOWN: height_px = maxf(80.0,height_px-10.0)
		KEY_1: route_mode = 0
		KEY_2: route_mode = 1
		KEY_3: route_mode = 2
		_: return
	_rebuild()

func _rebuild() -> void:
	if not ready_ok:
		return
	# Offsets are multiples of 300: shared repeating floor UVs match both mouths.
	room_a.position = Vector2.ZERO
	room_b.position = Vector2(2100.0,600.0 if route_mode == 1 else 0.0)
	var d: Vector2 = room_b.position.normalized()
	var angle: float = rad_to_deg(d.angle())
	room_a.configure(angle,width_px,height_px,debug_portals)
	room_b.configure(angle+180.0,width_px,height_px,debug_portals)
	var a: Vector2 = room_a.position+room_a.threshold-d*100.0
	var b: Vector2 = room_b.position+room_b.threshold+d*100.0
	var n := Vector2(-d.y,d.x)
	var bend: float = 185.0 if route_mode == 2 else 0.0
	centerline.clear()
	lengths.clear()
	ib_far.clear()
	ib_near.clear()
	ob_far.clear()
	ob_near.clear()
	it_far.clear()
	it_near.clear()
	ot_far.clear()
	ot_near.clear()
	for i in range(STEPS+1):
		var t: float = float(i)/float(STEPS)
		var envelope: float = pow(sin(PI*t),2.0)
		var p: Vector2 = a.lerp(b,t)+n*bend*envelope
		var derivative: Vector2 = (b-a)+n*bend*PI*sin(2.0*PI*t)
		var tangent: Vector2 = derivative.normalized()
		var normal := Vector2(-tangent.y,tangent.x)
		var distance: float = 0.0
		if i > 0:
			distance = lengths[i-1]+p.distance_to(centerline[i-1])
		centerline.append(p)
		lengths.append(distance)
		# Keep the mouth cross-section exact; organic variation only along the passage.
		var w: float = width_px*0.5*(1.0+envelope*(0.30+0.12*sin(t*16.0)+0.06*cos(t*37.0)))
		var wall: float = 58.0+envelope*(12.0*sin(t*19.0)+8.0*cos(t*47.0)+5.0*sin(t*83.0))
		var far_h: float = height_px*(1.12+envelope*(0.13*sin(t*23.0)+0.05*cos(t*57.0)))
		var near_h: float = height_px*(0.40+envelope*(0.08*cos(t*27.0)+0.04*sin(t*69.0)))
		ib_far.append(p-normal*w)
		ib_near.append(p+normal*w)
		ob_far.append(p-normal*(w+wall))
		ob_near.append(p+normal*(w+wall))
		it_far.append(p-normal*(w+8.0)-Vector2(0,far_h))
		it_near.append(p+normal*(w+8.0)-Vector2(0,near_h))
		ot_far.append(p-normal*(w+wall)-Vector2(0,far_h-18.0-envelope*8.0*sin(t*51.0)))
		ot_near.append(p+normal*(w+wall)-Vector2(0,near_h-13.0-envelope*6.0*cos(t*49.0)))
	info.text = "V35.52 | 2 sales P06 | %s | amplada %.0f | alcada %.0f\nQ/E: amplada | Amunt/avall: alcada | 1/2/3: recorregut" % [["Recta","Diagonal","Corba"][route_mode],width_px,height_px]
	_layout()
	world.queue_redraw()
	overlay.queue_redraw()

func _layout() -> void:
	if not ready_ok:
		return
	var extents: Vector2 = room_b.position+SIZE
	var viewport: Vector2 = get_viewport_rect().size
	var factor: float = maxf(0.05,minf((viewport.x-50.0)/extents.x,(viewport.y-155.0)/extents.y))
	world.scale = Vector2.ONE*factor
	world.position = Vector2((viewport.x-extents.x*factor)*0.5,120.0+(viewport.y-140.0-extents.y*factor)*0.5)

func _draw_gallery() -> void:
	if not ready_ok or centerline.size() < 2:
		return
	# Same cutaway principle as the room: high far wall, low foreground rim.
	# Both ends are open and are masked by the calibrated room sprites.
	if walls_visible:
		_wall_strip(ob_far,ot_far,Color(0.42,0.35,0.30))
		_wall_strip(ib_far,it_far,Color(0.86,0.74,0.65))
		_wall_strip(it_far,ot_far,Color(1.0,0.92,0.83),true)
		_draw_stalactites()
	_floor_strip()
	if walls_visible:
		_wall_strip(ib_near,it_near,Color(0.75,0.62,0.53))
		_wall_strip(ob_near,ot_near,Color(0.60,0.48,0.40))
		_wall_strip(it_near,ot_near,Color(1.0,0.90,0.79),true)

func _floor_strip() -> void:
	for i in range(STEPS):
		var pts := PackedVector2Array([ib_far[i],ib_far[i+1],ib_near[i+1],ib_near[i]])
		var uv := PackedVector2Array()
		for p in pts:
			uv.append(p/300.0)
		world.draw_polygon(pts,PackedColorArray([Color(0.77,0.68,0.62)]),uv,floor_tex)

func _wall_strip(low: PackedVector2Array, high: PackedVector2Array, tint: Color, rim: bool = false) -> void:
	for i in range(STEPS):
		var pts := PackedVector2Array([low[i],low[i+1],high[i+1],high[i]])
		var u0: float = lengths[i]/(420.0 if rim else 840.0)
		var u1: float = lengths[i+1]/(420.0 if rim else 840.0)
		var uv := PackedVector2Array([Vector2(u0,0.98),Vector2(u1,0.98),Vector2(u1,0.02),Vector2(u0,0.02)])
		world.draw_polygon(pts,PackedColorArray([tint]),uv,rim_tex if rim else wall_tex)

func _draw_stalactites() -> void:
	for i in range(7,STEPS-6,5):
		var top: Vector2 = it_far[i]
		var direction: Vector2 = (it_far[i+1]-it_far[i-1]).normalized()
		var span: float = 9.0+7.0*absf(sin(float(i)*2.1))
		var drop: float = height_px*(0.16+0.19*absf(cos(float(i)*1.7)))
		var pts := PackedVector2Array([top-direction*span,top+direction*span,top+Vector2(3.0,drop)])
		var uv := PackedVector2Array([Vector2(0.18,0.13),Vector2(0.23,0.13),Vector2(0.21,0.43)])
		world.draw_polygon(pts,PackedColorArray([Color(0.94,0.82,0.72),Color(0.55,0.43,0.35),Color(0.68,0.50,0.37)]),uv,wall_tex)

func _draw_contours() -> void:
	if not contours_visible or centerline.size() < 2:
		return
	var colors: Array[Color] = [Color.CYAN,Color.ORANGE,Color(0.76,0.55,0.97),Color(0.35,0.9,0.4)]
	var rails: Array[PackedVector2Array] = [ib_far,ib_near,ob_far,ob_near,it_far,it_near,ot_far,ot_near]
	for i in range(rails.size()):
		overlay.draw_polyline(rails[i],colors[floori(float(i)/2.0)],3.0,true)
	for endpoint in [room_a,room_b]:
		for i in range(4):
			var poly := PackedVector2Array()
			for p in endpoint.contours[i]:
				poly.append(p+endpoint.position)
			poly.append(poly[0])
			overlay.draw_polyline(poly,colors[i],3.0,true)
