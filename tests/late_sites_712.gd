extends SceneTree
const Harness = preload("res://scripts/organism_preview.gd")
var g:=Harness.PreviewGame.new()
var preview:=preload("res://scripts/campaign_3d_preview.gd").new()

func _initialize():
	run.call_deferred()

func path(src:int,dst:int)->Array:
	var queue:=[src]
	var paths:={src:[]}
	for room in queue:
		if room==dst:return paths[room]
		for t in g.world.corridors:
			if room!=t.a and room!=t.b:continue
			var other:int=t.a+t.b-room
			if paths.has(other):continue
			paths[other]=paths[room]+[t]
			queue.append(other)
	assert(false)
	return []

func assess(campaign:int,d:int)->Dictionary:
	var relic:int=g.world.martian_relics_v1[0].cave_id
	var route:=path(g.world.entry,relic)+path(relic,g.descent_access)
	var src:int=g.world.entry
	var visited:={src:true}
	var guards:Dictionary=g.world.predators_v1
	var fights:=0
	var chain:=0
	var worst:=0
	var blocked:=[]
	var rooms:=[src]
	for t in route:
		var dst:int=t.a+t.b-src
		if not visited.has(dst):
			if guards.has(dst):fights+=1
			chain=chain+1 if guards.has(dst) else 0
			worst=maxi(worst,chain)
			if not g._gallery_has_continuous_signal(t):
				var site:=g._free_beacon_position(src)
				if src!=g.world.entry and site.is_finite():g.deployed_beacons[src]=site
				if not g._gallery_has_continuous_signal(t):blocked.append(t.id)
		else:chain=0
		visited[dst]=true
		src=dst
		rooms.append(dst)
	var n:=g.deployed_beacons.size()
	g.deployed_beacons.clear()
	return {"seed":campaign,"d":d,"biome":g._biome_at_depth(d),"rooms":rooms,"guards":guards.keys(),"fights":fights,"chain":worst,"blocked":blocked,"beacons":n,"world":g.world.seed}

func run():
	var args:=OS.get_cmdline_user_args()
	Engine.max_fps=300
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
	var f:=FileAccess.open("res://docs/tram_712/"+args[0].validate_filename()+".jsonl",FileAccess.WRITE)
	for a in args.slice(1):
		var campaign:=int(a)
		assert(await g._new_world(campaign))
		await g._arrive_at_level_one()
		for d in [15,18,19]:
			await g._change_underground_level(d,-1)
			assert(g.current_level==d and g.seed_value==campaign and not g.dev_mode)
			var r:=assess(campaign,d)
			f.store_line(JSON.stringify(r))
			f.flush()
			print("SITE ",campaign," ",d," ",r.fights," ",r.chain," ",r.beacons," ",r.blocked)
	f.close()
	print("SITES OK")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
