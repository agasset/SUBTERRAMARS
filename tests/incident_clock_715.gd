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
	var data:=g.LocalSaveStore.read_profile_file("res://tmp/b639/survival715_may/Godot/app_userdata/SUBTERRA- MARS/d7.sav")
	assert(not data.is_empty())
	g._restore_saved_game(data.game)
	for value in [108.25,60.0,39.5,0.06]:
		g.equipment_incident_seconds=value
		var state:=g._capture_saved_game()
		var out:=FileAccess.open("user://timer715.bin",FileAccess.WRITE)
		out.store_var(state)
		out.close()
		var input:=FileAccess.open("user://timer715.bin",FileAccess.READ)
		g._restore_saved_game(input.get_var(false))
		input.close()
		print("TIMER ",value," -> ",g.equipment_incident_seconds)
		assert(is_equal_approx(g.equipment_incident_seconds,value))
	var legacy:=g._capture_saved_game()
	legacy.erase("equipment_incident_seconds")
	g._restore_saved_game(legacy)
	assert(g.equipment_incident_seconds==720.0)
	print("CLOCK OK")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
