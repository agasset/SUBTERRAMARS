extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
const Art = preload("res://scripts/biome_art.gd")

func _initialize():
	run.call_deferred()

func run():
	var g := Harness.PreviewGame.new()
	g._isolated_campaign_preview = true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	g._p81_enabled = false
	g.hide()
	assert(await g._new_world(134027))
	await g._descend_to_level_one()
	var seen := {}
	var seeds := {}
	for depth in range(1,21):
		if depth>1: await g._change_underground_level(depth,-1)
		assert(g.current_level==depth)
		var biome := g._biome_at_depth(depth)
		seen[biome]=true
		seeds[depth]=g.world.seed
		var folder:String=Art.ROOT+str(Art.PROFILES[biome])+"/"
		assert(g._get_cave_room_floor_texture(g.world.entry).resource_path.begins_with(folder))
		assert(g._biome_module_texture(biome).resource_path==folder+"objects/205.png")
		for cave in g.material_sites:
			assert(g._mineral_texture_for_cave(cave).resource_path.begins_with(folder))
		for i in range(1,13):
			assert(g._v220_mouth_texture("natural_open_%02d"%i,false,true).resource_path==folder+"objects/%03d.png"%(144+i))
		print("DEPTH ",depth," ",biome," caves ",g.world.caves.size()," minerals ",g.material_sites.size()," flora ",g.flora_species_by_room.size()," fauna ",g.fauna_species_by_room.size())
	assert(seen.size()==8)
	var saved:=g._capture_saved_game().duplicate(true)
	await g._change_underground_level(19,-1)
	assert(g.current_level==19 and g.world.seed==seeds[19])
	g._restore_saved_game(saved)
	assert(g.current_level==20 and g.world.seed==seeds[20])
	assert(g.inactive_levels.size()==19)
	print("CAMPAIGN_OK")
	quit()
