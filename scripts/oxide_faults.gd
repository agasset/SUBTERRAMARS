extends RefCounted

# Cada estrat conserva la fase sísmica, la perforació i els recursos pendents.
const KEY := "oxide_faults_v1"
const Art = preload("res://scripts/biome_art.gd")
const UI = preload("res://scripts/interface_theme.gd")
const NOTES := [
	"REGISTRE 01 · Vam sentir tres cops darrere la roca. Ningú de l'equip era a l'altra banda.",
	"REGISTRE 02 · El sismògraf repeteix els tres cops. El senyal arriba de sota nostre.",
	"REGISTRE 03 · Hem apagat les perforadores. Els cops continuen. Alguna cosa ens respon."
]
var _work: Dictionary = {}

func applicable(g) -> bool:
	return not g.surface_mode and not g.world.is_empty() and g.current_level in [1,2,3] and g._biome_at_depth(g.current_level)==1 and not g._procedural_gallery_test

func _links(g,room:int) -> Array:
	var result:=[]
	for link in g.world.corridors:
		if room==link.a or room==link.b: result.append(link)
	return result

func _other(link:Dictionary,room:int) -> int:
	return link.b if link.a==room else link.a

func _prepare(g) -> Dictionary:
	var s:={"wall":-1,"host":-1,"vault":-1,"open":false,"read":false,"supplies":2,
		"phase":"quiet","left":0.0,"slide":-1,"epicentre":-1,"ore":0}
	var best:=-1
	for cave in g.world.caves:
		var id:int=cave.id
		if id in [g.world.entry,g.world.objective,g.descent_access,g.current_cave_id]: continue
		if g.visited_caves.has(id) or g.explored_caves.has(id) or g.material_sites.has(id): continue
		if g.world.get("dead_explorer_v1",{}).get("cave_id",-1)==id: continue
		var links:=_links(g,id)
		if links.size()!=1 or g.completed_gallery_traces.has(links[0].id): continue
		var relic:=false
		for item in g.world.get("martian_relics_v1",[]):
			if item.cave_id==id: relic=true
		if relic: continue
		var host:=_other(links[0],id)
		if host==g.world.entry or g._v117_socket(links[0],host).is_empty(): continue
		var score:=int(hash([g.world.seed,id,"vault"])%1000)
		if not g.fauna_sites.has(id): score+=1000
		if score>best:
			best=score
			s.wall=links[0].id
			s.host=host
			s.vault=id
	# Sense ramal opcional, aprofita una esquerda local sense tallar cap ruta.
	if s.wall<0:
		for cave in g.world.caves:
			if cave.id in [g.world.entry,g.world.objective,g.descent_access]: continue
			var score:=int(hash([g.world.seed,cave.id,"alcove"])%1000)
			if not g.visited_caves.has(cave.id): score+=1000
			if not g.fauna_sites.has(cave.id): score+=500
			if score>best:
				best=score
				s.host=cave.id
				s.vault=cave.id
		if s.host>=0: s.alcove=_point(g,s.host)
	g.world[KEY]=s
	return s

# Only a loop edge may be temporarily closed. Verify the alternate path.
func _detour(g,source:int,edge:Dictionary) -> bool:
	var target:=_other(edge,source)
	var queue:=[source]
	var seen:={source:true}
	while not queue.is_empty():
		var room:int=queue.pop_front()
		for link in _links(g,room):
			if link.id==edge.id or link.id==g.rockfall_corridor_id: continue
			var next:=_other(link,room)
			if next==target: return true
			if not seen.has(next):
				seen[next]=true
				queue.append(next)
	return false

func _point(g,room:int,avoid:=Vector2.INF) -> Vector2:
	var cave:Dictionary=g.world.caves[room]
	var best:=-INF
	var point:Vector2=cave.position
	for i in 64:
		var p:Vector2=cave.position+Vector2.from_angle(i*2.4+room)*minf(cave.radius*0.7,64.0)*sqrt(i/64.0)
		if not g._fixture_point_is_clear(p,cave,4.0) or not g._segment_is_walkable(p,p,true): continue
		var score:=minf(32.0,p.distance_to(g.unit_position))
		if avoid.is_finite(): score+=minf(46.0,p.distance_to(avoid))*2
		if g._fauna_ground_is_clear(p,room): score+=10.0
		for sites in [g.flora_sites,g.material_sites,g.fauna_sites]:
			if sites.has(room) and p.distance_to(sites[room])<24: score-=35
		if score>best:
			point=p
			best=score
	return point

func _warn(g,s:Dictionary,room:int):
	s.epicentre=room
	var avoid:Vector2=Vector2.INF
	if room==s.host and not s.open: avoid=_door(g,s)
	if room==s.vault and s.has("camp"): avoid=s.camp
	s.slide=-1
	for link in _links(g,room):
		if link.id!=s.wall and _detour(g,room,link):
			s.slide=link.id
			if not avoid.is_finite(): avoid=g._v117_socket(link,room).entry_inside
			break
	s.seam=_point(g,room,avoid)
	s.phase="warning"
	s.left=5.0
	g.game_audio.action("alarm")
	g._action_notice("GRAN TERRATRÈMOL EN 5 S · ALLUNYA’T DE LA BOCA" if g.current_level==3 else "TREMOLOR EN 5 S · VIGILA LES BOQUES")
	g.queue_redraw()

func _quake(g,s:Dictionary):
	s.phase="settling"
	s.left=6.0+g.current_level*2
	s.ore=1+g.current_level
	var room:int=s.epicentre
	if g.rockfall_corridor_id>=0 or g._cave_at_position(g.unit_position)!=room or g.moving:
		s.slide=-1
	if g._p81_active() and is_instance_valid(g._p81_preview):
		g._start_oxide_tremor(room,hash([g.world.seed,room,"fault"]))
	g.game_audio.play_tunnel_collapse(g.unit_position.distance_to(s.seam))
	g._action_notice("VETA EXPOSADA · PAS TANCAT %d S"%int(s.left) if s.slide>=0 else "EL SISME HA DESCOBERT UNA VETA DE FERRO",false,"",true)
	g.queue_redraw()
	g._save_active_profile()

func blocked(g,edge:int,from:int) -> bool:
	if edge<0 or not applicable(g): return false
	var s:Dictionary=g.world.get(KEY,{})
	if s.is_empty(): return false
	return (edge==s.wall and not s.open and from==s.host) or (s.phase=="settling" and edge==s.slide)

func stop_step(g,next:Vector2) -> bool:
	var s:Dictionary=g.world.get(KEY,{})
	if s.is_empty(): return false
	for edge in [s.wall,s.slide]:
		if not blocked(g,edge,g.current_cave_id): continue
		var link:Dictionary=g._corridor_by_id(edge)
		if link.is_empty() or g.current_cave_id not in [link.a,link.b]: continue
		if not g._point_inside_cave_id(g.unit_position,g.current_cave_id): continue
		if not g._point_inside_corridor(next,link): continue
		g._action_notice("PARET FEBLE · CLIC DRET PER PERFORAR" if edge==s.wall else "PAS INESTABLE · ESPERA %d S"%ceili(s.left))
		return true
	return false

func tick(g,delta:float):
	if not applicable(g) or g.health<=0 or g._generation_busy or g._shaft_transition_active or g._intro_playing:
		_work.clear()
		return
	var room:int=g.current_cave_id
	if room<0 or room>=g.world.caves.size():
		_work.clear()
		return
	var s:Dictionary=g.world[KEY] if g.world.has(KEY) else _prepare(g)
	if s.wall>=0 and not s.open and room==s.vault: s.open=true
	if not _work.is_empty(): _drill(g,s,delta)
	if s.open and room==s.vault and not s.has("camp"):
		s.camp=s.alcove if s.has("alcove") else _point(g,room)
		g._action_notice("SENYAL D’UNA EXPEDICIÓ ANTERIOR · CLIC DRET",false,"",true)
		g.queue_redraw()
	if s.phase=="quiet":
		if room==g.world.entry or not g.explored_caves.has(room) or g.moving or g.rockfall_corridor_id>=0: return
		if g.mining_cave>=0 or g.bio_scan_room>=0 or not _work.is_empty() or g._cave_at_position(g.unit_position)!=room: return
		if g.explored_caves.size()<g.current_level+1: return
		if g.current_level>1 and g.explored_caves.size()<6:
			var loop:=false
			for link in _links(g,room):
				if _detour(g,room,link): loop=true
			if not loop: return
		_warn(g,s,room)
	elif s.phase in ["warning","settling"]:
		if g.rockfall_corridor_id>=0: s.slide=-1
		var previous:=ceili(s.left)
		s.left=maxf(0.0,s.left-delta)
		if ceili(s.left)!=previous: g.queue_redraw()
		if s.left<=0.0:
			if s.phase=="warning": _quake(g,s)
			else:
				s.phase="done"
				if s.slide>=0: g._action_notice("PAS ESTABLE · GALERIA REOBERTA",false,"",true)
				s.slide=-1
				g.queue_redraw()
		elif s.phase=="settling" and g.current_level==3 and int(s.left+delta)>6 and s.left<=6 and g._p81_active() and is_instance_valid(g._p81_preview):
			g._start_oxide_tremor(s.epicentre,hash([g.world.seed,"aftershock"]))

func _drill(g,s:Dictionary,delta:float):
	if not is_same(_work.state,s) or g.current_cave_id!=s.host or g.moving or g.mining_cave>=0 or g.bio_scan_room>=0 or g.rockfall_clear_remaining>0 or g.unit_position.distance_to(_work.site)>38.0:
		_work.clear()
		return
	var before:float=_work.elapsed
	_work.elapsed+=delta
	if int(before*3)!=int(_work.elapsed*3): g.game_audio.action("tool")
	g.queue_redraw()
	if _work.elapsed<_work.duration: return
	if g.mining_tool_integrity<_work.wear:
		_work.clear()
		g._action_notice("EINA AVARIADA · TORNA-HO A PROVAR A MÀ")
		return
	g.mining_tool_integrity-=_work.wear
	_work.clear()
	s.open=true
	g.game_audio.play_tunnel_collapse(0.0)
	g._update_equipment_display()
	g._record_expedition_milestone("Paret perforada · sala %02d"%(s.vault+1))
	g._action_notice("AMAGATALL OBERT" if s.has("alcove") else "PAS OBERT · EXPLORA LA CAMBRA %02d"%(s.vault+1),false,"",true)
	g._save_active_profile()

func _door(g,s:Dictionary) -> Vector2:
	if s.has("alcove"): return s.alcove
	return g._v117_socket(g._corridor_by_id(s.wall),s.host).entry_inside

func _items(g,s:Dictionary,room:int) -> Array:
	var items:=[]
	if not s.open and room==s.host:
		items.append(["wall",_door(g,s)])
	if room==s.epicentre and s.ore>0: items.append(["ore",s.seam])
	if room==s.vault and s.has("camp"): items.append(["camp",s.camp])
	return items

func click(g,pixel:Vector2) -> bool:
	if not applicable(g) or not g.analysis_mode or g.moving or g.taking_field_photo or g._wall_editor_active or not g.world.has(KEY): return false
	var s:Dictionary=g.world[KEY]
	var room:int=g.current_cave_id
	if room<0 or not g.explored_caves.has(room): return false
	for item in _items(g,s,room):
		var point:Vector2=item[1]
		var hit:=_box(g,point)
		if not hit.has_point(pixel) and not _item_label(g,hit,_title(g,s,item[0])).grow(1).has_point(pixel): continue
		if g._cave_at_position(g.unit_position)!=room or g.unit_position.distance_to(point)>38:
			g._action_notice("ACOSTA’T A LA TROBALLA · MÀXIM 38 UNITATS")
			return true
		if g.mining_cave>=0 or g.bio_scan_room>=0 or g.rockfall_clear_remaining>0 or not _work.is_empty(): return true
		match item[0]:
			"wall":
				var wear:float=g._mining_wear(g.mining_tool)*0.5
				var hand:bool=g.mining_tool_integrity<wear
				_work={"state":s,"site":point,"elapsed":0.0,"duration":8.0 if hand else 3.0,"wear":0.0 if hand else wear}
				g._action_notice("RETIRANT PEDRES A MÀ · 8 S" if hand else "PERFORANT · NO ET MOGUIS",false,"",true)
			"camp","ore":
				var camp:bool=item[0]=="camp"
				var key:="supplies" if camp else "ore"
				var amount:=mini(s[key],maxi(0,g._backpack_free_space()))
				if camp and not s.read:
					s.read=true
					g._record_expedition_milestone(NOTES[g.current_level-1])
				if amount>0:
					s[key]-=amount
					if camp: g.quartz_in_pack+=amount
					else: g.materials_in_pack+=amount
					g._update_equipment_display()
				var msg:String=NOTES[g.current_level-1] if camp else "VETA EXPOSADA"
				if amount>0: msg+=" · +%d %s"%[amount,"QUARS" if camp else "FERRO"]
				if s[key]>0: msg+=" · MOTXILLA PLENA · PENDENT %d"%s[key]
				g._action_notice(msg,false,"",amount>0 or camp)
				g.game_audio.action("echo_radio" if camp else "complete")
				g._save_active_profile()
		g.queue_redraw()
		return true
	return false

func _box(g,p:Vector2) -> Rect2:
	var z:float=clampf(g.zoom_level,1.8,7.0)
	return Rect2(g._world_to_screen(p)-Vector2(14,22)*z,Vector2(28,26)*z)

func _title(g,s:Dictionary,kind:String) -> String:
	if kind=="ore": return "FERRO ×%d · CLIC DRET"%s.ore
	if kind=="camp": return "REGISTRE · CLIC DRET" if s.read else "EXPEDICIÓ · CLIC DRET"
	if _work.is_empty() or not is_same(_work.state,s): return "PERFORA · CLIC DRET"
	return "PERFORANT %d%%"%int(100*_work.elapsed/_work.duration)

func _label_box(anchor:Vector2,title:String) -> Rect2:
	var font:=UI.body_font()
	var w:=font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+14
	return Rect2((anchor-Vector2(w/2,22)).round(),Vector2(w,21))

func _item_label(g,hit:Rect2,title:String) -> Rect2:
	var box:=_label_box(Vector2(hit.get_center().x,hit.position.y),title)
	for relic in g.world.get("martian_relics_v1",[]):
		if relic.cave_id!=g.current_cave_id or g.collected_martian_relics.get(relic.id,false): continue
		var keep:Rect2=g._relic_hit_box(relic.position).grow(6)
		if box.intersects(keep): box.position.y=floorf(keep.position.y-box.size.y)
	return box

func _label(g,box:Rect2,title:String):
	var font:=UI.body_font()
	g.draw_rect(box,Color("141413e8"))
	g.draw_rect(box,Color("ffbb65"),false,1)
	g.draw_string(font,box.position+Vector2(7,15),title,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("ffda91"))

func draw(g):
	if not applicable(g) or not g.world.has(KEY) or g.taking_field_photo or g._wall_editor_active: return
	var s:Dictionary=g.world[KEY]
	var room:int=g.current_cave_id
	if s.slide>=0 and s.phase in ["warning","settling"]:
		var link:Dictionary=g._corridor_by_id(s.slide)
		for end in [link.a,link.b]:
			if not g.explored_caves.has(end) or (g.analysis_mode and room!=end): continue
			var point:Vector2=g._v117_socket(link,end).entry_inside
			if s.phase=="settling" and g.analysis_mode:
				for i in 5: g._draw_biome_rock_sprite(point+Vector2.from_angle(i*2.4)*6,5.0,i+1)
			var marker:Vector2=g._world_to_screen(point.move_toward(g.world.caves[end].position,10.0))
			if s.ore>0 and end==s.epicentre and _box(g,s.seam).grow(42).has_point(marker):
				marker.y=_box(g,s.seam).end.y+24.0
			var warning:=("SISME" if s.phase=="warning" else "PAS TANCAT")+" · %d s"%ceili(s.left)
			var banner:=_label_box(marker,warning)
			if g.analysis_mode:
				for item in _items(g,s,end):
					var other:=_item_label(g,_box(g,item[1]),_title(g,s,item[0])).grow(5)
					if banner.intersects(other):
						banner.position.x=other.position.x-banner.size.x if marker.x<other.get_center().x else other.end.x
			_label(g,banner,warning)
	if not g.analysis_mode or room<0 or not g.explored_caves.has(room): return
	for item in _items(g,s,room):
		var box:=_box(g,item[1])
		var tint:=Color.WHITE
		if box.has_point(g._world_to_screen(g.unit_position)): tint.a=0.58
		var title:=_title(g,s,item[0])
		match item[0]:
			"wall":
				var progress:float=0.0 if _work.is_empty() or not is_same(_work.state,s) else float(_work.elapsed)/_work.duration
				g.draw_texture_rect(Art.object_texture(1,31 if progress<0.6 else 33),box,false,tint)
			"ore":
				g.draw_texture_rect(Art.object_texture(1,162+g.current_level),box,false,tint)
			"camp":
				g.draw_texture_rect(g.DEAD_EXPLORER_SPRITE,Rect2(box.position+Vector2(0,box.size.y*0.44),box.size*Vector2(1,0.56)),false,tint)
		_label(g,_item_label(g,box,title),title)
