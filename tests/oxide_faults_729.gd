extends SceneTree
const Game=preload("res://tests/orde_717.gd").TestGame
const Preview=preload("res://scripts/campaign_3d_preview.gd")
const OUT="res://docs/oxidades_729/"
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
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b729/"))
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
	var faults:=g._oxide_faults
	var total:=0
	for seed_id in ([134027] if visual else [134027,271828,503219,896431]):
		assert(await g._new_world(seed_id))
		await g._arrive_at_level_one()
		for d in range(1,4):
			if d>1: await g._change_underground_level(d,-1)
			assert(g._biome_at_depth(d)==1)
			faults.tick(g,0.01)
			var s:Dictionary=g.world[faults.KEY]
			print("SITE ",seed_id," ",d," host ",s.host," vault ",s.vault," link ",s.wall)
			if visual:
				g.dev_mode=true
				g.world.drone_lit_rooms={}
				g.revealed_mask.fill(1)
				for cave in g.world.caves:
					g.world.drone_lit_rooms[cave.id]=true
					g.explored_caves[cave.id]=true
			assert(s.host>=0)
			if s.host>=0:
				s.phase="done"
				assert(s.vault not in [g.world.entry,g.world.objective,g.descent_access])
				if s.wall>=0: assert(faults.blocked(g,s.wall,s.host) and not faults.blocked(g,s.wall,s.vault))
				var door:Vector2=faults._door(g,s)
				place(s.host,door.move_toward(g.world.caves[s.host].position,22.0))
				await photo("d%d_paret"%d)
				var wear:=g.mining_tool_integrity
				var hand:bool=seed_id==896431
				if hand: g.mining_tool_integrity=0.0
				g._handle_world_left_click(g._world_to_screen(door))
				assert(not faults._work.is_empty())
				faults.tick(g,1.4)
				assert(not s.open)
				g.moving=true
				faults.tick(g,0.1)
				g.moving=false
				assert(faults._work.is_empty() and g.mining_tool_integrity==(0.0 if hand else wear))
				assert(faults.click(g,g._world_to_screen(door)))
				faults.tick(g,8.2 if hand else 3.2)
				assert(s.open and not faults.blocked(g,s.wall,s.host) and g.mining_tool_integrity<wear)
				if hand:
					assert(g.mining_tool_integrity==0.0)
					g.mining_tool_integrity=wear
				if s.wall>=0:
					assert(not g._gallery_path_from(g.unit_position,s.host,s.wall).is_empty())
				await photo("d%d_oberta"%d)
				place(s.vault,g.world.caves[s.vault].position)
				faults.tick(g,0.02)
				place(s.vault,s.camp.move_toward(g.world.caves[s.vault].position,20))
				await photo("d%d_camp"%d)
				var quartz:=g.quartz_in_pack
				assert(faults.click(g,g._world_to_screen(s.camp)))
				assert(faults.click(g,g._world_to_screen(s.camp)))
				assert(s.read and g.quartz_in_pack==quartz+2)
			s.phase="quiet"
			for cave in g.world.caves:
				if cave.id==g.world.entry:continue
				place(cave.id,cave.position)
				if faults._links(g,cave.id).size()>1 and g.explored_caves.size()>=6:
					faults.tick(g,0.05)
					if s.phase=="warning":break
			assert(s.phase=="warning")
			await photo("d%d_avis"%d)
			if not visual:
				g._isolated_campaign_preview=false
				assert(g._save_active_profile())
				g._isolated_campaign_preview=true
				assert(g._resume_autosave())
				s=g.world[faults.KEY]
				assert(s.phase=="warning" and s.left==5.0)
			faults.tick(g,5.1)
			assert(s.phase=="settling" and s.ore==1+d)
			if s.slide>=0:
				assert(faults._detour(g,s.epicentre,g._corridor_by_id(s.slide)))
				assert(faults.blocked(g,s.slide,s.epicentre))
			print("QUAKE ",d," room ",s.epicentre," edge ",s.slide)
			await photo("d%d_sisme"%d)
			if d==3:
				faults.tick(g,6.1)
				assert(s.phase=="settling" and s.left<6.0)
			faults.tick(g,14.0)
			assert(s.phase=="done" and s.slide==-1)
			place(s.epicentre,s.seam.move_toward(g.world.caves[s.epicentre].position,20))
			await photo("d%d_ferro"%d)
			var iron:=g.materials_in_pack
			g.materials_in_pack+=maxi(0,g._backpack_free_space())
			assert(faults.click(g,g._world_to_screen(s.seam)) and s.ore==d+1)
			g.materials_in_pack=iron
			assert(faults.click(g,g._world_to_screen(s.seam)))
			assert(g.materials_in_pack==iron+d+1 and s.ore==0)
			assert(not faults.click(g,g._world_to_screen(s.seam)))
			g._p81_enabled=false
			preview.set_active(false)
			g.hide()
			g._isolated_campaign_preview=false
			assert(g._save_active_profile())
			g._isolated_campaign_preview=true
			assert(g._resume_autosave())
			assert(g.world[faults.KEY]==s)
			total+=1
		await g._change_underground_level(4,-1)
		faults.tick(g,1.0)
		assert(not g.world.has(faults.KEY))
	print("FAULTS OK ",total)
	g.queue_free()
	await process_frame
	await process_frame
	quit()
