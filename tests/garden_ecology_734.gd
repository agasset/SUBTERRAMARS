extends SceneTree
const Game=preload("res://tests/orde_717.gd").TestGame
const Preview=preload("res://scripts/campaign_3d_preview.gd")
const OUT="res://docs/jardins_734/"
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
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b734/"))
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
	var eco:=g._garden_ecology
	var profiles:={"kenji":7,"amara":10,"elena":16,"gabriel":7}
	for id in profiles:
		for phase in range(1,4):
			var d:int=profiles[id]+phase-1
			var path:="res://tmp/b639/survival717_%s/Godot/app_userdata/SUBTERRA- MARS/d%d.sav"%[id,d]
			g._restore_saved_game(preload("res://scripts/local_save_store.gd").read_profile_file(path).game)
			g.surface_mode=false
			g.dev_mode=visual
			g.world.drone_lit_rooms={}
			g.revealed_mask.fill(1)
			assert(eco.applicable(g))
			for cave in g.world.caves:
				g.world.drone_lit_rooms[cave.id]=true
				place(cave.id,cave.position)
				eco.tick(g,0.01)
			var s:Dictionary=g.world[eco.KEY]
			assert(s.stage==phase)
			var rooms:=g.flora_sites.keys()
			print("SITE ",id," ",d," rooms ",s.rooms.size()," flora ",rooms.size())
			assert(rooms.size()>0)
			var r:int=rooms[0]
			var a:Dictionary=s.rooms[r]
			place(r,a.root)
			if phase==1:
				await photo("d1_inici")
				eco.tick(g,33)
				assert(eco.speed_factor(g)<1)
				await photo("d1_arrels")
				assert(eco.click(g,eco._prune_box(g,a.root).get_center()))
				assert(eco.speed_factor(g)==1)
			else:
				for spores in [false,true]:
					var found:=false
					for j in s.rooms:
						var b:Dictionary=s.rooms[j]
						if not b.has("trap") or b.spores!=spores: continue
						found=true
						place(j,Vector2(b.trap).move_toward(g.world.caves[j].position,14))
						g.fatigue=100
						g.run_navigation_button.button_pressed=false
						s.last=b.trap+Vector2.RIGHT
						eco.tick(g,0.6)
						assert(b.cool<=0 or spores)
						if spores:
							eco.tick(g,0.1)
							assert(s.pollen==-2)
							eco.tick(g,15)
						if phase==2: await photo("d2_"+("espores" if spores else "gerra"))
						g.run_navigation_button.button_pressed=true
						b.cool=0.0
						for k in 6:
							g.unit_position+=Vector2.RIGHT*0.1
							eco.tick(g,0.1)
						assert(s.mist>0 if spores else s.snare>0)
						if phase==2 and spores: await photo("d2_nuvol")
						g.run_navigation_button.button_pressed=false
						eco.tick(g,15)
						assert(eco.speed_factor(g)==1)
						break
					assert(found)
			place(r,g.flora_sites[r]+Vector2(10,0))
			g.analyzed_flora[r]=true
			g.oxygen_seconds=g._oxygen_capacity()-80
			var before:=g.oxygen_seconds
			if phase==3: await photo("d3_abans")
			eco.tick(g,0.1)
			eco.tick(g,1)
			assert(g.oxygen_seconds>before)
			if phase==1: await photo("d1_oxigen")
			if phase>1:
				if not a.fertile:
					var other:int=rooms[1]
					place(other,g.flora_sites[other])
					g.analyzed_flora[other]=true
					eco.tick(g,0.1)
					place(r,g.flora_sites[r])
					eco.tick(g,0.1)
				assert(a.fertile)
				eco.tick(g,3)
				if phase==3:
					assert(s.bloom>=0)
					await photo("d3_floracio")
				else: await photo("d2_pollen")
			eco.tick(g,15)
			assert(a.oxygen==0 and g.oxygen_seconds<=before+48.01)
			g._isolated_campaign_preview=false
			assert(g._save_active_profile())
			g._isolated_campaign_preview=true
			assert(g._resume_autosave())
			assert(g.world[eco.KEY].rooms[r].oxygen==0 and g.world[eco.KEY].bloom==s.bloom)
			if not visual and phase==2:
				# Cas controlat de contacte amb una patrulla real, sense pol·len al vestit.
				var checked:=false
				for j in g.fauna_sites:
					if g.world.get("predators_v1",{}).has(j) or not g.defence_system.predator(g,j).is_empty(): continue
					place(j,g.world.caves[j].position)
					g.analyzed_fauna[j]=true
					g.flora_sites[j]=g._fauna_position(j)
					g.analyzed_flora[j]=true
					var state:Dictionary=g.world[eco.KEY]
					state.pollen=-1
					state.rooms[j].fertile=false
					eco.tick(g,0.1)
					assert(state.rooms[j].fertile)
					checked=true
					break
				assert(checked)
			preview.set_active(false)
			g._p81_enabled=false
			g.hide()
		if visual: break
	print("GARDEN OK")
	quit()
