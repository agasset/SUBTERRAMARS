# Traspàs de treball: adaptació visual dels biomes

Actualitzat l’1 de desembre de 2026 per continuar en un altre xat.

## Com reprendre

Abans de tocar codi o assets, llegir `AGENTS.md` i després `docs/SUBTERRA_DOCUMENT_MESTRE.md`, `docs/GUIA_VISUAL.md`, `docs/PLA_IMPLEMENTACIO.md`, `docs/ARQUITECTURA_PROCEDURAL.md` i `docs/ESTAT_PROJECTE.md`. Aquest fitxer resumeix només la feina dels biomes; si hi ha diferències, prevalen les instruccions de `AGENTS.md` i les decisions més recents d’Albert a la guia i l’estat del projecte.

Comunicar-se en català. L’objectiu actiu és adaptar i reemplaçar l’art comú dels biomes a partir de Coves Oxidades. Treballar de forma continuada i no interrompre amb qüestionaris sobre decisions de detall.

## Direcció visual aprovada

- Coves Oxidades és la referència de composició, siluetes, escala, píxel i detall per als altres biomes.
- Cada equivalent conserva el llenç i la transparència, la silueta, el peu/ancoratge i els detalls identificadors de la font. Canvien els materials i la paleta per comunicar el bioma.
- Els nous equivalents **reemplaçen** els conjunts comuns antics del bioma; no s’han d’afegir com una segona biblioteca paral·lela. Retirar els assets antics dels selectors de joc/catàleg quan l’equivalent estigui aprovat i connectat.
- Conservar els objectes que Albert ha definit com a exclusius d’un bioma i les seves fites/landmarks propis. No recolorir ni reutilitzar landmarks d’Oxidades com a landmarks d’un altre bioma. Les llums compartides no són objectes exclusius.
- L’estructura procedural de sala i galeria segueix les mateixes dades i regles d’Oxidades: terra, contorn i paret, boques, galeries, transicions, roques petites del perímetre, llums i ordre d’oclusió. El color pot variar; no es pot dibuixar una galeria per damunt d’una paret ni deixar que perdi la seva funció d’oclusió.
- Les peces han de tenir alfa real. No incrustar fons blancs, negres ni el patró de quadres de transparència; netejar vores/alfa residuals sense retallar la silueta.

## Aprovació d’imatges

Albert va demanar explícitament revisar lots de deu en deu i aprovar-los abans d’integrar-los. Ha aprovat molts lots i ha anat indicant «aprovat/acceptat, seguim»; les tandes concretes consten a `docs/ESTAT_PROJECTE.md` i en algunes previsualitzacions de `docs/referencies/`.

Per a cada lot nou o encara no aprovat:

1. Partir de les fonts Oxidades corresponents a les entrades actives del catàleg.
2. Generar-ne fins a deu equivalents per al bioma en curs.
3. Preparar una comparativa llegible amb font i resultat, mostrar-la a Albert i esperar l’aprovació.
4. Només després de l’aprovació, copiar les versions finals al directori actiu, connectar els camins runtime i el catàleg i retirar el reemplaçat antic.
5. Registrar família, variants, exclusions, ubicació i verificació a `docs/ESTAT_PROJECTE.md`.

No tractar una imatge candidata ni un lot no mostrat com a aprovat. Si Albert aprova expressament un lot, no tornar a demanar aprovació pel mateix contingut.

## Profunditats i identitats

| Profunditat | Bioma | Direcció |
|---|---|---|
| 1–3 | Coves Oxidades | Referència visual/base. |
| 4–6 | Cristal·lines | Roca mineral i estratificada, quars blanc/cian visible, facetes integrades; no violeta dominant. |
| 7–9 | Glacial | Pissarra blau-gris mat, ombres fredes i gebre/reflexos de gel discrets; no ha de semblar Cristal·lines. |
| 10–12 | Jardins | Paleta i materials orgànics propis; preservar les formes Oxidades quan siguin equivalents comuns. |
| 13–15 | Geotèrmic | Paleta de roca calenta/mineral pròpia, sense confondre-la amb la paleta base oxidada. |
| 16–18 | Biològic | Materials i accents del bioma; preservar formes equivalents i separar les peces exclusives. |
| 19 | Llindar | Bioma/estrat especial; identitat pròpia. |
| 20 | Nucli | Bioma/estrat especial; identitat pròpia. |

Els trets exactes dels biomes no confirmats continuen provisionals: comprovar el mestre i les decisions posteriors abans de fixar més lore o paletes.

## Estat actual

### Cristal·lines

- És el primer reemplaçament extens basat en Oxidades. Els equivalents individuals actius són a `assets/sprites/crystalline_mirror_v2/`; el generador és `tools/generate_crystalline_mirror_art.gd`, amb mapatge a `scripts/crystalline_mirror_art.gd`.
- Les fonts de minerals, llums compartides, landmarks d’Oxidades i espècies/peces exclusives no es converteixen automàticament. La fita pròpia cristal·lina i exclusives es conserven.
- Albert va aprovar lots successius i va corregir la direcció: pedra blau-gris estratificada i quars blanc/cian. Les fosses ambientals (ambient variants) van ser rebutjades; no les assignar ni tornar a mostrar. Les fosses de sala provenen de les variants HD aprovades.
- L’historial de `docs/ESTAT_PROJECTE.md` conté auditories amb recomptes diferents perquè el catàleg i els assets han crescut. No fer servir un recompte antic com a font de veritat: recalcular `biome_object_library.gd` i comparar-lo amb els fitxers actuals abans de dir que falta o sobra res.

### Glacial

- El directori `assets/sprites/glacial_mirror_v1/` conté l’adaptació blau-gris de les fonts Oxidades; el mapatge runtime/catàleg és a `scripts/glacial_mirror_art.gd` i `scripts/biome_object_library.gd`.
- Estan registrats com a aprovats els lots ambientals de gemmes, fosses i espigues. Les fosses ambientals rebutjades no es col·loquen; mantenir les fosses HD de sala si el selector les necessita.
- Albert va remarcar que les primeres captures de Glacial encara no seguien Oxidades en galeries/boques i que el terra i les pedres petites del voltant també necessiten les formes Oxidades amb el pigment del bioma.
- Canvis locals més recents, encara sense prova visual en joc: `scripts/main.gd` reusa la textura de terra d’Oxidades tenyida a blau pissarra, il·lustracions Oxidades adaptades per a les boques, parets laterals de galeria amb geometria compartida i paleta freda, i `scripts/cave_rubble.gd` aplica tinta glacial a la runa sense perdre alfa. S’ha corregit també la sintaxi de tres diccionaris de textures.
- **Pendent urgent:** obrir el projecte a Godot, reimportar si cal, revisar una sala Glacial completa amb galeries/boques i parets posteriors/frontals, comprovar que les pedres petites tinguin el color fred esperat i arreglar qualsevol superposició. L’última captura enviada per Albert és Glacial (no Cristal·lines). No afirmar que aquesta correcció visual està validada fins a veure-la dins del joc.

### Biomes per començar després de validar Glacial

Jardins, Geotèrmic, Biològic, Llindar i Nucli encara requereixen auditoria i reemplaçament sistemàtic contra el catàleg Oxidat aprovat. No assumir que tenir un directori amb imatges antigues vol dir que el joc ja utilitza equivalents nous.

`tools/generate_biome_mirror_batch.py` crea previsualitzacions de candidatures en blocs (`assets/sprites/biome_mirror_candidates_v1/<bioma>/.../review_10.png`). El seu propi comentari indica que són **només candidats de revisió** i que no es connecten a runtime. La paleta actual d’aquest generador és un punt de partida tècnic, no una aprovació artística. En particular, no integrar a cegues les paletes provisionals de Jardins, Geotèrmic, Biològic, Llindar o Nucli.

## Fitxers i eines útils

- `scripts/biome_object_library.gd`: inventari del catàleg per perfil/bioma; compara fonts, equivalències i peces exclusives.
- `scripts/approved_environment_art.gd`: registre de sprites Oxidats aprovats/precarregats.
- `scripts/crystalline_mirror_art.gd`, `scripts/glacial_mirror_art.gd`: resolució de les imatges equivalents.
- `tools/generate_crystalline_mirror_art.gd`: conversió individual cristal·lina i facetes.
- `tools/generate_biome_mirror_batch.py`: fulls candidats de lots, no fa instal·lació runtime.
- `scripts/cave_visual_style.gd`, `scripts/cave_rubble.gd`, i les funcions corresponents de `scripts/main.gd`: paletes i render de sòl, parets, boques i runa procedural.
- `docs/GUIA_VISUAL.md`: decisions visuals aprovades per bioma.
- `docs/ESTAT_PROJECTE.md`: cronologia de canvis, lot aprovat i verificació real.

## Verificació i següents passos

1. Recompte real de catàleg/fonts per bioma i llista de contraparts absents, excloent només duplicats, fites i exclusives acordades.
2. Validar visualment Glacial en una sala de campanya, no només una pantalla de catàleg.
3. Si Glacial funciona, preparar el següent lot de deu del bioma pendent i ensenyar-lo abans d’integrar-lo.
4. Després de cada integració, verificar alfa, dimensions/ancoratge i camins d’ús runtime/catàleg; executar les comprovacions de Godot només quan l’executable estigui disponible.
5. Registrar sempre què s’ha implementat, què s’ha verificat de debò i què queda pendent a `docs/ESTAT_PROJECTE.md`.

L’última revisió d’aquesta sessió: `git diff --check` correcte. Godot no s’ha pogut localitzar al PATH; no s’ha fet reimportació ni comprovació gràfica interactiva dels últims canvis de Glacial.
