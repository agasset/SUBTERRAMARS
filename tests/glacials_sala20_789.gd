extends SceneTree
const Game=preload("res://tests/orde_717.gd").TestGame
const Preview=preload("res://scripts/campaign_3d_preview.gd")
const OUT="res://docs/boques_785/"
var g:=Game.new()
var preview:=Preview.new()
var visual:=false
func _initialize():
	call_deferred("run")

func place(room:int,p:Vector2):
	g.selected_cave=room
	g.current_cave_id=room
	g.unit_position=p
	g.explored_caves[room]=true
	g.moving=false
	g.ui_root.hide()
	g.analysis_mode=true
	g.surface_mode=false
	g._focus_world_position(g.world.caves[room].position,5.4)

func compare():
	g.show()
	for frame in 5:
		preview.sync(g)
		g.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	assert(g.seed_value==134027 and g.current_cave_id==19)
	assert(img.save_png(OUT+"original.png")==OK)
	img.resize(720,450,Image.INTERPOLATE_LANCZOS)
	assert(img.save_png(OUT+"original_mini.png")==OK)
	quit()
func run():
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/"))
	visual=true
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1440,900)
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g._p81_enabled=false
	g._p81_preview=preview
	g.add_child(preview)
	preview.show_legend=false
	preview.set_active(false)
	g.hide()
	var ice:=g._glacial_cycle
	var path:="res://tmp/b639/survival717_kenji/Godot/app_userdata/SUBTERRA- MARS/d4.sav"
	g._restore_saved_game(preload("res://scripts/local_save_store.gd").read_profile_file(path).game)
	g.surface_mode=false
	g.dev_mode=visual
	g.world.drone_lit_rooms={}
	g.revealed_mask.fill(1)
	g.equipped_modifiers.clear()
	assert(ice.applicable(g))
	if visual:
		g._p81_enabled=true
		await preview.prepare_stratum(g,g.world.entry)
		preview.set_active(true)
	var r:=-1
	var best:=-1.0
	for cave in g.world.caves:
		g.world.drone_lit_rooms[cave.id]=true
		place(cave.id,cave.position)
		ice.tick(g,0.01)
		if g._room_environment(cave.id)!="gel" or ice.lamps(g,cave.id).is_empty(): continue

		if cave.radius>best and cave.radius<105:
			r=cave.id
			best=cave.radius

	assert(r>=0)
	for m in preview.room_mouths(g,r): print("DOOR ",m.position," ",m.direction," ",m.width)
	var s:Dictionary=g.world[ice.KEY]
	assert(s.stage==1)
	var cave:Dictionary=g.world.caves[r]
	place(r,cave.position)
	g.run_navigation_button.button_pressed=true
	g.fatigue=100
	g._run_locked=false
	await compare()
