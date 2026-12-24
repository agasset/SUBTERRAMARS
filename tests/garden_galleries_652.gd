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

	var folder:="res://docs/galeries_652/"+tag+"/"
	if g.profile==20: folder="res://docs/nucli_671/galeries/"+tag+"/"
	if g.profile==19: folder="res://docs/llindar_670/galeries/"+tag+"/"
	if g.profile==16: folder="res://docs/biologiques_669/galeries/"+tag+"/"
	if g.profile==13: folder="res://docs/geotermiques_666/galeries/"+tag+"/"
	if g.profile==4: folder="res://docs/cristallines_665/galeries/"+tag+"/"
	if g.profile==7: folder="res://docs/glacials_663/galeries/"+tag+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var report:=FileAccess.open(folder+"punts.tsv",FileAccess.WRITE)
	report.store_line("galeria\tsala_a\tsala_b\tllums\tcentre\tdireccio")
	for link in g.world.corridors:
		var sites:=g._gallery_light_sites(link)
		var point:Vector2
		var axis:Vector2
		if sites.is_empty():
			var path:PackedVector2Array=link.points
			var length:=0.0
			for i in range(1,path.size()):length+=path[i-1].distance_to(path[i])
			point=g._v56_sample_polyline(path,length*0.5).point
			axis=point.direction_to(g._v56_sample_polyline(path,length*0.5+3).point)
		else:
			var site:Dictionary=sites[sites.size()/2]
			point=site.position
			axis=site.direction
		var location:=point-axis*8.0
		if g._cave_at_position(location)>=0 or not g._point_inside_corridor(location,link):location=point
		var n:int=link.id+1
		report.store_line("%d\t%d\t%d\t%d\t%s\t%s"%[n,link.a+1,link.b+1,sites.size(),location,axis])
		g.explorer_facing=axis
		g.current_cave_id=link.a
		g.selected_cave=link.a
		g.inspection_corridor_id= -1
		g.isometric_passage_id= -1
		g.unit_position=g.world.caves[link.a].position
		g.flashlight_on=false
		await capture(g,preview,folder+"volta_%02d"%n,point,3.8)
		g.current_cave_id= -1
		g.inspection_corridor_id=link.id
		g.isometric_passage_id=link.id
		g.unit_position=location
		g.flashlight_on=true
		await capture(g,preview,folder+"pas_%02d"%n,location,6.2)
		assert(preview.gallery_opening_radii.has(link.id))
		var floor_mat:ShaderMaterial=preview.gallery_floor_materials[link.id]
		assert((floor_mat.get_shader_parameter("floor_strip")==Vector4.ZERO)==sites.is_empty())
		if g.profile in [4,7,10,13,16,19,20]:
			assert(floor_mat.get_shader_parameter("garden_layer").resource_path.contains("/"+g.BIOME_ART.PROFILES[g.profile]+"/textures/paret_"))
			for wall in preview.gallery_shell_materials[link.id]:
				assert(wall.get_shader_parameter("garden_layer").resource_path.contains("/"+g.BIOME_ART.PROFILES[g.profile]+"/textures/coberta_"))
		if n in [5,8,16,17,19,24]:
			g.completed_gallery_traces.erase(link.id)
			g.gallery_lights_installed.erase(link.id)
			await capture(g,preview,folder+"sense_%02d"%n,location,6.2)
			assert(floor_mat.get_shader_parameter("floor_strip")==Vector4.ZERO)
			g.completed_gallery_traces[link.id]=true
			g.unit_position=link.exit_a+link.direction_a*6.0
			g.explorer_facing=link.direction_a
			await capture(g,preview,folder+"boca_%02d"%n,link.exit_a,4.2)
		print("GALLERY ",n," ",sites.size())
	report.close()
	preview.set_active(false)
	g.queue_free()
	await process_frame
	await process_frame
	print("GALLERIES_OK")
	quit()

func capture(g:Review,p:Preview,path:String,focus:Vector2,zoom:float):
	g.zoom_level=zoom
	g._focus_world_position(focus,zoom)
	for i in 4:
		p.sync(g)
		g.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var shot:=root.get_texture().get_image()
	var center:=Vector2i(g._world_to_screen(focus)*Vector2(shot.get_size())/g.get_viewport_rect().size)
	var box:=Rect2i(center-Vector2i(640,420),Vector2i(1280,800))
	box.position=box.position.clamp(Vector2i.ZERO,shot.get_size()-box.size)
	assert(shot.get_region(box).save_png(path+".png")==OK)
