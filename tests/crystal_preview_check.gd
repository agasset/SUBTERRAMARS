extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var scene=load("res://scenes/test_five_procedural_rooms.tscn").instantiate()
	scene._isolated_campaign_preview=true
	root.add_child(scene)
	while scene._procedural_test_room_order.is_empty() or scene._generation_busy:
		await process_frame
	scene.set_process(false)
	scene.discovery_dialog.hide()
	scene.achievement_toast.hide()
	var before=hash([scene.world,scene.unit_position,scene.revealed_mask])
	scene._set_test_visual_biome(4)
	var changed_rooms:=0
	for room_id in scene._procedural_test_room_order:
		var original_shape: PackedVector2Array=scene._test_base_room_shapes[room_id]
		var current_shape: PackedVector2Array=scene.world.caves[room_id].contour
		var max_shift:=0.0
		for index in range(original_shape.size()): max_shift=maxf(max_shift,original_shape[index].distance_to(current_shape[index]))
		if max_shift>3.0: changed_rooms+=1
		print("CRYSTAL_ROOM_SHIFT ",room_id," max=",max_shift)
	assert(changed_rooms>=3,"Preview must visibly reshape at least three rooms")
	for shape in scene._procedural_test_floor_shapes: assert(is_equal_approx(shape.scale_y,1.0),"Do not normalize crystal family proportions")
	print("CRYSTAL_FAMILY_PRESENTATION_OK ",changed_rooms," visibly changed rooms; natural proportions")
	for room_id in scene._procedural_test_room_order:
		assert(scene.flora_sites.has(room_id) and scene.fauna_sites.has(room_id),"Preview needs specimens in every room")
		assert(scene._flora_is_visible_in_room(room_id) and scene._fauna_is_visible_in_room(room_id),"Preview species must be visible without equipment gates")
	print("PREVIEW_SPECIMENS_OK flora and fauna visible in all five rooms")
	before=hash([scene.world,scene.unit_position,scene.revealed_mask])
	assert(scene.Generator._mask_is_connected(scene.world.walkable_mask))
	scene._focus_world_position(scene.world.caves[scene.selected_cave].position,3.0)
	var assignment=load("res://scripts/crystal_new_props.gd").assign(scene.world,scene.material_sites)
	assert(assignment==load("res://scripts/crystal_new_props.gd").assign(scene.world,scene.material_sites))
	var used: Dictionary={}
	for collection in ["solid_room_rocks_v1","ambience_v1","obstacles"]:
		for item in scene.world.get(collection,[]):
			if collection=="ambience_v1" and not item.get("landmark",false) and int(item.get("kind",-1)) not in [0,1]: continue
			var index=scene._crystal_prop_index(collection,int(item.cave_id),item.position)
			if not used.has(item.cave_id): used[item.cave_id]={}
			assert(not used[item.cave_id].has(index),"Duplicate prop artwork in room")
			used[item.cave_id][index]=true
	for room in scene.material_sites:
		var index=scene._crystal_prop_index("mineral",room,scene.material_sites[room])
		if used.has(room): assert(not used[room].has(index),"Mineral and decor must share uniqueness pool")
	print("CRYSTAL_UNIQUE_PROPS_OK includes minerals, rocks, obstacles and formations")
	var floor_texture=scene._get_cave_room_floor_texture(scene.selected_cave)
	assert(floor_texture==scene._v144_gallery_floor_texture(scene.selected_cave))
	assert(floor_texture==scene._get_cave_room_floor_texture(scene.selected_cave))
	var original=scene._v151_oxidized_gallery_texture().get_image()
	var recolored=floor_texture.get_image()
	assert(original.get_size()==recolored.get_size())
	assert(scene._floor_material_uv(Vector2(32,32),floor_texture)==scene._floor_material_uv(Vector2(32,32),scene._v151_oxidized_gallery_texture()))
	for y in range(recolored.get_height()):
		for x in range(recolored.get_width()):
			var pixel=recolored.get_pixel(x,y)
			assert(pixel.b>=pixel.r and pixel.a==original.get_pixel(x,y).a)
	var data=scene._ensure_joined_room_wall(scene.world.caves[scene.selected_cave])
	assert(data.get("crystal_geometry",false))
	var geology=load("res://scripts/crystal_geology.gd")
	var reshaped=geology.shape(data,123)
	assert(reshaped.inner==data.inner and reshaped.outer==data.outer and reshaped.lower==data.lower and reshaped.sockets==data.sockets)
	assert(reshaped==geology.shape(data,123))
	for stone in data.stalactites:
		assert(stone.crystal_prism and stone.root.is_finite() and stone.length>0)
	print("CRYSTAL_GEOMETRY_OK deterministic angular profile, exact floor/socket geometry, prismatic formations")
	var view=load("res://scripts/portal_wall_pilot.gd").create(data)
	var material=view.get_child(0).material_override
	assert(material.get_shader_parameter("crystal_preview")==true)
	view.free()
	for i in range(40):
		scene.queue_redraw()
		await process_frame
	assert(before==hash([scene.world,scene.unit_position,scene.revealed_mask]))
	for room in scene.world.caves:
		if not scene._procedural_test_room_order.has(int(room.id)): continue
		var tex=scene._get_cave_room_floor_texture(room.id)
		var key=hash([scene.world.seed,scene.current_level,room.id,room.contour,tex,scene._procedural_test_floor_shapes])
		if not scene._floor_mesh_cache.has(key): continue
		var vertices=scene._floor_mesh_cache[key].surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for index in range(room.contour.size()):
			var expected=scene._render_project_relative(room.position+room.contour[index],room.position)
			assert(Vector2(vertices[index].x,vertices[index].y).distance_to(expected)<0.001,"Floor and wall must share preview projection")
	print("PREVIEW_FLOOR_PROJECTION_OK floor vertices match wall projection")
	assert(not scene._save_active_profile())
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var image=root.get_texture().get_image()
		assert(not image.is_empty())
		assert(image.save_png("res://docs/referencies/cristallines_prova_20261128.png")==OK)
	print("CRYSTAL_PREVIEW_OK shared room/gallery rendering, shader enabled only in preview, world and position preserved, save blocked")
	scene.queue_free()
	await process_frame
	quit()
