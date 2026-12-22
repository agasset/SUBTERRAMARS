extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var sound := preload("res://scripts/game_audio.gd").new()
	sound.settings_enabled = false
	root.add_child(sound)
	sound.set_process(false)
	sound.music_player.stop()
	sound.set_enabled(true)
	var wind := sound.gallery_wind
	assert(wind.mouth_gain(46,0.65) == 0.0)
	assert(wind.mouth_gain(0,0.65) > wind.mouth_gain(0,4))
	var count := AudioServer.bus_count
	var capture := AudioEffectCapture.new()
	capture.buffer_length = 9.0
	wind.mix_wind(Vector2(0.01,0.74),0.5)
	AudioServer.add_bus_effect(AudioServer.get_bus_index(wind.bus),capture)
	var start := Time.get_ticks_msec()
	var previous := start
	var heard := false
	while previous-start < 7200:
		await process_frame
		var now := Time.get_ticks_msec()
		var time := (now-start)*0.001
		var dx := 44.0-time*14.0
		var level := wind.mouth_gain(absf(dx),time-2.65)
		if dx < 0: level = maxf(0.28,level)
		wind.mix_wind(Vector2(level,0.74*clampf(dx/9.0,-1.0,1.0)),(now-previous)*0.001)
		if not heard and time >= 2.85:
			wind.resonate(0.06,22.0)
			assert(not wind._mineral.playing)
			wind.resonate(0.85,22.0)
			assert(wind._mineral.playing and wind._mineral.bus == wind.bus)
			var pitch := wind._mineral.pitch_scale
			wind.resonate(1.0,40.0)
			assert(wind._mineral.pitch_scale == pitch)
			heard = true
		previous = now
	assert(heard and not wind._mineral.playing)
	var samples := capture.get_buffer(capture.get_frames_available())
	var rate := int(AudioServer.get_mix_rate())
	print("WIND_FRAMES ",samples.size()," rate=",rate," playing=",wind.playing)
	assert(samples.size() > rate*6)
	var pcm := PackedByteArray()
	pcm.resize(samples.size()*4)
	var bins: Array[Vector2] = []
	bins.resize(8)
	bins.fill(Vector2.ZERO)
	for i in samples.size():
		var frame := samples[i]
		bins[mini(7,floori(float(i)/rate))] += frame*frame
		frame *= 1.0-smoothstep(samples.size()-rate*0.25,samples.size(),i)
		pcm.encode_s16(4*i,roundi(clampf(frame.x,-1,1)*32767))
		pcm.encode_s16(4*i+2,roundi(clampf(frame.y,-1,1)*32767))
	print("WIND_STEREO ",bins)
	assert(bins[1].y > bins[1].x and bins[4].x > bins[4].y)
	assert(bins[3].length() > bins[0].length()*4 and bins[3].length() > bins[5].length())
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = rate
	clip.stereo = true
	clip.data = pcm
	assert(clip.save_to_wav(ProjectSettings.globalize_path("res://tmp/crystal_wind.wav")) == OK)
	wind.resonate(1.0,18.0)
	assert(wind._mineral.playing)
	sound.set_enabled(false)
	assert(not wind.playing and not wind._mineral.playing and AudioServer.bus_count == count)
	# Allow the mixer to retire the looping playback before closing the driver.
	await create_timer(0.25).timeout
	print("WIND_AUDIO_OK")
	quit()
