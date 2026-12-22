extends SceneTree

# Fixed seed and camera path. Run alone with a hardware renderer.
class MeasuredPreview extends "res://scripts/campaign_3d_preview.gd":
	var clip_us := 0
	var calls := 0
	func sync_prop_clip(game: CanvasItem, targets: Array[Dictionary], zoom: float) -> void:
		var start := Time.get_ticks_usec()
		super.sync_prop_clip(game,targets,zoom)
		clip_us += Time.get_ticks_usec()-start
		calls += 1

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game = preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
	var preview := MeasuredPreview.new()
	game._p81_preview = preview
	game.add_child(preview)
	preview.show_legend = false
	assert(await game._new_world(134027))
	game.ui_root.hide()
	game.current_level = 1
	game.dev_mode = true
	game.surface_mode = false
	game.analysis_mode = true
	game._ensure_solid_room_rocks()
	game.revealed_mask.fill(1)
	var id := 1
	game.current_cave_id = id
	game.selected_cave = id
	game.world["drone_lit_rooms"] = {id:true}
	game.explored_caves[id] = true
	var center: Vector2 = game.world.caves[id].position
	game.unit_position = center
	game.zoom_level = game._analysis_zoom_for_cave(id)
	await preview.prepare_stratum(game,id)
	preview.set_active(true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	print("BENCH size=",game.get_viewport_rect().size," zoom=",game.zoom_level)
	var modes := ["still","move","no_grain","move","no_ledges","move"]
	if "--formations" in OS.get_cmdline_user_args():
		modes = ["legacy","move","legacy","move","legacy","move"]
	for mode in modes:
		var formations: bool = mode != "legacy"
		if formations != preview.formations_enabled:
			preview.formations_enabled = formations
			await preview.prepare_stratum(game,id)
		var blocks: bool = mode != "no_ledges"
		if blocks != preview.ledges_enabled:
			preview.ledges_enabled = blocks
			await preview.prepare_stratum(game,id)
		preview.wall_detail_enabled = mode != "no_grain"
		preview._apply_materials()
		var times: Array[float] = []
		var sync_us := 0
		var last := 0
		for i in range(-10,36):
			if i == 0:
				preview.clip_us = 0
				preview.calls = 0
			var offset := Vector2.ZERO if mode == "still" else Vector2(4,2)*sin(i*0.17)
			game.unit_position = center+offset
			game._focus_world_position(game.unit_position,game.zoom_level)
			var start := Time.get_ticks_usec()
			preview.sync(game)
			if i >= 0: sync_us += Time.get_ticks_usec()-start
			game.queue_redraw()
			await process_frame
			var now := Time.get_ticks_usec()
			if i >= 0: times.append((now-last)/1000.0)
			last = now
			if i in [3,20,35] and mode in ["move","legacy"]:
				print("MASK ",i," ",hash(preview.prop_clip_texture.get_image().get_data()))
		times.sort()
		print("BENCH %s median=%.2f p95=%.2f clip_ms=%.2f sync_ms=%.2f calls=%d" % [mode,times[18],times[34],preview.clip_us/36000.0,sync_us/36000.0,preview.calls])
	game.queue_free()
	await process_frame
	quit()
