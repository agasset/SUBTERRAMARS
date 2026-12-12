extends Node3D
## Independent laboratory: one connected indexed shell, including both flared mouths.
const ROCK = preload("res://assets/biomes/oxidized/textures/paret_01.png")
const RINGS: int = 96
const SIDES: int = 32
var width_a: float = 3.2
var width_b: float = 3.2
var height_a: float = 2.8
var height_b: float = 2.8
var angle_a: float = 0.0
var angle_b: float = 0.0
var bend: float = 2.0
var orbit: float = 0.0
var pitch: float = 0.65
var zoom: float = 23.0
var gallery: MeshInstance3D
var camera: Camera3D
var hud: Label
var panel: PanelContainer
var rock_material: StandardMaterial3D
var wire: bool = false
var cut: bool = false
var debug_mesh: MeshInstance3D

func _ready() -> void:
	var environment_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("10151a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d5b9aa")
	env.ambient_light_energy = 0.65
	environment_node.environment = env
	add_child(environment_node)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -35, 0)
	light.light_color = Color("ffd9ba")
	light.light_energy = 1.4
	add_child(light)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-25, 145, 0)
	fill.light_color = Color("a5c9e8")
	fill.light_energy = 0.45
	add_child(fill)
	rock_material = StandardMaterial3D.new()
	rock_material.albedo_texture = ROCK
	rock_material.roughness = 1.0
	rock_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	gallery = MeshInstance3D.new()
	gallery.name = "UnifiedGalleryMesh"
	gallery.material_override = rock_material
	add_child(gallery)
	debug_mesh = MeshInstance3D.new()
	add_child(debug_mesh)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	add_child(camera)
	camera.current = true
	var layer := CanvasLayer.new()
	add_child(layer)
	panel = PanelContainer.new()
	panel.position = Vector2(16, 16)
	layer.add_child(panel)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.05, 0.065, 0.94)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	hud = Label.new()
	hud.add_theme_color_override("font_color", Color("ffe45c"))
	hud.add_theme_font_size_override("font_size", 16)
	panel.add_child(hud)
	_rebuild()
	_update_camera()

func _center(t: float) -> Vector3:
	# Cubic Hermite: exact positions and independently adjustable endpoint tangents.
	var p0 := Vector3(-7, 0, 0)
	var p1 := Vector3(7, 0, 0)
	var d0 := Vector3(cos(angle_a), 0, sin(angle_a)) * 14.0
	var d1 := Vector3(cos(angle_b), 0, sin(angle_b)) * 14.0
	var t2: float = t * t
	var t3: float = t2 * t
	return p0 * (2*t3-3*t2+1) + d0 * (t3-2*t2+t) + p1 * (-2*t3+3*t2) + d1 * (t3-t2) + Vector3(0,0,bend * pow(sin(PI*t),2))

func _vertex(t: float, j: int, outer: bool) -> Vector3:
	var center := _center(t)
	var tangent := (_center(minf(1.0,t+0.001)) - _center(maxf(0.0,t-0.001))).normalized()
	var lateral := Vector3(-tangent.z,0,tangent.x)
	var flare: float = 1.0 + 0.38 * (1.0-smoothstep(0.0,0.16,minf(t,1.0-t)))
	var half_width: float = lerpf(width_a,width_b,t)*0.5*flare
	var h: float = lerpf(height_a,height_b,t)*flare
	var a: float = TAU*float(j)/float(SIDES)
	# D-shaped cross section: arched ceiling and continuous flat floor.
	var x: float = cos(a)*half_width
	var y: float = maxf(0.0,sin(a))*h
	if outer:
		var rough: float = 0.09*sin(t*97.0+a*7.0)+0.05*cos(t*173.0-a*11.0)
		x += cos(a)*(0.42+rough)
		y += (0.42+rough)*sin(a)
	return center + lateral*x + Vector3.UP*y

func _rebuild() -> void:
	var vertices := PackedVector3Array()
	var uv := PackedVector2Array()
	var indices := PackedInt32Array()
	# Same indexed surface for inner shell, outer shell and both annular mouth rims.
	# A duplicated UV seam is avoided: wraps use the same geometric ring vertices.
	for shell in range(2):
		for i in range(RINGS+1):
			var t: float = float(i)/float(RINGS)
			for j in range(SIDES):
				vertices.append(_vertex(t,j,shell==1))
				uv.append(Vector2(t*7.0,float(j)/float(SIDES)*3.0))
	var stride: int = (RINGS+1)*SIDES
	for shell in range(2):
		for i in range(RINGS):
			for j in range(SIDES):
				if cut and j < SIDES/2 and i > 5 and i < RINGS-5: continue
				var a: int = shell*stride+i*SIDES+j
				var b: int = shell*stride+i*SIDES+(j+1)%SIDES
				var c: int = a+SIDES
				var d: int = b+SIDES
				if shell==0: indices.append_array(PackedInt32Array([a,c,b,b,c,d]))
				else: indices.append_array(PackedInt32Array([a,b,c,b,d,c]))
	for i in [0,RINGS]:
		for j in range(SIDES):
			var a: int = i*SIDES+j
			var b: int = i*SIDES+(j+1)%SIDES
			if i==0: indices.append_array(PackedInt32Array([a,b,a+stride,b,b+stride,a+stride]))
			else: indices.append_array(PackedInt32Array([a,a+stride,b,b,a+stride,b+stride]))
	var normals := PackedVector3Array()
	normals.resize(vertices.size())
	for k in range(0,indices.size(),3):
		var a: int = indices[k]
		var b: int = indices[k+1]
		var c: int = indices[k+2]
		var n: Vector3 = (vertices[c]-vertices[a]).cross(vertices[b]-vertices[a])
		normals[a] += n
		normals[b] += n
		normals[c] += n
	for i in range(normals.size()): normals[i] = normals[i].normalized()
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	gallery.mesh = mesh
	var lines := ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("70e5ca")
	lines.surface_begin(Mesh.PRIMITIVE_LINES,mat)
	for i in range(0,RINGS+1,8):
		for j in range(SIDES):
			lines.surface_add_vertex(_vertex(float(i)/RINGS,j,true)+Vector3.UP*0.015)
			lines.surface_add_vertex(_vertex(float(i)/RINGS,(j+1)%SIDES,true)+Vector3.UP*0.015)
	lines.surface_end()
	debug_mesh.mesh = lines
	debug_mesh.visible = wire
	hud.text = "OXIDAT_77 | MALLA UNICA | 2 BOQUES | 1 SUPERFICIE\nA: ample %.1f / alt %.1f / angle %.0f°  |  B: ample %.1f / alt %.1f / angle %.0f°\n1/2 ample A · 3/4 ample B · Q/W alt A · E/R alt B\nA/S angle A · D/F angle B · C/V corba · X tall coberta · G eixos\nFletxes: girar camera · roda: zoom · F10 panell · Esc sortir\n%d vertexs · %d triangles" % [width_a,height_a,rad_to_deg(angle_a),width_b,height_b,rad_to_deg(angle_b),vertices.size(),indices.size()/3]

func _update_camera() -> void:
	camera.size = zoom
	camera.position = Vector3(sin(orbit)*cos(pitch),sin(pitch),cos(orbit)*cos(pitch))*30.0
	camera.look_at(Vector3(0,1.1,0),Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP: zoom = maxf(5.0,zoom*0.9)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(50.0,zoom/0.9)
		_update_camera()
	if not (event is InputEventKey) or not event.pressed: return
	match event.keycode:
		KEY_ESCAPE: get_tree().quit()
		KEY_F10: panel.visible = not panel.visible
		KEY_LEFT: orbit -= 0.15; _update_camera()
		KEY_RIGHT: orbit += 0.15; _update_camera()
		KEY_UP: pitch = minf(1.45,pitch+0.12); _update_camera()
		KEY_DOWN: pitch = maxf(0.05,pitch-0.12); _update_camera()
		KEY_1: width_a = maxf(1.5,width_a-0.2)
		KEY_2: width_a = minf(5.0,width_a+0.2)
		KEY_3: width_b = maxf(1.5,width_b-0.2)
		KEY_4: width_b = minf(5.0,width_b+0.2)
		KEY_Q: height_a = maxf(1.2,height_a-0.2)
		KEY_W: height_a = minf(4.5,height_a+0.2)
		KEY_E: height_b = maxf(1.2,height_b-0.2)
		KEY_R: height_b = minf(4.5,height_b+0.2)
		KEY_A: angle_a = maxf(-1.3,angle_a-0.12)
		KEY_S: angle_a = minf(1.3,angle_a+0.12)
		KEY_D: angle_b = maxf(-1.3,angle_b-0.12)
		KEY_F: angle_b = minf(1.3,angle_b+0.12)
		KEY_C: bend = maxf(-4.0,bend-0.4)
		KEY_V: bend = minf(4.0,bend+0.4)
		KEY_X: cut = not cut
		KEY_G: wire = not wire
		_: return
	_rebuild()
