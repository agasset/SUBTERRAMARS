extends SceneTree
# Combine only verified victories in an isolated test profile. Keep normal save,
# journal, roster switching and ending code paths.
class TestGame extends "res://scripts/main.gd":
	func _ready():
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		_build_ui()
		game_audio.set_enabled(false)
		game_audio.music_player.stop()
		game_audio.music_player.stream=null
		_layout_panels()

const NAMES:=["dan","elena","kenji","amara","gabriel","may"]
const OUT:="res://docs/orde_717/"
var g:=TestGame.new()
var log_rows:=[]
var observed:=[]
var shots:={}
var mode:=""
var last:=""

func _initialize():
	run.call_deferred()

func base(n:String)->String:
	var prefix:="715_" if n in ["dan","may"] else "717_"
	return "res://tmp/b639/survival"+prefix+n+"/Godot/app_userdata/SUBTERRA- MARS/"

func completed(n:String)->Dictionary:
	var data:Dictionary=g.LocalSaveStore.read_profile_file(base(n)+"partides/automatic.sav").game
	assert(g._valid_saved_game(data) and data.astronaut_id==g.MissionIntro.IDS[NAMES.find(n)])
	assert(data.expedition_completed and data.current_level==20 and data.inactive_levels.size()==19)
	assert(data.placed_relics.size()==20 and data.collected_martian_relics.size()==20)
	return data

func check_journal(count:int)->Button:
	assert(g._story_winners().size()==count)
	g._open_journal()
	assert(g._journal_dialog.visible)
	var tabs:TabContainer=g._journal_list.get_child(1)
	tabs.current_tab=2
	var cards:=tabs.get_child(2).get_child(0)
	assert(cards.get_child_count()==count+int(count==6))
	var row:=cards.get_child(0).get_child(0).get_child(0)
	assert(row.get_child(0).text.begins_with("Final secret")== (count==6))
	print("JOURNAL ",g.astronaut_id," ",count," wins / ",cards.get_child_count()," entries")
	return row.get_child(1)

func photo(path:String):
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_jpg(OUT+path+".jpg",0.95)==OK)

func watch(auto:bool):
	assert(g._intro_playing)
	observed=[]
	var start:=Time.get_ticks_msec()
	while g._intro_playing:
		assert(Time.get_ticks_msec()-start<240000)
		for layer in g.get_children():
			if not layer is CanvasLayer or layer.is_queued_for_deletion():continue
			for c in layer.get_children():
				if c.get_script()!=g.MissionEnding:continue
				assert(c.bound_id==g.astronaut_id)
				var idx:=floori(c.elapsed/c.SHOT)
				var part:String=("secret" if c.secret else "personal")
				var k:=part+str(idx)
				if not observed.has(k):observed.append(k)
				if c.secret and c.elapsed-idx*c.SHOT>2.0:
					var tag:String="orde_"+("auto" if auto else g.astronaut_id)+"_%02d"%idx
					if not shots.has(tag) and (auto or idx in [3,11,14]):
						shots[tag]=true
						await photo(tag)
		await process_frame
	var expected:=[]
	if auto:
		for i in g.MissionEnding.MAIN.size():expected.append("personal"+str(i))
	for i in g.MissionEnding.SECRET.size():expected.append("secret"+str(i))
	assert(observed==expected,str(observed))
	log_rows.append({"id":g.astronaut_id,"auto":auto,"sequence":observed})
	print("FULL ENDING ",g.astronaut_id," auto=",auto," shots=",observed.size())
	await process_frame

func run():
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b639/survival717_orde/"))
	mode=OS.get_cmdline_user_args()[0]
	root.size=Vector2i(1280,800)
	Engine.max_fps=60
	root.add_child(g)
	g.set_process(false)
	g.hide()
	g._p81_preview=preload("res://scripts/campaign_3d_preview.gd").new()
	g.add_child(g._p81_preview)
	g._p81_enabled=false
	Engine.time_scale=8.0
	AudioServer.playback_speed_scale=8.0
	if mode=="pair":
		var first:=completed("dan")
		first.crew_archive={"CREW_06":g.CareerHall.archive(g,completed("may"))}
		g._restore_saved_game(first)
		assert(g._save_active_profile())
		check_journal(2)
		g._journal_dialog.hide()
		await g._switch_astronaut("CREW_06")
		assert(g.astronaut_id=="CREW_06")
		check_journal(2)
		g._journal_dialog.hide()
	elif mode=="auto":
		last=OS.get_cmdline_user_args()[1]
		var f:=FileAccess.open(base(last)+"altar717.bin",FileAccess.READ)
		var data:Dictionary=f.get_var(false)
		f.close()
		assert(not data.expedition_completed and data.placed_relics.size()==20 and data.crew_archive.is_empty())
		for n in NAMES:
			if n==last:continue
			var won:=completed(n)
			data.crew_archive[won.astronaut_id]=g.CareerHall.archive(g,won)
		assert(g._valid_saved_game(data))
		g._restore_saved_game(data)
		g.selected_cave=g.current_cave_id
		assert(g._can_complete_final_research())
		assert(g._save_active_profile())
		check_journal(5)
		await photo("cinc")
		g._journal_dialog.hide()
		g._complete_final_research()
		await watch(true)
		assert(g.expedition_completed and g.victory_dialog.visible)
		g.victory_dialog.hide()
		check_journal(6)
		await photo("sis")
		g._journal_dialog.hide()
	elif mode=="replay":
		assert(g._resume_autosave())
		for id in g.MissionIntro.IDS:
			if id!=g.astronaut_id:await g._switch_astronaut(id)
			assert(id==g.astronaut_id and g.expedition_completed and g.placed_relics.size()==20)
			assert(g.current_level==20 and g.inactive_levels.size()==19)
			var button:=check_journal(6)
			await process_frame
			button.pressed.emit()
			await watch(false)
			assert(g._journal_dialog.visible)
			g._journal_dialog.hide()
		assert(g._resume_autosave() and g._story_winners().size()==6)
	else:assert(false)
	var result:=FileAccess.open(OUT+mode+".json",FileAccess.WRITE)
	result.store_string(JSON.stringify(log_rows))
	result.close()
	print("SECRET OK ",mode)
	g.queue_free()
	await process_frame
	await process_frame
	quit()
