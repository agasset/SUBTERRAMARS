extends SceneTree
## Actual main scene and a full generated level; no five-room fixture or profile IO.
const MainScene = preload("res://scenes/main.tscn")
const Store = preload("res://scripts/local_save_store.gd")
func _initialize() -> void:
	call_deferred("check")
func profile_signature() -> Dictionary:
	var result := {}
	for filename in DirAccess.get_files_at(Store.DIRECTORY):
		result[filename]=hash(FileAccess.get_file_as_bytes(Store.DIRECTORY.path_join(filename)))
	return result
func check() -> void:
	# A separately running user game may legitimately autosave during QA.
	# Keep the strict file fingerprint check for standalone runs; the live
	# case still asserts this scene's write guard without touching that game.
	var check_profiles := not OS.get_cmdline_user_args().has("--live-game-running")
	var profiles_before := profile_signature()
	var scene = MainScene.instantiate()
	scene._isolated_campaign_preview=true
	scene.seed_value=134050
	root.add_child(scene)
	current_scene=scene
	for i in range(3000):
		if not scene.world.is_empty() and not scene._generation_busy: break
		await process_frame
	assert(not scene.world.is_empty() and not scene._generation_busy)
	scene.set_process(false)
	assert(not scene._procedural_gallery_test and scene._procedural_test_room_order.is_empty())
	assert(scene.PROCEDURAL_CAVE_RENDERING_ENABLED and not scene._cave_visual_diagnostics_enabled())
	assert(scene.world.caves.size()>=20 and scene.world.caves.size()<=40)
	scene._descend_to_level_one()
	scene._ensure_solid_room_rocks()
	scene.discovery_dialog.hide()
	scene.achievement_toast.hide()
	var before := hash([scene.world,scene.revealed_mask,scene.discovered_exits,scene.walked_gallery_spans,scene.flora_samples,scene.fauna_samples])
	var data: Dictionary = scene._ensure_joined_room_wall(scene.world.caves[scene.selected_cave])
	assert(data.oxide_polish and data.biome_profile==1 and not data.roof.is_empty())
	assert(data.stalactites.size()<=16)
	scene.queue_redraw()
	for i in range(15): await process_frame
	assert(before==hash([scene.world,scene.revealed_mask,scene.discovered_exits,scene.walked_gallery_spans,scene.flora_samples,scene.fauna_samples]))
	assert(scene._v34_environment_queue.is_empty() and scene._v34_environment_pending.is_empty() and scene._v34_environment_thread==null,"Oxidized room objects must be ready from the first draw")
	assert(not scene._save_active_profile())
	if check_profiles: assert(profiles_before==profile_signature())
	print("MAIN_CAMPAIGN_OXIDE_OK: real main scene, ",scene.world.caves.size()," generated caves, shared oxide renderer, no fixture/debug labels, unchanged world/discovery; isolated profile writes disabled")
	# Regression: a completed gallery must be painted while the explorer
	# remains IN a room, including old saves without separate walked spans.
	var corridor: Dictionary = {}
	for candidate in scene.world.corridors:
		if int(candidate.a)==int(scene.world.entry) or int(candidate.b)==int(scene.world.entry):
			corridor=candidate
			break
	assert(not corridor.is_empty())
	var neighbor: int = corridor.b if int(corridor.a)==int(scene.world.entry) else corridor.a
	scene.explored_caves[neighbor]=true
	scene.visited_caves[neighbor]=true
	scene._reveal_entire_room(scene.world.caves[neighbor])
	scene.completed_gallery_traces[corridor.id]=true
	scene.walked_gallery_spans.erase(corridor.id)
	scene.discovered_exits[scene._exit_key(int(corridor.a),int(corridor.id))]=true
	scene.discovered_exits[scene._exit_key(int(corridor.b),int(corridor.id))]=true
	var focus: Vector2 = (Vector2(corridor.exit_a)+Vector2(corridor.exit_b))*0.5
	scene._focus_world_position(focus,2.0)
	before=hash([scene.world,scene.revealed_mask,scene.discovered_exits,scene.walked_gallery_spans,scene.completed_gallery_traces,scene.unit_position])
	scene.queue_redraw()
	for i in range(12): await process_frame
	var key := "campaign_cover_%d_0" % int(corridor.id)
	var view_key := Vector2i(int(corridor.id)+300000,0)
	assert(scene._cave_at_position(scene.unit_position)>=0)
	assert(scene._joined_room_wall_data.has(key) and scene._joined_room_wall_views.has(view_key))
	assert(scene._campaign_visible_gallery_covers.size()==1)
	# Remote discovery must not evict the already painted room or roof.
	var room_view_key:=Vector2i(int(scene.world.entry),0)
	var room_instance: int=scene._joined_room_wall_views[room_view_key].get_instance_id()
	for remote in scene.world.corridors:
		if int(remote.a) in [int(scene.world.entry),neighbor] or int(remote.b) in [int(scene.world.entry),neighbor]: continue
		var exit_key: String=scene._exit_key(int(remote.a),int(remote.id))
		var was_known: bool=scene.discovered_exits.has(exit_key)
		scene.discovered_exits[exit_key]=true
		scene._ensure_joined_room_wall(scene.world.caves[scene.world.entry])
		assert(scene._joined_room_wall_views[room_view_key].get_instance_id()==room_instance)
		if not was_known: scene.discovered_exits.erase(exit_key)
		break
	var full_key: String="campaign_full_cover_%d" % int(corridor.id)
	assert(scene._campaign_visible_room_ids.size()>=2,"Campaign tunnel depth must include visible discovered room walls")
	assert(scene._joined_room_wall_data[full_key].occluders.size()>=2,"Both gallery endpoint rooms must occlude its roof")
	for occluder in scene._joined_room_wall_data[full_key].occluders:
		assert(int(occluder.room_id) in scene._campaign_visible_room_ids,"Only discovered visible rooms may be baked into a gallery roof")
	for socket in scene._joined_room_wall_data[full_key].beam_sockets:
		assert(socket.has("profile") and socket.profile.size()>=5,"Production collar must use the rendered room aperture profile")
	var cover: Dictionary = scene._joined_room_wall_data[key]
	var instance_id: int = scene._joined_room_wall_views[view_key].get_instance_id()
	scene.queue_redraw()
	for i in range(5): await process_frame
	assert(scene._joined_room_wall_views[view_key].get_instance_id()==instance_id)
	assert(before==hash([scene.world,scene.revealed_mask,scene.discovered_exits,scene.walked_gallery_spans,scene.completed_gallery_traces,scene.unit_position]))
	# Partial known path must keep its own shorter shell, never grow to
	# the unseen end merely because both connected rooms are scanned.
	var length := 0.0
	for i in range(1,corridor.points.size()): length+=corridor.points[i-1].distance_to(corridor.points[i])
	var trace := PackedVector2Array([corridor.points[0]])
	var walked := 0.0
	for i in range(1,corridor.points.size()):
		walked+=corridor.points[i-1].distance_to(corridor.points[i])
		if walked>=length*0.5: break
		trace.append(corridor.points[i])
	trace.append(scene._v56_sample_polyline(corridor.points,length*0.5).point)
	scene.completed_gallery_traces.erase(corridor.id)
	scene.walked_gallery_spans[corridor.id]=[trace]
	before=hash([scene.world,scene.revealed_mask,scene.walked_gallery_spans,scene.completed_gallery_traces,scene.unit_position])
	scene.queue_redraw()
	for i in range(10): await process_frame
	assert(float(scene._joined_room_wall_data[key].length)<float(cover.length))
	assert(scene._joined_room_wall_views[view_key].get_instance_id()==instance_id)
	assert(not scene._joined_room_wall_data[key].clip.is_empty())
	assert(before==hash([scene.world,scene.revealed_mask,scene.walked_gallery_spans,scene.completed_gallery_traces,scene.unit_position]))
	scene._focus_world_position(Vector2(-1000,-1000),2.0)
	scene.queue_redraw()
	for i in range(6): await process_frame
	assert(not scene._joined_room_wall_views.has(view_key))
	assert(scene._campaign_visible_gallery_covers.is_empty())
	assert(before==hash([scene.world,scene.revealed_mask,scene.walked_gallery_spans,scene.completed_gallery_traces,scene.unit_position]))
	if check_profiles: assert(profiles_before==profile_signature())
	print("MAIN_GALLERY_FROM_ROOM_OK: full/partial known roofs visible from room, legacy completion, viewport reuse/offscreen release, unknown paths absent, isolated profile writes disabled")
	if OS.get_cmdline_user_args().has("--visual"):
		scene.completed_gallery_traces[corridor.id]=true
		scene.walked_gallery_spans.erase(corridor.id)
		scene._focus_world_position(focus,2.0)
		scene.queue_redraw()
		if OS.get_cmdline_user_args().has("--raw-roof"):
			for child in scene.get_children():
				if child.get_script()==preload("res://scripts/cave_lighting.gd"): child.hide()
		return
	quit()
