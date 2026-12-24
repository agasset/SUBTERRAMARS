extends "res://tests/expedition_674.gd"

var SEED:=int(OS.get_cmdline_user_args()[1])
var crew:="CREW_0"+OS.get_cmdline_user_args()[2]
var history:=[]
var stage:="start"
var seen:={}
var reason:=""
var phase:="farm"
var visual:=false
var relic_goal:=false
var file:FileAccess
var checkpoint:="user://route.json"
var blind:="blind765" in OS.get_cmdline_user_args()

func scout(_goal:String)->bool:
	return false

func stats()->Dictionary:
	return {"seed":SEED,"crew":crew,"biome":g._biome_at_depth(g.current_level),"d":g.current_level,"room":g.current_cave_id+1,"t":steps,"quartz":g.quartz_in_pack,"mag":g.magnetite_in_pack,"storage":g._storage_used(),"drone":g.supply_drone_integrity,"pack":g.backpack_integrity,"tank":g.oxygen_tank_integrity,"gun":g.defence_state.weapon_tier,"shield":g.defence_state.shield,"kits":g._repair_kit_uses_left(),"hp":g.health,"o":g.oxygen_seconds,"suit":g.suit_integrity,"helmet":g.helmet_integrity,"boots":g.boots_integrity,"tool":g.mining_tool_integrity,"tier":g.mining_tool,"bio":g.bio_scanner_integrity,"scanner":g.bio_scanner_tier,"battery":g.flashlight_charge,"spares":g.flashlight_spares,"weapon":g.defence_state.energy,"cells":g.defence_state.weapon_batteries,"ammo":g.defence_state.weapon_integrity,"ladder":g._ladder_uses_left(),"beacons":g._beacons_remaining(),"iron":g.materials_in_pack,"rp":g._research_points(),"shots":shots,"falls":falls,"trips":trips,"relics":g.collected_martian_relics.size(),"mods":g.owned_modifiers.size(),"fatigue":g.fatigue,"med":g.medkits,"oxygen":g.oxygen_cartridges}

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
	if "roster" in OS.get_cmdline_user_args() and g.current_level<20 and label not in ["Entrada","Relíquia","Descens","Aturada"] and not label.begins_with("Defensa"):
		note(label)
		return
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
	g._p81_enabled=true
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
	preview.set_active(false)
	g._p81_enabled=false

var dodge_at:=-20

func advance():
	if "roster" in OS.get_cmdline_user_args() and g.bio_scanner_integrity<=0 and g._can_use_repair_kit():
		g._apply_field_repair(g.FieldRepair.BIO_SCANNER)
		note("Reparació de camp de l’escàner")
	if g.helmet_integrity<15 and g._can_use_repair_kit():
		g._apply_field_repair(g.FieldRepair.HELMET)
		note("Reparació de camp del casc")
	if g.mining_tool_integrity<5 and g._can_use_repair_kit() and g.suit_integrity>40:
		g._apply_field_repair(g.FieldRepair.MINING_TOOL)
		note("Reparació de camp de l’eina")
	if g.backpack_integrity<4 and g._can_use_repair_kit():
		g._apply_field_repair(g.FieldRepair.BACKPACK)
		note("Reparació de camp de motxilla")
	if g.suit_integrity<24 and g._can_use_repair_kit():
		g._apply_field_repair(g.FieldRepair.SUIT)
		note("Reparació de camp")
	if g.discovery_dialog.visible:g.discovery_dialog.hide()
	if is_instance_valid(g.biome_base_menu) and g.biome_base_menu.visible:g.biome_base_menu.hide()
	await super.advance()
	var enemy:=g.defence_system._nearest_live_enemy(g,70+8*int(g.defence_state.weapon_tier),true)
	if not enemy.is_empty() and g.unit_position.distance_to(enemy.position)>70 and g.defence_system._can_see_enemy(g,enemy) and g.defence_system.fire(g,enemy):
		shots+=1
	if g.run_navigation_button!=null:g.run_navigation_button.button_pressed=not enemy.is_empty() or (g.current_level>=19 and g.fatigue>45 and g.moving)
	if not enemy.is_empty() and (float(enemy.get("windup",0))>0 or (g.current_level>=13 and g.unit_position.distance_to(enemy.position)<44)) and steps-dodge_at>7 and g.rockfall_clear_remaining<=0 and g._rockfall_approach_id<0 and g._cave_at_position(g.unit_position)==g.current_cave_id and g.current_cave_id>=0 and (g.inspection_corridor_id<0 or not g.moving or g.inspection_destination_cave_id==g.current_cave_id):
		var target:=Vector2.INF
		var far:=22.0
		for i in 48:
			var p:=g.unit_position+Vector2.RIGHT.rotated(TAU*i/16)*(52.0 if i<16 else (36.0 if i<32 else 23.0))
			var distance:=p.distance_to(enemy.position)
			if distance>far and g._cave_at_position(p)==g.current_cave_id and g._segment_is_walkable(g.unit_position,p,true):
				far=distance
				target=p
		if target.is_finite():
			dodge_at=steps
			print("EVADE ",g.current_cave_id+1," ",g.unit_position," ",target)
			g._handle_move_order(g._world_to_screen(target),{"explore_room":g.current_cave_id,"position":target})
	if g.current_level>=15 and not enemy.is_empty() and g.defence_state.shield<8 and g._can_use_repair_kit() and g.health>0:
		g._apply_field_repair(g.FieldRepair.SHIELD)
		note("Escut de camp")
	if g.health<=65 and g.health>0 and g.medkits>0:
		g._use_medkit()
		note("Farmaciola")

func stop(why:String)->bool:
	reason=why
	if g.rockfall_corridor_id>=0:
		var c:=g._corridor_by_id(g.rockfall_corridor_id)
		print("RUBBLE ",g.unit_position," ",g.rockfall_position," ",g.unit_position.distance_to(g.rockfall_position)," inside ",g._point_inside_corridor(g.unit_position,c)," ",c.points," width ",c.width," fog ",g._is_revealed(g.rockfall_position)," direct ",g._segment_is_walkable(g.unit_position,g.rockfall_position))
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
		if g._can_collect_flora_sample() and g._research_points()<6:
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
		if g.current_level>=13 and risk(next)>0 and g.defence_state.shield<12 and g._can_use_repair_kit() and g.suit_integrity>38:
			g._apply_field_repair(g.FieldRepair.SHIELD)
			note("Reparació de camp de l’escut")
		if g.health<90 and g.medkits<2 and g.current_level>=19 and phase=="travel":await resupply("medkit")
		var reserve_signal:=g.current_level>=16 or (g.current_level>=4 and "reserve" in OS.get_cmdline_user_args())
		if g._beacons_remaining()<(4 if reserve_signal else 2) and g.materials_in_pack>=2 and phase=="travel":await resupply("beacon")
		if g.defence_state.weapon_batteries<=(4 if g.current_level>=16 else 1) and risk(next)>0:await resupply("weapon")
		if g.flashlight_spares==0 and g.flashlight_charge<110:await resupply("battery")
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
			if not blind and g.current_level>=13 and phase=="travel" and g.materials_in_pack>15:continue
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

func report_income()->int:
	var total:=-g.earth_reports.credit
	for id in g.earth_reports.reports:
		if id>0 and g.earth_reports.granted(id):total+=10
	return total

func deposit():
	if g._supply_tier("supply_drone")==0:return
	var index:=2 if g.magnetite_in_pack>g.quartz_in_pack else 1
	if blind and g._research_points()>14:index=3
	if blind and g.materials_in_pack>18:index=0
	var quantity:=mini(g._supply_drone_capacity(),g._storage_carried_count(index))
	if quantity<=0:return
	var manifest:={index:quantity}
	var before:=g._storage_used()
	var income:=report_income()
	var expected:=g.profile_storage
	expected[index]+=quantity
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
	expected.w+=report_income()-income
	if report_income()!=income:print("REPORT CREDIT ",report_income()-income," DRONE ",quantity)
	assert(g.profile_storage==expected and g._backpack_load()==load-quantity,"Dipòsit %d · magatzem %d · motxilla %d · %s"%[quantity,g._storage_used()-before,g._backpack_load()-load,g.status_label.text])
	if not seen.has("deposit"):await snap("Dipòsit al magatzem")
	else:note("Dipòsit al magatzem")
	seen.deposit=true

func upgrade(id:String,tier:int):
	if tier>=(3 if id=='mining' and g.current_level>=4 else 2) or g._research_points()<2 or g.materials_in_pack<3+tier:return
	if not g._technology_unlocked(id,tier+2):
		g._invest_permanent_technology(id,2)
		g._invest_permanent_technology_mineral(id,"iron",1)
	if id=="mining":g._buy_mining_tool()
	elif id=="boots":g._buy_boots()
	else:g._upgrade_bio_scanner()
	note("Millora "+id)

func shop():
	assert(g._can_use_workshop())
	var d:=g.current_level
	if d>=19 and g.equipped_boots<2:upgrade("boots",g.equipped_boots)
	if g.backpack_integrity<33 and g.materials_in_pack>=2:
		var price:=g.materials_in_pack
		g.backpack_repair_button.pressed.emit()
		assert(g.backpack_integrity==100 and g.materials_in_pack==price-2)
		note("Reparació de motxilla")
	var early_drone:="reserve" in OS.get_cmdline_user_args() and g.mining_tool>=2
	if (d>=4 or early_drone) and g._supply_tier("supply_drone")==0 and g._can_upgrade_equipment(3,2):
		g._invest_permanent_technology("supply_drone",2)
		g._invest_permanent_technology_mineral("supply_drone","iron",1)
		g._upgrade_supply("supply_drone")
		note("Millora del dron")
	if g.supply_drone_integrity<24:g._repair_supply_drone()
	if d==1 or g.mining_tool<3:upgrade("mining",g.mining_tool)
	if g.mining_tool_integrity<34:g._repair_mining_tool_at_base()
	if g.bio_scanner_integrity<26:g._repair_bio_scanner()
	if g.defence_state.weapon_batteries<=0:g.defence_system.buy_weapon_battery(g)
	if g.flashlight_spares<(2 if d>=4 and g.flashlight_charge<110 else 1):g._buy_helmet_battery()
	if g.suit_integrity<65:g._repair_suit_at_base()
	if g.boots_integrity<65:g._repair_boots_at_base()
	if g.oxygen_tank_integrity<75 or g.equipment_faults.has('diposit'):g._repair_oxygen_tank_at_base()
	if g.helmet_integrity<65:g._repair_helmet_at_base()
	if g.defence_state.weapon_integrity<60:g.defence_system.repair_weapon(g)
	if g._ladder_uses_left()<mini(3,20-d):g._repair_folding_ladder()
	if g.medkits<1 and g.health<85:g._buy_medkit()
	if d>=13:
		if g.health<=65:g._use_medkit()
		if g.medkits<2:g._buy_medkit()
		if g.defence_state.shield<24:g.defence_system.repair_shield(g)
		if g.defence_state.weapon_tier<3 and g._research_points()>=2 and g.materials_in_pack>=5+2*g.defence_state.weapon_tier:
			g._invest_permanent_technology("weapon",2)
			g._invest_permanent_technology_mineral("weapon","iron",1)
			g.defence_system.upgrade(g,false)
			note("Projector")
	var need:=g.CampaignRules.required_modifiers(g._biome_at_depth(mini(20,d+3)))
	# Reserve signal coverage before optional upgrades on three-floor routes.
	if "reserve" in OS.get_cmdline_user_args() and d>=4 and d<19:
		for i in 5:
			if g._beacons_remaining()>=5 or g.materials_in_pack<g.BEACON_CRAFT_COST:break
			g._craft_equipment(true)
	if g.mining_tool>=2 and g._beacons_remaining()<2:g._craft_equipment(true)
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
		if d>1 and not g.owned_modifiers.has("weapon_efficiency") and g._can_upgrade_equipment(3,1):g._apply_equipment_modifier("weapon_efficiency")
		if d>1 and g.oxygen_cartridges==0:g._craft_equipment(false)
		if d>1 and g._repair_kit_uses_left()==0:g._buy_repair_kit()
		if g.defence_state.shield<12 and g.health<65:g.defence_system.repair_shield(g)
		while g.defence_state.weapon_batteries<3 and g.materials_in_pack>0:g.defence_system.buy_weapon_battery(g)
		for k in 4:
			if g._beacons_remaining()>=(5 if d>=16 else (4 if d>=4 else 3)) or g.materials_in_pack<2:break
			g._craft_equipment(true)
		if g.medkits<(1 if d==1 else 2):g._buy_medkit()
		if g.suit_integrity<85:g._repair_suit_at_base()
		if d>=19:
			for i in 4:
				if g.medkits>=4 or g.materials_in_pack<2:break
				g._buy_medkit()
		if d>=10 and g.flashlight_spares<2:g._buy_helmet_battery()
		if d>=10:
			for i in 5:
				if g.defence_state.weapon_batteries>=5 or g.materials_in_pack<1:break
				g.defence_system.buy_weapon_battery(g)
		if g.mining_tool_integrity<60:g._repair_mining_tool_at_base()
		if g.bio_scanner_integrity<36:g._repair_bio_scanner()
	note("Taller")

func store_state():
	if g.health<=0:return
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
		if g.fatigue<(78 if g.current_level>=19 else 45):
			g._rest_at_base()
			for k in 800:
				if g._rest_phase==0:break
				await advance()
			await snap("Descans")
		shop()
		if "reserve" in OS.get_cmdline_user_args() and g._backpack_free_space()<5:
			for key in ["supply_drone","weapon","boots","bio_scanner","mining"]:
				if g._backpack_free_space()>=6:break
				g._invest_permanent_technology(key,2)
			note("Recerca al taller")
		if g._backpack_free_space()<15 and g._supply_tier("supply_drone")>0:
			for k in (22 if blind else 7):
				if g._backpack_free_space()>=20 or g.supply_drone_integrity<6:break
				var before_load:=g._backpack_load()
				await deposit()
				if g._backpack_load()>=before_load:break
		if g.backpack_integrity<=0 or g._backpack_free_space()<3:return stop("Motxilla")
		store_state()
		var d:=g.current_level
		var enough:=g.mining_tool>=2 and g._ladder_uses_left()>=mini(3,20-d)
		for id in g.CampaignRules.required_modifiers(g._biome_at_depth(mini(20,d+3))):
			if not g.owned_modifiers.has(id):enough=false
		if d>=19 and j<6 and (g.medkits<3 or g.equipped_boots<1 or g.materials_in_pack<6):enough=false
		if d>=10 and (g.flashlight_spares<2 or g.defence_state.weapon_batteries<4 or g.medkits<1):enough=false
		if d>=4 and g._beacons_remaining()<(5 if d>=16 else 3):enough=false
		if d>=16 and g.defence_state.weapon_batteries<5:enough=false
		if enough and (g.materials_in_pack>=2 or (d>=10 and j>2)) and g.defence_state.weapon_batteries>=3 and g.medkits>0 and g._beacons_remaining()>=2:break
		if blind:
			if not await scout("supplies"):
				if not reason.is_empty():return false
				break
			if not await go(g.world.entry):return false
			await snap("Retorn al taller")
			continue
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
		if blind and g.collected_martian_relics.size()<g.current_level and not await scout("relic"):return false
		var item:Dictionary=g.world.martian_relics_v1[0]
		if not g.collected_martian_relics.has(item.id):
			if not await go(item.cave_id):return false
			for i in 17:
				if g.unit_position.distance_to(item.position)<=33 and g._cave_at_position(g.unit_position)==item.cave_id:break
				var pt:Vector2=item.position+Vector2.RIGHT.rotated(TAU*i/16)*(0 if i==0 else 24)
				if g._cave_at_position(pt)!=item.cave_id:continue
				g._handle_move_order(g._world_to_screen(pt),{"explore_room":item.cave_id,"position":pt})
				await settle()
			await snap("Relíquia")
			g._handle_world_left_click(g._world_to_screen(item.position)-Vector2.DOWN*10)
			if not g.collected_martian_relics.has(item.id):return stop("Relíquia")
			await snap("Recuperada")
			store_state()
		if g.current_level==20:
			if blind and not await scout("altar"):return false
			if not await go(g.world.objective):return false
			await snap("Nucli")
			if g.collected_martian_relics.size()!=20 or not g._can_complete_final_research():return stop("Altar")
			if g.placed_relics.size()==20 and "shared767" in OS.get_cmdline_user_args():await snap("Pedestals 20")
			for j in range(g.placed_relics.size(),20):
				g._complete_final_research()
				if g.placed_relics.size()!=j+1:return stop("Pedestals")
				if j in [9,19]:await snap("Pedestals %d"%(j+1))
			if "shared767" in OS.get_cmdline_user_args() and g._core_energy.count_pairs(g)!=10:return stop("Ressonància")
			if "roster" in OS.get_cmdline_user_args() and not "shared767" in OS.get_cmdline_user_args():
				var before:=FileAccess.open("user://altar717.bin",FileAccess.WRITE)
				before.store_var(g._capture_saved_game())
				before.close()
			g._complete_final_research()
			if not g.expedition_completed or not g._intro_playing:return stop("Activació")
			for layer in g.get_children():
				if layer is CanvasLayer:
					for node in layer.get_children():
						if node.get_script()==g.MissionEnding:
							if "continuous" in OS.get_cmdline_user_args():
								Engine.time_scale=4.0
								# La sisena victòria substitueix el node personal pel secret.
								while g._intro_playing:
									await process_frame
								Engine.time_scale=1.0
								continue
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
		if g._depth_has_workshop(g.current_level):
			if g._beacons_remaining()<(5 if g.current_level>=16 else 3):await resupply("beacon")
			if g.flashlight_spares<2 and g.flashlight_charge<110:await resupply("battery")
			elif g._beacons_remaining()<4 and g.materials_in_pack>=2:await resupply("beacon")
			elif g.defence_state.weapon_batteries<5:await resupply("weapon")
		if blind and not await scout("down"):return false
		if not await go(g.descent_access):return false
		g._approach_level_access(false)
		await settle()
		if blind and not g._at_lower_level_access():
			var shaft:=g._level_access_position(g.descent_access)
			for j in 16:
				var pt:=shaft+Vector2.RIGHT.rotated(TAU*j/16)*24
				if g._cave_at_position(pt)!=g.current_cave_id:continue
				g._handle_move_order(g._world_to_screen(pt),{"explore_room":g.current_cave_id,"position":pt})
				await settle()
				if g._at_lower_level_access():break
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
		if "continuous" in OS.get_cmdline_user_args():
			assert(g.current_level==d+1 and g.inactive_levels.size()==d)
			assert(g.collected_martian_relics.size()==d and g.astronaut_id==crew)
			assert(g.seed_value==SEED and not g.dev_mode)
		phase="farm"
		note("Canvi")
		store_state()
	return false

func run():
	var args:=OS.get_cmdline_user_args()
	stage=args[0].validate_filename()
	visual="view" in args
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b639/survival"))
	Engine.max_fps=280
	OUT="res://docs/equilibri_698/"
	if "continuous" in args:OUT="res://docs/campanya_715/"
	if "roster" in args:OUT="res://docs/orde_717/"
	if "vida724" in args:OUT="res://docs/vida_724/"
	if "biomes757" in args:OUT="res://tmp/b757/"
	if "crew761" in args:OUT="res://tmp/b761/"+crew+"/"
	if blind:OUT="res://tmp/b765/"+crew+"/"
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
		g.astronaut_id=crew
		assert(await g._new_world(SEED))
		await g._descend_to_level_one()
		seed(SEED+1)
	else:
		assert(g._resume_autosave())
		var prev=JSON.parse_string(FileAccess.get_file_as_string(checkpoint))
		phase=prev.phase
		history=prev.history
		var last=history.back()
		steps=int(last.t)
		shots=int(last.shots)
		falls=int(last.falls)
		trips=int(last.trips)
		seed(int(prev.rng))
		assert(last.seed==SEED and last.crew==crew and g.astronaut_id==crew)
		assert(g.current_level==last.d and g.materials_in_pack==last.iron)
	assert(not g.dev_mode and not g.surface_mode and g.analysis_mode)
	if "verify" in args:
		assert(g.expedition_completed and g.current_level==20 and g.current_cave_id==g.world.objective)
		assert(g.inactive_levels.size()==19 and g.astronaut_id==crew)
		assert(g.placed_relics.size()==20 and g.collected_martian_relics.size()==20)
		assert(g._story_winners().has(g.astronaut_id))
		var current:=stats()
		var saved:Dictionary=history.back()
		for k in current:
			if k in ["crew","biome"]:assert(current[k]==saved[k])
			elif not is_equal_approx(float(current[k]),float(saved[k])):print("DIFFERENCE ",k," ",saved[k]," ",current[k])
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
