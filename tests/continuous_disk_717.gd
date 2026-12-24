extends SceneTree
# Llegeix només perfils temporals. Compara el contingut binari amb el registre
# del mateix procés, abans de fer la restauració final en una instància nova.
const Store = preload("res://scripts/local_save_store.gd")
const FIELDS := {"hp":"health","pack":"backpack_integrity","tank":"oxygen_tank_integrity",
	"suit":"suit_integrity","helmet":"helmet_integrity","boots":"boots_integrity","tool":"mining_tool_integrity",
	"drone":"supply_drone_integrity","bio":"bio_scanner_integrity","o":"oxygen_seconds","oxygen":"oxygen_cartridges",
	"med":"medkits","battery":"flashlight_charge","spares":"flashlight_spares","iron":"materials_in_pack",
	"quartz":"quartz_in_pack","mag":"magnetite_in_pack","fatigue":"fatigue"}
func _initialize():
	for name in OS.get_cmdline_user_args():
		var seeds:={"elena":271828,"kenji":134027,"amara":503219,"gabriel":896431}
		assert(seeds.has(name))
		assert(name.is_valid_filename())
		var base:="res://tmp/b639/survival717_"+name+"/Godot/app_userdata/SUBTERRA- MARS/"
		var records:=[]
		for d in range(2,22):
			var final:=d==21
			var path:=base+("partides/automatic.sav" if final else "d%d.sav"%d)
			var save:=Store.read_profile_file(path)
			assert(not save.is_empty(),path)
			var g:Dictionary=save.game
			var report:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(base+("route.json" if final else "d%d.json"%d)))
			var row:Dictionary=report.history.back()
			assert(row.label==("Activat" if final else "Canvi"))
			assert(g.seed_value==seeds[name] and g.astronaut_id==row.crew and g.current_level==mini(d,20) and g.current_level==row.d)
			assert(g.inactive_levels.size()==g.current_level-1)
			for i in range(1,g.current_level):assert(g.inactive_levels.has(i))
			assert(g.collected_martian_relics.size()==d-1 and g.placed_relics.size()==(20 if final else 0))
			assert(g.expedition_completed==final)
			for key in FIELDS:assert(is_equal_approx(g[FIELDS[key]],row[key]),path+" "+key)
			assert(is_equal_approx(g.defence_state.energy,row.weapon) and g.defence_state.weapon_batteries==row.cells)
			assert(is_equal_approx(g.defence_state.shield,row.shield))
			records.append({"d":g.current_level,"event":row.label,"t":row.t,"relics":row.relics,"placed":g.placed_relics.size(),"faults":g.equipment_faults,"boots":g.equipped_boots,"gun":g.defence_state.weapon_tier})
		var out:=FileAccess.open("res://docs/orde_717/"+name+"_disc.json",FileAccess.WRITE)
		out.store_string(JSON.stringify(records))
		out.close()
		print("DISK OK ",name," ",records.size())
	quit()
