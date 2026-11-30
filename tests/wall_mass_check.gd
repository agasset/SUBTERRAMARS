extends SceneTree

func check_organic_mouth() -> void:
	var pilot = preload("res://scripts/portal_wall_pilot.gd")
	var center := Vector2(23,-41)
	assert(is_zero_approx(pilot.opening_height(-10,20,center)))
	assert(is_zero_approx(pilot.opening_height(10,20,center)))
	assert(absf(pilot.opening_height(-5,20,center)-pilot.opening_height(5,20,center))>0.5)
	for x in range(-9,10): assert(pilot.opening_height(x,20,center)>0.0)
	var silhouettes := {}
	for seed in range(50):
		var profile := PackedFloat32Array()
		for step in range(33):
			var x := -10.0+20.0*float(step)/32.0
			var value: float = pilot.opening_height(x,20,center,seed)
			assert(is_finite(value) and value>=0.0 and value<=18.4001)
			assert(value == pilot.opening_height(x,20,center,seed))
			profile.append(value)
		assert(profile[0]==0.0 and profile[-1]==0.0 and profile[16]>4.0)
		assert(not silhouettes.has(hash(profile)))
		silhouettes[hash(profile)] = true
	print("MOUTH_VARIANTS_OK: 50 distinct stable silhouettes, exact feet, bounded heights")
const Pilot = preload("res://scripts/portal_wall_pilot.gd")
const Shadow = preload("res://scripts/cave_entrance_shadow.gd")

func _initialize() -> void:
	check_organic_mouth()
	assert(Shadow.readability_boost(Vector2.RIGHT)>Shadow.readability_boost(Vector2.UP))
	assert(Shadow.readability_boost(Vector2.DOWN)>Shadow.readability_boost(Vector2.UP))
	for reverse in [false, true]:
		var contour := PackedVector2Array()
		for i in range(192):
			var a := TAU * float(i) / 192.0
			contour.append(Vector2(cos(a), sin(a)) * 100.0)
		if reverse: contour.reverse()
		var sockets: Array = []
		for i in range(5):
			var axis := Vector2.RIGHT.rotated(TAU * float(i) / 5.0)
			sockets.append({"center": axis * 100.0, "direction": axis, "width": 18.0 + i * 2.0})
		var source := Pilot.clean_presentation(Pilot.room_geometry(contour, sockets, 5.0))
		var original := source.duplicate(true)
		var expanded := Pilot.widen_outward(source, 8.0, 134050)
		assert(source == original)
		assert(expanded == Pilot.widen_outward(source, 8.0, 134050))
		assert(expanded.outer != Pilot.widen_outward(source, 8.0, 134051).outer)
		assert(expanded.inner == source.inner and expanded.lower == source.lower)
		assert(expanded.heights == source.heights and expanded.sockets == source.sockets)
		assert(expanded.outer_depth > 0.0 and expanded.outer_depth <= 8.0)
		assert(not Geometry2D.triangulate_polygon(expanded.outer).is_empty())
		for i in range(expanded.outer.size()):
			assert(expanded.outer[i].distance_to(expanded.inner[i]) > source.outer[i].distance_to(source.inner[i]))
			assert(expanded.outer_heights[i] >= expanded.heights[i])
		expanded["crisp_render"] = true
		expanded["portal_floor_feather"] = true
		var view := Pilot.create(expanded)
		assert(view.size.x >= 1536 and view.size.x <= 2048 and view.size.x % 256 == 0)
		var wall_vertices: PackedVector3Array = (view.get_child(0) as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for point in wall_vertices: assert(point.is_finite())
		var wall_colors: PackedColorArray = (view.get_child(0) as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		var softened_contacts := 0
		for i in range(wall_vertices.size()):
			if wall_vertices[i].y > 3.0: assert(wall_colors[i].a == 1.0)
			if wall_colors[i].a < 1.0:
				assert(wall_vertices[i].y <= 2.0)
				softened_contacts += 1
		assert(softened_contacts > 0)
		view.free()
		var oxide := Pilot.enlarge_rear_walls(expanded)
		oxide["oxide_polish"]=true
		var rounded := Pilot.round_oxide_shoulders(oxide)
		assert(rounded==Pilot.round_oxide_shoulders(oxide))
		assert(rounded.inner==oxide.inner and rounded.lower==oxide.lower and rounded.sockets==oxide.sockets)
		assert(rounded.outer!=oxide.outer)
		assert(not Geometry2D.triangulate_polygon(rounded.outer).is_empty())
		for i in range(rounded.outer.size()):
			assert(Vector2(rounded.outer[i]).distance_to(oxide.outer[i])<=6.001)
			assert(Vector2(rounded.outer[i]).distance_to(rounded.inner[i])>=4.999)
			assert(rounded.heights[i]>=rounded.lower[i]+rounded.wall_thickness-0.001)
			assert(rounded.outer_heights[i]>=rounded.heights[i])
		var untouched := oxide.duplicate(true)
		untouched.oxide_polish=false
		assert(Pilot.round_oxide_shoulders(untouched)==untouched)
		var shadow := Shadow.mesh(expanded)
		var arrays: Array = shadow.surface_get_arrays(0)
		for point in arrays[Mesh.ARRAY_VERTEX]: assert(point.is_finite())
		for color in arrays[Mesh.ARRAY_COLOR]: assert(color.a >= 0.0 and color.a <= 1.0)
		assert(Shadow.sample_alpha(-15.0,0.0,20.0,5.0,8.0) == 0.0)
		assert(Shadow.sample_alpha(10.0,0.51,20.0,5.0,8.0) == 0.0)
		assert(Shadow.sample_alpha(-5.0,0.0,20.0,5.0,8.0) == 0.0)
		assert(Shadow.sample_alpha(10.0,0.0,20.0,5.0,8.0) > 0.95)
		var previous := 0.0
		for i in range(21):
			var alpha := Shadow.sample_alpha(lerpf(-10.6,16.4,float(i)/20.0),0.0,20.0,5.0,8.0)
			assert(alpha >= previous - 0.00001)
			previous = alpha
		assert(previous > 0.9)
	# Darkness now starts inside the room-facing threshold in every direction.
	assert(Shadow.side_view(Vector2.UP) == 0.0)
	assert(Shadow.side_view(Vector2.DOWN) == 0.0)
	assert(Shadow.side_view(Vector2.LEFT) == Shadow.side_view(Vector2.RIGHT))
	for i in range(8):
		var oblique := Shadow.side_view(Vector2.RIGHT.rotated(TAU * float(i) / 8.0))
		assert(Shadow.sample_alpha(-21.0,0.0,20.0,5.0,8.0,oblique) == 0.0)
		assert(Shadow.sample_alpha(-5.001,0.0,20.0,5.0,8.0,oblique) == 0.0)
		assert(Shadow.sample_alpha(0.0,0.71,20.0,5.0,8.0,oblique) == 0.0)
		assert(Shadow.sample_alpha(45.0,0.0,20.0,5.0,8.0,oblique) == 0.0)
		var previous := 0.0
		for step in range(31):
			var alpha := Shadow.sample_alpha(lerpf(-21.0,8.0,float(step)/30.0),0.0,20.0,5.0,8.0,oblique)
			assert(alpha >= previous - 0.00001)
			previous = alpha
	for across: float in [-0.3,0.0,0.3]:
		assert(Shadow.sample_alpha(10.0,across,20.0,5.0,8.0,1.0) > 0.95)
	assert(Shadow.sample_alpha(-5.0,0.5,20.0,5.0,8.0,0.0) < 0.02)
	print("WALL_MASS_OK: exterior growth, unchanged inner profile/arch/feet, valid contours, deterministic, bounded render resolution")
	print("ENTRANCE_SHADOW_OK: progressive depth, soft sides, finite cached mesh, transparent room approach")
	print("OBLIQUE_ENTRANCE_OK: eight directions, no darkness outside threshold, inward progression, soft margins")
	quit()
