extends SceneTree

const Harness = preload("res://scripts/organism_preview.gd")
const Preview = preload("res://scripts/campaign_3d_preview.gd")
var frames := 0
var last := 0
var gap := 0
var phase := ""
var sampled := false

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
	assert(await game._new_world(134027))
	game.ui_root.hide()
	game._isolated_campaign_preview = false
	game._p81_enabled = true
	game.surface_mode = true
	game.current_level = 0
	game.current_cave_id = game.world.entry
	for i in 6: await process_frame
	last = Time.get_ticks_msec()
	var tick := _sample.bind(game)
	process_frame.connect(tick)
	RenderingServer.frame_pre_draw.connect(_mark.bind("pre"))
	RenderingServer.frame_post_draw.connect(_mark.bind("post"))
	await game._play_shaft_transition(1,-1,false)
	process_frame.disconnect(tick)
	print("SHAFT_DONE frames=",frames," max_gap_ms=",gap," cache=",preview.cache_status)
	assert(frames > 10 and preview.has_prepared_stratum(game))
	game.helmet_light_zone_lit = true
	game.flashlight_on = false
	game.flashlight_charge = 45.0
	game._toggle_flashlight()
	game._update_automatic_helmet_light(game.unit_position)
	assert(game.flashlight_on)
	preview.sync(game)
	assert(preview.free_headlamp_strength == 1.0)
	game._toggle_flashlight()
	assert(not game.flashlight_on)
	print("MANUAL_LIGHT_OK")
	if "--deeper" in OS.get_cmdline_user_args():
		frames = 0
		gap = 0
		last = Time.get_ticks_msec()
		process_frame.connect(tick)
		await game._play_shaft_transition(2,-1,false)
		process_frame.disconnect(tick)
		assert(game.current_level == 2 and preview.has_prepared_stratum(game))
		print("SECOND_SHAFT_DONE frames=",frames," max_gap_ms=",gap," cache=",preview.cache_status)
	game.queue_free()
	await process_frame
	quit()

var last_mark := 0
func _mark(label: String) -> void:
	var now := Time.get_ticks_msec()
	if last_mark != 0 and now-last_mark > 85: print("WAIT ",label," ",now-last_mark)
	last_mark = now

func _sample(game) -> void:
	_mark("tick")
	var now := Time.get_ticks_msec()
	gap = maxi(gap,now-last)
	if now-last > 90:
		print("GAP ",now-last," frame=",frames," ",game._oxide57_shaft_load_text)
	last = now
	frames += 1
	phase = game._oxide57_shaft_load_text
	if not sampled and frames >= 12 and "--capture" in OS.get_cmdline_user_args():
		sampled = true
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://shaft.png")
