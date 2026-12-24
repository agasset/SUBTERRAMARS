extends SceneTree
const Review=preload("res://scripts/organism_preview.gd").PreviewGame
const OUT="res://docs/boques_784/"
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
	var seed_id:=134028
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
		if d>1:await g._change_underground_level(d,-1)
		var profile:=g._biome_at_depth(d)
		var goal:Vector2={1:Vector2.UP,7:Vector2.LEFT,16:Vector2.DOWN,4:Vector2.RIGHT,10:Vector2.UP,13:Vector2.LEFT,19:Vector2.DOWN,20:Vector2.RIGHT}[profile]
		var best:=-INF
		var point:=Vector2.ZERO
		var axis:=Vector2.ZERO
		var id:=-1
		var cid:=-1
		for link in g.world.corridors:
			for end in ["a","b"]:
				var v:Vector2=link["direction_"+end].normalized()
				var at:Vector2=link["exit_"+end]
				if g._cave_at_position(at-v*18)!=link[end] or g._cave_at_position(at+v*24)!=-1:continue
				if not g._segment_is_walkable(at-v*18,at+v*24,true) or not g._point_inside_corridor(at+v*24,link):continue
				var score:=goal.dot(v)
				if score>best:
					best=score
					point=at
					axis=v
					id=link[end]
					cid=link.id
		assert(id>=0)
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
		g.unit_position=point-axis*18
		await p.prepare_stratum(g,id)
		p.set_active(true)
		g.show()
		g._focus_world_position(point+Vector2.UP*16,6.0)
		print("MOUTH ",profile," room ",id+1," gallery ",cid," axis ",axis)
		for direction in [1,-1]:
			g.explorer_facing=axis*direction
			var distances:=[-18,-9,0,10,24]
			if direction<0:distances.reverse()
			for i in distances.size():
				g.unit_position=point+axis*distances[i]
				g.current_cave_id=g._cave_at_position(g.unit_position)
				for frame in 3:
					p.sync(g)
					g.queue_redraw()
					await process_frame
				await RenderingServer.frame_post_draw
				var img:=root.get_texture().get_image()
				var path:=OUT+str(profile)+"_"+args[0]+("_anada_" if direction==1 else "_tornada_")+str(i)
				assert(img.save_jpg(path+".jpg",0.95)==OK)
				img.resize(384,240,Image.INTERPOLATE_LANCZOS)
				img.save_jpg(path+"_mini.jpg",0.95)
	print("MOUTHS OK")
	quit()
