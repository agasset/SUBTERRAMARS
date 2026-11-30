extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene = load("res://scenes/test_five_procedural_rooms.tscn").instantiate()
	scene._isolated_campaign_preview = true
	scene.seed_value = 134050
	root.add_child(scene)
	while scene._procedural_test_room_order.is_empty() or scene._generation_busy:
		await process_frame
	scene.set_process(false)
	scene._set_test_visual_biome(1)
	var sala_02_id: int = int(scene._procedural_test_room_order[1])
	var b25_visible_in_sala_02 := false
	for exit_info in scene._visible_exits_for_cave(sala_02_id):
		if int(exit_info.get("corridor_id", -1)) == 24:
			b25_visible_in_sala_02 = true
	assert(b25_visible_in_sala_02, "B25 must be submitted to the Sala 02 mouth renderer")
	assert(scene._procedural_test_gallery_visible(24), "B25's partial gallery must be drawn in the test")
	assert(scene._v220_test_mouth_sprite_name(sala_02_id, 18) == "natural_open_09", "Keep B19's selected artwork in Sala 02")
	assert(scene._v220_test_mouth_sprite_name(sala_02_id, 24) == "natural_open_10", "Use the straighter artwork for B25 in Sala 02")
	var floor_midpoint := Vector2(120.0, 300.0)
	var lowered_anchor: Vector2 = scene._v220_mouth_art_anchor(floor_midpoint, 200.0)
	assert(is_equal_approx(lowered_anchor.x, floor_midpoint.x) and is_equal_approx(lowered_anchor.y, floor_midpoint.y + 40.0), "B19 art and interior glow must be lowered toward the walkable floor")
	for angle in [0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI, PI * 1.25, PI * 1.5, PI * 1.75]:
		var inside_arrow := Vector2.from_angle(angle)
		var mouth_rotation: float = scene._v220_mouth_rotation_from_inside_arrow(inside_arrow)
		assert(Vector2.DOWN.rotated(mouth_rotation).dot(inside_arrow) > 0.999, "The mouth opening must follow the green inward arrow")
		assert(scene.MOUTH_SPRITE_AXES.size() == 18, "Include all authored mouth axes")
		for sprite_name in scene.MOUTH_SPRITE_AXES:
			var points: Array = scene.MOUTH_SPRITE_AXES[sprite_name]
			var painted_axis: Vector2 = points[1] - points[0]
			var rotation: float = scene._v220_mouth_rotation_for_sprite(inside_arrow, sprite_name)
			assert(painted_axis.normalized().rotated(rotation).dot(inside_arrow) > 0.999, "The authored mouth axis must face into the room")
	for sprite_name in scene.MOUTH_SPRITE_AXES:
		var path: String = "res://assets/sprites/gallery_entrances/oxidized/variants/%s.png" % sprite_name
		assert(preload("res://scripts/approved_environment_art.gd").TEXTURES.has(path), "Entrance sprites must be preloaded")
		var texture = load(path)
		assert(texture != null and texture.get_size().x >= 256, "Entrance artwork must load at usable resolution")
	for angle_degrees in [1.0, 20.0, 90.0, 160.0, -40.0, -90.0, -140.0]:
		var direction := Vector2.from_angle(deg_to_rad(angle_degrees))
		var variant: Dictionary = scene._v220_mouth_variant(direction)
		assert(variant.sprite.begins_with("natural_back_" if angle_degrees < 0.0 else "natural_open_"))
		var rotation: float = scene._v220_mouth_rotation_for_sprite(direction, variant.sprite, variant.mirrored)
		assert(absf(rotation) <= deg_to_rad(35.0), "Choose the facing PNG that avoids a large rotation")
	print("GALLERY_MOUTH_DIRECTION_OK 18 authored sprites, open and back variants")
	assert(scene.Generator._mask_is_connected(scene.world.walkable_mask), "Entrance visuals must preserve walkability")
	var world_before: int = hash([scene.world, scene.unit_position, scene.revealed_mask])
	scene._show_mouth_art_directions = true
	for frame in range(40):
		scene.queue_redraw()
		await process_frame
	var expected_mouths: int = scene.completed_gallery_traces.size() * 2 + scene._procedural_test_gallery_stubs.size()
	assert(scene._mouth_art_directions.size() == expected_mouths, "Expected %d mouths, drew %d: %s" % [
		expected_mouths, scene._mouth_art_directions.size(),
		scene._mouth_art_directions.map(func(marker): return Vector2i(marker.room_id, marker.mouth_id)),
	])
	var opening_floor: Vector2 = scene._v220_wall_opening_floor(sala_02_id, 24, Vector2.INF)
	assert(opening_floor.is_finite(), "The room wall must expose B25's opening")
	var recessed_floor: Vector2 = scene._v220_wall_opening_floor(sala_02_id, 24, Vector2.INF, scene.B25_WALL_RECESS)
	var outer_floor: Vector2 = scene._v220_wall_opening_floor(sala_02_id, 24, Vector2.INF, 1.0)
	assert(recessed_floor.distance_to(opening_floor) > 0.01, "B25 should sit inside the wall")
	assert(recessed_floor.distance_to(opening_floor) < recessed_floor.distance_to(outer_floor), "B25 should sit in the half of the wall nearest the room")
	var b25_markers: Array = scene._mouth_art_directions.filter(func(marker): return marker.mouth_id == 25 and marker.room_id == sala_02_id)
	assert(not b25_markers.is_empty(), "F5 must show the visible B25")
	assert(Vector2(b25_markers[0].threshold).distance_to(recessed_floor) <= maxf(4.0, scene.zoom_level * 24.0),
		"B25's painted threshold must stay at the recessed wall floor, allowing the rear-mouth depth offset")
	assert(world_before == hash([scene.world, scene.unit_position, scene.revealed_mask]), "Visual mouth pass must not mutate the world")
	print("GALLERY_MOUTH_TEST_OK world, position, discovery and navigation preserved")
	scene.queue_free()
	await process_frame
	quit()
