extends RefCounted
## Decorative 2D wall-foot rubble. It has no collision or gameplay state.
const ATLAS = preload("res://assets/sprites/cave_rubble/oxidized_approved_rocks.png")
const LIMIT := 160
static var _regions: Array[Rect2] = []
static var _glacial_atlas: Texture2D

static func _glacial_rubble_atlas() -> Texture2D:
	if _glacial_atlas != null:
		return _glacial_atlas
	var image: Image = ATLAS.get_image().duplicate()
	image.convert(Image.FORMAT_RGBA8)
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var pixel: Color = image.get_pixel(x, y)
			if pixel.a <= 0.0:
				continue
			var luminance: float = pixel.r * 0.2126 + pixel.g * 0.7152 + pixel.b * 0.0722
			var tone: float = smoothstep(0.04, 0.82, luminance)
			var low := Color("25333e")
			var middle := Color("526c7c")
			var high := Color("a5bdc8")
			var cold: Color = low.lerp(middle, smoothstep(0.0, 0.72, tone)).lerp(high, smoothstep(0.62, 1.0, tone))
			image.set_pixel(x, y, Color(cold.r, cold.g, cold.b, pixel.a))
	_glacial_atlas = ImageTexture.create_from_image(image)
	return _glacial_atlas

static func clear_passage(point: Vector2, radius: float, sockets: Array, reach: float) -> bool:
	for socket in sockets:
		var delta: Vector2 = point - socket.center
		var axis: Vector2 = socket.direction
		if absf(delta.dot(axis)) < reach + radius and absf(delta.dot(Vector2(axis.y, -axis.x))) < float(socket.width) * 0.5 + radius + 0.8:
			return false
	return true

static func layout(data: Dictionary, detail_seed: int) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([detail_seed, "pixel_wall_rubble_v1"])
	var inner: PackedVector2Array = data.inner
	var outer: PackedVector2Array = data.outer
	var sockets: Array = data.sockets
	var thickness: float = data.wall_thickness
	var result: Array[Dictionary] = []
	var oxide := bool(data.get("oxide_polish", false))
	var cap := 420 if oxide else LIMIT
	var remaining := rng.randf_range(0.5, 2.0) if oxide else rng.randf_range(3.0, 8.0)
	for i in range(inner.size()):
		var j := (i + 1) % inner.size()
		var length := inner[i].distance_to(inner[j])
		if length < 0.001: continue
		var along := remaining
		while along < length and result.size() < cap - sockets.size() * 8:
			var t := along / length
			if data.lower[i] == 0.0 and data.lower[j] == 0.0:
				var inward := (inner[i] - outer[i]).lerp(inner[j] - outer[j], t).normalized()
				var tangent := (inner[j] - inner[i]).normalized()
				var center := inner[i].lerp(inner[j], t)
				for fragment in range(rng.randi_range(5, 9) if oxide else rng.randi_range(2, 4)):
					var width := rng.randf_range(2.1, 3.7) if fragment > 0 else rng.randf_range(4.1, 6.8)
					if oxide:
						width = rng.randf_range(0.55, 1.85) if fragment > 0 else rng.randf_range(2.5, 4.7)
					var offset := rng.randf_range(0.45, minf(2.8, maxf(0.5, thickness * 0.25))) if oxide else rng.randf_range(0.7, thickness * 0.9)
					var p := center + inward * offset + tangent * rng.randf_range(-2.2, 2.2) if oxide else center + inward * offset + tangent * rng.randf_range(-3.2, 3.2)
					_append(result, p, width, rng.randi_range(0, 3) if fragment > 0 else rng.randi_range(4, 11), -1, 0, inner, sockets, thickness, rng, cap)
			along += (rng.randf_range(5.5, 9.0) if rng.randf() < 0.12 else rng.randf_range(1.4, 3.0)) if oxide else rng.randf_range(9.0, 17.0)
		remaining = along - length
	for mouth in range(sockets.size()):
		var socket: Dictionary = sockets[mouth]
		var axis: Vector2 = socket.direction
		var across := Vector2(axis.y, -axis.x)
		for side in [-1, 1]:
			for fragment in range(4):
				var width := rng.randf_range(3.6, 5.8) if fragment == 0 else rng.randf_range(1.9, 3.2)
				var lateral := float(socket.width) * 0.5 + width * 0.5 + rng.randf_range(1.0, 3.8)
				var p: Vector2 = socket.center + across * side * lateral - axis * (thickness + rng.randf_range(0.7, 4.5))
				_append(result, p, width, rng.randi_range(4, 11) if fragment == 0 else rng.randi_range(0, 3), mouth, side, inner, sockets, thickness, rng, cap)
	return result

static func _append(result: Array[Dictionary], p: Vector2, width: float, variant: int, mouth: int, side: int, floor_polygon: PackedVector2Array, sockets: Array, thickness: float, rng: RandomNumberGenerator, cap: int = LIMIT) -> void:
	var radius := width * 0.5
	if result.size() >= cap or not Geometry2D.is_point_in_polygon(p, floor_polygon): return
	var area := 0.0
	for i in range(floor_polygon.size()): area += floor_polygon[i].cross(floor_polygon[(i + 1) % floor_polygon.size()])
	for i in range(floor_polygon.size()):
		var a := floor_polygon[i]
		var b := floor_polygon[(i + 1) % floor_polygon.size()]
		var normal := Vector2((b - a).y, -(b - a).x).normalized() * (1.0 if area > 0.0 else -1.0)
		if normal.y > 0.15 and Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < 14.0 + radius: return
	if not clear_passage(p, radius, sockets, thickness * 2.5): return
	for placed in result:
		if p.distance_squared_to(placed.center) < pow((width + float(placed.width)) * 0.22, 2.0): return
	result.append({"center": p, "width": width, "radius": radius, "variant": variant, "mouth": mouth, "side": side, "tint": rng.randf_range(0.85, 1.02)})

static func floor_clear(point: Vector2, radius: float, data: Dictionary, exclusions: Array) -> bool:
	var polygon: PackedVector2Array = data.inner
	if not Geometry2D.is_point_in_polygon(point, polygon): return false
	for i in range(polygon.size()):
		if Geometry2D.get_closest_point_to_segment(point, polygon[i], polygon[(i + 1) % polygon.size()]).distance_to(point) < 8.0 + radius: return false
	for exclusion in exclusions:
		if point.distance_to(exclusion.center) < float(exclusion.radius) + radius: return false
	for socket in data.sockets:
		if Geometry2D.get_closest_point_to_segment(point, Vector2.ZERO, socket.center).distance_to(point) < 3.0 + radius: return false
	return clear_passage(point, radius, data.sockets, float(data.wall_thickness) * 3.0)

static func interior_layout(data: Dictionary, detail_seed: int, exclusions: Array) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([detail_seed, "pixel_interior_rubble_v1"])
	var polygon: PackedVector2Array = data.inner
	var bounds := Rect2(polygon[0], Vector2.ZERO)
	var area := 0.0
	for i in range(polygon.size()):
		bounds = bounds.expand(polygon[i])
		area += polygon[i].cross(polygon[(i + 1) % polygon.size()])
	var target := clampi(int(absf(area) * 0.5 / 2200.0), 3, 9)
	var anchors: Array[Vector2] = []
	var result: Array[Dictionary] = []
	for attempt in range(192):
		if anchors.size() >= target: break
		var center := Vector2(rng.randf_range(bounds.position.x, bounds.end.x), rng.randf_range(bounds.position.y, bounds.end.y))
		if not floor_clear(center, 6.0, data, exclusions): continue
		var separated := true
		for previous in anchors:
			if center.distance_to(previous) < 18.0: separated = false
		if not separated: continue
		anchors.append(center)
		for fragment in range(rng.randi_range(3, 5)):
			var width := rng.randf_range(4.2, 6.5) if fragment == 0 else rng.randf_range(1.9, 3.3)
			var p := center if fragment == 0 else center + Vector2(rng.randf_range(-3.5, 3.5), rng.randf_range(-2.8, 2.8))
			if not floor_clear(p, width * 0.5, data, exclusions): continue
			_append(result, p, width, rng.randi_range(4, 11) if fragment == 0 else rng.randi_range(0, 3), -1, 0, polygon, data.sockets, data.wall_thickness, rng)
	if result.is_empty():
		for attempt in range(192):
			if result.size() >= 5: break
			var width := rng.randf_range(1.9, 2.7)
			var p := Vector2(rng.randf_range(bounds.position.x, bounds.end.x), rng.randf_range(bounds.position.y, bounds.end.y))
			if not floor_clear(p, width * 0.5, data, exclusions): continue
			_append(result, p, width, rng.randi_range(0, 3), -1, 0, polygon, data.sockets, data.wall_thickness, rng)
	return result

static func regions() -> Array[Rect2]:
	if not _regions.is_empty(): return _regions
	var image := ATLAS.get_image()
	if image.is_compressed(): image.decompress()
	for row in range(3):
		for column in range(4):
			var start := Vector2i(column * image.get_width() / 4, row * image.get_height() / 3)
			var end := Vector2i((column + 1) * image.get_width() / 4, (row + 1) * image.get_height() / 3)
			var low := end
			var high := start
			for y in range(start.y, end.y):
				for x in range(start.x, end.x):
					if image.get_pixel(x, y).a > 0.35:
						low = low.min(Vector2i(x, y))
						high = high.max(Vector2i(x + 1, y + 1))
			_regions.append(Rect2(Rect2i(low, high - low).grow(1).intersection(Rect2i(start, end - start))))
	return _regions

static func sprite_rect(stone: Dictionary, anchor: Vector2, zoom: float) -> Rect2:
	var source: Rect2 = regions()[int(stone.variant)]
	var width: float = stone.width * zoom
	var size := Vector2(width, width * source.size.y / source.size.x).round().max(Vector2.ONE)
	return Rect2((anchor - size * Vector2(0.5, 0.89)).round(), size)

static func draw(canvas: Node2D, stone: Dictionary, anchor: Vector2, zoom: float, biome: int = 1) -> void:
	var rect := sprite_rect(stone, anchor, zoom)
	if not canvas.get_viewport_rect().grow(rect.size.y).has_point(anchor): return
	var width: float = stone.width * zoom
	var shadow := PackedVector2Array()
	for i in range(12):
		var a := TAU * float(i) / 12.0
		shadow.append(anchor + Vector2(cos(a) * width * 0.44, sin(a) * width * 0.14))
	var shadow_ink := Color(0.035, 0.018, 0.012, 0.25)
	if biome == 1 and bool(stone.get("oxide_visible_seam", false)):
		shadow_ink = Color(0.035, 0.018, 0.012, 0.38)
	var art: Texture2D = ATLAS
	var tint := Color(0.90, 0.86, 0.82)
	if biome == 1 and bool(stone.get("oxide_visible_seam", false)):
		tint = Color(1.0, 0.91, 0.84)
	if biome == 7:
		shadow_ink = Color(0.018, 0.035, 0.05, 0.28)
		art = _glacial_rubble_atlas()
		tint = Color.WHITE
	elif biome == 4:
		tint = Color(0.43, 0.78, 1.22)
	canvas.draw_colored_polygon(shadow, shadow_ink)
	var shade: float = stone.tint
	canvas.draw_texture_rect_region(art, rect, regions()[int(stone.variant)], Color(tint.r * shade, tint.g * shade, tint.b * shade))
