extends RefCounted

# Laboratori 187–188. Un camp de densitat compartit per les sales i les galeries.
const Preview = preload("res://scripts/campaign_3d_preview.gd")
const STEP := 2.25
const BASE := -9.0
const EDGES := [0,1, 2,3, 4,5, 6,7, 0,2, 1,3, 4,6, 5,7, 0,4, 1,5, 2,6, 3,7]
const CORNERS := [Vector3.ZERO, Vector3.RIGHT, Vector3.UP, Vector3(1,1,0),
	Vector3.BACK, Vector3(1,0,1), Vector3(0,1,1), Vector3.ONE]
var size: Vector3i
var origin: Vector2
var field := PackedFloat32Array()
var rooms: Array[Dictionary] = []
var passages: Array[Dictionary] = []
var mouths: Array[Dictionary] = []
var stone := FastNoiseLite.new()
var cells := FastNoiseLite.new()
var width_max := 0.0

func _blend(a: float, b: float, radius: float) -> float:
	var t := maxf(radius - absf(a - b), 0.0) / radius
	return minf(a,b) - 0.25 * radius * t * t

func _end(c: Dictionary, side: String, seed_value: int) -> Dictionary:
	var width := float(c.get("width_" + side, c.width)) * Preview.GALLERY_WIDTH_SCALE
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, c.id, side, "arch187"])
	# La campanya deriva l'alçada de l'amplada. Només aquí variem també la proporció.
	var height := width * Preview.GALLERY_ARCH_RATIO * rng.randf_range(0.82,1.19)
	width_max = maxf(width_max, width)
	return {"p":Vector2(c["exit_" + side]), "d":Vector2(c["direction_" + side]).normalized(),
		"r":width * 0.5, "h":height, "room":int(c[side])}

func _route(c: Dictionary, a: Dictionary, b: Dictionary) -> PackedVector2Array:
	var points: PackedVector2Array = c.points
	var ia := 0
	var ib := 0
	for i in points.size():
		if points[i].distance_to(a.p) < points[ia].distance_to(a.p): ia = i
		if points[i].distance_to(b.p) < points[ib].distance_to(b.p): ib = i
	var path := PackedVector2Array([a.p - a.d * 10.0, a.p, a.p + a.d * 7.0])
	var step := 1 if ib >= ia else -1
	for i in range(ia + step, ib, step):
		if points[i].distance_to(a.p) > 9.0 and points[i].distance_to(b.p) > 9.0:
			path.append(points[i])
	path.append_array(PackedVector2Array([b.p + b.d * 7.0, b.p, b.p - b.d * 10.0]))
	return path

func build(world: Dictionary, index: int) -> ArrayMesh:
	rooms.clear()
	mouths.clear()
	passages.clear()
	width_max = 0.0
	stone.seed = int(world.seed)
	stone.frequency = 0.038
	cells.seed = stone.seed
	cells.noise_type = FastNoiseLite.TYPE_CELLULAR
	cells.fractal_type = FastNoiseLite.FRACTAL_NONE
	cells.cellular_distance_function = FastNoiseLite.DISTANCE_EUCLIDEAN
	cells.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	cells.frequency = 0.047
	var link: Dictionary = world.corridors[index]
	var ids := [link.a, link.b]
	var bounds := Rect2(world.caves[link.a].position,Vector2.ZERO)
	for id in ids:
		var room: Dictionary = world.caves[id]
		var polygon := PackedVector2Array()
		for q in room.contour:
			var p := Vector2(q) + Vector2(room.position)
			polygon.append(p)
			bounds = bounds.expand(p)
		rooms.append({"poly":polygon, "center":room.position, "height":clampf(room.radius*0.68,34.0,79.0)})
	for c in world.corridors:
		if c.a not in ids and c.b not in ids: continue
		var a := _end(c,"a",stone.seed)
		var b := _end(c,"b",stone.seed)
		if c.a in ids: mouths.append(a)
		if c.b in ids: mouths.append(b)
		var full: bool = c.a in ids and c.b in ids
		var path := _route(c,a,b)
		if full:
			for p in path: bounds = bounds.expand(p)
		else:
			if c.b in ids:
				path.reverse()
				a = b
			b = a
			# Les branques laterals perforen la paret, però no generen les sales veïnes.
			path = PackedVector2Array([a.p - a.d * 10.0, a.p + a.d * 44.0])
		var length := 0.0
		for i in range(1,path.size()): length += path[i-1].distance_to(path[i])
		var distance := 0.0
		for i in range(1,path.size()):
			var d := path[i-1].distance_to(path[i])
			if d < 0.001: continue
			passages.append({"a":path[i-1], "b":path[i], "start":distance, "length":maxf(1.0,length-20.0),
				"ra":a.r, "rb":b.r, "ha":a.h, "hb":b.h, "full":full})
			distance += d
	bounds = bounds.grow(maxf(40.0,width_max*0.6+22.0))
	origin = bounds.position
	size = Vector3i(ceili(bounds.size.x/STEP)+1, ceili((maxf(105.0,width_max*1.1+25.0)-BASE)/STEP)+1, ceili(bounds.size.y/STEP)+1)
	field.resize(size.x * size.y * size.z)
	field.fill(-100.0)
	for z in size.z:
		for x in size.x:
			_column(origin + Vector2(x,z)*STEP, x + z*size.x*size.y)
	_resolve_saddles()
	return _surface()

# En una cara amb signes alterns, quatre polígons compartirien una aresta.
# Retirem el cantó més feble. Només cal tornar a mirar les cares que el toquen.
func _resolve_saddles() -> void:
	var stride := size.x * size.y
	var pending := PackedInt32Array()
	for z in range(1,size.z-1):
		for y in range(1,size.y-1):
			for x in range(1,size.x-1):
				var k := x+y*size.x+z*stride
				if field[k] <= 0.0: continue
				if field[k+1] <= 0.0:
					_saddle(k,1,size.x,pending)
					_saddle(k,1,-size.x,pending)
					_saddle(k,1,stride,pending)
					_saddle(k,1,-stride,pending)
				if field[k+size.x] <= 0.0:
					_saddle(k,size.x,stride,pending)
					_saddle(k,size.x,-stride,pending)
	var i := 0
	while i < pending.size():
		var k := pending[i]
		i += 1
		for u in [-1,1]:
			for v in [-1,1]:
				_saddle(k+u,-u,v*size.x,pending)
				_saddle(k+u,-u,v*stride,pending)
				_saddle(k+u*size.x,-u*size.x,v*stride,pending)

func _saddle(k: int, u: int, v: int, pending: PackedInt32Array) -> void:
	if field[k] <= 0.0 or field[k+u] > 0.0 or field[k+v] > 0.0 or field[k+u+v] <= 0.0: return
	var index := k if field[k] < field[k+u+v] else k+u+v
	field[index] = -0.15
	pending.append(index)

func _column(p: Vector2, base: int) -> void:
	var closest := INF
	var room: Dictionary
	for r in rooms:
		var poly: PackedVector2Array = r.poly
		var sq := INF
		var last := poly[-1]
		for point in poly:
			sq = minf(sq,p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,last,point)))
			last = point
		var dist := sqrt(sq)
		if Geometry2D.is_point_in_polygon(p,poly): dist = -dist
		if dist < closest:
			closest = dist
			room = r
	var tube := 1000.0
	var lateral := 0.0
	var radius := 1.0
	var arch := 1.0
	var roof := false
	for segment in passages:
		var q := Geometry2D.get_closest_point_to_segment(p,segment.a,segment.b)
		var t := clampf((segment.start + q.distance_to(segment.a) - 10.0)/segment.length,0.0,1.0)
		var w := lerpf(segment.ra,segment.rb,t)
		var l := p.distance_to(q)
		if l - w < tube:
			tube = l - w
			radius = w
			lateral = l
			arch = lerpf(segment.ha,segment.hb,t)
			roof = segment.full
	if closest < -22.0 or (closest > 32.0 and (tube > 19.0 or not roof)): return
	var front := smoothstep(-0.15,0.82,(p-Vector2(room.center)).normalized().y)
	var broad := stone.get_noise_2d(p.x*0.47,p.y*0.47)
	var top := lerpf(room.height*(1.0+0.29*broad),5.0+2.0*broad,front)
	var jamb := 1.0 - smoothstep(0.0,16.0,tube)
	top = maxf(top,(arch+9.0)*jamb*(1.0-front*0.76))
	var wall := 15.0+5.0*broad-6.0*front
	for y in range(1,size.y-1):
		var h := BASE + STEP*y
		if h < -5.0 or h > maxf(top+11.0,arch+22.0): continue
		var noise := stone.get_noise_3d(p.x,h,p.y)
		var face := smoothstep(0.015,0.36,1.0+cells.get_noise_3d(p.x,h*1.52,p.y))
		var block := ((face-0.4)*5.8 + noise*5.0)*(1.0-0.54*front)
		var lip := smoothstep(0.45,0.94,h/maxf(top,1.0))*(1.0-front)
		var inside := closest + (block + 7.0*lip)*smoothstep(1.0,13.0,h)
		var rim := _blend(wall-closest + block*0.63,top-h + block*0.78,7.0)
		var tunnel := (Vector2(lateral/radius,maxf(h,0.0)/arch).length()-1.0)*radius
		tunnel += block * 0.28 * smoothstep(3.0,arch,h) * (1.0-jamb*0.55)
		var shell := rim
		if roof: shell = -_blend(-rim,tunnel-5.0-block*0.26,5.0)
		var void_edge := _blend(inside,tunnel,5.0)
		field[base+y*size.x] = minf(h+4.0,_blend(shell,void_edge,3.8))

# Surface nets: cada cel·la travessada aporta un sol vèrtex compartit.
func _surface() -> ArrayMesh:
	var stride := size.x * size.y
	var offsets := [0,1,size.x,size.x+1,stride,stride+1,stride+size.x,stride+size.x+1]
	var ids := PackedInt32Array()
	ids.resize(field.size())
	ids.fill(-1)
	var vertices := PackedVector3Array()
	var weights := PackedVector2Array()
	var indices := PackedInt32Array()
	var values := PackedFloat32Array()
	values.resize(8)
	for z in size.z-1:
		for y in size.y-1:
			for x in size.x-1:
				var k := x+y*size.x+z*stride
				var solid := field[k] > 0.0
				if solid == (field[k+1]>0.0) and solid == (field[k+size.x]>0.0) and solid == (field[k+stride]>0.0) and solid == (field[k+stride+1]>0.0) and solid == (field[k+size.x+1]>0.0) and solid == (field[k+stride+size.x]>0.0) and solid == (field[k+stride+size.x+1]>0.0): continue
				for j in 8: values[j] = field[k+offsets[j]]
				var pos := Vector3.ZERO
				var count := 0
				for j in range(0,24,2):
					var a: int = EDGES[j]
					var b: int = EDGES[j+1]
					if (values[a]>0.0) == (values[b]>0.0): continue
					pos += CORNERS[a].lerp(CORNERS[b],values[a]/(values[a]-values[b]))
					count += 1
				pos = (pos/count).lerp(Vector3.ONE*0.5,0.07)
				pos = Vector3(origin.x,BASE,origin.y) + (Vector3(x,y,z)+pos)*STEP
				ids[k] = vertices.size()
				vertices.append(pos)
				var face := smoothstep(0.015,0.36,1.0+cells.get_noise_3d(pos.x,pos.y*1.52,pos.z))
				weights.append(Vector2(face-0.44,0.0))
				if solid != (values[1]>0.0): _quad(indices,ids,k,size.x,stride,solid)
				if solid != (values[2]>0.0): _quad(indices,ids,k,stride,1,solid)
				if solid != (values[4]>0.0): _quad(indices,ids,k,1,size.x,solid)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV2] = weights
	arrays[Mesh.ARRAY_INDEX] = indices
	var st := SurfaceTool.new()
	st.create_from_arrays(arrays)
	st.generate_normals()
	var mesh := st.commit()
	print("VOLUME grid=",size," vertices=",vertices.size()," triangles=",indices.size()/3)
	return mesh

func _quad(indices: PackedInt32Array, ids: PackedInt32Array, k: int, u: int, v: int, solid: bool) -> void:
	var a := ids[k]
	var b := ids[k-u] if solid else ids[k-v]
	var c := ids[k-u-v]
	var d := ids[k-v] if solid else ids[k-u]
	assert(mini(b,mini(c,d)) >= 0)
	indices.append_array(PackedInt32Array([a,d,c,a,c,b]))
