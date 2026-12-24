extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
const Preview = preload("res://scripts/campaign_3d_preview.gd")
class Review extends Harness.PreviewGame:
	var profile:int
	func _biome_at_depth(_depth:int)->int:
		return profile

func _initialize():
	call_deferred("run")

const OUT:="res://docs/biomes_725/"
var completed:=0
func run():
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1440,900)
	var args:=OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var requested:=0
	for id in [1,10,7,4,13,16,19,20]:
		if args.size()==1 or str(id) in args:
			requested+=1
			await scene(id,args[0])
			if completed!=requested:
				quit(1)
				return
	await create_timer(0.5).timeout
	print("SIGNATURE OK")
	quit()

func scene(biome:int,tag:String):
	var g:=Review.new()

	g.profile=biome
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_process(false)
	g.game_audio.set_enabled(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	var preview:=Preview.new()
	g._p81_preview=preview
	g.add_child(preview)
	preview.show_legend=false
	assert(await g._new_world(134027))
	g.ui_root.hide()
	for group in [g.flora_species_by_room,g.fauna_species_by_room]:
		assert(not group.is_empty())
		for name in group.values():
			assert(Art.is_redesigned(name))
			var family: String = name.get_slice("~",0)
			assert(int(g.FLORA_SPECIES.get(family,g.FAUNA_SPECIES.get(family,{})).biome)==biome)
	print("GENERACIO ",biome," ",g.flora_species_by_room.size()," ",g.fauna_species_by_room.size())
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


	var id := -1
	for room in g.flora_sites:
		if g._flora_is_visible_in_room(room) and not g._is_final_room(room):
			id=room
			break
	assert(id>=0)
	var site: Vector2 = g.flora_sites[id]
	var center: Vector2 = g.world.caves[id].position
	g.selected_cave=id
	g.current_cave_id=id
	g.unit_position=site.move_toward(center,19.0)
	var fx:=g._biome_signature
	g.fauna_time=12.0
	g.zoom_level=4.0
	g._focus_world_position(center,4.0)
	for frame in 5:
		preview.sync(g)
		g.queue_redraw()
		await process_frame
	fx._locate(g,id,biome)
	print("SITE ",biome," ",id," ",fx.site," size ",fx._scale," raster ",preview.prop_wall_indices.has(id))
	assert(fx.site.is_finite())
	g._tick_boot_dust(0.01)
	g.unit_position=fx.site.move_toward(site,25.0)
	g._tick_movement_step(fx.site,g.unit_position,fx.site.distance_to(g.unit_position))
	g._tick_boot_dust(0.65)
	for zoom in [4.0,8.0]:
		g.zoom_level=zoom
		g._focus_world_position(center if zoom==4.0 else fx.site,zoom)
		for enabled in [false,true]:
			fx.enabled=enabled
			for frame in 3:
				preview.sync(g)
				g.queue_redraw()
				await process_frame
			await RenderingServer.frame_post_draw
			var img:=root.get_texture().get_image()
			assert(img.save_jpg(OUT+"%d_%d_%s.jpg"%[biome,int(zoom),"ara" if enabled else "abans"],0.94)==OK)
		print("VIEW ",biome," ",zoom," ",fx._strength," ",preview.cache_status)
		assert(fx._strength>0)
	for i in 12:
		g.fauna_time=12.0+i*0.14
		g._tick_boot_dust(0.14)
		g.queue_redraw()
		await RenderingServer.frame_post_draw
		var img:=root.get_texture().get_image()
		var ratio:=float(img.get_width())/g.get_viewport_rect().size.x
		var point:=Vector2i(g._world_to_screen(fx.site)*ratio)
		var crop:=img.get_region(Rect2i(point-Vector2i(Vector2(200,340)*ratio),Vector2i(Vector2(400,464)*ratio)))
		crop.resize(400,464,Image.INTERPOLATE_LANCZOS)
		assert(crop.save_jpg(OUT+"%d_f%d.jpg"%[biome,i],0.90)==OK)
	preview.set_active(false)
	g.queue_free()
	await process_frame
	await process_frame
	completed+=1

const Art = preload("res://scripts/oxide_organism_sprites.gd")
