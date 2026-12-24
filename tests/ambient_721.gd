extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
const Preview = preload("res://scripts/campaign_3d_preview.gd")
class Review extends Harness.PreviewGame:
	var profile:int
	func _biome_at_depth(_depth:int)->int:
		return profile

func _initialize():
	call_deferred("run")

const OUT:="res://docs/ambient_721/"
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
	print("AMBIENT OK")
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


	var id:int=g.material_sites.keys()[0]
	var center:Vector2=g.world.caves[id].position
	var site:Vector2=g.material_sites[id]
	g.selected_cave=id
	g.current_cave_id=id
	g.unit_position=site.move_toward(center,14.0)
	g.fauna_time=12.0
	g.zoom_level=4.0
	g._focus_world_position(center,4.0)
	g._tick_boot_dust(0.01)
	for frame in 5:
		preview.sync(g)
		g.queue_redraw()
		await process_frame
	g._tick_movement_step(center,g.unit_position,center.distance_to(g.unit_position))
	g._emit_mining_impact(id,true)
	g._tick_boot_dust(0.23)
	print("SCENE ",biome," ",id," dust ",g._boot_dust.size()," tracks ",g._boot_tracks.size()," vault ",preview.vault_dust_sites.get(id,[]).size()," chips ",preview.wall_chip_sites.get(id,[]).size()," ",preview.cache_status)
	for zoom in [4.0,9.0]:
		g.zoom_level=zoom
		g._focus_world_position(center if zoom==4.0 else site,zoom)
		for frame in 3:
			preview.sync(g)
			g.queue_redraw()
			await process_frame
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(OUT+"%s_%d_%d.png"%[tag,biome,int(zoom)])==OK)
	if tag!="abans":
		assert(g._boot_dust.size()>=49)
		g._tick_boot_dust(0.52)
		g.queue_redraw()
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(OUT+"dispersio_%d.png"%biome)==OK)
		assert(not preview.vault_dust_sites.get(id,[]).is_empty())
		g._start_oxide_tremor(id,1234)
		g._tick_oxide_tremor(0.25)
		assert(g._tremor_room==id and not g._tremor_offset.is_zero_approx())
		g._tick_oxide_tremor(5.0)
		assert(g._tremor_room==-1 and g._tremor_offset==Vector2.ZERO)
		g._tick_movement_step(center-Vector2(12,0),center+Vector2(12,0),24)
		assert(not g._boot_tracks.is_empty())
		g.rockfall_position=center
		var count:=g._boot_dust.size()
		g._emit_rockfall_impact(true)
		assert(g._boot_dust.size()==count+42)
		var wind=g.game_audio.gallery_wind
		var wall=g.game_audio.wall_audio
		wall.tick(g,0.1,false)
		assert(wall._profile==biome)
		for i in 2:
			wall._wait=0
			wall.tick(g,0.1,false)
		assert(g._tremor_room==id and wall.playing)
		wall.tick(g,0.1,true)
		assert(not wall.playing)
		var link:Dictionary=g.world.corridors[0]
		g.unit_position=link.exit_a
		wind.tick(g,0.2,false)
		assert(wind.playing and wind._profile==biome)
		g.taking_field_photo=true
		wind.tick(g,0.2,false)
		assert(not wind.playing)
		g.taking_field_photo=false
		print("CHECK ",biome," steps ",g._boot_tracks.size()," gust ",wind.sample_wind(g))
		var sound=g.game_audio
		sound.set_enabled(true)
		sound.music_player.stop()
		g.unit_position=center
		g.moving=true
		sound._process(0.2)
		assert(sound._breath_effort>0)
		g.moving=false
		print("FAUNA ",g.fauna_sites.keys()," predators ",g.world.get("predators_v1",{}).keys())
		# Test a passive animal after the screenshots even if this seed
		# assigns both local species to hostile encounters.
		var predators:Dictionary=g.world.get("predators_v1",{})
		g.world.predators_v1={}
		for fauna in [false,true]:
			var sites:Dictionary=g.fauna_sites if fauna else g.flora_sites
			var heard:=false
			for room in sites:
				g.current_cave_id=room
				g.unit_position=g._fauna_position(room) if fauna else sites[room]
				if fauna:g.analyzed_fauna[room]=true
				else:g.analyzed_flora[room]=true
				sound._nature_in=0.0
				var kind:="chirp" if fauna else "leaves"
				sound.cooldowns.erase(kind)
				sound._nature_tick(g,0.1)
				print(kind," ",room," ",g._cave_at_position(g.unit_position)," ",sound.cooldowns.keys())
				if not sound.cooldowns.has(kind):continue
				if fauna:
					var old:=g._boot_dust.size()
					g._emit_fauna_dust(room,g.unit_position,g.unit_position+Vector2.RIGHT*17)
					assert(g._boot_dust.size()==old+12)
				heard=true
				break
			assert(heard,str(biome)+" fauna="+str(fauna))
		g.world.predators_v1=predators
		print("BREATH AND NATURE ",biome)
		sound.set_enabled(false)
		preview.helmet_mode=true
		wind.tick(g,0.2,false)
		wall.tick(g,0.2,false)
		assert(not wind.playing and not wall.playing)
		preview.helmet_mode=false
		for voice in sound.voices:voice.stop()
		await create_timer(0.25).timeout
	preview.set_active(false)
	g.queue_free()
	await process_frame
	await process_frame
	completed+=1
