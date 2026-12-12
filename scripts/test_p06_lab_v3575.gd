extends Node2D
# Laboratory: same P06 renderer, no changes to approved assets or calibration.
const PORTAL = preload("res://scripts/p06_room_portal_v3574.gd")
const CAL = preload("res://scripts/p06_calibration_v3550.gd")
const PATH = "res://assets/biomes/oxidized/rooms/p06_tall_v3523/"
const SAVE = "user://subterra_lab_v3575.json"
const PAIRS = [[0,1],[0,2],[0,3],[1,3],[2,3]]
const POSITIONS = [Vector2(0,0),Vector2(2500,0),Vector2(0,1800),Vector2(2500,1800)]
const G02 = preload("res://scripts/gallery_g02_v3575.gd")
const G01_REFERENCE = preload("res://scripts/gallery_g01_reference_v3575.gd")
var g02
var reference
var walls_on: bool = true
var left_on: bool = true
var right_on: bool = true
var reference_on: bool = true
var rooms: Array = []
var world: Node2D
var overlay: Node2D
var floor_poly: Polygon2D
var controls: Dictionary = {}
var pair_select: OptionButton
var status: Label
var pair_index: int = 0
var angle: float = 0.0
var width_px: float = 170.0
var height_px: float = 180.0
var shift: float = 0.0
var overlap: float = 100.0
var clearance: float = 12.0
var front_extra: float = 24.0
var zoom: float = 1.0
var pan: Vector2 = Vector2.ZERO
var dragging: bool = false
var diagnostic: bool = false
var contours_on: bool = false
var floor_on: bool = true
var backing_on: bool = false
var floor_in_front: bool = false
var pending: bool = false
var extent: Rect2
var floor_texture: Texture2D
var room_size: Vector2

func _ready() -> void:
	world = Node2D.new()
	add_child(world)
	var tex := load(PATH+"P06.png") as Texture2D
	var mask := load(PATH+"P06_floor_mask.png") as Texture2D
	room_size = tex.get_size()
	if ResourceLoader.exists("res://assets/biomes/oxidized/textures/terra_01.png"):
		floor_texture = load("res://assets/biomes/oxidized/textures/terra_01.png") as Texture2D
	if floor_texture == null:
		floor_texture = ImageTexture.create_from_image(tex.get_image().get_region(Rect2i(610,620,300,200)))
	var calibrated: Array[PackedVector2Array] = [CAL.inner_base(),CAL.outer_base(),CAL.inner_top(),CAL.outer_top()]
	var profile: ImageTexture = CAL.make_surface_map(calibrated[0],calibrated[1],calibrated[2],calibrated[3])
	floor_poly = Polygon2D.new()
	floor_poly.texture = floor_texture
	floor_poly.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	floor_poly.color = Color(0.77,0.68,0.62)
	world.add_child(floor_poly)
	g02=G02.new()
	g02.z_index=-1
	world.add_child(g02)
	reference=G01_REFERENCE.new()
	world.add_child(reference)
	reference.setup(tex,mask,floor_texture,profile,calibrated)
	for i in range(4):
		var r = PORTAL.new()
		world.add_child(r)
		r.setup(tex,mask,floor_texture,profile,calibrated)
		rooms.append(r)
	overlay = Node2D.new()
	overlay.z_index = 100
	world.add_child(overlay)
	overlay.draw.connect(_draw_overlay)
	_build_ui()
	pair_select.select(1)
	_select_pair(1)
	_apply()
	get_viewport().size_changed.connect(_layout)

func _build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	var panel := PanelContainer.new()
	ui.add_child(panel)
	panel.position = Vector2(8,8)
	var rows := VBoxContainer.new()
	panel.add_child(rows)
	var title := Label.new()
	title.text = "V35.75 | LABORATORI G02 + G01 | roda: zoom | boto central: moure"
	rows.add_child(title)
	var bar := HBoxContainer.new()
	rows.add_child(bar)
	pair_select = OptionButton.new()
	for name in ["A-B horitzontal","A-C vertical","A-D diagonal","B-D vertical","C-D horitzontal"]:
		pair_select.add_item(name)
	bar.add_child(pair_select)
	pair_select.item_selected.connect(_select_pair)
	_button(bar,"Diagnostic",_toggle_debug)
	_button(bar,"Contorns",_toggle_contours)
	_button(bar,"Terra",_toggle_floor)
	_button(bar,"Farciment antic ON/OFF",_toggle_backing)
	_button(bar,"Ordre terra",_toggle_order)
	var tools := HBoxContainer.new()
	rows.add_child(tools)
	_button(tools,"Zoom +",func(): _zoom_at(1.25,get_viewport_rect().size*0.5))
	_button(tools,"Zoom -",func(): _zoom_at(0.8,get_viewport_rect().size*0.5))
	_button(tools,"Encaixar",_fit)
	_button(tools,"Desar JSON",_save)
	_button(tools,"Carregar JSON",_load_saved)
	_button(tools,"Reiniciar",_reset)
	_button(tools,"Test original 3 sales G01",func(): get_tree().change_scene_to_file("res://scenes/test_p06_gallery_v3570.tscn"))
	var presets := HBoxContainer.new()
	rows.add_child(presets)
	for degrees in [85,90,95,105,115]:
		_button(presets,str(degrees)+" deg",_preset_angle.bind(degrees))
	var sliders := HBoxContainer.new()
	rows.add_child(sliders)
	_slider(sliders,"angle","Angle",0,360,5,angle)
	_slider(sliders,"width","Amplada",80,300,5,width_px)
	_slider(sliders,"height","Alcada",50,300,5,height_px)
	_slider(sliders,"shift","Arc frontal Y",-120,120,2,shift)
	_slider(sliders,"overlap","Solapament",0,240,5,overlap)
	_slider(sliders,"clearance","Marge frontal",0,60,2,clearance)
	var front_row := HBoxContainer.new()
	rows.add_child(front_row)
	_slider(front_row,"front_extra","Roca frontal + px",0,60,2,front_extra)
	_button(front_row,"Original (0)",func(): controls["front_extra"].value=0.0)
	_button(front_row,"+24 px",func(): controls["front_extra"].value=24.0)
	var modules := HBoxContainer.new()
	rows.add_child(modules)
	_button(modules,"G02 parets",_toggle_walls)
	_button(modules,"G02 esquerra",_toggle_left)
	_button(modules,"G02 dreta",_toggle_right)
	_button(modules,"G01 referencia",_toggle_reference)
	status = Label.new()
	rows.add_child(status)

func _button(parent: Control, label: String, action: Callable) -> void:
	var b := Button.new()
	b.text = label
	b.focus_mode = Control.FOCUS_NONE
	parent.add_child(b)
	b.pressed.connect(action)

func _slider(parent: Control,key: String,label: String,lo: float,hi: float,step_value: float,value: float) -> void:
	var col := VBoxContainer.new()
	parent.add_child(col)
	var caption := Label.new()
	col.add_child(caption)
	var s := HSlider.new()
	s.custom_minimum_size.x = 135
	s.min_value=lo
	s.max_value=hi
	s.step=step_value
	s.value=value
	col.add_child(s)
	controls[key]=s
	caption.text=label+" "+str(int(value))
	s.value_changed.connect(_slider_changed.bind(caption,label))

func _read_controls() -> void:
	if controls.size()!=7:
		return
	angle=controls["angle"].value
	width_px=controls["width"].value
	height_px=controls["height"].value
	shift=controls["shift"].value
	overlap=controls["overlap"].value
	clearance=controls["clearance"].value
	front_extra=controls["front_extra"].value

func _request() -> void:
	if not pending:
		pending=true
		call_deferred("_apply")

func _select_pair(index: int) -> void:
	pair_index=index
	var ids: Array = PAIRS[index]
	var delta: Vector2 = POSITIONS[ids[1]]-POSITIONS[ids[0]]
	controls["angle"].value=fposmod(rad_to_deg(delta.angle()),360.0)
	_read_controls()
	_request()

func _apply() -> void:
	pending=false
	var ids: Array=PAIRS[pair_index]
	var a=rooms[ids[0]]
	var b=rooms[ids[1]]
	var axis := Vector2.RIGHT.rotated(deg_to_rad(angle))
	for i in range(4):
		var r=rooms[i]
		r.position=POSITIONS[i]
		r.visible=not reference_on or i==ids[0] or i==ids[1]
		r.enabled=(i==ids[0] or i==ids[1])
		if not r.enabled:
			r.material_cut.set_shader_parameter("enabled",false)
			r.backing.hide()
	for r in [a,b]:
		r.lab_shift=shift
		r.lab_clearance=clearance
		r.frontal_extra_height=front_extra
		r.configure(angle if r==a else fposmod(angle+180.0,360.0),width_px,height_px,diagnostic)
		r.show_interior_lining=backing_on
		r.backing.visible=backing_on and not diagnostic
	var distance: float = maxf(1800.0,(POSITIONS[ids[1]]-POSITIONS[ids[0]]).length())
	b.position=a.position+a.threshold+axis*distance-b.threshold
	var start: Vector2=a.position+a.threshold+axis*(minf(a.edge_a,a.edge_b)-overlap)
	var finish: Vector2=b.position+b.threshold-axis*(minf(b.edge_a,b.edge_b)-overlap)
	var side := Vector2(-axis.y,axis.x)*width_px*0.5
	var polygon := PackedVector2Array([start-side,finish-side,finish+side,start+side])
	floor_poly.polygon=polygon
	var uv := PackedVector2Array()
	for p in polygon:
		uv.append(p)
	floor_poly.uv=uv
	floor_poly.visible=floor_on
	floor_poly.z_index=20 if floor_in_front else -1
	g02.configure(start,finish,width_px,left_on,right_on)
	g02.visible=walls_on and absf(axis.y)>0.90
	g02.z_index=-1
	extent=Rect2(a.position,room_size)
	for r in rooms:
		if r.visible:
			extent=extent.merge(Rect2(r.position,room_size))
	reference.visible=reference_on
	if reference_on:
		reference.configure(diagnostic)
		reference.position=Vector2(extent.end.x+250.0,extent.position.y+maxf(0.0,(extent.size.y-reference.bounds.size.y)*0.5))
		extent=extent.merge(Rect2(reference.position+reference.bounds.position,reference.bounds.size))
	extent=extent.grow(80.0)
	status.text="Connexio %s | angle %d | amplada %d | alcada %d | terra %s | farciment antic %s | ordre %s" % [pair_select.get_item_text(pair_index),angle,width_px,height_px,"ON" if floor_on else "OFF","ON" if backing_on else "OFF","davant" if floor_in_front else "darrere"]
	_layout()
	overlay.queue_redraw()

func _draw_overlay() -> void:
	for i in range(4):
		var r=rooms[i]
		if not r.visible:
			continue
		overlay.draw_string(ThemeDB.fallback_font,r.position+Vector2(50,65),["A","B","C","D"][i],HORIZONTAL_ALIGNMENT_LEFT,-1,50,Color.WHITE)
		if contours_on:
			var colors=[Color.CYAN,Color.ORANGE,Color.VIOLET,Color.GREEN]
			for j in range(4):
				var pts := PackedVector2Array()
				for p in r.contours[j]:
					pts.append(r.position+p)
				pts.append(pts[0])
				overlay.draw_polyline(pts,colors[j],4.0,true)
		if diagnostic and r.enabled:
			var p: Vector2=r.position+r.threshold
			var q: Vector2=r.position+(r.outer_a+r.outer_b)*0.5
			overlay.draw_line(p-r.direction*180,q+r.direction*180,Color.GREEN,4.0)
			overlay.draw_circle(p,9,Color.CYAN)
			overlay.draw_circle(q,9,Color.ORANGE)
	if diagnostic and floor_on:
		var pts: PackedVector2Array=floor_poly.polygon.duplicate()
		pts.append(pts[0])
		overlay.draw_polyline(pts,Color.WHITE,4.0,true)

func _layout() -> void:
	var vp := get_viewport_rect().size
	var area := Vector2(maxf(100,vp.x-40),maxf(100,vp.y-330))
	var s: float=minf(area.x/extent.size.x,area.y/extent.size.y)*zoom
	world.scale=Vector2.ONE*s
	world.position=Vector2(20,310)+(area-extent.size*s)*0.5-extent.position*s+pan

func _zoom_at(factor: float,point: Vector2) -> void:
	var local := world.to_local(point)
	zoom=clampf(zoom*factor,0.5,8.0)
	_layout()
	pan+=point-world.to_global(local)
	_layout()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_zoom_at(1.2,event.position)
		elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_zoom_at(1.0/1.2,event.position)
		elif event.button_index==MOUSE_BUTTON_MIDDLE:
			dragging=event.pressed
	elif event is InputEventMouseMotion and dragging:
		pan+=event.relative
		_layout()

func _save() -> void:
	var data := {"schema":1,"pair":pair_index,"parameters":{},"floor":floor_on,"backing":backing_on,"front":floor_in_front}
	for key in controls:
		data["parameters"][key]=controls[key].value
	var f := FileAccess.open(SAVE,FileAccess.WRITE)
	if f==null:
		status.text="Error desant "+SAVE
		return
	f.store_string(JSON.stringify(data,"\t"))
	status.text="Desat: "+ProjectSettings.globalize_path(SAVE)

func _load_saved() -> void:
	var source: String = SAVE
	if not FileAccess.file_exists(source):
		source = "user://subterra_lab_v3574.json"
	if not FileAccess.file_exists(source):
		status.text="No hi ha cap JSON desat"
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(source))
	if not data is Dictionary or not data.get("parameters",{}) is Dictionary:
		status.text="JSON invalid"
		return
	pair_index=clampi(int(data.get("pair",0)),0,PAIRS.size()-1)
	pair_select.select(pair_index)
	for key in controls:
		if data["parameters"].has(key):
			controls[key].value=float(data["parameters"][key])
	floor_on=bool(data.get("floor",true))
	backing_on=bool(data.get("backing",false))
	floor_in_front=bool(data.get("front",false))
	_read_controls()
	_request()

func _reset() -> void:
	pair_select.select(0)
	pair_index=0
	var defaults={"angle":0,"width":170,"height":180,"shift":0,"overlap":100,"clearance":12,"front_extra":24}
	for key in defaults:
		controls[key].value=defaults[key]
	floor_on=true
	backing_on=false
	floor_in_front=false
	_read_controls()
	_request()

func _slider_changed(v: float, caption: Label, label: String) -> void:
	caption.text=label+" "+str(int(v))
	_read_controls()
	_request()

func _toggle_debug() -> void:
	diagnostic=not diagnostic
	_request()

func _toggle_contours() -> void:
	contours_on=not contours_on
	overlay.queue_redraw()

func _toggle_floor() -> void:
	floor_on=not floor_on
	_request()

func _toggle_backing() -> void:
	backing_on=not backing_on
	_request()

func _toggle_order() -> void:
	floor_in_front=not floor_in_front
	_request()

func _fit() -> void:
	zoom=1.0
	pan=Vector2.ZERO
	_layout()

func _preset_angle(degrees: int) -> void:
	pair_index=1
	pair_select.select(1)
	controls["angle"].value=float(degrees)
	_read_controls()
	_request()

func _toggle_walls() -> void:
	walls_on=not walls_on
	_request()

func _toggle_left() -> void:
	left_on=not left_on
	_request()

func _toggle_right() -> void:
	right_on=not right_on
	_request()

func _toggle_reference() -> void:
	reference_on=not reference_on
	_request()
