extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
func _initialize():
	run.call_deferred()
func run():
	var g:=Harness.PreviewGame.new()
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.hide()
	g._p81_enabled=false
	g.game_audio.set_enabled(false)
	assert(await g._new_world(271828))
	await g._arrive_at_level_one()
	# Unit checks only. The campaign runner earns its own resources.
	g.backpack_integrity=0
	g._collect_flora_sample()
	assert(g.status_label.text=="MOTXILLA AVARIADA")
	assert(g._backpack_free_space()==0)
	g.materials_in_pack=2
	g.backpack_repair_button.pressed.emit()
	assert(g.materials_in_pack==0 and g.backpack_integrity==100)
	g.materials_in_pack=g._backpack_capacity()
	g._collect_flora_sample()
	assert(g.status_label.text=="MOTXILLA SENSE ESPAI")
	print("PACK OK")
	g.status_label.text=g.EXIT_FOG_NOTICE
	g._process_gameplay(0.5)
	assert(g.status_label.text!=g.EXIT_FOG_NOTICE)
	print("EXIT ",g.status_label.text)
	g._show_missing_ladder()
	assert(g.status_label.tooltip_text.contains("dron") and g.status_label.tooltip_text.contains("%d de ferro"%g._drone_manifest_cost({"ladder":1})))
	print("LADDER ",g.status_label.tooltip_text)
	g._process_gameplay(0.5)
	assert(g.status_label.text=="DESCENS BLOQUEJAT")
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	g.queue_free()
	await process_frame
	await process_frame
	print("NOTICE_OK")
	quit()
