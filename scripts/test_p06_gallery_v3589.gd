extends Node2D
# Laboratory: same P06 renderer, no changes to approved assets or calibration.
const GALLERY = preload("res://scripts/gallery_connection_v3582.gd")
const PORTAL = preload("res://scripts/p06_room_portal_v3574.gd")
const CAL = preload("res://scripts/p06_calibration_v3550.gd")
const PATH = "res://assets/biomes/oxidized/rooms/p06_tall_v3523/"
const SAVE = "user://subterra_lab_v3589.json"
const PAIRS = [[0,1],[0,2],[0,3],[1,3],[2,3]]
const POSITIONS = [Vector2(0,0),Vector2(2500,0),Vector2(0,1800),Vector2(2500,1800)]
const COVER = preload("res://scripts/covered_gallery.gd")
const CUT = preload("res://shaders/scenery_cutaway.gdshader")
const ROCK = preload("res://assets/biomes/oxidized/textures/coberta_01.png")
const MOUTH_SPRITE_AXES := preload("res://scripts/mouth_sprite_directions.gd").AXES
const MOUTH_PATH := "res://assets/sprites/gallery_entrances/oxidized/variants/"
const MOUTH_SAVE := "user://subterra_mouth_calibration_v3589.json"
const MOUTH_DEFAULTS := {"scale":1.0,"x":0.0,"y":0.0,"depth":0.0,"width":1.0,"height":1.0,"entry":0.0,"roof":0.0}
var mouth_cal: Dictionary = {}
var mouth_overrides: Dictionary = {}
var edit_room := 0
var edit_room_select: OptionButton
var variant_select: OptionButton
var cal_fields: Dictionary = {}
var cal_status: Label
var cal_refreshing := false
var mouth_nodes: Array[Sprite2D] = []
var mouths_on := true
var mouth_scale := 1.0
var mouth_depth := 0.0
var mouth_y := 0.0
const UNIT := 10.0
const PROJ := 0.57
var roof_on := true
var walking := false
var travel := 0.5
var roof_nodes: Array[Sprite2D] = []
var roof_views: Array[SubViewport] = []
var player: Node2D
var route_a := Vector2.ZERO
var route_b := Vector2.ZERO
var roof_start_t := 0.0
var roof_end_t := 1.0
var rooms: Array = []
var gallery
var reference_gallery
var slope: float = 0.0
var length_px: float = 700.0
var wall_height: float = 120.0
var gallery_left: bool = true
var gallery_right: bool = true
var reference_on: bool = true
var ref_ids: Array = []
var ref_start: Vector2
var ref_finish: Vector2
var world: Node2D
var overlay: Node2D
var floor_poly: Polygon2D
var controls: Dictionary = {}
var pair_select: OptionButton
var status: Label
var pair_index: int = 1
var angle: float = 90.0
var width_px: float = 170.0
var height_px: float = 180.0
var shift: float = 0.0
var overlap: float = 0.0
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
	gallery = GALLERY.new()
	world.add_child(gallery)
	reference_gallery = GALLERY.new()
	world.add_child(reference_gallery)
	for i in range(4):
		var r = PORTAL.new()
		world.add_child(r)
		r.setup(tex,mask,floor_texture,profile,calibrated)
		rooms.append(r)
	overlay = Node2D.new()
	overlay.z_index = 100
	world.add_child(overlay)
	overlay.draw.connect(_draw_overlay)
	player = Node2D.new()
	player.z_index = 5
	world.add_child(player)
	player.draw.connect(func():
		player.draw_circle(Vector2.ZERO, 12.0, Color("75e5ff"))
		player.draw_arc(Vector2.ZERO, 16.0, 0.0, TAU, 32, Color.WHITE, 2.0)
	)
	for i in range(4):
		var mouth := Sprite2D.new()
		mouth.centered=false
		mouth.z_index=1
		world.add_child(mouth)
		mouth_nodes.append(mouth)
	_read_mouth_file()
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
	title.text = "V35.89 | CALIBRATGE BOQUES | roda: zoom | boto central: moure"
	rows.add_child(title)
	var bar := HBoxContainer.new()
	rows.add_child(bar)
	pair_select = OptionButton.new()
	for name in ["A-B horitzontal","A-C vertical","A-D diagonal","B-D vertical","C-D horitzontal"]:
		pair_select.add_item(name)
	bar.add_child(pair_select)
	pair_select.select(pair_index)
	pair_select.item_selected.connect(_select_pair)
	_button(bar,"Diagnostic",_toggle_debug)
	_button(bar,"Contorns",_toggle_contours)
	_button(bar,"Terra",_toggle_floor)
	_button(bar,"Farciment antic ON/OFF",_toggle_backing)
	_button(bar,"Ordre terra",_toggle_order)
	_button(bar,"Paret E",_toggle_left)
	_button(bar,"Paret D",_toggle_right)
	_button(bar,"G02 horitzontal",_toggle_reference)
	var tools := HBoxContainer.new()
	rows.add_child(tools)
	_button(tools,"Zoom +",func(): _zoom_at(1.25,get_viewport_rect().size*0.5))
	_button(tools,"Zoom -",func(): _zoom_at(0.8,get_viewport_rect().size*0.5))
	_button(tools,"Encaixar",_fit)
	_button(tools,"Desar JSON",_save)
	_button(tools,"Carregar JSON",_load_saved)
	_button(tools,"Reiniciar",_reset)
	_button(tools,"Sales V35.74",func(): get_tree().change_scene_to_file("res://scenes/test_p06_lab_v3574.tscn"))
	_button(tools,"Galeries V35.80",func(): get_tree().change_scene_to_file("res://scenes/test_gallery_dynamic_v3580.tscn"))
	var presets := HBoxContainer.new()
	rows.add_child(presets)
	for degrees in [0,45,68,85,90,95,115,180,270]:
		_button(presets,str(degrees)+" deg",_preset_angle.bind(degrees))
	var sliders := HBoxContainer.new()
	rows.add_child(sliders)
	_slider(sliders,"angle","Angle",0,360,1,angle)
	_slider(sliders,"width","Amplada",80,300,5,width_px)
	_slider(sliders,"height","Alcada",50,300,5,height_px)
	_slider(sliders,"shift","Arc frontal Y",-120,120,2,shift)
	_slider(sliders,"overlap","Retall exterior",0,60,5,overlap)
	_slider(sliders,"clearance","Marge frontal",0,60,2,clearance)
	var front_row := HBoxContainer.new()
	rows.add_child(front_row)
	_slider(front_row,"front_extra","Roca frontal + px",0,60,2,front_extra)
	_button(front_row,"Original (0)",func(): controls["front_extra"].value=0.0)
	_button(front_row,"+24 px",func(): controls["front_extra"].value=24.0)
	_slider(front_row,"slope","Inclinacio",-45,45,1,slope)
	_slider(front_row,"length","Longitud lliure",200,1500,10,length_px)
	_slider(front_row,"wall_height","Alcada paret",50,300,5,wall_height)
	var roof_row := HBoxContainer.new()
	rows.add_child(roof_row)
	_button(roof_row,"Coberta ON/OFF",_toggle_roof)
	_button(roof_row,"Caminar / pausa",func(): walking=not walking)
	_button(roof_row,"Jugador sala A",_place_player.bind(-0.25))
	_button(roof_row,"Jugador centre",_place_player.bind(0.5))
	_button(roof_row,"Jugador sala B",_place_player.bind(1.25))
	var mouth_row := HBoxContainer.new()
	rows.add_child(mouth_row)
	_button(mouth_row,"Boques originals ON/OFF",func():
		mouths_on=not mouths_on
		_sync_mouths()
	)
	_mouth_slider(mouth_row,"Escala boca",0.5,2.0,0.05,1.0,func(v: float): mouth_scale=v)
	_mouth_slider(mouth_row,"Profunditat",-150,150,5,0.0,func(v: float): mouth_depth=v)
	_mouth_slider(mouth_row,"Boca Y",-120,120,5,0.0,func(v: float): mouth_y=v)
	_build_mouth_cal_ui(rows)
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
	if controls.size()!=10:
		return
	angle=controls["angle"].value
	width_px=controls["width"].value
	height_px=controls["height"].value
	shift=controls["shift"].value
	overlap=controls["overlap"].value
	clearance=controls["clearance"].value
	front_extra=controls["front_extra"].value
	slope=controls["slope"].value
	length_px=controls["length"].value
	wall_height=controls["wall_height"].value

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

func _configure_room(r, degrees: float, w: float, h: float, extra: float) -> void:
	r.enabled=true
	r.lab_shift=shift
	r.lab_clearance=clearance
	r.frontal_extra_height=extra
	r.show_interior_lining=backing_on
	r.configure(degrees,w,h,diagnostic)
	r.backing.visible=backing_on and not diagnostic

func _apply() -> void:
	pending=false
	var ids: Array=PAIRS[pair_index]
	var a=rooms[ids[0]]
	var b=rooms[ids[1]]
	var theta: float=deg_to_rad(angle)
	var pitch: float=deg_to_rad(slope)
	var projected: Vector2=Vector2.RIGHT.rotated(theta)*cos(pitch)+Vector2.UP*sin(pitch)*0.45
	var axis: Vector2=projected.normalized()
	var degrees: float=fposmod(rad_to_deg(axis.angle()),360.0)
	ref_ids=[]
	for i in range(4):
		var r=rooms[i]
		r.position=Vector2.ZERO
		r.enabled=false
		r.material_cut.set_shader_parameter("enabled",false)
		r.backing.hide()
		r.show()
		if i!=ids[0] and i!=ids[1]:
			ref_ids.append(i)
	_configure_room(a,degrees,width_px,height_px,front_extra)
	_configure_room(b,fposmod(degrees+180.0,360.0),width_px,height_px,front_extra)
	var thickness_a: float=maxf(0.0,((a.outer_a+a.outer_b)*0.5-a.threshold).dot(axis))
	var thickness_b: float=maxf(0.0,((b.outer_a+b.outer_b)*0.5-b.threshold).dot(-axis))
	var distance: float=length_px*projected.length()+thickness_a+thickness_b
	b.position=a.position+a.threshold+axis*distance-b.threshold
	var start: Vector2=_entry_point(a)+axis*overlap
	var finish: Vector2=_entry_point(b)-axis*overlap
	var side: Vector2=Vector2(-axis.y,axis.x)*width_px*0.5
	floor_poly.polygon=PackedVector2Array([start-side,finish-side,finish+side,start+side])
	floor_poly.hide()
	var active_layers: Array[bool]=[floor_on,gallery_left,gallery_right]
	gallery.connect_points(start,finish,width_px,wall_height,active_layers)
	gallery.z_index=20 if floor_in_front else -2
	extent=Rect2(a.position,room_size).merge(Rect2(b.position,room_size))
	extent=extent.merge(Rect2(gallery.position+gallery.bounds.position,gallery.bounds.size))
	var c=rooms[ref_ids[0]]
	var d=rooms[ref_ids[1]]
	reference_gallery.visible=reference_on
	c.visible=reference_on
	d.visible=reference_on
	if reference_on:
		_configure_room(c,0.0,170.0,180.0,24.0)
		_configure_room(d,180.0,170.0,180.0,24.0)
		c.position=Vector2(extent.end.x+350.0,extent.position.y)
		d.position=c.position+c.threshold+Vector2.RIGHT*1900.0-d.threshold
		ref_start=_entry_point(c)
		ref_finish=_entry_point(d)
		var ref_layers: Array[bool]=[true,true,true]
		reference_gallery.connect_points(ref_start,ref_finish,170.0,120.0,ref_layers)
		reference_gallery.z_index=-2
		extent=extent.merge(Rect2(c.position,room_size)).merge(Rect2(d.position,room_size))
		extent=extent.merge(Rect2(reference_gallery.position+reference_gallery.bounds.position,reference_gallery.bounds.size))
	_rebuild_roofs(a,b,c,d)
	_sync_mouths()
	_refresh_mouth_editor()
	extent=extent.grow(80.0)
	status.text="Angle %.0f | projectat %.1f | pendent %.0f | ample %.0f | llarg %.0f | G02 horitzontal %s" % [angle,degrees,slope,width_px,length_px,"ON" if reference_on else "OFF"]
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
			var mouth: Sprite2D=mouth_nodes[i]
			if mouth.visible and mouth.has_meta("landmarks"):
				var pts: PackedVector2Array=mouth.get_meta("landmarks")
				for point in pts:
					overlay.draw_circle(mouth.transform*point,7.0,Color.YELLOW)
				var section: Vector2=mouth.get_meta("useful_section")
				var text_value := "%s | boca %.0f x %.0f / pas %.0f x %.0f" % [mouth.get_meta("variant"),section.x,section.y,r.width_px,r.height_px]
				overlay.draw_string(ThemeDB.fallback_font,mouth.position+Vector2(0,-r.height_px-25),text_value,HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color.YELLOW)
			overlay.draw_circle(_mouth_inner_limit(r),8.0,Color.MAGENTA)
			overlay.draw_circle(_entry_point(r),8.0,Color.LIME_GREEN)
			overlay.draw_circle(_roof_point(r),8.0,Color.ORANGE_RED)
	if diagnostic and floor_on:
		var pts: PackedVector2Array=floor_poly.polygon.duplicate()
		pts.append(pts[0])
		overlay.draw_polyline(pts,Color.WHITE,4.0,true)
		if reference_on:
			overlay.draw_line(ref_start,ref_finish,Color.GREEN,4.0,true)

func _layout() -> void:
	var vp := get_viewport_rect().size
	var area := Vector2(maxf(100,vp.x-40),maxf(100,vp.y-410))
	var s: float=minf(area.x/extent.size.x,area.y/extent.size.y)*zoom
	world.scale=Vector2.ONE*s
	world.position=Vector2(20,390)+(area-extent.size*s)*0.5-extent.position*s+pan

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
	elif event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_LEFT: controls["angle"].value=fposmod(angle-5.0,360.0)
			KEY_RIGHT: controls["angle"].value=fposmod(angle+5.0,360.0)
			KEY_UP: controls["slope"].value=clampf(slope+5.0,-45.0,45.0)
			KEY_DOWN: controls["slope"].value=clampf(slope-5.0,-45.0,45.0)

func _save() -> void:
	var data := {"schema":1,"pair":pair_index,"parameters":{},"floor":floor_on,"backing":backing_on,"front":floor_in_front,"left":gallery_left,"right":gallery_right,"reference":reference_on}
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
		source = "user://subterra_lab_v3588.json"
	if not FileAccess.file_exists(source):
		source = "user://subterra_lab_v3581.json"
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
	backing_on=source==SAVE and bool(data.get("backing",false))
	floor_in_front=source==SAVE and bool(data.get("front",false))
	gallery_left=bool(data.get("left",true))
	gallery_right=bool(data.get("right",true))
	reference_on=bool(data.get("reference",true))
	if source!=SAVE:
		controls["overlap"].value=0.0
	_read_controls()
	_request()

func _reset() -> void:
	pair_select.select(0)
	pair_index=0
	var defaults={"angle":0,"width":170,"height":180,"shift":0,"overlap":0,"clearance":12,"front_extra":24,"slope":0,"length":700,"wall_height":120}
	for key in defaults:
		controls[key].value=defaults[key]
	floor_on=true
	backing_on=false
	floor_in_front=false
	gallery_left=true
	gallery_right=true
	reference_on=true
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

func _toggle_left() -> void:
	gallery_left=not gallery_left
	_request()

func _toggle_right() -> void:
	gallery_right=not gallery_right
	_request()

func _toggle_reference() -> void:
	reference_on=not reference_on
	_request()

# The original engine works in ground units and projects Z by 0.57.
# Convert the lab's already projected pixel coordinates before authoring.
func _ground(p: Vector2) -> Vector2:
	return Vector2(p.x,p.y/PROJ)/UNIT

func _rebuild_roofs(a, b, c, d) -> void:
	for sprite in roof_nodes:
		sprite.hide()
		sprite.queue_free()
	for view in roof_views:
		view.queue_free()
	roof_nodes.clear()
	roof_views.clear()
	route_a = _entry_point(a)
	route_b = _entry_point(b)
	var route := route_b-route_a
	var denominator := maxf(route.length_squared(),0.001)
	roof_start_t = (_roof_point(a)-route_a).dot(route)/denominator
	roof_end_t = (_roof_point(b)-route_a).dot(route)/denominator
	_make_roof(gallery,a,b,width_px,height_px)
	if reference_on:
		_make_roof(reference_gallery,c,d,170.0,180.0)
	_update_roofs()

func _make_roof(g, a, b, w: float, h: float) -> void:
	# Use the actual gallery cross-section, but stop at the room outer lips.
	var points: PackedVector2Array = g.endpoints
	var side: Vector2 = (points[4]-points[2])*0.5
	var ca: Vector2 = _roof_point(a)
	var cb: Vector2 = _roof_point(b)
	var dir: Vector2 = (cb-ca).normalized()
	if ca.distance_to(cb)<10.0: return
	# Keep the cover at the exterior lip, never extend into a chamber.
	ca = a.position + a.threshold + a.direction * maxf(0.0, (ca-a.position-a.threshold).dot(a.direction))
	cb = b.position + b.threshold + b.direction * maxf(0.0, (cb-b.position-b.threshold).dot(b.direction))
	var origin := (ca+cb)*0.5
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var count := maxi(2,ceili(ca.distance_to(cb)/35.0))
	for i in range(count+1):
		var pos := ca.lerp(cb,float(i)/float(count))-origin
		left.append(_ground(pos-side))
		right.append(_ground(pos+side))
	var data := COVER.geometry(left,right,2.0,741,false)
	# Scale the original hollow arch's vertical profile to the calibrated
	# portal height in projected pixels. Keep the original mesh normals.
	var target := h/(UNIT*0.8216446921)
	var peak := 0.0
	for ring in data.inner_rings:
		for point in ring:
			peak=maxf(peak,point.y)
	var factor := target/maxf(peak,0.01)
	for key in ["outer_rings","inner_rings"]:
		var rings: Array = data[key]
		for i in range(rings.size()):
			var ring: PackedVector3Array = rings[i]
			for j in range(ring.size()):
				var v := ring[j]
				v.y *= factor
				ring[j] = v
			rings[i] = ring
		data[key] = rings
	data.base["oxide_polish"] = true
	data.base["biome_profile"] = 1
	data.base["rock_material_texture"] = ROCK
	var view := COVER.create(data)
	view.size=Vector2i(1536,1536)
	var camera: Camera3D = view.get_meta("camera")
	# Original camera distance 500; ensure the far plane includes the shell.
	camera.far=2000.0
	add_child(view)
	roof_views.append(view)
	var sprite := Sprite2D.new()
	sprite.texture=view.get_texture()
	sprite.centered=true
	var aim := camera.position-Vector3(0,PROJ,0.8216446921)*500.0
	sprite.position=origin+Vector2(aim.x,aim.z*PROJ-aim.y*0.8216446921)*UNIT
	sprite.scale=Vector2.ONE*camera.size*UNIT/float(view.size.x)
	sprite.z_index=-1
	var mat := ShaderMaterial.new()
	mat.shader=CUT
	mat.set_shader_parameter("mask_count",0)
	sprite.material=mat
	world.add_child(sprite)
	roof_nodes.append(sprite)

func _process(delta: float) -> void:
	if walking:
		travel += delta*0.18
		if travel>1.25: travel=-0.25
		_update_roofs()

func _update_roofs() -> void:
	if not is_instance_valid(player): return
	player.position=route_a.lerp(route_b,travel)
	for i in range(roof_nodes.size()):
		var sprite := roof_nodes[i]
		sprite.visible=roof_on
		var mat := sprite.material as ShaderMaterial
		# The roof starts at the outer lip: only reveal while in the passage.
		var inside := i==0 and travel>roof_start_t and travel<roof_end_t
		if inside:
			var p := sprite.to_local(player.global_position)
			var radius := 150.0/maxf(sprite.scale.x,0.001)
			var masks := PackedVector4Array()
			var opacity := PackedFloat32Array()
			for j in range(32):
				masks.append(Vector4(p.x,p.y,radius,radius*0.9) if j==0 else Vector4.ZERO)
				opacity.append(0.0 if j==0 else 1.0)
			mat.set_shader_parameter("mask_bounds",masks)
			mat.set_shader_parameter("mask_opacity",opacity)
		mat.set_shader_parameter("mask_count",1 if inside else 0)

func _toggle_roof() -> void:
	roof_on=not roof_on
	_update_roofs()

func _place_player(t: float) -> void:
	walking=false
	travel=t
	_update_roofs()


func _v220_painted_mouth_points(sprite_name: String) -> Dictionary:
	# Punts marcats a mà en píxels dels PNG originals.
	match sprite_name:
		"natural_open_08":
			return {
				"threshold": Vector2(248, 371),
				"left": Vector2(184, 367), "right": Vector2(346, 340), "crown": Vector2(301, 225),
			}
		"natural_open_09":
			return {
				"threshold": Vector2(205, 350),
				"left": Vector2(126, 345), "right": Vector2(286, 355), "crown": Vector2(239, 166),
			}
	return {}


func _v220_mouth_rotation_from_inside_arrow(screen_inside: Vector2) -> float:
	return screen_inside.angle() - PI * 0.5

func _v220_mouth_rotation_for_sprite(screen_inside: Vector2, sprite_name: String, mirrored: bool = false) -> float:
	if MOUTH_SPRITE_AXES.has(sprite_name):
		var points: Array = MOUTH_SPRITE_AXES[sprite_name]
		var painted_axis: Vector2 = points[1] - points[0]
		if mirrored:
			painted_axis.x = -painted_axis.x
		return painted_axis.angle_to(screen_inside)
	return _v220_mouth_rotation_from_inside_arrow(screen_inside)


func _v220_mouth_variant(screen_inside: Vector2, pilot: String = "") -> Dictionary:
	if not pilot.is_empty():
		return {"sprite": pilot, "mirrored": false}
	var direction: Vector2 = screen_inside.normalized()
	if direction.length_squared() < 0.001:
		return {"sprite": "natural_open_07", "mirrored": false}
	var prefix := "natural_back_" if direction.y < -0.001 else "natural_open_"
	var best_dot := -INF
	var best := {}
	for sprite_name in MOUTH_SPRITE_AXES:
		if not sprite_name.begins_with(prefix):
			continue
		var points: Array = MOUTH_SPRITE_AXES[sprite_name]
		var axis: Vector2 = (Vector2(points[1]) - Vector2(points[0])).normalized()
		for mirrored in [false, true]:
			var candidate := Vector2(-axis.x if mirrored else axis.x, axis.y)
			# Preferim el PNG original quan el gir necessari és gairebé igual.
			var score := direction.dot(candidate) - (0.002 if mirrored else 0.0)
			if score > best_dot:
				best_dot = score
				best = {"sprite": sprite_name, "mirrored": mirrored}
	return best

func _mouth_slider(parent: Control, label: String, lo: float, hi: float, step_value: float, initial: float, setter: Callable) -> void:
	var col := VBoxContainer.new()
	parent.add_child(col)
	var caption := Label.new()
	caption.text=label+" "+str(initial)
	col.add_child(caption)
	var slider := HSlider.new()
	slider.custom_minimum_size.x=125
	slider.min_value=lo
	slider.max_value=hi
	slider.step=step_value
	slider.value=initial
	col.add_child(slider)
	slider.value_changed.connect(func(v: float):
		caption.text=label+" "+str(v)
		setter.call(v)
		_sync_mouths()
	)

# Opening landmarks estimated visually, normalized to the original PNG.
# 08 and 09 keep their previously marked pixel coordinates.
const OPEN_LANDMARKS := {
	"natural_open_01": [Vector2(0.34, 0.83), Vector2(0.73, 0.84), Vector2(0.55, 0.41)],
	"natural_open_02": [Vector2(0.14, 0.8), Vector2(0.52, 0.75), Vector2(0.29, 0.32)],
	"natural_open_03": [Vector2(0.43, 0.81), Vector2(0.78, 0.78), Vector2(0.65, 0.39)],
	"natural_open_04": [Vector2(0.16, 0.83), Vector2(0.48, 0.75), Vector2(0.3, 0.39)],
	"natural_open_05": [Vector2(0.44, 0.81), Vector2(0.75, 0.8), Vector2(0.61, 0.39)],
	"natural_open_06": [Vector2(0.25, 0.78), Vector2(0.72, 0.79), Vector2(0.49, 0.43)],
	"natural_open_07": [Vector2(0.37, 0.83), Vector2(0.6, 0.82), Vector2(0.49, 0.38)],
	"natural_open_10": [Vector2(0.18, 0.79), Vector2(0.64, 0.82), Vector2(0.4, 0.43)],
	"natural_open_11": [Vector2(0.38, 0.83), Vector2(0.72, 0.76), Vector2(0.61, 0.35)],
	"natural_open_12": [Vector2(0.34, 0.84), Vector2(0.73, 0.81), Vector2(0.56, 0.39)],
}

func _mouth_inner_limit(r) -> Vector2:
	# The centre and both sides of the actual calibrated ground contour.
	# Choose the outermost intersection, so the straight strip never
	# extends into the chamber at its centre or edges.
	var dist: float = maxf(0.0,maxf(r.edge_a,r.edge_b))
	for i in range(17):
		var offset: float = (float(i)/16.0-0.5)*r.width_px
		var point: Vector2 = r._floor_edge(r.tangent*offset)
		dist = maxf(dist,(point-r.threshold).dot(r.direction))
	return r.position+r.threshold+r.direction*dist

func _mouth_landmarks(name: String, size: Vector2) -> Dictionary:
	var exact := _v220_painted_mouth_points(name)
	if not exact.is_empty():
		return exact
	if OPEN_LANDMARKS.has(name):
		var p: Array = OPEN_LANDMARKS[name]
		var l: Vector2 = p[0]*size
		var r: Vector2 = p[1]*size
		return {"left":l,"right":r,"crown":p[2]*size,"threshold":(l+r)*0.5}
	# Back sprites conceal the opening. Estimate the hidden aperture
	# using the painted direction origin and a nominal physical section.
	# This is intentionally provisional until the back landmarks are marked.
	var axis_points: Array = MOUTH_SPRITE_AXES[name]
	var center: Vector2 = axis_points[0]
	var axis: Vector2 = (axis_points[1]-axis_points[0]).normalized()
	var side := Vector2(-axis.y,axis.x)
	var half_width: float = size.x*0.19
	return {"left":center-side*half_width,"right":center+side*half_width,
		"crown":center-Vector2(0,size.y*0.42),"threshold":center}

func _sync_mouths() -> void:
	for i in range(mouth_nodes.size()):
		var sprite := mouth_nodes[i]
		var r = rooms[i]
		sprite.visible=mouths_on and r.visible and r.enabled
		if not sprite.visible:
			continue
		var inside: Vector2=-r.direction.normalized()
		var variant := _room_variant(r)
		var cal := _cal_for(variant.sprite)
		var sprite_name: String=variant.sprite
		var mirrored: bool=variant.mirrored
		var tex := load(MOUTH_PATH+sprite_name+".png") as Texture2D
		if tex==null:
			sprite.hide()
			continue
		sprite.texture=tex
		var image_size := tex.get_size()
		var points := _mouth_landmarks(sprite_name,image_size)
		var threshold_px: Vector2=points["threshold"]
		var rotation_value: float=_v220_mouth_rotation_for_sprite(inside,sprite_name,mirrored)
		var left: Vector2=points["left"]
		var right: Vector2=points["right"]
		var crown: Vector2=points["crown"]
		var flip := Vector2(-1.0 if mirrored else 1.0,1.0)
		var baseline: Vector2=((right-left)*flip).rotated(rotation_value)
		var rise: Vector2=((crown-(left+right)*0.5)*flip).rotated(rotation_value)
		var useful_width: float=maxf(absf(baseline.dot(r.tangent)),image_size.x*0.12)
		var useful_height: float=maxf(-rise.y,image_size.y*0.18)
		useful_width *= float(cal.width)
		useful_height *= float(cal.height)
		# Uniform fit to the actual usable section, not the image bounding box.
		# Never stretch the PNG. The shorter constraint is the limiting one.
		var scale_value: float=minf(r.width_px/useful_width,r.height_px/useful_height)*mouth_scale*float(cal.scale)
		sprite.scale=flip*scale_value
		sprite.rotation=rotation_value
		sprite.offset=-threshold_px
		# Both open and back variants share the same inner ground datum.
		# The back's previously used outer lip displaced it from the perforation.
		var ground: Vector2=_mouth_inner_limit(r)
		sprite.position=ground+r.direction*(mouth_depth+float(cal.depth))+Vector2(float(cal.x)*flip.x,mouth_y+float(cal.y))
		sprite.set_meta("variant",sprite_name)
		sprite.set_meta("useful_section",Vector2(useful_width,useful_height)*scale_value)
		sprite.set_meta("landmarks",PackedVector2Array([left-threshold_px,right-threshold_px,crown-threshold_px]))
	overlay.queue_redraw()


func _room_variant(r) -> Dictionary:
	var inside: Vector2 = -r.direction.normalized()
	var index := rooms.find(r)
	var name: String = str(mouth_overrides.get(str(index), ""))
	if not MOUTH_SPRITE_AXES.has(name):
		return _v220_mouth_variant(inside)
	var pts: Array = MOUTH_SPRITE_AXES[name]
	var axis: Vector2 = (pts[1]-pts[0]).normalized()
	var mirror := inside.dot(Vector2(-axis.x,axis.y)) > inside.dot(axis)+0.002
	return {"sprite":name,"mirrored":mirror}

func _cal_for(name: String) -> Dictionary:
	var result := MOUTH_DEFAULTS.duplicate()
	var saved = mouth_cal.get(name,{})
	if saved is Dictionary:
		for k in result:
			if saved.has(k) and (saved[k] is float or saved[k] is int):
				result[k]=float(saved[k])
	return result

func _entry_point(r) -> Vector2:
	var cal := _cal_for(_room_variant(r).sprite)
	return _mouth_inner_limit(r)+r.direction*maxf(0.0,float(cal.entry))

func _roof_point(r) -> Vector2:
	var cal := _cal_for(_room_variant(r).sprite)
	var lip: Vector2 = r.position+(r.outer_a+r.outer_b)*0.5
	var inner: Vector2 = _mouth_inner_limit(r)
	var distance: float = maxf(0.0,(lip-inner).dot(r.direction)+float(cal.roof))
	return inner+r.direction*distance

func _build_mouth_cal_ui(rows: VBoxContainer) -> void:
	var bar := HBoxContainer.new()
	rows.add_child(bar)
	edit_room_select=OptionButton.new()
	for name in ["Sala A","Sala B","Sala C","Sala D"]:
		edit_room_select.add_item(name)
	bar.add_child(edit_room_select)
	edit_room_select.item_selected.connect(func(i: int):
		edit_room=i
		_refresh_mouth_editor()
	)
	variant_select=OptionButton.new()
	variant_select.add_item("Automatic")
	for name in MOUTH_SPRITE_AXES:
		variant_select.add_item(name)
	bar.add_child(variant_select)
	variant_select.item_selected.connect(func(i: int):
		if cal_refreshing: return
		if i==0: mouth_overrides.erase(str(edit_room))
		else: mouth_overrides[str(edit_room)]=variant_select.get_item_text(i)
		_request()
	)
	_button(bar,"Desar boques JSON",_write_mouth_file)
	_button(bar,"Carregar boques",func():
		_read_mouth_file()
		_request()
	)
	_button(bar,"Reiniciar variant",func():
		mouth_cal.erase(str(_room_variant(rooms[edit_room]).sprite))
		_request()
	)
	var values := HBoxContainer.new()
	rows.add_child(values)
	_cal_spin(values,"scale","Escala",0.25,3.0,0.025)
	_cal_spin(values,"x","X",-250,250,2)
	_cal_spin(values,"y","Y",-250,250,2)
	_cal_spin(values,"depth","Prof.",-250,250,2)
	_cal_spin(values,"width","Factor ample",0.25,3.0,0.025)
	_cal_spin(values,"height","Factor alt",0.25,3.0,0.025)
	_cal_spin(values,"entry","Retall terra",0,160,2)
	_cal_spin(values,"roof","Retall coberta",-100,160,2)
	cal_status=Label.new()
	rows.add_child(cal_status)

func _cal_spin(parent: Control, key: String, caption: String, lo: float, hi: float, step_value: float) -> void:
	var col := VBoxContainer.new()
	parent.add_child(col)
	var label := Label.new()
	label.text=caption
	col.add_child(label)
	var spin := SpinBox.new()
	spin.min_value=lo
	spin.max_value=hi
	spin.step=step_value
	spin.custom_minimum_size.x=96
	col.add_child(spin)
	cal_fields[key]=spin
	spin.value_changed.connect(func(v: float):
		if cal_refreshing: return
		var name: String = _room_variant(rooms[edit_room]).sprite
		var cal := _cal_for(name)
		cal[key]=v
		mouth_cal[name]=cal
		if key=="entry" or key=="roof": _request()
		else: _sync_mouths()
	)

func _refresh_mouth_editor() -> void:
	if not is_instance_valid(variant_select): return
	cal_refreshing=true
	var name: String = str(mouth_overrides.get(str(edit_room),""))
	variant_select.select(0)
	for i in range(1,variant_select.item_count):
		if variant_select.get_item_text(i)==name: variant_select.select(i)
	var variant := _room_variant(rooms[edit_room])
	var cal := _cal_for(variant.sprite)
	for k in cal_fields: cal_fields[k].set_value_no_signal(cal[k])
	cal_status.text="Editant sala %s | %s%s | ajust compartit per model; X reflectit en mirall" % [["A","B","C","D"][edit_room],variant.sprite," (mirall)" if variant.mirrored else ""]
	cal_refreshing=false

func _write_mouth_file() -> void:
	var f := FileAccess.open(MOUTH_SAVE,FileAccess.WRITE)
	if f==null:
		cal_status.text="Error desant calibratge"
		return
	f.store_string(JSON.stringify({"schema":1,"variants":mouth_cal,"overrides":mouth_overrides},"\t"))
	cal_status.text="Desat: "+ProjectSettings.globalize_path(MOUTH_SAVE)

func _read_mouth_file() -> void:
	if not FileAccess.file_exists(MOUTH_SAVE): return
	var data = JSON.parse_string(FileAccess.get_file_as_string(MOUTH_SAVE))
	if not data is Dictionary: return
	if not data.get("variants",{}) is Dictionary or not data.get("overrides",{}) is Dictionary: return
	mouth_cal=data.get("variants",{})
	mouth_overrides=data.get("overrides",{})
