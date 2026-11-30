extends SceneTree
const Objects=preload("res://scripts/biome_object_library.gd")
const Library=preload("res://scripts/organism_library.gd")
const Catalogue=preload("res://scripts/organism_catalogue.gd")
func _initialize(): call_deferred("run")
func run():
	root.size=Vector2i(1600,1000)
	var view:=Catalogue.new()
	root.add_child(view)
	view.set_section(0)
	DirAccess.make_dir_recursive_absolute("res://docs/referencies/catalogue_biomes")
	var total:=0
	for biome in Library.BIOMES:
		var entries:=Objects.entries(biome)
		assert(not entries.is_empty() and entries==Objects.entries(biome))
		var used: Dictionary={}
		for entry in entries:
			assert(not used.has(entry.path) and ResourceLoader.exists(entry.path))
			used[entry.path]=true
		if biome==4: assert(used.has("res://assets/sprites/crystalline_new_v1/geoda_oberta.png"))
		if biome==1: assert(used.has("res://assets/sprites/environment_final/oxidized/landmark_01.png"))
		view.biome=biome
		assert(view.page==0 and view.object_entries.size()==entries.size())
		var pages:=ceili(float(entries.size())/view.PAGE_SIZE)
		for page in range(pages):
			assert(view.page==page)
			assert(view._object_textures.size()==mini(view.PAGE_SIZE,entries.size()-page*view.PAGE_SIZE))
			await process_frame
			await RenderingServer.frame_post_draw
			if page==0: root.get_texture().get_image().save_png("res://docs/referencies/catalogue_biomes/bioma_%02d_objectes.png" % biome)
			view.change_page(1)
		assert(view.page==pages-1)
		view.change_page(-10000)
		assert(view.page==0)
		var event:=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=true
		event.position=Vector2(100,150)
		view._gui_input(event)
		assert(view._selected==0)
		await process_frame
		await RenderingServer.frame_post_draw
		if biome==4: root.get_texture().get_image().save_png("res://docs/referencies/catalogue_biomes/cristallines_objecte_ampliat.png")
		view._gui_input(event)
		assert(view._selected==-1)
		view.set_section(1)
		assert(view.animal and view.section==1 and view._object_textures.is_empty())
		view.set_section(2)
		assert(not view.animal and view.section==2)
		view.set_section(0)
		total+=entries.size()
		print("BIOME_CATALOGUE_OK biome=",biome," objects=",entries.size()," pages=",pages)
	print("BIOME_CATALOGUE_ALL_OK ",total," asset entries, all pages rendered, zoom and tabs")
	quit()
