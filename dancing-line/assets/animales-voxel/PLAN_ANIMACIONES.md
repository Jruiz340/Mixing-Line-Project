# PLAN_ANIMACIONES — Pack de animaciones de los 62 animales voxel (Mixing Line)

Plan de trabajo para implementar en Roblox Studio. Todo lo de Roblox está listo para copiar; este documento explica
qué es cada cosa, cómo se conecta a `LobbyFauna.luau` y cómo probarlo.

## 1. Qué hay en el pack

| Ruta (zip) | Destino en Roblox | Qué es |
|---|---|---|
| `roblox/AnimalesData.lua` | `ReplicatedStorage/Animales/AnimalesData` (ModuleScript) | Geometría de las 62 especies, **rig v2** (pivotes, padres, grupos) |
| `roblox/ConstruirAnimal.lua` | `ReplicatedStorage/Animales/ConstruirAnimal` | Construye el modelo: `Raiz` anclada + Motor6D por grupo + piezas soldadas |
| `roblox/AnimalAnimator.lua` | `ReplicatedStorage/Animales/AnimalAnimator` | **Motor de animación (cliente)** |
| `roblox/Clips/<especie>.lua` (62) | `ReplicatedStorage/Animales/Clips/<especie>` | Clips horneados por especie (datos, sin lógica) |
| `roblox/Clips/Indice.lua` | `ReplicatedStorage/Animales/Clips/Indice` | Lista de clips, idles, velocidades y arquetipo por especie |
| `roblox/PruebaAnimaciones.client.lua` | `StarterPlayerScripts` en un **lugar de prueba** | Saca las 62 especies y recorre todos sus clips |
| `_gen/*.py` | (no va a Roblox) | Generador: plantillas por arquetipo, QA, escritura Lua, previews Blender |
| `datos/resumen_clips.json` | (no va a Roblox) | Resumen máquina: clips, idles y velocidades por especie |

Con Rojo: carpeta `ReplicatedStorage/Animales/` con esos nombres (sin `.lua` en el nombre del módulo; `Clips` es una carpeta).

## 2. Rig v2 (recordatorio)
`Raiz` (Part invisible, **anclada**, en el suelo, PrimaryPart) → `Motor_body` → `Pivote_body` → resto de grupos:
`neck`, `head` (→ `earL`, `earR`, `jaw`), `leg1..leg4` (1 = delantera izq., 2 = delantera der., 3/4 = traseras), `wingL/R`,
`jawL/R` (pinzas del escorpión), `tail` (→ `tail2`). Ejes del animal: Y arriba, mira a **−Z**, su derecha es +X.
`Motor6D.C0` = desplazamiento desde el pivote padre, `C1` = identidad, así que **`Transform` está en los ejes del animal**:
`Transform = CFrame.new(px,py,pz) * CFrame.fromEulerAnglesXYZ(rx,ry,rz)`.
Signos: +rx en pata adelanta el pie; +rx en cabeza levanta el morro; +ry gira el morro a la izquierda (−X);
+rz sube el lado +X; en una cola (larga en Z) +rx la **baja**; `wingR` rz +90 abre el ala, `wingL` −90.

## 3. Formato de los clips
```lua
clips["caminar"] = {dur = 0.83, bucle = true, capa = "base",
  meta = {velocidad = 1.41, marcha = "paso"},
  pistas = { leg1 = { rx = {t = {...}, v = {...}, e = {...}} , py = {...} }, body = {...} } }
clips["idle"] = "flotar"   -- alias (string)
```
- `t` normalizado 0..1 (tiempo real = t·dur), `v` en **grados** (rx/ry/rz) o **studs** (px/py/pz), relativo a la pose de reposo.
- `e` = índice de easing por clave (1 Linear, 2 Constant, 3 Sine.InOut, 4 Sine.In, 5 Sine.Out, 6–8 Quad, 9–11 Cubic,
  12–14 Quart, 15–17 Back, 18 Elastic.Out, 19 Bounce.Out; en cada familia InOut/In/Out). Rige el tramo que **empieza** en
  esa clave (convención de Roblox Pose). Sin `e` = todo Linear (pistas muestreadas a ~30 Hz y simplificadas).
- Bucle: del último valor vuelve al primero con el easing de la última clave. No bucle: antes/después se mantiene el extremo.
- Fórmulas de easing = `TweenService:GetValue` (en `AnimalAnimator.ease`).
- `meta`: `velocidad` (studs/s a ritmo 1), `giro` (°/s de los giros en el sitio), `marcha`, `siguiente` (clip que encadena),
  `aditivo` (se suma), `salto`, `aereo`, `altura` (vuelo: el cuerpo va a esa altura sobre la Raiz), `medio` ("agua"),
  `rodar` (radio: el motor suma rx = −distancia/radio), `bpm`/`tiempos` (baile), `evento` ({["0.30"] = "agarrar"}),
  `desde` (pose de la que parte, p. ej. "sentado"), `nota`.

### Nombres comunes (API igual para todos)
`idle`, `caminar`, `correr` (+`trotar` en cuadrúpedos), `girar_izq/der`, `echarse`→`echado`→`levantarse`,
`dormirse`→`dormir`→`despertar`, `sentarse`/`sentado`/`levantarse_sentado` (los que se sientan), `comer`, `mirar_jugador`,
`feliz` (caricia), `comer_mano` (le das de comer), `asustado`, `bailar`, 3–7 `idle_*` aleatorios.
Montables (caballo, mustang, camello, elefante, reno): `montado_caminar`, `montado_trote`, `montado_galope`, `frenar`,
`listo_montar`, `montar` (+`encabritarse` caballo/mustang/reno). Voladoras (loro, tucán, buitre, mariposa): `despegar`,
`volar`, `planear`, `aterrizar`. Nadadoras (koi, foca, pato, patito, pingüino): `nadar`, `flotar`.

## 4. Motor: `AnimalAnimator`
Capas: **base** (bucle con fundido cruzado y ritmo = velocidad real / velocidad del clip, limitado ×0.5–×2) → **acción**
(sustituye solo los canales que toca, entra/sale con peso, encadena `siguiente`) → **aditiva** (`menear_cola`, `jadear`,
`rumiar`, `abanicar_orejas`, `cola_viva`) → **procedural**: respiración (2.7 s × escala de la especie; más lenta y amplia
dormido, rápida corriendo), mirar al jugador con muelle crítico (yaw ±60°, pitch −30/+20°; 40 % cuello / 60 % cabeza),
muelles de cola/orejas/alas por aceleración, inclinación en curvas (±12°), parpadeo (escala Y de `ojo_*`/`brillo_*`),
gestos al azar (sacudida de oreja, coletazo) y rodar (rodadora, erizo/armadillo en bola).
Escribe `Motor6D.Transform` en `RunService.PreSimulation`. Todas las `Raiz` se mueven juntas con `workspace:BulkMoveTo`.

```lua
local AA = require(ReplicatedStorage.Animales.AnimalAnimator)
local gestor = AA.gestor()                 -- una vez por cliente
local a = gestor:agregar(modelo, {semilla = 12})
a:mover(cframeRaiz, velocidad, velGiroGradosSeg)  -- cada frame desde la IA; elige idle/caminar/trotar/correr/girar
a:mirar(posicionCabezaJugador)  -- o nil
a:accion("feliz")               -- {fundido=, ritmo=, mantener=true (no sale sola), alTerminar=fn}
a:detenerAccion(0.25)
a:aditivo("menear_cola", 1)     -- peso 0 para quitarlo
a:bailar(128)                   -- bailar al bpm de la canción (el clip dura 2 tiempos a 120 bpm)
a.montado = true                -- usa montado_* para la locomoción
a.medio = "agua" | "aire"       -- usa nadar/flotar o volar; a.planear = true para planear
a:accionLobby("sleep")          -- acciones de LobbyFauna -> clip (AA.ACCIONES_LOBBY)
-- Autónomo (sin IA propia): el servidor solo manda semilla + área
AA.poblar(gestor, {{"vaca", 4}, {"gallina", 2}}, semilla, {centro = Vector3, radio = 30}, carpeta)
```
Cerebro autónomo (`a:cerebro(area, semilla)`): pasea a puntos al azar (20 % corriendo), giro limitado, idles aleatorios
cada 4–10 s sin repetir, escalera idle → sentarse → echarse → dormirse si lleva quieto y nadie cerca, despierta
(`despertar` → `levantarse`) si un jugador entra en 12 studs, mira al jugador a menos de 16 studs.

LOD (`AA.LOD`): < 35 studs cada frame (60 Hz, con procedural), < 70 a 30 Hz, < 140 a 10 Hz (sin procedural), más lejos congelado
(el cerebro sigue moviendo la posición).

## 5. Integración en `LobbyFauna.luau` (StarterPlayerScripts)
La IA actual (modos herd/follow/circle/hunter/shepherd/roll, overrides de AnimalEventsClient, caricias, burbujas) **se queda**.
Se sustituye solo el cuerpo (`newBody` + `S[kind].build`) y la función `pose(a, t)`. Los nombres de especie coinciden con los 62.
1. Requerir `ConstruirAnimal` y `AnimalAnimator`; crear `local gestor = AnimalAnimator.gestor()` en `LobbyFauna.create`.
2. En `spawn(kind, …)`: si `AnimalesData[kind]` existe, `local m = CA.construir(kind, CFrame.new(a.pos), folder)`,
   `a.anim = gestor:agregar(m, {semilla = …})`, y usar `m.PrimaryPart` donde hoy se usa `b.main` (ProximityPrompt, burbuja,
   `a.top = m:GetExtentsSize().Y`). Los `noob` siguen con su cuerpo actual.
3. Sustituir `pose(a, t)` para los animales con `a.anim`: calcular el CFrame como hoy (suelo `Lobby.groundY`, `a.liftY`,
   `a.yaw`, `a.hidden`), y llamar `a.anim:mover(cf, a.speedNow, giro)` con `giro = deg(Δyaw/dt)`. No meter sus piezas en
   `moveParts` (el gestor ya hace BulkMoveTo de la Raiz). Quitar el `extra`, `graze`, `flap`, `wag` manuales para estos.
4. `startAction`: además de lo que hace, `a.anim:accionLobby(kind)`; al acabar (`now > untilT`) `a.anim:detenerAccion()`
   y, si era sleep/lie/sit, encadenar `despertar`/`levantarse`/`levantarse_sentado`.
5. Modos: `circle` → `a.anim.medio = "aire"` (mariposas: la Raiz ya va a la altura de vuelo; aves: `volar`/`planear` llevan
   la altura en el cuerpo, ver `meta.altura`), koi/pato en laguna → `medio = "agua"`; `roll` (rodadora) → solo `mover`
   (el clip `rodar` gira por distancia); pingüino en hielo con `a.slide` → `accion("deslizar")` en vez del `extra`.
6. Caricia (`self.pet`) → `a.anim:accion("feliz")`; perros además `aditivo("menear_cola", 1)` unos segundos.
   Dar de comer (AnimalEventsClient) → `accion("comer_mano")`. Huir (`a.fleeing`) → `accion("asustado")` y luego correr.
7. `setPlayer` → `a.anim:mirar(posCabezaJugador)` a los cercanos (o dejar que lo haga el cerebro si se usa).
8. Montura (cuando exista): `a.anim.montado = true`, `listo_montar` al acercarse, `montar` al subir, `frenar` al parar.
9. Ritmo: en el lobby, `a.anim:bailar(bpm)` para que todos bailen al compás de la canción activa.
10. Actualizar `LobbyFauna.spec.luau`: que cada especie de `POPULATION` tenga `Clips/<especie>` y `idle/caminar`.

## 6. Presupuesto de rendimiento
- Coste por animal a 60 Hz: ~15–25 pistas evaluadas (búsqueda binaria + easing) + ≤16 escrituras de `Transform`.
  Estimado (sin medir aún en Studio): ~0.01–0.02 ms por animal en LOD0 ⇒ 30 cercanos ≈ 0.5 ms/frame; confirmarlo con el MicroProfiler (paso 7 de la sección 7). Objetivo: **< 1 ms/frame** en móvil.
- La población actual (~190 animales) cae casi toda en LOD2/congelado; LOD0 son solo los de < 35 studs.
- Sin físicas: piezas Massless, sin colisión, `CanQuery/CanTouch` falsos; la Raiz anclada se mueve con BulkMoveTo.
- Memoria: 2.3 MB de datos de clips en total (13–53 KB por especie), se cargan bajo demanda (`AA.datos`).
- Si hace falta: subir el umbral de LOD0, apagar procedural en LOD1 (ya está) o limitar a 24 animales en LOD0.

## 7. Lista de comprobación (lugar de prueba)
1. Copiar los módulos (sección 1) y `PruebaAnimaciones.client.lua`; Play: aparecen 62 animales con etiqueta `especie · clip`.
2. Cada animal recorre todos sus clips sin errores en la salida; ninguna pieza se separa del cuerpo.
3. Marchas: pies sin hundirse ni flotar, orden de pisadas correcto (paso lateral; ambladura en camello/camellito/jirafa;
   galope transversal en montables), cola y orejas con retraso.
4. `echarse` → `echado` → `levantarse` y `dormirse` → `dormir` → `despertar` encadenan sin saltos.
5. Tecla **B**: todos bailan a 128 bpm al mismo compás. Tecla **N**: siguiente clip. Tecla **M**: modo autónomo (pasean,
   idles aleatorios, se echan/duermen y despiertan al acercarte, te miran).
6. Parpadeo y respiración visibles de cerca; a > 140 studs se congelan.
7. MicroProfiler: el trabajo de `PreSimulation` del gestor < 1 ms con 62 animales cerca.
8. Integrado en el lobby: caricia → `feliz`, comer → `comer_mano`, mariposas/aves en círculo vuelan, koi nadan, rodadoras ruedan.

## 8. Tabla de clips por especie
(nº total con alias; idles = pool del programador aleatorio; velocidades caminar / correr en studs/s; específicos = clips
propios además de los comunes). Total: **1696 clips en 62 especies**.

| Especie | Arquetipo | Clips | Idles | Vel. | Específicos |
|---|---|---|---|---|---|
| ardilla | erguido | 21 | 4 | 2.0 / 7.8 | comer_nuez |
| armadillo | pequeno | 28 | 6 | 0.5 / 3.0 | bola, desenrollarse, hacerse_bola, rodar_bola |
| avestruz | ave_zancuda | 23 | 5 | 3.8 / 21.8 | pavonear |
| buitre | ave_voladora | 27 | 6 | 1.4 / 5.6 | alas_al_sol |
| caballo | montura | 33 | 8 | 1.4 / 10.5 | encabritarse, patear_suelo, resoplar |
| cabra | ungulado | 29 | 6 | 1.0 / 9.3 | balar, topetazo |
| camellito | ungulado | 25 | 5 | 1.7 / 15.4 | rumiar, tropezar |
| camello | montura | 30 | 6 | 1.2 / 10.9 | rumiar |
| capibara | ungulado | 27 | 6 | 0.7 / 6.5 | relax_zen |
| cebra | ungulado | 27 | 6 | 1.4 / 9.4 | alerta, patear_suelo, resoplar |
| cerdo | ungulado | 28 | 6 | 0.7 / 6.7 | hozar, revolcarse |
| ciervo | ungulado | 25 | 6 | 1.5 / 10.0 | alerta, patear_suelo |
| conejo | saltador | 30 | 7 | 1.7 / 5.7 | alerta, binky, lavarse_cara |
| correcaminos | ave_zancuda | 23 | 6 | 2.8 / 9.9 | bip_bip |
| coyote | canido | 31 | 6 | 1.0 / 9.2 | abalanzarse, aullar, jadear, menear_cola |
| elefante | montura | 35 | 8 | 1.2 / 10.7 | abanicar_orejas, trompeta |
| elefantito | ungulado | 29 | 6 | 1.2 / 10.8 | abanicar_orejas, trompeta, tropezar |
| erizo | pequeno | 28 | 6 | 0.3 / 1.7 | bola, desenrollarse, hacerse_bola, rodar_bola |
| escorpion | pequeno | 27 | 7 | 0.7 / 6.0 | aguijon, cola_viva, pinzas |
| fenec | canido | 30 | 6 | 0.9 / 7.6 | abalanzarse, jadear, menear_cola |
| foca | acuatico | 24 | 4 | 0.9 / 1.4 | aplaudir, equilibrio_pelota |
| gallina | ave_corral | 24 | 6 | 1.5 / 3.9 | poner_huevo |
| gato | felino | 29 | 7 | 0.8 / 7.0 | acicalarse, amasar |
| grulla | ave_zancuda | 23 | 5 | 2.7 / 12.5 | danza_grulla |
| jabali | ungulado | 29 | 7 | 0.8 / 7.5 | hozar, revolcarse |
| jaguar | felino | 29 | 6 | 1.0 / 9.4 | acecho, rugir |
| jirafa | ungulado | 25 | 6 | 1.8 / 15.0 | alerta, comer_arbol |
| koi | acuatico | 22 | 3 | 1.2 / 4.5 | — |
| lagartija | pequeno | 26 | 8 | 1.1 / 3.0 | flexiones, tomar_sol |
| leon | felino | 29 | 6 | 1.1 / 10.0 | acecho, rugir |
| leona | felino | 29 | 6 | 1.1 / 9.5 | acecho, rugir |
| liebre | saltador | 30 | 7 | 1.8 / 6.0 | alerta, binky, lavarse_cara |
| longhorn | ungulado | 27 | 6 | 1.1 / 9.3 | patear_suelo, rumiar, topetazo |
| loro | ave_voladora | 26 | 5 | 1.5 / 4.9 | — |
| mariposa | insecto | 25 | 3 | 1.5 / 4.0 | posada |
| mono | pequeno | 29 | 7 | 1.3 / 11.9 | aplaudir, rascarse_cabeza |
| mustang | montura | 33 | 8 | 1.4 / 10.6 | encabritarse, patear_suelo, resoplar |
| nu | ungulado | 28 | 6 | 1.3 / 10.9 | alerta, patear_suelo, rumiar, topetazo |
| osezno | oso | 29 | 6 | 0.8 / 6.7 | pararse, tropezar |
| oseznopolar | oso | 29 | 6 | 0.8 / 6.8 | pararse, tropezar |
| oso | oso | 28 | 6 | 1.0 / 9.3 | pararse |
| osopolar | oso | 28 | 6 | 1.1 / 9.7 | pararse |
| oveja | ungulado | 25 | 5 | 1.1 / 9.9 | balar, esquilada |
| panda | oso | 30 | 7 | 1.0 / 9.3 | comer_bambu, pararse, rodar_espalda |
| pandita | oso | 31 | 8 | 0.8 / 6.7 | comer_bambu, pararse, rodar_espalda, tropezar |
| patito | ave_corral | 25 | 5 | 1.1 / 3.5 | zambullirse |
| pato | ave_corral | 25 | 5 | 0.9 / 3.9 | zambullirse |
| perro | canido | 33 | 8 | 0.8 / 7.4 | abalanzarse, aullar, jadear, menear_cola, reverencia_juego, traer_palo |
| pinguino | ave_corral | 26 | 5 | 0.6 / 1.1 | deslizar, tirarse_panza |
| pollito | ave_corral | 23 | 6 | 1.5 / 3.9 | — |
| rana | saltador | 26 | 8 | 2.1 / 7.1 | atrapar_mosca, croar |
| reno | montura | 34 | 7 | 1.4 / 10.7 | alerta, encabritarse, patear_suelo, resoplar |
| rinoceronte | ungulado | 26 | 6 | 0.9 / 7.3 | patear_suelo, topetazo |
| rodadora | planta | 22 | 3 | 2.2 / 6.0 | rodar, saltito |
| serpiente | reptil | 22 | 4 | 1.4 / 3.2 | atacar, cascabel |
| suricata | erguido | 22 | 5 | 2.7 / 8.0 | excavar, tomar_sol, vigilar |
| tanuki | pequeno | 28 | 7 | 0.7 / 6.1 | tambor_barriga |
| tortuga | pequeno | 27 | 6 | 0.5 / 2.8 | esconderse, escondida, salir |
| tucan | ave_voladora | 26 | 5 | 1.3 / 4.3 | — |
| vaca | ungulado | 26 | 7 | 1.1 / 8.9 | ordeno, rumiar |
| zorro | canido | 31 | 6 | 0.9 / 8.5 | abalanzarse, aullar, jadear, menear_cola |
| zorroartico | canido | 31 | 6 | 0.9 / 8.3 | abalanzarse, aullar, jadear, menear_cola |
## 9. Cómo se generaron (por si hay que cambiar algo)
`_gen/construir.py [especies…]` regenera `roblox/Clips/*.lua` y `datos/resumen_clips.json`. Plantillas: `cuadrupedo.py`
(marchas con pisadas exactas `plantar`, poses resueltas con la geometría real: echado, sentado, comer, encabritado),
`especiales.py` (clips por especie), `aves.py`, `otros.py`. `qa_todos.py` comprueba suelo (nada se hunde ni flota salvo saltos).
`secuencia.py` replica el motor (fundidos + procedural) y `previa.py`/`blender_anim.py` renderizan previews en Blender 4.2.
Referencia de calidad: `../notas_trailers.md` (tiempos/ángulos de Actions & Stuff) y `../investigacion-animaciones.md`.

## 10. Compromisos conocidos
- Patas rígidas (sin rodilla): en galope el cuerpo baja algo y el pivote de la pata se ajusta unos centímetros para que la
  pezuña quede en el suelo. Pingüino: patas mínimas, su avance tiene algo de patinaje aceptado.
- Por encima de ×2 de la velocidad del clip la Raiz patina un poco (el ritmo se limita a ×2).
- Pistas con varias capas se guardan muestreadas a ~30 Hz en Linear (el easing original queda horneado en los valores);
  las de una sola capa conservan su easing por clave.
- Rodadora: no come ni duerme de verdad (clips de marcador para la API común). Mariposa/koi: altura/profundidad la pone
  la Raiz (atributos HoverHeight/SwimDepth); las aves voladoras llevan la altura dentro del clip.
- `rodar` y el parpadeo solo existen en el motor (procedural), no en los datos.

## 11. Pendiente para después
- Previews por arquetipo y reel de presentación (45–60 s) — hay 4 de prueba en `previews/` (caballo, gallina, perro, vaca).
- Exportación a KeyframeSequence `.rbxmx` para los montables (opción `ExportarKeyframeSequences`).
- Iteración cuadro a cuadro de suavidad sobre previews de todas las especies.
