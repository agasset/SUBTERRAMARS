extends SceneTree
const Game = preload("res://tests/orde_717.gd").TestGame
const Preview = preload("res://scripts/campaign_3d_preview.gd")
const Store = preload("res://scripts/local_save_store.gd")
const OUT := "res://docs/vida_724/"
const BASE := "/Godot/app_userdata/SUBTERRA- MARS/"
func _initialize():
	call_deferred("run")

func run():
	var args:=OS.get_cmdline_user_args()
	var log_rows:=[]
	var g:=Game.new()
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	var preview:=Preview.new()
	g._p81_preview=preview
	g.add_child(preview)
	preview.show_legend=false
	g._p81_enabled=false
	g.hide()
	for depth in range(int(args[0]),int(args[1])+1):
		var path:="d%d.sav"%maxi(2,depth)
		var prev:Dictionary=Store.read_profile_file("res://tmp/b639/survival717_kenji"+BASE+path).game
		var recent:Dictionary=Store.read_profile_file("res://tmp/b639/survival724_new"+BASE+path).game
		var row:={"depth":depth}
		var room:=-1
		for tag in ["old","new"]:
			var state:Dictionary=prev if tag=="old" else recent
			g._restore_saved_game(state)
			if depth==1: await g._change_underground_level(1,-1)
			assert(g.current_level==depth)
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
			if room<0:
				room=g.flora_sites.keys()[0]
				for r in g.flora_sites:
					if g.fauna_sites.has(r) and g.flora_sites[r].distance_to(g.fauna_sites[r])<85:
						room=r
						break
				row.room=room+1
				row.seed=g.world.seed
			assert(g.flora_sites.has(room) and g.world.seed==row.seed)
			g.analyzed_flora[room]=true
			var site:Vector2=g.flora_sites[room]
			var center:Vector2=g.world.caves[room].position
			g.selected_cave=room
			g.current_cave_id=room
			g.unit_position=site.move_toward(center,28.0)
			g.fauna_time=12.0
			g._p81_enabled=true
			await preview.prepare_stratum(g,room)
			preview.set_active(true)
			g.show()
			assert(g._p81_active() and preview.formations_active)
			for z in [4,9]:
				g.zoom_level=float(z)
				g._focus_world_position(center if z==4 else site,float(z))
				for frame in 4:
					preview.sync(g)
					g.queue_redraw()
					await process_frame
				await RenderingServer.frame_post_draw
				assert(root.get_texture().get_image().save_jpg(OUT+"%s_%d_%d.jpg"%[tag,depth,z],0.94)==OK)
			var family:String=g.flora_species_by_room[room].get_slice("~",0)
			row[tag]=g.FLORA_SPECIES[family].name
			print("VIEW ",tag," ",depth," ",room+1," ",family," ",preview.cache_status)
			g.hide()
			preview.set_active(false)
			g._p81_enabled=false
		log_rows.append(row)
	var f:=FileAccess.open(OUT+"views"+args[0]+".js",FileAccess.WRITE)
	f.store_string("const views"+args[0]+"="+JSON.stringify(log_rows))
	f.close()
	g.queue_free()
	await process_frame
	await process_frame
	print("VIEWS OK ",log_rows.size())
	quit()
