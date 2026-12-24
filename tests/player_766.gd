extends "res://tests/blind_765.gd"

const Store=preload("res://scripts/local_save_store.gd")
class Live extends "res://tests/orde_717.gd".TestGame:
	# El servidor sense pantalla no emet frame_post_draw per al forn de textures.
	func _prepare_stratum_room_art(_arrival_cave:int=-1)->void:
		pass


func stats()->Dictionary:
	var r:=super.stats()
	r.play_seconds=g.run_statistics.get("play_seconds",0)
	r.deaths=g.run_statistics.get("deaths",0)
	r.run=g.run_statistics.get("games",1)
	r.outcome=g.expedition_record.get("outcome","")
	r.reason=g.expedition_record.get("reason","")
	return r

func store_state():
	# Cap arxiu alternatiu. Només s'utilitza la ranura automàtica del joc.
	assert(not g._isolated_campaign_preview)
	assert(g._save_active_profile())

func archive(_label:String):
	pass

func shop():
	# Destinar part del ferro i de la recerca a tenir més d'una reparació
	# disponible durant els dos estrats que no disposen de taller.
	if g.current_level>=4 and g.materials_in_pack>=7 and g._supply_tier("repair_kit")<2:
		var unlock:=g._supply_tier("repair_kit")+2
		if not g._technology_unlocked("repair_kit",unlock):
			g._invest_permanent_technology("repair_kit",2)
			g._invest_permanent_technology_mineral("repair_kit","iron",1)
		if g._technology_unlocked("repair_kit",unlock):g._upgrade_supply("repair_kit")
	if g.suit_integrity<70 and g.materials_in_pack>=3:g._repair_suit_at_base()
	if g._repair_kit_uses_left()<2 and g.repair_kit_uses_spent>0 and g.materials_in_pack>=4:g._buy_repair_kit()
	super.shop()

func disk()->Dictionary:
	assert(Store.finish_autosave())
	return Store.read_profile_file("user://partides/automatic.sav").game

func advance():
	if g.suit_integrity<39 and g._repair_kit_uses_left()>1 and g._can_use_repair_kit():
		g._apply_field_repair(g.FieldRepair.SUIT)
		note("Manteniment del vestit")
	await super.advance()
	if g._intro_playing:
		Engine.time_scale=12
		while g._intro_playing:await process_frame
		Engine.time_scale=1
	if g.expedition_record.get("outcome")=="Mort":
		note("Mort")
		var saved:=disk()
		assert(saved.expedition_record.outcome=="Mort" and not saved.death_message.is_empty())
		assert(saved.run_statistics.deaths==g.run_statistics.deaths and saved.seed_value==SEED)
		assert(saved.death_corpses_by_biome.has(g._biome_at_depth(g.current_level)))
		print("DEAD ON DISK ",crew," ",SEED," ",g.current_level," ",saved.expedition_record.reason)
		file.close()
		quit(12)
		await process_frame

func gather()->bool:
	var corpse:Dictionary=g.world.get("dead_explorer_v1",{})
	if not corpse.is_empty() and corpse.cave_id==g.current_cave_id and g._is_revealed(corpse.position):
		var id:int=corpse.id
		for i in 9:
			if g._corpse_in_reach(id):break
			var p:Vector2=corpse.position+Vector2.RIGHT.rotated(TAU*i/8)*(0 if i==0 else 20)
			g._handle_move_order(g._world_to_screen(p),{"explore_room":g.current_cave_id,"position":p})
			await settle()
		if g._corpse_in_reach(id):
			g._try_recover_dead_explorer(g._dead_explorer_hit_rect(corpse).get_center())
			if is_instance_valid(g.dead_corpse_details):
				g.dead_corpse_details._submit(g,id,true)
				if not g.world.has("dead_explorer_v1"):note("Motxilla recuperada")
	return await super.gather()

func run():
	var shared:="shared767" in OS.get_cmdline_user_args()
	var folder:="tmp/b767/" if shared else "tmp/b766/"+crew+"/"
	if "inherit768" in OS.get_cmdline_user_args():folder="tmp/b768/"
	assert(OS.get_user_data_dir().replace("\\","/").contains("/"+folder))
	assert(blind and "continuous" in OS.get_cmdline_user_args())
	g.free()
	g=Live.new()
	root.size=Vector2i(1280,800)
	root.add_child(g)
	g.set_process(false)
	g.hide()
	g._p81_preview=preview
	g.add_child(preview)
	g._p81_enabled=false
	Engine.max_fps=300
	AudioServer.playback_speed_scale=12
	var path:="res://"+folder+"events.jsonl"
	file=FileAccess.open(path,FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
	file.seek_end()
	if FileAccess.file_exists("user://partides/automatic.sav"):
		if shared:
			# Si falla la ranura vigent, aturar la prova abans de la recuperació .bak.
			assert(Store.active_slot()==Store.AUTOMATIC_SLOT and g._valid_saved_game(disk()))
		assert(g._resume_autosave())
		if shared:
			crew=g.astronaut_id
			if g.expedition_completed:
				var n:=g._story_winners().size()
				assert(n==int(crew.right(1)))
				if n==6:
					print("ALL WON")
					quit()
					return
				crew="CREW_0"+str(n+1)
				var before:=g._capture_saved_game()
				await g._switch_astronaut(crew)
				assert(g.astronaut_id==crew and not g.expedition_completed and disk().crew_archive.size()==n)
				if "inherit768" in OS.get_cmdline_user_args():
					var saved:=disk()
					assert(g._story_winners().size()==n and saved.current_level==0 and saved.inactive_levels.is_empty())
					assert(saved.collected_martian_relics.is_empty() and saved.placed_relics.is_empty() and saved.known_martian_relics.is_empty())
					assert(saved.teleport_portals_installed.is_empty() and saved.profile_storage==Vector4i.ZERO)
					assert(saved.run_statistics.deaths==0 and saved.run_statistics.play_seconds==0 and saved.expedition_history.is_empty())
					for field in ["permanent_technology_progress","permanent_technology_minerals","base_facility_levels","owned_modifiers","teleport_research_stage","biological_register"]:
						assert(saved[field]==before[field],field)
					var levels:={}
					for id in g._certificate_ids():
						var tier:int=before.supply_tiers.get(id,0)
						if id in g.CERTIFICATE_FIELDS:tier=before[g.CERTIFICATE_FIELDS[id]]
						if id in ["weapon","shield"]:tier=before.defence_state[id+"_tier"]
						levels[id]=g._certificate_tier(id)+1
						assert(levels[id]==tier+1,id)
					print("INHERITED ",crew," ",JSON.stringify(levels)," modifiers=",saved.owned_modifiers.size()," biological=",saved.biological_register.size())
				print("SWITCH ",crew," ",g.seed_value," winners=",n)
		assert(g.astronaut_id==crew)
		if g.expedition_record.outcome=="Mort":
			assert(g.death_dialog.visible)
			var old:=g.seed_value
			var sector:=g._surface_seed()
			var deaths:int=g.run_statistics.deaths
			print("DEATH RESTORED ",old," ",deaths)
			await g._restart_after_death()
			assert(g.seed_value!=old and g._surface_seed()==sector and g.surface_mode)
			assert(g.run_statistics.deaths==deaths and g.collected_martian_relics.is_empty())
			assert(g.expedition_history.back().outcome=="Mort")
			print("NEW CAVES ",g.seed_value," sector ",sector)
	else:
		assert(file.get_length()==0)
		g.astronaut_id=crew
		assert(await g._start_run_with_new_seed(SEED))
		g._enter_surface_base()
		seed(SEED+1)
	SEED=g.seed_value
	if g.expedition_completed:
		if g._core_energy.count_pairs(g)<10 and "pairs" in OS.get_cmdline_user_args():
			print("POST WIN ",crew," ",g._core_energy.count_pairs(g))
			g.selected_cave=g.current_cave_id
			await settle()
			if g._core_energy.available(g):
				await snap("Pedestals 20")
				assert(g._core_energy.count_pairs(g)==10)
				assert(g._save_active_profile())
				print("PAIRS OK ",crew)
		print("ALREADY WON ",crew)
		quit()
		return
	if g.surface_mode:
		await g._descend_to_level_one()
		assert(g.current_level==1)
	else:
		phase="travel" if g.collected_martian_relics.size()>=g.current_level else "farm"
	remember()
	assert(not g.dev_mode and not g._isolated_campaign_preview)
	note("Inici")
	if g.current_level==19 and not g._biome_exit_is_ready():
		assert(await restock())
	var ok:=await journey()
	if ok:
		var won:=disk()
		if shared:
			assert(g._story_winners().size()==int(crew.right(1)) and g._core_energy.count_pairs(g)==10)
			check_ending()
		assert(won.expedition_completed and won.placed_relics.size()==20 and won.collected_martian_relics.size()==20)
		note("Final")
		print("VICTORY ",crew," ",SEED," deaths=",won.run_statistics.deaths)
	else:
		note("Aturada")
		assert(g._save_active_profile())
		print("STOPPED ",crew," ",reason)
	file.close()
	g.queue_free()
	await process_frame
	quit((13 if shared and crew!="CREW_06" else 0) if ok else 9)

func check_ending():
	pass
