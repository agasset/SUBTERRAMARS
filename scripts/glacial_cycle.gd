extends RefCounted

const KEY := "glacial_cycle_v1"
const Art = preload("res://scripts/biome_art.gd")
const UI = preload("res://scripts/interface_theme.gd")
const RADIUS := 13.0
const LAMP_RADIUS := 14.0
const WARM := Color("ffce82")
const COLD := Color("a9edff")

func applicable(g) -> bool:
	return not g.surface_mode and not g.world.is_empty() and not g._procedural_gallery_test and g.current_level>0 and g._biome_at_depth(g.current_level)==7

func frozen(g) -> bool:
	return g.world.has(KEY) and applicable(g) and g.world[KEY].frozen

# Mateixos fanals que a la vista de joc. Els drons encara en vol no escalfen.
func lamps(g,room:int,include_pending:=false) -> Array[Vector2]:
	var result:Array[Vector2]=[]
	var cave:Dictionary=g.world.caves[room]
	var spatial:bool=g._p81_enabled and is_instance_valid(g._p81_preview)
	if not spatial and not g._room_lamps_displayed(room): return result
	var anchors:Array=g._room_3d_installed_lamps(cave) if spatial else g._room_lamp_locations(cave)
	for point in anchors:
		if not include_pending and not g._room_lamp_delivered(room,point): continue
		if not spatial and g._access_overlaps_object(point,room,14): continue
		result.append(point)
	return result

func _plate(g,room:int) -> Dictionary:
	var cave:Dictionary=g.world.caves[room]
	var start:=posmod(hash([g.seed_value,g.current_level,room]),360)*PI/180
	var lights:=lamps(g,room,true)
	for i in 72:
		var p:Vector2=cave.position+Vector2.from_angle(start+i*2.4)*minf(cave.radius*0.72,66)*sqrt(i/72.0)
		if g._distance_to_cave_boundary(p,cave)<15 or not g._segment_is_walkable(p,p,true): continue
		if not g._fixture_point_is_clear(p,cave,6.0) or not g._fauna_ground_is_clear(p,room): continue
		var clear:=true
		for lamp in lights:
			if p.distance_to(lamp)<RADIUS+LAMP_RADIUS+1: clear=false
		for sites in [g.flora_sites,g.material_sites,g.fauna_sites]:
			if sites.has(room) and p.distance_to(sites[room])<22: clear=false
		if clear: return {"point":p,"crack":0.0,"melted":false}
	return {}

func _thaw(g,s:Dictionary,plate:Dictionary,room:int):
	plate.melted=true
	s.charge=0.0
	s.hold=0.0
	s.temp=37.0
	g.game_audio.action("complete")
	if s.stage==3 and s.source<0:
		s.source=room
		s.pulse=60.0
		g._record_expedition_milestone("Desglaç de les Galeries Glacials")
		g._action_notice("DESGLAÇ · Font termal oberta. Tot l’estrat s’escalfa durant 60 s",true,"",true)
	else:
		g._action_notice("GEL FOS · Refugi tèrmic permanent",false,"",true)

func tick(g,delta:float):
	if not applicable(g) or g.health<=0 or g._generation_busy or g._shaft_transition_active or g._intro_playing: return
	if not g.world.has(KEY):
		g.world[KEY]={"stage":1+(g.current_level-1)%3,"temp":37.0,"charge":0.0,"hold":0.0,"frozen":false,"rooms":{},"source":-1,"pulse":0.0,"clock":0.0,"warm":false,"room":-1}
	var s:Dictionary=g.world[KEY]
	s.clock+=delta
	s.pulse=maxf(0,s.pulse-delta)
	var room:int=g._cave_at_position(g.unit_position)
	var moved:bool=g.unit_position.distance_to(s.get("last",g.unit_position))>0.001
	s.last=g.unit_position
	if s.room!=room:
		s.hold=0.0
		s.room=room
	var icy:bool=room>=0 and g._room_environment(room)=="gel"
	var lit:bool=room>=0 and g.explored_caves.has(room)
	var heat:bool=room==g.world.entry or s.pulse>0
	if lit and not heat:
		for lamp in lamps(g,room):
			if g.unit_position.distance_to(lamp)<=LAMP_RADIUS:
				heat=true
				break
	if lit and icy and s.stage>=2 and not s.rooms.has(room):
		s.rooms[room]=_plate(g,room)
	var plate:Dictionary=s.rooms.get(room,{})
	var near:bool=not plate.is_empty() and g.unit_position.distance_to(plate.point)<=RADIUS
	var insulated:bool=g._modifier_protects("vestit","gel")
	if near and plate.melted: heat=true
	var thawed:=false
	if near and not plate.melted and s.pulse<=0:
		if plate.crack>=0 and moved and g._running_now() and not g._modifier_protects("botes","gel"):
			if plate.crack<=0: g.game_audio.action("alarm")
			plate.crack+=delta
			if plate.crack>=0.55:
				plate.crack=-10.0
				s.temp-=0.4 if insulated else 1.2
				g._action_notice("GEL TRENCAT · Camina o equipa els grampons")
		elif plate.crack>0:
			plate.crack=0.0
		if not moved and s.charge>=2.0:
			s.hold+=delta
			if s.hold>=2.5:
				_thaw(g,s,plate,room)
				thawed=true
				heat=true
		else: s.hold=0.0
	else:
		s.hold=0.0
		if not plate.is_empty() and plate.crack>0: plate.crack=0.0
	if not plate.is_empty() and plate.crack<0:
		plate.crack=minf(0,plate.crack+delta)
	s.warm=heat
	if heat:
		s.temp+=0.42*delta
		if not moved and not thawed: s.charge=minf(2,s.charge+delta)
	elif icy:
		s.temp-=delta*(0.024+0.006*s.stage)*(0.25 if insulated else 1.0)
	else:
		s.temp+=0.065*delta
	s.temp=clampf(s.temp,34.5,37)
	if not s.frozen and s.temp<=35:
		s.frozen=true
		g.game_audio.action("alarm")
		g._action_notice("CONGELACIÓ · Busca un fanal. Podràs córrer a 36 °C")
	elif s.frozen and s.temp>=36:
		s.frozen=false
		g._action_notice("TEMPERATURA RECUPERADA · Ja pots córrer",false,"",true)
	if thawed and not g._isolated_campaign_preview: g._save_active_profile()

func _visible(g) -> bool:
	return g.world.has(KEY) and applicable(g) and g.analysis_mode and not g.taking_field_photo and not g._wall_editor_active and not g._helmet_view_active

func draw_floor(g):
	if not _visible(g): return
	var s:Dictionary=g.world[KEY]
	var a:Dictionary=s.rooms.get(g.current_cave_id,{})
	if a.is_empty() or not g.explored_caves.has(g.current_cave_id): return
	var p:Vector2=g._world_to_screen(a.point)
	var z:float=g.zoom_level
	var t:float=s.clock
	var hot:bool=a.melted or s.pulse>0
	var c:=WARM if hot else COLD
	g._draw_soft_effect(g,p,24*z,Color(c,0.6))
	var size:=Vector2(28,16)*z
	var sprite:=37 if hot else (119 if a.crack!=0 else 33)
	g.draw_texture_rect(Art.object_texture(7,sprite),Rect2(p-size/2,size),false,Color.WHITE)
	if hot:
		g._draw_soft_effect(g,p,15*z,Color(1,0.58,0.2,0.95))
		for i in 26:
			var u:=fposmod(t*0.45+i*0.618,1)
			var q:=p+Vector2(sin(i*3.4+t)*10,-u*24)*z
			g._draw_soft_effect(g,q,z*(2+u*6),Color(WARM,0.65*sin(PI*u)))
			g.draw_circle(q,z*0.4,Color(WARM,sin(PI*u)))
	else:
		for i in 12:
			var angle:=i*TAU/12
			g.draw_line(p+Vector2.from_angle(angle)*size*0.49,p+Vector2.from_angle(angle+0.27)*size*0.49,Color(COLD,0.68),1.5)

func _tag(g,p:Vector2,title:String,c:Color):
	var font:=UI.body_font()
	var width:=font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+20
	var box:=Rect2((p-Vector2(width/2,12)).round(),Vector2(width,25))
	g.draw_rect(box,Color("071823ed"))
	g.draw_rect(box,c,false,1)
	g.draw_string(font,box.position+Vector2(10,18),title,HORIZONTAL_ALIGNMENT_LEFT,-1,15,c)

func draw_status(g):
	if not _visible(g): return
	var s:Dictionary=g.world[KEY]
	var rect:Rect2=g._view_rect()
	var centre:=rect.get_center()
	var freeze:=1.0-smoothstep(34.5,36.2,s.temp)
	if freeze>0 and not g._modifier_protects("casc","gel"):
		var screen:Rect2=g.get_viewport_rect()
		for i in 85:
			var origin:=Vector2(screen.position.x if i%2==0 else screen.end.x,screen.size.y*fposmod(i*0.618,1))
			var tip:=origin+Vector2(1 if i%2==0 else -1,sin(i*1.76))*freeze*(20+85*absf(sin(i*2.7)))
			g._draw_soft_effect(g,origin,freeze*130,Color(COLD,0.28*freeze))
			g.draw_line(origin,tip,Color(COLD,0.65*freeze),2)
			for j in 3:
				var branch:=origin.lerp(tip,0.22+0.22*j)
				g.draw_line(branch,branch+(tip-origin).rotated(0.8)*0.4,Color(COLD,0.6*freeze),1.5)
				g.draw_line(branch,branch+(tip-origin).rotated(-0.8)*0.4,Color(COLD,0.6*freeze),1.5)
	var msg:="%.1f °C"%s.temp
	if s.pulse>0: msg+=" · DESGLAÇ %d s"%ceili(s.pulse)
	elif s.frozen: msg+=" · CONGELACIÓ · BUSCA UN FANAL"
	elif s.warm: msg+=" · ESCALFOR"
	elif s.temp<36: msg+=" · APROPA’T A UN FANAL"
	if s.stage>=2:
		msg+=" · CALOR %d%%"%floori(s.charge*50)
	var bottom:=rect.end.y-44
	if is_instance_valid(g.navigation_panel) and g.navigation_panel.is_visible_in_tree():
		bottom=g.navigation_panel.get_global_rect().position.y-22
	_tag(g,Vector2(centre.x,bottom),msg,WARM if s.warm else COLD)
	var a:Dictionary=s.rooms.get(g.current_cave_id,{})
	if a.is_empty() or not g.explored_caves.has(g.current_cave_id): return
	var title:="GEL FRÀGIL · CAMINA"
	if a.melted: title="FONT TERMAL" if s.source==g.current_cave_id else "REFUGI TÈRMIC"
	elif s.pulse>0: return
	elif s.hold>0: title="DESCONGELANT · %d%%"%floori(s.hold*40)
	elif s.charge>=2: title="ATURA’T SOBRE EL GEL"
	elif a.crack<0: title="GEL TRENCAT"
	elif g.unit_position.distance_to(a.point)<=RADIUS: title="CARREGA CALOR AL FANAL"
	_tag(g,g._world_to_screen(a.point)-Vector2(0,22*g.zoom_level),title,WARM if a.melted else COLD)
