# Contracte gràfic dels biomes — V4

Instal·lació única sobre CODI(4) + CANVIS_ACUMULATS V3. Aquest ZIP conté els fitxers modificats, no tot el joc.
Si Codex ja ha canviat algun dels scripts indicats a `biome_art_v4_report.json`, no els sobreescriguis: integra el diff `biome_art_v4_existing_scripts.patch` i copia el nou `scripts/biome_art.gd` i la carpeta `assets/biomes/`. El diff només conté canvis en scripts existents. Fes còpia de seguretat abans del desplegament i prova els vuit biomes en Godot.

## Rutes definitives

`assets/biomes/<biome>/objects/001.png` fins `205.png` (205 és la base única).
`assets/biomes/<biome>/textures/{terra,paret,coberta}_{01,02,03}.png` (9 textures de 512×512).

Noms de carpeta exactes: oxidized, crystalline, glacial, gardens, geothermal, biological, threshold, core.
El perfil numèric identifica el bioma, no la profunditat efectiva: no s'altera l'ordre de la campanya.

IDs: consulta `biome_art_master_205.csv`. Els sprites normals tenen alfa real; les textures són quadrades i contínues. Les boques 139–144 són vistes posteriors, 145–156 obertes. No canviïs l'orientació ni el significat de l'ID. Els 193–204 són formacions especials; 205 és la base. Cap 206 al nou catàleg.

## Flux de treball futur

Els ZIP gràfics només contindran PNG a les rutes anteriors. No inclouran scripts, project.godot, escenes, ni dades de partida. Descomprimeix a l'arrel del projecte i reinicia Godot perquè importi els PNG. La memòria cau del carregador es reinicia amb el joc. Si exportes amb una selecció de recursos en lloc de tots els recursos del projecte, inclou explícitament els PNG dinàmics de `assets/biomes/`. Els biomes incomplets mantenen els carregadors antics de reserva; les boques naturals i cobertes de campanya noves s'activen amb els seus conjunts complets. La geometria, la lògica procedural, els IDs de bioma, la rotació de boques i les col·lisions no s'han reescrit. La mida i el punt de suport de bases amb PNG independent utilitzen les regles dels PNG, no les de l'atles.

## Neteja i QA

No s'esborra cap recurs antic: alguns encara són preloads, atles, rutes de reserva o dependències dels editors. No eliminar fins haver validat els vuit biomes i retirat aquestes dependències. El nou catàleg mostra 205 objectes i 9 textures; els que encara no existeixen es marquen pendents. No es creen imatges inventades per omplir-los.

S'han copiat els PNG reals dels tres biomes sense regenerar-los. La boca glacial 145 i el canvi independent d'escala visible V5 d'Oxidades mantenen la situació de V3. La verificació d'integritat i rutes és estàtica, no substitueix una prova en Godot. Revisa especialment les boques, l'encaix de cobertes, base/clic i rendiment. Els PNG nous no han estat revalidats artísticament ni s'ha verificat que les textures siguin seamless. Els recursos fora del contracte (fauna, flora, llums, atles compartits, variants especialitzades de codi) es mantenen.
