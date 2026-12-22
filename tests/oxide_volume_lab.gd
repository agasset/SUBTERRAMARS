extends SceneTree

const Harness = preload("res://scripts/organism_preview.gd")
const Volume = preload("res://scripts/oxide_volume_lab.gd")
const OUTPUT := "res://tmp/oxide_187"

class LabGame extends Harness.PreviewGame:
	var volume_mode := false
	func _v220_draw_natural_gallery_mouth(cave_id: int, exit_info: Dictionary, corridor: Dictionary, socket: Dictionary, aperture_screen: float, ground_anchor: Vector2, push_back: bool = false, register_only: bool = false, register_state: bool = true) -> void:
		if volume_mode and not register_only: return
		super(cave_id,exit_info,corridor,socket,aperture_screen,ground_anchor,push_back,register_only,register_state)

class LabPreview extends "res://scripts/campaign_3d_preview.gd":
	var volume: ArrayMesh
	var raster := {}
	var shell_index := -1
	func _prop_wall_index(room_id: int) -> Dictionary:
		if volume == null: return super(room_id)
		if raster.is_empty():
			var helper = preload("res://scripts/scenery_occlusion.gd")
			raster = helper.depth_raster(helper.index(volume).faces)
		return raster
	func _sync_gallery_cutaway(game: Node) -> void:
		if volume == null:
			super(game)
			return
		var p: Vector2 = game.unit_position
		var mat: ShaderMaterial = mesh_node.get_surface_override_material(shell_index)
		mat.set_shader_parameter("tunnel_cutaway",Vector3(p.x,p.y,34.0 if game._cave_at_position(p) < 0 else 0.0))

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game := LabGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	game.game_audio.set_enabled(false)
	var preview := LabPreview.new()
	preview.outcrops_enabled = false
	preview.foreground_enabled = false
	game._p81_preview = preview
	game.add_child(preview)
	preview.show_legend = false
	var tag := Label.new()
	tag.position = Vector2(32,32)
	tag.add_theme_color_override("font_color",Color.YELLOW)
	tag.add_theme_font_size_override("font_size",26)
	root.add_child(tag)
	var check_only := "--verify" in OS.get_cmdline_user_args()
	var seeds := [134027,134028,134029] if check_only else [134027]
	var selected := -1
	var folder := OUTPUT
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="): seeds = [arg.get_slice("=",1).to_int()]
		if arg.begins_with("--link="): selected = arg.get_slice("=",1).to_int()
	if selected >= 0 or seeds[0] != 134027:
		folder = OUTPUT.path_join("seed%d_link%d" % [seeds[0],selected])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	for world_seed in seeds:
		assert(await game._new_world(world_seed))
		game.ui_root.hide()
		game.current_level = 1
		game.dev_mode = true
		game.surface_mode = false
		game.analysis_mode = true
		game._ensure_solid_room_rocks()
		game.hide()
		var index := 0
		if world_seed != 134027:
			var best := -1
			for i in game.world.corridors.size():
				var candidate: Dictionary = game.world.corridors[i]
				var count := 0
				for route in game.world.corridors:
					if route.a in [candidate.a,candidate.b] or route.b in [candidate.a,candidate.b]: count += 1
				if count > best:
					best = count
					index = i
		if selected >= 0:
			if selected >= game.world.corridors.size():
				push_error("La galeria no existeix en aquesta llavor.")
				quit(1)
				return
			index = selected
		var link: Dictionary = game.world.corridors[index]
		game.walked_gallery_spans[link.id] = [link.points]
		game.completed_gallery_traces[link.id] = true
		game.revealed_mask.fill(1)
		game.flashlight_on = true
		var ids := [link.a,link.b]
		game.world["drone_lit_rooms"] = {}
		for id in ids:
			game.world.drone_lit_rooms[id] = true
			game.explored_caves[id] = true
		var state := hash([game.world.corridors,game.flora_sites,game.material_sites])
		var builder := Volume.new()
		var started := Time.get_ticks_msec()
		var volume := builder.build(game.world,index)
		print("LAB187 seed=",world_seed," link=",index," rooms=",ids," ms=",Time.get_ticks_msec()-started)
		_validate(builder,volume,game.world,ids)
		if check_only:
			var repeat := Volume.new().build(game.world,index)
			for attribute in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_INDEX, Mesh.ARRAY_TEX_UV2]:
				assert(repeat.surface_get_arrays(0)[attribute] == volume.surface_get_arrays(0)[attribute])
			print("REPEAT_OK ",world_seed)
			assert(state == hash([game.world.corridors,game.flora_sites,game.material_sites]))
			continue
		await preview.prepare_stratum(game,game.world.entry)
		preview.set_active(true)
		var original: ArrayMesh = preview.mesh_node.mesh
		var result := ArrayMesh.new()
		for i in original.get_surface_count():
			var name := original.surface_get_name(i)
			var parts := name.split(":")
			if parts[2] != "0": continue
			if parts[0] == "room" and int(parts[1]) not in ids: continue
			if parts[0] == "gallery" and int(parts[1]) != index: continue
			result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,original.surface_get_arrays(i))
			result.surface_set_name(result.get_surface_count()-1,name)
		preview.shell_index = result.get_surface_count()
		result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,volume.surface_get_arrays(0))
		result.surface_set_name(preview.shell_index,"room:%d:1"%link.a)
		game.show()
		for prefix in ["186","187","188"]:
			tag.text = "OXIDAT_" + prefix + " · LAB"
			if prefix != "186":
				game.volume_mode = prefix == "187"
				preview.volume = volume
				preview.mesh_node.mesh = result
				preview.last_material_mode = ""
			for side in ["a","b","tunnel"]:
				var id: int = link.a if side == "tunnel" else link[side]
				var focus: Vector2 = link.points[link.points.size()/2] if side == "tunnel" else game.world.caves[id].position
				game.current_cave_id = id
				game.selected_cave = id
				game.unit_position = focus
				game.zoom_level = 8.0 if side == "tunnel" else game._analysis_zoom_for_cave(id)
				game._focus_world_position(focus,game.zoom_level)
				for frame in 5:
					preview.sync(game)
					game.queue_redraw()
					await process_frame
				await RenderingServer.frame_post_draw
				var shot := root.get_texture().get_image()
				assert(shot.save_png(folder.path_join(prefix+"_"+side+".png")) == OK)
				print("CAPTURE ",prefix," ",side)
		assert(state == hash([game.world.corridors,game.flora_sites,game.material_sites]))
	print("LAB187_OK")
	game.queue_free()
	tag.queue_free()
	await process_frame
	quit()

func _validate(builder: Volume, volume: ArrayMesh, world: Dictionary, ids: Array) -> void:
	var expected := 0
	for c in world.corridors:
		for id in [c.a,c.b]:
			if id in ids: expected += 1
	assert(expected == builder.mouths.size())
	for m in builder.mouths:
		print("MOUTH ",m.room," d=",m.d," width=",m.r*2," height=",m.h)
		for step in range(-4,8):
			var p: Vector2 = m.p + m.d*step
			var grid := (p-builder.origin)/Volume.STEP
			var k := roundi(grid.x)+builder.size.x*(roundi((4.0-Volume.BASE)/Volume.STEP)+builder.size.y*roundi(grid.y))
			assert(builder.field[k] < 0.0,"Blocked mouth at "+str(p))
	var arrays := volume.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var tris: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	assert(not points.is_empty() and not tris.is_empty())
	var edges := {}
	for p in points: assert(p.is_finite())
	for i in range(0,tris.size(),3):
		for j in 3:
			var a := tris[i+j]
			var b := tris[i+(j+1)%3]
			var edge := Vector2i(mini(a,b),maxi(a,b))
			edges[edge] = edges.get(edge,0)+1
	var boundary := 0
	var complex_edges := 0
	for count in edges.values():
		if count == 1: boundary += 1
		if count > 2: complex_edges += 1
	print("MESH open edges=",boundary," nonmanifold=",complex_edges)
	assert(boundary == 0 and complex_edges == 0)
