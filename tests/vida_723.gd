extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
const Preview = preload("res://scripts/campaign_3d_preview.gd")
class Review extends Harness.PreviewGame:
	var profile:int
	func _biome_at_depth(_depth:int)->int:
		return profile

func _initialize():
	call_deferred("run")

const OUT:="res://docs/vida_723/"
var completed:=0
func run():
	var args:=OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var requested:=0
	for id in [1,10,7,4,13,16,19,20]:
		if args.size()==1 or str(id) in args:
			requested+=1
			await scene(id,args[0])
			if completed!=requested:
				quit(1)
				return
	await create_timer(0.5).timeout
	print("VIDA OK")
	quit()

func scene(biome:int,tag:String):
	var g:=Review.new()

	g.profile=biome
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_process(false)
	g.game_audio.set_enabled(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	var preview:=Preview.new()
	g._p81_preview=preview
	g.add_child(preview)
	preview.show_legend=false
	assert(await g._new_world(134027))
	g.ui_root.hide()
	for group in [g.flora_species_by_room,g.fauna_species_by_room]:
		assert(not group.is_empty())
		for name in group.values():
			assert(Art.is_redesigned(name))
			var family: String = name.get_slice("~",0)
			assert(int(g.FLORA_SPECIES.get(family,g.FAUNA_SPECIES.get(family,{})).biome)==biome)
	print("GENERACIO ",biome," ",g.flora_species_by_room.size()," ",g.fauna_species_by_room.size())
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


	var id := -1
	for room in g.flora_sites:
		if g._flora_is_visible_in_room(room) and not g._is_final_room(room):
			id=room
			break
	assert(id>=0)
	var site: Vector2 = g.flora_sites[id]
	var center: Vector2 = g.world.caves[id].position
	g.selected_cave=id
	g.current_cave_id=id
	g.unit_position=site.move_toward(center,19.0)
	g.fauna_time=(fposmod(0.5-float(posmod(hash([g.world.seed,id,"bloom"]),628))/100.0,1.0)+1.0)/0.11
	for zoom in [4.0,10.0]:
		g.zoom_level=zoom
		g._focus_world_position(center if zoom==4.0 else site,zoom)
		for frame in 5:
			preview.sync(g)
			g.queue_redraw()
			await process_frame
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(OUT+"%s_%d_%d.png"%[tag,biome,int(zoom)])==OK)
	print("SALA ",biome," ",id," ",g.flora_species_by_room[id]," ",preview.cache_status)
	if biome>=13:
		for room in g.fauna_sites:
			if not g._fauna_is_visible_in_room(room): continue
			var enemy: Dictionary=g.defence_system.predator(g,room)
			if enemy.is_empty(): continue
			assert(enemy.species in Art.DEEP_PREDATORS[biome])
			var pos: Vector2=g._fauna_position(room)
			g.selected_cave=room
			g.current_cave_id=room
			g.unit_position=pos.move_toward(g.world.caves[room].position,35.0)
			g.zoom_level=8.0
			g._focus_world_position(pos,8.0)
			for frame in 6:
				preview.sync(g)
				g.queue_redraw()
				await process_frame
			await RenderingServer.frame_post_draw
			print("DEPREDADOR ",biome," ",enemy.species)
			assert(root.get_texture().get_image().save_png(OUT+"fauna_%d.png"%biome)==OK)
			break
	preview.set_active(false)
	g.queue_free()
	await process_frame
	await process_frame
	completed+=1

const Art = preload("res://scripts/oxide_organism_sprites.gd")
