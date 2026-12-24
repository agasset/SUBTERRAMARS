extends RefCounted

const KEY := "core_energy_v1"
const Altar = preload("res://scripts/core_altar.gd")
const UI = preload("res://scripts/interface_theme.gd")
const MINT := Color("78ffe2")
const GOLD := Color("ffd580")
const PAIRS := 10

func available(g) -> bool:
	return g.current_level == 20 and g.placed_relics.size() == Altar.COUNT and not g.surface_mode and not g._intro_playing and not g._helmet_view_active and not g.taking_field_photo and not g._wall_editor_active and g._can_complete_final_research()

func _new_state(seed_value:int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var cards := []
	for i in Altar.COUNT:
		cards.append(i % PAIRS + 1)
	for i in range(Altar.COUNT - 1, 0, -1):
		var j := rng.randi_range(0,i)
		var tmp = cards[i]
		cards[i] = cards[j]
		cards[j] = tmp
	return {"cards":cards,"lit":{},"open":[],"playing":true}

func count_pairs(g) -> int:
	return int(g.world.get(KEY,{}).get("lit",{}).size()/2)

func _can_replay(g) -> bool:
	return g.expedition_completed and g._story_winners().size() == g.MissionIntro.IDS.size()

func _point(g,id:int) -> Vector2:
	var room:Dictionary = g.world.caves[g.selected_cave]
	var r := Altar.radius(g,room)
	return g._world_to_screen(room.position+Altar.offset(id,r))-Vector2.DOWN*r*g.zoom_level*0.08

func _frame(g):
	# Deixa espai per als indicadors de sala i el panell del repte.
	var room:Dictionary = g.world.caves[g.selected_cave]
	var view:Rect2 = g._view_rect()
	var bottom:float = g._threshold.panel(g).position.y - 10
	var top := minf(168.0,bottom*0.42)
	var extent := minf((bottom-top)/1.44,view.size.x*0.41)
	g.zoom_level = clampf(extent/Altar.radius(g,room),2.0,6.4)
	g._focus_world_position(room.position,g.zoom_level)
	g.camera_offset.y += (top+bottom)*0.5-view.get_center().y

func click(g,pixel:Vector2) -> bool:
	if not available(g): return false
	var s:Dictionary = g.world.get(KEY,{})
	if g._threshold.panel(g).has_point(pixel):
		if count_pairs(g)==PAIRS:
			if _can_replay(g): g._play_ending(g.astronaut_id,true)
			else: g._complete_final_research()
		elif s.is_empty():
			g.world[KEY] = _new_state(g.world.seed)
			_frame(g)
		else:
			s.playing = not s.playing
			if s.playing: _frame(g)
		g.queue_redraw()
		return true
	if not s.get("playing",false) or count_pairs(g)==PAIRS: return false
	var id := Altar.hit(g,g.world.caves[g.selected_cave],pixel)
	if id<0 or id>=Altar.COUNT: return false
	if s.lit.has(id): return true
	if s.open.size()==2: s.open.clear()
	if id in s.open: return true
	s.open.append(id)
	g.queue_redraw()
	if s.open.size()<2 or s.cards[s.open[0]]!=s.cards[id]: return true
	var first:int = s.open[0]
	s.lit[first] = true
	s.lit[id] = true
	s.open.clear()
	if not g._save_active_profile():
		s.lit.erase(first)
		s.lit.erase(id)
		s.open.append(first)
		g._action_notice("No s’ha pogut desar la parella. Torna-ho a provar.",true)
	else:
		g.game_audio.action("orbit_complete" if count_pairs(g)==PAIRS else "orbit_lock")
	return true

func draw_links(g,room:Dictionary,r:float):
	if not g._is_final_room(room.id) or not g.world.has(KEY): return
	var s:Dictionary = g.world[KEY]
	var center:Vector2 = g._world_to_screen(room.position)
	var size:float = r*g.zoom_level
	var t:float = g.fauna_time
	for id in s.lit:
		var axis:Vector2 = g._render_project_delta(Altar.offset(id,size))
		var p := center + axis*0.90
		var q := center + axis*0.15
		g.draw_line(p,q,GOLD,maxf(1.0,size*0.012),true)
		var spark := p.lerp(q,fposmod(t*0.60+s.cards[id]*0.1,1.0))
		Altar.halo(g,spark,Vector2.ONE*size*0.10,Color(GOLD,0.8))
		g.draw_circle(spark,maxf(1.3,size*0.017),Color.WHITE)
	if count_pairs(g)==PAIRS:
		Altar.plate(g,center,size*(0.78+0.07*sin(t*2)),GOLD,maxf(1.0,size*0.012))

func draw_status(g):
	if not available(g): return
	var s:Dictionary = g.world.get(KEY,{})
	var box:Rect2 = g._threshold.panel(g)
	var n := count_pairs(g)
	var playing:bool = s.get("playing",false) and n<PAIRS
	var title := "ENERGIA MARCIANA · %d/10 PARELLES" % n
	var hint := "CLIC DRET AQUÍ · CONNECTA LES RELÍQUIES"
	if n==PAIRS:
		title = "NUCLI EN RESSONÀNCIA · TRIPULACIÓ %d/6" % g._story_winners().size()
		hint = "CLIC DRET · FINAL SECRET" if _can_replay(g) else ("CLIC DRET · VEURE EL FINAL" if g.expedition_completed else "CLIC DRET · ACTIVA EL NUCLI")
	elif playing:
		title += " · PAUSA AQUÍ"
		hint = "CLIC DRET EN DOS PEDESTALS · BUSCA NOMBRES IGUALS"
		if s.open.size()==2: hint = "NO COINCIDEIXEN · TRIA UN ALTRE PEDESTAL"
		var radius := clampf(Altar.radius(g,g.world.caves[g.selected_cave])*g.zoom_level*0.076,7,18)
		for id in Altar.COUNT:
			var p := _point(g,id)
			var color := MINT if s.lit.has(id) else (GOLD if id in s.open else Color("92baca"))
			g.draw_circle(p,radius,Color("071523"))
			g.draw_arc(p,radius,0,TAU,28,color,1.6,true)
			var label := str(s.cards[id]) if s.lit.has(id) or id in s.open else "?"
			g.draw_string(UI.body_font(),p+Vector2(-radius,radius*0.39),label,HORIZONTAL_ALIGNMENT_CENTER,radius*2,int(radius*1.12),color)
	g.draw_rect(box,Color("08151ff7"))
	g.draw_rect(box,MINT,false,1.0)
	g.draw_string(UI.body_font(),box.position+Vector2(0,25),title,HORIZONTAL_ALIGNMENT_CENTER,box.size.x,16,MINT)
	g.draw_string(UI.body_font(),box.position+Vector2(0,53),hint,HORIZONTAL_ALIGNMENT_CENTER,box.size.x,14,GOLD)
