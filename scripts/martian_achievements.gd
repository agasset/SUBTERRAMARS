extends RefCounted
## Subterra: Mars — 20 persistent per-profile achievements.
## The IDs are stable Steamworks API names to configure in the Steam partner portal.
## Image array order must match DATA exactly.
const DATA = [
	{"id": "SM_FIRST_DESCENT", "title": "Primer Descens", "description": "Entra per primera vegada a l’estrat −1."},
	{"id": "SM_FIRST_SCAN", "title": "Escàner Activat", "description": "Completa el primer escaneig biològic."},
	{"id": "SM_FIRST_PHOTO", "title": "Fotògraf de Camp", "description": "Fes la primera fotografia d’una espècie marciana."},
	{"id": "SM_FIRST_FLORA", "title": "Botànic Marcià", "description": "Analitza una espècie de flora marciana."},
	{"id": "SM_FIRST_FAUNA", "title": "Zoòleg Marcià", "description": "Analitza una espècie de fauna marciana."},
	{"id": "SM_MINER_10", "title": "Miner Expert", "description": "Extreu minerals de 10 vetes al llarg de les teves expedicions."},
	{"id": "SM_MAP_10_ROOMS", "title": "Cartògraf", "description": "Escaneja 10 sales de les cavernes marcianes."},
	{"id": "SM_FIRST_RELIC", "title": "Primera Relíquia", "description": "Recupera una relíquia d’una antiga civilització marciana."},
	{"id": "SM_RELIC_RESEARCH", "title": "Ecos del Passat", "description": "Analitza tres relíquies a la base i descobreix el teletransport."},
	{"id": "SM_FIRST_TELEPORT", "title": "Salt Experimental", "description": "Completa el primer viatge entre dos portals de teletransport."},
	{"id": "SM_NEXT_BIOME", "title": "Bioma Nou", "description": "Accedeix al segon bioma de les coves marcianes."},
	{"id": "SM_ADVANCED_BASE", "title": "Base Avançada", "description": "Arriba a la base d’un bioma posterior al primer."},
	{"id": "SM_ROCKFALL_SURVIVOR", "title": "Sobreviure al Despreniment", "description": "Sobreviu a un despreniment que t’hagi ferit i retira les roques."},
	{"id": "SM_FIRST_REPAIR", "title": "Sistema Reparat", "description": "Repara amb èxit una peça de l’equipament malmesa."},
	{"id": "SM_PREDATOR_KILL", "title": "Caçador de Depredadors", "description": "Abat un depredador amb el projector de polsos."},
	{"id": "SM_FERRIC_TRACE", "title": "Rastre Desxifrat", "description": "Analitza un organisme que requeria el filtre fèrric de l’escàner."},
	{"id": "SM_THREE_BEACONS", "title": "Xarxa de Balises", "description": "Mantén tres balises instal·lades simultàniament."},
	{"id": "SM_DEPTH_10", "title": "Profunditat 10", "description": "Arriba a l’estrat −10 en una expedició."},
	{"id": "SM_FINAL_GATE", "title": "Portal Obert", "description": "Reuneix les 20 relíquies i activa l’accés final de l’estrat −19."},
	{"id": "SM_MARS_CORE", "title": "Cor de Mart", "description": "Completa la investigació definitiva a l’estrat −20."},
]
const ICONS = [
	preload("res://assets/achievements/achievement_01.png"),
	preload("res://assets/achievements/achievement_02.png"),
	preload("res://assets/achievements/achievement_03.png"),
	preload("res://assets/achievements/achievement_04.png"),
	preload("res://assets/achievements/achievement_05.png"),
	preload("res://assets/achievements/achievement_06.png"),
	preload("res://assets/achievements/achievement_07.png"),
	preload("res://assets/achievements/achievement_08.png"),
	preload("res://assets/achievements/achievement_09.png"),
	preload("res://assets/achievements/achievement_10.png"),
	preload("res://assets/achievements/achievement_11.png"),
	preload("res://assets/achievements/achievement_12.png"),
	preload("res://assets/achievements/achievement_13.png"),
	preload("res://assets/achievements/achievement_14.png"),
	preload("res://assets/achievements/achievement_15.png"),
	preload("res://assets/achievements/achievement_16.png"),
	preload("res://assets/achievements/achievement_17.png"),
	preload("res://assets/achievements/achievement_18.png"),
	preload("res://assets/achievements/achievement_19.png"),
	preload("res://assets/achievements/achievement_20.png"),
]

static func info(api_id: String) -> Dictionary:
	for row in DATA:
		if str(row["id"]) == api_id:
			return row
	return {}

static func icon(api_id: String) -> Texture2D:
	for index in range(DATA.size()):
		if str(DATA[index]["id"]) == api_id:
			return ICONS[index]
	return null
