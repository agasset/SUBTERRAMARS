extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
const Preview = preload("res://scripts/campaign_3d_preview.gd")
class Review extends Harness.PreviewGame:
	var profile:int
	var oxide_reference:=false
	func _biome_at_depth(depth:int)->int:
		return 1 if oxide_reference else super._biome_at_depth(depth)
	var forced:={}
	var target:=Vector2i(-1,-1)
	var drawing:=Vector2i(-1,-1)
	var seen:={}
	func _v220_draw_natural_gallery_mouth(cave_id:int,info:Dictionary,link:Dictionary,socket:Dictionary,aperture:float,anchor:Vector2,push:bool=false,register:bool=false,state:bool=true)->void:
		drawing=Vector2i(cave_id,link.id)
		var before:=_ground_3d_clip_targets.size()
		super._v220_draw_natural_gallery_mouth(cave_id,info,link,socket,aperture,anchor,push,register,state)
		if profile in [4,7,13,16,19,20] and register and _ground_3d_clip_targets.size()>before and seen.has(drawing):
			var arch_transform:Transform2D=_ground_3d_clip_targets.back().mouth_transform
			var row:Array=seen[drawing]
			assert((arch_transform.determinant()<0.0)==bool(row[4]))
		drawing=Vector2i(-1,-1)
	func _v220_mouth_variant(axis:Vector2,pilot:String="")->Dictionary:
		var v:=super._v220_mouth_variant(axis,pilot)
		if drawing.x>=0:
			seen[drawing]=[axis,v.sprite,v.mirrored]
			if drawing==target:return forced.duplicate()
		return v
	func _v220_mouth_texture(art:String,oxide:bool=false,reference:bool=false)->Texture2D:
		if seen.has(drawing):
			var row:Array=seen[drawing]
			var v:Dictionary=forced if target==drawing else {"sprite":row[1],"mirrored":row[2]}
			assert(v.sprite==art)
			row.append_array([art,bool(v.mirrored)!=((profile in [4,7] and art=="natural_open_12") or (profile in [16,19,20] and art in ["natural_open_08","natural_open_09","natural_open_12"]))])
		var texture:=super._v220_mouth_texture(art,oxide,reference)
		if (profile in [13,16,19,20] or (profile in [4,7] and reference)) and not oxide and _p81_active() and art.begins_with("natural_open_"):
			assert(texture==BIOME_ART.object_texture(profile,144+int(art.right(2))))
		if profile==10 and reference and not oxide and _p81_active() and art.begins_with("natural_open_"):
			assert(GARDEN_3D_ARCHES.has(art))
			assert(texture==GARDEN_3D_ARCHES[art])
		return texture

var base:String
var failures:=0
var tag:String
func _initialize():
	# Keep the frame watchdog from firing while the mesh worker saves a cold cache.
	Engine.max_fps=150
	run.call_deferred()

func run():
	var args:=OS.get_cmdline_user_args()
	tag=args[0].validate_filename()
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1280,800)
	var g:=Review.new()
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	var preview:=Preview.new()
	g._p81_preview=preview
	g.add_child(preview)
	preview.show_legend=false
	g._p81_enabled=false
	g.hide()
	var campaign:=int(tag) if tag.is_valid_int() else 134027
	var target_dir:="res://docs/llavors_674/%d/"%campaign if tag.is_valid_int() else "res://docs/estrats_672/"
	if args.has("replay"):
		target_dir="res://tmp/b639/replay_%d/"%campaign
		args.remove_at(args.find("replay"))
	assert(await g._new_world(campaign))
	if tag.is_valid_int() and args[1]=="1":
		await g._descend_to_level_one()
	else:
		await g._arrive_at_level_one()
	for arg in args.slice(1):
		var depth:=int(arg)
		g.oxide_reference=false
		g.hide()
		preview.set_active(false)
		g._p81_enabled=false
		if depth>1:await g._change_underground_level(depth,-1)
		assert(g.current_level==depth)
		g.profile=g._biome_at_depth(depth)
		assert(g.world.biome_profile==g.profile)
		base=target_dir+"%s/e%02d/"%["natural" if tag.is_valid_int() else tag,depth]
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base))
		g.ui_root.hide()
		assert(not g.death_dialog.visible)
		g.suit_integrity=100
		g.boots_integrity=100
		g.helmet_integrity=100
		g.oxygen_tank_integrity=100
		g.health=100
		g.fatigue=100
		g.oxygen_seconds=600
		g.flashlight_charge=g._helmet_battery_duration()
		g.dev_mode=false
		g.surface_mode=false
		g.analysis_mode=true
		g.world.drone_lit_rooms={}
		g.revealed_mask.fill(1)
		for cave in g.world.caves:
			g.world.drone_lit_rooms[cave.id]=true
			g.explored_caves[cave.id]=true
		for t in g.world.corridors:
			g.walked_gallery_spans[t.id]=[t.points]
			g.completed_gallery_traces[t.id]=true
		g._ensure_solid_room_rocks()
		# Only the comparison view substitutes materials, after generating the native world.
		if tag=="oxidades":
			g.oxide_reference=true
			g.profile=1
		g._p81_enabled=true
		await preview.prepare_stratum(g,g.world.entry)
		preview.set_active(true)
		g.show()
		assert(g._p81_active() and preview.formations_active)
		var data:={"sites":str([g.flora_sites,g.material_sites,g.fauna_sites,g.descent_access,g.world.get("descent_position")]),"depth":depth,"profile":g.profile,"seed":g.world.seed,"entry":g.world.entry+1,"rooms":[],"links":[]}
		print("START ",depth," ",g.profile," ",g.world.caves.size()," ",g.world.corridors.size()," ",root.size)
		await rooms(g,preview,data)
		await galleries(g,preview,data)
		if tag!="oxidades" and tag!="ajust":await walk(g,preview)
		var out:=FileAccess.open(base+"map.json",FileAccess.WRITE)
		out.store_string(JSON.stringify(data))
		out.close()
		if (tag=="v673" or tag.is_valid_int()) and depth>3:
			g.oxide_reference=true
			g.profile=1
			base=target_dir+"ref/e%02d/"%depth
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base))
			preview.classic_floor_maps.clear()
			preview._apply_materials()
			var ref:={"depth":depth,"profile":1,"seed":g.world.seed,"entry":g.world.entry+1,"rooms":[],"links":[]}
			await rooms(g,preview,ref)
			await galleries(g,preview,ref)
			out=FileAccess.open(base+"map.json",FileAccess.WRITE)
			out.store_string(JSON.stringify(ref))
			out.close()
			g.oxide_reference=false
			g.profile=g._biome_at_depth(depth)
		print("DONE ",depth," failures ",failures)
	preview.set_active(false)
	g.queue_free()
	await process_frame
	await process_frame
	quit(failures)

func capture(g:Review,p:Preview,path:String,focus:Vector2,zoom:float)->Image:
	g.zoom_level=zoom
	g._focus_world_position(focus,zoom)
	g.seen.clear()
	for i in 2:
		p.sync(g)
		g.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var shot:=root.get_texture().get_image()
	assert(shot.save_jpg(path+".jpg",0.94)==OK)
	return shot

func rooms(g:Review,p:Preview,data:Dictionary):
	g.flashlight_on=false
	g.inspection_corridor_id= -1
	g.isometric_passage_id= -1
	for room in g.world.caves:
		g.current_cave_id=room.id
		g.selected_cave=room.id
		g.unit_position=room.position
		var exits:=g._visible_exits_for_cave(room.id)
		g.explorer_facing=exits[0].direction.normalized()
		var wall:=p.room_wall_texture(g,room.id).resource_path
		assert(wall.contains("/"+g.BIOME_ART.PROFILES[g.profile]+"/textures/paret_"))
		var ore:=g.material_sites.has(room.id)
		var row:={"id":room.id+1,"center":str(room.position),"wall":wall.get_file(),"mineral":g._mineral_type(room.id) if ore else "-","art":g._mineral_texture_for_cave(room.id).resource_path.get_file() if ore else "-","flora":g.flora_sites.has(room.id),"lamps":g._room_3d_installed_lamps(room).size(),"doors":[]}
		var zoom:=4.6
		if g._is_biome_workshop(room.id):zoom=3.45
		for e in exits:
			var diff:=g._render_project_delta(e.position-room.position)
			zoom=minf(zoom,minf(550.0/maxf(1,absf(diff.x)),290.0/maxf(1,absf(diff.y))))
		await capture(g,p,base+"general_%02d"%(room.id+1),room.position,minf(2.8,zoom*0.68))
		var shot:=await capture(g,p,base+"s%02d"%(room.id+1),room.position,zoom)
		var ratio:=Vector2(shot.get_size())/g.get_viewport_rect().size
		for e in exits:
			var key:=Vector2i(room.id,e.corridor_id)
			var center:=Vector2i(g._world_to_screen(e.position)*ratio)
			var box:=Rect2i(center-Vector2i(190,179),Vector2i(380,310))
			box.position=box.position.clamp(Vector2i.ZERO,shot.get_size()-box.size)
			var name:="s%02d_g%02d"%[room.id+1,e.corridor_id+1]
			assert(shot.get_region(box).save_png(base+name+".png")==OK)
			var v:Array=g.seen.get(key,[])
			if v.is_empty():
				print("MISSING ",name," ",base)
				failures+=1
			row.doors.append({"name":name,"id":e.corridor_id+1,"pos":str(e.position),"dir":str(e.direction),"axis":str(v[0]) if v.size()>0 else "?","art":v[3] if v.size()>3 else "mesh","flip":v[4] if v.size()>3 else false,"x":center.x,"y":center.y})
		data.rooms.append(row)
	print("ROOMS ",base)

func galleries(g:Review,preview:Preview,data:Dictionary):
	var folder:=base
	for link in g.world.corridors:
		var sites:=g._gallery_light_sites(link)
		var point:Vector2
		var axis:Vector2
		if sites.is_empty():
			var path:PackedVector2Array=link.points
			var length:=0.0
			for i in range(1,path.size()):length+=path[i-1].distance_to(path[i])
			point=g._v56_sample_polyline(path,length*0.5).point
			axis=point.direction_to(g._v56_sample_polyline(path,length*0.5+3).point)
		else:
			var site:Dictionary=sites[sites.size()/2]
			point=site.position
			axis=site.direction
		var location:=point-axis*8.0
		if g._cave_at_position(location)>=0 or not g._point_inside_corridor(location,link):location=point
		var n:int=link.id+1
		data.links.append({"id":n,"a":link.a+1,"b":link.b+1,"lamps":sites.size(),"location":str(location)})
		g.explorer_facing=axis
		g.current_cave_id=link.a
		g.selected_cave=link.a
		g.inspection_corridor_id= -1
		g.isometric_passage_id= -1
		g.unit_position=g.world.caves[link.a].position
		g.flashlight_on=false
		await capture(g,preview,folder+"volta_%02d"%n,point,3.8)
		g.current_cave_id= -1
		g.inspection_corridor_id=link.id
		g.isometric_passage_id=link.id
		g.unit_position=location
		g.flashlight_on=true
		await capture(g,preview,folder+"pas_%02d"%n,location,6.2)
		assert(preview.gallery_opening_radii.has(link.id))
		var floor_mat:ShaderMaterial=preview.gallery_floor_materials[link.id]
		assert((floor_mat.get_shader_parameter("floor_strip")==Vector4.ZERO)==sites.is_empty())
		if g.profile in [4,7,10,13,16,19,20]:
			assert(floor_mat.get_shader_parameter("garden_layer").resource_path.contains("/"+g.BIOME_ART.PROFILES[g.profile]+"/textures/paret_"))
			for wall in preview.gallery_shell_materials[link.id]:
				assert(wall.get_shader_parameter("garden_layer").resource_path.contains("/"+g.BIOME_ART.PROFILES[g.profile]+"/textures/coberta_"))

	print("GALLERIES ",base)

func walk(g:Review,preview:Preview):
	var folder:=base
	var report:=FileAccess.open(folder+"rutes.tsv",FileAccess.WRITE)
	report.store_line("galeria\tsortida\tarribada\tpassos\tdistancia\tresultat")
	g.rockfall_cooldown=50000

	for link in g.world.corridors:
		g.unit_position=g._arrival_point(link.a,link.id)
		for reverse in [false,true]:
			# Each crossing starts with fresh consumables, independently of total test time.
			g.suit_integrity=100
			g.boots_integrity=100
			g.helmet_integrity=100
			g.oxygen_tank_integrity=100
			g.health=100
			g.fatigue=100
			g.oxygen_seconds=600
			g.flashlight_charge=g._helmet_battery_duration()
			var src:int=link.b if reverse else link.a
			var dst:int=link.a if reverse else link.b
			g.current_cave_id=src
			g.selected_cave=src
			g.flashlight_on=true
			g.inspection_corridor_id=link.id
			g.inspection_destination_cave_id=dst
			g.isometric_passage_id=link.id
			g._ignore_fauna_on_transit=true
			g._smooth_walk_speed=0
			var goal:=g._arrival_point(dst,link.id)
			g.move_path=g._path_for_order({"corridor_id":link.id,"position":goal})
			g.selected_route=g.move_path.duplicate()
			g.move_target=goal
			g.moving=not g.move_path.is_empty()
			var length:=0.0
			var prev:=g.unit_position
			for point in g.move_path:
				length+=prev.distance_to(point)
				prev=point
			var walked:=0.0
			var steps:=0
			var in_passage:=false
			var outside:=0
			var closed:=0
			var index:=0
			var frames:=[minf(15.0,length*0.22),length*0.50,length-minf(17.0,length*0.22)]
			while g.moving and steps<900:
				prev=g.unit_position
				g._process_gameplay(0.06)
				steps+=1
				walked+=prev.distance_to(g.unit_position)
				var room:=g._cave_at_position(g.unit_position)
				if room<0:
					if g._point_inside_corridor(g.unit_position,link):in_passage=true
					else:outside+=1
					preview._sync_gallery_cutaway(g)
					if preview.gallery_opening_radii.get(link.id,0.0)<34.0:closed+=1
				elif room!=src and room!=dst:outside+=1
				if index<3 and walked>=frames[index]:
					var key:="tornada" if reverse else "anada"
					await capture(g,preview,folder+"%s_%02d_%d"%[key,link.id+1,index],g.unit_position,4.2)
					index+=1
			var ok:=index==3 and not g.death_dialog.visible and not g.moving and g.current_cave_id==dst and g._cave_at_position(g.unit_position)==dst and g.unit_position.distance_to(goal)<0.2 and in_passage and outside==0 and closed==0
			var line:="%d\t%d\t%d\t%d\t%.2f\t%s"%[link.id+1,src+1,dst+1,steps,walked,"OK" if ok else "ERROR"]
			if not ok:print(line)
			report.store_line(line)
			report.flush()
			if not ok:
				print("PROBLEM ",g.status_label.text," goal gap ",g.unit_position.distance_to(goal)," outside ",outside," tunnel ",in_passage," current ",g.current_cave_id," closed ",closed)
				failures+=1
				break
	report.close()
