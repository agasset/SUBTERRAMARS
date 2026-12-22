extends VBoxContainer

signal settings_changed

const PICKER_WIDTH := 208
const PATH := "user://display.cfg"
const MODES := [Window.MODE_MAXIMIZED, Window.MODE_FULLSCREEN, Window.MODE_WINDOWED]
const PRESETS := [
	Vector2i(1024, 768), Vector2i(1280, 720), Vector2i(1280, 800),
	Vector2i(1366, 768), Vector2i(1440, 900), Vector2i(1600, 900),
	Vector2i(1680, 1050), Vector2i(1920, 1080), Vector2i(1920, 1200),
	Vector2i(2560, 1080), Vector2i(2560, 1440), Vector2i(2560, 1600),
	Vector2i(3440, 1440), Vector2i(3840, 2160)
]

var mode := OptionButton.new()
var resolution := OptionButton.new()
var selected := Vector2i.ZERO
var screen_window: Window
var design_size: Vector2i
const SPAN := 3
const WIDE_32 := 4
var monitor := -1
var monitor_picker := OptionButton.new()
var span := Rect2i()

func setup(game, parent: VBoxContainer, restore: bool) -> void:
	parent.add_child(self)
	screen_window = game.get_window()
	design_size = Vector2i(ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height"))
	for pair in [["MONITOR", monitor_picker], ["PANTALLA", mode], ["RESOLUCIÓ", resolution]]:
		var row := HBoxContainer.new()
		add_child(row)
		var label: Label = game._add_equipment_label(row, pair[0], 14, game.CYAN)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var picker: OptionButton = pair[1]
		picker.custom_minimum_size = Vector2(PICKER_WIDTH, 34)
		row.add_child(picker)
	for caption in ["Maximitzada", "Pantalla completa", "Finestra", "Tots els monitors", "Panoràmica 32:9"]:
		mode.add_item(caption)
	mode.select(maxi(0, MODES.find(screen_window.mode)))
	monitor = screen_window.current_screen
	_screens()
	var config := ConfigFile.new()
	if restore and DisplayServer.get_name() != "headless" and config.load(PATH) == OK:
		var index := MODES.find(config.get_value("video", "mode", Window.MODE_MAXIMIZED))
		var saved = config.get_value("video", "resolution", Vector2i.ZERO)
		mode.select(maxi(0, index))
		monitor = config.get_value("video", "monitor", monitor)
		if config.get_value("video", "span", false): mode.select(SPAN)
		if config.get_value("video", "wide_32", false): mode.select(WIDE_32)
		_screens()
		if saved is Vector2i: selected = saved
		_refresh()
		_apply()
	else:
		_refresh()
	monitor_picker.item_selected.connect(func(index: int) -> void:
		monitor = index
		_refresh()
		_commit())
	mode.item_selected.connect(func(_index: int) -> void:
		_refresh()
		_commit())
	resolution.item_selected.connect(func(index: int) -> void:
		selected = resolution.get_item_metadata(index)
		_commit())

func _usable() -> Rect2i:
	return DisplayServer.screen_get_usable_rect(monitor)

func _screens() -> void:
	var count := DisplayServer.get_screen_count()
	var bounds := Rect2i()
	var top := -2147483647
	var bottom := 2147483647
	var total := 0
	monitor_picker.clear()
	for i in count:
		var rect := Rect2i(DisplayServer.screen_get_position(i), DisplayServer.screen_get_size(i))
		bounds = rect if i == 0 else bounds.merge(rect)
		top = maxi(top, rect.position.y)
		bottom = mini(bottom, rect.end.y)
		total += rect.size.x
		monitor_picker.add_item("%d  ·  %d × %d%s" % [i+1, rect.size.x, rect.size.y, " ★" if i == DisplayServer.get_primary_screen() else ""])
	span = Rect2i(bounds.position.x, top, bounds.size.x, maxi(0,bottom-top))
	var supported := count > 1 and total == span.size.x and span.size.y >= 600
	mode.set_item_disabled(SPAN, not supported)
	if monitor < 0 or monitor >= count: monitor = DisplayServer.get_primary_screen()
	mode.set_item_disabled(WIDE_32, (count > 1 and not supported) or _wide_rect().size.y < 540)
	if mode.is_item_disabled(mode.selected): mode.select(0)
	monitor_picker.select(monitor)

func _is_wide() -> bool:
	return mode.selected == SPAN or mode.selected == WIDE_32

func _wide_rect() -> Rect2i:
	# Use whole 32:9 units so both dimensions remain exact.
	var units := mini(floori(span.size.x / 32.0), floori(span.size.y / 9.0))
	var extent := Vector2i(32, 9) * units
	return Rect2i(span.position + (span.size - extent) / 2, extent)

func _target_rect() -> Rect2i:
	return _wide_rect() if mode.selected == WIDE_32 else span

func check_monitor() -> void:
	var was_span := _is_wide()
	if not was_span: monitor = screen_window.current_screen
	var previous := selected
	var old_span := span
	_screens()
	_refresh()
	if previous != selected or (was_span and (not _is_wide() or old_span != span)): _apply()

func _refresh() -> void:
	var wide := _is_wide()
	monitor_picker.disabled = wide
	var limit := _target_rect().size if wide else DisplayServer.screen_get_size(monitor)
	if mode.selected == 2:
		limit = _usable().size - Vector2i(24, 64)
	resolution.clear()
	resolution.add_item("Automàtica")
	resolution.set_item_metadata(0, Vector2i.ZERO)
	var sizes: Array[Vector2i] = []
	for preset: Vector2i in PRESETS:
		if wide:
			if mode.selected == WIDE_32 and preset.y % 9 != 0: continue
			preset = Vector2i(roundi(float(limit.x) * preset.y / limit.y), preset.y)
		if preset.x > limit.x or preset.y > limit.y or preset in sizes: continue
		sizes.append(preset)
	if mode.selected != 2 and limit not in sizes and limit.x > 0: sizes.append(limit)
	for preset in sizes:
		var i := resolution.item_count
		resolution.add_item("%d × %d" % [preset.x, preset.y])
		resolution.set_item_metadata(i, preset)
		if preset == selected: resolution.select(i)
	selected = resolution.get_item_metadata(resolution.selected)

func panel_width(width: float) -> float:
	if mode.selected == WIDE_32: return width * 0.5
	return width / DisplayServer.get_screen_count() if mode.selected == SPAN else width

func world_render_size(logical: Vector2) -> Vector2i:
	if selected == Vector2i.ZERO:
		return Vector2i(logical)
	if mode.selected == 2:
		return screen_window.size
	# Fit the selected pixel budget to the actual game area without stretching the cave.
	var ratio := minf(selected.x / logical.x, selected.y / logical.y)
	return Vector2i((logical * ratio).round())

func _commit() -> void:
	_apply()
	settings_changed.emit()
	var config := ConfigFile.new()
	config.set_value("video", "mode", Window.MODE_MAXIMIZED if _is_wide() else MODES[mode.selected])
	config.set_value("video", "monitor", monitor)
	config.set_value("video", "span", mode.selected == SPAN)
	config.set_value("video", "wide_32", mode.selected == WIDE_32)
	config.set_value("video", "resolution", selected)
	if config.save(PATH) != OK: push_warning("Could not save display settings")

func _apply() -> void:
	var wide := _is_wide()
	var target: Window.Mode = Window.MODE_WINDOWED if wide else MODES[mode.selected]
	if wide or screen_window.borderless or screen_window.current_screen != monitor:
		screen_window.mode = Window.MODE_WINDOWED
		screen_window.borderless = wide
		if wide:
			var rect := _target_rect()
			screen_window.position = rect.position
			screen_window.size = rect.size
		else:
			var area := _usable()
			screen_window.size = design_size.min(area.size - Vector2i(24,64))
			screen_window.current_screen = monitor
			screen_window.position = area.position + (area.size - screen_window.size) / 2
	if screen_window.mode != target: screen_window.mode = target
	screen_window.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	screen_window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	screen_window.content_scale_size = design_size

	if not wide and target == Window.MODE_WINDOWED:
		var area := _usable()
		var extent := selected if selected != Vector2i.ZERO else design_size.min(area.size - Vector2i(24, 64))
		screen_window.size = extent
		screen_window.position = area.position + (area.size - extent) / 2
