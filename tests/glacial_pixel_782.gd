extends SceneTree
const Game=preload("res://tests/orde_717.gd").TestGame
const Preview=preload("res://scripts/campaign_3d_preview.gd")
const OUT="res://docs/pixel_782/"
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

const NAMES:=["original","suau","detallat","retro"]
var layer:=ColorRect.new()
var copy:=BackBufferCopy.new()
var mat:=ShaderMaterial.new()
func choose(index:int):
	copy.visible=index!=0
	layer.visible=index!=0
	if index:mat.set_shader_parameter("style",index)
	g.queue_redraw()
func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_1,KEY_2,KEY_3,KEY_4]:
		choose(event.keycode-KEY_1)
func compare():
	g.show()
	copy.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
	copy.z_index=4
	g.add_child(copy)
	layer.z_index=5
	layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.size=g.get_viewport_rect().size
	mat.shader=preload("res://shaders/glacial_pixel_preview.gdshader")
	layer.material=mat
	g.add_child(layer)
	var view:=g._view_rect()
	var pos:=Vector2(view.get_center().x,view.end.y-44)
	mat.set_shader_parameter("status_bounds",Vector4(pos.x-40,pos.y-18,pos.x+40,pos.y+18))
	print("PIXEL ",g.seed_value," room ",g.current_cave_id+1," zoom ",g.zoom_level," ",pos)
	for index in 4:
		choose(index)
		for frame in 5:
			preview.sync(g)
			g.queue_redraw()
			await process_frame
		await RenderingServer.frame_post_draw
		var img:=root.get_texture().get_image()
		assert(img.save_png(OUT+NAMES[index]+".png")==OK)
		var crop:=img.get_region(Rect2i(528,294,432,210))
		crop.resize(864,420,Image.INTERPOLATE_NEAREST)
		assert(crop.save_png(OUT+NAMES[index]+"_detall.png")==OK)
		img.resize(720,450,Image.INTERPOLATE_LANCZOS)
		img.save_png(OUT+NAMES[index]+"_mini.png")
	print("PIXEL OK")
	if not "interactive" in OS.get_cmdline_user_args():quit()
	else:choose(2)

func run():
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b782/"))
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
	var s:Dictionary=g.world[ice.KEY]
	assert(s.stage==1)
	var cave:Dictionary=g.world.caves[r]
	place(r,cave.position)
	g.run_navigation_button.button_pressed=true
	g.fatigue=100
	g._run_locked=false
	await compare()
