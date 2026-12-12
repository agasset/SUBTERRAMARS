extends RefCounted
## Local expedition-window skin. Uses the same art/font as the main menu.
## No dependency on inventory state, equipment, save data or navigation.
const FRAME_TEXTURE := preload("res://assets/ui/expedition_mars/window.png")
const CARD_TEXTURE := preload("res://assets/ui/expedition_mars/card.png")
const SECTION_TEXTURE := preload("res://assets/ui/expedition_mars/section.png")
const BUTTON_TEXTURE := preload("res://assets/ui/expedition_mars/button.png")
const MENU_FONT_PATH := "res://assets/ui/subterra_display.ttf"
const BASE_THEME := preload("res://scripts/interface_theme.gd")
const CREAM := Color("fff0da")
const ORANGE := Color("e78b45")
static var _display_font: Font
static var _logo_font: Font

static func display_font() -> Font:
	if _display_font == null:
		if ResourceLoader.exists(MENU_FONT_PATH):
			_display_font = load(MENU_FONT_PATH) as Font
		if _display_font == null:
			_display_font = ThemeDB.fallback_font
	return _display_font

# Upright, heavy geometric headings like the logo, with a fallback that
# covers Catalan accents. No external font file is required.
static func logo_font() -> Font:
	if _logo_font == null:
		var font := SystemFont.new()
		font.font_names = PackedStringArray(["Eurostile", "Microgramma", "Bahnschrift", "Arial"])
		font.font_weight = 700
		font.allow_system_fallback = true
		_logo_font = font
	return _logo_font

static func logo_heading(label: Label, font_size: int) -> void:
	label.add_theme_font_override("font", logo_font())
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", CREAM)

static func window_plate() -> StyleBoxTexture:
	return image_style(FRAME_TEXTURE, Vector2(62, 52), 30.0)

static func title_plate() -> StyleBoxTexture:
	return image_style(BUTTON_TEXTURE, Vector2(18, 12), 10.0)

static func resource_plate() -> StyleBoxTexture:
	return image_style(BUTTON_TEXTURE, Vector2(18, 12), 10.0)

# PNG artwork, with fixed corners and separate horizontal/vertical assets.
static func image_style(texture: Texture2D, margin: Vector2, padding: float, tint: Color = Color.WHITE) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = texture
	style.modulate_color = tint
	style.set_texture_margin(SIDE_LEFT, margin.x)
	style.set_texture_margin(SIDE_RIGHT, margin.x)
	style.set_texture_margin(SIDE_TOP, margin.y)
	style.set_texture_margin(SIDE_BOTTOM, margin.y)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_content_margin(side, padding)
	return style

static func plate(tint: Color = Color.WHITE, padding: float = 12.0) -> StyleBoxTexture:
	return image_style(CARD_TEXTURE, Vector2(26, 22), maxf(14.0, padding), tint)

static func section_plate(padding: float = 16.0) -> StyleBoxTexture:
	return image_style(SECTION_TEXTURE, Vector2(24, 26), padding)

static func control_style(fill: Color, edge: Color, padding: float = 8.0) -> StyleBoxTexture:
	# Tints preserve the underlying painted artwork, including the bolts and cyan LED.
	var tint := Color.WHITE
	if edge == Color("ffc078") or edge == Color("ffab60"):
		tint = Color(1.0, 0.79, 0.48)
	elif edge == ORANGE or edge == Color("e78b45"):
		tint = Color(1.0, 0.91, 0.75)
	elif edge == Color("414047") or edge == Color("444047"):
		tint = Color(0.55, 0.55, 0.55)
	return image_style(BUTTON_TEXTURE, Vector2(18, 12), padding + 4.0, tint)

static func button_skin(button: Button, compact: bool = false) -> void:
	if compact:
		button.add_theme_stylebox_override("normal", control_style(Color("1c2026"), Color("815035"), 4.0))
		button.add_theme_stylebox_override("hover", control_style(Color("2c2825"), ORANGE, 4.0))
		button.add_theme_stylebox_override("pressed", control_style(Color("38291f"), Color("ffc078"), 4.0))
		button.add_theme_stylebox_override("disabled", control_style(Color("16191d"), Color("414047"), 4.0))
		button.add_theme_font_size_override("font_size", 13)
		button.custom_minimum_size.y = maxf(button.custom_minimum_size.y, 36.0)
	else:
		button.add_theme_stylebox_override("normal", plate())
		button.add_theme_stylebox_override("hover", plate(Color("ffe1bf")))
		button.add_theme_stylebox_override("pressed", plate(Color("ffb773")))
		button.add_theme_stylebox_override("disabled", plate(Color("777777")))
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color.TRANSPARENT
	focus.draw_center = false
	focus.border_color = Color("68eaf1")
	focus.set_border_width_all(1)
	focus.set_corner_radius_all(4)
	button.add_theme_stylebox_override("focus", focus)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, CREAM)
	button.add_theme_color_override("font_disabled_color", Color("9a938e"))

static func heading(label: Label, font_size: int = 13) -> void:
	label.add_theme_font_override("font", display_font())
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", CREAM)

static func build() -> Theme:
	var theme := BASE_THEME.build()
	# Borderless AcceptDialog hosts an explicit PNG-backed panel.
	var transparent_panel := StyleBoxEmpty.new()
	theme.set_stylebox("panel", "AcceptDialog", transparent_panel)
	var window := image_style(FRAME_TEXTURE, Vector2(62, 52), 22.0)
	window.set("expand_margin_top", 36.0)
	window.set("expand_margin_left", 4.0)
	window.set("expand_margin_right", 4.0)
	window.set("expand_margin_bottom", 4.0)
	for state in ["embedded_border", "embedded_unfocused_border"]:
		theme.set_stylebox(state, "Window", window)
	theme.set_font("title_font", "Window", display_font())
	theme.set_font_size("title_font_size", "Window", 18)
	theme.set_color("title_color", "Window", CREAM)
	theme.set_constant("title_height", "Window", 32)
	for type in ["TabContainer", "TabBar"]:
		theme.set_font("font", type, logo_font())
		theme.set_font_size("font_size", type, 17)
		theme.set_stylebox("tab_selected", type, control_style(Color("39261c"), Color("ffab60"), 8.0))
		theme.set_stylebox("tab_unselected", type, control_style(Color("181b21"), Color("805035"), 8.0))
		theme.set_stylebox("tab_hovered", type, control_style(Color("292323"), ORANGE, 8.0))
		theme.set_stylebox("tab_disabled", type, control_style(Color("14171c"), Color("444047"), 8.0))
		for state in ["font_selected_color", "font_unselected_color", "font_hovered_color"]:
			theme.set_color(state, type, CREAM)
	for type in ["Panel", "PanelContainer"]:
		theme.set_stylebox("panel", type, plate(Color.WHITE, 16.0))
	var tab_body := StyleBoxFlat.new()
	tab_body.bg_color = Color.TRANSPARENT
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		tab_body.set_content_margin(side, 4.0)
	theme.set_stylebox("panel", "TabContainer", tab_body)
	for type in ["Button", "OptionButton", "MenuButton"]:
		theme.set_stylebox("normal", type, control_style(Color("1c2026"), Color("815035"), 6.0))
		theme.set_stylebox("hover", type, control_style(Color("2c2825"), Color("e78b45"), 6.0))
		theme.set_stylebox("pressed", type, control_style(Color("38291f"), Color("ffc078"), 6.0))
		theme.set_stylebox("disabled", type, control_style(Color("16191d"), Color("414047"), 6.0))
	return theme
