extends RefCounted

const PILOT_PATH := "res://assets/sprites/organismes_oxidades_v1.png"
const WALK_PATH := "res://assets/sprites/fauna_oxidades_marxa_v1.png"
const WALK_ROWS := {"escarabat_bola": 0, "llangardaix_fissures": 1, "depredador_oxidat": 2}
const PILOT_COLUMNS := {"ventall_coure": 0, "bulbs_polsants": 1, "escarabat_bola": 2, "llangardaix_fissures": 3, "depredador_oxidat": 4}
const FLORA_A := ["ventall_coure","bulbs_polsants","zarcells_rovellats","roseta_violeta","gerra_esberlada","liquen_ramat","cinta_coure","bolet_estriat","falguera_espiral","esbarzer_vidriat"]
const FLORA_B := ["flors_fanal","molsa_escarlata","corall_ratllat","jonc_blau","ventall_argentat","enfiladissa_reticulada","llavor_ambre","noduls_turquesa","cactus_rovell","falguera_estel"]
const FAUNA_A := ["escarabat_bola","llangardaix_fissures","eri_sorra","sauri_cec","cranc_cian","milpeus_coure","saltador_taronja","arna_vellut","cargol_fossil","escarabat_banya"]
const FAUNA_B := ["amfibi_pallit","excavador_escut","geco_tacat","isopode_cupula","grill_ratllat","salamandra_dues_cues","cargol_argentat","tortuga_carbo","escorpi_cua_curta","ratoli_cuirassat"]
const PREDATORS := ["depredador_oxidat","depredador_centpeus_fosc","depredador_sauri_ferre","depredador_escorpi_plat","depredador_aranya_pissarra","depredador_gola_roja","depredador_banya_bronze","depredador_urpa_negra","depredador_cranc_serra","depredador_bracos_llargs"]
const ATLAS_GROUPS := {"flora_a": FLORA_A, "flora_b": FLORA_B, "fauna_a": FAUNA_A, "fauna_b": FAUNA_B, "predators": PREDATORS}
const WALK_GROUPS := {"fauna_a": FAUNA_A, "fauna_b": FAUNA_B, "predators": PREDATORS}
const CRYSTAL_FLORA_A := ["ventall_quars","perles_geoda","coral_prismatic","campanes_ametista","liquen_plata","cinta_seleni","roseta_iridescent","bolet_opal","jonc_prismatic","gerres_quars"]
const CRYSTAL_FLORA_B := ["espiral_mica","ram_fluorita","llavor_llunar","estel_calcita","arrels_lluminoses","camp_geodes","molsa_safir","lotus_cristall","dents_vidre","filaments_violeta"]
const CRYSTAL_FAUNA_A := ["isopode_cristalli","geco_cua_vidre","saltador_quars","arna_opal","cargol_quars","musaranya_mica","cranc_pinces_rodones","tortuga_pissarra","llimac_espurnes","salamandra_turquesa"]
const CRYSTAL_FAUNA_B := ["escarabat_calcedonia","granota_taques_violeta","milpeus_vidre","grill_agulla","llangardaix_cua_ventall","excavador_plata","erico_calcita","ermita_geoda","eruga_quars","escarabat_alat_violeta"]
const CRYSTAL_PREDATORS := ["depredador_cristalli","depredador_centpeus_fluorita","depredador_aranya_cobalt","depredador_caiman_quars","depredador_urpa_ametista","depredador_ullals_prisma","depredador_mandibula_serra","depredador_cranc_bessons","depredador_assetjador_quars","depredador_mantis_prisma"]
const CRYSTAL_ATLAS_GROUPS := {"flora_a": CRYSTAL_FLORA_A, "flora_b": CRYSTAL_FLORA_B, "fauna_a": CRYSTAL_FAUNA_A, "fauna_b": CRYSTAL_FAUNA_B, "predators": CRYSTAL_PREDATORS}
const CRYSTAL_WALK_GROUPS := {"fauna_a": CRYSTAL_FAUNA_A, "fauna_b": CRYSTAL_FAUNA_B, "predators": CRYSTAL_PREDATORS}
const GLACIAL_FLORA_A := ["falguera_gebre","campana_gel","molsa_glacial","jonc_nevat","corall_gel","arbust_baies_gebre","bolet_gel","roseta_neu","espiral_gebre","gerra_gelada"]
const GLACIAL_FLORA_B := ["herba_agulla","canya_gel","molsa_blava_glacial","orquidia_hivern","bulbs_salmorra","molsa_ploma","salze_gebre","lliri_gel","enfiladissa_gelada","suculenta_translucida"]
const GLACIAL_FAUNA_A := ["isopode_glacial","salamandra_neu","cranc_gel","ratoli_llanos","cargol_gebre","escarabat_neu","arna_blanca_glacial","gamba_salmorra","geco_gebre","tortuga_gel"]
const GLACIAL_FAUNA_B := ["excavador_ivori","grill_cian","sauri_neu","milpeus_glacial","llebre_gel","llimac_glacial","granota_gel","escorpi_ivori","eruga_gebre","ocell_cresta_gel"]
const GLACIAL_PREDATORS := ["depredador_glacial","depredador_mantis_gel","depredador_feli_neu","depredador_cocodril_glacial","depredador_cranc_serrat","depredador_cuc_cuirassat","depredador_aranya_gebre","depredador_ullals_gel","depredador_escurco_neu","depredador_rapinyaire_gebre"]
const GLACIAL_ATLAS_GROUPS := {"flora_a": GLACIAL_FLORA_A, "flora_b": GLACIAL_FLORA_B, "fauna_a": GLACIAL_FAUNA_A, "fauna_b": GLACIAL_FAUNA_B, "predators": GLACIAL_PREDATORS}
const GLACIAL_WALK_GROUPS := {"fauna_a": GLACIAL_FAUNA_A, "fauna_b": GLACIAL_FAUNA_B, "predators": GLACIAL_PREDATORS}
const GARDEN_FLORA_A := ["falguera_jardi","flors_fanal_jardi","bolet_jade","jonc_ventall","gerra_rosa","espiral_molsa","columna_espores","liquen_randat","arbust_grana","flor_arrel"]
const GARDEN_FLORA_B := ["falguera_coral","flor_anemone","roseta_jade","campanes_blaves_jardi","bolet_ventall_daurat","jonc_cargolat","liquen_ramat_vermell","beines_ratllades","molsa_vellut","orquidia_ventall"]
const GARDEN_FAUNA_A := ["escarabat_jardi","geco_groc","tortuga_molsa","cargol_vellut","grill_taronja_jardi","salamandra_falguera","arna_rosa","cranc_molsa","milpeus_ratllat","talp_rodo"]
const GARDEN_FAUNA_B := ["granota_jade","isopode_pruna","ratoli_llavors","insecte_ala_fulla","llimac_taques_blaves","escarabat_banya_verda","sauri_coure_jardi","eruga_llanosa","gamba_daurada","llebre_molsa"]
const GARDEN_PREDATORS := ["depredador_jardi","depredador_mantis_orquidia","depredador_rapinyaire_falguera","depredador_jaguar_enfiladis","depredador_escorpi_espines","depredador_centpeus_espores","depredador_cocodril_jade","depredador_gerra_mimetica","depredador_escurco_orquidia","depredador_urpa_arrel"]
const GARDEN_ATLAS_GROUPS := {"flora_a": GARDEN_FLORA_A, "flora_b": GARDEN_FLORA_B, "fauna_a": GARDEN_FAUNA_A, "fauna_b": GARDEN_FAUNA_B, "predators": GARDEN_PREDATORS}
const GARDEN_WALK_GROUPS := {"fauna_a": GARDEN_FAUNA_A, "fauna_b": GARDEN_FAUNA_B, "predators": GARDEN_PREDATORS}
const GEOTERMIQUES_FLORA_A := ["coral_termic","card_de_sofre_geo","lliri_del_volca_geo","cua_de_brasa_geo","molsa_de_carbo_geo","bolet_de_fumarola_geo","arrels_de_lava_geo","aloe_de_basalt_geo","orquidia_de_foc_geo","falguera_de_sutge_geo"]
const GEOTERMIQUES_FLORA_B := ["copa_de_magma_geo","espiga_de_coure_geo","coixi_de_silice_geo","roseta_de_caldera_geo","jonc_roent_geo","campanes_de_sofre_geo","arbre_de_cendra_geo","espines_de_vidre_negre_geo","beina_de_carbo_geo","ventall_de_brasa_geo"]
const GEOTERMIQUES_FAUNA_A := ["escarabat_termic","geco_de_lava_geo","tortuga_de_sofre_geo","arna_de_brasa_geo","cargol_de_pedra_tosca_geo","armadillo_del_forn_geo","gamba_de_foc_geo","gripau_de_banyes_de_coure_geo","ratoli_de_cendra_geo","milpeus_d_obsidiana_geo"]
const GEOTERMIQUES_FAUNA_B := ["cranc_de_fumarola_geo","salamandra_de_caldera_geo","llebre_de_sutge_geo","grill_de_basalt_geo","erico_de_sofre_geo","llimac_de_magma_geo","talp_de_silice_geo","llangardaix_de_vela_roja_geo","eruga_de_carbo_geo","ocell_de_la_xemeneia_geo"]
const GEOTERMIQUES_PREDATORS := ["depredador_termic","depredador_escorpi_de_lava_geo","depredador_llop_de_sutge_geo","depredador_aranya_de_sofre_geo","depredador_serp_de_magma_geo","depredador_bestia_de_la_caldera_geo","depredador_centpeus_del_forn_geo","depredador_cocodril_de_basalt_geo","depredador_drac_de_fumarola_geo","depredador_rapinyaire_de_cendra_geo"]
const BIOLOGIQUES_FLORA_A := ["molsa_abissal","anemone_de_vel_bio","fong_de_llanterna_bio","falguera_de_nervis_bio","gerra_de_dents_bio","corall_de_pols_bio","raim_de_llum_bio","lliri_de_sang_bio","ventall_d_arteries_bio","roseta_d_ulls_bio"]
const BIOLOGIQUES_FLORA_B := ["capsules_de_tinta_bio","liana_d_espores_bio","cupula_de_mucosa_bio","campanes_de_nacre_bio","joncs_de_ploma_bio","flor_de_tentacles_bio","esponges_violetes_bio","bulb_de_venes_bio","arbre_de_sinapsis_bio","orquidia_d_aletes_bio"]
const BIOLOGIQUES_FAUNA_A := ["isopode_abissal","medusa_caminant_bio","granota_de_fanals_bio","llimac_de_neo_bio","arna_de_vel_bio","gamba_de_filaments_bio","cargol_de_nacre_bio","axolot_de_l_abisme_bio","cranc_de_corall_viu_bio","eruga_de_perles_bio"]
const BIOLOGIQUES_FAUNA_B := ["ratpenat_de_membrana_bio","talp_de_tentacles_bio","escarabat_d_ulls_falsos_bio","tortuga_d_anemones_bio","gecko_de_ventoses_bio","cuc_de_plomall_bio","llebre_d_orelles_de_vel_bio","erico_de_bulbs_bio","salamandra_de_cresta_rosa_bio","gambeta_d_ales_fines_bio"]
const BIOLOGIQUES_PREDATORS := ["depredador_abissal","depredador_mantis_de_vel_bio","depredador_aranya_de_tentacles_bio","depredador_serp_d_esquer_bio","depredador_centpeus_de_veri_bio","depredador_gripau_de_boca_fonda_bio","depredador_quimera_d_ulls_blaus_bio","depredador_cranc_de_dalla_bio","depredador_felid_de_membranes_bio","depredador_escorpi_de_glandules_bio"]
const LLINDAR_FLORA_A := ["coral_llindar","palma_de_segells_lli","lotus_d_ambre_lli","gerra_de_basalt_lli","molsa_de_monedes_lli","arbre_de_l_eclipsi_lli","ventall_daurat_lli","falguera_de_baules_lli","roseta_de_bronze_lli","jonc_de_la_porta_lli"]
const LLINDAR_FLORA_B := ["fong_de_marbre_lli","arc_d_arrels_lli","orquidia_de_mascara_lli","cactus_de_merlets_lli","flors_de_pendol_lli","card_de_la_clau_lli","heura_de_filigrana_lli","lliri_de_corona_lli","pomes_de_pedra_lli","canya_de_rellotge_lli"]
const LLINDAR_FAUNA_A := ["escarabat_llindar","tortuga_de_segells_lli","geco_d_ambre_lli","cargol_de_voluta_lli","llebre_de_la_porta_lli","isopode_de_plaques_d_or_lli","fennec_de_basalt_lli","cranc_de_la_clau_lli","arna_de_l_eclipsi_lli","milpeus_de_baules_lli"]
const LLINDAR_FAUNA_B := ["sauri_de_corona_lli","esquirol_de_bronze_lli","erico_d_agulles_d_or_lli","gamba_de_l_arc_lli","escarabat_de_falc_lli","ocell_de_mascara_lli","llimac_de_veta_negra_lli","ratoli_de_lluna_lli","gripau_de_cuirassa_lli","talp_de_guants_daurats_lli"]
const LLINDAR_PREDATORS := ["depredador_llindar","depredador_xacal_de_la_porta_lli","depredador_esguard_de_sis_ulls_lli","depredador_cobra_de_corona_lli","depredador_mantis_daurada_lli","depredador_centpeus_de_ferralla_lli","depredador_lleo_de_pedra_negra_lli","depredador_aranya_d_ambre_lli","depredador_guardia_de_banyes_lli","depredador_voltor_del_pas_lli"]
const NUCLI_FLORA_A := ["falguera_nucli","lotus_d_orbita_nuc","arbre_de_plasma_nuc","fong_de_nacre_nuc","corall_de_pols_blava_nuc","ventall_magnetic_nuc","lliri_d_aurora_nuc","molsa_de_perles_nuc","roseta_d_eclipsi_nuc","cua_de_cometa_nuc"]
const NUCLI_FLORA_B := ["campanes_de_lluna_nuc","card_de_cristall_blanc_nuc","anell_d_arrels_nuc","brot_de_gravetat_nuc","orquidia_de_llum_freda_nuc","espiga_de_plata_nuc","cactus_de_dipol_nuc","liana_orbital_nuc","flor_de_prisma_nuc","copa_d_estels_nuc"]
const NUCLI_FAUNA_A := ["isopode_nucli","ratoli_de_cometa_nuc","geco_de_nacre_nuc","tortuga_d_orbita_nuc","medusa_de_plasma_nuc","arna_de_pols_estel_lar_nuc","cargol_de_galaxia_nuc","cranc_magnetic_nuc","granota_de_cristall_blanc_nuc","eruga_de_llunes_nuc"]
const NUCLI_FAUNA_B := ["llebre_de_quars_blanc_nuc","salamandra_de_flux_nuc","escarabat_de_dipol_nuc","cuc_d_anelles_nuc","talp_de_diamant_nuc","gamba_de_prisma_nuc","erico_de_llum_freda_nuc","sauri_d_aletes_dobles_nuc","gall_de_cresta_cosmica_nuc","llimac_d_aurora_nuc"]
const NUCLI_PREDATORS := ["depredador_nucli","depredador_aranya_magnetica_nuc","depredador_cobra_de_plasma_nuc","depredador_mantis_de_quars_blanc_nuc","depredador_escorpi_d_eclipsi_nuc","depredador_llop_d_aurora_nuc","depredador_drac_de_flux_nuc","depredador_cranc_orbital_nuc","depredador_fera_de_quatre_ullals_nuc","depredador_centpeus_de_gravitacio_nuc"]
const DEEP_PREDATORS := {13: GEOTERMIQUES_PREDATORS, 16: BIOLOGIQUES_PREDATORS, 19: LLINDAR_PREDATORS, 20: NUCLI_PREDATORS}
const BIOME_ATLASES := {
	"geotermiques": {"flora_a": GEOTERMIQUES_FLORA_A, "flora_b": GEOTERMIQUES_FLORA_B, "fauna_a": GEOTERMIQUES_FAUNA_A, "fauna_b": GEOTERMIQUES_FAUNA_B, "predators": GEOTERMIQUES_PREDATORS},
	"biologiques": {"flora_a": BIOLOGIQUES_FLORA_A, "flora_b": BIOLOGIQUES_FLORA_B, "fauna_a": BIOLOGIQUES_FAUNA_A, "fauna_b": BIOLOGIQUES_FAUNA_B, "predators": BIOLOGIQUES_PREDATORS},
	"llindar": {"flora_a": LLINDAR_FLORA_A, "flora_b": LLINDAR_FLORA_B, "fauna_a": LLINDAR_FAUNA_A, "fauna_b": LLINDAR_FAUNA_B, "predators": LLINDAR_PREDATORS},
	"nucli": {"flora_a": NUCLI_FLORA_A, "flora_b": NUCLI_FLORA_B, "fauna_a": NUCLI_FAUNA_A, "fauna_b": NUCLI_FAUNA_B, "predators": NUCLI_PREDATORS},
	"oxidades": ATLAS_GROUPS, "cristallines": CRYSTAL_ATLAS_GROUPS,
	"glacials": GLACIAL_ATLAS_GROUPS, "jardins": GARDEN_ATLAS_GROUPS,
}
const BIOME_WALKS := {
	"geotermiques": {"fauna_a": GEOTERMIQUES_FAUNA_A, "fauna_b": GEOTERMIQUES_FAUNA_B, "predators": GEOTERMIQUES_PREDATORS},
	"biologiques": {"fauna_a": BIOLOGIQUES_FAUNA_A, "fauna_b": BIOLOGIQUES_FAUNA_B, "predators": BIOLOGIQUES_PREDATORS},
	"llindar": {"fauna_a": LLINDAR_FAUNA_A, "fauna_b": LLINDAR_FAUNA_B, "predators": LLINDAR_PREDATORS},
	"nucli": {"fauna_a": NUCLI_FAUNA_A, "fauna_b": NUCLI_FAUNA_B, "predators": NUCLI_PREDATORS},
	"oxidades": WALK_GROUPS, "cristallines": CRYSTAL_WALK_GROUPS,
	"glacials": GLACIAL_WALK_GROUPS, "jardins": GARDEN_WALK_GROUPS,
}

static var _sheets: Dictionary = {}
static var _entries: Dictionary = {}
static var _walk_cycles: Dictionary = {}

static func is_redesigned(id: String) -> bool:
	var family := id.get_slice("~", 0)
	return not _atlas_biome(family, BIOME_ATLASES).is_empty()

static func prepare(id: String, walking: bool = false, tree: SceneTree = null) -> void:
	var family := id.get_slice("~", 0)
	if not is_redesigned(family): return
	if tree != null:
		if PILOT_COLUMNS.has(family):
			await _warm_sheet(tree,PILOT_PATH,5,2,false)
		else:
			var biome := _atlas_biome(family, BIOME_ATLASES)
			for group in BIOME_ATLASES.get(biome,{}):
				if family in BIOME_ATLASES[biome][group]:
					await _warm_sheet(tree,"res://assets/sprites/organismes_%s_%s.png" % [biome,group],5,2,false)
					break
		if walking:
			if WALK_ROWS.has(family):
				await _warm_sheet(tree,WALK_PATH,6,3,true)
			else:
				var biome := _atlas_biome(family, BIOME_WALKS)
				for group in BIOME_WALKS.get(biome,{}):
					if family in BIOME_WALKS[biome][group]:
						await _warm_sheet(tree,"res://assets/sprites/fauna_%s_marxa_%s.png" % [biome,group],4,10,true)
						break
	_entry(family)
	if walking and not _atlas_biome(family, BIOME_WALKS).is_empty():
		_walk_cycle(family)

static func _atlas_biome(family: String, atlases: Dictionary) -> String:
	for biome in atlases:
		if _contains_family(family, atlases[biome]):
			return biome
	return ""

static func _contains_family(family: String, groups: Dictionary) -> bool:
	for group in groups.values():
		if family in group:
			return true
	return false

static func _texture(path: String) -> Texture2D:
	var texture: Texture2D
	if ResourceLoader.exists(path):
		texture = load(path) as Texture2D
	elif FileAccess.file_exists(path):
		var raw := Image.load_from_file(path)
		if raw != null and not raw.is_empty():
			texture = ImageTexture.create_from_image(raw)
	return texture

static func _warm_sheet(tree: SceneTree,path: String,columns: int,rows: int,trim: bool) -> void:
	if _sheets.has(path): return
	var texture := _texture(path)
	if texture == null: return
	var image := texture.get_image()
	var result := []
	var job := WorkerThreadPool.add_task(func():
		result.append(_regions(image,columns,rows,trim)))
	while not WorkerThreadPool.is_task_completed(job):
		await tree.process_frame
	WorkerThreadPool.wait_for_task_completion(job)
	_sheets[path] = [texture,result[0]]

static func _load_atlas(path: String, columns: int = 5, rows: int = 2, trim_walk_debris: bool = false) -> Array:
	if _sheets.has(path): return _sheets[path]
	var texture := _texture(path)
	if texture == null: return []
	var sheet := [texture,_regions(texture.get_image(),columns,rows,trim_walk_debris)]
	_sheets[path] = sheet
	return sheet

static func _regions(atlas: Image, columns: int, rows: int, trim_walk_debris: bool) -> Array[Rect2]:
	atlas.convert(Image.FORMAT_RGBA8)
	var pixels := atlas.get_data()
	var width := atlas.get_width()
	var vertical_ink := PackedInt32Array()
	vertical_ink.resize(atlas.get_height())
	var horizontal_ink := PackedInt32Array()
	horizontal_ink.resize(width)
	for y in range(atlas.get_height()):
		for x in range(width):
			if pixels[(y * width + x) * 4 + 3] < 100:
				continue
			vertical_ink[y] += 1
			horizontal_ink[x] += 1
	var x_edges := _atlas_edges(horizontal_ink, columns)
	var y_edges := _atlas_edges(vertical_ink, rows)
	var regions: Array[Rect2] = []
	for row in range(rows):
		for column in range(columns):
			var start := Vector2i(x_edges[column], y_edges[row])
			var end := Vector2i(x_edges[column + 1], y_edges[row + 1])
			if trim_walk_debris:
				var body := _walk_body_rows(pixels, width, start, end)
				start.y = body.x
				end.y = body.y
			var low := end
			var high := start - Vector2i.ONE
			for y in range(start.y, end.y):
				for x in range(start.x, end.x):
					if pixels[(y * width + x) * 4 + 3] < 100:
						continue
					low = low.min(Vector2i(x, y))
					high = high.max(Vector2i(x, y))
			regions.append(Rect2(low, high - low + Vector2i.ONE) if high.x >= low.x else Rect2())
	return regions

# Adjacent atlas poses can leave isolated flecks inside a cell. Find the
# vertical band carrying the body before using its bottom as a foot anchor.
static func _walk_body_rows(pixels: PackedByteArray, width: int, start: Vector2i, end: Vector2i) -> Vector2i:
	var best := Vector2i(start.y, end.y)
	var best_ink := 0
	var band_start := start.y
	var band_ink := 0
	for y in range(start.y, end.y + 1):
		var row_ink := 0
		if y < end.y:
			for x in range(start.x, end.x):
				if pixels[(y * width + x) * 4 + 3] >= 100:
					row_ink += 1
		if row_ink > 0:
			band_ink += row_ink
			continue
		if band_ink > best_ink:
			best_ink = band_ink
			best = Vector2i(band_start, y)
		band_start = y + 1
		band_ink = 0
	return best

static func _atlas_edges(ink: PackedInt32Array, cells: int) -> PackedInt32Array:
	var edges := PackedInt32Array([0])
	var pitch := float(ink.size()) / cells
	var search := int(pitch * 0.14)
	for index in range(1, cells):
		var ideal := roundi(pitch * index)
		var best := ideal
		for candidate in range(ideal - search, ideal + search + 1):
			if Vector2i(ink[candidate], absi(candidate - ideal)) < Vector2i(ink[best], absi(best - ideal)):
				best = candidate
		edges.append(best)
	edges.append(ink.size())
	return edges

static func _entry(family: String) -> Dictionary:
	if _entries.has(family):
		return _entries[family]
	# Five organisms already have separate drawn poses.
	if PILOT_COLUMNS.has(family):
		var pilot := _load_atlas(PILOT_PATH)
		if not pilot.is_empty():
			var column := int(PILOT_COLUMNS[family])
			_entries[family] = {"texture": pilot[0], "rest": pilot[1][column], "active": pilot[1][column + 5]}
			return _entries[family]
	var atlas_name := _atlas_biome(family, BIOME_ATLASES)
	var groups: Dictionary = BIOME_ATLASES.get(atlas_name, {})
	for group in groups:
		var index: int = groups[group].find(family)
		if index >= 0:
			var sheet := _load_atlas("res://assets/sprites/organismes_%s_%s.png" % [atlas_name, group])
			if not sheet.is_empty():
				_entries[family] = {"texture": sheet[0], "rest": sheet[1][index], "active": sheet[1][index]}
				return _entries[family]
			break
	return {}

static func _walk_cycle(family: String) -> Dictionary:
	if _walk_cycles.has(family):
		return _walk_cycles[family]
	var sheet: Array = []
	var row := -1
	var columns := 6
	if WALK_ROWS.has(family):
		sheet = _load_atlas(WALK_PATH, columns, 3, true)
		row = int(WALK_ROWS[family])
	else:
		var biome_name := _atlas_biome(family, BIOME_WALKS)
		var groups: Dictionary = BIOME_WALKS.get(biome_name, {})
		for group in groups:
			row = groups[group].find(family)
			if row < 0:
				continue
			columns = 4
			sheet = _load_atlas("res://assets/sprites/fauna_%s_marxa_%s.png" % [biome_name, group], columns, 10, true)
			break
	var cycle := {}
	if not sheet.is_empty() and row >= 0:
		var frames: Array[Rect2] = []
		var longest := 1.0
		for index in range(row * columns, (row + 1) * columns):
			var bounds: Rect2 = sheet[1][index]
			if not bounds.has_area():
				break
			frames.append(bounds)
			longest = maxf(longest, maxf(bounds.size.x, bounds.size.y))
		if frames.size() == columns:
			cycle = {"texture": sheet[0], "frames": frames, "extent": longest}
	_walk_cycles[family] = cycle
	return cycle

static func plant_photo_bounds(anchor: Vector2, id: String, extent: float) -> Rect2:
	if not is_redesigned(id):
		return Rect2()
	var entry := _entry(id.get_slice("~", 0))
	if entry.is_empty():
		return Rect2()
	var source: Rect2 = entry.rest
	var other: Rect2 = entry.active
	if not source.has_area():
		return Rect2()
	var frame_extent := maxf(maxf(source.size.x, source.size.y), maxf(other.size.x, other.size.y))
	var size := source.size * extent / frame_extent * _species_scale(id)
	return Rect2((anchor - size * Vector2(0.5, 0.95)).round(), size)

static func _species_scale(id: String) -> float:
	return [0.92, 1.0, 1.08][posmod(hash(id), 3)] if id.contains("~") else 1.0

static func draw(canvas: CanvasItem, anchor: Vector2, id: String, extent: float,
		active: bool = false, tint: Color = Color.WHITE, centered: bool = false,
		vertical_scale: float = 1.0, clock: float = -1.0, motion: float = 1.0,
		facing_right: bool = false, ground_shadow: bool = false) -> bool:
	var family := id.get_slice("~", 0)
	if not is_redesigned(family):
		return false
	var entry := _entry(family)
	if entry.is_empty():
		return false
	var texture: Texture2D = entry.texture
	var source: Rect2 = entry.active if active else entry.rest
	if not source.has_area():
		return false
	var other: Rect2 = entry.rest if active else entry.active
	var frame_extent := maxf(maxf(source.size.x, source.size.y), maxf(other.size.x, other.size.y))
	var plant := _atlas_biome(family, BIOME_WALKS).is_empty()
	var moving := not plant and not centered and clock >= 0.0 and motion > 0.0
	var cadence := 5.0 if family.begins_with("cargol_") else 8.0
	var frame := floori(clock * cadence + posmod(hash(id), 6))
	var drawn_walk := false
	if not plant and not centered and clock >= 0.0 and not active:
		var cycle := _walk_cycle(family)
		if not cycle.is_empty():
			texture = cycle.texture
			source = cycle.frames[posmod(frame, cycle.frames.size()) if moving else 0]
			frame_extent = cycle.extent
			drawn_walk = true
	var size := source.size * extent / frame_extent
	size.y *= vertical_scale
	var variant := posmod(hash(id), 3)
	size *= _species_scale(id)
	if id.contains("~"):
		tint *= [Color("f7ddc5"), Color.WHITE, Color("dce9ef")][variant]
	var oxide: bool = FLORA_A.has(family) or FLORA_B.has(family) or FAUNA_A.has(family) or FAUNA_B.has(family)
	if oxide and not centered and clock >= 0.0 and (plant or motion < 0.08):
		var breath: float = sin(clock * (1.6 if plant else 2.8) + float(posmod(hash(id), 17)))
		size.y *= 1.0 + breath * (0.025 if plant else 0.018)
	var footing := Vector2(0.5, 0.5 if centered else (0.95 if plant else 1.0))
	var ground := anchor
	if not plant and not centered:
		ground.y += extent * 0.17
	var area := Rect2((ground - size * footing).round(), size)
	if ground_shadow and not plant and not centered:
		_draw_contact_shadow(canvas, ground, size, facing_right)
	if not plant:
		if moving and not active and not drawn_walk:
			_draw_animal_stride(canvas, texture, source, area, tint, facing_right, posmod(frame, 6), motion)
		elif facing_right:
			_draw_patch(canvas, texture, source, area, PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]), tint, true)
		else:
			canvas.draw_texture_rect_region(texture, area, source, tint)
		return true
	if clock < 0.0 or centered or motion <= 0.0:
		canvas.draw_texture_rect_region(texture, area, source, tint)
		return true
	var phase := clock * (0.95 + variant * 0.18) + float(posmod(hash(id), 31))
	var color_pulse := Color(0.94, 1.0, 1.04) if family == "bulbs_polsants" else Color(0.95, 0.97, 1.0)
	tint = tint.lerp(tint * color_pulse, 0.5 + 0.5 * sin(phase))
	var tex_size := texture.get_size()
	# Adjacent strips share their displaced edges, so the outline bends without gaps.
	for strip in range(4):
		var a := float(strip) / 4.0
		var b := float(strip + 1) / 4.0
		var top := _plant_edge(area, a, phase, motion)
		var bottom := _plant_edge(area, b, phase, motion)
		var points := PackedVector2Array([top, top + Vector2(size.x, 0), bottom + Vector2(size.x, 0), bottom])
		var uv_a := (source.position + Vector2(0, source.size.y * a)) / tex_size
		var uv_b := (source.position + Vector2(0, source.size.y * b)) / tex_size
		var uv_right := Vector2(source.size.x / tex_size.x, 0)
		var uvs := PackedVector2Array([uv_a, uv_a + uv_right, uv_b + uv_right, uv_b])
		canvas.draw_polygon(points, PackedColorArray([tint]), uvs, texture)
	return true

static func _plant_edge(area: Rect2, level: float, phase: float, motion: float) -> Vector2:
	var point := area.position + Vector2(0, area.size.y * level)
	point.x += sin(phase - level * 1.5) * area.size.x * 0.017 * (1.0 - level) * motion
	return point

static func _draw_contact_shadow(canvas: CanvasItem, anchor: Vector2, size: Vector2, facing_right: bool) -> void:
	# The front and rear feet land at different depths in the isometric view.
	var facing := 1.0 if facing_right else -1.0
	var angle := 0.23 * facing
	var belly := anchor - Vector2(0.0, size.y * 0.13)
	_draw_shadow_ellipse(canvas, belly, Vector2(size.x * 0.43, size.y * 0.14), angle, 0.26)
	_draw_shadow_ellipse(canvas, anchor + Vector2(size.x * 0.13 * facing, -size.y * 0.018),
		Vector2(size.x * 0.15, size.y * 0.061), angle, 0.29)
	_draw_shadow_ellipse(canvas, anchor + Vector2(-size.x * 0.26 * facing, -size.y * 0.20),
		Vector2(size.x * 0.135, size.y * 0.064), angle, 0.25)

static func _draw_shadow_ellipse(canvas: CanvasItem, center: Vector2, radius: Vector2, angle: float, opacity: float) -> void:
	for factor in [1.0, 0.76, 0.48]:
		var outline := PackedVector2Array()
		for index in range(16):
			var edge := (Vector2.from_angle(TAU * index / 16.0) * radius * float(factor)).rotated(angle)
			outline.append(center + edge)
		canvas.draw_colored_polygon(outline, Color(0.045, 0.02, 0.014, opacity))

static func _draw_animal_stride(canvas: CanvasItem, texture: Texture2D, source: Rect2,
		area: Rect2, tint: Color, mirrored: bool, frame: int, motion: float) -> void:
	# Keep the torso fixed. The two sets of feet swing in opposite phases.
	var split := 0.68
	_draw_patch(canvas, texture, source, area, PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2(1, split), Vector2(0, split)]), tint, mirrored)
	var phase := TAU * float(frame) / 6.0
	for column in range(6):
		var a := float(column) / 6.0
		var b := float(column + 1) / 6.0
		var points := PackedVector2Array([Vector2(a, split), Vector2(b, split), Vector2(b, 1), Vector2(a, 1)])
		var offsets := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, _foot_stride(column + 1, phase, motion), _foot_stride(column, phase, motion)])
		_draw_patch(canvas, texture, source, area, points, tint, mirrored, offsets)

static func _foot_stride(column: int, phase: float, motion: float) -> Vector2:
	var swing := phase + float(column / 2) * PI
	return Vector2(cos(swing) * 0.04, -maxf(0.0, sin(swing)) * 0.10) * motion

static func _draw_patch(canvas: CanvasItem, texture: Texture2D, source: Rect2, area: Rect2,
		corners: PackedVector2Array, tint: Color, mirrored: bool,
		offsets: PackedVector2Array = PackedVector2Array()) -> void:
	var vertices := PackedVector2Array()
	var uvs := PackedVector2Array()
	for index in range(corners.size()):
		var corner := corners[index]
		var offset := offsets[index] if not offsets.is_empty() else Vector2.ZERO
		vertices.append(area.position + (corner + offset) * area.size)
		var tex_corner := Vector2(1.0 - corner.x, corner.y) if mirrored else corner
		uvs.append((source.position + tex_corner * source.size) / texture.get_size())
	canvas.draw_polygon(vertices, PackedColorArray([tint]), uvs, texture)
