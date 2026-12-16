# Estat del projecte — Jardins

- Vista 3D: els dorsos il·lustrats de les boques cedeixen el pas al mur i a l’arc de la malla. Les boques obertes conserven la il·lustració amb el llindar ancorat al pla de sortida de la galeria. La cara inferior de l’arc comparteix el material del mur. Cau de malla `v115`.

## 12/12/2026 — OXIDAT_123: integració visual a la vista 3D
- Correccions aplicades a `campaign_3d_preview`: boca més estreta i baixa perquè domini la roca, petit bisell al peu de paret, i visera curta al darrere de la sala.
- En mode 3D, la textura de la paret s’esvaeix localment sota els objectes superposats per integrar-los amb la vora. Cau de geometria pujada a `v114`; les cau de la resta de modes no s’han modificat.
- Importació de l’editor i arrencada headless de l’escena de laboratori amb Godot 4.7.2, totes dues amb sortida 0 i sense errors. La comprovació visual de la partida real queda pendent.

## 12/12/2026 — OXIDAT_122: volta de pedra a les sales
- En vista casc, els sostres de les sales se subdivideixen i formen una volta poc profunda, amb variació rocosa determinista. El perímetre conserva l’alçada exacta de les parets perquè les juntes quedin tancades.
- Canvi només de geometria del sostre; cau pujada a `v113`. Importació de l’editor amb Godot 4.7.2 i `git diff --check` completats sense errors. La comprovació visual continua pendent.

## 12/12/2026 — OXIDAT_121: relleu de roca a les voltes
- Les galeries incorporen ondulacions suaus i deterministes a la part superior de la volta, combinant bandes llargues amb variació de roca. L’efecte es redueix a les boques perquè els encaixos amb les sales continuïn nets.
- Es manté la secció i l’amplada del passadís; només varia lleument l’alçada del sostre. Cau geomètrica pujada a `v112`; les versions anteriors es conserven.
- Importació de l’editor amb Godot 4.7.2 completada sense errors; `git diff --check` net. No s’ha obert la partida desada.

## 12/12/2026 — OXIDAT_120: superfícies diferenciades a sales i galeries
- Les malles 3D separen ara el terra, les parets interiors, la roca exterior i les cobertes. A les galeries, la volta i els laterals es reparteixen entre superfícies pròpies; sales i túnels reutilitzen les textures originals disponibles per bioma.
- La geometria ara té quatre superfícies per grup, així que la cau puja a `v111`; `v110` es conserva intacta. El canvi és de classificació de superfícies, sense canvis a la forma aprovada dels contorns.
- Importació de l’editor amb Godot 4.7.2 completada sense errors (headless). La inspecció visual dins la partida queda pendent per evitar alterar de nou el desament automàtic.

## 12/12/2026 — OXIDAT_119: materials 3D segons el món actiu
- La vista 3D tornava a assignar materials només quan canviaven els modes de casc o diagnòstic. En canviar de llavor, estrat o geometria procedural, la malla podia actualitzar-se conservant els materials i el mapa de pàtina de la sala anterior.
- La clau de materials ara inclou llavor, estrat i disposició de sales; un canvi de context força la selecció de textures i la reconstrucció del mapa de pàtina. El cau de malles continua separat i no s’invalida per canvis de material.
- Verificat amb Godot 4.7.2: importació de l’editor i arrencada headless de cinc fotogrames, sense errors. La comprovació visual F9 a la sala 15 ha mostrat `OXIDAT_119 · 3D GENERAL`, 20 sales i 25 galeries; compilació del material 3D amb cau freda en 3025 ms.
- La prova interactiva ha usat el desament automàtic existent: el rellotge i el desgast d’equip van avançar durant la generació. He tornat la partida a la base exterior i he tancat la finestra de joc. No s’ha modificat el codi per fer la validació visual.

## 12/12/2026 — Neteja en sortir de l’estrat
- El registre interactiu va mostrar que `_oxide57_release_stratum_art()` consultava `scenery_image` en nodes sense aquesta metadada en tornar a superfície. Ara només la llegeix si `has_meta()` ho confirma.
- Importació de l’editor i arrencada headless de cinc fotogrames repetides amb Godot 4.7.2 després de la correcció, sense errors ni sortides no zero. La seqüència interactiva de retorn no s’ha repetit per evitar avançar de nou el desament automàtic.

## Lot de roques HD — integració provisional
- 10 PNG separats de la làmina aprovada, amb alpha i dimensions originals; escalat proporcional i base alineada al rectangle visible original.
- `main.gd`: roques de Jardins i categoria HD rock redirigides als nous PNG.
- `biome_object_library.gd`: catàleg Jardins restringit a les deu peces noves i equip compartit; la fita pròpia continua al joc via atlas compartit, pendent d'exposar al catàleg.
- 20 PNG addicionals separats en `candidats_no_integrar/`: roques generals i cristalls. No s'han activat perquè no coincideixen prou amb les formes originals (arc absent, cristalls de forma diferent).
- Les siluetes HD són aproximades, no idèntiques; cal revisar col·lisions i escala visual.
- No s'han esborrat packs antics: altres categories encara els necessiten. No s'han modificat altres biomes ni la generació.
- Pendent: resta de recursos, catàleg de fita pròpia, eliminació segura de packs antics i validació visual amb Godot.
- Godot no executat; ZIP original sense .git.

## Lot 06A — boques obertes 01–10 (provisional)
- Deu PNG amb alpha, dimensions i rectangle visible dels originals.
- Activats per al bioma 10 en el renderitzador de boques naturals i al catàleg.
- Es mantenen els eixos, rotació, reflexió i ancoratges originals del codi; la coincidència artística dels punts de contacte encara no s'ha verificat.
- Separació per components alpha, no per cel·les fixes; possibles halos pendents de revisió. Escalat no uniforme per encaixar en el rectangle original: cal revisió visual.
- Pendents natural_open_11–12, natural_back_01–06 i altres entrades aprovades. La resta manté el comportament anterior provisionalment.
- Godot no executat; no s'han eliminat recursos antics.

## Lot 06B — boques 11–12, posteriors 01–06 i dues entrades especials
- 10 PNG nous, extrets per components alpha de la làmina de referència, amb dimensions originals i ajust al rectangle visible. Les sis peces posteriors són sòlides, sense forat.
- El renderitzador de boques naturals del bioma 10 carrega les 18 variants mirror; eixos, rotació, reflexió i ancoratges originals intactes. Les dues entrades especials s’han incorporat al catàleg, no s’ha alterat la funció exclusiva d’Oxidades.
- Comprovació estàtica: existència, dimensions, canal alpha dels 18 PNG naturals i 2 especials; comprovació del ZIP. Les formes i els punts pintats són aproximats; pendent revisar halos, escalat i encaix real amb Godot.
- Falta la tercera entrada especial aprovada, `06_galeria_mineral.png`. No s’han eliminat packs antics; Godot no executat; ZIP original sense .git.

## Lot 06C — última entrada mineral
- Preparat el PNG `06_galeria_mineral.png` a partir del dibuix generat de Jardins, amb canal alpha i dimensions originals; escalat al rectangle visible original.
- Afegit al catàleg Jardins. Les tres entrades especials són recursos de catàleg; no s'han canviat les funcions de renderitzat exclusives d'Oxidades ni els ancoratges originals.
- 21 peces de boques preparades provisionalment. Pendent validar silueta, encaix i orientació visual amb Godot.
- Lot 08: identificades les 10 fonts d'esvorancs actives/aprovades (environment_final pit_01 i environment_hd pit_02–10). Generacions descartades per no respectar la geometria de pou.
- Sense eliminació de packs antics ni execució de Godot.


## Lot 08 — esvorancs / pous
- Separats 10 PNG a partir de la làmina aprovada de Jardins, amb canal alpha, retall per component i eliminació dels halos més febles.
- Preparades dues sèries: `ambient_variants/oxidized/pit_01..10.png` i `environment_hd/oxidized/pit_01..10.png` dins de `assets/sprites/gardens_mirror_v1/`.
- `main.gd`: el bioma 10 ja redirigeix la categoria `pit` al nou lot mirror de Jardins.
- `biome_object_library.gd`: el catàleg Jardins mostra també els 10 esvorancs adaptats.
- Comprovació estàtica feta: existència dels 20 PNG, dimensions del canvas i canal alpha.
- Pendent validar dins de Godot l'escala visual, la base i la correspondència exacta de les siluetes amb els originals d'Oxidades. No s'han eliminat packs antics; Godot no executat.


## Lot 08 — correcció de transparència
- Eliminats fons i halos clars de les deu peces; alfa exterior zero.
- Sèrie activa: environment_final pit_01 i environment_hd pit_02–10; eliminades duplicacions de l’overlay, no del projecte original. Catàleg i cave_ambience.gd redirigits a la mateixa sèrie.
- Dimensions originals conservades, ajust proporcional i alineació inferior. Siluetes aproximades. Godot no executat; pendent revisió visual interactiva.


## Lot 09 — esquerdes del terra HD (provisional)
- Deu adaptacions de `environment_hd/oxidized/crack_01..10.png`, comprovades contra la llista aprovada d'Oxidades. Làmina de 5 × 2, retall individual, alpha netejat i canvas original.
- Escalat proporcional i centrat sobre el rectangle visible original; les branques i siluetes del dibuix generat són aproximades, no una còpia geomètrica exacta.
- `main.gd`: només Jardins i categoria crack carreguen les deu textures noves; no s'han canviat posicions, col·lisions, mida de dibuix ni altres biomes. El catàleg de Jardins mostra les mateixes deu peces.
- Comprovació estàtica: existència, dimensions, alpha transparent i preloads resolts contra ZIP original + paquet acumulatiu. Previsualització sobre fons fosc i clar.
- No s'han adaptat les tres variants `environment_final/oxidized/crack_01..03.png` (família addicional). No s'han eliminat fitxers antics del projecte base.
- Godot no executat; falta validar l'encaix visual i la selecció de variants al joc.


## Lot 10 — barrancs (provisional)
- 10 PNG: environment_final ravine_01 i environment_hd ravine_02–10, fonts aprovades. Retall, neteja alpha, dimensions originals, escalat proporcional.
- RAVINE_BIOME_TEXTURES de Jardins i catàleg redirigits a les mateixes 10 peces. Geometria, col·lisions i selecció procedural intactes.
- Siluetes aproximades; Godot no executat. Packs antics conservats físicament; no s’utilitzen en aquest selector. Altres variants pendents.


## Lot 11 — vetes minerals (provisional)
- 10 PNG: environment_final vein_01 i environment_hd vein_02–10, fonts aprovades. Retall, neteja alpha, dimensions originals, escalat proporcional.
- BIOME_GROUND_VEIN_TEXTURES de Jardins i catàleg redirigits a les mateixes 10 peces. Geometria, col·lisions i selecció procedural intactes.
- Siluetes aproximades; Godot no executat. Packs antics conservats físicament; no s’utilitzen en aquest selector. Altres variants pendents.


## Lot 12A — parets (provisional)
- 10 PNG R2–R5 i A01–A06, fonts de wall_sources; R1 duplicada exclosa. Retall alpha, dimensions originals, escalat proporcional.
- Selector _biome_cave_wall_texture de Jardins i catàleg actualitzats. No es canvien malles, col·lisions ni ancoratges.
- Siluetes aproximades; pendent comprovar continuïtat, juntes i renderitzat de sales i galeries, i adaptar A07–A09 i B01–B07. Godot no executat; packs antics conservats.


## Lot 12B — parets (provisional)
- 10 PNG A07–A09 i B01–B07, fonts originals; 20 variants acumulades. Retall alpha, dimensions originals, escalat proporcional.
- Selector _biome_cave_wall_texture de Jardins i catàleg actualitzats. No es canvien malles, col·lisions ni ancoratges.
- Siluetes aproximades; pendent comprovar continuïtat, juntes i renderitzat de sales i galeries, amb les 20 variants. Godot no executat; packs antics conservats.


## Lot 13 — cristalls ambientals (provisional)
- 10 PNG ambient_variants/oxidized/gem_01–10, fonts aprovades; retall, alpha netejat i dimensions originals.
- Selector de cristalls ambientals de Jardins i catàleg redirigits a les mateixes 10 peces; sense canvis de col·lisions ni generació.
- Siluetes i nombre de cristalls aproximats, escala proporcional; validació visual i execució Godot pendents. Packs antics conservats físicament; altres famílies de cristalls pendents.


## Lot 14 - espigues ambientals (provisional)
- 10 PNG ambient_variants/oxidized/spike_01..10, retallats i ajustats proporcionalment al rectangle original, amb alpha netejat.
- Carrega de Jardins al joc i al cataleg redirigida als sprites nous. Geometria i col.lisions intactes.
- Comprovacio estatica de dimensions, alpha, rutes i integritat ZIP. Siluetes aproximades; Godot no executat.


## Lot 15A — ferro (provisional)
- 10 PNG mineral_rocks/ferro/ore_01–10, fonts aprovades; retall, alpha netejat i dimensions originals.
- Selector de jaciments de ferro de Jardins i catàleg redirigits a les mateixes 10 peces; es conserva el tint existent del jaciment esgotat.
- Siluetes i nombre de cristalls aproximats; validació visual i execució Godot pendents. Les variants final intacte/esgotat encara s’han d’adaptar; packs antics no eliminats.


## Lot 15B — Magnetita
- 10 PNG individuals amb alpha, dimensions originals i alineació inferior. Adaptacions aproximades, pendents de verificació de silueta.
- Selector de jaciments intactes de Jardins i catàleg actualitzats. Jaciments esgotats mantenen el comportament anterior, pendent adaptar art específic.
- Comprovació estàtica de PNG i referències; Godot no executat.


## Lot 15C — jaciments de quars
- Integrats 10 PNG a `assets/sprites/gardens_mirror_v1/mineral_rocks/quars/ore_01..10.png`.
- `main.gd` ara carrega textures pròpies de Jardins també per al mineral `quars` al bioma 10.
- S'ha ampliat el catàleg estàtic de `biome_object_library.gd` amb els 10 jaciments de quars.
- Comprovació estàtica feta: existència dels 10 PNG, canal alpha i referències `preload()` al codi.
- Pendent: textures esgotades específiques de Jardins i validació visual dins de Godot.


## Lot 15D — jaciments esgotats / estat mineral
- Integrades 6 textures d'estat mineral de Jardins a `assets/sprites/gardens_mirror_v1/environment_final/oxidized/ore_{ferro,quars,magnetita}_{intacte,esgotat}.png`.
- `main.gd`: el bioma 10 ja resol l'estat `intacte/esgotat` per ferro, quars i magnetita amb recursos propis de Jardins.
- S'ha mantingut una ruta de reserva amb els conjunts `GARDENS_*_TEXTURES` per si calgués degradar amb gràcia.
- Comprovació estàtica feta: existència de les 6 textures, canals alpha i referències `preload()` vàlides.
- Pendent: validació visual dins de Godot i revisar si calen variants addicionals per a altres famílies no integrades.


## Textura de terra de Jardins
- Afegida `assets/textures/terra_jardins_atlas.png` com a textura pròpia del terra del bioma 10.
- `main.gd`: `_get_cave_room_floor_texture()` retorna ara la textura específica de Jardins per al bioma 10.
- `_floor_material_uv()` tracta també aquesta textura com a material de període curt, igual que Oxidades, Cristal·lines i Glacial, per mantenir l'escala correcta del patró.
- Comprovació estàtica feta: el fitxer existeix, és un PNG vàlid i la referència `preload()` s'ha afegit al codi.
- Pendent: validació visual dins de Godot de la repetició, color i encaix amb galeries i boques.


## Lot 15F — terres de Jardins
Tres textures originals generades, 512×512, vores suavitzades per repetició. Selecció determinista per llavor, nivell i sala; galeries hereten la textura de la sala d’origen. Càrrega diferida amb reserva si falta importació. Per a cada bioma: tres variants coherents, mateixa escala i lectura dels objectes; no canviar geometria ni col·lisions. Pendent validar en Godot les unions i escala.


## Oxidades — paquet de prova de biblioteca mestra
- 165 PNG descartats, llista exacta a OXIDADES_ELIMINAR.txt.
- 10 roques, 10 esquerdes, 12 formacions i base inicial actualitzades.
- 3 terres, 3 parets, 3 cobertes; les galeries fan servir el terra de la sala.
- F2 obre la prova procedural compartida, no la prova antiga de dues sales.
- Geometria i col·lisions no modificades.
- Pendent execució real amb Godot i verificació visual de tots els biomes.
- Les bases construïbles són una proposta futura, no implementada.


## Perfils de sala condicionats per mida — 2026-12-01
- Selecció determinista per llavor i mida, amb la taula aprovada: petita 30/15/10/10/10/25, mitjana 40/15/15/10/10/10, gran 50/15/15/10/8/2 (mixta/rocosa/cristal·lina/erosionada/mineralitzada/poc poblada).
- Els perfils canvien la composició ambiental; el perfil poc poblat redueix els objectes ambientals i les roques. Es conserva l’escala de densitat 2/4/6 per mida, amb preferència rocosa de +1 roca abans de la reducció de perfil.
- Formacions singulars prioritzen sales grans. Barrancs afavoreixen sales grans, comproven la petjada real amb mostres de vora cada 5 unitats i revaliden connectivitat abans d’acceptar-la. Sales grans admeten fins a tres agrupacions ambientals; totes passen pels controls de separació, obstacles, accessos i cel·les transitables existents.
- Les partides desades conserven les seves formacions ambientals existents. Cal generar un món nou per veure la composició completa dels perfils.
- Verificat: proporcions en 10.000 sales sintètiques per mida (tolerància ±2 punts percentuals), determinisme, sala còncava de prova, connectivitat i petjades de barranc en 20 llavors; l’editor headless carrega el projecte i el joc arrenca headless.
- Pendent: inspecció visual/interactiva dins de Godot. L’arrencada headless no valida l’aspecte ni la navegació en pantalla.

## Cadàvers recuperables per bioma — 2026-12-04
- En morir, es desa una motxilla amb ferro, quars, magnetita, punts de recerca sense gastar i els nivells, l’estat i els modificadors de l’equip.
- Hi ha un únic cadàver pendent per bioma. Cada mort en tria aleatòriament un dels estrats del bioma i el cadàver apareix en una sala aleatòria quan aquell bioma es generi en una expedició posterior. Una mort nova substitueix el cadàver del mateix bioma; els altres es conserven.
- Un avís persistent apareix a tots els estrats del bioma amb un cadàver pendent, sense revelar-ne la sala ni l’estrat. Només es dibuixa quan la sala i la posició s’han descobert. Cal acostar-se i clicar el cos per recuperar-lo.
- Es recuperen tots els minerals i la recerca. Cada peça d’equip només substitueix la que portes si té un nivell superior; a igual nivell només s’aplica si està en millor estat. Les millores de nivell que normalment reparen l’equip també ho fan en recuperar-lo (inclòs el dipòsit d’oxigen, reparat completament). Es conserven modificadors i nivells de defensa millors.
- L’astronauta estirat amb motxilla i eines usa una textura comuna, tenyida i embrutada segons el bioma: òxid, gel, cristalls, molsa, sutge, biofilm o residu mineral.
- Importació del nou PNG i càrrega del projecte amb Godot 4.7.2 en mode editor/headless sense errors reportats. No s’ha fet una revisió visual interactiva dins del joc.

## Arribada gradual a sales noves — 2026-12-04
- En entrar físicament a una sala encara no descoberta, la boira s’obre de manera radial amb un progrés suavitzat durant dos segons.
- L’explorador redueix la velocitat en els últims 96 punts abans de l’entrada fins al 42% i recupera el ritme durant la revelació. El cicle de caminar acompanya la mateixa desacceleració.
- Completar l’escaneig conserva la revelació visual progressiva, però no frena l’explorador.
- Verificació: no s’han executat proves ni revisió visual. Godot no està disponible com a ordre a la sessió actual; pendent comprovar el ritme i la transició dins del joc.

## Error de tipus a GDScript — 2026-12-04
- `condition_field` del sistema de recuperació de l’equip declara i converteix explícitament el valor a `String`, eliminant l’error d’inferència de tipus de la línia 19479.
- Verificat: Godot 4.7.2 carrega el projecte en mode editor/headless i acaba amb codi 0 sense errors reportats.

## Error d’indentació a GDScript — 2026-12-04
- S’ha tornat a indentar la màscara local de `_ensure_solid_room_rocks()` perquè el bloc continuï dins la funció després del retorn anticipat.
- Verificat: el parser de Godot 4.7.2 ha comprovat `scripts/main.gd` amb `--check-only` i ha acabat amb codi 0.

## Pic davant del jaciment durant la mineria — 2026-12-04
- Mentre es mina, l’ordre de profunditat situa el sprite de l’explorador davant del jaciment objectiu perquè el pic no quedi tapat per la roca. En acabar, torna l’ordre de profunditat normal.
- Verificat: `scripts/main.gd` passa `--check-only` amb Godot 4.7.2. Pendent validar l’aspecte en pantalla.

## Entrada més fluida i llums de galeria activades — 2026-12-04
- En entrar a una sala des del mapa, el focus i el zoom passen gradualment a la vista isomètrica durant 0,62 segons, mantenint l’explorador al mateix punt de pantalla al començar la transició.
- En una sala encara no explorada, la velocitat també es frena gradualment cap al punt final del recorregut per evitar l’aturada seca.
- Les llums de galeria no apareixen al terra mentre estan apagades; en acabar la instal·lació es dibuixen directament enceses amb resplendor.
- Verificat: `scripts/main.gd` passa `--check-only` amb Godot 4.7.2. Pendent validar visualment la transició i la instal·lació dins del joc.

## Aproximació automàtica per analitzar i minar — 2026-12-04
- En clicar una veta o iniciar l’anàlisi d’un organisme, l’explorador busca una posició caminable propera dins la mateixa sala i s’hi acosta abans de començar l’animació.
- En arribar, s’orienta cap a l’objectiu. Si una ordre de moviment nova, la sortida de la sala o un canvi d’estrat interromp l’aproximació, l’acció pendent es descarta.
- La mineria i l’escaneig també es cancel·len si l’objectiu s’allunya fora del radi d’interacció durant l’acció.
- S’ha corregit el bloc `else` sense cos a `_update_current_cave()`, que impedia carregar `main.gd`.
- Verificat: `scripts/main.gd` passa `--check-only` amb Godot 4.7.2. Pendent comprovar el moviment i l’orientació visualment dins del joc.

## Indicador del cadàver a la capçalera i la llegenda — 2026-12-04
- L’avís gran s’ha convertit en una etiqueta compacta «EL TEU CADÀVER DEL PASSAT», al costat del nom del bioma i l’estrat a la capçalera.
- S’ha afegit a la llegenda del mapa la icona de l’astronauta estirat, reutilitzant l’sprite del cadàver.
- La llegenda s’ha allargat una fila per incloure l’explicació de la icona; l’avís continua sense revelar l’estrat ni la sala on és el cos.
- Verificació visual pendent. No s’han creat ni modificat imatges.

## Ajust de la revelació de paret i acabat del cadàver — 2026-12-04
- La transició de sala dura tres segons i avança a ritme lineal amb la vora suavitzada pel shader; això evita la doble acceleració que concentrava l’aparició de la paret al final.
- En detectar que l’explorador ja és dins la sala de destí, el factor d’arribada torna a velocitat normal immediatament, encara que la revelació visual continuï.
- L’acabat del cadàver prioritza el bioma del registre persistent pel seu ID i reforça les crostes d’òxid i les plaques/puntes de gel perquè es distingeixin a l’escala del sprite.
- Verificat: Godot 4.7.2 ha comprovat `scripts/main.gd` amb `--check-only` i ha sortit amb codi 0. La revisió visual interactiva continua pendent; cap imatge s’ha modificat.

## Animació en disparar al depredador — 2026-12-04
- En encertar un tret, l’astronauta mira l’amenaça i reprodueix una seqüència breu amb les dues poses de braç del sprite d’escàner: aixeca el projector, l’estén mentre surt el pols i el recull. El raig queda sincronitzat amb l’extensió.
- La seqüència dura 0,42 segons; el dibuix del jugador es refresca mentre és activa. No s’han creat ni modificat imatges ni s’ha alterat el càlcul del combat.
- Verificat: Godot 4.7.2 ha comprovat `scripts/main.gd` amb `--check-only` i ha sortit amb codi 0. Cal revisar visualment la postura, l’orientació i el ritme del braç dins del joc.

## Error d’inferència a la revelació de sala — 2026-12-04
- `player_inside` declara ara explícitament `bool`, perquè Godot no podia inferir el tipus retornat pel mètode dinàmic `_cave_at_position()`.
- Verificat: Godot 4.7.2 ha comprovat `scripts/cave_lighting.gd` i `scripts/main.gd` amb `--check-only`; tots dos han sortit amb codi 0.

## Continuïtat a l’entrada de la sala
- La revelació d’entrada comença al llindar físic. Mentre s’obre la boira, l’astronauta es dibuixa per sobre i la seva silueta no destapa la roca del voltant.
- La comprovació de sintaxi de main.gd amb Godot ha retornat codi 0. Pendent de revisió visual en partida.

## Música de descobertes i retorn a estrats visitats
- El reproductor de música continua actiu mentre el diàleg de la foto pausa el joc.
- Els retorns recuperen les dades de l’estrat desat i salten la preparació completa anticipada. Si falten les dades d’un estrat anterior, el trajecte es bloqueja.
- Godot ha retornat codi 0 a la comprovació de sintaxi de main.gd.

## Animació de canvi d’estrat pel pou
- En pujar o baixar a un estrat conegut es veu l’astronauta sobre la plataforma de l’ascensor. Per baixar per primer cop a un estrat es mostra l’escala amb una alternança de postura.
- El pou reutilitza la textura de roca i la paleta del bioma de sortida. Godot ha retornat codi 0 a la comprovació de sintaxi de main.gd. Pendent de revisió visual en partida.

## Subministraments, avisos de bioma i patrulles
- Es pot sol·licitar oxigen o bateria amb el dron des de les fitxes d’equip. El lliurament tarda vuit segons de joc i cobra ferro del magatzem quan arriba.
- Els estrats de sortida mostren els requisits de bioma i el recompte de relíquies. Avisos en ampliar el límit d’investigació i en obtenir la tercera relíquia.
- Es prepara la posició d’arribada abans d’assignar la fauna. Es procura que hi hagi almenys dos depredadors per estrat amb sales aptes, amb patrulles dins de les seves sales.
- Els descensos per portal tenen un efecte de transició. Casc, vestit i botes tenen proteccions per bioma. El Tèrmic requereix la sola i l’aïllament actius.
- Godot ha retornat codi 0 a la comprovació de sintaxi de main.gd. Pendent de revisió en partida.

## Drons durant la revelació de la sala
- Els drons surten mentre s'obre la boira i encenen els fanals en arribar. El sprite transparent nou és assets/sprites/dron_installador_fanals.png, generat amb ImageGen integrat.
- La mineria ordena l'astronauta segons els peus, igual que la resta d'objectes de la sala.
- Prompt del sprite: Game sprite, one compact flying lamp installation drone for Subterra Mars. Match the user's astronaut in prior screenshots: chunky isometric 2D pixel art, graphite outlines, warm off-white ceramic metal armor, burnt orange utility brackets, small cyan sensor, gold amber lamp cargo underneath. Three-quarter overhead view, two clearly readable ducted rotors, strong pixel clusters at 32 to 48 pixel display size, no trails, no ground, no shadow outside silhouette, true transparent background, centered and tightly framed, no text.

## Dron de subministraments com a material de camp
- Targeta amb capacitat, nivell i integritat. Pot transportar d’un a cinc recanvis i amplia l’abast de 1.100 unitats en 250 per millora. El trajecte es calcula a partir de la ruta coneguda fins a l’entrada del primer estrat.
- El desgast es desa, el dron es pot reparar al taller o amb la caixa d’eines i la tecnologia apareix a Investigació. Un lliurament pendent es cancel·la en carregar la partida o canviar d’estrat. Els recanvis es cobren en arribar.
- Sprite assets/sprites/dron_subministraments.png generat amb ImageGen integrat a partir del dron dels fanals. Prompt: Edit the reference sprite into the matching supply variant for the same isometric Mars pixel-art game. Keep the two ducted rotors, three-quarter angle, chunky pixels, off-white graphite and orange machine casing and cyan status light. Replace the amber lantern underneath with a compact gray-orange rectangular cargo pod with a small teal latch, readable at 36 pixels. One centered sprite only, genuine transparent background, no letters, no ground or external shadow.
- Godot ha retornat codi 0 a la comprovació de sintaxi de main.gd. Pendent validar l’enviament i la targeta en partida.

## Escala desplegada al primer descens
- L’animació del pou combina el sprite de l’escala telescòpica desplegada amb dues poses de l’astronauta agafat als graons. Els dos recursos tenen fons transparent i són a assets/sprites.
- ImageGen integrat, prompt de l'escala: Using the folding ladder in the third row third column of the reference atlas, create its deployed form as one standalone transparent game sprite for a vertical mine shaft. Straight vertical parallel telescoping aluminum rails, nine evenly spaced horizontal steel rungs, graphite cuffs, burnt orange catches and small cyan accents matching the folded item. Viewed almost front-on with subtle pixel-art bevels, tall and narrow, perfectly centered and upright edge-to-edge vertically, all other equipment omitted. No astronaut, no shadow background, no text, true alpha.
- ImageGen integrat, prompt de les poses: Make a transparent game animation sprite sheet from the reference astronaut for SUBTERRA: MARS. Exactly two equally sized square cells in one horizontal row, same astronaut, same scale, separated by transparent gutters. Both are rear view, facing AWAY from the camera, helmet and life-support backpack visibly matching the source. Pose A climbing down an unseen vertical ladder: left hand raised gripping unseen rung, right hand lower, right boot on higher rung. Pose B swaps limb heights (right hand up, left lower, left boot higher). Show both arms reaching up/out clearly, no tools in hands, no ladder no backdrop. Chunky high fidelity outlined pixel art same as source. Full boots and gloves inside each cell, centered at identical torso position.

## Vint relíquies en perspectiva isomètrica
- Les vint peces mantenen l’ordre i el disseny originals. L’atles nou té alfa i un marge entre les cel·les. Les peces es dibuixen amb la proporció original de cada retall i el pedestal a l’ancoratge de terra.
- Atles: assets/sprites/reliquies_marcianes_isometric.png. Fet amb ImageGen integrat a partir de l’atles original.
- Prompt: Edit this exact Subterra Mars 2D pixel-art relic atlas into a consistent isometric world-sprite atlas. Exactly 20 isolated objects in the same fixed 5 columns by 4 rows, each entirely centered within its own equally sized cell with ample transparent padding, no overlap, no numbers/text, true transparent alpha. Preserve the distinct design, brown stone/bronze material, orange details and bright cyan motifs of each object. Change the viewing angle: rotate every object away from frontal into the same three-quarter isometric pose, about 30 degrees yaw toward lower right and about 30 degrees view down, so tops and asymmetric side faces are plainly visible. Stelae and disks should read as angled in the room, not as frontal icons, and pedestals sit on the isometric ground plane. Maintain pixel-art cluster shading, dark crisp outlines, no floor or drop shadow. In order: row 1 spiral disc, broken ring with orb, vertical crystal, ringed atom, pyramid; row 2 twin claws with floating stone, hourglass, helmet bust, orbital rock, arch portal; row 3 rune obelisk, lotus orb, DNA cylinder, gyroscope with diamond, constellation disc; row 4 triple disks, monolith shrine, orbiting cube, faceted sphere, tilted antenna dish. Keep each in its original slot.

## Primera prova de flora i fauna de Coves Oxidades
- Dues plantes i dos animals pacífics es trien per llavor quan es genera l’estrat. Les variants canvien de mida i to sense perdre la silueta. Les partides desades conserven les espècies ja assignades.
- Ventall de coure sensible al feix del casc i bulbs amb pulsacions de llum. L’escarabat bola s’enrotlla a prop de l’explorador i el llangardaix de fissura accelera dins de la ruta transitable. La mantis cuirassada mostra la segona postura quan prepara un atac.
- Atles amb deu cel·les transparents: assets/sprites/organismes_oxidades_v1.png. Prompt d’ImageGen integrat: Subterra Mars game sprite atlas, one exactly aligned five-column by two-row sheet of ten isolated transparent pixel-art sprites. Gray brown oxidized Martian rocks, burnt orange strata, cyan hints, shadowy isometric 3/4 overhead perspective matching a detailed 2D pixel-art cave game. Each object stays fully inside its own equal cell, centered with generous alpha gutters on all sides. Columns have same distinct subjects, row 1 resting, row 2 active. Col 1 copper fern fan opening in row 1, same fern folds inward in row 2. Col 2 clustered five ribbed amber inflated hollow plant bulbs, resting then pulsing luminous cyan through narrow cracks. Col 3 small rounded six legged bronze pill beetle, walking then curled in a compact ball. Col 4 a low rust-gray six legged skink, long tail, walking then low sprint stretched forward. Col 5 heavy aggressive stone-armored cave ambusher with broad claws, crouched then claws raised and orange warning seams exposed. Same game zoom and silhouette alignment between each paired cell. No words, separators, ground, shadows cast outside silhouettes, or humans, real transparency. Pixel clusters, crisp charcoal outlines, textured detailed plates.

## 04/12/2026 — Flora i fauna de Coves Oxidades

- 20 espècies de flora, 20 animals pacífics i 10 depredadors disponibles en la generació per llavor. Els cinc organismes del pilot conserven les seves dues poses. Els cinc atles nous completen el repertori.
- La flora oscil·la i canvia lleument de color. La fauna recorre rutes transitables amb velocitat variable i animació de marxa. Cada depredador patrulla i persegueix l’explorador dins la seva sala, amb una animació d’atac.
- Les expedicions desades conserven les espècies que ja tenien assignades. Un món nou fa servir tot el repertori disponible.
- Verificació amb Godot 4.7.2 en mode headless: validació de 50 identificadors únics amb sprites carregables. Pendent la revisió visual interactiva de la marxa i dels límits de persecució dins del joc.

### Prompts dels atles

- `flora_a` — Game sprite atlas for Subterra Mars. Exactly 5 columns and 2 rows, ten distinct isolated subjects, one per equal-size cell, each centered with at least 8% completely transparent padding in all four directions inside its cell. True transparent background. No floor shadows, labels, outlines around cells or terrain chunks separate from the creature. Rich chunky pixel art with graphite outlines, three-quarter isometric view matching the supplied Oxidized Caves ecology atlas. Brown, gray, rust and copper dominate, with varied muted cyan and purple details. All sprites should be clearly distinct even at 45 px. Exact order: Row 1: copper fan fern, five ribbed amber bulbs, hanging rust tendrils, succulent violet rock rosette, cyan-spotted split pitcher. Row 2: flat lichen fractal, tall copper ribbon grass, red layered bracket fungi, pale spiral fern, obsidian thorn bush.
- `flora_b` — Game sprite atlas for Subterra Mars. Exactly 5 columns and 2 rows, ten distinct isolated subjects, one per equal-size cell, each centered with at least 8% completely transparent padding in all four directions inside its cell. True transparent background. No floor shadows, labels, outlines around cells or terrain chunks separate from the creature. Rich chunky pixel art with graphite outlines, three-quarter isometric view matching the supplied Oxidized Caves ecology atlas. Brown, gray, rust and copper dominate, with varied muted cyan and purple details. All sprites should be clearly distinct even at 45 px. Exact order: Row 1: orange lantern blossoms, lacy crimson cave moss, striped tubular coral, blue reed tuft, silver fan leaves with copper stems. Row 2: webbed round-leaf creeper, amber seed cluster, glowing teal nodules on black branches, rust cactus with lavender flowers, star-shaped ground fern.
- `fauna_a` — Game sprite atlas for Subterra Mars. Exactly 5 columns and 2 rows, ten distinct isolated subjects, one per equal-size cell, each centered with at least 8% completely transparent padding in all four directions inside its cell. True transparent background. No floor shadows, labels, outlines around cells or terrain chunks separate from the creature. Rich chunky pixel art with graphite outlines, three-quarter isometric view matching the supplied Oxidized Caves ecology atlas. Brown, gray, rust and copper dominate, with varied muted cyan and purple details. All sprites should be clearly distinct even at 45 px. Exact order: Row 1: bronze pill beetle, six-legged rust-gray skink, spiky sand hedgehog alien, plated eyeless lizard, cyan-backed cave crab. Row 2: striped copper millipede, long-legged orange sand hopper, round velvet moth with folded wings, knobby fossil snail, triangular horned beetle.
- `fauna_b` — Game sprite atlas for Subterra Mars. Exactly 5 columns and 2 rows, ten distinct isolated subjects, one per equal-size cell, each centered with at least 8% completely transparent padding in all four directions inside its cell. True transparent background. No floor shadows, labels, outlines around cells or terrain chunks separate from the creature. Rich chunky pixel art with graphite outlines, three-quarter isometric view matching the supplied Oxidized Caves ecology atlas. Brown, gray, rust and copper dominate, with varied muted cyan and purple details. All sprites should be clearly distinct even at 45 px. Exact order: Row 1: pale web-foot amphibian, little shield-headed burrower, orange speckled gecko, turquoise dome-backed isopod, striped cricket alien. Row 2: red spotted two-tailed salamander, silver tunnel snail, charcoal tiny tortoise, rust scorpion with blunt tail, armored cave mouse with round ears.
- `predators` — Game sprite atlas for Subterra Mars. Exactly 5 columns and 2 rows, ten distinct isolated subjects, one per equal-size cell, each centered with at least 8% completely transparent padding in all four directions inside its cell. True transparent background. No floor shadows, labels, outlines around cells or terrain chunks separate from the creature. Rich chunky pixel art with graphite outlines, three-quarter isometric view matching the supplied Oxidized Caves ecology atlas. Brown, gray, rust and copper dominate, with varied muted cyan and purple details. All sprites should be clearly distinct even at 45 px. Exact order: Row 1: crouched rocky mantis ambusher with stone claws, graphite fang centipede, iron-armored dinosaur with low head, plated orange scorpion, slate spider ambusher. Row 2: long-jawed cave lizard with red throat, bronze horned charging quadruped, black hooked talon burrower, low jagged crab brute, pallid long-armed cave hunter.

## 04/12/2026 — Varietat del terra de Coves Oxidades

- Les sales oxidades poden mostrar d’una a tres escletxes decoratives de terra, amb deu sprites existents i posicions deterministes. Es dibuixen sota els objectes, respecten la descoberta i no tenen col·lisió. Les parets segueixen l’art aprovat.
- Els estrats oxidats nous intenten col·locar més barrancs en sales mitjanes i grans. En sales mitjanes proven un format més curt. La connectivitat continua sent obligatòria i els estrats desats conserven els barrancs que ja tenien.
- Godot 4.7.2 ha validat els dos scripts. Tres llavors han produït 0, 3 i 2 barrancs amb la configuració oxidada, amb el mapa transitable connectat en tots tres casos. La configuració de referència dels altres biomes ha produït 0, 0 i 1. Pendent inspecció visual en partida.

## 04/12/2026 — Presència dels tipus de decoració oxidada

- En estrats oxidats nous, els primers espais aptes prioritzen els tipus de decoració encara absents: cristalls, espigues, esvorancs i degotalls. Els degotalls requereixen una paret apta.
- Si el sorteig inicial no ha col·locat cap barranc, el generador cerca un emplaçament per a un de compacte i en comprova la connectivitat abans de confirmar-lo. En una prova headless de 30 llavors tots els mapes han quedat connectats i tots tenien almenys un barranc. El script principal també passa la comprovació de Godot 4.7.2.
- La revisió interactiva de les categories i la cobertura de tots els dibuixos individuals de la biblioteca queden pendents.

## 04/12/2026 — Marxa de la fauna de Coves Oxidades

- Les 20 espècies pacífiques i els 10 depredadors tenen marxa per fotogrames. L’escarabat bola, el llangardaix de fissures i el depredador del pilot fan servir sis fotogrames. Els altres 27 fan servir quatre.
- El peu del sprite se situa al punt de contacte de la ruta i té una ombra curta. La marxa es pausa quan l’animal s’atura i es gira segons el desplaçament horitzontal. Es conserva la postura de protecció de l’escarabat i la postura d’atac del depredador del pilot.
- Verificació en Godot 4.7.2: comprovació de scripts i prova headless de dibuix dels 30 animals, amb tots els cicles de marxa carregats. Pendent validar en una partida interactiva.

### Prompts dels atles de marxa

- Atles de sis fotogrames del pilot — Create a game animation sprite sheet on transparent background, EXACTLY 6 uniform columns by 3 uniform rows, no labels, shadows, text or grid. Use the existing reference's top row columns 3, 4 and 5, in this order as each row: armored brown woodlouse beetle with segmented shell, copper scaled lizard, heavy broad rocky predator with big claws. Each row is a six-frame walk cycle for ONE animal, identical camera, scale, outlines, facing LEFT isometric 3/4, materials and lighting. Keep bodies mostly stationary within the cell, feet sharing same ground baseline per row. Six genuinely distinct foot poses: left contact, passing, right foot lift, right contact, passing, left foot lift. Alternate near and far feet with planted feet in every frame. Shell/head stay level, slight articulated limbs and tail. Game pixel art exactly like the reference. Every sprite centered in its own evenly divided cell, 10% margin so nothing straddles grid boundaries. Do not copy the flora or curled/attack poses. Wide landscape canvas.
- Atles fauna_a — Produce one transparent-background game sprite sheet with exactly 4 uniform columns by 10 uniform rows. Tall portrait canvas. Each row is a different creature from the reference sheet in its exact reading order, and shows four distinct consecutive animation frames of the SAME creature walking left, planted feet and alternating articulated limbs or crawl for snail, no body floating. Row order top to bottom is: armored woodlouse beetle; copper lizard; spiny hedgehog; blind plated lizard; cyan mineral crab; copper millipede; orange grasshopper; velvet moth walking on feet; fossil snail crawling; horned beetle. Four frames per row: left stance, left passing, right stance, right passing. Maintain 3/4 isometric facing left, matching pixel-art appearance, texture and anatomy from the reference. All positions share the same ground baseline within their row, allow at least 8% margin inside every cell on all sides. Uniform grid pitch both axes, alpha transparent, no lines, text, props, floor or shadows. Never put more than one creature in any cell.
- Atles fauna_b — Produce one transparent-background game sprite sheet with exactly 4 uniform columns by 10 uniform rows. Tall portrait canvas. Each row is a different creature from the reference sheet in its exact reading order, and shows four distinct consecutive animation frames of the SAME creature walking left, planted feet and alternating articulated limbs or crawl for snail, no body floating. Row order top to bottom is: pale frog; armored digging animal; orange spotted gecko; turquoise isopod; striped cricket; forked-tail salamander; silver snail crawling; charcoal turtle; short-tailed scorpion; armored mouse. Four frames per row: left stance, left passing, right stance, right passing. Maintain 3/4 isometric facing left, matching pixel-art appearance, texture and anatomy from the reference. All positions share the same ground baseline within their row, allow at least 8% margin inside every cell on all sides. Uniform grid pitch both axes, alpha transparent, no lines, text, props, floor or shadows. Never put more than one creature in any cell.
- Atles predators — Produce one transparent-background game sprite sheet with exactly 4 uniform columns by 10 uniform rows. Tall portrait canvas. Each row is a different creature from the reference sheet in its exact reading order, and shows four distinct consecutive animation frames of the SAME creature walking left, planted feet and alternating articulated limbs or crawl for snail, no body floating. Row order top to bottom is: rock armored predator; dark giant centipede; plated iron saurian; flat scorpion; slate spider; red-throat crocodile; armored bronze rhino; black-claw mole; saw-claw crab; long-armed pale cave monster. Four frames per row: left stance, left passing, right stance, right passing. Maintain 3/4 isometric facing left, matching pixel-art appearance, texture and anatomy from the reference. All positions share the same ground baseline within their row, allow at least 8% margin inside every cell on all sides. Uniform grid pitch both axes, alpha transparent, no lines, text, props, floor or shadows. Never put more than one creature in any cell.

## 04/12/2026 — Patrulles de fauna més naturals a Coves Oxidades

- Les rutes parteixen del punt segur de sortida i busquen el punt més allunyat accessible de la sala. La fauna pacífica fa pauses en llocs diferents segons la volta i accelera i frena en cada tram. Conserva l'orientació durant les pauses.
- Els depredadors també fan pauses entre trams de patrulla. La persecució conserva les seves regles.
- Godot 4.7.2 ha validat el script principal i deu pautes de patrulla, amb pauses intermèdies i posicions contínues dins del recorregut. Pendent la revisió interactiva a les sales.

## 04/12/2026 — Boques, primer descens i dron de subministraments

- La col·locació de fanals comprova la zona de pas i la superposició entre les siluetes projectades del fanal i la boca.
- L’accés a un estrat nou consulta la profunditat de l’expedició activa. Un estrat visitat sense còpia continua protegit. Un primer descens fallit no consumeix escala ni afegeix una còpia activa duplicada. En carregar una expedició que encara és al primer estrat, es recuperen els usos gastats per aquesta fallada antiga.
- El dron porta oxigen, bateries del casc, balises, usos d’escala, usos de caixa d’eines i farmacioles. Cada comanda comprova espai, càrrega, abast i ferro de magatzem. L’escala i la caixa d’eines recuperen usos de l’equip que ja es porta.
- Godot 4.7.2 ha provat una fallada simulada de generació amb profunditat històrica superior, la protecció d’un estrat visitat sense desar i el lliurament de les sis categories. Pendent la comprovació visual dels fanals i el vol complet del dron en partida.

## 04/12/2026 — Fitxa i seguiment del dron

- Equip i millores té una pestanya Dron amb enviament, reparació i millora. Eliminats els botons de comanda duplicats de les fitxes d’oxigen i bateria.
- El minimapa i el mapa general comparteixen la posició del dron al llarg del trajecte. El minimapa es refresca més sovint durant un vol i només representa el dron a l’estrat de sortida.
- El registre real confirma l’aturada V134 anterior a la generació de l’estrat 2: el joc el classificava com a visitat i esperava trobar-lo desat. La correcció del descens ja distingeix profunditat històrica i profunditat de l’expedició.
- Proves amb Godot 4.7.2: construcció de la pestanya amb les tres accions i posicions d’anada, retorn, lliurament i filtre d’estrat. Pendent revisió visual en partida.

- Ajust posterior verificat a Godot: la pestanya Dron del taller conté reparació i millora. L'enviament es fa des de la fitxa de camp.

## 04/12/2026 — Organismes de Coves Cristal·lines

- Afegits 20 organismes de flora, 20 animals pacífics i 10 depredadors de Coves Cristal·lines, amb metadata catalana i selecció per la llavor de la partida. Es conserven les assignacions desades i les tres identitats cristal·lines anteriors s’inclouen al repertori.
- Cinc atles transparents d’organismes i tres de marxa a assets/sprites. Els trenta animals tenen quatre fotogrames de locomoció cadascun, ombra de contacte, pauses de patrulla i orientació segons la marxa. La flora té moviment i pols subtil de color. La persecució és dins de la sala.
- Amb Godot 4.7.2 s’ha verificat el dibuix de les 50 espècies, la disponibilitat de totes en les seleccions del generador en proves de llavors i la càrrega dels 30 cicles de quatre fotogrames. Pendent la revisió visual en una partida interactiva.

### Prompts dels atles cristal·lins

- flora_a — Create a transparent pixel-art game sprite atlas, exactly 5 equally spaced columns by 2 rows, ten separate species, row-major order. Coves Cristal·lines: blue-grey crystal caves, slate, iridescent quartz, cyan, lilac, turquoise and occasional green, cool silver light. Same finely textured three-quarter isometric game perspective and pixel density as the reference, use its rendering style and create whole NEW species for this crystalline biome. For animals, all bodies face left three-quarter, with legs in grounded stance. Each silhouette isolated with at least 7% margin in each identical cell. No floor, scenery, numbers, labels, frame, text, lines or shadow. Horizontal canvas. Exact subjects in reading order: cristall en ventall=quartz fan fern; perles de geoda=luminous round bead clusters on low stems; corall de prisma=cyan coral branches; campanes ametista=drooping purple crystal bellflowers; liquen de plata=flat silver lace lichen; cinta de seleni=long ribbon leaves; roseta iridescent=layered rainbow succulent; bolet d opal=opal shelf fungi; jonc de llum=tall blue glass reeds; gerres de quars=crystalline pitcher plant.
- flora_b — Create a transparent pixel-art game sprite atlas, exactly 5 equally spaced columns by 2 rows, ten separate species, row-major order. Coves Cristal·lines: blue-grey crystal caves, slate, iridescent quartz, cyan, lilac, turquoise and occasional green, cool silver light. Same finely textured three-quarter isometric game perspective and pixel density as the reference, use its rendering style and create whole NEW species for this crystalline biome. For animals, all bodies face left three-quarter, with legs in grounded stance. Each silhouette isolated with at least 7% margin in each identical cell. No floor, scenery, numbers, labels, frame, text, lines or shadow. Horizontal canvas. Exact subjects in reading order: espiral de mica=spiral fiddlehead fern; ram de fluorita=cubic green bloom; llavor llunar=milky enclosed seed pods; estel de calcita=star-shaped ground flowers; arrels lluminoses=branched root succulent glowing cyan; camp de geodes=short split geode shoots; molsa de safir=cobalt cushion moss; lotus de cristall=faceted lotus; dents de vidre=small upright toothed leaves; filaments violeta=violet curtain of filaments supported by blue stems.
- fauna_a — Create a transparent pixel-art game sprite atlas, exactly 5 equally spaced columns by 2 rows, ten separate species, row-major order. Coves Cristal·lines: blue-grey crystal caves, slate, iridescent quartz, cyan, lilac, turquoise and occasional green, cool silver light. Same finely textured three-quarter isometric game perspective and pixel density as the reference, use its rendering style and create whole NEW species for this crystalline biome. For animals, all bodies face left three-quarter, with legs in grounded stance. Each silhouette isolated with at least 7% margin in each identical cell. No floor, scenery, numbers, labels, frame, text, lines or shadow. Horizontal canvas. Exact subjects in reading order: isopod with violet prism plates; blue gecko with a translucent tail; small hopping quartz grasshopper; opal-winged ground moth; pale quartz snail; armored shrew with mica plates; small cyan crab with rounded claws; slate turtle with layered shell; slug with sparkling antennae; small cave salamander with soft turquoise scales.
- fauna_b — Create a transparent pixel-art game sprite atlas, exactly 5 equally spaced columns by 2 rows, ten separate species, row-major order. Coves Cristal·lines: blue-grey crystal caves, slate, iridescent quartz, cyan, lilac, turquoise and occasional green, cool silver light. Same finely textured three-quarter isometric game perspective and pixel density as the reference, use its rendering style and create whole NEW species for this crystalline biome. For animals, all bodies face left three-quarter, with legs in grounded stance. Each silhouette isolated with at least 7% margin in each identical cell. No floor, scenery, numbers, labels, frame, text, lines or shadow. Horizontal canvas. Exact subjects in reading order: pill beetle made of blue chalcedony; small pale cave frog with violet spots; glassback millipede with green segments; cricket with needle-like antennae; translucent fan-tailed lizard; small burrowing animal in silver armor; little calcite hedgehog with white spines; periwinkle hermit crab carrying a geode; round quartz caterpillar; violet-winged beetle.
- predators — Create a transparent pixel-art game sprite atlas, exactly 5 equally spaced columns by 2 rows, ten separate species, row-major order. Coves Cristal·lines: blue-grey crystal caves, slate, iridescent quartz, cyan, lilac, turquoise and occasional green, cool silver light. Same finely textured three-quarter isometric game perspective and pixel density as the reference, use its rendering style and create whole NEW species for this crystalline biome. For animals, all bodies face left three-quarter, with legs in grounded stance. Each silhouette isolated with at least 7% margin in each identical cell. No floor, scenery, numbers, labels, frame, text, lines or shadow. Horizontal canvas. Exact subjects in reading order: violet geode scorpion with huge claws; long armored fluorite centipede; angular cobalt cave spider; quartz-backed crocodile-like reptile; violet armored burrowing claw monster; large horned sabertooth crystal quadruped; low slate ambush lizard with saw-edged jaw; heavyweight crystal crab with asymmetric pincers; pale long-armed cave stalker with transparent shoulder crystals; vicious prismatic mantis with green slicing forelimbs.
- Marxa de fauna — Generate an isometric pixel art game sprite animation atlas, strictly 4 columns and 10 rows of uniform cells, transparent. Each row, in the same row-major order as the ten creatures in the reference, shows four consecutive locomotion frames for that one creature. Preserve distinctive anatomy, cool iridescent blue-lilac crystalline materials, colors and size. All facing left 3/4. Make visible differences in front and back limb positions between phases, at least one foot planted, shift limbs only while torso stays aligned to each cell. For snails and slugs use natural contraction and extension in place. Preserve each creature's silhouette and proportions. No shadows, text, lines, background or scenery. Portrait canvas. Leave room around each cell.
- Marxa de depredadors — Make an isometric game sprite animation atlas, strictly 4 columns and 10 rows of uniform cells, genuinely transparent alpha. Each row, in the same row-major order as the ten creatures in the reference, shows four consecutive locomotion frames for that one creature. Preserve distinctive anatomy, cool iridescent blue-lilac crystalline materials, colors and size. All facing left 3/4. Make visible differences in front and back limb positions between phases, at least one foot planted, shift limbs only while torso stays aligned to each cell. Preserve each creature's silhouette and proportions. No shadows, text, lines or scenery. Portrait canvas. Leave room around each cell.
- Transparència de fauna A — Remove the pale white background completely from this existing 5 by 2 isometric fauna sprite atlas. Preserve all ten animals, their exact positions, outlines, body colors and designs. The entire area outside the animal silhouettes, including the gutters and spaces between legs, must be completely empty alpha zero transparent pixels. No paper, checker, tint, texture, gray, white, haze or backdrop. Transparent PNG.
- Transparència de depredadors — Extract all ten creature sprites on a genuinely transparent alpha background from this 5 by 2 isometric fauna sprite atlas. Preserve their exact positions, outlines, body colors and designs. Remove the off-white layer entirely including gaps between sprites and spaces between legs. Each gutter must have alpha 0. No paper, checker, tint, texture, gray, white, haze or backdrop. Transparent PNG.
- Transparència de la marxa de fauna A — Remove the pale white background completely from this existing 4 by 10 game animation atlas. Preserve all forty sprite poses, their exact positions, outlines, body colors and designs. The entire area outside the silhouettes including the gutters and spaces between legs must be alpha zero transparent pixels. No paper, checker, tint, texture, gray, white, haze or backdrop. Transparent PNG.

- Corregida l'assignacio de categories de decoracio a cave_ambience.gd. Godot 4.7.2 ha executat la generacio real de decoracio tant a Oxidades com a Cristal·lines sense errors de script.

- Els perfils nous comencen una expedició pròpia sense cadàvers. Godot 4.7.2 ha provat el primer perfil i els següents amb una fallada simulada de generació i restauració del perfil anterior.

- La base d'Oxidades aprofita l'espai lliure amb cristalls, espigues i fissures de terra. La decoracio solida s'aplica una sola vegada per estrat i preserva l'acces a l'ascensor i les tres sortides quan hi son. En tres llavors, la prova Godot ha col·locat 2, 0 i 2 elements sòlids addicionals i ha verificat connexio i absencia de duplicats. Pendent revisio visual.

- Les fotos de flora d'Oxidades i Cristal·lines s'enquadren amb el rectangle real del sprite de repòs i marge proporcional. Godot 4.7.2 ha validat 160 combinacions de planta i zoom. Pendent comprovar la captura visual en partida.

- Rebaixada la posició visual de la fauna d'Oxidades i Cristal·lines del 7% al 17% de la mida de referència del sprite i acostada l'ombra a les potes. Proves de dibuix dels dos biomes superades amb Godot 4.7.2. Pendent comprovar el contacte visual en partida.

- L’ombra de la fauna inclou una zona ampla sota el cos i dos contactes sota les potes, orientats segons el sentit del sprite. Proves de dibuix d’Oxidades i Cristal·lines superades amb Godot 4.7.2. Pendent validar l’efecte visual en partida.

- Balanceig més lent i tres cops més curt a la flora d'Oxidades i Cristal·lines, amb un pols de color discret. Els bulbs mantenen la forma durant el pols. Prova de dibuix amb Godot 4.7.2 superada.

## 04/12/2026 — Descens per l’escala i densitat a Oxidades

- L’escala es dibuixa fixa des de dalt del pou. Un tram central de graons la prolonga sense repetir la nansa. L’astronauta recorre el tram visible de dalt a baix durant 2,35 s i canvia de postura segons la distància baixada.
- La capa addicional de decoració s’aplica a totes les sales d’Oxidades, incloses les d’arribada, i també a les partides existents. Cada sala prova d’afegir 3, 5 o 8 cristalls i espigues petites segons la mida. Cada peu sòlid queda envoltat de cel·les transitables i es reserven els accessos de la sala.
- Godot 4.7.2 ha executat la transició amb una arribada simulada. Tres llavors han afegit 95, 88 i 88 objectes per estrat, respectant la connectivitat anterior i sense duplicar-los en tornar a preparar el mapa. Una llavor ja tenia cel·les desconnectades abans de la decoració. Pendent validar l’aspecte en partida.

## 04/12/2026 — Neteja de galeries i brillantor de relíquies

- L’explorador busca una posició de treball separada de les pedres, queda visible per davant de la paret de la galeria i reprèn el trajecte cap a la sala de destí guardada quan acaba la neteja.
- La relíquia varia suaument la intensitat del seu sprite, amb l’alpha original i sense cercle dibuixat al voltant.
- Godot 4.7.2 ha validat el projecte i una prova de sortida de dins les pedres i represa en direcció a la sala de destí. Pendent validar l’aspecte en partida.

- Equip i millores marca amb una franja vermella les pestanyes de peces per sota del 20%. Godot 4.7.2 ha provat el llindar, el dron i l'escut i la desaparició de l'avís en recuperar l'estat.

## 04/12/2026 — Redisseny dels menús

- Equip i millores utilitza navegació lateral amb icones, una vista ampliada de la peça i accions agrupades en vertical. Les seccions buides queden ocultes i l’equip per sota del 20% conserva l’avís vermell a la llista.
- Investigació agrupa les tecnologies en un selector lateral i presenta una sola fitxa de detall amb efectes, progrés i aportacions de recerca i minerals. Les accions de joc mantenen els requisits existents.
- Magatzem adopta el tema del joc, mostra les capacitats de motxilla i magatzem amb barres i alinea icones, quantitats i transferències.
- Godot 4.7.2 ha provat la selecció del taller, l’avís d’integritat, el canvi de fitxa de recerca i l’obertura del magatzem. S’ha inspeccionat una captura del taller renderitzada pel motor.

- Investigació separa el desplaçament del selector i de la fitxa, amb icones per als minerals i els punts. Equip i millores incorpora una previsualització més petita amb barres d’integritat i nivell, les accions de taller apilades i els modificadors en una columna pròpia. Godot 4.7.2 ha validat la construcció i selecció dels menús.

- El magatzem mostra els dibuixos de motxilla i magatzem al costat de les capacitats. La refinadora usa el tema del joc i presenta el mineral consumit, el resultat i les quantitats amb icones. Godot 4.7.2 ha validat els dibuixos i la previsualització de la conversió.

- Inventari adopta la llista lateral amb icones i una fitxa independent per peça, amb dibuix gran, nivell i indicadors etiquetats. Es mantenen els controls de modificadors i de bateria del projector. Godot 4.7.2 ha provat la selecció a les quinze fitxes i la presència dels controls originals.

## 04/12/2026 — Portals marcians i refinadora

- La instal·lació de superfície té tres sprites. L’estació es converteix en un arc en analitzar les tres relíquies i es completa quan acaba la recerca. El clic segueix la transparència del sprite de cada estat.
- Panell de teletransport compacte amb l’estat visual, la barra de progrés, les targetes de recerca i instal·lació i les icones de cost. La refinadora fa servir icones de 26 píxels com a màxim als desplegables.
- Godot 4.7.2 ha validat els tres estats, la detecció del clic als sprites i les icones de cada opció. El panell s’ha inspeccionat en una captura de Godot. Resta la prova d’un viatge complet en partida.
- Prompt d’ImageGen: Create an actual transparent-background pixel-art sprite sheet for original videogame Subterra Mars. Exactly three evenly spaced square cells in ONE horizontal row, isolated sprites, centered same ground baseline, no labels, shadows, scenery, background, pixels in gutters or border. Style is the attached isometric industrial Mars base, sharp hand-pixelled detail, dark blue-gray steel, copper, burnt orange accents with cyan lights, isometric three quarter angle facing front-left. The three sprites are phases of the same distinct PORTAL installation. Left: portal research station before activation, low open circular research workbench of metal around a dark stone relic on a pedestal, visible turquoise monitor and a pair of angular pylons. There is NO rectangular lab building and no aerial. Middle: prototype under research with a tall, wide freestanding broken arch, two piece copper/steel pylons with dark empty center and a restrained cyan spark at base, small ring platform around it. Right: complete functional MARS TELEPORTER, the same arch completed in a nearly circular ring, luminous turquoise surface inside the arch, dark metallic angular support platform. Make all three matching pixel density and placement, 13% padding inside each cell, ground base clearly visible, no environmental backdrop. Transparency must be alpha zero throughout the gutters rather than any white or dark background.

## 04/12/2026 — Redisseny de la base de superfície

- Set edificis amb siluetes pròpies a l’atles `base_superficie_v2.png`. El portal conserva l’atles dels tres estats de recerca. Plataformes de suport, camins senyalitzats i llums de balisament envolten l’ascensor central.
- Godot 4.7.2 ha renderitzat la base a 1024×768, 1440×900 i 1920×1080. La prova dels vuit accessos ha comprovat 24 clics i les pestanyes o finestres corresponents, amb la geometria, la posició del jugador i la revelació de l’estrat intactes. Queda pendent una sessió de joc manual.
- Prompt d’ImageGen: Original Subterra Mars 2D game: transparent ISOMETRIC PIXEL ART SPRITE ATLAS, exactly 4 columns x 2 rows, equal cells, ample empty gutters, 8 isolated objects. Use attached gameplay screenshot as style reference only. Pixel clusters, sharp dark outline, gunmetal, copper-orange clamps, cyan screens, front-left isometric angle. Each object fills about 76% cell width, entirely within its own cell, transparent ground/background, no lettering. Row 1 left to right: compact OCTAGONAL sealed reliquary with domed clear cyan window displaying a gold relic; long LOW inventory habitat with broad sloping wind shield, three cyan rectangular lockers and blunt left entry; tall ROUND catalog communications tower with large angled antenna dish on top and reinforced legs; compact foundry with two orange furnaces and a tall stacked exhaust assembly. Row 2 left to right: warehouse of three big strapped cargo containers on loading skid with compact loading arm; open equipment repair gantry with tools hung on rack and two oxygen bottles; research station with two large tilted navy solar arrays flanking a glowing cylindrical environmental sensor; standalone compact triangular floor worklight with brass case and cyan lenses. Distinct SILHOUETTES, no overlapping parts between cells. True RGBA transparent. Single atlas, no UI.

## 04/12/2026 — Fitxes d’equip i inventari integrat

- Investigació presenta els totals de minerals i punts en una línia per recurs. Equip i millores incorpora els detalls d’inventari a cada fitxa i l’accés d’Inventari obre directament la motxilla.
- Els subministraments van sota el retrat, Repara i Millora comparteixen una columna estreta i els modificadors ocupen una graella de botons quadrats. Magatzem i Refinadora comparteixen els sprites del mapa a totes les fitxes i accessos.
- Godot 4.7.2 ha validat el contingut de la motxilla, els recanvis i el desgast del casc, la recàrrega del projector dins la seva fitxa, els sprites i les etiquetes dels recursos. Captures a 1280×900 i 1024×768 i 24 clics als edificis de superfície. Resta fer una sessió de joc manual.

## 04/12/2026 — Perspectiva dels accessos de superfície

- L’ascensor exterior i els tres estats del portal comparteixen un atles nou amb una vista isomètrica de tres quarts. La fitxa del portal mostra els mateixos sprites que la base.
- Godot 4.7.2 ha renderitzat la base a tres resolucions i ha validat el contorn interactiu de l’ascensor i els 24 clics dels edificis. Queda pendent un viatge complet en partida.
- Prompt d’ImageGen: For original game Subterra Mars create one transparent RGBA game sprite atlas, strict 2x2 grid with generous gutters and no shadows or labels. Match the fixed three-quarter isometric projection of the attached new base building sheet: verticals vertical, horizontal ground edges recede diagonally on both axes at about 30 degrees, front-left face and right flank both visible. Strong directional diagonal orientation, never frontal or straight horizontal grates. Same pixel art cluster shading and gunmetal/copper/orange/cyan materials. Upper left: a LOW octagonal elevator hatch deck with dark steel grating whose parallel lines run diagonally in the same isometric plane, angled orange plating, two short safety bollards along rear side. Entire hatch cleanly isolated, stationary at ground level. Upper right: inactive portal station, open circular control platform and dark relic stone with cyan veins, visibly unequal projected positions of the two pylons, control panel on facing-front corner. Lower left: same platform with broken tall copper and gunmetal ring under construction, same rotated angle. Lower right: completed turquoise energy ring portal on same platform, rotate ring plane so circular opening clearly reads as a tall NARROW ellipse in perspective, visible depth of near flank and far flank and diagonally projected base. Use exact same viewpoint and yaw for all three portal stages, consistent sprite scale/base width, each object wholly inside its own grid cell. No background, no ground shadow, true alpha zero in gutters. Crisp detailed coherent in-game sprites.

## 04/12/2026 — Perspectiva de l’ascensor subterrani

- Les plataformes visibles a les sales i a l’animació del pou reutilitzen el dibuix isomètric de l’ascensor exterior. El pou sense equipar continua mostrant el forat i l’escala.
- Godot 4.7.2 ha validat el codi. Captures amb OpenGL del trajecte i de la plataforma en arribar a l’estrat −1 en una prova de retorn a un estrat visitat. La primera prova es va aturar durant la preparació gràfica de la primera visita.

## 04/12/2026 — Profunditat del pou

- L’animació del pou dibuixa dues parets laterals en escorç i una paret de fons més fosca. Les guies se situen sobre els laterals i la plataforma projecta una ombra curta.
- Prova visual del descens i arribada a l’estrat −1 visitat amb Godot OpenGL.

## 04/12/2026 — Terreny de la base

- Retirats els camins dibuixats i les peanyes amb vora de la base de superfície. Ombres de contacte suaus sota els edificis i l’ascensor, i llum difusa sota els fanals.
- Captures a 1024×768, 1440×900 i 1920×1080 amb Godot OpenGL. Validats el contorn interactiu de l’ascensor i l’estat de l’estrat durant el dibuix.

## 04/12/2026 — Guies i càrrega del pou

- Braços cargolats a la plataforma amb patins sobre els rails. Trajecte mínim de gairebé tres segons amb desplaçament del pou limitat per fotograma i tram d’arribada posterior a la càrrega.
- Durant el trajecte es prepara gràficament la sala d’arribada. La resta de sales i galeries fan servir la preparació habitual quan es visualitzen.
- Godot amb OpenGL ha completat el descens inicial i el trajecte a un estrat visitat. Inspecció visual dels braços i rails. El primer render d’una sala complexa encara pot produir una pausa puntual.

## 04/12/2026 — Guies il·lustrades de l’ascensor

- La plataforma del pou, els braços soldadats a la carrosseria i els patins formen un sol sprite isomètric. Els rails verticals s’alineen amb l’eix dels patins.
- Verificats el muntatge durant la baixada i l’arribada a l’estrat −1 visitat amb Godot OpenGL.
- Prompt d’ImageGen: Make an isolated RGBA game sprite for Subterra Mars: use the attached in-game shaft screenshot as visual style and composition reference. Redraw ONLY the elevator deck and its two lateral rail attachment brackets as ONE single integrated sprite on true transparent background. No character, no rocks, no walls, no floor, no shadow outside silhouette, no text, no full height rails. Match the depicted platform exactly in concept, same three-quarter isometric projection and silhouette, safety striped steel deck, copper, graphite, orange bolts and tiny turquoise lights, clean readable hand-pixelled sprite clusters. The left AND right side must each have a substantial riveted industrial truss/guide arm physically emerging straight from the chassis on the two opposite sides along the SAME isometric axis (so the right arm ends lower than the left by about 8% of canvas width, both slope together towards lower right). The arms are detailed 3D rectangular beams with orange bands and beveled steel, ending in compact robust VERTICAL wheel housings for steel guide rails, with gold bolts. They are part of the platform geometry, not floating pieces. Both side mounts and their wheel housings must all be completely visible. Keep much more width than height, approximately 2:1, and generous empty gutters. Crisp pixel art with high visibility like the reference platform.

## 04/12/2026 — Perspectiva de l’escala del pou

- Els graons segueixen la diagonal transversal de l’ascensor amb els muntants verticals. La postura de l’explorador comparteix la projecció de l’escala.
- Verificats el dibuix durant el descens i l’arribada amb Godot OpenGL a l’estrat −1. L’animació és comuna i el pou carrega l’estil del bioma d’origen. Resta provar els altres biomes en partida.

## 04/12/2026 — Proporcions de l’explorador a superfície

- L’explorador de la base és un 15% més petit i la seva ombra s’ha ajustat. Previsualització de Godot OpenGL a 1024×768, 1440×900 i 1920×1080.
- En la seqüència d’escala, la postura existent es projecta amb els graons en el mateix pla. La captura del descens permet veure l’alineació.

## 04/12/2026 — Selecció de despreniments

- El clic esquerre sobre la pila de roques o la icona d’avís activa la neteja. La zona de la pila té en compte el zoom i s’estén cap amunt des del contacte amb el terra.
- Prova a Godot amb clics esquerre i dret sobre la part alta de la pila. Tots dos han iniciat el temporitzador de neteja.

## 04/12/2026 — Origen del feix del casc

- El feix visual s’ancora a la lent de cada fotograma i orientació de l’explorador. El dibuix i la llum comparteixen la postura i l’escala. La zona de visibilitat del personatge conserva el seu centre independent.
- Godot amb OpenGL ha comprovat l’origen i els paràmetres del feix en les quatre orientacions a l’estrat −1.

## 04/12/2026 — Pas de la galeria a una sala nova

- Retirada la frenada programada abans d’entrar i mantingut el ritme dels passos. L’explorador es dibuixa davant de la boira i dels murs al tram final de la galeria i durant la revelació de la sala.
- Prova dirigida a Godot amb OpenGL a l’estrat −1. Inspeccionades les captures abans i després del llindar. Validats el mateix valor de velocitat, la visibilitat i la continuïtat de la posició en pantalla en el canvi de sala.

## 04/12/2026 — Contacte de la fauna terrestre

- Els fotogrames de locomoció calculen el suport a partir de la silueta principal. Els píxels aïllats que entren des d’altres cel·les deixen de desplaçar el suport i separar l’animal de l’ombra.
- Godot amb OpenGL ha comprovat els fotogrames del cargol fòssil, el gec tacat i el cargol de quars en els dos sentits. Comprovada també la càrrega del cicle del depredador oxidat.

## 04/12/2026 — Ritme del descens amb escala

- Escala i explorador ampliats en l’animació del pou. Les dues postures comparteixen l’enquadrament i s’alternen amb la distància entre graons. La velocitat visual té un límit per fotograma i la durada s’adapta a l’alçada de pantalla.
- Godot amb OpenGL ha verificat una baixada i l’arribada amb la seqüència d’escala a l’estrat −1. Captura a 1280×900.

## 04/12/2026 — Postura a l’escala i final de l’escaneig

- Dues postures de descens dibuixades en tres quarts. Es registra el cos al centre de l’escala amb un marc de sprite compartit.
- A la revelació de final d’escaneig es conserva la màscara visible i s’hi incorporen les cel·les acabades de descobrir. L’efecte aixeca la boira pendent sense tornar a tapar ni enfosquir les zones ja visibles.
- Godot amb OpenGL ha comprovat la seqüència d’escala, la conservació d’una cel·la acabada de revelar i el mode de conservació al shader en passar de l’obertura inicial al final d’escaneig.
- Prompt d’ImageGen: Clean transparent-background game asset for Subterra Mars. Exactly two poses of the original astronaut descending a ladder, 2 equal square cells side by side, isolated, no ladder, no scene, no smoke, no visual effects, no cast shadows, no objects other than the astronaut, and completely transparent empty margins. Use the actual original sprite sheet as visual designer reference. Rear three-quarter pose clearly turned toward screen-left, camera sees the backpack and left side of the round helmet and torso, silhouette on shoulder line slopes down toward screen-right (~10 degrees). Helmet angled the same way in both poses. Hands are about shoulder width, grasping imaginary slanted rungs. Alternating hand reaches and foot steps, both poses of the same original white and graphite suit with orange cylinders and cyan accents. Crisp opaque pixel-art clusters, approximate same silhouette size and same axis center in both cells. Leave 12 percent completely clear margin to atlas edges on all sides. Clean alpha around the helmet. No background layer or debris.

## 04/12/2026 — Fitxes més àmplies i modificadors il·lustrats

- Fitxa i reparacions amb amplada adaptable. La barra gruixuda diferencia la integritat disponible del desgast. La graella de modificadors mostra el dibuix de cada peça i el cost amb les icones de ferro i recerca.
- Godot amb OpenGL ha verificat 36 regions d’atles diferents, la barra, els costos i l’ajust de columnes a 1280×900 i 1024×768. En pantalles petites els modificadors es consulten amb desplaçament vertical.
- Prompt d’ImageGen: A transparent sprite atlas for the original Subterra Mars 2D game equipment modifier UI, exactly SIX columns by SIX rows, 36 icons in stable order with equal square grid cells and broad clear gutters. Each icon one isolated game inventory item in crisp industrial isometric pixel art like the reference screenshot's helmet and batteries, dark graphite metal, copper orange and small cyan accents, with colorful silhouettes to distinguish each item. Transparent RGBA, no labels, no border panels, absolutely no writing, one icon per cell, exact order. Row 1: boot sole with rust shield, rolled suit fabric with rust shield, curved orange helmet guard, boot sole with purple crystal tread, layered suit fabric with purple crystals, helmet guard with pale crystal. Row 2: rugged sealed shoe outsole, fabric membrane with dust screen, airtight turquoise visor, reinforced rubber grip sole, abrasion-resistant gray textile roll, hard scratchproof helmet visor. Row 3: ceramic armored sole, white ceramic suit plates, helmet particulate screen, heatproof red sole, drainage sole with blue channels, icy metal crampons. Row 4: suit thermal insulation orange, suit cryogenic lining light blue, suit waterproof teal wraps, tinted helmet heat shield, frosted helmet visor, rubber helmet gasket. Row 5: precision mining bit with quartz tip, reinforced mining bit with magnetite tip, ferric orange scanner lens, bioluminescence lilac scanner filter, oxygen pressure regulator, compact twin-cylinder air recycler. Row 6: compact energy-saving LED module, binocular optics lens expansion, blue focusing coil for pulse projector, copper capacitor cartridge, reinforced circular energy shield module, shield repair service wrench and plate. Use gold edge highlights but NO decorative symbols detached from the objects, clear isolated sprites at 30 pixels in the final menu. All 36 evenly spaced. True transparency between icons.

## 04/12/2026 — Subministraments a la vista

- Els retrats s’ajusten a l’alçada disponible a les fitxes amb subministraments. Repara i Millora comparteixen un marc i la graella de modificadors té marc i desplaçament propis.
- Prova amb Godot OpenGL a 1280×900 i 1024×768. A 1024×768 s’ha comprovat que els botons de bateria del casc, reserva d’oxigen i recàrrega de polsos són visibles sense desplaçar la fitxa.

## 04/12/2026 — Càrrega i recanvis a Equip i millores

- Casc, dipòsit d’oxigen i projector de polsos mostren la barra segmentada del HUD amb el percentatge i un comptador amb la icona del recanvi corresponent.
- Verificat a Godot OpenGL a 1280×900 i 1024×768. Comprovats el comptador del casc i els controls de subministraments visibles sense desplaçar la fitxa.

## 04/12/2026 — Motxilla i modificadors actius

- La fitxa de la motxilla mostra la barra segmentada d’ocupació i les unitats de ferro, quars, magnetita i punts de recerca amb icones.
- Quan hi ha un modificador aplicat, la seva icona apareix al costat del retrat de l’equip. La targeta del projector indica que el recanvi de bateria es pot instal·lar al 10% de càrrega o menys.
- Comprovats el recompte de la motxilla, la icona activa i els controls de subministraments a Godot OpenGL a 1280×900 i 1024×768.

## 04/12/2026 — Boira pendent al final de l’escaneig

- En arribar al 90%, només les taques pendents s’esvaeixen al lloc on són. L’efecte té un patró fix sobre el terreny, independent de la posició del jugador.
- Prova del shader amb Godot OpenGL. Validats la llum estable a les zones conegudes, l’esvaïment progressiu de les pendents i el manteniment de la boira a les zones que queden fora de l’escaneig.

## 04/12/2026 — Marges i efectes de l’equip

- Marge interior als costats de la fitxa. Els títols dels subministraments se centren sobre tota la targeta, amb la icona al costat de la descripció.
- Els modificadors mostren el seu efecte a la targeta. Godot OpenGL ha verificat la distribució a 1280×900 i 1024×768 i l’accés als subministraments sense desplaçar la fitxa.

## 05/12/2026 — Contacte amb el terra de la base

- L’ombra de l’explorador s’ancora a les soles del fotograma. Edificis, ascensor, roques i fanals tenen una ombra de contacte sota el punt de suport.
- Inspecció visual a Godot OpenGL a 1440×900 i renderització a 1024×768 i 1920×1080.

## 05/12/2026 — Comandes del dron amb ferro de la motxilla

- La comanda admet el ferro disponible entre magatzem i motxilla. En completar el lliurament es cobra primer del magatzem. El menú mostra els dos saldos i per què queda desactivada cada quantitat.
- Godot headless ha comprovat la selecció amb el magatzem buit, un lliurament pagat des de la motxilla i un altre amb pagament combinat.

## 05/12/2026 — Pagament de les comandes del dron

- Per decisió d’Albert, les comandes normals es paguen només amb ferro de la motxilla. El saldo del magatzem queda reservat a les seves operacions.
- Godot headless ha comprovat un lliurament pagat amb ferro de la motxilla i que una comanda es rebutja si només hi ha ferro desat.

## 05/12/2026 — Recollida del magatzem amb dron

- Al nivell 2 del dron es desbloqueja la comanda Recull del magatzem per recuperar ferro, quars, magnetita o recerca. S’aplica la mateixa capacitat de càrrega que als recanvis i també cal prou espai a la motxilla.
- Godot headless ha comprovat dues unitats de quars a nivell 2 i tres punts a nivell 3, el bloqueig per excés de càrrega i el pagament dels recanvis només amb ferro de la motxilla. L’abast es va controlar des de la prova.

## 05/12/2026 — Capacitat del dron fins al nivell 20

- Cada nivell del dron afegeix una unitat de càrrega fins al nivell 20, tant per als recanvis com per a la recollida del magatzem.
- Godot headless ha comprovat la capacitat als 20 nivells i les proves de recollida i pagament existents. Queda pendent la comprovació visual del menú a nivells alts.

## 05/12/2026 — Alçada de les fitxes del taller

- Retrats adaptats a la finestra, més marge vertical i barres més gruixudes a les fitxes que integren equip i inventari. Botons de reparació i icones de subministraments més grans.
- Arrencada de Godot validada en mode headless. Pendent de comprovar visualment les fitxes a diferents alçades de finestra.

## 05/12/2026 — Caixa d’eines i equip sense desplaçament vertical
- La caixa mostra set fitxes en dues columnes amb dibuix, barra, percentatge i usos disponibles. Equip i millores prescindeix dels contenidors de desplaçament de la fitxa i dels modificadors.
- Godot headless ha validat que hi caben les set fitxes, que la barra reflecteix la integritat i que les peces intactes queden desactivades. Pendent de revisió visual en finestres petites.

## 05/12/2026 — Reparació de camp de tot l'equip
- La caixa inclou deu peces. Escut, projector i motxilla es poden reparar amb un ús cadascun. Godot headless ha comprovat que hi caben les deu fitxes i que la reparació actualitza les tres peces noves.

## 05/12/2026 — Bateria de polsos i barra inferior
- El recanvi del projector té una icona pròpia a la barra inferior i a la fitxa de millores. Recursos, Equip i Material de camp comparteixen una alçada de 216 píxels de disseny.
- Godot ha importat la icona nova i la prova headless ha mesurat les 21 fitxes a 216 píxels. Pendent de revisió visual en finestres petites.

## 05/12/2026 — Salut i defensa a la barra inferior
- Vida passa al grup Salut. Defensa agrupa escut i projector. Magatzem mostra el nivell i la mateixa barra de càrrega que la motxilla, amb la icona de motxilla alineada a la vora esquerra de la seva fitxa.
- Godot headless ha validat el recompte i alçada de les fitxes, la càrrega del magatzem i el nou ordre. Pendent de revisió visual.

## 05/12/2026 — Fitxa del cadàver
- El dibuix del cadàver obre una fitxa amb els nivells desats, els minerals i la recerca. Les morts noves desen la data i les antigues mostren data desconeguda.
- Godot headless ha validat el diàleg amb una partida antiga i amb una data de mort registrada. Pendent de revisió visual interactiva.

## 05/12/2026 — Avaries a les fitxes
- Les fitxes del HUD mostren el nom de la fallada al mig i marques de perforació, fuita o esquerdes per tota la fitxa. La caixa marca les avaries actives amb un marc ambre i el diagnòstic.
- Godot headless ha validat el diagnòstic, el marc i la retirada de la marca en reparar. Pendent de revisió visual interactiva.

## 05/12/2026 — Diagnòstic de camp
- El diagnòstic destaca el límit vital i presenta la previsió i les avaries actives en dues columnes. El darrer incident té un bloc propi.
- Godot headless ha validat que el diàleg mostra el límit, el diagnòstic del casc i el darrer incident, i que es reconstrueix en reobrir-lo. Pendent de revisió visual interactiva.

## 05/12/2026 — Magatzem i senyal al HUD
- Contingut del magatzem centrat i percentatge de les balises identificat com a potència del senyal. El desgast del dron es calcula en enviar-lo segons la distància, la càrrega i la durabilitat.
- Godot headless ha validat el centrat, el text del mesurador i la distribució de les 21 fitxes. Pendent de revisió visual.

## 05/12/2026 — Franges inferiors del HUD
- Les línies de les franges inferiors comparteixen alçada i el botó Envia omple la franja del dron. Godot headless ha validat la posició de les 15 línies i la mida del botó.

## 05/12/2026 — Costos dins les fitxes de modificadors
- El contingut determina la mida mínima de la fitxa. Els costos queden alineats al peu amb marge interior. Godot headless ha validat les vuit fitxes del vestit, inclosa la de plaques ceràmiques.

## 05/12/2026 — Fatiga i descans
- Salut mostra energia disponible. Baixa fora de base i més de pressa en caminar o minar. Al zero es perd vida. La base exterior té un mòdul de descans interactiu i les bases dels biomes permeten obrir la mateixa habitació des del taller.
- Godot headless ha validat esgotament, accés a descans, recuperació i clic del mòdul exterior. Pendent de revisar el balanç en una expedició completa.

## 05/12/2026 — Avisos i fuita visible
- Avisos en targetes amb icona, títol i descripció. El vestit perforat i la vàlvula avariada emeten un raig animat a la fitxa i prop del punt de fuita de la peça sobre el personatge.
- Godot headless ha validat el format dels avisos i executat el dibuix del raig. Pendent de comprovar visualment les orientacions del personatge.

## 05/12/2026 — Noms dels consumibles
- Els textos de reposició i del dron parlen de les eines de reparació, les dosis de medicament i les escales. El HUD mostra les quantitats amb singular i plural. Godot headless ha validat els tres singulars i les franges del HUD.

## 05/12/2026 — Diagnòstic amb icones i barres
- La previsió i les avaries actives mostren les icones del HUD i barres segmentades per a càrrega, energia i integritat. Godot headless ha validat les icones, les barres i el cas del visor esquerdat. Pendent de revisió visual en finestres petites.

## 05/12/2026 — Noms i nivell al HUD
- Les fitxes mostren el nom i la de defensa mostra el nivell de l'escut juntament amb la protecció i l'estat actiu. Godot headless ha validat els noms, el nivell i les franges alineades.

## 05/12/2026 — Barra inferior ajustada al contingut
- La barra recalcula la seva mida mínima abans de situar-se al peu de la pantalla. Godot headless ha validat que una barra sobredimensionada es compacta, amb el marge del marc i les franges alineades.

## 05/12/2026 — Canvi manual de bateria del casc
- El botó del casc accepta un recanvi amb qualsevol càrrega inferior a plena durant una expedició. Godot headless ha activat el botó al 23%, confirmat el consum d'un recanvi i separat la càrrega de la integritat.

## 05/12/2026 — Nivells a la llista d’investigació
- Les 16 files mostren el nivell investigat i el límit actual, alineats a la dreta. Godot headless ha validat el pas de 1 / 3 a 4 / 6 i el límit compartit de 6.

## 05/12/2026 — Descans sense consum a la base del bioma
- La simulació de supervivència queda aturada amb la finestra de descans oberta. Godot headless ha validat que energia, oxigen, bateria, vida, integritat i temporitzador de les avaries es mantenen durant el descans.

## 05/12/2026 — Confirmació del descans a Salut
- La fitxa de Salut es ressalta en verd després de descansar. Els avisos ajusten la mida al contingut. Godot headless ha validat el ressaltat amb energia al 100% i que un avís curt recupera la seva alçada després de mostrar-ne un de llarg.

## 05/12/2026 — So de l’ascensor
- Motor sintetitzat en bucle amb entrada i frenada suaus durant les pujades i baixades amb ascensor. Godot headless ha validat el bucle, el silenci amb els efectes desactivats i la parada. Pendent de comprovar el volum en partida.

## 05/12/2026 — Perspectiva del terra de la base exterior
- La textura del terra es projecta amb compressió vertical. Les ombres dels edificis, portals i ascensor segueixen els punts de contacte de la silueta. Les àrees clicables fan servir la mateixa geometria que els sprites.
- Godot OpenGL ha renderitzat la base a 1440 × 900. La prova del decorat ha verificat punts de contacte als nou sprites diferents de superfície i el clic de Descans.

## 05/12/2026 — Oxigen i desgast al diagnòstic
- La càrrega del dipòsit i les reserves es mostren també a superfície. El diagnòstic marca les peces amb integritat del 25% o menys, amb una barra pròpia si no tenen avaria activa. Godot headless ha validat el cas amb oxigen a l'11% i eina de mineria al 0%.

## 05/12/2026 — Organismes de Galeries glacials

- 20 plantes, 20 animals pacífics i 10 depredadors integrats al bioma glacial. La generació per llavor utilitza el repertori nou i conserva les identitats existents de la molsa, l’isòpode i la salamandra glacials.
- Els 30 animals tenen quatre fotogrames de marxa i ombres de contacte. Godot ha verificat la selecció per llavor, les cel·les i els cicles. La inspecció OpenGL ha comprovat els 50 sprites en una previsualització. Pendent de revisar les patrulles en una expedició completa.

### Prompts dels atles glacials

ImageGen integrat, amb fons transparent. Cinc atles de repòs a `assets/sprites/organismes_glacials_*.png` i tres de marxa a `assets/sprites/fauna_glacials_marxa_*.png`.

Prompt dels cinc atles de repòs, substituint `{subjects}` per la llista corresponent.

> Transparent wide landscape pixel-art sprite atlas for the original Subterra Mars 2D game, frozen subterranean Galeries glacials biome. Strict uniform grid exactly 5 columns by 2 rows, ten distinct isolated sprites, centered in their cells with 8% or more empty margin on every side, all fit inside. Read row-major order: {subjects}. Finely textured three-quarter isometric 2D game pixel art, chunky graphite outlines, glacial slate, cyan, lilac, ivory and a few subdued warm markings. Creatures face left with limbs planted and readable silhouettes. True alpha outside subjects. No text, grid, ground, frames, shadows, or extra objects.

- `flora_a` — frost fern, blue icicle bellflower, black hoarfrost lichen, silver snow reeds, coral shaped cyan ice shrub, frosted red berry bush, ice shelf fungus, blue snowdrop rosette, curled frost fiddlehead, frozen pitcher plant.
- `flora_b` — white needle grass, hollow ice bamboo, sapphire cushions of moss, violet winter orchid, ribbed brine bulbs, white feathery moss, frost-covered tiny willow, ice lily, frozen spiralling vine, transparent frost succulent.
- `fauna_a` — ice isopod, white salamander, frost crab, woolly armored cave mouse, blue fossil snail, snow beetle, white winged moth on the ground, frozen brine shrimp on feet, frosted gecko, round ice tortoise.
- `fauna_b` — pale furred burrowing animal, cyan-legged cricket, six-legged snow skink, ice millipede, long-legged snow hare alien, translucent slug, blue cave frog, tiny ivory scorpion, purple frost caterpillar, crested flightless cave bird.
- `predators` — large frosted claw beast, ice mantis, white cave panther alien, glacier crocodile alien, jagged ice-shelled crab, burrowing armored worm, long-legged frost spider, blue tusked ice stalker, broad-headed snow viper, spiny pale cave raptor.

Prompt dels atles de marxa, amb l’atles de repòs corresponent de referència.

> An animation atlas derived from the ten exact frozen Subterra Mars animal sprites in the reference image. New canvas with EXACTLY FOUR equal columns and TEN equal rows. Each row represents one of the ten source animals in original row-major order. Four consecutive left-facing isometric walk poses per animal, stationary in their cells with planted feet; crawlers contract and extend. Keep anatomy, scale, palette and species distinct and consistent across the row. Tall portrait canvas, each sprite fits within its cell with generous transparent padding. True transparent background, no text, scenery, ground shadows, lines, or extra objects.

## 05/12/2026 — Organismes dels Jardins subterranis

- 20 plantes, 20 animals pacífics i 10 depredadors integrats al bioma dels Jardins. Es conserven les identitats existents de la falguera de jardí, l’escarabat de jardí i l’aranya de les espores.
- Els 30 animals tenen quatre fotogrames de marxa i ombres de contacte. Godot valida els atles i la selecció per llavor. La làmina de referència es troba a `reports/comparativa-fauna-80.png`. Pendent de comprovar les patrulles en una expedició completa.

### Prompts dels atles dels Jardins

ImageGen integrat, amb fons transparent. Cinc atles de repòs a `assets/sprites/organismes_jardins_*.png` i tres de marxa a `assets/sprites/fauna_jardins_marxa_*.png`.

Prompt dels cinc atles de repòs, substituint `{subjects}` per la llista corresponent.

> Original Subterra Mars 2D game pixel art atlas for lush subterranean gardens on Mars. Strictly 5 equal columns by 2 equal rows, 10 isolated sprites, one per cell with generous gutters, row-major order: {subjects}. Three-quarter isometric view facing left for creatures. Fine visible pixel clusters and dark graphite outlines. Moss, jade, yellow-green and fern palette with amber, turquoise and floral purple accents; organic silhouettes distinct from frozen or crystal creatures. No ground, text, shadows, grid, extra sprites or white backdrop. Background fully transparent, alpha zero throughout the gutters.

- `flora_a` — lime arching fern, amber lantern flowers, jade shelf mushroom, teal reed fan, pink pitcher plants, curled moss fern, yellow spore columns, green lace lichen, round scarlet fruit shrub, pale root flower.
- `flora_b` — violet coral fern, orange anemone blossom, jade ground rosette, hanging blue bell flowers, golden fan fungus, green curled reed, red branching lichen, striped seed bulbs, velvet turquoise moss, orchid with fan leaves.
- `fauna_a` — green garden beetle, spotted yellow gecko, moss capped tortoise, large velvet green snail, orange garden cricket, fern tailed salamander, rose winged ground moth, moss back cave crab, striped green millipede, round burrowing mole.
- `fauna_b` — jade frog, purple shell isopod, seed carrying mouse, leaf wing walking insect, blue spotted slug, green horned beetle, copper garden skink, pale hairy caterpillar, golden cave shrimp, long eared moss hare.
- `predators` — long legged spore spider, green orchid mantis, fern plated cave raptor, black vine jaguar, thorn shelled scorpion, giant spore centipede, jade armored crocodile, red pitcher mimic quadruped, orchid viper, root claw burrowing beast.

Prompt dels atles de marxa, amb l’atles de repòs corresponent de referència.

> Using the ten exact sprites in the reference from the lush subterranean gardens of original game Subterra Mars, create a tall portrait PNG with 4 equal columns and 10 equal rows. One row per reference species, read left to right then top to bottom. Show four consecutive distinct left-facing three-quarter pixel-art walk poses for each, identical subject identity, ground baseline and scale; crawlers contract and extend. Keep every pose inside a generous transparent gutter, no shadows, floor, text or lines. Real alpha zero in all empty areas. Strict aligned grid throughout the sheet with no additional padding before or after the first or last rows.

## 05/12/2026 — Sensor i persecució dels depredadors

- Sensor a l’esquerra de la zona de joc, sobre la barra de navegació. Detecta el depredador viu més proper fins a 225 unitats, amb distància i direcció de pantalla encara que estigui en una altra sala. Els ecos no descobreixen sales.
- Els depredadors es mouen més de pressa i fan més mal. Poden esquivar alguns trets i preparar un atac fort anunciat al HUD. El projector continua exigint abast i línia de tir.
- Els depredadors alertats poden continuar la persecució per les galeries. A intervals variables, un depredador pot deixar la seva sala i patrullar una altra sala accessible. La sala de la base queda exclosa de la persecució.
- Godot headless ha validat el radar a distància, un trajecte real de generació procedural, la migració de sala, el tret, el cop fort i una sortida de patrulla. Pendent ajustar el balanç i revisar el radar visualment durant una expedició completa.

## 05/12/2026 — Radar i bateria de polsos
- El radar comparteix les dimensions de la fitxa del cadàver. El projector usa els recanvis automàticament en disparar i el taller només ofereix comprar-los. Godot headless ha validat el consum del recanvi amb un tret real.

## 05/12/2026 — Aportacions a Investigació

- S’actualitza la fitxa en obrir Investigació o seleccionar-ne la pestanya. Això evita que la pantalla conservi el bloqueig del camp després d’arribar a la base.
- Godot headless ha verificat que, en reobrir la mateixa pestanya a la base exterior, es pot aportar ferro al vestit i es descompta de la motxilla abans de tocar el magatzem. Pendent de comprovació visual en partida.

## 06/12/2026 — Descoberta dels biomes
- El selector i el catàleg mostren les zones descobertes. El Llindar i el Nucli segueixen la mateixa regla. Els avisos de descens i de límit de recerca mantenen genèrica la destinació desconeguda.

## 06/12/2026 — Fites de profunditat

- Sis recompenses acumulatives basades en el rècord històric, aplicades com a subministrament inicial de la pròxima expedició. La fita −10 dona eines per a una reparació i les expedicions noves comencen sense relíquies.
- Finestra amb targetes, icones de l’inventari, propera fita visible i avís temporal de desbloqueig.
- Godot headless ha comprovat els sis llindars d’inventari, una nova expedició repetida amb el rècord màxim, les targetes i la icona de l’avís. Pendent de comprovació visual en partida.

## 06/12/2026 — Inventari de l’expedició

- La pestanya Inventari resumeix les 16 fitxes d’equip, material de camp i edificis amb el nivell, la integritat quan correspon i els subministraments o la capacitat. Cada fitxa enllaça amb Equip i millores.
- Godot headless ha comprovat l’obertura de la pestanya, el recompte de fitxes i els enllaços de motxilla, refinadora i farmaciola.

## 06/12/2026 — Comandes del dron

- Envia obre una finestra amb la distància, l’abast, la integritat i la càrrega màxima del dron. Les comandes mostren les icones de l’inventari, quantitat, cost o existències i botons d’enviament.
- Godot headless ha comprovat els controls de subministraments i magatzem al nivell 2 i el bloqueig fora d’abast. Pendent de comprovació visual en partida.

## 06/12/2026 — Eines avariades i trànsit per galeries

- Mineria i escaneig comproven l’estat en iniciar i durant l’acció. Una eina al 0% requereix reparació.
- Els llums de galeria s’instal·len mentre l’explorador camina. Si la ruta s’interromp a la galeria, l’explorador busca el retorn a una sala. Després d’un despreniment, ho fa un cop retirades les pedres, prioritzant la sala d’origen.
- La fitxa del dron mostra Acosta’t fora d’abast i Envia a l’abast. El recorregut d’aproximació s’atura dins d’una sala.
- Godot headless ha validat el codi. Pendent de comprovar les transicions en partida.

## 06/12/2026 — Pantalla inicial

- La portada de SUBTERRA: MARS apareix abans de carregar l’expedició. Dona accés a la partida, els perfils, les opcions i la sortida. Reutilitza el terreny marcià, el marc de la interfície i la llista musical.
- La portada reprodueix música al volum configurat. En entrar al joc es torna a aplicar la preferència de música de partida.
- Godot headless ha comprovat la seqüència de portada, opcions, perfils i entrada a la base amb un desament de prova aïllat. Pendent de comprovar l’aspecte i el so en una finestra.

## 06/12/2026 — Estrats, minimapa i radar

- El panell d’estrats creix amb les files visibles. El minimapa té un marc propi i el radar queda entre el minimapa i la barra de navegació.
- Godot headless ha comprovat que els tres blocs conserven l’ordre i el marge amb pocs estrats i amb la llista plena.

## 06/12/2026 — Portada il·lustrada i càrrega del dron

- Portada generada amb ImageGen integrat i importada a assets/ui/portada_subterra_mars.png. El menú se situa sota el logotip i el joc queda ocult durant la presentació.
- Indicacions per a ImageGen: portada horitzontal 16:9 en pixel art de ciència-ficció. Logotip industrial «SUBTERRA: MARS» a l’esquerra i espai fosc sense text a sota per al menú. A la dreta, un astronauta amb llum cian, eina de mineria i dron sobre una secció de Mart amb la base, roca oxidada, cristalls violetes, gel, falgueres lluminoses i una relíquia. Sense controls ni text addicional.
- El dron permet seleccionar diverses referències per vol amb un botó per a cada tipus de comanda. La càrrega, el cost i l’espai de la motxilla es validen plegats abans de sortir i abans del lliurament.
- Godot headless ha comprovat la seqüència d’entrada i els límits compartits de les seleccions en ambdues comandes. Pendent de comprovar la presentació en una finestra.
