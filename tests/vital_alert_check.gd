extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var game := preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
	game.game_audio.music_player.stop()
	game.game_audio.music_player.stream = null
	assert(await game._new_world(134027))
	game.surface_mode = false
	game.current_level = 1
	game.ui_root.hide()
	var alert := game.vital_alert
	game.oxygen_seconds = 1
	game.oxygen_cartridges = 2
	game.flashlight_on = true
	game.flashlight_charge = 1
	game.flashlight_spares = 1
	for value in [26,25,10,5]:
		game.suit_integrity = value
		alert.update_alert(game, 0.1)
		assert(alert.severity == [26,25,10,5].find(value))
		assert(alert.edge.visible == (value == 5))
		if value <= 25: assert(alert.details.text.contains(str(value)+"%"))
		alert.update_alert(game, 9.0)
		assert(alert.visible == (value <= 10))
	game.suit_integrity = 90
	alert.update_alert(game, 0.1)
	assert(not alert.visible)
	game.flashlight_on = false
	for value in [26,25,11,10,5,0]:
		game.helmet_integrity = value
		alert.update_alert(game, 0.1)
		assert(alert.visible == (value == 25 or value <= 10))
		assert(alert.edge.visible == (value <= 10))
		alert.update_alert(game, 9.0)
		assert(alert.visible == (value <= 10))
	game.equipment_faults["casc"] = true
	game.helmet_integrity = 11
	game.repair_kit_uses_spent = game._repair_kit_capacity() - 1
	alert.update_alert(game, 0.1)
	alert.update_alert(game, 9.0)
	assert(alert.visible and alert.edge.visible and alert.details.text.contains("11%"))
	assert(alert.details.text.contains(game.tr("Repara el casc amb la caixa d’eines")))
	if DisplayServer.get_name() != "headless":
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		var helmet_shot := root.get_texture().get_image()
		helmet_shot.resize(1200,roundi(1200.0*helmet_shot.get_height()/helmet_shot.get_width()))
		helmet_shot.save_png("res://tmp/helmet_alert419.png")
	game.repair_kit_uses_spent += 1
	alert.update_alert(game, 0.1)
	assert(alert.details.text.contains(game.tr("Torna a la base per reparar el casc")))
	game.equipment_faults.erase("casc")
	game.helmet_integrity = 100
	alert.update_alert(game, 0.1)
	assert(not alert.visible and not alert.edge.visible)
	game.flashlight_on = true
	game.health = 10
	game.oxygen_cartridges = 0
	game.flashlight_spares = 0
	game.suit_integrity = 5
	alert.update_alert(game, 0.1)
	assert(alert.details.text.count("\n") == 3)
	for i in 4: await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		shot.resize(1200,roundi(1200.0*shot.get_height()/shot.get_width()))
		shot.save_png("res://tmp/alert278.png")
	game.surface_mode = true
	alert.update_alert(game, 0.1)
	assert(not alert.visible and alert.severity == 0)
	print("VITAL_ALERT_OK")
	game.queue_free()
	for i in 4: await process_frame
	quit()
