extends SceneTree
const Game=preload("res://tests/orde_717.gd").TestGame
const Preview=preload("res://scripts/campaign_3d_preview.gd")
const OUT="res://docs/geotermiques_746/"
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
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b746/"))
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
	var geo:=g._geothermal
	for name in ["vent_hiss","vent_blast","vent_bleed"]:
		var clip:AudioStreamWAV=g.game_audio._effect_clip(name)
		var peak:=0
		var bytes:=clip.data
		for i in range(0,bytes.size(),2):
			peak=maxi(peak,absi(bytes.decode_s16(i)))
		print("AUDIO ",name," peak ",peak)
		assert(peak>2000 and peak<32767)
		if visual: assert(clip.save_to_wav(OUT+name+".wav")==OK)
	var profiles:={"kenji":13,"amara":16,"elena":10,"gabriel":4}
	for id in profiles:
		for phase in range(1,4):
			var d:int=profiles[id]+phase-1
			var path:="res://tmp/b639/survival717_%s/Godot/app_userdata/SUBTERRA- MARS/d%d.sav"%[id,d]
			g._restore_saved_game(preload("res://scripts/local_save_store.gd").read_profile_file(path).game)
			g.surface_mode=false
			g.dev_mode=visual
			g.world.drone_lit_rooms={}
			g.revealed_mask.fill(1)
			g.equipped_modifiers.clear()
			assert(geo.applicable(g))
			if visual:
				g._p81_enabled=true
				await preview.prepare_stratum(g,g.world.entry)
				preview.set_active(true)
			var sites:=[]
			for cave in g.world.caves:
				g.world.drone_lit_rooms[cave.id]=true
				place(cave.id,cave.position)
				geo.tick(g,0.01)
				var local:Dictionary=g.world[geo.KEY].rooms.get(cave.id,{})
				if not local.is_empty(): sites.append(cave.id)
			print("SITE ",id," ",d," vents ",sites.size())
			assert(sites.size()>=2)
			sites.sort_custom(func(i,j):return absf(g.world.caves[i].radius-96)<absf(g.world.caves[j].radius-96))
			var r:int=sites[0]
			var s:Dictionary=g.world[geo.KEY]
			var a:Dictionary=s.rooms[r]
			assert(s.stage==phase)
			var foot:Vector2=a.p
			var best:=-INF
			for i in 48:
				var pos:Vector2=a.p+Vector2.from_angle(PI*i/8.0)*(25-6*(i/16))
				if not g._segment_is_walkable(pos,pos,true) or g._cave_at_position(pos)!=r: continue
				var score:float=absf(pos.x-a.p.x)+minf(15,g._distance_to_cave_boundary(pos,g.world.caves[r]))
				if g._fauna_ground_is_clear(pos,r): score+=7
				if score>best:
					best=score
					foot=pos
			place(r,foot)
			geo.tick(g,0.1)
			assert(a.phase=="idle")
			await photo("d%d_inici"%phase)
			geo.tick(g,a.left+0.1)
			assert(a.phase=="warning")
			assert(not geo.click(g,geo.panel(g).get_center()))
			if phase==1: await photo("d1_avis")
			geo.tick(g,a.left+0.1)
			assert(a.phase=="jet")
			if phase==1:
				await photo("d1_raig")
				place(r,a.p)
				s.heat=0.0
				g.equipped_modifiers.vestit="suit_hot"
				geo.tick(g,0.5)
				var protected_heat:float=s.heat
				g.equipped_modifiers.clear()
				geo.tick(g,0.5)
				assert(s.heat-protected_heat>2*protected_heat)
				s.heat=83.0
				geo.tick(g,0.3)
				assert(geo.effort(g)>1)
				await photo("d1_calor")
			if phase==3:
				# Deixem créixer la pressió sense forçar-ne el valor.
				for i in 20:
					if a.phase=="warning" and a.large: break
					geo.tick(g,a.left+0.01)
				assert(s.pressure==100)
				assert(a.phase=="warning" and a.large and a.left>4.9)
				await photo("d3_avis")
				geo.tick(g,a.left+0.4)
				assert(a.phase=="blast" and s.eruptions==1)
				await photo("d3_erupcio")
				var before:float=s.heat
				var safe:=false
				for i in 48:
					var away:Vector2=a.p+Vector2.from_angle(i*2.4)*40
					if g._cave_at_position(away)!=r or not g._segment_is_walkable(away,away,true): continue
					place(r,away)
					geo.tick(g,0.5)
					assert(s.heat<=before+2)
					safe=true
					break
				assert(safe)
				if not visual:
					reload_state()
					s=g.world[geo.KEY]
					a=s.rooms[r]
					assert(a.phase=="blast" and a.left>0 and s.eruptions==1)
					place(g.world.entry,g.world.caves[g.world.entry].position)
					geo.tick(g,0.1)
					place(r,a.p)
					geo.tick(g,0.1)
					assert(a.phase=="cool" and s.eruptions==1)
			if a.phase!="cool": geo.tick(g,a.left+0.1)
			assert(a.phase=="cool")
			place(r,foot)
			geo.tick(g,2.7)
			assert(geo.effort(g)==1)
			await photo("d%d_fred"%phase)
			if phase>=2:
				if visual and phase==2:
					if is_instance_valid(g.action_notice_panel): g.action_notice_panel.hide()
					g.ui_root.show()
					g._layout_panels()
					g._layout_room_controls()
					g._refresh_room_progress(true)
					await photo("d2_hud")
					assert(not g._over_ui(geo.panel(g).get_center()))
					g.ui_root.hide()
				g._handle_world_left_click(geo.panel(g).get_center())
				assert(a.relieved and s.released==1 and s.pressure==0)
				assert(not geo.click(g,geo.panel(g).get_center()))
				await photo("d%d_refugi"%phase)
			reload_state()
			s=g.world[geo.KEY]
			assert(s.rooms[r].relieved==(phase>=2))
			if phase==3:
				r=sites[1]
				a=s.rooms[r]
				place(r,a.p)
				for k in 3: geo.tick(g,a.left+0.01)
				assert(a.phase=="cool")
				assert(geo.click(g,geo.panel(g).get_center()))
				assert(s.stable and s.released==2)
				reload_state()
				assert(g.world[geo.KEY].stable)
				place(sites[0],foot)
				geo.tick(g,90)
				assert(g.world[geo.KEY].eruptions==1)
				await photo("d3_estable")
			preview.set_active(false)
			g._p81_enabled=false
			g.hide()
		if visual: break
	print("GEOTHERMAL OK")
	quit()

func reload_state():
	g._isolated_campaign_preview=false
	assert(g._save_active_profile())
	g._isolated_campaign_preview=true
	assert(g._resume_autosave())
