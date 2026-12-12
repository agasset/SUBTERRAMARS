extends "res://scripts/gallery_connection_v3581.gd"
# Single-source gallery renderer; original room motor is untouched.

func _rebuild() -> void:
	var angle: float = fposmod(float(values["angle"]),360.0)
	var theta: float = deg_to_rad(angle)
	var slope: float = deg_to_rad(float(values["slope"]))
	var length: float = values["length"]
	var w: float = values["width"]
	var h: float = values["height"]
	var axis := Vector2(cos(theta),sin(theta))
	var side := Vector2(-axis.y,axis.x)
	var delta := axis*length*cos(slope) + Vector2.UP*length*sin(slope)*0.45
	# Keep source art upright when changing the direction of travel by 180 degrees.
	var reverse: bool = angle >= 180.0
	var canonical_angle: float = fposmod(angle,180.0)
	var direction: float = -1.0 if reverse else 1.0
	var canonical_delta: Vector2 = delta*direction
	var canonical_side: Vector2 = side*direction
	# Near vertical, retain horizontal art cross sections rather than rotating them.
	# Direction and slope still control the actual endpoints continuously.
	var vertical_weight: float = smoothstep(70.0,85.0,canonical_angle)*(1.0-smoothstep(95.0,115.0,canonical_angle))
	canonical_side = canonical_side.lerp(Vector2.LEFT,vertical_weight)
	side = canonical_side*direction
	var a := -delta*0.5
	var b := delta*0.5
	var half := side*w*0.5
	endpoints = PackedVector2Array([a,b,a-half,b-half,a+half,b+half])
	# V35.82: one approved G02 source for every orientation.
	# No G01, no stalactites, no blending between incompatible artwork.
	var extra: Vector2 = ART[2][10] * (h/120.0)
	_bind_reference(2,"a")
	_bind_reference(2,"b")
	art_material.set_shader_parameter("art_mix",0.0)
	art_material.set_shader_parameter("width_px",w)
	art_material.set_shader_parameter("extra_px",extra)
	art_material.set_shader_parameter("show_floor",layers[0])
	art_material.set_shader_parameter("show_negative",layers[2] if reverse else layers[1])
	art_material.set_shader_parameter("show_positive",layers[1] if reverse else layers[2])
	art_material.set_shader_parameter("positive_in_front",canonical_side.y >= 0.0)
	# A single quad, sampled in local projected coordinates. No repeated UVs.
	var lower: float = -w*0.5-extra.x
	var upper: float = w*0.5+extra.y
	var p0: Vector2 = -canonical_delta*0.5+canonical_side*lower
	var p1: Vector2 = canonical_delta*0.5+canonical_side*lower
	var p2: Vector2 = canonical_delta*0.5+canonical_side*upper
	var p3: Vector2 = -canonical_delta*0.5+canonical_side*upper
	art_quad.polygon = PackedVector2Array([p0,p1,p2,p3])
	# The shader derives its local coordinates from the vertex position.
	art_material.set_shader_parameter("delta_px",canonical_delta)
	art_material.set_shader_parameter("side_px",canonical_side)
	bounds = Rect2(p0,Vector2.ZERO).expand(p1).expand(p2).expand(p3)
	status.text = "G02 universal | Angle %.0f | Pendent %.0f | %.0f x %.0f px" % [angle,values["slope"],w,length]
	diag.queue_redraw()

