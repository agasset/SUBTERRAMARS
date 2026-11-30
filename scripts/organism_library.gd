extends RefCounted
## Fifty structural templates per group; compatible parts remain recombinable.
const Traits=preload("res://scripts/organism_traits.gd")
const BIOMES=[1,4,7,10,13,16,19,20]
const ANIMAL_PLANS=["Cuirassat","Segmentat","Aràcnid","Cranc","Rèptil","Escorpí","Limac","Mantis","Disc","Eruga"]
const PLANT_PLANS=["Falguera","Roseta","Corall","Coixinet","Fong","Calze","Liana","Canyís","Bulb","Arbust"]
const ADAPTATIONS=["laminar","ramificat","crestut","filamentós","nodular"]
const FAMILIES={1:["falguera","escarabat"],4:["coral_prismatic","isopode_cristalli"],7:["molsa_glacial","isopode_glacial"],10:["falguera_jardi","escarabat_jardi"],13:["coral_termic","escarabat_termic"],16:["molsa_abissal","isopode_abissal"],19:["coral_llindar","escarabat_llindar"],20:["falguera_nucli","isopode_nucli"]}
const PALETTES={
	1:["b76d46","d89a60","996141","c58b64","dcbe87"],
	4:["68bbc9","a2e0e5","80aebf","d3ece6","70d4c9"],
	7:["b7e9ee","81b8dc","e5f4ee","87d1dc","b4cadf"],
	10:["7ac178","badb86","599d91","dfb16f","a9d3a3"],
	13:["d8794c","e9af63","b35642","e6c38b","ae7666"],
	16:["689baf","8ad3c9","b2c4db","6ca7bd","d1e6d8"],
	19:["c4ae70","e1d4a5","7fafab","c5996b","a4b6b3"],
	20:["d9ebe7","8cd8d3","e7d6ab","b9cfdf","a6d7ba"]}

static func specimen(animal: bool, index: int, biome: int, family: String="") -> String:
	assert(index>=0 and index<50 and biome in BIOMES)
	var traits: Dictionary=Traits.ANIMAL if animal else Traits.PLANT
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash(["organism_library_v3",animal,index,biome])
	var id:=Traits.roll(FAMILIES[biome][1 if animal else 0] if family.is_empty() else family,traits,rng)
	var fields:=id.split("~")
	fields[1]="3"
	# Base traits are encoded as before; structural plan and adaptation are extra.
	return "~".join(fields)+"~%d~%d~%d" % [index/5,index%5,biome]

static func roll(family: String, animal: bool, biome: int, rng: RandomNumberGenerator) -> String:
	# Biome-specific frequency biases without restricting the reusable part set.
	var preferred: Dictionary={1:[0,1,3,9],4:[0,2,5,8],7:[4,6,9,0],10:[2,6,7,9],13:[0,3,5,7],16:[1,6,8,5],19:[3,4,7,8],20:[1,4,6,8]}
	var plan: int=rng.randi_range(0,9)
	if rng.randf()<0.65: plan=preferred[biome][rng.randi_range(0,3)]
	var fields:=Traits.roll(family,Traits.ANIMAL if animal else Traits.PLANT,rng).split("~")
	fields[1]="3"
	return "~".join(fields)+"~%d~%d~%d" % [plan,rng.randi_range(0,4),biome]

static func title(animal: bool,index: int) -> String:
	return "%02d · %s %s" % [index+1,(ANIMAL_PLANS if animal else PLANT_PLANS)[index/5],ADAPTATIONS[index%5]]

static func tint(recipe: Dictionary) -> Color:
	return Color(PALETTES.get(int(recipe.get("origin_biome",1)),PALETTES[1])[int(recipe.get("adaptation",0))])
