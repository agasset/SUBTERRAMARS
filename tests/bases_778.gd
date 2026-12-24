extends SceneTree
class Review extends "res://scripts/organism_preview.gd".PreviewGame:
	var old:=false
	func _base_view_factor(cave: Dictionary, footprint: PackedVector2Array) -> float:
		return 1.12 if old else super._base_view_factor(cave,footprint)
	func _protect_base_steps(objects:Array[Dictionary])->void:
		if not old:super._protect_base_steps(objects)
	func _base_ground_contact(rect:Rect2)->void:
		if not old:super._base_ground_contact(rect)
class Preview extends "res://scripts/campaign_3d_preview.gd":
	var old:=false
	func _overview_base_lights()->bool:
		return not old
const OUT="res://docs/bases_778/"
func _initialize():
	run.call_deferred()

func run():
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1280,800)
	var g:=Review.new()
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	var p:=Preview.new()
	g._p81_preview=p
	g.add_child(p)
	p.show_legend=false
	g._p81_enabled=false
	g.hide()
	var seed_id:=134028 if OS.get_cmdline_user_args().is_empty() else int(OS.get_cmdline_user_args()[0])
	assert(await g._new_world(seed_id))
	await g._arrive_at_level_one()
	var depths: Array = [1,4,7,10,13,16,19,20]
	var args:=OS.get_cmdline_user_args()
	if args.size()>1:
		depths.clear()
		for value in args.slice(1):depths.append(int(value))
	for stage in depths:
		var d:=mini(stage,20)
		g.hide()
		p.helmet_mode=false
		p.set_active(false)
		g._p81_enabled=false
		g.old=false
		if d>1 and stage!=21:await g._change_underground_level(d,-1)
		var profile:=g._biome_at_depth(d)
		var id:int=g.world.entry
		var room:Dictionary=g.world.caves[id]
		g.ui_root.hide()
		g.analysis_mode=true
		g.surface_mode=false
		g.current_cave_id=id
		g.selected_cave=id
		g.revealed_mask.fill(1)
		g.world.drone_lit_rooms={}
		for c in g.world.caves:
			g.world.drone_lit_rooms[c.id]=true
			g.explored_caves[c.id]=true
		g._ensure_solid_room_rocks()
		g._p81_enabled=true
		await p.prepare_stratum(g,id)
		p.set_active(true)
		g.show()
		var focus:Vector2=room.position
		var z:=6.0 if d>=19 else 2.8
		for e in g._visible_exits_for_cave(id):
			var diff:=g._render_project_delta(e.position-room.position)
			z=minf(z,minf(510/maxf(1,absf(diff.x)),270/maxf(1,absf(diff.y))))
		if d<=20:
			var fp:=g._biome_base_footprint(room)
			print("PLACEMENT ",d," ",fp," exits ",g._base_mask_reaches_exits(g.world.walkable_mask,room))
			if fp.size()!=4 or not g._base_mask_reaches_exits(g.world.walkable_mask,room):
				push_error("Missing base")
				quit(1)
				return
			focus=(fp[0]+fp[2])*0.5
			assert(not g._segment_is_walkable(focus,focus,true))
			g.unit_position=g._level_access_position(id)
		var pad:=g._biome_base_footprint(room)
		var art:=g._biome_module_texture(profile)
		var width:=g._base_art_scale(art,room,pad[0].distance_to(pad[1])/52.0)*g.OXIDIZED_BASE_TEXTURE.get_width()*0.052
		print("VIEW ",profile," ",d," ",id+1," ",g._base_view_factor(room,pad))
		for detail in [false,true]:
			for old in [true,false]:
				g.old=old
				p.old=old
				g.zoom_level=minf(11.0,720.0/width) if detail else z
				g._focus_world_position(focus+Vector2.UP*width*0.52 if detail else room.position,g.zoom_level)
				for i in 4:
					p.sync(g)
					g._p94_sync_fog()
					g.queue_redraw()
					await process_frame
				await RenderingServer.frame_post_draw
				var img:=root.get_texture().get_image()
				var path:=OUT+str(seed_id)+"_"+str(profile)+("_abans" if old else "_ara")+("_detall" if detail else "_general")
				assert(img.save_jpg(path+".jpg",0.96)==OK)
				img.resize(420,263,Image.INTERPOLATE_LANCZOS)
				assert(img.save_jpg(path+"_mini.jpg",0.95)==OK)
		if d<20:
			p.helmet_mode=false
			var clicked:=g._try_click_biome_base(g._world_to_screen(focus)-Vector2.DOWN*10*g.zoom_level)
			var opened:=clicked and is_instance_valid(g.biome_base_menu) and g.biome_base_menu.visible
			print("WORKSHOP ",profile," ",opened)
			if not opened or not g._base_mask_reaches_exits(g.world.walkable_mask,room):
				quit(1)
				return
			if opened:g.biome_base_menu.hide()
	print("BASES OK")
	quit()
