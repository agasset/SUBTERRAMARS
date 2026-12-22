extends Control

const UI = preload("res://scripts/interface_theme.gd")
const Rules = preload("res://scripts/campaign_rules.gd")
const DURATION := 7.5
var elapsed := 0.0
var depth: int
var zone: String
var accent: Color
var module_art: Texture2D
var microscope: Texture2D
var supplies: Array[Texture2D] = []
var old_cap: int
var cap: int
var old_count: int
var count: int
var panel := UI.flat(Color("081821"), Color("528494"))

func setup(game, destination: int, previous_depth: int) -> void:
	depth = destination
	var biome: int = game._biome_at_depth(depth)
	theme = game.menu_theme
	zone = tr(game.DEPTH_ZONE_NAMES[biome])
	accent = game._shaft_biome_palette(biome).glow
	module_art = game._biome_module_texture(biome)
	microscope = game.RESEARCH_MICROSCOPE
	for item in ["oxygen_spare","helmet_spare","pulse_spare","beacon","ladder","repair_kit","medkit"]:
		supplies.append(game._technology_equipment_icon(item))
	old_cap = Rules.equipment_level_cap(previous_depth)
	cap = Rules.equipment_level_cap(maxi(previous_depth, depth))
	old_count = Rules.starting_supplies_for_depth(previous_depth)
	count = Rules.starting_supplies_for_depth(maxi(previous_depth, depth))
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _label(text: String, x: float, y: float, width: float, height: int, ink: Color, title := false) -> void:
	var font := theme.get_font("title_font","Window") if title else UI.body_font()
	var length := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,height).x
	if length > width:
		height = floori(height*width/length)
	draw_string(font, Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,width,height,ink)

func _icon(art: Texture2D, centre: Vector2, width: float, alpha := 1.0) -> void:
	if art == null: return
	var extent := art.get_size() * (width / maxf(art.get_width(),art.get_height()))
	draw_texture_rect(art,Rect2(centre-extent*0.5,extent),false,Color(Color.WHITE,alpha))

func _draw() -> void:
	var fade := smoothstep(0.0,0.44,minf(elapsed,DURATION-elapsed))
	modulate.a = fade
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.01,0.035,0.06,0.48))
	var s := minf(size.x/1000.0,size.y/650.0)
	draw_set_transform((size-Vector2(760,320)*s)*0.5+Vector2(0,20*s*(1.0-fade)),0,Vector2.ONE*s)
	draw_style_box(panel,Rect2(0,0,760,320))
	draw_rect(Rect2(18,0,724*smoothstep(0,0.7,elapsed),3),accent)
	var centre := Vector2(115,143)
	for ring in [56,78,94]:
		draw_arc(centre,ring,0,TAU,92,Color(accent,0.16),1.0)
	var angle := elapsed*1.6
	draw_arc(centre,94,angle,angle+0.78,32,accent,2.0)
	draw_arc(centre,94,angle+PI,angle+PI+0.78,32,accent,2.0)
	_icon(module_art,centre,166*lerpf(0.85,1.0,fade))
	_label(tr("Nou bioma descobert") + "   ·   " + tr("Estrat") + " −%d" % depth,231,43,500,18,accent)
	_label(zone,230,83,502,29,Color("fff0da"),true)
	draw_line(Vector2(230,102),Vector2(732,102),UI.LINE,1.0)
	var research := smoothstep(0.45,0.9,elapsed)
	_icon(microscope,Vector2(256,145),48,research)
	_label(tr("Límit d’investigació"),295,135,300,17,Color(UI.MUTED,research))
	var levels := "%d → %d" % [old_cap,cap] if cap > old_cap else str(cap)
	_label(tr("Nivell") + " " + levels,295,165,280,23,Color(UI.TEXT,research))
	if cap > old_cap:
		_label("+%d" % (cap-old_cap),650,161,80,31,Color(accent,research),true)
	var stock := smoothstep(1.0,1.44,elapsed)
	draw_line(Vector2(230,185),Vector2(732,185),UI.LINE,1.0)
	_label(tr("Cada subministrament a la pròxima expedició"),231,213,492,17,Color(UI.MUTED,stock))
	for i in supplies.size():
		_icon(supplies[i],Vector2(250+45*i,244),36,smoothstep(1.1+i*0.06,1.45+i*0.06,elapsed))
	var units := "×%d → ×%d" % [old_count,count] if count > old_count else "×%d" % count
	_label(units,592,253,140,23,Color(accent,stock))
	draw_line(Vector2(24,277),Vector2(732,277),UI.LINE,1.0)
	_label(tr("Continua") + "   ·   ESC",570,306,165,15,UI.MUTED)
	draw_rect(Rect2(26,295,500*(1.0-elapsed/DURATION),3),accent)

func _input(event: InputEvent) -> void:
	if elapsed < 0.55 or not event.is_pressed() or event.is_echo(): return
	if (event is InputEventKey and event.keycode in [KEY_ESCAPE,KEY_ENTER,KEY_SPACE]) or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_A):
		elapsed = maxf(elapsed,DURATION-0.2)
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= DURATION:
		queue_free()
	else:
		queue_redraw()
