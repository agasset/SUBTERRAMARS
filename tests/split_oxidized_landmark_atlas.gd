extends SceneTree

const ROOT := "res://assets/sprites/environment_hd/oxidized/"

func _initialize() -> void:
	var image := Image.load_from_file(ROOT + "landmark_atlas_04_12.png")
	if image == null or image.is_empty():
		push_error("Could not load oxidized landmark atlas")
		quit(1)
		return
	var cell_width := image.get_width() / 3
	var cell_height := image.get_height() / 3
	for index in range(9):
		var x := (index % 3) * cell_width
		var y := (index / 3) * cell_height
		var cell := image.get_region(Rect2i(x, y, cell_width, cell_height))
		var target := ROOT + "landmark_%02d.png" % (index + 4)
		var result := cell.save_png(target)
		print(target, " ", result, " used=", cell.get_used_rect())
		if result != OK:
			push_error("Could not save sprite: " + target)
			quit(1)
			return
	quit()
