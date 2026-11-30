extends SceneTree
func _initialize() -> void:
	call_deferred("check")
func check() -> void:
	change_scene_to_file("res://scenes/test_five_procedural_rooms.tscn")
	for i in range(30): await process_frame
	var scene = current_scene
	scene.set_process(false)
	scene._procedural_gallery_test=false
	scene._joined_room_wall_data.clear()
	var before := hash([scene.world.caves,scene.world.corridors,scene.revealed_mask,scene.discovered_exits])
	var sealed := preload("res://scripts/portal_wall_pilot.gd").room_geometry(PackedVector2Array([Vector2(-40,-30),Vector2(40,-30),Vector2(40,30),Vector2(-40,30)]),[],5.0,12)
	assert(sealed.portal_count==0 and sealed.sockets.is_empty())
	for height in sealed.lower: assert(height==0.0)
	for id in scene._procedural_test_room_order:
		var cave: Dictionary = scene.world.caves[id]
		var data: Dictionary = scene._ensure_joined_room_wall(cave)
		assert(not data.roof.is_empty() and data.biome_profile==scene._biome_at_depth(scene.current_level))
		assert(not data.sockets.is_empty())
		for socket in data.sockets:
			var corridor: Dictionary = scene._corridor_by_id(socket.corridor_id)
			var mouth: Vector2 = corridor.exit_a if int(corridor.a)==int(id) else corridor.exit_b
			assert(Vector2(socket.center).is_equal_approx(mouth-Vector2(cave.position)))
		# All biome materials can consume exactly the same logical shell.
		for biome in [1,4,7,10,13,16,19,20]:
			var styled := data.duplicate(false)
			styled.biome_profile=biome
			var view := preload("res://scripts/portal_wall_pilot.gd").create(styled,0)
			var material: ShaderMaterial = (view.get_child(0) as MeshInstance3D).material_override
			assert(material.get_shader_parameter("neutral_rock")== (biome!=1))
			view.free()
	assert(before==hash([scene.world.caves,scene.world.corridors,scene.revealed_mask,scene.discovered_exits]))
	# Exercise the actual campaign branch inside a known gallery, not just
	# the fixture's special cover path. Its shell must begin at the mouth.
	var checked_gallery := false
	for corridor in scene.world.corridors:
		if not scene.completed_gallery_traces.has(corridor.id): continue
		var length := 0.0
		for i in range(1,corridor.points.size()): length+=corridor.points[i-1].distance_to(corridor.points[i])
		var middle: Vector2 = scene._v56_sample_polyline(corridor.points,length*0.5).point
		if scene._cave_at_position(middle)>=0: continue
		scene.unit_position=middle
		scene.current_cave_id=-1
		scene.queue_redraw()
		for i in range(8): await process_frame
		var key := "campaign_cover_%d_0" % int(corridor.id)
		assert(scene._joined_room_wall_data.has(key))
		var cover: Dictionary = scene._joined_room_wall_data[key]
		assert(cover.base.oxide_polish and cover.base.biome_profile==1)
		assert(Vector2(cover.origin).distance_to(corridor.exit_a)<0.1)
		assert(before==hash([scene.world.caves,scene.world.corridors,scene.revealed_mask,scene.discovered_exits]))
		var old_spans = scene.walked_gallery_spans[corridor.id]
		scene.completed_gallery_traces.erase(corridor.id)
		var trace := PackedVector2Array()
		var walked := 0.0
		for i in range(corridor.points.size()):
			if i>0: walked+=corridor.points[i-1].distance_to(corridor.points[i])
			if walked>=length*0.5: break
			trace.append(corridor.points[i])
		trace.append(middle)
		scene.walked_gallery_spans[corridor.id]=[trace]
		scene.queue_redraw()
		for i in range(8): await process_frame
		var partial: Dictionary = scene._joined_room_wall_data[key]
		assert(float(partial.length)<float(cover.length))
		assert(before==hash([scene.world.caves,scene.world.corridors,scene.revealed_mask,scene.discovered_exits]))
		scene.walked_gallery_spans[corridor.id]=old_spans
		scene.completed_gallery_traces[corridor.id]=true
		checked_gallery=true
		break
	assert(checked_gallery)
	print("CAMPAIGN_GALLERY_STYLE_OK: full/partial known spans, mouth-clipped shell, oxide material, unchanged world/discovery")
	print("CAMPAIGN_ROOM_STYLE_OK: production projection, exact sockets, 5 rooms x 8 materials, unchanged world/discovery")
	quit()
