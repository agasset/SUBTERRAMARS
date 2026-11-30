extends SceneTree
const Lights = preload("res://scripts/gallery_light_installation.gd")
func _initialize() -> void:
	call_deferred("check")
func check() -> void:
	var line := PackedVector2Array([Vector2.ZERO,Vector2(400,0)])
	var lamps := Lights.sites(line)
	assert(lamps.size()==3 and lamps==Lights.sites(line))
	assert(Lights.sites(PackedVector2Array([Vector2.ZERO,Vector2(10,0)])).is_empty())
	var first := Lights.first_stop(Vector2(0,0),Vector2(400,0),lamps,{})
	assert(first.index==0 and Vector2(first.stop).is_equal_approx(first.position))
	var reverse := Lights.first_stop(Vector2(400,0),Vector2.ZERO,lamps,{})
	assert(reverse.index==2)
	assert(Lights.first_stop(Vector2(0,20),Vector2(400,20),lamps,{}).is_empty())
	assert(Lights.first_stop(Vector2.ZERO,Vector2(400,0),lamps,{0:true,1:true,2:true}).is_empty())
	change_scene_to_file("res://scenes/test_five_procedural_rooms.tscn")
	for i in range(30): await process_frame
	var scene = current_scene
	scene.set_process(false)
	var corridor := {}
	var site := {}
	for candidate in scene.world.corridors:
		var sites: Array = scene._gallery_light_sites(candidate)
		if not sites.is_empty():
			corridor=candidate
			site=sites[0]
			break
	assert(not site.is_empty())
	scene.completed_gallery_traces.erase(corridor.id)
	scene.gallery_lights_installed.clear()
	var from: Vector2 = site.position-site.direction*8.0
	var to: Vector2 = site.position+site.direction*8.0
	scene.unit_position=from
	scene.move_path.assign([to])
	scene.moving=true
	var reveal_before: PackedByteArray = scene.revealed_mask.duplicate()
	scene._procedural_test_advance_player(1.0)
	assert(not scene._gallery_light_job.is_empty())
	var stopped: Vector2 = scene.unit_position
	assert(stopped.distance_to(site.position)<=6.0)
	scene._procedural_test_advance_player(0.3)
	assert(scene.unit_position==stopped and not scene._gallery_lamp_installed(corridor,site.index))
	assert(scene._gallery_light_panel.visible and scene._gallery_light_bar.value>0)
	scene._procedural_test_advance_player(0.4)
	assert(scene._gallery_lamp_installed(corridor,site.index))
	assert(scene.unit_position==stopped and scene._gallery_light_job.is_empty())
	assert(not scene._gallery_has_lamps(corridor),"Partial installation must not reveal the entire route")
	assert(scene.revealed_mask==reveal_before)
	assert(scene._gallery_light_stop(from,to).is_empty())
	assert(scene._gallery_light_stop(to,from).is_empty())
	scene._procedural_test_advance_player(1.0)
	assert(scene.unit_position.is_equal_approx(to))
	var snapshot: Dictionary = bytes_to_var(var_to_bytes(scene._level_snapshot()))
	assert(snapshot.gallery_lights_installed==scene.gallery_lights_installed)
	assert(scene._valid_saved_level(snapshot))
	snapshot.erase("gallery_lights_installed")
	assert(scene._valid_saved_level(snapshot),"Old saves must remain valid")
	scene.completed_gallery_traces[corridor.id]=true
	scene.gallery_lights_installed.clear()
	assert(scene._gallery_light_stop(from,to).is_empty())
	assert(scene._gallery_lamp_installed(corridor,site.index))
	print("GALLERY_INSTALL_OK: deterministic sites, first/reverse traversal, timed stop/resume, idempotence, partial save, old saves, no reveal")
	quit()
