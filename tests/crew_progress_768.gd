extends SceneTree
# Proves de dades separades de les campanyes del perfil automàtic.
func _initialize():
	run.call_deferred()

func run():
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/units768/"))
	var g:=preload("res://tests/player_766.gd").Live.new()
	root.add_child(g)
	g.set_process(false)
	g.hide()
	g._isolated_campaign_preview=true
	g._clear_profile_progress()
	g.astronaut_id="CREW_01"
	assert(await g._new_world(9317))
	g.mining_tool=3
	g.defence_state.weapon_tier=4
	g.defence_state.shield_tier=1
	g.supply_tiers["repair_kit"]=3
	g.supply_tiers["ladder"]=4
	g.supply_tiers["helmet_light"]=1
	g.base_facility_levels.refinery=2
	g.permanent_technology_progress={"mining":{"5":1}}
	g.permanent_technology_minerals={"mining":{"5":{"quartz":1}}}
	g.teleport_research_stage=2
	g.teleport_relic_analysis_done=true
	g.achievements_unlocked={"SM_MARS_CORE":"x","SM_FINAL_GATE":"x","SM_FIRST_DESCENT":"x"}
	g.profile_storage=Vector4i(9,8,7,6)
	g.collected_martian_relics[3]=true
	g.known_martian_relics[3]=true
	g.teleport_portals_installed[1]=true
	var first:=g._capture_saved_game()
	g._clear_profile_progress()
	g.astronaut_id="CREW_02"
	g._inherit_crew_progress(first,true)
	assert(await g._new_world(913))
	assert(g.mining_tool==3 and g.defence_state.weapon_tier==4 and g.defence_state.shield_tier==1)
	assert(g._supply_tier("helmet_light")==1 and g._supply_tier("repair_kit")==3 and g._supply_tier("ladder")==4)
	assert(g._repair_kit_uses_left()==1 and g._ladder_count()==1 and g.medkits==1)
	assert(g.base_facility_levels.refinery==2 and g.teleport_research_stage==2 and g.teleport_relic_analysis_done)
	assert(g.known_martian_relics.is_empty() and g.collected_martian_relics.is_empty() and g.teleport_portals_installed.is_empty())
	assert(g._story_winners().is_empty() and g.profile_storage==Vector4i.ZERO)
	assert(g.achievements_unlocked.has("SM_FIRST_DESCENT") and not g.achievements_unlocked.has("SM_FINAL_GATE"))
	g.defence_state.energy=11.0
	g.suit_integrity=33.0
	g.permanent_technology_progress.mining["5"]=2
	for i in 2:g._inherit_crew_progress(first,false)
	assert(g.permanent_technology_progress.mining["5"]==2 and first.permanent_technology_progress.mining["5"]==1)
	assert(g._technology_mineral_paid("mining",5,"quartz")==1)
	assert(g.defence_state.energy==11.0 and g.suit_integrity==33.0 and g._ladder_count()==1 and g._repair_kit_uses_left()==1)
	assert(await g._new_world(915,true))
	assert(g.mining_tool==3 and g.defence_state.weapon_tier==4)
	g._clear_profile_progress()
	assert(await g._new_world(917))
	assert(g.mining_tool==0 and g.defence_state.weapon_tier==0 and g.permanent_technology_progress.is_empty())
	# Dades sintètiques de migració del format antic, sense escriure perfils.
	g.astronaut_id="CREW_02"
	var legacy:=g._capture_saved_game()
	legacy.erase("crew_progress_v1")
	first.erase("crew_progress_v1")
	first.expedition_completed=true
	legacy.crew_archive["CREW_01"]=g.CareerHall.archive(g,first)
	assert(g._valid_saved_game(legacy))
	g._p81_preview=preload("res://scripts/campaign_3d_preview.gd").new()
	g.add_child(g._p81_preview)
	g._p81_enabled=false
	g._restore_saved_game(legacy)
	assert(g._story_winners().size()==1 and not g.expedition_completed and g.deepest_reached==0)
	assert(g.mining_tool==3 and g._technology_max_level()==20 and g._repair_kit_uses_left()==1)
	assert(g.profile_storage==Vector4i.ZERO and g.known_martian_relics.is_empty())
	assert(g._capture_saved_game().crew_progress_v1)
	print("CREW PROGRESS OK")
	g.queue_free()
	await process_frame
	quit()
