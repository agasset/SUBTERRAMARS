extends SceneTree

const Art = preload("res://scripts/biome_art.gd")
const Objects = preload("res://scripts/biome_object_library.gd")

func _initialize():
	var master := FileAccess.open("res://docs/biome_art_master_205.csv", FileAccess.READ)
	master.get_csv_line(";")
	var errors := 0
	for id in range(1,206):
		var row := master.get_csv_line(";")
		if row.size()!=5 or int(row[0])!=id or row[2]!=Art.CATEGORIES[id] or Art.object_id_for_source("res://"+row[3])!=id or row[4]!="objects/%03d.png"%id or row[3].get_file().get_basename()!=Art.MASTER_NAMES[id]:
			print("MASTER mismatch ",row)
			errors+=1
	DirAccess.make_dir_recursive_absolute("res://tmp/art634")
	var report := FileAccess.open("res://tmp/art634/assets.csv",FileAccess.WRITE)
	report.store_line("profile;id;width;height;x;y;w;h;alpha;duplicate")
	var seen := {}
	for p in [1,10,7,4,13,16,19,20]:
		var count := 0
		for e in Objects.entries(p):
			var path := str(e.path)
			var key := path.get_file().get_basename()
			var sprite := key.is_valid_int()
			var tex := Art.object_texture(p,int(key)) if sprite else Art.material_texture(p,key.get_slice("_",0),int(key.right(2)))
			if tex==null:
				if FileAccess.file_exists(path) or e.present or p<=13:
					print("LOAD ",path)
					errors+=1
				continue
			count+=1
			var img := Image.new()
			if img.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
				print("PNG ",path)
				errors+=1
				continue
			var rect := img.get_used_rect()
			var size_ok := img.get_size()==Vector2i(512,512)
			if not sprite and p in [1,13] and key.begins_with("paret_") and img.get_size()==Vector2i(1024,1024):
				print("V4 size exception 1024 ",path)
				size_ok=true
			var format_ok := img.detect_alpha()!=Image.ALPHA_NONE if sprite else size_ok
			if tex.resource_path!=path or tex.get_size()!=Vector2(img.get_size()) or not rect.has_area() or not format_ok:
				print("INVALID ",path)
				errors+=1
			img.convert(Image.FORMAT_RGBA8)
			var digest := HashingContext.new()
			digest.start(HashingContext.HASH_SHA256)
			digest.update(img.get_data())
			var fingerprint := str(img.get_size())+digest.finish().hex_encode()
			report.store_line("%s;%s;%d;%d;%d;%d;%d;%d;%d;%s"%[Art.PROFILES[p],key,img.get_width(),img.get_height(),rect.position.x,rect.position.y,rect.size.x,rect.size.y,img.detect_alpha(),seen.get(fingerprint,"")])
			seen[fingerprint]=str(Art.PROFILES[p])+"/"+key
		var aliases := {}
		for item in Objects.legacy_entries(p):
			var id := Art.object_id_for_source(item.path)
			if id>0: aliases[id]=int(aliases.get(id,0))+1
		print(Art.PROFILES[p]," loaded=",count," mouths=",Art.has_natural_mouths(p)," legacy=",Objects.legacy_entries(p).size()," mapped=",aliases.size()," unique=",aliases.values().count(1))
	print("AUDIT errors=",errors)
	quit(int(errors>0))
