extends RefCounted

const KEY := "abyss_symbiosis_v1"
const Art = preload("res://scripts/biome_art.gd")
const UI = preload("res://scripts/interface_theme.gd")
const SPORE := Color("ff75b1")
const SAFE := Color("72ffcf")
const LILAC := Color("dcb1ff")
const REACH := 23.0

func applicable(g) -> bool:
	return not g.surface_mode and not g._procedural_gallery_test and not g.world.is_empty() and g.current_level>0 and g._biome_at_depth(g.current_level)==16

func oxygen_factor(g) -> float:
	if not g.world.has(KEY) or not applicable(g): return 1.0
	return 1.20 if g.world[KEY].infected else 1.0

func _site(g,room:int,giant:bool) -> Vector2:
	var cave:Dictionary=g.world.caves[room]
	var start:=posmod(hash([g.seed_value,g.current_level,room,"mycelium"]),628)*0.01
	for i in 48:
		var p:Vector2=cave.position+Vector2.from_angle(start+2.4*i)*minf(cave.radius*0.62,55)*sqrt(i/48.0)
		if not g._fauna_ground_is_clear(p,room): continue
		var clear:=true
		for sites in [g.flora_sites,g.material_sites,g.fauna_sites]:
			if sites.has(room) and p.distance_to(sites[room])<(34 if giant else 24): clear=false
		if clear: return p
	return Vector2.INF

func _prepare(g) -> Dictionary:
	var s:={"stage":1+(g.current_level-1)%3,"sites":{},"exposure":0.0,"infected":false,"dose":false,"plants":{},"immune":0.0,"bond":-1,"host":-1,"calm":false,"clock":0.0,"anger":0.0,"room":-1,"hold":0.0,"action":""}
	if s.stage==3:
		# La sala amfitriona no depèn de l'ordre de descoberta.
		var rooms:Array=g.world.caves.duplicate()
		rooms.sort_custom(func(a,b): return a.radius>b.radius if a.radius!=b.radius else a.id<b.id)
		for cave in rooms:
			if cave.id==g.world.entry or cave.id==g.descent_access: continue
			var p:=_site(g,cave.id,true)
			if not p.is_finite(): continue
			s.host=cave.id
			s.sites[cave.id]=p
			break
	g.world[KEY]=s
	return s

func _passive(g,r:int) -> bool:
	if not g.fauna_sites.has(r) or g.world.get("predators_v1",{}).has(r): return false
	var species:String=g.fauna_species_by_room.get(r,"")
	return not g.FAUNA_SPECIES.get(species.get_slice("~",0),{}).get("predator",false) and g.analyzed_fauna.has(r) and g._fauna_is_visible_in_room(r)

func _clear(s:Dictionary):
	s.exposure=0.0
	s.infected=false

func _save(g):
	if not g._isolated_campaign_preview: g._save_active_profile()

func _expose(g,s:Dictionary,amount:float):
	if s.immune>0 or s.calm: return
	if g._modifier_protects("vestit","abyssal"): amount*=0.5
	if g._modifier_protects("botes","abyssal"): amount*=0.8
	if s.bond>=0: amount*=0.25
	s.exposure=minf(100,s.exposure+amount)
	if s.exposure>=75 and not s.infected:
		s.infected=true
		g.game_audio.action("abyss_pulse")
		g._action_notice("INFECCIÓ · +20% de consum d’oxigen. Usa un antídot o torna a l’entrada.",true,"",true)

func _finish(g,s:Dictionary,r:int):
	match s.action:
		"plant":
			s.plants[r]=true
			s.dose=true
			g.game_audio.action("abyss_cure")
			g._action_notice("ANTÍDOT NATURAL · Clic dret al botó quan hi hagi contaminació",false,"",true)
		"bond":
			s.bond=r
			_clear(s)
			g.game_audio.action("abyss_bond")
			var hint:="SIMBIOSI · La fauna redueix la contaminació un 75%"
			if s.host>=0: hint="SIMBIOSI · La fauna detecta el cor a la sala %02d"%(s.host+1)
			g._action_notice(hint,false,"",true)
		"heart":
			s.calm=true
			_clear(s)
			g._record_expedition_milestone("El cor de l’abisme · La colònia respira al nostre ritme")
			g.game_audio.action("abyss_bond")
			g._action_notice("COR EN CALMA · La colònia deixa d’emetre espores a tot l’estrat",true,"",true)
	s.action=""
	s.hold=0.0
	_save(g)

func tick(g,delta:float):
	if not applicable(g) or g.health<=0 or g._generation_busy or g._shaft_transition_active or g._intro_playing: return
	var s:Dictionary=g.world[KEY] if g.world.has(KEY) else _prepare(g)
	var r:int=g._cave_at_position(g.unit_position)
	var moved:bool=g.unit_position.distance_to(s.get("last",g.unit_position))>0.001
	s.last=g.unit_position
	s.clock+=delta
	s.immune=maxf(0,s.immune-delta)
	s.anger=maxf(0,s.anger-delta)
	if r!=s.room or moved:
		s.action=""
		s.hold=0.0
	s.room=r
	if r==g.world.entry:
		_clear(s)
		return
	if r<0 or not g.explored_caves.has(r): return
	if not s.sites.has(r):
		s.sites[r]=_site(g,r,false) if (r+g.seed_value)%3!=0 else Vector2.INF
	var p:Vector2=s.sites[r]
	var dist:float=g.unit_position.distance_to(p)
	var heart:bool=r==s.host
	var close:bool=heart and dist<43 and not s.calm
	var running:bool=moved and g._running_now()
	var busy:bool=g.mining_cave>=0 or g.bio_scan_room>=0 or g.rockfall_clear_remaining>0 or g.moving
	if close and (running or g.mining_cave>=0):
		if s.anger<=0: g.game_audio.action("abyss_pulse")
		s.anger=3.0
	if close and s.anger>0:
		_expose(g,s,30*delta)
	elif not heart and dist<=REACH:
		_expose(g,s,(28 if running else 16)*delta)
	elif not s.infected:
		s.exposure=maxf(0,s.exposure-3*delta)
	var action:=""
	if not moved and not busy and not s.calm:
		if close and s.anger<=0: action="heart"
		elif not s.dose and not s.plants.has(r) and g.analyzed_flora.has(r) and g.flora_sites.has(r) and g.unit_position.distance_to(g.flora_sites[r])<REACH:
			action="plant"
		elif s.stage>=2 and s.bond<0 and _passive(g,r) and g.unit_position.distance_to(g._fauna_position(r))<32:
			action="bond"
	if action!=s.action:
		s.action=action
		s.hold=0.0
	if action!="":
		s.hold+=delta
		if s.hold>=_duration(s): _finish(g,s,r)
	if _visible(g) and (p.is_finite() or s.action!="" or s.bond>=0): g.queue_redraw()

func _duration(s:Dictionary) -> float:
	if s.action=="heart": return 2.0 if s.bond>=0 else 6.0
	return 1.5 if s.action=="bond" else 2.0

func _visible(g) -> bool:
	return g.world.has(KEY) and applicable(g) and g.analysis_mode and not g.taking_field_photo and not g._wall_editor_active and not g._helmet_view_active and g.current_cave_id==g.selected_cave and g.explored_caves.has(g.current_cave_id)

func panel(g) -> Rect2:
	var view:Rect2=g._view_rect()
	var bottom:=view.end.y-22
	if is_instance_valid(g.navigation_panel) and g.navigation_panel.is_visible_in_tree():
		bottom=g.navigation_panel.get_global_rect().position.y-10
	return Rect2((Vector2(view.get_center().x,bottom)-Vector2(200,63)).round(),Vector2(400,63))

func dose_box(g) -> Rect2:
	return Rect2(panel(g).position+Vector2(248,0),Vector2(152,29))

func click(g,pixel:Vector2) -> bool:
	if not _visible(g) or g.moving or g.health<=0 or not dose_box(g).has_point(pixel): return false
	var s:Dictionary=g.world[KEY]
	if not s.dose or s.calm: return false
	if s.exposure<=0 or g.bio_scan_room>=0 or g.mining_cave>=0 or g.rockfall_clear_remaining>0: return true
	_clear(s)
	s.dose=false
	s.immune=30.0
	g.game_audio.action("abyss_cure")
	g._action_notice("ANTÍDOT · Immunitat durant 30 s",false,"",true)
	_save(g)
	return true

func draw_floor(g):
	if not _visible(g): return
	var s:Dictionary=g.world[KEY]
	var r:int=g.current_cave_id
	var site:Vector2=s.sites.get(r,Vector2.INF)
	if not site.is_finite(): return
	var p:Vector2=g._world_to_screen(site)
	var z:float=g.zoom_level
	var t:float=s.clock
	var giant:bool=s.host==r
	var c:=SAFE if s.calm else (LILAC if giant and s.anger<=0 else SPORE)
	var radius:=43.0 if giant else REACH
	var size:=Vector2(1,g.ISO_VERTICAL_RATIO)*z*radius
	g.draw_texture_rect(Art.object_texture(16,123),Rect2(p-size,size*2),false,Color.WHITE)
	g._draw_soft_effect(g,p,radius*z,Color(c,0.42))
	for i in 36:
		var angle:=i*2.4+t*0.1
		var u:=fposmod(t*0.31+i*0.418,1)
		var q:=p+Vector2.from_angle(angle)*size*(0.6+0.36*sin(i*8.6))+Vector2.UP*(u*15*z)
		g._draw_soft_effect(g,q,z*3,Color(c,sin(PI*u)*0.68))
		g.draw_circle(q,z*0.52,Color(c,sin(PI*u)))

func add_body(g,objects:Array[Dictionary]):
	if not _visible(g): return
	var s:Dictionary=g.world[KEY]
	var p:Vector2=s.sites.get(g.current_cave_id,Vector2.INF)
	if p.is_finite(): objects.append({"kind":"abyss_body","point":p,"sort_y":minf(p.y,g.unit_position.y),"data":p,"order":3.8})

func draw_body(g,p:Vector2):
	var s:Dictionary=g.world[KEY]
	var giant:bool=s.host==g.current_cave_id
	var angry:bool=giant and s.anger>0
	var z:float=g.zoom_level
	var t:float=s.clock
	var anchor:Vector2=g._world_to_screen(p)
	var pulse:=sin(t*(9 if angry else 3))
	var size:=Vector2(22,16)*z if not giant else Vector2(49,54+pulse*2)*z
	if angry: size=Vector2(58,62+pulse*4)*z
	var c:=SAFE if s.calm else (LILAC if giant and not angry else SPORE)
	if giant:
		if angry:
			for i in 3:
				var wave:=fposmod((3.0-s.anger)*0.82+i/3.0,1.0)
				for k in 36:
					var axis:=Vector2(1,g.ISO_VERTICAL_RATIO)*z*43*wave
					var dir:=k*TAU/36+t*0.42
					g.draw_line(anchor+Vector2.from_angle(dir)*axis,anchor+Vector2.from_angle(dir+0.14)*axis,Color("ff698e",1-wave),maxf(1,0.65*z))
		for i in 9:
			var dir:=Vector2.from_angle(i*TAU/9)
			var start:=anchor
			for j in 9:
				var u:=float(j+1)/9
				var end:=anchor+dir.rotated(sin(t*2+i+j*0.5)*0.22)*Vector2(1,0.57)*z*u*(44 if angry else 35)
				end.y-=sin(PI*u)*z*(22 if angry else 5)
				g.draw_line(start,end,Color("471535"),z*(3-u*2))
				g.draw_line(start,end,Color(c,0.65),z*(1.45-u))
				start=end
			g._draw_soft_effect(g,start,4*z,Color(c,0.85))
	var sprite:=47
	if giant: sprite=54 if s.calm else 51
	g.draw_texture_rect(Art.object_texture(16,sprite),Rect2(anchor-size*Vector2(0.5,0.88),size),false)
	var core:=anchor-Vector2(0,size.y*0.38)
	g._draw_soft_effect(g,core,size.x*(0.5+0.08*pulse),Color(c,0.7))
	if giant:
		g._draw_soft_effect(g,core,z*(9+pulse*2),Color(c,0.98))
		g.draw_circle(core,z*(2+0.6*pulse),Color("fff2cb"))
		if angry:
			for j in 35:
				var u:=fposmod(t*1.6+j*0.38197,1)
				var q:=core+Vector2.from_angle(j*2.4)*u*z*31
				g._draw_soft_effect(g,q,3*z,Color(SPORE,1-u))
				g.draw_circle(q,z*0.64,Color("ffc49d",1-u))

func _label(g,box:Rect2,msg:String,c:Color):
	g.draw_rect(box,Color("111325ef"))
	g.draw_rect(box,c,false,1)
	g.draw_string(UI.body_font(),box.position+Vector2(0,box.size.y/2+5),msg,HORIZONTAL_ALIGNMENT_CENTER,box.size.x,15,c)

func draw_status(g):
	if not _visible(g): return
	var s:Dictionary=g.world[KEY]
	var r:int=g.current_cave_id
	var box:=panel(g)
	var site:Vector2=s.sites.get(r,Vector2.INF)
	var z:float=g.zoom_level
	var unit:Vector2=g._world_to_screen(g.unit_position)
	if s.bond>=0:
		var mote:=unit+Vector2(cos(s.clock*2)*9,-13+sin(s.clock*2)*4)*z
		g._draw_soft_effect(g,mote,z*5,Color(SAFE,0.85))
		g.draw_circle(mote,z*0.85,SAFE)
	if s.infected and not g._modifier_protects("casc","abyssal"):
		var screen:Rect2=g.get_viewport_rect()
		for i in 28:
			var edge:=Vector2(screen.size.x*(i%2),screen.size.y*i/28)
			g._draw_soft_effect(g,edge,screen.size.y*0.19,Color(SPORE,0.25+0.09*sin(s.clock*4)))
	var title:="CONTAMINACIÓ %d%%"%ceili(s.exposure)
	if s.immune>0: title="IMMUNITAT · %d s"%ceili(s.immune)
	if s.infected: title="INFECCIÓ · +20% OXIGEN"
	var tag:="ANTÍDOT · CLIC DRET" if s.dose else "SENSE ANTÍDOT"
	var msg:="ANALITZA FLORA PER OBTENIR UN ANTÍDOT"
	var color:=SPORE if s.exposure>0 else LILAC
	if s.stage>=2 and s.bond<0: msg="OBSERVA LA FAUNA PACÍFICA I ATURA’T A PROP"
	if s.bond>=0: msg="SIMBIOSI · 75% MENYS DE CONTAMINACIÓ"
	if s.bond>=0 and s.host>=0: msg="SIMBIOSI · COR DETECTAT A LA SALA %02d"%(s.host+1)
	if site.is_finite() and site.distance_to(g.unit_position)<=REACH: msg="ESPORES · ALLUNYA’T DEL MICELI"
	if g.flora_sites.has(r) and g.analyzed_flora.has(r) and not s.dose and not s.plants.has(r):
		msg="ATURA’T AL COSTAT DE LA PLANTA ANALITZADA"
	if s.infected and not s.dose: msg="BUSCA FLORA O TORNA A L’ENTRADA"
	if s.dose and s.exposure>0: msg="FES SERVIR L’ANTÍDOT PER DESCONTAMINAR-TE"
	elif s.dose and s.stage==1: msg="ANTÍDOT EN RESERVA"
	if s.immune>0: msg="PROTECCIÓ ACTIVA CONTRA LES ESPORES"
	if s.host==r: msg="COR DE L’ABISME · APROPA-T’HI SENSE CÓRRER"
	if s.anger>0 and s.host==r: msg="EL COR REACCIONA · ATURA’T"
	if s.action!="":
		var label:String={"plant":"ANTÍDOT","bond":"SIMBIOSI","heart":"SINCRONITZACIÓ"}[s.action]
		msg="%s · %d%%"%[label,floori(s.hold*100/_duration(s))]
		color=SAFE
		var target:Vector2=site
		if s.action=="plant": target=g.flora_sites[r]
		if s.action=="bond": target=g._fauna_position(r)
		var start:=unit-Vector2(0,8*z)
		var end:Vector2=g._world_to_screen(target)-Vector2(0,(22 if s.action=="heart" else 6)*z)
		g.draw_line(start,end,Color(SAFE,0.8),2.0)
		for i in 4:
			var q:Vector2=end.lerp(start,fposmod(s.clock*0.9+i*0.25,1.0))
			g._draw_soft_effect(g,q,z*3,Color(SAFE,0.75))
			g.draw_circle(q,z*0.45,Color.WHITE)
	if s.calm:
		_label(g,box,"COR EN CALMA · ESTRAT DESCONTAMINAT",SAFE)
		return
	_label(g,Rect2(box.position,Vector2(242,29)),title,color)
	_label(g,dose_box(g),tag,SAFE if s.dose else LILAC)
	_label(g,Rect2(box.position+Vector2(0,33),Vector2(400,30)),msg,color)
