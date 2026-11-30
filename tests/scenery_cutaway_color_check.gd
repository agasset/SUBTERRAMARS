extends SceneTree
## Must run with a graphical renderer; the headless dummy has no pixels.
func _initialize() -> void:
	call_deferred("check")
func check() -> void:
	assert(DisplayServer.get_name()!="headless","Run this pixel regression without --headless")
	var viewport:=SubViewport.new()
	viewport.size=Vector2i(64,24)
	viewport.transparent_bg=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	viewport.world_2d=World2D.new()
	root.add_child(viewport)
	var source:=Image.create(16,16,false,Image.FORMAT_RGBA8)
	source.fill(Color(0.52,0.31,0.16,0.8))
	var texture:=ImageTexture.create_from_image(source)
	for x in [0,20]:
		var sprite:=Sprite2D.new()
		sprite.texture=texture
		sprite.centered=false
		sprite.position=Vector2(x,0)
		if x==20:
			var material:=ShaderMaterial.new()
			material.shader=preload("res://shaders/scenery_cutaway.gdshader")
			if OS.get_cmdline_user_args().has("--verify-old-bug"):
				var old_shader:=Shader.new()
				old_shader.code=material.shader.code.replace("vec4 color=COLOR;","vec4 color=texture(TEXTURE,UV)*COLOR;")
				material.shader=old_shader
			var bounds:=PackedVector4Array([Vector4(8,8,3,3)])
			var opacity:=PackedFloat32Array([0.28])
			bounds.resize(32)
			opacity.resize(32)
			material.set_shader_parameter("mask_count",1)
			material.set_shader_parameter("mask_bounds",bounds)
			material.set_shader_parameter("mask_opacity",opacity)
			sprite.material=material
		viewport.add_child(sprite)
	for frame in range(3): await RenderingServer.frame_post_draw
	var image:=viewport.get_texture().get_image()
	var raw:=image.get_pixel(2,2)
	assert(raw.a>0.75 and raw.r>0.35,"Reference viewport must contain the rendered test texture")
	var composed:=image.get_pixel(22,2)
	if OS.get_cmdline_user_args().has("--verify-old-bug"):
		assert(absf(raw.r-composed.r)>0.08,"Negative control must reproduce the darkening")
		print("SCENERY_OLD_COLOR_BUG_REPRODUCED: raw=",raw," squared=",composed)
		viewport.queue_free()
		await process_frame
		quit()
		return
	assert(absf(raw.r-composed.r)<0.01 and absf(raw.g-composed.g)<0.01 and absf(raw.b-composed.b)<0.01,"Scenery shader must preserve original RGB, not square the texture")
	assert(absf(raw.a-composed.a)<0.01,"Outside cutaways the source alpha must be unchanged")
	var cutaway:=image.get_pixel(28,8)
	assert(absf(cutaway.a-raw.a*0.28)<0.02,"Local cutaway applies exactly once to source alpha")
	print("SCENERY_COLOR_OK: GPU pixels match raw texture outside mask; source alpha and local cutaway preserved; raw=",raw," composed=",composed)
	viewport.queue_free()
	await process_frame
	quit()
