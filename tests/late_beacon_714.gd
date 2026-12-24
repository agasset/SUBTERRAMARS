extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
var g:=Harness.PreviewGame.new()
var preview:=preload("res://scripts/campaign_3d_preview.gd").new()

func _initialize():
	run.call_deferred()

func run():
	var args:=OS.get_cmdline_user_args()
	Engine.max_fps=300
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1280,800)
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	g._p81_preview=preview
	g.add_child(preview)
	preview.show_legend=false
	g._p81_enabled=false
	g.hide()
	assert(await g._new_world(462721))
	await g._arrive_at_level_one()
	await g._change_underground_level(19,-1)
	var src:=6
	var t:=g._corridor_by_id(44)
	assert(src in [t.a,t.b])
	g.current_cave_id=src
	g.selected_cave=src
	g.unit_position=g.world.caves[src].position
	g._reveal_entire_room(g.world.caves[src])
	g.explored_caves[src]=true
	g.crafted_beacons=3
	var first:=g._free_beacon_position(27)
	assert(first.is_finite())
	g.deployed_beacons[27]=first
	assert(not g._gallery_has_continuous_signal(t))
	g.zoom_level=4.5
	g._p81_enabled=true
	g._focus_world_position(g.world.caves[src].position,g.zoom_level)
	await preview.prepare_stratum(g,src)
	preview.set_active(true)
	g.show()
	g.ui_root.hide()
	var site:=g._free_beacon_position(src)
	print("P81 ",site)
	assert(site.is_finite() and g._can_deploy_beacon())
	g._deploy_beacon()
	assert(g.deployed_beacons.has(src) and g._gallery_has_continuous_signal(t))
	assert(g._beacons_remaining()==1)
	for j in 3:
		preview.sync(g)
		g.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_jpg("res://docs/tram_712/balisa.jpg",0.95)==OK)
	print("BEACON OK")
	preview.set_active(false)
	g.queue_free()
	await process_frame
	await process_frame
	quit()
