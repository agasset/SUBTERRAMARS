extends RefCounted

const KEY := "geothermal_v1"
const Art = preload("res://scripts/biome_art.gd")
const UI = preload("res://scripts/interface_theme.gd")
const HOT := Color("ffac60")
const COLD := Color("78edff")
const RED := Color("ff785a")
const REACH := 27.0

func applicable(g) -> bool:
	return not g.surface_mode and not g._procedural_gallery_test and not g.world.is_empty() and g.current_level>0 and g._biome_at_depth(g.current_level)==13

func effort(g) -> float:
	if not g.world.has(KEY) or not applicable(g): return 1.0
	return 1.65 if g.world[KEY].overheated else 1.0

func _site(g,room:int) -> Dictionary:
	var cave:Dictionary=g.world.caves[room]
	var angle:=posmod(hash([g.seed_value,g.current_level,room,"vent"]),628)*0.01
	var lamps:Array=g._room_3d_installed_lamps(cave) if g._p81_enabled and is_instance_valid(g._p81_preview) else g._room_lamp_locations(cave)
	for i in 48:
		var p:Vector2=cave.position+Vector2.from_angle(angle+2.4*i)*minf(57,cave.radius*0.65)*sqrt(i/48.0)
		if not g._fauna_ground_is_clear(p,room): continue
		var clear:=true
		for lamp in lamps:
			if p.distance_to(lamp)<18: clear=false
		for sites in [g.flora_sites,g.material_sites,g.fauna_sites]:
			if sites.has(room) and p.distance_to(sites[room])<22: clear=false
		if clear:
			return {"p":p,"phase":"idle","left":4.0+fposmod(angle,3.0),"relieved":false}
	return {}

func _change(g,s:Dictionary,a:Dictionary):
	match a.phase:
		"idle":
			if s.stage==3 and s.pressure>=100:
				a.phase="warning"
				a.large=true
				a.left=5.0
				g._action_notice("ERUPCIÓ EN 5 s · Allunya’t del guèiser",true,"",true)
			else:
				a.phase="warning"
				a.large=false
				a.left=2.8
				if not _visible(g): g._action_notice("GUÈISER · Raig de vapor en 3 s",false,"",true)
			g.game_audio.action("alarm")
		"warning":
			var blast:bool=a.large
			a.phase="blast" if blast else "jet"
			a.left=4.0 if blast else 2.2
			if blast:
				s.pressure=0.0
				s.eruptions+=1
			elif s.stage>=2:
				s.pressure=minf(100,s.pressure+25)
			g.game_audio.action("vent_blast" if blast else "vent_hiss")
		"jet","blast":
			a.phase="cool"
			a.left=5.0
		"cool":
			a.phase="idle"
			a.left=7.0-0.045*s.pressure

func _heat(g,s:Dictionary,amount:float):
	if amount>0 and g._modifier_protects("vestit","calent"): amount*=0.35
	s.heat=clampf(s.heat+amount,0,100)
	if s.heat>=85 and not s.overheated:
		s.overheated=true
		g._action_notice("SOBREESCALFAMENT · Atura’t fora del raig fins al 50%")
	elif s.overheated and s.heat<=50:
		s.overheated=false
		g._action_notice("VESTIT REFREDAT · Esforç normal",false,"",true)

func tick(g,delta:float):
	if not applicable(g) or g.health<=0 or g._generation_busy or g._shaft_transition_active or g._intro_playing: return
	if not g.world.has(KEY):
		g.world[KEY]={"stage":1+(g.current_level-1)%3,"heat":0.0,"overheated":false,"pressure":0.0,"rooms":{},"clock":0.0,"eruptions":0,"released":0,"stable":false}
	var s:Dictionary=g.world[KEY]
	var room:int=g._cave_at_position(g.unit_position)
	var entered:bool=s.get("room",-1)!=room
	s.room=room
	var moved:bool=g.unit_position.distance_to(s.get("last",g.unit_position))>0.001
	s.last=g.unit_position
	s.clock+=delta
	# La pressió és de l'estrat. Un avís ja iniciat conserva el radi anunciat.
	if s.stage>=2 and not s.stable and room!=g.world.entry and not s.rooms.get(room,{}).get("relieved",false):
		s.pressure=minf(100,s.pressure+delta*2.5)
	if room<0 or g._room_environment(room)!="calent":
		_heat(g,s,-9*delta)
		return
	var rate:= -3.0
	if moved: rate=3.0 if g._running_now() else 0.6
	if g.mining_cave>=0: rate=4.0
	if rate>0 and g._modifier_protects("botes","calent"): rate*=0.6
	if not g.explored_caves.has(room):
		_heat(g,s,rate*delta)
		return
	if not s.rooms.has(room): s.rooms[room]=_site(g,room)
	var a:Dictionary=s.rooms[room]
	if a.is_empty():
		_heat(g,s,rate*delta)
		return
	var dist:float=g.unit_position.distance_to(a.p)
	if a.relieved or s.stable:
		_heat(g,s,(-18 if dist<=REACH else minf(rate,0))*delta)
		return
	# El raig d'una sala abandonada ja ha acabat. Un avís interromput
	# torna a començar amb la pressió actual de l'estrat.
	if entered:
		if a.phase in ["jet","blast"]: _change(g,s,a)
		elif a.phase=="warning":
			a.phase="idle"
			_change(g,s,a)
	# Integra cada tram per separat, també quan un fotograma travessa una transició.
	var remaining:=delta
	while remaining>0:
		var span:=minf(remaining,a.left)
		var local:=rate
		if a.phase=="jet" and dist<=17: local=27.0
		if a.phase=="blast" and dist<=32: local=35.0
		if a.phase=="cool" and dist<=REACH: local=-20.0
		_heat(g,s,local*span)
		remaining-=span
		a.left-=span
		if a.left<=0: _change(g,s,a)
	if _visible(g): g.queue_redraw()

func _visible(g) -> bool:
	return g.world.has(KEY) and applicable(g) and g.analysis_mode and not g.taking_field_photo and not g._wall_editor_active and not g._helmet_view_active and g.current_cave_id==g.selected_cave and g.explored_caves.has(g.current_cave_id)

func panel(g) -> Rect2:
	var view:Rect2=g._view_rect()
	var bottom:=view.end.y-22
	if is_instance_valid(g.navigation_panel) and g.navigation_panel.is_visible_in_tree():
		bottom=g.navigation_panel.get_global_rect().position.y-10
	return Rect2((Vector2(view.get_center().x,bottom)-Vector2(184,61)).round(),Vector2(368,61))

func _can_bleed(g,s:Dictionary,a:Dictionary) -> bool:
	return s.stage>=2 and not s.stable and not a.is_empty() and not a.relieved and a.phase=="cool" and g.unit_position.distance_to(a.p)<=REACH and g._cave_at_position(g.unit_position)==g.current_cave_id

func click(g,pixel:Vector2) -> bool:
	if not _visible(g) or g.moving or g.health<=0 or not panel(g).has_point(pixel): return false
	var s:Dictionary=g.world[KEY]
	var a:Dictionary=s.rooms.get(g.current_cave_id,{})
	if not _can_bleed(g,s,a) or g.mining_cave>=0 or g.bio_scan_room>=0 or g.rockfall_clear_remaining>0: return false
	a.relieved=true
	s.pressure=0.0
	s.released+=1
	_heat(g,s,-100)
	g.game_audio.action("vent_bleed")
	if s.stage==3 and s.released>=2:
		s.stable=true
		g._record_expedition_milestone("Fractures estabilitzades · Dues sortides de pressió obertes")
		g._action_notice("ESTRAT ESTABILITZAT · S’han aturat les erupcions",true,"",true)
	else:
		g._action_notice("PRESSIÓ ALLIBERADA · Refugi permanent en aquesta sala",false,"",true)
	if not g._isolated_campaign_preview: g._save_active_profile()
	return true

func draw_vent(g):
	if not _visible(g): return
	var s:Dictionary=g.world[KEY]
	var a:Dictionary=s.rooms.get(g.current_cave_id,{})
	if a.is_empty(): return
	var phase:String="safe" if a.relieved or s.stable else a.phase
	var p:Vector2=g._world_to_screen(a.p)
	var z:float=g.zoom_level
	var t:float=s.clock
	var blast:bool=phase=="blast" or (phase=="warning" and a.large)
	var cold:=phase in ["safe","cool"]
	var jet:=phase in ["jet","blast"]
	var c:=COLD if cold else (RED if blast else HOT)
	var size:=Vector2(30,17)*z
	g.draw_texture_rect(Art.object_texture(13,121),Rect2(p-size/2,size),false,Color.WHITE)
	g._draw_soft_effect(g,p,z*19,Color(c,0.82 if jet or cold else 0.42))
	if phase!="idle":
		var radius:=REACH if cold else (32.0 if blast else 17.0)
		for j in 28:
			var angle:=j*TAU/28+t*0.12
			var axis:=Vector2(radius,radius*g.ISO_VERTICAL_RATIO)*z
			var alpha:=0.85+0.15*sin(t*12) if phase=="warning" else 0.7
			g.draw_line(p+Vector2.from_angle(angle)*axis,p+Vector2.from_angle(angle+0.17)*axis,Color(c,alpha),maxf(1.5,z*0.52))
		if phase=="warning":
			var pulse:=fposmod(t*1.35,1)
			g._draw_soft_effect(g,p,radius*z*pulse,Color(c,0.65*(1-pulse)))
func add_plume(g,objects:Array[Dictionary]):
	if not _visible(g): return
	var s:Dictionary=g.world[KEY]
	var a:Dictionary=s.rooms.get(g.current_cave_id,{})
	if a.is_empty(): return
	objects.append({"kind":"steam_plume","point":a.p,"sort_y":minf(a.p.y,g.unit_position.y),"order":3.8,"data":a})

func draw_plume(g,a:Dictionary):
	var s:Dictionary=g.world[KEY]
	var phase:String="safe" if a.relieved or s.stable else a.phase
	var p:Vector2=g._world_to_screen(a.p)
	var z:float=g.zoom_level
	var t:float=s.clock
	var blast:=phase=="blast"
	var jet:=phase in ["jet","blast"]
	var c:=COLD if phase in ["safe","cool"] else HOT
	var height:=48.0 if jet else (18.0 if phase=="warning" else 9.0)
	if phase=="blast": height=64
	for j in (44 if jet else 16):
		var u:=fposmod(t*(0.94 if jet else 0.62)+j*0.618,1)
		var q:=p+Vector2(sin(j*2.7+t)*(2+u*7),-u*height)*z
		var mist:=Color("ffdfb4") if jet else c
		g._draw_soft_effect(g,q,z*(2+u*8),Color(mist,sin(u*PI)*(0.47 if jet else 0.26)))
	if jet:
		if blast:
			for j in range(-2,3):
				var reach:float=(46-abs(j)*10)*(1+0.24*sin(14*t+j*2))
				for k in 18:
					var h:=k/18.0
					var q:=p+Vector2(j*(1+5*h)+sin(11*t+j+7*h)*h*4,-reach*h)*z
					var flame:=Color("fff59b").lerp(Color("ff4812"),h)
					g._draw_soft_effect(g,q,z*(6.0-3*h),Color(flame,0.8-0.42*h))
					g.draw_circle(q,z*(1.9-1.6*h),Color(flame,0.93-h*0.45))
		for j in (46 if blast else 20):
			var u:=fposmod(j*0.38197+t*(0.75+0.18*sin(j)),1.0)
			var spread:=sin(j*3.82)*(32 if blast else 17)
			var q:=p+Vector2(spread*u,-4*u*(1-u)*height*(0.46+0.38*sin(j)))*z
			g.draw_line(q,q+Vector2(0.35,2*u-1)*z*2,Color("ffbb52",1-u),z*0.64)
			g._draw_soft_effect(g,q,z*2,Color("ff5424",1-u))

func _label(g,box:Rect2,msg:String,c:Color):
	g.draw_rect(box,Color("111725ed"))
	g.draw_rect(box,c,false,1)
	g.draw_string(UI.body_font(),box.position+Vector2(0,box.size.y/2+5),msg,HORIZONTAL_ALIGNMENT_CENTER,box.size.x,15,c)

func draw_status(g):
	if not _visible(g): return
	var s:Dictionary=g.world[KEY]
	var a:Dictionary=s.rooms.get(g.current_cave_id,{})
	if a.is_empty() and s.heat<1 and s.pressure==0: return
	var box:=panel(g)
	var title:="CALOR %d%%"%floori(s.heat)
	if s.stage>1: title+=" · PRESSIÓ %d%%"%int(s.pressure)
	if s.stage==3: title+=" · VÀLVULES %d/2"%mini(2,s.released)
	var msg:="ATURA’T PER REFREDAR EL VESTIT"
	var c:=HOT
	if s.stable or a.get("relieved",false):
		msg="ESTRAT ESTABILITZAT" if s.stable else "REFUGI TÈRMIC"
		c=COLD
	elif not a.is_empty():
		match a.phase:
			"idle": msg="GUÈISER · AVÍS EN %d s"%ceili(a.left)
			"warning":
				msg=("ERUPCIÓ" if a.large else "RAIG")+" EN %d s · SURT DEL CERCLE"%ceili(a.left)
				c=RED
			"jet","blast":
				msg=("ERUPCIÓ" if a.phase=="blast" else "VAPOR")+" · MANTÉN LA DISTÀNCIA"
				c=RED
			"cool":
				c=COLD
				msg="APROPA’T PER REFREDAR-TE · %d s"%ceili(a.left)
				if g.unit_position.distance_to(a.p)<=REACH: msg="REFREDAMENT · %d s"%ceili(a.left)
				if _can_bleed(g,s,a): msg="CLIC DRET · ALLIBERA PRESSIÓ · %d s"%ceili(a.left)
	if s.overheated and not g._modifier_protects("casc","calent"):
		var rect:Rect2=g.get_viewport_rect()
		for i in 24:
			var edge:=Vector2(rect.size.x*(i%2),rect.size.y*i/24)
			g._draw_soft_effect(g,edge,rect.size.y*0.25,Color(RED,0.25+0.08*sin(s.clock*6)))
	_label(g,Rect2(box.position,Vector2(box.size.x,28)),title,RED if s.overheated else Color("f5e1be"))
	_label(g,Rect2(box.position+Vector2(0,31),Vector2(box.size.x,30)),msg,c)
