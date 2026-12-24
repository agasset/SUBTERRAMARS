extends SceneTree
const Review=preload("res://scripts/organism_preview.gd").PreviewGame
const OUT="res://docs/boques_790/"
func _initialize():
	run.call_deferred()

func run():
	var args:=OS.get_cmdline_user_args()
	var mode: String=args[0] if not args.is_empty() else "check"
	if mode not in ["abans","ara","pas"] or not OS.get_user_data_dir().replace("\\","/").contains("/tmp/"):
		push_error("Cal executar la prova amb un perfil temporal i un mode vàlid.")
		quit(1)
		return
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(960,600)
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
	assert(await g._new_world(seed_id))
	await g._arrive_at_level_one()
	var report:=FileAccess.open(OUT+mode+".tsv",FileAccess.WRITE)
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
		g._p81_enabled=true
		await p.prepare_stratum(g,g.current_cave_id)
		p.set_active(true)
		g.show()
		var items:=[]
		for link in g.world.corridors:
			for side in ["a","b"]:
				var room:int=link[side]
				var v:Vector2=link["direction_"+side].normalized()
				var at:Vector2=link["exit_"+side]
				if mode=="pas" and absf(v.x)<0.72:continue
				var key:="%02d_%02d_%02d"%[d,link.id+1,room+1]
				g.selected_cave=room
				g.current_cave_id=room
				g.unit_position=at if mode=="pas" else g.world.caves[room].position
				g.zoom_level=5.5
				g._focus_world_position(at+Vector2.UP*14,5.5)
				p.sync(g)
				g.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				var img:=root.get_texture().get_image()
				assert(img.save_jpg(OUT+mode+key+".jpg",0.94)==OK)
				var xy:=Vector2i(g._world_to_screen(at)*Vector2(img.get_size())/g.get_viewport_rect().size)
				var crop:=img.get_region(Rect2i(xy-Vector2i(250,220),Vector2i(500,340)))
				crop.resize(110,75,Image.INTERPOLATE_LANCZOS)
				crop.convert(Image.FORMAT_RGB8)
				var group:=0 if absf(v.x)>=0.72 else (1 if v.y<0 else 2)
				items.append([group,v.x,key,crop,v])
		items.sort_custom(func(a,b):return a[0]<b[0] or (a[0]==b[0] and a[1]<b[1]))
		var sheet:=Image.create(1100,76*ceili(items.size()/10.0),false,Image.FORMAT_RGB8)
		for i in items.size():
			var item=items[i]
			sheet.blit_rect(item[3],Rect2i(0,0,110,75),Vector2i(i%10*110,i/10*76))
			report.store_line("%s\t%d\t%d\t%d\t%s"%[item[2],g._biome_at_depth(d),i,item[0],item[4]])
		report.flush()
		sheet.save_jpg(OUT+mode+"_%02d.jpg"%d,0.96)
		print("DONE ",d," ",items.size())
	quit()
