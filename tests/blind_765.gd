extends "res://tests/biomes_757.gd"

var choice:=-1
var graph:={}
var level:=-1
var skipped:={}

func stats()->Dictionary:
	var r:=super.stats()
	r.rooms=g.visited_caves.size()
	r.flora=g.analyzed_flora.size()
	r.fauna=g.analyzed_fauna.size()
	r.veins=g.collected_materials.size()
	return r

func risk(_id:int)->int:
	return 0

func advance():
	if g._can_use_repair_kit() and g.suit_leak_active:
		g._apply_field_repair(g.FieldRepair.SUIT)
		note("Fuita")
	await super.advance()

func remember():
	if level!=g.current_level:
		level=g.current_level
		graph.clear()
		skipped.clear()
		for key in g.completed_gallery_traces:graph[int(key)]=true
	choice=-1

func path_to(dst:int)->Array:
	var q:=[g.current_cave_id]
	var paths:={g.current_cave_id:[]}
	while not q.is_empty():
		var src:int=q.pop_front()
		if src==dst:return paths[src]
		for ex in g._visible_exits_for_cave(src):
			if not graph.has(ex.corridor_id) and (src!=g.current_cave_id or choice!=ex.corridor_id):continue
			var t:=g._corridor_by_id(ex.corridor_id)
			var n:int=t.a+t.b-src
			if not paths.has(n):
				paths[n]=paths[src]+[t]
				q.append(n)
	return []

func cross(link:Dictionary):
	assert(graph.has(link.id) or choice==link.id)
	var m:=g._oxide_faults
	if m.blocked(g,link.id,g.current_cave_id):
		var s:Dictionary=g.world[m.KEY]
		if s.wall==link.id:
			var p:=m._door(g,s)
			for offset in [16,8,24,0]:
				var pt:=p.move_toward(g.world.caves[g.current_cave_id].position,offset)
				g._handle_move_order(g._world_to_screen(pt),{"explore_room":g.current_cave_id,"position":pt})
				await settle()
				m.click(g,m._box(g,p).get_center())
				for tick in 160:
					if m._work.is_empty():break
					await advance()
				if s.open:break
			if not s.open:return false
			note("Paret feble")
	if not await super.cross(link):return false
	graph[link.id]=true
	choice=-1
	return true

func gather()->bool:
	var id:=g.current_cave_id
	if g._material_is_visible(id):
		var kind:=g._mineral_type(id)
		if (kind=="ferro" or (g.current_level>1 and g.materials_in_pack>=5 and g._backpack_free_space()>14 and g.mining_tool_integrity>55)) and g.mining_tool_integrity>0 and g._backpack_free_space()>=g._vein_yield(kind):
			g._collect_material()
			await settle()
			if g.collected_materials.has(id):note("Mineral "+kind)
	for fauna in [false,true]:
		if g.health<=0:return false
		if g.bio_scanner_integrity<7 or g._backpack_free_space()<2:break
		if fauna:
			if not g._fauna_is_visible() or g._fauna_target_scanned(id):continue
		elif not g._flora_is_visible() or g.analyzed_flora.has(id):continue
		g.selected_fauna=id if fauna else -1
		g.selected_flora=-1 if fauna else id
		g._interact_with_flora()
		await settle()
		if (g.analyzed_fauna if fauna else g.analyzed_flora).has(id):note("Fauna" if fauna else "Flora")
		if g._can_collect_flora_sample() and g._research_points()<5:g._collect_flora_sample()
	return g.health>0

func scout(goal:String)->bool:
	remember()
	if level==20 and goal=="relic" and g.current_cave_id==g.world.entry and g._repair_kit_uses_left()==0 and g.materials_in_pack>=6:
		if not await restock():return false
	if goal=="relic" and g.current_level%3==0 and g.current_level<19 and g.current_cave_id==g.world.entry and needs_base() and g.materials_in_pack>=3:
		if not await restock():return false
	var start:=g.materials_in_pack
	for k in 130:
		var src:=g.current_cave_id
		for id in g.visited_caves:
			if goal=="relic" and g.explored_caves.has(id):
				for item in g.world.martian_relics_v1:
					if item.cave_id==id:return true
			if goal=="down" and g._has_descent_elevator(id):
				if g.current_level<19 and ((g.current_level%3==2 and needs_base() and g.materials_in_pack>=4) or (g.current_level%3==0 and not g._biome_exit_is_ready())):
					if not await restock():return false
				return true
			if goal=="altar" and id==g.world.objective:return true
		if goal=="supplies" and k>0 and (g.materials_in_pack>=start+6 or g._backpack_free_space()<6 or g.mining_tool_integrity<15 or g.health<55 or (g.mining_tool<2 and g.materials_in_pack>=4 and g._research_points()>=2)):return true
		if "shared767" in OS.get_cmdline_user_args() and goal!="supplies" and level<19 and g._repair_kit_uses_left()==0 and g.materials_in_pack>=5:
			var key:="tools"+str(level)
			if seen.get(key,0)<2:
				seen[key]=seen.get(key,0)+1
				if not await restock():return false
				continue
		if level==19 and goal!="supplies" and g.materials_in_pack>=4 and (g.health<70 and g.medkits==0 or g.defence_state.weapon_batteries<2) and seen.get("reserve19",0)<3:
			seen.reserve19=seen.get("reserve19",0)+1
			if not await restock():return false
			continue
		if level==20 and g.materials_in_pack>=4 and (g.defence_state.weapon_batteries<=1 or (g.health<66 and g.medkits==0)) and seen.get("reserve20",0)<4:
			seen.reserve20=seen.get("reserve20",0)+1
			if not await restock():return false
			continue
		if g.current_level>=13 and g.current_level<=18 and g.current_level%3!=1 and g.health<55 and g.medkits==0 and g.materials_in_pack>=4 and not seen.has("medical"+str(level)):
			seen["medical"+str(level)]=true
			if not await restock():return false
			continue
		if g.current_level<19 and g.current_level%3==2 and g.materials_in_pack>=7 and g._repair_kit_uses_left()==0 and (g.suit_integrity<50 or g.backpack_integrity<38):
			if not await restock():return false
			continue
		var best:=-1
		var door:=-1
		var cost:=9999
		for r in g.visited_caves:
			var route:=path_to(r)
			if r!=src and route.is_empty():continue
			for ex in g._visible_exits_for_cave(r):
				if graph.has(ex.corridor_id) or skipped.has(ex.corridor_id):continue
				var covered:=g._gallery_has_continuous_signal(g._corridor_by_id(ex.corridor_id))
				var score:=route.size()*3+(0 if covered else (2 if g._beacons_remaining()>0 else 300))
				if score<cost:
					cost=score
					best=r
					door=ex.corridor_id
		if best<0:
			if goal=="supplies":return k>0
			return stop("Sense pistes "+goal)
		if cost>=300 and goal=="supplies" and src!=g.world.entry:return true
		if cost>=300 and goal!="supplies" and g._beacons_remaining()==0 and g.materials_in_pack>=2 and not seen.has("signal"+str(level)):
			seen["signal"+str(level)]=true
			if not await restock():return false
			continue
		if best!=src:
			if not await go(best):return false
		if goal=="supplies" and best!=g.world.entry and g.defence_state.weapon_batteries==0 and g.defence_state.energy<45 and g.materials_in_pack>0:return true
		if g._repair_kit_uses_left()==0 and g.materials_in_pack>=3:await resupply("repair_kit")
		if g.defence_state.weapon_batteries==0 or (g.current_level>1 and g.defence_state.weapon_batteries==1):await resupply("weapon")
		choice=door
		var link:=g._corridor_by_id(door)
		if not g._can_enter_room_with_signal(link.a+link.b-best,door) and g._can_deploy_beacon() and not g._free_beacon_position(best).is_finite():
			# Si la sala és massa estreta, provar una balisa en una sala coneguda propera.
			var nearby:=-1
			var distance:=INF
			for r in g.visited_caves:
				if r==best or r==g.world.entry or g.deployed_beacons.has(r) or path_to(r).is_empty():continue
				var dist:float=g.world.caves[r].position.distance_to(g.world.caves[best].position)
				if dist<distance and dist<g._beacon_range() and g._free_beacon_position(r).is_finite():
					nearby=r
					distance=dist
			if nearby>=0:
				choice=-1
				if not await go(nearby):return false
				if g._can_deploy_beacon():
					g._deploy_beacon()
					note("Balisa veïna")
					skipped.clear()
					continue
			skipped[door]=true
			continue
		if not await go(link.a+link.b-best):
			if "inherit768" in OS.get_cmdline_user_args() and g.current_cave_id==best and g.status_label.text.begins_with("CAP PAS TRANSITABLE"):
				skipped[door]=true
				reason=""
				choice=-1
				note("Provar una altra sortida")
				continue
			return false
		note("Exploració")
	return stop("Límit "+goal)

func needs_base()->bool:
	return g.flashlight_spares==0 or g.defence_state.weapon_batteries<2 or g._beacons_remaining()<2 or g.backpack_integrity<40 or g.suit_integrity<40 or g.mining_tool_integrity<28 or g.bio_scanner_integrity<15 or g._repair_kit_uses_left()==0 or (g.current_level%3==0 and not g._biome_exit_is_ready())

func restock()->bool:
	var depth:=g.current_level
	while not g._depth_has_workshop(g.current_level):
		if not await go(g.world.entry):return stop("Tornada")
		var before:=g.current_level
		Engine.time_scale=5
		await g._finish_return_to_entry()
		Engine.time_scale=1
		if g.current_level!=before-1:return stop("Pujada")
		await prepare()
		remember()
		note("Pujada")
	if not await go(g.world.entry):return stop("Base")
	if not g._can_use_workshop():return stop("Taller")
	if depth==19:
		for id in g.CampaignRules.required_modifiers(20):
			if not g.owned_modifiers.has(id):g._apply_equipment_modifier(id)
	if g.fatigue<65:
		g._rest_at_base()
		for k in 800:
			if g._rest_phase==0:break
			await advance()
	if g.flashlight_spares==0:g._buy_helmet_battery()
	if g._beacons_remaining()==0:g._craft_equipment(true)
	if g._ladder_uses_left()<=depth-g.current_level:g._repair_folding_ladder()
	if g.health<65:
		if g.medkits==0:g._buy_medkit()
		if g.medkits>0:g._use_medkit()
		if g.defence_state.shield<20:g.defence_system.repair_shield(g)
	if depth>=19:
		for i in 4:
			if g.medkits<3:g._buy_medkit()
		if g.defence_state.shield<32:g.defence_system.repair_shield(g)
	if g._repair_kit_uses_left()==0:g._buy_repair_kit()
	if g.suit_integrity<70:g._repair_suit_at_base()
	if g.helmet_integrity<40:g._repair_helmet_at_base()
	for id in g.CampaignRules.required_modifiers(g._biome_at_depth(mini(g.current_level+3,20))):
		if not g.owned_modifiers.has(id) and g._can_upgrade_equipment(3,1):g._apply_equipment_modifier(id)
	if g.backpack_integrity<48:g.backpack_repair_button.pressed.emit()
	for k in 5:
		if g.defence_state.weapon_batteries<4:g.defence_system.buy_weapon_battery(g)
		if g._beacons_remaining()<3:g._craft_equipment(true)
	shop()
	while g.current_level<depth:
		if not g._has_descent_elevator(g.descent_access) or not await go(g.descent_access):return stop("Retorn al pou")
		g._approach_level_access(false)
		await settle()
		if not g._at_lower_level_access():
			var p:=g._level_access_position(g.descent_access)
			for j in 16:
				var pt:=p+Vector2.RIGHT.rotated(TAU*j/16)*24
				if g._cave_at_position(pt)!=g.current_cave_id:continue
				g._handle_move_order(g._world_to_screen(pt),{"explore_room":g.current_cave_id,"position":pt})
				await settle()
				if g._at_lower_level_access():break
		var d:=g.current_level
		Engine.time_scale=5
		await g._descend_to_lower_level()
		if g.current_level==d and g.depth_trip_dialog.visible:
			g.depth_trip_dialog.hide()
			await g._descend_to_lower_level(g._preparation_plan(d+1))
		Engine.time_scale=1
		if g.current_level!=d+1:return stop("Reentrada")
		await prepare()
		remember()
	note("Reaprovisionament")
	return true

func resupply(kind:String):
	Engine.time_scale=6
	await super.resupply(kind)
	Engine.time_scale=1

func shop():
	if g.current_level>=4:
		for key in ["backpack","weapon","repair_kit","mining","bio_scanner","boots","helmet_light","supply_drone"]:
			if g._research_points()>7:g._invest_permanent_technology(key,mini(4,g._research_points()-7))
			if g.quartz_in_pack>0:g._invest_permanent_technology_mineral(key,"quartz",4)
			if g.magnetite_in_pack>0:g._invest_permanent_technology_mineral(key,"magnetite",4)
		if g._supply_tier("backpack")==0 and g._can_upgrade_equipment(5,3):
			g._invest_permanent_technology("backpack",2)
			g._invest_permanent_technology_mineral("backpack","iron",1)
			g._upgrade_supply("backpack")
		for i in 3:
			if g.defence_state.weapon_batteries<2:g.defence_system.buy_weapon_battery(g)
	if g._repair_kit_uses_left()==0 and g.mining_tool>=2:g._buy_repair_kit()
	if g._beacons_remaining()==0 and g.materials_in_pack>=2:g._craft_equipment(true)
	super.shop()

func snap(label:String):
	if label!="Pedestals 20":
		await super.snap(label)
		return
	var e:=g._core_energy
	if not g.world.get(e.KEY,{}).get("playing",false):
		g._handle_world_left_click(g._threshold.panel(g).get_center())
	else:
		e._frame(g)
	var s:Dictionary=g.world[e.KEY]
	var memory:={}
	for visible in s.open:memory[visible]=s.cards[visible]
	for j in 60:
		if e.count_pairs(g)==10:break
		var first:int=-1
		if s.open.size()==1:first=s.open[0]
		var pick:=-1
		for i in 20:
			if s.lit.has(i) or i==first:continue
			if not memory.has(i):
				if pick<0:pick=i
			elif first>=0 and memory[i]==memory[first]:
				pick=i
				break
			elif first<0 and memory.values().count(memory[i])==2:
				pick=i
				break
		assert(pick>=0)
		for tick in 17:await advance()
		for retry in 25:
			if e.available(g) and s.playing:
				var pos:Vector2=e._point(g,pick)
				if retry>0:
					g._zoom_at(pos,2.0)
					var radius:float=e.Altar.radius(g,g.world.caves[g.selected_cave])*g.zoom_level*0.15
					pos+=Vector2.RIGHT.rotated(TAU*retry/12)*radius*(0.6 if retry<=12 else 1.0)
				if e.Altar.hit(g,g.world.caves[g.selected_cave],pos)==pick:g._handle_world_left_click(pos)
			if pick in s.open or s.lit.has(pick):break
			await settle()
			e._frame(g)
		if not (pick in s.open or s.lit.has(pick)):
			print("MISS ",pick," ",e._point(g,pick)," avail=",e.available(g)," ",s.open," ",s.lit.keys()," ",s.playing," ",g.status_label.text)
			return
		memory[pick]=s.cards[pick]
	assert(e.count_pairs(g)==10)
	note("Ressonància")
	note(label)
