# Fase 8 · Cámaras de las escenas C00–C09 (Actos I y II)

Una cámara de cine para cada escena, con keyframes por golpe, **atada al índice de clips** (`EscenasClips`) y a las **anclas del lobby**.
52 planos (9 escenas + plantilla C04 de 4 planos, que se instancia 25 veces por datos). Formato de la biblia 12.4.

## Archivos (roblox/)
| Módulo | Qué hace |
|---|---|
| `EscenasData.lua` | Datos (generado por `_gen/lua_datos.py`): `PLANOS` (valores por defecto por tipo), `PUNTOS` (anclas `Esc_*`), `ESCENAS` C00–C03 y C05–C09, `PLANTILLA_C04`, `DESPERTAR` (25), `CABLE`. |
| `EscenasMundo.lua` | Puro. Resuelve anclas en el marco de **mundo** (origen = Escenario, +Z hacia la plaza): `Mundo.nuevo(zonas, EscenasData)` con los Data de las zonas, o `Mundo.desdeLobby(buscar, EscenasData)` con el lobby ya construido. |
| `EscenaRunner.lua` | Puro (sin APIs de Roblox, se prueba con Luau). Solver determinista: `compilar`, `solve`, `camara(c, t, resolver)`, `revisar`, y el reproductor `jugar` con `paso/alEvento/alAccion/saltar/cancelar`. |
| `EscenaCamara.lua` | Enlace con `workspace.CurrentCamera`: Scriptable, RenderStepped, letterbox 2.35:1 (entra y sale en 0.5 s), colisión por raycast, «mantener para saltar» (1 s), restaura la cámara. |

## Uso
```lua
local EC = require(script.Parent.EscenaCamara)
local Mundo = require(script.Parent.EscenasMundo)
local Datos = require(script.Parent.EscenasData)
local resolver = Mundo.nuevo({ escenario = ZonaEscenarioData, teclado = ZonaTecladoData, calderon = CalderonData, mirador = ZonaMiradorData }, Datos)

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
plano ≥ 4 golpes · DOLLY ≥ 8 golpes · fov 35–65 · roll ≤ 3° · cortes en golpe entero, planos contiguos que cubren la escena · temblor ≤ 0.3 s y solo en C04 · **cada corte a ≤ 1 golpe** de la pista del índice a la que está atado (`ata`).
Excepción de fov: la ancla real `Camara_PP_Libreto` (Lobby 1) trae fov 32; en C02 plano 4 se fuerza 36.

## Atadura al índice de clips
`modelo/indice_C00_C09.json` es el volcado del índice real (`EscenasClips`). Cada plano cuelga de una pista: un evento `camara`, el inicio de un clip (`pj`,`clip`) u otro evento (sonido/vfx/modelo). En ejecución, `alEvento(ev, valor)` y `alAccion(pj, clip)` **resincronizan** el reloj de la cámara al inicio del plano si se desvía más de 1 golpe.

## Resumen por escena
| Escena | Título | bpm | dur | golpes | planos | ataduras | err máx (golpes) |
|---|---|---|---|---|---|---|---|
| C00 | Apertura: «La nota última» | 120 | 30 s | 60 | 8 | 7 | 0.4 |
| C01 | La plaza gris | 120 | 25 s | 50 | 5 | 5 | 0.4 |
| C02 | «Chisss.» | 150 | 20 s | 50 | 6 | 6 | 1 |
| C03 | Primera tecla | 120 | 25 s | 50 | 6 | 6 | 0 |
| C04 | Despertar de un golem (plantilla; 25 variantes por datos) | 150 | 14 s | 35 | 4 | 4 | 0 (+25 variantes por datos, 100 ataduras, máx 0) |
| C05 | El primer Dúo | 120 | 25 s | 50 | 5 | 4 | 0.2 |
| C06 | Primer Pulso | 120 | 30 s | 60 | 4 | 4 | 0 |
| C07 | Una silueta | 150 | 15 s | 38 | 4 | 3 | 0.25 |
| C08 | La cabina | 120 | 20 s | 40 | 6 | 6 | 0 |
| C09 | Cabina llena | 120 | 25 s | 50 | 4 | 4 | 0 |

## Anclas
- Reales (Lobby 1/2): `escenario:Camara_*`, `teclado:Camara_*`, `mirador:*`, `Calderon_Punto`, `PuntoNPC_*`, `Nota_NN`, `Golem_<clave>`… en la composición (Teclado yaw 180° en (0,0,60); Calderón (0,42,-85); Mirador (150,35.6,40) yaw 50.2°; Muelle (-170,0,70) yaw 90°; Foso/Eco bajo el Escenario).
- Propias `Esc_*` (**31 puntos, PROPUESTA** en coordenadas de mundo): fuente, cerezo, cañón, cable, espiral, línea que entra, Sordina (telón y manos), PG del Teclado, etc. El lobby real ya tiene varios: sustituir por sus posiciones reales (cambiar `EscenasData.PUNTOS` o pasar los `Attachment` con `Mundo.desdeLobby`).
- Las `Camara_*` del Calderón quedan **bajo tierra** en la composición actual: no se usan (se usa `Calderon_Punto` con CONTRA).
- `Camara_PG_Teclado` cae dentro del Escenario en la composición actual: C03 usa `Esc_PG_Teclado`.
- C04 usa las anclas `Golem_<clave>` del Teclado como lugar provisional del golem (el lugar real del nivel no está aún).

## Límites conocidos
- Probado solo con Luau (lógica, solver cruzado con Python en 444 muestras, binding con mocks de Roblox) y Blender (storyboards). **No probado en Roblox Studio.**
- Los mocks de CFrame/Vector3 solo modelan lo que usa el binding.
- Las maquetas del storyboard (fuente, cerezo, cañón, cable, cabina, 10 golems a escala 0.36) son marcadores; VFX (grieta, luz_off, mancha_de_color, la línea que entra) no se dibujan; la niebla es un volumen de mundo.
- El Mirador (C06) se muestra con `abierta=false` en estado 1.

## Por programar
Conectar `Mundo.desdeLobby` con los Attachment de `ConstruirLobby1/2`; llamar `EC.conClips` desde `Sombra.escena`/`GolemHistoria.escena` (que ya emiten `onEvento`); aplicar `plano.mundo` (estado del lobby) con `Lobby1Logica/Lobby2Logica.aplicarProgreso`; sustituir las anclas `Esc_*` por las reales; sonido del letterbox/transición si se quiere.

## Regenerar
`python3 _gen/lua_datos.py; python3 _gen/armar_test.py; luau test_escenas.luau; python3 _gen/frames.py poses; python3 _gen/frames.py escenas; bash _gen/render_frames.sh $(cat _tmp/esc/lista.txt | xargs -n1 basename | sed s/.json//); python3 _gen/hojas.py; python3 _gen/docs.py; python3 _gen/zips.py`
