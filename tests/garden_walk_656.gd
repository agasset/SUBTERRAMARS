extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
const Preview = preload("res://scripts/campaign_3d_preview.gd")
class Review extends Harness.PreviewGame:
	var profile:int
	func _biome_at_depth(_depth:int)->int:
		return profile

func _initialize():
	call_deferred("run")

func run():
	var g:=Review.new()
	var args:=OS.get_cmdline_user_args()
	g.profile=int(args[0]) if args.size() else 10
	var tag:="sales" if args.size()<2 else args[1].validate_filename()
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	var preview:=Preview.new()
	g._p81_preview=preview
	g.add_child(preview)
	preview.show_legend=false
	assert(await g._new_world(134027))
	g.ui_root.hide()
	g.dev_mode=false
	g.surface_mode=false
	g.analysis_mode=true
	g.world.drone_lit_rooms={}
	g.revealed_mask.fill(1)
	for cave in g.world.caves:
		g.world.drone_lit_rooms[cave.id]=true
		g.explored_caves[cave.id]=true
	for t in g.world.corridors:
		g.walked_gallery_spans[t.id]=[t.points]
		g.completed_gallery_traces[t.id]=true
	g._ensure_solid_room_rocks()
	g._p81_enabled=true
	g.hide()
	await preview.prepare_stratum(g,g.world.entry)
	preview.set_active(true)
	g.show()
	assert(g._p81_active() and preview.formations_active)

	var folder:="res://docs/recorregut_656/"+tag+"/"
	if g.profile==20: folder="res://docs/nucli_671/ruta/"+tag+"/"
	if g.profile==19: folder="res://docs/llindar_670/ruta/"+tag+"/"
	if g.profile==16: folder="res://docs/biologiques_669/ruta/"+tag+"/"
	if g.profile==13: folder="res://docs/geotermiques_666/ruta/"+tag+"/"
	if g.profile==4: folder="res://docs/cristallines_665/ruta/"+tag+"/"
	if g.profile==7: folder="res://docs/glacials_663/ruta/"+tag+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var report:=FileAccess.open(folder+"rutes.tsv",FileAccess.WRITE)
	report.store_line("galeria\tsortida\tarribada\tpassos\tdistancia\tresultat")
	g.rockfall_cooldown=50000
	var failures:=0
	for link in g.world.corridors:
		g.unit_position=g._arrival_point(link.a,link.id)
		for reverse in [false,true]:
			var src:int=link.b if reverse else link.a
			var dst:int=link.a if reverse else link.b
			g.current_cave_id=src
			g.selected_cave=src
			g.flashlight_on=true
			g.inspection_corridor_id=link.id
			g.inspection_destination_cave_id=dst
			g.isometric_passage_id=link.id
			g._ignore_fauna_on_transit=true
			g._smooth_walk_speed=0
			var goal:=g._arrival_point(dst,link.id)
			g.move_path=g._path_for_order({"corridor_id":link.id,"position":goal})
			g.selected_route=g.move_path.duplicate()
			g.move_target=goal
			g.moving=not g.move_path.is_empty()
			var length:=0.0
			var prev:=g.unit_position
			for point in g.move_path:
				length+=prev.distance_to(point)
				prev=point
			var walked:=0.0
			var steps:=0
			var in_passage:=false
			var outside:=0
			var closed:=0
			var index:=0
			var frames:=[15.0,length*0.50,length-17.0]
			while g.moving and steps<450:
				prev=g.unit_position
				g._process_gameplay(0.06)
				steps+=1
				walked+=prev.distance_to(g.unit_position)
				var room:=g._cave_at_position(g.unit_position)
				if room<0:
					if g._point_inside_corridor(g.unit_position,link):in_passage=true
					else:outside+=1
					if args.size()>=3:
						preview._sync_gallery_cutaway(g)
						if preview.gallery_opening_radii.get(link.id,0.0)<34.0:closed+=1
				elif room!=src and room!=dst:outside+=1
				if index<3 and walked>=frames[index]:
					var key:="tornada" if reverse else "anada"
					if args.size()<3:
						await capture(g,preview,folder+"%s_%02d_%d"%[key,link.id+1,index],g.unit_position,4.2)
					index+=1
			var ok:=not g.moving and g.current_cave_id==dst and g._cave_at_position(g.unit_position)==dst and g.unit_position.distance_to(goal)<0.2 and in_passage and outside==0 and closed==0
			var line:="%d\t%d\t%d\t%d\t%.2f\t%s"%[link.id+1,src+1,dst+1,steps,walked,"OK" if ok else "ERROR"]
			print(line)
			report.store_line(line)
			report.flush()
			if not ok:
				print("PROBLEM ",g.status_label.text," goal gap ",g.unit_position.distance_to(goal)," outside ",outside," tunnel ",in_passage," current ",g.current_cave_id," closed ",closed)
				failures+=1
				break
	report.close()
	preview.set_active(false)
	g.queue_free()
	await process_frame
	await process_frame
	print("FAILURES ",failures)
	quit(failures)

func capture(g:Review,p:Preview,path:String,focus:Vector2,zoom:float):
	g.zoom_level=zoom
	g._focus_world_position(focus,zoom)
	for i in 2:
		p.sync(g)
		g.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var shot:=root.get_texture().get_image()
	var center:=Vector2i(g._world_to_screen(focus)*Vector2(shot.get_size())/g.get_viewport_rect().size)
	var box:=Rect2i(center-Vector2i(640,420),Vector2i(1280,800))
	box.position=box.position.clamp(Vector2i.ZERO,shot.get_size()-box.size)
	assert(shot.get_region(box).save_png(path+".png")==OK)
