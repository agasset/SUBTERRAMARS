extends RefCounted
## Seeded radial chamber. A portal replaces the wall band with an arch lintel.
## Portal profiles are world-local coordinates, available to the next gallery generator.
static func build(seed_value: int, radius: float, wall_height: float, thickness: float, roughness: float, mouth_count: int, mouth_width: float, mouth_height: float, rotation: float, roof: bool, cut_front: bool, overrides: Dictionary = {}) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var phase := Vector3(rng.randf_range(0, TAU), rng.randf_range(0, TAU), rng.randf_range(0, TAU))
	var portals: Array[Dictionary] = []
	var count: int = clampi(mouth_count, 0, 8)
	for i in range(count):
		var a: float = rotation + TAU * float(i) / float(count)
		var r: float = _radius(a, radius, roughness, phase)
		var width: float = clampf(float(overrides.get(i, {}).get("width", mouth_width)) * rng.randf_range(0.85, 1.15), 0.6, radius * 0.48)
		var height: float = clampf(float(overrides.get(i, {}).get("height", mouth_height)) * rng.randf_range(0.9, 1.1), 0.6, wall_height * 0.85)
		var half_angle: float = atan(width * 0.5 / r)
		var outward := Vector3(cos(a), 0, sin(a))
		var lateral := Vector3(-sin(a), 0, cos(a))
		portals.append({"angle": a, "half_angle": half_angle, "width": width, "height": height, "center": outward * r, "outward": outward, "lateral": lateral, "outer_center": outward * (r + thickness), "inner_profile": PackedVector3Array(), "outer_profile": PackedVector3Array()})
	# Split ring at every portal edge; sample each arch in its own local frame.
	var angles: Array[float] = []
	for i in range(160):
		var a: float = TAU * float(i) / 160.0
		var inside := false
		for p in portals:
			if absf(wrapf(a - float(p.angle), -PI, PI)) < float(p.half_angle) + 0.00001: inside = true
		if not inside: angles.append(a)
	for p in portals:
		for j in range(25):
			var x: float = -cos(PI * float(j) / 24.0) * float(p.width) * 0.5
			var a: float = float(p.angle) + atan(x / Vector3(p.center).length())
			angles.append(fposmod(a, TAU))
			var y: float = float(p.height) * sin(PI * float(j) / 24.0)
			var inner_profile: PackedVector3Array = p.inner_profile
			inner_profile.append(Vector3(p.center) + Vector3(p.lateral) * x + Vector3.UP * y)
			p.inner_profile = inner_profile
			var outer_profile: PackedVector3Array = p.outer_profile
			outer_profile.append(Vector3(p.outer_center) + Vector3(p.lateral) * x + Vector3.UP * y)
			p.outer_profile = outer_profile
	angles.sort()
	var sections: Array[Dictionary] = []
	for a in angles:
		var outward := Vector3(cos(a), 0, sin(a))
		var inner: Vector3 = outward * _radius(a, radius, roughness, phase)
		var outer: Vector3 = inner + outward * thickness
		var sill: float = 0.0
		var portal_id: int = -1
		for i in range(portals.size()):
			var p: Dictionary = portals[i]
			var delta: float = wrapf(a - float(p.angle), -PI, PI)
			if absf(delta) > float(p.half_angle) + 0.00001: continue
			var x: float = clampf(tan(delta) * Vector3(p.center).length(), -float(p.width)*0.5, float(p.width)*0.5)
			inner = Vector3(p.center) + Vector3(p.lateral) * x
			outer = Vector3(p.outer_center) + Vector3(p.lateral) * x
			sill = float(p.height) * sqrt(maxf(0.0, 1.0 - pow(x / (float(p.width)*0.5), 2)))
			portal_id = i
			break
		sections.append({"inner": inner, "outer": outer, "sill": sill, "portal": portal_id})
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(sections.size()):
		var a: Dictionary = sections[i]
		var b: Dictionary = sections[(i+1)%sections.size()]
		var ia: Vector3 = a.inner
		var ib: Vector3 = b.inner
		var oa: Vector3 = a.outer
		var ob: Vector3 = b.outer
		var top: Vector3 = Vector3.UP * wall_height
		var sa: Vector3 = Vector3.UP * float(a.sill)
		var sb: Vector3 = Vector3.UP * float(b.sill)
		_tri(st, Vector3.ZERO, ia, ib, Vector3.UP)
		if cut_front and (ia.z + ib.z) > radius * 0.35: continue
		_quad(st, ia+sa, ib+sb, ib+top, ia+top, -(ia+ib).normalized())
		_quad(st, oa+sa, oa+top, ob+top, ob+sb, (oa+ob).normalized())
		_quad(st, ia+top, ib+top, ob+top, oa+top, Vector3.UP)
		_quad(st, ia, oa, ob, ib, Vector3.UP)
		if int(a.portal) >= 0 and a.portal == b.portal:
			_quad(st, ia+sa, oa+sa, ob+sb, ib+sb, Vector3.DOWN)
		if roof: _tri(st, top, ia+top, ib+top, Vector3.UP)
	return {"mesh": st.commit(), "portals": portals, "sections": sections}

static func _radius(a: float, radius: float, roughness: float, phase: Vector3) -> float:
	return radius * (1.0 + roughness * (0.50*sin(a*3.0+phase.x)+0.30*cos(a*5.0+phase.y)+0.20*sin(a*9.0+phase.z)))

static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3) -> void:
	_tri(st,a,b,c,normal)
	_tri(st,a,c,d,normal)

static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, desired: Vector3) -> void:
	var n: Vector3 = (c-a).cross(b-a)
	if n.length_squared() < 0.00000001: return
	var v: Array[Vector3] = [a,b,c]
	if n.dot(desired) < 0.0:
		v = [a,c,b]
		n = -n
	n = n.normalized()
	for p in v:
		st.set_normal(n)
		st.set_uv(Vector2(p.x + p.z*0.37, p.y + p.z*0.73)*0.55)
		st.add_vertex(p)
