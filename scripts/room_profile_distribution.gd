extends RefCounted
## Seed-stable room personalities, weighted by the generated room footprint.
const PROFILE_NAMES := ["mixed", "rocky", "crystalline", "eroded", "mineralized", "sparse"]
const SIZE_WEIGHTS := {
	0: [30, 15, 10, 10, 10, 25],
	1: [40, 15, 15, 10, 10, 10],
	2: [50, 15, 15, 10, 8, 2],
}
const MIX_WEIGHTS := [35, 25, 25, 15]
const PROFILE_OBJECT_WEIGHTS := {
	"mixed": [35, 25, 25, 15],
	"rocky": [18, 30, 30, 22],
	"crystalline": [65, 15, 10, 10],
	"eroded": [12, 18, 52, 18],
	"mineralized": [62, 16, 10, 12],
	"sparse": [35, 25, 25, 15],
}

static func ensure(world: Dictionary, depth: int) -> void:
	var existing: Array = world.get("room_profiles_v1", [])
	if int(world.get("room_profile_distribution_version", 0)) == 1 and existing.size() == world.get("caves", []).size():
		return
	var profiles: Array[String] = []
	for cave in world.get("caves", []):
		var size_class := clampi(int(cave.get("size_class", 1)), 0, 2)
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([int(world.get("seed", 0)), depth, int(cave.get("id", profiles.size())), "room_profile_distribution_v1"])
		profiles.append(PROFILE_NAMES[_weighted_pick(rng, SIZE_WEIGHTS[size_class])])
	world["room_profiles_v1"] = profiles
	world["room_profile_distribution_version"] = 1

static func profile(world: Dictionary, depth: int, cave: Dictionary) -> String:
	ensure(world, depth)
	var index := int(cave.get("id", -1))
	var profiles: Array = world.get("room_profiles_v1", [])
	if index < 0 or index >= profiles.size():
		return "mixed"
	return str(profiles[index])

static func object_kind(rng: RandomNumberGenerator, profile_name: String) -> int:
	return _weighted_pick(rng, PROFILE_OBJECT_WEIGHTS.get(profile_name, MIX_WEIGHTS))

static func sparse_density(profile_name: String) -> float:
	return 0.5 if profile_name == "sparse" else 1.0

static func _weighted_pick(rng: RandomNumberGenerator, weights: Array) -> int:
	var total := 0
	for weight in weights:
		total += int(weight)
	var roll := rng.randi_range(1, total)
	for index in range(weights.size()):
		roll -= int(weights[index])
		if roll <= 0:
			return index
	return 0
