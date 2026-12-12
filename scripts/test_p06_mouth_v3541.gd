extends Node2D

const ROOM_PATH = "res://assets/biomes/oxidized/rooms/p06_tall_v3523/"
const ANCHOR = Vector2(768,710)
const ROOM_SIZE = Vector2(1536,1024)
const SHADER = preload("res://scripts/test_p06_mouth_v3541.gdshader")
var diagnostic: Node2D
var room_image: Image
var room: Sprite2D
var backing: Sprite2D
var backing_material: ShaderMaterial
var lateral: bool = false
var exterior: Vector2 = ANCHOR
var wall_thickness: float = 85.0
var outer_a: Vector2
var outer_b: Vector2
var edge_a: float = 0.0
var edge_b: float = 0.0
var mask: Image
var wall_profile: ImageTexture
var floor_tex: Texture2D
var material_cut: ShaderMaterial
var info: Label
var direction_buttons: HBoxContainer
var angle: float = -90.0
var width_px: float = 170.0
var height_px: float = 180.0
var enabled: bool = true
var debug_mask: bool = false
var threshold: Vector2 = ANCHOR
var direction: Vector2 = Vector2.UP
var tangent: Vector2 = Vector2.RIGHT
var cutaway: bool = false
var origin: Vector2
var zoom_factor: float = 0.6

func _ready() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var tex = load(ROOM_PATH + "P06.png") as Texture2D
	var mask_tex = load(ROOM_PATH + "P06_floor_mask.png") as Texture2D
	floor_tex = load("res://assets/biomes/oxidized/textures/terra_01.png") as Texture2D
	info = Label.new()
	var ui = CanvasLayer.new()
	add_child(ui)
	ui.add_child(info)
	info.position = Vector2(20,12)
	info.add_theme_font_size_override("font_size",20)
	direction_buttons = HBoxContainer.new()
	ui.add_child(direction_buttons)
	direction_buttons.position = Vector2(20, 86)
	direction_buttons.add_theme_constant_override("separation", 12)
	_add_direction_button("Superior", -90.0)
	_add_direction_button("Esquerra", 180.0)
	_add_direction_button("Dreta", 0.0)
	_add_direction_button("Frontal", 90.0)
	if tex == null or mask_tex == null:
		info.text = "Falten P06.png o P06_floor_mask.png al cataleg p06_tall_v3523"
		return
	mask = mask_tex.get_image()
	room_image = tex.get_image()
	wall_profile = _make_wall_profile()
	room = Sprite2D.new()
	room.texture = tex
	room.centered = false
	material_cut = ShaderMaterial.new()
	material_cut.shader = SHADER
	room.material = material_cut
	backing = Sprite2D.new()
	backing.texture = tex
	backing.centered = false
	backing_material = ShaderMaterial.new()
	backing_material.shader = SHADER
	backing.material = backing_material
	backing_material.set_shader_parameter("backing_pass",true)
	backing_material.set_shader_parameter("gallery_tex",floor_tex)
	add_child(backing)
	add_child(room)
	diagnostic = Node2D.new()
	diagnostic.z_index = 10
	add_child(diagnostic)
	diagnostic.draw.connect(_draw_diagnostic)
	var debug_button := Button.new()
	debug_button.text = "Diagnostic ON/OFF"
	direction_buttons.add_child(debug_button)
	debug_button.pressed.connect(_toggle_diagnostic)
	debug_mask = false
	material_cut.set_shader_parameter("floor_mask",mask_tex)
	backing_material.set_shader_parameter("floor_mask",mask_tex)
	material_cut.set_shader_parameter("wall_profile",wall_profile)
	backing_material.set_shader_parameter("wall_profile",wall_profile)
	get_viewport().size_changed.connect(_refresh)
	_refresh()


# Build an auxiliary ground-plane shell from the existing floor mask.
# These are geometry data generated at runtime, not a new artwork asset.
func _make_wall_profile() -> ImageTexture:
	var w: int = mask.get_width()
	var h: int = mask.get_height()
	var low := PackedFloat32Array()
	var high := PackedFloat32Array()
	low.resize(w)
	high.resize(w)
	low.fill(float(h))
	high.fill(0.0)
	for x in range(w):
		for y in range(h):
			if mask.get_pixel(x,y).a >= 0.5:
				low[x] = minf(low[x],float(y))
				high[x] = maxf(high[x],float(y))
	var profile := Image.create(w,1,false,Image.FORMAT_RGBA8)
	for x in range(w):
		var outside_low: float = float(h)
		var outside_high: float = 0.0
		for dx in range(-150,151):
			var sx: int = x+dx
			if sx<0 or sx>=w or low[sx]>=float(h):
				continue
			var offset: float = 76.0*sqrt(maxf(0.0,1.0-pow(float(dx)/150.0,2.0)))
			outside_low = minf(outside_low,low[sx]-offset)
			outside_high = maxf(outside_high,high[sx]+offset+40.0)
		profile.set_pixel(x,0,Color(low[x]/float(h),high[x]/float(h),clampf(outside_low/float(h),0.0,1.0),clampf(outside_high/float(h),0.0,1.0)))
	return ImageTexture.create_from_image(profile)

func _add_direction_button(caption: String, degrees: float) -> void:
	var btn := Button.new()
	btn.text = caption
	btn.custom_minimum_size = Vector2(130, 42)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 19)
	direction_buttons.add_child(btn)
	btn.pressed.connect(_select_direction.bind(degrees))

func _select_direction(degrees: float) -> void:
	angle = degrees
	_refresh()

func _floor_edge(offset: Vector2) -> Vector2:
	var start: Vector2 = ANCHOR+offset
	var last: Vector2 = start
	for distance in range(1,1000):
		var p: Vector2 = start+direction*float(distance)
		var px: Vector2i = Vector2i(p)
		if px.x<0 or px.y<0 or px.x>=mask.get_width() or px.y>=mask.get_height():
			break
		if mask.get_pixelv(px).a<0.5:
			break
		last = p
	return last

func _outer_edge(start: Vector2) -> Vector2:
	var last: Vector2 = start
	for distance in range(1,650):
		var p: Vector2 = start+direction*float(distance)
		var px: Vector2i = Vector2i(p)
		if px.x<0 or px.y<0 or px.x>=room_image.get_width() or px.y>=room_image.get_height():
			break
		if room_image.get_pixelv(px).a<0.5:
			return p
		last = p
	return last

func _refresh() -> void:
	if room == null:
		return
	var viewport_size: Vector2 = get_viewport_rect().size
	zoom_factor = minf((viewport_size.x-140.0)/ROOM_SIZE.x,(viewport_size.y-150.0)/ROOM_SIZE.y)*0.82
	origin = (viewport_size-ROOM_SIZE*zoom_factor)*0.5 + Vector2(0,35)
	room.position = origin
	room.scale = Vector2.ONE*zoom_factor
	backing.position = origin
	backing.scale = room.scale
	direction = Vector2.RIGHT.rotated(deg_to_rad(angle))
	tangent = Vector2(-direction.y,direction.x)
	threshold = ANCHOR
	for distance in range(1,1000):
		var p: Vector2 = ANCHOR+direction*float(distance)
		var px: Vector2i = Vector2i(p)
		if px.x<0 or px.y<0 or px.x>=mask.get_width() or px.y>=mask.get_height():
			break
		if mask.get_pixelv(px).a<0.5:
			break
		threshold = p
	# Low foreground rim: open cutaway, rather than a false arch seen from inside.
	cutaway = direction.y > 0.15
	# Only lateral sectors change. The rear arch and front cutaway remain V35.18.
	lateral = absf(direction.y) <= 0.20 and not cutaway
	# Estimated ground-plane wall thickness, not the upper sprite silhouette.
	wall_thickness = lerpf(72.0,110.0,absf(direction.y))
	if lateral:
		# For lateral connections the silhouette along the ground ray is a
		# better bound than a constant thickness. Rear walls retain the estimate.
		var last_solid: float = 0.0
		for distance in range(1, 650):
			var sample: Vector2i = Vector2i(threshold + direction * float(distance))
			if sample.x < 0 or sample.y < 0 or sample.x >= room_image.get_width() or sample.y >= room_image.get_height():
				break
			if room_image.get_pixelv(sample).a < 0.5:
				break
			last_solid = float(distance)
		wall_thickness = maxf(wall_thickness, last_solid + 3.0)
	exterior = threshold + direction * wall_thickness
	edge_a = (_floor_edge(-tangent*width_px*0.5)-threshold).dot(direction)
	edge_b = (_floor_edge(tangent*width_px*0.5)-threshold).dot(direction)
	var left_ground: Vector2 = _floor_edge(-tangent*width_px*0.5)
	var right_ground: Vector2 = _floor_edge(tangent*width_px*0.5)
	outer_a = _outer_edge(left_ground) if cutaway or absf(direction.y) < 0.65 else left_ground+direction*wall_thickness
	outer_b = _outer_edge(right_ground) if cutaway or absf(direction.y) < 0.65 else right_ground+direction*wall_thickness
	for mat in [material_cut,backing_material]:
		mat.set_shader_parameter("outer_a",outer_a-threshold)
		mat.set_shader_parameter("outer_b",outer_b-threshold)
		mat.set_shader_parameter("wall_thickness",wall_thickness)
		mat.set_shader_parameter("gallery_tex",floor_tex)
		mat.set_shader_parameter("cutaway",cutaway)
		mat.set_shader_parameter("ground_a",left_ground-threshold)
		mat.set_shader_parameter("ground_b",right_ground-threshold)
		mat.set_shader_parameter("lateral",lateral)
		mat.set_shader_parameter("edge_a",edge_a)
		mat.set_shader_parameter("edge_b",edge_b)
		mat.set_shader_parameter("threshold",threshold)
		mat.set_shader_parameter("direction",direction)
		mat.set_shader_parameter("tangent",tangent)
		mat.set_shader_parameter("half_width",width_px*0.5)
		mat.set_shader_parameter("opening_height",height_px)
		mat.set_shader_parameter("enabled",enabled)
		mat.set_shader_parameter("debug_mask",debug_mask)
	backing.visible = enabled and not debug_mask
	material_cut.set_shader_parameter("threshold",threshold)
	material_cut.set_shader_parameter("direction",direction)
	material_cut.set_shader_parameter("tangent",tangent)
	material_cut.set_shader_parameter("half_width",width_px*0.5)
	material_cut.set_shader_parameter("opening_height",height_px)
	material_cut.set_shader_parameter("cutaway",cutaway)
	material_cut.set_shader_parameter("enabled",enabled)
	material_cut.set_shader_parameter("debug_mask",debug_mask)
	info.text = "V35.41 | P06 aillada | angle %.0f | amplada %.0f | alcada %.0f | %s\nFletxes esquerra/dreta: angle (5 graus) | amunt/avall: alcada | Q/E: amplada\nK: perforacio ON/OFF | D: diagnostic (cian/vermell) | R: reiniciar | Selecciona la boca amb els botons" % [fposmod(angle,360.0),width_px,height_px,"arc posterior" if direction.y <= -0.65 else "volum auxiliar 2.5D"]
	queue_redraw()
	diagnostic.queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed:
		return
	match event.keycode:
		KEY_1: angle = -90.0
		KEY_2: angle = 180.0
		KEY_3: angle = 0.0
		KEY_4: angle = 90.0
		KEY_LEFT: angle -= 5.0
		KEY_RIGHT: angle += 5.0
		KEY_UP: height_px = minf(height_px+10.0,260.0)
		KEY_DOWN: height_px = maxf(height_px-10.0,40.0)
		KEY_Q: width_px = maxf(width_px-10.0,50.0)
		KEY_E: width_px = minf(width_px+10.0,280.0)
		KEY_K: enabled = not enabled
		KEY_D: debug_mask = not debug_mask
		KEY_R:
			angle = -90.0
			width_px = 170.0
			height_px = 180.0
			enabled = true
			debug_mask = false
		_: return
	_refresh()

func _draw() -> void:
	if room == null:
		return
	# The gallery is on the parent canvas, BEFORE the room sprite child.
	var a: Vector2 = threshold + direction * (minf(edge_a,edge_b)-100.0)
	var b: Vector2 = threshold+direction*1450.0
	var side: Vector2 = tangent*width_px*0.5
	var pts = PackedVector2Array([a-side,b-side,b+side,a+side])
	var projected = PackedVector2Array()
	var uv = PackedVector2Array()
	for p in pts:
		projected.append(origin+p*zoom_factor)
		uv.append(p/300.0)
	if floor_tex != null:
		draw_polygon(projected,PackedColorArray([Color(0.77,0.68,0.62)]),uv,floor_tex)
	else:
		draw_colored_polygon(projected,Color(0.45,0.22,0.12))

func _toggle_diagnostic() -> void:
	debug_mask = not debug_mask
	_refresh()

func _screen(p: Vector2) -> Vector2:
	return origin+p*zoom_factor

func _draw_portal_arc(a: Vector2, b: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	points.append(_screen(a))
	for i in range(33):
		var u: float = float(i)/32.0
		var x: float = 2.0*u-1.0
		var h: float = height_px*(0.5+0.5*sqrt(maxf(0.0,1.0-x*x)))
		points.append(_screen(a.lerp(b,u)-Vector2(0.0,h)))
	points.append(_screen(b))
	diagnostic.draw_polyline(points,color,2.0,true)

func _draw_diagnostic() -> void:
	if not debug_mask or room_image == null:
		return
	var green := Color(0.2,1.0,0.42)
	var cyan := Color(0.1,0.9,1.0)
	var amber := Color(1.0,0.65,0.1)
	diagnostic.draw_line(_screen(ANCHOR),_screen(threshold+direction*600.0),green,2.0,true)
	var left := _floor_edge(-tangent*width_px*0.5)
	var right := _floor_edge(tangent*width_px*0.5)
	diagnostic.draw_line(_screen(left),_screen(right),cyan,2.0,true)
	if direction.y <= -0.65:
		_draw_portal_arc(left,right,cyan)
	diagnostic.draw_line(_screen(outer_a),_screen(outer_b),amber,2.0,true)
	diagnostic.draw_circle(_screen(threshold),6.0,cyan)
	diagnostic.draw_circle(_screen((outer_a+outer_b)*0.5),6.0,amber)
	diagnostic.draw_line(_screen(left),_screen(outer_a),amber,1.0,true)
	diagnostic.draw_line(_screen(right),_screen(outer_b),amber,1.0,true)
	var font := ThemeDB.fallback_font
	diagnostic.draw_string(font,_screen(threshold)+Vector2(10,22),"INTERIOR",HORIZONTAL_ALIGNMENT_LEFT,-1,16,cyan)
	diagnostic.draw_string(font,_screen((outer_a+outer_b)*0.5)+Vector2(10,-10),"EXTERIOR (base estimada)",HORIZONTAL_ALIGNMENT_LEFT,-1,16,amber)
