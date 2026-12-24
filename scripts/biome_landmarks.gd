extends RefCounted
static var atlas: Texture2D
const NAMES := ["Arc de corall fèrric","Geoda en ventall","Cascada de gel","Bolet de les espores","Fumarola basàltica","Membrana bioluminescent","Anells erosionats","Prisma magnètic"]

static func ensure(game) -> void:
	if game.world.has("unique_landmark_v1"): return
	var candidates: Array = []
	for item in game.world.get("ambience_v1",[]):
		if item.kind!=1 or item.cave_id in [game.world.entry,game.descent_access]: continue
		var cave: Dictionary = game.world.caves[int(item.cave_id)]
		candidates.append({"item":item,"size_class":int(cave.get("size_class",1))})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.size_class) > int(b.size_class))
	for candidate in candidates:
		var item: Dictionary = candidate.item
		item.landmark=true
		game.world["unique_landmark_v1"]=item.duplicate(true)
		return
	for rock in game.world.get("solid_room_rocks_v1",[]):
		if rock.cave_id in [game.world.entry,game.descent_access] or rock.get("visual_radius",0)<10: continue
		rock.landmark=true
		game.world["unique_landmark_v1"]={"position":rock.position,"cave_id":rock.cave_id,"landmark":true}
		return
	game.world["unique_landmark_v1"]={}

static func draw(game,item: Dictionary) -> void:
	var unified_profile: int = game._biome_at_depth(game.current_level)
	var choices: Array[String] = preload("res://scripts/room_prop_art.gd").choices("landmark")
	var fallback_source: String = choices[posmod(hash([game.world.seed,game.current_level,item.get("cave_id",-1),item.position]),choices.size())]
	var collection := "solid_room_rocks_v1" if game.world.get("solid_room_rocks_v1",[]).has(item) else "ambience_v1"
	var unified_source: String = game._unique_room_prop_path(item,collection,fallback_source)
	var art := preload("res://scripts/biome_art.gd").object_for_source(unified_profile,unified_source)
	if art != null:
		var dimensions := art.get_size()
		var width: float = game._landmark_screen_width(item,38.0)
		if unified_profile in [4,7,10,13,16,19,20] and game._uses_room_art_variants():
			game._draw_object_sand(item.position,width)
			game._draw_oxidized_rock_visible(art,item.position,width,0.90,"","special")
			game._draw_object_sand(item.position,width,true)
			return
		var extent: Vector2 = Vector2(width,width*dimensions.y/maxf(1.0,dimensions.x))*float(game.zoom_level)
		game.draw_texture_rect(art,Rect2((game._world_to_screen(item.position)-extent*Vector2(0.5,0.90)).round(),extent),false)
		return
	if atlas==null: atlas=load("res://assets/sprites/singularitats_biomes.png")
	var profile := [1,4,7,10,13,16,19,20].find(game._biome_at_depth(game.current_level))
	var cell := Vector2(atlas.get_size())/Vector2(4,2)
	var source := Rect2(Vector2(profile%4,floori(float(profile)/4))*cell,cell)
	var size: Vector2 = Vector2(38,38*cell.y/cell.x)*game.zoom_level
	game.draw_texture_rect_region(atlas,Rect2((game._world_to_screen(item.position)-size*Vector2(0.5,0.90)).round(),size),source)
