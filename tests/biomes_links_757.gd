extends "res://tests/biomes_views_757.gd"

func place(r:int,p:Vector2):
	g.current_cave_id=r
	g.selected_cave=r
	g.unit_position=p
	g.explored_caves[r]=true
	g.moving=false
	focus(r,g.world.caves[r].position.lerp(p,0.5),4.6)

func check(d:int):
	match g._biome_at_depth(d):
		1:
			var m:=g._oxide_faults
			var s:Dictionary=g.world[m.KEY]
			assert(not s.open and s.host>=0)
			var p:=m._door(g,s)
			place(s.host,p.move_toward(g.world.caves[s.host].position,23))
			await shot("a")
			var box:=m._item_label(g,m._box(g,p),m._title(g,s,"wall"))
			g._handle_world_left_click(box.get_center())
			assert(not m._work.is_empty())
			m.tick(g,8.1)
			assert(s.open)
			place(s.vault,g.world.caves[s.vault].position)
			m.tick(g,0.1)
			place(s.vault,s.camp.move_toward(g.world.caves[s.vault].position,22))
			assert(m.click(g,g._world_to_screen(s.camp)) and s.read)
		7:
			var m:=g._glacial_cycle
			var s:Dictionary=g.world[m.KEY]
			place(g.world.entry,g.world.caves[g.world.entry].position)
			m.tick(g,0.1)
			m.tick(g,3)
			assert(s.charge==2)
			for cave in g.world.caves:
				if g._room_environment(cave.id)!="gel": continue
				place(cave.id,cave.position)
				m.tick(g,0.05)
				var a:Dictionary=s.rooms.get(cave.id,{})
				if a.is_empty():continue
				place(cave.id,a.point+Vector2(9,0))
				m.tick(g,0.05)
				await shot("a")
				m.tick(g,2.7)
				break
			assert(s.pulse>0)
		10:
			var m:=g._garden_ecology
			var s:Dictionary=g.world[m.KEY]
			for r in g.flora_sites:
				if r==g.world.entry:continue
				var p:Vector2=g.flora_sites[r]
				place(r,p+Vector2(16,0))
				g.analyzed_flora[r]=true
				await shot("a")
				m.tick(g,0.1)
				if s.bloom>=0:break
			assert(s.spring>0)
			m.tick(g,3)
			await shot("b")
			m.tick(g,46)
			var a:Dictionary=s.rooms[g.current_cave_id]
			place(g.current_cave_id,a.root.move_toward(g.world.caves[g.current_cave_id].position,15))
			m.tick(g,33)
			await shot("roots")
			var hit:=m._prune_box(g,a.root).get_center()
			assert(not g._over_ui(hit))
			g._handle_world_left_click(hit)
			assert(a.growth==0)
			await shot("clear")
			for item in g.world.martian_relics_v1:
				var patch:=m._patch(g,item.cave_id,3)
				assert(not patch.has("trap") or item.position.distance_to(patch.trap)>=36)
			return
		16:
			var m:=g._abyss
			var s:Dictionary=g.world[m.KEY]
			assert(s.host>=0)
			place(s.host,s.sites[s.host]+Vector2(27,0))
			m.tick(g,0.05)
			m.tick(g,3.2)
			await shot("a")
			m.tick(g,6.1)
			assert(s.calm and s.exposure==0)
		13:
			var m:=g._geothermal
			var s:Dictionary=g.world[m.KEY]
			for cave in g.world.caves:
				if g._room_environment(cave.id)!="calent":continue
				place(cave.id,cave.position)
				m.tick(g,0.05)
				var a:Dictionary=s.rooms.get(cave.id,{})
				if a.is_empty() or a.relieved:continue
				place(cave.id,a.p+Vector2(21,0))
				for i in 5:
					if a.phase=="cool":break
					if a.phase in ["jet","blast"] and s.released==1:await shot("a")
					m.tick(g,a.left+0.01)
				assert(m.click(g,m.panel(g).get_center()))
				if s.stable:break
			assert(s.released==2 and s.stable)
		4:
			var m:=g._crystal
			var s:Dictionary=g.world[m.KEY]
			for cave in g.world.caves:
				place(cave.id,cave.position)
				m.tick(g,0.1)
				var a:Dictionary=s.rooms.get(cave.id,{})
				if a.is_empty():continue
				place(cave.id,a.p+Vector2(24,0))
				assert(m.click(g,m.button(g,0).get_center()))
				await shot("a")
				for n in a.seq:m.tick(g,0.86)
				for n in a.seq:assert(m.click(g,m.button(g,1+n).get_center()))
				break
			assert(s.solved>=0 and s.pending)
	await shot("b")

func run():
	var args:=OS.get_cmdline_user_args()
	var batch:=args.size()>1 and args[0].begins_with("probe")
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b761/"+args[0]+"/" if batch else "/tmp/b757/view/"))
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1440,900)
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g._p81_preview=preview
	g.add_child(preview)
	preview.show_legend=false
	if batch:
		for n in args.slice(1):
			var id:="CREW_0"+n
			images="res://docs/orde_761/"+id+"/"
			await verify_profile("survival761_"+id)
			assert(g.astronaut_id==id)
	else:await verify_profile("survival757")
	quit()

func verify_profile(folder:String):
	g._isolated_campaign_preview=true
	var store:=preload("res://scripts/local_save_store.gd")
	var data:Dictionary=store.read_profile_file("res://tmp/b639/"+folder+"/Godot/app_userdata/SUBTERRA- MARS/partides/automatic.sav").game
	assert(g._valid_saved_game(data) and data.expedition_completed)
	g._restore_saved_game(data)
	assert(g._core_energy.count_pairs(g)==10 and g.placed_relics.size()==20 and g.inactive_levels.size()==19)
	assert(g.inactive_levels[19].world.threshold_orbit_v1.locks==3)
	print("DISK WIN ",g.astronaut_id," ",g.seed_value," ",g.placed_relics.size())
	var keys:={1:g._oxide_faults.KEY,4:g._crystal.KEY,7:g._glacial_cycle.KEY,10:g._garden_ecology.KEY,13:g._geothermal.KEY,16:g._abyss.KEY,19:g._threshold.KEY,20:g._core_energy.KEY}
	for d in range(1,21):
		var w:Dictionary=g.world if d==20 else g.inactive_levels[d].world
		for k in keys:assert(w.has(keys[k])==(k==g._biome_at_depth(d)))
		print("WORLD ",d," ",g._biome_at_depth(d)," ",w.caves.size()," ",w.corridors.size())
	for d in [3,6,9,12,15,18,20]:
		g.hide()
		preview.set_active(false)
		g._p81_enabled=false
		await g._change_underground_level(d,-1)
		assert(g.current_level==d)
		if d==20:break
		g.world.drone_lit_rooms={}
		g.revealed_mask.fill(1)
		for cave in g.world.caves:g.world.drone_lit_rooms[cave.id]=true
		g._p81_enabled=true
		await preview.prepare_stratum(g,g.current_cave_id)
		preview.set_active(true)
		await check(d)
		print("MECHANIC ",d," ",g._biome_at_depth(d))
	g._isolated_campaign_preview=false
	assert(g._store_active_profile(false) and g._resume_autosave())
	assert(g._core_energy.count_pairs(g)==10 and g.placed_relics.size()==20)
	for d in [3,6,9,12,15,18,19]:
		var k:=g._biome_at_depth(d)
		var s:Dictionary=g.inactive_levels[d].world[keys[k]]
		match k:
			1:assert(s.open and s.read)
			7:assert(s.source>=0)
			10:assert(s.bloom>=0)
			16:assert(s.calm)
			13:assert(s.stable)
			4:assert(s.solved>=0)
			19:assert(s.locks==3)
	print("ALL EIGHT OK")
