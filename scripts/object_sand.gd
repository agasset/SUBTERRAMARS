extends RefCounted
## Cached floor grains; no source bitmap changes.
static func mesh(width: float, detail_seed: int, foreground: bool, sediment: Color = Color("925e3c")) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = detail_seed
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var radius := width*0.58
	if not foreground:
		for layer in range(3):
			var r := radius*(1.0-float(layer)*0.20)
			for i in range(24):
				var a := TAU*float(i)/24.0
				var b := TAU*float(i+1)/24.0
				var ra := r*(1.0+0.12*sin(a*3.0+float(detail_seed%97)))
				var rb := r*(1.0+0.12*sin(b*3.0+float(detail_seed%97)))
				var pa := Vector2(cos(a)*ra,sin(a)*ra*0.30)
				var pb := Vector2(cos(b)*rb,sin(b)*rb*0.30)
				var tint := Color(sediment,0.18)
				for p in [Vector2.ZERO,pa,pb]:
					surface.set_color(tint if p==Vector2.ZERO else Color(tint,0.0))
					surface.add_vertex(Vector3(p.x,p.y,0))
	for i in range(60 if foreground else 120):
		var x := rng.randf_range(-radius,radius)
		var y := rng.randf_range(0.2,2.8) if foreground else rng.randf_range(-radius*0.28,radius*0.32)
		if absf(x)>radius*0.82 and foreground: continue
		var size := rng.randf_range(0.25,0.65) if foreground else rng.randf_range(0.20,0.65)
		var color := Color(sediment.lightened(0.12),rng.randf_range(0.14,0.32))
		for p in [Vector2(x,y),Vector2(x+size,y),Vector2(x+size,y+size*0.57),Vector2(x,y),Vector2(x+size,y+size*0.57),Vector2(x,y+size*0.57)]:
			surface.set_color(color)
			surface.add_vertex(Vector3(p.x,p.y,0))
	return surface.commit()
