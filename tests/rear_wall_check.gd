extends SceneTree

const Preview = preload("res://scripts/campaign_3d_preview.gd")
const Harness = preload("res://scripts/organism_preview.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game = Harness.PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
	var preview = Preview.new()
	game._p81_preview = preview
	game.add_child(preview)
	preview.show_legend = false
	assert(await game._new_world(134027))
	game.ui_root.hide()
	game.current_level = 1
	game.surface_mode = false
	game.analysis_mode = true
	game._p81_enabled = true
	game._ensure_solid_room_rocks()
	game.world["drone_lit_rooms"] = {}
	game.revealed_mask.fill(1)
	await preview.prepare_stratum(game,3)
	preview.set_active(true)
	game._p94_sync_fog()
	var best := -INF
	var lamp := Vector2.ZERO
	for room in game.world.caves:
		if room.id == game.world.entry: continue
		for p in preview.room_lamp_layout(game,room):
			if p == preview.wall_lamp_anchor(game,room): continue
			var score: float = (room.position.y-p.y)/room.radius
			if score <= best or preview._lamp_occluded(p,preview.prop_wall_indices[room.id]): continue
			best = score
			lamp = p
			game.current_cave_id = room.id
	var id: int = game.current_cave_id
	game.selected_cave = id
	game.explored_caves[id] = true
	game.world.drone_lit_rooms[id] = true
	game.unit_position = game.world.caves[id].position
	game.zoom_level = 11.0
	game._focus_world_position(lamp,game.zoom_level)
	for i in 5:
		preview.sync(game)
		game.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var shot := root.get_texture().get_image()
	var scale := Vector2(shot.get_size())/root.get_visible_rect().size
	var foot: Vector2 = game._world_to_screen(lamp)
	var area := Rect2i(Vector2i(foot*scale)-Vector2i(540,480),Vector2i(1080,780))
	shot.get_region(area).save_png("res://tmp/rear_lamp.png")
	# Force a floor decal to overlap the stem in projection. It must still be
	# masked on the wall beside the lamp, but the post itself is in front.
	var targets: Array[Dictionary] = [{"room_id":id,"on_floor":true,
		"screen_rect":Rect2(foot-Vector2(80,140),Vector2(160,115))}]
	var props: Array[Dictionary] = [{"kind":"lamp","point":lamp,"data":false}]
	game._collect_scenery_occlusion_targets(props,true)
	preview.sync_prop_clip(game,targets,game.zoom_level)
	var floor_mask: Image = preview.prop_clip_texture.get_image()
	targets.append_array(game._scenery_occlusion_targets)
	preview.sync_prop_clip(game,targets,game.zoom_level)
	var mask: Image = preview.prop_clip_texture.get_image()
	var tested := 0
	var clipped := 0
	for y in range(32,124,3):
		var pixel := Vector2i((foot-Vector2(0,y))*Vector2(mask.get_size())/root.get_visible_rect().size)
		if floor_mask.get_pixelv(pixel).r < 0.9: continue
		tested += 1
		if mask.get_pixelv(pixel).r > 0.1: clipped += 1
		var side := pixel+Vector2i(17,0)
		assert(mask.get_pixelv(side) == floor_mask.get_pixelv(side))
	print("REAR_LAMP room=",id," tested=",tested," clipped=",clipped)
	assert(tested > 0 and clipped == 0)
	# A solid foreground wall must still mask the very same upright sprite.
	var raster: Dictionary = preview.prop_wall_indices[id]
	var front := raster.duplicate()
	var depths: PackedFloat32Array = raster.values.duplicate()
	depths.fill(1e6)
	front.values = depths
	preview.prop_wall_indices[id] = front
	preview.sync_prop_clip(game,game._scenery_occlusion_targets,game.zoom_level)
	var covered: Image = preview.prop_clip_texture.get_image()
	var center := Vector2i((foot-Vector2(0,70))*Vector2(mask.get_size())/root.get_visible_rect().size)
	assert(covered.get_pixelv(center).r > 0.2)
	preview.prop_wall_indices[id] = raster
	print("FRONT_WALL_OK")
	game.queue_free()
	for i in 4: await process_frame
	quit()
