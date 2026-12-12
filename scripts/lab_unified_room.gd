extends Node3D
const ROOM = preload("res://scripts/unified_room.gd")
const ROCK = preload("res://assets/biomes/oxidized/textures/paret_01.png")
var seed_value: int = 134050
var radius: float = 9.0
var wall_height: float = 5.0
var thickness: float = 1.0
var roughness: float = 0.18
var mouths: int = 3
var width: float = 3.2
var height: float = 2.8
var mouth_rotation: float = 0.0
var selected: int = 0
var overrides: Dictionary = {}
var roof: bool = false
var cut_front: bool = false
var orbit: float = 0.0
var pitch: float = 0.85
var zoom: float = 27.0
var camera: Camera3D
var mesh_node: MeshInstance3D
var panel: PanelContainer
var hud: Label
var data: Dictionary
func _ready() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("10151a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d5b9aa")
	env.ambient_light_energy = 0.7
	world_env.environment = env
	add_child(world_env)
	for i in range(2):
		var light := DirectionalLight3D.new()
		light.rotation_degrees = Vector3(-55, -35 + i*180, 0)
		light.light_energy = 1.25 if i == 0 else 0.45
		add_child(light)
	mesh_node = MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ROCK
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh_node.material_override = mat
	add_child(mesh_node)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	add_child(camera)
	camera.current = true
	var layer := CanvasLayer.new()
	add_child(layer)
	panel = PanelContainer.new()
	panel.position = Vector2(12,12)
	layer.add_child(panel)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035,0.05,0.065,0.95)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel",style)
	hud = Label.new()
	hud.add_theme_color_override("font_color",Color("ffe45c"))
	panel.add_child(hud)
	_rebuild()
	_camera()
func _rebuild() -> void:
	data = ROOM.build(seed_value,radius,wall_height,thickness,roughness,mouths,width,height,mouth_rotation,roof,cut_front,overrides)
	mesh_node.mesh = data.mesh
	var detail := "Sense boques"
	if mouths > 0:
		selected = posmod(selected,mouths)
		var p: Dictionary = data.portals[selected]
		detail = "Boca %d/%d | ample %.2f | alt %.2f | angle %.0f" % [selected+1,mouths,p.width,p.height,rad_to_deg(p.angle)]
	hud.text = "OXIDAT_79 | SALA 3D PROCEDURAL | seed %d\nRadi %.1f | paret %.1f | gruix %.1f | irregularitat %.2f\n%s\nN/M llavor | 1/2 radi | 3/4 paret | 5/6 gruix | 7/8 irregularitat\nQ/W nombre boques | Tab triar boca | A/S ample | D/F alt | C/V gir conjunt\nX sostre | H tall frontal | fletxes camera | roda zoom | F10 panell" % [seed_value,radius,wall_height,thickness,roughness,detail]
func _camera() -> void:
	camera.size = zoom
	camera.position = Vector3(sin(orbit)*cos(pitch),sin(pitch),cos(orbit)*cos(pitch))*45.0
	camera.look_at(Vector3(0,1.5,0),Vector3.UP)
func _adjust(key: String, delta: float, base: float) -> void:
	if mouths == 0: return
	var p: Dictionary = overrides.get(selected,{})
	p[key] = clampf(float(p.get(key,base))+delta,0.8,8.0)
	overrides[selected] = p
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP: zoom = maxf(5,zoom*0.9)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(70,zoom/0.9)
		_camera()
	if not (event is InputEventKey) or not event.pressed: return
	match event.keycode:
		KEY_ESCAPE: get_tree().quit(); return
		KEY_F10: panel.visible = not panel.visible; return
		KEY_LEFT: orbit -= 0.15; _camera(); return
		KEY_RIGHT: orbit += 0.15; _camera(); return
		KEY_UP: pitch = minf(1.48,pitch+0.1); _camera(); return
		KEY_DOWN: pitch = maxf(0.08,pitch-0.1); _camera(); return
		KEY_N: seed_value += 1
		KEY_M: seed_value -= 1
		KEY_1: radius = maxf(5,radius-0.5)
		KEY_2: radius = minf(18,radius+0.5)
		KEY_3: wall_height = maxf(2,wall_height-0.25)
		KEY_4: wall_height = minf(9,wall_height+0.25)
		KEY_5: thickness = maxf(0.3,thickness-0.1)
		KEY_6: thickness = minf(2.5,thickness+0.1)
		KEY_7: roughness = maxf(0,roughness-0.03)
		KEY_8: roughness = minf(0.32,roughness+0.03)
		KEY_Q: mouths = maxi(0,mouths-1)
		KEY_W: mouths = mini(8,mouths+1)
		KEY_TAB: selected = posmod(selected+1,maxi(1,mouths))
		KEY_A: _adjust("width",-0.2,width)
		KEY_S: _adjust("width",0.2,width)
		KEY_D: _adjust("height",-0.2,height)
		KEY_F: _adjust("height",0.2,height)
		KEY_C: mouth_rotation -= 0.15
		KEY_V: mouth_rotation += 0.15
		KEY_X: roof = not roof
		KEY_H: cut_front = not cut_front
		_: return
	_rebuild()
