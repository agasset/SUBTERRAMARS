extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game = preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game._install_pause_system()
	game.game_audio.set_enabled(false)
	assert(await game._new_world(134027))
	game.current_level = 1
	game.hide()
	game.surface_mode = false
	game.analysis_mode = true
	game.revealed_mask.fill(1)
	var entry: Dictionary = game.world.caves[game.world.entry]
	game.unit_position = entry.position
	game.current_cave_id = entry.id
	game.selected_cave = entry.id
	game.explored_caves[entry.id] = true
	game.teleport_portals_installed.assign({1:true, 4:true})
	var portal: Vector2 = game._p157_portal_position(entry)
	assert(portal.is_finite())
	game.unit_position = portal
	game._update_base_return_availability()
	assert(game.nearest_portal_button.visible and not game.nearest_portal_button.disabled)
	game.nearest_portal_button.pressed.emit()
	assert(game.depth_trip_target == -1 and game.current_level == 1 and game.status_label.text.contains("PORTAL"))
	print("NEAREST_PORTAL_OK")
	# Two neighbouring strata. The downward trip ends directly at the portal.
	var known: Dictionary = game.completed_gallery_traces.duplicate()
	for link in game.world.corridors: game.completed_gallery_traces[link.id] = true
	game.current_level = 2
	game.inactive_levels[1] = game._level_snapshot()
	game.inactive_levels[3] = game._level_snapshot()
	game.teleport_portals_installed.assign({1:true,3:true})
	game.unit_position = game.world.caves[game.descent_access].position
	assert(game._nearest_portal_depth() == 3)
	game.teleport_portals_installed.erase(3)
	assert(game._nearest_portal_depth() == 1)
	game.completed_gallery_traces.clear()
	assert(game._nearest_portal_depth() == -1)
	game.completed_gallery_traces.assign(known)
	game.inactive_levels.erase(1)
	game.inactive_levels.erase(3)
	game.current_level = 1
	game.teleport_portals_installed.assign({1:true,4:true})
	game.unit_position = portal
	print("PORTAL_ROUTES_OK")
	game._focus_world_position(portal, 4.0)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = game._p157_portal_rect(portal).get_center()
	for down in [true,false]:
		click.pressed = down
		game._input(click)
	assert(is_instance_valid(game._p157_portal_menu) and game._p157_portal_menu.visible)
	assert(game._p157_portal_menu.get_item_id(0) == 0 and game._p157_portal_menu.get_item_id(1) == 4)
	game._p157_portal_menu.hide()
	print("UNDERGROUND_PORTAL_OK")
	var defence = game.defence_system
	var enemy := {"hp":50.0,"max_hp":100.0,"combat_version":3,"alert":true,"stun":0.0,"cooldown":0.0,"windup":0.0,"species":"depredador_oxidat","biome":1}
	defence._ensure_combat_profile(game,enemy)
	assert(enemy.hp == defence.stats(1).hp * 0.5)
	var dead := {"hp":0.0,"combat_version":3}
	defence._ensure_combat_profile(game,dead)
	assert(dead.hp == 0.0)
	var predators := {}
	game.world.predators_v1 = predators
	var goal := -1
	var tunnel := {}
	var encounter := Vector2.ZERO
	for link in game.world.corridors:
		if link.a in [entry.id,game.descent_access] or link.b in [entry.id,game.descent_access]: continue
		var point: Vector2 = link.points[link.points.size()/2]
		if game._cave_at_position(point) >= 0 or not game._point_inside_corridor(point,link): continue
		var start: Vector2 = link.exit_a.move_toward(game.world.caves[link.a].position,20.0)
		if game._cave_at_position(start) != link.a or start.distance_to(point) < 60.0 or start.distance_to(point) > 250.0: continue
		if game._find_path(start,point,link,false,-1,false,true).is_empty(): continue
		var ahead := point.move_toward(link.exit_b, 32.0)
		if game._cave_at_position(ahead) >= 0 or not game._segment_is_walkable(point,ahead,true): continue
		encounter = ahead
		tunnel = link
		enemy.position = start
		enemy.cave_id = link.a
		predators[link.a] = enemy
		game.fauna_sites[link.a] = start
		game.fauna_species_by_room[link.a] = enemy.species
		game.unit_position = point
		goal = link.b
		break
	assert(goal >= 0)
	var origin: Vector2 = enemy.position
	for step in range(160):
		defence._tick_predator_travel(game,predators,-1,0.05)
	assert(enemy.position == origin and not enemy.has("travel_destination"))
	assert(not defence._start_travel(game,enemy,tunnel,goal,false))
	print("GALLERY_RESERVED_OK")
	# A pursuit already in transit, including a save from before the fix.
	enemy.position = encounter
	enemy.travel_destination = goal
	enemy.pursuit_origin = origin
	enemy.repath_left = 0.0
	enemy.travel_route = PackedVector2Array([game.unit_position])
	assert(not defence.blocks_gallery_route(game,encounter))
	var shield: float = game.defence_state.shield
	var health: float = game.health
	enemy.windup = 0.01
	game.moving = true
	defence.tick(game,0.05)
	assert(enemy.windup == 0.0 and game.moving)
	assert(enemy.has("yield_from"))
	assert(defence.fire(game,enemy))
	for step in range(24):
		defence.tick(game,0.05)
		assert(enemy.windup == 0.0 and defence.attack_left == 0.0)
	assert(game.health == health and game.defence_state.shield == shield)
	game.moving = false
	assert(defence.fire(game,enemy))
	assert(enemy.armor == 0 and enemy.stun > 0.0)
	print("GALLERY_SAFE_OK")
	var player_start: Vector2 = game.unit_position
	var crossing_enemy := enemy.duplicate(true)
	game.unit_position = encounter
	assert(not defence.blocks_gallery_route(game,tunnel.exit_b))
	assert(not defence._can_see_enemy(game,enemy) or enemy.position.distance_to(encounter) >= 21.0)
	var pursuing := enemy.duplicate(true)
	var descent: int = game.descent_access
	game.descent_access = goal
	game.unit_position = game.world.caves[goal].position
	for step in range(200):
		defence.tick(game,0.05)
		assert(game._cave_at_position(enemy.position) != goal)
		if not enemy.has("travel_destination"): break
	assert(not enemy.has("travel_destination"))
	print("REFUGE_OK")
	game.descent_access = descent
	predators[pursuing.cave_id] = pursuing
	for step in range(250):
		defence.tick(game,0.05)
		if predators.has(goal): break
	if not predators.has(goal):
		print("STALLED ",pursuing," target ",game.unit_position," arrival ",game._arrival_point(goal,tunnel.id)," room ",game._cave_at_position(pursuing.position))
	assert(predators.has(goal) and pursuing.cave_id == goal and not pursuing.has("travel_destination"))
	print("NEXT_ROOM_OK")
	assert(game._fauna_ground_is_clear(pursuing.position,goal))
	var corpse := pursuing.duplicate(true)
	corpse.hp = 0.0
	corpse.position = tunnel.exit_b
	corpse.cave_id = tunnel.a
	corpse.travel_destination = goal
	predators.clear()
	predators[tunnel.a] = corpse
	game.unit_position = game._arrival_point(goal,tunnel.id)
	assert(game._try_predator_click(game._world_to_screen(corpse.position)))
	assert(game.fauna_samples.has(tunnel.a))
	game.fauna_samples.erase(tunnel.a)
	predators.clear()
	predators[goal] = pursuing
	print("MOUTH_SAMPLE_OK")
	var hunt_grid = defence._grid(game,goal)
	var hunt_start = defence._nearest(hunt_grid,pursuing.position)
	var far := 0.0
	for y in range(hunt_grid.region.position.y,hunt_grid.region.end.y):
		for x in range(hunt_grid.region.position.x,hunt_grid.region.end.x):
			var cell := Vector2i(x,y)
			if hunt_grid.is_point_solid(cell): continue
			var point: Vector2 = hunt_grid.get_point_position(cell)
			var distance: float = point.distance_to(pursuing.position)
			if distance <= far or distance > 100: continue
			var path = defence._route(game,hunt_grid,hunt_start,point,goal)
			if path[-1].distance_to(point) > 31: continue
			far = distance
			game.unit_position = point
	assert(far > 40.0)
	pursuing.alert = true
	for step in range(240):
		defence.tick(game,0.05)
		if defence.attack_left > 0.0: break
	assert(defence.attack_left > 0.0)
	print("ROOM_ATTACK_OK")
	# Run the actual movement loop with a traveller ahead, without further input.
	predators.clear()
	predators[tunnel.a] = crossing_enemy
	game.unit_position = player_start
	game.selected_cave = tunnel.a
	game.current_cave_id = tunnel.a
	game.inspection_corridor_id = tunnel.id
	game.inspection_destination_cave_id = goal
	game.inspect_on_cave_arrival = true
	game.explored_caves[goal] = true
	game.explored_caves[tunnel.a] = true
	game.rockfall_cooldown = 120.0
	game.move_target = game.world.caves[goal].position
	game.move_path = game._find_path(player_start,game.move_target,tunnel,false,-1,false,true)
	assert(not game.move_path.is_empty())
	game.moving = true
	for step in 600:
		game._process_gameplay(0.05)
		if game._cave_at_position(game.unit_position) == goal: break
		assert(game.moving and defence.attack_left == 0.0)
	assert(game._cave_at_position(game.unit_position) == goal)
	print("UNINTERRUPTED_CROSSING_OK")
	game.moving = false
	game.inspection_corridor_id = -1
	if OS.get_cmdline_user_args().has("gardens"):
		game._build_achievements_ui()
		for depth in [4,7,10,13,16]:
			if game._biome_at_depth(depth) != 10: continue
			await game._change_underground_level(depth,-1)
			break
		assert(game._biome_at_depth(game.current_level) == 10)
		game.revealed_mask.fill(1)
		predators = {}
		game.world.predators_v1 = predators
		entry = game.world.caves[game.world.entry]
		print("GARDENS ",game.current_level)
	var completed := 0
	var attempts := 0
	var refused := 0
	for link in game.world.corridors:
		if link.a in [entry.id,game.descent_access] or link.b in [entry.id,game.descent_access]: continue
		for source in [link.a,link.b]:
			var dest: int = link.b if source == link.a else link.a
			var approach: PackedVector2Array = defence._landing_path(game,game._arrival_point(source,link.id),source)
			if approach.is_empty(): continue
			var start := approach[-1]
			var actor := {"hp":100.0,"alert":true,"position":start,"cave_id":source,"species":"depredador_oxidat","stun":0.0,"windup":0.0}
			predators.clear()
			predators[source] = actor
			game.unit_position = game.world.caves[dest].position
			attempts += 1
			if not defence._start_travel(game,actor,link,dest,true):
				var grid: AStarGrid2D = defence._grid(game,dest)
				var cells := 0
				for y in range(grid.region.position.y,grid.region.end.y):
					for x in range(grid.region.position.x,grid.region.end.x):
						if game._fauna_ground_is_clear(grid.get_point_position(Vector2i(x,y)),dest): cells += 1
				assert(cells == 0 and not actor.has("travel_destination") and actor.position == start)
				print("NO_FREE_FLOOR ",source," -> ",dest)
				# Simulate a traveller already in this corridor in an older save.
				actor.position = link.points[link.points.size()/2]
				actor.travel_route = PackedVector2Array()
				actor.travel_destination = dest
				actor.pursuit_origin = start
				for i in 800:
					defence._tick_predator_travel(game,predators,dest,0.05)
					if not actor.has("travel_destination"): break
				assert(not actor.has("travel_destination") and game._fauna_ground_is_clear(actor.position,source))
				refused += 1
				continue
			var original: PackedVector2Array = actor.travel_route.duplicate()
			for i in 800:
				game.unit_position = game.world.caves[dest].position + Vector2.RIGHT * (12 if i%2 else -12)
				if i > 300: game.unit_position = original[-1] + Vector2(70,0)
				defence._tick_predator_travel(game,predators,dest,0.05)
				if actor.cave_id == dest: break
				assert(actor.travel_route.is_empty() or actor.travel_route[-1] == original[-1])
			if actor.cave_id == dest and game._fauna_ground_is_clear(actor.position,dest): completed += 1
			else: print("STUCK ",source," -> ",dest," ",actor," target ",game.unit_position)
	print("CROSSINGS ",completed,"/",attempts," SAFE_RETREATS ",refused)
	assert(completed + refused == attempts and completed > 0)
	game.queue_free()
	for i in 4: await process_frame
	quit()
