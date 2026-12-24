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
	DirAccess.make_dir_recursive_absolute("res://tmp/art634/catalogue")
	var total:=0
	for biome in Library.BIOMES:
		var entries:=Objects.entries(biome)
		assert(entries.size()==214 and entries==Objects.entries(biome))
		var used: Dictionary={}
		for entry in entries:
			assert(not used.has(entry.path) and entry.present==ResourceLoader.exists(entry.path))
			used[entry.path]=true
		if biome==4: assert(used.has("res://assets/biomes/crystalline/objects/205.png"))
		if biome==1: assert(used.has("res://assets/biomes/oxidized/objects/193.png"))
		view.biome=biome
		assert(view.page==0 and view.object_entries.size()==entries.size())
		var pages:=ceili(float(entries.size())/view.PAGE_SIZE)
		for page in range(pages):
			assert(view.page==page)
			for index in range(page*view.PAGE_SIZE,mini(entries.size(),(page+1)*view.PAGE_SIZE)):
				assert(view._object_textures.has(index)==entries[index].present)
			await process_frame
			await RenderingServer.frame_post_draw
			if page in [0,5,6,8]: root.get_texture().get_image().save_png("res://tmp/art634/catalogue/bioma_%02d_%d.png" % [biome,page])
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
		if biome==4: root.get_texture().get_image().save_png("res://tmp/art634/catalogue/cristallines_objecte_ampliat.png")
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
