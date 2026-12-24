extends SceneTree
const Art = preload("res://scripts/room_prop_art.gd")
func _initialize() -> void:
	var expected_rock_art: Array[String] = []
	for index in range(1,11):
		expected_rock_art.append("res://assets/sprites/environment_hd/oxidized/rock_%02d.png" % index)
		expected_rock_art.append("res://assets/sprites/rocks/oxidized/rock_%02d.png" % index)
	assert(Art.choices("rock").size() == expected_rock_art.size())
	for path in expected_rock_art: assert(Art.choices("rock").has(path))
	# Oxidades has ambient alternates for gems and spikes. The pit and
	# ravine series start in environment_final and continue in environment_hd.
	for family in ["gem","pit","spike","ravine"]:
		var choices: Array[String]=Art.choices(family)
		var expected: Array[String]=[]
		for index in range(1,11):
			var source := "environment_final" if index==1 and family!="gem" else "environment_hd"
			expected.append("res://assets/sprites/%s/oxidized/%s_%02d.png" % [source,family,index])
			var alternate := "res://assets/sprites/ambient_variants/oxidized/%s_%02d.png" % [family,index]
			if family in ["gem","spike"] or ResourceLoader.exists(alternate):expected.append(alternate)
		assert(choices.size()==expected.size(),family)
		for path in expected:
			assert(choices.has(path) and ResourceLoader.exists(path),path)
			assert(preload("res://scripts/biome_art.gd").object_for_source(10,path)!=null,path)
	for seed_value in range(50):
		var world := {"seed":seed_value,"solid_room_rocks_v1":[],"ambience_v1":[]}
		for room in range(3):
			for i in range(6): world.solid_room_rocks_v1.append({"cave_id":room,"position":Vector2(i,room),"landmark":i == 0})
			for i in range(10): world.ambience_v1.append({"cave_id":room,"position":Vector2(i+20,room),"kind":i%4})
		var original := world.duplicate(true)
		var paths := Art.assign(world)
		assert(world == original and paths == Art.assign(world))
		for room in range(3):
			var used := {}
			for collection in ["solid_room_rocks_v1","ambience_v1"]:
				for item in world[collection]:
					if item.cave_id != room or int(item.get("kind",0)) == 3: continue
					var path: String = paths[Art.key(collection,item)]
					assert(not used.has(path) and ResourceLoader.exists(path))
					used[path] = true
		# With enough instances, every appearance in the current Oxidized pools is
		# assigned in each seed, rather than being stranded in the catalogue.
		var coverage_world := {"seed":seed_value,"solid_room_rocks_v1":[],"ambience_v1":[]}
		for i in range(20): coverage_world.solid_room_rocks_v1.append({"cave_id":0,"position":Vector2(i,0),"landmark":false})
		for i in range(12): coverage_world.solid_room_rocks_v1.append({"cave_id":1,"position":Vector2(i,1),"landmark":true})
		for kind in range(3):
			for i in range(20): coverage_world.ambience_v1.append({"cave_id":kind+2,"position":Vector2(i,kind),"kind":kind})
		var assigned := Art.assign(coverage_world)
		var expected_families := {"rock":0,"landmark":1,"gem":2,"spike":3,"pit":4}
		for family in expected_families:
			var family_paths := {}
			for collection in ["solid_room_rocks_v1","ambience_v1"]:
				for item in coverage_world[collection]:
					var item_family: String = "rock" if collection == "solid_room_rocks_v1" else ["gem","spike","pit"][int(item.kind)]
					if item.get("landmark",false): item_family = "landmark"
					if item_family == family: family_paths[assigned[Art.key(collection,item)]] = true
			assert(family_paths.size() == Art.choices(family).size(), "Missing %s variants in seed %d" % [family,seed_value])
	print("ROOM_PROP_ART_OK: 50 seeds, every rock/gem/pit/spike/landmark variant assigned, ravine pool present, unique existing art, deterministic")
	quit()
