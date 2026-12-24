extends SceneTree

const Harness = preload("res://scripts/organism_preview.gd")
const Arrival = preload("res://scripts/biome_arrival.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game := Harness.PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
	game.campaign_biome_order = [1,10,7,4,13,16,19,20]
	for depth in [4,7,10,13,16,19,20,4]:
		var banner := Arrival.new()
		var layer := CanvasLayer.new()
		layer.layer = 101
		root.add_child(layer)
		layer.add_child(banner)
		var previous: int = 20 if depth == 4 and game.deepest_reached == 20 else depth-1
		banner.setup(game,depth,previous)
		banner.set_process(false)
		banner.elapsed = 3.2
		banner.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		assert(banner.cap-banner.old_cap == (0 if previous == 20 else (1 if depth >= 19 else 3)))
		# The first two blocks both start with one kit. The last three cap at five.
		var expected := {4:1,7:2,10:3,13:4,16:5,19:5,20:5}
		assert(banner.count == (5 if previous == 20 else expected[depth]))
		assert(banner.count-banner.old_count == (1 if depth in [7,10,13,16] else 0))
		assert(banner.module_art != null and not banner.supplies.has(null))
		if depth in [4,13,20]:
			root.get_texture().get_image().save_png("res://tmp/arrival_%d_%d.png" % [previous,depth])
		var skip := InputEventKey.new()
		skip.keycode = KEY_ESCAPE
		skip.pressed = true
		banner._input(skip)
		assert(banner.elapsed >= Arrival.DURATION-0.21)
		game.deepest_reached = depth
		layer.queue_free()
		await process_frame
	print("BIOME_ARRIVAL_OK")
	game.queue_free()
	await process_frame
	quit()
