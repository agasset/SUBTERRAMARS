extends SceneTree
## Geometry verification, not a substitute for interactive visual review.
const Generator = preload("res://scripts/world_generator.gd")
const Pilot = preload("res://scripts/portal_wall_pilot.gd")

func _initialize() -> void:
	call_deferred("check")

func check() -> void:
	var styled_count := 0
	var fallback_count := 0
	for offset in range(50):
		var seed_value := 134050+offset
		var world: Dictionary = Generator.generate(seed_value,false,1)
		var original := hash(world)
		# Rotate through room identities, sizes and exit orientations.
		var cave: Dictionary = world.caves[offset%world.caves.size()]
		var sockets: Array = []
		for corridor in world.corridors:
			var first: bool = int(corridor.a)==int(cave.id)
			if not first and int(corridor.b)!=int(cave.id): continue
			var mouth: Vector2 = corridor.exit_a if first else corridor.exit_b
			sockets.append({"center":mouth-Vector2(cave.position),"direction":corridor.direction_a if first else corridor.direction_b,"width":Generator.gallery_width_at(corridor,mouth)*0.65,"corridor_id":corridor.id})
		var data := Pilot.room_geometry(cave.contour,sockets,5.0,seed_value)
		if data.is_empty():
			fallback_count+=1
			assert(hash(world)==original)
			continue
		data=Pilot.enlarge_rear_walls(Pilot.widen_outward(Pilot.clean_presentation(data),8.0,seed_value))
		data.oxide_polish=true
		var before := data.duplicate(true)
		data=Pilot.round_oxide_shoulders(data)
		assert(data.inner==before.inner and data.lower==before.lower and data.sockets==before.sockets)
		assert(data==Pilot.round_oxide_shoulders(before))
		assert(not Geometry2D.triangulate_polygon(data.outer).is_empty())
		data.roof=Pilot.room_overhang(data,0.32)
		data.stalactites=Pilot.pilot_ceiling_teeth(data,hash([seed_value,"polish_teeth"]))
		for i in range(data.roof.size()):
			assert(Vector2(data.roof[i].point).is_finite())
			assert(data.roof[i].depth<=Vector2(data.inner[i]).length()*0.32+0.001)
		var view := Pilot.create(data)
		for child in view.get_children():
			if not child is MeshInstance3D: continue
			var arrays: Array = child.mesh.surface_get_arrays(0)
			for vertex in arrays[Mesh.ARRAY_VERTEX]: assert(vertex.is_finite())
			for normal in arrays[Mesh.ARRAY_NORMAL]: assert(normal.is_finite())
		view.free()
		assert(hash(world)==original)
		styled_count+=1
		if (offset+1)%10==0: print("OXIDE_SEEDS_PROGRESS: ",offset+1,"/50")
		await process_frame
	assert(styled_count>=45,"Too many rooms fell back to the previous renderer")
	print("OXIDE_SEEDS_OK: 50 generated worlds, ",styled_count," styled rooms, ",fallback_count," safe fallbacks; finite meshes, stable geometry, unchanged world")
	quit()
