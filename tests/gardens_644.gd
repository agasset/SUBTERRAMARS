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

	var folder:="res://docs/jardins_644/"+tag+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	for mode in ["general","detall"]:
		for room in [1,3,11,14,16]:
			var dir:Vector2=g._visible_exits_for_cave(room)[0].direction.normalized()
			g.current_cave_id=room
			g.selected_cave=room
			g.unit_position=g.world.caves[room].position
			g.explorer_facing=dir
			g.zoom_level=2.4 if mode=="general" else 5.2
			g._focus_world_position(g.unit_position,g.zoom_level)
			for i in 6:
				preview.sync(g)
				g.queue_redraw()
				await process_frame
			await RenderingServer.frame_post_draw
			assert(root.get_texture().get_image().save_png(folder+mode+"_%02d.png"%(room+1))==OK)
			print(tag," ",mode," ",room+1)
	preview.set_active(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	g.queue_free()
	await process_frame
	await process_frame
	print("GARDENS_OK")
	quit()
