extends SceneTree

class PreviewGame extends "res://scripts/organism_preview.gd".PreviewGame:
	pass

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game = PreviewGame.new()
	root.add_child(game)
	game.set_process(false)
	game._new_world(17321)
	assert(int(game.run_statistics.games) == 1)
	game._end_expedition("test death")
	assert(int(game.run_statistics.deaths) == 1)
	game._restart_after_death()
	assert(int(game.run_statistics.games) == 2)
	assert(int(game.run_statistics.deaths) == 1)
	assert(game.expedition_record.outcome == "En curs")
	var captured: Dictionary = game._capture_saved_game()
	assert(captured.run_statistics.games == 2 and captured.run_statistics.deaths == 1)
	game.queue_free()
	await process_frame
	quit()
