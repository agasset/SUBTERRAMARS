extends Control

const SPRITE_DIR := "res://assets/sprites/gallery_entrances/oxidized/variants/"
const SAVE_PATH := "user://mouth_sprite_directions.json"
const ARROW_COLOR := Color("ff87de")
const APPROVED_AXES := preload("res://scripts/mouth_sprite_directions.gd").AXES

var _picker: OptionButton
var _reading: Label
var _status: Label
var _save: Button
var _sprite: Texture2D
var _sprite_name: String
var _points := PackedVector2Array()
var _saved: Dictionary = {}
var _drafts: Dictionary = {}
var _dragged_point := -1

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(queue_redraw)
	clip_contents = true
	if FileAccess.file_exists(SAVE_PATH):
		var stored: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if stored is Dictionary:
			_saved = stored

	var header := VBoxContainer.new()
	add_child(header)
	header.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	header.offset_left = 18.0
	header.offset_top = 12.0
	header.offset_right = -18.0

	var toolbar := HBoxContainer.new()
	header.add_child(toolbar)
	_picker = OptionButton.new()
	toolbar.add_child(_picker)
	for number in range(1, 13):
		_picker.add_item("natural_open_%02d" % number)
	for number in range(1, 7):
		_picker.add_item("natural_back_%02d" % number)
	for index in range(_picker.item_count):
		_picker.set_item_metadata(index, _picker.get_item_text(index))
	_picker.set_item_text(7, "natural_open_08 · B25")
	_picker.set_item_text(8, "natural_open_09 · B19")
	_picker.item_selected.connect(_select_sprite)
	_save = Button.new()
	_save.text = "Desa l’orientació"
	_save.pressed.connect(_save_direction)
	toolbar.add_child(_save)
	var close := Button.new()
	close.text = "Torna al visor"
	close.pressed.connect(get_parent().queue_free)
	toolbar.add_child(close)
	var instructions := Label.new()
	instructions.text = "Arrossega la bola a dins de la boca i la punta cap a on mira, travessant el llindar."
	instructions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	header.add_child(instructions)
	_reading = Label.new()
	header.add_child(_reading)
	_status = Label.new()
	header.add_child(_status)
	_picker.select(7)
	_select_sprite(7)

func _select_sprite(index: int) -> void:
	_dragged_point = -1
	_sprite_name = str(_picker.get_item_metadata(index))
	_sprite = load(SPRITE_DIR + _sprite_name + ".png") as Texture2D
	var image_size := _sprite.get_size()
	_points = PackedVector2Array([
		(image_size * Vector2(0.53, 0.53)).round(),
		(image_size * Vector2(0.53, 0.79)).round(),
	])
	if APPROVED_AXES.has(_sprite_name):
		_points = PackedVector2Array(APPROVED_AXES[_sprite_name])
	var entry: Variant = _saved.get(_sprite_name, {})
	if entry is Dictionary:
		var tail: Variant = entry.get("start_px")
		var tip: Variant = entry.get("tip_px")
		if _is_pixel_pair(tail) and _is_pixel_pair(tip):
			_points[0] = Vector2(tail[0], tail[1]).clamp(Vector2.ZERO, image_size - Vector2.ONE)
			_points[1] = Vector2(tip[0], tip[1]).clamp(Vector2.ZERO, image_size - Vector2.ONE)
	if _drafts.has(_sprite_name):
		_points = _drafts[_sprite_name]
	_refresh()

func _is_pixel_pair(value: Variant) -> bool:
	return value is Array and value.size() == 2 and _is_pixel_number(value[0]) and _is_pixel_number(value[1])

func _is_pixel_number(value: Variant) -> bool:
	return (value is float or value is int) and is_finite(float(value))

func _preview_rect() -> Rect2:
	var area := Rect2(Vector2(18, 122), (size - Vector2(36, 140)).max(Vector2.ONE))
	var image_size := _sprite.get_size()
	var factor := minf(area.size.x / image_size.x, area.size.y / image_size.y)
	var preview_size := image_size * factor
	return Rect2(area.get_center() - preview_size * 0.5, preview_size)

func _gui_input(event: InputEvent) -> void:
	if _sprite == null:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			_dragged_point = -1
			return
		var preview := _preview_rect()
		var scale_factor := preview.size.x / _sprite.get_width()
		var position_on_canvas: Vector2 = event.position
		var tail_distance := position_on_canvas.distance_to(preview.position + _points[0] * scale_factor)
		var tip_distance := position_on_canvas.distance_to(preview.position + _points[1] * scale_factor)
		if minf(tail_distance, tip_distance) <= 22.0:
			_dragged_point = 0 if tail_distance < tip_distance else 1
			accept_event()
	elif event is InputEventMouseMotion and _dragged_point >= 0:
		var preview := _preview_rect()
		var position_on_canvas: Vector2 = event.position
		var pixel := ((position_on_canvas - preview.position) * _sprite.get_width() / preview.size.x).round()
		_points[_dragged_point] = pixel.clamp(Vector2.ZERO, _sprite.get_size() - Vector2.ONE)
		_drafts[_sprite_name] = _points.duplicate()
		_refresh()
		accept_event()

func _refresh() -> void:
	var axis := _points[1] - _points[0]
	var angle := "—" if axis.is_zero_approx() else "%+.2f°" % rad_to_deg(axis.angle())
	_reading.text = "Angle %s   ·   Inici %s px   ·   Punta %s px   ·   0° →  /  +90° ↓" % [angle, Vector2i(_points[0]), Vector2i(_points[1])]
	_save.disabled = axis.is_zero_approx()
	if _drafts.has(_sprite_name):
		_status.text = "Canvis pendents de desar"
	elif _saved.has(_sprite_name):
		_status.text = "Orientació desada"
	elif APPROVED_AXES.has(_sprite_name):
		_status.text = "Orientació incorporada al visor"
	else:
		_status.text = "Fletxa inicial de mostra · orientació pendent de marcar"
	queue_redraw()

func _save_direction() -> void:
	var axis := _points[1] - _points[0]
	if axis.is_zero_approx():
		return
	var updated := _saved.duplicate()
	updated[_sprite_name] = {
		"start_px": [int(_points[0].x), int(_points[0].y)],
		"tip_px": [int(_points[1].x), int(_points[1].y)],
		"angle_deg": rad_to_deg(axis.angle()),
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null or not file.store_string(JSON.stringify(updated, "\t")):
		_status.text = "No s’ha pogut desar l’orientació"
		return
	_saved = updated
	_drafts.erase(_sprite_name)
	_refresh()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("10191e"))
	if _sprite == null:
		return
	var preview := _preview_rect()
	draw_rect(preview, Color("242d33"))
	draw_texture_rect(_sprite, preview, false)
	var factor := preview.size.x / _sprite.get_width()
	var tail := preview.position + _points[0] * factor
	var tip := preview.position + _points[1] * factor
	var direction := tail.direction_to(tip)
	var feather := minf(20.0, tail.distance_to(tip) * 0.65)
	var base := tip - direction * feather
	var side := direction.orthogonal() * feather * 0.48
	draw_line(tail, tip, Color("1f0e1b"), 8.0, true)
	draw_line(tail, tip, ARROW_COLOR, 4.0, true)
	if feather >= 1.0:
		draw_colored_polygon(PackedVector2Array([tip, base + side, base - side]), ARROW_COLOR)
	draw_circle(tail, 9.0, Color("1f0e1b"), true, -1.0, true)
	draw_circle(tail, 6.0, ARROW_COLOR, true, -1.0, true)
	draw_arc(tip, 12.0, 0.0, TAU, 24, ARROW_COLOR, 2.0, true)
