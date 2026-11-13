---
name: indicaciones-niveles-dueno
description: Lista viva de TODAS las indicaciones del dueño sobre niveles (Ruta de Ámbar); leer antes de tocar un nivel y añadir cada indicación nueva
metadata:
  node_type: memory
  type: feedback
  originSessionId: 69307b59-10f5-4dc6-b061-2ab750daffc1
  modified: 2026-11-11T22:40:14.564Z
---

El dueño pidió el 11/11/2026: "no olvides ir guardando todas las indicaciones y mejoras que te digo para que no estemos empezando de 0 todo el tiempo". Esta es la lista; cada indicación nueva se añade aquí en el momento.

**Why:** repite cosas que ya dijo cuando no se aplican; quiere que el trabajo acumule.

**How to apply:** leer entera antes de diseñar o pulir un nivel; comprobar cada punto antes de enseñarle nada. Se trabaja solo en Ruta de Ámbar hasta que quede profesional.

## Calidad y construcción
- "Todo debe estar bien construido y detallado, no sé qué parte no entiendes." Nada de piezas simples que parezcan de prueba (el puente de tablas le pareció "horrible").
- Nada mediocre; sacar el máximo de las herramientas (generador 3D de Studio, navegador, etc.).
- No superponer objetos en otros ni que el jugador los atraviese: "rompe la temática".
- Los modelos puestos "a lo loco o sin sentido", o repetir el mismo muchas veces, no hacen nada. Cada objeto cuenta algo.
- Todo nivel tiene orden y cuenta su historia con ambientaciones y sucesos.

## El camino
- Mejorar el propio suelo del camino fue "un acierto", pero "no deja de ser lo mismo": tiene que variar y transformarse de verdad (dicho dos veces, la segunda tras el rediseño de 8 terrenos).
- Se queda la temática de camino elevado de rectángulos largos, con variaciones y transiciones como el original.
- La línea puede BAJAR escalones; que suba "se ve mal, eso no está en el original".
- Las animaciones de construcción del camino ocurren "muy adelante del jugador": deben pasar más cerca.
- Lo que sube debe subir ENTERO: en los pilares "su base ya está arriba flotando y solo sube su cuerpo" (cuerpo y tapa tienen que moverse juntos).
- Nunca lenta; gravedad suave; el cubo en el aire no gira.
- Ver menos de lo que viene (la cámara no debe enseñar todo el camino).

## Coleccionables
- "No debe haber un solo camino difícil para conseguir diamantes, no te tomes todo literalmente, debe haber variedad": varias formas distintas de ganarse un diamante, no un único desvío.
- Mejorar MUCHO el dibujo (sprite) de la corona, la corona 3D y los diamantes 3D.
- El dibujo de la corona va más adelante que la corona, para verlo encenderse.

## Aprender del original
- Ver en video niveles del original de principio a fin y "escanearlos": The Winter (hecho, ESTUDIO_CAMINOS.md §14), The Desert y otros.
- No copiar niveles, nombres ni música; solo principios.

Relacionadas: [[niveles-profesionales-modelos]], [[estilo-visual-mixing-line]], [[niveles-variados]], [[constructor-de-niveles]], [[aprender-del-archivo]].

## Estado al 11/11/2026 (qué se hizo con cada indicación)
- Construcción más cerca: hecho en el kit (`Kit.FORMS` 46/20, mesetas 66/26, `L.RISE_NEAR` 96/44).
- Pilares que suben enteros: hecho (cuerpo y tapa con el mismo `slide`; `rise` sube cada pieza su propia altura y por eso la tapa flotaba).
- Puente: rehecho como puente de caballetes (`route.style = "bridge"`); SIN VER en Studio (el visor se quedó en blanco).
- Variedad de diamantes: 4 maneras en Ruta de Ámbar (senda, aire, pasaderas del oasis, pasarela del campo abierto).
- Corona y diamante 3D: mallas nuevas (`Prefabs.corona`, `Prefabs.diamante`) conectadas en `PathBuilder`; SIN VER.
- Sprite de la corona: PENDIENTE (hay que dibujar la imagen y subirla).
- The Desert visto en video (ESTUDIO_CAMINOS.md §15). Lección principal: en el original la línea va muchas veces por un plano, losas o franjas, NO por una meseta alargada; por eso lo nuestro "no deja de ser lo mismo". Y hay un gran suceso a mitad (apagón y mundo de otro color). PENDIENTE aplicarlo a Ruta de Ámbar y ver The Plains, The Mountains y The Chaos.
- Suelo al estilo de The Desert (el dueño eligió "El suelo"): en Ruta de Ámbar el alba es un plano ancho con pasillo de bloques, la noche va por losas entre la rejilla y hay un apagón con cambio de color antes del vacío. SIN VER en Studio (visor en blanco: hay que reiniciar Studio para recuperarlo).

## No copiar ideas literalmente (11/11/2026, mientras revisaba)
- "Vas bien, solo que me doy cuenta que estás copiando algunas ideas literalmente de los niveles que investigas; la idea es implementar su lógica y dinámicas para que sigas aprendiendo." De cada nivel estudiado se saca el PRINCIPIO (cuántas veces cambia el suelo, cómo alterna lleno y vacío, cómo usa la cámara, cuándo da un golpe de efecto), y con él se inventa algo propio del tema del nivel. No calcar el recurso (el apagón con mundo de otro color, el plano con conos, la rejilla que cambia de color eran calcos de The Desert y The Winter).
- "Leyendo niveles es la forma que más avanzas": escanear en YouTube unos 7 niveles más, completos.
- Escaneados en video (ESTUDIO_CAMINOS.md §14-16): The Winter, The Desert, The Plains, The Mountains, The Chaos, The Piano, The Autumn, The Ocean. Las siete preguntas para diseñar sin copiar están en §16.8 (viaje, forma única, forma musical, contraste, color guardado, qué se mira, cámara). PENDIENTE: cambiar en Ruta de Ámbar los tres calcos (apagón, plano con bloques, rejilla con luces) por ideas propias del desierto y la caravana.
- Para escanear: el panel del navegador tiene que estar visible y ancho (600+ px); 12 fotogramas por hoja.

## "El nivel es una completa mierda" (11/11/2026, noche) y el cambio de método
- El dueño, tras todas las vueltas: "hemos avanzado pero aún, perdona, el nivel es una completa mierda... sal de esa zona de confort y busca soluciones y alternativas; no toques nada del nivel". Mandó un video suyo jugando (Downloads, Screenrecording_20261111_200745...).
- Causa de fondo: diseñaba A CIEGAS y repartía cosas con reglas en vez de componer. Método nuevo, aprobado por él ("dale, haz lo que dices"): (1) ojos propios, (2) ejercicios de copia en un banco de pruebas, (3) una escena propia de 15 s; solo cuando una escena corta le guste, hacer niveles.
- HERRAMIENTAS (dancing-line/tools/ver/): `tira.luau` dibuja N fotogramas de cualquier nivel SIN Studio (rasterizador propio, cámara del juego, formato del móvil del dueño) en ~1 min: USARLA SIEMPRE antes de enseñar nada. `servidor.ps1` + `hojas.html` (preview "ver" de .claude/launch.json) sacan hojas de fotogramas de un video del disco. `banco/` son los ejercicios.
- Lo que enseñó su video + la tira: en su móvil (apaisado) se ve MUCHO más mundo que en mis capturas; planos vacíos, bloques enormes y lisos, picos gigantes de fondo que estorban. Todo es demasiado GRANDE y basto respecto a la línea.
- Lo que enseñó el primer ejercicio de copia (The Winter, 20 s): con senda de 5 (no 8), cubos de ~6 en fila, UN color y vacío alrededor, sale algo limpio a la primera. La escala pequeña y la contención pesan más que los modelos.

## El arquitecto (hecho por Cursor, 11/11/2026) y la primera escena por ese flujo
- El dueño dejó (con Cursor) `dancing-line/tools/levels/arquitecto/`: guion JSON → `1_validar` → `2_plantilla` → borrador → `tools/ver/salida/` → `tira` → `3_linter` → `claude_check` (PASS/FAIL, score ≥ 70; exige también `tools/ver/movimiento.luau` y `ojo.luau huellas`). LEER `PARA_CLAUDE.md` PRIMERO. Nunca escribir en `src/.../Levels/` sin que él diga "promover".
- Primera escena hecha así: `guiones/EscenaCaravana.json` + `borradores/EscenaCaravana.luau` ("La caravana despierta", 32 s, práctica). PASS 96,5. Compuesta A MANO con una sola forma (el fardo: en hilera, en fila que anda, apilado), un vacío en medio y el rojo guardado para el final. Falta su opinión.
- Lección: lo que se coloca junto a la senda mide primero el hueco libre que tiene (`L.clearOfRoad`) y hace `assert`; así saltó un camello que habría pisado otro tramo.
- El dueño vio la tira de EscenaCaravana: "va bien, sigue". Ampliada a `Persecucion` (7 tramos, 60 s, práctica, PASS 100): persecución en seis pasos, una sola arena, rojo al final, filas que miden su hueco (`hueco()`/`fila()` en el borrador). Falta su opinión y verla en Studio. OJO: `2_plantilla` sobrescribe el borrador.
- 12/11: el dueño preguntó si la práctica es para Ruta de Ámbar: SÍ, es el camino hacia rehacerla; hoy no la toca hasta que él lo diga. Vista en Studio: colores lavados (mirar color en Studio, no en la tira), vado con el agua por encima de las tablas, caravana de la cresta demasiado cerca y grande, 70 % flotando. Bien: campamento, rastro y final. Vista previa de prácticas: carpeta temporal `DancingLine/ZzVistaPrevia` por Rojo, borrarla al acabar (ver MANUAL).

## Pendiente fuera de niveles
- 12/11/2026: el dueño preparó `C:\Users\namen\Downloads\leaderboard-cabana` (un zip de ~11 MB) para colocar en el lobby, en la estructura del TOP DE DONADORES. "Eso lo trabajamos después": no tocar hasta que él lo pida.

## Tapar la vista y la cámara como dificultad (12/11/2026)
- "En el original algunos objetos del interfaz pueden tapar por un momento o pequeños segundos la pantalla o la línea del jugador; esto le da un toque de dificultad. En el original juegan mucho con la cámara para aumentar la dificultad sin necesidad de hacer toques con pocos ms de distancia."
- Cómo se aplica: tapar SIN QUERER sigue estando mal; tapar A PROPÓSITO, breve (≤ golpe y medio), en un toque que se oye claro, es dificultad buena. Herramientas: claves de cielo con `blur`/`tint`/`bright`/`contrast` (ráfagas), tirones de cámara (offset/fov/roll con blend corto) en golpes sin toque, objetos que cruzan un instante por delante. Estrenado en la práctica La tormenta (MANUAL).

## La línea flota un pelín (12/11/2026)
- "Que la línea no esté tocando directamente el suelo, sino dejar siempre una distancia súper pequeña para que no altere su movimiento, y en gameplay se sienta igual." Hecho solo en el dibujo: `Config.lineHover` 0,15 y `Config.lineStepMin` 0,5 (desniveles menores no cortan la estela). Al construir niveles: evitar desniveles pequeños en la senda (medirlos con `tools/ver/escalones.luau`).
