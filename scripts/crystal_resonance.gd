extends RefCounted

# Una geoda per estrat. Cada sala té la seva seqüència i conserva els encerts.
const KEY := "prism_v1"
const Art = preload("res://scripts/biome_art.gd")
const UI = preload("res://scripts/interface_theme.gd")
const NOTES := ["prism_low","prism_mid","prism_high"]
const HZ := [440,554,659]
const HUES := [Color("64edff"),Color("db9aff"),Color("ffcc72")]
const RECORDS := [
	"ECO I · El cristall repeteix el senyal del nostre sonar.",
	"ECO II · Sota la roca, tres feixos convergeixen en un sol punt.",
	"ECO III · Hem apagat el sonar. El Nucli encara ens respon."
]
const REACH := 36.0
const BEAT := 0.84

func applicable(g) -> bool:
	return not g.surface_mode and not g._procedural_gallery_test and not g.world.is_empty() and g.current_level>0 and g._biome_at_depth(g.current_level)==4

func _lamp(g,room:int,p:Vector2) -> Vector2:
	var cave:Dictionary=g.world.caves[room]
	var spatial:bool=g._p81_enabled and is_instance_valid(g._p81_preview)
	if not spatial and not g._room_lamps_displayed(room): return Vector2.INF
	var lamps:Array=g._room_3d_installed_lamps(cave) if spatial else g._room_lamp_locations(cave)
	var nearest:=Vector2.INF
	for anchor in lamps:
		if not g._room_lamp_delivered(room,anchor): continue
		if not spatial and g._access_overlaps_object(anchor,room,14): continue
		if p.distance_squared_to(anchor)<p.distance_squared_to(nearest): nearest=anchor
	return nearest

func _site(g,room:int,stage:int) -> Dictionary:
	var cave:Dictionary=g.world.caves[room]
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash([g.seed_value,g.current_level,room,"prism"])
	var seq:=[]
	for i in [1,2,4][stage-1]:
		var note:=rng.randi_range(0,2)
		if i>0 and note==seq[-1]: note=(note+1+rng.randi_range(0,1))%3
		if i==2: note=3-seq[0]-seq[1]
		seq.append(note)
	var angle:=rng.randf()*TAU
	for i in 48:
		var p:Vector2=cave.position+Vector2.from_angle(angle+i*2.4)*minf(56,cave.radius*0.63)*sqrt(i/48.0)
		if not g._fauna_ground_is_clear(p,room): continue
		var clear:=true
		for sites in [g.flora_sites,g.material_sites,g.fauna_sites]:
			if sites.has(room) and p.distance_to(sites[room])<24: clear=false
		if not clear or p.distance_to(_lamp(g,room,p))<19: continue
		return {"p":p,"seq":seq,"step":0}
	return {}

# La reproducció és transitòria. El desament conserva la melodia i el progrés.
var _active:Dictionary={}
var _next:=-1
var _left:=0.0
var _note:=-1
var _flash:=0.0
var _error:=false

func _reset():
	if _active.is_empty(): return
	_active={}
	_next=-1
	_flash=0.0
	_error=false

func _play(g,n:int):
	_note=n
	_flash=0.72
	g.game_audio.action(NOTES[n])

func _near(g,a:Dictionary) -> bool:
	return g.unit_position.distance_to(a.p)<=REACH and g._cave_at_position(g.unit_position)==g.current_cave_id

func tick(g,delta:float):
	if not applicable(g) or g.health<=0 or g._generation_busy or g._shaft_transition_active or g._intro_playing:
		_reset()
		return
	if not g.world.has(KEY):
		g.world[KEY]={"stage":1+(g.current_level-1)%3,"rooms":{},"solved":-1,"pending":false}
	var s:Dictionary=g.world[KEY]
	var room:int=g.current_cave_id
	if room<0 or room==g.world.entry or not g.explored_caves.has(room) or (s.solved>=0 and s.solved!=room):
		_reset()
		return
	if not s.rooms.has(room):
		# Una de cada quatre sales i les sortides de l'entrada. La llavor
		# determina els candidats, independentment de l'ordre d'exploració.
		var candidate:=posmod(room+g.seed_value+g.current_level,4)==0
		for link in g.world.corridors:
			if (link.a==room and link.b==g.world.entry) or (link.b==room and link.a==g.world.entry):
				candidate=true
				break
		s.rooms[room]=_site(g,room,s.stage) if candidate else {}
	var a:Dictionary=s.rooms[room]
	if not is_same(a,_active) or a.is_empty() or not _near(g,a):
		if not _active.is_empty(): _reset()
		return
	if _next<0 and _flash<=0: return
	_flash=maxf(0,_flash-delta)
	if _next>=0:
		_left-=delta
		if _left<=0:
			if _next<a.seq.size():
				_play(g,a.seq[_next])
				_next+=1
				_left=BEAT
			else: _next=-1
	g.queue_redraw()

func _visible(g) -> bool:
	if not g.world.has(KEY) or not applicable(g) or not g.analysis_mode or g.taking_field_photo or g._wall_editor_active or g._helmet_view_active: return false
	var s:Dictionary=g.world[KEY]
	var room:int=g.current_cave_id
	return g.selected_cave==room and g.explored_caves.has(room) and (s.solved<0 or s.solved==room) and not s.rooms.get(room,{}).is_empty()

func panel(g) -> Rect2:
	var rect:Rect2=g._view_rect()
	var bottom:=rect.end.y-24
	if is_instance_valid(g.navigation_panel) and g.navigation_panel.is_visible_in_tree():
		bottom=g.navigation_panel.get_global_rect().position.y-10
	return Rect2((Vector2(rect.get_center().x,bottom)-Vector2(185,70)).round(),Vector2(370,70))

func button(g,index:int) -> Rect2:
	return Rect2(panel(g).position+Vector2(6+90*index,35),Vector2(87,29))

func click(g,pixel:Vector2) -> bool:
	if not _visible(g) or g.moving or g.health<=0: return false
	var s:Dictionary=g.world[KEY]
	var room:int=g.current_cave_id
	var a:Dictionary=s.rooms[room]
	if not _near(g,a) or not panel(g).has_point(pixel): return false
	if g.mining_cave>=0 or g.bio_scan_room>=0 or g.rockfall_clear_remaining>0: return true
	if s.solved==room:
		if not s.pending: return false
		if g._backpack_free_space()<1:
			g._action_notice(g._backpack_blocker())
			return true
		s.pending=false
		g.quartz_in_pack+=1
		g._update_equipment_display()
		g.game_audio.action("complete")
		g._action_notice("GEODA · +1 QUARS",false,"",true)
		if not g._isolated_campaign_preview: g._save_active_profile()
		return true
	var index:=-1
	for i in 4:
		if button(g,i).has_point(pixel): index=i
	if index<0 or _next>=0: return true
	_active=a
	_error=false
	if index==0:
		_next=1
		_left=BEAT
		_play(g,a.seq[0])
		return true
	var n:=index-1
	_play(g,n)
	if n!=a.seq[a.step]:
		a.step=0
		_error=true
		return true
	a.step+=1
	if a.step==a.seq.size():
		s.solved=room
		s.pending=true
		var story:String=RECORDS[s.stage-1]
		g._record_expedition_milestone(story)
		g._action_notice(story,true,"",true)
		if not g._isolated_campaign_preview: g._save_active_profile()
	return true

func draw(g):
	if not _visible(g): return
	var s:Dictionary=g.world[KEY]
	var a:Dictionary=s.rooms[g.current_cave_id]
	var solved:bool=s.solved==g.current_cave_id
	var z:float=g.zoom_level
	var p:Vector2=g._world_to_screen(a.p)
	var tip:=p-Vector2(0,13*z)
	var lit:bool=is_same(a,_active) and _flash>0
	var pulse:float=_flash if lit else 0.0
	var tint:Color=HUES[_note] if lit else Color("aadfff")
	var lamp:=_lamp(g,g.current_cave_id,a.p)
	if lamp.is_finite() and (lit or a.step>0):
		var origin:Vector2=g._world_to_screen(lamp)-Vector2(0,9*z)
		g.draw_line(origin,tip,Color(1,0.9,0.65,0.45),0.55*z,true)
	var size:=Vector2(28,24)*z
	g._draw_soft_effect(g,tip,z*(18+10*pulse),Color(tint,0.76 if lit else 0.35))
	g.draw_texture_rect(Art.object_texture(4,47 if solved else 26),Rect2(p-Vector2(size.x/2,size.y*0.91),size),false)
	for i in 3:
		if not solved and not (lit and i==_note) and not a.seq.slice(0,a.step).has(i): continue
		var axis:=Vector2.UP.rotated((i-1)*0.82)
		var end:=tip+axis*z*(25+pulse*9)
		var side:=axis.orthogonal()*z*3
		var c:Color=HUES[i]
		g.draw_polygon(PackedVector2Array([tip,end-side,end+side]),PackedColorArray([Color(c,0.95),Color(c,0.04),Color(c,0.04)]))
		g.draw_line(tip,end,Color(c,0.75),maxf(1,0.3*z),true)
		g._draw_soft_effect(g,end,6*z,Color(c,0.8))
	if lit:
		g.draw_arc(tip,(1-pulse)*22*z,0,TAU,48,Color(tint,pulse),2,true)

func _label(g,box:Rect2,msg:String,c:Color,fill:=Color("0a1224ef")):
	g.draw_rect(box,fill)
	g.draw_rect(box,c,false,1)
	g.draw_string(UI.body_font(),box.position+Vector2(0,box.size.y/2+5),msg,HORIZONTAL_ALIGNMENT_CENTER,box.size.x,15,c)

func draw_controls(g):
	if not _visible(g): return
	var s:Dictionary=g.world[KEY]
	var a:Dictionary=s.rooms[g.current_cave_id]
	var box:=panel(g)
	if s.solved>=0 and not s.pending: return
	if not _near(g,a):
		var pos:Vector2=g._world_to_screen(a.p)
		_label(g,Rect2(pos-Vector2(95,25*g.zoom_level+26),Vector2(190,25)),"ACOSTA’T A LA GEODA" if s.pending else "ACOSTA’T AL PRISMA",Color("9ceaff"))
		return
	if s.pending:
		_label(g,box,"GEODA · CLIC DRET PER RECOLLIR 1 QUARS",Color("ffe093"))
		return
	var prompt:="CLIC DRET · ESCOLTA I REPETEIX"
	if _next>=0: prompt="ECO %d/%d · %d Hz"%[_next,a.seq.size(),HZ[_note]]
	elif _error: prompt="TO INCORRECTE · TORNA-HO A PROVAR"
	elif a.step>0: prompt="RESSONÀNCIA · %d/%d"%[a.step,a.seq.size()]
	elif is_same(_active,a): prompt="REPETEIX ELS %d TONS"%a.seq.size() if a.seq.size()>1 else "REPETEIX EL TO"
	g.draw_rect(box,Color("080e1bf0"))
	_label(g,Rect2(box.position,Vector2(box.size.x,30)),prompt,Color("ff9f91") if _error else Color("bbecff"))
	_label(g,button(g,0),"ESCOLTA",Color("fff1d2"))
	for i in 3:
		var c:Color=HUES[i]
		var active:bool=is_same(_active,a) and _flash>0 and _note==i
		_label(g,button(g,i+1),"%d Hz"%HZ[i],Color("071120") if active else c,c if active else Color("131a32"))
