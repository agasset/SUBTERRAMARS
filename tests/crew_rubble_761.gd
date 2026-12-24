extends "res://tests/biomes_views_757.gd"

func run():
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b761/rubble/"))
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g._p81_preview=preview
	g.add_child(preview)
	g._p81_enabled=false
	g.hide()
	for test in [[4,7,2,22,Vector2(296.3824,454.4413),Vector2(617.486,317.9075)],[5,11,2,24,Vector2(1777.943,676.2996),Vector2(1888.138,809.9194)],[4,6,3,6,Vector2(1750.974,297.8729),Vector2(1750.974,297.8729)],[6,3,17,16,Vector2(866.2269,432.2538),Vector2(866.2269,432.2538)]]:
		var file:="res://tmp/b639/survival761_CREW_0%d/Godot/app_userdata/SUBTERRA- MARS/d%d.sav"%[test[0],test[1]]
		g._restore_saved_game(g.LocalSaveStore.read_profile_file(file).game)
		g.current_cave_id=test[2]
		g.selected_cave=test[2]
		g.rockfall_corridor_id=test[3]
		g.unit_position=test[4]
		g.rockfall_position=test[5]
		g.rockfall_inside_trap=test[4]==test[5]
		g.rockfall_remaining=0
		var c:=g._corridor_by_id(test[3])
		assert(g.current_cave_id in [c.a,c.b])
		print("TEST ",test," lamp=",g.flashlight_on)
		g._begin_rockfall_work(c)
		print("WORK ",g.status_label.text," ",g.move_path.size())
		var prev:=g.unit_position
		for p in g.move_path:
			assert(g._segment_is_walkable(prev,p,true))
			assert(Geometry2D.get_closest_point_to_segment(g.rockfall_position,prev,p).distance_to(g.rockfall_position)>=14)
			prev=p
		assert(prev.distance_to(g.rockfall_position)<=25)
		for j in 800:
			g._process_gameplay(0.06)
			if g.rockfall_corridor_id<0:break
		assert(g.rockfall_corridor_id<0)
	print("RUBBLE OK")
	quit()
