extends "res://tests/biomes_views_757.gd"

func run():
	var args:=OS.get_cmdline_user_args()
	var profile:=args[0]
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b761/"+profile+"/"))
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1440,900)
	g._isolated_campaign_preview=true
	root.add_child(g)
	g.set_process(false)
	g._p81_preview=preview
	g.add_child(preview)
	preview.show_legend=false
	var queue:=[]
	for d in range(int(args[1]),int(args[2])+1):
		for n in args.slice(3): queue.append([n,d])
	var last:=Time.get_ticks_msec()
	while not queue.is_empty():
		var stalled:=true
		for row in queue.duplicate():
			var n:String=row[0]
			var d:int=row[1]
			var crew_id:="CREW_0"+n
			checkpoints="res://tmp/b761/"+crew_id+"/"
			images="res://docs/orde_761/"+crew_id+"/"
			var tags:=["site"]
			if d==19:tags.append("orbit")
			if d==20:tags.append_array(["half","power","final"])
			var ready:=true
			for tag in tags:
				var path:=checkpoints+"%02d_%s.bin"%[d,tag]
				if not FileAccess.file_exists(path) or Time.get_unix_time_from_system()-FileAccess.get_modified_time(path)<2:
					ready=false
					break
			if not ready:continue
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(images))
			print("VIEW ",crew_id," ",d)
			await compare(d)
			assert(g.astronaut_id==crew_id)
			g.hide()
			preview.set_active(false)
			queue.erase(row)
			stalled=false
			last=Time.get_ticks_msec()
		if stalled:
			if Time.get_ticks_msec()-last>150000:break
			await create_timer(2.0).timeout
	print("PENDING ",queue)
	quit()
