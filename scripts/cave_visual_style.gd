extends RefCounted
## Shared presentation only. Never changes generation, discovery or simulation.
const BIOMES := [1,4,7,10,13,16,19,20]
const SEDIMENT := ["925e3c","74627f","7799a5","6d8054","965640","73596e","8f8060","557f80"]
const SHADOW := ["302838","242337","20313f","25332f","35232b","2c2035","292b32","1b3038"]
const ROCK := ["dbccbf","b3a0cb","9bbfce","a0b38b","cf987d","b998bf","c4b88f","93b9b5"]
static func profile(biome: int) -> Dictionary:
	var index := maxi(0,BIOMES.find(biome))
	return {"sediment":Color(SEDIMENT[index]),"shadow":Color(SHADOW[index]),"rock":Color(ROCK[index]),"ink":Color("d5c3a1"),"lamp":Color("ffd59a")}

static func label(canvas: CanvasItem, center: Vector2, text: String, color: Color, room: bool = false) -> void:
	var font := ThemeDB.fallback_font
	var size := 13 if room else 11
	var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var origin := (center-Vector2(width*0.5,0)).round()
	canvas.draw_string_outline(font,origin,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,3,Color(0.03,0.025,0.025,0.8))
	canvas.draw_string(font,origin,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(color,0.88))
	if room: canvas.draw_line(center+Vector2(-width*0.32,6),center+Vector2(width*0.32,6),Color(color,0.45),1.0)

static var _contact_fan: ArrayMesh

static func contact_mesh() -> ArrayMesh:
	if _contact_fan!=null: return _contact_fan
	var ink := Color.WHITE
	var vertices := PackedVector3Array()
	var colors := PackedColorArray()
	for i in range(24):
		var a := TAU*float(i)/24.0
		var b := TAU*float(i+1)/24.0
		vertices.append_array(PackedVector3Array([Vector3.ZERO,Vector3(cos(a),sin(a),0),Vector3(cos(b),sin(b),0)]))
		colors.append_array(PackedColorArray([ink,Color(ink,0),Color(ink,0)]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_COLOR]=colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	_contact_fan=mesh
	return mesh

static func contact(canvas: CanvasItem, foot: Vector2, radius: float, grounded: bool = false) -> void:
	if not canvas.get_viewport_rect().grow(radius*2.0).has_point(foot): return
	# Draw pre-triangulated local geometry. Tiny screen-space triangles at
	# overview zoom failed polygon triangulation and flooded the error log.
	if grounded:
		for layer in range(2):
			var extent := Vector2(radius,radius*0.30) if layer==0 else Vector2(radius*0.48,radius*0.16)
			var ink := Color(0.055,0.028,0.015,0.18 if layer==0 else 0.24)
			canvas.draw_mesh(contact_mesh(),null,Transform2D(Vector2(extent.x,0),Vector2(0,extent.y),foot),ink)
	else:
		canvas.draw_mesh(contact_mesh(),null,Transform2D(Vector2(radius,0),Vector2(0,radius*0.30),foot),Color(0.025,0.02,0.03,0.26))
