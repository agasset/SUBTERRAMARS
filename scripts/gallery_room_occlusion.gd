extends RefCounted
## Visual-only mask of the projected room floor and real 3D rock geometry.
## Shared by the gallery test and campaign. No changes to navigation or sockets.
const PIXELS_PER_UNIT: float = 4.0
const Projector = preload("res://scripts/scenery_occlusion.gd")

static func make_room_mask(floor: PackedVector2Array, faces: Array, extra_meshes: Array = []) -> Dictionary:
	var polygons: Array[PackedVector2Array] = []
	if floor.size() >= 3:
		polygons.append(floor)
	for face in faces:
		var points: PackedVector2Array = face.points
		if points.size() >= 3:
			polygons.append(points)
	# The full room authoring viewport can also contain ceiling teeth/rock relief.
	# Use its actual vertices, not a convex hull which would hide concave exits.
	for extra in extra_meshes:
		var mesh: ArrayMesh = extra.mesh
		var transform: Transform3D = extra.transform
		for surface in range(mesh.get_surface_count()):
			if mesh.surface_get_primitive_type(surface) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var arrays: Array = mesh.surface_get_arrays(surface)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var count: int = vertices.size() if indices.is_empty() else indices.size()
			for i in range(0, count - 2, 3):
				var a := Projector.project(transform * vertices[i if indices.is_empty() else indices[i]])
				var b := Projector.project(transform * vertices[i + 1 if indices.is_empty() else indices[i + 1]])
				var c := Projector.project(transform * vertices[i + 2 if indices.is_empty() else indices[i + 2]])
				if absf((b - a).cross(c - a)) > 0.00001:
					polygons.append(PackedVector2Array([a, b, c]))
	return make_mask(polygons)

static func make_mask(polygons: Array[PackedVector2Array]) -> Dictionary:
	var bounds := Rect2()
	var first := true
	for polygon in polygons:
		for p in polygon:
			if first:
				bounds = Rect2(p, Vector2.ZERO)
				first = false
			else:
				bounds = bounds.expand(p)
	if first:
		return {}
	# One transparent texel of padding for stable placement at fractional positions.
	var origin := Vector2i(floori(bounds.position.x * PIXELS_PER_UNIT) - 1, floori(bounds.position.y * PIXELS_PER_UNIT) - 1)
	var end := Vector2i(ceili(bounds.end.x * PIXELS_PER_UNIT) + 1, ceili(bounds.end.y * PIXELS_PER_UNIT) + 1)
	var size := end - origin
	if size.x < 1 or size.y < 1:
		return {}
	var mask := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	mask.fill(Color(0.0, 0.0, 0.0, 0.0))
	for polygon in polygons:
		_rasterize(mask, polygon, origin)
	return {"image": mask, "origin": origin}

static func _rasterize(image: Image, polygon: PackedVector2Array, origin: Vector2i) -> void:
	if polygon.size() < 3:
		return
	var points := PackedVector2Array()
	var low: float = INF
	var high: float = -INF
	for p in polygon:
		var q: Vector2 = p * PIXELS_PER_UNIT - Vector2(origin)
		points.append(q)
		low = minf(low, q.y)
		high = maxf(high, q.y)
	if high - low <= 0.00001:
		return
	# Even-odd fill of each triangle (and the possibly concave floor polygon).
	# Paint the union, not the hull; preserve empty space outside the rock.
	var epsilon := minf(0.001, (high - low) * 0.25)
	for row in range(maxi(0, floori(low)), mini(image.get_height(), ceili(high))):
		var y := clampf(float(row) + 0.5, low + epsilon, high - epsilon)
		var crossings := PackedFloat32Array()
		for i in range(points.size()):
			var a: Vector2 = points[i]
			var b: Vector2 = points[(i + 1) % points.size()]
			if (a.y > y) != (b.y > y):
				crossings.append(a.x + (b.x - a.x) * (y - a.y) / (b.y - a.y))
		crossings.sort()
		for i in range(0, crossings.size() - 1, 2):
			var left := maxi(0, floori(crossings[i]))
			var right := mini(image.get_width(), ceili(crossings[i + 1]))
			if right > left:
				# One mask texel of clearance accounts for fractional placement and
				# avoids a thin roof-colored fringe on an otherwise opaque wall.
				var guarded := Rect2i(left - 1, row - 1, right - left + 2, 3).intersection(Rect2i(Vector2i.ZERO, image.get_size()))
				image.fill_rect(guarded, Color.WHITE)

static func placement(mask: Dictionary, projected_origin: Vector2) -> Vector2i:
	# Round only once, in mask texels. Independent of pan and zoom.
	return Vector2i((projected_origin * PIXELS_PER_UNIT).round()) + Vector2i(mask.origin)

static func compose(size: Vector2i, entries: Array) -> ImageTexture:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	var bounds := Rect2i(Vector2i.ZERO, size)
	for entry in entries:
		var source: Image = entry.image
		var destination: Vector2i = entry.position
		var overlap := Rect2i(destination, source.get_size()).intersection(bounds)
		if overlap.size.x <= 0 or overlap.size.y <= 0:
			continue
		# Transparent parts of a second room must not erase the first room.
		image.blend_rect(source, Rect2i(overlap.position - destination, overlap.size), overlap.position)
	return ImageTexture.create_from_image(image)
