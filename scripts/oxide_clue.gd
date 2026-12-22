extends PanelContainer

const UI := preload("res://scripts/interface_theme.gd")
const CLUES := [
	["Ressò metàl·lic","Tres cops metàl·lics darrere la roca. He picat dos cops. Me n’han tornat dos.","echo_metal"],
	["Doble ombra","Una ombra ha travessat la meva. M’he aturat. L’altra ha fet dos passos més.","footstep"],
	["Canal obert","La mateixa interferència que durant el descens a Mart. Entre el soroll, algú ha començat a comptar enrere.","echo_radio"],
	["Petjades a la pols","Les petjades surten de la paret. A la sola esquerra hi falta la mateixa dent que a la meva bota.","footstep"],
	["Segon pols","L’escàner ha detectat dos batecs. He contingut la respiració i tots dos s’han alentit.","scan"],
	["Llum sota l’òxid","Una llum blava sota la crosta d’òxid. Tres polsos curts i dos de llargs. Reconec el senyal.","light"],
]
const FIRST_DELAY := 90.0
const CUES := [
	[0.0], [1.5,2.1], [0.0], [0.0,0.55,1.1,1.65,2.2],
	[0.0,0.20,0.82,1.04,1.82,2.09,3.10,3.42], [0.0,0.8,1.6,2.4,3.2]
]
var voice: AudioStreamPlayer
var next_cue := 0

func play_signal(stream: AudioStream) -> void:
	voice = AudioStreamPlayer.new()
	add_child(voice)
	voice.stream = stream
	voice.volume_db = -22.0 if CLUES[index][2] == "footstep" else -19.0
	_tick_signal()

func _tick_signal() -> void:
	if voice == null or next_cue >= CUES[index].size() or elapsed < CUES[index][next_cue]: return
	if index == 5 and next_cue >= 3: voice.pitch_scale = 0.5
	if index == 4: voice.pitch_scale = 0.6 if next_cue % 2 == 0 else 0.49
	voice.play()
	next_cue += 1
const INTERVAL := 1500.0
const CYAN := Color("71e4ef")
var index := 0
var elapsed := 0.0
var scope := Control.new()

const SAMPLE_PERIOD := 1.0/6.0
const CLIP_MAX_SIZE := Vector2i(2560,1440)
const WEBP_QUALITY := 0.92
const MAX_PENDING := 4
var frames: Array = []
var pending: Array[Dictionary] = []
var sample_time := -1.0
var screen: TextureRect
var cursor := -1

var live_view := Callable()

func record_into(entry: Dictionary, view_active := Callable()) -> void:
	live_view = view_active
	if DisplayServer.get_name() == "headless": return
	entry["clip"] = frames
	RenderingServer.frame_post_draw.connect(_capture_frame)

static func clip_size(source: Vector2i) -> Vector2i:
	var scale := minf(1.0,minf(float(CLIP_MAX_SIZE.x)/source.x,float(CLIP_MAX_SIZE.y)/source.y))
	return Vector2i(maxi(1,roundi(source.x*scale)),maxi(1,roundi(source.y*scale)))

static func _encode(image: Image) -> PackedByteArray:
	var target := clip_size(image.get_size())
	if target != image.get_size():
		image.resize(target.x,target.y,Image.INTERPOLATE_CUBIC)
	image.convert(Image.FORMAT_RGB8)
	return image.save_webp_to_buffer(true,WEBP_QUALITY)

func _collect_frames(flush := false) -> void:
	# Consume in capture order even if a later frame encodes faster.
	while not pending.is_empty():
		var worker: Thread = pending[0].worker
		if not flush and worker.is_alive(): break
		var data: PackedByteArray = worker.wait_to_finish()
		if not data.is_empty(): frames.append([pending[0].time,data])
		pending.pop_front()

func _capture_frame() -> void:
	# Read only the game viewport. Skip samples while encoding or in a menu.
	if live_view.is_valid() and not live_view.call(): return
	if not is_visible_in_tree() or get_tree().paused or not can_process(): return
	if elapsed < sample_time+SAMPLE_PERIOD or elapsed >= 8: return
	_collect_frames()
	if pending.size() >= MAX_PENDING: return
	var image := get_viewport().get_texture().get_image()
	if image != null and not image.is_empty():
		sample_time = elapsed
		var worker := Thread.new()
		if worker.start(_encode.bind(image),Thread.PRIORITY_LOW) == OK:
			pending.append({"time":sample_time,"worker":worker})

func _exit_tree() -> void:
	if RenderingServer.frame_post_draw.is_connected(_capture_frame):
		RenderingServer.frame_post_draw.disconnect(_capture_frame)
		_collect_frames(true)

func replay_from(entry: Dictionary, backdrop: Control) -> void:
	var clip = entry.get("clip")
	if not clip is Array or clip.is_empty(): return
	for frame in clip:
		if not frame is Array or frame.size() != 2 or not frame[0] is float or not frame[1] is PackedByteArray: return
	frames = clip
	screen = TextureRect.new()
	screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	screen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	screen.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	backdrop.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_show_frame()

func _show_frame() -> void:
	var previous := cursor
	while cursor+1 < frames.size() and (cursor < 0 or frames[cursor+1][0] <= elapsed):
		cursor += 1
	if previous == cursor: return
	var image := Image.new()
	if image.load_webp_from_buffer(frames[cursor][1]) == OK:
		if screen.texture is ImageTexture and screen.texture.get_size() == Vector2(image.get_size()) and screen.texture.get_format() == image.get_format():
			screen.texture.update(image)
		else:
			screen.texture = ImageTexture.create_from_image(image)

func setup(id: int, width: float) -> void:
	index = id
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	custom_minimum_size.x = minf(610, width - 32)
	var style := UI.pixel_box()
	style.bg_color = Color("06141df2")
	style.border_color = Color("43778b")
	style.set_border_width_all(2)
	style.set_content_margin_all(12)
	add_theme_stylebox_override("panel",style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",14)
	add_child(row)
	scope.custom_minimum_size = Vector2(90,60)
	scope.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(scope)
	scope.draw.connect(_trace)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(column)
	for i in 2:
		var line := Label.new()
		line.text = CLUES[id][i]
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.add_theme_font_override("font",UI.body_font())
		line.add_theme_font_size_override("font_size",17 if i == 0 else 16)
		line.add_theme_color_override("font_color",CYAN if i == 0 else Color("e1edf0"))
		column.add_child(line)
	modulate.a = 0.0
	# Refit once wrapped labels have received their final column width.
	minimum_size_changed.connect(reset_size)

func _process(delta: float) -> void:
	if live_view.is_valid():
		var active: bool = live_view.call()
		if visible != active:
			visible = active
			if voice != null: voice.stream_paused = not active
		if not active: return
	elapsed += delta
	_tick_signal()
	var viewport := get_viewport_rect().size
	position = Vector2((viewport.x-size.x)*0.5,viewport.y*(0.76 if index == 1 else 0.64)-size.y*0.5).round()
	modulate.a = smoothstep(0,0.4,elapsed)*(1.0-smoothstep(7,8,elapsed))
	if screen != null:
		_show_frame()
		# The original notice is already in the recording. Keep the audio cues live.
		if screen.texture != null and elapsed < frames.back()[0]+0.3:
			modulate.a = 0.0
		else:
			screen.hide()
	scope.queue_redraw()
	if elapsed >= 8: queue_free()

func _trace() -> void:
	scope.draw_rect(Rect2(0,0,90,60),Color("041017"))
	for y in range(6,60,8):
		scope.draw_rect(Rect2(0,y,90,1),Color("16323e"))
	match index:
		1:
			for x in [30, 12+65*smoothstep(0,4,elapsed)]:
				scope.draw_circle(Vector2(x,17),6,CYAN)
				scope.draw_rect(Rect2(x-8,24,16,19),Color("427e91"))
		3:
			for i in 5:
				if elapsed < i*0.55: break
				var p := Vector2(9+i*16,34-(i%2)*18)
				scope.draw_rect(Rect2(p,Vector2(7,9)),Color("ffc17b"))
				scope.draw_rect(Rect2(p+Vector2(0,11),Vector2(6,4)),Color("ffc17b"))
		5:
			for i in 5:
				var p := Vector2(9+i*15,30)
				var h := 9 if i < 3 else 20
				scope.draw_rect(Rect2(p.x,p.y-h,8,h*2),Color(CYAN,smoothstep(0,0.5,elapsed-i*0.8)))
		_:
			for x in range(3,88,3):
				var t := fposmod(x+elapsed*30,84)
				var amp := 1.0
				if index == 0: amp += 18*exp(-fposmod(t,28)*0.20)
				elif index == 2: amp += absf(18*sin(t*4.22)*cos(elapsed*6+t))
				else: amp += 19*exp(-absf(t-22)*0.4)+14*exp(-absf(t-42)*0.4)
				scope.draw_rect(Rect2(x,30-roundf(amp),2,2*roundf(amp)),CYAN)
