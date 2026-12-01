extends RefCounted

static var shared_depth_shader: Shader
static var shared_color_shader: Shader
## Authoring mesh for a 2D tunnel cover. The procedural floor stays unchanged.
const Pilot = preload("res://scripts/portal_wall_pilot.gd")
const ARCH_STEPS := 12

static func geometry(left: PackedVector2Array, right: PackedVector2Array, thickness: float, seed_value: int, fade_end: bool = false, portal_widths: Vector2 = Vector2.ZERO, sockets: Array = []) -> Dictionary:
	if left.size() < 2 or left.size() != right.size(): return {}
	var outer: Array[PackedVector3Array] = []
	var inner: Array[PackedVector3Array] = []
	var opacity := PackedFloat32Array()
	var cutaway := PackedFloat32Array()
	var lengths := PackedFloat32Array([0.0])
	for i in range(1, left.size()): lengths.append(lengths[-1] + ((left[i] + right[i]) * 0.5).distance_to((left[i - 1] + right[i - 1]) * 0.5))
	var height := 0.0
	var start_width := portal_widths.x if portal_widths.x > 0.0 else left[0].distance_to(right[0])
	var end_width := portal_widths.y if portal_widths.y > 0.0 else left[-1].distance_to(right[-1])
	var phase := float(posmod(seed_value, 997)) * 0.01
	var start_reach := start_width*1.2
	var end_reach := end_width*1.2
	if not sockets.is_empty():
		start_reach = maxf(start_reach,Vector2(sockets[0].get("collar_center",sockets[0].center)-sockets[0].center).length()*3.0)
		if sockets.size()>1 and not sockets[1].is_empty(): end_reach = maxf(end_reach,Vector2(sockets[1].get("collar_center",sockets[1].center)-sockets[1].center).length()*3.0)
	for i in range(left.size()):
		var center := (left[i] + right[i]) * 0.5
		var across := (right[i] - left[i]).normalized()
		var width := left[i].distance_to(right[i])
		var end_blend := smoothstep(0.0, width, minf(lengths[i], lengths[-1] - lengths[i]))
		var start_match := 1.0 - smoothstep(0.0, start_reach, lengths[i])
		var end_match := 0.0 if fade_end else 1.0 - smoothstep(0.0, end_reach, lengths[-1] - lengths[i])
		var join_weight := maxf(start_match, end_match)
		var portal_width := start_width if start_match >= end_match else end_width
		if not sockets.is_empty() and join_weight > 0.0:
			var first := start_match >= end_match
			var socket: Dictionary = sockets[0 if first else 1]
			var axis: Vector2 = socket.direction
			var socket_across := Vector2(axis.y, -axis.x)
			if socket_across.dot(across) < 0.0: socket_across = -socket_across
			var distance := lengths[i] if first else lengths[-1] - lengths[i]
			# Embed the collar into the same wall thickness, instead of placing
			# a separate end face against the room's projected floor edge.
			# Start inside the wall, on the actual gallery floor. Moving the
			# entire roof to the outside face detached it from curved floor edges.
			var landing: Vector2 = socket.center + axis * (distance - thickness * 0.75 * join_weight)
			center = center.lerp(landing, join_weight)
			across = across.lerp(socket_across, join_weight).normalized()
			width = lerpf(width, portal_width, join_weight)
		var outside := PackedVector3Array()
		var inside := PackedVector3Array()
		for j in range(ARCH_STEPS + 1):
			var angle := PI * float(j) / ARCH_STEPS
			var arch := sin(angle)
			var wave := sin(center.x*0.035+center.y*0.028+float(j)*0.35+phase)
			var rough := 1.0+wave*0.045*end_blend*(1.0-join_weight)
			var p := center + across * cos(angle) * (width * 0.5 + thickness) * rough
			# A raised shoulder meets the actual mouth crown, then rounds into
			# the tunnel. Height must not be inferred from a distorted floor span.
			var y := lerpf((width*0.72+thickness)*pow(arch,0.70)*rough,portal_width*0.72*arch+thickness*pow(arch,0.45),join_weight)
			var mouth_height := portal_width*0.72*arch
			if not sockets.is_empty() and join_weight>0.0:
				var socket: Dictionary = sockets[0 if start_match>=end_match else 1]
				if socket.has("profile"):
					var profile: PackedFloat32Array = socket.profile
					var socket_across := Vector2(socket.direction.y,-socket.direction.x)
					var normalized_x := cos(angle)*(1.0 if across.dot(socket_across)>0 else -1.0)
					var sample := (normalized_x*0.5+0.5)*float(profile.size()-1)
					var lower_index := mini(floori(sample),profile.size()-2)
					mouth_height = lerpf(profile[lower_index],profile[lower_index+1],sample-float(lower_index))
					y = lerpf(y,mouth_height+thickness,join_weight)
			# Broad weathered bedding follows the same coordinate system as the
			# room rock. Fade it at the collar; the exact mouth profile wins.
			var bed := y*0.34+center.y*0.085+center.x*0.025+sin(center.x*0.045+center.y*0.035)*1.25
			y+=sin(bed)*0.8*arch*end_blend*(1.0-join_weight)
			y=maxf(y,lerpf(width*0.72*arch,mouth_height,join_weight))
			outside.append(Vector3(p.x, y, p.y))
			height = maxf(height, y)
			p = center + across * cos(angle) * width * 0.5
			inside.append(Vector3(p.x, lerpf(width*0.72*arch,mouth_height,join_weight), p.y))
		outer.append(outside)
		inner.append(inside)
		var reveal := 0.0
		if not sockets.is_empty():
			for end_index in range(sockets.size()):
				var socket: Dictionary = sockets[end_index]
				if not socket.get("known_light",false): continue
				var axis: Vector2 = socket.direction
				var difficulty := maxf(absf(axis.x),maxf(0.0,axis.y))
				var distance := lengths[i] if end_index==0 else lengths[-1]-lengths[i]
				var mouth_width := start_width if end_index==0 else end_width
				# Only the inner collar is cut away. The outside roof remains
				# continuous now that there is no exterior beam to expose.
				var reveal_reach := mouth_width*0.95
				reveal = maxf(reveal,difficulty*(1.0-smoothstep(mouth_width*0.20,reveal_reach,distance)))
		cutaway.append(reveal)
		var collar_alpha := 1.0
		if not sockets.is_empty():
			collar_alpha = 1.0
			if sockets.size() > 1:
				collar_alpha *= 1.0
		opacity.append(collar_alpha * (1.0 - smoothstep(0.65, 1.0, lengths[i] / maxf(0.001, lengths[-1])) if fade_end else 1.0))
	var base := Pilot.gallery_geometry(left, right, thickness, height, height)
	base["clean"] = true
	if fade_end:
		base["opacity"] = PackedFloat32Array()
		for i in range(left.size() * 2): base.opacity.append(opacity[i % left.size()])
	return {"outer_rings": outer, "inner_rings": inner, "opacity": opacity, "base": base, "length": lengths[-1],"mouth_cutaway":cutaway,"beam_sockets":sockets,"portal_widths":Vector2(start_width,end_width)}

static func mesh(data: Dictionary) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cold_biome := int(data.get("base", {}).get("biome_profile", 1)) in [4,7]
	var underside_ink := Color(0.60, 0.74, 0.81) if cold_biome else Color(0.22, 0.20, 0.18)
	var end_ink := Color(0.72, 0.83, 0.88) if cold_biome else Color(0.48, 0.44, 0.40)
	var normals := _outer_normals(data.outer_rings)
	for i in range(data.outer_rings.size() - 1):
		for j in range(ARCH_STEPS):
			var a: Vector3 = data.outer_rings[i][j]
			var b: Vector3 = data.outer_rings[i + 1][j]
			var c: Vector3 = data.outer_rings[i + 1][j + 1]
			var d: Vector3 = data.outer_rings[i][j + 1]
			var color := Color.WHITE
			var alpha := PackedFloat32Array([data.opacity[i], data.opacity[i + 1], data.opacity[i + 1], data.opacity[i]])
			Pilot._quad(surface, [a,b,c,d], color, Vector3.UP, alpha,[normals[i][j],normals[i+1][j],normals[i+1][j+1],normals[i][j+1]],0.45)
			# Hollow underside. It remains a passage, with no floor or end plug.
			a = data.inner_rings[i][j]
			b = data.inner_rings[i][j + 1]
			c = data.inner_rings[i + 1][j + 1]
			d = data.inner_rings[i + 1][j]
			Pilot._quad(surface, [a,b,c,d], underside_ink, Vector3.DOWN, PackedFloat32Array([data.opacity[i],data.opacity[i],data.opacity[i + 1],data.opacity[i + 1]]))
		for edge in [0, ARCH_STEPS]:
			Pilot._quad(surface, [data.outer_rings[i][edge],data.inner_rings[i][edge],data.inner_rings[i + 1][edge],data.outer_rings[i + 1][edge]], Color.WHITE, Vector3.DOWN, PackedFloat32Array([data.opacity[i],data.opacity[i],data.opacity[i + 1],data.opacity[i + 1]]))
	for index in [0, data.outer_rings.size() - 1]:
		# Connected collars are embedded in the room rock. An annular end
		# cap here could protrude as a flat rectangular plate above the mouth.
		var socket_index := 0 if index==0 else 1
		var sockets: Array = data.get("beam_sockets",[])
		if socket_index<sockets.size() and not sockets[socket_index].is_empty(): continue
		for j in range(ARCH_STEPS):
			Pilot._quad(surface, [data.outer_rings[index][j],data.outer_rings[index][j + 1],data.inner_rings[index][j + 1],data.inner_rings[index][j]], Color(end_ink, data.opacity[index]))
	var built := surface.commit()
	return Pilot._blend_oxide_seams(built,true) if data.base.get("oxide_polish",false) else built

static func _outer_normals(rings: Array) -> Array[PackedVector3Array]:
	var result: Array[PackedVector3Array]=[]
	for i in range(rings.size()):
		var row:=PackedVector3Array()
		var center: Vector3=(rings[i][0]+rings[i][-1])*0.5
		for j in range(rings[i].size()):
			var along: Vector3=rings[mini(i+1,rings.size()-1)][j]-rings[maxi(i-1,0)][j]
			var across: Vector3=rings[i][mini(j+1,rings[i].size()-1)]-rings[i][maxi(j-1,0)]
			var normal:=along.cross(across).normalized()
			if normal.dot(Vector3(rings[i][j])-center)<0: normal=-normal
			row.append(normal if normal.length_squared()>0.001 else Vector3.UP)
		result.append(row)
	return result

static func create(data: Dictionary, baked_shell: ArrayMesh = null) -> SubViewport:
	if baked_shell==null: baked_shell=mesh(data)
	var view := Pilot.create(data.base,-1,baked_shell)
	view.size = Vector2i(768, 768)
	# Frame the actual raised shell, including the outward shoulder, rather
	# than the flat floor strip used by the old wall camera.
	var bounds:=Rect2()
	var first:=true
	for ring in data.outer_rings:
		for point in ring:
			var projected:=Vector2(point.x,point.z*0.57-point.y*0.8216446921)
			if first: bounds=Rect2(projected,Vector2.ZERO); first=false
			else: bounds=bounds.expand(projected)
	var camera: Camera3D=view.get_meta("camera")
	var center:=bounds.get_center()
	var aim:=Vector3(center.x,0,center.y/0.57)
	camera.position=aim+Vector3(0,0.57,0.8216446921)*500.0
	camera.size=maxf(bounds.size.x,bounds.size.y)+8.0
	if data.base.get("oxide_polish",false) or int(data.base.get("biome_profile",1)) in [4,7]:
		var bounce:=DirectionalLight3D.new()
		bounce.rotation_degrees=Vector3(35,-25,0)
		var biome := int(data.base.get("biome_profile",1))
		bounce.light_color=Color("a4d6df") if biome in [4,7] else Color("ffd1a3")
		bounce.light_energy=0.42 if biome==7 else 0.58
		bounce.shadow_enabled=false
		view.add_child(bounce)
	for child in view.get_children():
		# The hollow shell already shades through its normals. Its underside
		# must not cast a second, opaque shadow through the transparent image.
		if child is DirectionalLight3D: child.shadow_enabled = false
	var rock := view.get_child(0) as MeshInstance3D
	rock.mesh = baked_shell
	if not data.get("occluders", []).is_empty():
		# Shared depth with the adjoining room walls resolves front/back joins
		# before this cached 2D roof image is composited over the room images.
		var depth_mesh := MeshInstance3D.new()
		depth_mesh.mesh = rock.mesh
		depth_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var depth_material := ShaderMaterial.new()
		if shared_depth_shader == null:
			shared_depth_shader = Shader.new()
			shared_depth_shader.code = "shader_type spatial; render_mode unshaded, cull_disabled, depth_draw_always; void fragment() { ALBEDO = vec3(0.0); ALPHA = 0.0; }"
		depth_material.shader = shared_depth_shader
		depth_material.render_priority = -128
		depth_mesh.material_override = depth_material
		view.add_child(depth_mesh)
		for occluder in data.get("occluders", []):
			var room_depth := MeshInstance3D.new()
			room_depth.mesh = occluder.mesh
			room_depth.position = Vector3(occluder.offset.x, 0.0, occluder.offset.y)
			room_depth.material_override = depth_material
			room_depth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			view.add_child(room_depth)
		var material := rock.material_override as ShaderMaterial
		if shared_color_shader == null:
			shared_color_shader = Shader.new()
			shared_color_shader.code = preload("res://shaders/cave_oxidized_rock.gdshader").code.replace("cull_disabled, specular_disabled", "cull_disabled, specular_disabled, depth_draw_never").replace("// PARTIAL_GALLERY_ALPHA", "ALPHA = rock_color.a;")
		material.shader = shared_color_shader
		material.render_priority = 1
	return view

static func reveal_mesh(size: Vector2, center: Vector2, radius: float) -> ArrayMesh:
	# Apply the moving opening to the cached 2D image, not to the authoring
	# viewport. This avoids re-rendering 3D and keeps alpha local to the roof.
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var vertices := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var steps := 40
	for y in range(steps + 1):
		for x in range(steps + 1):
			var uv := Vector2(float(x), float(y)) / steps
			var p := uv * size
			var distance := ((p - center) / Vector2(1.0, 0.9)).length()
			vertices.append(Vector3(p.x, p.y, 0))
			uvs.append(uv)
			colors.append(Color(1,1,1,lerpf(0.035, 1.0, smoothstep(radius * 0.55, radius, distance))))
	for y in range(steps):
		for x in range(steps):
			var i := y * (steps + 1) + x
			indices.append_array(PackedInt32Array([i, i + 1, i + steps + 1, i + 1, i + steps + 2, i + steps + 1]))
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return result
