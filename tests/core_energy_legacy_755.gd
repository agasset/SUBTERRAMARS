extends "res://tests/orde_717.gd"

class Trial extends TestGame:
	var clips:=[]
	var fail:=false
	func _play_ending(id:String,secret:bool)->void:
		clips.append([id,secret])
	func _save_active_profile()->bool:
		return not fail

func run():
	assert(OS.get_user_data_dir().replace("\\","/").contains("/tmp/b755/"))
	var trial:=Trial.new()
	# El joc crea controls auxiliars que s'adopten durant _ready.
	root.add_child(g)
	g.queue_free()
	await process_frame
	g=trial
	root.add_child(g)
	g.set_process(false)
	g._p81_preview=preload("res://scripts/campaign_3d_preview.gd").new()
	g.add_child(g._p81_preview)
	g._p81_enabled=false
	var e:=g._core_energy
	for n in NAMES:
		var old:=completed(n)
		g._restore_saved_game(old)
		g.selected_cave=g.current_cave_id
		assert(e.available(g) and not e._can_replay(g) and not g.world.has(e.KEY))
		var panel:Vector2=g._threshold.panel(g).get_center()
		assert(e.click(g,panel))
		var s:Dictionary=g.world[e.KEY]
		assert(s.cards==e._new_state(g.world.seed).cards)
		for v in range(1,11):
			var a:int=s.cards.find(v)
			var b:int=s.cards.rfind(v)
			assert(a!=b and e.click(g,e._point(g,a)))
			if v==1:
				trial.fail=true
				assert(e.click(g,e._point(g,b)) and e.count_pairs(g)==0)
				trial.fail=false
			assert(e.click(g,e._point(g,b)) and e.count_pairs(g)==v)
		assert(not e._can_replay(g))
		print("LEGACY ",n," ",e.count_pairs(g))
	var before:Dictionary=FileAccess.open(base("kenji")+"altar717.bin",FileAccess.READ).get_var(false)
	g._restore_saved_game(before)
	g.selected_cave=g.current_cave_id
	g.placed_relics.erase(19)
	assert(not e.available(g))
	g._complete_final_research()
	assert(e.available(g))
	g._complete_final_research()
	assert(g.expedition_completed and not g.world.has(e.KEY))
	assert(trial.clips==[[g.astronaut_id,false]])
	print("SKIP OK")
	quit()
