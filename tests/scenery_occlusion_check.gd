extends SceneTree
const Fade = preload("res://scripts/scenery_occlusion.gd")
const Pilot = preload("res://scripts/portal_wall_pilot.gd")

func _initialize() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	Pilot._quad(surface,[Vector3(-10,0,20),Vector3(10,0,20),Vector3(10,20,20),Vector3(-10,20,20)],Color.WHITE)
	var geometry := Fade.index(surface.commit())
	var sample := Vector3(0,8,20)
	var toward_camera := Vector3(0,Fade.SIN_ELEVATION,Fade.COS_ELEVATION)
	assert(Fade.occludes(Fade.project(sample),Fade.depth(sample - toward_camera * 5.0),geometry))
	assert(not Fade.occludes(Fade.project(sample),Fade.depth(sample + toward_camera * 5.0),geometry))
	assert(not Fade.occludes(Fade.project(sample) + Vector2(40,0),-100.0,geometry))
	var rect := Rect2(Vector2(-4,-15),Vector2(8,15))
	var behind := {"flat":Vector2(0,15),"rect":rect}
	var front := {"flat":Vector2(0,35),"rect":rect}
	var masks := Fade.masks(geometry,[behind],Vector2.ZERO)
	assert(masks.size() == 1)
	assert(Fade.masks(geometry,[front],Vector2.ZERO).is_empty())
	assert(Fade.masks(geometry,[],Vector2.ZERO).is_empty())
	var translated := behind.duplicate(true)
	translated.flat += Vector2(80,-40)
	assert(masks == Fade.masks(geometry,[translated],Vector2(80,-40)))
	assert(is_equal_approx(Fade.alpha_at(masks[0].center,masks),0.28))
	assert(Fade.alpha_at(masks[0].center + masks[0].radius * 2.0,masks) == 1.0)
	var original := masks.duplicate(true)
	var mask_mesh := Fade.mask_mesh(Vector2(100,100),masks)
	assert(mask_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() < 2000)
	assert(masks == original)
	# ArrayMesh packs vertex colours to 8-bit channels.
	for color in mask_mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]: assert(color.a >= 0.28 - 1.0 / 255.0 and color.a <= 1.0)
	for vertex in mask_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]: assert(vertex.is_finite())
	# A static full tunnel image may only be drawn inside its known outline.
	var clip:=PackedVector2Array([Vector2(10,10),Vector2(70,10),Vector2(70,40),Vector2(40,40),Vector2(40,80),Vector2(10,80)])
	var clipped:=Fade.mask_mesh(Vector2(100,100),masks,clip)
	for vertex: Vector3 in clipped.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		var point:=Vector2(vertex.x,vertex.y)
		assert(point.x<=70.001 and point.y<=80.001)
		assert(point.x<=40.001 or point.y<=40.001)
	assert(masks==original)
	print("SCENERY_OCCLUSION_OK: nearer-geometry test, front targets opaque, translated rooms, local soft alpha, empty restoration")
	quit()
