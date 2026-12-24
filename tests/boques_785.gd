extends SceneTree
# Use isolated APPDATA. Pass -- vistafinal for the continuous tour, or
# -- vistanorth to record the extra views past the taller north arches.
class Review extends "res://scripts/organism_preview.gd".PreviewGame:
	var suit_drawn:=false
	func _draw_isometric_explorer(position: Vector2, canvas: CanvasItem=self, visibility: float=1.0):
		suit_drawn=true
		super(position,canvas,visibility)
var output_dir:="res://docs/boques_785/"
func _initialize():
	run.call_deferred()

func run():
	var args:=OS.get_cmdline_user_args()
	var mode: String=args[0] if not args.is_empty() else "check"
	var north:=mode=="vistanorth"
	if mode not in ["vistafinal","vistanorth","check"] or not OS.get_user_data_dir().replace("\\","/").contains("/tmp/"):
		push_error("Cal executar la prova amb un perfil temporal i un mode vàlid.")
		quit(1)
		return
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1280,800)
	var g:=Review.new()
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	var p:=preload("res://scripts/campaign_3d_preview.gd").new()
	g._p81_preview=p
	g.add_child(p)
	p.show_legend=false
	g._p81_enabled=false
	g.hide()
	var seed_id:=134028
	if args.size()>1:
		if not args[1].is_valid_int():
			quit(1)
			return
		seed_id=int(args[1])
		output_dir="res://docs/boques_791/%d/"%seed_id
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir))
	print("SEED ",seed_id)
	assert(await g._new_world(seed_id))
	await g._arrive_at_level_one()
	var report:=FileAccess.open(output_dir+mode+".tsv",FileAccess.WRITE)
	report.store_line("estrat\tperfil\tgaleria\tsala\tdesti\tpassos\tdistancia_a\tdistancia_b\tfinal\tocult_a\tocult_b\tvisible")
	for d in range(1,21):
		g.hide()
		p.set_active(false)
		g._p81_enabled=false
		if d>1:await g._change_underground_level(d,-1)
		g.ui_root.hide()
		g.surface_mode=false
		g.analysis_mode=true
		g.revealed_mask.fill(1)
		g.world.drone_lit_rooms={}
		for c in g.world.caves:
			g.world.drone_lit_rooms[c.id]=true
			g.explored_caves[c.id]=true
		g._ensure_solid_room_rocks()
		g.rockfall_cooldown=500000
		var route:=[]
		tour(g,g.current_cave_id,{},route)
		print("START ",d," ",route.size()," / ",g.world.corridors.size()*2)
		if route.size()!=2*g.world.corridors.size() or d!=g.current_level:
			quit(1)
			return
		if north:
			var first_link:Dictionary=route[0][0]
			var side0:="a" if first_link.a==route[0][1] else "b"
			if first_link["direction_"+side0].y>=-0.25 or d in [7,15,18]:continue
			route=[route.front(),route.back()]
		if mode.begins_with("vista"):
			g._p81_enabled=true
			await p.prepare_stratum(g,g.current_cave_id)
			p.set_active(true)
			g.show()
		var retry:=false
		var cursor:=0
		while cursor<route.size():
			var leg:Array=route[cursor]
			var link:Dictionary=leg[0]
			var src:int=leg[1]
			var dst:int=leg[2]
			var side:="a" if link.a==src else "b"
			var other:="b" if side=="a" else "a"
			var start:Vector2=link["exit_"+side]
			var end:Vector2=link["exit_"+other]
			g.suit_integrity=100
			g.boots_integrity=100
			g.helmet_integrity=100
			g.oxygen_tank_integrity=100
			g.health=100
			g.fatigue=100
			g.oxygen_seconds=600
			g.flashlight_charge=g._helmet_battery_duration()
			g.selected_cave=src
			g.flashlight_on=true
			g.inspection_corridor_id=link.id
			g.inspection_destination_cave_id=dst
			g.isometric_passage_id=link.id
			g._ignore_fauna_on_transit=true
			var goal:=g._arrival_point(dst,link.id)
			g.move_path=g._path_for_order({"corridor_id":link.id,"position":goal})
			g.selected_route=g.move_path.duplicate()
			g.move_target=goal
			g.moving=not g.move_path.is_empty()
			var steps:=0
			var a:=INF
			var b:=INF
			var axis:Vector2=link["direction_"+side].normalized()
			var back:Vector2=link["direction_"+other].normalized()
			var wa:=clampf(link.get("width_"+side,link.width)*0.5,6,24)
			var wb:=clampf(link.get("width_"+other,link.width)*0.5,6,24)
			var ha:=false
			var hb:=false
			var clear:=false
			var sample_id:int={15:18,18:20,7:3}.get(d,route[0][0].id) if seed_id==134028 else route[0][0].id
			var sample:bool=link.id==sample_id
			var first:int=route[0][1] if sample_id==route[0][0].id else link.a
			var frame:=0
			var focus:=start if src==first else end
			var tag:="%02d_"%d+("anada" if src==first else "tornada")
			if sample and src==first:print("SAMPLE ",d," ",src+1," ",link.id+1)
			var span:=start.distance_to(end)
			while g.moving and steps<1200:
				var returning:=g._rockfall_return_id>=0
				var prev:=g.unit_position
				g._process_gameplay(0.045 if retry else 0.06)
				if not returning and g._rockfall_return_id>=0:print("RETURN ",d," ",link.id," ",prev," ",end," ",g.current_cave_id," ",g.selected_cave," ",g.inspection_corridor_id," ",g.inspection_destination_cave_id)
				steps+=1
				a=minf(a,g.unit_position.distance_to(start))
				b=minf(b,g.unit_position.distance_to(end))
				var da:=g.unit_position-start
				var db:=g.unit_position-end
				var va:=g._arch_visibility(da.dot(axis),absf(da.cross(axis)),wa,span)
				var vb:=g._arch_visibility(db.dot(back),absf(db.cross(back)),wb,span)
				if ha and not hb and va==1 and vb==1:clear=true
				var center_a:=not ha and va==0 and da.length()<3
				var center_b:=not hb and vb==0 and db.length()<3
				ha=ha or center_a
				hb=hb or center_b
				if not mode.begins_with("vista"):continue
				var direction:=axis if src==first else -back
				var progress:=direction.dot(g.unit_position-focus)
				var shot:=""
				var outside:=minf(span*0.44,62.0) if north else minf(span*0.42,32.0)
				var limits:=[-17,-1,outside] if src==first else [-outside,-1,14]
				if sample and frame<3 and progress>=limits[frame] and g.unit_position.distance_to(focus)<(80 if north else 42):
					shot=tag+str(frame)
					frame+=1
				if north:
					if not (shot.ends_with("anada2") or shot.ends_with("tornada0")):continue
					shot="lluny_"+shot
				if center_a or center_b or shot!="":
					var pos:=focus if shot!="" else (start if center_a else end)
					g._focus_world_position(pos+Vector2.UP*16,6.0)
					g.suit_drawn=false
					p.sync(g)
					g.queue_redraw()
					await process_frame
					await RenderingServer.frame_post_draw
					var found:=false
					for mouth in g._pixel_mouth_draw_items:
						if mouth.point.distance_to(pos)<0.1 and mouth.exit_info.corridor_id==link.id:found=true
					if not found:print("MISSING ",d," ",link.id," ",src," ",pos)
					if (center_a or center_b) and g.suit_drawn:print("SUIT ",d," ",link.id," ",src)
					if not north and (center_a or center_b):
						var snap:=root.get_texture().get_image()
						snap.resize(384,240,Image.INTERPOLATE_LANCZOS)
						snap.save_jpg(output_dir+"pas_%02d_%02d_%02d_"%[d,link.id+1,(src if center_a else dst)+1]+("a" if center_a else "b")+".jpg",0.92)
					if shot!="":
						var img:=root.get_texture().get_image()
						img.save_jpg(output_dir+shot+".jpg",0.96)
						img.resize(384,240,Image.INTERPOLATE_LANCZOS)
						img.save_jpg(output_dir+shot+"_mini.jpg",0.96)
			var gap:=g.unit_position.distance_to(goal)
			if gap>0.2 and not retry and g.current_cave_id==src and not g.moving:
				print("RETRY ",d," ",link.id," ",gap)
				retry=true
				continue
			cursor+=1
			retry=false
			report.store_line("%d\t%d\t%d\t%d\t%d\t%d\t%.2f\t%.2f\t%.2f\t%d\t%d\t%d"%[d,g._biome_at_depth(d),link.id+1,src+1,dst+1,steps,a,b,gap,int(ha),int(hb),int(clear)])
			if not ha or not hb or not clear:print("CHECK ",d," ",link.id," ",a," ",b," ",clear)
			if gap>0.2 or g.current_cave_id!=dst or g.moving:
				print("FAIL ",d," ",link.id," ",src," ",dst," ",steps," ",gap," ",g.status_label.text)
				quit(1)
				return
		report.flush()
		print("DONE ",d)
	quit()

func tour(g,room:int,seen:Dictionary,route:Array):
	for link in g.world.corridors:
		if seen.has(link.id) or room not in [link.a,link.b]:continue
		seen[link.id]=true
		var dest:int=link.b if room==link.a else link.a
		route.append([link,room,dest])
		tour(g,dest,seen,route)
		route.append([link,dest,room])
