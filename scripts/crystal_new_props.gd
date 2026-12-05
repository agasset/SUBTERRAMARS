extends RefCounted
## Deterministic placement pool for exclusive and one-to-one crystalline art.
const Objects = preload("res://scripts/biome_object_library.gd")
static var SOURCES: Array[Texture2D] = []
static var _textures: Dictionary = {}

static func _ensure_sources() -> void:
	if not SOURCES.is_empty():
		return
	for entry: Dictionary in Objects.legacy_entries(4):
		var path: String = str(entry.path)
		if not path.begins_with("res://assets/sprites/crystalline_new_v1/") and not path.begins_with("res://assets/sprites/crystalline_mirror_v2/"):
			continue
		var source := load(path) as Texture2D
		if source != null:
			SOURCES.append(source)

static func texture(index: int) -> Texture2D:
	_ensure_sources()
	if index < 0 or index >= SOURCES.size():
		return null
	if _textures.has(index):
		return _textures[index]
	var source: Texture2D = SOURCES[index]
	var image := source.get_image()
	var bounds: Rect2i = image.get_used_rect()
	if not bounds.has_area():
		return source
	var atlas := AtlasTexture.new()
	atlas.atlas = source
	atlas.region = Rect2(bounds.grow(2).intersection(Rect2i(Vector2i.ZERO, image.get_size())))
	_textures[index] = atlas
	return atlas

static func prepare() -> void:
	_ensure_sources()
	for index in range(SOURCES.size()):
		texture(index)

static func draw(game, position: Vector2, index: int, width: float) -> void:
	var art := texture(index)
	if art == null:
		return
	var size: Vector2 = Vector2(width, width * art.get_height() / art.get_width()) * game.zoom_level
	var anchor: Vector2 = game._world_to_screen(position)
	game.draw_texture_rect(art, Rect2((anchor - size * Vector2(0.5, 0.97)).round(), size), false)

static func key(collection: String, room: int, position: Vector2) -> String:
	return str([collection, room, position])

static func assign(world: Dictionary, minerals: Dictionary) -> Dictionary:
	_ensure_sources()
	var result: Dictionary = {}
	var used: Dictionary = {}
	var entries: Array = []
	for room in minerals:
		entries.append({"key": key("mineral", room, minerals[room]), "room": room, "preferred": 1, "priority": 0})
	for collection in ["solid_room_rocks_v1", "ambience_v1", "obstacles"]:
		for item in world.get(collection, []):
			if collection == "ambience_v1" and not item.get("landmark", false) and int(item.get("kind", -1)) not in [0, 1]:
				continue
			entries.append({"key": key(collection, item.cave_id, item.position), "room": int(item.cave_id), "preferred": 0 if item.get("landmark", false) else 2 + posmod(hash([world.seed, item.position]), 5), "priority": 1 if item.get("landmark", false) else 2})
	entries.sort_custom(func(a, b): return a.priority < b.priority if a.priority != b.priority else a.key < b.key)
	for entry in entries:
		if not used.has(entry.room):
			used[entry.room] = {}
		var chosen: int = entry.preferred
		for offset in range(SOURCES.size()):
			var candidate: int = (entry.preferred + offset) % SOURCES.size()
			if not used[entry.room].has(candidate):
				chosen = candidate
				break
		assert(not used[entry.room].has(chosen), "Crystalline prop pool exhausted: add distinct assets before accepting this room")
		used[entry.room][chosen] = true
		result[entry.key] = chosen
	return result
