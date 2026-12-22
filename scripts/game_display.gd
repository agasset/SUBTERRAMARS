extends SubViewportContainer

# Render the game at the chosen pixel size. Dialogs belong to the outer
# window, preserving text quality and the same logical coordinates.
@onready var image: SubViewport = $Image
@onready var game = $Image/SubterraMars

func _ready() -> void:
	get_window().size_changed.connect(_resize_image)
	game.display_options.settings_changed.connect(_resize_image)
	_resize_image()

func _resize_image() -> void:
	var window := get_window()
	var logical := window.get_visible_rect().size
	if logical.x <= 0 or logical.y <= 0: return
	var options = game.display_options
	var pixels: Vector2i = window.size if options.selected == Vector2i.ZERO else options.world_render_size(logical)
	if pixels.x <= 0 or pixels.y <= 0: return
	image.size_2d_override = Vector2i(logical)
	image.size = pixels
	size = pixels
	scale = logical / Vector2(pixels)
	if game._p81_active() and is_instance_valid(game._p81_preview) and not game._p81_preparing:
		game._p81_preview.sync(game)
	game.queue_redraw()
