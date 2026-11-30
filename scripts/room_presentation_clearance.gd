extends RefCounted
## Presentation-only height limit. No floor/portal vertices, world positions,
## navigation or discovered state are modified, including in older saves.
const ISO:=0.57
const LIFT:=0.8216446921
const GAP:=6.0
static func fit(data: Dictionary, origin: Vector2, caves: Array) -> Dictionary:
	var neighbors: Array=[]
	var reach: float=float(data.get("render_height",data.height))*LIFT/ISO+40.0
	var bounds:=Rect2(origin+data.inner[0],Vector2.ZERO)
	for point in data.inner: bounds=bounds.expand(origin+point)
	for cave in caves:
		if Vector2(cave.position).is_equal_approx(origin): continue
		var other:=Rect2(cave.position+cave.contour[0],Vector2.ZERO)
		for point in cave.contour: other=other.expand(cave.position+point)
		if other.end.x<bounds.position.x-30 or other.position.x>bounds.end.x+30: continue
		if other.end.y<bounds.position.y-reach or other.position.y>bounds.end.y: continue
		neighbors.append({"cave":cave,"bounds":other})
	if neighbors.is_empty(): return data
	var heights: PackedFloat32Array=data.heights.duplicate()
	var crowns: PackedFloat32Array=data.get("outer_heights",data.heights).duplicate()
	var changed:=false
	for i in range(heights.size()):
		var limit:=INF
		for local in [data.inner[i],data.outer[i]]:
			var point: Vector2=origin+local
			for entry in neighbors:
				var rect: Rect2=entry.bounds
				if point.x<rect.position.x or point.x>rect.end.x or point.y<rect.position.y: continue
				var cave: Dictionary=entry.cave
				var bottom: float=-INF
				for edge in range(cave.contour.size()):
					var a: Vector2=cave.position+cave.contour[edge]
					var b: Vector2=cave.position+cave.contour[(edge+1)%cave.contour.size()]
					if absf(a.x-b.x)<0.00001 or point.x<minf(a.x,b.x) or point.x>maxf(a.x,b.x): continue
					bottom=maxf(bottom,lerpf(a.y,b.y,(point.x-a.x)/(b.x-a.x)))
				if not is_finite(bottom) or bottom>point.y: continue
				limit=minf(limit,((point.y-bottom)*ISO-GAP)/LIFT)
		var floor_height: float=float(data.lower[i])+float(data.wall_thickness)
		var cap:=maxf(floor_height,limit)
		if crowns[i]>cap or heights[i]>cap: changed=true
		heights[i]=minf(heights[i],cap)
		crowns[i]=maxf(heights[i],minf(crowns[i],cap))
	if not changed: return data
	# Ease adjacent sections down toward a constrained crown; never lift a
	# constrained section back into the neighbour's protected footprint.
	for iteration in range(3):
		var h:=heights.duplicate()
		var c:=crowns.duplicate()
		for i in range(heights.size()):
			var previous: int=posmod(i-1,heights.size())
			var next: int=(i+1)%heights.size()
			var minimum: float=float(data.lower[i])+float(data.wall_thickness)
			h[i]=maxf(minimum,minf(heights[i],(heights[previous]+heights[i]*2.0+heights[next])*0.25))
			c[i]=maxf(h[i],minf(crowns[i],(crowns[previous]+crowns[i]*2.0+crowns[next])*0.25))
		heights=h
		crowns=c
	var result:=data.duplicate(false)
	result["heights"]=heights
	result["outer_heights"]=crowns
	result["render_height"]=maxf(Array(heights).max(),Array(crowns).max())
	result["neighbor_height_fit"]=true
	return result
