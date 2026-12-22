extends RefCounted

const CREW := ["daniel","elena","kenji","amara","gabriel","maya"]
const THANKS := "Cartografia completa. La Terra us agraeix la feina."
const AUTHORIZATION := ["Autoritzem la millora de l’equip.","Tres estrats. Un sol senyal. Escolteu-lo."]
const INTRO := ["daniel","terra","daniel","maya","elena","maya","daniel","maya","maya"]
const SECRET := ["daniel","amara","gabriel","daniel","elena","emissari","emissari","emissari","emissari","daniel","kenji","terra","gabriel","maya","amara"]

static func key(actor: String, scene: String, index: int) -> String:
	return "%s/%s/%02d" % [actor,scene,index+1]

static func opening(person: int, index: int) -> String:
	return key(INTRO[index] if index<INTRO.size() else CREW[maxi(person,0)],"introduccio",index)

static func ending(person: int, secret: bool, index: int) -> String:
	if secret: return key(SECRET[index],"orde_de_mart",index)
	if index==13: return key("emissari","despertar",index)+"_"+CREW[person]
	return key("emissari" if index in [8,10,15,16,18,19] else CREW[person],"despertar",index)

static func dream(person: int, memory: int, part: int) -> String:
	if memory==1 and part==1: return "emissari/somnis/04_"+CREW[person]
	return key(CREW[person],"somnis",memory*2+part)

var language := "ca"
var current := ""
var player: AudioStreamPlayer
const BUS := "Subterra_Doblatge"
var level := 0.0

static func ensure_bus() -> int:
	var index := AudioServer.get_bus_index(BUS)
	if index<0:
		AudioServer.add_bus()
		index = AudioServer.bus_count-1
		AudioServer.set_bus_name(index,BUS)
	return index

func track_path(line: String) -> String:
	for folder in ["user://doblatge/%s/actors","res://assets/doblatge/%s/actors","res://assets/doblatge/%s/ia"]:
		var path: String = (folder%language)+"/"+line+".wav"
		if ResourceLoader.exists(path) or FileAccess.file_exists(path): return path
	return ""

func stop() -> void:
	if is_instance_valid(player):
		player.stop()
		player.stream = null
	current = ""
	level = 0.0

func play(parent: Node, line: String) -> void:
	if current==line or language.is_empty(): return
	stop()
	current = line
	var path := track_path(line)
	if path.is_empty(): return
	var wav := load(path) as AudioStreamWAV if ResourceLoader.exists(path) else AudioStreamWAV.load_from_file(path)
	if wav==null: return
	if not is_instance_valid(player):
		player = AudioStreamPlayer.new()
		ensure_bus()
		player.bus = BUS
		parent.add_child(player)
	player.stream = wav
	player.play()

func active() -> bool:
	return is_instance_valid(player) and player.playing

# The dedicated bus also meters compressed imports and replacement takes.
func mouth(fallback: Vector2) -> Vector2:
	if not is_instance_valid(player) or player.stream==null: return fallback
	if not active(): return Vector2.ZERO
	var bus := AudioServer.get_bus_index(BUS)
	if bus<0: return fallback
	var peak := maxf(AudioServer.get_bus_peak_volume_left_db(bus,0),AudioServer.get_bus_peak_volume_right_db(bus,0))
	level = lerpf(level,smoothstep(-36,-5,peak),0.52)
	return Vector2(level, maxf(0.72,fallback.y))
