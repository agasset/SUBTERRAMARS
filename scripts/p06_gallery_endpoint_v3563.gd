extends Node2D
# V35.63: calibrated endpoint with open foreground rim.
const ANCHOR = Vector2(768,710)
const ROOM_SIZE = Vector2(1536,1024)
const SHADER = preload("res://scripts/p06_gallery_join_v3561.gdshader")
const ORIGINAL_SHADER = preload("res://scripts/p06_front_open_v3563.gdshader")
var original_front: bool = false
var contours: Array[PackedVector2Array] = []
var room_mask_texture: Texture2D
var room_profile_texture: Texture2D
var room_image: Image
var room: Sprite2D
var backing: Sprite2D
var backing_material: ShaderMaterial
var lateral: bool = false
var exterior: Vector2 = ANCHOR
var wall_thickness: float = 85.0
var last_ground_a: Vector2
var last_ground_b: Vector2
var outer_a: Vector2
var outer_b: Vector2
var edge_a: float = 0.0
var edge_b: float = 0.0
var mask: Image
var floor_tex: Texture2D
var material_cut: ShaderMaterial
var angle: float = 0.0
var width_px: float = 170.0
var height_px: float = 180.0
var enabled: bool = true
var debug_mask: bool = false
var threshold: Vector2 = ANCHOR
var direction: Vector2 = Vector2.RIGHT
var tangent: Vector2 = Vector2.DOWN
var cutaway: bool = false

func setup(tex: Texture2D, mask_tex: Texture2D, floor: Texture2D, profile: ImageTexture, calibrated: Array[PackedVector2Array]) -> void:
	room_mask_texture = mask_tex
	room_profile_texture = profile
	contours = calibrated
	room_image = tex.get_image()
	mask = mask_tex.get_image()
	floor_tex = floor
	backing = Sprite2D.new()
	backing.texture = tex
	backing.centered = false
	backing_material = ShaderMaterial.new()
	backing_material.shader = SHADER
	backing.material = backing_material
	backing_material.set_shader_parameter("backing_pass",true)
	room = Sprite2D.new()
	room.texture = tex
	room.centered = false
	material_cut = ShaderMaterial.new()
	material_cut.shader = SHADER
	room.material = material_cut
	add_child(backing)
	add_child(room)
	for mat in [material_cut,backing_material]:
		mat.set_shader_parameter("floor_mask",mask_tex)
		mat.set_shader_parameter("surface_map",profile)
		mat.set_shader_parameter("gallery_tex",floor_tex)

func configure(degrees: float, passage_width: float, passage_height: float, diagnose: bool) -> void:
	original_front = sin(deg_to_rad(degrees)) > 0.99
	var selected_shader: Shader = ORIGINAL_SHADER if original_front else SHADER
	material_cut.shader = selected_shader
	backing_material.shader = selected_shader
	# Both shaders use the same calibrated inputs. Reapply after shader change.
	for mat in [material_cut, backing_material]:
		mat.set_shader_parameter("floor_mask", room_mask_texture)
		mat.set_shader_parameter("surface_map", room_profile_texture)
	backing_material.set_shader_parameter("backing_pass", true)
	angle = degrees
	width_px = passage_width
	height_px = passage_height
	debug_mask = diagnose
	_refresh()

func _calibrated_edge(start: Vector2, contour: PackedVector2Array) -> Vector2:
	var best: float = 100000.0
	for i in range(contour.size()):
		var a: Vector2 = contour[i]
		var b: Vector2 = contour[(i+1)%contour.size()]
		var e: Vector2 = b-a
		var den: float = direction.cross(e)
		if absf(den)<0.0001:
			continue
		var t: float = (a-start).cross(e)/den
		var u: float = (a-start).cross(direction)/den
		if t>=0.0 and u>=0.0 and u<=1.0:
			best=minf(best,t)
	return start+direction*best if best<100000.0 else start


# Runtime data texture: exact ground intersection on every cross-section of
# the corridor. Values are signed distances along the corridor from threshold.
func _make_portal_ground_profile() -> ImageTexture:
	var profile := Image.create(257,1,false,Image.FORMAT_RGBAF)
	for i in range(257):
		var offset: float = (float(i)/256.0-0.5)*width_px
		var start: Vector2 = ANCHOR+tangent*offset
		var inner: Vector2 = _calibrated_edge(start,contours[0])
		var outer: Vector2 = _calibrated_edge(start,contours[1])
		profile.set_pixel(i,0,Color((inner-threshold).dot(direction),(outer-threshold).dot(direction),0.0,1.0))
	return ImageTexture.create_from_image(profile)

func _floor_edge(offset: Vector2) -> Vector2:
	var start: Vector2 = ANCHOR+offset
	var last: Vector2 = start
	for distance in range(1,1000):
		var p: Vector2 = start+direction*float(distance)
		var px: Vector2i = Vector2i(p)
		if px.x<0 or px.y<0 or px.x>=mask.get_width() or px.y>=mask.get_height():
			break
		if mask.get_pixelv(px).a<0.5:
			break
		last = p
	return last

func _outer_edge(start: Vector2) -> Vector2:
	var last: Vector2 = start
	for distance in range(1,650):
		var p: Vector2 = start+direction*float(distance)
		var px: Vector2i = Vector2i(p)
		if px.x<0 or px.y<0 or px.x>=room_image.get_width() or px.y>=room_image.get_height():
			break
		if room_image.get_pixelv(px).a<0.5:
			return p
		last = p
	return last

func _refresh() -> void:
	if room == null:
		return
	direction = Vector2.RIGHT.rotated(deg_to_rad(angle))
	tangent = Vector2(-direction.y,direction.x)
	threshold = ANCHOR
	for distance in range(1,1000):
		var p: Vector2 = ANCHOR+direction*float(distance)
		var px: Vector2i = Vector2i(p)
		if px.x<0 or px.y<0 or px.x>=mask.get_width() or px.y>=mask.get_height():
			break
		if mask.get_pixelv(px).a<0.5:
			break
		threshold = p
	# Low foreground rim: open cutaway, rather than a false arch seen from inside.
	cutaway = direction.y > 0.15
	# Only lateral sectors change. The rear arch and front cutaway remain V35.18.
	lateral = absf(direction.y) <= 0.20 and not cutaway
	# Estimated ground-plane wall thickness, not the upper sprite silhouette.
	wall_thickness = lerpf(72.0,110.0,absf(direction.y))
	if lateral:
		# For lateral connections the silhouette along the ground ray is a
		# better bound than a constant thickness. Rear walls retain the estimate.
		var last_solid: float = 0.0
		for distance in range(1, 650):
			var sample: Vector2i = Vector2i(threshold + direction * float(distance))
			if sample.x < 0 or sample.y < 0 or sample.x >= room_image.get_width() or sample.y >= room_image.get_height():
				break
			if room_image.get_pixelv(sample).a < 0.5:
				break
			last_solid = float(distance)
		wall_thickness = maxf(wall_thickness, last_solid + 3.0)
	exterior = threshold + direction * wall_thickness
	edge_a = (_floor_edge(-tangent*width_px*0.5)-threshold).dot(direction)
	edge_b = (_floor_edge(tangent*width_px*0.5)-threshold).dot(direction)
	var left_ground: Vector2 = _floor_edge(-tangent*width_px*0.5)
	var right_ground: Vector2 = _floor_edge(tangent*width_px*0.5)
	outer_a = _outer_edge(left_ground) if cutaway or absf(direction.y) < 0.65 else left_ground+direction*wall_thickness
	outer_b = _outer_edge(right_ground) if cutaway or absf(direction.y) < 0.65 else right_ground+direction*wall_thickness
	var blend: float = smoothstep(-0.65,-0.35,direction.y)
	if blend>0.0:
		var ib: PackedVector2Array = contours[0]
		var ob: PackedVector2Array = contours[1]
		var ca: Vector2 = _calibrated_edge(ANCHOR-tangent*width_px*0.5,ib)
		var cb: Vector2 = _calibrated_edge(ANCHOR+tangent*width_px*0.5,ib)
		var ce: Vector2 = _calibrated_edge(ANCHOR,ib)
		left_ground=left_ground.lerp(ca,blend)
		right_ground=right_ground.lerp(cb,blend)
		threshold=threshold.lerp(ce,blend)
		outer_a=outer_a.lerp(_calibrated_edge(ANCHOR-tangent*width_px*0.5,ob),blend)
		outer_b=outer_b.lerp(_calibrated_edge(ANCHOR+tangent*width_px*0.5,ob),blend)
		edge_a=(left_ground-threshold).dot(direction)
		edge_b=(right_ground-threshold).dot(direction)
		exterior=(outer_a+outer_b)*0.5
	last_ground_a=left_ground
	last_ground_b=right_ground
	var portal_ground: ImageTexture = _make_portal_ground_profile()
	if original_front:
		var front_profile := Image.create(257,1,false,Image.FORMAT_RGBAF)
		for i in range(257):
			var offset: float = (float(i)/256.0-0.5)*width_px
			var start: Vector2 = ANCHOR+tangent*offset
			var rim: Vector2 = _calibrated_edge(start,contours[2])
			front_profile.set_pixel(i,0,Color(rim.y,0.0,0.0,1.0))
		material_cut.set_shader_parameter("front_profile",ImageTexture.create_from_image(front_profile))
	for mat in [material_cut,backing_material]:
		mat.set_shader_parameter("portal_ground",portal_ground)
		mat.set_shader_parameter("outer_a",outer_a-threshold)
		mat.set_shader_parameter("outer_b",outer_b-threshold)
		mat.set_shader_parameter("wall_thickness",wall_thickness)
		mat.set_shader_parameter("gallery_tex",floor_tex)
		mat.set_shader_parameter("cutaway",cutaway)
		mat.set_shader_parameter("ground_a",left_ground-threshold)
		mat.set_shader_parameter("ground_b",right_ground-threshold)
		mat.set_shader_parameter("lateral",lateral)
		mat.set_shader_parameter("edge_a",edge_a)
		mat.set_shader_parameter("edge_b",edge_b)
		mat.set_shader_parameter("threshold",threshold)
		mat.set_shader_parameter("direction",direction)
		mat.set_shader_parameter("tangent",tangent)
		mat.set_shader_parameter("half_width",width_px*0.5)
		mat.set_shader_parameter("opening_height",height_px)
		mat.set_shader_parameter("enabled",enabled)
		mat.set_shader_parameter("debug_mask",debug_mask)
	backing.visible = false
	material_cut.set_shader_parameter("threshold",threshold)
	material_cut.set_shader_parameter("direction",direction)
	material_cut.set_shader_parameter("tangent",tangent)
	material_cut.set_shader_parameter("half_width",width_px*0.5)
	material_cut.set_shader_parameter("opening_height",height_px)
	material_cut.set_shader_parameter("cutaway",cutaway)
	material_cut.set_shader_parameter("enabled",enabled)
	material_cut.set_shader_parameter("debug_mask",debug_mask)

# The gallery sprite is behind this room. Use the same coordinates for
# coverage so a portal cannot reveal the black background beyond the module.
func set_module_art(tex: Texture2D, local_origin: Vector2, module_size: Vector2) -> void:
	if original_front:
		return
	material_cut.set_shader_parameter("module_art",tex)
	material_cut.set_shader_parameter("module_floor",load("res://assets/biomes/oxidized/galleries/G01_horizontal_floor.png"))
	material_cut.set_shader_parameter("module_origin",local_origin)
	material_cut.set_shader_parameter("module_size",module_size)
