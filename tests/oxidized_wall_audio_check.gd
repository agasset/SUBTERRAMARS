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
	var walls := sound.wall_audio
	var count := AudioServer.bus_count
	var rate := int(AudioServer.get_mix_rate())
	var pcm := PackedByteArray()
	var tails := []
	for distant in [false,true]:
		var side := 1 if distant else -1
		walls.play_rock(Vector2(32*side,10),110.0 if distant else 58.0,distant,1.0)
		var capture := AudioEffectCapture.new()
		capture.buffer_length = 4.0
		AudioServer.add_bus_effect(AudioServer.get_bus_index(walls._bus_name),capture)
		await create_timer(3.0 if distant else 2.0).timeout
		var samples := capture.get_buffer(capture.get_frames_available())
		assert(samples.size() > rate)
		var energy := Vector2.ZERO
		var tail := 0.0
		var offset := pcm.size()
		pcm.resize(offset+4*samples.size())
		for i in samples.size():
			var frame := samples[i]
			if i < 0.32*rate: energy += frame*frame
			if i > rate: tail += frame.length_squared()
			pcm.encode_s16(offset+4*i,roundi(clampf(frame.x,-1,1)*32767))
			pcm.encode_s16(offset+4*i+2,roundi(clampf(frame.y,-1,1)*32767))
		print("WALL_AUDIO distant=",distant," stereo=",energy," tail=",tail)
		assert((energy.y-energy.x)*side > 0.0)
		tails.append(tail)
		sound.set_enabled(false)
		assert(AudioServer.bus_count == count and not walls.playing)
		sound.set_enabled(true)
	assert(tails[1] > tails[0])
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = rate
	clip.stereo = true
	clip.data = pcm
	assert(clip.save_to_wav(ProjectSettings.globalize_path("res://tmp/oxidized_wall_audio.wav")) == OK)
	print("WALL_AUDIO_OK")
	quit()
