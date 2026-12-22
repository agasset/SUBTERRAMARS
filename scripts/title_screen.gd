extends Control

signal enter_requested(open_profiles: bool)
signal options_requested
signal hall_requested
signal intro_requested

const COVER := preload("res://assets/ui/portada_subterra_mars.png")
const UI := preload("res://scripts/interface_theme.gd")
const MARS_WORDMARK_CENTER := 0.252
var menu_panel: PanelContainer
var play: Button
var reveal: Tween

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	add_cover(self)
	_build_buttons()

static func add_cover(parent: Control) -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color("100f18")
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var landscape := TextureRect.new()
	landscape.texture = COVER
	landscape.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	landscape.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	landscape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(landscape)
	landscape.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _build_buttons() -> void:
	menu_panel = PanelContainer.new()
	menu_panel.custom_minimum_size.x = 300
	var frame := UI.flat(Color("08151ef5"),Color("517888"))
	frame.set_content_margin_all(12)
	menu_panel.add_theme_stylebox_override("panel",frame)
	add_child(menu_panel)
	var contents := VBoxContainer.new()
	contents.add_theme_constant_override("separation", 9)
	menu_panel.add_child(contents)
	play = _add_menu_button(contents, "ENTRA AL JOC", true)
	play.pressed.connect(func() -> void: enter_requested.emit(false))
	_add_menu_button(contents, "PERFILS I PARTIDES").pressed.connect(func() -> void: enter_requested.emit(true))
	_add_menu_button(contents, "SALÓ DE LA FAMA").pressed.connect(func() -> void: hall_requested.emit())
	_add_menu_button(contents, "VEURE LA INTRODUCCIÓ").pressed.connect(func() -> void: intro_requested.emit())
	_add_menu_button(contents, "OPCIONS").pressed.connect(func() -> void: options_requested.emit())
	_add_menu_button(contents, "SURT DEL JOC").pressed.connect(func() -> void: get_tree().quit())
	resized.connect(_layout_menu)
	menu_panel.minimum_size_changed.connect(_layout_menu, CONNECT_DEFERRED)
	_layout_menu.call_deferred()
	show_buttons(0.85)

func hide_buttons() -> void:
	if reveal: reveal.kill()
	menu_panel.hide()
	menu_panel.modulate.a = 0.0

func show_buttons(delay := 0.0) -> void:
	hide_buttons()
	reveal = create_tween()
	reveal.tween_interval(delay)
	reveal.tween_callback(menu_panel.show)
	reveal.tween_property(menu_panel,"modulate:a",1.0,0.45)
	reveal.tween_callback(play.grab_focus)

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
	button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	button.custom_minimum_size.y = 58 if primary else 52
	UI.action(button, false, UI.ButtonSkin.INDUSTRIAL if primary else UI.ButtonSkin.MECHANICAL)
	button.add_theme_font_override("font",theme.get_font("title_font","Window"))
	button.add_theme_font_size_override("font_size",19)
	parent.add_child(button)
	return button
