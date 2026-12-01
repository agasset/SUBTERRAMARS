# Estat de traspàs

Actualització 01/12/2026 — correcció visual de sala Glacial: el terra ara pren la textura i les esquerdes de Coves Oxidades i es tenyeix a blau pissarra; les boques reutilitzen les entrades il·lustrades aprovades, les espatlles de galeria comparteixen la geometria de paret d'Oxidades amb paleta freda, i la runa petita del perímetre conserva la transparència mentre rep una tinta glacial. També s'han corregit les comes que faltaven a les taules de textures de bioma. `git diff --check` correcte; Godot no és disponible al PATH, així que no he pogut reimportar ni validar el resultat visualment en partida.

Actualització 01/12/2026 — ampliació de la substitució visual glacial segons la correcció d’Albert: els tres lots ambientals no eren tot el treball aprovat. S’ha creat `assets/sprites/glacial_mirror_v1/` a partir del conjunt complet d’equivalències Oxidades aprovat, mantenint dimensions, siluetes i transparència i aplicant la paleta mat blau-gris amb gel discret. La campanya Glacial ara usa aquestes variants per a ambient, roques, barrancs, vetes/esquerdes, minerals, boques i murs; el catàleg també deixa d’exposar els packs glacials antics. No es carreguen exclusives cristal·lines al Glacial. Les exclusives i fita pròpia de Cristal·lines es mantenen al seu bioma; les fites Oxidades i R1 de paret queden excloses de la conversió. Les fosses ambientals descartades no s'assignen a sales ni apareixen al catàleg (les fosses de sala fan servir el lot HD aprovat). Godot no és disponible al PATH: queda pendent reimportar els PNG nous i comprovar-ho visualment en partida; cal reiniciar l’editor/joc perquè les textures noves entrin al catàleg de recursos.

Actualització 30/11/2026 — inici de reemplaçament dels conjunts visuals dels biomes: Albert especifica que els nous equivalents basats en Coves oxidades han de substituir els sprites actuals dels biomes, no conviure com a variants paral·leles. Es mantenen només les peces exclusives i els landmarks de cada bioma. Lots glacials aprovats i aplicats: gemmes, fosses i espigues 01–10 a `ambient_variants/glacial/`, conservant llenços i alfa de les fonts. Diferenciació visual: Glacial = pissarra blau grisenca mat amb gebre/gel discret; Cristal·lines = roca mineral amb quars evident, facetes i vetes. Generador de lots de revisió a `tools/generate_biome_mirror_batch.py`; la revisió es farà de 10 en 10 abans de reemplaçar cada conjunt. Godot no és disponible al PATH; encara no hi ha verificació runtime d’aquest canvi.

Actualització 30/11/2026 — correcció de càrrega runtime dels tres lots glacials aprovats: `cave_ambience.gd` ara llegeix gemmes, fosses i espigues glacials des de `ambient_variants/glacial`, on s’han reemplaçat les imatges antigues. Abans, el joc encara llegia gemmes de `environment_hires_v2` i fosses/espigues de `environment_hd`, de manera que els lots aprovats no es veien a partida. No s’han canviat les altres famílies ni les peces exclusives. Cal reiniciar la partida en execució perquè es buidin les textures en memòria. Godot no és disponible al PATH per fer una comprovació runtime.

Actualització 29/11/2026 — landmarks oxidades 04–12 renovats per igualar la definició, textura de blocs, ombres i paleta dels landmarks 01–03. Roca tenyida al marró vermellós fosc de la gemma de referència, amb fissures taronges preservades; llenços transparents 418×418 i siluetes diferents. Eliminats fragments diminuts despresos. Comparativa 01–12 a `docs/referencies/catalogue_biomes/landmark_01_12_revisio.png`; atles font a `landmarks_04_12_color_pedra_referencia_gemma.png`. Importació Godot 4.7.2 correcta i `biome_catalogue_check.gd` ha renderitzat les 1.283 entrades dels vuit perfils sense errors. No s’ha canviat la col·locació procedural ni les dades de sala.

Actualització 29/11/2026 — paleta de gemmes de Coves oxidades corregida segons la captura d’Albert: roca fosca marró-vermellosa apagada i cristalls taronja viu amb reflexos daurats; eliminada la base gris-mauva i els contorns vermells saturats. Renovats `ambient_variants/oxidized/gem_01–10.png` perquè la generació de sales utilitzi aquests tons, i `environment_hd/oxidized/pit_01.png` (variant 3 exacta). Les gemmes 06–10 no tenien variant 3 al catàleg; s’hi han afegit cinc sprites diferents a `environment_hires_v3/oxidized/`. La variant ambiental del pou també segueix la paleta per coherència. Font i comparativa a `docs/referencies/catalogue_biomes/gemmes_colors_taronja_atles.png`, `gemmes_variant3_06_10_colors_atles.png` i `gemmes_i_pou_variants_3_revisio.png`. Sales, col·lisions i llavors no s’han canviat. Reimportació Godot 4.7.2 correcta; `biome_catalogue_check.gd` renderitza les 1.283 entrades i `room_prop_art_check.gd` passa les 50 llavors amb assignació determinista i sense repeticions.

Actualització 29/11/2026 — revisió de vetes i duplicats del catàleg oxidat: renovats els nou sprites que Albert ha assenyalat (`vein_01` HD variant 2 i les variants demanades de `ground_veins/vein_01–05,07,08,10`) amb costures d’or fragmentades i encastades al relleu, no línies soltes. Eliminats els tres fitxers demanats: `environment_hd/oxidized/spike_01.png` i `ground_veins/oxidized/vein_06.png`, `vein_09.png`; retirades també les referències preload d’aquests dos últims. No s’han tocat altres biomes. Captura de revisió a `docs/referencies/catalogue_biomes/variants_vetes_noves.png`. Importació headless Godot 4.7.2 correcta; `biome_catalogue_check.gd` passa les 1.278 entrades als vuit perfils, `environment_art_ready_check.gd` passa les 139 textures transparents precàrregues i `room_prop_art_check.gd` passa 50 llavors amb art únic i determinista.

Actualització 29/11/2026 — correcció de les variants ambientals oxidades: substituïdes les 30 imatges antigues de `ambient_variants/oxidized` per art isomètric nou a les famílies `gem`, `pit` i `spike` (10 variants cadascuna). S’han conservat noms, dimensions de llenç i transparència perquè mantinguin l’escala existent; no s’han canviat col·lisions ni ubicacions. Integrades a les mateixes famílies del selector runtime (`gem`, `pit`, `spike`) amb precàrrega explícita, evitant que apareguin tard. El catàleg ordena els recursos per categoria existent i amaga el nom tècnic de la carpeta a la graella; les alternatives amb el mateix nom es numeren i l’origen continua al detall ampliat. Importació headless Godot 4.7.2 correcta; `environment_art_ready_check.gd` verifica 139 textures immediates amb vores transparents i `room_prop_art_check.gd` passa 50 llavors sense repeticions, amb assignacions deterministes i món intacte. `biome_catalogue_check.gd` executat amb OpenGL i correcte als vuit perfils (1.281 recursos, totes les pàgines, ampliació i pestanyes). Limitació: pendent revisar una sala jugable amb les noves peces, ja que les proves de catàleg no substitueixen la comprovació de composició runtime.

Actualització 29/11/2026 — renovació real de les variants ambientals oxidades: regenerades les variants `02–10` de `crack`, `gem`, `rock`, `pit`, `ravine`, `spike` i `vein` amb il·lustracions HD noves, mantenint les `01` de referència i les mateixes categories/noms que consumeix el joc. La família `landmark` conserva `01–03` i incorpora `04–12` nous. Els atles s’han retallat a sprites individuals i substitueixen els assets HD previs a `assets/sprites/environment_hd/oxidized/`; els selectors ja apunten a aquests fitxers i els recursos són aprovats/precarregats, sense càrrega tardana. Importació headless Godot 4.7.2 completada; `environment_art_ready_check.gd` confirma 109 sprites carregats i alpha transparent, `room_prop_art_check.gd` confirma assignacions estables i úniques en 50 llavors. No es modifica la col·lisió ni la generació de sales. Limitació: queda pendent veure una captura interactiva del joc amb la sala completa.

Actualització 29/11/2026 — ambientació del bioma oxidat connectada: el selector de sala ara reparteix l’art HD existent dins les categories `gem`, `rock`, `landmark`, `pit`, `spike`, `ravine`, `crack` i `vein`, mantenint les identitats de família i evitant repetir el mateix PNG a la mateixa sala. Les peces `01` finals de pous, estalagmites, barrancs i vetes s’han preservat quan servien de referència; les noves variants s’inclouen al registre de recursos aprovats perquè siguin carregables des del primer dibuix. Afegides nou fites d’arcs rocosos (`landmark_04–12`) a la categoria existent. No canvia cap col·lisió, ubicació, llavor ni dada de partida. Importació headless de Godot 4.7.2, `environment_art_ready_check.gd` (109 sprites aprovats, alpha transparent i càrrega immediata) i `room_prop_art_check.gd` (50 llavors, assignació estable i sense repeticions) superats. Límit: no s’ha fet captura visual interactiva d’una sala completa.

Actualització 29/11/2026 — quars esgotat: substituït `ore_quars_esgotat.png` per la mateixa composició de roca oxidada que el jaciment de quars intacte, sense cristalls. S’ha conservat el llenç (427×412), la zona d’ancoratge i l’escala de dibuix; `ore_quars_intacte.png` no s’ha modificat. Generat a partir del sprite intacte i encaixat a la seva mateixa àrea visible. Importació headless de Godot 4.7.2 completada sense errors.

Actualització 29/11/2026 — mostres HD de coves oxidades: creats nou variants per família de `ravine_02–10`, `spike_02–10` i `vein_02–10`, mantenint els `*_01` com a referència. Les planxes originals es conserven a `assets/sprites/environment_hd/oxidized/` i s'han separat amb Godot 4.7.2 en PNG individuals transparents de 418×418. `pit_02–10` ja havien estat actualitzats a HD en la fita anterior; es conserven juntament amb `pit_01`. Generació i separació executades sense errors. Són recursos de la carpeta HD/proves i encara no s'han connectat als catàlegs de runtime; pendent comparar-los dins la sala i decidir quins s'integren.

Fons exterior corregit segons la revisió d’Albert: el paisatge amb horitzó i cel no compartia la perspectiva dels mòduls. Ara `terreny_marcia_isometric.png` mostra només terreny marcià en projecció isomètrica ortogràfica, amb escala uniforme, roques baixes als marges i espai central pla. Substituïda només la textura de fons del renderer exterior; mòduls, ascensor, player i estat de partida es mantenen. Asset generat amb ImageGen integrada, referència de perspectiva dels mòduls i prompt registrat a `docs/PROMPTS_BASE_EXTERIOR.md`. Primera proposta conservada com a històrica.

Importació headless i renderitzat OpenGL sense errors; captures a 1440×900, 1920×1080 i 1024×768 regenerades, composició integrada de 1440×900 inspeccionada. Proves automatitzades d’estat immutable, àrea de clic de l’ascensor i descens/retorn al mateix món superades. Pendent revisió artística d’Albert en partida.

Base exterior renovada amb el pixel art actual: paisatge marcià de capvespre amb cingles, muntanyes i terreny detallat; sprites independents d’hàbitat, control amb antena/parabòlica, plaques solars i equip de servei; paviment metàl·lic amb pols, fanals i llums d’aproximació. El paisatge és decoració passiva sense edificis ni elements jugables incrustats. `scripts/surface_base_art.gd` separa la composició del món i col·loca petites roques segons la llavor, amb recursos carregats una vegada. L’ascensor i el player es mantenen independents i arran de terra. Escala adaptada a l’espai de pantalla disponible; el centre d’accés es conserva i l’àrea de clic comparteix l’escala del dibuix. No canvia el món subterrani, la navegació, les reserves ni els desaments. Assets i prompts d’ImageGen integrada a `docs/PROMPTS_BASE_EXTERIOR.md`.

Verificat en Godot 4.7.2: importació headless sense errors; captures OpenGL a 1440×900, 1920×1080 i 1024×768 generades i inspeccionades (`reports/base_exterior_*.png`). Estat del món, posició i descoberta intactes durant el renderitzat. Prova funcional automatitzada amb clic simulat sobre l’ascensor i retorn a superfície superada, mantenint llavor, coves i galeries. No s’ha executat revisió interactiva manual ni en pantalla ultrapanoràmica. Següent pas: revisió artística amb Albert de la composició exterior i de la mida relativa dels mòduls.

Corregida la connexió de fauna pixel art: el filtre només admetia escarabats bàsics/fèrrics i deixava els isòpodes i altres famílies en dibuix geomètric. Ara les deu famílies utilitzen el renderer modular, amb resolució compartida de receptes v2, receptes v1 i identificadors antics de família. Les receptes v2 conserven exactament els trets, el nombre de potes i les regles de moviment; no es canvien IDs ni jaciments/posicions. Els identificadors sense recepta reben només una aparença de compatibilitat. Les famílies comparteixen l’atlas modular inicial, encara sense atlas específics d’isòpode per bioma.

La descoberta captura ara un fotograma net abans d’obrir la fitxa: percentatge d’escaneig i cercles de senyal ocults, simulació suspesa durant aquest fotograma. També s’oculta el percentatge a les fotografies ordinàries. Verificació Godot/OpenGL: deu famílies de fauna admeses en versions antigues/v1/v2, equivalència exacta dels trets v2, deu famílies de flora i quatre direccions superats; captura del diàleg «Isòpode de pissarra» inspeccionada sense el 99% (`reports/isopode_descoberta_pixel_art.png`). Sense errors de renderitzat. Pendent escaneig interactiu en la partida d’Albert.

Explorador i ascensor integrats en pixel art. `explorador_pixel_art.png`: quatre orientacions escollides segons `explorer_facing`, pose de repòs i un pas de moviment alternat a 7 fps mentre camina; vestit blanc/gris, visor cian i motxilla segons la referència d’Albert. Punt d’ancoratge als peus, ombra baixa i anell cian; fotografia amb pose fixa. També substitueix el marcador geomètric de superfície. `ascensor_pixel_art.png`: plataforma metàl·lica baixa amb reixa, barana posterior, llums cian/ambre i accents taronja; substitueix el dibuix provisional tant a superfície com als accessos construïts subterranis, mantenint centre i àrea d’interacció. Forats encara sense ascensor conserven la representació de pou. Assets generats amb ImageGen integrada; prompts a `docs/PROMPTS_PLAYER_ASCENSOR.md`.

Godot 4.7.2: importació headless i renderitzats OpenGL sense errors. Captura de sala d’entrada amb explorador sobre la plataforma inspeccionada; mostra de les quatre orientacions/poses a `reports/player_ascensor_pixel_art.png`. Proves existents de 59 roques, rutes/persistència i 3.066 punts de mineral superades; vuit perfils renderitzats. Limitacions: moviment inicial de dues poses, no cicle complet de caminar; pendent expedició interactiva i comprovació de pujada/baixada amb l’art nou.

Corregits els buits sobrants de paret al costat de les boques: abans s’eliminava un interval d’amplada lògica/2 + 5, tot i que el paviment visible utilitza una franja més estreta i afuada. Ara el contorn de paret es retalla amb el polígon exacte del paviment representat, tant per al tram curt d’una sortida com per a una galeria completa. El cache distingeix aquests estats i el pas actiu; no es modifica geometria lògica ni navegació. Prova headless d’amplada exacta, obertura en cantonada i contorn tancat superada. Captures OpenGL d’una sala procedural amb sis sortides, abans/després de completar les galeries, inspeccionades (`parets_boca_stub.png`, `parets_boca_galeria.png`). Regressió de 59 roques, 3.066 punts de mineral i vuit perfils superada. Rendiment amb cache: 4,49 ms local i 8,24 ms estrat enquadrat a la mateixa prova; invalidació i estat de món intactes comprovats. Pendent revisar aquesta mateixa sala del desament d’Albert en partida interactiva.

Optimització del renderitzat en estrats molt descoberts: les parets de galeria es retallaven contra totes les sales i es reconstruïen a cada fotograma, fins i tot fora de pantalla. Ara els retalls, parets, formacions, paviment de galeries i llums s’agrupen en geometria 2D reutilitzable en coordenades del món; les galeries fora de pantalla es descarten abans de preparar-les. Textures, UV, boques, escala i regles de descoberta/il·luminació es conserven. Cache temporal separat dels desaments, amb límits i invalidació per canvi de món o nivell. Les línies fines del relleu escalen amb el món en allunyar-se, sense forçar gruix mínim d’un píxel.

Mesurat en Godot 4.7.2/OpenGL, RTX 3060, 1440×900, llavor 134027, 12 fotogrames després d’escalfament: vista local amb totes les sales descobertes de 170,12 a 3,51 ms de CPU de dibuix; estrat complet isomètric de 224,99 a 7,19 ms, crides de dibuix de 22.396 a 1.136. No són FPS totals de partida. Prova de món/descoberta/posició intactes i invalidació de caches superada; regressió de 59 roques i 3.066 punts de mineral superada; vuit perfils renderitzats sense errors. Captura de sala+galeria inspeccionada. Informe i reproducció a `reports/RENDIMENT_RENDERITZAT.md`. Limitacions: construcció inicial puntual del cache (fins a 269 ms en enquadrar tot l’estrat fred de prova); no s’ha mesurat la generació inicial de textures dels altres biomes ni jugat una expedició interactiva llarga. Següent pas: revisar fluïdesa amb el desament avançat d’Albert.

Plantes i animals ampliats 2,2 vegades a la sala isomètrica, conservant la mida relativa determinada pels trets de cada espècie i l’ancoratge a terra. Escala compartida entre dibuix i àrees de selecció; enquadrament de fotos i descobertes ampliat segons el volum del subjecte per no retallar-lo. Mapa i icones conserven l’escala anterior. Captura de zoom d’entrada inspeccionada amb la nova mida; Godot/OpenGL supera les comprovacions de dades i deu famílies de flora. Dos fitxers de captures intermitges no s’han pogut sobreescriure en aquesta passada; les captures de zoom d’entrada, enquadrament i descoberta sí que s’han generat. Pendent revisar interactivament els clics i les fotos.

Corregida la connexió de flora pixel art: el filtre anterior només admetia `falguera` i deixava coralls/molses amb el dibuix geomètric antic. Ara totes les receptes procedurals de flora utilitzen les peces noves, amb els seus trets intactes. Els deu identificadors de família antics sense recepta tenen una recepta només visual de compatibilitat, sense modificar identitats ni desaments. Sala, icones, retrat i selecció comparteixen la mateixa resolució de recepta. Prova OpenGL de les deu famílies amb IDs procedurals i antics superada, estabilitat de dades comprovada i captura del diàleg «Flora nova · Corall de basalt» inspeccionada (`reports/corall_descoberta_pixel_art.png`). La primera passada va trobar dos errors temporals d’escriptura de captures; repetida la prova per verificar el resultat. Les famílies comparteixen l’atlas modular inicial, no tenen encara atlas artístics específics per bioma. Pendent revisió interactiva d’escaneig.

Primera prova executable de flora/fauna modular pixel art a Coves oxidades. `scripts/organism_pixel_art.gd` munta sprites transparents segons les receptes existents, sense regenerar espècies ni moure els seus llocs: falguera amb 1–5 tiges, tres fulles, textures de tija, borrons/flors/espores, color/mida/llum; escarabat (també família fèrrica) amb 1–4 potes, color/mida, patrons, cuirassa/espines/pèl, antenes i cua. Fulles amb petits desplaçaments discrets i dues poses de flor/càpsula; potes amb quatre poses alternades, aturades durant les pauses. Direcció escollida entre quatre dibuixos segons el desplaçament real, inclosa la tornada. La patrulla i la navegació continuen essent les anteriors. Fotografies i icones de catàleg utilitzen una pose fixa. Àrees de selecció ampliades al volum dels organismes. Les altres famílies conserven el dibuix anterior; no representa l’acabat final dels altres biomes.

Assets generats amb ImageGen integrada: `flora_peces_netes.png`, `fauna_cossos_orientats.png`, `fauna_apendixs.png`; fonts i prompts a `docs/PROMPTS_ORGANISMES.md`. Verificat en Godot 4.7.2: importació headless, renderitzat OpenGL de dues variants per organisme i quatre instants, estabilitat de dades/identitats durant el dibuix i selecció de quatre direccions. Captures de mostra, sala, zoom d’entrada i enquadrament a `reports/organismes_*.png`; mostra ampliada i captura de sala inspeccionades. Regressió: 59 roques amb rutes/persistència i 3.066 punts de clic de minerals superats; vuit perfils renderitzats sense errors. Limitacions: animació modular inicial (no cicle complet de cos), vistes posteriors de cuirasses/espines encara necessiten poliment artístic; no s’ha executat expedició interactiva ni validat encara el clic/escaneig manual de les noves siluetes. Següent pas: revisar aquesta prova amb Albert abans d’ampliar famílies i biomes.

Àrea de clic dels jaciments corregida: comparteix el rectangle exacte del sprite i consulta l’alfa de la cel·la del mineral, incloent tota la roca visible, en lloc del petit radi al peu. Els marges transparents no capturen clics; descoberta, extracció i abast d’eina mantenen les regles existents. Imatge alfa carregada una sola vegada en memòria. Prova executada amb Godot/OpenGL: 3.066 punts opacs acceptats entre els tres minerals i zooms 0,8/3,5/8; punts fora del rectangle rebutjats. Renderitzats sense errors i proves existents superades. Pendent clic manual en partida.

Balisa desplegada amb sprite propi pixel art isomètric: suport de tres peus, metall fosc, accents taronja i emissor cian. Asset transparent `assets/sprites/balisa_desplegada.png`, generat amb ImageGen integrada (prompt a `docs/PROMPT_BALISA.md`). Substitueix el marcador provisional de balisa a la sala, amb ancoratge a terra i nearest; conserva la icona del mapa, l’abast, el desament i les regles de desplegament/recuperació. Captura OpenGL en una sala fora de l’entrada inspeccionada (`reports/balisa_desplegada_preview.png`); importació headless i renderitzat de vuit perfils sense errors. Proves existents de navegació/persistència superades. Pendent desplegar i recuperar interactivament.

Jaciments actius amb lluïssor suau pulsant del color del mineral i tres reflexos petits en creu pixel art, desfasats per sala. Es conserva íntegre el sprite de roca; el halo queda arran de terra. Efecte condicionat a la descoberta i al mineral pendent: la roca esgotada no brilla. Les fotografies ometen els reflexos animats. Godot/OpenGL ha renderitzat els tres minerals i els vuit perfils sense errors; captura de quars inspeccionada. Proves existents de navegació i persistència superades. Pendent valorar el ritme de l’animació en partida interactiva.

Correcció artística: eliminades les vetes fetes amb rectangles de dibuix. Nou atlas transparent `assets/sprites/jaciments_minerals.png`, generat amb ImageGen integrat a partir de les roques existents: ferro, quars, magnetita i roca esgotada, amb mineral dibuixat dins les esquerdes i perspectiva isomètrica. Ancoratge a terra, escala comuna i filtratge nearest; conserva jaciments i recompenses. Els fanals tornen a ser exactament quatre: es trien quatre vèrtexs maximitzant la distància mínima entre parelles (empat per suma de distàncies), 5 unitats cap endins, amb resultat en memòria cau. Substitueix la decisió anterior d’un fanal per vèrtex. Importació headless i renderitzat OpenGL dels vuit perfils sense errors; captures dels tres minerals generades, captura de quars inspeccionada amb quatre fanals separats. Proves existents de 59 roques superades. Pendent extracció interactiva. Prompt de l’asset a `docs/PROMPT_JACIMENTS.md`.

Vetes integrades sobre una roca pixel art isomètrica de l’atlas existent, substituint el jaciment poligonal provisional. Tres minerals confirmats per Albert: ferro, quars i magnetita, amb vetes esglaonades de colors diferenciats. Només els jaciments reals mostren veta i desapareix en extreure-la; la roca continua al lloc. La variant decorativa amb cristalls queda exclosa de les roques ordinàries per evitar falsos jaciments. Es mantenen posicions, interacció, recompenses i descoberta. Godot 4.7.2: vuit perfils renderitzats sense errors i proves de navegació/persistència existents superades; captura d’entrada inspeccionada. Pendent inspecció interactiva de quars i magnetita i extracció.

Fanals de sala situats a cada cantonada del contorn procedural, amb el peu 5 unitats cap a l’interior perquè reposi al paviment. Substitueix els quatre fanals anteriors desplaçats cap al centre i s’aplica a tots els biomes amb les mateixes regles d’il·luminació. Godot 4.7.2: renderitzats els vuit perfils sense errors; captura de la sala d’entrada inspeccionada amb els fanals al perímetre. Proves existents de navegació i persistència de les 59 roques superades. Pendent revisió interactiva durant l’exploració.

Desactivades totes les fitxes flotants de sala en vista isomètrica. Passar el cursor per una sala visible actualitza la fitxa lateral; en sortir-ne torna a la sala seleccionada. Al mapa es manté la fitxa flotant. Llums de galeria desplaçades 4,5 unitats cap a l’eix (limitat a la meitat de la semiamplada) perquè la carcassa quedi dins del paviment, mantenint l’orientació local. Captura sala+galeria inspeccionada amb llums interiors; renderitzats vuit perfils sense errors i proves de les 59 roques superades. Pendent prova interactiva del cursor.

La informació detallada de sala s’ha mogut del centre superior a una fitxa lateral dreta sota «Opcions»: capçalera amb número de sala, percentatge destacat, barra de progrés i llista d’escaneig, galeries, troballes i accessos. La columna incorpora la fitxa en el càlcul d’escala per evitar la barra d’equip; s’oculta a la superfície, al mapa i quan es travessa una galeria. La zona superior recupera l’espai de càmera anterior. Captura OpenGL inspeccionada amb la fitxa a la posició sol·licitada, renderitzats vuit perfils sense errors en Godot 4.7.2 i comprovacions de les 59 roques superades. Pendent revisió interactiva en resolucions més petites i sales amb totes les categories.

Les llums planes de les galeries s’orienten segons la tangent local de cada tram. La planta del llum gira en coordenades lògiques abans de projectar-la en isomètric, de manera que segueix la corba i l’aplanament del terra. Captura OpenGL sala+galeria regenerada i inspeccionada; Godot 4.7.2 sense errors i proves de navegació/persistència de les 59 roques superades. Pendent revisió interactiva en galeries amb altres orientacions.

Distribució de roques revisada (`rock_spacing_version=2`): mostreig de tota la caixa del contorn, menys agrupacions i separació mínima proporcional al radi, incloent obstacles previs. Reserva central més àmplia. Els desaments antics recuperen les cel·les ocupades pels registres de decoració v1 abans de redistribuir una vegada; es mantenen les exclusions de jugador i ruta activa. Resum superior isomètric ampliat amb tasques, escaneig, galeries, troballes i accessos, compartint les mateixes dades que la fitxa de cursor. S’organitza en tres files; la fitxa flotant de la sala activa s’oculta per no duplicar-les. No mostra tasques desconegudes en sales sense escanejar.

Llums pixel art integrades a tots els biomes: fanals industrials a les sales (`fanals.png`) i llums planes arran de terra a les galeries (`llum_galeria.png`), sense pals. Els quatre fanals es reparteixen prop dels marges, inclosa l’entrada, i conserven la il·luminació i les regles de descoberta existents. Verificació Godot 4.7.2/OpenGL: migració de roques estable, 59 bloquejos/rutes alternatives i persistència comprovats; renderitzats els vuit perfils sense errors i inspeccionada captura de sales i galeria amb les dues classes de llum i resum superior. Pendent expedició interactiva i revisió en diverses resolucions.

Corregit l’ancoratge de formacions: estalagmites exactament al terra projectat (`foot`), també a les parets davanteres; estalactites a la vora superior de la cara. Retirat el desplaçament interior del 12% que les separava dels extrems. Captura OpenGL oxidada inspeccionada, renderitzats els vuit perfils sense errors i proves de les 81 roques sòlides superades. Pendent revisió interactiva.

Retirats els sprites de pedres col·locats damunt el coronament: semblaven objectes solts sobre la paret. Les formacions penjants i de peu ara s’endinsen un 12% dins la cara de roca. Eliminat el contorn de color de sales en vista isomètrica, inclòs el ressaltat en passar-hi el cursor; el mapa superior conserva els contorns. Captura OpenGL regenerada i inspeccionada sense pedres al coronament ni marc cian; renderitzats els vuit perfils sense errors i comprovacions de les 81 roques sòlides superades. Pendent comprovació interactiva.

Estalactites i estalagmites a les cares de paret de sales i galeries, amb atlas pixel art de quatre variants penjants i quatre de terra (`formacions_gruta.png`). Color interpolat entre roca mitjana i clara del bioma actual, mida limitada per l’alçada de la cara i distribució estable segons coordenades/llavor. S’ancoren al coronament o al peu de la paret, fora de les boques ja retallades i sense modificar terra transitable. Importació i captures OpenGL dels vuit perfils amb Godot 4.7.2 sense errors; inspeccionada la sala oxidada. Les comprovacions de les 81 roques sòlides continuen passant. Pendent revisió visual en moviment i de la resta de perfils.

Primera passada de parets amb volum orgànic segons la referència: perfil d’alçada irregular continu i estable per coordenades/llavor, cares de roca amb recessos foscos, coronament amb gruix, fragments pixel art i ombra de contacte. El mateix renderer segueix sales i galeries, amb 17 unitats orientatives al fons i 7 al davant i variacions locals; conserva els colors del bioma i les boques obertes. No altera màscares ni navegació. Captures OpenGL de sala i sala+galeria inspeccionades després de suavitzar una primera vora massa dentada; renderitzats vuit perfils sense errors en Godot 4.7.2. Les 81 comprovacions de col·lisió, ruta alternativa i persistència continuen passant. Acabat encara provisional respecte de la referència; pendent revisió en moviment, boira i diversos angles de galeria.

Decisió visual: completar una sala només en canvia el color al mapa superior. La vista isomètrica conserva el material i el contorn del bioma, sense tint verd de completada; es mantenen els indicadors de progrés i l’estrella.

Corregida la visibilitat de parets: cares texturades de 10 unitats al darrere i 5 al davant, amb coronament i contrast segons bioma. Les galeries ara dibuixen també cares de roca (abans només línies); els segments es retallen contra els contorns de les sales per mantenir les boques obertes, i els trams parcials conserven el degradat. Captura OpenGL `reports/parets_sala_galeria.png` inspeccionada amb dues sales connectades: textura i relleu visibles als dos tipus de paret. Godot 4.7.2 sense errors; les 81 comprovacions de bloqueig, desviament i serialització de roques tornen a passar. Pendent revisió interactiva amb moviment i boira parcial.

Roques sòlides i parets de gruta: s’han incorporat vuit siluetes pixel art addicionals (`roques_variants.png`), tenyides segons la paleta de cada bioma i combinades amb l’atlas de roques pròpies. Les roques decoratives anteriors es reemplacen per registres `world.solid_room_rocks_v1`, materialitzats una vegada i persistits amb el món, que bloquegen cel·les de la màscara real. Només s’ocupen cel·les amb anell obert de vuit veïnes, mantenint substitució de rutes al voltant; es reserven accessos, troballes, base, jugador i trajecte actiu en migrar un desament. Els obstacles ja existents també es representen amb variants pixel art. Parets amb textura `paret_gruta.png` tenyida per bioma, alçada de 3 unitats projectades i menys alçada al davant; les obertures de les galeries es conserven.

Verificació amb Godot 4.7.2/OpenGL: 81 roques bloquegen segments, les 81 tenen ruta alternativa transitable d’un costat a l’altre i la serialització conserva registres i màscara. Captures dels vuit perfils completades sense errors; inspeccionades visualment Coves oxidades i Galeries glacials (mateixa geometria de prova, canvi de perfil visual). No s’ha fet expedició interactiva ni bateria multillavor d’aquesta migració. Següent pas: revisar lectura i col·lisions durant moviment real i validar els altres perfils visualment.

La decoració de sales ara utilitza sprites pixel art isomètrics aprovats, sense plaques metàl·liques (`assets/sprites/roques_biomes.png`, atlas 4×2 amb vuit perfils). Inclou agrupacions de roca, grava i fragments minerals; distribució i escala variades per llavor, sense rotacions que trenquin la perspectiva. Substitueix les formes geomètriques provisionals afegides abans. Ancoratge al 78% de cada cel·la, separació entre agrupacions, marges al contorn i reserves per a accessos, base i troballes. Captura OpenGL de Coves oxidades regenerada i inspeccionada amb Godot 4.7.2 sense errors. Pendent inspeccionar visualment els set perfils restants i la lectura en moviment.

Decoració procedural comuna a tots els biomes: pedres petites amb relleu, fissures angulars i variants minerals (fragments cristal·lins/glacials, crostes minerals als biomes verd i violeta, vetes càlides geotèrmiques). Quantitat proporcional al radi, intents acotats i distribució estable per llavor/sala. Respecta contorn, descoberta, accessos, petjada de base i posicions de troballes. Són detalls visuals sense col·lisió ni recompenses. Godot 4.7.2 OpenGL ha generat una captura de Coves oxidades sense errors, inspeccionada; pendent inspecció artística dels altres biomes i expedició interactiva.

Les galeries de Coves oxidades comparteixen ara la textura pixel art de les sales, amb el mateix període de 32 unitats i UV ancorades al món. Es conserva el degradat de visibilitat dels trams parcials. Importació/editor headless amb Godot 4.7.2 completada sense errors (sortida 0); pendent inspecció visual d’una galeria en partida.

Base de Coves oxidades integrada arran del terra: nova variant `assets/sprites/base_coves_oxidades_arran_terra.png` sense plataforma de roca ni vora vertical de diorama. Ancoratge del sprite ajustat al contacte del suport frontal (88% de l’alçada del PNG). L’original es conserva. Importació i captura OpenGL amb Godot 4.7.2 completades sense errors; captura inspeccionada amb edifici recolzat directament al paviment, sense plataforma ni halo blanc. Pendent revisió interactiva en la partida d’Albert.

Reajustada l’escala del paviment oxidat: cada mosaic ocupa 32 unitats del món (abans 96), amb pedres tres vegades més petites per acostar-les a les del peu de la base. La mida de repetició és constant en totes les sales i amb qualsevol zoom. Captura OpenGL de Godot 4.7.2 regenerada i inspeccionada a `reports/terra_pixelart_preview.png`, sense errors; pendent validació artística d’Albert en la partida.

Terra pixel art integrat a les sales de Coves oxidades (1–3), amb un període fix de 96 unitats del món per mosaic. Corregida la causa de les franges: el mode de repetició del CanvasItem es restaurava abans de renderitzar les ordres de dibuix; ara queda activat des de `_ready`. Eliminats els detalls plans de roca superposats en aquest bioma. Les galeries mantenen el seu material. Captura real OpenGL amb Godot 4.7.2 inspeccionada a `reports/terra_pixelart_preview.png`: la roca cobreix la sala sense franges ni estirament. El visor `scripts/floor_preview.gd` genera la captura sense carregar ni escriure perfils. No s’ha fet una expedició interactiva; queda revisar la repetició del mosaic en més sales i ajustar-ne el contrast si cal.

La col·locació de bases també cerca escales menors en sales de desaments antics i comprova que el rectangle projectat del sprite no tapi l’ascensor. Abans es podia retornar una petjada buida i ocultar la base. Inici headless de quatre fotogrames amb Godot 4.7.2 completat amb sortida 0 i sense errors; pendent confirmar visualment la partida afectada.

Corregit l’error de parseig a `_biome_base_footprint`: els factors dels bucles són `float` i l’ancoratge és `Vector2` explícit. Verificat amb Godot 4.7.2 esperant la finalització real del procés: importació/editor headless i inici de l’escena durant quatre fotogrames, tots dos amb sortida 0 i sense errors. Les comprovacions anteriors que només mostraven la capçalera de Godot no acreditaven el parseig complet. La inspecció visual continua pendent.

La textura generada de roca oxidada es descarta: a escala de partida produïa blocs grans i no encaixava amb el terra. El nivell 1 torna al material procedural de soroll i detalls de roca existent. Pendent dissenyar un material pixel art amb escala comprovada en joc.

La sala d’entrada del nivell 1 usa com a prova el sprite de la base de Coves oxidades, amb filtre de veí més proper. La petjada de col·locació ara cobreix la mida mundial del sprite i reserva un marge mínim a l’ascensor. Els generadors de les primeres sales dels biomes (nivells 1, 4, 7, 10, 13, 16 i 19) imposen un radi mínim a l’entrada perquè hi càpiga la base. La versió del generador ha pujat a p0b-5. Asset: `assets/sprites/base_coves_oxidades.png`. Pendent verificar diverses llavors i inspecció visual interactiva.

La base de bioma manté una silueta reutilitzable amb carcassa fosca facetada, porta emmarcada, finestra de servei, antena i llums en blocs nítids. Els accents i els panells varien segons el perfil de profunditat. La petjada continua dins del contorn procedural i deixa més separació respecte de l’accés a l’ascensor; tots els punts es projecten amb la transformació de la sala. Godot 4.7.2 ha carregat el projecte en mode editor headless i ha iniciat l’escena en mode headless sense errors. Queda pendent la inspecció visual interactiva de les sales d’entrada −1 i −4 i dels dos zooms: la finestra de Codex ha tapat la partida activa durant aquesta sessió.

Els mòduls de les bases de bioma comparteixen la projecció 2D del terra. La planta es col·loca dins el contorn de la sala i les portes, finestres i llums segueixen les cares del mòdul. Una prova amb Godot i OpenGL ha comprovat la planta dins la sala del −4 i l’accés a Equip i millores.

Les bases de bioma tenen un mòdul construït a la sala d’entrada i una icona d’edifici. La fitxa i la navegació mostren «Base – nom del bioma». Una prova amb Godot i OpenGL ha comprovat el renderitzat de la sala d’entrada del −4, el nom al diàleg i l’accés a Equip i millores.

La vista isomètrica realça la sala ocupada i comparteix amb el mapa la fitxa de sala en passar-hi el cursor. Les sales completes tenen una estrella i terra verdós. Els resums marquen pujada, baixada i taller, i Opcions permet desactivar les ones sense ocultar els cercles de cobertura. Una prova amb Godot i OpenGL ha comprovat la detecció de la sala en totes dues vistes i la restauració de la preferència d’ones.

Els trajectes automàtics cap a tallers, base i accessos utilitzen galeries completades. Els trams parcials es dibuixen sobre l’eix de la galeria procedural, inclosos els traços de desaments anteriors. S’ha comprovat la projecció d’un traç esglaonat i el retorn al taller del −4 amb Godot.

Al mapa, passar el cursor sobre una sala visitada mostra l’escaneig i les tasques de la sala. La sala rep una estrella quan s’ha escanejat, s’han recorregut totes les galeries que hi connecten i s’han completat l’anàlisi, l’observació o l’extracció presents. Una prova headless ha comprovat el còmput de tasques pendents i completades.

Les plantes, els animals i les vetes dels estrats nous es reparteixen per la superfície transitable de la sala. El punt de descens també es genera dins la seva sala i es guarda al món per mantenir alineats el dibuix, el clic i l’arribada en pujar. La prova headless ha comprovat posicions transitables i repetibles en 12 llavors i el trajecte entre −1 i −2.

Els estrats nous apliquen perfils de geometria per bioma, amb proporcions de sala, amplada i curvatura de galeria i connexions opcionals pròpies. Les paletes de terra i roca també varien. Els estrats desats conserven la geometria. Les files amb taller permeten caminar fins a la sala d’entrada, també quan s’arriba des de baix. «Enquadra el mapa» està disponible en vista isomètrica. Una prova amb Godot i OpenGL ha comprovat la connectivitat i els centres transitables en 56 generacions, el retorn a peu al taller del −4 i l’enquadrament dels contorns isomètrics.

El menú «Partida» permet eliminar el perfil seleccionat o la partida local amb confirmació. S’eliminen el desament, la còpia de reserva i els fitxers temporals del perfil. Una prova amb Godot i OpenGL en dades aïllades ha comprovat la cancel·lació, l’eliminació del perfil actiu i de la partida local, i la conservació d’un altre perfil.

La generació de flora i fauna tria només tipus propis del bioma. Les característiques individuals continuen variant per llavor. Una prova headless ha comprovat la selecció als 20 estrats. Els estrats ja desats conserven els organismes que s’hi havien generat.

El primer escaneig d’una espècie al perfil obre una fitxa amb el nom i una captura ampliada. Si el subjecte queda fora de l’enquadrament es mostra la seva il·lustració procedural. Una prova amb Godot i OpenGL ha comprovat la captura en el primer escaneig i que no es repeteix en tornar a escanejar la mateixa espècie.

La base de trets d’organismes genera receptes i noms per a flora i fauna. La fauna incorpora protecció, antenes, cua i moviment, i la flora combina forma de creixement, tiges, fulles, color, mida, textura, terminacions i luminescència. Les receptes es desen amb el nivell i el catàleg conserva les receptes de versions anteriors. Una prova amb Godot i OpenGL ha verificat la generació per llavor i el renderitzat de les targetes de flora i fauna.

La fauna nova es genera combinant un tipus de base amb 1–4 potes, sis colors, pèl opcional, cinc mides i quatre patrons. La recepta versionada identifica cada variant al desament i al catàleg. Una prova amb Godot i OpenGL ha comprovat variants en dotze llavors, repetició de llavor i targetes renderitzades al catàleg.

Els nivells generats amb la revisió biològica 2 combinen flora i fauna pròpies de la zona i visitants d’altres zones. Cada organisme té un 60% de probabilitat de ser del grup local, i flora i fauna poden compartir sala. L’espècie, la sala i el punt dins la sala es determinen per llavor i els nivells desats conserven les assignacions anteriors. Una prova amb Godot i OpenGL ha verificat el mostreig de les vuit zones, dotze llavors diferents, sales compartides, repetició de llavor i restauració de desament.

En morir es tanca l’expedició i la següent comença amb una llavor nova. El perfil conserva les fites, l’historial i el catàleg. Les caixes de recuperació s’han retirat i els desaments antics que les contenen es poden continuar carregant.

«Partida → Historial d’expedicions» mostra les expedicions del perfil, el rècord de profunditat, les morts i les dates de les millores, modificadors comprats i fites. El catàleg conserva flora, fauna i fotografies entre expedicions. Les troballes històriques no puntuen en una expedició nova. En carregar un desament anterior es recuperen les espècies i les fotos que encara hi consten. Una prova amb Godot i OpenGL en un perfil aïllat ha comprovat una millora de botes, una fita, una mort, la represa des de disc i la continuïtat del catàleg i de les fotos.

Les fites −4, −7, −10, −13, −16 i −19 desbloquegen, respectivament, una balisa, una bateria de casc, un ús de caixa d’eines, una reserva d’oxigen, una farmaciola i un ús d’escala. Les recompenses s’acumulen i s’apliquen en iniciar una nova expedició. El selector de profunditat mostra les estrelles i el botó «Fites» explica cada recompensa i l’estat. Una prova amb Godot i OpenGL ha comprovat les estrelles, la restauració de l’estat desat i l’equip inicial després de morir.

La navegació permet generar fins al nivell −20. El −19 i el −20 generen 40 sales per llavor i reserven la sala 40, la més llunyana de l’entrada en línia recta, per a la baixada o la investigació final. Els nivells intermedis reutilitzen el generador i els continguts provisionals existents. Una prova headless ha verificat 50 llavors amb 40 sales, connectivitat i centres transitables, i ha provat el descens −19 → −20 i l’activació i captura de desament del final. Queda pendent la comprovació visual i una expedició completa a peu.

La sala d’entrada del primer nivell de cada bioma i la del −19 tenen accés al taller complet des d’«Equip i millores». El taller reutilitza les compres, reparacions, fabricació, millores i modificadors de la superfície i manté els costos. Obrir-lo no recarrega les reserves. Una prova amb Godot i OpenGL ha comprovat una compra real al −1 i ha validat les regles d’accés de les fites posteriors amb una profunditat simulada. Els nivells del −4 en endavant encara no són jugables.

«Enquadra el mapa» centra les sales, les galeries i les sortides al rectangle lliure entre les estadístiques, la navegació i els panells laterals. La llegenda ocupa la primera posició de la columna dreta. La caixa d’eines només avisa per l’estat del vestit, les botes, l’eina de mineria i l’escàner biològic si encara té usos. Una prova automatitzada amb Godot i OpenGL ha comprovat els contorns projectats, la posició de la llegenda i els avisos de la caixa.

El mapa i la vista isomètrica mostren el nom i la profunditat sobre les estadístiques del nivell. Just a sota hi apareixen el número de sala, el percentatge d’escaneig i les icones de les troballes visibles. La llegenda queda fixa a la dreta. Una prova automatitzada amb Godot i OpenGL ha comprovat l’ordre vertical del HUD, el percentatge de la sala inicial i la visibilitat de la llegenda en totes dues vistes.

Les ones de cobertura triguen 12,8 segons a arribar al límit del senyal a totes dues vistes. Les botes es desgasten a la meitat del ritme anterior per distància. La llum del casc canvia automàticament quan l’explorador passa entre zones il·luminades i fosques. Godot en mode headless ha comprovat l’encesa, l’estalvi de càrrega i que el canvi automàtic no gasta recanvis. Queda pendent la comprovació visual en partida.

El selector de profunditat mostra els nivells 0 a −20 amb separadors cada tres nivells subterranis, el percentatge per nivell visitat i el desglossament de cinc categories en passar-hi el cursor. Les destinacions jugables es poden seleccionar per encadenar els trajectes a peu pels accessos coneguts. La comprovació prèvia estima oxigen i desgast, avisa de despreniments i bloqueja descensos sense escala. Els nivells −4 a −20 hi figuren com a pendents. Godot amb OpenGL ha comprovat la navegació del −3 a la superfície i el retorn al −3, els percentatges del selector i l’avís d’oxigen.

El menú Partida permet crear perfils locals amb un desament per perfil, desar manualment i carregar. El primer perfil adopta l’expedició que hi ha en pantalla. Els perfils següents comencen una partida independent. Es desa automàticament cada tres segons de joc, amb perfil o amb la partida local, i també als canvis de nivell, al retorn a la base, en morir i quan es tanca la finestra. En obrir el joc es reprèn l’última partida activa. Abans de carregar un perfil es desa la partida activa, també si es tria el mateix perfil. Una prova headless amb fitxers aïllats ha comprovat el desament periòdic, la represa, la recàrrega del perfil actiu i la persistència de la mort. Es materialitza el món sencer i es conserva una còpia de la versió anterior. Les textures del terra es tornen a dibuixar i les fotografies es desen en PNG. Godot amb OpenGL ha verificat dos perfils independents, la càrrega des d’una instància nova, la fotografia, l’estat d’equip i minerals, el retorn al nivell superior i la còpia de reserva. Els perfils són locals i es trien des del menú en iniciar el joc.

Els modificadors es compren, activen i desactiven dins de la fitxa de la peça a Millores d’equipament. Cada peça admet un mòdul actiu. Godot ha verificat que desactivar i reactivar un mòdul comprat no torna a cobrar-ne el cost.

Ferro, quars i magnetita es recullen i es mostren per separat. Les millores enumeren el ferro i els punts exigits, i en nivells de fita hi afegeixen quars o magnetita. La caixa d’eines és a Equip, comença amb un ús i en guanya un per nivell. El taller reposa un ús per dos de ferro. Una prova amb Godot i OpenGL ha comprovat el bloqueig sense el mineral, el descompte de les receptes i la reparació i reposició d’un ús.

La pestanya Modificadors del taller permet comprar i equipar soles, aïllaments, capçals de mineria i un filtre espectral. Cada peça admet un modificador actiu i canviar a un mòdul que ja s’ha comprat és gratuït a la base. Algunes sales del −2 i del −3 tenen aigua, gel o calor amb efectes sobre el moviment o el desgast. Les vetes especials de quars i magnetita i les espècies fèrriques requereixen el modificador corresponent. Godot amb OpenGL ha verificat els costos, el canvi de soles, el filtre fèrric i l’extracció de quars.

El topall de l’equip i els subministraments és el nivell 20. L’escala plegable és una sola peça amb un ús inicial i un ús addicional per millora. El requadre mostra els usos gastats i la capacitat total. Reparar-la a la base costa dos materials i recupera tots els usos. Per obrir el segon accés cal reparar l’escala o millorar-la.

El taller permet millorar els onze tipus d’equip i subministraments fins al nivell 10. Cada subministrament té botons separats per reposar o millorar. Materials i punts d’investigació comparteixen el saldo visible del taller, i la columna d’investigació s’ha integrat a les fitxes. Cada nivell de balisa suma 50 unitats d’abast. Godot amb OpenGL ha verificat les onze progressions, el topall, la despesa de tots dos recursos i la finestra amb la barra inferior visible. Els costos i increments són valors de prova.

Les millores d’equipament requereixen materials i punts d’investigació. El dipòsit, les reserves, el llum del casc, les balises, les farmacioles, les caixes d’eines i les escales tenen un segon nivell funcional. Godot ha verificat el bloqueig sense punts, el descompte dels dos saldos i els efectes del dipòsit i la farmaciola millorats.

El catàleg d’equip i millores s’obre en una finestra ampla. La graella de l’esquerra agrupa les operacions amb materials i el panell dret mostra les millores amb punts de recerca. Cada apartat indica el seu saldo. Una captura de Godot amb OpenGL ha verificat la disposició a 1440 × 900.

## Coves oxidades (nivells −1 a −3)

Els botons de Navegació porten l’explorador pels camins coneguts fins a l’accés superior o inferior. El botó de baixada apareix quan s’ha descobert l’accés, i el primer descens continua requerint una escala. Una prova headless ha verificat el recorregut amb els botons del −1 al −3 i de tornada a la superfície.

El primer bioma és jugable fins al −3. L’escala plegable i els seus usos es mostren a la barra d’equip. Cada accés nou consumeix un ús i els trajectes posteriors fan servir ascensors. Si només hi ha una veta en una sala veïna dins la cobertura inicial, s’hi afegeix una veta a la sala d’entrada del −1. El retorn conserva la generació i l’estat de cada nivell. Godot amb OpenGL ha verificat el bloqueig del segon accés amb l’escala esgotada i el descens després d’augmentar-ne la capacitat.

La llavor determina la distribució de flora i fauna i les espècies de cada sala, amb la molsa fèrrica i l’escarabat fèrric afegits al bioma. Godot ha verificat 50 llavors, 50 combinacions biològiques diferents al −3, els accessos en els dos sentits, el cost en escales i la disponibilitat de material inicial. La prova automatitzada situa l’explorador als accessos. Queda pendent una expedició completa a peu.

L’oxigen esgotat sense reserves resta vuit punts de vida per segon. Les botes trencades resten vida segons la distància caminada. Una prova headless ha verificat el desgast en moviment, l’ús automàtic de la reserva i la mort per falta d’oxigen quan la vida arriba a zero.

La pols d’un despreniment s’assenta però les pedres queden al túnel fins que es retiren. Si l’explorador és a dins quan cau la galeria, pot perdre 25 punts de vida i 12 d’integritat del vestit. La casella Vida inclou el botó de farmaciola. Se’n dona una en començar, cada ús cura fins a 35 punts i al taller en costen dos materials. Una prova amb Godot i OpenGL ha verificat la ferida, la cura, les pedres persistents en canviar de nivell, la neteja i la mort al 0% de vida.

Els despreniments apareixen dins del túnel. En vista isomètrica l’explorador s’hi acosta i espera davant de les pedres. Clicar-les gasta cinc punts d’integritat de l’eina de mineria i permet reprendre el trajecte. L’espera també acaba quan expira l’incident al cap de dotze segons.

Les ordres directes d’entrada a una galeria poden activar un despreniment aleatori de quatre segons. La pols marca les boques revelades i la primera exposició resta 12 punts d’integritat del vestit. L’incident expira automàticament. Godot en mode headless ha verificat el desgast únic i l’expiració. La comprovació visual de la pols queda pendent.

Els materials que l’explorador porta quan mor queden en una caixa al lloc de l’incident. Mentre hi hagi caixes pendents, el reinici torna a generar el nivell amb la mateixa llavor i reinicia l’equip i l’exploració. Godot en mode headless ha verificat que la caixa es conserva després del reinici i es recull una sola vegada. Les caixes es mantenen durant la sessió actual.

La base de superfície té un nou dibuix 2D amb relleu marcià, mòduls amb volum, plaques solars en perspectiva i una plataforma il·luminada al voltant de l’ascensor. Verificat amb captura de Godot i clic directe a l’ascensor per iniciar el descens.

El clic dret en una altra sala visitada, des de la vista isomètrica, ordena un recorregut per galeries completades. Les sales intermèdies pendents d’explorar encara provoquen una aturada. Godot amb OpenGL ha verificat el retorn a la sala anterior amb un clic dret i la llum del casc apagada.

La vista isomètrica conserva les sales visitades, amb el terra descobert de cadascuna, i els trams de galeria recorreguts del nivell actual. La prova de trànsit amb Godot i OpenGL continua passant amb el dibuix del nivell ampliat.

El trajecte isomètric dibuixa la galeria i el terra revelat de les dues sales amb la mateixa projecció. La càmera segueix l’explorador i manté el zoom quan arriba per la boca de la galeria. S’ha retirat el tall a negre entre vistes. Una prova amb Godot i OpenGL ha verificat el clic de sortida, el trànsit en vista isomètrica i l’arribada a la boca amb el mateix zoom.

Les icones de la sala isomètrica apareixen sota el percentatge. Les galeries recorregudes de punta a punta tenen llums i es poden tornar a travessar amb el casc apagat si hi ha senyal. Una prova amb Godot i OpenGL ha verificat que un tram desconegut queda bloquejat en foscor i que el mateix tram esdevé transitable quan la galeria consta com a recorreguda.

El primer accés al nivell −2 es mostra com un forat i requereix una escala plegable. La partida comença amb una escala i se’n poden comprar al taller per dos materials. El primer descens gasta l’escala i els trajectes posteriors fan servir l’ascensor. Godot en mode headless ha verificat la compra, el bloqueig sense escala, el primer descens, la pujada i el segon descens. La prova visual queda pendent.

L’equip inicial permet escanejar flora i fauna. Les sales es completen explorant-les i es revelen del tot al 90%. Els accessos inicials de nivell es continuen revelant en arribar-hi. L’escaneig territorial manual queda reservat com a possible millora futura. Godot ha carregat el canvi en mode headless.

## Fi de partida

La versió actual aplica la decisió posterior de reiniciar de zero quan mor l’explorador. L’oxigen esgotat sense reserves, el vestit o les botes al 0% i l’esgotament de les bateries fora de la sala d’entrada activen l’avís de fi de partida. L’avís mostra la causa i atura la simulació. En confirmar-lo es genera un món amb una llavor nova i es torna a la superfície amb l’equip inicial.

Godot 4.7.2 en mode headless ha verificat les quatre causes, el missatge corresponent i el reinici amb llavor nova i inventari inicial. Queda pendent la comprovació visual en partida.

9 de novembre de 2026 · Disseny 1.4

## Existeix

Document mestre amb els sis blocs i la revisió visual aprovada, guia visual, AGENTS.md, pla de fites i missatge inicial per a Codex.

## Implementació P0A i P0B

El paquet 1.3 s'ha extret a l'arrel del projecte i s'ha creat un prototip Godot 4 amb `project.godot`, escena principal i scripts propis. El projecte inclou un generador d'un nivell amb 20 coves, formes orgàniques, galeries, llavor editable i visor de llavors. El mapa general és superior; la vista d'exploració de sala és isomètrica 2D i reutilitza dades, coordenades, estat i màscara del mateix món.

P0B inclou màscara de terreny, obstacles, revelació local progressiva, escàner local i línia de visió. Encara no hi ha flora/fauna, recursos d'expedició, desament de partida ni progressió.

La vista normal del jugador només mostra coves visitades i sortides escanejades. El control «Mapa complet (dev)» revela la topologia generada per a inspecció; les ordres de moviment del mode jugador només poden seguir cel·les ja revelades.

## Verificació P0A

- Godot 4.6.2 stable carrega i inicialitza l'escena principal en mode headless.
- Bateria `scripts/seed_validation.gd`: 50 llavors, 20 coves per llavor, entrada vàlida, graf connectat i repetició determinista dins la mateixa execució. Resultat: 50/50 aprovades; informe a `reports/seed_validation_50.json`.
- La màscara rasteritza cambres i galeries en 220 × 150 cel·les. Les 50 llavors han passat connectivitat física, punts d'aparició i ruta de l'entrada fins a la cova més llunyana.
- P0B afegeix obstacles de roca deterministes, que es descarten si trenquen connectivitat; descobriment local i línia de visió bloquejada per parets/roques. L'escàner de sala revela el terreny visible de la cova actual, marca les seves sortides i pinta una petita zona d'arribada al començament de cada sala connectada; la resta de la cova veïna roman oculta. En zoom d'investigació es mantenen dibuixades les coves ja visitades; la cova actual i la capa d'informació revelada defineixen el detall visible.
- Les mateixes 50 llavors passen comprovacions de camí, bloqueig d'obstacles, línia de visió i abast de l'escàner restringit a la sala actual. Canviar les dades de càmera no modifica la posició ni la màscara descoberta.
- Les 50 llavors també validen una ordre sobre una boca coneguda, el trajecte transitable fins a la sala veïna i la continuació cap al seu interior després d'escanejar-la.
- La vista de jugador amaga les coves no visitades, les connexions no descobertes i el recompte total; el mapa de desenvolupament revela tota la xarxa sota una acció explícita. Les ordres a cel·les desconegudes queden bloquejades. Les 50 llavors validen visibilitat del mapa normal i del mode de desenvolupament.
- Les sortides escanejades es representen com boques de galeria pintades a la paret de la cova, en lloc de fletxes. Amb clic dret sobre una boca coneguda, l'explorador rep una ordre cap a la cel·la transitable revelada més propera de dins la sala. Els robots encara no són unitats implementades; podran reutilitzar aquest punt d'accés quan s'afegeixin. Si l'ordre s'ha donat sobre una boca coneguda i hi ha ruta, l'explorador travessa la galeria, entra a la cova connectada i continua fins al seu interior. En arribar no s'escaneja la nova sala automàticament; cal prémer «Escàner sala». El trajecte només s'habilita per la sortida escanejada; les altres coves i galeries continuen ocultes.
- La geometria es representa des de dades de món; el zoom/pan només canvia càmera i no modifica la posició de la unitat.
- Captura real del viewport Godot generada amb renderitzador OpenGL: `reports/prototip_screenshot.png`. Revisió visual: mapa, panells laterals, visor de capes i barra d'eines visibles; es van corregir els panells que s'estiraven/ancoraven incorrectament.
- `reports/mapa_complet_dev.png` mostra la mateixa llavor amb l'acció de desenvolupament activada; en mode jugador `reports/prototip_screenshot.png` només mostra la sala inicial i les seves dues sortides escanejades.
- Captura actualitzada després del canvi visual: `reports/prototip_screenshot.png`; les sortides s'hi veuen com galeries curtes pintades.
- No s'ha fet encara una sessió manual de joc amb entrades de ratolí/teclat; les comprovacions d'interacció s'han fet per la lògica del prototip i la captura del viewport.

## Fitxers principals

- `project.godot`
- `scenes/main.tscn`
- `scripts/main.gd`
- `scripts/world_generator.gd`
- `scripts/seed_validation.gd`
- `reports/seed_validation_50.json`

## Com executar

Obrir `C:\projectes\SubterraMars\project.godot` amb Godot 4 i prémer F6/F5. Per les comprovacions de dades: `godot --headless --path C:\projectes\SubterraMars --script res://scripts/seed_validation.gd`.

## Decisions recents que prevalen

Revisió visual 1.4 aprovada: mapa general superior i vista isomètrica 2D en entrar/inspeccionar una sala. No és un món 3D ni una escena fixa; totes dues vistes reutilitzen les dades procedurals. Nom confirmat: SUBTERRA: MARS. 20 nivells confirmats.

## Proposta de disseny pendent

Albert proposa que les millores de l'escàner permetin detectar progressivament més enllà de les sortides de la cova actual. La distància, els límits i quina informació s'hi revela encara no estan decidits. El prototip `p0b-2` manté l'escaneig limitat a l'interior visible de la sala actual i les seves sortides; no s'ha canviat el comportament implementat.

## Plantilla per a la següent actualització

Fita implementada:
Fitxers principals:
Com executar:
Proves executades i resultat:
No verificat:
Errors o limitacions:
Següent fita:

## Actualització 1.3

Nom i dues referències visuals confirmats. Arquitectura procedural i visor especificats. Aquesta actualització afegeix documentació, no implementació Godot. Les proves del generador continuen pendents.

## Estructura de profunditat confirmada — versió 1.3

20 nivells totals. Biomes: 1–3, 4–6, 7–9, 10–12, 13–15 i 16–18. Els nivells 19 i 20 tenen identitat estructural especial reconeixible, amb coves, espècies i investigacions procedurals. Noms i trets concrets provisionals. Vegeu la secció 24 del mestre. Conservar les garanties de navegació, objectius assolibles i persistència. P0A continua amb un nivell; els tres nivells de prova no substitueixen la campanya de 20.

## Actualització 1.3

Consolidats els 20 nivells, els sis grups de biomes i la generació especial de 19–20. Verificació documental i integritat del paquet; encara sense codi Godot ni proves de generació executades. Següent pas: implementar P0A.

## Actualització de desenvolupament P0A

P0A completat a nivell de prototip. P0B inclou màscara transitable, obstacles compatibles amb connectivitat, camins visuals, revelació local i escàner limitat a la cova actual. El mode jugador mostra només coves visitades/sortides descobertes i impedeix ordres a terreny desconegut. «Mapa complet (dev)» revela la topologia per inspecció. Godot 4.6.2 ha carregat l'escena; 50 llavors aprovades, incloent-hi l'abast local de l'escàner i el filtratge del mapa. Captures a `reports/prototip_screenshot.png` i `reports/mapa_complet_dev.png`. No verificat: sessió interactiva manual completa, flora/fauna ni persistència. Següent: validar controls en una sessió de joc i començar P0C.

## Actualització visual d'accessos a cova

S'han substituït les fletxes de sortida per boques de galeria pintades que interrompen el contorn. El clic dret a prop d'una sortida coneguda envia l'explorador a una cel·la transitable i revelada de la sala. Godot 4.6.2: bateria headless de 50 llavors aprovada; captura OpenGL actualitzada. Limitació: cap robot seleccionable encara, per tant les ordres a robot són futures.


## Actualització de trànsit entre coves

Una ordre a una boca coneguda ara encadena el desplaçament per la galeria fins a una cel·la d'arribada dins la sala veïna; en detectar l'entrada, s'escaneja la nova cova i l'explorador continua fins al seu interior. El descobriment del corredor i del punt d'arribada només s'aplica a la sortida escanejada. Verificació: seed_validation.gd aprovat amb 50/50 llavors, incloent-hi comprovació de pas i navegació a la sala següent. Captura del viewport regenerada. Després d'un primer signal 11 en execució concurrent, el llançament headless independent s'ha repetit i ha acabat correctament amb codi 0 (--quit-after 5).


## Actualització de memòria del mapa i escàner

Les coves visitades ja no desapareixen quan el zoom passa a vista d'investigació. En prémer «Escàner sala», la càmera centra la cova actual i puja com a mínim a zoom 1.5 perquè es vegi el terreny escanejat; les zones desconegudes continuen cobertes. Verificació: bateria de 50 llavors aprovada, incloent-hi persistència visual de sales visitades en zoom i centrat/zoom de l'escàner. Captures regenerades amb OpenGL.


## Actualització de persistència dels enllaços

Les galeries descobertes ara es dibuixen a qualsevol nivell de zoom i continuen visibles quan s'entra a la sala connectada i després se n'allunya. Només es dibuixa un corredor si se n'ha escanejat almenys una sortida; la capa d'informació desconeguda continua tapant els trams no revelats. Verificació: seed_validation.gd aprovat 50/50, comprovant en zoom d'investigació que l'enllaç d'entrada persisteix després d'escanejar la sala de destí. Captures regenerades amb OpenGL.


## Actualització de vista prèvia de sala connectada

En escanejar una cova, també es pinten les cel·les inicials revelades dins les sales veïnes connectades, a continuació del tram de galeria. El marc de càmera prioritza la cova actual i la sala veïna més propera perquè el jugador pugui percebre la continuïtat. No es dibuixa el contorn de la sala inexplorada i el seu centre continua ocult. Verificació: bateria de 50 llavors aprovada; cada sortida escanejada revela el punt d'arribada però no el centre de la sala. Captura OpenGL regenerada a
eports/prototip_screenshot.png.


## Actualització dels contorns revelats

Les coves completament escanejades mantenen el contorn complet. Per a una sala veïna encara no explorada, només es dibuixen els petits trams del contorn adjacents a cel·les revelades del seu inici; no es mostra la silueta completa. Verificació: 50/50 llavors; totes les sortides escanejades tenen cel·les inicials revelades i almenys un tram de contorn visible, amb el centre de la sala encara ocult. Captura OpenGL regenerada.


## Correcció: contorn només després d'escanejar

Es retira el contorn parcial de les sales veïnes. Abans d'escanejar una sala, no es dibuixa cap part del seu contorn, encara que el terra inicial sigui visible. Després de l'escaneig, la sala passa a visitada i es dibuixa el contorn complet com a les altres coves. Verificació: seed_validation.gd aprovat 50/50; confirma que les sales veïnes no es dibuixen com explorades abans de l'escaneig i sí després.


## Correcció: entrada a sala sense escaneig automàtic

L'entrada del jugador a una sala connectada només actualitza la seva ubicació. No marca la sala com a explorada, no pinta el contorn i no activa l'escàner. En prémer «Escàner sala», es revela la sala completa i es dibuixa el contorn. Verificació: seed_validation.gd aprovat 50/50, comprovant entrada sense contorn seguida d'escaneig explícit; captura i arrencada headless regenerades correctament.


## Actualització de les ordres a sala

El clic dret sobre una sala visitada o sobre la porció inicial revelada d'una sala veïna ara resol el punt clicat al punt transitable conegut més proper dins la sala i calcula la ruta. Això evita que l'ordre falli perquè el cursor cau sobre una cel·la desconeguda o no transitable. Les sortides no escanejades i les cel·les ocultes continuen sense ser destins vàlids. Verificació: bateria 50/50; cada sala veïna accessible s'ha seleccionat pel centre i s'ha validat un camí només per cel·les transitables/revelades. Arrencada headless i captura OpenGL correctes.


## Correcció de clics al costat del panell

La franja dreta de la finestra ja no es tracta sencera com a interfície; només els rectangles reals dels panells bloquegen ordres de mapa. Això permet clicar sales revelades situades sota o al costat del panell dret. La resolució del destí continua triant la cel·la transitable revelada més propera dins la sala. Verificació: seed_validation.gd aprovat amb 51 llavors (0–49 i la llavor reproduïda 134027), incloent-hi prova que una coordenada de mapa a la dreta del panell accepta clics i la coordenada sobre el panell queda bloquejada. Arrencada headless i captura OpenGL correctes.


## Descoberta de sortides per proximitat

Quan l'explorador s'acosta a la boca d'una galeria, aquesta sortida i el seu enllaç es marquen automàticament, encara que no s'hagi activat l'escàner. Només es descobreix la boca a la qual s'ha arribat; això no marca la sala com escanejada ni dibuixa el seu contorn complet. Verificació: bateria de 51 llavors aprovada, incloent-hi detecció per proximitat, permanència del contorn ocult i sense revelar el centre de la sala veïna. Arrencada headless i captura OpenGL correctes.


## Actualització de galeries orgàniques

El generador passa a p0b-2: cada connexió es construeix com una corba procedural suau i determinista, amb amplada variable segons la mida de les sales (aprox. 24–48 unitats). També s'ha afegit una neteja de cel·les transitables aïllades de la rasterització. Verificació: bateria de 51 llavors aprovada (inclosa 134027), amb comprovació explícita de curvatura i diversitat d'amplades, connectivitat de màscara, camins i escàner. Captura OpenGL regenerada.


## Correcció visual de les boques de galeria

S'elimina la franja rectangular que se superposava a la sortida. El contorn de la sala ara deixa una obertura ajustada a l'amplada de la galeria, retallant només el tram necessari de cada costat del polígon. En descobrir o escanejar una sortida, també es revela una petita zona de transició a la boca per evitar talls de boira de guerra en forma d'escala. Els clics dins d'una sala veïna revelada prioritzen la sala abans que la detecció de proximitat a la sortida. Verificació: bateria `seed_validation.gd` aprovada amb 51/51 llavors; captura interactiva amb OpenGL regenerada.


## Selecció amb vista d'anàlisi propera

En clicar una sala visible, aquesta queda seleccionada i la càmera l'enquadra en vista propera (`zoom >= 1.25`). La selecció només canvia càmera i resaltat; no mou l'explorador ni revela cel·les. La ruta queda com a indicació visual i continua calguent una ordre de moviment explícita per desplaçar-se. Verificació: bateria `seed_validation.gd` aprovada amb 51/51 llavors i arrencada/captura OpenGL regenerades.


## Selecció de sales abans de l'escaneig

El clic també selecciona un fragment inicial de sala que ja s'hagi revelat al mapa encara que la sala continuï inexplorada. La càmera se centra en el fragment visible, el ressalta suaument i entra en vista propera; no s'infereix ni es dibuixa el contorn complet, no s'afegeixen cel·les revelades i no es calcula cap ruta fins al centre ocult. La selecció continua sense moure l'explorador. Verificació: bateria `seed_validation.gd` aprovada amb 51/51 llavors; arrencada headless correcta.


## Escàner sense canvi de càmera

L'escàner ja no fa zoom ni centra les sortides quan s'activa. El botó només s'habilita després de seleccionar amb clic la sala on és l'explorador; clicar una sala veïna no permet escanejar-la a distància. Verificació: prova d'interacció puntual confirma que una sala veïna visible es pot seleccionar sense revelar ni moure, que l'escàner queda deshabilitat per a aquella sala i que, en seleccionar la sala actual, escaneja sense alterar zoom ni càmera; bateria general 51/51 aprovada.


## Augment de la vista d'anàlisi

La selecció d'una sala entra en un mode d'anàlisi diferenciat sobre el mateix mapa superior: canvia la capçalera a «ANÀLISI DE SALA», substitueix els controls de llavor per «TORNA AL MAPA», amaga panells de mapa i mostra les eines de la sala. El contorn conegut s'ajusta automàticament perquè ompli aproximadament el 84% de l'àrea disponible; un fragment inexplorat centra i amplia només les cel·les visibles. Esc i «TORNA AL MAPA» retornen a l'escala general. El zoom manual arriba fins a 8×. Verificació: bateria 51/51 aprovada; prova visual OpenGL confirma zoom 5.28× amb la sala ocupant la vista sense que els panells laterals la tapin. Captura a `reports/mode_analisi_sala.png`.


## Mode d'exploració local de sala

En seleccionar una sala s'entra a «EXPLORACIÓ DE SALA». La representació deixa d'ensenyar les altres cambres i els elements aliens; només mostra la cambra seleccionada (o el fragment que ja s'hagi revelat si no s'ha explorat), l'explorador, els obstacles locals coneguts i trams curts de les seves sortides descobertes. La resta de la xarxa no es regenera ni es perd: «TORNA AL MAPA» o Esc retorna a la vista general. El mode de desenvolupament tampoc no força la revelació d'altres sales dins d'aquesta vista. Verificació: `seed_validation.gd` comprova l'aïllament de sala, la boira de guerra i els trams de galeria; bateria 51/51 aprovada. Captura OpenGL actualitzada a `reports/mode_analisi_sala.png`.


## Actualització visual 1.4 — renderer isomètric procedural

Albert ha aprovat les dues referències visuals com a format real: mapa de xarxa superior i vista isomètrica 2D per explorar una sala. Les instruccions visuals antigues queden supersedides; es conserven les 51 respostes històriques del mestre.

`main.gd` projecta contorn, terra revelat, parets, obstacles, sortides conegudes i explorador en isomètric. El renderer llegeix la mateixa geometria, màscara transitable, coordenades, estat i boira de guerra que el mapa superior. La conversió de pantalla a món és inversible i s'ha comprovat sobre centres i punts del contorn; canviar de vista no regenera ni mou la unitat. El terra i sprites són encara geometria provisional; flora, fauna, robot, llums i recursos com a entitats procedurals encara no estan implementats.

Verificació: `seed_validation.gd` aprovat amb 51/51 llavors, inclosa la prova de projecció isomètrica d'anada/tornada. Captura del renderer amb OpenGL generada a `reports/mode_analisi_sala.png`; és una comprovació visual de prototip, no una sessió manual de joc. Següent pas: provar moviment amb clic dins la vista isomètrica i millorar parets, materials i contingut procedural de sala.

## Sortides de sala isomètriques

Les sortides descobertes ja no es dibuixen com a punts: es representen com galeries amb paviment i murs laterals, seguint la corba procedural original des de la boca de la sala. El renderitzat respecta la màscara revelada i s'atura al límit d'una sala veïna inexplorada. Verificació: `seed_validation.gd` aprovat amb 51/51 llavors; captura OpenGL actualitzada a `reports/mode_analisi_sala.png` i inspeccionada. No s'ha fet una sessió manual de moviment dins del joc.

## Ajust del llindar isomètric i visibilitat del jugador

La revisió de captura va mostrar que dibuixar el corredor sencer sobre la cambra el feia desencaixar de la boca i podia creuar visualment el jugador. Ara la cambra retalla el mur a la sortida i només hi dibuixa un tram curt de galeria des de la posició exacta de la boca; el paviment s'ordena sota la cambra i la unitat es dibuixa al davant tant dins la sala com dins aquest tram. La generació procedural i les rutes no s'han canviat. Verificació: `seed_validation.gd` aprovat amb 51/51 llavors; captures OpenGL revisades, inclosa `reports/sortida_isometrica.png` amb l'explorador al llindar. Encara no s'ha fet una sessió manual amb clics de moviment.

## Retorn automàtic al mapa en sortir de la sala

Quan l'explorador travessa el límit de la sala seleccionada cap a una galeria, la vista isomètrica retorna al mapa general i centra la càmera en la seva posició. L'ordre de moviment i la ruta continuen actives, de manera que el jugador es veu recórrer el mapa i pot arribar a la sala següent. La transició no s'activa només per seleccionar o enfocar una altra cambra. Verificació: bateria `seed_validation.gd` aprovada amb 51/51 llavors; ara inclou una prova de sortida de cambra i retorn automàtic al mapa. No s'ha fet una sessió manual de clics.

## Transició amb el túnel visible

S'ha corregit el canvi prematur de vista: després de creuar la paret, el jugador continua veient i recorrent el tram isomètric curt del túnel; només en deixar-lo torna al mapa general. El mapa se centra en el jugador amb zoom 1.1 per mostrar la cambra propera i el corredor descobert, en lloc de saltar a l'escala global 0.62 durant la sortida. Verificació: `seed_validation.gd` aprovat amb 51/51 llavors i comprovació que el mode isomètric es manté dins del tram, després torna al mapa amb el corredor dibuixat. Captura OpenGL a `reports/transicio_mapa_tunel.png` (map_mode=true, corridor_visible=true).

## Sortida manual del mode d'inspecció

S'ha retirat el canvi automàtic de vista en travessar una boca. La inspecció es manté activa mentre el jugador recorre el corredor; en prémer «SURT D'INSPECCIÓ» (o Esc) es torna al mapa general, centrat i amb zoom 1.1. El jugador continua dibuixat al corredor connectat mentre la inspecció és activa. Verificació: `seed_validation.gd` aprovat amb 51/51 llavors; la prova mou l'unitat pel tram, comprova que la vista no canvia automàticament i activa la sortida manual, validant que el túnel queda visible al mapa.

## El jugador ha de canviar de vista abans de sortir de la sala

En mode d'inspecció, la ruta de moviment queda retallada al contorn transitable de la sala seleccionada i cada pas de moviment comprova el límit abans d'actualitzar la posició. Si una ordre intenta travessar una sortida, el jugador s'atura a l'última posició interior i apareix l'avís «SURT D'INSPECCIÓ PER TRAVESSAR LA SORTIDA». Cal prémer «SURT D'INSPECCIÓ» (o Esc) per canviar al mapa; aleshores es pot continuar el moviment pel túnel sense perdre l'estat ni la posició del món. Verificació: `seed_validation.gd` aprovat amb 51/51 llavors, incloent moviment dins la sala, bloqueig del límit, canvi al mapa i moviment posterior. Captura OpenGL revisada a `reports/transicio_mapa_tunel.png`; el personatge roman dins la sala fins al canvi de vista.

## Detecció propera i terra de sala

En acostar-se a menys de 80 unitats del perímetre d'una cova encara no explorada, l'explorador en detecta un senyal aproximat. El marcador es pot seleccionar per obrir-ne la vista local, però no mostra el contorn real ni marca la sala com escanejada; el contorn complet continua reservat a l'escàner. La sala escanejada ara omple el terra sota tota la seva silueta i utilitza soroll i detalls de roca deterministes per llavor, sense el mosaic de rombes. Les galeries locals s'han rebaixat per no tapar la boca de sortida. Verificació: 51/51 llavors, inclosa detecció pròxima, selecció del senyal sense escaneig i distinció entre sala detectada i explorada. Captures OpenGL revisades: `reports/deteccio_cova_proximitat.png` i `reports/mode_analisi_sala.png`.
## Continuïtat de sortides a la vista isomètrica

S'ha ajustat la geometria de les galeries locals perquè la seva amplada compensi la projecció isomètrica, el paviment comenci més enllà de la paret i el tram segueixi la tangent del corredor procedural amb una corba suau. Els laterals ara es dibuixen com parets baixes contínues, i les obertures de paret/contorn es calculen amb l'amplada projectada de la mateixa galeria. Això és una millora del renderer de dades existents: no modifica el graf, les màscares ni la navegació. Verificació: Godot 4.6.2 ha carregat scripts i escena en mode editor sense errors; `seed_validation.gd` aprovat amb 51/51 llavors. S'ha regenerat la captura `reports/sortida_isometrica.png`. Limitació: la comprovació visual feta en aquest entorn va mostrar les galeries i parets però no va reproduir de manera fiable la captura interactiva de llindar; cal revisar el joc amb el zoom i una ordre de moviment real abans de donar el model visual per acabat.
## Continuïtat del pla del paviment a les sortides

S'ha corregit el càlcul transversal de les galeries isomètriques: els laterals del terra es calculen perpendiculars a la tangent projectada i es converteixen a coordenades del món amb la inversa de la projecció. Això evita que la boca es dibuixi com una plataforma desplaçada respecte del pla del paviment de la sala. La planta del camí no rep cap desplaçament vertical; l'alçada queda només als paraments laterals. La màscara, el graf i la navegació no canvien. Verificació: càrrega de l'escena Godot 4.6.2 sense errors, bateria `seed_validation.gd` 51/51 i `git diff --check` net. No s'ha fet una nova captura interactiva del llindar; cal revisar visualment el joc en execució abans de considerar el detall acabat.
## Correcció de la unió entre túnel i paviment de sala

La revisió de la captura va trobar la causa concreta de la separació: el tall calculat per obrir el mur a la sortida no s'afegia a la llista de segments; per tant el mur seguia tapat i el paviment del túnel semblava una plataforma a part. S'ha restaurat l'aplicació del tall. El tram de terra ara comença 10 unitats dins la sala i segueix la corba procedural existent, de manera que se superposa al paviment de la cambra abans de sortir. La validació inclou que el primer punt del tram sigui dins del contorn i que el segment inicial passi per la boca. Verificació: Godot 4.6.2 carrega sense errors; bateria de 51 llavors aprovada; `git diff --check` net. Pendent: una revisió manual de captura en execució per confirmar l'aspecte final.
## Galeries coplanàries amb el terra de sala

La captura posterior ha mostrat que els paraments laterals de la galeria es dibuixaven com cares verticals altes, donant la impressió que el camí s'elevava del paviment. S'han eliminat aquestes extrusions: el túnel es representa com una superfície de terra dins la mateixa projecció isomètrica de la sala, amb línies de contorn planes només a la part exposada més enllà del llindar. El tram interior se superposa al paviment i no hi afegeix vores visibles. Verificació: Godot 4.6.2 importa i carrega l'escena sense errors; bateria de llavors `seed_validation.gd` 51/51 aprovada i `git diff --check` net. No s'ha pogut verificar una captura renderitzada nova en aquesta execució; la revisió visual en el joc continua pendent.
## Extensió del terra de sala cap a les coves connectades

S'ha refet la representació de les sortides conegudes: el polígon de terra de la cambra es combina en coordenades del món amb les franges de galeria de totes les boques visibles, i es dibuixa com una única superfície coplanària amb textura ancorada al món. Els contorns de galeria comencen fora del llindar; no es creen peces amb alçada pròpia ni laterals elevats. La generació, el graf i la màscara transitable no canvien. Verificació: càrrega Godot 4.6.2 sense errors i bateria `seed_validation.gd` 51/51 aprovada; s'ha observat la vista en execució Godot 4.7.2. Limitació: l'escàner de la prova manual no va acceptar l'acció perquè el joc de prova no reconeixia la sala seleccionada com la del jugador; cal confirmar en una partida interactiva que la superfície completa es veu com es vol després d'escanejar les sortides.
## Mateixa alçada visual per a totes les sales

El món no assigna una coordenada Z a les cambres: les plantes de sala i galeria comparteixen les mateixes coordenades Vector2 i la mateixa projecció isomètrica. La sensació d'alçada diferent venia de les parets del darrere, que s'extrudien cap amunt de la pantalla mentre les del davant baixaven. Ara les vores posteriors només segueixen el contorn del terra; el gruix de paret es dibuixa amb una profunditat constant cap avall a les vores frontals. Això manté les sales i les galeries al mateix pla visible sense aplanar les direccions del món. Verificació: càrrega de Godot 4.6.2 sense errors, bateria `seed_validation.gd` 51/51 i `git diff --check` net. No s'ha fet una nova prova visual interactiva després d'aquest ajust.

## Galeries integrades al paviment de la sala

Correcció d'abast: l'ajust anterior de l'alçada de les parets de la sala no tractava el que demanava Albert. S'ha restaurat el dibuix anterior de les parets i s'ha canviat només el renderer de galeries: ara dibuixa l'extensió de la galeria com a part del mateix paviment texturat i projectat que la sala, sense traçar vores pròpies que semblaven graons o rampes. La geometria, ruta i amplada continuen venint del corredor procedural, en les mateixes coordenades 2D del món; no s'han aplanat les direccions del mapa ni s'han canviat graf, màscara o navegació. Verificació: importació/càrrega headless amb Godot 4.6.2, bateria `seed_validation.gd` 51/51 i `git diff --check` correctes. Limitació: no s'ha fet captura visual interactiva després del canvi; cal revisar en execució que la galeria es llegeixi com a continuació del terra.

## Galeries amb paviment visible

La revisió va mostrar que la unió booleana del contorn de sala i el corredor podia deixar el paviment de les galeries sense textura. Ara es dibuixa primer el terra complet de la sala explorada i cada galeria es pinta com una franja triangulada separada, coplanària i amb UV del món perquè la textura continuï a través de la boca. Verificació: Godot 4.6.2 importa i executa la captura OpenGL reports/sortida_isometrica.png. La galeria hi apareix pintada. Bateria de llavors: 51/51 aprovada; git diff --check net.

## Boques de galeria proporcionades

La captura de la sala 05 amb sis sortides va revelar franges massa amples i llargues. L'amplada de cada galeria ara es calcula en coordenades del món, igual que la boca i la màscara transitable; el tram local visible és curt, s'estreny gradualment i acaba fonent-se amb la zona fosca. El centre passa exactament per la posició de la sortida i segueix l'inici de la corba procedural. El paviment es dibuixa per triangles consecutius per evitar polígons invàlids a les corbes. Verificació: importació Godot 4.6.2 sense errors, bateria de 51 llavors aprovada, captura OpenGL de la sala 05 amb sis sortides a reports/galeries_sala_05.png i captura actualitzada a reports/sortida_isometrica.png. Limitació: la captura visual no substitueix una prova manual de moviment amb el jugador.

## Sortida caminant per la galeria

En exploració de sala, un clic dret sobre una galeria visible dona una ordre de moviment explícita cap a la sala connectada. La ruta passa per la boca i pel tram local dibuixat; l'explorador es veu avançar-hi. En superar el final del tram local la vista canvia al mapa general, centrada en la seva posició, i l'ordre de moviment continua. Una ruta sense ordre de galeria no travessa la paret. Les boques ara es calculen on la corba real del corredor creua el contorn de la sala, perquè el terra dibuixat i la màscara transitable coincideixin. La versió del generador puja a p0b-3; les llavors de disposició continuen utilitzant p0b-2 per conservar la xarxa ja coneguda. Verificació: Godot 4.6.2 carrega sense errors, 51/51 llavors aprovades i prova de transició per la sortida inicial i les sis sortides de la sala 05; captura OpenGL de la sala actualitzada. Limitació: la transició s'ha comprovat amb simulació de moviment i captura; falta una sessió manual de clics al joc.

## Inspecció automàtica en arribar a una sala

Quan una ordre de moviment porta l'explorador des del mapa o per una galeria fins a una altra sala, en travessar el contorn s'activa l'exploració isomètrica, la càmera centra la sala i aplica el zoom d'inspecció. La ruta dins la sala continua fins al punt d'arribada. Verificació: la prova de moviment simula la sortida de la vista d'inspecció, el pas pel mapa i l'entrada a la sala connectada; comprova que el mode d'inspecció s'activa allà. També passen les sis sortides de la sala 05 i el total de 51 llavors.

## Inspecció progressiva de sales desconegudes

En arribar a una sala nova, s'obre la vista isomètrica però no es dibuixa tota la cambra. Només apareix el paviment a l'abast de visió de l'explorador, amb boira sobre la resta; el radi de revelació és més curt dins sales encara no escanejades i s'actualitza a mesura que es mou. Les cel·les visibles reutilitzen la mateixa textura del paviment escanejat amb UV del món, i els detalls només es pinten dins la zona revelada. La signatura cyan de detecció no es dibuixa a sobre del jugador quan ja ha entrat. El contorn complet i les sortides no es marquen descoberts fins a utilitzar l'escàner. Verificació: la prova de trajecte comprova que la sala continua fora de `explored_caves` i que només se'n revela una part en arribar; bateria de 51 llavors aprovada. Captura: reports/mode_mirar_sala.png.

## Vores automàtiques i terra estable en exploració

La signatura cian de detecció ja no es dibuixa en la vista isomètrica de sala. El contorn s'hi mostra automàticament quan s'ha revelat almenys el 75% de les cel·les transitables; en arribar al 90%, es completa el descobriment: es revelen les cel·les restants, parets i totes les sortides i la sala queda registrada com explorada. Les sales veïnes no es descobreixen senceres. La textura del paviment manté UV ancorades a coordenades del món i els afloraments es generen amb una seqüència fixa independent de la boira: descobrir noves cel·les només els fa visibles, no els recol·loca. Verificació: Godot 4.6.2 ha carregat el projecte i `seed_validation.gd` comprova el completament de sala i totes les sortides amb 51/51 llavors; `git diff --check` net. No s'ha fet revisió visual interactiva.

## Base inicial a la superfície

Cada món nou comença a la base marciana del nivell 0, amb un accés circular visible i clicable cap al nivell 1. El botó «BAIXA AL NIVELL 1» activa el mateix descens; en baixar, l'explorador apareix a la cova d'entrada procedural existent, s'escaneja per presentar-ne les sortides i continua la mateixa partida. El fons, els mòduls de base, els panells solars i el forat són geometria provisional 2D, amb detalls de terreny estables per llavor. Verificació: bateria `seed_validation.gd` 51/51, amb comprovació de l'estat inicial de nivell 0 i clic al forat; captura OpenGL inspeccionada a `reports/base_superficie.png` i `reports/descens_nivell_1.png`. Limitació d'aquesta fita: no implementa gestió completa d'expedicions ni la campanya de 20 nivells.

## Retorn de les coves a la base

Des del nivell 1, el botó «TORNA A LA BASE» es manté a la interfície i només s'activa dins la sala d'entrada, on la vista isomètrica marca la pujada. En tornar, el nivell 0 recupera la base de la partida; en baixar de nou es conserva llavor, xarxa, sales explorades, sortides i cel·les revelades. Verificació: `seed_validation.gd` aprovat 51/51, incloent-hi accés clicable, pujada, conservació d'estat i nou descens; `git diff --check` net. Captura OpenGL inspeccionada a `reports/retorn_base_cova.png`; no s'ha fet una sessió manual de moviment fins a l'entrada.

## Ordres de mapa i galeries més corbes

Una ordre de moviment des del mapa ara conserva l'identificador de la sala clicada. En passar per sales intermèdies, encara que ja estiguin escanejades, l'explorador continua pel recorregut i només canvia al mode d'inspecció en arribar a la destinació indicada. Una ordre sobre una galeria des de la vista d'inspecció també conserva com a destinació la sala connectada. Les galeries procedurals tenen més desviació lateral i més punts de mostreig, mantenint la mateixa corba com a origen de la màscara transitable; la versió del generador passa a `p0b-4` i la versió de disposició de les coves es conserva. Verificació: Godot 4.7.2 headless ha executat `seed_validation.gd` amb 51/51 llavors, incloent-hi el pas per una sala intermèdia escanejada sense obrir-ne la inspecció, i `git diff --check` net. Limitació: no s'ha revisat visualment una execució interactiva de les noves galeries.

## Moviment sobre la línia central de les galeries

La ruta de graella continua trobant un camí transitable, però ara en els trams que coincideixen amb una galeria se substitueixen les cel·les en ziga-zaga per punts projectats sobre la mateixa corba `corridor.points` que es dibuixa al mapa. Cada segment de la ruta ajustada es comprova contra la màscara transitable i les cel·les revelades; si no és segur o visible, aquell tram conserva la ruta original. La prova de navegació ara valida segments continus sobre la màscara i comprova que el jugador comparteix punts amb la línia central generada. Verificació: Godot 4.7.2 headless, 51/51 llavors aprovades, prova de seguiment de la galeria aprovada i `git diff --check` net. Limitació: encara cal comprovar visualment en una partida que la velocitat i l'animació del jugador es llegeixin bé.


## Primera troballa de flora

Una selecció de sales determinada per la llavor conté la falguera de llum, inclosa una sala veïna de l’entrada. A la vista isomètrica apareix quan l’explorador és a prop i ha revelat el terreny. Es pot seleccionar i analitzar amb el botó del panell d’exploració. El catàleg mostra la il·lustració, la descripció i les sales on s’ha analitzat; el mapa marca aquestes troballes. Les dades es mantenen durant la partida actual, també si es torna a la base. Pendent de revisió visual del flux complet.

## Reorganització de la interfície

- Totes les fitxes inferiors reserven una franja de la mateixa alçada per a les icones, amb els valors a sobre. Verificats a Godot l’alineació i el clic dels recanvis.

- Les icones d’acció romanen visibles a les fitxes d’equip i s’atenuen quan l’acció no és disponible. Els botons de recanvi mostren una icona i la quantitat. Verificat a Godot que la mostra de fauna continua bloquejada i els recanvis es poden activar quan correspon.

- Les fitxes inferiors són més altes i integren els controls d’equip. Dipòsit d’oxigen i Llum del casc inclouen els recanvis. Les accions de fotografia i mostra són dins d’Escàner biològic, i les icones de mineria i balisa són a les fitxes corresponents. Verificada la disposició a Godot.

- En seleccionar una troballa, les icones de fotografia i mostra apareixen sobre la fitxa Escàner biològic. La fauna només mostra la càmera i les accions es desbloquegen en completar l’escaneig. Verificat a Godot el posicionament i la selecció de flora i fauna.

- La fitxa de balises és a Equip i permet col·locar o recuperar una balisa a la sala on és l’explorador. Verificat a Godot des de la vista de sala i el mapa, inclòs el bloqueig de les balises que ja s’han fet servir.

- Els avisos de consum i desgast s’activen en arribar al 10% d’oxigen, càrrega del casc, vestit, botes, eina de mineria o escàner. Indiquen l’acció disponible. Les fitxes de reserves d’oxigen i de bateries del casc permeten utilitzar un recanvi amb un clic. Verificat a Godot el llindar i la reposició manual.

- El progrés del nivell es mostra en sis fitxes a la fila superior, amb percentatges i barres horitzontals segmentades. La mateixa fila és visible al mapa i a la sala. Disposició comprovada amb captures de Godot.

- La vista isomètrica té un botó per centrar la càmera en l’explorador. El canvi entre sala i túnel es produeix amb l’escena completament fosca durant 120 ms. Verificats a Godot el centrat i l’enfosquiment total als dos canvis de càmera.

- Quan augmenta un recompte, la fitxa corresponent de la fila inferior s’il·lumina amb un +N breu. Si hi ha dos guanys seguits mentre l’avís és visible, s’hi mostra la suma. Verificat a Godot amb minerals, punts de recerca i mostres.

- La vista isomètrica s’enfosqueix gradualment a les dues boques de la galeria i recupera la claror en entrar a la sala. Verificat a Godot que el feix i l’explorador es veuen durant la transició.

- Si falta llum per entrar en una galeria o explorar terreny desconegut, apareix un avís al punt del clic i es ressalta la fitxa de la llum del casc. El missatge indica si cal encendre-la, canviar la bateria o si no queda cap recanvi.

- Travessar una galeria requereix llum del casc. Des de la sala, la càmera segueix l’explorador en vista isomètrica pel túnel i enfoca l’arribada just dins de la sala, per la boca de la galeria. Verificat amb clic a la galeria, apagada i represa de la llum, i comprovació del punt d’arribada.

- La fitxa de l’eina activa s’il·lumina de baix a dalt segons el progrés de l’extracció o l’escaneig biològic. El ressalt es manté un instant en completar l’acció. Verificat a Godot el progrés intermedi, la finalització i la cancel·lació.

- La fitxa Llum del casc de la fila inferior funciona com a interruptor i es ressalta en ambre quan és encesa. Verificat amb clics sobre la fitxa a Godot.

- Els indicadors duplicats del panell esquerre passen a consultar-se a la fila inferior, visible també a la base. El catàleg d’equip i millores utilitza la mateixa graella del taller i es pot consultar durant l’expedició. Les compres i millores s’activen a la base.

- Cada espècie de flora analitzada o fauna observada, primera fotografia per espècie i mostra recollida donen un punt de recerca al moment. El saldo es mostra a Recursos i només es pot gastar en millores al taller. Verificat a Godot el saldo abans de tornar a la base i el descompte en aplicar una millora al taller.

- Els apartats de la fila inferior i dels panells de la dreta tenen marcs independents i espai entre blocs. Revisat amb captures del mapa i de la sala a Godot.

- Amb la llum del casc apagada o esgotada, el moviment queda restringit al terreny revelat i les sales il·luminades. Verificat a Godot el bloqueig d’una destinació fosca i l’aturada quan la bateria s’esgota en moviment.

- La fila inferior inclou l’oxigen del dipòsit a Equip i mostra barres verticals d’oxigen, integritat del vestit, càrrega del casc i estat de l’eina de mineria. Verificat a Godot amb els quatre valors parcialment consumits.

- Les fitxes de la fila inferior del mapa i la sala es reparteixen en Recursos, Equip i Recerca. Disposició comprovada amb una captura del mapa a Godot.

- Els botons del panell dret s’agrupen per funció. A la sala hi ha Navegació, Astronauta i Recerca i recursos. Al mapa hi ha Navegació, Recerca i Mapa. Verificat a Godot el canvi de vista i l’ús de l’ascensor amb la disposició nova.

- La interfície indica la profunditat com a nivell 0 a superfície i nivells -1, -2 sota terra. Els ascensors tenen una icona pròpia amb fletxa de pujada o baixada a la sala, al mapa i a la llegenda. Verificat a Godot el recorregut entre els tres nivells disponibles.

- Al mapa, clicar el marcador de l’explorador quan és dins d’una sala o clicar el fragment visible d’una sala visitada obre la inspecció, encara que la sala estigui pendent d’escanejar. Verificat a Godot el clic sobre l’explorador en una sala fosca i el bloqueig d’una sala encara no visitada.

- El botó Mapa centra la càmera en l’explorador i el segueix fins que acaba el desplaçament en curs. El zoom manual, el desplaçament de càmera i l’enquadrament del mapa cancel·len aquest seguiment.

- El panell esquerre mostra barres d’oxigen, integritat del vestit i càrrega de la llanterna. El text de la llanterna canvia a taronja amb un 20% de càrrega o menys. Les piles de recanvi tenen una fitxa pròpia a la fila inferior de l’inventari.

- Amb la llum del casc apagada o esgotada, caminar per una sala en penombra no descobreix terreny ni sortides noves. La bateria dura provisionalment 180 segons d’ús i la partida comença amb un recanvi. L’inventari indica la càrrega i els recanvis. Verificat a Godot l’esgotament i el canvi de bateria.

- L’escàner manual requereix llum. A les sales en penombra, la mineria, l’anàlisi de flora, l’observació de fauna i la càmera exigeixen que la troballa estigui dins el feix i a la vista. Amb la sala il·luminada, les eines es poden fer servir des de dins de la sala sense límit de distància. Verificat a Godot el bloqueig a les fosques, l’orientació del feix, l’aturada de l’extracció en apagar la llanterna i l’extracció a distància en una sala il·luminada.

- Els accessos ara es representen com a plataformes d’ascensor metàl·liques amb baranes. El clic utilitza el contorn de la plataforma. Verificat a Godot el descens directe des de la superfície i les transicions subterrànies mitjançant el botó de la sala.

- Les nou fitxes de l’inventari es mostren en una sola fila inferior al mapa i a la sala. Els valors es comparteixen amb la graella i les accions d’equip es troben al panell de la sala. Verificat el renderitzat de la fila a Godot.

- Els accessos indiquen la direcció i el destí amb fletxes i etiquetes. A la superfície, clicar l’ascensor baixa directament al nivell 1. Sota terra, un clic inicia l’aproximació si cal i activa la pujada o baixada corresponent en arribar. Verificat a Godot el descens i les dues pujades fins a la superfície.

- Les balises de les sales d’entrada es dibuixen al centre de l’ascensor. En vista de sala, l’ona creix fins al punt més llunyà del contorn. Al mapa, el senyal de base i de les balises instal·lades fa servir el radi efectiu de cobertura.

- La pujada de cada sala d’entrada es marca des de l’arribada amb una balisa ambre. En escanejar la sala de baixada, l’ascensor mostra quatre llums fixes i una etiqueta de destí, sense balisa automàtica. Verificat a Godot que es pot baixar i tornar a pujar.

- Les balises instal·lades emeten llum blau violaci i dues ones animades que s’expandeixen i s’esvaeixen a la vista isomètrica i al mapa. Verificat el renderitzat de totes dues vistes a Godot.

- La projecció de sala manté l’orientació del mapa general i comprimeix l’eix vertical per conservar la sensació de profunditat. Verificat a Godot que 58 boques de galeria mantenen la posició relativa horitzontal i vertical i que la projecció inversa recupera les coordenades del clic.

- El Catàleg de l’expedició presenta una graella de dues columnes amb una fitxa per espècie registrada. Cada fitxa inclou fotografia o icona, estat, descripció i ubicacions. Verificat a Godot amb el catàleg buit i amb quatre registres de prova.

- La pestanya Taller i compres mostra sis opcions en una graella amb efectes, preus i accions. Disposició comprovada amb una captura OpenGL de Godot a la base.

- La pestanya Inventari mostra una graella de tres columnes amb quantitats, estat de l’equip i recerca pendent. Disposició comprovada amb una captura OpenGL de Godot a la base.

- El panell esquerre agrupa oxigen, vestit, senyal, recursos i profunditat. Inventari i catàleg es poden obrir des de les vistes principals.
- El mapa concentra el progrés i les accions en un panell curt. La llegenda agrupa el significat dels marcadors. A Opcions es poden ocultar els cercles de cobertura i les icones biològiques, i accedir als controls de desenvolupament i de llavor.
- La vista isomètrica manté el percentatge de sala a dalt i mostra les accions disponibles segons les troballes i l’equip. El taller agrupa millores de recerca, fabricació i eines de mineria.
- Verificat amb l’arrencada headless de Godot 4.7.2 i captures OpenGL del mapa, la sala isomètrica, la llegenda i el taller. Queda pendent comprovar la llegibilitat amb una partida avançada i diverses mides de finestra.

## Inventari, taller i equip per a la pressió

- L’escàner biològic mostra el progrés sobre la flora o fauna. En completar-se, habilita la fotografia de totes dues i la recollida de mostres de flora. El model estàndard triga 6 s i perd 8 punts d’estat. El model avançat triga 3 s i en perd 4. La millora costa 3 materials i la reparació al taller en costa 1. La caixa d’eines també el pot reparar al camp. Verificats a Godot el progrés, el desgast i les accions disponibles després de l’escaneig.

- La caixa d’eines costa 2 materials al taller. Cada caixa recupera fins a 30 punts d’estat del vestit, les botes o l’eina de mineria durant la inspecció d’una sala. Verificat a Godot el cost, el menú de selecció i el consum només en reparar.

- Les botes perden un punt percentual d’integritat cada 80 unitats recorregudes. El desgast redueix gradualment la velocitat fins a un 30% i el taller pot reparar les botes per 1 material. Verificat a Godot el desgast per distància i la reparació.

- Mentre s’extreu una veta, les ordres de moviment, el retorn a la base i els ascensors queden bloquejats. Verificat a Godot que es recupera el moviment en completar l’extracció.

- Les eines de mineria perden estat mentre extreuen vetes, amb desgast provisional del 8%, 6% i 4% per jaciment segons l’eina. El taller les pot reparar al 100% per 1 material. Verificat a Godot el desgast, l’avaria a mig treball i la reparació.

- Tornar a la superfície conserva l’oxigen, la integritat del vestit i la bateria. Al taller, la recàrrega completa d’oxigen costa 2 materials, la reparació del vestit en costa 1 i una bateria del casc en costa 1. Són preus provisionals. Verificat a Godot el retorn, el bloqueig sense materials i el resultat de les compres.

- Les botes apareixen a l’inventari i es milloren al taller. Velocitats provisionals de 145, 175 i 210 unitats per segon, aplicades des del mateix moviment del mapa i de la sala. Verificades a Godot la compra de les dues millores i la velocitat de les botes impulsades.

- Cada sala d’entrada subterrània té llum ambiental reforçada i quatre llums fixes al voltant de l’accés. Les altres sales guanyen la mateixa il·luminació amb quatre llums repartides pel terra quan queden al 100%. Verificat amb captures OpenGL als nivells 1 i 2 per a les entrades i amb una altra sala abans i després d’escanejar-la.

- El panell dret del mapa i de la vista isomètrica mostra el percentatge de vetes descobertes respecte als jaciments del nivell, inclosos els ja explotats. Verificat el renderitzat amb Godot 4.7.2.

- Els minerals apareixen com una veta sobre una roca, que continua visible després de l’extracció. La durada provisional és de 6 s amb el pic, 4 s amb el trepant i 2 s amb l’extractor. El percentatge de recollida es dibuixa sobre la veta. Verificat a Godot el percentatge a mitja extracció i el lliurament del material.

- En extreure un jaciment, el guany apareix a la fitxa Materials de la fila inferior. Verificat a Godot que l’extracció amb el pic manual suma un material, actualitza la graella i no torna a sumar en repetir l’acció al mateix jaciment.

- La vista isomètrica aplica llum ambiental baixa. La llanterna projecta un feix amb vores suaus orientat segons l’últim moviment de l’explorador. Verificat el renderitzat OpenGL del feix en dues direccions.

Es poden explotar jaciments als dos nivells. El pic manual obté un material per jaciment, el trepant n’obté dos i l’extractor n’obté tres. Les eines es compren al taller de la base i s’equipen automàticament. Amb els materials també es fabriquen balises, reserves portàtils de cinc minuts d’oxigen i un vestit reforçat. La llanterna augmenta en una cel·la el radi de descoberta mentre està encesa. El vestit es desgasta més de pressa al nivell 2, el reforç redueix el desgast un 60% i a la superfície es repara. El vestit esgotat dobla el consum d’oxigen. L’inventari és accessible durant l’expedició i el taller només a la base.

La pujada del nivell 2 es pot activar clicant l’accés a la vista isomètrica o amb el botó de retorn. El retorn automàtic busca un punt accessible dins de la sala d’arribada. Les proves headless han comprovat compres, extracció sense duplicats, reserva d’oxigen, desgast per profunditat, conservació de l’equip i tornada al nivell 1 des d’una sala veïna. Queda pendent revisar la interfície en una partida.

## Accés al segon nivell

Una sala connectada amb l’entrada del nivell 1 conté la baixada. Un cop escanejada, l’accés es marca al mapa i, des de la vista isomètrica, es pot baixar quan l’explorador és a prop. El nivell 2 es genera amb una llavor derivada de la partida i té senyal a l’entrada. La pujada recupera la sala d’accés del nivell 1. Cada nivell conserva el seu estat mentre dura la partida. L’oxigen, les millores, l’inventari de balises i el registre científic es comparteixen entre nivells. El panell esquerre ressalta el nivell actual al diagrama de profunditat. La prova headless ha comprovat la baixada, la pujada, la restauració del mapa i la continuïtat de l’oxigen. Queda pendent la revisió visual.

## Xarxa de balises

Les ordres directes del mapa cap a sales visitades busquen una destinació accessible per les galeries recorregudes. En vista isomètrica es pot caminar cap a terra encara fosc dins de la sala actual. La boira es revela durant el moviment.

El botó «Torna a la base» calcula una ruta per les galeries recorregudes i puja a la superfície quan l’explorador arriba a la sala d’entrada. Si manca una ruta coneguda, el joc ho indica. Godot ha carregat el canvi en mode headless.

Es pot recuperar una balisa des de la sala on s’ha instal·lat fins que el seu senyal sigui necessari per arribar a una sala nova. Recuperar-la retorna una unitat a l’inventari i recalcula la cobertura. Godot ha carregat el canvi en mode headless.

Una galeria nova només es pot travessar si hi ha cobertura contínua entre les dues boques. El marcador de l’entrada indica si es pot passar. Els cercles discontinus marquen l’abast real en línia recta. Les zones de la base i de les balises se sumen.

La sala d’entrada rep el senyal directament de la base i l’explorador porta dues balises de camp. La cobertura es calcula per distància en línia recta des de la base o de qualsevol balisa. Per entrar en una sala nova, l’abast ha d’arribar fins a aquella sala. Les balises es poden col·locar en arribar físicament a una sala, encara que estigui pendent d’escanejar o no tingui cobertura al centre. Es pot tornar per les galeries recorregudes encara que es perdi el senyal. A la base, un punt de recerca augmenta l’abast de 650 a 900 unitats. Els valors són provisionals. Godot ha carregat el canvi en mode headless.

## Reserva d’oxigen

L’explorador disposa de 30 minuts d’oxigen. El temps sota terra redueix la reserva i el panell comú del mapa i de la vista isomètrica mostra el percentatge. Al 20% apareix l’avís de reserva baixa. Tornar a la base recarrega la reserva. En aquesta versió, esgotar-la activa l’avís de retorn. Queden pendents les conseqüències de l’esgotament i les millores del dipòsit. Godot ha carregat el canvi en mode headless.

## Càmera de camp

Després d’analitzar una planta o d’observar un animal, l’explorador pot fotografiar-lo de prop des de la vista isomètrica. Es desa una captura del joc per espècie i es mostra al catàleg durant la partida. Godot ha carregat la funcionalitat en mode headless. La captura de la imatge queda pendent de comprovació amb renderitzat interactiu.

## Accés a les galeries des de la sala

La navegació per una galeria té en compte l’amplada de la seva màscara de cel·les. Si el punt d’arribada previst no és accessible, l’ordre busca un altre punt revelat i transitable dins de la mateixa sala de destinació. La vista també canvia en arribar a la sala veïna quan la galeria és massa curta per arribar abans al llindar de canvi de càmera.

## Segona espècie de fauna

L’isòpode de pissarra comparteix el flux d’observació de l’escarabat. Té una closca segmentada blavosa, es projecta sobre el terra isomètric i es mou més lentament. La llavor assigna les espècies a les sales amb fauna. El catàleg agrupa les observacions per espècie. Godot ha carregat el canvi en mode headless. Queda pendent la revisió visual.

## Moviment de l’escarabat

L’escarabat fa un recorregut curt d’anada i tornada dins de la sala, amb una pausa a cada extrem. El recorregut es valida contra el contorn i la màscara transitable. La selecció i l’observació fan servir la posició actual. Godot ha carregat el canvi en mode headless. Queda pendent veure el moviment en una partida interactiva.

## Primera troballa de fauna

L’escarabat de cendra apareix en sales determinades per la llavor. Es pot veure de prop a la vista isomètrica, seleccionar i observar per registrar-lo al catàleg. El mapa marca les observacions i el percentatge de fauna ja compta al total del nivell. Aquesta primera versió representa un escarabat quiet. Godot ha carregat el canvi en mode headless i queda pendent la revisió visual.

## Progrés de descoberta del nivell

El panell del mapa mostra el percentatge de sales escanejades, galeries travessades de punta a punta i plantes analitzades. El percentatge total dona el mateix pes a les categories disponibles. La fauna es mostra com a pendent i s’incorporarà al càlcul quan estigui implementada. Godot ha carregat el canvi en mode headless.

## Varietat de flora per llavor

Cada planta pot ser una falguera de llum o un corall de basalt. La llavor determina quines sales tenen flora, la posició i l’espècie. El catàleg agrupa les troballes analitzades per espècie amb descripció i sales. Godot ha carregat el canvi en mode headless. Queda pendent una revisió visual en una partida.

## Rutes cap a sales des del mapa

Una ordre directa cap a una altra sala només pot utilitzar les zones descobertes de les sales visitades i els trams de galeria ja recorreguts. Una galeria nova es pot explorar donant una ordre a la seva boca.

## Punts de recerca i millora d’abast

Cada mostra lliurada val un punt de recerca. A la base es pot gastar un punt una sola vegada per passar de tres a quatre cel·les de radi de descoberta quan l’explorador es mou per una sala sense escanejar. El saldo es calcula a partir de les mostres lliurades i la compra, i el catàleg el mostra. La millora es conserva durant la partida actual. Godot ha carregat la interfície en mode headless. Queda pendent comprovar la compra i la descoberta ampliada en una partida interactiva.

## Recollida i lliurament de mostres

Després d’analitzar una planta, es pot recollir una mostra per sala. El retorn a la base lliura automàticament les mostres transportades i el catàleg mostra els dos recomptes. La prova headless del flux ha comprovat la recollida, que no es duplica, el lliurament i el recompte del catàleg. Queda pendent la revisió visual en una partida.

## Recorregut dins de les sales

Al mapa, la galeria es pinta a mesura que l’explorador hi passa. El registre cobreix també les cel·les transitables de la vora per evitar talls al dibuix. Les ordres des d’una sortida isomètrica suavitzen els esglaons curts del recorregut alternatiu quan el segment directe és transitable i revelat. Godot ha carregat el canvi en mode headless. Queda pendent revisar la continuïtat del traçat en una partida.

El clic al mapa i el botó d’inspecció obren la vista isomètrica només per a sales registrades com a explorades. L’arribada a peu permet explorar una sala nova. Quan s’arriba al llindar del 90% de descoberta, el joc revela la resta i la registra com a escanejada automàticament.

Durant un trajecte, si l’explorador entra en una sala intermèdia que encara no està registrada com a explorada, s’atura i obre la vista isomètrica. Per reprendre el trajecte cal una nova ordre de moviment. Les sales intermèdies completades es poden travessar.

El mapa general i la vista isomètrica comparteixen el mateix ajust de navegació. Dins de la sala s’ometen els esglaons de la graella quan el segment directe passa per terra transitable i revelat. A les galeries es continua seguint la corba central. La bateria de Godot 4.7.2 en mode headless ha superat 51 de 51 llavors. Queda pendent la comprovació visual amb una partida interactiva.
El menú Partida inclou «Reinicia la run» amb confirmació. Inicia una expedició a la superfície amb equip inicial i una llavor nova. Una prova automatitzada amb Godot i OpenGL ha comprovat que cancel·lar conserva l’expedició i que confirmar reinicia la llavor i els materials.

## Clic sobre les roques amb veta — 20/11/2026

El jaciment accepta el clic dins la silueta exterior de la roca, incloses les esquerdes entre lloses. La silueta es calcula una vegada per mineral i queda en memòria; els marges transparents de l’atles continuen exclosos. El jaciment té prioritat sobre l’ascensor quan se superposen les àrees de clic. Si falta il·luminació per extreure, es mostra un avís explícit. Es conserven els requisits de capçal, estat d’extracció i descoberta; les roques decoratives no es converteixen en jaciments.

Verificació: `scripts/mineral_click_check.gd`, Godot 4.7.2 headless, 27 punts interiors entre els tres minerals i tres zooms, rebuig del marge transparent i clic simulat sobre una veta superposada a l’ascensor. Prova superada. No s’ha fet una inspecció visual interactiva de la partida de la captura; pendent confirmar-hi el cas concret.

## Panells amb acabat pixel art — 20/11/2026

Primera passada integrada del marc visual del HUD: panells laterals, fila d’equip, targetes d’inventari/taller i botons compartits amb vores rectes, bisell metàl·lic, reblons de píxel i accents cian/taronja. Indicadors sense extrems arrodonits. Càmera i tub de mostra amb glifs dibuixats en graella de píxels. Es conserva la tipografia llegible i la distribució adaptable; les altres icones d’equip encara mantenen el dibuix anterior i les finestres natives no tenen una pell completa pròpia.

Verificat: execució Godot 4.7.2 amb OpenGL i captures reals a 1440×900, 1920×1080 i 1024×768 (`scripts/ui_preview.gd`), sense errors. Inspecció de les captures del conjunt i de la fila d’equip. La prova comprova també que dibuixar no canvia el món i que el clic de l’ascensor i el retorn conserven la geometria. No és una partida manual; queda pendent completar les altres icones i estats de totes les finestres segons aquesta mateixa direcció.

### Revisió del HUD a partir de la referència de menús

Es conserva l’organització actual dels menús. La pell compartida passa a fons negre blavós, marcs amb cantonades realment retallades en esglaons, línies cian i accents taronja i ornaments petits inspirats en la referència aportada. Botons d’acció foscos amb text clar i ressalt taronja en passar-hi el ratolí o prémer. El fons dels botons es dibuixa en un Control darrere del text i ignora el ratolí. No s’han afegit les pestanyes ni la distribució de la imatge de referència.

Verificat amb `scripts/ui_preview.gd`: renderitzat OpenGL a tres resolucions sense errors, inspecció de captura a 1440×900 i comprovació automatitzada de conservació del món i accés de l’ascensor. No és una prova manual completa de tots els menús. Les finestres natives i algunes icones continuen pendents d’una passada específica.

### Retorn al format anterior dels panells — 20/11/2026

Per petició d’Albert es retiren les dues passades de format pixel art del HUD. Es recuperen els fons, vores arrodonides, botons, indicadors i icones de càmera/mostra anteriors. Es conserven la distribució i totes les altres millores del joc, inclosa la correcció del clic als jaciments. Les dues entrades anteriors sobre la pell pixel art queden com a historial d’una proposta descartada.

Verificat amb Godot/OpenGL i `scripts/ui_preview.gd` a tres resolucions, sense errors; inspeccionada la captura de la fila d’equip restaurada. No s’ha fet una partida manual.

### Il·lustracions de les targetes de recursos — 20/11/2026

Només les quatre targetes de RECURSOS incorporen il·lustració: ferro, quars i magnetita reutilitzen les roques amb veta de l’atles del joc, amb filtratge nearest; punts de recerca utilitza un exemplar de flora pixel art com a símbol de recerca. Es manté el marc anterior, els títols, els comptadors i la resta del HUD. Les il·lustracions són estàtiques i decoratives, no consulten ni revelen espècies de la partida. S’aprofita l’espai del peu buit sense augmentar l’alçada de la barra.

Verificat amb renderitzat Godot/OpenGL a 1440×900, 1920×1080 i 1024×768 sense errors i inspecció de la captura de la barra. La prova conserva dades del món i funcionament de l’accés. No és una partida manual.

### Recursos ampliats i microscopi de recerca — 20/11/2026

Les roques de les tres targetes de minerals ocupen ara l’amplada disponible i fins a 52 píxels lògics d’alçada. L’enquadrament ignora els píxels d’alfa gairebé invisible dels marges de l’atles; es calcula una sola vegada per mineral. Les il·lustracions disposen de 56 píxels lògics sense ampliar l’alçada de la barra. Els punts de recerca substitueixen la planta per un microscopi isomètric pixel art transparent, amb metall fosc i accents cian/taronja. Recurs: `assets/sprites/microscopi_recerca.png`; prompt i eina integrada documentats a `docs/PROMPT_ICONA_LABORATORI.md`.

Verificat: importació headless sense errors i renderitzat OpenGL a tres resolucions amb `scripts/ui_preview.gd`, sense errors; inspecció de la captura de la barra d’equip final. No s’ha fet una partida manual. No es modifica cap saldo, geometria ni mecànica.

### Marcs d’inventari segons la referència de botons — 20/11/2026

A petició d’Albert, les targetes de la barra inferior i les targetes compartides d’inventari/taller tenen ara marc metàl·lic amb cantonades retallades en passos de dos píxels, diversos nivells de bisell clar/fosc i fons gairebé negre. Els tres grups de la barra tenen un marc exterior amb accent coure/taronja. Els estats d’acció en curs i del llum del casc utilitzen el ressalt taronja. Es mantenen ordre, textos, comptadors, indicadors, il·lustracions i mida de les targetes; no s’han copiat les dreceres ni la distribució de la referència. Els marcs són dibuix 2D sense antialiàsing i no capturen el ratolí.

Verificat amb `scripts/ui_preview.gd`: renderitzat OpenGL a tres resolucions, sense errors, i inspecció de la captura de la barra inferior. Es conserva la comprovació del món i l’accés de l’ascensor. Pendent prova manual dels estats actius en partida.

### Flora i fauna lligades al zoom del món — 20/11/2026

L’escala dels organismes isomètrics és ara lineal amb `zoom_level`, conservant la mida acordada al zoom 3,5 i eliminant el límit superior heretat de l’escala dels marcadors. Plantes i animals s’amplien i s’allunyen proporcionalment al terreny. Les àrees de clic i l’enquadrament de les fotos ja comparteixen aquesta funció i segueixen la nova mida. Els elements del HUD conserven l’escala pròpia.

Verificat amb `scripts/organism_zoom_check.gd`, Godot/OpenGL: sis zooms de 0,28 a 8, escala i rectangles de clic proporcionals, dades i posicions del món invariants; captures a 1,75, 3,5 i 7, inspeccionada la de 7. No s’ha fet una partida manual.

### Microscopi llegible a mida de HUD — 20/11/2026

Substituïda la il·lustració detallada del microscopi per una versió pixel art simplificada, de silueta clara: braç platejat, ocular curt, un objectiu, platina cian i peu ample. Recurs actiu `assets/sprites/microscopi_recerca_llegible.png`; es conserva l’original. Mateix enquadrament, filtratge nearest i dimensions de targeta. Prompt de l’edició amb image_gen integrat registrat a `docs/PROMPT_ICONA_LABORATORI.md`.

Verificat: importació headless sense errors; renderitzat OpenGL del HUD a 1440×900, 1920×1080 i 1024×768 amb `scripts/ui_preview.gd`, sense errors. Inspeccionats retalls a mida real del grup de recursos a 1920 i 1024 (`reports/recursos_hud_*.png`). La lectura del símbol millora sense ampliar el panell. No s’ha fet una partida manual.

### Registre de sala i correcció de l’escalat del microscopi — 20/11/2026

L’estat de la sala inferior dret adopta la composició de registre de la referència: fons gairebé negre, marc retallat, títol REGISTRE D’EXPEDICIÓ, separador cian i files amb marca verda per a les tasques fetes o indicador buit per a les altres entrades. Es mantenen sala, percentatge, progrés i tota la informació anterior. Les files només es reconstrueixen quan en canvia el contingut.

Es recupera `microscopi_recerca.png`, el disseny original que Albert vol conservar. La versió simplificada deixa d’utilitzar-se. La integració redueix l’original una sola vegada a 52 píxels lògics d’alçada amb Lanczos i conserva aquesta textura en memòria: evita seleccionar directament píxels dispersos de l’original gran en cada dibuix. El HUD conserva mida i posició.

Verificat: Godot/OpenGL sense errors, captures del HUD a tres resolucions i captura de sala amb `organism_zoom_check.gd`; inspeccionats `reports/registre_sala.png` i `reports/recursos_hud_1920x1080.png`. No és una partida manual ni una inspecció de totes les combinacions de tasques.

### Unió de parets a les galeries completes — 20/11/2026

Corregit un cas de retall ambigu: la ruta completa acabava exactament al contorn de la sala i el polígon d’obertura podia conservar un tram de paret al mig del pas. El retall s’estén ara 10 unitats dins de les dues sales, sense modificar la ruta, el terra ni la navegació. Una galeria dibuixada completa obre també la boca de destinació encara que el marcador de sortida d’aquella sala no estigui registrat. L’estat de descoberta no es modifica.

Verificat amb `wall_openings_check.gd`: obertura exacta, cantonada, paret tancada i nou cas de galeria que acaba al límit de la sala. Proves superades. `wall_openings_preview.gd` renderitza una sala amb sis connexions en estat parcial i complet, sense errors i amb el món invariant; inspeccionada la captura completa. No s’ha reproduït la llavor ni la posició exactes de la captura d’Albert ni s’ha fet una partida manual.

### Segona revisió del clic als jaciments — 20/11/2026

La detecció del clic deixa de limitar-se a `selected_cave`: recorre les mateixes sales elegibles per al dibuix, en ordre invers de pintat, i comprova la silueta del jaciment visible. Una veta d’una altra sala respon amb un avís d’entrar-hi abans d’extreure, sense moviment ni descoberta. Si l’explorador ja és a la sala correcta però n’hi havia una altra seleccionada, selecciona la seva sala mantenint l’ancoratge visual de la càmera i inicia l’acció habitual. El clic sobre la veta es comprova abans del senyal de despreniment; si s’està retirant pedra, informa que cal acabar l’acció. Extracció i escaneig en curs deixen de rebutjar el clic silenciosament. Es conserven els requisits de llum, eina i capçal i la silueta completa del jaciment.

Verificat amb `scripts/mineral_click_check.gd`, Godot 4.7.2 headless: 27 punts de tres minerals a tres zooms, prioritat sobre l’ascensor, sala seleccionada diferent, veta veïna amb resposta sense moviment i extracció real de ferro iniciada; avisos d’extracció/escaneig en curs i quars sense capçal comprovats. Sense errors. No s’ha reproduït el jaciment concret de la partida d’Albert ni s’ha fet una prova visual interactiva.

### Panell esquerre amb format de registre — 20/11/2026

El panell principal esquerre comparteix el dibuix del registre inferior dret: fons negre blavós, contorn retallat gris cian, títol clar i separador cian. La funció del marc és compartida per mantenir coherència. Es conserva la informació, el selector de profunditat amb desplaçament, els botons i la distribució. El títol s’ajusta a l’espai anterior al botó Partida.

Verificat amb `scripts/ui_preview.gd`: renderitzat Godot/OpenGL a tres resolucions sense errors i inspecció del conjunt a 1024×768. Prova automatitzada de món invariant i ascensor superada. No s’ha fet una partida manual.

### Text net als dos panells laterals — 20/11/2026

El HUD deixa d’heretar el filtratge nearest del món: `ui_root` utilitza filtratge lineal i una còpia de la font integrada amb renderitzat MSDF, que manté els contorns del text quan els panells s’escalen. S’aplica al panell esquerre, als de la dreta, al registre i a la resta de Controls del HUD. Les il·lustracions de recursos mantenen el seu filtratge nearest explícit i el món pixel art no canvia. Es conserven contingut i distribució.

Verificat amb Godot/OpenGL: captures a tres resolucions (`ui_preview.gd`) i registre en sala (`organism_zoom_check.gd`), sense errors. Inspeccionat el conjunt a 1440×900. No s’ha fet una partida manual a la resolució exacta de la captura d’Albert.

### Format compartit per a llegenda, inventari i finestres — 20/11/2026

S’estén el marc del registre als panells compartits de la interfície, inclosa la llegenda, amb el recurs de nou pedaços `assets/ui/marc_registre.svg`: fons negre blavós, cantonades retallades i accents cian. El nou `scripts/interface_theme.gd` aplica la mateixa família visual i la font MSDF a les 13 finestres i menús emergents creats pel joc: inventari/taller, catàleg, partida/perfils, historial, opcions, fites, descobertes i confirmacions, entre d’altres. Pestanyes, camps i botons natius tenen paleta coherent. Les funcions i dades es conserven.

Corregida també la mida inicial de l’inventari: es recalcula després que les etiquetes amb salt de línia disposin de l’amplada definitiva; així no creix fora de pantalla durant la primera obertura.

Verificat amb Godot/OpenGL: `ui_preview.gd` a tres resolucions sense errors; `interface_theme_preview.gd` comprova tema i font de 13 finestres, captura inventari, taller, catàleg, opcions i confirmació i verifica que el món no canvia. Inspeccionats inventari, taller i confirmació. La prova és automatitzada, no una partida manual ni una inspecció exhaustiva de totes les finestres.

### Profunditat dels objectes i petjada física de les roques — 20/11/2026

La vista isomètrica deixa de pintar sempre el jugador al final. Parets de sala, roques, obstacles, jaciments, flora, fauna, fanals i mòduls s’ordenen pel punt de contacte amb el terra (coordenada Y del món). Això permet que una roca o un fanal situats davant ocultin les parts corresponents del jugador o d’un organisme. El terra continua en una capa separada; els fanals de sala es dibuixen individualment dins l’ordre de profunditat i conserven els halos agrupats. Els trams de paret mantenen geometria en memòria, amb límit de 4096 grups.

Les roques decoratives tenien una amplada visual superior a l’única cel·la que bloquejaven. Una migració idempotent, sense canviar-ne la posició, amplia la petjada a tres cel·les horitzontals quan hi ha un anell transitable que garanteix un desviament, evitant l’explorador i el camí actiu. Si l’ampliació no és segura, el dibuix s’ajusta a la petjada existent. Les cel·les bloquejades es guarden amb la roca i les dues vistes continuen compartint la màscara. No es canvien espècies, recompenses ni identitats. No s’ha afegit col·lisió a flora/fauna.

Verificat amb Godot/OpenGL: `depth_sort_preview.gd` comprova ordre davant/darrere, migració estable, 53 roques ampliades amb desviaments assolibles i captures amb el jugador darrere/davant d’una roca. Inspeccionada la captura amb el jugador ocult per la roca. `floor_preview.gd` verifica 59 obstacles, persistència i desviaments, 3066 punts clicables dels minerals i renderitzat dels altres set perfils de bioma. Aquesta bateria ha detectat un marge de píxel fora de l’embolcall de clic dels jaciments: s’han inclòs les quatre cantonades dels píxels extrems i la prova passa. `organism_zoom_check.gd` passa sense canviar el món amb el zoom. Benchmark: dibuix CPU mitjà 5,45 ms en vista local amb tot conegut i 13,58 ms amb tot enquadrat, 12 fotogrames de prova, no equival a FPS totals. No s’ha reproduït la partida exacta de les captures ni s’ha fet una prova manual. L’ordenació de parets llargues es fa per tram; no hi ha intersecció geomètrica per píxel entre sprites i parets.

### Despreniments pixel art, fauna i jaciments separats — 20/11/2026

Els despreniments de galeria reutilitzen els sprites de roca del bioma, amb tres peces variades i pols en petits píxels. Es conserven el bloqueig, el temps i el clic de retirada anteriors. Al mapa segueixen com a marcador petit.

La fauna substitueix la interpolació recta de la patrulla per un recorregut AStarGrid2D dins la sala, sobre la màscara compartida i amb marge de set unitats per al cos. Evita obstacles i jaciments. La ruta es calcula una vegada i queda en memòria fora de les dades desades; conserva espècie, identitat, velocitat i pauses. Si no hi ha connexió segura, es queda al punt segur inicial. No es modifica la màscara de navegació ni l’estat de descoberta per fer la patrulla.

Els jaciments amb espai insuficient respecte a roques, parets o organismes busquen una ubicació propera lliure mitjançant un màxim de 128 candidats dins la mateixa sala. La correcció es desa a `material_sites`, conserva mineral, identitat de sala i estat d’extracció i no s’executa durant una extracció activa. Si la sala no és completa, no trasllada una veta ja revelada a terreny desconegut. Si no troba lloc, conserva la posició anterior.

La pulsació del botó de reserva d’oxigen només s’activa al 10% o menys, en lloc de destacar qualsevol reserva utilitzable. L’ús manual continua disponible amb càrrega més alta.

Verificat amb `fauna_collision_check.gd`, Godot/OpenGL: 800 posicions temporals de fauna sense col·lisió, reparació d’un solapament de jaciment forçat i estabilitat de la correcció, absència de pulsació al 91% i presència al 10%, captura real del despreniment pixel art inspeccionada. `mineral_click_check.gd` també passa. Sense errors. No s’ha reproduït la partida exacta de les captures ni s’ha fet una prova manual.

### Cavernes cristal·lines amb el mateix sistema d’acabat — 20/11/2026

El bioma dels estrats 4–6 utilitza ara una textura de paviment pixel art pròpia, violeta i mineral, a les sales i galeries. Comparteix el període de 32 unitats del paviment oxidat, les coordenades UV mundials i la projecció, sense estirar-la per sala. La base d’entrada del −4 substitueix el polígon provisional per una variant pixel art del mòdul aprovat, amb carcassa fosca, accents ametista, finestra cian i el mateix ancoratge a terra. Parets, fanals, explorador, organismes, navegació i descoberta continuen utilitzant els sistemes compartits. Es corregeix també el subtítol del panell esquerre que estava fixat a «Coves oxidades».

L’escala no té integritat ni desgast reparable: el botó existent es reanomena «Reposa usos» i l’avís diu «Usos de l’escala reposats». Es manté el consum d’usos en habilitar accessos i la reposició a taller; no s’ha fet l’escala il·limitada ni s’han canviat costos.

Verificat amb Godot 4.7.2: importació headless sense errors i `crystalline_preview.gd` amb generació real dels estrats 4, 5 i 6, captures OpenGL i comprovació que dibuixar no canvia geometria, llocs ni descoberta. Verificats material, període UV, petjada de la base, nom del bioma i text de l’escala. Inspeccionades les captures del −4 i d’enquadrament. No s’ha fet una partida manual ni s’ha revisat tota la campanya. Els biomes posteriors encara tenen paviment procedural provisional i les seves bases pendents d’aquesta passada artística. Prompts i recursos a `docs/PROMPTS_CAVERNES_CRISTALLINES.md`.

### Acabat pixel art a tots els biomes i zones finals — 20/11/2026

Completada la passada de paviment i mòdul de base als perfils 7, 10, 13, 16 i 19: glaç i roca blava, basalt amb molsa, fractures fosques amb brases, roca abissal violeta i mineral bronze del Llindar. El Nucli té paviment propi de roca teal amb vetes turquesa; conserva la seva estructura final sense crear-hi cap taller o base addicional. Les bases mantenen porta, finestra, antena, perspectiva i mida visual coherent amb el mòdul oxidat/cristal·lí.

S’integren dos atles nous de 3×2 cel·les: `assets/textures/terres_biomes_atlas.png` i `assets/sprites/bases_biomes_atlas.png`. Cada material de terra s’extreu una sola vegada a una textura independent i es comparteix entre totes les sales i galeries del perfil. Tots els paviments mantenen període UV de 32 unitats, amb filtratge nearest i coordenades mundials. Els mòduls utilitzen regions d’atles amb mida i punt de contacte ajustats; no s’altera la petjada lògica ni la navegació. Parets, llums, organismes, col·lisions, eines i descoberta continuen utilitzant el codi compartit.

La prova de campanya ha detectat i corregit un error preexistent de cobertura: les projeccions de dues boques sobre una ruta sinuosa podien quedar en ordre invers i produir un `slice` invàlid. Ara s’ordenen les projeccions abans de comprovar els trams, incloent-hi el cas d’un mateix segment.

Verificat amb `scripts/all_biomes_preview.gd`, Godot/OpenGL: generació real dels 20 estrats, vuit materials de bioma compartits, període UV, mòdul i petjada de cada entrada amb base, absència de taller nou al Nucli i dades del món invariants durant el renderitzat. Captures d’entrada i enquadrament dels vuit perfils; resum renderitzat `reports/biomes_pixel_art_resum.png` inspeccionat. Segona execució completa sense errors. No s’ha fet una partida manual a cadascun dels 20 estrats ni una inspecció de totes les sales possibles. Prompts i recursos documentats a `docs/PROMPTS_BIOMES_RESTANTS.md`. La nota anterior sobre paviments i bases pendents dels biomes posteriors queda superada per aquesta fita.

### Escaneig en panell, despreniments i retorn a la base del bioma — 20/11/2026

Retirat el cercle violeta darrere de la icona de fauna del resum de sala. També desapareix el cercle central dels despreniments. La pila passa de tres a nou roques pixel art i durant els primers cinc segons hi ha quatre fragments petits en caiguda; es conserven els avisos de perill a les boques i les mecàniques de retirada.

L’escaneig actiu de flora/fauna es mostra amb un panell fosc retallat, títol ESCANEJANT..., barra cian i percentatge, a mida de lectura fixa respecte al zoom. La mineria reutilitza el mateix format amb EXTRAENT... i accent ambre. Els organismes ja analitzats deixen de tenir el 100% flotant permanent. La captura de descoberta continua ocultant els indicadors.

Nou botó «Base del bioma» a la barra de navegació subterrània. Utilitza el flux existent de ruta coneguda i confirmació per tornar al taller inicial del bioma actual; al Nucli la base de retorn és la del Llindar, sense crear cap taller al nivell final. No teletransporta ni revela rutes, i es desactiva durant accions incompatibles. Es manté l’opció de pujar un estrat.

Verificat amb Godot/OpenGL: `scan_base_ui_preview.gd` comprova destinació als 20 estrats, confirmació de ruta a la base cristal·lina sense moure l’explorador i captura de la barra d’escaneig inspeccionada. `fauna_collision_check.gd` passa amb 800 posicions, verificacions de jaciments/oxigen i captura del despreniment nou. Sense errors. No s’ha fet una partida manual ni s’ha recorregut automàticament una ruta entre tots els biomes.

### Fanals, identitat de roca, patrulles i clic de base — 20/11/2026

Els quatre fanals continuen separats als extrems de la sala però ara busquen un punt interior amb almenys deu unitats de marge respecte al contorn. Les parets es divideixen en trams curts per ordenar-ne correctament l’oclusió a l’escala local: un tram diagonal llarg ja no tapa el cap d’un fanal situat dins la sala. Els trams consecutius sense objectes intercalats es dibuixen agrupats i l’enquadrament llunyà utilitza menys subdivisions.

Fora del bioma oxidat, la majoria de variants de roca reutilitzen el recurs específic del bioma (cristalls, gel, molsa, geotermia, etc.) i les variants neutres tenen tint més marcat. Les parets de galeria passen pel mateix ordre de profunditat i il·luminació que les de sala; la clau de memòria cau de les parets incorpora el perfil del bioma.

La patrulla de fauna explora les connexions realment transitables, comprovant el marge del cos a tot el segment, i tria un destí alternatiu assolible si el previst queda bloquejat. Ja no es descarta tota la ruta per un segment invàlid. Si el component transitable només conté un punt, continua aturada per seguretat.

Clicar el cos del mòdul de base obre la pestanya «Equip i millores» quan l’explorador és a la sala del taller. Des d’una altra sala mostra un avís de tornar-hi; no teletransporta ni obre un taller desconegut.

Verificat: `biome_detail_check.gd`, Godot/OpenGL, set animals del nivell cristal·lí mostrant desplaçament i sense travessar obstacles durant 160 mostres per animal; quatre ancoratges de fanal interiors; clic de base que obre la pestanya 1 sense moure l’explorador. Captura del fanal posterior inspeccionada, amb el cap visible davant la paret. `all_biomes_preview.gd` torna a passar els 20 estrats sense errors; `wall_openings_check.gd` i `fauna_collision_check.gd` també passen. Benchmark final: dibuix CPU aproximat de 4,54 ms en vista local amb tot conegut i 22,66 ms amb tot enquadrat, 12 fotogrames; no són FPS totals. No s’ha fet una partida manual ni s’ha reproduït la llavor exacta de les captures d’Albert.

### Basses, feix del casc, llum comuna i boira de descoberta — 20/11/2026

Afegides depressions poc profundes amb basses i esquerdes en pixel art per als vuit perfils. La col·locació és determinista per llavor i sala, dins el contorn i separada de roques i elements principals, amb intents acotats i cache de representació. Són detalls visuals transitables: no afegeixen llacs profunds, dany ni obstacles nous. Comparteixen la projecció del terra i no alteren dades ni rutes. Recurs i prompts a `docs/PROMPTS_BASSES_BIOMES.md`.

Nova capa 2D d’il·luminació compartida, posterior als objectes i anterior al HUD (`scripts/cave_lighting.gd`, `shaders/cave_lighting.gdshader`). El casc emet un feix cian que segueix la direcció, amb origen a l’alçada del casc i atenuació de distància. Fanals, galeries completes i basses aporten llum local, amb un màxim de 32 fonts visibles i fluctuació subtil. El terra ja no es construeix per cel·les revelades: es dibuixa el material continu i una boira en pantalla consulta una textura de la descoberta existent, amb transició suavitzada i moviment lent. Les sales escanejades inclouen l’extrusió coneguda de les parets a la màscara visual. El personatge conegut no queda retallat pel límit de boira del seu casc.

Corregida la llegenda: els renderitzadors modulars de flora i fauna reiniciaven una transformació comuna i desplaçaven les icones següents. Ara cada fila utilitza coordenades absolutes i restableix la transformació. La flora, fauna, mineral i rastres tornen a correspondre als seus textos.

Verificat: importació headless i `environment_preview.gd` amb renderitzat OpenGL, captures amb feix encès/apagat i boira parcial; dues basses estables a la sala de prova; geometria, posicions, jaciments i descoberta invariants durant el dibuix. Inspeccionades les captures de llum i boira i la llegenda. `all_biomes_preview.gd` ha recorregut de nou els 20 estrats amb els efectes actius sense errors. No s’ha fet una partida manual ni una mesura de FPS/GPU de la nova capa. L’efecte no projecta ombres físiques de cada roca; és il·luminació 2D amb boira de descoberta, i es mantenen les comprovacions lògiques de visibilitat i ús de les eines.

### Avisos de requisits, organismes fantasma, sons i llegibilitat de la boira — 20/11/2026

Els clics rebutjats sobre jaciments mostren un avís central temporal i llegible. El quars indica eina de mineria Nv. 1 + Capçal de precisió; la magnetita, Nv. 1 + Capçal reforçat, amb la indicació de comprar/activar a Equip i millores. Aquests són els requisits reals vigents: pujar de nivell per si sol no substitueix el modificador, i no s’han afegit bloquejos de nivell inventats. Les denegacions d’escaneig indiquen aturar-se, acabar l’acció, reparar l’escàner amb el seu nivell actual o il·luminar/entrar a la sala segons el cas. El missatge llarg queda a l’avís i a la informació emergent, amb resum curt al panell esquerre per evitar solapaments.

Les espècies bloquejades pel filtre fèrric mostren una silueta genèrica tènue només a una posició revelada o dins una sala escanejada. Clicar-la explica Escàner Nv. 1 + Filtre espectral fèrric. No revela el nom, no registra l’espècie ni inicia l’escaneig; en activar el filtre, es recuperen dibuix i interacció habituals.

Nou servei `scripts/game_audio.gd`: nou timbres sintètics propis en PCM per clics, denegació, escaneig, eines/mineria/neteja, finalització, alarma, foto, serveis i llum. Volum moderat, sis veus màximes i límit de freqüència; les alarmes de vida, oxigen i bateria no es repeteixen més sovint que cada sis segons. Opcions inclou «Sons del joc» i silenciar atura les veus actives. L’opció de so és de sessió; encara no es desa al perfil. No s’hi afegeix música.

Després de la captura d’Albert, es corregeix la nova capa de boira: utilitzava coordenades físiques de pantalla per a una màscara definida en coordenades lògiques, cosa que podia desplaçar-la amb finestres escalades/HiDPI. El shader passa ara les coordenades del mateix canvas a la fragmentació. La llum ambiental puja de 0,46 a 0,72 per mantenir el terreny conegut llegible. Es conserva l’ocultació del terreny desconegut i no es modifica la màscara de descoberta.

Verificat amb Godot/OpenGL: `feedback_audio_preview.gd` en finestra 1920×1080 amb canvas 1440×900, avisos de quars i filtre, registre biològic invariant, escaneig habilitat després d’activar el filtre, nou fluxos PCM vàlids i silenci de totes les veus; captura inspeccionada amb la sala visible. `environment_preview.gd` torna a passar llum/boira sense canviar el món ni la descoberta. `mineral_click_check.gd` passa els clics i les denegacions amb els avisos nous. No s’ha fet una partida manual de la llavor exacta d’Albert ni una escolta manual per ajustar la mescla sonora.

### Icones genèriques a la llegenda — 20/11/2026

La flora i fauna de la llegenda deixen de mostrar exemplars d’espècies. S’utilitzen símbols genèrics de fulles verdes i petjada ambre, dibuixats en graella de píxels a `assets/ui/icona_flora_generica.svg` i `assets/ui/icona_fauna_generica.svg`. Textos i alineació es mantenen. Importació i renderitzat automatitzat de la interfície en Godot sense errors; no s’ha fet una partida manual.

### Edificis interactius a la base exterior — 20/11/2026

Clicar l’hàbitat obre Inventari; Control obre el catàleg biològic; el mòdul Taller i els panells d’Energia obren Equip i millores. L’ascensor conserva prioritat i l’acció de baixar. La detecció comparteix les mateixes regions, escala i ancoratge que el dibuix i descarta píxels transparents, respectant l’ordre dels edificis superposats. Afegida l’etiqueta Taller al mòdul de serveis. No mou el personatge ni modifica el món.

Verificat amb `surface_click_check.gd`, Godot/OpenGL: dotze clics simulats en quatre mòduls a tres resolucions, finestra/pestanya correctes, rebuig del fons i món invariant. Corregida una connexió duplicada de redimensionat en obrir l’inventari diverses vegades dins el mateix fotograma. Segona execució sense errors. No s’ha fet una partida manual.

### Bases sòlides i retirada completa de la boira en sales escanejades — 20/11/2026

Els mòduls de base subterranis bloquegen ara les cel·les de la seva petjada, amb un petit marge. La petjada desada és la mateixa que determina la mida i ancoratge del dibuix. El mapa, la navegació isomètrica i la fauna comparteixen el bloqueig. Abans d’activar-lo es comprova per cerca acotada a la graella que l’accés i totes les sortides de la sala continuen connectats; si cal, s’ajusta la mida del mòdul. La migració és idempotent i queda al món desat. Si una partida antiga té l’explorador dins del mòdul, s’espera que en surti per activar la col·lisió: no es teletransporta ni es mou per un canvi de zoom. A la superfície no s’ha afegit moviment nou del personatge.

La boira visual de les sales escanejades incorpora ara un marge exterior de vint unitats a més de l’extrusió de les parets. Així el filtratge de la màscara no deixa una vora negra sobre el terra o el mur que ja es coneixen. No es canvia la descoberta real ni es treu la boira de les altres sales.

Verificat amb `base_collision_fog_check.gd`, Godot/OpenGL: 28 bases (quatre llavors, set profunditats amb taller), cel·les interiors intransitables, sortides accessibles i migració estable. També comprova que tots els vèrtexs del contorn de la sala escanejada tenen màscara visual plena. Captura `reports/sala_escanejada_sense_boira.png` inspeccionada amb terra i parets complets. `all_biomes_preview.gd` passa els 20 estrats. Sense errors; no s’ha fet una partida manual de la llavor exacta d’Albert.

### Modificadors accessibles en expedició i cartells proporcionals — 20/11/2026

Els modificadors adquirits es poden activar i desactivar des de qualsevol lloc; només la compra requereix taller. Selector a la peça corresponent del HUD i de l’inventari amb estat actiu/inactiu, opcions marcades i nom del modificador actiu al detall. Es manté un únic modificador per peça i es desa el canvi. Activar el filtre actualitza immediatament la detecció de fauna il·luminada, també sense haver-la marcat abans com a vista; desactivar-lo durant un escaneig que el necessita cancel·la l’acció amb avís. El filtre no substitueix la llum ni repara l’escàner.

Els cartells Extraient/Escanejant escalen amb el zoom entre 65% i 135%, incloent marc, text, barra i separació de l’objecte; el mínim preserva lectura i el màxim evita cartells excessius.

Verificat en Godot/OpenGL amb scripts/modifier_field_check.gd: setze commutacions dels vuit modificadors fora del taller, cap cost ni canvi del món/posició, escaneig de fauna fèrrica iniciat amb filtre i cancel·lat sense filtre, estat actiu a inventari. Captura reports/modificadors_inventari.png inspeccionada. Sense errors. No s’ha fet una partida manual ni s’ha reproduït l’exemplar exacte d’Albert; cal contrastar els cartells amb el seu zoom habitual.

### Radis de balises sobre la boira — 20/11/2026

En vista isomètrica els contorns de cobertura i les ones de les balises es dibuixen ara en una capa posterior a la boira/il·luminació i anterior al HUD. Respecten les opcions de visualització i s’amaguen durant les fotografies. El mapa conserva la seva representació. Eliminat el farciment translúcid del radi per no tenyir la boira. No es modifica descoberta ni navegació.

Verificat amb environment_preview.gd en Godot/OpenGL, sense errors: món i descoberta invariants, captura reports/boira_descoberta.png inspeccionada amb radis visibles sobre zones fosques. Sense partida manual.

### Correcció de parets en entrants i laterals de les coves — 20/11/2026

L’orientació de cada tram de paret es calcula segons la normal exterior del contorn, respectant els dos sentits de recorregut del polígon. Ja no depèn de si el tram és per sobre o per sota del centre de la sala: aquest criteri aixecava aletes altes en entrants que havien de ser vores baixes. L’alçada posterior es redueix gradualment segons la inclinació lateral, evitant làmines altes als costats gairebé verticals. Es conserva la geometria lògica, descoberta, col·lisions i amplada de les obertures.

Verificat: wall_openings_check.gd comprova amplada exacta, cantonades, sortides tancades i boca de galeria completa, més entrant còncau en ambdós sentits. all_biomes_preview.gd passa els 20 estrats amb món invariant. Inspeccionada captura reports/bioma_complet_01.png. Sense errors; no s’ha reproduït la sala exacta de la captura d’Albert. Les terminacions verticals de les boques de galeria continuen existint i es poden refinar separadament.

### Separació entre explorador i fauna; fotografia neta — 20/11/2026

La fauna atura el seu avanç si s’apropa a menys de 22 unitats de l’explorador; pausa individual de patrulla, desada per estrat, sense modificar el rellotge de la resta d’animals. L’explorador espera si el següent pas travessa aquest espai, mantenint la possibilitat d’allunyar-se quan una partida antiga ja els té superposats. No es teletransporten unitats. Durant la captura fotogràfica s’omet l’explorador del dibuix perquè no tapi l’exemplar a la descoberta o al catàleg.

Verificat amb fauna_separation_check.gd en Godot/OpenGL: pas d’aproximació bloquejat, retirada permesa, 120 passos de fauna sense acostar-se dins del marge i captura de descoberta amb posicions inicialment superposades. Inspeccionada reports/fauna_descoberta_sense_explorador.png: animal visible sense explorador al damunt. biome_detail_check.gd continua passant amb set animals mòbils. Sense errors ni partida manual; els clics que intenten travessar un animal esperen que s’aparti i es pot ordenar passar pel costat.

### El feix del casc dissipa la boira visual sobre les parets — 20/11/2026

El shader de boira utilitza ara també la intensitat del feix per obrir la màscara visual, amb transició suau. Afecta totes les superfícies renderitzades sota el feix, inclosa la part elevada de les parets que no correspon a una cel·la de terra revelada. No incorpora oclusió del feix per parets. En apartar la llum, les zones no descobertes continuen subjectes a la boira; la descoberta persistent i les condicions de flora/fauna segueixen independents.

Verificat amb environment_preview.gd en Godot/OpenGL sense errors, invariància del món i màscara de descoberta. Captura reports/boira_descoberta.png inspeccionada: el feix obre la boira més enllà de la zona de terra prèviament descoberta. No s’ha fet una partida manual a la paret exacta d’Albert.

### Ambientació per bioma, entrada de descens i relleu de parets i terra — 20/11/2026

Integrats 32 sprites nous en dos atlas transparents: cristalls lluminosos, estalagmites grans, forats cecs i goteres/formacions amb líquid, amb vuit combinacions de materials corresponents als sis biomes i les dues zones finals. Prompts i regions reals a docs/PROMPTS_AMBIENT_COVES.md. Espurnes i gotes animades, llum local dels cristalls i ordenació per profunditat. Els cristalls ambientals no substitueixen els tres minerals extraïbles.

Col·locació per llavor, desada a world.ambience_v1, amb intents acotats, espai entre peces i exclusió de fauna/flora/minerals, roques i basses. Reserva de 42 unitats al voltant dels accessos encara que no estiguin descoberts. Les peces bloquegen cel·les de la mateixa màscara usada per jugador i fauna; s’exigeix un anell obert per permetre el desviament. El nombre és orientatiu i es redueix si no hi ha lloc segur. Els forats ambientals no creen connexions ni descensos. La boca del descens abans de posar-hi l’ascensor deixa de ser un polígon pla i utilitza roca pixel art del seu bioma; conserva l’ancoratge i la interacció del mateix accés.

Estalagmites grans amb atenuació suau del feix del casc i de les llums locals. Límit de vuit formacions visibles com a oclusors i 32 fonts de llum; aproximació 2D amb penombra, sense simulació física volumètrica. Parets amb carena irregular i ressalts intermedis facetats, colors derivats de la paleta del bioma, sense moure el perímetre transitable. Terra amb petits ressalts irregulars de la mateixa textura i escala, ombra lateral i altura visual baixa. També aplicat a galeries completes; els extrems amb esvaïment conserven el seu perfil. Malles de paret i terra en memòria cau; cap regeneració per zoom.

Verificat en Godot/OpenGL amb ambience_preview.gd: 818 peces en vuit estrats representatius, quatre categories presents a cada perfil, cel·les bloquejades, separació dels accessos, totes les sortides connectades, generació idempotent i món invariant durant el renderitzat. Comparació d’ombres activades/desactivades amb diferència de píxels comprovada (33,57 acumulat sobre mostreig). Inspeccionades captures ambient_bioma_04.png, ambient_bioma_13.png i entrada_descens_pixel_art.png. all_biomes_preview.gd passa els 20 estrats; biome_detail_check.gd manté set animals mòbils i quatre fanals. Sense errors.

render_benchmark.gd, dotze mostres després de preparar la memòria cau: CPU del dibuix principal 5,46 ms en vista local amb totes les sales descobertes i 19,85 ms enquadrant el conjunt. Primera preparació de la vista completa: 461,53 ms. Són costos de dibuix CPU, no FPS ni una mesura aïllada de la GPU amb ombres. No s’ha fet una partida manual. Següent pas: ajustar densitat, mides i intensitat de penombra amb les observacions d’Albert durant la partida.

### Noms dels biomes ocults fins a descobrir-los al perfil — 20/11/2026

Els títols de grups de profunditat, les capçaleres de sala/estrat i els noms de les bases i els seus textos emergents passen per _profile_biome_name. Mostren «Bioma per descobrir» fins que deepest_reached del perfil arriba al primer estrat del bioma; els estrats 19 i 20 es desbloquegen separadament. Arribar al bioma el revela, tornar a superfície o començar una nova expedició del mateix perfil conserva els noms coneguts, i un perfil nou torna a tenir-los tots ocults. Es reutilitza el progrés persistent del perfil. En carregar, els nivells en memòria sense cap sala visitada ja no incrementen per si sols la profunditat assolida.

Verificat amb biome_names_check.gd en Godot/OpenGL: perfil nou sense noms, descoberta als estrats 1 i 4, textos emergents sense noms futurs, conservació en nova expedició i desament/restauració, i aïllament després de netejar el progrés d’un perfil. Captura reports/biomes_noms_ocults.png inspeccionada. Sense errors ni partida manual.

### Ordre variable dels biomes i requisits per superar-los — 20/11/2026

Implementada una primera versió de les regles de campanya a scripts/campaign_rules.gd. Les noves partides mantenen Coves oxidades als estrats 1–3, barregen per llavor els quatre biomes centrals en blocs de tres als estrats 4–15 i mantenen Abisme biològic als 16–18, El Llindar al 19 i El Nucli al 20. campaign_biome_order es desa explícitament; no es recalcula en carregar. Els desaments anteriors sense aquest camp conserven l’ordre clàssic i el món existent. Ordres corruptes es rebutgen a la validació del desament.

La identitat del bioma, i no la posició antiga, determina geometria, terra, parets, base, ambientació, llums, flora, fauna i trets ambientals de gel/aigua/calor. Els costos, pressió i recompenses per profunditat segueixen l’estrat físic. La base de retorn correspon al primer estrat del bloc actual, no al número d’identitat del bioma. Descoberta dels noms per identificador de bioma a discovered_biomes del perfil: es conserva entre expedicions i no es transfereix a perfils nous. Migració dels noms de desaments antics segons el seu progrés i ordre clàssic.

Requisits inicials per sortir del bioma, només a les fronteres 3, 6, 9, 12, 15, 18 i 19; són decisions de detall d’aquesta primera implementació, pendents d’equilibri jugant:

- Coves oxidades: escàner Nv. 2 operatiu.
- Cavernes cristal·lines: capçal de precisió actiu, eina operativa.
- Galeries glacials: grampons actius, botes operatives.
- Jardins subterranis: sola de drenatge activa, botes operatives.
- Fractures geotèrmiques: sola tèrmica amb botes operatives O aïllament tèrmic amb vestit operatiu.
- Abisme biològic: nou filtre de bioluminescència actiu, escàner operatiu.
- El Llindar: escàner Nv. 3 operatiu.

El requisit s’indica al registre de la base/accés; el botó bloquejat conserva la possibilitat de clicar per llegir l’avís exacte. El modificador ha d’estar actiu, no només adquirit. Una peça avariada no compleix el requisit. Es comprova abans de gastar l’escala i en trajectes automàtics; els retorns cap amunt no es bloquegen. L’escala conserva els seus usos i cost de reposició. No s’exigeix cap espècie rara ni mineral que necessiti el mateix desbloqueig: els modificadors costen ferro i recerca bàsica, i els nivells d’escàner 2 i 3 tampoc no exigeixen quars/magnetita. Cost mínim inicial dels set requisits: 20 ferro i 7 punts, excloent consumibles, reparacions i millores opcionals.

Verificat amb campaign_rules_check.gd en Godot/OpenGL: 50 llavors d’ordre reproduïble (21 permutacions observades), extrems fixos, 20 estrats generats amb espècies del bioma correcte, set fronteres amb rebuig sense cost i descens efectiu amb ús d’escala quan es compleix l’equip, rebuig de peces avariades i alternatives de protecció tèrmica. Per cada estrat de la campanya mostrejada hi ha prou ferro amb eina bàsica per un modificador + reposició d’escala + reparació, i almenys tres espècies detectables sense filtre. Desament/restauració i món antic invariant comprovats. Informe reports/campanya_ordre_requisits.json. biome_names_check.gd passa amb ordre variable i perfils separats; modifier_field_check.gd passa les 18 commutacions dels nou modificadors. all_biomes_preview.gd passa els 20 estrats i vuit materials amb l’ordre variable. Captura reports/requisit_descens_glacial.png revisada. Sense errors.

Limitació: aquesta és una comprovació de recursos disponibles i dependències, no una simulació de supervivència, despeses arbitràries ni una partida completa. Falta contrastar manualment l’economia, els retorns per reposar l’escala i el ritme dels requisits. Les partides antigues mantenen l’ordre; per veure’n un de nou cal iniciar una partida nova.

### Goteres i llacs a paret, singularitats i primera defensa — 20/11/2026

Per petició explícita posterior d’Albert, el projecte incorpora fauna capaç d’atacar, arma i escut. Actualitzada l’excepció a AGENTS.md: preval sobre l’exclusió anterior de combat. L’exploració científica continua com a objectiu; no s’han afegit cadenes alimentàries ni ecologia simulada.

Goteres ampliades: es compon la formació penjant i la bassa per separat, amb proporció preservada, gota animada i ancoratge a la carena real d’un tram posterior de paret. S’eviten laterals retallats que deformaven la peça. Migració wet_walls_v3: les antigues goteres interiors passen a paret, s’obren les seves velles cel·les i la bassa superficial no bloqueja el pas. Si no hi ha una paret apta, la peça queda com a petit cristall visible, sense obstacles invisibles. Llacs ampliats amb quadrilàter de 62–88 per 48–66 unitats abans de projectar/retallar; el rierol prim de la textura s’orienta cap al mur. Es retallen al contorn de la sala i s’eviten accessos i punts biològics/minerals. Continuen essent basses ambientals superficials transitables. Corregida la invalidació de render_surface_details abans de consultar-lo en un altre món/estrat.

Vuit singularitats ambientals exclusives del perfil: arc de corall fèrric, geoda en ventall, cascada de gel, bolet d’espores, fumarola basàltica, membrana bioluminescent, anells erosionats i prisma magnètic. Una per estrat quan hi ha una petjada apta, reaprofita un obstacle ja validat sense canviar la geometria del graf. Sprite gran, ordre de profunditat i veí més proper. Recursos i prompts a PROMPTS_SINGULARITATS_DEPREDADORS.md.

Depredadors: quatre siluetes amb quatre direccions, vuit variants locals registrables com a fauna. Es col·loquen per llavor en algunes sales amb fauna encara no observada, sense substituir observacions ja fetes. Entrades, bases i sales d’accés inferior queden excloses. S’exigeix una patrulla segura amb amplitud suficient abans d’assignar agressivitat. L’estat es desa a world.predators_v1: posició, salut, orientació, alerta, preparació, atordiment i temporització. No reapareixen en carregar ni en tornar a la sala si ja estan immobilitzats. La navegació usa nodes i arestes que caben a la mateixa màscara real transitable que les roques i el jugador. La cerca és acotada i amb memòria cau; l’activitat es limita a la sala ocupada. Canviar de zoom o vista no modifica la posició ni la salut.

Letalitat inicial per estrat físic, independentment de l’ordre dels biomes: salut 26+4×profunditat, dany 4+1,15×profunditat, velocitat 18+1,6×profunditat; avís/preparació abans d’atacar, atac cancel·lable allunyant-se i comprovat contra obstacles. Són valors provisionals d’equilibri. Els animals immobilitzats continuen observables i fotografiables. No es donen recursos o recerca per disparar-los; la ciència manté la seva recompensa explícita.

Equip: projector de polsos i escut personal amb icones, càrrega i accions al HUD, fitxes d’inventari i millores al taller. F dispara a l’amenaça local coneguda; Ctrl+clic sobre el depredador també dispara. G i el botó d’inventari commuten l’escut. Pols inicial: 18 dany, 12 energia, 0,45 s entre trets, abast 70 unitats; augmenten dany i abast amb nivell. Escut inicial de 40 punts, absorció abans de vida, desactivable; +20 capacitat per nivell. Sis nivells inicials. Energia i escut es regeneren fora de perill; l’escut espera sis segons després d’un impacte. Estat d’equip separat a defence_state, compatible amb desaments antics que reben equip bàsic. L’inventari pausa la simulació, té desplaçament vertical i permet commutar l’escut. Nous sons procedurals per arma, impacte d’escut i alerta de depredador, respectant el silenciament existent. Corregida l’alçada inicial dels avisos perquè l’ajust de línies no generi un panell buit gegant.

Integració del fracàs: detectat que el camí antic esborrava materials i canviava de llavor, contrari al contracte vigent. Ara deixa un paquet recuperable a world.recovery_caches_v1, buida la càrrega perduda i retorna a superfície amb el mateix món, descobertes i millores, equip revisat i reserves bàsiques. El paquet s’assenyala en mapa/isomètric i es recull a prop amb clic, una sola vegada. El retorn d’emergència desa l’estrat del fracàs i recupera l’estat del primer estrat; iniciar expressament una partida nova continua essent una acció separada. Compatibilitat de fauna_pause com a camp opcional dels desaments antics.

Verificació real en Godot/OpenGL, sense errors:

- wet_defence_check.gd: vuit perfils, 218 basses amb punta a paret, 238 goteres ancorades, 11 depredadors de mostra, singularitat a cada estrat provat i accessos connectats. Persecució segura, avís abans del dany, absorció/desactivació d’escut, tecles F/G, Ctrl+clic, tret bloquejat per roca sense consum, temps entre trets, immobilització persistent, millores pagades, desament/restauració i botó d’escut d’inventari. Ajust de finestra a 1024×640.
- defence_recovery_check.gd: derrota, desament mentre és activa, restauració, retorn al mateix món, millores preservades, materials 7 ferro/2 quars/1 magnetita recuperables i recollida idempotent. Topologia del món conservada i camp antic opcional validat.
- all_biomes_preview.gd passa els 20 estrats amb món invariant durant el renderitzat. campaign_rules_check.gd continua passant 50 ordres, 20 estrats i set fronteres.
- Inspeccionades captures singularitat_bioma_01.png, singularitat_bioma_10.png, depredador_escut_encontre.png i arma_escut_inventari.png.
- render_benchmark.gd: dotze mostres amb memòria cau, CPU del dibuix 5,37 ms en vista local amb tot descobert i 22,92 ms enquadrant-ho tot. Primera preparació completa 531,61 ms. No són FPS ni una mesura de la GPU o de tota la IA.

Limitacions i següent pas: no s’ha fet partida manual ni audició manual dels sons. Cal equilibrar letalitat, energia, millores i recuperació amb joc real. L’arma és un projector d’energia, sense munició física ni botí de combat; l’escut protegeix d’atacs, no de manca d’oxigen. La fauna hostil es desperta en la sala ocupada i no persegueix l’explorador entre sales. Els llacs són ambientals; no impliquen natació ni caigudes. Les ombres continuen essent aproximacions 2D.

### Escut al costat de la vida i descens diferenciat — 21/11/2026

Per indicació d’Albert, eliminat el contorn angular de l’escut sobre l’explorador i l’anella cian als peus; es conserva l’ombra natural. L’escut continua funcionant i es mostra immediatament a la dreta de Vida al HUD, amb percentatge, estat i botó de commutació. Inventari, millores, absorció i regeneració es mantenen.

Nou sprite exclusiu assets/sprites/acces_descens.png per a l’obertura de baixar abans de disposar de plataforma: revestiment metàl·lic, escala visible, baranes, senyalització taronja i llums de servei. Els forats ambientals continuen naturals i no comparteixen la imatge de l’accés. El punt lògic, requisits d’equip, escala i món desat es conserven. La detecció de clic accepta els píxels opacs de la nova silueta, incloses les baranes, i rebutja els marges transparents. Prompt a PROMPT_ACCES_DESCENS.md.

Verificat en Godot/OpenGL: wet_defence_check.gd passa els vuit perfils, combat, commutació d’escut i desament. Inspeccionada depredador_escut_encontre.png amb l’explorador sense contorn i Vida/Escut adjacents. ambience_preview.gd passa vuit perfils i connectivitat; 167 punts opacs de l’accés acceptats, 20 fora de l’antic contorn, i cantonada transparent rebutjada. Inspeccionada entrada_descens_pixel_art.png amb escala/baranes diferenciades. Sense errors. No s’ha fet partida manual.

### Música de fons amb les pistes d’Albert — 21/11/2026

Copiades sense modificar les cançons aportades Subterranean Pulse.mp3 i Stone Echoes.mp3 a assets/audio/music/subterranean_pulse.mp3 i stone_echoes.mp3. SHA-256 de cada còpia idèntic al fitxer de Descàrregues. El reproductor de música de game_audio.gd alterna les dues pistes quan cadascuna acaba i torna a la primera; no es reinicia en canviar de sala, estrat, vista o partida dins de la sessió. Reproducció des de l’entrada al joc, inclosa la base.

A les opcions: Efectes de so separat de Música de fons i volum de música 0–100%, inicialment 25%. Desactivar música pausa i reprendre-la conserva la posició. Preferències generals a user://audio_settings.cfg, separades del progrés del perfil. Els recursos MP3 tenen bucle individual desactivat perquè el final passi a la pista següent. El visor de proves silencia la música i evita escriure preferències de l’usuari.

Verificat amb music_check.gd: importació MP3, dues durades vàlides (199,2 i 224,3 segons), reproducció, pausa estable, represa, independència dels efectes, volum i persistència. Cerca al final real de les dues pistes: el senyal finished avança a la segona i torna a la primera. Fitxer de configuració de prova separat i eliminat. Execucions headless i OpenGL amb controlador d’àudio Dummy; sense errors ni objectes pendents. Inspeccionada captura reports/opcions_musica.png, amb controls llegibles. No s’ha fet audició manual de la barreja ni una partida manual; següent pas, ajustar el volum amb l’escolta d’Albert si cal.

### Llacs integrats al terra i fauna sense anella — 21/11/2026

Corregida la projecció del llac: la base UV anterior girava i deformava la placa de roca fins a donar aparença de paret. Nou atles basses_biomes_planes.png amb aigua, marge de pedra estret i transparència exterior, creat amb imagegen integrat (prompt a PROMPT_BASSES_PLANES.md). Base ortogonal tangent/interior de sala, sense invertir la imatge; es projecta amb la mateixa transformació que el sòl. Extrem prim fixat a la paret, retall contra contorn i marge respecte de roques, ambientació sòlida i base. Sense canviar màscara, llavor, navegació o descobriment. Les sales sense emplaçament segur ometen el llac en lloc de superposar-lo. Eliminada l'anella violeta del dibuix de fauna del mapa, capçalera i catàleg, fins i tot si una crida antiga la demana.

Verificat: importació headless sense errors; lake_ground_check.gd en OpenGL real amb àudio Dummy comprova 62 basses als vuit perfils, ancoratge, orientació de la base, retall dins la sala i món invariant. Captures reports/llac_integrat_01.png i 04 inspeccionades: llac horitzontal, sense la gran placa de roca anterior i separat de la singularitat. La prova acaba amb un avís de dues instàncies ObjectDB pendents; sense errors de script. No s'ha fet partida manual. Següent pas: valorar integració i mida amb el zoom habitual d'Albert.

### Correcció de text — 21/11/2026

Indicador de mineria corregit de EXTRAENT... a EXTRAIENT... segons indicació d’Albert. Verificat el literal a scripts/main.gd; canvi exclusivament de text, sense executar una nova prova de renderitzat.

### Flora fantasma i registre al mapa — 21/11/2026

La flora que no es pot detectar pel filtre ara es dibuixa amb la recepta pixel art completa, semitransparent (55%), a la mateixa escala de món que la planta normal. Substitueix la composició genèrica de peces poc recognoscible. No revela identitat ni habilita l’anàlisi; el clic manté l’avís de requisit i activar el filtre permet escanejar.

El registre d’expedició de la dreta inferior també apareix a la vista de mapa, amb la mateixa targeta, tasques i percentatge de la sala ocupada. Passar per sobre d’una sala coneguda actualitza el panell com en isomètric. Sense canviar navegació o descoberta.

Verificat feedback_audio_preview.gd en Godot/OpenGL: avís de filtre, registre biològic invariant abans de millorar, escaneig habilitat després del filtre, panell visible al mapa amb identificador correcte. Captures avis_requisits_escala_1920.png (flora semitransparent) i registre_sala_mapa.png inspeccionades. Última execució sense errors ni avisos de sortida. No s’ha fet partida manual.

### Ordre de l’equip — 21/11/2026

Projector de polsos mogut des de l’extrem dret al començament de la fila EQUIP, immediatament després de Vida i Escut. Canvi exclusiu d’ordre dels controls, sense alterar funcionalitat ni identificadors. Verificat l’ordre a la construcció del HUD; sense nova prova de renderitzat.

### Evitar aturades indefinides davant de fauna — 21/11/2026

Detectat que el control de separació amb un animal interrompia el pas sense recalcular ruta, deixant l’explorador esperant indefinidament. Ara intenta un desviament local acotat a 4096 cel·les dins la sala: cada tram valida màscara, boira i separació amb fauna; conserva la resta de la ruta i no modifica el món. Si no existeix pas, atura l’ordre i informa PAS OCUPAT PER FAUNA · TRIA UN ALTRE PUNT. Sortir d’un solapament preexistent continua permès si augmenta la distància; no es teletransporta ni s’obre cap roca.

Verificat fauna_separation_check.gd en Godot/OpenGL: quatre desviaments complets al voltant d’un animal, tots els trams transitables i sense travessar-lo, aproximació bloquejada i escapada permesa; pausa de fauna i fotografia continuen passant. Sense errors de script; avís de dues instàncies ObjectDB pendents en sortir del visor. No s’ha reproduït manualment la llavor exacta de la captura d’Albert ni s’ha fet partida manual. Següent pas: validar en joc els passos estrets entre animal i roca.

### Sortides llegibles, galeries tancades i retorn conservador — 21/11/2026

Marcadors de sortida isomètrics dibuixats després de parets/objectes, amb fons fosc i escala mínima 1,35 (abans baixava amb el zoom), contrast reforçat per a accessible i cadenat vermell per a fora d’abast. Mateixos punts lògics i clics. El registre de sala afegeix Galeries tancades · N calculat amb les mateixes regles d’accessibilitat de les sortides visibles, sense confondre-les amb recorregudes.

Albert informa d’una galeria aparentment nova després del retorn directe. La cerca ja limitava el retorn a sales conegudes i galeries completades, però després substituïa trams per línies centrals i suavitzava. Ara les rutes completed_only conserven les cel·les validades, amb comprovació de cada segment i punt conegut; s’evita aquesta font potencial de dreceres en encreuaments. No hi ha cap creació de corredor al retorn. No s’ha reproduït el cas exacte d’Albert; pendent comprovar-lo amb la seva partida.

Verificació: feedback_audio_preview.gd en OpenGL passa amb els canvis d’interfície. return_route_check.gd headless valida deu rutes: trams transitables i coneguts, geometria del món invariant. Avís de dues instàncies ObjectDB pendents en finalitzar el visor. Les proves no equivalen a una partida manual ni confirmen la causa exacta de la galeria que ha vist Albert.

### Obertura progressiva al 90% — 21/11/2026

Quan l’exploració arriba al 90% i completa automàticament la sala, la capa de boira conserva la màscara visual anterior i dissipa la resta amb una ona radial de dos segons des de l’explorador. Front cian subtil com a efecte d’escaneig. El terra no es materialitza per peces: és una transició de boira. Estat de descoberta i recompensa continuen atòmics/idempotents; l’efecte no altera màscara lògica, coordenades ni navegació. Només s’activa en el llindar automàtic, no en carregar una sala ja escanejada; es desactiva en canviar de món/estrat.

Verificat reveal_effect_check.gd en OpenGL: captures a 0, 0,9 i 2 segons diferents, final progress=1, món i descoberta invariants durant l’animació. Inspeccionada captura intermèdia reports/obertura_sala_09.png. El visor força una boira inicial més gran per comprovar clarament l’efecte; no és una partida manual fins al 90%. Sense errors de shader/script, avís de dues instàncies ObjectDB pendents en sortir del visor. Següent pas: valorar el ritme amb joc real.

### Mostres de depredador, alerta de sala i radar — 21/11/2026

Depredador amb hp=0: permet recollir una mostra única amb el botó de mostres en seleccionar-lo, aturat i a menys de 38 unitats, sense exigir escaneig previ. Pot continuar sent observat/fotografiat. fauna_samples reutilitza inventari, retorn/lliurament, punts i persistència existents; recollida idempotent. Clicar un abatut ja no arrenca automàticament un escaneig que impediria recollir la mostra.

En entrar en una sala amb depredador viu: avís visible FAUNA HOSTIL A LA SALA i so d’alarma. Es repeteix en una entrada nova, no cada fotograma. Radar sobre la vista de món, esquerra inferior: vuit sectors de direcció i tres bandes de proximitat, escombratge i eco vermell. Només detecta l’hostil de la sala ocupada; no revela cel·les, nom ni descobertes biològiques. Desapareix en abatre’l o sortir de la sala. No representa un halo al personatge.

Verificat predator_sample_radar_check.gd en OpenGL amb àudio Dummy: avís, pista radar sense alterar descoberta, mostra rebutjada en viu, acceptada en abatut una sola vegada, +1 punt únic i fauna_samples inclòs al desament de nivell. Inspeccionada reports/radar_hostil.png. Sense errors de script; avís de quatre instàncies ObjectDB pendents en sortir del visor. No s’ha fet audició ni partida manual. Valors de mida/rang i recompensa provisionals d’equilibri.

### Mur complet, resum sense zeros i rutes pel graf — 21/11/2026

Corregida la màscara visual de boira: ara té vuit cel·les de marge per cada costat fora de la graella lògica, i el shader incorpora aquest desplaçament. Permet representar la carena i extrusió conegudes de sales prop del límit del món sense tall horitzontal. No amplia el món transitable ni la descoberta lògica. L’ona de dissipació conserva el mateix format de màscara ampliada.

El registre omet Galeries tancades quan el recompte és zero. Per a trajectes entre sales amb destí en una altra sala i sense galeria explícita, la cerca passa pel graf de connexions: aproximació dins la sala, boca real, seqüència exacta de punts de la galeria existent i entrada a la següent sala. El retorn només admet connexions completades. Si algun tram no és transitable/conegut, rebutja la ruta; no inventa un corredor. Eliminat també l’assignació final unit_position=move_target: l’arribada és l’últim punt validat, sense salt al clic original.

Verificat return_route_check.gd headless: deu rutes locals i deu rutes entre sales, tots els trams transitables; món invariant, recompte de tancades condicionat. Avís de dues instàncies ObjectDB pendents en sortir d’aquest visor. reveal_effect_check.gd en OpenGL: màscara ampliada 16 cel·les en cada dimensió, tres fases de boira vàlides i estat invariant. Última execució gràfica sense errors ni avisos; inspeccionada obertura_sala_20.png amb sala propera al límit superior i mur complet, i sense fila de tancades=0. No s’ha reproduït manualment la partida concreta d’Albert. Següent pas: comprovar retorns llargs i creuaments amb el seu desament.

### Avisos restaurats, primer estrat més suau i arrossegament dret — 21/11/2026

L’actualització d’inventari recalcula immediatament els avisos de reserves/integritat, també amb simulació pausada a l’inventari, i en esborrar un avís redibuixa la targeta correcta de resource_gain_cards. Evita mantenir l’últim fotograma vermell després de recarregar/reparar. El primer estrat aplica modulació del paviment (0,76/0,88/0,94), reduint especialment la intensitat vermella, tant en sales com galeries; conserva la textura, escala i resta de biomes.

Botó dret premut sobre espai buit (fora de sala i galeria) inicia arrossegament de càmera en mapa i isomètric, amb desactivació del centrat automàtic. Alliberar-lo finalitza l’arrossegament encara que el cursor sigui sobre UI. Sobre terreny es conserva l’ordre de moviment/interacció. La classificació d’espai buit no altera geometria ni descoberta.

Verificat service_pan_check.gd amb Godot/OpenGL: avís d’oxigen baix, restauració de reserva i vestit elimina avisos; pressió/moviment/alliberament sintètics de botó dret en ambdues vistes mouen la càmera exactament (28,16), sense canviar món, explorador o boira. Inspeccionada reports/oxidat_mes_suau.png. Sense errors de script, avís de dues instàncies ObjectDB pendents en sortir del visor. No s’ha fet partida manual.

### HUD d’equip amb icones i modificadors laterals — 21/11/2026

El mapa ja no dibuixa popup en passar sobre una sala: queda el registre dret existent. Barra EQUIP amb icones pròpies en SVG sobre graella 16×16, nearest, nom al tooltip i conservació de nivell/percentatge/reserves. Recursos nous equip_*.svg, més les icones prèvies d’arma/escut. Modificadors al costat de la icona/títol, també a l’inventari, amb ✓ verd actiu o ○ inactiu i el mateix menú de selecció; eliminats els textos MOD. ACTIU/INACTIU sota les targetes.

Simplificat escut a automàtic sempre disponible mentre tingui càrrega: retirada tecla G i botons visibles de commutació; desaments antics amb enabled=false es normalitzen en actualitzar l’equip. Es conserva l’absorció i regeneració prèvies. El botó ocult de compatibilitat i mètode antic ja no poden desactivar-lo. Motiu de la simplificació: no hi havia cost de manteniment ni avantatge de joc en apagar-lo.

Verificat importació SVG, service_pan_check.gd en OpenGL amb menús dins HBox, estat ✓/○ segons modificador, escut antic desactivat restaurat a actiu i botó de desactivació ocult. Proves prèvies de recàrrega i desplaçament continuen passant. Captura oxidat_mes_suau.png inspeccionada amb les icones. Última execució sense errors ni avisos. Adaptades les expectatives antigues de commutació a wet_defence_check.gd; aquesta bateria completa no s’ha tornat a executar en aquesta fita. No s’ha fet partida manual.

### Unió de rastres i materials avançats — 21/11/2026

Revisats costos: les millores generals demanen ferro/recerca i un mineral addicional periòdic. Amb tier intern 3 (Nv.4→5) quars; tier 6 (Nv.7→8) magnetita; alternança cada tres nivells. Arma i escut encara tenen costos propis només de ferro i recerca. No s’han modificat costos ni equilibri en aquesta fita.

Possible causa visual de galeria aparentment generada en anar/tornar: múltiples rastres solapats del mateix corredor es dibuixaven amb terres i parets independents, a més de la boca provisional. _drawn_gallery_spans ara uneix intervals solapats sobre la línia central existent abans de dibuixar. _draw_isometric_corridors omet la boca provisional quan ja està coberta per un tram recorregut. No afegeix corredor, no crea drecera ni modifica el món desat.

Verificat return_route_check.gd: quatre rastres duplicats/parcials es representen com un únic tram idèntic a la geometria original; deu rutes locals i deu pel graf passen i el món és invariant; requisits quars/magnetita comprovats. Sense errors ni avisos en aquesta execució headless. wall_openings_preview.gd en OpenGL renderitza sis boques abans/després de completar galeries; inspeccionada parets_boca_galeria.png. Avís de dues instàncies ObjectDB pendents en sortir del visor gràfic. No s’ha reproduït la partida exacta de la captura d’Albert; no es dona per confirmada la causa única ni s’ha fet partida manual.

### Inventari ampliat, barres i accessos destacats — 21/11/2026

Inventari ara amb la mateixa mida disponible que Equip i millores, graella de quatre columnes amb desplaçament vertical i targetes de 150 píxels mínims. Cada equip general mostra barra cian de nivell sobre el màxim de 20 i barra verda d’integritat, càrrega o disponibilitat de reserves. Arma/escut inclouen nivell sobre 6 i energia/càrrega. Es conserven percentatges/nivells textuals i modificadors laterals.

Llacs: la separació ara inclou també world.obstacles (abans només solid_room_rocks_v1 i ambience), marges segons visual_radius i marge de 28 per a punts de flora/fauna/mineral. Evita l’obstacle que encara podia quedar damunt de l’aigua. La falta d’emplaçament segur omet el llac.

Accessos: cartell fosc amb vora ambre, fletxa de pujada/baixada també abans d’instal·lar ascensor i mida mínima de lectura en mapa/isomètric. En isomètric es dibuixa després de parets/objectes; no crea un punt de navegació nou.

Verificat service_pan_check.gd: inventari a mida gran, barres de nivell/estat amb valors correctes i proves d’avisos/arrossegament passen. lake_ground_check.gd valida 25 basses segures als vuit perfils, ancoratge i món invariant. Ambdues execucions OpenGL sense errors ni avisos. Inspeccionades inventari_barres_gran.png i oxidat_mes_suau.png. Sense partida manual.

### Icones d’equip detallades — 21/11/2026

Substituïdes les icones esquemàtiques del HUD per sprites detallats de metall, volum isomètric, llums cian i accents taronja: assets/ui/equip_pixel_art_detall.png, atles 4×4 creat amb imagegen integrat. Retall per AtlasTexture amb filter_clip, filtratge nearest i espai de 48×48 abans de l’escala general del HUD. Ordre/identificadors, modificadors laterals i noms al tooltip es conserven. Font original preservada a generated_images; recurs final copiat al repositori. Prompt exacte a docs/PROMPT_ICONES_EQUIP_DETALL.md.

Importació i service_pan_check.gd OpenGL passen; inventari gran, barres, modificadors i desplaçament continuen passant. Inspeccionada oxidat_mes_suau.png amb les tretze icones noves al costat dels recursos. Sense errors de script; dues instàncies ObjectDB pendents al tancament del visor. No s’ha fet partida manual. Les cel·les extra de bateria/mostra/càmera estan disponibles a l’atles, sense canviar els controls petits existents en aquesta fita.

### Noms d’icona i activació de modificadors visibles — 21/11/2026

Les icones TextureRect del HUD ara capturen el ratolí (MOUSE_FILTER_STOP) perquè el tooltip amb el nom sigui accessible; també afegit nom a la targeta. El control lateral de modificadors deixa de ser un símbol petit: botó amb marc cian, fons contrastat i text MOD + / MOD ✓, àrea mínima 48×28 abans d’escala HUD i cursor de mà. Actiu verd. Clicar obre la llista amb checks per activar/desactivar des de qualsevol lloc. Si no hi ha cap modificador comprat, el botó continua visible i obre explicació que cal comprar-ne a Equip i millores, en lloc de quedar desactivat sense una via clara.

Verificat service_pan_check.gd OpenGL: menús habilitats, indicador correcte, senyal id_pressed del popup desactiva i reactiva grampons comprats; inventari/barres i proves prèvies passen. Captura oxidat_mes_suau.png inspeccionada amb MOD al costat de les quatre peces compatibles. Sense errors de script; dues instàncies ObjectDB pendents en sortir del visor. Verificat el filtre de ratolí per codi, sense inspecció manual del tooltip. Intent headless aturat perquè el visor espera frame_post_draw; execució gràfica posterior completada.

### Modificadors laterals al taller — 21/11/2026

A Equip i millores, cada targeta de vestit/mineria/botes/escàner ara divideix l’espai en dues columnes: equipament i millora a l’esquerra, modificadors corresponents a la dreta amb separador vertical. S’han reubicat els controls existents, conservant costos, compra amb activació i commutació sense recompra. La columna general d’equipament rep més proporció horitzontal.

Verificat service_pan_check.gd en OpenGL: compra de sola tèrmica resta tres ferros i un punt, activa; segon clic desactiva i tercer reactiva sense cap segon cobrament. Inspeccionada reports/modificadors_costat_taller.png amb els quatre equips i modificadors laterals. Sense errors de script; dues instàncies ObjectDB pendents en sortir del visor. Sense partida manual.

### Atacs visibles de depredador — 21/11/2026

Preparació d’atac amb retrocés visual curt i ATACA!; en executar el cop, escomesa visual de 0,35 s cap a l’explorador sense canviar coordenades, màscara, col·lisions o abast lògic. Impacte amb tall i espurnes pixelades, cian si absorbit per l’escut i vermell si toca vida. Indicador flotant d’un segon ESCUT −N / VIDA −N, incloent tots dos si el dany és mixt. Missatge d’estat explicita ATAC DE DEPREDADOR amb quantitats. So d’escut o alarma segons dany real a salut. No afegeix halo ni marc permanent al personatge; s’oculta en fotografies.

Verificat predator_sample_radar_check.gd en OpenGL: final real de windup executa atac i activa animació/impacte, dany absorbit separat del dany directe de sis punts, mostres/radar i desament continuen passant. Captures atac_impacte_escut.png i atac_impacte_vida.png generades; inspeccionada la segona amb tall vermell i VIDA −6 visible. Execució sense errors ni avisos. Sense audició o partida manual; següent pas valorar durada/intensitat jugant.

### Revisió confirmada de fracàs — 21/11/2026

Albert confirma explícitament: «Sí: en morir comença un món nou». Substitueix les decisions anteriors de recuperar materials al mateix món. _end_expedition deixa de generar paquet recuperable; es perden ferro/quars/magnetita a sobre. El missatge explica món nou, sense recuperació, i el botó diu COMENÇA UN MÓN NOU. La confirmació genera una llavor diferent i arxiva l’expedició morta una sola vegada, preservant catàleg/perfil i millores permanents (nivells, modificadors comprats/actius, despesa de recerca, arma/escut). Actualitzat AGENTS.md. Els retorns normals a base continuen conservant el món.

Caixa d’eines disponible també des del mapa i galeries, sense exigir sala seleccionada ni vista isomètrica. Pausa de simulació mentre és obert el menú de reparació; avisos si usos esgotats/acció pendent, desament després de reparar. Cadàvers visibles sense filtre de detecció: clicar cos a menys de 38 unitats, aturat i sense acció en curs recull una mostra única directament. Lluny dona instrucció d’acostar-se, i el botó de mostres continua disponible.

Verificat death_new_world_check.gd headless: reparació al mapa/galeria, consum d’un ús, final sense paquet, llavor nova, historial sense duplicar i millores/modificadors preservats. Sense errors/avisos. defence_recovery_check.gd queda com a entrada compatible cap a la nova prova vigent. predator_sample_radar_check.gd en OpenGL comprova clic real de selecció del cos, mostra única/desament i efectes d’atac; sense errors, sis instàncies ObjectDB pendents en sortir del visor. Sense partida manual ni desament real d’Albert modificat per les proves.

### Recuperació manual de l’explorador encallat — 21/11/2026

Afegit DESENCALLA L’EXPLORADOR a Opcions i tecla F8. Cancel·la ordres, mineria/escaneig/neteja en curs i navegació encadenada. Busca un punt ja descobert amb peu lliure, sense fauna, a 10/20/30 unitats i dins la mateixa sala/galeria; valida tot el tram, permetent sortir només d’una cel·la inicial bloquejada antiga. Si no hi ha punt segur, deixa l’explorador on és i reinicia les ordres. No recarrega oxigen, energia, integritat ni modifica màscara/boira/món. A superfície només cancel·la ordres. No actua durant mort o descoberta modal.

Verificat unstuck_check.gd headless amb tecla F8 sintètica en mapa/isomètric: ordres netejades, desplaçament màxim de 30, mateixa sala i peu transitable, món/boira/reserves invariants. service_pan_check.gd en OpenGL continua passant; inspeccionada opcions_desencalla.png amb botó llegible. Sense errors, dos ObjectDB pendents en sortir de cada visor. No s’ha fet partida manual ni es garanteix sortir de qualsevol geometria corrupta: no es travessen obstacles per forçar recuperació.

### Llums centrals de galeria — 21/11/2026

Cada punt de llum de les galeries utilitza ara un únic llum de terra sobre la línia central del pas, en lloc d’una parella als laterals. Conserva espaiat de 35 unitats i orientació segons la tangent abans de projectar. Sense canviar màscara ni estat de descoberta.

Verificat wall_openings_preview.gd en OpenGL, sis boques amb galeries parcials/completes; sense errors ni avisos. Inspeccionada parets_boca_galeria.png amb llums al centre. Sense partida manual.

### Desencalla al final de navegació — 21/11/2026

Afegit botó DESENCALLA · F8 a l’extrem final de la barra de navegació, amb el mateix estil i distribució adaptable. Connecta a la mateixa recuperació local que F8 i Opcions. Disponible en mapa/isomètric subterranis.

Verificat unstuck_check.gd headless: senyal del botó al mapa i tecla F8 en isomètric executen recuperació sense canviar reserves/món. Sense errors de script; quatre ObjectDB pendents en sortir del visor. Sense nova inspecció visual ni partida manual.

### Navegació compacta entre panells — 21/11/2026

Botons de navegació ajustats a l’amplada real del text més 20 píxels, mínim 92, amb separació de 4. La barra es centra i limita a _view_rect (espai entre panells), en lloc d’ocupar tota l’amplada de la finestra i quedar tapada pel panell dret després d’afegir Desencalla.

Verificat service_pan_check.gd OpenGL i inspeccionada oxidat_mes_suau.png: tots els botons, inclòs Desencalla al final, dins l’espai central. Sense errors; dues instàncies ObjectDB pendents en sortir del visor. Sense partida manual.

### Prioritat del viatge davant de fauna — 21/11/2026

Per petició d’Albert, les ordres de moviment ja no s’aturen per contacte amb animals dins d’una mateixa sala: _fauna_blocks_player_step retorna lliure mentre moving=true i els dos punts pertanyen a la mateixa sala. S’aplica a tornar a base i als altres destins ordenats. Fora d’aquesta condició es conserva el control de separació. Les rutes continuen utilitzant la màscara i el graf de galeries; no es creen dreceres entre sales ni es canvien coordenades per canvi de vista.

Verificat fauna_separation_check.gd en OpenGL: mateix pas bloquejat sense ordre i permès amb ordre activa; quatre desviaments i resta de comprovacions anteriors passen. Sense errors, dues instàncies ObjectDB pendents en sortir del visor. Sense partida manual. Aquesta revisió permet solapament visual puntual amb l’animal durant el pas ordenat.

### Alerta inequívoca d’atac — 21/11/2026

Afegit panell central T’ESTAN ATACANT! amb vora vermella polsant i instrucció F/retirada, persistent 2,5 segons i renovat mentre hi ha preparació d’atac o hostil a menys de 35 unitats. Fletxa prop de l’explorador assenyala el depredador. Alarma repetida cada segon durant el perill, respectant el control d’efectes de so. El depredador alertat de la sala ocupada és visible encara que el filtre no permetés detectar-lo, i una finestra local de boira mostra el cos atacant; no analitza espècie, premia, revela cel·les ni mou unitats.

Verificat predator_sample_radar_check.gd en OpenGL: atac real activa avís, animal visible i sense rastre fantasma superposat; impactes, radar i mostra amb clic continuen passant. Inspeccionada atac_impacte_vida.png amb panell gran, fletxa i VIDA −6. Sense errors ni avisos. Àudio amb controlador Dummy: no s’ha fet audició manual ni partida manual.

### Reinici d’equip després de morir — 21/11/2026

Albert informa que una nova expedició manté peces de nivell 2. Causa: la revisió de món nou encara restaurava nivells/modificadors després de generar-lo. Eliminada aquesta restauració: _restart_after_death utilitza el mateix inici nou que reinicia nivells interns a zero (nivell visible 1), arma/escut i modificadors. Catàleg i descobertes de perfil es mantenen. Actualitzat el text de fracàs i AGENTS.md; substitueix expressament la conservació de millores descrita a l’entrada anterior.

Verificat death_new_world_check.gd headless: llavor nova, cap paquet recuperable, vestit/botes/arma a nivell visible 1, supply_tiers buit i cap modificador actiu/comprat. Reparació al mapa continua passant. Sense errors de script; dues instàncies ObjectDB pendents en sortir del visor. No s’ha alterat el desament real actual de l’usuari: s’aplica al següent inici nou després de morir.

### Anàlisi de depredadors abatuts — 21/11/2026

Corregida la selecció del cadàver: la lògica de mostres evitava expressament iniciar l’escaneig d’un depredador amb hp=0 i no hi havia cap altra via accessible. Ara clicar el cos pot recollir la mostra propera i iniciar l’anàlisi pendent. El control de filtre durant l’escaneig no rebutja un depredador abatut ja visible; es mantenen integritat d’escàner, sala i il·luminació. Prendre mostra continua sent independent i idempotent.

Verificat predator_sample_radar_check.gd OpenGL: clic sobre cadàver recull una sola mostra i inicia bio_scan_fauna; completar la durada marca analyzed_fauna i tanca l’escaneig. Atacs/radar i desament continuen passant. Sense errors ni avisos. Sense partida manual.

### Modificadors de projector i escut — 21/11/2026

Afegits quatre modificadors amb les mateixes regles de compra (3 ferro + 1 punt), activació des de qualsevol lloc, exclusió d’un actiu per peça i persistència existent. Projector: Pols concentrat (+25% dany, 15 energia/tret) o Condensador eficient (9 energia/tret, dany estàndard). Escut: Camp reforçat (−20% dany entrant mentre té càrrega) o Regeneració ràpida (9 punts/s amb retard de 4 s fora de perill, davant dels 6 punts/s i 6 s base). Valors provisionals d’equilibri; commutar no restaura energia ni càrrega.

Controls de compra/activació al costat de les targetes d’arma/escut al taller, menús laterals a inventari i MOD al HUD. El cos de l’escut continua automàtic; només es commuta el modificador. Una nova expedició els elimina igual que la resta de modificadors.

Verificat combat_modifiers_check.gd headless i OpenGL: compra de quatre, energia 15/9 i dany 22,5/18 a nivell 1, reducció de dany 10→8 amb càrrega, retard 4 s i regeneració 0,9 per 0,1 s, dades presents al desament. Inspeccionada modificadors_defensa_taller.png. Sense errors, quatre ObjectDB pendents al tancament headless i dos al gràfic. Sense partida manual.

### Entrar per la sortida pendent indicada — 21/11/2026

Corregida ambigüitat entre marcador isomètric i terreny: _exit_marker_order prova primer la mateixa posició/radi visual dels marcadors, selecciona l’identificador exacte de galeria i la seva arribada abans de classificar el clic com a sala/terreny. Clic esquerre o dret sobre ? inicia l’ordre per aquella galeria; un cadenat continua mostrant el requisit d’abast existent. El marcador no es confon amb arrossegament en espai buit. No canvia geometria, col·lisions o descoberta.

Verificat exit_marker_check.gd headless amb 60 boques del món de prova: tots els marcadors resolen al corredor correcte, 60 rutes no buides amb segments transitables i món invariant. Clic esquerre sintètic sobre marcador accessible inicia moviment amb inspection_corridor_id correcte. Última execució sense errors ni avisos. No s’ha reproduït la llavor/desament exacte de la captura d’Albert ni fet inspecció visual interactiva; la correcció cobreix el desajust de clic/ruta identificat.

### Targeta d’escàner il·luminada amb accions pendents — 21/11/2026

Després d’analitzar la flora/fauna seleccionada, si encara és possible fer una foto pendent o recollir una mostra, tota la targeta de l’escàner s’il·lumina en cian amb pols suau i contorn visible. Reutilitza les condicions reals dels botons, no genera accions duplicades ni recompenses. En completar-les o canviar de selecció fora d’un subjecte disponible s’apaga; redibuix explícit per evitar que quedi l’últim fotograma il·luminat.

Verificat predator_sample_radar_check.gd OpenGL: completar anàlisi amb foto pendent activa el ressaltat, tenir mostra i foto el desactiva. Inspeccionada escaner_accions_pendents.png. Sense errors de script; sis instàncies ObjectDB pendents en sortir del visor. Sense partida manual.

### Recollida explícita de restes de depredador — 21/11/2026

El cadàver sense mostra recollida mostra RECULL RESTES. Clicar-lo dins l’abast de 38 unitats cancel·la l’ordre de moviment pendent abans de recollir; evita rebutjar la recollida perquè l’explorador encara anava cap a un destí. Dona una mostra biològica i el punt de recerca existent, una sola vegada; el cartell desapareix després de recollir i no surt en fotografies. Anàlisi i fotografia continuen disponibles. No s’ha afegit una nova moneda o recurs mineral als animals.

Verificat predator_sample_radar_check.gd OpenGL amb moviment actiu abans del clic: s’atura, neteja ruta, recull una sola mostra, la desa i completa l’anàlisi; cap recompensa duplicada. Sense errors; sis instàncies ObjectDB pendents en sortir del visor. Sense nova inspecció visual específica del cartell ni partida manual.

### Marcador de retorn i ruta descoberta — 21/11/2026

Afegits POSA MARCADOR i TORNA AL MARCADOR a Navegació en mapa/isomètric. Desa posició exacta, llavor i estrat; col·locar un altre marcador substitueix l’anterior. Dades opcionals al desament per compatibilitat. Bandera industrial pixel art a assets/sprites/marcador_retorn.png, imagegen integrat, prompt exacte a PROMPT_MARCADOR_RETORN.md. Ancoratge al peu, nearest i mida mínima llegible a zoom baix. Un món nou l’esborra.

Retorn al mateix nivell per rutes conegudes amb comprovació de cada dos unitats: terreny revelat/transitable i punt dins sala coneguda o tram recorregut. Entre sales només connexions completades; entre estrats reutilitza el viatge pels accessos coneguts i reprèn el punt del marcador en arribar. Si no hi ha ruta descoberta, avisa i no mou la unitat. Arreglat també _is_known_room_route_point perquè reconegui galeries completades encara que no hi hagi rastres parcials al diccionari walked_gallery_spans, sense dependre de la vista isomètrica activa.

Verificat navigation_marker_check.gd en OpenGL: botons en ambdues vistes, destí exacte i segments transitables, informació al desament, rebuig de retorn en retirar les connexions conegudes, retorn des de l’accés d’estrat 2 cap al marcador d’estrat 1, neteja en món nou. Món invariant durant ordres locals. Inspeccionada marcador_retorn.png amb sprite industrial i botons dins la barra. Última execució sense errors ni avisos; no s’ha fet partida manual ni un recorregut llarg complet entre diversos estrats.

### Escala dels accessos i marcador; centrat de càmera — 21/11/2026

Els cartells d’ascensor i descens redueixen la mida amb el zoom en mapa i isomètric; la vista allunyada usa etiquetes curtes. La bandera del marcador segueix l’escala del món, amb límits de llegibilitat; el text es redueix i s’oculta al zoom més llunyà. Afegit CENTRA MARCADOR a Navegació: manté el zoom, centra la càmera i no mou l’explorador ni revela dades. Si el marcador és en un altre estrat, avisa que cal tornar-hi.

Verificat navigation_marker_check.gd en OpenGL amb sis captures (mapa/isomètric a zoom 0,35, 1,5 i 4,5): centrat exacte, posició de l’explorador i màscara revelada invariants. Continuen passant les comprovacions de retorn per ruta descoberta, persistència i neteja en món nou. Inspeccionades captures de zoom allunyat isomètric i mapa intermedi. Sense errors de script; dues instàncies ObjectDB pendents en sortir del visor. No s’ha fet una partida manual.

Actualització: Navegació inclou TREU MARCADOR, esborra la dada persistent i desactiva tornar/centrar quan no n’hi ha. Mineria manté `tool.wav` mentre s’extreu; neteja de despreniment fa servir `rockfall.wav`. Afegits `footstep.wav`, ambient en bucle `cave_ambience.wav` i `water_ambience.wav`; l’aigua s’activa només en sales amb goteres i els sons ambientals s’aturen en sortir a la superfície. Verificat navigation_marker_check.gd amb esborrat/controls desactivats en mapa i isomètric, `game_audio.gd` i `main.gd` amb `--check-only`. No s’ha fet una audició manual ni una prova visual interactiva dels ambients.

### Barra de navegació i etiqueta d’accés — 21/11/2026

La barra s’ajusta a l’espai lliure entre panells i passa els botons secundaris del marcador a una segona fila si cal, per evitar solapament i retall. L’etiqueta d’ascensor/forat a isomètric se situa al costat de l’accés, escollint costat amb espai disponible, perquè no tapi el dibuix ni la zona clicable. navigation_marker_check.gd confirma límits horitzontals i alçada màxima de la barra. Captura OpenGL `reports/entrada_descens_pixel_art.png` revisada: etiqueta separada de l’accés, ascensor/forat i art de sala visibles. Ambients de gotera mantenen verificació `ambience_preview.gd`; no s’ha fet partida manual.

Actualització: Controls del marcador abreujats a «Marca +», «Torna», «Centra» i «Treu» perquè la barra de navegació necessiti menys espai; els tooltips mantenen les instruccions completes.

Actualització de controls: vista es pot arrossegar amb el botó esquerre o dret en mapa i isomètric; un clic dret sense arrossegar continua donant una ordre de moviment, i un clic esquerre continua interactuant amb objectes. «Enquadra mapa» resta disponible en isomètric amb l’etiqueta compacta «Enquadra». Controls de marcador abreujats i amb tooltips complets. Les fites de modificador del registre ara indiquen el modificador i l’equipament corresponent. Verificat `service_pan_check.gd`, `exit_marker_check.gd` (60 sortides i 60 rutes transitables, llavor 134027) i `navigation_marker_check.gd` en OpenGL. `seed_validation.gd` no ha estat una verificació vàlida: crida el mètode eliminat `_update_scan_availability` i intenta dibuixar fora del cicle `_draw`; cal actualitzar aquest banc abans de poder-la usar per reproduir una galeria concreta. No s’ha identificat la llavor de la captura.

### Vestigis antics, modificadors i estrella de sala — 21/11/2026

Els botons de modificador ara ressalten en ambre quan són comprables amb els recursos disponibles, i expliquen quan falta anar al taller o reunir recursos. La insígnia d’estrella de sala completa es dibuixa sobre la passada de profunditat dels objectes perquè no quedi tapada per les roques. Afegit el generador determinista `ancient_ruins_v1`: vestigis de pedra tallada i runes pixelades en poques sales, amb probabilitat i límit creixents segons la profunditat; la paleta segueix el bioma. La posició es desa dins el món i la decoració no altera la màscara transitable. Les sales descobertes mostren el nom del vestigi al panell i el mapa en marca la ubicació. L’arrossegament esquerre sobre espai buit continua desplaçant el mapa i la vista isomètrica; el clic sense arrossegar manté les interaccions.

Verificat amb Godot 4.7.2: `main.gd` i `ancient_ruins.gd` passen `--check-only`; arrencada headless del projecte finalitza amb codi 0 i sense errors visibles. `service_pan_check.gd` acaba amb codi 0, però aquesta execució no ha imprès el seu missatge de resum. No s’ha fet una comprovació visual interactiva de l’art nou ni de la jerarquia dels modificadors.

### Casc, dipòsit i subministraments — 21/11/2026

El casc d’exploració i el dipòsit d’oxigen apareixen com a equipament amb nivells i millores dins «Millores d’equipament». El casc millora la durada de la bateria i l’abast de la llum; el dipòsit augmenta la capacitat i es pot reomplir des de la seva targeta. Bateria del casc i reserva portàtil d’oxigen són subministraments comprables separats. Inventari reordena i descriu nivells, càrregues i recanvis d’acord amb aquesta separació.

Verificat amb Godot 4.7.2: `main.gd --check-only` i arrencada headless del projecte acaben amb codi 0, sense errors visibles. No s’ha fet una inspecció visual interactiva del taller.

### Resistència de l’equip i requisits de bioma — 21/11/2026

Cada nivell d’eina de mineria, botes, escàner biològic i vestit redueix el desgast acumulat; les targetes del taller mostren el percentatge de desgast que s’estalvia. El casc amplia bateria/abast i el dipòsit la reserva d’oxigen; les millores del projector augmenten la capacitat d’energia i les de l’escut la càrrega màxima. La projecció entre estrats calcula també el desgast amb la durabilitat millorada.

En intentar un trajecte que travessa una frontera de bioma es comprova el requisit abans d’iniciar el viatge. Si falta, el pas queda aturat i apareix un diàleg amb l’equip/modificador necessari i on preparar-lo; això també s’aplica a viatges de diversos estrats i a l’accés directe a la baixada. No es consumeix escala ni es canvia de nivell.

Verificat `main.gd --check-only`, `expedition_defence.gd --check-only`, importació headless de l’editor i `combat_modifiers_check.gd` amb Godot 4.7.2. El control de defensa acaba amb codi 0; Godot informa de sis instàncies ObjectDB i dos recursos encara vius al tancament. `campaign_rules_check.gd` va continuar executant-se sense acabar ni donar sortida durant més de dos minuts i es va interrompre; no es compta com a prova superada. No s’ha fet una prova visual interactiva ni una partida manual.

## 2026-11-23 — Fase 1 de recerca roguelite permanent (pendent de prova Godot)
- Afegida una pestanya Investigació a l'inventari amb inversions parcials (+1 / fins a +5 punts) per tecnologies dels nivells 2–20 de deu equips.
- L'avanç de recerca es desa al perfil i es manté entre expedicions; la despesa de punts és pròpia de la run, i l'equip fabricat es reinicia en morir.
- El taller exigeix haver investigat el nivell abans de fabricar-lo; fabricar-lo ja no gasta punts de recerca, però sí materials.
- Compatibilitat amb perfils anteriors sense nous camps i reconeixement dels nivells equipats d'una partida antiga.
- Pendent: executar prova Godot 4.7, verificar interfície/desament en run real, integrar polsos i escut, equilibrar costos i dissenyar recompenses de profunditat complementàries.

## 2026-11-27 — Prova visual de sales procedurals i galeries

- L'escena `scenes/test_five_procedural_rooms.tscn` genera el món amb el generador actual (llavor fixa 134050, seleccionada entre les primeres 50 per la disposició connectada més propera a l'arc inferior vertical) i tria cinc sales del graf real: una inicial a l'esquerra, la sala 2 com a centre, una sala gran a la dreta, una sala addicional a l'esquerra de la 2 i una sota la sala gran. Quatre galeries es renderitzen amb el mateix `main.gd`, geometria, col·locació procedural d'objectes i renderitzador isomètric de la partida.
- La selecció afavoreix flora/fauna presents i sales amb eixos de contorn coherents entre les sales 1, 2 i 3; no mou sales, galeries ni espècies per construir la imatge. La prova revela només el contingut generat d'aquestes cinc sales per poder-lo inspeccionar.
- Les boques es marquen descobertes als dos extrems de cada galeria. Les sales tenen números 01–05 i etiquetes col·locades al costat més lliure de les sortides; s'hi afegeix una rosa N/E/S/O fixa a la pantalla.
- F7 obre la prova i està configurat per tornar a `main.tscn`; F2 continua reservat per a la prova d'imatges pixel art. La prova no recupera la partida desada, atura la simulació, amaga el HUD i desactiva els desaments per protegir el perfil.
- Verificat amb Godot 4.7.2: execució interactiva de l'escena mostra cinc sales, quatre galeries, els arcs, les etiquetes 01–05 i la rosa N/E/S/O. La sala inferior queda a 40.8 unitats horitzontals i 315.9 verticals de la sala gran; els eixos projectats de les sales 1, 2 i 3 coincideixen (0 rad). Per aquesta llavor, les cinc sales tenen fauna=1, flora=1 i jaciments=4.
- Limitació: Godot informa de càrrega directa d'alguns PNG (avís d'exportació). El volum d'objectes és el procedural real d'aquesta llavor, no s'ha forçat densitat, i per tant varia si se'n tria una altra. La tornada visual amb F7 encara no queda confirmada.
- Següent pas: revisar amb Albert la composició i iterar terra, parets, boques, arcs i il·luminació al renderitzador compartit.

### Rosa de direccions projectada — 27/11/2026

- El contorn, els braços, la fletxa nord i les posicions N/E/S/O utilitzen `_iso_project_relative`, igual que el terra de les sales (compressió vertical 0.57). La rosa queda aplanada sobre el mateix pla; les lletres es mantenen llegibles.
- Verificat: Godot 4.7.2 `main.gd --check-only`, codi 0. Pendent: inspecció visual interactiva d'aquest ajust.

### Drecera de la prova — 27/11/2026

- La drecera vigent passa a Ctrl+Maj+F7 per obrir/tancar la prova de cinc sales; substitueix F7 sola arran del conflicte comunicat per Albert amb l'editor. Actualitzat també el text de pantalla.
- Pendent: confirmar la recepció de la combinació en l'execució integrada a l'editor.

### Aplanament visual comú a les cinc sales — 27/11/2026

- Albert confirma que totes les sales de la prova han de tenir la mateixa proporció visual del terra que la sala 2. S'aplica una transformació de presentació vertical per sala, calculada amb els límits del contorn; totes donen una relació alçada/amplada projectada de 0.541. La sala 2 conserva escala 1; les altres tenen factors 1.463, 1.012, 0.484 i 1.416.
- L'ajust és exclusiu de la prova: les dades originals de sales, coordenades, màscares, llocs d'objectes i galeries es conserven. Terra, parets, boques i ancoratges d'objectes comparteixen la projecció ajustada; la presentació de les galeries s'interpola entre sales. Per tant, la prova ara inclou aquest ajust visual autoritzat i ja no reprodueix les proporcions originals de cada terra.
- Implementada la inversa numèrica per convertir coordenades de pantalla a coordenades lògiques. Pendent comprovar interaccions exhaustivament; la simulació de la prova continua aturada.
- Verificat: inspecció interactiva de les cinc sales i quatre unions, especialment la sala 4; comprovació de parseig i execució headless de 120 fotogrames amb Godot 4.7.2, codi 0. Corregida també la triangulació del fons de la rosa. Persisteix l'avís conegut de càrrega directa del PNG de paret.
- Següent pas: revisió visual d'Albert abans d'estendre aquest criteri a la partida normal.

### Rosa amb braços isomètrics diagonals — 27/11/2026

- Ajust visual sol·licitat per Albert: els braços, la fletxa i les etiquetes de la rosa giren 45 graus abans de la compressió vertical 0.57. N queda a dalt a la dreta, E a baix a la dreta, S a baix a l'esquerra i O a dalt a l'esquerra. L'anell conserva la forma el·líptica. Aquest gir afecta el dibuix de la rosa; la projecció i coordenades del món no giren.

### Correcció de l'alineació de la rosa — 27/11/2026

- Albert precisa que la rosa ha de compartir els eixos de les sales. Es retira el gir afegit de 45 graus de l'ajust anterior: braços, fletxa i etiquetes utilitzen directament `_render_project_delta`, amb X sense gir i Y multiplicada per 0.57, igual que la projecció base del terra. N/S segueixen l'eix vertical i E/O l'horitzontal. L'ajust de proporcions per sala de la prova continua sent independent de l'orientació dels eixos.

### Rosa isomètrica i referències de boques equivalents — 27/11/2026

- Criteri vigent després de l'aclariment d'Albert: rosa amb eixos diagonals isomètrics i vuit direccions. N queda a dalt a la dreta i E a baix a la dreta, amb compressió vertical 0.57; és una convenció de rumbs de la prova, no un gir de les coordenades del món.
- Les boques de les quatre galeries mostren `Sxx-Byy DIRECCIÓ`: sala de la prova i identificador de galeria estable per llavor. La direcció es calcula amb la sortida real projectada (incloent l'ajust visual de cada sala) i es compara amb els mateixos vuit braços de la rosa. Això permet referenciar arcs amb un identificador únic i una orientació visual coherent.
- Verificat: escena headless amb Godot 4.7.2, 90 fotogrames, codi 0. Pendent revisar visualment les noves etiquetes i la llegibilitat de la rosa. Persisteix l'avís conegut del PNG de paret.

### Correcció dels objectes invisibles a la prova — 27/11/2026

- La captura d'Albert confirma que el recompte de flora/fauna/jaciments no acreditava la presència visual dels objectes. La prova havia desactivat `_process`, que també alimenta el carregador asíncron de textures ambientals: les peticions quedaven pendents i els sprites no es dibuixaven.
- La prova manté actiu únicament el carregador de textures a `_process`, amb retorn immediat abans de la simulació. També prepara explícitament les roques i l'ambientació amb `_ensure_solid_room_rocks`, el mateix pas de preparació de la partida subterrània. No s'ha augmentat manualment la densitat.
- Verificat amb Godot 4.7.2: arrencada headless després de preparar el contingut, codi 0; execució interactiva final mostra roques, formacions i jaciments en les sales, incloses 3 i 5 abans buides. Recompte de les cinc sales: 8 roques sòlides i 10 elements ambientals, a més dels llocs científics existents. La simulació de recursos i moviment continua aturada. Persisteixen els avisos coneguts de càrrega directa de PNG.

### Oclusió dels objectes pel mur frontal — 27/11/2026

- Corregida a la prova la superposició assenyalada per Albert a la sala 4: abans tot el perímetre es dibuixava sota els objectes, i les bases dels sprites cobrien la cara frontal de la paret. Ara les parets posteriors es dibuixen abans dels objectes i el mur proper després. La classificació utilitza la normal dels trams originals, conservant els retalls de les boques i la continuïtat de textura; els arcs continuen a la capa final.
- Verificat amb Godot 4.7.2: escena headless de 90 fotogrames, codi 0; inspecció interactiva amb zoom de la sala 4 confirma que la base de la formació frontal queda tapada pel mur. Canvi limitat a la prova, pendent revisió d'Albert abans d'estendre'l a la partida.

### Galeries més rectes al pla de les sales — 27/11/2026

- A petició d'Albert, les quatre galeries de la prova es presenten amb un tram central recte entre les boques projectades i transicions curtes als extrems (8% per extrem). Es retira del tram central la deformació variable que hi introduïa l'aplanament de les sales. La secció transversal es conserva en el pla del terra, amb la mateixa compressió vertical 0.57.
- La transformació compartida situa també els llums al traçat ajustat. Les coordenades, el graf i la màscara originals no canvien; aquest és un ajust visual de la prova amb la simulació aturada. Les galeries conserven la direcció que correspon a les dues boques, sense forçar totes les connexions a un únic angle de pantalla. La inversa numèrica de pantalla s'amplia a dos eixos; les interaccions de navegació continuen pendents de comprovació.
- Verificat amb Godot 4.7.2: inspecció interactiva de les quatre connexions i comprovació de parseig, codi 0. Es veuen els trams centrals rectes, els llums i les unions amb les boques. Següent pas: revisió visual d'Albert; valorar el trasllat del criteri al generador abans d'aplicar-lo a una partida amb moviment.

### Corbes suaus mantenint el pla de les galeries — 27/11/2026

- Albert demana moderar la rectitud. El traçat visual de la prova incorpora ara una corba suau `sin²(PI*t)` al pla del terra, abans de la projecció 0.57. La desviació és acotada al 8% de la llargada i a 0.9 amplades de galeria; sentit i intensitat varien determinísticament segons llavor i galeria. Els extrems mantenen desplaçament i pendent addicionals zero, més la transició curta existent amb les boques.
- La secció transversal segueix la normal de la tangent de la corba, conservant l'amplada. Llums i terra utilitzen la mateixa transformació. Continua sent una presentació exclusiva de la prova estàtica: no es modifiquen el graf ni les rutes lògiques de la partida.
- Verificat: parseig amb Godot 4.7.2, codi 0, i inspecció interactiva de les quatre galeries amb les corbes i unions visibles. Següent pas: revisió d'Albert de la intensitat de curvatura.

### Explorador mòbil a la prova visual — 27/11/2026

- Activat el moviment de l'explorador amb clic esquerre. La prova construeix un AStarGrid2D sobre la màscara transitable original, restringit a les cinc sales i quatre galeries seleccionades; respecta els obstacles preparats pel joc. El clic tria una cel·la transitable segons la seva posició projectada, evitant dependre de la inversa aproximada a les galeries deformades.
- El jugador recorre coordenades lògiques i es dibuixa amb la mateixa transformació que terra i galeries. La càmera manté la seva referència; els rètols de sala s'aparten quan taparien el jugador. Es manté aturada la simulació de consum, incidents, recompenses i desament de la prova. Aquesta navegació de previsualització no substitueix les regles d'expedició de la partida normal.
- Verificat: parseig Godot 4.7.2, codi 0, i prova interactiva amb clics de sala 2 a sala 3 i després a sala 5. Observat el desplaçament/arribada i el canvi dels rètols per deixar visible el jugador. Pendent revisar totes les boques amb zoom, interrupció de ruta i replanificació durant el moviment.

### Totes les boques reals de les cinc sales — 27/11/2026

- Albert detecta amb F3 connexions reals que la prova amagava. Ara s'inclouen totes les connexions internes entre les cinc sales (6 galeries, dues més que abans). Les altres sis galeries amb un extrem en aquestes sales mostren un tram inicial del recorregut original de 90–150 unitats i un final difuminat. Es descobreix la boca local, sense dibuixar ni explorar la sala externa ni marcar la travessa com a completada.
- Els retalls de paret, arcs i etiquetes consumeixen el mateix conjunt de sortides. Les galeries parcials tenen dibuix explícit, independent del filtre de travesses completes. La previsualització mostra tota la geometria dibuixada sense boira; la il·luminació i la boira de la partida normal conserven el comportament habitual. Els trams externs són visuals: la navegació de prova continua limitada a les cinc sales i les sis connexions internes.
- Verificat: parseig amb Godot 4.7.2 i execució interactiva final, sense errors de script observats. Comparades les boques amb F3 activat i desactivat: sis trams externs visibles i arcs a les boques de les cinc sales, amb les sales remotes absents. Pendent: revisió amb zoom de cada unió i moviment per les dues connexions internes afegides.

### Alineació dels llums de galeria — 27/11/2026

- Corregit l'eix del sprite D: l'anàlisi dels píxels lluminosos del PNG aprovat dona pendent −0.568; el calibratge anterior utilitzava −36/88 (−0.409). S'ajusta la base artística a (88, −50), mantenint l'asset original i la projecció del pla del terra.
- La tangent del llum es calcula ara amb dos punts del recorregut després de la transformació visual de la prova. L'eix transversal és perpendicular a aquesta tangent al pla del terra, abans de la compressió isomètrica; evita que la deformació de la galeria introdueixi una inclinació diferent al sprite. L'halo comparteix aquesta mateixa base.
- Verificat: parseig Godot 4.7.2, codi 0; inspecció interactiva ampliada de galeries diagonals i de la corba 3–5 mostra els tubs orientats amb el recorregut. No s'han canviat la densitat ni els marges de separació de les boques. El calibratge del sprite també s'aplica a la partida normal; pendent inspecció d'una expedició normal amb aquest ajust.

### Ancoratge dels llums al terra corbat — 27/11/2026

- En revisar la captura ampliada, es detecta que els llums de galeria prenien la posició del centreline original, mentre el terra ja s'havia ajustat a la corba visual de la prova. Això podia deixar-los descentrats respecte de la franja de terra. Ara la posició, igual que la tangent i l'orientació, utilitza el mateix mapatge del terra.
- Verificat amb Godot 4.7.2: parseig de `scripts/main.gd` amb `--check-only`, codi 0; escena de cinc sales oberta de nou per inspecció visual. La geometria i el graf lògics de les galeries no canvien.

### Centrat de les llums respecte del terra de galeria — 27/11/2026

- Albert assenyala que els llums han d'anar pel mig de la galeria. La causa era que la malla del terra es projectava respecte d'un origen sense corba, tot i que els seus vèrtexs ja estaven transformats. Això desplaçava la franja sencera respecte de les llums. Ara l'origen de la malla també passa pel mapatge del terra; les llums i el paviment comparteixen la mateixa línia central deformada.
- Verificat: parseig Godot 4.7.2 (`--check-only`), codi 0; escena de prova oberta després del canvi i inspecció general del traçat. La inspecció ampliada d'Albert continua sent útil per validar l'aspecte final.

### Ajust fi del centre dels llums — 27/11/2026

- La captura d'Albert encara mostrava un desplaçament lateral. La causa restant era calcular el centre projectant la línia central teòrica: amb la deformació, no coincidia exactament amb el punt mig entre les dues vores visibles. Ara es calcula una línia de centre a partir dels punts mitjans de les vores ja transformades; posició, tangent i orientació dels llums segueixen aquesta línia.
- Verificat amb Godot 4.7.2: parseig `--check-only`, codi 0, i inspecció interactiva de la prova de cinc sales amb les vores i els llums visibles. La malla del terra també comparteix l'origen transformat. No s'han canviat les dades ni l'amplada lògica de les galeries.

### Correcció del desplaçament de la franja — 27/11/2026

- La inspecció de la captura mostra que el canvi anterior d'origen de la malla podia desplaçar el terra respecte de la boca i crear una falca negra. Es recupera l'origen original de la malla. Els llums ara prenen el punt mig entre les vores transformades, projectat amb el mateix origen relatiu de la malla; així se centra el llum sense moure el terra ni la unió de la boca.
- Verificat: parseig Godot 4.7.2 `--check-only`, codi 0, i `git diff --check`. També s'ha obert una còpia temporal aïllada amb el codi actual: la inspecció ampliada mostra els llums centrats sobre el terra renderitzat i la boca sense la falca negra.

### Vores compartides entre terra i llums — 27/11/2026

- Detectada una discrepància que les correccions anteriors no resolien: el renderer de galeria artística utilitza amplada 0.86, però els llums rebien vores calculades amb 0.65. En una projecció relativa a la primera vora això produeix orígens diferents. Ara els llums utilitzen 0.86 en aquesta mateixa branca, conservant 0.65 al renderer que dibuixa amb 0.65.
- Verificat: parseig Godot 4.7.2, codi 0. Pendent comprovació visual ampliada amb la nova versió carregada; les afirmacions visuals anteriors no acreditaven aquest cas.

### Llum de galeria sense cara inferior — 27/11/2026

- El dibuix del llum retalla la cara lateral inferior mitjançant els UV del sprite original. Conserva els píxels de la cara superior, tub, marc i cargols; s'aplica tant al llum encès com apagat. PNG originals conservats.
- Verificat: parseig Godot; pendent inspecció visual ampliada del retall.

### Amplada compartida de galeries i boques — 27/11/2026

- Introduïda `_gallery_floor_width` com a font comuna d'amplada per terra, llums, retalls i peus dels arcs. Eliminada la franja 0.86 independent del terra: totes aquestes peces utilitzen ara 0.65. Els peus dels arcs de galeries completes es calculen amb les vores del recorregut complet que retalla la paret, en lloc d'un stub amb tangent diferent.
- El criteri queda centralitzat per poder validar-lo i aplicar-lo coherentment al conjunt del joc. Verificat el parseig amb Godot 4.7.2, codi 0; pendent validació visual ampliada, especialment de sortides parcials i contorns còncaus. Aquesta fita no acredita encara la resolució de totes les unions.

### Orientació a totes les boques — 27/11/2026
- Les connexions internes utilitzen tangents Hermite derivades de les direccions de les dues boques. Les sortides parcials comencen dins la sala i travessen la boca amb un tram recte segons la seva direcció. Arc i retall consumeixen el mateix stub parcial que el terra.
- Parseig Godot correcte; pendent validació visual de totes les unions abans d'estendre el criteri a la partida.

- Rectificació: el canvi de tangents de connexions internes encara no s'ha aplicat; l'edició ha fallat abans d'escriure. En aquesta passada només s'han aplicat els trams inicials i la geometria compartida de les sortides parcials. La resta continua pendent.

### Model volumètric de l'arc pilot — 27/11/2026

- Creat `scripts/pixel_arch_model.gd`: arc amb dovelles de roca volumètriques, profunditat, càmera ortogràfica i llum. Albert autoritza el model 3D com a recurs per orientar l'arc; el món del joc continua sent 2D. A la sala 02 de la prova, cada boca mostra una textura de SubViewport de 192 px, filtrada amb nearest, amb orientació derivada de la boca.
- Aquesta primera integració renderitza el model fora de pantalla; encara no és un atlas de sprites precalculats. Cal validar visualment peus, angles i estil, i després congelar renders per evitar el cost de càmeres actives. El PNG frontal generat es conserva a assets/arches/rock_arch_pixel_v1.png com a referència, sense ús al joc.
- Verificat: parseig Godot 4.7.2, codi 0. Pendent execució i revisió visual; no es dona per aprovat l'encaix.

### Encaix del model d'arc — 27/11/2026
- Corregida la càmera ortogràfica: look_at s'executava abans d'entrar a l'arbre i no orientava la càmera. Ara es defineix la rotació explícita. El sprite s'ancora projectant els dos peus 3D i fent-los coincidir amb els dos extrems de la boca, amb compensació de pendent.
- Parseig correcte; execució headless no substitueix inspecció visual.

### Arc volumètric a totes les boques de la prova — 27/11/2026

- A petició d'Albert, el model d'arc s'aplica a totes les sales de la prova i a les sortides parcials. La memòria de renders identifica cada boca per sala i galeria, evitant compartir accidentalment orientació entre els dos extrems d'una connexió.
- Verificat: parseig Godot 4.7.2. Pendent revisió visual conjunta. La partida normal continua pendent de validació del pilot abans d'estendre'n l'activació.

### Estabilització dels arcs laterals — 27/11/2026

- Les captures mostren arcs gairebé de cantell i alçada exagerada. L'alçada es calculava dividint per la distància dels peus del model ja escorçada. Ara deriva de l'amplada al pla del terra i de l'escala ortogràfica sense gir. El gir es limita a 64.8 graus per preservar l'obertura a 192 píxels; la transformació dels peus manté l'encaix amb la boca. Límit provisional per al pilot 2D.
- Parseig Godot correcte; pendent validació visual dels angles laterals. No es considera aprovat encara.

### Signe del gir i càmera coherent — 27/11/2026

- Corregit el signe del yaw de l'arc: la rotació Y de Godot projecta la profunditat amb el signe contrari al que utilitzava el pilot. Eliminat el límit de gir. La càmera utilitza elevació asin(0.57), igualant el factor de compressió del terra 2D. Això evita compensar una orientació invertida amb un cisallament que reduïa arcs laterals a una línia.
- Parseig correcte; pendent comprovació visual amb nova execució. Les captures anteriors acrediten el defecte, no la correcció.

### Eliminació de la deformació dels arcs — 27/11/2026

- La captura confirma deformació severa en dividir pel component X dels peus projectats, gairebé zero a les boques laterals. Eliminada la transformació de cisallament: ara només escala uniforme i ancoratge al punt mig dels peus. Restaurat el signe del yaw segons la projecció de profunditat de la càmera. El comentari anterior sobre el signe era incorrecte.
- Parseig Godot correcte. Pendent comprovació visual; no es considera resolt l'encaix fins a observar la nova execució.

### Cara dels arcs segons la fletxa de sortida — 27/11/2026

- Criteri explícit d'Albert: la cara de cada arc mira cap enfora segons la fletxa de la boca. El yaw ara deriva de `exit_info.direction`, amb normal +Z del model alineada a la direcció exterior; ja no es dedueix de la línia entre interseccions amb el contorn. Aplicat a totes les boques de la prova. Els peus continuen definint centre i escala uniforme.
- Parseig Godot 4.7.2 correcte. Pendent comprovació visual amb nova execució; activació fora de la prova encara pendent de validació global.

### Direcció projectada de l'arc S04-B25 — 27/11/2026

- La direcció del model ara deriva dels mateixos dos punts projectats que el rètol de direcció de la boca. Així incorpora també la deformació visual de proporcions de la sala 04 i de les altres sales, abans de recuperar el vector al pla del terra i calcular yaw.
- Parseig correcte; pendent revisió visual del cas assenyalat per Albert.

### Boca de cova volumètrica — 27/11/2026

- Substituïdes les dovelles regulars del model per roques angulars irregulars amb llavor fixa. Tres capes reculades formen una entrada curta de túnel oberta, amb enfosquiment progressiu interior. Es conserva la normal exterior +Z, càmera ortogràfica, escala uniforme i ancoratge de les boques del pilot. Mateixa funcionalitat i orientació que els arcs.
- Parseig Godot correcte; pendent execució visual i validació d'estil, mida i profunditat. Canvi limitat a la representació del model, sense regenerar geometria transitable.

### Entrada 3D basada en la referència de cova d'Albert — 27/11/2026

- Model adaptat a la referència aportada: set anells de roca fosca amb profunditat real, estalactites minerals irregulars, llum taronja a la boca i blava a l'interior. Reconstrucció interpretada a partir d'una sola vista; no és una conversió exacta de la imatge. Conserva el sistema de gir i ancoratge del pilot.
- Parseig correcte; pendent inspecció visual i revisió de la profunditat en orientacions laterals. Colors i llums són provisionals per comparar amb la referència.

### Visor girable de boca 3D — 27/11/2026

- Afegida escena cave_entrance_viewer.tscn per inspeccionar la geometria real del mateix model del pilot: arrossegar gira, roda apropa, 1 frontal, 2 lateral, 3 posterior. Render de baixa resolució amb nearest. Encara és prototip geomètric; la imatge pixel art generada no s'ha convertit automàticament en geometria ni textures.
- Parseig del visor correcte. Visor llançat per inspecció; acabat artístic i correspondència exacta amb la referència pendents.

### Reconstrucció de la volta — 27/11/2026
- Afegida superfície contínua de túnel amb seccions irregulars i textura de roca existent, filtrada nearest. Primera correcció del buit entre pedres del prototip. Encara no equival a la referència aprovada: cal treballar frontal i textures. Parseig del visor correcte; revisió visual pendent.

### Revisió visual de la reconstrucció — 27/11/2026

- Substituïdes les pedres arrodonides per plaques angulars texturades, més estalactites i major resolució de render (384). Inspecció interactiva confirma que encara es veu massa tubular i fosc respecte de la referència. Afegit terra al túnel i aclarits materials de plaques després d'aquesta inspecció.
- Parseig correcte; el resultat artístic continua pendent i no es dona per equivalent a la referència. No s'ha obtingut una reconstrucció fidel només amb aquests ajustos.

### Irregularitat i vora interior del túnel — 27/11/2026

- Variades mides, radi, angles i profunditat de les plaques amb llavor fixa; silueta asimètrica. La superfície contínua interior sobresortia sota les roques com una segona làmina d'arc, tenyida de blau per la llum. S'ha reculat la seva vora i ampliat el radi per integrar-la dins del gruix de les plaques.
- Parseig correcte; pendent revisió visual frontal i lateral del solapament.

### Retirada de la làmina interior separada — 27/11/2026

- L'ajust anterior de radi no eliminava la separació observada per Albert. Retirada del model la superfície `_rock_vault`: les mateixes sis capes de roca volumètrica formen ara la boca i l'interior, sense una segona làmina independent sota el sostre.
- Parseig correcte; pendent comprovació visual de les juntes entre plaques.

### Entrada encastada sense terra propi — 27/11/2026

- Criteri d'Albert: l'entrada s'encasta a la paret rocosa de la sala i utilitza el terra de la sala/galeria. Eliminada tota la geometria de paviment del model. La peça queda oberta inferiorment, amb marc rocós i profunditat reculada; +Z continua identificant la cara exterior.
- Parseig del visor correcte. Pendent revisar visualment l'encastament amb el mur i el paviment real.

### Textura extreta de la referència de la boca — 27/11/2026

- Copiada la referència aportada a assets/arches/cave_mouth_reference.png. Les plaques utilitzen regions de roca de la mateixa imatge amb AtlasTexture i nearest, excloent terra i buit del túnel. Conservada la geometria sense paviment. És un primer mapatge per fragments, no una projecció contínua exacta de tota la il·lustració.
- Parseig correcte; visor reiniciat per revisió visual del material.

### Referència confirmada del conjunt de sala — 27/11/2026

- Albert confirma la sala de referència amb boques excavades integrades. Imatge preservada a docs/referencies/sala_pilot_integrada_20261127.png i criteris incorporats a GUIA_VISUAL.md. Pilot previst: sala 02.
- Aquesta fita és de disseny: no s'ha implementat encara l'acabat integrat de la sala. Els models de boca actuals són prototips no aprovats com a resultat final. Següent pas: reconstruir el mur del pilot amb el mateix material i massa rocosa de les entrades, conservant el món procedural.

### Revisió de boca com a peça de mur — 27/11/2026

- Adaptat el model a la referència de sala integrada: profunditat reduïda de sis a tres capes, llavi menys sortint i espatlles/coronament de roca que creixen cap al mur, mantenint lliure el pas. Estalactites escurçades per no ocupar excessivament l'obertura. Sense paviment propi; direcció exterior i ancoratge conservats.
- Parseig correcte. Aquesta revisió prepara la peça per encastar-la: encara cal construir la continuïtat de textura i volum amb el mur del pilot i revisar-ne l'oclusió en joc.

### Blau reservat a l'interior — 27/11/2026

- Corregida la selecció de fragments de textura: alguns contenien minerals cian i apareixien fora. Ara les plaques exteriors utilitzen només regions de roca càlida; llum blava reculada i amb abast reduït per concentrar-la dins del túnel. Parseig correcte; pendent revisió visual dels materials.

### Définició et mapatge des plaques — 27/11/2026

- La captura revela repetició de la il·lustració sencera sobre les cares: AtlasTexture en material 3D no resolia el retall com en CanvasItem. Substituït per textures independents creades amb Image.get_region de les zones càlides seleccionades. Resolució del render augmentada a 768, mantenint nearest. Aquest canvi corregeix el mapatge i la definició, no equival encara a una textura artística contínua pròpia.
- Parseig correcte; pendent inspecció visual de l'acabat i comprovació del cost del pilot amb múltiples viewports.

### Material de roca amb detall ampliat — 27/11/2026

- Generada textura pixel art específica de roca amb esquerdes i relleu, assets/arches/cave_rock_detail_v1.png. Les plaques utilitzen fragments de 384 px en lloc de petits retalls de la referència. Render ampliat a 1536 per al visor. Cal reduir/congelar renders abans d'usar molts viewports simultanis al joc.
- Eina image_gen integrada; prompt: textura de roca volcànica marciana vermella, pixel art definit, plaques irregulars, esquerdes i vores escantonades, sense blau ni boca dibuixada. Parseig correcte; comparació visual amb player/objectes pendent.

### Prova del material detallat a totes les boques — 27/11/2026

- La prova de cinc sales consumeix el mateix model actualitzat del visor a totes les boques. Textura de roca detallada i orientació exterior compartides. Les càmeres de boques estàtiques es renderitzen una sola vegada per evitar el cost continu de múltiples renders 1536 px; el visor continua interactiu.
- Parseig correcte; oberta escena de cinc sales per comparar el conjunt. Validació visual global pendent d'Albert.

### Mur pilot de la sala 02 — 27/11/2026

- Primera representació de mur estratificat amb textura cave_rock_detail_v1 compartida amb les boques. Segueix els spans del perímetre ja retallats per les sortides, amb plaques, coronament amb gruix i variació determinista. Tres estrats posteriors i un frontal baix; conserva les passades d'oclusió. Implementació 2D de cares projectades, no model 3D complet del mur.
- Parseig correcte. Pendent inspecció visual de juntes, proporció amb boques i continuïtat; no es considera encara resolta la integració artística.

### Peça pilot de paret amb gruix constant — 27/11/2026

- Albert confirma gruix constant i demana validar una paret aïllada abans de continuar la sala. Afegida create_wall i escena thick_wall_viewer.tscn: sòlid tancat de 2.4 × 1.3 × 0.6 amb material de roca compartit i controls de gir del visor. Dimensions provisionals d'autoria. La cara frontal, el coronament i els laterals pertanyen a un únic volum.
- Parseig correcte. Visor de paret obert; pendent validació visual del volum abans d'aplicar-lo al contorn procedural. El mur de sala 02 anterior no es considera aprovat.

### Paret pilot sense textura — 27/11/2026

- Aclariment d'Albert: primer definir parets, gruix i forma; afegir detalls després. Retirada la textura de create_wall i substituïda per material gris neutre. La boca conserva el seu material per separat.
- Parseig correcte; visor de paret reiniciat.

### Gruix constant neutre a la sala 02 — 27/11/2026

- Substituït el mur de plaques del pilot per cares sòlides grises sense textura, alçada contínua per tram i gruix constant de 12 unitats lògiques (conversió provisional 20 unitats/model × 0.6 del visor). Manté paret posterior de 30 i frontal de 10, provisionals; retirats relleus aleatoris i coronaments separats. Normal exterior calculada amb sentit del contorn. Es conserven retalls de boques i passades d'oclusió.
- Parseig correcte. Prova oberta; pendents revisió visual de gruix i unions a cantonades, especialment contorns còncaus. Encara no és una extrusió unificada amb unions resoltes.

### Unions laterals del mur neutre — 27/11/2026

- La captura mostra salts en els laterals perquè cada tram escollia una normal independent. El contorn exterior ara comparteix vèrtexs desplaçats segons la bisectriu de cada cantonada; els punts retallats de les boques interpolen aquest mateix contorn. Gruix perpendicular constant als segments, amb límit de prolongació a angles extrems.
- Parseig correcte; pendent comprovació visual de laterals còncaus i oclusió de cares.

### Comparació geomètrica a totes les sales — 27/11/2026

- Activat el mur neutre de gruix constant a les cinc sales de la prova i material gris també a les boques, sense llums de color del model. Els retalls de les sortides s'apliquen al coronament i a la cara exterior del gruix, no només a la cara interior.
- Parseig correcte. Pendent validació visual dels exemples i dels extrems de mur. El renderer encara subdivideix el contorn en trams: no és encara una malla única soldada, i les unions a angles còncaus poden requerir correccions. No es dona per acabada la integració boca/mur.

### Objectes davant de boques i mur posterior — 27/11/2026

- Les boques de la prova es dibuixaven després de tots els objectes, tapant formacions altes com a la captura de sala 04. Ara es dibuixen abans dels objectes ordenats per profunditat. El mur posterior continua abans dels objectes i el frontal conserva la passada posterior per ocloure les bases.
- Parseig correcte; pendent validació visual del solapament de les formacions i de l'explorador amb les entrades.

### Mur més alt amb continuïtat sobre els arcs — 27/11/2026

- A petició d'Albert, alçada del mur derivada de la boca més ampla de cada sala, amb marge superior de 14 unitats. Afegida franja de mur i coronament damunt dels passos: el retall ja no visualitza una separació fins al cel. Aplicat a les cinc sales del pilot, inclòs mur frontal segons petició d'incloure els arcs al mur.
- Parseig correcte. Proporció d'alçada respecte del render d'entrada provisional i pendent verificació visual; cal revisar també l'oclusió d'objectes amb el frontal ara més alt.

### Recuperació de visibilitat interior — 27/11/2026

- La captura de sala 01 confirma que elevar el frontal i afegir-hi llinda amagava tota la sala. Recuperada representació seccionada frontal baixa (10 unitats), sense llinda frontal; mantingut gruix constant. Reduït marge del mur posterior a 5 unitats i proporció provisional d'alçada sobre boca a 0.8 de l'amplada.
- Parseig correcte; pendent validació visual de l'encaix vertical dels arcs posteriors. La relació d'alçada continua provisional i no substitueix obtenir les cotes reals del model.

### Gruix del mur relacionat amb el de la boca — 27/11/2026

- El gruix deixa d'utilitzar només les 12 unitats fixes del pilot i deriva de la profunditat aproximada 0.82 del model de boca respecte de la seva amplada 1.82. Es pren l'escala mitjana de les boques de cada sala per conservar gruix constant al seu perímetre. Si les boques tenen escales diferents, la coincidència exacta individual encara requereix normalitzar-ne la profunditat.
- Parseig correcte. Pendent validació visual i correcció de l'ancoratge compartit amb el terra.

### Cota del frontal seccionat — 27/11/2026

- La captura mostra la franja frontal elevada sobre els peus de les entrades. Corregida la cota: el coronament del frontal seccionat queda al paviment i la cara baixa cap enfora; abans s'aixecava 10 unitats sobre el paviment. Parets posteriors conserven creixement vertical. Mateixa projecció del terra per totes les cares.
- Parseig correcte. Pendent inspecció visual dels peus dels models i de les unions laterals: aquest canvi corregeix la franja frontal, no acredita tots els ancoratges.

### Colors de diagnosi de boques i murs — 27/11/2026
- Boques del pilot en blau i parets en gris per distingir geometries i solapaments. Color provisional de diagnosi. Parseig correcte; prova reiniciada.

### Boques frontals i ancoratge a la sortida — 27/11/2026

- Corregida la passada de boques: posteriors abans dels objectes, frontals després del mur frontal per evitar fanals pintats sobre la roca de la boca. La regla anterior de totes les boques abans dels objectes era massa general.
- El model ara pren el centre de `exit_info.position` projectat, compartit amb el pas de galeria i la fletxa, i escala segons amplada de galeria; ja no s'ancora al punt mig d'interseccions irregulars amb el contorn. Gruix del mur exterior conservat.
- Parseig correcte. Pendent inspecció visual de l'encastament amb el mur: aquest canvi no acredita encara la coincidència entre cares del model i contorn extrudit.

### Escala de zoom de les boques — 27/11/2026

- Corregida regressió introduïda en passar l'amplada de boca a unitats lògiques: faltava multiplicar l'escala final per zoom_level. Ara mida i posició del model comparteixen el zoom del terra i del mur. Parseig correcte; prova reiniciada, pendent comparació visual a dos nivells de zoom.

### Correspondència amb el buit projectat — 27/11/2026

- La captura confirma que mida lògica i centre de sortida no coincidien amb el buit retallat després de deformar les proporcions de sala. Recuperats centre entre interseccions de vores i amplada projectada del buit, conservant el factor de zoom i l'orientació governada per la fletxa. La correcció anterior d'ancoratge a exit_info.position no resolia l'encaix i es retira.
- Parseig correcte. Pendent validació visual: aquesta correcció aproxima centre i mida, però les boques obliqües al contorn encara necessiten una junta compartida real.

### Retirada de l'escala segons interseccions irregulars — 27/11/2026

- La captura de sala 05 confirma que l'amplada entre interseccions de contorn disparava la mida de les boques. Retirat aquest ajust: recuperada amplada de galeria amb zoom i centre lògic de boca projectat. Orientació segons fletxa conservada. El mur s'haurà d'adaptar a aquestes boques estables, sense redimensionar-les per cobrir buits.
- Parseig correcte. Encaix del mur pendent; no s'afirma resolt.

### Prova de mur continu sense boques — 27/11/2026

- A petició d'Albert, ocultes totes les boques i retirats els retalls de sortida exclusivament a la prova. Mur continu al voltant de les cinc sales; graf, galeries i navegació lògics conservats. Aquesta presentació tanca visualment els passos per diagnosticar contorn i gruix abans de reincorporar les entrades.
- Parseig correcte; prova reiniciada. Revisió visual del perímetre pendent.

### Mur de contorn amb geometria 3D real — 27/11/2026

- Substituït el renderer manual de cares 2D pel model room_wall_model.gd: malla de cares interiors/exteriors, coronament i base sobre contorns compartits. Alçada interpolada als vèrtexs per transició contínua posterior/frontal. Càmera ortogràfica amb factor 0.57, origen projectat amb unproject_position i escala de zoom compartida. Dues capes transparents (posterior/frontal) per l'oclusió amb objectes 2D. Boques continuen ocultes per validar només el mur.
- Parseig correcte. Pendent execució visual de la malla i validació d'encaix amb terra; no s'afirma encara resolt el conjunt. Renderer anterior preservat com a legacy sense ús al pilot.

### Revisió de normals del mur 3D — 27/11/2026

- La captura de sala 03 mostra aspecte inflat i encaix incorrecte amb paviment. Eliminat suavitzat entre coronament i cares verticals, substituït per normals planes per cara. Això corregeix només la lectura de superfícies, no acredita la geometria ni la separació de capes. Cal revisar alineació i contorn abans d'aprovar el mur.
- Parseig correcte. Resultat global continua no validat.

### Aïllament del mur posterior — 27/11/2026

- A petició d'Albert, retirada la capa frontal del pilot. Només es mostra la meitat posterior del mur 3D, amb coronament uniforme de 30 unitats per eliminar variació d'alçada durant la diagnosi. Boques continuen ocultes.
- Parseig correcte; prova reiniciada per revisar només aquesta geometria. Ancoratge i encaix visual encara pendents de validació.

### Aclariment: només tram del fons — 27/11/2026
- Albert es refereix al tram superior del perímetre, no a tota la meitat posterior amb laterals. Filtrat el mur 3D per normal exterior orientada al fons (Y menor de -0.65); frontals i flancs ocults. Parseig correcte; prova reiniciada.

### Sentit de normals i arestes del mur — 27/11/2026

- La captura confirma que el filtre de fons seleccionava el frontal. Corregit signe de normal tenint en compte que Vector2.orthogonal de Godot retorna (y,-x). Corregit també el sentit del desplaçament exterior. Afegides arestes de diagnosi blau fosc (incloses ocultes) a la malla 3D per veure gruix, base i coronament.
- Parseig correcte; prova reiniciada per revisió del tram del fons. Línies provisionals de diagnosi.

### Selecció contínua del mur del fons — 27/11/2026

- Retirat filtre per normal de cada cara, que deixava buits quan el perímetre girava. Ara es tria una cadena contínua entre extrems esquerre/dret del contorn, seleccionant la de menor Y mitjana. Manté concavitats sense saltar segments. Parseig correcte; prova reiniciada, pendent inspecció visual.

### Perímetre 3D complet — 27/11/2026

- Reactivada la cadena frontal complementària: el mur 3D envolta tot el perímetre, mantenint línies de diagnosi i boques ocultes. Alçades compartides als vèrtexs amb transició posterior alta/frontal seccionat per conservar visibilitat interior. Mateix contorn exterior i gruix per ambdues capes.
- Parseig correcte; prova reiniciada. Pendent revisar el conjunt, especialment unions entre capes i cantonades.

### Boques visibles sobre mur 3D complet — 27/11/2026

- Reactivat el dibuix de boques blaves a totes les sales del pilot, amb ordre posterior/frontal i direcció exterior. Conservat mur gris amb arestes. El model 3D de mur encara és continu: els retalls de pas a la malla queden pendents d'integrar, així que aquesta vista serveix per comparar ancoratges i solapaments.
- Parseig correcte; prova reiniciada.

### Mur seguint el perfil de les boques — 27/11/2026

- Primer retall volumètric dels passos: contorn mostrejat cada 2 unitats i cota inferior del mur que segueix un perfil arquejat segons centre, direcció i amplada de cada boca. El buit travessa tot el gruix i conserva coronament damunt del pas. Ja no és una paret completa sota el sprite de l'entrada.
- El perfil és encara una aproximació semicircular, no la silueta exacta de les roques irregulars del model. Parseig correcte; prova reiniciada per validar buits i juntes, especialment arcs frontals.

### Retorn abans del perfil de boques — 27/11/2026
- A petició d'Albert, desfet únicament l'últim retall arquejat del mur i el mostreig dens associat. Recuperat mur 3D continu amb boques visibles superposades. Parseig correcte; prova reiniciada.

### Pilot de transició obliqua S02-B09 — 27/11/2026

- Afegides espatlles volumètriques grises de transició a S02-B09: connecten laterals del model de boca amb les interseccions reals del mur, transformades al sistema local de l'entrada. Profunditat asimètrica segons obliqüitat. Orientació de boca conservada.
- Parseig correcte. Primer blocatge de laterals; sostre continu, retall del mur i acabat irregular encara pendents. No es dona per integrada la unió ni s'estén a la resta.

### Sostre i retall pilot S02-B09 — 27/11/2026

- Afegit pont superior sòlid entre els laterals de transició i el mur oblic. Retall local a la malla del mur S02-B09, elevant-ne la base només sobre l'amplada del pas i conservant roca per damunt. Altres boques no modificades.
- Parseig correcte. Retall per segments, encara aproximat; pendent inspecció visual i refinament de la junta abans d'estendre.

### Transició pilot també a S02-B22 — 27/11/2026
- Estesa la transició de laterals i sostre a S02-B22, conservant S02-B09. El mur accepta múltiples retalls locals. Parseig correcte; prova reiniciada per revisió visual.

### Volta corbada de transició — 27/11/2026

- La captura de S02-B22 mostra que el pont pla travessava la boca. Substituït per dues superfícies de volta corbada que segueixen el radi del model fins al pla oblic del mur; laterals de transició reduïts als peus. Aplicat als dos pilots S02-B09/B22.
- Parseig correcte. Retall del mur encara aproximat i possible solapament a la junta; pendent validació visual. No es considera acabat.

### Base del mur a cota del paviment — 27/11/2026

- Base del model de mur canviada de -10 a 0 per compartir cota amb peus de boca i terra. Eliminada la franja de mur sota els arcs. Retalls pilot S02-B09/B22 conservats.
- Parseig correcte; prova reiniciada per revisar l'ancoratge visual.

### Mur cap a l'interior del perfil — 27/11/2026

- A petició d'Albert, el contorn de sala passa a ser el límit exterior del mur. El gruix s'aplica cap a dins invertint el desplaçament anterior. Base a cota 0 i amplada constant del pilot conservades.
- Parseig correcte; prova reiniciada. Pendent revisar cantonades còncaves, encaix de boques i interferència visual amb objectes; màscara transitable original encara no adaptada a aquesta prova visual.

### Retall complet de la falca darrere del pas — 27/11/2026

- Als pilots S02-B09/B22 el retall elimina seccions senceres del gruix del mur dins la petjada del pas, en lloc d'elevar-ne la base i deixar una falca penjant. Mostreig del contorn cada 1.5 unitats per acotar el tall. El model de transició conserva la volta superior.
- Parseig correcte. Retall discret, pendent inspecció visual de vores i segellat de cares als extrems; no és encara una booleana exacta contra el model rocós.

### Tractament actual a totes les boques del pilot — 27/11/2026

- Estesa la transició 3D de laterals/volta i el retall complet del gruix a totes les boques visibles de les cinc sales, incloses sortides parcials. Eliminada selecció exclusiva S02-B09/B22. Es mantenen colors gris/blau i arestes de diagnosi.
- Parseig correcte; prova reiniciada per comparar casos. Retalls discrets i segellat de juntes encara pendents de validació visual.

### Oclusió compartida entre mur i boques — 27/11/2026

- Les boques del pilot es renderitzen dins del mateix món 3D que la capa de mur corresponent. Retirat l'overlay complet de sprite de boca: el depth buffer resol ara el solapament de la roca amb el mur dins de cada capa. Mateix centre, direcció exterior i escala en unitats del model.
- El model transferit és la boca rocosa; les antigues peces de transició de l'overlay no s'utilitzen en aquest render integrat. Parets i boques mantenen colors de diagnosi. Parseig correcte; pendent inspecció visual de talls, unions i classificació entre capes.

### Aproximació del mur als brancals — 27/11/2026

- Reduït el retall a l'amplada lliure interior i classificat pel centre de cada secció, en lloc de qualsevol cantonada del gruix. El criteri anterior eliminava una falca extra als costats de boques obliqües i separava el mur dels brancals. Les roques laterals poden solapar el mur dins el depth buffer compartit.
- Parseig correcte. Ajust encara discret; pendent inspecció visual de S05-B07 i altres casos. No es dona per resolta la junta exacta.

### Alçada de transició del mur als brancals — 27/11/2026

- La captura evidencia que el mur arribava a la boca en planta però tenia coronament gairebé a zero al frontal. Afegida pujada gradual d'alçada prop de cada entrada, segons amplada i direcció del model. Conservat retall del pas i gruix. Això aborda una cota diferent del retall horitzontal anterior.
- Parseig correcte. Pendent comprovació visual: proporció i distància de transició provisionals, sense afirmar encara junta segellada.

### Pont geomètric i material de roca compartit — 27/11/2026

- Afegida transició al mateix món 3D del mur i boca: extrems calculats on el contorn interior talla els laterals del pas, transformats al sistema local del model. Connexió de laterals i volta a aquests punts. Reactivat material rocós a les boques i aplicat cave_rock_detail_v1 al mur i juntes, amb projecció triplanar en superfícies sense UV.
- Parseig correcte. Pendent execució visual de juntes, escala de textura i retalls; no es considera acreditat el segellat de tots els casos.

### Previsualització sense arestes — 27/11/2026
- Retirades les línies de geometria del render de murs a petició d'Albert. Material i geometria conservats. Parseig correcte; prova reiniciada.

### Separació del mur respecte de les boques — 27/11/2026

- A petició d'Albert, retirades les peces pont entre mur i entrada i ampliat el marge del retall a 0.95 amplades per costat. El mur s'atura abans de les roques de la boca per comparar-les separades. Material rocós conservat.
- Parseig correcte; prova reiniciada. Marge provisional de diagnosi.

### Parets ocultes a la prova — 27/11/2026
- A petició d'Albert, desactivat dibuix de murs del pilot i recuperades boques com a renders independents. Sales, terra, objectes i galeries conservats. Parseig correcte; prova reiniciada.

### Restauració de boques sense transicions — 27/11/2026

- Retirada la crida residual add_junction del render independent de boques, que havia deixat làmines de transició tapant l'obertura després d'ocultar els murs. Desactivat material blau de diagnosi: recuperada textura cave_rock_detail_v1 del model. Parets continuen ocultes.
- Parseig correcte; prova reiniciada per revisar boques netes.

### Petit desplaçament interior de les boques — 27/11/2026

- Boques del pilot desplaçades visualment 8 unitats lògiques cap a dins al llarg de l'eix contrari a la direcció de sortida. Gir, escala i dades originals de sortida conservats. Valor provisional per revisió d'Albert.
- Parseig correcte; prova reiniciada. El traçat i la màscara no es desplacen amb aquest ajust de presentació.

### Mur visible només a sala 03 — 27/11/2026
- Reactivat mur 3D texturat exclusivament a sala 03 del pilot. La resta continuen sense parets. Boques independents amb desplaçament interior actual conservades. Parseig correcte; prova reiniciada.

### Essai d'alignement des boques amb el perfil — 27/11/2026

- A petició d'Albert, el pilot orienta ara les boques segons la normal exterior del segment de contorn més proper, en lloc de la fletxa de sortida. Centre projectat al mateix segment; retirat desplaçament interior de 8 unitats. Aquesta és una nova comparació visual explícita, no una modificació del graf ni de les direccions lògiques de galeria.
- Parseig correcte; prova reiniciada. Cal valorar l'alineació amb el mur i després resoldre la transició del recorregut de galeria si es confirma el criteri.

### Contracte boca alineada amb galeria a la regeneració del pilot — 27/11/2026

- Albert demana boca alineada amb galeria. A la preparació de cada món de prova es deriven direction_a/b de la tangent local del recorregut a cada sortida; door_a/b comparteixen direcció. Retirat gir visual independent segons perfil del mur i centre desplaçat: boca torna al punt de sortida original. Regeneració amb la mateixa llavor per comparar.
- Parseig correcte. Aplicació limitada al pilot; encara cal validar tangent del recorregut visual deformat, inversió de rutes i coherència de navegació abans de portar la regla al generador normal.

### Amplada de galeria entre dues boques — 27/11/2026

- Confirmat per Albert: boca ampla i boca estreta poden connectar amb transició contínua d'amplada al llarg de la galeria. Criteri documentat a ARQUITECTURA_PROCEDURAL.md. Mateix perfil per terra, entrades, mur i màscara transitable.
- Encara no implementat: el pilot continua utilitzant amplada única per galeria. Següent fita: dades d'amplada per extrem i geometria compartida, abans de modificar només el dibuix.

### Primer perfil d'amplades per extrem aplicat al pilot — 27/11/2026

- Regeneració del pilot assigna width_a/width_b deterministes segons radi de cada sala (mínim provisional 18), amb versió 1 al món. Interpolació smoothstep per distància acumulada compartida a WorldGenerator.gallery_width_at. Vores del terra i mida de boques del renderer independent utilitzen el perfil. Màscares reconstruïdes abans de preparar navegació; _build_masks admet l'amplada local i manté compatibilitat amb galeries antigues d'amplada única.
- Parseig correcte. Encara pendent validació de rutes invertides, col·lisions, retalls del mur 3D (que encara reben amplada única), cost de cerca de galeria al renderer i comprovació visual. El canvi no està generalitzat a la generació normal ni desat com a migració de partides. No es considera refeta tota la integració.

### Contorn local ajustat a les galeries — 27/11/2026

- El pilot remostreja el perímetre i aplana localment el voltant de cada boca en un pla perpendicular a la tangent de la galeria, amb transició smoothstep acotada segons amplada de l'extrem. Centre de boca i recorregut conservats. Ajust abans de preparar projecció de sales i reconstruir màscares.
- Parseig correcte. Pendent validació de contorns simples, boques properes, objectes i connexió transitable; aquesta primera deformació local no constitueix encara una garantia de generació vàlida per campanya.

### Bloqueig d'arrencada amb contorns detallats — 27/11/2026

- Reproduït a la prova de cinc sales: el món es generava en 168 ms, però la preparació dels fanals quedava fent una cerca combinatòria O(n^4) sobre el perímetre remostrejat. Acotada la cerca a 24 candidats distribuïts per longitud de perímetre; el contorn detallat de paret es conserva. Galeries sense amplades per extrem recuperen consulta constant d'amplada.
- Verificat: tests/lantern_contour_check.gd amb 512 vèrtexs, quatre punts separats sobre el contorn, resultat estable i memòria cau; 7 ms. Execució headless de test_five_procedural_rooms.tscn finalitzada amb exit 0, contingut i dibuix preparats. Arrencada gràfica comprovada amb les cinc sales visibles, sense pantalla de generació bloquejada; registre mostra aproximadament 57 fps després de carregar recursos.
- Persistixen avisos previs de càrrega d'imatges de recursos; no s'ha verificat exportació. Aquesta correcció acredita l'arrencada de la prova, no l'acabat visual de parets i boques ni una bateria completa de llavors.

### Pilot de volum continu S02-B22 — 27/11/2026

- Autoritzat per Albert després de revisar la proposta: implementada exclusivament S02-B22 amb scripts/portal_wall_pilot.gd. Substitueix el render independent d'aquesta boca per un sòlid continu: dos trams de mur segueixen el perímetre local, transicions curtes fins als peus compartits, cara inferior arquejada, coronació per sobre de l'obertura i gruix cap a dins. Materials plans gris i blau per diferenciar mur i zona d'arc. La resta de boques i la paret de sala 03 conserven el tractament anterior.
- Fa servir centre i tangent de la sortida existent i amplada de l'extrem de galeria. Un sol render ortogràfic per al conjunt, amb ancoratge al terra i escala comuna amb el món 2D; sense nous offsets en pantalla. Geometria calculada una vegada, remostreig acotat a 67 seccions. No canvia graf, màscares ni estat de partida.
- Verificat: tests/portal_wall_pilot_check.gd passa en 8 orientacions (peus coincidents a les unions, gruix interior, obertura sense base i alçada de coronació); parseig de main.gd correcte; prova headless de cinc sales arriba al dibuix sense errors de script. Revisió gràfica real de conjunt, un canvi de zoom amb roda i detall a zoom 8 mitjançant argument de desenvolupament --portal-pilot-closeup. Captura: referencies/pilot_s02_b22_volum_20261127.jpg. Prova deixada oberta ampliada a l'entrada.
- Limitacions: volum net provisional, sense textura ni blocs rocosos; només dos trams adjacents, amb finals visibles perquè el perímetre no es completa en aquest pilot. El mur frontal es mostra alt expressament per inspeccionar l'obertura; el rebaix de visibilitat, ordenació fina amb objectes, pendents reals, boques properes, contorns còncaus extrems i actualització de col·lisions queden pendents abans de generalitzar. La prova d'orientacions és de dades; no equival a vuit revisions gràfiques.

### Sala 02 completa amb mur continu texturat — 27/11/2026

- Petició d'Albert després d'aprovar S02-B22: estendre a tota la sala i afegir textura. Implementat només a sala 02 de la prova. portal_wall_pilot.room_geometry ordena les cinc entrades per distància al perímetre, acota els laterals segons separació entre boques i cus les peces aprovades als trams restants del contorn, inclosa la unió circular final. Gruix interior constant 5.4105 unitats, derivat del pilot aprovat; 390 seccions en aquesta llavor.
- Murs i obertures comparteixen albedo cave_rock_detail_v1, projecció triplanar i escala espacial. No es dibuixen arcs independents addicionals a sala 02. Una geometria amb dues capes de render transparent, càmera i escala comunes: fons abans d'objectes i frontal després. Alçada frontal reduïda entre boques, elevació progressiva cap als arcs. Memòria cau invalidada en preparar de nou la prova. Les altres sales conserven el tractament anterior.
- Verificat: arrencada headless de la prova arriba a dibuix amb cinc boques, sense errors de script; tests/portal_wall_pilot_check.gd passa els vuit girs anteriors i dos anells complets de cinc obertures amb amplades diferents, contorn horari/antihorari, gruix constant, pas sense sòcol, alçades vàlides, tancament i triangulació dels perímetres. git diff --check correcte. Revisió gràfica real amb sala 02 sencera i texturada; captura referencies/sala02_mur_continu_texturat_20261127.jpg. Deixada oberta amb --room-wall-closeup (zoom 4).
- Limitacions: pendent aprovació visual d'Albert de l'extensió completa. Es conserva el model 2D, dades i màscares; no s'han convertit els murs visuals en nous obstacles. Sense validació de pendents reals, generació de campanya ni contorns extrems. Acabat de superfície amb textura existent; no s'han afegit blocs ni relleu rocós nous. Els avisos antics de càrrega d'imatges en altres models continuen; no s'ha validat exportació.

### Estalactites a la coronació de sala 02 — 27/11/2026

- A petició d'Albert i segons la referència adjunta, afegides formacions penjants facetades a la vora interior superior del mur continu de sala 02. Mides, separació, inclinació i color lleugerament variables, deterministes per llavor de món i identitat de sala. Arrel encastada a la coronació, dos anells angulars i punta desviada; mateixa textura i escala triplanar que el mur, amb reflex càlid suau per distingir-les del fons.
- Decoració generada una vegada i renderitzada en les mateixes capes estàtiques de mur, sense nodes per estalactita. Límit de 220 formacions; exclosa la vora frontal baixa. Damunt d'arcs la llargada s'acota al gruix de roca disponible, amb marge sobre l'obertura. Sense canviar perímetre, peus de boques, dades transitables ni navegació.
- Verificat: tests/portal_wall_pilot_check.gd passa, incloent determinisme, diferència entre llavors, recompte acotat, exclusió de vora baixa i marge de les puntes sobre l'obertura. Arrencada headless de la prova completa amb exit 0 i sense errors de script. Revisió visual de sala 02: primer ajust massa dissimulat, corregida exposició del relleu i normals; versió final visible amb textura i reflex càlid. Captura referencies/sala02_estalactites_20261127.jpg. Prova deixada oberta.
- Limitació: aplicació només a sala 02; la densitat, longituds i força del reflex continuen provisionals per revisió d'Albert. No és una reproducció de la il·lustració ni un canvi d'il·luminació general. Exportació i pendents de campanya no verificats.

### Transició irregular entre mur i terra a sala 02 — 27/11/2026

- Albert demana integrar molt més el peu de la paret amb el terra. Afegida transició de tres capes: talús rocós baix encastat al mur, grava i roques facetades amb la base enterrada lleugerament al terra, i franja de pols texturada amb amplada irregular i alpha que arriba a zero cap al terra original. Mateixa roca del mur; sense línia exterior opaca contínua.
- ground_contact es calcula una vegada amb llavor estable, un màxim de 360 roques petites i una exclusió geomètrica de totes les boques segons amplada i eix. No crea obstacles nous. El talús i les roques comparteixen les capes estàtiques de mur; la pols es dibuixa al pla del terra abans de parets i objectes, amb la projecció i zoom comuns. Afegit helper de preparació de dades compartit entre les dues representacions del contacte.
- Verificat: tests/portal_wall_pilot_check.gd passa, incloent determinisme del contacte, recompte de runa acotat i totes les petjades fora dels passos, mantenint proves anteriors de mur i estalactites. Arrencada headless exit 0 sense errors de script ni triangulació; corregits polígons de pols degenerats en corbes mitjançant triangles explícits amb filtre d'àrea. Revisió visual de sala 02 al joc, amb grava al peu de les parets i cinc passos lliures. Captura referencies/sala02_transicio_terra_20261127.jpg; prova deixada oberta i centrada a sala 02.
- Limitacions: aplicació visual només a sala 02 de la prova; no generalitzat a campanya ni validat amb pendents reals. Densitat, amplada i volum provisionals pendents de revisió visual d'Albert. Es mantenen les màscares de navegació existents; decoració baixa no bloquejant.

### Sostre parcial, volum de formacions i llum de cova a sala 02 — 27/11/2026

- Albert demana gruix visible a estalactites/estalagmites, un tram de sostre per ancorar-les, roques al voltant de boques i llums/ombres. Afegit voladís parcial al fons: volum amb superfície superior, cantell gruixut i cara inferior, integrat al mur. Perfil de profunditat continu i determinista per evitar arestes espúries en trams molt subdividits. La resta de la sala queda oberta.
- Estalactites eixamplades i arrelades a l'alçada interpolada de la cara inferior del voladís; a la resta continuen a la coronació. Afegides estalagmites facetades dretes des de les acumulacions del peu del mur (màxim 32), amb bases més amples. Totes són malles amb secció de set cares i profunditat, renderitzades dins de les capes estàtiques del joc 2D.
- Roques angulars a les dues cares de cada boca: 15 per cara, 150 en aquesta sala de cinc entrades. Cada pedra respecta l'envolupant de l'arc tenint en compte el seu radi; peus i pas existents conservats. No s'ha canviat la màscara ni afegit col·lisions a la decoració.
- Il·luminació direccional amb ombres de les malles, font càlida sota el tram de sostre i ambient reduït per donar contrast. Reflex emissiu de les formacions rebaixat per deixar que reaccionin a la llum. Ombres suaus de contacte al terra 2D per roques i estalagmites: aproximació gràfica, separada dels shadow maps del volum d'autoria. No s'ha substituït la il·luminació/simulació general del joc.
- Verificat: tests/portal_wall_pilot_check.gd passa incloent sostre parcial només al fons, determinisme del perfil, bases dretes i petjades lliures, 150 pedres fora de l'envolupant de pas i regressions anteriors. Arrencada headless de la prova amb exit 0, sense errors de script/triangulació. Revisió visual interactiva: primera versió amb arestes massa fines, corregida amb variació espacial contínua; versió final revisada amb volum i il·luminació. Captura referencies/sala02_sostre_volum_llum_20261127.jpg; prova deixada oberta a sala 02. git diff --check correcte.
- Limitacions: només sala 02 del pilot; intensitats, ombres, formes i densitats provisionals per revisió d'Albert. El terra 2D no rep shadow maps físics d'aquestes malles; rep ombres de contacte aproximades. Sense validació d'exportació, pendents de campanya o altres llavors de sales completes.

### Revisió del sostre, llum, integració del peu i prova de galeries — 27/11/2026

- Albert rebutja la llegibilitat de la versió anterior: sostre poc visible, il·luminació insuficient i estalactites estranyes; demana una capa més clara de mur a terra i provar parets de galeria. Aquesta revisió no es considera aprovada pel fet de superar proves tècniques.
- Voladís posterior eixamplat aproximadament a l'alçada del mur, amb cantell més gruixut, superior més clar i cara inferior diferenciada. Projecció cap a la sala en una direcció estable: l'offset segons cada petita normal plegava el llavi. Corregides normals de cares interiors/exteriors i coronacions; la il·luminació podia actuar per la cara equivocada amb el material de doble cara.
- Estalactites limitades al tram de sostre, menys denses, arrels més amples i tres anells fins a la punta. Arrel segueix la posició i alçada interpolada del sostre. Estalagmites més curtes i amples. Retirat l'emissiu de les formacions perquè responguin a la llum. La font càlida té més abast/intensitat; afegides taques suaus de llum càlida, ombra sota el voladís i reflex fred a les boques sobre el terra 2D. Les taques de terra són una aproximació gràfica; no són shadow maps físics.
- Capa de contacte amb terra reforçada: faldó amb dos pendents, alçada encastada al mur i amplada espacial contínua de 1.7–2.8 gruixos, amb pols difuminada i grava existents. Passos exclosos segons la mateixa geometria d'obertures.
- Prova de parets a quatre galeries internes connectades a sala 02 (B09, B13, B21, B22); les sortides parcials no s'estenen cap a sales ocultes. Vores extretes del mateix terra amb amplades per extrem, retall de recorregut entre boques i la mateixa projecció deformada. Dos laterals oberts, gruix cap a fora del pas, fons alt i frontal baix; alçada augmenta als extrems per arribar als brancals. Render estàtic reutilitzat, material i normals compartits amb sala. No es tanca cap extrem amb una paret transversal.
- Verificat: tests/portal_wall_pilot_check.gd passa, amb nou cas de galeria d'amplada variable, vores interiors idèntiques al terra, laterals separats i normals superiors consistents; manté regressions de boques, sostre parcial, formacions i exclusió de passos. Prova completa headless exit 0, sense errors de script/triangulació; registre confirma quatre galeries (36/57/62/58 seccions). Revisió visual real després de corregir normals i plegaments, amb sostre, capa de peu i galeries visibles. Captura referencies/sala02_revisio_sostre_i_galeries_20261127.jpg. Prova deixada oberta a sala 02. git diff --check correcte.
- Limitacions: intensitats, sostre, formacions, talús i alçades de galeria continuen provisionals pendents de revisió d'Albert. Les altres sales mantenen models anteriors, per tant l'encaix de l'altre extrem de galeria encara no és una integració de campanya. No es modifica navegació ni s'afegeixen col·lisions; tampoc s'han validat pendents reals, exportació o totes les llavors.

### Retirada dels detalls rebutjats i recuperació de base — 27/11/2026

- Albert rebutja el resultat complet amb captura: el conjunt no queda bé. Retirats de la presentació activa de sala 02 el sostre plegat, estalactites/estalagmites experimentals, el faldó 3D que deixava plaques dins de la sala i les pedres afegides com a cadena sobre els arcs. Es conserva la geometria contínua de mur i boques, la textura, grava baixa i pols difuminada del peu.
- clean_presentation crea una còpia de les dades amb detalls descartats desactivats; no modifica el sòlid base ni esborra la implementació experimental. Retirada la font càlida del sostre i els reflexos freds de prova; llum direccional més moderada i ambient neutre. Galeries de prova conservades amb alçada d'extrem limitada a 14 unitats per reduir masses de roca als encaixos.
- Verificat: proves de regressió anteriors passen, afegida comprovació que la presentació neta preserva exactament perímetres i obertures, conserva la grava, desactiva les peces descartades i no muta les dades originals. Prova headless completa exit 0. Revisió gràfica real de la base simplificada; captura referencies/sala02_base_recuperada_20261127.jpg. Deixada oberta la prova.
- Aquesta és una correcció de la comparació visual rebutjada, no una aprovació del conjunt ni una implementació definitiva de sostre/formacions. El sostre, les estalactites i l'acabat d'il·luminació necessiten un replantejament acotat abans de reintroduir-los. Les galeries continuen provisionals i no generalitzades a campanya.

### Extensió de la base neta a totes les sales i galeries de prova — 27/11/2026

- Albert demana aplicar el tractament actual a totes les sales i galeries. Les cinc sales de la prova utilitzen ara el mur continu amb les 18 boques integrades, textura compartida, grava baixa i pols difuminada al peu. Substituït també el model anterior de sala 03. Es mantenen desactivats sostre, formacions i talús rebutjats; ambient neutre i frontal rebaixat per llegibilitat.
- Parets als dos laterals de les sis galeries internes i les sis sortides parcials. Segueixen les vores del mateix terra i les amplades variables, amb gruix fora del pas i sense tancaments transversals. A les sortides parcials l'opacitat cau progressivament al final del tram visible; no es genera ni revela la sala oculta. Geometria i renders reutilitzats en memòria cau, invalidats en regenerar la prova.
- Verificat: tests/portal_wall_pilot_check.gd supera les regressions; execució headless completa amb exit 0 i sense errors de script o triangulació. Registre confirma cinc anells (255/327/360/390/284 seccions) i dotze galeries. Corregides les petites cares de pols degenerades en projecció amb zoom llunyà. Revisió gràfica real de conjunt i zoom sobre sala 03, amb les unions cap a sales 02 i 05 visibles. Captura de conjunt: referencies/totes_sales_parets_netes_20261127.jpg.
- Abast: prova de cinc sales, llavor 134050. No s'ha generalitzat el render a la campanya ni modificat màscares o col·lisions; pendents reals, exportació i altres llavors continuen sense validar. Els avisos previs de càrrega d'imatges d'altres recursos es mantenen. L'extensió està implementada per revisar-la, sense considerar-la una aprovació visual d'Albert.

### Roca oxidada més fosca i contrast de llum — 27/11/2026

- Albert demana abaixar el color de la textura de parets i túnels, enfosquir-la, donar-li aspecte de cova oxidada i fer que la llum es noti més. Nou material espacial cave_oxidized_rock.gdshader per a la base neta de les cinc sales i totes les galeries: textura existent conservada, projecció triplanar, saturació 0.42, brillantor 0.82 i tint marró apagat. També el comparteix la grava. No s'ha modificat la imatge original ni la geometria.
- Ambient del render de roca reduït de 0.65 a 0.42 i llum direccional de 0.8 a 0.75. A la prova, llum ambiental de la capa 2D reduïda de 0.72 a 0.58, contrast dels fanals i del feix augmentat i tint cian del feix rebaixat perquè es conservi el color de la roca. Les llums de sala de la capa compartida utilitzen ara les ubicacions reals dels fanals amb l'alçada del llum, en lloc de punts de reserva desplaçats.
- La versió transparent del material només s'utilitza a les sortides parcials que es difuminen; els murs complets conserven escriptura de profunditat opaca. Sense emissió de la roca. Els valors són un ajust visual provisional per revisar, no una decisió artística definitiva.
- Verificat: arrencada headless completa exit 0, regressions de portal_wall_pilot_check.gd correctes i execució gràfica real sense errors de shader o script al registre. Revisada sala 02 amb galeries adjacents, material enfosquit i resplendors locals visibles. Captura referencies/parets_oxid_fosc_llum_20261127.jpg; prova deixada oberta a sala 02. Es mantenen els avisos previs d'importació d'altres imatges. No s'ha validat exportació ni ombrejat físic sobre el terra 2D; el feix i les llums locals continuen sent la capa d'il·luminació 2D compartida. Següent pas: revisió d'Albert del to i contrast.

### Grava i pols entre parets i terra de galeria — 27/11/2026

- Albert demana estendre la integració amb roques i terra també a les galeries. Afegides dues franges obertes de contacte a cadascuna de les dotze galeries visibles de la prova (sis internes i sis parcials): grava facetada amb bases lleugerament enterrades, fragments més grans ocasionals i pols texturada que perd opacitat cap al centre. Material de roca oxidada compartit amb els murs; pols de to apagat i ombres de contacte sobre el terra.
- Franges calculades a partir de les mateixes vores del terra i de la seva amplada variable. Amplada limitada al 18% del pas per costat; centre preservat. Cada lateral es recorre per separat, sense franges transversals a les boques. Distribució determinista per llavor i galeria, amb separacions irregulars i màxim de 180 pedres per costat. No s'afegeix talús 3D ni col·lisions. Dades i malles estàtiques en la memòria cau existent.
- A les sortides parcials, roques, pols i ombres segueixen la mateixa opacitat que els murs, sense peces opaques al final del tram difuminat. Compartit el dibuix del contacte de sales i galeries per mantenir projecció i zoom coherents.
- Verificat: nou cas GALLERY_CONTACT_OK dins tests/portal_wall_pilot_check.gd, amb determinisme, variació per llavor, presència als dos laterals, centre lliure en amplada decreixent, absència de franges transversals i alpha de grava/pols coherent; regressions anteriors correctes. Arrencada headless final exit 0, sense errors de script ni triangulació. Revisió gràfica real de sala 02 i galeries adjacents; captura referencies/galeries_transicio_roques_terra_20261127.jpg. Prova deixada oberta. Es mantenen els avisos previs d'importació d'altres recursos.
- Limitacions: decoració visual només a la prova de cinc sales i aquesta llavor; no validada en pendents reals o exportació. Densitat i amplada provisionals per revisió d'Albert. Següent pas: revisar l'acabat a diferents nivells de zoom i altres llavors abans de portar-lo a campanya.

### Retirada de les parets de galeria — 28/11/2026

- Albert rebutja amb captura l'encaix de les parets de galeria a S02-B19 i demana retirar-les. Eliminades les tres crides actives del render de galeries (contacte amb terra, mur posterior i frontal). Això retira murs, grava, pols i ombres associats de les sis galeries internes i sis sortides parcials de la prova. Les funcions experimentals es conserven inactives.
- Es conserven el terra i els llums de galeria, recorreguts i màscares, i les parets, boques integrades i contacte amb terra de les cinc sales. La retirada evita generar els renders de murs de galeria i la seva memòria cau.
- Verificat: arrencada headless de la prova exit 0, cinc murs de sala presents i cap generació de mur de galeria al registre. Revisió gràfica real de sala 02: S02-B19 sense la massa de roca del lateral de túnel; les cinc connexions adjacents mostren terra sense murs. Captura referencies/galeries_sense_parets_20261128.jpg. Prova deixada oberta. Es mantenen els avisos previs d'importació d'altres recursos; no s'ha verificat exportació.
- Següent pas: revisar l'acabat de les boques i sales amb Albert abans de reprendre qualsevol experiment de murs de galeria.

### Prova de túnels completament coberts — 28/11/2026

- Albert demana provar galeries tapades amb transparència local al pas de l'explorador. Afegit scripts/covered_gallery.gd: closca buida amb dotze trams transversals arquejats, gruix de roca, cara interior, cantells d'extrem i bases laterals; cap tap al pas ni terra propi. Les vores són les del paviment existent, remostrejades entre boques i projectades amb les mateixes deformacions de la prova. Variació de superfície determinista i atenuada als extrems. Aplicada a sis connexions i sis sortides parcials; aquestes últimes conserven la difuminació al final visible.
- Coberta renderitzada una vegada a 1024 x 1024 amb la roca oxidada compartida, llum direccional i ambient. Ombres de la closca desactivades per evitar que la cara interior afegeixi ombra opaca; el volum es llegeix amb normals i il·luminació. El món continua sent 2D: aquesta malla només produeix una imatge d'autoria. No es modifiquen llavor, graf, màscares, posicions, recursos ni descobertes.
- Transparència resolta sobre la imatge 2D amb una malla d'alpha, radi de 34 unitats escalat amb el zoom i centre a l'explorador. Només s'activa fora de sala i dins del recorregut de la galeria. En sortir torna a dibuixar-se la imatge completa. La malla de transparència es reutilitza mentre no canvien posició relativa o zoom; no requereix tornar a renderitzar el volum. Es mantenen inactius els laterals i la grava/pols de galeria rebutjats. Les parets de les sales es dibuixen sobre les unions.
- Verificat: tests/covered_gallery_check.gd passa en vuit orientacions amb recorregut corb i amplada decreixent, interior obert al terra, valors finits, gruix sobre l'interior, determinisme, difuminació parcial i alpha local sense mutar la geometria. Regressions de portal_wall_pilot_check.gd correctes. Arrencada headless final exit 0, dotze cobertes generades, sense errors de script. Execució gràfica real: coberta completa i ordre de moviment cap a B09, amb explorador visible en una zona transparent, i retorn a sala 02 amb coberta tancada. Captures referencies/galeries_cobertes_20261128.jpg i referencies/galeria_coberta_pas_20261128.jpg.
- Limitacions: prova llavor 134050, sense aprovació visual final. En captures successives s'han observat zones fosques intermitents fora de la finestra local; s'ha pogut revisar una captura estabilitzada amb la resta de cobertes visible, però cal aclarir la composició/captura abans de considerar l'acabat definitiu. Encaix als extrems, visibilitat en altres zooms, pendents reals i exportació pendents. Es mantenen els avisos previs d'importació d'altres imatges. Següent pas: revisar amb Albert si prefereix aquesta composició coberta i polir-ne els encaixos abans de portar-la a campanya.

### Entrades de galeria més fosques — 28/11/2026

- Albert demana enfosquir les entrades. Aplicat tint d'ombra a les cares interiors dels arcs integrats (0.72 a la cara interior i 0.36 sota l'arc), preservant exterior i textura. Cara interior dels túnels coberts enfosquida i cantells dels extrems amb to de roca més fosc. No es modifica la geometria ni la transparència local de seguiment.
- Ombra de contacte al paviment de cada boca, calculada amb centre, eix i amplada dels sockets existents. Gradient amb alpha zero als laterals i extrems, màxim 0.48 sota l'entrada; dibuix abans de parets, fanals i explorador. No crea taps ni obstacles. Aplicació a totes les entrades de les cinc sales de prova.
- Verificat: arrencada headless exit 0 sense errors de script ni triangulació. Revisió gràfica real de sala 02 amb les entrades enfosquides i textura conservada; captura referencies/entrades_mes_fosques_20261128.jpg. Prova deixada oberta. git diff --check correcte; avisos previs d'importació d'altres imatges conservats.
- Limitacions: ombra de paviment aproximada en 2D i intensitats provisionals; aquesta modificació no acredita resolta la limitació de composició/captura registrada a la prova de cobertes. No s'ha verificat exportació o pendents de campanya. Següent pas: revisar amb Albert la intensitat de foscor.

### Alçada i profunditat de les cobertes a les boques — 28/11/2026

- Les captures d'Albert mostren la coberta massa baixa a les boques del davant de sala 02 i superposada al mur a S01-B21. Els extrems ara comparteixen centre, eix i amplada real amb els sockets de boca; s'encasten 0.75 gruixos dins del mur. La coronació es calcula amb l'amplada de la boca, independentment de la deformació del terra, i una espatlla alta es transforma gradualment en la secció arrodonida del túnel.
- Profunditat compartida en el render d'autoria entre closca completa i malles dels murs de les dues sales adjacents. Aquestes últimes només escriuen profunditat; la imatge de coberta queda transparent on un mur és més proper. Es compon una sola imatge després dels murs de sala: oculta la cara posterior de les boques del davant i respecta les parets que queden davant de les galeries del fons. Sense particions manuals que exposin cares interiors entre capes. Les malles de sala es reutilitzen en memòria cau.
- Resolució de coberta ajustada a 768 x 768, interior buit i difuminació de sortides parcials conservats. Transparència local de pas continua sobre una malla 2D reutilitzada. Món, llavor, graf, màscares i simulació no canvien; els volums només produeixen imatges 2D estàtiques.
- Més contrast de llum a la prova: ambient 2D de 0.58 a 0.46, força dels fanals de 1.10 a 1.55 i radi de 38 a 52 unitats. Interior de boca amb tint 0.55 i inferior 0.22; interior de coberta i cantells també més foscos. Ombra gradual del paviment amb màxim 0.68. Són valors provisionals; la capa de llum 2D no aporta ombres físiques al terra.
- Verificat: tests/covered_gallery_check.gd passa en vuit orientacions amb amplada decreixent, determinisme, interior obert, difuminació parcial, revelat local reversible, alçada segons boca real, alineació dels sockets i oclusors traslladats amb prioritats de profunditat. Arrencada headless final de la prova exit 0, cinc murs i dotze cobertes, sense errors de script/triangulació. Revisió gràfica real de S01-B21 i sala 02 a diferents zooms: la coberta deixa de tapar el mur posterior i oculta les cares posteriors de B13/B22. Captures referencies/coberta_s01_b21_profunditat_20261128.jpg i referencies/cobertes_unio_sala02_20261128.jpg. Prova oberta a sala 02.
- Regressions de tests/portal_wall_pilot_check.gd correctes després del canvi; git diff --check correcte.
- Limitacions: només visor de cinc sales, llavor 134050; espatlles i llum pendents de valoració d'Albert. No s'han validat pendents reals, altres llavors ni exportació. Es mantenen avisos previs de càrrega d'imatges i captures intermitents amb zones fosques; una actualització de zoom ha permès revisar la composició completa, sense donar aquesta incidència per resolta. Següent pas: revisió d'Albert de l'encaix i el contrast abans d'estendre-ho a campanya.

### Correcció de la franja fosca sobre S02-B19 — 28/11/2026

- Albert detecta una alteració a la boca S02-B19. Comparació gràfica amb les cobertes desactivades: el rectangle fosc persisteix, per tant no és una superposició del túnel. El tint afegit per enfosquir l'entrada s'aplicava a tota la cara interior del mur SOBRE l'arc, fins a la coronació, amb límits rectes entre boca i ales del mur.
- Retirat aquest tint de la cara vertical: material i textura tornen a ser continus amb la resta del mur. Es conserva el tint fosc de la superfície sota l'arc, interior de coberta i ombra gradual al paviment. Geometria, gruix, obertura, col·lisions i navegació conservats. La correcció és compartida per totes les boques del visor.
- Afegits arguments de diagnosi al visor: --no-gallery-covers per comparar sense cobertes i --portal-b19-closeup per obrir la prova centrada en aquesta boca. No modifiquen dades procedurals ni la presentació per defecte.
- Verificat: tests/portal_wall_pilot_check.gd passa, inclòs PORTAL_SHADE_OK en vuit orientacions (cares verticals uniformes, intradós fosc, alpha opac); tests/covered_gallery_check.gd també passa. Revisió gràfica real de S02-B19 abans i després, primer sense coberta i després amb cobertes actives: eliminada la franja rectangular fosca. Captura referencies/s02_b19_ombra_mur_corregida_20261128.jpg. Visor deixat obert en aquest detall.
- Limitacions: l'obertura es veu obliqua en aquesta projecció; no s'ha redissenyat el pas ni canviat la seva direcció. Abast del visor de cinc sales, llavor 134050; avisos previs d'imatges i limitacions d'exportació/captura continuen vigents. Següent pas: revisió d'Albert d'aquest acabat.
- Arrencada headless completa final amb exit 0, cinc murs i dotze cobertes, sense errors de script/triangulació; git diff --check correcte.

### Pedretes pixelades a parets i boques — 28/11/2026

- Albert proposa crear pedretes basades en tres captures de les formacions existents i posar-les per les parets i boques de les sales. Nou atles transparent de dotze variants, generat amb ImageGen: blocs angulars, fragments de columna i grups baixos de runa, amb colors de basalt oxidat i llum càlida. Recurs assets/sprites/cave_rubble/oxidized_rubble_v1.png; prompt complet i procedència a assets/sprites/cave_rubble/GENERACIO.md. No s'utilitzen les captures com a terreny ni es modifica el recurs original generat.
- scripts/cave_rubble.gd distribueix grups deterministes al peu interior del mur, amb buits irregulars, mides variades i detalls addicionals als dos brancals de cada boca. Disposició en les mateixes coordenades de terra projectat que el mur, independent del zoom; màxim de 160 peces/grups per sala. A la llavor actual: 61/61/92/31/77 peces/grups a sales 01–05, 322 en total.
- Les petjades respecten l'amplada completa dels passos, el radi de cada pedra i un marge lateral. Posicions dins del perímetre interior; peces merament decoratives, sense canvis en graf, màscares, col·lisions, recursos, descoberta o posicions d'unitats. Es conserven les parets i cobertes actuals.
- La nova capa substitueix el dibuix de la grava 3D negra de la base neta, mantenint pols i geometria de contacte. Ombres de contacte petites lligades als nous sprites. Pedres ordenades per profunditat amb l'explorador, fanals i objectes, segons la projecció de la prova; parets del davant i cobertes continuen ocloent-les. Mateixa capa d'il·luminació 2D, sense emissió afegida.
- Verificat: importació Godot headless correcta; arrencada headless completa exit 0 sense errors de script/triangulació. tests/cave_rubble_check.gd passa amb determinisme, variació per llavor, límit de peces, dos sentits del contorn, deu brancals en cinc boques, passos lliures i dotze regions amb alpha transparent i roca opaca. Regressions de portal_wall_pilot_check.gd i covered_gallery_check.gd correctes. Revisió gràfica real de sala 02 a escala de sala i detall de S02-B19, amb pedres visibles i interiors lliures. Captura referencies/pedretes_parets_boques_20261128.jpg; visor obert en aquest detall.
- Limitacions: només visor de cinc sales de la llavor 134050; densitat, paleta i mides provisionals per valoració d'Albert. Són sprites amb volum dibuixat; ombres de contacte i llum 2D, sense ombra física nova sobre el terra. No s'han validat altres llavors de campanya, pendents reals ni exportació. Es conserven els avisos previs de càrrega d'altres imatges i la limitació de captures intermitents ja registrada. Següent pas: revisió d'Albert abans d'estendre aquest recurs a campanya.

### Pedres interiors i escletxes existents a les parets — 28/11/2026

- Albert demana repartir també les pedretes pel mig de les sales i posar a les parets les escletxes que ja existeixen. Reutilitzat l'atles de dotze pedres per crear grups petits a l'interior, amb llavor pròpia, distàncies entre grups i nombre adaptat a l'àrea. Reserves visuals al voltant de flora, fauna, minerals, formacions existents, fanals i accessos, i franges lliures des del centre fins a cada boca. Intent de col·locació acotat; en sales atapeïdes es proven pedres soltes sense forçar grups damunt d'altres elements.
- A la prova actual s'afegeixen 9/9/22/5/16 peces a sales 01–05 (61 en total), conservant les pedres del peu dels murs i dels brancals. Mateixa ordenació per profunditat, escala amb zoom, ombra de contacte i capa de llum 2D. Cap canvi en la màscara transitable, col·lisions, unitats, reserves, recompenses o descoberta.
- scripts/cave_wall_cracks.gd reutilitza directament environment_final/oxidized/crack_01.png, crack_02.png i crack_03.png. Distribució determinista sobre cares interiors altes del mur; exclou obertures i vores frontals baixes. Les textures es projecten en la base tangent/vertical de la paret dins del material d'autoria, amb alpha, restricció de normal i distància a la superfície per evitar marques flotants, taques als coronaments o projecció a la cara oposada. Ressalt emissiu moderat (0.18), sense afegir fonts de llum que alterin l'ambient global. El resultat continua sent la imatge 2D estàtica de sala, no una nova escena de joc 3D.
- A la llavor actual: 4/4/6/3/5 escletxes per sales 01–05, 22 en total. Les escletxes existents del terra es conserven. Memòria cau de sala i profunditat de cobertes compartides preservades; no s'ha regenerat el món ni creat cap nou PNG.
- Verificat: tests/cave_rubble_check.gd inclou grups interiors deterministes, exclusions, passos lliures i cas de terra completament ocupat que termina sense col·locacions forçades. tests/cave_wall_cracks_check.gd comprova dues orientacions del contorn, determinisme, límit, posició entre base i coronament, bases ortogonals, exclusió de boques i ús de les tres textures. Les proves han detectat una normal no perpendicular en una transició de contorn, corregida amb la normal geomètrica de la cara. Regressions de portal_wall_pilot_check.gd i covered_gallery_check.gd correctes.
- Revisió gràfica real de sala 02 amb pedres petites al centre i escletxes visibles sobre la roca del mur posterior, sense rectangles opacs ni errors de shader al registre. Captura referencies/pedres_interiors_escletxes_mur_20261128.jpg; visor obert a sala 02. L'acabat continua pendent de valoració d'Albert. Abast: cinc sales de llavor 134050; altres llavors de campanya, pendents reals i exportació no verificats. Es conserven els avisos previs d'imatges i la limitació de captures intermitents registrada anteriorment.
- Arrencada headless completa final amb exit 0, cinc murs i dotze cobertes; confirmades les col·locacions de les cinc sales, sense errors de script/triangulació. git diff --check correcte.

### Imatges originals conservades, gruix exterior i profunditat de boca — 28/11/2026

- Albert demana revisar la definició, la foscor de les entrades i fer més gruixudes les parets. Aclareix expressament després: «no facis canvis a les imatges», «estan bé com estan». Aquesta indicació preval: retirada la connexió de la prova d'atles simplificat i eliminada la còpia nova del projecte. Continuen actius oxidized_rubble_v1.png i crack_01/02/03 originals, sense retocs ni substitucions. L'atles de pedres té el mateix SHA-256 que el fitxer original generat. No reprendre la simplificació dels PNG sense una nova petició d'Albert.
- El canvi de definició queda limitat al render: dimensions de destí de pedres arrodonides a píxels sencers, filtre nearest existent conservat i imatge d'autoria del mur amb resolució de 1536–2048 segons extensió (objectiu de vuit mostres per unitat). Es reutilitza un render estàtic; el zoom no regenera art ni dades. Això evita ampliació innecessària del render de mur però no recupera tots els detalls d'un sprite que es mostra molt petit.
- Nou widen_outward a portal_wall_pilot.gd: conserva exactament contorn interior, alçades interiors, corba inferior de cada arc, peus i sockets. Amplia només la cara exterior, amb variació espacial contínua i coronació exterior lleugerament més alta, per donar massa rocosa. Profunditat nominal afegida de vuit unitats; reducció acotada si el contorn exterior deixaria de triangular-se. A sales 01/02/03/05 s'apliquen vuit unitats; a sala 04 l'extensió es limita a 1.0368 per la seva concavitat. La geometria de profunditat compartida amb les cobertes utilitza el nou sòlid.
- Substituït l'antic gradient curt del paviment per cave_entrance_shadow.gd: una malla 2D en memòria cau, alpha progressiu des de l'aproximació al llindar, interior profund fins a 0.97 i vores laterals suaus. L'ombra arriba a foscor intensa prop del pla de boca i segueix el gruix ampliat, evitant que el primer tram de túnel continuï taronja lluminós. Es dibuixa sota fanals, objectes i unitats; no genera cap tap ni obstacle. El tint de paret per sobre de l'arc continua sense la franja rectangular rebutjada.
- Verificat: tests/wall_mass_check.gd passa amb els dos sentits de contorn, geometria interior i arcs inalterats, creixement exterior, determinisme, contorn vàlid, límit de resolució i gradient progressiu amb aproximació transparent i vores suaus. Regressions de cave_rubble_check.gd, cave_wall_cracks_check.gd, portal_wall_pilot_check.gd i covered_gallery_check.gd correctes. Arrencada headless completa final exit 0, cinc murs i dotze cobertes, sense errors de script/triangulació.
- Revisió gràfica real a sala 05: massa exterior més ampla, recursos originals visibles i S05-B12 amb fons fosc que es difumina cap a l'entrada. Captura referencies/parets_gruix_exterior_entrades_20261128.jpg; visor obert a sala 05, nou argument de diagnosi --room-five-closeup. Abast: visor de cinc sales, llavor 134050; gruix i intensitat provisionals pendents de valoració d'Albert. La sala 04 té ampliació reduïda per seguretat geomètrica. No verificades altres llavors de campanya, pendents reals ni exportació; avisos previs de càrrega d'altres imatges i limitació de captures intermitents conservats.

### Transparència local de murs i contacte de boques laterals — 28/11/2026

- Albert demana fer una mica transparents les parets quan tapen objectes, flora, fauna o l'explorador, i revisar el cantell visible de les boques laterals de sala 05. Les imatges originals continuen intactes; no hi ha retocs d'assets.
- scripts/scenery_occlusion.gd projecta els triangles de la malla d'autoria i n'indexa la profunditat en cel·les. Comprova mostres de la caixa visual de cada element contra geometria més propera a la càmera. Només es creen màscares locals si el sòlid tapa l'element; opacitat mínima de mur 0.28, amb vores suaus i resta de la imatge opaca. S'aplica al mur frontal i a les cobertes que se superposen a una sala; es conserva la finestra més transparent que segueix l'explorador dins del túnel.
- La llista de candidats prové dels mateixos objectes que han superat les regles normals de visibilitat: flora/fauna realment visibles, jugador, minerals, roques/formacions, objectes d'ambient, relíquies, accessos i fanals. No inclou espècies desconegudes, rastres fantasma, ni la grava decorativa petita. Cap canvi de boira, descoberta, màscares, ruta, coordenades o recursos. A la prova s'ha retirat l'antic esvaïment de l'explorador en acostar-se a una boca: ara la transparència del sòlid en preserva la visibilitat.
- La màscara es compon sobre les imatges 2D en memòria cau, sense tornar a renderitzar volums. Geometria d'oclusió i consultes de targets estàtics reutilitzades; memòria de consultes limitada. Subdivisió de la malla d'alpha concentrada als contorns de les finestres, per evitar una graella densa sobre tota la sala durant el moviment.
- Comparació visual sense cobertes: el cantell negre de les boques laterals també és present al mur. Afegida transició de cobertura només a l'intradós en contacte amb el terra (fins a dues unitats), amb mostreig espacial fix al render d'autoria; suavitza la unió amb l'ombra de paviment. Les cares verticals, coronació, forma del pas i profunditat de la sala romanen opaques i geomètricament inalterades. La boca superior conserva el seu gradient acceptat.
- Verificat: tests/scenery_occlusion_check.gd comprova geometria davant/darrere, absència de màscara per targets al davant, translació entre sales, alpha local i restauració sense candidats, vèrtexs finits i nombre acotat de vèrtexs de màscara. wall_mass_check.gd verifica que la cobertura només varia en el contacte inferior i que la geometria del mur es conserva. Regressions de portal_wall_pilot_check.gd i covered_gallery_check.gd correctes. Arrencada headless completa final exit 0, cinc murs i dotze cobertes, sense errors de script/triangulació.
- Abast: visor de cinc sales, llavor 134050 i projecció ISO 0.57. Detecció per caixes visuals i mostres de superfície, no per silueta exacta de cada píxel d'un organisme; pot donar un marge de transparència al seu voltant. Intensitat i amplada de la transició de boques provisionals. No s'ha validat exportació, altres llavors ni totes les formes de flora/fauna en una posició oculta. Avisos previs de càrrega d'altres imatges i limitació de captures intermitents conservats.
- Revisió gràfica interactiva a sala 05: explorador visible a través del coronament frontal de S05-B07, i recuperació d'opacitat comprovada en tornar al centre. Fanals parcialment amagats també generen finestres locals; la resta del mur es conserva. Captures docs/referencies/transparencia_jugador_mur_20261128.jpg i transparencia_mur_restaurat_20261128.jpg. Visor deixat obert a sala 05. El registre marca 60 fps en repòs però una mostra de 13 fps durant el desplaçament, amb uns 70–76 ms de dibuix global de sala; no es dona el rendiment del visor per resolt. Següent pas: valoració d'Albert de l'opacitat i del contacte lateral, i perfilatge separat del dibuix global si es conserva aquest acabat.

### Foscor de boques obliqües — 28/11/2026

- Albert puntualitza que el degradat superior funciona, però les altres boques encara mostren el cantell. La cobertura parcial de l'intradós anterior no resolia prou el contrast del seu contacte amb el paviment: l'ombra del terra perdia intensitat abans dels brancals i només assolia la foscor màxima més endins.
- cave_entrance_shadow.gd adapta el gradient a l'eix de cada entrada, sense identificar sales ni boques a mà. Com més lateral és el pas, més aviat assoleix foscor intensa al llindar, cobreix els dos peus i difumina els extrems laterals fora d'aquests. Aproximació més llarga i suau cap a la sala. La direcció frontal conserva exactament el perfil acceptat. Es reutilitza una única malla de paviment en memòria cau; cap imatge, geometria de mur, coberta, unitat o dada transitable modificada.
- Verificat: wall_mass_check.gd passa, ampliat amb vuit eixos, simetria esquerra/dreta, foscor als dos brancals, aproximació i marges transparents i creixement monòton de l'ombra. scenery_occlusion_check.gd també passa. Visor gràfic real a sala 05, amb les dues boques laterals més fosques i el contacte inferior menys contrastat; captura docs/referencies/boques_laterals_foscor_20261128.jpg. Sense errors de script/shader observats al registre; avisos previs de càrrega d'imatges conservats. git diff --check correcte.
- Intensitats provisionals pendents de valoració d'Albert. Verificació visual limitada a la sala 05, llavor 134050 i ISO 0.57; altres boques comparteixen el càlcul però no s'han inspeccionat individualment. La limitació de rendiment del visor registrada abans continua pendent.

### Retirada de les escletxes de paret — 28/11/2026

- A petició d'Albert, la presentació activa de totes cinc sales deixa de distribuir i configurar les escletxes sobre els murs (llista cracks buida). Es conserven les escletxes del terra, les textures originals i el generador de detalls per a possibles proves futures; no es modifica cap PNG ni el món procedural.
- Verificat: arrencada completa headless exit 0, cinc murs amb cracks=0 i dotze cobertes. Revisió gràfica real a sala 05: parets sense les marques taronja afegides i escletxes del terra encara visibles. Visor reiniciat amb la versió actual i deixat obert. git diff --check correcte. Es mantenen els avisos previs d'importació d'altres imatges i les limitacions de rendiment/exportació ja registrades. Següent pas: valoració d'Albert de la presentació sense aquests detalls.

### Interior de boca sense granulat i varietat de formacions — 28/11/2026

- Albert assenyala la trama i el tall interior de S05-B08. Retirada de la presentació activa la cobertura amb punts del contacte de l'intradós; el material del buit queda gairebé negre i opac, conservant la geometria i el gradient del paviment. No s'ha afegit cap tap, ni modificat cap textura. La revisió visual de sala 05 mostra l'interior sense la trama rebutjada; l'acabat de foscor continua pendent d'Albert.
- Nou room_prop_art.gd: assignació determinista sense reemplaçament d'art existent a les formacions grans de roca i ambient del bioma oxidat. Prioritza la família de la peça; si les variants d'una família s'exhaureixen, tria una altra formació existent encara no utilitzada a la sala. No elimina obstacles ni canvia posicions, màscares o desaments. Els objectes de joc, minerals, fanals i la petita grava de contacte queden fora d'aquesta substitució. Cap PNG retocat. Capacitat de 16 sprites diferents; els límits actuals de sis roques i deu elements d'ambient (una part són goteres, excloses) entren en aquesta capacitat.
- Verificat: room_prop_art_check.gd passa amb 50 llavors i tres sales per llavor, inventari màxim actual, recursos existents, determinisme, absència de duplicats per sala i món inalterat. Arrencada completa headless exit 0, cinc murs i dotze cobertes. Revisió gràfica real de sala 05 amb formacions grans diferents, comparació de boca i apropament amb zoom. Regressió portal_wall_pilot_check.gd correcta; git diff --check correcte. Visor obert a sala 05. Altres biomes, totes les sales de campanya i exportació no validats; limitacions de rendiment i avisos d'imatges previs conservats. Següent pas: valoració d'Albert de l'entrada i de la varietat visual.

### Murs del fons ampliats, quatre fanals i franja frontal lliure — 28/11/2026

- A petició d'Albert, enlarge_rear_walls duplica les alçades de la cara interior i del coronament i el gruix cap a fora dels murs laterals/posteriors. Frontal preservat, transició breu segons normal. Contorn interior i alçada inferior dels passos inalterats. Es reutilitzen les geometries ampliades per a profunditat i transparència. Les sales 01/03/05 admeten el doble de gruix complet; a sala 02 el creixement addicional es limita al 12.5% i a sala 04 al 6.25% per evitar autointerseccions. L'alçada sí es duplica en aquests trams.
- Al visor de cinc sales, quatre fanals als extrems diagonals del contorn, acostats a les cantonades interiors i amb comprovació de terra i accessos. Comprovat que totes cinc sales tenen quatre punts diferents dins del terra, sense recórrer al centre de reserva.
- Reserva de 35 unitats davant del contorn frontal en la selecció de nous emplaçaments de decoració, flora/fauna i minerals que comparteixen el mostrejador de sala. La grava pròpia dels murs evita una franja frontal de 14 unitats més radi. No s'amaguen objectes preexistents ni se n'eliminen col·lisions; els desaments existents poden conservar objectes allà. La fauna mòbil encara hi pot passar i manté la transparència del mur. Reserva preventiva, no garantia absoluta d'absència d'oclusió de cada sprite.
- Verificat: tall_room_layout_check.gd passa amb control de factor 2 al fons, frontal inalterat, contorn interior i baixos preservats, contorns vàlids i quatre fanals interiors diferents en les cinc sales de llavor 134050. cave_rubble_check.gd passa amb la nova reserva frontal (ja no exigeix grava a tots els brancals). Arrencada headless completa i comprovació gràfica real de sala 05: murs més alts, quatre fanals als extrems i franja frontal menys ocupada. Captura referencies/parets_altes_fanals_cantonades_20261128.jpg; visor obert. git diff --check correcte. No s'han editat PNG.
- Limitacions: gruix parcial en dues concavitats; emplaçament de cantonades específic del visor actual. Altres llavors, persistència d'emplaçaments anteriors i exportació no verificades. Avisos previs d'imatges i rendiment del visor continuen pendents. Següent pas: revisió d'Albert de l'alçada i la il·luminació amb aquest nou volum.

### Fanals proporcionals i fora de les boques — 28/11/2026

- Albert demana evitar fanals just davant de les boques i no forçar quatre llums en totes les sales. Al visor, màxim de 2/3/4 fanals segons size_class petita/mitjana/gran. Cerca prop de cantonades amb alternatives angulars i inset limitat; si no hi ha punt acceptable, s'omet el fanal sense reserva al centre.
- _lamp_blocks_mouth reserva tota l'aproximació segons eix i amplada de cada galeria, amb marge lateral de deu unitats i profunditat mínima de 38. Es comproven totes les connexions de la sala, independentment de descoberta. Posicions compartides pel sprite i la font de llum; geometria, textures i passos intactes.
- Verificat tall_room_layout_check.gd amb les cinc sales reals: quantitat dins del màxim, punts interiors diferents, absència de fanals a les franges de boca i cap reserva al centre. Quantitats sales 01–05: 2/1/4/2/3. Arrencada correcta i revisió gràfica real de sala 05 amb tres fanals, boques laterals i central lliures. git diff --check correcte; visor actualitzat i obert. Valors de quantitat i marges provisionals; altres llavors i campanya no verificades. Es conserven limitacions prèvies d'exportació, rendiment i avisos d'imatges. Següent pas: valoració d'Albert de cobertura de llum amb menys fanals.

### Visera, llum sud i proposta pixel art — 28/11/2026

- Albert demana que les llums de galeria no es vegin dins la sala, recuperar el fanal sud i fer una visera del 20% per estalactites pixel art. En el visor, quan l'explorador és dins d'una sala s'ometen els sprites i les fonts de llum de galeria; es conserven quan entra al túnel. Això evita composar tubs de terra sobre la cara elevada de la paret, sense modificar recursos ni descoberta.
- El fanal sud es descartava amb l'ordre anterior de cerca i les reserves de boca. Ara es prioritza el sector sud i s'amplien alternatives angulars, mantenint lliure la franja del pas. A sala 05 hi ha un fanal al sector sud, desplaçat lateralment respecte de la boca; no s'ha col·locat dins l'accés per ocupar el punt cardinal exacte.
- Nova room_overhang: visera rocosa que entra fins al 20% del radi local des del mur cap al centre, als trams del fons i laterals posteriors. És profunditat radial, no cobertura exacta del 20% de l'àrea. Perfil amb gruix, cara inferior i mateixa textura de paret; es redueix suaument abans de la vora frontal baixa. Es conserva el pas inferior de les boques i el centre obert. Primer ajust visual descartat perquè produïa làmines laterals fins al frontal; corregit el taper i no s'uneixen trams amb profunditat nul·la. No s'han activat les antigues estalactites geomètriques.
- Proposta nova generada amb ImageGen integrat: docs/referencies/proposta_estalactites_pixel_art_v1.png, full de nou grups de roca penjants, tones d'òxid i fons transparent. Prompt complet i procedència al fitxer Markdown del mateix nom. Proposta visual sense integrar, pendent de valoració d'Albert; cap PNG anterior editat ni substituït.
- Verificat tall_room_layout_check.gd: cinc sales, llums proporcionals fora de boques, fanal al sector sud de sala 05, punts de visera finits i profunditat màxima 20% del radi local. Arrencada i revisió gràfica reals a sala 05: sense tub de galeria sobre el mur posterior, fanal sud lateral i visera visible. Captura referencies/visera_fanal_sud_20261128.jpg. git diff --check correcte. La transició dels extrems de visera i la cobertura de llum continuen pendents de valoració; altres llavors, túnel amb l'explorador dins i exportació no comprovats visualment en aquesta fita. Limitacions prèvies de rendiment i importació d'imatges conservades.

### Pilot de volum d'estalactites a sala 05 — 28/11/2026

- Albert autoritza provar un grup petit de volum real sota la visera de sala 05, amb llum inferior, conservant la representació final 2D. pilot_ceiling_teeth genera fins a set peces facetades amb llavor fixa, radis i llargades variades. Bases interpolades sobre la mateixa cara inferior del sostre, amb penetració de 0.35 unitats; puntes almenys quatre unitats per sobre del perfil inferior de cada arc. Només sala 05; resta de sales sense estalactites noves.
- Reutilitzada la textura i el material oxidat del mur. Lluminària càlida d'autoria acostada sota la visera i llum rebotada suau sense emissió de la roca. Ombres sobre els sòlids d'autoria, conservant el render estàtic en memòria cau, la projecció 2D i les dades de navegació. La proposta de PNG anterior queda conservada com a referència i no s'ha integrat ni retocat.
- La comprovació visual inicial va detectar peces amagades per la mateixa visera. Bases desplaçades al 99% del segment entre coronament exterior i vora interior i llargades ajustades a 10–17 unitats, mantenint pas lliure. Revisió gràfica final a sala 05: puntes visibles sota la vora del fons; contrast encara discret, pendent de valoració d'Albert. Captura referencies/estalactites_volum_pilot_s05_20261128.jpg. Visor obert amb aquesta prova.
- Verificat tall_room_layout_check.gd ampliat: recompte acotat, determinisme, coordenades finites, bases exactament interpolades sobre la visera i puntes fora del pas. Arrencada completa exit 0; sense errors de script al registre visual. git diff --check correcte. Limitacions prèvies de rendiment, importació d'altres imatges i exportació continuen vigents; no s'ha comprovat moviment sota aquest grup ni altres llavors. Següent pas: valoració d'Albert de forma, contrast i encaix abans d'estendre el pilot.

### Més lectura d'estalactites i roca superior — 28/11/2026

- Albert demana més visibilitat de les estalactites i canviar la part fosca superior. Pilot limitat a sala 05: llargades 13–21, radis 2.3–3.5, cares amb to mineral més clar. Mateixes arrels encastades, límit inferior del pas, recompte i llavor.
- Visera amb cara inferior i cantell menys enfosquits pel tint de vèrtex. Reforçada la llum inferior i la llum rebotada d'autoria. Per conservar la textura en l'ombra profunda, el material afegeix una contribució ambiental del mateix albedo a la roca alta i a les peces del pilot; és una aproximació artística d'il·luminació indirecta mitjançant EMISSION, sense il·luminar altres objectes. No és GI física. Paràmetres per defecte a zero a altres sales; boques baixes i paviment exclosos de la contribució d'alçada. Cap PNG retocat.
- Verificat tall_room_layout_check.gd amb nou volum i pas lliure, exit 0. Revisió gràfica real a sala 05: puntes més grans i clares, textura superior més llegible, centre i boques encara foscos. Captura referencies/visera_estalactites_mes_visibles_20261128.jpg; visor actualitzat i obert. git diff --check correcte; sense errors de shader observats. Contrast provisional pendent de valoració. Resta de llavors/biomes, exportació i moviment sota el grup no validats; limitacions prèvies d'importació i rendiment conservades.

### Silueta més marcada de les estalactites — 28/11/2026

- A petició d'Albert, el pilot de sala 05 augmenta llargades a 21–30 unitats i radis a 3.3–4.6, conservant el límit de quatre unitats sobre el perfil de pas. Cares amb contrast angular de tint (0.62–1.5) per distingir facetes il·luminades i ombrívoles. No s'ha augmentat el nombre ni canviat arrels, visera o PNG.
- Verificat tall_room_layout_check.gd: exit 0, determinisme, bases encastades i pas lliure preservats. Revisió gràfica real a sala 05: siluetes més llargues i amples amb facetes més contrastades. Captura referencies/estalactites_mes_marcades_20261128.jpg; visor obert. git diff --check correcte. Abast limitat al pilot, sense prova nova de moviment ni altres llavors; limitacions prèvies conservades. Següent pas: valoració d'Albert de la presència de les peces.

### Separació visual d'objectes i color d'estalactites — 28/11/2026

- Albert demana revisar objectes superposats i canviar el color de les estalactites. Identificada decoració d'escletxes/vetes dibuixada amb desplaçament fix respecte dels minerals sense comprovar la resta de peces. Ara cerca un punt alternatiu acotat amb caixes en la projecció isomètrica, reserva de roques, ambient, flora/fauna inicial, minerals, fanals i escletxes ja col·locades. Sense punt lliure s'omet només aquesta marca decorativa, sense tocar el jaciment minable ni col·lisions. Consultes desades en memòria cau limitada, amb invalidació per dades i projecció.
- Nou prop_spacing.gd per comparar caixes visuals després de comprimir l'eix vertical: la distància lògica sola no garanteix separació al dibuix. S'aplica a la col·locació de noves roques, ambient i reserves de nous emplaçaments. Reserves de grava interior al voltant de formacions ampliades a 24 unitats. Les sales poden tenir menys decoració quan no hi ha espai. No s'han desplaçat obstacles de desaments existents ni unitats per corregir una captura; les reserves s'apliquen a noves col·locacions i les escletxes són presentació sense estat jugable.
- Estalactites del pilot de sala 05 amb saturació reduïda (0.08) i tint mineral gris fred, separat del vermell d'òxid del mur; mateix PNG, volum, arrels i il·luminació. Cap imatge retocada.
- Verificat prop_spacing_check.gd amb casos on dos centres allunyats encara superposen els sprites en ISO i 50 mostres acotades de distribució. tall_room_layout_check.gd comprova addicionalment absència d'interseccions de les caixes de roques i ambient de les cinc sales actuals, i conserva les verificacions de sostre, puntes i fanals. Tots dos passen, arrencada completa exit 0. Revisió gràfica real a sala 05: eliminada superposició de marques sota el mineral central, pedres separades i estalactites grises visibles. Captura referencies/separacio_objectes_estalactites_grises_20261128.jpg. Visor obert; git diff --check correcte.
- Limitacions: caixes conservadores, no silueta exacta per píxel; no s'ha auditat la totalitat de sprites d'altres biomes, desaments antics ni fauna en moviment. Les 50 mostres validen el separador, no 50 campanyes completes. Limitacions de rendiment, importació i exportació anteriors conservades. Següent pas: valoració d'Albert del color i de la densitat resultant.

### Estalactites oxidades i distribució irregular — 28/11/2026

- Albert rebutja el gris i la fila uniforme. Pilot de sala 05 retornat a la mateixa textura, saturació (0.42) i tint oxidat del mur, amb brillantor més baixa (0.68) i contribució ambiental moderada (0.6). Eliminat el contrast angular exagerat; normals i llums continuen modelant el volum. Cap PNG modificat.
- La selecció ja no recorre la vora en ordre: candidats interpolats sobre la superfície real de cada tram de visera, amb profunditat variable 0.82–0.995 i posició al llarg del tram variable. Barreja determinista per llavor i separació entre arrels. S'amplia als laterals posteriors amb sostre suficient, conservant el frontal lliure. Set peces de tres bandes de llargada (6–10, 12–18, 21–29 unitats), radis proporcionals, inclinacions diferents i límit inferior del pas intacte. Algunes peces més endins queden parcialment ocultes pel sostre.
- Verificat tall_room_layout_check.gd: determinisme, recompte, bases interpolades sobre trams i profunditats, pas lliure, variació de llargada superior a vuit unitats i de profunditat superior a 0.05. Arrencada completa exit 0 i revisió gràfica real a sala 05: to oxidat fosc, peces petites i grans repartides al fons i laterals, sense la fila grisa anterior. Captura referencies/estalactites_oxidades_irregulars_20261128.jpg; visor obert. git diff --check correcte. Només pilot actual; intensitat i distribució pendents de valoració d'Albert, altres llavors, exportació i moviment sota el grup no comprovats. Limitacions prèvies conservades.
# Revisió 28/11/2026 — sala petita, boques i fanals

- Recompte de fanals segons superfície projectada real del paviment del visor, amb llindars provisionals: 1/2/3/4. La sala 04 de la llavor 134050 queda amb un fanal; les cinc sales tenen 2/1/3/1/3. Candidats separats de boques i formacions. Exclusió final de pedretes segons rectangles de sprite de fanal i atlas, incloent la base.
- Foscor del paviment limitada al llindar i profunditat interior; eliminada l'extensió cap al terra de la sala i l'ampliació lateral obliqua. Tint verd mineral discret dins el túnel només per galeries recorregudes (`completed_gallery_traces`), sense revelar dades desconegudes. És una capa artística de color, no una font física de llum.
- Les làmines sobre S04-B13 provenien de plecs petits de les espatlles del mur. Normals calculades amb un tram més ampli i orientació pel sentit del polígon; relaxació local dels trams sòlids abans d'extrudir, preservant mostres de l'arc i els peus. Corona elevada suavitzada. Cap imatge modificada.
- Verificat amb Godot 4.7.2 headless: `tall_room_layout_check.gd` i `wall_mass_check.gd`, marcadors de pas i cap error de script. Comprovats recompte, separació fanal/pedres, geometria vàlida, progressió de foscor i vuit orientacions. Revisió gràfica interactiva real de sala 04 amb cobertes i visera activades: un fanal, base lliure i sense la pila anterior de làmines verticals. Captura `referencies/sala04_fanal_unic_boques_interior.jpg`. `git diff --check` correcte.
- Limitacions: validació d'aquesta fita en les cinc sales de prova, llavor 134050; no bateria completa de campanya ni exportació. Persisteixen avisos previs d'importació d'imatges de formacions. La transició obliqua de l'intradós encara pot llegir-se com un tall fosc; pendent de valoració visual d'Albert. Següent pas: contrastar boques laterals en altres llavors i en moviment, sense tornar a estendre la foscor sobre la sala.
# Revisió 28/11/2026 — visera més ampla i escala de l'explorador

- Visera del visor ampliada del 20% al 32% del radi local, conservant el frontal obert. Pilot de sala 05 augmentat de set a fins a setze estalactites, amb separació mínima, tres bandes de mida, profunditat i posició irregulars i arrels encastades. Mateix material oxidat; cap PNG modificat.
- Corregit el límit `min(zoom*0.28,1.6)` de l'astronauta isomètric: ara escala linealment amb el terra a tots els zooms. Abans, a partir de zoom 5.71, deixava de créixer amb la sala i semblava canviar de proporció. El marcador de mapa conserva el seu comportament propi. Sense canvis a posició, simulació ni reserves.
- Verificat `tall_room_layout_check.gd` amb Godot 4.7.2 headless: escala relativa constant als zooms 0.5, 2, 4, 6, 8 i 9; recompte de 10–16 peces al pilot, determinisme, arrels, espai inferior, geometria i fanals. Revisió gràfica real de sala 05 amb visera i estalactites ampliades; captura `referencies/visera32_estalactites16_s05.jpg`. Algunes peces queden parcialment ocultes pel sostre, coherent amb la profunditat.
- Limitacions: astronauta comprovat numèricament, sense prova gràfica de desplaçament en aquest visor; pilot d'estalactites encara només a sala 05. Llavor de comprovació 134050; falta valorar altres llavors i moviment. Següent pas: valoració visual d'Albert abans d'estendre el grup a altres sales.
# Revisió 28/11/2026 — fanal nord-oest, cobertes i lluentor mineral

- Corregida l'exclusió massa profunda de fanals davant les boques (abans mínim 38 unitats): reserva actual segons amplada, mínim 22, marge lateral 7. Cerca addicional sobre altres vèrtexs del mateix sector si el punt extrem no serveix; insets fins a 60. Es conserva comprovació de pas, objectes i base lliure. Llindar provisional per quatre fanals baixat a 10000 unitats de superfície projectada; sala 04 continua amb un. Sala 05 manté tres fanals, ara distribuïts al nord-oest, nord-est i sud.
- Els tubs de galeria i les seves contribucions de llum deixen de superposar-se a cobertes: l'ocultació depèn que la galeria estigui tapada i no de si el jugador està en una sala. Amb coberta opaca els tubs queden ocults també quan el jugador entra al túnel. La vista diagnòstica sense cobertes conserva el dibuix anterior; no s'han eliminat fixtures ni descoberta.
- Nova capa additiva `mineral_radiance.gd` després de la il·luminació: ressaltar píxels càlids de les vetes del jaciment amb pols suau. Només jaciments visibles i no recollits, amb les exclusions de boca i paret frontal; no revela recursos desconeguts ni altera PNG, hitbox o recompensa. No és llum física ni s'aplica a totes les pedres decoratives.
- Verificat Godot 4.7.2 headless amb `tall_room_layout_check.gd`: nord-oest present a sala 05, absència de solapament fanal/pedres i regla de coberta invariant canviant posició sala/túnel. Revisió gràfica real sala 05: sector superior esquerre il·luminat, jaciment amb vetes ressaltades i cap tub sobre el sostre. Captura `referencies/fanal_nord_oest_minerals_20261128.jpg`. Arrencada sense errors de script/shader; avisos d'importació previs conservats. No s'ha fet travessa interactiva completa ni exportació; proves sobre llavor 134050. Següent pas: valorar intensitat de lluentor i ubicacions en altres llavors.
# Revisió 28/11/2026 — cantells de roca i boques orgàniques

- Albert demana evitar talls rectes de roca i boques amb aspecte d'arc construït. Perfil superior nou: volta menys semicircular, cim desplaçat i ondulacions àmplies deterministes segons la posició de la boca. Peus i amplada es conserven; dades transitables i eixos de galeria no canvien.
- Suavitzat d'alçades també als trams frontals baixos per fer gradual la transició amb murs alts. Cara interior subdividida en vuit franges amb bombament moderat (màxim 1.8 unitats), nul als peus i a la corona; desplaçament compartit entre trams adjacents. Es conserva l'obertura del frontal, sense reconstruir ni modificar PNG.
- Verificat Godot 4.7.2: `wall_mass_check.gd` amb comprovació de peus nuls, sostre positiu i asimetria del perfil nou; `tall_room_layout_check.gd` després del canvi d'alçades. Arrencada gràfica i revisió real sala 05 després de subdividir les cares: boques irregulars i cantells més suaus; captura `referencies/boques_irregulars_parets_suaus_20261128.jpg`. Sense errors de script observats; avisos d'importació previs conservats.
- Limitacions: algunes capes de roca mantenen arestes planes curtes, no s'ha convertit tota la roca en una superfície llisa. Revisió sobre llavor 134050; no exportació ni travessa completa. Següent pas: valoració visual i comprovació de boques laterals en altres sales.
# Revisió 28/11/2026 — silueta aleatòria pròpia de cada boca

- Substituït el perfil compartit amb només una fase variable per una recepta aleatòria estable per boca. Alçada relativa, volta plana o apuntada, arrodoniment, asimetria, lòbuls i entrant de roca varien independentment. Identitat derivada de llavor de sala, galeria i centre; reconstruir la sala no canvia l'obertura. La recepta es conserva en les dues passades de generació del mur.
- Peus exactes i amplada/eix del pas conservats. Alçada visual limitada a 0.92 vegades l'amplada; cap recurs PNG modificat ni canvi en transitabilitat o graf.
- Verificació headless Godot 4.7.2: 50 receptes amb siluetes diferents, mostres deterministes, alçades finites i acotades, peus nuls i espai central; `wall_mass_check.gd` i `tall_room_layout_check.gd` correctes. Revisió gràfica real sala 05: boca central baixa amb entrant i boques laterals amb siluetes diferents. Captura `referencies/boques_random_llavor_20261128.jpg`. Validació gràfica limitada a aquesta llavor i angle; exportació i travessa completa pendents. Següent pas: valoració de la varietat per Albert.
# Revisió 28/11/2026 — sorra de contacte i llum de boques conegudes

- Nova geometria de sorra `object_sand.gd`: vel de sediment amb vora irregular sota roques, formacions i jaciments; grans pixelats al voltant i petita capa sobre la base del sprite. Malla en memòria cau per llavor, emplaçament i amplada, proporcional al zoom; cap imatge original retocada ni col·lisió alterada. No s'aplica a fauna mòbil.
- Feix de terra blau turquesa molt més visible des del llindar de les boques amb galeria recorreguda o amb tram descobert. Llum de contrast a la roca del voltant en el visor de cinc sales. La foscor continua sense sortir sobre la sala; només la llum s'estén cap enfora. Les boques encara desconegudes no reben l'efecte. La il·luminació es calcula només per les sales presents al visor, evitant generar murs de les altres sales ocultes.
- Verificat `wall_mass_check.gd` i `tall_room_layout_check.gd` amb Godot 4.7.2: perfils aleatoris, foscor interior, malles finites, separació i activació de llum només per identificadors coneguts. Revisió gràfica real sala 05: feix clar al fons i a l'esquerra, boca desconeguda dreta fosca; gra de contacte sota els objectes. L'últim reforç de densitat del sediment és un ajust visual posterior a aquesta captura. Limitacions: intensitat cromàtica pendent de valoració d'Albert, sorra encara només als sprites de roca/formacions/jaciments, no exportació ni travessa completa. Següent pas: afinar acumulació segons escala dels diferents sprites.

Comprovació final posterior al reforç de sorra: repetit `tall_room_layout_check.gd` sense errors de script i revisió gràfica del resultat actualitzat. Captura `referencies/sorra_contacte_boques_llum_20261128.jpg`; visor obert a sala 05.
# Revisió 28/11/2026 — llum integrada i tractament a totes les sales del visor

- Naturalitzat el feix: to pàl·lid poc saturat en lloc del turquesa intens, menys opacitat, vores difuses amb variació discreta i abast exterior reduït. Pic de llum situat dins el llindar, amb la mateixa direcció de la galeria. Contribució de llum ambiental més localitzada.
- La boca esquerra obliqua tenia el senyal només sobre el paviment, que quedava ocult pel brancal i semblava desplaçat avall. Afegida reflexió subtil dins la silueta exacta de l'obertura, derivada de la mateixa recepta aleatòria del mur; la llum es llegeix també dins la boca, no només com una taca exterior. Es manté la comprovació de descoberta.
- Eliminada la limitació d'estalactites només a sala 05: totes les cinc sales del visor reben visera del 32%, grups de fins a setze peces amb llavor pròpia, material i llum de la roca alta. Les boques aleatòries, sediment, minerals i criteris de fanals ja eren compartits. Aquesta extensió és del visor procedural actual; no s'ha substituït el render antic de campanya ni els altres biomes.
- Verificat `tall_room_layout_check.gd`: totes cinc amb grup no buit, màxim setze i determinisme segons llavor; garanties prèvies de passos, alçades i fanals conservades. `wall_mass_check.gd` correcte després de naturalitzar el feix. Cap PNG modificat. Revisió gràfica real inicial de sala 05 confirma to menys saturat i feix més curt; la reflexió interna és l'ajust posterior. Falta revisió interactiva de campanya i exportació. Següent pas: valorar el resultat del visor abans de migrar el render de campanya.

Ajust posterior per a boques obliqües: intradós de les boques conegudes amb tint de llum rebotada, sobre la geometria real, per evitar que la cara fosca tapi tota la reflexió de la capa de terra. Memòria cau de murs i cobertes invalidada només quan canvien identificadors de galeries descobertes/recorregudes, món o nivell. Repetit `tall_room_layout_check.gd` correcte. La lectura gràfica d'aquest últim tint encara s'ha de valorar.
# Revisió 28/11/2026 — grups naturals i lectura de boques ocultes

- Estalactites repartides en fins a tres grups separats; 3–5 candidats per grup quan hi ha espai. Majoritàriament curtes, amb un accent llarg per grup, bases eixamplades, curvatura variable, puntes descentrades i alguns extrems trencats. To oxidat conservat amb una mica més de llum rebotada per llegir les cares. Totes cinc sales del visor; cap PNG alterat.
- Llum de boca adaptada a orientació: més reforç a laterals i frontals. Una boca visible en una sala descoberta ja pot tenir llum sense haver recorregut el túnel. No es descobreixen el recorregut ni les sales veïnes. Invalidació de la memòria cau també quan canvia el conjunt de sales descobertes.
- Coberta amb retall local a la corona dels extrems coneguts amb mala orientació, preservant laterals i la resta del túnel. Les parets/cobertes que encara oculten una boca coneguda poden atenuar-se localment amb el mateix test de geometria i profunditat que protegeix el jugador. Sense transparència global ni canvis de transitabilitat.
- Verificat Godot 4.7.2 headless: `tall_room_layout_check.gd` (grups, determinisme, recompte, peus i passos), `covered_gallery_check.gd` (vuit orientacions, coberta desconeguda intacta, retall local conegut i centre intacte), `wall_mass_check.gd` (perfils, ombra i reforç segons orientació). Revisió gràfica real sala 04: grups amb buits i formes variades; captura `referencies/estalactites_grups_s04_20261128.jpg`. Comprovada sala 03 abans de l'últim ajust de transparència local. Limitacions: només visor de cinc sales, llavor 134050; campanya, exportació i moviment complet pendents. Següent pas: valorar boques frontals i densitat de grups amb Albert.

Revisió gràfica final de sala 03 després del retall i l'atenuació: S03-B09 i S03-B12 es reconeixen amb llum al llindar i obertura local malgrat la paret frontal. Captura `referencies/boques_frontals_visibles_s03_20261128.jpg`. Visor deixat obert en aquesta sala.
# Revisió 28/11/2026 — la llum no transparenta la roca

- Albert rebutja que es vegi la llum a través de parets atenuades per indicar boques. Eliminades les boques de la llista de motius que fan transparent la paret/coberta. Es conserva la protecció visual existent per a jugador i objectes, el retall real de coberta i la llum dins del pas visible.
- Repetit `tall_room_layout_check.gd` amb Godot 4.7.2, correcte. Cap PNG modificat ni canvi de descoberta/transitabilitat. Aquesta revisió preval sobre l'atenuació automàtica de roca per boques del canvi anterior.

Revisió gràfica real sala 05: la roca esquerra torna a ser opaca i amaga el feix; la llum de la boca del fons continua visible dins del pas. Captura `referencies/boques_sense_transparencia_llum_20261128.jpg`.
# Revisió 28/11/2026 — menys llum de fanals i contrast a les boques

- Reduïda la contribució dels fanals al 58% de l'anterior i radi de llum de 52 a 40 unitats al visor (de 38 a 32 al render habitual). Halo de terra de 0.14 a 0.08. Intensitat per font controlada per alfa del color al shader; llums de boca, minerals i altres fonts no reben la reducció dels fanals. No es modifica la imatge del fanal ni la seva ubicació.
- Afegida contribució local de reflexió al cantell rocós visible de boques conegudes laterals/frontals. La roca continua opaca: no es recuperen les finestres de transparència rebutjades. Una boca físicament tapada encara no mostra tot l'interior; el reforç marca la zona d'accés sobre el cantell existent.
- Verificat Godot 4.7.2 headless `tall_room_layout_check.gd` i revisió gràfica real a sala 02 després d'arrencar el render: menys saturació de llum càlida al paviment i més contrast de cantells d'entrada. Captura `referencies/contrast_fanals_boques_s02_20261128.jpg`. `git diff --check` correcte. Avisos d'importació previs conservats; cap error de script observat. Limitacions: llavor 134050, sense travessa completa ni exportació; visibilitat geomètrica frontal encara parcial. Següent pas: valoració de la intensitat per Albert.
# Revisió 28/11/2026 — unió del túnel i feix cap a la galeria

- La coberta encara emprava un arc genèric i no llegia el perfil aleatori de la boca. Ara extreu les mostres reals del sostre de l'obertura i la profunditat exterior del mur; el revestiment del túnel interpola aquest perfil. L'inici de la coberta conserva la posició sobre el terra de la galeria i solapa 0.75 del gruix dins del mur; no es trasllada tot el túnel a la cara externa, cosa que el separava del paviment corbat. Transició gradual segons profunditat exterior.
- Nou feix exterior per boques conegudes laterals/frontals, dins el mateix render de profunditat de la coberta. Surt des de la cara externa real seguint l'eix cap a fora, amb nucli clar i vores atenuades. El retall local de sostre s'allarga segons gruix del mur per deixar veure el tram de sortida. No hi ha finestres de transparència a la roca. És una malla artística de llum amb prova de profunditat, no un canvi a un món jugable 3D.
- Retirat el reforç addicional que només il·luminava el cantell rocós. La il·luminació anterior del terra interior i els fanals atenuats es conserven; cap PNG modificat.
- Verificat Godot 4.7.2: `covered_gallery_check.gd` amb vuit orientacions, perfil de collar conegut, inici sobre el paviment, feix nul per desconegudes i projecció exterior del feix; `tall_room_layout_check.gd` correcte amb les cinc sales. Revisió gràfica real sala 02: feixos visibles als trams exteriors S02-B22 i S02-B13, sense tornar transparent la paret. Captura `referencies/unio_tunel_feix_exterior_s02_20261128.jpg`. Limitacions: el contorn dels retalls és facetat i pot necessitar afinament visual; llavor 134050, només visor, sense travessa completa ni exportació. Següent pas: valoració d'Albert de la unió i intensitat exterior.
# Revisió 28/11/2026 — roca contínua, llindar integrat i llum interior

- La instrucció més recent d'Albert preval sobre el feix exterior: eliminada la malla de llum del tram exterior del túnel i escurçat el retall de coberta al collar interior. Les boques d'esquena no projecten aquell feix sobre la part de fora. La llum del llindar comença a la cara interior, no s'estén cap a la sala més enllà d'aquesta i conserva la descoberta com a condició.
- Corregida la separació visera/mur: l'arrel de la visera segueix `outer_heights` de la corona exterior engruixida, en lloc d'una alçada interior diferent. Eliminats multiplicadors de color propis de visera (fins a 1.45): paret i visera comparteixen blanc de vèrtex i mateix material rocós. To de llum de boca càlid i de menys intensitat, retirant l'aspecte verd/gris de pegat.
- Obertures amb ondulacions menys agressives, mantenint receptes diferents per llavor. Intradós excavat en quatre franges arrodonides, amb llavis compartits amb la paret i recessió moderada; sense marc ni PNG afegit.
- Verificació Godot 4.7.2: `covered_gallery_check.gd`, `tall_room_layout_check.gd` i `wall_mass_check.gd` correctes. Revisió gràfica real sala 05 (to continu i boca menys plana) i sala 02 (sense els feixos blancs exteriors). Captures `referencies/roca_visera_integrades_s05_20261128.jpg` i `referencies/boques_llum_interior_s02_20261128.jpg`. `git diff --check` correcte. Limitacions: visor de cinc sales i llavor 134050; boques frontals poden quedar parcialment ocultes per roca opaca. Exportació i travessa completa no comprovades. Següent pas: valoració de la integració cromàtica per Albert.
# Revisió 28/11/2026 — feix interior més evident

- Albert demana que el feix indiqui clarament el camí. Reforçada la malla del feix interior (guany 0.24 a 0.54, alfa màxima 0.88), nucli amb to ambre clar, vores suaus i reforç interior de silueta moderat. Contribució de font de boca de 0.60 a 1.0. Mantinguts l'inici al llindar interior, la descoberta i les parets opaques; no es recupera el feix exterior eliminat.
- Verificat Godot 4.7.2 `wall_mass_check.gd` i `tall_room_layout_check.gd`, correctes. Revisió gràfica real sala 05: camí de S05-B12 més lluminós i diferenciat del paviment, sense tint verdós. Captura `referencies/feix_interior_marcat_s05_20261128.jpg`. Límit: la roca continua ocultant físicament les boques vistes d'esquena; el reforç no travessa parets. Només visor actual; exportació i travessa completa pendents.

# Revisió 28/11/2026 — feixos visibles a les boques frontals de sala 03

- El feix anterior quedava enterrat sota la silueta del mur frontal. Ara surt del llindar cap al paviment INTERIOR de la sala, amb abast adaptat a l'orientació (2.2–4.5 amplades de boca), nucli ambre i vores difuses. La font de reflexió també es desplaça cap al terra interior. La malla s'acota al polígon interior; no es recuperen transparències de roca ni feixos sobre la coberta exterior del túnel. La foscor continua progressant només cap endins del túnel.
- Tractament compartit de les boques conegudes del visor. Revisió gràfica real amb Godot 4.7.2 a sala 03: feixos clarament visibles de S03-B09 i S03-B12 sobre el terra de sala, ocults per la roca on correspon. Captura `referencies/feixos_terra_interior_s03_20261128.jpg`; visor obert en aquesta sala. Cap imatge d'asset modificada.
- Verificat `wall_mass_check.gd` i `tall_room_layout_check.gd`, correctes, i `git diff --check`. Avisos previs d'importació d'imatges conservats; cap error de script observat. Limitacions: cinc sales del visor, llavor 134050; campanya, exportació i travessa completa pendents. Abast i intensitat artístics provisionals; següent pas: valoració d'Albert del senyal a les entrades frontals.

# Revisió 28/11/2026 — feixos més suaus

- Albert aprova la idea dels feixos però els considera massa forts. Reduït el guany de la malla a la meitat (0.72 a 0.36, alfa màxima 0.50) i la font de llum al 55%; mateix abast i direcció per conservar la lectura del camí. Cap asset d'imatge modificat.
- Verificat `wall_mass_check.gd` amb Godot 4.7.2 i revisió gràfica real de sala 03: els dos feixos continuen visibles, amb paviment llegible i sense el nucli blanc cremat. Captura `referencies/feixos_suaus_s03_20261128.jpg`. Abast: visor de cinc sales; exportació i campanya no comprovades. Següent pas: valorar aquesta intensitat amb Albert.

# Revisió 28/11/2026 — instal·lació de llums durant la primera travessa

- Boques orientades cap a càmera: focus desplaçat des de la sala fins més endins del llindar, amb continuïtat del feix al terra del pas. Es conserven la intensitat suau, les parets opaques i la coberta exterior sense feix. Revisió gràfica real sala 05: `referencies/boca_feix_mes_endins_s05_20261128.jpg`.
- Nova instal·lació automàtica en punts estables de la galeria. En passar-hi per primer cop, el moviment s'atura 0.65 segons amb el cartell «Instal·lant llum» i barra; s'encén la peça i es reprèn la ruta pendent. Funciona en ambdós sentits i conserva instal·lacions parcials. Les galeries ja completades es consideren instal·lades, inclosos desaments antics; cap pausa repetida. Sense cost de material en aquesta primera versió, valor provisional.
- Punts calculats sobre la polilínia lògica completa, amb marges als extrems i exclusió de sales; no es recalculen amb cada fragment descobert. L'estat `gallery_lights_installed` es desa per estrat amb índex de galeria i llum. Compatible amb estrats/desaments anteriors sense el camp nou. Canvi d'estrat, nova expedició i restauració cancel·len la tasca temporal. Cap instal·lació revela un tram desconegut ni marca la galeria completada.
- Fonts de galeria locals més fortes (radi 38, guany 1.45) a les peces instal·lades, en lloc de fonts disperses cada dotze vèrtexs. Sota coberta només es dibuixen al tram ocupat i a prop del jugador, abans de composar la coberta: des de dins de la sala no reapareixen sobre el sostre. Reutilitzats els PNG D aprovats, sense editar-los. Integració als dos bucles de moviment (joc i visor).
- Proves Godot 4.7.2: `gallery_light_installation_check.gd` verifica punts estables, recorregut invers, pausa/represa, idempotència, instal·lació parcial serialitzada, desaments antics i cap revelació de ruta; `tall_room_layout_check.gd` i `wall_mass_check.gd` correctes. `git diff --check` correcte. Revisió gràfica real amb muntatge de prova aturat a mig progrés i amb llum encesa: `referencies/installant_llum_galeria_20261128.jpg` i `referencies/llum_instalada_galeria_20261128.jpg`. La barra s'ha afinat després amb color ambre. Avisos previs d'importació d'imatges conservats.
- Limitacions: la composició visual s'ha comprovat al visor amb estat de prova preparat; la pausa i la represa s'han executat en prova automatitzada. No s'ha fet una expedició completa interactiva ni una exportació. Següent pas: provar el ritme de les pauses durant una primera travessa jugada i valorar intensitat dins del túnel. Visor normal deixat a sala 05.

# Revisió 28/11/2026 — contrast intermedi dels feixos de boca

- Albert troba massa apagats els feixos suaus. Guany de malla de 0.36 a 0.46 (+28%), alfa màxima 0.62 i font local de 0.55 a 0.68. Es conserva l'origen més endins de les boques de cara i l'abast existent; no s'incrementen els fanals de sala ni les llums instal·lades del túnel. Cap PNG modificat.
- `wall_mass_check.gd` correcte amb Godot 4.7.2. Valors provisionals per trobar el contrast entre la versió massa forta i l'anterior massa apagada. Abast visual: visor actual; exportació i travessa completa no repetides. Següent pas: valorar aquesta intensitat a sala 05.

Revisió gràfica real a sala 05 després del reinici: focus del fons més clar dins del pas i feix lateral amb més presència al terra. Textura conservada; visor obert amb la intensitat intermèdia.

# Revisió 28/11/2026 — feix lateral i superposicions de roca

- Acostat el focus lateral al llindar (1.3 a 0.30 amplades) i escurçat l'abast addicional per orientació lateral; atac del feix continu al llindar per evitar una taca aïllada. Intensitat intermèdia conservada.
- Pedretes descartades quan la geometria real de paret n'oculta la silueta: comprovació en projecció i profunditat en tres punts del sprite, en lloc de dibuixar-les sobre la cara rocosa. Sala 02 passa de 25 a 20 fragments, sense canviar assets.
- Retirats taps anulars dels collars de túnel connectats a sala, que podien sobresortir com una placa. Arrodonida també la cara exterior del mur en vuit franges, com la interior, per reduir el panell pla damunt les boques d'esquena.
- Godot 4.7.2: `tall_room_layout_check.gd`, `covered_gallery_check.gd` i `wall_mass_check.gd` correctes. Revisió gràfica sala 02 confirma retirada de les pedres sobre el mur esquerre i focus més proper al llindar. El ressalt rectangular continuava parcialment visible abans de l'últim arrodoniment exterior; aquest últim canvi només s'ha comprovat amb prova de geometria i queda pendent de valoració visual. Només visor actual; exportació no comprovada. Següent pas: revisar de prop la cara exterior de S02-B09.

Ajust posterior: coberta contínua, sense ometre les cares de corona al collar conegut; el feix interior ja indica l'accés i no necessita aquella finestra de sostre amb vora recta. Repetides proves de galeria i sala correctes. Revisió gràfica general del visor feta; comprovació del ressalt final a gran zoom encara pendent.

# Revisió 28/11/2026 — direcció visual compartida, primera capa

Albert confirma la proposta com a direcció per a totes les sales i els altres biomes. Implementat cave_visual_style.gd amb sediment i ombres propis dels vuit perfils de profunditat, etiquetes discretes i contactes compartits. L'overlay comú comprimeix altes llums, redueix el tint additiu i aporta matís fred a ombres segons bioma. El sediment deixa de ser taronja fix; contactes sota objectes visibles i sorra a roques dels altres biomes. Paviment procedural amb variació ampla discreta. Material de roca del visor amb escala més gran i estrats suaus, sense editar PNG.

Identificadors Bxx i SALA xx sense caixes al visor; mateix estil a identificadors de la inspecció habitual, respectant descoberta. Cerca de paviment lliure per al nom de sala. Proves Godot 4.7.2 tall_room_layout_check.gd i gallery_light_installation_check.gd correctes. Revisió gràfica real sala 05: referencies/estil_compartit_s05_20261128.jpg, anterior a l'últim ajust de posició del nom, que també passa la prova de sala.

Primera capa comuna executable, no rèplica exacta del concepte. Llum, sediment i contactes integrats al codi compartit de biomes; la geometria nova de mur/visera continua al visor, sense migrar encara el render antic de campanya. Altres biomes pendents de revisió visual individual; exportació no executada. Següent pas: completar migració de geometria i validar cada bioma. Conservar assets originals i identitats procedurals.

# Revisió 28/11/2026 — murs i viseres al render habitual

Corregit l'abast dels cartells: Bxx es manté només al visor de proves, retirat de l'overlay normal. El render isomètric habitual usa ara el mur continu amb visera al 32%, estalactites per llavor, sediment i comprovació de profunditat del visor. Dues passades de roca abans/després dels objectes; no se superposen els arcs antics. Es conserven les màscares, coordenades i l'estat. Les cobertes de galeries segueixen essent el sistema previ de campanya, no s'ha migrat aquest render en aquesta fita.

Material compartit amb tint per als vuit perfils i neutralització del pigment taronja als altres biomes; les estalactites comparteixen el tint. Cache invalidada també en descobrir sortides. Sala sense cap boca descoberta: nova geometria tancada sense forats; una combinació de boques incompatible conserva el render anterior. Marge de boira VISUAL ampliat per no tallar la corona alta sobre sales escanejades, sense ampliar la descoberta real. Fonts de boca integrades també al render habitual. Llums de galeria no es componen mentre el jugador és dins d'una sala.

Verificat Godot 4.7.2: tall_room_layout_check.gd correcte; campaign_room_visual_check.gd amb projecció habitual, encaix exacte dels sockets, cinc sales per vuit materials i hash de món/descoberta intacte, inclòs mur sense portals. Revisió gràfica real amb muntatge aïllat que carrega dades del visor i desactiva la seva projecció; provats el primer material i el nivell 4 de la campanya del muntatge. Captura referencies/mur_campanya_altre_bioma_20261128.jpg. El muntatge no carrega ni desa perfils d'Albert. Errors inicials del cas sense portals corregits abans d'aquesta verificació.

Limitacions: revisió visual preparada, no expedició jugada ni exportació; resten validar tots els biomes amb món propi, transicions i rendiment durant descoberta. La geometria de campanya ja està connectada al sistema nou; textures de terra, cobertes i contingut encara necessiten poliment per assolir tota la imatge de concepte. Següent pas: revisar transicions sala/galeria i materials sobre nivells generats de cada bioma.

# Correcció d'Albert 28/11/2026 — conservar terra i imatges d'objectes

Conservar explícitament el terra anterior i els lots nous aprovats dels objectes. Retirada la modulació addicional d'estrats/color al paviment introduïda en la capa visual compartida; es tornen a passar els tints originals sense aquella variació. No s'han substituït textures de terra ni imatges d'objectes. room_prop_art.gd i les rutes environment_final/environment_hires continuen essent les anteriors. La finestra mostrava el muntatge temporal d'un altre bioma, no una partida modificada; tancat aquell muntatge i reobert el visor original a sala 05. La migració de murs/visera es conserva. Prova room_prop_art_check.gd executada; cap edició de PNG. Següent pas: polir geometria i llum respectant aquest terra i aquests objectes.

# Revisió 28/11/2026 — focus en coves oxidades, relleu i atmosfera

Albert ajorna els altres biomes i els seus possibles objectes nous. El treball visual actiu se centra en coves oxidades per acostar-les al concepte aprovat, conservant terra i imatges dels objectes.

Nou tractament oxide_polish, habilitat només al perfil 1 i compartit entre totes les seves sales i el render habitual: visera amb profunditat ondulada contínua dins del límit del 32%, cantell arrodonit en quatre bandes amb vores compartides. Estalactites en diferents profunditats del sostre, accents més curts (18–24) i reflexió més llegible, sense canviar peus de les boques ni passos. Material rocós amb reflexos ocres selectius i recessos de matís pruna; cap decal d'escletxa ni veta emissiva nova. Llum rebotada sota visera una mica més ampla i intensa només en aquest perfil.

Pols molt discreta animada dins dels feixos de boques conegudes: nou punts com a màxim per boca, acotats al paviment interior i dibuixats darrere de roca/objectes. No revela túnels ni canvia descoberta. Línies de cobertura de balises amagades només al visor visual (recuperables amb --show-test-signal); funció de balises del joc conservada. Cap canvi de terra, selecció d'assets, PNG o contingut dels altres biomes en aquest ajust.

Godot 4.7.2: wall_mass_check.gd i tall_room_layout_check.gd correctes, repetit el segon després de l'últim ajust de les estalactites. Revisió gràfica real de sala 05, sense errors de shader/script al log final; captura referencies/oxidades_visera_relief_20261128.jpg. git diff --check correcte. La imatge conceptual encara té una roca més esculpida i llegible; aquesta és una iteració, no equivalència final. Exportació i expedició completa no comprovades. Següent pas: afinar el relleu gran i la integració de les boques conservant els recursos aprovats. Visor obert a sala 05.

# Revisió 28/11/2026 — estrats en volum i arrels d'estalactita

Iteració limitada a oxide_polish: la superfície superior de visera es divideix en vuit bandes amb plecs espacials continus i extrems exactes a corona i llavi. Cares interiors/exteriors amb relleu suau per estrats, nul als extrems, preservant unions i obertures. Estalactites oxidades amb arrel més ampla i espatlla més plena, sense canviar llargada, ancoratge o distribució de la iteració anterior. Material barreja un 32% d'una mostra a escala més gran amb el detall existent i modera el microcontrast, per evitar que el soroll domini el relleu gran. Cap modificació de PNG, terra, objectes o altres biomes.

Godot 4.7.2: wall_mass_check.gd correcte; tall_room_layout_check.gd correcte i repetit després del relleu de mur. Revisió gràfica real sala 05, cap error de script o shader al log final; captura referencies/oxidades_estrats_volum_20261128.jpg. git diff --check correcte. Resta afinar la lectura del conjunt cap al concepte i revisar altres sales oxidades de prop; cap exportació ni recorregut interactiu complet. Següent pas: integració visual de les boques amb les capes de roca i contrast local de visera. Visor deixat a sala 05.
# Revisió 28/11/2026 — profunditat de boques oxidades

Nova iteració només de coves oxidades: intradós en vuit franges amb foscor progressiva cap al fons, preservant peus i encaix procedural. Feix interior amb extinció gradual, nucli frontal més estret i menys vel clar a la part alta de l'obertura. Transició triplanar més suau al material rocós per reduir unions de textura entre cares. Terra, PNG i selecció d'objectes conservats; altres biomes sense aquest tractament.

Verificat amb Godot 4.7.2: tall_room_layout_check.gd, wall_mass_check.gd i campaign_room_visual_check.gd correctes, incloent variants de boca, encaix i estat de món/descoberta intacte. Revisió gràfica interactiva de sala 02 amb el material final, sense errors de script ni compilació de shader al registre. Captura: referencies/oxidades_boques_profunditat_s02_20261128.jpg. git diff --check correcte.

Limitacions: no és una expedició completa ni prova d'exportació. El ressalt exterior prop de B09 encara requereix poliment visual; no es considera resolta tota la diferència amb el concepte. Següent pas: continuar integrant les cares exteriors i les unions sala/galeria sense tocar el terra ni els objectes aprovats.

# Revisió 28/11/2026 — continuïtat de les cares de roca

Poliment limitat a oxide_polish: les parets interiors i exteriors comparteixen normals als vèrtexs de les franges. L'orientació es calcula amb la tangent real del contorn, no només amb el vector de gruix, per evitar estiraments de textura als flancs estrets. Reflexió del relleu moderada per conservar una lectura contínua de la roca. La curvatura de les franges segueix aquesta orientació; extrems, peus i encaix de boques conservats. No s'han editat terra, PNG, objectes, llums ni altres biomes.

Godot 4.7.2: wall_mass_check.gd i tall_room_layout_check.gd correctes; campaign_room_visual_check.gd repetit amb el canvi final, cinc sales per vuit materials i estat de món/descoberta intacte. Revisió gràfica interactiva de sales 02 i 05, sense errors de script/shader al registre. Captures referencies/oxidades_unions_roca_s02_20261128.jpg i referencies/oxidades_unions_roca_s05_20261128.jpg. git diff --check correcte abans de documentar.

Limitacions: menor efecte de pegat als laterals, però el ressalt geomètric de B09 encara és parcialment visible. No s'ha canviat la coberta de galeria ni fet una expedició completa o exportació. Següent pas: arrodonir la silueta del ressalt i revisar les unions de corona amb visera, conservant passos i recursos aprovats. Visor deixat a sala 05.

# Revisió 28/11/2026 — arrodoniment exterior i corona

Afegit round_oxide_shoulders al render compartit de sales, només per oxide_polish. Suavitza el perímetre exterior i les alçades de corona per distància física (mostreig ponderat de 24 unitats), evitant que la densitat de punts de les boques creï plaques. Desplaçament exterior limitat a sis unitats, gruix mínim i reserva del contorn anterior si la triangulació falla; conserva interior, lower, sockets i perfil de cada obertura. Visera i estalactites es recalculen a partir de la corona final. Terra i imatges d'objectes intactes; altres biomes no reben aquest arrodoniment.

Godot 4.7.2: wall_mass_check.gd ampliat amb determinisme, contorn vàlid, límit de desplaçament, alçades/gruix mínims, interior i boques invariants i altres biomes intactes; correcte. campaign_room_visual_check.gd correcte després del canvi final. tall_room_layout_check.gd correcte amb l'arrodoniment exterior; repetit després del suavitzat de corona. Revisió gràfica interactiva de sales 02 i 05: referencies/oxidades_silueta_s02_20261128.jpg i referencies/oxidades_silueta_s05_20261128.jpg. Sense errors de script/shader als registres finals; git diff --check correcte.

Limitacions: la cara fosca de B09 encara es llegeix parcialment plana, tot i la millora de contorn/corona. No s'ha migrat ni modificat la coberta de galeria, ni comprovat exportació o expedició completa. Següent pas: revisar l'intradós i l'ombra d'aquesta cara, sense afegir llum exterior ni transparències. Visor deixat a sala 05.

# Revisió 28/11/2026 — visera ancorada a la corona interior

Diagnòstic visual per colors de cares i comprovació amb cobertes amagades: el pegat de B09 corresponia a la cara superior de visera superposada a la corona, no només a l'ombra de boca ni a la coberta del túnel. Retirats tots els interruptors i colors temporals de diagnòstic.

Només a oxide_polish, la visera comença ara al cantell INTERIOR de la corona, que ja té la seva pròpia tapa entre mur exterior i interior. Això evita estendre una segona superfície corbada sobre aquesta tapa. Part inferior també dividida en vuit franges amb curvatura suau i extrems compartits. Estalactites recalculades sobre aquesta superfície inferior per mantenir l'arrel encaixada; reserva lliure sobre el terra conservada. Sense canvis a llum, terra, PNG, coordenades transitables, obertures, descoberta, altres biomes ni cobertes de galeria.

Godot 4.7.2: tall_room_layout_check.gd correcte amb comprovació adaptada de l'ancoratge a l'intradós corbat; wall_mass_check.gd correcte; campaign_room_visual_check.gd correcte (cinc sales per vuit materials, sockets exactes i món/descoberta intactes). Revisió gràfica interactiva final sala 02 amb estalactites recalculades i cobertes actives: referencies/oxidades_visera_unio_corona_s02_20261128.jpg. Sense errors de script/shader al registre final; git diff --check correcte.

Limitacions: reduït el rectangle superposat de B09, però encara hi ha cares planes i unions visibles en alguns punts del conjunt; no equival a l'acabat final del concepte. Cap exportació ni expedició completa provada. Següent pas: revisar la lectura dels estrats i el contrast entre corona i paret a diverses llavors. Visor deixat a sala 02.

# Revisió 28/11/2026 — corona corbada i verificació en 50 llavors

La tapa entre mur exterior i interior, fins ara plana, passa a sis franges corbades només a oxide_polish. Vores compartides exactes i ondulació espacial ampla per integrar-la amb la visera, sense moure peus ni perfil de boca. Moderat el canvi cromàtic del shader entre cares superiors i verticals (ombres pruna i reflexos ocres menys contrastats). Cap edició del terra, PNG, selecció d'objectes o altres biomes.

Nova prova tests/oxide_seed_visual_geometry_check.gd: 50 mons generats de llavors 134050–134099, una sala de cada món alternant identitats. Resultat: 50 sales amb estil nou, zero reserves; contorns triangulables, malles i normals finites, arrodoniment determinista, perfil interior/boques i hash de món intactes. Aquesta bateria comprova dades i geometria, NO és una revisió gràfica de 50 sales. tall_room_layout_check.gd correcte amb el canvi final. Revisió gràfica interactiva final de sala 05; captura referencies/oxidades_corona_continua_s05_20261128.jpg. Cap error de script/shader al registre; git diff --check correcte.

Limitacions: encara hi ha algunes unions i cares visibles; el concepte continua sent l'objectiu, no un acabat assolit. Bateria sense exportació ni expedició completa. Següent pas: revisar visualment una selecció de sales de llavors diferents en projecció habitual, amb el muntatge aïllat per no tocar partides. Visor deixat a sala 05.

# Revisió 28/11/2026 — ondulacions i bandes cromàtiques de la referència

Albert demana explícitament aplicar les ones de paret, les estalactites i els colors variables de la referència codex-clipboard-4de5ee66. Només a oxide_polish: relleu de paret reforçat amb estrats ondulats en coordenades espacials, anul·lat als extrems compartits. El shader usa la mateixa fase espacial per alternar pigment de rovell i pruna amb vores ocres irregulars. Color mineral estàtic, no animació temporal ni línies de lava; els reflexos continuen locals i moderats. Estalactites amb radial més irregular i espatlla asimètrica, mantenint arrel, longitud i reserva sobre el terra. No es modifiquen terra, recursos d'objectes ni altres biomes.

Godot 4.7.2: tall_room_layout_check.gd i wall_mass_check.gd correctes amb el canvi final. Repetida oxide_seed_visual_geometry_check.gd: 50 mons, una sala per món, 50 sales amb geometria nova i zero reserves; malles finites, determinisme i dades del món intactes. Revisió gràfica interactiva real de sala 05, inclòs apropament posterior: referencies/oxidades_ones_colors_estalactites_s05_20261128.jpg. Sense errors de shader/script al registre final; git diff --check correcte.

Limitacions: les bandes i el relleu s'acosten més al concepte, però no en reprodueixen encara totes les formes ni l'acabat. Les 50 llavors són prova de geometria, no cinquanta revisions gràfiques. Cap exportació ni expedició completa provada. Següent pas: valorar amb Albert la intensitat de les bandes i la lectura de les ondulacions al zoom habitual, i comprovar visualment sales d'altres llavors. Visor deixat a sala 05.

# Revisió 28/11/2026 — bandes a tota la visera, parets i estalactites

Albert demana estendre l'acabat visible a la part baixa a totes les parets, tota la visera i les estalactites. Corregit el farciment del shader: l'emissió de llum rebotada es calcula DESPRÉS del pigment final, evitant que el color previ renti les bandes del sostre i de les formacions. Fase espacial inclinada contínua en XYZ per llegir també estrats sobre superfícies horitzontals. Relleu de parets, corona i part superior de visera comparteix fase; els extrems d'unió queden exactes. Les formacions oxidades utilitzen el mateix shader també fora del mode específic de dents pilot, quan existeix el material rocós. Terra, PNG i objectes aprovats intactes; efecte mineral limitat a oxide_polish.

Verificació Godot 4.7.2: tall_room_layout_check.gd correcte durant la iteració; amb el canvi final, oxide_seed_visual_geometry_check.gd correcte en 50 mons/50 sales, zero reserves, i campaign_room_visual_check.gd correcte en projecció habitual amb món/descoberta intactes. Revisió gràfica interactiva final sala 05: referencies/oxidades_estrats_tota_roca_s05_20261128.jpg. Cap error de script/shader al registre final; git diff --check correcte.

Limitacions: la intensitat visual continua depenent de les ombres i de l'orientació real de cada cara; no s'il·luminen totes les superfícies igual. La bateria de 50 llavors és de geometria, no revisió gràfica completa ni exportació. Resta polir unions visibles i revisar sales d'altres llavors visualment. Visor deixat a sala 05.

# Correcció d'Albert 28/11/2026 — visera i estalactites encara sense efecte visible

Albert assenyala que l'efecte encara no es llegeix a visera i estalactites; la revisió anterior no n'acreditava prou la visibilitat. Afegit reforç específic strata_focus: el canal UV marca les cares de visera/corona (superior, cantell i intradós) i el material de les formacions rep el mateix reforç. No s'utilitza alfa ni transparència. Contrast mineral pruna/ocre i farciment cromàtic més forts en aquestes peces; les parets ordinàries conserven els guanys previs. Estalactites oxidades amb brillantor 1.0, farciment 1.5 i sense l'atenuació addicional de tint, per fer visible la banda sota sostre. Valors de poliment provisionals per valorar amb Albert. Terra, objectes i altres biomes conservats.

Godot 4.7.2: tall_room_layout_check.gd, wall_mass_check.gd i campaign_room_visual_check.gd correctes durant la correcció. Últim ajust numèric de material comprovat en finestra real, sense errors de script/shader. Revisió gràfica de sala 05 i apropament de les formacions, amb bandes visibles a visera i als penjants esquerre/dret: referencies/oxidades_visera_estalactites_contrast_s05_20261128.jpg. git diff --check correcte. No s'ha repetit la bateria de 50 mons: aquesta fita canvia atributs de material i guanys, no la geometria o la generació.

Limitacions: intensitat més marcada pendent de valoració d'Albert; les peces petites sota ombra encara tenen menys lectura que les grans. Cap exportació ni expedició completa provada. Següent pas: afinar intensitat i transicions amb la referència, conservant la comprovació visual separada de compilació. Visor deixat a sala 05.

# Correcció prioritària d'Albert 28/11/2026 — retirar el lila

Albert rebutja explícitament el lila de la darrera captura i demana mantenir els colors de sala anteriors. Aquesta decisió preval sobre les anotacions prèvies que proposaven pigment pruna. Eliminat el pigment lila del shader rocós, tant a les parets com al reforç de visera/estalactites; substituït per terra marró càlid, mantenint rovell i ocre. Es conserven ondulacions, bandes, geometria i llegibilitat de les peces superiors. Terra, objectes, PNG i altres biomes intactes.

Revisió gràfica real amb Godot 4.7.2 a sala 05: visera i estalactites en marró/rovell/ocre sense les bandes liles afegides; captura referencies/oxidades_paleta_calida_s05_20261128.jpg. Sense errors de script/shader al registre i git diff --check correcte. No s'han repetit proves de geometria: només s'han canviat tres línies de paleta del shader. Exportació i expedició completa no comprovades. Següent pas: continuar el poliment amb la paleta càlida aprovada, sense introduir lila. Visor deixat a sala 05.

# Revisió 28/11/2026 — llums de referència i aigües de roca

Albert demana apropar els efectes de llum al concepte i marcar més les aigües a les parets. Només coves oxidades: fanals amb halo de terra al 16% i halo petit al vidre; font local al 68%, radi 36 compartit entre visor i projecció habitual. Feixos de boca amb to més ambre i una capa elevada tènue de pols que parteix de l'interior, es dissol cap al terra i es compon abans de roca/objectes. Es manté el filtre de boca coneguda, el retall al paviment interior i la roca opaca; no es projecten feixos a la coberta exterior.

Relleu d'estrats reforçat (aigües enteses com marbrejat/ondulació mineral, no aigua líquida), fase espacial amb una segona deformació ampla i bandes fines de pigment marró/rovell/ocre. Visera comparteix la deformació. Cap lila, cap canvi de terra o PNG d'objectes; altres biomes mantenen els guanys previs.

Godot 4.7.2: tall_room_layout_check.gd i wall_mass_check.gd correctes. Repetida oxide_seed_visual_geometry_check.gd amb el relleu final: 50 mons/50 sales, zero reserves i món intacte. Últim ajust d'opacitat de pols comprovat a la finestra real de sala 05, sense errors de script/shader. Captura: referencies/oxidades_llums_aigues_s05_20261128.jpg. git diff --check correcte.

Limitacions: aproximació executable al concepte, no correspondència exacta; fanals i feixos segueixen modulats per orientació i oclusió. Les 50 llavors són prova de geometria. Exportació i expedició completa no comprovades. Següent pas: valorar intensitat de feixos i marbrejat amb Albert i revisar visualment altres sales. Visor deixat a sala 05.

# Revisió 28/11/2026 — astronauta assentat al terra

Albert indica que l'astronauta sembla flotar. Substituït l'ancoratge vertical fix per mesures de la sola de cada fotograma/direcció, llegint l'alfa del sprite original amb llindar i reserva segura. Nou explorer_grounding.gd amb imatge i mesures en memòria: no edita el PNG ni canvia posició lògica, rutes o escala del jugador. Ombra el·líptica opaca anterior substituïda per caiguda ampla tènue i contacte petit més fosc sota la bota visible; color terra càlid. Vestit amb tint càlid molt discret només en coves oxidades. Rectangle de l'oclusió local del jugador adaptat al mateix ancoratge i escala real, retirant-hi el límit antic que desquadrava el visor a zoom alt.

Inspeccionats els vuit fotogrames originals per alfa: contacte de sola aproximat 0.894–0.901 de l'alçada. Godot 4.7.2: tall_room_layout_check.gd correcte i campaign_room_visual_check.gd correcte, repetit després de l'ajust del rectangle d'oclusió; món/descoberta intactes. Revisió gràfica real de l'astronauta quiet al centre de sala 05, amb projecció habitual en muntatge aïllat sense perfils, zoom 4 i 8. Afegit --explorer-closeup al muntatge tests/campaign_room_visual.gd. Captura: referencies/astronauta_contacte_terra_s05_20261128.jpg. Sense errors de script/shader al registre; git diff --check correcte.

Limitacions: fotogrames de marxa mesurats però caminada interactiva completa i transicions de boca encara no revisades en aquesta fita; cap exportació provada. Sprite original, terra i objectes aprovats conservats. Següent pas: valorar l'assentament amb Albert i comprovar l'ombra durant la marxa en sala i galeria. Finestra de muntatge aïllat deixada al detall de l'astronauta.
# Revisió 28/11/2026 — betes daurades, objectes difusos i galeries

Implementades betes primes ocre/or al shader compartit de roca oxidada, seguint la mateixa fase que ondula els estrats. Afecten parets, corona, visera, estalactites i cobertes de galeria del visor. Llum difusa mínima local per als objectes ja visibles mitjançant rectangles de pantalla i caiguda suau; no canvia boira, descoberta ni transparència. Terra, PNG d'objectes i altres biomes preservats.

Afegit el camí de coberta a la projecció habitual només mentre s'ocupa una galeria oxidada i només sobre els seus trams recorreguts. Extrems limitats a les boques, sense prolongar sostres fins als centres de sala; material compartit, oclusió de sales conegudes, caché per tram i obertura local de jugador. No genera món ni canvia amplades transitables. En aquesta projecció, les galeries no ocupades continuen amb el paviment previ. Ampliat el muntatge gallery_light_visual.gd amb --production.

Godot 4.7.2: covered_gallery_check.gd correcte (vuit orientacions i unions); gallery_light_installation_check.gd correcte (pausa/reprendre, revers, persistència parcial, idempotència i descoberta); campaign_room_visual_check.gd ampliat i correcte amb coberta normal completa/parcial, origen a boca i hash de món/descoberta intacte, a més de cinc sales per vuit materials. Revisió gràfica real de sala 05 del visor i muntatges aïllats de sala/galeria habituals, sense tocar perfils. Captures: referencies/oxidades_betes_or_objectes_visor_20261128.jpg, referencies/oxidades_betes_or_difus_s05_20261128.jpg i referencies/oxidades_betes_or_galeria_20261128.jpg. Sense errors de script/shader als registres gràfics; advertiments anteriors d'Image.load de recursos encara presents. git diff --check correcte.

Limitacions: no s'ha fet expedició completa ni exportació; no s'ha repetit la bateria de 50 mons per aquest canvi de material i composició de galeries. La coberta pot requerir més poliment de collar i de lectura de l'astronauta molt a prop de la paret de boca. Següent pas: valorar amb Albert la finor/intensitat de les betes i revisar transicions de sala a galeria durant la marxa, en més llavors. Visor deixat a sala 05.

# Correcció 28/11/2026 — integrar les betes a la roca

Albert rebutja que les betes semblin línies dibuixades. Retirat el contorn estret del shader i substituït per dipòsits minerals amb transició ampla suau, interrupcions espacials irregulars i modulació pel gra de la textura. L'ocre modifica el color existent en lloc de substituir-lo per una tinta plana: es mantenen esquerdes, ombres i detall. Mateix canvi compartit per totes les superfícies de roca oxidada, incloses cobertes de galeria. Geometria, terra, PNG, llum difusa i estat del món intactes.

Verificació: revisió gràfica real de sala 05 i galeries adjacents al visor Godot 4.7.2; desapareguts els contorns daurats continus i pigment més discret integrat als estrats. Captura referencies/oxidades_betes_integrades_s05_20261128.jpg. Sense errors de shader/script al registre gold-integrated-visual.log; git diff --check correcte. No repetides proves de dades/geometria per aquest canvi exclusiu de pigment. Limitacions: intensitat pendent de valoració d'Albert, sense nova prova d'expedició completa ni exportació. Següent pas: valorar la lectura mineral al zoom habitual. Visor deixat a sala 05.

# Poliment 28/11/2026 — formacions amb volum i ombres proporcionals

Albert demana continuar millorant l'acabat professional. Primera passada centrada en tres punts: estalactites amb volum més arrodonit i irregular, detall de roca menys sorollós i contacte amb el terra proporcional als objectes. Nou camí de malla només oxide_root: set anells de nou sectors amb normals compartides, estriació radial irregular, curvatura segons la llavor existent, enfosquiment suau de l'arrel i extrem tancat també en peces trencades. Preservats ancoratges, límits longitudinals i espai lliure sobre el terra. Llum rebotada de les formacions moderada de 1.5 a 1.05; estrats i pigment ocre integrat conservats.

Shader rocós oxidat amb una mica més de textura ampla i menys microcontrast. Ombra de contacte només d'objectes oxidades amb penombra i nucli suau, radi ajustat als minerals i elements grans. No s'editen terra ni PNG, ni descoberta, generació, rutes, col·lisions o altres biomes. Mateix material compartit també a galeries; aquesta fita no canvia la seva geometria ni afegeix estalactites a túnels.

Godot 4.7.2: tall_room_layout_check.gd correcte i ampliat amb comprovació de vèrtexs/normals finits de totes les malles incloses les formacions. oxide_seed_visual_geometry_check.gd ampliat amb estalactites en cada sala: 50 mons, 50 sales amb estil i zero reserves; malles finites i món intacte. campaign_room_visual_check.gd correcte: cinc sales/vuit materials i galeries normals completes/parcials, hash de món/descoberta intacte. Aquestes són proves de geometria/dades, no cinquanta revisions gràfiques.

Revisió gràfica interactiva real de sala 05 al visor i amb projecció habitual en muntatge aïllat, activant-ne explícitament la finestra i sense tocar perfils. Captures referencies/oxidades_poliment_volum_contacte_s05_20261128.jpg i referencies/oxidades_poliment_projeccio_normal_s05_20261128.jpg. Sense errors de script/shader als registres oxide-polish-visual.log i oxide-polish-campaign-visual.log; advertiments anteriors d'importació d'imatges presents. git diff --check correcte.

Limitacions: encara es veuen alguns canvis de pla i unions de visera/paret/boques; el concepte no es considera assolit. No s'ha fet una expedició completa ni exportació. Següent pas: polir aquestes unions conservant els sockets exactes i revisar-les visualment en diverses llavors. Visor deixat a sala 05.

# Poliment 28/11/2026 — continuïtat entre visera, paret i boques

Albert autoritza polir les unions proposades. Afegit postprocés només de dibuix a les malles oxidades: agrupació de vèrtexs coincidents per suavitzar normals entre tires/peces i mantenir separades les cares oposades. Tota la roca oxidada rep aquesta continuïtat; cobertes de galeria també. A la vora compartida de corona/visera i paret, el reforç de pigment pren un valor comú i s'interpola a cada costat. Marcades les tires de gola per al mateix acabat. Posicions de vèrtexs, triangles, colors de vèrtex, perfils de boca, pas i món procedural conservats; cap canvi de terra, PNG o altres biomes.

Godot 4.7.2: nova oxide_seam_shading_check.gd correcta — geometria/color exactes, focus continu a vora de corona, salt de normals reduït i cares oposades preservades. covered_gallery_check.gd correcte en vuit orientacions, ampliat per comprovar normals finites i vèrtexs/colors exactes amb l'acabat oxidat. tall_room_layout_check.gd correcte durant la iteració. Amb l'últim ajust a tota la roca: oxide_seed_visual_geometry_check.gd correcte, 50 mons/50 sales i zero reserves, malles finites i món intacte; campaign_room_visual_check.gd correcte amb cinc sales/vuit materials, sockets exactes i galeries normals completes/parcials sense canviar descoberta.

Revisió gràfica de sala 05 del visor i sala 02 amb accessos oblics en projecció habitual, en muntatges aïllats sense tocar perfils. Afegit --room-two al muntatge campaign_room_visual.gd. Captures referencies/oxidades_unions_continues_s05_20261128.jpg i referencies/oxidades_unions_projeccio_normal_s02_20261128.jpg. Sense errors de script/shader als registres oxide-seams-visual.log i oxide-seams-campaign-visual.log; advertiments d'importació d'imatges anteriors presents. git diff --check correcte.

Limitacions: alguns angles de la geometria i el tall exterior dels accessos encara es distingeixen. No equival a la desaparició de totes les unions físiques. No s'ha fet expedició completa ni exportació. Següent pas: valorar visualment les unions amb Albert i, si cal, refinar cantonades concretes sense modificar el perfil transitable. Visor deixat a sala 05.

# Integració al joc principal i eliminació de partida — 28/11/2026

Albert demana aplicar l'acabat al joc principal i després autoritza explícitament eliminar la partida. Comprovació del codi: el renderer de sales ja era compartit; consolidat com a PROCEDURAL_CAVE_RENDERING_ENABLED, conservant l'àlies antic. Restringides les etiquetes V23/FASE66 a diagnòstics/visors perquè no apareguin al joc normal. No s'han alterat terra, PNG, regles de descoberta, rutes, màscares, HUD funcional ni altres biomes.

Afegit tests/main_campaign_oxide_check.gd, que instancia scenes/main.tscn real i genera un estrat complet sense fer servir el muntatge de cinc sales. Reserva interna _isolated_campaign_preview configurada només pel muntatge abans de _ready: evita carregar/desar la partida i publicar assoliments a Steam. La prova baixa pel flux real a l'estrat 1, prepara objectes, comprova material/visera/formacions, absència de diagnòstics, estat del món/descoberta intacte durant el dibuix i fitxers de perfil sense canvis. --visual conserva una finestra de revisió amb el HUD normal; el muntatge amaga només els avisos temporals per fer la captura.

Godot 4.7.2: MAIN_CAMPAIGN_OXIDE_OK amb escena principal, 20 coves generades i perfils intactes. Repetida gallery_light_installation_check.gd, correcta en primera/repetida travessa, pausa/reprendre, persistència parcial i descoberta. Revisió gràfica real del joc principal amb HUD, sense cartells de prova: referencies/joc_principal_oxidades_integrat_20261128.jpg. Registre main-oxide-integration-visual.log sense errors de shader/script; avís de col·locació de relíquia de l'estrat 1 en la llavor 134050, independent d'aquest acabat. git diff --check correcte.

Eliminació autoritzada: retirats el .sav actiu, el seu .bak, un temporal associat i active.txt del directori de partides de SUBTERRA: MARS. Hi havia una única partida; directori verificat buit després de les proves. Cap altre projecte ni directori de dades modificat. La següent obertura normal generarà un món nou segons el flux existent.

Limitacions: integració i verificació d'un estrat real, sense expedició completa ni exportació; no equival a una garantia de rendiment en tots els equips. Continuen els angles de roca descrits a la fita anterior. Següent pas: jugar una expedició nova i mesurar fluïdesa/memòria en travessar sales i galeries. Tancats els muntatges aïllats després de revisar-los perquè no recreïn desaments ni consumeixin recursos en paral·lel.

# Correcció 28/11/2026 — galeries conegudes visibles des de les sales

Albert assenyala que les galeries no s'han pintat i aporta captura del joc principal. Causa confirmada: el camí de coberta de campanya retornava immediatament quan el jugador era dins d'una sala; a més, només llegia traces caminades i la boira visual excloïa el relleu elevat del túnel. Corregit: dibuixar les cobertes oxidades conegudes que entren en pantalla des de qualsevol posició del jugador. Les galeries completades poden utilitzar la ruta coneguda també quan un desament antic no conserva una traça separada; les parcials continuen limitades als intervals realment recorreguts. Espai de boca i paviment original intactes.

Afegida exposició de coberta a la màscara VISUAL de boira a partir de seccions de roca projectades, agrupades de quatre en quatre i només recalculades quan canvia la clau de visibilitat. No escriu revealed_mask, rutes ni persistència. La coberta exterior continua opaca quan es mira des d'una sala; obertura local només per al jugador que realment és dins del túnel. Evitar construir cobertes fora de pantalla i alliberar-ne les textures quan deixen de veure's, mantenint dades geomètriques reutilitzables. Corregit també el dibuix d'ombres de contacte d'objectes/explorador molt fora de pantalla, que produïa errors de triangulació en la prova de desplaçament de càmera.

Godot 4.7.2: main_campaign_oxide_check.gd ampliat, correcte amb l'escena principal i 20 coves — galeria completa visible amb jugador dins sala, reserva de desament antic, coberta parcial més curta, cap altra galeria desconeguda construïda, instància de viewport reutilitzada i alliberada fora de pantalla, món/descoberta/posició intactes. Nova gallery_cover_visual_mask_check.gd correcta: cresta coneguda visible i ruta desconeguda llunyana oculta, sense mutar les dades. covered_gallery_check.gd, gallery_light_installation_check.gd i campaign_room_visual_check.gd correctes.

Revisió gràfica real del mateix cas des d'una sala amb HUD: referencies/galeries_pintades_des_de_sala_20261128.jpg. Registre final gallery-painted-main-visual.log sense errors de script/shader/triangulació. Advertiment preexistent de col·locació de relíquia mantingut. git diff --check correcte. Joc/editor d'Albert oberts en paral·lel preservats; els muntatges utilitzen --live-game-running per no atribuir-los els autodesaments del procés real, mantenint el bloqueig d'escriptura de perfils de la prova. No s'ha eliminat ni reiniciat la partida nova d'Albert.

Limitacions: comprovació de coberta completa/parcial i càmera, no expedició completa ni exportació. No és una garantia de rendiment en tots els equips. Pot caldre reiniciar l'execució oberta a Godot per carregar els scripts nous. Següent pas: comprovar el resultat en la partida real i el pas per la galeria amb les llums instal·lades. Muntatge gràfic aïllat tancat en acabar.

# Rendiment 28/11/2026 — revisions amb moviment real

Albert informa que el joc va a cops. Iteració mesurada sobre l'escena principal real, llavor 134050 (20 coves), Godot 4.7.2 OpenGL Compatibility / RTX 3060. No es toca la partida oberta ni l'editor de l'Albert. Muntatges amb _isolated_campaign_preview abans de _ready: sense càrrega/desament de perfil ni publicació d'assoliments.

Causes corregides: invalidació global de parets amb cada descoberta; reconstrucció de la malla/viewport de galeria en cada pas de la traça; reconstrucció de boira amb els mateixos càlculs de contorn; triangulació repetida del terra, aprons i ombres estàtiques; retalls locals amb producte cartesià de nusos; queue_redraw incondicional dins del dibuix de parets. Ara les sales tenen sockets físics estables segons el graf, mentre boira, feixos i indicadors continuen condicionats per la descoberta. Descobrir una sortida no recrea la sala. El visor conserva la seva selecció explícita de sockets.

Coberta completa de galeria preparada una vegada com a recurs de representació. Només s'envia a pantalla el polígon corresponent a l'interval realment conegut; no es dibuixa una galeria desconeguda. Anells parcials i retall interpolats, boira visual limitada als anells coneguts, dades de navegació intactes. Malla de coberta reutilitzada també com a profunditat i entre recreacions de viewport. Memòria de render textures limitada a cobertes en pantalla. Els retalls d'objectes/explorador passen a scenery_cutaway.gdshader, amb les mateixes el·lipses/alfa i ordre frontal, abans de llum i HUD; cap feix crea transparència. Els CanvasItems associats es retiren amb el viewport i s'amaguen quan deixen de dibuixar-se. Cap mudança d'assets, terra, paleta o formes transitables.

Terra: ArrayMesh amb els mateixos vèrtexs, triangulació, UV i textura aprovada; tint dinàmic d'ocupació. cached_polygon_painter.gd agrupa els aprons i ombres immutables respectant ordre/color/textura. Memòria cau del marge de boira de sales i grups de crestes conegudes; clau per món/estrat. Els grids dels feixos comparteixen vèrtexs indexats, sense repetir sis vegades cada càlcul de punt/color. Nou SubViewport programa només el redibuix necessari després de frame_post_draw, no un bucle perpetu.

Mesures de fotograma GUI del muntatge gameplay_render_performance.gd (no headless): baseline perf-before.log, càmera 32,9 ms mitjana / p95 38,5; creixement de traça 179,2 / p95 194,0 / màxim 1712,9 ms. Després de diverses revisions, perf-accepted-visual.log: càmera 16,9 / p95 20,4 / màxim 23,4 ms; creixement de traça 23,5 / p95 32,1 / màxim 35,3 ms. Escenari sintètic de representació, mateixa ruta/llavor; no són FPS d'una expedició completa. La primera preparació de les dues sales/roca continua costant aproximadament dos segons i queda fora d'aquestes finestres de moviment; no s'amaga aquesta limitació.

El mateix muntatge executa també ordres reals _handle_move_order amb _process actiu, rutes validades i arribada al darrer waypoint: moviment de sala correcte; travessa real de galeria fins a la sala veïna, descoberta i instal·lacions de llum observades (177 fotogrames; p95 45,6 ms, màxim 77,9 ms). Una revisió intermèdia havia detectat un pic de 987 ms en aquesta travessa: corregit estabilitzant els sockets, després dels primers resultats sintètics. Caches escalfades a les dues sales per comparar costos recurrents: aquesta travessa no mesura una tercera sala freda mai dibuixada. No es garanteixen 60 FPS constants ni rendiment de tots els equips/llavors/exportació.

Comprovació gràfica interactiva real, finestra de QA explícitament activada, sala veïna després de la travessa; clic de moviment i zoom manuals via computer-use. Roca, astronauta, terra i llums visibles sense errors de shader/script a perf-accepted-visual.log. Captura: referencies/oxidades_rendiment_travessa_20261128.jpg. Muntatge de QA tancat després; joc i editor de l'Albert preservats.

Regressions executades: main_campaign_oxide_check (escena real, sostre complet/parcial amb mateix viewport, descoberta remota sense desallotjar sala, perfil bloquejat i món/descoberta intactes); covered_gallery_check (vuit orientacions, collarets/profunditat i creació sense mutar dades); scenery_occlusion_check (retall còncau sense sortir de l'interval conegut, alfa i profunditat); gallery_cover_visual_mask_check (cresta coneguda i ruta llunyana oculta); gallery_light_installation_check (pausa/reprendre, idempotència, persistència i sense revelació automàtica). oxide_seed_visual_geometry_check final correcte: 50 mons, 50 sales amb estil i zero reserves; malles finites i món intacte. Aquesta bateria de geometria no equival a 50 proves de rendiment.

Següent pas: perfilar primer dibuix d'una sala freda i expedició més llarga en diverses llavors, especialment amb més sales en pantalla. La càrrega inicial i pics curts residuals no es consideren eliminats. Cal tornar a executar el joc per carregar aquesta revisió, conservant el desament.

# Correcció 28/11/2026 — galeries gairebé negres després de l'optimització

Albert aporta captura amb cobertes negres. Causa localitzada a scenery_cutaway.gdshader: fragment COLOR ja inclou la textura en CanvasItem de Godot 4; tornar a multiplicar texture(TEXTURE,UV) quadrava RGB i alfa. Corregit preservant COLOR i aplicant exclusivament l'alfa del retall. Afectava també les parets frontals que comparteixen el compositor; recuperen el color existent, sense retocar paleta, intensitats, PNG, geometria, descoberta ni memòries cau. La revisió visual de rendiment anterior no havia identificat aquesta regressió de color.

Nova scenery_cutaway_color_check.gd amb renderer gràfic real (rebutja headless), viewport de referència no buit i comparació píxel a píxel entre textura directa i composició. Correcta: RGB premultiplicat/alfa (0.4157,0.2471,0.1255,0.8) idèntics fora del retall; alfa local aplicada una sola vegada. Control negatiu --verify-old-bug recrea el shader anterior només en memòria i confirma el defecte: (0.1686,0.0588,0.0157,0.6392). La prova evita acceptar dues imatges buides com a iguals. Registres scenery-color-check.log i scenery-old-color-control.log.

Escena principal aïllada: MAIN_CAMPAIGN_OXIDE_OK i MAIN_GALLERY_FROM_ROOM_OK correctes, sostres complets/parcials i desconeguts, món intacte i desaments bloquejats. Revisió gràfica amb finestra activada i ampliada: galeria entre dues sales amb relleu i color marró visible. Captura referencies/galeries_color_recuperat_20261128.jpg; gallery-color-fixed-visual.log sense errors de script/shader. QA tancada, sense tancar joc/editor de l'Albert. git diff --check correcte. Les limitacions de rendiment de la fita anterior continuen vigents; aquest canvi treu una multiplicació de textura i no refà geometria ni afegeix llums.

# Ajust 28/11/2026 — forma i unions de les cobertes de galeria

Albert mostra coberta amb aspecte de plafons rectangulars enganxats entre sales. La correcció de color no resolia forma/encaix. Comparació aïllada amb i sense boira mitjançant --raw-roof al muntatge main_campaign_oxide_check (només diagnòstic, no afecta partida). Les franges també eren visibles en el render de roca sense boira. Detectat que el camí de campanya no aprofitava el perfil exacte de les boques ja implementat al visor.

Promogut _match_gallery_opening al camí compartit: a campanya llegeix exclusivament dades de parets ja preparades, amb perfil d'altures i collar_center; no força generar sales ocultes. Volta exterior més baixa, coherent amb intradós i gruix, irregularitat ampla i relleu sedimentari suau que s'esvaeix en arribar al perfil exacte del socket. Intradós, peus, amplada real, centres, recorreguts i màscares de joc conservats. Normals compartides calculades en anells contigus per reduir bandes de cada quad. Reforç de pigment del material compartit; llum rebotada càlida de 0.65 només a la imatge estàtica oxidada, no font nova al món ni feix exterior. Càmera de la imatge preparada emmarca la projecció de tota la volta amb marge; no depèn només de les vores planes del terra. Es mantenen viewport/malla en memòria cau i retall conegut per shader.

Godot 4.7.2: covered_gallery_check correcte en vuit orientacions, interior obert, collar i profunditat, nova comprovació que tots els anells exteriors caben a la imatge sense retall i gruix de corona coherent. main_campaign_oxide_check correcte amb comprovació nova que ambdós collars de campanya utilitzen el perfil de boca real; sostre complet/parcial reutilitza viewport, descoberta remota no l'invalida, món intacte i escriptura de perfils bloquejada. gallery_cover_visual_mask_check correcte: cresta coneguda visible, ruta distant oculta. Registres gallery-collar-check.log, gallery-organic-covered_gallery_check.log i gallery-organic-gallery_cover_visual_mask_check.log.

Revisió gràfica real amb escena principal, finestra de QA activada: coberta contínua menys voluminosa i encaix a les dues sales. Captura referencies/galeria_volta_continua_20261128.jpg; gallery-organic-final-visual.log sense errors de script/shader. Terra i PNG aprovats sense canvis, ni tint lila ni canvis als desaments. No es considera eliminada tota diferència d'il·luminació entre una galeria coberta i l'interior d'una sala; aquesta revisió corregeix especialment l'encaix i les bandes de seccions.

Travessa final amb gameplay_render_performance.gd i renderer gràfic: càmera 16.9 ms mitjana; creixement de traça 23.6 ms / p95 31.8 / màxim 35.6 ms, comparable als 23.5 ms anteriors. Moviment real de sala correcte i travessa real completa amb instal·lacions (182 fotogrames, p95 43.5 ms, màxim 73.3 ms), sense errors de script/shader a gallery-organic-movement.log. Primera preparació de dues sales continua al voltant de dos segons i les limitacions anteriors no desapareixen. Muntatges aïllats tancats; joc/editor i desament de l'Albert preservats. git diff --check correcte.

# Correcció 28/11/2026 — sostres amb taques de boira i proximitat de sales

Albert aporta una captura amb una taca negra al sostre i demana també revisar les sales massa properes. Diagnòstic gràfic sobre una còpia de la partida activa amb _isolated_campaign_preview: la taca es manté desactivant només els retalls d'objectes i desapareix desactivant la boira. El marge fix de 10 cel·les al voltant del terra no cobreix tota la projecció vertical de les corones actuals. També s'ha exclòs el camí antic de transparències de PNG de sala per als renders procedurals; ja no és una font de visibilitat vàlida.

Afegit projected_rock_fog.gd: rasteritza els triangles de la malla de roca ja preparada en índexs de la màscara visual. Es calcula una vegada per sala, aprofitant la malla completa que ja es construïa per al contacte de pedres; no genera un altre viewport. La capa de llum incorpora aquests índexs només per a sales escanejades, amb revisió explícita per invalidar la memòria cau si apareix una nova malla. Marge exterior de la textura visual ampliat a 32 cel·les per incloure roca projectada fora del rectangle lògic. revealed_mask, màscara transitable, descoberta i desaments no canvien. Nova prova projected_room_fog_check amb una superfície a més alçada que el marge antic i una zona distant que ha de romandre oculta; procedural_room_fog_check impedeix consultar PNG antics tant en sales parcials com completes.

Proximitat: el generador només reservava 20 unitats entre els cercles que contenen els terres. Afegit cave_clearance(biome) amb 100 unitats per coves oxidades; valor provisional de detall, no nova decisió de disseny confirmada. Altres biomes mantenen 20. Versió de generador v224-oxide-room-clearance; mateixa biblioteca i llavors de forma, nova acceptació de posicions només per a mons generats de nou. Partides/estrats ja generats no es recol·loquen ni regeneren.

Per al món existent, room_presentation_clearance.gd limita només alçades de paret/visera que es projectarien damunt del terra d'una sala veïna situada al nord. Té en compte la silueta real de la sala veïna i protegeix lower + gruix al voltant de les obertures; transició suavitzada entre seccions. Conserva inner, outer, lower, sockets, posicions i amplades de pas. Aplicat abans de derivar visera/estalactites; separat de dades i guardat únicament a la memòria cau visual. Sales dibuixades de nord a sud per donar ordre coherent a fons i parets frontals. Les coordenades antigues continuen properes: l'ajust de presentació no equival a separar físicament una partida antiga.

Godot 4.7.2: room_spacing_check correcte en 50 llavors de 20 sales, més tres de 40 sales, marge mínim oxidat verificat i màscares transitables connectades; determinisme comprovat en tres llavors, zero reserves als 50 mons de 20 sales. Prova sintètica de presentació conserva peus/boques/món i redueix la corona, sense alterar sales llunyanes. main_campaign_oxide_check correcte amb nou generador: perfils reals, sostres parcials/complets i memòria cau, sense mutar dades ni desar. covered_gallery_check correcte en vuit orientacions; gallery_cover_visual_mask_check actualitzat perquè derivi el padding de la constant real i correcte. Tests de boira nous correctes.

live_save_visual_check.gd carrega només una còpia profunda del desament actiu; desament/assoliments externs bloquejats, simulació aturada i avisos temporals amagats només a QA. Món, descoberta, traces i posició intactes abans/després del dibuix, LIVE_SAVE_VISUAL_OK. Comparacions --no-cutaways i --no-fog només en aquest muntatge. La revisió final ha de mantenir els efectes normals actius. Aquest muntatge no reinicia ni altera la partida que està jugant l'Albert.

Verificació gràfica final amb padding 32 i tots els efectes normals: la taca negra del sostre ja no apareix a la còpia de la partida; viseres ajustades i límits de sala conservats. Captura referencies/sales_proximitat_boira_corregida_20261128.jpg; room-spacing-final-snapshot.log amb LIVE_SAVE_VISUAL_OK i sense errors de script/shader. La partida llegida podia estar acabada; els diàlegs es tanquen només al muntatge per veure la roca, sense reiniciar expedició ni tocar el perfil.

Prova de moviment gràfica final amb nou generador i màscara real: càmera 16.7 ms mitjana / p95 17.6; traça de galeria 23.2 ms / p95 31.2 / màxim 31.7. Moviment de sala correcte i travessa real completa amb instal·lacions (189 fotogrames, p95 43.1 ms, màxim 64.9 ms). Registre room-spacing-performance.log. Primera preparació de dues sales al voltant de 2.2 s; preparar les diverses sales d'una partida avançada continua tenint cost inicial. Les dades de 53 mons proven connectivitat/separació, no 53 proves gràfiques ni una expedició completa. Sense exportació. git diff --check correcte. QA tancada i joc/editor de l'Albert preservats.

# Correcció 28/11/2026 — objectes disponibles abans del primer dibuix

Albert detecta objectes que van apareixent després de carregar una sala. La cua asíncrona retornava null mentre carregava i netejava cada PNG, i el renderer ometia el sprite fins a completar-lo. La neteja seqüencial podia costar aproximadament 600–700 ms per imatge. No era descoberta progressiva del món.

approved_environment_art.gd declara explícitament les 34 textures aprovades de coves oxidades com a recursos importats/preload. _environment_verified_texture les retorna immediatament amb identitat estable; la preparació del bioma escalfa aquesta mateixa llista sense iniciar treballadors. Auditoria dels 34 PNG: perímetre complet transparent (alfa màxima 10/255) i process/fix_alpha_border=true als imports. Cap PNG modificat. Les imatges antigues/no auditades mantenen el carregador anterior; aquest canvi no declara preparats els altres biomes. Uns 31.9 MiB de píxels font descodificats en total; no és una mesura de memòria total del joc ni una garantia de rendiment/exportació.

Godot 4.7.2: environment_art_ready_check correcte per 34 recursos al primer accés, mateixa identitat, contorns transparents, cua/pending buits i cap fil; assignacions procedurals cobertes per tres llavors. main_campaign_oxide_check passa també la comprovació de cua buida a l'escena real, a més de MAIN_CAMPAIGN_OXIDE_OK i MAIN_GALLERY_FROM_ROOM_OK, sense desar ni mutar el món. Registres environment-art-ready-check.log i environment-ready-main-check.log. Revisió gràfica de la sala amb minerals, pedres i llums visibles i contorns nets; captura referencies/objectes_preparats_sala_20261128.jpg. Aquesta captura valida l'acabat; la disponibilitat al primer accés la comprova la prova automatitzada. No s'ha mesurat de nou una expedició completa ni el temps total d'arrencada. Cal reiniciar l'executable per carregar la revisió, conservant la partida.

# Correcció 28/11/2026 — resposta del primer clic i abast de boques

Albert detecta un cop abans de començar a caminar cap a l'interrogant i una influència excessiva de les boques amb zoom allunyat. _draw_isometric_room incloïa la sala desconeguda de destí tan bon punt inspection_corridor_id rebia l'ordre; això podia construir roca/presentació freda abans de caminar si la sala entrava en pantalla. Ara una ordre no afegeix sales desconegudes al dibuix ni als indicadors: es mantenen les regles de descoberta reals. La preparació inicial d'una sala en descobrir-la continua tenint cost; no es declara eliminat tot pic de l'expedició.

Selecció: _known_exit_corridor comprova el polígon projectat del socket amb marge petit acotat també en coordenades de món, en lloc de 44 píxels convertits a un radi cada cop més gran. L'interrogant utilitza el mateix centre elevat, escala i radi visible del dibuix procedural. Retirada la caixa antiga eixamplada de la boca de base en aquest renderer. El terra d'una altra sala coneguda conserva prioritat i identitat de sala. La selecció procedural no llegeix l'alfa dels PNG antics de sala. Ruta, controls de llum/senyal, despreniments i màscara transitable conservats.

La prova a zoom 0.5 també ha detectat errors massius de triangulació en triangles minúsculs d'ombres de contacte i de l'explorador. Substituïts per una única malla local de ventall ja triangulada, compartida i transformada/modulada al dibuix. Mateix degradat/color/extensió de les ombres oxidades; no crea textures, memòries cau per cada opacitat ni canvia el peu lògic/sprite.

Verificació Godot 4.7.2: nova gallery_click_response_check amb cinc zooms (0.28–8), clic a l'interrogant i socket, rebuig de punt lateral fora de la boca amb zoom llunyà, prioritat de sala veïna a tres zooms, ordre real amb ruta i cap preparació de sala desconeguda després del dibuix. Món, descoberta i posició no muten sense simulació. Execució gràfica OpenGL/RTX3060: ordre 2.85 ms; deu fotogrames posteriors 13.7–19.7 ms (gallery-click-graphical.log). No és una estadística d'una expedició ni inclou construcció inicial de roca. main_campaign_oxide_check correcte, incloses regressions de galeria completa/parcial i perfil bloquejat (gallery-click-main-check.log).

gameplay_render_performance també completa moviment real de sala i galeria amb instal·lacions i arribada: REAL_ROOM_MOVEMENT_OK, REAL_GALLERY_MOVEMENT_OK i RENDER_BENCH_OK (gallery-click-movement.log). En aquesta execució hi havia una segona finestra de QA aturada; no emprar-ne els FPS per comparar amb mesures anteriors en condicions diferents. Revisió visual amb finestra pròpia activada: sala, llums, objectes i ombres sense artefactes nous visibles; no s'ha fet una travessa manual completa. Registres finals sense errors de script/shader ni triangulació; advertiment preexistent d'espai per a relíquia de la llavor de prova. Partida/editor de l'Albert preservats, sense desament ni regeneració.

Següent pas: comprovar la resposta amb la distribució de la partida de l'Albert després de reiniciar l'executable; perfilar per separat l'arribada a sales fredes si encara hi ha pauses.

# 28/11/2026 — primera extensió de l'acabat al visor de biomes

Selector dels vuit perfils al muntatge de cinc sales. Override de bioma exclusiu de _procedural_gallery_test, sense canviar profunditat de campanya, món ni desament. Invalidació de roca en canviar perfil; ondulacions, visera i estalactites detallades compartides amb oxidades. Galeries del muntatge també reben el perfil i l'acabat. La roca neutra manté una variació mineral menys rogenca que oxidades. Terra i objectes continuen utilitzant recursos existents segons bioma; no s'han generat nous PNG.

biome_preview_check comprova els vuit perfils i les seves viseres sobre la mateixa geometria, sense mutació del món, posició o màscara. Importació de Godot executada. És una primera passada de sistema compartit, no una aprovació visual final: pendents revisió interactiva de cada bioma, afinació de pigment/llum i efectes particulars i auditoria dels objectes d'altres biomes. No s'ha promogut l'acabat nou d'aquests biomes a campanya.

# 28/11/2026 — Cavernes cristal·lines, passada de roca al mode de proves

Shader crystal_preview limitat al perfil 4 amb acabat de proves actiu. Pigment blau gris/turquesa, bandes i dipòsits integrats al relleu, sense convertir-los en línies lluminoses. Mateixa resposta a paret, visera i estalactites; rebot estàtic fred a roca i galeries, sense nous focus ni animació de shader. Oxidades i el perfil 4 de campanya (sense oxide_polish) conserven el camí anterior. Selector sincronitzat quan la prova canvia el bioma per codi; neteja de memòria cau de terra en canviar perfil, sense substituir el recurs original.

crystal_preview_check executat amb renderer OpenGL/RTX3060: paràmetre actiu verificat, món/posició/màscara intactes i desament bloquejat. Captura real generada per Godot a referencies/cristallines_prova_20261128.png, inspeccionada; primera captura massa allunyada i rebots càlids excessius, ajustats en la segona passada. No és una aprovació final del bioma: resten lectura del terra als contorns del muntatge, contacte dels objectes, llums particulars i càrrega dels PNG cristal·lins. El carregador antic d'aquests PNG encara emet avisos sobre Image.load i exportació; no s'ha validat exportació ni fluïdesa d'una expedició cristal·lina. Cap asset nou creat. Registres crystal-preview-check.log i crystal-preview-final.log.

# 28/11/2026 — terra cristal·lí derivat del terra oxidat

Per petició d'Albert, el perfil cristal·lí del mode de proves utilitza el mateix gra/esquerdes i escala de rajola que el terra oxidat aprovat, recolorat una vegada en memòria a gris blau mineral. Cap PNG original modificat. Sala i galeria comparteixen la mateixa textura i coordenades UV; la memòria cau de malles de galeria inclou ara la identitat de textura per evitar reutilitzar UV d'un altre material en canviar el selector. Campanya i oxidades intactes.

crystal_preview_check ampliat: identitat estable de textura en accessos repetits, sala/galeria idèntiques, dimensions i alfa conservades, to fred i mateixa escala UV que oxidades. Executat amb renderer gràfic; registre crystal-floor-check.log. La càrrega antiga dels objectes cristal·lins continua pendent, com a la fita anterior.

# 28/11/2026 — objectes cristal·lins disponibles al visor

Auditoria visual dels fitxers: environment_hires_v2/crystalline conté gemmes/jaciments taronges; la captura anterior no demostrava una assignació d'oxidades equivocada. El lot environment_hd/crystalline sí té cristalls i minerals blaus/blancs. Corregida l'explicació a Albert i encaminades exclusivament al visor cristal·lí les categories gem/ore cap a aquest lot; espigues/forats usen el mateix carregador validat. No s'altera identitat del mineral, recompensa, emplaçament, col·lisió o catàleg científic. Flora/fauna generades continuen sent les instàncies del muntatge, no noves espècies cristal·lines generades.

crystal_preview_art.gd declara els 12 PNG del lot HD amb perímetre complet transparent (alfa <=10/255, comprovat amb PIL). Disponibles com a recursos importats sense passar pel processament asíncron; les variants restants mantenen la validació antiga, perquè no han superat aquesta auditoria. No s'han modificat PNG. Persistència immediata de tots els objectes/exportació encara no garantides.

Prova gràfica crystal_preview_check correcta (crystal-props-check.log), món/posició/màscara preservats i desament bloquejat; sense errors de script/shader. Captura real actualitzada i inspeccionada: referencies/cristallines_prova_20261128.png, el jaciment taronja de la sala centrada ara és blanc blavós i els cristalls de la sala lateral també. Resten avisos d'Image.load de les variants no auditades, terra amb zones càlides de contacte del muntatge i revisió d'espècies en un món real del bioma. Exclusiu de proves.

# 28/11/2026 — flora/fauna autòctones en canviar el bioma de proves

El selector del visor actualitza les famílies i receptes procedurals amb _pick_biome_species i OrganismTraits.roll, igual que producció, amb un flux RNG separat per llavor/bioma/sala/tipus. No torna a col·locar organismes ni modifica rutes de patrulla, món, col·lisions o partida. Oxidades recupera exactament les identitats inicials del muntatge; tornar a qualsevol altre bioma recupera variants deterministes. Cristal·lines utilitza coral_prismatic i isopode_cristalli. No afegeix depredadors a la mostra ni simula una població nova: conserva el nombre i emplaçament dels exemplars de prova. Cap modificació de perfil/catàleg de campanya.

biome_preview_check ampliat i executat headless: vuit perfils correctes, totes les famílies coincideixen amb el seu bioma, identitats estables després de canviar a oxidades i tornar; hash del món/posició/màscara/emplaçaments/patrulles intacte. Registre biome-native-species-check.log amb vuit BIOME_PREVIEW_OK. crystal_preview_check gràfic executat per actualitzar la captura, separat de les proves de dades; avisos antics de càrrega Image.load encara pendents a variants ambientals. Aquest canvi substitueix la limitació de flora/fauna heretades que descriuen les notes anteriors del visor.

# 28/11/2026 — tres objectes nous per a cristal·lines

Per petició d'Albert, generats amb image_gen integrat i habilitat imagegen tres recursos individuals: geoda_oberta, ventall_quars i aflorament_vetes. Originals copiats a assets/sprites/crystalline_new_v1, sense substituir cap recurs existent. Prompts exactes i procedència al README de la carpeta. Tots tres PNG són RGBA amb alfa que inclou 0; geoda/aflorament tenen alfa màxima 254, ventall 255. La generació inclou una penombra/halo difús malgrat demanar-ne l'absència: no donar-los per aprovats per al renderer només perquè tenen alfa.

Imatges generades mostrades a Albert. Aquesta fita crea assets, no els integra ni modifica la generació, partida, escala de col·lisió o posicions. Següent pas: refinar vores/halo i preparar escala/ancoratge abans d'assignar-los al mode de proves. No s'ha executat Godot per aquesta entrega d'imatges originals; inspecció de format/alfa amb PIL. Recursos originals preservats.

# 28/11/2026 — nous objectes cristal·lins integrats al visor

Geoda oberta, ventall de quars i aflorament amb vetes assignats exclusivament al perfil 4 del muntatge de proves. Jaciments/gemmes utilitzen quars; singularitats i una part determinista de les roques utilitzen geoda; altres roques l'aflorament. Mantenen posicions, col·lisions i identitat minera, amb proporció original i amplada segons petjada existent. No afegeix instàncies al món ni nous focus. Els minerals esgotats continuen usant el tint existent, sense un sprite nou d'extracció.

La previsualització d'imatge mostra RGB de boira que té alfa zero (mostreig de píxels amb PIL). No s'ha eliminat pedra ni reemplaçat PNG: AtlasTexture retalla l'espai buit segons la silueta alfa >=0.5, marge dos píxels, cache estable de tres recursos i ancoratge inferior 0.97. Preparació abans del dibuix en seleccionar cristal·lines; no neteja ni llegeix imatges cada fotograma. Dos intents d'edició image_gen sobre geoda/aflorament no aportaven millora, descartats a favor dels originals preservats. Aquesta comprovació matisa la sospita d'halo de la fita de generació.

crystal_new_props_check correcte headless: tres imports amb identitat estable, regió vàlida i quatre cantonades transparents (crystal-new-props-check.log). crystal_preview_check correcte amb renderer OpenGL/RTX3060: món/posició/màscara intactes, perfil bloquejat i captura actualitzada a referencies/cristallines_prova_20261128.png. Inspeccionada la primera captura integrada: quars i aflorament sobre el terra sense núvol/rectangle visible. Escala de formacions més alta que astronauta, petjada conservada. Queden limitacions prèvies del muntatge (contorns càlids de terra, alguns assets ambientals antics i costos inicials de cinc sales). No s'ha validat una expedició ni exportació. La versió de campanya no utilitza aquests sprites nous.

# 28/11/2026 — pedres de contacte cristal·lines i dos recursos més

Les pedres decoratives que lliguen el peu de paret amb el terra utilitzaven l'atles marró d'oxidades. Al perfil cristal·lí de proves, cave_rubble aplica ara modulació blau gris; conserva l'atles, les variants, escala i posicions. El contacte texturitzat de paret utilitza la textura de terra cristal·lina amb tint fred; object_sand_cache inclou el bioma perquè no reutilitzi pols d'oxidades. Feixos de boca i llum difusa de fanals de prova amb pigment fred; els píxels del fanal continuen càlids. No es declara eliminat tot to càlid: resta alguna bossa de llum/ombra marró al terra del muntatge, pendent de revisió específica.

Dos nous sprites generats amb image_gen integrat: drusa_quars.png i columna_quars.png, desats a assets/sprites/crystalline_new_v1, prompts exactes a PROMPTS_V2.md. AtlasTexture i preparació estables ampliats a cinc recursos, selecció determinista entre geoda, aflorament, drusa i columna per roques; no afegeix instàncies ni modifica col·lisions o partida.

crystal_new_props_check correcte amb cinc recursos i cantonades transparents (crystal-five-props-check.log). crystal_preview_check gràfic correcte amb renderer OpenGL: món, posició i màscara intactes, desament bloquejat (crystal-cold-final.log). Captura actualitzada i inspeccionada: referencies/cristallines_prova_20261128.png; pedres petites dels peus de paret ara fredes, compatibles amb la roca. Persistència de l'avís antic Image.load a crack_09; exportació i expedició completa encara no provades. Canvis limitats a l'acabat de proves, llevat de la clau de cache més precisa que no altera cap recurs.

# 28/11/2026 — objectes únics per sala i dos recursos més

Albert recorda la regla de no repetir objectes dins una sala. La selecció anterior per variant podia repetir una geoda o un quars entre decoració i jaciment. Substituïda per una assignació única compartida per sala: jaciments, singularitats, roques sòlides, obstacles i formacions ambientals (gemmes/espigues). Ordre estable amb prioritat de jaciment/singularitat, set sprites nous i recursos cristal·lins auditats addicionals. Mateix índex no es reutilitza dins la sala. Pool finit de 14 imatges: si una futura sala l'exhaureix, assert explícit per detectar que cal ampliar el lot; no s'ha acreditat aquesta regla per qualsevol món de campanya. Pedres repetitives de construcció de paret i pols no es tracten com a formacions identificatives.

Objectes identificatius grans conservats amb amplada de 38 unitats, davant les 20 de decoració petita; posicions/col·lisions originals sense afegir cap instància. Nous sprites fragment_geoda i roca_agulles generats amb image_gen integrat, originals desats a assets/sprites/crystalline_new_v1 i prompts exactes a PROMPTS_V3.md. Set recursos nous en total. Mantenir ambientació cristal·lina també per esquerdes/vetes/barrancs: verificat que _draw_ground_vein_at i _draw_ravines_in_cave consulten environment_hd/crystalline segons el perfil, sense retorn a resources oxidats en aquest camí. Aquesta inspecció de codi no equival a haver revisat visualment tots els barrancs de totes les llavors.

crystal_preview_check ampliat: assignació determinista i comprovació de no duplicats entre totes les categories inclosos els minerals en cada sala del muntatge. CRYSTAL_UNIQUE_PROPS_OK i CRYSTAL_PREVIEW_OK amb renderer OpenGL, món/posició/màscara intactes i desament bloquejat; crystal-unique-checked.log sense errors de script/shader. Captura actualitzada a referencies/cristallines_prova_20261128.png. git diff --check correcte. Es manté avís antic Image.load a crack_09 i limitacions de terra/paleta local anteriors. No és una integració a campanya ni una revisió de flora/fauna nova.

# 28/11/2026 — primera diferenciació geomètrica de cristal·lines

Per petició d'Albert, el perfil 4 del visor deixa de passar pel suavitzat de corones oxidades. Nou crystal_geology.gd deriva relleu d'alçada en plans de fractura de 22 unitats amb interpolació lineal i llavor estable; protegeix proximitat de sockets, no mou inner/outer/lower ni obertures. Les superfícies del mur no reben la microcurvatura sedimentària i la visera utilitza cares planes en lloc dels vuit trams corbats/llavi arrodonit d'oxidades. L'encaix interior de la visera es conserva.

Reduïda a la meitat la mostra de formacions penjants; substituïts cons corbats per prismes hexagonals de quars, més curts, amb cares planes i terminació piramidal. Arrels sobre la superfície lineal de la visera, sense variar el peu navegable. No s'han afegit llums ni una nova escena de món; extensió del renderer existent en memòria cau. Terra, PNG, objectes únics per sala i espècies autòctones conservats. Campanya sense aquest perfil geomètric nou.

crystal_preview_check ampliat: CRYSTAL_GEOMETRY_OK verifica determinisme, geometria exacta de peus/sockets/contorns i prismes finits; CRYSTAL_UNIQUE_PROPS_OK continua correcte. Prova headless crystal-geology-data.log i gràfica OpenGL crystal-geology-check.log correctes, món/posició/màscara intactes i desament bloquejat. Captura gràfica inspeccionada a referencies/cristallines_prova_20261128.png: corona amb plans més angulars. Revisió final crystal-geology-final.log després de precisar l'arrel dels prismes. No s'ha provat una expedició ni totes les llavors; segueixen algunes bosses càlides del terra i recursos ambientals antics. Les geodes incrustades grans al mur, fractures pròpies de galeria i més variació estructural són passos següents, no implementats per aquesta primera passada.

# 28/11/2026 — taca circular marró al terra cristal·lí

Captura d'Albert: la taca taronja rodona al costat de l'aflorament provenia de _build_wall_ground_contact, que pintava vuit cercles superposats de rebot càlid sota la visera més profunda. No era la textura aprovada ni un objecte. Retirada aquesta bossa de llum artificial exclusivament al perfil cristal·lí de proves; les ombres de les formacions també passen a pigment fred. Terra, formacions i oxidades intactes.

crystal_preview_check gràfic correcte amb CRYSTAL_GEOMETRY_OK, CRYSTAL_UNIQUE_PROPS_OK i CRYSTAL_PREVIEW_OK; registre crystal-floor-stain-fixed.log. Captura generada i inspeccionada a referencies/cristallines_prova_20261128.png: la taca circular taronja de la sala centrada ha desaparegut. Món/posició/màscara intactes, desament bloquejat. Persisteixen altres diferències de terra del muntatge en sales laterals i avís antic Image.load; no s'afirma haver resolt tota la campanya ni totes les capes ambientals.

# 28/11/2026 — terra projectat fora de les parets del visor

Captura d'Albert amb una llengua de terra per fora del recinte. Causa: la malla de terra en memòria cau aplicava només _render_project_delta(point), però les parets/boques passen per _procedural_test_floor_point (ajust de proporcions per sala del muntatge). Corregit el terra amb _render_project_relative(cave.position+point,cave.position); clau de cache inclou _procedural_test_floor_shapes. No canvia contorn lògic, navegació, textura o posició. Fora del muntatge la projecció és equivalent a l'anterior.

Continuant l'encàrrec de diferenciació: crystal_geology amplia plans de fractura a 38 unitats i relleu a +/-7; grups de tres prismes que arrenquen lleugerament dins la cara interior, lluny de boques, màxim cinc grups separats per sala. Afegits a la malla existent, sense nous focus ni nodes individuals. Encara cal afinar-ne la lectura visual: no es declara que s'hagin acabat totes les cavitats de geoda ni l'estructura de galeries.

crystal_preview_check gràfic correcte amb nova PREVIEW_FLOOR_PROJECTION_OK: vèrtexs de les malles de terra coincideixen amb la projecció que utilitzen parets al muntatge. CRYSTAL_GEOMETRY_OK, CRYSTAL_UNIQUE_PROPS_OK i CRYSTAL_PREVIEW_OK també correctes. Registre crystal-floor-projection-fixed.log. Captura actualitzada i inspeccionada: el terra de la sala lateral ja omple el recinte en comptes de deixar el parche anterior i no es veu la llengua exterior d'aquest defecte. Món/posició/màscara intactes i desament bloquejat. Avís Image.load antic continua pendent. No prova tots els angles ni una expedició completa.

# 28/11/2026 — tres famílies de contorn cristal·lí al visor

Implementat crystal_room_families.gd: cambra de fractura, geoda ampla i cambra allargada amb entrants angulars. El selector cristal·lí deriva contorns deterministes de les sales del muntatge i reconstrueix terrain_mask/walkable_mask; és un canvi de dades del visor, no només textura. Protegeix exactament el veïnat de cada boca i atenua deformacions prop del centre, organismes, materials i obstacles. No mou sales, contingut, graf ni extrems de galeria. Tres intents acotats amb intensitat decreixent; només accepta polígon triangulable amb màscara global connectada, altrament conserva el contorn original. Reconstrueix projecció i navegació del muntatge després del canvi.

En tornar a oxidades es recuperen contorns i bytes originals de les màscares; tornar a cristal·lines reprodueix les mateixes formes. Exclusiu del mode de proves, amb desament bloquejat: no migra ni regenera partides de campanya. Altres biomes encara no tenen famílies estructurals pròpies. La reserva de posicions i connectivitat global no equival a una prova exhaustiva de tots els trajectes i marges dels organismes.

Verificat: crystal_room_families_check, 50 mons i les tres famílies sobre la sala d'entrada de cadascun (150 casos acceptats), determinisme, vèrtexs finits, triangulació, boques protegides i connectivitat de màscara reconstruïda; crystal-room-families-50.log. biome_preview_check passa els vuit perfils, restauració exacta del món original i retorn determinista a cristal·lines; room-family-switch-check.log. Prova gràfica OpenGL crystal_preview_check correcta, amb geometria, objectes únics, projecció de terra i desament bloquejat; crystal-room-families.log. Captura real actualitzada i inspeccionada a referencies/cristallines_prova_20261128.png. git diff --check correcte. Persisteix avís antic Image.load a crack_09; no s'ha provat exportació, expedició completa ni rendiment sostingut d'aquesta fita. Següent pas: revisar les tres famílies visualment per separat i afinar identitat de les galeries abans d'integrar a campanya.

# 29/11/2026 — proporcions de famílies i exemplars visibles al test

Albert no percebia diferències de sala i no trobava flora/fauna. La normalització del muntatge imposava una proporció comuna a totes les sales: eliminada exclusivament en seleccionar cristal·lines (scale_y=1); el perfil es fixa abans de reconstruir projecció. Ampliades geoda i elongació/entrants, i protecció local amb mínim de pesos en comptes de producte, mantenint el veïnat exacte de boques. Es conserva triangulació/connexió amb tres intents i reserva segura; la prova de dades ara permet rebutjar una proposta no triangulable i comprova la proposta final acceptada. La rasterització de màscares considera també l'extensió real dels vèrtexs perquè una variant allargada no quedi tallada pel radi original.

El test només tenia dos exemplars de cada grup en cinc sales. Afegida preparació acotada i determinista d'exemplars de mostra a les sales que no en tenien, en emplaçaments lliures amb separació de minerals/organismes. No substitueix els exemplars existents. El visor ignora el requisit d'equip per detectar espècies; la campanya manté els filtres. Flora/fauna de mostra passen pel selector d'espècies autòctones existent. Exclusiu del muntatge aïllat, sense desament. Cal reiniciar l'execució del joc ja oberta perquè carregui els scripts actualitzats.

Verificació: crystal-families-specimens-visual.log amb renderer OpenGL: cinc sales amb flora i fauna detectables (PREVIEW_SPECIMENS_OK), tres amb desplaçament màxim de contorn superior a 3 unitats (15, 45 i 36 aprox.), proporcions naturals, objectes únics, geometria/projector de terra i desament bloquejat correctes. Les dues sales més restringides per ports encara canvien molt poc: no s'afirma que totes tinguin una silueta nova. Captura referencies/cristallines_prova_20261128.png actualitzada i inspeccionada: flora i fauna visibles a la sala centrada i fauna addicional a la lateral. crystal-families-specimens-50.log passa 50 mons x 3 famílies sobre la sala d'entrada; crystal-families-specimens-switch.log passa els vuit perfils amb restauració exacta. git diff --check correcte. Primera execució de dades havia fallat en exigir triangulació de tot intent, malgrat el rebuig acotat previst; corregida la prova i repetida. Resta revisió visual individual de totes les sales, presentació pròpia de cada espècie i rendiment sostingut/exportació. No s'ha reiniciat ni tancat la partida de l'usuari.

# 29/11/2026 — biblioteca combinable de 50 faunes i 50 flores

Encàrrec d'Albert: crear fauna/flora diferents i combinables entre biomes. Implementada organism_library.gd amb cinquanta receptes estructurals de referència per grup (deu plans x cinc adaptacions), aplicables als vuit perfils. Es tracta de composició de peces pixel art existents, no de cent PNG nous dibuixats individualment. Fauna: cuirassat, segmentat, aràcnid, cranc, rèptil, escorpí, limac, mantis, disc i eruga; flora: falguera, roseta, corall, coixinet, fong, calze, liana, canyís, bulb i arbust. Els noms són descriptors provisionals de silueta, no una taxonomia científica nova confirmada. Receptes de mostra guardades a reports/organism_library_v3.json (800 entrades: 100 x 8 biomes).

Nova recepta codificada versió 3 conserva els camps de la versió 2 i afegeix pla corporal, adaptació i bioma d'origen. La descodificació admet v2 sense afegir ni canviar les seves claus; el generador de campanya continua fent servir roll v2. Només les assignacions del visor passen a library.roll: recombina els trets base amb plans/adaptacions i freqüències preferents per bioma. Les combinacions no queden limitades a les cinquanta mostres fixes. El renderer compartit reconeix v3, compon segments/apèndixs/coronaments i aplica pigments compatibles amb el bioma; canvis morfològics addicionals per origen (pèl glacial, plaques tèrmiques, apèndixs cristal·lins, fulles de jardí, sensors profunds). Cap recurs extern ni focus nou. Posicions, nombre d'exemplars de mostra, descoberta, recompensa i desament de campanya conservats. No es generen nous depredadors ni es canvia la simulació ecològica.

Botó del visor: Catàleg · 50 faunes + 50 flores. Obre una capa de consulta amb selector de bioma i fauna/flora; tancar-la retorna al muntatge sense escriure món o perfil. Làmines a docs/referencies/organismes_v3/bioma_XX_fauna.png i flora.png. Render de 16 làmines/800 mostres amb OpenGL (organism-library-visual.log), inspeccionades les de fauna/flora cristal·lines i fauna glacial. organism_library_check passa determinisme, cinquanta parelles estructurals úniques per grup/bioma, >50 recombinacions vàlides en 100 tirades, validació de camps i compatibilitat v2 (organism-library-check.log). biome_preview_check passa els vuit perfils i obertura del catàleg sense mutar dades (organism-library-biomes-final.log). crystal_preview_check gràfic passa flora/fauna visibles en cinc sales, contorns, objectes únics, projecció i desament bloquejat (organism-library-room-visual.log). git diff --check correcte. Corregit un error inicial de tipus de Vector2 abans de repetir les proves.

Limitacions: primera biblioteca modular basada en els atles actuals; encara s'aprecia el parentiu visual entre famílies. No equival a cinquanta anatomies dibuixades a mà ni a revisió artística completa de cada combinació. Rectangles de selecció/oclusió v3 conservadors; falta validar interacció manual, animació/collision de totes les formes, rendiment sostingut i exportació. Campanya no promocionada. Següent pas: revisió d'Albert al catàleg, triar siluetes que requereixin peces noves i afinar escala/contacte en sala.

# 29/11/2026 — pantalla de recursos per bioma: objectes, fauna i flora

Ampliat el catàleg del visor existent amb tres pestanyes explícites: Objectes, Fauna (50) i Flora (50), i selector dels vuit biomes. El botó passa a dir Catàleg · objectes, fauna i flora i obre Objectes. Inventari de lectura biome_object_library.gd: lots aprovats d'oxidades, set recursos cristal·lins nous, carpetes HD/roques/barrancs/vetes/ambient/boques disponibles, versions hires etiquetades i dos fanals compartits. No són 1.261 objectes nous ni tots recursos actius a la sala: és un inventari dels fitxers disponibles (190 oxidades, 159 cristal·lines i 152 cadascun dels altres sis perfils), amb nom, categoria i lot visibles. Els candidats antics poden conservar artefactes originals; mostrar-los no els aprova ni els assigna al joc.

Objectes paginats de 24 en 24, fletxes/roda i ampliació amb un clic; un altre clic retorna a la graella. Càrrega i retall d'alfa només dels recursos de la pàgina actual, fora del dibuix recurrent; conserva PNG originals. Fauna/flora mantenen les cinquanta receptes de mostra i animació modular. El catàleg pausa el moviment del muntatge i impedeix que clics/roda passin al món. Esc o Tanca el catàleg retorna a la prova. No modifica distribució, màscara, descoberta, inventari, perfil ni desament.

Verificació gràfica OpenGL: biome_catalogue_check recorre totes les pàgines dels vuit biomes, comprova rutes existents/sense duplicats, límits de pàgina, càrrega de totes les miniatures, ampliació/retorn i pestanyes (biome-catalogue-check.log: BIOME_CATALOGUE_ALL_OK, 1.261 entrades). Captures de primera pàgina a referencies/catalogue_biomes/bioma_XX_objectes.png i ampliació cristal·lina. Inspeccionades la graella i ampliació de cristal·lines; corregida amplada de pestanyes per veure simultàniament Objectes/Fauna/Flora. La prova gràfica de les 16 làmines d'organismes continua correcta (biome-catalogue-organisms.log). Integració biome_preview_check comprova els perfils, obertura i bloqueig d'entrada/moviment sense mutar les dades (biome-catalogue-integration.log). git diff --check correcte. Limitacions: no equival a revisió artística individual de 1.261 fitxers ni a validació d'exportació; els lots antics es presenten tal com són. Següent pas: revisió d'Albert del catàleg i tria de recursos que s'han d'acabar o substituir.

# 29/11/2026 — boques naturals al muntatge de sales oxidades

Primera passada: es van connectar les il·lustracions 01, 05 i 06 al muntatge i es van pre-carregar. Aquesta orientació i captura inicial han quedat supersedides per la revisió següent.

### Revisió — només S02-B19, gir segons la fletxa interior

Retirades del muntatge totes les boques naturals excepte B19 (G18) de la segona sala de prova, S5/cova 5. La direcció es calcula amb el socket real i la seva fletxa verda `entry_inside`; així l'obertura de la il·lustració mira cap a dins de la sala i no cap enfora al llarg de la galeria. Manté l'ancoratge, l'amplada i els recursos 01/05/06. Canvi exclusiu del muntatge de proves; no altera graf, geometria, màscares ni partida.

`gallery_entrance_sprite_check.gd` comprova selecció exclusiva de Sala 02+B19, que les altres sortides quedin ocultes, l'orientació contra la fletxa interior en vuit angles, pre-càrrega dels PNG i invariància de món/posició/descoberta. El seed fix del muntatge no connecta B19 a S5; per tant la comprovació és de regla i socket, no una inspecció gràfica de B19 al seed fix. Cal provar visualment amb el món de la captura d'Albert i ajustar l'ancoratge si cal.

### Variants orientades de boca — 29/11/2026

Creat un conjunt de 12 entrades obertes frontals/laterals i 6 dorsos sense entrada visible per a coves oxidades. Les làmines font i els PNG retallats es conserven al repositori. Al visor, la direcció projectada de `entry_inside` decideix si cal ensenyar l'obertura (semiplà inferior, inclosos els laterals) o el dors (semiplà superior); després es gira el sprite perquè l'eix de la boca segueixi exactament la fletxa verda. El sector selecciona una de les dotze orientacions obertes o sis variants d'esquena. L'escala, l'ancoratge i la restricció de prova S02-B19 es mantenen; el graf i la navegació no canvien.

Albert selecciona explícitament per a B19 la variant de dalt a la dreta de la segona làmina de boques obertes (`natural_open_09`). Després de veure-la al joc, demana girar-la almenys 45° a l'esquerra: la seva perspectiva visual no comparteix l'eix base de les altres boques. Afegida una compensació específica de −45° només per a `natural_open_09`; les altres orientacions mantenen el seguiment directe de la fletxa. A continuació, Albert demana que la base recolzi a l'alçada del terra i que la llum surti de dins. L'ancoratge passa al punt mitjà de les arestes que defineixen el contacte amb el paviment, el PNG s'alinea pel marge inferior i s'hi afegeix llum càlida difusa a la llinda i sobre el terra en direcció a la sala. La bateria `gallery_entrance_sprite_check.gd` comprova les 12 orientacions obertes, sis dorsos, assignació fixa de B19, correcció angular i precàrrega; aquesta prova no valida visualment el contacte ni la llum. Falta inspecció gràfica després del canvi; la llavor fixa del muntatge no connecta B19 amb S5. Ús limitat a proves, sense canvis al graf ni a campanya.

### Ajust de l'alçada de B19 — 29/11/2026

Després de revisar la captura d'Albert, el sprite i la llum difusa baixen conjuntament 20% de l'amplada de l'obertura des del punt mitjà calculat del paviment. El desplaçament només afecta la pell gràfica al visor de proves; no canvia el socket, la geometria, les màscares, el moviment ni el graf. Afegida una comprovació al test perquè l'ancoratge nou s'allunyi cap avall del punt original en la proporció esperada. Verificat amb Godot 4.7.2: `gallery_entrance_sprite_check.gd` retorna `GALLERY_MOUTH_DIRECTION_OK` i `GALLERY_MOUTH_TEST_OK`; `git diff --check` correcte amb només avisos de conversió CRLF. Reiniciat el muntatge gràfic de prova amb `--portal-b19-closeup`; B19 és visible i el visor queda obert per revisar l'alçada amb el canvi. La prova funcional no substitueix una valoració artística final.

### Segona boca de prova — B25

Correcció després de la revisió d'Albert: B25 va al costat de Sala 02. El primer muntatge l'havia assignat i enfocat a Sala 01, i una paret posterior tapava el sprite. Ara el corredor parcial 24 selecciona l'extrem de Sala 02 per al muntatge, la descoberta i la boca visible; `natural_open_08` queda assignada a Sala 02, al costat de B19 (`natural_open_09`). El sprite natural de les boques del visor es dibuixa després de les parets, perquè el marc no quedi ocult segons la direcció projectada. `--portal-b25-closeup` enfoca l'extrem correcte de Sala 02 amb zoom 4, mostrant la llinda i el paviment del voltant.

La prova automatitzada fixa ara la llavor 134050 del muntatge gràfic i comprova que B25 aparegui al renderer de Sala 02, que no aparegui a Sala 01, que conservi `natural_open_08` i que el món/transitabilitat no canviïn. Verificat amb Godot 4.7.2: `gallery_entrance_sprite_check.gd` retorna `GALLERY_MOUTH_DIRECTION_OK` i `GALLERY_MOUTH_TEST_OK`; captura OpenGL inspeccionada: B25 és visible a Sala 02 amb la llum interior i el terra enquadrats. Visor de prova deixat obert amb `--portal-b25-closeup`. El canvi continua limitat al mode de proves.

### Correcció d'orientació de B25 — 29/11/2026

Després de la revisió d'Albert, `natural_open_08` gira 90° cap a la dreta respecte de l'eix d'entrada (dues correccions de 45°); el socket i l'ancoratge al terra no es mouen. La llum interior gira amb la il·lustració perquè continuï sortint per l'obertura. Test ampliat per verificar la correcció total +90° de B25 i −45° de B19 en vuit orientacions. Godot 4.7.2: `gallery_entrance_sprite_check.gd` torna a passar i la captura OpenGL inspeccionada mostra B25 al costat de Sala 02 amb el nou angle; test visual deixat obert.

### B25 més endinsada al mur — 29/11/2026

A petició d'Albert, el marc de B25 es desplaça un 16% de la seva amplada aparent cap al mur, en direcció oposada a l'interior de la sala. El punt de contacte continua calculant-se des de les arestes transitables i conserva la mateixa alçada; la llum es mou amb el marc. El test comprova aquest desplaçament horitzontal en relació amb l'ancoratge de terra. Godot 4.7.2: `gallery_entrance_sprite_check.gd` passa amb la boca a Sala 02; pendent revisió artística de la distància d'inserció.

### F5 · Comparació d'eixos de les boques pixel art

F5 mostra o amaga l'eix rosa del sprite i l'eix verd discontinu cap a dins de la sala, tots dos des del pivot amb què s'ha dibuixat la imatge. L'etiqueta indica el PNG, l'angle respecte de l'horitzontal de pantalla i la diferència signada respecte de l'eix de la sala. F3 continua mostrant el socket en la seva posició real. La fletxa rosa representa l'eix local aplicat al PNG, amb el mateix gir que la llum. La perspectiva pintada al PNG es compara a ull.

Verificat amb Godot 4.7.2 en mode headless: `gallery_entrance_sprite_check.gd` passa. Pendent comprovar visualment la llegibilitat de les fletxes a B25 i B19.

Correcció després de la captura d'Albert: la fletxa rosa de B25 i B19 es calcula amb dos punts marcats manualment a cada PNG, el terra interior i el llindar. Tots dos passen pel mateix desplaçament, gir i escala que el dibuix. La referència verda surt del llindar. L'angle és una estimació de la perspectiva pintada. El muntatge conserva el gir i la col·locació per poder valorar-ne la diferència real. Verificada la prova existent de boques en mode headless. La superposició queda pendent de revisió visual al visor.

F5 també mostra H en blau clar, entre els costats del llindar, i V en groc, del llindar a la corona de l'arc. Els graus indiquen la desviació respecte de l'horitzontal i la vertical de pantalla. Els punts s'han estimat sobre els PNG de B25 i B19. La prova existent de boques passa en mode headless amb Godot 4.7.2. Pendent valorar la llegibilitat amb F5 al visor.

Correcció de B25 després de la captura amb F5. El sprite es reflecteix horitzontalment i el gir alinea l'eix pintat amb la direcció de la galeria cap a la sala. El llindar conserva la posició anterior i la llum en segueix la direcció. La prova de Godot 4.7.2 en mode headless verifica l'alineació en vuit angles i conserva les comprovacions de navegació. Pendent valorar el contacte amb la roca al visor.

### Editor per marcar la direcció dels sprites de boca

El botó «Editor de boques» del visor obre els 18 PNG d'oxidades en l'orientació original. Es poden arrossegar els dos extrems de la fletxa i desar l'angle i els punts en píxels per fitxer a `user://mouth_sprite_directions.json`. B25 i B19 estan identificades al selector. El fitxer conté els marcatges d'Albert per aplicar-los després al visor i a la col·locació.

Godot 4.7.2 en mode headless ha carregat els 18 PNG, ha rebut un arrossegament per la interfície i ha comprovat el desament i la recuperació dels punts amb dades temporals. Queda pendent el marcatge manual d'Albert.

Importats els 18 marcatges d'Albert a `scripts/mouth_sprite_directions.gd`. El visor gira els PNG a partir del vector marcat i F5 projecta els dos punts originals. La B25 torna a emprar el PNG sense reflexió i es conserva la posició del llindar. H i V continuen mesurant els punts de l'arc i del llindar. Godot 4.7.2 headless confirma l'alineació dels 18 eixos en vuit direccions i la invariància del món. Pendent revisar visualment l'encaix de B19 i B25.

Després de revisar la captura de B25, el llindar del PNG i la llum es col·loquen al centre del tall de la cara interior del mur, a nivell de terra. El gir segueix el marcatge d'Albert. La prova headless de boques confirma la coincidència del llindar de F5 amb el tall de la sala 02. Pendent valorar visualment la unió de la textura amb la roca.

Al visor de proves, els sprites de boca es dibuixen després del fons de la sala i abans de les llums i del conjunt d'objectes ordenats en profunditat. Això permet que llums, decoració i unitats se superposin als sprites de boca. La prova headless de boques passa. Pendent la comprovació visual de les superposicions a la sala 02.

La B25 recula fins al 85% del gruix del tall, mesurat des de la cara interior del mur cap a l'exterior al llarg de la galeria. El llindar i la llum comparteixen el nou punt a nivell del paviment. La prova headless confirma que el llindar del sprite cau al punt enfonsat. Pendent valorar visualment la unió amb la roca.

Revisió de l'encaix de B25: el sprite s'escapça al contorn de la cavitat, amb un marge d'alfa gradual. La paret procedural fa de marc i els blocs exteriors pintats al PNG deixen de cobrir-la. La prova headless continua passant i la captura OpenGL de la sala 02 mostra el marc integrat i la làmpada davant. Encara es veuen dos petits retalls foscos al paviment proper a la boca.

B25 avançada cap a la sala del 85% al 45% del gruix del mur. Conserva el retall difuminat i la làmpada passa per davant. Verificat amb la prova headless i una nova captura OpenGL. Queda pendent la valoració del nou encaix al visor.

Ampliat el retall de la B25 a la part baixa perquè sobresurtin algunes pedres als costats del llindar. La vora es conserva difuminada. Captura OpenGL de la sala 02 revisada amb la làmpada davant. Pendent valorar la quantitat visible al visor.

Segona ampliació del retall de B25, amb més blocs visibles als dos costats i al peu del marc. La captura OpenGL de la sala 02 confirma que hi ha més roca visible i que la corona encara es fon amb la paret. Pendent valorar l'acabat al visor.

Gir visual de 8° cap a l'esquerra al voltant del llindar de B25 per abaixar els blocs del costat esquerre cap al paviment. L'ancoratge i la direcció de la llum es mantenen. Captura OpenGL revisada. F5 reflecteix el gir visual com a diferència angular respecte de la galeria.

El visor omet la grava decorativa de sala que se superposa al peu o al llindar dels sprites de boca. El filtre utilitza el rectangle dibuixat de la pedreta i la transformació del sprite de la boca. La captura OpenGL de B19 confirma que les pedretes sobre els blocs del marc desapareixen. Els altres objectes segueixen el seu ordre de dibuix.

B25 avançada cap a la sala un 30% de la fondària anterior, del 45% al 31,5% del gruix del mur. La prova headless de boques passa i confirma la posició del llindar. Pendent revisió visual al visor.

Generalització al visor de coves oxidades: les 16 boques visibles de les cinc sales tenen sprite, inclosos els dos extrems de les cinc galeries completes i els sis extrems parcials. Cada boca tria l'eix marcat més proper en la família oberta o de dors, amb reflexió horitzontal si redueix el gir. Per defecte el llindar s'ancora al tall de roca, s'aplica una vora difuminada i es retira la grava superposada. B19 i B25 de Sala 02 conserven els ajustos manuals. Les malles del difuminat es reutilitzen per mida.

La prova headless verifica el recompte de boques, els 18 eixos, l'ancoratge de B25 i la invariància del món. Captura OpenGL general de les cinc sales revisada. El llindar de les variants sense punts propis s'estima dins el PNG i queda pendent revisar de prop els encaixos individuals.

Les boques d'esquena del visor es dibuixen amb el PNG complet. El mur i la coberta de la seva galeria s'atenuen localment davant del dors perquè sigui visible. Els objectes es continuen dibuixant davant del sprite. La prova headless de boques passa. A la captura OpenGL de la sala 02 es veuen els dorsos de B03 i B07.

L'exclusió de grava decorativa cobreix el rectangle sencer del sprite de boca, també la part alta dels dorsos. Comprovat en una captura OpenGL de la B07: les pedretes superposades al dors desapareixen i els altres elements de sala continuen visibles.

El visor amplia el contorn transitable de les sales petites i mitjanes, fins a un 16% i un 8% de creixement radial respectivament. El marge entre sales i la proximitat a les boques limiten l'expansió. Es recalculen les màscares i es recuperen els contorns previs si la connexió falla. Amb la llavor 134050, els contorns de les sales 04 i 05 guanyen aproximadament un 11% i un 25% d'àrea respecte del món generat. Captura OpenGL revisada i prova headless de boques i connectivitat superada. Pendent valorar l'espai a la vista de prop.

El generador de campanya v225 aplica un 16% més de radi base a les sales petites i un 8% a les mitjanes. Els contorns ampliats entren al càlcul d'emplaçament, galeries i màscares. S'aplica als estrats que es generen; els desats contenen els contorns propis. El visor conserva la distribució fixa i aplica els percentatges una sola vegada. Validats 92 mons en els vuit perfils, sense errors de connectivitat ni ús de la distribució de reserva. Superades la prova de campanya i la prova de les 16 boques del visor en mode headless. L'avís de col·locació de relíquia de la llavor 134050 també apareix amb les mides anteriors.

### Boques pixel art a la partida normal — 29/11/2026

Les boques obertes i els dorsos pixel art calibrats ja es dibuixen a les sales isomètriques de la campanya al bioma oxidat. Cada sprite es tria segons la direcció de la seva galeria, es gira amb els punts marcats a mà i segueix el llindar real del mur; els dorsos també es mostren. Les boques comparteixen la cua de profunditat amb els objectes: les roques, fauna i altres elements més propers passen davant d'una entrada del fons, mentre que una boca frontal tapa la boca posterior quan se superposen. Les boques posteriors solapades s'endinsen lleument per reduir vores velles visibles. Els retalls de coberta i les zones sense grava es registren abans de dibuixar les galeries i els objectes. La passada de roca frontal conserva la silueta del mur. Els altres biomes conserven la boca geomètrica fins que tinguin il·lustracions pròpies. Això no canvia el graf, els sockets, les col·lisions ni la navegació.

Verificat amb Godot 4.7.2: importació/headless correcte; `gallery_entrance_sprite_check.gd` passa (18 eixos, llum/llindar i invariància de món); `main_campaign_oxide_check.gd` passa en mode de joc viu i valida l'escena principal, el generador i les galeries. La comprovació de campanya va detectar canvis simultanis als fitxers de partida, coherents amb un joc obert; es va repetir amb `--live-game-running` i no es van alterar els desats. Pendent revisió visual interactiva al perfil nou d'Albert.

### Occlusió de galeries a la campanya — 29/11/2026

Les cobertes de galeria del bioma oxidat incorporen ara la geometria de profunditat de totes les sales descobertes i visibles, no només les dues sales connectades als extrems del túnel. Això permet que les parets intermèdies tapin els trams de galeria que passen per darrere seu en la projecció isomètrica. Les parets desconegudes i fora de pantalla no es generen per a aquesta comprovació; el graf, les boques i el recorregut no canvien. La prova `main_campaign_oxide_check.gd` ara comprova que la coberta inclogui les sales visibles. `git diff --check` passa; no s'ha pogut executar el guió de prova en aquesta sessió: la instància de Godot existent retorna només el banner d'arrencada i no arriba a executar el test. Pendent validació visual amb la mateixa vista ampla de l'usuari.

### Llum i posició de boques — 29/11/2026

La llum interior del sprite i la lluentor del terra/galeria ara consulten l'accessibilitat real de la boca des de la sala; una sortida amb cadenat no emet llum ni obre el tall de llum de la coberta. Es conserva la distància prèvia de totes les boques pixel respecte a la paret, inclòs l'ajust calibrat de B25. La prova de boques manté la verificació de l'ancoratge de B25. `git diff --check` passa; la prova headless continua pendent perquè la instància local de Godot no ha executat el script.

### Superposició fauna i càrrega de galeries — 29/11/2026

Les boques es dibuixaven al final per evitar que la fauna tapés l'obertura, però això posava també les entrades del fons per davant dels objectes. La cua de profunditat actual resol aquesta superposició per posició. Les cobertes de galeria incorporen només parets de sales descobertes que se superposen a la seva caixa projectada, en comptes d'afegir totes les sales visibles a cada viewport 3D. Això limita el treball i els meshes de profunditat quan es revela una galeria nova. El registre existent de moviment marca l'ordre de clic en 2,7 ms, però el recorregut complet tenia p95 de 53 ms i màxim de 97 ms; queda pendent una nova mesura visual de l'entrada a galeria perquè Godot no ha executat els scripts de prova en aquesta sessió.

### Occlusió entre boques i decoració — 29/11/2026

Les entrades pixel es preparen abans de pintar cobertes i grava per registrar els retalls de paret i l'exclusió de pedretes. Després, cada boca s'ordena per profunditat amb la resta d'objectes. Una boca del davant tapa la del darrere; els objectes del davant també tapen les boques posteriors. En solapaments entre boques només es desplaça cap endins la posterior; les altres mantenen la distància calibrada prèvia, sense l'avanç general del 30%. La captura d'Albert va trobar que `push_back` no s'havia passat a la funció de dibuix del sprite; ara es propaga per les dues funcions. `git diff --check` passa. La prova de boques en Godot headless ha passat; falta revisió visual interactiva.

Correcció visual a partir de la captura posterior: el retrocés de boques solapades passa del 8% al 18% de l'ample i la detecció considera millor l'alçada real dels sprites. Les parets antigues es retallen sota tots els sprites pixel perquè no els tallin per davant. B25 passa de `natural_open_08` (silueta massa esbiaixada) a `natural_open_10`, mantenint el llindar dins la paret. Actualitzat el test de B25; `gallery_entrance_sprite_check.gd` passa en Godot 4.7.2, també verifica invariància del món i navegació. Pendent inspecció visual interactiva per confirmar que la boca dreta és la variant desitjada.

La captura següent va revelar que la coberta de galeria de campanya es renderitza com una capa pròpia damunt del dibuix de la sala i encara no rebia els retalls pixel. Ara cada coberta rep les màscares de les boques del seu corredor, igual que la prova, perquè no tapi la boca en entrar o arribar a una sala. Verificat `gallery_entrance_sprite_check.gd` i `main_campaign_oxide_check.gd` amb `--live-game-running`; les comprovacions de boques, sostres coneguts i camins desconeguts passen. L'advertiment preexistent de col·locació de relíquia de l'estrat 1 continua apareixent a la prova de campanya. Pendent inspecció visual interactiva en el mateix punt d'arribada de la captura.

### Progressió d’equip i magatzem de perfil — 29/11/2026

Els 20 nivells d’equip es reparteixen entre les vuit zones. Els límits són 3, 5, 8, 10, 13, 15, 18 i 20 en arribar als estrats −1, −4, −7, −10, −13, −16, −19 i −20. La superfície ja permet preparar equip fins al nivell 3. El límit segueix la profunditat rècord del perfil i s’aplica tant a la recerca com a la fabricació, inclosos l’escut i el projector. Els nivells ja fabricats en desats antics es respecten. Una expedició nova comença amb equip de nivell 1 i conserva l’accés als nivells desbloquejats.

El magatzem de la base de superfície permet dipositar o retirar ferro, quars, magnetita i punts de recerca per quantitat. Cada moviment desa el saldo de la motxilla i del magatzem conjuntament. Els recursos dipositats es conserven entre expedicions i els perfils anteriors comencen amb el magatzem buit.

Godot 4.7.2 en mode headless ha verificat els vuit límits, el bloqueig de compres, el desament i la recàrrega dels saldos, una expedició nova amb la mateixa profunditat rècord i la retirada dels quatre recursos. Prova amb dades d’usuari temporals. Pendent revisió visual interactiva de la finestra del magatzem.

La motxilla és un equip millorable al taller amb recerca i fabricació pròpies. Surt al nivell 1 amb 40 espais i guanya 12 espais per millora. Cada unitat de mineral i cada punt de recerca comparteixen la mateixa capacitat. L’inventari i el magatzem mostren l’ocupació. Si l’extracció sencera no hi cap, la veta queda disponible. Els punts nous que no hi caben queden pendents i s’abonen al magatzem quan l’expedició torna a la superfície. El magatzem només s’obre des de la base exterior. En carregar desats antics amb més càrrega de la permesa es manté la càrrega existent fins que el jugador la faci servir o la descarregui.

Godot 4.7.2 en mode headless ha verificat el límit de retirada amb la motxilla plena, el lliurament de punts pendents, la fabricació de la motxilla de nivell 2, el seu desament i la tornada a nivell 1 en iniciar una expedició nova. Pendent validar visualment el diàleg i ajustar capacitats segons el ritme de partida.

La motxilla té un sprite pixel art propi a `assets/ui/equip_motxilla.png`. S’ha creat amb l’atles d’equip existent com a referència visual i apareix a l’inventari, el taller i la pestanya de recerca. Importació de Godot 4.7.2 completada. Pendent veure la llegibilitat de la icona dins del joc a diferents resolucions.

La franja de Recursos de la pantalla de joc mostra la motxilla i els espais ocupats. Clicar la fitxa obre el detall de ferro, quars, magnetita i punts de recerca amb saldos actualitzats. El magatzem de perfil continua accessible des de la superfície. Comprovat en Godot 4.7.2 en mode headless amb el senyal del botó i una actualització de la càrrega amb la finestra oberta. Pendent revisió visual de la franja en pantalles petites.

La fitxa de motxilla de la franja de Recursos mostra també el nivell actual i una barra amb el percentatge de càrrega. Godot 4.7.2 ha comprovat el parseig de `main.gd` amb `--check-only`. Pendent revisió visual de la fitxa.

La graella de Recursos inclou motxilla, magatzem i refinadora com a fitxes clicables amb icona, sense una fila d’accions separada. El magatzem roman visible però queda desactivat i atenuat fora de la base exterior; la refinadora conserva l’accés des de la base i el taller del bioma. S’ha corregit una propietat d’icona no compatible de `Button`, detectada al depurador d’Albert. Godot 4.7.2 ha iniciat el projecte en mode headless durant quatre fotogrames sense errors de runtime. Pendent revisió visual de la barra en resolucions diferents.

A la pestanya Investigació, cada equip té els seus botons d’aportació i barres de progrés dins de la fitxa. Només s’hi mostren els recursos requerits per al proper nivell. Les aportacions s’apliquen directament a l’equip de la fitxa. Godot 4.7.2 ha comprovat el parseig de `main.gd`. Pendent revisió visual de les fitxes.

La graella de fitxes d’equip de la pestanya Investigació ara usa quatre columnes. El projecte s’ha iniciat en mode headless a Godot 4.7.2 sense errors; pendent validar densitat i llegibilitat en mode gràfic.

Els cartells del món (sales, boques, accessos i base) i els rètols de progrés d’extracció/escaneig es pinten en un overlay frontal perquè parets i galeries no els tapin. A les boques pixel, els elements decoratius que se superposarien al llindar des del davant s’ometen visualment; els elements al fons continuen sortint darrere la boca. Godot 4.7.2 ha comprovat el parseig de `main.gd` amb `--check-only` i `git diff --check` no ha trobat errors d’espais. Pendent comprovació visual interactiva amb boques laterals i una extracció activa.

### Límit de recerca visible — 29/11/2026

Cada fitxa de la pestanya Investigació mostra al costat del nivell el límit d’equip actual i quin bioma cal assolir per ampliar-lo. A l’inici s’hi llegeix que el màxim és nivell 3 fins a arribar al bioma 2; el text s’actualitza amb els límits de les zones següents i desapareix com a bloqueig en desbloquejar el nivell 20. La graella continua amb quatre columnes. Pendents revisió visual i comprovació de parseig amb Godot.

### Iconografia de recursos — 29/11/2026

S'han actualitzat les icones SVG de refinadora i magatzem amb una silueta pixel art industrial, metall fosc, reforços taronja i indicadors cian, en línia amb l'equip i les bases. Les fitxes de ferro, quars i magnetita ara mostren els sprites d'aflorament que ja s'utilitzen al joc (`ore_ferro_intacte`, `ore_quars_intacte`, `ore_magnetita_intacte`) en comptes de les miniatures de l'atles antic. Godot 4.7.2 ha reimportat les dues SVG i el projecte ha iniciat en mode headless sense errors. `git diff --check` passa; resta revisar-ho visualment a la pantalla de joc.

### Edificis de serveis i millores de base — 29/11/2026

La base exterior té punts d'interacció separats per a Inventari, Relíquies, Catàleg biològic, Equip, Investigació, Refinadora i Magatzem. S'hi han afegit sprites isomètrics transparents de refinadora, laboratori d'investigació, arxiu de relíquies i caixes de magatzem en l'estil de les bases existents; ara es fan servir refinadora, arxiu i magatzem, mentre el laboratori queda disponible a l'atles per a futures ampliacions.

Refinadora i Magatzem tenen nivells persistents de perfil, limitats pel progrés de bioma i investigats des de la seva fitxa a Investigació. Cada nivell de refinadora suma cinc operacions per conversió (nivell 1: cinc); el magatzem comença amb 200 unitats compartides entre ferro, quars, magnetita i recerca, i guanya 150 unitats per nivell. La capacitat plena impedeix dipositar més fins a retirar recursos o millorar l'edifici. Els nivells persisteixen en començar una expedició nova. Els valors d'equilibri són provisionals.

Godot 4.7.2 ha importat l'atles de serveis i ha iniciat el projecte en mode headless durant quatre fotogrames sense errors. `git diff --check` no troba errors d'espais (només avisos de conversió LF/CRLF ja presents). Limitació: no s'ha fet una inspecció visual interactiva ni una prova de compra/desament de les millores; les posicions, clics i llegibilitat de les set instal·lacions resten per revisar en pantalla.

### Fitxes de recursos i bateria de polsos — 29/11/2026

Les fitxes de Refinadora i Magatzem mostren ara els sprites isomètrics dels edificis en el mateix format de targeta que la Motxilla i les fitxes d’Equip; també indiquen el nivell de cada instal·lació i s’actualitzen en millorar-la. La graella d’Investigació permanent passa de quatre a cinc columnes. La targeta d’estat del projector continua a Equip, i l’acció amb els recanvis i la icona de bateria marcada amb el senyal cian de polsos s’ha separat al grup Subministraments. La càrrega i el nombre de recanvis es refresquen amb l’estat del projector. Godot 4.7.2 ha importat el projecte i l’ha iniciat en mode headless durant quatre fotogrames; en el primer inici s’ha detectat i corregit l’accés no protegit a la barra de l’escut, i la segona arrencada no ha mostrat errors. Limitació: no s’ha fet una inspecció visual interactiva; cal comprovar amplades, icones i llegibilitat de les cinc columnes en pantalla.

### Accessos i portals — 29/11/2026
Afegit edifici interactiu PORTALS a la base exterior amb l’atles de serveis. Els rètols de base i accés deixen de dibuixar-se quan el seu ancoratge surt de la vista, evitant que quedin enganxats sobre l’inventari. La coberta de galeria es difumina als dos collars connectats per reduir la superposició sobre les boques pixel. Arrencada Godot 4.7.2 headless sense errors; pendent revisió visual interactiva de les unions i el nou edifici. El dibuix de portals reutilitza provisionalment el mòdul de laboratori disponible a l’atles.


Correcció 29/11: retall explícit de la coberta contra la silueta projectada de la sala actual, amb cache per sala/zoom. Retirada l’exclusió completa d’objectes per solapament amb boques; es conserva la de grava. El cartell d’extracció no es repinta si l’acció ja ha finalitzat o s’ha cancel·lat; tolerància final del temporitzador d’1 ms. Arrencada headless Godot sense errors; pendent validació visual del shader i reproducció interactiva de l’extracció. El retall usa l’envolupant convexa de la sala i pot retirar massa coberta en sales còncaves.


29/11 — Vista interior: les cobertes de galeries connectades a la sala on es troba físicament l’explorador s’ometen; es mantenen les boques pixel. Mateixa regla al renderer de prova i campanya. L’overlay de cartells es redibuixa també quan es buida el registre, eliminant el darrer cartell d’extracció que quedava retingut al canvas. Arrencada headless Godot 4.7.2 sense errors. Pendent comprovació visual interactiva de la transició sala/galeria.


29/11 — Cobertes des del llindar: es restaura la coberta exterior mentre l’explorador és dins la sala, conservant el retall contra la silueta de la sala. Si no hi ha tram recorregut es cobreix el mateix inici curt que dibuixa el terra, sense revelar la ruta desconeguda. Eliminada la transparència inicial del collar que deixava el terra exposat. Godot headless inicia sense errors; pendent revisió visual de les entrades frontals i posteriors.


29/11 — Els recanvis de bateria del projector tornen al peu de la seva targeta d’Equip, amb el mateix format de botó i icones que la bateria del casc. Retirat el grup separat de Subministraments. Manté el bloqueig de recàrrega per sobre del 10% i el recompte actualitzat. Arrencada headless sense errors; pendent inspecció visual.


29/11 — Recursos: targetes de minerals compactades a 90 px mínims, amb contingut centrat verticalment i etiquetes centrades. La secció ja no absorbeix espai horitzontal sobrant. Il·lustracions minerals en un espai de 70 × 70; microscopi de recerca ampliat de 30 a 64 px i centrat en el mateix espai. Recerca conserva 112 px per llegibilitat del títol. Godot headless inicia sense errors; pendent revisió visual a la resolució d’Albert.


29/11 — Investigació permanent passa a sis columnes, a petició d’Albert. Pendent revisió visual de la llegibilitat.

29/11 — Investigació distribueix les fitxes en set files, calculant les columnes segons el nombre d’equips. Pendent revisió visual.

29/11 — Aclariment d’Albert: Investigació ha de tenir set columnes. Aplicat; substitueix la distribució en set files.

29/11 — Investigació: alçades uniformes per capçalera, llegenda de límit i etiquetes de recursos; punts i minerals tenen les barres alineades, amb espai reservat per dues línies de text. Pendent revisió visual.

29/11 — Motxilla traslladada de Recursos a Equip a la franja inferior; conserva nivell, càrrega i accés al contingut. Ajustat el nombre de columnes dels dos grups. Pendent revisió visual.

29/11 — Investigació ocupa l’alçada de pantalla disponible, inclosa la franja abans reservada a Equip. Fitxes compactades amb set columnes, marges i espais reduïts, icones de 26 px i botons de 22 px per mostrar les quinze fitxes alhora. Godot headless inicia sense errors. Pendent comprovació visual en resolucions petites; el scroll es conserva com a reserva.


29/11 — Barres d’aportació: etiquetes amb dues línies explícites (nom i saldo), màxim dues línies i expansió vertical compartida, per mantenir progressos i botons a la mateixa alçada encara que el nom sigui més llarg. Godot headless sense errors; pendent inspecció visual.


29/11 — Investigació: Magatzem, Refinadora i Motxilla agrupats a la darrera fila. Una fitxa al costat mostra la llegenda comuna del límit per bioma, retirada de les capçaleres individuals per alliberar espai. Es mantenen els límits numèrics de cada equip. Arrencada headless Godot sense errors; pendent validació visual de la fila inferior.


29/11 — Aclariment: restaurat l’ordre original de les investigacions. La franja inferior conté la llegenda comuna de límit i accessos visuals de Refinadora, Magatzem i Motxilla com els de la barra del joc. Nivells i càrrega es refresquen en obrir Investigació; magatzem desactivat fora de superfície. Arrencada headless sense errors; pendent revisió visual.


29/11 — Afegits botons de millora directa sota els accessos de Refinadora i Magatzem a Investigació. Mostren el nivell següent, bloqueig de bioma o investigació pendent; indiquen el cost en tooltip i només permeten millorar a superfície amb recursos suficients. Reutilitzen el pagament i desament existents. Godot headless sense errors; pendent revisió visual.


29/11 — Bloc del límit per bioma traslladat a sobre de les primeres targetes d’Investigació; els accessos de serveis continuen a sota. Pendent revisió visual.

29/11 — Refinadora i Magatzem tenen targetes completes dins la graella d’Investigació amb icona d’edifici, nivell, aportacions de recerca/minerals i botó de millora de l’edifici a la mateixa targeta. El botó respecta superfície, investigació, cost i límit de bioma. Godot headless sense errors; pendent inspecció visual.


29/11 — Llegenda de límit per bioma condensada en una línia, sense títol separat ni paràgraf explicatiu. La resta de targetes es conserva.

30/11 — Investigació separada per etiquetes de tipologia: Equip d’exploració, Defensa, Subministraments i transport, i Edificis. Cada grup conserva graella de set columnes i la llegenda compacta de límit queda sobre el conjunt. Godot headless inicia sense errors. Pendent inspecció visual; els grups augmenten el nombre de files i poden requerir scroll.


30/11 — Retirats els dos botons duplicats sota els accessos de serveis. Les millores continuen a les targetes completes d’Edificis.

30/11 — Graelles de tipologia d’Investigació amb set cel·les uniformes, espais reservats en grups incomplets i una mateixa alçada de targeta compartida. Amplades recalculades en redimensionar el contingut. Compra de Bateria de polsos moguda de Reparacions a Subministraments dins Polsos. Godot headless inicia sense errors; pendent revisió visual de les mides.


30/11 — Correcció d’ordre de composició: tots els painters de paret de sala tenen z_index 1 i les cobertes de galeria z_index 0. L’ordre de crides i move_child ja no pot posar una coberta per davant d’una paret de sala. Es mantenen els retalls de boques i les màscares d’objectes. Godot headless ha arrencat sense errors; pendent comprovació visual del cas de sala 14 i dels objectes davant les parets.


30/11 — Avaries més greus: impacte inicial de 35–55 punts; vestit perforat suma 1,5 O₂/s i 0,35 punts/s de desgast abans de resistències; dipòsit avariat suma 1 O₂/s; casc avariat multiplica bateria per 2,5. Casc/dipòsit/eines deterioren contínuament mentre avariats, fins al doble a profunditat 20. Reutilitzats els mateixos càlculs de consum/desgast per simulació i estimació d’alertes. Freqüència d’incidents conservada; valors provisionals per equilibrar. Godot headless arrenca sense errors; pendent sessió jugable per valorar temps de reacció i mortalitat.


30/11 — Corregit creixement d’alçada de les targetes: el càlcul acumulava mínims de layouts anteriors; ara alçada base compartida de 240 i ajust d’amplada només amb contenidor vàlid. Equip i millores incorpora pestanyes Edificis (Refinadora/Magatzem amb botons i nivells actualitzats) i Motxilla (capacitat i millora existents, traslladada de Subministraments). Godot headless sense errors; pendent inspecció visual.


30/11 — HUD: Equip ordenat Vida, Escut, Casc, Vestit, Motxilla, Oxigen, Mineria, Escàner. Material de camp agrupa Balisa, Escala, Caixa d’eines i Farmaciola. Projector i Botes conservats en Defensa i mobilitat. Godot headless arrenca sense errors; pendent comprovació visual d’amplades.


30/11 — Ajust HUD: Projector i Botes passen a Equip; Mineria i Escàner passen a Material de camp. Eliminat el grup Defensa i mobilitat.

30/11 — Motxilla amb integritat persistent de partida i reinici al 100% en nova expedició. Desgast caminant de 0,035 punts/s, augmentat per càrrega i reduït pel nivell. A 0% impedeix noves recollides sense destruir recursos existents. Fitxa HUD amb barra vertical d’integritat i horitzontal de càrrega; reparació per 2 ferro al taller des de Motxilla. Valors provisionals. Godot headless sense errors; pendent inspecció visual i prova de cicle de desgast/reparació.


30/11 — Investigació comparteix agrupació i ordre del HUD: Equip (Escut, Casc, Vestit, Motxilla, Oxigen, Polsos, Botes), Material de camp (Mineria, Escàner, Balisa, Escala, Caixa d’eines, Farmaciola) i Edificis (Refinadora, Magatzem). Vida no té investigació pròpia.

30/11 — Equip i millores segueix ordre HUD: Escut, Casc, Vestit, Motxilla, Oxigen, Polsos, Botes, Mineria, Escàner, Subministraments i Edificis. Índexs de pestanyes de modificadors recalculats. Motxilla usa estructura de quatre columnes de taller amb icona, contingut, reparació i millora; columna de modificadors buida perquè no hi ha modificadors definits. Godot headless sense errors; pendent revisió visual.


30/11 — Afegits dibuixos isomètrics de Refinadora i Magatzem a les seves fitxes de la pestanya Edificis d’Equip i millores.

30/11 — Botons Obre als panells de Refinadora, Magatzem i Motxilla d’Equip i millores. Refinadora requereix taller; Magatzem superfície; Motxilla sempre accessible.

30/11 — Aclariment: botons Obre traslladats d’Equip i millores a les targetes d’Investigació de Refinadora, Magatzem i Motxilla, respectant disponibilitat de taller/superfície.

30/11 — Botons Obre de les fitxes d’Investigació situats a la capçalera, a la dreta, al costat del títol.

30/11 — Retirades targetes duplicades de serveis al peu d’Investigació; accés des de botons Obre a les targetes principals. Finestra d’Investigació limitada a l’espai per sobre del HUD de gameplay.

30/11 — Alçada mínima de targetes d’Investigació reduïda de 240 a 172 per eliminar l’espai buit sota els botons. El contingut conserva el mínim natural si necessita més alçada.

30/11 — Eliminats botons de millora física de Refinadora i Magatzem de les targetes d’Investigació. Es conserven aportacions i Obre; la millora física es fa a Equip i millores.

30/11 — Fitxes d’Edificis mostren Nivell actual → Nivell següent i capacitat/operacions abans i després, amb cost al botó, seguint el patró de subministraments. Investigació i nivell construït continuen separats.

30/11 — Reconstruïda fitxa HUD de Motxilla amb la mateixa estructura que Oxigen: amplada 126, icona 48, nivell i integritat, càrrega horitzontal segmentada amb percentatge, integritat lateral segmentada i peu reservat. Clic obre contingut; ocupació absoluta en tooltip. Godot headless sense errors; pendent inspecció visual.


30/11 — Refinadora millorable també al taller del bioma, coherent amb el seu ús; Magatzem segueix només a superfície. Botons d’Edificis mostren motiu concret de bloqueig (ubicació, bioma, investigació o mineral). Actualitzats validació d’acció i botó del diàleg de refinat.

30/11 — Correcció d’Albert: Refinadora i Magatzem només existeixen a la base exterior; revertida l’autorització de millores de refinadora al bioma i restringits també ús/conversió. El bloqueig reportat a superfície continua sense causa reproduïda: els botons ara indiquen el requisit concret incomplert. No afirmar resolució del cas amb només arrencada headless (sense errors).\n

30/11 — Investigació del retorn de recursos del Magatzem a Motxilla: afegida verificació del fitxer principal després de cada desament (saldo magatzem, tres minerals portats i delta de recerca), recordatori del perfil actiu i invalidació de Desfer del taller després de transferir per evitar restaurar minerals previs al dipòsit. Confirmació explícita de moviment desat. Parseig Godot verificat; causa original encara no reproduïda amb sortida/reentrada real, no donar la incidència per resolta.


30/11 — Magatzem amb Diposita tot i Recupera tot. Mou ferro, quars, magnetita i recerca fins al límit disponible, en aquest ordre. Una sola transacció/desament verificat i restauració en memòria si falla; invalida Desfer del taller.

30/11 — Incidència de persistència: detectades i aturades dues instàncies headless antigues (PID 3112 i 23624, iniciades 29/11 22:29 amb --check-only sense --script), simultànies al joc interactiu. Podien executar la partida i sobreescriure el mateix perfil amb estat antic. Afegida protecció perquè _save_active_profile rebutgi --check-only. Joc interactiu i editor conservats. La interferència és una causa probable, pendent repetir dipòsit i recàrrega en una sola instància; no s’han alterat saldos manualment.


30/11 — Corregida regressió de superposició: UI principal a z=200, per davant de parets de sala z=1. Cartells i indicadors del món usen z absolut 100/25 perquè quedin davant la roca però darrere dels panells del HUD. Pendent comprovació visual del registre lateral.

30/11 — Casc automàtic considera galeries il·luminades: apaga la llum i atura consum en galeries completades o amb tots els fanals instal·lats, sense buits entre fanals; els trams parcialment equipats mantenen comprovació local.

30/11 — Clic a l’obertura pintada d’una boca d’una galeria ja recorreguda ordena arribar a la sala de l’altre extrem. Hit local lligat al transform del sprite, només a la sala actual, respectant bloqueigs i ruta existent.

30/11 — Etiqueta de la barra horitzontal de Motxilla al HUD canviada de Càrrega a Espai ocupat.

30/11 — Caixa d’eines només parpelleja amb alguna integritat d’equip estrictament inferior al 20%, tant al ressalt d’acció com a l’alerta de targeta; continua requerint usos disponibles.

30/11 — Rendiment moviment: prova tests/gameplay_render_performance.gd amb escena real i _isolated_campaign_preview (sense desament). Cache de consulta de galeria il·luminada per fotograma/posició i eliminació de consulta duplicada en casc; recompte de càrrega per desgast de Motxilla a 4 Hz en lloc de cada frame. Abans: galeria p95 36,1 ms màxim 159; després p95 34,2 ms màxim 170,7. Coberta en moviment: mitjana 17,6 → 16,9 ms. La millora és limitada i els pics persisteixen; pendent perfilar reconstrucció de cobertes/entrada a sala. Logs tmp/perf-current-review.log i tmp/perf-current-after.log. No considerar resolta la fluïdesa.


30/11 — Segona revisió de rendiment: shaders de profunditat/color de cobertes compartits entre galeries en lloc de crear un Shader nou per vista; detalls d’inventari i graella d’Investigació només es refresquen amb finestra visible (refresc explícit en obrir). Prova a tmp/perf-hidden-ui-repeat.log completa moviment real, instal·lació i arribada sense escriure perfils: procés mitjà reportat 12,2 ms davant 15,3 ms anterior, galeria p95 34,7 ms i pic 163,6 ms (anterior 34,2/170,7). Millora de CPU però pics encara pendents. Primer intent tmp/perf-hidden-ui.log va fallar arribada amb errors de mesh posteriors; procés de prova aturat i repetició correcta. No donar per resolts els cops.


30/11 — Tercera revisió rendiment: descoberta omet cel·les ja revelades i sales explorades retornen ratio 1 directament; progrés global visual a 4 Hz i de sala a 10 Hz durant moviment. Índex d’oclusió compartit al mesh de paret i eliminat dels sostres de galeria (mantenint màscares específiques de player/boques). Mesures separades de gallery-cover-build i room-wall-composite. Prova final tmp/perf-roof-repeat.log amb incidències aleatòries ajornades només al harness temporal, sense guardar: recorregut complet, p95 32,5 ms màxim 147,2 ms; respecte inici 36,1/159 i revisió anterior 34,7/163,6. Persisteix pic de construcció de coberta de 52,3 ms. Dos intents van fallar ordre o arribada; processos de prova aturats. Pendent comprovació visual d’oclusió i reducció del pic restant.


30/11 — Quarta revisió rendiment: cobertes deixen d’invalidar geometria per canvis de llum i sales veïnes de càmera; signatura lligada a geometria d’extrems. Reutilització de mesh de paret existent. Hull projectat de cada mesh de sala cachejat i amb punts duplicats eliminats; en canviar sala/zoom només es transformen els punts de la silueta, evitant projectar tots els triangles. Prova final tmp/perf-cached-hull.log (escena real aïllada, incidències ajornades al harness) completa: sala p95 29,4 ms; galeria 223 frames amb instal·lació i arribada, p95 31,8 ms, màxim 58,3 ms davant 150,3 ms a tmp/perf-stable-roofs.log. Primera preparació de render encara registra 652,5 ms de coberta i 185,4 ms de paret abans del tram mesurat: pendent precàrrega/mesura en fred i inspecció visual de siluetes. No afirmar eliminació de tots els cops.


30/11 — Cinquena revisió rendiment: profunditat de sales per retallar cobertes construïda amb proxy invisible de vores/alçades, sense instanciar una sala detallada addicional ni viewport temporal. Dibuix visible de roca conservat. Primera preparació de coberta mesurada baixa de 652,5 a 105,0 ms; paret encara ~200 ms en fred. Travessa real completa tmp/perf-depth-proxy.log: p95 30,8 ms màxim 43,2 ms. Repetició amb captura tmp/perf-depth-proxy-visual.log: p95 32,5 ms màxim 46,5 ms, instal·lació i arribada correctes. Captura inspeccionada tmp/perf-depth-proxy-visual.png: en aquest cas coberta darrere parets i UI davant roca. Resta optimitzar paret inicial i ampliar revisió visual a altres orientacions; no és garantia de 60 FPS a tota la campanya.


30/11 — Sisena revisió rendiment: mesures identifiquen create de paret com a cost principal (197,2 ms, no índex d’oclusió). Suavitzat de juntes conserva posicions/triangles/focus però reutilitza normal calculada per cada normal original del grup i omet vèrtexs sense duplicats. Prova tmp/perf-wall-weld-cache.log completa amb instal·lació i arribada: create màxim 158,8 ms, coberta 94,9 ms, sala 25,4 ms, galeria p95 26,8 ms i màxim 40,2 ms. Respecte prova de desglossament ~197 →159 ms en paret inicial. No s’ha fet nova captura d’aquesta optimització; pendent comparació visual de les juntes i altres llavors.


30/11 — Comparació anterior/optimitzat de juntes: prova sintètica va detectar diferència de normal als vèrtexs sense duplicats; eliminada aquesta drecera i conservada només reutilització de normals equivalents. Comparació de paret real de 85.572 vèrtexs: posicions, normals i UV exactament iguals. Renders abans/després a tmp/wall-before.png i tmp/wall-after.png comparats per tots quatre canals: diferència màxima RGBA 0/0/0/0. Imatge posterior inspeccionada. Proves aïllades sense desar perfil. Temps anteriors de 159 ms no revalidats després de retirar la drecera de vèrtex únic.

30/11 — Ampliat el cicle d'objectes de Coves oxidades: roques poden triar tant environment_hd com rocks/oxidized; barrancs alternen les variants de environment_final, environment_hd i ravines/oxidized. Assignació determinista en cicle per llavor/família, evita repetir imatge a la mateixa sala mentre hi ha alternatives i no recorre a sprites d'una altra categoria. Prova headless tests/room_prop_art_check.gd correcta en 50 llavors; verifica que amb prou instàncies totes les variants de roques, cristalls, esvorancs, espigues i singularitats són assignables, i que el pool de barrancs existeix. scripts/main.gd --check-only correcta. Limitació: no força que apareguin tots els tipus o variants en cada llavor; els barrancs són ocasionals per disseny, i calen prou instàncies d'una família per veure'n tot el lot en una llavor concreta. Validació visual interactiva pendent.


30/11 — Preparació anticipada de la paret de destí durant la parada d'instal·lació de fanals (després de 0,1 s). Reutilitza el viewport de paret de campanya, sense compositar ni modificar descoberta; només si move_target correspon a un extrem de la galeria actual. Comprovació de sintaxi headless correcta. Pendent mesura interactiva: el cost síncron es desplaça a la parada, no queda eliminat, i altres costos d'entrada poden persistir.

30/11 — Precàrrega de dades i viewports de parets de totes les sales durant baixada/canvi d'estrat amb progrés visible. Reutilitza memòria cau existent, no canvia descoberta; exclosa de previews aïllades. Sintaxi Godot correcta. Augmenta temps de càrrega i memòria; no prepara encara totes les cobertes de galeria ni acredita eliminació de totes les pauses. Pendent mesura interactiva.

30/11 — Pantalla de precàrrega amb títol PREPARANT ESTRAT N, barra real de 0 a 100% segons sales preparades i comptador sala X/Y. Amaga indicadors de generació de galeries durant aquesta fase. Sintaxi Godot correcta; sense nova prova visual.

30/11 — Correcció de precàrrega incompleta: es preparava només wall_pass 1, però el render demana 0 i 1. Ara es creen ambdues passades, índex d'oclusió i render de cada sala durant pantalla de preparació. Sintaxi correcta. Causa concreta de construcció residual corregida; pendent mesurar entrada interactiva i costos de cobertes.

30/11 — Barra de preparació: el procés síncron podia començar abans que els Controls disposessin el panell. Precàrrega ara espera un frame de layout/render abans de construir i cedeix un frame entre sales; ambdues baixades esperen la preparació. Sintaxi correcta, pendent prova interactiva.

30/11 — Regressió visual reportada després de precàrrega massiva: retirat manteniment de dos viewports 1536² per cada sala durant baixada. Es conserva preparació de geometria amb barra; viewports tornen al camí original sota demanda. Excés de render targets és hipòtesi, no diagnòstic verificat. Sintaxi correcta; pendent reproducció visual i estratègia limitada de precàrrega GPU. No considerar resolts els pics d'entrada.

30/11 — Retirada la creació anticipada de viewport durant instal·lació de fanals, a petició d'Albert. Geometria preparada en baixar; render sota demanda després de regressió de precàrrega massiva. Canvi limitat a eliminar aquest bloc, sense nova prova visual.

30/11 — Precàrrega seqüencial de les dues passades de paret: espera frame_post_draw per cada viewport i captura ImageTexture independent. Render 2D usa imatge congelada, amb càmera/mida originals; allibera nodes d'autoria excepte càmera. Sintaxi correcta. No complet: cobertes de galeria i comprovació visual encara pendents; consum GPU per estrat a mesurar.

30/11 — Cobertes de galeria preparades durant càrrega sense sotmetre-les a visibilitat/descoberta: generació completa per corredor i captura seqüencial després de frame_post_draw. Imatges només compositades pel camí normal de descoberta. Cobertes precalculades conservades a memòria. Sintaxi correcta abans d'ajust de percentatges; pendent validació visual i consum GPU, no afirmar fluïdesa resolta.

30/11 — Restaurada revelació visual progressiva de dos segons en completar descoberta de sala (80%): captura màscara anterior abans de revelar/escanejar i reutilitza expansió existent del shader. Dades/recompenses mantenen registre immediat. Sintaxi correcta; pendent validació visual i perf, transició no elimina treball CPU.

30/11 — Revelació progressiva traslladada a primera entrada física en sala subterrània en mode anàlisi, comprovant visited_caves i explored_caves abans de registrar visita. Ja no reinicia animació al 80% d'escaneig. Base/retorns coneguts exclosos. Sintaxi correcta, comprovació visual pendent.

30/11 — Correcció de revelació: restaurada animació de dos segons al 80%, que no s'havia de retirar. Primera visita ja no exigeix analysis_mode perquè el trànsit pot arribar encara en mode mapa abans del canvi de vista. Les dues activacions conviuen. Sintaxi correcta; pendent recorregut visual real, no afirmar verificació interactiva.

30/11 — A l'últim fanal en sentit de marxa cap a sala no visitada, comença expansió de boira de dos segons i revela només aproximació restant i boca amb mostreig de radi 3. Sala conserva escaneig i transició del 80%. Sintaxi correcta; pendent prova visual direccions A/B.

30/11 — Paret posterior ja no es dibuixa com una textura opaca sencera: reutilitza compositor i shader de boira amb revelació progressiva, a z=-1. La paret frontal conserva capa superior z=1 amb màscara. Sintaxi Godot correcta. Pendent revisió visual crítica d'ordre de parets i prova de stutter a arribada.

30/11 — Extensió de l’art d’objectes a tots els perfils: roques i barrancs fan servir sprites propis de cadascun dels vuit perfils; cristalls/esvorancs/espigues i jaciments seleccionen els seus conjunts ambientals, i les vetes no oxidades ara utilitzen `ground_veins/<bioma>` (abans aquests PNG només apareixien al catàleg). L’arc procedural de galeria adapta farciment, cantell i ombra a la paleta del bioma; el perfil oxidat conserva els colors aprovats. Auditoria: els set packs no oxidats tenen 80 PNG `environment_hd` per perfil; el pack oxidat en té 79 per les seves famílies comptades (la seva espiga té nou variants HD i es completa amb variants aprovades/finals). Cada perfil té deu sprites als packs de roques i barrancs; els minerals d’alta resolució tenen cinc variants per perfil. Godot `--check-only` correcte; revisió visual a joc pendent. Les boques pixel de galeria continuen tenint art dedicat només al bioma oxidat; els altres perfils conserven l’arc procedural amb paleta pròpia, no s’afirma que ja tinguin un set de boques il·lustrades.

30/11 — Refinadora i Magatzem obren com a finestres exclusives damunt del popup modal actiu, mitjançant `popup_exclusive_centered`; s’inscriuen també al gestor de pausa. Godot 4.7.2 `--check-only` sense errors. No s’ha fet comprovació visual interactiva de finestres superposades.

30/11 — Corregit l’error `Invalid access ... 'mesh' on Nil` de `_draw_scenery_image`: la precàrrega guardava l’índex d’oclusió només a la passada frontal i després alliberava les malles; la passada posterior intentava recuperar-les per índex. Ara les dues passades cachegen la geometria abans d’alliberar els fills i el render cerca una malla vàlida, amb fallback segur per a viewports antics/incomplets. Godot 4.7.2 `--check-only` sense errors; no s’ha reproduït visualment el cas amb la partida interactiva.

30/11 — Millorar el casc (`helmet_light`) ara el repara automàticament al 100%, elimina l’avaria `casc`, actualitza l’equip i desa l’estat del perfil. Missatge «CASC MILLORAT I REPARAT». Godot 4.7.2 `--check-only` correcte; pendent comprovar-ho en partida amb casc avariat.

30/11 — Reemplaçats els objectes comuns actius de Cristal·lines per versions pixel art creades a partir de referències d'Oxidades: roca, cristall, jaciment, esvoranc, barranc, espigues, vetes, esquerdes i boques de galeria (tres variants per família). Els recursos quars s'assignen a cristall i ferro/magnetita a jaciment; la resta de materials comparteixen el nou aspecte de geologia cristal·lina. Les set peces de `crystalline_new_v1` i `singularitats_biomes.png` continuen disponibles com a exclusives/fites. Catàleg filtrat per ometre els antics paquets comuns cristal·lins; selectors de joc, ambient, minerals, roques, barrancs, vetes i boques usen les noves variants. PNG antics preservats com a fonts, però ja no actius a catàleg/joc.

Verificat: importació Godot 4.7.2 correcta; `scripts/main.gd --check-only` sense errors; comprovació de dades headless `crystal_catalog_data_check.gd` correcta (37 entrades, 27 variants, nou famílies, peces exclusives i fites presents, paquets antics absents del catàleg). La prova gràfica completa del catàleg s'ha aturada perquè el mode `--headless` queda esperant `RenderingServer.frame_post_draw`; no acredita cap revisió visual a l'editor/joc. Limitació: tres variants generades per família, no totes les variants antigues individuals; pendent validar la mida/encaix de boques i objectes dins una sala real.

30/11 — Revisió arran de l'auditoria completa del catàleg: Oxidades ara té 250 entrades al selector (230 objectes/recursos més 20 peces de paret). Generades 236 adaptacions PNG individuals des de cada sprite corresponent; 235 s'exposen al catàleg cristal·lí (20 parets incloses) i una és el duplicat de referència R1. Les 13 fites d'Oxidades i els dos llums compartits no es recoloregen; es conserva la fita pròpia de Cristal·lines, els set objectes exclusius i els llums compartits. Les adaptacions individuals mantenen dimensions, alfa i silueta, canvien la paleta a indigo/lavanda/cian i incorporen facetes cristal·lines dins la silueta. El joc, les parets, minerals, galeries i catàleg carreguen aquests equivalents; el lot anterior de tres variants per família ja no és actiu. Generador repetible a `tools/generate_crystalline_mirror_art.gd`; sortida a `assets/sprites/crystalline_mirror_v2/`.

Verificat: Godot 4.7.2 `--headless --editor --import` correcte; `scripts/main.gd`, llibreria, helper de miralls i generador passen `--check-only`; comprovació `crystal_catalog_data_check.gd` confirma 250 entrades Oxidades, 235 equivalents, 245 entrades cristal·lines, set exclusives i fites diferents; `crystal_new_props_check.gd` valida les 243 imatges de col·locació (235 equivalents + 7 exclusives + 1 fita), el retall per alfa i les cantonades transparents. Inspecció visual puntual d'una roca adaptada; no s'ha fet una passada interactiva de totes les 250 imatges ni una expedició sencera.

30/11 — Revisió visual acordada amb Albert: els lots es generen i es presenten de deu en deu, i només s'integren després d'aprovació. Referència cristal·lina actualitzada a pedra blau grisenca estratificada i quars blanc/cian agrupat. Lots 01–08 (`rock_01–10`, `gem_01–10`, `ore_01–10`, `vein_01–10`, `crack_01–10`, `pit_01–10`, `ravine_01–10`, `spike_01–10`) aprovats i integrats a les mides natives amb canal alfa a `crystalline_mirror_v2`. Godot 4.7.2 ha reimportat els jaciments en les tandes prèvies, però l'entorn actual no té executable Godot al PATH per reimportar les darreres tandes. Resta continuar presentant cada lot abans d'integrar.

30/11 — Els saldos del Magatzem ara compten com a recursos disponibles per investigar tecnologies permanents i fabricar millores quan s'és a la base exterior; primer es gasten els recursos de la Motxilla. Els saldos guardats continuen intactes fora de la base, i l'equip físic de cada expedició nova es manté a nivell 1. La recerca tecnològica permanent es conserva; els punts/minerals no invertits ni dipositats es perden segons les regles vigents. Importació/parseig Godot 4.7.2 correcte; resta provar amb el perfil real i visualment en partida.

30/11 — Lot 05 d'esquerdes `crack_01–10` generat, revisat i aprovat; integrat al pack cristal·lí mantenint mides natives. Alfa inferior a 8 netejat; comprovació final: les quatre cantonades de cada PNG tenen alfa 0. Full comparatiu amb patró quadriculat (només previsualització) a `batch_05_cracks_review.png`.
30/11 — Lots 06 de fosses `pit_01–10`, 07 de barrancs `ravine_01–10`, 08 d'espigues `spike_01–10`, 09 d'entrades obertes `natural_open_01–10`, 10 de parets posteriors i boques (`natural_back_01–06`, entrades principals 01–04), 11 (sis entrades restants: `natural_open_11–12`, entrades principals 05–08) i 12 de vetes de terra (`ground_veins/oxidized/vein_01–05,07,08,10`) aprovats i integrats a les mides natives; alfa inferior a 8 netejat i cantonades transparents verificades. La `spike_01` usa la font de `environment_hires_v4/oxidized` perquè no existeix a la carpeta HD. Fites excloses de la conversió; variants de veta 06 i 09 eliminades i no restaurades. Lots 13 de gemmes d'ambient `ambient_variants/oxidized/gem_01–10` i 14 d'espigues ambientals `ambient_variants/oxidized/spike_01–10` aprovats i integrats a mides natives. Les fosses ambientals `ambient_variants/oxidized/pit_01–10` omeses per indicació d'Albert. Lot 15 de gemmes HD `environment_hires_v2/oxidized/gem_01–05` i `environment_hires_v3/oxidized/gem_06–10` i lot 16 d'ores HD `environment_hires_v2/oxidized/ore_01–05` aprovats i integrats a mides natives; aquesta família d'ores només conté cinc fonts. Lot 17 en preparació: minerals de ferro `mineral_rocks/ferro/ore_01–10`. L'executable de Godot no és accessible al PATH d'aquesta sessió; lots 05–16 no reimportats en aquesta sessió.

30/11 — Corregit l'accés a les cobertes de galeria en `_prepare_stratum_room_art`: després de cada espera es comprova que el `SubViewport` continuï viu i sigui el que encara figura a la memòria cau; les vistes mortes s'eliminen i es recrea/captura la coberta abans de cridar `get_texture()`. `main.gd` importa sense errors; passen `covered_gallery_check.gd`, `gallery_cover_visual_mask_check.gd` i arrencada headless de 240 fotogrames sense repetir l'error de `get_texture()` sobre una instància alliberada. Limitació: pendent confirmar una càrrega interactiva real de tots els corredors; l'arrencada encara registra un avís preexistent de relíquia de l'estrat 2 sense espai lliure.

30/11 — Lot 17 de minerals de ferro `mineral_rocks/ferro/ore_01–10` aprovat i integrat a `crystalline_mirror_v2/mineral_rocks/ferro` amb dimensions natives i alfa transparent. Afegides les fonts al catàleg d'objectes perquè Oxidades i Cristal·lines les mostrin. Cantonades alfa 0 comprovades; no hi ha executable Godot al PATH per reimportar-ho. Lot 18, minerals de quars `mineral_rocks/quars/ore_01–10`, en preparació.

30/11 — El primer portal comprat en un estrat visitat crea també l'extrem automàtic de superfície: des de la base es pot viatjar ràpid a aquell estrat i, des d'un estrat amb portal, tornar a la superfície. No es construeix ni es paga un portal superficial; el recompte i la quota només inclouen portals subterranis. Actualitzats els missatges i les ajudes del selector. git diff --check correcte; Godot no és disponible al PATH d'aquesta sessió, de manera que queda pendent la verificació interactiva del viatge i la persistència.

30/11 — Lot 19 de magnetita (`mineral_rocks/magnetita/ore_01–10`) aprovat per continuació i integrat a `crystalline_mirror_v2/mineral_rocks/magnetita` amb dimensions natives i alfa transparent. Cantonades alfa 0 comprovades; no hi ha executable Godot al PATH per reimportar-ho. Lot 18 de quars (`mineral_rocks/quars/ore_01–10`) aprovat per continuació i integrat a `crystalline_mirror_v2/mineral_rocks/quars` amb dimensions natives i alfa transparent; cantonades alfa 0 comprovades. Amb els lots 17 (ferro), 18 (quars) i 19 (magnetita), els trenta minerals de `mineral_rocks` tenen equivalents cristal·lins individuals i les fonts s'inclouen al catàleg d'Oxidades/Cristal·lines. Godot no és disponible al PATH per importar o provar-ho en execució.

30/11 — Corregit un defecte del teletransport des de la superfície: _change_underground_level ara activa explícitament el mode subterrani en arribar a la destinació. Abans es carregaven les dades de l'estrat però la vista continuava en mode superfície. git diff --check correcte; pendent prova dins Godot, que no és disponible al PATH d'aquesta sessió.

30/11 — Reparada la incoherència del portal a la profunditat: una instal·lació existent evita que el selector marqui l'estrat com a PENDENT. Si falta la còpia desada de l'estrat, l'entrada pel portal la reconstrueix amb la llavor determinista de la run i registra la sala d'arribada com a visitada. El canvi de nivell també força el mode subterrani en teletransportar-se des de superfície. git diff --check correcte; Godot no és disponible per validar el flux en aquesta sessió.

30/11 — Complets els lots de minerals: quars (18) i magnetita (19) integrats a mida nativa i amb alfa transparent; conjunt amb ferro, els 30 sprites de mineral_rocks tenen equivalents individuals. Els recomptes actuals del catàleg passen a 280 entrades Oxidades (260 objectes/recursos + 20 parets) i 275 cristal·lines (265 equivalents + 7 exclusives + 1 fita pròpia + 2 llums compartits). El generador de paleta automàtic omet mineral_rocks perquè no sobreescrigui les il·lustracions aprovades. He verificat les dimensions natives, canal alfa i cantonades transparents dels lots 18–19; auditoria local: 280 fonts de catàleg i cap equivalent cristal·lí absent entre les 265 fonts comunes adaptables. git diff --check correcte. No s'ha provat amb Godot, absent del PATH.
# 01/12/2026 — Ajust visual del bioma glacial

El terra escanejat de les sales glaciars ja no rep el contorn marró (`#432e2c`) de les coves oxidades; usa un blau pissarra fosc. El tint de la sala ocupada també s'ha refredat perquè l'astronauta no torni a introduir tons vermells. Les parets laterals de galeria tenen ara blaus més clars, propers a la pedra de les boques. La roca texturitzada de les parets glaciars conserva més saturació blava i llum.

Les galeries glacials ara fan servir la coberta rocosa de Coves Oxidades. La base és la geometria real del terra procedural: segueix la ruta, l'amplada i les unions de les boques; manté els forats dels extrems i la paleta blau-gris. No és una peça plana col·locada per damunt de la paret.

Verificació: `git diff --check` correcte. Godot no és accessible al PATH d'aquesta sessió; pendent comprovar l'aspecte final a la partida. No s'afirma verificació visual interactiva.

Revisió de la captura d'Albert: la coberta encara conservava el pigment vermell de la textura comuna perquè la seva roca no estava neutralitzada per al perfil Glacial. Ara la geometria i el relleu continuen venint de la base Oxidades, però la textura es neutralitza abans d'aplicar el blau glacial; també es tenyeixen de fred el revers, els cantells i la llum de rebot. El perfil del bioma s'envia a la coberta i a les parets de sala. `git diff --check` correcte; Godot no accessible, revisió visual pendent.

# 01/12/2026 — Límit d'equip i proves dels tres primers biomes

El límit d'investigació d'equip ara progressa per trams: màxims 3, 6 i 9 per als biomes 1, 2 i 3 (després 12, 15, 18, 19 i 20). Això permet arribar a nivell 9 al tercer bioma, tal com indica la campanya 1–3, 4–6 i 7–9. Afegides assertions als punts de tall principals a `campaign_rules_check.gd`.

Als visors de prova, canviar el selector de bioma actualitza també l'estrat intern i el catàleg obert. El render de sala, el terra de galeria, les parets/cobertes i els objectes consulten el mateix perfil; les adaptacions aprovades es carreguen des dels packs `crystalline_mirror_v2` i `glacial_mirror_v1`. La coberta procedural basada en el terra d'Oxidades també queda activa per Cristal·lines. Eliminat per perfils no oxidats el polit d'Oxidades que contaminava parets i cobertes, així com la taca taronja de rebot i el to vermell/marró de terra, contorn i ombres de contacte en Cristal·lines/Glacial.

Verificació: `git diff --check` correcte. Godot no és al PATH en aquesta sessió, de manera que les assertions i el canvi de paleta/catàleg no s'han executat en el motor; pendent obrir les proves de sala dels biomes 2 i 3 per revisar visualment les boques, cobertes i recursos aprovats.
