extends RefCounted
static var atlases: Array[Texture2D] = []
static var floor_meshes: Dictionary = {}
const MeshBuilder = preload("res://scripts/cave_wall_mesh.gd")

static func draw_gallery_relief(game, edges: Dictionary, fade: bool) -> void:
	# Fading exit stubs retain their existing alpha profile.
	if fade: return
	var contour: PackedVector2Array = edges.left.duplicate()
	var right: PackedVector2Array = edges.right.duplicate()
	right.reverse()
	contour.append_array(right)
	var origin: Vector2 = contour[0]
	for i in range(contour.size()): contour[i] -= origin
	draw_floor_relief(game,{"id":hash([edges.left,edges.right]),"position":origin,"contour":contour,"radius":35.0,"relief_margin":3.0,"relief_size":0.45},Color.WHITE)

static func draw_floor_relief(game, cave: Dictionary, tint: Color) -> void:
	var key := hash([game.world.seed,game.current_level,cave.id])
	var texture: Texture2D = game._get_cave_room_floor_texture(cave.id)
	if not floor_meshes.has(key):
		var top := MeshBuilder._builder()
		var sides := MeshBuilder._builder()
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([game.world.seed,cave.id,"floor_relief_v1"])
		var palette: Array = game.BIOME_ROCK[game._biome_at_depth(game.current_level)]
		var bounds := Rect2(cave.contour[0],Vector2.ZERO)
		for corner in cave.contour: bounds = bounds.expand(corner)
		for attempt in range(clampi(int(cave.radius),25,90)):
			var center: Vector2 = cave.position + Vector2(rng.randf_range(bounds.position.x,bounds.end.x),rng.randf_range(bounds.position.y,bounds.end.y))
			if not Geometry2D.is_point_in_polygon(center-cave.position,cave.contour) or game._distance_to_cave_boundary(center,cave)<float(cave.get("relief_margin",14.0)): continue
			if game._decoration_near_fixture(center,cave): continue
			var height := rng.randf_range(0.35,1.2)
			var radius := Vector2(rng.randf_range(4.0,10.0),rng.randf_range(3.0,7.0))
			radius *= float(cave.get("relief_size",1.0))
			var points := PackedVector2Array()
			var clear := true
			var corners := rng.randi_range(5,9)
			var rotation := rng.randf_range(0,TAU)
			for i in range(corners):
				var angle := rotation + float(i)*TAU/float(corners)
				var point := center + Vector2(cos(angle),sin(angle))*radius*rng.randf_range(0.78,1.15)
				if not Geometry2D.is_point_in_polygon(point-cave.position,cave.contour): clear = false
				points.append(point)
			if not clear: continue
			var ink := Color.WHITE * rng.randf_range(0.90,1.10)
			ink.a = 1.0
			var pivot: Vector2 = game._render_project_delta(center-cave.position)-Vector2(0,height)
			for i in range(points.size()):
				var a := points[i]
				var b := points[(i+1)%points.size()]
				var ground_a: Vector2 = game._render_project_delta(a-cave.position)
				var ground_b: Vector2 = game._render_project_delta(b-cave.position)
				var lift := Vector2(0,height)
				MeshBuilder._triangle(top,PackedVector2Array([pivot,ground_a-lift,ground_b-lift]),PackedColorArray([ink]),PackedVector2Array([game._floor_material_uv(center,texture),game._floor_material_uv(a,texture),game._floor_material_uv(b,texture)]))
				MeshBuilder._quad(sides,PackedVector2Array([ground_a,ground_b,ground_b-lift,ground_a-lift]),PackedColorArray([Color(palette[0]).darkened(0.1),Color(palette[0]).darkened(0.1),Color(palette[1]),Color(palette[1])]))
		if floor_meshes.size()>=512: floor_meshes.clear()
		floor_meshes[key] = [MeshBuilder._mesh(sides),MeshBuilder._mesh(top)]
	var meshes: Array = floor_meshes[key]
	var transform: Transform2D = game._render_mesh_transform(cave.position)
	for i in range(2):
		if meshes[i].get_surface_count()>0: game.draw_mesh(meshes[i],null if i==0 else texture,transform,tint)

# Persistent deterministic placements; rendering never changes navigation.
static func ensure(game, animated := false) -> void:
	var room_profiles = preload("res://scripts/room_profile_distribution.gd")
	room_profiles.ensure(game.world, game.current_level)
	if game.world.has("ambience_v1"):
		preload("res://scripts/cave_wet_features.gd").migrate_drips(game)
		preload("res://scripts/biome_landmarks.gd").ensure(game)
		preload("res://scripts/ancient_ruins.gd").ensure(game)
		return
	var details: Array = []
	var missing_oxide_kinds: Array[int] = []
	if game._biome_at_depth(game.current_level) == 1:
		missing_oxide_kinds.assign([0, 1, 2, 3])
	var mask: PackedByteArray = game.world.walkable_mask.duplicate()
	var grid: Vector2i = game.world.grid_size
	var step: float = game.world.cell_size
	for cave in game.world.caves:
		if animated: await game.get_tree().process_frame
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([game.world.seed, cave.id, "biome_ambience_v1"])
		var profile_name: String = room_profiles.profile(game.world, game.current_level, cave)
		var bounds := Rect2(cave.position + cave.contour[0], Vector2.ZERO)
		for corner in cave.contour: bounds = bounds.expand(cave.position + corner)
		var placed: Array = []
		var cluster_centers: Array[Vector2] = []
		if int(cave.get("size_class", 1)) == 2:
			for cluster_attempt in range(24):
				if cluster_centers.size() >= 3: break
				var cluster_point := Vector2(rng.randf_range(bounds.position.x, bounds.end.x), rng.randf_range(bounds.position.y, bounds.end.y))
				if not game._point_inside_cave_id(cluster_point, cave.id) or game._distance_to_cave_boundary(cluster_point, cave) < 70.0: continue
				var separated := true
				for center in cluster_centers:
					if center.distance_to(cluster_point) < 100.0: separated = false
				if separated: cluster_centers.append(cluster_point)
		var target := clampi(int(cave.radius / 12.0), 4, 10)
		target = maxi(2, roundi(float(target) * room_profiles.sparse_density(profile_name)))
		for attempt in range(384):
			if placed.size() >= target: break
			var raw_point: Vector2
			if not cluster_centers.is_empty() and rng.randf() < 0.78:
				var center_index := mini(int(placed.size() / 3), cluster_centers.size() - 1)
				raw_point = cluster_centers[center_index] + Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(30.0, 62.0)
			else:
				raw_point = Vector2(rng.randf_range(bounds.position.x, bounds.end.x), rng.randf_range(bounds.position.y, bounds.end.y))
			var cell := Vector2i((raw_point / step).floor())
			var point := (Vector2(cell) + Vector2.ONE * 0.5) * step
			var kind: int = room_profiles.object_kind(rng, profile_name)
			if not missing_oxide_kinds.is_empty() and int(cave.id) != int(game.world.entry):
				kind = missing_oxide_kinds[attempt % missing_oxide_kinds.size()]
			var radius := 2 if kind == 1 else 1
			if not game._point_inside_cave_id(point,cave.id) or game._distance_to_cave_boundary(point,cave) < 22: continue
			if point.distance_to(game.unit_position) < 30 or game._decoration_near_fixture(point,cave): continue
			if kind == 3 and missing_oxide_kinds.has(3) and preload("res://scripts/cave_wet_features.gd").wall_anchor(game, cave, point).is_empty(): continue
			if (cave.id == game.descent_access or cave.id == game.world.entry) and point.distance_to(game._level_access_position(cave.id)) < 42: continue
			var clear := true
			# A complete open ring around the blocked footprint guarantees a detour.
			for y in range(-radius,radius+1):
				for x in range(-radius,radius+1):
					var c := cell + Vector2i(x,y)
					if c.x < 0 or c.y < 0 or c.x >= grid.x or c.y >= grid.y or mask[c.y*grid.x+c.x] == 0: clear = false
			for sites in [game.flora_sites,game.fauna_sites,game.material_sites]:
				if sites.has(cave.id) and point.distance_to(sites[cave.id]) < 28: clear = false
			for rock in game.world.get("solid_room_rocks_v1",[]):
				if point.distance_to(rock.position) < (28 if kind == 1 else 22): clear = false
			for other in placed:
				if point.distance_to(other.position) < (32 if kind == 1 or other.kind == 1 else 24): clear = false
				if preload("res://scripts/prop_spacing.gd").overlaps(game._procedural_test_floor_point(point),Vector2(26,30),game._procedural_test_floor_point(other.position),Vector2(26,30)): clear = false
			for pool in game._room_surface_details(cave):
				if point.distance_to(pool.position) < 26: clear = false
			if not clear: continue
			var blocked: Array[Vector2i] = [cell]
			if kind == 1: blocked.append_array([cell+Vector2i.LEFT,cell+Vector2i.RIGHT])
			for c in blocked: mask[c.y*grid.x+c.x] = 0
			var item := {"position":point,"kind":kind,"cave_id":cave.id,"variant":rng.randi_range(0,2),"blocked_cells":blocked}
			placed.append(item)
			details.append(item)
			missing_oxide_kinds.erase(kind)
	game.world.walkable_mask = mask
	game.world["ambience_v1"] = details
	game.fauna_safe_paths.clear()
	preload("res://scripts/cave_wet_features.gd").migrate_drips(game)
	preload("res://scripts/biome_landmarks.gd").ensure(game)
	preload("res://scripts/ancient_ruins.gd").ensure(game)

# Phase 21: biome-specific illustrated cave formations. The world placement and blocked
# grid cells remain unchanged; only the art for kinds 0, 1 and 2 is replaced.
static var illustrated_cache: Dictionary = {}

static func _biome_key(game) -> String:
	match game._biome_at_depth(game.current_level):
		4: return "crystalline"
		7: return "glacial"
		10: return "gardens"
		13: return "geothermal"
		16: return "biological"
		19: return "threshold"
		20: return "core"
		_: return "oxidized"

static func _has_opaque_light_corners(image: Image) -> bool:
	if image == null or image.is_empty():
		return true
	var w: int = image.get_width()
	var h: int = image.get_height()
	if w < 2 or h < 2:
		return true
	var pale: int = 0
	for p in [Vector2i(0,0), Vector2i(w-1,0), Vector2i(0,h-1), Vector2i(w-1,h-1)]:
		var c: Color = image.get_pixelv(p)
		if c.a > 0.94 and c.r > 0.66 and c.g > 0.66 and c.b > 0.66 and absf(c.r-c.g) < 0.12 and absf(c.g-c.b) < 0.12:
			pale += 1
	return pale >= 3

static func _illustrated_texture(biome: String, kind: String, variant: int) -> Texture2D:
	var unified_profile: int = {"oxidized":1,"crystalline":4,"glacial":7,"gardens":10,"geothermal":13,"biological":16,"threshold":19,"core":20}.get(biome,1)
	var unified_source: String = preload("res://scripts/crystalline_mirror_art.gd").catalogue_source_for_category(kind,variant-1)
	var unified_art := preload("res://scripts/biome_art.gd").object_for_source(unified_profile,unified_source)
	if unified_art != null: return unified_art
	var cache_key := "%s/%s_%02d" % [biome, kind, variant]
	if illustrated_cache.has(cache_key):
		return illustrated_cache[cache_key]
	var category: String = {"gem": "gem", "spike": "spike", "pit": "pit"}.get(kind, kind)
	var collection := "ambient_variants" if biome == "glacial" else "environment_hd"
	var path: String = "res://assets/sprites/%s/%s/%s_%02d.png" % [collection, biome, category, variant]
	var raw_image: Image = Image.new()
	var result: Texture2D = null
	if raw_image.load(path) == OK and not raw_image.is_empty():
		if not _has_opaque_light_corners(raw_image):
			result = ImageTexture.create_from_image(raw_image)
	else:
		result = load(path) as Texture2D
		if result != null:
			var fallback_image: Image = result.get_image()
			if fallback_image != null and _has_opaque_light_corners(fallback_image):
				result = null
	if result == null:
		push_warning("FASE32: imatge ambiental omesa per falta d'alpha: " + path)
	illustrated_cache[cache_key] = result
	return result

static func draw(game, detail: Dictionary, force_hole: bool = false) -> void:
	if detail.get("landmark", false):
		if game._biome_at_depth(game.current_level) == 1:
			game._draw_oxidized_landmark(detail)
		else:
			preload("res://scripts/biome_landmarks.gd").draw(game, detail)
		return
	var profile: int = [1,4,7,10,13,16,19,20].find(game._biome_at_depth(game.current_level))
	var kind: int = 2 if force_hole else int(detail.kind)
	if kind == 3:
		if atlases.is_empty():
			atlases.assign([load("res://assets/sprites/ambient_coves_1.png"), load("res://assets/sprites/ambient_coves_2.png")])
		var atlas: Texture2D = atlases[0 if profile < 4 else 1]
		preload("res://scripts/cave_wet_features.gd").draw_drip(game, detail, atlas, profile)
		return
	if kind < 0 or kind > 2:
		return
	# The fixed generated variant is combined with the procedural world seed so that
	# an existing run keeps its scenery consistent while new runs vary.
	var kind_name: String = ["gem", "spike", "pit"][kind]
	var biome := _biome_key(game)
	var px: Vector2 = detail.position
	var choice: int = posmod(hash([game.world.seed, game.current_level, detail.get("cave_id", -1), px, kind, detail.get("variant", 0)]), 10) + 1
	var sprite: Texture2D = null
	var diagnostic_path: String = ""
	if biome == "crystalline" and not game._uses_room_art_variants():
		sprite = game._crystalline_object_texture(kind_name,choice-1)
	elif biome == "oxidized":
		var original_path := "res://assets/sprites/environment_hd/oxidized/gem_%02d.png" % choice
		if kind == 1: original_path = "res://assets/sprites/environment_final/oxidized/spike_01.png"
		if kind == 2: original_path = "res://assets/sprites/environment_final/oxidized/pit_01.png"
		var unique_path: String = str(detail.get("oxide_art_v4",game._unique_room_prop_path(detail,"ambience_v1",original_path)))
		diagnostic_path = unique_path
		sprite = game._environment_verified_texture(unique_path)
		if sprite == null: return
		kind = 2 if "/pit_" in unique_path else (0 if "/gem_" in unique_path else 1)
	elif biome == "glacial" and not game._uses_room_art_variants():
		# Glacial uses the complete approved Oxidized-derived mirror set.
		# Do not fall back to the older parallel Glacial/Crystalline art.
		sprite = game._glacial_ambient_texture(kind_name, choice - 1)
	elif biome in ["crystalline","glacial","gardens","geothermal","biological","threshold","core"] and game._uses_room_art_variants():
		var source: String = game._unique_room_prop_path(detail,"ambience_v1","")
		sprite = preload("res://scripts/biome_art.gd").object_for_source(game._biome_at_depth(game.current_level),source)
		if sprite == null: sprite = game._hd_environment_sprite(kind_name,choice-1)
	elif biome == "gardens" and kind == 1:
		sprite = game._hd_environment_sprite("spike", choice - 1)
	elif biome == "gardens" and kind == 0:
		sprite = game._hd_environment_sprite("gem", choice - 1)
	elif biome == "gardens" and kind == 2:
		sprite = game._hd_environment_sprite("pit", choice - 1)
	elif kind == 0:
		sprite = game._hires_v2_texture("gem", choice - 1)
	else:
		sprite = game._hd_environment_sprite(kind_name,choice-1) if game._procedural_gallery_test and biome=="crystalline" else _illustrated_texture(biome, kind_name, choice)
	if sprite == null:
		return
	var dimensions := sprite.get_size()
	if dimensions.x <= 0.0 or dimensions.y <= 0.0:
		return
	var base_widths: Array[float] = [17.0, 23.0, 23.0]
	# La variant escull un sprite diferent, no un factor d'escala addicional.
	var width: float = base_widths[kind] * game.zoom_level
	# Only small rocky formations, not gems, pits, or landmark sprites.
	if (biome == "oxidized" or (biome in ["crystalline","glacial","gardens","geothermal","biological","threshold","core"] and game._uses_room_art_variants())) and kind in [0,1]:
		var visible_width: float = float(detail.get("rock_visible_width_v3", 0.0))
		var actual_width: float = visible_width if visible_width > 0.0 else base_widths[kind] * float(detail.get("rock_visual_scale_v1", 1.0))
		game._draw_oxidized_rock_visible(sprite, px, actual_width, 0.93, diagnostic_path, "ambient" if visible_width > 0.0 else "ambient fallback")
		return
	var image_size: Vector2 = Vector2(width, width * dimensions.y / dimensions.x)
	var ground_anchor: Vector2 = game._world_to_screen(px)
	# Put the bottom of upright formations at ground contact; center shallow pits.
	var pivot_y: float = 0.93 if kind == 0 or kind == 1 else 0.60
	var box := Rect2((ground_anchor - image_size * Vector2(0.5, pivot_y)).round(), image_size)
	game.draw_texture_rect(sprite, box, false, Color.WHITE)
