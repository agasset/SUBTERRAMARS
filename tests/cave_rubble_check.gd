extends SceneTree
const Rubble = preload("res://scripts/cave_rubble.gd")
const Pilot = preload("res://scripts/portal_wall_pilot.gd")

func _initialize() -> void:
	for reverse in [false, true]:
		var contour := PackedVector2Array()
		for i in range(192):
			var angle := TAU * float(i) / 192.0
			contour.append(Vector2(cos(angle), sin(angle)) * 100.0)
		if reverse: contour.reverse()
		var sockets: Array = []
		for i in range(5):
			var angle := TAU * float(i) / 5.0
			var axis := Vector2(cos(angle), sin(angle))
			sockets.append({"center": axis * 100.0, "direction": axis, "width": 16.0 + i * 3.0})
		var room := Pilot.room_geometry(contour, sockets, 5.0)
		var original := room.duplicate(true)
		var stones := Rubble.layout(room, 134050)
		assert(stones.size() > 30 and stones.size() <= Rubble.LIMIT)
		assert(stones == Rubble.layout(room, 134050))
		assert(stones != Rubble.layout(room, 134051))
		assert(room == original)
		var jambs := {}
		var variants := {}
		for stone in stones:
			assert(Geometry2D.is_point_in_polygon(stone.center, room.inner))
			assert(Rubble.clear_passage(stone.center, stone.radius, sockets, 12.5))
			assert(stone.width >= 1.9 and stone.width <= 6.8)
			variants[stone.variant] = true
			if stone.mouth >= 0: jambs[Vector2i(stone.mouth, stone.side)] = true
		assert(variants.size() >= 8)
		# Foreground jambs now stay free of scenery for the explorer.
		assert(jambs.size() >= 4 and jambs.size() <= 10)
		var exclusions := [{"center": Vector2.ZERO, "radius": 10.0}, {"center": Vector2(-35,25), "radius": 12.0}]
		var interior := Rubble.interior_layout(room, 134050, exclusions)
		assert(interior.size() > 5 and interior.size() <= 45)
		assert(interior == Rubble.interior_layout(room, 134050, exclusions))
		assert(interior != Rubble.interior_layout(room, 134051, exclusions))
		assert(room == original)
		for stone in interior:
			assert(Rubble.floor_clear(stone.center, stone.radius, room, exclusions))
		# Fully occupied floor must terminate safely without forcing a stone.
		assert(Rubble.interior_layout(room, 134050, [{"center": Vector2.ZERO, "radius": 300.0}]).is_empty())
	var regions := Rubble.regions()
	assert(regions.size() == 12)
	var image := Rubble.ATLAS.get_image()
	if image.is_compressed(): image.decompress()
	for region in regions:
		assert(region.size.x > 16 and region.size.y > 16)
		var transparent := 0
		var opaque := 0
		for y in range(int(region.position.y), int(region.end.y), 4):
			for x in range(int(region.position.x), int(region.end.x), 4):
				if image.get_pixel(x,y).a < 0.05: transparent += 1
				if image.get_pixel(x,y).a > 0.95: opaque += 1
		assert(transparent > 10 and opaque > 10)
	print("CAVE_RUBBLE_OK: deterministic bounded clusters, both windings, foreground jambs reserved, passages clear, 12 transparent sprites")
	print("INTERIOR_RUBBLE_OK: deterministic floor groups, fixture clearance, access lanes, bounded crowded-room fallback")
	quit()
