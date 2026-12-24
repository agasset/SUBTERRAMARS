extends "res://tests/orde_717.gd"

const RESULTS:="res://docs/orde_761/"
var seeds:={}

func base(n:String)->String:
	var key:String=g.MissionIntro.IDS[NAMES.find(n)]
	var folder:="survival757" if n=="kenji" else "survival761_"+key
	return "res://tmp/b639/"+folder+"/Godot/app_userdata/SUBTERRA- MARS/"

func validate_run(data:Dictionary,id:String):
	assert(data.astronaut_id==id and data.current_level==20)
	assert(data.inactive_levels.size()==19 and data.collected_martian_relics.size()==20)
	assert(data.placed_relics.size()==20 and data.level.world.core_energy_v1.lit.size()==20)
	assert(data.inactive_levels[19].world.threshold_orbit_v1.locks==3)
	var keys:={1:g._oxide_faults.KEY,4:g._crystal.KEY,7:g._glacial_cycle.KEY,10:g._garden_ecology.KEY,13:g._geothermal.KEY,16:g._abyss.KEY,19:g._threshold.KEY,20:g._core_energy.KEY}
	var biomes:={}
	for d in range(1,21):
		var w:Dictionary=data.level.world if d==20 else data.inactive_levels[d].world
		var b:int=g.CampaignRules.biome_at_depth(d,data.campaign_biome_order)
		for k in keys:assert(w.has(keys[k])==(k==b))
		biomes[b]=true
	assert(biomes.size()==8)
	assert(not seeds.has(data.seed_value) or seeds[data.seed_value]==id)
	seeds[data.seed_value]=id
	print("DISK ",id," seed=",data.seed_value," biomes=",biomes.keys()," relics=",data.placed_relics.size())

func photo(path:String):
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_jpg(RESULTS+path+".jpg",0.94)==OK)

func run():
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b761/secret/"))
	var args:=OS.get_cmdline_user_args()
	mode=args[0]
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1280,800)
	Engine.max_fps=48
	root.add_child(g)
	g.set_process(false)
	g.hide()
	g._p81_preview=preload("res://scripts/campaign_3d_preview.gd").new()
	g.add_child(g._p81_preview)
	g._p81_enabled=false
	Engine.time_scale=12.0
	AudioServer.playback_speed_scale=12.0
	if mode=="unlock":
		last=args[1]
		var data:Dictionary=FileAccess.open(base(last)+"altar717.bin",FileAccess.READ).get_var(false)
		assert(not data.expedition_completed and data.crew_archive.is_empty())
		for n in NAMES:
			var won:=completed(n)
			validate_run(won,g.MissionIntro.IDS[NAMES.find(n)])
			if n==last:
				assert(won.seed_value==data.seed_value)
				validate_run(data,won.astronaut_id)
			else:
				data.crew_archive[won.astronaut_id]=g.CareerHall.archive(g,won)
		assert(seeds.size()==6 and g._valid_saved_game(data))
		g._restore_saved_game(data)
		g.selected_cave=g.current_cave_id
		assert(g._can_complete_final_research() and not g._core_energy._can_replay(g))
		assert(g._save_active_profile())
		check_journal(5)
		await process_frame
		await photo("cinc")
		g._journal_dialog.hide()
		g._complete_final_research()
		await watch(true)
		assert(g.expedition_completed and g.victory_dialog.visible and g._core_energy._can_replay(g))
		g.victory_dialog.hide()
		check_journal(6)
		await process_frame
		await photo("sis")
		g._journal_dialog.hide()
	elif mode=="replay":
		assert(g._resume_autosave())
		for id in g.MissionIntro.IDS:
			if id!=g.astronaut_id:await g._switch_astronaut(id)
			assert(id==g.astronaut_id and g.expedition_completed and g._core_energy._can_replay(g))
			validate_run(g._capture_saved_game(),id)
			var button:=check_journal(6)
			await process_frame
			if g.MissionIntro.IDS.find(id)%2==0:
				button.pressed.emit()
				await watch(false)
				assert(g._journal_dialog.visible)
				g._journal_dialog.hide()
			else:
				g._journal_dialog.hide()
				g.selected_cave=g.current_cave_id
				assert(g._core_energy.available(g))
				g._handle_world_left_click(g._threshold.panel(g).get_center())
				await watch(false)
			assert(g._save_active_profile())
		assert(seeds.size()==6 and g._resume_autosave() and g._story_winners().size()==6)
	else: assert(false)
	var f:=FileAccess.open(RESULTS+mode+".json",FileAccess.WRITE)
	f.store_string(JSON.stringify(log_rows))
	f.close()
	print("SECRET OK ",mode)
	g.queue_free()
	await process_frame
	await process_frame
	quit()
