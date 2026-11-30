extends RefCounted
## Records immutable floor decals in their original order and texture batches.
var batches: Array = []
func draw_colored_polygon(polygon: PackedVector2Array, color: Color) -> void:
	draw_polygon(polygon,PackedColorArray([color]),PackedVector2Array(),null)
func draw_polygon(polygon: PackedVector2Array, colors: PackedColorArray, uv: PackedVector2Array, texture: Texture2D) -> void:
	if batches.is_empty() or batches[-1].texture!=texture:
		batches.append({"vertices":PackedVector3Array(),"colors":PackedColorArray(),"uvs":PackedVector2Array(),"indices":PackedInt32Array(),"texture":texture})
	var batch: Dictionary=batches[-1]
	var first: int=batch.vertices.size()
	for i in range(polygon.size()):
		batch.vertices.append(Vector3(polygon[i].x,polygon[i].y,0))
		batch.colors.append(colors[0] if colors.size()==1 else colors[i])
		batch.uvs.append(Vector2.ZERO if uv.is_empty() else uv[i])
	for index in Geometry2D.triangulate_polygon(polygon): batch.indices.append(first+index)
func finish() -> Array:
	var result: Array=[]
	for batch in batches:
		if batch.indices.is_empty(): continue
		var arrays:=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=batch.vertices
		arrays[Mesh.ARRAY_COLOR]=batch.colors
		arrays[Mesh.ARRAY_TEX_UV]=batch.uvs
		arrays[Mesh.ARRAY_INDEX]=batch.indices
		var mesh:=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		result.append({"mesh":mesh,"texture":batch.texture})
	return result
