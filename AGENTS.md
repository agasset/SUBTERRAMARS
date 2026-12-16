# SUBTERRA: MARS — Instruccions per a Codex

Actualitzat: 16 de desembre de 2026 · Punt de continuació: OXIDAT_153 · Godot 4.8.

## ESTAT ACTUAL PRIORITARI — 16/12/2026

- Versió local OXIDAT_153 confirmada visualment.
- Projecte recuperat després del formatatge de Windows.
- Godot 4.8 instal·lat i projecte executat correctament.
- Generació procedural 3D, textures, il·luminació, boira i HUD operatius.
- Recursos del bioma Fractures geotèrmiques recuperats.
- Tasca artística pendent: continuar les boques de les galeries geotèrmiques.
- Les referències al PATCH 118 són històriques.
- No aplicar patches antics sobre la versió 153.
- Inspeccionar sempre el codi local abans de modificar-lo.
- Mantenir la generació procedural dinàmica.
- Pendent validar la reutilització del cau DISK HIT.

## 1. Missió i manera de treballar

Ets l'agent de desenvolupament de SUBTERRA: MARS, projecte Godot/GDScript. Treballa directament sobre la carpeta local del joc, on hi ha `project.godot`. Respon a Albert en català. Inspecciona els fitxers reals abans de modificar-los. El repositori local preval sobre les notes històriques d'aquest document.

- Implementa els canvis aprovats, no et limitis a proposar-los. Fes modificacions petites, reversibles i verificables.
- Revisa l'estat de Git si existeix; conserva els canvis de l'usuari. No facis resets destructius ni commits sense autorització.
- No cal generar ZIP si pots editar directament el projecte. Si es demana un ZIP, inclou només fitxers nous/modificats amb la carpeta arrel `SubterraMars/` i els paths complets.
- Incrementa l'indicador groc OXIDAT_N en cada nova iteració de prova. No confonguis la versió visual amb la versió del cau.
- Executa les comprovacions de Godot disponibles i informa dels errors, fitxers modificats, decisions i proves que no hagis pogut executar. No afirmis que una prova visual ha passat si no l'has fet.

## 2. Identitat del joc i restriccions de disseny

Roguelite d'exploració de coves marcianes. Un explorador i robots, recerca de flora/fauna/minerals, oxigen, bateria, eines i retorn a la base amb progrés persistent. Mapa continu de coves i galeries, amb zoom i navegació; no crear escenes independents prefabricades per a cada sala. Generació procedural determinista a partir de la llavor: forma, sales, galeries, boques, decoració i espècies.

- 20 estrats màxim: sis biomes de tres estrats (1–18); 19 i 20 especials amb identitat pròpia però generació procedural.
- Aproximadament 20–40 sales per estrat; connexions parcials, diverses sortides descendents i retorn quan hi ha ruta.
- Expedicions de 30–60 minuts amb desament, material perdut recuperable, millores permanents i catàleg persistent. Escaneigs i recerca progressiva.
- Estètica pixel art, HUD i recursos gràfics existents. No generar noves imatges ni substituir l'art original sense petició explícita.
- La vista general i la del casc són representacions del mateix món, no partides o generadors diferents. Conservar les mecàniques existents.

## 3. Objectiu gràfic prioritari

**3D per modelar la forma; art i il·luminació originals per conservar la identitat visual.** El mode normal és la referència de qualitat i s'ha de mantenir intacte. La migració a 3D serveix per modelar millor parets, gruixos, voltes, galeries i boques, no per reinventar la llum o les textures.

Les captures comparatives de les sales 02, 04, 12, 15 i 17 han mostrat que el model original presenta una volta rocosa envoltant, parets amb volum i materials diferenciats, terra menys vermellós i menys granulat, boques amb blocs i profunditat, fanals amb llum difusa sobre terra i parets, i llum càlida de les boques que arriba a l'interior. El 3D ha tendit a mostrar parets verticals, estries repetitives, tubs i llums cremades o imperceptibles. No tornar a iterar a cegues sobre intensitats.

## 4. Punt de partida verificable: PATCH 118

Els ZIP disponibles a la conversa s'han inspeccionat, però no s'ha comprovat la carpeta Windows ni executat Godot. Confirma quina versió està aplicada abans d'editar. El 118 és l'últim lliurament conegut, encara pendent de validació visual. No pressuposis que està instal·lat o aprovat.

Fitxers del 118:
- `scripts/campaign_3d_preview.gd`
- `scripts/campaign_classic_floor.gdshader`

Dependències de versions anteriors que s'han de conservar:
- `scripts/main.gd` (117; conté el renderitzador normal i la integració del 3D).
- `scripts/campaign_3d_fog.gdshader` i `shaders/cave_lighting.gdshader` (115).
- `scripts/campaign_sprite_light.gdshader` (iteracions anteriors; comprovar ús real).
- `scripts/biome_art.gd` (`BIOME_ART`).

Els ZIP són incrementals; el 118 no és el projecte complet ni substitueix els patches previs. Si el repositori ja és més nou, no sobreescriguis els seus fitxers amb aquests ZIP.

### Què fa realment el 118

En `campaign_3d_preview.gd`, `_surface_texture()` recupera el terra via `_get_cave_room_floor_texture(id)`; `_apply_materials()` aplica `_oxide41_pixel_floor()` i calcula l'escala a partir de `_floor_material_uv()`. `_classic_floor_map()` mostra el tint `_oxide29_floor_tint()` en una quadrícula i el converteix en una textura interpolada. `_sync_classic_floor()` aplica un tint dependent de la sala ocupada. El shader específic només s'activa per a terres de sales del bioma oxidat, en vista general, sense diagnòstic ni casc. És una adaptació, no una garantia d'equivalència exacta; cal comprovar UV, colors, espai de coordenades i il·luminació.

La selecció actual de parets `_room_wall_texture()` usa una variant determinista de `BIOME_ART.material_texture(profile,"paret",variant)`. Encara no diferencia completament interior, exterior i sostre: no donar aquesta feina per acabada.

### Històric rellevant

- 53–57: prebake de sales, revelació progressiva, cau persistent d'art. El rendiment va millorar i l'usuari va confirmar el cau.
- 59–76: molts experiments d'unions i màscares; no reintroduir forats, franges negres ni roques flotants.
- 77–80: laboratoris 3D de galeria, sala i dues sales connectades; geometria compartida a les boques.
- 81–98: integració progressiva al joc, càmera del casc, moviment i boira; correccions d'unions i cau.
- 99–100: decoració original recuperada, definició millorada.
- 101–114: nombrosos intents de llum 3D sense igualar l'original; no repetir aquest camí. 108–110 van modificar el volum/tancament de les parets.
- 115: recuperació del dibuix de boques originals i capa d'il·luminació normal; separació de boira i llum.
- 116: recuperació de `_draw_portal_floor_shadows()` en el 3D general.
- 117: F6 alterna llum de boques 65%, 100% i aspecte 115; el terra encara no coincidia amb l'original.
- 118: recuperació del tractament original del terra; pendent de prova.

## 5. Primera tasca a Codex (següent iteració 119, si cal)

1. Localitza `project.godot`, comprova l'estat de Git i confirma OXIDAT_118 o versió real. Llegeix els documents mestres locals si existeixen.
2. Revisa el flux complet de dibuix del terra normal a `main.gd`: `_get_cave_room_floor_texture`, `_oxide41_pixel_floor`, `_oxide29_floor_tint`, `_floor_material_uv`, composició, filtres, tint de sala, llum i ordre de dibuix. Compara amb `campaign_classic_floor.gdshader` i `_apply_materials()` del 118. Busca diferències concretes; no ajustis colors per intuïció.
3. Valida el terra a la mateixa sala, llavor, zoom, descobriment i estat de fanals amb F9. Si hi ha discrepància, reutilitza el càlcul original de manera compartida i corregeix únicament el terra. Conserva la llum original de les boques i els fanals. Si l'usuari aprova el 118 sense canvis, passa a la tasca següent.
4. Només després de validar el terra, estudia el material original de paret interior, roca exterior i sostre i com es composen. Aplica'ls a superfícies 3D diferenciades. Reutilitza assets, variants i escala; no generis textures noves.
5. Quan els materials i la llum estiguin validats, treballa la volta superior real, el volum rocós i la forma de les boques. Protegeix els anells de connexió i els punts de navegació. Mantén retall frontal progressiu perquè el jugador i els objectes siguin visibles. No alteris la forma del casc sense motiu.

## 6. Il·luminació i objectes

Funcions originals localitzades a `main.gd`: `_draw_cave_lighting()`, `_draw_portal_floor_shadows(data, anchor, cave_id, strength)`, i les regles de fanals/boques `_room_lamp_locations`, `_room_lamp_delivered`, `_room_drone_light_ramp`, `_mouth_light_is_known`. Inspecciona les implementacions reals i els shaders abans de tocar-les.

- La llum de les boques ha de ser la del mode normal: càlida, difusa, amb abast suficient, sense cremar ni esborrar textura. La llum de les boques tancades/no descobertes ha de seguir les regles originals.
- Els fanals il·luminen terra, parets i objectes amb caiguda progressiva; evita cercles artificials. No aplicar doble il·luminació de shader i llums 3D.
- Els objectes no han de semblar autoil·luminats. Astronauta, robots, flora, fauna i decoració han de rebre llum segons posició, amb excepcions emissives justificades. Ombres de contacte pendents de validar/implementar globalment.
- Conserva sprites i posicions/escales originals. No converteixis tot el catàleg en models 3D com a requisit previ.
- Separa llum i boira. La boira no ha d'ocultar parets ja revelades. Mantén revelació progressiva i comportament dels drons.

## 7. Geometria, cau i rendiment

La geometria ha de continuar generant-se proceduralment amb llavor. Els anells de les boques comparteixen els extrems de les galeries: no desplaçar-los independentment. A `campaign_3d_preview.gd` revisa `sockets`, `mouth_rings`, `_rock_vertex()` i `_join_rings()` abans de modificar malles.

El 118 conserva `CACHE_VERSION = 110` i `CACHE_DIR = "user://subterra_mesh_cache/v110"`, amb RAM_CACHE_LIMIT 4. La clau incorpora llavor, estrat, geometria, mode casc i retall. No invalidar el cau per canvis de textura, llum, decoració o estat de descoberta. Només incrementar versió del cau quan canviï la geometria o el format incompatible. Preserva el cau d'art 2D (`user://subterra_art_cache/`, confirmar ruta real). Verifica primera generació, segona càrrega DISK HIT i recuperació de partida. No introduir pics grans quan es revela boira.

## 8. Controls i regressions

Controls coneguts (verificar al codi local): F9 original/3D, F11 general/casc, F6 perfils de prova, F7 boira 3D, J/K retall, T materials diagnòstics, F10 llegenda. Casc: WASD, ratolí per orientar, Esc allibera cursor, clic captura. No mostrar el sprite de l'astronauta al centre del visor. Evitar parets negres i comprovar que es pot entrar i sortir de galeries amb tecles.

Abans de donar una iteració per acabada:
- Godot: validar parseig de GDScript i shaders, executar si l'entorn ho permet, revisar errors de consola.
- Comparar normal/3D a igual zoom i estat; comprovar base (sala 15) i sales petites/grans amb diferents orientacions de boques.
- Verificar que la decoració, HUD, escaneig, navegació, desament i mode normal no han patit regressions.
- Comprovar cau, rendiment, boira i casc. Distingir verificació estàtica de prova real.

No cal que l'usuari repeteixi les decisions d'aquest document. El següent pas és inspeccionar el projecte local i verificar el 118, abans de tornar a modificar il·luminació o geometria.
