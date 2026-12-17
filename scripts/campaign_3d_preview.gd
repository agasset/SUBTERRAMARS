extends Node
const BIOME_ART = preload("res://scripts/biome_art.gd")
const OXIDIZED_CAVE_WALL_3D = "res://assets/biomes/oxidized/textures/paret_cova_3d.png"
var surface_vertex_counts: Array[int] = [0,0,0,0]
var vp: SubViewport
var cam: Camera3D
var mesh_node: MeshInstance3D
var screen: TextureRect
var legend: Label
var layer: CanvasLayer
var tools: Array[SurfaceTool] = []
var cut: float = 0.83
var diagnostic: bool = false
const CACHE_VERSION: int = 130
const CACHE_DIR: String = "user://subterra_mesh_cache/v130"
const DEPTH_CACHE_VERSION: int = 2
var signature: String = ""
var memory_meshes: Dictionary = {}
var memory_order: Array[String] = []
var cache_status: String = "--"
var cache_ms: int = 0
var last_material_mode: String = ""
var cache_fast_key: int = 0
var cache_fast_valid: bool = false
var cache_disk_key: String = ""
const RAM_CACHE_LIMIT: int = 4
var show_legend: bool = true
var fog_test_off: bool = false
var fog_texture: ImageTexture
var gallery_fog_texture: ImageTexture
var gallery_fog_materials: Array[ShaderMaterial] = []
var fog_key: int = 0
var fog_valid: bool = false
var fog_applied_state: Array = []
var fog_size: Vector2i = Vector2i.ZERO
var fog_cell: float = 1.0
var fog_materials: Array[ShaderMaterial] = []
var wall_fog_materials: Array[ShaderMaterial] = []
var gallery_shell_materials: Dictionary = {}
var gallery_floor_materials: Dictionary = {}
var open_gallery_floors: Dictionary = {}
var prop_wall_indices: Dictionary = {}
var geometry_world: Dictionary = {}
var geometry_checked_ms: int = -1000
var geometry_mode_key: Array = []
var prop_clip_material: ShaderMaterial
var prop_clip_texture: ImageTexture
var prop_clip_key: int = -1
var wall_fog_shader: Shader
var object_occlusion_texture: ImageTexture
var classic_floor_materials: Dictionary = {}
var classic_floor_maps: Dictionary = {}
var classic_floor_context: String = ""
const CLASSIC_FLOOR_SHADER = preload("res://scripts/campaign_classic_floor.gdshader")
const FOG_SHADER = preload("res://scripts/campaign_3d_fog.gdshader")
var sockets: Dictionary = {}
var mouth_rings: Dictionary = {}
var rock_noise := FastNoiseLite.new()
const WALL_BANDS: int = 16
const GALLERY_WIDTH_SCALE: float = 0.65
const GALLERY_ARCH_RATIO: float = 0.85
var helmet_mode: bool = false
var helmet_yaw: float = 0.0
var helmet_pitch: float = 0.0
var previous_mouse_mode: int = Input.MOUSE_MODE_VISIBLE
var back: CanvasLayer
var helmet_light: SpotLight3D
var helmet_fill: OmniLight3D
var world_env: Environment
var main_light: DirectionalLight3D
var explorer_light: OmniLight3D
var local_lights: Array[OmniLight3D] = []
var room_lamp_layout_cache: Dictionary = {}
var wall_lamp_anchors: Dictionary = {}
const WALL_LAMP_HEIGHT := 16.0
var room_mouth_cache: Dictionary = {}
var room_lamp_clearance_cache: Dictionary = {}
var room_fog_cells: Dictionary = {}
var base_lights: Array[OmniLight3D] = []
var lift_light: OmniLight3D
var lighting_test: int = 0
var portal_glow_mode: int = 0

func portal_glow_strength() -> float:
	return [0.65, 1.0, 0.0][portal_glow_mode]
var free_headlamp_strength: float = 0.0
var sprite_light_material: ShaderMaterial
var previous_game_material: Material
var sprite_material_owner: CanvasItem
const SPRITE_LIGHT_SHADER = preload("res://scripts/campaign_sprite_light.gdshader")
var mouth_sent: int = 0
var lamp_sent: int = 0
var mouth_positions := PackedVector4Array()
var mouth_axes := PackedVector4Array()
var lamp_pools := PackedVector4Array()
var mouth_beam_debug: Dictionary = {}
var general_view_center := Vector2.ZERO
var mouth_lights: Array[OmniLight3D] = []
const LOCAL_LIGHT_LIMIT: int = 16
const MOUTH_LIGHT_LIMIT: int = 20
var _last_game: Node
const HELMET_EYE_HEIGHT: float = 5.4
const HELMET_LOOK_AHEAD: float = 18.0

func _ready() -> void:
	wall_fog_shader = Shader.new()
	var wall_shader_code: String = FOG_SHADER.code
	wall_fog_shader.code = wall_shader_code.replace("uniform float texture_scale = 0.035;", "uniform float texture_scale = 0.035;\nuniform sampler2D object_cutaway_mask : filter_linear, repeat_disable;\nuniform bool object_cutaway_enabled = false;\nuniform vec3 tunnel_cutaway = vec3(0.0);").replace("    vec3 local_glow", "    if (object_cutaway_enabled) {\n        ALPHA = min(ALPHA, 1.0 - 0.62 * texture(object_cutaway_mask, SCREEN_UV).r);\n    }\n    if (tunnel_cutaway.z > 0.0) {\n        float distance_to_player = length(world_xz - tunnel_cutaway.xy);\n        ALPHA = min(ALPHA, mix(0.035, 1.0, smoothstep(tunnel_cutaway.z * 0.48, tunnel_cutaway.z, distance_to_player)));\n    }\n    vec3 local_glow")
	# Keep rock in the opaque depth pass. Only the faded pixels are removed,
	# so the gallery shell cannot sort in front of a closer room wall.
	wall_fog_shader.code = wall_fog_shader.code.replace("void fragment() {", "void fragment() {\n    float coverage = 1.0;").replace("ALPHA =", "coverage =").replace("min(ALPHA,", "min(coverage,").replace("    vec3 local_glow", "    if (coverage < 1.0) {\n        float pattern = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))));\n        if (pattern >= coverage) { discard; }\n    }\n    vec3 local_glow")
	vp = SubViewport.new()
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(vp)
	var environment_node := WorldEnvironment.new()
	var env := Environment.new()
	world_env = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("080b10")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.93,0.91,0.88)
	env.ambient_light_energy = 0.75
	environment_node.environment = env
	vp.add_child(environment_node)
	var light := DirectionalLight3D.new()
	main_light = light
	light.rotation_degrees = Vector3(-38,-35,0)
	light.light_energy = 1.25
	vp.add_child(light)
	explorer_light = OmniLight3D.new()
	explorer_light.light_color = Color(1.0,0.94,0.82)
	explorer_light.omni_range = 38.0
	explorer_light.light_energy = 0.9
	explorer_light.visible = false
	vp.add_child(explorer_light)
	for i in range(LOCAL_LIGHT_LIMIT):
		var lamp := OmniLight3D.new()
		lamp.light_color = Color(1.0,0.72,0.42)
		lamp.omni_range = 24.0
		lamp.light_energy = 0.95
		lamp.visible = false
		vp.add_child(lamp)
		local_lights.append(lamp)
	for color in [Color("ffb472"),Color("65d9ee")]:
		var fixture := OmniLight3D.new()
		fixture.light_color = color
		fixture.light_energy = 3.5
		fixture.omni_range = 43.0
		fixture.visible = false
		vp.add_child(fixture)
		base_lights.append(fixture)
	lift_light = OmniLight3D.new()
	lift_light.light_color = Color("ffc477")
	lift_light.light_energy = 3.2
	lift_light.omni_range = 33.0
	lift_light.visible = false
	vp.add_child(lift_light)
	for i in range(MOUTH_LIGHT_LIMIT):
		var mouth := OmniLight3D.new()
		mouth.light_color = Color(1.0,0.82,0.60)
		mouth.omni_range = 42.0
		mouth.light_energy = 1.05
		mouth.visible = false
		vp.add_child(mouth)
		mouth_lights.append(mouth)
	mesh_node = MeshInstance3D.new()
	vp.add_child(mesh_node)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.far = 100000.0
	vp.add_child(cam)
	cam.current = true
	helmet_light = SpotLight3D.new()
	helmet_light.light_energy = 3.5
	helmet_light.spot_range = 140.0
	helmet_light.spot_angle = 48.0
	helmet_light.shadow_enabled = false
	helmet_light.visible = false
	vp.add_child(helmet_light)
	helmet_fill = OmniLight3D.new()
	helmet_fill.light_color = Color(1.0,0.87,0.74)
	helmet_fill.light_energy = 1.8
	helmet_fill.omni_range = 90.0
	helmet_fill.visible = false
	vp.add_child(helmet_fill)
	back = CanvasLayer.new()
	back.layer = -1
	add_child(back)
	screen = TextureRect.new()
	screen.texture = vp.get_texture()
	screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_child(screen)
	layer = CanvasLayer.new()
	layer.layer = 109
	add_child(layer)
	var panel := PanelContainer.new()
	layer.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -258
	panel.offset_right = -8
	panel.offset_top = 155
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	legend = Label.new()
	legend.add_theme_font_size_override("font_size",14)
	legend.add_theme_color_override("font_color",Color("ffe45c"))
	legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(legend)
	set_active(false)

func _exit_helmet() -> void:
	if helmet_mode:
		helmet_mode = false
		Input.mouse_mode = previous_mouse_mode
		back.layer = -1
		if is_instance_valid(_last_game): _last_game.queue_redraw()

func _input(event: InputEvent) -> void:
	if not is_instance_valid(screen) or not screen.visible: return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F6:
			if helmet_mode:
				lighting_test = (lighting_test + 1) % 3
			else:
				portal_glow_mode = (portal_glow_mode + 1) % 3
			if is_instance_valid(_last_game):
				sync(_last_game)
				_last_game.queue_redraw()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_F11:
			if helmet_mode:
				_exit_helmet()
			else:
				if not is_instance_valid(_last_game): return
				var facing: Vector2 = _last_game.explorer_facing
				helmet_yaw = facing.angle() if facing.length_squared() > 0.0001 else PI * 0.5
				helmet_pitch = 0.0
				previous_mouse_mode = Input.mouse_mode
				helmet_mode = true
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
				back.layer = 108
			if is_instance_valid(_last_game):
				_last_game.queue_redraw()
				sync(_last_game)
			get_viewport().set_input_as_handled()
			return
		if helmet_mode and event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			get_viewport().set_input_as_handled()
			return
	if helmet_mode and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()
	elif helmet_mode and event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		helmet_yaw += event.relative.x * 0.003
		helmet_pitch = clampf(helmet_pitch - event.relative.y * 0.003, -1.35, 1.35)
		get_viewport().set_input_as_handled()

func set_active(on: bool) -> void:
	if not on:
		_exit_helmet()
		_restore_sprite_light()
	screen.visible = on
	back.visible = on
	back.layer = 108 if helmet_mode else -1
	layer.visible = on and show_legend
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
func sync(game: Node) -> void:
	_last_game = game
	var size: Vector2 = game.get_viewport_rect().size
	vp.size = Vector2i(size)
	vp.scaling_3d_scale = 1.0
	screen.size = size
	layer.visible = screen.visible and show_legend
	game._v47_art_object_projection = false
	var zero: Vector2 = game._world_to_screen(Vector2.ZERO)
	var z: float = maxf(0.01,game.zoom_level)
	var ratio: float = 0.57
	var center := (size*0.5-zero)/z
	var target := Vector3(center.x,0,center.y/ratio)
	if helmet_mode:
		world_env.ambient_light_energy = 1.35
		main_light.light_energy = 1.25
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam.fov = 78.0
		cam.near = 0.05
		cam.far = 100000.0
		var explorer: Vector2 = game.unit_position
		var eye := Vector3(explorer.x, HELMET_EYE_HEIGHT, explorer.y)
		var direction := Vector3(cos(helmet_yaw)*cos(helmet_pitch),sin(helmet_pitch),sin(helmet_yaw)*cos(helmet_pitch))
		var look := eye + direction * HELMET_LOOK_AHEAD
		cam.position = eye
		cam.look_at(look, Vector3.UP)
		helmet_light.visible = true
		helmet_light.position = eye
		helmet_fill.position = eye
		helmet_fill.visible = true
		helmet_light.look_at(look, Vector3.UP)
	else:
		# Keep the cave mostly dark and let the classic local light logic define the room.
		world_env.ambient_light_energy = 0.12 if not diagnostic else 0.75
		main_light.light_energy = 0.06 if not diagnostic else 1.25
		helmet_fill.visible = false
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = size.y/z
		cam.position = target+Vector3(0,ratio,sqrt(1.0-ratio*ratio))*3000.0
		cam.look_at(target,Vector3.UP)
		helmet_light.visible = false
	_prepare_mesh(game)
	var key: String = signature
	# Room materials and the classic weather map depend on the active world.
	# Rebuild them when a new seed, stratum, or generated room layout replaces
	# the mesh; the diagnostic/helmet flags alone are not a complete cache key.
	var material_mode: String = str(diagnostic)+":"+key
	if material_mode != last_material_mode:
		_apply_materials()
		last_material_mode = material_mode
	_sync_classic_floor(game)
	_sync_gallery_cutaway(game)
	_sync_3d_fog(game)
	_sync_local_lights(game,Vector2(target.x,target.z))
	_sync_base_lights(game)
	general_view_center = Vector2(target.x, target.z)
	if helmet_mode:
		_sync_mouth_lights(game, general_view_center)
	_sync_mineral_glow(game,Vector2(target.x,target.z))
	if helmet_mode or diagnostic: _restore_sprite_light()
	legend.text = "OXIDAT_153 · 3D %s\n%d sales · %d galeries\nRetall: %d%%\nCache: %s (%d ms)\nRAM: %d/%d\nF7 Boira 3D: %s\nF9 Original / 3D\nF11 General / casc\nJ/K Retall -/+\nT Materials\nF10 Llegenda\nWASD: caminar (casc)\nRatoli: mirar (casc)\nEsc: cursor / clic: capturar" % ["CASC" if helmet_mode else "GENERAL",game.world.caves.size(),game.world.corridors.size(),roundi(cut*100),cache_status,cache_ms,memory_meshes.size(),RAM_CACHE_LIMIT,"OFF" if (fog_test_off or game.dev_mode) else "ON"]

	if not helmet_mode:
		if game.REFERENCE_MOUTH_PALETTES.has(game._biome_at_depth(game.current_level)):
			legend.text += "\nMaj+F5 · Boques: %s" % ("OXIDADES" if game._compare_oxidized_mouths else "DEL BIOMA")
		legend.text += "\nF6 Terra: %s" % [ ["LLUM 65%", "LLUM 100%", "BASE 115"][portal_glow_mode] ]
		return
	legend.text += "\nF6 Casc: %d %s | boques %d | fanals %d" % [lighting_test,["RADI x2","RADI x2.5","RADI x3"][lighting_test],mouth_sent,lamp_sent]

# Use the original installed lamp positions, without altering the cached mesh.
func has_prepared_stratum(game: Node) -> bool:
	return is_same(geometry_world,game.world) and (helmet_mode or prop_wall_indices.size() == game.world.caves.size())

func prepare_stratum(game: Node, arrival_room: int, progress: Callable = Callable()) -> void:
	_prepare_mesh(game)
	if helmet_mode: return
	_last_game = game
	var prepared_signature: String = signature
	var rooms: Array[int] = []
	if arrival_room >= 0 and arrival_room < game.world.caves.size():
		rooms.append(arrival_room)
	for room in game.world.caves:
		if int(room.id) != arrival_room: rooms.append(int(room.id))
	for i in range(rooms.size()):
		if signature != prepared_signature or not is_same(geometry_world, game.world): return
		if progress.is_valid():
			progress.call(92.0 * float(i) / rooms.size(), "Preparant sala %02d · %d/%d · boques i objectes" % [rooms[i] + 1, i + 1, rooms.size()])
		_prop_wall_index(rooms[i])
		var room: Dictionary = game.world.caves[rooms[i]]
		wall_lamp_anchor(game, room)
		game._prepare_3d_room_props(room, room_mouths(game, rooms[i]))
		_room_fog_cells(room, game.world.grid_size, float(game.world.cell_size))
		room_lamp_layout(game, room)
		await get_tree().process_frame
	if signature != prepared_signature or not is_same(geometry_world, game.world): return
	if progress.is_valid(): progress.call(95.0, "Carregant les últimes textures")
	while not game._v34_environment_pending.is_empty():
		game._v34_pump_environment_images()
		await get_tree().process_frame
		if signature != prepared_signature or not is_same(geometry_world, game.world): return
	_apply_materials()
	last_material_mode = str(diagnostic) + ":" + signature
	_sync_gallery_cutaway(game)
	_sync_3d_fog(game)
	if progress.is_valid(): progress.call(100.0, "Estrat 3D preparat")

func _prepare_mesh(game: Node) -> void:
	# Only geometry fields contribute to the key; discovery and other mutable
	# gameplay data must not invalidate meshes.
	var mode_key: Array = [game.world.get("seed",0),game.current_level,helmet_mode,0 if helmet_mode else roundi(cut*100)]
	var now: int = Time.get_ticks_msec()
	if not is_same(geometry_world,game.world) or mode_key != geometry_mode_key or now-geometry_checked_ms >= 500:
		geometry_world = game.world
		geometry_mode_key = mode_key
		geometry_checked_ms = now
		var geometry_data: Array = []
		for room in game.world.caves:
			geometry_data.append([room.id,room.position,room.radius,room.contour])
		for corridor in game.world.corridors:
			geometry_data.append([corridor.a,corridor.b,corridor.exit_a,corridor.exit_b,corridor.direction_a,corridor.direction_b,corridor.width,corridor.get("width_a",corridor.width),corridor.get("width_b",corridor.width),corridor.points])
		var key_data: Array = [CACHE_VERSION,mode_key[0],mode_key[1],geometry_data,mode_key[2],mode_key[3]]
		var fast_key: int = hash(key_data)
		if not cache_fast_valid or fast_key != cache_fast_key:
			var digest := HashingContext.new()
			digest.start(HashingContext.HASH_SHA256)
			digest.update(var_to_bytes(key_data))
			cache_disk_key = digest.finish().hex_encode()
			cache_fast_key = fast_key
			cache_fast_valid = true
	var key: String = cache_disk_key
	if key != signature:
		_load_or_build(game.world,key)

func _room_visible(game: Node, room_id: int) -> bool:
	return game.dev_mode or game.explored_caves.has(room_id) or room_id == game.current_cave_id

func room_mouths(game: Node, room_id: int) -> Array[Dictionary]:
	if room_mouth_cache.has(room_id): return room_mouth_cache[room_id]
	var exits: Array[Dictionary] = []
	var room: Dictionary = game.world.caves[room_id]
	for corridor in game.world.corridors:
		if int(corridor.a) != room_id and int(corridor.b) != room_id: continue
		var end := "a" if int(corridor.a) == room_id else "b"
		var exit_info := {"corridor_id": corridor.id, "position": corridor["exit_" + end],
			"direction": corridor["direction_" + end], "width": corridor.get("width_" + end, corridor.width)}
		var socket: Dictionary = game._v117_socket(corridor, room_id)
		if not socket.is_empty():
			exit_info["socket"] = socket
			exit_info["feet"] = game._mouth_feet(room, corridor, exit_info, socket.center, false)
		exits.append(exit_info)
	room_mouth_cache[room_id] = exits
	return exits

func room_lamp_is_clear(game: Node, room: Dictionary, point: Vector2, allow_compact: bool = false) -> bool:
	var key := [room.id, point, allow_compact]
	if not room_lamp_clearance_cache.has(key):
		room_lamp_clearance_cache[key] = game._room_3d_lamp_is_clear(point, room) or (allow_compact and game._room_3d_lamp_is_clear(point, room, true))
	return room_lamp_clearance_cache[key]

func wall_lamp_anchor(game: Node, room: Dictionary) -> Vector2:
	if wall_lamp_anchors.has(room.id): return wall_lamp_anchors[room.id]
	var center: Vector2 = room.position
	var chosen := center
	var best := -INF
	var contour: PackedVector2Array = room.contour
	var mouths := room_mouths(game, int(room.id))
	for i in range(contour.size()):
		var edge := contour[i].lerp(contour[(i + 1) % contour.size()], 0.5)
		var point := center + edge.move_toward(Vector2.ZERO, 9.0)
		if not game._point_inside_cave_id(point, int(room.id)): continue
		var clearance := 48.0
		for mouth in mouths:
			clearance = minf(clearance, point.distance_to(Vector2(mouth.position)))
		var score := clearance - edge.y * 0.6
		if score > best:
			best = score
			chosen = point
	wall_lamp_anchors[room.id] = chosen
	return chosen

func _sync_base_lights(game: Node) -> void:
	for light in base_lights: light.visible = false
	var entry: int = int(game.world.entry)
	var enabled: bool = not diagnostic and _room_visible(game,entry) and game._is_biome_workshop(entry)
	var footprint := PackedVector2Array()
	if enabled:
		footprint = game._biome_base_footprint(game.world.caves[entry])
	enabled = enabled and footprint.size() == 4
	var access := Vector2.ZERO
	var equipment := Vector2.ZERO
	if enabled:
		var center: Vector2 = (footprint[0]+footprint[1]+footprint[2]+footprint[3])*0.25
		var front: Vector2 = (footprint[2]+footprint[3])*0.5
		access = front+(front-center).normalized()*4.0
		equipment = (footprint[1]+footprint[2])*0.5
		base_lights[0].position = Vector3(access.x,6.0,access.y)
		base_lights[1].position = Vector3(equipment.x,12.0,equipment.y)
		for light in base_lights: light.visible = true
	var lift_enabled: bool = not diagnostic and _room_visible(game,entry) and game._has_level_elevator(entry)
	var lift_position: Vector2 = game._level_access_position(entry) if lift_enabled else Vector2.ZERO
	lift_light.visible = lift_enabled
	lift_light.position = Vector3(lift_position.x,5.0,lift_position.y)
	for mat in fog_materials:
		mat.set_shader_parameter("base_lights_enabled",enabled)
		mat.set_shader_parameter("base_access_light",access)
		mat.set_shader_parameter("base_equipment_light",equipment)
		mat.set_shader_parameter("lift_light_enabled",lift_enabled)
		mat.set_shader_parameter("lift_light_position",lift_position)

func _sync_local_lights(game: Node, view_center: Vector2) -> void:
	# Refresh room fixtures before reading anchors, just as the draw pass does.
	game._ensure_cave_render_cache()
	var candidates: Array[Dictionary] = []
	var player: Vector2 = game.unit_position
	var reference: Vector2 = player if helmet_mode else view_center
	for room in game.world.caves:
		var room_id: int = int(room.id)
		if not (game.dev_mode or game.explored_caves.has(room_id) or room_id == game.current_cave_id): continue
		var anchors: Array[Vector2]
		if helmet_mode:
			if not game._room_lamps_displayed(room_id): continue
			anchors = game._room_lamp_locations(room)
		else:
			anchors = game._room_3d_installed_lamps(room)
		for anchor in anchors:
			var p: Vector2 = anchor
			if not game._room_lamp_delivered(room_id,p): continue
			var strength: float = game._room_drone_light_ramp(room_id,p)
			# Slightly stronger than the raw 3D version so the room reads like the original 2D lighting.
			var wall_fixture: bool = not helmet_mode and p == wall_lamp_anchor(game, room)
			var height := WALL_LAMP_HEIGHT if wall_fixture else 10.5
			candidates.append({"p":p,"h":height,"energy":1.18*strength,"range":20.0,"color":Color(1.0,0.79,0.57),"distance":p.distance_squared_to(reference)})
	for corridor in game.world.corridors:
		for site in game._gallery_light_sites(corridor):
			if not game._gallery_lamp_installed(corridor,int(site.index)): continue
			var p: Vector2 = site.position
			candidates.append({"p":p,"h":5.0,"energy":0.92,"range":22.0,"color":Color(0.98,0.73,0.47),"distance":p.distance_squared_to(reference)})
	candidates.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return float(a.distance) < float(b.distance))
	for i in range(local_lights.size()):
		var lamp: OmniLight3D = local_lights[i]
		lamp.visible = i < candidates.size() and not diagnostic
		if not lamp.visible: continue
		var item: Dictionary = candidates[i]
		var p: Vector2 = item.p
		lamp.position = Vector3(p.x,float(item.h),p.y)
		lamp.light_energy = float(item.energy) * (1.0 if helmet_mode else 4.0)
		lamp.omni_range = float(item.get("range",24.0)) * (1.0 if helmet_mode else 2.15)
		lamp.light_color = item.get("color",Color(1.0,0.72,0.42))
		lamp.shadow_enabled = not helmet_mode and i < 2
		lamp.shadow_bias = 0.06
	var pools := PackedVector4Array()
	pools.resize(LOCAL_LIGHT_LIMIT)
	var count: int = mini(candidates.size(),LOCAL_LIGHT_LIMIT) if not diagnostic else 0
	for i in range(count):
		var item: Dictionary = candidates[i]
		var p: Vector2 = item.p
		var radius: float = 26.0 * [2.2,2.55,2.9][lighting_test] if not helmet_mode else float(item.get("range",24.0)) * 0.94
		pools[i] = Vector4(p.x,p.y,radius,clampf(float(item.energy)/1.15,0.0,1.0))
	lamp_sent = count
	lamp_pools = pools
	for mat in fog_materials:
		mat.set_shader_parameter("lighting_test",lighting_test)
		mat.set_shader_parameter("helmet_view",helmet_mode)
		mat.set_shader_parameter("lamp_count",count)
		mat.set_shader_parameter("lamp_pools",pools)
	# Free local helmet fill: explored rooms can still have dark corners.
	# This is visual only; do not activate the battery-powered exploration beam.
	var local_exposure: float = 0.0
	for i in range(count):
		var pool: Vector4 = pools[i]
		var distance: float = player.distance_to(Vector2(pool.x, pool.y)) / maxf(pool.z, 1.0)
		local_exposure += (1.0 - smoothstep(0.0, 1.0, distance)) * pool.w
	var courtesy: float = 0.90 * (1.0 - smoothstep(0.30, 0.90, local_exposure))
	var headlamp_strength: float = 1.0 if game.flashlight_on else courtesy
	if helmet_mode or diagnostic: headlamp_strength = 0.0
	free_headlamp_strength = headlamp_strength
	var facing: Vector2 = Vector2(game.explorer_facing).normalized()
	if facing.is_zero_approx(): facing = Vector2.DOWN
	explorer_light.visible = headlamp_strength > 0.0
	explorer_light.light_energy = 2.0 * headlamp_strength
	explorer_light.position = Vector3(player.x,7.0,player.y)
	for mat in fog_materials:
		mat.set_shader_parameter("contact_enabled",not helmet_mode and not diagnostic)
		mat.set_shader_parameter("explorer_contact",player)
	for mat in fog_materials:
		mat.set_shader_parameter("headlamp_origin",player)
		mat.set_shader_parameter("headlamp_axis",facing)
		mat.set_shader_parameter("headlamp_strength",headlamp_strength)

func room_lamp_layout(game: Node, room: Dictionary) -> Array[Vector2]:
	var id: int = int(room.id)
	if room_lamp_layout_cache.has(id): return room_lamp_layout_cache[id]
	var result: Array[Vector2] = []
	var candidates: Array[Vector2] = []
	var center: Vector2 = room.position
	for anchor in game._room_lamp_locations(room):
		if room_lamp_is_clear(game, room, anchor): candidates.append(anchor)
	var contour: PackedVector2Array = room.contour
	for step in range(mini(24, contour.size())):
		var vertex := contour[floori(float(step * contour.size()) / mini(24, contour.size()))]
		for fraction in [0.42, 0.67, 0.82]:
			var point := center + vertex * float(fraction)
			if game._room_3d_lamp_is_clear(point, room):
				candidates.append(point)
	# Sample the interior, not just the perimeter. Prefer strict clearances,
	# then compact placements when the room is cluttered.
	var bounds := Rect2(center, Vector2.ZERO)
	for vertex in contour:
		bounds = bounds.expand(center + vertex)
	var cell: float = maxf(8.0, maxf(bounds.size.x, bounds.size.y) / 30.0)
	var samples: Array[Vector2] = []
	for y in range(ceili(bounds.size.y / cell)):
		for x in range(ceili(bounds.size.x / cell)):
			var point: Vector2 = bounds.position + (Vector2(x,y) + Vector2(0.5,0.5)) * cell
			if not Geometry2D.is_point_in_polygon(point - center, contour): continue
			samples.append(point)
			if room_lamp_is_clear(game, room, point, true): candidates.append(point)
	var target: int = clampi(ceili(samples.size() * cell * cell / 5500.0), 1, 8)
	var uncovered: Array[Vector2] = samples.duplicate()
	while result.size() < 8 and not candidates.is_empty():
		if result.size() >= target and uncovered.size() <= samples.size() * 0.12: break
		var best := Vector2.INF
		var best_score := -INF
		for point in candidates:
			var distance := INF
			for anchor in result: distance = minf(distance, point.distance_to(anchor))
			if distance < 25.0: continue
			var gain := 0
			for sample in uncovered:
				if point.distance_squared_to(sample) <= 48.0 * 48.0: gain += 1
			var score: float = float(gain) + minf(distance, 100.0) * 0.005
			if score > best_score:
				best = point
				best_score = score
		if not best.is_finite(): break
		result.append(best)
		candidates.erase(best)
		uncovered = uncovered.filter(func(sample: Vector2) -> bool: return sample.distance_squared_to(best) > 48.0 * 48.0)
	if result.is_empty(): result.append(wall_lamp_anchor(game, room))
	room_lamp_layout_cache[id] = result
	return result

func _mouth_lights_visible(game: Node, corridor_id: int, room_id: int, threshold: Vector2) -> bool:
	if not helmet_mode:
		return game._room_3d_mouth_visible(room_id, threshold)
	return _room_visible(game, room_id) and (game.dev_mode or game._mouth_light_is_known(corridor_id, room_id))

func sync_painted_mouth_lights(game: Node, poses: Dictionary) -> void:
	_sync_mouth_lights(game, general_view_center, poses)

func _sync_mouth_lights(game: Node, view_center: Vector2, poses: Dictionary = {}) -> void:
	var reference: Vector2 = game.unit_position if helmet_mode else view_center
	var candidates: Array[Dictionary] = []
	for corridor in game.world.corridors:
		for end in ["a", "b"]:
			var room_id: int = int(corridor[end])
			var corridor_id: int = int(corridor.id)
			var threshold: Vector2 = corridor["exit_" + end]
			if not _mouth_lights_visible(game, corridor_id, room_id, threshold): continue
			var axis: Vector2 = -Vector2(corridor["direction_" + end]).normalized()
			var key := Vector2i(room_id, corridor_id)
			var pose: Dictionary = poses.get(key, {})
			var p: Vector2 = pose.get("threshold", threshold + axis * (6.5 if helmet_mode else 0.0))
			axis = pose.get("axis", axis)
			var width := maxf(8.0, float(corridor.get("width_" + end, corridor.width)) * 0.68)
			candidates.append({"key": key, "p": p, "axis": axis, "width": width, "distance": p.distance_squared_to(reference)})
	candidates.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return float(a.distance) < float(b.distance))
	var positions := PackedVector4Array()
	var axes := PackedVector4Array()
	positions.resize(MOUTH_LIGHT_LIMIT)
	axes.resize(MOUTH_LIGHT_LIMIT)
	var count: int = mini(candidates.size(),MOUTH_LIGHT_LIMIT) if not diagnostic else 0
	mouth_beam_debug.clear()
	for i in range(count):
		var item: Dictionary = candidates[i]
		var axis: Vector2 = item.axis
		var width: float = item.width
		# Use the same idea as the classic view: long enough to reach into the room,
		# but softer and less burnt near the opening.
		var center: Vector2 = Vector2(item.p)+axis*(width*0.60-4.0)
		positions[i] = Vector4(center.x,center.y,width*2.35,width*1.10)
		var threshold: Vector2 = item.p
		axes[i] = Vector4(axis.x,axis.y,threshold.x,threshold.y)
		if game._show_mouth_art_directions:
			mouth_beam_debug[item.key] = axes[i]
	mouth_sent = count
	mouth_positions = positions
	mouth_axes = axes
	for mat in fog_materials:
		mat.set_shader_parameter("mouth_count",count)
		mat.set_shader_parameter("portal_floor_strength",portal_glow_strength())
		mat.set_shader_parameter("mouth_positions",positions)
		mat.set_shader_parameter("mouth_axes",axes)
	for i in range(mouth_lights.size()):
		var mouth: OmniLight3D = mouth_lights[i]
		mouth.visible = i < candidates.size() and not diagnostic and (helmet_mode or portal_glow_strength() > 0.0)
		if not mouth.visible: continue
		var item: Dictionary = candidates[i]
		var p: Vector2 = item.p
		mouth.position = Vector3(p.x,6.3,p.y)
		mouth.light_energy = 1.05 * (1.0 if helmet_mode else portal_glow_strength())

func _sync_mineral_glow(game: Node, view_center: Vector2) -> void:
	var candidates: Array[Dictionary] = []
	var reference: Vector2 = game.unit_position if helmet_mode else view_center
	for id in game.material_sites:
		if not game._material_is_visible(int(id)): continue
		var p: Vector2 = game.material_sites[id]
		var colour: Vector3 = Vector3(1.0,0.42,0.12)
		if game._mineral_type(int(id)) == "quars": colour = Vector3(0.65,0.78,1.0)
		elif game._mineral_type(int(id)) == "magnetita": colour = Vector3(0.65,0.48,0.32)
		candidates.append({"p":p,"colour":colour,"distance":p.distance_squared_to(reference)})
	candidates.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return float(a.distance) < float(b.distance))
	var pools := PackedVector4Array()
	var colours := PackedVector4Array()
	pools.resize(16)
	colours.resize(16)
	var count: int = mini(candidates.size(),16) if not diagnostic else 0
	for i in range(count):
		var item: Dictionary = candidates[i]
		var p: Vector2 = item.p
		var colour: Vector3 = item.colour
		pools[i] = Vector4(p.x,p.y,15.0 if helmet_mode else 23.0,0.22 if helmet_mode else 0.75)
		colours[i] = Vector4(colour.x,colour.y,colour.z,0.0)
	for mat in fog_materials:
		mat.set_shader_parameter("mineral_count",count)
		mat.set_shader_parameter("mineral_pools",pools)
		mat.set_shader_parameter("mineral_colours",colours)

func _restore_sprite_light() -> void:
	if is_instance_valid(sprite_material_owner) and sprite_material_owner.material in [sprite_light_material,prop_clip_material]:
		sprite_material_owner.material = previous_game_material
	sprite_material_owner = null
	previous_game_material = null

func _sync_sprite_light(game: Node) -> void:
	if helmet_mode or diagnostic or fog_materials.is_empty():
		_restore_sprite_light()
		return
	if sprite_light_material == null:
		sprite_light_material = ShaderMaterial.new()
		sprite_light_material.shader = SPRITE_LIGHT_SHADER
	if sprite_material_owner != game:
		_restore_sprite_light()
		sprite_material_owner = game as CanvasItem
		previous_game_material = sprite_material_owner.material
		sprite_material_owner.material = sprite_light_material
	var source: ShaderMaterial = fog_materials[0]
	for param in ["lamp_count","lamp_pools","mouth_count","mouth_positions","mouth_axes","mineral_count","mineral_pools","mineral_colours"]:
		sprite_light_material.set_shader_parameter(param,source.get_shader_parameter(param))
	var origin: Vector2 = game._world_to_screen(Vector2.ZERO)
	var scale: Vector2 = Vector2(game.zoom_level,game.zoom_level*0.57)
	sprite_light_material.set_shader_parameter("screen_origin",origin)
	sprite_light_material.set_shader_parameter("screen_scale",scale)

func _load_or_build(world: Dictionary,key: String) -> void:
	mouth_sent = 0
	lamp_sent = 0
	mouth_positions.clear()
	mouth_axes.clear()
	lamp_pools.clear()
	var started: int = Time.get_ticks_msec()
	var path: String = CACHE_DIR.path_join(key+".res")
	var mesh: ArrayMesh = null
	if memory_meshes.has(key):
		mesh = memory_meshes[key] as ArrayMesh
		cache_status = "RAM HIT"
	elif FileAccess.file_exists(path):
		mesh = ResourceLoader.load(path,"ArrayMesh",ResourceLoader.CACHE_MODE_IGNORE) as ArrayMesh
		if mesh != null and mesh.get_surface_count() > 0:
			cache_status = "DISK HIT"
		else:
			mesh = null
	if mesh == null:
		build(world)
		mesh = mesh_node.mesh as ArrayMesh
		cache_status = "MISS / generat"
		var dir_error: int = DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CACHE_DIR))
		if dir_error == OK or dir_error == ERR_ALREADY_EXISTS:
			var temp_path: String = CACHE_DIR.path_join(key+".tmp.res")
			var save_error: int = ResourceSaver.save(mesh,temp_path,ResourceSaver.FLAG_COMPRESS)
			if save_error == OK:
				var rename_error: int = DirAccess.rename_absolute(ProjectSettings.globalize_path(temp_path),ProjectSettings.globalize_path(path))
				if rename_error != OK: cache_status += " / error disc"
			else: cache_status += " / error desat"
		else: cache_status += " / error carpeta"
	mesh_node.mesh = mesh
	memory_meshes[key] = mesh
	memory_order.erase(key)
	memory_order.append(key)
	while memory_order.size() > RAM_CACHE_LIMIT:
		memory_meshes.erase(memory_order.pop_front())
	signature = key
	prop_wall_indices.clear()
	room_lamp_layout_cache.clear()
	wall_lamp_anchors.clear()
	room_mouth_cache.clear()
	room_lamp_clearance_cache.clear()
	room_fog_cells.clear()
	last_material_mode = ""
	cache_ms = Time.get_ticks_msec()-started
	print("[SUBTERRA 3D CACHE] ",cache_status," ",cache_ms," ms ",key.left(12))

# Surface names persist in the disk cache. Each room and gallery keeps its original material selection.
func room_wall_texture(game: Node, room_id: int) -> Texture2D:
	var profile: int = game._biome_at_depth(game.current_level)
	if profile == 1 and not helmet_mode:
		return load(OXIDIZED_CAVE_WALL_3D) as Texture2D
	var variant: int = 1+posmod(hash([game.world.seed,game.current_level,room_id,"wall"]),3)
	var tex: Texture2D = BIOME_ART.material_texture(profile,"paret",variant)
	if tex != null: return tex
	if profile == 1: return game.OXIDIZED_WALLS[variant-1]
	return game._biome_cave_wall_texture()

func cool_portal_colour(biome: int) -> Vector3:
	return Vector3(0.82, 0.76, 1.0) if biome == 4 else Vector3(0.68, 0.86, 1.0)

func _surface_texture(game: Node, kind: String, id: int, surface: int) -> Texture2D:
	var profile: int = game._biome_at_depth(game.current_level)
	if kind == "room":
		if surface == 0:
			var floor_tex: Texture2D = game._get_cave_room_floor_texture(id)
			# Use the original full-resolution asset; do not resize or quantize it.
			return floor_tex
		if surface == 1: return room_wall_texture(game,id)
		if surface == 2: return room_wall_texture(game,id)
		if not helmet_mode: return room_wall_texture(game,id)
		return _cover_texture(game,profile,hash([game.world.seed,game.current_level,id,"room_roof"]))
	var corridor: Dictionary = game.world.corridors[id]
	if surface == 0: return game._v144_gallery_floor_texture(int(corridor.a))
	if surface == 2: return room_wall_texture(game,int(corridor.a))
	if not helmet_mode: return room_wall_texture(game,int(corridor.a))
	return _cover_texture(game,profile,hash([game.world.seed,game.current_level,int(corridor.id),"roof"]))

func _prop_wall_index(room_id: int) -> Dictionary:
	if prop_wall_indices.has(room_id): return prop_wall_indices[room_id]
	var path := CACHE_DIR.path_join("%s-depth%d-room%d.bin" % [signature, DEPTH_CACHE_VERSION, room_id])
	if FileAccess.file_exists(path):
		var cached := FileAccess.open_compressed(path, FileAccess.READ)
		if cached != null:
			var data: Variant = cached.get_var(false)
			if data is Dictionary and data.get("origin") is Vector2i and data.get("size") is Vector2i and data.get("values") is PackedFloat32Array:
				var size: Vector2i = data.size
				if size.x > 0 and size.y > 0 and data.values.size() == size.x * size.y:
					prop_wall_indices[room_id] = data
					return data
	var faces: Array = []
	var old_path := CACHE_DIR.path_join("%s-depth1-room%d.bin" % [signature, room_id])
	if FileAccess.file_exists(old_path):
		var old_file := FileAccess.open_compressed(old_path, FileAccess.READ)
		if old_file != null:
			var old_data: Variant = old_file.get_var(false)
			if old_data is Dictionary and old_data.get("faces") is Array:
				faces = old_data.faces
	var helper = preload("res://scripts/scenery_occlusion.gd")
	if faces.is_empty():
		var walls := ArrayMesh.new()
		var prefix := "room:%d:" % room_id
		for i in range(mesh_node.mesh.get_surface_count()):
			var surface_name: String = mesh_node.mesh.surface_get_name(i)
			if surface_name.begins_with(prefix) and not surface_name.ends_with(":0"):
				walls.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh_node.mesh.surface_get_arrays(i))
		faces = helper.index(walls).faces
	var raster: Dictionary = helper.depth_raster(faces)
	prop_wall_indices[room_id] = raster
	var temporary := path + ".tmp"
	var file := FileAccess.open_compressed(temporary, FileAccess.WRITE)
	if file != null:
		file.store_var(raster, false)
		var written := file.get_error() == OK
		file.close()
		if written:
			DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(path))
	return raster

func sync_prop_clip(game: CanvasItem, targets: Array[Dictionary], zoom: float) -> void:
	if helmet_mode or diagnostic or mesh_node.mesh == null: return
	var view_size: Vector2 = game.get_viewport_rect().size
	var dims := Vector2i((view_size / 3.0).ceil())
	var mouth_count := mouth_sent
	var lamp_count := lamp_sent
	var beam_strength: float = portal_glow_strength()
	var key: int = hash([signature,dims,zoom,targets,mouth_count,mouth_positions,mouth_axes,lamp_count,lamp_pools,beam_strength,free_headlamp_strength,game.unit_position])
	if prop_clip_material == null:
		prop_clip_material = ShaderMaterial.new()
		prop_clip_material.shader = preload("res://scripts/campaign_prop_occlusion.gdshader")
	prop_clip_material.set_shader_parameter("cool_material", game._biome_at_depth(game.current_level) in [4, 7])
	if sprite_material_owner != game:
		_restore_sprite_light()
		sprite_material_owner = game
		previous_game_material = game.material
		game.material = prop_clip_material
	if key == prop_clip_key and prop_clip_texture != null: return
	var pixels := PackedByteArray()
	pixels.resize(dims.x*dims.y*4)
	var cutaway := PackedByteArray()
	cutaway.resize(dims.x * dims.y)
	var affected := PackedInt32Array()
	var foreground := PackedByteArray()
	foreground.resize(dims.x * dims.y)
	var protected_pixels := PackedInt32Array()
	var helper = preload("res://scripts/scenery_occlusion.gd")
	var screen_to_grid: Vector2 = Vector2(dims)/view_size
	var pixel_to_world: Vector2 = Vector2.ONE/(screen_to_grid*zoom)
	# Resolve mouth depth last and feather its influence in sprite space.
	var ordered_targets: Array[Dictionary] = []
	for target in targets:
		if not target.get("mouth_sprite", false): ordered_targets.append(target)
	for target in targets:
		if target.get("mouth_sprite", false): ordered_targets.append(target)
	for target in ordered_targets:
		var room_id: int = target.get("room_id",-1)
		if room_id < 0: continue
		var raster := _prop_wall_index(room_id)
		var raster_origin: Vector2i = raster.origin
		var raster_size: Vector2i = raster.size
		var raster_values: PackedFloat32Array = raster.values
		var on_floor: bool = target.get("on_floor",false)
		var can_reveal: bool = target.get("reveal_behind_wall", false)
		var protect_foreground: bool = target.get("protect_mouth_foreground", false)
		var mouth_sprite: bool = target.get("mouth_sprite",false)
		var lateral_mouth: bool = target.get("mouth_lateral_fit", false)
		var foot: Vector2 = target.get("flat",Vector2.ZERO)
		var beam_light: float = 0.0
		var lantern_light: float = 0.0
		if not on_floor and target.get("light_from_scene",false):
			for i in range(lamp_count):
				var lamp: Vector4 = lamp_pools[i]
				var distance: float = foot.distance_to(Vector2(lamp.x,lamp.y))/maxf(lamp.z,1.0)
				lantern_light = maxf(lantern_light,(1.0-smoothstep(0.05,0.72,distance))*lamp.w)
			for i in range(mouth_count):
				var source: Vector4 = mouth_positions[i]
				var axis: Vector4 = mouth_axes[i]
				var direction := Vector2(axis.x,axis.y)
				var delta := foot-Vector2(axis.z,axis.w)
				var width: float = maxf(1.0,source.z/2.35)
				var forward: float = delta.dot(direction)/width
				var side: float = absf(delta.cross(direction))/width
				var spread: float = lerpf(0.23,1.10,clampf(forward/6.4,0.0,1.0))
				var core: float = 1.0-smoothstep(spread*0.18,spread,side)
				var fade: float = smoothstep(0.0,0.07,forward)*(1.0-smoothstep(1.45,6.4,forward))
				beam_light = maxf(beam_light,core*fade)
		var helmet_near: float = (1.0 - smoothstep(3.0, 29.0, foot.distance_to(game.unit_position))) * free_headlamp_strength
		var sprite_light: int = roundi(255.0*clampf(lantern_light*1.35+beam_light*beam_strength*1.7+helmet_near*0.72,0.0,1.0))
		var projected_foot: Vector2 = helper.project(Vector3(foot.x,0.0,foot.y))
		var screen_foot: Vector2 = game._world_to_screen(Vector2.ZERO) if on_floor else target.screen_foot
		var rect: Rect2 = target.screen_rect
		var grid_center := rect.get_center() * screen_to_grid
		var grid_radius := (rect.size * screen_to_grid * 0.5).max(Vector2.ONE)
		var low := Vector2i((rect.position*screen_to_grid).floor()).max(Vector2i.ZERO)
		var high := Vector2i((rect.end*screen_to_grid).ceil()).min(dims)
		var projection_origin: Vector2 = projected_foot-screen_foot/zoom+pixel_to_world*0.5
		var depth_bias: float = target.get("mouth_depth_bias",0.0)
		var crown_forward: float = target.get("mouth_crown_forward",0.0)
		var mouth_uv := Transform2D.IDENTITY
		var mouth_step := Vector2.ZERO
		if mouth_sprite:
			var bounds: Rect2 = target.mouth_bounds
			var inverse: Transform2D = target.mouth_transform.affine_inverse()
			mouth_uv = Transform2D(inverse.x / screen_to_grid.x / bounds.size,
				inverse.y / screen_to_grid.y / bounds.size, (inverse.origin - bounds.get_center()) / bounds.size)
			mouth_step = mouth_uv.x
		for y in range(low.y,high.y):
			var projected_y: float = projection_origin.y+float(y)*pixel_to_world.y
			var height: float = (projected_foot.y-projected_y)/helper.COS_ELEVATION
			var depth: float = foot.y*helper.COS_ELEVATION+height*helper.SIN_ELEVATION
			if on_floor: depth = projected_y*helper.COS_ELEVATION/helper.SIN_ELEVATION
			var row_bias: float = depth_bias + 15.0*crown_forward*smoothstep(2.0,18.0,height)
			var raster_y := roundi(projected_y * 2.0) - raster_origin.y
			var raster_row := raster_y * raster_size.x
			var row_in_raster := raster_y >= 0 and raster_y < raster_size.y
			var local := mouth_uv * Vector2(float(low.x) + 0.5, float(y) + 0.5)
			for x in range(low.x,high.x):
				var index: int = (y*dims.x+x)*4
				if not on_floor and not mouth_sprite:
					if not target.get("light_from_scene",false):
						pixels[index+2] = 255
					else:
						var edge_distance := ((Vector2(x,y) + Vector2(0.5,0.5) - grid_center) / grid_radius).abs()
						var soft_mask := roundi(255.0 * (1.0 - smoothstep(0.72,1.0,maxf(edge_distance.x,edge_distance.y))))
						pixels[index+1] = maxi(pixels[index+1],soft_mask)
						pixels[index+3] = maxi(pixels[index+3],sprite_light)
				var raster_x := roundi((projection_origin.x + float(x) * pixel_to_world.x) * 2.0) - raster_origin.x
				var wall_depth: float = raster_values[raster_row + raster_x] if row_in_raster and raster_x >= 0 and raster_x < raster_size.x else -INF
				if protect_foreground:
					var edge := ((Vector2(x, y) + Vector2(0.5, 0.5) - grid_center) / grid_radius).abs()
					var protection := roundi(255.0 * (1.0 - smoothstep(0.88, 1.12, maxf(edge.x, edge.y))))
					var mask_index := y * dims.x + x
					if protection > 0 and foreground[mask_index] == 0: protected_pixels.append(mask_index)
					foreground[mask_index] = maxi(foreground[mask_index], protection)
				if mouth_sprite:
					var influence := 1.0 - smoothstep(0.35, 0.62, local.length())
					var covered := smoothstep(0.35, 2.6, wall_depth - depth - row_bias)
					if lateral_mouth:
						# Let the rim stay in front of its own side wall. Fade
						# the override near the edge where it meets the rock.
						var rim := 1.0 - smoothstep(0.40, 0.59, local.length())
						covered *= 1.0 - rim * 0.90
						influence = maxf(influence, rim)
					pixels[index] = roundi(lerpf(float(pixels[index]), covered * 255.0, influence))
					pixels[index + 1] = roundi(float(pixels[index + 1]) * (1.0 - influence))
					local += mouth_step
				elif wall_depth > depth + 0.35:
					pixels[index] = 255
					if can_reveal:
						var distance := ((Vector2(x, y) + Vector2(0.5, 0.5) - grid_center) / grid_radius).length()
						var reveal := roundi(255.0 * (1.0 - smoothstep(0.70, 1.20, distance)))
						var mask_index := y * dims.x + x
						if reveal > 0 and cutaway[mask_index] == 0: affected.append(mask_index)
						cutaway[mask_index] = maxi(cutaway[mask_index], reveal)
	# Preserve some rock over the recovered sprites so the foreground remains legible.
	var has_cutaway := not affected.is_empty()
	if has_cutaway:
		for i in affected:
			var index := i * 4
			pixels[index] = mini(pixels[index], 255 - roundi(float(cutaway[i]) * 0.74))
		var cutaway_image := Image.create_from_data(dims.x, dims.y, false, Image.FORMAT_R8, cutaway)
		if object_occlusion_texture == null or Vector2i(object_occlusion_texture.get_size()) != dims:
			object_occlusion_texture = ImageTexture.create_from_image(cutaway_image)
		else:
			object_occlusion_texture.update(cutaway_image)
	# Floor and mouth targets share the canvas mask. They must not punch a
	# horizontal hole through a foreground subject that is drawn after them.
	for i in protected_pixels:
		var index := i * 4
		pixels[index] = mini(pixels[index], 255 - roundi(float(foreground[i]) * 0.95))
	for mat in wall_fog_materials:
		mat.set_shader_parameter("object_cutaway_enabled", has_cutaway)
		if has_cutaway: mat.set_shader_parameter("object_cutaway_mask", object_occlusion_texture)
	var image := Image.create_from_data(dims.x,dims.y,false,Image.FORMAT_RGBA8,pixels)
	if prop_clip_texture != null and Vector2i(prop_clip_texture.get_size()) == dims:
		prop_clip_texture.update(image)
	else:
		prop_clip_texture = ImageTexture.create_from_image(image)
		prop_clip_material.set_shader_parameter("wall_mask",prop_clip_texture)
	prop_clip_key = key

func _cover_texture(game: Node, profile: int, seed: int) -> Texture2D:
	var variant: int = 1+posmod(seed,3)
	var tex: Texture2D = BIOME_ART.material_texture(profile,"coberta",variant)
	if tex != null: return tex
	if profile == 4: return game.CRYSTALLINE_COVERS[variant-1]
	if profile == 7: return game.GLACIAL_COVERS[variant-1]
	return game._biome_cave_wall_texture()

# Sample the original floor weathering function at the original terrain grid scale.
# The resulting map is material data only; the cached geometry stays unchanged.
func _classic_floor_map(game: Node, room_id: int) -> Dictionary:
	if classic_floor_maps.has(room_id): return classic_floor_maps[room_id]
	var room: Dictionary = game.world.caves[room_id]
	var contour: PackedVector2Array = room.contour
	var bounds := Rect2(contour[0], Vector2.ZERO)
	for point in contour: bounds = bounds.expand(point)
	var step: float = maxf(8.0, float(game.world.cell_size))
	var origin: Vector2 = Vector2(room.position) + (bounds.position / step).floor() * step - Vector2.ONE * step
	var dims := Vector2i((bounds.size / step).ceil()) + Vector2i(4,4)
	var img := Image.create(dims.x, dims.y, false, Image.FORMAT_RGBAH)
	var biome: int = game._biome_at_depth(game.current_level)
	for y in range(dims.y):
		for x in range(dims.x):
			var wp: Vector2 = origin + Vector2(x,y) * step
			var shade: Color = game._oxide29_floor_tint(wp, room)
			if biome in [4, 7]:
				var value := shade.get_luminance()
				shade = Color(value, value * 0.98, value * 1.035) if biome == 4 else Color(value * 0.96, value, value * 1.035)
			elif biome == 10:
				var value := shade.get_luminance()
				shade = Color(value * 1.02, value * 1.02, value * 0.96)
			img.set_pixel(x,y,shade)
	var data: Dictionary = {"texture":ImageTexture.create_from_image(img),"origin":origin - Vector2.ONE * step * 0.5,"extent":Vector2(dims)*step}
	classic_floor_maps[room_id] = data
	return data

func _sync_classic_floor(game: Node) -> void:
	if classic_floor_materials.is_empty(): return
	var occupied: int = game._cave_at_position(game.unit_position)
	var biome: int = game._biome_at_depth(game.current_level)
	var active_tint := Vector3(0.94,0.88,0.82)
	var distant_tint := Vector3(0.82,0.76,0.70)
	match biome:
		4:
			active_tint = Vector3(0.98, 0.96, 1.05)
			distant_tint = Vector3(0.83, 0.82, 0.93)
		7:
			active_tint = Vector3(0.91,0.99,1.05)
			distant_tint = Vector3(0.77,0.86,0.92)
		10:
			active_tint = Vector3(1.0, 1.04, 0.96)
			distant_tint = Vector3(0.83, 0.89, 0.79)
	for room_id in classic_floor_materials:
		var mat: ShaderMaterial = classic_floor_materials[room_id]
		mat.set_shader_parameter("room_tint", active_tint if int(room_id) == occupied else distant_tint)

func _apply_materials() -> void:
	if mesh_node.mesh == null or not is_instance_valid(_last_game): return
	fog_materials.clear()
	fog_applied_state.clear()
	gallery_fog_materials.clear()
	wall_fog_materials.clear()
	prop_clip_key = -1
	gallery_shell_materials.clear()
	gallery_floor_materials.clear()
	open_gallery_floors.clear()
	classic_floor_materials.clear()
	var context: String = str(_last_game.world.get("seed",0))+":"+str(_last_game.current_level)+":"+str(hash(_last_game.world.caves))
	if context != classic_floor_context:
		classic_floor_maps.clear()
		classic_floor_context = context
	var material_pool: Dictionary = {}
	var biome: int = _last_game._biome_at_depth(_last_game.current_level)
	var cool := biome in [4, 7] and not diagnostic and not helmet_mode
	var gardens := biome == 10 and not diagnostic and not helmet_mode
	for i in range(mesh_node.mesh.get_surface_count()):
		var parts: PackedStringArray = mesh_node.mesh.surface_get_name(i).split(":")
		if parts.size() != 3: continue
		var surface: int = int(parts[2])
		var tex: Texture2D = _surface_texture(_last_game,parts[0],int(parts[1]),surface)
		var classic: bool = surface == 0 and parts[0] == "room" and not helmet_mode and not diagnostic and biome in [1, 4, 7, 10]
		if classic and biome == 1: tex = _last_game._oxide41_pixel_floor(tex)
		var period: float = 1.0/0.035
		if surface == 0 and tex != null:
			var uv: Vector2 = _last_game._floor_material_uv(Vector2(1.0,0.0),tex)
			period = 1.0/maxf(0.00001,uv.x)
		var gallery: bool = parts[0] == "gallery"
		var gallery_shell: bool = gallery and surface != 0 and not helmet_mode
		var gallery_floor: bool = gallery and surface == 0 and not helmet_mode
		var key: Array = [tex,surface,period,diagnostic,helmet_mode,gallery,int(parts[1]) if classic or gallery_shell or gallery_floor else -1]
		var mat: ShaderMaterial = material_pool.get(key) as ShaderMaterial
		if mat == null:
			mat = ShaderMaterial.new()
			mat.shader = CLASSIC_FLOOR_SHADER if classic else (wall_fog_shader if surface != 0 else FOG_SHADER)
			if classic:
				var room_id: int = int(parts[1])
				var data: Dictionary = _classic_floor_map(_last_game,room_id)
				mat.set_shader_parameter("weather_map",data.texture)
				mat.set_shader_parameter("weather_origin",data.origin)
				mat.set_shader_parameter("weather_extent",data.extent)
				mat.set_shader_parameter("preserve_floor_colour", gardens or biome == 4)
				mat.set_shader_parameter("vary_floor_pattern", biome in [1, 4])
				classic_floor_materials[room_id] = mat
			var tint: Color = [Color("77b891"),Color("b67b50"),Color("628dc2"),Color("ad8acb")][surface] if diagnostic else Color.WHITE
			mat.set_shader_parameter("rock_texture",tex)
			mat.set_shader_parameter("use_texture",not diagnostic and tex != null)
			mat.set_shader_parameter("floor_surface",surface == 0)
			if surface != 0:
				mat.set_shader_parameter("oxide_wall_lighting", biome == 1 and not diagnostic)
			mat.set_shader_parameter("cool_material", cool)
			if cool:
				mat.set_shader_parameter("cool_portal_colour", cool_portal_colour(biome))
			if surface != 0:
				mat.set_shader_parameter("object_cutaway_enabled",false)
			if not helmet_mode and not diagnostic and not gallery and surface == 1:
				mat.set_shader_parameter("wall_bounce",0.92)
			mat.set_shader_parameter("texture_scale",1.0/period)
			if not diagnostic and not helmet_mode and surface != 0 and biome == 1:
				mat.set_shader_parameter("texture_scale",0.0115)
				mat.set_shader_parameter("rock_detail",0.16)
				mat.set_shader_parameter("stone_grade",0.28)
				tint = Color(1.07,0.82,0.73)
			elif cool and surface != 0:
				mat.set_shader_parameter("texture_scale", 0.0105 if biome == 4 else 0.012)
				if biome == 4:
					mat.set_shader_parameter("rock_detail",0.20)
				tint = Color(0.96, 0.94, 1.05) if biome == 4 else Color(0.88, 0.98, 1.08)
			elif gardens and surface != 0:
				mat.set_shader_parameter("texture_scale", 0.013)
				tint = Color(1.02, 1.08, 0.94)
			mat.set_shader_parameter("tint",tint)
			mat.set_shader_parameter("glow",Vector3.ZERO)
			material_pool[key] = mat
			fog_materials.append(mat)
			if gallery: gallery_fog_materials.append(mat)
			if gallery_floor: gallery_floor_materials[int(parts[1])] = mat
			if surface != 0: wall_fog_materials.append(mat)
			if gallery_shell:
				var corridor_index: int = int(parts[1])
				if not gallery_shell_materials.has(corridor_index):
					gallery_shell_materials[corridor_index] = []
				gallery_shell_materials[corridor_index].append(mat)
		mesh_node.set_surface_override_material(i,mat)

func _sync_gallery_cutaway(game: Node) -> void:
	if gallery_shell_materials.is_empty(): return
	var player: Vector2 = game.unit_position
	var outside_room: bool = not diagnostic and game._cave_at_position(player) < 0
	var open_floors: Dictionary = {}
	var show_all: bool = fog_test_off or game.dev_mode or diagnostic
	for index in gallery_shell_materials:
		var corridor: Dictionary = game.world.corridors[index]
		var in_tunnel: bool = outside_room and game._point_inside_corridor(player,corridor)
		var explored: bool = in_tunnel or game.completed_gallery_traces.has(corridor.id) or game.walked_gallery_spans.has(corridor.id)
		if explored: open_floors[corridor.id] = true
		if gallery_floor_materials.has(index):
			gallery_floor_materials[index].set_shader_parameter("gallery_floor_hidden", not (show_all or explored))
		var cutaway := Vector3(player.x,player.y,34.0 if in_tunnel else 0.0)
		for mat in gallery_shell_materials[index]:
			mat.set_shader_parameter("tunnel_cutaway",cutaway)
	open_gallery_floors = open_floors

# Visual mask in world X/Z, independent of geometry cache and camera projection.
func _room_fog_cells(room: Dictionary, dims: Vector2i, cell: float) -> PackedInt32Array:
	var key := [room.id, dims, cell]
	if room_fog_cells.has(key): return room_fog_cells[key]
	var cells := PackedInt32Array()
	var poly := PackedVector2Array()
	for point in room.contour: poly.append(Vector2(point) + Vector2(room.position))
	if poly.size() >= 3:
		for expanded in Geometry2D.offset_polygon(poly, 27.0):
			if expanded.is_empty(): continue
			var bounds := Rect2(expanded[0], Vector2.ZERO)
			for point in expanded: bounds = bounds.expand(point)
			for y in range(maxi(0, floori(bounds.position.y / cell)), mini(dims.y, ceili(bounds.end.y / cell) + 1)):
				for x in range(maxi(0, floori(bounds.position.x / cell)), mini(dims.x, ceili(bounds.end.x / cell) + 1)):
					if Geometry2D.is_point_in_polygon((Vector2(x,y) + Vector2(0.5, 0.5)) * cell, expanded):
						cells.append(y * dims.x + x)
	room_fog_cells[key] = cells
	return cells

func _sync_3d_fog(game: Node) -> void:
	var enabled: bool = not fog_test_off and not game.dev_mode
	var dims: Vector2i = game.world.grid_size
	var cell: float = float(game.world.cell_size)
	var revealed: PackedByteArray = game.revealed_mask
	if dims.x <= 0 or dims.y <= 0 or cell <= 0.0 or revealed.size() != dims.x*dims.y:
		if fog_applied_state != [false]:
			for mat in fog_materials: mat.set_shader_parameter("fog_enabled", false)
			fog_applied_state = [false]
		return
	if enabled:
		var key: int = hash([signature,helmet_mode,dims,cell,revealed,game.explored_caves.keys(),game.completed_gallery_traces,game.walked_gallery_spans,game.current_cave_id,game.selected_cave,open_gallery_floors])
		if not fog_valid or key != fog_key:
			var pixels := PackedByteArray()
			pixels.resize(dims.x*dims.y)
			# One-cell margin prevents the grid edge cutting a revealed gallery.
			for y in range(dims.y):
				for x in range(dims.x):
					if revealed[y*dims.x+x] == 0: continue
					for yy in range(maxi(0,y-1),mini(dims.y,y+2)):
						for xx in range(maxi(0,x-1),mini(dims.x,x+2)):
							pixels[yy*dims.x+xx] = 255
			# Fully discovered rooms include their outer rock thickness, not just floor.
			for room in game.world.caves:
				if not game.explored_caves.has(room.id): continue
				for index in _room_fog_cells(room, dims, cell):
					pixels[index] = 255
			var image := Image.create_from_data(dims.x,dims.y,false,Image.FORMAT_R8,pixels)
			if fog_texture == null or fog_size != dims:
				fog_texture = ImageTexture.create_from_image(image)
			else:
				fog_texture.update(image)
			if not helmet_mode:
				gallery_fog_texture = _build_gallery_fog(game,dims,cell)
			fog_size = dims
			fog_cell = cell
			fog_key = key
			fog_valid = true
	var applied_state: Array = [enabled and fog_valid, fog_key, helmet_mode]
	if applied_state == fog_applied_state: return
	fog_applied_state = applied_state
	for mat in fog_materials:
		mat.set_shader_parameter("fog_enabled",enabled and fog_valid)
		if fog_valid:
			var mask: ImageTexture = gallery_fog_texture if not helmet_mode and gallery_fog_materials.has(mat) else fog_texture
			mat.set_shader_parameter("fog_mask",mask)
			mat.set_shader_parameter("fog_extent",Vector2(fog_size)*fog_cell)

func _gallery_preview_spans(game: Node, corridor: Dictionary) -> Array[PackedVector2Array]:
	if open_gallery_floors.has(corridor.id):
		return game._oxide58_gallery_spans(corridor)
	var spans: Array[PackedVector2Array] = []
	for end in ["a", "b"]:
		var room_id: int = int(corridor[end])
		var threshold: Vector2 = corridor["exit_" + end]
		if not game._room_3d_mouth_visible(room_id, threshold): continue
		var exit_info := {"position": threshold, "direction": corridor["direction_" + end]}
		var stub: PackedVector2Array = game._isometric_exit_stub(exit_info, corridor, game.world.caves[room_id])
		if stub.size() > 2:
			spans.append(stub.slice(1))
	return spans

func _build_gallery_fog(game: Node, dims: Vector2i, cell: float) -> ImageTexture:
	# Room fog is widened to show the rock shell. Galleries instead follow the
	# original visible route spans, so that widening cannot expose the tunnel.
	var pixels := PackedByteArray()
	pixels.resize(dims.x*dims.y)
	for corridor in game.world.corridors:
		var width: float = maxf(float(corridor.get("width_a",corridor.width)),float(corridor.get("width_b",corridor.width)))
		var half_width: float = width*GALLERY_WIDTH_SCALE*0.5 + cell
		for span in _gallery_preview_spans(game, corridor):
			for i in range(1,span.size()):
				var a: Vector2 = span[i-1]
				var b: Vector2 = span[i]
				var axis: Vector2 = (b-a).normalized()
				if axis.is_zero_approx(): continue
				var length: float = a.distance_to(b)
				var bounds: Rect2 = Rect2(a,Vector2.ZERO).expand(b).grow(half_width)
				for y in range(maxi(0,floori(bounds.position.y/cell)),mini(dims.y,ceili(bounds.end.y/cell))):
					for x in range(maxi(0,floori(bounds.position.x/cell)),mini(dims.x,ceili(bounds.end.x/cell))):
						var delta := (Vector2(x,y)+Vector2(0.5,0.5))*cell-a
						var along: float = delta.dot(axis)
						if along >= -cell and along <= length+cell and absf(delta.cross(axis)) <= half_width:
							pixels[y*dims.x+x] = 255
	var image := Image.create_from_data(dims.x,dims.y,false,Image.FORMAT_R8,pixels)
	if gallery_fog_texture != null and Vector2i(gallery_fog_texture.get_size()) == dims:
		gallery_fog_texture.update(image)
		return gallery_fog_texture
	return ImageTexture.create_from_image(image)

func tri(s: int,a: Vector3,b: Vector3,c: Vector3,n: Vector3) -> void:
	var normal := (c-a).cross(b-a)
	if normal.length_squared()<0.00001: return
	surface_vertex_counts[s] += 3
	var vertices: Array[Vector3] = [a,b,c]
	if normal.dot(n)<0:
		vertices = [a,c,b]
		normal = -normal
	for p in vertices:
		tools[s].set_normal(normal.normalized())
		tools[s].set_uv(Vector2(p.x+p.z*0.37,p.y+p.z*0.73)*0.035 if s!=0 else Vector2(p.x,p.z)*0.035)
		tools[s].add_vertex(p)
func quad(s:int,a:Vector3,b:Vector3,c:Vector3,d:Vector3,n:Vector3)->void:
	tri(s,a,b,c,n)
	tri(s,a,c,d,n)
func v(p:Vector2,h:float=0.0)->Vector3:
	return Vector3(p.x,h,p.y)
func build(world: Dictionary) -> void:
	rock_noise.seed = int(hash(world.get("seed",0)) & 0x7fffffff)
	rock_noise.frequency = 0.045
	rock_noise.fractal_octaves = 3
	sockets.clear()
	mouth_rings.clear()
	for corridor_index in range(world.corridors.size()):
		var corridor: Dictionary = world.corridors[corridor_index]
		for end in ["a","b"]:
			var mouth: Vector2 = corridor["exit_"+end]
			var direction: Vector2 = Vector2(corridor["direction_"+end]).normalized()
			var width: float = float(corridor.get("width_"+end,corridor.width))*GALLERY_WIDTH_SCALE
			var id: int = int(corridor[end])
			if not sockets.has(id): sockets[id]=[]
			sockets[id].append({"p":mouth,"d":direction,"w":width,"h":width*GALLERY_ARCH_RATIO,"key":str(corridor_index)+end})
	var mesh := ArrayMesh.new()
	for room in world.caves:
		_begin_surface_group()
		room_mesh(room)
		_commit_surface_group(mesh,"room",int(room.id))
	for corridor_index in range(world.corridors.size()):
		_begin_surface_group()
		gallery_mesh(world.corridors[corridor_index],corridor_index)
		_commit_surface_group(mesh,"gallery",corridor_index)
	mesh_node.mesh = mesh

func _begin_surface_group() -> void:
	tools.clear()
	surface_vertex_counts = [0,0,0,0]
	for i in range(4):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		tools.append(st)

func _commit_surface_group(mesh: ArrayMesh,kind: String,id: int) -> void:
	for i in range(4):
		if surface_vertex_counts[i] == 0: continue
		if not helmet_mode and kind == "room" and i in [1,2]:
			tools[i].generate_normals()
		tools[i].commit(mesh)
		mesh.surface_set_name(mesh.get_surface_count()-1,"%s:%d:%d" % [kind,id,i])

func room_mesh(room: Dictionary) -> void:
	var center: Vector2 = room.position
	var contour: PackedVector2Array = room.contour
	var points := PackedVector2Array()
	for i in range(contour.size()):
		var a:Vector2 = center+contour[i]
		var b:Vector2 = center+contour[(i+1)%contour.size()]
		var steps:int = maxi(1,ceili(a.distance_to(b)/2.0))
		for j in range(steps): points.append(a.lerp(b,float(j)/steps))
	var sections: Array[Dictionary] = []
	var base_wall: float = clampf(float(room.radius)*0.48,24.0,65.0)
	var wall: float = base_wall * (2.0 if helmet_mode else 1.48)
	# Stable room-scale thickness; preserve the inner contour and 7-unit sockets.
	var room_variation: float = rock_noise.get_noise_2d(center.x+173.0,center.y-281.0)
	var room_thickness: float = clampf(4.5+float(room.radius)*0.065+room_variation*4.0,6.0,19.0)
	for p in points:
		var n:Vector2 = (p-center).normalized()
		var inner:Vector2 = p
		var outer:Vector2 = p+n*7.0
		var sill:float = 0.0
		var portal:bool = false
		var portal_key: String = ""
		var protection: float = 1.0
		var shoulder_weight: float = 0.0
		var shoulder_height: float = 0.0
		var shoulder_landing: Vector2 = p
		var shoulder_normal: Vector2 = n
		var mouth_cutaway: float = 0.0
		for socket in sockets.get(int(room.id),[]):
			var delta:Vector2 = p-Vector2(socket.p)
			var direction:Vector2 = socket.d
			var across:float = delta.dot(direction.orthogonal())
			var half:float = float(socket.w)*0.5
			protection = minf(protection, smoothstep(half+10.0,half+30.0,delta.length()))
			var along: float = absf(delta.dot(direction))
			var near_socket: float = 1.0 - smoothstep(maxf(10.0,half),maxf(10.0,half)+12.0,along)
			var weight: float = near_socket * (1.0 - smoothstep(half,half+maxf(16.0,half),absf(across)))
			# Lower the near jamb of lateral mouths where it projects in front
			# of the throat. The far jamb and the aperture profile stay intact.
			var toward_camera: float = across*signf(direction.orthogonal().y)
			var near_jamb: float = smoothstep(half*0.52,half*0.94,toward_camera)
			near_jamb *= 1.0-smoothstep(half,half+maxf(12.0,half),toward_camera)
			mouth_cutaway = maxf(mouth_cutaway,near_jamb*near_socket*smoothstep(0.52,0.88,absf(direction.x)))
			if weight > shoulder_weight:
				shoulder_weight = weight
				shoulder_height = float(socket.h) + clampf(float(socket.w)*0.30,7.0,18.0)
				shoulder_landing = Vector2(socket.p)+direction.orthogonal()*across
				shoulder_normal = direction
			if not portal and absf(across)<=half and along<maxf(10.0,half):
				inner = Vector2(socket.p)+direction.orthogonal()*across
				outer = inner+direction*7.0
				sill = float(socket.h)*sqrt(maxf(0.0,1.0-pow(across/half,2)))
				portal = true
				portal_key = str(socket.key)
				protection = 0.0
		if not helmet_mode:
			# Continue the entrance plane into the solid shoulder before it
			# bends back to the cave contour. The aperture itself stays fixed.
			n = n.lerp(shoulder_normal,shoulder_weight).normalized()
			if not portal:
				var shoulder_shift: Vector2 = shoulder_landing-p
				inner = p+shoulder_shift*shoulder_weight
		# Broad, smooth height changes; retain the exact v92 profile near sockets.
		var ridge: float = rock_noise.get_noise_2d(p.x,p.y)
		var broad: float = rock_noise.get_noise_2d(p.x*0.32+419.0,p.y*0.32-137.0)
		var room_height_factor: float = clampf(0.96+room_variation*0.42+(float(room.radius)-65.0)*0.002,0.78,1.30)
		var full_height: float = wall*room_height_factor*clampf(1.0+broad*0.36+ridge*0.08,0.78,1.22)
		var front: float = smoothstep(-0.15,0.95,n.y)
		var old_top: float = wall if helmet_mode else lerpf(wall,maxf(3.0,base_wall*(1.0-cut)),front)
		var new_top: float = full_height if helmet_mode else lerpf(full_height,maxf(3.0,base_wall*(1.0-cut))*(1.0+broad*0.12),front)
		var top: float = maxf(2.0,lerpf(old_top,new_top,protection))
		if not helmet_mode:
			# Raise the room wall around the full arch, including its shoulders.
			# Only the crown moves: the gallery still shares the same lower ring.
			top = lerpf(top,maxf(top,shoulder_height),shoulder_weight)
			top = lerpf(top,minf(top,maxf(sill+3.0,base_wall*0.30)),mouth_cutaway*0.86)
		if portal: top=maxf(top,sill+2.0)
		var local_thickness: float = clampf(room_thickness*(1.0+ridge*0.55),6.0,23.0)
		if not portal:
			outer = inner+n*lerpf(7.0,local_thickness,protection)
		sections.append({"i":inner,"o":outer,"s":sill,"t":top,"p":portal,"key":portal_key,"n":n,"protect":protection,"vault":clampf(float(room.radius)*0.08,3.0,9.0)*(1.0-front)})
	# Floor and wall use the same inner boundary, including projected mouth samples.
	var inner_points := PackedVector2Array()
	var ceiling_heights: Dictionary = {}
	for section in sections:
		var boundary_point: Vector2 = Vector2(section.i)
		inner_points.append(boundary_point)
		ceiling_heights[boundary_point] = float(section.t)
	var indices := Geometry2D.triangulate_polygon(inner_points)
	var floor_heights: Dictionary = {}
	for i in range(0,indices.size(),3):
		_floor_triangle(inner_points[indices[i]],inner_points[indices[i+1]],inner_points[indices[i+2]],inner_points,floor_heights)
	# Capture each contiguous mouth run, including its zero-height shoulders.
	for socket in sockets.get(int(room.id),[]):
		var best: Array[int] = []
		for i in range(sections.size()):
			if sections[i].key != socket.key or sections[posmod(i-1,sections.size())].key == socket.key: continue
			var run: Array[int] = [posmod(i-1,sections.size())]
			var j: int = i
			while sections[j].key == socket.key and run.size() < sections.size():
				run.append(j)
				j = (j+1)%sections.size()
			run.append(j)
			if run.size() > best.size(): best = run
		if best.size() >= 3:
			var ring := PackedVector3Array()
			for idx in best:
				var section: Dictionary = sections[idx]
				ring.append(v(section.o,section.s))
			var lateral: Vector2 = Vector2(socket.d).orthogonal()
			if (Vector2(ring[ring.size()-1].x,ring[ring.size()-1].z)-Vector2(ring[0].x,ring[0].z)).dot(lateral) < 0.0: ring.reverse()
			mouth_rings[socket.key] = ring
	if helmet_mode:
		for i in range(0,indices.size(),3):
			_ceiling_triangle(inner_points[indices[i]],inner_points[indices[i+1]],inner_points[indices[i+2]],inner_points,ceiling_heights,float(room.radius))
	var inner_wall := PackedVector3Array()
	var outer_wall := PackedVector3Array()
	var column_size: int = WALL_BANDS+1
	inner_wall.resize(sections.size()*column_size)
	outer_wall.resize(inner_wall.size())
	for i in range(sections.size()):
		for band in range(column_size):
			var fraction: float = float(band)/WALL_BANDS
			var vertex: int = i*column_size+band
			inner_wall[vertex] = _rock_vertex(sections[i],fraction,false)
			outer_wall[vertex] = _rock_vertex(sections[i],fraction,true)
	for i in range(sections.size()):
		var a:Dictionary=sections[i]
		var next: int = (i+1)%sections.size()
		var b:Dictionary=sections[next]
		var col_a: int = i*column_size
		var col_b: int = next*column_size
		var n:Vector3=v((Vector2(a.i)+Vector2(b.i))*0.5-center).normalized()
		quad(0,v(a.i),v(a.o),v(b.o),v(b.i),Vector3.UP)
		for band in range(WALL_BANDS):
			var ia: int = col_a+band
			var ib: int = col_b+band
			quad(1,inner_wall[ia],inner_wall[ib],inner_wall[ib+1],inner_wall[ia+1],-n)
			quad(2,outer_wall[ia],outer_wall[ia+1],outer_wall[ib+1],outer_wall[ib],n)
		if not helmet_mode:
			_room_wall_foot(a,b,inner_points)
		elif not a.p and not b.p:
			# Small inward stone cove closes the hard wall/floor edge.
			quad(1,v(a.i),v(b.i),v(Vector2(b.i)-Vector2(b.n)*2.8,1.3),v(Vector2(a.i)-Vector2(a.n)*2.8,1.3),Vector3.UP)
		var cap_a: Vector3 = inner_wall[col_a+WALL_BANDS]
		var cap_b: Vector3 = inner_wall[col_b+WALL_BANDS]
		# Wrap the same room rock over the portal crown and into its throat.
		var crown_surface: int = 1 if not helmet_mode else 3
		quad(crown_surface,cap_a,cap_b,outer_wall[col_b+WALL_BANDS],outer_wall[col_a+WALL_BANDS],Vector3.UP)
		if not helmet_mode:
			_room_visor(a,b,cap_a,cap_b,clampf(float(room.radius)*0.18,7.0,20.0))
		# The arch underside joins the same wall material to the gallery ring.
		if a.p or b.p: quad(1,v(a.i,a.s),v(a.o,a.s),v(b.o,b.s),v(b.i,b.s),Vector3.DOWN)

func _wall_foot_width(section: Dictionary) -> float:
	var point: Vector2 = section.i
	var drift: float = rock_noise.get_noise_2d(point.x*1.6+211.0,point.y*1.6)
	return (3.4+drift*2.7)*float(section.protect)

func _room_wall_foot(a: Dictionary,b: Dictionary,contour: PackedVector2Array) -> void:
	var p: Vector2 = a.i
	var q: Vector2 = b.i
	var inward_a: Vector2 = -Vector2(a.n)
	var inward_b: Vector2 = -Vector2(b.n)
	var width_a: float = _wall_foot_width(a)
	var width_b: float = _wall_foot_width(b)
	if maxf(width_a,width_b) < 0.1: return
	var end_a: Vector2 = p+inward_a*width_a
	var end_b: Vector2 = q+inward_b*width_b
	if not Geometry2D.is_point_in_polygon((end_a+end_b)*0.5,contour): return
	quad(0,v(p,width_a*0.34),v(q,width_b*0.34),v(end_b,0.10),v(end_a,0.10),Vector3.UP)
	if width_a < 2.0 or a.p or b.p: return
	var seed: int = hash([rock_noise.seed,p.round()])
	if posmod(seed,100) > 16: return
	var radius: float = 0.55+float(posmod(seed,31))*0.034
	var center: Vector2 = p+inward_a*width_a*0.67
	if not Geometry2D.is_point_in_polygon(center,contour): return
	var peak: Vector3 = v(center-inward_a*radius*0.22,0.65+radius*0.52)
	var phase: float = float(posmod(seed,360))*PI/180.0
	var ring := PackedVector2Array()
	for side in range(6):
		var angle := phase + TAU * float(side) / 6.0
		var scale := 0.72 + float(posmod(hash([seed, side]), 31)) * 0.016
		ring.append(Vector2.from_angle(angle) * radius * scale)
	for side in range(ring.size()):
		var edge_a := ring[side]
		var edge_b := ring[(side + 1) % ring.size()]
		tri(1,v(center+edge_a,0.05),v(center+edge_b,0.05),peak,Vector3.UP+v((edge_a+edge_b).normalized()))

func _visor_point(section: Dictionary, root: Vector3, depth: float, t: float, underside: bool) -> Vector3:
	var outward: Vector2 = section.n
	var weight: float = (1.0-smoothstep(-0.55,0.30,outward.y))*float(section.protect)
	var rise: float = sin(t*PI)*depth*0.19
	var drop: float = sin(t*PI)*depth*0.32 if underside else 0.0
	return root+Vector3(-outward.x*depth*t,rise-drop,-outward.y*depth*t)*weight

func _room_visor(a: Dictionary,b: Dictionary,root_a: Vector3,root_b: Vector3,depth: float) -> void:
	# Both skins meet at the rounded lip and at the wall crown. Socket
	# protection reduces the extension to zero before it reaches the arch.
	for band in range(4):
		var start: float = float(band)/4.0
		var finish: float = float(band+1)/4.0
		for underside in [false,true]:
			quad(1,_visor_point(a,root_a,depth,start,underside),_visor_point(b,root_b,depth,start,underside),
				_visor_point(b,root_b,depth,finish,underside),_visor_point(a,root_a,depth,finish,underside),
				Vector3.DOWN if underside else Vector3.UP)
# Subdivide long edges deterministically. Neighbouring triangles split the
# same edge at its midpoint, retaining the validated room boundary at y=0.
func _floor_triangle(a: Vector2,b: Vector2,c: Vector2,boundary: PackedVector2Array,heights: Dictionary) -> void:
	var ab: float = a.distance_squared_to(b)
	var bc: float = b.distance_squared_to(c)
	var ca: float = c.distance_squared_to(a)
	if maxf(ab,maxf(bc,ca)) <= 100.0:
		tri(0,v(a,_floor_height(a,boundary,heights)),v(b,_floor_height(b,boundary,heights)),v(c,_floor_height(c,boundary,heights)),Vector3.UP)
		return
	if ab >= bc and ab >= ca:
		var m: Vector2 = (a+b)*0.5
		_floor_triangle(a,m,c,boundary,heights)
		_floor_triangle(m,b,c,boundary,heights)
	elif bc >= ca:
		var m: Vector2 = (b+c)*0.5
		_floor_triangle(a,b,m,boundary,heights)
		_floor_triangle(a,m,c,boundary,heights)
	else:
		var m: Vector2 = (c+a)*0.5
		_floor_triangle(a,b,m,boundary,heights)
		_floor_triangle(m,b,c,boundary,heights)

func _floor_height(p: Vector2,boundary: PackedVector2Array,heights: Dictionary) -> float:
	if heights.has(p): return float(heights[p])
	var nearest: float = 144.0
	for i in range(boundary.size()):
		var q: Vector2 = Geometry2D.get_closest_point_to_segment(p,boundary[i],boundary[(i+1)%boundary.size()])
		nearest = minf(nearest,p.distance_squared_to(q))
		if nearest < 0.0001: break
	# Keep a flat 3-unit rim, including every mouth and threshold.
	var fade: float = smoothstep(3.0,12.0,sqrt(nearest))
	var broad: float = rock_noise.get_noise_2d(p.x*0.55+701.0,p.y*0.55-311.0)
	var fine: float = rock_noise.get_noise_2d(p.x*1.7-191.0,p.y*1.7+823.0)
	var height: float = clampf(broad*3.4+fine*0.9,-1.8,1.8)*fade
	heights[p] = height
	return height

# The walking view gets a shallow vaulted ceiling that remains exactly joined
# to the inner wall at its contour. Midpoint subdivision keeps the vault smooth.
func _ceiling_triangle(a: Vector2,b: Vector2,c: Vector2,boundary: PackedVector2Array,heights: Dictionary,radius: float) -> void:
	var ab: float = a.distance_squared_to(b)
	var bc: float = b.distance_squared_to(c)
	var ca: float = c.distance_squared_to(a)
	if maxf(ab,maxf(bc,ca)) <= 900.0:
		tri(3,v(a,_ceiling_height(a,boundary,heights,radius)),v(b,_ceiling_height(b,boundary,heights,radius)),v(c,_ceiling_height(c,boundary,heights,radius)),Vector3.DOWN)
		return
	if ab >= bc and ab >= ca:
		var m: Vector2 = (a+b)*0.5
		_ceiling_triangle(a,m,c,boundary,heights,radius)
		_ceiling_triangle(m,b,c,boundary,heights,radius)
	elif bc >= ca:
		var m: Vector2 = (b+c)*0.5
		_ceiling_triangle(a,b,m,boundary,heights,radius)
		_ceiling_triangle(a,m,c,boundary,heights,radius)
	else:
		var m: Vector2 = (c+a)*0.5
		_ceiling_triangle(a,b,m,boundary,heights,radius)
		_ceiling_triangle(m,b,c,boundary,heights,radius)

func _ceiling_height(p: Vector2,boundary: PackedVector2Array,heights: Dictionary,radius: float) -> float:
	if heights.has(p): return float(heights[p])
	var nearest: float = INF
	var edge_index: int = 0
	var edge_fraction: float = 0.0
	for i in range(boundary.size()):
		var a: Vector2 = boundary[i]
		var b: Vector2 = boundary[(i+1)%boundary.size()]
		var edge: Vector2 = b-a
		var fraction: float = clampf((p-a).dot(edge)/maxf(edge.length_squared(),0.0001),0.0,1.0)
		var distance: float = p.distance_squared_to(a+edge*fraction)
		if distance < nearest:
			nearest = distance
			edge_index = i
			edge_fraction = fraction
	var next_index: int = (edge_index+1)%boundary.size()
	var edge_height: float = lerpf(float(heights[boundary[edge_index]]),float(heights[boundary[next_index]]),edge_fraction)
	var distance_to_wall: float = sqrt(nearest)
	var vault: float = clampf(radius*0.10,8.0,18.0)*smoothstep(0.0,maxf(1.0,radius*0.72),distance_to_wall)
	var rock: float = rock_noise.get_noise_2d(p.x*0.075+937.0,p.y*0.075-521.0)*1.8*smoothstep(0.0,maxf(1.0,radius*0.3),distance_to_wall)
	var height: float = edge_height-vault+rock
	heights[p] = height
	return height

# Shared deterministic vertices: adjacent wall panels have identical edges.
# Inner relief only recedes into the rock, never into the walkable floor.
func _rock_vertex(section: Dictionary,f: float,outer_side: bool) -> Vector3:
	var p: Vector2 = section.o if outer_side else section.i
	var normal: Vector2 = section.n
	var height: float = lerpf(float(section.s),float(section.t),f)
	# Keep both ends of each wall section fixed: floors, caps, roof and mouth rings.
	var protection: float = float(section.protect)
	var envelope: float = sin(PI*f)*protection
	var span: float = float(section.t)-float(section.s)
	var size: float = clampf(span*0.24,0.0,15.0)
	var coarse: float = rock_noise.get_noise_3d(p.x*0.55,height*0.60,p.y*0.55)
	var fine: float = rock_noise.get_noise_3d(p.x*1.6+37.0,height*1.5,p.y*1.6)
	var mass: float = clampf(0.65+coarse*0.65+fine*0.18,0.20,1.15)
	if not helmet_mode:
		# Follow world height so strata continue across neighbouring wall strips.
		# The existing envelope tapers the relief at the floor, crown and mouths.
		var bend: float = rock_noise.get_noise_2d(p.x*0.32+61.0,p.y*0.32-83.0)*5.0
		var layer: float = sin((height+bend)*0.55)
		mass = clampf(mass+layer*0.22,0.20,1.15)
	# Broad outward bulge and a recessed lower chamber, curving back toward the rim.
	# Inner relief stays outside the walkable contour; outer rock stays within fog margin.
	var displacement: float = 0.0
	if outer_side:
		var thickness: float = Vector2(section.i).distance_to(Vector2(section.o))
		displacement = minf(maxf(0.0,25.0-thickness),size*mass)
	else:
		var thickness: float = Vector2(section.i).distance_to(Vector2(section.o))
		displacement = minf(thickness*0.72,size*mass*0.8)*lerpf(1.0,0.45,smoothstep(0.45,1.0,f))
	# Close the upper rear vault only in cutaway view; keep floor and socket profiles fixed.
	var vault: float = 0.0
	if not helmet_mode:
		vault = float(section.get("vault",0.0))*protection*smoothstep(0.42,1.0,f)
	var folds: float = 0.0
	if not helmet_mode and not outer_side:
		# Long ridges broken up by broader shelves. Keep their roots above
		# the floor and taper them smoothly around each gallery socket.
		var phase: float = p.x*0.24+p.y*0.19
		phase += rock_noise.get_noise_2d(p.x*0.75,p.y*0.75)*2.8
		var rib: float = pow(0.5+0.5*cos(phase+height*0.075),3.0)
		var shelf: float = pow(0.5+0.5*sin(height*0.33+phase*0.40),2.0)
		var scale: float = clampf(span*0.22,0.0,13.0)
		folds = scale*(rib*0.83+shelf*0.38)*envelope*smoothstep(4.0,14.0,height)
	return v(p+normal*(displacement*envelope-vault-folds),height)

func gallery_mesh(c:Dictionary,corridor_index:int)->void:
	var route:PackedVector2Array=c.points
	if route.size()<2: return
	var a:Vector2=c.exit_a
	var b:Vector2=c.exit_b
	var da:Vector2=Vector2(c.direction_a).normalized()
	var db:Vector2=Vector2(c.direction_b).normalized()
	var start:Vector2=a+da*7.0
	var finish:Vector2=b+db*7.0
	var ia:int=0
	var ib:int=0
	for i in range(route.size()):
		if route[i].distance_to(a)<route[ia].distance_to(a): ia=i
		if route[i].distance_to(b)<route[ib].distance_to(b): ib=i
	var path:=PackedVector2Array([start])
	var route_step: int = 1 if ib >= ia else -1
	for i in range(ia+route_step,ib,route_step):
		if route[i].distance_to(a)>9.0 and route[i].distance_to(b)>9.0: path.append(route[i])
	path.append(finish)
	var wa:float=float(c.get("width_a",c.width))*GALLERY_WIDTH_SCALE
	var wb:float=float(c.get("width_b",c.width))*GALLERY_WIDTH_SCALE
	var prev:=PackedVector3Array()
	var distance_along: float = 0.0
	for i in range(path.size()):
		var t:float=float(i)/maxi(1,path.size()-1)
		if i > 0: distance_along += path[i-1].distance_to(path[i])
		var tangent:Vector2=(path[mini(i+1,path.size()-1)]-path[maxi(0,i-1)]).normalized()
		if i==0: tangent=da
		if i==path.size()-1: tangent=-db
		var w:float=lerpf(wa,wb,t)
		var ring:=PackedVector3Array()
		for j in range(25):
			var angle:float=PI*float(j)/24.0
			var arch: float = sin(angle)
			var relief_fade: float = smoothstep(0.0,0.16,t)*smoothstep(0.0,0.16,1.0-t)
			var rib: float = sin(distance_along*0.13+float(corridor_index)*1.71)*0.024
			var stone: float = rock_noise.get_noise_3d(path[i].x*0.12+float(corridor_index)*31.0,arch*5.0,path[i].y*0.12)*0.032
			var relief: float = (rib+stone)*w*relief_fade*pow(arch,1.6)
			ring.append(v(path[i]+tangent.orthogonal()*(-cos(angle)*w*0.5),arch*w*GALLERY_ARCH_RATIO+relief))
		if i == 0 and mouth_rings.has(str(corridor_index)+"a"):
			ring = mouth_rings[str(corridor_index)+"a"].duplicate()
		if i == path.size()-1 and mouth_rings.has(str(corridor_index)+"b"):
			ring = mouth_rings[str(corridor_index)+"b"].duplicate()
			ring.reverse()
		if i>0:
			_join_rings(prev,ring)
		prev=ring

# Zipper triangulation: no resampling of room boundary vertices.
func _join_rings(a: PackedVector3Array,b: PackedVector3Array) -> void:
	var i: int = 0
	var j: int = 0
	var na: int = a.size()-1
	var nb: int = b.size()-1
	while i < na or j < nb:
		if j == nb or (i < na and float(i+1)/na <= float(j+1)/nb):
			_emit_gallery_shell_triangle(a[i],a[i+1],b[j])
			i += 1
		else:
			_emit_gallery_shell_triangle(a[i],b[j+1],b[j])
			j += 1
	# The room threshold follows every outer boundary sample, not the chord
	# between its shoulders. Reuse that exact polyline at floor height.
	# The same zipper rule as the roof keeps every edge of both profiles.
	i = 0
	j = 0
	while i < na or j < nb:
		var pa: Vector3 = Vector3(a[i].x,0.0,a[i].z)
		var pb: Vector3 = Vector3(b[j].x,0.0,b[j].z)
		if j == nb or (i < na and float(i+1)/na <= float(j+1)/nb):
			var next_a: Vector3 = Vector3(a[i+1].x,0.0,a[i+1].z)
			tri(0,pa,next_a,pb,Vector3.UP)
			i += 1
		else:
			var next_b: Vector3 = Vector3(b[j+1].x,0.0,b[j+1].z)
			tri(0,pa,next_b,pb,Vector3.UP)
			j += 1

func _emit_gallery_shell_triangle(a: Vector3,b: Vector3,c: Vector3) -> void:
	var peak: float = maxf(a.y,maxf(b.y,c.y))
	var average: float = (a.y+b.y+c.y)/3.0
	tri(3 if average >= peak*0.70 else 2,a,b,c,Vector3.UP)


