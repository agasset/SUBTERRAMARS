extends Node2D
const ROOT := "res://assets/biomes/oxidized/rooms/prototype_01/"
const ANCHOR := Vector2(824.5, 477.0)
const JAMB_A := Vector2(922.0, 884.0)
const JAMB_B := Vector2(1020.0, 852.0)
const MOUTH := (JAMB_A + JAMB_B) * 0.5 - ANCHOR
const SCALE_ART := 1.15
# Ground projection: screen Y is compressed relative to ground Y.
# Provisional calibration; never infer ground normals from screen normals alone.
const GROUND_Y_RATIO: float = 0.60
const ROOM_HEADING_DEG: float = 0.0
const MODULE_HEADING_DEG: float = 51.597
const ART_START := Vector2(89.900, 37.660)
const ART_END := Vector2(349.250, 364.840)
const MAX_ART_ANGLE_ERROR: float = 6.0
var mouth_open: bool = true
var mouth_front: Sprite2D
var mouth_closed_front: Sprite2D
var extension: Node2D
var bend_sprite: Sprite2D
var vertical_sprite: Sprite2D
var room_b_sprite: Sprite2D
# Sections measured on the visible floor in native PNG pixel coordinates.
const DIAG_OUT_A := Vector2(320,380)
const DIAG_OUT_B := Vector2(389,350)
const BEND_IN_A := Vector2(260,120)
const BEND_IN_B := Vector2(342,84)
const BEND_OUT_A := Vector2(1000,790)
const BEND_OUT_B := Vector2(1130,790)
const VERT_IN_A := Vector2(1000,0)
const VERT_IN_B := Vector2(1130,0)
const VERT_OUT_A := Vector2(1000,310)
const VERT_OUT_B := Vector2(1130,274)
const ROOM_B_IN_A := Vector2(78,61)
const ROOM_B_IN_B := Vector2(125,48)
var corridor: Node2D
var direction: Vector2
var seam_a: Vector2
var seam_b: Vector2
var preview_rotation: bool = true
var camera: Camera2D
var markers: Node2D
var cover: Sprite2D
var explorer: Sprite2D
var walk_grid: AStarGrid2D
var walk_areas: Array[PackedVector2Array] = []
var move_path := PackedVector2Array()
var move_index: int = 0
var pose_textures: Array[Texture2D] = []
var facing: int = 0
var anim_clock: float = 0.0
var nav_debug: Node2D
const CELL: float = 3.0
const CLEARANCE: float = 12.0
const SPEED: float = 125.0
var route := PackedVector2Array()
var travel: float = 0.0
var walking: bool = false
var status: Label

func _sprite(path: String, parent: Node2D, pos: Vector2, centered: bool, depth: int) -> Sprite2D:
	var image := Image.new()
	if image.load(ROOT + path) != OK:
		push_error("Imatge absent: " + path)
		return null
	var sprite := Sprite2D.new()
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.centered = centered
	sprite.position = pos
	sprite.z_index = depth
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	parent.add_child(sprite)
	return sprite

func _line(a: Vector2, b: Vector2, color: Color) -> void:
	var l := Line2D.new()
	l.width = 3.0
	l.default_color = color
	l.points = PackedVector2Array([a,b])
	markers.add_child(l)

func _project_ground(v: Vector2) -> Vector2:
	return Vector2(v.x, v.y * GROUND_Y_RATIO)

func _unproject_ground(v: Vector2) -> Vector2:
	return Vector2(v.x, v.y / GROUND_Y_RATIO)

func _mouth_direction() -> Vector2:
	var tangent: Vector2 = _unproject_ground(JAMB_B - JAMB_A).normalized()
	var outward: Vector2 = Vector2(-tangent.y, tangent.x)
	return _project_ground(outward.rotated(deg_to_rad(ROOM_HEADING_DEG))).normalized()

func _refresh_alignment() -> void:
	var screen_angle: float = fposmod(rad_to_deg(direction.angle()), 360.0)
	var ground_angle: float = fposmod(rad_to_deg(_unproject_ground(direction).angle()), 360.0)
	var correction: float = wrapf(screen_angle - MODULE_HEADING_DEG, -180.0, 180.0)
	corridor.rotation = 0.0
	corridor.visible = mouth_open and (absf(correction) <= MAX_ART_ANGLE_ERROR or preview_rotation)
	if mouth_front != null and mouth_closed_front != null:
		mouth_front.visible = mouth_open
		mouth_closed_front.visible = not mouth_open
	if extension != null:
		extension.visible = corridor.visible
	for child in markers.get_children():
		markers.remove_child(child)
		child.queue_free()
	_line(JAMB_A - ANCHOR, JAMB_B - ANCHOR, Color.YELLOW)
	_line(MOUTH, MOUTH + direction * 100.0, Color.CYAN)
	# Debug sections use the actual artwork coordinates, not arbitrary perpendiculars.
	seam_a = corridor.to_global(Vector2(193,218) - ART_START)
	seam_b = corridor.to_global(Vector2(250,174) - ART_START)
	_line(seam_a, seam_b, Color.CYAN)
	var middle: Vector2 = (seam_a + seam_b) * 0.5
	var end_a: Vector2 = corridor.to_global(DIAG_OUT_A - ART_START)
	var end_b: Vector2 = corridor.to_global(DIAG_OUT_B - ART_START)
	_line(end_a, end_b, Color.YELLOW)
	route = PackedVector2Array([Vector2(20,100),MOUTH-direction*100.0,MOUTH,middle,(end_a+end_b)*0.5])
	if extension != null:
		_draw_section(bend_sprite, BEND_IN_A, BEND_IN_B, Color.CYAN)
		_draw_section(bend_sprite, BEND_OUT_A, BEND_OUT_B, Color.YELLOW)
		_draw_section(vertical_sprite, VERT_IN_A, VERT_IN_B, Color.CYAN)
		_draw_section(vertical_sprite, VERT_OUT_A, VERT_OUT_B, Color.YELLOW)
		_draw_section(room_b_sprite, ROOM_B_IN_A, ROOM_B_IN_B, Color.CYAN)
		for pt in [Vector2(350,150), Vector2(430,240), Vector2(510,330), Vector2(610,400), Vector2(740,410), Vector2(850,420), Vector2(960,470), Vector2(1045,560), Vector2(1065,680), Vector2(1065,790)]:
			route.append(bend_sprite.to_global(pt))
		route.append(vertical_sprite.to_global(Vector2(1065,150)))
		route.append(vertical_sprite.to_global((VERT_OUT_A+VERT_OUT_B)*0.5))
		route.append(room_b_sprite.to_global(Vector2(105,90)))
		route.append(room_b_sprite.to_global(Vector2(215,150)))
	walking = false
	move_path.clear()
	if explorer != null:
		explorer.position = route[0]
	status.text = "V23.1 | B: obre/tanca boca | Angle terra %.1f° | Angle pantalla %.1f° | Modul %.1f° | Diferencia %.1f°\nClic: moure · Botó central: càmera · N: zona transitable · D: seccions · T: recorregut · A: mode angular estricte/prova · C: coberta · Esc: sortir" % [ground_angle, screen_angle, MODULE_HEADING_DEG, correction]
	if not mouth_open:
		status.text += "\nBOCA TANCADA: connexio i navegacio desactivades."
		markers.visible = false
	elif preview_rotation:
		status.text += "\nPROVA HD: seccions estimades; groc sortida / cian entrada. Mesures en pixels de mon."
	elif not corridor.visible:
		status.text += "\nESTRICTE: falta un modul HD compatible amb aquest angle."
	if extension != null and corridor.visible:
		status.text += "\n" + _joint_report("Diagonal-corba", end_a, end_b, bend_sprite.to_global(BEND_IN_A), bend_sprite.to_global(BEND_IN_B))
		status.text += "\n" + _joint_report("Corba-vertical", bend_sprite.to_global(BEND_OUT_A), bend_sprite.to_global(BEND_OUT_B), vertical_sprite.to_global(VERT_IN_A), vertical_sprite.to_global(VERT_IN_B))
		status.text += "\n" + _joint_report("Vertical-sala B", vertical_sprite.to_global(VERT_OUT_A), vertical_sprite.to_global(VERT_OUT_B), room_b_sprite.to_global(ROOM_B_IN_A), room_b_sprite.to_global(ROOM_B_IN_B))

func _joint_report(label_text: String, a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> String:
	var v: Vector2 = b - a
	var w: Vector2 = d - c
	var angle_error: float = absf(rad_to_deg(v.angle_to(w)))
	if angle_error > 90.0:
		angle_error = 180.0 - angle_error
	var width_error: float = absf(v.length() - w.length())
	var center_error: float = ((a+b)*0.5).distance_to((c+d)*0.5)
	var edge_error: float = minf(maxf(a.distance_to(c), b.distance_to(d)), maxf(a.distance_to(d), b.distance_to(c)))
	return "%s: angle %.1f° | ample %.1f px | centre %.1f px | vores %.1f px" % [label_text, angle_error, width_error, center_error, edge_error]


# Match section midpoint and width with uniform scale; never rotate the painted walls.
# Remaining angular mismatch is deliberately visible in the diagnostic overlay.
func _fit_section(sprite: Sprite2D, a: Vector2, b: Vector2, target_a: Vector2, target_b: Vector2) -> void:
	var factor: float = target_a.distance_to(target_b) / maxf(a.distance_to(b), 1.0)
	sprite.scale = Vector2.ONE * factor
	sprite.position = (target_a + target_b) * 0.5 - (a+b)*0.5*factor

func _draw_section(sprite: Sprite2D, a: Vector2, b: Vector2, color: Color) -> void:
	_line(sprite.to_global(a), sprite.to_global(b), color)

func _ready() -> void:
	var bg := CanvasLayer.new()
	bg.layer = -10
	add_child(bg)
	var rect := ColorRect.new()
	rect.color = Color(0.025,0.025,0.035)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ui := CanvasLayer.new()
	add_child(ui)
	status = Label.new()
	ui.add_child(status)
	status.position = Vector2(16,16)
	status.text = "V12 | Una boca + dos trams HD | Clic: moure · Botó central: càmera · N: zona transitable · D: seccions · T: recorregut · C: coberta · Esc: sortir"
	_sprite("terra.png", self, Vector2.ZERO, true, 0)
	_sprite("parets.png", self, Vector2.ZERO, true, 1)
	mouth_front = _sprite("v12/frontal_open.png", self, Vector2.ZERO, true, 3)
	mouth_closed_front = _sprite("v23/frontal_closed.png", self, Vector2.ZERO, true, 3)
	if mouth_closed_front != null:
		mouth_closed_front.visible = false
	cover = _sprite("coberta.png", self, Vector2.ZERO, true, 4)
	if cover != null:
		cover.visible = false
	direction = _mouth_direction()
	corridor = Node2D.new()
	add_child(corridor)
	corridor.position = MOUTH - direction * 44.0
	corridor.rotation = 0.0
	corridor.scale = Vector2.ONE * SCALE_ART
	var first := _sprite("v123/tram_01.png", corridor, -ART_START, false, 2)
	if first == null:
		status.text = "ERROR: falta un modul V12"
		return
	var second := _sprite("v123/tram_02.png", corridor, -ART_START, false, 2)
	if second == null:
		status.text = "ERROR: falta el segon tram V12.3"
		return
	extension = Node2D.new()
	add_child(extension)
	extension.position = Vector2.ZERO
	bend_sprite = _sprite("v16/curve.png", extension, Vector2.ZERO, false, 1)
	vertical_sprite = _sprite("v16/vertical.png", extension, Vector2.ZERO, false, 1)
	room_b_sprite = _sprite("v13/room_b.png", extension, Vector2.ZERO, false, 3)
	if bend_sprite == null or vertical_sprite == null or room_b_sprite == null:
		status.text = "ERROR: falta un modul HD V13"
		return
	var da: Vector2 = corridor.to_global(DIAG_OUT_A - ART_START)
	var db: Vector2 = corridor.to_global(DIAG_OUT_B - ART_START)
	_fit_section(bend_sprite, BEND_IN_A, BEND_IN_B, da, db)
	_fit_section(vertical_sprite, VERT_IN_A, VERT_IN_B, bend_sprite.to_global(BEND_OUT_A), bend_sprite.to_global(BEND_OUT_B))
	_fit_section(room_b_sprite, ROOM_B_IN_A, ROOM_B_IN_B, vertical_sprite.to_global(VERT_OUT_A), vertical_sprite.to_global(VERT_OUT_B))
	markers = Node2D.new()
	markers.z_index = 20
	add_child(markers)
	_refresh_alignment()
	explorer = Sprite2D.new()
	explorer.centered = false
	explorer.z_index = 2
	explorer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(explorer)
	for row in range(2):
		for col in range(4):
			var img := Image.new()
			if img.load(ROOT + "v17/explorer_%d_%d.png" % [col, row]) != OK:
				status.text = "ERROR: falta sprite explorador"
				return
			pose_textures.append(ImageTexture.create_from_image(img))
	explorer.position = route[0]
	_set_pose(false)
	nav_debug = Node2D.new()
	nav_debug.z_index = 19
	add_child(nav_debug)
	nav_debug.visible = false
	_build_navigation()
	camera = Camera2D.new()
	add_child(camera)
	camera.make_current()
	camera.position = Vector2(800,1050)
	var size: Vector2 = get_viewport_rect().size
	camera.zoom = Vector2.ONE * minf(size.x/4200.0,size.y/3900.0)*0.94

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_T:
		get_viewport().set_input_as_handled()
		if corridor == null or explorer == null or walk_grid == null:
			return
		if not corridor.visible:
			status.text += "\nObre la boca amb B abans de fer el recorregut."
			return
		_go_to(route[route.size()-1] if explorer.position.distance_to(route[0]) < explorer.position.distance_to(route[route.size()-1]) else route[0])

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.zoom = Vector2.ONE * clampf(camera.zoom.x*1.15,0.1,5.0)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if walk_grid != null:
				_go_to(get_global_mouse_position())
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.zoom = Vector2.ONE * clampf(camera.zoom.x/1.15,0.1,5.0)
	elif event is InputEventMouseMotion:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			camera.position -= event.relative / camera.zoom
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_B:
			mouth_open = not mouth_open
			_refresh_alignment()
			_build_navigation()
			markers.visible = mouth_open
		elif event.keycode == KEY_D:
			markers.visible = not markers.visible
		elif event.keycode == KEY_A:
			preview_rotation = not preview_rotation
			_refresh_alignment()
			_build_navigation()
		elif event.keycode == KEY_N:
			nav_debug.visible = not nav_debug.visible
		elif event.keycode == KEY_C and cover != null:
			cover.visible = not cover.visible
		elif event.keycode == KEY_ESCAPE or (event.keycode == KEY_F8 and event.ctrl_pressed):
			get_tree().change_scene_to_file("res://scenes/main.tscn")

func _build_navigation() -> void:
	walk_areas.clear()
	walk_areas.append(PackedVector2Array([Vector2(244,605) - ANCHOR, Vector2(260,523) - ANCHOR, Vector2(328,474) - ANCHOR, Vector2(410,425) - ANCHOR, Vector2(506,397) - ANCHOR, Vector2(615,368) - ANCHOR, Vector2(715,346) - ANCHOR, Vector2(803,366) - ANCHOR, Vector2(852,418) - ANCHOR, Vector2(840,463) - ANCHOR, Vector2(907,500) - ANCHOR, Vector2(988,523) - ANCHOR, Vector2(1088,565) - ANCHOR, Vector2(1135,632) - ANCHOR, Vector2(1080,685) - ANCHOR, Vector2(985,706) - ANCHOR, Vector2(900,748) - ANCHOR, Vector2(810,806) - ANCHOR, Vector2(690,826) - ANCHOR, Vector2(570,814) - ANCHOR, Vector2(466,795) - ANCHOR, Vector2(366,760) - ANCHOR, Vector2(288,700) - ANCHOR]))
	# Conservative walkable strip through doorway and corridor, calibrated to visible floor.
	if corridor.visible:
		for i in range(route.size()-1):
			var a: Vector2 = route[i]
			var b: Vector2 = route[i+1]
			var t: Vector2 = (b-a).normalized()
			var n: Vector2 = Vector2(-t.y,t.x)*22.0
			if i >= 4:
				n *= 1.15
			walk_areas.append(PackedVector2Array([a-t*14.0+n,b+t*14.0+n,b+t*14.0-n,a-t*14.0-n]))
		var room_poly := PackedVector2Array()
		for p in [Vector2(62,115),Vector2(105,88),Vector2(190,85),Vector2(250,91),Vector2(315,120),Vector2(368,155),Vector2(338,195),Vector2(264,224),Vector2(185,226),Vector2(110,193),Vector2(65,160)]:
			room_poly.append(room_b_sprite.to_global(p))
		walk_areas.append(room_poly)
	var bounds := Rect2(walk_areas[0][0],Vector2.ZERO)
	for area in walk_areas:
		for p in area:
			bounds = bounds.expand(p)
	var lo := Vector2i((bounds.position / CELL).floor()) - Vector2i.ONE
	var hi := Vector2i((bounds.end / CELL).ceil()) + Vector2i.ONE
	walk_grid = AStarGrid2D.new()
	walk_grid.region = Rect2i(lo,hi-lo+Vector2i.ONE)
	walk_grid.cell_size = Vector2(CELL,CELL)
	walk_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	walk_grid.update()
	for y in range(lo.y,hi.y+1):
		for x in range(lo.x,hi.x+1):
			var id := Vector2i(x,y)
			walk_grid.set_point_solid(id, not _safe_point(Vector2(id)*CELL))
	for child in nav_debug.get_children():
		nav_debug.remove_child(child)
		child.queue_free()
	for area in walk_areas:
		var overlay := Polygon2D.new()
		overlay.polygon = area
		overlay.color = Color(0.1,0.9,0.6,0.17)
		nav_debug.add_child(overlay)

func _inside(p: Vector2) -> bool:
	for area in walk_areas:
		if Geometry2D.is_point_in_polygon(p,area):
			return true
	return false

func _safe_point(p: Vector2) -> bool:
	if not _inside(p):
		return false
	for v in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN,Vector2(0.707,0.707),Vector2(-0.707,0.707),Vector2(0.707,-0.707),Vector2(-0.707,-0.707)]:
		if not _inside(p + v*CLEARANCE):
			return false
	return true

func _nearest_cell(p: Vector2) -> Vector2i:
	var center := Vector2i((p/CELL).round())
	var best := Vector2i(999999,999999)
	var best_distance: float = INF
	for y in range(-2,3):
		for x in range(-2,3):
			var id := center + Vector2i(x,y)
			if not walk_grid.region.has_point(id) or walk_grid.is_point_solid(id):
				continue
			var dist: float = p.distance_to(Vector2(id)*CELL)
			if dist < best_distance:
				best_distance = dist
				best = id
	return best

func _go_to(target: Vector2) -> void:
	if not _inside(target):
		status.text += "\nDestinacio fora de la zona transitable."
		return
	var a: Vector2i = _nearest_cell(explorer.position)
	var b: Vector2i = _nearest_cell(target)
	if not walk_grid.region.has_point(a) or not walk_grid.region.has_point(b):
		status.text += "\nNo hi ha cel·la transitable a l’origen o desti."
		return
	var path: PackedVector2Array = walk_grid.get_point_path(a,b)
	if path.is_empty():
		status.text += "\nNo hi ha cami connectat entre les sales."
		return
	move_path = path
	move_index = 0
	walking = true

func _set_pose(moving: bool) -> void:
	if pose_textures.size() != 8:
		return
	var frame: int = 1 if moving and int(anim_clock*6.0)%2 == 1 else 0
	var tex: Texture2D = pose_textures[frame*4+facing]
	explorer.texture = tex
	var sc: float = 101.8828125 / tex.get_height()
	explorer.scale = Vector2.ONE*sc
	explorer.offset = Vector2(-tex.get_width()*0.5,-tex.get_height())

func _process(delta: float) -> void:
	if explorer == null or not walking or move_path.is_empty():
		return
	if move_index >= move_path.size():
		walking = false
		_set_pose(false)
		return
	var target: Vector2 = move_path[move_index]
	var motion: Vector2 = target-explorer.position
	if motion.length() < 1.0:
		move_index += 1
		return
	if absf(motion.x) > 0.2 or absf(motion.y) > 0.2:
		if motion.y >= 0.0:
			facing = 0 if motion.x >= 0.0 else 1
		else:
			facing = 3 if motion.x >= 0.0 else 2
	var next_position: Vector2 = explorer.position.move_toward(target,minf(SPEED*delta,4.0))
	if not _safe_point(next_position):
		status.text += "\nMoviment aturat: limit transitable."
		walking = false
		_set_pose(false)
		return
	explorer.position = next_position
	explorer.z_index = 4 if explorer.position.y > room_b_sprite.to_global(Vector2(105,100)).y else 2
	anim_clock += delta
	_set_pose(true)
