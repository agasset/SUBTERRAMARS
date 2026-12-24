extends SceneTree
const Game=preload("res://tests/orde_717.gd").TestGame
const Preview=preload("res://scripts/campaign_3d_preview.gd")
const OUT="res://docs/biologiques_750/"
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
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b750/"))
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
	var bio:=g._abyss
	for name in ["abyss_pulse","abyss_bond","abyss_cure"]:
		var clip:AudioStreamWAV=g.game_audio._effect_clip(name)
		var peak:=0
		var bytes:=clip.data
		for i in range(0,bytes.size(),2):
			peak=maxi(peak,absi(bytes.decode_s16(i)))
		print("AUDIO ",name," peak ",peak)
		assert(peak>2000 and peak<32767)
		if visual: assert(clip.save_to_wav(OUT+name+".wav")==OK)
	var profiles:={"kenji":10,"amara":4,"elena":4,"gabriel":13}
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
			assert(bio.applicable(g))
			if visual:
				g._p81_enabled=true
				await preview.prepare_stratum(g,g.world.entry)
				preview.set_active(true)
			var sites:=[]
			for cave in g.world.caves:
				g.world.drone_lit_rooms[cave.id]=true
				place(cave.id,cave.position)
				bio.tick(g,0.01)
				var data:Dictionary=g.world[bio.KEY]
				if cave.id!=data.host and data.sites.get(cave.id,Vector2.INF).is_finite(): sites.append(cave.id)
			var s:Dictionary=g.world[bio.KEY]
			print("SITE ",id," ",d," pools ",sites.size()," host ",s.host)
			assert(s.stage==phase and sites.size()>0)
			var r:int=sites[0]
			var p:Vector2=s.sites[r]
			place(r,p+Vector2(12,0))
			bio.tick(g,0.01)
			var normal:=g._equipment_oxygen_rate()
			if phase==1: await photo("d1_inici")
			g.equipped_modifiers.vestit="suit_abyss"
			bio.tick(g,1)
			assert(s.exposure<10)
			g.equipped_modifiers.clear()
			bio.tick(g,5)
			assert(s.infected and is_equal_approx(g._equipment_oxygen_rate(),normal*1.2))
			if phase==1: await photo("d1_infeccio")
			var plant:=-1
			for j in g.flora_sites:
				if j!=s.host and j!=g.world.entry:
					plant=j
					break
			assert(plant>=0)
			await scan(plant,false)
			place(plant,g.flora_sites[plant]+Vector2(8,0))
			bio.tick(g,0.01)
			bio.tick(g,1)
			assert(s.action=="plant")
			if phase==1: await photo("d1_planta")
			bio.tick(g,1.1)
			assert(s.dose)
			if not visual:
				reload_state()
				s=g.world[bio.KEY]
				place(plant,g.flora_sites[plant])
				assert(s.dose and s.infected)
			if visual and phase==1:
				if is_instance_valid(g.action_notice_panel): g.action_notice_panel.hide()
				g.ui_root.show()
				g._layout_panels()
				g._layout_room_controls()
				g._refresh_room_progress(true)
				await photo("d1_hud")
				assert(not g._over_ui(bio.dose_box(g).get_center()))
				g.ui_root.hide()
			g._handle_world_left_click(bio.dose_box(g).get_center())
			assert(not s.infected and s.immune==30 and not s.dose)
			bio.tick(g,3)
			assert(not s.dose and bio.oxygen_factor(g)==1)
			if phase==1: await photo("d1_cura")
			place(r,p)
			bio.tick(g,5)
			assert(s.exposure==0)
			place(g.world.entry,g.world.caves[g.world.entry].position)
			bio.tick(g,31)
			assert(s.immune==0)
			if phase>=2:
				if not visual and phase==3:
					# Sense simbiosi el cor també es pot calmar, però triga sis segons.
					var snapshot:Dictionary=s.duplicate(true)
					place(s.host,s.sites[s.host])
					bio.tick(g,0.01)
					bio.tick(g,3)
					assert(s.action=="heart" and not s.calm)
					g.unit_position.x+=0.1
					bio.tick(g,0.1)
					assert(s.hold==0)
					bio.tick(g,6.1)
					assert(s.calm)
					g.world[bio.KEY]=snapshot
					s=snapshot
				var passive:=-1
				for j in g.fauna_sites:
					if g.world.get("predators_v1",{}).has(j):
						assert(not bio._passive(g,j))
					elif j!=g.world.entry and j!=s.host: passive=j
				assert(passive>=0)
				await scan(passive,true)
				place(passive,g._fauna_position(passive)+Vector2(6,0))
				bio.tick(g,0.01)
				for k in 9:
					g._advance_fauna(0.1)
					bio.tick(g,0.1)
				assert(s.action=="bond")
				if phase==2: await photo("d2_contacte")
				for k in 8:
					g._advance_fauna(0.1)
					bio.tick(g,0.1)
				assert(s.bond==passive)
				if phase==2: await photo("d2_vincle")
				if phase==3: await photo("d3_pista")
				place(r,p)
				bio.tick(g,5.0)
				assert(s.exposure>0 and s.exposure<=21)
				if phase==2: await photo("d2_proteccio")
			if phase==3:
				assert(s.host>=0)
				r=s.host
				p=s.sites[r]
				var foot:=p
				for i in 16:
					var v:=p+Vector2.from_angle(PI*i/8)*35
					if g._cave_at_position(v)==r and g._segment_is_walkable(v,v,true):
						foot=v
						break
				place(r,foot)
				bio.tick(g,0.01)
				await photo("d3_inici")
				g.fatigue=100
				g._run_locked=false
				g.run_navigation_button.button_pressed=true
				g.unit_position.x+=0.1
				bio.tick(g,0.2)
				assert(s.anger>0)
				bio.tick(g,0.3)
				await photo("d3_alerta")
				g.run_navigation_button.button_pressed=false
				for k in 37: bio.tick(g,0.1)
				assert(s.action=="heart" and not s.calm)
				await photo("d3_ritme")
				bio.tick(g,1.2)
				assert(s.calm and s.exposure==0)
				await photo("d3_calma")
			reload_state()
			var recovered:Dictionary=g.world[bio.KEY]
			assert(recovered.bond==s.bond and recovered.calm==s.calm and recovered.plants.has(plant))
			preview.set_active(false)
			g._p81_enabled=false
			g.hide()
		if visual: break
	print("ABYSS OK")
	quit()

func scan(r:int,animal:bool):
	var species:String=(g.fauna_species_by_room if animal else g.flora_species_by_room)[r]
	g.equipped_modifiers.escaner="scanner_abyss"
	place(r,g._bio_scan_target(r,animal))
	g.bio_scanner_integrity=100
	g.bio_scan_room=r
	g.bio_scan_fauna=animal
	g.bio_scan_elapsed=0
	g._update_bio_scan(15.0)
	if visual:
		await RenderingServer.frame_post_draw
		await process_frame
	assert(g.biological_register.has(species) and g.bio_scan_room<0)
	g.discovery_dialog.hide()

func reload_state():
	g._isolated_campaign_preview=false
	assert(g._save_active_profile())
	g._isolated_campaign_preview=true
	assert(g._resume_autosave())
