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
	var font := preload("res://scripts/interface_theme.gd").body_font()
	var size := 13 if room else 11
	text = canvas.tr(text)
	var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var origin := (center-Vector2(width*0.5,0)).round()
	canvas.draw_string_outline(font,origin,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,3,Color(0.03,0.025,0.025,0.8))
	canvas.draw_string(font,origin,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(color,0.88))
	if room: canvas.draw_line(center+Vector2(-width*0.32,6),center+Vector2(width*0.32,6),Color(color,0.45),1.0)

static var _contact_fan: ArrayMesh

static var _rock_shadow: ArrayMesh
static var _ore_shadow: ArrayMesh

# Project the original sprite alpha along local X. The footprint stays at
# UV.y = 0.89, matching _mineral_sprite_rect even when the beam turns.
static func ore_shadow_mesh() -> ArrayMesh:
	if _ore_shadow != null: return _ore_shadow
	var vertices := PackedVector3Array()
	var uv := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	# A single cached fan of projections. Only the tip spreads, so the base
	# stays attached as the light turns. Fade both the sides and far end.
	var rows := [Vector2(1,0),Vector2(0.89,1),Vector2(0.68,0.87),Vector2(0.42,0.44),Vector2(0.14,0.09),Vector2(0,0)]
	for i in range(-4,5):
		var offset := i*0.25
		var opacity := 0.19-0.14*offset*offset
		var first := vertices.size()
		for row: Vector2 in rows:
			var start := vertices.size()
			var reach := 0.89-row.x
			for side in [0.0,1.0]:
				vertices.append(Vector3(reach,side-0.5+offset*maxf(0.0,reach)*0.084,0))
				uv.append(Vector2(side,row.x))
				colors.append(Color(0.17,0.05,0.025,row.y*opacity))
			if start > first:
				indices.append_array(PackedInt32Array([start-2,start,start+1,start-2,start+1,start-1]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	_ore_shadow = ArrayMesh.new()
	_ore_shadow.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return _ore_shadow

# Local X follows the light ray. The core narrows and the penumbra
# widens as the shadow leaves the rock's footprint.
static func rock_shadow_mesh() -> ArrayMesh:
	if _rock_shadow != null: return _rock_shadow
	var vertices := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	# distance, half-width of core, outer edge, opacity
	for row: Vector4 in [Vector4(-0.2,0.27,0.43,0), Vector4(0,0.30,0.46,1),
			Vector4(0.32,0.22,0.48,0.85), Vector4(0.68,0.11,0.51,0.42), Vector4(1,0.04,0.54,0)]:
		var start := vertices.size()
		for y: float in [-row.z,-row.y,0.0,row.y,row.z]:
			vertices.append(Vector3(row.x,y,0))
			colors.append(Color(1,1,1,row.w * (0.0 if absf(y) == row.z else (1.0 if y == 0 else 0.72))))
		if start == 0: continue
		for i in range(start,start+4):
			indices.append_array(PackedInt32Array([i-5,i,i+1,i-5,i+1,i-4]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	_rock_shadow = ArrayMesh.new()
	_rock_shadow.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return _rock_shadow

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
