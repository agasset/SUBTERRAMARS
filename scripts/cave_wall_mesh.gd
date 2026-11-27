extends RefCounted

# Immutable, world-anchored render geometry. No navigation/discovery state here.
const WALL = preload("res://assets/textures/paret_gruta.png")
const FORMATIONS = preload("res://assets/sprites/formacions_gruta.png")

static func _builder() -> Dictionary:
	return {"vertices": [], "colors": [], "uvs": []}

static func _triangle(builder: Dictionary, points: PackedVector2Array,
		colors: PackedColorArray, uvs: PackedVector2Array = PackedVector2Array()) -> void:
	for index in range(3):
		builder.vertices.append(Vector3(points[index].x, points[index].y, 0))
		builder.colors.append(colors[index] if colors.size() == 3 else colors[0])
		builder.uvs.append(uvs[index] if uvs.size() == 3 else Vector2.ZERO)

static func _quad(builder: Dictionary, points: PackedVector2Array,
		colors: PackedColorArray, uvs: PackedVector2Array = PackedVector2Array()) -> void:
	for index in [0, 1, 2, 0, 2, 3]:
		builder.vertices.append(Vector3(points[index].x, points[index].y, 0))
		builder.colors.append(colors[index] if colors.size() == 4 else colors[0])
		builder.uvs.append(uvs[index] if uvs.size() == 4 else Vector2.ZERO)

static func _stroke(builder: Dictionary, a: Vector2, b: Vector2, color: Color, width: float) -> void:
	var offset := (b - a).orthogonal().normalized() * width * 0.5
	_quad(builder, PackedVector2Array([a - offset, b - offset, b + offset, a + offset]), PackedColorArray([color]))

static func _mesh(builder: Dictionary) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if builder.vertices.is_empty():
		return mesh
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array(builder.vertices)
	arrays[Mesh.ARRAY_COLOR] = PackedColorArray(builder.colors)
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array(builder.uvs)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

static func build_group(spans: Array, origin: Vector2, palette: Array, seed_value: int, fade: bool) -> Array:
	var builders := [_builder(), _builder(), _builder(), _builder()]
	for span in spans:
		var opacity := 1.0 - smoothstep(0.62, 1.0, float(span[3])) if fade else 1.0
		if opacity <= 0.01:
			continue
		var pieces := _build_arrays(span[0], span[1], float(span[2]), palette, seed_value)
		var delta: Vector2 = span[0] - origin
		var offset := Vector3(delta.x, delta.y * 0.5, 0)
		for i in range(4):
			var piece: Dictionary = pieces[i]
			for j in range(piece.vertices.size()):
				builders[i].vertices.append(piece.vertices[j] + offset)
				var ink: Color = piece.colors[j]
				ink.a *= opacity
				builders[i].colors.append(ink)
				builders[i].uvs.append(piece.uvs[j])
	return [_mesh(builders[0]), _mesh(builders[1]), _mesh(builders[2]), _mesh(builders[3])]

static func build(start: Vector2, finish: Vector2, direction: float, palette: Array, seed_value: int) -> Array:
	var pieces := _build_arrays(start, finish, direction, palette, seed_value)
	return [_mesh(pieces[0]), _mesh(pieces[1]), _mesh(pieces[2]), _mesh(pieces[3])]

static func _build_arrays(start: Vector2, finish: Vector2, direction: float, palette: Array, seed_value: int) -> Array:
	var count := maxi(1, ceili(start.distance_to(finish) / 3.5))
	var foot := PackedVector2Array()
	var crest := PackedVector2Array()
	var ledge := PackedVector2Array()
	var faces := _builder()
	var strokes := _builder()
	var formations := _builder()
	var wall_rocks := _builder()
	var shade := Color(palette[2]).lightened(0.08)
	var dark := Color(palette[0]).darkened(0.35)
	for i in range(count + 1):
		var point := start.lerp(finish, float(i) / count)
		var phase := float(posmod(seed_value, 997))
		# V2.7: perfil mineral continu en coordenades globals.
		# Barreja de freqüències amples, mitjanes i fractures curtes, sense
		# peces rectangulars afegides ni salts entre trams adjacents.
		var noise_value := 0.5 + sin(point.x * 0.12 + point.y * 0.08 + phase) * 0.28 + sin(point.x * 0.31 - point.y * 0.18) * 0.12
		var fracture := sin(point.x * 0.51 + point.y * 0.29 + phase * 0.37) * 0.55
		fracture += sin(point.x * 0.88 - point.y * 0.47 + phase * 0.21) * 0.23
		var chipped := snappedf(fracture, 0.35)
		var height := (7.0 if direction > 0 else 17.0) * (0.72 + noise_value * 0.56)
		height = maxf(3.5, height + chipped * (1.15 if direction > 0 else 2.35))
		var delta := point - start
		var ground := Vector2(delta.x, delta.y * 0.5)
		foot.append(ground)
		var relief := snappedf(sin(point.x * 0.24 + point.y * 0.17 + phase) * 1.25 + fracture * 0.65, 0.25)
		var top := ground + Vector2(relief * 0.55, direction * height)
		crest.append(top)
		ledge.append(ground.lerp(top,0.52) + Vector2(relief, -absf(relief)*0.6))
	# V2.4: una sola superficie continua per segment. Les facetes superposades
	# de V2.1 produien artefactes rectangulars sobre la silueta.
	# Mantenim les UV i la textura existents, i afegim fractures subtils.
	for i in range(count):
		var p := start.lerp(finish, float(i) / count)
		var q := start.lerp(finish, float(i + 1) / count)
		# V2.8: projeccio de textura ancorada al mon, amb distorsio suau.
		# Els mateixos punts globals produeixen els mateixos UV a les unions.
		var phase_i := float(posmod(seed_value, 997))
		var u := (p.x + p.y) / 22.0 + sin(p.x * 0.067 - p.y * 0.093 + phase_i * 0.13) * 0.075
		var v := (q.x + q.y) / 22.0 + sin(q.x * 0.067 - q.y * 0.093 + phase_i * 0.13) * 0.075
		var grain := clampf(0.5 + sin(p.x * 0.23 + p.y * 0.31 + phase_i) * 0.26 + sin(p.x * 0.39 - p.y * 0.17 + phase_i * 0.31) * 0.17, 0.0, 1.0)
		var height_shift_a := sin(p.x * 0.11 + p.y * 0.09 + phase_i * 0.12) * 0.065
		var height_shift_b := sin(q.x * 0.11 + q.y * 0.09 + phase_i * 0.12) * 0.065
		var lower_ink := dark.lerp(Color(palette[1]).darkened(0.24), 0.26 + grain * 0.22)
		var upper_ink := Color(palette[1]).lerp(shade, 0.18 + grain * 0.20)
		# Cap triangul ni bloc opac afegit damunt la cara: evita els quadrats.
		_quad(faces, PackedVector2Array([foot[i], foot[i + 1], crest[i + 1], crest[i]]),
			PackedColorArray([lower_ink, lower_ink, upper_ink, upper_ink]),
			PackedVector2Array([Vector2(u, 0.86 + height_shift_a), Vector2(v, 0.86 + height_shift_b), Vector2(v, 0.03 + height_shift_b), Vector2(u, 0.03 + height_shift_a)]))
		# Remat prim continu que segueix estrictament el perfil de la paret.
		var cap_offset := Vector2(0.0, direction * 1.65)
		_quad(faces, PackedVector2Array([crest[i], crest[i + 1], crest[i + 1] + cap_offset, crest[i] + cap_offset]),
			PackedColorArray([upper_ink, upper_ink, shade, shade]),
			PackedVector2Array([Vector2(u, 0.04 + height_shift_a), Vector2(v, 0.04 + height_shift_b), Vector2(v, 0.12 + height_shift_b), Vector2(u, 0.12 + height_shift_a)]))
		# V3.3: la cara rocosa de base no necessita ratlles decoratives.
		# Els macroblocs es generen a part, sobre la paret, més avall.
		_stroke(strokes, foot[i], foot[i + 1], Color(0.035, 0.017, 0.015, 0.30), 0.34)

	# V3.5: peces de PARET pixel art, no roques decoratives.
	# Recuperem els trams ja aprovats; la malla continua fa de suport.
	# Es dibuixen al mateix grup (index 3) amb atlas transparent 3x2.
	var wall_length := start.distance_to(finish)
	if wall_length >= 8.0 and direction < 0.0:
		var piece_count := maxi(1, floori(wall_length / 14.0))
		for piece_index in range(piece_count):
			var fraction := (float(piece_index) + 0.5) / float(piece_count)
			var world_point := start.lerp(finish, fraction)
			var piece_key := posmod(hash([seed_value, Vector2i(floori(world_point.x / 7.0), floori(world_point.y / 7.0)), "v35-wall"]), 32749)
			if piece_key % 7 == 0:
				continue
			var index := mini(count, roundi(fraction * float(count)))
			var wall_height := absf(crest[index].y - foot[index].y)
			var span_size := wall_length / float(piece_count)
			var size_x := minf(span_size * (1.28 + float(piece_key % 4) * 0.07), 29.0)
			var size_y := maxf(12.0, wall_height * (1.20 + float(piece_key % 3) * 0.10))
			var local_ground := Vector2((world_point - start).x, (world_point - start).y * 0.5)
			# El peu reposa sobre el terra, mentre la capçalera sobresurt del mur.
			var rect := Rect2(local_ground - Vector2(size_x * 0.5, size_y * 0.89), Vector2(size_x, size_y))
			var tile := piece_key % 6
			var col := tile % 3
			var row := floori(float(tile) / 3.0)
			var uv0 := Vector2(float(col) / 3.0, float(row) / 2.0)
			var uv1 := uv0 + Vector2(1.0 / 3.0, 1.0 / 2.0)
			# Rebaixem la saturacio visual perquè encaixi amb la roca fosca.
			var tint := Color(0.76, 0.73, 0.72, 0.96)
			_quad(wall_rocks, PackedVector2Array([rect.position,
				Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]),
				PackedColorArray([tint]), PackedVector2Array([uv0,
				Vector2(uv1.x, uv0.y), uv1, Vector2(uv0.x, uv1.y)]))

	var cell_size := Vector2(FORMATIONS.get_size()) / Vector2(4, 2)
	for i in range(1, count - 1):
		var point := start.lerp(finish, float(i) / count)
		var key := posmod(hash([seed_value, Vector2i(point.floor()), "speleothems_v1"]), 1000)
		if i % 3 != 1 or key % 5 > 2:
			continue
		var hanging := key % 2 == 0
		var source := Rect2(Vector2(key % 4, 0 if hanging else 1) * cell_size, cell_size)
		var face_height := absf(crest[i].y - foot[i].y)
		var size := Vector2.ONE * minf(face_height * (0.62 + float(key % 17) / 100.0), 12.0)
		var face_top := crest[i] if direction < 0 else foot[i]
		var attachment := face_top if hanging else foot[i]
		var anchor := Vector2(0.5, 0.18 if hanging else 0.85)
		var rect := Rect2(attachment - size * anchor, size)
		var tint := Color(palette[1]).lerp(Color(palette[2]), 0.65)
		var texture_size := Vector2(FORMATIONS.get_size())
		_quad(formations, PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]),
			PackedColorArray([tint]), PackedVector2Array([source.position / texture_size,
			Vector2(source.end.x, source.position.y) / texture_size, source.end / texture_size,
			Vector2(source.position.x, source.end.y) / texture_size]))
	return [faces, strokes, formations, wall_rocks]
