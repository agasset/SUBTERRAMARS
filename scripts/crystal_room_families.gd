extends RefCounted
## Isolated preview generation. Exact portal neighborhoods remain fixed.
const NAMES := ["Cambra de fractura","Geoda ampla","Cambra allargada amb entrants"]
static func contour(original: PackedVector2Array, center: Vector2, family: int, detail_seed: int, mouths: Array, reserved: Array, strength: float = 1.0) -> PackedVector2Array:
	var lengths:=PackedFloat32Array([0.0])
	for i in range(original.size()): lengths.append(lengths[-1]+original[i].distance_to(original[(i+1)%original.size()]))
	var samples:=PackedVector2Array()
	var count: int=[9,12,10][family]
	for i in range(count): samples.append(sample(original,lengths,lengths[-1]*float(i)/count))
	var result:=PackedVector2Array()
	var angle:=float(posmod(detail_seed,97))/97.0*PI
	var axis:=Vector2(cos(angle),sin(angle))
	for i in range(original.size()):
		var p:=original[i]
		var t:=lengths[i]/lengths[-1]*count
		var slot:=floori(t)
		var straight:=samples[slot%count].lerp(samples[(slot+1)%count],t-slot)
		var target:=straight
		if family==1: target=straight*1.35
		if family==2:
			target+=axis*straight.dot(axis)*0.55
			var across:=axis.orthogonal()
			target-=across*straight.dot(across)*0.25
			if slot%4==1: target*=0.78
		var weight:=strength
		# Use the strongest local constraint, rather than multiplying overlapping
		# falloffs until almost the whole room becomes unchanged.
		for mouth in mouths: weight=minf(weight,strength*smoothstep(float(mouth.width)*1.4,float(mouth.width)*1.8,p.distance_to(Vector2(mouth.position)-center)))
		for point in reserved: weight=minf(weight,strength*smoothstep(18.0,32.0,(p+center).distance_to(point)))
		result.append(p.lerp(target,weight))
	return result
static func sample(points: PackedVector2Array, lengths: PackedFloat32Array, distance: float) -> Vector2:
	for i in range(points.size()):
		if distance<=lengths[i+1]: return points[i].lerp(points[(i+1)%points.size()],(distance-lengths[i])/maxf(0.001,lengths[i+1]-lengths[i]))
	return points[0]
