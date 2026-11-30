extends SceneTree
const Library=preload("res://scripts/organism_library.gd")
const Traits=preload("res://scripts/organism_traits.gd")
const Pixel=preload("res://scripts/organism_pixel_art.gd")
func _initialize(): call_deferred("run")
func run():
	var manifest: Array=[]
	for biome in Library.BIOMES:
		for animal in [false,true]:
			var seen: Dictionary={}
			var structures: Dictionary={}
			for index in range(50):
				var id:=Library.specimen(animal,index,biome)
				assert(id==Library.specimen(animal,index,biome))
				assert(not seen.has(id))
				seen[id]=true
				var recipe:=Pixel.animal_recipe(id) if animal else Pixel.plant_recipe(id)
				assert(not recipe.is_empty())
				assert(recipe.origin_biome==biome)
				structures[[recipe.body_plan,recipe.adaptation]]=true
				manifest.append({"id":id,"biome":biome,"animal":animal,"name":Library.title(animal,index),"recipe":recipe})
			assert(structures.size()==50,"Fifty structural recipes, not color duplicates")
			var rng:=RandomNumberGenerator.new()
			rng.seed=4200+biome
			var combinations: Dictionary={}
			for trial in range(100):
				var id:=Library.roll(Library.FAMILIES[biome][1 if animal else 0],animal,biome,rng)
				assert(not Traits.decode(id,Traits.ANIMAL if animal else Traits.PLANT).is_empty())
				combinations[id]=true
			assert(combinations.size()>50,"Recombination must exceed the fifty reference templates")
	# Old saves retain exactly the old keys and values.
	var legacy:=Traits.decode("falguera~2~0~1~2~3~1~0~1~2",Traits.PLANT)
	assert(legacy.size()==8 and legacy.form==0 and legacy.glow==2)
	assert(Traits.decode("falguera~3~0~1~2~3~1~0~1~2~99~0~4",Traits.PLANT).is_empty())
	DirAccess.make_dir_recursive_absolute("res://reports")
	var file:=FileAccess.open("res://reports/organism_library_v3.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest,"\t"))
	file.close()
	print("ORGANISM_LIBRARY_OK 50 flora + 50 fauna x 8 biomes; 800 deterministic recipes; legacy compatible")
	quit()
