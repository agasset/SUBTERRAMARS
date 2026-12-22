# Doblatge de SUBTERRA: MARS

## Per a qui grava

Obre la carpeta del teu personatge dins de [ca/actors](ca/actors). Obre el fitxer **guio.tsv** amb un full de càlcul. Tria UTF-8 i tabuladors si et demana el format. Cada fila indica el nom del fitxer, la durada màxima recomanada en segons i la frase. Els temps són orientatius. Prioritza que la frase soni natural.

1. Grava una frase per fitxer, amb un marge de silenci curt al principi i al final. Lliura la veu neta, sense música, reverberació ni efectes de ràdio.
2. Exporta en WAV PCM, mono, 16 bits, a 44,1 o 48 kHz. Conserva el nom exacte i els zeros inicials. Crea la subcarpeta de l’escena si encara no existeix.
3. Per escoltar la interpretació provisional, busca el mateix camí dins de [ca/ia](ca/ia). Pots tornar només les preses que hagis gravat.

Per exemple, la desena intervenció d’El despertar de l’Elena correspon a [ca/ia/elena/despertar/10.wav](ca/ia/elena/despertar/10.wav). Desa la nova presa a `ca/actors/elena/despertar/10.wav`.

## Repartiment

| Guió | Direcció de veu |
|---|---|
| [Daniel](ca/actors/daniel/guio.tsv) | Comandant. Transmet calma fins i tot quan la ràdio falla. |
| [Elena](ca/actors/elena/guio.tsv) | Geòloga. Curiositat i incredulitat davant la llum. |
| [Kenji](ca/actors/kenji/guio.tsv) | Enginyer. Precís, amb dubtes creixents. |
| [Amara](ca/actors/amara/guio.tsv) | Astrobiòloga. Càlida i atenta al contacte amb la cria. |
| [Gabriel](ca/actors/gabriel/guio.tsv) | Metge. Proper, tranquil, pendent de la tripulació. |
| [Maya](ca/actors/maya/guio.tsv) | Pilot. Decidida, reaccions ràpides en vol. |
| [Emissari](ca/actors/emissari/guio.tsv) | Serenitat i respecte. Deixa espai a les preguntes. |
| [Terra](ca/actors/terra/guio.tsv) | M. Soler. Dicció clara, to professional i contingut. |

## Integració

Cada frase es tria de manera independent. El joc busca primer una presa externa a `user://doblatge/ca/actors/`, després una presa del projecte a `res://assets/doblatge/ca/actors/` i finalment la veu provisional a `res://assets/doblatge/ca/ia/`. Si falta la veu es mantenen els subtítols. Retira una presa personalitzada per recuperar la d’IA. Per incloure els canvis en una compilació, importa els WAV nous amb Godot i torna a exportar el joc. Evita activar la reproducció en bucle.

Els noms identifiquen l’escena i la intervenció, amb salts de numeració quan parla algú altre. Els sufixos indiquen el destinatari d’una rèplica personalitzada. El final secret reparteix les frases de grup entre la tripulació. Altres idiomes poden reproduir la mateixa estructura a `es` o `en`.

## Veus provisionals

Àudio sintètic generat localment amb Piper 1.9.2. Dues veus de base, [UPC Ona](https://huggingface.co/rhasspy/piper-voices/blob/main/ca/ca_ES/upc_ona/medium/MODEL_CARD) i [UPC Pau](https://huggingface.co/rhasspy/piper-voices/blob/main/ca/ca_ES/upc_pau/x_low/MODEL_CARD), del corpus UPC FestCat. Les fitxes indiquen [CC BY-SA 3.0 ES](https://creativecommons.org/licenses/by-sa/3.0/es/) per als conjunts de dades. S’han ajustat ritme, to, pauses i volum, amb ressò per a l’Emissari i filtratge de ràdio per a la Terra. Les preses humanes es reprodueixen tal com es lliuren.

Per regenerar les guies, executa des de l’arrel del projecte `godot --headless --path . --script tools/dubbing_script.gd` i després `python tools/generate_dubbing.py` amb piper-tts, numpy i els models ca_ES-upc_ona-medium i ca_ES-upc_pau-x_low amb els seus JSON a `tmp/dub`. El generador actualitza els guions i les pistes d’IA. Conserva les preses dels actors. Per regenerar només una part, afegeix un prefix com `elena/despertar/` a l’ordre de Python.
