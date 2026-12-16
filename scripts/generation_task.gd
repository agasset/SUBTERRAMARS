extends RefCounted
# V153: generació en segon fil. Cap Node/Control es toca des del fil.
const Generator = preload("res://scripts/world_generator.gd")
var _thread: Thread = Thread.new()
var _mutex: Mutex = Mutex.new()
var _percent: float = 0.0
var _phase: String = "Creant sales i galeries"
var _completed: bool = false
var _result: Dictionary = {}

func start(seed_value: int, final_level: bool, biome: int, larger_rooms: bool = true) -> Error:
	return _thread.start(_execute.bind(seed_value, final_level, biome, larger_rooms))

func _execute(seed_value: int, final_level: bool, biome: int, larger_rooms: bool) -> void:
	var generated: Dictionary = Generator.generate(seed_value, final_level, biome, Callable(self, "_set_progress"), larger_rooms)
	_mutex.lock()
	_result = generated
	_completed = true
	_mutex.unlock()

func _set_progress(percent: float, phase: String) -> void:
	_mutex.lock()
	_percent = percent
	_phase = phase
	_mutex.unlock()

func snapshot() -> Dictionary:
	_mutex.lock()
	var state := {"percent": _percent, "phase": _phase, "completed": _completed}
	_mutex.unlock()
	return state

func finish() -> Dictionary:
	_thread.wait_to_finish()
	_mutex.lock()
	var result := _result
	_mutex.unlock()
	return result
