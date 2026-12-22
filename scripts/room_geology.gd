extends RefCounted

## Paràmetres visuals locals. La mateixa llavor produeix el mateix relleu
## tant si es genera la malla com si es recupera del disc.
enum Formation { LEGACY, PLATES, BEDS, FRACTURED }
var formation: Formation
var erosion: float
var fracture: float
var bedding: float
var sediment: float
var vault: float
var dip: Vector2
var spacing: float
var phase: float

func _init(world_seed: int, depth: int, room_id: int) -> void:
	# Una permutació per grup de tres, independent de l'ordre de descoberta.
	var key := hash([world_seed, depth, floori(room_id / 3.0), "formation"])
	var step := 1 if (key & 8) == 0 else -1
	formation = (1 + posmod(key % 3 + step * (room_id % 3), 3)) as Formation
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([world_seed, depth, room_id, "geology_v1"])
	erosion = rng.randf_range(0.12, 0.88)
	fracture = clampf(rng.randf_range(0.18, 1.0) - 0.28 * erosion, 0.08, 1.0)
	bedding = rng.randf_range(0.25, 1.0)
	sediment = 0.5 * erosion + 0.35 * fracture + rng.randf_range(0.0, 0.15)
	vault = rng.randf_range(0.84, 1.18)
	dip = Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(0.07, 0.24)
	spacing = rng.randf_range(8.5, 16.0)
	phase = rng.randf_range(0.0, 1.0)

func shelf(point: Vector2, height: float) -> float:
	var level := (height + point.dot(dip)) / spacing + phase
	var ridge := absf(level - floorf(level) - 0.5) * 2.0
	return smoothstep(0.18, 0.62 + erosion * 0.32, ridge)
