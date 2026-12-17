extends RefCounted
class_name WorldGenerator

const CAVE_COUNT := 20
const FINAL_LEVEL_CAVE_COUNT := 40
const WORLD_RECT := Rect2(0, 0, 2200, 1500)
const MIN_DISTANCE := 205.0
const CELL_SIZE := 10.0
const GRID_SIZE := Vector2i(220, 150)
const GENERATOR_VERSION := "v225-room-size"
const PREVIEW_GENERATOR_VERSION := "v224-oxide-room-clearance"
const ROOM_RADIUS_GROWTH := [0.16, 0.08, 0.0]
const ROOM_TEMPLATE_COUNT := 500
const GALLERY_TEMPLATE_COUNT := 150
const LAYOUT_SEED_VERSION := "p0b-6-separated"
const V48_ART_LAYOUT_PATH := "res://assets/rooms/oxidized_v40/room_geometry_v48.json"
const V48_ISO_RATIO := 0.57
const V122_GALLERY = preload("res://scripts/gallery_geometry.gd")
# V139: el centre de la boca inferior-esquerra del model 1 es conserva
# com a F2; el vector exterior es l'oposat exacte de la fletxa groga
# de sortida de l'astronauta: dins ↘, galeria fora ↖.
# V136: calibratge visual del PNG room_06 (1254 x 1254).
# Ordre de boques: posterior, dreta, superior-esquerra, inferior-esquerra.
# Cada punt es la boca REAL visible, no una posicio radial inventada.
const V48_ROOM_SOCKETS := {18:[[0.616,0.325]],4:[[0.625,0.33],[0.141,0.679]],1:[[0.574,0.292],[0.889,0.523],[0.088,0.782]],6:[[0.608,0.325],[0.921,0.475],[0.259,0.379],[0.125,0.683]]}

const BASE_BIOMES := [1, 4, 7, 10, 13, 16, 19]
# No es força un radi circular a la sala de la base.
# Seleccionem una sala gran de la biblioteca per allotjar-hi el mòdul.

# Room aspect, radial irregularity, corridor bend, corridor width.
const BIOME_GEOMETRY := {
	4: [Vector2(1.15, 0.92), 0.55, 0.62, 1.03],
	7: [Vector2(1.37, 0.73), 0.40, 0.56, 0.82],
	10: [Vector2(1.13, 1.09), 0.76, 1.11, 1.13],
	13: [Vector2(0.82, 1.25), 1.30, 0.79, 0.91],
	16: [Vector2(1.06, 1.05), 1.35, 1.22, 1.05],
	19: [Vector2(1.23, 0.91), 0.58, 0.85, 0.95],
	20: [Vector2(1.11, 1.11), 0.30, 0.69, 1.16],
}

static func biome_at_depth(depth: int) -> int:
	return depth if depth >= 19 else 1 + floori(float(maxi(depth, 1) - 1) / 3.0) * 3

static func _seed_for(seed_value: int, domain: String, index: int) -> int:
	var text := "%d|%s|%d|%s" % [seed_value, LAYOUT_SEED_VERSION, index, domain]
	var hash_value: int = hash(text)
	return hash_value & 0x7fffffff

# Minimum clear space between cave boundaries / gallery edges (world units).
const CAVE_CLEARANCE := 20.0
# Provisional presentation margin for the taller oxidized shells; stored
# coordinates remain authoritative, and old saves are never re-laid out.
const OXIDIZED_CAVE_CLEARANCE := 100.0
static func cave_clearance(biome: int) -> float:
	return OXIDIZED_CAVE_CLEARANCE if biome==1 else CAVE_CLEARANCE
const GALLERY_CLEARANCE := 15.0
const GALLERY_SAMPLE_STEP := 10.0
const LAYOUT_RETRIES := 8

static func generate(seed_value: int, final_level: bool = false, biome: int = 1, progress: Callable = Callable(), larger_rooms: bool = true) -> Dictionary:
	# V223: generador procedural validat en la V170; no executa el sistema
	# de boques prefabricades V122 ni reconnecta les sales a sprites PNG.

	var count := FINAL_LEVEL_CAVE_COUNT if final_level else CAVE_COUNT
	var style: Array = BIOME_GEOMETRY.get(biome, [])
	var geometry: Array[Dictionary] = []
	for i in range(count):
		geometry.append(_cave_shape(seed_value, i, style, biome, final_level, larger_rooms))
	# Reserve one larger workshop chamber before placement and routing.
	if biome in BASE_BIOMES and not final_level:
		var workshop: Dictionary = geometry[2]
		var enlarged: PackedVector2Array = workshop.contour.duplicate()
		for i in range(enlarged.size()): enlarged[i] *= 1.55
		workshop["contour"] = enlarged
		workshop["radius"] = float(workshop.radius) * 1.55
		workshop["bound_radius"] = float(workshop.bound_radius) * 1.55
		geometry[2] = workshop
	var generated: Dictionary = {}
	var used_fallback := false
	var attempts := 0
	# First try organic, seed-based layouts. Reject the whole layout if it cannot
	# provide a fully connected network with adequate gallery clearance.
	for layout_attempt in range(LAYOUT_RETRIES):
		if progress.is_valid():
			progress.call(5.0 + float(layout_attempt) / float(LAYOUT_RETRIES) * 70.0, "Distribuint sales · intent %d/%d · bioma %d" % [layout_attempt + 1, LAYOUT_RETRIES, biome])
		var placements: Array[Vector2] = []
		var rng := RandomNumberGenerator.new()
		rng.seed = _seed_for(seed_value, "spaced_rooms", layout_attempt)
		var tries := 0
		while placements.size() < count and tries < 9000:
			tries += 1
			var index := placements.size()
			var bound := float(geometry[index].bound_radius)
			var candidate := Vector2(rng.randf_range(bound + 24.0, WORLD_RECT.size.x - bound - 24.0), rng.randf_range(bound + 24.0, WORLD_RECT.size.y - bound - 24.0))
			var clear := true
			for previous in range(placements.size()):
				if placements[previous].distance_to(candidate) < bound + float(geometry[previous].bound_radius) + cave_clearance(biome):
					clear = false
					break
			if clear:
				placements.append(candidate)
		attempts += tries
		if placements.size() != count:
			continue
		generated = _assemble_layout(seed_value, placements, geometry, style, final_level, biome)
		if not generated.is_empty():
			break
	if generated.is_empty():
		used_fallback = true
		# Jittered, staggered grid is the safe fallback: no overlaps, and routes
		# between neighboring rooms can always be connected without crossings.
		for layout_attempt in range(12):
			var placements := _spaced_grid(seed_value, count, layout_attempt)
			generated = _assemble_layout(seed_value, placements, geometry, style, final_level, biome)
			if not generated.is_empty():
				break
	if generated.is_empty():
		push_error("WorldGenerator: failed to create a fully separated cave network")
		return {}
	var caves: Array[Dictionary] = generated.caves
	var corridors: Array[Dictionary] = generated.corridors
	# V170: no PNG selection / mouth binding. Functional cave contours are final.
	var obstacles := _build_obstacles(seed_value, caves, corridors)
	var masks := _build_masks(caves, corridors, obstacles)
	var ravines: Array[Dictionary] = _add_occasional_ravines(seed_value, int(generated.entry), caves, corridors, obstacles, masks, biome == 1)
	if biome == 1 and ravines.is_empty():
		ravines = _add_occasional_ravines(seed_value, int(generated.entry), caves, corridors, obstacles, masks, true, true)
	if not _mask_is_connected(masks.walkable):
		push_warning("WorldGenerator: walkable mask requires verification for this layout")
	return {"seed": seed_value, "version": GENERATOR_VERSION if larger_rooms else PREVIEW_GENERATOR_VERSION, "caves": caves, "corridors": corridors, "obstacles": obstacles,
		"entry": generated.entry, "objective": count - 1 if final_level else -1, "attempts": attempts, "fallback": used_fallback,
		"cell_size": CELL_SIZE, "grid_size": GRID_SIZE, "terrain_mask": masks.terrain, "walkable_mask": masks.walkable, "ravines_v1": ravines}

# Library IDs represent 500 stable parametric prefabs. Their footprint is generated
# from deterministic parameters; these are not 500 image files or hand-authored scenes.
# Every contour follows the same floor/collision and wall-opening pipeline.
static func _room_template_id(seed_value: int, index: int, biome: int) -> int:
	return posmod(_seed_for(seed_value, "room_library_%d" % biome, index), ROOM_TEMPLATE_COUNT)

static func _room_template_contour(template_id: int, radius: float, rng: RandomNumberGenerator, style: Array) -> PackedVector2Array:
	var family: int = template_id / 63 # 0..7
	var variation: int = template_id % 63
	var aspect: float = 0.67 + float(variation % 9) * 0.093
	var rotate: float = float((variation / 9) % 7) * TAU / 14.0
	var lobe_count: int = 2 + (variation % 4)
	var lobe_strength: float = 0.06 + float((variation / 4) % 5) * 0.016
	var point_count: int = 32
	var result := PackedVector2Array()
	for j in range(point_count):
		var angle: float = TAU * float(j) / float(point_count)
		var local: float = angle - rotate
		var radial: float = 1.0
		match family:
			0: # rounded / elliptic
				radial += 0.035 * sin(3.0 * local + float(variation))
			1: # irregular shallow lobes
				radial += lobe_strength * sin(float(lobe_count) * local + float(variation) * 0.2)
			2: # elongated, asymmetric
				radial += 0.09 * cos(2.0 * local) + 0.035 * sin(5.0 * local)
			3: # alcove / L-like indentation
				radial -= 0.27 * pow(maxf(cos(local - 0.70), 0.0), 6.0)
			4: # concave U-like mouth
				radial -= 0.30 * pow(maxf(cos(local - 1.45), 0.0), 4.0)
			5: # double chamber / peanut profile
				radial += 0.19 * cos(2.0 * local) - 0.07 * cos(4.0 * local)
			6: # asymmetric multi-curved
				radial += 0.14 * sin(3.0 * local) + 0.065 * sin(5.0 * local + 1.3)
			_: # wide special chamber
				radial += 0.09 * cos(4.0 * local) + 0.08 * sin(7.0 * local)
		# Small deterministic texture variation in silhouette (not in contents).
		radial += 0.025 * sin(local * float(7 + variation % 3) + float(variation) * 0.35)
		radial = clampf(radial, 0.66, 1.33)
		var vertex: Vector2 = Vector2(cos(angle) * radius * aspect * radial, sin(angle) * radius / sqrt(aspect) * radial)
		if not style.is_empty():
			vertex *= style[0] as Vector2
		result.append(vertex)
	return _smooth_cave_contour(result, 1)

# V39 - Les coves oxidades es generen DES DE les peces geomètriques.
# Cada costat es una successio de passos exactes de 8 unitats en 8 direccions.
# La roca decorativa no defineix el contorn: el contorn defineix quines peces
# (i quins punts d'unio) ha de proporcionar l'atles definitiu.
const OXIDIZED_WALL_MODULE_STEP := 8.0

static func _v39_modular_room_contour(template_id: int, radius: float) -> PackedVector2Array:
	var t: int = template_id % ROOM_TEMPLATE_COUNT
	# V41: 30 contorns estables (10 formes x 3 variants). Els valors
	# determinen el terra/collisio abans de col.locar cap recurs artistic.
	var family: int = t % 10
	var variant: int = t / 10
	var aspects: Array[Vector2] = [
		Vector2(1.0, 1.0), Vector2(1.70, 0.67), Vector2(0.72, 1.50),
		Vector2(1.35, 0.85), Vector2(0.82, 1.25), Vector2(1.55, 0.78),
		Vector2(0.94, 0.94), Vector2(1.90, 0.60), Vector2(1.18, 1.02),
		Vector2(0.95, 1.42)]
	var aspect: Vector2 = aspects[family]
	var size_factor: float = [0.91, 1.0, 1.10][variant]
	var hx: int = maxi(6, roundi(radius * aspect.x * size_factor / OXIDIZED_WALL_MODULE_STEP))
	var hy: int = maxi(5, roundi(radius * aspect.y * size_factor / OXIDIZED_WALL_MODULE_STEP))
	# Chamfers variables: 4 cantonades diferents, amb girs modulars de 45 graus.
	var tl: int = mini(mini(hx - 3, hy - 3), 1 + (family * 2 + variant) % 5)
	var tr: int = mini(mini(hx - 3, hy - 3), 1 + (family + variant * 2) % 5)
	var br: int = mini(mini(hx - 3, hy - 3), 1 + (family * 3 + variant) % 5)
	var bl: int = mini(mini(hx - 3, hy - 3), 1 + (family + 3 * variant) % 5)
	var coords: Array[Vector2i] = []
	var top_left: int = -hx + tl
	var top_right: int = hx - tr
	coords.append(Vector2i(top_left, -hy))
	if t % 3 == 0 and top_right - top_left >= 9:
		coords.append(Vector2i(top_left + 2, -hy))
		coords.append(Vector2i(top_left + 3, -hy - 1))
		coords.append(Vector2i(top_right - 3, -hy - 1))
		coords.append(Vector2i(top_right - 2, -hy))
	coords.append(Vector2i(top_right, -hy))
	coords.append(Vector2i(hx, -hy + tr))
	coords.append(Vector2i(hx, hy - br))
	var bottom_right: int = hx - br
	var bottom_left: int = -hx + bl
	coords.append(Vector2i(bottom_right, hy))
	if t % 4 == 1 and bottom_right - bottom_left >= 9:
		coords.append(Vector2i(bottom_right - 2, hy))
		coords.append(Vector2i(bottom_right - 3, hy + 1))
		coords.append(Vector2i(bottom_left + 3, hy + 1))
		coords.append(Vector2i(bottom_left + 2, hy))
	coords.append(Vector2i(bottom_left, hy))
	coords.append(Vector2i(-hx, hy - bl))
	coords.append(Vector2i(-hx, -hy + tl))
	var contour := PackedVector2Array()
	for p in coords:
		contour.append(Vector2(p) * OXIDIZED_WALL_MODULE_STEP)
	return contour

static func _v39_wall_modules(contour: PackedVector2Array) -> Array[Dictionary]:
	var modules: Array[Dictionary] = []
	for i in range(contour.size()):
		var start: Vector2 = contour[i]
		var finish: Vector2 = contour[(i + 1) % contour.size()]
		var direction: Vector2 = finish - start
		var dx: int = roundi(direction.x / OXIDIZED_WALL_MODULE_STEP)
		var dy: int = roundi(direction.y / OXIDIZED_WALL_MODULE_STEP)
		# Un parell de direccions arbitraries no constitueix una unio valida.
		assert(dx == 0 or dy == 0 or absi(dx) == absi(dy), "V39: diagonal no modular")
		var count: int = maxi(absi(dx), absi(dy))
		if count < 1:
			continue
		var step: Vector2 = direction / float(count)
		var orientation: int = posmod(roundi(atan2(step.y, step.x) / (PI / 4.0)), 8)
		for j in range(count):
			modules.append({"a": start + step * float(j), "b": start + step * float(j + 1),
				"orientation": orientation, "family": "bend_start" if j == 0 else "straight",
				"contour_side": i})
	return modules

static func _cave_shape(seed_value: int, index: int, style: Array, biome: int, final_level: bool, larger_rooms: bool = true) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed_for(seed_value, "cave_geometry", index)
	var size_class: int = index % 3
	var radius: float = [52.0, 75.0, 105.0][size_class] * rng.randf_range(0.89, 1.11) * (0.62 if final_level else 0.78)
	if larger_rooms:
		radius *= 1.0 + float(ROOM_RADIUS_GROWTH[size_class])
	var template_id: int = _room_template_id(seed_value, index, biome)
	var contour: PackedVector2Array = _room_template_contour(template_id, radius, rng, style)
	var modules: Array[Dictionary] = []
	var bound: float = 0.0
	for p in contour:
		bound = maxf(bound, p.length())
	return {"radius": radius, "contour": contour, "size_class": size_class, "bound_radius": bound, "template_id": template_id, "template_family": template_id / 63, "wall_modules_v39": modules, "modular_walls_v39": false}

static func _smooth_cave_contour(source: PackedVector2Array, passes: int) -> PackedVector2Array:
	var result: PackedVector2Array = source
	for _smoothing_pass in range(passes):
		if result.size() < 3:
			break
		var smoothed := PackedVector2Array()
		for i in range(result.size()):
			var a: Vector2 = result[i]
			var b: Vector2 = result[(i + 1) % result.size()]
			smoothed.append(a.lerp(b, 0.25))
			smoothed.append(a.lerp(b, 0.75))
		result = smoothed
	return result

static func _spaced_grid(seed_value: int, count: int, attempt: int) -> Array[Vector2]:
	var columns := 8 if count > 20 else 5
	var rows := ceili(float(count) / float(columns))
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed_for(seed_value, "safe_layout", attempt)
	var result: Array[Vector2] = []
	var step_x := 1800.0 / float(columns - 1)
	var step_y := 1130.0 / float(rows - 1)
	for index in range(count):
		var column := index % columns
		var row := index / columns
		var jitter_x := rng.randf_range(-12.0, 12.0)
		var jitter_y := rng.randf_range(-12.0, 12.0)
		result.append(Vector2(200.0 + float(column) * step_x + jitter_x, 185.0 + float(row) * step_y + jitter_y))
	return result

static func _assemble_layout(seed_value: int, points: Array[Vector2], shapes: Array[Dictionary], style: Array, final_level: bool, biome: int) -> Dictionary:
	# La base s'ubica en una sala de mida gran ja generada, sense modificar-ne
	# ni arrodonir-ne la geometria. Preferim la gran situada mes a l'esquerra.
	# En nivells sense base conservem la seleccio anterior.
	var root := 0
	if biome in BASE_BIOMES and not final_level:
		root = 2
	else:
		for i in range(points.size()):
			if points[i].x < points[root].x:
				root = i
	var positions: Array[Vector2] = points.duplicate()
	if final_level:
		var farthest := root
		for i in range(positions.size()):
			if positions[root].distance_squared_to(positions[i]) > positions[root].distance_squared_to(positions[farthest]):
				farthest = i
		# Preserve the original convention: final objective is cave id count - 1.
		var last := positions.size() - 1
		var temp: Vector2 = positions[last]
		positions[last] = positions[farthest]
		positions[farthest] = temp
		if root == last:
			root = farthest
	var caves: Array[Dictionary] = []
	for i in range(positions.size()):
		var shape: Dictionary = shapes[i]
		var contour: PackedVector2Array = shape.contour
		var bound: float = float(shape.bound_radius)
		# The rasterizer searches only radius * 1.35 around each room; make sure
		# this bounding radius covers every irregular contour vertex.
		var raster_radius := maxf(float(shape.radius), bound / 1.32)
		caves.append({"id": i, "position": positions[i], "radius": raster_radius, "contour": contour,
			"size_class": shape.size_class, "bound_radius": bound, "template_id": int(shape.template_id), "template_family": int(shape.template_family), "wall_modules_v39": shape.get("wall_modules_v39", []),
			"modular_walls_v39": bool(shape.get("modular_walls_v39", false))})
	# Confirm the complete footprint, not just a minimum center distance.
	for i in range(caves.size()):
		var a: Dictionary = caves[i]
		for j in range(i + 1, caves.size()):
			var b: Dictionary = caves[j]
			if a.position.distance_to(b.position) < float(a.bound_radius) + float(b.bound_radius) + cave_clearance(biome):
				return {}
	var possible: Array[Dictionary] = []
	for i in range(caves.size()):
		for j in range(i + 1, caves.size()):
			possible.append({"a": i, "b": j, "distance": caves[i].position.distance_squared_to(caves[j].position)})
	possible.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.distance) < float(b.distance))
	var parent: Array[int] = []
	for i in range(caves.size()):
		parent.append(i)
	var corridors: Array[Dictionary] = []
	# First build a non-crossing spanning tree; connectivity always wins over loops.
	for candidate in possible:
		var a := int(candidate.a)
		var b := int(candidate.b)
		var parent_a := _component(parent, a)
		var parent_b := _component(parent, b)
		if parent_a == parent_b:
			continue
		var route: Dictionary = _route_between(seed_value, a, b, caves, corridors, style)
		if route.is_empty():
			continue
		route.id = corridors.size()
		corridors.append(route)
		parent[parent_a] = parent_b
		if corridors.size() == caves.size() - 1:
			break

	for i in range(1, parent.size()):
		if _component(parent, 0) != _component(parent, i):
			return {}
	# V165: objectiu de 3-6 circuits extra, sempre amb el mateix
	# control d'espai lliure que les connexions del tronc principal.
	var extras := 0
	for candidate in possible:
		if extras >= 6:
			break
		if float(candidate.distance) > 690.0 * 690.0:
			break
		var a := int(candidate.a)
		var b := int(candidate.b)
		var present := false
		for corridor in corridors:
			if (int(corridor.a) == a and int(corridor.b) == b) or (int(corridor.a) == b and int(corridor.b) == a):
				present = true
				break
		if present:
			continue
		var extra_route: Dictionary = _route_between(seed_value, a, b, caves, corridors, style)
		if not extra_route.is_empty():
			extra_route.id = corridors.size()
			corridors.append(extra_route)
			extras += 1

	# V170: xarxa completament procedural. No assignem PNG ni graus d'art.
	return {"caves": caves, "corridors": corridors, "entry": root}

static func _component(parent: Array[int], point: int) -> int:
	var current := point
	while parent[current] != current:
		current = parent[current]
	return current

static func _route_between(seed_value: int, a: int, b: int, caves: Array[Dictionary], existing: Array[Dictionary], style: Array) -> Dictionary:
	# Primer prioritzem corbes suaus d'aspecte natural. La ruta recta
	# queda com a últim recurs per no desconnectar sales si totes les
	# alternatives corbes xoquen amb altres galeries o amb les parets.
	for bias in [0.60, -0.60, 0.38, -0.38, 0.85, -0.85, 0.22, -0.22, 1.0, -1.0, 0.0]:
		var route := _make_corridor(seed_value, existing.size(), a, b, caves, style, bias)
		if _gallery_clear(route, caves, existing):
			return route
	return {}

static func _gallery_outer_samples(route: Dictionary, caves: Array[Dictionary]) -> PackedVector2Array:
	var points: PackedVector2Array = route.points
	var a: Dictionary = caves[int(route.a)]
	var b: Dictionary = caves[int(route.b)]
	var output := PackedVector2Array()
	for i in range(points.size() - 1):
		var segment_length := points[i].distance_to(points[i + 1])
		var steps := maxi(1, ceili(segment_length / GALLERY_SAMPLE_STEP))
		for step in range(steps + 1):
			var p := points[i].lerp(points[i + 1], float(step) / float(steps))
			# Gallery interiors are allowed to meet within a shared room only.
			if Geometry2D.is_point_in_polygon(p - a.position, a.contour) or Geometry2D.is_point_in_polygon(p - b.position, b.contour):
				continue
			output.append(p)
	return output

static func _gallery_clear(route: Dictionary, caves: Array[Dictionary], existing: Array[Dictionary]) -> bool:
	var samples := _gallery_outer_samples(route, caves)
	if samples.is_empty():
		return false
	var buffer: float = float(route.width) * 0.5 + GALLERY_CLEARANCE
	for p in samples:
		if p.x < buffer or p.y < buffer or p.x > WORLD_RECT.size.x - buffer or p.y > WORLD_RECT.size.y - buffer:
			return false
		for cave in caves:
			var id: int = int(cave.id)
			if id == int(route.a) or id == int(route.b):
				continue
			if p.distance_to(cave.position) < float(cave.bound_radius) + buffer:
				return false
	for other in existing:
		var clearance: float = (float(route.width) + float(other.width)) * 0.5 + GALLERY_CLEARANCE
		# Fast conservative bounding-box rejection before testing all samples.
		var other_points: PackedVector2Array = other.points
		var route_points: PackedVector2Array = route.points
		var candidate_bounds := Rect2(route_points[0], Vector2.ZERO)
		for point in route_points:
			candidate_bounds = candidate_bounds.expand(point)
		var older_bounds := Rect2(other_points[0], Vector2.ZERO)
		for point in other_points:
			older_bounds = older_bounds.expand(point)
		if not candidate_bounds.grow(clearance).intersects(older_bounds, true):
			continue
		var other_samples := _gallery_outer_samples(other, caves)
		# Samples inside either endpoint room have already been removed.
		# Therefore ANY close pair outside room walls is forbidden, including
		# two galleries leaving the same cave almost side-by-side.
		for p in samples:
			for q in other_samples:
				if p.distance_to(q) < clearance:
					return false
	return true

static func _has_edge(edges: Array[Vector2i], a: int, b: int) -> bool:
	for edge in edges:
		if (edge.x == a and edge.y == b) or (edge.x == b and edge.y == a):
			return true
	return false

static func _fallback(seed_value: int) -> Dictionary:
	var caves: Array[Dictionary] = []
	var edges: Array[Dictionary] = []
	for i in range(CAVE_COUNT):
		var p := Vector2(150 + float(i % 5) * 430, 180 + float(i / 5) * 350)
		var fallback_rng := RandomNumberGenerator.new()
		fallback_rng.seed = _seed_for(seed_value, "fallback_room", i)
		var template_id: int = _room_template_id(seed_value, i, 1)
		var radius: float = (90.0 if i == 0 else 65.0) * 0.86
		var contour: PackedVector2Array = _v39_modular_room_contour(template_id, radius)
		caves.append({"id": i, "position": p, "radius": radius, "contour": contour, "size_class": 2 if i == 0 else 1,
			"template_id": template_id, "template_family": template_id / 63,
			"wall_modules_v39": _v39_wall_modules(contour), "modular_walls_v39": true})
		if i > 0:
			var previous := i - 1 if i % 5 != 0 else i - 5
			edges.append(_make_corridor(seed_value, edges.size(), previous, i, caves))
	var obstacles := _build_obstacles(seed_value, caves, edges)
	var masks := _build_masks(caves, edges, obstacles)
	return {"seed": seed_value, "version": GENERATOR_VERSION, "caves": caves, "corridors": edges, "obstacles": obstacles, "entry": 0, "attempts": 12000, "fallback": true, "cell_size": CELL_SIZE, "grid_size": GRID_SIZE, "terrain_mask": masks.terrain, "walkable_mask": masks.walkable}

static func _make_corridor(seed_value: int, corridor_id: int, cave_a_id: int, cave_b_id: int, caves: Array[Dictionary], style: Array = [], bend_bias: float = 1.0) -> Dictionary:
	var cave_a: Dictionary = caves[cave_a_id]
	var cave_b: Dictionary = caves[cave_b_id]
	var start: Vector2 = cave_a.position
	var finish: Vector2 = cave_b.position
	var travel := finish - start
	var perpendicular := travel.orthogonal().normalized()
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed_for(seed_value, "corridor_geometry", corridor_id)
	var corridor_template: int = posmod(_seed_for(seed_value, "gallery_library", corridor_id * 97 + cave_a_id * 11 + cave_b_id), GALLERY_TEMPLATE_COUNT)
	var gallery_family: int = corridor_template / 25
	var variant: int = corridor_template % 25
	# V41: 10 formes d'ample/corba, repetibles al llarg de 150 llavors.
	var art_shape_id: int = corridor_template % 10
	var bend_amplitude: float = [0.02, 0.04, 0.10, 0.18, 0.29, 0.36, 0.22, 0.12, 0.31, 0.08][art_shape_id]
	var bend: float = clampf(travel.length() * bend_amplitude * (0.85 + float(variant % 5) * 0.08), 14.0, 225.0) * (-1.0 if variant % 2 == 0 else 1.0)
	var secondary_limit: float = minf(125.0, travel.length() * 0.16)
	var secondary_bend: float = rng.randf_range(-secondary_limit, secondary_limit)
	if art_shape_id in [1, 5]:
		secondary_bend *= 0.2
	if gallery_family == 0:
		secondary_bend *= 0.15
	elif gallery_family == 3:
		secondary_bend = -bend * 0.45
	elif gallery_family == 4:
		secondary_bend = bend * 0.52
	if not style.is_empty():
		bend *= float(style[2])
		secondary_bend *= float(style[2])
	var margin := 52.0
	var control_a := start + travel * 0.28 + perpendicular * bend * bend_bias
	var control_b := start + travel * 0.72 + perpendicular * (bend * 0.20 + secondary_bend) * bend_bias
	control_a.x = clampf(control_a.x, margin, WORLD_RECT.size.x - margin)
	control_a.y = clampf(control_a.y, margin, WORLD_RECT.size.y - margin)
	control_b.x = clampf(control_b.x, margin, WORLD_RECT.size.x - margin)
	control_b.y = clampf(control_b.y, margin, WORLD_RECT.size.y - margin)
	var points := PackedVector2Array()
	var steps := 16
	for step in range(steps + 1):
		var t := float(step) / float(steps)
		var inverse := 1.0 - t
		var point := inverse * inverse * inverse * start + 3.0 * inverse * inverse * t * control_a + 3.0 * inverse * t * t * control_b + t * t * t * finish
		points.append(point)
	var exit_a := _route_exit(cave_a, points, false)
	var exit_b := _route_exit(cave_b, points, true)
	var size_bias := (float(cave_a.size_class) + float(cave_b.size_class)) * 0.5
	var width_profile: Array[float] = [0.75, 1.0, 1.22, 0.85, 1.48, 0.92, 1.16, 1.65, 1.05, 1.33]
	var width: float = rng.randf_range(24.0 + size_bias * 3.0, 36.0 + size_bias * 6.0) * width_profile[art_shape_id]
	if not style.is_empty():
		width *= float(style[3])
	return {"id": corridor_id, "a": cave_a_id, "b": cave_b_id, "points": points, "exit_a": exit_a.position, "exit_b": exit_b.position, "direction_a": exit_a.direction, "direction_b": exit_b.direction, "width": width, "template_id": corridor_template, "gallery_family": gallery_family, "door_a": {"position": exit_a.position, "direction": exit_a.direction, "width": width}, "door_b": {"position": exit_b.position, "direction": exit_b.direction, "width": width}}

static func _build_obstacles(seed_value: int, caves: Array[Dictionary], corridors: Array[Dictionary]) -> Array[Dictionary]:
	var obstacles: Array[Dictionary] = []
	for cave in caves:
		var rng := RandomNumberGenerator.new()
		rng.seed = _seed_for(seed_value, "obstacle", cave.id)
		var center: Vector2 = cave.position
		var contour: PackedVector2Array = cave.contour
		var placed := false
		for attempt in range(16):
			var angle := rng.randf_range(0.0, TAU)
			var distance: float = cave.radius * rng.randf_range(0.34, 0.48)
			var candidate := center + Vector2(cos(angle), sin(angle)) * distance
			if not Geometry2D.is_point_in_polygon(candidate - center, contour):
				continue
			var clear := true
			for corridor in corridors:
				var points: PackedVector2Array = corridor.points
				for segment in range(points.size() - 1):
					if Geometry2D.get_closest_point_to_segment(candidate, points[segment], points[segment + 1]).distance_to(candidate) < 31.0:
						clear = false
						break
				if not clear:
					break
			if clear:
				obstacles.append({"id": obstacles.size(), "cave_id": cave.id, "position": candidate, "radius": 12.0 + rng.randf_range(0.0, 5.0)})
				placed = true
				break
		if not placed:
			continue
	return obstacles

static func _exit_position(cave: Dictionary, direction: Vector2) -> Vector2:
	var center: Vector2 = cave.position
	var contour: PackedVector2Array = cave.contour
	var last_inside := center
	var max_distance: float = cave.radius * 1.6
	var steps := ceili(max_distance * 2.0)
	for step in range(1, steps + 1):
		var candidate := center + direction * (float(step) * 0.5)
		if not Geometry2D.is_point_in_polygon(candidate - center, contour):
			break
		last_inside = candidate
	return last_inside

static func _route_exit(cave: Dictionary, route: PackedVector2Array, reverse: bool) -> Dictionary:
	var previous: Vector2 = route[route.size() - 1] if reverse else route[0]
	var last_inside := previous
	for step_index in range(1, route.size()):
		var next: Vector2 = route[route.size() - 1 - step_index] if reverse else route[step_index]
		var direction := (next - previous).normalized()
		var steps := maxi(1, ceili(previous.distance_to(next) * 2.0))
		for sample in range(1, steps + 1):
			var candidate := previous.lerp(next, float(sample) / float(steps))
			if not Geometry2D.is_point_in_polygon(candidate - cave.position, cave.contour):
				return {"position": last_inside, "direction": direction}
			last_inside = candidate
		previous = next
	var fallback_direction: Vector2 = (route[route.size() - 2] - route[route.size() - 1]).normalized() if reverse else (route[1] - route[0]).normalized()
	return {"position": _exit_position(cave, fallback_direction), "direction": fallback_direction}

static func gallery_width_at(corridor: Dictionary, point: Vector2) -> float:
	if not corridor.has("width_a") and not corridor.has("width_b"):
		return float(corridor.width)
	var route: PackedVector2Array = corridor.points
	var total := 0.0
	var along := 0.0
	var best_along := 0.0
	var nearest := INF
	for i in range(route.size()-1):
		var length := route[i].distance_to(route[i+1])
		var closest := Geometry2D.get_closest_point_to_segment(point,route[i],route[i+1])
		var distance := point.distance_squared_to(closest)
		if distance < nearest:
			nearest = distance
			best_along = along+route[i].distance_to(closest)
		along += length
		total += length
	var t := smoothstep(0.0,1.0,best_along/maxf(0.001,total))
	return lerpf(float(corridor.get("width_a",corridor.width)),float(corridor.get("width_b",corridor.width)),t)

static func _build_masks(caves: Array[Dictionary], corridors: Array[Dictionary], obstacles: Array[Dictionary]) -> Dictionary:
	var mask := PackedByteArray()
	mask.resize(GRID_SIZE.x * GRID_SIZE.y)
	mask.fill(0)
	for cave in caves:
		var center: Vector2 = cave.position
		var contour: PackedVector2Array = cave.contour
		var radius: float = cave.radius * 1.35
		# Biome contours may extend beyond the original radial envelope.
		for vertex in contour: radius=maxf(radius,vertex.length()+CELL_SIZE)
		var min_x := maxi(0, floori((center.x - radius) / CELL_SIZE))
		var max_x := mini(GRID_SIZE.x - 1, ceili((center.x + radius) / CELL_SIZE))
		var min_y := maxi(0, floori((center.y - radius) / CELL_SIZE))
		var max_y := mini(GRID_SIZE.y - 1, ceili((center.y + radius) / CELL_SIZE))
		for y in range(min_y, max_y + 1):
			for x in range(min_x, max_x + 1):
				var point := Vector2((float(x) + 0.5) * CELL_SIZE, (float(y) + 0.5) * CELL_SIZE) - center
				if Geometry2D.is_point_in_polygon(point, contour):
					mask[y * GRID_SIZE.x + x] = 1
	for corridor in corridors:
		var points: PackedVector2Array = corridor.points
		var radius_cells := int(ceil(float(corridor.width) * 0.5 / CELL_SIZE))
		for segment in range(points.size() - 1):
			var start: Vector2 = points[segment]
			var finish: Vector2 = points[segment + 1]
			var steps := maxi(1, ceili(start.distance_to(finish) / (CELL_SIZE * 0.45)))
			for step in range(steps + 1):
				var world_point := start.lerp(finish, float(step) / float(steps))
				radius_cells = ceili(gallery_width_at(corridor,world_point)*0.5/CELL_SIZE)
				var cell := Vector2i(floori(world_point.x / CELL_SIZE), floori(world_point.y / CELL_SIZE))
				for oy in range(-radius_cells, radius_cells + 1):
					for ox in range(-radius_cells, radius_cells + 1):
						if Vector2(ox, oy).length() > float(radius_cells) + 0.15:
							continue
						var x := cell.x + ox
						var y := cell.y + oy
						if x >= 0 and x < GRID_SIZE.x and y >= 0 and y < GRID_SIZE.y:
							mask[y * GRID_SIZE.x + x] = 1
	_prune_isolated_cells(mask)
	var terrain_mask := mask.duplicate()
	var obstacle_index := 0
	while obstacle_index < obstacles.size():
		var obstacle: Dictionary = obstacles[obstacle_index]
		var center: Vector2 = obstacle.position
		var radius: float = obstacle.radius
		var min_x := maxi(0, floori((center.x - radius) / CELL_SIZE))
		var max_x := mini(GRID_SIZE.x - 1, ceili((center.x + radius) / CELL_SIZE))
		var min_y := maxi(0, floori((center.y - radius) / CELL_SIZE))
		var max_y := mini(GRID_SIZE.y - 1, ceili((center.y + radius) / CELL_SIZE))
		var changed_cells: Array[int] = []
		for y in range(min_y, max_y + 1):
			for x in range(min_x, max_x + 1):
				var point := Vector2((float(x) + 0.5) * CELL_SIZE, (float(y) + 0.5) * CELL_SIZE)
				var cell_index := y * GRID_SIZE.x + x
				if point.distance_to(center) <= radius and mask[cell_index] == 1:
					mask[cell_index] = 0
					changed_cells.append(cell_index)
		if not _mask_is_connected(mask):
			for cell_index in changed_cells:
				mask[cell_index] = 1
			obstacles.remove_at(obstacle_index)
		else:
			obstacle_index += 1
	return {"terrain": terrain_mask, "walkable": mask}

static func _add_occasional_ravines(seed_value: int, entry_id: int, caves: Array[Dictionary], corridors: Array[Dictionary], obstacles: Array[Dictionary], masks: Dictionary, oxidized: bool, ensure_one: bool = false) -> Array[Dictionary]:
	# Petites esquerdes profundes dins de sales amples; mai no trenquen la xarxa.
	var result: Array[Dictionary] = []
	var mask: PackedByteArray = masks.walkable.duplicate()
	for cave in caves:
		# La sala de la base sempre queda lliure per al taller i l'ascensor.
		if int(cave.id) == entry_id:
			continue
		if int(cave.size_class) == 0 and not ensure_one:
			continue
		var rng := RandomNumberGenerator.new()
		rng.seed = _seed_for(seed_value, "barranc_v1", int(cave.id))
		var room_chance: float = 0.42 if int(cave.size_class) == 2 else 0.18
		if oxidized:
			room_chance = 0.75 if int(cave.size_class) == 2 else 0.45
		if rng.randf() > room_chance and not ensure_one:
			continue
		for attempt in range(40 if oxidized else 20):
			var angle: float = rng.randf_range(0.0, TAU)
			var tangent: Vector2 = Vector2.from_angle(angle)
			var normal: Vector2 = Vector2(-tangent.y, tangent.x)
			var offset: Vector2 = Vector2.from_angle(rng.randf_range(0.0, TAU)) * float(cave.radius) * rng.randf_range(0.31, 0.52)
			var center: Vector2 = cave.position + offset
			var half_length: float = rng.randf_range(13.0, 23.0)
			var half_width: float = rng.randf_range(3.5, 6.0)
			if oxidized and int(cave.size_class) == 1:
				half_length *= 0.78
			if ensure_one:
				half_length = minf(half_length, 12.0)
			var polygon := PackedVector2Array([
				center - tangent * half_length - normal * half_width,
				center - tangent * half_length * 0.42 - normal * half_width * 1.15,
				center + tangent * half_length * 0.36 - normal * half_width * 0.85,
				center + tangent * half_length - normal * half_width * 0.65,
				center + tangent * half_length + normal * half_width,
				center + tangent * half_length * 0.28 + normal * half_width * 1.25,
				center - tangent * half_length * 0.40 + normal * half_width,
				center - tangent * half_length - normal * half_width * 0.65])
			var safe: bool = _room_feature_footprint_fits(cave, polygon, 12.0 if ensure_one else 22.0)
			if not safe:
				continue
			for obstacle in obstacles:
				if center.distance_to(obstacle.position) < half_length + float(obstacle.radius) + 7.0:
					safe = false
					break
			if not safe:
				continue
			for corridor in corridors:
				var route: PackedVector2Array = corridor.points
				for i in range(route.size() - 1):
					if Geometry2D.get_closest_point_to_segment(center, route[i], route[i + 1]).distance_to(center) < half_length + (10.0 if ensure_one else 22.0):
						safe = false
						break
				if not safe:
					break
			if not safe:
				continue
			var bounds: Rect2 = Rect2(polygon[0], Vector2.ZERO)
			for vertex in polygon:
				bounds = bounds.expand(vertex)
			var changed: Array[int] = []
			for y in range(maxi(0, floori(bounds.position.y / CELL_SIZE)), mini(GRID_SIZE.y, ceili(bounds.end.y / CELL_SIZE) + 1)):
				for x in range(maxi(0, floori(bounds.position.x / CELL_SIZE)), mini(GRID_SIZE.x, ceili(bounds.end.x / CELL_SIZE) + 1)):
					var point: Vector2 = Vector2((float(x) + 0.5) * CELL_SIZE, (float(y) + 0.5) * CELL_SIZE)
					var index: int = y * GRID_SIZE.x + x
					if mask[index] == 1 and Geometry2D.is_point_in_polygon(point, polygon):
						mask[index] = 0
						changed.append(index)
			if changed.size() < 2 or not _mask_is_connected(mask):
				for index in changed:
					mask[index] = 1
				continue
			result.append({"cave_id": cave.id, "position": center, "polygon": polygon})
			break
		if ensure_one and not result.is_empty():
			break
	masks["walkable"] = mask
	return result

static func _room_feature_footprint_fits(cave: Dictionary, footprint: PackedVector2Array, center_margin: float) -> bool:
	# Check the full visible polygon, including intermediate edge samples; vertices
	# alone can falsely fit across the concave bite of an irregular room.
	for index in range(footprint.size()):
		var a: Vector2 = footprint[index]
		var b: Vector2 = footprint[(index + 1) % footprint.size()]
		var samples: int = maxi(1, ceili(a.distance_to(b) / 5.0))
		for sample in range(samples + 1):
			var point: Vector2 = a.lerp(b, float(sample) / float(samples))
			if not Geometry2D.is_point_in_polygon(point - cave.position, cave.contour):
				return false
			if point.distance_to(cave.position) < center_margin:
				return false
	return true

static func _prune_isolated_cells(mask: PackedByteArray) -> void:
	var isolated: Array[int] = []
	for y in range(GRID_SIZE.y):
		for x in range(GRID_SIZE.x):
			var index := y * GRID_SIZE.x + x
			if mask[index] == 0:
				continue
			var neighbors := 0
			if x > 0 and mask[index - 1] == 1: neighbors += 1
			if x + 1 < GRID_SIZE.x and mask[index + 1] == 1: neighbors += 1
			if y > 0 and mask[index - GRID_SIZE.x] == 1: neighbors += 1
			if y + 1 < GRID_SIZE.y and mask[index + GRID_SIZE.x] == 1: neighbors += 1
			if neighbors == 0:
				isolated.append(index)
	for index in isolated:
		mask[index] = 0

static func _mask_is_connected(mask: PackedByteArray) -> bool:
	var start := -1
	var walkable_count := 0
	for index in range(mask.size()):
		if mask[index] == 1:
			walkable_count += 1
			if start < 0:
				start = index
	if start < 0:
		return false
	var visited := PackedByteArray()
	visited.resize(mask.size())
	visited.fill(0)
	visited[start] = 1
	var queue: Array[int] = [start]
	var head := 0
	var directions: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]
	while head < queue.size():
		var current: int = queue[head]
		head += 1
		var cell := Vector2i(current % GRID_SIZE.x, current / GRID_SIZE.x)
		for direction in directions:
			var next := cell + direction
			if next.x < 0 or next.x >= GRID_SIZE.x or next.y < 0 or next.y >= GRID_SIZE.y:
				continue
			var next_index := next.y * GRID_SIZE.x + next.x
			if mask[next_index] == 1 and visited[next_index] == 0:
				visited[next_index] = 1
				queue.append(next_index)
	return queue.size() == walkable_count

# V48 — Single spatial contract for artwork, movement and galleries.
# Does not modify the layout order: rooms first, galleries afterwards.
static func _v48_bind_art_footprints(seed_value: int, caves: Array[Dictionary], corridors: Array[Dictionary]) -> void:
	var file := FileAccess.open(V48_ART_LAYOUT_PATH, FileAccess.READ)
	if file == null:
		push_error("V48 missing artwork floor geometry")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var shape_by_id: Dictionary = {}
	for entry in parsed.get("rooms", []):
		shape_by_id[int(entry.id)] = entry
	var degree: Array[int] = []
	for cave in caves:
		degree.append(0)
	for gallery in corridors:
		degree[int(gallery.a)] += 1
		degree[int(gallery.b)] += 1
	for cave in caves:
		var options: Array[int] = []
		for key in V48_ROOM_SOCKETS.keys():
			if V48_ROOM_SOCKETS[key].size() == degree[int(cave.id)]:
				options.append(int(key))
		options.sort()
		if options.is_empty():
			push_warning("V48: no illustrated room with %d sockets" % degree[int(cave.id)])
			continue
		var art_id: int = options[posmod(_seed_for(seed_value, "v48_room", int(cave.id)), options.size())]
		cave["art_room_id"] = art_id
		var shape: Dictionary = shape_by_id.get(art_id, {})
		if shape.is_empty():
			continue
		var source_size := Vector2(float(shape.width), float(shape.height))
		var art_scale: float = maxf(90.0, float(cave.radius) * 1.85) / maxf(source_size.x, source_size.y)
		cave["art_scale"] = art_scale
		var floor := PackedVector2Array()
		for uv in shape.floor:
			floor.append(_v48_uv_world(cave, Vector2(float(uv[0]),float(uv[1]))) - cave.position)
		cave["contour"] = floor
		# Bounding region updated for collision/reveal sampling.
		var max_dist: float = 0.0
		for vertex in floor:
			max_dist = maxf(max_dist, vertex.length())
		cave["radius"] = maxf(float(cave.radius), max_dist * 0.87)
	# Assign unique actual sprite mouths to the graph edges (nearest orientation).
	var used: Dictionary = {}
	for gallery in corridors:
		var a: Dictionary = caves[int(gallery.a)]
		var b: Dictionary = caves[int(gallery.b)]
		if not a.has("art_room_id") or not b.has("art_room_id"):
			continue
		var start: Vector2 = _v48_best_socket(a, b.position, used)
		var finish: Vector2 = _v48_best_socket(b, a.position, used)
		# V60 fallback: discard the old route's arbitrary interior turns.
		# Its endpoints referred to the PRE-art room positions and could
		# make the player leave via a different illustrated doorway.
		# The terrain mask is rebuilt from this explicit mouth-to-mouth route.
		var new_route := PackedVector2Array([a.position, start, finish, b.position])
		gallery["points"] = new_route
		gallery["exit_a"] = start
		gallery["exit_b"] = finish
		# V62: la direccio de cada boca surt de la seva propia sala.
		var outward_a: Vector2 = (start - a.position).normalized()
		var outward_b: Vector2 = (finish - b.position).normalized()
		gallery["direction_a"] = outward_a
		gallery["direction_b"] = outward_b
		gallery["door_a"] = {"position":start,"direction":outward_a,"width":gallery.width}
		gallery["door_b"] = {"position":finish,"direction":outward_b,"width":gallery.width}
		gallery["v62_mouth_bound"] = true
	# V54 invariant: each visible sprite mouth belongs to exactly one
	# graph edge. The V48 room is selected by its exact node degree.
	for cave in caves:
		var socket_count: int = V48_ROOM_SOCKETS[int(cave.art_room_id)].size()
		var connected_count: int = 0
		for corridor in corridors:
			if int(corridor.a) == int(cave.id) or int(corridor.b) == int(cave.id):
				connected_count += 1
		if socket_count != connected_count:
			push_error("V54: sprite mouths and corridors differ in cave %d: %d / %d" % [int(cave.id), socket_count, connected_count])

static func _v48_uv_world(cave: Dictionary, uv: Vector2) -> Vector2:
	var scale: float = float(cave.get("art_scale", 0.12))
	var shape_size := Vector2(1254.0,1254.0)
	var id: int = int(cave.get("art_room_id", 1))
	var path := "res://assets/rooms/oxidized_v40/room_%02d.png" % id
	var texture: Texture2D = load(path) as Texture2D
	if texture != null:
		shape_size = texture.get_size()
	var relative := (uv-Vector2(0.5,0.5))*shape_size*scale
	return cave.position + Vector2(relative.x, relative.y / V48_ISO_RATIO)

static func _v48_best_socket(cave: Dictionary, target: Vector2, used: Dictionary) -> Vector2:
	var id: int = int(cave.art_room_id)
	var closest: Vector2 = cave.position
	var distance := INF
	var best_index := -1
	var sockets: Array = V48_ROOM_SOCKETS[id]
	for j in range(sockets.size()):
		if used.has("%d/%d" % [int(cave.id),j]):
			continue
		var point: Vector2 = _v48_uv_world(cave,Vector2(float(sockets[j][0]),float(sockets[j][1])))
		var score: float = point.distance_squared_to(target)
		if score < distance:
			distance = score
			closest = point
			best_index = j
	if best_index >= 0:
		used["%d/%d" % [int(cave.id),best_index]] = true
	return closest



# V122: Un sol contracte. Els models defineixen les boques reals, el generador
# col·loca cada sala per encaixar dues boques i la classe F2 crea el cami.
# No utilitza PNG antics de galeria ni reinterpreta els centres amb sockets radials.
const V122_MOUTH_OUTWARD := {
	18: [Vector2(0.80, -0.60)],
	4: [Vector2(0.80, -0.60), Vector2(-0.87, 0.49)],
	1: [Vector2(0.80, -0.60), Vector2(0.83, -0.55), Vector2(-0.87, -0.49)],
	# Posterior ↗, dreta ↗, superior-esquerra ↖, inferior-esquerra ↙.
	# Sense la falsa boca inferior-dreta de versions anteriors.
	6: [Vector2(0.80, -0.60), Vector2(0.83, -0.55), Vector2(-0.87, -0.49), Vector2(-0.87, -0.49)]
}

# Regla general V143: si una boca està dibuixada igual, fa servir la mateixa
# direcció visual encara que pertanyi a una sala diferent (3 o 4 boques).
# La classificació surt de la posició UV real de la boca dins del PNG.
static func _v143_mouth_visual_normal(model: int, socket_index: int) -> Vector2:
	if not V48_ROOM_SOCKETS.has(model):
		return Vector2(0.80, -0.60)
	var sockets: Array = V48_ROOM_SOCKETS[model]
	if socket_index < 0 or socket_index >= sockets.size():
		return Vector2(0.80, -0.60)
	var uv_data: Array = sockets[socket_index]
	var uv := Vector2(float(uv_data[0]), float(uv_data[1]))
	# Esquerra baixa → ↙
	if uv.x <= 0.24 and uv.y >= 0.56:
		return Vector2(-0.87, -0.49)
	# Esquerra / superior → ↖
	if uv.x <= 0.34:
		return Vector2(-0.87, -0.49)
	# Dreta lateral → ↗
	if uv.x >= 0.78 and uv.y >= 0.40:
		return Vector2(0.83, -0.55)
	# Boca posterior / superior central → ↗
	return Vector2(0.80, -0.60)
const V122_MODEL_BY_DEGREE := {1:18, 2:4, 3:1, 4:6}

static func _v122_socket(cave: Dictionary, socket_index: int) -> Dictionary:
	var model: int = int(cave.art_room_id)
	var uv_data: Array = V48_ROOM_SOCKETS[model][socket_index]
	var center: Vector2 = _v48_uv_world(cave, Vector2(float(uv_data[0]), float(uv_data[1])))
	var visual_normal: Vector2 = _v143_mouth_visual_normal(model, socket_index)
	# El vector F2 es visual; al món normal Y esta estirat / 0.57.
	var outward: Vector2 = Vector2(visual_normal.x,visual_normal.y/V48_ISO_RATIO).normalized()
	return {"position":center, "outward":outward, "width":19.0, "room_index":int(cave.id)}

static func _v122_incremental(seed_value: int, count: int, retry: int, progress: Callable = Callable()) -> Dictionary:
	# Arbre procedimental connectat. Les 20 posicions tenen un corredor
	# lliure entre veines, i el graf determina les boques del PNG escollit.
	if count != 20:
		return {}
	var file: FileAccess = FileAccess.open(V48_ART_LAYOUT_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	var shapes: Dictionary = {}
	var scales: Dictionary = {}
	for entry in parsed.rooms:
		var art_id: int = int(entry.id)
		if not V122_MOUTH_OUTWARD.has(art_id):
			continue
		shapes[art_id] = entry
		scales[art_id] = 145.0 / maxf(float(entry.width),float(entry.height))
	for model in V122_MODEL_BY_DEGREE.values():
		if not shapes.has(model):
			return {}
	# V124, fase 1: col.locar TOTES les sales sense cap galeria.
	# Mostreig de posicions aleatories, amb separacio minima entre centres.
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed_for(seed_value, "v124_rooms_first", retry)
	var centers: Array[Vector2] = []
	var placement_tries: int = 0
	while centers.size() < count and placement_tries < 16000:
		placement_tries += 1
		var candidate := Vector2(rng.randf_range(210.0, 1990.0), rng.randf_range(190.0, 1310.0))
		var separated: bool = true
		for old in centers:
			if candidate.distance_to(old) < 255.0:
				separated = false
				break
		if separated:
			centers.append(candidate)
	if centers.size() != count:
		return {}
	if progress.is_valid():
		progress.call(4.0 + float(retry) * 10.25 + 1.0, "Intent %d/8 · 20 sales col·locades · assignant boques" % (retry + 1))
	# V131: 3 sales d'una boca, 4 de dues, 7 de tres i 6 de quatre.
	# 56 boques = 28 galeries. Primer es genera una xarxa connectada
	# de 19 connexions i despres s'hi afegeixen 9 rutes alternatives.
	var root_grid: int = 0
	var best_center_distance: float = INF
	for i in range(centers.size()):
		var distance_to_middle: float = centers[i].distance_squared_to(Vector2(1100.0, 750.0))
		if distance_to_middle < best_center_distance:
			best_center_distance = distance_to_middle
			root_grid = i
	# V145: els models son un cataleg de capacitats; la xarxa es crea
	# progressivament, sense fixar per endavant les 19 parelles de sales.
	var ranked: Array[int] = []
	for i in range(20):
		ranked.append(i)
	ranked.sort_custom(func(a: int, b: int) -> bool:
		return centers[a].distance_squared_to(Vector2(1100.0, 750.0)) < centers[b].distance_squared_to(Vector2(1100.0, 750.0)))
	var target: Dictionary = {}
	for i in range(20):
		target[ranked[i]] = 4 if i < 6 else (3 if i < 13 else (2 if i < 17 else 1))
	var order: Array[int] = [root_grid]
	for i in range(20):
		if i != root_grid:
			order.append(i)
	var caves: Array[Dictionary] = []
	for i in range(20):
		var node: int = order[i]
		var model: int = int(V122_MODEL_BY_DEGREE[int(target[node])])
		caves.append(_v49_make_room(seed_value, i, model, centers[node], shapes, scales))
	var room_masks: Array[Dictionary] = []
	var images: Dictionary = {}
	for cave in caves:
		var model: int = int(cave.art_room_id)
		if not images.has(model):
			var tex: Texture2D = load("res://assets/rooms/oxidized_v40/room_%02d.png" % model) as Texture2D
			if tex == null:
				return {}
			images[model] = tex.get_image()
		room_masks.append({"room_index":int(cave.id), "center":cave.position,
			"image":images[model], "image_center":Vector2(images[model].get_size()) * 0.5,
			"scale":float(cave.art_scale), "iso_ratio":V48_ISO_RATIO,
			"mirror_x":false,"v122":true})
	var built: Dictionary = _v145_build_backbone(seed_value, caves, room_masks, shapes, scales, rng, retry, progress)
	if built.is_empty():
		return {}
	var galleries: Array[Dictionary] = built["galleries"]
	var graph_edges: Array[Vector2i] = built["edges"]
	var used_sockets: Dictionary = built["used"]
	# El graf opcional conserva els indices de les sales en ordre intern.
	order.clear()
	for i in range(20):
		order.append(i)
	centers.clear()
	for cave in caves:
		centers.append(cave.position)
	if progress.is_valid():
		progress.call(4.0 + float(retry) * 10.25 + 8.0, "19/19 galeries necessàries · comprovant rutes alternatives")

	# V147: completar les connexions entre veines ABANS de segellar boques.
	# Una parella de sales pot no tenir una linia recta lliure, pero SI una
	# galeria corbada valida. Nomes el planificador F2 pot rebutjar la ruta.
	# Les 19 connexions de la xarxa principal es mantenen intactes.
	var optional_attempts: int = 0
	var optional_successes: int = 0
	var rejected_pairs: Dictionary = {}
	const V147_MAX_OPTIONAL_PAIR_TESTS := 30
	const V147_MAX_SOCKET_CHOICES := 4
	while galleries.size() < 28 and optional_attempts < V147_MAX_OPTIONAL_PAIR_TESTS:
		var possible: Array[Dictionary] = []
		for i in range(20):
			var model_i: int = int(caves[i].art_room_id)
			var free_i: int = V122_MOUTH_OUTWARD[model_i].size() - used_sockets[i].size()
			if free_i <= 0:
				continue
			for j in range(i + 1, 20):
				var pair_key: String = "%d/%d" % [i, j]
				if rejected_pairs.has(pair_key) or not _v133_pair_is_new(i, j, galleries):
					continue
				var model_j: int = int(caves[j].art_room_id)
				var free_j: int = V122_MOUTH_OUTWARD[model_j].size() - used_sockets[j].size()
				if free_j <= 0:
					continue
				var distance: float = caves[i].position.distance_to(caves[j].position)
				# Prioritzar les sales properes i les de 3/4 boques amb mes capacitat.
				var preference: float = distance - float(free_i + free_j) * 24.0
				possible.append({"a":i,"b":j,"preference":preference})
		if possible.is_empty():
			break
		possible.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return float(a["preference"]) < float(b["preference"]))
		var candidate: Dictionary = possible[0]
		var a_id: int = int(candidate["a"])
		var b_id: int = int(candidate["b"])
		var model_a: int = int(caves[a_id].art_room_id)
		var model_b: int = int(caves[b_id].art_room_id)
		var towards_b: Vector2 = (caves[b_id].position - caves[a_id].position).normalized()
		var choices: Array[Dictionary] = []
		for socket_a in range(V122_MOUTH_OUTWARD[model_a].size()):
			if used_sockets[a_id].has(socket_a):
				continue
			var normal_a: Vector2 = _v122_socket(caves[a_id], socket_a)["outward"]
			for socket_b in range(V122_MOUTH_OUTWARD[model_b].size()):
				if used_sockets[b_id].has(socket_b):
					continue
				var normal_b: Vector2 = _v122_socket(caves[b_id], socket_b)["outward"]
				var score: float = normal_a.dot(towards_b) - normal_b.dot(towards_b)
				choices.append({"socket_a":socket_a,"socket_b":socket_b,"score":score})
		choices.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return float(a["score"]) > float(b["score"]))
		optional_attempts += 1
		if progress.is_valid() and (optional_attempts == 1 or optional_attempts % 3 == 0):
			progress.call(4.0 + float(retry) * 10.25 + 8.5 + float(optional_attempts) / float(V147_MAX_OPTIONAL_PAIR_TESTS) * 1.3,
				"Connexions entre veines %d/9 · parelles provades %d/%d" % [optional_successes, optional_attempts, V147_MAX_OPTIONAL_PAIR_TESTS])
		var accepted: Dictionary = {}
		for choice in choices.slice(0, mini(V147_MAX_SOCKET_CHOICES, choices.size())):
			accepted = _v133_try_gallery(caves, room_masks, galleries, a_id, b_id,
				int(choice["socket_a"]), int(choice["socket_b"]))
			if not accepted.is_empty():
				break
		if accepted.is_empty():
			# No insistir amb la mateixa parella: buscar altres sales veines.
			rejected_pairs["%d/%d" % [a_id, b_id]] = true
			continue
		accepted["id"] = galleries.size()
		galleries.append(accepted)
		used_sockets[a_id][int(accepted["socket_a"])] = true
		used_sockets[b_id][int(accepted["socket_b"])] = true
		graph_edges.append(Vector2i(a_id, b_id))
		optional_successes += 1

	for cave in caves:
		# Les boques pintades pero no connectades queden inutilitzades.
		# No poden crear galeries fantasma ni comptar com a recorregudes.
		var model: int = int(cave.art_room_id)
		var sealed: Array = []
		for socket_id in range(V122_MOUTH_OUTWARD[model].size()):
			if not used_sockets[int(cave.id)].has(socket_id):
				sealed.append(socket_id)
		cave["sealed_sockets_v133"] = sealed
		# The normal renderer reads v50, so disconnected mouths MUST be shown closed.
		cave["sealed_sockets_v50"] = sealed.duplicate()
		cave["connected_socket_ids_v137"] = used_sockets[int(cave.id)].keys()
	if progress.is_valid():
		progress.call(4.0 + float(retry) * 10.25 + 10.0, "Xarxa connectada: %d sales · %d galeries" % [caves.size(), galleries.size()])
	return {"caves":caves,"corridors":galleries,"attempts":placement_tries,
		"optional_count":galleries.size()-19}

# V145: construir la xarxa de forma incremental. No predeterminar les arestes.
# Cada pas afegeix una sala encara no connectada a la component de la base.
# Si fallen les boques d'una parella, provar altres boques i altres veïns.
# Només si cap candidat es valid, intentar recol.locar una sala pendent.
static func _v145_build_backbone(seed_value: int, caves: Array[Dictionary], room_masks: Array[Dictionary], shapes: Dictionary, scales: Dictionary, rng: RandomNumberGenerator, retry: int, progress: Callable) -> Dictionary:
	var connected: Dictionary = {0:true}
	var used: Dictionary = {}
	for i in range(caves.size()):
		used[i] = {}
	var galleries: Array[Dictionary] = []
	var edges: Array[Vector2i] = []
	var relocation_budget: int = 10
	var attempted_paths: int = 0
	while connected.size() < caves.size():
		var candidates: Array[Dictionary] = []
		var current_centers: Array[Vector2] = []
		for cave in caves:
			current_centers.append(cave.position)
		for a_key in connected.keys():
			var a: int = int(a_key)
			var model_a: int = int(caves[a].art_room_id)
			if used[a].size() >= V48_ROOM_SOCKETS[model_a].size():
				continue
			for b in range(caves.size()):
				if connected.has(b):
					continue
				if not _v131_edge_is_clear(current_centers, a, b, edges):
					continue
				var model_b: int = int(caves[b].art_room_id)
				var towards: Vector2 = (caves[b].position - caves[a].position).normalized()
				var distance: float = caves[a].position.distance_to(caves[b].position)
				for socket_a in range(V48_ROOM_SOCKETS[model_a].size()):
					if used[a].has(socket_a):
						continue
					var outward_a: Vector2 = _v122_socket(caves[a], socket_a)["outward"]
					for socket_b in range(V48_ROOM_SOCKETS[model_b].size()):
						var outward_b: Vector2 = _v122_socket(caves[b], socket_b)["outward"]
						var alignment: float = outward_a.dot(towards) - outward_b.dot(towards)
						var free_a: int = V48_ROOM_SOCKETS[model_a].size() - used[a].size()
						var future_rooms: int = caves.size() - connected.size()
						var leaf_penalty: float = 330.0 if model_b == 18 and future_rooms > 3 else 0.0
						var score: float = distance - alignment * 110.0 - float(free_a - 1) * 24.0 - float(V48_ROOM_SOCKETS[model_b].size() - 1) * 30.0 + leaf_penalty + rng.randf_range(0.0, 12.0)
						candidates.append({"a":a,"b":b,"sa":socket_a,"sb":socket_b,"score":score})
		candidates.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
			return float(x["score"]) < float(y["score"]))
		var accepted: Dictionary = {}
		var chosen_a: int = -1
		var chosen_b: int = -1
		var chosen_sa: int = -1
		var chosen_sb: int = -1
		# Limitar el cost del planificador: provar parelles diferents, no
		# repetir centenars de vegades la mateixa combinacio impossible.
		var tested: int = 0
		var pair_attempts: Dictionary = {}
		for candidate in candidates:
			if tested >= 16:
				break
			var pair_key: String = "%d/%d" % [int(candidate["a"]), int(candidate["b"])]
			if int(pair_attempts.get(pair_key, 0)) >= 2:
				continue
			pair_attempts[pair_key] = int(pair_attempts.get(pair_key, 0)) + 1
			tested += 1
			attempted_paths += 1
			if progress.is_valid() and (tested == 1 or tested == 8):
				progress.call(5.0 + float(retry) * 10.25 + float(galleries.size()) / 19.0 * 5.0,
					"Connexió %d/19 · comprovant camins · prova %d/16 · total %d" % [galleries.size() + 1, tested, attempted_paths])
			var a: int = int(candidate["a"])
			var b: int = int(candidate["b"])
			var sa: int = int(candidate["sa"])
			var sb: int = int(candidate["sb"])
			accepted = _v133_try_gallery(caves, room_masks, galleries, a, b, sa, sb)
			if not accepted.is_empty():
				chosen_a = a
				chosen_b = b
				chosen_sa = sa
				chosen_sb = sb
				break
		if accepted.is_empty():
			if relocation_budget <= 0:
				return {}
			relocation_budget -= 1
			# Reubicar una sala encara no connectada, sense modificar cap ruta
			# acceptada ni acostar-la a cap sala o galeria existent.
			var moved: bool = _v145_relocate_pending(seed_value, caves, room_masks, shapes, scales, connected, galleries, used, rng)
			if not moved:
				return {}
			if progress.is_valid():
				progress.call(5.0 + float(retry) * 10.25 + float(galleries.size()) / 19.0 * 5.0,
					"Connexió %d/19: reubicant sala · %d intents de camí" % [galleries.size() + 1, attempted_paths])
			continue
		accepted["id"] = galleries.size()
		galleries.append(accepted)
		used[chosen_a][chosen_sa] = true
		used[chosen_b][chosen_sb] = true
		edges.append(Vector2i(chosen_a, chosen_b))
		connected[chosen_b] = true
		if progress.is_valid():
			progress.call(5.0 + float(retry) * 10.25 + float(galleries.size()) / 19.0 * 5.0,
				"Galeries obligatòries %d/19 · sales connectades %d/20" % [galleries.size(), connected.size()])
	return {"galleries":galleries,"edges":edges,"used":used} if galleries.size() == 19 else {}

# Només movem sales pendents. Les ja connectades i les seves galeries són immutables.
static func _v145_relocate_pending(seed_value: int, caves: Array[Dictionary], room_masks: Array[Dictionary], shapes: Dictionary, scales: Dictionary, connected: Dictionary, galleries: Array[Dictionary], used: Dictionary, rng: RandomNumberGenerator) -> bool:
	var sources: Array[int] = []
	for key in connected.keys():
		var a: int = int(key)
		if used[a].size() < V48_ROOM_SOCKETS[int(caves[a].art_room_id)].size():
			sources.append(a)
	if sources.is_empty():
		return false
	var pending: Array[int] = []
	for i in range(caves.size()):
		if not connected.has(i):
			pending.append(i)
	if pending.is_empty():
		return false
	for _attempt in range(28):
		var a: int = sources[rng.randi_range(0, sources.size()-1)]
		var b: int = pending[rng.randi_range(0, pending.size()-1)]
		var source: Dictionary = caves[a]
		var sockets: Array = V48_ROOM_SOCKETS[int(source.art_room_id)]
		var socket_a: int = rng.randi_range(0, sockets.size()-1)
		if used[a].has(socket_a):
			continue
		var mouth: Dictionary = _v122_socket(source, socket_a)
		var lateral: Vector2 = Vector2(-float(mouth["outward"].y), float(mouth["outward"].x))
		var distance: float = rng.randf_range(290.0, 390.0)
		var candidate_pos: Vector2 = source.position + mouth["outward"] * distance + lateral * rng.randf_range(-75.0,75.0)
		if not Rect2(185.0, 185.0, 1830.0, 1130.0).has_point(candidate_pos):
			continue
		var separated: bool = true
		for i in range(caves.size()):
			if i != b and candidate_pos.distance_to(caves[i].position) < 255.0:
				separated = false
				break
		if not separated:
			continue
		# No posar la nova sala sobre una galeria que ja existeixi.
		for corridor in galleries:
			var pts: PackedVector2Array = corridor.points
			for j in range(pts.size()-1):
				if Geometry2D.get_closest_point_to_segment(candidate_pos, pts[j], pts[j+1]).distance_to(candidate_pos) < 135.0:
					separated = false
					break
			if not separated:
				break
		if not separated:
			continue
		var art_id: int = int(caves[b].art_room_id)
		caves[b] = _v49_make_room(seed_value, b, art_id, candidate_pos, shapes, scales)
		room_masks[b]["center"] = candidate_pos
		room_masks[b]["scale"] = float(caves[b].art_scale)
		return true
	return false

# Una única rutina de geometria tant per a les connexions imprescindibles
# com per a les opcionals. No modifica els punts de ruta de F2.
static func _v133_try_gallery(caves: Array[Dictionary], room_masks: Array[Dictionary], galleries: Array[Dictionary], a_id: int, b_id: int, a_socket: int, b_socket: int) -> Dictionary:
	var mouth_a: Dictionary = _v122_socket(caves[a_id], a_socket)
	var mouth_b: Dictionary = _v122_socket(caves[b_id], b_socket)
	mouth_a["portal_allow"] = 90.0
	mouth_b["portal_allow"] = 90.0
	var occupied: Array[Dictionary] = []
	for corridor in galleries:
		var path: Array[Vector2] = []
		for point in corridor.points:
			path.append(point)
		occupied.append({"path":path,"half_width":float(corridor.width)*0.5})
	for mouth_run in [155.0, 110.0, 80.0]:
		var route: Array[Vector2] = V122_GALLERY.build_path_avoiding(
			mouth_a, mouth_b, room_masks, occupied, 18.0, 12.0, mouth_run, 45.0)
		if route.is_empty():
			continue
		var points := PackedVector2Array()
		for point in route:
			if points.is_empty() or points[points.size()-1].distance_to(point)>0.5:
				points.append(point)
		if points.size()<4:
			continue
		# V141: les dues boques han de conservar la seva direcció F2;
		# no acceptem rutes que comencin/arribin tortes al túnel visual.
		if not _v141_portal_tangents_ok(points, mouth_a, mouth_b):
			continue
		var trial: Dictionary = {"id":galleries.size(),"a":a_id,"b":b_id,"points":points,
			"exit_a":mouth_a.position,"exit_b":mouth_b.position,
			"direction_a":mouth_a.outward,"direction_b":mouth_b.outward,
			"door_a":{"position":mouth_a.position,"direction":mouth_a.outward,"width":19.0},
			"door_b":{"position":mouth_b.position,"direction":mouth_b.outward,"width":19.0},
			"width":19.0,"socket_a":a_socket,"socket_b":b_socket,
			"socket_id_a_v137":"%d/%d" % [a_id,a_socket],
			"socket_id_b_v137":"%d/%d" % [b_id,b_socket],
			"v114_procedural":true,"v122_mouth_bound":true}
		if _gallery_clear(trial,caves,galleries):
			return trial
	return {}

# V141: comprova la tangent real del camí que dibuixa i recorre el player.
# El primer punt és a dins de la sala A, el segon és el centre de la boca A.
# El penúltim és la boca B, l'últim queda a dins de la sala B.
# La tangent EXTERIOR és el vector contrari al moviment de sortida cap a sala.
static func _v141_portal_tangents_ok(points: PackedVector2Array, a: Dictionary, b: Dictionary) -> bool:
	if points.size() < 5:
		return false
	var outward_a: Vector2 = a["outward"].normalized()
	var outward_b: Vector2 = b["outward"].normalized()
	var start: Vector2 = a["position"]
	var finish: Vector2 = b["position"]
	if points[1].distance_to(start) > 2.0 or points[points.size()-2].distance_to(finish) > 2.0:
		return false
	# Des del centre de la boca fins al primer punt exterior la sortida
	# ha de coincidir gairebé exactament amb la normal de la boca.
	var first: Vector2 = points[2] - start
	var last: Vector2 = points[points.size()-3] - finish
	if first.length() < 12.0 or last.length() < 12.0:
		return false
	if first.normalized().dot(outward_a) < 0.97:
		return false
	if last.normalized().dot(outward_b) < 0.97:
		return false
	return true

static func _v133_pair_is_new(a: int, b: int, galleries: Array[Dictionary]) -> bool:
	for gallery in galleries:
		if (int(gallery.a) == a and int(gallery.b) == b) or (int(gallery.a) == b and int(gallery.b) == a):
			return false
	return true

static func _v133_socket_permutations(socket_count: int, wanted: int) -> Array:
	var all: Array = [[]]
	for _step in range(wanted):
		var next: Array = []
		for previous in all:
			for candidate in range(socket_count):
				if candidate in previous:
					continue
				var trial: Array = previous.duplicate()
				trial.append(candidate)
				next.append(trial)
		all = next
	return all

# El graf base només necessita una xarxa connectada de 19 galeries.
# Manté la quota de models (3x1,4x2,7x3,6x4) sense exigir utilitzar
# totes les boques abans de provar el nivell.
static func _v133_backbone_graph(centers: Array[Vector2], root_id: int, rng: RandomNumberGenerator) -> Dictionary:
	if centers.size() != 20:
		return {}
	var ranked: Array[int] = []
	for i in range(20):
		ranked.append(i)
	ranked.sort_custom(func(a: int, b: int) -> bool: return centers[a].distance_squared_to(Vector2(1100.0,750.0)) < centers[b].distance_squared_to(Vector2(1100.0,750.0)))
	var target: Dictionary = {}
	for i in range(20):
		target[ranked[i]] = 4 if i<6 else (3 if i<13 else (2 if i<17 else 1))
	var degree: Dictionary = {}
	for i in range(20):
		degree[i] = 0
	var present: Dictionary = {root_id:true}
	var edges: Array[Vector2i] = []
	while present.size()<20:
		var best_a: int = -1
		var best_b: int = -1
		var best_score: float = INF
		for key in present.keys():
			var a: int = int(key)
			if int(degree[a]) >= int(target[a]):
				continue
			for b in range(20):
				if present.has(b) or not _v131_edge_is_clear(centers,a,b,edges):
					continue
				var score: float = centers[a].distance_to(centers[b]) + rng.randf_range(0.0,95.0) - float(int(target[b])-1)*75.0
				if score < best_score:
					best_score = score
					best_a = a
					best_b = b
		if best_a < 0:
			return {}
		edges.append(Vector2i(best_a,best_b))
		present[best_b] = true
		degree[best_a] = int(degree[best_a]) + 1
		degree[best_b] = int(degree[best_b]) + 1
	return {"edges":edges,"degree":degree,"target":target} if edges.size()==19 else {}

# V131: varietat garantida, amb 28 galeries per a 20 sales.
# Quota: 3x1 boca, 4x2 boques, 7x3 boques i 6x4 boques.
# Evitem interseccions entre les arestes de la xarxa inicial. El
# planificador geometric F2 posterior valida les galeries completes.
static func _v131_varied_graph(centers: Array[Vector2], root_id: int, rng: RandomNumberGenerator) -> Dictionary:
	if centers.size() != 20:
		return {}
	var ranked: Array[int] = []
	for i in range(20):
		ranked.append(i)
	for i in range(ranked.size()):
		for j in range(i + 1, ranked.size()):
			var da: float = centers[ranked[i]].distance_squared_to(Vector2(1100.0, 750.0))
			var db: float = centers[ranked[j]].distance_squared_to(Vector2(1100.0, 750.0))
			if db < da:
				var tmp: int = ranked[i]
				ranked[i] = ranked[j]
				ranked[j] = tmp
	# Les bifurcacions amb mes boques s'assignen a posicions interiors.
	var target: Dictionary = {}
	for i in range(20):
		var needed: int = 1
		if i < 6:
			needed = 4
		elif i < 13:
			needed = 3
		elif i < 17:
			needed = 2
		target[ranked[i]] = needed
	# Construir primer un arbre connectat sense superar cap quota.
	var degree: Dictionary = {}
	for i in range(20):
		degree[i] = 0
	var present: Dictionary = {root_id: true}
	var edges: Array[Vector2i] = []
	while present.size() < 20:
		var best_a: int = -1
		var best_b: int = -1
		var best_score: float = INF
		for from_key in present.keys():
			var a: int = int(from_key)
			if int(degree[a]) >= int(target[a]):
				continue
			for b in range(20):
				if present.has(b) or not _v131_edge_is_clear(centers, a, b, edges):
					continue
				var score: float = centers[a].distance_to(centers[b])
				score += rng.randf_range(0.0, 95.0)
				# Prioritzar nodes que encara poden obrir mes camins.
				score -= float(int(target[b]) - 1) * 75.0
				if score < best_score:
					best_score = score
					best_a = a
					best_b = b
		if best_a < 0:
			return {}
		edges.append(Vector2i(best_a, best_b))
		present[best_b] = true
		degree[best_a] = int(degree[best_a]) + 1
		degree[best_b] = int(degree[best_b]) + 1
	if edges.size() != 19:
		return {}
	# Les nou galeries restants han d'utilitzar totes les boques lliures.
	# Busquem combinacions de diagonals sense encreuar arestes existents.
	var search_budget: Dictionary = {"nodes": 0}
	var completion: Dictionary = _v131_complete_chords(centers, edges, degree, target, rng, search_budget)
	if completion.is_empty():
		return {}
	var final_edges: Array[Vector2i] = completion["edges"]
	var final_degree: Dictionary = completion["degree"]
	if final_edges.size() != 28:
		return {}
	var counts: Dictionary = {1:0, 2:0, 3:0, 4:0}
	for i in range(20):
		var value: int = int(final_degree[i])
		if value != int(target[i]):
			return {}
		counts[value] = int(counts[value]) + 1
	if int(counts[1]) != 3 or int(counts[2]) != 4 or int(counts[3]) != 7 or int(counts[4]) != 6:
		return {}
	return {"edges":final_edges, "degree":final_degree}

static func _v131_edge_is_clear(centers: Array[Vector2], a: int, b: int, edges: Array[Vector2i]) -> bool:
	if a == b:
		return false
	for old in edges:
		if (old.x == a and old.y == b) or (old.x == b and old.y == a):
			return false
		if old.x == a or old.y == a or old.x == b or old.y == b:
			continue
		if Geometry2D.segment_intersects_segment(centers[a], centers[b], centers[old.x], centers[old.y]) != null:
			return false
	# Evitar connexions directes que travessen una altra sala.
	for other in range(centers.size()):
		if other == a or other == b:
			continue
		if Geometry2D.get_closest_point_to_segment(centers[other], centers[a], centers[b]).distance_to(centers[other]) < 120.0:
			return false
	return true

# Recerca acotada de nou arestes addicionals; si no es poden connectar
# les boques sense solapaments, es rebutja tota la distribucio de sales.
static func _v131_complete_chords(centers: Array[Vector2], edges: Array[Vector2i], degree: Dictionary, target: Dictionary, rng: RandomNumberGenerator, budget: Dictionary) -> Dictionary:
	budget["nodes"] = int(budget["nodes"]) + 1
	if int(budget["nodes"]) > 3500:
		return {}
	if edges.size() == 28:
		for i in range(20):
			if int(degree[i]) != int(target[i]):
				return {}
		return {"edges":edges, "degree":degree}
	var options: Array[Dictionary] = []
	for a in range(20):
		if int(degree[a]) >= int(target[a]):
			continue
		for b in range(a + 1, 20):
			if int(degree[b]) >= int(target[b]):
				continue
			if not _v131_edge_is_clear(centers, a, b, edges):
				continue
			var remain_a: int = int(target[a]) - int(degree[a])
			var remain_b: int = int(target[b]) - int(degree[b])
			var score: float = centers[a].distance_to(centers[b])
			score -= float(remain_a + remain_b) * 35.0
			score += rng.randf_range(0.0, 30.0)
			options.append({"a":a,"b":b,"score":score})
	options.sort_custom(_v131_compare_chord_options)
	for option in options:
		var a: int = int(option["a"])
		var b: int = int(option["b"])
		var trial_edges: Array[Vector2i] = edges.duplicate()
		trial_edges.append(Vector2i(a,b))
		var trial_degree: Dictionary = degree.duplicate()
		trial_degree[a] = int(trial_degree[a]) + 1
		trial_degree[b] = int(trial_degree[b]) + 1
		var result: Dictionary = _v131_complete_chords(centers, trial_edges, trial_degree, target, rng, budget)
		if not result.is_empty():
			return result
	return {}

static func _v131_compare_chord_options(a: Dictionary, b: Dictionary) -> bool:
	return float(a["score"]) < float(b["score"])

static func _v122_permutations(n: int) -> Array:
	# Com a maxim quatre boques (24 combinacions).
	var all: Array = [[]]
	for idx in range(n):
		var next: Array = []
		for prev in all:
			for candidate in range(n):
				if candidate in prev:
					continue
				var one: Array = prev.duplicate()
				one.append(candidate)
				next.append(one)
		all = next
	return all


# V49: Gallery art is a rigid prefab. The code may place and rotate this sprite,
# but must never stretch a rectangle or synthesize the gallery texture.
# Socket coordinates and walkable centerlines are normalized in the source PNG.
# This is an initial calibration of ten V41 pieces; artwork authors must refine it.
const V49_GALLERY_DATA := {
	1: [[0.05,0.50],[0.95,0.50], [[0.05,0.50],[0.50,0.50],[0.95,0.50]]],
	2: [[0.14,0.26],[0.87,0.72], [[0.14,0.26],[0.27,0.40],[0.46,0.60],[0.72,0.70],[0.87,0.72]]],
	3: [[0.05,0.85],[0.91,0.20], [[0.05,0.85],[0.29,0.73],[0.47,0.47],[0.66,0.31],[0.91,0.20]]],
	4: [[0.06,0.53],[0.95,0.52], [[0.06,0.53],[0.49,0.53],[0.95,0.52]]],
	5: [[0.05,0.52],[0.95,0.52], [[0.05,0.52],[0.50,0.52],[0.95,0.52]]],
	6: [[0.05,0.52],[0.95,0.52], [[0.05,0.52],[0.50,0.52],[0.95,0.52]]],
	7: [[0.07,0.40],[0.67,0.91], [[0.07,0.40],[0.32,0.40],[0.53,0.55],[0.61,0.79],[0.67,0.91]]],
	8: [[0.06,0.85],[0.90,0.18], [[0.06,0.85],[0.30,0.70],[0.50,0.56],[0.68,0.31],[0.90,0.18]]],
	9: [[0.48,0.90],[0.93,0.20], [[0.48,0.90],[0.49,0.69],[0.62,0.49],[0.93,0.20]]],
	10:[[0.15,0.81],[0.88,0.52], [[0.15,0.81],[0.35,0.58],[0.56,0.43],[0.76,0.46],[0.88,0.52]]]
}

static func _v49_flat(vector: Vector2) -> Vector2:
	return Vector2(vector.x, vector.y * V48_ISO_RATIO)

static func _v49_unflat(vector: Vector2) -> Vector2:
	return Vector2(vector.x, vector.y / V48_ISO_RATIO)

static func _v49_gallery_offset(uv: Vector2, size: Vector2, rotation: float, scale: float) -> Vector2:
	return _v49_unflat(((uv - Vector2(0.5,0.5)) * size * scale).rotated(rotation))

static func _v49_gallery_pixel_world(start: Vector2, uv: Vector2, entry_uv: Vector2, size: Vector2, rotation: float, scale: float) -> Vector2:
	return start + _v49_gallery_offset(uv,size,rotation,scale) - _v49_gallery_offset(entry_uv,size,rotation,scale)

static func _v49_make_room(seed_value: int, id: int, art_id: int, center: Vector2, shapes: Dictionary, scales: Dictionary) -> Dictionary:
	var geometry: Dictionary = shapes[art_id]
	var shape: Dictionary = _cave_shape(seed_value,id,[],1,false)
	var room: Dictionary = {"id":id,"position":center,"radius":90.0,"contour":PackedVector2Array(),
		"size_class":int(shape.size_class),"bound_radius":90.0,"template_id":int(shape.template_id),
		"template_family":int(shape.template_family),"wall_modules_v39":[],"modular_walls_v39":false,
		"art_room_id":art_id,"art_scale":float(scales[art_id])}
	var polygon := PackedVector2Array()
	var max_radius: float = 0.0
	for uv in geometry.floor:
		var point: Vector2 = _v48_uv_world(room,Vector2(float(uv[0]),float(uv[1]))) - center
		polygon.append(point)
		max_radius = maxf(max_radius,point.length())
	room.contour = polygon
	room.radius = max_radius * 1.03
	room.bound_radius = max_radius * 1.10
	return room

static func _v49_incremental(seed_value: int, count: int, retry: int) -> Dictionary:
	var file: FileAccess = FileAccess.open(V48_ART_LAYOUT_PATH,FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	var shapes: Dictionary = {}
	var scales: Dictionary = {}
	for item in parsed.rooms:
		var art_id: int = int(item.id)
		shapes[art_id] = item
		scales[art_id] = 145.0 / maxf(float(item.width),float(item.height))
	var gallery_sizes: Dictionary = {}
	for gallery_id in range(1,11):
		var gallery_tex: Texture2D = load("res://assets/galleries/oxidized_v41/gallery_%02d.png" % gallery_id) as Texture2D
		if gallery_tex != null:
			gallery_sizes[gallery_id] = gallery_tex.get_size()
	var room_sizes: Dictionary = {}
	for art_id in range(1,31):
		var room_tex: Texture2D = load("res://assets/rooms/oxidized_v40/room_%02d.png" % art_id) as Texture2D
		if room_tex != null:
			room_sizes[art_id] = room_tex.get_size()
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed_for(seed_value,"v49_incremental",retry)
	var root: Dictionary = _v49_make_room(seed_value,0,6,WORLD_RECT.get_center(),shapes,scales)
	var caves: Array[Dictionary] = [root]
	var galleries: Array[Dictionary] = []
	var open_sockets: Array[Dictionary] = []
	for socket_id in range(V48_ROOM_SOCKETS[6].size()):
		open_sockets.append({"room":0,"socket":socket_id})
	var attempts: int = 0
	while caves.size() < count and not open_sockets.is_empty() and attempts < count * 320:
		attempts += 1
		var open_index: int = rng.randi_range(0,open_sockets.size()-1)
		var source: Dictionary = open_sockets[open_index]
		var parent: Dictionary = caves[int(source.room)]
		var source_uv_array: Array = V48_ROOM_SOCKETS[int(parent.art_room_id)][int(source.socket)]
		var source_point: Vector2 = _v48_uv_world(parent,Vector2(float(source_uv_array[0]),float(source_uv_array[1])))
		var outward: Vector2 = _v49_flat(source_point-parent.position).normalized()
		if outward.length_squared() < 0.1:
			open_sockets.remove_at(open_index)
			continue
		# V59: First inspect the painted entrance direction of each COMPLETE
		# prefab. Choose an image whose entry fits this room mouth; never alter
		# the prefab's route, crop its texture or deform its proportions.
		# Rotating the WHOLE prefab by a quarter turn is allowed and preserves
		# all its painted geometry. The base starts with a straight prefab.
		var gallery_choices: Array[Dictionary] = []
		for candidate_gallery_id in range(1, 11):
			if not gallery_sizes.has(candidate_gallery_id):
				continue
			var candidate_meta: Array = V49_GALLERY_DATA[candidate_gallery_id]
			var candidate_path: Array = candidate_meta[2]
			if candidate_path.size() < 2:
				continue
			var candidate_size: Vector2 = gallery_sizes[candidate_gallery_id]
			var entry_coordinates: Vector2 = Vector2(float(candidate_meta[0][0]), float(candidate_meta[0][1]))
			var first_coordinates: Vector2 = Vector2(float(candidate_path[1][0]), float(candidate_path[1][1]))
			var entry_vector: Vector2 = (first_coordinates - entry_coordinates) * candidate_size
			if entry_vector.length_squared() < 0.001:
				continue
			var best_rotation: float = 0.0
			var best_error: float = INF
			for quarter_turn in range(4):
				var candidate_rotation: float = float(quarter_turn) * PI * 0.5
				var alignment_error: float = absf(wrapf(outward.angle() - (entry_vector.angle() + candidate_rotation), -PI, PI))
				if alignment_error < best_error:
					best_error = alignment_error
					best_rotation = candidate_rotation
			# V60: Never accept a PNG whose real entry tangent points away
			# from the assigned mouth. Otherwise the sprite appears to take
			# another doorway, even though the graph says otherwise.
			if best_error > 0.30:
				continue
			# Prioritize straight shapes for the starting chamber.
			var is_straight: bool = candidate_gallery_id in [1, 4, 5, 6]
			var score: float = best_error + (0.0 if int(parent.id) != 0 or is_straight else 2.0)
			gallery_choices.append({"id": candidate_gallery_id, "rotation": best_rotation, "score": score})
		gallery_choices.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.score) < float(b.score))
		if gallery_choices.is_empty():
			return {}
		var connected: bool = false
		for trial in range(48):
			# Try the best oriented artwork first. If it cannot fit between
			# rooms, try another complete image; do not bend any PNG.
			var chosen: Dictionary = gallery_choices[trial % gallery_choices.size()]
			var gallery_id: int = int(chosen.id)
			var meta: Array = V49_GALLERY_DATA[gallery_id]
			var path_uv: Array = meta[2]
			var gallery_size: Vector2 = gallery_sizes[gallery_id]
			var entry_uv: Vector2 = Vector2(float(meta[0][0]),float(meta[0][1]))
			var exit_uv: Vector2 = Vector2(float(meta[1][0]),float(meta[1][1]))
			var rotation: float = float(chosen.rotation)
			var gallery_scale: float = rng.randf_range(0.105,0.155)
			var path: PackedVector2Array = PackedVector2Array()
			for uv in path_uv:
				path.append(_v49_gallery_pixel_world(source_point,Vector2(float(uv[0]),float(uv[1])),entry_uv,gallery_size,rotation,gallery_scale))
			var exit_point: Vector2 = path[path.size()-1]
			var entering: Vector2 = _v49_flat(path[path.size()-1]-path[path.size()-2]).normalized()
			# V54: only pick sprites whose every painted mouth can receive a real
			# corridor. A two-mouth room extends a branch; a one-mouth room ends it.
			# Reserve one future terminal room per still-open socket.
			# V121: cada node rep un sprite amb EXACTAMENT tantes boques
			# com connexions previstes; no crear mai boques fantasma.
			# Un arbre pendent requereix una sala terminal per cada boca lliure.
			var pending: int = open_sockets.size()
			var remaining_after: int = count - caves.size() - 1
			var compatible_ids: Array[int] = []
			for candidate_id in V48_ROOM_SOCKETS.keys():
				var degree: int = V48_ROOM_SOCKETS[candidate_id].size()
				if not shapes.has(candidate_id):
					continue
				var pending_after: int = pending + degree - 2
				if pending_after < 0 or pending_after > remaining_after:
					continue
				# Majoritàriament sales de pas i terminals; alguna bifurcació.
				var copies: int = 5 if degree == 2 else (4 if degree == 1 else (1 if degree == 3 else 0))
				for _copy in range(copies):
					compatible_ids.append(int(candidate_id))
			if compatible_ids.is_empty():
				return {}
			var art_id: int = compatible_ids[rng.randi_range(0, compatible_ids.size()-1)]
			var candidate_sockets: Array = V48_ROOM_SOCKETS[art_id]
			var shuffled: Array[int] = []
			for idx in range(candidate_sockets.size()):
				shuffled.append(idx)
			for swap_index in range(shuffled.size() - 1, 0, -1):
				var chosen_index: int = rng.randi_range(0,swap_index)
				var swap_value: int = shuffled[swap_index]
				shuffled[swap_index] = shuffled[chosen_index]
				shuffled[chosen_index] = swap_value
			for candidate_socket in shuffled:
				var coords: Array = candidate_sockets[candidate_socket]
				var local_uv: Vector2 = Vector2(float(coords[0]),float(coords[1]))
				if not room_sizes.has(art_id):
					continue
				var local_screen: Vector2 = (local_uv-Vector2(0.5,0.5))*room_sizes[art_id]*float(scales[art_id])
				var face_direction: Vector2 = local_screen.normalized()
				if face_direction.dot(-entering) < 0.32:
					continue
				var center: Vector2 = exit_point-_v49_unflat(local_screen)
				var room: Dictionary = _v49_make_room(seed_value,caves.size(),art_id,center,shapes,scales)
				var safe: bool = true
				var margin: float = float(room.bound_radius)+20.0
				if center.x < margin or center.x > WORLD_RECT.size.x-margin or center.y < margin or center.y > WORLD_RECT.size.y-margin:
					safe = false
				for existing in caves:
					if center.distance_to(existing.position) < float(room.bound_radius)+float(existing.bound_radius)+18.0:
						safe = false
						break
				if not safe:
					continue
				# Intermediate artwork must not run through unrelated rooms.
				for other in caves:
					if int(other.id) == int(parent.id):
						continue
					for k in range(1,path.size()-1):
						if path[k].distance_to(other.position)<float(other.bound_radius)+12.0:
							safe=false
							break
					if not safe:
						break
				if not safe:
					continue
				# Persistent world-space route is shared by movement, discovery and visual mouths.
				var route: PackedVector2Array = PackedVector2Array([parent.position,source_point])
				for pt in path:
					route.append(pt)
				route.append(center)
				var gallery_center: Vector2 = source_point-_v49_gallery_offset(entry_uv,gallery_size,rotation,gallery_scale)
				var corridor: Dictionary = {"id":galleries.size(),"a":int(parent.id),"b":int(room.id),"points":route,
					"exit_a":source_point,"exit_b":exit_point,"direction_a":outward,"direction_b":-entering,
					"door_a":{"position":source_point,"direction":outward,"width":19.0},
					"door_b":{"position":exit_point,"direction":-entering,"width":19.0},
					"width":19.0,"template_id":gallery_id,"v41_gallery_art_id":gallery_id,
					"art_gallery_id":gallery_id,"art_center":gallery_center,"art_rotation":rotation,"art_scale":gallery_scale,
					"art_path":path,"socket_a":int(source.socket),"socket_b":int(candidate_socket)}
				var trial_caves: Array[Dictionary] = caves.duplicate()
				trial_caves.append(room)
				if not _gallery_clear(corridor, trial_caves, galleries):
					continue
				galleries.append(corridor)
				caves.append(room)
				open_sockets.remove_at(open_index)
				for socket_index in range(candidate_sockets.size()):
					if socket_index != candidate_socket:
						open_sockets.append({"room":int(room.id),"socket":socket_index})
				connected=true
				break
			if connected:
				break
		if not connected:
			# Reject this entire prefab layout. Dropping an unused socket would
			# leave a visible cave mouth with no navigable gallery.
			return {}
	if caves.size() < count or not open_sockets.is_empty():
		return {}
	# Mark all unused painted sockets (including failed attempts) explicitly sealed.
	var used_sockets: Dictionary = {}
	for corridor in galleries:
		used_sockets["%d/%d" % [int(corridor.a),int(corridor.socket_a)]] = true
		used_sockets["%d/%d" % [int(corridor.b),int(corridor.socket_b)]] = true
	for room in caves:
		var room_id: int = int(room.id)
		var sealed: Array[int] = []
		for socket_index in range(V48_ROOM_SOCKETS[int(room.art_room_id)].size()):
			if not used_sockets.has("%d/%d" % [room_id,socket_index]):
				sealed.append(socket_index)
		if not sealed.is_empty():
			return {}
		room["sealed_sockets_v50"] = []
	return {"caves":caves,"corridors":galleries,"attempts":attempts}


# V114: migracio conservadora cap a la geometria procedural del joc normal.
# La disposicio de 20 coves continua provenint dels models art_room_id reals.
# A diferència de la prova F2, les dades utilitzen coordenades de nivell.
# Si una ruta mes fluida no passa la verificacio, mantenim la ruta original,
# pero MAI dibuixem la textura PNG del prefab. La xarxa queda connectada.
static func _v114_convert_galleries(seed_value: int, caves: Array[Dictionary], corridors: Array[Dictionary]) -> void:
	var accepted: Array[Dictionary] = []
	for gallery in corridors:
		var old_route: PackedVector2Array = gallery.points
		var a: Dictionary = caves[int(gallery.a)]
		var b: Dictionary = caves[int(gallery.b)]
		var start: Vector2 = gallery.exit_a
		var finish: Vector2 = gallery.exit_b
		# Les entrades/sortides existents son els ancoratges immobils.
		# Vector exterior aproximat de cada boca segons el contorn.
		# Els assets nous podran proporcionar "exit_into_room" calibrat.
		var out_a: Vector2 = (start - a.position).normalized()
		var out_b: Vector2 = (finish - b.position).normalized()
		if out_a.length_squared() < 0.5 or out_b.length_squared() < 0.5:
			# Continuem convertint-la a dibuix procedural fins i tot amb
			# un socket defectuós; la ruta original continua sent navegable.
			out_a = (finish - start).normalized()
			out_b = -out_a
		var new_path: PackedVector2Array = PackedVector2Array()
		var options: Array[float] = [0.0, 0.24, -0.24, 0.48, -0.48, 0.72, -0.72, 1.0, -1.0]
		for bias in options:
			var trial: PackedVector2Array = _v114_curved_path(start, finish, out_a, out_b, old_route, bias)
			var test: Dictionary = gallery.duplicate()
			test["points"] = trial
			if _gallery_clear(test, caves, accepted):
				new_path = trial
				break
		if new_path.is_empty():
			# Ruta validada prèviament per V49: preservem el moviment.
			new_path = old_route
			gallery["v114_route_fallback"] = true
		else:
			gallery["v114_route_fallback"] = false
		gallery["points"] = new_path
		gallery["v114_procedural"] = true
		gallery["v114_exit_inside_a"] = -out_a
		gallery["v114_exit_inside_b"] = -out_b
		gallery["direction_a"] = out_a
		gallery["direction_b"] = out_b
		gallery["door_a"] = {"position": start, "direction": out_a, "width": float(gallery.width)}
		gallery["door_b"] = {"position": finish, "direction": out_b, "width": float(gallery.width)}
		# Aquestes claus activaven el render del PNG antic al joc normal.
		gallery.erase("art_gallery_id")
		gallery.erase("v41_gallery_art_id")
		gallery.erase("art_center")
		gallery.erase("art_rotation")
		gallery.erase("art_scale")
		gallery.erase("art_path")
		accepted.append(gallery)


static func _v114_curved_path(start: Vector2, finish: Vector2, outward_a: Vector2,
		outward_b: Vector2, original: PackedVector2Array, bias: float) -> PackedVector2Array:
	var distance: float = start.distance_to(finish)
	var run: float = minf(28.0, distance * 0.12)
	var first: Vector2 = start + outward_a * run
	var last: Vector2 = finish + outward_b * run
	var axis: Vector2 = last - first
	var normal: Vector2 = axis.normalized().orthogonal()
	var bend: float = distance * 0.12 * bias
	var control_a: Vector2 = first + outward_a * minf(distance * 0.30, 100.0) + normal * bend
	var control_b: Vector2 = last + outward_b * minf(distance * 0.30, 100.0) + normal * bend
	var route := PackedVector2Array([original[0], start, first])
	var steps: int = maxi(16, ceili(distance / 10.0))
	for j in range(1, steps):
		var t: float = float(j) / float(steps)
		route.append(first.bezier_interpolate(control_a, control_b, last, t))
	route.append(last)
	route.append(finish)
	route.append(original[original.size() - 1])
	return route
