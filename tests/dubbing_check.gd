extends SceneTree

const Film := preload("res://scripts/mission_ending.gd")
const Dub := preload("res://scripts/dubbing.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var lines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tmp/guio.json"))
	assert(lines.size()==238)
	var dub := Dub.new()
	for line in lines:
		var path := dub.track_path(line)
		assert(not path.is_empty(),line)
		var wav := load(path) as AudioStreamWAV
		assert(wav!=null and wav.get_length()>0.25 and wav.get_length()<=lines[line].seconds+0.05,line)
	var test_key := "test/%d"%Time.get_ticks_usec()
	var custom := "user://doblatge/ca/actors/"+test_key+".wav"
	DirAccess.make_dir_recursive_absolute(custom.get_base_dir())
	var take := AudioStreamWAV.new()
	take.data = PackedByteArray([0,1,2,3])
	assert(take.save_to_wav(custom)==OK)
	assert(dub.track_path(test_key)==custom)
	DirAccess.remove_absolute(custom)
	assert(dub.track_path(test_key).is_empty())
	var film := Film.new()
	film.theme = Film.UI.build_menus()
	film.bound_id = "CREW_02"
	root.add_child(film)
	film.elapsed = 91.0
	var moved := false
	for tick in 100:
		await create_timer(0.02).timeout
		if film.mouth_pose.x>0.1: moved = true
	assert(film.dub.current=="elena/despertar/10" and film.dub.active())
	print("DUBBING 238 OK, mouth movement ",moved)
	assert(moved)
	var advance := InputEventKey.new()
	advance.pressed = true
	advance.keycode = KEY_SPACE
	film._input(advance)
	assert(not film.dub.active())
	film._process(0.7)
	film._process(0.01)
	assert(film.dub.current=="emissari/despertar/11" and film.dub.active())
	film._finish()
	assert(not film.dub.active())
	film.queue_free()
	await create_timer(0.35).timeout
	print("DUBBING SKIP OK")
	quit()
