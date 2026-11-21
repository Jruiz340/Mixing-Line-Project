# HISTORIAL de las notas para Claude (hasta el 19/11/2026). El CLAUDE.md de la raíz es ahora corto; esto es el archivo completo de antes, sin tocar.

# Notas para Claude (traspaso, 04/10/2026; laptop nueva, 13/11/2026)

## TURNO DE TRABAJO (19/11/2026, noche) — LEER PRIMERO
TAMBIÉN (después): el Tambor con GUÍA DEL RITMO y COLISIONES en personajes y
lobby (README), y LA COMBA DE LOS GOLEMS (minijuego 2 de 5) montada y
publicada (README "LA COMBA DE LOS GOLEMS"; PENDIENTES sección 0000000000).
Luego, la SEGUNDA VUELTA de la Comba (README "La Comba, segunda vuelta"): golem
centrado, X arreglada, más lenta y progresiva con 3 vidas, tú visible al saltar.
`PENDIENTES.md`, sección **000000000**: EL TAMBOR DEL COMPÁS (minijuego 1 de
5 del dueño) montado, con el MODO DÚO activo (`TamborDuoService`) y PUBLICADO (v876). Falta
probar el dúo con dos jugadores reales. Sin push; sin publicar.

## TURNO DE TRABAJO (18/11/2026, última noche) — LEER PRIMERO
`PENDIENTES.md`, sección **00000**: SONIDOS de golems y animales hechos
(1170 sonidos en 31 hojas de audio subidas; `tools/audio/hojas.luau` junta
.ogg sin recodificar, `SonidosCore` toca cada trozo con PlaybackRegion) y
el encargo de Grok para los juegos de mesa (`ENCARGO_GROK_JUEGOS_MESA.md`).
Truco: las subidas de Audio por Open Cloud solo aceptan archivos dentro de
`dancing-line/assets` (carpeta aprobada); la primera llamada de un lote a
veces da "400 Bad request": repetirla.

## TURNO DE TRABAJO (18/11/2026, madrugada)
Lo último de la sesión de la pesca y el club está en `PENDIENTES.md`,
sección **0000**: pesca completa, palanca para ELEGIR el cielo, cubos junto
a los corazones, torre del ritmo hasta 426, club de juegos remodelado y LA
NOVIA en la plaza (todo con commit y en el README). HECHA después la
**Galería de juegos bajo tierra** en lugar del laberinto (README, "La
Galería de juegos bajo tierra"): caseta, escalera de dos tramos, sala con
las 15 mesas de `JuegosMesa`, fichas 3D y pantalla; vista con Play (go,
serpientes, mancala). Falta jugar los otros 12 con Play y que el dueño la
mire. Sin push, sin publicar.

## TURNO DE TRABAJO (18/11/2026, última tanda) — LEER PRIMERO
Lo hecho y lo que falta está en `PENDIENTES.md`, sección **000** (editor
privado, ruleta con notas, 22 logros nuevos y pantalla `LogrosV5`, títulos
sobre la cabeza, Nebulosa con estrellas, Pack con +15 % notas y suerte x1,5).
FALTA, en orden: la PESCA como modo de juego completo, la ACADEMIA del
editor con el arte nuevo, crear las INSIGNIAS (falta un permiso del dueño).
Regla nueva del dueño: lo que se vende se enseña TAL CUAL (vista 3D real
`Vitrina3D`, iconos de pases = fotos reales), nunca un dibujo "semejante".

## TURNO DE TRABAJO (18/11/2026, noche)
La otra sesión hizo la revisión que pidió el dueño (todo en el README,
"Revisión del 18/11/2026 (noche)", y en `PENDIENTES.md`, sección 00): la
guía nueva (`LineaGuia`), los adornos de pago rehechos y 5 nuevos de Robux
(`LineDecosPremium`, pases en `Premium.PASSES`), los cubos (`Economy` 5,
`UseCube`/`BuyCube`), música por cielo, arreglos de menús, tienda y lobby,
`ECONOMIA_REVISION.md` y `ENCARGO_GROK_PASES.md`. El dueño: "no quiero ser
mediocre": todo lo de Robux, de muy buena calidad. Crear pases/productos
espera a que apruebe `dancing-line/assets` en las MCP Permissions de Studio.
OJO con `tools/edit/patch.luau`: cada bloque `<<<` necesita su propia línea
`@@@ ruta` (si no, solo se aplica el primero y dice "ok").

## TURNO DE TRABAJO (18/11/2026, tarde) — leer primero si vienes a relevar

El dueño trabaja con DOS sesiones de Claude por turnos (cuando a una se le
acaba el uso, sigue la otra). Esto es lo último que dejó la otra sesión;
todo con commit en la rama `claude/cool-babbage-3hj4ks` (NO push: "no subas
a github, no es necesario aún") y guardado en el place (versión 811).
**No publicar en Roblox si el dueño no lo pide en ese mensaje.**

Hecho el 18/11 (detalle en `dancing-line/README.md`, secciones del 18/11):
- **Tipografía v5** ("Mixing Rótulo", `KitV4/FuenteRotulo` + `BitmapText`):
  crema (blanca) en casi todo, **latón (dorado) SOLO en premios y récords**,
  tinta sobre pergamino. Todas las imágenes v5 en `KitV4/IdsV5`.
- **Pantalla de carga v5** (`Loading.client.luau`), con arreglo: si se armaba
  tarde se quedaba en 0 % sin ENTRAR (ya se pone al día).
- **Pausa y Ajustes v5** (`KitV4/PausaV5.luau`): pausa, cuenta 3-2-1 y
  ajustes por pestañas (solo lo que funciona; el servidor guarda además
  sombras/resplandor/FPS en `_settings`). "Más ajustes" del Perfil abre esto.
- **Ruleta del ritmo** (`Ruleta.luau` reglas + `KitV4/RuletaV5.luau`): un
  giro gratis al día, 8 premios aprobados por el dueño, premio seguro a los
  10 giros; botón en la plaza bajo OFERTAS; el servidor decide (`SpinRuleta`).
- **Cúpula con 9 cielos y palanca** (`DomoCielos/*`, `DomoCielosCliente`):
  el primero es "El campamento" (el de siempre); los 8 de Grok con sus
  imágenes subidas. Falta: **música de cada cielo** (vacía = suena la plaza;
  la elige el dueño).
- **25 golems de bioma** (`Animales/Golem`, `GolemsData`, clips;
  `LobbyGolems.luau`): a la entrada de su zona, a un lado del camino, sin
  chocar (comprobado con Play). El dueño: "en un futuro los vamos a usar en
  la historia" (`LobbyGolems.de(nombre)`, `Golem.estatua/emerger/hablar`).
- **Césped** del terreno al mínimo (`GrassLength` 0,1). Si lo quiere más
  bajo, la única opción es quitar las briznas (`Terrain.Decoration`).

Lo que puede pedir después / quedó abierto:
- Que el dueño mire en Studio la cúpula (palanca, cielos), los golems y la
  ruleta, y diga qué cambiar. Publicar solo si lo pide.
- Música por cielo de la cúpula (ids en `DomoCielos/Config`, `musica`).
- El panel de calibrar sigue con el aspecto viejo (botón dorado).
- Lo de `PENDIENTES.md` (al día el 18/11).

Trucos que funcionaron hoy (laptop nueva, Studio id cambia al reiniciar:
`list_roblox_studios`):
- Capturas sin traer Studio al frente: `screen_capture` del MCP (sirve en
  Play). Botones: `user_mouse_input` con `instance_path` (si el nombre se
  repite, renombrarlo antes con `execute_luau`). En Play, para entrar:
  tecla Return en la carga; nivel: Espacio (baja plataforma), Espacio
  (empieza), P (pausa).
- Editar `src` con `tools/edit/patch.luau` / `copy.luau` (Rojo encendido).
  `copy.luau` NO crea carpetas: `mkdir -p` antes. Remotos nuevos en
  `default.project.json`: Rojo no los recoge sin reiniciarse (el servidor
  los crea igual con aviso; crearlos también en el place).
- Roblox oscurece el skybox de noche (por eso `Logica.relojVisible`).
- StreamingEnabled: lo lejano de las zonas no está en el cliente; antes de
  comprobar huecos, `player:RequestStreamAroundAsync(pos, 8)`.
- Subir imágenes: `scratchpad/serve.ps1` (servidor local) + `upload_image`
  de 18 en 18.

## LAPTOP NUEVA (13/11/2026) — leer primero

El dueño pasó el proyecto a una **laptop más potente** (misma cuenta de
Claude). **En la laptop nueva SÍ se puede darle a Play en Studio**
(`start_stop_play` del MCP, o pedírselo a él): por fin se puede probar el
juego de verdad. La regla "nunca Play" era solo por el PC viejo, que se
colgaba. Aun así: parar el Play al acabar y no dejar nada a medias en el
place.

Lo primero al abrir aquí:
1. **Memoria**: si tu carpeta de memoria está vacía, copia los archivos de
   `memoria-claude/` (raíz) a ella (ver `memoria-claude/LEEME.md`). Si ya
   tiene archivos, compara y quédate con lo más nuevo. Al acabar la sesión,
   vuelve a copiar tu memoria a `memoria-claude/` para que viaje con git.
2. **Herramientas** (comprobar con `rojo --version`, `lune --version`):
   Rojo **7.7.0** y Lune **0.10.3** (los fija `aftman.toml`; con Aftman:
   `aftman install` en la raíz y en `dancing-line/`), luau-lsp 1.69.0 (opcional).
   Roblox Studio con el **plugin de Rojo** y el **MCP de Studio** conectado
   a Claude. VS Code abierto en la raíz o en `dancing-line/` (da igual: el
   `default.project.json` de la raíz apunta al de `dancing-line/`).
3. **Comprobar que todo sigue bien**: desde `dancing-line/`,
   `lune run tools/test` (355/355 el 13/11) y `lune run tools/compile`
   (245 archivos).
4. **Git**: rama `claude/cool-babbage-3hj4ks` (muchos commits aún NO están
   en `main`). Remoto `origin` = GitHub `Jruiz340/Mixing-Line-Project`; el
   13/11 la rama local iba 154 commits por delante del GitHub (y 1 por
   detrás: "Icono y miniatura", 01/10, solo imágenes de `assets/branding`).
   El 13/11, a petición del dueño, se subió TODO (también lo que estaba en
   `.gitignore`) a esa rama y `main` quedó igual que ella: el repositorio
   privado de GitHub es la copia de seguridad completa. En la laptop nueva
   se puede clonar de ahí. Desde entonces, subir (push) cuando el dueño lo pida.
5. **El place**: "Línea de mezcla™ (ALFA)", placeId 105820298530886,
   universo 10766271409. Lo que vive SOLO en el place (no en git):
   `ReplicatedStorage.Prefabs` (18 modelos del desierto, corona y diamante
   v2/v1, Silla). El dueño debía guardarlo en Roblox antes de mudarse:
   abrirlo desde Roblox (no un archivo local viejo) y comprobar que
   `Prefabs` está; si falta, avisarle.
   **Montada el 13/11/2026** (receta en la memoria `montar-pc-nuevo`):
   Rojo y Lune por `aftman install`, Git por winget (no venía), y el MCP
   de Studio en `.mcp.json` de la raíz (se activa al abrir una sesión
   nueva de Claude con Studio abierto). Pruebas 355/355, compila 245.
6. **Rojo y los archivos**: en la laptop vieja, Write/Edit con Rojo
   encendido lo tumbaban (archivos `.tmp`). Seguir usando
   `tools/edit/patch.luau|splice.luau|copy.luau` para `src` hasta comprobar
   que en la laptop nueva no pasa.

### Lo último que se hizo (12-13/11/2026, todo con commit y en el README)
- Prácticas de Ámbar promovidas como niveles 91-93 (Caravana, Persecución,
  La tormenta), audio arreglado; la línea flota un poco (`Config.lineHover`).
- Corona y diamante v2 más grandes (`PathBuilder.PICKUP_SCALE`), paquete de
  assets v2 en `dancing-line/assets/` (memoria `paquete-assets-v2`).
- Cabaña de donadores (`LeaderboardCabana.rbxmx`) con 15 productos de
  donación (25 a 1.000.000 R$, `Config.donations`), top de donadores.
- Lobby: fogata en la plaza, cofre de racha rehecho, caminos de losas,
  setos voxel, escenario cambiado de sitio con la cabaña, salón de la fama
  con estatuas bailando, puerta del taller centrada, pantalla de carga nueva.
- Ofertas "como un nivel" (`Offers.luau` + `OffersUI.luau`), tienda con
  vitrinas oscuras y adornos 3D; fuera los efectos de neón/luz en líneas.
- **Editor, fases 1-8 de `PLAN_EDITOR.md`** (raíz): aspecto nuevo, paleta
  de comandos Ctrl+K, Esquema, Propiedades, Herramientas de zona, línea de
  tiempo con bucle A–B y mapa de dificultad, menú circular (clic derecho
  rápido), Academia con el capítulo "El taller pro".

### Lo último (13/11/2026, madrugada; README: "Fase D, segunda vuelta", "Las OFERTAS, cuarta versión", "El CAMPAMENTO HERIDO")
- La historia vive en **`LORE.md`** (raíz): Coda, Lira, el Fundido. Manda sobre todo texto. Regla nueva del dueño: **los diálogos no explican reglas de juego** (LORE §9, regla 6).
- Prólogo rehecho con Coda y Lira y revisado plano a plano con Play. (15/11: el prólogo NUEVO de H3 quedó APROBADO por el dueño.)
- **15/11/2026**: lista viva de pendientes en `PENDIENTES.md` (raíz). El dueño quiere trabajar POR TANDAS (hacer un bloque, probar con Play, capturas, siguiente). Paquete de UI del dueño aplicado con `UISkin` (README "El PAQUETE ui-juego" y "Segunda tanda"). Productos de Robux (Fast Pass, corazones) aprobados; falta que el dueño apruebe la carpeta `dancing-line/assets/productos` para subir sus imágenes.
- Ofertas = escaparate quieto (nada parpadea). Campamento herido que se cura con los 4 canales (`CampRestore`, `Story.campStage`, remoto `CampSeen`).

### LO MÁS NUEVO (14/11/2026): la estructura de mundos y guardianes, APROBADA
El dueño dio su visión de la historia y aprobó la propuesta
**`PLAN_MUNDOS_Y_GUARDIANES.md`** (raíz; manda sobre la estructura, LORE.md
lo dice): 7 Pistas + el Núcleo, guardianes = skins, completar abre la
siguiente y el perfecto da lo extra, Fast Pass sin ventaja, **primera
publicación solo con la Primavera**, niveles más adelante con el plan de
Ámbar. HECHO el 14/11: `Pistas.luau` y la tienda con guardianes en silueta
gris (estatua en la vitrina) y lo de la línea delante (README, "Las PISTAS
y sus GUARDIANES"). **Anotado por el dueño para el futuro: más accesorios
para la línea.** HECHOS el 14/11: H2 (reloj del ritmo `Beat` + `LobbyPulse`,
README "Fase H2") y H3 (prólogo nuevo del universo de las Pistas, música
"Changing Colours", README "Fase H3"; APROBADO por el dueño el 15/11). Siguiente:
H4 (mapa del Pentagrama, desbloqueos, Fast Pass) y la tienda con el diseño
que mandó el dueño (zip "tienda-cabana", 14/11). Los niveles de verdad, al
FINAL; los modos de juego, más adelante. El 14/11 se publicó el place en
Roblox a petición suya (versiones 726 y 729).
Truco de prueba: para ver la tienda como un jugador normal, meter con el MCP
un LocalScript en PlayerGui que haga `Config.editors[uid] = nil` (el
`require` del MCP es otra copia del módulo). OJO: no capturar la pantalla
entera de Windows ni traer Studio al frente si el dueño está usando el PC.

### Qué toca ahora (en orden) — al día el 13/11/2026 (noche)
El 13/11 ya se jugó con Play en la laptop nueva (README: "Primer Play en la
laptop nueva", "El editor no abría", "Fase 9"): lobby revisado y arreglado,
tienda/Premium/donar vistos, el editor volvía a no abrir (arreglado), y la
fase 9 (menú en nogal y latón, `MenuArt.luau`) primera tanda hecha.
1. **Fase 9, terminar** (Premium ya hecha, vitrina de latón):
   más arte en la pestaña Editor del menú; que el dueño lo vea.
   El dueño: "además de encontrar fallos, es rediseñar o mejorar
   notablemente el arte de cada interfaz".
2. **Probar los NIVELES con Play** (el dueño: "lo de probar los niveles lo
   hacemos después, anótalo"): 1-4, prácticas 91-93, Senda de Escarcha y la
   lista `PRUEBAS_STUDIO.md`. Y el resto del editor (línea de tiempo, menú
   circular, herramientas de zona) jugando.
3. **El gran pedido futuro del dueño**: `PEDIDO_FUTURO_DUENO.md` (su
   texto). El estudio y el plan YA ESTÁN (13/11): `PLAN_HISTORIA_Y_ECONOMIA.md`
   (economía con números del código, historia "La Gran Mezcla", fases A-G).
   Esperan las respuestas del dueño a la sección 7 antes de construir.
   Las portadas de nivel (`LevelCovers`) ya están hechas.
4. Rehacer Ruta de Ámbar cuando él lo diga ("llévalo a Ámbar").
Truco del MCP: los clics por coordenadas van desplazados por la barra de
Roblox; pulsar botones con `instance_path` (si el nombre se repite, como
"Frame", falla: buscar otra ruta o reiniciar el Play).

## Tarjeta rápida (niveles) — 11/11/2026

1. Lee `dancing-line/tools/levels/arquitecto/PARA_CLAUDE.md`.
2. **No inventes niveles** si el dueño no lo pidió; prioriza herramientas.
3. Play en Studio: **solo en la laptop nueva** (ver arriba). Nunca `src/.../Levels/` sin promover.
4. Veredicto:  
   `lune run tools/levels/arquitecto/claude_check.luau guiones/<Id>.json`  
   → debe decir **PASS** antes de enseñar.
5. Promover solo con  
   `promover.luau … --dueño-dijo-promover` (y solo si el dueño lo dice).

---

Juego de Roblox **Mixing Line** (antes "Dancing Line"): un juego de ritmo
donde una línea avanza sola y giras al golpe de la música. El código vive
en `dancing-line/` (Rojo + Luau). El dueño habla español: responde en
español sencillo, sin tecnicismos innecesarios. Prueba en Roblox Studio
en su PC (Windows, VS Code abierto en `Mixing-Line-Projectdancing-line`).
En el PC viejo nunca se le daba a Play (se colgaba); **en la laptop nueva
(13/11/2026) sí se puede** (ver arriba). Todo lo de abajo está verificado con pruebas automáticas y
compilación, pero **nada del modelo nuevo se ha visto aún en Studio**. Lo
primero al retomar: pedirle que pruebe (él o su tester) y arreglar lo que vea.

## Dónde está todo

- `dancing-line/README.md` es el documento vivo: el plan por fases, cada
  decisión y cada cosa hecha (con fecha). **Léelo antes de tocar nada** y
  sigue la disciplina: cada cambio se documenta ahí en el mismo commit.
  Secciones clave: "Fase E — El Editor", "Fase V — Imagen y plaza",
  "El lobby", "La interfaz del editor", "Estado actual".
- `dancing-line/src/ReplicatedStorage/DancingLine/`: módulos compartidos
  (Run = la simulación y el juez, World.forRun = el mundo de un nivel,
  Stage = lee las piezas y anima, LevelData = formato y frontera de datos,
  Review = el Revisor, Lobby, Skins, Theme, Config, PathBuilder...).
- `dancing-line/src/StarterPlayer/StarterPlayerScripts/`: `LineClient`
  (el juego; ojo, roza el límite de 200 locales: agrega en tablas como
  `home`, `hud`, `results`, `lobbyUI`, `play`), `SkinShop`, `EditorHome`, `UI`, y
  `Editor/` (un módulo por herramienta; `init.luau` los lista y los ata).
- `dancing-line/src/ServerScriptService/`: servicios (Progress = progreso,
  notas y validación de corridas; Editor/EditorStore = niveles del editor;
  Lobby) y `Tests/*.spec.luau`.
- `dancing-line/src/ReplicatedFirst/Loading.client.luau`: pantalla de carga.

## Cómo comprobar (sin Studio)

Desde `dancing-line/`, con `rojo` y `lune` (0.10.x) instalados:

    lune run tools/test                     # todas las pruebas (las 3 de LineSkins tardan un poco)
    lune run tools/compile                  # que todo compile (y el tope de 200 locales)
    rojo sourcemap default.project.json -o sourcemap.json
    luau-lsp analyze --platform roblox --definitions=@roblox=<rbx.d.luau> --sourcemap sourcemap.json src

En Studio, con `Config.runTests = true`, RunTests imprime `[Pruebas] N/N bien`.
Rarezas de Lune (ya resueltas en `tools/test.luau`): no se puede leer
`part.Position` (usa `part.CFrame.Position` en el código del juego), una
misma instancia puede llegar como dos valores distintos (no la uses de
clave de tabla en pruebas; hay un `stableIdentity()` que salta esas
pruebas), `Random` no da los mismos números que Roblox.

## Decisiones del dueño (no las cambies sin preguntar)

- **EL MODELO NUEVO (04/10/2026)**: no hay camino. Un nivel son piezas:
  INICIO, META, suelo, sólidos, triggers (giro, velocidad al pisar y en un
  segundo, impulso), diamantes, coronas, checkpoints. Tocar gira 90°
  alternando; en el aire no gira; sin suelo se cae (gravedad fija). La
  simulación es `Run.luau` y la corren igual juego, editor y servidor. Ver
  el README, "EL MODELO NUEVO".
- **Nada se genera solo**: inicio, meta, diamantes, coronas y checkpoints
  los coloca el dueño a mano. Nunca añadir nada aleatorio ni automático.
- Niveles (05/11/2026): el Tutorial y Ciudad de Neón se BORRARON (lo pidió
  el dueño). Los niveles (datos en `Levels/`, cada uno lo arma su cuaderno
  `tools/levels/<Nivel>.luau`, ~5-12 min, y comprueba que se completa con
  margen): **Primera Luz** (1, valle), **Ruta de Ámbar** (2, desierto:
  saltos, velocidad, se desmorona), **Senda de Escarcha** (3, nieve:
  CAMBIOS DE RUMBO con cajas TurnHere, la cámara gira despacio; 06/11/2026,
  sin ver aún en Studio jugando) y **La Fragua** (4, volcán: el PRIMER MAPEO
  DEL DUEÑO, sus giros tal cual; él mapea con el botón "Mapear" y yo hago
  el resto, ver MANUAL "Los mapeos del dueño"). Medir canciones: `tools/levels/tempo/`;
  mirar un nivel por capturas: `tools/levels/studio/vista_previa.luau`. Lo que quiere el dueño, tras jugarlo y mandar un
  video del original: entornos variados y vivos (nada repetido ni quieto),
  camino que se forma, camino estrecho y elevado sobre terrazas, nada de
  "sector de prueba", gravedad suave (`Run.GRAVITY` 60), velocidad ligera
  (14 studs por golpe en este nivel; 12 por defecto). Ver README, "El
  primer nivel y la pantalla de niveles". La pantalla de niveles es
  `LevelSelect.luau` (cliente); entrar/jugar/acabar como el original,
  `PlayScreens.luau`. **PARA NIVELES (11/11/2026): primero
  `tools/levels/arquitecto/PARA_CLAUDE.md` + skill `hacer-nivel`.** El
  dueño prioriza herramientas del arquitecto (guion→validar→tira→linter→
  `0_puerta`), no inventar niveles sin pedirlo. Nunca Play; nunca
  `src/.../Levels/` sin “promover”. Manual/bitácora
  `tools/levels/MANUAL.md`, kit `tools/lib/LevelKit.luau` +
  `LevelProps.luau`. **ESTUDIO DE CAMINOS
  (`tools/levels/ESTUDIO_CAMINOS.md`)**: 44 tipos de camino
  del original con su receta. El dueño: "siempre el camino es lo mismo de
  siempre"; cada sección, con un tipo distinto. Incluye las rutas
  opcionales en ROMBO, y que andando la línea no sube escalones. YA EN EL
  KIT (05/11): `route.style` rails/racing/stones/walkway/trench/keys/none,
  `mesa.style` pillars/island/wall, y `spec.branches` (desvíos en rombo
  con diamantes, comprobados por L.verify). Prueba: `tools/levels/Muestrario.luau`
  (no es un nivel). Ruta de Ámbar los estrena (06/11): desfiladero,
  desvío de pasaderas con un diamante (`branchSolutions` en sus datos; la
  prueba de niveles comprueba la senda y el desvío), muralla y espina de
  pilares. Sin ver aún jugando en Studio. **MODELOS DE VERDAD (11/11)**:
  el dueño dijo que seguía "0 innovador, aburrido" y autorizó el generador
  3D de Studio (`generate_mesh` del MCP). 17 modelos del desierto en
  `ReplicatedStorage.Prefabs` (SOLO en el place: que lo guarde; ids en
  `tools/levels/modelos/modelos.json`), `L.prefab` en el kit, prefabs con
  escala (`sc`). **Se trabaja SOLO en Ruta de Ámbar** hasta que quede
  profesional (lo pidió él). Pendiente: rehacer el suelo de la senda y la
  cámara, historia y orden, sin solapes. **Después (11/11)**: el dueño dijo
  que los modelos puestos "a lo loco" no hacen nada y puso The Winter de
  ejemplo (estudiado en video: `ESTUDIO_CAMINOS.md` §14: 8 terrenos, un
  vocabulario, lleno y vacío, cámara por escena). Aprobó cambiar `Run`:
  **la línea ya SUBE Y BAJA ESCALONES andando** (`Run.STEP_MIN`, marca
  `"step"`; `spec.steps` en el kit). PENDIENTE: rehacer Ruta de Ámbar con
  esa regla. Ver la memoria
  `niveles-profesionales-modelos` y el MANUAL. Al acabar un nivel, apuntar en la bitácora
  lo aprendido y lo que dijo el dueño.
- La guía de giros y la línea se eligen ANTES de la canción (botones
  🧭 Guía y 🎨 Línea junto a JUGAR).
- Medir el tempo de una canción sin Probar: AudioPlayer + AudioAnalyzer en
  modo edición (ver README, "Ciudad de Neón" y el cuaderno de Primera Luz).
  La música: APM Music en la Creator Store es gratis para Roblox.
- Checkpoints: al morir puedes **Continuar** desde el último (caja con
  corazón o corona) pero empiezas con 0 diamantes y 0 coronas; llegar al
  final cuenta como completado.
- Monedas = **notas**. Líneas (skins) con notas o por logro; "Tu avatar
  corriendo" es de Robux (GamePass; no se vende hasta que exista el pase).
- Modo oscuro: menús oscuros y lobby de noche; los niveles mantienen sus
  colores.
- El lobby es un PARQUE a ras del césped (05/10/2026, antes archipiélago):
  sin salas de mundo (los niveles, desde el menú); cinco edificios
  (Tienda, Escenario, Pabellón del desafío, Taller, Templo de la fama),
  cuatro jardines (fuente, lago, picnic, molino), calles, setos, avenida;
  sin letreros de madera; botón Jugar siempre visible. El decorado sale de
  `Decor`, pero SOLO lo que combina (no meter diseños por meter). No le
  importa que pese: prefiere detalle.
- NPCs: los AMIGOS de cada jugador pasean por el parque (`LobbyNPCs`,
  plantillas en su PlayerGui desde LobbyService): cada jugador ve a los
  suyos, nadie más. Dan consejos al hablarles.
- Se puede mirar el lobby en Studio sin darle a Probar: armarlo desde el
  modo edición en una carpeta temporal (Studio MCP), capturar y BORRARLO
  después, y dejar la iluminación como estaba.
- "Tu avatar" (Robux) es un diseño de LÍNEA que la reemplaza: corre el
  personaje en lugar de la línea, no encima.
- El editor: ABIERTO A TODOS desde el 06/10/2026 (`Config.editorOpen =
  true`, topes de `EditorAccess`; ver README, "El editor, abierto a
  todos"). Lo oficial sigue siendo solo de `Config.editors`. Debe funcionar
  en PC, móvil, tableta y consola. Las ramas/caminos aleatorios están
  descartados. Referencia de interfaz: Geometry Dash.
- No publicar nada todavía.

## Qué se hizo en la nube (resumen; el detalle está en el README)

E0–E5 del editor (historial, ritmo, construir, animar, cámara/cielo,
partículas, sonidos, grupos/canales, diamantes/coronas/checkpoints,
verificar antes de oficial), pantalla de carga, modo oscuro, plaza grande,
líneas/tienda/notas, tutorial, y en el editor: guía paso a paso (botón
Guía), descripciones al pasar el ratón, arrastrar giros, copiar/pegar
estado, marcador Texto, probar lento, **probar dentro del editor** (P),
resaltado bajo el ratón, vista del jugador (V), marcas de golpe (K),
posiciones de cámara (Ctrl+1..4), **detectar golpes** de la canción, y
comodidad de cámara (tiempo real, zoom al ratón, F encuadra, seguir línea).
Al final: diseños por partes (línea con patrones + estela de partículas +
adorno de cabeza), un sistema de 12 **logros** con premios (notas y
diseños que no se compran), el **cofre diario con racha** y el **desafío
diario** (`Daily.luau`, remotos `ClaimChest` y `GetDaily`).
Lo último: **calibrar ritmo** en Perfil (`Calibrate.luau`, guarda
`_settings.offset`, `LineClient.turn()` lo resta), **estatuas del Salón de
la fama** (OrderedDataStore `MixingLine_Fame_v1` con
`Achievements.fame`; `ProgressService.save` escribe, `LobbyService` pone
los 3 primeros avatares en `Podium1..3` cada 5 min, carpeta
`Lobby.FameStatues`) y botón **Bailar** en la plaza (`lobbyUI.dance`,
3 bailes de Roblox, caminar lo para) y **compartir niveles por código**
(`ShareCode.luau`, remotos `EditorShare`/`EditorImport`, DataStore
`MixingLine_Shared_v1`; botón "Código" en cada nivel y "Abrir código" en
la pestaña Editor; quien lo abre recibe una copia propia). Después:
**tabla del desafío diario** (OrderedDataStore `MixingLine_Daily_v1` con
el día de ámbito, `Daily.score`, top 5 en el panel del desafío),
**estadísticas en Perfil** (`home.renderNumbers`, pide `GetProgress` al
abrir) y en la plaza **X del mando = Jugar, Y o tecla B = Bailar**.

**El 04/10/2026, EL MODELO NUEVO, en cuatro capas** (detalle en el README):
la simulación `Run.luau`; el servidor juzga con ella (`Run.judge`, verificar
guarda `meta.length` y `meta.solution`); `LineClient` corre con ella (tabla
`play`); y el editor: marcadores Inicio/Meta/Giro/Velocidad con etiquetas,
pestaña "Marcador", P desde el INICIO y Shift+P desde el checkpoint
(`S.lastRun` guarda el recorrido), Ritmo solo para la música, Revisor con X
y Esc. Se borraron la pestaña Camino, Mapa libre, Cruces, `Draw`, `Track`,
`Convert`, `LevelEditor`, la comunidad vieja, el plugin de Studio y los
niveles viejos.

**El 05/10/2026**: el GIRO ya no gira solo: decide el lado del toque que cae
dentro de su caja (de toque, `TurnHere`) o de su tramo (de momento,
`TurnWhen` + `At` + `Duration`); ver `Run.sideFor`. Y LA TIENDA: diseños
mejorados y nuevos en cuatro partes (línea, estela con cinta de luz,
adorno, avatar), `LineLook` (cliente) arma lo que se ve en el juego y en la
vista previa (imita partículas en el ViewportFrame), "Tu avatar corriendo"
con GamePass (`Config.avatarPassId`, en 0 = no se vende; el servidor arma
el avatar en `DancingLine.Runners`), las cuentas de `Config.editors` lo
tienen todo (`Skins.isTester`), tienda con X, y en la plaza una casita con
tu avatar de tendero (`Config.shopkeeper`, LobbyService). Luego: el avatar
pasó a reemplazar la línea, y el lobby se rehízo como parque (ver README,
"El lobby, un parque").

**El 05/10/2026 por la tarde, LA GRAN MEJORA** (todo en el README, cada
cosa con su sección; nada visto aún en Studio):
- Interfaz pastel (`UI.tile`, `UI.juice`, `UI.shine`, `UI.pulse`, `UI.fit`,
  `UI.pastel`): botones con relieve, rebote, brillo y sonido
  (`Config.sounds.ui*`), todo escala a móvil. Plaza: tarjeta del jugador,
  rejilla de pastillas a la izquierda, JUGAR abajo. Menú de niveles,
  pausa y resultados rediseñados.
- Bienvenida (`Welcome.luau`): tu avatar saluda y un letrero con tu nombre.
- Torre del Ritmo (parkour al sur, `Lobby.PARKOUR`, `ClaimParkour`).
- Tienda Premium (`Premium.luau`, `Titles.luau`, `PremiumShop.luau`,
  `TitleTags.server.luau`): pases VIP y Pack, potenciadores, notas,
  títulos sobre la cabeza. `ProcessReceipt` en ProgressService.
- Pesca en el muelle del lago (`FishCast`/`FishReel`, `Minigames.fish`).
- Academia del Editor al oeste con el Profe Noob (`EditorTutor.luau`,
  `ClaimTutor`): 7 capítulos, 24 pasos con dibujos animados.
- El cliente de los minijuegos es `LobbyGames.luau` (y su tarjeta de premio
  `LobbyGames.celebrate`, que usan todos).
- OJO al editar con Rojo encendido: `perl -i` y `sed -i` dejan archivos
  temporales que TUMBAN a Rojo. Editar con Lune (escribe en el sitio) o Edit.

**El 06/10/2026** (README: "Arreglos del 06/10/2026", "El parque, tercera
vuelta", "El editor, abierto a todos", "Enviar niveles a revisión"):
- Sin fantasmas (`Config.showGhost = false`), sin texto "Friend" (amigos
  "Amigo1…", se quitan al jugar), pesca arreglada (disparadores VIVOS por
  StreamingEnabled: `Lobby.triggerOf`) y más fácil; sin botón Bailar.
- Parque: pared invisible, árboles separados, caminos de grava
  (`gravelPath`), lago de agua Terrain (CSG `SubtractAsync` + relleno),
  sol animado, pájaros variados y patos, `LobbyLife.luau` (césped, flores,
  hojas, viento, animales), prueba de canción por ID en el escenario,
  cofre nuevo que se abre, amigos que se sientan/pescan/bailan (hasta 9,
  más visitantes), 4 minijuegos (`LobbyMinigames.luau`, `ClaimMinigame`),
  zona de los mundos con 3 portales (primavera, desierto, nieve) y galería
  del Taller (`WorkshopShowcase.luau`).
- Editor abierto a todos (`Config.editorOpen = true`) con topes, freno de
  lecturas y oficiales protegidos.
- ENVIAR A REVISIÓN: el jugador envía un nivel verificado con dificultad
  (`EditorSubmit`); el dueño revisa en la pastilla 📋 Revisar
  (`ReviewPanel.luau`, `ReviewList`/`ReviewDecide`): estrellas,
  dificultad, mundo, Diario, aceptar (= oficial) o rechazar con nota.
  Reglas en `Submissions.luau`; cola en `MixingLine_Review_v1`; el
  desafío diario usa solo los oficiales "Diario" si hay (`Daily.pool`).
- Aviso pendiente para el dueño: la canción del Tutorial mide ~128 BPM y
  su archivo dice 100 (no se cambió).

**El 07/10/2026** (README: "Los minijuegos, rehechos", "El club de juegos
de mesa", "Los círculos ya no se reabren solos", "Las zonas temáticas
alrededor del parque", "Los animales de las zonas"):
- Minijuegos más grandes y claros (`Lobby.GAME_SIZE`, tarjeta "Cómo se
  juega" con ¡Empezar!, 3-2-1, pantallas, X para salir). Había un fallo:
  las baldosas se construían giradas media vuelta (se encendía una y
  contaba otra); ahora salen de `Lobby.simonPads/tilePads` y todo se arma
  en `Lobby.gameFrame` (z hacia la plaza). Laberinto 11x11 con setos de 12
  y `Minigames.mazeTimeOk` (ClaimMinigame "mazeStart"). Pesca a la derecha.
- Club de juegos de mesa (`Lobby.CLUB`, `BoardGames.luau` = reglas con
  pruebas, `BoardService.server.luau`, `BoardGamesUI.luau`; remotos
  `BoardAction`/`BoardUpdate`; premio por `AwardMinigame`, un
  BindableFunction de ProgressService en ServerStorage).
- `lobbyUI.holdTriggers`: al volver a la plaza, el círculo donde estás no
  se reabre hasta que sales de él.
- Ocho zonas temáticas (`Lobby.BIOMES`, `BIOME_RING`, `LANDMARKS`,
  `biomeAt`) y su fauna (`LobbyFauna.luau`, ~50 especies, lo arranca
  LobbyLife). El parque pasa a ~14300 partes (tope de la prueba 16000).
- OJO: con Rojo encendido, la herramienta Write (y Edit) también lo tumba
  (archivo `.tmp`); escribir en `src` con Lune (patch/splice del
  scratchpad) y, si se cae, volver a abrirlo y avisar al dueño.

**El 08/10/2026**: los animales rehechos (`LobbyFauna.luau`: `quad`/`bird`
con ojos de tres piezas, pezuñas, orejas que se mueven, colas, idles,
burbujas, huir/acercarse al jugador, "Acariciar" con ProximityPrompt; 52
especies, también las del parque, que LobbyLife ya no saca) y nueve
eventos con animales (`AnimalEventsClient.luau`, reglas y premios en
`AnimalEvents.luau`, remoto `AnimalEvent` en ProgressService; logros
"Amigo de los animales" y los secretos "Ladrón de pollitos" y
"Guardabosques": `secret = true` en Achievements, SkinShop los oculta).

**El 09/10/2026**: animales redondeados con SpecialMesh (óvalos y
cilindros, Fabric para el pelo; `quad`/`bird`/`onEgg` en LobbyFauna);
zonas rehechas como escenas con **terreno** (`BIOME_Y` 4.75, `WATER_Y` 4,
`tfill` compensa que el terreno sube 2 studs y que el agua va en
múltiplos de 4; rellenos gruesos), `LANDMARKS`/`LAGOONS`/`TRAILS`,
puentes donde un camino cruza agua, muelles, faroles y bancas, bosquecillos;
**seto con puertas** (`parkFence`, `Lobby.gateFrame`, cliente
`LobbyGates.luau`); menú **Interactuar** con tareas y **montar**
(`AnimalTasksClient.luau`, `AnimalEvents.task`, logros Cuidador y
Jinete). Se revisó en Studio con capturas (vista previa en
`ClaudePreview`, borrada; el terreno de Studio estaba vacío y se dejó
vacío). OJO: en el modo edición, `require` guarda la versión vieja de un
módulo: para la vista previa se clona `DancingLine` a ServerStorage.

**El 10/10/2026**: **noobs en las zonas** (el modelo `Workspace.Noob` del
dueño, copiado como especie `noob` de LobbyFauna): dos por zona, salen
de un portal pegado al borde (`Lobby.noobPortal`, modelo `NoobPortal`),
hacen las tareas de los animales y montan (`noobThink`, `noobRide`) y
vuelven. No se vio en Studio (se desconectó). La fauna es lenta en Lune:
`lune run tools/test LobbyFauna` corre solo ese archivo. Las fuentes de
LobbyFauna se arman desde trozos en el scratchpad (ya no existen fuera
de esta sesión): editar `LobbyFauna.luau` directamente.

**También el 10/10/2026**: portada e imágenes en `portadas/` (icono con la
línea en zigzag entre montañas: el dueño NO quiere el Noob ni la ciudad de
neón en el icono). Y **el editor con tu personaje, como Theme Park
Tycoon 2** (`Editor/Walk.luau`): Caminar / Volar (J) / Cámara libre arriba
al centro; presencia `"editing"` en LobbyService (spawn junto al origen,
suelo invisible persistente `EditorFloor`); el lobby se movió a
`Lobby.ORIGIN = (-9000, 0, -9000)` para que no asome en el editor ni con
niveles largos. Sin probar en Studio. Luego, **78 PRIMITIVOS** como los
de TPT2 (`Catalog.PRIMITIVE_CATEGORIES`: Cubos, Cuñas, Redondos, Tubos y
curvas, Inclinados; `rot` = giro propio, `Catalog.footprint`/`newPart`,
compuestos con `paint`). Pendiente que pidió el dueño con capturas de
TPT2: hechas las herramientas con icono (💧 cuentagotas, 🖌 pincel), la barra de la pieza (`QuickBar`) y 🔎 Buscar; quedaría rehacer la interfaz entera para móvil (barra de abajo con
pestañas, mano/cuentagotas/pincel/papelera, ↻ ✗ ✓ junto a la pieza).
El dueño dijo que en el móvil el editor "se ve bien, no lo toquemos".

**El 03/11/2026 (tras dos meses)**: Rojo estaba sirviendo la PLANTILLA de
la raíz; ahora `default.project.json` de la raíz apunta a
`dancing-line/default.project.json` (la plantilla vieja está en
`_plantilla-rojo-no-usar/`), así que da igual qué carpeta abra VS Code.
Y **los 36 PERSONAJES 3D** (paquete `LineSkins/` del dueño, copiado a
`ReplicatedStorage/DancingLine/LineSkins`): cuarta parte `figure`
(`Skins.FIGURES`, `Skins.FIGURE_PRICE`), en el juego por `LineLook`
(`styleSegment`, `die`), y **la tienda rehecha entera** (`SkinShop.luau`:
menú lateral, buscador, fichas 3D, vitrina interactiva). Ver README, "Los
personajes 3D y la tienda nueva". El personaje ES la línea (los tramos no
se ven). Segunda vuelta el mismo día: personajes 1,75x más grandes con
huella del ancho de la línea, los "quietos" (`Skins.FIGURE_STEADY`) no
giran, tienda v3 PASTEL y ligera (una sola vista 3D; las fichas usan
`Config.figureSheet.image`) y la **tienda del lobby** rehecha (boutique con
destacado del día, 8 vitrinas con personajes y pasarela de líneas;
`Lobby.shopRoom` + cliente `ShopShowcase.luau`). La "pareja de gala" y
Morita son de la familia del dueño.

**ICONOS PROPIOS (03/11/2026)**: el dueño NO quiere emojis predeterminados,
sino iconos propios del juego. Hoja de 93 dibujos pastel
(`assets/iconos/fuente/iconos.html` + `servidor.ps1` la dibuja; subida,
id en `Icons.SHEET`) y `Icons.luau`: `Icons.watch(PlayerGui)` (en
LineClient) cambia por su dibujo todo texto que sea SOLO un emoji con
dibujo (`Icons.EMOJI`); `UI.tile` y las burbujas de LobbyFauna también.
Para iconos nuevos: dibujar al final de la página, resubir, añadir al
final de `Icons.LIST`. Las fotos de personajes: `personajes.png` (6x6,
subida) en `Config.figureSheet`. Subir imágenes: servidor local +
`upload_image` del MCP de Studio (máx. 1024 px).

**EL GRAN REDISEÑO (03-04/11/2026)**: plan en `PLAN_DE_TRABAJO.md` (raíz).
Hechas las fases 1-5 (tienda, interfaz, sonidos, pantalla de carga,
personajes) y la **6 / 6b, EL LOBBY**, que el dueño revisó y aprobó el
04/11 ("todo funciona bien"). El lobby es ahora un **CAMPAMENTO al
atardecer** (detalle en el README, "Fase 6b", tandas 1 a 9):
`Lobby.theme` con `clockTime` 17.35; suelo de **terreno de pasto de
Roblox** (capa de arriba a medias para que la superficie quede en
`GRASS_TOP`; `groundUnderParts` pone tierra bajo lo que se pisa); **solo
pinos** (`pineAt`, formas en Decor: esbelto, ancho, joven, copa); campings
(`Lobby.campSites`); lago de agua de Terrain en su zona (`Lobby.LAKE`);
caminos de losas (`gravelPath`); cielo calmado (nubes de cubos Neon, dos
bandadas); **cúpula de vidrio y madera** (`Lobby.buildDome`, cliente);
**túneles con líneas que corren** (`Lobby.tunnelPaths` + cliente
`TunnelRunners.luau`); escenario de campamento; jardines rehechos; placas
integradas en la tienda (`ShopShowcase.plateGui`) y atriles en el top 3
(`LobbyService.plaque`). Tope de partes de la prueba del lobby: 26000
(bajado en la fase 8; las zonas, Biomes, son ~12 100).
**FASE 8, primera tanda HECHA (04/11/2026)**: las zonas de animales
ordenadas (README, "Fase 8, primera tanda"): revisor automático en Studio
(modelos que se pisan, hundidos, en el agua), arroyo del otoño apartado a
lo largo (`creekLine`, `wet`), faroles fuera de los sitios (`sites`),
Decor con `yaw = 0` en lo que debe mirar al camino (si no, gira al azar),
fuera flores/setas/piedras sueltas, `bdecor` (tinte 0,42) y colores de
terreno, puertas y peñascos apagados, y a cubitos `farmCabin`,
`canvasTent`, `hayBale`, `octo` (silo, depósito, iglús), pagoda, acacias
y portales de los noobs. Zonas ~12 100 partes (antes ~18 600). Falta que
el dueño lo mire; luego la segunda tanda (peñascos del borde, selva algo
vacía, granero/templo/saloon/pirámide). Luego fase 9 (juegos de mesa: faltan las imágenes de Grok, guía en
`ENCARGO_GROK.md`, irán a `dancing-line/assets/grok/`) y segunda vuelta a
los animales. El estilo que quiere el dueño está en la memoria
`estilo-visual-mixing-line` (nada infantil, voxel, poco saturado, sin
emojis, "no solo recolorear").

**CÓMO EDITAR SIN TUMBAR ROJO**: con Rojo encendido, Write/Edit (y sed -i)
dejan archivos temporales en `src` que lo tumban. Para `src` usar las
herramientas de `dancing-line/tools/edit/` (escriben en el sitio):
`lune run tools/edit/patch.luau <parches>` (bloques `@@@ ruta` / `<<<`
viejo / `===` nuevo / `>>>`), `lune run tools/edit/splice.luau <spec>`
(reemplaza entre dos marcadores) y `lune run tools/edit/copy.luau <de>
<a>` (archivos nuevos). Lune a veces se queda colgado al salir después de
escribir: usar `timeout 40` y comprobar con grep. Fuera de `src` (docs) se
puede usar Edit.

**VER EL LOBBY EN STUDIO SIN DARLE A PLAY** (MCP de Studio): guardar copia
de Lighting y del agua y colores del terreno en ServerStorage, clonar
`ReplicatedStorage.DancingLine` a ServerStorage (`require` en modo edición
guarda versiones viejas), `Lobby.build` en una carpeta `ClaudePreview`,
`Theme.apply(Lobby.theme)`, capturas con `screen_capture`, y al final
BORRAR todo, `Terrain:Clear()` y devolver luz, agua y colores. El MCP
suele decir "Target is not reachable" pero ejecuta igual: comprobar con
otra llamada.

**Lista de lo que hay que probar en Studio: `PRUEBAS_STUDIO.md`** (en la
raíz), empezando por las de arriba del todo (la más nueva, Senda de Escarcha del 06/11; luego Primera Luz y Ruta de Ámbar; luego
**00000000000000000000000**, las zonas ordenadas del 04/11), luego **00000000000000000** (iconos propios, 03/11), luego **0000000000000000** (segunda vuelta de personajes y tiendas, 03/11), luego **000000000000000** (personajes 3D y tienda nueva, 03/11), luego **00000000000000** (silla fuera, color, fantasma, copiar, 10/10), luego **0000000000000** (herramientas y barra, 10/10), luego **000000000000** (primitivos, 10/10), luego **00000000000** (construir andando, 10/10), luego **0000000000** (noobs, 10/10), luego **000000000** (zonas y animales, 09/10), luego **00000000** (animales, 08/10), luego **0000000** (segunda vuelta del 07/10), luego **000000**,
**00000**, **0000**, **000** y **00. El modelo nuevo**. Pídele al dueño
que la recorra y empieza por lo que falle.

## Pendiente (en orden de valor)

0. **EL REDISEÑO, lo que queda (guardado el 04/11/2026; el dueño revisó la
   fase 8, primera tanda, y "se ve bien")**. Antes de seguir con esto,
   preguntarle: dijo que harían "una prueba diferente".
   a. Fase 8, segunda tanda: los peñascos del borde (bloques grandes y
      lisos, `EdgeCliffs`), la Selva algo vacía sin el sotobosque, y una
      vuelta a granero, templo, saloon, pirámide y cerezos.
   b. Fase 9: juegos de mesa con identidad (faltan las imágenes de Grok,
      `ENCARGO_GROK.md`).
   c. Fase 7, segunda vuelta: los animales especie por especie.
   d. Lo que queda abierto de la fase 6/6b en `PLAN_DE_TRABAJO.md`.
1. **Que el dueño (o su tester) pruebe el modelo nuevo** y arreglar lo que
   salga: sobre todo cómo se siente la caída y la gravedad (`Run.GRAVITY`),
   los marcadores en el editor y "Probar aquí".
2. HECHO (03/11/2026): los 3 pases y 5 productos están creados (guía en
   `GUIA_PASES_ROBLOX.md`), comprobados con MarketplaceService y con sus
   números en `Config.avatarPassId` y `Config.premium`. Falta probar una
   compra en Studio (las compras de prueba no cobran).
3. Mando de consola en el editor (en la plaza ya hay X/Y; la tienda
   cierra con B, pero no se navega con el mando).
4. E6: portada del nivel, importar/exportar, teletransporte; publicar en la
   comunidad con el modelo nuevo (la comunidad vieja se borró).
5. Filtrado de texto: ya se filtran los textos y el nombre del nivel de
   los jugadores al guardar (`filterTexts`, `filterName`); falta la nota
   del dueño al rechazar (la escribe el dueño, así que no urge).
