extends SceneTree
const Game=preload("res://tests/orde_717.gd").TestGame
const Preview=preload("res://scripts/campaign_3d_preview.gd")
const OUT="res://docs/glacials_738/"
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
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b738/"))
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
	var ice:=g._glacial_cycle
	var profiles:={"kenji":4,"amara":13,"elena":7,"gabriel":16}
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
			assert(ice.applicable(g))
			if visual:
				g._p81_enabled=true
				await preview.prepare_stratum(g,g.world.entry)
				preview.set_active(true)
			var r:=-1
			var best:=-1.0
			for cave in g.world.caves:
				g.world.drone_lit_rooms[cave.id]=true
				place(cave.id,cave.position)
				ice.tick(g,0.01)
				if g._room_environment(cave.id)!="gel" or ice.lamps(g,cave.id).is_empty(): continue
				if phase>1 and g.world[ice.KEY].rooms.get(cave.id,{}).is_empty(): continue
				if cave.radius>best and cave.radius<105:
					r=cave.id
					best=cave.radius
			print("SITE ",id," ",d," room ",r," / ",g.world.caves.size())
			assert(r>=0)
			var s:Dictionary=g.world[ice.KEY]
			assert(s.stage==phase)
			var cave:Dictionary=g.world.caves[r]
			place(r,cave.position)
			g.run_navigation_button.button_pressed=true
			g.fatigue=100
			g._run_locked=false
			if phase==1:
				await photo("d1_inici")
				var spot:Vector2=cave.position
				for i in 64:
					spot=cave.position+Vector2.from_angle(2.4*i)*i
					if g._cave_at_position(spot)!=r: continue
					place(r,spot)
					ice.tick(g,0.1)
					if not s.warm: break
				assert(not s.warm)
				g.equipped_modifiers.vestit="suit_cold"
				ice.tick(g,75)
				assert(s.temp>36 and g._running_now())
				g.equipped_modifiers.clear()
				ice.tick(g,75)
				assert(ice.frozen(g) and not g._running_now())
				await photo("d1_fred")
			else:
				var a:Dictionary=s.rooms[r]
				place(r,a.point)
				await photo("d%d_gel"%phase)
				g.equipped_modifiers.botes="boots_ice"
				for i in 7:
					g.unit_position.x+=0.1
					ice.tick(g,0.1)
				assert(a.crack==0.0)
				g.equipped_modifiers.clear()
				for i in 7:
					g.unit_position.x-=0.1
					ice.tick(g,0.1)
				assert(a.crack<0 and s.temp<36.5)
				if phase==2: await photo("d2_trencat")
			var lamp:Vector2=ice.lamps(g,r)[0]
			place(r,lamp.move_toward(cave.position,8))
			g.run_navigation_button.button_pressed=false
			ice.tick(g,0.1)
			ice.tick(g,7)
			print("LAMP ",r," actual ",s.room," lamp ",lamp," unit ",g.unit_position," heat ",s.warm," charge ",s.charge," plate ",s.rooms.get(r,{}))
			assert(s.warm and not s.frozen and s.charge==2)
			if phase==1: await photo("d1_calor")
			if phase>1:
				var a:Dictionary=s.rooms[r]
				place(r,a.point.move_toward(cave.position,10))
				ice.tick(g,0.1)
				ice.tick(g,1.5)
				assert(not a.melted and s.hold>0)
				await photo("d%d_progres"%phase)
				ice.tick(g,1.2)
				assert(a.melted and s.charge==0)
				assert(s.source==r if phase==3 else s.source==-1)
				await photo("d%d_desglac"%phase)
			g._isolated_campaign_preview=false
			assert(g._save_active_profile())
			g._isolated_campaign_preview=true
			assert(g._resume_autosave())
			var recovered:Dictionary=g.world[ice.KEY]
			assert(recovered.source==s.source and recovered.temp==s.temp and recovered.pulse==s.pulse)
			if phase>1: assert(recovered.rooms[r].melted)
			if phase==3:
				ice.tick(g,61)
				assert(recovered.pulse==0 and recovered.source==r)
			preview.set_active(false)
			g._p81_enabled=false
			g.hide()
		if visual: break
	print("GLACIAL OK")
	quit()
