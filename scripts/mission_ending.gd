extends "res://scripts/mission_intro.gd"

const Relics := preload("res://scripts/martian_relics.gd")
const Transmission := preload("res://scripts/earth_transmission.gd")
const Memory := preload("res://scripts/mission_memory.gd")
const Faces := preload("res://scripts/ending_faces.gd")
const GOLD := Color("ffc477")
const EMISSARY := preload("res://assets/endings/emissary.png")
const VISITOR := preload("res://assets/endings/visitor.png")
const LAB := preload("res://assets/endings/lab.png")
const STATION := preload("res://assets/endings/station.png")
const CENTER := Vector2(640,330)
const NEXT := Rect2(799,23,206,52)
const VIRTUES := ["Lideratge","Curiositat","Intel·ligència","Respecte per la vida","Empatia","Adaptabilitat"]
# Each answer resolves the corresponding first dream in MissionMemory.
const TRUTHS := [
	["Vaig ordenar que ningú no es quedés enrere. Una setena veu va dir «Entesos».",
	"La veu era meva. Vaig obrir sis cambres i vaig prometre que us despertaríeu junts."],
	["Vaig seguir la llum sota la roca. Dibuixava les mateixes vint figures que les relíquies.",
	"Vas veure els emissors sota el terra de la cambra. Cada llum sostenia un estrat."],
	["Vaig desconnectar el radar i el punt va seguir la meva mà, fins i tot fora de la pantalla.",
	"Era el teu pols. Durant l’enllaç, el visor va captar el senyal del nostre monitor."],
	["Vaig escriure un cercle al vidre entelat. A l’altra banda, algú el va completar.",
	"Era una cria de la nostra espècie. Encara guarda el dibuix del vostre primer contacte."],
	["Sis cors al mateix ritme. Quan vaig agafar la mà de la Maya, el seu es va accelerar.",
	"Compartíeu un sol senyal. El teu gest ens va ensenyar a distingir cadascun de vosaltres."],
	["Vaig deixar anar els comandaments. La nau va girar i Mart va passar per sota nostre.",
	"La vam desviar cap a l’estació abans d’entrar a l’atmosfera. La vostra nau continua aquí."],
]
const MAIN := [
	["core","L’última relíquia. Vint estrats sota la superfície i, per fi, la tinc a les mans."],
	["core","Els pedestals s’encenen en el mateix ordre en què vaig baixar."],
	["core","Hi ha un fil de llum entre cada parella. Tots passen per mi."],
	["fracture","S’ha obert una esquerda a la paret. A sota hi ha metall."],
	["fracture","La roca es desfà. Ja no sento la ràdio. Tampoc el soroll de l’oxigen."],
	["wake","Respiro. No porto el casc."],
	["pods","Sis cambres. A la meva encara hi ha el senyal del meu cor."],
	["pods","Reconec les cares darrere el vidre. Són els altres cinc. Són vius."],
	["alien","Em sentiu? Soc l’Emissari. Us trobeu a bord de la nostra estació."],
	["face","Recordo l’aterratge. Recordo cada metre que he baixat. On són les coves?"],
	["alien","Les vam construir dins dels vostres sentits. Cadascú ha recorregut un Mart diferent."],
	["memory",""],
	["memory",""],
	["alien",""],
	["face","Ens heu fet viure i morir allà dins. Qui us va donar permís?"],
	["alien","Ningú. Vam decidir per vosaltres. Teniu dret a exigir-nos respostes."],
	["alien","Cada vegada que tornaves a començar, què feies amb el que havies après?"],
	["face",""],
	["map","Aquesta és la Terra. Cada llum del voltant és un món que us pot sentir."],
	["station","Quan tots sis hàgiu despertat, decidireu si voleu respondre."],
	["station","Mart queda a l’altra banda del finestral. Per primera vegada, el veig des de fora."],
]
const ANSWERS := [
	"Abans de donar una ordre, escoltava totes les veus. Fins i tot la setena.",
	"Quan la roca no encaixava amb el mapa, tornava a mirar la roca.",
	"Vaig aprendre a comprovar les dades fins i tot quan tots els instruments coincidien.",
	"Vaig aprendre a esperar una resposta abans de prendre una mostra.",
	"Quan algú tenia por, em quedava al seu costat. Encara que ens quedés poc oxigen.",
	"Si el camí s’enfonsava, en buscava un altre. Sempre hi havia una altra ruta.",
]
const SECRET := [
	["wake","Aquesta vegada, quan obro els ulls, sento passos al passadís."],
	["door","Cinc veus a l’altra banda. Truco dos cops. Me’n tornen dos."],
	["door","La porta s’obre. Ningú porta casc."],
	["crew","Passem llista com abans d’enlairar-nos. Sis noms. Sis respostes."],
	["crew","Comparem els records del vol. Per fi podem explicar què va passar."],
	["alien","Us vam portar aquí per saber si podríem compartir els camins entre les estrelles."],
	["alien","Vam comptar els vostres fracassos. Ens vam equivocar de mesura."],
	["alien","El que importa és què heu après cada vegada que heu tornat a començar."],
	["map","La nostra oferta és un mapa. Obrir-lo o deixar-lo tancat és decisió vostra."],
	["map","Terra, aquí Subterra. Som tots sis. Us enviem el mapa i el registre complet de les proves."],
	["map","Que tothom pugui decidir què en fem. Nosaltres tornem a casa."],
	["medal","Subterra, us rebem. En nom de la Terra, concedim l’Orde de Mart a tota la tripulació."],
	["crew","Sis insígnies. A cadascuna hi ha gravada una paraula diferent."],
	["flight","Desacoblem la nau. Aquest cop som nosaltres qui triem el rumb."],
	["flight","Vam arribar a Mart buscant vida. Vam trobar el nostre lloc entre les estrelles."],
]
const SHOT := 10.0
var secret := false
var person := 0
var sequence: Array
var medal := Transmission.badge(-1)
var speaking_face := -1
var mouth_pose := Vector2.ZERO

func _ready() -> void:
	super._ready()
	globe.hide()
	person = IDS.find(bound_id)
	sequence = SECRET if secret else MAIN

func _process(delta: float) -> void:
	var shot := floori(elapsed/SHOT)
	if shot<sequence.size():
		if dub.active() and elapsed+delta>=(shot+1)*SHOT-0.7:
			queue_redraw()
			return
		if fmod(elapsed,SHOT)>=0.65:
			dub.play(self,Dub.ending(person,secret,shot))
	elapsed += delta
	if elapsed >= sequence.size()*SHOT:
		_finish()
	else:
		queue_redraw()

func _input(event: InputEvent) -> void:
	var next: bool = event is InputEventKey and event.keycode in [KEY_SPACE,KEY_ENTER,KEY_RIGHT]
	next = next or (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_A)
	next = next or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and NEXT.has_point(_view().affine_inverse()*event.position))
	if next and event.is_pressed() and not event.is_echo():
		get_viewport().set_input_as_handled()
		dub.stop()
		elapsed = (floorf(elapsed/SHOT)+1.0)*SHOT
		_process(0.0)
	else:
		super._input(event)

func caption(index: int) -> String:
	if not secret:
		match index:
			11: return Memory.PERSONAL[person]
			12,13: return TRUTHS[person][index-12]
			17: return ANSWERS[person]
	return sequence[index][1]

func _halo(at: Vector2, radius: float, tint: Color) -> void:
	for i in range(12,0,-1):
		draw_circle(at,radius*i/12.0,Color(tint,0.038))

func _portrait_at(i: int, center: Vector2, side: float, lit: bool) -> void:
	var frame := Rect2(center-Vector2.ONE*side/2,Vector2.ONE*side)
	var edge := GOLD if i == person else AQUA
	draw_rect(frame.grow(6),INK)
	draw_rect(frame.grow(5),edge if lit else Color("305263"),false,2)
	draw_texture_rect_region(PORTRAITS,frame,portrait_region(i),Color.WHITE if lit else Color("507686"))
	if lit: Faces.animate(self,frame,i,elapsed,mouth_pose if speaking_face==i else Vector2.ZERO)
	draw_rect(Rect2(frame.position.x,frame.end.y+2,side,4),edge if lit else Color("305263"))

func _nucli(t: float) -> void:
	draw_texture_rect(Memory.DREAM_WALL,Rect2(0,90,1280,490),false,Color("614353"))
	var active := clampf((t-5)*1.25,0,20)
	for i in 20:
		var angle := TAU*i/20 - PI/2 + t*0.024
		var p := CENTER+Vector2(cos(angle)*506,sin(angle)*185)
		var power := clampf(active-i,0,1)
		var span := 76+14*sin(angle)
		draw_line(p,p.lerp(CENTER,power),Color(AQUA,0.45),2)
		_halo(p,span*power,AQUA)
		draw_texture_rect(Relics.relic_texture(i),Rect2(p-Vector2.ONE*span/2,Vector2.ONE*span),false,Color("635569").lerp(Color.WHITE,power))
	_halo(CENTER,120,AQUA)
	_person(CENTER,162,0)
	if t < 30: return
	for i in 12:
		var p := CENTER
		for j in 17:
			var q := p+Vector2.from_angle(i*TAU/12+0.49*sin(i*31+j*19))*43
			draw_line(p,p.lerp(q,clampf((t-30)*2-j,0,1)),AQUA,2)
			p = q
	var closed := smoothstep(37,49,t)
	for i in 24:
		var h := 260*smoothstep(0,1,closed*1.35-0.35*absf(sin(i*12.7)))
		draw_rect(Rect2(i*54,90,54,h),INK)
		draw_rect(Rect2(i*54,580-h,54,h),INK)

func _station(at: Vector2, width: float) -> void:
	var extent := Vector2(width,width/STATION.get_size().aspect())
	var frame := Rect2(at-extent/2,extent)
	draw_texture_rect(STATION,frame,false)
	var pulse := 0.5+0.5*cos(elapsed*2.7)
	_halo(frame.position+extent*Vector2(0.503,0.27),width*(0.044+0.017*pulse),AQUA)
	for port in [Vector2(0.177,0.637),Vector2(0.503,0.73),Vector2(0.83,0.64)]:
		var beacon: Vector2 = frame.position+extent*port
		var strength := pow(0.5+0.5*sin(elapsed*3-port.x*7),4)
		_halo(beacon,width*0.036*strength,GOLD)

func _orbit() -> void:
	var phase := (elapsed-(130 if secret else 190))/20
	var pull := smoothstep(0,1,phase)
	var dock := Vector2(640-340*pull,330-63*pull) if secret else Vector2(635-210*pull,330+30*pull)
	var width := lerpf(685,225,pull) if secret else lerpf(1030,535,pull)
	_station(dock,width)
	if secret:
		var launch := smoothstep(0.05,1.08,phase)
		var ship := dock+Vector2(width*0.32,width*0.1)
		ship += Vector2(890*launch,95*sin(PI*launch)-130*launch)
		_fly(Angle.SIDE,ship,42+263*sin(PI*launch)+56*launch,0.08-0.31*launch)

func _hall() -> void:
	var drift := Vector2(sin(elapsed*0.14)*21,cos(elapsed*0.19)*6)
	draw_texture_rect(LAB,Rect2(Vector2(-28,78)+drift,Vector2(1336,514)),false)
	for i in 48:
		var p := Vector2(fposmod(i*213+elapsed*4,1280),580-fposmod(i*137+elapsed*(4+i%6),490))
		draw_circle(p,1+i%2,Color(AQUA,0.16+0.13*sin(elapsed+i)))

func _encounter(t: float) -> void:
	var contact := not secret and person==3 and elapsed>=130 and elapsed<140
	var wide := secret and elapsed<61
	var height := 465.0+12*sin(elapsed*0.31)+3*sin(elapsed*1.6)
	var x := 820.0+30*sin(elapsed*0.21)
	if wide or contact:
		var retreat := smoothstep(56,61,elapsed) if wide else 0.0
		var child := Rect2(147-502*retreat,260+4*cos(elapsed),346,346)
		draw_texture_rect(VISITOR,child,false)
		Faces.animate(self,child,7,elapsed,Vector2.ZERO)
		var tip := child.position+child.size*Vector2(0.75,0.38)
		_halo(tip,31+7*sin(elapsed*3),GOLD)
		var progress := smoothstep(0.5,6.0,elapsed-50 if wide else t)
		draw_arc(tip+Vector2(64,0),64,PI,PI+TAU*progress,80,GOLD,3)
		_halo(tip+Vector2(64,0)+Vector2.from_angle(PI+TAU*progress)*64,21,GOLD)
	elif not secret:
		_portrait_at(person,Vector2(285,334),186,true)
	# The forehead and pendant respond to the transmission in separate beats.
	if secret:
		x -= 180*smoothstep(56,68,elapsed)
		height += 76*smoothstep(67,80,elapsed)
	var frame := Rect2(x-height*0.5,589-height,height,height)
	draw_texture_rect(EMISSARY,frame,false)
	Faces.animate(self,frame,6,elapsed,mouth_pose)
	var pulse := pow(0.5+0.5*sin(elapsed*3.1),2)
	_halo(frame.position+frame.size*Vector2(0.416,0.903),16+22*pulse,AQUA)
	for point in [Vector2(0.355,0.334),Vector2(0.468,0.316),Vector2(0.416,0.28)]:
		_halo(frame.position+frame.size*point,5+7*(1-pulse),GOLD)

func _galaxy(t: float) -> void:
	for i in 1000:
		var r := sqrt(float(i)/1000)
		var a := r*6+TAU*(i%4)/4+sin(i*103.7)*0.36+t*0.055
		var p := CENTER+Vector2(cos(a)*512,sin(a)*181)*r
		draw_circle(p,1.0+float(i%5)*0.32,Color(AQUA,0.25+0.65*(1-r)))
		if i%91 == 0 and t>i*0.009:
			draw_line(CENTER,p,Color(GOLD,0.42),1.5)
			_halo(p,24,GOLD)
			draw_circle(p,4,GOLD)
	_halo(CENTER,93,GOLD)

func _testimony(seconds: float) -> void:
	var center := Vector2(740,248)
	var beat := 0.5+0.5*cos(seconds*4)
	match person:
		0:
			for i in 7:
				var p := center+Vector2((i-3)*60,0)
				var tint := GOLD if i==6 else AQUA
				var strength := exp(-pow(fmod(seconds,10.0)-i*1.25,2)*4)
				_halo(p,20+40*strength,tint)
				for k in range(-4,5):
					var d := Vector2(0,4+strength*(43-abs(k)*7)*(0.65+0.35*sin(seconds*11+k)))
					var at := p+Vector2(k*5,0)
					draw_line(at-d,at+d,tint,3)
		1:
			draw_texture_rect(Memory.DREAM_WALL,Rect2(0,90,1280,490),false,Color("946052"))
			for i in 20:
				var p := center+Vector2.from_angle(i*TAU/20+seconds*0.1)*Vector2(200,68)
				var lit := smoothstep(i*0.5,i*0.5+0.8,seconds)
				_halo(p,lit*(33+beat*10),AQUA)
				draw_texture_rect(Relics.relic_texture(i),Rect2(p-Vector2.ONE*17,Vector2.ONE*34),false,Color(1,1,1,lit))
			_halo(center,54+beat*30,AQUA)
		2,4:
			var monitor := person==4
			for i in (6 if monitor else 1):
				var line := PackedVector2Array()
				var speed := 1.0+0.26*smoothstep(8,12,seconds) if monitor and i==5 else 1.0
				for x in 211:
					var phase := fposmod(x*0.021-seconds*speed,1.0)
					var pulse := exp(-pow((phase-0.44)*27,2))-0.46*exp(-pow((phase-0.5)*25,2))
					line.append(center+Vector2((x-105)*2,(i-2.5)*24 if monitor else 0)-Vector2(0,pulse*(16 if monitor else 55)))
				draw_polyline(line,GOLD if i==5 else AQUA,2)
			if not monitor:
				var dot := center+Vector2(164*sin(seconds),48*cos(seconds*1.4))
				_halo(dot,36,GOLD)
				draw_circle(dot,6,GOLD)
		3:
			_halo(center,115,AQUA)
			for i in 2:
				var progress := smoothstep(i*4,i*4+4,fmod(seconds,10.0))
				draw_arc(center,67,PI*i,PI*(i+progress),64,AQUA if i==0 else GOLD,5)
		5:
			_station(center,246)
			_fly(Angle.SIDE,center+Vector2(171*sin(seconds*0.37),43*cos(seconds*0.37)),124,0.44*sin(seconds*0.37))
	_draw_cockpit(false)
	_portrait_at(person,Vector2(376,250),148,true)

func _scene(kind: String, t: float) -> void:
	if kind in ["face","alien","wake","door","pods","crew","medal","map"]:
		_hall()
	match kind:
		"core","fracture": _nucli(elapsed)
		"face": _portrait_at(person,CENTER,338+8*sin(elapsed*0.7),true)
		"alien": _encounter(t)
		"memory": _testimony(elapsed-110)
		"map":
			draw_rect(Rect2(0,90,1280,490),Color(INK,0.66))
			_galaxy(elapsed-(80 if secret else 180))
		"station","flight": _orbit()
		"medal":
			_halo(CENTER,244,GOLD)
			var side := 320*smoothstep(0,2,t)
			draw_texture_rect(medal,Rect2(CENTER-Vector2.ONE*side/2+Vector2(0,6*sin(elapsed)),Vector2.ONE*side),false)
		"wake","door","pods","crew":
			draw_rect(Rect2(0,90,1280,490),Color(INK,0.52))
			for i in 6:
				var x := 150+i*196
				var lit := secret or i == person
				var p := Vector2(x,315+sin(elapsed+i)*4)
				if not secret:
					draw_rect(Rect2(x-91,157,182,344),Color("071823da"))
					draw_rect(Rect2(x-91,157,182,344),AQUA if lit else Color("345062"),false,3)
					var scan := fmod(elapsed*54+i*27,306)
					draw_line(Vector2(x-85,172+scan),Vector2(x+85,172+scan),Color(AQUA,0.48),2)
				_halo(p,135,GOLD if i == person else AQUA)
				_portrait_at(i,p,153,lit)
				_text(CREW[i][0],Vector2(x,444),23,Color.WHITE,180)
				if secret and elapsed>=120:
					_text(VIRTUES[i],Vector2(x,483),19,GOLD,181)
					var rise := smoothstep(i*0.72,i*0.72+1.25,t)
					draw_texture_rect(medal,Rect2(x-30,592-88*rise,60,60),false)
			if kind == "wake" or kind == "door":
				var opening := smoothstep(0,8,t) if kind=="wake" else smoothstep(11,28,elapsed)
				if secret: opening = 0.06*smoothstep(0,8,elapsed)+0.94*smoothstep(20,28,elapsed)
				for side in [-1,1]:
					var edge: float = 640+side*opening*640
					draw_rect(Rect2(edge-(640 if side<0 else 0),90,640,490),Color("102331"))
					for j in 8:
						var rib := Vector2(edge+side*(28+82*j),90)
						draw_line(rib,rib+Vector2.DOWN*490,Color("19394a"),19)
						draw_line(rib,rib+Vector2.DOWN*490,INK,4)
					var lock := Vector2(edge+side*35,330)
					var tint := GOLD if side<0 else AQUA
					_halo(lock,53,tint)
					draw_circle(lock,13,tint)
					if secret:
						for delay in [0.0,0.82]:
							var age: float = elapsed-(12.0 if side<0 else 16.0)-delay
							if age<0 or age>2.0: continue
							var power := 1.0-age/2.0
							_halo(lock,120*power,tint)
							draw_arc(lock,18+age*91,0,TAU,80,Color(tint,power),2+power*3)
					draw_line(Vector2(edge,90),Vector2(edge,580),AQUA,5)

func _draw() -> void:
	draw_set_transform_matrix(_view())
	var index := mini(sequence.size()-1,floori(elapsed/SHOT))
	var t := fmod(elapsed,SHOT)
	var kind: String = sequence[index][0]
	speaking_face = 6 if kind=="alien" else (Dub.CREW.find(Dub.SECRET[index]) if secret else person)
	mouth_pose = Faces.speech(caption(index),t)
	if not dub.current.is_empty():
		mouth_pose = dub.mouth(mouth_pose)
	elif t<0.65:
		mouth_pose = Vector2.ZERO
	globe.visible = kind in ["station","flight"]
	var planet := Vector2(1020,563)
	var radius := 376.0
	if globe.visible:
		var phase := (elapsed-(130 if secret else 190))/20
		radius = lerpf(520,312,phase)
		planet += Vector2(128,-69)*(1-phase)
		globe.position = _view()*(planet-Vector2.ONE*radius*1.08)
		globe.size = _view().get_scale()*radius*2.16
		sphere.set_shader_parameter("earth",false)
		sphere.set_shader_parameter("tilt",-0.28)
		sphere.set_shader_parameter("longitude",0.31+phase*0.085)
	for star in stars:
		var p := Vector2(fposmod(star.x-elapsed*(2+int(star.y)%5),1280),star.y)
		if not globe.visible or p.distance_to(planet)>radius: draw_circle(p,1.3,Color(AQUA,0.56))
	_scene(kind,t)
	draw_rect(Rect2(-2000,90,2000,490),INK)
	draw_rect(Rect2(1280,90,2000,490),INK)
	var fade := minf(t,SHOT-t)
	if (index>0 and sequence[index-1][0]==kind and t<5) or (index+1<sequence.size() and sequence[index+1][0]==kind and t>5): fade = 1
	draw_rect(Rect2(0,90,1280,490),Color(INK,1-smoothstep(0,0.65,fade)))
	draw_rect(Rect2(-2000,-2000,5300,2090),INK)
	draw_rect(Rect2(-2000,580,5300,2200),INK)
	var heading := "L’ORDE DE MART" if secret else "EL DESPERTAR"
	_text(heading,Vector2(207,60),26,AQUA,374,true)
	_text("ESPAI · SEGÜENT",NEXT.get_center()+Vector2(0,8),19,UI.TEXT,200)
	_text("ESC · SALTA",SKIP.get_center()+Vector2(0,8),19,UI.TEXT,196)
	var speaker := crew_name(bound_id)
	if kind == "alien" or (secret and index==8) or (not secret and index in [18,19]): speaker = "Emissari"
	elif kind=="medal": speaker = "Terra"
	elif secret: speaker = "Tripulació de la Subterra"
	elif index>=17: speaker += "   ·   "+VIRTUES[person]
	_text(speaker,Vector2(640,618),21,GOLD,1120)
	_text(caption(index),Vector2(640,666),26,Color("fff0da"),1190)
	draw_rect(Rect2(40,700,1200,3),Color("284355"))
	draw_rect(Rect2(40,700,1200*elapsed/(sequence.size()*SHOT),3),AQUA)
