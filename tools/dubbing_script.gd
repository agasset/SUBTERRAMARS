extends SceneTree

const D := preload("res://scripts/dubbing.gd")
const Intro := preload("res://scripts/mission_intro.gd")
const Ending := preload("res://scripts/mission_ending.gd")
const Memory := preload("res://scripts/mission_memory.gd")
const Death := preload("res://scripts/death_memory.gd")
const Earth := preload("res://scripts/earth_transmission.gd")
var lines := {}

func _initialize() -> void:
	var film := Ending.new()
	for i in 6:
		var id: String = Intro.IDS[i]
		var actor: String = D.CREW[i]
		for j in Intro.CAPTIONS.size():
			add(D.opening(i,j),Intro.CAPTIONS[j],Intro.CUTS[j+1]-Intro.CUTS[j])
		film.person = i
		for secret in [false,true]:
			film.secret = secret
			film.sequence = Ending.SECRET if secret else Ending.MAIN
			for j in film.sequence.size(): add(D.ending(i,secret,j),film.caption(j),Ending.SHOT)
		for j in 3:
			var captions := Memory.captions(film,id,true,j)
			var split := 5.16 if j==2 else 4.0
			for part in 2: add(D.dream(i,j,part),captions[part],split if part==0 else 9.0-split)
			add(D.key(actor,"trasllat",j),Memory.FLIGHTS[j],4)
			add(D.key(actor,"mort",j),Death.line_for(id,j),4)
		add(D.key("terra","informe",i),Intro.crew_name(id)+", hem rebut l’informe.",4)
	for j in 2: add(D.key("terra","autoritzacio",j),D.THANKS+" "+D.AUTHORIZATION[j],8)
	for j in Earth.NOTES.size(): add(D.key("terra","estrats",j),Earth.fragment(j+1),8)
	for j in Earth.SPECIAL: add(D.key("terra","biomes",j-1),Earth.fragment(-j),6)
	film.cover.free()
	film.globe.free()
	film.free()
	var file := FileAccess.open("res://tmp/guio.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(lines,"\t"))
	file.close()
	print("DUBBING SCRIPT ",lines.size())
	quit()

func add(path: String,line: String,seconds: float) -> void:
	if lines.has(path): assert(lines[path].text==line)
	lines[path] = {"text":line,"seconds":snappedf(seconds-0.32,0.01)}
