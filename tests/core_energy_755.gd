extends "res://tests/orde_717.gd"
var visual:=false
var preview:=preload("res://scripts/campaign_3d_preview.gd").new()

func capture(tag:String):
	if not visual:return
	g.show()
	if is_instance_valid(g.action_notice_panel):g.action_notice_panel.hide()
	for i in 4:
		preview.sync(g)
		g.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_jpg("res://docs/nucli_755/"+tag+".jpg",0.96)==OK)

func tap(pos:Vector2):
	if g.ui_root.visible and g._over_ui(pos):
		for child in g.ui_root.get_children():
			if child is Control and child.visible and child.get_global_rect().has_point(pos):print("OVER ",pos," ",child.name," ",child.get_global_rect()," ",child.get_script()," ",child.mouse_filter," ",child.get_children())
		assert(false)
	g._handle_world_left_click(pos)

func movie(auto:bool):
	assert(g._intro_playing)
	var seen:=[]
	while g._intro_playing:
		for layer in g.get_children():
			if not layer is CanvasLayer or layer.is_queued_for_deletion(): continue
			for c in layer.get_children():
				if c.get_script()!=g.MissionEnding: continue
				var idx:=floori(c.elapsed/c.SHOT)
				var key:String=("secret" if c.secret else "personal")+str(idx)
				if not key in seen:seen.append(key)
				if visual and auto and idx==2 and c.elapsed-idx*c.SHOT>2 and not shots.has(key):
					shots[key]=true
					await RenderingServer.frame_post_draw
					assert(root.get_texture().get_image().save_jpg("res://docs/nucli_755/"+key+".jpg",0.96)==OK)
		await process_frame
	var expected:=[]
	if auto:
		for i in g.MissionEnding.MAIN.size():expected.append("personal"+str(i))
	for i in g.MissionEnding.SECRET.size():expected.append("secret"+str(i))
	print("MOVIE ",seen.size()," expected ",expected.size())
	assert(seen==expected)
	await process_frame

func run():
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b755/"))
	visual="view" in OS.get_cmdline_user_args()
	root.size=Vector2i(1440,900)
	root.add_child(g)
	g.set_process(false)
	g.hide()
	g._p81_preview=preview
	g.add_child(preview)
	g._p81_enabled=false
	preview.show_legend=false
	preview.set_active(false)
	var data:Dictionary=FileAccess.open(base("kenji")+"altar717.bin",FileAccess.READ).get_var(false)
	for n in NAMES:
		if n=="kenji":continue
		var won:=completed(n)
		data.crew_archive[won.astronaut_id]=g.CareerHall.archive(g,won)
	assert(g._valid_saved_game(data))
	g._restore_saved_game(data)
	g.selected_cave=g.current_cave_id
	var e:=g._core_energy
	assert(g._story_winners().size()==5 and not e._can_replay(g) and e.available(g))
	assert(not g.world.has(e.KEY))
	var r:Dictionary=g.world.caves[g.selected_cave]
	print("CORE ",r.id," seed ",g.world.seed)
	g.unit_position=r.position+Vector2(0.65,0.27)*g.CoreAltar.radius(g,r)
	g.zoom_level=4.4
	g._focus_world_position(r.position,4.4)
	if visual:
		g.dev_mode=true
		g.revealed_mask.fill(1)
		g._p81_enabled=true
		await preview.prepare_stratum(g,g.current_cave_id)
		preview.set_active(true)
	g.show()
	g.ui_root.show()
	g._layout_panels()
	await process_frame
	await capture("hud")
	var panel:Vector2=g._threshold.panel(g).get_center()
	tap(panel)
	var s:Dictionary=g.world[e.KEY]
	var wrong:=1
	while s.cards[wrong]==s.cards[0]:wrong+=1
	tap(e._point(g,0))
	tap(e._point(g,0))
	assert(s.open.size()==1)
	tap(e._point(g,wrong))
	assert(s.open.size()==2 and e.count_pairs(g)==0)
	await capture("error")
	tap(panel)
	assert(not s.playing)
	tap(panel)
	g.show()
	g.ui_root.show()
	for v in range(1,11):
		var a:int=s.cards.find(v)
		var b:int=s.cards.rfind(v)
		assert(a!=b)
		tap(e._point(g,a))
		if v==1:await capture("primera")
		tap(e._point(g,b))
		assert(e.count_pairs(g)==v and g.placed_relics.size()==20)
		if v==5:
			await capture("meitat")
			if not visual:
				assert(g._resume_autosave())
				g.selected_cave=g.current_cave_id
				g.show()
				g.ui_root.show()
				g._layout_panels()
				await process_frame
				tap(g._threshold.panel(g).get_center())
				tap(g._threshold.panel(g).get_center())
				assert(e.count_pairs(g)==5 and g.world[e.KEY].cards==s.cards)
				s=g.world[e.KEY]
				print("DISK 5 OK ",e.available(g),g.camera_offset,g._threshold.panel(g),s.playing)
		if v==9:await capture("nou")
	await capture("energia")
	assert(not e._can_replay(g))
	print("TEN OK")
	AudioServer.playback_speed_scale=6.0
	Engine.time_scale=5.0
	tap(g._threshold.panel(g).get_center())
	await movie(true)
	assert(g.expedition_completed and g.victory_dialog.visible and e._can_replay(g))
	g.victory_dialog.hide()
	Engine.time_scale=1.0
	await capture("final")
	if not visual:
		assert(g._resume_autosave())
		g.selected_cave=g.current_cave_id
		assert(e.count_pairs(g)==10 and e._can_replay(g))
		Engine.time_scale=6
		tap(g._threshold.panel(g).get_center())
		await movie(false)
	print("CORE ENERGY OK")
	quit()
