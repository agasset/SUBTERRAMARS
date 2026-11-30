extends SceneTree

const ROOT := "res://assets/sprites/environment_hd/oxidized/"
const SETS := ["crack", "gem", "pit", "ravine", "rock", "spike", "vein"]

func _initialize() -> void:
	for set_name in SETS:
		var image := Image.load_from_file(ROOT + set_name + "_atlas_02_10.png")
		if image == null or image.is_empty():
			push_error("Could not load atlas: " + set_name)
			quit(1)
			return
		var cell_width := image.get_width() / 3
		var cell_height := image.get_height() / 3
		print("ATLAS ", set_name, " ", image.get_size())
		for index in range(9):
			var x := (index % 3) * cell_width
			var y := (index / 3) * cell_height
			var cell := image.get_region(Rect2i(x, y, cell_width, cell_height))
			var target := ROOT + "%s_%02d.png" % [set_name, index + 2]
			var result := cell.save_png(target)
			print(target, " ", result, " used=", cell.get_used_rect())
			if result != OK:
				push_error("Could not save sprite: " + target)
				quit(1)
				return
	quit()
