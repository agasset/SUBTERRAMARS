# Com passar SUBTERRA: MARS al xat

1. Obre **00_Inici.bat** amb doble clic.
2. En acabar, obre la carpeta indicada a la finestra, dins de `tmp\Per_al_xat`. Cada execució crea una carpeta pròpia. La data i l’hora formen part del nom.
3. Adjunta **TRASPAS_CHAT.md** i **SubterraMars_Inici_01.zip** a la conversa. Si prefereixes enganxar text, copia el primer apartat del MD.
4. Si el xat necessita més material, selecciona un altre BAT segons la taula. Només cal adjuntar les parts que contenen els fitxers demanats. Consulta INDEX.tsv amb un editor de text o un full de càlcul.

| BAT | Contingut |
|---|---|
| 00_Inici | Codi, escenes, shaders, proves de les boques i 240 miniatures amb una comparativa HTML |
| 01_Codi | project.godot, scripts, scenes i shaders |
| 02_Recursos | Tots els recursos dels vuit biomes i els compartits |
| 03_Compartits | Recursos sense assignació específica, inclosos elements comuns de la interfície i de so |
| 04 a 11 | Un bioma per BAT. Inclou el directori del bioma, sprites identificats pel nom i bases i ascensors segons el perfil. Alguns recursos utilitzats per diversos biomes són al paquet compartit o a Oxidades. |
| 12_Proves | Proves automatitzades del projecte |
| 13_Boques | Comparatives de les boques disponibles en aquest ordinador, amb índex HTML i captures |
| 14_Projecte | Codi i recursos necessaris per obrir el joc amb Godot 4.8. No inclou proves, captures històriques ni desaments. |

Espera que Godot acabi les captures abans de generar 00_Inici o 13_Boques. Si el procés falla, ignora la carpeta sense INDEX.tsv i els fitxers .partial. Els noms segueixen el format SubterraMars_Bloc_01.zip. Els paquets de fins a 40 MiB són ZIP independents. Per reconstruir el joc, extreu **totes** les parts de 14_Projecte en una carpeta buida. Es crearà la carpeta SubterraMars amb project.godot a l’arrel. Obre el projecte amb Godot i espera que importi els recursos.

No cal executar els BAT com a administrador. Cada BAT utilitza Windows PowerShell amb política RemoteSigned només per al procés local. No modifica la política del sistema ni envia dades a Internet. Per canviar el límit, des d’aquesta carpeta pots executar `powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Exporta.ps1 -Bloc Glacials -MiB 20`. El valor és un límit de preparació dels lots. Si un sol fitxer el supera, cal augmentar-lo.

No s’hi inclouen les carpetes .godot, .git, tmp ni els perfils del jugador. S’ometen els dos ZIP històrics dins dels recursos. La mida final pot ser considerable. Per continuar una conversa normal, comença per **00_Inici**.
