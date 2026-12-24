extends SceneTree

const Store=preload("res://scripts/local_save_store.gd")
func _initialize():
	var rows:=[]
	for i in range(1,7):
		var id:="CREW_0%d"%i
		var path:="res://tmp/b766/"+id+"/Godot/app_userdata/SUBTERRA- MARS/partides/automatic.sav"
		var game:Dictionary=Store.read_profile_file(path).game
		assert(game.astronaut_id==id)
		var runs:=[]
		var count:=0
		var sector:int=game.expedition_record.surface_seed
		for r in game.expedition_history+[game.expedition_record]:
			assert(r.surface_seed==sector)
			if r.outcome=="Mort":count+=1
			runs.append({"seed":r.seed,"depth":r.depth,"result":r.outcome,"reason":r.get("reason",""),"seconds":roundi(r.get("play_seconds",0))})
		assert(count==int(game.run_statistics.deaths))
		if game.expedition_completed:
			assert(game.placed_relics.size()==20 and game.collected_martian_relics.size()==20)
			assert(game.level.world.core_energy_v1.lit.size()==20 and game.inactive_levels[19].world.threshold_orbit_v1.locks==3)
		var summary:={"crew":id,"sector":sector,"seconds":roundi(game.run_statistics.play_seconds),"depth":game.current_level,"won":game.expedition_completed,"deaths":count,"relics":game.collected_martian_relics.size(),"pending":game.death_corpses_by_biome.size()}
		print(summary)
		summary.runs=runs
		rows.append(summary)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs/expedicions_766"))
	var f:=FileAccess.open("res://docs/expedicions_766/perfils.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(rows,"  "))
	f.close()
	quit()
