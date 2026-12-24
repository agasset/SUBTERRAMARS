extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
const Preview = preload("res://scripts/campaign_3d_preview.gd")
var g:=Trial.new()
var preview:=Preview.new()
var OUT:String
func _initialize():
	run.call_deferred()

class Trial extends Harness.PreviewGame:
	var refuse_write:=false
	func _save_active_profile()->bool:
		if refuse_write:return false
		_isolated_campaign_preview=false
		var ok:=_store_active_profile(false)
		_isolated_campaign_preview=true
		assert(ok)
		return ok

func photo(name:String,z:float=3.8):
	g.zoom_level=z
	g._focus_world_position(g.world.caves[g.selected_cave].position,z)
	for i in 3:
		preview.sync(g)
		g.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_jpg(OUT+name+".jpg",0.97)==OK)

func run():
	var args:=OS.get_cmdline_user_args()
	var mode:=args[0]
	var campaign:=int(args[1])
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b639/story684/"))
	assert(mode in ["start","continue","activate","complete"])
	OUT="res://docs/campanya_684/%d/"%campaign
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	root.gui_embed_subwindows=true
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1280,800)
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	g._p81_preview=preview
	g.add_child(preview)
	preview.show_legend=false
	g._p81_enabled=false
	g.hide()
	if mode=="start":
		g.astronaut_id="CREW_01"
		assert(await g._new_world(campaign))
		await g._arrive_at_level_one()
		assert(g.collected_martian_relics.is_empty())
	else:
		assert(g._resume_autosave())
		assert(g.astronaut_id=="CREW_01")
		print("ORDER ",g.campaign_biome_order)
		print("LOAD ",g.current_level," ",g.collected_martian_relics.size()," ",g.placed_relics.size()," ",g.expedition_completed)
	if mode=="continue":
		assert(g.current_level==10 and g.collected_martian_relics.size()==10)
		assert(g.placed_relics.is_empty() and not g.expedition_completed)
		for index in 10:assert(g.collected_martian_relics.get(index,false))
	if mode in ["start","continue"]:
		Engine.max_fps=160
		for depth in range(g.current_level,21):
			assert(g.current_level==depth)
			assert(g.world.martian_relics_v1.size()==1)
			var item:Dictionary=g.world.martian_relics_v1[0]
			assert(item.id==depth-1)
			if not g.collected_martian_relics.has(item.id):
				await setup_view(item.cave_id)
				var center:Vector2=g.world.caves[item.cave_id].position
				g.unit_position=item.position.move_toward(center,19.0)
				assert(g._cave_at_position(g.unit_position)==item.cave_id)
				await photo("e%02da"%depth)
				g._handle_world_left_click(g._world_to_screen(item.position)-Vector2.DOWN*14)
				print("GET ",depth," ",item.cave_id+1," ",g.MartianRelics.NAMES[item.id]," ",g.status_label.text)
				assert(g.collected_martian_relics.get(item.id,false))
				await photo("e%02db"%depth)
			assert(g.collected_martian_relics.size()==depth and g.placed_relics.is_empty())
			assert(not g.expedition_completed)
			if depth==20:break
			if depth==10 and mode=="start":
				await finish(mode)
				return
			var access:=g.descent_access
			g.selected_cave=access
			g.current_cave_id=access
			g.explored_caves[access]=true
			g.unit_position=g._level_access_position(access)
			assert(g._at_lower_level_access())
			if g.CampaignRules.is_boundary(depth):
				for id in g.CampaignRules.required_modifiers(g._next_biome_id()):
					g.owned_modifiers[id]=true
					g.equipped_modifiers[g.EQUIPMENT_MODIFIERS[id][0]]=id
				g.bio_scanner_tier=2
			assert(g._biome_exit_is_ready())
			if g._ladder_uses_left()<=0:g.ladder_uses_spent=0
			preview.set_active(false)
			g._p81_enabled=false
			g.hide()
			await g._descend_to_lower_level()
			print("DOWN ",depth," -> ",g.current_level)
			assert(g.current_level==depth+1)
	assert(g.current_level==20 and g.collected_martian_relics.size()==20)
	var room:Dictionary=g.world.caves[g.world.objective]
	await setup_view(room.id)
	var r:=g.CoreAltar.radius(g,room)
	g.unit_position=room.position+Vector2(0.65,0.27)*r
	g._update_base_return_availability()
	assert(g._can_complete_final_research())
	if mode=="complete":
		assert(g.expedition_completed and g.placed_relics.size()==20)
		assert(g._story_winners().has(g.astronaut_id))
		assert(g.achievements_unlocked.has("SM_MARS_CORE"))
		assert(g.run_statistics.has("finish_date") and g.inactive_levels.size()>=19)
		for index in 20:
			assert(g.collected_martian_relics.get(index,false))
			assert(g.placed_relics.get(index,false))
		await photo("restored",6.4)
		var original=g.run_statistics.finish_date
		g._complete_final_research()
		assert(g._intro_playing)
		for layer in g.get_children():
			if layer is CanvasLayer:
				for node in layer.get_children():
					if node.get_script()==g.MissionEnding:node._finish()
		await process_frame
		assert(g.victory_dialog.visible and not g._intro_playing and g.run_statistics.finish_date==original)
		print("REPLAY OK ",original)
		g.victory_dialog.hide()
		g.restart_run_dialog.canceled.emit()
		await process_frame
		await process_frame
		assert(g.victory_dialog.visible and not g._intro_playing)
		print("CANCEL OK")
	else:
		assert(not g.expedition_completed)
		if mode=="activate":
			assert(g.placed_relics.size()==10)
			for index in 10:assert(g.placed_relics.has(index*7%20))
		await photo("loaded" if mode=="activate" else "empty",6.4)
		for j in range(g.placed_relics.size(),20):
			var slot:=(j*7)%20
			var foot:Vector2=g._world_to_screen(room.position+g.CoreAltar.offset(slot,r))
			g._handle_world_left_click(foot-Vector2.DOWN*r*g.zoom_level*0.055)
			assert(g.placed_relics.has(slot) and g.placed_relics.size()==j+1)
			assert(not g.expedition_completed)
			if j in [0,9,18,19]:await photo("p%02d"%(j+1),6.4)
			if j==9:
				await finish(mode)
				return
		g.refuse_write=true
		var record:=g.expedition_record.duplicate(true)
		var stats:=g.run_statistics.duplicate(true)
		g._handle_world_left_click(g._world_to_screen(room.position))
		assert(not g.expedition_completed and not g._intro_playing)
		assert(g.placed_relics.size()==20 and not g.achievements_unlocked.has("SM_MARS_CORE"))
		assert(record==g.expedition_record and stats==g.run_statistics)
		print("ROLLBACK OK")
		g.refuse_write=false
		await ending(room)
	await finish(mode)

func setup_view(id:int):
	g.selected_cave=id
	g.current_cave_id=id
	g.unit_position=g.world.caves[id].position
	g._reveal_entire_room(g.world.caves[id])
	g.explored_caves[id]=true
	if not g.world.has("drone_lit_rooms"):g.world.drone_lit_rooms={}
	g.world.drone_lit_rooms[id]=true
	g._p81_enabled=true
	await preview.prepare_stratum(g,id)
	preview.set_active(true)
	g.show()
	g.ui_root.hide()

func ending(room:Dictionary):
	g._handle_world_left_click(g._world_to_screen(room.position))
	assert(g.expedition_completed and g._intro_playing)
	var clip
	for child in g.get_children():
		if child is CanvasLayer:
			for node in child.get_children():
				if node.get_script()==g.MissionEnding:clip=node
	assert(clip!=null and clip.sequence.size()==21 and not clip.secret)
	var voices:={}
	print("DUB ",clip.dub.language)
	var seen:=0
	var last:=0.0
	while g._intro_playing:
		await process_frame
		if not g._intro_playing:break
		assert(clip.elapsed>=last and clip.elapsed-last<1.0)
		last=clip.elapsed
		if clip.dub.active():
			voices[clip.dub.current]=true
		if last>=seen*clip.SHOT+5.0 and seen<21:
			print("SHOT ",seen+1," ",last," ",clip.caption(seen))
			await RenderingServer.frame_post_draw
			assert(root.get_texture().get_image().save_jpg(OUT+"shot%02d.jpg"%(seen+1),0.95)==OK)
			seen+=1
	assert(seen==21 and last>209 and g.victory_dialog.visible)
	print("VICTORY ",last," voices ",voices.size()," ",voices.keys())
	await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_jpg(OUT+"victory.jpg",0.95)==OK)
	g.victory_dialog.hide()
	await photo("active",6.4)

func finish(mode:String):
	print("OK ",mode)
	preview.set_active(false)
	g.queue_free()
	await process_frame
	await process_frame
	quit()
