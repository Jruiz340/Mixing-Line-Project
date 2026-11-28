# Fase 9 · Cámaras de las escenas C10–C20 + FB (Actos III, IV y Final B) — se suma a la Fase 8 (C00–C09, escenas-a, congelada)

Una cámara de cine para cada escena, con keyframes por golpe, **atada al índice de clips** (`EscenasClips`) y a las **anclas del lobby**.
90 planos nuevos (12 escenas: C10–C20 y FB). `EscenasData` y `EscenaRunner` son los de la Fase 8 **ampliados** (mismo formato 12.4): ahora contienen C00–C20 + FB (138 planos + la plantilla C04). Los storyboards de este zip son solo los de las escenas nuevas.

## Archivos (roblox/)
| Módulo | Qué hace |
|---|---|
| `EscenasData.lua` | Datos (generado por `_gen/lua_datos.py`): `PLANOS` (valores por defecto por tipo), `PUNTOS` (anclas `Esc_*`), `ESCENAS` C00–C03 y C05–C20 + FB, `PLANTILLA_C04`, `DESPERTAR` (25), `CABLE`, y (Fase 9) `REPARTO` / `GOLEMS_ESCENA` (quién está en cada escena nueva y dónde). |
| `EscenasMundo.lua` | Puro. Resuelve anclas en el marco de **mundo** (origen = Escenario, +Z hacia la plaza): `Mundo.nuevo(zonas, EscenasData)` con los Data de las zonas, o `Mundo.desdeLobby(buscar, EscenasData)` con el lobby ya construido. |
| `EscenaRunner.lua` | Puro (sin APIs de Roblox, se prueba con Luau). Solver determinista: `compilar`, `solve`, `camara(c, t, resolver)`, `revisar`, y el reproductor `jugar` con `paso/alEvento/alAccion/saltar/cancelar`. |
| `EscenaCamara.lua` | Enlace con `workspace.CurrentCamera`: Scriptable, RenderStepped, letterbox 2.35:1 (entra y sale en 0.5 s), colisión por raycast, «mantener para saltar» (1 s), restaura la cámara. |

## Uso
```lua
local EC = require(script.Parent.EscenaCamara)
local Mundo = require(script.Parent.EscenasMundo)
local Datos = require(script.Parent.EscenasData)
local resolver = Mundo.nuevo({ escenario = ZonaEscenarioData, teclado = ZonaTecladoData, calderon = CalderonData, mirador = ZonaMiradorData, muelle = ZonaMuelleData, foso = ZonaFosoData, eco = ZonaCamaraEcoData }, Datos)

-- solo cámara (reloj propio):
local ctrl = EC.reproducir("C03", { resolver = resolver, ignorar = { personajes }, alTerminar = function() end })

-- cámara + clips juntos (la cámara resincroniza sus cortes con los eventos de los clips):
local ctrl = EC.conClips("C03", actores, Sombra.escena, { resolver = resolver })      -- o GolemHistoria.escena
-- C04: EC.reproducir("C04:manglar", ...) instancia la plantilla con los datos del golem «manglar»
```
Opciones de `EC.reproducir`: `resolver` (obligatorio), `velocidad`, `ignorar`, `alPlano(i, plano)`, `alTerminar()`, `padreGui`, `saltar` (true), `saltarSeg` (1.0).
`ctrl`: `paso(dt)` (si se usa `EscenaRunner.jugar` a mano), `alEvento(ev, valor)`, `alAccion(pj, clip)`, `saltar()`, `cancelar()`, `tiempo()`, `estado()`.

## Formato de un plano (en `EscenasData.ESCENAS[id].planos`)
`t` y `dur` en **golpes** de la escena (el corte cae en el golpe, `bpm` de la escena); `plano` = PG PM PP CONTRA PICADO DOLLY ORBITA PAN RESPIRO; `sujeto` = ancla a mirar; `fov`; mov.
Extensiones (todas opcionales): `cam` / `entre` (ancla de cámara: pos, mira, fov; `entre` = segunda ancla, interpola), `dist` (m horizontal), `alto` (altura de la cámara respecto de la ancla), `dy` (altura del punto mirado sobre la ancla), `az` (giro en grados alrededor del sujeto),
`dolly {d1,d2}`, `orbita {grados,sube}`, `sigue {a}`, `pan {a,k}`, `shake {t,amp,dur}`, `roll`, `fovFin`, `lineal`, `mundo` (estado del lobby que debe mostrarse), `nota`, y la atadura `ata = { ev, valor }` (evento del índice) o `{ pj, clip }` (acción).
La cámara se pone **delante del sujeto**, siguiendo su `mira` (o +Z si no tiene) y girada `az`.

## Reglas que comprueba `revisar` (y la prueba)
plano ≥ 4 golpes · DOLLY ≥ 8 golpes · fov 35–65 · roll ≤ 3° · cortes en golpe entero, planos contiguos que cubren la escena · temblor ≤ 0.3 s y solo en C04 (ninguna escena nueva lo usa) · **cada corte a ≤ 1 golpe** de la pista del índice a la que está atado (`ata`).
Excepción de fov: la ancla real `Camara_PP_Libreto` (Lobby 1) trae fov 32; en C02 plano 4 se fuerza 36.

## Atadura al índice de clips
`modelo/indice_C00_FB.json` es el volcado del índice real (`EscenasClips`). Cada plano cuelga de una pista: un evento `camara`, el inicio de un clip (`pj`,`clip`) u otro evento (sonido/vfx/modelo). En ejecución, `alEvento(ev, valor)` y `alAccion(pj, clip)` **resincronizan** el reloj de la cámara al inicio del plano si se desvía más de 1 golpe.

## Resumen por escena
| Escena | Título | bpm | dur | golpes | planos | ataduras | err máx (golpes) |
|---|---|---|---|---|---|---|---|
| C10 | La corchea del mar | 150 | 20 s | 50 | 6 | 6 | 0.5 |
| C11 | El telón (recuerdo) | 90 | 30 s | 45 | 5 | 4 | 0.5 |
| C12 | La Capitana y el manglar | 90 | 25 s | 38 | 6 | 6 | 0.5 |
| C13 | Sordina apaga a Pinta y a Lucero | 100 | 40 s | 67 | 8 | 8 | 0.667 |
| C14 | Cantera abre el Foso | 120 | 30 s | 60 | 9 | 9 | 0.2 |
| C15 | El Eco y los seis murales | 100 | 50 s | 84 | 8 | 8 | 0.5 |
| C16 | Lucero recupera la voz | 100 | 35 s | 59 | 9 | 8 | 0.667 |
| C17 | Las 25 teclas | 120 | 40 s | 80 | 5 | 5 | 0 |
| C18 | Sordina no puede apagar | 80 | 45 s | 60 | 8 | 8 | 0.333 |
| C19 | La última nota | 72 | 60 s | 72 | 11 | 10 | 0.4 |
| C20 | El pase de la batuta | 110 | 60 s | 110 | 8 | 8 | 0.5 |
| FB | Final B · el silencio dirigido | 72 | 40 s | 48 | 7 | 6 | 0.4 |

## Anclas
- Reales (Lobby 1/2) en la composición (Teclado yaw 180° en (0,0,60); Calderón (0,42,-85); Muelle (-170,0,70) yaw 90°; Foso (-11,-14.16,-54.9) y Eco (-11,-14.16,-96.2) bajo el Escenario). Las escenas nuevas usan sobre todo anclas reales:
  C10/C12 Muelle (`Camara_PG_Muelle`, `Camara_Contra_Muelle`, `Camara_Picado_Muelle`, `PuntoNPC_Diapason(_Proa)`, `PuntoNPC_Lucero_Llegada`, `Golem_manglar_Orilla`); C13/C14/C18–FB Escenario (`Camara_PG_Escenario`, `Camara_Contra_Sordina`, `Camara_Picado_Trampilla`, `Camara_PM_Cantera`, `Camara_PM_Concha`, `Camara_Lateral`, `Camara_Plaza_Niebla`, `PuntoNPC_Batuta/Concha/Cantera_Trampilla/Sordina_Butaca/Lucero_Escenario`);
  C14/C16 Foso (`Camara_PG_Galeria`, `Camara_PM_Cantera`, `Camara_Techo`, `PuntoNPC_Tictac`, `PuntoNPC_Cantera`, `Escalera_*`); C15/FB Eco (`Camara_PG_Eco`, `Camara_Mural_1..6`, `Camara_Contra_Campana`, `PuntoNPC_Lucero_Eco`); C17 Teclado (`Fila_NN_<clave>`) y Calderón (`Camara_PG_Cielo`).
- Propias `Esc_*` (**46 nuevas en la Fase 9, 75 en total; PROPUESTA** en coordenadas de mundo): posiciones de los personajes que el lobby no trae (Sordina en C13/C18/C19/FB, Lucero en C14/C16–C20, Pinta, el grupo de C20/FB, Cantera en el Eco, el Golem de las Ruinas en el Eco), la luz de C18, la línea de C18, la silueta de C17, `Esc_PG_Interior` (C18/C19), `Esc_PG_Teclado` y `Esc_Dolly25_*` (C17: la `Camara_PG_Teclado` real cae dentro del Escenario y el dolly real choca con los golems de la fila).
- `D.REPARTO` dice quién está en cada escena y dónde (fijo o caminando entre dos anclas con `de/a/ta/tb`).

## Decisiones y límites (Fase 9)
- Probado solo con Luau (lógica, solver cruzado con Python en 714 muestras, mocks de Roblox) y Blender (storyboards). **No probado en Roblox Studio.** Los mocks de CFrame/Vector3 solo modelan lo que usa el binding.
- **C18/C19 «interior del Calderón»**: no hay zona ni anclas reales del interior; se usa el Escenario en estado 0 (fieltro gris) con cielo «cosmos». Es una propuesta. En C19 el último plano vuelve al Escenario en estado 5.
- **FB**: el inserto del Eco (`Camara_Contra_Campana`, Eco en modo final B) durante el silencio dirigido es una **propuesta editorial** (el guion no lo pide).
- **C11**: el recuerdo se marca con `mundo.sepia`; las hojas lo pasan a sepia en 2D; en el juego hace falta un post-proceso (ColorCorrection).
- **C15**: Batuta y Sordina viven dentro de los murales (sus clips se atan, pero no se dibujan en 3D). El plano del mural 6 usa la cámara real, y la campana tapa parte del mural.
- **C16**: el plano del techo usa `Camara_Techo` (mira hacia arriba) y se etiqueta CONTRA, aunque el evento del índice se llame `picado_techo_se_derrite`.
- **C20/FB**: el coro de golems se muestra en el Teclado (`vivos=hasta25`), porque en el Escenario rodea el podio y tapa a Batuta en todos los planos frontales.
- Maquetas (marcadores, no modelos): Tictac (cuerpo de latón + ojo), la luz de C18, la cuerda de la línea, la silueta dorada. VFX no dibujados: anillos de vibración (solo los muestra la zona), pulsos de luz, fieltro que cae, lluvia gris, pinta_gris, ondas del eco, polvo.
- Tolerancia de atadura ≤ 1 golpe (máximo en las escenas nuevas: 0.667, en C13 y C16). Sin excepciones de fov: las anclas reales usadas traen fov 42–64.
- Cuando el reparto camina (Sordina en C13/C19/FB, Cantera en C14, Lucero/Pinta en C20) la posición es lineal entre anclas; el juego debe moverlos con sus clips de caminar.

## Por programar
Conectar `Mundo.desdeLobby` con los Attachment de `ConstruirLobby1/2`; llamar `EC.conClips` desde las escenas de clips; aplicar `plano.mundo` (estado del lobby, `subsuelo`, `sepia`, `vivos`) con `Lobby1Logica/Lobby2Logica.aplicarProgreso`; colocar y mover el reparto según `D.REPARTO`; sustituir las anclas `Esc_*` por las reales (sobre todo un interior real del Calderón para C18/C19); post-proceso sepia; VFX; modelo de Tictac; probar en Roblox Studio.

## Regenerar
`python3 _gen/lua_datos.py; python3 _gen/armar_test.py; luau test_escenas.luau; python3 _gen/frames.py poses; python3 _gen/frames.py escenas; bash _gen/render_frames.sh $(cat _tmp/esc/lista.txt | xargs -n1 basename | sed s/.json//); python3 _gen/hojas.py; python3 _gen/docs.py; python3 _gen/zips.py`
