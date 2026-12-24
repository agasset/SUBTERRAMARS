extends SceneTree

const Store = preload("res://scripts/local_save_store.gd")
const Rules = preload("res://scripts/campaign_rules.gd")

func _initialize():
	var base := "res://tmp/b639/story684/Godot/app_userdata/SUBTERRA- MARS/partides/automatic."
	var completed := Store.read_profile_file(base+"sav")
	var before := Store.read_profile_file(base+"bak")
	assert(not completed.is_empty() and not before.is_empty())
	var game:Dictionary=completed.game
	assert(game.expedition_completed and not before.game.expedition_completed)
	assert(game.expedition_record.outcome=="Completada" and game.expedition_record.depth==20)
	assert(game.run_statistics.finish_date==game.expedition_record.ended)
	assert(not before.game.achievements_unlocked.has("SM_MARS_CORE"))
	assert(game.achievements_unlocked.has("SM_MARS_CORE"))
	for field in ["placed_relics","known_martian_relics","collected_martian_relics"]:
		assert(game[field].size()==20 and game[field]==before.game[field])
		for i in 20:assert(game[field].get(i,false))
	var rooms:=[]
	for d in range(1,21):
		var state:Dictionary=game.level if d==20 else game.inactive_levels[d]
		var relics:Array=state.world.martian_relics_v1
		assert(relics.size()==1 and relics[0].id==d-1)
		var room:int=relics[0].cave_id
		assert(state.explored_caves.has(room))
		rooms.append(room+1)
		print("SAVED ",d," ",Rules.biome_at_depth(d,game.campaign_biome_order)," ",room+1)
	assert(game.level.explored_caves.has(game.level.world.objective))
	print("DISK OK ",rooms)
	quit()
