extends "res://tests/balance_698.gd"

var minimum:=100.0
var damage_taken:=0.0
var hits:=0
var peak:=0.0

func advance():
	var before:=g.health
	var meds:=g.medkits
	await super.advance()
	var after:=g.health
	if g.medkits<meds:after-=35
	minimum=minf(minimum,after)
	if before>after+0.001:
		damage_taken+=before-after
		hits+=1
		peak=maxf(peak,before-after)

func store_state():
	pass

func trial()->bool:
	await prepare()
	if not await explore(g.current_cave_id):return stop("Boira")
	if g._can_use_workshop():
		if not await farm():return false
	phase="travel"
	var item:Dictionary=g.world.martian_relics_v1[0]
	if not g.collected_martian_relics.has(item.id):
		if not await go(item.cave_id):return false
		for i in 17:
			if g.unit_position.distance_to(item.position)<=33 and g._cave_at_position(g.unit_position)==item.cave_id:break
			var pt:Vector2=item.position+Vector2.RIGHT.rotated(TAU*i/16)*(0 if i==0 else 24)
			if g._cave_at_position(pt)!=item.cave_id:continue
			g._handle_move_order(g._world_to_screen(pt),{"explore_room":item.cave_id,"position":pt})
			await settle()
		await snap("Relíquia")
		g._handle_world_left_click(g._world_to_screen(item.position)-Vector2.DOWN*10)
		if not g.collected_martian_relics.has(item.id):return stop("Relíquia")
		await snap("Recuperada")
		store_state()

	if not await go(g.descent_access):return false
	g._approach_level_access(false)
	await settle()
	if not g._can_use_selected_level_access():return stop("Accés")
	if not g._biome_exit_is_ready() or g._ladder_uses_left()<=0:return stop("Equip")
	await snap("Descens")
	return true

func run():
	var args:=OS.get_cmdline_user_args()
	var tag:=args[0].validate_filename()
	visual=true
	Engine.max_fps=240
	OUT="res://docs/tram_712/"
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

	var profile:=("p" if SEED==134027 else "q")+args[2]
	for d in [15,18,19]:
		var path:="res://tmp/b639/survival698_%s/Godot/app_userdata/SUBTERRA- MARS/d%d"%[profile,d]
		var data:=g.LocalSaveStore.read_profile_file(path+".sav")
		g._restore_saved_game(data.game)
		g.hide()
		assert(g.current_level==d and g.seed_value==SEED and g.astronaut_id==crew and not g.dev_mode)
		seed(int(JSON.parse_string(FileAccess.get_file_as_string(path+".json")).rng))
		stage=tag+profile+str(d)
		history=[]
		phase="farm"
		reason=""
		seen={}
		dodge_at=-20
		steps=0
		falls=0
		shots=0
		trips=0
		in_fall=false
		minimum=g.health
		damage_taken=0
		peak=0
		hits=0
		file=FileAccess.open(OUT+stage+".jsonl",FileAccess.WRITE)
		var start:=stats()
		var ok:=await trial()
		if not ok:await snap("Aturada")
		file.close()
		var report:={"stage":stage,"start":start,"end":stats(),"ok":ok,"reason":reason,"min":minimum,"damage":damage_taken,"peak":peak,"hits":hits,"history":history}
		var f:=FileAccess.open(OUT+stage+".json",FileAccess.WRITE)
		f.store_string(JSON.stringify(report))
		f.close()
		print("TRIAL ",stage," ",ok," ",reason," min ",minimum," hp ",g.health," damage ",damage_taken)
		preview.set_active(false)
		g._p81_enabled=false
		if g.death_dialog.visible:g.death_dialog.hide()
		await process_frame
	g.queue_free()
	await process_frame
	await process_frame
	quit()
