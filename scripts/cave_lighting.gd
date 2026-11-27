extends Node2D
var mask: ImageTexture
var signature := 0
var reveal_elapsed := 2.0
var reveal_origin := Vector2.ZERO
var reveal_radius := 1.0
var reveal_level := -1
var reveal_seed := 0
var previous_mask: ImageTexture
const MASK_PADDING := 8
func begin_room_reveal(cave: Dictionary) -> void:
	if mask==null: return
	var game=get_parent()
	previous_mask=ImageTexture.create_from_image(mask.get_image())
	reveal_origin=game.unit_position
	reveal_radius=1.0
	for point in cave.contour: reveal_radius=maxf(reveal_radius,reveal_origin.distance_to(cave.position+point)+80.0)
	reveal_elapsed=0.0
	reveal_level=game.current_level
	reveal_seed=game.world.seed
# V226: al 80% la sala es revela de cop. No conservem la imatge antiga
# ni retardem dos segons l'aparicio visual dels objectes ja generats.
func finish_room_reveal() -> void:
	reveal_elapsed = 2.0
	previous_mask = null
	reveal_level = -1
	signature = -1
	queue_redraw()

func _ready() -> void:
	material = ShaderMaterial.new()
	material.shader = preload("res://shaders/cave_lighting.gdshader")
# V31: la il·luminacio continua animada, pero evitem recalcular el shader
# i la visibilitat 60-144 vegades per segon. Objectiu: 30 Hz.
var _v31_draw_elapsed: float = 0.0
var _v31_last_warning_msec: int = -10000
const V31_LIGHTING_UPDATE_SECONDS: float = 1.0 / 30.0
func _process(_delta: float) -> void:
	reveal_elapsed = minf(2.0, reveal_elapsed + _delta)
	_v31_draw_elapsed += _delta
	if _v31_draw_elapsed >= V31_LIGHTING_UPDATE_SECONDS:
		_v31_draw_elapsed = fmod(_v31_draw_elapsed, V31_LIGHTING_UPDATE_SECONDS)
		queue_redraw()
func _draw() -> void:
	var game = get_parent()
	if game.surface_mode or not game.analysis_mode or game.world.is_empty(): return
	# Mode editor: cap boira ni enfosquiment, sense alterar la mascara real ni el desament.
	if game._wall_editor_active: return
	# F45: actualitza la mascara quan s'obre un tram visible de galeria.
	var gallery_visibility := hash([game.walked_gallery_spans, game.completed_gallery_traces, game.selected_cave, game.inspection_corridor_id, game.isometric_passage_id]) if game._biome_at_depth(game.current_level) == 1 else 0
	var key := hash([game.world.seed, game.current_level, game.revealed_mask, game.explored_caves, gallery_visibility])
	if mask == null or key != signature:
		var _v31_mask_start: int = Time.get_ticks_msec()
		signature = key
		var padded: Vector2i = game.world.grid_size+Vector2i.ONE*MASK_PADDING*2
		var bytes := PackedByteArray()
		bytes.resize(padded.x*padded.y)
		for y in range(game.world.grid_size.y):
			for x in range(game.world.grid_size.x):
				bytes[(y+MASK_PADDING)*padded.x+x+MASK_PADDING]=255 if game.revealed_mask[y*game.world.grid_size.x+x]!=0 else 0
		for cave in game.world.caves:
			var is_complete: bool = game.explored_caves.has(cave.id)
			# V138: una sala parcialment descoberta també ha de revelar les
			# parets del PNG a prop del terra visitat. La regla anterior
			# només aplicava alfa a sales completades i produia grans forats.
			if game._v46_art_biome() and _v138_reveal_room_art(game, cave, bytes, padded, is_complete):
				continue
			if not is_complete:
				continue
			# V228: una sala completada conserva una franja de visibilitat
			# al voltant de les parets, sense alterar el fog-of-war de navegacio.
			# L'exploracio parcial segueix igual; aquest marge nomes s'aplica
			# quan la sala ja ha assolit el llindar de descoberta.
			if game.V169_PROCEDURAL_ROOMS_TEST:
				var cell_size: float = float(game.world.cell_size)
				var edge_margin: float = cell_size * 3.0
				var edge_margin_squared: float = edge_margin * edge_margin
				var floor_bounds: Rect2 = Rect2(cave.position + cave.contour[0], Vector2.ZERO)
				for corner in cave.contour:
					floor_bounds = floor_bounds.expand(cave.position + corner)
				floor_bounds = floor_bounds.grow(edge_margin + cell_size)
				var floor_low: Vector2i = Vector2i((floor_bounds.position / cell_size).floor()).max(Vector2i.ZERO)
				var floor_high: Vector2i = Vector2i((floor_bounds.end / cell_size).ceil()).min(Vector2i(game.world.grid_size) - Vector2i.ONE)
				for cy in range(floor_low.y, floor_high.y + 1):
					for cx in range(floor_low.x, floor_high.x + 1):
						var floor_point: Vector2 = (Vector2(cx, cy) + Vector2.ONE * 0.5) * cell_size - Vector2(cave.position)
						var floor_visible: bool = Geometry2D.is_point_in_polygon(floor_point, cave.contour)
						if not floor_visible:
							for edge_index in range(cave.contour.size()):
								var a: Vector2 = Vector2(cave.contour[edge_index])
								var b: Vector2 = Vector2(cave.contour[(edge_index + 1) % cave.contour.size()])
								if Geometry2D.get_closest_point_to_segment(floor_point, a, b).distance_squared_to(floor_point) <= edge_margin_squared:
									floor_visible = true
									break
						if floor_visible:
							bytes[(cy + MASK_PADDING) * padded.x + cx + MASK_PADDING] = 255
				continue
			var bounds := Rect2(cave.position + cave.contour[0], Vector2.ZERO)
			for corner in cave.contour: bounds = bounds.expand(cave.position + corner)
			bounds = bounds.grow(70.0)
			# F45: dona marge a les cares verticals, que se projecten
			# per damunt del terra. La mascara antiga en tallava la cresta.
			var expanded := Geometry2D.offset_polygon(cave.contour, 44.0 if game._biome_at_depth(game.current_level) == 1 else 20.0)
			var low := Vector2i((bounds.position / game.world.cell_size).floor()).max(-Vector2i.ONE*MASK_PADDING)
			var high := Vector2i((bounds.end / game.world.cell_size).ceil()).min(Vector2i(game.world.grid_size)+Vector2i.ONE*(MASK_PADDING-1))
			for y in range(low.y, high.y + 1):
				for x in range(low.x, high.x + 1):
					var point := (Vector2(x, y) + Vector2.ONE * 0.5) * float(game.world.cell_size) - Vector2(cave.position)
					# Include the already-known wall extrusion above a scanned floor.
					for polygon in expanded:
						if Geometry2D.is_point_in_polygon(point, polygon) or Geometry2D.is_point_in_polygon(point + Vector2(0, 80 if game._biome_at_depth(game.current_level) == 1 else 40), polygon):
							bytes[(y+MASK_PADDING)*padded.x+x+MASK_PADDING] = 255
							break
		# F45: el passadis que JA es dibuixa no ha de tenir cap boira.
		# El terra, les dues parets i les seves crestes comparteixen la mascara.
		# No revelem corredors encara ocults ni alterem revealed_mask/desaments.
		if game._biome_at_depth(game.current_level) == 1:
			_f45_clear_rendered_corridor_fog(game, bytes, padded)
		var image := Image.create_from_data(padded.x,padded.y,false,Image.FORMAT_R8,bytes)
		if mask != null and mask.get_size() == Vector2(image.get_size()): mask.update(image)
		else: mask = ImageTexture.create_from_image(image)
		var _v31_mask_ms: int = Time.get_ticks_msec() - _v31_mask_start
		if _v31_mask_ms >= 40 and Time.get_ticks_msec() - _v31_last_warning_msec >= 5000:
			_v31_last_warning_msec = Time.get_ticks_msec()
			print("[SUBTERRA PERF V31] Reconstruccio mascara boira: %d ms" % _v31_mask_ms)
	var shader := material as ShaderMaterial
	var active: bool = reveal_elapsed<2.0 and reveal_level==game.current_level and reveal_seed==int(game.world.seed)
	shader.set_shader_parameter("reveal_progress",reveal_elapsed/2.0 if active else 1.0)
	shader.set_shader_parameter("previous_revealed",previous_mask if previous_mask!=null else mask)
	shader.set_shader_parameter("reveal_origin",reveal_origin)
	shader.set_shader_parameter("reveal_radius",reveal_radius)
	shader.set_shader_parameter("revealed", mask)
	shader.set_shader_parameter("screen_origin", game.call("_world_to_screen", Vector2.ZERO))
	shader.set_shader_parameter("iso_vertical_ratio", game.call("_v29_lighting_iso_ratio"))
	shader.set_shader_parameter("zoom", game.zoom_level)
	shader.set_shader_parameter("grid_size", Vector2(game.world.grid_size)+Vector2.ONE*MASK_PADDING*2)
	shader.set_shader_parameter("mask_offset",Vector2.ONE*MASK_PADDING*float(game.world.cell_size))
	shader.set_shader_parameter("cell_size", game.world.cell_size)
	shader.set_shader_parameter("helmet", game.call("_world_to_screen", game.unit_position) - Vector2(0, 12.0 * game.zoom_level))
	shader.set_shader_parameter("facing", Vector2(game.explorer_facing.x, game.explorer_facing.y * float(game.call("_v29_lighting_iso_ratio"))))
	shader.set_shader_parameter("beam_on", game.flashlight_on and game.flashlight_charge > 0.0)
	shader.set_shader_parameter("beam_radius", game.call("_flashlight_radius") * game.zoom_level)
	var enemy: Dictionary=game.defence_system.predator(game,game._cave_at_position(game.unit_position))
	var hostile_visible: bool=not enemy.is_empty() and float(enemy.hp)>0 and bool(enemy.alert)
	shader.set_shader_parameter("hostile_on",hostile_visible)
	if hostile_visible:
		shader.set_shader_parameter("hostile",game._world_to_screen(enemy.position)-Vector2(0,7)*game.zoom_level)
	var blockers := PackedVector3Array()
	for detail in game.world.get("ambience_v1", []):
		if detail.kind != 1 or blockers.size() >= 8: continue
		if not game.explored_caves.has(detail.cave_id) and not game._is_revealed(detail.position): continue
		var point: Vector2 = game._world_to_screen(detail.position)
		if get_viewport_rect().grow(100).has_point(point):
			blockers.append(Vector3(point.x,point.y,9.0*game.zoom_level))
	shader.set_shader_parameter("blocker_count",blockers.size())
	blockers.resize(8)
	shader.set_shader_parameter("blockers",blockers)
	var positions := PackedVector2Array()
	var radii := PackedFloat32Array()
	var colors := PackedColorArray()
	var view := get_viewport_rect().grow(150)
	var profile: int = [1,4,7,10,13,16,19,20].find(game._biome_at_depth(game.current_level))
	var crystal_colors := [Color("ffb35b"),Color("78e9ff"),Color("a4eaff"),Color("a0e357"),Color("ff7847"),Color("73efce"),Color("ffe196"),Color("a9f5ff")]
	for detail in game.world.get("ambience_v1", []):
		if detail.kind != 0 or positions.size() >= 8: continue
		if not game.explored_caves.has(detail.cave_id) and not game._is_revealed(detail.position): continue
		var point: Vector2 = game._world_to_screen(detail.position)
		if not view.has_point(point): continue
		positions.append(point)
		radii.append(14.0*game.zoom_level)
		colors.append(crystal_colors[maxi(0,profile)])
	for cave in game.world.caves:
		if not game.call("_room_is_fully_lit", cave.id): continue
		for corner in game.call("_room_lantern_corners", cave.contour):
			var point: Vector2 = game.call("_world_to_screen", game.call("_room_lamp_anchor", cave, corner))
			if view.has_point(point) and positions.size() < 32:
				positions.append(point)
				radii.append(38.0 * game.zoom_level)
				colors.append(Color("ffba70"))
		for pool in game.call("_room_surface_details", cave):
			var point: Vector2 = game.call("_world_to_screen", pool.position)
			if view.has_point(point) and positions.size() < 32:
				positions.append(point)
				radii.append(22.0 * game.zoom_level)
				colors.append(Color("55d4df"))
	for corridor in game.world.corridors:
		if not game.completed_gallery_traces.has(corridor.id): continue
		for i in range(0, corridor.points.size(), 12):
			var point: Vector2 = game.call("_world_to_screen", corridor.points[i])
			if view.has_point(point) and positions.size() < 32:
				positions.append(point)
				radii.append(24.0 * game.zoom_level)
				colors.append(Color("ffba70"))
	# Pad fixed-size shader arrays without introducing phantom lights.
	var count := positions.size()
	positions.resize(32); radii.resize(32); colors.resize(32)
	shader.set_shader_parameter("light_count", count)
	shader.set_shader_parameter("lamps", positions)
	shader.set_shader_parameter("radii", radii)
	shader.set_shader_parameter("inks", colors)
	draw_rect(get_viewport_rect(), Color.WHITE)

# Una sala completada ha de mostrar EXACTAMENT el PNG, incloses les
# parets altes; les galeries continuen depenent de la boira de recorregut.
func _v138_reveal_room_art(game, cave: Dictionary, bytes: PackedByteArray, padded: Vector2i, complete: bool) -> bool:
	var record: Dictionary = game._v44_art_record(cave)
	if record.is_empty():
		return false
	var texture: Texture2D = record["tex"]
	var image: Image = texture.get_image()
	if image == null or image.is_empty():
		return false
	var rect: Rect2 = record["rect"]
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return false
	var cell_size: float = float(game.world.cell_size)
	var corner_0: Vector2 = game._screen_to_world(rect.position)
	var corner_1: Vector2 = game._screen_to_world(rect.end)
	var low_x: int = maxi(0, floori(minf(corner_0.x, corner_1.x) / cell_size) - 2)
	var high_x: int = mini(game.world.grid_size.x - 1, ceili(maxf(corner_0.x, corner_1.x) / cell_size) + 2)
	var low_y: int = maxi(0, floori(minf(corner_0.y, corner_1.y) / cell_size) - 2)
	var high_y: int = mini(game.world.grid_size.y - 1, ceili(maxf(corner_0.y, corner_1.y) / cell_size) + 2)
	for y in range(low_y, high_y + 1):
		for x in range(low_x, high_x + 1):
			var world_point: Vector2 = (Vector2(float(x), float(y)) + Vector2.ONE * 0.5) * cell_size
			var screen_point: Vector2 = game._world_to_screen(world_point)
			if not rect.has_point(screen_point):
				continue
			var uv: Vector2 = (screen_point - rect.position) / rect.size
			var ix: int = clampi(int(uv.x * image.get_width()), 0, image.get_width() - 1)
			var iy: int = clampi(int(uv.y * image.get_height()), 0, image.get_height() - 1)
			if image.get_pixel(ix, iy).a < 0.12:
				continue
			if complete:
				bytes[(y + MASK_PADDING) * padded.x + x + MASK_PADDING] = 255
				continue
			# For partial rooms, use only cells revealed by exploration.
			# Also project the revealed floor up toward the rock wall: the
			# visual wall occupies pixels above its navigable footprint.
			var visible: bool = false
			for shift_y in [0, 2, 4, 6]:
				var sample_y: int = y + shift_y
				if sample_y >= game.world.grid_size.y:
					break
				for shift_x in [-2, 0, 2]:
					var sample_x: int = x + shift_x
					if sample_x < 0 or sample_x >= game.world.grid_size.x:
						continue
					var sample: int = sample_y * game.world.grid_size.x + sample_x
					if game.revealed_mask[sample] != 0:
						visible = true
						break
				if visible:
					break
			# V140: no interrompre el bucle de cel·les X. Cada píxel del PNG
			# ha de decidir la seva visibilitat independentment.
			if visible:
				bytes[(y + MASK_PADDING) * padded.x + x + MASK_PADDING] = 255
	return true

# FASE 45: extreu nomes els trams visibles que el render del joc principal dibuixa.
# No modifica el fog-of-war de navegacio ni el desament de la partida.
func _f45_clear_rendered_corridor_fog(game, bytes: PackedByteArray, padded: Vector2i) -> void:
	var cell_size: float = float(game.world.cell_size)
	var max_x: int = game.world.grid_size.x - 1
	var max_y: int = game.world.grid_size.y - 1
	for corridor in game.world.corridors:
		var spans: Array = []
		# V141: seleccionar o apuntar a una galeria no equival a recórrer-la.
		# Només una travessa completada allibera tota la boira del túnel.
		# En cas contrari, alliberem exclusivament els intervals ja caminats.
		if game.completed_gallery_traces.has(corridor.id):
			spans.append(corridor.points)
		else:
			spans = game._drawn_gallery_spans(corridor)
		if spans.is_empty():
			continue
		# V228: deixar una mica d'espai de visibilitat als costats de
		# cada tram realment recorregut de galeria. El radi de la mascara
		# no canvia ni la col.lisio ni el radi del terra transitable.
		var floor_only: bool = game.V169_PROCEDURAL_ROOMS_TEST
		var radius: float = float(corridor.width) * 0.65 * 0.5 + cell_size * 2.0 if floor_only else float(corridor.width) * 0.65 + 8.0
		var wall_padding: float = 0.0 if floor_only else 60.0
		for span in spans:
			if span.size() < 2:
				continue
			for i in range(span.size() - 1):
				var a: Vector2 = span[i]
				var b: Vector2 = span[i + 1]
				var min_x: int = maxi(0, floori((minf(a.x, b.x) - radius) / cell_size))
				var end_x: int = mini(max_x, ceili((maxf(a.x, b.x) + radius) / cell_size))
				var min_y: int = maxi(0, floori((minf(a.y, b.y) - radius - wall_padding) / cell_size))
				var end_y: int = mini(max_y, ceili((maxf(a.y, b.y) + radius + wall_padding) / cell_size))
				for y in range(min_y, end_y + 1):
					for x in range(min_x, end_x + 1):
						var point := (Vector2(x, y) + Vector2.ONE * 0.5) * cell_size
						var near_floor: bool = Geometry2D.get_closest_point_to_segment(point, a, b).distance_squared_to(point) <= radius * radius
						if floor_only:
							if near_floor:
								bytes[(y + MASK_PADDING) * padded.x + x + MASK_PADDING] = 255
							continue
						var high_point: Vector2 = point + Vector2(0.0, 48.0)
						var near_wall: bool = Geometry2D.get_closest_point_to_segment(high_point, a, b).distance_squared_to(high_point) <= radius * radius
						var low_point: Vector2 = point - Vector2(0.0, 38.0)
						var near_opposite: bool = Geometry2D.get_closest_point_to_segment(low_point, a, b).distance_squared_to(low_point) <= radius * radius
						if near_floor or near_wall or near_opposite:
							bytes[(y + MASK_PADDING) * padded.x + x + MASK_PADDING] = 255
