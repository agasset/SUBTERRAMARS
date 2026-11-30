extends RefCounted
# Reusable authoring model. Only its low-resolution transparent render enters 2D.
static func create(yaw: float, neutral: bool = false) -> SubViewport:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1536, 1536)
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var model := Node3D.new()
	viewport.add_child(model)
	model.rotation.y = yaw
	# The same solid rock layers form both mouth and tunnel interior.
	# Do not add a separate thin lining: its rim detached from the boulders.
	# Wall insert, open underneath: the room/gallery provides the floor.
	# +Z is the outward face; recessed rock layers embed into the room wall.
	# Geological mouth: interlocking angular boulders rather than masonry.
	# Recessed rings form a short hollow tunnel; +Z remains outward.
	# Fixed seed keeps every rotated rendering of this generic asset identical.
	var rng := RandomNumberGenerator.new()
	rng.seed = 27112026
	# Sample only rock patches, excluding the painted floor and empty tunnel.
	var reference_image := Image.new()
	reference_image.load("res://assets/arches/cave_rock_detail_v1.png")
	var reference_texture := ImageTexture.create_from_image(reference_image)
	# Exterior samples exclude the cyan minerals and the blue tunnel entirely.
	var rock_patches: Array[Rect2] = [Rect2(0, 0, 384, 384), Rect2(384, 128, 384, 384), Rect2(128, 512, 384, 384)]
	var rock_textures: Array[Texture2D] = []
	for region in rock_patches:
		# StandardMaterial3D samples the underlying texture; an AtlasTexture's
		# region is not a substitute for remapped mesh UVs. Supply actual patches.
		rock_textures.append(ImageTexture.create_from_image(reference_image.get_region(Rect2i(region))))
	# Shallow wall insert, not a freestanding barrel-shaped tunnel.
	for layer in range(3):
		for index in range(13):
			var angle := PI * float(index) / 12.0
			if index > 0 and index < 12:
				angle += rng.randf_range(-0.055, 0.055)
			var stone := MeshInstance3D.new()
			var mesh := BoxMesh.new()
			mesh.size = Vector3(rng.randf_range(0.38, 0.55), rng.randf_range(0.32, 0.49), rng.randf_range(0.34, 0.46))
			stone.mesh = mesh
			var radius := 1.11 + 0.07 * sin(angle * 3.0 + 0.8) + rng.randf_range(-0.045, 0.095)
			stone.position = Vector3(cos(angle) * radius, sin(angle) * radius + 0.15, 0.04 - float(layer) * 0.18 + rng.randf_range(-0.04, 0.04))
			stone.scale = Vector3(rng.randf_range(0.9, 1.16), rng.randf_range(0.95, 1.22), rng.randf_range(0.8, 1.1))
			stone.rotation = Vector3(rng.randf_range(-0.22, 0.22), rng.randf_range(-0.24, 0.24), angle - PI * 0.5 + rng.randf_range(-0.13, 0.13))
			var material := StandardMaterial3D.new()
			material.albedo_color = Color.WHITE.darkened(minf(0.2, float(layer) * 0.035))
			material.roughness = 1.0
			material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			material.albedo_texture = rock_textures[(index + layer * 3) % rock_textures.size()]
			# Keep the outer material warm. Blue belongs only to the cavity:
			# use a local point light with a short range, recessed behind the lip.
			stone.material_override = material
			model.add_child(stone)
			# Broken outer shoulders and crown bury the lip in the room wall.
			# They grow away from the opening, leaving the passage unobstructed.
			if layer == 1:
				var shoulder := MeshInstance3D.new()
				var shoulder_mesh := BoxMesh.new()
				shoulder_mesh.size = Vector3(rng.randf_range(0.32, 0.48), rng.randf_range(0.24, 0.4), 0.38)
				shoulder.mesh = shoulder_mesh
				shoulder.position = Vector3(cos(angle) * (radius + 0.23), sin(angle) * (radius + 0.23) + 0.15, -0.19)
				shoulder.rotation.z = rng.randf_range(-0.18, 0.18)
				shoulder.material_override = material
				model.add_child(shoulder)
	# Reference-inspired mineral teeth, with varying lengths and real depth.
	for index in range(23):
		var x := rng.randf_range(-0.95, 0.95)
		var length := rng.randf_range(0.1, 0.32)
		var tooth := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = rng.randf_range(0.035, 0.09)
		cone.bottom_radius = 0.0
		cone.height = length
		cone.radial_segments = 5
		tooth.mesh = cone
		tooth.position = Vector3(x, sqrt(maxf(0.0, 1.15 * 1.15 - x * x)) + 0.14 - length * 0.5, rng.randf_range(-0.35, 0.22))
		var mineral := StandardMaterial3D.new()
		mineral.albedo_color = Color("9b3e20")
		mineral.emission_enabled = true
		mineral.emission = Color("b44213")
		mineral.emission_energy_multiplier = 0.65
		tooth.material_override = mineral
		model.add_child(tooth)
	var warm := OmniLight3D.new()
	warm.position = Vector3(0, 0.85, 0.65)
	warm.light_color = Color("ff6926")
	warm.light_energy = 3.0
	warm.omni_range = 2.4
	model.add_child(warm)
	var blue := OmniLight3D.new()
	blue.position = Vector3(0, 0.45, -0.62)
	blue.light_color = Color("29cde0")
	blue.light_energy = 2.0
	blue.omni_range = 0.9
	model.add_child(blue)
	var camera := Camera3D.new()
	viewport.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 3.3
	camera.position = Vector3(0, 2.5, 4)
	# look_at() requires an active tree; create() builds this viewport off-tree.
	var elevation := asin(0.57)
	camera.position = Vector3(0, 0.65 + sin(elevation) * 4.5, cos(elevation) * 4.5)
	camera.rotation.x = -elevation
	camera.name = "ArchCamera"
	model.name = "ArchModel"
	var light := DirectionalLight3D.new()
	viewport.add_child(light)
	light.rotation_degrees = Vector3(-45, -35, 0)
	light.light_energy = 1.5
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color("8c6857")
	environment.environment.ambient_light_energy = 0.25
	viewport.add_child(environment)
	if neutral:
		var grey := StandardMaterial3D.new()
		# Diagnostic entrance color; room walls remain grey.
		grey.albedo_color = Color("429fce")
		grey.roughness = 1.0
		for child in model.get_children():
			if child is MeshInstance3D:
				child.material_override = grey
			elif child is OmniLight3D:
				child.visible = false
	return viewport

static func create_wall(yaw: float) -> SubViewport:
	# Reuse precisely the same camera and lighting as the entrance authoring view.
	var viewport := create(yaw)
	var model: Node3D = viewport.get_node("ArchModel")
	for child in model.get_children():
		if child is MeshInstance3D:
			model.remove_child(child)
			child.free()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("929292")
	material.roughness = 1.0
	# One closed solid, not independent overlapping front/top strips.
	# Width 2.4, height 1.3 and constant depth 0.6 in model units.
	var wall := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(2.4, 1.3, 0.6)
	wall.mesh = mesh
	wall.position.y = 0.65
	wall.material_override = material
	model.add_child(wall)
	return viewport

static func add_junction(view: SubViewport, wall_a: Vector2, wall_b: Vector2, target_model: Node3D = null) -> void:
	# Wall endpoints expressed in the unrotated entrance's X/Z plane.
	# Each shoulder reaches a different depth when the wall is oblique.
	var model: Node3D = target_model if target_model != null else view.get_node("ArchModel")
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var left := wall_a if wall_a.x < wall_b.x else wall_b
	var right := wall_b if wall_a.x < wall_b.x else wall_a
	for side in [-1.0,1.0]:
		var target := left if side < 0 else right
		var inner_front := Vector3(side*0.88,0,0.0)
		var outer_front := Vector3(side*1.36,0,0.0)
		var inner_back := Vector3(target.x,0,target.y)
		var outer_back := inner_back+Vector3(side*0.48,0,0)
		var up := Vector3(0,0.22,0)
		for quad in [[inner_front,inner_back,inner_back+up,inner_front+up],[outer_front,outer_front+up,outer_back+up,outer_back],[inner_front+up,inner_back+up,outer_back+up,outer_front+up]]:
			var normal: Vector3 = (quad[1]-quad[0]).cross(quad[2]-quad[0]).normalized()
			for k in [0,1,2,0,2,3]:
				surface.set_normal(normal)
				surface.add_vertex(quad[k])
	# Continue the curved vault to the oblique wall, rather than placing a
	# flat lintel through the existing arch. The two shoulders end at its feet.
	for step in range(24):
		var t0 := float(step)/24.0
		var t1 := float(step+1)/24.0
		var points: Array[Vector3] = []
		for t in [t0,t1]:
			var x: float = lerpf(-1.11,1.11,t)
			var h: float = 0.15+1.11*sqrt(maxf(0.0,1.0-pow((x/1.11),2.0)))
			var back: Vector2 = left.lerp(right,t)
			points.append(Vector3(x,h,0))
			points.append(Vector3(back.x,h,back.y))
		var lift := Vector3(0,0.24,0)
		for quad in [[points[0],points[2],points[3],points[1]],[points[0]+lift,points[1]+lift,points[3]+lift,points[2]+lift]]:
			var normal: Vector3 = (quad[1]-quad[0]).cross(quad[2]-quad[0]).normalized()
			for k in [0,1,2,0,2,3]:
				surface.set_normal(normal)
				surface.add_vertex(quad[k])

	var mesh := MeshInstance3D.new()
	mesh.mesh = surface.commit()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.WHITE
	var image := Image.new()
	image.load("res://assets/arches/cave_rock_detail_v1.png")
	material.albedo_texture = ImageTexture.create_from_image(image)
	material.uv1_triplanar = true
	material.uv1_scale = Vector3.ONE*0.6
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material_override = material
	model.add_child(mesh)

static func _rock_vault() -> MeshInstance3D:
	# Continuous hollow geological shell; the cavity remains open end to end.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in range(8):
		for segment in range(24):
			var corners: Array[Vector3] = []
			var coordinates: Array[Vector2] = []
			for offset in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 0)]:
				var depth: int = ring + offset.x
				var section: int = segment + offset.y
				var angle := PI * float(section) / 24.0
				# Recess the lining behind the mouth and bury its rim in the
				# outer rocks instead of exposing a separate thin inner arch.
				var radius := 1.01 + 0.045 * sin(float(section) * 2.7 + float(depth) * 1.3)
				corners.append(Vector3(cos(angle) * radius, sin(angle) * radius + 0.15, -0.13 - float(depth) * 0.17))
				coordinates.append(Vector2(float(section) / 12.0, float(depth) / 4.0))
			for vertex in [0, 1, 2, 0, 2, 3]:
				surface.set_uv(coordinates[vertex])
				surface.add_vertex(corners[vertex])
	surface.generate_normals()
	var vault := MeshInstance3D.new()
	vault.mesh = surface.commit()
	var rock := StandardMaterial3D.new()
	rock.cull_mode = BaseMaterial3D.CULL_DISABLED
	rock.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	rock.albedo_texture = load("res://assets/textures/paret_gruta.png")
	rock.albedo_color = Color("a56c53")
	rock.roughness = 1.0
	vault.material_override = rock
	return vault
