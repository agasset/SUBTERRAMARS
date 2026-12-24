extends "res://tests/expedition_674.gd"
# Visual inspection only. No campaign progression or victory is saved.
func run():
	var campaign:=271828
	OUT="res://docs/expedicio_680/nucli/"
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
	for total in [0,19,20]:
		for i in total:g.collected_martian_relics[i]=true
		g._update_base_return_availability()
		if total<20:
			g._complete_final_research()
			assert(not g.expedition_completed)
		print("CORE ",id+1," relics ",total," ",g.lower_level_button.text," ",g.world.martian_relics_v1)
		await snap(str(total))
	preview.set_active(false)
	g.queue_free()
	await process_frame
	await process_frame
	quit()
