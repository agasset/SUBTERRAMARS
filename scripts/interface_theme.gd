extends RefCounted

const PANEL := Color("0a1a22")
const LINE := Color("386371")
const ACCENT := Color("63e4eb")
const TEXT := Color("e5f1f3")
const MUTED := Color("abc2cd")
const TRACK := Color("041017")
const TITLE := 22
const HEADING := 16
const BODY := 15
const SMALL := 13
const VALUE := 18
const COMPACT := 11
const SEGMENTS := 10

const PixelFrame = preload("res://scripts/pixel_frame.gd")

static func pixel_box(cut := 6) -> PixelFrame:
	var style := PixelFrame.new()
	style.cut = cut
	return style

const ButtonSkin = PixelFrame.ButtonSkin

static func button_box(fill: Color, edge: Color, state: String, kind := ButtonSkin.TERMINAL) -> PixelFrame:
	var box := flat(fill,edge)
	box.key_style = kind
	box.key_state = state
	return box

static func action(button: Button, primary := false, kind := ButtonSkin.NONE) -> void:
	if kind == ButtonSkin.NONE:
		kind = ButtonSkin.MECHANICAL if primary else ButtonSkin.TERMINAL
	var mechanical := kind in [ButtonSkin.MECHANICAL,ButtonSkin.COPPER]
	for state in ["normal","hover","pressed","hover_pressed","disabled"]:
		var down: bool = state in ["pressed","hover_pressed"]
		var hot: bool = state == "hover"
		var fill := Color("154352") if hot else Color("0d2632")
		var edge := ACCENT if hot or down else LINE
		var text := Color("affaff") if hot else TEXT
		if mechanical:
			fill = Color("235768") if hot else Color("152b34") if down else Color("1c3948")
			edge = ACCENT if hot or down else Color("697f88")
			if kind == ButtonSkin.COPPER:
				fill = Color("643719") if hot else Color("35251d")
				edge = Color("ffac60") if hot or down else Color("b47549")
				text = Color("ffdfb4")
		elif kind == ButtonSkin.INDUSTRIAL:
			fill = Color("ff9d4c") if hot else Color("422718") if down else Color("2c2929")
			edge = Color("fa9345") if hot or down else Color("906447")
			text = Color("291607") if hot else Color("ffefdc")
		elif down:
			fill = ACCENT
			text = TRACK
		if state=="disabled":
			fill = Color("101e27")
			edge = Color("30434b")
			text = Color("8096a1")
		var box := button_box(fill,edge,state,kind)
		box.set_content_margin_all(0)
		var offset := 2 if mechanical else 1
		box.set_content_margin(SIDE_TOP,offset*2 if down else 0)
		box.set_content_margin(SIDE_BOTTOM,0 if down else offset*2)
		if kind == ButtonSkin.INDUSTRIAL:
			box.set_content_margin(SIDE_LEFT,28)
			box.set_content_margin(SIDE_RIGHT,22)
		button.add_theme_stylebox_override(state,box)
		button.add_theme_color_override("font_color" if state=="normal" else "font_"+state+"_color",text)
	button.add_theme_color_override("font_focus_color",button.get_theme_color("font_color"))
	var release := _release_key.bind(button)
	if not button.button_up.is_connected(release):
		button.button_up.connect(release)

# Only animate private overrides. A shared theme also serves unrelated buttons.
static func _release_key(button: Button) -> void:
	if not button.is_visible_in_tree() or button.disabled: return
	var last: Tween = button.get_meta("key_return") if button.has_meta("key_return") else null
	if last and last.is_valid(): last.kill()
	var tween := button.create_tween().set_parallel().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	button.set_meta("key_return",tween)
	for state in ["normal","hover"]:
		var box := button.get_theme_stylebox(state) as PixelFrame
		if box != null and box.key_style != ButtonSkin.NONE and button.has_theme_stylebox_override(state):
			tween.tween_property(box,"travel",0.0,0.09).from(1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.09)

static func frame() -> PixelFrame:
	var style := flat(PANEL, LINE)
	style.set_content_margin_all(12)
	return style

static func flat(fill: Color, edge: Color) -> PixelFrame:
	var style := pixel_box()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_content_margin_all(8)
	return style

static var _fonts: Array[FontFile] = []

static func body_font() -> Font:
	if _fonts.is_empty():
		_fonts = preload("res://scripts/menu_display.gd").build(ThemeDB.fallback_font)
	return _fonts[2]

static func small_font() -> Font:
	if _fonts.is_empty():
		body_font()
	return _fonts[3]

static func build() -> Theme:
	var result := Theme.new()
	result.default_font = body_font()
	for type in ["Label","LineEdit","TextEdit","TooltipLabel","ItemList","Tree","Button","OptionButton","MenuButton","PopupMenu","CheckButton","CheckBox","LinkButton","TabBar","TabContainer"]:
		result.set_font("font",type,result.default_font)
	for key in ["normal_font","bold_font","italics_font","bold_italics_font","mono_font"]:
		result.set_font(key,"RichTextLabel",result.default_font)
	result.default_font_size = BODY
	result.set_color("font_color","Label",TEXT)
	result.set_color("default_color","RichTextLabel",TEXT)
	result.set_color("font_color","LineEdit",TEXT)
	result.set_color("font_color","PopupMenu",TEXT)
	result.set_font_size("font_size","PopupMenu",BODY)
	for axis in ["VScrollBar","HScrollBar"]:
		for state in ["scroll","grabber","grabber_highlight","grabber_pressed"]:
			var skin := pixel_box(3)
			skin.bg_color = TRACK if state=="scroll" else (LINE if state=="grabber" else ACCENT)
			skin.set_content_margin_all(5)
			result.set_stylebox(state,axis,skin)
	for type in ["Panel", "PanelContainer", "PopupPanel", "PopupMenu", "AcceptDialog", "TabContainer"]:
		result.set_stylebox("panel", type, frame())
	var window := frame()
	window.border_color = ACCENT
	window.expand_margin_top = 30
	window.expand_margin_left = 4
	window.expand_margin_right = 4
	window.expand_margin_bottom = 4
	result.set_stylebox("embedded_border", "Window", window)
	result.set_stylebox("embedded_unfocused_border", "Window", window)
	result.set_color("title_color", "Window", Color("e4f1f1"))
	result.set_color("title_outline_modulate", "Window", Color.TRANSPARENT)
	result.set_font_size("title_font_size", "Window", TITLE)
	result.set_constant("title_height", "Window", 30)
	result.set_constant("close_h_offset", "Window", 24)
	result.set_constant("close_v_offset", "Window", 22)
	for type in ["Button", "OptionButton", "MenuButton"]:
		for state in ["normal","hover","pressed","disabled","focus"]:
			var box := button_box(Color("142e3c"), LINE,state)
			if state in ["hover","pressed"]:
				box.bg_color = Color("205361")
				box.border_color = ACCENT
			if state=="disabled":
				box.bg_color = Color("101e27")
				box.border_color = Color("293f49")
			if state=="focus":
				box.draw_center = false
				box.border_color = TEXT
			result.set_stylebox(state,type,box)
		result.set_color("font_color", type, TEXT)
		result.set_color("font_hover_color", type, Color.WHITE)
		result.set_color("font_disabled_color",type,Color("8096a1"))
	for type in ["TabContainer", "TabBar"]:
		result.set_color("font_selected_color",type,ACCENT)
		result.set_color("font_unselected_color",type,MUTED)
		result.set_font_size("font_size",type,BODY)
		result.set_stylebox("tab_selected", type, button_box(Color("15313a"), ACCENT,"hover"))
		result.set_stylebox("tab_unselected", type, button_box(Color("08151c"), LINE,"normal"))
		result.set_stylebox("tab_hovered", type, button_box(Color("15313a"), ACCENT,"hover"))
		result.set_stylebox("tab_disabled", type, flat(Color("081218"), Color("24363e")))
	result.set_stylebox("normal", "LineEdit", flat(Color("08151c"), LINE))
	result.set_stylebox("focus", "LineEdit", flat(Color("08151c"), ACCENT))
	result.set_stylebox("hover", "PopupMenu", button_box(Color("15313a"), ACCENT,"hover"))
	return result

# Separate resources so menus never modify the live exploration HUD.
static func build_menus() -> Theme:
	var menu := build()
	var display := _fonts
	menu.set_font("title_font","Window",display[0])
	for type in ["Button","MenuButton","OptionButton","CheckButton","CheckBox","LinkButton","PopupMenu","TabBar","TabContainer"]:
		menu.set_font("font",type,display[1])
		menu.set_font_size("font_size",type,16 if type in ["TabBar","TabContainer"] else BODY)
	menu.set_font_size("title_font_size","Window",19)
	menu.set_color("title_color","Window",Color("fff0da"))
	var chrome := menu.get_stylebox("embedded_border","Window") as PixelFrame
	chrome.menu_header = true
	chrome.bg_color = Color("091923")
	chrome.border_color = Color("517888")
	chrome.expand_margin_top = 34
	menu.set_constant("title_height","Window",34)
	for type in ["Panel","PanelContainer","PopupPanel","PopupMenu","AcceptDialog","TabContainer"]:
		var panel := menu.get_stylebox("panel",type) as PixelFrame
		panel.bg_color = Color("08151e")
		panel.border_color = Color("345966")
	for type in ["TabContainer","TabBar"]:
		var selected := button_box(ACCENT,ACCENT,"normal")
		menu.set_stylebox("tab_selected",type,selected)
		menu.set_color("font_selected_color",type,Color("061720"))
		menu.set_stylebox("tab_unselected",type,button_box(Color("143040"),LINE,"normal"))
		menu.set_stylebox("tab_hovered",type,button_box(Color("234556"),ACCENT,"hover"))
	for type in ["Button","MenuButton","OptionButton"]:
		menu.set_stylebox("normal",type,button_box(Color("143040"),Color("517888"),"normal"))
		menu.set_stylebox("hover",type,button_box(Color("234556"),ACCENT,"hover"))
	for state in ["normal","pressed","hover","hover_pressed","disabled"]:
		var toggle := button_box(Color("143040") if state in ["pressed","hover_pressed"] else PANEL,ACCENT if state.begins_with("hover") else LINE,state)
		toggle.set_content_margin_all(4)
		menu.set_stylebox(state,"CheckButton",toggle)
	menu.set_color("button_checked_color","CheckButton",ACCENT)
	menu.set_color("button_unchecked_color","CheckButton",MUTED)
	for state in ["slider","grabber_area","grabber_area_highlight"]:
		var track := pixel_box(2)
		track.bg_color = TRACK if state=="slider" else ACCENT
		track.set_content_margin_all(3)
		menu.set_stylebox(state,"HSlider",track)
	return menu

static func display_heading(label: Label, theme: Theme, size := 19) -> void:
	label.add_theme_font_override("font",theme.get_font("title_font","Window"))
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",Color("fff0da"))
	label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

static func draw_grid(canvas: Control, area: Rect2) -> void:
	var color := Color("24475266")
	for x in range(int(area.position.x),int(area.end.x),18):
		canvas.draw_rect(Rect2(x,area.position.y,1,area.size.y),color)
	for y in range(int(area.position.y),int(area.end.y),18):
		canvas.draw_rect(Rect2(area.position.x,y,area.size.x,1),color)

static func style_dialog(window: Window, menu: Theme) -> void:
	window.theme = menu
	window.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
	window.add_theme_font_override("title_font",menu.get_font("title_font","Window"))
	window.add_theme_font_size_override("title_font_size",19)
	if window is AcceptDialog:
		var accept := (window as AcceptDialog).get_ok_button()
		var positive := window is ConfirmationDialog
		action(accept,positive,ButtonSkin.COPPER if positive else ButtonSkin.TERMINAL)
		for state in ["normal","hover","pressed","hover_pressed","disabled"]:
			var skin := accept.get_theme_stylebox(state)
			skin.set_content_margin_all(8)
			if state in ["pressed","hover_pressed"]:
				skin.set_content_margin(SIDE_TOP,10)
				skin.set_content_margin(SIDE_BOTTOM,6)
			skin.set_content_margin(SIDE_LEFT,20)
			skin.set_content_margin(SIDE_RIGHT,20)
		accept.custom_minimum_size = Vector2(116,34)
