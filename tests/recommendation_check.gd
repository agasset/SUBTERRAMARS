extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _shot(id: String) -> void:
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	if DisplayServer.get_name() != "headless":
		root.get_texture().get_image().save_png("res://tmp/upgrade_"+id+".png")

func _run() -> void:
	var game := preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game._install_pause_system()
	game.game_audio.set_enabled(false)
	assert(await game._new_world(134027))
	game._enter_surface_base()
	for i in 5: await process_frame
	game.profile_storage = Vector4i(20,5,5,20)
	game.helmet_integrity = 5.0
	game._open_inventory_tab(4)
	var research := game.inventory_tabs.get_child(4).find_child("RecommendUpgrade",true,false) as Button
	var workshop := game.inventory_tabs.get_child(3).find_child("RecommendUpgrade",true,false) as Button
	var initial := game._inventory_resource_totals()
	research.pressed.emit()
	await _shot("research")
	assert(game.pending_recommendation.id == "helmet_light")
	var dialog := game.recommendation_dialog
	dialog.get_cancel_button().pressed.emit()
	assert(game._inventory_resource_totals() == initial)
	research.pressed.emit()
	dialog.get_ok_button().pressed.emit()
	assert(game._technology_unlocked("helmet_light",2))
	assert(game._inventory_resource_totals().iron == initial.iron-1)
	assert(game._inventory_resource_totals().points == initial.points-2)
	game._undo_research_action()
	assert(game._inventory_resource_totals() == initial)
	game._invest_permanent_technology("helmet_light",1)
	research.pressed.emit()
	assert(game.pending_recommendation.cost.points == 1)
	dialog.get_ok_button().pressed.emit()
	game.inventory_tabs.current_tab = 3
	await _shot("workshop")
	workshop.pressed.emit()
	await _shot("offer")
	assert(game.pending_recommendation.id == "helmet_light")
	var before := game._inventory_resource_totals()
	dialog.get_ok_button().pressed.emit()
	assert(game._supply_tier("helmet_light")==1 and game.helmet_integrity==100)
	assert(game._inventory_resource_totals().iron == before.iron-2)
	game._undo_workshop_action()
	assert(game._inventory_resource_totals() == before and game.helmet_integrity==5)
	workshop.pressed.emit()
	game.profile_storage.x = 0
	game.materials_in_pack = 0
	dialog.get_ok_button().pressed.emit()
	assert(game._supply_tier("helmet_light")==0)
	workshop.pressed.emit()
	assert(game.pending_recommendation.is_empty())
	dialog.hide()
	game.profile_storage.x = 20
	game.defence_state.weapon_integrity = 0.0
	game.inventory_tabs.current_tab = 4
	research.pressed.emit()
	assert(game.pending_recommendation.id == "weapon")
	dialog.get_ok_button().pressed.emit()
	game.inventory_tabs.current_tab = 3
	workshop.pressed.emit()
	assert(game.pending_recommendation.id == "weapon" and game.pending_recommendation.cost.iron == 4)
	dialog.get_ok_button().pressed.emit()
	assert(game.defence_state.weapon_tier == 1 and game.defence_state.weapon_integrity == 100)
	game._undo_workshop_action()
	assert(game.defence_state.weapon_tier == 0 and game.defence_state.weapon_integrity == 0)
	game.surface_mode = false
	game.current_level = 1
	game.unit_position = game.world.caves[game.world.entry].position
	assert(game._recommendation(false).is_empty())
	game.materials_in_pack = 4
	assert(game._recommendation(false).id == "weapon")
	game.unit_position = Vector2(-1,-1)
	assert(game._recommendation(false).is_empty() and game._recommendation(true).is_empty())
	game.inventory_window.hide()
	print("RECOMMENDATIONS OK")
	game.queue_free()
	for i in 5: await process_frame
	quit()
