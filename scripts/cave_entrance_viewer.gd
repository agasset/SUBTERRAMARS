extends Control
## Standalone authoring viewer: the same geometric model as the 2D pilot.
var viewport: SubViewport
var model: Node3D
var angle := 0.0
var dragging := false

func _ready() -> void:
	var wall_mode := scene_file_path.ends_with("thick_wall_viewer.tscn")
	viewport = preload("res://scripts/pixel_arch_model.gd").create_wall(0.0) if wall_mode else preload("res://scripts/pixel_arch_model.gd").create(0.0)
	add_child(viewport)
	model = viewport.get_node("ArchModel")
	var background := ColorRect.new()
	background.color = Color("172027")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var image := TextureRect.new()
	image.texture = viewport.get_texture()
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(image)
	var label := Label.new()
	label.text = "MODEL 3D · Boca de cova\nArrossega per girar · Roda per apropar · 1 frontal · 2 lateral · 3 darrere\nPrototip geomètric: acabat pixel art pendent"
	if wall_mode:
		label.text = "PARET 3D · Gruix constant 0.6 · Amplada 2.4 · Alçada 1.3\nArrossega per girar · Roda per apropar · 1 frontal · 2 lateral · 3 darrere\nPeça sòlida pilot: validar primer el volum"
	label.position = Vector2(24, 24)
	label.add_theme_font_size_override("font_size", 18)
	add_child(label)
	# Leave room for the complete tunnel depth at lateral angles.
	viewport.get_node("ArchCamera").size = 4.2

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			dragging = event.pressed
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var camera: Camera3D = viewport.get_node("ArchCamera")
			camera.size = clampf(camera.size * (0.9 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.1), 2.5, 7.0)
	if event is InputEventMouseMotion and dragging:
		angle += event.relative.x * 0.01
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_1: angle = 0.0
		if event.keycode == KEY_2: angle = PI * 0.5
		if event.keycode == KEY_3: angle = PI
	model.rotation.y = angle
