extends RefCounted
## Stable positions on the logical gallery; installation never reveals a route.
const SECONDS := 0.65
static func sites(points: PackedVector2Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if points.size()<2: return result
	var lengths := PackedFloat32Array([0.0])
	for i in range(1,points.size()): lengths.append(lengths[-1]+points[i-1].distance_to(points[i]))
	var total := lengths[-1]
	var margin := minf(108.0,total*0.30)
	if total<24.0: return result
	var count := maxi(1,floori((total-margin*2.0)/88.0)+1)
	for i in range(count):
		var distance := total*0.5 if count==1 else lerpf(margin,total-margin,float(i)/(count-1))
		for j in range(points.size()-1):
			if distance>lengths[j+1]: continue
			var direction := points[j].direction_to(points[j+1])
			result.append({"index":i,"position":points[j]+direction*(distance-lengths[j]),"direction":direction})
			break
	return result

static func first_stop(start: Vector2, finish: Vector2, lamps: Array[Dictionary], installed: Dictionary, lateral_reach: float = 6.0) -> Dictionary:
	var best := {}
	var nearest := INF
	for lamp in lamps:
		if installed.has(lamp.index): continue
		var direction: Vector2 = lamp.direction
		var before := (start-Vector2(lamp.position)).dot(direction)
		var after := (finish-Vector2(lamp.position)).dot(direction)
		if before*after>0.0 and minf(absf(before),absf(after))>1.0: continue
		var fraction := clampf(-before/(after-before),0.0,1.0) if absf(after-before)>0.001 else 0.0
		var on_step := start.lerp(finish,fraction)
		if on_step.distance_to(lamp.position)>lateral_reach: continue
		var distance := start.distance_squared_to(on_step)
		if distance<nearest:
			nearest=distance
			best=lamp.duplicate()
			best["stop"]=on_step
	return best
