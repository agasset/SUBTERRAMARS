extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var sound := preload("res://scripts/game_audio.gd").new()
	sound.settings_enabled = false
	root.add_child(sound)
	sound.set_process(false)
	sound.music_player.stop()
	sound.breathing_enabled = true
	sound.breathing_volume = 1.0
	sound.distress_enabled = true
	sound._breath_rng.seed = 580
	var breath := sound._breath_player
	var capture := AudioEffectCapture.new()
	capture.buffer_length = 9.0
	AudioServer.add_bus_effect(0,capture)
	# Same ambience and same gain in both halves of the comparison.
	for old in [true,false]:
		sound.cave_ambience_player.play()
		await create_timer(0.5).timeout
		if old:
			breath.volume_db = -34.0
			breath.pitch_scale = 0.85
			breath.play()
		else:
			sound._update_cave_breath(0.05,false,false,30.0,1.0)
			assert(breath.playing and breath.volume_db == -51.0 and sound._breath_clock > 5.0)
		await create_timer(3.0).timeout
		sound.cave_ambience_player.stop()
	var samples := capture.get_buffer(capture.get_frames_available())
	AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
	var rate := int(AudioServer.get_mix_rate())
	assert(samples.size() > 6*rate)
	var pcm := PackedByteArray()
	pcm.resize(samples.size()*4)
	for i in samples.size():
		var frame := samples[i]*24.0
		assert(frame.abs().x < 1 and frame.abs().y < 1)
		pcm.encode_s16(i*4,roundi(frame.x*32767))
		pcm.encode_s16(i*4+2,roundi(frame.y*32767))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = rate
	clip.stereo = true
	clip.data = pcm
	assert(clip.save_to_wav(ProjectSettings.globalize_path("res://tmp/cave_breath.wav")) == OK)
	sound._update_cave_breath(0.1,true,true,25.0,1.0)
	assert(breath.volume_db < -49.0)
	sound._update_cave_breath(2.0,true,true,25.0,1.0)
	assert(breath.volume_db > -45.0 and breath.volume_db < -40.0)
	sound._update_cave_breath(3.0,false,false,25.0,1.0)
	assert(breath.volume_db == -51.0)
	breath.stop()
	sound._update_cave_breath(2.0,false,false,25.0,0.05)
	assert(breath.playing and breath.stream == sound._gasp_stream)
	sound.set_breathing_volume(0.0)
	sound._update_cave_breath(3.0,false,false,25.0,0.05)
	assert(not breath.playing)
	await create_timer(0.3).timeout
	print("CAVE_BREATH_OK")
	quit()
