extends RefCounted

const FAMILIES := {1:"depredador_oxidat",4:"depredador_cristalli",7:"depredador_glacial",10:"depredador_jardi",13:"depredador_termic",16:"depredador_abissal",19:"depredador_llindar",20:"depredador_nucli"}
const ROWS := {1:0,4:1,7:2,10:3,13:0,16:3,19:1,20:3}
const OxideOrganisms := preload("res://scripts/oxide_organism_sprites.gd")
var atlas: Texture2D
var nav_signature := 0
var grids: Dictionary = {}
var paths: Dictionary = {}
var path_clocks: Dictionary = {}
var safe_edges: Dictionary = {}
var beam_left := 0.0
var beam_delay_left := 0.0
var beam_from := Vector2.ZERO
var beam_to := Vector2.ZERO
var shot_left := 0.0
var shot_room := -1
var shot_to := Vector2.ZERO
const SHOT_ANIMATION_SECONDS := 0.42
var hit_left := 0.0
var attack_left := 0.0
var attack_room := -1
var attack_from := Vector2.ZERO
var attack_to := Vector2.ZERO
var hit_shield := 0.0
var hit_health := 0.0
var combat_warning_left := 0.0
var combat_alarm_left := 0.0
var radar_ping_left: float = 0.0
const RADAR_RANGE: float = 155.0
const ARMOR_START: int = 2
const VULNERABILITY_SECONDS: float = 3.2
const COMBAT_VERSION: int = 2
var warned_room := ""
var weapon_offer: Label
var shield_offer: Label
var weapon_upgrade: Button
var shield_upgrade: Button
var shield_repair_button: Button
var weapon_repair_button: Button
var weapon_battery_button: Button
var weapon_reload_button: Button
const WEAPON_BATTERY_IRON_COST: int = 1
const WEAPON_MAX_SPARE_BATTERIES: int = 5
const WEAPON_START_SPARE_BATTERIES: int = 2
const MAX_DEFENCE_TIER: int = 19
const DEATH_ANIMATION_SECONDS := 0.55

func reset() -> void:
	warned_room=""
	nav_signature=0
	grids.clear(); paths.clear(); path_clocks.clear(); safe_edges.clear()
	beam_left=0.0
	beam_delay_left=0.0
	shot_left=0.0
	shot_room=-1
	hit_left=0.0
	attack_left=0.0
	attack_room=-1
	combat_warning_left=0.0
	combat_alarm_left=0.0
	radar_ping_left=0.0

static func defaults() -> Dictionary:
	return {"weapon_tier":0,"shield_tier":0,"energy":100.0,"weapon_batteries":WEAPON_START_SPARE_BATTERIES,"weapon_integrity":100.0,"shield":40.0,"enabled":true,"cooldown":0.0,"recharge_delay":0.0}

static func weapon_capacity(tier: int) -> float:
	return 100.0 + 20.0 * float(clampi(tier, 0, MAX_DEFENCE_TIER))

static func restored(saved: Dictionary) -> Dictionary:
	var result := defaults()
	result.merge(saved,true)
	result.weapon_tier=clampi(int(result.weapon_tier),0,MAX_DEFENCE_TIER)
	result.shield_tier=clampi(int(result.shield_tier),0,MAX_DEFENCE_TIER)
	result.energy=clampf(float(result.energy),0,weapon_capacity(result.weapon_tier))
	# Migració de la fase 10/11: reconvertim les antigues reserves de polsos
	# en bateries completes, sense perdre les que ja estiguessin comprades.
	if saved.has("weapon_pulses"):
		result.weapon_batteries = ceili(float(maxi(0, int(saved["weapon_pulses"]))) / 8.0)
	result.weapon_batteries = clampi(int(result.get("weapon_batteries", WEAPON_START_SPARE_BATTERIES)), 0, WEAPON_MAX_SPARE_BATTERIES)
	result.erase("weapon_pulses")
	result.weapon_integrity=clampf(float(result.weapon_integrity),0.0,100.0)
	result.shield=clampf(float(result.shield),0,40+20*result.shield_tier)
	return result

static func stats(depth: int) -> Dictionary:
	# Combat de supervivència: necessita diversos polsos i gestionar finestres de vulnerabilitat.
	return {"hp":118.0 + 14.0 * depth, "damage":6.5 + 1.45 * depth,
		"speed":22.0 + 1.8 * depth, "cooldown":maxf(0.85, 1.65 - 0.025 * depth),
		"windup":maxf(0.55, 0.85 - 0.012 * depth), "awareness":80.0 + depth * 2.0}

func _ensure_combat_profile(game, enemy: Dictionary) -> void:
	# Les partides antigues mantenen els enemics morts i mig ferits.
	if int(enemy.get("combat_version", 0)) >= COMBAT_VERSION:
		return
	var old_max: float = 26.0 + 4.0 * float(game.current_level)
	var new_max: float = float(stats(game.current_level).hp)
	var current_hp: float = float(enemy.get("hp", old_max))
	if current_hp > 0.0:
		enemy["hp"] = new_max * clampf(current_hp / old_max, 0.05, 1.0)
	enemy["max_hp"] = new_max
	enemy["armor"] = ARMOR_START if current_hp > 0.0 else 0
	enemy["vulnerable_left"] = 0.0
	enemy["combat_version"] = COMBAT_VERSION

func ensure(game) -> void:
	if game.world.has("predator_patrol_layout_v1"): return
	var existing_layout: bool = game.world.has("predators_v1")
	var predators: Dictionary = game.world.get("predators_v1", {})
	var candidates: Array[Dictionary] = []
	var biome: int = game._biome_at_depth(game.current_level)
	for room in game.fauna_sites:
		if predators.has(room) or room in [game.world.entry,game.descent_access,game.current_cave_id] or game.seen_fauna.has(room) or game.analyzed_fauna.has(room): continue
		var route: PackedVector2Array = game._fauna_safe_patrol(room)
		if route.size()<2 or route[0].distance_to(route[-1])<30: continue
		var point := route[0]
		if not game._fauna_ground_is_clear(point,room): continue
		var entry := {"position":point,"home":point,"cave_id":room,"hp":stats(game.current_level).hp,"facing":Vector2(1,1),"cooldown":1.0,"windup":0.0,"stun":0.0,"alert":false,"biome":biome,
			"armor":ARMOR_START,"vulnerable_left":0.0,"max_hp":stats(game.current_level).hp,"combat_version":COMBAT_VERSION}
		if biome in [1, 4]:
			var species_pool: Array = OxideOrganisms.PREDATORS if biome == 1 else OxideOrganisms.CRYSTAL_PREDATORS
			var species_seed: String = "oxide_predator_species" if biome == 1 else "crystal_predator_species"
			entry["species"] = species_pool[posmod(hash([game.world.seed, room, species_seed]), species_pool.size())]
		else:
			entry["species"] = FAMILIES[biome]
		candidates.append(entry)
		if existing_layout or posmod(hash([game.world.seed,room,"predators_v1"]),2 if game.current_level>=13 else 4)!=0: continue
		predators[room]=entry
	for candidate in candidates:
		if predators.size() >= 2: break
		predators[candidate.cave_id] = candidate
	for room in predators:
		game.fauna_species_by_room[room] = predators[room].get("species", FAMILIES[biome])
	game.world["predators_v1"]=predators
	game.world["predator_patrol_layout_v1"] = true
	game.fauna_safe_paths.clear()

func predator(game, room: int) -> Dictionary:
	return game.world.get("predators_v1",{}).get(room,{})

func _grid(game, room: int) -> AStarGrid2D:
	if grids.has(room): return grids[room]
	var cave: Dictionary = game.world.caves[room]
	var bounds := Rect2(cave.position+cave.contour[0],Vector2.ZERO)
	for point in cave.contour: bounds=bounds.expand(cave.position+point)
	var low := Vector2i((bounds.position/float(game.world.cell_size)).floor()).max(Vector2i.ZERO)
	var high := Vector2i((bounds.end/float(game.world.cell_size)).ceil()).min(Vector2i(game.world.grid_size)-Vector2i.ONE)
	var grid := AStarGrid2D.new()
	grid.region=Rect2i(low,high-low+Vector2i.ONE)
	grid.cell_size=Vector2.ONE*float(game.world.cell_size)
	grid.offset=grid.cell_size*0.5
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	for y in range(low.y,high.y+1):
		for x in range(low.x,high.x+1):
			var cell := Vector2i(x,y)
			grid.set_point_solid(cell,not game._fauna_ground_is_clear(grid.get_point_position(cell),room))
	grids[room]=grid
	return grid

func _nearest(grid: AStarGrid2D, point: Vector2) -> Vector2i:
	var cell := Vector2i((point/grid.cell_size).floor())
	var best := Vector2i(-1,-1)
	var distance := INF
	for y in range(-2,3):
		for x in range(-2,3):
			var candidate := cell+Vector2i(x,y)
			if not grid.region.has_point(candidate) or grid.is_point_solid(candidate): continue
			var score := point.distance_squared_to(grid.get_point_position(candidate))
			if score<distance: best=candidate; distance=score
	return best

func _route(game, grid: AStarGrid2D, from: Vector2i, to: Vector2i, room: int) -> PackedVector2Array:
	var queue: Array[Vector2i] = [from]
	var parents := {from:from}
	var cursor := 0
	var best := from
	while cursor<queue.size() and cursor<4096:
		var cell := queue[cursor]
		cursor+=1
		if cell.distance_squared_to(to)<best.distance_squared_to(to): best=cell
		if cell==to: break
		for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var next: Vector2i = cell+direction
			if not grid.region.has_point(next) or grid.is_point_solid(next) or parents.has(next): continue
			var key := hash([room,cell,next])
			if not safe_edges.has(key):
				var clear := true
				for ratio in [0.25,0.5,0.75]:
					if not game._fauna_ground_is_clear(grid.get_point_position(cell).lerp(grid.get_point_position(next),ratio),room): clear=false
				safe_edges[key]=clear
				safe_edges[hash([room,next,cell])]=clear
			if not safe_edges[key]: continue
			parents[next]=cell
			queue.append(next)
	var result := PackedVector2Array()
	var cell := best
	while true:
		result.append(grid.get_point_position(cell))
		if parents[cell]==cell: break
		cell=parents[cell]
	result.reverse()
	return result

func _move(game, enemy: Dictionary, delta: float, speed: float) -> void:
	var room: int = enemy.cave_id
	path_clocks[room]=float(path_clocks.get(room,0.0))-delta
	if float(path_clocks[room])<=0:
		path_clocks[room]=0.8
		var grid := _grid(game,room)
		var from := _nearest(grid,enemy.position)
		var to := _nearest(grid,game.unit_position)
		paths[room]=_route(game,grid,from,to,room) if from.x>=0 and to.x>=0 else PackedVector2Array()
	var path: PackedVector2Array = paths.get(room,PackedVector2Array())
	while not path.is_empty() and enemy.position.distance_to(path[0])<1.0: path.remove_at(0)
	paths[room]=path
	if path.is_empty(): return
	var next: Vector2 = Vector2(enemy.position).move_toward(path[0],speed*delta)
	if next.distance_to(game.unit_position)<22: return
	for ratio in [0.25,0.5,0.75,1.0]:
		if not game._fauna_ground_is_clear(Vector2(enemy.position).lerp(next,ratio),room): return
	enemy.facing=Vector2(enemy.position).direction_to(next)
	enemy.striding = not Vector2(enemy.position).is_equal_approx(next)
	enemy.position=next

func tick(game, delta: float) -> void:
	game.defence_state.enabled=true
	if game.inventory_window.visible:
		refresh_ui(game)
		return
	delta=minf(delta,0.1)
	var predators: Dictionary = game.world.get("predators_v1", {})
	for room_id in predators.keys():
		var enemy_state: Dictionary = predators[room_id]
		var death_left: float = float(enemy_state.get("death_anim", 0.0))
		if death_left > 0.0:
			enemy_state.death_anim = maxf(0.0, death_left - delta)
	if beam_delay_left > 0.0:
		beam_delay_left=maxf(0.0,beam_delay_left-delta)
		if beam_delay_left <= 0.0:
			beam_left=0.15
	else:
		beam_left=maxf(0.0,beam_left-delta)
	shot_left=maxf(0,shot_left-delta)
	if shot_left <= 0.0:
		shot_room = -1
	hit_left=maxf(0,hit_left-delta)
	attack_left=maxf(0,attack_left-delta)
	combat_warning_left=maxf(0,combat_warning_left-delta)
	combat_alarm_left=maxf(0,combat_alarm_left-delta)
	radar_ping_left = maxf(0.0, radar_ping_left - delta)
	var state: Dictionary = game.defence_state
	state.cooldown=maxf(0,float(state.cooldown)-delta)
	state.recharge_delay=maxf(0,float(state.recharge_delay)-delta)
	if game.surface_mode:
		# La càrrega del projector no es regenera: cal gastar polsos de la reserva.
		# El taller repara l'escut; arribar a superfície no el restaura.
		refresh_ui(game)
		return
	var room: int = game._cave_at_position(game.unit_position)
	for patrol_room in predators:
		var patrol_enemy: Dictionary = predators[patrol_room]
		patrol_enemy.striding = false
		if patrol_room != room and int(patrol_enemy.biome) in [1, 4]:
			patrol_enemy.alert = false
			patrol_enemy.windup = 0.0
		if float(patrol_enemy.hp) <= 0.0 or (patrol_room == room and bool(patrol_enemy.alert)):
			continue
		var patrol_route: PackedVector2Array = game._fauna_safe_patrol(patrol_room)
		if patrol_route.size() < 2:
			continue
		var waypoint := clampi(int(patrol_enemy.get("patrol_waypoint", 1)), 0, patrol_route.size() - 1)
		var direction := int(patrol_enemy.get("patrol_direction", 1))
		if int(patrol_enemy.biome) in [1, 4]:
			var pause_left := maxf(0.0, float(patrol_enemy.get("patrol_pause", 0.0)) - delta)
			patrol_enemy.patrol_pause = pause_left
			if pause_left > 0.0:
				continue
		var point := Vector2(patrol_enemy.position).move_toward(patrol_route[waypoint], 12.0 * delta)
		if game._fauna_ground_is_clear(point, patrol_room):
			var facing := Vector2(patrol_enemy.position).direction_to(point)
			if not facing.is_zero_approx():
				patrol_enemy.facing = facing
				patrol_enemy.striding = true
			patrol_enemy.position = point
			if point.is_equal_approx(patrol_route[waypoint]):
				if waypoint == 0: direction = 1
				elif waypoint == patrol_route.size() - 1: direction = -1
				if int(patrol_enemy.biome) in [1, 4] and (waypoint == 0 or waypoint == patrol_route.size() - 1 or posmod(hash([game.world.seed, patrol_room, waypoint, direction]), 7) == 0):
					patrol_enemy.patrol_pause = 0.7 + float(posmod(hash([patrol_room, waypoint, direction]), 15)) * 0.1
				patrol_enemy.patrol_waypoint = waypoint + direction
				patrol_enemy.patrol_direction = direction
	var enemy := predator(game,room)
	if not enemy.is_empty():
		_ensure_combat_profile(game, enemy)
	var room_key := str([game.world.seed,game.current_level,room])
	if room_key!=warned_room:
		warned_room=room_key
		if not enemy.is_empty() and float(enemy.hp)>0:
			game._action_notice("FAUNA HOSTIL A LA SALA · Consulta el radar. Clica el depredador per disparar · Escut automàtic")
			game.game_audio.play("alarm")
	var threat := false
	if not enemy.is_empty() and float(enemy.hp)>0 and not game.inventory_window.visible:
		var signature := hash([game.world.seed,game.current_level,game.world.walkable_mask])
		if signature!=nav_signature:
			nav_signature=signature; grids.clear(); paths.clear(); path_clocks.clear(); safe_edges.clear()
		var config := stats(game.current_level)
		var distance: float = game.unit_position.distance_to(enemy.position)
		if distance <= RADAR_RANGE and radar_ping_left <= 0.0:
			game.game_audio.play("radar_ping")
			radar_ping_left = 0.36 if distance < 35.0 else (0.66 if distance < 70.0 else (1.10 if distance < 110.0 else 1.75))
		var vulnerable: float = float(enemy.get("vulnerable_left", 0.0))
		if vulnerable > 0.0:
			enemy["vulnerable_left"] = maxf(0.0, vulnerable - delta)
			if float(enemy.vulnerable_left) <= 0.0 and float(enemy.hp) > 0.0:
				enemy["armor"] = 1 # Recupera només una capa de cuirassa.
		threat = int(enemy.biome) in [1, 4] or distance < float(config.awareness)
		if threat and not enemy.alert:
			game.status_label.text="DEPREDADOR A PROP · CLICA EL DEPREDADOR PER DISPARAR · ESCUT AUTOMÀTIC"
			game.game_audio.play("predator")
		enemy.alert=threat
		if float(enemy.windup)>0 or (threat and distance<=35.0):
			combat_warning_left=2.5
		if combat_warning_left>0 and combat_alarm_left<=0:
			game.game_audio.play("alarm")
			combat_alarm_left=1.0
		enemy.cooldown=maxf(0,float(enemy.cooldown)-delta)
		enemy.stun=maxf(0,float(enemy.stun)-delta)
		if threat and float(enemy.stun)<=0:
			if float(enemy.windup)>0:
				enemy.windup=maxf(0,float(enemy.windup)-delta)
				if distance>31: enemy.windup=0.0
				elif float(enemy.windup)<=0:
					if game._segment_is_walkable(enemy.position,game.unit_position,true):
						attack_room=room
						attack_from=enemy.position
						attack_to=game.unit_position
						attack_left=0.35
						damage(game,float(config.damage))
					enemy.cooldown=config.cooldown
			elif distance<=25 and float(enemy.cooldown)<=0:
				enemy.windup=config.windup
			elif distance>25:
				# Persecució amb acceleracions i frenades, sense ignorar col·lisions.
				var hunting_pace: float = 0.90 + 0.24 * (0.5 + 0.5 * sin(game.fauna_time * 3.3 + float(room)))
				_move(game,enemy,delta,float(config.speed) * hunting_pace)
	# Les bateries són consumibles: ni estar fora de combat ni esperar genera energia.
	refresh_ui(game)

func damage(game, amount: float) -> void:
	var state: Dictionary = game.defence_state
	if float(state.shield)>0 and game.equipped_modifiers.get("escut","")=="shield_hardening": amount*=0.8
	var absorbed := minf(amount,float(state.shield)) if bool(state.enabled) else 0.0
	state.shield=float(state.shield)-absorbed
	game.health=maxf(0,game.health-(amount-absorbed))
	hit_shield=absorbed
	hit_health=amount-absorbed
	hit_left=1.0
	combat_warning_left=2.5
	game._cancel_bio_scan()
	game.mining_cave=-1
	game.mining_remaining=0.0
	game.game_audio.play("alarm" if hit_health>0 else "shield")
	game.status_label.text="ATAC DE DEPREDADOR · ESCUT −%d · VIDA −%d · CLICA EL DEPREDADOR PER DISPARAR" % [ceili(hit_shield),ceili(hit_health)]
	game._update_health_display()
	if game.health<=0: game._end_expedition("ATAC D’UN DEPREDADOR")

func fire(game) -> bool:
	if game.surface_mode or game.taking_field_photo or game.inventory_window.visible or game.discovery_dialog.visible or game.death_dialog.visible: return false
	var state: Dictionary = game.defence_state
	var modifier: String=game.equipped_modifiers.get("arma","")
	var energy_cost := 9.0 if modifier=="weapon_efficiency" else (15.0 if modifier=="weapon_focus" else 12.0)
	if float(state.cooldown)>0: return false
	if float(state.energy)<energy_cost:
		game._action_notice("PROJECTOR SENSE CÀRREGA · Canvia la bateria de polsos des de l’inventari.")
		return false
	var room: int = game._cave_at_position(game.unit_position)
	var enemy := predator(game,room)
	var target_known: bool = not enemy.is_empty() and (game._fauna_is_visible_in_room(room) or (bool(enemy.alert) and game.unit_position.distance_to(enemy.position)<=31))
	if enemy.is_empty() or float(enemy.hp)<=0 or not target_known:
		game._action_notice("CAP DEPREDADOR VISIBLE A L’ABAST")
		return false
	if game.unit_position.distance_to(enemy.position)>70+8*int(state.weapon_tier) or not game._segment_is_walkable(game.unit_position,enemy.position,true):
		game._action_notice("DEPREDADOR FORA D’ABAST O COBERT PER LA ROCA")
		return false
	if float(state.get("weapon_integrity", 100.0)) <= 0.0:
		game._action_notice("PROJECTOR AVARIAT · REPARA'L AL TALLER")
		return false
	state.energy=float(state.energy)-energy_cost
	state.weapon_integrity=maxf(0.0,float(state.weapon_integrity)-0.35)
	state.cooldown=0.55
	game._cancel_bio_scan()
	game.mining_cave=-1
	game.mining_remaining=0.0
	_ensure_combat_profile(game, enemy)
	var base_damage: float = (18.0 + 7.0 * float(int(state.weapon_tier))) * (1.25 if modifier == "weapon_focus" else 1.0)
	if game.analyzed_fauna.has(room):
		base_damage *= 1.12 # Conèixer l'espècie dona un petit avantatge.
	var armor: int = int(enemy.get("armor", ARMOR_START))
	var was_armored: bool = armor > 0
	var dealt: float = base_damage
	if was_armored:
		dealt *= 0.24
		enemy["armor"] = armor - 1
		if int(enemy.armor) == 0:
			enemy["vulnerable_left"] = VULNERABILITY_SECONDS
	else:
		dealt *= 1.22 if float(enemy.get("vulnerable_left", 0.0)) > 0.0 else 0.55
	enemy.hp = maxf(0.0, float(enemy.hp) - dealt)
	enemy.stun = 0.28 if was_armored else 0.42
	enemy.windup = 0.0
	if float(enemy.hp) <= 0.0:
		enemy.death_anim = DEATH_ANIMATION_SECONDS
		enemy.death_angle = float(enemy.facing.angle())
	game.explorer_facing=game.unit_position.direction_to(enemy.position)
	beam_from=game.unit_position+game.explorer_facing*6.0
	beam_to=enemy.position
	beam_left=0.0
	beam_delay_left=0.10
	shot_left=SHOT_ANIMATION_SECONDS
	shot_room=room
	shot_to=enemy.position
	game.queue_redraw()
	game.game_audio.play("weapon")
	if float(enemy.hp) <= 0.0:
		game._unlock_achievement("SM_PREDATOR_KILL")
		game.status_label.text = "DEPREDADOR ABATUT · ES POT OBSERVAR I RECOLLIR UNA MOSTRA"
	elif was_armored and int(enemy.armor) == 0:
		game.status_label.text = "CUIRASSA TRENCADA · DEPREDADOR VULNERABLE DURANT 3 SEGONS"
	elif was_armored:
		game.status_label.text = "IMPACTE CONTRA LA CUIRASSA · CAL INSISTIR"
	else:
		game.status_label.text = "IMPACTE DIRECTE · %d%% DE VIDA" % roundi(float(enemy.hp) * 100.0 / float(enemy.max_hp))
	refresh_ui(game)
	game._save_active_profile()
	return true

func shot_pose_frame() -> int:
	if shot_left <= 0.0:
		return 0
	var elapsed := SHOT_ANIMATION_SECONDS - shot_left
	# Frame 0 aixeca el projector; frame 1 estén el braç durant el pols.
	return 1 if elapsed >= 0.10 and elapsed < 0.25 else 0

func toggle_shield(game) -> void:
	game.defence_state.enabled=true
	refresh_ui(game)
	game._save_active_profile()

func drop_pack(game) -> void:
	if game.materials_in_pack+game.quartz_in_pack+game.magnetite_in_pack<=0: return
	if not game.world.has("recovery_caches_v1"): game.world["recovery_caches_v1"]=[]
	game.world.recovery_caches_v1.append({"position":game.unit_position,"iron":game.materials_in_pack,"quartz":game.quartz_in_pack,"magnetite":game.magnetite_in_pack,"recovered":false})

func draw_cache(game, canvas: CanvasItem, item: Dictionary) -> void:
	var source := Rect2(830,560,550,425)
	var size: Vector2 = Vector2(12,12*425.0/550.0)*game.zoom_level
	var anchor: Vector2 = game._world_to_screen(item.position)
	canvas.draw_texture_rect_region(game.surface_base_art.MODULES,Rect2(anchor-size*Vector2(0.5,0.9),size),source)
	canvas.draw_string(ThemeDB.fallback_font,anchor+Vector2(-45,14),"RECUPERA",HORIZONTAL_ALIGNMENT_CENTER,90,12,Color("ffc778"))

func recover_click(game, point: Vector2) -> bool:
	for item in game.world.get("recovery_caches_v1",[]):
		if item.recovered or not game._is_revealed(item.position): continue
		var anchor: Vector2 = game._world_to_screen(item.position)
		var size: Vector2 = Vector2.ONE*maxf(12,game.zoom_level*8)
		if not Rect2(anchor-size,size*2).has_point(point): continue
		if game.unit_position.distance_to(item.position)>24:
			game._action_notice("ACOSTA’T ALS MATERIALS PER RECUPERAR-LOS")
			return true
		if int(item.iron) + int(item.quartz) + int(item.magnetite) > game._backpack_free_space():
			game._action_notice("NO HI HA PROU ESPAI A LA MOTXILLA")
			return true
		item.recovered=true
		game.materials_in_pack+=int(item.iron)
		game.quartz_in_pack+=int(item.quartz)
		game.magnetite_in_pack+=int(item.magnetite)
		game.status_label.text="MATERIALS RECUPERATS"
		game._update_equipment_display()
		game._save_active_profile()
		return true
	return false

func sprite_rect(game, point: Vector2) -> Rect2:
	var size: Vector2 = Vector2(24,16)*game.zoom_level
	return Rect2(game._world_to_screen(point)-size*Vector2(0.5,0.95),size)

func draw_creature(game, enemy: Dictionary) -> void:
	if atlas==null: atlas=load("res://assets/sprites/depredadors_isometrics.png")
	var cell := Vector2(atlas.get_size()) / Vector2(4, 4)
	var column: int = game.OrganismPixelArt.facing_index(Vector2(enemy.facing.x, enemy.facing.y * 0.5))
	var source := Rect2(Vector2(column, ROWS[int(enemy.biome)]) * cell, cell)
	var visual: Vector2 = enemy.position
	if not game.taking_field_photo:
		if attack_left > 0 and int(enemy.cave_id) == attack_room:
			visual = attack_from.lerp(attack_to, minf(0.45, 9.0 / maxf(1.0, attack_from.distance_to(attack_to))) * sin((1.0 - attack_left / 0.35) * PI))
		elif float(enemy.windup) > 0:
			visual -= Vector2(enemy.facing).normalized() * 2.0 * (1.0 - float(enemy.windup) / float(stats(game.current_level).windup))
	var size: Vector2 = Vector2(24, 16) * game.zoom_level
	var dead: bool = float(enemy.hp) <= 0.0
	var tint: Color = Color.WHITE
	var rect_size: Vector2 = size
	if dead:
		var death_left: float = float(enemy.get("death_anim", 0.0))
		var progress: float = clampf(1.0 - death_left / DEATH_ANIMATION_SECONDS, 0.0, 1.0)
		var collapse: float = ease(progress, 0.8)
		var drift: Vector2 = Vector2(cos(float(enemy.get("death_angle", 0.0))), sin(float(enemy.get("death_angle", 0.0)))) * (1.4 * collapse)
		drift.y += 3.5 * collapse
		visual += drift
		rect_size = size.lerp(size * Vector2(1.10, 0.72), collapse)
		tint = Color(0.62, 0.56, 0.54, lerpf(1.0, 0.82, collapse))
		if death_left > 0.0 and not game.taking_field_photo:
			for i in range(4):
				var spark_dir: Vector2 = Vector2.from_angle(float(i) * TAU / 4.0 + float(enemy.get("death_angle", 0.0)) * 0.35)
				var spark_pos: Vector2 = game._world_to_screen(enemy.position) + spark_dir * (3.0 + 5.0 * progress) * game.zoom_level - Vector2(0.0, 7.0 * progress)
				game.draw_rect(Rect2(spark_pos.round(), Vector2.ONE * maxf(1.0, game.zoom_level * 0.35)), Color("ffc18c"))
	var rect_position: Vector2 = game._world_to_screen(visual) - rect_size * Vector2(0.5, 0.95)
	var species := str(enemy.get("species", FAMILIES[int(enemy.biome)]))
	var attacking: bool = not dead and not game.taking_field_photo and (float(enemy.windup) > 0.0 or (attack_left > 0.0 and int(enemy.cave_id) == attack_room))
	var clock: float = -1.0 if dead or game.taking_field_photo else game.fauna_time
	var using_pilot := OxideOrganisms.draw(game,
		game._world_to_screen(visual), species, rect_size.x,
		attacking, tint.lerp(Color("ffb580"), 0.22 if attacking else 0.0), false,
		rect_size.y / size.y, clock, 1.0 if enemy.get("striding", false) else 0.0,
		Vector2(enemy.facing).x > 0.0, not game.taking_field_photo)
	if not using_pilot:
		game.draw_texture_rect_region(atlas, Rect2(rect_position.round(), rect_size), source, tint)
	if float(enemy.hp) <= 0 and not game.taking_field_photo and not game.fauna_samples.has(enemy.cave_id):
		var anchor: Vector2 = game._world_to_screen(enemy.position) - Vector2(0, 18) * game.zoom_level
		var caption := "RECULL RESTES"
		var font_size := 13
		var width := ThemeDB.fallback_font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		game.draw_rect(Rect2(anchor - Vector2(width * 0.5 + 5, 15), Vector2(width + 10, 21)), Color("0b2228"))
		game.draw_string(ThemeDB.fallback_font, anchor - Vector2(width * 0.5, 0), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color("a9f7db"))
	if game.taking_field_photo or float(enemy.hp) <= 0:
		return
	var anchor: Vector2 = game._world_to_screen(enemy.position) - Vector2(0, 15) * game.zoom_level
	var width: float = 16 * game.zoom_level
	game.draw_rect(Rect2(anchor - Vector2(width * 0.5, 0), Vector2(width, 1.1 * game.zoom_level)), Color("2a121a"))
	game.draw_rect(Rect2(anchor - Vector2(width * 0.5, 0), Vector2(width * clampf(float(enemy.hp) / maxf(1.0, float(enemy.get("max_hp", stats(game.current_level).hp))), 0.0, 1.0), 1.1 * game.zoom_level)), Color("fa705c"))
	if int(enemy.get("armor", 0)) > 0:
		game.draw_rect(Rect2(anchor + Vector2(-width * 0.5, -2.5 * game.zoom_level), Vector2(width * float(enemy.armor) / float(ARMOR_START), 0.8 * game.zoom_level)), Color("a6c5e0"))
	if float(enemy.windup) > 0:
		game.draw_string(ThemeDB.fallback_font, anchor - Vector2(10, 4) * game.zoom_level, "ATACA!", HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(12, int(3 * game.zoom_level)), Color("ff8f65"))

func draw_badge(canvas: CanvasItem, center: Vector2, species: String, scale: float) -> void:
	if OxideOrganisms.draw(canvas, center, species, 24.0 * scale, false, Color.WHITE, true):
		return
	if atlas==null: atlas=load("res://assets/sprites/depredadors_isometrics.png")
	var biome: int = 4 if species in OxideOrganisms.CRYSTAL_PREDATORS else (1 if species in OxideOrganisms.PREDATORS else int(FAMILIES.find_key(species)))
	var cell := Vector2(atlas.get_size())/Vector2(4,4)
	var size := Vector2(24,16)*scale
	canvas.draw_texture_rect_region(atlas,Rect2(center-size*Vector2(0.5,0.7),size),Rect2(Vector2(0,ROWS.get(biome,0))*cell,cell))

func draw_fx(game, canvas: CanvasItem) -> void:
	if game.surface_mode or game.taking_field_photo: return
	draw_radar(game,canvas)
	if combat_warning_left>0:
		var enemy := predator(game,game._cave_at_position(game.unit_position))
		if not enemy.is_empty() and float(enemy.hp)>0:
			var view: Rect2=game._view_rect()
			var width: float=minf(480.0,view.size.x-24.0)
			var rect := Rect2(Vector2(view.get_center().x-width*0.5,210),Vector2(width,64))
			canvas.draw_rect(rect,Color("2d1118"))
			canvas.draw_rect(rect,Color(1.0,0.28,0.18,0.65+0.35*sin(game.fauna_time*9)),false,3.0)
			canvas.draw_string(ThemeDB.fallback_font,rect.position+Vector2(6,27),"T’ESTAN ATACANT!",HORIZONTAL_ALIGNMENT_CENTER,width-12,22,Color("fff0d5"))
			canvas.draw_string(ThemeDB.fallback_font,rect.position+Vector2(6,49),"CLICA EL DEPREDADOR · ALLUNYA’T",HORIZONTAL_ALIGNMENT_CENTER,width-12,12,Color("ffbd8b"))
			var player: Vector2=game._world_to_screen(game.unit_position)-Vector2(0,20)
			var direction: Vector2=player.direction_to(game._world_to_screen(enemy.position)-Vector2(0,20))
			var tip := player+direction*52.0
			canvas.draw_line(player+direction*25,tip,Color("ff7053"),3.0,false)
			canvas.draw_colored_polygon(PackedVector2Array([tip+direction*8,tip-direction*5+direction.orthogonal()*7,tip-direction*5-direction.orthogonal()*7]),Color("ffb16d"))
	if hit_left>0:
		var scale: float=clampf(game.zoom_level if game.analysis_mode else 1.0,1.0,5.0)
		var point: Vector2=game._world_to_screen(game.unit_position)-Vector2(0,9)*scale
		var color := Color("71f0ff") if hit_health<=0 else Color("ff6d58")
		if hit_left>0.65:
			for i in range(7):
				var direction := Vector2.from_angle(float(i)*TAU/7.0)
				var spark: Vector2=(point+direction*(1.0-hit_left)*50.0*scale).round()
				canvas.draw_rect(Rect2(spark,Vector2(1,2)*scale),color)
			canvas.draw_line((point-Vector2(4,5)*scale).round(),(point+Vector2(4,5)*scale).round(),color,2.0*scale,false)
		var caption := "ESCUT −%d" % ceili(hit_shield)
		if hit_health>0: caption="VIDA −%d" % ceili(hit_health)+(" · ESCUT −%d" % ceili(hit_shield) if hit_shield>0 else "")
		var font_size := roundi(13.0*clampf(scale/3.0,1.0,1.4))
		var width := ThemeDB.fallback_font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		var label_pos := point-Vector2(width*0.5,18*scale+(1-hit_left)*18)
		canvas.draw_rect(Rect2(label_pos-Vector2(5,font_size),Vector2(width+10,font_size+6)),Color("0b141b"))
		canvas.draw_string(ThemeDB.fallback_font,label_pos,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,color)
	if not game.analysis_mode:
		for item in game.world.get("recovery_caches_v1",[]):
			if not item.recovered and game._is_revealed(item.position): draw_cache(game,canvas,item)
		return
	if beam_left>0:
		var start: Vector2 = game._world_to_screen(beam_from)-Vector2(0,12)*game.zoom_level
		var finish: Vector2 = game._world_to_screen(beam_to)-Vector2(0,4)*game.zoom_level
		canvas.draw_line(start.round(),finish.round(),Color("80f1ff"),maxf(1,game.zoom_level*0.5),false)
		canvas.draw_rect(Rect2(finish-Vector2.ONE*game.zoom_level,Vector2.ONE*game.zoom_level*2),Color("fff6cc"))

func attach_footer(_game, _parent: Control, _slot: int) -> void:
	# Ja no hi ha cap botó per disparar: es dispara clicant el depredador.
	pass

func build_ui(game, weapon_upgrades: Control, shield_upgrades: Control, shield_repairs: Control, weapon_repairs: Control, weapon_modifiers: Control, shield_modifiers: Control, weapon_supplies: Control) -> void:
	weapon_upgrade=game._button("",Vector2.ZERO,Vector2.ZERO)
	weapon_upgrade.pressed.connect(func() -> void: upgrade(game,false))
	weapon_offer=game._add_workshop_offer(weapon_upgrades,"Projector de polsos","",weapon_upgrade)
	shield_upgrade=game._button("",Vector2.ZERO,Vector2.ZERO)
	shield_upgrade.pressed.connect(func() -> void: upgrade(game,true))
	shield_offer=game._add_workshop_offer(shield_upgrades,"Escut personal","",shield_upgrade)
	shield_repair_button=game._button("REPARA ESCUT · 2 FERRO",Vector2.ZERO,Vector2.ZERO)
	shield_repair_button.pressed.connect(func() -> void: repair_shield(game))
	game._add_workshop_offer(shield_repairs,"Reparació de l’escut","Recupera tota la integritat. L'escut no es regenera automàticament.",shield_repair_button)
	weapon_repair_button=game._button("REPARA PROJECTOR · 2 FERRO",Vector2.ZERO,Vector2.ZERO)
	weapon_repair_button.pressed.connect(func() -> void: repair_weapon(game))
	game._add_workshop_offer(weapon_repairs,"Reparació del projector","Restaura la integritat física del projector al 100%. La càrrega és independent.",weapon_repair_button)
	weapon_battery_button=game._button("COMPRA BATERIA · 1 FERRO",Vector2.ZERO,Vector2.ZERO)
	weapon_battery_button.pressed.connect(func() -> void: buy_weapon_battery(game))
	var supply := game._add_workshop_offer(weapon_supplies, "Bateria de polsos", "Canvia-la amb un recanvi al 10% o menys.", weapon_battery_button) as Label
	weapon_reload_button = game._button("CANVIA BATERIA", Vector2.ZERO, Vector2.ZERO, true)
	weapon_reload_button.add_theme_font_size_override("font_size", 11)
	weapon_reload_button.pressed.connect(func() -> void: reload_weapon(game))
	supply.get_parent().get_parent().add_child(weapon_reload_button)
	game._add_equipment_modifiers("arma", weapon_modifiers)
	game._add_equipment_modifiers("escut", shield_modifiers)
	refresh_ui(game)

func reload_weapon(game) -> void:
	var state: Dictionary = game.defence_state
	var capacity: float = weapon_capacity(int(state.weapon_tier))
	var percent: float = 100.0 * float(state.energy) / capacity
	if percent > 10.0:
		game._action_notice("BATERIA DE POLSOS ENCARA AMB CÀRREGA · CANVIA-LA AL 10% O MENYS")
		return
	if int(state.get("weapon_batteries", 0)) <= 0:
		game._action_notice("SENSE BATERIES DE POLSOS · COMPRA'N AL TALLER")
		return
	state.weapon_batteries = int(state.weapon_batteries) - 1
	state.energy = capacity
	game._action_notice("BATERIA DE POLSOS SUBSTITUÏDA")
	game.status_label.text = "BATERIA DE POLSOS · 100% · %d RECANVIS" % int(state.weapon_batteries)
	game._update_research_panel()
	game._save_active_profile()

func buy_weapon_battery(game) -> void:
	if not game._can_use_workshop() or game._mineral_available_for_base_action(0) < WEAPON_BATTERY_IRON_COST:
		return
	var state: Dictionary = game.defence_state
	if float(state.energy) > 0.0 and int(state.get("weapon_batteries", 0)) >= WEAPON_MAX_SPARE_BATTERIES:
		return
	game._spend_mineral_for_base_action(0, WEAPON_BATTERY_IRON_COST)
	if float(state.energy) <= 0.0:
		state.energy = weapon_capacity(int(state.weapon_tier))
	else:
		state.weapon_batteries = int(state.get("weapon_batteries", 0)) + 1
	game.status_label.text = "BATERIA DE POLSOS COMPRADA"
	game._update_research_panel()
	game._save_active_profile()

func repair_weapon(game) -> void:
	var state: Dictionary = game.defence_state
	const COST := 2
	if not game._can_use_workshop() or game._mineral_available_for_base_action(0) < COST or float(state.weapon_integrity) >= 100.0:
		return
	game._spend_mineral_for_base_action(0, COST)
	state.weapon_integrity = 100.0
	game.status_label.text = "PROJECTOR REPARAT"
	game._update_research_panel()
	game._save_active_profile()

func repair_shield(game) -> void:
	var capacity := 40.0 + 20.0 * int(game.defence_state.shield_tier)
	var cost := 1 if game.equipped_modifiers.get("escut", "") == "shield_recovery" else 2
	if not game._can_use_workshop() or game._mineral_available_for_base_action(0) < cost or float(game.defence_state.shield) >= capacity:
		return
	game._spend_mineral_for_base_action(0, cost)
	game.defence_state.shield = capacity
	game.status_label.text = "ESCUT REPARAT"
	game._update_research_panel()
	game._save_active_profile()

func upgrade(game, shield: bool) -> bool:
	var key := "shield_tier" if shield else "weapon_tier"
	var tier: int = game.defence_state[key]
	var iron := (3 if shield else 4)+tier*2
	if tier>=MAX_DEFENCE_TIER or not game._technology_unlocked("shield" if shield else "weapon", tier+2) or not game._can_upgrade_equipment(iron,0): return false
	game._spend_mineral_for_base_action(0, iron)
	game.defence_state[key]=tier+1
	# Millorar l'escut augmenta la capacitat, però no repara els danys.
	if not shield: game.defence_state.energy=minf(float(game.defence_state.energy), weapon_capacity(tier+1))
	game._record_expedition_milestone(("Escut" if shield else "Projector de polsos")+" · nivell %d" % (tier+2))
	game._update_research_panel()
	game._save_active_profile()
	return true

func refresh_ui(game) -> void:
	var state: Dictionary = game.defence_state
	state.enabled=true
	if game.inventory_strip_values.size()>20 and is_instance_valid(game.inventory_strip_values[19]):
		var pulse_percent: float = 100.0 * float(state.energy) / weapon_capacity(int(state.weapon_tier))
		game.inventory_strip_values[19].text = "Nv. %d · %d%%" % [int(state.weapon_tier) + 1, roundi(pulse_percent)]
		var protection := roundi(100.0 * float(state.shield) / (40.0 + 20.0 * float(state.shield_tier)))
		game.inventory_strip_values[20].text = "Nv. %d · %d%%\n%s" % [
			int(state.shield_tier) + 1, protection, "ACTIU" if state.enabled else "INACTIU"]
		game.inventory_strip_meters[19].max_value = 100.0
		game.inventory_strip_meters[19].value = pulse_percent
		if game.equipment_consumption_labels.has(19):
			game.equipment_consumption_labels[19].text = "%d%%" % ceili(pulse_percent)
		if game.equipment_condition_meters.has(19):
			game.equipment_condition_meters[19].value = float(state.get("weapon_integrity", 100.0))
			game.equipment_condition_meters[19].tooltip_text = "Integritat del projector · %d%%" % roundi(float(state.get("weapon_integrity", 100.0)))
		var pulse_card: Control = game.inventory_strip_values[19].get_parent()
		if is_instance_valid(pulse_card):
			for part in pulse_card.get_children():
				if part is Button and part.has_meta("pulse_reload_card"):
					part.disabled = int(state.get("weapon_batteries", 0)) <= 0 or pulse_percent > 10.0
					part.tooltip_text = "Canvia la bateria de polsos quan estigui al 10% o menys · %d recanvis" % int(state.get("weapon_batteries", 0))
					part.queue_redraw()
	if game.has_method("_update_pulse_battery_supply"):
		game._update_pulse_battery_supply()
	if game.inventory_strip_meters.has(20):
		game.inventory_strip_meters[20].value = 100.0 * float(state.shield) / (40.0 + 20.0 * float(state.shield_tier))
	if is_instance_valid(weapon_reload_button):
		weapon_reload_button.text = "CANVIA BATERIA"
		weapon_reload_button.disabled=int(state.get("weapon_batteries", 0))<=0 or 100.0*float(state.energy)/weapon_capacity(int(state.weapon_tier))>10.0
	if is_instance_valid(weapon_battery_button):
		weapon_battery_button.disabled = not game._can_use_workshop() or game._mineral_available_for_base_action(0) < WEAPON_BATTERY_IRON_COST or (float(state.energy)>0.0 and int(state.get("weapon_batteries", 0)) >= WEAPON_MAX_SPARE_BATTERIES)
	if is_instance_valid(weapon_repair_button):
		weapon_repair_button.disabled = not game._can_use_workshop() or game._mineral_available_for_base_action(0) < 2 or float(state.weapon_integrity) >= 100.0
	if is_instance_valid(shield_repair_button):
		var repair_cost := 1 if game.equipped_modifiers.get("escut", "") == "shield_recovery" else 2
		shield_repair_button.text = "REPARA ESCUT · %d FERRO" % repair_cost
		shield_repair_button.disabled = not game._can_use_workshop() or game._mineral_available_for_base_action(0) < repair_cost or float(state.shield) >= 40.0 + 20.0 * int(state.shield_tier)
	if not is_instance_valid(weapon_upgrade):
		return
	for shield in [false,true]:
		var tier: int = state.shield_tier if shield else state.weapon_tier
		var iron := (3 if shield else 4)+tier*2
		var button := shield_upgrade if shield else weapon_upgrade
		var researched: bool = tier>=MAX_DEFENCE_TIER or game._technology_unlocked("shield" if shield else "weapon", tier+2)
		button.text="MÀXIM" if tier>=MAX_DEFENCE_TIER else ("INVESTIGA NIVELL %d" % (tier+2) if not researched else "MILLORA · %d FERRO" % iron)
		button.disabled=tier>=MAX_DEFENCE_TIER or not researched or not game._can_upgrade_equipment(iron,0)
		var next_tier: int = game._equipment_preview_tier(tier)
		if tier < MAX_DEFENCE_TIER and next_tier == tier:
			button.text = "LÍMIT DE BIOMA"
			button.tooltip_text = game._equipment_next_zone_hint()
		else:
			button.tooltip_text = ""
		var label := shield_offer if shield else weapon_offer
		var level_text := "Nv. %d" % (tier+1) if next_tier == tier else "Nv. %d → %d" % [tier+1,next_tier+1]
		label.text="%s · càrrega màxima %d" % [level_text,40+20*next_tier] if shield else "%s · %d dany · %d u · càrrega %d" % [level_text,18+7*next_tier,70+8*next_tier,roundi(weapon_capacity(next_tier))]

func radar_hint(game) -> Dictionary:
	if game.surface_mode or game.world.is_empty():
		return {}
	var room: int = game._cave_at_position(game.unit_position)
	var enemy: Dictionary = predator(game, room)
	if enemy.is_empty() or float(enemy.get("hp", 0.0)) <= 0.0:
		return {}
	var offset: Vector2 = Vector2(enemy.position) - game.unit_position
	var distance: float = offset.length()
	if distance > RADAR_RANGE:
		return {}
	# Senyal local aproximat: no revela espècies ni sales desconegudes.
	var direction: int = roundi(offset.angle() / (TAU / 12.0))
	var band: int = 1 if distance < 35.0 else (2 if distance < 70.0 else (3 if distance < 110.0 else 4))
	return {"direction":direction,"band":band,"distance":distance, "vulnerable":float(enemy.get("vulnerable_left", 0.0)) > 0.0}

func draw_radar(game, canvas: CanvasItem) -> void:
	var hint: Dictionary = radar_hint(game)
	if hint.is_empty() or not is_instance_valid(game.navigation_panel) or not game.navigation_panel.visible:
		return
	# El radar comparteix posició amb la barra: sempre JUST A SOBRE, sense tapar-la.
	var navigation_rect: Rect2 = game.navigation_panel.get_global_rect()
	var view: Rect2 = game._view_rect()
	var width: float = 178.0
	var height: float = 152.0
	var origin := Vector2(navigation_rect.position.x + 12.0, navigation_rect.position.y - height - 10.0)
	origin.x = clampf(origin.x, view.position.x + 5.0, maxf(view.position.x + 5.0, view.end.x - width - 5.0))
	origin.y = maxf(view.position.y + 6.0, origin.y)
	var panel := Rect2(origin, Vector2(width, height))
	var center: Vector2 = origin + Vector2(57.0, 84.0)
	canvas.draw_rect(panel, Color("06191b", 0.96))
	canvas.draw_rect(panel, Color("3e8390"), false, 2.0)
	canvas.draw_rect(Rect2(origin + Vector2(5, 6), Vector2(width - 10, 22)), Color("112d30"))
	canvas.draw_string(ThemeDB.fallback_font, origin + Vector2(13, 22), "SENSOR HOSTIL", HORIZONTAL_ALIGNMENT_LEFT, 150, 13, Color("8df3d3"))
	# Radar de generació original, amb ecos i escombrat en comptes de cap imatge de pel·lícula.
	for radius: float in [13.0, 26.0, 39.0]:
		canvas.draw_arc(center, radius, 0.0, TAU, 48, Color("245b5c"), 1.0, true)
	canvas.draw_line(center + Vector2(-40, 0), center + Vector2(40, 0), Color("2d5d59", 0.75), 1.0)
	canvas.draw_line(center + Vector2(0, -40), center + Vector2(0, 40), Color("2d5d59", 0.75), 1.0)
	var sweep: float = game.fauna_time * 2.15
	for i in range(4):
		var angle: float = sweep - float(i) * 0.14
		canvas.draw_line(center, center + Vector2.from_angle(angle) * 39.0, Color(0.34, 0.97, 0.74, 0.30 - 0.065 * float(i)), 1.0, true)
	canvas.draw_rect(Rect2(center - Vector2.ONE * 2.0, Vector2.ONE * 4.0), Color("b1ffe9"))
	var bearing: Vector2 = Vector2.from_angle(float(hint.direction) * TAU / 12.0)
	var radius: float = (float(hint.band) * 8.0) + 3.0
	var echo: Vector2 = center + bearing * radius
	var glow: float = 0.65 + 0.35 * sin(game.fauna_time * 9.0)
	canvas.draw_circle(echo, 6.0, Color(1.0, 0.24, 0.18, glow * 0.30))
	canvas.draw_rect(Rect2(echo - Vector2.ONE * 3.0, Vector2.ONE * 6.0), Color(1.0, 0.31, 0.23, glow))
	var meter: float = 1.0 - float(hint.distance) / RADAR_RANGE
	var meter_rect := Rect2(origin + Vector2(111, 52), Vector2(49, 7))
	canvas.draw_rect(meter_rect, Color("163338"))
	canvas.draw_rect(Rect2(meter_rect.position, Vector2(meter_rect.size.x * meter, 7)), Color("f58a54") if int(hint.band) < 3 else Color("5acaba"))
	var threat_text: String = ["", "CRÍTIC", "A PROP", "DETECTAT", "LLUNY"][int(hint.band)]
	canvas.draw_string(ThemeDB.fallback_font, origin + Vector2(109, 82), threat_text, HORIZONTAL_ALIGNMENT_LEFT, 65, 11, Color("ffa66f"))
	var state_text: String = "VULNERABLE" if bool(hint.vulnerable) else "CUIRASSAT"
	canvas.draw_string(ThemeDB.fallback_font, origin + Vector2(109, 102), state_text, HORIZONTAL_ALIGNMENT_LEFT, 65, 10, Color("bceee0"))
	canvas.draw_string(ThemeDB.fallback_font, origin + Vector2(11, 139), "ECO · PROXIMITAT", HORIZONTAL_ALIGNMENT_LEFT, 156, 11, Color("6bcdbd"))
