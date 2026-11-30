# Boques naturals oxidades — variants

El conjunt inclou 12 boques obertes (`natural_open_01`–`12`) amb vistes frontals i laterals, i 6 dorsos tancats (`natural_back_01`–`06`) sense obertura visible. Es van retallar de les làmines font preservades a `docs/referencies/boques_naturals/`.

Al visor, es classifica el vector de la fletxa verda `entry_inside` després de projectar-lo a pantalla. La meitat inferior de la projecció (incloses les direccions laterals) selecciona un dels 12 sprites oberts; la meitat superior tria un dels 6 dorsos tancats. La rotació final alinea l'eix de la boca amb la fletxa verda exacta, de manera que la variació de 12/6 vistes no canvia l'orientació de la galeria.

El muntatge de proves encara limita les boques a S02-B19. La biblioteca no modifica les boques de campanya ni el graf procedural.

Excepció aprovada per Albert: la B19 fixa `natural_open_09` (variant superior dreta de la segona làmina de boques obertes). Es compensa l'eix visual del PNG amb −45° i després se segueix la fletxa interior; la resta de variants no rep aquesta correcció.
Les dotze boques obertes segueixen els sectors des de la dreta de pantalla, passant pel davant de la sala, fins a l'esquerra. Cada sprite es gira després contra la fletxa verda exacta. Els dorsos cobreixen l'altra meitat de les direccions projectades.
