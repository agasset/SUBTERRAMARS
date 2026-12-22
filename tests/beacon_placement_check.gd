extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game := preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game._p81_preview = preload("res://scripts/campaign_3d_preview.gd").new()
	game.add_child(game._p81_preview)
	game.game_audio.set_enabled(false)
	game.game_audio.music_player.stop()
	game.game_audio.music_player.stream = null
	assert(await game._new_world(134027))
	await game._arrive_at_level_one()
	game.revealed_mask.fill(1)
	game.analysis_mode = true
	game.crafted_beacons = 1
	game.hide()
	var count := 0
	var moved := 0
	var tested := 0
	var largest: Dictionary = {}
	for room in game.world.caves:
		if room.id == game.world.entry: continue
		game.current_cave_id = room.id
		game.selected_cave = room.id
		game.unit_position = room.position
		if game._cave_at_position(game.unit_position) != room.id: continue
		tested += 1
		if room.radius > largest.get("radius",0.0): largest = room
		game._deploy_beacon()
		if not game.deployed_beacons.has(room.id):
			print("NO SITE ",room.id," radius ",room.radius)
			continue
		count += 1
		var point := game._deployed_beacon_position(room.id)
		assert(game._beacon_inside_room(point,room))
		game.deployed_beacons[room.id] = room.position + room.contour[0]
		assert(game._deployed_beacon_position(room.id) == point)
		assert(game._point_inside_cave_id(point,room.id) and game._segment_is_walkable(point,point,true))
		if point != room.position: moved += 1
		assert(game._signal_sources().has(point) and game._beacons_remaining() == 0)
		game._deploy_beacon()
		assert(game._beacons_remaining() == 1)
	print("BEACONS ",count,"/",tested," OFF CENTER ",moved)
	assert(tested == 19 and count == tested and moved > 0)
	game.current_cave_id = largest.id
	game.selected_cave = largest.id
	game.unit_position = largest.position
	var obstacle := {"position":largest.position,"radius":12.0,"cave_id":largest.id}
	game.world.obstacles.append(obstacle)
	game._deploy_beacon()
	assert(game.deployed_beacons.has(largest.id))
	var alternate := game._deployed_beacon_position(largest.id)
	assert(alternate.distance_to(largest.position) >= 18.0)
	assert(game._point_inside_cave_id(alternate,largest.id))
	game._deploy_beacon()
	obstacle.radius = 9999.0
	game._deploy_beacon()
	assert(not game.deployed_beacons.has(largest.id) and game._beacons_remaining() == 1)
	print("BLOCKED CENTER AND FULL ROOM OK")
	quit()
