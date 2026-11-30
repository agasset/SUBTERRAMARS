extends SceneTree
const Cover = preload("res://scripts/covered_gallery.gd")

func _initialize() -> void:
	for rotation in range(8):
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for i in range(25):
			var t := float(i) / 24.0
			var center := Vector2(t * 180.0, sin(t * PI) * 20.0)
			var across := Vector2(-cos(t * PI) * PI * 20.0, 180.0).normalized()
			var width := lerpf(30.0, 8.0, t)
			left.append((center - across * width * 0.5).rotated(rotation * PI / 4.0))
			right.append((center + across * width * 0.5).rotated(rotation * PI / 4.0))
		var data := Cover.geometry(left, right, 4.0, 134050)
		assert(data == Cover.geometry(left, right, 4.0, 134050))
		assert(data != Cover.geometry(left, right, 4.0, 134051))
		assert(data.outer_rings.size() == left.size())
		for i in range(left.size()):
			var ring: PackedVector3Array = data.inner_rings[i]
			assert(Vector2(ring[0].x, ring[0].z).is_equal_approx(right[i]))
			assert(Vector2(ring[-1].x, ring[-1].z).is_equal_approx(left[i]))
			assert(absf(ring[0].y) < 0.001 and absf(ring[-1].y) < 0.001)
			for j in range(ring.size()):
				var outside: Vector3 = data.outer_rings[i][j]
				assert(outside.is_finite() and ring[j].is_finite())
				assert(outside.y >= ring[j].y - 0.001)
			assert(data.opacity[i] == 1.0)
		var surface: Array = Cover.mesh(data).surface_get_arrays(0)
		var vertices: PackedVector3Array = surface[Mesh.ARRAY_VERTEX]
		for vertex in vertices: assert(vertex.is_finite())
		var oxide := data.duplicate(true)
		oxide.base["oxide_polish"]=true
		var blended: Array = Cover.mesh(oxide).surface_get_arrays(0)
		assert(blended[Mesh.ARRAY_VERTEX]==vertices)
		assert(blended[Mesh.ARRAY_COLOR]==surface[Mesh.ARRAY_COLOR])
		for normal in blended[Mesh.ARRAY_NORMAL]: assert(normal.is_finite())
		var occluded_data := data.duplicate(true)
		occluded_data["occluders"] = [{"mesh": Cover.mesh(data), "offset": Vector2(80,-40)}]
		var occluded_view := Cover.create(occluded_data)
		var room_depth := occluded_view.get_child(occluded_view.get_child_count() - 1) as MeshInstance3D
		assert(room_depth.position == Vector3(80,0,-40))
		assert(room_depth.material_override.render_priority == -128)
		assert((occluded_view.get_child(0) as MeshInstance3D).material_override.render_priority == 1)
		occluded_view.free()
		var matched := Cover.geometry(left, right, 4.0, 134050, false, Vector2(42.0,18.0))
		assert(is_equal_approx(matched.outer_rings[0][6].y, matched.inner_rings[0][6].y+4.0))
		assert(is_equal_approx(matched.outer_rings[-1][6].y, matched.inner_rings[-1][6].y+4.0))
		var first_center := (left[0] + right[0]) * 0.5 + Vector2(2,-3)
		var last_center := (left[-1] + right[-1]) * 0.5 + Vector2(-2,3)
		var first_axis := Vector2.RIGHT.rotated(rotation * PI / 4.0)
		var last_axis := -first_axis
		var aligned := Cover.geometry(left, right, 4.0, 134050, false, Vector2(42,18), [{"center":first_center,"direction":first_axis},{"center":last_center,"direction":last_axis}])
		var known := Cover.geometry(left,right,4.0,134050,false,Vector2(42,18),[{"center":first_center,"direction":first_axis,"known_light":true},{"center":last_center,"direction":last_axis,"known_light":true}])
		assert(Array(aligned.mouth_cutaway).max()==0.0)
		assert(Array(known.mouth_cutaway).max()>0.25)
		assert(known.mouth_cutaway[known.mouth_cutaway.size()/2]==0.0)
		assert(Cover.mesh(known).surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()<vertices.size())
		var profile := PackedFloat32Array([0,9,14,11,0])
		var collar := first_center+first_axis*18.0
		var joined := Cover.geometry(left,right,4.0,134050,false,Vector2(42,18),[{"center":first_center,"direction":first_axis,"profile":profile,"collar_center":collar},{"center":last_center,"direction":last_axis}])
		var mouth_ring: PackedVector3Array = joined.inner_rings[0]
		assert(is_equal_approx(mouth_ring[6].y,14.0))
		var mouth_center := Vector2((mouth_ring[0].x+mouth_ring[-1].x)*0.5,(mouth_ring[0].z+mouth_ring[-1].z)*0.5)
		assert(mouth_center.is_equal_approx(first_center-first_axis*3.0))
		for endpoint in [0, aligned.inner_rings.size() - 1]:
			var ring: PackedVector3Array = aligned.inner_rings[endpoint]
			var center := Vector2((ring[0].x + ring[-1].x) * 0.5, (ring[0].z + ring[-1].z) * 0.5)
			assert(center.is_equal_approx((first_center - first_axis * 3.0) if endpoint == 0 else (last_center - last_axis * 3.0)))
		var partial := Cover.geometry(left, right, 4.0, 134050, true)
		assert(partial.opacity[0] == 1.0 and partial.opacity[-1] == 0.0)
		for i in range(1, partial.opacity.size()): assert(partial.opacity[i] <= partial.opacity[i - 1])
		# Reveal changes only render state. Geometry and the procedural floor are immutable.
		var original := data.duplicate(true)
		var view := Cover.create(data)
		var camera: Camera3D=view.get_meta("camera")
		var aim: Vector3=camera.position-Vector3(0,0.57,0.8216446921)*500.0
		var center:=Vector2(aim.x,aim.z*0.57-aim.y*0.8216446921)
		for ring in data.outer_rings:
			for point in ring:
				var projected:=Vector2(point.x,point.z*0.57-point.y*0.8216446921)-center
				assert(maxf(absf(projected.x),absf(projected.y))<camera.size*0.5-1.0,"Cached image must not crop the rock silhouette")
		var mask := Cover.reveal_mesh(Vector2(400,400), Vector2(200,200), 34.0)
		var mask_colors: PackedColorArray = mask.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		assert(mask_colors[0].a == 1.0)
		assert(mask_colors[20 * 41 + 20].a < 0.04)
		assert(data == original)
		view.free()
	print("COVERED_GALLERY_OK: 8 orientations, tapered curved floor, open hollow ends, deterministic shell, partial fade, local reversible reveal")
	print("COVER_JUNCTION_OK: shared shell/room depth, translated occluders, crowns match portal heights")
	quit()
