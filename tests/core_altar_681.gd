extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
const Preview = preload("res://scripts/campaign_3d_preview.gd")
var g:=Trial.new()
var preview:=Preview.new()
var OUT:String
func _initialize():
	run.call_deferred()

class Trial extends Harness.PreviewGame:
	var persist:=false
	var fail:=false
	func _save_active_profile()->bool:
		if fail:return false
		if not persist:return true
		_isolated_campaign_preview=false
		var ok:=_store_active_profile(false)
		_isolated_campaign_preview=true
		return ok
	func _play_ending(_id:String,_secret:bool)->void:
		assert(not _id.is_empty())
		print("ENDING ",_id)

func photo(name:String,z:float):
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
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b639/altar681/"))
	var trial:=g
	OUT="res://docs/nucli_681/%d/"%campaign
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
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
	if mode in ["resume","complete"]:
		assert(g._resume_autosave())
		assert(g.placed_relics.size()==(10 if mode=="resume" else 20))
		print("RESTORED ",g.placed_relics," ",g.expedition_completed)
	else:
		g.astronaut_id="CREW_01"
		assert(await g._new_world(campaign))
		await g._arrive_at_level_one()
		await g._change_underground_level(20,-1)
	assert(g.current_level==20)
	var id:int=g.world.objective
	g.current_cave_id=id
	g.selected_cave=id
	g.unit_position=g.world.caves[id].position
	g.revealed_mask.fill(1)
	g.world.drone_lit_rooms={}
	for cave in g.world.caves:
		g.explored_caves[cave.id]=true
		g.world.drone_lit_rooms[cave.id]=true
	g._p81_enabled=true
	await preview.prepare_stratum(g,id)
	preview.set_active(true)
	g.show()
	g.ui_root.hide()
	assert(g._can_complete_final_research())
	var room:Dictionary=g.world.caves[id]
	var r:=g.CoreAltar.radius(g,room)
	print("CORE ",id+1," radius ",r," lamps ",g._room_3d_installed_lamps(room)," center ",room.position)
	g.unit_position=room.position+Vector2(0.65,0.27)*r
	g._update_base_return_availability()
	if mode=="complete":
		assert(g.expedition_completed)
		await photo("final",6.4)
	elif mode=="resume":
		assert(not g.expedition_completed)
		trial.persist=true
		await photo("restaurat",6.4)
		for j in 10:g._complete_final_research()
		assert(g.placed_relics.size()==20 and not g.expedition_completed)
		g._handle_world_left_click(g._world_to_screen(room.position))
		assert(g.expedition_completed)
		assert(g.victory_dialog.visible)
		print("VICTORY ",g.placed_relics.size())
	else:
		g._place_core_relic(5)
		assert(g.placed_relics.is_empty())
		for j in 20:g.collected_martian_relics[j]=true
		trial.fail=true
		g._place_core_relic(2)
		assert(g.placed_relics.is_empty())
		trial.fail=false
		trial.persist=mode=="write"
		await photo("buit",6.4)
		for j in 20:
			var slot:=(j*7)%20
			var foot:Vector2=g._world_to_screen(room.position+g.CoreAltar.offset(slot,r))
			var click:=foot-Vector2.DOWN*r*g.zoom_level*0.055
			assert(g.CoreAltar.hit(g,room,click)==slot)
			g._handle_world_left_click(click)
			if not g.placed_relics.has(slot):print("MISS ",slot," ",g.status_label.text)
			assert(g.placed_relics.has(slot))
			assert(g.placed_relics.size()==j+1 and not g.expedition_completed)
			if j==0:
				g._place_core_relic(slot)
				assert(g.placed_relics.size()==1)
			if j in [0,9,18,19]:
				await photo("peces%02d"%(j+1),6.4)
				print("PROGRESS ",j+1," ",g.lower_level_button.text," ",preview.core_light.light_energy)
			if j==9 and mode=="write":break
		if mode=="view":
			g.unit_position=room.position
			await photo("general",2.8)
	print("OK ",mode)
	preview.set_active(false)
	g.queue_free()
	await process_frame
	await process_frame
	quit()
