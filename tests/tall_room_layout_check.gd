extends SceneTree
func _initialize() -> void:
	call_deferred("check")
func check() -> void:
	var source := {"inner":PackedVector2Array([Vector2(-10,-10),Vector2(10,-10),Vector2(10,10),Vector2(-10,10)]),"outer":PackedVector2Array([Vector2(-12,-12),Vector2(12,-12),Vector2(12,12),Vector2(-12,12)]),"heights":PackedFloat32Array([20,20,3,3]),"height":20.0,"lower":PackedFloat32Array([0,0,0,0])}
	var enlarged := preload("res://scripts/portal_wall_pilot.gd").enlarge_rear_walls(source)
	assert(enlarged.inner == source.inner and enlarged.lower == source.lower)
	for i in range(4):
		var factor := 2.0 if i < 2 else 1.0
		assert(enlarged.heights[i] == source.heights[i] * factor)
		assert(enlarged.outer[i].is_equal_approx(source.inner[i] + (source.outer[i]-source.inner[i])*factor))
	change_scene_to_file("res://scenes/test_five_procedural_rooms.tscn")
	for i in range(30): await process_frame
	var scene = current_scene
	assert(not scene._mouth_light_is_known(-999))
	scene.walked_gallery_spans[-999] = [Vector2.ZERO,Vector2.ONE]
	assert(scene._mouth_light_is_known(-999))
	scene.walked_gallery_spans.erase(-999)
	var original_zoom: float = scene.zoom_level
	for test_zoom in [0.5,2.0,4.0,6.0,8.0,9.0]:
		scene.zoom_level = test_zoom
		assert(is_equal_approx(scene._explorer_world_scale()/test_zoom,0.28))
	scene.zoom_level = original_zoom
	assert(scene._procedural_test_room_order.size() == 5)
	for id in scene._procedural_test_room_order:
		var cave: Dictionary = scene.world.caves[id]
		var lamps: Array = scene._room_lamp_locations(cave)
		assert(lamps.size() > 0 and lamps.size() <= scene._room_lamp_target(cave))
		for i in range(lamps.size()):
			assert(lamps[i] != cave.position)
			assert(not scene._lamp_blocks_mouth(lamps[i],cave))
			assert(scene._point_inside_cave_id(lamps[i],id))
			for j in range(i): assert(lamps[i].distance_to(lamps[j]) >= 14.0)
		var data: Dictionary = scene._ensure_joined_room_wall(cave)
		assert(data.ceiling_teeth_pilot and not data.stalactites.is_empty())
		var view := preload("res://scripts/portal_wall_pilot.gd").create(data)
		for child in view.get_children():
			if not child is MeshInstance3D: continue
			var arrays: Array = child.mesh.surface_get_arrays(0)
			for vertex in arrays[Mesh.ARRAY_VERTEX]: assert(vertex.is_finite())
			for normal in arrays[Mesh.ARRAY_NORMAL]: assert(normal.is_finite())
		view.free()
		assert(data.stalactites.size()<=16)
		assert(data.stalactites==preload("res://scripts/portal_wall_pilot.gd").pilot_ceiling_teeth(data,data.ceiling_seed))
		assert(data.entrance_glows.size() == data.sockets.size())
		if int(scene._procedural_test_room_number[id]) == 4: assert(lamps.size() == 1)
		for stone in data.rubble:
			var atlas_region: Rect2 = preload("res://scripts/cave_rubble.gd").regions()[int(stone.variant)]
			var size := Vector2(stone.width,float(stone.width)*atlas_region.size.y/atlas_region.size.x)
			var rect := Rect2(scene._render_project_delta(stone.center)-size*Vector2(0.5,0.89),size)
			for lamp in lamps:
				var foot: Vector2 = scene._render_project_delta(scene._procedural_test_floor_point(lamp)-scene._procedural_test_floor_point(cave.position))
				assert(not rect.intersects(Rect2(foot-Vector2(4,15),Vector2(8,18)).grow(3.0)))
		var props: Array = []
		for collection in ["solid_room_rocks_v1","ambience_v1"]:
			for item in scene.world.get(collection,[]):
				if int(item.cave_id) == int(id): props.append(item)
		for i in range(props.size()):
			for j in range(i):
				assert(not preload("res://scripts/prop_spacing.gd").overlaps(scene._procedural_test_floor_point(props[i].position),Vector2(26,30),scene._procedural_test_floor_point(props[j].position),Vector2(26,30),0.0))
		assert(data.roof.size() == data.inner.size())
		for i in range(data.roof.size()):
			var lip: Dictionary = data.roof[i]
			assert(Vector2(lip.point).is_finite())
			assert(lip.depth <= Vector2(data.inner[i]).length()*0.32+0.001)
		if int(scene._procedural_test_room_number[id]) == 5:
			var northwest := false
			for lamp in lamps:
				if lamp.x<cave.position.x and lamp.y<cave.position.y: northwest = true
			assert(northwest,"Sala05 needs a clear northwest lamp")
			assert(data.stalactites.size() >= 5 and data.stalactites.size() <= 15)
			var clusters := {}
			for tooth in data.stalactites: clusters[tooth.cluster] = int(clusters.get(tooth.cluster,0))+1
			assert(clusters.size()>=2)
			for count in clusters.values(): assert(count>=2 and count<=5)
			assert(data.stalactites == preload("res://scripts/portal_wall_pilot.gd").pilot_ceiling_teeth(data,data.ceiling_seed))
			for tooth in data.stalactites:
				assert(tooth.root.is_finite() and tooth.root.y-tooth.length > tooth.floor+3.0)
				var section: int = tooth.section
				var next: int = (section+1)%data.inner.size()
				var base := lerpf(lerpf(data.heights[section],data.heights[next],tooth.span_t),lerpf(data.roof[section].bottom,data.roof[next].bottom,tooth.span_t),tooth.depth_t)
				if data.get("oxide_polish",false):
					# Root embedded in the curved underside, not the old flat
					# sheet spanning the outer crown. Allow the span interpolation.
					var belly := sin(PI*float(tooth.depth_t))*(1.1+0.35*sin(tooth.root.x*0.075+tooth.root.z*0.045))
					assert(absf(tooth.root.y-(base-belly+0.35))<0.03)
				else: assert(is_equal_approx(tooth.root.y,base+0.35))
			var lengths: Array = data.stalactites.map(func(tooth): return tooth.length)
			assert(lengths.max()-lengths.min() > 8.0)
			var depths: Array = data.stalactites.map(func(tooth): return tooth.depth_t)
			assert(depths.max()-depths.min() > 0.05)
			var south := false
			for lamp in lamps:
				if lamp.y > cave.position.y: south = true
			assert(south)
		assert(data.rear_extra_fraction > 0.0)
		assert(not Geometry2D.triangulate_polygon(data.outer).is_empty())
		print("ROOM_LAYOUT room=",id," lamps=",lamps.size()," extra_thickness=",data.rear_extra_fraction)
	print("TALL_ROOM_LAYOUT_OK: valid walls, size-dependent lights, mouth approaches clear, no centre fallback")
	assert(scene._gallery_roof_hides_fixtures())
	var original_position: Vector2 = scene.unit_position
	scene.unit_position = scene.world.corridors[0].points[scene.world.corridors[0].points.size()/2]
	assert(scene._gallery_roof_hides_fixtures(),"Entering a tunnel must not reveal fixtures above its roof")
	scene.unit_position = original_position
	quit()
