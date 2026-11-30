extends RefCounted
## Glacial variants derived from the approved Oxidized sprite sources.
## The original shapes/canvases/alpha remain unchanged; only the biome pigment differs.
static var _cache: Dictionary = {}

static func texture_for_source(source_path: String) -> Texture2D:
	const SOURCE_PREFIX := "res://assets/sprites/"
	if not source_path.begins_with(SOURCE_PREFIX):
		return null
	var target := "res://assets/sprites/glacial_mirror_v1/" + source_path.trim_prefix(SOURCE_PREFIX)
	if _cache.has(target):
		return _cache[target] as Texture2D
	if not ResourceLoader.exists(target):
		return null
	var result := load(target) as Texture2D
	if result != null:
		_cache[target] = result
	return result
