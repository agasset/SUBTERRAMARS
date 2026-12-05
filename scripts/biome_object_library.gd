extends RefCounted
## Read-only asset inventory for the development catalogue.
const FOLDERS={1:"oxidized",4:"crystalline",7:"glacial",10:"gardens",13:"geothermal",16:"biological",19:"threshold",20:"core"}
const LABELS={"rock":"Roca","gem":"Cristall","ore":"Jaciment","pit":"Esvoranc","ravine":"Barranc","spike":"Espigues","vein":"Veta","crack":"Esquerda","mouth":"Boca de galeria","landmark":"Formació singular","singularitats":"Fita de bioma","R1":"Paret","R2":"Paret","R3":"Paret","R4":"Paret","R5":"Paret","A01":"Paret","A02":"Paret","A03":"Paret","A04":"Paret","A05":"Paret","A06":"Paret","A07":"Paret","A08":"Paret","A09":"Paret","B01":"Paret","B02":"Paret","B03":"Paret","B04":"Paret","B05":"Paret","B06":"Paret","B07":"Paret"}
static var _entries: Dictionary={}

static func entries(biome: int) -> Array[Dictionary]:
	return preload("res://scripts/biome_art.gd").catalogue_entries(biome)

# Legacy placement inventory: preserve existing deterministic gameplay indices.
static func legacy_entries(biome: int) -> Array[Dictionary]:
	if _entries.has(biome): return _entries[biome].duplicate(true)
	var result: Array[Dictionary]=[]
	var seen: Dictionary={}
	if biome in [4,7]:
		if biome==4: _folder(result,seen,"res://assets/sprites/crystalline_new_v1","Cristal·lins exclusius")
		var mirror=preload("res://scripts/crystalline_mirror_art.gd")
		for source_entry: Dictionary in legacy_entries(1):
			var source_path: String=str(source_entry.path)
			if source_path.begins_with("res://assets/gallery_lights/") or "/ambient_variants/oxidized/pit_" in source_path:
				continue # Shared equipment and rejected ambient pits are not biome-specific copies.
			if biome==7 and "/landmark_" in source_path:
				continue # Glacial has its own approved features, not Oxidized landmarks.
			var counterpart: String = mirror.counterpart_path(source_path) if biome==4 else "res://assets/sprites/glacial_mirror_v1/"+source_path.trim_prefix("res://assets/sprites/")
			_add_mirror(result,seen,source_entry,counterpart,"Cristal·lines" if biome==4 else "Glacial")
		var wall_sources: Array[String]=mirror.wall_sources()
		if not wall_sources.is_empty(): wall_sources.remove_at(0) # R1 is the duplicate reference sample.
		for source_path: String in wall_sources:
			var mirrored_path: String=mirror.counterpart_path(source_path) if biome==4 else "res://assets/sprites/glacial_mirror_v1/"+source_path.trim_prefix("res://assets/sprites/")
			_add(result,seen,mirrored_path,"Peces de paret " + ("cristal·lines" if biome==4 else "glacials"))
		if biome==4:
			_add(result,seen,"res://assets/sprites/crystalline_mirror_v2/landmark_crystalline.png","Fita pròpia de Cristal·lines")
	if biome==10:
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/ferro/ore_01.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/ferro/ore_02.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/ferro/ore_03.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/ferro/ore_04.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/ferro/ore_05.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/ferro/ore_06.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/ferro/ore_07.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/ferro/ore_08.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/ferro/ore_09.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/ferro/ore_10.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/magnetita/ore_01.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/magnetita/ore_02.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/magnetita/ore_03.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/magnetita/ore_04.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/magnetita/ore_05.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/magnetita/ore_06.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/magnetita/ore_07.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/magnetita/ore_08.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/magnetita/ore_09.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/magnetita/ore_10.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/quars/ore_01.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/quars/ore_02.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/quars/ore_03.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/quars/ore_04.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/quars/ore_05.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/quars/ore_06.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/quars/ore_07.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/quars/ore_08.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/quars/ore_09.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/mineral_rocks/quars/ore_10.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/spike_01.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/spike_02.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/spike_03.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/spike_04.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/spike_05.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/spike_06.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/spike_07.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/spike_08.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/spike_09.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/spike_10.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/gem_01.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/gem_02.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/gem_03.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/gem_04.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/gem_05.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/gem_06.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/gem_07.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/gem_08.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/gem_09.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/ambient_variants/oxidized/gem_10.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/A07_transicio_erosionada.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/A08_cantonada_interior.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/A09_terminacio_estreta.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/B01_recta_curta.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/B02_recta_mitjana.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/B03_recta_llarga.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/B04_corba_suau_esquerra.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/B05_corba_suau_dreta.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/B06_transicio_esquerra.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/B07_transicio_dreta.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/R2_estratificada.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/R3_fracturada.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/R4_erosionada.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/R5_amb_cavitat.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/A01_recta_estratificada.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/A02_recta_irregular.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/A03_transicio_suau.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/A04_corba_suau_dreta.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/A05_recta_curta.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/walls/oxidized_hd/variants/A06_recta_mitjana.png","Peces de paret Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_final/oxidized/vein_01.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/vein_02.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/vein_03.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/vein_04.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/vein_05.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/vein_06.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/vein_07.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/vein_08.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/vein_09.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/vein_10.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_final/oxidized/ravine_01.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/ravine_02.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/ravine_03.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/ravine_04.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/ravine_05.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/ravine_06.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/ravine_07.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/ravine_08.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/ravine_09.png","Oxidades · adaptat a Jardins (provisional)")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/ravine_10.png","Oxidades · adaptat a Jardins (provisional)")
		for i in range(1,11):
			_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/crack_%02d.png" % i,"Oxidades · adaptat a Jardins (provisional)")
		for i in range(1,11):
			_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/rock_%02d.png" % i,"Oxidades · adaptat a Jardins")
		_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_final/oxidized/pit_01.png","Oxidades · adaptat a Jardins")
		for i in range(2,11):
			_add(result,seen,"res://assets/sprites/gardens_mirror_v1/environment_hd/oxidized/pit_%02d.png" % i,"Oxidades · adaptat a Jardins")
		for i in range(1,13):
			_add(result,seen,"res://assets/sprites/gardens_mirror_v1/gallery_entrances/oxidized/variants/natural_open_%02d.png" % i,"Oxidades · adaptat a Jardins (provisional)")
		for i in range(1,7):
			_add(result,seen,"res://assets/sprites/gardens_mirror_v1/gallery_entrances/oxidized/variants/natural_back_%02d.png" % i,"Oxidades · adaptat a Jardins (provisional)")
		for filename in ["01_entrada_natural.png","05_tunel_quars.png","06_galeria_mineral.png"]:
			_add(result,seen,"res://assets/sprites/gardens_mirror_v1/gallery_entrances/oxidized/" + filename,"Oxidades · adaptat a Jardins (provisional)")
	if biome==1:
		for path in preload("res://scripts/approved_environment_art.gd").TEXTURES:
			_add(result,seen,path,"Biblioteca mestra")
		_add(result,seen,"res://assets/sprites/base_coves_oxidades_arran_terra.png","Base inicial")
		for family in ["terra", "paret", "coberta"]:
			for i in range(1,4): _add(result,seen,"res://assets/textures/oxidades/%s_%02d.png" % [family,i],"Materials Oxidades")
	var name: String=FOLDERS[biome]
	if biome not in [4,7,10]:
		for collection in ["environment_hd","rocks","ravines","ground_veins","ambient_variants","gallery_entrances"]:
			_folder(result,seen,"res://assets/sprites/%s/%s" % [collection,name],collection)
	# Keep versions visible for review; source labels distinguish old candidates
	# from the approved set. This inventory never assigns them to a room.
	if biome not in [4,7,10]:
		for collection in ["environment_hires_v2","environment_hires_v3","environment_hires_v4","environment_hires_v5"]:
			_folder(result,seen,"res://assets/sprites/%s/%s" % [collection,name],collection+" · variant")
	for path in ["res://assets/gallery_lights/gallery_lamp_option_d_on.png","res://assets/gallery_lights/gallery_lamp_option_d_off.png"]:
		_add(result,seen,path,"Equip compartit")
	var name_counts: Dictionary={}
	for entry in result:
		name_counts[entry.get("name","")]=int(name_counts.get(entry.get("name",""),0))+1
	var name_ordinals: Dictionary={}
	for i in range(result.size()):
		var entry: Dictionary=result[i]
		var original_name: String=entry.get("name","")
		if int(name_counts.get(original_name,0))>1:
			var ordinal: int=int(name_ordinals.get(original_name,0))+1
			name_ordinals[original_name]=ordinal
			if ordinal>1:
				# Keep the old visible numbering stable when a selected duplicate is removed.
				if original_name=="spike 01" and str(entry.get("path","")).contains("environment_hires_v4/"): ordinal=4
				entry["name"]="%s · variant %d" % [original_name,ordinal]
			result[i]=entry
	# Keep related assets together by their established in-game category, even
	# when their source files live in separate technical collections.
	result.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		var category_order: Array[String]=["Cristall","Esvoranc","Espigues","Roca","Jaciment","Barranc","Veta","Esquerda","Formació singular","Altres"]
		var a_category: String=a.get("category","Altres")
		var b_category: String=b.get("category","Altres")
		var a_rank: int=category_order.find(a_category)
		var b_rank: int=category_order.find(b_category)
		if a_rank!=b_rank: return a_rank<b_rank
		if a.get("name","")!=b.get("name",""): return a.get("name","")<b.get("name","")
		return a.get("pack","")<b.get("pack","")
	)
	_entries[biome]=result
	return result.duplicate(true)

static func _folder(result: Array[Dictionary],seen: Dictionary,path: String,pack: String) -> void:
	var names:=DirAccess.get_files_at(path) if DirAccess.dir_exists_absolute(path) else PackedStringArray()
	names.sort()
	for filename in names:
		var clean:=filename.trim_suffix(".remap")
		if clean.ends_with(".png"): _add(result,seen,path.path_join(clean),pack)

static func _add(result: Array[Dictionary],seen: Dictionary,path: String,pack: String) -> void:
	if seen.has(path) or not ResourceLoader.exists(path): return
	seen[path]=true
	var stem:=path.get_file().get_basename()
	var category: String=stem.get_slice("_",0)
	if path.contains("/gallery_entrances/"): category="mouth"
	if path.contains("/walls/oxidized_hd/"): category=stem.get_slice("_",0)
	result.append({"path":path,"name":stem.replace("_"," "),"category":LABELS.get(category,"Altres"),"pack":pack})

static func _add_mirror(result: Array[Dictionary],seen: Dictionary,source_entry: Dictionary,path: String,biome_name: String) -> void:
	if seen.has(path) or not ResourceLoader.exists(path): return
	seen[path]=true
	result.append({"path":path,"name":source_entry.get("name",path.get_file().get_basename()),"category":source_entry.get("category","Altres"),"pack":"Oxidades · adaptat a " + biome_name})
