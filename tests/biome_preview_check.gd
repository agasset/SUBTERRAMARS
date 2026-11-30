extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var scene=load("res://scenes/test_five_procedural_rooms.tscn").instantiate()
	scene._isolated_campaign_preview=true
	root.add_child(scene)
	while scene._procedural_test_room_order.is_empty() or scene._generation_busy:
		await process_frame
	scene.set_process(false)
	var original_world=hash(scene.world)
	var before=hash([scene.unit_position,scene.revealed_mask,scene.flora_sites,scene.fauna_sites,scene.fauna_patrol_ends])
	for biome in [1,4,7,10,13,16,19,20]:
		scene._set_test_visual_biome(biome)
		assert(scene._biome_at_depth(1)==biome)
		assert(scene.Generator._mask_is_connected(scene.world.walkable_mask))
		var shape_hash=hash(scene.world)
		var data=scene._ensure_joined_room_wall(scene.world.caves[scene.selected_cave])
		assert(data.oxide_polish and data.biome_profile==biome and not data.roof.is_empty())
		assert(before==hash([scene.unit_position,scene.revealed_mask,scene.flora_sites,scene.fauna_sites,scene.fauna_patrol_ends]))
		for id in scene.flora_species_by_room.values(): assert(int(scene.FLORA_SPECIES[id.get_slice("~",0)].get("biome",1))==biome)
		for id in scene.fauna_species_by_room.values(): assert(int(scene.FAUNA_SPECIES[id.get_slice("~",0)].get("biome",1))==biome)
		var identities=hash([scene.flora_species_by_room,scene.fauna_species_by_room])
		scene._set_test_visual_biome(1)
		assert(original_world==hash(scene.world),"Original preview restored")
		scene._set_test_visual_biome(biome)
		assert(shape_hash==hash(scene.world),"Same profile reproduces same floor")
		assert(identities==hash([scene.flora_species_by_room,scene.fauna_species_by_room]))
		print("BIOME_PREVIEW_OK ",biome," native flora/fauna, stable identities and positions")
	var snapshot=hash([scene.world,scene.unit_position,scene.flora_species_by_room,scene.fauna_species_by_room])
	scene.get_node("SpecimenCatalogueButton").pressed.emit()
	assert(scene.has_node("SpecimenCatalogue"))
	var click:=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.pressed=true
	click.position=Vector2(200,200)
	scene._input(click)
	scene._process(0.5)
	assert(snapshot==hash([scene.world,scene.unit_position,scene.flora_species_by_room,scene.fauna_species_by_room]))
	print("SPECIMEN_CATALOGUE_UI_OK opens, pauses preview and blocks room clicks without modifying world or specimens")
	scene.queue_free()
	await process_frame
	quit()
