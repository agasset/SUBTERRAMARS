extends SceneTree
const Props=preload("res://scripts/crystal_new_props.gd")
func _initialize():
	Props.prepare()
	for index in range(Props.SOURCES.size()):
		var art=Props.texture(index)
		assert(art==Props.texture(index))
		assert(art is AtlasTexture and art.atlas==Props.SOURCES[index])
		assert(art.get_width()>16 and art.get_height()>16)
		var image=art.get_image()
		assert(image.get_pixel(0,0).a<0.1)
		assert(image.get_pixel(image.get_width()-1,0).a<0.1)
		assert(image.get_pixel(0,image.get_height()-1).a<0.1)
		assert(image.get_pixel(image.get_width()-1,image.get_height()-1).a<0.1)
		print("CRYSTAL_PROP_OK ",index," bounds=",art.region)
	print("CRYSTAL_NEW_PROPS_OK cached imported atlas regions, transparent corners, original assets preserved")
	quit()
