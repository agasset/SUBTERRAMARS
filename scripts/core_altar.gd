extends RefCounted

const Relics = preload("res://scripts/martian_relics.gd")
const Style = preload("res://scripts/cave_visual_style.gd")
const STONE = preload("res://assets/sprites/pedestal_reliquia_pixel_art.png")
const COUNT := 20
const AQUA := Color("61ffec")
const GOLD := Color("ffc47a")

static func radius(game, room: Dictionary) -> float:
	return minf(46.0, game._distance_to_cave_boundary(room.position,room)*0.77)

static func offset(id:int, r:float) -> Vector2:
	return Vector2.UP.rotated(TAU*(id+0.5)/COUNT)*r

# Older worlds can have a specimen at the exact centre. Keep its species,
# room and discovery state, and use the same site for drawing and interaction.
static func reserve(game,room:Dictionary) -> void:
	if room.get("altar_reserved",false):return
	var r:=radius(game,room)
	for sites in [game.flora_sites,game.material_sites]:
		if not sites.has(room.id) or room.position.distance_to(sites[room.id])>r*1.35:continue
		var best:=Vector2.INF
		var score:=-INF
		for i in 48:
			var axis:=Vector2.UP.rotated(TAU*i/48.0)
			for factor in [1.32,1.52,1.72,1.92]:
				var p:Vector2=room.position+axis*r*float(factor)
				if not game._fixture_point_is_clear(p,room) or not game._segment_is_walkable(p,p,true):continue
				var gap:float=game._distance_to_cave_boundary(p,room)
				for other in [game.flora_sites,game.material_sites,game.fauna_sites]:
					if not is_same(sites,other) and other.has(room.id):gap=minf(gap,p.distance_to(other[room.id])-12)
				for relic in game.world.get("martian_relics_v1",[]):
					gap=minf(gap,p.distance_to(relic.position)-12)
				if gap<6.0:continue
				var value:=gap-r*axis.y*0.6+float(factor)*9
				if value>score:
					score=value
					best=p
		if best.is_finite():sites[room.id]=best
	room["altar_reserved"]=true

static func hit(game,room:Dictionary,screen:Vector2) -> int:
	var r:=radius(game,room)
	var best:=-1
	var distance:=INF
	for i in COUNT:
		var center:Vector2=game._world_to_screen(room.position+offset(i,r))-Vector2.DOWN*r*game.zoom_level*(0.08 if game.placed_relics.has(i) else 0.055)
		var d:=center.distance_to(screen)
		if d<distance and d<=maxf(6.0,r*game.zoom_level*0.16):
			best=i
			distance=d
	if best<0 and screen.distance_to(game._world_to_screen(room.position)-Vector2.DOWN*r*game.zoom_level*0.12)<r*game.zoom_level*0.33:
		return COUNT
	return best

static func halo(game,center:Vector2,size:Vector2,color:Color) -> void:
	game.draw_mesh(Style.contact_mesh(),null,Transform2D(Vector2.RIGHT*size.x,Vector2.DOWN*size.y,center),color)

static func plate(game,center:Vector2,r:float,color:Color,outline:=0.0) -> void:
	var points:=PackedVector2Array()
	for i in (41 if outline>0 else 40):
		points.append(center+game._render_project_delta(Vector2.RIGHT.rotated(TAU*i/40.0)*r))
	if outline>0:game.draw_polyline(points,color,outline,true)
	else:game.draw_colored_polygon(points,color)

static func floor_inlay(game,room:Dictionary,r:float) -> void:
	var c:Vector2=game._world_to_screen(room.position)
	var z:float=game.zoom_level
	var size:=r*z
	var power:=float(game.placed_relics.size())/COUNT
	var width:=maxf(1.0,size*0.009)
	halo(game,c,Vector2(1.38,0.82)*size,Color("020814de"))
	plate(game,c,size*1.12,Color("08152295"))
	plate(game,c,size*1.12,Color("977453"),width)
	plate(game,c,size*0.87,Color("446370"),width)
	plate(game,c,size*0.70,Color("193845"))
	plate(game,c,size*0.66,Color("081422"))
	plate(game,c,size*0.69,Color("ba915c").lerp(AQUA,power),width*1.6)
	for i in COUNT:
		var axis:Vector2=game._render_project_delta(offset(i,size))
		var lit:bool=game.placed_relics.has(i)
		game.draw_line(c+axis*0.24,c+axis*0.93,Color("020914"),width*4)
		game.draw_line(c+axis*0.24,c+axis*0.93,AQUA if lit else Color("4a5656"),width*1.25)
		var pin:=c+axis*0.69
		game.draw_circle(pin,width*2.7,GOLD if lit else Color("8d7150"))
		if lit:halo(game,pin,Vector2.ONE*size*0.13,Color(AQUA,0.42))
	plate(game,c,size*0.37,Color("544335"))
	plate(game,c,size*0.34,Color("0f2630"))
	plate(game,c,size*0.31,AQUA if power==1.0 else GOLD,width)
	halo(game,c,Vector2(0.82,0.5)*size,Color(AQUA,0.46*power))

static func draw_piece(game,id:int,foot:Vector2,r:float) -> void:
	var size:float=r*game.zoom_level
	var altar:=id==COUNT
	var placed:bool=not altar and game.placed_relics.has(id)
	var ready:bool=not altar and game.collected_martian_relics.get(id,false)
	var power:=float(game.placed_relics.size())/COUNT
	var sprite:Texture2D=Relics.relic_texture(id) if placed else STONE
	if altar: sprite=game._sanctuary_texture()
	var extent:=sprite.get_size()
	extent*=size*((0.52 if sprite==STONE else 1.05) if altar else (0.25 if placed else 0.175))/maxf(extent.x,extent.y)
	var base:=foot+Vector2.DOWN*extent.y*(0.52 if altar else 0.18)
	halo(game,foot,Vector2(0.72,0.32)*extent.x,Color("010713ef"))
	if placed or ready:
		halo(game,foot,Vector2(0.21,0.13)*size,Color(AQUA if placed else GOLD,0.65))
	var tint:=Color("738a9c")
	if altar or ready:tint=Color.WHITE
	if placed:tint=Color(1.38,1.52,1.55)
	game.draw_texture_rect(sprite,Rect2((base-extent*Vector2(0.5,1.0)).round(),extent),false,tint)
	if not altar:
		if ready and not placed:
			game.draw_circle(base-Vector2.DOWN*extent.y*0.8,maxf(1.0,size*0.017),GOLD)
		return
	var t:float=game.fauna_time
	var active:bool=game.expedition_completed
	var peak:=base-Vector2.DOWN*extent.y*0.79
	var jewel:=peak-Vector2.DOWN*size*(0.11+0.10*power+0.014*sin(t*2.0))
	var h:=size*(0.065+0.065*power)
	var energy:=Color("647787").lerp(AQUA,power)
	halo(game,peak,Vector2(0.39,0.19)*size,Color(AQUA,0.16+power*0.55))
	if active:
		energy=GOLD
		plate(game,jewel,size*(0.21+0.02*sin(t*3)),GOLD,maxf(1.0,size*0.011))
		var top:=peak-Vector2.DOWN*size*0.82
		game.draw_polygon(PackedVector2Array([peak+Vector2.LEFT*h,top+Vector2.LEFT*h*0.4,top+Vector2.RIGHT*h*0.4,peak+Vector2.RIGHT*h]),PackedColorArray([Color(AQUA,0.55),Color(AQUA,0),Color(AQUA,0),Color(AQUA,0.55)]))
		for i in 10:
			var phase:=fposmod(t*0.39+float(i)/10.0,1.0)
			game.draw_circle(peak+Vector2(sin(t+float(i)*4.0)*0.18,-phase*0.78)*size,maxf(1.0,h*0.07),Color(AQUA,1.0-phase))
	halo(game,jewel,Vector2.ONE*h*2.4,Color(energy,0.4+0.5*power))
	var a:=jewel-Vector2.DOWN*h
	var b:=jewel+Vector2.RIGHT*h*0.54
	var c:=jewel+Vector2.DOWN*h
	var d:=jewel-Vector2.RIGHT*h*0.54
	game.draw_colored_polygon(PackedVector2Array([a,b,c,d]),energy.darkened(0.53))
	game.draw_colored_polygon(PackedVector2Array([a,d,jewel]),energy.lightened(0.42))
	game.draw_colored_polygon(PackedVector2Array([d,c,jewel]),energy)
	game.draw_polyline(PackedVector2Array([a,b,c,d,a]),energy,maxf(1.0,size*0.01),true)
