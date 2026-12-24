extends "res://tests/expedition_674.gd"

const SEED := 271828
var history:=[]
var stage:="start"
var seen:={}
var reason:=""
var phase:="farm"
var visual:=false
var relic_goal:=false
var file:FileAccess
var checkpoint:="user://route.json"

func stats()->Dictionary:
	return {"d":g.current_level,"room":g.current_cave_id+1,"t":steps,"quartz":g.quartz_in_pack,"mag":g.magnetite_in_pack,"storage":g._storage_used(),"drone":g.supply_drone_integrity,"pack":g.backpack_integrity,"tank":g.oxygen_tank_integrity,"gun":g.defence_state.weapon_tier,"shield":g.defence_state.shield,"kits":g._repair_kit_uses_left(),"hp":g.health,"o":g.oxygen_seconds,"suit":g.suit_integrity,"helmet":g.helmet_integrity,"boots":g.boots_integrity,"tool":g.mining_tool_integrity,"tier":g.mining_tool,"bio":g.bio_scanner_integrity,"scanner":g.bio_scanner_tier,"battery":g.flashlight_charge,"spares":g.flashlight_spares,"weapon":g.defence_state.energy,"cells":g.defence_state.weapon_batteries,"ammo":g.defence_state.weapon_integrity,"ladder":g._ladder_uses_left(),"beacons":g._beacons_remaining(),"iron":g.materials_in_pack,"rp":g._research_points(),"shots":shots,"falls":falls,"trips":trips,"relics":g.collected_martian_relics.size(),"mods":g.owned_modifiers.size(),"fatigue":g.fatigue,"med":g.medkits,"oxygen":g.oxygen_cartridges}

func note(label:String,img:=""):
	var row:=stats()
	row.label=label
	row.image=img
	history.append(row)
	file.store_line(JSON.stringify(row))
	file.flush()
	print("S ",row.d,".",row.room," ",label," Fe",row.iron," P",row.rp," M",row.tier," hp",int(row.hp)," bat",int(row.battery),"+",row.spares," ammo",row.weapon,"+",row.cells," L",row.ladder," B",row.beacons," T",int(row.tool)," R",row.relics," f",row.falls," time",roundi(steps*.06))

func snap(label:String):
	if label.begins_with("Travessa") or label.begins_with("Arribada"):return
	if label.begins_with("Defensa") or label.begins_with("Despreniment") or label=="Pas recuperat":
		var key:="%d%s"%[g.current_level,label.left(3)]
		if seen.has(key):return
		seen[key]=1
	if not visual:
		note(label)
		return
	if g.discovery_dialog.visible:g.discovery_dialog.hide()
	g.zoom_level=6.4 if label=="Detall" else 2.8
	var id:=g._cave_at_position(g.unit_position)
	g._focus_world_position(g.world.caves[id].position if id>=0 else g.unit_position,g.zoom_level)
	g.show()
	g.ui_root.hide()
	preview.set_active(true)
	for i in 2:
		preview.sync(g)
		g.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var filename:="%s_%04d.jpg"%[stage,history.size()]
	assert(root.get_texture().get_image().save_jpg(OUT+filename,0.95)==OK)
	note(label,filename)
	g.hide()

var dodge_at:=-20

func advance():
	if g.backpack_integrity<4 and g._can_use_repair_kit():
		g._apply_field_repair(g.FieldRepair.BACKPACK)
		note("Reparació de camp de motxilla")
	if g.suit_integrity<24 and g._can_use_repair_kit():
		g._apply_field_repair(g.FieldRepair.SUIT)
		note("Reparació de camp")
	if g.discovery_dialog.visible:g.discovery_dialog.hide()
	if is_instance_valid(g.biome_base_menu) and g.biome_base_menu.visible:g.biome_base_menu.hide()
	await super.advance()
	var enemy:=g.defence_system._nearest_live_enemy(g,68,true)
	if g.run_navigation_button!=null:g.run_navigation_button.button_pressed=not enemy.is_empty() or (g.current_level>=19 and g.fatigue>45 and g.moving)
	if not enemy.is_empty() and float(enemy.get("windup",0))>0 and steps-dodge_at>7 and g.rockfall_corridor_id<0 and g._cave_at_position(g.unit_position)==g.current_cave_id and g.current_cave_id>=0 and (g.inspection_corridor_id<0 or not g.moving):
		var target:=Vector2.INF
		var far:=38.0
		for i in 16:
			var p:=g.unit_position+Vector2.RIGHT.rotated(TAU*i/16)*43
			var distance:=p.distance_to(enemy.position)
			if distance>far and g._cave_at_position(p)==g.current_cave_id and g._segment_is_walkable(g.unit_position,p,true):
				far=distance
				target=p
		if target.is_finite():
			dodge_at=steps
			print("EVADE ",g.current_cave_id+1," ",g.unit_position," ",target)
			g._handle_move_order(g._world_to_screen(target),{"explore_room":g.current_cave_id,"position":target})
	if g.health<=65 and g.health>0 and g.medkits>0:
		g._use_medkit()
		note("Farmaciola")

func stop(why:String)->bool:
	reason=why
	print("BLOCK ",why," ",g.status_label.text," ",g.equipment_faults," ",g.current_cave_id," ",g.selected_cave," ",g.unit_position," ",stats())
	return false

func settle():
	for i in 900:
		await advance()
		if g.health<=0:return false
		if not g.moving and g.mining_cave<0 and g.bio_scan_room<0 and g.pending_field_action.is_empty() and g.rockfall_corridor_id<0:return true
	return false

func gather():
	var id:=g.current_cave_id
	if g._mineral_type(id)=="ferro" and not g.collected_materials.has(id) and g.material_sites.has(id) and g.mining_tool_integrity>0 and g._backpack_free_space()>=g._vein_yield("ferro"):
		var old:=g.materials_in_pack
		g._collect_material()
		await settle()
		if g.materials_in_pack>old:note("Extracció")
		else:print("NO MINING ",id+1," ",g.status_label.text)
	if g.health<=0:return false
	if phase=="travel" and g._research_points()>=5:return true
	for fauna in [false,true]:
		if g._research_points()>=7 or g.bio_scanner_integrity<8 or g._backpack_free_space()<2:break
		if fauna:
			if not g._fauna_is_visible() or g._fauna_target_scanned(id):continue
		elif not g._flora_is_visible() or g.analyzed_flora.has(id):continue
		g.selected_fauna=id if fauna else -1
		g.selected_flora=-1 if fauna else id
		var prev:=g._research_points()
		g._interact_with_flora()
		await settle()
		if g._research_points()>prev:note("Escaneig")
		if g.current_level>=13 and g._can_collect_flora_sample() and g._research_points()<6:
			g._collect_flora_sample()
			note("Mostra")
		if g.health<=0:return false
	return true

func risk(id:int)->int:
	var enemy:=g.defence_system.predator(g,id)
	return 7 if not enemy.is_empty() and enemy.hp>0 else 0

func path_to(dst:int)->Array:
	var q:=[g.current_cave_id]
	var paths:={g.current_cave_id:[]}
	var costs:={g.current_cave_id:0}
	while not q.is_empty():
		q.sort_custom(func(a,b):return costs[a]<costs[b])
		var src:int=q.pop_front()
		if src==dst:return paths[src]
		for t in g.world.corridors:
			if t.a!=src and t.b!=src:continue
			var other:int=t.a+t.b-src
			var cost:int=costs[src]+1+risk(other)
			if cost>=costs.get(other,999):continue
			costs[other]=cost
			paths[other]=paths[src]+[t]
			q.append(other)
	return []

func go(dst:int)->bool:
	for t in path_to(dst):
		var src:=g.current_cave_id
		var next:int=t.a+t.b-src
		if not g._visible_exits_for_cave(src).any(func(e):return e.corridor_id==t.id):return stop("Sense sortida %d"%next)
		if not g._can_enter_room_with_signal(next,t.id):
			if g._beacons_remaining()==0:await resupply("beacon")
			if g._can_deploy_beacon():
				g._deploy_beacon()
				note("Balisa")
			if not g._can_enter_room_with_signal(next,t.id):return stop("Senyal %d"%next)
		if not await cross(t):return stop("Pas %d"%next)
		for k in 360:
			var enemy:=g.defence_system._nearest_live_enemy(g,70,true)
			if not g.moving and (enemy.is_empty() or not g.defence_system._can_see_enemy(g,enemy)):break
			await advance()
			if g.health<=0:return stop("Defensa")
		if g.current_cave_id!=g.world.entry:
			if g.current_level>=13 and phase=="travel" and (g.materials_in_pack>15 or (g.current_level>=19 and g._can_use_workshop()==false and seen.has("armed"))):continue
			if not await gather():return stop("Recollida")
		if g.health<=0:return stop("Mort")
	return g.current_cave_id==dst

func resupply(kind:String):
	var manifest:={kind:1}
	if g._supply_drone_base_distance()>g._supply_drone_range() or not g._drone_manifest_blocker(manifest,g.DroneOrder.SUPPLIES).is_empty():return
	var before:=g.materials_in_pack
	g._dispatch_supply_drone_manifest(manifest,g.DroneOrder.SUPPLIES)
	if not g._supply_drone_pending:return
	await snap("Comanda "+kind)
	var timer:SceneTreeTimer=g._supply_drone_visual.timer
	var end:=steps+roundi(timer.time_left/.06)
	while g._supply_drone_pending:
		await process_frame
		while steps<end-roundi(timer.time_left/.06):await advance()
	if g.materials_in_pack==before-g._drone_manifest_cost(manifest):await snap("Recepció "+kind)

func deposit():
	if g._supply_tier("supply_drone")==0:return
	var index:=2 if g.magnetite_in_pack>g.quartz_in_pack else 1
	var quantity:=mini(g._supply_drone_capacity(),g._mineral_count(index))
	if quantity<=0:return
	var manifest:={index:quantity}
	var before:=g._storage_used()
	var load:=g._backpack_load()
	g._dispatch_supply_drone_manifest(manifest,g.DroneOrder.DEPOSIT)
	if not g._supply_drone_pending:
		print("NO DRONE ",g.status_label.tooltip_text)
		return
	if not seen.has("deposit"):await snap("Càrrega del dron")
	var timer:SceneTreeTimer=g._supply_drone_visual.timer
	var end:=steps+roundi(timer.time_left/.06)
	Engine.time_scale=4.0
	for k in 1500:
		if not g._supply_drone_pending:break
		await process_frame
		while steps<end-roundi(timer.time_left/.06):await advance()
	Engine.time_scale=1.0
	assert(g._storage_used()==before+quantity and g._backpack_load()==load-quantity)
	if not seen.has("deposit"):await snap("Dipòsit al magatzem")
	else:note("Dipòsit al magatzem")
	seen.deposit=true

func upgrade(id:String,tier:int):
	if tier>=2 or g._research_points()<2 or g.materials_in_pack<3+tier:return
	if not g._technology_unlocked(id,tier+2):
		g._invest_permanent_technology(id,2)
		g._invest_permanent_technology_mineral(id,"iron",1)
	if id=="mining":g._buy_mining_tool()
	else:g._upgrade_bio_scanner()
	note("Millora "+id)

func shop():
	assert(g._can_use_workshop())
	var d:=g.current_level
	if g.backpack_integrity<33 and g.materials_in_pack>=2:
		var price:=g.materials_in_pack
		g.backpack_repair_button.pressed.emit()
		assert(g.backpack_integrity==100 and g.materials_in_pack==price-2)
		note("Reparació de motxilla")
	if d>=10 and g._supply_tier("supply_drone")==0 and g._can_upgrade_equipment(3,2):
		g._invest_permanent_technology("supply_drone",2)
		g._invest_permanent_technology_mineral("supply_drone","iron",1)
		g._upgrade_supply("supply_drone")
		note("Millora del dron")
	if g.supply_drone_integrity<24:g._repair_supply_drone()
	if d==1:upgrade("mining",g.mining_tool)
	if g.mining_tool_integrity<34:g._repair_mining_tool_at_base()
	if g.bio_scanner_integrity<26:g._repair_bio_scanner()
	if g.defence_state.weapon_batteries<=0:g.defence_system.buy_weapon_battery(g)
	if g.flashlight_spares<1:g._buy_helmet_battery()
	if g.suit_integrity<65:g._repair_suit_at_base()
	if g.boots_integrity<65:g._repair_boots_at_base()
	if g.oxygen_tank_integrity<75 or g.equipment_faults.has('diposit'):g._repair_oxygen_tank_at_base()
	if g.helmet_integrity<65:g._repair_helmet_at_base()
	if g.defence_state.weapon_integrity<60:g.defence_system.repair_weapon(g)
	if g._ladder_uses_left()<mini(3,20-d):g._repair_folding_ladder()
	if g.medkits<1 and g.health<85:g._buy_medkit()
	if d>=13:
		if g.health<=65:g._use_medkit()
		if g.medkits<2 and g.health<70:g._buy_medkit()
		if g.defence_state.shield<12 and g.health<55:g.defence_system.repair_shield(g)
		if g.defence_state.weapon_tier<3 and g._research_points()>=2 and g.materials_in_pack>=5+2*g.defence_state.weapon_tier:
			g._invest_permanent_technology("weapon",2)
			g._invest_permanent_technology_mineral("weapon","iron",1)
			g.defence_system.upgrade(g,false)
			note("Projector")
	var need:=g.CampaignRules.required_modifiers(g._biome_at_depth(mini(20,d+3)))
	if g.mining_tool>=2 and (d<13 or g.defence_state.weapon_tier>=2 or g._research_points()>=5 or g.materials_in_pack>=10):
		for id in need:
			if not g.owned_modifiers.has(id) and g._can_upgrade_equipment(3,1) and (d<13 or g.defence_state.weapon_tier>=2 or g._research_points()>2):
				g._apply_equipment_modifier(id)
				note("Certificat "+id)
	if d>=4 and g.defence_state.weapon_tier<3 and g.materials_in_pack>=5+2*g.defence_state.weapon_tier and g._research_points()>=2:
		g._invest_permanent_technology('weapon',2)
		g._invest_permanent_technology_mineral('weapon','iron',1)
		g.defence_system.upgrade(g,false)
		note('Projector')
	if d>=4 and g.bio_scanner_tier<2:upgrade("bio_scanner",g.bio_scanner_tier)
	if g.mining_tool>=2:
		if not g.owned_modifiers.has("weapon_efficiency") and g._can_upgrade_equipment(3,1):g._apply_equipment_modifier("weapon_efficiency")
		if g.oxygen_cartridges==0:g._craft_equipment(false)
		if g._repair_kit_uses_left()==0:g._buy_repair_kit()
		if g.defence_state.shield<12 and g.health<65:g.defence_system.repair_shield(g)
		while g.defence_state.weapon_batteries<3 and g.materials_in_pack>0:g.defence_system.buy_weapon_battery(g)
		for k in 4:
			if g._beacons_remaining()>=3 or g.materials_in_pack<2:break
			g._craft_equipment(true)
		if g.medkits<2:g._buy_medkit()
		if g.suit_integrity<85:g._repair_suit_at_base()
		if g.mining_tool_integrity<60:g._repair_mining_tool_at_base()
		if g.bio_scanner_integrity<36:g._repair_bio_scanner()
	note("Taller")

func store_state():
	if g.health<=0 or "recheck" in OS.get_cmdline_user_args():return
	g._isolated_campaign_preview=false
	assert(g._store_active_profile(false))
	g._isolated_campaign_preview=true
	var f:=FileAccess.open(checkpoint,FileAccess.WRITE)
	f.store_string(JSON.stringify({"history":history,"phase":phase,"rng":state_seed()}))
	f.close()
	if phase=="farm" and history.back().label=="Canvi":
		DirAccess.copy_absolute("user://partides/automatic.sav","user://d%d.sav"%g.current_level)
		DirAccess.copy_absolute(checkpoint,"user://d%d.json"%g.current_level)

func state_seed()->int:
	return steps+SEED

func farm()->bool:
	for j in 24:
		if g.fatigue<45:
			g._rest_at_base()
			for k in 800:
				if g._rest_phase==0:break
				await advance()
			await snap("Descans")
		shop()
		if g._backpack_free_space()<15 and g._supply_tier("supply_drone")>0:
			for k in 7:
				if g._backpack_free_space()>=20 or g.supply_drone_integrity<6:break
				await deposit()
		if g.backpack_integrity<=0 or g._backpack_free_space()<3:return stop("Motxilla")
		store_state()
		var d:=g.current_level
		var enough:=g.mining_tool==2 and g._ladder_uses_left()>=mini(3,20-d)
		for id in g.CampaignRules.required_modifiers(g._biome_at_depth(mini(20,d+3))):
			if not g.owned_modifiers.has(id):enough=false
		if d>=13 and g.medkits<1:enough=false
		if enough and (g.materials_in_pack>=2 or (d>=10 and j>2)) and g.defence_state.weapon_batteries>=3 and g.medkits>0 and g._beacons_remaining()>=2:break
		var best:=-1
		var cost:=INF
		for id in g.material_sites:
			if g.collected_materials.has(id) or g._mineral_type(id)!="ferro" or id==g.current_cave_id:continue
			var path:=path_to(id)
			if path.is_empty():continue
			var score:=float(path.size()+risk(id))
			for t in path:
				var p:int=t.a if t.b==g.current_cave_id else t.b
				score+=risk(p)
			if score<cost:
				cost=score
				best=id
		if best<0:break
		if g._beacons_remaining()==0 and g.materials_in_pack>=2:g._craft_equipment(true)
		if not await go(best):return false
		if not g.collected_materials.has(best) and g.mining_tool_integrity>0:
			for tick in 160:
				if g.defence_system._nearest_live_enemy(g,70,true).is_empty():break
				await advance()
				if g.health<=0:return stop("Combat")
			await gather()
		for k in 3:
			if g.mining_tool<2 and g.materials_in_pack>=3+g.mining_tool and g._research_points()>=2:break
			if g.defence_state.weapon_batteries==0 or g.health<60 or g._backpack_free_space()<5 or g.mining_tool_integrity<15:break
			var goal:=-1
			for t in g.world.corridors:
				if t.a!=g.current_cave_id and t.b!=g.current_cave_id:continue
				var n:int=t.a+t.b-g.current_cave_id
				if risk(n)==0 and g.material_sites.has(n) and not g.collected_materials.has(n) and g._mineral_type(n)=="ferro" and g._can_enter_room_with_signal(n,t.id):
					goal=n
					break
			if goal<0:break
			if not await go(goal):return false
		if not await go(g.world.entry):return false
		await snap("Retorn al taller")
	return true

func prepare():
	g.ui_root.hide()
	if visual:
		g._p81_enabled=true
		await preview.prepare_stratum(g,g.current_cave_id)
		preview.set_active(true)
	if is_instance_valid(g._cave_lighting):g._cave_lighting.set_process(false)
	await advance()
	await snap("Entrada")

func journey()->bool:
	while true:
		await prepare()
		if not await explore(g.current_cave_id):return stop("Boira")
		if g._can_use_workshop() and phase=="farm":
			if not await farm():return false
			phase="travel"
			store_state()
		if g.current_level==19 and g.current_cave_id==g.world.entry and g._beacons_remaining()<4:
			await snap("Preparació del Llindar")
			if not await go(28):return false
			if not await go(g.world.entry):return false
			await snap("Retorn amb ferro")
			if g.health<=65:g._use_medkit()
			g._repair_suit_at_base()
			if g.defence_state.shield<20:g.defence_system.repair_shield(g)
			for k in 3:
				if g._beacons_remaining()<5:g._craft_equipment(true)
			if g.medkits<3:g._buy_medkit()
			if g.flashlight_spares==0:g._buy_helmet_battery()
			if g.mining_tool_integrity<70:g._repair_mining_tool_at_base()
			g._rest_at_base()
			for k in 900:
				if g._rest_phase==0:break
				await advance()
			await snap("Reaprovisionament")
			store_state()
		if g.current_level>=19:seen.armed=true
		var item:Dictionary=g.world.martian_relics_v1[0]
		if not g.collected_martian_relics.has(item.id):
			if not await go(item.cave_id):return false
			if g.unit_position.distance_to(item.position)>33:
				g._handle_move_order(g._world_to_screen(item.position),{"explore_room":item.cave_id,"position":item.position})
				await settle()
			await snap("Relíquia")
			g._handle_world_left_click(g._world_to_screen(item.position)-Vector2.DOWN*10)
			if not g.collected_martian_relics.has(item.id):return stop("Relíquia")
			await snap("Recuperada")
			store_state()
		if g.current_level==20:
			if not await go(g.world.objective):return false
			await snap("Nucli")
			if g.collected_martian_relics.size()!=20 or not g._can_complete_final_research():return stop("Altar")
			for j in 20:
				g._complete_final_research()
				if g.placed_relics.size()!=j+1:return stop("Pedestals")
				if j in [9,19]:await snap("Pedestals %d"%(j+1))
			g._complete_final_research()
			if not g.expedition_completed or not g._intro_playing:return stop("Activació")
			for layer in g.get_children():
				if layer is CanvasLayer:
					for node in layer.get_children():
						if node.get_script()==g.MissionEnding:
							var esc:=InputEventKey.new()
							esc.pressed=true
							esc.keycode=KEY_ESCAPE
							node._input(esc)
			await process_frame
			assert(g.victory_dialog.visible)
			await snap("Victòria")
			g.victory_dialog.hide()
			await snap("Activat")
			store_state()
			return true
		if "recheck" in OS.get_cmdline_user_args():return true
		if g._depth_has_workshop(g.current_level):
			if g._beacons_remaining()<3:await resupply("beacon")
			elif g.defence_state.weapon_batteries<5:await resupply("weapon")
		if not await go(g.descent_access):return false
		g._approach_level_access(false)
		await settle()
		if not g._can_use_selected_level_access():return stop("Forat")
		var d:=g.current_level
		await snap("Descens")
		if not g._biome_exit_is_ready() or g._ladder_uses_left()<=0:return stop("Equip")
		g._p81_enabled=false
		preview.set_active(false)
		Engine.time_scale=5.0
		await g._descend_to_lower_level()
		if g.current_level==d and g.depth_trip_dialog.visible:
			g.depth_trip_dialog.hide()
			await g._descend_to_lower_level(g._preparation_plan(d+1))
		Engine.time_scale=1.0
		if g.current_level==d:return stop("Descens")
		phase="farm"
		note("Canvi")
		store_state()
	return false

func run():
	var args:=OS.get_cmdline_user_args()
	stage=args[0].validate_filename()
	visual="view" in args
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b639/survival"))
	Engine.max_fps=160
	OUT="res://docs/supervivencia_687/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	file=FileAccess.open(OUT+stage+".jsonl",FileAccess.WRITE)
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1280,800)
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	g._p81_preview=preview
	g.add_child(preview)
	preview.show_legend=false
	g._p81_enabled=false
	g.hide()
	if "fresh" in args:
		g.astronaut_id="CREW_02"
		assert(await g._new_world(SEED))
		await g._descend_to_level_one()
		seed(SEED+1)
	else:
		if "recheck" in args:
			var data=g.LocalSaveStore.read_profile_file("res://tmp/b639/checkb/automatic.sav")
			g._restore_saved_game(data.game)
			checkpoint="res://tmp/b639/checkb/route.json"
		else:assert(g._resume_autosave())
		var prev=JSON.parse_string(FileAccess.get_file_as_string(checkpoint))
		phase=prev.phase
		history=prev.history
		var last=history.back()
		steps=int(last.t)
		shots=int(last.shots)
		falls=int(last.falls)
		trips=int(last.trips)
		seed(int(prev.rng))
		assert(g.current_level==last.d and g.materials_in_pack==last.iron)
	assert(not g.dev_mode and not g.surface_mode and g.analysis_mode)
	if "verify" in args:
		assert(g.expedition_completed and g.current_level==20 and g.current_cave_id==g.world.objective)
		assert(g.inactive_levels.size()==19 and g.astronaut_id=="CREW_02")
		assert(g.placed_relics.size()==20 and g.collected_martian_relics.size()==20)
		assert(g._story_winners().has(g.astronaut_id))
		var current:=stats()
		var saved:Dictionary=history.back()
		for k in current:
			if not is_equal_approx(float(current[k]),float(saved[k])):print("DIFFERENCE ",k," ",saved[k]," ",current[k])
		print("RELOAD ",current," seconds ",g.run_statistics.finish_seconds," inventory ",g.profile_storage," fields ",g.equipment_faults)
		g._p81_enabled=true
		await preview.prepare_stratum(g,g.current_cave_id)
		await snap("Restaurada")
		await snap("Detall")
		print("VERIFY OK")
		preview.set_active(false)
		g.queue_free()
		await process_frame
		await process_frame
		quit()
		return
	var ok:=await journey()
	await snap("Final" if ok else "Aturada")
	print("RESULT ",ok," ",reason)
	var f:=FileAccess.open(OUT+stage+".json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"ok":ok,"history":history,"reason":reason}))
	f.close()
	file.close()
	preview.set_active(false)
	g.queue_free()
	await process_frame
	await process_frame
	quit(0 if ok else 1)
