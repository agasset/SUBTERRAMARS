extends Node2D
var mask: ImageTexture
var _spare_mask: ImageTexture
var _last_mask_image: Image
var signature := 0
var reveal_elapsed := 2.0
var reveal_origin := Vector2.ZERO
var reveal_radius := 1.0
var reveal_bounds := Rect2()
var reveal_level := -1
var reveal_seed := 0
var reveal_cave_id := -1
var previous_mask: ImageTexture
var reveal_preserves_known := false
const ROOM_REVEAL_SECONDS := 3.0
const MASK_PADDING := 32
var _room_mask_cells: Dictionary = {}
var _room_mask_world := 0
var _cover_group_cells := {}
var _walked_floor_cells := {}
func begin_room_reveal(cave: Dictionary, physical_entry: bool = true) -> void:
	var game=get_parent()
	if game == null or game.world.is_empty(): return
	var cave_id := int(cave.get("id", -1))
	if reveal_elapsed < ROOM_REVEAL_SECONDS and reveal_level == game.current_level and reveal_seed == int(game.world.seed) and reveal_cave_id == cave_id:
		var player_inside: bool = game._cave_at_position(game.unit_position) == cave_id
		var origin_inside := Geometry2D.is_point_in_polygon(reveal_origin - cave.position, cave.contour)
		if physical_entry:
			if reveal_preserves_known or not player_inside or origin_inside:
				return
		elif reveal_preserves_known:
			return
	reveal_preserves_known = not physical_entry
	previous_mask = _capture_current_mask(game, reveal_preserves_known)
	reveal_origin=game.unit_position
	reveal_radius=1.0
	reveal_bounds = Rect2(Vector2(cave.position), Vector2.ZERO)
	for point in cave.contour:
		var corner: Vector2 = cave.position + point
		reveal_radius = maxf(reveal_radius, reveal_origin.distance_to(corner) + 80.0)
		reveal_bounds = reveal_bounds.expand(corner)
	reveal_bounds = reveal_bounds.grow(64.0)
	reveal_elapsed=0.0
	reveal_level=game.current_level
	reveal_seed=game.world.seed
	reveal_cave_id=cave_id
	queue_redraw()

func _capture_current_mask(game, include_latest_discovery: bool = false) -> ImageTexture:
	var grid_size: Vector2i = game.world.grid_size
	var padded := grid_size + Vector2i.ONE * MASK_PADDING * 2
	# Keep the last rendered state without a synchronous GPU readback on entry.
	var image: Image = _last_mask_image if mask != null else null
	var use_rendered := image != null and image.get_size() == padded
	if use_rendered and not include_latest_discovery:
		# Keep the rendered texture as the snapshot. Detach on the next write.
		return mask
	var bytes := PackedByteArray()
	if use_rendered:
		bytes = image.get_data()
	else:
		bytes.resize(padded.x * padded.y)
	_add_discovery(bytes, game.revealed_mask, grid_size.x, padded.x)
	return ImageTexture.create_from_image(Image.create_from_data(padded.x, padded.y, false, Image.FORMAT_R8, bytes))

func _add_discovery(bytes: PackedByteArray, revealed: PackedByteArray, width: int, stride: int) -> void:
	# Navigation stores binary cells. Skip undiscovered stretches in native code.
	var i := revealed.find(1)
	while i >= 0:
		@warning_ignore("integer_division")
		var row := i / width
		var offset := MASK_PADDING * (stride + 1 + 2 * row)
		var end := (row + 1) * width
		while i < end and revealed[i] != 0:
			bytes[i + offset] = 255
			i += 1
		i = revealed.find(1, i)

func finish_room_reveal() -> void:
	reveal_elapsed = ROOM_REVEAL_SECONDS
	previous_mask = null
	reveal_preserves_known = false
	reveal_level = -1
	reveal_cave_id = -1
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
	var was_revealing := is_revealing_room()
	reveal_elapsed = minf(ROOM_REVEAL_SECONDS, reveal_elapsed + _delta)
	if was_revealing:
		get_parent().queue_redraw()
	_v31_draw_elapsed += _delta
	if _v31_draw_elapsed >= V31_LIGHTING_UPDATE_SECONDS:
		_v31_draw_elapsed = fmod(_v31_draw_elapsed, V31_LIGHTING_UPDATE_SECONDS)
		queue_redraw()

func is_revealing_room() -> bool:
	var game = get_parent()
	return reveal_cave_id >= 0 and reveal_elapsed < ROOM_REVEAL_SECONDS and game != null and not game.world.is_empty() and reveal_level == game.current_level and reveal_seed == int(game.world.seed)

func room_reveal_progress(cave_id: int) -> float:
	if cave_id != reveal_cave_id or not is_revealing_room():
		return 1.0
	return clampf(reveal_elapsed / ROOM_REVEAL_SECONDS, 0.0, 1.0)

func room_reveal_front_progress(cave_id: int) -> float:
	var progress := room_reveal_progress(cave_id)
	# Same curve as the reveal front in cave_lighting.gdshader.
	return progress * progress * (2.0 - progress)
func room_mask_cells(game, cave: Dictionary) -> PackedInt32Array:
	var padded: Vector2i = game.world.grid_size + Vector2i.ONE*MASK_PADDING*2
	var room_world := hash([game.world.seed,game.current_level,game.world.grid_size])
	if room_world!=_room_mask_world:
		_room_mask_world=room_world
		_room_mask_cells.clear()
	var rock: Dictionary=game._joined_room_wall_data.get(cave.id,{})
	var room_key:=hash([cave.id,rock.get("cache_signature",0),rock.has("visual_fog_cells")])
	if _room_mask_cells.has(room_key):
		return _room_mask_cells[room_key]
	var room_cells := PackedInt32Array()
	var cell_size: float = float(game.world.cell_size)
	# Only the visual mask: the taller shared shell needs its crown
	# exposed around an already scanned floor, not a flat fog cut.
	var edge_margin: float = cell_size * 10.0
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
				room_cells.append((cy+MASK_PADDING)*padded.x+cx+MASK_PADDING)
	for index in rock.get("visual_fog_cells",[]):
		room_cells.append(index)
	_room_mask_cells[room_key]=room_cells
	return room_cells

func _draw() -> void:
	var game = get_parent()
	if game.surface_mode or not game.analysis_mode or game.world.is_empty(): return
	# Mode editor: cap boira ni enfosquiment, sense alterar la mascara real ni el desament.
	if game._wall_editor_active: return
	# F45: actualitza la mascara quan s'obre un tram visible de galeria.
	var gallery_visibility := hash([game.walked_gallery_spans, game.completed_gallery_traces, game.selected_cave, game.inspection_corridor_id, game.isometric_passage_id]) if game._biome_at_depth(game.current_level) == 1 else 0
	var key := hash([game.world.seed, game.current_level, game.revealed_mask, game.explored_caves, gallery_visibility,game._campaign_gallery_cover_visibility_key,game._joined_room_visual_fog_revision])
	if mask == null or key != signature:
		var _v31_mask_start: int = Time.get_ticks_msec()
		signature = key
		var padded: Vector2i = game.world.grid_size+Vector2i.ONE*MASK_PADDING*2
		var bytes := PackedByteArray()
		bytes.resize(padded.x*padded.y)
		var grid: Vector2i = game.world.grid_size
		_add_discovery(bytes, game.revealed_mask, grid.x, padded.x)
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
				for index in room_mask_cells(game,cave): bytes[index] = 255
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
			_clear_campaign_gallery_cover_fog(game,bytes,padded)
		var image := Image.create_from_data(padded.x,padded.y,false,Image.FORMAT_R8,bytes)
		_last_mask_image = image
		# Alternate two textures across physical arrivals. The shader keeps
		# sampling the frozen one until the next reveal starts.
		if mask != null and mask == previous_mask:
			mask = _spare_mask
			_spare_mask = previous_mask
		if mask != null and mask.get_size() == Vector2(image.get_size()): mask.update(image)
		else: mask = ImageTexture.create_from_image(image)
		var _v31_mask_ms: int = Time.get_ticks_msec() - _v31_mask_start
		if _v31_mask_ms >= 40 and Time.get_ticks_msec() - _v31_last_warning_msec >= 5000:
			_v31_last_warning_msec = Time.get_ticks_msec()
			print("[SUBTERRA PERF V31] Reconstruccio mascara boira: %d ms" % _v31_mask_ms)
	var shader := material as ShaderMaterial
	var visual: Dictionary = preload("res://scripts/cave_visual_style.gd").profile(game._biome_at_depth(game.current_level))
	shader.set_shader_parameter("shadow_ink",Vector3(visual.shadow.r,visual.shadow.g,visual.shadow.b))
	var active: bool = reveal_elapsed<ROOM_REVEAL_SECONDS and reveal_level==game.current_level and reveal_seed==int(game.world.seed)
	# Progress lineal: el shader ja suavitza la vora. Aplicar smoothstep aquí
	# també feia accelerar massa el tram final i la paret semblava aparèixer
	# tota de cop.
	var reveal_progress := clampf(reveal_elapsed / ROOM_REVEAL_SECONDS, 0.0, 1.0) if active else 1.0
	shader.set_shader_parameter("reveal_progress", reveal_progress)
	# OXIDAT_54: update small uniforms only; never rebuild the discovery mask per drone step.
	var drone_paths := PackedVector4Array()
	drone_paths.resize(8)
	var drone_count := 0
	if active and reveal_preserves_known and game._biome_at_depth(game.current_level) == 1 and game._room_has_active_drones(reveal_cave_id):
		var job: Dictionary = game._room_light_job
		var origin: Vector2 = game._world_to_screen(Vector2(job.origin))
		var traveled: float = game._room_light_drone_distance()
		for destination in job.targets:
			if drone_count >= 8:
				break
			var length: float = Vector2(job.origin).distance_to(Vector2(destination))
			var fraction := clampf(traveled / maxf(0.01, length), 0.0, 1.0)
			var endpoint: Vector2 = origin.lerp(game._world_to_screen(Vector2(destination)), fraction)
			drone_paths[drone_count] = Vector4(origin.x, origin.y, endpoint.x, endpoint.y)
			drone_count += 1
	shader.set_shader_parameter("drone_reveal_count", drone_count)
	shader.set_shader_parameter("drone_reveal_paths", drone_paths)
	var same_level: bool = reveal_level == game.current_level and reveal_seed == int(game.world.seed)
	shader.set_shader_parameter("previous_revealed", previous_mask if same_level and previous_mask != null else mask)
	shader.set_shader_parameter("reveal_origin",reveal_origin)
	shader.set_shader_parameter("reveal_radius",reveal_radius)
	shader.set_shader_parameter("reveal_bounds", Vector4(reveal_bounds.position.x, reveal_bounds.position.y, reveal_bounds.end.x, reveal_bounds.end.y))
	var room_dim := 0.0
	if reveal_cave_id >= 0 and same_level:
		if game._room_has_active_drones(reveal_cave_id):
			room_dim = 1.0 - float(game._room_drone_light_ramp(reveal_cave_id))
		elif not game._room_is_fully_lit(reveal_cave_id):
			room_dim = 1.0
	shader.set_shader_parameter("room_dim", room_dim)
	if room_dim > 0.0 and game._p81_active() and is_instance_valid(game._p81_preview) and game._p81_preview.world_env != null:
		shader.set_shader_parameter("spatial_background", game._p81_preview.world_env.background_color)
	shader.set_shader_parameter("revealed", mask)
	shader.set_shader_parameter("screen_origin", game.call("_world_to_screen", Vector2.ZERO))
	shader.set_shader_parameter("iso_vertical_ratio", game.call("_v29_lighting_iso_ratio"))
	shader.set_shader_parameter("preview_all_drawn_visible", game._procedural_gallery_test)
	shader.set_shader_parameter("zoom", game.zoom_level)
	shader.set_shader_parameter("grid_size", Vector2(game.world.grid_size)+Vector2.ONE*MASK_PADDING*2)
	shader.set_shader_parameter("mask_offset",Vector2.ONE*MASK_PADDING*float(game.world.cell_size))
	shader.set_shader_parameter("cell_size", game.world.cell_size)
	shader.set_shader_parameter("helmet", game.call("_world_to_screen", game.unit_position) - Vector2(0, 12.0 * game.zoom_level))
	var beam_on: bool = game.flashlight_on and game.flashlight_charge > 0.0
	# Keep the exposure pass from darkening the powered 3D beam during discovery.
	var spatial_beam := false
	if beam_on and game._p81_active() and is_instance_valid(game._p81_preview):
		var preview: Node = game._p81_preview
		if preview.geology_active and not preview.helmet_mode and not preview.diagnostic:
			beam_on = false
			spatial_beam = true
			shader.set_shader_parameter("beam_origin", game._world_to_screen(game.unit_position))
			shader.set_shader_parameter("facing", game.explorer_facing)
	shader.set_shader_parameter("spatial_beam", spatial_beam)
	if beam_on:
		var beam_pose: Dictionary = game.call("_helmet_beam_pose")
		shader.set_shader_parameter("beam_origin", beam_pose.origin)
		shader.set_shader_parameter("facing", beam_pose.facing)
	shader.set_shader_parameter("beam_on", beam_on)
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
	# PATCH 160: independent local light, centered on the portal opening.
	if game._has_teleport_portal(game.current_level):
		var entry: Dictionary = game.world.caves[game.world.entry]
		var portal: Vector2 = game._p157_portal_position(entry)
		if portal.is_finite() and game._v226_room_object_visible(int(entry.id), portal):
			var center: Vector2 = game._world_to_screen(portal) - Vector2(0.0, 20.0 * game.zoom_level)
			if view.has_point(center):
				var pulse := 0.5 + 0.5 * sin(float(Time.get_ticks_msec()) * TAU / 2200.0)
				positions.append(center)
				radii.append(48.0 * game.zoom_level)
				colors.append(Color(0.45, 0.92, 1.0, 1.45 + 0.08 * pulse))
	# Gallery sources take priority and stay under the covered-tunnel pass.
	if game._cave_at_position(game.unit_position)<0:
		for corridor in game.world.corridors:
			if not game._point_inside_corridor(game.unit_position,corridor): continue
			for lamp in game._gallery_light_sites(corridor):
				if not game._gallery_lamp_installed(corridor,int(lamp.index)): continue
				if game._gallery_roof_hides_fixtures() and game.unit_position.distance_to(lamp.position)>30.0: continue
				var point: Vector2 = game._world_to_screen(lamp.position)
				if view.has_point(point) and positions.size()<32:
					positions.append(point)
					radii.append(38.0*game.zoom_level)
					colors.append(Color(1.0,0.78,0.43,1.45))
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
	var oxide_lamps: bool = game._p81_active() and is_instance_valid(game._p81_preview) and game._p81_preview.geology_active and not game._p81_preview.diagnostic
	var fixture_bits := 0
	for cave in game.world.caves:
		if not game._room_lamps_displayed(cave.id): continue
		var room_light_intensity := 1.0 if game.call("_room_is_fully_lit", cave.id) or game._room_has_active_drones(cave.id) or game.world.get("drone_lit_rooms", {}).has(cave.id) else 0.0
		if int(cave.id) == int(game.bio_scan_room):
			var scan_progress: float = clampf(float(game.bio_scan_elapsed) / maxf(0.001, float(game.call("_bio_scan_duration", game.bio_scanner_tier))), 0.0, 1.0)
			room_light_intensity = maxf(room_light_intensity, 0.08 + 0.92 * scan_progress)
		if room_light_intensity <= 0.0: continue
		var anchors: Array = game._room_3d_installed_lamps(cave) if oxide_lamps else game._room_lamp_locations(cave)
		for location in anchors:
			if not game._room_lamp_delivered(cave.id, location): continue
			var lamp_intensity: float = room_light_intensity * float(game._room_drone_light_ramp(cave.id, location))
			if lamp_intensity <= 0.0: continue
			var point: Vector2 = game.call("_world_to_screen", location) - Vector2(0.0, 12.0 * game.zoom_level)
			if oxide_lamps:
				var foot: Vector2 = game._world_to_screen(location)
				point = game._room_lantern_rect(foot,location,game._p81_preview.is_wall_fixture(game,cave,location)).position + Vector2(2.25,3.05)*game.zoom_level
			if view.has_point(point) and positions.size() < 32:
				if oxide_lamps: fixture_bits |= 1 << positions.size()
				positions.append(point)
				radii.append((36.0 if profile==0 else (40.0 if game._procedural_gallery_test else 32.0)) * game.zoom_level * lamp_intensity)
				var power: float = game._tremor_lamp_power(cave.id,location) if oxide_lamps else 1.0
				colors.append(Color(Color("b4dce6") if game._procedural_gallery_test and profile==1 else Color("ffba70"),(0.68 if profile==0 else 0.58) * lamp_intensity * power))
		if game.V169_PROCEDURAL_ROOMS_TEST:
			var wall: Dictionary = game._joined_room_wall_data.get(cave.id,{})
			for socket in wall.get("sockets",[]):
				if not game._mouth_light_is_known(int(socket.get("corridor_id",-1))): continue
				var inward := -0.45 if Vector2(socket.direction).y < -0.25 else 0.30
				var point: Vector2 = game._world_to_screen(cave.position)+game._render_project_delta(socket.center-Vector2(socket.direction)*(float(wall.wall_thickness)+float(socket.width)*inward))*game.zoom_level
				if view.has_point(point) and positions.size()<32:
					positions.append(point)
					radii.append(float(socket.width)*0.85*game.zoom_level)
					colors.append(Color(0.64,0.88,1.0,0.68) if game._procedural_gallery_test and profile==1 else Color(1.0,0.83,0.63,0.68))
		for pool in game.call("_room_surface_details", cave):
			var point: Vector2 = game.call("_world_to_screen", pool.position)
			if view.has_point(point) and positions.size() < 32:
				positions.append(point)
				radii.append(22.0 * game.zoom_level)
				colors.append(Color("55d4df"))
	# Pad fixed-size shader arrays without introducing phantom lights.
	var count := positions.size()
	positions.resize(32); radii.resize(32); colors.resize(32)
	shader.set_shader_parameter("light_count", count)
	shader.set_shader_parameter("fixture_bits", fixture_bits)
	shader.set_shader_parameter("lamps", positions)
	shader.set_shader_parameter("radii", radii)
	shader.set_shader_parameter("inks", colors)
	var fills := PackedVector4Array()
	if game._biome_at_depth(game.current_level)==1:
		for target in game._scenery_occlusion_targets:
			if fills.size()>=48: break
			var rect: Rect2 = target.get("screen_rect",Rect2())
			if rect.size.x<=0.0 or not view.intersects(rect): continue
			var center := rect.get_center()
			var radius := rect.size*0.58
			fills.append(Vector4(center.x,center.y,radius.x,radius.y))
	shader.set_shader_parameter("object_fill_count",fills.size())
	fills.resize(48)
	shader.set_shader_parameter("object_fill_bounds",fills)
	draw_rect(get_viewport_rect(), Color.WHITE)

# Una sala completada ha de mostrar EXACTAMENT el PNG, incloses les
# parets altes; les galeries continuen depenent de la boira de recorregut.
func _v138_reveal_room_art(game, cave: Dictionary, bytes: PackedByteArray, padded: Vector2i, complete: bool) -> bool:
	# Procedural rooms do not use the old room PNG. Its transparent cutouts
	# (including removed props) must never punch holes in the real rock fog.
	if game.V169_PROCEDURAL_ROOMS_TEST: return false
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
func prepare_gallery_cells(game) -> void:
	if not game.V169_PROCEDURAL_ROOMS_TEST or game._procedural_gallery_test: return
	_walked_floor_cells.clear()
	var padded: Vector2i = game.world.grid_size + Vector2i.ONE*MASK_PADDING*2
	if _spare_mask == null or _spare_mask.get_size() != Vector2(padded):
		_spare_mask = ImageTexture.create_from_image(Image.create_empty(padded.x, padded.y, false, Image.FORMAT_R8))
	# Record cell addresses only. Never write into a live discovery mask.
	_f45_clear_rendered_corridor_fog(game, PackedByteArray(), padded, true)

func _f45_clear_rendered_corridor_fog(game, bytes: PackedByteArray, padded: Vector2i, prepare_only := false) -> void:
	var cell_size: float = float(game.world.cell_size)
	var max_x: int = game.world.grid_size.x - 1
	var max_y: int = game.world.grid_size.y - 1
	for corridor in game.world.corridors:
		var spans: Array = []
		# V141: seleccionar o apuntar a una galeria no equival a recórrer-la.
		# Només una travessa completada allibera tota la boira del túnel.
		# En cas contrari, alliberem exclusivament els intervals ja caminats.
		if game._procedural_gallery_test and game._procedural_test_gallery_stubs.has(corridor.id):
			# Preview-only visibility: never mark an external gallery completed.
			spans.append(game._procedural_test_gallery_stubs[corridor.id])
		elif prepare_only or game.completed_gallery_traces.has(corridor.id):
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
		# Keep one footprint per completed gallery. During a crossing only
		# the partial route changes, even when many tunnels are already open.
		var cache_floor: bool = floor_only and (prepare_only or game.completed_gallery_traces.has(corridor.id)) and not game._procedural_gallery_test
		var floor_cells := PackedInt32Array()
		var floor_key := 0
		if cache_floor:
			floor_key = hash([spans,cell_size,padded,radius])
			var cached: Dictionary = _walked_floor_cells.get(corridor.id,{})
			if cached.get("key") == floor_key:
				if prepare_only: continue
				var cells: PackedInt32Array = cached.cells
				for index in cells: bytes[index] = 255
				continue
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
								var index := (y + MASK_PADDING) * padded.x + x + MASK_PADDING
								if not prepare_only: bytes[index] = 255
								if cache_floor: floor_cells.append(index)
							continue
						var high_point: Vector2 = point + Vector2(0.0, 48.0)
						var near_wall: bool = Geometry2D.get_closest_point_to_segment(high_point, a, b).distance_squared_to(high_point) <= radius * radius
						var low_point: Vector2 = point - Vector2(0.0, 38.0)
						var near_opposite: bool = Geometry2D.get_closest_point_to_segment(low_point, a, b).distance_squared_to(low_point) <= radius * radius
						if near_floor or near_wall or near_opposite:
							bytes[(y + MASK_PADDING) * padded.x + x + MASK_PADDING] = 255
		if cache_floor:
			_walked_floor_cells[corridor.id] = {"key":floor_key,"cells":floor_cells}

func _clear_campaign_gallery_cover_fog(game, bytes: PackedByteArray, padded: Vector2i) -> void:
	# Expose only the projected rock of known, actually drawn roof sections.
	# The saved navigation/discovery mask is never changed here. Group four
	# neighbouring rings to bound the work when the cached visual mask updates.
	var cell_size: float = game.world.cell_size
	for cover in game._campaign_visible_gallery_covers:
		var rings: Array = cover.outer_rings
		for first in range(0,rings.size()-1,4):
			var group_key := hash([game.world.seed,game.current_level,cover.origin,rings.slice(first,mini(first+4,rings.size()-1)+1),padded,cell_size])
			if _cover_group_cells.has(group_key):
				for index in _cover_group_cells[group_key]: bytes[index]=255
				continue
			if _cover_group_cells.size()>512: _cover_group_cells.clear()
			var group_cells := PackedInt32Array()
			var points := PackedVector2Array()
			for ring_index in range(first,mini(first+4,rings.size()-1)+1):
				for vertex: Vector3 in rings[ring_index]:
					points.append(Vector2(cover.origin)+Vector2(vertex.x,vertex.z-vertex.y*0.8216446921/0.57))
			var polygon := Geometry2D.convex_hull(points)
			if polygon.size()<3: continue
			var bounds := Rect2(polygon[0],Vector2.ZERO)
			for point in polygon: bounds=bounds.expand(point)
			bounds=bounds.grow(cell_size*0.75)
			var low := Vector2i((bounds.position/cell_size).floor()).max(-Vector2i.ONE*MASK_PADDING)
			var high := Vector2i((bounds.end/cell_size).ceil()).min(Vector2i(game.world.grid_size)+Vector2i.ONE*(MASK_PADDING-1))
			for y in range(low.y,high.y+1):
				for x in range(low.x,high.x+1):
					var point := (Vector2(x,y)+Vector2.ONE*0.5)*cell_size
					var visible := Geometry2D.is_point_in_polygon(point,polygon)
					if not visible:
						for i in range(polygon.size()-1):
							if Geometry2D.get_closest_point_to_segment(point,polygon[i],polygon[i+1]).distance_squared_to(point)<=cell_size*cell_size*0.5625:
								visible=true
								break
					if visible:
						var index := (y+MASK_PADDING)*padded.x+x+MASK_PADDING
						bytes[index]=255
						group_cells.append(index)
			_cover_group_cells[group_key]=group_cells
