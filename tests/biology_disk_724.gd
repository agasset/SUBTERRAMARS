extends SceneTree
const Game = preload("res://tests/orde_717.gd").TestGame
const Art = preload("res://scripts/oxide_organism_sprites.gd")
const Store = preload("res://scripts/local_save_store.gd")
const OUT := "res://docs/vida_724/"
var g:=Game.new()
var rows:=[]
var families:={}
var samples:={}
func _initialize():
	call_deferred("run")

func audit(data:Dictionary,depth:int):
	var biome:=g._biome_at_depth(depth)
	var enemies:Dictionary=data.world.get("predators_v1",{})
	var row:={"depth":depth,"biome":biome,"plants":[],"passive":[],"predators":[],"scans":0,"rooms":data.world.caves.size()}
	for animal in [false,true]:
		var sites:Dictionary=data.fauna_sites if animal else data.flora_sites
		var ids:Dictionary=data.fauna_species_by_room if animal else data.flora_species_by_room
		var pool:Dictionary=g.FAUNA_SPECIES if animal else g.FLORA_SPECIES
		var scans:Dictionary=data.analyzed_fauna if animal else data.analyzed_flora
		assert(not sites.is_empty() and sites.size()==ids.size())
		for room in sites:
			var id:String=ids[room]
			var key:=id.get_slice("~",0)
			var hostile:bool=animal and enemies.has(room)
			assert(sites[room].is_finite() and room>=0 and room<data.world.caves.size())
			assert(pool.has(key) and pool[key].biome==biome and Art.is_redesigned(id),id)
			assert(hostile==pool[key].get("predator",false),id)
			if hostile: assert(enemies[room].species==id)
			else: assert(not g.OrganismTraits.decode(id,g.OrganismTraits.ANIMAL if animal else g.OrganismTraits.PLANT).is_empty())
			assert(g._catalog_biome_id(id,animal)==biome and Art._entry(key).rest.has_area())
			if animal:assert(Art._walk_cycle(key).frames.size()>=4)
			var group:="predators" if hostile else ("passive" if animal else "plants")
			var scanned:bool=data.world.fauna_records_v1.get(room,{}).has(id) if animal else scans.has(room)
			row[group].append({"room":room+1,"name":pool[key].name,"id":id,"scanned":scanned})
			families[key]=true
		for room in scans:
			assert(ids.has(room))
			if not animal:samples[ids[room]]=true
			if not animal:row.scans+=1
	for room in data.world.fauna_records_v1:
		for id in data.world.fauna_records_v1[room]:
			assert(g.biological_register.has(id))
			row.scans+=1
			samples[id]=true
	print("LIFE ",depth," ",biome," ",row.plants.size()," ",row.passive.size()," ",row.predators.size()," scans ",row.scans)
	rows.append(row)

func compare(before:Dictionary,after:Dictionary):
	for k in ["seed_value","current_level","astronaut_id","collected_martian_relics","placed_relics","expedition_completed","biological_register","photos","biological_photos","campaign_biome_order"]:
		assert(before.get(k)==after.get(k),k)
	for d in range(1,21):
		var x:Dictionary=before.inactive_levels.get(d,before.level)
		var y:Dictionary=after.inactive_levels.get(d,after.level)
		for k in ["flora_sites","fauna_sites","flora_species_by_room","fauna_species_by_room","analyzed_flora","analyzed_fauna","seen_fauna","flora_samples","fauna_samples"]:
			assert(x.get(k)==y.get(k),str(d)+" "+k)
		assert(x.world.predators_v1.keys()==y.world.predators_v1.keys())
		for r in x.world.predators_v1:
			for k in ["species","displaced_species","hp"]:
				assert(x.world.predators_v1[r].get(k)==y.world.predators_v1[r].get(k),str(d)+" "+k)

func run():
	var tag:=OS.get_cmdline_user_args()[0]
	assert(tag in ["old","new"])
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b639/survival724_"+("old" if tag=="old" else "audit")+"/"))
	root.add_child(g)
	g.hide()
	g._p81_enabled=false
	g.set_process(false)
	var path:="user://partides/automatic.sav"
	var original:Dictionary=Store.read_profile_file(path).game
	assert(g._resume_autosave())
	assert(g.current_level==20 and g.inactive_levels.size()==19)
	assert(g.collected_martian_relics.size()==(19 if tag=="old" else 20))
	compare(original,g._capture_saved_game())
	if tag=="old":
		assert(not g.biological_register.has("depredador_llindar"))
		var resident:String=g.inactive_levels[19].world.predators_v1[2].displaced_species
		assert(g._catalog_rooms(resident,true).has("Estrat -19 · sala 03"))
	else:
		assert(g.expedition_completed and g.placed_relics.size()==20)
	for d in range(1,21):
		audit(g.inactive_levels.get(d,g._level_snapshot()),d)
	assert(g._save_active_profile())
	compare(original,Store.read_profile_file(path).game)
	assert(g._resume_autosave())
	compare(original,g._capture_saved_game())
	g._remember_current_biology()
	for id in samples:assert(g.biological_register.has(id))
	var f:=FileAccess.open(OUT+tag+".js",FileAccess.WRITE)
	f.store_string("const "+tag+"Data="+JSON.stringify(rows))
	f.close()
	print("RESTORE OK ",tag," ",families.size()," families ",samples.size()," discoveries ",g.collected_martian_relics.size()," relics")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
