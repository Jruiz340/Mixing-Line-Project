# Duelo de Líneas · guía de implementación (para Claude)

Minijuego competitivo de 2–4 líneas que avanzan **una casilla por tiempo** en una pista de 24×24 casillas (2,5 studs).
Tocar = girar; el giro entra en el **siguiente** tiempo (justo aunque haya lag). Toque a ±0,10 s del tiempo = **giro dorado**.
Chocar con el borde o con cualquier rastro elimina; la última línea gana la ronda; partida **al mejor de 3**.
Sustituye al **Laberinto** (id de cobro `"maze"`), en su mismo claro (~84×84 studs).

## 1. Módulos y dónde van

| Archivo del paquete | Destino en Studio | Qué hace |
|---|---|---|
| `codigo/DueloLogica.lua` | `ReplicatedStorage.Minijuegos.Duelo.DueloLogica` | Reglas puras (cliente y servidor): rejilla, giros encolados, dorados, choques, notas, tempo, puntos, rango. |
| `codigo/DueloBot.lua` | `ServerScriptService.Minijuegos.DueloBot` | IA de relleno (fácil/normal/difícil): espacio por BFS, territorio Voronoi, anticipación. |
| `codigo/DueloServidor.lua` | `ServerScriptService.Minijuegos.DueloServidor` | Cola, bots, rondas al compás, validación de toques, marcador, récord, `scoreMaximo`. |
| `codigo/DueloJuego.lua` | `ReplicatedStorage.Minijuegos.Duelo.DueloJuego` | Controlador del cliente: entrada, predicción, cámara, HUD, música, NPCs. |
| `vfx/roblox/VFXDuelo.lua` | `ReplicatedStorage.Minijuegos.Duelo.VFXDuelo` | Líneas (tramos + cabeza con emblema + estela), notas, partículas por evento, cámaras. |
| `zona/roblox/ConstruirZonaDuelo.lua` + `ZonaDueloData.lua` | `ReplicatedStorage.Minijuegos.Duelo` | Construye la zona (543 Parts), anclas, marcador, palanca de bots, metrónomo. |
| `ui/DueloUIConfig.lua` + `ui/png/*` | `ReplicatedStorage.Minijuegos.Duelo.DueloUIConfig` | Pantallas exportadas de las maquetas (mismo formato que Comba/Tambor). |
| `personajes/roblox/*` | `ReplicatedStorage.Animales` | `PersonajesDuelo`, datos (`GolemsDataDuelo`, `PersonajesDataDuelo`), `RegistroRitmo`, `DialogosDuelo`, `Clips/*`. |
| `sonidos/roblox/SonidosDueloConfig.lua` + `sonidos/**.ogg` | `ReplicatedStorage.Minijuegos.Duelo` | Claves de sonido del juego, voces/emotes de los NPCs, 4 bucles de música (100/112/124/136 bpm). |
| `RitmoCore.lua` (del Tambor) | `ReplicatedStorage.Minijuegos.RitmoCore` | Núcleo común (reloj, flujo de pantallas). DueloJuego lo busca en su carpeta o en la de arriba. |

## 2. Cómo funciona una partida (y por qué es justa)
1. **Cola:** pisar uno de los 4 `PadEntrada_k` del pabellón (o el botón «¡A la pista!»). Espera 15 s desde el primero (3 s si hay 4).
   Con la palanca de bots activada, los huecos libres los ocupa el **Autómata** (bot) — 1 jugador siempre puede jugar.
2. **Intro (3 s):** recorrido de cámara `intro` (Don Agujas y el metrónomo). Cuenta 3-2-1-¡vía libre! (4 tiempos a 100 bpm).
3. **Ronda:** reloj común `workspace:GetServerTimeNow()`. El cliente manda `tToque = GetServerTimeNow() - settings.offset`.
   El servidor resuelve el tiempo *b* en `T(b) + 0,30 s` y coloca cada giro en el tiempo que corresponde a **cuándo se tocó**
   (rechaza toques «del futuro» > 0,05 s; con más de 0,5 s de retraso se trata como hecho al llegar). Máx. 2 giros encolados.
4. **Tempo:** 100 bpm, +6 cada 32 tiempos, tope 136. 3 notas doradas en pista (se reponen). Ronda máx. 90 s (gana quien más puntos).
5. **Choques:** borde, cualquier rastro (también el propio) o dos cabezas en la misma casilla (las dos fuera). Los eliminados pasan
   a `Camara_Espectador`. Fin de ronda → marcador, Tomasa «borra» la pista (4,5 s) → siguiente ronda. Gana quien llega a 2.
6. **Anti-trampas:** el servidor simula todo (cliente = predicción + VFX), límite de 8 mensajes «giro»/s, rachas de precisión no
   humana (|error| < 12 ms seis veces seguidas) dejan de dar dorados, distancia máx. 50 studs al centro.

**Puntos:** dorado 3 · nota 2 · ronda ganada 5 · +1 por cada rival que cae mientras sigues vivo.
**Recompensa:** `min(25, 2 + puntos // 6 + (ganador and 7 or 0))` (tope 25 = el premio fijo del Laberinto). Rango S ≥ 40, A ≥ 26, B ≥ 14.

## 3. Personajes (todos nuevos; no repiten ningún golem de la historia ni NPC de otros minijuegos)
- **Don Agujas** (`golem_guardagujas`, nº 104, 111 piezas, ~9,7 studs): golem guardagujas de pizarra y latón sobre ruedas de vagón,
  con una rosa de los vientos en el pecho (crit1 = aguja que gira) y semáforo de vía en la gorra (crit2). Puntual, solemne y
  sentimental: resopla «fsss» como vapor y se emociona con los giros en hora. Da la salida, marca el compás y señala al ganador.
  38 clips + 13 alias (juego: agitar_bandera, senalar_ganador, reaccion_choque, cuenta_atras, animar_publico, marcar_compas,
  senalar_giro_izq/der, silbato, esperar).
- **Paco Bocina** (`paco_bocina`, 94 piezas): cuervo comentarista con boina, monóculo, megáfono de latón y libreta. Exagerado y
  teatral, narra cada choque como una final y apunta todos los giros dorados. 32 clips + 10 alias (narrar, megafono_grito, apuntar_libreta…).
- **Tomasa Remaches** (`tomasa_remaches`, 104 piezas): veterana guardavías y mecánica de la pista (gafas de soldar, peto, moño con
  lápiz). Seca, práctica y tierna en el fondo: repinta las rayas, engrasa a los autómatas y consuela a quien pierde con un caramelo.
  33 clips + 10 alias (martillar, pintar_linea, aceitar, refunfunar…).
- **El Autómata** de los bots: avatar genérico de latón (el autómata del kit de tablero); no es un NPC nuevo, es el rival de relleno.

## 4. Anclas (Attachments en la Part `Anclas`; +Z local mira a la plaza)
`Rejilla_Origen` (esquina −X,−Z de la pista) · `InicioLinea_1..4` · `PuntoJugador_1..4` (palcos de las esquinas, el avatar queda
quieto) · `PuntoCola_1..4` · `PuntoPodio_1..3` · `PuntoGolem` · `PuntoNPC_Comentarista(_Entrada)` · `PuntoNPC_Mecanica(_Pista)` ·
cámaras `Camara_Intro_1..3`, `Camara_Juego`, `Camara_Juego_Movil`, `Camara_Cenital`, `Camara_Espectador`, `Camara_Podio_1..2` (FOV en
el atributo `FOV`) · VFX `VFX_Centro`, `VFX_Golem`, `VFX_Metronomo`, `VFX_Puerta_1..4`, `VFX_Confeti_L/R`, `VFX_Podio`, `VFX_Entrada` · `UI_Ancla`.
Plano con anclas: `previews/04_zona_plano.jpg`.

## 5. Evento → animación / VFX / sonido / UI
| Evento | Don Agujas | Paco / Tomasa | VFXDuelo | Sonido | UI |
|---|---|---|---|---|---|
| unirse | saludar | Paco `bienvenida` | `entrada` | unirse | cola |
| cuenta | cuenta_atras | Paco `cuenta` | `ronda_inicio` (haces en las puertas) | cuenta_3/2/1/ya | `cuenta_semaforo` + cuenta_golpe |
| cada tiempo | marcar_compas (al bpm) | — | interpolar cabezas | pulso_tic / pulso_acento | pulso_aro (cerrar_pulso) |
| giro (mío) | — | — | — | giro_encolado | chevrón empujón + zona_giro |
| giro dorado | silbato (40 %) | Paco `giro_dorado` cada 3 | `giro_dorado` (aro + chispas + luz) | giro_dorado | aviso_dorado |
| nota cogida | — | — | `nota` | nota_dorada | +2 en la tarjeta |
| choque | reaccion_choque | Paco `choque`, Tomasa `choque` | `choque` (astillas, humo, línea apagada, sacudida si es mía) | choque / choque_muro / choque_doble | choque_borde + aviso_choque |
| tempo sube | animar_publico | Paco `tempo` | `tempo_sube` (onda en la pista) | tempo_sube | aviso_dorado «¡Tempo arriba!» |
| fin de ronda | agitar_bandera | Tomasa pintar_linea | `ronda_fin` | ronda_fin | aviso «Ronda 2» |
| victoria | senalar_ganador | Paco `ganador`, Tomasa vitorear | `victoria` + recorrido `podio` | victoria | resultados |

## 6. Sustituir el LABERINTO
1. En `Lobby.luau`, quitar la construcción de `Game_Maze` y colocar la zona: `CZ.construir(CFrame.new(Lobby.minigameAt("maze")) * giro, workspace.Lobby)` (+Z local hacia la plaza).
2. En `LobbyMinigames.luau` (cliente), donde se abre el laberinto, crear `DueloJuego.nuevo({...})` (ver la cabecera de `DueloJuego.lua`) y
   pasarle `claim = function(score) claim("maze", score, "DUELO DE LÍNEAS") end`.
3. En el servidor, `DueloServidor.iniciar(zona)`.
4. **Minigames.luau:** el laberinto paga `fixed = 25` cada 600 s. Cambiar la entrada a puntos:
   `maze = { rate = 1, cap = 25, cooldown = 60 },` y quitar la comprobación `mazeStart` / `Minigames.mazeTimeOk`.
5. **ProgressService (claimMinigame):** antes de `Minigames.claimGame`:
   `if id == "maze" then score = math.min(tonumber(score) or 0, DueloServidor.scoreMaximo(player)) end`
   (`scoreMaximo` devuelve lo ganado en la última partida terminada en los últimos 180 s, y 0 si ya se cobró).
6. `DAILY_CAP` (200) y el resto de la economía quedan igual.

## 7. UI
- 83 piezas en `ui/png` (+ `png_index.json`), 16 maquetas (8 escritorio 1920×1080, 8 móvil 2376×1080) y `DueloUIConfig.lua` exportado
  con los mismos números. Diseño en `ui/DISENO_ui.md`.
- **Móvil:** se toca la mitad izquierda/derecha de la pantalla (chevrones a media altura). Durante la ronda se ocultan joystick y salto
  nativos (`GuiService.TouchControlsEnabled = false`) y se restauran siempre al acabar/salir. Ninguna pantalla ocupa las esquinas inferiores
  (680×400), comprobado por el generador.
- Accesibilidad: cada hueco tiene color **y forma** (rombo, círculo, triángulo, cuadrado) en tarjetas, cola, podio y cabeza de la línea.

## 8. Rendimiento móvil
- Las líneas son Parts ancladas sin colisión ni sombra; un tramo por casilla (≤ ~500 por ronda entre todas), que sólo se recalcula cuando
  cambia (firma por tramo). La cabeza se interpola en RenderStepped.
- Cada evento crea ≤ 3 emisores con `Emit()` que se destruyen con Debris. Una PointLight por cabeza (la mía más brillante).
- La zona marca `render_solo` las piezas de las maquetas (rastros pintados de ejemplo): **no** se construyen en Roblox.

## 9. Pruebas hechas en la caja
- `luau-compile --binary` de todos los `.lua` del paquete: OK.
- `codigo/pruebas/prueba_logica.luau`: 458 comprobaciones OK (giros encolados, dorados, choques frontales, notas, tempo, instantánea/restauración, rondas, clasificación, recompensa).
- `codigo/pruebas/prueba_bot.luau`: 110 comprobaciones OK (difícil gana a fácil 82/100; decisión media ≈ 1,7 ms por bot y tiempo).
- Renders de Blender (Cycles) de la zona, los 3 personajes (héroes, 3 vistas, alineación, planos de juego) revisados uno a uno.

## 10. Pendiente / avisos
- El código de Roblox (servidor, cliente, VFX, UI) **no se ha ejecutado en el motor**; sólo compila y la lógica pura está probada.
- IDs de sonidos, texturas e imágenes UI vacíos hasta subirlos (mismos nombres de archivo).
- Los avatares de los renders son maniquíes; las líneas pintadas en la pista de los renders son de ejemplo (`render_solo`).
- La demo de VFX de `previews/16_vfx_hoja.jpg` es una simulación 2D, no una captura del motor.
- El récord semanal («Rey de la Pista») vive en memoria del servidor; para el ranking semanal real usar `OrderedDataStore` por semana.
- Skins de línea: `ctx.skinDe(userId)` está preparado pero hay que conectarlo a `LineSkins`.

## 11. Contenido del paquete (cifras)
- Zona: 700 piezas (543 se construyen), 15 luces, 45 anclas, 84,6 × 85,3 studs.
- Personajes: Don Agujas (111 piezas, 38 clips + 13 alias), Paco Bocina (94, 32 + 10), Tomasa Remaches (104, 33 + 10).
- Sonidos: 131 OGG (≈ 120 s): 36 de juego (incluye 4 bucles de música) + voces y emotes de los 3 NPCs.
- UI: 83 piezas, 16 maquetas. VFX: 17 texturas, 14 emisores, 8 eventos, 4 recorridos de cámara.
