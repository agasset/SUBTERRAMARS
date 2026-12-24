extends SceneTree
const Game=preload("res://tests/orde_717.gd").TestGame
const Preview=preload("res://scripts/campaign_3d_preview.gd")
const OUT="res://docs/cristallines_743/"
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
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b743/"))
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
	var prism:=g._crystal
	for i in 3:
		var clip:AudioStreamWAV=g.game_audio._effect_clip(prism.NOTES[i])
		if visual: assert(clip.save_to_wav(OUT+prism.NOTES[i]+".wav")==OK)
		var data:=clip.data
		# Els harmònics poden afegir creuaments per zero. Mesurem el pic espectral.
		var hz:=0
		var peak:=0.0
		for f in range(400,701,2):
			var re:=0.0
			var im:=0.0
			for k in range(0,data.size()/2,4):
				var phase:=TAU*f*k/clip.mix_rate
				var value:=data.decode_s16(2*k)
				re+=value*cos(phase)
				im+=value*sin(phase)
			if re*re+im*im>peak:
				peak=re*re+im*im
				hz=f
		print("TONE ",i," ",hz)
		assert(absf(hz-prism.HZ[i])<4)
	var profiles:={"kenji":16,"amara":7,"elena":13,"gabriel":10}
	for id in profiles:
		for phase in range(1,4):
			var d:int=profiles[id]+phase-1
			var path:="res://tmp/b639/survival717_%s/Godot/app_userdata/SUBTERRA- MARS/d%d.sav"%[id,d]
			g._restore_saved_game(preload("res://scripts/local_save_store.gd").read_profile_file(path).game)
			g.surface_mode=false
			g.dev_mode=visual
			g.world.drone_lit_rooms={}
			g.revealed_mask.fill(1)
			assert(prism.applicable(g))
			if visual:
				g._p81_enabled=true
				await preview.prepare_stratum(g,g.world.entry)
				preview.set_active(true)
			var r:=-1
			var best:=-INF
			var count:=0
			for cave in g.world.caves:
				g.world.drone_lit_rooms[cave.id]=true
				place(cave.id,cave.position)
				prism.tick(g,0.01)
				var local:Dictionary=g.world[prism.KEY].rooms.get(cave.id,{})
				if local.is_empty(): continue
				count+=1
				var score:float=-absf(cave.radius-90)-cave.position.distance_to(local.p)
				if score>best:
					best=score
					r=cave.id
			print("SITE ",id," ",d," room ",r," / ",count)
			assert(r>=0)
			var state:Dictionary=g.world[prism.KEY]
			var a:Dictionary=state.rooms[r]
			assert(state.stage==phase and a.seq.size()==[1,2,4][phase-1])
			var foot:Vector2=a.p
			var clearance:=-INF
			for j in 48:
				var pos:Vector2=a.p+Vector2.from_angle(PI*j/8.0)*(32-6*(j/16))
				if not g._segment_is_walkable(pos,pos,true) or g._cave_at_position(pos)!=r: continue
				var score:float=absf(pos.x-a.p.x)+minf(15,g._distance_to_cave_boundary(pos,g.world.caves[r]))
				if g._fauna_ground_is_clear(pos,r): score+=7
				for sites in [g.material_sites,g.flora_sites,g.fauna_sites]:
					if sites.has(r) and pos.distance_to(sites[r])<18: score-=30
				if score>clearance:
					foot=pos
					clearance=score
			place(r,foot)
			prism.tick(g,0.01)
			assert(prism._near(g,a))
			await photo("d%d_inici"%phase)
			if visual and phase==3:
				if is_instance_valid(g.action_notice_panel): g.action_notice_panel.hide()
				g.ui_root.show()
				g._layout_panels()
				g._layout_room_controls()
				g._refresh_room_progress(true)
				await photo("d3_hud")
				for index in 4:
					assert(not g._over_ui(prism.button(g,index).get_center()))
				g.ui_root.hide()
			var listen:=prism.button(g,0).get_center()
			assert(prism.click(g,listen))
			for j in a.seq.size():
				assert(prism._note==a.seq[j] and prism._next==j+1)
				if j==0: await photo("d%d_eco"%phase)
				prism.tick(g,0.86)
			assert(prism.click(g,prism.button(g,1+(a.seq[0]+1)%3).get_center()))
			assert(prism._error and a.step==0)
			if phase==2: await photo("d2_error")
			var quartz:=g.quartz_in_pack
			for j in a.seq.size():
				var hit:=prism.button(g,a.seq[j]+1).get_center()
				g._handle_world_left_click(hit)
				assert(a.step==j+1)
				if j==0 and phase>1:
					await photo("d%d_parcial"%phase)
					assert(prism.click(g,listen))
					for note in a.seq: prism.tick(g,0.86)
					assert(a.step==1)
					if not visual:
						reload_state()
						place(r,foot)
						prism.tick(g,0.01)
						state=g.world[prism.KEY]
						a=state.rooms[r]
						assert(a.step==1)
			assert(state.pending and state.solved==r)
			await photo("d%d_geoda"%phase)
			g.materials_in_pack=g._backpack_capacity()
			assert(prism.click(g,prism.panel(g).get_center()))
			assert(state.pending and g.quartz_in_pack==quartz)
			reload_state()
			place(r,foot)
			prism.tick(g,0.01)
			state=g.world[prism.KEY]
			assert(state.pending and state.solved==r)
			g.materials_in_pack=0
			g.magnetite_in_pack=0
			g.backpack_integrity=100
			assert(prism.click(g,prism.panel(g).get_center()))
			assert(not state.pending and g.quartz_in_pack==quartz+1)
			reload_state()
			place(r,foot)
			assert(not prism.click(g,prism.panel(g).get_center()) and g.quartz_in_pack==quartz+1)
			preview.set_active(false)
			g._p81_enabled=false
			g.hide()
		if visual: break
	print("CRYSTAL OK")
	quit()

func reload_state():
	g._isolated_campaign_preview=false
	assert(g._save_active_profile())
	g._isolated_campaign_preview=true
	assert(g._resume_autosave())
