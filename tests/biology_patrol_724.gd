extends SceneTree
const Game = preload("res://tests/orde_717.gd").TestGame
const Store = preload("res://scripts/local_save_store.gd")
const PATH := "res://tmp/b639/survival717_kenji/Godot/app_userdata/SUBTERRA- MARS/d20.sav"
func _initialize():
	call_deferred("run")
func run():
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b639/survival724_patrol/"))
	var g:=Game.new()
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g._p81_enabled=false
	g.hide()
	for observed in [true,false]:
		g._restore_saved_game(Store.read_profile_file(PATH).game)
		await g._change_underground_level(19,-1)
		var room:=2
		var enemies:Dictionary=g.world.predators_v1
		var enemy:Dictionary=enemies[room]
		var resident:String=enemy.displaced_species
		var predator:String=enemy.species
		assert(g.world.fauna_records_v1[room].has(resident))
		if not observed:
			g.world.fauna_records_v1[room].erase(resident)
			g.biological_register.erase(resident)
		g._record_fauna_scan(g.world,room,predator)
		g.biological_register[predator]=true
		enemy.patrol_observed=true
		var dst:=-1
		for candidate in g.fauna_sites:
			if not enemies.has(candidate) and g._fauna_ground_is_clear(g.fauna_sites[candidate],candidate):
				dst=candidate
				break
		assert(dst>=0)
		# Simulate the last step of the crossing, then let the live patrol logic transfer the animal.
		enemy.travel_route=PackedVector2Array()
		enemy.travel_destination=dst
		enemy.crossing_goal=dst
		enemy.position=g.fauna_sites[dst]
		g.defence_system._move_between_rooms(g,enemies,enemy,0.06)
		assert(g.fauna_species_by_room[room]==resident and g.fauna_species_by_room[dst]==predator)
		assert(g.analyzed_fauna.has(room)==observed and g._fauna_target_scanned(room)==observed)
		g._isolated_campaign_preview=false
		assert(g._save_active_profile())
		g._isolated_campaign_preview=true
		assert(g._resume_autosave())
		assert(g.biological_register.has(resident)==observed and g._fauna_target_scanned(room)==observed)
		assert(g._catalog_rooms(predator,true).has("Estrat -19 · sala 03"))
		assert(g._catalog_rooms(resident,true).has("Estrat -19 · sala 03")==observed)
		print("PATROL OK ",observed," ",room+1," -> ",dst+1)
	g.queue_free()
	await process_frame
	await process_frame
	quit()
