# SUBTERRA: MARS · Traspàs al xat · OXIDAT_792

## Missatge per enganxar al xat

Soc l’Albert. Continuem el desenvolupament de SUBTERRA: MARS en català. Llegeix aquest traspàs, AGENTS.md i el codi adjunt. Treballa sobre la versió més recent que et passi. Conserva els meus canvis, la generació procedural, l’art i les mecàniques. No substitueixis dibuixos ni canviïs la vista del casc sense que t’ho demani. Quan digui «segueix», reprèn la feina pendent, comprova-la i dona’m comparatives de la vista general amb les mateixes condicions. Si no pots executar Godot, indica què has revisat i com ho podem provar. Si només tens els ZIP, torna’m els fitxers modificats amb les rutes completes sota SubterraMars/. No inventis els fitxers ni els resultats que no puguis veure.

## Estat i prioritats

- Projecte local Windows a C:\projectes\SubterraMars, Godot 4.8 estable, projecte a project.godot. Repositori https://github.com/agasset/SUBTERRAMARS, branca main. Les versions 118, 153 i 579 són històriques. El número groc és visual i no és la clau del cau.
- Campanya de 20 estrats, sis astronautes i vuit biomes. Progressió de perfil, fauna, flora, minerals, equip, bases i ascensors, mecàniques pròpies, 20 relíquies, altar del Nucli i final secret. No cal tornar a dissenyar aquests sistemes per revisar les boques.
- La prioritat és la vista general 3D. Volem portals integrats a la paret amb terra continu, escala i llum coherents i sense tapar objectes propers. La boca queda fixa. L’astronauta s’oculta sota l’arc i reapareix a l’altre costat en tots dos sentits. El filtre de Nadal va ser una prova i no està activat.
- L’art d’Oxidades serveix de referència funcional. Cada bioma té materials i detalls propis. Les bases i ascensors són terrestres afectats pel medi. Les boques posteriors les forma la geometria. Les laterals utilitzen les variants pintades i el retall de paret.
- Exemple d’Albert per reproduir l’encaix de les laterals a Glacials amb la llavor 134027, sala 20, zoom 5,4. La prova tests/glacials_sala20_789.gd depèn d’un desament de prova local dins de tmp. No es distribueix amb els paquets. Usa les captures de referència si no hi ha el desament.

## Com reprendre la feina

1. Comprova la versió de scripts/campaign_3d_preview.gd i la situació de Git. Revisa primer les incidències i els resultats al final d’aquest document.
2. A scripts/main.gd mira _prepare_pixel_mouths, _v220_draw_natural_gallery_mouth, _arch_visibility, _draw_isometric_explorer, _arrival_point i _gallery_path_from. El dibuix de cada boca i la ruta física comparteixen el mateix llindar. No moguis les connexions per corregir un problema de perspectiva.
3. A scripts/campaign_3d_preview.gd mira room_mouths, _apply_materials, _sync_gallery_cutaway i el retall dels objectes. A scripts/campaign_3d_fog.gdshader mira side_throats, passage i gallery_lane. No invalidis el cau per un canvi només visual. Els perfils i els noms dels recursos són a scripts/biome_art.gd i scripts/main.gd.
4. Captures locals de la llavor 134028 a docs/boques_790/index.html. Hi ha 1.080 boques, 566 laterals. A docs/boques_785/index.html hi ha la travessa anterior. A docs/boques_791/index.html hi ha les noves comparatives. Les galeries de captures grans es comparteixen a part.
5. Per a una travessa contínua executa tests/boques_785.gd amb un APPDATA aïllat dins de tmp i una llavor explícita. Exemple en PowerShell des de l’arrel del projecte.

```powershell
$env:APPDATA="$PWD\tmp\revisio_134029"
$env:LOCALAPPDATA=$env:APPDATA
& "C:\projectes\CREAR VIDEOJOCS\Godot_v4.8-stable_win64_console.exe" --path . --windowed --resolution 1280x800 --audio-driver Dummy --script tests/boques_785.gd --quit-after 60000 -- vistafinal 134029
```

Canvia també la carpeta de prova per a cada llavor. Quan estiguin acabades les dues llavors, executa `node tests/boques_791.cjs` per validar els recorreguts i regenerar l’índex dades.js. Obre docs/boques_791/resum.html per comparar els dos recorreguts costat per costat o index.html per veure cada boca. La prova escriu a docs/boques_791/LLAVOR/. Desa els resultats previs abans de repetir la mateixa llavor. Valida els dos sentits, els extrems, les distàncies i els missatges CHECK, MISSING, SUIT, RETRY, RETURN i FAIL. La prova recorre les galeries amb el motor del joc, canvia d’estrat des del controlador de proves, revela el mapa, reposa recursos i inhibeix els despreniments. No és una prova de supervivència.

## Què adjuntar

Comença amb **00_Inici.bat**. Aquest ZIP inclou les miniatures de les dues llavors, un resum HTML, el codi i els dos registres de travesses. Els BAT 04 a 11 són els vuit biomes, 12 són les proves, 13 les comparatives i 14 el joc amb els recursos. Trobaràs la llista completa a PASSAR_AL_XAT/LLEGEIX-ME.md.

Obre la carpeta PASSAR_AL_XAT i fes doble clic al BAT corresponent. Els arxius es desen en una carpeta nova dins de tmp/Per_al_xat. Cap BAT puja res a Internet. Adjunta primer aquest MD i el ZIP de codi. Després adjunta només el bioma o les captures necessàries. Si hi ha més d’una part, cada ZIP és independent i es pot extreure a la mateixa carpeta. L’índex indica en quina part és cada fitxer.

| Bioma | Perfil intern | Carpeta |
|---|---:|---|
| Oxidades | 1 | oxidized |
| Jardins | 10 | gardens |
| Glacials | 7 | glacial |
| Cristal·lines | 4 | crystalline |
| Geotèrmiques | 13 | geothermal |
| Biològiques | 16 | biological |
| Llindar | 19 | threshold |
| Nucli | 20 | core |

L’ordre dels sis primers biomes pot canviar amb la llavor. No dedueixis el perfil només de la profunditat. Els ZIP per bioma complementen el codi i els recursos compartits. Per obrir tot el joc cal el codi, tots els recursos i deixar que Godot els importi. No passis .git, .godot, credencials, partides personals ni perfils locals.

## Punt de continuació

El commit 792a6de ja és a origin/main. S’ha corregit el canvi prematur de sala quan una galeria frega un extrem del contorn abans de passar per la boca. Cas reproduït i comprovat als dos sentits a la llavor 134030, estrat −2, galeria 12 entre les sales 15 i 20.

Les dues llavors 134029 i 134030 han completat els 20 estrats dels vuit biomes, amb 540 galeries per llavor en tots dos sentits. Les passades gràfiques finals sumen 4.320 passos de boca sense retorn involuntari ni reintent. La llavor 134029 es va capturar amb OXIDAT_791 i la 134030 amb OXIDAT_792. Totes dues s’han verificat també sense imatge amb OXIDAT_792. S’han revisat mostres visuals dels 40 estrats generats. Els informes antics complets es conserven localment.

Si l’Albert diu «segueix», proposo contrastar les boques en una expedició amb boira, recursos, enemics i despreniments normals.
