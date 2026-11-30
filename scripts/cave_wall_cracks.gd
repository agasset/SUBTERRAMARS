extends RefCounted
## Existing crack artwork projected onto the room-wall authoring mesh.
## The finished resource remains a cached 2D room image.
const TEXTURES = [
	preload("res://assets/sprites/environment_final/oxidized/crack_01.png"),
	preload("res://assets/sprites/environment_final/oxidized/crack_02.png"),
	preload("res://assets/sprites/environment_final/oxidized/crack_03.png")]
const LIMIT := 8

static func layout(data: Dictionary, seed_value: int) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "room_wall_cracks_v1"])
	var inner: PackedVector2Array = data.inner
	var outer: PackedVector2Array = data.outer
	var lengths := PackedFloat32Array([0.0])
	for i in range(inner.size()): lengths.append(lengths[-1] + inner[i].distance_to(inner[(i + 1) % inner.size()]))
	var target := clampi(int(lengths[-1] / 85.0), 3, LIMIT)
	var result: Array[Dictionary] = []
	for attempt in range(160):
		if result.size() >= target: break
		var distance := rng.randf_range(0.0, lengths[-1])
		var i := 0
		while i < inner.size() - 1 and lengths[i + 1] < distance: i += 1
		var j := (i + 1) % inner.size()
		var length := lengths[i + 1] - lengths[i]
		if length < 0.001 or data.lower[i] > 0.0 or data.lower[j] > 0.0: continue
		var t := (distance - lengths[i]) / length
		var height := lerpf(data.heights[i], data.heights[j], t)
		if height < 9.0: continue # Preserve the low foreground cutaway.
		var width := rng.randf_range(7.0, 11.5)
		var size_y := minf(height * 0.64, width * 1.35)
		var point := inner[i].lerp(inner[j], t)
		if not preload("res://scripts/cave_rubble.gd").clear_passage(point, width * 0.5, data.sockets, data.wall_thickness * 2.0): continue
		var separated := true
		for previous in result:
			if point.distance_to(Vector2(previous.center.x, previous.center.z)) < (width + float(previous.width)) * 1.25: separated = false
		if not separated: continue
		var y := rng.randf_range(size_y * 0.5 + 0.8, height - size_y * 0.5 - 0.8)
		var tangent := (inner[j] - inner[i]).normalized()
		var inward := Vector2(-tangent.y, tangent.x)
		if inward.dot((inner[i] - outer[i]).lerp(inner[j] - outer[j], t)) < 0.0: inward = -inward
		result.append({"center": Vector3(point.x, y, point.y), "tangent": tangent, "inward": inward, "width": width, "height": size_y, "wall_height": height, "variant": rng.randi_range(0, 2)})
	return result

static func configure(material: ShaderMaterial, cracks: Array) -> void:
	var centers := PackedVector4Array()
	var bases := PackedVector4Array()
	var inward := PackedVector2Array()
	for crack in cracks:
		centers.append(Vector4(crack.center.x, crack.center.y, crack.center.z, float(crack.variant)))
		bases.append(Vector4(crack.tangent.x, crack.tangent.y, crack.width, crack.height))
		inward.append(crack.inward)
	centers.resize(LIMIT)
	bases.resize(LIMIT)
	inward.resize(LIMIT)
	material.set_shader_parameter("wall_crack_count", mini(cracks.size(), LIMIT))
	material.set_shader_parameter("wall_crack_centers", centers)
	material.set_shader_parameter("wall_crack_bases", bases)
	material.set_shader_parameter("wall_crack_inward", inward)
	for i in range(3): material.set_shader_parameter("wall_crack_%d" % i, TEXTURES[i])
