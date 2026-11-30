# Pendientes de Mixing Line (al 16/11/2026; añadido el 18/11)

## 00000000000000000. EL CAMPAMENTO EN DOS PISOS (29/11) — LEER PRIMERO
Plan APROBADO ("Dale"): `PLAN_LOBBY_ARRIBA_ABAJO.md`. Estado de las tandas:
- [x] 1 · La Caverna vacía y su entrada (montacargas junto a la roca de los
      amigos). HECHA 29/11, probada con Play (README "LA CAVERNA (tanda 1...").
      `Caverna.luau`, `CavernaService`, `CavernaCliente`. PUBLICADA 22:57 UTC.
      (Tandas 2-4 PUBLICADAS el 30/11 a las 02:32 UTC.)
- [x] 2 · Bajar los 5 minijuegos a sus grutas. HECHA 29/11 (README "LA CAVERNA,
      segunda vuelta..."): `Lobby.MINIGAMES[id].cueva`, carteles, altura en
      todas las comprobaciones. Y la cueva rehecha: sin setas, roca, capas,
      entibados, luz cálida (`Caverna.LUZ`), radio 272. PUBLICADA.
- [~] 3 · Club, Academia, Taller y Escenario: BAJADOS 29/11 (README "TANDA 3").
      Falta: unir la Galería (un hueco en la pared de su sala para el
      montacargas: `Caverna.montacargasGaleria`), la calle de arriba que iba
      al Taller (`Lobby.WALKS` {24.5,26,26,31}) y la ruta de los noobs al
      "taller" (ya quitada; volverá en la tanda 5). Lo bajado, PUBLICADO.
- [x] 4 · Hormiguitas y vida de cueva. HECHA 29/11 (README "TANDA 4"): `CavernaVida`,
      hormigueros, luciérnagas, gotas, sonido. Y el suelo, parejo a -106. PUBLICADA.
- [~] 5 · Arriba: Escenario + Gran Teclado + Calderón PUESTOS (29-30/11, README "TANDA 5").
      Golems de estatua (dos filas) y Doña Concha PUESTOS. Falta: pintar con el
      progreso (tanda D), las rutas de los amigos de arriba (el sendero al
      Teclado ya está) y la calle que iba al Taller.
- [x] 6 · Rendimiento: los dos pisos no se dibujan a la vez (README "TANDA 6",
      `CalidadGrafica`). Falta probarlo en un móvil de verdad. SIN publicar.
- [x] La cueva EN OBRAS (30/11, README "LA CUEVA EN OBRAS"): vías, pórticos,
      pasarelas, andamios, armazones y rincones de obra, de madera. SIN publicar.
- [x] FASE 7 (30/11, README "FASE 7"): Mirador, Muelle, Foso y Cámara del Eco
      PUESTOS (cerrados hasta la tanda D). SIN publicar.
- [x] FASES 8-9 (30/11, README "FASES 8 y 9"): cámaras de las 23 escenas en el
      parque real (`ResolverParque`); F7 en Studio las prueba. SIN publicar.
Después: la tanda D (la historia avanza con el progreso: lanzar escenas, teclas,
      golems, zonas de la Fase 7, Páginas) y llevar los puntos de la plaza de las escenas.
      Fase 7 PUBLICADA el 30/11 a las 04:03 UTC.
Dudas abiertas: "los podios" (¿Salón de la Fama o los del Teclado? ambos arriba);
modos Espejo y Dúo de pareja (no existen; para después).

## 0000000000000000. HISTORIA «La Última Nota»: personajes y datos (29/11) — LEER PRIMERO
HECHO (commit; README "HISTORIA «La Última Nota», primera tanda"): los 14
personajes nuevos (sombra y mentores) y el despertar de los 25 golems en
`Animales/`, `StoryData` y sus pruebas. Nada visible en el juego todavía.
RESPONDIDO por el dueño (29/11): UNA sola historia, el LORE como base y todo lo
de la biblia dentro. HECHO: `LORE.md` v2 (el v1 en `docs/LORE_v1_hasta_29nov.md`).
SIGUE PREGUNTADO (LORE.md, sección 13):
1. El Foso: propuesta = la Galería de juegos es su primera sala; más abajo, la
   Cámara del Eco y la bajada al Volcán. ¿Vale?
2. El modo Espejo y el Dúo de pareja NO existen en el juego (solo el Dúo del
   Tambor): ¿se hacen nuevos o se dejan para después?
Y que el dueño lea `LORE.md` v2 y diga qué cambiar.
Además: la biblia usa niveles que ya no están (Teclas de Marfil, Ciudad de Neón);
los de ahora son Primera Luz, Ruta de Ámbar, La Fragua... (los niveles van al
final, a propósito). Las Lucero miran al revés que los demás personajes.
SIGUIENTE (según la biblia, tras los personajes): la Fase 6, el Gran Teclado, el
Escenario y el Calderón (~2300 piezas; mirar el espacio y el móvil).

## 000000000000000. LA CAMPANERÍA (28/11, minijuego 5 de 5) — LEER PRIMERO
HECHO (commit; README "LA CAMPANERÍA"): zona en el prado entre el Tambor y el
camino de la Granja, 6 campanas con autómatas, pantalla, 142 sonidos y 106
imágenes subidos, premio "campanas". Visto con Play con autómata (Repique, +45
notas). Ya están los 5 minijuegos del dueño.
FALTA:
- Que el dueño toque una canción de verdad y pruebe con varios campaneros (junto
  con el Dúo del Tambor, la Comba, el Duelo y la Orquesta: sesión multijugador).
- SIGUIENTE (según el dueño): la historia «La Última Nota» (`historia/`).

## 00000000000000. LA ORQUESTA DEL GRANERO (28/11, minijuego 4 de 5) — LEER PRIMERO
HECHO (commit; README "LA ORQUESTA DEL GRANERO"): zona en el prado entre la
Galería y la Academia, atril con director y público, pantalla, sonidos e
imágenes subidos, premio "orquesta" y Bravos guardados. Visto con Play con un
autómata (Bravo, +63 notas). SIN publicar.
FALTA:
- Que el dueño dirija una pieza de verdad y la pruebe con público (varios).
- SIGUIENTE minijuego: la CAMPANERÍA (5 de 5), luego la historia. Buscar sitio
  libre de verdad (memoria `espacio-del-mapa`).

## 0000000000000. ZONAS CERRADAS y LA VIDA DE LAS ZONAS (21/11, noche) — LEER PRIMERO
HECHO (commit; README "ZONAS CERRADAS y LA VIDA DE LAS 8 ZONAS"): zonas cerradas
para todos menos el dueño (puertas del seto incluidas, techo invisible, vigilante
en el servidor `ZonasService`), escenas nuevas en las 8 zonas (`BiomasVida`),
partículas de cada zona (`AmbienteZonas`), animales que no atraviesan cosas
(`Lobby.mapaObstaculos`) y parpadeos arreglados. Guardado en el place (v911).
PUBLICADO (22/11, 00:54 UTC). Segunda vuelta (misma noche): bancales en los cultivos, molino
girado, vallas del camino y establo en la granja, animales que no huyen de ti.
FALTA:
- Que el dueño diga QUÉ NIVEL abre cada zona (`Lobby.ZONE_UNLOCK`) y luego
  conectarlo al progreso en `ZonasService.texto`.
- Que el dueño recorra las zonas y diga qué cambiar (las escenas se mueven
  cambiando el (grados, radio) de su `C.sitio` en `BiomasVida`).
- TERCERA, CUARTA y QUINTA VUELTA (la última PUBLICADA 22/11 01:33 UTC, v920: pingüinos y focas repartidos, sabana dorada y prados en las 8 zonas; README "Las zonas, más LINDAS"): color y
  sonido de cada zona, bandadas, peces que saltan, lomas y dunas de terreno,
  ladera del fondo y peñascos verdes. Que el dueño lo recorra y diga.
- Mirar en un móvil: ~+7.300 piezas en las zonas.

## 000000000000. Muros entre zonas, fauna y dinero de pruebas (21/11) — LEER PRIMERO
- Hecho (ver README, misma fecha): muros con puerta entre las 8 zonas (solo el
  dueño las abre), adornos de cada zona en su cara, puertas del seto arregladas,
  lago grande de los koi, fauna sobre el hielo y con rutas nuevas, dinero de
  pruebas en el panel del dueño.
- HECHO el 21/11 (noche, sección 0000000000000): el dueño pidió cerrarlas. Antes:
  las puertas del SETO del parque seguían
  abiertas para todos, así que desde el parque se entra a cualquier zona. Si las
  zonas se desbloquean con canciones, habrá que cerrarlas también y decir qué
  canción abre cada zona (y entonces abrir las puertas a quien la tenga).
- Mirar en un móvil: ~1.700 piezas más (los muros); con CalidadGrafica BAJA/MEDIA
  las sombras pequeñas ya se quitan.

## 00000000000. Revisión y calidad gráfica (21/11) — LEER PRIMERO
HECHO (commit; README "Revisión de fallos y CALIDAD GRÁFICA"): CLAUDE.md corto
(historia en docs/), búsqueda de fallos sin errores de código, `CalidadGrafica`
(AUTO/BAJA/MEDIA/ALTA; de ~14 a 30-61 FPS en la plaza) y la rueda de Ajustes
arriba a la derecha de la plaza.
FALTA:
- Que el dueño lo pruebe en un MÓVIL de verdad (AUTO debería poner BAJA).
- La prueba de la fauna que falla a veces en Studio (animal fuera de su zona).
- Más ideas para móvil si hace falta: menos animales por zona en BAJA, quitar
  la hierba animada del terreno, bajar el radio de streaming del servidor.
- El martes: minijuegos 3-5 de Grok (Duelo, Orquesta, Campanería).

## 0000000000. LA COMBA DE LOS GOLEMS (19/11, minijuego 2 de 5) — LEER PRIMERO
HECHO (commit; README "LA COMBA DE LOS GOLEMS" y "El Tambor: GUÍA DEL RITMO y
COLISIONES"): la Comba montada entera (zona, 2 golems + Pita + Tito, cola de
12, rondas del servidor, pantalla, 90 imágenes y 5 hojas de sonido), y en el
Tambor la guía del ritmo y las colisiones. Publicado.
FALTA:
- Probar la Comba con varios jugadores y que el dueño salte una ronda entera.
- Revisar que las hojas de sonido de la Comba salieron de "revisión" en Roblox
  y las texturas de efectos nuevas.
- Minijuegos 3-5 (Duelo, Orquesta, Campanería) cuando lleguen sus paquetes.

## 000000000. EL TAMBOR DEL COMPÁS (19/11, minijuego 1 de 5) — LEER PRIMERO
HECHO (commit, sin push, sin publicar; README "EL TAMBOR DEL COMPÁS"):
montado entero desde el paquete `assets/minijuegos/1-tambor` (zona en el
sitio de Eco del ritmo, golem Metrónomo + Maestra + Garzón, 12 frases,
juicio, fiebre, rangos, premio 2 notas/frase), 4 hojas de sonido subidas,
interfaz de la plaza escondida mientras juegas, y el **MODO DÚO** activo
(`TamborDuoService`, remoto `TamborDuo`). Visto con Play (solo entero; dúo con
un compañero simulado). PUBLICADO el 19/11 (versión 876).
FALTA:
- Probar el Dúo con DOS jugadores de verdad (Studio: Test → 2 jugadores).
- Que el dueño lo mire y diga qué cambiar; publicar solo si lo pide.
- Revisar las 3 texturas de efectos que Roblox aún procesaba.
- Los minijuegos 2-5 (Comba, Duelo, Orquesta, Campanería) cuando lleguen sus
  paquetes; `RitmoCore` ya sirve para todos.

## 00000. Tanda del 18/11 (última noche) — LEER PRIMERO
HECHO (con commit, sin push, sin publicar; README "Los SONIDOS de los
golems y los animales"):
- **Sonidos de golems y animales** del paquete del dueño: 1170 sonidos en
  31 "hojas" subidas (`tools/audio/hojas.luau`), módulos en
  `Animales/Sonidos/`, conectados en `LobbyGolems` y `LobbyFauna`. Vistos
  con Play (los golems balbucean al saludar; el perro ladra y pisa).
- **`ENCARGO_GROK_JUEGOS_MESA.md`** enviado al dueño (diseño de la pantalla
  de los juegos, fichas, autómata, marcas, cuadros de la Galería).
FALTA:
- Que el dueño ESCUCHE la mezcla (volúmenes en los configs de
  `Animales/Sonidos/`). Las hojas de animales estaban "en revisión" en
  Roblox al subirlas: si no suenan para otros, mirar su moderación.
- Volumen de "Golems"/"Animales" (SoundGroups) en los Ajustes v5.
- HECHO después (README "Publicado y juegos de la Galería pulidos"):
  PUBLICADO (versión 853) con los sonidos y la Galería, y luego TODO (versión
  858, publicada) con lo siguiente; hecho después
  aún: los 15 juegos probados con Play, zorro y gansos de verdad, última
  jugada con esquinas de latón, bordes del Hex, tableros ganados del tres en
  raya gigante, y la nota "Cómo se juega" de los 20 juegos (sale sola la
  primera vez y con el disco "?"). Lo visual grande, cuando llegue el paquete de Grok
  (`assets/grok/juegos-mesa-v5/`).
- El contrincante "Autómata" con globos (`BurbujasDialogo`) en la silla de
  la máquina, cuando estén sus dibujos.

## 0000. Tanda del 18/11 (madrugada, sesión de la pesca/club) — LEER PRIMERO
HECHO (con commit en `claude/cool-babbage-3hj4ks`, sin push, sin publicar;
detalle en `dancing-line/README.md`, secciones del 18/11):
- **Pesca completa** (`Pesca.luau`, `LibroPeces.luau`, caña nueva): lanzar
  con fuerza, amagos, clavar, pelea con tensión, 16 especies con tallas y
  récords, pez del día x2, racha, peces de noche. FALTA: pescar uno entero
  con Play (no se llegó a sacar ninguno en la prueba).
- **Palanca de la cúpula**: el jugador ELIGE el cielo en un tablero con la
  foto de cada uno (`SelectorCielos`, `DomoElegir`); aurora con música nueva.
- **Cubos**: pastilla junto a los corazones + tablero que explica (`CubosInfo`).
- **Torre del ritmo** por la escotilla de la cúpula hasta 426, 9 tramos de
  parkour, 10 puestos, notas por altura (`TorreArriba`, `TorreParkour`).
- **Club de juegos remodelado**: radio 42, pérgola alta (techo a 20),
  8 mesas, Reversi, estatua del caballo, maderas propias, animaciones, UI v5.
- **La novia** en la plaza (225°, entre dos faroles): mariquitas, 15
  animaciones, burbujas de pergamino (14 imágenes subidas), "Hablar" con
  frases; para la historia `LobbyGolems.de("novia")` y `PN.decir`.
- Pruebas en Studio con pausa entre archivos (antes Studio las cortaba).

A MEDIAS (lo último que pidió el dueño): "unos 20 juegos de mesa" y "un
pasadizo subterráneo bien grande" en lugar del laberinto.
- HECHO: las REGLAS de 15 juegos nuevos en
  `ReplicatedStorage/DancingLine/JuegosMesa.luau` (gomoku, hex, tres en raya
  gigante, go 9x9, mancala, nim, zorro y gansos, hasami shogi, avance,
  clobber, konane, alquerque, tablut, ataxx, serpientes y escaleras), cada
  uno con su máquina; conectados en `BoardGames` (LIST = 20, `BoardGames.J`,
  `BoardGames.info`, jugadas `{pasar}` / `{tirar}`). Pruebas
  `Tests/JuegosMesa.spec` (partidas enteras máquina contra azar + reglas).
  Medido: hasami, tablut y ataxx a profundidad 2 tardaban hasta 1 s por
  jugada; quedaron a 1 (piensan solo su jugada). El resto, < 0,1 s.
- **HECHO 18/11 (sesión siguiente): LA GALERÍA, pasos 1-4, vista con Play**
  (README, "La Galería de juegos bajo tierra"). Caseta con letrero, escalera
  de dos tramos, sala de 104 x 84 con las 15 mesas; jugados con Play el Go,
  Serpientes y escaleras (dado) y el Mancala contra la máquina. FALTA: jugar
  los otros 12 con Play, guardar el place (Prefabs) cuando el dueño diga, y
  que el dueño la mire.
- (Lo que había que hacer, para el registro:)
  1. **La Galería subterránea** en el sitio del laberinto (`Lobby.MINIGAMES.maze`,
     grid -6.5, 46.5): quitar el laberinto (y lo que lo usa: `mazeStart`,
     `Lobby.mazeEntry/mazeGoal`, LobbyMinigames, Minigames, pruebas) y poner
     una entrada con escalera de dos tramos que baje a una sala grande.
     OJO: el terreno del parque solo llega a y = -16 (debajo no hay nada) y
     el disco invisible de seguridad está entre -64 y -40: la sala de
     PARTES entre -38 (suelo) y -17 (techo); cavar con `FillBlock` Air solo
     donde la escalera cruza el terreno.
  2. **Mesas de los 15 juegos** en la Galería: `Lobby.CLUB_TABLES` con
     `sala = "galeria"` (o lista aparte) y que `tableFrame` use el marco de
     la sala; `Lobby.CELL` → `d.celda`; `boardCell` con filas/columnas del
     juego y el corrimiento del Hex (`d.hex`: fila r corrida (r-1)/2
     casillas); tablero según `J.casilla(id, r, c)` y `d.tablero` (fondo,
     a/b, `lineas`, `diagonales`, `separa`, especiales); escaleras y
     serpientes dibujadas en su tablero.
  3. **BoardService**: buscar las mesas también en la Galería; pintar las
     fichas con `J.ver(id, v)` (piedra, peón, rey, palito, semillas con
     número, ficha, marca X/O) y colores `d.colores`; mandar
     `payload.info = BoardGames.info(state)`.
  4. **BoardGamesUI**: colores y nombres de `d.colores/d.nombres`; casillas
     con `J.casilla` (las que no hay, invisibles); Hex corrido; botón
     "Pasar" (go) y "Tirar el dado" (serpientes) cuando `legal` los trae;
     `d.puntos` = enseñar dónde se puede poner; `d.ayuda` e `info` en la pista.
  5. Ver con Play, README, commit, guardar el place.
- Lo de la sección 000 sigue igual (Academia del editor, insignias, Play).

## 000. Tanda del 18/11 (noche, la última) — LEER PRIMERO
HECHO (con commit, sin push, sin publicar):
- **Editor privado**: los que editan ya no se ven ni se chocan (cliente
  `Editor/Walk.luau` esconde TODO del otro: cuerpo, cara, nombre, etiquetas,
  partículas, sonidos; servidor `LobbyService`: grupo de colisión
  "EditorPrivado"). FALTA probarlo con 2 jugadores (Studio, Test → 2 clientes).
- **Ruleta con notas**: tras el giro gratis, hasta 5 giros más al día a
  ♪250 (`Ruleta.PRECIO/PAGADOS_DIA/girarPagado`, `SpinRuleta(pagar)`,
  `RuletaV5`). Con pruebas. FALTA verlo con Play.
- **22 logros nuevos** (39 en total) con escalones y metas nuevas (ruleta,
  racha, desafíos, minijuegos, pesca, cubos, Pistas); contadores nuevos en
  `Achievements.COUNTERS` y `bump/bumpMax` en ProgressService; se revisan
  también al entrar.
- **Pantalla de Logros propia** (`LogrosV5.luau`, "sala de trofeos"):
  vista con Play, bien.
- **Insignias de Roblox**: el código ya las da (`Config.badges`,
  `awardBadges` en ProgressService, lista en `Achievements.BADGES`), pero
  NO se han creado: falta que el dueño conceda en Studio (Assistant →
  Settings → MCP Permissions) el permiso
  `legacy-universe.badge:manage-and-spend-robux`. Roblox da 5 gratis al día;
  crear SIEMPRE con `expectedCost = 0` (así nunca se gasta Robux). Iconos:
  medallas/trofeo de `assets/ui-juego-v3/arte/`. Endpoint:
  `POST /legacy-badges/v1/universes/10766271409/badges` (multipart: name,
  description, paymentSourceType=1, expectedCost=0, isActive=true, files).
- **Títulos**: tu nombre sobre la cabeza del color del título, con el título
  pequeño encima; lo ven todos (también tú); sin el nombre blanco de Roblox
  (`TitleTags.server.luau`). En la Premium, Títulos enseña la foto de TU
  avatar (`Vitrina3D.avatar`). Visto con Play.
- **Nebulosa nueva**: sin cristal (fallaba); tramos de nebulosa con cielo de
  estrellas (`Skins.STAR_TEXTURE`, `stars = true`). FALTA verla con Play.
- **Pack Premium con mejora para siempre**: +15 % de notas y suerte de pesca
  x1,5 (`Premium.PACK_BONUS/PACK_LUCK`, se suma al VIP), texto en la
  tienda y descripción del pase en Roblox actualizados. Con pruebas.

FALTA (pedido por el dueño el 18/11, en este orden):
1. **La PESCA como modo de juego completo** ("no solo hacer clic, es
   aburrido"): lanzar con fuerza, esperar la picada, recoger con una barra
   de tensión (mantener al pez en la zona), especies con rareza y tamaño,
   libro de peces con récords, premios. Hoy: `Minigames.fish`, remotos
   `FishCast/FishReel`, cliente en `LobbyGames.luau`.
2. **Academia del editor** (`EditorTutor.luau`) con el arte nuevo (cabaña
   v5: KitV4/IdsV5, UIv3, BitmapText) y actualizada con lo nuevo del editor
   (fases 1-8 de `PLAN_EDITOR.md`). El dueño deja elegir si la hace Claude o
   Grok: probar con el catálogo de arte que ya hay.
3. Crear las insignias (ver arriba) cuando el dueño dé el permiso.
4. Ver con Play: ruleta con notas, Nebulosa nueva, editor con 2 jugadores.

## 00. Revisión del 18/11 (noche) — lo que queda
- HECHO: revisión con Play de lobby, menús, tienda, Premium, ruleta,
  ofertas, pausa (arreglos en el README); música por cielo de la cúpula;
  la GUÍA NUEVA (paquete linea-guia); adornos de pago rehechos (alas,
  corona, Nebulosa) y 5 accesorios nuevos de Robux; los CUBOS;
  `ECONOMIA_REVISION.md`; `ENCARGO_GROK_PASES.md`.
- HECHO 18/11: creados los 5 pases y 6 productos (ids en Config y README). Antes faltaba aprobar `dancing-line/assets` en Studio (Assistant →
  Settings → MCP Permissions) para que Claude cree los 5 pases (aura, halo,
  capa, gafas, notas) y 6 productos (Notas x2 15 min, 3.000 notas, Fast
  Pass siguiente/todas, corazón 1/5) y ponga sus ids en `Config`.
- FALTA: mandar `ENCARGO_GROK_PASES.md` a Grok y poner sus imágenes.
- FALTA: ver con Play las alas de oro de la última vuelta y el menú de
  los cubos con una cuenta que no sea de prueba.

## 0. Lo nuevo del 18/11 (hecho, con commit; falta que lo mire el dueño)
- Tipografía v5, carga v5, pausa y ajustes v5, ruleta del ritmo, cúpula con
  9 cielos y palanca, 25 golems a la entrada de sus zonas, césped al mínimo.
  Ver `CLAUDE.md` ("TURNO DE TRABAJO") y el README.
- Falta: música de cada cielo de la cúpula (la elige el dueño); el panel
  de calibrar sigue con el aspecto viejo; publicar cuando el dueño diga.
- Los golems, más adelante en la historia (estatuas que despiertan, hablar).

Reunido de la memoria, el README, `PLAN_MUNDOS_Y_GUARDIANES.md`,
`PLAN_HISTORIA_Y_ECONOMIA.md`, `PLAN_EDITOR.md` y `PRUEBAS_STUDIO.md`.
Orden del dueño (14/11): todo lo demás pulido primero; los niveles de
verdad, al FINAL; los modos de juego, más adelante.

## 1. Para la próxima publicación
- (PUBLICADO 15/11, versión 757) Quitar los amigos del parque.

## 2. Esperan tu visto bueno
- APROBADOS 15/11: el prólogo nuevo, el campamento herido, el menú y la
  bienvenida, la tienda de cabaña. (HECHO 15/11: fuera los fondos negros
  detrás de las fotos de la tienda.)
- NO más accesorios para la línea (dicho el 15/11).
- Productos de Robux (APROBADOS 15/11: Fast Pass 149/449, corazones
  19/79): el código está listo; para crearlos falta que apruebes la
  carpeta `dancing-line/assets/productos` en Claude (Assistant Settings →
  MCP Permissions), porque Roblox pide su imagen.

## 3. Interfaces (fase 9 y paquete ui-juego)
- HECHO 15/11: Niveles, Comunidad, Récords, Perfil, Editor del menú y el
  HUD del lobby.
- HECHO 15/11 (tarde): tienda Premium, puesto de corazones y el grupo
  Creador del lobby. Ofertas ya era como la maqueta; pausa y resultados se quedan "como el original".
- HECHO 15/11: Ofertas v5 (cofre y pantalla, 4 conceptos al azar), tienda Premium v3 y HUD v3 de la plaza.
- FALTA del paquete ui-juego-v3: los MENÚS v3 (Niveles con diorama y postales, Récords con podio, Comunidad con vitrinas, Editor con banco y planos, Perfil sala de trofeos) con nuestros datos.
- Productos nuevos para lo que está de escaparate en la Premium v3 ("Pronto").
- HECHO 16/11 y VISTO CON PLAY (publicado, versión 777): los paquetes v4 de Grok (carga, diario, fin de nivel y pausa, menú de animales, minijuegos, diálogos, iconos). Ver README "Las pantallas v4 de Grok". FALTA: ver las celebraciones con Play, la barra en juego de los minijuegos, la Pesca v4, y cambiar los iconos viejos por los v4.
- 16/11: en el MÓVIL los botones de inicio no respondían (solo la Tienda). Arreglado (el HUD va por encima del joystick táctil); FALTA que el dueño lo confirme en su móvil.
- Mando de consola en el editor y en la tienda (navegar con el mando).

## 4. Historia y estructura (plan de las Pistas)
- H5: la Primavera completa (Primera Luz pulida, dos niveles nuevos y el
  del guardián Colibrí). Es la PRIMERA PUBLICACIÓN (H7), solo con la
  Primavera; las demás Pistas en gris.
- H6: el Desierto (Caravana, Persecución, La tormenta ordenadas y Ruta de
  Ámbar rehecha como nivel del T-Rex), para la primera actualización.
- Las demás escenas de cine (cortas), con las reglas de cine del plan.
- Cubos (fragmentos) y portales de los biomas (fase E del plan de
  economía).
- (DESCARTADO 15/11: "no más accesorios para la línea")

## 5. Lobby
- HECHO 15/11: la cueva rehecha (colina escalonada, entrada de madera).
- Fase 8, segunda tanda: los peñascos del borde, la Selva algo vacía,
  granero/templo/saloon/pirámide/cerezos.
- Los animales, nuevo diseño: LO HACE GROK (15/11). Encargo listo en
  `ENCARGO_GROK_ANIMALES.md`; esperar a que el dueño pase lo que haga
  (imagen + ficha de bloques por especie, en `assets/grok/animales/`).
- HECHO 15/11: el fallo de la vaca (los demás ya ven el animal que montas;
  falta verlo con dos jugadores de verdad).
- Juegos de mesa con identidad (faltan las imágenes de Grok,
  `ENCARGO_GROK.md`).

## 6. Probar con Play (lo dijiste: "lo hacemos después")
- Los niveles 1-4, las prácticas 91-93 y Senda de Escarcha.
- El editor jugando: línea de tiempo, menú circular, herramientas de zona.
- La lista `PRUEBAS_STUDIO.md` (de arriba abajo).
- Una compra de prueba en Studio (pases y productos).

## 7. Niveles (al final)
- Rehacer Ruta de Ámbar cuando digas "llévalo a Ámbar": quitar los tres
  calcos (apagón, plano con bloques, rejilla con luces) por ideas propias.
- Mejorar el dibujo de la corona (el sprite).
- Tu opinión sobre las prácticas Caravana y Persecución.
- Meta: mínimo 3 niveles bien hechos para publicar, con el arquitecto
  (`claude_check` en PASS).

## 8. Más adelante
- Modos de juego del editor sin salir del botón único (p. ej. dos líneas
  espejo).
- Niveles ocultos, la Comunidad con niveles aprobados, portada/importar/
  exportar en el editor (E6).
- Filtrar la nota del dueño al rechazar niveles (no urge).
- Subir a GitHub cuando lo pidas (ahora no).

## 000000. HECHO (19/11): juegos de mesa v5 de Grok montados (README "Los juegos de mesa v5 de Grok, montados")
Paquete de Grok de los juegos de mesa (tablero-v5 + fichas-v5) en
`dancing-line/assets/grok/juegos-mesa-v5/`: las 122 imágenes SUBIDAS (ids en
`KitV4/IdsMesaV5.luau`; 6 achicadas a 1024 px, su factor en `I.ESCALA`).
Escrito `StarterPlayerScripts/BoardGamesV5.luau` (panel, cabecera, tarjetas
con retrato, reloj, botones oro/pergamino/madera, marco/fondo, sprites de
fichas, tarjeta del final) pero AÚN NO SE USA. Falta conectarlo en
`BoardGamesUI`: panel 840x1032·0,7 con `UI.fit(panel,1280,790,0.45,1)`,
`V5.armar(panel,{title,who,status,hint})`, `boton()` → `V5.boton`
(Bot oro/maquina, Resign madera/bandera, Again/Pass/Dice pergamino), tablero
en `V5.TABLERO_CENTRO` con `V5.marco`, capa de sprites encima de las casillas
(`V5.ficha`), tarjetas en paint (`V5.retrato`, `V5.fichaDeLado`, `V5.brillo`),
`V5.reloj`, `V5.final` al acabar; ataxx a verdes/moradas y serpientes a
claro/oscuro. Probar con Play y publicar si el dueño lo pide.
FALTA de los juegos de mesa v5: la versión de MÓVIL (hoja inferior,
`hoja_inferior` + `hoja_asa`), el giro animado del Reversi (`reversi_giro_1..3`),
el dado animado en serpientes (`dado_1..6`), las bandejas de capturas, el
autómata en 3D sentado en la silla de la máquina (hay hoja de referencia en
`automata-v5/png/referencia`), y que el dueño lo mire y diga qué cambiar.
OJO: si Studio se reinicia, darle a "Connect" en el plugin de Rojo.

## 0000000. Minijuegos del parque QUITADOS (19/11): esperan los NUEVOS del dueño
Sus sitios, de césped reservado (`Lobby.SITIOS_LIBRES` en Lobby.luau). Para
poner uno nuevo: añadirlo a `Lobby.MINIGAMES` (at, pathFrom, radius) y a
`Minigames.GAMES` (premio), construirlo en `minigames(model)` y su cliente en
`LobbyGames`; el kit de pantallas `KitV4/MinijuegosV4` sigue disponible.
