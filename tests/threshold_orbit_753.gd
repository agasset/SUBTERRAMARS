extends SceneTree
const Game=preload("res://tests/orde_717.gd").TestGame
const Preview=preload("res://scripts/campaign_3d_preview.gd")
const OUT="res://docs/llindar_753/"
var g:=Game.new()
var preview:=Preview.new()
var visual:=false
func _initialize():
	call_deferred("run")

func place(room:int,p:Vector2):
	g.selected_cave=room
	g.current_cave_id=room
	g.unit_position=p
	g.explored_caves[room]=true
	g.moving=false
	g.ui_root.hide()
	g.analysis_mode=true
	g.surface_mode=false
	g._focus_world_position(g.world.caves[room].position,5.4)

func photo(name:String):
	if not visual:return
	if not g._p81_enabled:
		g._p81_enabled=true
		await preview.prepare_stratum(g,g.current_cave_id)
		preview.set_active(true)
	g.show()
	for i in 4:
		preview.sync(g)
		g.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_jpg(OUT+name+".jpg",0.95)==OK)

func run():
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b753/"))
	visual="view" in OS.get_cmdline_user_args()
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1440,900)
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g._p81_enabled=false
	g._p81_preview=preview
	g.add_child(preview)
	preview.show_legend=false
	preview.set_active(false)
	g.hide()
	var orbit:=g._threshold
	for name in ["orbit_shift","orbit_lock","orbit_complete"]:
		var clip:AudioStreamWAV=g.game_audio._effect_clip(name)
		var peak:=0
		var bytes:=clip.data
		for i in range(0,bytes.size(),2):
			peak=maxi(peak,absi(bytes.decode_s16(i)))
		print("AUDIO ",name," peak ",peak)
		assert(peak>2000 and peak<32767)
		if visual: assert(clip.save_to_wav(OUT+name+".wav")==OK)
	for id in ["kenji","amara","elena","gabriel"]:
		var path:="res://tmp/b639/survival717_%s/Godot/app_userdata/SUBTERRA- MARS/d19.sav"%id
		g._restore_saved_game(preload("res://scripts/local_save_store.gd").read_profile_file(path).game)
		g.surface_mode=false
		g.dev_mode=visual
		g.world.drone_lit_rooms={}
		g.revealed_mask.fill(1)
		assert(orbit.applicable(g))
		if visual:
			g._p81_enabled=true
			await preview.prepare_stratum(g,g.world.entry)
			preview.set_active(true)
		orbit.tick(g,0.01)
		assert(orbit.speed_factor(g)==1 and orbit.tool_factor(g)==1)
		var s:Dictionary=g.world[orbit.KEY]
		var item:=orbit._sphere(g)
		assert(item.id==18 and g.collected_martian_relics.size()==18)
		var example:=-1
		var best:=-INF
		for cave in g.world.caves:
			g.world.drone_lit_rooms[cave.id]=true
			place(cave.id,cave.position)
			orbit.tick(g,0.1)
			if cave.id==g.world.entry: continue
			assert(s.room==cave.id)
			var score:float=-absf(cave.radius-96)
			if score>best and cave.id!=item.cave_id:
				best=score
				example=cave.id
		print("SITE ",id," ",example," sphere ",item.cave_id," rooms ",g.world.caves.size())
		place(example,g.world.caves[example].position+Vector2(7,0))
		s.clock=2.0
		orbit.tick(g,0.05)
		assert(is_equal_approx(orbit.speed_factor(g),1.22) and is_equal_approx(orbit.tool_factor(g),0.8))
		var low_speed:=g._movement_speed()
		await photo("lleu")
		orbit.tick(g,8)
		assert(orbit.speed_factor(g)<1 and is_equal_approx(orbit.tool_factor(g),1.4) and g._movement_speed()<low_speed)
		await photo("densa")
		var r:int=item.cave_id
		var foot:Vector2=item.position
		var clearance:=-INF
		for i in 32:
			var pos:Vector2=item.position+Vector2.from_angle(PI*i/16)*31
			if not g._segment_is_walkable(pos,pos,true) or g._cave_at_position(pos)!=r: continue
			var score:float=absf(pos.x-item.position.x)+minf(15,g._distance_to_cave_boundary(pos,g.world.caves[r]))
			if score>clearance:
				foot=pos
				clearance=score
		place(r,foot)
		orbit.tick(g,0.1)
		await photo("esfera")
		assert(not orbit.click(g,orbit.panel(g).get_center()))
		assert(g._try_collect_martian_relic(g._relic_hit_box(item.position).get_center()))
		var collected:=g.collected_martian_relics.duplicate()
		assert(collected.size()==19 and collected[18])
		orbit.tick(g,0.2)
		assert(s.echoes.size()==3)
		for echo in s.echoes: assert(collected.has(echo))
		if visual:
			g.ui_root.show()
			if is_instance_valid(g.action_notice_panel): g.action_notice_panel.hide()
			g._layout_panels()
			g._layout_room_controls()
			g._refresh_room_progress(true)
			await photo("hud")
			assert(not g._over_ui(orbit.panel(g).get_center()))
			g.ui_root.hide()
		var hit:=orbit.panel(g).get_center()
		g._handle_world_left_click(hit)
		assert(s.locks==0 and s.miss>0)
		await photo("error")
		for i in 3:
			for k in 100:
				if absf(s.turn-0.5)<0.02: break
				orbit.tick(g,0.05)
			assert(orbit._ready_to_lock(s))
			await photo("orbita%d"%(i+1))
			g._handle_world_left_click(hit)
			assert(s.locks==i+1 and g.collected_martian_relics==collected)
			assert(g.placed_relics.is_empty())
			if i==0:
				assert(orbit.click(g,hit) and s.locks==1)
				if not visual:
					reload_state()
					place(r,foot)
					s=g.world[orbit.KEY]
					orbit.tick(g,0.01)
					assert(s.locks==1 and s.echoes.size()==3)
		orbit.tick(g,0.5)
		await photo("estable")
		reload_state()
		place(r,foot)
		orbit.tick(g,0.01)
		assert(g.world[orbit.KEY].locks==3 and not orbit.click(g,hit))
		assert(orbit.speed_factor(g)==1.15 and orbit.tool_factor(g)==1.25)
		assert(g.collected_martian_relics==collected and g.placed_relics.is_empty())
		preview.set_active(false)
		g._p81_enabled=false
		g.hide()
		if visual: break
	print("THRESHOLD OK")
	quit()

func reload_state():
	g._isolated_campaign_preview=false
	assert(g._save_active_profile())
	g._isolated_campaign_preview=true
	assert(g._resume_autosave())
