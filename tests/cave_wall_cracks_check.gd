extends SceneTree
const Cracks = preload("res://scripts/cave_wall_cracks.gd")
const Pilot = preload("res://scripts/portal_wall_pilot.gd")

func _initialize() -> void:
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
		var room := Pilot.room_geometry(contour, sockets, 5.0)
		var original := room.duplicate(true)
		var cracks := Cracks.layout(room, 134050)
		assert(cracks.size() >= 2 and cracks.size() <= Cracks.LIMIT)
		assert(cracks == Cracks.layout(room, 134050))
		assert(cracks != Cracks.layout(room, 134051))
		assert(room == original)
		for crack in cracks:
			assert(crack.center.y - crack.height * 0.5 > 0.0)
			assert(crack.center.y + crack.height * 0.5 < crack.wall_height)
			assert(is_equal_approx(crack.inward.length(), 1.0))
			assert(absf(crack.inward.dot(crack.tangent)) < 0.03)
			assert(preload("res://scripts/cave_rubble.gd").clear_passage(Vector2(crack.center.x,crack.center.z),crack.width * 0.5,sockets,10.0))
		var material := ShaderMaterial.new()
		material.shader = preload("res://shaders/cave_oxidized_rock.gdshader")
		Cracks.configure(material, cracks)
		assert(material.get_shader_parameter("wall_crack_count") == cracks.size())
		assert(material.get_shader_parameter("wall_crack_centers").size() == Cracks.LIMIT)
		for i in range(3): assert(material.get_shader_parameter("wall_crack_%d" % i) == Cracks.TEXTURES[i])
	print("WALL_CRACKS_OK: reused textures, deterministic bounded surface placements, both windings, clear doors, crowns and low rims")
	quit()
