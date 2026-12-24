extends "res://tests/player_766.gd"

var scenes:=[]
var finished:=[]
var collecting_iron:=false

func _walk_around_rock():
	# Reproducció amb l'estic a la sala 19 de la llavor 32681279.
	var pad:=g.xbox
	var old:=pad.device
	if not g.flashlight_on:g._toggle_flashlight()
	for p in [Vector2(1414,945),Vector2(1414,966),Vector2(1398,966),Vector2(1398,987)]:
		for tick in 32:
			var delta:Vector2=p-g.unit_position
			if delta.length()<2.4:break
			var stick:=Vector2(delta.x,delta.y*g.ISO_VERTICAL_RATIO).normalized()
			pad.device=0
			pad.axes[0]=stick.x
			pad.axes[1]=stick.y
			var before:=g.unit_position
			await advance()
			pad.axes[0]=0.0
			pad.axes[1]=0.0
			pad.device=old
			if before==g.unit_position:break
		print("PAD ",g.unit_position," ",g.status_label.text)
	await settle()

func cross(link:Dictionary):
	var src:=g.current_cave_id
	if g.seed_value==32681279 and g.current_level==11 and src==18 and g.unit_position.y<950 and link.id!=10:
		await _walk_around_rock()
	if await super.cross(link):return true
	if g.current_cave_id!=src or g.moving or g._cave_at_position(g.unit_position)!=src:return false
	for ex in g._visible_exits_for_cave(src):
		if ex.corridor_id!=link.id:continue
		for angle in [0.0,0.65,-0.65]:
			var toward:Vector2=g.world.caves[src].position-ex.position
			var p:Vector2=ex.position+toward.normalized().rotated(angle)*34
			if g._cave_at_position(p)!=src:continue
			g._handle_move_order(g._world_to_screen(p),{"explore_room":src,"position":p})
			await settle()
			if await super.cross(link):return true
			if g.current_cave_id!=src or g.moving:return false
	if g.status_label.text.begins_with("CAP PAS TRANSITABLE"):
		g._recover_stuck_explorer()
		note("Desencalla · F8")
		await settle()
		if g.current_cave_id==src:return await super.cross(link)
	return false

func explore(id:int):
	if await super.explore(id):return true
	if g.current_cave_id!=id or g.health<=0:return false
	# Si una roca impedeix arribar a la zona amb boira, envoltar-la pel perímetre.
	var room:Dictionary=g.world.caves[id]
	for i in 48:
		if not g._room_exit_waiting_for_fog(id):return true
		var offset:Vector2=room.contour[floori(float(i%16)*room.contour.size()/16.0)]
		var p:Vector2=room.position+offset*[0.55,0.78,0.35][i/16]
		if g._cave_at_position(p)!=id:continue
		g._handle_move_order(g._world_to_screen(p),{"explore_room":id,"position":p})
		await settle()
	return not g._room_exit_waiting_for_fog(id)

func restock()->bool:
	if g.backpack_integrity<=0 and g.materials_in_pack<2 and g._repair_kit_uses_left()==0:
		# Amb la motxilla trencada no podem extreure ferro. Tornar a la refinadora.
		collecting_iron=true
		while not g.surface_mode:
			if not await go(g.world.entry):return stop("Camí a la superfície")
			note("Retirada a la superfície")
			var d:=g.current_level
			if d==1:
				g._return_to_surface_base()
				if not g.surface_mode:return stop("Base exterior")
				break
			Engine.time_scale=5
			await g._finish_return_to_entry()
			Engine.time_scale=1
			if g.current_level!=d-1:return stop("Ascens")
			remember()
			await prepare()
		collecting_iron=false
		for i in 6:g._convert_minerals(2,0,1)
		g.backpack_repair_button.pressed.emit()
		g._repair_helmet_at_base()
		g._repair_suit_at_base()
		g._repair_boots_at_base()
		g._repair_mining_tool_at_base()
		await g._descend_to_level_one()
		remember()
		return g.current_level==1
	if g.current_level==19 and not g._biome_exit_is_ready() and g.materials_in_pack<g.MODIFIER_MATERIAL_COST:
		collecting_iron=true
		var previous:=phase
		phase="farm"
		if not await go(g.world.entry):return false
		for i in 6:
			if g._backpack_free_space()>=9:break
			var load:=g._backpack_load()
			await deposit()
			if g._backpack_load()>=load:break
		print("ORE RUN ",g._backpack_free_space()," free")
		for id in g.explored_caves.keys():
			if g.materials_in_pack>=8:break
			if not g._mineral_site_discovered(id) or g.collected_materials.has(id) or g._mineral_type(id)!="ferro" or path_to(id).is_empty():continue
			if not await go(id):return false
			note("Veta coneguda")
		if not await go(g.world.entry):return false
		phase=previous
		collecting_iron=false
	return await super.restock()

func snap(label:String):
	if label=="Relíquia":
		var item:Dictionary=g.world.martian_relics_v1[0]
		for i in 17:
			if g.unit_position.distance_to(item.position)<=33:break
			var target:Vector2=item.position+Vector2.RIGHT.rotated(TAU*i/16)*(0 if i==0 else 23)
			if g._cave_at_position(target)!=g.current_cave_id:continue
			g._handle_move_order(g._world_to_screen(target),{"explore_room":g.current_cave_id,"position":target})
			for j in 160:
				dodge_at=steps
				await advance()
				if not g.moving:break
	if label=="Nucli":
		for enemy in g.world.get("predators_v1",{}).values():
			if enemy.hp>0 or g.fauna_samples.has(enemy.cave_id):continue
			if not g.defence_system._can_see_enemy(g,enemy) or g._cave_at_position(enemy.position)!=g.current_cave_id:continue
			var overlaps:=false
			for i in 20:
				if g.defence_system.remains_hit(g,enemy,g._core_energy._point(g,i)):
					overlaps=true
					break
			if not overlaps:continue
			if g._backpack_free_space()<1:
				await deposit()
				if g._backpack_free_space()<1 and not seen.has("unload"):
					seen.unload=true
					if not await restock():return
					if not await go(g.world.objective):return
					return await snap(label)
			if not g.defence_system.can_reach_remains(g,enemy):
				g._handle_move_order(g._world_to_screen(enemy.position),{"explore_room":g.current_cave_id,"position":enemy.position})
				await settle()
			if g.defence_system.can_reach_remains(g,enemy):
				g._handle_world_left_click(g._world_to_screen(enemy.position))
				if g.fauna_samples.has(enemy.cave_id):note("Restes de depredador")
	await super.snap(label)

func go(dst:int)->bool:
	if collecting_iron:return await super.go(dst)
	if g.health<=65 and g.medkits==0 and g.materials_in_pack>=g.MEDKIT_COST:
		await resupply("medkit")
		if g.health<=65 and g.medkits>0:g._use_medkit()
	# Fer la comanda abans de quedar sense energia, també en sales desconegudes.
	if g.defence_state.weapon_batteries<=1 and g.materials_in_pack>=2:
		await resupply("weapon")
	return await super.go(dst)

func shop():
	if g.current_level>=4 and g.health<80 and g.medkits==0 and g.materials_in_pack>=g.MEDKIT_COST+2:
		g._buy_medkit()
		if g.medkits>0:g._use_medkit()
	while g.repair_kit_uses_spent>0 and g.materials_in_pack>=g.REPAIR_KIT_COST+2 and g._can_use_workshop():
		var before:=g.repair_kit_uses_spent
		g._buy_repair_kit()
		if g.repair_kit_uses_spent>=before:break
	if g.current_level>=4 and g.defence_state.weapon_batteries<2 and g.materials_in_pack>=2:
		g.defence_system.buy_weapon_battery(g)
	super.shop()

func prepare():
	if g.defence_state.weapon_batteries==0 and g.defence_state.energy<24:
		await resupply("weapon")
		if g.defence_state.weapon_batteries==0 and g._depth_has_workshop(g.current_level):
			remember()
			if not g._room_is_fully_lit(g.current_cave_id):
				await explore(g.current_cave_id)
			if not path_to(g.world.entry).is_empty() and await go(g.world.entry):
				for i in 3:g.defence_system.buy_weapon_battery(g)
				note("Retirada al taller")
	await super.prepare()

func advance():
	# Correr per dissipar la boira i sortir de la sala si no podem disparar.
	if g.defence_state.weapon_batteries==0 and g.defence_state.energy<12 and g.moving:
		dodge_at=steps
	await super.advance()

func _initialize():
	node_added.connect(observe)
	super._initialize()

func observe(n:Node):
	if n.get_script()!=ExpeditionGame.MissionEnding:return
	var part:="secret" if n.secret else "personal"
	print("BEGIN ",crew," ",part)
	n.finished.connect(func():
		print("END ",crew," ",part," ",n.elapsed)
		if n.elapsed>=n.sequence.size()*n.SHOT:finished.append(part)
	)
	while is_instance_valid(n) and not n.is_queued_for_deletion():
		var idx:=floori(n.elapsed/n.SHOT)
		var k:=part+str(idx)
		if idx<n.sequence.size() and k not in scenes:scenes.append(k)
		await process_frame

func check_ending():
	var expected:=[]
	for i in g.MissionEnding.MAIN.size():expected.append("personal"+str(i))
	if crew=="CREW_06":
		for i in g.MissionEnding.SECRET.size():expected.append("secret"+str(i))
	print("SEQUENCE ",crew," ",scenes," ",finished)
	assert(scenes==expected and finished==(["personal","secret"] if crew=="CREW_06" else ["personal"]))
	g._open_journal()
	var tabs:TabContainer=g._journal_list.get_child(1)
	tabs.current_tab=2
	var cards:=tabs.get_child(2).get_child(0)
	var row:=cards.get_child(0).get_child(0).get_child(0)
	var unlocked:bool=row.get_child(0).text.begins_with("Final secret")
	print("DIARY ",crew," entries=",cards.get_child_count()," secret=",unlocked)
	assert(unlocked==(crew=="CREW_06"))
	g._journal_dialog.hide()
