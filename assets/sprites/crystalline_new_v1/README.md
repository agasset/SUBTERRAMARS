# Cavernes cristal·lines — recursos nous v1

Generats el 28/11/2026 amb l'eina integrada image_gen, habilitat imagegen. Originals copiats sense retocar. Encara no assignats al renderer: cal revisar alfa, halo, escala i contacte al terra abans d'integrar-los al visor.

- geoda_oberta.png: geoda oberta amb interior de quars blanc/cian.
- ventall_quars.png: grup asimètric de cinc prismes sobre pissarra.
- aflorament_vetes.png: roca baixa amb dipòsits minerals seguint l'estratificació.

Prompt base exacte:

Use case: stylized-concept. Asset type: individual transparent sprite for SUBTERRA MARS 2D isometric pixel art cave exploration. Orthographic isometric view from above matching a 0.57 vertical ground ratio. Crisp hand placed pixel clusters, restrained granular stone texture, game sprite readable at 80 pixels, no photorealism. Blue grey slate stone base, pale quartz and muted turquoise mineral, soft warm overhead key and cool crystal reflected light. One centered standalone object fully visible with generous transparent padding, true alpha background. Small grounded irregular stone footprint, no floor tile, no landscape, no labels, no border, no UI, no drop shadow outside footprint, no bloom fog, no orange lava.

Sufixos exactes de cada crida:

1. Subject: a broken-open round geode resting on its side, rough dark slate shell, hollow interior lined with short white and pale cyan crystal teeth, irregular asymmetrical natural fracture. Low broad silhouette.
2. Subject: an asymmetrical fan cluster of five hexagonal quartz prisms growing out of fractured slate, one tall slanted translucent pale cyan prism, smaller milky white and muted turquoise crystals. Compact natural uneven stone base. Distinctive readable silhouette.
3. Subject: a low stepped outcrop of fractured blue grey slate, embedded narrow milky quartz seams and small pale turquoise crystal flecks following its bedding, mineral staining integrated into rock rather than luminous lines. Broad asymmetrical silhouette, no tall crystal spikes.

## Integració 28/11/2026

Els tres originals s'utilitzen ara al visor cristal·lí via scripts/crystal_new_props.gd. AtlasTexture amb regió de silueta calculada una vegada a alfa >=0.5, marge de dos píxels i proporció original; cap píxel del PNG original canviat. El RGB de la boira que mostra la previsualització és majoritàriament alfa zero: el compositor no el dibuixa. Dos intents d'edició amb image_gen no aportaven millora i no substitueixen els originals. Quars per gemmes/jaciments, geoda per singularitats/algunes roques i aflorament per altres roques. Mides derivades de la petjada existent, ancoratge inferior 0.97. Campanya intacta.
