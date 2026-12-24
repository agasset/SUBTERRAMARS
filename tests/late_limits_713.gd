extends SceneTree

const Harness = preload("res://scripts/organism_preview.gd")

func _initialize():
	run.call_deferred()

func run():
	var g:=Harness.PreviewGame.new()
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	g.hide()
	g._p81_preview=preload("res://scripts/campaign_3d_preview.gd").new()
	g.add_child(g._p81_preview)
	g._p81_enabled=false
	assert(await g._new_world(134027))
	await g._descend_to_level_one()
	var defence:=g.defence_system
	seed(712)
	for d in range(1,21):
		g.current_level=d
		var conf:=defence.stats(d)
		var ordinary:=defence.strike_damage(conf.damage,1.0)
		var heavy:=defence.strike_damage(conf.damage,1.45)
		assert(is_equal_approx(ordinary,10+1.65*d) and heavy>ordinary and 2*heavy<100)
		if d<=12:
			assert(is_equal_approx(heavy,ordinary*1.45))
			assert(is_equal_approx(conf.windup,0.74-0.012*d))
		else:assert(conf.windup>=0.625)
		g.health=100
		g.defence_state.shield=0
		defence.damage(g,heavy)
		defence.damage(g,heavy)
		assert(is_equal_approx(g.health,100-2*heavy))
		g.health=100
		g.helmet_integrity=35
		g.bio_scanner_integrity=35
		g.oxygen_tank_integrity=35
		g.mining_tool_integrity=35
		g.suit_integrity=43
		g.suit_leak_active=false
		g.equipment_faults.clear()
		g.equipment_incident_seconds=0
		g._tick_equipment_incidents(0.06)
		assert(g.suit_leak_active and g.suit_integrity==(34.0 if d>=13 else 12.0))
		if d>=13:assert(g._vital_forecast().suit>=60)
	print("BALANCE OK 20")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
