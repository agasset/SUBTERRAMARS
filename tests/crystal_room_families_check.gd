extends SceneTree
const Generator=preload("res://scripts/world_generator.gd")
const Families=preload("res://scripts/crystal_room_families.gd")
func _initialize(): call_deferred("run")
func run():
	var accepted:=PackedInt32Array([0,0,0])
	for seed_value in range(50):
		var world=Generator.generate(seed_value,false,4)
		assert(not world.is_empty())
		var cave: Dictionary=world.caves[world.entry]
		var original: PackedVector2Array=cave.contour.duplicate()
		var mouths: Array=[]
		for corridor in world.corridors:
			if corridor.a==cave.id: mouths.append({"position":corridor.exit_a,"width":Generator.gallery_width_at(corridor,corridor.exit_a)})
			elif corridor.b==cave.id: mouths.append({"position":corridor.exit_b,"width":Generator.gallery_width_at(corridor,corridor.exit_b)})
		for family in range(3):
			var valid:=false
			for attempt in range(3):
				var candidate=Families.contour(original,cave.position,family,seed_value,mouths,[cave.position],pow(0.5,attempt))
				assert(candidate==Families.contour(original,cave.position,family,seed_value,mouths,[cave.position],pow(0.5,attempt)))
				if Geometry2D.triangulate_polygon(candidate).is_empty(): continue
				for i in range(original.size()):
					assert(candidate[i].is_finite())
					for mouth in mouths:
						if original[i].distance_to(mouth.position-cave.position)<=mouth.width*1.4: assert(candidate[i]==original[i])
				cave.contour=candidate
				var masks=Generator._build_masks(world.caves,world.corridors,world.obstacles)
				if Generator._mask_is_connected(masks.walkable):
					valid=true
					accepted[family]+=1
					break
			cave.contour=original
			assert(valid,"No connected family variant in bounded attempts")
		if seed_value%10==9: print("CRYSTAL_FAMILIES_PROGRESS ",seed_value+1)
	print("CRYSTAL_FAMILIES_OK 50 worlds, 3 families each; deterministic polygons, exact mouth neighborhoods, connected rebuilt masks: ",accepted)
	quit()
