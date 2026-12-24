extends SceneTree
const Game=preload("res://tests/orde_717.gd").TestGame
const OUT="res://docs/campanya_757/"
var images:=OUT
var checkpoints:="res://tmp/b757/"
var g:=Game.new()
var preview:=preload("res://scripts/campaign_3d_preview.gd").new()

func _initialize():
	run.call_deferred()

func focus(room:int,point:Vector2,z:=4.0):
	g.selected_cave=room
	g.zoom_level=z
	g._focus_world_position(point,z)
	g.camera_offset.y-=50

func shot(tag:String):
	g.show()
	g.ui_root.show()
	g._layout_panels()
	if is_instance_valid(g.action_notice_panel):g.action_notice_panel.hide()
	for i in 4:
		preview.sync(g)
		g.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var filename:="%02d_%s.jpg"%[g.current_level,tag]
	assert(root.get_texture().get_image().save_jpg(images+filename,0.93)==OK)
	print("SHOT ",filename," ",g.current_cave_id+1," ",g._biome_at_depth(g.current_level)," ",preview.cache_status)

func load_level(d:int,tag:String):
	preview.set_active(false)
	g.hide()
	g._p81_enabled=false
	var f:=FileAccess.open(checkpoints+"%02d_%s.bin"%[d,tag],FileAccess.READ)
	var data:Dictionary=f.get_var(false)
	f.close()
	assert(g._valid_saved_game(data))
	g._restore_saved_game(data)
	assert(g.current_level==d and not g.dev_mode)
	g.analysis_mode=true
	g.surface_mode=false
	g._p81_enabled=true
	var r:=g.current_cave_id
	focus(r,g.world.caves[r].position)
	await preview.prepare_stratum(g,r)
	preview.set_active(true)

func run():
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b757/view/"))
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1440,900)
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g._p81_preview=preview
	g.add_child(preview)
	preview.show_legend=false
	var args:=OS.get_cmdline_user_args()
	for d in range(int(args[0]),int(args[1])+1):
		await compare(d)
	print("VIEWS OK")
	quit()

func compare(d:int):
	await load_level(d,"site")
	var item:Dictionary=g.world.martian_relics_v1[0]
	assert(g.collected_martian_relics.size()==d-1 and g.current_cave_id==item.cave_id)
	var center:Vector2=g.world.caves[item.cave_id].position
	focus(item.cave_id,center.lerp(item.position,0.40))
	await shot("site")
	assert(g._try_collect_martian_relic(g._relic_hit_box(item.position).get_center()))
	assert(g.collected_martian_relics.size()==d)
	if d==19:g._threshold.tick(g,0.05)
	await shot("taken")
	if d==19:
		await load_level(d,"orbit")
		focus(item.cave_id,center.lerp(item.position,0.40))
		await shot("orbit")
	if d==20:
		for tag in ["half","power","final"]:
			await load_level(d,tag)
			g.show()
			g.ui_root.show()
			g._layout_panels()
			await process_frame
			g._core_energy._frame(g)
			await shot(tag)
