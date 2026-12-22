extends "res://scripts/mission_intro.gd"

# Files per tram de profunditat, columnes en l’ordre de la tripulació.
const FRAGMENTS := [
	[
		"He tornat a sentir les sivelles dels altres cinc seients. Les he comprovat una per una.",
		"La llum venia de sota les roques. Encara la veia amb els ulls tancats.",
		"Els rellotges de la cabina s’han aturat. El meu anava enrere.",
		"He dibuixat un cercle al vidre. Algú l’ha acabat des de fora.",
		"Recordo cinc polsos estables. Ningú responia quan els cridava.",
		"He estirat la palanca amb totes dues mans. La nau ha continuat baixant.",
	],
	[
		"He sentit la meva veu a l’intercomunicador demanant que ningú s’adormís.",
		"Les vetes del finestral eren les mateixes que acabava de tocar a la cova.",
		"He desconnectat el panell. Els indicadors han continuat marcant el meu pols.",
		"Tres cops curts i dos de llargs. La resposta ha arribat abans del meu últim cop.",
		"He buscat el meu nom al monitor. Hi havia sis traçats i cap nom.",
		"He reconegut les llums d’aproximació. Estaven sota terra.",
	],
	[
		"He volgut reunir la tripulació. Sis veus han respost amb la meva veu.",
		"He vist la llum reflectida en sis visors. Un era el meu.",
		"Sis senyals al radar. Tots sortien del mateix punt, sota el meu seient.",
		"A l’altra banda del vidre, alguna cosa ha imitat el ritme del meu cor.",
		"He obert els ulls abans que els altres. Algú m’ha tornat a abaixar les parpelles.",
		"Des de fora de la nau he vist les meves mans encara als comandaments.",
	],
]
var entry: Dictionary
var replay := false
var fragment := ""

static func line_for(crew: String, stage: int) -> String:
	return FRAGMENTS[stage][IDS.find(crew)]

func _ready() -> void:
	cover.free()
	globe.free()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if entry.death >= 0:
		fragment = tr(line_for(bound_id,entry.death))

func _process(delta: float) -> void:
	if elapsed>=4 and entry.death>=0:
		dub.play(self,Dub.key(Dub.CREW[IDS.find(bound_id)],"mort",entry.death))
		if dub.active() and elapsed+delta>=8: return
	elapsed += delta
	if elapsed >= 8.0: _finish()
	else: queue_redraw()

func _draw() -> void:
	var view := _view()
	var fall := smoothstep(2,3,elapsed)
	draw_rect(Rect2(Vector2.ZERO,size),Color(INK,1.0 if replay else 0.4+0.6*smoothstep(0,3.8,elapsed)))
	draw_set_transform_matrix(view)
	if elapsed < 4:
		var fade := 1.0-smoothstep(3,4,elapsed)
		var red := Color(Color("ff8675"),fade)
		var center := Vector2(640,336)
		var tilt := 0.045*sin(elapsed*5)+0.31*fall
		draw_set_transform_matrix(view*Transform2D(tilt,center+Vector2(0,118*fall)))
		draw_rect(Rect2(-340,-136,680,272),Color(0.01,0.06,0.1,fade*0.94))
		draw_rect(Rect2(-340,-136,680,272),red,false,2)
		draw_texture_rect_region(PORTRAITS,Rect2(-315,-106,190,190),portrait_region(IDS.find(bound_id)),Color(1,1,1,fade))
		_text(crew_name(bound_id),Vector2(90,-70),27,Color(1,1,1,fade),388,true)
		var trace := PackedVector2Array()
		for x in range(400):
			var phase := fposmod(x-elapsed*152,135)
			var pulse := -48*exp(-absf(phase-54)*0.32)+22*exp(-absf(phase-63)*0.25)
			trace.append(Vector2(-110+x,pulse*(1.0-fall)))
		draw_polyline(trace,red,3)
		_text(entry.reason if elapsed < 2.8 else "Senyal perdut",Vector2(90,81),24,red,404)
		draw_set_transform_matrix(view)
	if elapsed >= 5:
		var waking := smoothstep(6,7.3,elapsed)
		var opening := 0.55*sin(PI*(elapsed-5)) if elapsed < 6 else waking
		draw_rect(Rect2(0,90,1280,490),Color("142b41"))
		match entry.death:
			0:
				for i in 12:
					draw_circle(Vector2(640,218),14+i*18,Color(0.47,0.92,1,0.075))
			1:
				draw_texture_rect(ART.LANDSCAPES[0],Rect2(0,115+14*waking,1280,630),false,Color("855858"))
				for i in 3:
					draw_arc(Vector2(640,230),32+20*i+elapsed*2,0,TAU,64,Color("77eef699"),2)
			2:
				for i in 6:
					var p := Vector2(390+i*100,218+8*sin(elapsed+i))
					draw_rect(Rect2(p-Vector2(24,62),Vector2(48,124)),Color("284c62"))
					draw_circle(p,12,AQUA)
					draw_circle(p,24,Color("60ccea45"))
		_draw_cockpit(elapsed < 6)
		var lid := 250*(1.0-opening)
		draw_rect(Rect2(-5,83,1290,lid+8),INK)
		draw_rect(Rect2(-5,579-lid,1290,lid+9),INK)
		draw_rect(Rect2(-5,83,1290,505),Color(INK,smoothstep(7.5,8,elapsed)))
		draw_rect(Rect2(0,580,1280,140),INK)
		if not fragment.is_empty():
			_text(fragment,Vector2(640,650),29,Color("fff0da"),1190)
	var pad := view.origin/view.x.x
	draw_rect(Rect2(-pad.x,-pad.y,1280+2*pad.x,90+pad.y),INK)
	draw_rect(Rect2(-pad.x,680,1280+2*pad.x,40+pad.y),INK)
	for x in [-pad.x,1280.0]:
		draw_rect(Rect2(x,0,pad.x,720),INK)
	_text("Últim record" if not fragment.is_empty() else "Senyal perdut",Vector2(219,60),25,AQUA,390,true)
	_text(entry.sector + "   ·   −%d" % entry.depth, Vector2(705,60),22,Color.WHITE,520)
	draw_rect(SKIP, Color("173343"))
	_text("ESC  ·  "+tr("Salta"),SKIP.get_center()+Vector2(0,8),22,Color.WHITE,192)
	draw_rect(Rect2(40,690,1200,4),Color("214152"))
	draw_rect(Rect2(40,690,elapsed*150,4),AQUA)
