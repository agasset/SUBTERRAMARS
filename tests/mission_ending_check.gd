extends SceneTree

const Ending := preload("res://scripts/mission_ending.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var answers := {}
	assert(Ending.Faces.speech("Hola",0.0)==Vector2.ZERO)
	assert(Ending.Faces.speech("Hola",9.6)==Vector2.ZERO)
	for id in 8:
		var blink := false
		for tick in 360:
			if Ending.Faces.blink(id,tick/60.0)>0.98: blink = true
		assert(blink)
	for index in 7:
		var clip := Ending.new()
		clip.theme = Ending.UI.build_menus()
		clip.bound_id = Ending.IDS[index%6]
		clip.secret = index==6
		root.add_child(clip)
		clip.set_process(false)
		if not clip.secret:
			await _capture_blink(clip,index)
			if index==3:
				await _capture_blink(clip,6)
				await _capture_blink(clip,7)
		if not clip.secret:
			for tick in 60:
				clip.elapsed = 91.0+tick*0.1
				clip.queue_redraw()
				await process_frame
				if clip.mouth_pose.x>0.85:
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("res://tmp/base_route_talk%d.png"%index)
					break
		assert(clip.sequence.size()==(15 if clip.secret else 21))
		if not clip.secret:
			answers[clip.caption(13)] = true
			assert(clip.caption(11)==Ending.Memory.PERSONAL[index])
		for i in clip.sequence.size():
			clip.elapsed = i*clip.SHOT+5.0
			assert(not clip.caption(i).is_empty())
			clip.queue_redraw()
			await process_frame
			if (index==1 and i in [2,7,12,13,19,20]) or (index==3 and i==13) or (index==6 and i in [1,5,7,9,11,12,13,14]):
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://tmp/base_route_end%d_%d.png" % [index,i])
		var advance := InputEventKey.new()
		advance.pressed = true
		advance.keycode = KEY_SPACE
		clip._input(advance)
		assert(not clip.is_processing_input())
		clip.queue_free()
		await process_frame
	assert(answers.size()==6)
	print("ENDINGS OK")
	quit()

func _capture_blink(clip: Ending,id: int) -> void:
	for tick in range(60,540):
		var time := (130.0 if id>=6 else 90.0)+tick/60.0
		if Ending.Faces.blink(id,time)<0.999: continue
		clip.elapsed = time
		clip.queue_redraw()
		await RenderingServer.frame_post_draw
		var center := Vector2(640,292)
		if id==6: center = Vector2(776,330)
		if id==7: center = Vector2(293,390)
		var shot := root.get_texture().get_image()
		var pos := (clip._view()*center)/clip.size*Vector2(shot.get_size())
		var region := Rect2i(pos-Vector2(144,102),Vector2(288,204))
		shot.get_region(region).save_png("res://tmp/eyes%d.png"%id)
		return
	assert(false)
