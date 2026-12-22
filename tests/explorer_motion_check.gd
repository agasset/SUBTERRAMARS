extends SceneTree

var game

func _initialize() -> void: _run.call_deferred()

func _shot(id: String) -> void:
	for i in range(4): await process_frame
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.resize(1200,roundi(image.get_height()*1200.0/image.get_width()),Image.INTERPOLATE_LANCZOS)
	image.save_png("res://tmp/scene271_"+id+".png")

func _run() -> void:
	game = preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game._install_pause_system()
	game.game_audio.set_enabled(false)
	assert(await game._new_world(134027))
	game.current_level = 1
	game.dev_mode = true
	var preview := preload("res://scripts/campaign_3d_preview.gd").new()
	game._p81_preview = preview
	game.add_child(preview)
	preview.show_legend = false
	game.surface_mode = false
	game.analysis_mode = true
	game.revealed_mask.fill(1)
	game.current_cave_id = 3
	game.selected_cave = 3
	game.world["drone_lit_rooms"] = {3:true}
	game.explored_caves[3] = true
	game.unit_position = game.world.caves[3].position
	game.zoom_level = game._analysis_zoom_for_cave(3)
	game._focus_world_position(game.unit_position,game.zoom_level)
	await preview.prepare_stratum(game,3)
	preview.set_active(true)
	preview.sync(game)
	game._update_view_mode_ui()
	game._layout_panels()
	for i in 4: await process_frame
	var gait = game.gait
	var cycle := preload("res://scripts/explorer_motion.gd").new()
	cycle.weight = 1.0
	for speed in [0.0,1.0]:
		cycle.sprint = speed
		for i in 48:
			cycle.phase = TAU*i/48.0
			for facing in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
				var a := cycle.boot_support(facing.y < 0,true,facing)
				var b := cycle.boot_support(facing.y < 0,false,facing)
				assert(a.is_finite() and b.is_finite())
				assert(is_zero_approx(minf(a.z,b.z)))
				if i == 0 or i == 24:
					var planted := a if i == 0 else b
					var expected := Vector2(planted.x+3,planted.y+22)-cycle.ORIGIN
					if facing.x < 0: expected.x *= -1
					assert(cycle.landing_offset(i == 0,facing).is_equal_approx(expected*cycle.UNIT))
				if i == 12 or i == 36:
					assert(is_equal_approx(maxf(a.z,b.z),lerpf(17.0,26.0,speed)))
	print("BOOT_SUPPORT_OK")
	for rate in [30,60,144]:
		gait.phase=0.0
		for i in rate:
			gait.advance(15.0/rate)
			gait.tick(1.0/rate,false)
		assert(is_equal_approx(gait.phase,PI*0.5))
		assert(gait.weight==1)
		gait.tick(0.20,false)
		assert(gait.weight==0)
	assert(gait.kick(0.115)>0.99 and gait.kick(0.3)==0)
	var enemy := {"position":game.unit_position+Vector2(35,-14),"hp":100.0,"max_hp":100.0,"armor":2,"cave_id":3,"facing":Vector2.LEFT}
	var energy: float = game.defence_state.energy
	assert(game.defence_system.fire(game,enemy))
	assert(enemy.armor==1 and game.defence_state.energy<energy)
	assert(not game.defence_system.fire(game,enemy))
	assert(game.defence_system.shot_armored)
	game.zoom_level=7
	game._focus_world_position(game.unit_position,game.zoom_level)
	for age in [0.13,0.19]:
		game.defence_system.shot_left=game.defence_system.SHOT_ANIMATION_SECONDS-age
		preview.sync(game)
		game.queue_redraw()
		await _shot("pulse%d"%roundi(age*100))
		if DisplayServer.get_name()!="headless": assert(gait.muzzle.is_finite() and gait.muzzle!=Vector2.ZERO)
	print("EXPLORER_MOTION_OK")
	game.queue_free()
	for i in 4: await process_frame
	quit()
