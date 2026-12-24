extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
const Preview = preload("res://scripts/campaign_3d_preview.gd")
class Review extends Harness.PreviewGame:
	var profile:int
	func _biome_at_depth(_depth:int)->int:
		return profile

	var target:=Vector2i(-1,-1)
	var forced:=""
	func _v220_test_mouth_sprite_name(room:int,link:int)->String:
		if Vector2i(room,link)==target:return forced
		return super._v220_test_mouth_sprite_name(room,link)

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

	var folder:="res://docs/art_639/"+tag+"/"
	for id in [148,152]:
		var art:="natural_open_%02d"%(id-144)
		var axis:Array=g.MOUTH_SPRITE_AXES[art]
		var candidates:=[]
		for room in g.world.caves:
			for e in g._visible_exits_for_cave(room.id):
				var socket:Dictionary=e.get("socket",{})
				var center:Vector2=socket.get("center",e.position)
				var inside:Vector2=socket.get("entry_inside",center-Vector2(e.direction)*12)
				var dir:=g._render_project_delta(inside-center).normalized()
				var score:=g._render_project_delta(-Vector2(e.direction)).normalized().dot(Vector2(axis[1]-axis[0]).normalized())
				var automatic:=g._v220_mouth_variant(dir)
				if score>0.82:
					candidates.append({"room":room.id,"e":e,"score":score,"auto":automatic.sprite})
		candidates.sort_custom(func(a,b):return a.score>b.score)
		for index in 3:
			var c:Dictionary=candidates[index]
			var room:int=c.room
			var e:Dictionary=c.e
			g.current_cave_id=room
			g.selected_cave=room
			g.unit_position=g.world.caves[room].position
			g.target=Vector2i(room,e.corridor_id)
			g.forced="" if c.auto==art else art
			g.zoom_level=6.0
			g._focus_world_position(e.position,g.zoom_level)
			for frame in 5:
				preview.sync(g)
				g.queue_redraw()
				await process_frame
			await RenderingServer.frame_post_draw
			var shot:=root.get_texture().get_image()
			var center:=Vector2i(g._world_to_screen(e.position)*Vector2(shot.get_size())/g.get_viewport_rect().size)
			var box:=Rect2i(center-Vector2i(430,440),Vector2i(860,700))
			box.position=box.position.clamp(Vector2i.ZERO,shot.get_size()-box.size)
			var key:="%02d_%d_%d"%[g.profile,id,index]
			print("CASE ",key," forced ",not g.forced.is_empty()," room ",room+1," gallery ",e.corridor_id+1," direction ",e.direction," auto ",c.auto," point ",center)
			assert(shot.get_region(box).save_png(folder+key+".png")==OK)
	g.queue_free()
	await process_frame
	await process_frame
	print("MOUTHS_OK")
	quit()
