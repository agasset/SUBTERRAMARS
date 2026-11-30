extends SceneTree
const Catalogue=preload("res://scripts/organism_catalogue.gd")
func _initialize(): call_deferred("run")
func run():
	root.size=Vector2i(1600,1000)
	var catalogue:=Catalogue.new()
	root.add_child(catalogue)
	DirAccess.make_dir_recursive_absolute("res://docs/referencies/organismes_v3")
	for biome in [1,4,7,10,13,16,19,20]:
		catalogue.biome=biome
		for animal in [false,true]:
			catalogue.animal=animal
			catalogue.queue_redraw()
			await process_frame
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://docs/referencies/organismes_v3/bioma_%02d_%s.png" % [biome,"fauna" if animal else "flora"])
	print("ORGANISM_LIBRARY_VISUAL_OK 16 sheets, 800 rendered specimens")
	quit()
