extends RefCounted
## Per-object crystalline adaptations that preserve each Oxidized sprite's
## silhouette, native pixel density, transparent bounds and detail.
static var _cache: Dictionary = {}

static func counterpart_path(source_path: String) -> String:
	const SOURCE_PREFIX := "res://assets/sprites/"
	if not source_path.begins_with(SOURCE_PREFIX):
		return ""
	return "res://assets/sprites/crystalline_mirror_v2/" + source_path.trim_prefix(SOURCE_PREFIX)

static func wall_sources() -> Array[String]:
	var result: Array[String] = []
	var root := "res://assets/sprites/walls/oxidized_hd"
	for name in ["R1_basica", "R2_estratificada", "R3_fracturada", "R4_erosionada", "R5_amb_cavitat"]:
		result.append(root + "/" + name + ".png")
	var variants := DirAccess.get_files_at(root + "/variants")
	variants.sort()
	for filename in variants:
		if filename.ends_with(".png"):
			result.append(root + "/variants/" + filename)
	return result

static func catalogue_source_for_category(category: String, variant: int) -> String:
	var index := posmod(variant, 10) + 1
	match category:
		"rock", "gem", "crack":
			return "res://assets/sprites/environment_hd/oxidized/%s_%02d.png" % [category, index]
		"pit":
			return "res://assets/sprites/environment_hd/oxidized/pit_%02d.png" % [index]
		"spike":
			return "res://assets/sprites/ambient_variants/oxidized/spike_%02d.png" % [index]
		"ore":
			return "res://assets/sprites/environment_hires_v2/oxidized/ore_%02d.png" % [posmod(variant, 5) + 1]
		"ravine":
			return "res://assets/sprites/ravines/oxidized/ravine_%02d.png" % [index]
		"vein":
			return "res://assets/sprites/ground_veins/oxidized/vein_%02d.png" % [posmod(variant, 8) + 1]
		"mouth":
			var mouth_index := posmod(variant, 12) + 1
			return "res://assets/sprites/gallery_entrances/oxidized/variants/natural_open_%02d.png" % [mouth_index]
	return ""

static func texture_for_source(source_path: String) -> Texture2D:
	var target := counterpart_path(source_path)
	if target.is_empty():
		return null
	if _cache.has(target):
		return _cache[target] as Texture2D
	if not ResourceLoader.exists(target):
		return null
	var result := load(target) as Texture2D
	if result != null:
		_cache[target] = result
	return result
