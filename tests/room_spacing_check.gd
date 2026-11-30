extends SceneTree
const Generator=preload("res://scripts/world_generator.gd")
const Fit=preload("res://scripts/room_presentation_clearance.gd")
func _initialize() -> void: call_deferred("check")
func check() -> void:
	var fallbacks:=0
	for seed_value in range(50):
		var world:=Generator.generate(seed_value,false,1)
		assert(not world.is_empty() and world.caves.size()==20)
		assert(Generator._mask_is_connected(world.walkable_mask))
		for i in range(world.caves.size()):
			for j in range(i+1,world.caves.size()):
				var a: Dictionary=world.caves[i]
				var b: Dictionary=world.caves[j]
				assert(Vector2(a.position).distance_to(b.position)+0.001>=float(a.bound_radius)+float(b.bound_radius)+100.0)
		if seed_value<3: assert(world==Generator.generate(seed_value,false,1))
		if world.fallback: fallbacks+=1
		if seed_value%10==9: print("ROOM_SPACING_PROGRESS ",seed_value+1,"/50")
	for seed_value in range(3):
		var final:=Generator.generate(seed_value,true,1)
		assert(not final.is_empty() and final.caves.size()==40 and Generator._mask_is_connected(final.walkable_mask))
	var inner:=PackedVector2Array([Vector2(-10,-10),Vector2(10,-10),Vector2(10,10),Vector2(-10,10)])
	var outer:=PackedVector2Array([Vector2(-14,-14),Vector2(14,-14),Vector2(14,14),Vector2(-14,14)])
	var data: Dictionary={"inner":inner,"outer":outer,"heights":PackedFloat32Array([40,40,40,40]),"outer_heights":PackedFloat32Array([42,42,42,42]),"lower":PackedFloat32Array([0,8,0,0]),"wall_thickness":5.0,"height":40.0,"render_height":42.0,"sockets":[{"center":Vector2(10,0),"width":12.0}]}
	var neighbor: Dictionary={"position":Vector2(0,-60),"contour":PackedVector2Array([Vector2(-30,-15),Vector2(30,-15),Vector2(30,15),Vector2(-30,15)])}
	var before:=hash([data,neighbor])
	var fitted:=Fit.fit(data,Vector2.ZERO,[neighbor])
	assert(fitted.inner==inner and fitted.outer==outer and fitted.lower==data.lower and fitted.sockets==data.sockets)
	assert(fitted.render_height<42.0)
	for i in range(4): assert(fitted.heights[i]>=data.lower[i]+5.0 and fitted.outer_heights[i]>=fitted.heights[i])
	assert(before==hash([data,neighbor]))
	neighbor.position=Vector2(0,-400)
	assert(Fit.fit(data,Vector2.ZERO,[neighbor])==data)
	print("ROOM_SPACING_OK 50 connected 20-room worlds, 3 connected 40-room worlds, deterministic placement, 100-unit margin; old-world visual fitting preserves floor/portal/world. fallbacks=",fallbacks)
	quit()
