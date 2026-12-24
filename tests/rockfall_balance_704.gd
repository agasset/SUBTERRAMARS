extends SceneTree

const Harness = preload("res://scripts/organism_preview.gd")

func _initialize():
	run.call_deferred()

func run():
	var g:=Harness.PreviewGame.new()
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	g.hide()
	g._p81_preview=preload("res://scripts/campaign_3d_preview.gd").new()
	g.add_child(g._p81_preview)
	g._p81_enabled=false
	# Microprova geomètrica independent de la supervivència. La partida no es desa.
	for row in [["q6",4,7,13,Vector2(966.3927,926.9824),Vector2(895.8785,887.3086)],["p1",13,16,3,Vector2(905,135),Vector2(960.8466,207.5649)]]:
		var path:="res://tmp/b639/survival698_%s/Godot/app_userdata/SUBTERRA- MARS/d%d.sav"%[row[0],row[1]]
		var data:=g.LocalSaveStore.read_profile_file(path)
		g._restore_saved_game(data.game)
		assert(g.current_level==row[1] and not g.dev_mode)
		g.current_cave_id=row[2]
		g.unit_position=row[4]
		var gallery:Dictionary
		for c in g.world.corridors:
			if row[2] in [c.a,c.b] and row[3] in [c.a,c.b]:
				gallery=c
				break
		assert(not gallery.is_empty())
		g.rockfall_corridor_id=gallery.id
		g.rockfall_position=row[5]
		g.rockfall_remaining=g.ROCKFALL_SECONDS
		g._reveal_entire_room(g.world.caves[row[2]])
		g._reveal_corridor_access(gallery)
		g._begin_rockfall_work(gallery)
		print("APPROACH ",row[1]," ",gallery.id+1," ",g.status_label.text," ",g.move_path)
		assert(g.moving and g._rockfall_approach_id==gallery.id)
		var prev:=g.unit_position
		for pt in g.move_path:
			assert(g._segment_is_walkable(prev,pt))
			assert(Geometry2D.get_closest_point_to_segment(row[5],prev,pt).distance_to(row[5])>=14)
			prev=pt
		assert(prev.distance_to(row[5])>=16 and prev.distance_to(row[5])<=25)
		for j in 400:
			if g.rockfall_clear_remaining>0:break
			g._process_gameplay(0.06)
		assert(g.rockfall_clear_remaining>0)
	print("APPROACH OK")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
