extends RefCounted

# Cicle local de la flora visible. No consumeix l'atzar de l'expedició.
static func draw(g, biome: int) -> void:
	var id: int = g.current_cave_id
	if id < 0 or g.taking_field_photo or g._wall_editor_active or g._p81_preview.diagnostic: return
	if g.zoom_level < 2.0 or not g._ground_effects_active() or not g._flora_is_visible_in_room(id): return
	if not g._room_is_fully_lit(id) or g._is_final_room(id): return
	var hub: Vector2 = g.flora_sites[id]
	if not g._is_revealed(hub) or not g._p81_preview.dust_visible(id,hub,0.3): return
	var seed_angle := float(posmod(hash([g.world.seed,id,"bloom"]),628))/100.0
	var t := fposmod(float(g.fauna_time)*0.11+seed_angle,1.0)
	var pulse := sin(PI*t)
	var scale: float = g.zoom_level
	var origin: Vector2 = g._world_to_screen(hub)
	var ink := Color.WHITE
	for i in 7:
		var angle := seed_angle+i*2.4
		var axis := Vector2.from_angle(angle)
		var radius := 10.0+float(i%3)*2.5
		if biome in [1,20]: axis=axis.rotated(t*TAU)
		var target := hub+axis*radius
		if not g._point_inside_cave_id(target,id) or not g._is_revealed(target) or not g._p81_preview.dust_visible(id,target,0.3): continue
		var tip: Vector2 = g._world_to_screen(target)
		var root := origin.lerp(tip,0.5)
		var up := Vector2.UP*scale
		var fade := pulse*0.78
		match biome:
			1:
				var p := origin.lerp(tip,1.0-t*0.55)+up*t*15.0
				g.draw_line(p,p+Vector2(axis.y,-axis.x)*scale,Color("ef9c5b",fade),scale*0.55)
			10:
				var bud := tip+up*pulse*(3.0+i%3)
				g.draw_line(tip,bud,Color("93be64",fade),scale*0.4)
				for petal in 4:
					g.draw_circle(bud+Vector2.from_angle(petal*PI/2)*pulse*scale,pulse*scale*0.62,Color("ffd08c",fade))
			7:
				ink=Color("a7efff",fade)
				var end := root.lerp(tip,pulse)
				g.draw_line(root,end,ink,scale*0.36)
				for side in [-1,1]:
					var branch := root.lerp(end,0.55)
					g.draw_line(branch,branch+(end-branch).rotated(side*0.8),ink,scale*0.29)
			4:
				var peak := tip+up*(4.0+i%4)*pulse
				g.draw_colored_polygon(PackedVector2Array([tip,peak,peak+Vector2.RIGHT*scale]),Color("cfafff",fade*0.65))
				g.draw_line(tip,peak,Color("8cefff",fade),scale*0.35)
			13:
				var steam := tip+up*t*(8.0+i)+Vector2.RIGHT*sin(angle+t*6.0)*scale
				g._draw_soft_effect(g,steam,(1.2+t*3.0)*scale,Color("ffcca1",fade*0.27))
				g.draw_circle(tip+up*t*5.0,scale*0.47,Color("ff9951",fade))
			16:
				ink=Color("fb80be",fade*0.62)
				var joint := root.lerp(tip,0.5)+up*sin(angle)
				g.draw_polyline(PackedVector2Array([root,joint,tip]),ink,scale*0.45)
				g.draw_circle(root.lerp(tip,t),scale*0.86,Color("8cffe6",fade))
			19:
				var rock := tip+up*pulse*(4.0+i%4)
				g.draw_circle(tip,scale,Color("170f11",fade*0.5))
				g.draw_colored_polygon(PackedVector2Array([rock-up,rock+up.rotated(1.3),rock+up*1.5,rock+up.rotated(-1.7)]),Color("755039",fade))
				g.draw_line(rock+up*1.5,rock+up.rotated(-1.7),Color("ffd580",fade),scale*0.55)
			20:
				var orb := tip+up*(5.0+sin(angle+t*TAU)*4.0)
				g.draw_arc(orb,scale*1.2,t*TAU,t*TAU+4.9,10,Color("8df8ff",fade),scale*0.44)
				g.draw_circle(orb,scale*0.44,Color("e2ffff",fade))
