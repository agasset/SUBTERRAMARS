extends SceneTree

const Pilot = preload("res://scripts/portal_wall_pilot.gd")

func _initialize() -> void:
	# Rotate the socket through frontal and side orientations on a curved room.
	for orientation in range(8):
		var angle := TAU * float(orientation) / 8.0
		var axis := Vector2(cos(angle), sin(angle))
		var contour := PackedVector2Array()
		for i in range(256):
			var a := TAU * float(i) / 256.0
			contour.append(Vector2(cos(a), sin(a)) * 100.0)
		var center := axis * 100.0
		var width := 24.0
		var data := Pilot.geometry(contour, center, axis, width)
		assert(data.outer.size() == 67)
		for i in range(data.outer.size()):
			assert(is_equal_approx(data.outer[i].distance_to(data.inner[i]), width * 0.22))
			assert(data.lower[i] >= 0.0 and data.lower[i] < data.height)
		# Two exact shared feet and a clear passage. No wall base under the arch.
		assert(data.outer[17].is_equal_approx(center - data.across * width * 0.5))
		assert(data.outer[49].is_equal_approx(center + data.across * width * 0.5))
		assert(data.outer[16].is_equal_approx(data.outer[17]))
		assert(data.inner[16].is_equal_approx(data.inner[17]))
		assert(data.outer[49].is_equal_approx(data.outer[50]))
		assert(data.inner[49].is_equal_approx(data.inner[50]))
		assert(is_equal_approx(data.lower[33], width * 0.72))
		for i in range(18, 49): assert(data.lower[i] > 0.0)
		# A dark reveal must not tint the room-facing wall above the opening
		# into a rectangular patch (visible at S02-B19).
		var shaded := data.duplicate(true)
		shaded["textured"] = true
		shaded["clean"] = true
		var shaded_view := Pilot.create(shaded)
		var arrays: Array = (shaded_view.get_child(0) as MeshInstance3D).mesh.surface_get_arrays(0)
		var face_normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var face_colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var dark_reveal := false
		for vertex in range(face_normals.size()):
			assert(is_equal_approx(face_colors[vertex].a, 1.0))
			if absf(face_normals[vertex].y) < 0.001:
				assert(face_colors[vertex].is_equal_approx(Color.WHITE))
			if face_normals[vertex].y < -0.01 and face_colors[vertex].r < 0.3:
				dark_reveal = true
		assert(dark_reveal)
		shaded_view.free()
	# Complete ring with multiple widths, both contour windings and wrap seam.
	for reverse in [false, true]:
		var contour := PackedVector2Array()
		for i in range(256):
			var angle := TAU * float(i) / 256.0
			contour.append(Vector2(cos(angle), sin(angle)) * 100.0)
		if reverse: contour.reverse()
		var sockets: Array = []
		for i in range(5):
			var angle := TAU * float(i) / 5.0
			var axis := Vector2(cos(angle), sin(angle))
			sockets.append({"center": axis * 100.0, "direction": axis, "width": 20.0 + i * 2.0})
		var room := Pilot.room_geometry(contour, sockets, 5.0)
		assert(room.closed and room.textured and room.portal_count == 5)
		assert(room.outer[0].distance_to(room.outer[-1]) <= 3.01)
		var holes := 0
		for i in range(room.outer.size()):
			assert(is_equal_approx(room.outer[i].distance_to(room.inner[i]), 5.0))
			assert(room.heights[i] >= room.lower[i])
			if room.lower[i] > 0.0 and room.lower[posmod(i - 1, room.lower.size())] == 0.0:
				holes += 1
		assert(holes == 5)
		assert(not Geometry2D.triangulate_polygon(room.outer).is_empty())
		assert(not Geometry2D.triangulate_polygon(room.inner).is_empty())
		assert(room.stalactites.size() > 10 and room.stalactites.size() <= 220)
		assert(room.stalactites == Pilot.stalactites(room, 27112026))
		assert(room.stalactites != Pilot.stalactites(room, 27112027))
		for stone in room.stalactites:
			assert(stone.root.y - stone.length > stone.floor + 0.9)
			assert(stone.root.y > room.height * 0.48)
			assert(stone.length > 0.0 and stone.radius > 0.0)
		var contact := Pilot.ground_contact(room, sockets, 5.0, 27112026)
		assert(room.contact.stones == contact.stones and room.contact.aprons == contact.aprons)
		assert(room.contact.aprons.size() > 0)
		assert(room.contact.stones.size() > 0 and room.contact.stones.size() <= 360)
		for stone in room.contact.stones:
			assert(Pilot._clear_passage(stone.center, stone.radius * 1.2, sockets, 15.0))
		for apron in room.contact.aprons:
			for point in apron.points:
				assert(Pilot._clear_passage(point, 0.3, sockets, 15.0))
		assert(room.roof == Pilot.roof_geometry(room, 5.0, 27112026))
		var roof_area := 0
		for i in range(room.roof.size()):
			var part: Dictionary = room.roof[i]
			assert(part.top >= part.bottom)
			assert(part.bottom > room.lower[i])
			if part.depth > 0.5:
				roof_area += 1
				assert((room.inner[i] - room.outer[i]).y > 0.0)
		assert(roof_area > 0 and roof_area < room.roof.size() / 2)
		assert(room.stalagmites.size() > 0 and room.stalagmites.size() <= 32)
		for stone in room.stalagmites:
			assert(stone.up and stone.length > 0.0 and stone.root.y <= 0.0)
			assert(Pilot._clear_passage(Vector2(stone.root.x, stone.root.z), stone.radius, sockets, 15.0))
		assert(room.contact.mouth_rocks.size() == 150)
		for stone in room.contact.mouth_rocks:
			assert(stone.y - 0.12 >= stone.clearance)
		var clean := Pilot.clean_presentation(room)
		assert(clean.outer == room.outer and clean.inner == room.inner and clean.lower == room.lower)
		assert(clean.roof.is_empty() and clean.stalactites.is_empty() and clean.stalagmites.is_empty())
		assert(not clean.contact.draw_talus and clean.contact.mouth_rocks.is_empty())
		assert(clean.contact.stones == room.contact.stones and not room.roof.is_empty())
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in range(12):
		left.append(Vector2(float(i) * 8.0, -12.0 + float(i) * 0.4))
		right.append(Vector2(float(i) * 8.0, 12.0 - float(i) * 0.4))
	var gallery := Pilot.gallery_geometry(left, right, 5.0, 24.0, 18.0)
	assert(not gallery.closed and gallery.breaks == PackedInt32Array([11]))
	for i in range(12):
		assert(gallery.inner[i] == left[i] and gallery.inner[i + 12] == right[i])
		assert(is_equal_approx(gallery.outer[i].distance_to(gallery.inner[i]), 5.0))
	assert(is_equal_approx(gallery.heights[0], 24.0) and is_equal_approx(gallery.heights[11], 18.0))
	var gallery_contact := Pilot.gallery_ground_contact(gallery, 5.0, 134050)
	assert(gallery_contact == Pilot.gallery_ground_contact(gallery, 5.0, 134050))
	assert(gallery_contact != Pilot.gallery_ground_contact(gallery, 5.0, 134051))
	assert(gallery_contact.aprons.size() == 22 and not gallery_contact.draw_talus)
	assert(gallery_contact.stones.size() > 20 and gallery_contact.stones.size() <= 360)
	var sides := [0, 0]
	for stone in gallery_contact.stones:
		sides[0 if stone.center.y < 0.0 else 1] += 1
		var half_width: float = 12.0 - stone.center.x * 0.05
		assert(absf(stone.center.y) - stone.radius * 1.15 >= half_width * 0.64 - 0.01)
	for side in sides: assert(side > 10)
	for apron in gallery_contact.aprons:
		# Neither mouth nor the break between left and right gets a cross-strip.
		assert(absf(apron.points[0].x - apron.points[3].x) <= 8.01)
		for point in apron.points: assert(signf(point.y) == signf(apron.points[0].y))
	gallery["opacity"] = PackedFloat32Array()
	for i in range(24): gallery.opacity.append(1.0 - float(i % 12) / 11.0)
	var faded := Pilot.gallery_ground_contact(gallery, 5.0, 134050)
	assert(faded.aprons[0].opacity[0] == 1.0 and faded.aprons[-1].opacity[1] == 0.0)
	for i in range(faded.stones.size()):
		assert(faded.stones[i].center == gallery_contact.stones[i].center)
		assert(is_equal_approx(faded.stones[i].opacity, 1.0 - faded.stones[i].center.x / 88.0))
	var debris := SurfaceTool.new()
	debris.begin(Mesh.PRIMITIVE_TRIANGLES)
	assert(Pilot._ground_contact_mesh(debris, faded, -1) == faded.stones.size())
	var rock_colors: PackedColorArray = debris.commit().surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var minimum_alpha := 1.0
	for color in rock_colors: minimum_alpha = minf(minimum_alpha, color.a)
	assert(minimum_alpha < 0.1)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	Pilot._quad(surface, [Vector3.ZERO, Vector3.RIGHT, Vector3(1, 0, 1), Vector3.BACK], Color.WHITE, Vector3.UP)
	var normals: PackedVector3Array = surface.commit().surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
	for normal in normals: assert(normal.y > 0.99)
	print("GALLERY_WALL_OK: floor edges preserved, variable width, separate open sides, consistent upward normals")
	print("GALLERY_CONTACT_OK: deterministic, both sides, clear center, open mouths, fading dust and gravel")
	print("PORTAL_WALL_PILOT_OK: 8 orientations, shared feet, inward thickness, open passage")
	print("PORTAL_SHADE_OK: uniform room faces above apertures, dark reveals, opaque alpha")
	print("ROOM_WALL_OK: 5 apertures, both windings, closed perimeter, constant thickness, valid heights")
	print("STALACTITES_OK: deterministic, bounded count, aperture clearance, low rim excluded")
	print("GROUND_CONTACT_OK: deterministic, bounded debris, aperture footprints clear")
	print("CAVE_VOLUME_OK: partial rear roof, upright formations, rocks outside aperture clearance")
	quit()
