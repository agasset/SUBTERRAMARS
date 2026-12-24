extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
const Preview = preload("res://scripts/campaign_3d_preview.gd")
const D="res://docs/art_639/casc_final/"
var g: Harness.PreviewGame
var p: Preview

func _initialize():
	run.call_deferred()

func key(k:Key,pressed:bool):
	var ev:=InputEventKey.new()
	ev.keycode=k
	ev.physical_keycode=k
	ev.pressed=pressed
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

func action(k:Key):
	var ev:=InputEventKey.new()
	ev.keycode=k
	ev.pressed=true
	p._input(ev)

func capture(name:String):
	for i in 3:
		p.sync(g)
		g.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(D+name+".png")==OK)

func find_exit()->Dictionary:
	var best:={}
	var score:=-3.0
	for link in g.world.corridors:
		for end in ["a","b"]:
			var v:Vector2=link["direction_"+end].normalized()
			var point:Vector2=link["exit_"+end]
			var origin:=point-v*12.0
			var goal:=point+v*12.0
			if g._cave_at_position(origin)!=link[end] or g._cave_at_position(goal)!=-1: continue
			if not g._segment_is_walkable(origin,goal,true): continue
			if not g._point_inside_corridor(goal,link): continue
			var clear:=true
			for i in range(-12,13):
				var at:=point+v*i
				if not g._point_inside_cave_id(at,link[end]) and not g._point_inside_corridor(at,link):clear=false
			if not clear: continue
			var value:=absf(v.x)-absf(v.y+0.20)*0.4
			if value>score:
				score=value
				best={"room":link[end],"id":link.id,"origin":origin,"v":v,"point":point}
	return best

func walk(k:Key,axis:Vector2,distance:float)->float:
	var initial:=g.unit_position
	key(k,true)
	for i in 75:
		g._process_gameplay(1.0/60.0)
		if (g.unit_position-initial).dot(axis)>=distance:break
	key(k,false)
	print("KEY ",OS.get_keycode_string(k)," ",(g.unit_position-initial).dot(axis)," pos ",g.unit_position," status ",g.status_label.text.left(55))
	return (g.unit_position-initial).dot(axis)

func run():
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b639/"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(D))
	g=Harness.PreviewGame.new()
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	g._p81_enabled=false
	g.hide()
	assert(g._resume_autosave())
	p=Preview.new()
	g._p81_preview=p
	g.add_child(p)
	p.show_legend=false
	var args:=OS.get_cmdline_user_args()
	if args.is_empty(): args=PackedStringArray(["1","4","7","10","13","16","19","20"])
	for arg in args:
		var depth:=int(arg)
		g.hide()
		p.set_active(false)
		g._p81_enabled=false
		if g.current_level!=depth: await g._change_underground_level(depth,-1)
		assert(g.current_level==depth)
		var biome:=g._biome_at_depth(depth)
		g.ui_root.hide()
		g.dev_mode=false
		g.surface_mode=false
		g.analysis_mode=true
		g.rockfall_cooldown=500
		g.revealed_mask.fill(1)
		g.world.drone_lit_rooms={}
		for room in g.world.caves:
			g.explored_caves[room.id]=true
			g.world.drone_lit_rooms[room.id]=true
		for link in g.world.corridors:
			g.walked_gallery_spans[link.id]=[link.points]
			g.completed_gallery_traces[link.id]=true
		var c:=find_exit()
		assert(not c.is_empty())
		g.unit_position=c.origin
		g.current_cave_id=c.room
		g.selected_cave=c.room
		g.explorer_facing=c.v
		g.moving=false
		g.move_path.clear()
		g.zoom_level=4.0
		g._focus_world_position(c.point,g.zoom_level)
		g._p81_enabled=true
		p.set_active(true)
		await p.prepare_stratum(g,c.room)
		g.show()
		var tag:="%02d_"%biome
		print("TEST ",biome," depth ",depth," room ",c.room+1," gallery ",c.id+1," axis ",c.v)
		await capture(tag+"sala")
		action(KEY_F11)
		assert(p.helmet_mode)
		action(KEY_ESCAPE)
		assert(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE)
		var click:=InputEventMouseButton.new()
		click.pressed=true
		click.button_index=MOUSE_BUTTON_LEFT
		p._input(click)
		assert(Input.mouse_mode==Input.MOUSE_MODE_CAPTURED)
		var motion:=InputEventMouseMotion.new()
		motion.relative=Vector2(12,-5)
		var yaw:=p.helmet_yaw
		p._input(motion)
		assert(p.helmet_yaw>yaw and p.helmet_pitch>0)
		motion.relative= -motion.relative
		p._input(motion)
		await capture(tag+"boca")
		print("SURFACES ",p.mesh_node.mesh.get_surface_count()," rooms ",g.world.caves.size()," links ",g.world.corridors.size())
		var view:=p.cam.global_basis
		var axis:=Vector2(-view.z.x,-view.z.z).normalized()
		var right:=Vector2(view.x.x,view.x.z).normalized()
		assert(axis.dot(c.v)>0.999)
		var a:=walk(KEY_A,-right,1.1)
		var d:=walk(KEY_D,right,maxf(1.1,a))
		var w:=walk(KEY_W,axis,22.0)
		var in_link:bool=g._cave_at_position(g.unit_position)<0 and g.inspection_corridor_id==c.id
		await capture(tag+"galeria")
		var s:=walk(KEY_S,-axis,w)
		var returned:bool=g._cave_at_position(g.unit_position)==c.room and g.unit_position.distance_to(c.origin)<2.0
		action(KEY_F11)
		assert(not p.helmet_mode)
		await capture(tag+"retorn")
		print("RESULT ",biome," ",a>0.5 and d>0.5 and w>=22 and s>=w and in_link and returned," link ",in_link," return ",returned)
		assert(a>0.5 and d>0.5 and w>=22 and s>=w and in_link and returned)
	p.set_active(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	g.queue_free()
	await process_frame
	await process_frame
	print("HELMET_DONE")
	quit()
