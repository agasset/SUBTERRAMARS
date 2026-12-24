extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
const Preview = preload("res://scripts/campaign_3d_preview.gd")
var OUT:="res://docs/llavors_674/expedicio/"
const ExpeditionGame=preload("res://scripts/main.gd")
var g:ExpeditionGame=Harness.PreviewGame.new()
var preview:=Preview.new()
var events:=[]
var steps:=0
var shots:=0
var falls:=0
var trips:=0
var in_fall:=false

func snap(label:String):
	var file:="%03d.jpg"%events.size()
	var row:={"label":label,"time":steps*0.06,"image":file,"room":g._cave_at_position(g.unit_position)+1,"suit":g.suit_integrity,"boots":g.boots_integrity,"oxygen":g.oxygen_seconds,"hp":g.health,"energy":g.flashlight_charge,"tool":g.mining_tool_integrity,"shots":shots,"falls":falls,"trips":trips}
	events.append(row)
	print("EVENT ",row," ",g.status_label.text)
	g.zoom_level=2.8
	g._focus_world_position(g.unit_position,2.8)
	for i in 2:
		preview.sync(g)
		g.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_jpg(OUT+file,0.94)==OK)

func advance():
	g._process_gameplay(0.06)
	if is_instance_valid(g._cave_lighting):g._cave_lighting._process(0.06)
	steps+=1
	if g.rockfall_corridor_id>=0:
		if not in_fall:
			in_fall=true
			falls+=1
			await snap("Despreniment G%02d"%(1+g.rockfall_corridor_id))
		if not g.moving and g.rockfall_clear_remaining<=0:g._clear_rockfall_at(g._world_to_screen(g.rockfall_position))
	elif in_fall:
		in_fall=false
		await snap("Pas recuperat")
	var enemy:=g.defence_system._nearest_live_enemy(g,70,true)
	if not enemy.is_empty() and g.defence_system._can_see_enemy(g,enemy) and g.defence_system.fire(g,enemy):
		shots+=1
		if shots==1 or enemy.hp<=0:await snap("Defensa · pols %d"%shots)
	if steps%100==0:await process_frame

func explore(id:int):
	var cave:Dictionary=g.world.caves[id]
	for j in 35:
		if g._room_is_fully_lit(id):break
		var goal:Vector2=cave.position
		if j>0:
			var far:=0.0
			for i in g._room_scan_cells(cave):
				if g.revealed_mask[i]!=0 or g.world.terrain_mask[i]==0:continue
				var pt:=(Vector2(i%g.world.grid_size.x,int(i/g.world.grid_size.x))+Vector2(0.5,0.5))*float(g.world.cell_size)
				if pt.distance_to(g.unit_position)>far:
					far=pt.distance_to(g.unit_position)
					goal=pt.lerp(cave.position,0.14+0.07*(j%6))
		g._handle_move_order(g._world_to_screen(goal),{"explore_room":id,"position":goal})
		var anchor:=g.unit_position
		for k in 300:
			await advance()
			if not g.moving or g.health<=0:break
			if k%50==49 and "blind765" in OS.get_cmdline_user_args():
				if anchor.distance_to(g.unit_position)<1 and g._cave_at_position(g.unit_position)==id:
					g._recover_stuck_explorer()
					break
				anchor=g.unit_position
		if g.health<=0:return false
	for i in 160:
		if not g._room_exit_waiting_for_fog(id):return true
		await advance()
	print("FOG ",id," ",g._room_reveal_ratio(cave)," ",g.status_label.text)
	return false

func cross(link:Dictionary):
	var src:=g.current_cave_id
	var dst:int=link.a if src==link.b else link.b
	var goal:=g._arrival_point(dst,link.id)
	var passed:=false
	for k in (2400 if "blind765" in OS.get_cmdline_user_args() else 950):
		if g.health<=0:break
		if not g.moving and g.rockfall_corridor_id<0:
			if g._cave_at_position(g.unit_position)==dst and g.current_cave_id==dst:
				trips+=1
				await snap("Arribada S%02d"%(dst+1))
				return await explore(dst)
			g._handle_move_order(g._world_to_screen(goal),{"position":goal,"inspection_cave_id":dst,"corridor_id":link.id})
			if not g.moving and g.rockfall_corridor_id<0:break
		await advance()
		if not passed and g._cave_at_position(g.unit_position)<0:
			passed=true
			await snap("Travessa G%02d"%(link.id+1))
	print("STOP ",src+1," -> ",dst+1," ",g.status_label.text," ",g.current_cave_id," ",g.unit_position," ",g.moving," ",g.health)
	return false

func _initialize():
	run.call_deferred()

func run():
	var campaign:=int(OS.get_cmdline_user_args()[0])
	var trial:=int(OS.get_cmdline_user_args()[1]) if OS.get_cmdline_user_args().size()>1 else 0
	OUT+="ascensor%d/"%trial if campaign==271828 else "%d_%d/"%[campaign,trial]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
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
	assert(await g._new_world(campaign))
	await g._descend_to_level_one()
	g._p81_enabled=true
	await preview.prepare_stratum(g,g.world.entry)
	preview.set_active(true)
	g.show()
	g.ui_root.hide()
	assert(not g.dev_mode and not g.surface_mode and g.analysis_mode)
	if is_instance_valid(g._cave_lighting):g._cave_lighting.set_process(false)
	seed(campaign+trial)
	await advance()
	await snap("Sortida")
	print("ENEMIES ",g.world.get("predators_v1",{}).keys()," ",g._beacons_remaining())
	var path:=[]
	var ok:bool=await explore(g.current_cave_id)
	for n in 6:
		if not ok or g.health<50 or g.oxygen_seconds<160:break
		var best:={}
		for e in g._visible_exits_for_cave(g.current_cave_id):
			var t:=g._corridor_by_id(e.corridor_id)
			var dest:int=t.a if t.b==g.current_cave_id else t.b
			if g.visited_caves.has(dest):continue
			if not g._can_enter_room_with_signal(dest,t.id) and g._can_deploy_beacon():g._deploy_beacon()
			if not g._can_enter_room_with_signal(dest,t.id):continue
			best=t
			if not g.defence_system.predator(g,dest).is_empty():break
		if best.is_empty():break
		ok=await cross(best)
		path.push_front(best)
	for t in path:
		if not ok:break
		ok=await cross(t)
	ok=ok and trips>0 and g._can_return_to_base()
	await snap("Retorn a l’ascensor" if ok else "Aturada")
	if ok:g._return_to_surface_base()
	print("RESULT ",g.surface_mode," ",trips," ",shots," ",falls," ",steps)
	var file:=FileAccess.open(OUT+"run.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"rng":campaign+trial,"seed":campaign,"surface":g.surface_mode,"events":events}))
	file.close()
	ok=ok and g.surface_mode and g.health>0
	preview.set_active(false)
	g.queue_free()
	await process_frame
	await process_frame
	quit(0 if ok else 1)
