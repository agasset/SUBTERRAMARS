extends SceneTree
const Art = preload("res://scripts/oxide_organism_sprites.gd")
const Game = preload("res://scripts/organism_preview.gd").PreviewGame
const PROFILES := {13:"geotermiques",16:"biologiques",19:"llindar",20:"nucli"}
func _initialize():
	call_deferred("run")

func box(rect: Rect2) -> Array:
	assert(rect.size.x>20 and rect.size.y>20)
	return [int(rect.position.x),int(rect.position.y),int(rect.size.x),int(rect.size.y)]

func run():
	var catalog := {}
	var frames := 0
	var g := Game.new()
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	var rng := RandomNumberGenerator.new()
	rng.seed=1234
	for biome in PROFILES:
		var b: String=PROFILES[biome]
		var groups: Dictionary=Art.BIOME_ATLASES[b]
		var seen := {}
		for group in groups:
			var plant: bool=group.begins_with("flora")
			var pool: Dictionary=g.FLORA_SPECIES if plant else g.FAUNA_SPECIES
			assert(groups[group].size()==10)
			for family in groups[group]:
				assert(not catalog.has(family))
				var info: Dictionary=pool[family]
				assert(info.biome==biome and info.get("predator",false)==(group=="predators"))
				await Art.prepare(family,not plant,self)
				var entry := Art._entry(family)
				var row := {"biome":biome,"name":info.name,"text":info.description,"group":group,"sheet":"organismes_"+b+"_"+group,"rects":[box(entry.rest)]}
				if not plant:
					var cycle := Art._walk_cycle(family)
					assert(cycle.frames.size()==4)
					row.sheet="fauna_"+b+"_marxa_"+group
					row.rects=[]
					var pixels: Image=cycle.texture.get_image()
					var unique := {}
					for rect in cycle.frames:
						row.rects.append(box(rect))
						unique[hash(pixels.get_region(rect).get_data())]=true
						frames+=1
					assert(unique.size()==4)
				catalog[family]=row
		for i in 500:
			for pool in [g.FLORA_SPECIES,g.FAUNA_SPECIES]:
				var key := g._pick_biome_species(pool,biome,rng)
				assert(key in catalog and catalog[key].biome==biome and not pool[key].get("predator",false))
				seen[key]=true
		assert(seen.size()==40)
		print("BIOMA ",biome," 40 + ",Art.DEEP_PREDATORS[biome].size())
	assert(catalog.size()==200 and frames==480)
	var file := FileAccess.open("res://docs/vida_723/catalog.js",FileAccess.WRITE)
	file.store_string("const catalog="+JSON.stringify(catalog,"",false))
	file.close()
	print("CATALOG OK ",catalog.size()," / ",frames)
	g.queue_free()
	await process_frame
	await process_frame
	quit()
