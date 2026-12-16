extends RefCounted
## Projected geometry of cached scenery images. No world/discovery mutation.
const SIN_ELEVATION := 0.57
const COS_ELEVATION := 0.8216446921
const CELL := 8.0

static func project(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z * SIN_ELEVATION - point.y * COS_ELEVATION)

static func depth(point: Vector3) -> float:
	return point.z * COS_ELEVATION + point.y * SIN_ELEVATION

static func index(mesh: ArrayMesh) -> Dictionary:
	var faces: Array[Dictionary] = []
	var bins := {}
	for surface in range(mesh.get_surface_count()):
		var arrays := mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var count := vertices.size() if indices.is_empty() else indices.size()
		for i in range(0, count, 3):
			var a := vertices[i if indices.is_empty() else indices[i]]
			var b := vertices[i + 1 if indices.is_empty() else indices[i + 1]]
			var c := vertices[i + 2 if indices.is_empty() else indices[i + 2]]
			var p := PackedVector2Array([project(a), project(b), project(c)])
			var denominator := (p[1] - p[0]).cross(p[2] - p[0])
			if absf(denominator) < 0.00001: continue
			var bounds := Rect2(p[0], Vector2.ZERO).expand(p[1]).expand(p[2])
			var face_id := faces.size()
			faces.append({"points": p, "depths": Vector3(depth(a),depth(b),depth(c)), "denominator": denominator})
			for y in range(floori(bounds.position.y / CELL), floori(bounds.end.y / CELL) + 1):
				for x in range(floori(bounds.position.x / CELL), floori(bounds.end.x / CELL) + 1):
					var cell := Vector2i(x,y)
					if not bins.has(cell): bins[cell] = []
					bins[cell].append(face_id)
	return {"faces": faces, "bins": bins, "target_cache": {}}

static func depth_raster(faces: Array) -> Dictionary:
	var bounds := Rect2()
	if not faces.is_empty():
		bounds.position = faces[0].points[0]
		for face in faces:
			for point in face.points:
				bounds = bounds.expand(point)
	# Match the half-world-unit samples used by the 3D prop mask.
	var origin := Vector2i((bounds.position * 2.0).floor())
	var size := Vector2i((bounds.end * 2.0).ceil()) - origin + Vector2i.ONE
	var values := PackedFloat32Array()
	values.resize(size.x * size.y)
	values.fill(-INF)
	for face in faces:
		var points: PackedVector2Array = face.points
		var triangle := Rect2(points[0], Vector2.ZERO).expand(points[1]).expand(points[2])
		var start := Vector2i((triangle.position * 2.0).ceil())
		var finish := Vector2i((triangle.end * 2.0).floor())
		var inv_area: float = 1.0 / float(face.denominator)
		var depths: Vector3 = face.depths
		for y in range(start.y, finish.y + 1):
			var row := (y - origin.y) * size.x - origin.x
			for x in range(start.x, finish.x + 1):
				var sample := Vector2(x, y) * 0.5
				var a := (points[1] - sample).cross(points[2] - sample) * inv_area
				var b := (points[2] - sample).cross(points[0] - sample) * inv_area
				var c := 1.0 - a - b
				if minf(a, minf(b, c)) >= -0.00001:
					values[row + x] = maxf(values[row + x], Vector3(a, b, c).dot(depths))
	return {"origin": origin, "size": size, "values": values}

static func occludes(point: Vector2, target_depth: float, geometry: Dictionary) -> bool:
	var cell := Vector2i(floori(point.x / CELL), floori(point.y / CELL))
	for face_id in geometry.bins.get(cell, []):
		var face: Dictionary = geometry.faces[face_id]
		var p: PackedVector2Array = face.points
		var a: float = (p[1] - point).cross(p[2] - point) / face.denominator
		var b: float = (p[2] - point).cross(p[0] - point) / face.denominator
		var c := 1.0 - a - b
		if minf(a, minf(b,c)) < -0.00001: continue
		if Vector3(a,b,c).dot(face.depths) > target_depth + 0.35: return true
	return false

static func masks(geometry: Dictionary, targets: Array, origin: Vector2) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for target in targets:
		var local: Vector2 = target.flat - origin
		var foot := Vector2(local.x, local.y * SIN_ELEVATION)
		var rect := Rect2(foot + target.rect.position, target.rect.size)
		var hidden := false
		var cache_key := hash([local,target.rect])
		if geometry.target_cache.has(cache_key):
			hidden = geometry.target_cache[cache_key]
		else:
			for y: float in [0.2, 0.5, 0.8]:
				for x: float in [0.2, 0.5, 0.8]:
					var point := rect.position + rect.size * Vector2(x,y)
					var height := (foot.y - point.y) / COS_ELEVATION
					if occludes(point, depth(Vector3(local.x,height,local.y)), geometry):
						hidden = true
						break
				if hidden: break
			if geometry.target_cache.size() >= 128: geometry.target_cache.clear()
			geometry.target_cache[cache_key] = hidden
		if hidden:
			result.append({"center": rect.get_center(), "radius": rect.size * 0.58 + Vector2.ONE * 2.5, "opacity": 0.28})
	return result

static func alpha_at(point: Vector2, masks: Array) -> float:
	var alpha := 1.0
	for mask in masks:
		if absf(point.x - mask.center.x) >= mask.radius.x or absf(point.y - mask.center.y) >= mask.radius.y: continue
		var distance: float = ((point - mask.center) / mask.radius).length()
		alpha = minf(alpha, lerpf(mask.opacity, 1.0, smoothstep(0.48, 1.0, distance)))
	return alpha

static func _knots(size: float, masks: Array, axis: int) -> PackedFloat32Array:
	var values: Array[float] = [0.0,size]
	for mask in masks:
		for fraction: float in [-1.1,-1.0,-0.8,-0.55,-0.25,0.0,0.25,0.55,0.8,1.0,1.1]:
			values.append(clampf(mask.center[axis] + mask.radius[axis] * fraction,0.0,size))
	values.sort()
	var result := PackedFloat32Array()
	for value in values:
		if result.is_empty() or value - result[-1] > 0.01: result.append(value)
	return result

static func mask_mesh(size: Vector2, masks: Array, clip: PackedVector2Array = PackedVector2Array()) -> ArrayMesh:
	# Local adaptive tiles avoid the Cartesian product of every object's
	# x/y knots, which grew quadratically when several props were occluded.
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var vertices := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var bounds := Rect2(Vector2.ZERO,size)
	if not clip.is_empty():
		bounds=Rect2(clip[0],Vector2.ZERO)
		for point in clip: bounds=bounds.expand(point)
		bounds=bounds.intersection(Rect2(Vector2.ZERO,size))
	var pending: Array[Rect2] = [bounds]
	while not pending.is_empty():
		var rect: Rect2 = pending.pop_back()
		var resolution := INF
		for mask in masks:
			if rect.intersects(Rect2(mask.center-mask.radius,mask.radius*2.0)):
				resolution=minf(resolution,maxf(1.0,minf(mask.radius.x,mask.radius.y)/5.0))
		if maxf(rect.size.x,rect.size.y)>resolution:
			var axis := 0 if rect.size.x>rect.size.y else 1
			var half := rect.size
			half[axis]*=0.5
			var offset := Vector2.ZERO
			offset[axis]=half[axis]
			pending.append(Rect2(rect.position,half))
			pending.append(Rect2(rect.position+offset,half))
			continue
		var quad := PackedVector2Array([rect.position,rect.position+Vector2(rect.size.x,0),rect.end,rect.position+Vector2(0,rect.size.y)])
		var polygons: Array=[quad] if clip.is_empty() else Geometry2D.intersect_polygons(quad,clip)
		for polygon in polygons:
			var triangles := Geometry2D.triangulate_polygon(polygon)
			var start := vertices.size()
			for point in polygon:
				vertices.append(Vector3(point.x,point.y,0))
				uvs.append(point/size)
				colors.append(Color(1,1,1,alpha_at(point,masks)))
			for index in triangles: indices.append(start+index)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_TEX_UV]=uvs
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh


static func room_depth_proxy(data: Dictionary) -> ArrayMesh:
	# Invisible depth geometry follows the wall silhouette without decorative rock.
	var outer: PackedVector2Array = data.outer
	var inner: PackedVector2Array = data.inner
	var heights: PackedFloat32Array = data.get("heights", PackedFloat32Array())
	var lower: PackedFloat32Array = data.lower
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(outer.size()):
		var j := (i + 1) % outer.size()
		var hi := float(data.height) if heights.is_empty() else heights[i]
		var hj := float(data.height) if heights.is_empty() else heights[j]
		var a := Vector3(outer[i].x, lower[i], outer[i].y)
		var b := Vector3(outer[j].x, lower[j], outer[j].y)
		var at := Vector3(outer[i].x, hi, outer[i].y)
		var bt := Vector3(outer[j].x, hj, outer[j].y)
		var ci := Vector3(inner[i].x, hi, inner[i].y)
		var cj := Vector3(inner[j].x, hj, inner[j].y)
		for vertex in [a,b,bt,a,bt,at,at,bt,cj,at,cj,ci]:
			surface.add_vertex(vertex)
	return surface.commit()
