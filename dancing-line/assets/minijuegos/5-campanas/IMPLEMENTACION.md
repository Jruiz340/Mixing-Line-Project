# La Campanería · guía de implementación (para Claude)

Minijuego de ritmo **cooperativo** para hasta 6 jugadores: **cada jugador es una campana**.
- **Cómo se entra:** basta con pisar uno de los 6 círculos que hay delante del pabellón. Cada círculo es una campana: Do, Re,
  Mi, Sol, La o Do agudo.
- **Cómo se toca:** por el raíl de cada campana bajan luces. El jugador **tañe** (una sola acción) justo cuando la luz llega
  abajo. En las notas largas hay que mantener pulsado.
- **El autómata:** las campanas libres las toca un **autómata de latón**, así que la canción siempre suena completa, aunque
  juegue uno solo.
- **Frase perfecta:** si todo el coro acierta una frase entera, repica la **campana mayor** de la torre.
- **Premio:** todos los campaneros cobran lo mismo. Es una clave **nueva**, `"campanas"`, en un **claro nuevo** del parque.
  La Torre del Ritmo de la PROPUESTA se mantiene como estaba.

## 1. Módulos y dónde van

| Archivo del paquete | Destino en Studio | Qué hace |
|---|---|---|
| `codigo/CampanasLogica.lua` | `ReplicatedStorage.Minijuegos.Campanas.CampanasLogica` | Reglas puras para cliente y servidor: 6 campanas, 3 canciones, partituras, juicio, notas largas, autómata determinista, coro y armonía, puntos y rango. |
| `codigo/CampanasServidor.lua` | `ServerScriptService.Minijuegos.CampanasServidor` | Sensores de los círculos, espera, partida, autómatas, validación de toques, frases, pago y `scoreMaximo`. |
| `codigo/CampanasJuego.lua` | `ReplicatedStorage.Minijuegos.Campanas.CampanasJuego` | Controlador del cliente: entrada TAÑE, juicio local, reproducción de los autómatas, cámara, HUD, música, NPC y VFX. |
| `vfx/roblox/VFXCampanas.lua` + `vfx/png/*` | `ReplicatedStorage.Minijuegos.Campanas.VFXCampanas` | Raíles de luz, tañidos, notas largas, frase perfecta, autómatas de latón, círculos, horno, final y recorridos de cámara. |
| `zona/roblox/ConstruirZonaCampanas.lua` + `ZonaCampanasData.lua` | `ReplicatedStorage.Minijuegos.Campanas` | Construye `Game_campanas` (485 Parts) y gestiona anclas, raíles, círculos, balanceo de campanas, campana mayor, horno y grupos de colisión. |
| `ui/CampanasUIConfig.lua` + `ui/png/*` | `ReplicatedStorage.Minijuegos.Campanas.CampanasUIConfig` | Pantallas exportadas de las maquetas (mismo formato que Comba, Tambor y Orquesta). |
| `personajes/roblox/*` | `ReplicatedStorage.Animales` | `PersonajesCampanas` (PC), los datos (`GolemsDataCampanas`, `PersonajesDataCampanas`), `RegistroRitmo` (ya incluye las fuentes de Campanas), `DialogosCampanas` y `Clips/*`. |
| `sonidos/roblox/SonidosCampanasConfig.lua` + `sonidos/**.ogg` | `ReplicatedStorage.Minijuegos.Campanas` | 61 claves: las 6 campanas (golpe, bucle sostenido y fallo), campana mayor, juicios, cuenta, rangos, autómata, ambiente, 3 músicas, y las voces, emotes y SFX de los 3 NPC. |
| `1-tambor/codigo/RitmoCore.lua` (incluido) | `ReplicatedStorage.Minijuegos.RitmoCore` | Núcleo común (reloj y flujo de pantallas). |

El RemoteEvent `CampanasRemoto` lo crea el servidor dentro de `ReplicatedStorage.Minijuegos.Campanas`.

## 2. Cómo funciona una partida (y por qué es justa)
1. **Círculos.** Cada campana tiene delante un círculo de 4 studs (sensor `Circulo_Sensor_i`, radio 2). Al pisarlo, esa campana
   es tuya; al salir del círculo antes de empezar, la sueltas.
   - El primero que pisa abre la **espera de 15 s**. Si se llenan las 6 campanas, la espera baja a **3 s**.
   - Quien no pisa círculo es **público**: ve y oye todo, pero ni juega ni cobra.
2. **Intro (3 s).** Recorrido de cámara `intro` (`intro_movil` en móvil):
   - Gaspar reparte la partitura (vuelan papeles hacia las campanas).
   - Tío Crisol tararea la nota de tu campana.

   Después viene la cuenta «din-don» de 4 golpes al tempo de la canción. Los campaneros quedan fijos en su círculo
   (WalkSpeed 0) y se restauran al acabar.
3. **Canción del día.** Rota cada día UTC:
   - Repique de Boda: 100 bpm, 10 frases, unos 58 s.
   - Campanas del Alba: 84 bpm, 9 frases, unos 63 s.
   - Tarantela del Campanario: 126 bpm, 12 frases, unos 53 s.

   Cada frase dura 8 tiempos y se escribe en medios tiempos (dos voces). Una nota de 1 tiempo o más es **larga**.
4. **Juicio.**
   - **Reloj:** se usa el reloj común `workspace:GetServerTimeNow()`. El cliente manda `tToque = GetServerTimeNow() - settings.offset`.
   - **Ventanas:** ±0,05 s es perfecto (3), ±0,10 bien (2), ±0,15 justo (1). Fuera de ventana es fallo; tañer sin nota cerca es
     «vacío» y no penaliza.
   - **Notas largas:** soltar hasta 0,15 s antes del final da +1 («bien sostenida»).
   - **Accesibilidad:** con el atributo `RitmoVentanaAmplia` en el jugador, las ventanas pasan a ×1,5.
   - **Doble juicio:** el cliente juzga en local (respuesta inmediata) y el servidor repite el juicio con la **misma** lógica.
     El servidor sólo da una nota por perdida tras `L.GRACIA` (0,30 s) y avisa a todos (`"nota"`).
5. **Autómatas.**
   - Su resultado es `L.bot(semilla, i)`: determinista con la semilla de la partida y un 92 % de aciertos aproximado. Todos los
     clientes y el servidor lo reproducen igual, **sin tráfico de red**.
   - Si un jugador se va a mitad de canción, su campana pasa al autómata desde ese momento.
6. **Coro y armonía.** Una frase es **perfecta** si todas sus notas (humanas y del autómata) son perfecto, bien o justo:
   entonces repica la campana mayor. Si falla una sola nota, la frase queda **rota**.
7. **Anti-trampas.**
   - Máximo 14 toques por segundo y toques que no pueden venir del futuro (como mucho 0,5 s tarde).
   - Distancia máxima de 45 studs, la misma que comprueba ProgressService.
   - Un cobro por partida (`scoreMaximo` se consume al cobrar) y una ventana de 180 s para cobrar.
8. **Fin.** Rango, recorrido `final`, confeti y resultados. A los 6 s los círculos se liberan.

**Puntos (score para Minigames):** el equipo saca `precisión de los humanos × 20 + armonía × 10`, con tope **30** (el cap de
`campanas`). Cada campanero cobra el score del equipo. Si su precisión es menor del 25 %, cobra sólo 5 puntos de participación.
**Rango:** Repique si la precisión humana es ≥ 80 %, Aplausos si es ≥ 50 %, y Silencio por debajo. Cada Repique suma 1 al
atributo `CampanasRepiques`.

## 3. Personajes
Todos son nuevos. No repiten ningún golem de la historia (1–25) ni NPC de otros minijuegos, y son distintos de Doña Badajo
(Comba).

### Tío Crisol
- **Ficha:** `golem_fundidor`, nº **106**, 103 piezas, unos 10,3 studs de alto y 8 de ancho.
- **Aspecto:** golem horno de fundir campanas. Es bajo y muy ancho: cuerpo de ladrillo con la boca del horno encendida y brasas,
  delantal de cuero y cinturón de campanitas de prueba. La cabeza es un crisol de barro con pico de colada, ojos de brasa y cejas
  y barba de hollín. Lleva un sombrero-chimenea con sombrerete, un martillo de afinar de bronce y unas tenazas con una campanita.
  Es lo opuesto a Doña Badajo, que es alta, flaca y de cuerda.
- **Personalidad:** **gruñón, orgulloso y perfeccionista**. Fundió las seis campanas y no soporta una nota sucia. Tararea la nota
  exacta de cada campana («Hmmm… Sol»), resopla humo por la chimenea cuando se emociona y se ablanda (sin admitirlo) con una
  frase perfecta.
- **En el juego:** martillea al compás, señala con el martillo la campana que va a sonar (`PC.senalar`) y reacciona al rango.
- **Clips:** 46 clips + 22 alias: `martillar`, `tararear`, `senalar_1..6`, `cuenta_atras`, `armonia`, `bravo`, `aplausos`,
  `silencio`, `fallo`, `animar_publico`, `esperar` y los demás.

### Adelina Repiques
- **Ficha:** `adelina_repiques`, 92 piezas, unos 3,3 studs.
- **Aspecto:** campanera veterana, diminuta y redonda. Moño blanco con horquillas de campanita, gafitas, chal de cuadros, falda
  acampanada, zuecos, guantes de soga, una **trompetilla de latón gigante** en la oreja, la campanilla en una mano y una soga
  enrollada en la otra.
- **Personalidad:** **medio sorda y entrañable**. Grita con cariño («¡¿QUÉ?! ¡AH, QUE VIENES A TOCAR!»), cuenta el din-don con la
  campanilla, se acuerda de cada boda que repicó en setenta años y anima a todos con un «¡OTRA VEZ, CARIÑO!».
- **Clips:** 34 clips: `tirar_soga`, `contar_dindon`, `gritar`, `escuchar`, `recordar_boda`, `reganar`, etc.

### Gaspar Cigüeño
- **Ficha:** `gaspar_cigueno`, 80 piezas, unos 3,9 studs.
- **Aspecto:** cigüeña cartera de la torre. Patas rojas larguísimas, pico naranja, gorra y chaqueta azules, cartera llena de
  partituras enrolladas y una carta bajo el ala.
- **Personalidad:** **puntualísimo y melancólico**. Llega «un minuto antes, siempre», reparte la partitura del día, crotorea
  clac-clac al compás y suspira por su nido del sur cuando la canción es lenta.
- **Clips:** 33 clips: `crotorear`, `repartir`, `suspirar`, `mirar_reloj`, `aletear`, etc.

Los **autómatas de latón** no son personajes: son figuritas de piezas que crea `VFXCampanas.automatas` en los círculos libres
durante la partida. Golpean con el brazo y la llave de cuerda gira en cada nota.

## 4. Anclas (Attachments en la Part `Anclas`; +Z local mira a la plaza)
- **Campanas:** `PuntoCampana_1..6`, que son los círculos (de ahí sale el campanero o el autómata), más `VFX_Campana_i` y
  `VFX_Riel_i_Arriba/Abajo`.
- **Personajes:** `PuntoGolem`, `PuntoNPC_Campanera` (+ `_Banco`), `PuntoNPC_Cartero` (+ `_Nido`).
- **Cámaras:** `Camara_Juego`, `Camara_Juego_Movil`, `Camara_Intro_1..3`, `Camara_Final_1..2`. El FOV va en el atributo `FOV`.
- **VFX:** `VFX_CampanaMayor`, `VFX_Golem`, `VFX_Horno`, `VFX_Confeti_L/R`, `VFX_Centro`.
- **Otras:** `UI_Ancla`, `PuntoEntrada`.

El plano está en `previews/05_zona_plano.jpg`.

## 5. Evento → animación / VFX / sonido / UI
| Evento | Tío Crisol | Adelina / Gaspar | VFXCampanas | Sonido | UI |
|---|---|---|---|---|---|
| pisar círculo | saludo | — | `circulos` (círculo «yo») | pisar_circulo | espera |
| intro | tararear | Gaspar repartir | `partitura` + recorrido `intro`; autómatas en las campanas libres | partitura_entrega · automata_cuerda | — |
| cuenta | cuenta_atras | Adelina contar_dindon | — | cuenta_1..4 | `cuenta_campana` + cuenta_golpe |
| empieza | martillar (al bpm) | Adelina tirar_soga · Gaspar crotorear | `inicio` (onda en la campana mayor) | cancion_empieza + música | hud |
| cada frame | señala la próxima campana humana (1 tiempo antes) | — | `rieles` (luces que bajan, LEAD = 3 tiempos) | — | `proxima` (anillo) · pulso |
| tañido perfecto / bien / justo | — | — | `tanido` (balanceo + ondas del color + corcheas) | campana_i · tano_perfecto/bien | campanario `toca` · juicio |
| nota larga | — | — | `sostener` (aro que late) | campana_i_sostenida (bucle) | `sostener` |
| fallo | — | Adelina o Crisol `fallo` (30 %) | `clanc` + humo (sacudida si es mía) | campana_i_fallo | fallo_borde + aviso_fallo |
| autómata | — | — | `tanido` con `automata = true` (brazo + llave) | campana_i | campanario `toca` |
| frase perfecta | armonia (resopla humo) | frase aleatoria de los 3 | `frase` (campana mayor + rayos + campanitas) · horno al máximo | armonia_repique | frase `perfecta` · aviso_perfecto |
| frase rota | — | — | horno baja | armonia_rota | frase `rota` |
| final | bravo / aplausos / silencio | Adelina bravo/silencio · Gaspar aletear/suspirar | `final` + recorrido `final` | rango_* | resultados |

## 6. Integración en el lobby de Juan (claro nuevo)
1. **Lobby.luau** (`ReplicatedStorage/DancingLine/Lobby.luau`). Hay que añadir la entrada:
   ```lua
   Lobby.MINIGAMES.campanas = { at = { 55, 5.5 }, pathFrom = { 40.5, 11 }, radius = 4.5 }
   Lobby.GAME_SIZE.campanas = { arch = 22, leave = 34 }
   ```
   - **Sitio:** el claro queda pasada la avenida, entre Eco del Ritmo (`simon`, a 14,5 celdas) y Lluvia de Notas (`notes`, a
     15,0), y a 21,6 del lago. Con la entrada en `MINIGAMES`, `Lobby.ZONES` lo aparta del decorado y el bucle de senderos le
     traza el camino de grava hasta `arch + 4`.
   - **Construcción:** en el constructor de juegos, junto a `Game_simon` y `Game_notes`, hay que construir la zona. Debe
     llamarse **`Game_campanas`**:
     ```lua
     local CZ = require(ReplicatedStorage.Minijuegos.Campanas.ConstruirZonaCampanas)
     local zona = CZ.construir(gameFrame("campanas"), model)   -- +Z local hacia la plaza; ya se llama Game_campanas
     ```
     La zona mide unos 36,6 × 36,1 studs y 25,7 de alto (la torre), así que cabe en el radio de 4,5 celdas.
2. **Minigames.luau** (`Minigames.GAMES`). Hay que añadir:
   ```lua
   campanas = { rate = 1, cap = 30, cooldown = 30 },
   ```
   `DAILY_CAP` (200) y el resto de la economía quedan igual. El premio está en **notas**.
3. **ProgressService.server.luau** (ClaimMinigame). Antes de `Minigames.claimGame`:
   ```lua
   if id == "campanas" then score = math.min(tonumber(score) or 0, CampanasServidor.scoreMaximo(player)) end
   ```
   - `Lobby.minigameAt("campanas")` ya sirve de centro.
   - El alcance de 45 studs coincide con `CS.DISTANCIA_MAX`.
   - `scoreMaximo` devuelve lo ganado en la última partida (180 s de margen) y 0 si ya se cobró.
4. **Servidor:** hay que llamar a `CampanasServidor.iniciar(workspace.Lobby:FindFirstChild("Game_campanas", true))` cuando la
   zona exista.
5. **LobbyMinigames.luau** (cliente). No hay startPad: se entra pisando un círculo. Al arrancar, hay que crear el controlador
   una vez:
   ```lua
   local Campanas = require(ReplicatedStorage.Minijuegos.Campanas.CampanasJuego)
   local campanas = Campanas.nuevo({
       zona = workspace.Lobby:WaitForChild("Game_campanas", 30), settings = settings,
       claim = function(score) claim("campanas", score, "LA CAMPANERÍA") end,
       sonar = sonar, bucle = bucle, musica = musica, ui = uiCampanas,
       alTerminar = function() self.current = nil end,
   })
   ```
   - **Tarjeta:** en `LobbyMinigames.INFO` hay que añadir `campanas = { icon = "🔔", title = "LA CAMPANERÍA", tint = "butter",
     how = "1. Pisa un círculo: esa campana es tuya.\n2. Tañe cuando la luz llegue abajo (mantén en las largas).\n3. ¡Frase
     perfecta = repica la campana mayor!", prize = "Premio: hasta 30 notas para todo el coro" }`.
   - **Bloqueo mutuo:** mientras `CampanasJuego.estado ~= "inactivo"`, hay que poner `self.current = "campanas"` para que no
     arranque otro minijuego a la vez.

## 7. UI
- `ui/png` tiene 93 piezas (más `png_index.json`) y `ui/mockups` tiene 16 maquetas: 8 de escritorio a 1920×1080 y 8 de móvil a
  2376×1080. `CampanasUIConfig.lua` se exporta con los mismos números. El diseño está en `ui/DISENO_ui.md`. Ningún PNG lleva
  texto horneado.
- **Pantallas:** espera, cómo se tañe, cuenta, HUD (con los estados normal, frase perfecta, a destiempo y nota larga) y
  resultados.
- **Móvil:**
  - El botón **TAÑE** va abajo al centro; también vale tocar la mitad inferior de la pantalla, fuera de botones.
  - Durante la canción se ocultan el joystick y el salto nativos del campanero, y se restauran **siempre** al acabar o salir
    (`_restaurarTouch`).
  - Ninguna pantalla ocupa las esquinas inferiores (680×400); lo comprueba el generador.
- **Accesibilidad:** cada campana tiene color, **forma** y nota escrita; la frase rota lleva grieta; y hay ventanas amplias.
- Los avatares de las maquetas son `icono_solo` con `avatar = true`. En el juego son `Players:GetUserThumbnailAsync`.

## 8. Rendimiento móvil
- **Zona:** 485 Parts ancladas y 3 luces fijas. Las luces de los raíles son Neon con Material o Color (sin PointLight), con
  7 × 6 = 42 piezas.
- **Autómatas:** 11 Parts cada uno, como máximo 6, y sólo durante la partida.
- **Emisores:** cada evento crea como mucho 3 emisores con `Emit()`, que se destruyen con Debris. El aro de nota larga se repite
  cada 0,25 s sólo mientras se mantiene.
- **Raíles:** `VFX.rieles` sólo toca las piezas que cambian de estado en cada frame.

## 9. Pruebas hechas en la caja
- `luau-compile --binary` de todos los `.lua` del paquete: OK.
- `codigo/pruebas/prueba_logica.luau`: **9890 comprobaciones OK**. Cubren partituras (3 canciones), ventanas y juicio, notas
  largas (sostenida y soltada), vacíos, caducar con gracia, el autómata determinista (misma semilla, mismo resultado, cerca del
  92 %), el coro (frase perfecta y rota), la armonía, los puntos con tope y participación, el rango y partidas completas simuladas.
- Renders de Blender (Cycles) revisados uno a uno: la zona (héroe, plano, detalle, frente, juego), los 3 personajes (héroes,
  4 vistas y alineación), los planos de juego y el final.

## 10. Pendiente / avisos
- El código de Roblox (servidor, cliente, VFX, UI) **no se ha ejecutado en el motor**: sólo compila, y la lógica pura está
  probada.
- Los IDs de sonidos, texturas e imágenes UI están vacíos hasta subirlos (con los mismos nombres de archivo).
- Los avatares de los renders son maniquíes.
- La demo de VFX de `previews/17_vfx_hoja.jpg` es una simulación 2D, no una captura del motor.
- `CampanasRepiques` vive en un atributo del jugador; si se quiere un logro persistente, hay que guardarlo en el perfil.
- Los fragmentos de `LobbyMinigames` (sonar, bucle, musica, uiCampanas) dependen de cómo monte Juan los controladores de UI y de
  audio de los otros juegos de ritmo; son el mismo patrón que Orquesta y Comba.

## 11. Contenido del paquete (cifras)
- **Zona:** 485 piezas, 3 luces, 44 anclas, unos 36,6 × 36,1 studs.
- **Personajes:** Tío Crisol (103 piezas, 46 clips + 22 alias), Adelina Repiques (92 piezas, 34 clips), Gaspar Cigüeño
  (80 piezas, 33 clips).
- **Sonidos:** 142 OGG (unos 155 s): 43 de juego (con 3 bucles de música y los 6 × 3 de campanas) y las voces, emotes y SFX de
  los 3 NPC (41 + 29 + 29).
- **UI:** 93 piezas y 16 maquetas.
- **VFX:** 13 texturas, 16 emisores, 14 eventos y 3 recorridos de cámara.
