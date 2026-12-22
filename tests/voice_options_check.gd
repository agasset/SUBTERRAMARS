extends SceneTree

const Dub := preload("res://scripts/dubbing.gd")
const Audio := preload("res://scripts/game_audio.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	if not OS.get_user_data_dir().replace("\\","/").contains("/tmp/voiceoptions"):
		quit(2)
		return
	var game := preload("res://scripts/organism_preview.gd").PreviewGame.new()
	game._isolated_campaign_preview = true
	root.add_child(game)
	game.set_process(false)
	var sound = game.game_audio
	sound.settings_enabled = true
	sound.set_enabled(false)
	sound.set_music_volume(0.24)
	sound.set_music_enabled(false)
	root.mode = Window.MODE_WINDOWED
	root.content_scale_size = Vector2i.ZERO
	root.size = Vector2i(1280,720)
	await process_frame
	await process_frame
	game.map_options_window.popup_centered()
	await process_frame
	var toggle: CheckButton = game.map_options_window.find_child("DubbingEnabled",true,false)
	var slider: HSlider = game.map_options_window.find_child("VoiceVolume",true,false)
	var sample: Button = game.map_options_window.find_child("VoiceSample",true,false)
	toggle.button_pressed = true
	slider.value = 0
	assert(sample.disabled)
	var bus := Dub.ensure_bus()
	assert(AudioServer.is_bus_mute(bus) and game._dubbing_language().is_empty())
	slider.value = 43
	assert(not AudioServer.is_bus_mute(bus) and not game._dubbing_language().is_empty())
	assert(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(bus)),0.43))
	assert(not sound.enabled and not sound.music_enabled and is_equal_approx(sound.music_volume,0.24))
	var earth := preload("res://scripts/earth_transmission.gd").new()
	earth.key = 1
	earth.bound_id = "CREW_02"
	earth.dub.language = game._dubbing_language()
	earth.audio_enabled = false
	earth.theme = game.menu_theme
	root.add_child(earth)
	earth._process(0.1)
	assert(earth.dub.active() and not earth.voice.playing)
	earth._finish()
	earth.queue_free()
	assert(not sample.disabled)
	sample.pressed.emit()
	var preview := sample.get_child(0) as AudioStreamPlayer
	assert(preview.playing and preview.bus==Dub.BUS)
	slider.value = 68
	assert(preview.playing and is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(bus)),0.68))
	slider.value = 43
	sample.pressed.emit()
	assert(not preview.playing)
	slider.grab_focus()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	print("OPTIONS VIEW ",root.size," DIALOG ",game.map_options_window.size)
	assert(game.map_options_window.size.y<=root.size.y)
	root.get_texture().get_image().save_png("res://tmp/base_route_voice_options.png")
	sample.pressed.emit()
	toggle.button_pressed = false
	assert(sample.disabled and not preview.playing)
	sound.set_enabled(true)
	assert(AudioServer.is_bus_mute(bus) and game._dubbing_language().is_empty())
	var reload_audio := Audio.new()
	root.add_child(reload_audio)
	assert(not reload_audio.dubbing_enabled and reload_audio.enabled)
	assert(is_equal_approx(reload_audio.voice_volume,0.43))
	assert(not reload_audio.music_enabled and is_equal_approx(reload_audio.music_volume,0.24))
	toggle.button_pressed = true
	assert(not AudioServer.is_bus_mute(bus) and is_equal_approx(sound.voice_volume,0.43))
	sample.pressed.emit()
	assert(preview.playing)
	game.map_options_window.hide()
	assert(not preview.playing)
	game.queue_free()
	reload_audio.queue_free()
	await create_timer(0.4).timeout
	print("VOICE OPTIONS OK")
	quit()
