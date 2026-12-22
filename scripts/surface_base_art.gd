extends RefCounted

# Passive exterior dressing. The elevator/player and all world state stay in main.
const LANDSCAPES := [
	preload("res://assets/textures/terreny_marcia_isometric.png"),
	preload("res://assets/textures/superficie_basalt.png"),
	preload("res://assets/textures/superficie_dunes.png"),
]
const ROCK_TINTS := [Color("ad7056"), Color("875759"), Color("d19359")]

static func landscape_index(seed_value: int) -> int:
	return posmod(seed_value, LANDSCAPES.size())
const BASE_ATLAS = preload("res://assets/sprites/base_superficie_v2.png")
const SHUTTLE = preload("res://assets/sprites/nau_trasllat.png")
const TRANSFER := {"point": Vector2(-182, -510), "width": 172.0, "label": "TRASLLAT"}
var shuttle_image: Image
# Exclou els marges amb píxels residuals gairebé transparents.
const SHUTTLE_SOURCE := Rect2(332, 12, 1104, 842)
const ROCKS = preload("res://assets/sprites/roques_variants.png")
const LANTERN = preload("res://assets/sprites/fanals.png")

const PORTAL_ATLAS = preload("res://assets/sprites/accessos_superficie_isometrics.png")
# Crop the three aligned atlas cells to the artwork so their bases share the same anchor.
const PORTAL_REGIONS := [Rect2(671, 75, 537, 444), Rect2(44, 656, 537, 529), Rect2(671, 645, 537, 540)]
const ELEVATOR_REGION := Rect2(51, 159, 516, 369)
var portal_hit_image: Image

func portal_texture(state: int) -> AtlasTexture:
	var sprite := AtlasTexture.new()
	sprite.atlas = PORTAL_ATLAS
	sprite.region = PORTAL_REGIONS[state]
	sprite.filter_clip = true
	return sprite

var decoration_seed := -1
var rocks: Array[Dictionary] = []
var base_hit_image: Image
var contact_samples: Dictionary = {}
var rock_contact_anchors: Dictionary = {}
var rock_image: Image
const MODULE_ENTRIES := [
	{"source": Rect2(939,27,340,405), "point": Vector2(0,-325), "width":148.0, "action":"catalog", "label":"CATÀLEG"},
	{"source": Rect2(452,113,424,300), "point": Vector2(-185,-176), "width":175.0, "action":"inventory", "label":"INVENTARI"},
	{"source": Rect2(902,516,419,311), "point": Vector2(185,-176), "width":174.0, "action":"research", "label":"INVESTIGACIÓ"},
	{"source": Rect2(459,511,404,322), "point": Vector2(-190,150), "width":142.0, "action":"equipment", "label":"EQUIP"},
]
const SERVICE_ENTRIES := [
	{"source": Rect2(55,92,333,299), "point": Vector2(-350,-302), "width":142.0, "action":"relics", "label":"RELÍQUIES"},
	{"source": Rect2(1367,52,371,363), "point": Vector2(350,-302), "width":150.0, "action":"refinery", "label":"REFINADORA"},
	{"source": Rect2(27,495,398,341), "point": Vector2(-358,198), "width":145.0, "action":"storage", "label":"MAGATZEM"},
	{"source": Rect2(452,113,424,300), "point": Vector2(151,172), "width":150.0, "action":"rest", "label":"DESCANS", "tint":Color("b1cfcd")},
	{"point": Vector2(352,186), "width":170.0, "action":"portals", "label":"PORTALS"},
]
const BUILDINGS := MODULE_ENTRIES + SERVICE_ENTRIES
const WORKLIGHT_SOURCE := Rect2(1434,543,254,269)

func facility_texture(action: String) -> AtlasTexture:
	for module in SERVICE_ENTRIES:
		if module.action == action and module.has("source"):
			var sprite := AtlasTexture.new()
			sprite.atlas = BASE_ATLAS
			sprite.region = module.source
			sprite.filter_clip = true
			return sprite
	return null

func module_action_at(point: Vector2, hatch: Vector2, scale: float, portal_state: int = 0, hidden_services: Array[String] = []) -> String:
	_prepare_base_images()
	var shuttle := _shuttle_area(hatch, scale)
	if _label_rect(TRANSFER, hatch, scale).has_point(point):
		return "transfer"
	if shuttle.has_point(point):
		var uv := (point - shuttle.position) / shuttle.size
		if shuttle_image.get_pixelv(Vector2i(SHUTTLE_SOURCE.position + uv * SHUTTLE_SOURCE.size)).a >= 0.2:
			return "transfer"
	for index in range(BUILDINGS.size() - 1, -1, -1):
		var module: Dictionary = BUILDINGS[index]
		if module.action in hidden_services:
			continue
		var is_portal: bool = module.action == "portals"
		var hit_image := portal_hit_image if is_portal else base_hit_image
		var source: Rect2 = PORTAL_REGIONS[portal_state] if is_portal else module.source
		var area := _sprite_area(source, _point(module.point, hatch, scale), module.width * scale, Vector2(0.5, 0.96))
		if not area.has_point(point):
			continue
		var uv := (point - area.position) / area.size
		var pixel := Vector2i(source.position + uv * source.size)
		if hit_image.get_pixelv(pixel).a >= 0.2:
			return module.action
	return ""

func _point(local: Vector2, origin: Vector2, scale: float) -> Vector2:
	return origin + Vector2(local.x, local.y * 0.5) * scale

func _prepare_base_images() -> void:
	if base_hit_image == null:
		base_hit_image = BASE_ATLAS.get_image()
		portal_hit_image = PORTAL_ATLAS.get_image()
		shuttle_image = SHUTTLE.get_image()

func _shuttle_area(hatch: Vector2, scale: float) -> Rect2:
	return _sprite_area(SHUTTLE_SOURCE, _point(TRANSFER.point, hatch, scale), TRANSFER.width * scale, Vector2(0.5, 0.96))

func _sprite_area(source: Rect2, feet: Vector2, width: float, anchor: Vector2) -> Rect2:
	var size := Vector2(width, width * source.size.y / source.size.x)
	return Rect2((feet - size * anchor).round(), size)

func _sprite(canvas: CanvasItem, texture: Texture2D, source: Rect2,
		feet: Vector2, width: float, anchor: Vector2 = Vector2(0.5, 0.96), tint: Color = Color.WHITE) -> void:
	canvas.draw_texture_rect_region(texture, _sprite_area(source, feet, width, anchor), source, tint, false, true)

func draw_elevator(canvas: CanvasItem, center: Vector2, width: float, exterior: bool = false, rotation: float = 0.0) -> void:
	var anchor := Vector2(0.5, 0.6)
	if exterior:
		_prepare_base_images()
		_draw_sprite_contact(canvas, portal_hit_image, ELEVATOR_REGION, _sprite_area(ELEVATOR_REGION, center, width, anchor))
	if is_zero_approx(rotation):
		_sprite(canvas, PORTAL_ATLAS, ELEVATOR_REGION, center, width, anchor)
	else:
		canvas.draw_set_transform(center,rotation)
		_sprite(canvas,PORTAL_ATLAS,ELEVATOR_REGION,Vector2.ZERO,width,anchor)
		canvas.draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)

var terrain_focus := Vector2(0.5, 0.5)
var terrain_zoom := 1.0

func _prepare_rocks(seed_value: int) -> void:
	if decoration_seed == seed_value:
		return
	decoration_seed = seed_value
	rocks.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "surface_pixel_art_rocks_v1"])
	for i in range(28):
		var point := Vector2(rng.randf_range(-550, 550), rng.randf_range(-300, 490))
		if Rect2(-385, -505, 770, 740).has_point(point):
			continue
		rocks.append({"point": point, "width": rng.randf_range(25, 55), "variant": rng.randi_range(0, 6)})
	# Variació local sense consumir l'atzar del món ni canviar la posició dels edificis.
	terrain_focus = Vector2(rng.randf_range(0.2, 0.8), rng.randf_range(0.2, 0.8))
	terrain_zoom = rng.randf_range(1.0, 1.08)

var ground_falloff: GradientTexture2D

func _draw_ground_tint(canvas: CanvasItem, center: Vector2, extent: Vector2, tint: Color) -> void:
	if ground_falloff == null:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.32, 1.0])
		gradient.colors = PackedColorArray([Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
		ground_falloff = GradientTexture2D.new()
		ground_falloff.gradient = gradient
		ground_falloff.fill = GradientTexture2D.FILL_RADIAL
		ground_falloff.fill_from = Vector2(0.5, 0.5)
		ground_falloff.fill_to = Vector2(1.0, 0.5)
	canvas.draw_texture_rect(ground_falloff, Rect2(center - extent, extent * 2.0), false, tint)

func _draw_ground_contact(canvas: CanvasItem, feet: Vector2, width: float, scale: float) -> void:
	# Spread from under the footprint, with a tighter shadow at the front edge.
	_draw_ground_tint(canvas, feet + Vector2(3.0, -3.0) * scale,
		Vector2(width * 0.53, width * 0.10), Color("28161ade"))
	_draw_ground_tint(canvas, feet + Vector2(0.0, 1.5) * scale,
		Vector2(width * 0.44, width * 0.044), Color("201014db"))

func _draw_sprite_contact(canvas: CanvasItem, image: Image, source: Rect2, area: Rect2) -> void:
	# Sample the lower silhouette across the sprite so shadows follow each foot and sloped edge.
	if not contact_samples.has(source):
		var points := PackedVector2Array()
		for column in range(1, 16):
			var x := float(column) / 16.0
			var pixel_x := int(source.position.x + source.size.x * x)
			for y in range(int(source.size.y) - 1, floori(source.size.y * 0.56), -1):
				if image.get_pixel(pixel_x, int(source.position.y) + y).a >= 0.6:
					points.append(Vector2(x, float(y) / source.size.y))
					break
		contact_samples[source] = points
	for contact in contact_samples[source]:
		var center: Vector2 = area.position + contact * area.size
		_draw_ground_tint(canvas, center + Vector2(area.size.x * 0.018, 0.0),
			Vector2(area.size.x * 0.087, area.size.x * 0.035), Color("3c211f45"))
		_draw_ground_tint(canvas, center,
			Vector2(area.size.x * 0.054, area.size.x * 0.015), Color("28171987"))

func _rock_anchor(source: Rect2) -> Vector2:
	if rock_contact_anchors.has(source): return rock_contact_anchors[source]
	if rock_image == null: rock_image = ROCKS.get_image()
	var bottom := 0
	for y in range(int(source.size.y) - 1, -1, -1):
		var found := false
		for x in range(int(source.size.x)):
			if rock_image.get_pixel(int(source.position.x) + x, int(source.position.y) + y).a >= 0.6:
				found = true
				break
		if found:
			bottom = y
			break
	var anchor := Vector2(0.5, float(bottom + 1) / source.size.y)
	rock_contact_anchors[source] = anchor
	return anchor

func _label_rect(module: Dictionary, hatch: Vector2, scale: float) -> Rect2:
	var center := _point(module.point, hatch, scale) + Vector2(0, module.width * 0.15) * scale
	var font := preload("res://scripts/interface_theme.gd").body_font()
	var font_size := roundi(11 * clampf(scale, 0.95, 1.8))
	var width := font.get_string_size(tr(module.label), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + 16
	return Rect2(center - Vector2(width, font_size + 8) * 0.5, Vector2(width, font_size + 8))

func _draw_building_label(canvas: CanvasItem, module: Dictionary, hatch: Vector2, scale: float) -> void:
	var plate := _label_rect(module, hatch, scale)
	var font_size := int(plate.size.y) - 8
	canvas.draw_rect(plate, Color("141e26ef"))
	canvas.draw_rect(plate, Color("6b8990"), false)
	canvas.draw_string(preload("res://scripts/interface_theme.gd").body_font(), Vector2(plate.position.x, plate.get_center().y + font_size * 0.34), canvas.tr(module.label),
		HORIZONTAL_ALIGNMENT_CENTER, plate.size.x, font_size, Color("d3e6e8"))

func draw_ground(canvas: CanvasItem, viewport_size: Vector2, hatch: Vector2, scale: float, seed_value: int) -> void:
	_prepare_rocks(seed_value)
	var terrain := landscape_index(seed_value)
	var landscape: Texture2D = LANDSCAPES[terrain]
	var projected_size := Vector2(landscape.get_size())
	if terrain == 0:
		projected_size.y *= 0.76
	var cover := maxf(viewport_size.x / projected_size.x, viewport_size.y / projected_size.y)
	var backdrop_size := projected_size * cover * terrain_zoom
	canvas.draw_texture_rect(landscape, Rect2((viewport_size - backdrop_size) * terrain_focus, backdrop_size), false)
	var cell := Vector2(ROCKS.get_size()) / Vector2(4, 2)
	for rock in rocks:
		var variant: int = rock.variant
		var source := Rect2(Vector2(variant % 4, floori(float(variant) / 4)) * cell, cell)
		var feet := _point(rock.point, hatch, scale)
		var anchor := _rock_anchor(source)
		var area := _sprite_area(source, feet, float(rock.width) * scale, anchor)
		_draw_ground_tint(canvas, feet, Vector2(area.size.x * 0.30, area.size.x * 0.075), Color("3c211f55"))
		# Separate cache from building atlas regions.
		_sprite(canvas, ROCKS, source, feet, float(rock.width) * scale, anchor, ROCK_TINTS[terrain])

func draw(canvas: CanvasItem, viewport_size: Vector2, hatch: Vector2, scale: float, seed_value: int, portal_state: int, hidden_services: Array[String] = []) -> void:
	draw_ground(canvas, viewport_size, hatch, scale, seed_value)
	_prepare_base_images()
	var shuttle := _shuttle_area(hatch, scale)
	_draw_ground_tint(canvas, shuttle.get_center() + Vector2(0, shuttle.size.y * 0.24), shuttle.size * Vector2(0.53, 0.27), Color("28161aa0"))
	_draw_sprite_contact(canvas, shuttle_image, SHUTTLE_SOURCE, shuttle)
	canvas.draw_texture_rect_region(SHUTTLE, shuttle, SHUTTLE_SOURCE, Color.WHITE, false, true)
	_draw_building_label(canvas, TRANSFER, hatch, scale)
	for module in BUILDINGS:
		if module.action in hidden_services:
			continue
		var feet := _point(module.point, hatch, scale)
		var is_portal: bool = module.action == "portals"
		var source: Rect2 = PORTAL_REGIONS[portal_state] if is_portal else module.source
		var area := _sprite_area(source, feet, module.width * scale, Vector2(0.5, 0.96))
		_draw_sprite_contact(canvas, portal_hit_image if is_portal else base_hit_image, source, area)
	for module in BUILDINGS:
		if module.action in hidden_services:
			continue
		var feet := _point(module.point, hatch, scale)
		if module.action == "portals":
			_sprite(canvas, PORTAL_ATLAS, PORTAL_REGIONS[portal_state], feet, module.width * scale)
		else:
			_sprite(canvas, BASE_ATLAS, module.source, feet, module.width * scale, Vector2(0.5, 0.96), module.get("tint", Color.WHITE))
	for lamp in [Vector2(-261, -91), Vector2(261, -91), Vector2(-118, 101), Vector2(260, 242)]:
		var feet := _point(lamp, hatch, scale)
		_draw_ground_tint(canvas, feet, Vector2(19, 8) * scale, Color("eda96445"))
		_draw_ground_contact(canvas, feet, 12.0 * scale, scale)
		_sprite(canvas, LANTERN, Rect2(310, 35, 275, 790), feet, 12 * scale, Vector2(0.5, 0.98))
	for light in [Vector2(-65, 75), Vector2(65, 75), Vector2(-137, -44), Vector2(137, -44)]:
		var feet := _point(light, hatch, scale)
		_draw_ground_contact(canvas, feet, 15.0 * scale, scale)
		_sprite(canvas, BASE_ATLAS, WORKLIGHT_SOURCE, feet, 15.0 * scale)
	for module in BUILDINGS:
		if module.action not in hidden_services:
			_draw_building_label(canvas, module, hatch, scale)
