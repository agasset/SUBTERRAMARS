extends Node2D
# V35.63: vertical ground connection test; original calibrated endpoints.
const ENDPOINT = preload("res://scripts/p06_room_portal_v3570.gd")
const REAR_ENDPOINT = preload("res://scripts/p06_room_portal_v3567.gd")
const CALIBRATION = preload("res://scripts/p06_calibration_v3550.gd")
const PATH = "res://assets/biomes/oxidized/rooms/p06_tall_v3523/"
const ROOM_SPACING: float = 1320.0
const PASSAGE_WIDTH: float = 170.0
const PORTAL_HEIGHT: float = 180.0
const HORIZONTAL = preload("res://scripts/p06_gallery_endpoint_v3569.gd")
const DUAL = preload("res://scripts/p06_dual_portal_v3569.gdshader")
const G01 = preload("res://assets/biomes/oxidized/galleries/G01_horizontal_open.png")
var room_c
var overlay: Node2D
var show_contours: bool = true
var horizontal_floor_outline: PackedVector2Array
var side_portal
var horizontal_gallery: Node2D
var zoom_value: float = 1.0
var pan: Vector2 = Vector2.ZERO
var dragging: bool = false
var world: Node2D
var gallery: Node2D
var room_a
var room_b
var info: Label
var diagnostic: bool = false
var extents: Vector2
var floor_sprite: Sprite2D
var floor_source: Texture2D
var module_texture: ImageTexture
func _ready() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	info = Label.new()
	ui.add_child(info)
	info.position = Vector2(16,12)
	info.add_theme_font_size_override("font_size",19)
	info.text = "V35.70 | 3 P06 | vertical + G01 | roda: zoom | boto central: moure"
	var buttons := HBoxContainer.new()
	ui.add_child(buttons)
	buttons.position = Vector2(16,48)
	_button(buttons,"Galeria ON/OFF",_toggle_gallery)
	_button(buttons,"Diagnostic ON/OFF",_toggle_diagnostic)
	_button(buttons,"Contorns ON/OFF",_toggle_contours)
	_button(buttons,"Aillar superior",_toggle_isolated)
	_button(buttons,"Zoom +",_zoom_center.bind(1.25))
	_button(buttons,"Zoom -",_zoom_center.bind(0.8))
	_button(buttons,"Encaixar",_reset_view)
	var tex := load(PATH+"P06.png") as Texture2D
	var mask_tex := load(PATH+"P06_floor_mask.png") as Texture2D
	var floor_tex: Texture2D
	if ResourceLoader.exists("res://assets/biomes/oxidized/textures/terra_01.png"):
		floor_tex = load("res://assets/biomes/oxidized/textures/terra_01.png") as Texture2D
	if floor_tex == null:
		floor_tex = ImageTexture.create_from_image(tex.get_image().get_region(Rect2i(610,620,300,200)))
	var calibrated: Array[PackedVector2Array] = [CALIBRATION.inner_base(),CALIBRATION.outer_base(),CALIBRATION.inner_top(),CALIBRATION.outer_top()]
	var profile: ImageTexture = CALIBRATION.make_surface_map(calibrated[0],calibrated[1],calibrated[2],calibrated[3])
	world = Node2D.new()
	add_child(world)
	gallery = Node2D.new()
	floor_source = floor_tex
	floor_sprite = Sprite2D.new()
	floor_sprite.centered = false
	gallery.add_child(floor_sprite)
	world.add_child(gallery)
	horizontal_gallery = Node2D.new()
	world.add_child(horizontal_gallery)
	for layer_name in ["back","floor","front"]:
		var layer := Sprite2D.new()
		layer.texture = load("res://assets/biomes/oxidized/galleries/G01_horizontal_"+layer_name+".png") as Texture2D
		layer.centered = false
		horizontal_gallery.add_child(layer)
	horizontal_gallery.scale = Vector2.ONE*2.0
	room_a = ENDPOINT.new()
	room_b = REAR_ENDPOINT.new()
	world.add_child(room_a)
	world.add_child(room_b)
	room_a.setup(tex,mask_tex,floor_tex,profile,calibrated)
	room_b.setup(tex,mask_tex,floor_tex,profile,calibrated)
	room_b.material_cut.shader = DUAL
	for mat in [room_b.material_cut]:
		mat.set_shader_parameter("floor_mask",mask_tex)
		mat.set_shader_parameter("surface_map",profile)
		mat.set_shader_parameter("gallery_tex",floor_tex)
	room_c = HORIZONTAL.new()
	world.add_child(room_c)
	room_c.setup(tex,mask_tex,floor_tex,profile,calibrated)
	side_portal = HORIZONTAL.new()
	world.add_child(side_portal)
	side_portal.setup(tex,mask_tex,floor_tex,profile,calibrated)
	side_portal.hide()
	var floor_image: Image = (horizontal_gallery.get_child(1) as Sprite2D).texture.get_image()
	horizontal_floor_outline = _alpha_outline(floor_image)
	overlay = Node2D.new()
	world.add_child(overlay)
	overlay.z_index = 100
	overlay.draw.connect(_draw_diagnostic_overlay)
	_configure()
	get_viewport().size_changed.connect(_layout)
	_layout()

func _configure() -> void:
	room_a.position = Vector2.ZERO
	room_a.configure(90.0,PASSAGE_WIDTH,PORTAL_HEIGHT,diagnostic)
	room_b.configure(270.0,PASSAGE_WIDTH,PORTAL_HEIGHT,diagnostic)
	# Align the two calibrated ground-plane thresholds on the same axis.
	room_b.position = Vector2(room_a.threshold.x-room_b.threshold.x,ROOM_SPACING)
	var top: Vector2 = room_a.position+room_a.threshold
	# Each endpoint supplies the original V35.46 gallery overlap.
	var start: Vector2 = room_a.position + room_a.gallery_start()
	var finish: Vector2 = room_b.position + room_b.gallery_start()
	var module_width: int = int(PASSAGE_WIDTH)
	var start_y: float = minf(start.y,finish.y)
	var module_height: int = maxi(1,ceili(absf(finish.y-start.y)))
	gallery.position = Vector2(top.x-float(module_width)*0.5,start_y)
	if module_texture == null:
		var tile: Image = floor_source.get_image()
		if tile.is_compressed():
			tile.decompress()
		tile.convert(Image.FORMAT_RGBA8)
		var output := Image.create(module_width,module_height,false,Image.FORMAT_RGBA8)
		for y in range(module_height):
			for x in range(module_width):
				var sx: int = posmod(floori(gallery.position.x)+x,tile.get_width())
				var sy: int = posmod(floori(start_y)+y,tile.get_height())
				var col: Color = tile.get_pixel(sx,sy)*Color(0.77,0.68,0.62,1.0)
				output.set_pixel(x,y,col)
		module_texture = ImageTexture.create_from_image(output)
		floor_sprite.texture = module_texture
	# Preserve the V35.58 horizontal artwork, position and endpoint dimensions.
	side_portal.position = room_b.position
	side_portal.configure(0.0,150.0,180.0,diagnostic)
	room_c.configure(180.0,150.0,180.0,diagnostic)
	var left: Vector2 = room_b.position+side_portal.threshold
	var right: Vector2 = room_c.threshold
	horizontal_gallery.position = left-Vector2(180.0,279.0*2.0)
	room_c.position = Vector2(horizontal_gallery.position.x+float(G01.get_width())*2.0-180.0-right.x,left.y-right.y)
	var module_size: Vector2 = G01.get_size()*2.0
	side_portal.set_module_art(G01,horizontal_gallery.position-room_b.position,module_size)
	room_c.set_module_art(G01,horizontal_gallery.position-room_c.position,module_size)
	for uniform in side_portal.material_cut.shader.get_shader_uniform_list():
		var param: String = str(uniform["name"])
		var val = side_portal.material_cut.get_shader_parameter(param)
		if val != null:
			room_b.material_cut.set_shader_parameter("horizontal_"+param,val)
	extents = Vector2(room_c.position.x+1536.0,maxf(ROOM_SPACING+1024.0,room_c.position.y+1024.0))
	_layout()
	if overlay != null:
		overlay.queue_redraw()

func _button(parent: HBoxContainer, caption: String, action: Callable) -> void:
	var btn := Button.new()
	btn.text = caption
	btn.focus_mode = Control.FOCUS_NONE
	parent.add_child(btn)
	btn.pressed.connect(action)

func _toggle_gallery() -> void:
	gallery.visible = not gallery.visible
	room_a.enabled = gallery.visible
	room_b.enabled = gallery.visible
	room_c.enabled = gallery.visible
	side_portal.enabled = gallery.visible
	horizontal_gallery.visible = gallery.visible and room_b.visible
	_configure()

func _toggle_diagnostic() -> void:
	diagnostic = not diagnostic
	_configure()

func _layout() -> void:
	if world == null:
		return
	var vp: Vector2 = get_viewport_rect().size
	var factor: float = maxf(0.05,minf((vp.x-50.0)/extents.x,(vp.y-140.0)/extents.y))
	factor *= zoom_value
	world.scale = Vector2.ONE*factor
	world.position = Vector2((vp.x-extents.x*factor)*0.5,100.0+(vp.y-120.0-extents.y*factor)*0.5)+pan


func _toggle_isolated() -> void:
	room_b.visible = not room_b.visible
	room_c.visible = room_b.visible
	horizontal_gallery.visible = gallery.visible and room_b.visible
	overlay.queue_redraw()

func _zoom_at(multiplier: float, point: Vector2) -> void:
	var local_point: Vector2 = world.to_local(point)
	zoom_value = clampf(zoom_value*multiplier,0.5,8.0)
	_layout()
	pan += point-world.to_global(local_point)
	_layout()

func _zoom_center(multiplier: float) -> void:
	_zoom_at(multiplier,get_viewport_rect().size*0.5)

func _reset_view() -> void:
	zoom_value = 1.0
	pan = Vector2.ZERO
	_layout()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_zoom_at(1.2,event.position)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_zoom_at(1.0/1.2,event.position)
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			dragging = event.pressed
	elif event is InputEventMouseMotion and dragging:
		pan += event.relative
		_layout()


func _toggle_contours() -> void:
	show_contours = not show_contours
	overlay.queue_redraw()

func _alpha_outline(img: Image) -> PackedVector2Array:
	if img.is_compressed():
		img.decompress()
	var upper := PackedVector2Array()
	var lower := PackedVector2Array()
	for x in range(img.get_width()):
		var first: int = -1
		var last: int = -1
		for y in range(img.get_height()):
			if img.get_pixel(x,y).a >= 0.5:
				if first < 0:
					first = y
				last = y
		if first >= 0:
			upper.append(Vector2(x,first))
			lower.append(Vector2(x,last))
	lower.reverse()
	upper.append_array(lower)
	return upper

func _outline(points: PackedVector2Array, offset: Vector2, factor: float, color: Color) -> void:
	if points.size() < 2:
		return
	var path := PackedVector2Array()
	for p in points:
		path.append(offset+p*factor)
	path.append(path[0])
	overlay.draw_polyline(path,color,4.0,true)

func _portal_marks(endpoint, offset: Vector2) -> void:
	var cyan := Color(0.1,0.9,1.0)
	var orange := Color(1.0,0.65,0.12)
	var green := Color(0.2,1.0,0.4)
	var inner: Vector2 = offset+endpoint.threshold
	var outer: Vector2 = offset+(endpoint.outer_a+endpoint.outer_b)*0.5
	var axis: Vector2 = endpoint.direction
	overlay.draw_line(inner-axis*240.0,outer+axis*240.0,green,5.0,true)
	overlay.draw_line(offset+endpoint.last_ground_a,offset+endpoint.last_ground_b,cyan,5.0,true)
	overlay.draw_line(offset+endpoint.outer_a,offset+endpoint.outer_b,orange,5.0,true)
	overlay.draw_circle(inner,9.0,cyan)
	overlay.draw_circle(outer,9.0,orange)
	overlay.draw_string(ThemeDB.fallback_font,inner+Vector2(12,-12),"INTERIOR",HORIZONTAL_ALIGNMENT_LEFT,-1,30,cyan)
	overlay.draw_string(ThemeDB.fallback_font,outer+Vector2(12,30),"EXTERIOR",HORIZONTAL_ALIGNMENT_LEFT,-1,30,orange)

func _draw_diagnostic_overlay() -> void:
	if not diagnostic:
		return
	if show_contours:
		for endpoint in [room_a,room_b,room_c]:
			if endpoint.visible:
				_outline(endpoint.contours[0],endpoint.position,1.0,Color(0.1,0.9,1.0,0.7))
				_outline(endpoint.contours[1],endpoint.position,1.0,Color(1.0,0.65,0.12,0.7))
				_outline(endpoint.contours[2],endpoint.position,1.0,Color(0.75,0.45,1.0,0.7))
				_outline(endpoint.contours[3],endpoint.position,1.0,Color(0.35,1.0,0.5,0.7))
	if gallery.visible:
		overlay.draw_rect(Rect2(gallery.position,module_texture.get_size()),Color.WHITE,false,4.0)
		_portal_marks(room_a,room_a.position)
		if room_b.visible:
			_portal_marks(room_b,room_b.position)
	if horizontal_gallery.visible:
		_outline(horizontal_floor_outline,horizontal_gallery.position,2.0,Color.WHITE)
		_portal_marks(side_portal,room_b.position)
		_portal_marks(room_c,room_c.position)
