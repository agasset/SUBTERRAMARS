extends RefCounted
## Rasterize only the rock that is actually submitted by a scanned room.
## The resulting indices belong to the transient visual mask, never navigation.
const ISO:=0.57
const LIFT:=0.8216446921
static func cells(mesh: ArrayMesh, origin: Vector2, cell_size: float, grid_size: Vector2i, padding: int) -> PackedInt32Array:
	var result:=PackedInt32Array()
	var seen: Dictionary={}
	var padded:=grid_size+Vector2i.ONE*padding*2
	for surface in range(mesh.get_surface_count()):
		var arrays:=mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array=arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
		var count:=vertices.size() if indices.is_empty() else indices.size()
		for triangle in range(0,count,3):
			var polygon:=PackedVector2Array()
			for corner in range(3):
				var vertex:=vertices[triangle+corner if indices.is_empty() else indices[triangle+corner]]
				polygon.append(origin+Vector2(vertex.x,vertex.z-vertex.y*LIFT/ISO))
			if absf((polygon[1]-polygon[0]).cross(polygon[2]-polygon[0]))<0.0001: continue
			var bounds:=Rect2(polygon[0],Vector2.ZERO).expand(polygon[1]).expand(polygon[2]).grow(cell_size*0.75)
			var low:=Vector2i((bounds.position/cell_size).floor()).max(-Vector2i.ONE*padding)
			var high:=Vector2i((bounds.end/cell_size).ceil()).min(grid_size+Vector2i.ONE*(padding-1))
			for y in range(low.y,high.y+1):
				for x in range(low.x,high.x+1):
					var index: int=(y+padding)*padded.x+x+padding
					if seen.has(index): continue
					var point: Vector2=(Vector2(x,y)+Vector2.ONE*0.5)*cell_size
					var visible:=Geometry2D.is_point_in_polygon(point,polygon)
					if not visible:
						for edge in range(3):
							if Geometry2D.get_closest_point_to_segment(point,polygon[edge],polygon[(edge+1)%3]).distance_squared_to(point)<=cell_size*cell_size*0.5625:
								visible=true
								break
					if visible:
						seen[index]=true
						result.append(index)
	return result
