extends SceneTree
const OUT="res://docs/trajectes_781/"
class Review extends "res://scripts/organism_preview.gd".PreviewGame:
	var old:=false
	var samples:Array[float]=[]
	var profiles:Dictionary={}
	var phase:=""
	var direction:=1.0
	func _draw_shaft_carriage(view:CanvasItem,deck:Vector2,width:float,lit:bool=false,trip_profile:int=-1)->void:
		if view!=self and trip_profile>=0:
			var progress:=0.5+(deck.y-get_viewport_rect().size.y*0.5-24.0)/92.0*direction
			samples.append(progress)
			var art: int = (0 if surface_mode else _biome_at_depth(current_level)) if old else trip_profile
			profiles[art]=true
			if progress>=0.97:phase="fre"
			elif progress>=0.50:phase="pou"
			elif progress<0.1:phase="inici"
		elif absf(_lift_departure_step)>0.045:
			phase="sortida"
		super._draw_shaft_carriage(view,deck,width,lit,-1 if old else trip_profile)
var g:=Review.new()
var p:=preload("res://scripts/campaign_3d_preview.gd").new()
var tag:=""
var done:={}
func _initialize():
	run.call_deferred()
func photograph(label:String):
	if done.has(label):return
	done[label]=true
	var img:=root.get_texture().get_image()
	assert(img.save_jpg(OUT+tag+label+".jpg",0.95)==OK)
	img.resize(384,240,Image.INTERPOLATE_LANCZOS)
	img.save_jpg(OUT+tag+label+"_mini.jpg",0.92)
func monitor():
	if not g.phase.is_empty():
		photograph(g.phase)
		g.phase=""
func room():
	g.ui_root.hide()
	p.set_active(not g.surface_mode)
	if g.surface_mode:
		g.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		return
	g.analysis_mode=true
	g.revealed_mask.fill(1)
	g.explored_caves[g.current_cave_id]=true
	g.world.drone_lit_rooms={g.current_cave_id:true}
	g.zoom_level=4.0
	g._focus_world_position(g.unit_position,g.zoom_level)
	for i in 4:
		p.sync(g)
		g.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
func trip(dest:int,up:bool):
	var start:=g.current_level
	var profile:=0 if g.surface_mode else g._biome_at_depth(start)
	var arrival:=int(g.inactive_levels[dest].descent_access) if up and dest>0 else -1
	tag="%02d_%02d_%s_"%[start,dest,"abans" if g.old else "ara"]
	done.clear()
	g.samples.clear()
	g.profiles.clear()
	g.direction=-1.0 if up else 1.0
	await room()
	photograph("sala")
	RenderingServer.frame_post_draw.connect(monitor)
	await g._play_shaft_transition(dest,arrival,up)
	RenderingServer.frame_post_draw.disconnect(monitor)
	await room()
	photograph("arribada")
	print("TRIP ",tag," ",profile," frames ",g.samples.size()," art ",g.profiles.keys()," phases ",done.keys())
	assert(g.current_level==dest and g.surface_mode==(dest==0))
	if dest>0:
		assert(g.current_cave_id==(arrival if up else g.world.entry))
		assert(g.unit_position.distance_to(g._level_access_position(g.current_cave_id))<1.0)
	assert(not g._shaft_transition_active and g._lift_departure_room==-1 and g._lift_departure_step==0)
	assert(g.samples.size()>8 and g.samples.front()<0.1 and g.samples.back()>0.98)
	for i in range(1,g.samples.size()):assert(g.samples[i]>=g.samples[i-1]-0.0001)
	if not g.old:assert(g.profiles.keys()==[profile])
func run():
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1280,800)
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	g._p81_preview=p
	g.add_child(p)
	p.show_legend=false
	g._p81_enabled=false
	g.hide()
	assert(await g._new_world(134028))
	await g._arrive_at_level_one()
	for arg in OS.get_cmdline_user_args():
		var d:=int(arg)
		g.hide()
		p.set_active(false)
		g._p81_enabled=false
		g._isolated_campaign_preview=true
		if d>0:
			if g.current_level!=d:await g._change_underground_level(d,-1)
			g.explored_caves[g.descent_access]=true
			await g._change_underground_level(d+1,-1)
		g._p81_enabled=true
		await p.prepare_stratum(g,g.current_cave_id)
		g._isolated_campaign_preview=false
		p.set_active(true)
		g.show()
		for old in [true,false]:
			g.old=old
			await trip(d,true)
			await trip(d+1,false)
	print("TRAJECTES OK")
	quit()
