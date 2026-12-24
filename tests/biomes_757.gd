extends "res://tests/balance_698.gd"

var output_dir:="res://tmp/b757/"

func shop():
	var args:=OS.get_cmdline_user_args()
	if ("kit_first" in args or ("finish_kit" in args and g.owned_modifiers.size()>=6)) and g.current_level==1 and g.mining_tool>=2:
		for id in g.CampaignRules.required_modifiers(g._biome_at_depth(4)):
			if not g.owned_modifiers.has(id) and g._can_upgrade_equipment(g.MODIFIER_MATERIAL_COST,g.MODIFIER_RESEARCH_COST):
				g._apply_equipment_modifier(id)
				note("Certificat "+id)
	super.shop()
	if "cells" in args and g.current_level==1 and g.owned_modifiers.size()>=7:
		for i in 5:
			if g.defence_state.weapon_batteries>=5 or g.materials_in_pack<1:break
			g.defence_system.buy_weapon_battery(g)
		note("Reserva de polsos")

func run():
	assert("biomes757" in OS.get_cmdline_user_args())
	var profile:="survival757"
	if blind:
		profile="survival765_"+crew
		output_dir="res://tmp/b765/"+crew+"/"
	if "crew761" in OS.get_cmdline_user_args():
		profile="survival761_"+crew
		output_dir="res://tmp/b761/"+crew+"/"
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b639/"+profile+"/"))
	AudioServer.playback_speed_scale=4
	await super.run()

func cross(link:Dictionary):
	for i in 230:
		if not g._oxide_faults.blocked(g,link.id,g.current_cave_id):break
		await advance()
	return await super.cross(link)

func archive(label:String):
	var f:=FileAccess.open(output_dir+"%02d_%s.bin"%[g.current_level,label],FileAccess.WRITE)
	f.store_var(g._capture_saved_game())
	f.close()

func snap(label:String):
	if label=="Entrada":
		var active:=[]
		for m in [g._oxide_faults,g._garden_ecology,g._glacial_cycle,g._crystal,g._geothermal,g._abyss,g._threshold]:
			if m.applicable(g):
				active.append(m.KEY)
				assert(g.world.has(m.KEY),m.KEY)
			else:assert(not g.world.has(m.KEY),m.KEY)
		assert(active.size()==int(g.current_level<20))
		print("BIOME ",g.current_level," ",g._biome_at_depth(g.current_level)," ",active)
	if label=="Relíquia":archive("site")
	if label=="Recuperada" and g.current_level==19:
		var sphere:=g._threshold._sphere(g)
		for k in 500:
			await advance()
			var orbit:Dictionary=g.world.threshold_orbit_v1
			if orbit.locks==3:break
			# Una esquiva pot allunyar l'explorador del radi de l'esfera.
			if not g.moving and g.unit_position.distance_to(sphere.position)>36:
				g._handle_move_order(g._world_to_screen(sphere.position),{"explore_room":sphere.cave_id,"position":sphere.position})
				continue
			if not g.moving and not orbit.echoes.is_empty() and absf(orbit.turn-0.5)<0.08:
				g._handle_world_left_click(g._threshold.panel(g).get_center())
		assert(g.world.threshold_orbit_v1.locks==3)
		archive("orbit")
		note("Òrbites")
	if label=="Pedestals 20":
		assert(g.inactive_levels[19].world.threshold_orbit_v1.locks==3)
		var e:=g._core_energy
		g._handle_world_left_click(g._threshold.panel(g).get_center())
		var cards:Array=g.world[e.KEY].cards
		for v in range(1,11):
			for i in [cards.find(v),cards.rfind(v)]:
				await advance()
				g._handle_world_left_click(e._point(g,i))
			assert(e.count_pairs(g)==v)
			if v==5:archive("half")
		note("Ressonància")
		archive("power")
	if label=="Activat":archive("final")
	await super.snap(label)
