extends SceneTree

const Store := preload("res://scripts/local_save_store.gd")

func _initialize() -> void:
	# Run with APPDATA pointing at the project's tmp/doorprofile directory.
	if not OS.get_user_data_dir().replace("\\","/").contains("/tmp/doorprofile/"):
		push_error("Use an isolated doorprofile data directory")
		quit(1)
		return
	var previous := Store.active_slot()
	var id := Store.profile_id("autosave-test-%d" % Time.get_ticks_usec())
	var game := {"astronaut_id":"test","level":{"mask":PackedByteArray([0,1])}}
	assert(Store.autosave(id,"test",game))
	game.level.mask[0] = 1
	assert(Store.read_profile(id).game.level.mask[0] == 0)
	assert(Store.autosave(id,"test",game))
	game.level.mask[1] = 0
	assert(Store.save_verified(id,"test",game))
	assert(Store.read_profile(id).game.level.mask == PackedByteArray([1,0]))
	assert(Store.read_profile_file(Store.DIRECTORY.path_join(id+".bak")).game.level.mask == PackedByteArray([1,1]))
	assert(Store.autosave(id,"test",game))
	assert(Store.delete_profile(id) == OK)
	assert(Store.read_profile(id).is_empty())
	Store.remember_active_slot(previous)
	print("AUTOSAVE_ORDER_OK")
	quit()
