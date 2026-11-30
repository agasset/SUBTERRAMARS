extends RefCounted
## A smooth floor shadow through the open throat; never an opaque door sprite.
static func side_view(axis: Vector2) -> float:
	# An oblique sill spans more screen height. The floor shade must reach
	# both jambs before the dark intrados, instead of stopping at its centre.
	return smoothstep(0.25, 0.85, absf(axis.normalized().x))

static func readability_boost(axis: Vector2) -> float:
	var normal := axis.normalized()
	return 1.0+0.75*side_view(normal)+0.45*maxf(0.0,normal.y)

static func sample_alpha(along: float, across: float, width: float, thickness: float, outside: float, oblique: float = 0.0) -> float:
	var start := -thickness
	var full := maxf(1.0,width*0.4)
	var depth := smoothstep(start, full, along)
	var side := 1.0 - smoothstep(0.38,0.51,absf(across))
	var tail := 1.0 - smoothstep(outside + width * 1.2, outside + width * 1.65, along)
	return depth * side * tail * lerpf(0.97,0.995,oblique)

static func mesh(data: Dictionary, glow: bool = false) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var thickness: float = data.wall_thickness
	var outside: float = data.get("outer_depth", 0.0)
	var vertex_base:=0
	for socket in data.sockets:
		var width: float = socket.width
		var axis: Vector2 = socket.direction
		var oblique := side_view(axis)
		var tangent := Vector2(axis.y, -axis.x)
		# The foreground crown projects over the sill. Let the roomward cone
		# reach beyond that opaque silhouette, rather than drawing over it.
		var beam_reach := lerpf(2.2,4.5,clampf(axis.y+oblique*0.15,0.0,1.0))
		var start := -thickness-width*beam_reach if glow else -thickness
		var facing_camera := axis.y < -0.25
		var end := width*0.65 if glow and facing_camera else (0.0 if glow else outside + width * 1.65)
		var half_span := 0.85 if glow else 0.51
		for row in range(25):
			for column in range(13):
				var cell:=Vector2i(column,row)
				var along := lerpf(start, end, float(cell.y) / 24.0)
				var across := lerpf(-half_span, half_span, float(cell.x) / 12.0)
				var p: Vector2 = socket.center + axis * along + tangent * across * width
				var alpha := sample_alpha(along, across, width, thickness, outside,oblique)
				if glow:
					# Spill onto the ROOM floor, away from the inner sill.
					# It never lights the exterior roof or passes through rock.
					var inward_distance := (-along-thickness)/width
					var depth_light := smoothstep(-1.0,-0.25,inward_distance) if facing_camera else smoothstep(-0.25,0.0,inward_distance)
					depth_light *= 1.0-smoothstep(beam_reach*0.55,beam_reach,inward_distance)
					var spread := lerpf(0.30,0.82,clampf(inward_distance/beam_reach,0.0,1.0))
					if data.get("oxide_polish",false):
						depth_light *= exp(-maxf(inward_distance,0.0)*0.38)
						if facing_camera: spread=lerpf(0.23,0.65,clampf(inward_distance/beam_reach,0.0,1.0))
					var grain := 0.93+0.07*sin(p.x*0.7+p.y*0.4)
					alpha = depth_light*(1.0-smoothstep(spread*0.25,spread,absf(across)))*0.46*grain*readability_boost(axis)
					if data.has("inner") and not Geometry2D.is_point_in_polygon(p,data.inner) and not (facing_camera and inward_distance<0.0 and absf(across)<0.45): alpha = 0.0
					surface.set_color(Color(0.64,0.88,1.0,minf(alpha,0.62)) if int(data.get("biome_profile",1))==4 and data.get("oxide_polish",false) else Color(1.0,0.72 if data.get("oxide_polish",false) else 0.86,0.40 if data.get("oxide_polish",false) else 0.60,minf(alpha,0.62)))
				else: surface.set_color(Color(0.012,0.008,0.006,alpha))
				surface.add_vertex(Vector3(p.x, p.y * 0.57, 0))
		for row in range(24):
			for column in range(12):
				for index in [row*13+column,row*13+column+1,(row+1)*13+column+1,row*13+column,(row+1)*13+column+1,(row+1)*13+column]: surface.add_index(vertex_base+index)
		vertex_base+=325
		if glow and data.get("oxide_polish",false):
			# A faint raised dust cone gives the floor spill a visible origin
			# inside the aperture. Composited before opaque rock and objects.
			for row in range(13):
				for column in range(13):
					var cell:=Vector2i(column,row)
					var t := float(cell.y)/12.0
					var u := -1.0+2.0*float(cell.x)/12.0
					var along := -thickness+width*0.20-width*(beam_reach*0.8+0.20)*t
					var p: Vector2 = socket.center+axis*along+tangent*u*width*lerpf(0.10,0.55,t)
					var alpha := 0.22*sqrt(maxf(0.0,sin(PI*t)))*(1.0-t)*(1.0-smoothstep(0.2,1.0,absf(u)))
					if data.has("inner") and t>0.10 and not Geometry2D.is_point_in_polygon(p,data.inner): alpha=0.0
					var lift := width*0.30*(1.0-t)
					surface.set_color(Color(0.64,0.88,1.0,alpha) if int(data.get("biome_profile",1))==4 and data.get("oxide_polish",false) else Color(1.0,0.69,0.34,alpha))
					surface.add_vertex(Vector3(p.x,p.y*0.57-lift*0.8216446921,0))
			for row in range(12):
				for column in range(12):
					for index in [row*13+column,row*13+column+1,(row+1)*13+column+1,row*13+column,(row+1)*13+column+1,(row+1)*13+column]: surface.add_index(vertex_base+index)
			vertex_base+=169
		if glow:
			# A little reflected light IN the carved opening keeps side-facing
			# mouths readable when their floor spill is hidden by the jamb.
			var pilot := preload("res://scripts/portal_wall_pilot.gd")
			var mouth_seed := hash([data.get("opening_detail_seed",27112026),socket.get("corridor_id",socket.center),"mouth"])
			for column in range(33):
				for layer in range(7):
					var cell:=Vector2i(column,layer)
					var u := -1.0+2.0*float(cell.x)/32.0
					var t := float(cell.y)/6.0
					var x := u*width*0.5
					var height := pilot.opening_height(x,width,socket.center,mouth_seed)
					var p: Vector2 = socket.center-axis*thickness+tangent*x
					var alpha := (0.06+0.14*t)*(1.0-smoothstep(0.6,1.0,absf(u)))*readability_boost(axis)
					if data.get("oxide_polish",false): alpha=(0.12-0.09*t)*(1.0-smoothstep(0.6,1.0,absf(u)))*readability_boost(axis)
					surface.set_color(Color(0.56,0.79,0.88,minf(alpha,0.5)) if int(data.get("biome_profile",1))==4 and data.get("oxide_polish",false) else Color(0.88,0.68,0.40,minf(alpha,0.5)))
					surface.add_vertex(Vector3(p.x,p.y*0.57-height*t,0))
			for row in range(6):
				for column in range(32):
					for index in [column*7+row,(column+1)*7+row,(column+1)*7+row+1,column*7+row,(column+1)*7+row+1,column*7+row+1]: surface.add_index(vertex_base+index)
			vertex_base+=231
	return surface.commit()
