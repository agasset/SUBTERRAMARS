extends Node
const BIOME_ART = preload("res://scripts/biome_art.gd")
const OXIDIZED_CAVE_WALL_3D = "res://assets/biomes/oxidized/textures/paret_cova_3d.png"
const OXIDE_STRATA = preload("res://assets/biomes/oxidized/textures/paret_relief_height_15.png")
var surface_vertex_counts: Array[int] = [0,0,0,0]
var vp: SubViewport
var cam: Camera3D
var mesh_node: MeshInstance3D
var sector_nodes: Array[MeshInstance3D] = []
var gallery_span_keys := {}
var gallery_image_key := []
var gallery_background := PackedByteArray()
var gallery_background_key := []
var changing_gallery := -1
var track_batch: MultiMesh
var track_floors := {}
var _step_strata: Image
var screen: TextureRect
var legend: Label
var layer: CanvasLayer
var tools: Array[SurfaceTool] = []
var cut: float = 0.83
var diagnostic: bool = false
const CACHE_VERSION: int = 130
const LARGE_HELMET_VERSION := 161
const CACHE_DIR: String = "user://subterra_mesh_cache/v130"
const Geology = preload("res://scripts/room_geology.gd")
const GEOLOGY_VERSION := 131
const BLOCK_VERSION := 132
const OUTCROP_VERSION := 133
const PAINTED_SCREE_VERSION := 134
const CROWN_VERSION := 140
const FORMATION_VERSION := 160
var vault_blocks := 0
var vault_dust_sites: Dictionary[int,PackedVector3Array] = {}
var wall_chip_sites: Dictionary[int,PackedVector3Array] = {}
var visible_chip_sites: Dictionary[int,PackedVector3Array] = {}
var formations_enabled := true
var formations_active := false
var crown_enabled := true
var vault_finish_enabled := true
var crown_active := false
const LEDGE_VERSION := 137
var ledges_enabled := true
var ledges_active := false
var ledge_detail_enabled := true
var unified_rock_enabled := true
var visible_scree: Dictionary = {}
var scree_details: Dictionary = {}
var displaced_chips: Dictionary = {}
var rolling_chips: Array[Dictionary] = []
const FOOT_BLOCK_VERSION := 136
var painted_faces_enabled := true
var pixel_wall_enabled := true
var foot_blocks_enabled := true
var foot_blocks_active := false
const FACET_VERSION := 135
var facets_enabled := true
var facets_active := false
var joint_noise := FastNoiseLite.new()
var facet_noise := FastNoiseLite.new()
var facet_uv: Dictionary[Vector3,Vector2] = {}
var painted_scree_enabled := true
var painted_scree_active := false
var room_scree: Dictionary = {}
var outcrops_enabled := true
var outcrops_active := false
var foreground_enabled := true
var wall_detail_enabled := true
var chipped_edges_enabled := true
var wall_detail_texture: Texture2D
var _stone_biome := -1
var _strata: Texture2D = OXIDE_STRATA
var foreground_materials: Dictionary = {}
var foreground_profiles: Dictionary = {}
var blocks_enabled := true
var blocks_active := false
var block_noise := FastNoiseLite.new()
var block_weights: Dictionary[Vector3, Vector2] = {}
var gallery_banks: Dictionary[Vector3, Vector2] = {}
var gallery_contacts := PackedVector4Array()
var geology_enabled := true
var geology_active := false
var room_profiles: Dictionary[int, Geology] = {}
var tunnel_profiles: Dictionary[int, Geology] = {}
var mesh_cache_dir := CACHE_DIR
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
var room_fog_key: int = 0
var fog_valid: bool = false
var fog_applied_state: Array = []
var fog_size: Vector2i = Vector2i.ZERO
var fog_cell: float = 1.0
var fog_materials: Array[ShaderMaterial] = []
var wall_fog_materials: Array[ShaderMaterial] = []
var gallery_shell_materials: Dictionary = {}
var gallery_opening_radii: Dictionary = {}
var gallery_floor_materials: Dictionary = {}
var open_gallery_floors: Dictionary = {}
var prop_wall_indices: Dictionary = {}
var geometry_world: Dictionary = {}
var geometry_checked_ms: int = -1000
var geometry_mode_key: Array = []
var prop_clip_material: ShaderMaterial
var prop_clip_texture: ImageTexture
var prop_clip_key: int = -1
var _clip_geometry := -1
var _clip_pixels := PackedByteArray()
var _clip_lights := PackedByteArray()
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
var mounted_lamps: Dictionary = {}
const WALL_LAMP_HEIGHT := 16.0
var room_mouth_cache: Dictionary = {}
var trail_bends: Dictionary[Vector2i,float] = {}
var room_lamp_clearance_cache: Dictionary = {}
var room_fog_cells: Dictionary = {}
var base_lights: Array[OmniLight3D] = []
var lift_light: OmniLight3D
var core_light: OmniLight3D
var lighting_test: int = 0
var portal_glow_mode: int = 0

func portal_glow_strength() -> float:
	return [0.65, 1.0, 0.0][portal_glow_mode]
var free_headlamp_strength: float = 0.0
var prop_beam := Vector3.ZERO
var sprite_light_material: ShaderMaterial
var previous_game_material: Material
var sprite_material_owner: CanvasItem
const SPRITE_LIGHT_SHADER = preload("res://scripts/campaign_sprite_light.gdshader")
var mouth_sent: int = 0
var lamp_sent: int = 0
var mouth_positions := PackedVector4Array()
var mouth_axes := PackedVector4Array()
var lamp_pools := PackedVector4Array()
var _lamp_mode := -1
var _base_uniforms := []
var _mineral_uniforms := []
var _beam_uniforms := []
var _mouth_strength := -1.0
var _closed_gallery_state := {}
var _floor_trail_state := {}
var _floor_tints := {}
var _gallery_exposures := {}
var _wall_passage_state := []
var _cutaway_binding: ImageTexture
var _cutaway_initialized := false
var mouth_beam_debug: Dictionary = {}
var general_view_center := Vector2.ZERO
var mouth_lights: Array[OmniLight3D] = []
const LOCAL_LIGHT_LIMIT: int = 16
const MOUTH_LIGHT_LIMIT: int = 20
var _last_game: Node
var _next_draw_usec := 0.0
var _pace_this_draw := false
const HELMET_EYE_HEIGHT: float = 5.4
const HELMET_LOOK_AHEAD: float = 18.0

func _ready() -> void:
	RenderingServer.frame_pre_draw.connect(_pace_oxide_draw)
	wall_fog_shader = Shader.new()
	wall_fog_shader.code = FOG_SHADER.code.replace("shader_type spatial;", "shader_type spatial;\n#define WALL_CUTAWAY")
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
	core_light = OmniLight3D.new()
	core_light.light_color = Color("54ffdf")
	core_light.visible = false
	vp.add_child(core_light)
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
	screen.draw.connect(_draw_helmet_pulse)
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
		screen.queue_redraw()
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
func _draw_helmet_pulse() -> void:
	if not helmet_mode or not is_instance_valid(_last_game): return
	var defence = _last_game.defence_system
	if defence.shot_left<=0.0 or defence.shot_room!=_last_game.current_cave_id: return
	var age: float = defence.SHOT_ANIMATION_SECONDS-defence.shot_left
	var recoil := preload("res://scripts/explorer_motion.gd").kick(age)
	var aim := Vector3(defence.shot_to.x,7.0,defence.shot_to.y)
	if cam.is_position_behind(aim): return
	var end := cam.unproject_position(aim)*screen.size/Vector2(vp.size)
	var size := screen.size.y*0.36
	var lift := smoothstep(0,0.085,age)*(1.0-smoothstep(0.26,0.42,age))
	var rect := Rect2(Vector2(screen.size.x*0.5+size*(0.32+0.07*recoil),screen.size.y-size*(0.78*lift-0.09*recoil)),Vector2.ONE*size)
	screen.draw_texture_rect(_last_game._technology_equipment_icon("weapon"),rect,false)
	defence.draw_pulse(screen,rect.position+rect.size*Vector2(0.15,0.46),end,screen.size.y/210.0)

# Repeat and bilinear filtering match the strata sampler in oxidized_tracks.
func _strata_sample(uv: Vector2) -> float:
	var size := _step_strata.get_size()
	var pixel := uv*Vector2(size)-Vector2(0.5,0.5)
	var f := pixel-pixel.floor()
	var x := posmod(floori(pixel.x),size.x)
	var y := posmod(floori(pixel.y),size.y)
	var right := (x+1)%size.x
	var down := (y+1)%size.y
	var a := lerpf(_step_strata.get_pixel(x,y).r,_step_strata.get_pixel(right,y).r,f.x)
	var b := lerpf(_step_strata.get_pixel(x,down).r,_step_strata.get_pixel(right,down).r,f.x)
	return lerpf(a,b,f.y)

func step_sediment(foot: Vector2, room: int, link: int) -> float:
	var profile: Geology = room_profiles.get(room) if room >= 0 else tunnel_profiles.get(link)
	if profile == null or _step_strata == null: return 0.5
	var p := (foot*3.0).floor()/3.0
	var fines := _strata_sample(p*0.025)
	var relief := _strata_sample(Vector2(p.y,p.x)*0.006+Vector2.ONE*profile.phase)
	var deposit := smoothstep(0.27,0.71,relief*0.7+fines*0.3)
	return smoothstep(0.12,0.82,lerpf(deposit,profile.sediment,0.42))

func _create_track_batch(game: Node) -> MultiMesh:
	# A single sole shared by every step. Draw against the cave depth buffer.
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim: PackedVector2Array = game._boot_rim.duplicate()
	for i in range(rim.size()-1,-1,-1):
		rim.append(rim[i]*1.14)
	for outline in [game._boot_heel,game._boot_tread,game._boot_toe,rim]:
		tool.set_color(Color(0.90,0.57,0.32,0.24) if outline == rim else Color(0.10,0.045,0.025,0.50))
		for i in Geometry2D.triangulate_polygon(outline):
			tool.add_vertex(Vector3(outline[i].x,0.0,outline[i].y))
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://scripts/oxidized_tracks.gdshader")
	ink.set_shader_parameter("strata_map",_strata)
	tool.set_material(ink)
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.use_custom_data = true
	batch.mesh = tool.commit()
	batch.instance_count = game.BOOT_TRACK_LIMIT
	batch.visible_instance_count = 0
	var prints := MultiMeshInstance3D.new()
	prints.multimesh = batch
	prints.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	vp.add_child(prints)
	return batch

func _prepare_track_floor(room: int) -> void:
	if track_floors.has(room): return
	var surface: int = mesh_node.mesh.surface_find_by_name("room:%d:0" % room)
	if surface >= 0:
		track_floors[room] = mesh_node.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]

func _track_origin(track: Dictionary, axis: Vector2, across: Vector2) -> Vector3:
	# Follow the camera ray so the print stays aligned with the 2D boot
	# even on raised ground. Sample only the floor, never the arch above it.
	var p: Vector2 = track.pos
	var ray := cam.global_basis.z
	var origin := v(p)
	var room: int = track.room
	if room < 0: return origin + ray*0.06
	_prepare_track_floor(room)
	if not track_floors.has(room): return origin + ray*0.06
	var floor_points: PackedVector3Array = track_floors[room]
	var samples := [origin,origin+v(axis)*1.7,origin-v(axis)*1.7,origin+v(across)*0.9,origin-v(across)*0.9]
	var lift := 0.0
	for i in range(0,floor_points.size(),3):
		var a := floor_points[i]
		# Room floor triangles have a maximum edge of 10 units.
		if a.distance_squared_to(origin) > 256.0: continue
		for sample: Vector3 in samples:
			var hit: Variant = Geometry3D.segment_intersects_triangle(sample+ray*4.0,sample-ray*4.0,a,floor_points[i+1],floor_points[i+2])
			if hit != null: lift = maxf(lift,ray.dot(hit-sample))
	return origin + ray*(lift+0.06)

func step_visibility(zoom: float, link: int, delta: Vector2, lift: float = 0.0) -> float:
	var detail := smoothstep(0.85,1.35,zoom)
	if link < 0 or detail <= 0.0: return detail
	var radius: float = gallery_opening_radii.get(link,0.0)
	if radius < 1.0: return 0.0
	# Match the projected roof cut. Particle lift is already in screen-plane units.
	var projected := delta-Vector2.DOWN*(lift/preload("res://scripts/scenery_occlusion.gd").SIN_ELEVATION)
	return detail*(1.0-smoothstep(radius*0.32,radius*0.58,projected.length()))

func _sync_tracks(game: Node) -> void:
	if not formations_active or helmet_mode or diagnostic or game.zoom_level <= 0.85 or game._boot_tracks.is_empty():
		if track_batch != null: track_batch.visible_instance_count = 0
		return
	if track_batch == null: track_batch = _create_track_batch(game)
	var count := 0
	for track: Dictionary in game._boot_tracks:
		var point: Vector2 = track.pos
		if not game._is_revealed(point): continue
		var fade := 1.0-smoothstep(3.0,18.0,track.age)
		fade *= step_visibility(game.zoom_level,track.link,point-game.unit_position)
		if fade < 0.02: continue
		var axis: Vector2 = track.axis
		var across: Vector2 = axis.orthogonal()*track.side
		if not track.has("origin_3d"):
			track.origin_3d = _track_origin(track,axis,across)
		track_batch.set_instance_transform(count,Transform3D(v(axis),Vector3.UP,v(across),track.origin_3d))
		track_batch.set_instance_color(count,Color(1.0,1.0,1.0,fade))
		var profile: Geology = room_profiles.get(track.room) if track.room >= 0 else tunnel_profiles.get(track.link)
		# Keep instance channels in [0,1] even far from the world origin.
		var origin: Vector3 = track.origin_3d
		var correction := (point-Vector2(origin.x,origin.z))/8.0+Vector2(0.5,0.5)
		track_batch.set_instance_custom_data(count,Color(correction.x,correction.y,profile.phase if profile else 0.0,profile.sediment if profile else 0.5))
		count += 1
	track_batch.visible_instance_count = count

# The engine caps frame starts. With variable CPU work, two submissions can
# still bunch up before a room opens. Spend part of the idle time before
# submission, keeping the deadline anchored rather than accumulating sleeps.
func _pace_oxide_draw() -> void:
	var enabled := _pace_this_draw
	_pace_this_draw = false
	if not enabled or Engine.max_fps != 60 or not screen.visible:
		_next_draw_usec = 0.0
		return
	const PERIOD := 1000000.0/60.0
	var now := Time.get_ticks_usec()
	var spare := _next_draw_usec-now
	if spare < -PERIOD or spare > 6500.0:
		_next_draw_usec = now+PERIOD
		return
	if spare > 300.0:
		OS.delay_usec(int(spare-250.0))
	_next_draw_usec += PERIOD

func sync(game: Node) -> void:
	_last_game = game
	_pace_this_draw = Engine.max_fps == 60 and formations_active and not helmet_mode and not diagnostic and not game._p81_preparing and not game._shaft_loading and game._biome_at_depth(game.current_level) == 1 and game.display_options.vsync.selected == 0
	var size: Vector2 = game.get_viewport_rect().size
	vp.size = game.display_options.cave_render_size(size) if is_instance_valid(game.display_options) else Vector2i(size)
	vp.scaling_3d_scale = 1.0
	screen.size = size
	if helmet_mode: screen.queue_redraw()
	layer.visible = screen.visible and show_legend
	game._v47_art_object_projection = false
	var zero: Vector2 = game._world_to_screen(Vector2.ZERO)
	var z: float = maxf(0.01,game.zoom_level)
	var ratio: float = 0.57
	var center := (size*0.5-zero)/z
	var target := Vector3(center.x,0,center.y/ratio)
	# Snow and polished ice clip under the visor spotlight. Compensate only
	# in that camera, leaving the room, the lamp ranges and fog unchanged.
	world_env.tonemap_exposure = 0.55 if helmet_mode and game._biome_at_depth(game.current_level) == 7 else 1.0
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
	var material_mode: String = str(diagnostic)+":"+str(_stone_biome)+":"+key
	if material_mode != last_material_mode:
		_apply_materials()
		last_material_mode = material_mode
	_sync_classic_floor(game)
	_sync_gallery_cutaway(game)
	_sync_tracks(game)
	_sync_3d_fog(game)
	_sync_local_lights(game,Vector2(target.x,target.z))
	_sync_base_lights(game)
	_sync_helmet_landmarks(game)
	general_view_center = Vector2(target.x, target.z)
	if helmet_mode:
		_sync_mouth_lights(game, general_view_center)
	_sync_mineral_glow(game,Vector2(target.x,target.z))
	if helmet_mode or diagnostic: _restore_sprite_light()
	legend.text = "OXIDAT_792 · 3D %s\n%d sales · %d galeries\nRetall: %d%%\nCache: %s (%d ms)\nRAM: %d/%d\nF7 Boira 3D: %s\nF9 Original / 3D\nF11 General / casc\nJ/K Retall -/+\nT Materials\nF10 Llegenda\nWASD: caminar (casc)\nRatoli: mirar (casc)\nEsc: cursor / clic: capturar" % ["CASC" if helmet_mode else "GENERAL",game.world.caves.size(),game.world.corridors.size(),roundi(cut*100),cache_status,cache_ms,memory_meshes.size(),RAM_CACHE_LIMIT,"OFF" if (fog_test_off or game.dev_mode) else "ON"]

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
	var key := _configure_mesh(game)
	if key != signature:
		await _prepare_mesh_async(game.world,key,progress)
		if signature != key or not is_same(geometry_world,game.world): return
	if helmet_mode: return
	_last_game = game
	var prepared_signature: String = signature
	if formations_active:
		if progress.is_valid(): progress.call(64.0,"Preparant recorreguts i boira de les galeries")
		game._prepare_oxide_routes()
	# Jamb rubble and loose stones share these sprites. Both source bounds
	# and foot anchors read pixels back from the GPU on first use.
	if formations_active and painted_scree_active:
		for slot in game.OXIDE_SCREE_ART.size():
			var art: Texture2D = game._biome_scree(slot)
			game._oxide49_foot_uv(art,game._oxidized_visible_source(art),0.91)
	var rooms: Array[int] = []
	if arrival_room >= 0 and arrival_room < game.world.caves.size():
		rooms.append(arrival_room)
	for room in game.world.caves:
		if int(room.id) != arrival_room: rooms.append(int(room.id))
	for i in range(rooms.size()):
		if signature != prepared_signature or not is_same(geometry_world, game.world): return
		if progress.is_valid():
			progress.call(65.0 + 27.0 * float(i) / rooms.size(), "Preparant sala %02d · %d/%d · boques i objectes" % [rooms[i] + 1, i + 1, rooms.size()])
		_prop_wall_index(rooms[i])
		# Read back one floor per loading frame, never at the doorway.
		if formations_active: _prepare_track_floor(rooms[i])
		var room: Dictionary = game.world.caves[rooms[i]]
		if formations_active:
			game._room_scan_cells(room)
			if is_instance_valid(game._cave_lighting):
				game._cave_lighting.room_mask_cells(game,room)
		wall_lamp_anchor(game, room)
		var arch_style: int = room_profiles[room.id].formation if formations_active and room_profiles.has(room.id) else -1
		await game._prepare_3d_room_props(room, room_mouths(game, rooms[i]), arch_style)
		_room_fog_cells(room, game.world.grid_size, float(game.world.cell_size))
		var anchors := room_lamp_layout(game, room)
		if formations_active:
			for anchor in anchors: game._lamp_grain_layout(anchor)
		if formations_active and painted_scree_active:
			scree_groups(rooms[i])
		await get_tree().process_frame
	if signature != prepared_signature or not is_same(geometry_world, game.world): return
	if progress.is_valid(): progress.call(95.0, "Carregant les últimes textures")
	while not game._v34_environment_pending.is_empty():
		game._v34_pump_environment_images()
		await get_tree().process_frame
		if signature != prepared_signature or not is_same(geometry_world, game.world): return
	await _apply_materials(true)
	if signature != prepared_signature or not is_same(geometry_world, game.world): return
	last_material_mode = str(diagnostic) + ":" + str(_stone_biome) + ":" + signature
	if formations_active:
		for id in rooms: wall_fall_sites(id)
	_sync_gallery_cutaway(game)
	_sync_3d_fog(game)
	if formations_active and not diagnostic:
		await _prepare_gallery_lighting(game)
	if progress.is_valid(): progress.call(100.0, "Preparant l’arribada" if game._shaft_transition_active else "Estrat 3D preparat")

var gallery_lighting_prepared := false

func _prepare_gallery_lighting(game: Node) -> void:
	if gallery_lighting_prepared or DisplayServer.get_name() == "headless": return
	game._gallery_lamp_d_glow_texture()
	if game._oxidized_strip == null:
		game._oxidized_strip = game._load_gallery_lamp_d_texture("res://assets/gallery_lights/oxidized_strip.png")
	# Compatibility compiles different lighting variants on the first frame
	# with one and two shadowed lights. Prime both offscreen during descent.
	for sector in sector_nodes:
		if not sector.mesh.surface_get_name(0).begins_with("gallery:"): continue
		var staging := SubViewport.new()
		staging.size = Vector2i(64,64)
		staging.own_world_3d = true
		add_child(staging)
		var sample := MeshInstance3D.new()
		sample.mesh = sector.mesh
		for i in sample.mesh.get_surface_count():
			sample.set_surface_override_material(i,sector.get_surface_override_material(i))
		staging.add_child(sample)
		var center := sample.get_aabb().get_center()
		# A lamp near a threshold also lights the adjoining room's wall and
		# floor materials, sometimes without a shadow pass.
		for room in sector_nodes:
			if not room.mesh.surface_get_name(0).begins_with("room:"): continue
			var neighbor := MeshInstance3D.new()
			neighbor.mesh = room.mesh
			for i in neighbor.mesh.get_surface_count():
				neighbor.set_surface_override_material(i,room.get_surface_override_material(i))
			neighbor.position = center-neighbor.get_aabb().get_center()
			staging.add_child(neighbor)
			break
		var camera := Camera3D.new()
		staging.add_child(camera)
		camera.position = center + Vector3(0,100,100)
		camera.look_at(center)
		# Prime the instanced sole shader in the staging viewport. Use a
		# separate instance buffer so loading cannot overwrite live tracks.
		if track_batch == null: track_batch = _create_track_batch(game)
		var sole := MultiMeshInstance3D.new()
		sole.multimesh = track_batch.duplicate()
		sole.multimesh.set_instance_transform(0,Transform3D(Basis.IDENTITY,center))
		sole.multimesh.set_instance_color(0,Color.WHITE)
		sole.multimesh.visible_instance_count = 1
		sole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		staging.add_child(sole)
		staging.add_child(DirectionalLight3D.new())
		for i in 3:
			var lamp := OmniLight3D.new()
			lamp.position = center + Vector3(i*10,5,0)
			lamp.omni_range = 48.0
			lamp.shadow_enabled = i < 2
			staging.add_child(lamp)
			staging.render_target_update_mode = SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
		staging.queue_free()
		gallery_lighting_prepared = true
		break

func _prepare_mesh(game: Node) -> void:
	var key := _configure_mesh(game)
	if key != signature:
		_load_or_build(game.world,key)

func _configure_mesh(game: Node) -> String:
	# Only geometry fields contribute to the key; discovery and other mutable
	# gameplay data must not invalidate meshes.
	var biome: int = game._biome_at_depth(game.current_level)
	geology_active = geology_enabled and not helmet_mode and BIOME_ART.PROFILES.has(biome)
	if _stone_biome != biome:
		_select_stone(biome)
	var version := GEOLOGY_VERSION if geology_active else CACHE_VERSION
	blocks_active = geology_active and blocks_enabled
	if blocks_active: version = BLOCK_VERSION
	outcrops_active = blocks_active and outcrops_enabled
	if outcrops_active: version = OUTCROP_VERSION
	painted_scree_active = outcrops_active and painted_scree_enabled
	if painted_scree_active: version = PAINTED_SCREE_VERSION
	facets_active = painted_scree_active and facets_enabled
	if facets_active: version = FACET_VERSION
	foot_blocks_active = facets_active and foot_blocks_enabled
	if foot_blocks_active: version = FOOT_BLOCK_VERSION
	ledges_active = foot_blocks_active and ledges_enabled
	if ledges_active: version = LEDGE_VERSION
	crown_active = ledges_active and crown_enabled
	if crown_active: version = CROWN_VERSION
	formations_active = crown_active and formations_enabled
	if formations_active and not helmet_mode and _step_strata == null:
		_step_strata = _strata.get_image()
		if _step_strata != null: _step_strata.convert(Image.FORMAT_R8)
	if formations_active: version = FORMATION_VERSION
	if helmet_mode and _needs_gallery_batches(game.world): version = LARGE_HELMET_VERSION
	var mode_key: Array = [game.world.get("seed",0),game.current_level,helmet_mode,0 if helmet_mode else roundi(cut*100),version]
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
		var key_data: Array = [version,mode_key[0],mode_key[1],geometry_data,mode_key[2],mode_key[3]]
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
		mesh_cache_dir = "user://subterra_mesh_cache/v%d" % version
		room_profiles.clear()
		tunnel_profiles.clear()
		if formations_active:
			var gallery_seed := hash([game.world.seed,"gallery"])
			for index in game.world.corridors.size():
				tunnel_profiles[index] = Geology.new(gallery_seed,game.current_level,index)
		if geology_active:
			for room in game.world.caves:
				room_profiles[int(room.id)] = Geology.new(mode_key[0], game.current_level, room.id)
	return key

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

var helmet_landmarks: Array[Sprite3D] = []

func _helmet_landmark(index: int, art: Texture2D, point: Vector2, width: float, contact: float) -> void:
	if index == helmet_landmarks.size():
		var sprite := Sprite3D.new()
		sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sprite.shaded = true
		vp.add_child(sprite)
		helmet_landmarks.append(sprite)
	var node := helmet_landmarks[index]
	node.texture = art
	node.pixel_size = width / art.get_width()
	node.position = Vector3(point.x, (contact - 0.5) * art.get_height() * node.pixel_size, point.y)
	node.visible = true

func _sync_helmet_landmarks(game: Node) -> void:
	for sprite in helmet_landmarks: sprite.visible = false
	if not helmet_mode or diagnostic: return
	var entry: int = game.world.entry
	if game._has_field_module(entry) and _room_visible(game,entry) and not game._is_final_room(game.current_cave_id):
		var room: Dictionary = game.world.caves[entry]
		var fp: PackedVector2Array = game._biome_base_footprint(room)
		if fp.size() != 4: return
		var tex: Texture2D = game._biome_module_texture(game._biome_at_depth(game.current_level))
		var span := fp[0].distance_to(fp[1])
		var width := minf(span * 1.7, 55.0)
		_helmet_landmark(0,tex,(fp[0]+fp[2])*0.5,width,0.88)
	elif game._is_final_room(game.world.objective) and _room_visible(game,game.world.objective):
		var room: Dictionary = game.world.caves[game.world.objective]
		var radius: float = game.CoreAltar.radius(game,room)
		_helmet_landmark(0,game._sanctuary_texture(),room.position,radius*1.05,0.88)
		for i in game.CoreAltar.COUNT:
			var placed: bool = game.placed_relics.has(i)
			var tex: Texture2D = game.CoreAltar.Relics.relic_texture(i) if placed else game.CoreAltar.STONE
			_helmet_landmark(i+1,tex,room.position+game.CoreAltar.offset(i,radius),radius*(0.25 if placed else 0.175),0.97)

func _overview_base_lights() -> bool:
	return not helmet_mode

func _sync_base_lights(game: Node) -> void:
	var final_id:=int(game.world.get("objective",-1))
	core_light.visible = not diagnostic and not helmet_mode and game._is_final_room(final_id) and game.explored_caves.has(final_id) and not game.placed_relics.is_empty()
	if core_light.visible:
		var center:Vector2=game.world.caves[final_id].position
		var power:=float(game.placed_relics.size())/20.0
		core_light.position=Vector3(center.x,9.0,center.y)
		core_light.omni_range=24.0+power*43.0
		core_light.light_energy=power*4.0+(1.6 if power==1.0 else 0.0)
	for light in base_lights: light.visible = false
	var entry: int = int(game.world.entry)
	var enabled: bool = not diagnostic and _room_visible(game,entry) and (game._has_field_module(entry) if _overview_base_lights() else game._is_biome_workshop(entry))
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
		if _overview_base_lights():
			# The painted stairs are at u=0.34 and the windows at u=0.68.
			var room: Dictionary = game.world.caves[entry]
			var width: float = game._base_view_width(room,footprint)
			access = center + Vector2(-width*0.16, 3.0)
			equipment = center + Vector2(width*0.18, -width*0.12)
		base_lights[0].position = Vector3(access.x,6.0,access.y)
		base_lights[1].position = Vector3(equipment.x,12.0,equipment.y)
		for light in base_lights: light.visible = true
	var lift_enabled: bool = not diagnostic and _room_visible(game,entry) and game._has_level_elevator(entry)
	var lift_position: Vector2 = game._level_access_position(entry) if lift_enabled else Vector2.ZERO
	lift_light.visible = lift_enabled
	lift_light.position = Vector3(lift_position.x,5.0,lift_position.y)
	var state := [enabled,access,equipment,lift_enabled,lift_position]
	if formations_active and not helmet_mode and state == _base_uniforms: return
	_base_uniforms = state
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
	var room_energy := {}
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
			if formations_active and not helmet_mode and not diagnostic:
				strength *= game._tremor_lamp_power(room_id,p)
			if foreground_profiles.has(room_id):
				room_energy[room_id] = float(room_energy.get(room_id,0.0)) + clampf(strength,0.0,1.0) / anchors.size()
			# Slightly stronger than the raw 3D version so the room reads like the original 2D lighting.
			var wall_fixture: bool = not helmet_mode and is_wall_fixture(game,room,p)
			var height := wall_fixture_height(p) if wall_fixture else 10.5
			candidates.append({"p":p,"h":height,"energy":1.18*strength,"range":20.0,"color":Color(1.0,0.79,0.57),"distance":p.distance_squared_to(reference)})
	for corridor in game.world.corridors:
		for site in game._gallery_light_sites(corridor):
			if not game._gallery_lamp_installed(corridor,int(site.index)): continue
			var p: Vector2 = site.position
			candidates.append({"p":p,"h":5.0,"energy":0.92,"range":22.0,"color":Color(0.98,0.73,0.47),"distance":p.distance_squared_to(reference)})
	candidates.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return float(a.distance) < float(b.distance))
	if formations_active:
		var clock := floorf(game.fauna_time * 12.0) / 12.0
		for i in range(mini(candidates.size(),LOCAL_LIGHT_LIMIT)):
			var anchor: Vector2 = candidates[i].p
			var phase := anchor.dot(Vector2(0.73,0.31))
			var pulse := sin(clock*2.7+phase)*0.016 + sin(clock*5.3-phase)*0.009
			candidates[i].energy *= 0.975 + pulse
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
	var mode := lighting_test if formations_active and not helmet_mode else -1
	var send_lamps := mode < 0 or mode != _lamp_mode or count != lamp_sent or pools != lamp_pools
	_lamp_mode = mode
	lamp_sent = count
	lamp_pools = pools
	# Only delivered lamps in this room contribute to its indirect light.
	for room_id in foreground_profiles:
		var profile: Vector3 = foreground_profiles[room_id]
		var energy := minf(room_energy.get(room_id,0.0),1.0)
		if profile.z == energy: continue
		prop_clip_key = -1
		profile.z = energy
		foreground_profiles[room_id] = profile
		for material in foreground_materials[room_id]:
			material.set_shader_parameter("foreground_light",profile)
	if send_lamps:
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
	var powered: bool = game.flashlight_on and game.flashlight_charge > 0.0 and not helmet_mode and not diagnostic
	var beam_range: float = game._flashlight_radius() * 2.0 if powered else 0.0
	var headlamp_strength: float = 1.0 if powered else courtesy
	if helmet_mode or diagnostic: headlamp_strength = 0.0
	free_headlamp_strength = headlamp_strength
	var facing: Vector2 = Vector2(game.explorer_facing).normalized()
	if facing.is_zero_approx(): facing = Vector2.DOWN
	prop_beam = Vector3(facing.x,facing.y,beam_range) if beam_range > 0 else Vector3.ZERO
	explorer_light.visible = headlamp_strength > 0.0
	explorer_light.light_energy = 2.0 * headlamp_strength
	explorer_light.position = Vector3(player.x,7.0,player.y)
	# During a lamp installation the camera and beam can stay still for many frames.
	var beam := [not helmet_mode and not diagnostic,facing,headlamp_strength,beam_range]
	var full := not formations_active or helmet_mode
	var moved: bool = full or _beam_uniforms.is_empty() or _beam_uniforms[0] != player
	var changed: bool = full or _beam_uniforms.is_empty() or _beam_uniforms[1] != beam
	if moved:
		for mat in fog_materials:
			mat.set_shader_parameter("explorer_contact",player)
			mat.set_shader_parameter("headlamp_origin",player)
	if changed:
		for mat in fog_materials:
			mat.set_shader_parameter("contact_enabled",beam[0])
			mat.set_shader_parameter("headlamp_axis",facing)
			mat.set_shader_parameter("headlamp_strength",headlamp_strength)
			mat.set_shader_parameter("headlamp_range",beam_range)
	_beam_uniforms = [player,beam]

func _outside_altar(delta:Vector2, clearance:float) -> bool:
	delta.y = minf(delta.y,0.0) + maxf(delta.y-23.0,0.0)
	return delta.length()>clearance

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
	if game._is_final_room(id):
		var clearance:float=game.CoreAltar.radius(game,room)*1.28
		candidates=candidates.filter(func(p:Vector2)->bool:return _outside_altar(p-center,clearance))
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
	if result.is_empty():
		result.append(wall_lamp_anchor(game, room))
	elif crown_active and vault_finish_enabled:
		# A draw can precede the asynchronous mesh. Only cache the final layout.
		if mesh_node.mesh == null or _mesh_thread != null: return result
		_clear_lamp_silhouettes(game,room,result,samples)
	room_lamp_layout_cache[id] = result
	return result

# Use the finished wall raster and the upright lamp's projected dimensions.
# No viewport or zoom dependency. This runs once when laying out a room.
func _lamp_occluded(point: Vector2, raster: Dictionary) -> bool:
	return _lamp_blocked_height(point,raster) > 0.0

func _lamp_glass_clear(point: Vector2, raster: Dictionary) -> bool:
	# Allow the outer housing to meet rock, but keep the lit panes clear.
	return _lamp_blocked_height(point,raster,true) == 0.0

func _lamp_blocked_height(point: Vector2, raster: Dictionary, glass_only := false) -> float:
	var helper = preload("res://scripts/scenery_occlusion.gd")
	var depths: PackedFloat32Array = raster.values
	var size: Vector2i = raster.size
	var origin: Vector2i = raster.origin
	for lift in ([10.9,9.85,9.0] if glass_only else [12.45,10.5,8.5,5.0,0.35]):
		var radius := 1.15 if glass_only else (0.6 if lift == 5.0 else 1.8)
		var anchor := Vector3(point.x,float(lift)/helper.COS_ELEVATION,point.y)
		var projected := helper.project(anchor)
		var depth := helper.depth(anchor)
		for dx in [-radius,0.0,radius]:
			var cell := Vector2i(((projected+Vector2.RIGHT*dx)*2.0).round())-origin
			if cell.x < 0 or cell.y < 0 or cell.x >= size.x or cell.y >= size.y: continue
			if depths[cell.y*size.x+cell.x] > depth+0.35: return lift
	return 0.0

# The lift is in projected world units, just like the sprite offset.
# Never build a wall raster solely for airborne detail during a draw.
func dust_visible(room_id: int, point: Vector2, lift: float) -> bool:
	if not prop_wall_indices.has(room_id): return false
	var raster: Dictionary = prop_wall_indices[room_id]
	var helper = preload("res://scripts/scenery_occlusion.gd")
	var anchor := Vector3(point.x,lift/helper.COS_ELEVATION,point.y)
	var cell := Vector2i((helper.project(anchor)*2.0).round())-Vector2i(raster.origin)
	var dims: Vector2i = raster.size
	if cell.x < 0 or cell.y < 0 or cell.x >= dims.x or cell.y >= dims.y: return true
	return raster.values[cell.y*dims.x+cell.x] <= helper.depth(anchor)+0.35

func wall_fall_sites(room: int) -> PackedVector3Array:
	if visible_chip_sites.has(room): return visible_chip_sites[room]
	var result := PackedVector3Array()
	if not prop_wall_indices.has(room) or not wall_chip_sites.has(room): return result
	var cave: Dictionary = _last_game.world.caves[room]
	var lamps := room_lamp_layout(_last_game,cave)
	for site in wall_chip_sites[room]:
		var base := Vector2(site.x,site.z)
		var inward := base.direction_to(cave.position)
		var height := site.y*preload("res://scripts/scenery_occlusion.gd").COS_ELEVATION
		if not dust_visible(room,base+inward*1.5,height*0.88): continue
		if not dust_visible(room,base+inward*3.0,height*0.51): continue
		var hit := base+inward*4.7
		if not dust_visible(room,hit,0.2): continue
		if not _scree_clear_of_lamps(Vector4(hit.x,hit.y,6.0,0.0),lamps): continue
		result.append(site)
	visible_chip_sites[room] = result
	return result

func is_wall_fixture(game: Node, room: Dictionary, point: Vector2) -> bool:
	return point == wall_lamp_anchor(game,room) or (formations_active and mounted_lamps.has(point))

func wall_fixture_height(point: Vector2) -> float:
	return mounted_lamps[point].y if mounted_lamps.has(point) else WALL_LAMP_HEIGHT

func _mount_on_ledge(room_id: int, point: Vector2) -> void:
	# Search from the vault down to the lowest ledge. Leave enough space
	# for the 5.67-unit housing and require solid rock behind the bracket.
	const COS_ELEVATION = preload("res://scripts/scenery_occlusion.gd").COS_ELEVATION
	# A narrow side wall can support the housing at its edge. The bracket
	# stays within the 4.5-unit sprite, leaving the light and drone aligned.
	for offset: float in [0.0,-1.0,1.0,-1.8,1.8]:
		var support := point + Vector2.RIGHT * offset
		for step in range(21):
			var lift: float = WALL_LAMP_HEIGHT * COS_ELEVATION - step * 0.5
			var bottom := 2.4 if step == 20 else 1.6
			if dust_visible(room_id,support,lift-bottom) or dust_visible(room_id,support,lift-bottom+0.8): continue
			mounted_lamps[point] = Vector3(offset,lift / COS_ELEVATION,bottom)
			return

func _clear_lamp_silhouettes(game: Node, room: Dictionary, anchors: Array[Vector2], samples: Array[Vector2]) -> void:
	var raster := _prop_wall_index(room.id)
	for i in range(anchors.size()):
		var old := anchors[i]
		var wall_anchor := wall_lamp_anchor(game,room)
		if old == wall_anchor: continue
		var seek_glass := formations_active and not helmet_mode and not _lamp_glass_clear(old,raster)
		if not seek_glass and not _lamp_occluded(old,raster): continue
		# Preserve every floor sample served only by this lamp.
		var exclusive: Array[Vector2] = []
		for sample in samples:
			if sample.distance_squared_to(old) > 48.0*48.0: continue
			var shared := false
			for other in anchors:
				if other != old and sample.distance_squared_to(other) <= 48.0*48.0:
					shared = true
					break
			if not shared: exclusive.append(sample)
		var inward := old.direction_to(room.position)
		# A foreground ledge may hide the base. Only accept a partial view
		# if the entire lantern head clears it, preferring the shortest move.
		var best := old
		var best_height := _lamp_blocked_height(old,raster)
		# Keep the original search first. Only try finer offsets for a lamp
		# still clipped in the narrow gap between two coverage constraints.
		# Only extend beyond the original eight units for unresolved oxide lamps.
		var last_ring := 40 if formations_active and not helmet_mode else 24
		var glass_fallback := Vector2.INF
		for ring in range(1,last_ring+1):
			var fine := ring > 8
			var distance := (ring-8)*0.5 if fine else float(ring)
			var rays := 32 if fine else 16
			for step in range(rays):
				if fine and ring <= 24 and ring%2 == 0 and step%2 == 0: continue
				var sector := step if fine else ((step+1)/2 if step%2 == 1 else -step/2)
				var candidate := old+inward.rotated(sector*TAU/rays)*distance
				if candidate == wall_anchor: continue
				if game._is_final_room(room.id) and not _outside_altar(candidate-room.position,game.CoreAltar.radius(game,room)*1.28): continue
				var valid := true
				for other in anchors:
					if other != old and candidate.distance_squared_to(other) < 625.0:
						valid = false
						break
				if not valid: continue
				for sample in exclusive:
					if candidate.distance_squared_to(sample) > 48.0*48.0:
						valid = false
						break
				if not valid: continue
				var blocked := _lamp_blocked_height(candidate,raster)
				if formations_active and not helmet_mode and not _lamp_glass_clear(candidate,raster): continue
				if blocked >= 8.5:
					if seek_glass and best == old and not glass_fallback.is_finite() and room_lamp_is_clear(game,room,candidate,true):
						glass_fallback = candidate
					continue
				if blocked >= best_height and not (seek_glass and best == old): continue
				if blocked > 0 and not formations_active: continue
				if not room_lamp_is_clear(game,room,candidate,true): continue
				best = candidate
				best_height = blocked
				if blocked == 0: break
			if best_height == 0: break
		anchors[i] = glass_fallback if best == old and glass_fallback.is_finite() else best
		# Keep the coverage anchor and attach the lamp to the exposed rock face.
		if formations_active and not helmet_mode and _lamp_occluded(anchors[i],raster):
			_mount_on_ledge(room.id,anchors[i])

func _prepare_trail_bends(game: Node) -> void:
	trail_bends.clear()
	if not formations_active or helmet_mode or diagnostic: return
	# Score a small set of arcs once per layout. Match the floor shader's
	# signed lateral offset and leave navigation and discovery untouched.
	var blockers := {}
	for rock in game.world.get("solid_room_rocks_v1",[]):
		var id := int(rock.get("cave_id",-1))
		if not blockers.has(id): blockers[id] = []
		blockers[id].append(rock)
	for corridor in game.world.corridors:
		for end in ["a","b"]:
			var room_id := int(corridor[end])
			var hub: Vector2 = game.world.caves[room_id].position
			var span: Vector2 = corridor["exit_"+end]-hub
			var side := -span.orthogonal().normalized()
			var limit := minf(18.0,span.length()*0.26)
			var preferred := clampf(float(posmod(hash([game.world.seed,room_id,corridor.id]),201)-100)*0.1,-limit,limit)
			var key := Vector2i(room_id,corridor.id)
			trail_bends[key] = preferred
			var rocks: Array = blockers.get(room_id,[])
			var best := INF
			for candidate: float in [preferred,0.0,limit*0.5,-limit*0.5,limit,-limit]:
				var cost := absf(candidate-preferred)*0.14
				var previous := hub
				for sample in range(1,11):
					var u := float(sample)*0.1
					var next := hub+span*u+side*candidate*sin(PI*u)
					if not game._segment_is_walkable(previous,next,true): cost += 100.0
					previous = next
				for rock in rocks:
					var delta: Vector2 = rock.position-hub
					var t := clampf(delta.dot(span)/maxf(1.0,span.length_squared()),0.0,1.0)
					var gap := delta.distance_to(span*t+side*candidate*sin(PI*t))
					var radius := float(rock.get("visual_radius",10.0))+5.0
					cost += maxf(0.0,radius-gap)
				if cost < best:
					best = cost
					trail_bends[key] = candidate
				if best == 0.0: break

func _mouth_lights_visible(game: Node, corridor_id: int, room_id: int, threshold: Vector2) -> bool:
	if not helmet_mode:
		return game._room_3d_mouth_visible(room_id, threshold)
	return _room_visible(game, room_id) and (game.dev_mode or game._mouth_light_is_known(corridor_id, room_id))

func sync_painted_mouth_lights(game: Node, poses: Dictionary) -> void:
	_sync_mouth_lights(game, general_view_center, poses)

func _sync_mouth_lights(game: Node, view_center: Vector2, poses: Dictionary = {}) -> void:
	var reference: Vector2 = game.unit_position if helmet_mode else view_center
	var candidates: Array[Dictionary] = []
	var trails := {}
	var throats := {}
	var trail_beds := {}
	var trail_traits := {}
	var lit_entries := {}
	for index in game.world.corridors.size():
		var corridor: Dictionary = game.world.corridors[index]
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
			if formations_active and not diagnostic:
				var lanes: PackedVector4Array = trails.get(room_id,PackedVector4Array())
				if not helmet_mode and lanes.size() < 8 and (game.dev_mode or game._mouth_light_is_known(corridor_id,room_id)):
					lit_entries[room_id] = int(lit_entries.get(room_id,0)) | (1 << lanes.size())
				var bend: float = trail_bends.get(key,0.0)
				lanes.append(Vector4(threshold.x,threshold.y,clampf(width*0.42,5.0,10.0),bend))
				trails[room_id] = lanes
				var sockets_for_floor: PackedVector4Array = throats.get(room_id,PackedVector4Array())
				var outward := Vector2(corridor["direction_"+end]).normalized()
				var half_width := float(corridor.get("width_"+end,corridor.width))*GALLERY_WIDTH_SCALE*0.5
				sockets_for_floor.append(Vector4(outward.x,outward.y,half_width,_entrance_exposure(game,corridor_id)))
				throats[room_id] = sockets_for_floor
				var stone: Geology = tunnel_profiles[index]
				var beds: PackedVector4Array = trail_beds.get(room_id,PackedVector4Array())
				var traits: PackedVector2Array = trail_traits.get(room_id,PackedVector2Array())
				beds.append(Vector4(stone.dip.x,stone.dip.y,stone.spacing,stone.phase))
				traits.append(Vector2(stone.formation,stone.fracture))
				trail_beds[room_id] = beds
				trail_traits[room_id] = traits
			candidates.append({"key": key, "p": p, "axis": axis, "width": width, "distance": p.distance_squared_to(reference)})
	if formations_active:
		for room_id in classic_floor_materials:
			var mat: ShaderMaterial = classic_floor_materials[room_id]
			var lanes: PackedVector4Array = trails.get(room_id,PackedVector4Array())
			var count_lanes := mini(lanes.size(),8)
			var lit: int = lit_entries.get(room_id,0)
			# Compare the final padded buffers, including the valid prefix length.
			var state := [count_lanes, lit]
			if count_lanes > 0:
				lanes.resize(8)
				var sockets_for_floor: PackedVector4Array = throats[room_id]
				sockets_for_floor.resize(8)
				var beds: PackedVector4Array = trail_beds[room_id]
				var traits: PackedVector2Array = trail_traits[room_id]
				beds.resize(8)
				traits.resize(8)
				state.append_array([lanes, sockets_for_floor, beds, traits])
				if _floor_trail_state.get(room_id) == state: continue
				mat.set_shader_parameter("trails",lanes)
				mat.set_shader_parameter("throats",sockets_for_floor)
				mat.set_shader_parameter("trail_beds",beds)
				mat.set_shader_parameter("trail_traits",traits)
			elif _floor_trail_state.get(room_id) == state:
				continue
			_floor_trail_state[room_id] = state
			mat.set_shader_parameter("trail_count",count_lanes)
			mat.set_shader_parameter("lit_entries",lit)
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
	var glow := portal_glow_strength()
	if not formations_active or helmet_mode or _mouth_strength != glow or mouth_sent != count or mouth_positions != positions or mouth_axes != axes:
		for mat in fog_materials:
			mat.set_shader_parameter("mouth_count",count)
			mat.set_shader_parameter("portal_floor_strength",glow)
			mat.set_shader_parameter("mouth_positions",positions)
			mat.set_shader_parameter("mouth_axes",axes)
	_mouth_strength = glow if formations_active and not helmet_mode else -1.0
	mouth_sent = count
	mouth_positions = positions
	mouth_axes = axes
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
	var state := [count,pools,colours]
	if formations_active and not helmet_mode and state == _mineral_uniforms: return
	_mineral_uniforms = state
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

var _mesh_thread: Thread
var _mesh_builder: Node
var _mesh_lock := Mutex.new()
var _mesh_groups := 0

func _exit_tree() -> void:
	if RenderingServer.frame_pre_draw.is_connected(_pace_oxide_draw):
		RenderingServer.frame_pre_draw.disconnect(_pace_oxide_draw)
	if _mesh_thread != null:
		_mesh_thread.wait_to_finish()
		_mesh_thread = null
		_mesh_builder.free()

func _completed_groups() -> int:
	_mesh_lock.lock()
	var count := _mesh_groups
	_mesh_lock.unlock()
	return count

func _prepare_mesh_async(world: Dictionary,key: String,progress: Callable) -> void:
	if memory_meshes.has(key):
		_load_or_build(world,key)
		return
	# All SurfaceTools, noise generators and mesh buffers belong to a detached
	# builder. Only the main thread touches the live viewport and RAM cache.
	var started := Time.get_ticks_msec()
	_mesh_builder = get_script().new()
	for field in ["cut","helmet_mode","geology_active","blocks_active","outcrops_active",
			"painted_scree_active","facets_active","foot_blocks_active","ledges_active",
			"crown_active","formations_active","room_profiles","tunnel_profiles","mesh_cache_dir"]:
		_mesh_builder.set(field,get(field))
	_mesh_builder.geometry_mode_key = geometry_mode_key.duplicate()
	var snapshot := {"seed":world.seed,"caves":world.caves.duplicate(true),"corridors":world.corridors.duplicate(true)}
	var thread := Thread.new()
	if thread.start(_mesh_builder._prepare_geometry.bind(snapshot,key)) != OK:
		_mesh_builder.free()
		_load_or_build(world,key)
		return
	_mesh_thread = thread
	var total: int = world.caves.size()+world.corridors.size()
	var jobs: int = total + (0 if helmet_mode else world.caves.size())
	var last := 0
	while thread.is_alive():
		var count: int = _mesh_builder._completed_groups()
		if count != last and progress.is_valid():
			var phase := "Creant geometria · %d/%d" % [count,total] if count < total else "Desant la geometria"
			if count > total: phase = "Preparant el relleu · %d/%d" % [count-total,jobs-total]
			progress.call(64.0*count/jobs,phase)
			last = count
		await get_tree().process_frame
	var mesh: ArrayMesh = thread.wait_to_finish()
	_mesh_thread = null
	cache_status = _mesh_builder.cache_status
	var indices: Dictionary = _mesh_builder.prop_wall_indices
	_mesh_builder.free()
	if cache_disk_key == key and is_same(geometry_world,world):
		_install_mesh(mesh,key,started)
		prop_wall_indices = indices

func _prepare_geometry(world: Dictionary,key: String) -> ArrayMesh:
	var mesh := _read_or_generate(world,key)
	if not helmet_mode:
		signature = key
		for room in world.caves:
			_prop_wall_index(room.id,mesh)
			_mesh_lock.lock()
			_mesh_groups = world.caves.size()+world.corridors.size()+prop_wall_indices.size()
			_mesh_lock.unlock()
	return mesh

func _load_or_build(world: Dictionary,key: String) -> void:
	var started := Time.get_ticks_msec()
	var mesh: ArrayMesh = memory_meshes.get(key)
	if mesh != null:
		cache_status = "RAM HIT"
	else:
		mesh = _read_or_generate(world,key)
	_install_mesh(mesh,key,started)

func _read_or_generate(world: Dictionary,key: String) -> ArrayMesh:
	var path: String = mesh_cache_dir.path_join(key+".res")
	var mesh: ArrayMesh = null
	if FileAccess.file_exists(path):
		mesh = ResourceLoader.load(path,"ArrayMesh",ResourceLoader.CACHE_MODE_IGNORE) as ArrayMesh
		if mesh != null and mesh.get_surface_count() > 0:
			cache_status = "DISK HIT"
		else:
			mesh = null
	if mesh == null:
		mesh = _generate_mesh(world)
		cache_status = "MISS / generat"
		var dir_error: int = DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(mesh_cache_dir))
		if dir_error == OK or dir_error == ERR_ALREADY_EXISTS:
			var temp_path: String = mesh_cache_dir.path_join("%s.%d.%d.tmp.res"%[key,OS.get_process_id(),get_instance_id()])
			var save_error: int = ResourceSaver.save(mesh,temp_path,ResourceSaver.FLAG_COMPRESS)
			if save_error == OK:
				var rename_error: int = DirAccess.rename_absolute(ProjectSettings.globalize_path(temp_path),ProjectSettings.globalize_path(path))
				if rename_error != OK: cache_status += " / error disc"
			else: cache_status += " / error desat"
		else: cache_status += " / error carpeta"
	return mesh

func _install_mesh(mesh: ArrayMesh,key: String,started: int) -> void:
	for sector in sector_nodes:
		sector.free()
	sector_nodes.clear()
	gallery_span_keys.clear()
	gallery_image_key.clear()
	gallery_background.clear()
	gallery_background_key.clear()
	changing_gallery = -1
	mesh_node.show()
	mouth_sent = 0
	lamp_sent = 0
	mouth_positions.clear()
	mouth_axes.clear()
	lamp_pools.clear()
	mesh_node.mesh = mesh
	room_scree = mesh.get_meta("room_scree", {}) if painted_scree_active else {}
	memory_meshes[key] = mesh
	memory_order.erase(key)
	memory_order.append(key)
	while memory_order.size() > RAM_CACHE_LIMIT:
		memory_meshes.erase(memory_order.pop_front())
	signature = key
	prop_wall_indices.clear()
	vault_dust_sites.clear()
	wall_chip_sites.clear()
	visible_chip_sites.clear()
	track_floors.clear()
	visible_scree.clear()
	scree_details.clear()
	displaced_chips.clear()
	rolling_chips.clear()
	room_lamp_layout_cache.clear()
	wall_lamp_anchors.clear()
	mounted_lamps.clear()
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

# Test the core of each decorative cluster against the completed mesh,
# in the same projected coordinates as sync_prop_clip. No camera dependence.
# Use the same projected space as the sprites, independent of camera and zoom.
func _scree_clear_of_lamps(stone: Vector4, lamps: Array[Vector2]) -> bool:
	var half_width := stone.z * 0.55
	for lamp in lamps:
		if absf(lamp.x-stone.x) > half_width+2.9: continue
		var dy := (stone.y-lamp.y)*preload("res://scripts/scenery_occlusion.gd").SIN_ELEVATION
		var top := 13.0
		var bottom := 1.0
		if mounted_lamps.has(lamp):
			var lift := wall_fixture_height(lamp)*preload("res://scripts/scenery_occlusion.gd").COS_ELEVATION
			top = lift+3.3
			bottom = 3.3-lift
		if dy >= -top-stone.z*0.16 and dy <= bottom+stone.z*0.82: return false
	return true

func scree_for_room(room_id: int) -> PackedVector4Array:
	var stones: PackedVector4Array = room_scree.get(room_id,PackedVector4Array())
	if not unified_rock_enabled or not ledges_active or stones.is_empty(): return stones
	if visible_scree.has(room_id): return visible_scree[room_id]
	var raster := _prop_wall_index(room_id)
	var result := PackedVector4Array()
	var blocked := PackedVector4Array()
	var room: Dictionary = _last_game.world.caves[room_id]
	var lamps := room_lamp_layout(_last_game,room)
	for stone in stones:
		if _scree_clear(stone,raster) and (not formations_active or _scree_clear_of_lamps(stone,lamps)): result.append(stone)
		else: blocked.append(stone)
	# Keep fully visible groups first. Only try nearby free floor for clipped ones.
	for stone in blocked:
		var start := Vector2(stone.x,stone.y)
		var inward := start.direction_to(room.position)
		var shifts := [Vector2(3,0),Vector2(6,0)]
		if formations_active:
			shifts.append_array([Vector2(3,5),Vector2(3,-5)])
		for shift: Vector2 in shifts:
			var point := start.move_toward(room.position,shift.x)+inward.orthogonal()*shift.y
			var candidate := Vector4(point.x,point.y,stone.z,stone.w)
			if not _scree_clear(candidate,raster): continue
			if formations_active and not _scree_clear_of_lamps(candidate,lamps): continue
			if not _last_game._room_3d_lamp_is_clear(point,room,true): continue
			var free := true
			for lamp in lamps:
				if point.distance_to(lamp) < stone.z*0.55+4.0: free = false
			for other in result:
				if point.distance_to(Vector2(other.x,other.y)) < (stone.z+other.z)*0.66: free = false
			if not free: continue
			result.append(candidate)
			break
	visible_scree[room_id] = result
	return result

# Cosmetic variants stay independent of the cached rock positions and the camera.
func scree_groups(room_id: int) -> Array:
	if scree_details.has(room_id): return scree_details[room_id]
	var groups := []
	var stones := scree_for_room(room_id)
	if stones.is_empty(): return groups
	if not formations_active:
		for stone in stones: groups.append(PackedVector4Array([stone]))
		return groups
	var room: Dictionary = _last_game.world.caves[room_id]
	var variants: int = _last_game.OXIDE_SCREE_ART.size()
	var lamps := room_lamp_layout(_last_game,room)
	var occupied := stones.duplicate()
	for stone in stones:
		var point := Vector2(stone.x,stone.y)
		var used := 0
		for group in groups:
			var other: Vector4 = group[0]
			if point.distance_squared_to(Vector2(other.x,other.y)) < 22.0*22.0:
				used |= 1 << int(other.w)
		for offset in variants:
			var variant := (int(stone.w)+offset)%variants
			if not (used & (1 << variant)):
				stone.w = variant
				break
		var pieces := PackedVector4Array([stone])
		if stone.z >= 6.5:
			var rng := RandomNumberGenerator.new()
			rng.seed = hash([_last_game.world.seed,room_id,point,"chips"])
			var inward := point.direction_to(room.position)
			var side := 1.0 if rng.randf() > 0.5 else -1.0
			for i in rng.randi_range(1,3):
				var size := stone.z*rng.randf_range(0.20,0.42)
				var chip := point+inward.rotated(side*rng.randf_range(0.14,1.25))*stone.z*rng.randf_range(0.62,1.12)
				side = -side
				var free := true
				for other in occupied:
					if chip.distance_to(Vector2(other.x,other.y)) < (size+other.z)*0.55:
						free = false
						break
				if not free or not _last_game._point_inside_cave_id(chip,room_id): continue
				var fragment := Vector4(chip.x,chip.y,size,(int(stone.w)+i+1)%variants)
				if not _scree_clear_of_lamps(fragment,lamps): continue
				if not _scree_clear(fragment,_prop_wall_index(room_id)): continue
				pieces.append(fragment)
				occupied.append(fragment)
		groups.append(pieces)
	scree_details[room_id] = groups
	return groups

func chip_position(stone: Vector4) -> Vector2:
	if not displaced_chips.has(stone): return Vector2(stone.x,stone.y)
	return displaced_chips[stone].point

func tick_chips(delta: float) -> void:
	for i in range(rolling_chips.size()-1,-1,-1):
		var roll := rolling_chips[i]
		roll.t = minf(1.0,roll.t + delta/roll.duration)
		var t: float = roll.t
		var travel := t*(2.0-t)
		roll.point = roll.start.lerp(roll.end,travel)
		roll.angle = TAU*roll.spin*travel
		roll.lift = roll.height*sin(PI*minf(1.0,t/0.43))
		if t >= 1.0:
			roll.angle = 0.0
			roll.lift = 0.0
			rolling_chips.remove_at(i)

func kick_chip(foot: Vector2, axis: Vector2, side: float, running: bool, room: int) -> void:
	if room < 0 or not painted_scree_active or not formations_active or helmet_mode or diagnostic: return
	var groups := scree_groups(room)
	for group in groups:
		for stone: Vector4 in group:
			if stone.z > 3.8: continue
			var start := chip_position(stone)
			if start.distance_to(foot) > 1.15+stone.z*0.45: continue
			if displaced_chips.has(stone) and displaced_chips[stone].t < 1.0: continue
			var direction := (axis+axis.orthogonal()*side*0.55+(start-foot)*0.32).normalized()
			var reach := (7.5 if running else 4.8)*clampf(2.6/stone.z,0.75,1.3)
			var finish := start
			var lamps := room_lamp_layout(_last_game,_last_game.world.caves[room])
			var mouths: Array = _last_game._mouth_rubble_keepouts.get(room,[])
			for step in range(9):
				var point := start+direction*reach*step/8.0
				if not mouths.is_empty():
					var width: float = stone.z*_last_game.zoom_level
					var rect := Rect2(_last_game._world_to_screen(point)-Vector2(0.55,0.82)*width,Vector2(1.1,0.98)*width)
					if _last_game._rubble_overlaps_mouth(rect,mouths): break
				var moved := Vector4(point.x,point.y,stone.z,stone.w)
				if not _last_game._point_inside_cave_id(point,room) or not _last_game._is_revealed(point): break
				if not _scree_clear_of_lamps(moved,lamps) or not _scree_clear(moved,_prop_wall_index(room)): break
				if not _chip_path_free(stone,point,groups): break
				finish = point
			if start.distance_to(finish) < stone.z*0.8: continue
			var roll := {"start":start,"end":finish,"point":start,"t":0.0,"angle":0.0,"lift":0.0,
				"spin":1.0 if direction.x >= 0 else -1.0,"height":0.85 if running else 0.46,
				"duration":0.32+start.distance_to(finish)*0.043}
			displaced_chips[stone] = roll
			rolling_chips.append(roll)
			return

func _chip_path_free(stone: Vector4, point: Vector2, groups: Array) -> bool:
	for group in groups:
		for other: Vector4 in group:
			if other != stone and point.distance_to(chip_position(other)) < (stone.z+other.z)*0.5:
				return false
	return true

func _scree_clear(stone: Vector4,raster: Dictionary) -> bool:
	var origin: Vector2i = raster.origin
	var size: Vector2i = raster.size
	var depths: PackedFloat32Array = raster.values
	var helper = preload("res://scripts/scenery_occlusion.gd")
	var foot := Vector3(stone.x,0,stone.y)
	var covered := 0
	for h in [0.06,0.22,0.36]:
		var sample_point: Vector3 = foot + Vector3.UP*stone.z*h
		var projected: Vector2 = helper.project(sample_point)
		var depth: float = helper.depth(sample_point)
		for x in [-0.32,0.0,0.32]:
			var cell := Vector2i(((projected+Vector2.RIGHT*x*stone.z)*2.0).round())-origin
			if cell.x < 0 or cell.y < 0 or cell.x >= size.x or cell.y >= size.y: continue
			if depths[cell.y*size.x+cell.x] > depth+0.35: covered += 1
	return covered < 2

func _prop_wall_index(room_id: int, source: ArrayMesh = null) -> Dictionary:
	if prop_wall_indices.has(room_id): return prop_wall_indices[room_id]
	var path := mesh_cache_dir.path_join("%s-depth%d-room%d.bin" % [signature, DEPTH_CACHE_VERSION, room_id])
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
	var old_path := mesh_cache_dir.path_join("%s-depth1-room%d.bin" % [signature, room_id])
	if FileAccess.file_exists(old_path):
		var old_file := FileAccess.open_compressed(old_path, FileAccess.READ)
		if old_file != null:
			var old_data: Variant = old_file.get_var(false)
			if old_data is Dictionary and old_data.get("faces") is Array:
				faces = old_data.faces
	var helper = preload("res://scripts/scenery_occlusion.gd")
	if faces.is_empty():
		if source == null: source = mesh_node.mesh
		var walls := ArrayMesh.new()
		var prefix := "room:%d:" % room_id
		for i in range(source.get_surface_count()):
			var surface_name: String = source.surface_get_name(i)
			if surface_name.begins_with(prefix) and not surface_name.ends_with(":0"):
				walls.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, source.surface_get_arrays(i))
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

func _prop_beam_light(delta: Vector2) -> float:
	# Match campaign_classic_floor.gdshader at the sprite's ground anchor.
	if prop_beam.z < 1.0: return 0.0
	var axis := Vector2(prop_beam.x,prop_beam.y)
	var reach := delta.dot(axis)
	if reach <= 0.0 or reach >= prop_beam.z: return 0.0
	var spread := 7.0+reach*0.55
	var core := 1.0-smoothstep(spread*0.14,spread,absf(delta.cross(axis)))
	return core*smoothstep(0.0,8.0,reach)*(1.0-smoothstep(0.36,1.0,reach/prop_beam.z))

func sync_prop_clip(game: CanvasItem, targets: Array[Dictionary], zoom: float) -> void:
	finish_prop_clip(begin_prop_clip(game, targets, zoom))

func begin_prop_clip(game: CanvasItem, targets: Array[Dictionary], zoom: float) -> Dictionary:
	if helmet_mode or diagnostic or mesh_node.mesh == null: return {}
	var view_size: Vector2 = game.get_viewport_rect().size
	var dims := Vector2i((view_size / 3.0).ceil())
	var mouth_count := mouth_sent
	var lamp_count := lamp_sent
	var beam_strength: float = portal_glow_strength()
	var zero: Vector2 = game._world_to_screen(Vector2.ZERO)
	var geometry := hash([signature,dims,zoom,targets,zero,formations_active])
	var key: int = hash([geometry,mouth_count,mouth_positions,mouth_axes,lamp_count,lamp_pools,beam_strength,free_headlamp_strength,game.unit_position,prop_beam])
	if prop_clip_material == null:
		prop_clip_material = ShaderMaterial.new()
		prop_clip_material.shader = preload("res://scripts/campaign_prop_occlusion.gdshader")
	var profile_id: int = game._biome_at_depth(game.current_level)
	prop_clip_material.set_shader_parameter("cool_material", profile_id in [4, 7])
	if sprite_material_owner != game:
		_restore_sprite_light()
		sprite_material_owner = game
		previous_game_material = game.material
		game.material = prop_clip_material
	if key == prop_clip_key and prop_clip_texture != null: return {}
	var screen_to_grid: Vector2 = Vector2(dims)/view_size
	var prepared: Array[Dictionary] = []
	var lights := PackedByteArray()
	# Resolve mouth depth last and feather its influence in sprite space.
	var ordered_targets: Array[Dictionary] = []
	for target in targets:
		if not target.get("mouth_sprite", false): ordered_targets.append(target)
	for target in targets:
		if target.get("mouth_sprite", false): ordered_targets.append(target)
	for target in ordered_targets:
		var room_id: int = target.get("room_id",-1)
		if room_id < 0: continue
		var rect: Rect2 = target.screen_rect
		var low := Vector2i((rect.position*screen_to_grid).floor()).max(Vector2i.ZERO)
		var high := Vector2i((rect.end*screen_to_grid).ceil()).min(dims)
		if high.x <= low.x or high.y <= low.y: continue
		var on_floor: bool = target.get("on_floor",false)
		var mouth_sprite: bool = target.get("mouth_sprite",false)
		var foot: Vector2 = target.get("flat",Vector2.ZERO)
		var beam_light: float = 0.0
		var lantern_light: float = 0.0
		if not on_floor and target.get("light_from_scene",false):
			for i in range(lamp_count):
				var lamp: Vector4 = lamp_pools[i]
				var distance: float = foot.distance_to(Vector2(lamp.x,lamp.y))/maxf(lamp.z,1.0)
				lantern_light = maxf(lantern_light,(1.0-smoothstep(0.05,0.72,distance))*lamp.w)
				if profile_id in [4,7,10,13,16,19,20] and room_id >= 0:
					# Diffuse spill on foliage and stone near the edge of a lit pool.
					lantern_light = maxf(lantern_light,0.32*(1.0-smoothstep(0.45,1.08,distance))*lamp.w)
			if foreground_profiles.has(room_id) and not mouth_sprite:
				var profile: Vector3 = foreground_profiles[room_id]
				var front := smoothstep(0.0,0.58,(foot.y-profile.x)*profile.y)
				lantern_light += (1.0-lantern_light)*front*profile.z*0.23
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
		var direct := _prop_beam_light(foot-game.unit_position) if target.get("light_from_scene",false) else 0.0
		var sprite_light: int = roundi(255.0*clampf(lantern_light*1.35+beam_light*beam_strength*1.7+maxf(helmet_near*0.72,direct),0.0,1.0))
		if not on_floor and not mouth_sprite and target.get("light_from_scene",false) and not target.get("mounted_lamp",false):
			lights.append(sprite_light)
		prepared.append({"target":target, "low":low, "high":high, "light":sprite_light,
			"raster":_prop_wall_index(room_id)})
	if formations_active and geometry == _clip_geometry and not _clip_pixels.is_empty():
		if lights != _clip_lights:
			_refresh_clip_light(prepared, dims)
			_clip_lights = lights
		prop_clip_key = key
		return {}
	# Independent horizontal bands keep the original draw order within every
	# texel. Workers only read the snapshot and own their pixel buffers.
	# During a tremor most sprites can occupy just a few central rows.
	# Distribute the projected work rather than giving each worker equal sky.
	var workers := clampi(OS.get_processor_count()/2,1,6) if formations_active and dims.y >= 240 else 1
	var boundaries := PackedInt32Array([0])
	if workers > 1:
		var costs := PackedInt32Array()
		costs.resize(dims.y+1)
		var total := dims.y * 8
		for item in prepared:
			var low: Vector2i = item.low
			var high: Vector2i = item.high
			var width := high.x-low.x
			costs[low.y] += width
			costs[high.y] -= width
			total += width*(high.y-low.y)
		var cost := 8
		var accumulated := 0
		for y in range(dims.y-1):
			cost += costs[y]
			accumulated += cost
			if accumulated*workers*2 >= total*boundaries.size():
				boundaries.append(y+1)
	boundaries.append(dims.y)
	var bands := boundaries.size()-1
	var results: Array[Dictionary] = []
	for i in bands: results.append({})
	var draw_band := _raster_clip_band.bind(prepared,results,dims,screen_to_grid,zoom,zero,formations_active,boundaries)
	var task := -1
	if bands > 1:
		task = WorkerThreadPool.add_group_task(draw_band,bands,workers,true,"Cave visibility")
	else:
		draw_band.call(0)
	return {"task":task, "results":results, "dims":dims, "key":key, "geometry":geometry, "lights":lights}

func _refresh_clip_light(prepared: Array[Dictionary], dims: Vector2i) -> void:
	# Only lit rectangles write alpha. Painting dimmest first reproduces the
	# per-texel maximum, even where overlapping lights fade or switch off.
	var lit: Array[Dictionary] = []
	for item in prepared:
		var target: Dictionary = item.target
		if target.get("light_from_scene",false) and not target.get("on_floor",false) and not target.get("mouth_sprite",false) and not target.get("mounted_lamp",false):
			lit.append(item)
	lit.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.light < b.light)
	for item in lit:
		var low: Vector2i = item.low
		var high: Vector2i = item.high
		var light: int = item.light
		for y in range(low.y,high.y):
			var row := y*dims.x
			for i in range((row+low.x)*4+3,(row+high.x)*4,4):
				_clip_pixels[i] = light
	prop_clip_texture.update(Image.create_from_data(dims.x,dims.y,false,Image.FORMAT_RGBA8,_clip_pixels))

func finish_prop_clip(batch: Dictionary) -> void:
	if batch.is_empty(): return
	if batch.task >= 0:
		WorkerThreadPool.wait_for_group_task_completion(batch.task)
	var results: Array[Dictionary] = batch.results
	var dims: Vector2i = batch.dims
	var bands := results.size()
	var pixels: PackedByteArray = results[0].pixels
	var has_cutaway: bool = results[0].active
	for i in range(1,bands):
		pixels.append_array(results[i].pixels)
		has_cutaway = has_cutaway or results[i].active
	if has_cutaway:
		var cutaway: PackedByteArray = results[0].cutaway
		for i in range(1,bands): cutaway.append_array(results[i].cutaway)
		var cutaway_image := Image.create_from_data(dims.x, dims.y, false, Image.FORMAT_R8, cutaway)
		if object_occlusion_texture == null or Vector2i(object_occlusion_texture.get_size()) != dims:
			object_occlusion_texture = ImageTexture.create_from_image(cutaway_image)
		else:
			object_occlusion_texture.update(cutaway_image)
	# Updating an ImageTexture in place preserves the shader binding.
	var binding := object_occlusion_texture if has_cutaway else null
	if not _cutaway_initialized or binding != _cutaway_binding:
		for mat in wall_fog_materials:
			mat.set_shader_parameter("object_cutaway_enabled", has_cutaway)
			if has_cutaway: mat.set_shader_parameter("object_cutaway_mask", binding)
		_cutaway_binding = binding
		_cutaway_initialized = true
	var image := Image.create_from_data(dims.x,dims.y,false,Image.FORMAT_RGBA8,pixels)
	if prop_clip_texture != null and Vector2i(prop_clip_texture.get_size()) == dims:
		prop_clip_texture.update(image)
	else:
		prop_clip_texture = ImageTexture.create_from_image(image)
		prop_clip_material.set_shader_parameter("wall_mask",prop_clip_texture)
	prop_clip_key = batch.key
	if formations_active:
		_clip_geometry = batch.geometry
		_clip_lights = batch.lights
		_clip_pixels = pixels
	else:
		_clip_pixels.clear()

static func _raster_clip_band(band: int, prepared: Array[Dictionary], results: Array[Dictionary], dims: Vector2i,
		screen_to_grid: Vector2, zoom: float, zero: Vector2, oxide: bool, boundaries: PackedInt32Array) -> void:
	var start := boundaries[band]
	var end := boundaries[band+1]
	var count := dims.x*(end-start)
	var pixels := PackedByteArray()
	pixels.resize(count*4)
	var cutaway := PackedByteArray()
	cutaway.resize(count)
	var affected := PackedInt32Array()
	var foreground := PackedByteArray()
	var protected_pixels := PackedInt32Array()
	var helper = preload("res://scripts/scenery_occlusion.gd")
	var pixel_to_world: Vector2 = Vector2.ONE/(screen_to_grid*zoom)
	for item in prepared:
		var low: Vector2i = item.low
		var high: Vector2i = item.high
		low.y = maxi(low.y,start)
		high.y = mini(high.y,end)
		if high.y <= low.y: continue
		var target: Dictionary = item.target
		var raster: Dictionary = item.raster
		var sprite_light: int = item.light
		var raster_origin: Vector2i = raster.origin
		var raster_size: Vector2i = raster.size
		var raster_values: PackedFloat32Array = raster.values
		var on_floor: bool = target.get("on_floor",false)
		var can_reveal: bool = target.get("reveal_behind_wall", false)
		var protect_foreground: bool = target.get("protect_mouth_foreground", false)
		if protect_foreground and foreground.is_empty(): foreground.resize(count)
		var upright: bool = target.get("upright", false)
		var lamp_post: bool = target.get("lamp_post", false)
		var mounted: bool = target.get("mounted_lamp", false)
		# A stationary post should not punch a stippled hole through solid rock.
		if lamp_post and oxide: can_reveal = false
		var mouth_sprite: bool = target.get("mouth_sprite",false)
		var lateral_mouth: bool = target.get("mouth_lateral_fit", false)
		var foot: Vector2 = target.get("flat",Vector2.ZERO)
		var projected_foot: Vector2 = helper.project(Vector3(foot.x,0.0,foot.y))
		var screen_foot: Vector2 = zero if on_floor else target.screen_foot
		var rect: Rect2 = target.screen_rect
		var grid_center := rect.get_center() * screen_to_grid
		var grid_radius := (rect.size * screen_to_grid * 0.5).max(Vector2.ONE)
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
		# Projection is separable. Compute each column once, including the
		# horizontal part of the rectangular feather masks.
		var lit: bool = not on_floor and not mouth_sprite and target.get("light_from_scene",false)
		var columns := PackedInt32Array()
		var soft_x := PackedByteArray()
		var protect_x := PackedByteArray()
		columns.resize(high.x)
		if lit: soft_x.resize(high.x)
		if protect_foreground: protect_x.resize(high.x)
		for x in range(low.x,high.x):
			var rx := roundi((projection_origin.x + float(x) * pixel_to_world.x) * 2.0) - raster_origin.x
			columns[x] = rx if rx >= 0 and rx < raster_size.x else -1
			if not lit and not protect_foreground: continue
			var edge := absf((x+0.5-grid_center.x)/grid_radius.x)
			if lit: soft_x[x] = roundi(255.0*(1.0-smoothstep(0.72,1.0,edge)))
			if protect_foreground: protect_x[x] = roundi(255.0*(1.0-smoothstep(0.88,1.12,edge)))
		for y in range(low.y,high.y):
			var projected_y: float = projection_origin.y+float(y)*pixel_to_world.y
			var height: float = (projected_foot.y-projected_y)/helper.COS_ELEVATION
			var raster_y := roundi(projected_y * 2.0) - raster_origin.y
			var raster_row := raster_y * raster_size.x
			var row_in_raster := raster_y >= 0 and raster_y < raster_size.y
			var row := (y-start)*dims.x
			# Floor decals only write depth. Skip the sprite and arch work entirely.
			if on_floor:
				if not row_in_raster: continue
				var threshold: float = projected_y*helper.COS_ELEVATION/helper.SIN_ELEVATION+0.35
				for x in range(low.x,high.x):
					var rx := columns[x]
					if rx >= 0 and raster_values[raster_row+rx] > threshold:
						pixels[(row+x)*4] = 255
				continue
			var depth: float = foot.y*helper.COS_ELEVATION+height*helper.SIN_ELEVATION
			if mouth_sprite:
				var row_bias: float = depth_bias + 15.0*crown_forward*smoothstep(2.0,18.0,height)
				var local := mouth_uv * Vector2(float(low.x) + 0.5, float(y) + 0.5)
				for x in range(low.x,high.x):
					var radius := local.length()
					local += mouth_step
					if radius >= 0.62: continue
					var rx := columns[x]
					var wall_depth: float = raster_values[raster_row+rx] if row_in_raster and rx >= 0 else -INF
					var index := (row+x)*4
					# The arch blends only depth and light. In clear air both
					# stay zero unless a previous sprite wrote to this texel.
					var separation := wall_depth - depth - row_bias
					if separation <= 0.35 and pixels[index] == 0 and pixels[index+1] == 0: continue
					var influence := 1.0 - smoothstep(0.35, 0.62, radius)
					var covered := smoothstep(0.35, 2.6, separation)
					if lateral_mouth:
						var rim := 1.0 - smoothstep(0.40, 0.59, radius)
						covered *= 1.0 - rim * 0.90
						influence = maxf(influence, rim)
					pixels[index] = roundi(lerpf(float(pixels[index]), covered * 255.0, influence))
					pixels[index + 1] = roundi(float(pixels[index + 1]) * (1.0 - influence))
				continue
			var edge_y := absf((y+0.5-grid_center.y)/grid_radius.y)
			var soft_y := roundi(255.0*(1.0-smoothstep(0.72,1.0,edge_y))) if lit else 0
			var protect_y := roundi(255.0*(1.0-smoothstep(0.88,1.12,edge_y))) if protect_foreground else 0
			# Narrow the override between the lantern head and the pedestal.
			var post_row := lamp_post and height > 2.5 and height < 8.0
			var visible_width := maxf(0.9*zoom*screen_to_grid.x,1.5) if post_row else grid_radius.x
			for x in range(low.x,high.x):
				var index := (row+x)*4
				if mounted:
					# Draw on the rock itself. Never cut a hole in the wall for a bracket.
					pixels[index] = 0
					pixels[index+2] = 255
					continue
				if lit:
					pixels[index+1] = maxi(pixels[index+1],mini(soft_x[x],soft_y))
					pixels[index+3] = maxi(pixels[index+3],sprite_light)
				else:
					pixels[index+2] = 255
				var raster_x := columns[x]
				var wall_depth: float = raster_values[raster_row+raster_x] if row_in_raster and raster_x >= 0 else -INF
				# The shared mask already contains floor decals. A visible upright
				# object above that floor must win its own depth test. Resolve this
				# before the mouth pass so the arch can still cover the object.
				if upright and height > 0.0 and pixels[index] > 0 and wall_depth <= depth + 0.35:
					var edge := maxf(edge_y, absf(x+0.5-grid_center.x)/visible_width)
					pixels[index] = roundi(pixels[index]*smoothstep(0.80,1.05,edge))
				if protect_foreground:
					var protection := mini(protect_x[x],protect_y)
					var mask_index := row+x
					if protection > 0 and foreground[mask_index] == 0: protected_pixels.append(mask_index)
					foreground[mask_index] = maxi(foreground[mask_index], protection)
				if wall_depth > depth + 0.35:
					pixels[index] = 255
					if can_reveal:
						var distance := ((Vector2(x, y) + Vector2(0.5, 0.5) - grid_center) / grid_radius).length()
						var reveal := roundi(255.0 * (1.0 - smoothstep(0.70, 1.20, distance)))
						var mask_index := row + x
						if reveal > 0 and cutaway[mask_index] == 0: affected.append(mask_index)
						cutaway[mask_index] = maxi(cutaway[mask_index], reveal)
	# Preserve some rock over the recovered sprites so the foreground remains legible.
	var has_cutaway := not affected.is_empty()
	if has_cutaway:
		for i in affected:
			var index := i * 4
			pixels[index] = mini(pixels[index], 255 - roundi(float(cutaway[i]) * 0.74))
	# Floor and mouth targets share the canvas mask. They must not punch a
	# horizontal hole through a foreground subject that is drawn after them.
	for i in protected_pixels:
		var index := i * 4
		pixels[index] = mini(pixels[index], 255 - roundi(float(foreground[i]) * 0.95))
	results[band].pixels = pixels
	results[band].cutaway = cutaway
	results[band].active = has_cutaway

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
			var shade: Color = game._oxide_floor_sample(wp, room)
			# Alpha stores wall contact, including cutouts at gallery thresholds.
			var contact := shade.a
			if biome in [4, 7]:
				var value := shade.get_luminance()
				shade = Color(value, value * 0.98, value * 1.035) if biome == 4 else Color(value * 0.96, value, value * 1.035)
			elif biome == 10:
				var value := shade.get_luminance()
				shade = Color(value * 1.02, value * 1.02, value * 0.96)
			elif biome != 1:
				var value := shade.get_luminance()
				shade = Color(value,value,value)
			shade.a = contact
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
		13,16,19,20:
			active_tint = Vector3.ONE
			distant_tint = Vector3.ONE * 0.84
	# Keep the entrance floor continuous as the explorer crosses the contour.
	# Blend by distance so that pausing or reversing follows the same curve.
	var approaches := {}
	if formations_active and occupied < 0:
		var player: Vector2 = game.unit_position
		for link in game.world.corridors:
			for end in ["a", "b"]:
				var mouth: Vector2 = link.exit_a if end == "a" else link.exit_b
				var distance := player.distance_to(mouth)
				if distance >= 34.0: continue
				var id: int = link[end]
				var influence := 1.0 - smoothstep(7.0, 34.0, distance)
				approaches[id] = maxf(approaches.get(id, 0.0), influence)
	for room_id in classic_floor_materials:
		var mat: ShaderMaterial = classic_floor_materials[room_id]
		var weight: float = 1.0 if int(room_id) == occupied else approaches.get(room_id, 0.0)
		var tint := distant_tint.lerp(active_tint, weight)
		if _floor_tints.get(room_id) == tint: continue
		_floor_tints[room_id] = tint
		mat.set_shader_parameter("room_tint", tint)

func _select_stone(biome: int) -> void:
	_stone_biome = biome
	wall_detail_texture = null
	_step_strata = null
	classic_floor_maps.clear()
	_strata = OXIDE_STRATA
	# Derive relief from the local painting once per stratum. It affects
	# shading and footprints only, so the geometry key stays independent.
	if biome != 1:
		var source := BIOME_ART.material_texture(biome,"paret",1)
		if source != null:
			var height := source.get_image()
			if height != null and (not height.is_compressed() or height.decompress() == OK):
				height.clear_mipmaps()
				height.convert(Image.FORMAT_L8)
				var bytes := height.get_data()
				height.set_data(height.get_width(),height.get_height(),false,Image.FORMAT_R8,bytes)
				_strata = ImageTexture.create_from_image(height)
	if track_batch != null:
		var ink := track_batch.mesh.surface_get_material(0) as ShaderMaterial
		ink.set_shader_parameter("strata_map",_strata)

func _wall_detail() -> Texture2D:
	# Còpia compartida amb nivells de detall. La textura del mode original
	# manté els seus paràmetres d'importació i de mostreig.
	if wall_detail_texture == null:
		var source := BIOME_ART.material_texture(_stone_biome,"paret",1)
		if source == null: return null
		var pixels := source.get_image()
		if pixels == null or pixels.is_empty(): return null
		if pixels.is_compressed() and pixels.decompress() != OK: return null
		if not pixels.has_mipmaps() and pixels.generate_mipmaps() != OK: return null
		wall_detail_texture = ImageTexture.create_from_image(pixels)
	return wall_detail_texture

# Read the inner shell's ground edges, including embedded blocks below y=0.
# This also works for existing mesh caches and never spans a raised doorway.
func _room_contact_mask(mesh: ArrayMesh, room_id: int) -> Dictionary:
	var surface := mesh.surface_find_by_name("room:%d:1" % room_id)
	if surface < 0: return {}
	var arrays := mesh.surface_get_arrays(surface)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var facets: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var sites := PackedVector3Array()
	var chips := PackedVector3Array()
	var center: Vector2 = _last_game.world.caves[room_id].position
	var spots := PackedVector4Array()
	for i in range(0,points.size(),3):
		var a := points[i]
		var b := points[i+1]
		var c := points[i+2]
		# Sample the interior wall above its skirt, avoiding the cutaway foreground.
		if a.y >= 8.0 and a.y <= 17.0 and a.z < center.y and chips.size() < 12:
			var foot := Vector2(a.x,a.z)
			var spaced := true
			for previous in chips:
				if foot.distance_squared_to(Vector2(previous.x,previous.z)) < 18.0*18.0:
					spaced = false
					break
			if spaced and _last_game._point_inside_cave_id(foot,room_id):
				chips.append(a)
		# The lower rim of a vault hanger has a distinct facet coordinate.
		# Read it from the actual mesh on both fresh and cached loads.
		if facets[i].y < 0.0 and facets[i].x == 1.0 and absf(facets[i+1].x-0.98) < 0.001 and a.y > 12.0:
			if sites.is_empty() or sites[-1].distance_squared_to(a) > 324.0:
				if _last_game._point_inside_cave_id(Vector2(a.x,a.z),room_id):
					sites.append(a)
		if a.y > 0.01:
			a = c
		elif b.y > 0.01:
			b = c
		if maxf(a.y,b.y) > 0.01: continue
		var span := a.distance_to(b)
		var count := maxi(1,ceili(span/1.1))
		var radius := 3.2 if a.y < -0.1 else 2.4
		for j in count:
			var p := a.lerp(b,(j+0.5)/count)
			spots.append(Vector4(p.x,p.z,radius,1.0))
	if spots.is_empty(): return {}
	var data := _bake_contacts(spots)
	var dims: Vector2i = data.size_px
	var mask := Image.create_from_data(dims.x,dims.y,false,Image.FORMAT_R8,data.pixels)
	return {"texture":ImageTexture.create_from_image(mask),"bounds":data.bounds,"sites":sites,"chips":chips}

# Use the visible sprite width, not the smaller navigation collider.
func _bind_rock_deposits(mat: ShaderMaterial, room_id: int) -> void:
	var feet := PackedVector4Array()
	for group in ["solid_room_rocks_v1","ambience_v1","obstacles"]:
		for item in _last_game.world.get(group,[]):
			var point: Vector2 = item.position
			if group == "obstacles":
				if not _last_game._point_inside_cave_id(point,room_id): continue
			elif int(item.cave_id) != room_id: continue
			var radius := float(item.get("visual_radius",item.get("radius",7.0)))
			var width := maxf(12.0,radius*1.75)
			if group == "ambience_v1":
				if not item.get("landmark",false) and int(item.get("kind",-1)) not in [0,1]: continue
				radius = 23.0
				width = (17.0 if int(item.get("kind",-1)) == 0 else 23.0)*float(item.get("rock_visual_scale_v1",1.0))
			if item.get("landmark",false): width = 46.0*float(item.get("rock_visual_scale_v1",1.0))
			var visible := float(item.get("rock_visible_width_v3",0.0))
			if visible > 0.0: width = visible
			if width < 12.0 or _last_game._access_overlaps_object(point,room_id,radius): continue
			feet.append(Vector4(point.x,point.y,width*0.5,smoothstep(8.0,20.0,width)))
	if feet.is_empty():
		mat.set_shader_parameter("deposit_count",0)
		return
	# Keep the largest formations in unusually crowded rooms.
	if feet.size() > 16:
		var ordered := Array(feet)
		ordered.sort_custom(func(a: Vector4,b: Vector4) -> bool: return a.z > b.z)
		feet = PackedVector4Array(ordered.slice(0,16))
	mat.set_shader_parameter("deposit_count",feet.size())
	feet.resize(16)
	mat.set_shader_parameter("deposit_feet",feet)

func _sync_render_sectors() -> void:
	# Keep the cached mesh intact for collision, wall indices and inspection.
	# Give the renderer tight bounds per room/gallery for camera and light culling.
	var source: ArrayMesh = mesh_node.mesh
	if formations_active and sector_nodes.is_empty():
		# Godot 4.8 serialized buffers preserve the original normals and UVs.
		# Fall back to the source if a future version changes that layout.
		var surfaces: Variant = source.get("_surfaces")
		if not surfaces is Array or surfaces.size() != source.get_surface_count(): return
		var first := 0
		while first < surfaces.size():
			var prefix := source.surface_get_name(first).rsplit(":",true,1)[0] + ":"
			var end := first+1
			while end < surfaces.size() and source.surface_get_name(end).begins_with(prefix):
				end += 1
			var part := ArrayMesh.new()
			part.set("_surfaces",surfaces.slice(first,end))
			if part.get_surface_count() != end-first:
				for previous in sector_nodes: previous.free()
				sector_nodes.clear()
				return
			var sector := MeshInstance3D.new()
			sector.mesh = part
			vp.add_child(sector)
			sector_nodes.append(sector)
			first = end
	if sector_nodes.is_empty(): return
	var index := 0
	for sector in sector_nodes:
		for local in sector.mesh.get_surface_count():
			sector.set_surface_override_material(local,mesh_node.get_surface_override_material(index))
			index += 1
	mesh_node.hide()

func _apply_materials(animated := false) -> void:
	if mesh_node.mesh == null or not is_instance_valid(_last_game): return
	fog_materials.clear()
	_base_uniforms.clear()
	_mineral_uniforms.clear()
	_beam_uniforms.clear()
	_lamp_mode = -1
	_mouth_strength = -1.0
	_closed_gallery_state.clear()
	_floor_trail_state.clear()
	_floor_tints.clear()
	_gallery_exposures.clear()
	_wall_passage_state.clear()
	_cutaway_binding = null
	_cutaway_initialized = false
	fog_applied_state.clear()
	gallery_fog_materials.clear()
	wall_fog_materials.clear()
	prop_clip_key = -1
	_clip_pixels.clear()
	gallery_shell_materials.clear()
	gallery_opening_radii.clear()
	gallery_floor_materials.clear()
	open_gallery_floors.clear()
	classic_floor_materials.clear()
	_prepare_trail_bends(_last_game)
	foreground_materials.clear()
	foreground_profiles.clear()
	var context: String = str(_last_game.world.get("seed",0))+":"+str(_last_game.current_level)+":"+str(hash(_last_game.world.caves))
	if context != classic_floor_context:
		classic_floor_maps.clear()
		classic_floor_context = context
	var material_pool: Dictionary = {}
	var contacts: Dictionary = mesh_node.mesh.get_meta("gallery_contacts",{})
	var biome: int = _last_game._biome_at_depth(_last_game.current_level)
	var cool := biome in [4, 7] and not diagnostic and not helmet_mode
	var gardens := biome == 10 and not diagnostic and not helmet_mode
	var core_stone := biome == 20 and not diagnostic and not helmet_mode
	var amber := biome == 19 and not diagnostic and not helmet_mode
	var organic := biome == 16 and not diagnostic and not helmet_mode
	var thermal := biome == 13 and not diagnostic and not helmet_mode
	var ice := biome == 7 and not diagnostic and not helmet_mode
	var slice_start := Time.get_ticks_msec()
	for i in range(mesh_node.mesh.get_surface_count()):
		if animated and Time.get_ticks_msec()-slice_start >= 7:
			await get_tree().process_frame
			slice_start = Time.get_ticks_msec()
		var parts: PackedStringArray = mesh_node.mesh.surface_get_name(i).split(":")
		if parts.size() != 3: continue
		var surface: int = int(parts[2])
		var tex: Texture2D = _surface_texture(_last_game,parts[0],int(parts[1]),surface)
		var classic: bool = surface == 0 and parts[0] == "room" and not helmet_mode and not diagnostic and BIOME_ART.PROFILES.has(biome)
		if classic and biome == 1: tex = _last_game._oxide41_pixel_floor(tex)
		var period: float = 1.0/0.035
		if surface == 0 and tex != null:
			var uv: Vector2 = _last_game._floor_material_uv(Vector2(1.0,0.0),tex)
			period = 1.0/maxf(0.00001,uv.x)
		var gallery: bool = parts[0] == "gallery"
		var gallery_shell: bool = gallery and surface != 0 and not helmet_mode
		var gallery_floor: bool = gallery and surface == 0 and not helmet_mode
		var profile: Geology = room_profiles.get(int(parts[1])) if not gallery and not diagnostic else null
		var key: Array = [tex,surface,period,diagnostic,helmet_mode,gallery,int(parts[1]) if classic or gallery_shell or gallery_floor or profile != null else -1]
		var mat: ShaderMaterial = material_pool.get(key) as ShaderMaterial
		if mat == null:
			mat = ShaderMaterial.new()
			mat.shader = CLASSIC_FLOOR_SHADER if classic else (wall_fog_shader if surface != 0 else FOG_SHADER)
			if formations_active and surface == 0 and not diagnostic:
				var ground: Texture2D = _last_game._get_cave_room_floor_texture(0)
				if biome == 1: ground = _last_game._oxide41_pixel_floor(ground)
				mat.set_shader_parameter("threshold_ground",ground)
				if classic:
					mat.set_shader_parameter("gallery_background",world_env.background_color)
					mat.set_shader_parameter("strata_map",_strata)
				mat.set_shader_parameter("threshold_scale",_last_game._floor_material_uv(Vector2.RIGHT,ground).x)
			if gallery and formations_active and not diagnostic:
				# Same geology on both sides, floor and crown, including cache hits.
				var index := int(parts[1])
				if gallery_floor and contacts.has(index):
					var data: Dictionary = contacts[index]
					var dims: Vector2i = data.size_px
					var mask := Image.create_from_data(dims.x,dims.y,false,Image.FORMAT_R8,data.pixels)
					mat.set_shader_parameter("talus_mask",ImageTexture.create_from_image(mask))
					mat.set_shader_parameter("talus_bounds",data.bounds)
				var link: Dictionary = _last_game.world.corridors[index]
				if gardens or cool or thermal or organic or amber or core_stone:
					# Keep the wall painting down at the banks and carry its detail
					# onto the floor. The arch above uses the native roof painting.
					var roof_seed := hash([_last_game.world.seed,_last_game.current_level,int(link.id),"roof"])
					var detail_tex := _cover_texture(_last_game,biome,roof_seed) if gallery_shell else room_wall_texture(_last_game,int(link.a))
					mat.set_shader_parameter("garden_layer",detail_tex)
				if gallery_shell:
					var beds := PackedVector4Array()
					var traits := PackedVector4Array()
					for end in ["a","b"]:
						var room_stone: Geology = room_profiles[link[end]]
						beds.append(Vector4(room_stone.dip.x,room_stone.dip.y,room_stone.spacing,room_stone.phase))
						traits.append(Vector4(room_stone.formation,room_stone.bedding,room_stone.fracture,0.0))
					mat.set_shader_parameter("mouth_beds",beds)
					mat.set_shader_parameter("mouth_traits",traits)
				var ends := PackedVector4Array()
				for end in ["a","b"]:
					var axis := Vector2(link["direction_"+end]).normalized()
					var seam := Vector2(link["exit_"+end])+axis*7.0
					ends.append(Vector4(seam.x,seam.y,axis.x,axis.y))
				mat.set_shader_parameter("threshold_ends",ends)
				var widths := Vector2(link.get("width_a",link.width),link.get("width_b",link.width))
				mat.set_shader_parameter("threshold_half_widths",widths*GALLERY_WIDTH_SCALE*0.5)
				var stone: Geology = tunnel_profiles[index]
				mat.set_shader_parameter("gallery_type",stone.formation)
				mat.set_shader_parameter("bedding",Vector4(stone.dip.x,stone.dip.y,stone.spacing,stone.phase))
				mat.set_shader_parameter("bed_contrast",stone.bedding)
				mat.set_shader_parameter("fracture",stone.fracture)
				mat.set_shader_parameter("strata_map",_strata)
				mat.set_shader_parameter("gallery_mist", true)
				mat.set_shader_parameter("gallery_background", world_env.background_color)
			if classic:
				var room_id: int = int(parts[1])
				var data: Dictionary = _classic_floor_map(_last_game,room_id)
				mat.set_shader_parameter("weather_map",data.texture)
				mat.set_shader_parameter("weather_origin",data.origin)
				mat.set_shader_parameter("weather_extent",data.extent)
				mat.set_shader_parameter("wall_contact", biome == 1 or formations_active)
				mat.set_shader_parameter("rock_apron", outcrops_active)
				if formations_active:
					_bind_rock_deposits(mat,room_id)
					if data.get("contact_mesh") != signature:
						data.contacts = _room_contact_mask(mesh_node.mesh,room_id)
						data.contact_mesh = signature
					if not data.contacts.is_empty():
						vault_dust_sites[room_id] = data.contacts.sites
						wall_chip_sites[room_id] = data.contacts.chips
						mat.set_shader_parameter("foot_mask",data.contacts.texture)
						mat.set_shader_parameter("foot_bounds",data.contacts.bounds)
				if foot_blocks_active:
					mat.set_shader_parameter("blend_foot",true)
					mat.set_shader_parameter("foot_texture",room_wall_texture(_last_game,room_id))
				if profile != null:
					mat.set_shader_parameter("sediment", profile.sediment)
					if formations_active:
						mat.set_shader_parameter("fault_plane",Vector4(profile.dip.normalized().x,profile.dip.normalized().y,profile.spacing,profile.phase))
						mat.set_shader_parameter("fault_strength",profile.fracture)
						mat.set_shader_parameter("trail_hub",_last_game.world.caves[room_id].position)
				mat.set_shader_parameter("preserve_floor_colour", biome != 1)
				mat.set_shader_parameter("vary_floor_pattern", biome in [1, 4, 10])
				classic_floor_materials[room_id] = mat
			var tint: Color = [Color("77b891"),Color("b67b50"),Color("628dc2"),Color("ad8acb")][surface] if diagnostic else Color.WHITE
			mat.set_shader_parameter("rock_texture",tex)
			if ice and not classic:
				mat.set_shader_parameter("glacial_ice",true)
			elif cool and biome == 4 and not classic:
				mat.set_shader_parameter("crystal_facets",true)
			elif core_stone:
				mat.set_shader_parameter("core_rock",true)
			elif amber:
				mat.set_shader_parameter("amber_rock",true)
			elif organic:
				mat.set_shader_parameter("organic_rock",true)
			elif thermal:
				mat.set_shader_parameter("thermal_rock",true)
			if gardens and (classic or surface != 0 or gallery_floor):
				mat.set_shader_parameter("garden_growth",true)
			mat.set_shader_parameter("use_texture",not diagnostic and tex != null)
			mat.set_shader_parameter("floor_surface",surface == 0)
			if foreground_enabled and outcrops_active and profile != null:
				var id := int(parts[1])
				if not foreground_profiles.has(id):
					var room: Dictionary = _last_game.world.caves[id]
					var depth := 1.0
					for vertex in room.contour: depth = maxf(depth,vertex.y)
					foreground_profiles[id] = Vector3(room.position.y,1.0/depth,0.0)
					foreground_materials[id] = []
				foreground_materials[id].append(mat)
			if surface != 0:
				mat.set_shader_parameter("oxide_wall_lighting", (biome == 1 or formations_active) and not diagnostic)
			mat.set_shader_parameter("cool_material", cool)
			if cool:
				mat.set_shader_parameter("cool_portal_colour", cool_portal_colour(biome))
			if surface != 0:
				mat.set_shader_parameter("object_cutaway_enabled",false)
			if not helmet_mode and not diagnostic and not gallery and surface == 1:
				mat.set_shader_parameter("wall_bounce",0.92)
			mat.set_shader_parameter("texture_scale",1.0/period)
			if not diagnostic and not helmet_mode and surface != 0 and (biome == 1 or geology_active):
				mat.set_shader_parameter("local_stone",biome != 1)
				if not gallery or blocks_active:
					mat.set_shader_parameter("strata_map", _strata)
					mat.set_shader_parameter("strata_strength", 0.72 if surface == 1 else 0.42)
					mat.set_shader_parameter("block_relief", blocks_active)
					mat.set_shader_parameter("outcrops", outcrops_active)
					mat.set_shader_parameter("faceted_wall", facets_active and not gallery and surface == 1)
					mat.set_shader_parameter("blend_foot",foot_blocks_active and not gallery and surface == 1)
					if outcrops_active and wall_detail_enabled:
						var detail := _wall_detail()
						if detail != null:
							mat.set_shader_parameter("wall_grain", detail)
							var pixel_wall := pixel_wall_enabled and foot_blocks_active and not gallery and surface in [1,2]
							mat.set_shader_parameter("pixel_wall",pixel_wall)
							mat.set_shader_parameter("painted_faces",pixel_wall and painted_faces_enabled)
							mat.set_shader_parameter("ledge_detail",pixel_wall and surface == 1 and ledges_active and ledge_detail_enabled)
							mat.set_shader_parameter("unified_rock",pixel_wall and ledges_active and unified_rock_enabled)
							mat.set_shader_parameter("crown_detail",pixel_wall and surface == 1 and crown_active)
							mat.set_shader_parameter("vault_finish",pixel_wall and surface == 1 and crown_active and vault_finish_enabled)
							if pixel_wall and surface == 1 and formations_active and vault_finish_enabled:
								# Share the room's existing orthographic depth samples. Upload once,
								# without changing the persistent mesh or visibility cache.
								var depth := _prop_wall_index(int(parts[1]))
								var dims: Vector2i = depth.size
								if not depth.has("vault_texture"):
									var values: PackedFloat32Array = depth.values
									var image := Image.create_from_data(dims.x,dims.y,false,Image.FORMAT_RF,values.to_byte_array())
									depth.vault_texture = ImageTexture.create_from_image(image)
								mat.set_shader_parameter("vault_depth",depth.vault_texture)
								mat.set_shader_parameter("vault_hub",_last_game.world.caves[int(parts[1])].position)
								mat.set_shader_parameter("vault_bounds",Vector4(depth.origin.x,depth.origin.y,dims.x,dims.y))
							mat.set_shader_parameter("formation",profile.formation if formations_active and pixel_wall and profile != null else 0)
							if formations_active and gallery:
								mat.set_shader_parameter("pixel_wall",true)
								mat.set_shader_parameter("unified_rock",true)
								mat.set_shader_parameter("oxide_gallery",true)
							mat.set_shader_parameter("grain_strength", 0.78 if gallery else 1.0)
							if chipped_edges_enabled:
								var origin := int(hash([_last_game.world.seed,_last_game.current_level,"joints"]))
								mat.set_shader_parameter("joint_offset",Vector3(origin & 255,(origin >> 8) & 255,(origin >> 16) & 255))
								mat.set_shader_parameter("edge_strength",0.65 if gallery else (1.0 if surface == 1 else 0.78))
					if profile != null:
						mat.set_shader_parameter("bedding", Vector4(profile.dip.x, profile.dip.y, profile.spacing, profile.phase))
						mat.set_shader_parameter("bed_contrast", profile.bedding)
						mat.set_shader_parameter("fracture", profile.fracture)
				mat.set_shader_parameter("texture_scale",0.0115)
				mat.set_shader_parameter("rock_detail",0.16)
				if biome == 1:
					mat.set_shader_parameter("stone_grade",0.28)
					tint = Color(1.07,0.82,0.73)
			elif cool and surface != 0:
				mat.set_shader_parameter("texture_scale", 0.0105 if biome == 4 else 0.012)
				if biome == 4:
					mat.set_shader_parameter("rock_detail",0.20)
				tint = Color(0.96, 0.94, 1.05) if biome == 4 else Color(0.88, 0.98, 1.08)
			mat.set_shader_parameter("tint",tint)
			mat.set_shader_parameter("glow",Vector3.ZERO)
			material_pool[key] = mat
			fog_materials.append(mat)
			if gallery: gallery_fog_materials.append(mat)
			if gallery_floor: gallery_floor_materials[int(parts[1])] = mat
			if surface != 0:
				wall_fog_materials.append(mat)
				if formations_active and not helmet_mode and not diagnostic and not gallery and profile != null:
					var throats := PackedVector4Array()
					for opening in room_mouths(_last_game,int(parts[1])):
						var axis: Vector2 = opening.direction.normalized()
						if absf(axis.x)<0.72: continue
						var at: Vector2 = opening.position
						var center: Vector2 = _last_game.world.caves[int(parts[1])].position
						# Let the inner end follow the room instead of extending
						# a straight notch along a tangent into another wall.
						var approach := (at-center).limit_length(82.0)
						if approach.length_squared()<1.0: continue
						throats.append(Vector4(at.x,at.y,approach.x,approach.y))
						if throats.size()==12: break
					if not throats.is_empty():
						mat.set_shader_parameter("throat_count",throats.size())
						throats.resize(12)
						mat.set_shader_parameter("side_throats",throats)
				mat.set_shader_parameter("explorer_cutaway",formations_active and not gallery_floor)
			if gallery_shell:
				var corridor_index: int = int(parts[1])
				if not gallery_shell_materials.has(corridor_index):
					gallery_shell_materials[corridor_index] = []
				gallery_shell_materials[corridor_index].append(mat)
		mesh_node.set_surface_override_material(i,mat)
	_sync_render_sectors()

func _entrance_exposure(game: Node, corridor_id: int) -> float:
	if fog_test_off or game.dev_mode or diagnostic or open_gallery_floors.has(corridor_id): return 1.0
	return smoothstep(0.0,23.0,gallery_opening_radii.get(corridor_id,0.0))

func _sync_gallery_cutaway(game: Node) -> void:
	gallery_opening_radii.clear()
	if gallery_shell_materials.is_empty(): return
	var local_spill: bool = not diagnostic and not helmet_mode and game._biome_at_depth(game.current_level) in [4,7,10,13,16,19,20]
	var player: Vector2 = game.unit_position
	var room_id: int = -1 if diagnostic else game._cave_at_position(player)
	var outside_room: bool = not diagnostic and room_id < 0
	var open_floors: Dictionary = {}
	var passage := Vector3.ZERO
	var front_lip := false
	var lane := Vector4.ZERO
	var ends := Vector4.ZERO
	var nearest := INF
	var show_all: bool = fog_test_off or game.dev_mode or diagnostic
	for index in gallery_shell_materials:
		var corridor: Dictionary = game.world.corridors[index]
		var in_tunnel: bool = outside_room and game._point_inside_corridor(player,corridor)
		var explored: bool = in_tunnel or game.completed_gallery_traces.has(corridor.id) or game.walked_gallery_spans.has(corridor.id)
		if explored: open_floors[corridor.id] = true
		var radius := 34.0 if in_tunnel else 0.0
		if formations_active and not diagnostic and not helmet_mode:
			# Keep the approach visible at melee range, but only inside the
			# occupied tunnel. Radar contacts alone never open a distant roof.
			if in_tunnel:
				for enemy: Dictionary in game.world.get("predators_v1",{}).values():
					if not game.defence_system.travels_through(enemy,corridor): continue
					var gap := player.distance_to(enemy.position)
					if gap > 54.0 or not game._is_revealed(enemy.position): continue
					if not game._segment_is_walkable(player,enemy.position,true): continue
					radius = maxf(radius,lerpf(66.0,34.0,smoothstep(38.0,54.0,gap)))
			# The visible entrance stub can open before the first recorded step.
			# Only actual exploration adds the route to open_floors.
			if room_id >= 0 and (room_id == corridor.a or room_id == corridor.b):
				var mouth: Vector2 = corridor.exit_a if room_id == corridor.a else corridor.exit_b
				if show_all or explored or game._room_3d_mouth_visible(room_id, mouth):
					# A foreground roof projects into the room before the boots
					# reach the threshold. Give it time to uncover the approach.
					var overhang := 17.0 * smoothstep(0.0, 16.0, mouth.y - player.y)
					radius = 34.0 * (1.0 - smoothstep(7.0 + overhang * 0.6, 27.0 + overhang, player.distance_to(mouth)))
			if radius > 0.0:
				gallery_opening_radii[corridor.id] = radius
				# Follow the open path through the bend, independently of fixtures.
				var path: PackedVector2Array = corridor.points
				var hit: Dictionary = game._project_to_polyline(player,path)
				if hit.distance < nearest and hit.distance < radius:
					nearest = hit.distance
					var along := path[hit.segment].distance_to(hit.point)
					for i in range(hit.segment):
						along += path[i].distance_to(path[i+1])
					var start: Vector2 = game._v56_sample_polyline(path,along-radius).point
					var finish: Vector2 = game._v56_sample_polyline(path,along+radius).point
					ends = Vector4(start.x,start.y,finish.x,finish.y)
					lane = Vector4(hit.point.x,hit.point.y,radius,clampf(corridor.width*GALLERY_WIDTH_SCALE*0.5,5.0,10.0))
				for mouth: Vector2 in [corridor.exit_a,corridor.exit_b]:
					var weight := 1.0-smoothstep(12.0,27.0,player.distance_to(mouth))
					if weight > passage.z:
						passage = Vector3(mouth.x,mouth.y,weight)
						var axis: Vector2 = corridor.direction_a if mouth == corridor.exit_a else corridor.direction_b
						front_lip = local_spill and axis.y > 0.0
		# With zero radius the shader ignores the player's coordinates.
		# Always send the first closed frame to clear the previous opening.
		if formations_active and not helmet_mode and radius == 0.0:
			var hidden := not (show_all or explored)
			if _closed_gallery_state.get(index) == hidden: continue
			_closed_gallery_state[index] = hidden
		else:
			_closed_gallery_state.erase(index)
		var fixture := Vector4.ZERO
		if gallery_floor_materials.has(index):
			var floor_mat: ShaderMaterial = gallery_floor_materials[index]
			floor_mat.set_shader_parameter("gallery_floor_hidden", not (show_all or explored or radius > 0.0))
			if formations_active:
				# The strip axis carries the opening radius. A zero axis clears
				# the contact shadow when the roof closes or the lamp is absent.
				var first := Vector2(1e5,1e5)
				var second := first
				if radius > 0.0 and not diagnostic:
					var closest := radius*0.88+10.0
					for site in game._gallery_light_sites(corridor):
						var distance := player.distance_to(site.position)
						if distance >= (110.0 if local_spill else closest) or not game._gallery_lamp_installed(corridor,site.index): continue
						# Keep the indirect light anchored to installed lamps on either
						# side of the bend, including those outside the roof opening.
						if local_spill and distance < player.distance_to(second):
							second = site.position
							if distance < player.distance_to(first):
								second = first
								first = site.position
						if distance >= closest: continue
						closest = distance
						fixture = Vector4(site.position.x,site.position.y,site.direction.x*radius,site.direction.y*radius)
				if local_spill:
					floor_mat.set_shader_parameter("nearby_strips",Vector4(first.x,first.y,second.x,second.y))
				floor_mat.set_shader_parameter("floor_strip",fixture)
		var cutaway := Vector3(player.x,player.y,radius)
		for mat in gallery_shell_materials[index]:
			mat.set_shader_parameter("tunnel_cutaway",cutaway)
			if formations_active:
				mat.set_shader_parameter("floor_strip",fixture)
	open_gallery_floors = open_floors
	if formations_active:
		for index in gallery_floor_materials:
			var id: int = game.world.corridors[index].id
			var exposure := _entrance_exposure(game,id)
			if _gallery_exposures.get(index) == exposure: continue
			_gallery_exposures[index] = exposure
			gallery_floor_materials[index].set_shader_parameter("entrance_exposure",exposure)
		var wall_state := [passage,lane,ends,front_lip]
		if _wall_passage_state == wall_state: return
		_wall_passage_state = wall_state
		for mat in wall_fog_materials:
			mat.set_shader_parameter("passage",passage)
			if local_spill: mat.set_shader_parameter("front_lip_clearance",front_lip)
			mat.set_shader_parameter("gallery_lane",lane)
			mat.set_shader_parameter("lane_ends",ends)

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
		# Walking along an already revealed passage changes the gallery trace
		# independently of the room mask.
		var rooms_key := hash([signature,helmet_mode,dims,cell,revealed,game.explored_caves.keys()])
		var key: int = hash([rooms_key,game.completed_gallery_traces,game.walked_gallery_spans,game.current_cave_id,game.selected_cave,open_gallery_floors])
		if not fog_valid or rooms_key != room_fog_key:
			var pixels := PackedByteArray()
			pixels.resize(dims.x*dims.y)
			# One-cell margin prevents the grid edge cutting a revealed gallery.
			# The discovery grid stores 0/1. Widen contiguous runs once, rather
			# than visiting the same nine neighbours for each known cell.
			var first := revealed.find(1)
			while first >= 0:
				var y := floori(float(first)/dims.x)
				var row := y*dims.x
				var end := revealed.find(0,first)
				if end < 0 or end > row+dims.x: end = row+dims.x
				var left := maxi(0,first-row-1)
				var right := mini(dims.x,end-row+1)
				for yy in range(maxi(0,y-1),mini(dims.y,y+2)):
					var offset := yy*dims.x
					for i in range(offset+left,offset+right): pixels[i] = 255
				first = revealed.find(1,end) if end < revealed.size() else -1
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
			room_fog_key = rooms_key
		if not fog_valid or key != fog_key:
			if not helmet_mode:
				gallery_fog_texture = _build_gallery_fog(game,dims,cell)
			fog_size = dims
			fog_cell = cell
			fog_key = key
			fog_valid = true
	# ImageTexture.update retains the GPU texture. Rebind only on a change
	# of texture, extent or mode, not on every new step in the same tunnel.
	var applied_state: Array = [enabled and fog_valid, fog_texture, gallery_fog_texture, fog_size, fog_cell, helmet_mode]
	if applied_state == fog_applied_state: return
	fog_applied_state = applied_state
	if formations_active and enabled and fog_valid:
		for floor_mat in classic_floor_materials.values():
			floor_mat.set_shader_parameter("threshold_fog",gallery_fog_texture)
	for mat in fog_materials:
		mat.set_shader_parameter("fog_enabled",enabled and fog_valid)
		if fog_valid:
			var mask: ImageTexture = gallery_fog_texture if not helmet_mode and gallery_fog_materials.has(mat) else fog_texture
			mat.set_shader_parameter("fog_mask",mask)
			mat.set_shader_parameter("fog_extent",Vector2(fog_size)*fog_cell)

func _gallery_preview_spans(game: Node, corridor: Dictionary) -> Array[PackedVector2Array]:
	if open_gallery_floors.has(corridor.id):
		return game._oxide58_gallery_spans(corridor)
	# Use the same revealed route on either side of the threshold. Only the
	# discovery mask and the known entrance collars can contribute here.
	if formations_active and (game._is_revealed(corridor.exit_a) or game._is_revealed(corridor.exit_b)):
		var known: Array[PackedVector2Array] = game._oxide58_gallery_spans(corridor)
		if not known.is_empty(): return known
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
	# R retains the exact discovery mask. G only shades the last visible
	# stretch in Oxidized Caves, independently of the edge discard.
	var channels := 2 if formations_active else 1
	# Compose the active tunnel last. Both channels use max, so overlaps are
	# order independent. Never accumulate old explored spans into a new mask.
	var routes := {}
	var stable: Array[Dictionary] = []
	var active: Dictionary = {}
	var keys := {}
	for corridor in game.world.corridors:
		var spans := _gallery_preview_spans(game,corridor)
		routes[corridor.id] = spans
		if formations_active:
			var route_key := hash([spans,game.completed_gallery_traces.has(corridor.id)])
			keys[corridor.id] = route_key
			if gallery_span_keys.has(corridor.id) and route_key != gallery_span_keys[corridor.id]:
				changing_gallery = corridor.id
	# A discovery cell or a new walking sample can leave the clipped spans
	# unchanged. Avoid both the raster pass and a redundant GPU upload.
	var image_key := [signature,dims,cell,keys]
	if formations_active and gallery_image_key == image_key and gallery_fog_texture != null:
		return gallery_fog_texture
	gallery_span_keys = keys
	gallery_image_key = []
	for corridor in game.world.corridors:
		if formations_active and corridor.id == changing_gallery:
			active = corridor
		else:
			stable.append(corridor)
	if not active.is_empty():
		keys = keys.duplicate()
		keys.erase(changing_gallery)
		var background_key := [signature,dims,cell,changing_gallery,keys]
		if background_key != gallery_background_key:
			gallery_background.resize(dims.x*dims.y*channels)
			gallery_background.fill(0)
			_raster_gallery_fog(game,dims,cell,channels,gallery_background,stable,routes)
			gallery_background_key = background_key
		pixels = gallery_background.duplicate()
		_raster_gallery_fog(game,dims,cell,channels,pixels,[active],routes)
	else:
		pixels.resize(dims.x*dims.y*channels)
		_raster_gallery_fog(game,dims,cell,channels,pixels,stable,routes)
	var format := Image.FORMAT_RG8 if formations_active else Image.FORMAT_R8
	var image := Image.create_from_data(dims.x,dims.y,false,format,pixels)
	if gallery_fog_texture != null and Vector2i(gallery_fog_texture.get_size()) == dims and gallery_fog_texture.get_format() == format:
		gallery_fog_texture.update(image)
		if formations_active: gallery_image_key = image_key
		return gallery_fog_texture
	return ImageTexture.create_from_image(image)

func _raster_gallery_fog(game: Node, dims: Vector2i, cell: float, channels: int, pixels: PackedByteArray, corridors: Array[Dictionary], routes: Dictionary) -> void:
	for corridor in corridors:
		var width: float = maxf(float(corridor.get("width_a",corridor.width)),float(corridor.get("width_b",corridor.width)))
		var half_width: float = width*GALLERY_WIDTH_SCALE*0.5 + cell
		for span: PackedVector2Array in routes[corridor.id]:
			if span.size() < 2: continue
			# Fade only the unexplored ends, measured along the entire curved
			# span. Never extend the mask beyond the existing discovery bounds.
			var fade: bool = formations_active and not game.completed_gallery_traces.has(corridor.id)
			var fade_start := fade and minf(span[0].distance_to(corridor.exit_a), span[0].distance_to(corridor.exit_b)) > cell
			var fade_end := fade and minf(span[-1].distance_to(corridor.exit_a), span[-1].distance_to(corridor.exit_b)) > cell
			var span_length := 0.0
			if fade_start or fade_end:
				for k in range(1,span.size()):
					span_length += span[k-1].distance_to(span[k])
			var falloff := minf(22.0, span_length * 0.55)
			var depth_range := minf(48.0, span_length * (0.48 if fade_start and fade_end else 0.86))
			var travelled := 0.0
			for i in range(1,span.size()):
				var a: Vector2 = span[i-1]
				var b: Vector2 = span[i]
				var axis: Vector2 = (b-a).normalized()
				if axis.is_zero_approx(): continue
				var length: float = a.distance_to(b)
				var bounds: Rect2 = Rect2(a,Vector2.ZERO).expand(b).grow(half_width)
				for y in range(maxi(0,floori(bounds.position.y/cell)),mini(dims.y,ceili(bounds.end.y/cell))):
					var row := y*dims.x
					for x in range(maxi(0,floori(bounds.position.x/cell)),mini(dims.x,ceili(bounds.end.x/cell))):
						var index := (row+x)*channels
						# Both channels compose by maximum. A fully visible cell
						# cannot be changed by an overlapping bend or threshold.
						if pixels[index] == 255 and (channels == 1 or pixels[index+1] == 255): continue
						var delta := (Vector2(x,y)+Vector2(0.5,0.5))*cell-a
						var along: float = delta.dot(axis)
						var lateral := absf(delta.cross(axis))
						if along >= -cell and along <= length+cell and lateral <= half_width:
							var intensity := 255
							var depth := 255
							if falloff > 0.0:
								var at := travelled + along
								var remaining := minf(at if fade_start else INF, span_length-at if fade_end else INF)
								# The centre of the passage stays visible farther than
								# the flanks. Keep the mouth end of short stubs intact.
								var flank := lateral / half_width
								depth = roundi(255.0 * clampf(remaining / depth_range, 0.0, 1.0))
								remaining -= flank * flank * falloff * 0.85 * (1.0 - smoothstep(0.0, falloff, remaining))
								# The fog shader maps mask values 0.5..0.95 to visible light.
								intensity = roundi(128.0 + 127.0 * clampf(remaining / falloff, 0.0, 1.0))
							pixels[index] = maxi(pixels[index], intensity)
							if formations_active:
								pixels[index+1] = maxi(pixels[index+1], depth)
				travelled += length

func tri(s: int,a: Vector3,b: Vector3,c: Vector3,n: Vector3) -> void:
	var normal := (c-a).cross(b-a)
	if normal.length_squared()<0.00001: return
	surface_vertex_counts[s] += 3
	var vertices: Array[Vector3] = [a,b,c]
	if normal.dot(n)<0:
		vertices = [a,c,b]
		normal = -normal
	for p in vertices:
		if blocks_active and s != 0:
			tools[s].set_uv2(block_weights.get(p, Vector2.ZERO))
		elif s == 0 and not gallery_banks.is_empty():
			tools[s].set_uv2(gallery_banks.get(p, Vector2.ZERO))
		tools[s].set_normal(normal.normalized())
		if facets_active and (s == 1 or (s == 2 and not gallery_banks.is_empty() and facet_uv.has(p))):
			tools[s].set_uv(facet_uv.get(p,Vector2.ZERO))
		else:
			tools[s].set_uv(Vector2(p.x+p.z*0.37,p.y+p.z*0.73)*0.035 if s!=0 else Vector2(p.x,p.z)*0.035)
		tools[s].add_vertex(p)
func quad(s:int,a:Vector3,b:Vector3,c:Vector3,d:Vector3,n:Vector3)->void:
	tri(s,a,b,c,n)
	tri(s,a,c,d,n)
func v(p:Vector2,h:float=0.0)->Vector3:
	return Vector3(p.x,h,p.y)
func build(world: Dictionary) -> void:
	mesh_node.mesh = _generate_mesh(world)

func _needs_gallery_batches(world: Dictionary) -> bool:
	return 4*world.caves.size()+3*world.corridors.size() > RenderingServer.MAX_MESH_SURFACES

func _generate_mesh(world: Dictionary) -> ArrayMesh:
	vault_blocks = 0
	rock_noise.seed = int(hash(world.get("seed",0)) & 0x7fffffff)
	if blocks_active:
		block_noise.seed = rock_noise.seed
		block_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
		block_noise.fractal_type = FastNoiseLite.FRACTAL_NONE
		block_noise.cellular_distance_function = FastNoiseLite.DISTANCE_EUCLIDEAN
		block_noise.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
		block_noise.frequency = 0.031 if outcrops_active else 0.043
	if facets_active:
		# Mateixes cel·les per al pla de cada bloc i la distància a la junta.
		for noise in [joint_noise,facet_noise]:
			noise.seed = rock_noise.seed
			noise.noise_type = FastNoiseLite.TYPE_CELLULAR
			noise.fractal_type = FastNoiseLite.FRACTAL_NONE
			noise.cellular_distance_function = FastNoiseLite.DISTANCE_EUCLIDEAN_SQUARED
			noise.frequency = 0.035
		joint_noise.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
		facet_noise.cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE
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
	var placements := {}
	for room in world.caves:
		_begin_surface_group()
		var stones := PackedVector4Array()
		room_mesh(room,stones)
		if painted_scree_active: placements[int(room.id)] = stones
		_commit_surface_group(mesh,"room",int(room.id))
	if painted_scree_active: mesh.set_meta("room_scree",placements)
	var contacts := {}
	# Visor walls and roofs have no per-passage uniforms. Keep each floor
	# separate and share only equal variants, as selected in _surface_texture.
	var batch_shells := helmet_mode and _needs_gallery_batches(world)
	var batches := {}
	for corridor_index in range(world.corridors.size()):
		_begin_surface_group()
		if batch_shells:
			var link: Dictionary = world.corridors[corridor_index]
			for s in [2,3]:
				var seed_data := [world.seed,geometry_mode_key[1],int(link.a),"wall"] if s == 2 else [world.seed,geometry_mode_key[1],int(link.id),"roof"]
				var key := Vector2i(s,posmod(hash(seed_data),3))
				if not batches.has(key):
					batches[key] = {"tool":tools[s],"id":corridor_index,"vertices":0}
				tools[s] = batches[key].tool
		gallery_contacts.clear()
		gallery_mesh(world.corridors[corridor_index],corridor_index)
		if batch_shells:
			for key in batches:
				if batches[key].tool == tools[key.x]:
					batches[key].vertices += surface_vertex_counts[key.x]
					surface_vertex_counts[key.x] = 0
		if not gallery_contacts.is_empty():
			contacts[corridor_index] = _bake_contacts(gallery_contacts)
		_commit_surface_group(mesh,"gallery",corridor_index)
	for key in batches:
		if batches[key].vertices > 0:
			batches[key].tool.commit(mesh)
			mesh.surface_set_name(mesh.get_surface_count()-1,"gallery:%d:%d" % [batches[key].id,key.x])
	if formations_active: mesh.set_meta("gallery_contacts",contacts)
	return mesh

# Local to this passage so adjacent tunnels never cast shadows through rock.
func _bake_contacts(spots: PackedVector4Array) -> Dictionary:
	var area := Rect2(Vector2(spots[0].x,spots[0].y),Vector2.ZERO)
	for spot in spots:
		area = area.expand(Vector2(spot.x,spot.y))
	area = area.grow(12.0)
	var scale := minf(1.5,768.0/maxf(area.size.x,area.size.y))
	var dims := Vector2i((area.size*scale).ceil())
	var pixels := PackedByteArray()
	pixels.resize(dims.x*dims.y)
	for spot in spots:
		var center := (Vector2(spot.x,spot.y)-area.position)*scale-Vector2(0.5,0.5)
		var reach := maxf(1.4,spot.z*scale)
		var lo := Vector2i((center-Vector2.ONE*reach).floor()).max(Vector2i.ZERO)
		var hi := Vector2i((center+Vector2.ONE*reach).ceil()).min(dims-Vector2i.ONE)
		for y in range(lo.y,hi.y+1):
			for x in range(lo.x,hi.x+1):
				var d := center.distance_squared_to(Vector2(x,y))/(reach*reach)
				var index := y*dims.x+x
				pixels[index] = maxi(pixels[index],roundi(255.0*spot.w*(1.0-smoothstep(0.06,1.0,d))))
	return {"size_px":dims,"bounds":Vector4(area.position.x,area.position.y,dims.x/scale,dims.y/scale),"pixels":pixels}

func _begin_surface_group() -> void:
	tools.clear()
	surface_vertex_counts = [0,0,0,0]
	for i in range(4):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		tools.append(st)

func _commit_surface_group(mesh: ArrayMesh,kind: String,id: int) -> void:
	block_weights.clear()
	gallery_banks.clear()
	facet_uv.clear()
	for i in range(4):
		if surface_vertex_counts[i] == 0: continue
		if not helmet_mode and kind == "room" and i in [1,2]:
			tools[i].generate_normals()
		tools[i].commit(mesh)
		mesh.surface_set_name(mesh.get_surface_count()-1,"%s:%d:%d" % [kind,id,i])
	_mesh_lock.lock()
	_mesh_groups += 1
	_mesh_lock.unlock()

func room_mesh(room: Dictionary, stones: PackedVector4Array) -> void:
	var center: Vector2 = room.position
	var profile: Geology = room_profiles.get(int(room.id))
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
		var lip := 1.0
		var debris := 0.0
		if profile != null:
			# Keep the front cut and the entire protected socket profile fixed.
			var rear := protection * (1.0 - front)
			var block := rock_noise.get_noise_2d(p.x * 1.35, p.y * 1.35)
			var ledge := smoothstep(-0.25, 0.22, block)
			var relief := lerpf(block, ledge - 0.5, profile.fracture)
			top *= 1.0 + rear * (profile.vault - 1.0 + relief * 0.22)
			lip = clampf(profile.vault + relief * 0.58, 0.63, 1.36)
			debris = clampf(profile.sediment + profile.fracture * ledge, 0.0, 1.0)
		if not helmet_mode:
			# Raise the room wall around the full arch, including its shoulders.
			# Only the crown moves: the gallery still shares the same lower ring.
			top = lerpf(top,maxf(top,shoulder_height),shoulder_weight)
			top = lerpf(top,minf(top,maxf(sill+3.0,base_wall*0.30)),mouth_cutaway*0.86)
		if portal: top=maxf(top,sill+2.0)
		var local_thickness: float = clampf(room_thickness*(1.0+ridge*0.55),6.0,23.0)
		if not portal:
			outer = inner+n*lerpf(7.0,local_thickness,protection)
		sections.append({"i":inner,"o":outer,"s":sill,"t":top,"p":portal,"key":portal_key,"n":n,"protect":protection,"vault":clampf(float(room.radius)*0.08,3.0,9.0)*(1.0-front)*lip,"lip":lip,"debris":debris})
		if blocks_active:
			sections.back()["jamb"] = shoulder_weight * (1.0 - mouth_cutaway)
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
			inner_wall[vertex] = _rock_vertex(sections[i],fraction,false,profile)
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
			_room_wall_foot(a,b,inner_points,stones)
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

	if foot_blocks_active:
		_embed_foot_blocks(sections,inner_points)
	if ledges_active:
		_wall_ledges(sections,inner_wall,profile)
	if crown_active:
		_crown_ledges(sections,inner_wall,profile)
	if formations_active:
		_vault_hangers(sections,inner_wall,profile,clampf(float(room.radius)*0.18,7.0,20.0))

# Grow fractured stone from the underside of the rear visor. The anchor
# is an actual vertex halfway along its underside, not a room-height estimate.
func _vault_hangers(sections: Array[Dictionary], wall: PackedVector3Array, profile: Geology, depth: float) -> void:
	var rng := RandomNumberGenerator.new()
	var previous := Vector2.INF
	var spacing := 0.0
	var beds := profile.formation == Geology.Formation.BEDS
	var fractured := profile.formation == Geology.Formation.FRACTURED
	tools[1].set_smooth_group(-1)
	for i in sections.size():
		var a := sections[i]
		if a.p or a.protect < 0.90 or a.n.y > -0.57 or a.t < 22.0: continue
		var p := Vector2(a.i)
		rng.seed = hash([rock_noise.seed,p,"vault"])
		var width := rng.randf_range(4.0,7.5)*(1.36 if beds else (0.74 if fractured else 1.0))
		if previous.distance_to(p) < spacing+width*0.72: continue
		var cap := wall[i*(WALL_BANDS+1)+WALL_BANDS]
		var anchor := _visor_point(a,cap,depth,0.5,true)
		var inward := v(-Vector2(a.n))
		var axis := Vector3.UP.cross(inward)
		var reach := depth*float(a.lip)*0.43
		var half := _visor_point(a,cap,depth,0.5,false).y-anchor.y
		# Reserve a clear projected band above the walkable edge, even
		# for a tilted slab whose lowest corner is closest to the camera.
		var forward := anchor.z-p.y+reach*1.35+absf(axis.z)*width*1.35
		var budget := anchor.y-(10.0+forward*0.57)/0.8216446921
		var drop := minf(budget,rng.randf_range(0.23,0.44)*anchor.y*(0.62 if beds else (1.24 if fractured else 1.0)))
		if drop < 3.2: continue
		var taper := rng.randf_range(0.20,0.42) if fractured else rng.randf_range(0.53,0.81)
		var lean := rng.randf_range(-0.31,0.31)
		var top := anchor+Vector3.UP*half*0.48
		var tip := anchor+Vector3.DOWN*drop+axis*width*lean+inward*reach*0.55
		var shade := -rng.randf_range(0.88,1.14)
		var rings: Array[PackedVector3Array] = []
		for band in 3:
			var ring := PackedVector3Array()
			# Flare out from a recessed root to expose a sloping upper
			# facet. Put the existing rock bevel on this shoulder.
			var t: float = [0.0,0.56,0.88][band]
			var size: float = [0.70,1.02,taper][band]
			for corner in 6:
				var angle := TAU*corner/6.0+rng.randf_range(-0.13,0.13)
				var radial := axis*width*cos(angle)+inward*reach*sin(angle)
				var point := top.lerp(tip,t)+radial*size*rng.randf_range(0.78,1.08)
				point.y += rng.randf_range(-0.10,0.10)*drop
				ring.append(point)
				facet_uv[point] = Vector2([0.24,0.87,0.98][band],shade)
			rings.append(ring)
		facet_uv[top] = Vector2(0,shade)
		facet_uv[tip] = Vector2(1,shade)
		for j in 6:
			var k := (j+1)%6
			var side := (rings[0][j]+rings[0][k])*0.5-top
			tri(1,top,rings[0][j],rings[0][k],Vector3.UP)
			for band in 2:
				quad(1,rings[band][j],rings[band][k],rings[band+1][k],rings[band+1][j],side)
			tri(1,tip,rings[2][k],rings[2][j],Vector3.DOWN)
		previous = p
		spacing = width*rng.randf_range(0.75,1.65)
		vault_blocks += 1
	tools[1].set_smooth_group(0)

# Fill the bare strip above rear sockets, never the arch itself. Sample the
# highest sill over the piece's width, including oblique and adjacent mouths.
func _crown_ledges(sections: Array[Dictionary], wall: PackedVector3Array, profile: Geology) -> void:
	var count := sections.size()
	var rng := RandomNumberGenerator.new()
	tools[1].set_smooth_group(-1)
	for upper in [true,false]:
		var remaining := 0.0
		for i in range(count):
			var a := sections[i]
			var p := Vector2(a.i)
			remaining -= p.distance_to(sections[posmod(i-1,count)].i)
			# Side walls project across the lamp silhouettes. Keep their 208 profile.
			if remaining > 0.0 or a.n.y > -0.54 or a.t < 18.0: continue
			var shoulder: bool = a.p or a.protect < 0.65
			if not upper and not shoulder: continue
			rng.seed = hash([rock_noise.seed,p,upper,"crown"])
			var width := rng.randf_range(5.0,9.5)
			var style := profile.formation if formations_active else Geology.Formation.LEGACY
			if style == Geology.Formation.PLATES: width *= 1.18
			if style == Geology.Formation.BEDS: width *= 1.32
			if style == Geology.Formation.FRACTURED: width *= 0.78
			var reach := ceili(width/1.6)
			var axis := (Vector2(sections[(i+reach)%count].i)-Vector2(sections[posmod(i-reach,count)].i)).normalized()
			if absf(axis.dot(a.n)) > 0.56 or axis.is_zero_approx(): continue
			var inward := axis.orthogonal()
			if inward.dot(a.n) > 0.0: inward = -inward
			var sill := 0.0
			for section in sections:
				if section.p and p.distance_squared_to(section.i) < pow(width*1.1+10.0,2.0):
					sill = maxf(sill,section.s)
			var band := 14 if upper else 9
			var origin := wall[i*(WALL_BANDS+1)+band]
			var slope := clampf(-axis.dot(profile.dip)+rng.randf_range(-0.1,0.1),-0.18,0.18)
			if style == Geology.Formation.BEDS: slope *= 0.22
			var margin := absf(slope)*width*1.1
			# Leave room for the painted arch in projection as well as the tunnel.
			var clearance := maxf(8.0,0.42*float(a.t)) if shoulder or sill > 0.0 else 2.0
			var space := minf(origin.y-sill-clearance, float(a.t)-origin.y+0.6)
			var height := minf((space-margin)/1.08,profile.spacing*rng.randf_range(0.47,0.73))
			if style == Geology.Formation.BEDS: height = minf(height,profile.spacing*0.32)
			if height < 2.4: continue
			var depth := rng.randf_range(1.7,2.9) if shoulder or sill > 0.0 else rng.randf_range(3.2,5.8)
			_ledge_piece(origin,v(axis),v(inward),width,height,depth,slope,rng)
			# Break the upper outline into offset strata. The second layer is
			# rooted in the original shelf, above the protected arch.
			if formations_active and upper and not shoulder and sill == 0.0:
				var cap := origin + Vector3.UP*height*0.66 + v(inward)*depth*0.34
				var split := RandomNumberGenerator.new()
				split.seed = hash([rock_noise.seed,p,"split"])
				var sign_side := -1.0 if split.randf()<0.5 else 1.0
				match style:
					Geology.Formation.BEDS:
						_ledge_piece(cap,v(axis),v(inward),width*1.1,height*0.49,depth*1.2,slope,split)
					Geology.Formation.FRACTURED:
						_ledge_piece(cap+v(axis)*width*0.44*sign_side,v(axis),v(inward),width*0.5,height*1.14,depth*0.94,slope+0.32*sign_side,split)
					Geology.Formation.PLATES:
						_ledge_piece(cap+v(axis)*width*0.26*sign_side,v(axis),v(inward),width*0.81,height*0.79,depth*1.28,slope,split)
			remaining = width*rng.randf_range(1.65,2.05)
	tools[1].set_smooth_group(0)

# Stagger outcrops along the actual contour. The centre of every piece
# straddles a vertex of the finished wall, even where the vault leans in.
func _wall_ledges(sections: Array[Dictionary], wall: PackedVector3Array, profile: Geology) -> void:
	var count := sections.size()
	var rng := RandomNumberGenerator.new()
	tools[1].set_smooth_group(-1)
	var style := profile.formation if formations_active else Geology.Formation.LEGACY
	var bands := [2,5,8,11] if style == Geology.Formation.BEDS else [3,7,11]
	for band in bands:
		var remaining := 0.0
		for i in range(count):
			var a := sections[i]
			var p := Vector2(a.i)
			remaining -= p.distance_to(sections[posmod(i-1,count)].i)
			if remaining > 0.0 or a.p or a.protect < 0.65 or a.t < 23.0 or a.n.y > 0.36: continue
			rng.seed = hash([rock_noise.seed,p,band,"ledge"])
			var width := rng.randf_range(6.0,12.0) * (1.13-0.30*profile.fracture)
			if style == Geology.Formation.PLATES: width *= 1.24
			if style == Geology.Formation.BEDS: width *= 1.46
			if style == Geology.Formation.FRACTURED: width *= 0.70
			var reach := ceili(width / 1.75)
			var left := sections[posmod(i-reach,count)]
			var right := sections[(i+reach)%count]
			if minf(left.protect,right.protect) < 0.40 or left.p or right.p: continue
			var axis := (Vector2(right.i)-Vector2(left.i)).normalized()
			var inward := axis.orthogonal()
			if inward.dot(a.n) > 0.0: inward = -inward
			if inward.dot(a.n) > -0.78: continue
			var origin := wall[i*(WALL_BANDS+1)+band]
			var height := minf(a.t*0.15,profile.spacing*rng.randf_range(0.52,0.94))
			var depth := minf(rng.randf_range(4.0,8.0),9.0-(origin-v(p)).dot(v(inward)))
			if depth < 1.6: continue
			var slope := -axis.dot(profile.dip)+rng.randf_range(-0.15,0.15)
			# Les cornises segueixen les vetes sense alterar la paret de suport.
			var lip := profile.shelf(p, origin.y) if formations_active else 0.0
			var reach_limit := 9.0 - (origin-v(p)).dot(v(inward))
			match style:
				Geology.Formation.PLATES:
					height *= 1.25 + 0.21 * lip
					depth = minf(reach_limit, depth * (1.12 + 0.30 * lip))
				Geology.Formation.BEDS:
					height *= 0.46 + 0.20 * lip
					slope = lerpf(slope, -axis.dot(profile.dip), 0.85)
					depth = minf(reach_limit, depth * (0.85 + 0.68 * lip))
				Geology.Formation.FRACTURED:
					height *= rng.randf_range(0.72,1.32)
					slope += rng.randf_range(-0.46,0.46)
					depth = minf(reach_limit, depth * (1.0 + 0.45 * profile.fracture))
			_ledge_piece(origin,v(axis),v(inward),width,height,depth,slope,rng)
			remaining = width*rng.randf_range(1.48,2.18)
	tools[1].set_smooth_group(0)

# Six-sided stone with a recessed root, a chipped shoulder and a planar face.
# Negative UV.y marks these triangles and encodes the local pigment.
func _ledge_piece(origin: Vector3, axis: Vector3, inward: Vector3, width: float, height: float, depth: float, slope: float, rng: RandomNumberGenerator, surface: int = 1) -> void:
	var root := PackedVector3Array()
	var rim := PackedVector3Array()
	var face := PackedVector3Array()
	var shade := -rng.randf_range(0.83,1.22)
	var lean := rng.randf_range(-0.28,0.28)
	var pitch := rng.randf_range(-0.24,0.24)
	var back := origin-inward*(0.38 if surface == 2 else 2.5)
	var front := origin+inward*depth
	facet_uv[back] = Vector2(0,shade)
	facet_uv[front] = Vector2(1,shade)
	for u in [Vector2(-1,-0.52),Vector2(-0.68,0.91),Vector2(0.46,1),Vector2(1,0.42),Vector2(0.83,-0.83),Vector2(-0.31,-1)]:
		var x: float = width*u.x*rng.randf_range(0.82,1.10)
		var y: float = height*u.y*rng.randf_range(0.82,1.08)+x*slope
		y = maxf(y,(0.08 if surface == 2 else 2.0)-origin.y)
		var offset := axis*x+Vector3.UP*y
		var plane: Vector3 = offset+inward*depth*(lean*x/width+pitch*y/height)
		root.append(back+offset)
		rim.append(origin+offset*0.96+inward*depth*rng.randf_range(0.34,0.58))
		face.append(front+plane*rng.randf_range(0.64,0.86))
		facet_uv[root[-1]] = Vector2(0,shade)
		facet_uv[rim[-1]] = Vector2(0.52,shade)
		facet_uv[face[-1]] = Vector2(0.89,shade)
	for j in range(root.size()):
		var k := (j+1)%root.size()
		var outward := (root[j]+root[k])*0.5-back
		tri(surface,back,root[j],root[k],-inward)
		quad(surface,root[j],root[k],rim[k],rim[j],outward)
		quad(surface,rim[j],rim[k],face[k],face[j],outward+inward*width)
		tri(surface,front,face[j],face[k],inward)

# Irregular prisms rooted below the floor, with their backs inside the wall.
# Append to the room surface so they share its fog, light and cutaway.
func _embed_foot_blocks(sections: Array[Dictionary], contour: PackedVector2Array) -> void:
	var clearance := 0.0
	for i in range(sections.size()):
		var a := sections[i]
		var p := Vector2(a.i)
		clearance -= p.distance_to(sections[posmod(i-1,sections.size())].i)
		if clearance > 0.0 or a.p or a.protect < 0.95 or a.t < 14.0: continue
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([rock_noise.seed,p,"foot"])
		if rng.randf() > 0.12 + 0.22 * float(a.debris): continue
		var radius := rng.randf_range(3.2,8.0)
		var reach := ceili(radius / 1.6)
		var left := sections[posmod(i-reach,sections.size())]
		var right := sections[(i+reach)%sections.size()]
		if minf(left.protect,right.protect) < 0.9 or left.p or right.p: continue
		var axis := (Vector2(right.i)-Vector2(left.i)).normalized()
		var inward := axis.orthogonal()
		if inward.dot(a.n) > 0.0: inward = -inward
		if inward.dot(a.n) > -0.55: continue
		var depth := minf(radius*0.86,_wall_foot_width(a)*0.95)
		if depth < 2.0 or not Geometry2D.is_point_in_polygon(p+inward*depth,contour): continue
		var height := minf(float(a.t)*0.36,radius*rng.randf_range(0.95,2.1))
		var tilt := rng.randf_range(-0.26,0.26)
		var base := PackedVector3Array()
		var rim := PackedVector3Array()
		var cap := PackedVector3Array()
		for u in [Vector2(-1,-0.5),Vector2(-0.78,0.67),Vector2(-0.22,1),Vector2(0.66,0.83),Vector2(1,0.16),Vector2(0.7,-0.75)]:
			var delta: Vector2 = (axis*radius*u.x + inward*depth*u.y)*rng.randf_range(0.83,1.08)
			var top: float = height*(1.0+tilt*u.x-0.18*u.y)
			base.append(v(p+delta,-0.5))
			rim.append(v(p+delta*0.89,top*rng.randf_range(0.58,0.84)))
			cap.append(v(p+delta*0.66,top))
		for j in range(base.size()):
			var k := (j+1)%base.size()
			var normal := (base[j]+base[k])*0.5-v(p,-0.5)
			tools[1].set_smooth_group(-1)
			quad(1,base[j],base[k],rim[k],rim[j],normal)
			quad(1,rim[j],rim[k],cap[k],cap[j],Vector3.UP)
			tri(1,cap[j],cap[k],v(p,height),Vector3.UP)
		tools[1].set_smooth_group(0)
		clearance = radius + rng.randf_range(3.0,12.0)

func _wall_foot_width(section: Dictionary) -> float:
	var point: Vector2 = section.i
	var drift: float = rock_noise.get_noise_2d(point.x*1.6+211.0,point.y*1.6)
	return (3.4+drift*2.7+float(section.debris)*3.2)*float(section.protect)

func _room_wall_foot(a: Dictionary,b: Dictionary,contour: PackedVector2Array,stones: PackedVector4Array) -> void:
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
	if geology_active:
		if float(a.protect) < 0.55 or float(b.protect) < 0.55: return
		var amount := float(a.debris)
		if posmod(seed,100) > 9 + int(32.0 * amount): return
		var size := (0.85 + float(posmod(seed,31))*0.065) * (0.7 + amount)
		var base := p + inward_a * width_a * 0.52
		if painted_scree_active:
			# Cada sprite ja és un grup de fragments. Deixar espai entre
			# grups i evitar que les pedres se superposin al retall frontal.
			if inward_a.y < -0.15: return
			var width := clampf(2.6 * size,4.8,9.0)
			var foot := base + inward_a * width * 0.32
			if not Geometry2D.is_point_in_polygon(foot,contour): return
			for previous in stones:
				if foot.distance_squared_to(Vector2(previous.x,previous.y)) < pow((width+previous.z)*0.66,2.0): return
			stones.append(Vector4(foot.x,foot.y,width,posmod(hash([seed,"scree"]),4)))
			return
		_scree_block(base, size, seed, contour)
		if amount > 0.55:
			_scree_block(base + inward_a.rotated(0.65) * size * 1.28, size * 0.42, seed + 17, contour)
		return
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

func _scree_block(center: Vector2, radius: float, seed: int, contour: PackedVector2Array, surface: int = 1) -> void:
	# Fragments visuals de base ampla. Cap col·lisió ni canvi a la màscara de pas.
	if not Geometry2D.is_point_in_polygon(center, contour): return
	var angle := float(posmod(seed, 360)) * PI / 180.0
	var axis := Vector2.from_angle(angle)
	var peak := radius * (0.46 + 0.03 * posmod(seed, 13))
	var top := v(center, peak)
	var lower := PackedVector3Array()
	var upper := PackedVector3Array()
	var bevel := PackedVector3Array()
	if surface == 2:
		gallery_contacts.append(Vector4(center.x,center.y,radius*1.65,1.0))
		# UV2.x above 2 tags low debris independently of the overhead shell.
		block_weights[top] = Vector2(3.0,0.0)
	for i in range(5):
		var edge := axis.rotated(TAU * i / 5.0) * radius * (0.72 + posmod(hash([seed,i]), 30) * 0.01)
		lower.append(v(center + edge, 0.0 if surface == 2 else 0.02))
		upper.append(v(center + edge * 0.68, peak * (0.86 + 0.14 * axis.dot(edge) / radius)))
		if surface == 2:
			bevel.append(v(center+edge*0.88,upper[-1].y*0.72))
			block_weights[lower[-1]] = Vector2(2.0,0.0)
			block_weights[bevel[-1]] = Vector2(2.65,0.0)
			block_weights[upper[-1]] = Vector2(2.9,0.0)
	for i in range(5):
		var j := (i+1) % 5
		if surface == 2:
			quad(surface,lower[i],lower[j],bevel[j],bevel[i],lower[i]-v(center))
			quad(surface,bevel[i],bevel[j],upper[j],upper[i],bevel[i]-v(center))
		else:
			quad(surface, lower[i], lower[j], upper[j], upper[i], lower[i] - v(center))
		tri(surface, upper[i], upper[j], top, Vector3.UP)

func _curved_vault() -> bool:
	return formations_active

func _visor_point(section: Dictionary, root: Vector3, depth: float, t: float, underside: bool) -> Vector3:
	depth *= float(section.lip)
	var outward: Vector2 = section.n
	var weight: float = (1.0-smoothstep(-0.55,0.30,outward.y))*float(section.protect)
	if _curved_vault() and weight > 0.0:
		# Continue the arch around the shoulders. Ease in from the wall
		# toward a horizontal lip, with both skins sharing the same rim.
		var side := smoothstep(-0.88,-0.05,outward.y)
		var wrap := (1.0-smoothstep(-0.35,0.30,outward.y))*float(section.protect)
		var span := minf(depth*(1.08+0.09*side),root.y*0.56)*wrap
		var angle := t*PI*0.5
		var run := span*(0.30*t+0.70*(1.0-cos(angle)))
		var arch := span*0.34*sin(angle)
		var skin := span*sin(t*PI)*(-0.23 if underside else 0.15)
		return root+Vector3(-outward.x*run,arch+skin,-outward.y*run)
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
func _rock_vertex(section: Dictionary,f: float,outer_side: bool,profile: Geology = null) -> Vector3:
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
		if profile != null and protection > 0.0:
			var bed := profile.shelf(p, height)
			var block := smoothstep(-0.19, 0.19, coarse + fine * 0.24)
			var relief := (bed - 0.42) * profile.bedding + (block - 0.38) * profile.fracture
			var weight := envelope * smoothstep(2.0, 10.0, height) * (1.0 - smoothstep(0.0, 0.9, normal.y))
			folds += clampf(scale * 0.58 * relief, -2.0, 4.5) * weight
	var offset := displacement * envelope - vault - folds
	if blocks_active and profile != null and not outer_side and f > 0.0 and f < 1.0:
		var jamb := float(section.jamb)
		var exposed := (1.0 - smoothstep(0.0, 0.83, normal.y)) * smoothstep(0.0, 5.0, height - float(section.s))
		var edge := sin(PI * f) * exposed
		# Eixamplar les cares entre juntes, també a la franja protegida de la boca.
		var face := _block_face(p, height + p.dot(profile.dip), profile.erosion)
		var amplitude := minf(7.5, span * 0.145) * (0.76 + 0.42 * profile.fracture)
		var reach := edge * (0.57 + 0.43 * protection)
		if outcrops_active:
			# Masses amples. Suavitzar els plecs fins dins del bloc i deixar
			# les juntes inclinades, sense modificar el peu ni la corona.
			var shoulder := smoothstep(0.0, 0.42, f) * (1.0 - smoothstep(0.73, 1.0, f))
			offset += folds * 0.41 * shoulder * exposed
			amplitude *= 1.0 + 0.56 * shoulder
			reach *= 1.0 + 0.24 * jamb
		var step_out := (face - 0.24) * amplitude * reach
		offset -= step_out + jamb * edge * minf(2.4, span * 0.09)
		if outcrops_active:
			offset -= edge * jamb * (1.0 + 1.3 * face)
		var facet := Vector2.ZERO
		if facets_active and not section.p and protection > 0.0:
			var weight := smoothstep(0.0,0.82,protection) * exposed
			weight *= smoothstep(0.0,0.24,f) * (1.0-smoothstep(0.80,1.0,f))
			var layer := height + p.dot(profile.dip)
			var sample_point := Vector3(p.x,layer * lerpf(1.48,2.1,profile.bedding),p.y)
			var gap := maxf(0.0,1.0 + joint_noise.get_noise_3dv(sample_point))
			var pitch := facet_noise.get_noise_3dv(sample_point)
			# La diferència de distàncies al quadrat dona una rampa lineal.
			# Tallar-la forma una cara ampla, amb bisell i una esquerda al peu.
			var bevel := clampf(gap / lerpf(0.19,0.34,profile.erosion),0.0,1.0)
			var plane := clampf((f-0.5)*pitch*0.58,-0.23,0.23)
			var depth := minf(10.0,span*0.21) * (0.74+0.38*profile.fracture)
			var slab := displacement*envelope*0.48 - vault - folds*0.18
			slab -= depth * (bevel*(0.78 + pitch*0.19 + plane) - 0.19)
			offset = lerpf(offset,slab,weight)
			face = lerpf(face,bevel,weight)
			facet = Vector2(gap*weight,weight)
		offset = minf(offset, Vector2(section.i).distance_to(Vector2(section.o)) * 0.82)
		var point := v(p + normal * offset, height)
		if facet.y > 0.0: facet_uv[point] = facet
		block_weights[point] = Vector2((face - 0.45) * edge, jamb * exposed)
		return point
	return v(p+normal*offset,height)

func _block_face(p: Vector2, height: float, erosion: float) -> float:
	# La diferència entre les dues distàncies cel·lulars és zero a la junta.
	var gap := 1.0 + block_noise.get_noise_3d(p.x, height * 1.46, p.y)
	return smoothstep(0.015, 0.26 + erosion * 0.25, gap)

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
	var prev_floor := PackedVector3Array()
	var previous_lips := PackedVector3Array()
	var distance_along: float = 0.0
	for i in range(path.size()):
		var t:float=float(i)/maxi(1,path.size()-1)
		if i > 0: distance_along += path[i-1].distance_to(path[i])
		var tangent:Vector2=(path[mini(i+1,path.size()-1)]-path[maxi(0,i-1)]).normalized()
		if i==0: tangent=da
		if i==path.size()-1: tangent=-db
		var w:float=lerpf(wa,wb,t)
		var ring:=PackedVector3Array()
		var floor_ring := PackedVector3Array()
		var side := tangent.orthogonal()
		var left := rock_noise.get_noise_2d(path[i].x*0.55+107.0,path[i].y*0.55) if outcrops_active else 0.0
		var right := rock_noise.get_noise_2d(path[i].x*0.55,path[i].y*0.55-233.0) if outcrops_active else 0.0
		# Dos esperons independents per secció, fixats a la roca del món.
		var shoulders := Vector2.ZERO
		var alcove := Vector2.ZERO
		var fault_band := 0.0
		var slab_width := 0.0
		var slab_mass := 0.0
		if formations_active:
			# One wandering joint along the crown. Quantised steps break the
			# slabs at different points without splitting the shared mesh.
			var profile: Geology = tunnel_profiles[corridor_index]
			var run := distance_along/profile.spacing+profile.phase*TAU
			var bend := rock_noise.get_noise_2dv(path[i]*0.64)
			fault_band = 12.0+roundf(2.4*sin(run*0.52)+2.0*bend)
			slab_width = 3.6 if profile.formation == Geology.Formation.BEDS else 2.45
			var split := 0.48 if profile.formation == Geology.Formation.FRACTURED else 0.29
			slab_mass = smoothstep(-0.74,0.72,sin(run*1.35)+bend*split*3.0)
			# A broad pocket on one bank, sometimes a smaller one opposite.
			# Keep the floor, socket rings and route locked to the generator.
			var pocket_seed := hash([rock_noise.seed,corridor_index,"alcove"])
			var centre := 0.32 + float(posmod(pocket_seed, 37)) * 0.01
			var flank_id := posmod(pocket_seed >> 8, 2)
			alcove[flank_id] = 1.0 - smoothstep(0.035, 0.24, absf(t-centre))
			alcove[1-flank_id] = 0.55 * (1.0 - smoothstep(0.0,0.17,absf(t-(1.0-centre))))
			for flank_index in 2:
				var bank := path[i] + side * w * (float(flank_index) - 0.5)
				var broad := rock_noise.get_noise_2dv(bank * 0.41 + Vector2(49.0, -117.0))
				var joint := 1.0 + block_noise.get_noise_3d(bank.x, 0.0, bank.y)
				shoulders[flank_index] = smoothstep(-0.25, 0.27, broad) * (0.42 + 0.58 * smoothstep(0.01, 0.24, joint))
		for j in range(25):
			var angle:float=PI*float(j)/24.0
			var arch: float = sin(angle)
			var relief_fade: float = smoothstep(0.0,0.16,t)*smoothstep(0.0,0.16,1.0-t)
			var rib: float = sin(distance_along*0.13+float(corridor_index)*1.71)*0.024
			var stone: float = rock_noise.get_noise_3d(path[i].x*0.12+float(corridor_index)*31.0,arch*5.0,path[i].y*0.12)*0.032
			var relief: float = (rib+stone)*w*relief_fade*pow(arch,1.6)
			var ground := path[i]+tangent.orthogonal()*(-cos(angle)*w*0.5)
			if outcrops_active: floor_ring.append(v(ground))
			var height := arch*w*GALLERY_ARCH_RATIO+relief
			if blocks_active and i > 0 and i < path.size()-1 and j > 0 and j < 24:
				# La volta pot sobresortir pels dos costats sense moure el terra.
				var face := _block_face(ground, height, 0.45)
				var mass := rock_noise.get_noise_2d(ground.x * 0.56, ground.y * 0.56)
				var weight := relief_fade * arch
				height += weight * w * (0.17 * (face - 0.32) + 0.20 * mass)
				var recess := 0.0
				if outcrops_active:
					var lateral := -cos(angle)
					var flank := lerpf(left,right,0.5 + 0.5*lateral)
					var bulge := clampf(0.17 + flank*0.24 + face*0.11,0.045,0.36)
					ground += side * w * weight * lateral * bulge
					height += w * weight * (flank * 0.21 + 0.07 * absf(lateral))
					if formations_active:
						# Sculpt the existing ring, not an extra shell. At each joint
						# in the rock, one flank tapers independently of the other.
						var site := path[i] + side * w * lateral * 0.43
						var fault := rock_noise.get_noise_2d(site.x*1.48+32.0,site.y*1.48)
						var shelf := smoothstep(-0.26,0.27,fault+flank*0.52)
						var ledge := smoothstep(0.06,0.42,arch)*(1.0-smoothstep(0.66,1.0,arch))
						ground += side * w * relief_fade * lateral * ledge * (0.055+0.21*shelf)
						height += w * weight * (0.20*shelf+0.075*ledge-0.045)
						# Contraforts amb un peu ample i una cornisa trencada.
						# Inclinar la carena cap al costat més alt sense moure el terra.
						var support := lerpf(shoulders.x, shoulders.y, smoothstep(-0.65, 0.65, lateral))
						var shoulder := smoothstep(0.0, 0.33, arch) * (1.0 - smoothstep(0.53, 0.94, arch))
						var shift := (shoulders.y - shoulders.x) * arch * arch * 0.13
						ground += side * w * relief_fade * (lateral * shoulder * (support * 0.39 - 0.045) + shift)
						height += w * weight * (support * 0.29 - 0.095 + 0.07 * shoulder)
						var pocket := alcove[0 if lateral < 0.0 else 1] * relief_fade
						var bench := smoothstep(0.0, 0.14, arch) * (1.0 - smoothstep(0.30, 0.90, arch))
						ground += side * lateral * minf(w*0.32, 8.0) * bench * pocket
						height *= 1.0 - 0.62 * pocket * bench
						height += w * weight * 0.10 * pocket * arch
						# Undercut the bank below a broken cap. Keep the foot,
						# crown and both shared sockets on their original vertices.
						var band := mini(j,24-j)
						if band >= 2 and band <= 5:
							var hollow := (0.32+0.68*pocket)*(0.55+0.45*shelf)
							var cap := (0.35+0.65*support)*(0.6+0.4*face)
							var offset := hollow if band == 2 else (-cap if band == 4 else (0.28*hollow if band == 3 else -0.25*cap))
							ground += side*signf(lateral)*minf(4.5,w*0.115)*offset*relief_fade
							if band == 2: recess -= hollow*relief_fade*0.46
						if band >= 6:
							# Lift the joint into the roof and lower a broken plate
							# on alternating sides. Limit the drop by local clearance.
							var across := float(j)-fault_band
							var seam := 1.0-smoothstep(0.0,1.15,absf(across))
							var lip := 1.0-smoothstep(0.55,slab_width,absf(absf(across)-2.15))
							var mass_side := slab_mass if across < 0.0 else 1.0-slab_mass
							var plate := lip*(0.24+0.76*mass_side)*(0.65+0.35*shelf)
							var blend := relief_fade*smoothstep(5.0,8.0,float(band))
							var drop := minf(minf(7.0,w*0.21),maxf(0.0,height-12.0))
							height += blend*(seam*minf(4.0,w*0.105)-plate*drop)
							recess += blend*(0.52*plate-0.92*seam)
						# Keep a continuous low stone lip on the camera side.
						# It shares both the foot and the next arch band with the wall.
						if j == 1 or j == 23:
							var outward := side*signf(lateral)
							var near := smoothstep(-0.2,0.65,outward.y)*relief_fade
							var toe := path[i]+outward*(w*0.5-minf(3.2,w*(0.04+0.07*shelf)))
							ground = ground.lerp(toe,near)
							height = lerpf(height,1.15+1.35*support+0.45*shelf,near)
					recess -= relief_fade * (1.0 - smoothstep(0.10,0.75,arch))
				block_weights[v(ground, height)] = Vector2((face - 0.45) * weight, recess)
			ring.append(v(ground,height))
		if formations_active and i > 0 and i < path.size()-1:
			_blend_gallery_shoulders(ring,shoulders,tunnel_profiles[corridor_index],smoothstep(0.0,0.16,minf(t,1.0-t)))
		if i == 0 and mouth_rings.has(str(corridor_index)+"a"):
			ring = mouth_rings[str(corridor_index)+"a"].duplicate()
		if i == path.size()-1 and mouth_rings.has(str(corridor_index)+"b"):
			ring = mouth_rings[str(corridor_index)+"b"].duplicate()
			ring.reverse()
		if not outcrops_active or i == 0 or i == path.size()-1:
			floor_ring = ring
		if formations_active:
			# Local coordinates follow the bend, including the irregular
			# socket samples. UV2.x is signed distance from the centreline.
			for point in floor_ring:
				var xz := Vector2(point.x,point.z)
				gallery_banks[v(xz)] = Vector2((xz-path[i]).dot(side), w*0.5)
			var lips := _gallery_front_edge(floor_ring,side,w,t)
			if not previous_lips.is_empty():
				for bank_start in [0,3]:
					_join_gallery_front(previous_lips,lips,bank_start)
			previous_lips = lips
		if i>0:
			_join_rings(prev,ring,prev_floor,floor_ring)
			if formations_active:
				_gallery_talus(prev_floor,floor_ring,hash([rock_noise.seed,corridor_index,i,"talus"]))
				if i > 1 and i < path.size()-1:
					_gallery_ledges(prev,ring,tunnel_profiles[corridor_index],hash([rock_noise.seed,corridor_index,i,"ledge"]))
		prev=ring
		prev_floor = floor_ring

func _blend_gallery_shoulders(ring: PackedVector3Array, supports: Vector2, profile: Geology, fade: float) -> void:
	# Bridge each projecting cap to its own roof plate. The control point
	# takes the wall's footprint and the plate's height, turning the slope
	# from nearly upright to nearly horizontal without rounding off the chips.
	for bank in 2:
		var step_dir := 1 if bank == 0 else -1
		var start := 4 if bank == 0 else 20
		var cap := ring[start]
		var plate := ring[start+5*step_dir]
		var turn := Vector3(cap.x,plate.y,cap.z)
		var cap_weight: Vector2 = block_weights[cap]
		var plate_weight: Vector2 = block_weights[plate]
		var strength := fade*lerpf(0.82,0.52,profile.fracture)
		for k in range(1,5):
			var index := start+k*step_dir
			var point := ring[index]
			var u := float(k)/5.0
			var t := u+u*(1.0-u)*(0.5-supports[bank])*0.65
			var curve := cap.lerp(turn,t).lerp(turn.lerp(plate,t),t)
			var blended := point.lerp(curve,strength)
			# Preserve clearance on narrow bends where the roof dips below the cap.
			blended.y = maxf(blended.y,minf(point.y,12.0))
			var weight: Vector2 = block_weights[point]
			block_weights[blended] = weight.lerp(cap_weight.lerp(plate_weight,t),strength*0.55)
			ring[index] = blended

func _gallery_front_edge(floor_ring: PackedVector3Array, side: Vector2, width: float, t: float) -> PackedVector3Array:
	# Front cross-section beneath the walking plane. Both bands share the
	# exact floor edge and collapse to a point on the socket rings.
	var lip := PackedVector3Array()
	var fade := smoothstep(0.0,0.12,minf(t,1.0-t))
	for sign_side in [-1.0,1.0]:
		var normal: Vector2 = side*sign_side
		var point := floor_ring[0 if sign_side < 0 else -1]
		var p := Vector2(point.x,point.z)
		var exposure := fade*smoothstep(-0.27,0.34,normal.y)
		var mass := smoothstep(-0.42,0.46,rock_noise.get_noise_2dv(p*1.17))
		var depth := minf(6.5,width*0.36)*exposure*(0.88+0.28*mass)
		lip.append(v(p))
		lip.append(v(p+normal*depth*0.42,-depth*0.33))
		lip.append(v(p+normal*depth*0.56,-depth))
	return lip

func _join_gallery_front(a: PackedVector3Array, b: PackedVector3Array, k: int) -> void:
	if a[k+2] == a[k] and b[k+2] == b[k]:
		return
	# Subdivide the exposed rock independently of path sample density.
	# Only the two lower seams fracture. The floor edge stays straight.
	var steps := clampi(ceili(a[k].distance_to(b[k])/3.2),1,12)
	var top := a[k]
	var ridge := a[k+1]
	var foot := a[k+2]
	for j in range(1,steps+1):
		var t := float(j)/steps
		var next_top := b[k]
		var next_ridge := b[k+1]
		var next_foot := b[k+2]
		if j < steps:
			next_top = a[k].lerp(b[k],t)
			next_ridge = a[k+1].lerp(b[k+1],t)
			next_foot = a[k+2].lerp(b[k+2],t)
			var p := Vector2(next_top.x,next_top.z)
			var fracture := clampf(rock_noise.get_noise_2dv(p*5.2)*1.6,-1.0,1.0)
			var outward := next_foot-next_top
			outward.y = 0.0
			next_ridge += outward*(0.14+fracture*0.32)
			next_ridge.y *= 1.0-0.42*fracture
			next_foot += outward*0.23*fracture
			next_foot.y = maxf(-7.9,next_foot.y*(1.0+0.14*fracture))
		quad(2,top,next_top,next_ridge,ridge,Vector3.BACK)
		quad(2,ridge,next_ridge,next_foot,foot,Vector3.BACK)
		top = next_top
		ridge = next_ridge
		foot = next_foot

func _gallery_ledges(a: PackedVector3Array, b: PackedVector3Array, profile: Geology, seed: int) -> void:
	# Each origin lies on an edge shared by two actual shell triangles.
	# Omit both socket strips so neither end can project into a room.
	var beds := profile.formation == Geology.Formation.BEDS
	var broken := profile.formation == Geology.Formation.FRACTURED
	var strip := PackedVector2Array()
	for p in [a[0],b[0],b[-1],a[-1]]:
		strip.append(Vector2(p.x,p.z))
	for side in [0,3]:
		var start := strip[side]
		var finish := strip[1 if side == 0 else 2]
		var length := start.distance_to(finish)
		if length < 4.0: continue
		var axis := start.direction_to(finish)
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([seed,side])
		var along := rng.randf_range(2.0,6.0)
		while along < length-1.6:
			var t := along/length
			var half_span := minf(minf(along,length-along)*0.84,rng.randf_range(5.5,9.0) if beds else rng.randf_range(2.7,5.6))
			along += half_span * rng.randf_range(1.7,2.6)
			var foot := start.lerp(finish,t)
			var opposite := strip[3-side].lerp(strip[2 if side == 0 else 1],t)
			var inward := axis.orthogonal()
			if inward.dot(opposite-foot) < 0: inward = -inward
			var span := inward.dot(opposite-foot)
			if span < 11.0: continue
			if inward.y < -0.18:
				var radius := minf(half_span*0.65,span*0.115)
				_scree_block(foot+inward*radius,radius,rng.randi(),strip,2)
				continue
			var j := 1 if side == 0 else a.size()-2
			var origin := a[j].lerp(b[j],t)
			var setback := (foot-Vector2(origin.x,origin.z)).dot(inward)
			if setback < -0.5 or setback > span*0.22 or origin.y < 1.2: continue
			var height := minf(origin.y*0.78,half_span*(0.29 if beds else (0.81 if broken else 0.53)))
			var depth := setback + minf(span*0.12,half_span*0.68)*rng.randf_range(0.65,1.0)
			var slope := -axis.dot(profile.dip) * (1.45 if broken else 0.6)
			_ledge_piece(origin,v(axis),v(inward),half_span,height,depth,slope,rng,2)
			# A second, staggered course anchored on the next shared edge.
			# Independent seed keeps the lower ledges and rubble in place.
			var upper := RandomNumberGenerator.new()
			upper.seed = hash([seed,side,along,"bank"])
			if span > 15.0 and upper.randf() < (0.76 if broken else 0.56):
				var k := 2 if side == 0 else a.size()-3
				var shift := half_span*upper.randf_range(-0.45,0.45)
				var anchor := a[k].lerp(b[k],t+shift/length)
				var behind := (foot-Vector2(anchor.x,anchor.z)).dot(inward)
				var reach := minf(span*0.085,half_span*0.85)
				if anchor.y > origin.y+1.0 and behind >= 0.0 and behind < span*0.36:
					var radius := half_span*upper.randf_range(0.62,0.91)
					var rise := minf(anchor.y*0.57,radius*(0.46 if beds else 1.07))
					_ledge_piece(anchor,v(axis),v(inward),radius,rise,minf(behind+reach,span*0.21),slope,upper,2)
			for offset in [-0.5,0.0,0.5]:
				var shade: Vector2 = foot+axis*half_span*offset
				gallery_contacts.append(Vector4(shade.x,shade.y,minf(span*0.24,half_span),0.52))
			if broken or rng.randf() < 0.42:
				var size := minf(half_span*0.60,span*0.11)
				var base := foot + inward*size*0.95 + axis*size*rng.randf_range(-0.9,0.9)
				_scree_block(base,size,rng.randi(),strip,2)
				for sign_x in [-1.0,1.0]:
					var chip := size*upper.randf_range(0.28,0.52)
					var toe := foot+axis*(size*1.32*float(sign_x))+inward*size*0.85
					if chip > 0.45: _scree_block(toe,chip,upper.randi(),strip,2)

func _gallery_talus(a: PackedVector3Array, b: PackedVector3Array, seed: int) -> void:
	# Work inside each strip of floor. Leave both socket edges and the
	# middle of the passage clear, even where the centreline bends sharply.
	var strip := PackedVector2Array()
	for p in [a[0],b[0],b[-1],a[-1]]:
		strip.append(Vector2(p.x,p.z))
	var width := minf(strip[0].distance_to(strip[3]),strip[1].distance_to(strip[2]))
	for bank in [0,3]:
		var start := strip[bank]
		var finish := strip[1 if bank == 0 else 2]
		var length := start.distance_to(finish)
		if length < 3.0: continue
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([seed,bank])
		var along := rng.randf_range(1.6,6.0)
		while along < length-1.5:
			var t := along/length
			var foot := start.lerp(finish,t)
			var across := strip[3-bank].lerp(strip[2 if bank == 0 else 1],t)
			var radius := minf(minf(width*0.095,3.8),minf(along,length-along)*0.72)*rng.randf_range(0.50,1.0)
			var inward := foot.direction_to(across)
			var center := foot + inward*radius*0.72
			if radius > 0.55 and center.distance_to(across) > radius*5.0:
				_scree_block(center,radius,rng.randi(),strip,2)
				_scree_block(center+inward*radius*1.12,radius*0.42,rng.randi(),strip,2)
			along += rng.randf_range(4.0,12.0)

# Zipper triangulation: no resampling of room boundary vertices.
func _join_rings(a: PackedVector3Array,b: PackedVector3Array, floor_a: PackedVector3Array, floor_b: PackedVector3Array) -> void:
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
	a = floor_a
	b = floor_b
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


