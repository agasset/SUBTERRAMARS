extends "res://scripts/mission_intro.gd"

const MEDALS := preload("res://assets/ui/earth_medals.png")
const DIRECTOR := preload("res://assets/ui/earth_director.png")
const GOLD := Color("ffc477")
const DURATION := 13.0
const NOTES := [
	"Els tres cops metàl·lics que vas sentir a la cova també han quedat enregistrats a la Terra. Encara no en coneixem l’origen.",
	"El traçat de les esquerdes coincideix amb una freqüència de ràdio.",
	"La llum blava batega al mateix ritme que el senyal de la nau.",
	"Un cristall ha guardat la veu del pilot.",
	"El reflex del casc es gira un instant abans que jo.",
	"Els cristalls apunten al lloc on vam aterrar.",
	"Sota el gel hi ha una petjada de la meva talla.",
	"Una bombolla d’aire conté la mateixa mescla que la cabina.",
	"El gel conserva el soroll dels motors abans de l’arribada.",
	"Les arrels s’aparten quan dic el meu nom.",
	"Els brots s’obren amb cada trucada a la Terra.",
	"Les fulles dibuixen el mapa de les sales que ens falten.",
	"La temperatura puja quan el canal queda en silenci.",
	"Cada esquerda emet un fragment del compte enrere.",
	"La calor dibuixa sis siluetes al voltant de la nau.",
	"L’escàner ha detectat un batec dins la transmissió.",
	"He sentit la directora respirar abans d’obrir el canal.",
	"El senyal ve de sota els peus. La Terra queda a l’altre costat.",
	"La resposta ha arribat abans que enviéssim l’informe.",
	"Al registre d’origen hi diu Terra. Les coordenades són les meves."
]
const SPECIAL := {
	1:"En superposar els tres mapes apareix un setè seient.",
	4:"Els tres reflexos formen una cara. És la de la directora.",
	7:"El gel ha enregistrat el nostre aterratge de demà.",
	10:"Les arrels escriuen els noms de tota la tripulació.",
	13:"Les sis siluetes s’han girat quan he apagat la ràdio.",
	16:"Quan la directora calla, el batec continua parlant."
}
# The voice tracks use NOTES and SPECIAL. The written report explains the evidence.
const FINDINGS := [
	"La Terra també ha enregistrat els tres cops que vas sentir a la cova. Algú podria haver fet servir la ràdio per enviar-los.",
	"Les distàncies entre les esquerdes coincideixen amb les pauses d’un senyal de ràdio. La roca podria conservar el missatge.",
	"Cada cop que la nau envia un senyal de ràdio, la cova s’il·lumina de blau. Sembla que la cova respon a la nau.",
	"Has sentit la veu del pilot perquè un cristall l’ha enregistrada. La gravació no ens diu si el pilot encara és aquí.",
	"El teu reflex ha girat el cap abans que tu. El cristall sembla mostrar el que faràs un instant després.",
	"Els cristalls de sales diferents apunten cap al mateix lloc. És el punt exacte on va aterrar la nau.",
	"Hi ha una petjada sota el gel. Té la mida de la teva bota, però algú la va deixar abans que es glacés el terra.",
	"L’aire d’una bombolla atrapada al gel és igual que el de la cabina. Una altra nau podria haver estat aquí abans.",
	"El gel ha enregistrat el soroll dels nostres motors. La gravació és anterior a l’arribada de la nau.",
	"Quan dius el teu nom, les arrels s’aparten i et deixen passar. Sembla que reconeixen la teva veu.",
	"Els brots s’obren quan envies un missatge a la Terra. Les plantes semblen reaccionar a les ones de ràdio.",
	"Les fulles formen un mapa de la cova. Hi apareixen fins i tot les sales que encara no has explorat.",
	"La temperatura puja cada vegada que es talla la comunicació amb la Terra. El senyal podria mantenir la cova freda.",
	"De cada esquerda en surt una veu que diu un número. En ajuntar les gravacions se sent un compte enrere.",
	"L’escàner tèrmic detecta sis figures humanes al voltant de la nau. Podrien ser els sis membres de la tripulació.",
	"Al missatge de la Terra se sent un cor que batega. El ritme canvia mentre parla la directora. Podria ser el seu cor.",
	"Has sentit respirar la directora abans d’obrir el canal de ràdio. Algú podria haver obert el canal des de l’altra banda.",
	"La ràdio indica que parla la Terra, però el senyal arriba del subsol de Mart. Algú el podria reenviar des d’aquí.",
	"Has rebut la resposta de la Terra abans d’enviar l’informe. Qui ha respost ja sabia què havies descobert.",
	"El missatge porta el nom de la Terra, però les coordenades de l’emissor són les teves. El senyal surt d’on ets tu."
]
const BIOME_FINDINGS := {
	1:"Els tres mapes junts mostren set seients a la nau. A la llista de la tripulació només hi ha sis noms. Per a qui era l’altre seient?",
	4:"Els tres reflexos junts formen la cara de la directora. Com han pogut captar la seva imatge si ella és a la Terra?",
	7:"El gel conté una gravació del nostre aterratge amb data de demà. Si la data és correcta, el gel pot enregistrar el futur.",
	10:"Les arrels escriuen els noms dels sis astronautes. Com saben els noms de tota la tripulació si només has dit el teu?",
	13:"Quan has apagat la ràdio, les sis figures de l’escàner s’han girat alhora. Totes semblen escoltar el mateix canal.",
	16:"Quan la directora calla, el batec continua. Les pauses entre batecs formen un segon missatge dins la transmissió."
}

static func finding(id: int) -> String:
	return BIOME_FINDINGS[-id] if id < 0 else FINDINGS[id-1]

var key: int
var decoded := false
var depth: int
var biome_name: String
var audio_enabled := false
var voice := AudioStreamPlayer.new()
var chime := AudioStreamPlayer.new()
var signal_started := false
var awarded := false
var medal: AtlasTexture
var survey_medals: Array[AtlasTexture] = []

static func rank_index(id: int) -> int:
	return 3 if id < 0 else (2 if id >= 19 else (id-1)%3)

static func rank_name(id: int) -> String:
	return ["Bronze","Plata","Or","Distinció especial"][rank_index(id)]

static func badge(id: int) -> AtlasTexture:
	var texture := AtlasTexture.new()
	var cell := MEDALS.get_size()*0.5
	var rank := rank_index(id)
	texture.atlas = MEDALS
	texture.region = Rect2(Vector2(rank%2,rank>>1)*cell,cell)
	texture.filter_clip = true
	return texture

static func reward(id: int) -> String:
	if id < 0:
		var effects := {
			-1:"Escàner espectral · +10% de velocitat d’escaneig",
			-4:"Lent prismàtica · +10% d’abast de la llanterna",
			-7:"Folre tèrmic · −10% de consum d’energia",
			-10:"Extracte vegetal · +5 de salut per dosi",
			-13:"Aïllament tèrmic · −10% de consum de bateria del casc",
			-16:"Relé de senyal · +10% d’abast del dron"
		}
		return effects[id]+" al bioma"
	return "+10 punts de recerca · "+perk(id)

static func perk(id: int) -> String:
	var effect: String = ["+5% d’autonomia d’oxigen","−5% de desgast de l’equip","+5% de velocitat d’extracció"][rank_index(id)]
	return effect + (" en aquest estrat" if id >= 19 else "")

static func fragment(id: int) -> String:
	return SPECIAL[-id] if id < 0 else NOTES[id-1]

func _ready() -> void:
	cover.free()
	globe.free()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	medal = badge(key)
	if key < 0:
		for i in 3: survey_medals.append(badge(i+1))
	add_child(voice)
	add_child(chime)
	voice.volume_db = -22
	chime.volume_db = -14

func _process(delta: float) -> void:
	if not dub.language.is_empty() and bound_id in IDS:
		if elapsed<4.0:
			var greeting := Dub.key("terra","informe",IDS.find(bound_id))
			if dub.current.is_empty(): dub.play(self,greeting)
			if not dub.active(): dub.play(self,Dub.key("terra","autoritzacio",int(key<0)))
			if dub.active() and elapsed+delta>=4: return
		elif elapsed>=4.5:
			dub.play(self,Dub.key("terra","biomes" if key<0 else "estrats",absi(key)-1))
			if dub.active() and elapsed+delta>=DURATION: return
	elapsed += delta
	if elapsed >= 0.4 and not signal_started:
		signal_started = true
		if audio_enabled and depth >= 4: voice.play()
	if elapsed >= 4.0 and not awarded:
		awarded = true
		if audio_enabled: chime.play()
	if elapsed >= DURATION: _finish()
	else: queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),INK)
	draw_set_transform_matrix(_view())
	draw_rect(Rect2(36,94,1208,525),Color("0a1e2b"))
	draw_rect(Rect2(36,94,1208,525),Color("31596b"),false,2)
	_text("CENTRE DE CONTROL · TERRA",Vector2(385,65),30,AQUA,690,true)
	draw_rect(SKIP,Color("193342"))
	_text("ESC · SALTA",SKIP.get_center()+Vector2(0,10),22,Color.WHITE,180)
	var distortion := depth >= 4 and fposmod(elapsed,3.7) < 0.035*depth
	var silence := depth >= 10 and elapsed > 2.4 and elapsed < 2.4+depth*0.055
	var portrait := Rect2(68,134,392,392)
	if not silence:
		draw_texture_rect(DIRECTOR,portrait,false,Color("88b7cd") if distortion else Color.WHITE)
		for y in range(0,392,4):
			draw_rect(Rect2(68,134+y,392,1),Color(0,0.07,0.13,0.32))
		if distortion:
			for i in 12:
				var y := fposmod(elapsed*380+i*59,380)
				draw_texture_rect_region(DIRECTOR,Rect2(68+sin(y)*depth,134+y,392,9),Rect2(0,y*DIRECTOR.get_height()/392,DIRECTOR.get_width(),9.0*DIRECTOR.get_height()/392),Color("82ddff"))
	else:
		_text("SENYAL PERDUT",portrait.get_center(),26,GOLD,370)
	draw_rect(portrait,AQUA,false,2)
	_text("M. SOLER · DIRECCIÓ DE MISSIÓ",Vector2(264,573),21,AQUA,395)
	_text(biome_name.to_upper()+(" · ESTRAT −%d" % depth if key > 0 else " · 100%"),Vector2(848,156),26,GOLD,716,true)
	if elapsed < 4:
		if not silence:
			_text(crew_name(bound_id)+", hem rebut l’informe.",Vector2(848,280),31,Color.WHITE,704)
			_text(Dub.THANKS,Vector2(848,338),26,Color.WHITE,706)
			_text(Dub.AUTHORIZATION[int(key<0)],Vector2(848,401),26,AQUA,704)
		for x in range(100):
			var h := 2.0 if silence else 4.0+absf(sin(x*1.72+elapsed*5)*cos(x*0.17-elapsed*3))*36
			draw_rect(Rect2(548+x*6,490-h,4,h*2),AQUA)
	else:
		var reveal := smoothstep(4,4.7,elapsed)
		var center := Vector2(848,317)
		if key < 0 and elapsed < 5.7:
			# The three survey signals converge on the biome's seal.
			for i in 3:
				var phase := smoothstep(4.0+i*0.26,5.1+i*0.26,elapsed)
				var origin := center+Vector2.from_angle(i*TAU/3-PI/2)*170
				var point := origin.lerp(center,phase)
				draw_circle(point,38,INK)
				draw_texture_rect(survey_medals[i],Rect2(point-Vector2.ONE*36,Vector2.ONE*72),false)
		for i in 22:
			var dir := Vector2.from_angle(i*TAU/22+elapsed*0.12)
			draw_line(center+dir*94,center+dir*(126+46*(1-reveal)),Color(GOLD,0.8-0.65*reveal),3)
		var side := 235*reveal
		draw_texture_rect(medal,Rect2(center-Vector2.ONE*side*0.5,Vector2.ONE*side),false)
		_text(rank_name(key).to_upper(),Vector2(848,467),26,GOLD,680,true)
		_text(reward(key),Vector2(848,517),25,AQUA,705)
		if decoded:
			draw_multiline_string(UI.body_font(),Vector2(492,552),tr(finding(key)),HORIZONTAL_ALIGNMENT_CENTER,712,19,3,Color.WHITE)
		else:
			draw_multiline_string(UI.body_font(),Vector2(492,547),tr(fragment(key)),HORIZONTAL_ALIGNMENT_CENTER,712,17,2,Color.WHITE)
			_text("MISSATGE OCULT  ·  DESXIFRA’L AL DIARI  >  TERRA",Vector2(848,600),18,GOLD,710)
	_text("CANAL 01   /   "+crew_name(bound_id).to_upper(),Vector2(640,663),22,AQUA,1040)
	draw_rect(Rect2(40,690,1200*elapsed/DURATION,4),AQUA)
