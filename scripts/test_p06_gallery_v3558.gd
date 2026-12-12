extends Node2D
# V35.58: fixed horizontal artwork module, no procedural texture stretching.
const ENDPOINT = preload("res://scripts/p06_gallery_endpoint_v3558.gd")
const CALIBRATION = preload("res://scripts/p06_calibration_v3550.gd")
const PATH = "res://assets/biomes/oxidized/rooms/p06_tall_v3523/"
const GALLERY = preload("res://assets/biomes/oxidized/galleries/G01_horizontal_open.png")
const ART_SCALE: float = 2.0
const FLOOR_Y: float = 279.0
const OVERLAP: float = 180.0
var world: Node2D
var gallery: Node2D
var room_a
var room_b
var info: Label
var diagnostic: bool = false
var extents: Vector2
var gallery_layers: Dictionary = {}
func _ready() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	info = Label.new()
	ui.add_child(info)
	info.position = Vector2(16,12)
	info.add_theme_font_size_override("font_size",19)
	info.text = "V35.58 | P06 + G01 + P06 | arcs calibrats + alfa real"
	var buttons := HBoxContainer.new()
	ui.add_child(buttons)
	buttons.position = Vector2(16,48)
	_button(buttons,"Galeria ON/OFF",_toggle_gallery)
	_button(buttons,"Diagnostic ON/OFF",_toggle_diagnostic)
	_button(buttons,"Posterior ON/OFF",_toggle_layer.bind("back"))
	_button(buttons,"Terra ON/OFF",_toggle_layer.bind("floor"))
	_button(buttons,"Frontal ON/OFF",_toggle_layer.bind("front"))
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
	for layer_name in ["back", "floor", "front"]:
		var layer := Sprite2D.new()
		layer.texture = load("res://assets/biomes/oxidized/galleries/G01_horizontal_"+layer_name+".png") as Texture2D
		layer.centered = false
		gallery.add_child(layer)
		gallery_layers[layer_name] = layer
	gallery.scale = Vector2.ONE * ART_SCALE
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
	room_a.configure(0.0,150.0,180.0,diagnostic)
	room_b.configure(180.0,150.0,180.0,diagnostic)
	var left: Vector2 = room_a.threshold
	var right: Vector2 = room_b.threshold
	# Match the floor centre at both ends using the calibrated thresholds.
	gallery.position = Vector2(left.x-OVERLAP,left.y-FLOOR_Y*ART_SCALE)
	room_b.position = Vector2(gallery.position.x+float(GALLERY.get_width())*ART_SCALE-OVERLAP-right.x,left.y-right.y)
	var module_size: Vector2 = GALLERY.get_size()*ART_SCALE
	room_a.set_module_art(GALLERY,gallery.position-room_a.position,module_size)
	room_b.set_module_art(GALLERY,gallery.position-room_b.position,module_size)
	extents = Vector2(room_b.position.x+1536.0,maxf(1024.0,room_b.position.y+1024.0))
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

func _toggle_layer(layer_name: String) -> void:
	var layer: Sprite2D = gallery_layers[layer_name]
	layer.visible = not layer.visible
