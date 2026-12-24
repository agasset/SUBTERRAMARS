extends "res://tests/orde_717.gd"

var batch:="768" if "inherit768" in OS.get_cmdline_user_args() else "767"
var Folder:="res://docs/perfil_"+batch+"/"
const Store=preload("res://scripts/local_save_store.gd")
var rows:=[]
var ended:=false

func inspect(data:Dictionary):
	assert(g._valid_saved_game(data) and data.current_level==20 and data.expedition_completed)
	assert(data.inactive_levels.size()==19 and data.collected_martian_relics.size()==20 and data.placed_relics.size()==20)
	assert(data.level.world.core_energy_v1.lit.size()==20)
	var n:=0
	var attempts:=[]
	for r in data.expedition_history+[data.expedition_record]:
		assert(r.outcome in ["Mort","Completada"])
		if r.outcome=="Mort":n+=1
		attempts.append({"result":r.outcome,"seed":r.seed,"depth":r.depth,"reason":r.get("reason",""),"seconds":roundi(r.play_seconds)})
	assert(n==int(data.run_statistics.deaths))
	var row:={"crew":data.astronaut_id,"name":g.MissionIntro.crew_name(data.astronaut_id),"deaths":n,"seconds":roundi(data.run_statistics.play_seconds),"relics":data.placed_relics.size(),"pairs":10,"runs":attempts}
	rows.append(row)
	print("VERIFIED ",row)

func photo(path:String):
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	assert(img.save_jpg(Folder+path+".jpg",0.95)==OK)
	img.resize(800,roundi(800.0*img.get_height()/img.get_width()),Image.INTERPOLATE_LANCZOS)
	assert(img.save_jpg(Folder+path+"_petita.jpg",0.92)==OK)

func run():
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b"+batch+"/"))
	root.size=Vector2i(1280,800)
	root.add_child(g)
	g.set_process(false)
	g.hide()
	g._p81_preview=preload("res://scripts/campaign_3d_preview.gd").new()
	g.add_child(g._p81_preview)
	g._p81_enabled=false
	var data:Dictionary=Store.read_profile_file("user://partides/automatic.sav").game
	assert(Store.active_slot()==Store.AUTOMATIC_SLOT and g._valid_saved_game(data))
	var n:int=data.crew_archive.size()+int(data.expedition_completed)
	for id in g.MissionIntro.IDS:
		if id==data.astronaut_id:
			if data.expedition_completed:inspect(data)
		elif data.crew_archive.has(id):
			var item:Dictionary=g.CareerHall.unpack(data.crew_archive[id])
			assert(item.astronaut_id==id)
			inspect(item)
	assert(rows.size()==n)
	print("SLOT ",Store.active_slot()," ",n," ",data.astronaut_id)
	if "audit" in OS.get_cmdline_user_args():
		print("STOCK ",data.profile_storage)
		for depth in range(data.current_level,maxi(0,data.current_level-4),-1):
			var state:Dictionary=data.level if depth==data.current_level else data.inactive_levels[depth]
			var iron:=[]
			for id in state.get("material_sites",{}):
				if state.explored_caves.has(id) and not state.collected_materials.has(id) and state.mineral_types.get(id,"ferro")=="ferro":iron.append(id+1)
			print("VISIBLE IRON ",depth," ",iron)
		g.queue_free()
		await process_frame
		quit()
		return
	assert(g._resume_autosave() and g.astronaut_id==data.astronaut_id and n>0)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Folder))
	var button:=check_journal(n)
	for i in 5:await process_frame
	await photo("diari_%d"%n)
	if n==6:
		Engine.time_scale=4.0
		AudioServer.playback_speed_scale=4.0
		button.pressed.emit()
		assert(g._intro_playing)
		var clip
		for layer in g.get_children():
			if layer is CanvasLayer:
				for c in layer.get_children():
					if c.get_script()==g.MissionEnding:clip=c
		assert(is_instance_valid(clip) and clip.secret)
		clip.finished.connect(func():ended=clip.elapsed>=clip.SHOT*clip.sequence.size())
		while g._intro_playing:
			var idx:=floori(clip.elapsed/clip.SHOT)
			if idx not in observed:observed.append(idx)
			if not shots.has(idx) and clip.elapsed-idx*clip.SHOT>3:
				shots[idx]=true
				await photo("secret_%02d"%idx)
			await process_frame
		await process_frame
		assert(ended and observed==range(g.MissionEnding.SECRET.size()) and shots.size()==observed.size() and g._journal_dialog.visible)
		var result:=FileAccess.open(Folder+"verificacio.json",FileAccess.WRITE)
		result.store_string(JSON.stringify({"slot":Store.active_slot(),"campaigns":rows,"journal_entries":7,"secret_replay":observed,"finished":ended,"returned_to_diary":g._journal_dialog.visible}, "  "))
		result.close()
		print("REPLAY COMPLETE ",observed)
	g._journal_dialog.hide()
	g.queue_free()
	await process_frame
	await process_frame
	quit()
