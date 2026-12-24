extends SceneTree
const OUT:="res://docs/ambient_721/"
func _initialize():
	run.call_deferred()

func run():
	var wind:=preload("res://scripts/oxidized_gallery_wind.gd").new()
	var wall:=preload("res://scripts/oxidized_wall_audio.gd").new()
	root.add_child(wind)
	root.add_child(wall)
	var buses:=AudioServer.bus_count
	var capture:=AudioEffectCapture.new()
	capture.buffer_length=6
	AudioServer.add_bus_effect(0,capture)
	var rate:=int(AudioServer.get_mix_rate())
	for profile in [1,10,7,4,13,16,19,20]:
		wind.set_profile(profile)
		wall.set_profile(profile)
		capture.clear_buffer()
		wind.mix_wind(Vector2(0.68,-0.36),0.4)
		await create_timer(0.55).timeout
		wall.play_rock(Vector2(-28,12),72,false,1)
		await create_timer(1.05).timeout
		wind.mix_wind(Vector2(0.38,0.42),0.6)
		wall.play_rock(Vector2(42,-3),93,true,1)
		await create_timer(1.9).timeout
		wind.silence()
		wall.silence()
		assert(AudioServer.bus_count==buses)
		var frames:=capture.get_buffer(capture.get_frames_available())
		var peak:=0.0
		var pcm:=PackedByteArray()
		pcm.resize(4*frames.size())
		for i in frames.size():
			peak=maxf(peak,frames[i].abs()[frames[i].abs().max_axis_index()])
			for side in 2:
				pcm.encode_s16(i*4+2*side,roundi(clampf(frames[i][side],-1,1)*32767))
		print("MIX ",profile," peak ",peak," frames ",frames.size())
		assert(peak>0.001 and peak<1 and frames.size()>rate*3)
		var clip:=AudioStreamWAV.new()
		clip.format=AudioStreamWAV.FORMAT_16_BITS
		clip.mix_rate=rate
		clip.stereo=true
		clip.data=pcm
		assert(clip.save_to_wav(ProjectSettings.globalize_path(OUT+str(profile)+".wav"))==OK)
	AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
	# Flush the final mix buffer before freeing the looping wind player.
	wind.stream=null
	wall.stream=null
	await create_timer(0.35).timeout
	wind.queue_free()
	wall.queue_free()
	await process_frame
	await process_frame
	print("MIX OK")
	quit()
