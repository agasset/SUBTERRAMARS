extends Node2D
# Laboratory: same P06 renderer, no changes to approved assets or calibration.
const GALLERY = preload("res://scripts/gallery_connection_v3582.gd")
const PORTAL = preload("res://scripts/p06_room_portal_v3574.gd")
const CAL = preload("res://scripts/p06_calibration_v3550.gd")
const PATH = "res://assets/biomes/oxidized/rooms/p06_tall_v3523/"
const SAVE = "user://subterra_lab_v3583.json"
const PAIRS = [[0,1],[0,2],[0,3],[1,3],[2,3]]
const POSITIONS = [Vector2(0,0),Vector2(2500,0),Vector2(0,1800),Vector2(2500,1800)]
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
const PORTAL_ART = "res://assets/biomes/oxidized/portals/v3583/"
const ROOF_SHADER = preload("res://shaders/gallery_roof_v3583.gdshader")
var mouth_sprites: Array[Sprite2D] = []
var roof_nodes: Array[Polygon2D] = []
var explorer: Node2D
var roof_on := true
var mouths_on := true
var walking := false
var travel: float = 0.0
var active_start: Vector2
var active_end: Vector2
var mouth_scale: float = 1.0
var reveal_radius: float = 180.0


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
	_setup_extra()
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
	title.text = "V35.83 | BOQUES + COBERTA | roda: zoom | boto central: moure"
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
	_slider(sliders,"overlap","Solapament",0,240,5,overlap)
	_slider(sliders,"clearance","Marge frontal",0,60,2,clearance)
	var front_row := HBoxContainer.new()
	rows.add_child(front_row)
	_slider(front_row,"front_extra","Roca frontal + px",0,60,2,front_extra)
	_button(front_row,"Original (0)",func(): controls["front_extra"].value=0.0)
	_button(front_row,"+24 px",func(): controls["front_extra"].value=24.0)
	_slider(front_row,"slope","Inclinacio",-45,45,1,slope)
	_slider(front_row,"length","Longitud lliure",200,1500,10,length_px)
	_slider(front_row,"wall_height","Alcada paret",50,300,5,wall_height)
	var extra_row := HBoxContainer.new()
	rows.add_child(extra_row)
	_button(extra_row,"Boques ON/OFF",_toggle_mouths)
	_button(extra_row,"Coberta ON/OFF",_toggle_roof)
	_button(extra_row,"Caminar / pausa",func(): walking=not walking)
	_button(extra_row,"Jugador inici",_player_start)
	_button(extra_row,"Jugador centre",_player_center)
	_button(extra_row,"Jugador final",_player_end)
	var ms := HSlider.new()
	ms.min_value=0.5
	ms.max_value=1.8
	ms.step=0.05
	ms.value=1.0
	ms.custom_minimum_size.x=110
	extra_row.add_child(ms)
	ms.value_changed.connect(_mouth_scale_changed)
	var ms_label := Label.new()
	ms_label.text="Escala boca"
	extra_row.add_child(ms_label)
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
	var start: Vector2=a.position+a.threshold+axis*(minf(a.edge_a,a.edge_b)-overlap)
	var finish: Vector2=b.position+b.threshold-axis*(minf(b.edge_a,b.edge_b)-overlap)
	var side: Vector2=Vector2(-axis.y,axis.x)*width_px*0.5
	floor_poly.polygon=PackedVector2Array([start-side,finish-side,finish+side,start+side])
	floor_poly.hide()
	var active_layers: Array[bool]=[floor_on,gallery_left,gallery_right]
	gallery.connect_points(start,finish,width_px,wall_height,active_layers)
	gallery.z_index=20 if floor_in_front and not roof_on else -2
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
		ref_start=c.position+c.gallery_start()
		ref_finish=d.position+d.gallery_start()
		var ref_layers: Array[bool]=[true,true,true]
		reference_gallery.connect_points(ref_start,ref_finish,170.0,120.0,ref_layers)
		reference_gallery.z_index=-2
		extent=extent.merge(Rect2(c.position,room_size)).merge(Rect2(d.position,room_size))
		extent=extent.merge(Rect2(reference_gallery.position+reference_gallery.bounds.position,reference_gallery.bounds.size))
	active_start=a.position+a.threshold-axis*180.0
	active_end=b.position+b.threshold+axis*180.0
	_sync_extras()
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
	if diagnostic and floor_on:
		var pts: PackedVector2Array=floor_poly.polygon.duplicate()
		pts.append(pts[0])
		overlay.draw_polyline(pts,Color.WHITE,4.0,true)
		if reference_on:
			overlay.draw_line(ref_start,ref_finish,Color.GREEN,4.0,true)

func _layout() -> void:
	var vp := get_viewport_rect().size
	var area := Vector2(maxf(100,vp.x-40),maxf(100,vp.y-350))
	var s: float=minf(area.x/extent.size.x,area.y/extent.size.y)*zoom
	world.scale=Vector2.ONE*s
	world.position=Vector2(20,330)+(area-extent.size*s)*0.5-extent.position*s+pan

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
		source = "user://subterra_lab_v3582.json"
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
	_read_controls()
	_request()

func _reset() -> void:
	pair_select.select(0)
	pair_index=0
	var defaults={"angle":0,"width":170,"height":180,"shift":0,"overlap":100,"clearance":12,"front_extra":24,"slope":0,"length":700,"wall_height":120}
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

func _setup_extra() -> void:
	for g in [gallery,reference_gallery]:
		var roof := Polygon2D.new()
		var mat := ShaderMaterial.new()
		mat.shader=ROOF_SHADER
		mat.set_shader_parameter("rock_tex",load(PORTAL_ART+"roof.png"))
		roof.material=mat
		roof.z_as_relative=false
		roof.z_index=-1
		g.add_child(roof)
		roof_nodes.append(roof)
	for i in range(4):
		var sprite := Sprite2D.new()
		sprite.z_index=1
		world.add_child(sprite)
		mouth_sprites.append(sprite)
	explorer=Node2D.new()
	explorer.z_index=3
	world.add_child(explorer)
	explorer.draw.connect(_draw_explorer)

func _draw_explorer() -> void:
	explorer.draw_circle(Vector2(0,0),17.0,Color(0.08,0.12,0.16))
	explorer.draw_circle(Vector2(0,-16),13.0,Color(0.90,0.94,0.96))
	explorer.draw_rect(Rect2(-10,-19,20,9),Color(0.13,0.75,0.88))
	explorer.draw_arc(Vector2.ZERO,23.0,0.0,TAU,32,Color.CYAN,2.0,true)

func _mouth_file(degrees: float) -> String:
	# Facing is derived from the connection normal, never by rotating the sprite in 2D.
	var octant: int = posmod(roundi(degrees/45.0),8)
	var files := ["B4.png","B0.png","B_front.png","B2.png","B3.png","B7.png","B_front.png","B5.png"]
	return PORTAL_ART+files[octant]

func _sync_extras() -> void:
	for i in range(4):
		var r=rooms[i]
		var spr: Sprite2D=mouth_sprites[i]
		spr.visible=mouths_on and r.visible and r.enabled and not diagnostic
		if not spr.visible:
			continue
		spr.texture=load(_mouth_file(r.angle)) as Texture2D
		var sz: Vector2=spr.texture.get_size()
		var projected_width: float=r.width_px*maxf(0.30,absf(r.tangent.x))
		var desired_width: float=projected_width*1.48*mouth_scale
		var desired_height: float=r.height_px*1.22*mouth_scale
		spr.scale=Vector2(desired_width/sz.x,desired_height/sz.y)
		spr.position=r.position+r.threshold-Vector2(0,desired_height*0.5)
	for i in range(2):
		var g=gallery if i==0 else reference_gallery
		var roof: Polygon2D=roof_nodes[i]
		roof.polygon=g.art_quad.polygon
		roof.visible=roof_on and g.visible and not diagnostic
		var mat: ShaderMaterial=roof.material
		var roof_axis: Vector2=g.art_material.get_shader_parameter("delta_px")
		mat.set_shader_parameter("axis",roof_axis.normalized())
	_update_explorer()

func _process(delta: float) -> void:
	if walking:
		travel=fposmod(travel+delta*0.22,1.0)
		_update_explorer()

func _update_explorer() -> void:
	if explorer==null or roof_nodes.size()!=2:
		return
	explorer.position=active_start.lerp(active_end,travel)
	explorer.visible=not diagnostic
	var local_point: Vector2=gallery.to_local(world.to_global(explorer.position))
	var ep: PackedVector2Array=gallery.endpoints
	var inside: bool=false
	if ep.size()>=2:
		var direction: Vector2=(ep[1]-ep[0]).normalized()
		var along: float=(local_point-ep[0]).dot(direction)
		var total: float=ep[0].distance_to(ep[1])
		inside=along>0.0 and along<total
	var material: ShaderMaterial=roof_nodes[0].material
	material.set_shader_parameter("player_local",local_point)
	material.set_shader_parameter("radius",reveal_radius)
	material.set_shader_parameter("reveal",inside)

func _toggle_mouths() -> void:
	mouths_on=not mouths_on
	_request()

func _toggle_roof() -> void:
	roof_on=not roof_on
	_request()

func _mouth_scale_changed(v: float) -> void:
	mouth_scale=v
	_request()

func _player_start() -> void:
	_set_player(0.0)

func _player_center() -> void:
	_set_player(0.5)

func _player_end() -> void:
	_set_player(1.0)

func _set_player(v: float) -> void:
	travel=v
	walking=false
	_update_explorer()
