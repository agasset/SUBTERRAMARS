SUBTERRA: MARS — V49 PROTOTIP DE GENERACIÓ ESCALONADA AMB GALERIES PNG

ORIGEN: requereix una instal·lació del projecte que ja inclogui els assets de V48.

CANVIS:
- El generador del bioma oxidat intenta fer créixer el mapa així:
  sala inicial -> galeria PNG -> sala següent -> repetir.
- Les 10 imatges de les galeries de V41 es tracten com a peces indivisibles:
  posició, rotació i escala uniforme, no pas franges de terra creades per codi.
- Cada connexió comparteix punts del recorregut, boques i identificadors.
- La geometria del terra de V48 segueix controlant moviment i posició d'objectes.
- La vista de mapa aplica la mateixa projecció de les sales il·lustrades.
- Si no es pot construir un nivell complet de 20 coves, el codi recau
  expressament en el generador V48 i escriu un avís al depurador.

LIMITACIONS VERIFICADES / PENDENTS:
- Les boques dels PNG no tenen metadades exactes d'origen. Els 30 sockets de
  sala i els 10 de galeria es basen en coordenades encara aproximades.
- El recorregut transitable de galeria s'aproxima amb una línia central,
  no s'ha creat una màscara de sòl manual de cada PNG.
- El projecte NO s'ha executat a Godot en aquest entorn.
- En partides desades amb V48 pot mantenir-se el món antic: cal fer partida nova.
- Les boques sobrants dels sprites encara no tenen variant tapada/col·lapsada.
- No es promet connectivitat perfecta ni que cap peça intersequi altres
  elements tridimensionals de l'art, fins al calibratge visual de sockets.

INSTAL·LACIÓ DEL PATCH:
- Fes una còpia de seguretat.
- Extreu el zip petit dins de Projectes, fusionant la carpeta SubterraMars.
- Substitueix els scripts i el JSON.
- Inicia una PARTIDA NOVA per regenerar el mapa; revisa la consola de Godot.

Aquest lliurament és un prototip funcional de la nova arquitectura, no una
validació final de totes les connexions.
