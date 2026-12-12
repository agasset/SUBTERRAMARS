extends Node2D
const ROOT := "res://assets/biomes/oxidized/rooms/prototype_01/"
const ANCHOR := Vector2(824.5, 477.0)
const JAMB_A := Vector2(922.0, 884.0)
const JAMB_B := Vector2(1020.0, 852.0)
const MOUTH := (JAMB_A + JAMB_B) * 0.5 - ANCHOR
const SCALE_ART := 1.15
# Ground projection: screen Y is compressed relative to ground Y.
# Provisional calibration; never infer ground normals from screen normals alone.
const GROUND_Y_RATIO: float = 0.60
const ROOM_HEADING_DEG: float = 0.0
const MODULE_HEADING_DEG: float = 51.597
const ART_START := Vector2(89.900, 37.660)
const ART_END := Vector2(349.250, 364.840)
const MAX_ART_ANGLE_ERROR: float = 6.0
var mouth_open: bool = true
var left_open: bool = true
var layout_seed: int = 0
var route_extra: int = 0
var left_extra: int = 240
var debug_sections: bool = true
var drawing_left: bool = false
var vertical_textures: Array[Texture2D] = []
var left_branch: Node2D
var left_terminal: Sprite2D
var left_direct: bool = true
var right_direct: bool = false
var mouth_overlays: Array[Sprite2D] = []
var extra_nodes: Array[Node2D] = []
var extra_rooms: Array[Sprite2D] = []
var extra_routes: Array[PackedVector2Array] = []
var occupied_rooms: Array[Rect2] = []
var rejected_rooms: int = 0
var extra_direct_count: int = 0
var extra_curved_count: int = 0
var terminal_texture: Texture2D
var open_terminal_texture: Texture2D
var left_cap: Sprite2D
var left_route := PackedVector2Array()
var right_route := PackedVector2Array()
const LEFT_MOUTH := Vector2(205, 796) - ANCHOR

var mouth_front: Sprite2D
var mouth_closed_front: Sprite2D
var extension: Node2D
var bend_sprite: Sprite2D
var vertical_sprite: Sprite2D
var room_b_sprite: Sprite2D
# Sections measured on the visible floor in native PNG pixel coordinates.
const DIAG_OUT_A := Vector2(320,380)
const DIAG_OUT_B := Vector2(389,350)
const BEND_IN_A := Vector2(260,120)
const BEND_IN_B := Vector2(342,84)
const BEND_OUT_A := Vector2(1000,790)
const BEND_OUT_B := Vector2(1130,790)
const VERT_IN_A := Vector2(1000,0)
const VERT_IN_B := Vector2(1130,0)
const VERT_OUT_A := Vector2(1000,310)
const VERT_OUT_B := Vector2(1130,274)
const ROOM_B_IN_A := Vector2(198,72)
const ROOM_B_IN_B := Vector2(245,59)
var corridor: Node2D
var direction: Vector2
var seam_a: Vector2
var seam_b: Vector2
var preview_rotation: bool = true
var camera: Camera2D
var markers: Node2D
var cover: Sprite2D
var explorer: Sprite2D
var walk_grid: AStarGrid2D
var walk_areas: Array[PackedVector2Array] = []
var move_path := PackedVector2Array()
var move_index: int = 0
var pose_textures: Array[Texture2D] = []
var facing: int = 0
var anim_clock: float = 0.0
var nav_debug: Node2D
const CELL: float = 3.0
const CLEARANCE: float = 12.0
const SPEED: float = 125.0
var route := PackedVector2Array()
var travel: float = 0.0
var walking: bool = false
var status: Label
const CONTROLS := "Ctrl + F8: test · Esc: sortir\nClic esquerre: moure · Botó central/dret: càmera · Roda: zoom\nB: boca dreta · L: boca esquerra · R: nova configuració\nT: recorregut automàtic · F: sala més llunyana · N: zona transitable · D: seccions\nA: mode angular · C: coberta · G: geometria real V35"

func _sprite(path: String, parent: Node2D, pos: Vector2, centered: bool, depth: int) -> Sprite2D:
	var image := Image.new()
	if image.load(ROOT + path) != OK:
		push_error("Imatge absent: " + path)
		return null
	var sprite := Sprite2D.new()
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.centered = centered
	sprite.position = pos
	sprite.z_index = depth
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	parent.add_child(sprite)
	return sprite

func _line(a: Vector2, b: Vector2, color: Color) -> void:
	var l := Line2D.new()
	l.width = 3.0
	l.default_color = color
	l.points = PackedVector2Array([a,b])
	markers.add_child(l)
	if not drawing_left:
		l.visible = corridor.visible
		if left_open and not left_direct:
			var reflected := Line2D.new()
			reflected.width = l.width
			reflected.default_color = color
			reflected.points = PackedVector2Array([_left_point(a), _left_point(b)])
			markers.add_child(reflected)

func _project_ground(v: Vector2) -> Vector2:
	return Vector2(v.x, v.y * GROUND_Y_RATIO)

func _unproject_ground(v: Vector2) -> Vector2:
	return Vector2(v.x, v.y / GROUND_Y_RATIO)

func _mouth_direction() -> Vector2:
	var tangent: Vector2 = _unproject_ground(JAMB_B - JAMB_A).normalized()
	var outward: Vector2 = Vector2(-tangent.y, tangent.x)
	return _project_ground(outward.rotated(deg_to_rad(ROOM_HEADING_DEG))).normalized()

func _left_point(p: Vector2) -> Vector2:
	var q: Vector2 = p
	if is_instance_valid(vertical_sprite):
		var top: float = vertical_sprite.to_global(Vector2(1065,0)).y
		var bottom: float = vertical_sprite.to_global(Vector2(1065,292+route_extra)).y
		var fraction: float = clampf((p.y-top)/maxf(bottom-top,1.0),0.0,1.0)
		q.y += fraction * float(left_extra-route_extra) * vertical_sprite.scale.y
	return Vector2(-q.x,q.y) + LEFT_MOUTH - Vector2(-MOUTH.x,MOUTH.y)

func _build_left_branch() -> void:
	if is_instance_valid(left_branch):
		remove_child(left_branch)
		left_branch.queue_free()
	left_branch = Node2D.new()
	add_child(left_branch)
	var old_texture: Texture2D = vertical_sprite.texture
	var old_position: Vector2 = room_b_sprite.position
	var old_scale: Vector2 = room_b_sprite.scale
	vertical_sprite.texture = vertical_textures[int(left_extra / 120.0)]
	_fit_section(room_b_sprite, ROOM_B_IN_A, ROOM_B_IN_B, vertical_sprite.to_global(VERT_OUT_A + Vector2(0,left_extra)), vertical_sprite.to_global(VERT_OUT_B + Vector2(0,left_extra)))
	for source in [corridor, extension]:
		var copy: Node2D = source.duplicate() as Node2D
		left_branch.add_child(copy)
		copy.visible = true
	vertical_sprite.texture = old_texture
	room_b_sprite.position = old_position
	room_b_sprite.scale = old_scale
	left_branch.scale = Vector2(-1,1)
	left_branch.position = LEFT_MOUTH - Vector2(-MOUTH.x,MOUTH.y)
	if left_direct:
		var copied_extension: Node2D = left_branch.get_child(1) as Node2D
		var copied_bend: Sprite2D = copied_extension.get_child(0) as Sprite2D
		var copied_vertical: Sprite2D = copied_extension.get_child(1) as Sprite2D
		left_terminal = copied_extension.get_child(2) as Sprite2D
		copied_bend.visible = false
		copied_vertical.visible = false
		# Place terminal in unreflected branch-local coordinates; parent mirrors afterwards.
		var a: Vector2 = corridor.to_global(DIAG_OUT_A - ART_START)
		var b: Vector2 = corridor.to_global(DIAG_OUT_B - ART_START)
		_fit_section(left_terminal, ROOM_B_IN_A, ROOM_B_IN_B, a, b)
	else:
		left_terminal = (left_branch.get_child(1) as Node2D).get_child(2) as Sprite2D
	if left_cap == null:
		left_cap = _sprite("v24/left_cap.png", self, Vector2.ZERO, true, 3)

func _refresh_alignment() -> void:
	for overlay in mouth_overlays:
		if is_instance_valid(overlay):
			overlay.get_parent().remove_child(overlay)
			overlay.queue_free()
	mouth_overlays.clear()
	for i in range(extra_nodes.size()-1,-1,-1):
		var node: Node2D = extra_nodes[i]
		if is_instance_valid(node):
			node.get_parent().remove_child(node)
			node.queue_free()
	extra_nodes.clear()
	extra_rooms.clear()
	extra_routes.clear()
	if terminal_texture != null:
		room_b_sprite.texture = terminal_texture
	bend_sprite.visible = true
	vertical_sprite.visible = true
	vertical_sprite.texture = vertical_textures[int(route_extra / 120.0)]
	_fit_section(room_b_sprite, ROOM_B_IN_A, ROOM_B_IN_B, vertical_sprite.to_global(VERT_OUT_A + Vector2(0,route_extra)), vertical_sprite.to_global(VERT_OUT_B + Vector2(0,route_extra)))
	_build_left_branch()
	var screen_angle: float = fposmod(rad_to_deg(direction.angle()), 360.0)
	var ground_angle: float = fposmod(rad_to_deg(_unproject_ground(direction).angle()), 360.0)
	var correction: float = wrapf(screen_angle - MODULE_HEADING_DEG, -180.0, 180.0)
	corridor.rotation = 0.0
	corridor.visible = mouth_open and (absf(correction) <= MAX_ART_ANGLE_ERROR or preview_rotation)
	if mouth_front != null and mouth_closed_front != null:
		mouth_front.visible = mouth_open
		mouth_closed_front.visible = not mouth_open
	if extension != null:
		extension.visible = corridor.visible
	for child in markers.get_children():
		markers.remove_child(child)
		child.queue_free()
	_line(JAMB_A - ANCHOR, JAMB_B - ANCHOR, Color.YELLOW)
	_line(MOUTH, MOUTH + direction * 100.0, Color.CYAN)
	# Debug sections use the actual artwork coordinates, not arbitrary perpendiculars.
	seam_a = corridor.to_global(Vector2(193,218) - ART_START)
	seam_b = corridor.to_global(Vector2(250,174) - ART_START)
	_line(seam_a, seam_b, Color.CYAN)
	var middle: Vector2 = (seam_a + seam_b) * 0.5
	var end_a: Vector2 = corridor.to_global(DIAG_OUT_A - ART_START)
	var end_b: Vector2 = corridor.to_global(DIAG_OUT_B - ART_START)
	_line(end_a, end_b, Color.YELLOW)
	route = PackedVector2Array([Vector2(20,100),MOUTH-direction*100.0,MOUTH,middle,(end_a+end_b)*0.5])
	if extension != null:
		_draw_section(bend_sprite, BEND_IN_A, BEND_IN_B, Color.CYAN)
		_draw_section(bend_sprite, BEND_OUT_A, BEND_OUT_B, Color.YELLOW)
		_draw_section(vertical_sprite, VERT_IN_A, VERT_IN_B, Color.CYAN)
		_draw_section(vertical_sprite, VERT_OUT_A + Vector2(0,route_extra), VERT_OUT_B + Vector2(0,route_extra), Color.YELLOW)
		_draw_section(room_b_sprite, ROOM_B_IN_A, ROOM_B_IN_B, Color.CYAN)
		for pt in [Vector2(350,150), Vector2(430,240), Vector2(510,330), Vector2(610,400), Vector2(740,410), Vector2(850,420), Vector2(960,470), Vector2(1045,560), Vector2(1065,680), Vector2(1065,790)]:
			route.append(bend_sprite.to_global(pt))
		route.append(vertical_sprite.to_global(Vector2(1065,150)))
		route.append(vertical_sprite.to_global((VERT_OUT_A+VERT_OUT_B)*0.5 + Vector2(0,route_extra)))
		route.append(room_b_sprite.to_global(Vector2(222,92)))
		route.append(room_b_sprite.to_global(Vector2(215,150)))
	right_route = route.duplicate()
	left_route.clear()
	left_route.append(route[0])
	if left_direct:
		for i in range(1,5):
			left_route.append(Vector2(-route[i].x,route[i].y) + LEFT_MOUTH - Vector2(-MOUTH.x,MOUTH.y))
		left_route.append(left_terminal.to_global(Vector2(222,92)))
		left_route.append(left_terminal.to_global(Vector2(215,150)))
	else:
		for i in range(1,route.size()):
			left_route.append(_left_point(route[i]))
	if left_branch != null:
		left_branch.visible = left_open
		if left_cap != null:
			left_cap.visible = not left_open
		if left_open:
			drawing_left = true
			if left_direct:
				_draw_section(left_terminal, ROOM_B_IN_A, ROOM_B_IN_B, Color.CYAN)
				_line(left_route[4], left_route[4] + (left_route[3]-left_route[4]).normalized()*25.0, Color.YELLOW)
			_line(LEFT_MOUTH, LEFT_MOUTH + Vector2(-direction.x,direction.y)*100.0,Color.CYAN)
			drawing_left = false
	if right_direct:
		bend_sprite.visible = false
		vertical_sprite.visible = false
		_fit_section(room_b_sprite, ROOM_B_IN_A, ROOM_B_IN_B, end_a, end_b)
		right_route.resize(5)
		right_route.append(room_b_sprite.to_global(Vector2(222,92)))
		right_route.append(room_b_sprite.to_global(Vector2(215,150)))
	# Rebuild diagnostic sections from active routes, including direct terminals.
	for child in markers.get_children():
		markers.remove_child(child)
		child.queue_free()
	drawing_left = true
	if corridor.visible:
		_line(JAMB_A - ANCHOR, JAMB_B - ANCHOR, Color.YELLOW)
		_line(seam_a, seam_b, Color.CYAN)
		_line(end_a, end_b, Color.YELLOW)
		if not right_direct:
			_draw_section(bend_sprite, BEND_IN_A, BEND_IN_B, Color.CYAN)
			_draw_section(bend_sprite, BEND_OUT_A, BEND_OUT_B, Color.YELLOW)
			_draw_section(vertical_sprite, VERT_IN_A, VERT_IN_B, Color.CYAN)
		_draw_section(room_b_sprite, ROOM_B_IN_A, ROOM_B_IN_B, Color.CYAN)
	if left_open:
		_line(LEFT_MOUTH, LEFT_MOUTH + Vector2(-direction.x,direction.y)*100.0, Color.CYAN)
		_draw_section(left_terminal, ROOM_B_IN_A, ROOM_B_IN_B, Color.CYAN)
	drawing_left = false
	_expand_network()
	if corridor.visible:
		_add_rear_mouth(room_b_sprite)
	if left_open:
		_add_rear_mouth(left_terminal)
	for terminal in extra_rooms:
		_add_rear_mouth(terminal)
	walking = false
	move_path.clear()
	if explorer != null:
		explorer.position = route[0]
	status.text = "V31 | Angle terra %.1f° | Angle pantalla %.1f° | Modul %.1f° | Diferencia %.1f°" % [ground_angle, screen_angle, MODULE_HEADING_DEG, correction]
	if not mouth_open:
		status.text += "\nBOCA TANCADA: connexio i navegacio desactivades."
		markers.visible = debug_sections
	elif preview_rotation:
		status.text += "\nPROVA HD: seccions estimades; groc sortida / cian entrada. Mesures en pixels de mon."
	elif not corridor.visible:
		status.text += "\nESTRICTE: falta un modul HD compatible amb aquest angle."
	if right_direct and corridor.visible:
		status.text += "\n" + _joint_report("Diagonal-sala dreta", end_a, end_b, room_b_sprite.to_global(ROOM_B_IN_A), room_b_sprite.to_global(ROOM_B_IN_B))
	elif extension != null and corridor.visible:
		status.text += "\n" + _joint_report("Diagonal-corba", end_a, end_b, bend_sprite.to_global(BEND_IN_A), bend_sprite.to_global(BEND_IN_B))
		status.text += "\n" + _joint_report("Corba-vertical", bend_sprite.to_global(BEND_OUT_A), bend_sprite.to_global(BEND_OUT_B), vertical_sprite.to_global(VERT_IN_A), vertical_sprite.to_global(VERT_IN_B))
		status.text += "\n" + _joint_report("Vertical-sala B", vertical_sprite.to_global(VERT_OUT_A + Vector2(0,route_extra)), vertical_sprite.to_global(VERT_OUT_B + Vector2(0,route_extra)), room_b_sprite.to_global(ROOM_B_IN_A), room_b_sprite.to_global(ROOM_B_IN_B))

	status.text += "\nDreta: " + ("diagonal directa" if right_direct else "corba + vertical")
	status.text += "\nEsquerra: " + ("diagonal directa" if left_direct else "corba + vertical")
	status.text += "\nSales actives: %d | Solapaments rebutjats: %d" % [1 + int(corridor.visible) + int(left_open) + extra_rooms.size(), rejected_rooms]
	status.text += "\nTrams addicionals: %d directes / %d corba + vertical" % [extra_direct_count, extra_curved_count]
	status.text += "\nLlavor %d | Dreta: %s | Esquerra: %s | Extensions D/E: %d / %d px" % [layout_seed, "oberta" if mouth_open else "tancada", "oberta" if left_open else "tancada", route_extra, left_extra]

func _room_bounds(sprite: Sprite2D) -> Rect2:
	var bounds := Rect2(sprite.to_global(Vector2(15,15)), Vector2.ZERO)
	for pt in [Vector2(418,15), Vector2(418,278), Vector2(15,278)]:
		bounds = bounds.expand(sprite.to_global(pt))
	return bounds

func _expand_network() -> void:
	if open_terminal_texture == null:
		return
	occupied_rooms.clear()
	occupied_rooms.append(Rect2(Vector2(220,245)-ANCHOR,Vector2(1000,620)))
	if corridor.visible:
		occupied_rooms.append(_room_bounds(room_b_sprite))
	if left_open:
		occupied_rooms.append(_room_bounds(left_terminal))
	rejected_rooms = 0
	extra_direct_count = 0
	extra_curved_count = 0
	var rng := RandomNumberGenerator.new()
	rng.seed = layout_seed + 301
	var right_count: int = rng.randi_range(1,3)
	var left_count: int = rng.randi_range(1,2)
	if corridor.visible:
		var parent_room: Sprite2D = room_b_sprite
		for i in range(right_count):
			var next_room: Sprite2D = _extend_room(parent_room, rng)
			if next_room == null:
				break
			parent_room = next_room
	if left_open:
		var parent_room: Sprite2D = left_terminal
		for i in range(left_count):
			var next_room: Sprite2D = _extend_room(parent_room, rng)
			if next_room == null:
				break
			parent_room = next_room

func _extend_room(parent_room: Sprite2D, rng: RandomNumberGenerator) -> Sprite2D:
	var mode: int = rng.randi_range(0,3)
	for attempt in range(4):
		var next_room: Sprite2D = _try_extend_room(parent_room, (mode + attempt) % 4)
		if next_room != null:
			return next_room
	return null

func _try_extend_room(parent_room: Sprite2D, mode: int) -> Sprite2D:
	var group := Node2D.new()
	parent_room.add_child(group)
	var gallery := Node2D.new()
	group.add_child(gallery)
	var mouth := Vector2(303.5,218)
	var factor: float = 51.0 / DIAG_OUT_A.distance_to(DIAG_OUT_B)
	gallery.scale = Vector2.ONE * factor
	gallery.position = mouth
	var first := _sprite("v302/tram_exit.png",gallery,-ART_START,false,1)
	var second := _sprite("v123/tram_02.png",gallery,-ART_START,false,-1)
	if first == null or second == null:
		parent_room.remove_child(group)
		group.queue_free()
		return null
	var end_a: Vector2 = gallery.position + (DIAG_OUT_A-ART_START)*factor
	var end_b: Vector2 = gallery.position + (DIAG_OUT_B-ART_START)*factor
	# All fitting here is in group-local coordinates; the parent can be mirrored.
	var branch := PackedVector2Array([parent_room.to_global(Vector2(215,150)), parent_room.to_global(mouth), gallery.to_global(Vector2(221.5,196)-ART_START), group.to_global((end_a+end_b)*0.5)])
	if mode > 0:
		var bend := _sprite("v16/curve.png",group,Vector2.ZERO,false,1)
		var vertical := _sprite("v16/vertical.png",group,Vector2.ZERO,false,1)
		if bend == null or vertical == null:
			parent_room.remove_child(group)
			group.queue_free()
			return null
		_fit_section(bend,BEND_IN_A,BEND_IN_B,end_a,end_b)
		vertical.texture = vertical_textures[mode-1]
		_fit_section(vertical,VERT_IN_A,VERT_IN_B,bend.position+BEND_OUT_A*bend.scale,bend.position+BEND_OUT_B*bend.scale)
		for pt in [Vector2(350,150),Vector2(430,240),Vector2(510,330),Vector2(610,400),Vector2(740,410),Vector2(850,420),Vector2(960,470),Vector2(1045,560),Vector2(1065,680),Vector2(1065,790)]:
			branch.append(bend.to_global(pt))
		var extra: Vector2 = Vector2(0,(mode-1)*120)
		branch.append(vertical.to_global(Vector2(1065,150)))
		end_a = vertical.position + (VERT_OUT_A+extra)*vertical.scale
		end_b = vertical.position + (VERT_OUT_B+extra)*vertical.scale
		branch.append(group.to_global((end_a+end_b)*0.5))
	var terminal := _sprite("v303/room_entry.png",group,Vector2.ZERO,false,0)
	if terminal == null:
		parent_room.remove_child(group)
		group.queue_free()
		return null
	_fit_section(terminal,ROOM_B_IN_A,ROOM_B_IN_B,end_a,end_b)
	var proposed: Rect2 = _room_bounds(terminal)
	# Avoid exponential growth of the network from repeated wider curved modules.
	if proposed.size.x > 850.0:
		rejected_rooms += 1
		parent_room.remove_child(group)
		group.queue_free()
		return null
	var source_bounds: Rect2 = _room_bounds(parent_room)
	# Test each segment rather than the bounding rectangle of an entire curve.
	for other in occupied_rooms:
		if other == source_bounds:
			continue
		var collision: bool = proposed.grow(8.0).intersects(other)
		for i in range(1,branch.size()-1):
			var passage_bounds := Rect2(branch[i],Vector2.ZERO).expand(branch[i+1]).grow(26.0)
			if passage_bounds.intersects(other):
				collision = true
		if collision:
			rejected_rooms += 1
			parent_room.remove_child(group)
			group.queue_free()
			return null
	parent_room.texture = open_terminal_texture
	_add_exit_mouth(parent_room, mouth)
	occupied_rooms.append(proposed)
	extra_nodes.append(group)
	extra_rooms.append(terminal)
	branch.append(terminal.to_global(Vector2(222,92)))
	branch.append(terminal.to_global(Vector2(215,150)))
	extra_routes.append(branch)
	drawing_left = true
	_draw_section(terminal,ROOM_B_IN_A,ROOM_B_IN_B,Color.CYAN)
	drawing_left = false
	if mode == 0:
		extra_direct_count += 1
	else:
		extra_curved_count += 1
	return terminal

func _add_rear_mouth(parent_room: Sprite2D) -> void:
	var overlay := _sprite("v303/rear_mouth.png", parent_room, Vector2(165,0), false, 8)
	if overlay != null:
		overlay.z_as_relative = false
		mouth_overlays.append(overlay)

func _add_exit_mouth(parent_room: Sprite2D, mouth: Vector2) -> void:
	var factor: float = 51.0 / JAMB_A.distance_to(JAMB_B)
	var original_center: Vector2 = (JAMB_A+JAMB_B)*0.5 - Vector2(905,785)
	var overlay := _sprite("v303/front_mouth.png", parent_room, mouth-original_center*factor, false, 8)
	if overlay != null:
		overlay.scale = Vector2.ONE * factor
		overlay.z_as_relative = false
		mouth_overlays.append(overlay)

func _joint_report(label_text: String, a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> String:
	var v: Vector2 = b - a
	var w: Vector2 = d - c
	var angle_error: float = absf(rad_to_deg(v.angle_to(w)))
	if angle_error > 90.0:
		angle_error = 180.0 - angle_error
	var width_error: float = absf(v.length() - w.length())
	var center_error: float = ((a+b)*0.5).distance_to((c+d)*0.5)
	var edge_error: float = minf(maxf(a.distance_to(c), b.distance_to(d)), maxf(a.distance_to(d), b.distance_to(c)))
	return "%s: angle %.1f° | ample %.1f px | centre %.1f px | vores %.1f px" % [label_text, angle_error, width_error, center_error, edge_error]


# Match section midpoint and width with uniform scale; never rotate the painted walls.
# Remaining angular mismatch is deliberately visible in the diagnostic overlay.
func _fit_section(sprite: Sprite2D, a: Vector2, b: Vector2, target_a: Vector2, target_b: Vector2) -> void:
	var factor: float = target_a.distance_to(target_b) / maxf(a.distance_to(b), 1.0)
	sprite.scale = Vector2.ONE * factor
	sprite.position = (target_a + target_b) * 0.5 - (a+b)*0.5*factor

func _draw_section(sprite: Sprite2D, a: Vector2, b: Vector2, color: Color) -> void:
	_line(sprite.to_global(a), sprite.to_global(b), color)

func _ready() -> void:
	var bg := CanvasLayer.new()
	bg.layer = -10
	add_child(bg)
	var rect := ColorRect.new()
	rect.color = Color(0.025,0.025,0.035)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ui := CanvasLayer.new()
	add_child(ui)
	var panel := MarginContainer.new()
	ui.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	panel.offset_left = 12.0
	panel.offset_right = -12.0
	panel.offset_top = 8.0
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var stack := VBoxContainer.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(stack)
	var legend := Label.new()
	legend.text = CONTROLS
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	legend.add_theme_font_size_override("font_size", 15)
	stack.add_child(legend)
	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status.add_theme_font_size_override("font_size", 13)
	stack.add_child(status)
	status.text = "V31 | Inicialitzant test HD"
	_sprite("terra.png", self, Vector2.ZERO, true, 0)
	_sprite("parets.png", self, Vector2.ZERO, true, 1)
	mouth_front = _sprite("v12/frontal_open.png", self, Vector2.ZERO, true, 3)
	mouth_closed_front = _sprite("v25/frontal_closed.png", self, Vector2.ZERO, true, 3)
	if mouth_closed_front != null:
		mouth_closed_front.visible = false
	cover = _sprite("coberta.png", self, Vector2.ZERO, true, 4)
	if cover != null:
		cover.visible = false
	direction = _mouth_direction()
	corridor = Node2D.new()
	add_child(corridor)
	corridor.position = MOUTH - direction * 44.0
	corridor.rotation = 0.0
	corridor.scale = Vector2.ONE * SCALE_ART
	var first := _sprite("v123/tram_01.png", corridor, -ART_START, false, 2)
	if first == null:
		status.text = "ERROR: falta un modul V12"
		return
	var second := _sprite("v123/tram_02.png", corridor, -ART_START, false, 2)
	if second == null:
		status.text = "ERROR: falta el segon tram V12.3"
		return
	extension = Node2D.new()
	add_child(extension)
	extension.position = Vector2.ZERO
	bend_sprite = _sprite("v16/curve.png", extension, Vector2.ZERO, false, 1)
	vertical_sprite = _sprite("v16/vertical.png", extension, Vector2.ZERO, false, 1)
	room_b_sprite = _sprite("v303/room_entry.png", extension, Vector2.ZERO, false, 3)
	if bend_sprite == null or vertical_sprite == null or room_b_sprite == null:
		status.text = "ERROR: falta un modul HD V13"
		return
	var da: Vector2 = corridor.to_global(DIAG_OUT_A - ART_START)
	var db: Vector2 = corridor.to_global(DIAG_OUT_B - ART_START)
	_fit_section(bend_sprite, BEND_IN_A, BEND_IN_B, da, db)
	_fit_section(vertical_sprite, VERT_IN_A, VERT_IN_B, bend_sprite.to_global(BEND_OUT_A), bend_sprite.to_global(BEND_OUT_B))
	_fit_section(room_b_sprite, ROOM_B_IN_A, ROOM_B_IN_B, vertical_sprite.to_global(VERT_OUT_A + Vector2(0,route_extra)), vertical_sprite.to_global(VERT_OUT_B + Vector2(0,route_extra)))
	markers = Node2D.new()
	markers.z_index = 20
	add_child(markers)
	vertical_textures.append(vertical_sprite.texture)
	for index in [1,2]:
		var img := Image.new()
		if img.load(ROOT + "v25/vertical_%d.png" % index) != OK:
			status.text = "ERROR: falta variant vertical"
			return
		vertical_textures.append(ImageTexture.create_from_image(img))
	terminal_texture = room_b_sprite.texture
	var open_img := Image.new()
	if open_img.load(ROOT + "v303/room_through.png") != OK:
		status.text = "ERROR: falta sala de pas V30"
		return
	open_terminal_texture = ImageTexture.create_from_image(open_img)
	_refresh_alignment()
	explorer = Sprite2D.new()
	explorer.centered = false
	explorer.z_index = 2
	explorer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(explorer)
	for row in range(2):
		for col in range(4):
			var img := Image.new()
			if img.load(ROOT + "v17/explorer_%d_%d.png" % [col, row]) != OK:
				status.text = "ERROR: falta sprite explorador"
				return
			pose_textures.append(ImageTexture.create_from_image(img))
	explorer.position = route[0]
	_set_pose(false)
	nav_debug = Node2D.new()
	nav_debug.z_index = 19
	add_child(nav_debug)
	nav_debug.visible = false
	_build_navigation()
	camera = Camera2D.new()
	add_child(camera)
	camera.make_current()
	_frame_network()

func _frame_network() -> void:
	if camera == null or occupied_rooms.is_empty():
		return
	var bounds: Rect2 = occupied_rooms[0]
	for room_bounds in occupied_rooms:
		bounds = bounds.merge(room_bounds)
	bounds = bounds.grow(180.0)
	var size: Vector2 = get_viewport_rect().size
	camera.position = bounds.get_center() - Vector2(0,120)
	camera.zoom = Vector2.ONE * minf(size.x/bounds.size.x,size.y/bounds.size.y)*0.83

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_G:
		get_viewport().set_input_as_handled()
		get_tree().set_meta("subterra_v32_return",get_tree().current_scene.scene_file_path)
		get_tree().call_deferred("change_scene_to_file","res://scenes/test_geometry_v32.tscn")
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key: int = event.keycode
		if key == KEY_B or key == KEY_L or key == KEY_R:
			get_viewport().set_input_as_handled()
			if corridor == null or explorer == null or walk_grid == null:
				return
			if key == KEY_B:
				mouth_open = not mouth_open
			elif key == KEY_L:
				left_open = not left_open
			else:
				layout_seed += 1
				left_direct = layout_seed % 2 == 0
				right_direct = int(layout_seed / 2.0) % 2 == 1
				var rng := RandomNumberGenerator.new()
				rng.seed = layout_seed
				route_extra = rng.randi_range(0,2) * 120
				left_extra = (int(route_extra / 120.0) + rng.randi_range(1,2)) % 3 * 120
				mouth_open = true
				left_open = true
			_refresh_alignment()
			_build_navigation()
			if key == KEY_R:
				_frame_network()
			markers.visible = debug_sections
			status.text += "\nTecla rebuda: " + OS.get_keycode_string(key)
			return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_T:
		get_viewport().set_input_as_handled()
		if corridor == null or explorer == null or walk_grid == null:
			return
		var selected: PackedVector2Array = right_route if corridor.visible else left_route
		if not corridor.visible and not left_open:
			status.text += "\nObre una boca abans de fer el recorregut."
			return
		if left_open and corridor.visible and explorer.position.distance_to(left_route[left_route.size()-1]) < explorer.position.distance_to(right_route[right_route.size()-1]):
			selected = left_route
		_go_to(selected[selected.size()-1] if explorer.position.distance_to(selected[0]) < explorer.position.distance_to(selected[selected.size()-1]) else selected[0])

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.zoom = Vector2.ONE * clampf(camera.zoom.x*1.15,0.1,5.0)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if walk_grid != null:
				_go_to(get_global_mouse_position())
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.zoom = Vector2.ONE * clampf(camera.zoom.x/1.15,0.1,5.0)
	elif event is InputEventMouseMotion:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			camera.position -= event.relative / camera.zoom
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F:
			var target: Vector2 = route[0]
			var candidates: Array[PackedVector2Array] = extra_routes.duplicate()
			if corridor.visible:
				candidates.append(right_route)
			if left_open:
				candidates.append(left_route)
			for branch in candidates:
				var candidate: Vector2 = branch[branch.size()-1]
				if candidate.distance_to(route[0]) > target.distance_to(route[0]):
					target = candidate
			_go_to(target)
		elif event.keycode == KEY_D:
			debug_sections = not debug_sections
			markers.visible = debug_sections
		elif event.keycode == KEY_A:
			preview_rotation = not preview_rotation
			_refresh_alignment()
			_build_navigation()
		elif event.keycode == KEY_N:
			nav_debug.visible = not nav_debug.visible
		elif event.keycode == KEY_C and cover != null:
			cover.visible = not cover.visible
		elif event.keycode == KEY_ESCAPE or (event.keycode == KEY_F8 and event.ctrl_pressed):
			get_tree().change_scene_to_file("res://scenes/main.tscn")

func _build_navigation() -> void:
	walk_areas.clear()
	walk_areas.append(PackedVector2Array([Vector2(244,605) - ANCHOR, Vector2(260,523) - ANCHOR, Vector2(328,474) - ANCHOR, Vector2(410,425) - ANCHOR, Vector2(506,397) - ANCHOR, Vector2(615,368) - ANCHOR, Vector2(715,346) - ANCHOR, Vector2(803,366) - ANCHOR, Vector2(852,418) - ANCHOR, Vector2(840,463) - ANCHOR, Vector2(907,500) - ANCHOR, Vector2(988,523) - ANCHOR, Vector2(1088,565) - ANCHOR, Vector2(1135,632) - ANCHOR, Vector2(1080,685) - ANCHOR, Vector2(985,706) - ANCHOR, Vector2(900,748) - ANCHOR, Vector2(810,806) - ANCHOR, Vector2(690,826) - ANCHOR, Vector2(570,814) - ANCHOR, Vector2(466,795) - ANCHOR, Vector2(366,760) - ANCHOR, Vector2(288,700) - ANCHOR]))
	if corridor.visible:
		_append_branch_areas(right_route, room_b_sprite)
	if left_open:
		_append_branch_areas(left_route, left_terminal)
		var a: Vector2 = LEFT_MOUTH
		var b: Vector2 = Vector2(-430,190)
		var t: Vector2 = (b-a).normalized()
		var normal: Vector2 = Vector2(-t.y,t.x)*24.0
		walk_areas.append(PackedVector2Array([a+normal,b+normal,b-normal,a-normal]))
	for i in range(extra_routes.size()):
		_append_branch_areas(extra_routes[i],extra_rooms[i])
	var bounds := Rect2(walk_areas[0][0],Vector2.ZERO)
	for area in walk_areas:
		for p in area:
			bounds = bounds.expand(p)
	var lo := Vector2i((bounds.position / CELL).floor()) - Vector2i.ONE
	var hi := Vector2i((bounds.end / CELL).ceil()) + Vector2i.ONE
	walk_grid = AStarGrid2D.new()
	walk_grid.region = Rect2i(lo,hi-lo+Vector2i.ONE)
	walk_grid.cell_size = Vector2(CELL,CELL)
	walk_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	walk_grid.update()
	var region: Rect2i = walk_grid.region
	walk_grid.fill_solid_region(region,true)
	var raster := PackedByteArray()
	var stride: int = region.size.x
	raster.resize(stride*region.size.y)
	for area in walk_areas:
		var box := Rect2(area[0],Vector2.ZERO)
		for point in area:
			box = box.expand(point)
		var a := Vector2i((box.position/CELL).floor())
		var b := Vector2i((box.end/CELL).ceil())
		for y in range(a.y,b.y+1):
			for x in range(a.x,b.x+1):
				var id := Vector2i(x,y)
				if region.has_point(id) and Geometry2D.is_point_in_polygon(Vector2(id)*CELL,area):
					var local: Vector2i = id-region.position
					raster[local.y*stride+local.x] = 1
	var radius: int = int(ceil(CLEARANCE/CELL))
	for y in range(radius,region.size.y-radius):
		for x in range(radius,stride-radius):
			var idx: int = y*stride+x
			if raster[idx] == 0:
				continue
			if raster[idx-radius] == 0 or raster[idx+radius] == 0 or raster[idx-radius*stride] == 0 or raster[idx+radius*stride] == 0:
				continue
			var diagonal: int = int(ceil(float(radius)*0.707))
			if raster[idx-diagonal*stride-diagonal] == 0 or raster[idx-diagonal*stride+diagonal] == 0 or raster[idx+diagonal*stride-diagonal] == 0 or raster[idx+diagonal*stride+diagonal] == 0:
				continue
			walk_grid.set_point_solid(Vector2i(x,y)+region.position,false)
	for child in nav_debug.get_children():
		nav_debug.remove_child(child)
		child.queue_free()
	for area in walk_areas:
		var overlay := Polygon2D.new()
		overlay.polygon = area
		overlay.color = Color(0.1,0.9,0.6,0.17)
		nav_debug.add_child(overlay)

func _append_branch_areas(branch_route: PackedVector2Array, terminal: Sprite2D) -> void:
	for i in range(branch_route.size()-1):
		var a: Vector2 = branch_route[i]
		var b: Vector2 = branch_route[i+1]
		var t: Vector2 = (b-a).normalized()
		var n: Vector2 = Vector2(-t.y,t.x)*22.0
		if i >= 4:
			n *= 1.15
		walk_areas.append(PackedVector2Array([a-t*14.0+n,b+t*14.0+n,b+t*14.0-n,a-t*14.0-n]))
	var room_poly := PackedVector2Array()
	for p in [Vector2(62,115),Vector2(105,88),Vector2(190,85),Vector2(250,91),Vector2(315,120),Vector2(368,155),Vector2(338,195),Vector2(264,224),Vector2(185,226),Vector2(110,193),Vector2(65,160)]:
		room_poly.append(terminal.to_global(p))
	walk_areas.append(room_poly)

func _inside(p: Vector2) -> bool:
	for area in walk_areas:
		if Geometry2D.is_point_in_polygon(p,area):
			return true
	return false

func _safe_point(p: Vector2) -> bool:
	if not _inside(p):
		return false
	for v in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN,Vector2(0.707,0.707),Vector2(-0.707,0.707),Vector2(0.707,-0.707),Vector2(-0.707,-0.707)]:
		if not _inside(p + v*CLEARANCE):
			return false
	return true

func _nearest_cell(p: Vector2) -> Vector2i:
	var center := Vector2i((p/CELL).round())
	var best := Vector2i(999999,999999)
	var best_distance: float = INF
	for y in range(-2,3):
		for x in range(-2,3):
			var id := center + Vector2i(x,y)
			if not walk_grid.region.has_point(id) or walk_grid.is_point_solid(id):
				continue
			var dist: float = p.distance_to(Vector2(id)*CELL)
			if dist < best_distance:
				best_distance = dist
				best = id
	return best

func _go_to(target: Vector2) -> void:
	if not _inside(target):
		status.text += "\nDestinacio fora de la zona transitable."
		return
	var a: Vector2i = _nearest_cell(explorer.position)
	var b: Vector2i = _nearest_cell(target)
	if not walk_grid.region.has_point(a) or not walk_grid.region.has_point(b):
		status.text += "\nNo hi ha cel·la transitable a l’origen o desti."
		return
	var path: PackedVector2Array = walk_grid.get_point_path(a,b)
	if path.is_empty():
		status.text += "\nNo hi ha cami connectat entre les sales."
		return
	move_path = path
	move_index = 0
	walking = true

func _set_pose(moving: bool) -> void:
	if pose_textures.size() != 8:
		return
	var frame: int = 1 if moving and int(anim_clock*6.0)%2 == 1 else 0
	var tex: Texture2D = pose_textures[frame*4+facing]
	explorer.texture = tex
	var sc: float = 101.8828125 / tex.get_height()
	explorer.scale = Vector2.ONE*sc
	explorer.offset = Vector2(-tex.get_width()*0.5,-tex.get_height())

func _process(delta: float) -> void:
	if explorer == null or not walking or move_path.is_empty():
		return
	if move_index >= move_path.size():
		walking = false
		_set_pose(false)
		return
	var target: Vector2 = move_path[move_index]
	var motion: Vector2 = target-explorer.position
	if motion.length() < 1.0:
		move_index += 1
		return
	if absf(motion.x) > 0.2 or absf(motion.y) > 0.2:
		if motion.y >= 0.0:
			facing = 0 if motion.x >= 0.0 else 1
		else:
			facing = 3 if motion.x >= 0.0 else 2
	var next_position: Vector2 = explorer.position.move_toward(target,minf(SPEED*delta,4.0))
	if not _safe_point(next_position):
		status.text += "\nMoviment aturat: limit transitable."
		walking = false
		_set_pose(false)
		return
	explorer.position = next_position
	explorer.z_index = 4 if explorer.position.y > room_b_sprite.to_global(Vector2(105,100)).y else 2
	anim_clock += delta
	_set_pose(true)
