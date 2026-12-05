# Prototip independent de sala predissenyada

Obrir `scenes/test_predefined_oxidized_room.tscn` i executar amb F6. R canvia la llavor de la galeria; M mostra la màscara; Esc torna al joc. No reemplaça cap script existent.

Una sola sala gràfica reutilitzada dues vegades. Capa terra, parets, coberta i frontal (oclusió), totes amb el mateix canvas i ancoratge. La geometria és un traçat manual provisional del concepte aprovat, amb els trams externs de galeria retallats. Els arcs pintats originals poden continuar visibles; no són connexions funcionals. El test reutilitza `WorldGenerator._make_corridor`, `gallery_width_at` i `_build_masks` del ZIP CODI(4), però utilitza un renderitzat simplificat de galeria i una obertura gràfica local, no tot el renderer principal. No incorpora moviment ni boira. Requereix V4 amb les textures d'Oxidades. No s'ha executat Godot en aquest entorn; validar compilació, encaix i màscares abans de migrar al joc.
