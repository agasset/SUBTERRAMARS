extends Node2D
# V35.63: vertical ground connection test; original calibrated endpoints.
const ENDPOINT = preload("res://scripts/p06_gallery_endpoint_v3563.gd")
const CALIBRATION = preload("res://scripts/p06_calibration_v3550.gd")
const PATH = "res://assets/biomes/oxidized/rooms/p06_tall_v3523/"
const ROOM_SPACING: float = 1320.0
const PASSAGE_WIDTH: float = 170.0
const PORTAL_HEIGHT: float = 180.0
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
	info.text = "V35.63 | P06 + terra vertical + P06 | pas frontal calibrat + arc posterior"
	var buttons := HBoxContainer.new()
	ui.add_child(buttons)
	buttons.position = Vector2(16,48)
	_button(buttons,"Galeria ON/OFF",_toggle_gallery)
	_button(buttons,"Diagnostic ON/OFF",_toggle_diagnostic)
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
	room_a = ENDPOINT.new()
	room_b = ENDPOINT.new()
	world.add_child(room_a)
	world.add_child(room_b)
	room_a.setup(tex,mask_tex,floor_tex,profile,calibrated)
	room_b.setup(tex,mask_tex,floor_tex,profile,calibrated)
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
	var bottom: Vector2 = room_b.position+room_b.threshold
	# A single continuous floor runs underneath both room sprites. The
	# northern arch needs backing up to its projected crown; this is
	# diagnostic floor art, not final vertical wall artwork.
	var module_width: int = int(PASSAGE_WIDTH)
	var start_y: float = minf(top.y + minf(room_a.edge_a,room_a.edge_b)-100.0, 800.0)
	var module_height: int = maxi(1,ceili(bottom.y-start_y+24.0))
	gallery.position = Vector2(top.x-float(module_width)*0.5,start_y)
	if module_texture == null:
		var source: Image = floor_source.get_image()
		if source.is_compressed():
			source.decompress()
		var tile: Image = source.duplicate() as Image
		tile.convert(Image.FORMAT_RGBA8)
		var output := Image.create(module_width,module_height,false,Image.FORMAT_RGBA8)
		for y in range(module_height):
			for x in range(module_width):
				var sx: int = posmod(floori(gallery.position.x)+x,tile.get_width())
				var tile_y: int = floori(start_y)+y
				var sy: int = posmod(tile_y,tile.get_height())
				if floori(float(tile_y) / float(tile.get_height())) % 2 == 1:
					sy = tile.get_height()-1-sy
				var col: Color = tile.get_pixel(sx,sy)
				var world_y: float = start_y+float(y)
				# Shadow only the portion hidden behind the lower room wall.
				var depth: float = bottom.y-world_y
				var shadow: float = 1.0-0.78*smoothstep(0.0,PORTAL_HEIGHT,depth)* (1.0-smoothstep(PORTAL_HEIGHT+25.0,PORTAL_HEIGHT+150.0,depth))
				col.r *= shadow
				col.g *= shadow
				col.b *= shadow
				col.a = 1.0
				output.set_pixel(x,y,col)
		module_texture = ImageTexture.create_from_image(output)
		floor_sprite.texture = module_texture
	var module_size: Vector2 = module_texture.get_size()
	room_a.set_module_art(module_texture,gallery.position-room_a.position,module_size)
	room_b.set_module_art(module_texture,gallery.position-room_b.position,module_size)
	extents = Vector2(1536.0,ROOM_SPACING+1024.0)
	_layout()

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
	_configure()

func _toggle_diagnostic() -> void:
	diagnostic = not diagnostic
	_configure()

func _layout() -> void:
	if world == null:
		return
	var vp: Vector2 = get_viewport_rect().size
	var factor: float = maxf(0.05,minf((vp.x-50.0)/extents.x,(vp.y-140.0)/extents.y))
	world.scale = Vector2.ONE*factor
	world.position = Vector2((vp.x-extents.x*factor)*0.5,100.0+(vp.y-120.0-extents.y*factor)*0.5)

