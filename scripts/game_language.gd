extends Translation

const LANGUAGES := ["ca", "es", "en"]
const NAMES := ["Català", "Español", "English"]
const CONFIG := "user://language.cfg"
const CATALOG := preload("res://scripts/locale_catalog.gd")
var entries := {}
var cache := {}
var numbers := RegEx.create_from_string("[0-9]+")
var readout := RegEx.create_from_string("^([+−~]?[0-9]+(?:/[0-9]+)?%? )?(.+?)( [−+-]?[0-9]+(?:/[0-9]+)?%?(?: u)?)?$")
var active := -1

func initialize() -> void:
	switch(saved_index(), false)

func saved_index() -> int:
	var settings := ConfigFile.new()
	var code := "ca"
	if settings.load(CONFIG) == OK:
		code = str(settings.get_value("interface", "language", "ca"))
	return maxi(0, LANGUAGES.find(code))

func switch(index: int, save := true) -> void:
	if index == active or index < 0 or index >= LANGUAGES.size(): return
	if active > 0: TranslationServer.remove_translation(self)
	active = index
	cache.clear()
	entries.clear()
	locale = LANGUAGES[index]
	if index > 0:
		for row in CATALOG.ROWS.split("\n", false):
			var fields := row.split("|")
			entries[fields[0].to_lower().replace("'", "’")] = fields[index]
		TranslationServer.add_translation(self)
	TranslationServer.set_locale(locale)
	if save:
		var settings := ConfigFile.new()
		settings.set_value("interface", "language", locale)
		if settings.save(CONFIG) != OK: push_warning("Could not save interface language")

func _get_message(src_message: StringName, _context: StringName) -> StringName:
	if cache.has(src_message): return cache[src_message]
	var source := String(src_message)
	var translated := _translate(source)
	if cache.size() >= 4096: cache.clear()
	var result := StringName(translated if source != translated else "")
	cache[src_message] = result
	return result

# Translate composed UI readouts at rendering time. Gameplay still receives the
# original keys, including equipment IDs, tab names and unmodified save data.
func _translate(source: String) -> String:
	var key := source.to_lower().replace("'", "’")
	if entries.has(key):
		return String(entries[key]).to_upper() if source == source.to_upper() else entries[key]
	for sep in ["\n", " · ", "  ", " / ", ": ", " → ", " | "]:
		if sep in source:
			var parts := source.split(sep)
			for i in parts.size(): parts[i] = _translate(parts[i])
			return sep.join(parts)
	var trimmed := source.strip_edges()
	if trimmed.is_empty(): return source
	if trimmed != source: return source.replace(trimmed, _translate(trimmed))
	var pattern := numbers.sub(key, "#", true)
	if entries.has(pattern):
		var value: String = entries[pattern]
		for hit in numbers.search_all(source):
			var pos := value.find("#")
			if pos < 0: return source
			value = value.left(pos) + hit.get_string() + value.substr(pos + 1)
		return value.to_upper() if source == source.to_upper() else value
	if pattern != key:
		var match_data := readout.search(source)
		if match_data:
			var title := match_data.get_string(2)
			if entries.has(title.to_lower()):
				return match_data.get_string(1) + _translate(title) + match_data.get_string(3)
	for prefix in ["└─ ", "↑ ", "↓ ", "▧ ", "⚠ ", "● ", "○ ", "✓ ", "★ ", "! ", "Ⅱ ", "↶ ", "× ", "+ "]:
		if source.begins_with(prefix): return prefix + _translate(source.substr(prefix.length()))
	return source
