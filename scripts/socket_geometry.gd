class_name SubterraSocketGeometry
extends RefCounted
## Geometria compartida per dibuix, clic i travessa, sense modificar WorldGenerator.
## La posicio i la direccio procedeixen de la mateixa boca del nivell actual.

static func from_corridor(corridor: Dictionary, cave_id: int, cell_size: float) -> Dictionary:
	var side_a: bool = int(corridor.get("a", -1)) == cave_id
	if not side_a and int(corridor.get("b", -1)) != cave_id:
		return {}
	var mouth: Vector2 = corridor["exit_a"] if side_a else corridor["exit_b"]
	var outward: Vector2 = corridor["direction_a"] if side_a else corridor["direction_b"]
	if outward.length_squared() < 0.01:
		var opposite: Vector2 = corridor["exit_b"] if side_a else corridor["exit_a"]
		outward = (opposite - mouth).normalized()
	else:
		outward = outward.normalized()
	if outward.length_squared() < 0.01:
		return {}
	var width: float = maxf(cell_size * 1.6, float(corridor.get("width", 20.0)))
	var half_width: float = width * 0.5
	var across: Vector2 = outward.orthogonal()
	var inside_distance: float = maxf(cell_size * 1.8, half_width * 0.8)
	var outside_distance: float = maxf(cell_size * 1.4, half_width * 0.65)
	var inside: Vector2 = mouth - outward * inside_distance
	var outside: Vector2 = mouth + outward * outside_distance
	var polygon := PackedVector2Array([
		mouth - outward * inside_distance - across * half_width,
		mouth + outward * outside_distance - across * half_width,
		mouth + outward * outside_distance + across * half_width,
		mouth - outward * inside_distance + across * half_width
	])
	return {
		"corridor_id": int(corridor["id"]), "cave_id": cave_id,
		"center": mouth, "outward": outward, "into_room": -outward,
		"normal": outward, "width": width, "radius": half_width,
		"entry_inside": inside, "exit_outside": outside,
		"spawn_after_exit": inside, "spawn_walk_target": mouth - outward * maxf(inside_distance + cell_size * 1.4, half_width * 1.3),
		"portal_polygon": polygon, "clearance_radius": half_width + cell_size * 2.8
	}

static func contains_click(socket: Dictionary, point: Vector2, margin: float) -> bool:
	if socket.is_empty():
		return false
	if Geometry2D.is_point_in_polygon(point, socket["portal_polygon"]):
		return true
	var center: Vector2 = socket["center"]
	return point.distance_to(center) <= float(socket["radius"]) + margin

static func oriented_route(corridor: Dictionary, source_cave: int) -> PackedVector2Array:
	var path: PackedVector2Array = corridor["points"]
	var result := PackedVector2Array()
	if path.size() < 2:
		return result
	var forward: bool = int(corridor["a"]) == source_cave
	var origin: Vector2 = corridor["exit_a"] if forward else corridor["exit_b"]
	var destination: Vector2 = corridor["exit_b"] if forward else corridor["exit_a"]
	# El generador antic pot guardar tambe fragments dins de les sales.
	# Projectem les dues boques a l'eix, retallem aquestes cues i seguim
	# el tram entre les dues projeccions, no la polilinia sencera.
	var from_idx: int = 0
	var to_idx: int = 0
	var from_t: float = 0.0
	var to_t: float = 0.0
	var from_distance: float = INF
	var to_distance: float = INF
	for i in range(path.size() - 1):
		var axis: Vector2 = path[i + 1] - path[i]
		var length_sq: float = maxf(0.001, axis.length_squared())
		var t_a: float = clampf((origin - path[i]).dot(axis) / length_sq, 0.0, 1.0)
		var t_b: float = clampf((destination - path[i]).dot(axis) / length_sq, 0.0, 1.0)
		var dist_a: float = origin.distance_squared_to(path[i] + axis * t_a)
		var dist_b: float = destination.distance_squared_to(path[i] + axis * t_b)
		if dist_a < from_distance:
			from_distance = dist_a
			from_idx = i
			from_t = t_a
		if dist_b < to_distance:
			to_distance = dist_b
			to_idx = i
			to_t = t_b
	var start_progress: float = float(from_idx) + from_t
	var end_progress: float = float(to_idx) + to_t
	result.append(origin)
	if start_progress <= end_progress:
		for i in range(from_idx + 1, to_idx + 1):
			if origin.distance_squared_to(path[i]) > 0.1:
				result.append(path[i])
	else:
		for i in range(from_idx, to_idx, -1):
			if origin.distance_squared_to(path[i]) > 0.1:
				result.append(path[i])
	if result[result.size() - 1].distance_squared_to(destination) > 0.1:
		result.append(destination)
	return result
