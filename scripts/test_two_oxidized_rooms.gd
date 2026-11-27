extends Node2D
## Prova independent: dues còpies de sala, tres galeries procedurals generades en entrar.
## No es crida WorldGenerator. F9 torna al joc principal original.

const ROOM_IMAGE: Texture2D = preload("res://assets/rooms/oxidized_test/room_reference.png")
const ROOM_B_IMAGE: Texture2D = preload("res://assets/rooms/oxidized_test/room_new_b.png")
const GALLERY_GEOMETRY = preload("res://scripts/gallery_geometry.gd")
const EXPLORER_ATLAS: Texture2D = preload("res://assets/sprites/explorador_pixel_art.png")
const EXPLORER_CELL := Vector2(443.5, 443.5)
const EXPLORER_RENDER_SIZE := Vector2(60.0, 60.0)
const WALK_SPEED := 180.0
const ROOM_SCALE := 0.44
const ROOM_IMAGE_CENTER := Vector2(724.0, 543.0)
# Punts de boca calibrats a la imatge original de 1448 x 1086.
# A: boca lateral dreta. B: boca inferior esquerra.
const SOCKET_RIGHT := Vector2(1294.0, 568.0)
const SOCKET_LOWER_LEFT := Vector2(126.0, 848.0)
# Boca inferior esquerra: sortida de l'astronauta cap a l'interior ↘.
# Sala B es gira per mirall, i la sortida interior esdevé ↙.
# La direcció exterior del túnel és automàticament l'oposada.
const SOCKET_LOWER_LEFT_EXIT_INSIDE := Vector2(0.87, 0.49)
# Boca posterior superior, centrada al PNG original aprovat.
const SOCKET_UPPER := Vector2(841.0, 317.0)
# Sortida de l'astronauta cap a DINS de la sala (baix-esquerra).
# La direcció exterior de construcció es calcula per inversió.
const SOCKET_UPPER_EXIT_INSIDE := Vector2(-0.80, 0.60)
const ROOM_A := Vector2(410.0, 600.0)
const ROOM_B := Vector2(1330.0, 340.0)
# V112: segona sala nova, sense mirall ni reutilitzacio dels portals de la sala 1.
const ROOM_B_FLIP_X := false
const ROOM_B_IMAGE_CENTER := Vector2(724.0, 543.0)
# Centres de boques calibrats sobre l'asset nou de 1448 x 1086.
const ROOM_B_SOCKET_LEFT := Vector2(158.0, 553.0)
const ROOM_B_SOCKET_UPPER := Vector2(913.0, 323.0)
const ROOM_B_SOCKET_LOWER_RIGHT := Vector2(1146.0, 801.0)
# Vectors en la direccio de SORTIDA de l'explorador cap a dins de sala B.
const ROOM_B_LEFT_EXIT_INSIDE := Vector2(0.88, 0.47)
const ROOM_B_UPPER_EXIT_INSIDE := Vector2(-0.78, 0.63)
const ROOM_B_LOWER_RIGHT_EXIT_INSIDE := Vector2(-0.88, -0.44)
const ROOM_B_FLOOR_POLYGON := [
	Vector2(122, 611), Vector2(181, 547), Vector2(242, 505),
	Vector2(335, 466), Vector2(440, 429), Vector2(550, 389),
	Vector2(675, 373), Vector2(813, 372), Vector2(915, 386),
	Vector2(1005, 417), Vector2(1084, 457), Vector2(1170, 516),
	Vector2(1208, 583), Vector2(1218, 671), Vector2(1198, 738),
	Vector2(1164, 788), Vector2(1118, 816), Vector2(1052, 861),
	Vector2(942, 918), Vector2(817, 955), Vector2(705, 964),
	Vector2(576, 930), Vector2(464, 891), Vector2(352, 833),
	Vector2(244, 764), Vector2(171, 702), Vector2(129, 645)
]
# Radi aproximat de la boca mes ampla a l'escala actual de prova.
# F4, clic i dibuix comparteixen aquest valor.
const GALLERY_HALF_WIDTH := 42.0
# V101: direccio INTERIOR de sortida de l'astronauta de la boca lateral.
# Calibrada segons les fletxes de la imatge aprovada: sala A ↙.
# La sala B es la mateixa imatge invertida: es transforma a ↘.
# Aquestes coordenades son locals del PNG, abans del mirall.
const SOCKET_RIGHT_EXIT_INSIDE := Vector2(-0.83, 0.55)
const GALLERY_MOUTH_RUN := 96.0
# Solapament de la zona de navegació de la galeria amb el terra de les sales.
# Els punts visuals de les boques NO es mouen; només s'estén el polígon transitable.
const GALLERY_NAV_OVERLAP := 118.0
# Marge extra entre la galeria i el contorn real de la sala.
const GALLERY_ROOM_CLEARANCE := 28.0
# V97: la connexió s'encorba cap amunt i arriba a la sala 2
# girant a la dreta. Aquests punts serveixen per dibuix, clic i navegació.
const GALLERY_CURVE_STEPS := 36
const GALLERY_START_TANGENT := 155.0
const GALLERY_END_TANGENT := 170.0
# Màscara conservadora del TERRA, en coordenades de pantalla sobre cada sala.
# F4 mostra exactament la mateixa zona que fa servir la col·locació i moviment.
# V72: contorn del TERRA en coordenades del PNG de sala (1448 x 1086).
# És un polígon reutilitzable: cada sprite futur tindrà el seu contorn calibrat.
# Exclou expresament el coronament, les parets verticals i el mur frontal.
const ROOM_FLOOR_POLYGON := [
	Vector2(162, 643), Vector2(218, 579), Vector2(309, 525),
	Vector2(409, 472), Vector2(522, 429), Vector2(636, 409),
	Vector2(752, 401), Vector2(878, 411), Vector2(1007, 438),
	# V74: prolongació local del terra fins a la boca lateral dreta.
	Vector2(1125, 472), Vector2(1190, 489), Vector2(1235, 495),
	Vector2(1293, 499), Vector2(1310, 526), Vector2(1291, 555),
	Vector2(1280, 571),
	Vector2(1261, 602), Vector2(1219, 638), Vector2(1178, 695),
	Vector2(1106, 754), Vector2(1018, 812), Vector2(917, 866),
	Vector2(806, 910), Vector2(701, 945), Vector2(590, 966),
	Vector2(487, 952), Vector2(391, 926), Vector2(300, 894),
	# V74: prolongació local fins a la boca inferior esquerra.
	Vector2(237, 886), Vector2(182, 881), Vector2(160, 851),
	Vector2(169, 819), Vector2(192, 758),
	Vector2(174, 710)
]
const ACTOR_FOOT_RADIUS := 10.0
# Area de clic independent de la mascara F4: permet entrar directament a la galeria.
const GALLERY_PORTAL_CLICK_RADIUS := 46.0
# La roca de la boca tapa la silueta mentre travessa el llindar.
# L'astronauta es fa invisible abans de tocar el marc rocós i
# només reapareix quan ha sortit del túnel, al terra de destí.
const PORTAL_OCCLUSION_DISTANCE := 45.0
# Els punts d'entrada/sortida es calculen al mateix eix de cada boca.
const PORTAL_APPROACH_DISTANCE := 55.0
const PORTAL_ARRIVAL_DISTANCE := 55.0
const FOG_GRID_STEP := 13.0
# La boira cobreix la sala sencera, incloses les parets altes.
const FOG_ROOM_RADII := Vector2(330.0, 246.0)
const FOG_ROOM_OFFSET := Vector2(0.0, -5.0)
const FLASHLIGHT_RANGE := 300.0
const FLASHLIGHT_HALF_ANGLE := 0.47
const FLASHLIGHT_NEAR_RANGE := 46.0
const FOG_AUTO_CLEAR_THRESHOLD := 0.90

# V96: galeria exclusivament procedimental; no carreguem sprites de galeria.
# La navegacio i el dibuix comparteixen els mateixos centres de boca.
const ROOM_FLOOR_SHRINK := 8.0
const OBJECT_EXTRA_MARGIN := 14.0
const PORTAL_WALK_IN := 80.0
const PORTAL_FADE_DISTANCE := 62.0

const OBJECT_IMAGES: Array[Texture2D] = [
	preload("res://assets/sprites/environment_hd/oxidized/rock_01.png"),
	preload("res://assets/sprites/environment_hd/oxidized/rock_03.png"),
	preload("res://assets/sprites/environment_hd/oxidized/rock_06.png"),
	preload("res://assets/sprites/environment_hd/oxidized/ore_01.png"),
	preload("res://assets/sprites/environment_hd/oxidized/ore_04.png"),
	preload("res://assets/sprites/environment_hd/oxidized/gem_03.png"),
	preload("res://assets/sprites/mineral_rocks/ferro/ore_01.png"),
	preload("res://assets/sprites/mineral_rocks/magnetita/ore_01.png"),
]

var _camera: Camera2D
var _room_alpha_image: Image
var _room_b_alpha_image: Image
var _rng := RandomNumberGenerator.new()
var _objects: Array[Dictionary] = []
var _show_sockets := false
var _show_walkable := false
var _dragging := false
var _gallery_start := Vector2.ZERO
var _gallery_end := Vector2.ZERO
var _gallery_path: Array[Vector2] = []
var _gallery_portal_a: Dictionary = {}
var _gallery_portal_b: Dictionary = {}
# V102: catàleg de connexions reutilitzable. Cada galeria conserva els
# dos portals, el camí i l'amplada independentment de les altres.
var _galleries: Array[Dictionary] = []
var _active_gallery_index: int = 0
var _explorer_position := ROOM_A + Vector2(-42.0, 55.0)
var _waypoints: Array[Vector2] = []
var _facing_right := true
var _moving := false
var _crossing_active := false
var _crossing_hidden := false
var _crossing_origin := Vector2.ZERO
var _crossing_stage := 0
var _last_room: int = 0
var _crossing_entry := Vector2.ZERO
var _crossing_exit := Vector2.ZERO
var _crossing_destination := Vector2.ZERO
var _walk_anim := 0.0
var _fog_points: Array = [[], []]
var _fog_revealed: Array = [PackedByteArray(), PackedByteArray()]
var _fog_percentages: Array = [0.0, 0.0]
var _fog_completed: Array = [false, false]
var _flashlight_facing := Vector2.RIGHT

func _ready() -> void:
	_room_alpha_image = ROOM_IMAGE.get_image()
	_room_b_alpha_image = ROOM_B_IMAGE.get_image()
	_camera = Camera2D.new()
	add_child(_camera)
	_camera.enabled = true
	_camera.position = Vector2(825, 510)
	_camera.zoom = Vector2.ONE * 0.79
	# Cada vegada que entrem a la prova amb F2, connectem automàticament
	# totes les boques homòlogues disponibles (sense cap tecla addicional).
	_generate_demo_galleries_on_enter()
	if not _galleries.is_empty():
		_select_gallery(0)
	_make_random_objects()
	_explorer_position = ROOM_A + Vector2(-42.0, 55.0)
	_initialize_fog()
	queue_redraw()

func _room_is_mirrored(room_center: Vector2) -> bool:
	return ROOM_B_FLIP_X and room_center.distance_to(ROOM_B) < 0.1

func _socket_world(room_center: Vector2, image_coordinate: Vector2) -> Vector2:
	var image_center: Vector2 = ROOM_B_IMAGE_CENTER if room_center.distance_to(ROOM_B) < 0.1 else ROOM_IMAGE_CENTER
	var local: Vector2 = (image_coordinate - image_center) * ROOM_SCALE
	if _room_is_mirrored(room_center):
		local.x = -local.x
	return room_center + local

func _room_direction(room_center: Vector2, local_direction: Vector2) -> Vector2:
	var direction: Vector2 = local_direction.normalized()
	if _room_is_mirrored(room_center):
		direction.x = -direction.x
	return direction


func _generate_demo_galleries_on_enter() -> void:
	_galleries.clear()
	# V112: una sala completament nova amb portes, imatge i contorn propis.
	# Els vectors son les direccions INTERIORS; el generador calcula l'oposada.
	var connections: Array[Dictionary] = [
		{"name": "LATERAL", "socket_a": SOCKET_RIGHT,
			"inside_a": SOCKET_RIGHT_EXIT_INSIDE,
			"socket_b": ROOM_B_SOCKET_LEFT,
			"inside_b": ROOM_B_LEFT_EXIT_INSIDE, "width": 84.0},
		{"name": "SUPERIOR", "socket_a": SOCKET_UPPER,
			"inside_a": SOCKET_UPPER_EXIT_INSIDE,
			"socket_b": ROOM_B_SOCKET_UPPER,
			"inside_b": ROOM_B_UPPER_EXIT_INSIDE, "width": 108.0},
		{"name": "INFERIOR", "socket_a": SOCKET_LOWER_LEFT,
			"inside_a": SOCKET_LOWER_LEFT_EXIT_INSIDE,
			"socket_b": ROOM_B_SOCKET_LOWER_RIGHT,
			"inside_b": ROOM_B_LOWER_RIGHT_EXIT_INSIDE, "width": 92.0},
	]
	var room_regions: Array[Dictionary] = [
		{"room_index": 0, "center": ROOM_A, "image": _room_alpha_image,
			"image_center": ROOM_IMAGE_CENTER, "scale": ROOM_SCALE, "mirror_x": false},
		{"room_index": 1, "center": ROOM_B, "image": _room_b_alpha_image,
			"image_center": ROOM_B_IMAGE_CENTER, "scale": ROOM_SCALE, "mirror_x": false}
	]
	for connection in connections:
		_register_gallery(connection, room_regions)

func _register_gallery(connection: Dictionary, room_regions: Array[Dictionary]) -> void:
	var name: String = connection["name"]
	var pos_a: Vector2 = _socket_world(ROOM_A, connection["socket_a"])
	var pos_b: Vector2 = _socket_world(ROOM_B, connection["socket_b"])
	var portal_a: Dictionary = GALLERY_GEOMETRY.portal_from_room_exit(
		pos_a, _room_direction(ROOM_A, connection["inside_a"]), float(connection["width"]))
	var portal_b: Dictionary = GALLERY_GEOMETRY.portal_from_room_exit(
		pos_b, _room_direction(ROOM_B, connection["inside_b"]), float(connection["width"]))
	portal_a["room_index"] = 0
	portal_b["room_index"] = 1
	var occupied: Array[Dictionary] = []
	for prev in _galleries:
		occupied.append({"path": prev["path"],
			"half_width": GALLERY_GEOMETRY.corridor_half_width(prev["a"], prev["b"])})
	var path: Array[Vector2] = GALLERY_GEOMETRY.build_path_avoiding(
		portal_a, portal_b, room_regions, occupied, 24.0, GALLERY_ROOM_CLEARANCE, 155.0, GALLERY_NAV_OVERLAP)
	if path.is_empty():
		push_warning("SUBTERRA V112: la galeria %s no te espai segur; no es dibuixa." % name)
		return
	_galleries.append({"name": name, "a": portal_a, "b": portal_b, "path": path})

func _select_gallery(index: int) -> void:
	if index < 0 or index >= _galleries.size():
		return
	_active_gallery_index = index
	var chosen: Dictionary = _galleries[index]
	_gallery_portal_a = chosen["a"]
	_gallery_portal_b = chosen["b"]
	_gallery_start = _gallery_portal_a["position"]
	_gallery_end = _gallery_portal_b["position"]
	_gallery_path = chosen["path"]

func _gallery_index_at_position(clicked: Vector2, test_portals: bool) -> int:
	for index in range(_galleries.size()):
		var item: Dictionary = _galleries[index]
		if test_portals:
			var pa: Vector2 = item["a"]["position"]
			var pb: Vector2 = item["b"]["position"]
			if clicked.distance_to(pa) <= GALLERY_PORTAL_CLICK_RADIUS or clicked.distance_to(pb) <= GALLERY_PORTAL_CLICK_RADIUS:
				return index
		else:
			var half: float = GALLERY_GEOMETRY.corridor_half_width(item["a"], item["b"])
			if GALLERY_GEOMETRY.distance_to_path(clicked, item["path"]) <= half:
				return index
	return -1

func _gallery_nearest_to_room(room_index: int, world_position: Vector2) -> int:
	var best: int = 0
	var smallest: float = INF
	for index in range(_galleries.size()):
		var item: Dictionary = _galleries[index]
		var mouth: Vector2 = item["a"]["position"] if room_index == 0 else item["b"]["position"]
		var distance: float = world_position.distance_squared_to(mouth)
		if distance < smallest:
			best = index
			smallest = distance
	return best


func _make_random_objects() -> void:
	_rng.randomize()
	_objects.clear()
	for room_center in [ROOM_A, ROOM_B]:
		var count: int = _rng.randi_range(4, 6)
		var added := 0
		var trials := 0
		while added < count and trials < 150:
			trials += 1
			var local := Vector2(_rng.randf_range(-220.0, 220.0), _rng.randf_range(-60.0, 180.0))
			var pos: Vector2 = room_center + local
			var texture: Texture2D = OBJECT_IMAGES[_rng.randi_range(0, OBJECT_IMAGES.size() - 1)]
			var visual_scale: float = _rng.randf_range(0.20, 0.30)
			var footprint_radius: float = clampf(texture.get_size().x * visual_scale * 0.25, 14.0, 38.0)
			if not _point_in_room_margin(pos, room_center, footprint_radius + OBJECT_EXTRA_MARGIN):
				continue
			var close_to_portal: bool = false
			for gallery in _galleries:
				if pos.distance_to(gallery["a"]["position"]) < 105.0 or pos.distance_to(gallery["b"]["position"]) < 105.0:
					close_to_portal = true
					break
			if close_to_portal:
				continue
			var separated := true
			for existing in _objects:
				if pos.distance_to(existing.position) < footprint_radius + float(existing.get("footprint_radius", 20.0)) + 22.0:
					separated = false
					break
			if not separated:
				continue
			_objects.append({"position": pos, "texture": texture,
				"scale": visual_scale, "footprint_radius": footprint_radius})
			added += 1
	_objects.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a.position.y < b.position.y)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			_make_random_objects()
			queue_redraw()
		elif event.keycode == KEY_F3:
			_show_sockets = not _show_sockets
			queue_redraw()
		elif event.keycode == KEY_F4:
			_show_walkable = not _show_walkable
			queue_redraw()
		elif event.keycode == KEY_F9:
			get_tree().change_scene_to_file("res://scenes/main.tscn")
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var cursor_world: Vector2 = get_global_mouse_position()
			if _fog_reset_rect().has_point(cursor_world):
				_reset_fog()
				get_viewport().set_input_as_handled()
				return
			# Primer comprovem les boques: aquest clic crea una ordre completa
			# fins al terra de l'altra sala, en lloc d'aturar-se a la boca.
			if _click_gallery_portal(cursor_world):
				get_viewport().set_input_as_handled()
				return
			# Qualsevol punt del terra de la galeria activa la travessa sencera.
			# No permetem que un clic al mig deixi l'astronauta aturat al tunel.
			if _click_gallery_floor(cursor_world):
				get_viewport().set_input_as_handled()
				return
			if not _crossing_active:
				_set_explorer_destination(cursor_world)
		if event.button_index == MOUSE_BUTTON_MIDDLE:
			_dragging = event.pressed
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_camera.zoom = (_camera.zoom * 1.10).clamp(Vector2.ONE * 0.40, Vector2.ONE * 2.0)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_camera.zoom = (_camera.zoom / 1.10).clamp(Vector2.ONE * 0.40, Vector2.ONE * 2.0)
	if event is InputEventMouseMotion and _dragging:
		_camera.position -= event.relative / _camera.zoom

func _process(delta: float) -> void:
	var pan := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if pan.length_squared() > 0.0:
		_camera.position += pan * 420.0 * delta / _camera.zoom.x
	_advance_explorer(delta)
	if not _crossing_active:
		var identified_room: int = _current_room(_explorer_position)
		if identified_room >= 0:
			_last_room = identified_room
	_scan_flashlight()

func _draw() -> void:
	# V96: galeria procedural. Cap imatge ni peça PNG de galeria.
	var saved_gallery: int = _active_gallery_index
	for index in range(_galleries.size()):
		_select_gallery(index)
		_draw_classic_gallery(_gallery_start, _gallery_end)
	_select_gallery(saved_gallery)
	_draw_room(ROOM_A)
	_draw_room(ROOM_B)
	if _show_walkable:
		_draw_walkable_mask()
	for obj in _objects:
		var texture: Texture2D = obj.texture
		var sprite_size: Vector2 = texture.get_size() * float(obj.scale)
		var location: Vector2 = obj.position
		draw_texture_rect(texture, Rect2(location - sprite_size * Vector2(0.5, 1.0), sprite_size), false)
	_draw_room_fog()
	_draw_gallery_portal_hotspots()
	_draw_explorer()
	_draw_fog_hud()
	if _show_sockets:
		for item in _galleries:
			var points: Array[Vector2] = item["path"]
			draw_polyline(PackedVector2Array(points), Color("56f0ea"), 2.0, true)
			for portal_key in ["a", "b"]:
				var portal_data: Dictionary = item[portal_key]
				var mouth: Vector2 = portal_data["position"]
				var axis: Vector2 = GALLERY_GEOMETRY.exit_direction(portal_data)
				draw_circle(mouth, 7.0, Color("28eddd"))
				draw_arc(mouth, PORTAL_OCCLUSION_DISTANCE, 0.0, TAU, 40, Color("e9b36a", 0.75), 1.5, true)
				draw_line(mouth, mouth + axis * PORTAL_WALK_IN, Color("ffcf74", 0.92), 3.0)
				draw_circle(mouth + axis * PORTAL_WALK_IN, 4.0, Color("ffcf74"))
				draw_line(mouth, mouth - axis * GALLERY_MOUTH_RUN * 0.65, Color("fb8bdb", 0.95), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(390, 70), "V112 · NOVA SALA 2 · PROVA GENERADOR · %d GALERIES VALIDES" % _galleries.size(), HORIZONTAL_ALIGNMENT_CENTER, 1100, 23, Color("76dfe8"))
	draw_string(ThemeDB.fallback_font, Vector2(330, 105), "Clic a qualsevol boca o a la galeria: anar a l'altra sala     Clic al terra: moure     R: objectes     F3: boques     F4: transitable     F2/F9: joc normal", HORIZONTAL_ALIGNMENT_CENTER, 1330, 17, Color("b3cbd0"))

func _room_floor_world_polygon(center: Vector2) -> PackedVector2Array:
	var polygon := PackedVector2Array()
	var source_polygon: Array = ROOM_B_FLOOR_POLYGON if center.distance_to(ROOM_B) < 0.1 else ROOM_FLOOR_POLYGON
	for uv in source_polygon:
		polygon.append(_socket_world(center, uv))
	return polygon

func _polygon_area_abs(points: PackedVector2Array) -> float:
	# Area del poligon pel metode de Gauss (shoelace), compatible amb Godot 4.
	if points.size() < 3:
		return 0.0
	var double_area: float = 0.0
	for i in range(points.size()):
		var a: Vector2 = points[i]
		var b: Vector2 = points[(i + 1) % points.size()]
		double_area += a.cross(b)
	return absf(double_area) * 0.5

func _room_walkable_polygon(center: Vector2) -> PackedVector2Array:
	var base_polygon: PackedVector2Array = _room_floor_world_polygon(center)
	var shrunk: Array[PackedVector2Array] = Geometry2D.offset_polygon(base_polygon, -ROOM_FLOOR_SHRINK)
	if shrunk.is_empty():
		return base_polygon
	var best: PackedVector2Array = shrunk[0]
	for candidate in shrunk:
		if _polygon_area_abs(candidate) > _polygon_area_abs(best):
			best = candidate
	return best

func _point_in_room_margin(point: Vector2, center: Vector2, margin: float) -> bool:
	var polygon: PackedVector2Array = _room_walkable_polygon(center)
	if not Geometry2D.is_point_in_polygon(point, polygon):
		return false
	# Mantenim els peus de l'astronauta i la base dels objectes lluny de parets.
	for i in range(polygon.size()):
		var edge_point: Vector2 = Geometry2D.get_closest_point_to_segment(point, polygon[i], polygon[(i + 1) % polygon.size()])
		if point.distance_to(edge_point) < margin:
			return false
	return true

func _point_in_room(point: Vector2, center: Vector2) -> bool:
	return _point_in_room_margin(point, center, ACTOR_FOOT_RADIUS)


func _point_on_visual_floor(point: Vector2, center: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(point, _room_floor_world_polygon(center))

func _detect_visual_room(point: Vector2) -> int:
	if _point_on_visual_floor(point, ROOM_A):
		return 0
	if _point_on_visual_floor(point, ROOM_B):
		return 1
	return -1

func _snap_to_room_walkable(point: Vector2, center: Vector2) -> Vector2:
	if _point_in_room(point, center):
		return point
	# Projecció pràctica: si el clic cau damunt del terra visual però fora
	# de la zona segura, l'acostem cap a dins seguint la recta cap al centre.
	for i in range(81):
		var t: float = float(i) / 80.0
		var candidate: Vector2 = point.lerp(center, t)
		if _point_in_room(candidate, center):
			return candidate
	return center

func _rebuild_gallery_path() -> void:
	# Mateixa geometria per a visualització, navegació i recorregut.
	_gallery_path = GALLERY_GEOMETRY.build_path(_gallery_portal_a, _gallery_portal_b,
		GALLERY_CURVE_STEPS, 94.0, GALLERY_NAV_OVERLAP)

func _gallery_visual_points() -> Array[Vector2]:
	return _gallery_path.slice(1, _gallery_path.size() - 1)

func _gallery_route_points(from_room: int) -> Array[Vector2]:
	var points: Array[Vector2] = _gallery_visual_points()
	if from_room == 1:
		points.reverse()
	return points

func _gallery_half_width() -> float:
	return GALLERY_GEOMETRY.corridor_half_width(_gallery_portal_a, _gallery_portal_b)

func _segment_half_normal(a: Vector2, b: Vector2, half_width: float) -> Vector2:
	var delta: Vector2 = b - a
	if delta.length_squared() < 0.001:
		return Vector2.ZERO
	return delta.orthogonal().normalized() * half_width

func _draw_corridor_quad(a: Vector2, b: Vector2, half_width: float, fill: Color, stroke: Color) -> void:
	var normal: Vector2 = _segment_half_normal(a, b, half_width)
	if normal == Vector2.ZERO:
		return
	var poly := PackedVector2Array([a - normal, b - normal, b + normal, a + normal])
	draw_colored_polygon(poly, fill)
	var outline: PackedVector2Array = poly.duplicate()
	outline.append(outline[0])
	draw_polyline(outline, stroke, 2.0, true)

func _draw_walkable_mask() -> void:
	# Verd = contorn real del terra, vermell = vora segura, blau = passadís.
	for center in [ROOM_A, ROOM_B]:
		var floor_polygon: PackedVector2Array = _room_walkable_polygon(center)
		draw_colored_polygon(floor_polygon, Color(0.09, 0.93, 0.40, 0.23))
		var outline: PackedVector2Array = floor_polygon.duplicate()
		outline.append(outline[0])
		draw_polyline(outline, Color(1.0, 0.30, 0.24, 0.95), 2.5, true)
	for gallery in _galleries:
		var path: Array[Vector2] = gallery["path"]
		var half: float = GALLERY_GEOMETRY.corridor_half_width(gallery["a"], gallery["b"])
		for i in range(path.size() - 1):
			_draw_corridor_quad(path[i], path[i + 1], half, Color(0.12, 0.74, 1.0, 0.30), Color(0.16, 0.81, 1.0))
		# Evitem desenes d'anelles de debug per cada punt de corba.
		# La franja blava i els dos extrems mostren la zona transitable.
		for k in [0, path.size() - 1]:
			draw_circle(path[k], half, Color(0.12, 0.74, 1.0, 0.12))
			draw_arc(path[k], half, 0.0, TAU, 28, Color(0.16, 0.81, 1.0), 2.0, true)

func _point_in_corridor_segment(point: Vector2, a: Vector2, b: Vector2, half_width: float) -> bool:
	var closest: Vector2 = Geometry2D.get_closest_point_to_segment(point, a, b)
	return point.distance_to(closest) <= half_width

func _point_in_gallery(point: Vector2) -> bool:
	return _gallery_index_at_position(point, false) >= 0

func _current_room(point: Vector2) -> int:
	if _point_in_room(point, ROOM_A):
		return 0
	if _point_in_room(point, ROOM_B):
		return 1
	return -1

func _source_room_for_crossing() -> int:
	# A tocar de la boca el jugador pot estar dins de la zona blava
	# i fora del polígon retallat de la sala. Conservar l'última sala.
	if _crossing_active:
		return -1
	var room: int = _current_room(_explorer_position)
	if room >= 0:
		return room
	if _point_in_gallery(_explorer_position):
		return _last_room
	for gallery in _galleries:
		for i in range(2):
			var mouth: Vector2 = gallery["a"]["position"] if i == 0 else gallery["b"]["position"]
			var half: float = GALLERY_GEOMETRY.corridor_half_width(gallery["a"], gallery["b"])
			if _explorer_position.distance_to(mouth) <= half + 46.0:
				return i
	return _last_room

func _click_gallery_portal(clicked: Vector2) -> bool:
	var selected_index: int = _gallery_index_at_position(clicked, true)
	if selected_index < 0:
		return false
	if not _crossing_active:
		_select_gallery(selected_index)
		var from_room: int = _source_room_for_crossing()
		if from_room >= 0:
			_order_gallery_crossing(from_room)
	return true

func _click_gallery_floor(clicked: Vector2) -> bool:
	var selected_index: int = _gallery_index_at_position(clicked, false)
	if selected_index < 0:
		return false
	if not _crossing_active:
		_select_gallery(selected_index)
		var from_room: int = _source_room_for_crossing()
		if from_room >= 0:
			_order_gallery_crossing(from_room)
	return true

func _portal_exit_direction(room_index: int) -> Vector2:
	# El punt blau i l'orientació de la boca són la font de veritat.
	var data: Dictionary = _gallery_portal_a if room_index == 0 else _gallery_portal_b
	return GALLERY_GEOMETRY.exit_direction(data)

func _portal_landing(room_index: int) -> Vector2:
	# Des de la boca fins al terra seguint l'orientació pròpia del portal.
	# La geometria de la galeria està obligada a arribar amb la tangent correcta.
	var mouth: Vector2 = _gallery_start if room_index == 0 else _gallery_end
	var inside_direction: Vector2 = _portal_exit_direction(room_index)
	return mouth + inside_direction * PORTAL_WALK_IN

func _order_gallery_crossing(from_room: int) -> void:
	# Aproximacio visible, desaparicio gradual al centre blau,
	# travessa oculta i reaparicio gradual caminant des del centre blau.
	if _crossing_active or _source_room_for_crossing() != from_room:
		return
	_last_room = from_room
	var entry: Vector2 = _gallery_start if from_room == 0 else _gallery_end
	var exit_point: Vector2 = _gallery_end if from_room == 0 else _gallery_start
	var entry_direction: Vector2 = _portal_exit_direction(from_room)
	# L'aproximacio tambe va alineada amb la mateixa recta del portal.
	# L'exit_direction d'una sala mira cap endins de la sala.
	var approach: Vector2 = entry + entry_direction * PORTAL_WALK_IN
	var landing: Vector2 = _portal_landing(1 - from_room)
	_crossing_entry = entry
	_crossing_exit = exit_point
	_crossing_destination = landing
	_crossing_origin = entry
	_crossing_stage = 0
	_crossing_active = true
	_crossing_hidden = false
	# 0=aproximar-se; 1=entrar i esvair-se; 2=tunel invisible;
	# 3=sortir i fer unes passes; 4=arribada completada.
	_waypoints = []
	if _explorer_position.distance_to(entry) > PORTAL_WALK_IN * 0.62:
		_waypoints.append(approach)
	else:
		# Ja està a tocar del llindar: començar la fosa sense retrocedir.
		_crossing_stage = 1
	_waypoints.append_array(_gallery_route_points(from_room))
	_waypoints.append(landing)
	_moving = true

func _walkable_at(point: Vector2) -> bool:
	return _point_in_room(point, ROOM_A) or _point_in_room(point, ROOM_B) or _point_in_gallery(point)

func _is_walkable_segment(start: Vector2, finish: Vector2) -> bool:
	var distance: float = start.distance_to(finish)
	var steps: int = maxi(1, ceili(distance / 6.0))
	for i in range(steps + 1):
		var sample: Vector2 = start.lerp(finish, float(i) / float(steps))
		if not _walkable_at(sample):
			return false
	return true

func _draw_gallery_portal_hotspots() -> void:
	var mouse: Vector2 = get_global_mouse_position()
	for gallery in _galleries:
		for portal_key in ["a", "b"]:
			var mouth: Vector2 = gallery[portal_key]["position"]
			var hovered: bool = mouth.distance_to(mouse) <= GALLERY_PORTAL_CLICK_RADIUS
			var radius: float = GALLERY_PORTAL_CLICK_RADIUS if _show_sockets else (15.0 if hovered else 10.0)
			draw_arc(mouth, radius, 0.0, TAU, 30,
				Color("89f5ed", 0.92) if hovered else Color("68d8cf", 0.52),
				2.5 if hovered else 1.4, true)
			if hovered:
				draw_circle(mouth, 5.0, Color("e2f9f5"))

func _set_explorer_destination(clicked: Vector2) -> void:
	var destination_room: int = _current_room(clicked)
	if destination_room < 0:
		destination_room = _detect_visual_room(clicked)
	if destination_room < 0 and not _point_in_gallery(clicked):
		return
	var source_room: int = _source_room_for_crossing()
	if source_room >= 0 and destination_room >= 0 and source_room != destination_room:
		var selected_index: int = _gallery_nearest_to_room(source_room, _explorer_position)
		_select_gallery(selected_index)
		_order_gallery_crossing(source_room)
		return
	var final_target: Vector2 = clicked
	if destination_room == 0:
		final_target = _snap_to_room_walkable(clicked, ROOM_A)
	elif destination_room == 1:
		final_target = _snap_to_room_walkable(clicked, ROOM_B)
	var route: Array[Vector2] = []
	if source_room == 0 and destination_room == 1:
		route.append_array(_gallery_route_points(0))
	elif source_room == 1 and destination_room == 0:
		route.append_array(_gallery_route_points(1))
	elif source_room == 0 and destination_room < 0:
		route.append(_gallery_start)
	elif source_room == 1 and destination_room < 0:
		route.append(_gallery_end)
	elif source_room < 0 and destination_room == 0:
		route.append(_gallery_start)
	elif source_room < 0 and destination_room == 1:
		route.append(_gallery_end)
	route.append(final_target)
	_crossing_active = false
	_crossing_hidden = false
	_waypoints = route
	_moving = true

func _advance_explorer(delta: float) -> void:
	var remaining: float = WALK_SPEED * delta
	while remaining > 0.0 and not _waypoints.is_empty():
		var target: Vector2 = _waypoints[0]
		var diff: Vector2 = target - _explorer_position
		var distance: float = diff.length()
		if distance < 0.5:
			_explorer_position = target
			_waypoints.remove_at(0)
			if _crossing_active:
				if target.distance_to(_crossing_entry) < 1.0:
					_crossing_stage = 2
				elif target.distance_to(_crossing_exit) < 1.0:
					_crossing_stage = 3
				elif _crossing_stage == 0:
					_crossing_stage = 1
			continue
		_facing_right = diff.x >= 0.0 if absf(diff.x) > 0.5 else _facing_right
		var step: float = minf(remaining, distance)
		var proposed: Vector2 = _explorer_position + diff / distance * step
		# La ruta de la boca s'ha validat en origen: el jugador pot superar
		# el llindar encara que la mascara conservadora no arribi al centre.
		if not _walkable_at(proposed) and not _crossing_active:
			_waypoints.clear()
			_crossing_hidden = false
			break
		_explorer_position = proposed
		remaining -= step
		if step >= distance - 0.01:
			_explorer_position = target
			_waypoints.remove_at(0)
			if _crossing_active:
				if target.distance_to(_crossing_entry) < 1.0:
					_crossing_stage = 2
				elif target.distance_to(_crossing_exit) < 1.0:
					_crossing_stage = 3
				elif _crossing_stage == 0:
					_crossing_stage = 1
	_moving = not _waypoints.is_empty()
	if not _moving and _crossing_active:
		_last_room = 1 - _last_room
		_crossing_active = false
		_crossing_hidden = false
		_crossing_stage = 0
	if _moving:
		_walk_anim += delta
	queue_redraw()

func _crossing_opacity() -> float:
	if not _crossing_active:
		return 1.0
	match _crossing_stage:
		0:
			return 1.0
		1:
			return clampf(_explorer_position.distance_to(_crossing_entry) / PORTAL_FADE_DISTANCE, 0.0, 1.0)
		2:
			return 0.0
		3:
			return clampf(_explorer_position.distance_to(_crossing_exit) / PORTAL_FADE_DISTANCE, 0.0, 1.0)
		_:
			return 1.0

func _draw_explorer() -> void:
	var opacity: float = _crossing_opacity()
	if opacity <= 0.01:
		return
	# Ocultacio progressiva en entrar i aparicio progressiva en sortir.
	var column: int = 0 if _facing_right else 1
	if _moving:
		column = (0 if _facing_right else 1) if int(_walk_anim * 5.0) % 2 == 0 else (3 if _facing_right else 2)
	var frame_row: int = 1 if _moving else 0
	var region: Rect2 = Rect2(Vector2(column, frame_row) * EXPLORER_CELL, EXPLORER_CELL)
	var shadow_center: Vector2 = _explorer_position + Vector2(0.0, 1.0)
	draw_circle(shadow_center, 9.0, Color(0.0, 0.0, 0.0, 0.35 * opacity))
	var rect: Rect2 = Rect2(_explorer_position - Vector2(EXPLORER_RENDER_SIZE.x * 0.5, EXPLORER_RENDER_SIZE.y * 0.85), EXPLORER_RENDER_SIZE)
	draw_texture_rect_region(EXPLORER_ATLAS, rect, region, Color(1.0, 1.0, 1.0, opacity))
	# Petita pols rocosa mentre surt del tunel (sense nous assets).
	if _crossing_active and _crossing_stage == 3 and opacity > 0.04:
		for i in range(5):
			var phase: float = _walk_anim * 2.0 + float(i) * 1.41
			var dust: Vector2 = _explorer_position + Vector2(sin(phase) * (13.0 + float(i)), 2.0 - absf(cos(phase) * 7.0))
			draw_circle(dust, 1.5 + float(i % 2), Color(0.79, 0.39, 0.20, 0.35 * (1.0 - opacity)))

func _draw_room(center: Vector2) -> void:
	# Invertim el PNG de la sala B en l'eix X, conservant l'alçada
	# i la perspectiva isomètrica del sostre i de les parets.
	var visual_scale: Vector2 = Vector2(-ROOM_SCALE, ROOM_SCALE) if _room_is_mirrored(center) else Vector2.ONE * ROOM_SCALE
	draw_set_transform(center, 0.0, visual_scale)
	var texture: Texture2D = ROOM_B_IMAGE if center.distance_to(ROOM_B) < 0.1 else ROOM_IMAGE
	draw_texture(texture, -texture.get_size() * 0.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_classic_gallery(_start: Vector2, _finish: Vector2) -> void:
	# V110: dibuix local per trams. Un unic poligon gegant es podia
	# autoencreuar als girs i generar grans triangles negres.
	# La geometria del recorregut NO es modifica: es la mateixa de F4
	# i la que fa servir l'astronauta.
	var points: Array[Vector2] = _gallery_visual_points()
	if points.size() < 2:
		return
	var half_width: float = _gallery_half_width() + 8.0
	var floor_color := Color("803f2d")
	var ledge_color := Color("462923")
	var ridge_color := Color("6c382c")

	# 1. Terra: cada tram es convex, i les juntes es tanquen amb discs.
	# No fem mai triangulacio sobre el contorn sencer de la galeria.
	for i in range(points.size() - 1):
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var delta: Vector2 = b - a
		if delta.length_squared() < 0.01:
			continue
		var normal: Vector2 = delta.orthogonal().normalized() * half_width
		draw_colored_polygon(PackedVector2Array([
			a - normal, b - normal, b + normal, a + normal
		]), floor_color)
	for point in points:
		draw_circle(point, half_width, floor_color)

	# 2. V111: dues vores CONTINUES, sense quadrilaters independents.
	# Els antics quads de cada segment creaven diagonals fosques i punxes
	# on la normal canviava sobtadament, especialment a la galeria inferior.
	# La normal de cada vertex es calcula amb els segments veins.
	# Limitem el miter per no projectar les vores fora de la corba.
	for sign_value in [-1.0, 1.0]:
		var sign: float = sign_value
		var boundary := PackedVector2Array()
		for i in range(points.size()):
			var tangent: Vector2 = Vector2.ZERO
			if i > 0:
				var before: Vector2 = points[i] - points[i - 1]
				if before.length_squared() > 0.001:
					tangent += before.normalized()
			if i < points.size() - 1:
				var after: Vector2 = points[i + 1] - points[i]
				if after.length_squared() > 0.001:
					tangent += after.normalized()
			if tangent.length_squared() < 0.001:
				tangent = Vector2.RIGHT
			var offset_normal: Vector2 = tangent.normalized().orthogonal()
			boundary.append(points[i] + offset_normal * half_width * sign)
		if boundary.size() < 2:
			continue
		var edge_top := PackedVector2Array()
		for edge_point in boundary:
			edge_top.append(edge_point + Vector2(0.0, -11.0))
		# Un traç gruixut continu dibuixa la paret de roca. La línia
		# superior és només un ressalt subtil, no una costura per tram.
		draw_polyline(edge_top, ledge_color, 12.0, true)
		draw_polyline(edge_top, ridge_color, 2.0, true)
		for edge_point in edge_top:
			draw_circle(edge_point, 5.5, ledge_color)
			draw_circle(edge_point, 1.0, ridge_color)

	# 3. Detall de roca i esquerdes petites, sempre sobre el terra.
	var rng := RandomNumberGenerator.new()
	rng.seed = 621915
	for i in range(points.size() - 1):
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var delta: Vector2 = b - a
		if delta.length_squared() < 0.01:
			continue
		var forward: Vector2 = delta.normalized()
		var sideways: Vector2 = forward.orthogonal()
		var count: int = maxi(1, ceili(delta.length() / 12.0))
		for j in range(count):
			var center: Vector2 = a.lerp(b, (float(j) + 0.5) / float(count))
			var position: Vector2 = center + sideways * rng.randf_range(-half_width * 0.65, half_width * 0.65)
			var line_length: float = rng.randf_range(2.0, 6.0)
			draw_line(position - forward * line_length * 0.5,
				position + forward * line_length * 0.5,
				Color("542a26", 0.64), 1.0, true)

# V70: la cobertura i la descoberta estan separades de la navegació.
# Quan s'assoleix el 90% de la sala, es revela automàticament el 100%.
# Els PNG de sala tenen transparència fora del perímetre.
# La boira s'ha de dibuixar NOMÉS damunt dels píxels reals de sala,
# no a rectangles opacs fora de la cova.
func _fog_cell_inside_room(room_center: Vector2, world_point: Vector2) -> bool:
	var is_b: bool = room_center.distance_to(ROOM_B) < 0.1
	var image: Image = _room_b_alpha_image if is_b else _room_alpha_image
	if image == null:
		return false
	var image_center: Vector2 = ROOM_B_IMAGE_CENTER if is_b else ROOM_IMAGE_CENTER
	var half_step: float = FOG_GRID_STEP * 0.52
	for offset in [Vector2.ZERO, Vector2(-half_step, -half_step), Vector2(half_step, -half_step), Vector2(-half_step, half_step), Vector2(half_step, half_step)]:
		var delta: Vector2 = (world_point + offset - room_center) / ROOM_SCALE
		if _room_is_mirrored(room_center):
			delta.x = -delta.x
		var uv: Vector2 = image_center + delta
		var x: int = roundi(uv.x)
		var y: int = roundi(uv.y)
		if x < 0 or y < 0 or x >= image.get_width() or y >= image.get_height():
			return false
		if image.get_pixel(x, y).a < 0.5:
			return false
	return true

func _initialize_fog() -> void:
	_fog_points = [[], []]
	for room_index in range(2):
		var center: Vector2 = ROOM_A if room_index == 0 else ROOM_B
		var points: Array = []
		var nx: int = ceili(FOG_ROOM_RADII.x * 2.0 / FOG_GRID_STEP)
		var ny: int = ceili(FOG_ROOM_RADII.y * 2.0 / FOG_GRID_STEP)
		for yi in range(ny):
			for xi in range(nx):
				var local := Vector2(-FOG_ROOM_RADII.x + (float(xi) + 0.5) * FOG_GRID_STEP,
					-FOG_ROOM_RADII.y + (float(yi) + 0.5) * FOG_GRID_STEP)
				var normalized := Vector2(local.x / FOG_ROOM_RADII.x, local.y / FOG_ROOM_RADII.y)
				var point: Vector2 = center + FOG_ROOM_OFFSET + local
				if normalized.length_squared() <= 1.0 and _fog_cell_inside_room(center, point):
					points.append(point)
		_fog_points[room_index] = points
	_reset_fog()

func _reset_fog() -> void:
	for room_index in range(2):
		var flags := PackedByteArray()
		flags.resize(_fog_points[room_index].size())
		flags.fill(0)
		_fog_revealed[room_index] = flags
		_fog_percentages[room_index] = 0.0
		_fog_completed[room_index] = false
	queue_redraw()

func _scan_flashlight() -> void:
	var aiming: Vector2 = get_global_mouse_position() - _explorer_position
	if aiming.length_squared() > 64.0:
		_flashlight_facing = aiming.normalized()
	var changed := false
	for room_index in range(2):
		if _fog_completed[room_index]:
			continue
		var flags: PackedByteArray = _fog_revealed[room_index]
		var points: Array = _fog_points[room_index]
		var revealed_count: int = 0
		for i in range(points.size()):
			if flags[i] == 1:
				revealed_count += 1
				continue
			var offset: Vector2 = points[i] - _explorer_position
			var distance_squared: float = offset.length_squared()
			var lit := distance_squared <= FLASHLIGHT_NEAR_RANGE * FLASHLIGHT_NEAR_RANGE
			if not lit and distance_squared <= FLASHLIGHT_RANGE * FLASHLIGHT_RANGE and distance_squared > 0.001:
				lit = _flashlight_facing.dot(offset.normalized()) >= cos(FLASHLIGHT_HALF_ANGLE)
			if lit:
				flags[i] = 1
				revealed_count += 1
				changed = true
		_fog_revealed[room_index] = flags
		var amount: float = float(revealed_count) / maxf(1.0, float(points.size()))
		if amount >= FOG_AUTO_CLEAR_THRESHOLD:
			flags.fill(1)
			_fog_revealed[room_index] = flags
			_fog_completed[room_index] = true
			amount = 1.0
			changed = true
		_fog_percentages[room_index] = amount
	if changed:
		queue_redraw()

func _draw_room_fog() -> void:
	for room_index in range(2):
		if _fog_completed[room_index]:
			continue
		var flags: PackedByteArray = _fog_revealed[room_index]
		for i in range(_fog_points[room_index].size()):
			if flags[i] != 0:
				continue
			var point: Vector2 = _fog_points[room_index][i]
			draw_rect(Rect2(point - Vector2.ONE * FOG_GRID_STEP * 0.5,
				Vector2.ONE * (FOG_GRID_STEP + 0.5)), Color("020509", 0.97), true)

func _fog_reset_rect() -> Rect2:
	var screen_size: Vector2 = get_viewport_rect().size / _camera.zoom
	var top_left: Vector2 = _camera.get_screen_center_position() - screen_size * 0.5
	return Rect2(top_left + Vector2(18.0, 42.0), Vector2(186.0, 40.0))

func _draw_fog_hud() -> void:
	var rect: Rect2 = _fog_reset_rect()
	draw_rect(rect, Color("122c32", 0.95), true)
	draw_rect(rect, Color("60d6d7", 0.96), false, 2.0)
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(12.0, 26.0),
		"RECREAR BOIRA", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("ddf5f2"))
	var top: Vector2 = rect.position + Vector2(0.0, 65.0)
	for room_index in range(2):
		var label_text: String = "SALA %d: %d%%" % [room_index + 1, roundi(_fog_percentages[room_index] * 100.0)]
		draw_string(ThemeDB.fallback_font, top + Vector2(0.0, float(room_index) * 25.0),
			label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17,
			Color("81e7b9") if _fog_completed[room_index] else Color("e5f0f2"))
