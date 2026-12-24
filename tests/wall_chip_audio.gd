extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var sound := preload("res://scripts/game_audio.gd").new()
	sound.settings_enabled = false
	root.add_child(sound)
	sound.set_process(false)
	sound.music_player.stop()
	sound.set_enabled(false)
	var count := AudioServer.bus_count
	sound.play_wall_chip(Vector2.LEFT,45,0,0,1.0)
	sound.play_chip_roll(Vector2.LEFT,45,0,1.0,0.2)
	assert(AudioServer.bus_count == count)
	sound.set_enabled(true)
	sound._prepare_chip_audio()
	var capture := AudioEffectCapture.new()
	capture.buffer_length = 4.0
	AudioServer.add_bus_effect(AudioServer.get_bus_index(sound._chip_bus),capture)
	var rate := int(AudioServer.get_mix_rate())
	var pcm := PackedByteArray()
	var tails := []
	for side in [-1,1]:
		var radius := 45.0 if side < 0 else 120.0
		capture.clear_buffer()
		var start := Time.get_ticks_msec()
		var played := {}
		while Time.get_ticks_msec()-start < 3050:
			var age := (Time.get_ticks_msec()-start)*0.001
			for i in 3:
				for bounce in 3:
					var key := Vector2i(i,bounce)
					if played.has(key) or age < 0.15+0.105*i+[0.0,0.36,0.4896][bounce]: continue
					played[key] = true
					sound.play_wall_chip(Vector2(side*30,12),radius,i,bounce,1.0)
				var roll := (age-0.15-0.105*i-0.9896)/(1.24-i*0.12)
				for tap in 5:
					var key := Vector2i(i,tap+3)
					if played.has(key) or roll < [0.09,0.20,0.34,0.52,0.77][tap]: continue
					played[key] = true
					sound.play_chip_roll(Vector2(side*30,12),radius,i,1.0,roll)
			await process_frame
		assert(played.size() == 24)
		var frames := capture.get_buffer(capture.get_frames_available())
		assert(frames.size() > rate*1.6)
		var energy := Vector2.ZERO
		var tail := 0.0
		var rolling := 0.0
		var offset := pcm.size()
		pcm.resize(offset+4*frames.size())
		for i in frames.size():
			var sample := frames[i]
			if i < rate*0.85: energy += sample*sample
			if i > rate*1.5 and i < rate*2.15: rolling += sample.length_squared()
			if i > rate*2.4: tail += sample.length_squared()
			pcm.encode_s16(offset+i*4,roundi(clampf(sample.x,-1,1)*32767))
			pcm.encode_s16(offset+i*4+2,roundi(clampf(sample.y,-1,1)*32767))
		print("CHIP_AUDIO side=",side," stereo=",energy," tail=",tail)
		assert(rolling > 0.0001)
		assert((energy.x-energy.y)*side < 0.0)
		tails.append(tail)
	assert(tails[1] > tails[0])
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.stereo = true
	clip.mix_rate = rate
	clip.data = pcm
	assert(clip.save_to_wav(ProjectSettings.globalize_path("res://tmp/wall_chips.wav")) == OK)
	sound.set_enabled(false)
	assert(AudioServer.bus_count == count)
	print("CHIP_AUDIO_OK")
	quit()
