# Genera IMPLEMENTACION.md y LISTO.txt a partir de modelo/resumen_camaras.json (salida de hojas.py) y del resultado de la prueba.
import json, os, re, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import escenas_datos as D
R = D.RAIZ; res = json.load(open(f"{R}/modelo/resumen_camaras.json"))
env = dict(os.environ, PATH=os.environ["PATH"] + ":/workspace/tools")
t = subprocess.run(["luau", "test_escenas.luau"], cwd=R, capture_output=True, text=True, env=env); salida = (t.stdout + t.stderr).strip().splitlines()[-1]
ncomp = int(re.search(r"(\d+) comprobaciones, (\d+) fallas", salida).group(1)); nfall = int(re.search(r"(\d+) fallas", salida).group(1))
nesc = len(D.PUNTOS); tot_planos = sum(v["planos"] for k, v in res.items())
fil = []; filtxt = []
for k in ["C00", "C01", "C02", "C03", "C04", "C05", "C06", "C07", "C08", "C09"]:
    v = res[k]; extra = f" (+{v['variantes']} variantes por datos, {v['ataduras_variantes']} ataduras, máx {v['err_max_variantes']:g})" if k == "C04" else ""
    fil.append(f"| {k} | {v['titulo']} | {v['bpm']} | {v['dur']} s | {v['golpes']} | {v['planos']} | {v['ataduras']} | {v['err_max']:g}{extra} |")
    filtxt.append(f"  {k}  {v['planos']:>2} planos · {v['golpes']:>2} golpes · {v['bpm']} bpm · {v['dur']:>2} s · {v['ataduras']} ataduras (máx {v['err_max']:g} golpe){extra}")
tabla = "\n".join(fil)
md = f"""# Fase 8 · Cámaras de las escenas C00–C09 (Actos I y II)

Una cámara de cine para cada escena, con keyframes por golpe, **atada al índice de clips** (`EscenasClips`) y a las **anclas del lobby**.
{tot_planos} planos (9 escenas + plantilla C04 de 4 planos, que se instancia 25 veces por datos). Formato de la biblia 12.4.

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
local resolver = Mundo.nuevo({{ escenario = ZonaEscenarioData, teclado = ZonaTecladoData, calderon = CalderonData, mirador = ZonaMiradorData }}, Datos)

-- solo cámara (reloj propio):
local ctrl = EC.reproducir("C03", {{ resolver = resolver, ignorar = {{ personajes }}, alTerminar = function() end }})

-- cámara + clips juntos (la cámara resincroniza sus cortes con los eventos de los clips):
local ctrl = EC.conClips("C03", actores, Sombra.escena, {{ resolver = resolver }})      -- o GolemHistoria.escena
-- C04: EC.reproducir("C04:manglar", ...) instancia la plantilla con los datos del golem «manglar»
```
Opciones de `EC.reproducir`: `resolver` (obligatorio), `velocidad`, `ignorar`, `alPlano(i, plano)`, `alTerminar()`, `padreGui`, `saltar` (true), `saltarSeg` (1.0).
`ctrl`: `paso(dt)` (si se usa `EscenaRunner.jugar` a mano), `alEvento(ev, valor)`, `alAccion(pj, clip)`, `saltar()`, `cancelar()`, `tiempo()`, `estado()`.

## Formato de un plano (en `EscenasData.ESCENAS[id].planos`)
`t` y `dur` en **golpes** de la escena (el corte cae en el golpe, `bpm` de la escena); `plano` = PG PM PP CONTRA PICADO DOLLY ORBITA PAN RESPIRO; `sujeto` = ancla a mirar; `fov`; mov.
Extensiones (todas opcionales): `cam` / `entre` (ancla de cámara: pos, mira, fov; `entre` = segunda ancla, interpola), `dist` (m horizontal), `alto` (altura de la cámara respecto de la ancla), `dy` (altura del punto mirado sobre la ancla), `az` (giro en grados alrededor del sujeto),
`dolly {{d1,d2}}`, `orbita {{grados,sube}}`, `sigue {{a}}`, `pan {{a,k}}`, `shake {{t,amp,dur}}`, `roll`, `fovFin`, `lineal`, `mundo` (estado del lobby que debe mostrarse), `nota`, y la atadura `ata = {{ ev, valor }}` (evento del índice) o `{{ pj, clip }}` (acción).
La cámara se pone **delante del sujeto**, siguiendo su `mira` (o +Z si no tiene) y girada `az`.

## Reglas que comprueba `revisar` (y la prueba)
plano ≥ 4 golpes · DOLLY ≥ 8 golpes · fov 35–65 · roll ≤ 3° · cortes en golpe entero, planos contiguos que cubren la escena · temblor ≤ 0.3 s y solo en C04 · **cada corte a ≤ 1 golpe** de la pista del índice a la que está atado (`ata`).
Excepción de fov: la ancla real `Camara_PP_Libreto` (Lobby 1) trae fov 32; en C02 plano 4 se fuerza 36.

## Atadura al índice de clips
`modelo/indice_C00_C09.json` es el volcado del índice real (`EscenasClips`). Cada plano cuelga de una pista: un evento `camara`, el inicio de un clip (`pj`,`clip`) u otro evento (sonido/vfx/modelo). En ejecución, `alEvento(ev, valor)` y `alAccion(pj, clip)` **resincronizan** el reloj de la cámara al inicio del plano si se desvía más de 1 golpe.

## Resumen por escena
| Escena | Título | bpm | dur | golpes | planos | ataduras | err máx (golpes) |
|---|---|---|---|---|---|---|---|
{tabla}

## Anclas
- Reales (Lobby 1/2): `escenario:Camara_*`, `teclado:Camara_*`, `mirador:*`, `Calderon_Punto`, `PuntoNPC_*`, `Nota_NN`, `Golem_<clave>`… en la composición (Teclado yaw 180° en (0,0,60); Calderón (0,42,-85); Mirador (150,35.6,40) yaw 50.2°; Muelle (-170,0,70) yaw 90°; Foso/Eco bajo el Escenario).
- Propias `Esc_*` (**{nesc} puntos, PROPUESTA** en coordenadas de mundo): fuente, cerezo, cañón, cable, espiral, línea que entra, Sordina (telón y manos), PG del Teclado, etc. El lobby real ya tiene varios: sustituir por sus posiciones reales (cambiar `EscenasData.PUNTOS` o pasar los `Attachment` con `Mundo.desdeLobby`).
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
"""
open(f"{R}/IMPLEMENTACION.md", "w").write(md)
lt = f"""FASE 8 · CÁMARAS A (C00–C09) · LISTO  (cámaras de cine con keyframes por golpe, atadas al índice de clips y a las anclas del lobby)

ENTREGA (entrega/)
  escenas-a.zip              roblox/ (EscenasData, EscenasMundo, EscenaRunner, EscenaCamara), modelo/ (índice, resumen), _gen/ (generadores y pruebas), test_refs/, IMPLEMENTACION.md, LISTO.txt, test_escenas.luau
  escenas-a-storyboards.zip  previews/ (JPG verticales para móvil, 2.35:1, 1 hoja por 4 planos + 2 hojas con los 25 despertares de C04)

CONTENIDO (por escena)
{chr(10).join(filtxt)}
  Total {tot_planos} planos · anclas propias Esc_* {nesc} (PROPUESTA) · 25 variantes de C04 por datos

PRUEBAS
  luau test_escenas.luau -> {ncomp} comprobaciones, {nfall} fallas (datos, reglas 12.4, anclas contra los Data reales de las zonas, ataduras al índice real, solver Lua cruzado con Python en 444 muestras, 25 variantes de C04, resincronización, binding con mocks)
  luau-analyze roblox/*.lua -> solo avisos de globales/tipos de Roblox
  NO probado en Roblox Studio. Los mocks de CFrame/Vector3 solo modelan lo que usa el binding.

NOTAS
  Anclas Esc_* = propuesta (el lobby real ya tiene fuente, cerezo, cañón…). Las Camara_* del Calderón están bajo tierra: no se usan. Camara_PG_Teclado cae dentro del Escenario: C03 usa Esc_PG_Teclado.
  Tolerancia de atadura ≤ 1 golpe (C02 plano 3 = 1.0). Excepción de fov: Camara_PP_Libreto (32) se fuerza a 36.
  C04 usa las anclas Golem_<clave> del Teclado como lugar provisional. Maquetas y VFX: ver IMPLEMENTACION.md.

REGENERAR: python3 _gen/lua_datos.py; python3 _gen/armar_test.py; luau test_escenas.luau; python3 _gen/frames.py escenas; python3 _gen/frames.py variantes; bash _gen/render_frames.sh <nombres>; python3 _gen/hojas.py; python3 _gen/docs.py; python3 _gen/zips.py
"""
open(f"{R}/LISTO.txt", "w").write(lt); print(salida, "| docs ok")
