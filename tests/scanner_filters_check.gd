extends SceneTree

const Harness = preload("res://scripts/organism_preview.gd")


func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game = Harness.PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
	assert(await game._new_world(134027))
	game.equipped_modifiers.clear()
	var filters := {}
	var rng := RandomNumberGenerator.new()
	rng.seed = 134027
	for depth in range(1,21):
		var biome: int = game._biome_at_depth(depth)
		game._place_flora_sites(depth)
		var plants: Dictionary = game.flora_species_by_room.duplicate()
		game._place_flora_sites(depth)
		assert(plants == game.flora_species_by_room)
		var required := ""
		for plant in plants.values():
			assert(plant.get_slice("~",0) != "molsa_ferrica")
			if not game._can_detect_species(plant):
				required = game._species_filter(plant)
		assert(required != "" and game.modifier_buttons.has(required), str(depth))
		filters[biome] = required
		for pool in [game.FLORA_SPECIES,game.FAUNA_SPECIES]:
			var animal := is_same(pool,game.FAUNA_SPECIES)
			var found := false
			var basic := false
			for i in 200:
				var family: String = game._pick_biome_species(pool,depth,rng)
				assert(family not in ["molsa_ferrica","escarabat_ferric"])
				var species: String = game.OrganismTraits.roll(family,game.OrganismTraits.ANIMAL if animal else game.OrganismTraits.PLANT,rng)
				if game._can_detect_species(species):
					basic = true
					continue
				found = true
				assert(game._species_filter(species) == required)
				game.equipped_modifiers["escaner"] = required
				assert(game._can_detect_species(species))
				game.equipped_modifiers.clear()
			assert(found and basic,str([depth,animal]))
	assert(filters.size()==8)
	assert(filters[1]=="scanner_ferric" and filters[16]=="scanner_abyss")
	for biome in game.TRACE_SPECIES:
		var trace: Dictionary = game.TRACE_SPECIES[biome]
		assert(filters[biome]==trace.filter)
		for family in trace.plants + trace.animals:
			var pool: Dictionary = game.FLORA_SPECIES if family in trace.plants else game.FAUNA_SPECIES
			assert(pool.has(family) and pool[family].get("biome",1)==biome,family)
	for id in ["molsa_ferrica","escarabat_ferric"]:
		assert(game._species_filter(id)=="scanner_ferric")
	game.game_audio.music_player.stop()
	await create_timer(0.15).timeout
	print("SCANNER_FILTERS_OK ",filters)
	quit()
