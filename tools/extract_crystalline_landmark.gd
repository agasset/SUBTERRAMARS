extends SceneTree
func _initialize() -> void:
	var atlas := Image.new()
	if atlas.load(ProjectSettings.globalize_path("res://assets/sprites/singularitats_biomes.png")) != OK:
		push_error("Could not load biome landmark atlas")
		quit(1)
		return
	var cell_width := atlas.get_width() / 4
	var cell_height := atlas.get_height() / 2
	var crystalline_cell := Rect2i(cell_width, 0, cell_width, cell_height)
	var image := atlas.get_region(crystalline_cell)
	var path := ProjectSettings.globalize_path("res://assets/sprites/crystalline_mirror_v2/landmark_crystalline.png")
	var result := image.save_png(path)
	if result != OK:
		push_error("Could not write crystalline landmark crop")
	quit(0 if result == OK else 1)
