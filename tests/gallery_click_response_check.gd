extends SceneTree
const MainScene=preload("res://scenes/main.tscn")
func _initialize(): call_deferred("run")
func run():
	var game=MainScene.instantiate()
	game._isolated_campaign_preview=true
	game.seed_value=134050
	root.add_child(game)
	current_scene=game
	while game.world.is_empty() or game._generation_busy: await process_frame
	game.set_process(false)
	await game._descend_to_level_one()
	game.discovery_dialog.hide()
	game.achievement_toast.hide()
	game.flashlight_on=true
	game.rockfall_cooldown=1000.0
	var exits=game._visible_exits_for_cave(game.current_cave_id)
	assert(not exits.is_empty())
	var corridor: Dictionary=game._corridor_by_id(exits[0].corridor_id)
	var neighbor: int=corridor.b if corridor.a==game.current_cave_id else corridor.a
	var socket: Dictionary=game._v117_socket(corridor,game.current_cave_id)
	var before=hash([game.world,game.revealed_mask,game.discovered_exits,game.unit_position])
	for zoom in [0.28,0.5,1.0,3.5,8.0]:
		game.zoom_level=zoom
		var scale=clampf(zoom/3.5,0.85,1.45)
		var marker: Vector2=game._world_to_screen(socket.center)+Vector2(0,-16.0*scale)
		var order: Dictionary=game._resolve_order_target(game._screen_to_world(marker))
		assert(int(order.get("corridor_id",-1))==int(corridor.id),"Visible indicator must own its actual pixels")
		assert(game._known_exit_corridor(socket.center)==int(corridor.id))
		# Former 44px radius reached far beyond the physical socket at overview zoom.
		if zoom<=0.5:
			var outside: Vector2=socket.center+Vector2(socket.outward).orthogonal()*90.0
			assert(game._known_exit_corridor(outside)!=int(corridor.id),"No zoom-expanded mouth influence")
	assert(before==hash([game.world,game.revealed_mask,game.discovered_exits,game.unit_position]))
	# A known neighboring floor keeps its room identity even in overview.
	game.visited_caves[neighbor]=true
	for zoom in [0.28,0.5,2.0]:
		game.zoom_level=zoom
		var order: Dictionary=game._resolve_order_target(game.world.caves[neighbor].position)
		assert(order.get("room_click",false) and int(order.inspection_cave_id)==neighbor)
	game.visited_caves.erase(neighbor)
	game.zoom_level=0.5
	game._focus_world_position((Vector2(socket.center)+Vector2(game.world.caves[neighbor].position))*0.5,0.5)
	for i in range(10): await process_frame
	assert(not game._joined_room_wall_data.has(neighbor),"Unknown room must start cold")
	before=hash([game.world,game.revealed_mask,game.discovered_exits,game.unit_position])
	var started=Time.get_ticks_usec()
	game._handle_move_order(game._world_to_screen(socket.center))
	print("GALLERY_CLICK_ORDER_MS ",float(Time.get_ticks_usec()-started)/1000.0)
	assert(game.moving and game.inspection_corridor_id==int(corridor.id))
	var previous=Time.get_ticks_usec()
	var frames: Array[float]=[]
	for i in range(10):
		game.queue_redraw()
		await process_frame
		var now=Time.get_ticks_usec()
		frames.append(float(now-previous)/1000.0)
		previous=now
		assert(not game._joined_room_wall_data.has(neighbor),"Click must not bake an undiscovered destination")
	assert(not game._can_inspect_cave(neighbor))
	assert(before==hash([game.world,game.revealed_mask,game.discovered_exits,game.unit_position]),"Ordering and rendering must not move or reveal without simulation")
	print("GALLERY_CLICK_RESPONSE_OK exact indicators at 5 zooms, bounded mouth picking, neighboring floor priority, no hidden destination bake; post-click frames_ms=",frames)
	if OS.get_cmdline_user_args().has("--visual"):
		game.moving=false
		game._focus_world_position(game.unit_position,2.0)
		return
	game.queue_free()
	await process_frame
	quit()
