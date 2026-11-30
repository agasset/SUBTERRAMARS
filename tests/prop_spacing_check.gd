extends SceneTree
const Spacing = preload("res://scripts/prop_spacing.gd")
func _initialize() -> void:
	# Logical separation alone is insufficient under the isometric compression.
	assert(Spacing.overlaps(Vector2.ZERO,Vector2(26,30),Vector2(0,40),Vector2(26,30)))
	assert(not Spacing.overlaps(Vector2.ZERO,Vector2(26,30),Vector2(0,70),Vector2(26,30)))
	assert(not Spacing.overlaps(Vector2.ZERO,Vector2(26,30),Vector2(40,0),Vector2(26,30)))
	for seed_value in range(50):
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		var accepted: Array[Vector2] = []
		for attempt in range(100):
			var point := Vector2(rng.randf_range(-100,100),rng.randf_range(-100,100))
			var clear := true
			for other in accepted:
				if Spacing.overlaps(point,Vector2(26,30),other,Vector2(26,30)): clear = false
			if clear: accepted.append(point)
		for i in range(accepted.size()):
			for j in range(i):
				assert(not Spacing.rect(accepted[i],Vector2(26,30)).intersects(Spacing.rect(accepted[j],Vector2(26,30))))
	print("PROP_SPACING_OK: projected depth, horizontal gaps, 50 bounded packing samples")
	quit()
