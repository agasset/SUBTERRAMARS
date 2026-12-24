
extends Node

var enabled := true
var dubbing_enabled := true
var voice_volume := 1.0
var breathing_enabled := true
var breathing_volume: float = 1.0
var visor_effects_enabled: bool = true
var heartbeat_enabled := true
var distress_enabled := true
var footstep_volume := 1.0
var settings_enabled := true

const MUSIC_DIRECTORY := "res://assets/audio/music"
const EFFECT_DIRECTORY := "res://assets/audio/effects"
const Interaction := preload("res://scripts/interaction_audio.gd")
var _action_at := -10000
var _nature_in := 4.0
var _nature_rng := RandomNumberGenerator.new()

const MUSIC_PATHS: Array[String] = [
	"res://assets/audio/music/stone_echoes.mp3",
	"res://assets/audio/music/subterranean_pulse.mp3"
]

var music_enabled := true
var title_music_active := false
var music_volume := 0.25
var preferred_output_device := "Default"
var music_index := 0
var music_player: AudioStreamPlayer
var music_tracks: Array[AudioStream] = []

var clips: Dictionary = {}
var voices: Array[AudioStreamPlayer] = []
var cooldowns: Dictionary = {}

var scan_clock := 0.0
var tool_clock := 0.0
var alarm_clock := 0.0
var last_status := ""
var last_light := false
var last_photo := false
var footsteps_distance := 0.0
var _footstep_variant := 0
var _footstep_voices: Array[AudioStreamPlayer] = []

var _breath_player: AudioStreamPlayer
var _breath_clock: float = 0.0
var _breath_effort := 0.0
var _breath_rng := RandomNumberGenerator.new()
var _oxygen_stress: float = 0.0
var _heart_clock: float = 0.0
var _heart_player: AudioStreamPlayer
var _gasp_stream: AudioStreamWAV
var _normal_breath: AudioStream
var cave_ambience_player: AudioStreamPlayer
var water_ambience_player: AudioStreamPlayer
var elevator_player: AudioStreamPlayer
var collapse_player: AudioStreamPlayer
var elevator_fade: Tween
var _chip_bus: StringName
var _chip_reverb: AudioEffectReverb
var _chip_pan: AudioEffectPanner
var _chip_players: Array[AudioStreamPlayer] = []
var wall_audio := preload("res://scripts/oxidized_wall_audio.gd").new()
var gallery_wind := preload("res://scripts/oxidized_gallery_wind.gd").new()


func _ready() -> void:
	var settings := ConfigFile.new()

	if settings.load(_settings_path()) == OK:
		dubbing_enabled = bool(settings.get_value("audio", "dubbing_enabled", true))
		voice_volume = clampf(float(settings.get_value("audio", "voice_volume", 1.0)), 0.0, 1.0)
		breathing_enabled = bool(settings.get_value("audio", "breathing_enabled", true))
		breathing_volume = clampf(float(settings.get_value("audio", "breathing_volume", 1.0)), 0.0, 1.0)
		visor_effects_enabled = bool(settings.get_value("visual", "visor_effects", true))
		heartbeat_enabled = bool(settings.get_value("audio", "heartbeat_enabled", true))
		distress_enabled = bool(settings.get_value("audio", "distress_enabled", true))
		footstep_volume = clampf(float(settings.get_value("audio", "footstep_volume", 1.0)), 0.0, 1.0)
		enabled = bool(
			settings.get_value("audio", "effects_enabled", true)
		)
		music_enabled = bool(
			settings.get_value("audio", "music_enabled", true)
		)
		music_volume = clampf(
			float(settings.get_value("audio", "music_volume", 0.25)),
			0.0,
			1.0
		)
		preferred_output_device = str(settings.get_value("audio", "output_device", "Default"))
		if preferred_output_device in AudioServer.get_output_device_list():
			AudioServer.output_device = preferred_output_device

	_apply_voice_volume()
	music_player = AudioStreamPlayer.new()
	music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(music_player)
	music_player.finished.connect(_next_music_track)

	_load_music_tracks()
	_apply_music_volume()

	if music_enabled or title_music_active:
		_play_music_track()

	for i in range(6):
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)

	for i in range(4):
		var step_voice := AudioStreamPlayer.new()
		step_voice.volume_db = -19.0
		step_voice.stream = load(EFFECT_DIRECTORY.path_join("footstep_cave_%d.wav" % i)) as AudioStream
		add_child(step_voice)
		_footstep_voices.append(step_voice)

	_breath_player = AudioStreamPlayer.new()
	_breath_player.stream = preload("res://assets/audio/effects/helmet_breath.wav")
	add_child(_breath_player)
	_normal_breath = _breath_player.stream
	_gasp_stream = preload("res://assets/audio/effects/helmet_gasp.wav")
	_heart_player = AudioStreamPlayer.new()
	_heart_player.stream = preload("res://assets/audio/effects/helmet_heartbeat.wav")
	add_child(_heart_player)
	cave_ambience_player = _ambience_player("cave_ambience")
	collapse_player = AudioStreamPlayer.new()
	collapse_player.stream = preload("res://assets/audio/effects/tunnel_collapse.wav")
	add_child(collapse_player)
	add_child(wall_audio)
	add_child(gallery_wind)
	water_ambience_player = _ambience_player("water_ambience")

	get_tree().node_added.connect(_node_added)
	for node in get_parent().find_children("*","",true,false):
		_node_added(node)


func _ambience_player(clip_name: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = clip_name
	player.volume_db = -27.0
	add_child(player)

	var custom_path := EFFECT_DIRECTORY.path_join(
		clip_name + ".ogg"
	)

	if not ResourceLoader.exists(custom_path):
		custom_path = EFFECT_DIRECTORY.path_join(
			clip_name + ".wav"
		)

	if ResourceLoader.exists(custom_path):
		var stream: Resource = load(custom_path)

		if stream is AudioStream:
			player.stream = stream.duplicate() as AudioStream
			player.stream.set("loop", true)

	return player


# ============================================================
# MUSIC SYSTEM - WINDOWS EXPORT COMPATIBLE
# ============================================================

func _load_music_tracks() -> void:
	music_tracks.clear()
	music_index = 0

	for path in MUSIC_PATHS:
		if not ResourceLoader.exists(path):
			push_error("Music file not found: " + path)
			continue

		var loaded: Resource = load(path)

		if loaded is AudioStream:
			var track := loaded.duplicate() as AudioStream
			track.set("loop", false)
			music_tracks.append(track)
		else:
			push_error("Invalid music resource: " + path)

	if music_tracks.is_empty():
		push_error("No music tracks loaded!")
	else:
		print(
			"SUBTERRA: MARS - Music tracks loaded: ",
			music_tracks.size()
		)


func _apply_music_volume() -> void:
	if music_player == null:
		return

	music_player.volume_db = (
		linear_to_db(music_volume)
		if music_volume > 0.0
		else -80.0
	)


func _play_music_track() -> void:
	if music_tracks.is_empty():
		return

	if music_player == null:
		return

	if music_index < 0 or music_index >= music_tracks.size():
		music_index = 0

	music_player.stream = music_tracks[music_index]
	music_player.play()


func _next_music_track() -> void:
	if music_tracks.is_empty():
		return

	music_index = (music_index + 1) % music_tracks.size()

	if music_enabled or title_music_active:
		_play_music_track()


func set_music_enabled(value: bool) -> void:
	music_enabled = value
	_refresh_music_playback()
	_save_settings()

func set_title_music_active(value: bool) -> void:
	title_music_active = value
	_refresh_music_playback()

func _refresh_music_playback() -> void:
	if music_player != null:
		if music_enabled or title_music_active:
			if not music_player.playing:
				_play_music_track()
			music_player.stream_paused = false
		else:
			music_player.stream_paused = true

func _apply_voice_volume() -> void:
	var bus := preload("res://scripts/dubbing.gd").ensure_bus()
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(voice_volume,0.0001)))
	AudioServer.set_bus_mute(bus, not dubbing_enabled or voice_volume==0.0)

func set_dubbing_enabled(value: bool) -> void:
	dubbing_enabled = value
	_apply_voice_volume()
	_save_settings()

func set_voice_volume(value: float) -> void:
	voice_volume = clampf(value,0.0,1.0)
	_apply_voice_volume()
	_save_settings()

func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	_apply_music_volume()
	_save_settings()


# ============================================================
# AUDIO SETTINGS
# ============================================================

func _settings_path() -> String:
	return "user://audio_settings.cfg"


func _save_settings() -> void:
	if not settings_enabled:
		return

	var settings := ConfigFile.new()

	settings.set_value(
		"audio",
		"effects_enabled",
		enabled
	)
	settings.set_value(
		"audio",
		"music_enabled",
		music_enabled
	)
	settings.set_value(
		"audio",
		"music_volume",
		music_volume
	)
	settings.set_value("audio", "output_device", preferred_output_device)
	settings.set_value("audio", "dubbing_enabled", dubbing_enabled)
	settings.set_value("audio", "voice_volume", voice_volume)

	settings.set_value("audio", "breathing_enabled", breathing_enabled)
	settings.set_value("audio", "heartbeat_enabled", heartbeat_enabled)
	settings.set_value("audio", "distress_enabled", distress_enabled)
	settings.set_value("audio", "footstep_volume", footstep_volume)
	settings.set_value("audio", "breathing_volume", breathing_volume)
	settings.set_value("visual", "visor_effects", visor_effects_enabled)
	settings.save(_settings_path())

func set_output_device(device: String) -> void:
	if device not in AudioServer.get_output_device_list():
		return
	preferred_output_device = device
	AudioServer.output_device = device
	_save_settings()


func set_enabled(value: bool) -> void:
	enabled = value

	if not enabled:
		collapse_player.stop()
		wall_audio.silence()
		gallery_wind.silence()
		_release_chip_audio()
		for step_voice in _footstep_voices:
			step_voice.stop()
		for voice in voices:
			voice.stop()
		stop_elevator()

	_save_settings()


# ============================================================
# AUDIO EFFECTS
# ============================================================

func _node_added(node: Node) -> void:
	if not (node is BaseButton or node is TabBar or node is Window or node is Slider): return
	if not get_parent().is_ancestor_of(node): return
	if node is BaseButton:
		var callback := _button_sound.bind(node)
		if not node.pressed.is_connected(callback):
			node.pressed.connect(callback)
	elif node is TabBar and not node.tab_clicked.is_connected(_tab_sound):
		node.tab_clicked.connect(_tab_sound)
	elif node is Slider and not node.drag_ended.is_connected(_slider_sound):
		node.drag_ended.connect(_slider_sound)
	elif node is PopupMenu and not node.index_pressed.is_connected(_tab_sound):
		node.index_pressed.connect(_tab_sound)
	elif node is Window and not node is Popup:
		var callback := _window_sound.bind(node)
		if not node.visibility_changed.is_connected(callback):
			node.visibility_changed.connect(callback)

func _button_sound(button: BaseButton) -> void:
	if not is_instance_valid(button): return
	var kind := "key"
	if button.toggle_mode and not button is MenuButton and not button is OptionButton:
		kind = "menu_on" if button.button_pressed else "menu_off"
	_menu_feedback.call_deferred(kind)

func _window_sound(window: Window) -> void:
	_menu_feedback.call_deferred("menu_open" if window.visible else "menu_close")

func _tab_sound(_index: int) -> void:
	_menu_feedback.call_deferred("menu_tab")

func _slider_sound(changed: bool) -> void:
	if changed: play("menu_tick")

func _menu_feedback(kind: String) -> void:
	var now := Time.get_ticks_msec()
	if now - _action_at < 90: return
	if kind == "key" and now - int(cooldowns.get("menu_open",-10000)) < 90: return
	play(kind)

func action(kind: String) -> void:
	_action_at = Time.get_ticks_msec()
	play(kind)

func _clip(kind: String) -> AudioStreamWAV:
	if clips.has(kind):
		return clips[kind]

	var spec: Array = {
		"key": [0.056, 340.0, 115.0],
		"ui": [0.045, 750.0, 1050.0],
		"denied": [0.22, 240.0, 130.0],
		"scan": [0.12, 950.0, 1450.0],
		"echo_metal": [2.4, 645.0, 645.0],
		"prism_low": [0.64, 440.0, 440.0],
		"vent_hiss": [1.65, 310.0, 98.0],
		"vent_blast": [2.8, 118.0, 36.0],
		"vent_bleed": [0.86, 560.0, 160.0],
		"abyss_pulse": [1.32, 132.0, 52.0],
		"abyss_bond": [1.1, 330.0, 660.0],
		"abyss_cure": [0.72, 540.0, 375.0],
		"orbit_shift": [1.15, 88.0, 190.0],
		"orbit_lock": [0.78, 392.0, 392.0],
		"orbit_complete": [1.95, 220.0, 220.0],
		"prism_mid": [0.64, 554.37, 554.37],
		"prism_high": [0.64, 659.25, 659.25],
		"echo_radio": [1.4, 920.0, 330.0],
		"tool": [0.1, 110.0, 65.0],
		"rockfall": [0.18, 180.0, 52.0],
		"footstep": [0.07, 115.0, 78.0],
		"complete": [0.32, 620.0, 1250.0],
		"alarm": [0.45, 550.0, 880.0],
		"photo": [0.09, 1700.0, 250.0],
		"service": [0.18, 360.0, 760.0],
		"light": [0.06, 420.0, 620.0],
		"weapon": [0.16, 1500.0, 250.0],
		"shield": [0.20, 320.0, 1100.0],
		"predator": [0.34, 140.0, 65.0]
	}[kind]

	var count := int(float(spec[0]) * 22050)

	var bytes := PackedByteArray()
	bytes.resize(count * 2)

	var phase := 0.0

	for i in range(count):
		var t := float(i) / count

		var frequency := lerpf(
			float(spec[1]),
			float(spec[2]),
			t
		)

		if kind == "alarm":
			frequency = (
				float(spec[1])
				if t < 0.5
				else float(spec[2])
			)

		phase += TAU * frequency / 22050.0

		var value := (
			sin(phase)
			* sin(PI * t)
			* exp(-t * 2.0)
		)

		if kind=="orbit_shift":
			value=(sin(phase)+0.4*sin(phase*1.012))*sin(PI*t)*0.45
		elif kind=="orbit_lock":
			value=(sin(phase)+0.44*sin(phase*2.99))*minf(1,80*t)*exp(-6*t)
		elif kind=="orbit_complete":
			value=0.0
			for j in 3:
				var onset:=t-j*0.115
				if onset>0:
					value+=sin(phase*(1.0+j*0.5))*minf(1,onset*55)*exp(-4*onset)*(1-t)*0.7
		if kind=="abyss_pulse":
			var beat:=t if t<0.24 else t-0.24
			value=(sin(phase)+0.3*sin(phase*2.02))*minf(beat*100,1)*exp(-beat*10)*(1-t)
		elif kind in ["abyss_bond","abyss_cure"]:
			value=(sin(phase)+0.42*sin(1.5*phase)+0.18*sin(2.01*phase))*sin(PI*t)*exp(-t*1.6)
		if kind.begins_with("vent_"):
			var steam:=sin(i*1.382+sin(i*2.83)*37.0)*0.46+sin(i*0.52+sin(i*0.93)*13.0)*0.31
			var rumble:=sin(phase)+sin(phase*1.08+sin(phase*0.22))*0.5
			var attack:=minf(1.0,t*65.0)*pow(1.0-t,1.6)
			value=attack*(steam*0.66+rumble*0.16)
			if kind=="vent_blast": value=attack*(steam*0.42+rumble*0.58)
			if kind=="vent_bleed": value=attack*(steam*0.35+sin(phase)*0.24)
		if kind.begins_with("prism_"):
			var envelope:=minf(1.0,t*65.0)*exp(-4.5*t)*(1.0-t)
			value=(sin(phase)+0.30*sin(phase*2.01)+0.14*sin(phase*3.97))*envelope
		if kind == "echo_metal":
			var seconds := float(i) / 22050.0
			var hit := fposmod(seconds,0.28) if seconds < 0.84 else seconds-0.56
			if seconds >= 1.65: hit = seconds-1.65 if seconds < 1.93 else seconds-1.93
			value = (sin(phase)+0.4*sin(phase*2.71))*exp(-hit*18.0)*minf(1.0,hit*600.0)
		elif kind == "echo_radio":
			value = (sin(phase)*0.45+sin(i*0.81+sin(i*0.109)*30)*0.3)*sin(PI*t)*absf(sin(17*t))
		elif kind == "key":
			# Short switch snap followed by a damped, lower body resonance.
			var snap := sin(i*1.37) * 0.6 + sin(i*0.81) * 0.4
			value = snap * exp(-t*36.0) + sin(phase) * exp(-t*7.5) * 0.65
			if t > 0.24:
				value += sin((t-0.24)*125.0) * exp(-(t-0.24)*17.0) * 0.32
		if kind == "tool" or kind == "photo":
			value += (
				sin(phase * 7.31)
				* 0.25
				* (1.0 - t)
			)

		bytes.encode_s16(
			i * 2,
			int(clampf(value, -1.0, 1.0) * 15000)
		)

	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = 22050
	clip.data = bytes

	clips[kind] = clip

	return clip


func _effect_clip(kind: String) -> AudioStream:
	if clips.has(kind):
		return clips[kind]

	for extension in ["ogg", "wav"]:
		var custom_path := EFFECT_DIRECTORY.path_join(
			kind + "." + extension
		)

		if ResourceLoader.exists(custom_path):
			var custom: Resource = load(custom_path)

			if custom is AudioStream:
				clips[kind] = custom
				return custom

	if Interaction.LAYERS.has(kind):
		clips[kind] = Interaction.build(kind)
		return clips[kind]
	return _clip(kind)


func _release_chip_audio() -> void:
	if _chip_players.is_empty(): return
	for player in _chip_players:
		player.stop()
		player.queue_free()
	_chip_players.clear()
	var index := AudioServer.get_bus_index(_chip_bus)
	if index > 0: AudioServer.remove_bus(index)

func _exit_tree() -> void:
	_release_chip_audio()

func _prepare_chip_audio() -> void:
	# Isolate the reflections from footsteps, voices and the rest of the mix.
	_chip_bus = "WallChips_%d" % get_instance_id()
	var index := AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(index,_chip_bus)
	_chip_pan = AudioEffectPanner.new()
	_chip_reverb = AudioEffectReverb.new()
	_chip_reverb.dry = 1.0
	_chip_reverb.damping = 0.62
	AudioServer.add_bus_effect(index,_chip_pan)
	AudioServer.add_bus_effect(index,_chip_reverb)
	# Short granular attack with two rapidly damped, inharmonic resonances.
	var rng := RandomNumberGenerator.new()
	rng.seed = 572
	var pcm := PackedByteArray()
	pcm.resize(2*2646)
	var previous := 0.0
	for i in 2646:
		var t := i/22050.0
		var noise := rng.randf_range(-1.0,1.0)
		var tap := (noise-previous*0.52)*exp(-125.0*t)*0.46
		previous = noise
		tap += (0.32*sin(TAU*614.0*t)+0.19*sin(TAU*1537.0*t))*exp(-58.0*t)
		pcm.encode_s16(i*2,roundi(tap*minf(1.0,t*1800.0)*26000.0))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = 22050
	clip.data = pcm
	for i in 6:
		var player := AudioStreamPlayer.new()
		player.bus = _chip_bus
		player.stream = clip if i < 3 else _effect_clip("stone_roll")
		add_child(player)
		_chip_players.append(player)

func play_wall_chip(offset: Vector2, radius: float, fragment: int, bounce: int, visibility: float) -> void:
	if not enabled or visibility <= 0.0: return
	if _chip_players.is_empty(): _prepare_chip_audio()
	var player := _chip_players[fragment]
	player.volume_db = -17.0+_chip_gain(offset,radius,visibility)-fragment*2.0-bounce*6.0
	player.pitch_scale = 0.87+fragment*0.19+bounce*0.07
	player.play()

func play_chip_roll(offset: Vector2, radius: float, fragment: int, visibility: float, progress: float) -> void:
	if not enabled or visibility <= 0.0: return
	if _chip_players.is_empty(): _prepare_chip_audio()
	var player := _chip_players[fragment+3]
	player.volume_db = -26.0+_chip_gain(offset,radius,visibility)-fragment*1.5-progress*10.0
	player.pitch_scale = 0.95+fragment*0.17-progress*0.21
	player.play()

func _chip_gain(offset: Vector2, radius: float, visibility: float) -> float:
	var space := smoothstep(45.0,120.0,radius)
	_chip_reverb.room_size = lerpf(0.28,0.83,space)
	_chip_reverb.wet = lerpf(0.12,0.34,space)
	_chip_reverb.predelay_msec = lerpf(9.0,42.0,space)
	_chip_pan.pan = clampf(offset.x/maxf(12.0,offset.length()),-1.0,1.0)*0.84
	var gain := visibility/sqrt(1.0+offset.length_squared()/2500.0)
	return linear_to_db(gain)

func play_tunnel_collapse(distance: float) -> void:
	if not enabled: return
	# Keep the initial blockage distinct from repeated tool hits during clearing.
	collapse_player.volume_db = lerpf(-15.0,-24.0,smoothstep(0.0,95.0,distance))
	collapse_player.play()

func play(kind: String, attenuation_db := 0.0) -> void:
	if not enabled or voices.is_empty():
		return

	var now := Time.get_ticks_msec()

	if now - int(cooldowns.get(kind, -10000)) < 100:
		return

	cooldowns[kind] = now

	for voice in voices:
		if not voice.playing:
			voice.stream = _effect_clip(kind)

			voice.volume_db = (
				-14.0 if kind == "alarm"
				else -24.0 if kind in ["ui","key"] or kind.begins_with("menu_")
				else -28.0 if kind == "footstep"
				else -19.0
			) + attenuation_db

			voice.play()
			break

func start_elevator() -> void:
	if not enabled:
		return
	if not is_instance_valid(elevator_player):
		elevator_player = AudioStreamPlayer.new()
		elevator_player.stream = _elevator_motor_loop()
		add_child(elevator_player)
	stop_elevator()
	elevator_player.volume_db = -48.0
	elevator_player.play()
	elevator_fade = create_tween().bind_node(elevator_player)
	elevator_fade.tween_property(elevator_player, "volume_db", -20.0, 0.28)

func brake_elevator() -> void:
	if not is_instance_valid(elevator_player) or not elevator_player.playing:
		return
	if elevator_fade and elevator_fade.is_valid():
		elevator_fade.kill()
	elevator_fade = create_tween().bind_node(elevator_player)
	elevator_fade.tween_property(elevator_player, "volume_db", -48.0, 0.65)

func stop_elevator() -> void:
	if elevator_fade and elevator_fade.is_valid():
		elevator_fade.kill()
	if is_instance_valid(elevator_player):
		elevator_player.stop()

func _elevator_motor_loop() -> AudioStreamWAV:
	const RATE := 22050
	var samples := PackedByteArray()
	samples.resize(RATE * 2)
	for frame in range(RATE):
		var phase := TAU * float(frame) / RATE
		var vibration := 0.78 + 0.22 * sin(phase * 7.0)
		var motor := 0.58 * sin(phase * 54.0) + 0.23 * sin(phase * 108.0 + 0.35 * sin(phase * 7.0))
		var guides := 0.12 * sin(phase * 329.0) * pow(0.5 + 0.5 * cos(phase * 9.0), 4.0)
		samples.encode_s16(frame * 2, int((motor * vibration + guides) * 25000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = samples
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = RATE
	return stream


# ============================================================
# CAVE AMBIENCE
# ============================================================

func _update_cave_ambience(game) -> void:
	var room := -1
	var wet := false

	if not game.surface_mode:
		room = int(game.current_cave_id)

		if room >= 0 and room < game.world.get("caves", []).size():
			for detail in game._room_surface_details(game.world.caves[room]):
				if int(detail.get("kind", -1)) == 3:
					wet = true
					break

	_sync_ambience(cave_ambience_player, enabled and room >= 0)
	_sync_ambience(water_ambience_player, enabled and wet)


func _sync_ambience(player: AudioStreamPlayer, should_play: bool) -> void:
	if not is_instance_valid(player) or player.stream == null:
		return
	if should_play and not player.playing:
		player.play()
	elif not should_play and player.playing:
		player.stop()


# ============================================================
# GAME AUDIO EVENTS
# ============================================================

func _update_cave_breath(delta: float, moving: bool, running: bool, fatigue: float, oxygen_ratio: float) -> void:
	# Stamina can stay at 30% while resting. Use current effort for the cadence.
	var tired := 1.0-smoothstep(10.0,65.0,fatigue)
	var effort := 0.0
	if moving: effort = (0.65 if running else 0.13)+tired*(0.2 if running else 0.12)
	if distress_enabled:
		effort = maxf(effort,1.0-smoothstep(0.06,0.28,oxygen_ratio))
	var rate := 0.72 if effort > _breath_effort else 0.32
	_breath_effort = move_toward(_breath_effort,effort,delta*rate)
	if not breathing_enabled or breathing_volume <= 0.0:
		_breath_player.stop()
		return
	var critical := distress_enabled and oxygen_ratio < 0.10
	var cadence := lerpf(5.8,2.4,_breath_effort)
	# Balance against the quieter cave recording and keep its dynamics intact.
	_breath_player.volume_db = lerpf(-51.0,-40.0,_breath_effort)+linear_to_db(breathing_volume)
	_breath_clock = minf(_breath_clock-delta,0.6 if critical and _breath_player.stream != _gasp_stream else cadence*1.12)
	if _breath_clock <= 0.0 and not _breath_player.playing:
		_breath_player.stream = _gasp_stream if critical else _normal_breath
		_breath_player.pitch_scale = lerpf(0.94,1.08,_breath_effort)*_breath_rng.randf_range(0.98,1.02)
		_breath_player.play()
		_breath_clock = cadence*_breath_rng.randf_range(0.88,1.12)

func _nature_tick(game, delta: float) -> void:
	_nature_in -= delta
	if _nature_in > 0: return
	_nature_in = 0.65
	var room: int = game.current_cave_id
	if room < 0 or game._cave_at_position(game.unit_position) != room: return
	var nearest := 185.0
	var kind := ""
	if game._flora_is_visible_in_room(room):
		var distance: float = game.unit_position.distance_to(game.flora_sites[room])
		if distance < nearest:
			kind = "leaves"
			nearest = distance
	if game.fauna_sites.has(room) and not game.world.get("predators_v1",{}).has(room) and game._fauna_is_visible_in_room(room):
		var distance: float = game.unit_position.distance_to(game._fauna_position(room))
		if distance < nearest:
			kind = "chirp"
			nearest = distance
	if not kind.is_empty():
		play(kind,-10.0 - 12.0*nearest/185.0)
		_nature_in = _nature_rng.randf_range(9.0,18.0)

func _process(delta: float) -> void:
	var game = get_parent()

	if not is_instance_valid(game.status_label):
		return

	_update_cave_ambience(game)
	if collapse_player.playing and (game.rockfall_corridor_id < 0 or game.surface_mode or game._shaft_transition_active or is_instance_valid(game.title_screen)):
		collapse_player.stop()
	var exploring: bool = not game.surface_mode and game.health > 0.0 and not is_instance_valid(game.title_screen) and not game._shaft_transition_active
	var breathe: bool = enabled and exploring
	var cave_mix: bool = (breathe and game._p81_enabled and not game._helmet_view_active
		and not game.world.is_empty() and not game._procedural_gallery_test
		and not (is_instance_valid(game._p81_preview) and game._p81_preview.helmet_mode))
	if breathe:
		var oxygen_ratio: float = 1.0 if game.oxygen_cartridges>0 else clampf(float(game.oxygen_seconds) / maxf(float(game.call("_oxygen_capacity")), 0.01), 0.0, 1.0)
		var target_stress: float = (1.0 - smoothstep(0.0, 0.75, oxygen_ratio)) if distress_enabled else 0.0
		_oxygen_stress = move_toward(_oxygen_stress, target_stress, delta * 0.65)
		if cave_mix:
			_update_cave_breath(delta,game.moving,game.moving and game._running_now(),game.fatigue,oxygen_ratio)
		else:
			_breath_effort = 0.0
			var exertion: float = 1.0 - clampf(float(game.fatigue) / 100.0, 0.0, 1.0)
			if game.moving and game._running_now(): exertion = maxf(exertion, 0.65)
			var strain: float = clampf(exertion + _oxygen_stress * (1.0 - exertion * 0.45), 0.0, 1.0)
			_breath_clock -= delta
			if not breathing_enabled or breathing_volume <= 0.0:
				_breath_player.stop()
			elif _breath_clock <= 0.0 and not _breath_player.playing:
				_breath_player.stream = _gasp_stream if distress_enabled and oxygen_ratio < 0.10 else _normal_breath
				_breath_player.volume_db = lerpf(-34.0, -14.0, strain) + linear_to_db(maxf(breathing_volume, 0.001))
				_breath_player.pitch_scale = lerpf(0.85, 1.45, strain) * randf_range(0.94, 1.06)
				_breath_player.play()
				_breath_clock = lerpf(4.0, 1.0, strain) * randf_range(0.88, 1.12)
		if heartbeat_enabled and oxygen_ratio < 0.15:
			_heart_clock -= delta
			if _heart_clock <= 0.0 and not _heart_player.playing:
				_heart_player.volume_db = lerpf(-21.0, -31.0, oxygen_ratio / 0.15)
				_heart_player.play()
				_heart_clock = lerpf(0.48, 0.85, oxygen_ratio / 0.15)
		else:
			_heart_clock = 0.0
			_heart_player.stop()
	else:
		_breath_player.stop()
		_heart_player.stop()
		_breath_clock = 0.0
		_breath_effort = 0.0
		_heart_clock = 0.0
		_oxygen_stress = 0.0
	for ambience in [cave_ambience_player, water_ambience_player]:
		if is_instance_valid(ambience):
			ambience.volume_db = -27.0 if cave_mix else -27.0 - 8.0 * smoothstep(0.8, 1.0, _oxygen_stress)


	if game.flashlight_on != last_light:
		last_light = game.flashlight_on
		if Time.get_ticks_msec() - int(cooldowns.get("battery",-10000)) > 200:
			play("light")

	if game.taking_field_photo and not last_photo:
		play("photo")

	last_photo = game.taking_field_photo

	scan_clock -= delta
	tool_clock -= delta
	alarm_clock -= delta

	if game.bio_scan_room >= 0 and scan_clock <= 0:
		play("scan")
		scan_clock = 0.55

	if game.mining_cave >= 0 and tool_clock <= 0:
		play("tool")
		tool_clock = 0.55

	elif game.rockfall_clear_remaining > 0 and tool_clock <= 0:
		play("rockfall")
		tool_clock = 0.55

	if (
		not game.surface_mode
		and alarm_clock <= 0
		and (
			game.health <= 15.0
			or game.suit_integrity <= 10.0
			or game._low_charge_alarm(game.STRIP_OXYGEN_SLOT)
			or (game.flashlight_on and game._low_charge_alarm(5))
		)
	):
		play("alarm")
		alarm_clock = 6.0

	var busy: bool = not exploring or alarm_clock > 0.0 or game.mining_cave >= 0 or game.bio_scan_room >= 0 or game.rockfall_clear_remaining > 0
	var quiet: bool = not enabled or busy
	wall_audio.tick(game,delta,busy or game.manually_paused or game.inventory_window.visible,enabled)
	gallery_wind.tick(game,delta,quiet)
	if cave_mix and not quiet and game._p81_active() and not game.manually_paused and not game.taking_field_photo and not game.inventory_window.visible:
		_nature_tick(game,delta)
	var status: String = game.status_label.text

	if status != last_status:
		last_status = status
		if Time.get_ticks_msec() - _action_at < 200: return

		if status.contains("ESCANEIG 100%") or status.begins_with("+"):
			play("complete")

		elif (
			status.contains("RECOLLIDA")
			or status.contains("REPARADA")
			or status.contains("REPARAT")
			or status.contains("REPOSAT")
			or status.contains("BALISA INSTAL")
			or status.contains("BALISA DESPLEGADA")
			or status.contains("OXIGEN RE")
		):
			play("service")

# Called only for validated physical movement, never for teleports or blocked paths.
func walk_distance(distance: float) -> void:
	if not enabled or distance <= 0.0 or _footstep_voices.is_empty():
		return
	footsteps_distance += distance
	if footsteps_distance < 46.0:
		return
	footsteps_distance = fmod(footsteps_distance, 46.0)
	var voice := _footstep_voices[_footstep_variant]
	_footstep_variant = (_footstep_variant + 1) % _footstep_voices.size()
	voice.play()

func set_helmet_audio(value: bool, key: String) -> void:
	match key:
		"breathing":
			breathing_enabled = value
			if not value: _breath_player.stop()
		"heartbeat":
			heartbeat_enabled = value
			if not value: _heart_player.stop()
		"distress":
			distress_enabled = value
			if not value:
				_oxygen_stress = 0.0
				_breath_player.stop()
	_save_settings()

func set_footstep_volume(value: float) -> void:
	footstep_volume = clampf(value, 0.0, 1.0)
	if footstep_volume <= 0.0:
		for voice in _footstep_voices: voice.stop()
	_save_settings()

func play_movement_step(running: bool) -> void:
	if not enabled or footstep_volume <= 0.0 or _footstep_voices.is_empty(): return
	var voice := _footstep_voices[_footstep_variant]
	_footstep_variant = (_footstep_variant + 1) % _footstep_voices.size()
	voice.volume_db = (-25.0 if running else -29.0) + linear_to_db(footstep_volume) + randf_range(-1.5, 1.0)
	voice.pitch_scale = randf_range(0.96, 1.04)
	voice.play()

func set_breathing_volume(value: float) -> void:
	breathing_volume = clampf(value, 0.0, 1.0)
	if is_instance_valid(_breath_player): _breath_player.stop()
	_save_settings()

func set_visor_effects(value: bool) -> void:
	visor_effects_enabled = value
	_save_settings()
