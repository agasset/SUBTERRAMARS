extends "res://tests/expedition_674.gd"

const ROUTES={1:[18,19,1,2,3,18,20,18,17],2:[7,10,8,10,14,18,14],3:[12,15,11,16,11]}
var prepared:=false
var outbound:=true
var walked:={}
var supplied:=false
var focus_room:=false

func snap(label:String):
	var room:=g._cave_at_position(g.unit_position)
	var center:Vector2=g.world.caves[room].position if focus_room and room>=0 else g.unit_position
	g.zoom_level=2.8
	g._focus_world_position(center,2.8)
	for i in 2:
		preview.sync(g)
		g.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	var file:="%03d.jpg"%events.size()
	var row:={"medkits":g.medkits,"weapon":g.defence_state.energy,"batteries":g.defence_state.weapon_batteries,"label":label,"time":steps*0.06,"image":file,"depth":g.current_level,"room":room+1,"suit":g.suit_integrity,"boots":g.boots_integrity,"oxygen":g.oxygen_seconds,"hp":g.health,"energy":g.flashlight_charge,"tool":g.mining_tool_integrity,"shots":shots,"falls":falls,"trips":trips,"iron":g.materials_in_pack,"spares":g.flashlight_spares,"drone":g.supply_drone_integrity,"ladders":g._ladder_uses_left(),"fatigue":g.fatigue,"out":outbound,"pair":focus_room,"seed":g.world.seed}
	events.append(row)
	print("EVENT ",g.current_level," ",file," ",label," ",g.status_label.text," ",g.health," ",g.fatigue," ",g.materials_in_pack)
	assert(root.get_texture().get_image().save_jpg(OUT+file,0.94)==OK)

func overview():
	focus_room=true
	await snap("Sala %02d"%(g.current_cave_id+1))
	focus_room=false

func advance():
	await super.advance()
	if prepared and g.health>0 and g.health<61 and g.medkits>0:
		g._use_medkit()
		await snap("Farmaciola")

func supply():
	if g.current_level==1 and g.current_cave_id in [18,0,1] and not g.collected_materials.has(g.current_cave_id):
		g._collect_material()
		for j in 600:
			await advance()
			if not g.moving and g.mining_cave<0 and g.pending_field_action.is_empty():break
		await snap("Reserva de ferro")
	if supplied:return
	if g.current_level!=1 or g.current_cave_id!=17:return
	if g.materials_in_pack==0 and not g.collected_materials.has(g.current_cave_id):
		g._collect_material()
		for j in 600:
			await advance()
			if not g.moving and g.mining_cave<0 and g.pending_field_action.is_empty():break
		await snap("Extracció de ferro")
	await delivery(false)

func delivery(ladder:bool):
	var manifest:={"ladder":1} if ladder else {"battery":1}
	print("ORDER ",g._drone_manifest_blocker(manifest,g.DroneOrder.SUPPLIES)," ",g._supply_drone_base_distance())
	if g.materials_in_pack<1:return
	var stock:=g._ladder_uses_left() if ladder else g.flashlight_spares
	var iron:=g.materials_in_pack
	g._dispatch_supply_drone_manifest(manifest,g.DroneOrder.SUPPLIES)
	if not g._supply_drone_pending:return
	await snap("Comanda d’escala" if ladder else "Comanda de bateria")
	await wait_delivery()
	if ladder:
		assert(g._ladder_uses_left()==stock+1 and g.materials_in_pack==iron-2)
		await snap("Recepció de l’escala")
		return
	supplied=g.flashlight_spares==stock+1 and g.materials_in_pack==iron-1
	await snap("Recepció de la bateria" if supplied else "Comanda fallida")

func wait_delivery():
	var timer:SceneTreeTimer=g._supply_drone_visual.timer
	var end:=steps+roundi(timer.time_left/0.06)
	while g._supply_drone_pending:
		await process_frame
		while steps<end-roundi(timer.time_left/0.06):await advance()

func leg(dst:int)->bool:
	var src:=g.current_cave_id
	for e in g._visible_exits_for_cave(src):
		var t:=g._corridor_by_id(e.corridor_id)
		if t.a+t.b-src!=dst:continue
		if not g._can_enter_room_with_signal(dst,t.id) and g._can_deploy_beacon():
			g._deploy_beacon()
			await snap("Balisa")
		if not await cross(t):return false
		await overview()
		if outbound:await supply()
		return true
	print("NO EXIT ",src+1," ",dst+1)
	return false

func shaft(up:bool)->bool:
	var d:=g.current_level
	var target:int=g.world.entry if up else g.descent_access
	if target!=g.current_cave_id:return false
	g._approach_level_access(false)
	for i in 600:
		if not g.moving:break
		await advance()
	if not g._can_use_selected_level_access():
		print("HATCH ",g.status_label.text," ",g.unit_position," ",g._level_access_position(target))
		return false
	await snap("Pujada" if up else "Descens")
	var wear:=[g.suit_integrity,g.boots_integrity,g.oxygen_seconds,g.flashlight_charge,g.health,g.mining_tool_integrity,g.flashlight_spares,g.supply_drone_integrity]
	if up:await g._finish_return_to_entry()
	else:await g._descend_to_lower_level()
	if up and d==1:return g.surface_mode
	if g.current_level!=d+(-1 if up else 1):return false
	var now:=[g.suit_integrity,g.boots_integrity,g.oxygen_seconds,g.flashlight_charge,g.health,g.mining_tool_integrity,g.flashlight_spares,g.supply_drone_integrity]
	print("SHAFT ",d," ",g.current_level," ",wear," ",now)
	if wear!=now:return false
	await preview.prepare_stratum(g,g.current_cave_id)
	preview.set_active(true)
	g.ui_root.hide()
	if not await explore(g.current_cave_id):return false
	await overview()
	return true

func travel()->bool:
	for d in [1,2,3]:
		walked[d]=[]
		for n in ROUTES[d]:
			walked[d].push_front(g.current_cave_id)
			if not await leg(n-1):return false
			if d==1 and n==3:
				await delivery(true)
				if prepared:
					for count in 2:
						var stock:=int(g.defence_state.weapon_batteries)
						if g.materials_in_pack<1:break
						g._dispatch_supply_drone_manifest({"weapon":1},g.DroneOrder.SUPPLIES)
						if not g._supply_drone_pending:break
						await snap("Comanda de polsos")
						await wait_delivery()
						assert(int(g.defence_state.weapon_batteries)==stock+1)
						await snap("Bateria de polsos rebuda")
		if d<3 and not await shaft(false):return false
	outbound=false
	await overview()
	for d in [3,2,1]:
		for id in walked[d]:
			if not await leg(id):return false
		if not await shaft(true):return false
	return g.surface_mode and supplied and shots>0 and g.health>0

func run():
	var campaign:=271828
	prepared=OS.get_cmdline_user_args()[0]=="c"
	Engine.max_fps=90
	OUT="res://docs/expedicio_680/"+OS.get_cmdline_user_args()[0].validate_filename()+"/"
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
	assert(await g._new_world(campaign))
	await g._descend_to_level_one()
	g._p81_enabled=true
	await preview.prepare_stratum(g,g.world.entry)
	preview.set_active(true)
	g.show()
	g.ui_root.hide()
	assert(not g.dev_mode and not g.surface_mode and g.analysis_mode)
	if is_instance_valid(g._cave_lighting):g._cave_lighting.set_process(false)
	seed(campaign+1)
	await advance()
	await overview()
	var ok:bool=await explore(g.current_cave_id)
	if ok:ok=await travel()
	if not g.surface_mode:await snap("Aturada")
	print("RESULT ",ok," ",g.surface_mode," ",trips," ",shots," ",falls," ",steps," ",supplied)
	var file:=FileAccess.open(OUT+"run.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"seed":campaign,"surface":g.surface_mode,"ok":ok,"supplied":supplied,"events":events}))
	file.close()
	preview.set_active(false)
	g.queue_free()
	await process_frame
	await process_frame
	quit(0 if ok else 1)
