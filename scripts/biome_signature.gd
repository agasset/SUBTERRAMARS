extends RefCounted

# Un únic fenomen local per sala. Les coordenades del dibuix són unitats
# projectades sobre el terra. La simulació i l'atzar del món no es modifiquen.
var enabled := true
var site := Vector2.INF
var _key := []
var _scale := 1.0
var _phase := 0.0
var _strength := 0.0
var _clock := 0.0

func _locate(g, room: int, biome: int) -> void:
	if not g._p81_preview.prop_wall_indices.has(room):
		_key=[]
		site=Vector2.INF
		return
	var cave: Dictionary = g.world.caves[room]
	var key := [g.world.seed,g.current_level,biome,room,cave.position]
	if key == _key: return
	_key = key
	site = Vector2.INF
	_phase = float(posmod(hash([g.world.seed,room,"resonance"]),628))/100.0
	var best := -INF
	for i in 72:
		var axis := Vector2.from_angle(_phase+i*2.399963)
		var radius := minf(68.0,cave.radius*0.68)
		var p: Vector2 = cave.position+axis*radius*sqrt((i+0.5)/72.0)
		if not g._point_inside_cave_id(p,room) or g._access_overlaps_object(p,room,12.0): continue
		var gap := minf(28.0,g._distance_to_cave_boundary(p,cave))
		for sites in [g.flora_sites,g.material_sites,g.fauna_sites]:
			if sites.has(room): gap=minf(gap,p.distance_to(sites[room])-7.0)
		if gap<10.0 or not g._fixture_point_is_clear(p,cave,9.0) or not g._segment_is_walkable(p,p,true): continue
		if not g._p81_preview.dust_visible(room,p,0.4): continue
		for lamp in g._room_lamp_locations(cave):
			gap=minf(gap,p.distance_to(lamp)-5.0)
		if gap<10.0: continue
		for offset in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			if not g._p81_preview.dust_visible(room,p+offset*16.0,0.4): gap=minf(gap,11.0)
		var score := gap+minf(32.0,p.distance_to(cave.position))*0.23-absf(p.y-cave.position.y)*0.14
		if g._fauna_ground_is_clear(p,room): score+=12.0
		if score<=best: continue
		site=p
		_scale=clampf(gap/22.0,0.5,1.0)
		best=score

func draw(g, biome: int) -> void:
	if not enabled or g.zoom_level<1.6 or g.taking_field_photo or g._wall_editor_active: return
	var preview=g._p81_preview
	if preview.helmet_mode or preview.diagnostic or not preview.formations_active: return
	if is_instance_valid(g.display_options) and g.display_options.economy(): return
	var room: int=g.current_cave_id
	if room<0 or room>=g.world.caves.size() or room==g.world.entry or g._is_final_room(room): return
	if not g._room_is_fully_lit(room): return
	if biome==13 and g.world.has("geothermal_v1"): return
	_locate(g,room,biome)
	if not site.is_finite() or not g._is_revealed(site) or not preview.dust_visible(room,site,0.4): return
	var center: Vector2=g._world_to_screen(site)
	var unit: float=g.zoom_level*_scale
	if not g.get_viewport_rect().grow(unit*40.0).has_point(center): return
	_clock=float(g.fauna_time)+_phase
	var impact:=0.0
	if g._track_seed==g.world.seed:
		for i in range(g._boot_tracks.size()-1,maxi(-1,g._boot_tracks.size()-9),-1):
			var track: Dictionary=g._boot_tracks[i]
			if track.age>3.0: break
			if track.room!=room: continue
			var distance:=site.distance_to(track.pos)
			var delay:float=track.age-distance/90.0
			if delay<=0.0: continue
			impact=maxf(impact,(1.0-smoothstep(12.0,76.0,distance))*smoothstep(0.0,0.23,delay)*(1.0-smoothstep(0.38,2.1,delay)))
	_strength=clampf(0.47+0.20*sin(_clock*1.35)+impact*0.72,0.0,1.0)
	g.draw_set_transform(center,0.0,Vector2.ONE*unit)
	match biome:
		1: _whirl(g)
		4: _prism(g)
		7: _frost(g)
		10: _fern(g)
		13: _vent(g)
		16: _mycelium(g)
		19: _levitation(g)
		20: _field(g)
	g.draw_set_transform_matrix(Transform2D.IDENTITY)

func _glow(g,p:Vector2,r:float,c:Color):
	g._draw_soft_effect(g,p,r,c)

func _spark(g,p:Vector2,c:Color,r:float):
	_glow(g,p,r*4.0,Color(c,c.a*0.38))
	g.draw_line(p-Vector2.UP*r*1.6,p+Vector2.UP*r*1.6,c,0.38)
	g.draw_line(p-Vector2.RIGHT*r,p+Vector2.RIGHT*r,c,0.38)

func _detail(g,biome:int,id:int,foot:Vector2,width:float,tint:=Color.WHITE):
	var texture:=preload("res://scripts/biome_art.gd").object_texture(biome,id)
	if texture==null: return
	var size:=texture.get_size()*(width/texture.get_width())
	g.draw_texture_rect(texture,Rect2(foot-size*Vector2(0.5,0.93),size),false,tint)

func _whirl(g):
	_detail(g,1,124,Vector2(0,4),21.0,Color.WHITE*0.85)
	var height:=19.0+_strength*19.0
	for i in 44:
		var t:=fposmod(i*0.618+_clock*0.46,1.0)
		var a:=i*2.4+_clock*4.6-t*2.0
		var radius:=3.5+10.0*t*t+2.0*sin(i*35.1)
		var p:=Vector2(cos(a)*radius,sin(a)*radius*0.39-t*height)
		p.x+=sin(t*5.0+_clock)*t*5.0
		var fade:=sin(t*PI)
		_glow(g,p,5.0+t*5.0,Color("aa4420",fade*0.16))
		g.draw_line(p,p+Vector2(-sin(a),cos(a)*0.45)*2.1,Color("ffcf83",fade*0.94),0.42)
	for i in 9:
		var a:=i*2.4+_clock*2.2
		var p:=Vector2(cos(a)*12,sin(a)*6)
		_glow(g,p,6.0,Color("d77a41",0.17))
		g.draw_line(p,p+Vector2(-sin(a),cos(a)*0.45)*1.3,Color("814229",0.76),0.48)

func _prism(g):
	var origin:=Vector2.UP*15.0
	for i in 6:
		var a:=float(i)*0.17-0.44+sin(_clock*0.76)*0.21
		var ray:=Vector2(sin(a),-cos(a))
		var tip:=origin+ray*(19.0+5.0*sin(i+_clock))
		var hue:=Color.from_hsv(0.48+i*0.085,0.52,1.0)
		g.draw_polygon(PackedVector2Array([origin,tip-ray.orthogonal()*1.7,tip+ray.orthogonal()*1.7]),PackedColorArray([Color(hue,0.94*_strength),Color(hue,0),Color(hue,0)]))
		_spark(g,origin.lerp(tip,fposmod(_clock*0.42+i*0.38,1.0)),Color(hue,0.8),0.7)
	_detail(g,4,72,Vector2(0,4),21.0)
	_glow(g,origin,11,Color("aeb6ff",0.58))
	_spark(g,origin,Color.WHITE,2.2)

func _frost(g):
	_detail(g,7,121,Vector2(0,13),29,Color(1,1,1,0.38+_strength*0.44))
	for i in 8:
		var axis:=Vector2.from_angle(i*TAU/8+_phase+sin(i*59.4)*0.33)
		var p:=Vector2.ZERO
		for j in 6:
			var dir:=axis.rotated(0.55*sin(i*17+j*31))
			var tip:=p+dir*Vector2(3.2,1.9)*(1.0+0.32*cos(i*24+j*32.5))
			var alpha:=smoothstep(j*0.12,j*0.12+0.35,_strength+0.20*sin(_clock+i))
			g.draw_line(p,tip,Color("74dfff",alpha*0.52),1.04)
			g.draw_line(p,tip,Color("edffff",alpha),0.32)
			if j in [1,3,4]:
				for side in [-1,1]:
					var end:=tip+dir.rotated(side*0.86)*Vector2(4,2.4)
					g.draw_line(tip,end,Color("bdffff",alpha),0.52)
			if j==4: _spark(g,tip,Color("eaffff",alpha),1.0)
			p=tip
	_glow(g,Vector2.ZERO,14,Color("88faff",0.4))

func _fern(g):
	_detail(g,10,124,Vector2(0,9),32)
	for i in 3:
		var side:=float(i-1)
		var base:=Vector2(side*10,3+absf(side)*2)
		var grow:=clampf(_strength+sin(_clock*1.5+i)*0.16,0,1)
		var width:=(11+13*grow)*(1.15-absf(side)*0.34)
		_detail(g,10,54 if i==1 else 127,base,width)
		var p:=base+Vector2(0,-width*0.68)
		_glow(g,p,8*grow,Color("c4ff60",0.48))
		for k in 8:
			var drift:=fposmod(_clock*0.31+i*0.27+k*0.39,1.0)
			var bud:=p+Vector2(5*sin(i+_clock+k*0.65)+side*drift*4,-16*drift)
			_spark(g,bud,Color("f7ff98",sin(drift*PI)),0.58+0.56*grow)

func _vent(g):
	var burst:=pow(0.5+0.5*sin(_clock*1.9),4.0)*0.55+_strength*0.56
	_detail(g,13,121,Vector2(0,13),29)
	_detail(g,13,51,Vector2(0,3),13)
	for i in 25:
		var t:=fposmod(i*0.718+_clock*0.7,1.0)
		var p:=Vector2(sin(i*18.0+t*4.0)*(2+5*t)+t*t*5,-t*(17.0+burst*23.0))
		_glow(g,p,3.8+t*7.0,Color("ffe1b9",sin(t*PI)*0.34))
		var ember:=Vector2(sin(i*42.0)*t*22.0,-(t-t*t)*(26+burst*63.0)*(0.6+0.4*sin(i)))
		g.draw_line(ember,ember+Vector2(0.3,t-0.5)*2,Color("ffb632",1.0-t),0.68)
	_glow(g,Vector2.UP*4,9,Color("ff9839",0.68))

func _mycelium(g):
	_detail(g,16,123,Vector2(0,13),37)
	for i in 9:
		var angle:=_phase+i*2.4
		var p:=Vector2.ZERO
		for j in 7:
			var dir:=Vector2.from_angle(angle+sin(i*48+j*1.7)*0.67)
			var q:=p+dir*Vector2(3.2,1.95)
			var pulse:=pow(maxf(0.0,cos(_clock*3.6-j*0.85+i*0.55)),4.0)
			g.draw_line(p,q,Color("601b44",0.83),1.1)
			g.draw_line(p,q,Color("ff7bc2",0.53+pulse*0.47),0.42)
			if j in [2,5]:
				var node:=q+dir.rotated(1.25)*3.3
				g.draw_line(q,node,Color("ee6fb2",0.8),0.42)
				g.draw_circle(node,0.41+pulse*_strength*0.68,Color("9effdd"))
				_glow(g,node,4,Color("6dffc9",pulse*0.7))
			p=q
	_detail(g,16,126,Vector2(0,3),12)
	_glow(g,Vector2.ZERO,8,Color("ff579e",_strength))

func _levitation(g):
	var lift:=_strength
	if g.world.has("threshold_orbit_v1"):
		lift=g._threshold.lift(g)
	for i in 7:
		var a:=i*TAU/7+_clock*0.31
		var foot:=Vector2(cos(a)*14,sin(a)*7)
		var r:=1.6+0.95*sin(i*26.6)
		var p:=foot+Vector2.UP*(2.5+lift*(21+sin(_clock*1.8+i)*5))
		_glow(g,foot,4.0,Color("160e0a",0.75))
		g.draw_line(foot,p,Color("e5b05c",0.23),0.34)
		_detail(g,19,126+i%2,p+Vector2.DOWN*r,6.0+3*r)
		_glow(g,p,4,Color("ffb22b",0.24))
		_spark(g,foot,Color("ffcf76"),0.92)
		var next:=Vector2(cos(a+TAU/7)*14,sin(a+TAU/7)*7)
		g.draw_line(foot,next,Color("ffbd51",0.15+lift*0.57),0.39)

func _field(g):
	_detail(g,20,124,Vector2(0,7),23)
	var hub:=Vector2.UP*16
	for i in 3:
		var rot:=i*PI/3+_clock*0.32
		var r:=13.0+_strength*5
		var orbit:=PackedVector2Array()
		for j in 41:
			var a:=j*TAU/40
			orbit.append(hub+Vector2(cos(a)*r,sin(a)*r*0.36).rotated(rot))
		g.draw_polyline(orbit,Color("64efe9",0.44),0.45)
		for j in 11:
			var a:=_clock*2.9+i*2-j*0.11
			var p:=hub+Vector2(cos(a)*r,sin(a)*r*0.36).rotated(rot)
			g.draw_circle(p,1.12-j*0.09,Color("bcffff",1.0-j*0.08))
			if j==0:_glow(g,p,5.0,Color("51fbff",0.8))
	_glow(g,hub,12,Color("56ffe9",0.68))
	_detail(g,20,51,hub+Vector2.DOWN*6.0,13.0)
	_spark(g,hub,Color.WHITE,4.2)
