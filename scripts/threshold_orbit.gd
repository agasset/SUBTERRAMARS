extends RefCounted

const KEY := "threshold_orbit_v1"
const Relics = preload("res://scripts/martian_relics.gd")
const UI = preload("res://scripts/interface_theme.gd")
const AMBER := Color("ffd580")
const ICE := Color("93deff")
const MINT := Color("75ffd1")
const HALF := 8.0
const SPHERE := 18
const WINDOW := 0.13

func applicable(g) -> bool:
	return g.current_level==19 and not g.surface_mode and not g.world.is_empty() and not g._procedural_gallery_test and g._biome_at_depth(19)==19

func _sphere(g) -> Dictionary:
	for item in g.world.get("martian_relics_v1",[]):
		if item.id==SPHERE: return item
	return {}

func _prepare(g) -> Dictionary:
	var s:={"clock":0.0,"room":-1,"turn":0.0,"locks":0,"miss":0.0,"echoes":[]}
	g.world[KEY]=s
	return s

func _active(g) -> bool:
	if not g.world.has(KEY) or not applicable(g): return false
	var room:int=g.world[KEY].room
	return room>=0 and room!=g.world.entry and room==g.current_cave_id

func lift(g) -> float:
	var s:Dictionary=g.world[KEY]
	if s.locks==3: return 0.78
	# Transició d'un segon quan el camp inverteix el signe.
	var edge:=smoothstep(0,1,fposmod(s.clock,HALF))
	return edge if s.clock<HALF else 1.0-edge

func speed_factor(g) -> float:
	if not _active(g): return 1.0
	if g.world[KEY].locks==3: return 1.15
	return lerpf(0.94 if g._modifier_protects("botes","threshold") else 0.82,1.22,lift(g))

func tool_factor(g) -> float:
	if not _active(g): return 1.0
	if g.world[KEY].locks==3: return 1.25
	return lerpf(1.40,0.80,lift(g))

func _near(g,s:Dictionary,item:Dictionary) -> bool:
	return not item.is_empty() and s.room==item.cave_id and g.current_cave_id==s.room and g.unit_position.distance_to(item.position)<=36 and g.explored_caves.has(s.room)

func tick(g,delta:float):
	if not applicable(g) or g.health<=0 or g._generation_busy or g._intro_playing or g._shaft_transition_active: return
	var s:Dictionary=g.world[KEY] if g.world.has(KEY) else _prepare(g)
	s.room=g._cave_at_position(g.unit_position)
	s.miss=maxf(0,s.miss-delta)
	if not _active(g): return
	var before:bool=s.clock<HALF
	s.clock=fposmod(s.clock+delta,2*HALF)
	if s.locks==3: return
	if before!=(s.clock<HALF): g.game_audio.play("orbit_shift",-4.0)
	if g.collected_martian_relics.get(SPHERE,false):
		var item:=_sphere(g)
		if _near(g,s,item):
			if s.echoes.is_empty():
				# Només projeccions. No es mouen les relíquies ni els pedestals.
				var owned:=[]
				for id in range(SPHERE):
					if g.collected_martian_relics.get(id,false): owned.append(id)
				for i in 3:
					s.echoes.append(owned[floori(i*owned.size()/3.0)] if owned.size()>i else SPHERE)
			s.turn=fposmod(s.turn+delta/(5.0-0.7*s.locks),1.0)
	if _visible(g): g.queue_redraw()

func _visible(g) -> bool:
	return _active(g) and g.analysis_mode and not g._helmet_view_active and not g.taking_field_photo and not g._wall_editor_active and g.current_cave_id==g.selected_cave and g.explored_caves.has(g.current_cave_id)

func panel(g) -> Rect2:
	var bottom:float=g._view_rect().end.y-20
	if is_instance_valid(g.navigation_panel) and g.navigation_panel.is_visible_in_tree():
		bottom=g.navigation_panel.get_global_rect().position.y-10
	return Rect2((Vector2(g._view_rect().get_center().x,bottom)-Vector2(217,70)).round(),Vector2(434,70))

func _ready_to_lock(s:Dictionary) -> bool:
	return absf(s.turn-0.5)<=WINDOW

func click(g,pixel:Vector2) -> bool:
	if not _visible(g) or g.moving or g.health<=0 or not panel(g).has_point(pixel): return false
	var s:Dictionary=g.world[KEY]
	if s.echoes.is_empty() or s.locks==3 or not g.collected_martian_relics.get(SPHERE,false) or not _near(g,s,_sphere(g)): return false
	if g.mining_cave>=0 or g.bio_scan_room>=0 or g.rockfall_clear_remaining>0: return true
	if not _ready_to_lock(s):
		s.miss=0.55
		return true
	s.locks+=1
	s.turn=0.0
	s.miss=0.0
	g.game_audio.action("orbit_complete" if s.locks==3 else "orbit_lock")
	if s.locks==3:
		g._record_expedition_milestone("L’Esfera de la Xarxa · Tres òrbites alineades al Llindar")
		g._action_notice("LLINDAR ESTABILITZAT · Moviment +15% · Eines +25%",true,"",true)
	if not g._isolated_campaign_preview: g._save_active_profile()
	g.queue_redraw()
	return true

func draw_orbit(g):
	if not _visible(g): return
	var item:=_sphere(g)
	var s:Dictionary=g.world[KEY]
	if item.is_empty() or item.cave_id!=s.room or not g.collected_martian_relics.get(SPHERE,false): return
	var z:float=g.zoom_level
	var p:Vector2=g._world_to_screen(item.position)
	var hub:=p-Vector2(0,15*z)
	var done:bool=s.locks==3
	var c:=MINT if done else AMBER
	g._draw_soft_effect(g,p,21*z,Color(c,0.54))
	g.draw_line(p,hub,Color(c,0.72),z*0.65)
	g._draw_soft_effect(g,hub,12*z,Color(c,0.92))
	var center_size:=Vector2.ONE*17*z
	g.draw_texture_rect(Relics.relic_texture(SPHERE),Rect2(hub-center_size/2,center_size),false,Color(c,0.8))
	if s.echoes.is_empty(): return
	for i in 3:
		var angle:float=i*TAU/3-PI/2
		var goal:=hub+Vector2.from_angle(angle)*Vector2(24,18)*z
		g.draw_line(hub,goal,Color(c,0.56 if i<s.locks else 0.16),maxf(1,0.34*z))
		var ring:=MINT if i<s.locks else (AMBER if i==s.locks else Color(AMBER,0.3))
		g.draw_arc(goal,6*z,0,TAU,36,ring,3.0 if i==s.locks else 1.7,true)
		if i>s.locks: continue
		var theta:float=angle if i<s.locks else angle+(s.turn-0.5)*TAU
		var q:=hub+Vector2.from_angle(theta)*Vector2(24,18)*z
		var light:=MINT if i<s.locks or _ready_to_lock(s) else ICE
		g._draw_soft_effect(g,q,11*z,Color(light,0.85))
		var size:=Vector2.ONE*10*z
		g.draw_texture_rect(Relics.relic_texture(s.echoes[i]),Rect2(q-size/2,size),false,Color(light,0.9))

func _label(g,box:Rect2,title:String,c:Color):
	g.draw_rect(box,Color("0e1821f2"))
	g.draw_rect(box,c,false,1)
	g.draw_string(UI.body_font(),box.position+Vector2(0,box.size.y/2+5),title,HORIZONTAL_ALIGNMENT_CENTER,box.size.x,15,c)

func draw_status(g):
	if not _visible(g): return
	var s:Dictionary=g.world[KEY]
	var box:=panel(g)
	var row:=Rect2(box.position+Vector2(0,40),Vector2(box.size.x,30))
	if s.locks==3:
		_label(g,row,"LLINDAR ESTABLE · MOVIMENT +15% · EINES +25%",MINT)
		return
	var item:=_sphere(g)
	if _near(g,s,item) and not s.echoes.is_empty():
		var ready:=_ready_to_lock(s)
		var hint:="ESPERA LA FRANJA VERDA"
		if s.miss>0: hint="FORA DE FASE · TORNA-HO A PROVAR"
		if ready: hint="ARA · CLIC DRET PER ALINEAR"
		_label(g,Rect2(box.position,Vector2(box.size.x,30)),"ÒRBITA %d/3 · "%(s.locks+1)+hint,MINT if ready else AMBER)
		g.draw_rect(row,Color("07141cf0"))
		g.draw_rect(Rect2(row.position+Vector2(row.size.x*(0.5-WINDOW),2),Vector2(row.size.x*WINDOW*2,26)),Color("237564"))
		var marker:=row.position+Vector2(s.turn*row.size.x,0)
		g.draw_rect(Rect2(marker-Vector2(2,0),Vector2(5,30)),Color.WHITE)
		return
	var low:bool=s.clock<HALF
	var heading:="GRAVETAT BAIXA" if low else "GRAVETAT ALTA"
	if fposmod(s.clock,HALF)<1.0: heading="INVERSIÓ"
	var info:="%s · PAS %d%% · EINES %d%% · %d s"%[heading,roundi(speed_factor(g)*100),roundi(tool_factor(g)*100),ceili(HALF-fposmod(s.clock,HALF))]
	_label(g,row,info,ICE if low else AMBER)
	if not item.is_empty() and s.room==item.cave_id and g.collected_martian_relics.get(SPHERE,false):
		_label(g,Rect2(box.position,Vector2(box.size.x,30)),"APROPA’T A L’ECO DE L’ESFERA",AMBER)
