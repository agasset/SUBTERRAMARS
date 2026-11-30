extends Node2D
## Screen-space emissive highlights; source images remain unchanged.
func _ready() -> void:
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://shaders/mineral_radiance.gdshader")
	material = ink
func _process(_delta: float) -> void:
	queue_redraw()
func _draw() -> void:
	var game = get_parent()
	if game.world.is_empty() or game.surface_mode or not game.analysis_mode: return
	for cave_id in game.material_sites:
		if not game._material_is_visible(cave_id): continue
		if game._access_overlaps_object(game.material_sites[cave_id],cave_id,22.0): continue
		var cave: Dictionary = game.world.caves[cave_id]
		if game._behind_front_room_wall(game.material_sites[cave_id],cave): continue
		var texture: Texture2D = game._mineral_texture_for_cave(cave_id)
		if texture != null: draw_texture_rect(texture,game._mineral_sprite_rect(cave_id),false)
