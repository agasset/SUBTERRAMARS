extends Node2D
# Independent gallery asset laboratory. No room or portal code is instantiated.
const BASE = "res://assets/biomes/oxidized/galleries/"
const PIECES = [
	["G02 vertical", "G02_vertical_floor.png", "G02_vertical_left.png", "G02_vertical_right.png", Vector2(125,0), Vector2(125,260)],
	["G03 diagonal", "G03_diagonal_floor.png", "G03_diagonal_left.png", "G03_diagonal_right.png", Vector2(164,0), Vector2(362,580)],
	["G01 horitzontal", "G01_horizontal_floor.png", "G01_horizontal_back.png", "G01_horizontal_front.png", Vector2(0,262), Vector2(944,262)]
]
var world: Node2D
var sprites: Array[Sprite2D] = []
var panel: PanelContainer
var status: Label
var select: OptionButton
var layer_checks: Array[CheckButton] = []
var index: int = 0
var zoom: float = 1.0
var dragging: bool = false
var diagnostics: bool = false
var extent: Vector2 = Vector2.ZERO

func _ready() -> void:
	world = Node2D.new()
	add_child(world)
	for i in range(3):
		var s := Sprite2D.new()
		s.centered = false
		world.add_child(s)
		sprites.append(s)
	var overlay := Node2D.new()
	world.add_child(overlay)
	overlay.draw.connect(_draw_diagnostic.bind(overlay))
	overlay.name = "Diagnostic"
	var ui := CanvasLayer.new()
	add_child(ui)
	panel = PanelContainer.new()
	panel.position = Vector2(8,8)
	ui.add_child(panel)
	var rows := VBoxContainer.new()
	panel.add_child(rows)
	var title := Label.new()
	title.text = "V35.76 | LABORATORI GALERIES | sense sales ni boques"
	rows.add_child(title)
	var bar := HBoxContainer.new()
	rows.add_child(bar)
	select = OptionButton.new()
	for p in PIECES:
		select.add_item(p[0])
	bar.add_child(select)
	select.item_selected.connect(_choose)
	for i in range(3):
		var c := CheckButton.new()
		c.text = ["Terra","Paret 1","Paret 2"][i]
		c.button_pressed = true
		bar.add_child(c)
		layer_checks.append(c)
		c.toggled.connect(_layer.bind(i))
	var tools := HBoxContainer.new()
	rows.add_child(tools)
	_button(tools,"Diagnostic",_toggle_diag)
	_button(tools,"Zoom +",func(): _zoom_at(1.25,get_viewport_rect().size*0.5))
	_button(tools,"Zoom -",func(): _zoom_at(0.8,get_viewport_rect().size*0.5))
	_button(tools,"Encaixar",_fit)
	_button(tools,"Laboratori sales V35.74",func(): get_tree().change_scene_to_file("res://scenes/test_p06_lab_v3574.tscn"))
	status = Label.new()
	rows.add_child(status)
	_choose(0)
	get_viewport().size_changed.connect(_fit)

func _button(parent: Control, label: String, action: Callable) -> void:
	var b := Button.new()
	b.text = label
	b.focus_mode = Control.FOCUS_NONE
	parent.add_child(b)
	b.pressed.connect(action)

func _choose(i: int) -> void:
	index = i
	for k in range(3):
		sprites[k].texture = load(BASE+str(PIECES[index][k+1])) as Texture2D
		sprites[k].visible = layer_checks[k].button_pressed
	extent = sprites[0].texture.get_size()
	if index == 2:
		layer_checks[1].text = "Posterior"
		layer_checks[2].text = "Frontal"
	else:
		layer_checks[1].text = "Esquerra"
		layer_checks[2].text = "Dreta"
	status.text = "%s | %d x %d px | escala uniforme | roda: zoom | boto central: moure" % [PIECES[index][0],int(extent.x),int(extent.y)]
	world.get_node("Diagnostic").queue_redraw()
	_fit()

func _layer(on: bool, k: int) -> void:
	sprites[k].visible = on

func _toggle_diag() -> void:
	diagnostics = not diagnostics
	world.get_node("Diagnostic").queue_redraw()

func _draw_diagnostic(overlay: Node2D) -> void:
	if not diagnostics:
		return
	var a: Vector2 = PIECES[index][4]
	var b: Vector2 = PIECES[index][5]
	overlay.draw_line(a,b,Color.LIME_GREEN,2.0)
	overlay.draw_circle(a,5.0,Color.CYAN)
	overlay.draw_circle(b,5.0,Color.ORANGE)
	overlay.draw_rect(Rect2(Vector2.ZERO,extent),Color(1,1,1,0.65),false,1.0)

func _fit() -> void:
	if extent.x <= 0.0 or extent.y <= 0.0:
		return
	var size := get_viewport_rect().size
	var top: float = maxf(120.0,panel.size.y+24.0)
	var usable := Vector2(maxf(1.0,size.x-60.0),maxf(1.0,size.y-top-30.0))
	zoom = clampf(minf(usable.x/extent.x,usable.y/extent.y),0.05,4.0)
	world.scale = Vector2.ONE*zoom
	world.position = Vector2(size.x*0.5,top+usable.y*0.5)-extent*zoom*0.5

func _zoom_at(factor: float, point: Vector2) -> void:
	var local := (point-world.position)/zoom
	zoom = clampf(zoom*factor,0.05,8.0)
	world.scale = Vector2.ONE*zoom
	world.position = point-local*zoom

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_MIDDLE:
		dragging = event.pressed
	if event is InputEventMouseMotion and dragging:
		world.position += event.relative

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_at(1.15,event.position)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_at(1.0/1.15,event.position)
