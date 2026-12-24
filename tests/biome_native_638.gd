extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
const Preview = preload("res://scripts/campaign_3d_preview.gd")
const Art = preload("res://scripts/biome_art.gd")

func _initialize():
	run.call_deferred()

func run():
	var g := Harness.PreviewGame.new()
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	g._p81_enabled=false
	var preview:=Preview.new()
	g._p81_preview=preview
	g.add_child(preview)
	preview.show_legend=false
	g.hide()
	assert(await g._new_world(134027))
	g.ui_root.hide()
	var args:=OS.get_cmdline_user_args()
	if args.is_empty(): args=PackedStringArray(["4","7","10","13","16","19","20"])
	for arg in args:
		var depth:=int(arg)
		g.hide()
		preview.set_active(false)
		g._p81_enabled=false
		await g._change_underground_level(depth,-1)
		assert(g.current_level==depth)
		var profile:=g._biome_at_depth(depth)
		assert(g.world.biome_profile==profile)
		var entry:=int(g.world.entry)
		g.dev_mode=false
		g._p81_enabled=true
		g._isolated_campaign_preview=false
		await g._prepare_stratum_room_art(entry)
		g._isolated_campaign_preview=true
		assert(preview.has_prepared_stratum(g) and preview.formations_active)
		assert(preview.room_profiles.size()==g.world.caves.size())
		assert(preview.classic_floor_materials.size()==g.world.caves.size())
		g.ui_root.hide()
		preview.set_active(true)
		g.show()
		g.zoom_level=3.0
		g._focus_world_position(g.unit_position,g.zoom_level)
		for frame in 8:
			preview.sync(g)
			g.queue_redraw()
			await process_frame
		await RenderingServer.frame_post_draw
		var art:=preview.room_wall_texture(g,entry)
		assert(art.resource_path.begins_with(Art.ROOT+str(Art.PROFILES[profile])+"/"))
		assert(root.get_texture().get_image().save_png("res://tmp/b635/estrat_%02d.png"%depth)==OK)
		print("NATIVE ",depth," ",profile," rooms ",g.world.caves.size()," cache ",preview.cache_status)
	preview.set_active(false)
	g.queue_free()
	await process_frame
	await process_frame
	print("NATIVE_OK")
	quit()
