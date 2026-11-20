# La Comba de los Golems · guía de implementación (para Claude)

Minijuego 2 de 5 (Tambor → **Comba** → Duelo → Orquesta → Campanería). **Sustituye a BALDOSAS LOCAS (`tiles`)** en la plaza (`Lobby.MINIGAMES.tiles`, at = {45.5, 45.5}). Todo lo visual, sonoro y de datos está hecho, y la jugabilidad está escrita (cliente + servidor + lógica compartida probada). Tú la montas en Studio, conectas la UI y ajustas.

**Gancho:** Tío Molinete y Doña Badajo baten una cuerda trenzada al compás. Salta cuando toca la tarima, quédate quieto en los silencios y sé el último en pie. De 1 a 12 jugadores; solo, contra el récord.

## 1. Módulos y dónde van

| Archivo (en este paquete) | Destino en Studio | Qué es |
|---|---|---|
| `zona/roblox/ZonaCombaData.lua` | `ReplicatedStorage.Minijuegos.Comba` | 491 Parts (472 se construyen; 19 son la cuerda de muestra de los renders) + 10 luces + 50 anclas |
| `zona/roblox/ConstruirZonaComba.lua` | idem | `construir(marco, padre)`, `anclas`, `ancla`, `sitio(k)`, `marcador(vivos, total)`, `animarPendulos`, `tocarCampana` |
| `../1-tambor/codigo/RitmoCore.lua` | `ReplicatedStorage.Minijuegos` (**el mismo del Tambor, no se duplica**) | Reloj, Juez (settings.offset), Flujo |
| `codigo/CombaPatrones.lua` | `ReplicatedStorage.Minijuegos.Comba` | **lógica pura compartida** (cliente y servidor): plan de la ronda por semilla, ángulo de la cuerda, juicio de saltos, score y rango |
| `codigo/CombaJuego.lua` | `ReplicatedStorage.Minijuegos.Comba` | controlador del CLIENTE (cola → intro → 3-2-1 → ronda → eliminado/espectador → resultados → claim) |
| `codigo/CombaRonda.lua` | `ServerScriptService.Minijuegos` | estado de la ronda del SERVIDOR, sin servicios (probado en luau) |
| `codigo/CombaServidor.lua` | `ServerScriptService.Minijuegos` | cola, rondas, validación, RemoteEvent `CombaRemoto`, `scoreMaximo(player)` |
| `vfx/roblox/VFXComba.lua` | `ReplicatedStorage.Minijuegos.Comba` | **cuerda** (Beam trenzado + halo + estela), partículas/luces/sacudidas por evento y recorridos de cámara |
| `ui/CombaUIConfig.lua` | `ReplicatedStorage.Minijuegos.Comba` | pantallas `{t,p,r,id,anim}` + `Config.Anim` + `ZonaLibreMovil` |
| `sonidos/roblox/SonidosCombaConfig.lua` | junto a `GolemSonidosConfig` | PERFIL de voz, ACCIONES (clip→sonido), JUEGO (47 eventos), IDS, `musicaPara(bpm)`; `S.fusionar(cfg)` |
| `personajes/roblox/GolemsDataComba.lua`, `PersonajesDataComba.lua`, `PersonajesComba.lua`, `DialogosComba.lua`, `Clips/*.lua` | `ReplicatedStorage.Animales` (junto a ConstruirAnimal, AnimalAnimator, Golem, GolemsData, PersonajesData) | 2 golems + 2 personajes, clips y diálogos |
| `personajes/roblox/RegistroRitmo.lua` (**v2**) | `ReplicatedStorage.Animales` (**sustituye** al del Tambor) | registra los datos del Tambor **y** de la Comba (`FUENTES`); compatible con el Tambor |

Texturas y sonidos a subir: `ui/png/**` (ids en tu cargador de UI por nombre de archivo), `vfx/png/*` (en `VFXComba.Texturas`), `sonidos/**/*.ogg` (en `SonidosCombaConfig.IDS`, clave = ruta sin extensión). Los `.wav` no van en el paquete (sólo ogg mono 44.1 kHz).

## 2. Cómo funciona una ronda (y por qué es justo)

1. **Cola.** Pisar la alfombra `PadEntrada` (o "¡Me apunto!") apunta al jugador (máx. 12). Con el primero en cola empieza una cuenta de `CombaRonda.ESPERA = 10 s` (3 s si se llena).
2. **Inicio.** El servidor elige una **semilla** y `t0 = ahora + 7.5 s` (`workspace:GetServerTimeNow()`), coloca a cada uno en `PuntoSalto_01..12`, `WalkSpeed = 0`, `UseJumpPower = false` y avisa a todos (`"inicio"`). Cada cliente genera **el mismo plan** con `CombaPatrones.generar(semilla)` (RNG propio, determinista) y alinea un `RitmoCore.Reloj` con `t0`.
3. **Intro + 3-2-1.** Recorrido de cámara `intro` (~4.6 s) y 3-2-1-¡YA! al compás; el primer golpe juzgado cae 1 tiempo después del "¡YA!" (igual que `RC.cuentaAtras`). La cuerda ya gira durante la cuenta.
4. **Ronda.** La cuerda se anima en el cliente con `CombaPatrones.angulo(plan, t)` (`VFXComba.moverCuerda`). Cada salto real (`Humanoid.StateChanged → Jumping`, no la tecla) se manda al servidor como `despegue = reloj:ahora() - settings.offset`. El cliente juzga al momento (feedback) y el **servidor vuelve a juzgar** con el mismo `CombaPatrones.evaluar` y 0.5 s de margen de red; si te enredas, te elimina y lo anuncia (`"eliminado"`, con puesto).
5. **Fin.** Con 1 en pie (o 0 si eran varios y cayeron a la vez → empate), o al acabar el plan (~120 s → ganan todos los que sigan en pie). Solo: acaba al enredarte y compites contra el récord del servidor. El servidor calcula `score` por jugador (`CombaPatrones.score`) y lo guarda en `scoreMaximo`.

**Reglas del plan** (`CombaPatrones`):
- Tempo: 90 bpm → +10 cada **8 saltos** (los silencios no cuentan) → tope 150.
- Frases de 8 tiempos (lo que enseña la barra del HUD). Las 2 primeras son de calentamiento, sin silencios ni dobles.
- **Silencio** (desde la 3ª frase): la música calla y la cuerda se queda **arriba** (amago de los golems). Saltar ahí enreda. Nunca hay dos seguidos ni caen en el 1er tiempo de la frase.
- **Doble tiempo** (desde la 5ª): la cuerda da **dos vueltas** en ese tiempo (la 2ª es un latigazo). Un salto alto debe cubrir los dos pases.
- **Salto:** `JumpHeight = g·T²/8` con `T = 0.6 tiempos` en el aire (3.9 studs a 90 bpm y 1.4 a 150). Así entre dos saltos quedan ≥ 0.25 tiempos en el suelo y un salto cubre los dos pases del doble. El cliente la actualiza en cada subida de tempo.
- **Juez** (formato `RitmoCore.VENTANAS`): se compara la cima del salto (`despegue + T/2`) con el pase. Normal: perfecto ±70 ms, bien ±120, justo ±(0.3 tiempos, 130–200 ms). Doble: ±50 / 80 / máx(110 ms, 0.16 tiempos). Fuera de ventana o sin saltar = enredo.

**Anti-trampas** (servidor): no acepta saltos "del futuro" (> ahora + 0.25 s) ni ráfagas (< 0.12 s entre saltos). Quien se aleja más de 45 studs abandona. El aviso de caída del cliente se acepta siempre (sólo puede perjudicarle). El score pagado nunca supera el validado.

## 3. Personajes

**Golem Cabrestante «Tío Molinete»** (`golem_cabrestante`, nº 102, 117 partes, 7.3 studs, pedestal izquierdo alto)
- Diseño: barril-cabrestante de roble con cuerda enrollada en la cintura, antebrazos enormes con manos de polea, barba de cuerda y ojos de ojo de buey.
- Criaturas: la rueda de timón de la espalda (crit1) gira y el molinillo de latón de la coronilla (crit2, hijo de `head`) da vueltas.
- Carácter: bonachón, forzudo y despistado. Se ríe de todo y anima a quien tropieza.

**Golem Campanario «Doña Badajo»** (`golem_campanario`, nº 103, 109 partes, 12.8 studs, pedestal derecho bajo)
- Diseño: torre-campanario delgada sobre zancos, tejado de pizarra por hombros, cabeza de farol con aguja, dos trenzas de cuerda y brazos larguísimos.
- Criaturas: la campana del pecho (crit1) se balancea y la veleta de la cabeza (crit2) se mueve.
- Carácter: estirada, perfeccionista y teatral. Le encantan los silencios y los amagos, y repica de alegría cuando alguien aguanta.

**Clips de los golems** (los dos tienen el mismo rig y API que `Golem.lua`):
- 38 clips + 10 alias (`girar_cuerda`, `silencio`, `celebrar`, `risa`, `consolar`…).
- Juego: `girar_cuerda_lento/medio/rapido` (90/120/160 bpm, una vuelta por tiempo, mano abajo en t = 0, evento `cuerda_suelo`), `pausa_silencio`, `amago`, `celebrar_superviviente`, `reir`, `compadecer` y `esperar`, más los estándar.
- `PersonajesComba.girar(anim, bpm, fase)` elige el clip más cercano, pone `base.ritmo = bpm / bpm_clip` y la fase del reloj para que la mano pase abajo en cada golpe. `PC.silencio(anim, bpm)` lanza la pausa.

**Doña Pita Cuentasaltos** (`pita_cuentasaltos`, 94 partes): liebre árbitra y cronometradora.
- Diseño: visera verde de contable, chaleco oliva, silbato de latón al cuello, cronómetro y tablilla, medias a rayas y botas altas.
- Carácter: rápida, rigurosa y justa. Habla a ráfagas y pita por todo.
- Clips de sección: `pitar`, `silencio_aviso`, `contar_saltos`, `cuenta_atras`, `reaccion_eliminado` (señala "fuera"), `mirar_cronometro`, `ajustar_visera`…

**Tito Cordel** (`tito_cordel`, 94 partes): cordelero humano de piel morena y animador.
- Diseño: afro con gorra plana, jersey crema/granate a rayas, tirantes, bandolera y rollo de cuerda, bolsa de tiza, matraca de madera y pecas.
- Carácter: eléctrico. Todo le parece "¡histórico!" y consuela con chistes.
- Clips de sección: `vitorear`, `animar`, `tocar_matraca`, `presentar`, `saltar_comba`, `sacudir_tiza`…

**Diálogos:** `PC.decir(modelo, quien, situacion, {n=, s=, q=, t=, b=, r=, g=})`, con las situaciones de `DialogosComba.lua` (bienvenida, reglas, silencio, tempo, doble, eliminado, quedan, racha, ganador, récord, solo…).

## 4. Anclas (Attachments en la Part `Anclas`; +Z local mira a la plaza)

| Ancla | Uso |
|---|---|
| `PuntoSalto_01..12` | sitios de salto (2 filas de 6 dentro del círculo de Ø16) |
| `PuntoCola_01..12` | marcas de la alfombra de cola |
| `PuntoGolem_Izq` / `PuntoGolem_Der` | Tío Molinete / Doña Badajo en sus pedestales |
| `Cuerda_Mano_Izq` / `Cuerda_Mano_Der` / `Cuerda_Centro` | extremos y centro de la cuerda (eje de giro a 5.6 studs sobre la tarima) |
| `PuntoNPC_Arbitro`, `PuntoNPC_Animador`, `PuntoNPC_Animador_Entrada` | Pita junto a la campana (fondo izq.) · Tito en la tarima / en la entrada |
| `Camara_Intro_1/2/3`, `Camara_Juego`, `Camara_Juego_Movil`, `Camara_Lateral`, `Camara_Eliminado`, `Camara_Victoria_1/2` | cámaras (atributo `FOV`) |
| `VFX_Cuerda_Suelo`, `VFX_Golem_Izq/Der`, `VFX_Campana`, `VFX_Marcador`, `VFX_Confeti_L/R`, `VFX_Entrada`, `UI_Ancla` | efectos / BillboardGui |
| Parts | `Marcador_Luz_1..12` (`Rol = superviviente`, `CZ.marcador`) · `Marcador_Superficie` (récord) y `Marcador_Contador` ("7 / 12") = SurfaceGui · `PadEntrada` = sensor · `Campana` (péndulo) |

## 5. Evento → animación / VFX / sonido / UI

| Evento | Golems | Personajes | VFX (`VFXComba.Eventos`) | Sonido (`JUEGO`) | UI |
|---|---|---|---|---|---|
| cola / menú | `esperar` | Tito `presentar` + «invitar» | `entrada` | `unirse` | menú `entrar_abajo`, `caer_cartel` |
| inicio + 3-2-1 | `girar_cuerda_lento` | Pita `cuenta_atras` + «bienvenida/solo», Tito «presentar» | recorrido `intro` / `intro_movil` → `juego` | `cuenta_3/2/1/ya`, `pita_contar`, `silbato_corto` | `cuenta_golpe`, `girar_destello` |
| pase de la cuerda | (clip sincronizado) | — | `cuerda_suelo` (tiza) | `cuerda_golpe` | `mover_cursor`, `latido` |
| salto / salto perfecto | — | — | `salto` (tiza a los pies) / `salto_perfecto` (aro dorado + chispas + luz) | `salto` / `salto_perfecto` | `golpe_valor` |
| silencio | `pausa_silencio` (cuerda arriba) | Pita `silencio_aviso` (+ «silencio») | `silencio_inicio` (onda roja, halo de la cuerda rojo, sin estela) | `silencio_tic` (antes), `silencio_corte`, `silencio_aviso`, `badajo_chist`; música en pausa | aviso `aviso_sacudida`, viñeta `pulso_silencio` |
| fin del silencio | vuelve el giro | — | `silencio_fin` | `silencio_fin` | aviso fuera |
| tempo arriba (cada 8) | giro al nuevo bpm | Pita «tempo» | `tempo_sube` (onda + destellos en los golems + luz) | `tempo_sube`, música `musicaPara(bpm)` | `destello` del dial, aviso "tempo" |
| doble tiempo (2 golpes antes) | — | Pita «doble» | `doble_tiempo` | `doble_tiempo` | aviso `caer_cartel` |
| te enredas | Molinete `reir`, Badajo `compadecer` | Pita `reaccion_eliminado` + «eliminado», Tito «eliminado» | `tropiezo` (estallido + aspa roja + polvo + sacudida) + recorrido `eliminado` | `tropiezo`, `campana_eliminado`, `molinete_carcajada`/`badajo_risita`, `pita_fuera` | banner `caer_cartel` |
| cae otro | `reir` / `compadecer`; a los que siguen, `celebrar_superviviente` | Pita «eliminado» / «quedan» | `tropiezo_otro`, `campana`, `superviviente` | `campana_eliminado`, `badajo_campana`, `racha` | `golpe_valor` en "7 / 12" |
| victoria | `celebrar_superviviente` | Tito `celebrar_ganador`, Pita «ganador»/«récord» | `victoria` (confeti de marca + estrellas + luz) + recorrido `victoria` | `victoria`, `campana_victoria`, `sello_rango` | `sello_golpe`, `contar_puntos` |

## 6. Sustituir BALDOSAS LOCAS

1. **Lobby.luau** (construcción): en el bloque `Game_tiles` (≈ línea 3175), cambia las 25 baldosas, el arco y el `startPad` por:
   ```lua
   ConstruirZonaComba.construir(gameFrame("tiles"), group)
   ```
   - Mantén `Lobby.MINIGAMES.tiles` y `Lobby.GAME_SIZE.tiles`: el servidor usa `Lobby.minigameAt("tiles")` con alcance 45 studs.
   - Deja `Lobby.tilePads()` (lo miran los tests).
   - La zona mide 43.6 × 43.9 studs (antes 5×6.2 + arco 22). En Studio, comprueba que no pisa `pathFrom` ni el juego vecino.
2. **LobbyMinigames.luau**:
   - Cambia `INFO.tiles` por:
     ```lua
     { icon = "🪢", title = "LA COMBA DE LOS GOLEMS",
       how = "1. Salta cuando la cuerda toca el suelo.\n2. ¡Silencio! = quieto: si saltas, te enredas.\n3. Cada 8 saltos, más rápido. ¡Gana el último en pie!",
       prize = "Premio: 1 nota cada 4 saltos y bonus al último en pie" }
     ```
   - Sustituye el bloque `local tiles = {}` … `tiles.step` por un adaptador:
     ```lua
     local Comba = require(RS.Minijuegos.Comba.CombaJuego)
     local comba = Comba.nuevo({ zona = workspace.Lobby:FindFirstChild("Zona_CombaGolems", true), settings = ctx.settings,
         sonar = sonarComba, musica = musicaComba, ui = uiComba,
         claim = function(score) claim("tiles", score, "LA COMBA DE LOS GOLEMS") end,
         alTerminar = function() self.current = nil; hide() end })
     local tiles = {}
     function tiles.start() self.current = "tiles"; comba:abrirMenu() end
     function tiles.finish() comba:salir() end
     function tiles.step(pos) if (flat(pos) - flat(Lobby.minigameAt("tiles"))).Magnitude > Lobby.GAME_SIZE.tiles.leave then tiles.finish() end end
     ```
   - En `self.handle`, para `kind == "tiles"` llama a `tiles.start()` directamente (el menú de cola sustituye a la tarjeta genérica).
   - `ctx.settings` = la tabla `settings` de LineClient, igual que en el Tambor.
3. **Servidor:**
   - `Minigames.GAMES.tiles = { rate = 0.5, cap = 24, cooldown = 30 }` y `Minigames.DAILY_CAP = 200` **no cambian**. El cliente envía `score = floor(saltos / 2) + 6 si ganas`, con tope 24, es decir, como mucho 12 notas por ronda.
   - Arranca la comba al construir el lobby en el servidor: `CombaServidor.iniciar(zonaModel)`.
   - En `ProgressService.server.luau`, en el handler de `ClaimMinigame`, justo antes de `Minigames.claimGame(...)`, añade:
     ```lua
     if id == "tiles" then score = math.min(tonumber(score) or 0, CombaServidor.scoreMaximo(player)) end
     ```
4. **Tests:** `Minigames.spec.luau` y `Lobby.spec.luau` siguen valiendo (mismo id, mismas reglas).

## 7. UI

Ver `ui/DISENO_ui.md`. `CombaJuego` llama a un controlador que construye `CombaUIConfig.Pantallas` con estos métodos:
- `mostrar` / `ocultar`, `anim`;
- `cola(lista, queda, record)`;
- `compas(tipos[8], activa)`;
- `supervivientes(vivos, total)`;
- `dial(saltos, segmentos, bpm)`;
- `aviso("silencio" | "doble" | "tempo" | nil)`.

**Móvil:** se usa el **botón de salto nativo** de Roblox, así que no hay botón propio. Las esquinas inferiores (`Config.ZonaLibreMovil` = 680×400 px de referencia) quedan **vacías** en todas las pantallas.

## 8. Rendimiento móvil

- **Zona:** 472 Parts construidas y 10 luces (4 focos con sombra, desactivables). Colisión sólo en la tarima, los pedestales, los escalones, el suelo, los bancos y los postes. CastShadow sólo en piezas grandes.
- **Personajes:** 117 + 109 + 94 + 94 partes.
- **Cuerda:** 2 Beams (24 segmentos) y 1 Trail, sin partículas fijas.
- **Efectos:** cada evento crea como mucho 3 emisores con `Emit()` y se limpian con Debris.
- **Lógica:** el juicio cuesta < 0.1 ms por jugador y actualización (284 golpes por plan, 10 Hz en el servidor y 15 Hz en el cliente).

## 9. Pruebas hechas en la caja

- `luau-compile`: todos los `.lua` del paquete compilan.
- `codigo/pruebas/prueba_patrones.luau` (309 411 comprobaciones), usando **RitmoCore real como juez**:
  - el plan es determinista y la cuerda queda abajo en cada golpe y arriba en cada silencio;
  - la cuerda es continua y nunca retrocede, y los pases coinciden con los cruces;
  - el tempo sube cada 8 saltos hasta 150;
  - un jugador perfecto sobrevive 120 s, y uno con 90 ms de error también;
  - saltar en un silencio o no saltar elimina;
  - entre saltos siempre quedan ≥ 0.2 tiempos en el suelo, y el doble se cubre en el aire;
  - score con tope 24, y rangos.
- `codigo/pruebas/prueba_ronda.luau` (88 comprobaciones), con rondas completas simuladas en el servidor y bots con red:
  - 12 jugadores, gana el último en pie y los puestos se asignan en orden;
  - empate cuando los dos últimos caen en el mismo golpe;
  - modo solo, con récord;
  - fin por tiempo;
  - la vuelta a la cola;
  - se rechazan saltos del futuro y ráfagas, y abandonar elimina.
- Para ejecutarlas: `luau prueba_patrones.luau` y `luau prueba_ronda.luau` desde `codigo/pruebas/`. Esperan RitmoCore en `../../../1-tambor/codigo/`.

## 10. Pendiente / avisos

- **Una sola pareja de golems.** La propuesta pedía una pareja distinta según el día; sólo existe Molinete + Badajo. `PersonajesComba.GOLEMS` está listo para añadir más parejas.
- `SonidosCombaConfig.IDS`, `VFXComba.Texturas` y los ids de UI están vacíos hasta subir los archivos. Mientras tanto, la cuerda usa el color liso `VFX.Colores.cuerda`.
- El Beam de la cuerda va de ancla a ancla (`Cuerda_Mano_Izq/Der`). Para que siga las manos de los golems, pasa sus Parts de mano a `VFX.crearCuerda(zona, manoIzq, manoDer)`. Las poleas giran en un radio pequeño, así que con las anclas fijas también se ve bien.
- **Comprobar en Studio:**
  - que `Golem.lua` acepta el crit2 con padre `head` en los dos golems (ConstruirAnimal lee los padres de los datos);
  - la `JumpHeight` baja a 150 bpm (1.4 studs) en móvil. Si se siente corta, sube `CombaPatrones.AIRE` (máx. ~0.65);
  - el récord del servidor vive en memoria (`CombaRonda.record`). Si se quiere persistente o semanal, guárdalo en un `OrderedDataStore`.
- `luau-analyze` no tiene las definiciones de Roblox, así que el Luau se ha comprobado con `luau-compile` y la lógica pura con `luau`. CombaJuego, CombaServidor, VFXComba y ConstruirZonaComba **no se han ejecutado en Roblox**.

## 11. Contenido del paquete (cifras)

- **Zona:** 491 Parts en datos (472 construidas), 10 luces, 43.6 × 43.9 studs, tarima Ø36, círculo de salto Ø16.6, 50 anclas.
- **Golems:** Tío Molinete (117 partes) y Doña Badajo (109), con 38 clips + 10 alias cada uno.
- **Personajes:** Pita (94 partes) y Tito (94), con 36 clips + 7 alias cada uno.
- **Sonido:** 164 sonidos ogg mono (133 s).
  - Voz de balbuceo propia de cada uno, con emotes: carcajada, risita, chist, contar 1-4, fuera, ¡vamos!, oooh.
  - Pasos, rueda y campanas.
  - 47 eventos de juego: whoosh de la cuerda en 3 velocidades, golpes, saltos, tropiezo, silencios, silbatos, matraca, cuenta, campanas, música en bucle a 100/120/140/160 bpm…
- **UI:** 75 piezas PNG @2x sin texto, 16 maquetas (8 escritorio 1920×1080 y 8 móvil 2376×1080), `CombaUIConfig.lua` y `DISENO_ui.md`.
- **VFX:** 15 texturas, 15 plantillas de emisor, 13 eventos, la cuerda (Beam trenzado + halo + estela) y 6 recorridos de cámara (intro, intro_movil, juego, juego_movil, eliminado, victoria) en `VFXComba.lua`.
