extends Control

signal enter_requested(open_profiles: bool)
signal options_requested

const COVER := preload("res://assets/ui/portada_subterra_mars.png")
const MENU_PLATE := preload("res://assets/ui/placa_menu_portada.png")
const MENU_FONT := preload("res://assets/ui/subterra_display.ttf")
const MARS_WORDMARK_CENTER := 0.252
var menu_panel: PanelContainer

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var backdrop := ColorRect.new()
	backdrop.color = Color("100f18")
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var landscape := TextureRect.new()
	landscape.texture = COVER
	landscape.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	landscape.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	landscape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(landscape)
	landscape.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	menu_panel = PanelContainer.new()
	menu_panel.custom_minimum_size.x = 300
	menu_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	add_child(menu_panel)
	var contents := VBoxContainer.new()
	contents.add_theme_constant_override("separation", 9)
	menu_panel.add_child(contents)
	var play := _add_menu_button(contents, "ENTRA AL JOC", true)
	play.pressed.connect(func() -> void: enter_requested.emit(false))
	_add_menu_button(contents, "PERFILS I PARTIDES").pressed.connect(func() -> void: enter_requested.emit(true))
	_add_menu_button(contents, "OPCIONS").pressed.connect(func() -> void: options_requested.emit())
	_add_menu_button(contents, "SURT DEL JOC").pressed.connect(func() -> void: get_tree().quit())
	resized.connect(_layout_menu)
	_layout_menu.call_deferred()
	play.grab_focus.call_deferred()

func _layout_menu() -> void:
	var art_size := Vector2(COVER.get_size())
	var art_scale := minf(size.x / art_size.x, size.y / art_size.y)
	var cover_size := art_size * art_scale
	var cover_origin := (size - cover_size) * 0.5
	menu_panel.size = menu_panel.get_combined_minimum_size()
	var menu_scale := minf(1.0, minf(cover_size.x * 0.28 / menu_panel.size.x, cover_size.y * 0.45 / menu_panel.size.y))
	menu_panel.scale = Vector2.ONE * menu_scale
	menu_panel.position = cover_origin + cover_size * Vector2(MARS_WORDMARK_CENTER, 0.44)
	menu_panel.position.x -= menu_panel.size.x * menu_scale * 0.5

func _add_menu_button(parent: VBoxContainer, caption: String, primary: bool = false) -> Button:
	var button := Button.new()
	button.text = caption
	button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	button.custom_minimum_size.y = 58 if primary else 52
	button.add_theme_font_override("font", MENU_FONT)
	button.add_theme_font_size_override("font_size", 16)
	var texture_size := Vector2(MENU_PLATE.get_size())
	var plate_region := Rect2(Vector2(0.0, texture_size.y * 0.10), texture_size * Vector2(1.0, 0.80))
	var normal_tint := Color.WHITE if primary else Color("ac9c90")
	var tints := {"normal": normal_tint, "hover": Color(1.18, 1.14, 1.09),
		"pressed": Color("c29c7a"), "focus": Color(1.10, 1.04, 0.96)}
	for state in tints:
		var plate := StyleBoxTexture.new()
		plate.texture = MENU_PLATE
		plate.region_rect = plate_region
		plate.modulate_color = tints[state]
		plate.content_margin_left = 24
		plate.content_margin_right = 24
		button.add_theme_stylebox_override(state, plate)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color("fff0da") if primary else Color("dfc9b5"))
	parent.add_child(button)
	return button
