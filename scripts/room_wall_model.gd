extends RefCounted
## Authoring geometry rendered into transparent layers for the 2D game.
static func create(inner: PackedVector2Array, outer: PackedVector2Array, front_pass: bool, openings: Array = []) -> SubViewport:
	var view := SubViewport.new()
	view.size = Vector2i(1536, 1536)
	view.transparent_bg = true
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var area := 0.0
	for i in range(inner.size()):
		area += inner[i].cross(inner[(i+1)%inner.size()])
	var normals := PackedVector2Array()
	for i in range(inner.size()):
		var previous := (inner[i]-inner[(i-1+inner.size())%inner.size()]).normalized()
		var following := (inner[(i+1)%inner.size()]-inner[i]).normalized()
		normals.append((previous+following).normalized().orthogonal() * (1.0 if area > 0 else -1.0))
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lines := SurfaceTool.new()
	lines.begin(Mesh.PRIMITIVE_LINES)
	var rear_start := 0
	var rear_end := 0
	for i in range(inner.size()):
		if inner[i].x < inner[rear_start].x:
			rear_start = i
		if inner[i].x > inner[rear_end].x:
			rear_end = i
	# Choose the contiguous left-to-right contour chain with the smaller
	# average ground Y. Orientation-based filtering left gaps at concavities.
	var chain := {}
	var sum_forward := 0.0
	var count_forward := 0
	var cursor := rear_start
	while cursor != rear_end:
		chain[cursor] = true
		sum_forward += inner[cursor].y
		count_forward += 1
		cursor = (cursor+1)%inner.size()
	var sum_other := 0.0
	var count_other := 0
	for i in range(inner.size()):
		if not chain.has(i):
			sum_other += inner[i].y
			count_other += 1
	var use_forward := sum_forward / maxf(1,count_forward) < sum_other / maxf(1,count_other)
	for i in range(inner.size()):
		var j := (i+1)%inner.size()
		var rear := chain.has(i) == use_forward
		if rear == front_pass:
			continue
		# Continuous vertex heights at the side transitions; no detached strips.
		# Shared vertex heights preserve the joins between the two render layers.
		# Foreground is cut down to the floor datum so the room stays readable.
		var ha := 30.0 * (1.0-smoothstep(-0.4,0.4,normals[i].y))
		var hb := 30.0 * (1.0-smoothstep(-0.4,0.4,normals[j].y))
		# The low foreground must rise into each entrance's solid jamb.
		# Cutting a hole alone cannot join a zero-height crown to a tall mouth.
		for opening in openings:
			var center: Vector2 = opening.center
			var direction: Vector2 = opening.direction
			var width: float = opening.width
			for endpoint in [0,1]:
				var point: Vector2 = inner[i] if endpoint == 0 else inner[j]
				var delta := point-center
				var across := absf(delta.dot(direction.orthogonal()))
				var along := absf(delta.dot(direction))
				var weight := (1.0-smoothstep(width*0.6,width*1.35,across)) * (1.0-smoothstep(width,width*1.5,along))
				var join_height := width*1.45/1.82*weight
				if endpoint == 0: ha = maxf(ha,join_height)
				else: hb = maxf(hb,join_height)
		var bottom := 0.0
		var passage_cut := false
		for opening in openings:
			var center: Vector2 = opening.center
			var direction: Vector2 = opening.direction
			# Cut the entire solid section if its footprint crosses the passage.
			# Raising only its base left an overhanging wedge behind the entrance.
			var across := direction.orthogonal()
			# Cut only the clear opening. The solid rock jambs extend beyond
			# this width and must overlap the wall, rather than float in a gap.
			var half_width: float = float(opening.width)*0.95
			var values: Array[float] = [(inner[i]-center).dot(across),(inner[j]-center).dot(across),(outer[i]-center).dot(across),(outer[j]-center).dot(across)]
			var middle := (inner[i]+inner[j]+outer[i]+outer[j])*0.25-center
			# Classify the section at its centre; testing any corner removed an
			# extra wall-thickness wedge on each side of oblique entrances.
			if absf(middle.dot(across)) < half_width and absf(middle.dot(direction)) < float(opening.width):
				passage_cut = true
		if passage_cut:
			continue
		var a := Vector3(inner[i].x,bottom,inner[i].y)
		var b := Vector3(inner[j].x,bottom,inner[j].y)
		var c := Vector3(outer[j].x,bottom,outer[j].y)
		var d := Vector3(outer[i].x,bottom,outer[i].y)
		var at := Vector3(a.x,ha,a.z)
		var bt := Vector3(b.x,hb,b.z)
		var ct := Vector3(c.x,hb,c.z)
		var dt := Vector3(d.x,ha,d.z)
		for edge in [[a,b],[d,c],[at,bt],[dt,ct],[a,at],[d,dt],[at,dt]]:
			lines.add_vertex(edge[0])
			lines.add_vertex(edge[1])
		for quad in [[a,b,bt,at],[d,dt,ct,c],[at,bt,ct,dt],[a,d,c,b]]:
			# Flat face normals: smoothing the crown together with vertical
			# faces made the solid wall read as an inflated rubber tube.
			var normal: Vector3 = (quad[1]-quad[0]).cross(quad[2]-quad[0]).normalized()
			for k in [0,1,2,0,2,3]:
				surface.set_normal(normal)
				surface.add_vertex(quad[k])
	var mesh := MeshInstance3D.new()
	mesh.mesh = surface.commit()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.WHITE
	var rock_image := Image.new()
	rock_image.load("res://assets/arches/cave_rock_detail_v1.png")
	material.albedo_texture = ImageTexture.create_from_image(rock_image)
	material.uv1_triplanar = true
	material.uv1_scale = Vector3.ONE*0.025
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.roughness = 1.0
	mesh.material_override = material
	view.add_child(mesh)
	var wire := MeshInstance3D.new()
	wire.mesh = lines.commit()
	var ink := StandardMaterial3D.new()
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.albedo_color = Color("123d55")
	ink.no_depth_test = true
	wire.material_override = ink
	# Diagnostic wireframe disabled for the textured preview.
	wire.free()
	var bounds := Rect2(inner[0],Vector2.ZERO)
	for point in outer:
		bounds = bounds.expand(point)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = maxf(bounds.size.x+80, bounds.size.y*0.57+120)
	var center := bounds.get_center()
	var elevation := asin(0.57)
	camera.position = Vector3(center.x,500*sin(elevation),center.y+500*cos(elevation))
	camera.rotation.x = -elevation
	view.add_child(camera)
	view.set_meta("camera",camera)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-45,-30,0)
	view.add_child(light)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color.WHITE
	environment.environment.ambient_light_energy = 0.6
	view.add_child(environment)
	return view
