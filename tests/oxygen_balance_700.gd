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
	for id in g.MissionIntro.IDS:
		g.astronaut_id=id
		for leak in [false,true]:
			g.suit_leak_active=leak
			for walking in [false,true]:
				g.moving=walking
				g.oxygen_cartridges=0
				g.oxygen_seconds=0.0
				assert(is_equal_approx(g._tick_oxygen_supply(0.5),0.5))
				g.oxygen_seconds=g._equipment_oxygen_rate()*0.2
				assert(is_equal_approx(g._tick_oxygen_supply(0.5),0.3))
				g.oxygen_cartridges=1
				assert(g._tick_oxygen_supply(0.5)==0 and g.oxygen_cartridges==0 and g.oxygen_seconds>0)
	g.suit_leak_active=false
	g.moving=false
	for id in g.MissionIntro.IDS:
		g.astronaut_id=id
		g.health=100
		g.oxygen_cartridges=0
		g.oxygen_seconds=0.0
		g._process_gameplay(0.06)
		assert(is_equal_approx(g.health,99.52))
	print("OXYGEN OK 78")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
