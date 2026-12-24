extends RefCounted

# Per estrat. Només s'hi desen valors de joc, mai textures ni coordenades de pantalla.
const KEY := "garden_ecology_v1"
const Flora = preload("res://scripts/oxide_organism_sprites.gd")
const UI = preload("res://scripts/interface_theme.gd")
const GROW := 32.0
const RANGE := 24.0

func applicable(g) -> bool:
	return not g.surface_mode and not g.world.is_empty() and not g._procedural_gallery_test and g.current_level>0 and g._biome_at_depth(g.current_level)==10

func _patch(g,room:int,stage:int) -> Dictionary:
	var cave:Dictionary=g.world.caves[room]
	var links:=[]
	for link in g.world.corridors:
		if link.a==room or link.b==room: links.append(link)
	var patch:={"growth":0.0,"oxygen":12.0,"fertile":false,"cool":0.0,"warn":0.0}
	if links.size()>0:
		var link:Dictionary=links[room%links.size()]
		var p:Vector2=g._v117_socket(link,room).entry_inside
		patch.root=p.move_toward(cave.position,10.0)
	if stage<2 or room==g.world.entry: return patch
	for i in 32:
		var p:Vector2=cave.position+Vector2.from_angle(room+i*2.4)*minf(52,cave.radius*0.65)*sqrt((i+1)/32.0)
		if not g._fixture_point_is_clear(p,cave,5.0) or not g._fauna_ground_is_clear(p,room): continue
		var clear:=true
		for sites in [g.flora_sites,g.material_sites,g.fauna_sites]:
			if sites.has(room) and p.distance_to(sites[room])<30: clear=false
		for relic in g.world.get("martian_relics_v1",[]):
			if relic.cave_id==room and p.distance_to(relic.position)<36: clear=false
		if not clear or p.distance_to(patch.get("root",Vector2.INF))<36: continue
		patch.trap=p
		patch.spores=room%2==0
		break
	return patch

func tick(g,delta:float):
	if not applicable(g) or g.health<=0 or g._generation_busy or g._shaft_transition_active or g._intro_playing: return
	var room:int=g.current_cave_id
	if room<0 or room>=g.world.caves.size(): return
	if not g.world.has(KEY):
		g.world[KEY]={"stage":1+(g.current_level-1)%3,"rooms":{},"clock":0.0,"bloom":-1,"spring":0.0,"pollen":-1,"snare":0.0,"mist":0.0}
	var s:Dictionary=g.world[KEY]
	s.clock+=delta
	for key in ["spring","snare","mist"]:
		s[key]=maxf(0,s[key]-delta)
	if not s.rooms.has(room): s.rooms[room]=_patch(g,room,s.stage)
	var a:Dictionary=s.rooms[room]
	var moved:bool=g.unit_position.distance_to(s.get("last",g.unit_position))>0.001
	s.last=g.unit_position
	if not g.explored_caves.has(room) or g._cave_at_position(g.unit_position)!=room: return
	if s.spring<=0: a.growth=minf(GROW,a.growth+delta)
	if a.has("trap"):
		a.cool=maxf(0,a.cool-delta)
		var close:bool=g.unit_position.distance_to(a.trap)<RANGE
		if close and moved and g._running_now() and a.cool<=0 and s.spring<=0:
			if a.warn==0:
				g.game_audio.action("alarm")
				if g._helmet_view_active: g._action_notice("PLANTA REACTIVA · Deixa de córrer")
			a.warn+=delta
			if a.warn>=0.45:
				if a.spores:
					s.mist=3.0
					g._action_notice("ESPORES · Visibilitat reduïda durant 3 s")
				else:
					s.snare=2.5
					g.fatigue=maxf(0,g.fatigue-6)
					g._action_notice("GERRA CARNÍVORA · Camina per evitar-la")
				a.cool=14.0
				a.warn=0.0
		else:
			a.warn=0.0
			if close and a.spores and s.pollen==-1 and not moved and a.cool<=0:
				s.pollen=-2
				a.cool=14.0
				g._action_notice("POL·LEN AL VESTIT · Apropa’t a una planta analitzada",false,"",true)
	if not g.flora_sites.has(room) or not g.analyzed_flora.has(room): return
	var plant:Vector2=g.flora_sites[room]
	var near:bool=g.unit_position.distance_to(plant)<RANGE
	if s.stage>=2 and not a.fertile:
		var passive:bool=g.fauna_sites.has(room) and not g.world.get("predators_v1",{}).has(room) and g._fauna_is_visible_in_room(room) and g._fauna_position(room).distance_to(plant)<RANGE
		if passive or (near and s.pollen!=-1 and s.pollen!=room):
			a.fertile=true
			a.oxygen+=12.0
			if not passive: s.pollen=-1
			g.game_audio.action("complete")
			if s.stage==3 and s.bloom<0:
				s.bloom=room
				s.spring=45.0
				a.oxygen+=24.0
				for patch in s.rooms.values(): patch.growth=0.0
				g._record_expedition_milestone("Floració gegant dels Jardins")
				g._action_notice("FLORACIÓ GEGANT · Arrels i trampes en repòs durant 45 s",true,"",true)
				if not g._isolated_campaign_preview: g._save_active_profile()
			else:
				g._action_notice(("FAUNA POL·LINITZADORA" if passive else "POL·LINITZACIÓ")+" · +12 s d’oxigen a la planta",false,"",true)
		elif near and s.pollen==-1:
			s.pollen=room
			g._action_notice("POL·LEN AL VESTIT · Busca una altra planta analitzada",false,"",true)
	if near and not moved and a.oxygen>0:
		var amount:=minf(minf(4*delta,a.oxygen),g._oxygen_capacity()-g.oxygen_seconds)
		if amount>0:
			a.oxygen-=amount
			g.oxygen_seconds+=amount
			g._update_oxygen_display()

func speed_factor(g) -> float:
	if not g.world.has(KEY) or not applicable(g): return 1.0
	var s:Dictionary=g.world[KEY]
	if s.snare>0: return 0.55
	var a:Dictionary=s.rooms.get(g.current_cave_id,{})
	if a.has("root") and a.growth>=GROW and g.unit_position.distance_to(a.root)<19: return 0.78
	return 1.0

func visible_in_room(g) -> bool:
	return g.world.has(KEY) and applicable(g) and g.analysis_mode and not g.taking_field_photo and not g._wall_editor_active and not g._helmet_view_active and g.explored_caves.has(g.current_cave_id)

func _prune_box(g,p:Vector2) -> Rect2:
	return Rect2(g._world_to_screen(p)-Vector2(70,16*g.zoom_level+21),Vector2(140,21))

func click(g,pixel:Vector2) -> bool:
	if not visible_in_room(g) or g.moving: return false
	var a:Dictionary=g.world[KEY].rooms.get(g.current_cave_id,{})
	if not a.has("root") or a.growth<GROW or g.unit_position.distance_to(a.root)>38 or not _prune_box(g,a.root).has_point(pixel): return false
	a.growth=0.0
	g.game_audio.action("tool")
	g._action_notice("ARRELS PODADES · Pas lliure",false,"",true)
	return true

func _label(g,at:Vector2,title:String,c:Color):
	var font:=UI.body_font()
	var w:=maxf(140,font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+14)
	var box:=Rect2((at-Vector2(w/2,21)).round(),Vector2(w,21))
	g.draw_rect(box,Color("071f20ef"))
	g.draw_rect(box,c,false,1)
	g.draw_string(font,box.position+Vector2(0,15),title,HORIZONTAL_ALIGNMENT_CENTER,w,14,c)

func draw(g):
	if not visible_in_room(g): return
	var s:Dictionary=g.world[KEY]
	var room:int=g.current_cave_id
	var a:Dictionary=s.rooms.get(room,{})
	if a.is_empty(): return
	var z:float=g.zoom_level
	var t:float=s.clock
	var green:=Color("caff83")
	if a.has("root") and a.growth>0:
		var anchor:Vector2=g._world_to_screen(a.root)
		var scale:float=smoothstep(0,GROW,a.growth)
		for i in range(-1,2):
			Flora.draw(g,anchor+Vector2(i*10,abs(i)*2)*z*scale,"falguera_jardi" if i else "espiral_molsa",(4+scale*14)*z,true,Color.WHITE,false,1,t+i+1)
	if a.has("trap") and s.spring<=0:
		var p:Vector2=g._world_to_screen(a.trap)
		var c:=Color("efa2ff") if a.spores else Color("ff996a")
		var active:bool=a.cool<=0
		if active: g._draw_soft_effect(g,p,z*(14+sin(t*6)*2),Color(c,0.4))
		Flora.draw(g,p,"columna_espores" if a.spores else "gerra_rosa",(24 if active else 13)*z,active,Color.WHITE,false,1,t)
		if active and g.unit_position.distance_to(a.trap)<42:
			var anchor:=p-Vector2(0,24*z)
			# Les partides antigues poden tenir una trampa al costat del pedestal.
			for relic in g.world.get("martian_relics_v1",[]):
				if relic.cave_id!=room or g.collected_martian_relics.get(relic.id,false): continue
				var keep:Rect2=g._relic_hit_box(relic.position).grow(6)
				if Rect2(anchor-Vector2(84,21),Vector2(168,21)).intersects(keep):
					anchor.y=keep.position.y
			_label(g,anchor,("ESPORES" if a.spores else "CARNÍVORA")+" · CAMINA",c if a.warn==0 else Color.WHITE)
	if g.flora_sites.has(room) and g.analyzed_flora.has(room):
		var p:Vector2=g._world_to_screen(g.flora_sites[room])
		var giant:bool=s.bloom==room
		var h:=18.0
		if a.fertile:
			h=24+17*smoothstep(0,3,45-s.spring) if giant else 24
			g._draw_soft_effect(g,p-Vector2(0,h*z*0.35),z*h,Color(1,0.64,0.24,0.47))
			Flora.draw(g,p,"flor_anemone" if giant else "flors_fanal_jardi",h*z,true,Color.WHITE,false,1,t)
		if a.oxygen>0:
			for i in (38 if giant else 10):
				var u:=fposmod(t*0.32+i*0.38197,1)
				var q:=p+Vector2(sin(i*3.8+t*1.2)*h*0.45,-u*h*1.2)*z
				g.draw_circle(q,0.52*z,Color(Color("ffe592") if a.fertile else green,sin(PI*u)))
			if g.unit_position.distance_to(g.flora_sites[room])<45:
				_label(g,p-Vector2(0,h*z),("FLORACIÓ" if giant else ("POL·LINITZADA" if a.fertile else "ATURA’T"))+" · O₂ %d s"%ceili(a.oxygen),green)

func draw_mist(g):
	if not visible_in_room(g): return
	var s:Dictionary=g.world[KEY]
	# La flor gegant i les roques poden quedar davant de les arrels.
	var patch:Dictionary=s.rooms.get(g.current_cave_id,{})
	if patch.has("root") and patch.growth>=GROW and g.unit_position.distance_to(patch.root)<=38:
		_label(g,_prune_box(g,patch.root).get_center()+Vector2(0,10.5),"PODA · CLIC DRET",Color("caff83"))
	var t:float=s.clock
	if s.mist>0:
		var rect:Rect2=g.get_viewport_rect()
		# La boirina queda als marges i deixa lliure el centre de la sala.
		var strength:=minf(1,s.mist)
		for i in 64:
			var angle:=i*2.4+t*(0.08+0.02*(i%3))
			var p:=rect.get_center()+Vector2.from_angle(angle)*rect.size*(0.44+0.11*sin(i+t))
			var size:=2.5+sin(i*3+t)
			g.draw_circle(p,size,Color(1.0,0.8,1.0,0.72*strength))
			g._draw_soft_effect(g,p,size*7,Color(0.94,0.52,1.0,0.42*strength))
		var corners:=[rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]
		var edge:=Color(0.63,0.28,0.86,0.48*strength)
		var clear:=Color(edge,0.0)
		for i in 4:
			var a:Vector2=corners[i]
			var b:Vector2=corners[(i+1)%4]
			g.draw_polygon(PackedVector2Array([a,b,b.lerp(rect.get_center(),0.68),a.lerp(rect.get_center(),0.68)]),PackedColorArray([edge,edge,clear,clear]))
