extends RefCounted

## Twenty unique artifacts from a vanished Martian civilization.
## One per depth, including depth 20 which also holds the final chamber.
const ATLAS: Texture2D = preload("res://assets/sprites/reliquies_marcianes_atlas.png")
const ROOM_ATLAS_PATH := "res://assets/sprites/reliquies_marcianes_isometric.png"
static var _room_textures: Array[Texture2D] = []
const ICON: Texture2D = preload("res://assets/sprites/icona_reliquia_marciana.png")
const RELIC_TEXTURES: Array[Texture2D] = [
	preload("res://assets/sprites/reliquia_01.png"), preload("res://assets/sprites/reliquia_02.png"), preload("res://assets/sprites/reliquia_03.png"), preload("res://assets/sprites/reliquia_04.png"), preload("res://assets/sprites/reliquia_05.png"),
	preload("res://assets/sprites/reliquia_06.png"), preload("res://assets/sprites/reliquia_07.png"), preload("res://assets/sprites/reliquia_08.png"), preload("res://assets/sprites/reliquia_09.png"), preload("res://assets/sprites/reliquia_10.png"),
	preload("res://assets/sprites/reliquia_11.png"), preload("res://assets/sprites/reliquia_12.png"), preload("res://assets/sprites/reliquia_13.png"), preload("res://assets/sprites/reliquia_14.png"), preload("res://assets/sprites/reliquia_15.png"),
	preload("res://assets/sprites/reliquia_16.png"), preload("res://assets/sprites/reliquia_17.png"), preload("res://assets/sprites/reliquia_18.png"), preload("res://assets/sprites/reliquia_19.png"), preload("res://assets/sprites/reliquia_20.png"),
]
const NAMES := [
	"Disc de l'Albada", "Esfera del Record", "Cristall del Cel", "Òrbita Ancestral", "Piràmide de l'Origen",
	"Anell Fracturat", "Rellotge del Temps", "Rostre del Vigilant", "Nucli Errant", "Arc del Llindar",
	"Monòlit dels Primers", "Flor de Quars", "Hèlix Ancestral", "Gàbia Orbital", "Mapa Estel·lar",
	"Pilar dels Tres Sols", "Altar del Silenci", "Cub dels Arxius", "Esfera de la Xarxa", "Antena del Cosmos"
]

static func ids_at_depth(depth: int) -> Array[int]:
	var result: Array[int] = []
	if depth >= 1 and depth <= 20:
		result.append(depth - 1)
	return result

static func collected_at_depth(collected: Dictionary, depth: int) -> int:
	var total: int = 0
	for id in ids_at_depth(depth):
		if bool(collected.get(id, false)):
			total += 1
	return total

static func collected_total(collected: Dictionary) -> int:
	var total: int = 0
	for id in range(20):
		if bool(collected.get(id, false)):
			total += 1
	return total

const Spacing = preload("res://scripts/prop_spacing.gd")
const CLEARANCE := "martian_relics_clearance_v3"

static func _safe(game, cave: Dictionary, point: Vector2, others: Array, compact := false) -> bool:
	if not game._point_inside_cave_id(point, int(cave.id)) or not game._segment_is_walkable(point, point, true):
		return false
	for ravine in game.world.get("ravines_v1", []):
		if int(ravine.cave_id) == int(cave.id) and point.distance_to(ravine.position) < 28.0:
			return false
	# Reserve the entire pedestal and standing artifact, not only its center.
	# Reject a candidate as soon as any edge enters the pedestal clearance.
	var local: Vector2 = point-cave.position
	var contour: PackedVector2Array = cave.contour
	var previous := contour[-1]
	for vertex in contour:
		if local.distance_squared_to(Geometry2D.get_closest_point_to_segment(local,previous,vertex)) < (14.0*14.0 if compact else 22.0*22.0):
			return false
		previous = vertex
	if not game._fixture_point_is_clear(point,cave,-2.0 if compact else 3.0) or game._behind_front_room_wall(point,cave):
		return false
	if int(cave.id) == int(game.world.entry) or int(cave.id) == int(game.descent_access):
		if point.distance_to(game._level_access_position(int(cave.id))) < 58.0:
			return false
	for sites in [game.material_sites, game.flora_sites, game.fauna_sites, game.fauna_patrol_ends]:
		if sites.has(cave.id) and point.distance_to(sites[cave.id]) < (18.0 if compact else 24.0):
			return false
	if not _clear_of_rocks(game,cave,point,compact): return false
	for ruin in game.world.get("ancient_ruins_v1", []):
		if int(ruin.get("cave_id", -1)) == int(cave.id) and point.distance_to(ruin.position) < (32.0 if compact else 55.0):
			return false
	for pool in game._room_surface_details(cave):
		if point.distance_to(pool.position) < 22.0:
			return false
	for lamp in game._room_lamp_locations(cave):
		if point.distance_to(lamp) < 19.0:
			return false
	for occupied in others:
		if point.distance_to(occupied) < 64.0:
			return false
	return true

static func _clear_of_rocks(game,cave: Dictionary,point: Vector2,compact: bool) -> bool:
	# Check the projected silhouette, including tall formations in front of the pedestal.
	var foot: Vector2 = game._procedural_test_floor_point(point)
	for group in ["solid_room_rocks_v1","obstacles","ambience_v1"]:
		for rock in game.world.get(group, []):
			if int(rock.get("cave_id",cave.id)) != int(cave.id): continue
			if group == "ambience_v1" and int(rock.get("kind",0)) == 3 and not rock.get("landmark",false): continue
			var width: float = game._v07_entrance_prop_width(rock,group)
			if point.distance_to(rock.position) < 10.0 + width*0.42: return false
			var rock_foot: Vector2 = game._procedural_test_floor_point(rock.position)
			if rock_foot.y < foot.y - 5.0: continue
			if Spacing.overlaps(foot,Vector2(20,20),rock_foot,Vector2(width,width*1.35),2.0 if compact else 5.0):
				return false
	return true

static func _open_cell(game) -> Dictionary:
	# Last resort for saturated layouts: inspect actual walkable cells, away from lifts.
	var grid: Vector2i = game.world.grid_size
	for index in game.world.walkable_mask.size():
		if game.world.walkable_mask[index] == 0: continue
		var point := (Vector2(index%grid.x,floori(float(index)/grid.x))+Vector2.ONE*0.5)*float(game.world.cell_size)
		var room: int = game._cave_at_position(point)
		if room < 0 or room in [game.world.entry,game.descent_access]: continue
		var cave: Dictionary = game.world.caves[room]
		if game._fixture_point_is_clear(point,cave) and _clear_of_rocks(game,cave,point,true):
			return {"cave_id":room,"position":point}
	return {}

static func _find_position(game, cave: Dictionary, rng: RandomNumberGenerator, others: Array, compact := false) -> Vector2:
	var contour: PackedVector2Array = cave.contour
	var bounds: Rect2 = Rect2(contour[0], Vector2.ZERO)
	for vertex in contour:
		bounds = bounds.expand(vertex)
	for attempt in range(400):
		var point: Vector2 = cave.position + Vector2(rng.randf_range(bounds.position.x, bounds.end.x), rng.randf_range(bounds.position.y, bounds.end.y))
		if _safe(game, cave, point, others, compact):
			return point
	# Deterministic coverage of the room if random samples missed narrow empty areas.
	for iy in range(2, 13):
		for ix in range(2, 13):
			var point: Vector2 = cave.position + bounds.position + Vector2(bounds.size.x * float(ix) / 14.0, bounds.size.y * float(iy) / 14.0)
			if _safe(game, cave, point, others, compact):
				return point
	return Vector2.INF

static func relocate_overlaps(game, animated := false) -> void:
	if game.world.is_empty() or bool(game.world.get(CLEARANCE, false)):
		return
	var relics: Array = game.world.get("martian_relics_v1", [])
	var occupied: Array = []
	for item in relics:
		var room_id: int = int(item.get("cave_id", -1))
		if room_id < 0 or room_id >= game.world.caves.size():
			continue
		if bool(game.collected_martian_relics.get(int(item.id), false)):
			continue
		var cave: Dictionary = game.world.caves[room_id]
		var point: Vector2 = item.position
		if not _safe(game, cave, point, occupied, true):
			var rng := RandomNumberGenerator.new()
			rng.seed = hash([game.world.seed, int(item.id), CLEARANCE])
			var replacement: Vector2 = _find_position(game, cave, rng, occupied, true)
			if replacement.is_finite():
				item.position = replacement
				point = replacement
			else:
				for other_cave in game.world.caves:
					if animated: await game.get_tree().process_frame
					if int(other_cave.id) == room_id:
						continue
					replacement = _find_position(game, other_cave, rng, occupied, true)
					if replacement.is_finite():
						item.cave_id = int(other_cave.id)
						item.position = replacement
						point = replacement
						break
			if not replacement.is_finite():
				var cell := _open_cell(game)
				if cell.is_empty():
					push_warning("Sense espai per reubicar la relíquia de l'estrat %d" % game.current_level)
					return
				item.merge(cell,true)
				point = item.position
		occupied.append(point)
	game.world[CLEARANCE] = true

static func ensure(game, animated := false) -> void:
	if game.current_level <= 0 or game.current_level > 20 or game.world.is_empty():
		return
	var ids: Array[int] = ids_at_depth(game.current_level)
	if game.world.has("martian_relics_v1"):
		var existing: Array = game.world["martian_relics_v1"]
		var valid: Array = []
		for item in existing:
			if ids.has(int(item.id)):
				valid.append(item)
		if not valid.is_empty():
			game.world["martian_relics_v1"] = valid
			return
		game.world.erase(CLEARANCE)
	var candidates: Array[Dictionary] = []
	for cave in game.world.caves:
		if int(cave.id) != int(game.world.entry) and int(cave.id) != int(game.descent_access):
			candidates.append(cave)
	if candidates.size() < ids.size():
		for cave in game.world.caves:
			if int(cave.id) != int(game.world.entry):
				candidates.append(cave)
	if candidates.is_empty():
		candidates.append(game.world.caves[game.world.entry])
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([game.world.seed, game.current_level, "reliquies_marcianes_v1"])
	for i in range(candidates.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var swap: Dictionary = candidates[i]
		candidates[i] = candidates[j]
		candidates[j] = swap # Deterministic shuffle; locations persist in world.
	var relics: Array[Dictionary] = []
	var occupied: Array = []
	for id in ids:
		var chosen: Vector2 = Vector2.INF
		var room_id: int = -1
		for cave in candidates:
			if animated: await game.get_tree().process_frame
			if relics.size() > 0 and int(cave.id) == int(relics[0].cave_id):
				continue
			var point: Vector2 = _find_position(game, cave, rng, occupied)
			if point.is_finite():
				chosen = point
				room_id = int(cave.id)
				break
		if not chosen.is_finite():
			# Keep the pedestal clear even when the decorative margins must shrink.
			for fallback_cave in game.world.caves:
				if animated: await game.get_tree().process_frame
				var alternate: Vector2 = _find_position(game, fallback_cave, rng, occupied, true)
				if alternate.is_finite():
					room_id = int(fallback_cave.id)
					chosen = alternate
					break
		if not chosen.is_finite():
			var cell := _open_cell(game)
			if cell.is_empty():
				push_warning("Sense cap casella lliure per a la relíquia de l'estrat %d" % game.current_level)
				room_id = int(game.world.entry)
				chosen = game._level_access_position(room_id)
			else:
				room_id = cell.cave_id
				chosen = cell.position
		relics.append({"id": id, "cave_id": room_id, "position": chosen})
		occupied.append(chosen)
	game.world["martian_relics_v1"] = relics

static func sprite_source(id: int) -> Rect2:
	return Rect2(Vector2((id % 5) * 128, (id / 5) * 128), Vector2(128, 128))

static func _texture(id: int) -> Texture2D:
	var index := clampi(id, 0, RELIC_TEXTURES.size() - 1)
	if _room_textures.is_empty():
		_load_room_textures()
	return _room_textures[index]

static func _load_room_textures() -> void:
	_room_textures.assign(RELIC_TEXTURES)
	var atlas: Texture2D
	if ResourceLoader.exists(ROOM_ATLAS_PATH):
		atlas = load(ROOM_ATLAS_PATH) as Texture2D
	elif FileAccess.file_exists(ROOM_ATLAS_PATH):
		var source := Image.load_from_file(ROOM_ATLAS_PATH)
		if source != null and not source.is_empty():
			atlas = ImageTexture.create_from_image(source)
	if atlas == null:
		return
	var atlas_image := atlas.get_image()
	var cell_size := Vector2(atlas_image.get_size()) / Vector2(5, 4)
	for id in range(RELIC_TEXTURES.size()):
		var column := id % 5
		var row := floori(float(id) / 5.0)
		var start := Vector2i((Vector2(column, row) * cell_size).round())
		var end := Vector2i((Vector2(column + 1, row + 1) * cell_size).round())
		var cell := Rect2i(start, end - start)
		var visible := atlas_image.get_region(cell).get_used_rect()
		if not visible.has_area():
			continue
		var texture := AtlasTexture.new()
		texture.atlas = atlas
		texture.region = Rect2(start + visible.position, visible.size)
		texture.filter_clip = true
		_room_textures[id] = texture

static func relic_texture(id: int) -> Texture2D:
	return _texture(id)

const WORLD_SIZE := 18.0

static func draw_world(game, item: Dictionary) -> Rect2:
	var id: int = int(item.id)
	# Pixel-art pedestal is INCLUDED in each transparent relic sprite; no flat box underneath.
	var scale: float = minf(game.zoom_level, 5.0)
	var anchor: Vector2 = game._world_to_screen(item.position)
	var texture := _texture(id)
	var native_size := texture.get_size()
	var size := native_size * (WORLD_SIZE * scale / maxf(native_size.x, native_size.y))
	var brightness: float = 1.16 + 0.15 * sin(game.fauna_time * 1.8 + float(id))
	var tint := Color(brightness, brightness, brightness, 1.0)
	var box := Rect2((anchor - size * Vector2(0.5, 0.94)).round(), size)
	game.draw_texture_rect(texture, box, false, tint)
	return box

static func draw_marker(game, item: Dictionary, scale: float, found: bool) -> void:
	var center: Vector2 = game._world_to_screen(item.position)
	var s: float = clampf(scale, 0.65, 1.25)
	var size: Vector2 = Vector2.ONE * 20.0 * s
	# Respecta els colors originals de la icona, fins i tot després de recollir-la.
	game.draw_texture_rect(ICON, Rect2((center - size * 0.5).round(), size), false, Color.WHITE)
	if found:
		game.draw_circle(center + Vector2(9, -8) * s, 2.5 * s, Color("72eda4"))

static func draw_gate(game, collected: Dictionary) -> void:
	if game.current_level != 19 or game.descent_access < 0:
		return
	var point: Vector2 = game._level_access_position(game.descent_access)
	if not game._is_revealed(point) and not game.explored_caves.has(game.descent_access):
		return
	var center: Vector2 = game._world_to_screen(point)
	var scale: float = game.zoom_level * (0.92 if game.analysis_mode else 0.48)
	var radius: float = 27.0 * scale
	var complete: bool = collected_total(collected) == 20
	game.draw_arc(center, radius, 0, TAU, 96, Color("3ae7d1" if complete else "b3814e", 0.88), maxf(1.0, 0.55 * scale), true)
	game.draw_arc(center, radius * 0.78, 0, TAU, 96, Color("2d7f89", 0.65), maxf(1.0, 0.32 * scale), true)
	for id in range(20):
		var theta: float = -PI * 0.5 + TAU * float(id) / 20.0
		var slot: Vector2 = center + Vector2(cos(theta), sin(theta) * 0.64) * radius
		var found: bool = bool(collected.get(id, false))
		game.draw_circle(slot, maxf(2.0, 4.1 * scale), Color("07191c") if found else Color("3b3432"))
		game.draw_arc(slot, maxf(2.0, 4.2 * scale), 0.0, TAU, 16, Color("c39b65"), 1.0, true)
		if found:
			var gem_size: Vector2 = Vector2.ONE * maxf(3.0, 7.0 * scale)
			var relic := _texture(id)
			var native_size := relic.get_size()
			var fitted_size := native_size * minf(gem_size.x / native_size.x, gem_size.y / native_size.y)
			game.draw_texture_rect(relic, Rect2((slot - fitted_size * 0.5).round(), fitted_size), false)
	var count: int = collected_total(collected)
	var caption := "PORTAL OBERT" if complete else "RELÍQUIES %d/20" % count
	game.draw_string(preload("res://scripts/interface_theme.gd").body_font(), center - Vector2(72.0, (radius + 7.0)), game.tr(caption), HORIZONTAL_ALIGNMENT_CENTER, 144.0, maxi(10, mini(17, roundi(12.0 * scale))), Color("7af3dc") if complete else Color("f2ce89"))
