# El Tambor del Compás · guía de implementación (para Claude)

Minijuego 1 de 5 (Tambor → Comba → Duelo → Orquesta → Campanería). **Sustituye a ECO DEL RITMO (`simon`)** en la plaza (`Lobby.MINIGAMES.simon`, at = {55, 20}). Todo lo visual, sonoro y de datos está hecho. Tú escribes/terminas la jugabilidad Luau usando los módulos de abajo.

## 1. Módulos y dónde van

| Archivo (en este paquete) | Destino en Studio | Qué es |
|---|---|---|
| `zona/roblox/ZonaTamborData.lua` | `ReplicatedStorage.Minijuegos.Tambor` | 687 Parts + 16 luces + anclas (datos) |
| `zona/roblox/ConstruirZonaTambor.lua` | idem | `construir(marco, padre)`, `anclas`, `ancla`, `iluminar`, `animarPendulos` |
| `codigo/RitmoCore.lua` | `ReplicatedStorage.Minijuegos` | **núcleo común de los 5 juegos**: Reloj, Juez (settings.offset), Marcador (combo/fiebre/rango), Flujo, cuentaAtras |
| `codigo/TamborFrases.lua` | `…Minijuegos.Tambor` | 8 niveles de frases (P/T/silencio en corcheas), 12 frases por partida |
| `codigo/TamborJuego.lua` | `…Minijuegos.Tambor` | controlador de partida (esqueleto completo: menú → 3-2-1 → frases → resultados → claim) |
| `vfx/roblox/VFXTambor.lua` | `…Minijuegos.Tambor` | partículas/luces/sacudidas por evento + recorridos de cámara |
| `ui/TamborUIConfig.lua` | `…Minijuegos.Tambor` | pantallas `{t,p,r,id,anim}` + `Config.Anim` (tweens) |
| `sonidos/roblox/SonidosTamborConfig.lua` | junto a `GolemSonidosConfig` | PERFIL de voz, ACCIONES (clip→sonido), JUEGO (evento→sonido), IDS; `S.fusionar(cfg)` |
| `personajes/roblox/GolemsDataRitmo.lua`, `PersonajesDataRitmo.lua`, `RegistroRitmo.lua`, `PersonajesTambor.lua`, `DialogosTambor.lua`, `Clips/*.lua` | `ReplicatedStorage.Animales` (junto a ConstruirAnimal, AnimalAnimator, Golem, GolemsData, PersonajesData) | golem + 2 personajes, clips y diálogos |

Texturas a subir: `ui/png/**` (pega los ids en tu cargador de UI con el nombre del archivo), `vfx/png/*` (en `VFXTambor.Texturas`), sonidos `sonidos/**/*.ogg` (en `SonidosTamborConfig.IDS`, clave = ruta sin extensión).

## 2. Personajes

- **Golem Metrónomo «Maese Péndulo»** (`golem_metronomo`, 126 partes, 8.3 studs): pirámide de metrónomo de nogal y latón con péndulo vivo en el pecho (crit1) y llave de cuerda en la espalda (crit2), monóculo, bigote y dos mazas de fieltro. Maestro de compás puntual y exigente, de humor seco; se le escapa el baile cuando aciertas. `Golem.crear("metronomo", cf, padre)` (o `PT.crearGolem`). El aditivo `criaturas` (péndulo ±22° a 100 bpm + llave) va siempre encendido.
  Clips de juego: `golpe_pum` (impacto a 0.25 s), `golpe_tac` (0.18 s), `redoble`, `contar_entrada`, `escuchar` (bucle), `aprobar`, `decepcion`, `celebrar_fiebre` (bucle), `esperar` (bucle), `ensenar`, `reverencia_final` + los 30 estándar. Alias: `tocar_frase`, `celebrar`, `senalar_jugador`.
- **Maestra Celestina Redobles** (`maestra_celestina`, 110 partes): profesora de percusión con moño atravesado por dos baquetas, gafas redondas, rebeca granate, falda escocesa y caja al costado. Exigente y cariñosa. Clips de sección: `aplaudir`, `vitorear`, `animar`, `reganar`, `contar_entrada`, `marcar_pulso`, `ajustar_gafas`…
- **Don Garzón Altavoz** (`don_garzon`, 91 partes): garza presentadora con frac, chistera, pajarita roja, megáfono de latón y tablilla. Teatral y grandilocuente. Clips: `anunciar`, `presentar`, `vitorear`, `nervioso`…
- Diálogos: `PT.decir(modelo, quien, situacion, {n=, p=, r=})` con `quien` = `golem_metronomo` | `maestra_celestina` | `don_garzon` (situaciones en `DialogosTambor.lua`).
- **Impacto**: los golpes de tambor NO salen del clip; el juego los programa en el reloj y lanza el clip `PT.IMPACTO[clip]` segundos antes para que la maza caiga en el tiempo.

## 3. Anclas (Attachments en la Part `Anclas`; +Z local mira a la plaza)

| Ancla | Uso |
|---|---|
| `PuntoJugador` / `PuntoJugador2` | jugador (solo) / segundo jugador en dúo (sitio del golem) |
| `PuntoNPC_Golem`, `PuntoNPC_Golem_Lado` | golem detrás de su tambor / como árbitro en dúo |
| `PuntoNPC_Maestra`, `PuntoNPC_Presentador`, `PuntoNPC_Presentador_Escenario` | Maestra en el atril, Garzón en la entrada / en el escenario |
| `Camara_Intro_1/2/3`, `Camara_Juego`, `Camara_Juego_Movil`, `Camara_Duo`, `Camara_Outro_1/2` | cámaras (atributo `FOV`) |
| `UI_Ancla` | BillboardGui para espectadores |
| `VFX_PUM/TAC_Jugador/Maestro`, `VFX_Escenario`, `VFX_Fiebre`, `VFX_Confeti_L/R`, `VFX_Entrada` | efectos |
| Parts `Zona_PUM_*`, `Zona_TAC_*` | parche/aro de cada tambor (`CZ.iluminar`) · `PadEntrada` = sensor · `Cartel_Superficie` = SurfaceGui del cartel |

## 4. Evento → animación / VFX / sonido / UI

| Evento | Golem | Personajes | VFX (`VFXTambor.Eventos`) | Sonido (`SonidosTamborConfig.JUEGO`) | UI (`Config.Anim`) |
|---|---|---|---|---|---|
| abrir menú (pisar `PadEntrada`) | `esperar` | Garzón `presentar` + «invitar» | `entrada` (humo) | `ui_click`, `ambiente_escenario` | menú `entrar_abajo`, `caer_cartel` |
| cuenta 3-2-1-¡YA! | `contar_entrada` | Maestra `contar_entrada` + voz | recorrido `intro` / `intro_movil` | `cuenta_3/2/1/ya`, `maestra_contar` | `cuenta_golpe`, `girar_destello` |
| golpe del golem | `golpe_pum`/`golpe_tac` (adelantado IMPACTO) | Maestra `marcar_pulso` | `golpe_maestro` | `pum` / `tac` | `cuenta_entrar` |
| tu turno | `escuchar` | — | — | `metronomo_tic` (opcional) | `cambiar_turno`, `latido` |
| golpe perfecto | — | — | `golpe_perfecto` (aro + onda + chispas + luz + sacudida suave) | `pum_perfecto`/`tac_perfecto` + `juicio_perfecto` | `juicio_pop`, `golpe_combo`, `destello_acierto` |
| golpe bien / justo | — | — | `golpe_bien` / `golpe_justo` | `pum`/`tac` + `juicio_bien` | `juicio_pop` |
| fallo (tarde, equivocado u omitido) | `decepcion` | Maestra `animar` o `reganar` (2 seguidos) | `fallo` (aro roto + polvo + sacudida) | `fallo` | `temblar` |
| frase completa | `aprobar` | Maestra `aplaudir` | `frase_completa` (onda en el escenario + notas) | `frase_completa` | `destello_acierto` |
| fiebre ON (4 frases perfectas) | `celebrar_fiebre` | Garzón «fiebre», Maestra `vitorear` | `fiebre_on` + `VFX.fiebre(zona,true)` | `fiebre_on`, `fiebre_bucle` | `pulso_fiebre`, `brillo_fiebre` |
| resultados S/A | `reverencia_final` | Maestra `vitorear`, Garzón «resultado» | `victoria` (confeti de marca + estrellas) + recorrido `outro` | `victoria`, `aplauso_publico`, `sello_rango` | `sello_golpe`, `contar_puntos` |
| resultados B/C | `decepcion` → `esperar` | Maestra `animar` | recorrido `outro` | `resultado_suave`, `sello_rango` | `sello_golpe` |

## 5. Sustituir ECO DEL RITMO en `LobbyMinigames.luau`

1. **Lobby.luau** (construcción): en el bloque `Game_simon` (≈ línea 3148) cambia las 4 baldosas/pantalla/arco por
   `ConstruirZonaTambor.construir(gameFrame("simon"), group)`. Mantén `Lobby.MINIGAMES.simon` y `Lobby.GAME_SIZE.simon` (el servidor usa `Lobby.minigameAt("simon")` con alcance 45 studs; el jugador queda a ~5 studs del centro). Deja `Lobby.simonPads()` aunque no se use (lo miran los tests). La zona mide 47×48 studs (antes escenario 40): revisa en Studio que no pise el camino `pathFrom` ni el juego vecino.
2. **LobbyMinigames.luau**:
   - `INFO.simon` → `{ icon = "🥁", title = "EL TAMBOR DEL COMPÁS", how = "1. Escucha la frase del Maestro Péndulo.\n2. Repítela: PUM (F / botón izq.) y TAC (J / botón der.).\n3. 4 frases perfectas seguidas: ¡fiebre x2!", prize = "Premio: 2 notas por frase superada" }`.
   - Sustituye el bloque `local simon = {}` … `simon.step` por un adaptador:
     ```lua
     local Tambor = require(RS.Minijuegos.Tambor.TamborJuego)
     local tambor = Tambor.nuevo({ zona = workspace.Lobby:FindFirstChild("Zona_TamborCompas", true), gui = ctx.gui,
         settings = ctx.settings, sonar = sonarTambor, ui = uiTambor,
         claim = function(score) claim("simon", score, "EL TAMBOR DEL COMPÁS") end,
         alTerminar = function() self.current = nil; hide() end })
     local simon = {}
     function simon.start() self.current = "simon"; tambor:abrirMenu() end
     function simon.finish() tambor:salir() end
     function simon.step(pos) if (flat(pos) - flat(Lobby.minigameAt("simon"))).Magnitude > Lobby.GAME_SIZE.simon.leave then simon.finish() end end
     ```
     En `self.handle`, para `kind == "simon"` llama a `simon.start()` directamente (el menú propio sustituye a la tarjeta genérica). `self.stop()` ya llama a `simon.finish()`.
   - `ctx.settings` = la tabla `settings` de LineClient (pásala en `LobbyGames.luau` al llamar a `LobbyMinigames.start`), para usar `settings.offset`.
3. **Servidor: sin cambios.** `Minigames.GAMES.simon = { rate = 2, cap = 12, cooldown = 30 }` y `Minigames.DAILY_CAP = 200` se mantienen. El cliente envía `score = frases superadas` (0..12, `RitmoCore.scoreServidor`) → máximo 24 notas por partida, 30 s de espera entre premios y tope diario de 200. Los puntos grandes del marcador (×10, combo, fiebre) son sólo visuales y para el récord local.
4. **Tests**: `Minigames.spec.luau` y `Lobby.spec.luau` siguen valiendo (mismo id y mismas reglas).

## 6. RitmoCore (reutilizable por los 5 juegos)

- `Reloj.nuevo(bpm)`: `iniciar(adelanto)`, `ahora()` (s desde el tiempo 0), `tiempo()` (golpes), `alCompas(fn)`, `cambiarBpm`, `pausar/reanudar`. Basado en `os.clock()`.
- `Juez.nuevo(settings.offset)`: `juzgar(tToque, tObjetivo)` resta el offset (como LineClient: `musicTime() - settings.offset`). Ventanas ±50/100/150 ms → perfecto 3 / bien 2 / justo 1. `emparejar` (golpe pendiente más cercano) y `caducados` (fallos por omisión).
- `Marcador`: combo (+10 % cada 10), fiebre ×2 tras `FIEBRE_FRASES = 4` frases perfectas, se pierde con una frase fallada; rango S ≥ 92 %, A ≥ 78 %, B ≥ 55 %, C.
- `Flujo`: `inactivo → menu → (reglas) → cuenta → juego → resultados → cuenta|menu|inactivo` con handlers por estado.
- `cuentaAtras(reloj, alPaso)`: 3-2-1-¡YA! en los 4 golpes antes del tiempo 0.
- Prueba de lógica (Juez, Marcador, Frases) pasada con el intérprete `luau` en la caja.

## 7. Ritmo de la partida
100 bpm (igual que Calibrate: BEAT 0.6). Cada frase: 4 golpes ESCUCHA (golem) + 4 golpes ECO (jugador) = 4.8 s; 12 frases ≈ 58 s + cuenta. Tocar durante ESCUCHA no penaliza. Golpe equivocado = fallo.

## 8. Rendimiento móvil
Zona: 687 Parts, 16 luces (sólo 4 focos con sombra desactivable), colisión sólo en suelo/escenario/bancos, CastShadow sólo en piezas grandes. Personajes: 126 + 110 + 91 partes. VFX: ≤ 3 emisores por golpe con `Emit()` y Debris; 2 emisores fijos en fiebre.

## 9. Pendiente / avisos
- `SonidosTamborConfig.IDS`, `VFXTambor.Texturas` y los ids de UI están vacíos hasta subir los archivos.
- `RegistroRitmo` necesita que existan `GolemsData` y `PersonajesData` en `ReplicatedStorage.Animales`.
- `luau-analyze` no tiene las definiciones de Roblox; todo el Luau se ha comprobado con `luau-compile` (sintaxis) y la lógica pura con `luau`.
- `TamborJuego` espera un controlador de UI (`ui:mostrar/ocultar/anim/frase/turno/marcador`) que construya `TamborUIConfig.Pantallas`; el modo dúo (segundo jugador en `PuntoJugador2`, golem a `PuntoNPC_Golem_Lado`) necesita un RemoteEvent para sincronizar los toques: queda indicado, no implementado.

## 10. Contenido del paquete (cifras)
- Zona: 687 Parts, 16 luces, 47×48 studs, 25 anclas. La Maestra está en (-11, 2, -7) con el atril a su izquierda para que ni ella ni el atril tapen los botones táctiles desde `Camara_Juego` / `Camara_Juego_Movil`.
- Golem Metrónomo: 126 partes, 41 clips + 8 alias. Maestra Celestina: 110 partes, 31 clips + 5 alias. Don Garzón: 91 partes, 31 clips + 5 alias.
- Sonido: 127 sonidos (ogg + wav, 92 s): voz balbuceo propia de cada personaje (10 sílabas, 9 emotes, 3 frases), pasos, SFX propios (péndulo, palmadas, aleteos, megáfono) y 31 sonidos de juego (`sonidos/juego/`).
- UI: 74 piezas PNG @2x sin texto, 10 maquetas (6 escritorio 1920×1080 y 4 móvil 2376×1080), `TamborUIConfig.lua` y `DISENO_ui.md`.
- VFX: 12 texturas de partículas (`vfx/png/`), 15 plantillas de emisor, 9 eventos y 4 recorridos de cámara en `VFXTambor.lua`.
- Luau: 16 archivos, todos pasan `luau-compile`.
