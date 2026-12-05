extends SceneTree

const Profiles = preload("res://scripts/room_profile_distribution.gd")
const Generator = preload("res://scripts/world_generator.gd")

func _initialize() -> void:
	var expected := {
		0: [30.0, 15.0, 10.0, 10.0, 10.0, 25.0],
		1: [40.0, 15.0, 15.0, 10.0, 10.0, 10.0],
		2: [50.0, 15.0, 15.0, 10.0, 8.0, 2.0],
	}
	for size_class in range(3):
		var world := {"seed": 984129, "caves": []}
		for cave_id in range(10000): world.caves.append({"id": cave_id, "size_class": size_class})
		Profiles.ensure(world, 1)
		var counts := {}
		for name in Profiles.PROFILE_NAMES: counts[name] = 0
		for profile_name in world.room_profiles_v1: counts[profile_name] += 1
		var duplicate_world := {"seed": 984129, "caves": world.caves.duplicate(true)}
		Profiles.ensure(duplicate_world, 1)
		if world.room_profiles_v1 != duplicate_world.room_profiles_v1:
			quit(1)
			return
		for index in range(Profiles.PROFILE_NAMES.size()):
			var name: String = Profiles.PROFILE_NAMES[index]
			var observed: float = float(counts[name]) / 100.0
			if absf(observed - float(expected[size_class][index])) > 2.0:
				push_error("Room profile ratio outside tolerance: size=%d profile=%s observed=%.2f%% expected=%.2f%%" % [size_class, name, observed, expected[size_class][index]])
				quit(1)
				return
		print("size %d: %s" % [size_class, counts])
	var concave_room := {"position": Vector2.ZERO, "contour": PackedVector2Array([Vector2(-20,-20),Vector2(20,-20),Vector2(20,-5),Vector2(0,-5),Vector2(0,20),Vector2(-20,20)])}
	var across_notch := PackedVector2Array([Vector2(-3,-8),Vector2(3,-8),Vector2(3,-2),Vector2(-3,-2)])
	if Generator._room_feature_footprint_fits(concave_room, across_notch, 0.0):
		push_error("Ravine footprint incorrectly fit across a concave room notch")
		quit(1)
		return
	print("footprint: concave notch rejected")
	var generated_ravines := 0
	for seed_value in range(1, 21):
		var generated: Dictionary = Generator.generate(seed_value)
		if generated.is_empty() or not Generator._mask_is_connected(generated.walkable_mask):
			push_error("Generation failed connectivity validation for seed %d" % seed_value)
			quit(1)
			return
		for ravine in generated.get("ravines_v1", []):
			generated_ravines += 1
			var cave: Dictionary = generated.caves[int(ravine.cave_id)]
			if not Generator._room_feature_footprint_fits(cave, ravine.polygon, 22.0):
				push_error("Generated ravine escaped room footprint for seed %d" % seed_value)
				quit(1)
				return
		print("seed %d: connected; %d ravines fit" % [seed_value, generated.get("ravines_v1", []).size()])
	if generated_ravines == 0:
		push_error("No ravines generated across 20 deterministic seeds")
		quit(1)
		return
	print("ravines across 20 seeds: %d" % generated_ravines)
	quit(0)
