extends SceneTree
## Generates one pixel-preserving crystalline counterpart for every Oxidized
## scenery object used by the catalogue, plus the 21 canonical wall pieces.
const Objects = preload("res://scripts/biome_object_library.gd")
const Mirror = preload("res://scripts/crystalline_mirror_art.gd")

func _initialize() -> void:
	var sources: Dictionary = {}
	for entry: Dictionary in Objects.entries(1):
		var path := str(entry.path)
		if path.begins_with("res://assets/gallery_lights/") or "/landmark_" in path or "/mineral_rocks/" in path:
			continue # Shared lamps, distinct landmarks and individually illustrated mineral art stay untouched.
		sources[path] = true
	for path: String in Mirror.wall_sources():
		sources[path] = true
	var made := 0
	var failures: Array[String] = []
	for source_path: String in sources:
		if _make_counterpart(source_path):
			made += 1
		else:
			failures.append(source_path)
	print("CRYSTALLINE_MIRRORS generated=", made, " source_objects=", sources.size(), " failures=", failures.size())
	for path: String in failures:
		push_error("Crystalline adaptation failed: " + path)
	quit(1 if not failures.is_empty() else 0)

func _make_counterpart(source_path: String) -> bool:
	var image := Image.new()
	if image.load(ProjectSettings.globalize_path(source_path)) != OK or image.is_empty():
		return false
	image.convert(Image.FORMAT_RGBA8)
	var width := image.get_width()
	var height := image.get_height()
	var pixels := image.duplicate()
	var seed: int = absi(hash(source_path)) % 997
	for y in range(height):
		for x in range(width):
			var original: Color = pixels.get_pixel(x, y)
			if original.a <= 0.0:
				continue
			var light: float = original.get_luminance()
			var shaped := clampf((light - 0.025) / 0.88, 0.0, 1.0)
			shaped = shaped * shaped * (3.0 - 2.0 * shaped)
			# Deep violet-blue shadows, indigo facets and pale cyan crystal tips.
			var hue := lerpf(0.755, 0.535, shaped)
			var saturation := clampf(0.50 + original.s * 0.34, 0.48, 0.84)
			var value := clampf(0.035 + pow(light, 0.88) * 0.97, 0.025, 0.99)
			# Existing upper-left highlights become sharp, icy facet glints.
			if light > 0.20:
				var left_light: float = pixels.get_pixel(maxi(0, x - 1), y).get_luminance()
				var upper_light: float = pixels.get_pixel(x, maxi(0, y - 1)).get_luminance()
				var edge_glint: float = maxf(light - left_light, light - upper_light)
				if edge_glint > 0.105:
					hue = 0.535
					saturation *= 0.58
					value = minf(1.0, value + minf(0.19, edge_glint * 0.62))
			# A few deterministic points add crystal sparkle without changing shape.
			elif light > 0.10 and posmod(x * 31 + y * 17 + seed, 173) == 0:
				hue = 0.53
				saturation = 0.35
				value = minf(0.78, value + 0.18)
			image.set_pixel(x, y, Color.from_hsv(hue, saturation, value, original.a))
	_add_crystal_facets(image, pixels, source_path)
	var output_path: String = Mirror.counterpart_path(source_path)
	if output_path.is_empty():
		return false
	var absolute_path := ProjectSettings.globalize_path(output_path)
	var directory := absolute_path.get_base_dir()
	if DirAccess.make_dir_recursive_absolute(directory) != OK and not DirAccess.dir_exists_absolute(directory):
		return false
	return image.save_png(absolute_path) == OK

func _add_crystal_facets(image: Image, source: Image, source_path: String) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = absi(hash([source_path, "facet_layout"]))
	var width := image.get_width()
	var height := image.get_height()
	var bounds := source.get_used_rect()
	if not bounds.has_area():
		return
	var count := clampi(roundi(float(width) / 40.0), 5, 20)
	if source_path.contains("/walls/"):
		count = clampi(roundi(float(width) / 30.0), 8, 26)
	if source_path.contains("/gallery_entrances/"):
		count = clampi(roundi(float(width) / 62.0), 3, 10)
	var is_mouth := source_path.contains("/gallery_entrances/")
	for shard in range(count):
		var anchor := Vector2i.ZERO
		var found := false
		for attempt in range(45):
			var x := random.randi_range(bounds.position.x, bounds.end.x - 1)
			var y := random.randi_range(bounds.position.y, bounds.end.y - 1)
			if is_mouth and y > height * 0.62 and x > width * 0.24 and x < width * 0.76:
				continue # Keep the gallery aperture dark and open.
			if source.get_pixel(x, y).get_luminance() < 0.14:
				continue # Do not fill pits, tunnel mouths or deep seams.
			anchor = Vector2i(x, y)
			found = true
			break
		if not found:
			continue
		var shard_height := clampf(float(width) * random.randf_range(0.045, 0.095), 5.0, 58.0)
		var shard_width := shard_height * random.randf_range(0.28, 0.62)
		var tip := Vector2(anchor) + Vector2(random.randf_range(-shard_width * 0.2, shard_width * 0.2), -shard_height * 0.54)
		var left := Vector2(anchor) + Vector2(-shard_width * 0.5, shard_height * 0.46)
		var center := Vector2(anchor) + Vector2(shard_width * 0.04, shard_height * 0.12)
		var right := Vector2(anchor) + Vector2(shard_width * 0.5, shard_height * 0.46)
		_blend_triangle(image, source, tip, left, center, Color("c6f4ff"))
		_blend_triangle(image, source, tip, center, right, Color("72cde8"))

func _blend_triangle(image: Image, source: Image, a: Vector2, b: Vector2, c: Vector2, facet: Color) -> void:
	var left := clampi(floori(minf(a.x, minf(b.x, c.x))), 0, image.get_width() - 1)
	var right := clampi(ceili(maxf(a.x, maxf(b.x, c.x))), 0, image.get_width() - 1)
	var top := clampi(floori(minf(a.y, minf(b.y, c.y))), 0, image.get_height() - 1)
	var bottom := clampi(ceili(maxf(a.y, maxf(b.y, c.y))), 0, image.get_height() - 1)
	var area := (b - a).cross(c - a)
	if absf(area) < 0.001:
		return
	for y in range(top, bottom + 1):
		for x in range(left, right + 1):
			var point := Vector2(x + 0.5, y + 0.5)
			var w0 := (b - point).cross(c - point) / area
			var w1 := (c - point).cross(a - point) / area
			var w2 := 1.0 - w0 - w1
			if w0 < 0.0 or w1 < 0.0 or w2 < 0.0:
				continue
			var original := source.get_pixel(x, y)
			if original.a < 0.45 or original.get_luminance() < 0.06:
				continue
			var base := image.get_pixel(x, y)
			var mixed := base.lerp(facet, 0.92)
			mixed.a = base.a
			image.set_pixel(x, y, mixed)
