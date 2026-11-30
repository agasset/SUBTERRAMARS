extends SceneTree
const MainScene = preload("res://scenes/main.tscn")
func _initialize():
	call_deferred("run")
func run():
	var game = MainScene.instantiate()
	game._isolated_campaign_preview=true
	game.seed_value=134050
	root.add_child(game)
	current_scene=game
	while game.world.is_empty() or game._generation_busy: await process_frame
	game.set_process(false)
	game._descend_to_level_one()
	game._ensure_solid_room_rocks()
	game.discovery_dialog.hide()
	game.achievement_toast.hide()
	var corridor: Dictionary = {}
	for candidate in game.world.corridors:
		if int(candidate.a)==int(game.world.entry) or int(candidate.b)==int(game.world.entry):
			corridor=candidate
			break
	var neighbor: int = corridor.b if int(corridor.a)==int(game.world.entry) else corridor.a
	game.explored_caves[neighbor]=true
	game._reveal_entire_room(game.world.caves[neighbor])
	game.discovered_exits[game._exit_key(int(corridor.a),int(corridor.id))]=true
	game.discovered_exits[game._exit_key(int(corridor.b),int(corridor.id))]=true
	var length: float=0.0
	for i in range(1,corridor.points.size()): length+=corridor.points[i-1].distance_to(corridor.points[i])
	game.completed_gallery_traces[corridor.id]=true
	var focus: Vector2=(Vector2(corridor.exit_a)+Vector2(corridor.exit_b))*0.5
	game._focus_world_position(focus,2.0)
	for i in range(15): await process_frame
	for phase in ["camera", "walked-roof"]:
		var samples: Array[float]=[]
		var previous: int=Time.get_ticks_usec()
		for frame in range(90):
			if phase=="camera": game._focus_world_position(focus+Vector2(sin(frame*0.06)*15.0,0),2.0)
			else:
				game.completed_gallery_traces.erase(corridor.id)
				var finish: float=length*(0.35+float(frame)*0.003)
				var trace:=PackedVector2Array([corridor.points[0]])
				var distance: float=0.0
				for i in range(1,corridor.points.size()):
					distance+=corridor.points[i-1].distance_to(corridor.points[i])
					if distance>=finish: break
					trace.append(corridor.points[i])
				trace.append(game._v56_sample_polyline(corridor.points,finish).point)
				game.walked_gallery_spans[corridor.id]=[trace]
				game.unit_position=trace[-1]
			game._v33_perf_report()
			game.queue_redraw()
			await process_frame
			var now: int=Time.get_ticks_usec()
			samples.append(float(now-previous)/1000.0)
			previous=now
		samples.sort()
		var total: float=0.0
		for value in samples: total+=value
		print("RENDER_BENCH ",phase," mean_ms=",snappedf(total/samples.size(),0.1)," p95_ms=",snappedf(samples[85],0.1)," max_ms=",snappedf(samples[-1],0.1))
	# Exercise the production movement/order loop too, without loading or
	# writing a profile. The selected target must be on the real room mask.
	game.unit_position=game._level_access_position(game.world.entry)
	game.selected_cave=game.world.entry
	game._focus_world_position(game.unit_position,2.0)
	var target: Vector2=game.unit_position
	for offset in [Vector2(28,0),Vector2(-28,0),Vector2(0,28),Vector2(0,-28)]:
		var candidate: Vector2=game.unit_position+offset
		if game._point_inside_cave_id(candidate,game.world.entry) and game._segment_is_walkable(game.unit_position,candidate):
			target=candidate
			break
	if target!=game.unit_position:
		game.set_process(true)
		game._handle_move_order(game._world_to_screen(target))
		assert(game.moving)
		var actual_goal: Vector2=game.move_path[-1]
		var samples: Array[float]=[]
		var previous: int=Time.get_ticks_usec()
		for frame in range(300):
			await process_frame
			var now: int=Time.get_ticks_usec()
			samples.append(float(now-previous)/1000.0)
			previous=now
			if not game.moving: break
		assert(not game.moving and game.unit_position.distance_to(actual_goal)<3.0)
		samples.sort()
		print("REAL_ROOM_MOVEMENT_OK frames=",samples.size()," p95_ms=",snappedf(samples[mini(samples.size()-1,floori(samples.size()*0.95))],0.1)," max_ms=",snappedf(samples[-1],0.1))
	# First traversal through the production click order, path validation,
	# discovery and short lamp-install stops; no fixture movement helper.
	game.flashlight_on=true
	game.flashlight_charge=100.0
	game.completed_gallery_traces.erase(corridor.id)
	game.walked_gallery_spans.erase(corridor.id)
	game.gallery_lights_installed.erase(corridor.id)
	game.inspection_corridor_id=-1
	game.set_process(true)
	var socket: Dictionary=game._v117_socket(corridor,game.world.entry)
	game._handle_move_order(game._world_to_screen(socket.center))
	assert(game.moving,"Production gallery order must yield a validated route")
	var gallery_samples: Array[float]=[]
	var previous_frame: int=Time.get_ticks_usec()
	var saw_install:=false
	for frame in range(900):
		await process_frame
		var now: int=Time.get_ticks_usec()
		gallery_samples.append(float(now-previous_frame)/1000.0)
		previous_frame=now
		if not game._gallery_light_job.is_empty(): saw_install=true
		if not game.moving and game._gallery_light_job.is_empty(): break
	assert(not game.moving and game._cave_at_position(game.unit_position)==neighbor)
	assert(game.completed_gallery_traces.has(corridor.id))
	assert(game._gallery_light_sites(corridor).is_empty() or saw_install)
	gallery_samples.sort()
	print("REAL_GALLERY_MOVEMENT_OK frames=",gallery_samples.size()," installs=",saw_install," p95_ms=",snappedf(gallery_samples[mini(gallery_samples.size()-1,floori(gallery_samples.size()*0.95))],0.1)," max_ms=",snappedf(gallery_samples[-1],0.1))
	game.set_process(false)
	assert(not game._save_active_profile())
	print("RENDER_BENCH_OK isolated real scene: synthetic camera/roof benchmark plus production room/gallery movement, installation stops and arrival")
	if OS.get_cmdline_user_args().has("--visual"):
		game.set_process(true)
		return
	quit()
