extends SceneTree
const Main=preload("res://scripts/main.gd")
const Art=preload("res://scripts/approved_environment_art.gd")
const Generator=preload("res://scripts/world_generator.gd")
func _initialize() -> void:
	var scene:=Main.new()
	assert(Art.TEXTURES.size()==139)
	for path: String in Art.TEXTURES:
		var texture: Texture2D=scene._environment_verified_texture(path)
		assert(texture!=null and texture==Art.TEXTURES[path],"Approved art must be ready on its first request")
		var image:=texture.get_image()
		assert(image!=null and not image.is_empty())
		for point in [Vector2i.ZERO,Vector2i(image.get_width()-1,0),Vector2i(0,image.get_height()-1),image.get_size()-Vector2i.ONE]:
			assert(image.get_pixelv(point).a<=0.04,"Approved imported sprites must retain transparent borders")
		assert(scene._environment_verified_texture(path)==texture)
	assert(scene._v34_environment_queue.is_empty() and scene._v34_environment_pending.is_empty() and scene._v34_environment_thread==null)
	for seed_value in range(3):
		var world:=Generator.generate(seed_value,false,1)
		for path in preload("res://scripts/room_prop_art.gd").assign(world).values(): assert(Art.TEXTURES.has(path))
	scene.free()
	print("ENVIRONMENT_ART_READY_OK 139 approved imported sprites ready on first request, stable identity, transparent borders, no background jobs; procedural prop assignments covered")
	quit()
