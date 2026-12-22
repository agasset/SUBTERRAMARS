extends SceneTree

const Preview = preload("res://scripts/organism_preview.gd")
class DroneGame extends Preview.PreviewGame:
	var save_ok := true
	func _save_active_profile() -> bool:
		return save_ok
	func _supply_drone_base_distance() -> float:
		return 120.0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game := DroneGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
	game.game_audio.music_player.stop()
	game.game_audio.music_player.stream = null
	assert(await game._new_world(134027))
	game.current_level = 1
	game.surface_mode = false
	game.current_cave_id = game.world.entry
	game.unit_position = game.world.caves[game.world.entry].position
	game.materials_in_pack = 6
	game.quartz_in_pack = 2
	game.magnetite_in_pack = 3
	game.run_storage_research_delta = 4
	game.supply_tiers["supply_drone"] = 0
	var send := game.DroneOrder.DEPOSIT
	assert(not game._drone_manifest_blocker({0:1},send).is_empty())
	game.supply_tiers["supply_drone"] = 3
	assert(not game._drone_manifest_blocker({0:5},send).is_empty())
	game.profile_storage = Vector4i(game._storage_capacity()-1,0,0,0)
	assert(not game._drone_manifest_blocker({0:1,1:1},send).is_empty())
	game.profile_storage = Vector4i.ZERO
	game._open_supply_drone_orders()
	for i in 4: await process_frame
	var dialog := game.get_child(-1) as AcceptDialog
	assert(dialog != null)
	var tabs := dialog.find_children("*","TabBar",true,false)[0] as TabBar
	tabs.current_tab = 1
	var picks := dialog.find_children("*","SpinBox",true,false)
	for i in 4: picks[picks.size()-4+i].value = 1
	for i in 4: await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		image.resize(1200,roundi(image.get_height()*1200.0/image.get_width()),Image.INTERPOLATE_LANCZOS)
		image.save_png("res://tmp/drone272.png")
	var button := dialog.find_children("*","Button",true,false).filter(func(b): return b.text=="ENVIA AL MAGATZEM")[0] as Button
	assert(not button.disabled)
	var load_before := game._backpack_load()
	button.pressed.emit()
	assert(game._supply_drone_pending and game._backpack_load()==load_before)
	game._supply_drone_visual.timer.timeout.emit()
	assert(game.profile_storage==Vector4i.ONE and game._backpack_load()==load_before-4)
	game._dispatch_supply_drone_manifest({0:1,1:1,2:1,3:1},game.DroneOrder.COLLECT)
	game._supply_drone_visual.timer.timeout.emit()
	assert(game.profile_storage==Vector4i.ZERO and game._backpack_load()==load_before)
	game._dispatch_supply_drone_manifest({0:1,1:2},send)
	game.quartz_in_pack = 0
	game._supply_drone_visual.timer.timeout.emit()
	assert(game.profile_storage==Vector4i.ZERO and game.materials_in_pack==6)
	game._dispatch_supply_drone_manifest({0:1},send)
	game.save_ok = false
	game._supply_drone_visual.timer.timeout.emit()
	assert(game.profile_storage==Vector4i.ZERO and game.materials_in_pack==6)
	game.save_ok = true
	game.supply_tiers["supply_drone"] = 2
	game.supply_tiers["repair_kit"] = 2
	game.repair_kit_uses_spent = 3
	game.materials_in_pack = 9
	game._open_supply_drone_orders()
	await process_frame
	dialog = game.get_child(-1) as AcceptDialog
	tabs = dialog.find_children("*","TabBar",true,false)[0]
	tabs.current_tab = 1
	picks = dialog.find_children("*","SpinBox",true,false)
	picks[game.SUPPLY_DRONE_ORDERS.keys().find("repair_kit")].value = 3
	picks[game.SUPPLY_DRONE_ORDERS.size()].value = 3
	var both := dialog.find_child("CombinedTrip",true,false) as Button
	assert(not both.disabled)
	for i in 4: await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/drone394.png")
	both.pressed.emit()
	assert(game._supply_drone_pending and game._supply_drone_cargo == 3)
	game.materials_in_pack = 8
	game._supply_drone_visual.timer.timeout.emit()
	assert(game.profile_storage.x == 0 and game._repair_kit_uses_left() == 0 and game.materials_in_pack == 8)
	game.materials_in_pack = 9
	for ok in [false,true]:
		game.save_ok = ok
		game._dispatch_supply_drone_manifest({0:3},send,{"repair_kit":3})
		game._supply_drone_visual.timer.timeout.emit()
		assert(game.profile_storage.x == (3 if ok else 0))
		assert(game._repair_kit_uses_left() == (3 if ok else 0))
		assert(game.materials_in_pack == (0 if ok else 9))
	game.materials_in_pack = 4
	game.repair_kit_uses_spent = 2
	assert(not game._drone_manifest_blocker({0:2},game.DroneOrder.COLLECT,{"repair_kit":2}).is_empty())
	game._dispatch_supply_drone_manifest({0:1},game.DroneOrder.COLLECT,{"repair_kit":2})
	game._supply_drone_visual.timer.timeout.emit()
	assert(game.profile_storage.x == 2 and game.materials_in_pack == 1 and game._repair_kit_uses_left() == 3)
	game.materials_in_pack = 6
	game.defence_state.weapon_batteries = 3
	var spares := game.flashlight_spares
	game.moving = true
	game._open_supply_purchase("weapon")
	game.moving = false
	await process_frame
	dialog = game.get_child(-1) as AcceptDialog
	assert(dialog != null and dialog.visible)
	picks = dialog.find_children("*","SpinBox",true,false)
	var pulse := picks[game.SUPPLY_DRONE_ORDERS.keys().find("weapon")] as SpinBox
	assert(pulse.value == 1 and pulse.max_value == 2)
	dialog.hide()
	for ok in [false,true]:
		game.save_ok = ok
		game._dispatch_supply_drone_manifest({0:1},send,{"weapon":2})
		game._supply_drone_visual.timer.timeout.emit()
		assert(game.defence_state.weapon_batteries == (5 if ok else 3))
		assert(game.materials_in_pack == (3 if ok else 6))
		assert(game.flashlight_spares == spares)
	assert(not game._drone_manifest_blocker({"weapon":1},game.DroneOrder.SUPPLIES).is_empty())
	print("DRONE_STORAGE_OK")
	game.queue_free()
	for i in 4: await process_frame
	quit()
