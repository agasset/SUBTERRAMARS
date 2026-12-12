extends Node2D
## V35.17: P06 bounded alpha aperture experiment; based on V35.12. diagnostic bridge. Never creates or alters a campaign save.
const Generator = preload("res://scripts/world_generator.gd")
const ROOT := "res://assets/biomes/oxidized/rooms/prototype_01/"
const ISO := 0.57
const BIOMES := [1,4,7,10,13,16,19,20]
const BIOME_NAMES := ["Oxidades", "Cristal·lines", "Glacial", "Jardins", "Geotèrmic", "Biològic", "Llindar", "Nucli"]
var seed_value: int = 1
var biome_index: int = 0
var world: Dictionary = {}
var cam: Camera2D
var status: Label
var graph := AStarGrid2D.new()
var ready_grid := false
var points := PackedVector2Array()
var player := Vector2.ZERO
var path_index := 0
var show_sections := false
var show_mask := false
var show_art := true
var floor_texture: Texture2D
var wall_texture: Texture2D
var crown_texture: Texture2D
var relief_enabled := true
var modular_rocks: Array[Texture2D] = []
var rock_instances: Array[Dictionary] = []
const MATERIAL_DIRS := ["oxidized", "crystalline", "glacial", "gardens", "geothermal", "biological", "threshold", "core"]
const MouthDirections = preload("res://scripts/mouth_sprite_directions.gd")
var mouth_textures: Dictionary = {}
var hud_panel: ColorRect
var hud_height := 128.0
var explorer_texture: Texture2D
var mask_texture: Texture2D
var walls: Array[Dictionary] = []
var room_polygons: Array[PackedVector2Array] = []
var gallery_polygons: Array[PackedVector2Array] = []
var doors: Array[Dictionary] = []
var cell_size := 10.0
var grid_size := Vector2i.ZERO
var generating := false
var compatible := 0
const ROOM_ROOT := "res://assets/biomes/oxidized/rooms/"
const ROOM_STEPS := 180
var room_catalog: Array[Dictionary] = []
var room_instances: Array[Dictionary] = []
var show_roof := false
var show_objects := true
var biome_floor := false
var ambient_objects: Array[Dictionary] = []
var show_room_ids := true
var p06_cut_enabled := true
var legend: Label


func _texture(path: String) -> Texture2D:
	var img := Image.new()
	if img.load(path) != OK:
		return null
	return ImageTexture.create_from_image(img)

func _p(point: Vector2) -> Vector2:
	return Vector2(point.x,point.y*ISO)

func _unproject(point: Vector2) -> Vector2:
	return Vector2(point.x,point.y/ISO)

func _ready() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_load_materials()
	_load_room_catalog()
	for i in range(8):
		modular_rocks.append(_texture(ROOT+"v34/rock_%d.png" % i))
	explorer_texture = _texture(ROOT+"v17/explorer_0_0.png")
	cam = Camera2D.new()
	add_child(cam)
	cam.make_current()
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.layer = 100
	hud_panel = ColorRect.new()
	layer.add_child(hud_panel)
	hud_panel.color = Color(0.025,0.04,0.055,0.96)
	hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	legend = Label.new()
	legend.text = "V35.17 · [K] Tall P06 ON/OFF · [R] Regenerar · [B] Bioma · [G] Test HD · [H] Enquadrar · [F] Sala llunyana\n[P] Sales HD · [C] Coberta separada (no disponible HD) · [D] Eixos + ajust groc · [N] Màscara · [M] Boques · [I] Models · [O] Objectes · [T] Terra original/bioma\n[Esc / Ctrl+F8] Sortir · Clic esquerre: moure · Central/dret: càmera · Roda: zoom"
	legend.add_theme_font_size_override("font_size",15)
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_panel.add_child(legend)
	status = Label.new()
	status.add_theme_font_size_override("font_size",13)
	status.autowrap_mode = TextServer.AUTOWRAP_OFF
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_panel.add_child(status)
	get_viewport().size_changed.connect(_layout_hud)
	_layout_hud()
	_request_generation()

func _layout_hud() -> void:
	var view := get_viewport_rect().size
	var font_size := clampi(int(view.x / 78.0), 9, 15)
	legend.add_theme_font_size_override("font_size",font_size)
	status.add_theme_font_size_override("font_size",mini(font_size,13))
	legend.position = Vector2(10,6)
	legend.size = Vector2(maxf(1.0,view.x-20.0),0)
	status.position = Vector2(10,6+legend.get_minimum_size().y+4)
	status.size = Vector2(maxf(1.0,view.x-20.0),0)
	hud_height = status.position.y + 2.0 * float(font_size+6) + 8.0
	hud_panel.position = Vector2.ZERO
	hud_panel.size = Vector2(view.x,hud_height)

func _load_materials() -> void:
	var folder: String = MATERIAL_DIRS[biome_index]
	var variant := 1 + posmod(seed_value,3)
	floor_texture = _material(folder,"terra",variant)
	for model in room_catalog:
		model.erase("ambient_floor")
	wall_texture = _material(folder,"paret",variant)
	crown_texture = _material(folder,"coberta",variant)

func _material(folder: String, kind: String, variant: int) -> Texture2D:
	var path := "res://assets/biomes/%s/textures/%s_%02d.png" % [folder,kind,variant]
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	path = "res://assets/biomes/oxidized/textures/%s_01.png" % kind
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return _texture("res://assets/textures/oxidades/%s_01.png" % kind)

func _load_mouth_catalog() -> void:
	mouth_textures.clear()
	var base := "res://assets/sprites/"
	var folder := "gallery_entrances/oxidized/variants/"
	var mirrors := {1:"crystalline_mirror_v2/",2:"glacial_mirror_v1/",3:"gardens_mirror_v1/"}
	var prefix: String = mirrors.get(biome_index, "")
	for name in MouthDirections.AXES:
		var tex := _texture(base+prefix+folder+str(name)+".png")
		if tex != null:
			mouth_textures[name] = tex

func _choose_mouth(outward: Vector2) -> Dictionary:
	var inward := -_p(outward).normalized()
	var prefix := "natural_back_" if inward.y < -0.001 else "natural_open_"
	var best := -INF
	var result: Dictionary = {}
	for name in mouth_textures:
		if not str(name).begins_with(prefix):
			continue
		var axis: Vector2 = MouthDirections.AXES[name][1]-MouthDirections.AXES[name][0]
		for mirror in [false,true]:
			var candidate := Vector2(-axis.x if mirror else axis.x,axis.y).normalized()
			var score := inward.dot(candidate)-(0.002 if mirror else 0.0)
			if score > best:
				best = score
				result = {"model":name,"mirror":mirror,"rotation":candidate.angle_to(inward)}
	return result

func _request_generation() -> void:
	if generating:
		return
	generating = true
	status.text = "Generant la xarxa real · llavor %d…" % seed_value
	points.clear()
	ready_grid = false
	# Allow the status to be drawn before the production generator runs.
	await get_tree().process_frame
	await get_tree().process_frame
	var biome: int = BIOMES[biome_index]
	world = Generator.generate(seed_value, biome == 20, biome)
	generating = false
	if world.is_empty():
		status.text = "Generador: xarxa no vàlida. Prem R per provar una altra llavor."
		queue_redraw()
		return
	_build_preview()
	_frame()
	queue_redraw()

func _build_preview() -> void:
	room_polygons.clear()
	gallery_polygons.clear()
	walls.clear()
	rock_instances.clear()
	room_instances.clear()
	doors.clear()
	compatible = 0
	_load_materials()
	_load_mouth_catalog()
	for cave in world.caves:
		var poly := PackedVector2Array()
		for vertex in cave.contour:
			poly.append(cave.position + vertex)
		room_polygons.append(poly)
	var curved := 0
	for corridor in world.corridors:
		var route: PackedVector2Array = corridor.points
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for i in range(route.size()):
			var tangent := (route[mini(i+1,route.size()-1)]-route[maxi(i-1,0)]).normalized()
			var half := Generator.gallery_width_at(corridor,route[i])*0.5
			left.append(route[i]+tangent.orthogonal()*half)
			right.append(route[i]-tangent.orthogonal()*half)
			if i > 0 and i < route.size()-1:
				pass
		var poly := left.duplicate()
		for i in range(right.size()-1,-1,-1):
			poly.append(right[i])
		gallery_polygons.append(poly)
		var max_deviation := 0.0
		for point in route:
			max_deviation = maxf(max_deviation,point.distance_to(Geometry2D.get_closest_point_to_segment(point,route[0],route[route.size()-1])))
		if max_deviation > 3.0:
			curved += 1
		for side in ["a","b"]:
			var info: Dictionary = corridor.get("door_"+side,{})
			var pos: Vector2 = info.get("position",corridor.get("exit_"+side))
			var direction: Vector2 = info.get("direction",corridor.get("direction_"+side))
			var width: float = float(info.get("width",Generator.gallery_width_at(corridor,pos)))
			var variant := _choose_mouth(direction)
			if not variant.is_empty():
				compatible += 1
			doors.append({"room_id":int(corridor.get(side,-1)),"pos":pos,"dir":direction,"width":width,"model":variant.get("model",""),"mirror":variant.get("mirror",false),"rotation":variant.get("rotation",0.0)})
	# Build a boundary presentation from actual contours; skip wall pieces in
	# gallery apertures, rather than cutting a PNG independently of geometry.
	_build_prefab_rooms()
	_build_p06_cuts()
	for door in doors:
		door["hd_pos"] = _calculate_hd_door_position(door)
	for i in range(room_polygons.size()):
		if not _has_prefab(i):
			_add_walls(room_polygons[i],gallery_polygons)
	walls.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return float(a.y)<float(b.y))
	_build_modular_rocks()
	_build_grid()
	_build_ambient_objects()
	var root: Dictionary = world.caves[int(world.entry)]
	player = root.position
	var spawn := _nearest_open(player)
	if spawn.x >= 0:
		player = graph.get_point_position(spawn)
	status.text = "Llavor %d · %s · %d sales · %d galeries (%d corbes) · %d boques · %d boques originals · catàleg %d PNG\nGenerador %s · %d sales HD · %d peces en sales sense model HD · geometria intacta" % [seed_value,BIOME_NAMES[biome_index],world.caves.size(),world.corridors.size(),curved,doors.size(),compatible,mouth_textures.size(),str(world.get("version","?")),room_instances.size(),rock_instances.size()]

func _add_walls(poly: PackedVector2Array, overlaps: Array[PackedVector2Array]) -> void:
	for i in range(poly.size()):
		var a := poly[i]
		var b := poly[(i+1)%poly.size()]
		var steps := maxi(1,ceili(a.distance_to(b)/3.0))
		for j in range(steps):
			var start := a.lerp(b,float(j)/steps)
			var finish := a.lerp(b,float(j+1)/steps)
			var middle := (start+finish)*0.5
			var hidden := false
			for other in overlaps:
				if Geometry2D.is_point_in_polygon(middle,other):
					hidden = true
					break
			if not hidden:
				var normal := (finish-start).orthogonal().normalized()
				if Geometry2D.is_point_in_polygon(middle+normal*1.0,poly):
					normal = -normal
				# Keep the aperture clear even when the gallery polygon stops at the room edge.
				for door in doors:
					var rel: Vector2 = middle-Vector2(door.pos)
					var axis: Vector2 = Vector2(door.dir).normalized()
					if absf(rel.dot(axis)) < 5.0 and absf(rel.dot(axis.orthogonal())) < float(door.width)*0.48:
						hidden = true
						break
				if not hidden:
					walls.append({"a":_p(start),"b":_p(finish),"y":_p(middle).y,"normal":_p(normal),"world_a":start,"world_b":finish})

func _build_grid() -> void:
	grid_size = world.grid_size
	cell_size = float(world.cell_size)
	var mask: PackedByteArray = world.walkable_mask
	if mask.size() != grid_size.x*grid_size.y:
		return
	graph = AStarGrid2D.new()
	graph.region = Rect2i(Vector2i.ZERO,grid_size)
	graph.cell_size = Vector2.ONE*cell_size
	graph.offset = Vector2.ONE*cell_size*0.5
	graph.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	graph.update()
	var img := Image.create(grid_size.x,grid_size.y,false,Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	for y in range(grid_size.y):
		for x in range(grid_size.x):
			var walkable := mask[y*grid_size.x+x]!=0
			graph.set_point_solid(Vector2i(x,y),not walkable)
			if walkable:
				img.set_pixel(x,y,Color(0.1,0.95,0.55,0.28))
	mask_texture = ImageTexture.create_from_image(img)
	ready_grid = true

func _nearest_open(pos: Vector2) -> Vector2i:
	if not ready_grid:
		return Vector2i(-1,-1)
	var base := Vector2i(floori(pos.x/cell_size),floori(pos.y/cell_size))
	var best := Vector2i(-1,-1)
	var distance := INF
	for y in range(-4,5):
		for x in range(-4,5):
			var cell := base+Vector2i(x,y)
			if not graph.region.has_point(cell) or graph.is_point_solid(cell):
				continue
			var d := graph.get_point_position(cell).distance_squared_to(pos)
			if d<distance:
				distance = d
				best = cell
	return best

func _go(pos: Vector2) -> void:
	var a := _nearest_open(player)
	var b := _nearest_open(pos)
	if a.x < 0 or b.x < 0:
		return
	var route := graph.get_point_path(a,b)
	if route.is_empty():
		return
	points = route
	path_index = 0

func _frame() -> void:
	var view := get_viewport_rect().size
	var bounds := Rect2()
	var initialized := false
	for poly in room_polygons + gallery_polygons:
		for vertex in poly:
			var p := _p(vertex)
			if not initialized:
				bounds = Rect2(p,Vector2.ZERO)
				initialized = true
			else:
				bounds = bounds.expand(p)
	if not initialized:
		return
	for instance in room_instances:
		bounds = bounds.merge(instance.rect)
	bounds = bounds.grow(40.0)
	var reserved := minf(hud_height + 12.0,view.y*0.4)
	var z := maxf(0.01,minf(view.x/maxf(1.0,bounds.size.x),maxf(1.0,view.y-reserved)/maxf(1.0,bounds.size.y))*0.95)
	cam.zoom = Vector2.ONE*z
	cam.position = bounds.get_center()-Vector2(0,reserved/(2.0*z))
	cam.force_update_scroll()

func _process(delta: float) -> void:
	if path_index >= points.size():
		return
	var target := points[path_index]
	player = player.move_toward(target,85.0*delta)
	if player.distance_to(target)<0.01:
		path_index += 1
	queue_redraw()

func _floor(poly: PackedVector2Array, tint: Color) -> void:
	var projected := PackedVector2Array()
	var uv := PackedVector2Array()
	for v in poly:
		projected.append(_p(v))
		uv.append(v/72.0)
	if projected.size()<3 or Geometry2D.triangulate_polygon(projected).is_empty():
		return
	if floor_texture != null:
		draw_polygon(projected,PackedColorArray([tint]),uv,floor_texture)
	else:
		draw_colored_polygon(projected,Color(0.37,0.18,0.10))

func _draw() -> void:
	if world.is_empty():
		return
	for poly in gallery_polygons:
		_floor(poly,Color(0.87,0.79,0.73))
	if relief_enabled:
		_draw_mouth_floor_links()
	for i in range(room_polygons.size()):
		if not relief_enabled or not _has_prefab(i):
			_floor(room_polygons[i],Color.WHITE)
	if relief_enabled:
		for piece in rock_instances:
			if not bool(piece.front):
				_draw_rock_piece(piece)
		_draw_prefab_rooms()
	if show_objects:
		_draw_ambient_objects()
	if show_mask and mask_texture != null:
		draw_texture_rect(mask_texture,Rect2(Vector2.ZERO,_p(Vector2(grid_size)*cell_size)),false)
	if show_art:
		for door in doors:
			if Vector2(door.dir).y < 0.0 and not _p06_active(_door_room_index(door)):
				_draw_original_mouth(door)
	if show_sections:
		for corridor in world.corridors:
			var centerline := PackedVector2Array()
			for point in corridor.points:
				centerline.append(_p(point))
			draw_polyline(centerline,Color(0.9,0.7,0.3,0.65),1.3,true)
		for door in doors:
			var pos: Vector2 = door.pos
			var dir: Vector2 = door.dir
			var across := dir.orthogonal()*float(door.width)*0.5
			var color := Color.CYAN if not str(door.model).is_empty() else Color.ORANGE
			draw_line(_p(pos-across),_p(pos+across),color,2.2,true)
			draw_line(_p(pos),_p(pos+dir*15.0),color,1.8,true)
			draw_circle(_p(pos),2.0,color)
			var visual := _door_visual_position(door)
			if visual.distance_to(_p(pos)) > 0.5:
				draw_line(_p(pos),visual,Color.YELLOW,1.0,true)
				draw_circle(visual,2.0,Color.YELLOW)
	if explorer_texture != null:
		var h := 13.0
		var w := h*float(explorer_texture.get_width())/float(explorer_texture.get_height())
		draw_texture_rect(explorer_texture,Rect2(_p(player)-Vector2(w*0.5,h),Vector2(w,h)),false)
	else:
		draw_circle(_p(player),3.0,Color.WHITE)
	if relief_enabled:
		_draw_front_walls()
		for piece in rock_instances:
			if bool(piece.front):
				_draw_rock_piece(piece)
	if show_art:
		for door in doors:
			if Vector2(door.dir).y >= 0.0 and not _p06_active(_door_room_index(door)):
				_draw_original_mouth(door)
	if show_roof:
		_draw_test_roofs()
	if show_room_ids:
		_draw_room_ids()

# Choose discrete original HD rocks along the generated boundary. No extruded faces.
func _build_modular_rocks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 7919 + biome_index
	var occupied: Dictionary = {}
	for wall in walls:
		var a: Vector2 = wall.world_a
		var b: Vector2 = wall.world_b
		var pos := (a+b)*0.5
		var normal: Vector2 = wall.normal
		var front := normal.y >= 0.0
		var hidden := false
		for door in doors:
			var rel: Vector2 = pos-Vector2(door.pos)
			var axis: Vector2 = Vector2(door.dir).normalized()
			if absf(rel.dot(axis)) < 13.0 and absf(rel.dot(axis.orthogonal())) < float(door.width)*0.5+5.0:
				hidden = true
				break
		if hidden:
			continue
		var p := _p(pos)
		var cell := Vector2i(floori(p.x/9.0),floori(p.y/9.0))
		var near := false
		for dy in range(-1,2):
			for dx in range(-1,2):
				var other: Variant = occupied.get(cell+Vector2i(dx,dy))
				if other != null and p.distance_to(Vector2(other)) < 8.0:
					near = true
		if near:
			continue
		occupied[cell] = p
		var index := rng.randi_range(0,4) if front else rng.randi_range(5,7)
		var tex: Texture2D = modular_rocks[index]
		if tex == null:
			continue
		var width := rng.randf_range(11.0,15.0) if front else rng.randf_range(13.0,18.0)
		var height := width*float(tex.get_height())/float(tex.get_width())
		rock_instances.append({"pos":p,"size":Vector2(width,height),"texture":tex,"front":front,"flip":rng.randi_range(0,1)==1})
	rock_instances.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return Vector2(a.pos).y < Vector2(b.pos).y)

func _draw_rock_piece(piece: Dictionary) -> void:
	var pos: Vector2 = piece.pos
	var size: Vector2 = piece.size
	var tex: Texture2D = piece.texture
	var tint := Color.WHITE
	# HD rock pack currently belongs to Oxidades; do not pretend other art is ready.
	if biome_index != 0:
		return
	if bool(piece.flip):
		draw_set_transform(pos,0.0,Vector2(-1.0,1.0))
		draw_texture_rect(tex,Rect2(Vector2(-size.x*0.5,-size.y*0.82),size),false,tint)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect(tex,Rect2(pos-Vector2(size.x*0.5,size.y*0.82),size),false,tint)

func _door_room_index(door: Dictionary) -> int:
	var owner := int(door.get("room_id",-1))
	for i in range(world.caves.size()):
		if int(world.caves[i].get("id",i)) == owner:
			return i
	return -1

func _door_visual_position(door: Dictionary) -> Vector2:
	if _p06_active(_door_room_index(door)):
		return Vector2(door.get("p06_threshold",_p(door.pos)))
	if relief_enabled and biome_index == 0:
		return Vector2(door.get("hd_pos",_p(door.pos)))
	return _p(door.pos)

func _calculate_hd_door_position(door: Dictionary) -> Vector2:
	var original := _p(door.pos)
	if biome_index != 0:
		return original
	var owner := _door_room_index(door)
	for instance in room_instances:
		if int(instance.index) != owner:
			continue
		var center: Vector2 = instance.center
		var delta := original-center
		if delta.length() <= 0.1:
			return original
		var radius := _floor_radius(instance.model,delta.normalized())*float(instance.scale)
		if radius > 0.0:
			return center+delta.normalized()*(radius+_p(Vector2(door.dir).orthogonal()*float(door.width)).length()*0.10)
		break
	return original

# Visual floor apron only: do not modify navigation or generated geometry.
func _draw_mouth_floor_links() -> void:
	for door in doors:
		var start: Vector2 = door.pos
		var finish := _unproject(_door_visual_position(door))
		var delta := finish-start
		if delta.length() < 0.5:
			continue
		var across := delta.normalized().orthogonal()*float(door.width)*0.5
		var overlap := delta.normalized()*2.0
		_floor(PackedVector2Array([start-overlap-across,start-overlap+across,finish+overlap+across,finish+overlap-across]),Color(0.87,0.79,0.73))

func _draw_original_mouth(door: Dictionary) -> void:
	var model: String = door.model
	if model.is_empty():
		return
	var tex: Texture2D = mouth_textures.get(model)
	if tex == null:
		return
	var direction: Vector2 = door.dir
	var projected_width := _p(direction.orthogonal()*float(door.width)).length()
	var image_size := tex.get_size()
	# Same original art calibration as the production renderer where available.
	var threshold := image_size * Vector2(0.5,0.78)
	if model == "natural_open_08":
		threshold = Vector2(248,371)
	elif model == "natural_open_09":
		threshold = Vector2(205,350)
	var factor := maxf(projected_width*1.12,float(door.width)*1.15)/image_size.x
	var mirrored: bool = door.mirror
	var axis := Vector2(-factor if mirrored else factor,factor)
	var visual_pos := _door_visual_position(door)
	var tint := Color(0.94,0.82,0.74) if biome_index == 0 else Color.WHITE
	draw_set_transform(visual_pos,float(door.rotation),axis)
	draw_texture(tex,-threshold,tint)
	draw_set_transform(Vector2.ZERO)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var handled := true
		match event.keycode:
			KEY_ESCAPE:
				get_tree().call_deferred("change_scene_to_file","res://scenes/main.tscn")
			KEY_F8:
				if event.ctrl_pressed:
					get_tree().call_deferred("change_scene_to_file","res://scenes/main.tscn")
				else:
					handled = false
			KEY_G:
				var old: String = str(get_tree().get_meta("subterra_v32_return","res://scenes/main.tscn"))
				get_tree().call_deferred("change_scene_to_file",old)
			KEY_R:
				if not generating:
					seed_value += 1
					_request_generation()
			KEY_B:
				if not generating:
					biome_index = (biome_index+1)%BIOMES.size()
					_request_generation()
			KEY_D: show_sections = not show_sections
			KEY_N: show_mask = not show_mask
			KEY_K: p06_cut_enabled = not p06_cut_enabled
			KEY_M: show_art = not show_art
			KEY_P: relief_enabled = not relief_enabled
			KEY_I: show_room_ids = not show_room_ids
			KEY_C: show_roof = not show_roof
			KEY_O: show_objects = not show_objects
			KEY_T: biome_floor = not biome_floor
			KEY_H: _frame()
			KEY_F:
				if ready_grid:
					var root: Vector2 = world.caves[int(world.entry)].position
					var farthest := root
					for cave in world.caves:
						if root.distance_squared_to(cave.position)>root.distance_squared_to(farthest):
							farthest = cave.position
					_go(farthest)
			_: handled = false
		if handled:
			get_viewport().set_input_as_handled()
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_LEFT and ready_grid:
			_go(_unproject(get_global_mouse_position()))
		elif event.button_index==MOUSE_BUTTON_WHEEL_UP:
			cam.zoom = Vector2.ONE*clampf(cam.zoom.x*1.15,0.01,8.0)
		elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			cam.zoom = Vector2.ONE*clampf(cam.zoom.x/1.15,0.01,8.0)
	elif event is InputEventMouseMotion:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			cam.position -= event.relative/cam.zoom


func _load_room_catalog() -> void:
	room_catalog.clear()
	var folder := ROOM_ROOT + "v359/"
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(folder + "catalog.json"))
	if not raw is Array:
		return
	for item in raw:
		var entry: Dictionary = item
		var tex := _texture(folder + str(entry.id) + ".png")
		if tex != null:
			entry["texture"] = tex
			for part in ["rear","front","floor_mask","original_base"]:
				entry[part] = _texture(folder + str(entry.id) + "_" + part + ".png")
			entry["roof"] = null
			room_catalog.append(entry)

func _has_prefab(index: int) -> bool:
	for instance in room_instances:
		if int(instance.index) == index:
			return true
	return false

# Distance to the first exit from the actual floor mask, in native pixels.
func _floor_radius(model: Dictionary, direction: Vector2) -> float:
	var img: Image = model.get("placement_mask")
	if img == null:
		var tex: Texture2D = model.get("floor_mask")
		if tex == null:
			return 0.0
		img = tex.get_image()
		model["placement_mask"] = img
	var anchor := Vector2(float(model.anchor[0]),float(model.anchor[1]))
	var limit := Vector2(img.get_width(),img.get_height()).length()
	var distance := 0.0
	while distance < limit:
		var pt := anchor + direction * distance
		var x := int(floor(pt.x))
		var y := int(floor(pt.y))
		if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
			break
		if img.get_pixel(x,y).a < 0.5:
			break
		distance += 2.0
	return maxf(0.0,distance-1.0)

func _build_prefab_rooms() -> void:
	if biome_index != 0 or room_catalog.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 104729
	var uses: Dictionary = {}
	var last := ""
	# Use the actual corridor endpoint owner, not a neighbouring room.
	var room_doors: Dictionary = {}
	for door in doors:
		var owner := _door_room_index(door)
		if owner >= 0:
			if not room_doors.has(owner):
				room_doors[owner] = []
			room_doors[owner].append(_p(door.pos))
	for i in range(room_polygons.size()):
		var poly := room_polygons[i]
		if poly.size() < 3:
			continue
		var bounds := Rect2(_p(poly[0]),Vector2.ZERO)
		for v in poly:
			bounds = bounds.expand(_p(v))
		if bounds.size.x <= 0.0 or bounds.size.y <= 0.0:
			continue
		var center := _p(world.caves[i].position)
		var best_score := INF
		var best: Dictionary = {}
		var best_scale := 1.0
		var best_error := 0.0
		var targets: Array = room_doors.get(i,[])
		for model in room_catalog:
			var floor_size := Vector2(float(model.floor_size[0]),float(model.floor_size[1]))
			# Contain the floor footprint in the geometric bounding box, never stretch.
			var cap := minf(bounds.size.x/floor_size.x,bounds.size.y/floor_size.y)
			var samples: Array[Vector2] = []
			var numerator := 0.0
			var denominator := 0.0
			for point in targets:
				var delta: Vector2 = point-center
				if delta.length() < 1.0:
					continue
				var radius := _floor_radius(model,delta.normalized())
				if radius < 2.0:
					continue
				samples.append(Vector2(radius,delta.length()))
				numerator += radius*delta.length()
				denominator += radius*radius
			var factor := cap
			if denominator > 0.0:
				factor = clampf(numerator/denominator,cap*0.95,cap)
			var error := 0.0
			for sample in samples:
				error += absf(sample.x*factor-sample.y)
			if not samples.is_empty():
				error /= float(samples.size())
			var normalizer := maxf(1.0,bounds.size.length()*0.5)
			var shape_error := ((floor_size*factor-bounds.size)/bounds.size).length()
			var repeat_cost := float(uses.get(str(model.id),0))*0.06
			if str(model.id) == last:
				repeat_cost += 0.08
			var fill_ratio := minf(floor_size.x*factor/bounds.size.x,floor_size.y*factor/bounds.size.y)
			var score := error/normalizer*4.0 + shape_error*0.35 + maxf(0.0,0.90-fill_ratio)*2.0 + repeat_cost + rng.randf_range(0.0,0.015)
			if score < best_score:
				best_score = score
				best = model
				best_scale = factor
				best_error = error
		if best.is_empty():
			continue
		last = str(best.id)
		uses[last] = int(uses.get(last,0))+1
		var anchor := Vector2(float(best.anchor[0]),float(best.anchor[1]))
		var rect := Rect2(center-anchor*best_scale,Vector2(float(best.size[0]),float(best.size[1]))*best_scale)
		room_instances.append({"index":i,"model":best,"rect":rect,"center":center,"scale":best_scale,"fit_error":best_error})

func _draw_prefab_rooms() -> void:
	for instance in room_instances:
		var tex: Texture2D = instance.model.texture
		if _p06_active(int(instance.index)):
			draw_texture_rect(instance["cut_base"],instance.rect,false)
			continue
		if biome_floor and instance.model.get("rear") != null:
			var floor_mask: Texture2D = instance.model.get("floor_mask")
			if floor_mask != null and floor_texture != null:
				var mat: Texture2D = instance.model.get("ambient_floor")
				if mat == null:
					mat = _masked_floor(floor_mask)
					instance.model["ambient_floor"] = mat
				if mat != null:
					draw_texture_rect(mat,instance.rect,false)
			draw_texture_rect(instance.model.rear,instance.rect,false)
		else:
			var original: Texture2D = instance.model.get("original_base")
			draw_texture_rect(original if original != null else tex,instance.rect,false)

func _draw_room_ids() -> void:
	var font := ThemeDB.fallback_font
	var zoom := maxf(cam.zoom.x,0.01)
	for instance in room_instances:
		var caption := "%s · Sala %d" % [str(instance.model.id),int(instance.index)+1]
		if show_sections:
			caption += " · error boca %.1f px" % float(instance.get("fit_error",0.0))
		var pos: Vector2 = instance.rect.position + Vector2(instance.rect.size.x*0.5,-5.0/zoom)
		var width := font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
		draw_set_transform(pos,0.0,Vector2.ONE/zoom)
		draw_rect(Rect2(Vector2(-width*0.5-4,-17),Vector2(width+8,22)),Color(0.02,0.04,0.05,0.88))
		draw_string(font,Vector2(-width*0.5,0),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color.WHITE)
		draw_set_transform(Vector2.ZERO)

# Rear cover sprite uses exactly the same origin and uniform scale as its room.
func _draw_test_roofs() -> void:
	if not relief_enabled:
		return
	for instance in room_instances:
		var roof: Texture2D = instance.model.get("roof")
		if roof != null:
			draw_texture_rect(roof, instance.rect, false)


func _masked_floor(mask: Texture2D) -> Texture2D:
	var image := mask.get_image()
	var tile := floor_texture.get_image()
	if image == null or tile == null or tile.is_empty():
		return null
	if tile.is_compressed():
		if tile.decompress() != OK:
			return null
	image.convert(Image.FORMAT_RGBA8)
	tile.resize(192,192,Image.INTERPOLATE_LANCZOS)
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var a := image.get_pixel(x,y).a
			if a > 0.0:
				var c := tile.get_pixel(x % 192,y % 192)
				c.a = a
				image.set_pixel(x,y,c)
	return ImageTexture.create_from_image(image)

func _build_ambient_objects() -> void:
	ambient_objects.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 8191 + biome_index
	var folder: String = MATERIAL_DIRS[biome_index]
	var pool: Array[Texture2D] = []
	for id in range(1,21):
		var path := "res://assets/biomes/%s/objects/%03d.png" % [folder,id]
		if ResourceLoader.exists(path):
			var tex := load(path) as Texture2D
			if tex != null:
				pool.append(tex)
	if pool.is_empty():
		return
	for i in range(room_polygons.size()):
		var poly := room_polygons[i]
		if poly.size() < 3:
			continue
		var bounds := Rect2(poly[0],Vector2.ZERO)
		for v in poly:
			bounds = bounds.expand(v)
		var accepted: Array[Vector2] = []
		var wanted := rng.randi_range(2,5)
		for attempt in range(90):
			if accepted.size() >= wanted:
				break
			var pos := bounds.position + bounds.size * Vector2(rng.randf(),rng.randf())
			if not Geometry2D.is_point_in_polygon(pos,poly):
				continue
			var valid := true
			for k in range(poly.size()):
				if pos.distance_to(Geometry2D.get_closest_point_to_segment(pos,poly[k],poly[(k+1)%poly.size()])) < 12.0:
					valid = false
			for door in doors:
				if pos.distance_to(Vector2(door.pos)) < 22.0:
					valid = false
			for other in accepted:
				if pos.distance_to(other) < 22.0:
					valid = false
			if not valid or not _on_visual_floor(i,pos):
				continue
			accepted.append(pos)
			var tex: Texture2D = pool[rng.randi_range(0,pool.size()-1)]
			var width := rng.randf_range(12.0,22.0)
			var size := Vector2(width,width*float(tex.get_height())/float(tex.get_width()))
			ambient_objects.append({"room":i,"pos":pos,"texture":tex,"rect":Rect2(_p(pos)-Vector2(size.x*0.5,size.y),size)})
	ambient_objects.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return Vector2(a.pos).y < Vector2(b.pos).y)

func _draw_ambient_objects() -> void:
	for object in ambient_objects:
		draw_texture_rect(object.texture,object.rect,false)

func _front_overlaps(instance: Dictionary, target: Rect2) -> bool:
	var rect: Rect2 = instance.rect
	var tex: Texture2D = instance.model.get("front")
	if tex == null or not rect.intersects(target):
		return false
	var img: Image = instance.model.get("front_image")
	if img == null:
		img = tex.get_image()
		instance.model["front_image"] = img
	var intersection := rect.intersection(target)
	for y in range(5):
		for x in range(5):
			var p := intersection.position + intersection.size * Vector2((x+0.5)/5.0,(y+0.5)/5.0)
			var uv := (p-rect.position)/rect.size
			var px := clampi(int(uv.x*img.get_width()),0,img.get_width()-1)
			var py := clampi(int(uv.y*img.get_height()),0,img.get_height()-1)
			if img.get_pixel(px,py).a > 0.3:
				return true
	return false

func _draw_front_walls() -> void:
	for instance in room_instances:
		var tex: Texture2D = instance.model.get("front")
		if _p06_active(int(instance.index)):
			tex = instance["cut_front"]
		if tex == null:
			continue
		var faded := _front_overlaps(instance,Rect2(_p(player)-Vector2(5,13),Vector2(10,13)))
		if not faded and show_objects:
			for object in ambient_objects:
				if int(object.room) == int(instance.index) and _front_overlaps(instance,object.rect):
					faded = true
					break
		draw_texture_rect(tex,instance.rect,false,Color(1,1,1,0.28 if faded else 1.0))

func _on_visual_floor(index: int, pos: Vector2) -> bool:
	for instance in room_instances:
		if int(instance.index) != index:
			continue
		var rect: Rect2 = instance.rect
		var point := _p(pos)
		if not rect.has_point(point):
			return false
		var tex: Texture2D = instance.model.get("floor_mask")
		if tex == null:
			return true
		var img: Image = instance.model.get("placement_mask")
		if img == null:
			img = tex.get_image()
			instance.model["placement_mask"] = img
		var uv := (point-rect.position)/rect.size
		# Require a clear footprint around the object base, not just one pixel.
		for offset in [Vector2.ZERO,Vector2(12,0),Vector2(-12,0),Vector2(0,8),Vector2(0,-8),Vector2(8,6),Vector2(-8,6),Vector2(8,-6),Vector2(-8,-6)]:
			var sample: Vector2 = uv+Vector2(offset)/rect.size
			if sample.x < 0.0 or sample.y < 0.0 or sample.x >= 1.0 or sample.y >= 1.0:
				return false
			if img.get_pixel(int(sample.x*img.get_width()),int(sample.y*img.get_height())).a <= 0.8:
				return false
		return true
	return true

# P06 only. The generated doorway remains authoritative; the artwork is
# perforated locally at its intersection with the visual floor boundary.
func _p06_active(index: int) -> bool:
	if not p06_cut_enabled or not relief_enabled or not show_art:
		return false
	for instance in room_instances:
		if int(instance.index) == index:
			return instance.has("cut_base") and instance.has("cut_front")
	return false

func _p06_alpha_at(img: Image, p: Vector2) -> float:
	var x := int(floor(p.x))
	var y := int(floor(p.y))
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return 0.0
	return img.get_pixel(x,y).a

func _p06_threshold(floor_img: Image, origin: Vector2, axis: Vector2, limit: float) -> Vector2:
	# Find the nearest interior sample along the actual corridor axis.
	var p := origin
	var travelled := 0.0
	while _p06_alpha_at(floor_img,p) < 0.5 and travelled < limit:
		p -= axis*2.0
		travelled += 2.0
	if _p06_alpha_at(floor_img,p) < 0.5:
		return origin
	# Walk outward to the first exit, not to the sprite's outer silhouette.
	travelled = 0.0
	while _p06_alpha_at(floor_img,p+axis*2.0) >= 0.5 and travelled < limit:
		p += axis*2.0
		travelled += 2.0
	return p+axis

func _p06_erase(img: Image, x: int, y: int, amount: float) -> void:
	if amount <= 0.0:
		return
	var pixel := img.get_pixel(x,y)
	pixel.a *= 1.0-clampf(amount,0.0,1.0)
	img.set_pixel(x,y,pixel)

func _build_p06_cuts() -> void:
	for instance in room_instances:
		if str(instance.model.id) != "P06":
			continue
		var base_tex: Texture2D = instance.model.get("original_base")
		var front_tex: Texture2D = instance.model.get("front")
		var floor_tex: Texture2D = instance.model.get("floor_mask")
		if base_tex == null or front_tex == null or floor_tex == null:
			continue
		var base: Image = base_tex.get_image()
		var front: Image = front_tex.get_image()
		var floor_img: Image = floor_tex.get_image()
		if base.get_size() != front.get_size() or base.get_size() != floor_img.get_size():
			continue
		base.convert(Image.FORMAT_RGBA8)
		front.convert(Image.FORMAT_RGBA8)
		var rect: Rect2 = instance.rect
		var factor: float = instance.scale
		if factor <= 0.0:
			continue
		var limit := Vector2(base.get_size()).length()
		for door in doors:
			if _door_room_index(door) != int(instance.index):
				continue
			var direction: Vector2 = Vector2(door.dir).normalized()
			var axis := _p(direction).normalized()
			if axis.length_squared() < 0.5:
				continue
			var across := _p(direction.orthogonal()*float(door.width)*0.5)/factor
			var half := across.length()
			if half < 1.0:
				continue
			var origin := (_p(Vector2(door.pos))-rect.position)/factor
			var threshold := _p06_threshold(floor_img,origin,axis,limit)
			door["p06_threshold"] = rect.position+threshold*factor
			# Rear and side apertures: a bounded arch, never a strip to the
			# image edge. Vertical height is visual only, not a navigation rule.
			# A near edge-on opening still has a small visible horizontal span.
			var half_x := maxf(absf(across.x),half*0.42)
			var slope := clampf(across.y/across.x,-1.0,1.0) if absf(across.x)>1.0 else 0.0
			var height := minf(half*1.65,180.0)
			# Leave an opaque roof margin at the centre of the aperture.
			var roof_depth := 0.0
			while roof_depth < height+12.0 and _p06_alpha_at(base,threshold-Vector2(0,roof_depth)) > 0.5:
				roof_depth += 2.0
			height = minf(height,maxf(0.0,roof_depth-10.0))
			var is_front := direction.y > 0.22
			if not is_front and height >= 3.0:
				var vertical_extent := height+half_x*absf(slope)+4.0
				var lo := threshold-Vector2(half_x+2.0,vertical_extent)
				var hi := threshold+Vector2(half_x+2.0,half_x*absf(slope)+4.0)
				for y in range(clampi(int(floor(lo.y)),0,base.get_height()),clampi(int(ceil(hi.y))+1,0,base.get_height())):
					for x in range(clampi(int(floor(lo.x)),0,base.get_width()),clampi(int(ceil(hi.x))+1,0,base.get_width())):
						var rel := Vector2(x+0.5,y+0.5)-threshold
						var u := rel.x/half_x
						if absf(u) >= 1.0:
							continue
						var lift := rel.x*slope-rel.y
						var arch_top := height*sqrt(maxf(0.0,1.0-u*u))
						var cut := clampf(minf(arch_top-lift,lift+2.0)+0.5,0.0,1.0)
						_p06_erase(base,x,y,cut)
						_p06_erase(front,x,y,cut)
			# Foreground/reverse opening: remove the opaque wall across the
			# actual projected corridor footprint, from the threshold outward.
			# This is a local open cutaway, not a front-facing arch pasted on top.
			if is_front:
				var normal := axis.orthogonal()
				var span := absf(across.dot(normal))
				var reach := minf(limit,half*3.0+120.0)
				var a := threshold-axis*2.0
				var b := threshold+axis*reach
				var pad := Vector2(absf(normal.x),absf(normal.y))*(span+2.0)
				var lo := Vector2(minf(a.x,b.x),minf(a.y,b.y))-pad
				var hi := Vector2(maxf(a.x,b.x),maxf(a.y,b.y))+pad
				for y in range(clampi(int(floor(lo.y)),0,base.get_height()),clampi(int(ceil(hi.y))+1,0,base.get_height())):
					for x in range(clampi(int(floor(lo.x)),0,base.get_width()),clampi(int(ceil(hi.x))+1,0,base.get_width())):
						var rel := Vector2(x+0.5,y+0.5)-threshold
						if rel.dot(axis)<-2.0 or rel.dot(axis)>reach:
							continue
						var cut := clampf(span+0.5-absf(rel.dot(normal)),0.0,1.0)
						_p06_erase(front,x,y,cut)
						_p06_erase(base,x,y,cut*(1.0-floor_img.get_pixel(x,y).a))
		instance["cut_base"] = ImageTexture.create_from_image(base)
		instance["cut_front"] = ImageTexture.create_from_image(front)
