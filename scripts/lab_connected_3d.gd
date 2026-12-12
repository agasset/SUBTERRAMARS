extends Node3D
const ROCK = preload("res://assets/biomes/oxidized/textures/paret_01.png")
var seed_value: int = 134050
var cut: float = 0.83
var orbit: float = 0.0
var pitch: float = 0.85
var zoom: float = 31.0
var roof: bool = false
var diagnostic: bool = false
var camera: Camera3D
var geometry: MeshInstance3D
var panel: PanelContainer
var hud: Label
var tools: Array[SurfaceTool] = []
var room_specs: Array[Dictionary] = []
const STEPS: int = 24
func _ready() -> void:
	var environment_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("080b10")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = 0.65
	environment_node.environment = env
	add_child(environment_node)
	for i in range(2):
		var light := DirectionalLight3D.new()
		light.rotation_degrees = Vector3(-55, -35+i*180, 0)
		light.light_energy = 1.3 if i == 0 else 0.4
		add_child(light)
	geometry = MeshInstance3D.new()
	add_child(geometry)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	add_child(camera)
	camera.current = true
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel = PanelContainer.new()
	root.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -282
	panel.offset_right = -12
	panel.offset_top = 12
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035,0.05,0.065,0.95)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel",style)
	hud = Label.new()
	hud.add_theme_color_override("font_color",Color("ffe45c"))
	hud.add_theme_font_size_override("font_size",15)
	panel.add_child(hud)
	_update_camera()
	_rebuild()
func _update_camera() -> void:
	camera.size = zoom
	camera.position = Vector3(sin(orbit)*cos(pitch),sin(pitch),cos(orbit)*cos(pitch))*65.0
	camera.look_at(Vector3(0,1.3,0),Vector3.UP)
func _tri(surface: int,a: Vector3,b: Vector3,c: Vector3,desired: Vector3) -> void:
	var n := (c-a).cross(b-a)
	if n.length_squared() < 0.00000001: return
	var vertices: Array[Vector3] = [a,b,c]
	if n.dot(desired)<0.0:
		vertices = [a,c,b]
		n = -n
	var st: SurfaceTool = tools[surface]
	for p in vertices:
		st.set_normal(n.normalized())
		st.set_uv(Vector2(p.x+p.z*0.37,p.y+p.z*0.73)*0.55 if surface != 0 else Vector2(p.x,p.z)*0.36)
		st.add_vertex(p)
func _quad(surface: int,a: Vector3,b: Vector3,c: Vector3,d: Vector3,n: Vector3) -> void:
	_tri(surface,a,b,c,n)
	_tri(surface,a,c,d,n)
func _material(index: int) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if diagnostic:
		mat.albedo_color = [Color("77b891"),Color("b67b50"),Color("628dc2")][index]
	else:
		mat.albedo_texture = ROCK
		mat.albedo_color = [Color(1.0,0.87,0.70),Color(0.82,0.78,0.74),Color(0.54,0.49,0.45)][index]
	return mat
func _room_radius(a: float,spec: Dictionary) -> float:
	return float(spec.radius)*(1.0+0.15*sin(a*3.0+float(spec.phase))+0.07*cos(a*7.0+float(spec.phase)))
func _room(spec: Dictionary) -> Dictionary:
	var center: Vector3 = spec.center
	var direction: Vector3 = spec.direction
	var lateral := Vector3(-direction.z,0,direction.x)
	var angle: float = atan2(direction.z,direction.x)
	var radius: float = _room_radius(angle,spec)
	var width: float = spec.width
	var height: float = spec.height
	var thickness: float = spec.thickness
	var wall: float = spec.wall
	var half_angle := atan(width*0.5/radius)
	var angles: Array[float] = []
	for i in range(180):
		var a: float = -PI+TAU*float(i)/180.0
		if absf(a)>half_angle+0.00001: angles.append(a)
	for j in range(STEPS+1):
		var x: float = -cos(PI*float(j)/STEPS)*width*0.5
		angles.append(atan(x/radius))
	angles.sort()
	var sections: Array[Dictionary] = []
	var profile := PackedVector3Array()
	var camera_side := Vector3(sin(orbit),0,cos(orbit))
	for a in angles:
		var outward := Vector3(cos(angle+a),0,sin(angle+a))
		var inner: Vector3 = center+outward*_room_radius(angle+a,spec)
		var outer: Vector3 = inner+outward*thickness
		var sill: float = 0.0
		var portal: bool = absf(a)<=half_angle+0.00001
		if portal:
			var x: float = clampf(tan(a)*radius,-width*0.5,width*0.5)
			inner = center+direction*radius+lateral*x
			outer = inner+direction*thickness
			sill = height*sqrt(maxf(0.0,1.0-pow(x/(width*0.5),2)))
			profile.append(outer+Vector3.UP*sill)
		var front: float = smoothstep(-0.15,0.95,outward.dot(camera_side))
		var top: float = lerpf(wall,maxf(0.28,wall*(1.0-cut)),front)
		# Preserve the actual arch even on a cut-away wall.
		if portal: top = maxf(top,sill+0.18)
		sections.append({"i":inner,"o":outer,"s":sill,"t":top,"p":portal})
	for i in range(sections.size()):
		var a: Dictionary = sections[i]
		var b: Dictionary = sections[(i+1)%sections.size()]
		var ia: Vector3 = a.i
		var ib: Vector3 = b.i
		var oa: Vector3 = a.o
		var ob: Vector3 = b.o
		var ta := Vector3.UP*float(a.t)
		var tb := Vector3.UP*float(b.t)
		var sa := Vector3.UP*float(a.s)
		var sb := Vector3.UP*float(b.s)
		var n := ((ia+ib)*0.5-center).normalized()
		_tri(0,center,ia,ib,Vector3.UP)
		_quad(0,ia,oa,ob,ib,Vector3.UP)
		_quad(1,ia+sa,ib+sb,ib+tb,ia+ta,-n)
		_quad(1,oa+sa,oa+ta,ob+tb,ob+sb,n)
		_quad(2,ia+ta,ib+tb,ob+tb,oa+ta,Vector3.UP)
		if a.p and b.p: _quad(1,ia+sa,oa+sa,ob+sb,ib+sb,Vector3.DOWN)
		if roof: _tri(2,center+Vector3.UP*wall,ia+ta,ib+tb,Vector3.UP)
	return {"profile":profile,"center":center+direction*(radius+thickness),"direction":direction,"width":width,"height":height}
func _gallery(a: Dictionary,b: Dictionary,curve: float) -> void:
	var pa: PackedVector3Array = a.profile
	var pb: PackedVector3Array = b.profile
	if pa.size()!=STEPS+1 or pb.size()!=STEPS+1: return
	var start: Vector3 = a.center
	var end: Vector3 = b.center
	var axis := (end-start).normalized()
	var side := Vector3(-axis.z,0,axis.x)
	var previous := PackedVector3Array()
	for i in range(65):
		var t: float = float(i)/64.0
		var ring := PackedVector3Array()
		for j in range(STEPS+1):
			# Exact shared boundary vertices, B reversed because its outward axis is opposite.
			var p: Vector3 = pa[j].lerp(pb[STEPS-j],t)+side*curve*pow(sin(PI*t),2)
			ring.append(p)
		if i>0:
			for j in range(STEPS):
				_quad(2,previous[j],previous[j+1],ring[j+1],ring[j],Vector3.UP)
			_quad(0,previous[0],ring[0],ring[STEPS],previous[STEPS],Vector3.UP)
		previous = ring
func _rebuild() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	tools.clear()
	for i in range(3):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_material(_material(i))
		tools.append(st)
	var ra: float = rng.randf_range(5.5,8.0)
	var rb: float = rng.randf_range(5.5,8.0)
	var separation: float = ra+rb+rng.randf_range(9.0,13.0)
	var axis := Vector3(cos(rng.randf_range(-0.4,0.4)),0,0)
	# One axis shared by both endpoints.
	var angle: float = rng.randf_range(-0.5,0.5)
	axis = Vector3(cos(angle),0,sin(angle))
	var specs: Array[Dictionary] = []
	for i in range(2):
		specs.append({"center":axis*separation*0.5*(-1.0 if i==0 else 1.0),"direction":axis*(1.0 if i==0 else -1.0),"radius":ra if i==0 else rb,"phase":rng.randf_range(0,TAU),"width":rng.randf_range(2.4,3.8),"height":rng.randf_range(2.1,3.0),"thickness":0.9,"wall":4.6})
	var a := _room(specs[0])
	var b := _room(specs[1])
	_gallery(a,b,rng.randf_range(-2.0,2.0))
	var mesh := ArrayMesh.new()
	for st in tools: st.commit(mesh)
	geometry.mesh = mesh
	hud.text = "OXIDAT_80 · LAB 3D\nLlavor %d\n2 sales · 1 galeria · 2 boques\nRetall frontal: %d%%\nSostre: %s\nMaterials: %s\n\nCONTROLS\nN / M    Nova llavor\nJ / K     Retall - / +\nH          Retall complet / parcial\nX          Sostre sales\nT          Materials diagnòstic\nFletxes  Girar càmera\nRoda     Zoom\nF10       Ocultar llegenda\nEsc        Sortir\n\nTerra: verd (T)\nParets: marró (T)\nSostre i coberta: blau (T)" % [seed_value,roundi(cut*100.0),"ON" if roof else "OFF","DIAGNÒSTIC" if diagnostic else "OXIDADES"]
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP: zoom = maxf(8.0,zoom*0.9)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(75.0,zoom/0.9)
		_update_camera()
	if not (event is InputEventKey) or not event.pressed: return
	match event.keycode:
		KEY_ESCAPE: get_tree().quit(); return
		KEY_F10: panel.visible = not panel.visible; return
		KEY_N: seed_value += 1
		KEY_M: seed_value -= 1
		KEY_J: cut = maxf(0.0,cut-0.1)
		KEY_K: cut = minf(1.0,cut+0.1)
		KEY_H: cut = 0.83 if cut<0.4 else 0.0
		KEY_X: roof = not roof
		KEY_T: diagnostic = not diagnostic
		KEY_LEFT: orbit -= 0.15
		KEY_RIGHT: orbit += 0.15
		KEY_UP: pitch = minf(1.48,pitch+0.1)
		KEY_DOWN: pitch = maxf(0.12,pitch-0.1)
		_: return
	_update_camera()
	_rebuild()
