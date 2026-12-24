extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
const Preview = preload("res://scripts/campaign_3d_preview.gd")
class Review extends Harness.PreviewGame:
	var profile:int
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
	func _biome_at_depth(_depth:int)->int:
		return profile

func _initialize():
	call_deferred("run")

func run():
	var g:=Review.new()
	var args:=OS.get_cmdline_user_args()
	g.profile=int(args[0]) if args.size() else 10
	var tag:="sales" if args.size()<2 else args[1].validate_filename()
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
	assert(await g._new_world(134027))
	g.ui_root.hide()
	g.dev_mode=true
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
	g._p81_enabled=true
	g.hide()
	await preview.prepare_stratum(g,g.world.entry)
	preview.set_active(true)
	g.show()
	assert(g._p81_active() and preview.formations_active)

	var folder:="res://docs/jardins_647/"+tag+"/"
	if g.profile==20: folder="res://docs/nucli_671/boques/"+tag+"/"
	if g.profile==19: folder="res://docs/llindar_670/boques/"+tag+"/"
	if g.profile==16: folder="res://docs/biologiques_669/boques/"+tag+"/"
	if g.profile==13: folder="res://docs/geotermiques_666/boques/"+tag+"/"
	if g.profile==4: folder="res://docs/cristallines_665/boques/"+tag+"/"
	if g.profile==7: folder="res://docs/glacials_663/boques/"+tag+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var candidates:=[]
	var report:=FileAccess.open(folder+"boques.tsv",FileAccess.WRITE)
	report.store_line("cas\tsala\tgaleria\tbase\tmirall\tart\tmirall_art\tx\ty")
	for room in g.world.caves:
		g.current_cave_id=room.id
		g.selected_cave=room.id
		g.unit_position=room.position
		var exits:=g._visible_exits_for_cave(room.id)
		g.explorer_facing=exits[0].direction.normalized()
		g.zoom_level=4.2
		g._focus_world_position(g.unit_position,g.zoom_level)
		g.seen.clear()
		var shot:=await capture(g,preview)
		var ratio:=Vector2(shot.get_size())/g.get_viewport_rect().size
		for e in exits:
			var key:=Vector2i(room.id,e.corridor_id)
			assert(g.seen.has(key),str(key))
			var row:Array=g.seen[key]
			var center:=Vector2i(g._world_to_screen(e.position)*ratio)
			var name:="s%02d_g%02d"%[room.id+1,e.corridor_id+1]
			record(report,name,key,row)
			candidates.append([key,row[0],e.position])
			var box:=Rect2i(center-Vector2i(320,358),Vector2i(640,512))
			box.position=box.position.clamp(Vector2i.ZERO,shot.get_size()-box.size)
			assert(shot.get_region(box).save_png(folder+name+".png")==OK)
		shot.resize(1600,roundi(1600.0*shot.get_height()/shot.get_width()),Image.INTERPOLATE_LANCZOS)
		assert(shot.save_png(folder+"s%02d.png"%(room.id+1))==OK)
		print("ROOM ",room.id+1," ",exits.size())
	assert(candidates.size()==2*g.world.corridors.size())
	for id in range(145,157):
		for mirror in [false,true]:
			var art:="natural_open_%02d"%(id-144)
			var marks:Array=g.MOUTH_SPRITE_AXES[art]
			var axis:Vector2=(marks[1]-marks[0]).normalized()
			if mirror:axis.x= -axis.x
			var best:Array
			var score:=-2.0
			for c in candidates:
				if c[1].y<0:continue
				if axis.dot(c[1])>score:
					best=c
					score=axis.dot(c[1])
			g.target=best[0]
			g.forced={"sprite":art,"mirrored":mirror}
			g.current_cave_id=g.target.x
			g.selected_cave=g.target.x
			g.unit_position=g.world.caves[g.target.x].position
			g.zoom_level=5.2
			g._focus_world_position(best[2],g.zoom_level)
			g.seen.clear()
			var shot:=await capture(g,preview)
			var center:=Vector2i(g._world_to_screen(best[2])*Vector2(shot.get_size())/g.get_viewport_rect().size)
			var name:="id%d_%d"%[id,int(mirror)]
			var row:Array=g.seen[g.target]
			row[1]=art
			row[2]=mirror
			record(report,name,g.target,row)
			assert(row.size()>=5)
			assert(shot.get_region(Rect2i(center-Vector2i(420,448),Vector2i(840,680))).save_png(folder+name+".png")==OK)
		print("ID ",id)
	report.close()
	preview.set_active(false)
	g.queue_free()
	await process_frame
	await process_frame
	print("MOUTHS_OK")
	quit()

func record(file:FileAccess,name:String,key:Vector2i,row:Array):
	file.store_line("%s\t%d\t%d\t%s\t%d\t%s\t%d\t%.5f\t%.5f"%[name,key.x+1,key.y+1,row[1],int(row[2]),row[3] if row.size()>3 else "mesh",int(row[4]) if row.size()>3 else 0,row[0].x,row[0].y])

func capture(g:Review,p:Preview)->Image:
	for i in 4:
		p.sync(g)
		g.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()
