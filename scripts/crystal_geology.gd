extends RefCounted
## Presentation-only angular bedding; preserve exact floor/portal contract.
static func shape(source: Dictionary, detail_seed: int) -> Dictionary:
	var data:=source.duplicate(true)
	data["crystal_geometry"]=true
	var distance:=0.0
	for i in range(data.inner.size()):
		if i>0: distance+=Vector2(data.inner[i]).distance_to(data.inner[i-1])
		var protected:=false
		for socket in data.sockets:
			if Vector2(data.inner[i]).distance_to(socket.center)<float(socket.width)*1.4+float(data.wall_thickness): protected=true
		if protected: continue
		var slab:=distance/38.0
		var band:=floori(slab)
		var a:=float(posmod(hash([detail_seed,band]),997))/997.0
		var b:=float(posmod(hash([detail_seed,band+1]),997))/997.0
		var relief: float=lerpf(a,b,slab-band)*14.0-7.0
		data.heights[i]=maxf(data.lower[i]+data.wall_thickness+3.0,data.heights[i]+relief)
		data.outer_heights[i]=maxf(data.heights[i],data.outer_heights[i]+relief)
	return data
static func formations(existing: Array) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	for i in range(existing.size()):
		if i%2==1: continue
		var stone: Dictionary=existing[i].duplicate(true)
		stone["crystal_prism"]=true
		stone["length"]=float(stone.length)*0.72
		stone["radius"]=float(stone.radius)*0.85
		stone["oxide_root"]=false
		result.append(stone)
	return result
static func prism(surface: SurfaceTool, stone: Dictionary) -> void:
	var root: Vector3=stone.root
	var tangent:=Vector3(stone.tangent.x,0,stone.tangent.y)
	var inward:=Vector3(stone.inward.x,0,stone.inward.y)
	var rings: Array[PackedVector3Array]=[]
	for layer in range(3):
		var depth: float=[0.0,0.78,1.0][layer]
		var width: float=[1.15,0.92,0.05][layer]
		var growth: Vector3=stone.get("growth",Vector3.DOWN)
		var center:=root+growth*float(stone.length)*depth+inward*float(stone.radius)*depth*0.25
		var ring:=PackedVector3Array()
		for i in range(6):
			var angle:=TAU*float(i)/6.0+float(stone.phase)
			ring.append(center+(tangent*cos(angle)+inward*sin(angle))*float(stone.radius)*width)
		rings.append(ring)
	for layer in range(2):
		for i in range(6):
			var j: int=(i+1)%6
			var normal: Vector3=(rings[layer][j]-rings[layer][i]).cross(rings[layer+1][i]-rings[layer][i]).normalized()
			for p in [rings[layer][i],rings[layer][j],rings[layer+1][j],rings[layer][i],rings[layer+1][j],rings[layer+1][i]]:
				surface.set_normal(normal)
				surface.set_color(Color(0.78,0.93,1.0))
				surface.set_uv(Vector2(0.6,0))
				surface.add_vertex(p)

static func wall_clusters(data: Dictionary, detail_seed: int) -> Array[Dictionary]:
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash([detail_seed,"wall_geodes_v1"])
	var result: Array[Dictionary]=[]
	var anchors: Array[Vector2]=[]
	for i in range(data.inner.size()):
		var point: Vector2=data.inner[i]
		var inward: Vector2=(point-Vector2(data.outer[i])).normalized()
		if inward.y<0.25: continue
		var protected:=false
		for socket in data.sockets:
			if point.distance_to(socket.center)<float(socket.width)*1.6+float(data.wall_thickness): protected=true
		for anchor in anchors:
			if point.distance_to(anchor)<40.0: protected=true
		if protected or anchors.size()>=5: continue
		var floor: float=data.lower[i]
		var top: float=data.heights[i]
		if top-floor<24.0: continue
		anchors.append(point)
		var tangent:=Vector2(inward.y,-inward.x)
		for member in range(3):
			var offset:=float(member-1)*3.0
			# Root begins inside the wall, making the prism grow through the
			# rock face instead of floating as a free-standing floor sprite.
			var position:=point-inward*0.8+tangent*offset
			var root:=Vector3(position.x,lerpf(floor,top,0.48)+float(member%2)*2.0,position.y)
			result.append({"root":root,"inward":inward,"tangent":tangent,"radius":rng.randf_range(1.8,2.8),"length":rng.randf_range(7.0,12.0),"phase":rng.randf_range(0,TAU),"crystal_prism":true,"growth":Vector3(inward.x,0.55,inward.y).normalized(),"floor":floor,"near":false})
	return result
