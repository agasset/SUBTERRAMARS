extends SceneTree

# Inspecció reproduïble del renderitzador de campanya sense accedir al perfil.
const Harness = preload("res://scripts/organism_preview.gd")
const Preview = preload("res://scripts/campaign_3d_preview.gd")

class VaultPreview extends Preview:
	var fixed_mouth := false
	func sync_painted_mouth_lights(game: Node, poses: Dictionary) -> void:
		if not fixed_mouth: super.sync_painted_mouth_lights(game,poses)
	var curve_control := false
	var shoulder_count := 0
	func _blend_gallery_shoulders(ring: PackedVector3Array, supports: Vector2, profile: Geology, fade: float) -> void:
		var before := ring.duplicate()
		super._blend_gallery_shoulders(ring,supports,profile,fade)
		assert(ring.size() == 25)
		for i in ring.size():
			var band := mini(i,24-i)
			if band < 5 or band > 8:
				assert(before[i] == ring[i])
			else:
				assert(ring[i].is_finite() and ring[i].y >= minf(before[i].y,12.0))
				assert(block_weights[ring[i]].is_finite())
				if not ring[i].is_equal_approx(before[i]): shoulder_count += 1
	func _curved_vault() -> bool:
		return curve_control or super._curved_vault()
	func _visor_point(section: Dictionary, root_point: Vector3, depth: float, t: float, underside: bool) -> Vector3:
		var point := super._visor_point(section,root_point,depth,t,underside)
		if formations_active:
			if t == 0.0 or section.protect == 0.0:
				assert(point == root_point)
			if t == 1.0 and underside:
				assert(point.is_equal_approx(super._visor_point(section,root_point,depth,t,false)))
			assert(point.is_finite())
		return point

class CrossingGame extends Harness.PreviewGame:
	var spark_us := 0
	var spark_draws := 0
	func _draw_lamp_sparks(glass: Vector2, alpha: float) -> void:
		var start := Time.get_ticks_usec()
		super._draw_lamp_sparks(glass,alpha)
		spark_us += Time.get_ticks_usec()-start
		spark_draws += 1
	var crystal_peak := 0.0
	func _crystal_vibration(point: Vector2, width: float) -> float:
		var shift := super._crystal_vibration(point,width)
		if absf(shift) > crystal_peak:
			crystal_peak = absf(shift)
			print("CRYSTAL_TIP room=",current_cave_id+1," shift=",shift," point=",point)
		return shift
	var sprinting := false
	var beam_grains := 0
	var vault_grains := 0
	var gust_counts := {}
	func _draw_threshold_gust(key: Vector2i, beam: Dictionary, clock: float, phase: float) -> int:
		assert(_mouth_light_is_known(key.y,key.x))
		var count := super._draw_threshold_gust(key,beam,clock,phase)
		gust_counts[key] = count
		return count
	var drawing_vault := false
	func _draw_vault_sand(room: int, clock: float, visibility: float) -> void:
		vault_grains = 0
		drawing_vault = true
		super._draw_vault_sand(room,clock,visibility)
		drawing_vault = false
	var drawing_beam := false
	func _draw_oxide_beam_dust(rooms: Dictionary, clock: float) -> void:
		beam_grains = 0
		drawing_beam = true
		super._draw_oxide_beam_dust(rooms,clock)
		drawing_beam = false
	func _draw_oxide_mote(point: Vector2, lift: float, room: int, colour: Color, scale_factor: float, visible_pixel := Vector2.INF) -> void:
		if drawing_vault and colour.a >= 0.02 and _p81_preview.dust_visible(room,point,lift):
			assert(_is_revealed(point) and _point_inside_cave_id(point,room))
			vault_grains += 1
		if drawing_beam:
			assert(_is_revealed(point) and _point_inside_cave_id(point,room))
			assert(_p81_preview._prop_beam_light(point-unit_position) > 0.0)
			if _p81_preview.dust_visible(room,point,lift): beam_grains += 1
		super._draw_oxide_mote(point,lift,room,colour,scale_factor,visible_pixel)
	func _running_now() -> bool:
		return sprinting

func _check_vault_sand(game,preview,folder: String,id: int) -> void:
	var walls: PackedVector3Array = game._exposed_wall_sites(id)
	print("WALL_SITES ",id+1," ",walls.size())
	if not walls.is_empty():
		var seed_key := hash([game.world.seed,game.current_level,id,"wall_chips"])
		var period := 16.0+posmod(seed_key,81)*0.1
		var initial: float = game.fauna_time
		var site := walls[posmod(seed_key+1,walls.size())]
		var fall := sqrt(site.y*preload("res://scripts/scenery_occlusion.gd").COS_ELEVATION/36.0)
		for fps in [24,60,144]:
			var hits := []
			for frame in range(1,2*fps):
				var bounce: int = game._wall_chip_contact(float(frame-1)/fps,float(frame)/fps,fall)
				if bounce >= 0: hits.append(bounce)
			assert(hits == [0,1,2])
		assert(game._wall_chip_contact(fall,fall,fall) == -1)
		assert(game._wall_chip_contact(0.0,fall,fall) == -1)
		assert(game._wall_chip_lift(fall,fall) == 0.0)
		assert(game._wall_chip_lift(fall*1.36,fall) > game._wall_chip_lift(fall*1.85,fall))
		assert(game._wall_chip_lift(fall*1.85,fall) > 0.0 and game._wall_chip_lift(fall*2.0,fall) == 0.0)
		for tick in [0.55,1.36,1.85,5.0]:
			game.fauna_time = period-posmod(seed_key,1500)*0.01+fall*tick
			preview.sync(game)
			game.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var center: Vector2 = root.get_final_transform()*game._world_to_screen(Vector2(site.x,site.z))
			var crop := root.get_texture().get_image().get_region(Rect2i(Vector2i(center)-Vector2i(190,245),Vector2i(380,380)))
			assert(crop.save_png(folder.path_join("fall_%d_%d.png"%[id+1,roundi(tick*100)])) == OK)
		game.fauna_time = initial
	var sites: PackedVector3Array = preview.vault_dust_sites[id]
	var key := hash([game.world.seed,game.current_level,id,"vault_sand"])
	var interval := 10.0+posmod(key,51)*0.1
	var saved: float = game.fauna_time
	var source := sites[posmod(key+1,sites.size())]
	var anchor: Vector2 = preview.cam.unproject_position(source)
	var peak := 0
	for tick in [40,75,115,175,350]:
		game.fauna_time = interval-posmod(key,997)*0.01+tick*0.01
		preview.sync(game)
		game.queue_redraw()
		await RenderingServer.frame_post_draw
		if tick == 350: assert(game.vault_grains == 0)
		peak = maxi(peak,game.vault_grains)
		assert(root.get_texture().get_image().save_png(folder.path_join("vault_%d_%d.png" % [id+1,tick])) == OK)
	print("VAULT_SAND room=",id+1," sites=",sites.size()," anchor=",anchor," peak=",peak)
	if game.world.seed == 134027: assert(peak > 0)
	game.fauna_time = saved

func _check_gust(game,preview,folder: String,id: int) -> void:
	var axis := Vector2.RIGHT
	assert(game._crystal_response(Vector2(19,0),axis,0.7,20) == Vector2.ZERO)
	assert(game._crystal_response(Vector2(19,0),axis,1.15,20).y > 0.8)
	assert(game._crystal_response(Vector2(19,0),axis,2.6,20) == Vector2.ZERO)
	assert(game._crystal_response(Vector2(19,30),axis,1.15,20) == Vector2.ZERO)
	assert(game._crystal_response(Vector2(-1,0),axis,0.2,20) == Vector2.ZERO)
	print("CRYSTAL_RESPONSE_OK room=",id+1)
	for key: Vector2i in game._painted_mouth_beams.keys():
		if key.x != id or not game._mouth_light_is_known(key.y,id): continue
		var saved: float = game.fauna_time
		var phase := float(posmod(hash([game.world.seed,key]),997))/997.0
		var beam: Dictionary = game._painted_mouth_beams[key]
		var counts := []
		for tick in [55,125,195,225,250,275,350]:
			game.fauna_time = (1.0-phase)*(8.0+phase*5.0)+tick*0.01
			game.gust_counts.clear()
			preview.sync(game)
			game.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			counts.append(game.gust_counts.get(key,0))
			assert(root.get_texture().get_image().save_png(folder.path_join("gust_%d_%d.png" % [id+1,tick])) == OK)
		game.fauna_time = saved
		var screen: Vector2 = game._world_to_screen(beam.threshold)/game.get_viewport_rect().size
		print("GUST room=",id+1," mouth=",screen," axis=",beam.axis," counts=",counts)
		assert(counts.back() == 0)
		if counts.max() > 0: return

func _initialize() -> void:
	_run.call_deferred()

func _check_vein_beam(game,preview,folder: String) -> void:
	var saved := [game.unit_position,game.explorer_facing,game.flashlight_on,game.flashlight_charge]
	var ground: ShaderMaterial = preview.classic_floor_materials[game.current_cave_id]
	var feet: PackedVector4Array = ground.get_shader_parameter("deposit_feet")
	# The western crystal has a visible seam away from the permanent lamps.
	var rock := feet[0]
	var nearest := INF
	for foot in feet:
		if foot.z <= 0.0: continue
		var anchor: Vector2 = preview.cam.unproject_position(Vector3(foot.x,0,foot.y))
		var distance := (anchor/Vector2(preview.vp.size)).distance_to(Vector2(0.457,0.395))
		if distance < nearest:
			nearest = distance
			rock = foot
	var target := Vector2(rock.x,rock.y)+Vector2.DOWN*rock.z*0.52
	game.unit_position = target+Vector2(7,24)
	game.flashlight_charge = 1.0
	for angle in [-18,0,18,180]:
		game.explorer_facing = game.unit_position.direction_to(target).rotated(deg_to_rad(angle))
		game.flashlight_on = angle != 180
		for frame in 4:
			preview.sync(game)
			game.queue_redraw()
			await process_frame
		var reference: Image
		for control in [true,false]:
			ground.set_shader_parameter("vein_glint",0.0 if control else null)
			await process_frame
			await RenderingServer.frame_post_draw
			var floor_image: Image = preview.vp.get_texture().get_image()
			if control:
				reference = floor_image
			else:
				var diff := floor_image.compute_image_metrics(reference,false)
				print("VEIN_DIFF ",angle," ",diff)
			var shot := root.get_texture().get_image()
			var name := "beam_%d%s.png" % [angle,"_control" if control else ""]
			assert(shot.save_png(folder.path_join(name)) == OK)
		assert((float(ground.get_shader_parameter("headlamp_range")) > 0.0) == game.flashlight_on)
		print("BEAM_DUST angle=",angle," grains=",game.beam_grains)
		assert((game.beam_grains > 0) == game.flashlight_on)
	game.unit_position = saved[0]
	game.explorer_facing = saved[1]
	game.flashlight_on = saved[2]
	game.flashlight_charge = saved[3]
	print("VEIN_BEAM_OK room=4")

func _run() -> void:
	var game = CrossingGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
	game.game_audio.music_player.stop()
	game.game_audio.music_player.stream = null
	var preview = VaultPreview.new()
	game._p81_preview = preview
	game.add_child(preview)
	preview.show_legend = false
	# Two motes project to the same pixel, on opposite sides of a wall.
	var helper = preload("res://scripts/scenery_occlusion.gd")
	preview.prop_wall_indices[-1] = {"origin":Vector2i.ZERO,"size":Vector2i.ONE,"values":PackedFloat32Array([1.0])}
	assert(not preview.dust_visible(-1,Vector2.ZERO,0.0))
	assert(preview.dust_visible(-1,Vector2(0,2.0),2.0*helper.SIN_ELEVATION))
	preview.prop_wall_indices.erase(-1)
	assert(not preview.dust_visible(-1,Vector2.ZERO,0.0))
	print("DUST_OCCLUSION_OK")
	assert(preview.step_visibility(0.85,-1,Vector2.ZERO) == 0.0)
	assert(is_equal_approx(preview.step_visibility(1.10,-1,Vector2.ZERO),0.5))
	assert(preview.step_visibility(1.35,-1,Vector2.ZERO) == 1.0)
	assert(preview.step_visibility(2.0,0,Vector2.ZERO) == 0.0)
	preview.gallery_opening_radii[0] = 20.0
	var edge := Vector2.UP*9.0
	assert(is_equal_approx(preview.step_visibility(2.0,0,edge),0.5))
	assert(preview.step_visibility(2.0,0,edge,1.0) < 0.5)
	assert(preview.step_visibility(2.0,0,-edge,1.0) > 0.5)
	preview.gallery_opening_radii.clear()
	print("STEP_VISIBILITY_OK")
	var world_seed := 134027
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="): world_seed = arg.get_slice("=",1).to_int()
	assert(await game._new_world(world_seed))
	_check_patrol_discovery(game)
	game.ui_root.hide()
	game.current_level = 1
	game.dev_mode = true
	game.world["drone_lit_rooms"] = {}
	var geometry_test := "--geometry" in OS.get_cmdline_user_args()
	var light_test := "--lighting" in OS.get_cmdline_user_args()
	var detail_test := "--detail" in OS.get_cmdline_user_args()
	var edge_test := "--edges" in OS.get_cmdline_user_args()
	var scree_test := "--scree" in OS.get_cmdline_user_args()
	var facet_test := not (geometry_test or light_test or detail_test or edge_test or scree_test)
	var foot_test := facet_test and not ("--facets" in OS.get_cmdline_user_args())
	var pixel_test := foot_test and not ("--foot" in OS.get_cmdline_user_args())
	var versions := [197,199] if foot_test else [196,197]
	var face_test := pixel_test and not ("--pixels" in OS.get_cmdline_user_args())
	var ledge_test := face_test and not ("--faces" in OS.get_cmdline_user_args())
	if pixel_test: versions = [200,202] if face_test else [199,200]
	var finish_test := ledge_test and not ("--ledges" in OS.get_cmdline_user_args())
	var skin_test := finish_test and not ("--finish" in OS.get_cmdline_user_args())
	if ledge_test: versions = [204,206] if finish_test else [202,204]
	var crown_test := skin_test and not ("--skin" in OS.get_cmdline_user_args())
	var vault_test := crown_test and not ("--crown" in OS.get_cmdline_user_args())
	if skin_test: versions = [208,212] if crown_test else [206,208]
	if vault_test: versions = [212,214]
	var formation_test := vault_test and not ("--vault" in OS.get_cmdline_user_args())
	if formation_test: versions = [214,634]
	var lamp_control := {}
	if geometry_test: versions = [186,189]
	elif light_test: versions = [189,191]
	elif detail_test: versions = [191,193]
	elif edge_test: versions = [193,195]
	elif scree_test: versions = [195,196]
	var folder := "res://tmp/oxide_%d_%d" % [versions[1],world_seed]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	game.surface_mode = false
	game.analysis_mode = true
	game._ensure_solid_room_rocks()
	var baseline := "res://tmp/oxide_%d_%d" % [versions[0],world_seed]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(baseline))
	var ids := [1, 2, 3, 11, 14, 16]
	if formation_test and world_seed == 134027: ids.append_array([7,8,15,17,19])
	var link_index := 0
	if world_seed == 134028:
		link_index = 16
		ids = [10,12]
	var tunnel: Dictionary = game.world.corridors[link_index]
	game.walked_gallery_spans[tunnel.id] = [tunnel.points]
	game.completed_gallery_traces[tunnel.id] = true
	game.revealed_mask.fill(1)
	game.explored_caves[tunnel.a] = true
	game.explored_caves[tunnel.b] = true
	for id in ids:
		game.world.drone_lit_rooms[id] = true
		game.explored_caves[id] = true
	var positions := hash([game.material_sites, game.flora_sites, game.world.corridors,game.world.walkable_mask,game.world.solid_room_rocks_v1])
	var control: ArrayMesh
	for enabled in [false, true]:
		game.hide()
		preview.outcrops_enabled = enabled or not geometry_test
		preview.foreground_enabled = facet_test or scree_test or edge_test or detail_test or (enabled and light_test)
		preview.wall_detail_enabled = facet_test or scree_test or edge_test or (enabled and detail_test)
		preview.chipped_edges_enabled = facet_test or scree_test or (edge_test and enabled)
		preview.painted_scree_enabled = facet_test or (scree_test and enabled)
		preview.facets_enabled = facet_test and (enabled or foot_test)
		preview.foot_blocks_enabled = foot_test and (enabled or pixel_test)
		preview.pixel_wall_enabled = pixel_test and (enabled or face_test)
		preview.painted_faces_enabled = face_test and (enabled or ledge_test)
		preview.ledges_enabled = ledge_test and (enabled or finish_test)
		preview.ledge_detail_enabled = finish_test and (enabled or skin_test)
		preview.unified_rock_enabled = skin_test and (enabled or crown_test)
		preview.crown_enabled = crown_test and (enabled or vault_test)
		preview.vault_finish_enabled = vault_test and (enabled or formation_test)
		preview.formations_enabled = formation_test and enabled
		preview.room_lamp_layout_cache.clear()
		preview.visible_scree.clear()
		await preview.prepare_stratum(game, game.world.entry)
		if formation_test and enabled:
			var counts := [0,0,0,0]
			var deposit_total := 0
			for id in preview.room_profiles:
				var ground: ShaderMaterial = preview.classic_floor_materials[id]
				var deposits := int(ground.get_shader_parameter("deposit_count"))
				if deposits > 0:
					var feet: PackedVector4Array = ground.get_shader_parameter("deposit_feet")
					assert(deposits <= 16 and feet.size() == 16)
					for i in deposits:
						assert(feet[i].z >= 6.0 and feet[i].w > 0.0 and feet[i].w <= 1.0)
					deposit_total += deposits
				var mask: Texture2D = ground.get_shader_parameter("foot_mask")
				var bounds: Vector4 = ground.get_shader_parameter("foot_bounds")
				assert(mask != null and bounds.z > 0.0 and bounds.w > 0.0)
				var pixels := mask.get_image().get_data()
				assert(pixels.has(255) and pixels.has(0))
				var style: int = preview.room_profiles[id].formation
				print("STYLE ",id," ",style)
				counts[style] += 1
			assert(counts[0] == 0 and counts.slice(1).min() > 0)
			print("FORMATION_COUNTS ", counts)
			if world_seed == 134027: assert(deposit_total > 0)
			print("DEPOSITS_OK rocks=",deposit_total)
			var source_count := 0
			for sites in preview.vault_dust_sites.values():
				source_count += sites.size()
			if world_seed == 134027: assert(source_count > 0)
			print("VAULT_SOURCES ",source_count)
			_check_arch_meshes(game)
			var gallery_counts := [0,0,0,0]
			for index in range(game.world.corridors.size()):
				var floor_mat: ShaderMaterial = preview.gallery_floor_materials[index]
				var kind: int = floor_mat.get_shader_parameter("gallery_type")
				assert(kind in [1,2,3])
				gallery_counts[kind] += 1
				for shell in preview.gallery_shell_materials[index]:
					assert(shell.get_shader_parameter("gallery_type") == kind)
					assert(shell.get_shader_parameter("bedding") == floor_mat.get_shader_parameter("bedding"))
					for end in 2:
						var profile = preview.room_profiles[game.world.corridors[index][["a","b"][end]]]
						assert(shell.get_shader_parameter("mouth_beds")[end] == Vector4(profile.dip.x,profile.dip.y,profile.spacing,profile.phase))
						assert(shell.get_shader_parameter("mouth_traits")[end].x == profile.formation)
			assert(gallery_counts.slice(1).max()-gallery_counts.slice(1).min() <= 1)
			print("GALLERY_COUNTS ",gallery_counts)
		if vault_test:
			var moved_lamps := 0
			var blocked := 0
			var hidden_heads := 0
			var hidden_glass := 0
			var mounted := 0
			for room in game.world.caves:
				# Compare the silhouette correction against the same mesh without it.
				if formation_test:
					preview.vault_finish_enabled = false
					preview.room_lamp_layout_cache.erase(room.id)
					lamp_control[room.id] = preview.room_lamp_layout(game,room).duplicate()
					preview.vault_finish_enabled = true
					preview.room_lamp_layout_cache.erase(room.id)
				var lamps := preview.room_lamp_layout(game,room)
				var raster := preview._prop_wall_index(room.id)
				if not enabled and not formation_test: lamp_control[room.id] = lamps.duplicate()
				assert(lamps.size() == lamp_control[room.id].size())
				if enabled:
					preview.room_lamp_layout_cache.erase(room.id)
					assert(lamps == preview.room_lamp_layout(game,room))
					var contour: PackedVector2Array = room.contour
					var bounds := Rect2(room.position,Vector2.ZERO)
					for vertex in contour: bounds = bounds.expand(room.position+vertex)
					var cell := maxf(8.0,maxf(bounds.size.x,bounds.size.y)/30.0)
					for y in range(ceili(bounds.size.y/cell)):
						for x in range(ceili(bounds.size.x/cell)):
							var sample := bounds.position+(Vector2(x,y)+Vector2(0.5,0.5))*cell
							if not Geometry2D.is_point_in_polygon(sample-room.position,contour): continue
							var before := false
							var after := false
							for p in lamp_control[room.id]:
								if sample.distance_to(p) <= 48.0: before = true
							for p in lamps:
								if sample.distance_to(p) <= 48.0: after = true
							assert(not before or after)
				for j in range(lamps.size()):
					var old: Vector2 = lamp_control[room.id][j]
					if old == preview.wall_lamp_anchor(game,room): continue
					var height := preview._lamp_blocked_height(lamps[j],raster)
					var glass_clear := preview._lamp_glass_clear(lamps[j],raster)
					if preview.is_wall_fixture(game,room,lamps[j]):
						assert(height > 0 or not glass_clear)
						var lift: float = preview.wall_fixture_height(lamps[j]) * helper.COS_ELEVATION
						var bracket: Vector3 = preview.mounted_lamps[lamps[j]]
						var support: Vector2 = lamps[j]+Vector2.RIGHT*bracket.x
						assert(lift >= 3.0 and absf(bracket.x) <= 1.81)
						assert(not preview.dust_visible(room.id,support,lift-bracket.z+0.8))
						assert(not preview.dust_visible(room.id,support,lift-bracket.z))
						mounted += 1
					else:
						if height > 0: blocked += 1
						if height >= 8.5: hidden_heads += 1
						if not glass_clear: hidden_glass += 1
					if old == lamps[j]: continue
					assert(old.distance_to(lamps[j]) <= (16.001 if preview.formations_active else 8.001))
					if enabled and preview.formations_active:
						assert(glass_clear)
					assert((height < 8.5 and height < preview._lamp_blocked_height(old,raster)) or (glass_clear and not preview._lamp_glass_clear(old,raster)))
					for other in lamps:
						if other != lamps[j]: assert(other.distance_to(lamps[j]) >= 24.999)
					assert(game._room_3d_lamp_is_clear(lamps[j],room,true) or game._room_3d_lamp_is_clear(lamps[j],room))
					moved_lamps += 1
			print("LAMP_CHECK enabled=",enabled," moved=",moved_lamps," blocked=",blocked," hidden_heads=",hidden_heads," hidden_glass=",hidden_glass," mounted=",mounted)
			if preview.formations_active and world_seed in [134027,134028,134029]: assert(hidden_glass == 0 and blocked == 0)
		if pixel_test:
			var model: ArrayMesh = preview.mesh_node.mesh
			for i in range(model.get_surface_count()):
				var label := model.surface_get_name(i)
				if label.ends_with(":0"): continue
				var mat: ShaderMaterial = preview.mesh_node.get_surface_override_material(i)
				var wall := label.begins_with("room:") and (label.ends_with(":1") or label.ends_with(":2"))
				var gallery: bool = formation_test and enabled and label.begins_with("gallery:")
				assert(mat.get_shader_parameter("pixel_wall") == (gallery or ((enabled or face_test) and wall)),label)
				assert(mat.get_shader_parameter("crown_detail") == (crown_test and (enabled or vault_test) and wall and label.ends_with(":1")),label)
				assert(mat.get_shader_parameter("vault_finish") == (vault_test and (enabled or formation_test) and wall and label.ends_with(":1")),label)
				var depth_map: Texture2D = mat.get_shader_parameter("vault_depth")
				var relief_enabled: bool = formation_test and enabled and wall and label.ends_with(":1")
				assert((depth_map != null) == relief_enabled,label)
				if relief_enabled:
					var raster: Dictionary = preview.prop_wall_indices[int(label.get_slice(":",1))]
					assert(depth_map.get_size() == Vector2(raster.size))
					assert(mat.get_shader_parameter("vault_hub") == game.world.caves[int(label.get_slice(":",1))].position)
					assert(mat.get_shader_parameter("vault_bounds") == Vector4(raster.origin.x,raster.origin.y,raster.size.x,raster.size.y))
				var expected: int = preview.room_profiles[int(label.split(":")[1])].formation if wall and formation_test and enabled else 0
				assert(mat.get_shader_parameter("formation") == expected,label)
				assert(mat.get_shader_parameter("ledge_detail") == (finish_test and (enabled or skin_test) and wall and label.ends_with(":1")),label)
				assert(mat.get_shader_parameter("unified_rock") == (gallery or (skin_test and (enabled or crown_test) and wall)),label)
				assert(mat.get_shader_parameter("painted_faces") == (face_test and (enabled or ledge_test) and wall),label)
		if skin_test and enabled:
			var moved := 0
			var kept := 0
			var total := 0
			for room_id in preview.room_scree:
				var visible: PackedVector4Array = preview.scree_for_room(room_id)
				if preview.formations_active:
					var lamps := preview.room_lamp_layout(game,game.world.caves[room_id])
					for group in preview.scree_groups(room_id):
						for piece in group: assert(preview._scree_clear_of_lamps(piece,lamps))
				var original: PackedVector4Array = preview.room_scree[room_id]
				for stone in visible:
					assert(preview._scree_clear(stone,preview._prop_wall_index(room_id)))
					if original.has(stone): continue
					moved += 1
					var near := false
					for src in original:
						if src.z == stone.z and src.w == stone.w and src.distance_to(stone) <= 6.001: near = true
					assert(near)
				preview.visible_scree.erase(room_id)
				assert(visible == preview.scree_for_room(room_id))
				kept += visible.size()
				total += original.size()
			assert(kept > 0 and kept <= total)
			print("VISIBLE_SCREE_OK ",kept,"/",total," moved=",moved)
		if preview.wall_detail_enabled:
			assert(preview.wall_detail_texture != null and preview.wall_detail_texture.get_image().has_mipmaps())
		print("REVIEW ", enabled, " ", preview.cache_status, " rooms=", game.world.caves.size(), " profiles=", preview.room_profiles.size())
		assert(preview.blocks_active and preview.outcrops_active == (enabled or not geometry_test))
		preview.set_active(true)
		game.show()
		for id in ids:
			var room: Dictionary = game.world.caves[id]
			game.current_cave_id = id
			game.selected_cave = id
			game.unit_position = room.position
			game.zoom_level = game._analysis_zoom_for_cave(id)
			game._focus_world_position(room.position, game.zoom_level)
			for i in range(5):
				preview.sync(game)
				game.queue_redraw()
				await process_frame
			await RenderingServer.frame_post_draw
			var shot := root.get_texture().get_image()
			var path := folder if enabled else baseline
			if formation_test and enabled and id == 1 and world_seed == 134027:
				var overlay: ShaderMaterial = game._cave_lighting.material
				var lights: PackedVector2Array = overlay.get_shader_parameter("lamps")
				var bits: int = overlay.get_shader_parameter("fixture_bits")
				var checked := 0
				for anchor in game._room_3d_installed_lamps(room):
					var wall: bool = preview.is_wall_fixture(game,room,anchor)
					var sprite: Rect2 = game._room_lantern_rect(game._world_to_screen(anchor),anchor,wall)
					var center: Vector2 = sprite.position + Vector2(2.25,3.05)*game.zoom_level
					var found := false
					for i in lights.size():
						if bits & (1 << i) and lights[i].distance_to(center)<0.1: found = true
					assert(found,"Light is detached from lantern glass")
					checked += 1
				assert(checked>0)
				print("LANTERN_GLASS_OK ",checked)
			assert(shot.save_png(path.path_join("room_%02d.png" % (id + 1))) == OK)
			if enabled and formation_test and (("--air" in OS.get_cmdline_user_args() and id in [1,3,14]) or ("--lamps" in OS.get_cmdline_user_args() and id == 1)):
				if id == 1:
					var audio = game.game_audio.wall_audio
					audio.tick(game,0.01,false)
					assert(audio._wait > 7.0)
					for event in 2:
						audio._wait = 0.0
						audio.tick(game,0.01,false)
						assert(audio.playing and audio._wait > 18.0)
						assert(audio.stream == (audio._rumble if (event+audio._level_key)%2 == 0 else audio._creak))
						if audio.stream == audio._rumble:
							assert(game._tremor_room == id)
							var peak := 0.0
							var anchor: Vector2 = game.camera_offset
							for sample in 80:
								game._tick_oxide_tremor(1.0/60)
								peak = maxf(peak,game._tremor_offset.length())
								var pixel: Vector2 = game._world_to_screen(game.unit_position)
								assert(game._screen_to_world(pixel).distance_to(game.unit_position) < .001)
								assert(game.camera_offset == anchor)
								if sample in [11,34,60]:
									preview.sync(game)
									game.queue_redraw()
									game._cave_lighting.queue_redraw()
									await process_frame
									await RenderingServer.frame_post_draw
									_check_tremor_lamps(game,preview,room,sample,path)
							assert(peak > .5 and peak < 1.9 and game._tremor_offset == Vector2.ZERO)
							print("TREMOR_OK peak=",peak)
							if "--sparks" in OS.get_cmdline_user_args():
								await _benchmark_sparks(game,preview)
							assert(game._tremor_site >= 0)
							var source: Vector3 = preview.vault_dust_sites[id][game._tremor_site]
							var fall := sqrt(source.y*helper.COS_ELEVATION/36.0)
							for stage in [0.6*fall,fall+0.06,1.9792*fall+0.14,1.9792*fall+0.81]:
								game._tremor_age = 0.12+stage
								game._last_tremor_draw = game._tremor_age-0.045
								preview.sync(game)
								game.queue_redraw()
								await process_frame
								await RenderingServer.frame_post_draw
								var shot_chip := root.get_texture().get_image()
								var ratio: Vector2 = Vector2(shot_chip.get_size())/game.get_viewport_rect().size
								var foot: Vector2 = game._world_to_screen(Vector2(source.x,source.z))*ratio
								var region := Rect2i(Vector2i(foot)-Vector2i(300,360),Vector2i(600,680))
								assert(shot_chip.get_region(region).save_png(path.path_join("tremor_%03d.png"%roundi(stage*100))) == OK)
							print("TREMOR_STONES_OK ",source," fall=",fall)
						game.analysis_mode = false
						game._tick_oxide_tremor(.01)
						assert(game._tremor_room == -1)
						audio.tick(game,0.01,false)
						assert(not audio.playing and AudioServer.get_bus_index(audio._bus_name) < 0)
						game.analysis_mode = true
					print("WALL_AUDIO_SCHEDULE_OK")
				await _check_gust(game,preview,path,id)
			if enabled and formation_test and "--air" in OS.get_cmdline_user_args() and id in [1,3,14] and not preview.vault_dust_sites.get(id,[]).is_empty():
				await _check_vault_sand(game,preview,path,id)
			if formation_test and enabled and id == 3 and world_seed == 134027 and "--veins" in OS.get_cmdline_user_args():
				await _check_vein_beam(game,preview,path)
			print("ROOM ", id+1, " zoom=", game.zoom_level, " radius=", room.radius)
			if preview.foreground_enabled:
				print("FRONT ", preview.foreground_profiles[id])
				assert(preview.foreground_profiles[id].z > 0.0)
			if (facet_test or edge_test or scree_test) and id == ids[0]:
				for zoom in [2.0,8.0]:
					game.zoom_level = zoom
					game._focus_world_position(room.position,zoom)
					for frame in 4:
						preview.sync(game)
						game.queue_redraw()
						await process_frame
					await RenderingServer.frame_post_draw
					var zoom_shot := root.get_texture().get_image()
					assert(zoom_shot.save_png(path.path_join("zoom_%d.png" % int(zoom))) == OK)
					if enabled and formation_test and zoom == 8.0 and "--air" in OS.get_cmdline_user_args():
						var initial: float = game.fauna_time
						for tick in [1,3]:
							game.fauna_time = initial + tick
							preview.sync(game)
							game.queue_redraw()
							await RenderingServer.frame_post_draw
							assert(root.get_texture().get_image().save_png(path.path_join("air_%d.png" % tick)) == OK)
						game.fauna_time = initial
		if enabled and formation_test and "--crossing" in OS.get_cmdline_user_args():
			await _review_chips(game,preview,folder)
		game.current_cave_id = tunnel.a
		game.selected_cave = tunnel.a
		game.unit_position = tunnel.points[tunnel.points.size() / 2]
		game.zoom_level = 8.0
		print("TUNNEL ", tunnel.exit_a, " -> ", tunnel.exit_b, " player=", game.unit_position)
		game._focus_world_position(tunnel.points[tunnel.points.size() / 2], game.zoom_level)
		for i in range(5):
			preview.sync(game)
			game.queue_redraw()
			await process_frame
		await RenderingServer.frame_post_draw
		var gallery_dir := folder if enabled else baseline
		assert(root.get_texture().get_image().save_png(gallery_dir.path_join("gallery.png")) == OK)
		if enabled and formation_test and "--air" in OS.get_cmdline_user_args():
			var saved := [game.fauna_time,game.explorer_facing,game.flashlight_on]
			var station := 8
			var closest := INF
			for k in range(8,int(game._v56_polyline_length(tunnel.points))-4,16):
				var sample: Dictionary = game._v56_sample_polyline(tunnel.points,k)
				if sample.point.y < game.unit_position.y: continue
				var d: float = sample.point.distance_to(game.unit_position)
				if absf(d-13.0) < closest:
					closest = absf(d-13.0)
					station = k
					game.explorer_facing = game.unit_position.direction_to(sample.point)
			var phase := posmod(hash([game.world.seed,game.current_level,tunnel.id,station]),10007)*0.0001
			for tick in [35,60,90,120]:
				game.fauna_time = 8.0-phase*8.0+tick*0.01
				game.flashlight_on = tick != 120
				preview.sync(game)
				game.queue_redraw()
				await RenderingServer.frame_post_draw
				print("GALLERY_AIR ",tick," ",preview.prop_beam," ",preview.gallery_opening_radii)
				assert(root.get_texture().get_image().save_png(gallery_dir.path_join("fall_%d.png" % tick)) == OK)
			game.fauna_time = saved[0]
			game.explorer_facing = saved[1]
			game.flashlight_on = saved[2]
		assert(positions == hash([game.material_sites, game.flora_sites, game.world.corridors,game.world.walkable_mask,game.world.solid_room_rocks_v1]))
		if not enabled:
			control = preview.mesh_node.mesh
		elif not geometry_test:
			var unlit: int = ids[0] if ids[0] != game.world.entry else ids[1]
			game.world.drone_lit_rooms.erase(unlit)
			preview.sync(game)
			assert(preview.foreground_profiles[unlit].z == 0.0)
			for mat in preview.foreground_materials[unlit]:
				assert(mat.get_shader_parameter("foreground_light").z == 0.0)
			game.world.drone_lit_rooms[unlit] = true
			preview.sync(game)
			assert(preview.foreground_profiles[unlit].z > 0.0)
			print("FRONT_LIGHT_OK room=",unlit+1)
			if formation_test and "--ore" in OS.get_cmdline_user_args():
				await _review_ore(game,preview,folder,ids)
			if formation_test and "--mined" in OS.get_cmdline_user_args():
				await _review_mined(game,preview,folder)
	if formation_test and "--crossing" in OS.get_cmdline_user_args():
		if world_seed == 134027:
			await _review_traveller(game,preview,tunnel,folder)
		await _review_crossing(game, preview, tunnel, folder, world_seed == 134028)
		await _review_strip(game,preview,tunnel,folder)
		if "--collapse" in OS.get_cmdline_user_args():
			_check_collapse_audio(game,tunnel)
	game.hide()
	var cached: ArrayMesh = ResourceLoader.load(preview.mesh_cache_dir.path_join(preview.signature + ".res"), "ArrayMesh", ResourceLoader.CACHE_MODE_IGNORE)
	# Tight curves change which tiny triangles get culled. Use the same
	# arch for both wall prefixes without writing this control to disk.
	if formation_test:
		preview.formations_active = false
		preview.curve_control = true
		control = preview._generate_mesh(game.world)
		preview.curve_control = false
		preview.formations_active = true
	preview.shoulder_count = 0
	preview.build(game.world)
	var fresh: ArrayMesh = preview.mesh_node.mesh
	if formation_test:
		assert(preview.shoulder_count > 0)
		print("GALLERY_SHOULDERS_OK vertices=",preview.shoulder_count)
		var contacts: Dictionary = fresh.get_meta("gallery_contacts")
		assert(not contacts.is_empty() and contacts == cached.get_meta("gallery_contacts"))
		for index in contacts:
			var data: Dictionary = contacts[index]
			var dims: Vector2i = data.size_px
			assert(dims.x <= 768 and dims.y <= 768)
			assert(data.pixels.size() == dims.x*dims.y and data.pixels.count(0) < data.pixels.size())
			var mask: Texture2D = preview.gallery_floor_materials[index].get_shader_parameter("talus_mask")
			assert(mask != null and mask.get_image().get_data() == data.pixels)
			var link: Dictionary = game.world.corridors[index]
			var widths: Vector2 = preview.gallery_floor_materials[index].get_shader_parameter("threshold_half_widths")
			assert(widths.is_equal_approx(Vector2(link.get("width_a",link.width),link.get("width_b",link.width))*preview.GALLERY_WIDTH_SCALE*0.5))
		print("CONTACTS_OK galleries=",contacts.size())
	if scree_test or facet_test:
		if facet_test: assert(control.get_meta("room_scree") == fresh.get_meta("room_scree"))
		assert(cached.get_meta("room_scree") == fresh.get_meta("room_scree"))
		assert(preview.room_scree == fresh.get_meta("room_scree"))
		var groups := 0
		for id in preview.room_scree:
			groups += preview.room_scree[id].size()
		assert(groups > 0)
		print("SCREE_OK clusters=",groups)
	assert(cached.get_surface_count() == fresh.get_surface_count())
	if formation_test and world_seed == 134027:
		assert(preview.vault_blocks > 0)
		print("VAULT_BLOCKS_OK ",preview.vault_blocks)
	var galleries := 0
	var gallery_ledge_vertices := 0
	var front_vertices := 0
	var changed_walls := 0
	var pieces := 0
	var crowns := 0
	var changed_shells := {}
	for i in range(fresh.get_surface_count()):
		var label := fresh.surface_get_name(i)
		assert(label == cached.surface_get_name(i))
		var vertices: PackedVector3Array = fresh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
		assert(vertices == cached.surface_get_arrays(i)[Mesh.ARRAY_VERTEX], label)
		if facet_test and label.begins_with("room:") and label.ends_with(":1"):
			var old_vertices: PackedVector3Array = control.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
			if foot_test:
				if formation_test:
					var new_uv: PackedVector2Array = fresh.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV]
					var old_uv: PackedVector2Array = control.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV]
					var prefix := 0
					while prefix < old_uv.size() and old_uv[prefix].y >= 0: prefix += 1
					assert(vertices.slice(0,prefix) == old_vertices.slice(0,prefix),label)
					assert(new_uv.slice(0,prefix) == old_uv.slice(0,prefix),label)
				else:
					assert(vertices.slice(0,old_vertices.size()) == old_vertices, label)
				var added := vertices.size()-old_vertices.size()
				if crown_test: crowns += int(added/108.0)
				assert(added % (108 if ledge_test else 90) == 0, label)
				if ledge_test:
					var tags: PackedVector2Array = fresh.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV]
					var tagged := 0
					for j in range(tags.size()):
						if tags[j].y >= 0: continue
						assert(vertices[j].is_finite() and vertices[j].y > 0,label)
						tagged += 1
					assert(tagged % 108 == 0 and (finish_test or tagged == added),label)
					pieces += int(tagged/108.0)
			else:
				assert(vertices.size() == old_vertices.size())
			assert(fresh.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV] == cached.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV])
			if vertices != old_vertices: changed_walls += 1
		elif scree_test and label.begins_with("room:") and label.ends_with(":1"):
			assert(vertices.size() <= control.surface_get_arrays(i)[Mesh.ARRAY_VERTEX].size())
		elif formation_test and label.begins_with("gallery:") and not label.ends_with(":0"):
			for vertex in vertices:
				assert(vertex.is_finite(),label)
				if vertex.y < -0.01:
					assert(label.ends_with(":2") and vertex.y > -8.0,label)
					front_vertices += 1
			var shell_uv: PackedVector2Array = fresh.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV]
			assert(shell_uv == cached.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV], label)
			for j in shell_uv.size():
				if shell_uv[j].y >= 0.0: continue
				assert(label.ends_with(":2") and vertices[j].y > 0.0, label)
				gallery_ledge_vertices += 1
		elif not geometry_test:
			assert(vertices == control.surface_get_arrays(i)[Mesh.ARRAY_VERTEX], label)
		assert(fresh.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV2] == cached.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV2], label)
		if label.begins_with("gallery:") and not label.ends_with(":0"):
			var j := control.surface_find_by_name(label)
			if j < 0 or vertices != control.surface_get_arrays(j)[Mesh.ARRAY_VERTEX]:
				changed_shells[label.split(":")[1]] = true
		if label.ends_with(":0"):
			var original := control.surface_find_by_name(label)
			assert(original >= 0 and vertices == control.surface_get_arrays(original)[Mesh.ARRAY_VERTEX], label)
			if label.begins_with("gallery:"):
				galleries += 1
				if formation_test:
					var banks: PackedVector2Array = fresh.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV2]
					assert(banks.size() == vertices.size(),label)
					var low := 0.0
					var high := 0.0
					for bank in banks:
						assert(bank.is_finite() and bank.y > 0,label)
						low = minf(low,bank.x)
						high = maxf(high,bank.x)
					assert(low < 0 and high > 0,label)
	assert(galleries > 0)
	if formation_test:
		assert(front_vertices > 0)
		print("GALLERY_FRONT_OK vertices=",front_vertices)
		assert(gallery_ledge_vertices > 0 and gallery_ledge_vertices % 108 == 0)
		print("GALLERY_LEDGES_OK pieces=",int(gallery_ledge_vertices/108.0))
	if facet_test:
		if formation_test:
			assert(changed_walls > 0)
		elif vault_test:
			assert(changed_walls == 0)
		elif crown_test:
			assert(crowns > 0)
			print("CROWN_OK pieces=",crowns)
		else:
			assert(changed_walls == 0 if finish_test or (pixel_test and not ledge_test) else changed_walls > 0)
		if finish_test: assert(pieces > 0)
		if ledge_test: print("LEDGES_OK pieces=",pieces)
		print("FACETS_OK changed rooms=",changed_walls)
	assert(galleries == game.world.corridors.size())
	assert(changed_shells.is_empty() != (geometry_test or formation_test))
	var rings: Dictionary = preview.mouth_rings.duplicate(true)
	preview.outcrops_active = false
	preview.facets_active = false
	preview.foot_blocks_active = false
	preview.ledges_active = false
	preview.crown_active = false
	preview.formations_active = false
	preview.painted_scree_active = false
	preview.build(game.world)
	assert(not rings.is_empty() and rings == preview.mouth_rings)
	print("BLOCKS_OK changed tunnels=", changed_shells.size(), " identical end rings=", rings.size())
	print("GEOLOGY_OK surfaces=", fresh.get_surface_count(), " unchanged gallery floors=", galleries)
	game.queue_free()
	await process_frame
	quit()

func _benchmark_sparks(game,preview) -> void:
	var anchor: Vector2 = game._arc_anchor
	assert(anchor.is_finite() and game._arc_sounds == 3)
	var age: float = game._tremor_age
	var timings := [[],[]]
	game.spark_us = 0
	game.spark_draws = 0
	# Replay identical frames in alternating order, holding all other effects fixed.
	for enabled in [0,1,1,0,1,0,0,1]:
		game._arc_anchor = anchor if enabled else Vector2.INF
		var start := Time.get_ticks_usec()
		for i in 10:
			game._tremor_age = 0.09+posmod(hash([game._tremor_seed,anchor]),76)*0.001+i*0.015
			preview.sync(game)
			game.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			if i > 0: timings[enabled].append((now-start)*0.001)
			start = now
	for group in timings: group.sort()
	assert(game.spark_draws == 40)
	print("SPARK_BENCH median_ms off=",timings[0][18]," on=",timings[1][18]," draw_cpu_us=",float(game.spark_us)/game.spark_draws," frames_per_group=",timings[0].size())
	game._tremor_age = age
	game._arc_anchor = anchor

func _check_tremor_lamps(game,preview,room: Dictionary,sample: int,path: String) -> void:
	var overlay: ShaderMaterial = game._cave_lighting.material
	var lights: PackedVector2Array = overlay.get_shader_parameter("lamps")
	var inks: PackedColorArray = overlay.get_shader_parameter("inks")
	var checked := 0
	for anchor in game._room_3d_installed_lamps(room):
		var power: float = game._tremor_lamp_power(room.id,anchor)
		assert(game._tremor_lamp_power(room.id+1,anchor) == 1.0)
		assert(power == 1.0 if sample == 60 else power >= 0.679 and power < 0.94)
		var wall: bool = preview.is_wall_fixture(game,room,anchor)
		var rect: Rect2 = game._room_lantern_rect(game._world_to_screen(anchor),anchor,wall)
		var center: Vector2 = rect.position+Vector2(2.25,3.05)*game.zoom_level
		var matched := false
		for i in lights.size():
			if lights[i].distance_to(center) < 0.1:
				assert(absf(inks[i].a-0.68*power) < 0.001,"Glass %f, expected %f" % [inks[i].a,0.68*power])
				matched = true
		assert(matched)
		for i in preview.lamp_sent:
			var pool: Vector4 = preview.lamp_pools[i]
			if Vector2(pool.x,pool.y).distance_to(anchor) > 0.1: continue
			assert(absf(pool.w-power) < 0.03)
			checked += 1
		if anchor == game._arc_anchor:
			var image := root.get_texture().get_image()
			var scale: Vector2 = Vector2(image.get_size())/game.get_viewport_rect().size
			var crop := Rect2i(Vector2i(center*scale)-Vector2i(160,88),Vector2i(320,300))
			assert(image.get_region(crop).save_png(path.path_join("lamp_dip_%d.png"%sample)) == OK)
	assert(checked > 0)
	print("TREMOR_LAMPS_OK sample=",sample," fixtures=",checked)

func _review_mined(game,preview,folder: String) -> void:
	var saved := [game.current_cave_id,game.selected_cave,game.unit_position,game.zoom_level,game.camera_offset,game.flashlight_on]
	for id in game.material_sites:
		var site: Vector2 = game.material_sites[id]
		if game.collected_materials.has(id) or game._access_overlaps_object(site,id,22.0) or game._cave_at_position(site) != id: continue
		game.current_cave_id = id
		game.selected_cave = id
		game.unit_position = site - Vector2(26,0)
		game.flashlight_on = false
		game.zoom_level = 9.0
		game._focus_world_position(site,9.0)
		var ore: Array[Dictionary] = [{"kind":"mineral","point":site,"data":id}]
		game._collect_scenery_occlusion_targets(ore,true)
		assert(not game._scenery_occlusion_targets[0].light_from_scene)
		game.collected_materials[id] = true
		assert(not game._material_is_visible(id) and game._material_rock_is_visible(id))
		for frame in 4:
			preview.sync(game)
			game.queue_redraw()
			await process_frame
		await RenderingServer.frame_post_draw
		game._collect_scenery_occlusion_targets(ore,true)
		assert(game._scenery_occlusion_targets[0].light_from_scene)
		# Isolate each source on the same sprite with a fixed camera and floor.
		var area: Rect2 = game._mineral_sprite_rect(id)
		var mode: int = preview.portal_glow_mode
		var profile: Vector3 = preview.foreground_profiles[id]
		preview.foreground_profiles[id] = Vector3(profile.x,profile.y,0)
		var dark: Image
		var torch: Image
		preview.fixed_mouth = true
		preview.portal_glow_mode = 0
		preview.lamp_sent = 0
		preview.free_headlamp_strength = 0.0
		preview.mouth_positions = PackedVector4Array([Vector4(site.x-20,site.y,24,1)])
		preview.mouth_axes = PackedVector4Array([Vector4(1,0,site.x-20,site.y)])
		for source in ["dark","torch","mouth"]:
			preview.mouth_sent = 1 if source == "mouth" else 0
			preview.prop_beam = Vector3(1,0,90) if source == "torch" else Vector3.ZERO
			game.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var mask: Image = preview.prop_clip_texture.get_image()
			var pixel := mask.get_pixelv(Vector2i(area.get_center()*Vector2(mask.get_size())/game.get_viewport_rect().size))
			print("MINED_LIGHT ",source," ",pixel)
			assert(pixel.g > .95 and pixel.b < .05)
			assert(pixel.a < .01 if source == "dark" else pixel.a > .85)
			var frame := root.get_texture().get_image()
			var scale: Vector2 = Vector2(frame.get_size())/game.get_viewport_rect().size
			var shot := frame.get_region(Rect2i(Rect2(area.position*scale,area.size*scale).grow(20)))
			assert(shot.save_png(folder.path_join("mined_"+source+".png")) == OK)
			if source == "dark":
				dark = shot
			else:
				var diff := shot.compute_image_metrics(dark,false)
				print("MINED_PIXELS ",source," ",diff)
				assert(diff.mean > 0.005)
				if source == "torch": torch = shot
				else: assert(shot.compute_image_metrics(torch,false).mean > 0.5)
		preview.fixed_mouth = false
		preview.foreground_profiles[id] = profile
		preview.portal_glow_mode = mode
		game.collected_materials.erase(id)
		game.current_cave_id = saved[0]
		game.selected_cave = saved[1]
		game.unit_position = saved[2]
		game.zoom_level = saved[3]
		game.camera_offset = saved[4]
		game.flashlight_on = saved[5]
		preview.sync(game)
		print("MINED_LIGHT_OK room=",id+1)
		return
	assert(false,"Missing test ore")

func _review_ore(game,preview,folder: String,ids: Array) -> void:
	var original := [game.current_cave_id,game.selected_cave,game.unit_position,game.explorer_facing,game.flashlight_on,game.zoom_level,game.camera_offset]
	var entry: int = game.world.entry
	game.current_cave_id = entry
	game.selected_cave = entry
	game.unit_position = game.world.caves[entry].position
	game.zoom_level = 8.0
	var access: Vector2 = game._level_access_position(entry)
	game._focus_world_position(access,8.0)
	for frame in 5:
		preview.sync(game)
		game.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var center: Vector2 = game._world_to_screen(access)
	var rect: Rect2 = game._installed_shaft_rect(center)
	assert(game._descent_shaft_hit(center,entry))
	assert(not game._descent_shaft_hit(rect.position,entry))
	assert(root.get_texture().get_image().save_png(folder.path_join("lift.png")) == OK)
	var sign: Vector2 = game._sign_center_above(center,Vector2(90,22),true)
	assert(absf(sign.y-center.y) > 65.0*game._explorer_world_scale())
	var layer := CanvasLayer.new()
	game.add_child(layer)
	var old_descent: int = game.descent_access
	var next: int = game.current_level + 1
	var had_next: bool = game.inactive_levels.has(next)
	if not had_next: game.inactive_levels[next] = {}
	for ascending in [true,false]:
		if not ascending:
			game.unit_position = game._level_access_position(old_descent)
			game._focus_world_position(game.unit_position,8.0)
			game.current_cave_id = old_descent
			preview.sync(game)
		game._animate_lift_departure(layer,ascending)
		assert(game._lift_departure_room == (entry if ascending else old_descent))
		await create_timer(0.50).timeout
		await RenderingServer.frame_post_draw
		assert(game._lift_departure_step * (-1 if ascending else 1) > 0)
		assert(root.get_texture().get_image().save_png(folder.path_join("depart.png" if ascending else "lower.png")) == OK)
		while game._lift_departure_room >= 0: await process_frame
	if not had_next: game.inactive_levels.erase(next)
	game.current_cave_id = entry
	game.unit_position = access
	game._focus_world_position(access,8.0)
	preview.sync(game)
	layer.queue_free()
	print("CARRIAGE_OK ",rect)
	var descent: int = game.descent_access
	if descent >= 0:
		game.deployed_beacons[descent] = true
		var placed: Vector2 = game._deployed_beacon_position(descent)
		assert(placed.distance_to(game._level_access_position(descent)) >= 30.0)
		assert(game._room_3d_lamp_is_clear(placed,game.world.caves[descent],true))
		assert(game._signal_sources().has(placed))
		game.deployed_beacons.erase(descent)
		print("BEACON_CLEAR_OK ",descent," ",placed)
	for id in ids:
		if not game._material_rock_is_visible(id): continue
		var site: Vector2 = game.material_sites[id]
		if game._access_overlaps_object(site,id,22.0): continue
		game.current_cave_id = id
		game.selected_cave = id
		game.flashlight_on = true
		game.zoom_level = 8.0
		game._focus_world_position(site,8.0)
		for side in [-1,1]:
			game.unit_position = site + Vector2(26*side,0)
			game.explorer_facing = Vector2(-side,0)
			for frame in 5:
				preview.sync(game)
				game.queue_redraw()
				await process_frame
			assert(preview._prop_beam_light(site-game.unit_position) > 0.0)
			await RenderingServer.frame_post_draw
			var shot := root.get_texture().get_image()
			assert(shot.save_png(folder.path_join("ore_%d.png" % side)) == OK)
		print("ORE_BEAM_OK room=",id+1)
		game.current_cave_id = original[0]
		game.selected_cave = original[1]
		game.unit_position = original[2]
		game.explorer_facing = original[3]
		game.flashlight_on = original[4]
		game.zoom_level = original[5]
		game.camera_offset = original[6]
		return
	assert(false,"No visible ore")

func _check_arch_meshes(game) -> void:
	var checked := 0
	for name: String in game.MOUTH_SPRITE_AXES:
		if not name.begins_with("natural_open_"): continue
		var size_px: Vector2 = game._v220_mouth_texture(name).get_size()
		for style in [1,2,3]:
			var mesh: ArrayMesh = game._oxide_mouth_shading(size_px,name,style)
			assert(mesh == game._oxide_mouth_shading(size_px,name,style))
			var arrays := mesh.surface_get_arrays(0)
			var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var area := 0.0
			for i in uv.size():
				var p: Vector3 = arrays[Mesh.ARRAY_VERTEX][i]
				assert(Vector2(p.x,p.y).is_equal_approx(uv[i]*size_px))
				assert(arrays[Mesh.ARRAY_COLOR][i].a == 1.0)
			for i in range(0,indices.size(),3):
				var a := uv[indices[i]]
				var cross := (uv[indices[i+1]]-a).cross(uv[indices[i+2]]-a)
				assert(cross > 0.0,name)
				area += cross*0.5
			assert(is_equal_approx(area,1.0))
			checked += 1
	print("ARCH_MESHES_OK ",checked)

func _review_strip(game,preview,tunnel: Dictionary,folder: String) -> void:
	var sites: Array = game._gallery_light_sites(tunnel)
	assert(not sites.is_empty())
	var lamp: Dictionary = sites[sites.size()/2]
	var tunnel_index: int = game.world.corridors.find(tunnel)
	var floor_mat: ShaderMaterial = preview.gallery_floor_materials[tunnel_index]
	var walls: Array = preview.gallery_shell_materials[tunnel_index]
	assert(not walls.is_empty())
	game.gallery_lights_installed[tunnel.id] = {lamp.index:true}
	game.current_cave_id = -1
	game.flashlight_on = false
	game.zoom_level = 7.0
	game._focus_world_position(lamp.position,game.zoom_level)
	for distance in [0,12,22]:
		game.unit_position = lamp.position + lamp.direction*distance
		game._reveal_around(lamp.position,35)
		preview.sync(game)
		game.queue_redraw()
		for i in 3: await process_frame
		await RenderingServer.frame_post_draw
		assert(game._oxidized_strip != null)
		var fixture: Vector4 = floor_mat.get_shader_parameter("floor_strip")
		for wall in walls:
			assert(wall.get_shader_parameter("floor_strip") == fixture)
		assert(Vector2(fixture.x,fixture.y).is_equal_approx(lamp.position))
		assert(Vector2(fixture.z,fixture.w).normalized().is_equal_approx(lamp.direction))
		var cut: Vector4 = preview.wall_fog_materials[0].get_shader_parameter("gallery_lane")
		assert(cut.z > 0.0 and cut.w >= 5.0)
		assert(root.get_texture().get_image().save_png(folder.path_join("strip%d.png"%distance)) == OK)
	var lane: Vector4 = preview.wall_fog_materials[0].get_shader_parameter("gallery_lane")
	game.gallery_lights_installed.erase(tunnel.id)
	preview.sync(game)
	assert(preview.wall_fog_materials[0].get_shader_parameter("gallery_lane") == lane)
	assert(floor_mat.get_shader_parameter("floor_strip") == Vector4.ZERO)
	for wall in walls:
		assert(wall.get_shader_parameter("floor_strip") == Vector4.ZERO)
	game.queue_redraw()
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(folder.path_join("unlit22.png")) == OK)
	print("STRIP_OK")

# Recorregut parcial per comprovar el retall de la volta en tornar a la sala.
func _review_traveller(game,preview,tunnel: Dictionary,folder: String) -> void:
	var player: Vector2 = game.unit_position
	var direction := player.direction_to(tunnel.exit_b)
	var point := player + direction*28.0
	var original: Dictionary = game.world.get("predators_v1",{})
	var actor := {"position":point,"cave_id":tunnel.b,"travel_destination":tunnel.a,
		"biome":1,"facing":-direction,"hp":3.0,"max_hp":3.0,"windup":0.0,"alert":true}
	game.world.predators_v1 = {tunnel.b:actor}
	assert(game._cave_at_position(point) < 0 and game._segment_is_walkable(player,point,true))
	var target: Vector2 = game.defence_system.sprite_rect(game,point).get_center()
	preview.gallery_opening_radii.clear()
	assert(game.defence_system.visible_travellers(game).is_empty())
	assert(game.defence_system.enemy_at_screen(game,target).is_empty())
	for frame in 5:
		preview.sync(game)
		game.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	assert(game.defence_system.visible_travellers(game).size() == 1)
	assert(game.defence_system.enemy_at_screen(game,target) == actor)
	assert(not game.defence_system.blocks_gallery_route(game,point))
	assert(not game.defence_system.blocks_gallery_route(game,player-direction))
	actor.armor = 2
	actor.hp = 60.0
	actor.max_hp = 80.0
	actor.combat_version = game.defence_system.COMBAT_VERSION
	game.moving = true
	assert(game._try_predator_click(target))
	assert(actor.hp < 60.0 and actor.armor == 1)
	game.defence_system.shot_left = 0.28
	for frame in 3:
		game.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(folder.path_join("traveller.png")) == OK)
	actor.hp = 0.1
	game.defence_state.cooldown = 0.0
	assert(game._try_predator_click(target) and actor.hp == 0.0)
	assert(game.defence_system.predator_counts(game) == Vector2i(0,1))
	assert(game.defence_system.blocks_gallery_route(game,point))
	assert(game._try_predator_click(game.defence_system._remains_label(game,point).get_center()))
	assert(game.fauna_samples.has(actor.cave_id))
	assert(not game.defence_system.blocks_gallery_route(game,point))
	assert(not game._try_predator_click(target))
	game.fauna_samples.erase(actor.cave_id)
	game.moving = false
	game.defence_system.shot_left = 0.0
	print("TRAVELLER_SAMPLE_OK")
	game.world.predators_v1 = original
	print("TRAVELLER_ROOF_OK")

func _check_patrol_discovery(game) -> void:
	var state: Dictionary = game._level_snapshot()
	state.world = state.world.duplicate()
	state.fauna_sites = {8:Vector2.ZERO, 14:Vector2.ZERO, 0:Vector2.ZERO}
	state.analyzed_fauna = {8:true, 14:true}
	state.world.predators_v1 = {0:{"displaced_species":""}, 14:{"displaced_species":"resident"}}
	assert(game._depth_discovery_counts(state)[3] == Vector2i(2,2))
	# An old scan of a travelling animal must not replace a resident scan.
	state.analyzed_fauna = {8:true, 0:true}
	state.fauna_sites.erase(0)
	state.world.predators_v1 = {8:{"displaced_species":"resident"}}
	assert(game._depth_discovery_counts(state)[3] == Vector2i(1,2))
	var patrol := {"roam_seed":42,"displaced_species":"","hp":50}
	state.world.predators_v1 = {0:patrol}
	state.fauna_sites[0] = Vector2.ZERO
	assert(game._depth_discovery_counts(state)[3] == Vector2i(1,3))
	patrol.patrol_observed = true
	state.world.predators_v1 = {7:patrol}
	state.fauna_sites.erase(0)
	state.fauna_sites[7] = Vector2.ZERO
	assert(game._depth_discovery_counts(state)[3] == Vector2i(2,3))
	patrol.hp = 0
	assert(game._depth_discovery_counts(state)[3] == Vector2i(2,3))
	# A kill in transit also resolves a resident slot that the body
	# permanently blocks, even when the player never used the scanner.
	patrol.patrol_observed = false
	patrol.displaced_species = "resident"
	patrol.travel_destination = 7
	state.world.predators_v1 = {14:patrol}
	state.fauna_sites.erase(7)
	assert(game._depth_discovery_counts(state)[3] == Vector2i(3,3))
	assert(not state.analyzed_fauna.has(14))
	print("PATROL_DISCOVERY_OK")

func _check_collapse_audio(game, tunnel: Dictionary) -> void:
	game.game_audio.set_enabled(true)
	game.rockfall_cooldown = 0.0
	game.unit_position = tunnel.points[tunnel.points.size()/2]
	var player: AudioStreamPlayer = game.game_audio.collapse_player
	assert(not player.playing)
	assert(game._warn_of_rockfall(tunnel.id,true))
	assert(player.playing and player.stream.get_length() >= 5.0)
	assert(game.rockfall_corridor_id == tunnel.id)
	assert(not game._warn_of_rockfall(tunnel.id,true))
	game.game_audio.set_enabled(false)
	assert(not player.playing)
	game.game_audio.play_tunnel_collapse(0.0)
	assert(not player.playing)
	print("TUNNEL_COLLAPSE_AUDIO_OK")

func _review_chips(game,preview,folder: String) -> void:
	for id in preview.room_scree:
		for group in preview.scree_groups(id):
			for stone: Vector4 in group:
				if stone.z > 3.8: continue
				var start := Vector2(stone.x,stone.y)
				var axis := start.direction_to(game.world.caves[id].position)
				preview.kick_chip(start,axis,1.0,true,id)
				if preview.rolling_chips.is_empty(): continue
				var roll: Dictionary = preview.rolling_chips.front()
				assert(roll.point == start)
				game.current_cave_id = id
				game.selected_cave = id
				game.unit_position = start-axis*6.0
				game.zoom_level = 7.0
				game._focus_world_position(start,7.0)
				var crops: Array[Image] = []
				for frame in 3:
					if frame == 1:
						preview.tick_chips(roll.duration*0.2)
						assert(roll.lift > 0 and roll.angle != 0 and roll.point != start)
					if frame == 2:
						preview.tick_chips(1.0)
						assert(preview.rolling_chips.is_empty() and roll.lift == 0 and roll.point.is_equal_approx(roll.end))
					preview.sync(game)
					game.queue_redraw()
					await process_frame
					await RenderingServer.frame_post_draw
					var center: Vector2 = root.get_final_transform()*game._world_to_screen(start)
					var crop := root.get_texture().get_image().get_region(Rect2i(Vector2i(center)-Vector2i(240,290),Vector2i(480,410)))
					crops.append(crop)
				var changed := 0
				for y in range(245,300,2):
					for x in range(210,270,2):
						if absf(crops[0].get_pixel(x,y).r-crops[2].get_pixel(x,y).r)>0.06: changed += 1
				if changed < 10: continue
				for frame in 3:
					assert(crops[frame].save_png(folder.path_join("chip%d.png"%frame)) == OK)
				print("CHIP_OK room=",id+1," travel=",start.distance_to(roll.end))
				return
	assert(false,"No loose stone could move")

func _review_crossing(game, preview, tunnel: Dictionary, folder: String, reverse_end: bool) -> void:
	var room: int = tunnel.b if reverse_end else tunnel.a
	var mouth: Vector2 = tunnel.exit_b if reverse_end else tunnel.exit_a
	var heading := mouth.direction_to(tunnel.points[tunnel.points.size()/2])
	var openings: Array[Dictionary] = [tunnel]
	game.unit_position = mouth
	assert(game._oxide_dust_rooms(room,openings)[room] == 1.0)
	assert(game._oxide_dust_rooms(-1,openings)[room] == 1.0)
	game.unit_position += heading*12.0
	var amount: float = game._oxide_dust_rooms(-1,openings)[room]
	assert(amount > 0.0 and amount < 1.0)
	game.unit_position += heading*14.0
	assert(not game._oxide_dust_rooms(-1,openings).has(room))
	print("DUST_PASSAGE_OK")
	game.current_cave_id = room
	game.selected_cave = room
	game.zoom_level = 7.0
	game._focus_world_position(mouth, game.zoom_level)
	game.dev_mode = false
	game.flashlight_on = true
	game.explored_caves.clear()
	game.explored_caves[room] = true
	game.revealed_mask.fill(0)
	game._reveal_entire_room(game.world.caves[room])
	game.walked_gallery_spans.clear()
	game.completed_gallery_traces.clear()
	game.unit_position = mouth - heading*48
	for returning in [false,true]:
		game.sprinting = returning and "--sprint" in OS.get_cmdline_user_args()
		var dt := 0.05*0.30/0.65 if game.sprinting else 0.05
		for step in (range(29,-21,-1) if returning else range(-48,31)):
			var prev: Vector2 = game.unit_position
			game.unit_position = mouth + heading*step
			game._tick_boot_dust(dt)
			game._tick_movement_step(prev,game.unit_position,prev.distance_to(game.unit_position))
			game.gait.tick(dt,game.sprinting)
			game.fauna_time += dt
			game._record_gallery_step(prev,game.unit_position)
			game._reveal_around(game.unit_position,5)
			var known := hash([game.revealed_mask,game.walked_gallery_spans,game.completed_gallery_traces])
			preview.sync(game)
			game.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			assert(known == hash([game.revealed_mask,game.walked_gallery_spans,game.completed_gallery_traces]))
			if step in [-20,-4,0,4,10,20]:
				if not returning:
					var wind: Vector2 = game.game_audio.gallery_wind.sample_wind(game)
					print("WIND_PASSAGE step=",step," level=",wind.x," pan=",wind.y)
					if step == 0: assert(wind.x >= 0.71)
				var path := folder.path_join(("run%d.png" if game.sprinting else ("back%d.png" if returning else "fog%d.png")) % step)
				assert(root.get_texture().get_image().save_png(path) == OK)
			if returning and step == 4:
				var initial_zoom: float = game.zoom_level
				for zoom in [2.0,4.0,initial_zoom]:
					game.zoom_level = zoom
					game._focus_world_position(mouth,zoom)
					for frame in 2:
						preview.sync(game)
						game.queue_redraw()
						await process_frame
						await RenderingServer.frame_post_draw
					var protected := false
					for target in game._scenery_occlusion_targets:
						if target.get("protect_mouth_foreground",false) and target.get("screen_foot",Vector2.INF).distance_to(game._world_to_screen(game.unit_position)) < 0.1:
							assert(not target.reveal_behind_wall)
							protected = true
					assert(protected)
					var shot := root.get_texture().get_image()
					assert(shot.save_png(folder.path_join("crossing_%d.png" % int(zoom))) == OK)
				print("EXPLORER_CUT_OK")
	if game.sprinting:
		assert(game.gait.sprint == 1.0)
		print("SPRINT_CROSSING_OK")
		game.sprinting = false
	var tracks: MultiMesh = preview.track_batch
	assert(tracks != null and tracks.visible_instance_count > 0)
	assert(tracks.visible_instance_count <= game._boot_tracks.size())
	assert(tracks.use_custom_data)
	assert(tracks.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() > 0)
	for i in tracks.visible_instance_count:
		var pose := tracks.get_instance_transform(i)
		var ground := tracks.get_instance_custom_data(i)
		var point := Vector2(pose.origin.x,pose.origin.z)+Vector2(ground.r-0.5,ground.g-0.5)*8.0
		assert(game._boot_tracks.any(func(t): return t.pos.distance_to(point) < 0.04), "Ground %s data %s pose %s" % [point,ground,pose.origin])
		assert(ground.b >= 0 and ground.b <= 1 and ground.a > 0 and ground.a <= 1)
		assert(pose.origin.y > 0.0 and pose.origin.y < 1.9)
		assert(is_equal_approx(absf(pose.basis.determinant()),1.0))
	assert(game._boot_dust.any(func(p): return p.has("step_link")))
	game._tick_boot_dust(1.3)
	assert(not game._boot_dust.any(func(p): return p.has("step_link")))
	assert(not game._boot_tracks.is_empty())
	var samples := PackedFloat32Array()
	for track in game._boot_tracks:
		var dust: float = preview.step_sediment(track.pos,track.room,track.link)
		assert(dust >= 0 and dust <= 1)
		samples.append(dust)
	samples.sort()
	assert(samples[-1] > samples[0])
	print("SEDIMENT_OK ",samples[0]," .. ",samples[-1])
	for running in [false,true]:
		var before: int = game._boot_dust.size()
		game._spawn_step_dust(game.unit_position,heading,1.0,running,room,-1,0.0)
		assert(game._boot_dust.size()-before == (5 if running else 3))
		var rock: Dictionary = game._boot_dust.back()
		game._tick_boot_dust(1.3)
		before = game._boot_dust.size()
		game._spawn_step_dust(game.unit_position,heading,1.0,running,room,-1,1.0)
		var loose: Dictionary = game._boot_dust[before+(4 if running else 2)]
		assert(loose.life > rock.life and loose.lift > rock.lift and loose.opacity > rock.opacity)
		assert(game._boot_dust.size()-before == (10 if running else 6))
		for p in game._boot_dust.slice(before):
			assert(game._step_dust_position(p,0.0) == p.point)
			if p.grain:
				assert(p.curl == Vector2.ZERO)
			else:
				assert(p.curl.length() > rock.curl.length())
				var sample: Dictionary = p.duplicate()
				sample.age = sample.life*0.3
				var offset: Vector2 = game._step_dust_position(sample,0.3)-p.point-p.velocity*((1.0-exp(-3.2*sample.age))/3.2)
				assert(offset.length() > 1.0 and p.curl.cross(offset)*p.side < 0.0)
			assert(p.velocity.dot(heading) < 0 and p.lift > 0)
			assert(p.step_room == room and p.step_link == -1)
		game._tick_boot_dust(0.5)
		assert(game._boot_dust.any(func(p): return p.has("step_link") and not p.grain))
		assert(not game._boot_dust.any(func(p): return p.has("step_link") and p.grain))
		game._tick_boot_dust(0.8)
	print("STEP_DUST_OK")
	game._tick_boot_dust(19.0)
	preview.sync(game)
	assert(game._boot_tracks.is_empty() and tracks.visible_instance_count == 0)
	print("TRACK_DEPTH_AND_FADE_OK")
	print("CROSSING_OK room=",room)
