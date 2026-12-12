extends Node2D
# Independent 2.5D geometry lab; no room/portal resources are modified.
const BASE = "res://assets/biomes/oxidized/galleries/"
const ART_SHADER = preload("res://shaders/gallery_art_v3578.gdshader")
# The three source graphics are never tiled or rotated upside down.
# Source references: [angle, floor, negative wall, positive wall, start, end,
# transverse vector, floor limits, outer limits, side swap, projected wall extras].
const ART = [
	[0.0,"G01_horizontal_floor.png","G01_horizontal_back.png","G01_horizontal_front.png",Vector2(0,286),Vector2(944,286),Vector2(0,1),Vector2(-39,42),Vector2(-286,109),false,Vector2(198,53)],
	[71.15,"G03_diagonal_floor.png","G03_diagonal_right.png","G03_diagonal_left.png",Vector2(164,0),Vector2(362,580),Vector2(-1.0566,0),Vector2(-54.8,54.2),Vector2(-97,129),false,Vector2(60,77)],
	[90.0,"G02_v3580_floor.png","G02_v3580_right.png","G02_v3580_left.png",Vector2(160,0),Vector2(160,580),Vector2(-1.0566,0),Vector2(-54.8,54.2),Vector2(-97,129),false,Vector2(60,77)],
	[108.85,"G03_diagonal_floor.png","G03_diagonal_right.png","G03_diagonal_left.png",Vector2(164,0),Vector2(362,580),Vector2(-1.0566,0),Vector2(-54.8,54.2),Vector2(-97,129),true,Vector2(77,60)],
	[180.0,"G01_horizontal_floor.png","G01_horizontal_back.png","G01_horizontal_front.png",Vector2(944,286),Vector2(0,286),Vector2(0,1),Vector2(-39,42),Vector2(-286,109),true,Vector2(53,198)]
]
var art_material: ShaderMaterial
var art_quad: Polygon2D
var texture_cache: Dictionary = {}
var art_lock: int = -1
var source_choice: OptionButton

const SAVE_PATH = "user://gallery_lab_v3580.json"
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
	art_material = ShaderMaterial.new()
	art_material.shader = ART_SHADER
	art_quad = Polygon2D.new()
	art_quad.material = art_material
	mesh.add_child(art_quad)

	var ui := CanvasLayer.new()
	add_child(ui)
	panel = PanelContainer.new()
	panel.position = Vector2(8,8)
	ui.add_child(panel)
	var rows := VBoxContainer.new()
	panel.add_child(rows)
	var title := Label.new()
	title.text = "V35.80 | LAB GALERIES - ART ORIGINAL | sense sales ni boques"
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
	source_choice = OptionButton.new()
	for option_name in ["Art automatic","G01 fix","G03 fix","G02 fix","G03 mirall fix"]:
		source_choice.add_item(option_name)
	source_choice.focus_mode = Control.FOCUS_NONE
	bar.add_child(source_choice)
	source_choice.item_selected.connect(_choose_art)

	_button(bar,"Encaixar",_fit)
	_button(bar,"Zoom +",func(): _zoom_at(1.25,get_viewport_rect().size*0.5))
	_button(bar,"Zoom -",func(): _zoom_at(0.8,get_viewport_rect().size*0.5))
	var tools := HBoxContainer.new()
	rows.add_child(tools)
	for a in [0,45,70,80,85,90,95,100,115,180,265,270,275]:
		_button(tools,str(a)+"°",_set_value.bind(float(a),"angle"))
	_button(tools,"Pendent 0",_set_value.bind(0.0,"slope"))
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

func _choose_art(index: int) -> void:
	art_lock = index - 1
	_rebuild()

func _art_texture(file_name: String) -> Texture2D:
	if not texture_cache.has(file_name):
		texture_cache[file_name] = load(BASE + file_name) as Texture2D
	return texture_cache[file_name] as Texture2D

func _bind_reference(index: int, suffix: String) -> void:
	var ref: Array = ART[index]
	var floor_tex: Texture2D = _art_texture(str(ref[1]))
	art_material.set_shader_parameter("floor_"+suffix,floor_tex)
	art_material.set_shader_parameter("negative_"+suffix,_art_texture(str(ref[2])))
	art_material.set_shader_parameter("positive_"+suffix,_art_texture(str(ref[3])))
	art_material.set_shader_parameter("size_"+suffix,floor_tex.get_size())
	art_material.set_shader_parameter("start_"+suffix,ref[4])
	art_material.set_shader_parameter("end_"+suffix,ref[5])
	art_material.set_shader_parameter("cross_"+suffix,ref[6])
	art_material.set_shader_parameter("floor_limits_"+suffix,ref[7])
	art_material.set_shader_parameter("outer_limits_"+suffix,ref[8])
	art_material.set_shader_parameter("swap_"+suffix,ref[9])

func _rebuild() -> void:
	var angle: float = fposmod(float(values["angle"]),360.0)
	var theta: float = deg_to_rad(angle)
	var slope: float = deg_to_rad(float(values["slope"]))
	var length: float = values["length"]
	var w: float = values["width"]
	var h: float = values["height"]
	var axis := Vector2(cos(theta),sin(theta))
	var side := Vector2(-axis.y,axis.x)
	var delta := axis*length*cos(slope) + Vector2.UP*length*sin(slope)*0.45
	# Keep source art upright when changing the direction of travel by 180 degrees.
	var reverse: bool = angle >= 180.0
	var canonical_angle: float = fposmod(angle,180.0)
	var direction: float = -1.0 if reverse else 1.0
	var canonical_delta: Vector2 = delta*direction
	var canonical_side: Vector2 = side*direction
	# Near vertical, retain horizontal art cross sections rather than rotating them.
	# Direction and slope still control the actual endpoints continuously.
	var vertical_weight: float = smoothstep(70.0,85.0,canonical_angle)*(1.0-smoothstep(95.0,115.0,canonical_angle))
	if art_lock < 0:
		canonical_side = canonical_side.lerp(Vector2.LEFT,vertical_weight)
	side = canonical_side*direction
	var a := -delta*0.5
	var b := delta*0.5
	var half := side*w*0.5
	endpoints = PackedVector2Array([a,b,a-half,b-half,a+half,b+half])
	var i0: int = 0
	var i1: int = 1
	for i in range(ART.size()-1):
		if canonical_angle <= float(ART[i+1][0]):
			i0 = i
			i1 = i+1
			break
	var lo: float = float(ART[i0][0])
	var hi: float = float(ART[i1][0])
	var t: float = clampf((canonical_angle-lo)/(hi-lo),0.0,1.0)
	var geometric_mix: float = smoothstep(0.0,1.0,t)
	var mix_art: float = smoothstep(0.30,0.70,t)
	var extra0: Vector2 = ART[i0][10]
	var extra1: Vector2 = ART[i1][10]
	var extra: Vector2 = extra0.lerp(extra1,geometric_mix)*(h/120.0)
	# In the vertical band use the native G02, never a double contour from G03.
	if art_lock < 0 and vertical_weight > 0.0:
		var diagonal_index: int = 1 if canonical_angle <= 90.0 else 3
		i0 = diagonal_index
		i1 = 2
		mix_art = vertical_weight
		extra = extra.lerp(Vector2(60.0,77.0)*(h/120.0),vertical_weight)
		if vertical_weight >= 0.99999:
			i0 = 2
			i1 = 2
			mix_art = 0.0
	# Locking a reference is a diagnostic only; the geometry remains continuous.
	if art_lock >= 0:
		i0 = art_lock
		i1 = art_lock
		mix_art = 0.0
	_bind_reference(i0,"a")
	_bind_reference(i1,"b")
	art_material.set_shader_parameter("art_mix",mix_art)
	art_material.set_shader_parameter("width_px",w)
	art_material.set_shader_parameter("extra_px",extra)
	art_material.set_shader_parameter("show_floor",layers[0])
	art_material.set_shader_parameter("show_negative",layers[2] if reverse else layers[1])
	art_material.set_shader_parameter("show_positive",layers[1] if reverse else layers[2])
	art_material.set_shader_parameter("positive_in_front",canonical_side.y >= 0.0)
	# A single quad, sampled in local projected coordinates. No repeated UVs.
	var lower: float = -w*0.5-extra.x
	var upper: float = w*0.5+extra.y
	var p0: Vector2 = -canonical_delta*0.5+canonical_side*lower
	var p1: Vector2 = canonical_delta*0.5+canonical_side*lower
	var p2: Vector2 = canonical_delta*0.5+canonical_side*upper
	var p3: Vector2 = -canonical_delta*0.5+canonical_side*upper
	art_quad.polygon = PackedVector2Array([p0,p1,p2,p3])
	# The shader derives its local coordinates from the vertex position.
	art_material.set_shader_parameter("delta_px",canonical_delta)
	art_material.set_shader_parameter("side_px",canonical_side)
	bounds = Rect2(p0,Vector2.ZERO).expand(p1).expand(p2).expand(p3)
	status.text = "Angle %d° | Pendent %d° | %d x %d px | Art %d° / %d° | Vertical %d%%" % [angle,values["slope"],w,length,ART[i0][0],ART[i1][0],roundi(vertical_weight*100.0) if art_lock < 0 else 0]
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
	var path: String = SAVE_PATH
	if not FileAccess.file_exists(path):
		path = "user://gallery_lab_v3579.json"
	if not FileAccess.file_exists(path):
		path = "user://gallery_lab_v3578.json"
	if not FileAccess.file_exists(path):
		path = "user://gallery_lab_v3577.json"
	if not FileAccess.file_exists(path):
		status.text = "No hi ha JSON desat"
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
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
