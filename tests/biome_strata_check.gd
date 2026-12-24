extends SceneTree
const Rules = preload("res://scripts/campaign_rules.gd")
const Generator = preload("res://scripts/world_generator.gd")
const Art = preload("res://scripts/biome_art.gd")

func _initialize():
	for campaign in [134027,984129]:
		var order := Rules.order_for_seed(campaign)
		assert(Rules.valid_order(order))
		for depth in range(1,21):
			var biome := Rules.biome_at_depth(depth,order)
			var value: int = campaign if depth == 1 else hash([campaign,"subterra_level_v1",depth]) & 0x7fffffff
			var world := Generator.generate(value,depth>=19,biome)
			assert(not world.get("generation_failed",false))
			assert(world.caves.size()==(40 if depth>=19 else 20))
			var graph: Dictionary = {}
			for room in world.caves: graph[room.id]=[]
			for link in world.corridors:
				assert(link.points.size()>=2 and link.exit_a.is_finite() and link.exit_b.is_finite())
				graph[link.a].append(link.b)
				graph[link.b].append(link.a)
			var visited := {}
			var queue := [world.entry]
			while not queue.is_empty():
				var id = queue.pop_back()
				if visited.has(id): continue
				visited[id]=true
				queue.append_array(graph[id])
			assert(visited.size()==world.caves.size())
			assert(Art.has_natural_mouths(biome))
			for kind in Art.MATERIAL_KINDS: assert(Art.has_material_set(biome,kind))
			print(campaign," ",depth," ",Art.PROFILES[biome]," ",graph.size()," ",world.corridors.size())
	print("STRATA_OK")
	quit()
