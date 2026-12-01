# Guia visual per al prototip

## Decisió aprovada més recent — revisió visual 1.4

L'exploració té dues vistes 2D: mapa general superior per llegir la xarxa i vista isomètrica local per explorar una sala. La partida comença a la base de superfície del nivell 0, amb un accés visible al nivell subterrani 1. Entrar o obrir una sala amaga el mapa general i mostra l’escena local amb terra, parets i eines d’exploració. Tornar al mapa recupera la mateixa xarxa i estat. No és 3D ni un nivell artesanal: la vista isomètrica projecta les dades procedurals de la sala.

## Què s’ha de veure

| Vista | Contingut |
| --- | --- |
| Base, nivell 0 | Mòduls de superfície, energia i accés visible i clicable al nivell 1; retorn des de la sala d'entrada |
| Mapa general | Contorns orgànics, connexions conegudes, estats, posicions petites i accessos detectats |
| Sala isomètrica | Terra i parets de la sala, obstacles, explorador, robot i organismes observables a partir de les dades generades |
| Fitxa lateral | Imatge ampliada de l’espècie, nom, descripció i registre |

Les coves són formes irregulars, amb cambres amples i petites i galeries sinuoses. Evitar sales rectangulars de la mateixa mida. Els sprites han de continuar petits: veure molt territori i tenir consciència de posició és més important que veure animacions grans.

## Estil

Pixel art 2D, fons gairebé negre, contorns i estats llegibles, accents cian o equivalents. Paleta limitada i text net. Els colors exactes són provisionals; contrast i consistència tenen prioritat. UI futurista fosca amb panells laterals i barra inferior d’icones.

Capes del mapa: geometria desconeguda oculta, contorn detectat, interior revelat, unitats, connexions i marcadors. Capes de sala: paviment revelat, parets, obstacles, unitats, organismes observats i marcadors confirmats. Les dues vistes consulten el mateix estat. Canviar de vista o zoom canvia la representació, no el coneixement ni la posició. Una sala detectada no ha de mostrar-ne tots els objectes.

La mida dels panells i la lletra no disminueix amb la càmera. Usa filtratge de veí més proper quan hi hagi textures pixel art. Es pot començar amb dibuix 2D i icones provisionals; no cal fabricar un atlas final abans de provar el mapa.

## Referències de conversa

Aquestes imatges no estan incloses com PNG locals. Els enllaços permeten a Albert recuperar-les; Codex no ha de suposar accés als seus bytes ni quedar bloquejat si no pot obrir-les.

- [Mapa de cuevas marcianas neón](https://chatgpt.com/library?file_id=libfile_c736054bbe28819198cb23b216c2e9ff&account_id=personal): contorns de cova orgànics, referència principal.
- [Mapa holográfico de Project Mars](https://chatgpt.com/library?file_id=libfile_b68aa11b685c819190aff5cac03521cf&account_id=personal): sales de mides variables i estructura general.
- [Mapa d’Exploració de Mart](https://chatgpt.com/library?file_id=libfile_f1397eac2cb4819196e138487982b7f1&account_id=personal): reducció del detall a posicions i connexions.

Les referències defineixen composició i ambient; no s’han d’utilitzar com un fons estàtic sobre el qual fingir moviment sense geometria jugable. La sala isomètrica es dibuixa des de geometria i contingut procedural.

## Prova visual mínima

A escala general, cal llegir ràpidament on som i on podem anar. En obrir una sala, la geometria i les unitats han de coincidir amb el mapa després de la projecció isomètrica. Clics de moviment han d’invertir la projecció i seguir la màscara transitable. Les àrees ocultes continuen ocultes. Canviar de vista no mou el personatge. Els panells no tapen permanentment l’àrea seleccionada.

## Referències visuals prioritàries aprovades

Aquestes dues imatges prevalen sobre els estudis previs pel que fa a composició i estil:

| Referència | Aplicació |
| --- | --- |
| [Mapa de Cuevas de Marte.png](https://chatgpt.com/library?file_id=libfile_89513cabf5b08191895459fb85dfb397&account_id=personal) | Mapa general de coves orgàniques, panells laterals, oxigen/bateria i eines inferiors |
| [Interfaz científica de Subterra: Marte.png](https://chatgpt.com/library?file_id=libfile_b52c57ce96288191b5d11b40f04029fa&account_id=personal) | Ambient de la cova, explorador, robot, flora/fauna, escaneig i HUD cian/taronja |
| [Mapa de Cuevas de Marte.png](referencies_visuals/Mapa%20de%20Cuevas%20de%20Marte.png) | Referència directa aportada per Albert per a la vista general |
| [Sala isomètrica Subterra.png](referencies_visuals/Sala%20isometrica%20Subterra.png) | Referència directa aportada per Albert per a l’exploració de sala |

La segona referència mostra explícitament l’exploració isomètrica de la sala i preval sobre les guies visuals antigues. La distribució concreta de coves, obstacles i organismes sempre es genera; la referència no es copia com a escenari.

Les dues referències directes aportades per Albert s’inclouen al repositori sota `docs/referencies_visuals/`. Es conserven com a material de disseny i no s’empaqueten com a recursos de joc.

Identitat gràfica: [Logo pixel art de Subterra: Marte.png](https://chatgpt.com/library?file_id=libfile_bb3dca2dd7388191838ab34490cce884&account_id=personal). Referència de marca, no atlas de sprites.

## Estructura de profunditat confirmada — versió 1.3

20 nivells totals. Biomes: 1–3, 4–6, 7–9, 10–12, 13–15 i 16–18. Els nivells 19 i 20 tenen identitat estructural especial reconeixible, amb coves, espècies i investigacions procedurals. Noms i trets concrets provisionals. Vegeu la secció 24 del mestre. Conservar les garanties de navegació, objectius assolibles i persistència. P0A continua amb un nivell; els tres nivells de prova no substitueixen la campanya de 20.

## Acabat integrat de la campanya — 20/11/2026

Els sis biomes i les dues zones finals comparteixen el mateix sistema de paviments pixel art repetits en coordenades del món, ordre de profunditat, llums, col·lisions i organismes. Cadascun utilitza la seva paleta i material. Les entrades que ja tenien base disposen de mòdul pixel art coherent; el Nucli conserva la funció final i no incorpora cap taller nou. Recursos i prompts: `PROMPTS_CAVERNES_CRISTALLINES.md` i `PROMPTS_BIOMES_RESTANTS.md`. Les imatges segueixen sent materials/sprites aplicats a geometria procedural, no fons fixos.

La base exterior es recolza directament sobre el paisatge; no hi ha una plataforma pavimentada dibuixada sota els edificis.

### Ambientació i relleu per bioma — 20/11/2026

Cristalls ambientals, formacions altes, goteres i forats cecs utilitzen sprites pixel art isomètrics específics dels vuit perfils. La boca natural del descens comparteix aquests materials abans de la instal·lació de l’ascensor. Els ressalts de terra i parets reutilitzen la textura i paleta del bioma amb geometria 2D de representació; no alteren l’ancoratge del terra ni el contracte de coordenades. Els petits desnivells són transitables; les formacions i forats reserven obstacles a la màscara compartida. Vegeu PROMPTS_AMBIENT_COVES.md.

### Singularitats, aigua i defensa — 20/11/2026

Cada perfil té una singularitat de silueta pròpia a singularitats_biomes.png. Goteres i llacs amplien els recursos existents i fixen l’extrem d’aigua al mur; les formacions pengen de la carena i les basses es retallen contra el contorn. Els quatre cossos de depredador tenen quatre orientacions isomètriques i variants locals; salut/alerta es dibuixen sense anelles a terra. El projector i escut formen part de l’equip. L’escut visual és un contorn angular amb resposta a impactes, i les icones de defensa segueixen la graella pixel art de la interfície. Prompts i recursos a PROMPTS_SINGULARITATS_DEPREDADORS.md.

### Revisió d’escut i boca de descens — 21/11/2026

L’escut no té cap marc, halo ni anella al voltant del personatge: estat i càrrega exclusivament a la seva targeta, al costat de Vida. Aquesta decisió substitueix el contorn angular anterior. L’accés descendent utilitzable té sprite propi amb escala, baranes i llums industrials; els forats ambientals mantenen roca natural. Punt de terra compartit amb l’accés lògic i escala de món lligada al zoom. Recurs i prompt a PROMPT_ACCES_DESCENS.md.

### Llacs plans — 21/11/2026

Les basses utilitzen basses_biomes_planes.png, marge rocós estret i textura zenital projectada sobre la planta amb la mateixa compressió vertical que el terra. Base tangent/interior de la sala amb extrem prim ancorat a paret; s'ometen emplaçaments que envaeixen decoració o base. Aquesta revisió substitueix la placa rocosa ampla dels llacs anteriors. Prompt a PROMPT_BASSES_PLANES.md. La fauna es representa sense anella violeta també a les icones.

### Vestigis antics i marcadors de modificador — 21/11/2026

Els vestigis d’una civilització marciana prèvia són petits conjunts de pedra tallada i runes pixelades, erosionats i tenyits amb accents del bioma. La seva freqüència augmenta amb la profunditat; als estrats superiors només apareixen en comptades sales. Són decoració baixa, amb posició determinista desada al món, i no canvien la màscara transitable. Els modificadors disponibles per comprar destaquen amb vora i text ambre; l’estrella de sala completa es dibuixa en primer pla per mantenir-se llegible.

### Casc i dipòsit d’oxigen — 21/11/2026

El casc d’exploració i el dipòsit d’oxigen són equipament amb targetes de nivell i millores pròpies. Les bateries del casc i les reserves portàtils d’oxigen són subministraments separats, amb accions de compra visibles. La interfície mostra tant la càrrega/capacitat actual com les unitats de recanvi.

### Sala pilot amb boques excavades integrades — 27/11/2026

Referència confirmada per Albert: `referencies/sala_pilot_integrada_20261127.png`. Defineix l'acabat del conjunt, no un fons fix per substituir el món procedural. Sala 02 de la prova com a pilot.

- Parets posteriors altes, irregulars, amb plaques angulars i estalactites; vora frontal baixa per llegibilitat.
- Entrades excavades dins de la mateixa massa rocosa. Continuïtat de material, relleu i il·luminació amb el mur; evitar peces d'arc superposades amb estil independent.
- Terra únic de sala i galeria, sense paviment propi al model de boca.
- La normal exterior de cada boca segueix la seva fletxa de direcció. Respectar nombre, posició i identitat de les sortides procedurals.
- Llum càlida al llavi i freda dins del túnel com a objectiu visual del pilot; intensitat i extensió pendents de validació en joc.
- Els models 3D són recursos d'autoria/render per obtenir representació 2D; no substitueixen dades, màscares ni simulació. Validar el conjunt en la sala pilot abans de generalitzar.

### Geometria contínua de mur i boques aprovada — 27/11/2026

Albert aprova explícitament el volum net del pilot S02-B22 («ha quedat perfecte») i demana estendre'l a tota la sala amb textura. La base és un sòlid continu, gruix interior, pas arquejat obert fins al terra i coronació sobre l'obertura; les boques comparteixen peus i eix amb la galeria. A la sala 02 s'aplica la textura cave_rock_detail_v1 amb la mateixa escala espacial a mur i obertures. Vora frontal baixa entre entrades per llegibilitat. Aquesta extensió de sala resta pendent de revisió d'Albert; no generalitzar-la automàticament a totes les sales.

### Extensió explícita a la prova completa — 27/11/2026

Després de retirar els detalls de sostre i formacions rebutjats, Albert demana aplicar la base neta a totes les sales i galeries. Autoritzada l'extensió a les cinc sales, sis galeries internes i sis sortides parcials del visor. Mur i boques continus amb textura de roca, grava baixa i pols al peu; vora frontal baixa i il·luminació neutra. Les galeries segueixen les vores del terra amb amplada variable. Sostre, estalactites, estalagmites i talús experimental continuen fora de la presentació activa. L'extensió no implica aprovació visual final ni generalització a campanya.

### To de roca oxidada i resposta a la llum — 27/11/2026

Albert demana roca més fosca i menys saturada a parets i túnels, amb aspecte d'òxid i més contrast de llum. Aplicat material marró d'òxid apagat compartit per murs, boques i grava, preservant la textura original. Ambient reduït i llums locals més diferenciades, evitant que la roca sembli vermella lluminosa per si mateixa. Intensitats i saturació provisionals pendents de revisió al visor.

La transició del peu de mur també s'estén als laterals de galeria a petició d'Albert: grava irregular, alguns fragments més grans i pols fosca difuminada cap al terra. Segueix l'amplada variable del túnel, deixa el centre lliure i no crea un sòcol que travessi les boques. Els trams parcials difuminen també la decoració al final visible.

### Retirada dels murs de galeria — 28/11/2026

Albert rebutja l'encaix dels murs de galeria amb la boca S02-B19 i demana treure les parets de les galeries. Es retiren els dos laterals de totes les galeries de prova i la seva decoració de contacte. Es conserven terra, llums i recorreguts, així com els murs, boques integrades, grava i pols propis de les sales. Aquesta revisió preval sobre l'extensió anterior dels murs als túnels.

### Prova de galeries completament cobertes — 28/11/2026

Albert prefereix provar túnels tapats en lloc de laterals oberts. Coberta rocosa arrodonida, irregularitat moderada i mateixa textura oxidada fosca; segueix revolts i amplades del terra procedural. Interior buit i extrems arquejats oberts, sense paviment afegit. Només el tram al voltant de l'explorador dins la galeria es torna transparent; la resta continua coberta. És una prova visual pendent de revisió, sense generalització a campanya.

A petició d'Albert, les entrades de galeria tenen ara l'interior dels arcs i túnels més fosc i una ombra suau al paviment sota la boca. El gradient conserva textura i no tapa l'explorador; intensitats provisionals per revisió (28/11/2026).

### Encaix de cobertes i contrast reforçat — 28/11/2026

Les cobertes han d'arribar a l'alçada de les boques i compartir-ne centre, eix i amplada, amb una petita penetració dins del mur. Les galeries del davant oculten la cara posterior de les entrades; als encaixos del fons preval el mur més proper a la càmera. La profunditat compartida dels recursos d'autoria determina aquesta visibilitat abans de compondre les imatges 2D. Evitar una tapa arran de terra o dibuixada indiscriminadament sobre totes les parets.

Ambient més fosc, llums locals més marcades i interiors de boca reforçats amb ombra gradual al terra. Aplicat provisionalment al visor de cinc sales; captures d'encaix i contrast a referencies/cobertes_unio_sala02_20261128.jpg i referencies/coberta_s01_b21_profunditat_20261128.jpg. Pendent de revisió visual d'Albert; no substitueix el món 2D ni implica aprovació de l'acabat.

Correcció posterior del mateix dia a S02-B19: l'ombra de boca s'ha de limitar a l'intradós i al pas. La paret vertical de sobre l'arc conserva el mateix material que la resta del mur; enfosquir tota aquesta franja crea un rectangle artificial. Eliminat aquest tint, mantenint l'interior fosc. Comparació a referencies/s02_b19_ombra_mur_corregida_20261128.jpg.

### Pedretes basades en les formacions existents — 28/11/2026

Albert demana pedretes inspirades en els blocs erosionats, les columnes i la runa de les seves tres captures. Dotze variants pixelades en assets/sprites/cave_rubble/oxidized_rubble_v1.png: basalt oxidat, cares angulars, plans superiors càlids i laterals foscos, sense emissió nova. Distribució irregular al peu interior del mur i als brancals, amb combinacions petites i espais buits; evitar una fila contínua de blocs idèntics. El pas manté tota l'amplada lliure i les pedres comparteixen projecció i llum amb la sala. Substitueixen la grava negra anterior de la base neta al visor. Captura referencies/pedretes_parets_boques_20261128.jpg; acabat provisional pendent de revisió d'Albert.

Extensió sol·licitada per Albert el mateix dia: petits grups del mateix atles també a l'interior, preservant passos i elements importants; les sales petites poden tenir pedres soltes. Reutilitzar crack_01/02/03 de environment_final/oxidized per a escletxes altes als murs: marques orientades segons la superfície, amb el seu alpha i llum taronja moderada, evitant les boques i el frontal baix. Continuen presents les escletxes del terra. Referència de la prova implementada: referencies/pedres_interiors_escletxes_mur_20261128.jpg; pendent de valoració visual.

### Conservar l'art original i donar massa al mur — 28/11/2026

Albert especifica que les imatges ja estan bé i que no s'han de modificar. Es conserven l'atles original de pedres i les tres escletxes existents; cancel·lada la prova de variants simplificades. La definició s'ha d'abordar amb la representació i l'escala de visualització, sense retocar ni substituir aquests PNG.

El mur guanya gruix cap a fora, conservant exactament la cara interior i els passos aprovats. Variació contínua de la cara exterior i del coronament per llegir una massa rocosa, amb límit a les concavitats que no admeten tota l'extensió. Entrades amb ombra progressiva des del llindar fins al fons del túnel, sota els objectes i sense ennegrir una franja rectangular del mur. Prova actual a referencies/parets_gruix_exterior_entrades_20261128.jpg, pendent de valoració d'Albert.

### Llegibilitat darrere dels murs — 28/11/2026

A petició d'Albert, només el tros de sòlid que tapa un element visible es torna parcialment transparent, amb contorn suau. Inclou jugador, flora/fauna visibles i objectes rellevants; la resta del mur roman opaca i no es revelen espècies desconegudes. La finestra segueix l'element i desapareix en deixar d'haver-hi oclusió. El contacte inferior de les boques laterals es fon amb el terra amb cobertura parcial de l'intradós, sense canviar la forma de l'obertura ni les imatges originals.

Revisió de les boques obliqües del mateix dia: l'ombra de paviment ha d'assolir la foscor del fons abans del cantell interior i arribar als dos brancals. La transició s'allarga i s'eixampla segons l'eix de la galeria, amb vores suaus; no n'hi ha prou amb difuminar la malla de roca. Conservar el gradient frontal acceptat. Prova a referencies/boques_laterals_foscor_20261128.jpg, pendent de valoració.

Revisió posterior d'Albert, 28/11/2026: retirar les escletxes afegides als murs. Les escletxes del terra continuen presents i els PNG originals es conserven intactes. Aquesta petició preval sobre l'extensió anterior de crack_01/02/03 a les parets.

Revisió posterior: retirar el granulat de cobertura de l'interior de les boques; interior opac molt fosc, conservant el degradat al terra. Les formacions grans de roca i ambient del bioma oxidat utilitzen art existent sense repetir sprite dins d'una sala; la petita grava i els fanals mantenen la seva distribució. Cap modificació d'imatges.

Revisió posterior: parets laterals i del fons al doble d'alçada i gruix cap a fora; frontal baix conservat. Transició curta entre orientacions i gruix limitat a les concavitats que no admeten tot el creixement. Quatre fanals als quatre extrems diagonals del contorn orgànic, amb separació del mur i dels passos. Reservar la franja interior dels murs frontals per al moviment, evitant-hi nous objectes i reduint-hi la grava; mantenir transparència per al jugador i elements que encara hi passin.

Aclariment posterior d'Albert, 28/11/2026: els fanals no han de quedar davant de les boques. El nombre s'adapta a la mida de la sala (màxim provisional 2/3/4), i pot ser inferior si les cantonades lliures no permeten col·locar-los. Prioritat al pas i a la lectura de l'entrada; no forçar un fanal al centre per completar el recompte.

Revisió posterior d'Albert: els tubs i fonts de galeria coberta no s'han de veure sobre les parets de sala. Prioritzar un fanal al sector sud, lateral a la boca si el punt exacte cau al pas. Prova de visera al fons i laterals posteriors amb penetració del 20% del radi local i frontal obert. Estalactites en pixel art: proposta de nou grups a referencies/proposta_estalactites_pixel_art_v1.png, encara sense integrar ni aprovar.

Pilot autoritzat posteriorment: grup petit de fins a set estalactites facetades amb volum, arrels encastades sota la visera i mateixa textura de roca. Només sala 05; render final 2D. Llum inferior càlida i rebot discret per llegir les cares. Captura referencies/estalactites_volum_pilot_s05_20261128.jpg, pendent de valoració abans d'estendre'l. La proposta pixel art de nou variants es conserva com a referència.

Ajust del pilot a petició d'Albert: estalactites més llargues, gruixudes i clares; visera amb textura de roca llegible i cantell diferenciat. Contribució ambiental artística limitada a la part alta i les peces del pilot, conservant ombra a boques i terra. Referència provisional: referencies/visera_estalactites_mes_visibles_20261128.jpg.

Reforç posterior del pilot: estalactites amb base més ampla, llargada més marcada i contrast entre facetes; conservar l'ancoratge a la visera i el pas sota els arcs. Referència: referencies/estalactites_mes_marcades_20261128.jpg. Només sala 05 fins a revisió.

Revisió posterior: evitar que escletxes decoratives i pedres quedin sota formacions grans. Separació comprovada en projecció isomètrica, amb menys decoració si no hi ha espai. Les estalactites de sala 05 proven un gris mineral fred i poc saturat per diferenciar-les de les parets oxidades, sense alterar els PNG originals. Referència: referencies/separacio_objectes_estalactites_grises_20261128.jpg.

Revisió d'Albert posterior al gris: estalactites del mateix color oxidat que les parets, una mica més fosques, amb mides i emplaçaments diferents sota la superfície de la visera. Evitar fileres i espaiats uniformes. Aquesta decisió preval sobre el pilot gris anterior. Referència provisional: referencies/estalactites_oxidades_irregulars_20261128.jpg.
Revisió 28/11/2026: la foscor de les boques ha de progressar cap a l'interior del túnel des del llindar, sense una taca projectada sobre la sala. Un tint interior discret pot aparèixer després de recórrer la galeria. Adaptar fanals a la superfície real visible, amb un sol fanal a la sala petita de prova 04; reservar també la seva base davant de pedretes decoratives. Suavitzar plecs menors de les espatlles del mur abans d'elevar-les, conservant l'arc. Referència de comprovació: referencies/sala04_fanal_unic_boques_interior.jpg. Llindars de superfície provisionals.
Revisió posterior del 28/11/2026: ampliar la visera al 32% del radi local i el pilot de sala 05 a fins a setze estalactites oxidades, irregulars i de diferents mides. Aquesta profunditat preval sobre el 20% anterior. L'astronauta isomètric manté una escala proporcional al terra sense límit de mida en pantalla. Referència: referencies/visera32_estalactites16_s05.jpg.
Revisió 28/11/2026: no mostrar tubs de galeries tapades sobre la coberta quan el jugador entra al túnel. Garantir cerca lateral de fanals als sectors foscos sense ocupar el pas de les boques. Jaciments no esgotats: lluentor amb pols suau limitada a les vetes càlides, conservant la roca fosca i els recursos originals. Referència: referencies/fanal_nord_oest_minerals_20261128.jpg.
Revisió d'Albert del 28/11/2026: suavitzar talls excessivament rectes dels murs i fer boques de cova asimètriques amb irregularitats de roca, evitant arcs semicirculars uniformes. Conservar amplada, peus i direcció del pas. Referència de prova: referencies/boques_irregulars_parets_suaus_20261128.jpg.
Cada boca té una recepta aleatòria estable pròpia: variar alçada, asimetria, volta i entrants de roca, no només una ondulació sobre el mateix arc. La llavor fixa la forma durant tota la partida. Amplada i peus han de continuar units a la galeria. Prova: referencies/boques_random_llavor_20261128.jpg.
Revisió 28/11/2026: integrar les formacions amb sediment difús i gra de sorra al contacte amb el terra, evitant objectes que semblin simplement enganxats. Boques conegudes amb llum de contrast clarament visible sortint cap a la sala; conservar la foscor només cap endins i les entrades desconegudes sense aquest senyal. Prova actual en turquesa per diferenciar-la dels fanals càlids; color provisional.
Revisió posterior: llum coneguda de boca més natural, pàl·lida i menys saturada, amb abast curt i reflexió dins del perfil real de l'obertura, especialment a les boques obliqües. Preval sobre el turquesa intens anterior. Estendre el tractament complet a les cinc sales del visor, incloses les estalactites amb grup propi per llavor.
Revisió 28/11/2026: estalactites en grups amb buits, majoria curtes i pocs accents llargs, bases fusionades amb el sostre i formes tortes o trencades. Per a boques descobertes difícils de veure: reforç local de llum segons orientació, retall de coberta i atenuació local de la roca que les oculta; conservar túnels desconeguts i la resta de parets opaques.
Correcció d'Albert: la llum de boca no s'ha de veure a través de roca transparent. No atenuar parets ni cobertes només perquè hi ha una boca al darrere; conservar roca opaca i deixar que amagui el feix. Preval sobre l'atenuació de boques proposada anteriorment.
Revisió 28/11/2026: fanals de sala menys intensos i d'abast més curt per evitar paviment uniformement brillant. Prova amb intensitat al 58% i radi 40 al visor. Boques conegudes amb reflexió local al cantell visible, conservant les parets opaques. Referència: referencies/contrast_fanals_boques_s02_20261128.jpg.
Revisió 28/11/2026: a les boques vistes d'esquena el senyal ha de ser un feix clar cap al tram exterior de la galeria, no només llum al cantell de la boca. La coberta ha de continuar el perfil real de l'obertura i mantenir-se sobre el terra del túnel, amb solapament dins el mur. Feix ocult per roca opaca i retall local real de sostre per deixar visible la sortida. Referència: referencies/unio_tunel_feix_exterior_s02_20261128.jpg.
Última revisió d'Albert: les boques vistes d'esquena s'il·luminen dins, sense feix a la part exterior. Aquesta decisió substitueix el feix exterior anterior. Unificar visera i mur en color i alçada d'unió; boca excavada amb llindar arrodonit integrat a la mateixa roca, evitant plaques de llum verdoses o grises sobre l'obertura. Conservar PNG originals.
Reforç del feix interior per indicar millor que hi ha camí: nucli ambre clar més marcat i vores difuses, sense llum exterior ni transparència de parets. Referència de prova: referencies/feix_interior_marcat_s05_20261128.jpg.
Revisió de les boques frontals de sala 03: el feix ha d'arribar al terra visible de DINS de la sala, des del llindar cap al centre, perquè el mur opac no amagui tot el senyal. Adaptar l'abast segons orientació i limitar-lo al paviment interior; conservar la coberta exterior sense feix i la roca opaca. Referència de prova: referencies/feixos_terra_interior_s03_20261128.jpg. Intensitat i abast provisionals.
Albert aprova la idea del feix però demana menys intensitat: conservar abast i direcció, reduir opacitat i el pic de llum perquè es llegeixi la textura del terra. Prova amb guany de malla a la meitat i font al 55%. Referència: referencies/feixos_suaus_s03_20261128.jpg.
Revisió posterior: a les boques de cara, fer néixer la llum més endins del pas, evitant el punt brillant aïllat sobre la sala. A les galeries, llum local més forta al voltant de cada peça instal·lada. Primera travessa: pausa curta amb «Instal·lant llum» i barra, després peça encesa i represa automàtica; recorreguts posteriors sense repetir. Durada de prova 0.65 s. Des de les sales no han de veure's aquestes peces sobre les cobertes. Referències: referencies/boca_feix_mes_endins_s05_20261128.jpg i referencies/llum_instalada_galeria_20261128.jpg.
Ajust de contrast: els feixos suaus resulten massa apagats per Albert. Prova intermèdia amb guany de malla +28% (0.46) i font local 0.68, conservant origen, abast i paviment llegible; sense tornar al nucli blanc intens anterior.
Correcció de superposicions: les pedretes del terra no es dibuixen sobre cares de paret que les haurien d'ocultar. Focus lateral unit al llindar, evitant taques desplaçades. Collars connectats sense tap anular sobresortint i cares exteriors del mur arrodonides per evitar plaques rectangulars damunt les galeries. Últim arrodoniment pendent de valoració visual.

Direcció aprovada per Albert: la proposta visual es trasllada per codi a totes les sales, amb identitat pròpia de cada bioma. Compartir llegibilitat, llum local amb altes llums controlades, etiquetes petites, sediment i ombres de contacte; variar paletes i materials. Primera capa comuna implementada a cave_visual_style.gd. La imatge generada és una referència, no un fons ni un asset del joc. Resta migrar la geometria del visor al render de campanya i valorar cada bioma visualment.

Aclariment: els cartells Bxx/SALA xx són del visor, no del joc habitual. Murs continus, visera i grups d’estalactites passen al render isomètric habitual amb la mateixa geometria procedural; material neutre tintat segons bioma, sense tenyir tots els biomes de taronja. No revelar boques desconegudes per construir el mur.

Aclariment prioritari d’Albert: conservar el terra existent i les imatges noves aprovades dels objectes. La proposta de poliment no autoritza substituir-los; ajustar la roca, visera i llum al seu voltant. Retirada la variació addicional de color del paviment.

Revisió de prioritat d’Albert, 30/11/2026: estendre el llenguatge visual dels objectes de Coves oxidades a cada bioma, recreant-ne la lectura amb materials, siluetes i paleta propis del bioma. Fer servir les imatges oxidades com a base de disseny, no com a sprites taronges compartits. Conservar les identitats de flora/fauna i la geometria procedural; no convertir aquesta feina en un fons estàtic. Roca, barranc, cristall, jaciment, esvoranc, espiga, esquerda i veta tenen art per perfil i s’assignen en partida. Les boques il·lustrades continuen sent una excepció: només el perfil oxidat té sprites propis; la resta usa arcs procedurals adaptats a la seva paleta.

Iteració oxidades: relleu gran en bandes contínues a visera i murs, amb microtextura menys dominant. Estalactites amb arrels eixamplades fusionades visualment amb el sostre. Preservar vores compartides, boques i recursos de terra/objectes. Referència executable: referencies/oxidades_estrats_volum_20261128.jpg.
Iteració de boques oxidades del 28/11/2026: l'intradós s'enfosqueix cap al fons perquè es llegeixi com una excavació. El feix neix dins i perd intensitat progressivament sobre el paviment interior, amb menys vel a la part alta. Roca opaca, sense il·luminar cobertes exteriors; transicions de textura entre cares més suaus. Conservar terra i PNG aprovats. Referència: referencies/oxidades_boques_profunditat_s02_20261128.jpg.

Poliment de cares oxidades: compartir normals entre franges i orientar-les amb la tangent real de la paret per reduir els canvis sobtats de textura/llum. Conservar volum i encaix procedural; el ressalt de B09 encara necessita treball de silueta. Referències: referencies/oxidades_unions_roca_s02_20261128.jpg i referencies/oxidades_unions_roca_s05_20261128.jpg.

Contorn de coves oxidades: arrodonir espatlles exteriors i alçades de corona segons distància física, independentment de la densitat de punts de boca. Preservar perfil interior i encaix dels passos; aplicar abans de generar visera i estalactites. Límit provisional de sis unitats de desplaçament. Referències: referencies/oxidades_silueta_s02_20261128.jpg i referencies/oxidades_silueta_s05_20261128.jpg.

Unió de visera oxidada: començar al cantell interior de la corona; no superposar la visera sobre la tapa del mur exterior/interior. Intradós en franges corbades amb estalactites ancorades a la seva superfície real. La diagnosi de B09 identifica una superposició de la cara superior, no un problema resoluble afegint llum a la boca. Referència: referencies/oxidades_visera_unio_corona_s02_20261128.jpg.

Corona oxidada: tapa del mur en sis franges amb curvatura suau i vores exactes, continuant el relleu de visera. Reflexos ocres i ombres pruna moderats perquè les cares de la mateixa roca no semblin materials separats. Terra i objectes aprovats conservats. Referència: referencies/oxidades_corona_continua_s05_20261128.jpg. Geometria comprovada en una sala de cadascuna de 50 llavors; revisió gràfica final d'aquesta iteració limitada a sala 05.

Revisió explícita d'Albert: aplicar les ondulacions, estalactites i bandes de color de la referència. Relleu i pigment comparteixen fase espacial, amb rovell/pruna i vores ocres irregulars. Canvis de color al llarg de la roca, no animats; no convertir-los en fissures lluminoses. Estalactites amb facetes i espatlles asimètriques. Només coves oxidades, conservant terra i objectes. Referència executable: referencies/oxidades_ones_colors_estalactites_s05_20261128.jpg.

Estendre l'acabat d'estrats a TOTA la roca oxidada de les sales: parets, corona, visera i estalactites. Pigment continu en XYZ i farciment de sostre calculat sobre el color final perquè no renti les bandes de les parts altes. Relleu superior de visera i corona segueix la mateixa fase que la paret. Ombres i orientació modulen la lectura; conservar terra i imatges d'objectes. Referència: referencies/oxidades_estrats_tota_roca_s05_20261128.jpg.

Correcció d'Albert: no considerar aplicat l'acabat a visera i estalactites només perquè comparteixin shader; ha de distingir-s'hi visualment. Reforç específic de pigment i farciment a aquestes cares, sense transparència ni rentar el color. Valors provisionals més marcats; referència executable: referencies/oxidades_visera_estalactites_contrast_s05_20261128.jpg.

DECISIÓ PRIORITÀRIA D'ALBERT: sense lila a les coves oxidades. Conservar els marrons, rovells i ocres de la sala; anul·lades les propostes anteriors de bandes pruna/liles. Mantenir ondulacions i l'acabat de visera/estalactites amb aquesta paleta càlida. Referència vigent: referencies/oxidades_paleta_calida_s05_20261128.jpg.

Llums cap al concepte: halos càlids locals als fanals i al vidre, feix ambre amb pols elevada tènue des de DINS de les boques conegudes. Roca opaca i cap llum a cobertes exteriors. Marcar més les aigües minerals/ondulacions a parets i visera amb deformació espacial i pigment marró/rovell/ocre; sense lila ni canvis al terra/objectes. Referència executable: referencies/oxidades_llums_aigues_s05_20261128.jpg. Intensitats provisionals de poliment.

Astronauta: contacte de sola mesurat per fotograma del sprite original; ombra suau ampla i nucli petit sota la bota, sense disc negre de vora dura. Tint càlid discret en coves oxidades i oclusió local coincident amb l'ancoratge/mida dibuixats. No modificar PNG ni posició lògica per integrar-lo al paviment. Referència: referencies/astronauta_contacte_terra_s05_20261128.jpg.
# Revisió 28/11/2026 — betes fines daurades i farciment difús

Albert demana betes primes de color or seguint el relleu de la referència i una il·luminació difusa mínima dels objectes, també a galeries. A coves oxidades, el shader rocós dibuixa una veta fina sobre la mateixa fase espacial dels estrats: parets, corona, visera, estalactites i cobertes. Ocre daurat càlid, sense lila ni emissió independent de lava. Gruix suavitzat segons escala de píxel.

Els objectes que ja passen els filtres de visibilitat reben un farciment local suau a la capa d'il·luminació, amb caiguda el·líptica i sense augmentar la descoberta ni modificar alfa de parets. No és un fanal nou ni substitueix les fonts instal·lades. Terra i PNG aprovats conservats.

Cobertes del visor amb el mateix material oxidat. En projecció habitual, la galeria ocupada reutilitza aquesta representació sobre els trams realment recorreguts, retallats entre boques; no tapa el centre de les sales ni genera el tram desconegut. Oclusió amb malles de sales conegudes i obertura local existent al voltant del jugador. Les galeries no ocupades conserven en aquesta projecció la representació de paviment anterior. Revisats sala 05 del visor i muntatges aïllats de projecció habitual/situació dins galeria. Captura principal: referencies/oxidades_betes_or_objectes_visor_20261128.jpg. Resta afinar unions i lectura del jugador molt a prop d'una boca; no és encara correspondència exacta amb el concepte.

## Correcció d'Albert 28/11/2026 — betes integrades, sense línies

Substituir el traç daurat continu per pigment mineral ocre integrat a la textura. Franges d'estrat suaus i irregulars, interrompudes per variació espacial i gra de roca; multiplicar el color existent per conservar esquerdes, ombres i detall, sense dibuixar un contorn de color uniforme. Shader compartit a parets, visera, estalactites i galeries oxidades. Referència executable revisada: referencies/oxidades_betes_integrades_s05_20261128.jpg. Aquesta correcció preval sobre l'acabat de línies fines anterior.

## Poliment 28/11/2026 — volum mineral i contacte amb el terra

Per reduir l'aspecte de peces planes enganxades, les estalactites oxidades passen a creixements de set anells irregulars amb nou sectors, normals compartides i arrel discretament enfosquida. Mateixos ancoratges, identitats i reserva sobre el paviment; material rocós compartit i llum rebotada moderada (1.05). Gra petit de roca menys contrastat i més pes de la textura ampla perquè destaquin els estrats i els volums. Sense recuperar línies daurades ni lila.

Ombra de contacte dels objectes oxidades amb penombra ampla tènue i nucli compacte, proporcionada a minerals i estructures grans; mantenir el farciment difús de llegibilitat. PNG i textura del terra conservats. Referències executables: referencies/oxidades_poliment_volum_contacte_s05_20261128.jpg i referencies/oxidades_poliment_projeccio_normal_s05_20261128.jpg. Continuen pendents alguns canvis de pla visibles entre visera, paret i boques.

## Poliment 28/11/2026 — unions d'il·luminació i pigment entre superfícies

Vores compartides de roca oxidada amb normals d'il·luminació suavitzades, també a les cobertes de galeria. No desplaçar vèrtexs ni boques per fer aquest acabat: s'uneixen els atributs de dibuix a posicions coincidents. Preservar les normals oposades de roca fina per evitar barrejar interior i exterior. El reforç cromàtic dels estrats pren el mateix valor a tots dos costats de la vora entre corona/visera i paret, amb interpolació cap a cada superfície; això redueix el tall de color que feia semblar les peces separades.

Perfils d'accés i geometria transitables intactes. La foscor de la gola continua donant profunditat a les boques. Algunes cantonades físiques segueixen visibles: aquesta passada suavitza la lectura d'il·luminació i material, no arrodoneix tots els contorns. Referències executables: referencies/oxidades_unions_continues_s05_20261128.jpg i referencies/oxidades_unions_projeccio_normal_s02_20261128.jpg.

## Integració al joc principal — 28/11/2026

Acabat de coves oxidades confirmat com a renderer compartit actiu al joc principal: PROCEDURAL_CAVE_RENDERING_ENABLED, amb l'àlies antic V169 conservat per compatibilitat interna. Parets, visera, estalactites, pigment ocre integrat, continuïtat d'il·luminació, contacte d'objectes i llums reutilitzen el mateix codi del visor. El món normal conserva els seus contorns i descoberta; no s'hi aplica el muntatge espacial de cinc sales. Galeries ocupades amb coberta sobre tram conegut, com en la fita anterior.

Cartells de desenvolupament V23/FASE66 restringits al visor, editor de parets o paràmetre explícit de diagnòstic --cave-visual-debug en compilació de desenvolupament. La interfície normal del joc es conserva. Referència real de l'escena principal amb HUD: referencies/joc_principal_oxidades_integrat_20261128.jpg. Terra i PNG aprovats intactes; no s'han creat objectes per altres biomes.

## Correcció 28/11/2026 — galeries pintades també des de les sales

Albert detecta galeries planes/negres a la captura 0b9d0553. Retirada la restricció que només dibuixava la coberta quan l'explorador ocupava el túnel. Les galeries oxidades conegudes es dibuixen també des d'una sala: ruta completada (inclòs desament antic sense traça separada) o exclusivament trams recorreguts en descoberta parcial. No s'obren galeries desconegudes. Tall local de jugador només a la galeria ocupada; cobertes restants opaques.

La màscara visual de boira deixa llegir també la roca elevada de les cobertes efectivament dibuixades, calculada a partir de les seves seccions projectades. No modifica la màscara de navegació ni la descoberta guardada. Textures de coberta alliberades en sortir de pantalla, geometria reutilitzable i renderitzat inicial en memòria cau. Aquesta correcció preval sobre les notes anteriors que limitaven la coberta normal a la galeria ocupada. Referència executable de l'escena principal: referencies/galeries_pintades_des_de_sala_20261128.jpg.

## Rendiment de les coves oxidades — 28/11/2026

L'acabat aprovat es conserva: terra i PNG d'objectes existents, òxid/ocre sense lila, relleu i betes integrades, feixos interiors i contacte amb el terra. Els efectes estàtics es preparen una vegada; no s'ha de reconstruir una sala en descobrir-ne un indicador ni una galeria en cada pas de l'explorador. Les boques físiques provenen del graf; boira i indicadors continuen limitant la descoberta.

Les cobertes normals comparteixen una imatge/malla estable per galeria i retallen exclusivament el tram conegut, també quan la traça és parcial. El recurs complet no autoritza mostrar-ne el tram desconegut. Retall d'objectes/explorador per shader 2D amb la mateixa alfa local, després dels objectes i abans de llums/HUD. Els feixos no són un motiu per fer transparent la roca. Terra, contactes i marge de boira es poden guardar en memòria cau sense canviar-ne la textura ni la màscara de joc.

Verificació visual amb escena principal i moviment/zoom, referencies/oxidades_rendiment_travessa_20261128.jpg. Mesures i límits detallats a ESTAT_PROJECTE: gran reducció del cost recurrent en caminar, però la primera preparació de roca i les sales encara no dibuixades s'han de continuar perfilant. No extrapolar una captura o FPS en repòs a tota una expedició.

### Correcció del compositor 2D — 28/11/2026

Les cobertes de galeria i parets frontals han de conservar el RGB/alfa del render de roca original. A CanvasItem fragment COLOR ja incorpora TEXTURE: no multiplicar-la novament. El shader de retall només redueix l'alfa de les el·lipses locals; no enfosqueix el pigment ni exigeix compensar-ho augmentant llums. Referència de QA: referencies/galeries_color_recuperat_20261128.jpg. Prova gràfica scenery_cutaway_color_check.gd amb referència no buida i control negatiu de la regressió.

### Volta contínua i collars de campanya — 28/11/2026

La coberta comparteix normals entre anells, té una volta exterior més baixa i irregularitat sedimentària ampla, sense sobreinflar-la respecte de l'intradós. El relleu s'atenua a les boques perquè prevalgui el perfil exacte de la paret. Campanya i visor comparteixen la lectura de perfil/encaix; la càmera estàtica ha d'incloure tota la projecció de roca amb marge, sense tallar-ne la silueta. Referència de revisió: referencies/galeria_volta_continua_20261128.jpg. Llum rebotada càlida només al render estàtic oxidat, sense afegir focus exteriors o travessar roca. Es preserven terra, PNG, amplada transitable i límit de descoberta.

### Proximitat i volum projectat de sales — 28/11/2026

La separació ha de preveure el volum de les corones, no només el terra. Mons nous de coves oxidades: marge provisional de 100 unitats entre els cercles que contenen les sales. Altres biomes sense aquest canvi. En mons antics es conserva la distribució real i es poden abaixar només les parts decoratives que envairien el terra d'una veïna; protegir sempre peus i perfil de boca. Ordre de dibuix de sales de nord a sud.

La boira de sales escanejades ha de cobrir la projecció real de la malla de roca, inclòs el relleu alt i viseres. No confiar només en un marge constant del contorn, ni en l'alfa dels antics PNG de sala. Els índexs de visibilitat són una memòria cau visual per sala i no modifiquen descoberta o navegació. No deixar taques negres sobre roca ja descoberta ni compensar-les fent la roca transparent.

Comprovació final de proximitat/boira sobre una còpia de partida: referencies/sales_proximitat_boira_corregida_20261128.jpg. La roca escanejada queda completa amb els retalls i la il·luminació normals. Les sales antigues conserven les seves coordenades; l'augment físic de separació correspon a noves generacions.

### Objectes preparats al primer dibuix — 28/11/2026

Les 34 imatges aprovades de coves oxidades es carreguen com a recursos importats abans de dibuixar la sala. No deixar espais buits mentre una cua neteja els PNG ni substituir després els sprites per variants processades. Contorns transparents auditats i correcció de vores de la importació de Godot; imatges originals intactes. La llista explícita approved_environment_art.gd no autoritza saltar la validació d'imatges noves o d'altres biomes. Referència de QA: referencies/objectes_preparats_sala_20261128.jpg. Disponibilitat immediata i absència de feines asíncrones comprovades amb environment_art_ready_check i l'escena principal aïllada.

### Boques i ombres amb zoom allunyat — 28/11/2026

La zona de clic d'una boca segueix el polígon projectat del socket, amb marge petit acotat al món. El ? comparteix posició elevada/escala/radi de dibuix i selecció. Un terra veí conegut conserva el clic de sala; no ampliar una boca invisible per tot el veïnat en allunyar el zoom. Ordenar una travessa no revela ni força preparar gràficament la sala desconeguda de destí.

Les ombres difuses de contacte/explorador usen un ventall local ja triangulat i compartit, amb extensió i color existents. Evitar polígons de triangles minúsculs en coordenades de pantalla que fallen en zoom llunyà. No canvia el terra ni els PNG aprovats. Verificació d'interacció en cinc zooms i execució gràfica descrites a ESTAT_PROJECTE.

### Visor de tots els biomes — primera passada 28/11/2026

El muntatge de cinc sales ofereix selector de vuit perfils sense canviar les dades del món. Comparar-hi ondulacions, viseres i estalactites amb l'acabat compartit; conservar el terra existent. Paletes i efectes particulars pendents d'aprovació visual per bioma; els objectes actuals són provisionals en aquesta comparació. Campanya sense promoció d'aquests canvis de bioma.

### Cristal·lines al visor — 28/11/2026

Primera direcció: roca blau gris amb dipòsits turquesa integrats, estrats continus per paret/visera/estalactites i rebot fred difús també a les galeries. Mantenir textura i relleu llegibles, sense pintar la roca sencera com un cristall emissiu. Exclusiu del mode de proves; validació visual i objectes encara en curs. Captura de treball: referencies/cristallines_prova_20261128.png.

### Terra cristal·lí confirmat — 28/11/2026

Albert demana textura semblant a oxidades amb un altre to. Al visor, cristal·lines comparteix el gra i les esquerdes del terra oxidat amb recoloració gris blau, també a les galeries i a la mateixa escala. No utilitzar el terra cristal·lí anterior com a alternativa al visor. Recursos originals conservats; canvi encara exclusiu de proves.

### Objectes de cristal·lines — 28/11/2026

El visor cristal·lí selecciona gemmes i minerals del lot blau/blanc environment_hd/crystalline, perquè el lot hires_v2 del mateix nom encara és taronja. Conservar els recursos originals; el nom de carpeta no acredita una paleta. Dotze imatges amb perímetre transparent auditades es carreguen directament com a imports; les altres continuen validades. Flora/fauna del muntatge encara no representen la generació pròpia del bioma.

### Espècies autòctones al visor — 28/11/2026

Canviar el bioma de proves canvia també flora i fauna segons les famílies natives i variants procedurals existents. Conservar nombre, posicions i patrulles per comparar l'acabat sobre el mateix muntatge; recuperar les mateixes identitats quan es torna al perfil. Cristal·lines mostra corall prismàtic/isòpode cristal·lí. La mostra del visor no substitueix la generació poblacional del món real ni introdueix nous depredadors.

### Nous sprites cristal·lins al visor — 28/11/2026

Geoda oberta, ventall de quars i aflorament amb vetes a assets/sprites/crystalline_new_v1. Regió de dibuix segons alfa, proporció conservada, peu a la base i amplada segons petjada existent. No dibuixar el RGB transparent de les previsualitzacions ni afegir sòcols rectangulars o boira de fons. Originals preservats; exclusiu de proves. Proves de regions/transparència i captura gràfica documentades a ESTAT_PROJECTE.

### Pedres de peu de paret — cristal·lines 28/11/2026

Les pedres que integren paret i terra han de compartir la paleta del bioma. Al visor cristal·lí passen del marró heretat a blau gris mitjançant modulació, conservant textura, relleu i emplaçaments. Pols i feixos també adopten el perfil fred. Nous objectes: drusa baixa i columna amb quars; cinc sprites propis disponibles en total. Encara queden bosses càlides de terra del muntatge per afinar; no confondre-ho amb la paleta de les pedres.

### Unicitat i jerarquia — cristal·lines 28/11/2026

No repetir sprites de formacions dins la mateixa sala. Jaciments, singularitats, roques, obstacles i decoració comparteixen assignació única; no usar comptadors independents per categoria. Singularitats amb més escala i presència que la decoració petita. Set recursos nous disponibles, inclosos fragment de geoda i roca amb agulles. Esquerdes i barrancs han de seguir el perfil cristal·lí, igual que la pedra de contacte de paret. La unicitat actual està comprovada al muntatge; el lot finit requereix ampliar assets si una sala futura té més formacions que imatges disponibles.

### Forma pròpia cristal·lina — 28/11/2026

Primera passada de geometria exclusiva del visor: corones amb fractura angular en comptes de suavitzat oxidat, cares de mur sense ondulació fina, visera de plans rectes i menys peces penjants, que ara són prismes hexagonals de quars. Conservar peus/contorns i perfils exactes de boques. Cal continuar cap a cavitats minerals i estructura pròpia de galeria; encara no es considera acabada tota la identitat del bioma.

### Sense cercle taronja de contacte — 28/11/2026

Retirada al visor cristal·lí la bossa de rebot càlid circular sota la visera. No forma part de la textura de terra i no s'ha de substituir per un altre cercle pintat. Ombres i contacte coherents amb el pigment fred del bioma.

### Projecció única del terra del muntatge — 28/11/2026

Terra i parets del visor han de passar per _render_project_relative amb les mateixes correccions de proporció de sala. No construir la malla del terra amb deltes sense transformar: sobresurt fora de les parets i deixa pegats interns. Preservar UV, contorn lògic i navegació. La memòria cau inclou la forma de projecció de proves.

### Famílies de sales cristal·lines de proves — 28/11/2026

Tres variants de contorn: fractura amb plans angulars, geoda més ampla i cambra allargada amb entrants. Variació determinista per sala i llavor, amb boques protegides i contingut conservat. Canvia el peu real i la màscara del visor; no basta recolorir la mateixa sala d'oxidades. Implementació limitada al visor cristal·lí, pendent de revisió visual individual i promoció a campanya. Terra aprovat i PNG dels objectes conservats.

### Organismes combinables en proves — 29/11/2026

Biblioteca provisional de 50 estructures de fauna i 50 de flora (deu plans x cinc adaptacions), amb recombinació de trets i freqüències/pigments/morfologia per bioma. Reutilitza els atles pixel art modulars actuals; no substitueix els PNG d'objectes ni el terra. Consulta al botó Catàleg del visor, amb fauna/flora i vuit biomes. Receptes v3 només assignades a la prova; v2 conservada per campanya. Referències reals de render a referencies/organismes_v3. Cal revisió artística d'Albert abans de promoure-les i ampliar les peces on les anatomies semblin massa emparentades.

### Objectes comuns de Cristal·lines basats en Oxidades — 30/11/2026

Les famílies comunes del bioma cristal·lí parteixen de les formes i composicions d'Oxidades, amb materials de quars, cristall blau/cian i ombres lavanda: roca, cristall, jaciment, esvoranc, barranc, espigues, vetes, esquerdes i boca de galeria. El lot actiu té tres variants retallades per família i s'utilitza al joc i al catàleg. Els set recursos de `crystalline_new_v1` i l'atles `singularitats_biomes.png` es conserven com a peces exclusives i fites de bioma. Les famílies comunes cristal·lines anteriors queden desactivades en els selectors de joc i ocultes al catàleg; els fitxers font originals continuen al repositori com a referència.

### Revisió completa per objecte — 30/11/2026

La primera passada de tres sprites per família queda substituïda per adaptacions individuals dels recursos del catàleg. Preservar la silueta, resolució, transparència i detalls identificadors de cada sprite Oxidat; passar la roca a ombres indigo/lavanda, ressaltat cian fred i petites facetes cristal·lines retallades dins l'alfa. La llibreria Oxidada mostra 280 entrades, incloses 20 peces de paret i els 30 sprites minerals (`ferro`, `quars` i `magnetita`); el catàleg cristal·lí mostra 265 equivalències individuals, els set objectes exclusius, una fita cristal·lina pròpia i dos llums compartits (275 entrades totals). Les fites Oxidades no es recoloregen ni es reutilitzen com a landmark. Els candidats comuns cristal·lins anteriors no s'usen en selectors, joc ni catàleg. Les adaptacions individuals es generen de nou amb `tools/generate_crystalline_mirror_art.gd` a `assets/sprites/crystalline_mirror_v2/`; les dimensions originals i l'alfa es conserven.

### Direcció aprovada per lots — 30/11/2026

La referència més recent d'Albert fixa per a Cristal·lines pedra blau grisenca, estrats amples i angulars, amb agrupacions de quars translúcid blanc/cian. Evitar el violeta dominant, les esquerdes brillants taronges i el simple canvi global de paleta. Adaptar els objectes d'Oxidades individualment en lots de deu: cada lot es mostra en comparativa i només s'integra després de l'aprovació d'Albert. Les deu primeres roques han estat aprovades; no assumir aprovació dels lots posteriors.

### Reemplaçament Glacial — 01/12/2026

El Glacial reutilitza les siluetes, geometria i nivell de detall de Coves Oxidades aprovats, amb pigment blau-gris mat, ombres fredes i reflexos de gel discrets. Aquesta equivalència també s'aplica al terra de sala, a la forma de les galeries i les boques, a les parets que les voregen i a la runa petita del perímetre; la coberta segueix la base real del terra i no flota damunt de la paret. No s'hi carreguen els packs antics de Glacial ni les peces exclusives cristal·lines. `glacial_mirror_v1` conté les adaptacions de les equivalències aprovades; s'exclouen la mostra de paret R1 i les fites d'Oxidades. Les fosses ambientals descartades no s'assignen a sales ni apareixen al catàleg; les fosses normals fan servir el lot HD aprovat. El selector de sales cobreix amb aquest pack l'ambient, roques, barrancs, vetes/esquerdes, minerals, boques i murs. Les peces exclusives i fita de Cristal·lines continuen restringides al bioma Cristal·lí.

### Coberta de galeries glacials — 01/12/2026

Les galeries glacials segueixen el tractament de Coves Oxidades: la coberta rocosa es genera a partir de la geometria del terra procedural i n'hereta ruta, amplada i unions amb les boques. Aplicar-hi el material i la paleta Glacial. Conservar les obertures i l'intradós buit; no col·locar una forma independent flotant damunt la galeria ni tapar la boca. La coberta només es dibuixa als trams descoberts, com a Oxidades.

### Famílies visuals Oxidades, Cristal·lines i Glacial a proves — 01/12/2026

Els visors de prova han de conservar una única geometria procedural basada en Coves Oxidades per a sales, boques i galeries, i substituir terres, parets, runa, flora/fauna i objectes pels recursos aprovats del bioma seleccionat. Cristal·lines i Glacial no hereten polit oxidat, contorn marró, lluentor taronja ni multiplicador càlid del terra. Les cobertes de galeria també s'apliquen a Cristal·lines i Glacial, segueixen el terra real i usen els colors freds propis. El selector de catàleg i el nivell intern de prova han de canviar junts perquè cap previsualització mostri recursos d'un altre perfil.
