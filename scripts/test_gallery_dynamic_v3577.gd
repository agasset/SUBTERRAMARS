extends Node2D
# Independent 2.5D geometry lab; no room/portal resources are modified.
const BASE = "res://assets/biomes/oxidized/galleries/"
const FLOOR = preload("res://assets/biomes/oxidized/galleries/lab3577_floor.png")
const WALL = preload("res://assets/biomes/oxidized/galleries/lab3577_wall.png")
const CAP = preload("res://assets/biomes/oxidized/galleries/lab3577_cap.png")
const SAVE_PATH = "user://gallery_lab_v3577.json"
var world: Node2D
var mesh: Node2D
var diag: Node2D
var panel: PanelContainer
var status: Label
var sliders: Dictionary = {}
var labels: Dictionary = {}
var values: Dictionary = {"angle":90.0,"slope":0.0,"width":170.0,"length":700.0,"height":120.0}
var layers: Array[bool] = [true,true,true]
var zoom: float = 1.0
var dragging: bool = false
var diagnostics: bool = false
var bounds := Rect2()
var endpoints := PackedVector2Array()

func _ready() -> void:
	world = Node2D.new()
	add_child(world)
	mesh = Node2D.new()
	world.add_child(mesh)
	diag = Node2D.new()
	world.add_child(diag)
	diag.draw.connect(_draw_diag)
	var ui := CanvasLayer.new()
	add_child(ui)
	panel = PanelContainer.new()
	panel.position = Vector2(8,8)
	ui.add_child(panel)
	var rows := VBoxContainer.new()
	panel.add_child(rows)
	var title := Label.new()
	title.text = "V35.77 | LAB GALERIES 2.5D | sense sales ni boques"
	rows.add_child(title)
	var bar := HBoxContainer.new()
	rows.add_child(bar)
	for i in range(3):
		var c := CheckButton.new()
		c.text = ["Terra","Esquerra","Dreta"][i]
		c.button_pressed = true
		c.focus_mode = Control.FOCUS_NONE
		bar.add_child(c)
		c.toggled.connect(_layer.bind(i))
	_button(bar,"Diagnostic",_toggle_diag)
	_button(bar,"Encaixar",_fit)
	_button(bar,"Zoom +",func(): _zoom_at(1.25,get_viewport_rect().size*0.5))
	_button(bar,"Zoom -",func(): _zoom_at(0.8,get_viewport_rect().size*0.5))
	var tools := HBoxContainer.new()
	rows.add_child(tools)
	for a in [0,45,85,90,95,115,180,270]:
		_button(tools,str(a)+"°",_set_value.bind(float(a),"angle"))
	_button(tools,"Desar JSON",_save)
	_button(tools,"Carregar JSON",_load_config)
	_button(tools,"V35.76",func(): get_tree().change_scene_to_file("res://scenes/test_g02_gallery_only.tscn"))
	_button(tools,"Sales V35.74",func(): get_tree().change_scene_to_file("res://scenes/test_p06_lab_v3574.tscn"))
	var controls := HBoxContainer.new()
	rows.add_child(controls)
	_control(controls,"angle","Angle",0,360,1)
	_control(controls,"slope","Inclinacio",-45,45,1)
	_control(controls,"width","Amplada",80,300,5)
	_control(controls,"length","Longitud",200,1500,10)
	_control(controls,"height","Alcada",50,300,5)
	status = Label.new()
	rows.add_child(status)
	_rebuild()
	_fit.call_deferred()
	get_viewport().size_changed.connect(_fit)

func _button(parent: Control, label: String, action: Callable) -> void:
	var b := Button.new()
	b.text = label
	b.focus_mode = Control.FOCUS_NONE
	parent.add_child(b)
	b.pressed.connect(action)

func _control(parent: Control,key: String,caption: String,lo: float,hi: float,step: float) -> void:
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 150
	parent.add_child(col)
	var label := Label.new()
	col.add_child(label)
	labels[key] = label
	label.set_meta("caption",caption)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = values[key]
	s.focus_mode = Control.FOCUS_NONE
	col.add_child(s)
	sliders[key] = s
	s.value_changed.connect(_set_value.bind(key))
	_update_label(key)

func _update_label(key: String) -> void:
	var label: Label = labels[key]
	label.text = "%s %d" % [label.get_meta("caption"),int(values[key])]

func _set_value(v: float,key: String) -> void:
	var s: HSlider = sliders[key]
	values[key] = clampf(v,s.min_value,s.max_value)
	s.set_value_no_signal(values[key])
	_update_label(key)
	_rebuild()

func _layer(on: bool,i: int) -> void:
	layers[i] = on
	_rebuild()

func _toggle_diag() -> void:
	diagnostics = not diagnostics
	diag.queue_redraw()

func _quad(p: PackedVector2Array,uv: PackedVector2Array,tex: Texture2D,tint: Color) -> void:
	# A single continuous textured surface; UVs in texture pixels.
	if absf((p[1]-p[0]).cross(p[3]-p[0])) < 0.01:
		return
	var poly := Polygon2D.new()
	poly.polygon = p
	poly.uv = uv
	poly.texture = tex
	poly.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	poly.color = tint
	mesh.add_child(poly)

func _surface(a: Vector2,b: Vector2,c: Vector2,d: Vector2,tex: Texture2D,u: float,v: float,tint: Color) -> void:
	_quad(PackedVector2Array([a,b,c,d]),PackedVector2Array([Vector2.ZERO,Vector2(u,0),Vector2(u,v),Vector2(0,v)]),tex,tint)

func _rebuild() -> void:
	for child in mesh.get_children():
		mesh.remove_child(child)
		child.queue_free()
	var theta := deg_to_rad(float(values["angle"]))
	var slope := deg_to_rad(float(values["slope"]))
	var length: float = values["length"]
	var w: float = values["width"]
	var h: float = values["height"]
	var axis := Vector2(cos(theta),sin(theta))
	var side := Vector2(-axis.y,axis.x)
	# Slope changes elevation along the longitudinal axis, not wall orientation.
	var delta := axis*length*cos(slope) + Vector2.UP*length*sin(slope)*0.45
	var a := -delta*0.5
	var b := delta*0.5
	var half := side*w*0.5
	var a0 := a-half
	var b0 := b-half
	var a1 := a+half
	var b1 := b+half
	endpoints = PackedVector2Array([a,b,a0,b0,a1,b1])
	var far_index := 0 if side.y >= 0.0 else 1
	# Draw distant wall, floor, then foreground wall. Near wall is cut away
	# progressively as viewed broadside; at vertical both walls remain symmetric.
	for pass_index in range(3):
		if pass_index == 1:
			if layers[0]:
				_surface(a0,b0,b1,a1,FLOOR,length*0.8,w*1.1,Color.WHITE)
			continue
		var idx := far_index if pass_index == 0 else 1-far_index
		if not layers[idx+1]:
			continue
		var sign_side := -1.0 if idx == 0 else 1.0
		var p := a+half*sign_side
		var q := b+half*sign_side
		var outward := side*sign_side
		var near_factor := absf(side.y) if pass_index == 2 else 0.0
		var wall_h := h*lerpf(1.0,0.28,near_factor)
		var thickness := maxf(18.0,w*0.24)
		var top_offset := Vector2.UP*wall_h + outward*thickness*0.45
		var r := p+top_offset
		var s := q+top_offset
		var r2 := r+outward*thickness
		var s2 := s+outward*thickness
		_surface(r2,s2,q+outward*thickness,p+outward*thickness,WALL,length*0.85,wall_h,Color(0.65,0.58,0.53))
		_surface(p,q,s,r,WALL,length*0.85,wall_h*1.1,Color(0.85,0.78,0.72) if pass_index == 2 else Color.WHITE)
		_surface(r,s,s2,r2,CAP,length*0.85,thickness*1.3,Color.WHITE)
		# End faces close rock thickness only, leaving passage open.
		_surface(p,r,r2,p+outward*thickness,WALL,wall_h,thickness,Color(0.7,0.64,0.58))
		_surface(q,s,s2,q+outward*thickness,WALL,wall_h,thickness,Color(0.7,0.64,0.58))
	bounds = Rect2(a,Vector2.ZERO).expand(b)
	for child in mesh.get_children():
		var poly := child as Polygon2D
		for point in poly.polygon:
			bounds = bounds.expand(point)
	status.text = "Angle %d° | Pendent %d° | %d x %d px | roda: zoom | boto central: moure" % [values["angle"],values["slope"],w,length]
	diag.queue_redraw()

func _draw_diag() -> void:
	if not diagnostics or endpoints.size() < 6:
		return
	diag.draw_line(endpoints[0],endpoints[1],Color.LIME_GREEN,2)
	diag.draw_line(endpoints[2],endpoints[3],Color.CYAN,2)
	diag.draw_line(endpoints[4],endpoints[5],Color.ORANGE,2)
	diag.draw_circle(endpoints[0],5,Color.CYAN)
	diag.draw_circle(endpoints[1],5,Color.ORANGE)

func _fit() -> void:
	var size := get_viewport_rect().size
	var top := maxf(160.0,panel.size.y+25.0)
	var usable := Vector2(maxf(1.0,size.x-60),maxf(1.0,size.y-top-30))
	zoom = clampf(minf(usable.x/maxf(1,bounds.size.x),usable.y/maxf(1,bounds.size.y)),0.25,4.0)
	world.scale = Vector2.ONE*zoom
	world.position = Vector2(size.x*0.5,top+usable.y*0.5)-bounds.get_center()*zoom

func _zoom_at(factor: float,point: Vector2) -> void:
	var local := (point-world.position)/zoom
	zoom = clampf(zoom*factor,0.25,4.0)
	world.scale = Vector2.ONE*zoom
	world.position = point-local*zoom

func _save() -> void:
	var f := FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if f == null:
		status.text = "Error desant JSON"
		return
	f.store_string(JSON.stringify(values,"\t"))
	status.text = "Desat: "+SAVE_PATH

func _load_config() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		status.text = "No hi ha JSON desat"
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not data is Dictionary:
		status.text = "JSON invalid"
		return
	for key in values.keys():
		if data.has(key) and (data[key] is float or data[key] is int):
			_set_value(float(data[key]),key)
	_fit()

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
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_LEFT: _set_value(fposmod(float(values["angle"])-5.0,360.0),"angle")
			KEY_RIGHT: _set_value(fposmod(float(values["angle"])+5.0,360.0),"angle")
			KEY_UP: _set_value(float(values["slope"])+5.0,"slope")
			KEY_DOWN: _set_value(float(values["slope"])-5.0,"slope")
