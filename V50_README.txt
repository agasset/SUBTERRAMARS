SUBTERRA: MARS V50 - PATCH DE PROVA (sobre V49)

Correccions incloses:
- Mapa esquematic: contorns i connexions, sense les imatges de les sales ni galeries.
- Dibuix principal: eliminen quads blancs en cami de fallback; els PNG originals es continuen utilitzant quan existeix art_gallery_id.
- Optimitzacio: cache de mides de textures en el generador escalonat.
- Metadades: sockets no connectats registrats com sealed_sockets_v50.

Limitacions importants:
- Les boques sense connexio es marquen amb runa provisional; falta preparar sprites de boca col.lapsada propis de cada sala.
- Quan el generador escalonat no pot fer 20 sales, encara aplica fallback de la generacio antiga, visible com a galeria texturada simplificada; no com a PNG.
- Les entrades dels assets continuen aproximades; no s'ha certificat alineacio pixel-perfect.
- Pantalla de progres real per fases NO implementada en aquest patch.
- No s'ha executat Godot en aquest entorn.

Fes copia i extreu el ZIP sobre Projectes/SubterraMars. Prova amb RUN NOVA.
