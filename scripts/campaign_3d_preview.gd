extends Node
const BIOME_ART = preload("res://scripts/biome_art.gd")
var surface_vertex_counts: Array[int] = [0,0,0]
var vp: SubViewport
var cam: Camera3D
var mesh_node: MeshInstance3D
var screen: TextureRect
var legend: Label
var layer: CanvasLayer
var tools: Array[SurfaceTool] = []
var cut: float = 0.83
var diagnostic: bool = false
const CACHE_VERSION: int = 110
const CACHE_DIR: String = "user://subterra_mesh_cache/v110"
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
var fog_key: int = 0
var fog_valid: bool = false
var fog_size: Vector2i = Vector2i.ZERO
var fog_cell: float = 1.0
var fog_materials: Array[ShaderMaterial] = []
var classic_floor_materials: Dictionary = {}
var classic_floor_maps: Dictionary = {}
var classic_floor_context: String = ""
const CLASSIC_FLOOR_SHADER = preload("res://scripts/campaign_classic_floor.gdshader")
const FOG_SHADER = preload("res://scripts/campaign_3d_fog.gdshader")
var sockets: Dictionary = {}
var mouth_rings: Dictionary = {}
var rock_noise := FastNoiseLite.new()
const WALL_BANDS: int = 16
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
var lighting_test: int = 0
var portal_glow_mode: int = 0

func portal_glow_strength() -> float:
	return [0.65, 1.0, 0.0][portal_glow_mode]
var sprite_light_material: ShaderMaterial
var previous_game_material: Material
var sprite_material_owner: CanvasItem
const SPRITE_LIGHT_SHADER = preload("res://scripts/campaign_sprite_light.gdshader")
var mouth_sent: int = 0
var lamp_sent: int = 0
var mouth_lights: Array[OmniLight3D] = []
const LOCAL_LIGHT_LIMIT: int = 16
const MOUTH_LIGHT_LIMIT: int = 20
var _last_game: Node
const HELMET_EYE_HEIGHT: float = 5.4
const HELMET_LOOK_AHEAD: float = 18.0

func _ready() -> void:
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
		world_env.ambient_light_energy = 0.75
		main_light.light_energy = 1.25
		helmet_fill.visible = false
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = size.y/z
		cam.position = target+Vector3(0,ratio,sqrt(1.0-ratio*ratio))*3000.0
		cam.look_at(target,Vector3.UP)
		helmet_light.visible = false
	# Only geometry fields contribute to the key; discovery and other mutable
	# gameplay data must not invalidate meshes.
	var geometry_data: Array = []
	for room in game.world.caves:
		geometry_data.append([room.id,room.position,room.radius,room.contour])
	for corridor in game.world.corridors:
		geometry_data.append([corridor.a,corridor.b,corridor.exit_a,corridor.exit_b,corridor.direction_a,corridor.direction_b,corridor.width,corridor.get("width_a",corridor.width),corridor.get("width_b",corridor.width),corridor.points])
	var key_data: Array = [CACHE_VERSION,game.world.get("seed",0),game.current_level,geometry_data,helmet_mode,0 if helmet_mode else roundi(cut*100)]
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
	var material_mode: String = str(diagnostic)+":"+str(helmet_mode)
	if material_mode != last_material_mode:
		_apply_materials()
		last_material_mode = material_mode
	_sync_classic_floor(game)
	_sync_3d_fog(game)
	_sync_local_lights(game,Vector2(target.x,target.z))
	_sync_mouth_lights(game,Vector2(target.x,target.z))
	_sync_mineral_glow(game,Vector2(target.x,target.z))
	_restore_sprite_light()
	legend.text = "OXIDAT_118 · 3D %s\n%d sales · %d galeries\nRetall: %d%%\nCache: %s (%d ms)\nRAM: %d/%d\nF7 Boira 3D: %s\nF9 Original / 3D\nF11 General / casc\nJ/K Retall -/+\nT Materials\nF10 Llegenda\nWASD: caminar (casc)\nRatoli: mirar (casc)\nEsc: cursor / clic: capturar" % ["CASC" if helmet_mode else "GENERAL",game.world.caves.size(),game.world.corridors.size(),roundi(cut*100),cache_status,cache_ms,memory_meshes.size(),RAM_CACHE_LIMIT,"OFF" if (fog_test_off or game.dev_mode) else "ON"]

	if not helmet_mode:
		legend.text += "\nF6 Terra: %s" % [ ["LLUM 65%", "LLUM 100%", "BASE 115"][portal_glow_mode] ]
		return
	legend.text += "\nF6 Casc: %d %s | boques %d | fanals %d" % [lighting_test,["RADI x2","RADI x2.5","RADI x3"][lighting_test],mouth_sent,lamp_sent]

# Use the original installed lamp positions, without altering the cached mesh.
func _room_visible(game: Node, room_id: int) -> bool:
	return game.dev_mode or game.explored_caves.has(room_id) or room_id == game.current_cave_id

func _sync_local_lights(game: Node, view_center: Vector2) -> void:
	var candidates: Array[Dictionary] = []
	var player: Vector2 = game.unit_position
	var reference: Vector2 = player if helmet_mode else view_center
	for room in game.world.caves:
		var room_id: int = int(room.id)
		if not (game.dev_mode or game.explored_caves.has(room_id) or room_id == game.current_cave_id): continue
		if not game._room_lamps_displayed(room_id): continue
		for anchor in game._room_lamp_locations(room):
			var p: Vector2 = anchor
			if not game._room_lamp_delivered(room_id,p): continue
			var strength: float = game._room_drone_light_ramp(room_id,p)
			# Slightly stronger than the raw 3D version so the room reads like the original 2D lighting.
			candidates.append({"p":p,"h":10.5,"energy":1.18*strength,"range":20.0,"color":Color(1.0,0.79,0.57),"distance":p.distance_squared_to(reference)})
	for corridor in game.world.corridors:
		for site in game._gallery_light_sites(corridor):
			if not game._gallery_lamp_installed(corridor,int(site.index)): continue
			var p: Vector2 = site.position
			candidates.append({"p":p,"h":5.0,"energy":0.92,"range":22.0,"color":Color(0.98,0.73,0.47),"distance":p.distance_squared_to(reference)})
	candidates.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return float(a.distance) < float(b.distance))
	for i in range(local_lights.size()):
		var lamp: OmniLight3D = local_lights[i]
		lamp.visible = i < candidates.size() and not diagnostic and helmet_mode
		if not lamp.visible: continue
		var item: Dictionary = candidates[i]
		var p: Vector2 = item.p
		lamp.position = Vector3(p.x,float(item.h),p.y)
		lamp.light_energy = float(item.energy)
		lamp.omni_range = float(item.get("range",24.0))
		lamp.light_color = item.get("color",Color(1.0,0.72,0.42))
	var pools := PackedVector4Array()
	pools.resize(LOCAL_LIGHT_LIMIT)
	var count: int = mini(candidates.size(),LOCAL_LIGHT_LIMIT) if not diagnostic else 0
	for i in range(count):
		var item: Dictionary = candidates[i]
		var p: Vector2 = item.p
		var radius: float = 31.0 * [2.2,2.55,2.9][lighting_test] if not helmet_mode else float(item.get("range",24.0)) * 0.94
		pools[i] = Vector4(p.x,p.y,radius,clampf(float(item.energy)/1.15,0.0,1.0))
	lamp_sent = count
	for mat in fog_materials:
		mat.set_shader_parameter("lighting_test",lighting_test)
		mat.set_shader_parameter("helmet_view",helmet_mode)
		mat.set_shader_parameter("lamp_count",count)
		mat.set_shader_parameter("lamp_pools",pools)
	explorer_light.visible = false
	explorer_light.position = Vector3(player.x,7.0,player.y)
	for mat in fog_materials:
		mat.set_shader_parameter("contact_enabled",not helmet_mode and not diagnostic)
		mat.set_shader_parameter("explorer_contact",player)

func _sync_mouth_lights(game: Node, view_center: Vector2) -> void:
	var reference: Vector2 = game.unit_position if helmet_mode else view_center
	var candidates: Array[Dictionary] = []
	for corridor in game.world.corridors:
		var room_a: int = int(corridor.a)
		var room_b: int = int(corridor.b)
		var dir_a: Vector2 = Vector2(corridor.direction_a).normalized()
		var dir_b: Vector2 = Vector2(corridor.direction_b).normalized()
		if _room_visible(game, room_a) and (game.dev_mode or game._mouth_light_is_known(int(corridor.id),room_a)):
			var p_a: Vector2 = Vector2(corridor.exit_a) - dir_a * 6.5
			candidates.append({"p":p_a,"axis":-dir_a,"width":maxf(8.0,float(corridor.get("width_a",corridor.width))*0.68),"h":6.3,"energy":1.05,"distance":p_a.distance_squared_to(reference)})
		if _room_visible(game, room_b) and (game.dev_mode or game._mouth_light_is_known(int(corridor.id),room_b)):
			var p_b: Vector2 = Vector2(corridor.exit_b) - dir_b * 6.5
			candidates.append({"p":p_b,"axis":-dir_b,"width":maxf(8.0,float(corridor.get("width_b",corridor.width))*0.68),"h":6.3,"energy":1.05,"distance":p_b.distance_squared_to(reference)})
	candidates.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return float(a.distance) < float(b.distance))
	var positions := PackedVector4Array()
	var axes := PackedVector4Array()
	positions.resize(MOUTH_LIGHT_LIMIT)
	axes.resize(MOUTH_LIGHT_LIMIT)
	var count: int = mini(candidates.size(),MOUTH_LIGHT_LIMIT) if not diagnostic else 0
	for i in range(count):
		var item: Dictionary = candidates[i]
		var axis: Vector2 = item.axis
		var width: float = item.width
		# Use the same idea as the classic view: long enough to reach into the room,
		# but softer and less burnt near the opening.
		var center: Vector2 = Vector2(item.p)+axis*(width*0.60-4.0)
		positions[i] = Vector4(center.x,center.y,width*2.35,width*1.10)
		axes[i] = Vector4(axis.x,axis.y,0.0,0.0)
	mouth_sent = count
	for mat in fog_materials:
		mat.set_shader_parameter("mouth_count",count)
		mat.set_shader_parameter("mouth_positions",positions)
		mat.set_shader_parameter("mouth_axes",axes)
	for i in range(mouth_lights.size()):
		var mouth: OmniLight3D = mouth_lights[i]
		mouth.visible = i < candidates.size() and not diagnostic and helmet_mode
		if not mouth.visible: continue
		var item: Dictionary = candidates[i]
		var p: Vector2 = item.p
		mouth.position = Vector3(p.x,float(item.h),p.y)
		mouth.light_energy = float(item.energy)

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
		pools[i] = Vector4(p.x,p.y,15.0,0.22)
		colours[i] = Vector4(colour.x,colour.y,colour.z,0.0)
	for mat in fog_materials:
		mat.set_shader_parameter("mineral_count",count)
		mat.set_shader_parameter("mineral_pools",pools)
		mat.set_shader_parameter("mineral_colours",colours)

func _restore_sprite_light() -> void:
	if is_instance_valid(sprite_material_owner) and sprite_material_owner.material == sprite_light_material:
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
	last_material_mode = ""
	cache_ms = Time.get_ticks_msec()-started
	print("[SUBTERRA 3D CACHE] ",cache_status," ",cache_ms," ms ",key.left(12))

# Surface names persist in the disk cache. Each room and gallery keeps its original material selection.
func _room_wall_texture(game: Node, room_id: int) -> Texture2D:
	var profile: int = game._biome_at_depth(game.current_level)
	var variant: int = 1+posmod(hash([game.world.seed,game.current_level,room_id,"wall"]),3)
	var tex: Texture2D = BIOME_ART.material_texture(profile,"paret",variant)
	if tex != null: return tex
	if profile == 1: return game.OXIDIZED_WALLS[variant-1]
	return game._biome_cave_wall_texture()

func _surface_texture(game: Node, kind: String, id: int, surface: int) -> Texture2D:
	var profile: int = game._biome_at_depth(game.current_level)
	if kind == "room":
		if surface == 0:
			var floor_tex: Texture2D = game._get_cave_room_floor_texture(id)
			# Use the original full-resolution asset; do not resize or quantize it.
			return floor_tex
		return _room_wall_texture(game,id)
	var corridor: Dictionary = game.world.corridors[id]
	if surface == 0: return game._v144_gallery_floor_texture(int(corridor.a))
	# Oxidized's normal renderer explicitly shares the A-side wall material.
	if profile == 1: return _room_wall_texture(game,int(corridor.a))
	var variant: int = 1+posmod(hash([game.world.seed,game.current_level,int(corridor.id),"roof"]),3)
	var tex: Texture2D = BIOME_ART.material_texture(profile,"coberta",variant)
	if tex != null: return tex
	if profile == 4: return game.CRYSTALLINE_COVERS[variant-1]
	if profile == 7: return game.GLACIAL_COVERS[variant-1]
	return _room_wall_texture(game,int(corridor.a))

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
	for y in range(dims.y):
		for x in range(dims.x):
			var wp: Vector2 = origin + Vector2(x,y) * step
			var shade: Color = game._oxide29_floor_tint(wp, room)
			img.set_pixel(x,y,shade)
	var data: Dictionary = {"texture":ImageTexture.create_from_image(img),"origin":origin - Vector2.ONE * step * 0.5,"extent":Vector2(dims)*step}
	classic_floor_maps[room_id] = data
	return data

func _sync_classic_floor(game: Node) -> void:
	if classic_floor_materials.is_empty(): return
	var occupied: int = game._cave_at_position(game.unit_position)
	for room_id in classic_floor_materials:
		var mat: ShaderMaterial = classic_floor_materials[room_id]
		mat.set_shader_parameter("room_tint", Vector3(0.94,0.88,0.82) if int(room_id) == occupied else Vector3(0.82,0.76,0.70))

func _apply_materials() -> void:
	if mesh_node.mesh == null or not is_instance_valid(_last_game): return
	fog_materials.clear()
	classic_floor_materials.clear()
	var context: String = str(_last_game.world.get("seed",0))+":"+str(_last_game.current_level)+":"+str(hash(_last_game.world.caves))
	if context != classic_floor_context:
		classic_floor_maps.clear()
		classic_floor_context = context
	var material_pool: Dictionary = {}
	for i in range(mesh_node.mesh.get_surface_count()):
		var parts: PackedStringArray = mesh_node.mesh.surface_get_name(i).split(":")
		if parts.size() != 3: continue
		var surface: int = int(parts[2])
		var tex: Texture2D = _surface_texture(_last_game,parts[0],int(parts[1]),surface)
		var classic: bool = surface == 0 and parts[0] == "room" and not helmet_mode and not diagnostic and _last_game._biome_at_depth(_last_game.current_level) == 1
		if classic: tex = _last_game._oxide41_pixel_floor(tex)
		var period: float = 1.0/0.035
		if surface == 0 and tex != null:
			var uv: Vector2 = _last_game._floor_material_uv(Vector2(1.0,0.0),tex)
			period = 1.0/maxf(0.00001,uv.x)
		var key: Array = [tex,surface,period,diagnostic,helmet_mode,int(parts[1]) if classic else -1]
		var mat: ShaderMaterial = material_pool.get(key) as ShaderMaterial
		if mat == null:
			mat = ShaderMaterial.new()
			mat.shader = CLASSIC_FLOOR_SHADER if classic else FOG_SHADER
			if classic:
				var room_id: int = int(parts[1])
				var data: Dictionary = _classic_floor_map(_last_game,room_id)
				mat.set_shader_parameter("weather_map",data.texture)
				mat.set_shader_parameter("weather_origin",data.origin)
				mat.set_shader_parameter("weather_extent",data.extent)
				classic_floor_materials[room_id] = mat
			var tint: Color = [Color("77b891"),Color("b67b50"),Color("628dc2")][surface] if diagnostic else Color.WHITE
			mat.set_shader_parameter("rock_texture",tex)
			mat.set_shader_parameter("use_texture",not diagnostic and tex != null)
			mat.set_shader_parameter("floor_surface",surface == 0)
			mat.set_shader_parameter("texture_scale",1.0/period)
			mat.set_shader_parameter("tint",tint)
			mat.set_shader_parameter("glow",Vector3.ZERO)
			material_pool[key] = mat
			fog_materials.append(mat)
		mesh_node.set_surface_override_material(i,mat)

# Visual mask in world X/Z, independent of geometry cache and camera projection.
func _sync_3d_fog(game: Node) -> void:
	var enabled: bool = not fog_test_off and not game.dev_mode
	var dims: Vector2i = game.world.grid_size
	var cell: float = float(game.world.cell_size)
	var revealed: PackedByteArray = game.revealed_mask
	if dims.x <= 0 or dims.y <= 0 or cell <= 0.0 or revealed.size() != dims.x*dims.y:
		for mat in fog_materials: mat.set_shader_parameter("fog_enabled", false)
		return
	if enabled:
		var key: int = hash([game.world.get("seed",0),game.current_level,dims,cell,revealed,game.explored_caves.keys()])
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
				var poly := PackedVector2Array()
				for point in room.contour: poly.append(Vector2(point)+Vector2(room.position))
				if poly.size() < 3: continue
				for expanded in Geometry2D.offset_polygon(poly, 27.0):
					if expanded.is_empty(): continue
					var bounds := Rect2(expanded[0],Vector2.ZERO)
					for point in expanded: bounds = bounds.expand(point)
					for y in range(maxi(0,floori(bounds.position.y/cell)),mini(dims.y,ceili(bounds.end.y/cell)+1)):
						for x in range(maxi(0,floori(bounds.position.x/cell)),mini(dims.x,ceili(bounds.end.x/cell)+1)):
							if Geometry2D.is_point_in_polygon((Vector2(x,y)+Vector2(0.5,0.5))*cell,expanded): pixels[y*dims.x+x] = 255
			var image := Image.create_from_data(dims.x,dims.y,false,Image.FORMAT_R8,pixels)
			if fog_texture == null or fog_size != dims:
				fog_texture = ImageTexture.create_from_image(image)
			else:
				fog_texture.update(image)
			fog_size = dims
			fog_cell = cell
			fog_key = key
			fog_valid = true
	for mat in fog_materials:
		mat.set_shader_parameter("fog_enabled",enabled and fog_valid)
		if fog_valid:
			mat.set_shader_parameter("fog_mask",fog_texture)
			mat.set_shader_parameter("fog_extent",Vector2(fog_size)*fog_cell)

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
			var width: float = float(corridor.get("width_"+end,corridor.width))*0.65
			var id: int = int(corridor[end])
			if not sockets.has(id): sockets[id]=[]
			sockets[id].append({"p":mouth,"d":direction,"w":width,"h":width*0.85,"key":str(corridor_index)+end})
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
	surface_vertex_counts = [0,0,0]
	for i in range(3):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		tools.append(st)

func _commit_surface_group(mesh: ArrayMesh,kind: String,id: int) -> void:
	for i in range(3):
		if surface_vertex_counts[i] == 0: continue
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
	var wall: float = base_wall * 2.0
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
		for socket in sockets.get(int(room.id),[]):
			var delta:Vector2 = p-Vector2(socket.p)
			var direction:Vector2 = socket.d
			var across:float = delta.dot(direction.orthogonal())
			var half:float = float(socket.w)*0.5
			protection = minf(protection, smoothstep(half+10.0,half+30.0,delta.length()))
			if absf(across)<=half and absf(delta.dot(direction))<maxf(10.0,half):
				inner = Vector2(socket.p)+direction.orthogonal()*across
				outer = inner+direction*7.0
				sill = float(socket.h)*sqrt(maxf(0.0,1.0-pow(across/half,2)))
				portal = true
				portal_key = str(socket.key)
				protection = 0.0
				break
		# Broad, smooth height changes; retain the exact v92 profile near sockets.
		var ridge: float = rock_noise.get_noise_2d(p.x,p.y)
		var broad: float = rock_noise.get_noise_2d(p.x*0.32+419.0,p.y*0.32-137.0)
		var room_height_factor: float = clampf(0.96+room_variation*0.42+(float(room.radius)-65.0)*0.002,0.78,1.30)
		var full_height: float = wall*room_height_factor*clampf(1.0+broad*0.36+ridge*0.08,0.78,1.22)
		var front: float = smoothstep(-0.15,0.95,n.y)
		var old_top: float = wall if helmet_mode else lerpf(wall,maxf(3.0,base_wall*(1.0-cut)),front)
		var new_top: float = full_height if helmet_mode else lerpf(full_height,maxf(3.0,base_wall*(1.0-cut))*(1.0+broad*0.12),front)
		var top: float = maxf(2.0,lerpf(old_top,new_top,protection))
		if portal: top=maxf(top,sill+2.0)
		var local_thickness: float = clampf(room_thickness*(1.0+ridge*0.55),6.0,23.0)
		if not portal:
			outer = inner+n*lerpf(7.0,local_thickness,protection)
		sections.append({"i":inner,"o":outer,"s":sill,"t":top,"p":portal,"key":portal_key,"n":n,"protect":protection,"vault":clampf(float(room.radius)*0.22,8.0,24.0)*(1.0-front)})
	# Floor and wall use the same inner boundary, including projected mouth samples.
	var inner_points := PackedVector2Array()
	for section in sections: inner_points.append(Vector2(section.i))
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
			tri(2,v(inner_points[indices[i]],float(sections[indices[i]].t)),v(inner_points[indices[i+1]],float(sections[indices[i+1]].t)),v(inner_points[indices[i+2]],float(sections[indices[i+2]].t)),Vector3.DOWN)
	for i in range(sections.size()):
		var a:Dictionary=sections[i]
		var b:Dictionary=sections[(i+1)%sections.size()]
		var n:Vector3=v((Vector2(a.i)+Vector2(b.i))*0.5-center).normalized()
		quad(0,v(a.i),v(a.o),v(b.o),v(b.i),Vector3.UP)
		for band in range(WALL_BANDS):
			var f0: float = float(band)/WALL_BANDS
			var f1: float = float(band+1)/WALL_BANDS
			quad(1,_rock_vertex(a,f0,false),_rock_vertex(b,f0,false),_rock_vertex(b,f1,false),_rock_vertex(a,f1,false),-n)
			quad(1,_rock_vertex(a,f0,true),_rock_vertex(a,f1,true),_rock_vertex(b,f1,true),_rock_vertex(b,f0,true),n)
		quad(2,_rock_vertex(a,1.0,false),_rock_vertex(b,1.0,false),_rock_vertex(b,1.0,true),_rock_vertex(a,1.0,true),Vector3.UP)
		if a.p or b.p: quad(1,v(a.i,a.s),v(a.o,a.s),v(b.o,b.s),v(b.i,b.s),Vector3.DOWN)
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
	return v(p+normal*(displacement*envelope-vault),height)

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
	var wa:float=float(c.get("width_a",c.width))*0.65
	var wb:float=float(c.get("width_b",c.width))*0.65
	var prev:=PackedVector3Array()
	for i in range(path.size()):
		var t:float=float(i)/maxi(1,path.size()-1)
		var tangent:Vector2=(path[mini(i+1,path.size()-1)]-path[maxi(0,i-1)]).normalized()
		if i==0: tangent=da
		if i==path.size()-1: tangent=-db
		var w:float=lerpf(wa,wb,t)
		var ring:=PackedVector3Array()
		for j in range(25):
			var angle:float=PI*float(j)/24.0
			ring.append(v(path[i]+tangent.orthogonal()*(-cos(angle)*w*0.5),sin(angle)*w*0.85))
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
			tri(2,a[i],a[i+1],b[j],Vector3.UP)
			i += 1
		else:
			tri(2,a[i],b[j+1],b[j],Vector3.UP)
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
