extends RefCounted
class_name OxidizedRoomCatalogV40

# Art asset catalog. DOES NOT alter world generation, masks, collision, or gallery connections.
const CATALOG_PATH := "res://assets/rooms/oxidized_v40/room_catalog.json"

static func all_rooms() -> Array:
	if not FileAccess.file_exists(CATALOG_PATH):
		push_warning("OxidizedRoomCatalogV40: missing room_catalog.json")
		return []
	var file := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		return []
	var data: Variant = JSON.parse_string(file.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return []
	return data.get("rooms", [])

static func texture_for(room: Dictionary) -> Texture2D:
	var file_name := str(room.get("file", ""))
	if file_name.is_empty():
		return null
	return load("res://assets/rooms/oxidized_v40/" + file_name) as Texture2D
