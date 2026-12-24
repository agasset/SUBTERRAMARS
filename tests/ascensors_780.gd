extends SceneTree
class Review extends "res://scripts/organism_preview.gd".PreviewGame:
	var old:=false
	func _field_carriage()->Texture2D:
		if old:return null
		return super._field_carriage()
const OUT="res://docs/ascensors_780/"
func _initialize():
	run.call_deferred()

func run():
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1280,800)
	var g:=Review.new()
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	var p:=preload("res://scripts/campaign_3d_preview.gd").new()
	g._p81_preview=p
	g.add_child(p)
	p.show_legend=false
	g._p81_enabled=false
	g.hide()
	var seed_id:=134028 if OS.get_cmdline_user_args().is_empty() else int(OS.get_cmdline_user_args()[0])
	assert(await g._new_world(seed_id))
	await g._arrive_at_level_one()
	var depths: Array = [1,4,7,10,13,16,19,20]
	var args:=OS.get_cmdline_user_args()
	if args.size()>1:
		depths.clear()
		for value in args.slice(1):depths.append(int(value))
	for stage in depths:
		var d:=mini(stage,20)
		g.hide()
		p.helmet_mode=false
		p.set_active(false)
		g._p81_enabled=false
		g.old=false
		if d>1:await g._change_underground_level(d,-1)
		var profile:=g._biome_at_depth(d)
		var id:int=g.world.entry
		var room:Dictionary=g.world.caves[id]
		g.ui_root.hide()
		g.analysis_mode=true
		g.surface_mode=false
		g.current_cave_id=id
		g.selected_cave=id
		g.revealed_mask.fill(1)
		g.world.drone_lit_rooms={}
		for c in g.world.caves:
			g.world.drone_lit_rooms[c.id]=true
			g.explored_caves[c.id]=true
		g._ensure_solid_room_rocks()
		g._p81_enabled=true
		await p.prepare_stratum(g,id)
		p.set_active(true)
		g.show()
		var focus:Vector2=room.position
		var z:=6.0 if d>=19 else 2.8
		for e in g._visible_exits_for_cave(id):
			var diff:=g._render_project_delta(e.position-room.position)
			z=minf(z,minf(510/maxf(1,absf(diff.x)),270/maxf(1,absf(diff.y))))
		focus=g._level_access_position(id)
		assert(g._has_level_elevator(id) and not g._is_unopened_shaft(id))
		assert(g._base_mask_reaches_exits(g.world.walkable_mask,room))
		assert(g._field_carriage()==g.FIELD_CARRIAGES[profile])
		print("VIEW ",profile," ",d," ",id+1)
		for detail in [false,true]:
			g.unit_position=focus
			if detail:
				for dx in [26,-26,20,-20]:
					var side:=focus+Vector2(dx,6)
					if g._segment_is_walkable(focus,side,true):
						g.unit_position=side
						break
			for old in [true,false]:
				g.old=old
				g.zoom_level=13.0 if detail else z
				g._focus_world_position(focus+Vector2.UP*17 if detail else room.position,g.zoom_level)
				assert(g._descent_shaft_hit(g._world_to_screen(focus),id))
				for i in 4:
					p.sync(g)
					g._p94_sync_fog()
					g.queue_redraw()
					await process_frame
				await RenderingServer.frame_post_draw
				var img:=root.get_texture().get_image()
				var path:=OUT+str(seed_id)+"_"+str(profile)+("_abans" if old else "_ara")+("_detall" if detail else "_general")
				assert(img.save_jpg(path+".jpg",0.96)==OK)
				img.resize(420,263,Image.INTERPOLATE_LANCZOS)
				assert(img.save_jpg(path+"_mini.jpg",0.95)==OK)
	print("LIFTS OK")
	quit()
