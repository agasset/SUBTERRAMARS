extends RefCounted

# Delay and duration in ms, frequency sweep in Hz, tone and filtered noise gains.
const LAYERS := {
	"lamp_arc": [[0,14,3100,780,.32,.72],[8,23,1630,430,.19,.56],[29,11,3300,910,.24,.68],[41,38,790,170,.11,.32]],
	"stone_roll": [[0,33,473,294,.24,.64],[12,47,1147,820,.10,.41],[29,46,242,176,.09,.26]],
	"menu_open": [[0,110,310,525,.30,.15],[45,100,630,660,.19,0]],
	"menu_close": [[0,112,495,270,.32,.14]],
	"menu_tab": [[0,42,640,450,.35,.22],[31,55,880,820,.20,0]],
	"menu_on": [[0,32,390,180,.45,.52],[29,72,820,910,.27,0]],
	"menu_off": [[0,32,380,155,.45,.52],[29,72,510,400,.27,0]],
	"menu_tick": [[0,36,595,430,.29,.26]],
	"battery": [[0,75,240,90,.52,.52],[75,46,850,390,.31,.60],[109,162,730,1150,.24,.04]],
	"pulse_cell": [[0,85,195,72,.54,.50],[69,53,652,230,.38,.48],[115,229,290,910,.34,.06],[185,165,840,1340,.13,0]],
	"repair": [[0,48,610,250,.32,.69],[55,42,680,320,.27,.54],[102,39,740,440,.30,.49],[169,110,230,87,.55,.49],[185,165,1320,1290,.14,0]],
	"oxygen": [[0,68,335,120,.41,.64],[36,403,1280,790,.04,.62],[308,85,250,95,.29,.46]],
	"medkit": [[0,59,630,280,.29,.65],[36,171,880,880,.19,.31],[135,139,1174,1174,.22,0]],
	"sample": [[0,90,1320,1080,.18,.43],[85,120,320,160,.43,.50],[92,138,1780,1760,.13,0]],
	"research": [[0,53,480,550,.31,.23],[51,114,830,880,.22,0]],
	"unlock": [[0,150,554,554,.26,0],[69,157,830,830,.23,0],[142,262,1108,1108,.21,0]],
	"fabricate": [[0,126,185,72,.52,.52],[79,92,730,250,.31,.49],[142,203,620,622,.24,0],[217,208,932,932,.18,0]],
	"beacon": [[0,131,210,74,.47,.56],[122,175,1140,1140,.25,0],[330,166,1140,1140,.12,0]],
	"flora_scan": [[0,181,530,554,.27,.20],[81,210,808,830,.24,.09],[167,238,1080,1108,.18,.06]],
	"fauna_scan": [[0,98,480,740,.28,.18],[99,96,480,740,.26,.14],[184,204,940,988,.22,.07]],
	"leaves": [[0,270,280,190,.025,.46],[121,350,240,165,.03,.55],[311,192,370,210,.02,.32]],
	"chirp": [[0,126,1260,1850,.22,.15],[25,88,2490,3330,.05,.05],[179,171,1580,970,.19,.12]],
}

static func build(kind: String) -> AudioStreamWAV:
	const RATE := 16000
	var rng := RandomNumberGenerator.new()
	rng.seed = kind.hash()
	var mix := PackedFloat32Array()
	for layer in LAYERS[kind]:
		var start := int(layer[0])*16
		var count := int(layer[1])*16
		mix.resize(maxi(mix.size(),start+count))
		var low := 0.0
		var phase := 0.0
		var attack := 0.18 if kind in ["leaves","chirp"] else 0.045
		for i in count:
			var t := float(i)/count
			phase += TAU*lerpf(layer[2],layer[3],t)/RATE
			var noise := rng.randf_range(-1,1)
			low += (noise-low)*0.38
			var env := smoothstep(0,attack,t)*(1.0-t)*(1.0-t)
			mix[start+i] += env*(sin(phase)*layer[4]+low*layer[5])
	var data := PackedByteArray()
	data.resize(mix.size()*2)
	for i in mix.size():
		data.encode_s16(i*2,roundi(clampf(mix[i],-1,1)*32767))
	var clip := AudioStreamWAV.new()
	clip.mix_rate = RATE
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.data = data
	return clip
