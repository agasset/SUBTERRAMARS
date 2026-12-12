extends RefCounted
## One continuous authoring solid, rendered into the 2D world.
## Coordinates are in the shared displayed ground plane, never screen pixels.

static func _at_distance(contour: PackedVector2Array, lengths: PackedFloat32Array, distance: float) -> Vector2:
	var s := fposmod(distance, lengths[lengths.size() - 1])
	for i in range(contour.size()):
		if s <= lengths[i + 1]:
			return contour[i].lerp(contour[(i + 1) % contour.size()], (s - lengths[i]) / maxf(0.001, lengths[i + 1] - lengths[i]))
	return contour[0]

static func opening_recipe(shape_seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = shape_seed
	return {"height":rng.randf_range(0.54,0.84),"power":rng.randf_range(1.25,4.0),"roundness":rng.randf_range(0.30,0.95),"skew":rng.randf_range(-0.32,0.32),"phase":rng.randf_range(0,TAU),"frequency":rng.randf_range(3.0,7.0),"roughness":rng.randf_range(0.06,0.12),"notch":rng.randf_range(-0.6,0.6),"notch_depth":rng.randf_range(0.04,0.14)}

static func opening_height(x: float, width: float, center: Vector2, shape_seed: int = 0) -> float:
	return _opening_sample(x,width,opening_recipe(hash([center,shape_seed,"mouth_shape_v2"])))

static func _opening_sample(x: float, width: float, recipe: Dictionary) -> float:
	var u := clampf(2.0*x/width,-1.0,1.0)
	var v := clampf(u+float(recipe.skew)*(1.0-u*u),-1.0,1.0)
	var vault := pow(maxf(0.0,1.0-pow(absf(v),recipe.power)),recipe.roundness)
	var lobes := 1.0+float(recipe.roughness)*sin(u*float(recipe.frequency)+float(recipe.phase))
	var notch := float(recipe.notch_depth)*exp(-pow((u-float(recipe.notch))*5.0,2.0))
	# Bound the rocky silhouette while retaining exact feet and a clear throat.
	return width*minf(0.92,maxf(0.0,float(recipe.height)*vault*(lobes-notch)))

static func geometry(contour: PackedVector2Array, center: Vector2, outward: Vector2, width: float, reach: float = -1.0, wall_thickness: float = -1.0, shape_seed: int = 0) -> Dictionary:
	var axis := outward.normalized()
	var across := Vector2(axis.y, -axis.x)
	var lengths := PackedFloat32Array([0.0])
	var nearest := INF
	var socket_distance := 0.0
	for i in range(contour.size()):
		var a := contour[i]
		var b := contour[(i + 1) % contour.size()]
		var closest := Geometry2D.get_closest_point_to_segment(center, a, b)
		if closest.distance_squared_to(center) < nearest:
			nearest = closest.distance_squared_to(center)
			socket_distance = lengths[i] + a.distance_to(closest)
		lengths.append(lengths[i] + a.distance_to(b))
	var tangent := _at_distance(contour, lengths, socket_distance + 1.0) - _at_distance(contour, lengths, socket_distance - 1.0)
	var order := 1.0 if tangent.dot(across) >= 0.0 else -1.0
	var signed_area := 0.0
	for i in range(contour.size()): signed_area += contour[i].cross(contour[(i+1)%contour.size()])
	var winding := 1.0 if signed_area > 0.0 else -1.0
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var lower := PackedFloat32Array()
	var recipe := opening_recipe(hash([center,shape_seed,"mouth_shape_v2"]))
	var thickness := width * 0.22 if wall_thickness < 0.0 else wall_thickness
	if reach < 0.0: reach = width * 1.45
	# Two short wings follow the room profile. The transition occupies only
	# the last shoulder, connecting to the exact same feet as the aperture.
	for side: float in [-1.0, 1.0]:
		if side > 0.0:
			# Opening: its underside is an arch, not a floor-to-ceiling cut.
			for i in range(33):
				var x := -width * 0.5 + width * float(i) / 32.0
				outer.append(center + across * x)
				inner.append(center + across * x - axis * thickness)
				lower.append(_opening_sample(x,width,recipe))
		for i in range(17):
			var t := 1.0 - float(i) / 16.0 if side < 0.0 else float(i) / 16.0
			var distance := lerpf(width * 0.5, reach, t) * side * order
			var profile := _at_distance(contour, lengths, socket_distance + distance)
			var landing := center + across * side * lerpf(width * 0.5, reach, t)
			var p := landing.lerp(profile, smoothstep(0.0, 0.5, t))
			var normal_span := maxf(6.0, thickness * 1.5)
			var local_tangent := _at_distance(contour, lengths, socket_distance + distance + order * normal_span) - _at_distance(contour, lengths, socket_distance + distance - order * normal_span)
			# Winding determines the interior even when a concave shoulder
			# turns away from the gallery. Comparing to its axis flips normals.
			var inward := Vector2(local_tangent.y, -local_tangent.x).normalized() * -winding * order
			inward = (-axis).lerp(inward, smoothstep(0.0, 0.5, t)).normalized()
			outer.append(p)
			inner.append(p + inward * thickness)
			lower.append(0.0)
	return {"outer": outer, "inner": inner, "lower": lower, "height": width * 0.98, "width": width, "center": center, "axis": axis, "across": across, "distance": socket_distance, "order": order}

static func _inward(contour: PackedVector2Array, lengths: PackedFloat32Array, s: float, winding: float) -> Vector2:
	# The organic floor has small jagged steps. Extruding their individual
	# normals produces alternating inward sheets, especially in small rooms.
	var tangent := (_at_distance(contour, lengths, s + 7.5) - _at_distance(contour, lengths, s - 7.5)).normalized()
	return Vector2(-tangent.y, tangent.x) * winding

static func room_geometry(contour: PackedVector2Array, sockets: Array, thickness: float, detail_seed: int = 27112026) -> Dictionary:
	if contour.size() < 3: return {}
	var lengths := PackedFloat32Array([0.0])
	var area := 0.0
	for i in range(contour.size()):
		lengths.append(lengths[i] + contour[i].distance_to(contour[(i + 1) % contour.size()]))
		area += contour[i].cross(contour[(i + 1) % contour.size()])
	var winding := 1.0 if area > 0.0 else -1.0
	var perimeter := lengths[lengths.size() - 1]
	if sockets.is_empty():
		# Undiscovered exits must remain solid rock, not a rendering error or
		# an automatically revealed hole. Use the same shell without portals.
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		var lower := PackedFloat32Array()
		var heights := PackedFloat32Array()
		for i in range(contour.size()):
			inner.append(contour[i])
			outer.append(contour[i]-_inward(contour,lengths,lengths[i],winding)*thickness)
			lower.append(0.0)
			heights.append(24.0)
		var sealed := {"outer":outer,"inner":inner,"lower":lower,"heights":heights,"height":24.0,"width":24.0,"closed":true,"textured":true,"portal_count":0,"wall_thickness":thickness,"sockets":sockets,"opening_detail_seed":detail_seed,"stalactites":[],"contact":{}}
		sealed["roof"]=roof_geometry(sealed,thickness,detail_seed)
		sealed.contact=ground_contact(sealed,sockets,thickness,detail_seed)
		return sealed
	var portals: Array[Dictionary] = []
	var height := 0.0
	for socket in sockets:
		var mouth_seed := hash([detail_seed,socket.get("corridor_id",socket.center),"mouth"])
		var part := geometry(contour, socket.center, socket.direction, socket.width, -1.0, thickness,mouth_seed)
		part["shape_seed"] = mouth_seed
		portals.append(part)
		height = maxf(height, part.height)
	portals.sort_custom(func(a, b): return a.distance < b.distance)
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var lower := PackedFloat32Array()
	var heights := PackedFloat32Array()
	for i in range(portals.size()):
		var portal: Dictionary = portals[i]
		var previous: Dictionary = portals[posmod(i - 1, portals.size())]
		var next: Dictionary = portals[(i + 1) % portals.size()]
		var gap_before := fposmod(portal.distance - previous.distance, perimeter)
		var gap_after := fposmod(next.distance - portal.distance, perimeter)
		var reach := minf(portal.width * 1.45, minf(gap_before, gap_after) * 0.45)
		if portals.size() == 1: reach = portal.width * 1.45
		if reach < portal.width * 0.55:
			push_error("Room wall: entrances too close for non-overlapping shoulders")
			return {}
		var mouth_seed: int = portal.shape_seed
		portal = geometry(contour, portal.center, portal.axis, portal.width, reach, thickness,mouth_seed)
		portal["shape_seed"] = mouth_seed
		portal["reach"] = reach
		portals[i] = portal
	# Stitch each portal and the following untouched contour span in one ring.
	for i in range(portals.size()):
		var portal: Dictionary = portals[i]
		var po: PackedVector2Array = portal.outer.duplicate()
		var pi: PackedVector2Array = portal.inner.duplicate()
		var pl: PackedFloat32Array = portal.lower.duplicate()
		if portal.order < 0.0:
			po.reverse()
			pi.reverse()
			pl.reverse()
		for j in range(po.size()):
			# Shared inward normal at each splice, including the closing seam.
			if j == 0 or j == po.size() - 1:
				var s: float = portal.distance + (-portal.reach if j == 0 else portal.reach)
				pi[j] = po[j] + _inward(contour, lengths, s, winding) * thickness
			outer.append(po[j])
			inner.append(pi[j])
			lower.append(pl[j])
			var weight := 1.0 - smoothstep(portal.width * 0.55, portal.reach, po[j].distance_to(portal.center))
			var base := lerpf(3.0, height, smoothstep(-0.35, 0.35, (pi[j] - po[j]).normalized().y))
			heights.append(maxf(base, maxf(portal.height * weight, pl[j] + thickness)))
		var next: Dictionary = portals[(i + 1) % portals.size()]
		var start: float = portal.distance + portal.reach
		var finish: float = next.distance - next.reach
		if i == portals.size() - 1: finish += perimeter
		var steps := maxi(1, ceili((finish - start) / 3.0))
		for j in range(1, steps):
			var s := lerpf(start, finish, float(j) / float(steps))
			var p := _at_distance(contour, lengths, s)
			var inward := _inward(contour, lengths, s, winding)
			outer.append(p)
			inner.append(p + inward * thickness)
			lower.append(0.0)
			heights.append(lerpf(3.0, height, smoothstep(-0.35, 0.35, inward.y)))
	# Filter sub-wall-scale folds before giving the ring height. Aperture
	# samples (including the feet) remain exact; only solid shoulders relax.
	for iteration in range(12):
		var next_inner := inner.duplicate()
		var next_outer := outer.duplicate()
		for i in range(inner.size()):
			var before := posmod(i-1,inner.size())
			var after := (i+1)%inner.size()
			if lower[i] > 0.0 or lower[before] > 0.0 or lower[after] > 0.0: continue
			next_inner[i] = inner[i].lerp((inner[before]+inner[after])*0.5,0.6)
			next_outer[i] = outer[i].lerp((outer[before]+outer[after])*0.5,0.6)
		inner = next_inner
		outer = next_outer
	var data := {"outer": outer, "inner": inner, "lower": lower, "heights": heights, "height": height, "width": height, "closed": true, "textured": true, "portal_count": portals.size(), "wall_thickness": thickness, "sockets": sockets}
	data["roof"] = roof_geometry(data, thickness, detail_seed)
	data["opening_detail_seed"] = detail_seed
	data["stalactites"] = stalactites(data, detail_seed)
	data["contact"] = ground_contact(data, sockets, thickness, detail_seed)
	data.contact["mouth_rocks"] = mouth_rocks(sockets, thickness, detail_seed)
	var growing: Array[Dictionary] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([detail_seed, "stalagmites_v1"])
	for stone in data.contact.stones:
		if growing.size() >= 32: break
		if stone.radius < 1.0 or rng.randf() > 0.25: continue
		var inward := Vector2(0, -1) if stone.near else Vector2(0, 1)
		growing.append({"root": Vector3(stone.center.x, -0.1, stone.center.y), "inward": inward, "tangent": Vector2(inward.y, -inward.x), "radius": stone.radius * 1.1, "length": height * rng.randf_range(0.10, 0.23), "lean": rng.randf_range(-0.2, 0.2), "phase": stone.phase, "tint": stone.tint, "near": stone.near, "up": true})
	data["stalagmites"] = growing
	return data

static func gallery_geometry(left: PackedVector2Array, right: PackedVector2Array, thickness: float, end_height_a: float, end_height_b: float) -> Dictionary:
	if left.size() < 2 or left.size() != right.size(): return {}
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var lower := PackedFloat32Array()
	var heights := PackedFloat32Array()
	var lengths := PackedFloat32Array([0.0])
	for i in range(1, left.size()): lengths.append(lengths[-1] + ((left[i] + right[i]) * 0.5).distance_to((left[i - 1] + right[i - 1]) * 0.5))
	for side in range(2):
		for i in range(left.size()):
			var p := left[i] if side == 0 else right[i]
			var inward := ((right[i] - left[i]) if side == 0 else (left[i] - right[i])).normalized()
			inner.append(p)
			outer.append(p - inward * thickness)
			lower.append(0.0)
			var h := lerpf(2.8, 13.0, smoothstep(-0.3, 0.3, inward.y))
			var start_weight := 1.0 - smoothstep(0.0, end_height_a, lengths[i])
			var end_weight := 1.0 - smoothstep(0.0, end_height_b, lengths[-1] - lengths[i])
			heights.append(maxf(h, maxf(end_height_a * start_weight, end_height_b * end_weight)))
	return {"outer": outer, "inner": inner, "lower": lower, "heights": heights, "height": maxf(end_height_a, end_height_b), "width": 40.0, "closed": false, "textured": true, "breaks": PackedInt32Array([left.size() - 1])}

static func clean_presentation(data: Dictionary) -> Dictionary:
	# Keep the accepted aperture/wall solid. Rejected experimental details
	# stay available for isolated work, but are absent from this comparison.
	var result := data.duplicate(true)
	result["clean"] = true
	result["roof"] = []
	result["stalactites"] = []
	result["stalagmites"] = []
	if result.has("contact"):
		result.contact["draw_talus"] = false
		result.contact["mouth_rocks"] = []
	return result

static func widen_outward(data: Dictionary, extra_depth: float, detail_seed: int) -> Dictionary:
	# Preserve the accepted inner face, arch profile and socket coordinates.
	# Only the exterior mass and its crown grow away from the playable room.
	var result := data.duplicate(true)
	var phase := float(posmod(detail_seed, 997)) * 0.01
	var depth := extra_depth
	for attempt in range(6):
		var expanded := PackedVector2Array()
		for i in range(data.outer.size()):
			var p: Vector2 = data.outer[i]
			var normal: Vector2 = (p - data.inner[i]).normalized()
			var amount := depth * (0.92 + 0.08 * sin(p.x * 0.06 + p.y * 0.08 + phase))
			expanded.append(p + normal * amount)
		if not Geometry2D.triangulate_polygon(expanded).is_empty():
			result["outer"] = expanded
			result["outer_depth"] = depth
			var crowns := PackedFloat32Array()
			var render_height: float = data.height
			for i in range(expanded.size()):
				var amount: float = expanded[i].distance_to(data.outer[i])
				var h: float = data.heights[i] + amount * 0.18
				crowns.append(h)
				render_height = maxf(render_height, h)
			result["outer_heights"] = crowns
			result["render_height"] = render_height
			return result
		depth *= 0.6 # Bound narrow concavities instead of creating crossed faces.
	result["outer_depth"] = 0.0
	return result

static func enlarge_rear_walls(data: Dictionary) -> Dictionary:
	var result := data.duplicate(true)
	var outer: PackedVector2Array = data.outer.duplicate()
	var heights: PackedFloat32Array = data.heights.duplicate()
	var crowns: PackedFloat32Array = data.get("outer_heights",data.heights).duplicate()
	var maximum := float(data.get("render_height",data.height))
	var weights := PackedFloat32Array()
	for i in range(outer.size()):
		var outward: Vector2 = (data.outer[i] - data.inner[i]).normalized()
		var weight := 1.0 - smoothstep(0.0,0.15,outward.y)
		weights.append(weight)
		outer[i] = data.inner[i] + (data.outer[i] - data.inner[i]) * (1.0 + weight)
		heights[i] *= 1.0 + weight
		crowns[i] *= 1.0 + weight
		maximum = maxf(maximum,crowns[i])
	# Dense portal shoulders can flip the offset normal over very short
	# spans. Smooth only the raised crown, keeping the carved opening and
	# the low cutaway front intact, instead of extruding vertical splinters.
	for iteration in range(2):
		var next_heights := heights.duplicate()
		var next_crowns := crowns.duplicate()
		for i in range(outer.size()):
			if weights[i] < 0.01 and not data.get("closed",false): continue
			var total := 0.0
			var h := 0.0
			var crown := 0.0
			for j in range(outer.size()):
				var distance: float = Vector2(data.inner[i]).distance_to(data.inner[j])
				if distance >= 12.0: continue
				var influence := 1.0-distance/12.0
				h += heights[j]*influence
				crown += crowns[j]*influence
				total += influence
			next_heights[i] = maxf(float(data.lower[i])+float(data.get("wall_thickness",2.0)),h/maxf(total,0.001))
			next_crowns[i] = maxf(next_heights[i],crown/maxf(total,0.001))
		heights = next_heights
		crowns = next_crowns
	var extra := 1.0
	for attempt in range(8):
		var candidate: PackedVector2Array = data.outer.duplicate()
		for i in range(outer.size()): candidate[i] = data.outer[i].lerp(outer[i],extra)
		if not Geometry2D.triangulate_polygon(candidate).is_empty():
			result.outer = candidate
			break
		extra *= 0.5
	result["rear_extra_fraction"] = extra
	result.heights = heights
	result.outer_heights = crowns
	result.render_height = maximum
	return result

static func _shell_sample(data: Dictionary, lengths: PackedFloat32Array, distance: float) -> Vector4:
	var s := fposmod(distance,lengths[-1])
	var lo := 0
	var hi := lengths.size()-1
	while hi-lo>1:
		var middle := (lo+hi)>>1
		if lengths[middle]<=s: lo=middle
		else: hi=middle
	var next: int = (lo+1)%data.outer.size()
	var t := (s-lengths[lo])/maxf(0.001,lengths[lo+1]-lengths[lo])
	var point: Vector2 = Vector2(data.outer[lo]).lerp(data.outer[next],t)
	return Vector4(point.x,point.y,lerpf(data.heights[lo],data.heights[next],t),lerpf(data.outer_heights[lo],data.outer_heights[next],t))

static func round_oxide_shoulders(data: Dictionary) -> Dictionary:
	# Relax the exterior by physical distance, not vertex count: mouth
	# profiles have many more samples than the uninterrupted rock contour.
	# Never move the inner passage or its exact opening profile.
	if not data.get("oxide_polish",false) or not data.get("closed",false): return data
	var result := data.duplicate(true)
	var ring: PackedVector2Array = data.outer
	var lengths := PackedFloat32Array([0.0])
	for i in range(ring.size()): lengths.append(lengths[-1]+ring[i].distance_to(ring[(i+1)%ring.size()]))
	var rounded := ring.duplicate()
	var heights: PackedFloat32Array = data.heights.duplicate()
	var crowns: PackedFloat32Array = data.outer_heights.duplicate()
	for i in range(ring.size()):
		var average := Vector2.ZERO
		var average_height := 0.0
		var average_crown := 0.0
		var total := 0.0
		for sample in range(-6,7):
			var weight := 7.0-absf(float(sample))
			var section := _shell_sample(data,lengths,lengths[i]+float(sample)*2.0)
			average += Vector2(section.x,section.y)*weight
			average_height += section.z*weight
			average_crown += section.w*weight
			total += weight
		heights[i]=maxf(float(data.lower[i])+float(data.wall_thickness),lerpf(data.heights[i],average_height/total,0.85))
		crowns[i]=maxf(heights[i],lerpf(data.outer_heights[i],average_crown/total,0.85))
		var offset := (average/total-ring[i])*0.85
		offset=offset.limit_length(6.0)
		var point := ring[i]+offset
		var outward: Vector2 = (ring[i]-data.inner[i]).normalized()
		var minimum := float(data.get("wall_thickness",5.0))
		var depth := (point-Vector2(data.inner[i])).dot(outward)
		if depth<minimum: point += outward*(minimum-depth)
		rounded[i]=point
	# Bound the change in tight concavities; keep the previous valid shell
	# if rounding would cross the contour or uncover the inner aperture.
	for attempt in range(6):
		var candidate := ring.duplicate()
		for i in range(ring.size()): candidate[i]=ring[i].lerp(rounded[i],pow(0.5,attempt))
		if not Geometry2D.triangulate_polygon(candidate).is_empty():
			result.outer=candidate
			break
	result.heights=heights
	result.outer_heights=crowns
	result.render_height=Array(crowns).max()
	return result

static func gallery_ground_contact(data: Dictionary, thickness: float, detail_seed: int) -> Dictionary:
	# Two open side strips, never a ring across the mouths. Width follows
	# the actual floor ribbon, leaving at least its central 64% clear.
	var inner: PackedVector2Array = data.inner
	var outer: PackedVector2Array = data.outer
	var opacity: PackedFloat32Array = data.get("opacity", PackedFloat32Array())
	var count := inner.size() / 2
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([detail_seed, "gallery_ground_contact_v1"])
	var widths := PackedFloat32Array()
	for i in range(inner.size()):
		var other := (i + count) % inner.size()
		var wave := 0.5 + 0.5 * sin(inner[i].x * 0.19 + inner[i].y * 0.12)
		widths.append(minf(inner[i].distance_to(inner[other]) * 0.18, thickness * lerpf(1.0, 1.6, wave)))
	var aprons: Array[Dictionary] = []
	var stones: Array[Dictionary] = []
	for side in range(2):
		var until_next := 0.0
		var side_count := 0
		for step in range(count - 1):
			var i := side * count + step
			var j := i + 1
			var distance := inner[i].distance_to(inner[j])
			if distance < 0.0001: continue
			var ni := (inner[i] - outer[i]).normalized()
			var nj := (inner[j] - outer[j]).normalized()
			var ai := opacity[i] if not opacity.is_empty() else 1.0
			var aj := opacity[j] if not opacity.is_empty() else 1.0
			var points := PackedVector2Array([inner[i] - ni * 0.4, inner[i] + ni * widths[i] * 0.45, inner[i] + ni * widths[i], inner[j] - nj * 0.4, inner[j] + nj * widths[j] * 0.45, inner[j] + nj * widths[j]])
			aprons.append({"points": points, "opacity": PackedFloat32Array([ai, aj]), "near": (ni + nj).y < 0.0})
			var along := until_next
			while along < distance and side_count < 180:
				var t := along / distance
				var width := lerpf(widths[i], widths[j], t)
				var radius := minf(rng.randf_range(0.25, 1.5), width * 0.23)
				if rng.randf() < 0.16: radius = minf(rng.randf_range(1.6, 2.6), width * 0.32)
				var offset := rng.randf_range(0.0, maxf(0.0, width - radius * 1.2))
				var inward := ni.lerp(nj, t).normalized()
				var p := inner[i].lerp(inner[j], t) + inward * offset
				stones.append({"center": p, "radius": radius, "height": radius * rng.randf_range(0.35, 0.8), "phase": rng.randf_range(0.0, TAU), "tint": rng.randf_range(0.85, 1.12), "near": inward.y < 0.0, "opacity": lerpf(ai, aj, t)})
				side_count += 1
				# Broken clusters and occasional larger fragments avoid a bead-like row.
				along += rng.randf_range(2.8, 5.0) if rng.randf() < 0.2 else rng.randf_range(0.8, 2.4)
			until_next = along - distance
	return {"aprons": aprons, "stones": stones, "draw_talus": false, "dust_tint": Color(0.60, 0.56, 0.52)}

static func room_overhang(data: Dictionary, fraction: float) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for i in range(data.inner.size()):
		var inward: Vector2 = (data.inner[i]-data.outer[i]).normalized()
		# Taper the rim before the low front walls; do not bridge a tall
		# ceiling to the cutaway front with a hanging vertical sheet.
		var weight := smoothstep(0.05,0.45,inward.y)
		var point: Vector2 = data.inner[i]
		var variation := 1.0
		if data.get("oxide_polish",false): variation=0.87+0.13*sin(point.x*0.065+sin(point.y*0.08))*sin(point.y*0.045+1.2)
		var lip := point.lerp(Vector2.ZERO,clampf(fraction,0.0,0.40)*weight*variation)
		var height: float = data.heights[i]
		result.append({"point":lip,"depth":point.distance_to(lip),"bottom":height-1.5*weight,"top":height+1.5*weight})
	return result

static func roof_geometry(data: Dictionary, thickness: float, detail_seed: int) -> Array[Dictionary]:
	var inner: PackedVector2Array = data.inner
	var outer: PackedVector2Array = data.outer
	var heights: PackedFloat32Array = data.heights
	var lower: PackedFloat32Array = data.lower
	var anchor := inner[0]
	for p in inner:
		if p.y < anchor.y: anchor = p
	var phase := float(posmod(detail_seed, 997)) * 0.01
	var result: Array[Dictionary] = []
	for i in range(inner.size()):
		var inward := (inner[i] - outer[i]).normalized()
		var weight := (1.0 - smoothstep(float(data.height) * 0.9, float(data.height) * 1.9, inner[i].distance_to(anchor))) * smoothstep(0.25, 0.65, inward.y)
		# Continuous spatial variation: remeshing cannot create razor ridges
		# from unrelated random values on closely spaced neighbouring vertices.
		var wave := 0.5 + 0.5 * sin(inner[i].x * 0.13 + inner[i].y * 0.09 + phase)
		var depth := float(data.height) * lerpf(0.85, 1.05, wave) * weight
		# The short roof projects toward the room with one stable direction.
		# Following every tiny wall normal folded the lip over itself.
		var lip := inner[i] + Vector2.DOWN * depth
		var underside := maxf(lower[i] + 1.8, heights[i] - float(data.height) * 0.18 * weight)
		result.append({"point": lip, "depth": depth, "bottom": underside, "top": heights[i] + float(data.height) * lerpf(0.18, 0.24, wave) * weight})
	return result

static func mouth_rocks(sockets: Array, thickness: float, detail_seed: int) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([detail_seed, "mouth_rocks_v1"])
	var result: Array[Dictionary] = []
	for socket in sockets:
		var axis: Vector2 = socket.direction
		var across := Vector2(axis.y, -axis.x)
		var width: float = socket.width
		for face: float in [-1.0, 1.0]:
			for i in range(15):
				var angle := PI * float(i) / 14.0
				var radius := width * rng.randf_range(0.055, 0.09)
				var x := (width * 0.5 + radius * 1.35) * cos(angle)
				var closest_x := maxf(0.0, absf(x) - radius * 1.2)
				var aperture := width * 0.72 * sqrt(maxf(0.0, 1.0 - pow(closest_x / (width * 0.5), 2.0)))
				var p: Vector2 = socket.center + across * x + axis * (radius * 0.5 if face > 0.0 else -thickness - radius * 0.5)
				result.append({"center": p, "y": aperture + 0.15, "clearance": aperture, "radius": radius, "height": radius * rng.randf_range(0.65, 1.1), "phase": rng.randf_range(0.0, TAU), "tint": rng.randf_range(0.9, 1.12), "near": axis.y > 0.0})
	return result

static func _oxide_bedding_phase(point: Vector3) -> float:
	return point.y*0.34+point.z*0.085+point.x*0.025+sin(point.x*0.045+point.z*0.035)*1.25+0.28*sin(point.x*0.11-point.z*0.07)+0.55*sin(point.x*0.065-point.z*0.055+point.y*0.045)

static func _oxide_roof_surface(start: Vector3, finish: Vector3, t: float) -> Vector3:
	var point := start.lerp(finish,t)
	# Shared spatial bands, not random offsets per triangle. Exact at both
	# seams so the crown and the hanging lip never separate from the wall.
	var fold := 1.8+0.65*sin(point.x*0.075+point.z*0.045)
	point.y += sin(PI*t)*(fold+0.6*sin(PI*t*3.0)+1.15*sin(_oxide_bedding_phase(point)))
	return point

static func _oxide_block_relief(point: Vector3) -> float:
	# Continuous, non-banded spatial relief shared by adjacent strips.
	var a := sin(point.x*0.43+point.z*0.29+point.y*0.31)
	var b := sin(point.x*0.26-point.z*0.47+point.y*0.53+1.7)
	var c := sin(point.x*0.81+point.z*0.63-point.y*0.72)
	return 1.15*a*b+0.38*c

static func _wall_surface(start: Vector3, finish: Vector3, normal: Vector3, t: float, bow: float, layered: bool, block_relief: bool = false) -> Vector3:
	var point := start.lerp(finish,t)
	var relief := bow
	if block_relief:
		# Fade to zero at the floor, crown and opening lip. Short strips
		# above portal apertures receive only a small displacement.
		var limit := minf(1.65,start.distance_to(finish)*0.10)
		relief = minf(bow,0.30)+_oxide_block_relief(point)*limit*0.12
	elif layered:
		var phase := _oxide_bedding_phase(point)
		relief += 2.2*sin(phase)+0.5*sin(phase*2.0+0.4)
	return point+normal*sin(PI*t)*relief

static func _oxide_roof_underside(start: Vector3, finish: Vector3, t: float) -> Vector3:
	var point := start.lerp(finish,t)
	# A shallow stone belly, anchored at the same crown and lip. The old
	# single plane read as a rectangular panel above oblique entrances.
	point.y -= sin(PI*t)*(1.1+0.35*sin(point.x*0.075+point.z*0.045))
	return point

static func _oxide_crown_surface(start: Vector3, finish: Vector3, t: float, natural_crown: bool = false) -> Vector3:
	var point := start.lerp(finish,t)
	# Round the wall's own cap too, while keeping its two shared seams exact.
	# Broad spatial variation continues along neighbouring contour sections.
	point.y += sin(PI*t)*(0.9+0.25*sin(point.x*0.075+point.z*0.045)+0.45*sin(_oxide_bedding_phase(point)))
	if natural_crown:
		point.y += sin(PI*t)*(0.45*sin(point.x*0.31+point.z*0.19)+0.24*sin(point.x*0.61-point.z*0.43))
	return point

static func _wall_normal(start: Vector3, finish: Vector3, outward: Vector3, t: float, bow: float, block_relief: bool = false) -> Vector3:
	# Shared derivatives across strips prevent each horizontal band from
	# becoming a separate lighting/triplanar-texture plate. Keep the relief.
	var lo := maxf(0.0,t-0.001)
	var hi := minf(1.0,t+0.001)
	var vertical := _wall_surface(start,finish,outward,hi,bow,true,block_relief)-_wall_surface(start,finish,outward,lo,bow,true,block_relief)
	var normal := Vector3.UP.cross(outward).cross(vertical).normalized()
	if normal.length_squared()<0.5: return outward
	# Shallow strips above an arch can be shorter than the relief itself.
	# Keep their texture on the wall plane instead of stretching roof texels
	# into horizontal streaks; the crown has its own top-facing surface.
	return outward.lerp(normal,0.72 if block_relief else 0.20).normalized()

static func _ring_normal(ring: PackedVector2Array, index: int, outward: Vector3) -> Vector3:
	var tangent := ring[(index+1)%ring.size()]-ring[posmod(index-1,ring.size())]
	var normal := Vector3(-tangent.y,0.0,tangent.x).normalized()
	if normal.length_squared()<0.5: return outward
	return -normal if normal.dot(outward)<0.0 else normal

static func _roof_mesh(surface: SurfaceTool, data: Dictionary, wall_pass: int) -> void:
	if wall_pass == 1: return
	var roof: Array = data.get("roof", [])
	for i in range(roof.size()):
		var j := (i + 1) % roof.size()
		if Vector2(data.inner[i]).distance_squared_to(data.inner[j]) < 0.0001: continue
		if minf(roof[i].depth, roof[j].depth) < 0.05: continue
		var crowns: PackedFloat32Array = data.get("outer_heights",data.heights)
		var a := Vector3(data.outer[i].x, crowns[i], data.outer[i].y)
		var b := Vector3(data.outer[j].x, crowns[j], data.outer[j].y)
		if data.get("oxide_polish",false):
			# The wall already owns the outer-to-inner crown cap. Begin the
			# overhang at its INNER edge, instead of laying a second curved
			# sheet across that cap and exposing rectangular intersections.
			a=Vector3(data.inner[i].x,data.heights[i],data.inner[i].y)
			b=Vector3(data.inner[j].x,data.heights[j],data.inner[j].y)
		var c := Vector3(roof[j].point.x, roof[j].bottom, roof[j].point.y)
		var d := Vector3(roof[i].point.x, roof[i].bottom, roof[i].point.y)
		var at := Vector3(a.x, a.y+0.15, a.z)
		var bt := Vector3(b.x, b.y+0.15, b.z)
		var ct := Vector3(c.x, roof[j].top, c.z)
		var dt := Vector3(d.x, roof[i].top, d.z)
		if data.get("oxide_polish",false) and not data.get("crystal_geometry",false):
			for band in range(8):
				var lo := float(band)/8.0
				var hi := float(band+1)/8.0
				_quad(surface,[_oxide_roof_surface(at,dt,lo),_oxide_roof_surface(at,dt,hi),_oxide_roof_surface(bt,ct,hi),_oxide_roof_surface(bt,ct,lo)],Color.WHITE,Vector3.UP,PackedFloat32Array(),[],1.0)
		else: _quad(surface, [at,dt,ct,bt], Color.WHITE, Vector3.UP)
		if data.get("oxide_polish",false) and not data.get("crystal_geometry",false):
			# Rounded lip, sharing both edges with the ceiling and underside.
			var ni := Vector3(d.x-a.x,0,d.z-a.z).normalized()
			var nj := Vector3(c.x-b.x,0,c.z-b.z).normalized()
			for band in range(4):
				var lo := float(band)/4.0
				var hi := float(band+1)/4.0
				_quad(surface,[d.lerp(dt,lo)+ni*sin(PI*lo)*0.7,c.lerp(ct,lo)+nj*sin(PI*lo)*0.7,c.lerp(ct,hi)+nj*sin(PI*hi)*0.7,d.lerp(dt,hi)+ni*sin(PI*hi)*0.7],Color.WHITE,Vector3.BACK,PackedFloat32Array(),[],1.0)
		else: _quad(surface, [d,c,ct,dt], Color.WHITE, Vector3.BACK)
		if data.get("oxide_polish",false) and not data.get("crystal_geometry",false):
			for band in range(8):
				var lo := float(band)/8.0
				var hi := float(band+1)/8.0
				_quad(surface,[_oxide_roof_underside(a,d,lo),_oxide_roof_underside(b,c,lo),_oxide_roof_underside(b,c,hi),_oxide_roof_underside(a,d,hi)],Color.WHITE,Vector3.DOWN,PackedFloat32Array(),[],1.0)
		else: _quad(surface, [a,b,c,d], Color.WHITE, Vector3.DOWN)
		_quad(surface, [a,at,bt,b], Color.WHITE, Vector3.FORWARD)

static func _clear_passage(point: Vector2, radius: float, sockets: Array, reach: float) -> bool:
	for socket in sockets:
		var delta: Vector2 = point - socket.center
		var axis: Vector2 = socket.direction
		if absf(delta.dot(axis)) < reach + radius and absf(delta.dot(Vector2(axis.y, -axis.x))) < float(socket.width) * 0.5 + radius + 0.6:
			return false
	return true

static func ground_contact(data: Dictionary, sockets: Array, thickness: float, detail_seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([detail_seed, "ground_contact_v1"])
	var outer: PackedVector2Array = data.outer
	var inner: PackedVector2Array = data.inner
	var lower: PackedFloat32Array = data.lower
	var widths := PackedFloat32Array()
	for i in range(inner.size()):
		var wave := 0.5 + 0.5 * sin(inner[i].x * 0.19 + inner[i].y * 0.12)
		widths.append(thickness * lerpf(1.7, 2.8, wave))
	var aprons: Array[Dictionary] = []
	var stones: Array[Dictionary] = []
	var until_next := 0.0
	for i in range(inner.size()):
		var j := (i + 1) % inner.size()
		var distance := inner[i].distance_to(inner[j])
		if distance < 0.0001: continue
		var ni := (inner[i] - outer[i]).normalized()
		var nj := (inner[j] - outer[j]).normalized()
		var points := PackedVector2Array([inner[i] - ni * 0.7, inner[i] + ni * widths[i] * 0.45, inner[i] + ni * widths[i], inner[j] - nj * 0.7, inner[j] + nj * widths[j] * 0.45, inner[j] + nj * widths[j]])
		var clear := lower[i] == 0.0 and lower[j] == 0.0
		for p in points:
			if not _clear_passage(p, 0.3, sockets, thickness * 3.0): clear = false
		if clear:
			aprons.append({"points": points, "height_a": minf(data.heights[i] * 0.7, thickness * 0.65), "height_b": minf(data.heights[j] * 0.7, thickness * 0.65), "near": (ni + nj).y < 0.0})
		var along := until_next
		while along < distance and stones.size() < 360:
			var t := along / distance
			var inward := ni.lerp(nj, t).normalized()
			var radius := rng.randf_range(0.25, 1.5)
			if rng.randf() < 0.16: radius = rng.randf_range(1.6, 2.6)
			var p := inner[i].lerp(inner[j], t) + inward * rng.randf_range(-0.25, thickness * 1.1)
			if lower[i] == 0.0 and lower[j] == 0.0 and _clear_passage(p, radius * 1.2, sockets, thickness * 3.0):
				stones.append({"center": p, "radius": radius, "height": radius * rng.randf_range(0.35, 0.9), "phase": rng.randf_range(0.0, TAU), "tint": rng.randf_range(0.85, 1.12), "near": inward.y < 0.0})
			along += rng.randf_range(0.8, 2.5)
		until_next = along - distance
	return {"aprons": aprons, "stones": stones}

static func _ground_contact_mesh(surface: SurfaceTool, contact: Dictionary, wall_pass: int) -> int:
	var count := 0
	for apron in contact.get("aprons", []):
		if not bool(contact.get("draw_talus", true)): continue
		if wall_pass >= 0 and bool(apron.near) != (wall_pass == 1): continue
		var p: PackedVector2Array = apron.points
		_quad(surface, [Vector3(p[0].x, apron.height_a, p[0].y), Vector3(p[1].x, apron.height_a * 0.35, p[1].y), Vector3(p[4].x, apron.height_b * 0.35, p[4].y), Vector3(p[3].x, apron.height_b, p[3].y)], Color.WHITE)
		_quad(surface, [Vector3(p[1].x, apron.height_a * 0.35, p[1].y), Vector3(p[2].x, 0.02, p[2].y), Vector3(p[5].x, 0.02, p[5].y), Vector3(p[4].x, apron.height_b * 0.35, p[4].y)], Color.WHITE)
		count += 1
	var stones: Array = [] if bool(contact.get("sprite_rubble", false)) else contact.get("stones", [])
	for stone in stones + contact.get("mouth_rocks", []):
		if wall_pass >= 0 and bool(stone.near) != (wall_pass == 1): continue
		var center: Vector2 = stone.center
		var base := PackedVector3Array()
		var shoulder := PackedVector3Array()
		for i in range(7):
			var angle := TAU * float(i) / 7.0 + float(stone.phase)
			var radial := Vector2(cos(angle), sin(angle)) * float(stone.radius) * (1.0 + 0.15 * sin(float(i) * 3.7 + float(stone.phase)))
			base.append(Vector3(center.x + radial.x, float(stone.get("y", 0.0)) - 0.12, center.y + radial.y))
			shoulder.append(Vector3(center.x + radial.x * 0.72, float(stone.get("y", 0.0)) + float(stone.height) * 0.65, center.y + radial.y * 0.72))
		var top := Vector3(center.x, float(stone.get("y", 0.0)) + float(stone.height), center.y)
		var color := Color.WHITE * float(stone.tint)
		color.a = float(stone.get("opacity", 1.0))
		for i in range(7):
			var j := (i + 1) % 7
			_quad(surface, [base[i], shoulder[i], shoulder[j], base[j]], color)
			var normal := (shoulder[j] - top).cross(shoulder[i] - top).normalized()
			for v in [top, shoulder[j], shoulder[i]]:
				surface.set_normal(normal)
				surface.set_color(color)
				surface.add_vertex(v)
		count += 1
	return count

static func pilot_ceiling_teeth(data: Dictionary, detail_seed: int) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = detail_seed
	var candidates: Array[Dictionary] = []
	for i in range(data.inner.size()):
		var roof: Dictionary = data.roof[i]
		var j: int = (i+1)%data.inner.size()
		var next: Dictionary = data.roof[j]
		var inward: Vector2 = (data.inner[i]-data.outer[i]).normalized()
		if minf(roof.depth,next.depth) < 6.0 or inward.y < 0.25: continue
		var along := rng.randf_range(0.1,0.9)
		var depth_t := rng.randf_range(0.74,0.998) if data.get("oxide_polish",false) else rng.randf_range(0.88,0.998)
		var outside: Vector2 = Vector2(data.outer[i]).lerp(data.outer[j],along)
		var lip: Vector2 = Vector2(roof.point).lerp(next.point,along)
		var point := outside.lerp(lip,depth_t)
		var base := lerpf(lerpf(data.heights[i],data.heights[j],along),lerpf(roof.bottom,next.bottom,along),depth_t)
		if data.get("oxide_polish",false) and not data.get("crystal_geometry",false):
			var left_root := _oxide_roof_underside(Vector3(data.inner[i].x,data.heights[i],data.inner[i].y),Vector3(roof.point.x,roof.bottom,roof.point.y),depth_t)
			var right_root := _oxide_roof_underside(Vector3(data.inner[j].x,data.heights[j],data.inner[j].y),Vector3(next.point.x,next.bottom,next.point.y),depth_t)
			var root := left_root.lerp(right_root,along)
			point=Vector2(root.x,root.z)
			base=root.y
		if data.get("crystal_geometry",false):
			point=Vector2(data.inner[i]).lerp(data.inner[j],along).lerp(lip,depth_t)
		var floor := lerpf(data.lower[i],data.lower[j],along)
		if base-floor < 16.0: continue
		candidates.append({"point":point,"base":base,"floor":floor,"inward":inward,"section":i,"span_t":along,"depth_t":depth_t})
	# Seeded shuffle samples the roof surface rather than walking its edge.
	for i in range(candidates.size()-1,0,-1):
		var j := rng.randi_range(0,i)
		var swap: Dictionary = candidates[i]
		candidates[i] = candidates[j]
		candidates[j] = swap
	var result: Array[Dictionary] = []
	var clusters: Array[Vector2] = []
	for anchor in candidates:
		if clusters.size()>=3: break
		var separated := true
		for center in clusters:
			if center.distance_to(anchor.point)<26.0: separated = false
		if not separated: continue
		var nearby := candidates.duplicate()
		nearby.sort_custom(func(a,b): return a.point.distance_squared_to(anchor.point)<b.point.distance_squared_to(anchor.point))
		var target := rng.randi_range(3,5)
		var count := 0
		for candidate in nearby:
			if count>=target: break
			if candidate.point.distance_to(anchor.point)>17.0: continue
			var clear := true
			for placed in result:
				if Vector2(placed.root.x,placed.root.z).distance_to(candidate.point)<2.0+placed.radius: clear = false
			if not clear: continue
			# Short pieces dominate; only one long accent per cluster.
			var length := minf((rng.randf_range(18.0,24.0) if data.get("oxide_polish",false) else rng.randf_range(21.0,29.0)) if count==0 else rng.randf_range(5.5,13.0),candidate.base-candidate.floor-4.0)
			var radius := clampf(length*rng.randf_range(0.17,0.24),1.4,4.8)
			result.append({"root":Vector3(candidate.point.x,candidate.base+0.35,candidate.point.y),"inward":candidate.inward,"tangent":Vector2(candidate.inward.y,-candidate.inward.x),"radius":radius,"length":length,"lean":rng.randf_range(-1.1,1.1),"phase":rng.randf_range(0,TAU),"tint":rng.randf_range(0.92,1.07),"near":false,"floor":candidate.floor,"section":candidate.section,"span_t":candidate.span_t,"depth_t":candidate.depth_t,"strong_faces":false,"cluster":clusters.size(),"broken":rng.randf()<0.25,"bend":rng.randf_range(-0.55,0.55)})
			count += 1
		if count>0: clusters.append(anchor.point)
	if data.get("oxide_polish",false):
		for stone in result: stone["oxide_root"]=true
	return result

static func stalactites(data: Dictionary, detail_seed: int) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = detail_seed
	var result: Array[Dictionary] = []
	var outer: PackedVector2Array = data.outer
	var inner: PackedVector2Array = data.inner
	var heights: PackedFloat32Array = data.heights
	var lower: PackedFloat32Array = data.lower
	var until_next := 0.0
	for i in range(inner.size()):
		var j := (i + 1) % inner.size()
		var distance := inner[i].distance_to(inner[j])
		if distance < 0.0001: continue
		var along := until_next
		while along < distance and result.size() < 90:
			var t := along / distance
			var top := lerpf(heights[i], heights[j], t)
			var roof_depth := 0.0
			var hang_depth := 0.0
			if data.has("roof"):
				roof_depth = lerpf(data.roof[i].depth, data.roof[j].depth, t)
				if roof_depth > 0.5:
					hang_depth = roof_depth * rng.randf_range(0.5, 0.9)
					var wall_depth := inner[i].distance_to(outer[i])
					top = lerpf(top, lerpf(data.roof[i].bottom, data.roof[j].bottom, t), (wall_depth + hang_depth) / (wall_depth + roof_depth))
			var aperture := lerpf(lower[i], lower[j], t)
			var available := top - aperture - 0.9
			# Low foreground rims stay readable. Above doors the tips never
			# descend below the existing arch, preserving its clear opening.
			if roof_depth > 2.0 and top > float(data.height) * 0.48 and available > 2.5:
				var inward := (inner[i] - outer[i]).lerp(inner[j] - outer[j], t).normalized()
				var tangent := (inner[j] - inner[i]).normalized()
				var radius := rng.randf_range(1.7, 3.0)
				var length := minf(available, float(data.height) * rng.randf_range(0.23, 0.42))
				var root := inner[i].lerp(inner[j], t) + (Vector2.DOWN * hang_depth if roof_depth > 0.5 else inward * radius * 0.45)
				result.append({"root": Vector3(root.x, top + 0.15, root.y), "inward": inward, "tangent": tangent, "radius": radius, "length": length, "lean": rng.randf_range(-0.35, 0.35), "phase": rng.randf_range(0.0, TAU), "tint": rng.randf_range(0.87, 1.04), "near": inward.y < 0.0, "floor": aperture})
			along += rng.randf_range(3.5, 5.5)
		until_next = along - distance
	return result

static func _stalactite_mesh(surface: SurfaceTool, stone: Dictionary) -> void:
	if stone.get("crystal_prism",false):
		preload("res://scripts/crystal_geology.gd").prism(surface,stone)
		return
	if stone.get("oxide_root",false):
		_oxide_stalactite_mesh(surface,stone)
		return
	var root: Vector3 = stone.root
	var tangent := Vector3(stone.tangent.x, 0, stone.tangent.y)
	var inward := Vector3(stone.inward.x, 0, stone.inward.y)
	var radius: float = stone.radius
	var length: float = stone.length
	var growth := 1.0 if bool(stone.get("up", false)) else -1.0
	var top := PackedVector3Array()
	var shoulder := PackedVector3Array()
	var neck := PackedVector3Array()
	for i in range(7):
		var angle := TAU * float(i) / 7.0 + float(stone.phase)
		var irregular := 1.0 + 0.17 * sin(float(i) * 2.7 + float(stone.phase))
		if stone.get("oxide_root",false): irregular += 0.09*sin(float(i)*4.1+float(stone.phase)*1.7)
		var ring := (tangent * cos(angle) + inward * sin(angle) * 0.78) * radius * irregular
		top.append(root + ring * (1.5 if stone.get("oxide_root",false) else 1.2))
		var shoulder_depth := 0.25
		if stone.get("oxide_root",false): shoulder_depth += 0.035*sin(angle*3.0+float(stone.phase))
		shoulder.append(root + ring * (0.86 if stone.get("oxide_root",false) else 0.72) + tangent*radius*float(stone.get("bend",0.0)) + inward * radius * 0.3 + Vector3.UP * length * shoulder_depth * growth)
		neck.append(root + ring * (0.4 if stone.get("broken",false) else 0.24) + tangent*radius*float(stone.lean)*0.55 + inward * radius * 0.2 + Vector3.UP * length * (0.82 if stone.get("broken",false) else 0.72) * growth)
	var tip := root + Vector3.UP * length * (0.84 if stone.get("broken",false) else 1.0) * growth + inward * radius * 0.45 + tangent * radius * float(stone.lean)
	var color := Color.WHITE * float(stone.tint)
	color.a = 1.0
	for i in range(7):
		var j := (i + 1) % 7
		var radial := (top[i] + top[j]) * 0.5 - root
		var face_color := color
		if stone.get("strong_faces",false):
			face_color *= lerpf(0.62,1.5,0.5+0.5*cos(TAU*(float(i)+0.5)/7.0+float(stone.phase)))
			face_color.a = 1.0
		var points := [top[i], top[j], shoulder[j], shoulder[i]]
		if (top[j] - top[i]).cross(shoulder[j] - top[i]).dot(radial) < 0.0:
			points.reverse()
		_quad(surface, points, face_color)
		var middle := [shoulder[i], shoulder[j], neck[j], neck[i]]
		if (shoulder[j] - shoulder[i]).cross(neck[j] - shoulder[i]).dot(radial) < 0.0: middle.reverse()
		_quad(surface, middle, face_color)
		var normal := (neck[j] - neck[i]).cross(tip - neck[i]).normalized()
		if normal.dot(radial) < 0.0: normal = -normal
		for vertex in [neck[i], neck[j], tip]:
			surface.set_color(face_color)
			surface.set_normal(normal)
			surface.add_vertex(vertex)

static func _oxide_stalactite_mesh(surface: SurfaceTool, stone: Dictionary) -> void:
	# Rounded mineral growth with shared ring normals. Preserve its seeded
	# anchor, footprint and floor clearance; only the presentation changes.
	var root: Vector3 = stone.root
	var tangent := Vector3(stone.tangent.x,0,stone.tangent.y)
	var inward := Vector3(stone.inward.x,0,stone.inward.y)
	var growth := 1.0 if stone.get("up",false) else -1.0
	var depths := [0.0,0.10,0.25,0.45,0.65,0.82,1.0]
	var widths := [1.50,1.15,0.84,0.57,0.34,0.16,0.015]
	var rings: Array[PackedVector3Array] = []
	var centers := PackedVector3Array()
	var segments := 9
	for layer in range(depths.size()):
		var t: float = depths[layer]
		var depth := t*(0.84 if stone.get("broken",false) else 1.0)
		var center := root+Vector3.UP*float(stone.length)*depth*growth
		center+=tangent*float(stone.radius)*(float(stone.lean)*t+float(stone.get("bend",0.0))*sin(PI*t)*0.65)
		center+=inward*float(stone.radius)*0.45*t
		centers.append(center)
		var ring := PackedVector3Array()
		for i in range(segments):
			var angle := TAU*float(i)/segments+float(stone.phase)
			var fluting := 1.0+0.12*sin(angle*3.0+float(stone.phase))+0.045*sin(angle*5.0+t*2.0)
			var width: float = widths[layer]
			if stone.get("broken",false) and layer==depths.size()-1: width=0.13
			ring.append(center+(tangent*cos(angle)+inward*sin(angle)*0.78)*float(stone.radius)*width*fluting)
		rings.append(ring)
	var normals: Array[PackedVector3Array] = []
	for layer in range(rings.size()):
		var row := PackedVector3Array()
		for i in range(segments):
			var across := rings[layer][(i+1)%segments]-rings[layer][posmod(i-1,segments)]
			var along := rings[mini(layer+1,rings.size()-1)][i]-rings[maxi(layer-1,0)][i]
			var normal := across.cross(along).normalized()
			if normal.dot(rings[layer][i]-centers[layer])<0.0: normal=-normal
			row.append(normal)
		normals.append(row)
	for layer in range(rings.size()-1):
		for i in range(segments):
			var j := (i+1)%segments
			var color := Color.WHITE*float(stone.tint)
			color.a=1.0
			for vertex in [Vector2i(layer,i),Vector2i(layer,j),Vector2i(layer+1,j),Vector2i(layer,i),Vector2i(layer+1,j),Vector2i(layer+1,i)]:
				var contact := lerpf(0.84,1.0,smoothstep(0.0,0.35,float(depths[vertex.x])))
				surface.set_uv(Vector2(1.0,0.0))
				surface.set_color(Color(color.r*contact,color.g*contact,color.b*contact,1.0))
				surface.set_normal(normals[vertex.x][vertex.y])
				surface.add_vertex(rings[vertex.x][vertex.y])
	for i in range(segments):
		for vertex in [centers[-1],rings[-1][i],rings[-1][(i+1)%segments]]:
			surface.set_uv(Vector2(1.0,0.0))
			surface.set_color(Color(float(stone.tint),float(stone.tint),float(stone.tint),1.0))
			surface.set_normal(Vector3.UP*growth)
			surface.add_vertex(vertex)

static func _blend_oxide_seams(source: ArrayMesh, whole_surface: bool = false) -> ArrayMesh:
	# Weld shading attributes only. Positions, triangles and portal clearance
	# stay exact; opposing faces of thin rock must keep their own normals.
	var arrays := source.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var groups := {}
	for i in range(vertices.size()):
		var p := vertices[i]*1000.0
		var key := Vector3i(roundi(p.x),roundi(p.y),roundi(p.z))
		if not groups.has(key): groups[key]={"indices":[],"normals":[],"tagged":false,"min_focus":1.0,"max_focus":0.0}
		var group: Dictionary = groups[key]
		group.indices.append(i)
		group.tagged=group.tagged or uvs[i].x>0.5 or uvs[i].y>0.5
		group.min_focus=minf(group.min_focus,uvs[i].x)
		group.max_focus=maxf(group.max_focus,uvs[i].x)
		var unique := true
		for existing: Vector3 in group.normals:
			if existing.distance_squared_to(normals[i])<0.00001: unique=false; break
		if unique: group.normals.append(normals[i])
	var blended := normals.duplicate()
	for group: Dictionary in groups.values():
		if not whole_surface and not group.tagged: continue
		var normal_cache := {}
		var focus := (float(group.min_focus)+float(group.max_focus))*0.5
		for i: int in group.indices:
			var original := normals[i]
			if not normal_cache.has(original):
				var sum := Vector3.ZERO
				for candidate: Vector3 in group.normals:
					if original.dot(candidate)>=-0.05: sum+=candidate
				normal_cache[original] = original.lerp(sum.normalized(),0.78).normalized() if sum.length_squared()>0.001 else original
			blended[i] = normal_cache[original]
			# Both sides of a shared crown edge get the same mineral focus.
			uvs[i].x=focus
	arrays[Mesh.ARRAY_NORMAL]=blended
	arrays[Mesh.ARRAY_TEX_UV]=uvs
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return result

static func _quad(surface: SurfaceTool, points: Array, color: Color, outward: Vector3 = Vector3.ZERO, opacity: PackedFloat32Array = PackedFloat32Array(), vertex_normals: Array = [], strata_focus: float = 0.0, smooth_join: bool = false, relief_weights: PackedFloat32Array = PackedFloat32Array()) -> void:
	var normal: Vector3 = (points[1] - points[0]).cross(points[2] - points[0]).normalized()
	if outward != Vector3.ZERO and normal.dot(outward) < 0.0: normal = -normal
	for i in [0, 1, 2, 0, 2, 3]:
		surface.set_uv(Vector2(strata_focus,-relief_weights[i] if not relief_weights.is_empty() else (1.0 if smooth_join else 0.0)))
		surface.set_normal(normal if vertex_normals.is_empty() else vertex_normals[i])
		surface.set_color(Color(color, opacity[i]) if not opacity.is_empty() else color)
		surface.add_vertex(points[i])


# OXIDAT_21: the GPU displaces the shared wall grid using the exact
# height-map coordinates used by the colour and normal textures.
static func _oxide19_point(a: Vector3, b: Vector3, at: Vector3, bt: Vector3, _na: Vector3, _nb: Vector3, u: float, t: float, _safe_a: float, _safe_b: float) -> Vector3:
	return a.lerp(b,u).lerp(at.lerp(bt,u),t)

static func _oxide19_normal(_a: Vector3, _b: Vector3, _at: Vector3, _bt: Vector3, na: Vector3, nb: Vector3, u: float, _t: float, _safe_a: float, _safe_b: float) -> Vector3:
	return na.lerp(nb,u).normalized()

static func _oxide21_weight(a: Vector3, b: Vector3, at: Vector3, bt: Vector3, u: float, t: float, safe_a: float, safe_b: float) -> float:
	var limit := minf(1.0,a.lerp(b,u).distance_to(at.lerp(bt,u))*0.075)
	var envelope := smoothstep(0.0,0.13,t)*(1.0-smoothstep(0.86,1.0,t))
	return envelope*limit*lerpf(safe_a,safe_b,u)

static func _oxide19_clearance(p: Vector2, low: float, data: Dictionary) -> float:
	if low>0.001: return 0.0
	var reach := float(data.get("wall_thickness",5.0))+2.0
	var weight := 1.0
	for socket in data.get("sockets",[]):
		var delta: Vector2 = p - socket.center
		var axis: Vector2 = socket.direction
		var along := absf(delta.dot(axis)) - (reach + 1.8)
		var across := absf(delta.dot(Vector2(axis.y,-axis.x))) - (float(socket.width)*0.5 + 2.4)
		weight = minf(weight,smoothstep(0.0,3.0,maxf(along,across)))
	return weight

# OXIDAT_27: weather the silhouette of the finished render mesh only.
# Identical positions (including roof seams) receive identical offsets.
# Keep the entire portal clearance and the floor stationary.
static func _oxide27_crown_offset(p: Vector3, data: Dictionary) -> float:
	var safe := _oxide19_clearance(Vector2(p.x,p.z),0.0,data)
	if safe <= 0.0001: return 0.0
	var envelope := smoothstep(1.0,9.0,p.y) * safe
	var broad := sin(p.x*0.23+p.z*0.16+0.65*sin(p.z*0.11))
	var facets := sin(p.x*0.49-p.z*0.36+0.45*sin(p.x*0.17))
	var chips := sin(p.x*0.83+p.z*0.71)
	return envelope*(1.55*broad+0.70*facets+0.26*chips)

static func _oxide27_visual_crown(source: ArrayMesh, data: Dictionary) -> ArrayMesh:
	if source == null or source.get_surface_count() != 1: return source
	var arrays := source.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var cache := {}
	var step := 0.12
	for i in range(vertices.size()):
		var p := vertices[i]
		if p.y <= 1.0: continue
		if not cache.has(p):
			var h := _oxide27_crown_offset(p,data)
			var dx := (_oxide27_crown_offset(p+Vector3.RIGHT*step,data)-_oxide27_crown_offset(p-Vector3.RIGHT*step,data))/(2.0*step)
			var dy := (_oxide27_crown_offset(p+Vector3.UP*step,data)-_oxide27_crown_offset(p-Vector3.UP*step,data))/(2.0*step)
			var dz := (_oxide27_crown_offset(p+Vector3.BACK*step,data)-_oxide27_crown_offset(p-Vector3.BACK*step,data))/(2.0*step)
			cache[p]=Vector4(h,dx,dy,dz)
		var sample: Vector4 = cache[p]
		vertices[i]=p+Vector3.UP*sample.x
		# Inverse-transpose of the vertical deformation Jacobian.
		var n := normals[i]
		var ny := n.y/maxf(0.35,1.0+sample.z)
		normals[i]=Vector3(n.x-sample.y*ny,ny,n.z-sample.w*ny).normalized()
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_NORMAL]=normals
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return result

# OXIDAT_38: bring the lower, viewer-facing exterior shoulder forward.
# Only the visual exterior foot is moved. The inner floor contour, socket,
# arch samples, crown and passage geometry retain their original positions.
static func _oxide38_front_foot_offset(outer_point: Vector2, inner_point: Vector2, low: float, data: Dictionary) -> Vector2:
	if low > 0.001: return Vector2.ZERO
	var offset := Vector2.ZERO
	for socket in data.get("sockets", []):
		var axis: Vector2 = Vector2(socket.direction).normalized()
		# Side/front openings only; rear and straight-on mouths stay as before.
		if axis.y <= 0.025 or absf(axis.x) < 0.35: continue
		var across := Vector2(axis.y, -axis.x)
		if across.y < 0.0: across = -across
		var width := float(socket.width)
		if width <= 0.001: continue
		var delta: Vector2 = inner_point - Vector2(socket.center)
		var side := delta.dot(across)
		var half_width := width * 0.5
		# Do not move the arch or its feet. Blend into the lower shoulder
		# and smoothly return to the original ring beyond this opening.
		var lateral_weight := smoothstep(half_width + 0.2, half_width + width * 0.16, side) * (1.0 - smoothstep(width * 0.95, width * 1.65, side))
		var depth_weight := 1.0 - smoothstep(width * 0.35, width * 0.90, absf(delta.dot(axis)))
		var front_weight := smoothstep(-0.15, 0.55, (outer_point - inner_point).normalized().y)
		var amount := minf(13.0, width * 0.28) * lateral_weight * depth_weight * front_weight
		# Advancing in the ground-plane +Y direction projects down toward
		# the observer. Positive across component moves away from the aperture.
		var candidate := Vector2.DOWN * amount
		if candidate.length_squared() > offset.length_squared(): offset = candidate
	return offset

# OXIDAT_39: broaden the viewer-side exterior shoulder. The opening
# samples and interior foot remain fixed; the change is render-only.
static func oxide39_front_foot_offset(outer_point: Vector2, inner_point: Vector2, low: float, data: Dictionary) -> Vector2:
	if low > 0.001: return Vector2.ZERO
	var offset := Vector2.ZERO
	for socket in data.get("sockets", []):
		var axis: Vector2 = Vector2(socket.direction).normalized()
		if absf(axis.x) < 0.35: continue
		var across := Vector2(axis.y, -axis.x)
		if across.y < 0.0: across = -across
		var width := float(socket.width)
		if width <= 0.001: continue
		var delta: Vector2 = inner_point - Vector2(socket.center)
		var side := delta.dot(across)
		# Preserve both exact feet and every point inside the clear opening.
		var weight := smoothstep(width * 0.50, width * 0.66, side) * (1.0 - smoothstep(width * 1.15, width * 2.0, side))
		weight *= 1.0 - smoothstep(width * 0.65, width * 1.45, absf(delta.dot(axis)))
		var advance := minf(26.0, width * 0.62) * weight
		# Move along the aperture's transverse axis, towards the viewer,
		# rather than straight down across an oblique throat.
		var candidate := across * advance
		if candidate.length_squared() > offset.length_squared(): offset = candidate
	return offset

# OXIDAT_40: localized lower shoulder fit for left-facing lateral mouths.
# Socket center, arch, interior foot and navigation are unchanged.
static func oxide40_front_foot_offset(outer_point: Vector2, inner_point: Vector2, low: float, data: Dictionary) -> Vector2:
	if low > 0.001: return Vector2.ZERO
	var offset := Vector2.ZERO
	for socket in data.get("sockets", []):
		var axis: Vector2 = Vector2(socket.direction).normalized()
		if axis.x > -0.75: continue
		var across := Vector2(axis.y, -axis.x)
		if across.y < 0.0: across = -across
		var width := float(socket.width)
		if width <= 0.001: continue
		var center: Vector2 = socket.center
		var delta := outer_point - center
		var side := delta.dot(across)
		var half_width := width * 0.5
		if side <= half_width + 0.01: continue
		var depth := delta.dot(axis)
		var weight := smoothstep(half_width, width * 0.68, side) * (1.0 - smoothstep(width * 0.98, width * 1.65, side))
		weight *= 1.0 - smoothstep(width * 0.40, width * 1.15, absf(depth))
		# Pull the lower exterior shoulder towards the lower portal endpoint,
		# from the outside towards the room. Keep a positive transverse margin.
		var thickness := float(data.get("wall_thickness", 5.0))
		var target := center + across * (half_width + maxf(1.0, width * 0.10)) - axis * minf(thickness * 0.8, width * 0.25)
		var candidate := (target - outer_point).limit_length(width * 0.85) * weight
		# Never cross into the procedural opening along its transverse axis.
		var min_side := half_width + 0.01
		var proposed_side := (outer_point + candidate - center).dot(across)
		if proposed_side < min_side:
			candidate += across * (min_side - proposed_side)
		if candidate.length_squared() > offset.length_squared(): offset = candidate
	return offset

# OXIDAT_44: fit both solid shoulders to the socket in its own local frame.
# The arch, inner floor, and gameplay socket are never modified.
static func oxide44_front_foot_offset(outer_point: Vector2, inner_point: Vector2, low: float, data: Dictionary) -> Vector2:
	if low > 0.001: return Vector2.ZERO
	var offset := Vector2.ZERO
	var best_weight := 0.0
	for socket in data.get("sockets", []):
		var axis: Vector2 = Vector2(socket.direction).normalized()
		if axis.is_zero_approx(): continue
		var across := Vector2(axis.y, -axis.x)
		var width := float(socket.width)
		if width <= 0.001: continue
		var center: Vector2 = socket.center
		var half_width := width * 0.5
		var local_inner := inner_point - center
		var local_outer := outer_point - center
		var side := local_inner.dot(across)
		var sign_side := 1.0 if side >= 0.0 else -1.0
		var distance_from_foot := absf(side) - half_width
		# Limit the fit to solid vertices outside the aperture, in all orientations.
		if distance_from_foot <= 0.01: continue
		var thickness := float(data.get("wall_thickness", 5.0))
		var weight := smoothstep(0.01, width * 0.12, distance_from_foot)
		weight *= 1.0 - smoothstep(width * 0.30, width * 0.80, distance_from_foot)
		weight *= 1.0 - smoothstep(thickness + width * 0.12, thickness + width * 0.65, absf(local_inner.dot(axis)))
		if weight <= best_weight: continue
		# Follow the actual shoulder instead of a screen-space downwards shift.
		# Preserve its transverse coordinate, restoring the exterior foot near the socket plane.
		var landing := center + across * sign_side * (half_width + distance_from_foot) + axis * (local_inner.dot(axis) + thickness)
		var candidate := (landing - outer_point).limit_length(width * 0.65) * weight
		var proposed_side := (local_outer + candidate).dot(across) * sign_side
		if proposed_side < half_width + 0.01:
			candidate += across * sign_side * (half_width + 0.01 - proposed_side)
		# Never invert the exterior face relative to its original inner foot.
		var outward := (outer_point - inner_point).normalized()
		if (outer_point + candidate - inner_point).dot(outward) < thickness * 0.5: continue
		offset = candidate
		best_weight = weight
	return offset

static func create(data: Dictionary, wall_pass: int = -1, supplied_mesh: ArrayMesh = null) -> SubViewport:
	var outer: PackedVector2Array = data.outer
	var inner: PackedVector2Array = data.inner
	var lower: PackedFloat32Array = data.lower
	var height: float = data.get("render_height", data.height)
	var closed: bool = data.get("closed", false)
	var textured: bool = data.get("textured", false)
	var heights: PackedFloat32Array = data.get("heights", PackedFloat32Array())
	var outer_heights: PackedFloat32Array = data.get("outer_heights", PackedFloat32Array())
	var opacity: PackedFloat32Array = data.get("opacity", PackedFloat32Array())
	var breaks: PackedInt32Array = data.get("breaks", PackedInt32Array())
	var oxide_room := int(data.get("biome_profile",1)) == 1 and closed and bool(data.get("clean",false))
	var block_relief := bool(data.get("oxidat14_wall",false))
	var wall_layers := 16 if block_relief else 8
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	if supplied_mesh==null:
		for i in range(outer.size() if closed else outer.size() - 1):
			if breaks.has(i): continue
			var j := (i + 1) % outer.size()
			if outer[i].distance_squared_to(outer[j]) < 0.00001: continue
			var near := (inner[i] + inner[j] - outer[i] - outer[j]).y < 0.0
			if wall_pass >= 0 and near != (wall_pass == 1): continue
			var a := Vector3(outer[i].x, lower[i], outer[i].y)
			var b := Vector3(outer[j].x, lower[j], outer[j].y)
			var c := Vector3(inner[j].x, lower[j], inner[j].y)
			var d := Vector3(inner[i].x, lower[i], inner[i].y)
			var ha := height if heights.is_empty() else heights[i]
			var hb := height if heights.is_empty() else heights[j]
			var at := Vector3(a.x, ha if outer_heights.is_empty() else outer_heights[i], a.z)
			var bt := Vector3(b.x, hb if outer_heights.is_empty() else outer_heights[j], b.z)
			var ct := Vector3(c.x, hb, c.z)
			var dt := Vector3(d.x, ha, d.z)
			# Apply the same offset to both uses of each exterior foot vertex.
			# The crown and the inner foot are deliberately left in place.
			if oxide_room:
				var foot_a := oxide44_front_foot_offset(outer[i], inner[i], lower[i], data)
				var foot_b := oxide44_front_foot_offset(outer[j], inner[j], lower[j], data)
				a += Vector3(foot_a.x, 0.0, foot_a.y)
				b += Vector3(foot_b.x, 0.0, foot_b.y)
			var arch := lower[i] > 0.0 or lower[j] > 0.0
			var color := Color("65b9c8") if arch else Color("989ca3")
			if textured: color = Color.WHITE
			var inward := Vector3(d.x - a.x, 0, d.z - a.z).normalized()
			var ai := opacity[i] if not opacity.is_empty() else 1.0
			var aj := opacity[j] if not opacity.is_empty() else 1.0
			var recessed := arch and bool(data.get("clean", false))
			# The exterior reveal is visible above rear-facing tunnel joins too.
			# Bow that face like the room side, rather than leaving a flat plate.
			var exterior_bow := minf(float(data.get("wall_thickness",5.0))*0.32,2.0)
			var exterior_i := Vector3(outer[i].x-inner[i].x,0,outer[i].y-inner[i].y).normalized()
			var exterior_j := Vector3(outer[j].x-inner[j].x,0,outer[j].y-inner[j].y).normalized()
			if oxide_room or data.get("oxide_polish",false):
				exterior_i=_ring_normal(outer,i,exterior_i)
				exterior_j=_ring_normal(outer,j,exterior_j)
			if oxide_room:
				var safe_a := _oxide19_clearance(outer[i],lower[i],data)*0.8
				var safe_b := _oxide19_clearance(outer[j],lower[j],data)*0.8
				var cols := clampi(ceili(outer[i].distance_to(outer[j])/0.65),1,24)
				var rows := 32
				for col in range(cols):
					var u0 := float(col)/float(cols)
					var u1 := float(col+1)/float(cols)
					for layer in range(rows):
						var t0 := float(layer)/float(rows)
						var t1 := float(layer+1)/float(rows)
						var points := [_oxide19_point(a,b,at,bt,exterior_i,exterior_j,u0,t0,safe_a,safe_b),_oxide19_point(a,b,at,bt,exterior_i,exterior_j,u0,t1,safe_a,safe_b),_oxide19_point(a,b,at,bt,exterior_i,exterior_j,u1,t1,safe_a,safe_b),_oxide19_point(a,b,at,bt,exterior_i,exterior_j,u1,t0,safe_a,safe_b)]
						var normals := [_oxide19_normal(a,b,at,bt,exterior_i,exterior_j,u0,t0,safe_a,safe_b),_oxide19_normal(a,b,at,bt,exterior_i,exterior_j,u0,t1,safe_a,safe_b),_oxide19_normal(a,b,at,bt,exterior_i,exterior_j,u1,t1,safe_a,safe_b),_oxide19_normal(a,b,at,bt,exterior_i,exterior_j,u1,t0,safe_a,safe_b)]
						var alpha_a := lerpf(ai,aj,u0)
						var alpha_b := lerpf(ai,aj,u1)
						_quad(surface,points,color,-inward,PackedFloat32Array([alpha_a,alpha_a,alpha_b,alpha_b]),normals,0.0,false,PackedFloat32Array([_oxide21_weight(a,b,at,bt,u0,t0,safe_a,safe_b), _oxide21_weight(a,b,at,bt,u0,t1,safe_a,safe_b), _oxide21_weight(a,b,at,bt,u1,t1,safe_a,safe_b), _oxide21_weight(a,b,at,bt,u1,t0,safe_a,safe_b)]))
			else:
				for layer in range(wall_layers):
					var lo := float(layer)/float(wall_layers)
					var hi := float(layer+1)/float(wall_layers)
					var normals: Array = []
					if data.get("oxide_polish",false):
						normals = [_wall_normal(a,at,exterior_i,lo,exterior_bow,block_relief),_wall_normal(b,bt,exterior_j,lo,exterior_bow,block_relief),_wall_normal(b,bt,exterior_j,hi,exterior_bow,block_relief),_wall_normal(a,at,exterior_i,hi,exterior_bow,block_relief)]
					_quad(surface,[_wall_surface(a,at,exterior_i,lo,exterior_bow,(data.get("oxide_polish",false) and not data.get("crystal_geometry",false)),block_relief),_wall_surface(b,bt,exterior_j,lo,exterior_bow,(data.get("oxide_polish",false) and not data.get("crystal_geometry",false)),block_relief),_wall_surface(b,bt,exterior_j,hi,exterior_bow,(data.get("oxide_polish",false) and not data.get("crystal_geometry",false)),block_relief),_wall_surface(a,at,exterior_i,hi,exterior_bow,(data.get("oxide_polish",false) and not data.get("crystal_geometry",false)),block_relief)],color,-inward,PackedFloat32Array([ai,aj,aj,ai]),normals)
			# This is the room-facing wall ABOVE the aperture, not its reveal.
			# Tinting it made a rectangular dark panel around every curved opening.
			# Rounded rock face rather than a ruler-straight vertical cut. The
			# same displacement at shared vertices keeps neighbouring strips joined.
			var ni := Vector3(inner[i].x-outer[i].x,0,inner[i].y-outer[i].y).normalized()
			var nj := Vector3(inner[j].x-outer[j].x,0,inner[j].y-outer[j].y).normalized()
			if oxide_room or data.get("oxide_polish",false):
				ni=_ring_normal(inner,i,ni)
				nj=_ring_normal(inner,j,nj)
			var bow := minf(float(data.get("wall_thickness",5.0))*0.28,1.8)
			if oxide_room:
				var safe_a := _oxide19_clearance(inner[i],lower[i],data)
				var safe_b := _oxide19_clearance(inner[j],lower[j],data)
				var cols := clampi(ceili(inner[i].distance_to(inner[j])/0.65),1,24)
				var rows := 32
				for col in range(cols):
					var u0 := float(col)/float(cols)
					var u1 := float(col+1)/float(cols)
					for layer in range(rows):
						var t0 := float(layer)/float(rows)
						var t1 := float(layer+1)/float(rows)
						var points := [_oxide19_point(d,c,dt,ct,ni,nj,u0,t0,safe_a,safe_b),_oxide19_point(d,c,dt,ct,ni,nj,u0,t1,safe_a,safe_b),_oxide19_point(d,c,dt,ct,ni,nj,u1,t1,safe_a,safe_b),_oxide19_point(d,c,dt,ct,ni,nj,u1,t0,safe_a,safe_b)]
						var normals := [_oxide19_normal(d,c,dt,ct,ni,nj,u0,t0,safe_a,safe_b),_oxide19_normal(d,c,dt,ct,ni,nj,u0,t1,safe_a,safe_b),_oxide19_normal(d,c,dt,ct,ni,nj,u1,t1,safe_a,safe_b),_oxide19_normal(d,c,dt,ct,ni,nj,u1,t0,safe_a,safe_b)]
						var alpha_a := lerpf(ai,aj,u0)
						var alpha_b := lerpf(ai,aj,u1)
						_quad(surface,points,color,inward,PackedFloat32Array([alpha_a,alpha_a,alpha_b,alpha_b]),normals,0.0,false,PackedFloat32Array([_oxide21_weight(d,c,dt,ct,u0,t0,safe_a,safe_b), _oxide21_weight(d,c,dt,ct,u0,t1,safe_a,safe_b), _oxide21_weight(d,c,dt,ct,u1,t1,safe_a,safe_b), _oxide21_weight(d,c,dt,ct,u1,t0,safe_a,safe_b)]))
			else:
				for layer in range(wall_layers):
					var t0 := float(layer)/float(wall_layers)
					var t1 := float(layer+1)/float(wall_layers)
					var p0 := _wall_surface(d,dt,ni,t0,bow,(data.get("oxide_polish",false) and not data.get("crystal_geometry",false)),block_relief)
					var p1 := _wall_surface(d,dt,ni,t1,bow,(data.get("oxide_polish",false) and not data.get("crystal_geometry",false)),block_relief)
					var q0 := _wall_surface(c,ct,nj,t0,bow,(data.get("oxide_polish",false) and not data.get("crystal_geometry",false)),block_relief)
					var q1 := _wall_surface(c,ct,nj,t1,bow,(data.get("oxide_polish",false) and not data.get("crystal_geometry",false)),block_relief)
					var normals: Array = []
					if data.get("oxide_polish",false):
						normals = [_wall_normal(d,dt,ni,t0,bow,block_relief),_wall_normal(d,dt,ni,t1,bow,block_relief),_wall_normal(c,ct,nj,t1,bow,block_relief),_wall_normal(c,ct,nj,t0,bow,block_relief)]
					_quad(surface,[p0,p1,q1,q0],color,inward,PackedFloat32Array([ai,ai,aj,aj]),normals)
			if data.get("oxide_polish",false):
				for band in range(6):
					var lo := float(band)/6.0
					var hi := float(band+1)/6.0
					_quad(surface,[_oxide_crown_surface(at,dt,lo,oxide_room),_oxide_crown_surface(bt,ct,lo,oxide_room),_oxide_crown_surface(bt,ct,hi,oxide_room),_oxide_crown_surface(at,dt,hi,oxide_room)],color,Vector3.UP,PackedFloat32Array([ai,aj,aj,ai]),[],1.0)
			else: _quad(surface, [at,bt,ct,dt], color, Vector3.UP, PackedFloat32Array([ai,aj,aj,ai]))
			var reveal_alpha := PackedFloat32Array([ai,ai,aj,aj])
			if recessed and bool(data.get("portal_floor_feather", false)):
				var blend := minf(2.0, float(data.wall_thickness) * 0.4)
				reveal_alpha = PackedFloat32Array([ai * smoothstep(0.0,blend,lower[i]),ai * smoothstep(0.0,blend,lower[i]),aj * smoothstep(0.0,blend,lower[j]),aj * smoothstep(0.0,blend,lower[j])])
			var reveal_ink := color * (0.015 if data.get("deep_entrances",false) else 0.22) if recessed else color
			if recessed:
				var midpoint: Vector2 = (inner[i]+inner[j])*0.5
				for socket in data.get("sockets",[]):
					if socket.get("known_light",false) and midpoint.distance_to(socket.center-Vector2(socket.direction)*float(data.get("wall_thickness",5.0)))<float(socket.width)*0.56:
						reveal_ink = Color(0.38,0.28,0.20)
			# A carved, rounded throat shares its lips with the wall; no separate
			# flat portal panel or frame pasted over the surrounding rock.
			var recess := minf(1.4,float(data.get("wall_thickness",5.0))*0.22) if recessed else 0.0
			var throat_bands := 8 if data.get("oxide_polish",false) else 4
			for band in range(throat_bands):
				var t0 := float(band)/float(throat_bands)
				var t1 := float(band+1)/float(throat_bands)
				var p0 := a.lerp(d,t0)+Vector3.UP*sin(PI*t0)*recess
				var p1 := a.lerp(d,t1)+Vector3.UP*sin(PI*t1)*recess
				var q0 := b.lerp(c,t0)+Vector3.UP*sin(PI*t0)*recess
				var q1 := b.lerp(c,t1)+Vector3.UP*sin(PI*t1)*recess
				var depth_ink := reveal_ink
				if recessed and data.get("oxide_polish",false):
					# The lip retains the wall's texture; the far reveal recedes
					# gradually into shadow rather than forming a flat brown panel.
					depth_ink *= lerpf(0.18,1.0,smoothstep(0.0,1.0,(t0+t1)*0.5))
					depth_ink.a=reveal_ink.a
				_quad(surface,[p0,p1,q1,q0],depth_ink,Vector3.DOWN,reveal_alpha,[],0.0,data.get("oxide_polish",false))
			if not closed and (i == 0 or breaks.has(i - 1)): _quad(surface, [a,at,dt,d], Color(color, ai))
			if not closed and (j == outer.size() - 1 or breaks.has(j)): _quad(surface, [b,c,ct,bt], Color(color, aj))
	var teeth := SurfaceTool.new()
	teeth.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tooth_count := 0
	var wall_teeth: Array = [] if (block_relief or oxide_room) else data.get("stalactites", []) + data.get("stalagmites", [])
	for stone in wall_teeth:
		if wall_pass >= 0 and bool(stone.near) != (wall_pass == 1): continue
		_stalactite_mesh(teeth, stone)
		tooth_count += 1
	if supplied_mesh==null: _roof_mesh(surface, data, wall_pass)
	var view := SubViewport.new()
	view.size = Vector2i(1536, 1536)
	view.transparent_bg = true
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var mesh := MeshInstance3D.new()
	var wall_mesh := surface.commit() if supplied_mesh==null else supplied_mesh
	mesh.mesh = _blend_oxide_seams(wall_mesh,true) if supplied_mesh==null and (oxide_room or data.get("oxide_polish",false)) else wall_mesh
	if oxide_room and supplied_mesh==null:
		mesh.mesh = _oxide27_visual_crown(mesh.mesh as ArrayMesh,data)
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.roughness = 1.0
	if not opacity.is_empty(): material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if textured:
		material.albedo_texture = data.get("rock_material_texture", load("res://assets/arches/cave_rock_detail_v1.png"))
		material.uv1_triplanar = true
		material.uv1_scale = Vector3.ONE * 0.025
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var rock_material: Material = material
	var authored_biome_material: bool = preload("res://scripts/biome_art.gd").is_material(material.albedo_texture) and int(data.get("biome_profile",1)) != 1
	if textured and bool(data.get("clean", false)):
		var oxidized := ShaderMaterial.new()
		var rock_shader: Shader = preload("res://shaders/cave_oxidized_rock.gdshader")
		if not opacity.is_empty():
			# Only partial exits need transparency; solid walls retain depth writes.
			rock_shader = Shader.new()
			rock_shader.code = preload("res://shaders/cave_oxidized_rock.gdshader").code.replace("// PARTIAL_GALLERY_ALPHA", "ALPHA = rock_color.a;")
		oxidized.shader = rock_shader
		oxidized.set_shader_parameter("rock_texture", material.albedo_texture)
		oxidized.set_shader_parameter("oxidat14_wall", block_relief or oxide_room)
		oxidized.set_shader_parameter("oxidat21_displacement", oxide_room)
		oxidized.set_shader_parameter("oxidat41_pixel", oxide_room)
		if block_relief or oxide_room:
			oxidized.set_shader_parameter("oxidat15_normal", preload("res://assets/biomes/oxidized/textures/paret_relief_normal_15.png"))
			oxidized.set_shader_parameter("oxidat15_height", preload("res://assets/biomes/oxidized/textures/paret_relief_height_15.png"))
		var biome: int = int(data.get("biome_profile",1))
		var ink: Color = preload("res://scripts/cave_visual_style.gd").profile(biome).rock
		oxidized.set_shader_parameter("oxide_tint",Vector3(ink.r,ink.g,ink.b))
		# Glacial uses the same rock relief and gallery geometry as Oxidized,
		# but its wall texture is neutralized before the cold biome pigment is applied.
		oxidized.set_shader_parameter("neutral_rock",biome!=1)
		if biome==7:
			oxidized.set_shader_parameter("oxide_tint",Vector3(0.68,0.81,0.87))
			oxidized.set_shader_parameter("saturation",0.58)
			oxidized.set_shader_parameter("brightness",0.94)
		oxidized.set_shader_parameter("oxide_polish",bool(data.get("oxide_polish",false)))
		oxidized.set_shader_parameter("crystal_preview",biome==4 and bool(data.get("oxide_polish",false)))
		if biome==4 and bool(data.get("oxide_polish",false)):
			oxidized.set_shader_parameter("oxide_tint",Vector3(0.62,0.77,0.82))
		if authored_biome_material:
			oxidized.set_shader_parameter("neutral_rock",false)
			oxidized.set_shader_parameter("oxide_tint",Vector3.ONE)
			oxidized.set_shader_parameter("saturation",1.0)
		oxidized.set_shader_parameter("portal_floor_feather",bool(data.get("portal_floor_feather",false)))
		if data.get("ceiling_teeth_pilot",false):
			oxidized.set_shader_parameter("ceiling_bounce",0.8)
			oxidized.set_shader_parameter("ceiling_start",float(data.height)*1.25)
		if data.has("cracks"):
			preload("res://scripts/cave_wall_cracks.gd").configure(oxidized, data.cracks)
		rock_material = oxidized
	mesh.material_override = rock_material
	view.add_child(mesh)
	var debris := SurfaceTool.new()
	debris.begin(Mesh.PRIMITIVE_TRIANGLES)
	if _ground_contact_mesh(debris, data.get("contact", {}), wall_pass) > 0:
		var debris_mesh := MeshInstance3D.new()
		debris_mesh.mesh = debris.commit()
		debris_mesh.material_override = rock_material
		view.add_child(debris_mesh)
	if tooth_count > 0:
		var teeth_mesh := MeshInstance3D.new()
		teeth_mesh.mesh = teeth.commit()
		var teeth_material: StandardMaterial3D = material.duplicate()
		# Warm reflected cave light makes the faceted hanging rock legible
		# against its parent wall, while keeping exactly the same rock texture.
		teeth_material.emission_enabled = false
		teeth_material.emission = Color("e88745")
		teeth_material.emission_texture = material.albedo_texture
		teeth_material.emission_energy_multiplier = 0.08
		teeth_mesh.material_override = teeth_material
		if data.get("ceiling_teeth_pilot",false) or (data.get("oxide_polish",false) and rock_material is ShaderMaterial):
			var readable_stone: ShaderMaterial = rock_material.duplicate()
			readable_stone.set_shader_parameter("brightness",1.0 if data.get("oxide_polish",false) else 0.80)
			readable_stone.set_shader_parameter("ceiling_bounce",1.05 if data.get("oxide_polish",false) else 0.70)
			readable_stone.set_shader_parameter("ceiling_start",0.0)
			var ink: Color = preload("res://scripts/cave_visual_style.gd").profile(int(data.get("biome_profile",1))).rock
			readable_stone.set_shader_parameter("oxide_tint",Vector3(ink.r,ink.g,ink.b)*(1.0 if data.get("oxide_polish",false) else 0.92))
			if int(data.get("biome_profile",1))==4 and data.get("oxide_polish",false):
				readable_stone.set_shader_parameter("oxide_tint",Vector3(0.62,0.77,0.82))
				readable_stone.set_shader_parameter("ceiling_bounce",0.58)
			elif int(data.get("biome_profile",1))==7:
				readable_stone.set_shader_parameter("oxide_tint",Vector3(0.68,0.81,0.87))
			readable_stone.set_shader_parameter("saturation",0.42)
			if int(data.get("biome_profile",1))==7:
				readable_stone.set_shader_parameter("saturation",0.58)
			readable_stone.set_shader_parameter("strata_focus",1.0 if data.get("oxide_polish",false) else 0.0)
			if authored_biome_material:
				readable_stone.set_shader_parameter("neutral_rock",false)
				readable_stone.set_shader_parameter("oxide_tint",Vector3.ONE)
				readable_stone.set_shader_parameter("saturation",1.0)
			teeth_mesh.material_override = readable_stone
		view.add_child(teeth_mesh)
	# Square render, orthographic projection identical to the 2D ground map.
	var bounds := Rect2(outer[0], Vector2.ZERO)
	for p in outer: bounds = bounds.expand(p)
	for p in inner: bounds = bounds.expand(p)
	var elevation := asin(0.57)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = maxf(bounds.size.x, bounds.size.y * 0.57 + height * cos(elevation)) + data.width * 0.5
	if bool(data.get("crisp_render", false)):
		# Enough samples for the existing artwork at close zoom, without
		# changing any PNG or continually rerendering on camera movement.
		var pixels := clampi(ceili(camera.size * 8.0 / 256.0) * 256, 1536, 2048)
		view.size = Vector2i(pixels, pixels)
	var aim := Vector3(bounds.get_center().x, height * 0.5, bounds.get_center().y)
	camera.position = aim + Vector3(0, sin(elevation), cos(elevation)) * 500.0
	camera.rotation.x = -elevation
	view.add_child(camera)
	view.set_meta("camera", camera)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-45, -30, 0)
	light.light_energy = 0.75 if bool(data.get("clean", false)) else 1.25
	light.shadow_enabled = true
	light.shadow_bias = 0.035
	light.directional_shadow_max_distance = 650.0
	view.add_child(light)
	# A recessed warm source rakes the underside and the hanging formations.
	# Real shadow maps act only on these authoring meshes, never game data.
	var roof: Array = data.get("roof", [])
	var deepest := -1
	for i in range(roof.size()):
		if deepest < 0 or roof[i].depth > roof[deepest].depth: deepest = i
	if deepest >= 0 and roof[deepest].depth > 0.5:
		var warm := OmniLight3D.new()
		warm.position = Vector3(roof[deepest].point.x, roof[deepest].bottom * 0.55, roof[deepest].point.y + 5.0)
		var warm_biome := int(data.get("biome_profile",1))
		warm.light_color = Color("97ced8") if (warm_biome==4 and data.get("oxide_polish",false)) or warm_biome==7 else Color("ff9854")
		warm.light_energy = 9.0
		warm.omni_attenuation = 0.7
		warm.omni_range = height * 2.8
		warm.shadow_enabled = true
		warm.shadow_bias = 0.04
		if data.get("ceiling_teeth_pilot",false):
			warm.position = Vector3(roof[deepest].point.x,roof[deepest].bottom-6.0,roof[deepest].point.y+8.0)
			warm.light_energy = 4.8 if data.get("oxide_polish",false) else 3.8
			warm.omni_range = 65.0 if data.get("oxide_polish",false) else 55.0
		view.add_child(warm)
	if data.get("ceiling_teeth_pilot",false):
		var bounce := DirectionalLight3D.new()
		bounce.rotation_degrees = Vector3(35,-25,0)
		var bounce_biome := int(data.get("biome_profile",1))
		bounce.light_color = Color("a4d6df") if (bounce_biome==4 and data.get("oxide_polish",false)) or bounce_biome==7 else Color("ffd1a3")
		bounce.light_energy = 1.6
		bounce.shadow_enabled = false
		view.add_child(bounce)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color.WHITE
	environment.environment.ambient_light_energy = 0.42
	view.add_child(environment)
	return view
