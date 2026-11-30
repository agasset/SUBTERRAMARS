extends SceneTree
const Pilot = preload("res://scripts/portal_wall_pilot.gd")
func _initialize() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	Pilot._quad(surface,[Vector3(0,0,0),Vector3(1,0,0),Vector3(1,1,0),Vector3(0,1,0)],Color.WHITE,Vector3.FORWARD)
	Pilot._quad(surface,[Vector3(0,1,0),Vector3(1,1,0),Vector3(1,1,1),Vector3(0,1,1)],Color.WHITE,Vector3.UP,PackedFloat32Array(),[],1.0)
	var source := surface.commit()
	var original := source.surface_get_arrays(0)
	var joined := Pilot._blend_oxide_seams(source).surface_get_arrays(0)
	for attribute in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_COLOR,Mesh.ARRAY_INDEX]: assert(original[attribute]==joined[attribute])
	var edge_normals: Array[Vector3] = []
	for i in range(joined[Mesh.ARRAY_VERTEX].size()):
		assert(joined[Mesh.ARRAY_NORMAL][i].is_finite())
		if joined[Mesh.ARRAY_VERTEX][i].is_equal_approx(Vector3(0,1,0)):
			assert(is_equal_approx(joined[Mesh.ARRAY_TEX_UV][i].x,0.5))
			edge_normals.append(joined[Mesh.ARRAY_NORMAL][i])
	for normal in edge_normals: assert(normal.dot(edge_normals[0])>0.9)
	var two_sides := SurfaceTool.new()
	two_sides.begin(Mesh.PRIMITIVE_TRIANGLES)
	var face := [Vector3.ZERO,Vector3.RIGHT,Vector3(1,1,0),Vector3.UP]
	Pilot._quad(two_sides,face,Color.WHITE,Vector3.FORWARD,PackedFloat32Array(),[],1.0)
	Pilot._quad(two_sides,face,Color.WHITE,Vector3.BACK,PackedFloat32Array(),[],1.0)
	var opposed := two_sides.commit()
	var before := opposed.surface_get_arrays(0)
	var after := Pilot._blend_oxide_seams(opposed).surface_get_arrays(0)
	for i in range(before[Mesh.ARRAY_NORMAL].size()): assert(before[Mesh.ARRAY_NORMAL][i].is_equal_approx(after[Mesh.ARRAY_NORMAL][i]))
	print("OXIDE_SEAM_SHADING_OK: exact geometry/colour, continuous crown focus, softened lighting, opposing faces preserved")
	quit()
