extends SceneTree

const Harness = preload("res://scripts/organism_preview.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game := Harness.PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game._p81_preview = preload("res://scripts/campaign_3d_preview.gd").new()
	game.add_child(game._p81_preview)
	game.game_audio.set_enabled(false)
	assert(await game._new_world(134027))
	await game._descend_to_level_one()
	var defence := game.defence_system
	var count := defence.predator_counts(game)
	assert(count.x >= 2 and count.x == count.y)
	assert(game.action_notice_panel.visible and game.action_notice_label.text == "%d depredadors detectats" % count.x)
	assert(game.proximity_radar.visible)
	await _capture(game, "entry")
	var enemies: Array = game.world.predators_v1.values()
	for i in range(1, enemies.size()): enemies[i].hp = 0.0
	assert(defence.predator_counts(game) == Vector2i(1,count.y))
	defence.announce_predators(game)
	assert(game.action_notice_label.text == "1 depredador detectat")
	enemies[0].hp = 0.0
	assert(defence.predator_counts(game) == Vector2i(0,count.y))
	game.teleport_portals_installed.assign({1:true})
	await game._perform_fast_travel(0,6,2)
	assert(game.surface_mode)
	await game._perform_fast_travel(1,6,2)
	assert(game.current_level == 1 and game.action_notice_label.text == "Cap depredador viu")
	assert(defence.predator_counts(game) == Vector2i(0,count.y))
	await _capture(game, "clear")
	print("PREDATOR_COUNTER_OK ",count)
	game.queue_free()
	for i in 4: await process_frame
	quit()

func _capture(game, id: String) -> void:
	game._p81_preview.set_active(true)
	game._p81_preview.sync(game)
	game.queue_redraw()
	game.proximity_radar.queue_redraw()
	for i in 3: await process_frame
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://tmp/predators_"+id+".png") == OK)
