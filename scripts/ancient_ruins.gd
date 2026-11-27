extends RefCounted

## Sparse, deterministic traces of a pre-human Martian civilization.
## These are low decorative props: they never alter the shared walkable mask.
const MAX_RUINS_PER_LEVEL := 6

static func ensure(game) -> void:
	if game.world.has("ancient_ruins_v1"):
		return
	var depth := int(game.current_level)
	var chance := _room_chance(depth)
	var limit := 1 if depth <= 6 else (2 if depth <= 12 else (4 if depth <= 18 else MAX_RUINS_PER_LEVEL))
	var candidates: Array[Dictionary] = []
	for cave in game.world.caves:
		if cave.id in [game.world.entry, game.descent_access]:
			continue
		var rng := RandomNumberGenerator.new()
		rng.seed = int(posmod(int(game.world.seed) * 48271 + depth * 69621 + int(cave.id) * 104729 + 920041, 2147483647))
		if rng.randf() >= chance:
			continue
		var bounds := Rect2(cave.position + cave.contour[0], Vector2.ZERO)
		for corner in cave.contour:
			bounds = bounds.expand(cave.position + corner)
		var position := _safe_position(game, cave, bounds, rng)
		if position == Vector2.INF:
			continue
		candidates.append({
			"position": position,
			"cave_id": cave.id,
			"variant": rng.randi_range(0, 3),
			"identity": "martian_relic_%d_%d" % [depth, cave.id],
			"room_name": _relic_name(rng.randi_range(0, 2)),
			"rank": rng.randf()
		})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.rank < b.rank)
	var ruins: Array[Dictionary] = []
	for candidate in candidates:
		if ruins.size() >= limit:
			break
		var spaced := true
		for other in ruins:
			if candidate.position.distance_to(other.position) < 100.0:
				spaced = false
				break
		if spaced:
			candidate.erase("rank")
			ruins.append(candidate)
	game.world["ancient_ruins_v1"] = ruins
	game.world["ancient_ruins_version"] = 1

static func _room_chance(depth: int) -> float:
	if depth <= 3: return 0.018
	if depth <= 6: return 0.045
	if depth <= 9: return 0.085
	if depth <= 12: return 0.14
	if depth <= 15: return 0.21
	if depth <= 18: return 0.29
	if depth == 19: return 0.38
	return 0.46

static func _safe_position(game, cave: Dictionary, bounds: Rect2, rng: RandomNumberGenerator) -> Vector2:
	for attempt in range(96):
		var point := Vector2(rng.randf_range(bounds.position.x + 26.0, bounds.end.x - 26.0), rng.randf_range(bounds.position.y + 24.0, bounds.end.y - 24.0))
		if not game._point_inside_cave_id(point, cave.id) or game._distance_to_cave_boundary(point, cave) < 38.0:
			continue
		if point.distance_to(game.unit_position) < 75.0 or game._decoration_near_fixture(point, cave):
			continue
		var occupied := false
		for sites in [game.flora_sites, game.fauna_sites, game.material_sites]:
			if sites.has(cave.id) and point.distance_to(sites[cave.id]) < 54.0:
				occupied = true
		for rock in game.world.get("solid_room_rocks_v1", []):
			if rock.cave_id == cave.id and point.distance_to(rock.position) < 46.0:
				occupied = true
		for obstacle in game.world.obstacles:
			if obstacle.cave_id == cave.id and point.distance_to(obstacle.position) < float(obstacle.radius) + 30.0:
				occupied = true
		for detail in game.world.get("ambience_v1", []):
			if detail.cave_id == cave.id and point.distance_to(detail.position) < 32.0:
				occupied = true
		for pool in game._room_surface_details(cave):
			if point.distance_to(pool.position) < 46.0:
				occupied = true
		if not occupied:
			return point
	return Vector2.INF

static func has_room(game, cave_id: int) -> bool:
	for ruin in game.world.get("ancient_ruins_v1", []):
		if int(ruin.cave_id) == cave_id:
			return true
	return false

static func room_name(game, cave_id: int) -> String:
	for ruin in game.world.get("ancient_ruins_v1", []):
		if int(ruin.cave_id) == cave_id:
			return str(ruin.room_name)
	return ""

static func draw_map_marker(game, position: Vector2, scale: float) -> void:
	var center: Vector2 = game._world_to_screen(position) + Vector2(8, -27) * scale
	var tint := Color("c79b68")
	var diamond := PackedVector2Array([center + Vector2(0, -5) * scale, center + Vector2(5, 0) * scale, center + Vector2(0, 5) * scale, center + Vector2(-5, 0) * scale])
	game.draw_colored_polygon(diamond, Color("07141b"))
	diamond.append(diamond[0])
	game.draw_polyline(diamond, tint, maxf(1.0, scale), true)
	game.draw_rect(Rect2((center + Vector2(-1, -2) * scale).round(), Vector2(2, 4) * scale), tint)

static func _relic_name(index: int) -> String:
	return ["monòlit erosionat", "runa fragmentada", "altar soterrat"][posmod(index, 3)]

static func draw(game, relic: Dictionary) -> void:
	var profile := [1, 4, 7, 10, 13, 16, 19, 20].find(game._biome_at_depth(game.current_level))
	var accents: Array[Color] = [Color("b97851"), Color("c092e5"), Color("83c8e2"), Color("8dc780"), Color("ec8c60"), Color("77cbd0"), Color("d9bd80"), Color("a5e7e8")]
	var accent: Color = accents[clampi(profile, 0, accents.size() - 1)]
	var scale: float = game.zoom_level / 3.5
	var anchor: Vector2 = game._world_to_screen(relic.position).round()
	var dark := Color("17191e")
	var stone := accent.darkened(0.58)
	var mid := accent.darkened(0.28)
	var light := accent.lightened(0.08)
	# Pixel clusters sit low against the floor so they read as weathered ruins.
	var shadow := PackedVector2Array()
	for local in [Vector2(-23, 0), Vector2(-16, -5), Vector2(8, -6), Vector2(23, -1), Vector2(17, 5), Vector2(-14, 6)]:
		shadow.append(anchor + local * scale)
	game.draw_colored_polygon(shadow, Color("05090d", 0.68))
	var variant := int(relic.get("variant", 0))
	if variant == 0:
		_box(game, anchor, -17, -6, 8, 7, dark, scale)
		_box(game, anchor, -16, -7, 6, 5, stone, scale)
		_box(game, anchor, -15, -7, 3, 1, light, scale)
		_box(game, anchor, 9, -5, 8, 6, dark, scale)
		_box(game, anchor, 10, -6, 6, 4, mid, scale)
		_box(game, anchor, -15, -16, 7, 11, dark, scale)
		_box(game, anchor, -14, -17, 5, 10, stone, scale)
		_box(game, anchor, -13, -17, 3, 1, light, scale)
		_box(game, anchor, 9, -14, 7, 9, dark, scale)
		_box(game, anchor, 10, -15, 5, 8, mid, scale)
		_box(game, anchor, -7, -16, 17, 5, dark, scale)
		_box(game, anchor, -6, -17, 12, 3, stone, scale)
		_box(game, anchor, 3, -17, 3, 1, light, scale)
		_glyph(game, anchor + Vector2(0, -10) * scale, accent, scale)
	elif variant == 1:
		_box(game, anchor, -18, -5, 36, 6, dark, scale)
		_box(game, anchor, -16, -7, 32, 4, stone, scale)
		_box(game, anchor, -12, -9, 24, 3, mid, scale)
		_box(game, anchor, -7, -31, 15, 23, dark, scale)
		_box(game, anchor, -6, -30, 12, 20, stone, scale)
		_box(game, anchor, -5, -30, 7, 2, light, scale)
		_box(game, anchor, -2, -24, 4, 8, dark, scale)
		_glyph(game, anchor + Vector2(0, -20) * scale, accent, scale)
	elif variant == 2:
		for tile in [Vector2(-17, -4), Vector2(-12, -9), Vector2(-5, -12), Vector2(4, -11), Vector2(12, -7), Vector2(16, -1), Vector2(9, 2), Vector2(-2, 3), Vector2(-12, 1)]:
			_box(game, anchor, int(tile.x), int(tile.y), 6, 4, dark, scale)
			_box(game, anchor, int(tile.x) + 1, int(tile.y), 4, 2, stone, scale)
		_glyph(game, anchor + Vector2(0, -4) * scale, accent, scale)
	else:
		_box(game, anchor, -19, -4, 12, 5, dark, scale)
		_box(game, anchor, -18, -5, 9, 3, stone, scale)
		_box(game, anchor, -9, -12, 19, 8, dark, scale)
		_box(game, anchor, -8, -13, 16, 6, mid, scale)
		_box(game, anchor, -6, -13, 9, 2, light, scale)
		_box(game, anchor, 10, -7, 10, 5, dark, scale)
		_box(game, anchor, 11, -8, 7, 3, stone, scale)
		_glyph(game, anchor + Vector2(1, -10) * scale, accent, scale)

static func _box(game, anchor: Vector2, x: int, y: int, width: int, height: int, color: Color, scale: float) -> void:
	game.draw_rect(Rect2((anchor + Vector2(x, y) * scale).round(), Vector2(width, height) * scale), color)

static func _glyph(game, center: Vector2, accent: Color, scale: float) -> void:
	# A dim, chipped three-part rune rather than a bright modern hologram.
	game.draw_rect(Rect2((center + Vector2(-2, -4) * scale).round(), Vector2(4, 2) * scale), accent.darkened(0.18))
	game.draw_rect(Rect2((center + Vector2(-1, -2) * scale).round(), Vector2(2, 5) * scale), accent)
	game.draw_rect(Rect2((center + Vector2(-4, 2) * scale).round(), Vector2(3, 2) * scale), accent.darkened(0.32))
	game.draw_rect(Rect2((center + Vector2(2, 3) * scale).round(), Vector2(2, 2) * scale), accent.darkened(0.32))
