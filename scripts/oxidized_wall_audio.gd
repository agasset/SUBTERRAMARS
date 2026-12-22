extends AudioStreamPlayer

var _pan := AudioEffectPanner.new()
var _delay := AudioEffectDelay.new()
var _verb := AudioEffectReverb.new()
var _creak: AudioStreamWAV
var _rumble: AudioStreamWAV
var _bus_name: StringName
var _wait := 0.0
var _level_key := 0
var _event := 0
var _tail := 0.0

func _ready() -> void:
	_bus_name = "OxidizedWalls_%d" % get_instance_id()
	_creak = _rock_sound(false)
	_rumble = _rock_sound(true)

func _rock_sound(distant: bool) -> AudioStreamWAV:
	# Irregular slips under tension excite a pair of damped rock resonances.
	var rng := RandomNumberGenerator.new()
	rng.seed = 734 if distant else 173
	var rate := 16000
	var frames := 14400 if distant else 10560
	var data := PackedByteArray()
	data.resize(frames*2)
	var next := 0
	var pressure := 0.0
	var low := 0.0
	var body := Vector2.ZERO
	var edge := Vector2.ZERO
	var peak := 0.001
	var samples := PackedFloat32Array()
	samples.resize(frames)
	for i in frames:
		var t := float(i)/frames
		if i >= next and t < 0.72:
			pressure = rng.randf_range(0.35,1.0)*(1.0-t if distant else 0.4+0.6*t)
			next += rng.randi_range(1000,3100) if distant else rng.randi_range(130,1150)
		pressure *= 0.998 if distant else 0.989
		var grit := pressure*rng.randf_range(-1.0,1.0)
		low += (grit-low)*(0.09 if distant else 0.46)
		body = body.rotated(TAU*(97.0 if distant else 218.0-57.0*t)/rate)*0.989
		edge = edge.rotated(TAU*(176.0 if distant else 541.0+89.0*t)/rate)*0.976
		body.x += low
		edge.x += low
		samples[i] = (body.y+0.58*edge.y+low*1.6)*smoothstep(0.0,0.008,t)*(1.0-smoothstep(0.78,1.0,t))
		peak = maxf(peak,absf(samples[i]))
	for i in frames: data.encode_s16(i*2,roundi(samples[i]*29000.0/peak))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = rate
	clip.data = data
	return clip

func _exit_tree() -> void:
	silence()

func silence() -> void:
	if _tail <= 0.0: return
	stop()
	_tail = 0.0
	var index := AudioServer.get_bus_index(_bus_name)
	if index > 0: AudioServer.remove_bus(index)

func play_rock(offset: Vector2, radius: float, distant: bool, pitch: float) -> void:
	var space := smoothstep(45.0,120.0,radius)
	_pan.pan = clampf(offset.x/maxf(12.0,offset.length()),-1.0,1.0)*(0.57 if distant else 0.81)
	_delay.tap1_active = distant
	_delay.tap2_active = distant
	_delay.tap1_delay_ms = lerpf(175.0,330.0,space)
	_delay.tap2_delay_ms = _delay.tap1_delay_ms*1.78
	_delay.tap1_level_db = -7.0
	_delay.tap2_level_db = -13.0
	_delay.tap1_pan = -_pan.pan*0.8
	_delay.tap2_pan = _pan.pan*0.55
	_verb.room_size = lerpf(0.38,0.77,space)+(0.12 if distant else 0.0)
	_verb.damping = 0.73
	_verb.wet = (0.32 if distant else 0.11)+space*0.09
	_verb.dry = 0.84 if distant else 1.0
	if AudioServer.get_bus_index(_bus_name) < 0:
		var index := AudioServer.bus_count
		AudioServer.add_bus()
		AudioServer.set_bus_name(index,_bus_name)
		for effect in [_pan,_delay,_verb]: AudioServer.add_bus_effect(index,effect)
		bus = _bus_name
	stream = _rumble if distant else _creak
	pitch_scale = pitch
	volume_db = (-31.0 if distant else -24.0)-6.0*smoothstep(12.0,115.0,offset.length())
	_tail = 3.6
	play()

func tick(game, delta: float, quiet: bool) -> void:
	if quiet or not game._p81_active() or game._biome_at_depth(game.current_level) != 1 or game.taking_field_photo or game._wall_editor_active:
		silence()
		return
	var preview = game._p81_preview
	var room: int = game.current_cave_id
	if not is_instance_valid(preview) or preview.helmet_mode or preview.diagnostic or not preview.formations_active or room < 0 or room >= game.world.caves.size():
		silence()
		return
	var key := hash([game.world.seed,game.current_level,"wall_audio"])
	if key != _level_key:
		silence()
		_level_key = key
		_event = 0
		_wait = 8.0+posmod(key,90)*0.1
	if _tail > 0.0:
		if delta >= _tail: silence()
		else: _tail -= delta
	_wait -= delta
	if _wait > 0.0: return
	var bits := hash([key,room,_event])
	var distant := (_event+key)%2 == 0
	_event += 1
	_wait = 19.0+posmod(bits,221)*0.1
	var sources := PackedVector2Array()
	if distant:
		for corridor in game.world.corridors:
			if corridor.a == room: sources.append(corridor.exit_a)
			elif corridor.b == room: sources.append(corridor.exit_b)
	else:
		for site in preview.wall_chip_sites.get(room,PackedVector3Array()):
			sources.append(Vector2(site.x,site.z))
	if sources.is_empty(): return
	var offset: Vector2 = sources[posmod(bits >> 8,sources.size())]-game.unit_position
	play_rock(offset,game.world.caves[room].radius,distant,0.84+posmod(bits >> 16,33)*0.01)
