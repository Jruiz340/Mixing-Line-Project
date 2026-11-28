# La Orquesta del Granero · guía de implementación (para Claude)

Minijuego de ritmo «estilo Rhythm Heaven» para **un director** y todo el **público** que esté cerca.
No hay autopista de notas: la orquesta de animales toca una pieza y **cada sección avisa UN tiempo antes** (se ilumina su farol,
su animal se prepara y su flecha de la rosa se enciende). El director da la entrada **deslizando hacia esa sección justo en el
tiempo** (A/W/D/S o flechas en PC, cruceta en mando, deslizar o tocar la rosa en móvil). Entradas encadenadas = **Armonía**
(x1,25 → x2). Los demás jugadores hacen **palmas a tiempo** y llenan el **Ovaciómetro**: lleno = +10 % de notas para todos.
Sustituye a **Lluvia de Notas** (id de cobro `"notes"`), en su mismo prado (`Lobby.minigameAt("notes")`).

## 1. Módulos y dónde van

| Archivo del paquete | Destino en Studio | Qué hace |
|---|---|---|
| `codigo/OrquestaLogica.lua` | `ReplicatedStorage.Minijuegos.Orquesta.OrquestaLogica` | Reglas puras (cliente y servidor): 3 piezas, partituras, juicio, Armonía, Ovación, músicos desbloqueables, puntos, rango. |
| `codigo/OrquestaServidor.lua` | `ServerScriptService.Minijuegos.OrquestaServidor` | Atril (ProximityPrompt «Dirigir»), menú, partida al compás, validación de gestos y palmas, Ovación, pago, `scoreMaximo`. |
| `codigo/OrquestaJuego.lua` | `ReplicatedStorage.Minijuegos.Orquesta.OrquestaJuego` | Controlador del cliente (director y público): entrada, juicio local, cámara, HUD, música, NPCs, VFX. |
| `vfx/roblox/VFXOrquesta.lua` + `vfx/png/*` | `ReplicatedStorage.Minijuegos.Orquesta.VFXOrquesta` | Músicos sentados (animales del lobby), aviso, entradas, batuta, armonía, ovación, palmas, final, recorridos de cámara. |
| `zona/roblox/ConstruirZonaOrquesta.lua` + `ZonaOrquestaData.lua` | `ReplicatedStorage.Minijuegos.Orquesta` | Construye la zona (642 Parts), anclas, faroles de sección, rosa del atril, ovaciómetro, sensor del público. |
| `ui/OrquestaUIConfig.lua` + `ui/png/*` | `ReplicatedStorage.Minijuegos.Orquesta.OrquestaUIConfig` | Pantallas exportadas de las maquetas (mismo formato que Comba/Tambor/Duelo). |
| `personajes/roblox/*` | `ReplicatedStorage.Animales` | `PersonajesOrquesta` (PO), datos (`GolemsDataOrquesta`, `PersonajesDataOrquesta`), `RegistroRitmo`, `DialogosOrquesta`, `Clips/*`. |
| `sonidos/roblox/SonidosOrquestaConfig.lua` + `sonidos/**.ogg` | `ReplicatedStorage.Minijuegos.Orquesta` | Claves del juego, timbres por familia (`nota_<familia>`), voces/emotes de los 3 NPCs, 3 bucles de música. |
| `1-tambor/codigo/RitmoCore.lua` (incluido) | `ReplicatedStorage.Minijuegos.RitmoCore` | Núcleo común (reloj, flujo de pantallas). OrquestaJuego lo busca en su carpeta o en la de arriba. |

## 2. Cómo funciona una partida (y por qué es justa)
1. **Atril:** el primero que usa el ProximityPrompt «Dirigir» sube al atril y tiene 30 s para elegir músicos (menú) y pulsar
   «¡A dirigir!». El resto de jugadores a ≤ 45 studs son **público** (sensor `zona_publico`) y siguen andando.
2. **Músicos:** 4 secciones (Izquierda, Arriba, Derecha, Abajo) con un animal cada una. Por defecto rana · gallina · vaca · pato;
   con **Bravos** acumulados se desbloquean cerdo (1), oveja (2), loro (3), cabra (4), perro (5), gato (6), elefante (8) y
   pingüino (10). El servidor valida la elección (`L.validarEleccion`). Cada especie canta con su familia de timbre.
3. **Intro (2,5 s):** Maese Fuelle da el «la», Lula golpea el diapasón, recorrido de cámara `intro` (`intro_movil` en móvil).
   Cuenta «y uno, y dos…» de 4 golpes al tempo de la pieza.
4. **Pieza del día** (rota cada día UTC): Polca del Pajar 104 bpm · Nana de la Vaca 88 bpm · Galop de las Gallinas 120 bpm. Frases de
   8 tiempos en medios tiempos, ≈ 75 s.
5. **Juicio:** reloj común `workspace:GetServerTimeNow()`; el cliente manda `tToque = GetServerTimeNow() - settings.offset`.
   Ventanas ±0,06 perfecto (3) · ±0,12 bien (2) · ±0,18 justo (1); dirección equivocada dentro de la ventana = desafinado
   (rompe la Armonía); gesto sin entrada cerca = vacío (no penaliza). Opción de accesibilidad `amplia` (ventanas x1,5).
   El cliente juzga en local (respuesta inmediata) y el servidor repite el juicio con la **misma** lógica; sólo da por perdida
   una entrada tras `L.GRACIA` (0,30 s). Las notas que se cobran son las del servidor (mensaje `"fin"`).
6. **Anti-trampas:** máx. 10 gestos/s, palmadas con intervalo mínimo 0,22 s, distancia máx. 45 studs, un solo director.
7. **Fin:** saludo de 6 s (recorrido `final`, confeti), resultados y el atril queda libre.

**Puntos (score para Minigames):** director = precisión × 30 + nivel máx. de Armonía × 1,5 (hasta 36), × 1,10 con Ovación
llena, tope **40** (= cap de `notes`). Público = 2 + 0,25 por palmada buena (tope 8), × 1,10 con Ovación llena.
**Rango:** Bravo ≥ 80 % · Aplausos ≥ 50 % · Silencio.

## 3. Personajes (todos nuevos; no repiten ningún golem de la historia ni NPC de otros minijuegos)
- **Maese Fuelle** (`golem_fuelle`, nº 105, 144 piezas, ~10,8 studs): golem armonio de granero de nogal sobre patas torneadas de
  piano con ruedecillas, teclado en la tripa, fuelle granate en el pecho, corona de tubos de órgano, mostacho y cejas de crin de
  arco, canotier con un diapasón por pluma; batuta y carpeta de partituras. **Maestro extravagante y despistado:** olvida los
  nombres de todos pero ninguna melodía, respira a fuellazos, se ríe en acordes, llora serrín de colofonia con los finales bonitos
  y perdona cualquier fallo si suena con gracia. Da el la, cuenta, señala cada entrada con la batuta (`PO.darEntrada`) y reacciona
  al rango. 43 clips + 18 alias (dirigir, dar_la, cuenta_atras, dar_entrada_izq/arr/der/aba, animar_publico, bravo, aplausos, silencio…).
- **Remigio Pajares** (`remigio_pajares`, 83 piezas): acomodador y taquillero del granero; boina, gafas redondas, mostacho
  blanco, chaleco verde con leontina, brazalete granate, picadora y tablillas de aplauso. **Abuelo serio que presume de no
  emocionarse nunca** y es el primero en levantarse a aplaudir; lo cuenta todo, tararea fuera de tiempo y llama a todo el mundo
  «maestro». Dirige el aplauso del público y se emociona con la Ovación llena. 34 clips + 4 alias (dirigir_aplauso, picar_entrada, emocionarse…).
- **Lula Clavijas** (`lula_clavijas`, 91 piezas): afinadora y luthier; afro en dos moños con lazos granates, lupa de relojero,
  delantal mostaza con diapasones, diapasón gigante y llave de afinar. **Alegre, perfeccionista y parlanchina:** oye una cuerda
  desafinada a veinte pasos, tararea «laaa» a 440 para calmar a los músicos y se pone colorada cuando la aplauden. Celebra las
  rachas perfectas y comenta los fallos. 33 clips + 4 alias (afinar, golpear_diapason, tararear, sonrojarse…).
- **Los músicos** son los animales del lobby (`ConstruirAnimal` + `AnimalAnimator`, clip «feliz»/«bailar»): no son NPCs nuevos.

## 4. Anclas (Attachments en la Part `Anclas`; +Z local mira a la plaza)
`PuntoAtril` (+ `_Salida`) · `PuntoSeccion_Izq/Arr/Der/Aba` · `PuntoMusico_<sec>_1..4` · `VFX_Seccion_<sec>` · `PuntoPublico_1..20` ·
`PuntoGolem` · `PuntoNPC_Acomodador` (+ `_Pasillo`) · `PuntoNPC_Afinadora` (+ `_Tarima`) · cámaras `Camara_Juego`,
`Camara_Juego_Movil`, `Camara_Intro_1..3`, `Camara_Publico`, `Camara_Final_1..2` (FOV en el atributo `FOV`) · VFX `VFX_Batuta`,
`VFX_Ovacion`, `VFX_Escenario`, `VFX_Golem`, `VFX_Confeti_L/R`, `VFX_Publico` · `UI_Ancla`. Plano: `previews/05_zona_plano.jpg`.

## 5. Evento → animación / VFX / sonido / UI
| Evento | Maese Fuelle | Remigio / Lula | VFXOrquesta | Sonido | UI |
|---|---|---|---|---|---|
| sube al atril | saludo | — | `sentarMusicos` | ui_click | menú |
| intro | dar_la | Lula golpear_diapason | `inicio` (haz en el atril) + recorrido `intro` | pieza_empieza | — |
| cuenta | cuenta_atras | — | — | cuenta_1..4 | `cuenta_disco` + cuenta_golpe |
| cada tiempo | dirigir (al bpm) | — | `batuta` (en gestos) | — | batuta_pulso / pulso_aro |
| aviso (g − 1) | dar_entrada_<sec> | — | `aviso` (anillo + chevron con el color de la sección) | aviso_<familia> | flecha `_aviso` + aviso_anillo (cerrar_pulso) |
| entrada perfecta / bien / justo | — | Lula `perfecta` cada 8 | `entrada` (notas + destello teñido) | nota_<familia> (+ voz del animal) | aviso_perfecto |
| desafinado / fallo | — | Lula `fallo` (25 %) | `nota_agria` + humo (sacudida si soy director) | entrada_fallo · armonia_rota | fallo_borde + aviso_fallo |
| Armonía sube (4/8/16/32) | habla en nivel ≥ 3 | — | `armonia` (onda + clave de sol en la tarima) | armonia_1..4 | medallón + notas on |
| palmada (público) | — | Remigio dirigir_aplauso | `palmada` (manos sobre la explanada) | palmada / gesto_vacio | boton_palmas_pulsado |
| Ovación llena | animar_publico | Remigio emocionarse | `ovacion` (destello + confeti) | aplauso_publico | ovacion_brillo |
| final | bravo / aplausos / silencio | Remigio emocionarse, Lula saltitos | `final` + recorrido `final` | rango_* | resultados |

## 6. Sustituir LLUVIA DE NOTAS
1. En `Lobby.luau`, quitar la construcción de `Game_notes` (prado, bordes y notas gigantes) y colocar la zona:
   `CZ.construir(CFrame.new(Lobby.minigameAt("notes")) * giro, workspace.Lobby)` (+Z local hacia la plaza).
   La zona mide ≈ 51 × 58 studs: cabe en el prado de 72 de diámetro salvo las 4 esquinas de la cerca (radio ≈ 39,5);
   si chocan con algo, girarla o recortar `Decorado` de las esquinas.
2. En `LobbyMinigames.luau` (cliente), sustituir el bloque `notes` (start/finish/step) por `OrquestaJuego.nuevo({...})`
   (ver la cabecera de `OrquestaJuego.lua`) con `claim = function(score) claim("notes", score, "LA ORQUESTA DEL GRANERO") end`.
3. En el servidor, `OrquestaServidor.iniciar(zona)`.
4. **Minigames.luau:** no hace falta tocar nada; `notes = { rate = 1, cap = 40, cooldown = 30 }` ya encaja (score máx. 40).
5. **ProgressService (ClaimMinigame):** antes de `Minigames.claimGame`:
   `if id == "notes" then score = math.min(tonumber(score) or 0, OrquestaServidor.scoreMaximo(player)) end`
   (`scoreMaximo` devuelve lo ganado en la última partida terminada en los últimos 180 s, y 0 si ya se cobró). El alcance de
   45 studs que ya comprueba ProgressService coincide con `OS.DISTANCIA_MAX`.
6. `DAILY_CAP` (200) y el resto de la economía quedan igual.

## 7. UI
- 84 piezas en `ui/png` (+ `png_index.json`), 16 maquetas (8 escritorio 1920×1080, 8 móvil 2376×1080) y `OrquestaUIConfig.lua`
  exportado con los mismos números. Diseño en `ui/DISENO_ui.md`. Sin texto horneado en ningún PNG.
- **Móvil:** el director desliza en cualquier parte (se dispara al cruzar el umbral, sin esperar a soltar; la franja inferior del
  14 % se reserva al HUD) o toca las flechas de la rosa; el público toca PALMAS. Ambos abajo al centro. Durante la pieza se ocultan
  joystick y salto nativos del director y se restauran siempre al acabar/salir. Ninguna pantalla ocupa las esquinas inferiores
  (680×400), comprobado por el generador.
- Accesibilidad: cada sección tiene color **y forma** (barra, punto, doble barra, rombo) y posición fija en la rosa; ventanas amplias.
- Los retratos de animales de las maquetas son referencia: en el juego son `ViewportFrame` (`viewport = especie`).

## 8. Rendimiento móvil
- Zona: 642 Parts ancladas, CastShadow sólo en piezas grandes, 21 luces (faroles de sección a 0 hasta su aviso).
- Músicos: hasta 16 animales sentados con `AnimalAnimator` (un gestor compartido); fuera de la partida se quitan.
- Cada evento crea ≤ 3 emisores con `Emit()` que se destruyen con Debris; el público sólo ve sus propias manos de palmada + la
  ovación común.

## 9. Pruebas hechas en la caja
- `luau-compile --binary` de todos los `.lua` del paquete: OK.
- `codigo/pruebas/prueba_logica.luau`: 1253 comprobaciones OK (partituras, juicio y ventanas, desafinado/vacío, Armonía,
  Ovación, desbloqueos, validación de elección, puntos y rango, Director completo con gestos simulados).
- Renders de Blender (Cycles) de la zona, los 3 personajes (héroes, 4 vistas, alineación, planos de juego y final) revisados uno a uno.

## 10. Pendiente / avisos
- El código de Roblox (servidor, cliente, VFX, UI) **no se ha ejecutado en el motor**; sólo compila y la lógica pura está probada.
- IDs de sonidos, texturas e imágenes UI vacíos hasta subirlos (mismos nombres de archivo).
- Los avatares de los renders son maniquíes; los animales músicos de los renders son de referencia (en el juego, los del lobby).
- La demo de VFX de `previews/17_vfx_hoja.jpg` es una simulación 2D, no una captura del motor.
- Los Bravos acumulados (desbloqueo de músicos) viven en atributos del jugador; para que persistan, guardarlos en el perfil de datos.

## 11. Contenido del paquete (cifras)
- Zona: 642 piezas, 21 luces, 67 anclas, ≈ 51 × 58 studs.
- Personajes: Maese Fuelle (144 piezas, 43 clips + 18 alias), Remigio Pajares (83, 34 + 4), Lula Clavijas (91, 33 + 4).
- Sonidos: 142 OGG (≈ 122 s): 42 de juego (incluye 3 bucles de música) + voces y emotes de los 3 NPCs (42 + 29 + 29).
- UI: 84 piezas, 16 maquetas. VFX: 17 texturas, 18 emisores, 15 eventos, 4 recorridos de cámara.
