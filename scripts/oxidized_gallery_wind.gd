extends AudioStreamPlayer

var _pan := AudioEffectPanner.new()
var _bus_name: StringName
var _level := 0.0
var _target := Vector2.ZERO
var _sample_in := 0.0
var _mineral := AudioStreamPlayer.new()
var _ring_wait := 0.0
var _profile := 1
# Six octave bands from sub-bass to air. Keep the unfiltered original for oxide.
const WIND_EQ := {
	4: [-5,-4,-1,2,4,0], # crystal whistle
	7: [-3,1,-2,3,1,3], # ice
	10: [-3,-1,2,-2,-4,-6], # damp moss
	13: [2,0,-3,-1,3,5], # vents
	16: [0,3,-2,-5,-7,-9], # membranes
	19: [3,-2,2,-3,-5,-8], # threshold
	20: [4,2,-5,-1,2,-6], # core
}

func set_profile(id: int) -> void:
	if id == _profile: return
	silence()
	_profile = id
	_ring_wait = 0.0

func _ready() -> void:
	_bus_name = "GalleryWind_%d" % get_instance_id()
	stream = _wind_loop()
	_mineral.stream = _mineral_tone()
	add_child(_mineral)

func _mineral_tone() -> AudioStreamWAV:
	# A breathy attack and a pair of close modes, without a sharp bell strike.
	var pcm := PackedByteArray()
	pcm.resize(2*24000)
	for i in 24000:
		var t := i/16000.0
		var phase := TAU*516.0*t
		var body := sin(phase)+0.48*sin(phase*1.006)
		var overtone := 0.28*sin(phase*2.67)*exp(-3.1*t)
		var envelope := smoothstep(0.0,0.12,t)*exp(-2.6*t)*(1.0-smoothstep(1.05,1.5,t))
		pcm.encode_s16(i*2,roundi((body+overtone)*envelope*17500.0))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = 16000
	clip.data = pcm
	return clip

func resonate(strength: float, width: float) -> void:
	if not playing or _ring_wait > 0.0 or strength < 0.12: return
	# All crystals in one passing gust share one quiet voice and its wind pan.
	_ring_wait = 3.4
	_mineral.bus = bus
	_mineral.volume_db = -33.0+linear_to_db(minf(1.0,strength*1.6)*sqrt(_level))
	_mineral.pitch_scale = lerpf(1.32,0.81,smoothstep(12.0,43.0,width))
	_mineral.play()

func _wind_loop() -> AudioStreamWAV:
	# Subtract the slow pressure drift from two bands of filtered air noise.
	var rng := RandomNumberGenerator.new()
	rng.seed = 575
	const RATE := 12000
	const LENGTH := 37500
	const OVERLAP := 1200
	var samples := PackedFloat32Array()
	samples.resize(LENGTH+OVERLAP)
	var air := 0.0
	var body := 0.0
	var slow := 0.0
	for i in samples.size():
		air += (rng.randf_range(-1.0,1.0)-air)*0.43
		body += (air-body)*0.17
		slow += (body-slow)*0.053
		samples[i] = body-slow+0.19*(air-body)
	var data := PackedByteArray()
	data.resize(LENGTH*2)
	for i in LENGTH:
		var value := samples[i]
		if i < OVERLAP:
			var angle := PI*0.5*i/OVERLAP
			value = samples[LENGTH+i]*cos(angle)+value*sin(angle)
		data.encode_s16(2*i,roundi(clampf(value,-1.0,1.0)*31000.0))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = data
	clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
	clip.loop_end = LENGTH
	return clip

func _exit_tree() -> void:
	silence()

func silence() -> void:
	if _mineral.playing: _mineral.stop()
	_level = 0.0
	_sample_in = 0.0
	_target = Vector2.ZERO
	if not playing: return
	stop()
	var index := AudioServer.get_bus_index(_bus_name)
	if index > 0: AudioServer.remove_bus(index)

func mouth_gain(distance: float, gust_age: float) -> float:
	var surge := smoothstep(0.0,0.65,gust_age)*(1.0-smoothstep(0.65,3.2,gust_age))
	return (1.0-smoothstep(1.0,46.0,distance))*(0.72+0.28*surge)

func sample_wind(game) -> Vector2:
	var player: Vector2 = game.unit_position
	var room: int = game._cave_at_position(player)
	var strongest := 0.0
	var weighted_pan := 0.0
	var total := 0.0
	for link in game.world.corridors:
		if room < 0:
			if not game._p81_preview.gallery_opening_radii.has(link.id) or not game._point_inside_corridor(player,link): continue
			strongest = maxf(strongest,0.28)
		elif link.a != room and link.b != room: continue
		for end in ["a","b"]:
			var id: int = link[end]
			if room >= 0 and id != room: continue
			var offset: Vector2 = link["exit_"+end]-player
			var distance := offset.length()
			# Radio coverage gates travel, but a revealed opening still carries air.
			if distance >= 46.0 or not game._is_revealed(link["exit_"+end]): continue
			if not game.explored_caves.has(id) and not game.walked_gallery_spans.has(link.id) and not game.completed_gallery_traces.has(link.id): continue
			var phase := float(posmod(hash([game.world.seed,Vector2i(id,link.id)]),997))/997.0
			var gain := mouth_gain(distance,game._threshold_gust_age(game.fauna_time,phase))
			strongest = maxf(strongest,gain)
			weighted_pan += gain*gain*offset.x/maxf(9.0,distance)
			total += gain*gain
	# Two nearby entrances blend their directions without doubling the volume.
	return Vector2(strongest,0.74*weighted_pan/maxf(total,0.08))

func mix_wind(target: Vector2, delta: float) -> void:
	_ring_wait = maxf(0.0,_ring_wait-delta)
	_level = lerpf(_level,target.x,1.0-exp(-delta*5.0))
	if _level < 0.002 and target.x == 0.0:
		if playing: silence()
		return
	_pan.pan = lerpf(_pan.pan,target.y,1.0-exp(-delta*7.0)) if playing else target.y
	volume_db = -20.0+linear_to_db(maxf(0.0001,_level))
	pitch_scale = 0.78+0.28*_level
	if not playing:
		var index := AudioServer.bus_count
		AudioServer.add_bus()
		AudioServer.set_bus_name(index,_bus_name)
		AudioServer.add_bus_effect(index,_pan)
		if WIND_EQ.has(_profile):
			var eq := AudioEffectEQ6.new()
			for i in eq.get_band_count(): eq.set_band_gain_db(i,WIND_EQ[_profile][i])
			AudioServer.add_bus_effect(index,eq)
		bus = _bus_name
		play()

func tick(game, delta: float, quiet: bool) -> void:
	if quiet or not game._p81_active() or game.taking_field_photo or game._wall_editor_active:
		silence()
		return
	var preview = game._p81_preview
	if not is_instance_valid(preview) or preview.helmet_mode or preview.diagnostic or not preview.formations_active:
		silence()
		return
	set_profile(game._biome_at_depth(game.current_level))
	_sample_in -= delta
	if _sample_in <= 0.0:
		_target = sample_wind(game)
		_sample_in = 0.06
	mix_wind(_target,delta)
