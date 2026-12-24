extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var button := Button.new()
	root.add_child(button)
	var sound := preload("res://scripts/game_audio.gd").new()
	sound.settings_enabled = false
	root.add_child(sound)
	sound.set_process(false)
	sound.music_player.stop()
	var toggle := CheckButton.new()
	root.add_child(toggle)
	var slider := HSlider.new()
	root.add_child(slider)
	var tabs := TabBar.new()
	root.add_child(tabs)
	var dialog := Window.new()
	dialog.hide()
	root.add_child(dialog)
	sound.set_enabled(true)
	slider.value = 25
	toggle.button_pressed = true
	await process_frame
	assert(not sound.cooldowns.has("menu_tick") and not sound.cooldowns.has("menu_on"))
	var capture := AudioEffectCapture.new()
	capture.buffer_length = 12.0
	AudioServer.add_bus_effect(0,capture)
	await create_timer(.2).timeout
	for kind in ["menu_open","key","menu_tab","menu_on","menu_off","menu_tick","menu_close",
			"battery","pulse_cell","repair","oxygen","medkit","research","unlock","fabricate",
			"beacon","sample","flora_scan","fauna_scan","leaves","chirp"]:
		match kind:
			"menu_open": dialog.show()
			"key": button.pressed.emit()
			"menu_tab": tabs.tab_clicked.emit(0)
			"menu_on","menu_off":
				toggle.button_pressed = kind == "menu_on"
				toggle.pressed.emit()
			"menu_tick": slider.drag_ended.emit(true)
			"menu_close": dialog.hide()
			"leaves","chirp": sound.play(kind,-10.0)
			_:
				button.pressed.emit()
				sound.action(kind)
		await process_frame
		await process_frame
		assert(sound.cooldowns.has(kind),kind)
		if kind == "battery":
			assert(sound.cooldowns.key < sound.cooldowns.battery)
		await create_timer(sound._effect_clip(kind).get_length()+.19).timeout
	var frames := capture.get_buffer(capture.get_frames_available())
	AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
	var pcm := PackedByteArray()
	pcm.resize(frames.size()*2)
	var peak := 0.0
	for i in frames.size():
		peak = maxf(peak,absf(frames[i].x))
		pcm.encode_s16(i*2,roundi(clampf(frames[i].x*6.0,-1,1)*32767))
	assert(peak > .01 and peak*6.0 < 1)
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = int(AudioServer.get_mix_rate())
	clip.data = pcm
	assert(clip.save_to_wav(ProjectSettings.globalize_path("res://tmp/interaction_audio.wav")) == OK)
	capture.clear_buffer()
	AudioServer.add_bus_effect(0,capture)
	await create_timer(.12).timeout
	var start := Time.get_ticks_usec()
	sound.play("lamp_arc",-5.0)
	print("ARC_FIRST_US ",Time.get_ticks_usec()-start)
	await create_timer(.37).timeout
	start = Time.get_ticks_usec()
	sound.play("lamp_arc",-9.0)
	print("ARC_CACHED_US ",Time.get_ticks_usec()-start)
	await create_timer(.35).timeout
	frames = capture.get_buffer(capture.get_frames_available())
	AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
	var peaks := Vector2.ZERO
	pcm.resize(frames.size()*2)
	for i in frames.size():
		var half := 0 if i < clip.mix_rate*.35 else 1
		peaks[half] = maxf(peaks[half],absf(frames[i].x))
		pcm.encode_s16(i*2,roundi(clampf(frames[i].x*10.0,-1,1)*32767))
	assert(peaks.x > peaks.y and peaks.y > .001 and peaks.x < .1)
	clip.data = pcm
	assert(clip.save_to_wav(ProjectSettings.globalize_path("res://tmp/lamp_arc.wav")) == OK)
	print("ARC_AUDIO_OK peaks=",peaks)
	sound.set_enabled(false)
	sound.cooldowns.clear()
	button.pressed.emit()
	sound.action("repair")
	await process_frame
	assert(sound.cooldowns.is_empty())
	await create_timer(.25).timeout
	print("INTERACTION_AUDIO_OK peak=",peak," seconds=",clip.get_length())
	quit()
