extends Node2D

const ROOM_PATH = "res://assets/biomes/oxidized/rooms/p06_tall_v3523/"
const ANCHOR = Vector2(768,710)
const ROOM_SIZE = Vector2(1536,1024)
const CALIBRATION = preload("res://scripts/p06_calibration_v3542.gd")
const SHADER = preload("res://scripts/test_p06_mouth_v3542.gdshader")
var diagnostic: Node2D
var room_image: Image
var room: Sprite2D
var backing: Sprite2D
var backing_material: ShaderMaterial
var lateral: bool = false
var exterior: Vector2 = ANCHOR
var wall_thickness: float = 85.0
var last_ground_a: Vector2
var last_ground_b: Vector2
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
var show_contours: bool = false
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
	wall_profile = CALIBRATION.make_surface_map()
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
	var calibration_button := Button.new()
	calibration_button.text = "Contorns ON/OFF"
	calibration_button.focus_mode = Control.FOCUS_NONE
	direction_buttons.add_child(calibration_button)
	calibration_button.pressed.connect(_toggle_contours)
	debug_mask = false
	material_cut.set_shader_parameter("floor_mask",mask_tex)
	backing_material.set_shader_parameter("floor_mask",mask_tex)
	material_cut.set_shader_parameter("surface_map",wall_profile)
	backing_material.set_shader_parameter("surface_map",wall_profile)
	get_viewport().size_changed.connect(_refresh)
	_refresh()


# Intersection with calibrated closed ground contour, along the gallery ray.
func _calibrated_edge(start: Vector2, contour: PackedVector2Array) -> Vector2:
	var best: float = 100000.0
	for i in range(contour.size()):
		var a: Vector2 = contour[i]
		var b: Vector2 = contour[(i+1)%contour.size()]
		var e: Vector2 = b-a
		var den: float = direction.cross(e)
		if absf(den)<0.0001:
			continue
		var t: float = (a-start).cross(e)/den
		var u: float = (a-start).cross(direction)/den
		if t>=0.0 and u>=0.0 and u<=1.0:
			best=minf(best,t)
	return start+direction*best if best<100000.0 else start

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
	var blend: float = smoothstep(-0.65,-0.35,direction.y)
	if blend>0.0:
		var ib := CALIBRATION.inner_base()
		var ob := CALIBRATION.outer_base()
		var ca: Vector2 = _calibrated_edge(ANCHOR-tangent*width_px*0.5,ib)
		var cb: Vector2 = _calibrated_edge(ANCHOR+tangent*width_px*0.5,ib)
		var ce: Vector2 = _calibrated_edge(ANCHOR,ib)
		left_ground=left_ground.lerp(ca,blend)
		right_ground=right_ground.lerp(cb,blend)
		threshold=threshold.lerp(ce,blend)
		outer_a=outer_a.lerp(_calibrated_edge(ANCHOR-tangent*width_px*0.5,ob),blend)
		outer_b=outer_b.lerp(_calibrated_edge(ANCHOR+tangent*width_px*0.5,ob),blend)
		edge_a=(left_ground-threshold).dot(direction)
		edge_b=(right_ground-threshold).dot(direction)
		exterior=(outer_a+outer_b)*0.5
	last_ground_a=left_ground
	last_ground_b=right_ground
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
	info.text = "V35.42 | P06 aillada | angle %.0f | amplada %.0f | alcada %.0f | %s\nFletxes esquerra/dreta: angle (5 graus) | amunt/avall: alcada | Q/E: amplada\nK: perforacio ON/OFF | D: diagnostic (cian/vermell) | R: reiniciar | Selecciona la boca amb els botons" % [fposmod(angle,360.0),width_px,height_px,"arc posterior" if direction.y <= -0.65 else "geometria calibrada"]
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

func _toggle_contours() -> void:
	show_contours = not show_contours
	diagnostic.queue_redraw()

func _draw_contour(points: PackedVector2Array,color: Color) -> void:
	var screen_points := PackedVector2Array()
	for p in points:
		screen_points.append(_screen(p))
	screen_points.append(screen_points[0])
	diagnostic.draw_polyline(screen_points,color,2.0,true)

func _draw_diagnostic() -> void:
	if room_image == null:
		return
	if show_contours:
		_draw_contour(CALIBRATION.inner_base(),Color(0.1,0.9,1.0))
		_draw_contour(CALIBRATION.outer_base(),Color(1.0,0.65,0.1))
		_draw_contour(CALIBRATION.inner_top(),Color(0.76,0.55,0.97))
		_draw_contour(CALIBRATION.outer_top(),Color(0.35,0.9,0.4))
	if not debug_mask:
		return
	var green := Color(0.2,1.0,0.42)
	var cyan := Color(0.1,0.9,1.0)
	var amber := Color(1.0,0.65,0.1)
	diagnostic.draw_line(_screen(ANCHOR),_screen(threshold+direction*600.0),green,2.0,true)
	var left := last_ground_a
	var right := last_ground_b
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
	diagnostic.draw_string(font,_screen((outer_a+outer_b)*0.5)+Vector2(10,-10),"EXTERIOR (calibrat)",HORIZONTAL_ALIGNMENT_LEFT,-1,16,amber)
