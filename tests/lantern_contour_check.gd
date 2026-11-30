extends SceneTree

func _initialize() -> void:
	var game := preload("res://scripts/main.gd").new()
	var contour := PackedVector2Array()
	for i in range(512):
		var angle := TAU * float(i) / 512.0
		contour.append(Vector2(cos(angle) * 100.0, sin(angle) * 80.0))
	var started := Time.get_ticks_msec()
	var corners: PackedVector2Array = game._room_lantern_corners(contour)
	assert(corners.size() == 4)
	assert(game._room_lantern_corners(contour) == corners)
	for i in range(corners.size()):
		assert(contour.has(corners[i]))
		for j in range(i):
			assert(corners[i].distance_to(corners[j]) > 80.0)
	print("LANTERN_CONTOUR_OK vertices=512 elapsed_ms=", Time.get_ticks_msec() - started)
	game.free()
	quit()
