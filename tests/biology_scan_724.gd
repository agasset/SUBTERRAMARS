extends SceneTree
# Prova dirigida en còpies aïllades. Posicionament, llum i equip controlats.
const Game = preload("res://tests/orde_717.gd").TestGame
const Store = preload("res://scripts/local_save_store.gd")
const BASE := "res://tmp/b639/survival724_new/Godot/app_userdata/SUBTERRA- MARS/"
func _initialize():
	call_deferred("run")
func run():
	var g:=Game.new()
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g._p81_enabled=false
	g.hide()
	var counts:=[0,0,0]
	var filters:=0
	var depths:=0
	for d in range(1,21):
		var path:=BASE+"d%d.sav"%maxi(d,2)
		if not FileAccess.file_exists(path): break
		g._restore_saved_game(Store.read_profile_file(path).game)
		if d==1:await g._change_underground_level(1,-1)
		assert(g.current_level==d)
		g.moving=false
		g.mining_cave=-1
		g.analysis_mode=true
		var ids:={}
		for animal in [false,true]:
			var sites:Dictionary=g.fauna_sites if animal else g.flora_sites
			for r in sites:
				var id:String=(g.fauna_species_by_room if animal else g.flora_species_by_room)[r]
				var required:=g._species_filter(id)
				g.equipped_modifiers["escaner"]=""
				if not required.is_empty():
					assert(not g._can_detect_species(id))
					filters+=1
					g.equipped_modifiers["escaner"]=required
				assert(g._can_detect_species(id))
				g.current_cave_id=r
				g.selected_cave=r
				g.explored_caves[r]=true
				g.unit_position=g._bio_scan_target(r,animal)
				g.bio_scanner_integrity=100
				g.bio_scan_room=r
				g.bio_scan_fauna=animal
				g.bio_scan_elapsed=0
				g._update_bio_scan(15.0)
				assert(g.biological_register.has(id) and g.bio_scanner_integrity<100 and g.bio_scan_room<0,id)
				assert(g._catalog_rooms(id,animal).has("Estrat -%d · sala %02d"%[d,r+1]),id)
				g.discovery_dialog.hide()
				ids[id]=animal
				counts[0 if not animal else (2 if g.world.predators_v1.has(r) else 1)]+=1
		var data:=g._capture_saved_game().duplicate(true)
		g._restore_saved_game(data)
		for id in ids:
			assert(g.biological_register.has(id) and not g._catalog_rooms(id,ids[id]).is_empty(),id)
		depths+=1
		print("SCAN ",d," ",counts)
	assert(depths==20)
	print("SCAN OK ",depths," ",counts," filters ",filters)
	g.queue_free()
	await process_frame
	await process_frame
	quit()
