extends Node2D
# Laboratory: same P06 renderer, no changes to approved assets or calibration.
const PORTAL = preload("res://scripts/p06_room_portal_v3574.gd")
const CAL = preload("res://scripts/p06_calibration_v3550.gd")
const PATH = "res://assets/biomes/oxidized/rooms/p06_tall_v3523/"
const SAVE = "user://subterra_lab_v3584.json"
const PAIRS = [[0,1],[0,2],[0,3],[1,3],[2,3]]
const POSITIONS = [Vector2(0,0),Vector2(2500,0),Vector2(0,1800),Vector2(2500,1800)]
var rooms: Array = []
var arch: Polygon2D
var arch_on: bool = true
var exterior_face: bool = false
var arch_points := PackedVector2Array()
var world: Node2D
var overlay: Node2D
var floor_poly: Polygon2D
var controls: Dictionary = {}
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
	for i in range(1):
		var r = PORTAL.new()
		world.add_child(r)
		r.setup(tex,mask,floor_texture,profile,calibrated)
		rooms.append(r)
	arch = Polygon2D.new()
	arch.texture = preload("res://assets/biomes/oxidized/portals/b01_v3584.png")
	arch.z_index = 10
	world.add_child(arch)
	overlay = Node2D.new()
	overlay.z_index = 100
	world.add_child(overlay)
	overlay.draw.connect(_draw_overlay)
	_build_ui()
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
	title.text = "V35.84 | BOCA AILLADA P06 | roda: zoom | boto central: moure"
	rows.add_child(title)
	var bar := HBoxContainer.new()
	rows.add_child(bar)
	_button(bar,"Arc ON/OFF",_toggle_arch)
	_button(bar,"Cara interior/exterior",_toggle_face)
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
	_button(tools,"Sales V35.74",func(): get_tree().change_scene_to_file("res://scenes/test_p06_lab_v3574.tscn"))
	var presets := HBoxContainer.new()
	rows.add_child(presets)
	for degrees in [0,45,68,85,90,95,115,135,180,225,270,315]:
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

func _apply() -> void:
	pending=false
	var r=rooms[0]
	r.position=Vector2.ZERO
	r.lab_shift=shift
	r.lab_clearance=clearance
	r.frontal_extra_height=front_extra
	r.show_interior_lining=backing_on
	r.configure(angle,width_px,height_px,diagnostic)
	var axis: Vector2=r.direction
	var start: Vector2=r.threshold+axis*(minf(r.edge_a,r.edge_b)-overlap)
	var finish: Vector2=(r.outer_a+r.outer_b)*0.5+axis*500.0
	var side: Vector2=r.tangent*width_px*0.5
	var polygon := PackedVector2Array([start-side,finish-side,finish+side,start+side])
	floor_poly.polygon=polygon
	floor_poly.uv=polygon.duplicate()
	floor_poly.visible=floor_on
	floor_poly.z_index=20 if floor_in_front else -1
	_update_arch(r)
	extent=Rect2(Vector2.ZERO,room_size)
	for pt in polygon:
		extent=extent.expand(pt)
	for pt in arch.polygon:
		extent=extent.expand(pt)
	extent=extent.grow(80.0)
	status.text="Angle %d | boca %d x %d | cara %s | arc %s" % [angle,width_px,height_px,"exterior" if exterior_face or r.cutaway else "interior","ON" if arch_on else "OFF"]
	_layout()
	overlay.queue_redraw()

func _update_arch(r) -> void:
	# Fit the source aperture, not the sprite bounding box.
	# Measured opening feet in source art: (300,960) and (950,960).
	# The crown is at y=420. The vertical axis always remains screen-up.
	var a: Vector2=r.last_ground_a
	var b: Vector2=r.last_ground_b
	var outer: bool=exterior_face or r.cutaway
	if outer:
		a=r.outer_a
		b=r.outer_b
	if a.x>b.x:
		var temp: Vector2=a
		a=b
		b=temp
	var center: Vector2=(a+b)*0.5
	var chord: Vector2=b-a
	var side_mix: float=1.0-smoothstep(0.20,0.78,absf(r.direction.y))
	# Follow the projected span used by the legacy shader on rear/side faces.
	var span: float=maxf(absf(chord.x),4.0)
	if not r.cutaway:
		span=lerpf(maxf(span,12.0),width_px*0.675,side_mix)
	var h: float=height_px*lerpf(1.0,0.82,side_mix)
	if r.cutaway:
		# Foreground wall clearance is measured from the existing calibration.
		var top: float=r._front_y_at_x(r.contours[2],center.x)
		var base: float=r._front_y_at_x(r.contours[1],center.x)
		h=minf(height_px,maxf(12.0,base-top+front_extra-clearance))
	var horizontal: Vector2=Vector2(span,chord.y)/650.0
	var vertical: Vector2=Vector2(0,h/540.0)
	var origin: Vector2=center-horizontal*625.0-vertical*960.0
	var corners:=PackedVector2Array()
	var uv:=PackedVector2Array([Vector2(0,0),Vector2(1254,0),Vector2(1254,1254),Vector2(0,1254)])
	for pt in uv:
		corners.append(origin+horizontal*pt.x+vertical*pt.y)
	arch.polygon=corners
	arch.uv=uv
	arch.visible=arch_on and not diagnostic
	arch_points=PackedVector2Array([center-horizontal*325.0,center+horizontal*325.0,center-Vector2(0,h)])

func _toggle_arch() -> void:
	arch_on=not arch_on
	_request()

func _toggle_face() -> void:
	exterior_face=not exterior_face
	_request()

func _draw_overlay() -> void:
	for i in range(1):
		var r=rooms[i]
		overlay.draw_string(ThemeDB.fallback_font,r.position+Vector2(50,65),"P06",HORIZONTAL_ALIGNMENT_LEFT,-1,50,Color.WHITE)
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
	if diagnostic and arch_points.size()==3:
		overlay.draw_line(arch_points[0],arch_points[1],Color.YELLOW,5.0)
		for pt in arch_points:
			overlay.draw_circle(pt,10,Color.MAGENTA)
	if diagnostic and floor_on:
		var pts: PackedVector2Array=floor_poly.polygon.duplicate()
		pts.append(pts[0])
		overlay.draw_polyline(pts,Color.WHITE,4.0,true)

func _layout() -> void:
	var vp := get_viewport_rect().size
	var area := Vector2(maxf(100,vp.x-40),maxf(100,vp.y-290))
	var s: float=minf(area.x/extent.size.x,area.y/extent.size.y)*zoom
	world.scale=Vector2.ONE*s
	world.position=Vector2(20,270)+(area-extent.size*s)*0.5-extent.position*s+pan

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
	for key in controls:
		if data["parameters"].has(key):
			controls[key].value=float(data["parameters"][key])
	floor_on=bool(data.get("floor",true))
	backing_on=source==SAVE and bool(data.get("backing",false))
	floor_in_front=source==SAVE and bool(data.get("front",false))
	_read_controls()
	_request()

func _reset() -> void:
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
	controls["angle"].value=float(degrees)
	_read_controls()
	_request()
