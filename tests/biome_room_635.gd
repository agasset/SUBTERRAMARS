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
	g.dev_mode=true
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

	var folder:="res://tmp/b635/"+tag+"_"+str(g.profile)+"/"
	assert(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))==OK)
	print("PROFILE ",g.profile," GEO ",preview.geology_active," ROOMS ",preview.room_profiles.size()," CACHE ",preview.cache_status)
	for id in [1,3,11,14,16]:
		if id>=g.world.caves.size(): continue
		g.current_cave_id=id
		g.selected_cave=id
		g.unit_position=g.world.caves[id].position
		g.zoom_level=4.0
		g._focus_world_position(g.unit_position,g.zoom_level)
		for frame in 5:
			preview.sync(g)
			g.queue_redraw()
			await process_frame
		await RenderingServer.frame_post_draw
		var shot:=root.get_texture().get_image()
		assert(shot.save_png(folder+"%02d.png"%(id+1))==OK)
		var tex:=preview.room_wall_texture(g,id)
		var mask:Image=preview.classic_floor_maps[id].texture.get_image()
		assert(mask.get_pixel(mask.get_width()/2,mask.get_height()/2).a<0.5)
		if g.profile!=1:
			var prefix:String="res://assets/biomes/"+str(g.BIOME_ART.PROFILES[g.profile])+"/objects/"
			assert(g._biome_scree(0).resource_path.begins_with(prefix))
			assert(g._v220_mouth_texture("natural_open_04",false,true).resource_path==prefix+"148.png")
		assert(tex.resource_path.begins_with("res://assets/biomes/"+str(g.BIOME_ART.PROFILES[g.profile])+"/"))
		print("ROOM ",id+1," ",tex.resource_path)
	if g.profile==10:
		for mode in [true,false]:
			preview.helmet_mode=mode
			await preview.prepare_stratum(g,g.current_cave_id)
			for frame in 5:
				preview.sync(g)
				g.queue_redraw()
				await process_frame
			await RenderingServer.frame_post_draw
			assert(preview.formations_active!=mode)
			assert(root.get_texture().get_image().save_png(folder+("casc.png" if mode else "retorn.png"))==OK)
			print("HELMET ",mode," ",preview.cache_status)
	print("REVIEW_OK")
	quit()
