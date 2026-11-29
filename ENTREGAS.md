# Entregas del dueño (índice general)

Lo que el dueño manda en paquetes, guardado y ordenado. **No se trabaja nada
hasta que él avise.** Al trabajar cada cosa, su detalle va al README del
proyecto y aquí se marca como hecho.

| Fecha | Qué | Dónde | Estado |
|---|---|---|---|
| 28/11/2026 | Minijuego 3 · Duelo de Líneas (8 zips) | `dancing-line/assets/minijuegos/3-duelo/` | **Hecho y publicado** (28/11) |
| 28/11/2026 | Minijuego 4 · La Orquesta del Granero (8 zips) | `dancing-line/assets/minijuegos/4-orquesta/` | **Hecho y publicado** (28/11) |
| 28/11/2026 | Minijuego 5 · La Campanería (8 zips) | `dancing-line/assets/minijuegos/5-campanas/` | **Hecho y publicado** (28/11) |
| 28/11/2026 | **Historia «La Última Nota» · Fase 1: la biblia** (2 zips) | `historia/` | StoryData metido (29/11); el resto, pendiente de decisiones |
| 28/11/2026 | Historia · Fase 2: personajes de la sombra (3 zips) | `historia/fase2-sombra/` | **Metida** (29/11, datos) |
| 28/11/2026 | Historia · Fase 3: mentores, Pinta y Lucero (3 zips) | `historia/fase3-mentores/` | **Metida** (29/11) |
| 28/11/2026 | Historia · Fase 4: animaciones de la sombra (2 zips) | `historia/fase4-animaciones-sombra/` | Recibido, sin trabajar · **sustituido por la v2** |
| 28/11/2026 | Historia · Fase 5: animaciones de mentores, Lucero, Pinta y los 25 despertares (2 zips) | `historia/fase5-animaciones-mentores/` | **Metida** (29/11) |
| 28/11/2026 | Historia · Fase 4 v2: animaciones de la sombra corregidas (1 zip) | `historia/fase4-animaciones-sombra-v2/` | **Metida** (29/11) |
| 28/11/2026 | Historia · Fase 6: Lobby 1, el Gran Teclado, el Escenario y el Calderón (2 zips) | `historia/fase6-lobby-teclado-escenario/` | Recibido, sin trabajar |
| 28/11/2026 | Historia · Fase 7: Lobby 2, el Muelle, el Mirador, el Foso y la Cámara del Eco (2 zips) | `historia/fase7-lobby2/` | Recibido, sin trabajar |
| 28/11/2026 | Historia · Fase 8: cámaras de las escenas C00-C09 (2 zips) | `historia/fase8-escenas-a/` | Recibido, sin trabajar · **su código lo sustituye la Fase 9** |
| 28/11/2026 | Historia · Fase 9: cámaras de las escenas C10-C20 y el Final B (2 zips) | `historia/fase9-escenas-b/` | Recibido, sin trabajar |

El detalle de los minijuegos (qué trae cada uno, a qué sustituye y avisos)
está en `dancing-line/assets/minijuegos/RECIBIDO.md`.

## Historia «La Última Nota» (Fase 1 de 14)

Es la biblia completa: mundo, personajes, 33 niveles, golems, desbloqueos,
guiones, finales, implementación y un plan de 14 fases.

| Archivo | Qué es |
|---|---|
| `historia/HISTORIA_MIXING_LINE.md` (y `.pdf`) | La biblia entera en un solo documento |
| `historia/biblia/00_resumen.md` … `11_apendice.md` | La misma biblia por capítulos: 00 resumen, 01 mundo, 02 protagonistas, 03 personajes nuevos, 04 actos y capítulos, 05 golems, 06 desbloqueos, 07 guiones, 08 finales, 09 implementación, 10 plan de producción, 11 apéndice |
| `historia/StoryData.lua` + `test_story.luau` | Los datos de la historia como código puro, con su prueba |
| `historia/previews/` | 7 imágenes: mapa del mundo, mapa de desbloqueos, los 25 guardianes, siluetas de los personajes nuevos, curva del día, lenguaje de cámara y golems existentes |
| `historia/_gen/` | Los generadores (Python): solo de referencia |
| `historia/LISTO.txt` | Estado de la entrega |

Avisos para cuando se trabaje:
- **Hay que cruzarla con `LORE.md`**, que hasta hoy mandaba sobre todo texto
  del juego. Hay que ver si la biblia lo sustituye o se ajusta a él, y
  preguntarle al dueño antes de cambiar nada del LORE.
- Trae **16 puntos marcados `[CONFIRMAR CON CLAUDE]`**. Los principales:
  - el modo Espejo;
  - el Dúo de pareja;
  - la zona subterránea;
  - la bolsa de notas «de historia», aparte del tope diario de los minijuegos.

  La biblia se escribió con una copia antigua del código: estos puntos hay
  que revisarlos contra lo que ya existe.
- El plan tiene 14 fases. Solo la 1 está hecha; las 2 a 14 (personajes,
  animaciones, escenarios del lobby, cámaras, escenografía de niveles,
  sonido, VFX/UI y arte clave) llegarán como entregas aparte.
- Recordatorio de las reglas del dueño: los niveles van al final, a
  propósito, y nada se genera solo dentro de los niveles.

## Historia · Fase 2: los personajes de la sombra

Son Don Sordina, los tres Mudos (Raso, Plomo y Polilla) y Madama Batuta, en
dos versiones: despierta y dormida. Llegó en `sombra_codigo_roblox`,
`sombra_renders_hd` y `sombra_qa_poses`.

| Carpeta | Qué hay |
|---|---|
| `codigo/roblox/` | `PersonajesHistoriaData.lua` (los modelos), `Clips/sombra_*.lua` (39-44 clips cada uno), `Sombra.lua` (la misma forma de uso que `Golem.lua`) y una copia de `ConstruirAnimal.lua` |
| `codigo/PARCHE_ConstruirAnimal.diff` | El cambio que necesita nuestro `ConstruirAnimal`: que busque también en los datos de la historia (claves `sombra_<nombre>`) |
| `codigo/modelo/` | Cada modelo en `.json` y `.txt`, y el resumen de los clips |
| `codigo/test_sombra.luau` | La prueba de los datos |
| `codigo/_gen/` y `codigo/_tmp/NOTAS.md` | Los generadores y las notas del proceso (solo de referencia) |
| `renders/` | Retratos en HD de cada uno y la fila de todos (`lineup_raw.jpg`); `render_tmp/` son las vistas sueltas |
| `qa_poses/render/qa/` | 15 poses de control |

## Historia · Fase 3: mentores, Pinta y Lucero

Son Doña Concha, Doña Tarabita, Capitana Diapasón, Maruja Cantera, Aníbal
Barlovento, Pinta, Lucero y Lucero sin voz: 1557 piezas y 358 clips en total.
Llegó en `mentores-codigo`, `mentores-render-hd` y `mentores-qa-poses`.

| Carpeta | Qué hay |
|---|---|
| `codigo/roblox/` | `MentoresData.lua`, `Clips/mentor_*.lua` (8), `Mentor.lua` (`Mentor.crear("concha", cf)`…) y otra copia de `ConstruirAnimal.lua`, que ya busca en los datos de la Fase 2 y de la Fase 3 |
| `codigo/PARCHE_ConstruirAnimal.diff` | El cambio para nuestro `ConstruirAnimal` (incluye el de la Fase 2) |
| `codigo/fase2_actualizado/Sombra.lua` | **Sustituye al de la Fase 2**: corrige la altura de los Mudos (Raso 5,6; Plomo 4,15; Polilla 5,5) |
| `codigo/modelo/`, `codigo/_gen/`, `NOTAS.md`, `LISTO.txt` | Los modelos en `.json`, los generadores y las notas (solo de referencia) |
| `codigo/test_mentores.luau` | La prueba de los datos |
| `renders/` | Cada mentor de frente, de lado, de 3/4, de espaldas y retrato |
| `qa_poses/` | 18 poses de control (soplar texto, girar manivela, golpear el diapasón…) |

Avisos para cuando se trabajen las fases 2 y 3:
- **No hay que copiar su `ConstruirAnimal.lua` encima del nuestro.** Se hizo
  sobre una copia antigua del código. Hay que aplicar a mano el cambio del
  `.diff` de la Fase 3 (buscar también en `PersonajesHistoriaData` y
  `MentoresData`, y el tipo `"sombra"`).
- Para la Fase 2, usar el `Sombra.lua` de `fase3-mentores/codigo/fase2_actualizado/`.
- Las notas de la Fase 3 dicen que se actualizó la biblia (alturas de los
  Mudos y el plan con las fases 2 y 3 hechas), pero esa biblia nueva **no ha
  llegado**: la que hay en `historia/` es la v1 del 27/11.
- Lucero es la «novia v4» que ya está en el juego; en la historia tiene además
  una versión sin voz para el Acto IV.

## Historia · Fase 4: animaciones de la sombra

Trae 68 clips nuevos para Sordina, los Mudos y Batuta (334 en total, contando
los alias) y el índice de las escenas. Llegó en `animaciones-sombra` y
`qa-poses-sombra`.

| Carpeta | Qué hay |
|---|---|
| `codigo/roblox/Clips/sombra_*.lua` | **Sustituyen a los de la Fase 2**: tienen los mismos nombres, más clips y poses corregidas (el saludo de Batuta, «shhh» y «apagar» de Sordina) |
| `codigo/roblox/Sombra.lua` | **El más nuevo**: sustituye al de la Fase 2 y al de `fase2_actualizado`. Trae las alturas corregidas y además `Sombra.escena`, `Sombra.pelusa` y `Sombra.soltarApagavelas` |
| `codigo/roblox/EscenasClips.lua` | El índice de 9 escenas y 88 pistas: quién hace qué clip y en qué segundo |
| `codigo/INDICE_ESCENAS.md` | El mismo índice, legible (C00 Apertura, C07 Una silueta…) |
| `codigo/roblox/PersonajesHistoriaData.lua` | Idéntico al de la Fase 2 |
| `codigo/roblox/ConstruirAnimal.lua` | Otra copia antigua: no usar; ver el aviso de la Fase 3 |
| `codigo/test_historia.luau`, `test_sombra.luau` | Las pruebas |
| `codigo/modelo/`, `_gen/`, `_tmp/NOTAS.md`, `LISTO.txt` | Los modelos, los generadores y las notas (solo de referencia) |
| `qa_poses/previews/` | 18 poses de control (4 clips × 4 poses por personaje) |

**Qué versión usar** de los personajes de la sombra cuando se trabajen:
- los datos, de la Fase 2 (o de la 4: son iguales);
- los clips y `Sombra.lua`, de la Fase 4.

## Historia · Fase 4 v2: animaciones de la sombra corregidas

**Sustituye a la Fase 4.**
- Corrige un desfase en los movimientos que oscilan a ratos: ahora vuelven a
  su sitio cuando acaba el tramo.
- Mejora 30 clips que no van en bucle (reír, emerger, despertar de estatua,
  estremecerse, pedir perdón…).
- Los clips de la v1 quedaron en `codigo/_tmp/clips_v1/`.
- Las pruebas salen bien.

**Qué versión usar de los personajes de la sombra:** los clips, `Sombra.lua`
y `EscenasClips` de esta carpeta. Los datos son los de la Fase 2, que no
cambiaron.

## Historia · Fase 5: animaciones de mentores, Lucero, Pinta y los 25 despertares

| Carpeta | Qué hay |
|---|---|
| `codigo/roblox/Clips/mentor_*.lua` (8) | **Sustituyen a los de la Fase 3** (los mismos nombres, más clips de historia) |
| `codigo/roblox/Clips/golem_*.lua` (25) | Los clips de nuestros golems **más uno nuevo, `despertar_historia`**: un despertar distinto para cada golem. Comprobado con 3 de ellos: tienen nuestras claves y una más |
| `codigo/roblox/GolemHistoria.lua` | despertar / estatua / aplauso / `escena("C04:<clave>")` |
| `codigo/roblox/EscenasClips.lua` | **El índice COMPLETO** de escenas (C00 a C20 y el Final B, más los 25 despertares): sustituye al de la Fase 4 |
| `codigo/INDICE_ESCENAS.md` | El mismo índice, legible |
| `codigo/test_fase5.luau`, `test_golemhistoria_mock.luau` | Las pruebas |
| `qa_poses/previews/` | 27 hojas de poses de control |

Avisos:
- Las escenas mandan **eventos** (cámara, sonido, VFX, atrezo…) que ningún
  módulo dibuja: hay que conectarlos al juego.
- Para los despertares de golem se usa `GolemHistoria.escena`, no
  `Sombra.escena`.
- Antes de poner encima los clips de golem, comprobar los 25 uno por uno (en
  `Animales/Clips` hay 28 archivos `golem_*`, contando los de los minijuegos).

## Historia · Fase 6: Lobby 1, el Gran Teclado, el Escenario y el Calderón

| Carpeta | Qué hay |
|---|---|
| `codigo/roblox/` | `ZonaTecladoData`, `ZonaEscenarioData`, `CalderonData`, `Lobby1Logica` (lógica pura) y `ConstruirLobby1` (`construir` / `aplicarProgreso`) |
| `codigo/IMPLEMENTACION.md` | La guía: estados, composición y anclas |
| `codigo/modelo/`, `_gen/`, `test_lobby1.luau`, `LISTO.txt` | Los modelos en `.json`, los generadores y la prueba (871 comprobaciones bien) |
| `previews_zip/previews/` | 20 imágenes de cómo queda |

Qué trae:
- **El Teclado**: 25 teclas en arco, cada una gris con sello, encendida o
  dorada (928 piezas).
- **El Escenario**: 6 estados, desde gris y con polvo hasta el coro de los 25
  golems (1189 piezas).
- **El Calderón** en el cielo: se encoge con la historia (210 piezas).

## Historia · Fase 7: Lobby 2, el Muelle, el Mirador, el Foso y la Cámara del Eco

| Carpeta | Qué hay |
|---|---|
| `codigo/roblox/` | `ZonaMuelleData`, `ZonaMiradorData`, `ZonaFosoData`, `ZonaCamaraEcoData`, `Lobby2Logica` y `ConstruirLobby2` |
| `codigo/IMPLEMENTACION.md` | La guía: estados, composición y anclas |
| `codigo/modelo/`, `_gen/`, `test_lobby2.luau`, `LISTO.txt` | Los modelos en `.json`, los generadores y la prueba (6424 comprobaciones bien) |
| `previews_zip/previews/` | 24 imágenes, entre ellas el plano de la composición |

Qué trae:
- **El Muelle** con La Corchea (438 piezas).
- **El Mirador** sobre la Torre (321).
- **El Foso** con 15 faroles (618).
- **La Cámara del Eco** con atriles y murales (1109).

Avisos para cuando se trabajen las fases 6 y 7:
- **Son unas 4800 piezas más** en el parque, que ya está en el tope de 55 000.
  Habrá que mirar el rendimiento en móvil (CalidadGrafica, StreamingEnabled)
  antes de meterlas.
- Las posiciones del Muelle y del Mirador son **una propuesta**: hay que
  encajarlas en el mapa real del parque, que ahora tiene las zonas más largas
  y los pueblitos.
- **El Foso**: la biblia dice que nuestra Galería bajo tierra ES el Foso,
  pero la Fase 7 trae un Foso nuevo colgado de una trampilla del Escenario.
  Hay que decidir con el dueño si se usa la Galería que ya existe o el Foso
  nuevo.
- La biblia y los datos no coinciden en cuándo se abre el Muelle (Acto III o
  `concertino_mediodia`); la Fase 7 usa los datos.
- Las fases 6 y 7 piden un dato nuevo en el progreso del jugador:
  `progreso._story.faroles`.

## Historia · Fases 8 y 9: las cámaras de las escenas

Son cámaras de cine con puntos clave marcados en cada golpe de la música,
atadas a los clips de los personajes y a las anclas del lobby.

| Fase | Escenas | Qué trae |
|---|---|---|
| 8 (`fase8-escenas-a/`) | C00 a C09 y los 25 despertares de C04 | 52 planos; storyboards en `storyboards_zip/escenas-a/previews/` |
| 9 (`fase9-escenas-b/`) | C10 a C20 y el Final B | 90 planos más; storyboards en `storyboards_zip/escenas-b/previews/` |

- **El código que vale es el de la Fase 9.** Su
  `codigo/escenas-b/roblox/EscenasData.lua` ya lleva todas las escenas, de la
  C00 a la C20 y el Final B (138 planos).
- Los otros módulos de esa misma carpeta: `EscenasMundo`, `EscenaRunner` (el
  reproductor) y `EscenaCamara`.
- La Fase 8 se guarda por sus storyboards y su `IMPLEMENTACION.md`.
- Pruebas: `test_escenas.luau`, con 2687 comprobaciones bien. Nada está
  probado en Studio.

Avisos:
- Hay 31 + 46 anclas `Esc_*` de cámara que son **una propuesta**. Hay que
  colocarlas en el lobby real, que ya tiene fuente, cerezo, cañón, las zonas
  largas y los pueblitos.
- Faltan cosas por hacer:
  - las maquetas (Tictac, la luz de C18, la línea, la silueta);
  - los VFX;
  - el filtro sepia de C11.

  Están en los `IMPLEMENTACION.md`.
- C18 y C19 (dentro del Calderón) usan el Escenario en estado 0 con un cielo
  de cosmos: también es una propuesta.
