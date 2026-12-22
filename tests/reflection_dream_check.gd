extends SceneTree

const Memory = preload("res://scripts/mission_memory.gd")

func _initialize() -> void:
	_review.call_deferred()

func _review() -> void:
	var menus := Memory.UI.build_menus()
	for crew in Memory.IDS:
		var clip := Memory.new()
		clip.theme = menus
		clip.bound_id = crew
		clip.dream = true
		clip.memory = 2
		root.add_child(clip)
		clip.set_process(false)
		for t in [1.9,2.52,2.64,3.8,5.25,5.8,7.5]:
			clip.elapsed = t
			clip.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			if crew == "CREW_02" or t == 5.8:
				root.get_texture().get_image().save_png("res://tmp/reflection_%s_%d.png" % [crew,roundi(t*100)])
		clip.queue_free()
		await process_frame
	print("REFLECTION_REVIEW_OK")
	quit()
