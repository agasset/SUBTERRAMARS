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

	var folder:="res://docs/sales_660/"+tag+"/"
	if g.profile==20: folder="res://docs/nucli_671/sales/"+tag+"/"
	if g.profile==19: folder="res://docs/llindar_670/sales/"+tag+"/"
	if g.profile==16: folder="res://docs/biologiques_669/sales/"+tag+"/"
	if g.profile==13: folder="res://docs/geotermiques_666/sales/"+tag+"/"
	if g.profile==4: folder="res://docs/cristallines_665/sales/"+tag+"/"
	if g.profile==7: folder="res://docs/glacials_663/sales/"+tag+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var log:=FileAccess.open(folder+"sales.tsv",FileAccess.WRITE)
	log.store_line("sala\tcentre\tboques\tmineral\tart\tjaciment\tflora")
	g.flashlight_on=false
	for cave in g.world.caves:
		var room:int=cave.id
		g.current_cave_id=room
		g.selected_cave=room
		g.unit_position=cave.position
		var exits:=g._visible_exits_for_cave(room)
		g.explorer_facing=exits[0].direction.normalized()
		var ore:=g.material_sites.has(room)
		var art:=g._mineral_texture_for_cave(room).resource_path if ore else "-"
		log.store_line("%d\t%s\t%d\t%s\t%s\t%s\t%s"%[room+1,cave.position,exits.size(),g._mineral_type(room) if ore else "-",art,g.material_sites.get(room,"-"),g.flora_sites.get(room,"-")])
		log.flush()
		for mode in ["general","detall","mineral","flora"]:
			if mode=="mineral" and not ore:continue
			if mode=="flora" and not g.flora_sites.has(room):continue
			var focus:Vector2=cave.position
			if mode=="mineral":focus=g.material_sites[room]
			if mode=="flora":focus=g.flora_sites[room]
			g.zoom_level={"general":3.0,"detall":5.2,"mineral":8.0,"flora":8.0}[mode]
			g._focus_world_position(focus,g.zoom_level)
			for i in 3:
				preview.sync(g)
				g.queue_redraw()
				await process_frame
			await RenderingServer.frame_post_draw
			var image:=root.get_texture().get_image()
			if mode in ["mineral","flora"]:
				var center:=Vector2i(g._world_to_screen(focus)*Vector2(image.get_size())/g.get_viewport_rect().size)
				var rect:=Rect2i(center-Vector2i(320,304),Vector2i(640,480))
				rect.position=rect.position.clamp(Vector2i.ZERO,image.get_size()-rect.size)
				image=image.get_region(rect)
			assert(image.save_png(folder+mode+"_%02d.png"%(room+1))==OK)
		print(tag," ",room+1)
	log.close()
	if g.profile in [4,7,10,13,16,19,20]:
		await audit(g,preview,folder)
	preview.set_active(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	g.queue_free()
	await process_frame
	await process_frame
	print("GARDENS_OK")
	quit()

func audit(g:Review,p:Preview,folder:String):
	var items:=FileAccess.open(folder+"inventari.tsv",FileAccess.WRITE)
	items.store_line("sala\tparet\tllums\troques\tambients")
	for cave in g.world.caves:
		var columns:PackedStringArray=[]
		var wall:=p.room_wall_texture(g,cave.id).resource_path
		assert(wall.contains("/"+g.BIOME_ART.PROFILES[g.profile]+"/textures/paret_"))
		for group in ["solid_room_rocks_v1","ambience_v1"]:
			var ids:PackedStringArray=[]
			for obj in g.world.get(group,[]):
				if obj.cave_id!=cave.id or obj.get("kind",0)==3:continue
				var path:=g._unique_room_prop_path(obj,group,"")
				var art:=g.BIOME_ART.object_for_source(g.profile,path)
				assert(art!=null,path)
				var id:=art.resource_path.get_file().get_basename()
				assert(not ids.has(id),str([cave.id,group,id]))
				ids.append(id)
			columns.append(",".join(ids))
		items.store_line("%d\t%s\t%d\t%s\t%s"%[cave.id+1,wall.get_file(),g._room_3d_installed_lamps(cave).size(),columns[0],columns[1]])
	items.close()
	# Only the disposable test world is changed, after all campaign shots.
	var room:=2
	g.current_cave_id=room
	g.selected_cave=room
	g.unit_position=g.world.caves[room].position
	g.zoom_level=8.0
	g._focus_world_position(g.material_sites[room],g.zoom_level)
	for mineral in ["ferro","magnetita","quars"]:
		var offset:int={"ferro":0,"magnetita":1,"quars":2}[mineral]
		for depleted in [false,true]:
			for id in 10:
				g.mineral_types[id]=mineral
				if depleted:g.collected_materials[id]=true
				else:g.collected_materials.erase(id)
				var expected:=157+2*offset if depleted else 163+10*offset+posmod(id*7+g.current_level*3,10)
				assert(g._mineral_texture_for_cave(id)==g.BIOME_ART.object_texture(g.profile,expected))
			for i in 3:
				p.sync(g)
				g.queue_redraw()
				await process_frame
			await RenderingServer.frame_post_draw
			var image:=root.get_texture().get_image()
			var center:=Vector2i(g._world_to_screen(g.material_sites[room])*Vector2(image.get_size())/g.get_viewport_rect().size)
			var box:=Rect2i(center-Vector2i(320,304),Vector2i(640,480))
			var state:="esgotat" if depleted else "intacte"
			assert(image.get_region(box).save_png(folder+mineral+"_"+state+".png")==OK)
	print("ORE_OK 60")
