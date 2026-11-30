extends RefCounted
## Assign existing artwork without replacement; positions and collisions stay intact.
static func key(kind: String, item: Dictionary) -> String:
	return str([kind,item.cave_id,item.position])

static func choices(family: String) -> Array[String]:
	var result: Array[String] = []
	match family:
		"landmark":
			for i in range(1,4): result.append("res://assets/sprites/environment_final/oxidized/landmark_%02d.png" % i)
			for i in range(4,13): result.append("res://assets/sprites/environment_hd/oxidized/landmark_%02d.png" % i)
		"pit":
			result.append("res://assets/sprites/environment_final/oxidized/pit_01.png")
			for i in range(2,11): result.append("res://assets/sprites/environment_hd/oxidized/pit_%02d.png" % i)
			for i in range(1,11): result.append("res://assets/sprites/ambient_variants/oxidized/pit_%02d.png" % i)
		"spike":
			result.append("res://assets/sprites/environment_final/oxidized/spike_01.png")
			for i in range(2,11): result.append("res://assets/sprites/environment_hd/oxidized/spike_%02d.png" % i)
			for i in range(1,11): result.append("res://assets/sprites/ambient_variants/oxidized/spike_%02d.png" % i)
		"gem":
			for i in range(1,11): result.append("res://assets/sprites/environment_hd/oxidized/gem_%02d.png" % i)
			for i in range(1,11): result.append("res://assets/sprites/ambient_variants/oxidized/gem_%02d.png" % i)
		"rock":
			for i in range(1,11): result.append("res://assets/sprites/environment_hd/oxidized/rock_%02d.png" % i)
			for i in range(1,11): result.append("res://assets/sprites/rocks/oxidized/rock_%02d.png" % i)
		"ravine":
			result.append("res://assets/sprites/environment_final/oxidized/ravine_01.png")
			for i in range(2,11): result.append("res://assets/sprites/environment_hd/oxidized/ravine_%02d.png" % i)
			for i in range(1,11): result.append("res://assets/sprites/ravines/oxidized/ravine_%02d.png" % i)
	return result

static func assign(world: Dictionary) -> Dictionary:
	var result := {}
	var used := {}
	var family_cursor := {}
	for collection in ["solid_room_rocks_v1","ambience_v1"]:
		for item in world.get(collection,[]):
			if collection == "ambience_v1" and int(item.get("kind",3)) == 3: continue
			var family: String = "rock" if collection == "solid_room_rocks_v1" else ["gem","spike","pit"][int(item.kind)]
			if item.get("landmark",false): family = "landmark"
			var candidates := choices(family)
			if candidates.is_empty(): continue
			if not family_cursor.has(family):
				family_cursor[family] = posmod(hash([world.seed,family]),candidates.size())
			if not used.has(item.cave_id): used[item.cave_id] = {}
			var start: int = int(family_cursor[family])
			var selected_index: int = start
			for step in range(candidates.size()):
				var candidate_index: int = (start + step) % candidates.size()
				if not used[item.cave_id].has(candidates[candidate_index]):
					selected_index = candidate_index
					break
			var path: String = candidates[selected_index]
			used[item.cave_id][path] = true
			result[key(collection,item)] = path
			# Cycle through each category across the whole seeded world. This lets
			# the complete oxidized sprite families appear, without cross-category
			# fallbacks or repeats within a room while alternatives remain.
			family_cursor[family] = (selected_index + 1) % candidates.size()
	return result
