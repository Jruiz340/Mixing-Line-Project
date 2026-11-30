# Notas para Claude — Mixing Line (reorganizado el 21/11/2026)

Juego de Roblox **Mixing Line**: una línea avanza sola y giras al golpe de la
música (tipo Dancing Line), con un lobby-campamento enorme alrededor. Código
en `dancing-line/` (Rojo + Luau). **El dueño habla español: responde en
español sencillo, sin tecnicismos.**

Este archivo es CORTO a propósito. La historia completa de todas las sesiones
(antes estaba aquí) vive en `docs/HISTORIAL_CLAUDE.md`: léela solo si buscas
algo concreto (grep). Lo hecho, con fecha, en `dancing-line/README.md`
(documento vivo; cada cambio se documenta ahí en el mismo commit). Lo que
falta, en `PENDIENTES.md` (las secciones con MÁS ceros son las más nuevas).

## TRASPASO 30/11/2026 (mañana) — EMPIEZA AQUÍ
**Estado:** todo en commit (rama `claude/cool-babbage-3hj4ks`, último `aec8221`
+ este traspaso), lugar guardado v1042. PUBLICADO hasta la Fase 7 (30/11
04:03 UTC); las cámaras de las escenas (Fases 8-9) están SIN publicar.
**Hecho en este turno** (todo en README, secciones del 29-30/11):
- El Campamento en DOS PISOS (`PLAN_LOBBY_ARRIBA_ABAJO.md`, tandas 1-6 hechas):
  LA CAVERNA (`Caverna.luau`) bajo el parque con montacargas, luz de cueva
  (`CavernaCliente`), hormiguitas y vida (`CavernaVida`), la cueva EN OBRAS
  (madera), y abajo, en sus grutas (`Caverna.GRUTAS`): los 5 minijuegos, el
  Club, la Academia, el Taller y el Escenario de baile. `CalidadGrafica`
  esconde el piso en el que no estás.
- Historia (`PLAN_FASES_HISTORIA.md`): Fase 6 (Escenario + Gran Teclado +
  Calderón al ESTE, `Lobby.ESCENARIO_HISTORIA`; 25 golems de estatua en DOS
  filas, `TecladoGolems`), Fase 7 (Mirador, Muelle en el lago, Foso y Cámara
  del Eco BAJO la cueva con trampilla; `Lobby.fase7Frames`), Fases 8-9 (las
  cámaras de las 23 escenas con `Historia/Escenas/ResolverParque`; F7 en
  Studio las reproduce). Todo lo de la historia empieza CERRADO / gris.
**TANDA D, primera parte HECHA (30/11, otra sesión; README "TANDA D (primera
parte)", SIN publicar):** `StoryData` v2 (Prólogo + 7 Pistas + Núcleo + Bis, 25
teclas del LORE, niveles existentes enlazados por `levelId`, ids viejos por
`ALIAS`), Gran Teclado reordenado al LORE, `GetHistoria`/`HistoriaCambio` en
ProgressService y el cliente `HistoriaParque` (adopta Lobby1/2 con el atributo
`I` de cada pieza y los pinta: teclas, estandartes, Escenario, Calderón, Fase 7,
trampilla; estatuas despiertas vía atributo local `HistoriaTeclas`). Los puntos 1
y 2 de abajo están hechos; FALTAN el 3 (escenas) y el 4 (Páginas, logros, títulos).
**SIGUIENTE: la TANDA D** (que la historia avance al jugar). Por orden:
1. `StoryData` sigue los 5 actos de la biblia: reordenarlo a Prólogo + 7
   Pistas + Núcleo + Bis según `LORE.md` v2 (manda LORE).
2. En el cliente, con el progreso del jugador: `ConstruirLobby1.aplicarProgreso`
   (teclas, estandartes, Escenario 0-5, Calderón) sobre `workspace.Lobby.Lobby1`
   y `ConstruirLobby2.aplicarProgreso` sobre `Lobby2` (abre Mirador, Muelle,
   Foso, Eco); despertar las estatuas (`TecladoGolems`, color en `ColorVivo`)
   y abrir la tapa de la trampilla del Foso (`Caverna.TrampillaFoso`).
   OJO: hay que construir los "lobby" (tablas) a partir de los Models ya
   hechos por el servidor (CL.construir devuelve la tabla; el cliente no la
   tiene): o se arma en el cliente o se reescribe el pintar sobre los Models.
3. Lanzar las escenas cuando toque (`EscenaCamara.reproducir(id, {resolver,
   marco})` con `ResolverParque.nuevo()`), esconder el HUD mientras duran y
   mover personajes con `EC.conClips` (Sombra/GolemHistoria/Mentor).
4. Las 10 Páginas, logros y títulos (ver `PLAN_FASES_HISTORIA.md`).
Pendientes sueltos: unir la Galería con la cueva (no cabe el montacargas en
su sala; `Caverna.montacargasGaleria` ya existe), puntos de la plaza de las
escenas (`EscenasData.PUNTOS`: fuente, cerezo, cable...) a sitios reales,
calles y rutas de arriba, probar en un MÓVIL de verdad.
**Trucos aprendidos (importantes):** si Studio se reinicia, Rojo se
desconecta (comprobar con `string.find(modulo.Source, ...)` y reconectar:
abrir el widget, Connect, Accept con clics); el terreno va de 4 en 4 (el
suelo de la cueva está en -106); los rayos no ven el terreno recién escrito
hasta el siguiente fotograma (por eso `Caverna.paredes` va diferido); durante
`Lobby.build` el modelo aún no está en el mundo (GetPartsInPart no lo ve);
las pruebas de Lune tardan ~5 min (correrlas en segundo plano).

## Turno actual (21/11/2026) — leer primero
- El dueño trabaja con DOS sesiones de Claude por turnos: deja aquí arriba,
  en 5-10 líneas, qué hiciste y qué falta antes de que se acabe tu uso.
- Grok entrega el martes los minijuegos 3-5 (Duelo, Orquesta, Campanería). Ya
  están el 1 (Tambor del Compás, con modo Dúo) y el 2 (Comba de los Golems),
  publicados. Mientras: buscar fallos, optimizar el lobby para móvil y la
  calidad gráfica ajustable (ver PENDIENTES, sección más nueva).
- HECHO el 21/11 (PUBLICADO, v891): búsqueda de fallos (sin errores de código),
  `CalidadGrafica` (Ajustes → Gráficos → Calidad: AUTO/BAJA/MEDIA/ALTA; plaza
  de ~14 a 30-61 FPS) y la rueda de Ajustes arriba a la derecha de la plaza.
  Falta probarlo en un móvil de verdad (PENDIENTES, sección 00000000000).
- HECHO el 21/11 (noche, PUBLICADO): muros con puerta entre las 8 zonas
  (`Lobby.ZONE_WALL`; cada cara con los adornos de su zona; las puertas SOLO
  se abren para el dueño, en `LobbyGates`), puertas del seto arregladas (se
  abren hacia el parque: antes atravesaban el arco de la cúpula), lago grande
  de los koi, fauna sobre el hielo y con rutas nuevas, y dinero de pruebas en
  el panel del dueño (`OwnerWallet`). Publicado (versión 900, 23:42 UTC).
- HECHO el 21/11 (última tanda, PUBLICADO 22/11 00:54 UTC, guardado v913): ZONAS CERRADAS para
  todos menos el dueño (seto incluido, techo invisible, vigilante `ZonasService`;
  `Lobby.ZONE_UNLOCK` espera qué nivel abre cada zona), VIDA EN LAS 8 ZONAS
  (`BiomasVida`: escenas, túneles, relleno de claros), partículas por zona
  (`AmbienteZonas`), animales que no atraviesan cosas (`Lobby.mapaObstaculos`) y
  parpadeos arreglados. Luego: bancales en los cultivos, molino girado, vallas y
  establo en la granja, y los animales ya no huyen del jugador. Ver PENDIENTES,
  sección 0000000000000. Y la tercera vuelta y las siguientes (pingüinos repartidos, sabana dorada, prados, noobs con 5 trajes por zona y 5 por portal, portales tematizados; PUBLICADO 22/11 01:53 UTC, v922). Después, PUBLICADO 22/11 03:28 UTC (v927): noobs con ropa R6 de verdad y sombreros 3D (`Animales/RopaNoob`, `tools/noobs/`): color, sonido,
  bandadas y peces por zona (`AmbienteZonas`), lomas, dunas, ladera del fondo y
  peñascos verdes (README "Las zonas, más LINDAS").
- HECHO el 22/11 (SIN publicar, guardado v934): NOOBS con ropa R6 de verdad y sombreros 3D
  (`Animales/RopaNoob`, 20 trajes por zona en `RopaNoobTrajes`, herramientas en
  `tools/noobs/`), PACK DE ANIMACIONES `AnimNoob` (movimientos, objetos en la mano,
  montar sobre el asiento del animal) y 4 NOOBS DE OFICIO por zona. README, "Noobs: PACK
  DE ANIMACIONES...".
- HECHO el 22/11 (PUBLICADO v952): ZONAS MÁS LARGAS (`Lobby.BIOME_RING.outer`
  596, `GROUND_RADIUS` 610) y un PUEBLITO por zona (`PueblosZonas.luau`). Noobs
  de oficio: 8 por zona con ACTIVIDADES (`ActividadesNoob` + `oficioThink`).
- HECHO el 22/11 (noche, SIN publicar): la mina con sala bajo tierra SOLO en el
  oeste; las demás zonas su REMATE (silos, aserradero, santuario, árbol gigante,
  noria, lapa, termas). Noobs con RUTAS A* (`RutasNoob.luau`, no pisan vallas ni
  se traban), 32 sombreros (19 nuevos) bien colocados, accesorios de piezas,
  24 LOOKS por zona y CARAS según lo que hacen (`RopaNoob`). README "PUEBLITOS".
  Escalera de la mina del oeste comprobada (se baja hasta la sala).
- HECHO el 23/11 (PUBLICADO todo, v975): árbol gigante, noria con radios y ruedas que giran
- HECHO el 23/11 (tarde, PUBLICADO v977): noobs SIN globos de texto (BOCADILLOS=false);
  cosas que giran (RuedaGira: molinos, bomba, noria, aserradero), que se mecen
  (Balancea: banderines, ropa tendida, campana) y fuegos que titilan (Parpadea),
  todo en AmbienteZonas. README "Más vida".
- 23/11: quitado el botón "Saludar" de los noobs (tapaba la pantalla en móvil;
  BOTON_SALUDAR = false). PUBLICADO (v978).
- 23/11: pulido sin solapes en los pueblos (README "nada se atraviesa"). SIN publicar.
- 28/11: RECIBIDOS (sin trabajar, esperar el aviso del dueño) los paquetes de los
  minijuegos 3 Duelo, 4 Orquesta y 5 Campanería, ordenados en
  `dancing-line/assets/minijuegos/` con su índice `RECIBIDO.md`, y la BIBLIA DE LA
  HISTORIA «La Última Nota» (fase 1 de 14) en `historia/`. Índice general: `ENTREGAS.md`.
  El dueño mandará más cosas; luego, trabajar los juegos y seguir su plan.
  (etiqueta `RuedaGira`, AmbienteZonas), silos distintos. README "Pulido".
- 28/11 (el dueño: "a trabajar", por orden): HECHO el DUELO DE LÍNEAS (minijuego 3;
  README "EL DUELO DE LÍNEAS"): zona en el prado de la antigua Lluvia (grid 35.5,
  6.5, sin solapes comprobados), `MinijuegoDuelo` + `DueloUI`, `DueloService`,
  imágenes y sonidos subidos, pago `"duelo"`, prueba `Duelo.spec` (Studio 437/437).
  SIN publicar. SIGUIENTE: la ORQUESTA (su prado ya es del Duelo: buscar sitio
  libre de verdad, la zona puede ir girada; el dueño: "cuidado con el espacio del
  mapa, puedes hacer cosas bajo tierra o elevadas"), luego Campanería y la historia.
  Si Studio se reinicia, comprobar que Rojo reconectó (los cambios no llegan).
- 28/11 (tarde): HECHA la ORQUESTA DEL GRANERO (minijuego 4; README "LA ORQUESTA
  DEL GRANERO"): prado entre Galería y Academia (grid -5, 36.5), `MinijuegoOrquesta`
  + `OrquestaUI`, `OrquestaService`, 142 sonidos y 101 imágenes subidos, pago
  `"orquesta"`, Bravos guardados (`_orquestaBravos`), `Orquesta.spec` (Studio
  438/438). Visto con Play con autómata: Bravo y +63 notas. PUBLICADA (21:54 UTC).
- 28/11 (noche): HECHA la CAMPANERÍA (minijuego 5; README "LA CAMPANERÍA"): prado
  entre el Tambor y el camino de la Granja (grid 58, 30), `MinijuegoCampanas` +
  `CampanasUI`, `CampanasService`, 142 sonidos y 106 imágenes subidos, pago
  `"campanas"`, `Campanas.spec` (Studio 439/439). Visto con Play: Repique, +45
  notas. YA ESTÁN LOS 5 MINIJUEGOS. PUBLICADA (22:36 UTC, guardado v1012).
  OJO: si las capturas de Studio salen negras, Studio está minimizado (el dueño
  dio permiso para traerlo al frente).
- 29/11: HISTORIA, primera tanda (README "HISTORIA «La Última Nota», primera
  tanda"): los 14 personajes (sombra + mentores) y el despertar de los 25 golems
  en `Animales/` (ConstruirAnimal parcheado a mano), `StoryData`, pruebas
  `Story.spec` y `HistoriaPersonajes.spec` (Studio 437/437). Nada visible aún. SIN
  publicar. Luego, el dueño: UNA sola historia (LORE de base + toda la biblia):
  HECHO `LORE.md` v2 (manda sobre todo texto; v1 en `docs/`). Falta que lo lea, y
  confirmar el Foso (= Galería, propuesta) y Espejo/Dúo de pareja (no existen).
  PLANES VIGENTES (leer antes de seguir): `PLAN_FASES_HISTORIA.md` (tandas A-E
  de la historia) y `PLAN_LOBBY_ARRIBA_ABAJO.md` (APROBADO por el dueño, 29/11:
  "Dale"): el Campamento en DOS PISOS. Arriba lo esencial (plaza, tienda, Salón
  de la Fama con sus podios, Desafío, donadores, Mundos, Torre, lago, fuente,
  picnic, amigos) + el Escenario y el Gran Teclado de la Fase 6 en el lado este;
  abajo, LA CAVERNA (= el Foso de la historia), ~60 studs de alto, ambiente de
  cueva con HORMIGUITAS, setas, cristales, raíces, arroyo: ahí bajan los 5
  minijuegos, el Club, la Academia, el Taller y el baile. Se hace en 6 tandas
  (ver el plan); el estado de cada una, en PENDIENTES (sección más nueva).
  29/11 (noche): HECHA la TANDA 1, LA CAVERNA vacía (README "LA CAVERNA (tanda
  1..."): cueva bajo el parque (suelo -108, techo -48, radio 226), ambiente de
  cueva, 9 grutas reservadas (`Caverna.GRUTAS`) y el montacargas junto a la
  roca de los amigos (`Caverna.luau`, `CavernaService`, `CavernaCliente`).
  Probado con Play (baja, sube, se queda abajo). PUBLICADA (22:57 UTC, guardado
  v1019).
  29/11 (noche, el dueño: "quita los hongos, mejores piedras y paredes, mejor
  luz, y sigue con todo sin pedir permiso"): cueva rehecha (sin setas, roca,
  capas, entibados, luz cálida `Caverna.LUZ`, radio 272, 9 grutas) y TANDA 2
  HECHA: los 5 minijuegos en sus grutas (`Lobby.MINIGAMES[id].cueva`).
  TANDA 3 casi hecha: Club, Academia, Taller y Escenario en sus grutas
  (README "TANDA 3"); falta unir la Galería (no cabe el montacargas en su
  sala: hueco nuevo en la pared). TANDA 4 HECHA: hormiguitas, luciérnagas,
  gotas y sonido (`CavernaVida`); suelo de la cueva parejo a -106 (el terreno
  va de 4 en 4). Tandas 1-4 PUBLICADAS (30/11, 02:32 UTC).
  30/11: TANDA 5 (primera parte): el Escenario, el Gran Teclado y el Calderón
  de la Fase 6 (paquete de Grok en `Historia/Lobby1/`) puestos al este
  (`Lobby.ESCENARIO_HISTORIA`, README "TANDA 5"), en silencio (gris). SIN
  publicar. Y los 25 golems de estatua en DOS FILAS (blancas sobre su tecla,
  negras atrás en peanas: en una fila se pisaban) y Doña Concha
  (`TecladoGolems`, cliente). Falta: pintarlo con el progreso de cada jugador
  (tanda D), calles y rutas de arriba, y unir la Galería.
  30/11: TANDA 6 HECHA: `CalidadGrafica` esconde el otro piso (modelos, luces,
  efectos) según dónde está la cámara (README "TANDA 6"). Falta probarlo en
  un móvil. SIN publicar.
  30/11: la cueva EN OBRAS (madera: vías, pórticos, pasarelas, andamios,
  armazones; README "LA CUEVA EN OBRAS") y la FASE 7 puesta (README "FASE 7"):
  Mirador al noreste del Escenario, Muelle en el lago de la pesca, Foso y
  Cámara del Eco BAJO la cueva con su trampilla (`Caverna.TRAMPILLA`); todo
  cerrado hasta la tanda D. PUBLICADO (30/11, 04:03 UTC).
  30/11: FASES 8-9: las cámaras de las 23 escenas en el parque real
  (`Historia/Escenas`, `ResolverParque`; F7 en Studio, README "FASES 8 y 9").
  SIN publicar. SIGUIENTE: la tanda D (la historia avanza con el progreso:
  lanzar escenas con HUD oculto y personajes, encender teclas y golems, abrir
  las zonas de la Fase 7, las Páginas). OJO: si Studio se reinicia, Rojo se
  desconecta: reconectar (ver más abajo).
  Si Studio se reinicia y Rojo no está: `rojo serve` desde dancing-line/ (en
  segundo plano) y pulsar "Connect" y "Accept" en el plugin (clic con user32 en
  las coordenadas de una captura de pantalla; permiso del dueño).
- HECHO el 22/11 (noche 2): NOOBS VIVOS: charlas por
  turnos con bocadillos (`FrasesNoob`), entran y salen de sus casas (puertas que
  se abren; `Puerta_/Dentro_/Alto_` en PueblosZonas), botón "Saludar", martillo
  con anticipación y partículas al golpear (`AnimNoob.golpe`). README "Noobs VIVOS".
- El dueño prueba casi todo él mismo; habrá una sesión de pruebas con varios
  jugadores (Dúo, Comba, juegos de mesa). Los NIVELES se dejan para el final A
  PROPÓSITO (memoria `estrategia-niveles-al-final`).

## Reglas del dueño (no cambiar sin preguntar)
- **No publicar en Roblox** si no lo pide en ese mensaje. **No push** a GitHub
  ("no subas a github, no es necesario aún"). Commit sí, siempre.
- Rama `claude/cool-babbage-3hj4ks`. Place "Línea de mezcla™ (ALFA)",
  placeId 105820298530886, universo 10766271409.
- Estilo: voxel, nada infantil, poco saturado, **sin emojis** (iconos propios),
  madera/latón/pergamino. Tipografía v5: crema casi todo, **latón (dorado)
  SOLO en premios y récords**. Lo que se vende con Robux, de calidad y
  enseñado TAL CUAL (vista 3D real), nunca un dibujo parecido.
- Historia en `LORE.md` (manda sobre todo texto). **Los diálogos no explican
  reglas de juego.** Estructura en `PLAN_MUNDOS_Y_GUARDIANES.md`.
- **Nada se genera solo** en los niveles (inicio, meta, diamantes, coronas,
  checkpoints los pone el dueño). No inventar niveles si no lo pide; para
  niveles, primero `dancing-line/tools/levels/arquitecto/PARA_CLAUDE.md` y la
  skill `hacer-nivel`. Nunca tocar `src/.../Levels/` sin "promover".
- Trabajar POR TANDAS: hacer un bloque, probar con Play, capturas, seguir.
- Monedas = **notas**; también corazones y cubos. El editor está abierto a
  todos (`Config.editorOpen`); lo oficial solo de `Config.editors`.

## Cómo trabajar aquí (probado)
- **Editar `src` sin tumbar Rojo**: `lune run tools/edit/patch.luau <fichero>`
  (bloques `@@@ ruta` / `<<<` viejo / `===` nuevo / `>>>`; CADA bloque con su
  propia línea `@@@`), `tools/edit/splice.luau` (entre dos marcadores) y
  `tools/edit/copy.luau <de> <a>` (archivos nuevos; NO crea carpetas: `mkdir -p`
  antes). Lune solo funciona desde `dancing-line/` (aftman). Fuera de `src`
  (docs, tools) se puede usar Write/Edit.
- **Comprobar**: desde `dancing-line/`, `lune run tools/test` (434/434 el
  19/11; `lune run tools/test Nombre` corre un archivo) y `lune run tools/compile`
  (476 archivos; vigila el tope de 200 locales de `LineClient`).
- **Studio (MCP)**: el id de Studio cambia al reiniciar (`list_roblox_studios`).
  Play con `start_stop_play`; en la carga, tecla Return; la primera llamada
  tras arrancar suele dar "Target is not reachable": repetir. Capturas con
  `screen_capture` (no traer Studio al frente si el dueño usa el PC). Botones
  con `user_mouse_input` + `instance_path`. StreamingEnabled: lo lejano no
  está en el cliente (`player:RequestStreamAroundAsync(pos, 8)`). Parar el
  Play al acabar.
- **Publicar** (solo si lo pide): `save_place` y luego
  `powershell -File dancing-line/tools/studio/publicar.ps1` (trae Studio y
  pulsa Alt+P); confirmar en el registro de Studio
  (`%LOCALAPPDATA%\Roblox\logs\*Studio*.log`, "Publish succeeded").
- **Subir imágenes**: `dancing-line/tools/studio/servir_imagenes.ps1 -Dir
  <carpeta> -Port 8781 -Seconds 900` (servidor local) + `upload_image` de 18 en
  18 (máx. 1024 px). **Subir audio**: `open_cloud_invoke` POST
  `/assets/v1/assets` (assetType Audio, userId 996849004, el archivo DENTRO de
  `dancing-line/assets`), luego GET `/assets/v1/operations/<id>`. Muchos
  sonidos: hojas con `tools/audio/hojas.luau` (un .ogg con todos, sin
  recodificar) y módulo de ids generado (ver `tools/minijuegos/hojas_*.luau`).

## Dónde está todo (código)
- `src/ReplicatedStorage/DancingLine/`: módulos compartidos. Juego de la
  línea: `Run` (simulación y juez), `World`, `Stage`, `LevelData`, `Levels/`.
  Lobby: `Lobby.luau` (construye TODO el parque; `Lobby.solidificar`,
  `Lobby.MINIGAMES`), `Decor`, `Theme`. Economía y tienda: `Config`,
  `Economy`, `Skins`, `Premium`, `Offers`, `Ruleta`, `Achievements`, `Daily`.
  Personajes: `Animales/` (ConstruirAnimal + AnimalAnimator + datos y clips de
  62 animales, 28 golems, 5 personajes; `Sonidos/`). Minijuegos de ritmo:
  `Minijuegos/` (`RitmoCore`, `Tambor/`, `Comba/`). Juegos de mesa:
  `BoardGames` + `JuegosMesa` (20). Pesca: `Pesca`. Torre: `TorreArriba`.
- `src/StarterPlayer/StarterPlayerScripts/`: `LineClient` (el juego y la
  plaza), `LobbyLife` (vida del parque), `LobbyFauna`, `LobbyGolems`,
  `LobbyGames` (pesca, torre, minijuegos: `MinijuegoTambor`/`TamborUI`,
  `MinijuegoComba`/`CombaUI`), `BoardGamesUI`, `SkinShop`, `Editor/`,
  `KitV4/` (pantallas v5: `PausaV5` = pausa y ajustes, `RuletaV5`...).
- `src/ServerScriptService/`: `ProgressService` (datos, notas, premios,
  compras), `LobbyService`, `BoardService`, `TamborDuoService`,
  `CombaService` + `Minijuegos/` (CombaServidor), `Tests/*.spec.luau`.
- `assets/`: paquetes del dueño (minijuegos, grok, sonidos, ui...).

## Memoria
La carpeta de memoria de Claude se copia también a `memoria-claude/` (raíz)
para que viaje con git: al acabar, vuelve a copiarla.
