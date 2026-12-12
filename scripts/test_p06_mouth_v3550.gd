extends Node2D

const ROOM_PATH = "res://assets/biomes/oxidized/rooms/p06_tall_v3523/"
const ANCHOR = Vector2(768,710)
const ROOM_SIZE = Vector2(1536,1024)
const CALIBRATION = preload("res://scripts/p06_calibration_v3550.gd")
const SHADER = preload("res://scripts/test_p06_mouth_v3550.gdshader")
const SAVE_PATH = "user://p06_calibration_v3549.json"
const CONTOUR_NAMES = ["Base interior", "Base exterior", "Superior interior", "Superior exterior"]
const CONTOUR_COLORS = [Color(0.1,0.9,1.0), Color(1.0,0.65,0.1), Color(0.76,0.55,0.97), Color(0.35,0.9,0.4)]
var contours: Array[PackedVector2Array] = []
var edit_mode := false
var selected_contour := 0
var drag_index := -1
var edit_status: Label
var edit_bar: HBoxContainer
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
var show_gallery_shell: bool = true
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
	if floor_tex == null and tex != null:
		var crop := tex.get_image().get_region(Rect2i(610,620,300,200))
		floor_tex = ImageTexture.create_from_image(crop)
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
	contours = _default_contours()
	_load_contours(false)
	wall_profile = CALIBRATION.make_surface_map(contours[0],contours[1],contours[2],contours[3])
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
	_setup_editor(ui)
	var shell_button := Button.new()
	shell_button.text = "Galeria ON/OFF"
	shell_button.focus_mode = Control.FOCUS_NONE
	direction_buttons.add_child(shell_button)
	shell_button.pressed.connect(_toggle_gallery_shell)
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


# Runtime data texture: exact ground intersection on every cross-section of
# the corridor. Values are signed distances along the corridor from threshold.
func _make_portal_ground_profile() -> ImageTexture:
	var profile := Image.create(257,1,false,Image.FORMAT_RGBAF)
	for i in range(257):
		var offset: float = (float(i)/256.0-0.5)*width_px
		var start: Vector2 = ANCHOR+tangent*offset
		var inner: Vector2 = _calibrated_edge(start,contours[0])
		var outer: Vector2 = _calibrated_edge(start,contours[1])
		profile.set_pixel(i,0,Color((inner-threshold).dot(direction),(outer-threshold).dot(direction),0.0,1.0))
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
	var blend: float = smoothstep(-0.65,-0.35,direction.y)
	if blend>0.0:
		var ib: PackedVector2Array = contours[0]
		var ob: PackedVector2Array = contours[1]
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
	var portal_ground: ImageTexture = _make_portal_ground_profile()
	for mat in [material_cut,backing_material]:
		mat.set_shader_parameter("portal_ground",portal_ground)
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
	info.text = "V35.50 | P06 aillada | angle %.0f | amplada %.0f | alcada %.0f | %s\nFletxes esquerra/dreta: angle (5 graus) | amunt/avall: alcada | Q/E: amplada\nK: perforacio ON/OFF | D: diagnostic (cian/vermell) | R: reiniciar | Selecciona la boca amb els botons" % [fposmod(angle,360.0),width_px,height_px,"arc posterior" if direction.y <= -0.65 else "galeria arquejada"]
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

	# V35.50: exterior cutaway of the same open-ended arched section.
	# Draw the far half of the section only, leaving the walking floor visible.
	# The room sprite remains in front and masks the hidden wall thickness.
	if enabled and not debug_mask and show_gallery_shell:
		_draw_gallery_shell(b)

func _draw_gallery_shell(end_point: Vector2) -> void:
	var far_sign: float = -1.0 if tangent.y > 0.0 else 1.0
	var w: float = width_px*0.5
	var start_point: Vector2 = exterior
	# A visible wall and a short return of the curved roof on the far edge.
	# The near half of the arch is deliberately cut away for gameplay.
	var section := PackedVector2Array([Vector2(far_sign*w,0.0), Vector2(far_sign*w,height_px*0.5)])
	for i in range(1,9):
		var q: float = 1.0-float(i)/8.0*0.32
		var h: float = height_px*(0.5+0.5*sqrt(maxf(0.0,1.0-q*q)))
		section.append(Vector2(far_sign*w*q,h))
	for i in range(section.size()-1):
		var c: Vector2 = section[i]
		var d: Vector2 = section[i+1]
		var corners := PackedVector2Array()
		for q in [start_point+tangent*c.x-Vector2(0,c.y),end_point+tangent*c.x-Vector2(0,c.y),end_point+tangent*d.x-Vector2(0,d.y),start_point+tangent*d.x-Vector2(0,d.y)]:
			corners.append(origin+q*zoom_factor)
		var tex_uv := PackedVector2Array([Vector2(650,410-c.y/height_px*200)/ROOM_SIZE,Vector2(860,410-c.y/height_px*200)/ROOM_SIZE,Vector2(860,410-d.y/height_px*200)/ROOM_SIZE,Vector2(650,410-d.y/height_px*200)/ROOM_SIZE])
		var light: float = lerpf(0.48,0.25,clampf((c.y+d.y)/(2.0*height_px),0.0,1.0))
		draw_polygon(corners,PackedColorArray([Color(light,light,light)]),tex_uv,room.texture)

func _toggle_gallery_shell() -> void:
	show_gallery_shell = not show_gallery_shell
	queue_redraw()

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
	if show_contours or edit_mode:
		_draw_contour(contours[0],Color(0.1,0.9,1.0))
		_draw_contour(contours[1],Color(1.0,0.65,0.1))
		_draw_contour(contours[2],Color(0.76,0.55,0.97))
		_draw_contour(contours[3],Color(0.35,0.9,0.4))
	if edit_mode:
		var points: PackedVector2Array = contours[selected_contour]
		for i in range(points.size()):
			var pos := _screen(points[i])
			diagnostic.draw_circle(pos,7.0,Color.BLACK)
			diagnostic.draw_circle(pos,5.0,CONTOUR_COLORS[selected_contour])
			diagnostic.draw_string(ThemeDB.fallback_font,pos+Vector2(7,-7),str(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color.WHITE)
	if not debug_mask:
		return
	var green := Color(0.2,1.0,0.42)
	var cyan := Color(0.1,0.9,1.0)
	var amber := Color(1.0,0.65,0.1)
	diagnostic.draw_line(_screen(ANCHOR),_screen(threshold+direction*600.0),green,2.0,true)
	var left := last_ground_a
	var right := last_ground_b
	if direction.y <= -0.65:
		diagnostic.draw_line(_screen(left),_screen(right),cyan,2.0,true)
	else:
		var base_curve := PackedVector2Array()
		for i in range(65):
			var offset: float = (float(i)/64.0-0.5)*width_px
			base_curve.append(_screen(_calibrated_edge(ANCHOR+tangent*offset,contours[0])))
		diagnostic.draw_polyline(base_curve,cyan,2.0,true)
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

func _default_contours() -> Array[PackedVector2Array]:
	return [CALIBRATION.inner_base(),CALIBRATION.outer_base(),CALIBRATION.inner_top(),CALIBRATION.outer_top()]

func _setup_editor(ui: CanvasLayer) -> void:
	var toggle := Button.new()
	toggle.text = "Editar"
	toggle.focus_mode = Control.FOCUS_NONE
	direction_buttons.add_child(toggle)
	toggle.pressed.connect(_toggle_editor)
	edit_bar = HBoxContainer.new()
	ui.add_child(edit_bar)
	edit_bar.position = Vector2(20,134)
	var chooser := OptionButton.new()
	chooser.focus_mode = Control.FOCUS_NONE
	for caption in CONTOUR_NAMES:
		chooser.add_item(caption)
	edit_bar.add_child(chooser)
	chooser.item_selected.connect(_choose_contour)
	_editor_button("Desar JSON",_save_contours)
	_editor_button("Carregar JSON",_reload_contours)
	_editor_button("Restaurar",_restore_contours)
	edit_status = Label.new()
	ui.add_child(edit_status)
	edit_status.position = Vector2(20,174)
	edit_status.text = "Arrossega un punt. Majuscules + clic en un segment: afegir punt als 4 contorns."
	edit_bar.visible = false
	edit_status.visible = false

func _editor_button(caption: String, action: Callable) -> void:
	var btn := Button.new()
	btn.text = caption
	btn.focus_mode = Control.FOCUS_NONE
	edit_bar.add_child(btn)
	btn.pressed.connect(action)

func _toggle_editor() -> void:
	edit_mode = not edit_mode
	edit_bar.visible = edit_mode
	edit_status.visible = edit_mode
	if edit_mode:
		show_contours = true
	diagnostic.queue_redraw()

func _choose_contour(index: int) -> void:
	selected_contour = index
	diagnostic.queue_redraw()

func _rebuild_calibration() -> void:
	wall_profile = CALIBRATION.make_surface_map(contours[0],contours[1],contours[2],contours[3])
	material_cut.set_shader_parameter("surface_map",wall_profile)
	backing_material.set_shader_parameter("surface_map",wall_profile)
	_refresh()

func _unhandled_input(event: InputEvent) -> void:
	if not edit_mode or room == null:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var p: Vector2 = event.position
		var points: PackedVector2Array = contours[selected_contour]
		var best: float = 14.0
		drag_index = -1
		for i in range(points.size()):
			var dist: float = p.distance_to(_screen(points[i]))
			if dist < best:
				best = dist
				drag_index = i
		if event.shift_pressed:
			drag_index = -1
			_insert_point(p)
		elif drag_index >= 0:
			get_viewport().set_input_as_handled()

func _input(event: InputEvent) -> void:
	if not edit_mode or drag_index < 0:
		return
	if event is InputEventMouseMotion:
		var points: PackedVector2Array = contours[selected_contour]
		points[drag_index] = ((event.position-origin)/zoom_factor).clamp(Vector2.ZERO,ROOM_SIZE-Vector2.ONE)
		contours[selected_contour] = points
		diagnostic.queue_redraw()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		drag_index = -1
		_rebuild_calibration()
		edit_status.text = "Geometria actualitzada. Desa el JSON per conservar els canvis."
		get_viewport().set_input_as_handled()

func _insert_point(p: Vector2) -> void:
	var points: PackedVector2Array = contours[selected_contour]
	if points.size() >= 128:
		return
	var best: float = 18.0
	var segment := -1
	var fraction := 0.5
	for i in range(points.size()):
		var a := _screen(points[i])
		var b := _screen(points[(i+1)%points.size()])
		var d := b-a
		var t: float = clampf((p-a).dot(d)/maxf(d.length_squared(),0.001),0.05,0.95)
		var dist: float = p.distance_to(a+d*t)
		if dist < best:
			best = dist
			segment = i
			fraction = t
	if segment < 0:
		return
	for k in range(4):
		var arr: PackedVector2Array = contours[k]
		var value: Vector2 = arr[segment].lerp(arr[(segment+1)%arr.size()],fraction)
		arr.insert(segment+1,value)
		contours[k] = arr
	_rebuild_calibration()
	edit_status.text = "Punt afegit als quatre contorns per conservar la correspondencia."
	get_viewport().set_input_as_handled()

func _save_contours() -> void:
	var data: Dictionary = {"model":"P06","image_size":[1536,1024],"contours":[]}
	for arr in contours:
		var coords: Array = []
		for p in arr:
			coords.append([p.x,p.y])
		data["contours"].append(coords)
	var f := FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if f == null:
		edit_status.text = "Error desant JSON."
		return
	f.store_string(JSON.stringify(data,"  "))
	f.close()
	edit_status.text = "Desat: "+ProjectSettings.globalize_path(SAVE_PATH)

func _load_contours(report: bool) -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		if report:
			edit_status.text = "Encara no hi ha JSON desat."
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not parsed is Dictionary:
		return false
	if parsed.get("model") != "P06" or parsed.get("image_size") != [1536,1024]:
		return false
	var raw: Variant = parsed.get("contours")
	if not raw is Array or raw.size() != 4:
		return false
	var loaded: Array[PackedVector2Array] = []
	var count := -1
	for group in raw:
		if not group is Array or group.size() < 3 or group.size() > 128:
			return false
		if count != -1 and group.size() != count:
			return false
		count = group.size()
		var arr := PackedVector2Array()
		for pair in group:
			if not pair is Array or pair.size() != 2:
				return false
			if not (pair[0] is float or pair[0] is int) or not (pair[1] is float or pair[1] is int):
				return false
			var p := Vector2(float(pair[0]),float(pair[1]))
			if not p.is_finite() or p.x < 0 or p.y < 0 or p.x >= ROOM_SIZE.x or p.y >= ROOM_SIZE.y:
				return false
			arr.append(p)
		loaded.append(arr)
	contours = loaded
	return true

func _reload_contours() -> void:
	if _load_contours(true):
		_rebuild_calibration()
		edit_status.text = "JSON carregat."
	else:
		edit_status.text = "JSON no disponible o invalid; geometria actual conservada."

func _restore_contours() -> void:
	contours = _default_contours()
	_rebuild_calibration()
	edit_status.text = "Contorns originals restaurats. Desa si vols substituir el JSON."
