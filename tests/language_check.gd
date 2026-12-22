extends SceneTree

const Language = preload("res://scripts/game_language.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var seen := {}
	for row in Language.CATALOG.ROWS.split("\n", false):
		var fields := row.split("|")
		assert(fields.size() == 3, row)
		var key := fields[0].to_lower().replace("'", "’")
		assert(not seen.has(key), key)
		seen[key] = true
		for field in fields:
			assert(not field.is_empty() and field.count("#") == key.count("#"), row)
			assert(field.count("%s") == key.count("%s") and field.count("%d") == key.count("%d"), row)
	var game = preload("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var initial: int = game.game_language.active
	assert(is_instance_valid(game.title_screen))
	var picker: OptionButton = game.language_picker
	assert(picker.item_count == 3)
	for index in [1,2,0]:
		picker.select(index)
		picker.item_selected.emit(index)
		for frame in 4: await process_frame
		assert(game.tr("OPCIONS") == ["OPCIONS","OPCIONES","OPTIONS"][index], game.tr("OPCIONS"))
		assert(game.tr("Sala 07 · 45% escanejat") == ["Sala 07 · 45% escanejat","Sala 07 · 45% Escaneado","Room 07 · 45% Scanned"][index],game.tr("Sala 07 · 45% escanejat"))
		assert(game.game_language.saved_index() == index)
		assert(game.tr("Estrat −12") == ["Estrat −12","Estrato −12","Layer −12"][index])
		assert(game.tr("✓ Certificat") == ["✓ Certificat","✓ Certificado","✓ Certified"][index])
		var cfg := ConfigFile.new()
		assert(cfg.load(Language.CONFIG) == OK and cfg.get_value("interface","language") == Language.LANGUAGES[index])
		await _shot("title",index)
		game.map_options_window.popup_centered()
		await _shot("options",index)
		game.map_options_window.hide()
		await process_frame
	game.game_language.switch(initial)
	print("LANGUAGES_OK ",seen.size())
	game.queue_free()
	for frame in 4: await process_frame
	quit()

func _shot(id: String,index: int) -> void:
	if DisplayServer.get_name() == "headless": return
	for frame in 4: await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.resize(1440,roundi(image.get_height()*1440.0/image.get_width()),Image.INTERPOLATE_LANCZOS)
	assert(image.save_png("res://tmp/locale_"+Language.LANGUAGES[index]+"_"+id+".png")==OK)
