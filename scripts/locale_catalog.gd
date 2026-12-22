extends RefCounted

# Català (source) | Español | English. # stands for a number in a live readout.
const ROWS := """
Com ampliar la xarxa|Cómo ampliar la red|How to expand the network
Portal %d|Portal %d|Portal %d
%d relíquies|%d reliquias|%d relics
Conserves les relíquies.|Conservas las reliquias.|You keep the relics.
Et falta 1 relíquia per al portal %d.|Te falta 1 reliquia para el portal %d.|You need 1 more relic for portal %d.
Et falten %d relíquies per al portal %d.|Te faltan %d reliquias para el portal %d.|You need %d more relics for portal %d.
Portal %d desbloquejat|Portal %d desbloqueado|Portal %d unlocked
Estrat −%d al 100%%|Estrato −%d al 100%%|Layer −%d at 100%%
Torna a la base per enviar l’informe a la Terra.|Vuelve a la base para enviar el informe a la Tierra.|Return to base to send the report to Earth.
Informe pendent · Torna a la base|Informe pendiente · Vuelve a la base|Report pending · Return to base
Informe enviat. Esperant resposta de la Terra.|Informe enviado. Esperando respuesta de la Tierra.|Report sent. Awaiting a reply from Earth.
Nou bioma descobert|Nuevo bioma descubierto|New biome discovered
Cada subministrament a la pròxima expedició|Cada suministro en la próxima expedición|Each supply item on your next expedition
ENTRA AL JOC|JUGAR|PLAY
Diari de l’astronauta|Diario del astronauta|Astronaut’s journal
Nou record|Nuevo recuerdo|New memory
Últim record|Último recuerdo|Last memory
Senyal perdut|Señal perdida|Signal lost
He tornat a sentir les sivelles dels altres cinc seients. Les he comprovat una per una.|He vuelto a oír las hebillas de los otros cinco asientos. Las he comprobado una a una.|I heard the buckles of the other five seats again. I checked them one by one.
La llum venia de sota les roques. Encara la veia amb els ulls tancats.|La luz venía de debajo de las rocas. Seguía viéndola con los ojos cerrados.|Light came from beneath the rocks. I could still see it with my eyes closed.
Els rellotges de la cabina s’han aturat. El meu anava enrere.|Los relojes de la cabina se han parado. El mío iba hacia atrás.|The cockpit clocks stopped. Mine was running backwards.
He dibuixat un cercle al vidre. Algú l’ha acabat des de fora.|He dibujado un círculo en el cristal. Alguien lo ha terminado desde fuera.|I drew a circle on the glass. Someone finished it from outside.
Recordo cinc polsos estables. Ningú responia quan els cridava.|Recuerdo cinco pulsos estables. Nadie respondía cuando los llamaba.|I remember five steady pulses. Nobody answered when I called.
He estirat la palanca amb totes dues mans. La nau ha continuat baixant.|He tirado de la palanca con las dos manos. La nave ha seguido bajando.|I pulled back with both hands. The ship kept descending.
He sentit la meva veu a l’intercomunicador demanant que ningú s’adormís.|He oído mi voz en el intercomunicador pidiendo que nadie se durmiera.|I heard my voice over the intercom telling everyone to stay awake.
Les vetes del finestral eren les mateixes que acabava de tocar a la cova.|Las vetas de la ventanilla eran las mismas que acababa de tocar en la cueva.|The veins on the window matched the ones I had just touched in the cave.
He desconnectat el panell. Els indicadors han continuat marcant el meu pols.|He desconectado el panel. Los indicadores han seguido marcando mi pulso.|I disconnected the panel. The gauges kept tracking my pulse.
Tres cops curts i dos de llargs. La resposta ha arribat abans del meu últim cop.|Tres golpes cortos y dos largos. La respuesta ha llegado antes de mi último golpe.|Three short taps and two long ones. The reply came before my last tap.
He buscat el meu nom al monitor. Hi havia sis traçats i cap nom.|He buscado mi nombre en el monitor. Había seis trazados y ningún nombre.|I looked for my name on the monitor. Six traces, no names.
He reconegut les llums d’aproximació. Estaven sota terra.|He reconocido las luces de aproximación. Estaban bajo tierra.|I recognised the approach lights. They were underground.
He volgut reunir la tripulació. Sis veus han respost amb la meva veu.|He querido reunir a la tripulación. Seis voces han respondido con mi voz.|I called the crew together. Six voices answered in my voice.
He vist la llum reflectida en sis visors. Un era el meu.|He visto la luz reflejada en seis visores. Uno era el mío.|I saw the light reflected in six visors. One was mine.
Sis senyals al radar. Tots sortien del mateix punt, sota el meu seient.|Seis señales en el radar. Todas salían del mismo punto, bajo mi asiento.|Six signals on the radar. All from the same point beneath my seat.
A l’altra banda del vidre, alguna cosa ha imitat el ritme del meu cor.|Al otro lado del cristal, algo ha imitado el ritmo de mi corazón.|Beyond the glass, something matched the rhythm of my heart.
He obert els ulls abans que els altres. Algú m’ha tornat a abaixar les parpelles.|He abierto los ojos antes que los demás. Alguien me ha vuelto a bajar los párpados.|I opened my eyes before the others. Someone closed them again.
Des de fora de la nau he vist les meves mans encara als comandaments.|Desde fuera de la nave he visto mis manos aún en los mandos.|From outside the ship I saw my hands still on the controls.
OXIGEN ESGOTAT|OXÍGENO AGOTADO|OUT OF OXYGEN
ESGOTAMENT|AGOTAMIENTO|EXHAUSTION
FERIDES MORTALS|HERIDAS MORTALES|FATAL INJURIES
VESTIT ESPACIAL MALMÈS|TRAJE ESPACIAL DAÑADO|SUIT FAILURE
SENSE BATERIES DEL CASC|SIN BATERÍAS DEL CASCO|HELMET BATTERIES DEPLETED
ATAC D’UN DEPREDADOR|ATAQUE DE UN DEPREDADOR|PREDATOR ATTACK
DESPRENIMENT A LA GALERIA|DERRUMBE EN LA GALERÍA|TUNNEL COLLAPSE
FERIDES PER CAMINAR AMB LES BOTES TRENCADES|HERIDAS POR CAMINAR CON LAS BOTAS ROTAS|INJURIES FROM WALKING IN BROKEN BOOTS
Ressò metàl·lic|Eco metálico|Metallic echo
Tres cops metàl·lics darrere la roca. He picat dos cops. Me n’han tornat dos.|Tres golpes metálicos detrás de la roca. He dado dos golpes. Me han devuelto dos.|Three metallic knocks behind the rock. I tapped twice. Two knocks came back.
Doble ombra|Doble sombra|Double shadow
Una ombra ha travessat la meva. M’he aturat. L’altra ha fet dos passos més.|Una sombra ha cruzado la mía. Me he detenido. La otra ha dado dos pasos más.|A shadow crossed mine. I stopped. The other one took two more steps.
Canal obert|Canal abierto|Open channel
La mateixa interferència que durant el descens a Mart. Entre el soroll, algú ha començat a comptar enrere.|La misma interferencia que durante el descenso a Marte. Entre el ruido, alguien ha empezado una cuenta atrás.|The same interference as on our descent to Mars. Through the static, someone started counting down.
Petjades a la pols|Huellas en el polvo|Tracks in the dust
Les petjades surten de la paret. A la sola esquerra hi falta la mateixa dent que a la meva bota.|Las huellas salen de la pared. A la suela izquierda le falta el mismo taco que a mi bota.|The tracks start at the wall. The left sole is missing the same tread block as my boot.
Segon pols|Segundo pulso|Second pulse
L’escàner ha detectat dos batecs. He contingut la respiració i tots dos s’han alentit.|El escáner ha detectado dos latidos. He contenido la respiración y ambos se han ralentizado.|The scanner picked up two heartbeats. I held my breath and both slowed down.
Llum sota l’òxid|Luz bajo el óxido|Light beneath the rust
Una llum blava sota la crosta d’òxid. Tres polsos curts i dos de llargs. Reconec el senyal.|Una luz azul bajo la costra de óxido. Tres pulsos cortos y dos largos. Reconozco la señal.|A blue light beneath the crust of rust. Three short pulses and two long ones. I know that signal.
Estrat −%d · Sala %02d|Estrato −%d · Sala %02d|Layer −%d · Room %02d
Aquí anotaré els somnis, els trasllats i les pistes que trobi a les coves.|Aquí anotaré los sueños, los traslados y las pistas que encuentre en las cuevas.|I’ll record dreams, transfers and clues I find in the caves here.
Trasllat de l’expedició|Traslado de la expedición|Expedition transfer
Recuperaràs al magatzem|Recuperarás en el almacén|Recovered in storage
Perdràs per falta d’espai|Perderás por falta de espacio|Lost due to limited space
Cap peça perdrà nivell.|Ninguna pieza perderá nivel.|No equipment will lose levels.
Peces que perdran nivell|Piezas que perderán nivel|Equipment losing levels
Nivell actual|Nivel actual|Current level
Després del trasllat|Tras el traslado|After transfer
Recomanació: certifica %s al nivell %d.|Recomendación: certifica %s al nivel %d.|Recommendation: certify %s at level %d.
L’equip conserva el desgast i les avaries. Els minerals i els punts de recerca es dipositen automàticament al magatzem. El que no hi càpiga viatja a la motxilla.|El equipo conserva el desgaste y las averías. Los minerales y los puntos de investigación se depositan automáticamente en el almacén. Lo que no quepa viaja en la mochila.|Equipment retains wear and faults. Minerals and research points go into storage automatically. Anything that does not fit stays in your backpack.
Torna a veure|Volver a ver|Replay
Condecoracions|Condecoraciones|Medals
Autonomia d’oxigen|Autonomía de oxígeno|Oxygen endurance
Desgast de l’equip|Desgaste del equipo|Equipment wear
Velocitat d’extracció|Velocidad de extracción|Mining speed
Condecoracions de la Terra|Condecoraciones de la Tierra|Earth commendations
Les condecoracions del perfil es conserven entre expedicions.|Las condecoraciones del perfil se conservan entre expediciones.|Your profile keeps its medals between expeditions.
Completa un estrat al 100% i torna a la base per enviar l’informe a la Terra.|Completa un estrato al 100% y vuelve a la base para enviar el informe a la Tierra.|Complete a layer to 100% and return to base to send the report to Earth.
Últim trasllat sense anomalies|Último traslado sin anomalías|Last routine transfer
Encara no hi ha records. Aquí anotaré els somnis i les anomalies dels trasllats.|Aún no hay recuerdos. Aquí anotaré los sueños y las anomalías de los traslados.|No memories yet. I’ll record dreams and unusual events during transfers here.
Somni|Sueño|Dream
Trasllat de la base|Traslado de la base|Base transfer
Tanquem la base. Tothom a bord.|Cerramos la base. Todos a bordo.|Sealing the base. Everyone aboard.
Enlairament|Despegue|Liftoff
En ruta|En ruta|In transit
Descens|Descenso|Descent
Base operativa|Base operativa|Base online
He tornat a sentir la interferència de l’arribada a Mart.|He vuelto a oír la interferencia de la llegada a Marte.|I heard the same interference as when we arrived on Mars.
He sentit la meva veu per ràdio. El micròfon estava apagat.|He oído mi voz por radio. El micrófono estaba apagado.|I heard my own voice on the radio. My microphone was off.
La base ja ens enviava senyals abans d’aterrar.|La base ya nos enviaba señales antes de aterrizar.|The base was already transmitting before we landed.
He tornat a la cabina. Els sis érem al nostre lloc.|He vuelto a la cabina. Los seis estábamos en nuestro sitio.|I was back in the cockpit. All six of us were there.
He comptat set respostes quan he passat llista.|He contado siete respuestas al pasar lista.|I counted seven replies at roll call.
Una llum bategava sota les roques. La veia pel finestral.|Una luz latía bajo las rocas. La veía por la ventanilla.|A light pulsed beneath the rocks. I could see it through the window.
He apagat el radar. El punt seguia avançant.|He apagado el radar. El punto seguía avanzando.|I switched the radar off. The blip kept moving.
He entelat el vidre amb l’alè. Algú ha fet el mateix des de fora.|He empañado el cristal con el aliento. Alguien ha hecho lo mismo desde fuera.|I breathed on the glass. Someone did the same from outside.
Tothom dormia. Els sis cors bategaven alhora.|Todos dormían. Los seis corazones latían al unísono.|Everyone was asleep. All six hearts beat in unison.
He deixat anar els comandaments. La nau ha girat tota sola.|He soltado los mandos. La nave ha girado sola.|I let go of the controls. The ship turned on its own.
La ràdio s’ha encès en plena nit.|La radio se ha encendido en plena noche.|The radio came on in the middle of the night.
La ràdio de la nau s’ha encès en plena nit.|La radio de la nave se ha encendido en plena noche.|The ship’s radio came on in the middle of the night.
«%s… encara em sents?»|«%s… ¿todavía me oyes?»|“%s… can you still hear me?”
He parpellejat davant del finestral de la nau.|He parpadeado frente al ventanal de la nave.|I blinked in front of the cockpit window.
El meu reflex ha parpellejat uns segons més tard.|Mi reflejo ha parpadeado unos segundos después.|My reflection blinked a few seconds later.
VEURE LA INTRODUCCIÓ|VER LA INTRODUCCIÓN|WATCH INTRO
Salta|Saltar|Skip
Registre de vol|Registro de vuelo|Flight log
Terra, aquí Subterra. Ens autoritzeu a sortir?|Tierra, aquí Subterra. ¿Autorizáis la salida?|Earth, this is Subterra. Are we cleared for departure?
Teniu llum verda. Bon viatge, Subterra.|Tenéis luz verde. Buen viaje, Subterra.|You’re clear. Safe travels, Subterra.
Sis a bord. Tots els sistemes operatius.|Seis a bordo. Todos los sistemas operativos.|Six on board. All systems go.
Després de mesos de viatge, per fi el veiem.|Tras meses de viaje, por fin lo vemos.|After months in transit, we can finally see it.
Mart. A sota hi ha les coves que venim a explorar.|Marte. Debajo están las cuevas que venimos a explorar.|Mars. The caves we came to explore are down there.
Entrem a l’atmosfera. Agafeu-vos fort.|Entramos en la atmósfera. Agarraos fuerte.|Entering the atmosphere. Hold tight.
Terra, em rebeu? Terra…|Tierra, ¿me recibís? Tierra…|Earth, do you copy? Earth…
He recuperat el control. Prepareu-vos per aterrar.|He recuperado el control. Preparaos para aterrizar.|I’ve got control back. Prepare for landing.
Contacte amb la superfície.|Contacto con la superficie.|Touchdown confirmed.
Obro els ulls. Ja soc a la base.|Abro los ojos. Ya estoy en la base.|I open my eyes. I’m already at the base.
La primera entrada és a les Coves oxidades.|La primera entrada está en las Cuevas oxidadas.|The first entrance leads to the Oxidized Caves.
Comandament|Mando|Command
Geologia|Geología|Geology
Enginyeria|Ingeniería|Engineering
Astrobiologia|Astrobiología|Astrobiology
Medicina|Medicina|Medicine
Pilotatge|Pilotaje|Flight control
Comandant|Comandante|Commander
Geòloga|Geóloga|Geologist
Enginyer|Ingeniero|Engineer
Astrobiòloga|Astrobióloga|Astrobiologist
Metge|Médico|Doctor
Pilot|Piloto|Pilot
Tria el teu astronauta|Elige a tu astronauta|Choose your astronaut
Selecciona un retrat per veure l’avantatge|Selecciona un retrato para ver la ventaja|Select a portrait to see the perk
Quan completis la missió podràs triar un altre astronauta.|Cuando completes la misión podrás elegir otro astronauta.|Once you complete the mission you can choose another astronaut.
Confirma la tria|Confirmar elección|Confirm choice
No s’ha pogut desar. Torna-ho a provar.|No se ha podido guardar. Inténtalo de nuevo.|Save failed. Try again.
−10% de consum d’oxigen|−10% de consumo de oxígeno|−10% oxygen use
+15% de minerals extrets|+15% de minerales extraídos|+15% mineral yield
−10% de consum de bateria del casc|−10% de consumo de batería del casco|−10% helmet battery use
+15% de punts de recerca|+15% de puntos de investigación|+15% research points
−10% de fatiga|−10% de fatiga|−10% fatigue
+10% de velocitat|+10% de velocidad|+10% speed
PERFILS I PARTIDES|PERFILES Y PARTIDAS|PROFILES & SAVES
OPCIONS|OPCIONES|OPTIONS
SURT DEL JOC|SALIR DEL JUEGO|QUIT GAME
Opcions del joc|Opciones del juego|Game options
Comandament Xbox|Mando Xbox|Xbox controller
Sensibilitat|Sensibilidad|Sensitivity
Vibració|Vibración|Vibration
LS · Moviment     RS · Cursor / mirada|LS · Movimiento     RS · Cursor / vista|LS · Move     RS · Cursor / look
Menús · A selecciona · B torna · LB / RB desplaça|Menús · A selecciona · B vuelve · LB / RB desplaza|Menus · A select · B back · LB / RB scroll
Tria un botó i prem el nou al comandament|Elige un botón y pulsa el nuevo en el mando|Select a button and press its replacement
Mantén per triar eina|Mantén para elegir herramienta|Hold for tool wheel
Interactua|Interactúa|Interact
Enrere|Atrás|Back
Utilitza l’eina|Usa la herramienta|Use tool
Escaneja|Escanea|Scan
Eina anterior|Herramienta anterior|Previous tool
Eina següent / radial|Siguiente / rueda|Next tool / wheel
Activa l’escut|Activa el escudo|Activate shield
Dispara|Dispara|Fire
Córrer|Correr|Sprint
Caminar|Caminar|Walk
Atura’t fins al 30% d’energia per tornar a córrer.|Detente hasta recuperar el 30% de energía para volver a correr.|Stop until energy reaches 30% to sprint again.
Alterna entre caminar i córrer en els trajectes amb el ratolí.|Alterna entre caminar y correr en los trayectos con el ratón.|Switch between walking and sprinting on mouse routes.
Vista del casc|Vista del casco|Helmet view
Sense objectius visibles|Sin objetivos visibles|No visible targets
Esquerra|Izquierda|Left
Dreta|Derecha|Right
Vista|Vista|View
Menú|Menú|Menu
Zoom|Zoom|Zoom
Idioma|Idioma|Language
Pantalla|Pantalla|Display
Resolució|Resolución|Resolution
Monitor|Monitor|Monitor
Edita els panells · F12|Editar paneles · F12|Edit panels · F12
Restableix|Restablecer|Reset
Detecta rastres especials a les coves oxidades.|Detecta rastros especiales en las cuevas oxidadas.|Detects special traces in the oxidized caves.
Detecta rastres especials a les coves de cristall.|Detecta rastros especiales en las cuevas de cristal.|Detects special traces in the crystal caves.
Filtre cristal·lí|Filtro cristalino|Crystal filter
Detecta rastres especials a les zones glacials.|Detecta rastros especiales en las zonas glaciales.|Detects special traces in the glacial caves.
Filtre glacial|Filtro glacial|Glacial filter
Detecta rastres especials als jardins.|Detecta rastros especiales en los jardines.|Detects special traces in the gardens.
Filtre d’espores|Filtro de esporas|Spore filter
Detecta rastres especials a les fractures geotèrmiques.|Detecta rastros especiales en las fracturas geotérmicas.|Detects special traces in the geothermal fractures.
Filtre tèrmic|Filtro térmico|Thermal filter
Detecta rastres especials a l’abisme. Permet el pas a les zones profundes.|Detecta rastros especiales en el abismo. Permite el paso a las zonas profundas.|Detects special traces in the abyss. Allows passage to deep zones.
Detecta rastres especials al Llindar.|Detecta rastros especiales en el Umbral.|Detects special traces in the Threshold.
Filtre del Llindar|Filtro del Umbral|Threshold filter
Detecta rastres especials al Nucli.|Detecta rastros especiales en el Núcleo.|Detects special traces in the Core.
Filtre del Nucli|Filtro del Núcleo|Core filter
Cal activar|Hay que activar|Activate
Rastre biològic|Rastro biológico|Biological trace
Activa el filtre a Equip i millores.|Activa el filtro en Equipo y mejoras.|Activate the filter in Equipment and upgrades.
Compra el filtre a la base i activa’l a Equip i millores.|Compra el filtro en la base y actívalo en Equipo y mejoras.|Buy the filter at base and activate it in Equipment and upgrades.
Panells|Paneles|Panels
Llegenda del mapa|Leyenda del mapa|Map legend
Sales i sortides|Salas y salidas|Rooms and exits
Barra inferior|Barra inferior|Bottom bar
Arrossega per moure · Cantonada o roda per ajustar la mida|Arrastra para mover · Esquina o rueda para ajustar el tamaño|Drag to move · Corner or wheel to resize
Tots els monitors|Todos los monitores|All monitors
Panoràmica 32:9|Panorámica 32:9|Ultrawide 32:9
Maximitzada|Maximizada|Maximized
Pantalla completa|Pantalla completa|Fullscreen
Finestra|Ventana|Windowed
Automàtica|Automática|Automatic
Tanca|Cerrar|Close
Tancar|Cerrar|Close
Accepta|Aceptar|Accept
Cancel·la|Cancelar|Cancel
Continua|Continuar|Resume
Torna|Volver|Back
Sí|Sí|Yes
No|No|No
D’acord|Aceptar|OK
Llavor|Semilla|Seed
Llavor de la partida|Semilla de partida|World seed
Nova partida|Nueva partida|New game
Visor de desenvolupament|Visor de desarrollo|Developer view
Graf|Grafo|Graph
Contorns|Contornos|Outlines
Aparició|Inicio|Spawn
Mapa complet (dev)|Mapa completo (dev)|Full map (dev)
Mostra tota la xarxa generada per inspeccionar llavors.|Muestra toda la red generada para inspeccionar semillas.|Show the entire network to inspect seeds.
Cercles fixos de cobertura|Círculos fijos de cobertura|Static coverage rings
Marcadors de flora i fauna|Marcadores de flora y fauna|Flora and fauna markers
Ones en moviment|Ondas en movimiento|Animated waves
Mostra l’animació de les ones de la base i les balises. Els cercles fixos tenen el seu propi control.|Anima las ondas de la base y las balizas. Los círculos fijos se controlan por separado.|Animate waves from the base and beacons. Static rings are controlled separately.
Efectes de so|Efectos de sonido|Sound effects
Música durant la partida|Música en partida|In-game music
Volum de música|Volumen de música|Music volume
Doblatge|Doblaje|Dubbing
Volum de les veus|Volumen de las voces|Voice volume
Escolta una mostra|Escuchar una muestra|Play voice sample
Atura la mostra|Detener la muestra|Stop sample
Activa el doblatge i apuja el volum.|Activa el doblaje y sube el volumen.|Enable dubbing and turn up the volume.
No hi ha cap mostra en aquest idioma.|No hay ninguna muestra en este idioma.|No sample available in this language.
Sortida d’àudio|Salida de audio|Audio output
Predeterminada del sistema|Por defecto del sistema|System default
Desencalla l’explorador|Desatascar explorador|Unstick explorer
Cancel·la les ordres i busca un punt lliure proper sense canviar de sala ni recuperar reserves.|Cancela las órdenes y busca un punto libre cercano sin cambiar de sala ni recuperar reservas.|Cancel orders and find a nearby free spot without leaving the room or replenishing supplies.
Àudio|Audio|Audio
Accessibilitat|Accesibilidad|Accessibility
Respiració|Respiración|Breathing
Batecs del cor|Latidos|Heartbeat
Angoixa per falta d’oxigen|Angustia por falta de oxígeno|Low oxygen distress
Volum de respiració|Volumen de respiración|Breathing volume
Efectes visuals de supervivència|Efectos visuales de supervivencia|Survival visual effects
Volum de petjades|Volumen de pasos|Footstep volume
Gràfics i àudio|Gráficos y audio|Graphics and audio
Gestió i opcions|Gestión y opciones|Management & options
Partida|Partida|Game
Perfil|Perfil|Profile
Perfils|Perfiles|Profiles
Desa|Guardar|Save
Carrega|Cargar|Load
Esborra|Borrar|Delete
Elimina|Eliminar|Delete
Juga|Jugar|Play
Pausa|Pausa|Pause
Estat|Estado|Status
Objectius|Objetivos|Goals
★ Objectius|★ Objetivos|★ Goals
Profunditat|Profundidad|Depth
Superfície|Superficie|Surface
Estrat|Estrato|Layer
Aquí|Aquí|Here
Base|Base|Base
Base del bioma|Base del bioma|Biome base
Base de superfície|Base de superficie|Surface base
Coves oxidades|Cuevas oxidadas|Oxidized caves
Fractures geotèrmiques|Fracturas geotérmicas|Geothermal fractures
Sala|Sala|Room
Mapa|Mapa|Map
Minimapa|Minimapa|Minimap
Ruta|Ruta|Route
Enquadra|Encuadrar|Fit
Enquadra el mapa|Encuadrar mapa|Fit map
Inspecciona|Inspeccionar|Inspect
Ves al mapa|Ir al mapa|Open map
Centra l’explorador|Centrar explorador|Center explorer
Torna a la base|Volver a la base|Return to base
Desencalla|Desatascar|Unstick
Marca +|Marcar +|Mark +
Centra|Centrar|Center
Treu|Quitar|Remove
Navegació|Navegación|Navigation
Complet|Completo|Full
Minimalista|Minimalista|Minimal
Centre de control|Centro de control|Control center
Torna al joc|Volver al juego|Back to game
Salut|Salud|Health
Avís vital|Aviso vital|Vital warning
Integritat del casc|Integridad del casco|Helmet integrity
Casc en estat crític|Casco en estado crítico|Helmet critical
Repara el casc amb la caixa d’eines|Repara el casco con la caja de herramientas|Repair your helmet with the toolkit
Torna a la base per reparar el casc|Vuelve a la base para reparar el casco|Return to base to repair your helmet
Perill|Peligro|Danger
Risc de mort|Riesgo de muerte|Risk of death
Repara el vestit amb la caixa d’eines|Repara el traje con la caja de herramientas|Repair your suit with the toolkit
Repara el vestit al taller|Repara el traje en el taller|Repair your suit at the workshop
Fes servir la farmaciola|Usa el botiquín|Use a medkit
Sense dosis · Torna a la base|Sin dosis · Vuelve a la base|No doses left · Return to base
Última càrrega · Reposa oxigen|Última carga · Repón oxígeno|Last tank · Refill oxygen
Asfíxia · Necessites oxigen|Asfixia · Necesitas oxígeno|Suffocating · Get oxygen
Busca una zona il·luminada|Busca una zona iluminada|Find a lit area
Vida|Vida|Life
Energia|Energía|Energy
Energia física|Energía física|Stamina
Vestit|Traje|Suit
Vestit espacial|Traje espacial|Spacesuit
Integritat del vestit|Integridad del traje|Suit integrity
Casc|Casco|Helmet
Casc d’exploració|Casco de exploración|Explorer helmet
Motxilla|Mochila|Backpack
Motxilla + base exterior|Mochila + base exterior|Backpack + surface base
Escut|Escudo|Shield
Escut personal|Escudo personal|Personal shield
Projector de polsos|Proyector de pulsos|Pulse projector
Arma de polsos|Arma de pulsos|Pulse gun
Polsos|Pulsos|Pulse
Bateria de polsos|Batería de pulsos|Pulse battery
Bat. polsos|Bat. pulsos|Pulse batt.
Dipòsit d’oxigen|Depósito de oxígeno|Oxygen tank
Dipòsit O₂|Tanque O₂|O₂ tank
Oxigen|Oxígeno|Oxygen
Bateria|Batería|Battery
Bateria del casc|Batería del casco|Helmet battery
Botes|Botas|Boots
Botes d’exploració|Botas de exploración|Explorer boots
Eina de mineria|Herramienta minera|Mining tool
Pic|Pico|Pickaxe
Escàner|Escáner|Scanner
Escàner biològic|Escáner biológico|Bio scanner
Balisa|Baliza|Beacon
Balises|Balizas|Beacons
Escala|Escalera|Ladder
Escala plegable|Escalera plegable|Folding ladder
Caixa d’eines|Caja de herramientas|Toolbox
Eines|Herramientas|Tools
Farmaciola|Botiquín|Medkit
Dron|Dron|Drone
Dron de subministraments|Dron de suministros|Supply drone
Recursos|Recursos|Resources
Defensa|Defensa|Defense
Equip|Equipo|Equipment
Material de camp|Material de campo|Field gear
Edificis|Edificios|Buildings
Estat operatiu|Estado operativo|Operating status
Alertes|Alertas|Alerts
Bat. casc|Bat. casco|Helmet batt.
Fuita al dipòsit|Fuga en el depósito|Tank leak
Escàner avariat|Escáner averiado|Broken scanner
Botes malmeses|Botas dañadas|Damaged boots
Avaria|Avería|Fault
Avaries|Averías|Faults
Sense reserves|Sin reservas|No spares
Esgotat|Agotado|Empty
Repara|Reparar|Repair
Reparacions|Reparaciones|Repairs
Reparació|Reparación|Repair
Reposa|Reponer|Refill
Actiu|Activo|Active
Activa|Activar|Activate
Nivell|Nivel|Level
Nv.|Nv.|Lv.
Certificat|Certificado|Certified
✓ Certificat|✓ Certificado|✓ Certified
Potència del senyal|Potencia de señal|Signal strength
Ocupat|Ocupado|Used
Ocupació|Ocupación|Used
Espai ocupat|Espacio ocupado|Space used
Càrrega|Carga|Load
Abast|Alcance|Range
Envia|Enviar|Send
Acosta’t|Acércate|Move closer
En vol|En vuelo|In flight
Recupera|Recuperar|Recover
Ataca!|¡Ataca!|Attack!
Clica el depredador|Pulsa el depredador|Click the predator
Allunya’t|Aléjate|Move away
Ferro|Hierro|Iron
Quars|Cuarzo|Quartz
Magnetita|Magnetita|Magnetite
Punts de recerca|Puntos de estudio|Research points
Recerca|Estudio|Research
Refinadora|Refinería|Refinery
Magatzem|Almacén|Storage
A la base|En la base|At base
Obre|Abrir|Open
Inventari|Inventario|Inventory
Relíquies|Reliquias|Relics
Catàleg|Catálogo|Catalog
Catàlegs|Catálogos|Catalogs
Inventari i catàlegs|Inventario y catálogos|Inventory & catalogs
Equip i millores|Equipo y mejoras|Gear & upgrades
Investigació|Investigación|Research
Biomes|Biomas|Biomes
Taller|Taller|Workshop
Subministraments|Suministros|Supplies
Millora|Mejora|Upgrade
Modificadors|Modificadores|Modifiers
Tots|Todos|All
Proper bioma|Próximo bioma|Next biome
Adquirits|Adquiridos|Owned
Requerit|Requerido|Required
Diagnòstic|Diagnóstico|Diagnostics
Veure diagnòstic|Ver diagnóstico|Diagnostics
Objectius de profunditat|Objetivos de profundidad|Depth goals
Veure requisits|Ver requisitos|View requirements
Veure xarxa de portals|Ver red de portales|View portal network
Equip de l’expedició|Equipo de la expedición|Expedition gear
Estat de l'equip|Estado del equipo|Equipment status
Límit vital estimat|Límite vital estimado|Survival estimate
Integritat|Integridad|Integrity
Protecció|Protección|Protection
Radar de proximitat|Radar de proximidad|Proximity radar
Sonar de galeries|Sonar de galerías|Tunnel sonar
Selecciona una galeria|Selecciona una galería|Select a tunnel
Trànsit per galeria|Tránsito por galería|Tunnel transit
Recorregut|Recorrido|Distance traveled
Exploració|Exploración|Exploration
Traçat parcial|Trazado parcial|Partial route
Localitzant el túnel|Localizando el túnel|Locating tunnel
Recorreguda|Recorrida|Explored
Per explorar|Por explorar|Unexplored
Bloquejada|Bloqueada|Blocked
Bloquejades|Bloqueadas|Blocked
Sortides|Salidas|Exits
Sales escanejades|Salas escaneadas|Rooms scanned
Estrat descobert|Estrato descubierto|Layer explored
Galeries recorregudes|Galerías recorridas|Tunnels crossed
Flora analitzada|Flora analizada|Flora analyzed
Fauna observada|Fauna observada|Fauna observed
Vetes descobertes|Vetas descubiertas|Veins found
Escaneig complet|Escaneo completo|Scan complete
Escanejat|Escaneado|Scanned
Veta extreta|Veta extraída|Vein mined
Registre d’expedició|Registro de expedición|Expedition log
Informe d’expedició|Informe de expedición|Expedition report
Registre de l’explorador|Registro del explorador|Explorer log
Disponible durant l'exploració|Disponible al explorar|Available while exploring
Explora per revelar el mapa|Explora para revelar el mapa|Explore to reveal the map
Marcador|Marcador|Marker
fi de l’expedició|Fin de la expedición|Expedition over
comença un món nou|Empezar un mundo nuevo|Start a new world
expedició completada|Expedición completada|Expedition complete
has completat la investigació del nucli a l’estrat −#.|Has completado la investigación del núcleo en el estrato −#.|You completed core research on layer −#.
mapa de recerca|Mapa de investigación|Research map
estrat -#|Estrato -#|Layer -#
baixa a l’estrat -#|Bajar al estrato -#|Descend to layer -#
estrat −#|Estrato −#|Layer −#
bioma per descobrir|Bioma sin descubrir|Undiscovered biome
portals|Portales|Portals
llegenda del mapa|Leyenda del mapa|Map legend
explorador|Explorador|Explorer
sala escanejada|Sala escaneada|Scanned room
sala completa|Sala completa|Completed room
entrada|Entrada|Entrance
accés a la base|Acceso a la base|Base access
ascensor|Ascensor|Lift
pujada o baixada|Subir o bajar|Up or down
sortida per explorar|Salida sin explorar|Unexplored exit
sortida fora d’abast|Salida fuera de alcance|Exit out of reach
per analitzar|Por analizar|To analyze
per observar|Por observar|To observe
veta|Veta|Vein
per minar|Por extraer|To mine
? cal modificador|? Requiere modificador|? Modifier required
rastres de flora|Rastros de flora|Flora traces
Cal filtre|Falta filtro|Filter needed
rastres de fauna|Rastros de fauna|Fauna traces
balisa instal·lada|Baliza instalada|Beacon placed
relíquia descoberta|Reliquia descubierta|Relic found
cos|Cuerpo|Body
motxilla i equip|Mochila y equipo|Backpack and gear
operatiu|Operativo|Operational
sense avaries|Sin averías|No faults
risc|Riesgo|Risk
calculant...|Calculando...|Calculating...
enquadra mapa|Encuadrar mapa|Fit map
Astronauta mort|Astronauta fallecido|Fallen astronaut
cadàver|Cadáver|Body
fotografia|Fotografía|Photo
recull mostra|Tomar muestra|Take sample
supervivència|Supervivencia|Survival
estimació|Estimación|Estimate
material i reserves|Equipo y reservas|Gear and reserves
subministraments disponibles|Suministros disponibles|Available supplies
canvia o₂|Cambiar O₂|Change O₂
canvia bateria|Cambiar batería|Swap battery
dipòsit|Depósito|Tank
desa la partida activa|Guardar partida activa|Save current game
carrega el perfil|Cargar perfil|Load profile
nom del perfil nou|Nombre del perfil nuevo|New profile name
crea perfil|Crear perfil|Create profile
fites de joc|Logros|Achievements
historial d’expedicions|Historial de expediciones|Expedition history
trasllada l’expedició|Trasladar expedición|Transfer expedition
elimina el perfil seleccionat|Eliminar el perfil seleccionado|Delete selected profile
elimina totes les dades del perfil|Eliminar todos los datos del perfil|Delete all profile data
elimina definitivament|Eliminar definitivamente|Delete permanently
trasllat de l’expedició|Traslado de la expedición|Expedition transfer
trasllada|Trasladar|Transfer
a quina base vols anar?|¿A qué base quieres ir?|Which base do you want to visit?
base següent|Base siguiente|Next base
base actual|Base actual|Current base
objectius de missió|Objetivos de misión|Mission goals
control de missió|Control de misión|Mission control
terra|Tierra|Earth
ampliacions de la dotació logística autoritzades segons la profunditat assolida.|Las mejoras logísticas dependen de la profundidad alcanzada.|Logistics upgrades depend on your deepest layer.
requisit per baixar de bioma|Requisito para bajar de bioma|Next biome requirement
entès|Entendido|Got it
confirma el trajecte|Confirmar trayecto|Confirm route
tecnologia de portals|Tecnología de portales|Portal technology
investiga|Investigar|Research
gestiona els portals|Gestionar portales|Manage portals
desfer (#)|Deshacer (#)|Undo (#)
tots els modificadors|Todos los modificadores|All modifiers
capacitat del dipòsit|Capacidad del depósito|Tank capacity
reserva d’oxigen|Reserva de oxígeno|Oxygen reserve
recàrrega del #%|Recarga del #%|#% refill
màx. #|Máx. #|Max. #
compra reserva d’oxigen|Comprar reserva de oxígeno|Buy oxygen reserve
reparació del dipòsit d’oxigen|Reparación del depósito de oxígeno|Oxygen tank repair
restaura l’estat del dipòsit al #%. no recarrega l’oxigen.|Restaura el depósito al #%. No repone oxígeno.|Restores the tank to #%. Does not refill oxygen.
# de ferro|# de hierro|# iron
regulador eficient|Regulador eficiente|Efficient regulator
redueix un #% el consum d’oxigen en exploració.|Reduce un #% el consumo de oxígeno al explorar.|Uses #% less oxygen while exploring.
reciclatge d’aire|Reciclaje de aire|Air recycling
redueix un #% el consum d’oxigen quan estàs aturat.|Reduce un #% el consumo de oxígeno en reposo.|Uses #% less oxygen when stationary.
# s de llum per bateria|# s de luz por batería|# s of light per battery
recanvi de càrrega per al feix de llum.|Batería de repuesto para la luz.|Spare battery for the light.
compra|Comprar|Buy
reparació del casc|Reparación del casco|Helmet repair
restaura l’estat del casc al #%. no recarrega la bateria.|Restaura el casco al #%. No recarga la batería.|Restores the helmet to #%. Does not recharge the battery.
protector antioxidant|Protector antioxidante|Rust guard
protector contra cristalls|Protector contra cristales|Crystal guard
visera estanca|Visera estanca|Sealed visor
visera antiratllades|Visera antirrayas|Scratchproof visor
pantalla contra partícules|Pantalla antipartículas|Particle shield
pantalla tèrmica|Pantalla térmica|Heat shield
redueix el desgast del casc quan fa calor.|Reduce el desgaste del casco por calor.|Reduces helmet wear in heat.
visera antigel|Visera antihielo|Anti-ice visor
redueix el desgast del casc en sales gelades.|Reduce el desgaste del casco en salas heladas.|Reduces helmet wear in icy rooms.
segellat del casc|Sellado del casco|Helmet seal
led de baix consum|LED de bajo consumo|Efficient LED
redueix un #% el consum de bateria del casc amb la llum encesa.|Reduce un #% el consumo de la luz del casco.|Helmet light uses #% less power.
òptica ampliada|Óptica ampliada|Extended optics
augmenta en # el radi de revelació mentre la llum és encesa.|Aumenta en # el radio visible con la luz encendida.|Adds # to visibility radius with the light on.
protecció estàndard|Protección estándar|Standard protection
reparació del vestit|Reparación del traje|Suit repair
restaura la integritat al #%.|Restaura la integridad al #%.|Restores integrity to #%.
vestit espacial reforçat|Traje espacial reforzado|Reinforced spacesuit
revestiment antioxidant|Revestimiento antioxidante|Rustproof coating
revestiment contra cristalls|Revestimiento anticristales|Crystal coating
membrana antipols|Membrana antipolvo|Dust membrane
teixit resistent a l’abrasió|Tejido antiabrasión|Abrasion-proof fabric
armadura de plaques ceràmiques|Armadura de placas cerámicas|Ceramic plate armor
aïllament tèrmic|Aislamiento térmico|Thermal insulation
redueix el desgast per calor.|Reduce el desgaste por calor.|Reduces heat damage.
aïllament criogènic|Aislamiento criogénico|Cryogenic insulation
redueix el desgast per fred.|Reduce el desgaste por frío.|Reduces cold damage.
segellat hidròfug|Sellado hidrófugo|Waterproof seal
# materials per jaciment en #.# s|# materiales por yacimiento en #.# s|# materials per deposit in #.# s
reparació d’eina de mineria|Reparación de herramienta minera|Mining tool repair
restaura l’estat de l’eina al #%.|Restaura la herramienta al #%.|Restores the tool to #%.
capçal de precisió|Cabezal de precisión|Precision head
permet extreure quars de les vetes cristal·lines.|Permite extraer cuarzo de vetas cristalinas.|Extract quartz from crystal veins.
capçal reforçat|Cabezal reforzado|Reinforced head
permet extreure magnetita de les vetes dures.|Permite extraer magnetita de vetas duras.|Extract magnetite from hard veins.
velocitat base|Velocidad base|Base speed
reparació de les botes|Reparación de botas|Boot repair
recupera l’estat i la velocitat.|Recupera el estado y la velocidad.|Restores condition and speed.
sola antioxidant|Suela antioxidante|Rustproof sole
sola contra cristalls|Suela anticristales|Crystal sole
sola amb juntes segellades|Suela con juntas selladas|Sealed sole
sola de cautxú reforçat|Suela de caucho reforzado|Reinforced rubber sole
sola amb blindatge ceràmic|Suela con blindaje cerámico|Ceramic sole
sola tèrmica|Suela térmica|Thermal sole
redueix el desgast sobre roca calenta i magma.|Reduce el desgaste sobre roca caliente y magma.|Reduces wear on hot rock and magma.
sola de drenatge|Suela de drenaje|Drainage sole
manté la velocitat en terreny inundat.|Mantiene la velocidad en zonas inundadas.|Maintains speed on flooded ground.
grampons|Crampones|Crampons
manté la velocitat i redueix el desgast sobre gel.|Mantiene la velocidad y reduce el desgaste sobre hielo.|Maintains speed and reduces wear on ice.
#.# s per escaneig|#.# s por escaneo|#.# s per scan
reparació de l’escàner|Reparación del escáner|Scanner repair
restaura l’estat al #%.|Restaura el estado al #%.|Restores condition to #%.
filtre espectral fèrric|Filtro espectral férrico|Ferric spectral filter
detecta la molsa i l’escarabat fèrrics.|Detecta el musgo y el escarabajo férricos.|Detects ferric moss and beetles.
filtre de bioluminescència|Filtro de bioluminiscencia|Bioluminescence filter
filtra la interferència bioluminescent del pas a les zones profundes.|Filtra la interferencia bioluminiscente en el paso a zonas profundas.|Filters bioluminescent interference on the way down.
bateria del projector de polsos|Batería del proyector de pulsos|Pulse projector battery
el projector usa un recanvi automàticament quan li falta càrrega per disparar.|El proyector usa un repuesto si no tiene carga para disparar.|The projector loads a spare when it cannot fire.
compra bateria|Comprar batería|Buy battery
reparació del projector|Reparación del proyector|Projector repair
restaura la integritat física del projector al #%. la càrrega és independent.|Restaura el proyector al #%. La carga es independiente.|Restores the projector to #%. Charge is separate.
repara projector|Reparar proyector|Repair projector
# dany|# daño|# damage
investiga nivell #|Investigar nivel #|Research level #
pols concentrat|Pulso concentrado|Focused pulse
+#% de dany; consumeix # d’energia per tret en lloc de #.|+#% de daño. Consume # de energía por disparo en vez de #.|+#% damage. Uses # energy per shot instead of #.
condensador eficient|Condensador eficiente|Efficient capacitor
consumeix # d’energia per tret en lloc de #, mantenint el dany.|Consume # de energía por disparo en vez de # sin perder daño.|Uses # energy per shot instead of # with the same damage.
redueix el desgast del casc per òxid.|Reduce el desgaste del casco por óxido.|Reduces helmet wear from rust.
redueix el desgast del casc per cristalls.|Reduce el desgaste del casco por cristales.|Reduces helmet wear from crystals.
redueix el desgast del casc per pols abissal.|Reduce el desgaste del casco por polvo abisal.|Reduces helmet wear from abyssal dust.
redueix el desgast del casc per pols del llindar.|Reduce el desgaste del casco por polvo del umbral.|Reduces helmet wear from threshold dust.
redueix el desgast del casc per partícules del nucli.|Reduce el desgaste del casco por partículas del núcleo.|Reduces helmet wear from core particles.
redueix el desgast del casc en sales inundades.|Reduce el desgaste del casco en salas inundadas.|Reduces helmet wear in flooded rooms.
redueix el desgast del vestit per òxid.|Reduce el desgaste del traje por óxido.|Reduces suit wear from rust.
redueix el desgast del vestit per cristalls.|Reduce el desgaste del traje por cristales.|Reduces suit wear from crystals.
redueix el desgast del vestit per pols abissal.|Reduce el desgaste del traje por polvo abisal.|Reduces suit wear from abyssal dust.
redueix el desgast del vestit per pols del llindar.|Reduce el desgaste del traje por polvo del umbral.|Reduces suit wear from threshold dust.
redueix el desgast del vestit per partícules del nucli.|Reduce el desgaste del traje por partículas del núcleo.|Reduces suit wear from core particles.
redueix el desgast del vestit en sales inundades.|Reduce el desgaste del traje en salas inundadas.|Reduces suit wear in flooded rooms.
redueix el desgast de les botes per òxid.|Reduce el desgaste de las botas por óxido.|Reduces boot wear from rust.
redueix el desgast de les botes per cristalls.|Reduce el desgaste de las botas por cristales.|Reduces boot wear from crystals.
redueix el desgast de les botes per pols abissal.|Reduce el desgaste de las botas por polvo abisal.|Reduces boot wear from abyssal dust.
redueix el desgast de les botes per pols del llindar.|Reduce el desgaste de las botas por polvo del umbral.|Reduces boot wear from threshold dust.
redueix el desgast de les botes per partícules del nucli.|Reduce el desgaste de las botas por partículas del núcleo.|Reduces boot wear from core particles.
escut actiu|Escudo activo|Shield active
reparació de l’escut|Reparación del escudo|Shield repair
recupera tota la integritat. l’escut no es regenera automàticament.|Recupera toda la integridad. El escudo no se regenera solo.|Restores full integrity. Shields do not regenerate.
repara escut|Reparar escudo|Repair shield
càrrega màxima #|Carga máxima #|Max charge #
camp reforçat|Campo reforzado|Reinforced field
redueix un #% el dany rebut mentre l’escut té càrrega.|Reduce un #% el daño recibido con carga.|Take #% less damage while charged.
manteniment optimitzat|Mantenimiento optimizado|Optimized maintenance
redueix el cost de reparar l’escut al taller de # a # ferro.|Reduce el coste de reparación del escudo de # a # de hierro.|Cuts shield repair cost from # to # iron.
# balises disponibles|# balizas disponibles|# beacons available
abast # u|Alcance # u|Range # u
reposició|Reposición|Restock
fabrica balisa|Fabricar baliza|Craft beacon
#/# escales disponibles|#/# escaleras disponibles|#/# ladders available
reposa escales|Reponer escaleras|Restock ladders
#/# reparacions disponibles|#/# reparaciones disponibles|#/# repairs available
reposa eines|Reponer herramientas|Restock tools
# dosis disponibles|# dosis disponibles|# doses available
compra medicaments|Comprar medicamentos|Buy medicine
#/# de càrrega|#/# de carga|#/# load
# u d’abast|# u de alcance|# u range
reparació del dron|Reparación del dron|Drone repair
millora del dron|Mejora del dron|Drone upgrade
reparació de la motxilla|Reparación de la mochila|Backpack repair
repara motxilla|Reparar mochila|Repair backpack
# operacions per lot|# operaciones por lote|# operations per batch
laboratori|Laboratorio|Laboratory
investigació permanent|Investigación permanente|Permanent research
motxilla + magatzem|Mochila + almacén|Backpack + storage
límit nv. #|Límite nv. #|Level cap #
avança més endins per ampliar-lo|Avanza más para ampliarlo|Go deeper to raise the cap
investigant|Investigando|Researching
augmenta la capacitat de l’escut.|Aumenta la capacidad del escudo.|Increases shield capacity.
sense recursos|Sin recursos|No resources
+# s de bateria i més abast de llum per nivell|+# s de batería y más alcance de luz por nivel|+# s battery and longer beam per level
millora la resistència del vestit.|Mejora la resistencia del traje.|Increases suit durability.
+# espais per nivell|+# espacios por nivel|+# slots per level
+# min de capacitat per nivell|+# min de capacidad por nivel|+# min capacity per level
desbloqueja un projector de polsos de nivell superior.|Desbloquea un proyector de pulsos superior.|Unlocks a higher-level pulse projector.
desbloqueja botes de nivell superior.|Desbloquea botas de nivel superior.|Unlocks higher-level boots.
millora el rendiment de l’eina de mineria.|Mejora el rendimiento de la herramienta minera.|Improves mining performance.
redueix el temps d’escaneig i el desgast.|Reduce el tiempo de escaneo y el desgaste.|Reduces scan time and wear.
+# unitats d’abast per nivell|+# unidades de alcance por nivel|+# range per level
+# ús per escala i nivell|+# uso por escalera y nivel|+# use per ladder per level
No et queden prou usos de l’escala per completar el descens.|No te quedan suficientes usos de la escalera para completar el descenso.|Not enough ladder uses left to complete the descent.
Falta espai a la motxilla i al magatzem|Falta espacio en la mochila y el almacén|Not enough room in backpack and storage
No tens prou minerals per a aquesta conversió|No tienes suficientes minerales para esta conversión|Not enough minerals for this conversion
Escull dos minerals diferents.|Elige dos minerales distintos.|Choose two different minerals.
més integritat recuperada per reparació|Más integridad por reparación|Restore more integrity per repair
més vida recuperada per dosi|Más salud por dosis|Restore more health per dose
augmenta l’abast i la capacitat de càrrega.|Aumenta el alcance y la capacidad de carga.|Increases range and carrying capacity.
augmenta les operacions per lot.|Aumenta las operaciones por lote.|Increases operations per batch.
augmenta la capacitat del magatzem.|Aumenta la capacidad del almacén.|Increases storage capacity.
límit per bioma|Límite por bioma|Biome limit
projecte de teletransport marcià|Proyecto de teletransporte marciano|Martian teleportation project
viatja als portals instal·lats|Viajar a portales instalados|Travel to installed portals
viatja|Viajar|Travel
instal·lació en un estrat visitat|Instalación en un estrato visitado|Install on a visited layer
compra i instal·la|Comprar e instalar|Buy and install
reparació de camp|Reparación de campo|Field repair
catàleg de l’expedició|Catálogo de expedición|Expedition catalog
fotografia de camp|Fotografía de campo|Field photo
torna al catàleg|Volver al catálogo|Back to catalog
expedició en pausa|Expedición en pausa|Expedition paused
el temps, l’oxigen, la bateria i els enemics estan aturats.|El tiempo, el oxígeno, la batería y los enemigos están en pausa.|Time, oxygen use, battery drain and enemies are paused.
generant expedició|Generando expedición|Generating expedition
preparant partida...|Preparando partida...|Preparing game...
galeries necessàries|Galerías necesarias|Required tunnels
sales connectades|Salas conectadas|Connected rooms
preparant generació|Preparando generación|Preparing generation
la partida actual es conservarà si falla la generació|Se conservará la partida actual si falla la generación|Your current game will be kept if generation fails
creant sales i galeries|Creando salas y galerías|Creating rooms and tunnels
distribuint sales|Distribuyendo salas|Placing rooms
intent #/#|Intento #/#|Attempt #/#
xarxa validada|Red validada|Network verified
preparant expedició i recursos|Preparando expedición y recursos|Preparing expedition and resources
compra reserva|Comprar reserva|Buy reserve
una escala|Una escalera|One ladder
trepant|Taladro|Drill
# materials en #.# s|# materiales en #.# s|# materials in #.# s
#% menys desgast|#% menos desgaste|#% less wear
pestanya investigació|Pestaña investigación|Research tab
lleugeres|Ligeras|Lightweight
escaneig en #.# s|Escaneo en #.# s|Scan in #.# s
−#.# d’estat|−#.# de estado|−#.# condition
#% menys desgast total del vestit|#% menos desgaste total del traje|#% less total suit wear
en millorar|Al mejorar|On upgrade
+# unitat disponible (fins al límit).|+# unidad disponible (hasta el límite).|+# unit available (up to the limit).
#/# recanvis d’eines per a reparació|#/# repuestos de reparación|#/# repair refills
recupera # punts de vida|Recupera # puntos de vida|Restores # health
recollida del magatzem|Recogida del almacén|Storage pickup
capacitat|Capacidad|Capacity
cap avaria activa|Sin averías activas|No active faults
a superfície|En superficie|On surface
consum aturat|Consumo detenido|Consumption paused
cap consum actiu|Sin consumo activo|No active drain
analitza relíquies|Analizar reliquias|Analyze relics
base marciana|Base marciana|Mars base
accés a coves disponible|Acceso a cuevas disponible|Cave access available
sincronitzant arxiu científic i dotació logística|Sincronizando archivo científico y suministros|Syncing science archive and supplies
verificant certificacions i configurant equipament|Verificando certificados y preparando equipo|Checking certificates and configuring gear
sistemes operatius|Sistemas operativos|Systems online
fa menys d’un minut|Hace menos de un minuto|Less than a minute ago
base exterior requerida|Se requiere la base exterior|Surface base required
sense ruta|Sin ruta|No route
ves al taller de superfície o a l’entrada d’un bioma|Ve al taller de superficie o a la entrada de un bioma|Visit the surface workshop or a biome entrance
bat. apagada|Bat. apagada|Batt. off
risc vital|Riesgo vital|Survival risk
risc # min # s|Riesgo # min # s|Risk # min # s
sala actual|Sala actual|Current room
explorada|Explorada|Explored
tasques|Tareas|Tasks
galeries tancades|Galerías cerradas|Closed tunnels
veta pendent de minar|Veta sin extraer|Unmined vein
astronauta|Astronauta|Astronaut
límit estimat|Límite estimado|Estimated limit
oxigen amb reserves|Oxígeno con reservas|Oxygen incl. reserves
propera comprovació|Próxima revisión|Next check
espai lliure|Espacio libre|Free space
segell certificat|Sello certificado|Certified seal
càrrega actual i reserves|Carga actual y reservas|Current charge and reserves
llum apagada|Luz apagada|Light off
unitats|Unidades|Units
usos|Usos|Uses
dosis|Dosis|Doses
progrés de l’estrat|Progreso del estrato|Layer progress
descobert|Descubierto|Discovered
base exterior|Base exterior|Surface base
xarxa de portals|Red de portales|Portal network
torna a estat|Volver a estado|Back to status
xarxa pendent d’activació|Red pendiente de activación|Network awaiting activation
el primer portal connectarà amb la superfície.|El primer portal conectará con la superficie.|The first portal connects to the surface.
analitza les relíquies a la base exterior.|Analiza las reliquias en la base exterior.|Analyze relics at the surface base.
sense portal|Sin portal|No portal
relíquies conegudes|Reliquias conocidas|Known relics
portals instal·lats|Portales instalados|Installed portals
aquí ◎|Aquí ◎|Here ◎
falten # relíquies per ampliar la capacitat.|Faltan # reliquias para ampliar la capacidad.|Find # more relics to increase capacity.
# plaça lliure|# plaza libre|# free slot
cost per portal|Coste por portal|Cost per portal
instal·lació des de la base exterior|Instalación desde la base exterior|Install at the surface base
estrat −# ◎|Estrato −# ◎|Layer −# ◎
capacitat màxima desbloquejada|Capacidad máxima desbloqueada|Max capacity unlocked
risc principal|Riesgo principal|Main risk
revisa|Revisar|Check
est|Este|East
projector recarregat|Proyector recargado|Projector reloaded
# bateries de recanvi|# baterías de repuesto|# spare batteries
previsió|Previsión|Forecast
oxigen del dipòsit|Oxígeno del depósito|Tank oxygen
# reserves d’oxigen|# reservas de oxígeno|# oxygen reserves
# h # min en total|# h # min en total|# h # min total
asfíxia|Asfixia|Suffocation
sense recuperar oxigen|Sin recuperar oxígeno|Without replenishing oxygen
fins a #%|Hasta el #%|Until #%
fins a esgotar energia|Hasta agotar la energía|Until stamina runs out
propera comprovació d’avaria|Próxima revisión de averías|Next fault check
# min # s de joc actiu|# min # s de juego activo|# min # s of active play
avaries actives|Averías activas|Active faults
equip amb desgast greu|Equipo con desgaste grave|Severely worn gear
estimació al ritme actual. el moviment, els danys, les reparacions i les reserves poden alterar els temps.|Estimación al ritmo actual. El movimiento, los daños, las reparaciones y las reservas pueden alterar los tiempos.|Estimates at the current rate. Movement, damage, repairs and reserves can change these times.
eines de reparació|Herramientas de reparación|Repair tools
fins a +# punts per reparació|Hasta +# puntos por reparación|Up to +# points per repair
escales|Escaleras|Ladders
dron de|Dron de|Supply
ves a la base|Ir a la base|Go to base
tots els biomes|Todos los biomas|All biomes
encara no has registrat espècies en aquest grup o bioma.|Aún no has registrado especies en este grupo o bioma.|No species recorded in this group or biome yet.
fotos|Fotos|Photos
mostres|Muestras|Samples
# pendents|# pendientes|# pending
# lliurades|# entregadas|# delivered
millor profunditat|Mejor profundidad|Deepest layer
propera fita|Próximo logro|Next milestone
+# balisa inicial|+# baliza inicial|+# starting beacon
fita desconeguda|Logro desconocido|Unknown milestone
més fites per descobrir|Más logros por descubrir|More milestones to discover
a mesura que aprofundeixis|Al alcanzar mayor profundidad|As you go deeper
demanar subministraments|Pedir suministros|Request supplies
recollir del magatzem|Recoger del almacén|Collect from storage
Recollir|Recoger|Collect
Enviar|Enviar|Send
Envia al magatzem|Enviar al almacén|Send to storage
# a la motxilla|# en la mochila|# in backpack
# al magatzem|# en el almacén|# in storage
Falten recursos a la motxilla|Faltan recursos en la mochila|Not enough resources in backpack
Falten recursos al magatzem|Faltan recursos en el almacén|Not enough resources in storage
Sense espai al magatzem|Sin espacio en el almacén|Storage full
Motxilla buida|Mochila vacía|Backpack empty
Magatzem #/#|Almacén #/#|Storage #/#
Dron cap al magatzem|Dron hacia el almacén|Drone heading to storage
Magatzem +#|Almacén +#|Storage +#
# unitats|# unidades|# units
Càrrega #/#|Carga #/#|Cargo #/#
Tria almenys un objecte|Elige al menos un objeto|Select at least one item
No s’ha pogut desar el moviment del magatzem|No se ha podido guardar la transferencia|Could not save the storage transfer
dosi de medicament|Dosis de medicamento|Medicine dose
disponible amb el dron de nivell #|Disponible con el dron de nivel #|Requires level # drone
envia la comanda|Enviar pedido|Send order
fora d’abast|Fuera de alcance|Out of range
ferro a la motxilla #|Hierro en la mochila #|Iron in pack #
# ferro/u|# hierro/u|# iron each
màxim #|Máximo #|Maximum #
no hi cap|No cabe|No space
contingut del cadàver|Contenido del cadáver|Body inventory
tria què vols recuperar|Elige qué recuperar|Choose what to recover
portes|Llevas|Carrying
= nv. #|= Nv. #|= Lv. #
ja el tens|Ya lo tienes|Already owned
conserves el millor equip. recuperar-ho tot buida el cadàver.|Conservas el mejor equipo. Recuperar todo vacía el cadáver.|Keep the best gear. Recovering everything empties the body.
marca recursos i millores|Marcar recursos y mejoras|Select resources and upgrades
recupera la selecció|Recuperar selección|Recover selection
recupera-ho tot|Recuperar todo|Recover all
recupera la selecció (#)|Recuperar selección (#)|Recover selection (#)
eina malmesa|Herramienta dañada|Damaged tool
usos després de reparar|Usos tras reparar|Uses after repair
medicament pres|Medicamento tomado|Medicine taken
reserva d’oxigen utilitzada|Reserva de oxígeno utilizada|Oxygen reserve used
bateria del casc substituïda|Batería del casco sustituida|Helmet battery replaced
sense eines|Sin herramientas|No tools
repara al taller|Reparar en el taller|Repair at workshop
atenció|Atención|Warning
casc esquerdat|Casco agrietado|Cracked helmet
esquerdat|Agrietado|Cracked
plena|Llena|Full
risc # h # min|Riesgo # h # min|Risk # h # min
motxilla avariada|Mochila averiada|Damaged backpack
avariat|Averiado|Broken
avariada|Averiada|Broken
visor esquerdat|Visor agrietado|Cracked visor
# min # s en total|# min # s en total|# min # s total
compra reserves d’oxigen a equip i millores|Compra reservas de oxígeno en Equipo y mejoras|Buy oxygen reserves in Gear & upgrades
risc crític|Riesgo crítico|Critical risk
risc # s|Riesgo # s|Risk # s
canvi automàtic|Cambio automático|Auto-reload
últim recanvi|Último repuesto|Last spare
en queda #|Queda #|# left
en queden #|Quedan #|# left
bateria del casc esgotada|Batería del casco agotada|Helmet battery depleted
# de recanvi|# de repuesto|# spare
sense recanvi|Sin repuesto|No spare
sala en exploració|Sala en exploración|Exploring room
galeria|Galería|Tunnel
foscor sense recanvis|Oscuridad sin repuestos|Darkness with no spares
encén el llum del casc|Enciende la luz del casco|Turn on the helmet light
a l’abast|Al alcance|In range
hi cap|Cabe|Fits
falta ferro|Falta hierro|Not enough iron
tens # (motxilla + magatzem) i en necessites #|Tienes # (mochila + almacén) y necesitas #|You have # (pack + storage) and need #
espais|Espacios|Slots
espais ocupats|Espacios ocupados|Slots used
lliures|Libres|Free
sales|Salas|Rooms
Galeries|Galerías|Tunnels
boques|Bocas|Exits
contactes|Contactos|Contacts
contacte|Contacto|Contact
bioma|Bioma|Biome
Llum|Luz|Light
reserva|Reserva|Reserve
reserves|Reservas|Reserves
recanvi|Repuesto|Spare
recanvis|Repuestos|Spares
materials|Materiales|Materials
disp.|Disp.|Avail.
ús|Uso|Use
dosi|Dosis|Dose
trasllat|Traslado|Transfer
descans|Descanso|Rest
Fins a la sortida|Hasta la salida|To exit
Nord|Norte|North
Oest|Oeste|West
Sud|Sur|South
bateria esgotada|Batería agotada|Battery depleted
Llum encesa|Luz encendida|Light on
Fuita a la vàlvula|Fuga en la válvula|Valve leak
Vestit perforat|Traje perforado|Punctured suit
Sola trencada|Suela rota|Broken sole
Escàner malmès|Escáner dañado|Damaged scanner
Progrés|Progreso|Progress
★ PROGRÉS|★ PROGRESO|★ PROGRESS
Progrés per profunditat|Progreso por profundidad|Depth progression
La profunditat màxima assolida determina els subministraments inicials de cada expedició i fins a quin nivell pots investigar.|La profundidad máxima alcanzada determina los suministros iniciales de cada expedición y hasta qué nivel puedes investigar.|The deepest layer you reach determines your starting supplies for each expedition and the highest level you can research.
Profunditat màxima · Estrat −%d|Profundidad máxima · Estrato −%d|Deepest layer · −%d
Investigació fins al nivell %d|Investigación hasta el nivel %d|Research up to level %d
Investigació desbloquejada fins al nivell %d|Investigación desbloqueada hasta el nivel %d|Research unlocked up to level %d
Completa|Completa|Complete
Sortida|Salida|Exit
Porta|Puerta|Door
Portal|Portal|Portal
Anul·la|Cancelar|Cancel
Acceptar|Aceptar|Accept
Anar a la base|Ir a la base|Go to base
Puja a l’estrat -#|Subir al estrato -#|Ascend to layer -#
Dades|Datos|Data
Cavernes cristal·lines|Cavernas cristalinas|Crystal caverns
Galeries glacials|Galerías glaciales|Glacial tunnels
Jardins subterranis|Jardines subterráneos|Underground gardens
Abisme biològic|Abismo biológico|Biological abyss
El Llindar|El Umbral|The Threshold
El Nucli|El Núcleo|The Core
Cal el filtre espectral fèrric|Se requiere filtro espectral férrico|Ferric spectral filter required
Reserva O₂|Reserva O₂|O₂ reserve
Per recórrer|Por recorrer|Unexplored
Galeria tancada|Galería cerrada|Closed tunnel
A la superfície|En la superficie|On surface
Redueix|Reduce|Reduce
Preu|Precio|Price
Falta oxigen|Falta oxígeno|Low oxygen
Espais lliures|Espacios libres|Free slots
Desar|Guardar|Save
Reinicia|Reiniciar|Restart
Torna al mapa|Volver al mapa|Back to map
Torna a la superfície|Volver a la superficie|Return to surface
Accedeix a les coves|Entrar en las cuevas|Enter caves
Entra a les coves|Entrar en las cuevas|Enter caves
Inicia expedició|Iniciar expedición|Start expedition
Nova expedició|Nueva expedición|New expedition
Amunt|Arriba|Up
Avall|Abajo|Down
Entrar|Entrar|Enter
Sortir|Salir|Exit
Actiu ara|Activo ahora|Active now
Inactiu|Inactivo|Inactive
Pendent|Pendiente|Pending
Disponible|Disponible|Available
No disponible|No disponible|Unavailable
A la base exterior|En la base exterior|At surface base
Reparar|Reparar|Repair
Cancel|Cancelar|Cancel
Desa i surt|Guardar y salir|Save and quit
Vols desar la partida activa i sortir del joc?|¿Quieres guardar la partida activa y salir del juego?|Save the current game and quit?
Partides|Partidas|Games
Morts|Muertes|Deaths
Rècord|Récord|Record
Operacions|Operaciones|Operations
Sense contacte|Sin contacto|No contact
Sense senyal|Sin señal|No signal
Nord-est|Noreste|Northeast
Nord-oest|Noroeste|Northwest
Sud-est|Sureste|Southeast
Sud-oest|Suroeste|Southwest
Trànsit entre sales|Tránsito entre salas|Between rooms
Escaneig|Escaneo|Scan
Flora pendent d’analitzar|Flora por analizar|Flora awaiting analysis
Fauna pendent d’observar|Fauna por observar|Fauna awaiting observation
Equip preparat|Equipo preparado|Gear ready
Partida local|Partida local|Local game
Desament automàtic|Guardado automático|Autosave
Partida desada.|Partida guardada.|Game saved.
No s’ha pogut desar la partida.|No se ha podido guardar la partida.|Could not save game.
No s’ha pogut desar la partida activa.|No se ha podido guardar la partida activa.|Could not save the current game.
No s’ha pogut crear el perfil.|No se ha podido crear el perfil.|Could not create profile.
La partida no es pot carregar o té un format incompatible.|No se puede cargar la partida o su formato es incompatible.|The save could not be loaded or is incompatible.
Perfil creat i partida desada: %s|Perfil creado y partida guardada: %s|Profile created and game saved: %s
Escriu un nom per al perfil.|Escribe un nombre para el perfil.|Enter a profile name.
Aquest perfil ja existeix. El pots carregar de la llista.|Este perfil ya existe. Puedes cargarlo desde la lista.|This profile already exists. Load it from the list.
Perfil eliminat.|Perfil eliminado.|Profile deleted.
No s’han pogut eliminar tots els fitxers del perfil.|No se han podido eliminar todos los archivos del perfil.|Not all profile files could be deleted.
Vols eliminar «%s»? S’esborraran la partida, la còpia de reserva, les fites, l’historial, el catàleg biològic i les fotos. Aquesta acció és irreversible.|¿Eliminar «%s»? Se borrarán la partida, la copia de seguridad, los logros, el historial, el catálogo biológico y las fotos. Esta acción es irreversible.|Delete “%s”? The save, backup, achievements, history, biological catalog and photos will be deleted. This cannot be undone.
Torna a la base de superfície abans del trasllat.|Vuelve a la base de superficie antes del traslado.|Return to the surface base before transferring.
No s’ha pogut desar la partida abans de reiniciar.|No se ha podido guardar antes de reiniciar.|Could not save before restarting.
No s’ha pogut desar la run nova. S’ha recuperat l’expedició anterior.|No se ha podido guardar la nueva partida. Se ha recuperado la expedición anterior.|Could not save the new run. Your previous expedition has been restored.
Magatzem de perfil|Almacén del perfil|Profile storage
Els recursos dipositats es conserven entre expedicions.|Los recursos depositados se conservan entre expediciones.|Stored resources carry over between expeditions.
Recurs|Recurso|Resource
Quantitat|Cantidad|Amount
Diposita|Depositar|Deposit
Retira|Retirar|Withdraw
Diposita tot|Depositar todo|Deposit all
Recupera tot|Recuperar todo|Withdraw all
Límit bioma|Límite de bioma|Biome limit
Millora nivell #|Mejorar nivel #|Upgrade level #
Refinadora de minerals|Refinería de minerales|Mineral refinery
Conversió completada|Conversión completada|Conversion complete
Converteix|Convertir|Convert
Tria el mineral d’origen i el que vols obtenir.|Elige el mineral de origen y el que quieres obtener.|Choose the input and output minerals.
Consumeix|Consume|Input
Obté|Obtiene|Output
Màxim # operacions|Máximo # operaciones|Maximum # operations
A la motxilla|En la mochila|In backpack
Escull dos minerals diferents.|Elige dos minerales distintos.|Choose two different minerals.
Habitació de descans|Sala de descanso|Rest area
Energia disponible|Energía disponible|Available stamina
Descansar recupera tota l’energia.|Descansar recupera toda la energía.|Resting restores all stamina.
Descansa|Descansar|Rest
Límit màxim desbloquejat|Límite máximo desbloqueado|Maximum limit unlocked
Tot investigat|Todo investigado|Research complete
Límit de bioma|Límite de bioma|Biome cap
Nivell màxim|Nivel máximo|Max level
Completat|Completado|Completed
Invertir|Invertir|Invest
Fabrica millora|Fabricar mejora|Craft upgrade
Casc millorat i reparat|Casco mejorado y reparado|Helmet upgraded and repaired
Dipòsit d’oxigen millorat i reparat|Depósito de oxígeno mejorado y reparado|Oxygen tank upgraded and repaired
Eines de reparació reposades|Herramientas de reparación repuestas|Repair tools restocked
Reparació de camp completada|Reparación de campo completada|Field repair complete
Fotografiada|Fotografiada|Photographed
Fotografia pendent|Fotografía pendiente|Photo pending
Fauna nova|Fauna nueva|New fauna
Flora nova|Flora nueva|New flora
Espècie|Especie|Species
Acosta't a la sala del portal|Acércate a la sala del portal|Move closer to the portal room
Torna a la sala de la base per obrir Equip i millores|Vuelve a la base para abrir Equipo y mejoras|Return to the base room to open Gear & upgrades
Eina avariada|Herramienta averiada|Broken tool
Repara-la per continuar|Repárala para continuar|Repair it to continue
Extracció aturada|Extracción detenida|Mining paused
Il·lumina la veta|Ilumina la veta|Light up the vein
Repara-la al taller|Repárala en el taller|Repair it at the workshop
Balisa fabricada|Baliza fabricada|Beacon crafted
Reserva d’oxigen fabricada|Reserva de oxígeno fabricada|Oxygen reserve crafted
Vestit espacial millorat|Traje espacial mejorado|Spacesuit upgraded
Viatge ràpid entre estrats|Viaje rápido entre estratos|Fast travel between layers
Prepara equipament|Preparar equipo|Prepare gear
Vols tornar a la base de superfície mitjançant el portal?|¿Volver a la base de superficie por el portal?|Return to the surface base through the portal?
Vols viatjar directament a l'estrat −%d (%s)?|¿Viajar directamente al estrato −%d (%s)?|Travel directly to layer −%d (%s)?
Trajecte|Trayecto|Route
Arribada|Llegada|Arrival
Cost|Coste|Cost
Estrats|Estratos|Layers
# s d'oxigen i fins a # s de bateria.|# s de oxígeno y hasta # s de batería.|# s of oxygen and up to # s of battery.
No descobriràs sales noves ni evitaràs els requisits dels biomes pendents.|No descubrirás salas nuevas ni evitarás los requisitos de los biomas pendientes.|You will not discover new rooms or skip biome requirements.
Fabricar|Fabricar|Craft
Fabrica|Fabricar|Craft
Ven|Vender|Sell
Compra i activa|Comprar y activar|Buy and activate
Desactiva|Desactivar|Deactivate
Últim incident|Último incidente|Last incident
Sense consum actiu|Sin consumo activo|No active drain
Salut de l’explorador|Salud del explorador|Explorer health
Fuita d’oxigen|Fuga de oxígeno|Oxygen leak
Vàlvula del dipòsit|Válvula del depósito|Tank valve
Emergència|Emergencia|Emergency
Fuita greu d’oxigen i pèrdua contínua d’integritat. Repara el vestit amb la caixa d’eines o al taller.|Fuga grave de oxígeno y pérdida continua de integridad. Repara el traje con la caja de herramientas o en el taller.|Severe oxygen leak and ongoing damage. Repair your suit with the toolbox or at the workshop.
Perds oxigen més de pressa. Repara el dipòsit amb la caixa d’eines o al taller.|Pierdes oxígeno más rápido. Repara el depósito con la caja de herramientas o en el taller.|Oxygen drains faster. Repair the tank with the toolbox or at the workshop.
Requereix filtre|Necesita filtro|Filter required
Temps|Tiempo|Time
Darrera fase|Última fase|Last phase
La partida anterior es conserva.|Se conserva la partida anterior.|Your previous game has been kept.
No s'ha pogut generar una xarxa connectada.|No se ha podido generar una red conectada.|Could not generate a connected network.
Perforat|Perforado|Punctured
Fuita|Fuga|Leak
Malmeses|Dañadas|Damaged
Malmès|Dañado|Damaged
Lliure|Libre|Free
# de # espais lliures|# de # espacios libres|# of # slots free
Sense límit previst|Sin límite previsto|No limit expected
Protecció de l’escut|Protección del escudo|Shield protection
Obre el diagnòstic|Abrir diagnóstico|Open diagnostics
Integritat del projector de polsos|Integridad del proyector de pulsos|Pulse projector integrity
Atura’t per recuperar energia fins al 30% i tornar a córrer. Descansa a la base per arribar al 100%.|Detente para recuperar energía hasta el 30% y volver a correr. Descansa en la base para llegar al 100%.|Stand still to recover up to 30% energy and run again. Rest at the base to reach 100%.
ESGOTAMENT · Atura’t fins al 30% per tornar a córrer|AGOTAMIENTO · Detente hasta el 30% para volver a correr|EXHAUSTED · Stand still until 30% to run again
Encén o apaga la llum del casc. + indica les bateries de recanvi.|Enciende o apaga la luz del casco. + indica las baterías de repuesto.|Toggle the helmet light. + indicates spare batteries.
+ indica les reserves d’oxigen disponibles.|+ indica las reservas de oxígeno disponibles.|+ shows available oxygen reserves.
Confirma el descens quan siguis al costat de l’accés|Confirma el descenso junto al acceso|Confirm descent near the entrance
Alterna entre el HUD complet i el minimalista|Alterna entre la vista completa y la minimalista|Switch between full and minimal HUD
Canvi manual opcional. Al #% es farà automàticament.|Cambio manual opcional. Al #% se hará automáticamente.|Optional manual replacement. Automatic at #%.
Estudi dels fragments|Estudio de los fragmentos|Fragment analysis
Ressonància cristal·lina|Resonancia cristalina|Crystal resonance
Estabilització del salt|Estabilización del salto|Jump stabilization
Disponible a la base de superfície.|Disponible en la base de superficie.|Available at the surface base.
Fases|Fases|Phases
Descobreix tres relíquies per descobrir la tecnologia.|Encuentra tres reliquias para descubrir la tecnología.|Find three relics to discover the technology.
Falten # relíquies|Faltan # reliquias|# relics needed
Analitza les tres primeres relíquies|Analiza las tres primeras reliquias|Analyze the first three relics
per descobrir la tecnologia.|para descubrir la tecnología.|to discover the technology.
Analitza les tres relíquies|Analiza las tres reliquias|Analyze all three relics
Finança aquesta fase|Financiar esta fase|Fund this phase
El primer portal instal·lat connecta amb la superfície.|El primer portal conecta con la superficie.|The first portal links to the surface.
Investigació completada|Investigación completada|Research complete
Cap estrat visitat|Ningún estrato visitado|No visited layers
Ja instal·lat|Ya instalado|Already installed
Trasllada el portal de −%d a −%d gratis|Traslada el portal de −%d a −%d gratis|Move portal from −%d to −%d for free
Motxilla / Cost|Mochila / Coste|Pack / Cost
Recerca a la superfície|Investigación en la superficie|Research on the surface
Instal·lació a qualsevol base|Instalación en cualquier base|Install at any base
Límit de portals assolit|Límite de portales alcanzado|Portal limit reached
Atura’t a la base|Detente en la base|Stop at the base
Ves a una base per instal·lar|Ve a una base para instalar|Go to a base to install
Completa primer la investigació|Completa primero la investigación|Complete research first
Necessites # relíquies per al primer portal|Necesitas # reliquias para el primer portal|You need # relics for the first portal
Falten relíquies|Faltan reliquias|Missing relics
Tecnologia de teletransport descoberta|Tecnología de teletransporte descubierta|Teleport technology discovered
Inverteix recursos per desenvolupar-la|Invierte recursos para desarrollarla|Invest resources to develop it
Recerca del portal|Investigación del portal|Portal research
Fase #/# completada|Fase #/# completada|Phase #/# complete
Tecnologia desenvolupada|Tecnología desarrollada|Technology developed
Cal una quarta relíquia per construir|Se necesita una cuarta reliquia para construir|A fourth relic is needed to build
Portal instal·lat a l'estrat −#|Portal instalado en el estrato −#|Portal installed on layer −#
Viatge ràpid completat|Viaje rápido completado|Fast travel complete
Caminant cap a la base del bioma|De camino a la base del bioma|Walking to biome base
Caminant cap a la pujada|De camino a la subida|Walking to ascent
Caminant cap a la baixada|De camino a la bajada|Walking to descent
Torna al menú|Volver al menú|Back to menu
Fins al #%|Hasta el #%|Until #%
Reserves d’oxigen|Reservas de oxígeno|Oxygen reserves
Sense bateria|Sin batería|No battery
Desgast|Desgaste|Wear
Punts|Puntos|Points
Disponible només a la base exterior.|Disponible solo en la base exterior.|Only available at the surface base.
Fora de servei|Fuera de servicio|Out of order
Tots els estrats|Todos los estratos|All layers
Última expedició|Última expedición|Last expedition
Resum|Resumen|Summary
En curs|En curso|In progress
Per descobrir|Por descubrir|Undiscovered
Pendent d’anàlisi|Pendiente de análisis|Awaiting analysis
Comanda al dron|Pedido al dron|Drone order
Cost per unitat|Coste por unidad|Unit cost
Desconegut|Desconocido|Unknown
Desconeguda|Desconocida|Unknown
Descoberta|Descubierta|Discovered
Desbloquejat|Desbloqueado|Unlocked
Bloquejat|Bloqueado|Locked
Entrada a les coves|Entrada a las cuevas|Cave entrance
Data|Fecha|Date
Punt de recerca|Punto de investigación|Research point
Llum del casc|Luz del casco|Helmet light
Descansar|Descansar|Rest
Recull la càrrega|Recoger carga|Collect cargo
Veure equip|Ver equipo|View gear
Instal·la|Instalar|Install
Equip pendent|Equipo pendiente|Pending gear
Fita desbloquejada|Logro desbloqueado|Achievement unlocked
Acaba l’acció en curs abans de retirar les pedres|Termina la acción antes de retirar las piedras|Finish your current action before clearing rocks
Analitza les relíquies|Analizar las reliquias|Analyze relics
Analitza les tres primeres relíquies. L’anàlisi no les consumeix.|Analiza las tres primeras reliquias. El análisis no las consume.|Analyze the first three relics. Analysis does not consume them.
Apropa’t a la galeria bloquejada|Acércate a la galería bloqueada|Approach the blocked tunnel
Apropant-te a la veta|Acercándote a la veta|Approaching vein
Arriba a una sala per inspeccionar-la|Entra en una sala para inspeccionarla|Enter a room to inspect it
Balisa recuperada|Baliza recuperada|Beacon recovered
Bateria de polsos comprada|Batería de pulsos comprada|Pulse battery purchased
Bateria del casc comprada|Batería del casco comprada|Helmet battery purchased
Botes reparades|Botas reparadas|Boots repaired
Cal adquirir|Necesitas comprar|Purchase required
Caminant cap a l’accés|De camino al acceso|Walking to entrance
Caminant cap al despreniment|De camino al derrumbe|Walking to rockfall
Cap camí transitable fins a l’accés|No hay ruta hasta el acceso|No path to entrance
Cap camí transitable fins a les roques|No hay ruta hasta las rocas|No path to the rocks
Cap destinació disponible|Ningún destino disponible|No destination available
Cap pas transitable per aquesta galeria|No hay paso por esta galería|No way through this tunnel
Cap ruta per galeries recorregudes|No hay ruta por galerías exploradas|No route through explored tunnels
Casc reparat|Casco reparado|Helmet repaired
Depredador abatut|Depredador abatido|Predator defeated
Dipòsit d’oxigen reparat|Depósito de oxígeno reparado|Oxygen tank repaired
Eina de mineria reparada|Herramienta minera reparada|Mining tool repaired
Escales reposades|Escaleras repuestas|Ladders replenished
Escut reparat|Escudo reparado|Shield repaired
Espera que s’assenti la pols per retirar les pedres a mà|Espera a que se asiente el polvo antes de retirar las piedras a mano|Wait for the dust to settle before clearing rocks by hand
Foto desada al catàleg|Foto guardada en el catálogo|Photo saved to catalog
Galeria a les fosques|Galería a oscuras|Dark tunnel
No s’ha pogut arribar al despreniment|No se ha podido llegar al derrumbe|Could not reach rockfall
No s’ha pogut capturar la foto|No se ha podido tomar la foto|Could not take photo
Picant les roques|Picando las rocas|Breaking rocks
Projector reparat|Proyector reparado|Projector repaired
S’ha desfet l’última acció del taller|Se ha deshecho la última acción del taller|Last workshop action undone
Surt d'inspecció per moure't entre sales|Sal de la inspección para moverte entre salas|Exit inspection to move between rooms
Tornant a la sala|Volviendo a la sala|Returning to room
Totes les fites de profunditat assolides|Todos los objetivos de profundidad alcanzados|All depth milestones reached
Travessant la galeria|Cruzando la galería|Crossing tunnel
Última acció|Última acción|Last action
Vestit espacial reparat|Traje espacial reparado|Spacesuit repaired
Instal·lant llum|Instalando luz|Installing light
Materials recuperats|Materiales recuperados|Materials recovered
Màxim|Máximo|Maximum
Tornant al marcador pels camins coneguts|Volviendo al marcador por caminos conocidos|Returning to marker via known routes
Obre la fitxa de l’equip|Abrir ficha de equipo|Open equipment details
Expedicions|Expediciones|Expeditions
Expedició|Expedición|Expedition
Rècord de profunditat|Récord de profundidad|Depth record
Inici|Inicio|Start
Final|Fin|End
Mort|Muerte|Death
Relíquia recuperada|Reliquia recuperada|Relic recovered
Relíquia marciana pendent de recuperar|Reliquia marciana por recuperar|Martian relic awaiting recovery
Vestigi antic|Vestigio antiguo|Ancient remains
Accés a l’estrat −#|Acceso al estrato −#|Access to layer −#
Accés al següent estrat|Acceso al siguiente estrato|Access to next layer
Un cop abandonis el sector, ja no podràs recuperar el material que hi deixis.|Al abandonar el sector no podrás recuperar el material que dejes atrás.|Once you leave this sector, you cannot recover anything left behind.
El protocol de seguretat aeroespacial exigeix desmantellar les millores experimentals abans del vol. Conservaràs els certificats i les reserves del magatzem. Les relíquies es quedaran al sector.|El protocolo de seguridad aeroespacial exige desmontar las mejoras experimentales antes del vuelo. Conservarás los certificados y las reservas del almacén. Las reliquias se quedarán en el sector.|Flight safety rules require dismantling experimental upgrades before takeoff. You keep your certificates and stored supplies. Relics stay in this sector.
L’anàlisi orbital confirma la presència d’òxids de ferro a la superfície. L’entorn inicial és Coves oxidades. La xarxa subterrània de la nova regió està per cartografiar.|El análisis orbital confirma óxidos de hierro en la superficie. Empezarás en Cuevas oxidadas. Falta cartografiar la red subterránea de la nueva región.|Orbital scans confirm iron oxides on the surface. You start in the Oxidized caves. The underground network in this region is uncharted.
Reciclatge|Reciclaje|Recycling
# ferro, # quars, # magnetita (subjecte a espai al magatzem).|# hierro, # cuarzo, # magnetita (según espacio en el almacén).|# iron, # quartz, # magnetite (subject to storage space).
"""
