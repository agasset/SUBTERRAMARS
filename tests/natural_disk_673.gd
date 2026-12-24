extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")

func _initialize():
	run.call_deferred()

func run():
	var args:=OS.get_cmdline_user_args()
	var campaign:=int(args[1]) if args.size()>1 else 134027
	var folder:="natural673" if args.size()==1 else "natural674_%d"%campaign
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b639/"+folder+"/"))
	var g := Harness.PreviewGame.new()
	g._isolated_campaign_preview = true
	root.add_child(g)
	g.set_process(false)
	g.game_audio.set_enabled(false)
	g._p81_enabled = false
	g.hide()
	var mode:=OS.get_cmdline_user_args()[0]
	if mode=="write":
		assert(await g._new_world(campaign))
		await g._descend_to_level_one()
		g.active_profile_name="Campanya de control"
		g.active_profile_id=g.LocalSaveStore.profile_id(g.active_profile_name)
		var target:="estrats_672" if args.size()==1 else "llavors_674/%d"%campaign
		var log:=FileAccess.open("res://docs/"+target+"/continu.tsv",FileAccess.WRITE)
		for depth in range(1,21):
			if depth>1: await g._change_underground_level(depth,-1)
			assert(g.current_level==depth)
			log.store_line("%d\t%d\t%d\t%d\t%d\t%s"%[depth,g.world.seed,g._biome_at_depth(depth),g.world.caves.size(),g.world.corridors.size(),str([g.flora_sites,g.material_sites,g.fauna_sites,g.descent_access,g.world.get("descent_position")])])
			log.flush()
			print("LEVEL ",depth)
			if depth in [19,20]:
				g._isolated_campaign_preview=false
				assert(g._store_active_profile(false))
				g._isolated_campaign_preview=true
				var out:=FileAccess.open("user://control%d.dat"%depth,FileAccess.WRITE)
				out.store_var(state(g))
				out.close()
				print("SAVED ",depth," ",g.active_profile_id)
	else:
		var expected:=19 if mode=="backup" else 20
		assert(g._resume_autosave())
		assert(g.current_level==expected)
		var check:Dictionary=FileAccess.open("user://control%d.dat"%expected,FileAccess.READ).get_var()
		var actual:=state(g)
		for key in check:
			if check[key]!=actual[key]:print("MISMATCH ",key," ",str(check[key]).left(160)," ",str(actual[key]).left(160))
		assert(check==actual)
		print("RESTORED ",expected," ",g.active_profile_id)
		for depth in [7,1,expected]:
			await g._change_underground_level(depth,-1)
			assert(g.current_level==depth and g.world.seed==check[depth][0])
			print("RETURN ",depth)
	g.game_audio.music_player.stop()
	g.game_audio.music_player.stream=null
	g.queue_free()
	await process_frame
	await process_frame
	print("DISK_OK ",mode)
	quit()

func state(g)->Dictionary:
	var data:={}
	for key in ["current_level","seed_value","campaign_biome_order","unit_position","current_cave_id","oxygen_seconds","flashlight_charge","equipped_modifiers","materials_in_pack","quartz_in_pack","magnetite_in_pack","deepest_reached","profile_storage","discovered_biomes"]:
		data[key]=g.get(key)
	for d in range(1,g.current_level+1):
		var level:Dictionary=g._level_snapshot() if d==g.current_level else g.inactive_levels[d]
		data[d]=[level.world.seed,level.world.caves.size(),level.world.corridors.size(),hash(level.revealed_mask),level.explored_caves,level.material_sites,level.flora_sites,level.fauna_sites]
	return data
