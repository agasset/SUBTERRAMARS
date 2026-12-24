extends SceneTree

# Reproducible renderer audit. Nested timings overlap; never add them up.
const Harness = preload("res://scripts/organism_preview.gd")
const Preview = preload("res://scripts/campaign_3d_preview.gd")

class AuditGame extends Harness.PreviewGame:
	var totals := {}
	var skip_dust := "--no-dust" in OS.get_cmdline_user_args()
	func _draw_lantern_dust(room: Dictionary, anchors: Array[Vector2], clock: float, budget: int) -> int:
		var start := Time.get_ticks_usec()
		var left := super._draw_lantern_dust(room,anchors,clock,budget)
		record("lantern_dust",start)
		return left
	func record(key: String, start: int) -> void:
		totals[key] = totals.get(key,0)+Time.get_ticks_usec()-start
	func _draw() -> void:
		var start := Time.get_ticks_usec()
		super._draw()
		record("_draw",start)
	func _draw_depth_sorted_objects(rooms: Array[Dictionary], include_player: bool, props_only_3d: bool = false) -> void:
		var start := Time.get_ticks_usec()
		super._draw_depth_sorted_objects(rooms, include_player, props_only_3d)
		record("depth_sorted_objects",start)
	func _prepare_pixel_mouths(rooms: Array[Dictionary], use_3d: bool = false) -> void:
		var start := Time.get_ticks_usec()
		super._prepare_pixel_mouths(rooms, use_3d)
		record("_prepare_pixel_mouths",start)
	func _draw_geology_shadows(objects: Array[Dictionary]) -> void:
		var start := Time.get_ticks_usec()
		super._draw_geology_shadows(objects)
		record("geology_shadows",start)
	func _draw_oxidized_airborne_dust(rooms: Array[Dictionary]) -> void:
		if skip_dust: return
		var start := Time.get_ticks_usec()
		super._draw_oxidized_airborne_dust(rooms)
		record("oxidized_airborne_dust",start)
	func _draw_oxide_beam_dust(rooms: Dictionary, clock: float) -> void:
		var start := Time.get_ticks_usec()
		super._draw_oxide_beam_dust(rooms, clock)
		record("oxide_beam_dust",start)
	func _draw_threshold_dust(clock: float) -> void:
		var start := Time.get_ticks_usec()
		super._draw_threshold_dust(clock)
		record("threshold_dust",start)
	func _draw_vault_sand(room: int, clock: float, visibility: float) -> void:
		var start := Time.get_ticks_usec()
		super._draw_vault_sand(room, clock, visibility)
		record("vault_sand",start)
	func _draw_wall_chips(room: int, clock: float, visibility: float) -> void:
		var start := Time.get_ticks_usec()
		super._draw_wall_chips(room, clock, visibility)
		record("wall_chips",start)
	func _collect_oxide_scree(room: Dictionary, objects: Array[Dictionary]) -> void:
		var start := Time.get_ticks_usec()
		super._collect_oxide_scree(room, objects)
		record("_collect_oxide_scree",start)
	func _collect_scenery_occlusion_targets(objects: Array[Dictionary], for_3d_clip: bool = false) -> void:
		var start := Time.get_ticks_usec()
		super._collect_scenery_occlusion_targets(objects, for_3d_clip)
		record("_collect_scenery_occlusion_targets",start)
	func _draw_oxidized_rock_visible(texture: Texture2D, point: Vector2, width: float, pivot: float, diagnostic_path: String = "", family: String = "rock", roll: Dictionary = {}) -> void:
		var start := Time.get_ticks_usec()
		super._draw_oxidized_rock_visible(texture, point, width, pivot, diagnostic_path, family, roll)
		record("oxidized_rock_visible",start)
	func _draw_oxide30_decals(cave: Dictionary) -> void:
		var start := Time.get_ticks_usec()
		super._draw_oxide30_decals(cave)
		record("oxide30_decals",start)
	func _draw_visible_ground_veins(cave: Dictionary) -> void:
		var start := Time.get_ticks_usec()
		super._draw_visible_ground_veins(cave)
		record("visible_ground_veins",start)
	func _draw_room_surface_details(cave: Dictionary) -> void:
		var start := Time.get_ticks_usec()
		super._draw_room_surface_details(cave)
		record("room_surface_details",start)
	func _draw_boot_dust() -> void:
		var start := Time.get_ticks_usec()
		super._draw_boot_dust()
		record("boot_dust",start)

class AuditPreview extends Preview:
	func sync(game: Node) -> void:
		var start := Time.get_ticks_usec()
		super.sync(game)
		game.record("sync",start)
	func _sync_tracks(game: Node) -> void:
		var start := Time.get_ticks_usec()
		super._sync_tracks(game)
		game.record("tracks",start)
	func _sync_3d_fog(game: Node) -> void:
		var start := Time.get_ticks_usec()
		super._sync_3d_fog(game)
		game.record("3d_fog",start)
	func _sync_classic_floor(game: Node) -> void:
		var start := Time.get_ticks_usec()
		super._sync_classic_floor(game)
		game.record("classic_floor",start)
	func _sync_gallery_cutaway(game: Node) -> void:
		var start := Time.get_ticks_usec()
		super._sync_gallery_cutaway(game)
		game.record("gallery_cutaway",start)
	func _sync_base_lights(game: Node) -> void:
		var start := Time.get_ticks_usec()
		super._sync_base_lights(game)
		game.record("base_lights",start)
	func _sync_mineral_glow(game: Node, view_center: Vector2) -> void:
		var start := Time.get_ticks_usec()
		super._sync_mineral_glow(game, view_center)
		game.record("mineral_glow",start)
	func _sync_local_lights(game: Node, view_center: Vector2) -> void:
		var start := Time.get_ticks_usec()
		super._sync_local_lights(game, view_center)
		game.record("local_lights",start)
	func _sync_mouth_lights(game: Node, view_center: Vector2, poses: Dictionary = {}) -> void:
		var start := Time.get_ticks_usec()
		super._sync_mouth_lights(game, view_center, poses)
		game.record("mouth_lights",start)
	func begin_prop_clip(game: CanvasItem, targets: Array[Dictionary], zoom: float) -> Dictionary:
		var start := Time.get_ticks_usec()
		var batch := super.begin_prop_clip(game, targets, zoom)
		game.record("sync_prop_clip",start)
		return batch
	func finish_prop_clip(batch: Dictionary) -> void:
		var start := Time.get_ticks_usec()
		super.finish_prop_clip(batch)
		_last_game.record("sync_prop_clip",start)

func _initialize() -> void:
	run.call_deferred()

func _check_beam_sectors(game) -> void:
	# Test either edge of every sector with the astronaut at each cell corner.
	var total := 0
	assert(game._beam_sectors.size() == game.BEAM_SECTORS)
	for i in game.BEAM_SECTORS:
		var offsets: PackedVector2Array = game._beam_sectors[i]
		total += offsets.size()
		for edge in [-0.5,0.0,0.5]:
			var axis := Vector2.from_angle((i+edge)*TAU/game.BEAM_SECTORS)
			for corner in [Vector2.ZERO,Vector2.ONE,Vector2.RIGHT,Vector2.DOWN]:
				var cursor := 0
				for y in range(-11,12):
					for x in range(-11,12):
						var offset := Vector2(x,y)
						if cursor < offsets.size() and offsets[cursor] == offset:
							cursor += 1
							continue
						var delta: Vector2 = (offset+Vector2(0.5,0.5)-corner)*game.BEAM_CELL
						var reach := delta.dot(axis)
						assert(reach < 0.0 or absf(delta.cross(axis)) > 14.0+reach*0.55)
				assert(cursor == offsets.size())
	print("BEAM_SECTORS_OK mean=",float(total)/game.BEAM_SECTORS)

func run() -> void:
	var game := AuditGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_process(false)
	game.game_audio.music_player.stop()
	game.game_audio.music_player.stream = null
	# Don't persist the benchmark's audio settings in the player's profile.
	game.game_audio.enabled = true
	var preview := AuditPreview.new()
	game._p81_preview = preview
	game.add_child(preview)
	preview.show_legend = false
	assert(await game._new_world(134027))
	game.ui_root.hide()
	game.current_level = 1
	game.surface_mode = false
	game.analysis_mode = true
	game.dev_mode = false
	game._ensure_solid_room_rocks()
	game.world["drone_lit_rooms"] = {}
	var tunnel: Dictionary = game.world.corridors[0]
	game.walked_gallery_spans[tunnel.id] = [tunnel.points]
	game.completed_gallery_traces[tunnel.id] = true
	for id in [1,3,11,14,16,tunnel.a,tunnel.b]:
		game.world.drone_lit_rooms[id] = true
		game.explored_caves[id] = true
		game._reveal_entire_room(game.world.caves[id])
	game.hide()
	var before := hash([game.revealed_mask,game.explored_caves,game.walked_gallery_spans,game.completed_gallery_traces,game.gallery_lights_installed])
	var started := Time.get_ticks_msec()
	await preview.prepare_stratum(game,game.world.entry)
	var elapsed := Time.get_ticks_msec()-started
	assert(before == hash([game.revealed_mask,game.explored_caves,game.walked_gallery_spans,game.completed_gallery_traces,game.gallery_lights_installed]))
	for cave in game.world.caves:
		assert(game._scan_cells.has(cave.id))
		assert(game._room_scan_cells(cave.duplicate()) == game._scan_cells[cave.id])
		assert(game._room_grain_offsets[cave.id].size() == 28)
		for anchor in preview.room_lamp_layout(game,cave):
			assert(game._lamp_grains.has(anchor))
	for link in game.world.corridors:
		assert(game._gallery_sample_cache.has(link.id) and game._gallery_bounds.has(link.id))
		assert(game._gallery_air_stations.has(link.id) and game._gallery_metrics[link.id].has("full"))
		assert(game._cave_lighting._walked_floor_cells.has(link.id))
		for end in ["a","b"]:
			var info := {"position":link["exit_"+end],"direction":link["direction_"+end]}
			assert(game._gallery_metrics[link.id].stubs[link[end]] == game._build_exit_stub(info,link,game.world.caves[link[end]]))
	print("STRATUM_PREP_OK rooms=",game._scan_cells.size()," galleries=",game._gallery_air_stations.size()," ms=",elapsed)
	var grid: Vector2i = game.world.grid_size
	assert(game._scan_cell_rooms.size() == grid.x * grid.y)
	for y in grid.y:
		for x in grid.x:
			var centre: Vector2 = (Vector2(x,y) + Vector2.ONE * 0.5) * game.world.cell_size
			assert(game._scan_cell_rooms[y * grid.x + x] == game._cave_at_position(centre))
	print("SCAN_ROOM_INDEX_OK cells=",game._scan_cell_rooms.size())
	assert(not game._room_buckets.is_empty())
	for corridor in game.world.corridors:
		for end in ["a","b"]:
			var mouth: Vector2 = corridor["exit_"+end]
			var axis: Vector2 = corridor["direction_"+end]
			for distance in [-1.0,-0.01,0.0,0.01,1.0]:
				var sample: Vector2 = mouth+axis*distance
				var expected_room := -1
				for cave in game.world.caves:
					if Geometry2D.is_point_in_polygon(sample-cave.position,cave.contour):
						expected_room = cave.id
						break
				assert(game._cave_at_position(sample) == expected_room)
	print("ROOM_BUCKETS_OK mouths=",game.world.corridors.size()*2)
	_check_beam_sectors(game)
	game.show()
	preview.set_active(true)
	preview.sync(game)
	print("DISPLAY ",root.size," world=",preview.vp.size," cache=",preview.cache_status)
	var trace_masks := "--trace-masks" in OS.get_cmdline_user_args()
	for scenario in ["room02","room04","room12","room15","room17","moving","gallery","tremor","reveal"]:
		var id: int = scenario.right(2).to_int()-1 if scenario.begins_with("room") else 1
		if scenario == "reveal": game.completed_gallery_traces.erase(tunnel.id)
		if scenario in ["gallery","reveal"]: id = tunnel.a
		game.current_cave_id = id
		game.selected_cave = id
		var room: Dictionary = game.world.caves[id]
		var origin: Vector2 = room.position
		if scenario in ["gallery","reveal"]: origin = tunnel.points[tunnel.points.size()/2]
		game.unit_position = origin
		game.flashlight_on = true
		game.flashlight_charge = 1.0
		game.zoom_level = game._analysis_zoom_for_cave(id) if scenario.begins_with("room") else 5.5
		game._focus_world_position(origin,game.zoom_level)
		var frames := []
		var times := {}
		var calls := []
		var triangles := []
		var count := 48
		var last := Time.get_ticks_usec()
		for i in range(-8,count):
			game.totals.clear()
			game.fauna_time = (i+10)/30.0
			if scenario == "moving":
				game.unit_position = origin+Vector2(sin(i*0.09)*9.0,cos(i*0.09)*6.0)
				game.explorer_facing = Vector2.from_angle(i*0.09)
				game._focus_world_position(game.unit_position,game.zoom_level)
			if scenario == "reveal":
				game.walked_gallery_spans[tunnel.id] = [PackedVector2Array([tunnel.exit_a,origin+Vector2(i*.3,0)])]
			if scenario == "tremor" and i == 0: game._start_oxide_tremor(id,1234)
			var start := Time.get_ticks_usec()
			game._tick_oxide_tremor(1.0/20)
			game._tick_boot_dust(1.0/30)
			game.record("tick",start)
			start = Time.get_ticks_usec()
			game.game_audio._process(1.0/30)
			game.record("audio",start)
			preview.sync(game)
			game.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			if trace_masks:
				print("CLIP ",scenario," ",i," ",hash(preview.prop_clip_texture.get_image().get_data())," ",hash(preview.object_occlusion_texture.get_image().get_data()) if preview.object_occlusion_texture != null else 0)
			var now := Time.get_ticks_usec()
			if i >= 0:
				frames.append((now-last)*0.001)
				calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
				triangles.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
				for k in game.totals: times[k] = times.get(k,0)+game.totals[k]
			last = now
		for k in times: times[k] = snappedf(times[k]*0.001/count,0.001)
		print("MASK ",scenario," ",hash(preview.prop_clip_texture.get_image().get_data())," ",hash(preview.fog_texture.get_image().get_data())," ",hash(preview.gallery_fog_texture.get_image().get_data()))
		frames.sort()
		calls.sort()
		triangles.sort()
		print("AUDIT ",JSON.stringify({"scene":scenario,"median":frames[24],"p95":frames[45],"max":frames[-1],"calls":calls[24],"primitives":triangles[24],"cpu":times,"vram_mb":roundi(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0)}))
		game._tick_oxide_tremor(6.0)
	# Run comparisons outside the measured frames. Exercise both an advancing
	# and a shrinking span, then switch tunnels and change completion state.
	var source: ArrayMesh = preview.mesh_node.mesh
	var index := 0
	for sector in preview.sector_nodes:
		for local in sector.mesh.get_surface_count():
			assert(source.surface_get_name(index) == sector.mesh.surface_get_name(local))
			assert(preview.mesh_node.get_surface_override_material(index) == sector.get_surface_override_material(local))
			index += 1
	assert(index == source.get_surface_count() and not preview.mesh_node.visible)
	print("SECTORS_OK ",preview.sector_nodes.size()," surfaces=",index)
	for id in [0,1,0]:
		var route: Dictionary = game.world.corridors[id]
		for fraction in [0.25,0.65,0.3,1.0]:
			if fraction == 1.0:
				game.completed_gallery_traces[route.id] = true
			else:
				game.completed_gallery_traces.erase(route.id)
			game.walked_gallery_spans[route.id] = [PackedVector2Array([route.exit_a,route.exit_a.lerp(route.exit_b,fraction)])]
			var dims: Vector2i = preview.fog_size
			var cell: float = preview.fog_cell
			var cached := preview._build_gallery_fog(game,dims,cell).get_image().get_data()
			var reference := PackedByteArray()
			reference.resize(dims.x*dims.y*2)
			var corridors: Array[Dictionary] = []
			var routes := {}
			for corridor in game.world.corridors:
				corridors.append(corridor)
				routes[corridor.id] = preview._gallery_preview_spans(game,corridor)
			preview._raster_gallery_fog(game,dims,cell,2,reference,corridors,routes)
			assert(cached == reference, "Gallery fog differs from full raster")
	print("GALLERY_FOG_OK 12")
	var original_mask := game.revealed_mask
	var completed := game.completed_gallery_traces
	game.completed_gallery_traces = {}
	game.revealed_mask = original_mask.duplicate()
	assert(game._p81_active())
	for stride in [1,3,7]:
		for i in game.revealed_mask.size():
			game.revealed_mask[i] = int((i / stride) % 2)
		for corridor in game.world.corridors:
			game._p81_enabled = false
			var expected := game._v125_fog_visible_gallery_spans(corridor)
			game._p81_enabled = true
			assert(expected == game._v125_fog_visible_gallery_spans(corridor))
	assert(not game._gallery_sample_cache.is_empty())
	game.revealed_mask = original_mask
	var lighting := preload("res://scripts/cave_lighting.gd").new()
	var padded: Vector2i = game.world.grid_size + Vector2i.ONE * lighting.MASK_PADDING * 2
	for corridor in game.world.corridors:
		game.completed_gallery_traces[corridor.id] = true
	var cold := PackedByteArray()
	cold.resize(padded.x*padded.y)
	var warm := cold.duplicate()
	lighting._f45_clear_rendered_corridor_fog(game,cold,padded)
	assert(not lighting._walked_floor_cells.is_empty())
	lighting._f45_clear_rendered_corridor_fog(game,warm,padded)
	assert(cold == warm)
	warm.fill(0)
	game._cave_lighting._f45_clear_rendered_corridor_fog(game,warm,padded)
	assert(cold == warm)
	lighting.free()
	game.completed_gallery_traces = completed
	print("GALLERY_CACHE_OK ",game.world.corridors.size())
	# Compare the broad-phase rejection with an exhaustive segment test.
	var cell_size: float = game.world.cell_size
	for corridor in game.world.corridors:
		var radius := (ceilf(float(corridor.width)*0.5/cell_size)+0.7)*cell_size
		for p: Vector2 in corridor.points:
			for offset in [Vector2.ZERO,Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN,Vector2(2,2)]:
				var sample: Vector2 = p + offset*radius
				var inside: bool = game._distance_to_polyline(sample,corridor.points) <= radius
				assert(game._point_inside_corridor(sample,corridor) == inside)
	print("GALLERY_BOUNDS_OK ",game.world.corridors.size())
	# Overlapping props: change which light wins, then turn both off.
	# The stationary fast path must match a fresh raster byte for byte.
	var targets: Array[Dictionary] = []
	var anchor: Vector2 = game.world.caves[1].position
	for i in 2:
		var foot := Vector2(120 + i*30, 140)
		targets.append({"room_id":1,"flat":anchor + Vector2(i*30,0),"screen_foot":foot,
			"screen_rect":Rect2(foot-Vector2(45,90),Vector2(90,90)),"light_from_scene":true})
	preview.lamp_sent = 2
	preview.mouth_sent = 0
	preview.free_headlamp_strength = 0.0
	preview.prop_beam = Vector3.ZERO
	preview.foreground_profiles.clear()
	for energy in [Vector2(0.6,0.2),Vector2(0.1,0.5),Vector2.ZERO]:
		preview.lamp_pools = PackedVector4Array([Vector4(anchor.x,anchor.y,20,energy.x),Vector4(anchor.x+30,anchor.y,20,energy.y)])
		var batch := preview.begin_prop_clip(game,targets,game.zoom_level)
		if energy.x < 0.5: assert(batch.is_empty())
		preview.finish_prop_clip(batch)
		var updated := preview.prop_clip_texture.get_image().get_data()
		preview.prop_clip_key = -1
		preview._clip_pixels.clear()
		preview.sync_prop_clip(game,targets,game.zoom_level)
		assert(updated == preview.prop_clip_texture.get_image().get_data())
	print("CLIP_LIGHT_OK")
	game.game_audio.enabled = false
	for player in game.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
		player.stream = null
	await create_timer(0.3).timeout
	game.queue_free()
	await create_timer(0.3).timeout
	quit()
