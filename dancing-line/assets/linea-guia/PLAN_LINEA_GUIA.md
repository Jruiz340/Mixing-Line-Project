# Línea guía de Mixing Line: plan para Claude

Esta es la guía de giros de Mixing Line, rehecha en el estilo cabaña:
- un trazo punteado de latón sobre la ruta de la solución;
- un recuadro con esquinas de latón y una etiqueta «TOCA» en cada giro;
- un acierto que hace que el recuadro se vuelva oro, crezca y se desvanezca, con destello, onda, chispas y unas esquinitas de latón que saltan;
- un fallo discreto: el recuadro se apaga, tiembla un poco y suelta un soplo gris.

Para el interruptor hay un medallón SÍ/NO, insignia de coste opcional, tooltip de pergamino y una fila para Ajustes.

Todo es original: no hay ningún recurso ni forma copiada del juego de referencia. La interfaz es solo PNG, y en el mundo hay Parts planas con Decal o Texture, BillboardGui y ParticleEmitter.

## En partida: discreta por defecto (modo «equilibrado»)
La hoja enseña las piezas grandes para ver el detalle, pero **jugando la guía no debe estorbar**. Los valores por defecto de `LineaGuiaConfig` son estos:

| Qué | Por defecto | Clave |
|---|---|---|
| Trazo | fino (0.7 studs), ~65 % opaco cerca; se apaga entre 2 y 5 s por delante | `trazo.ancho`, `trazo.transparencia`, `trazo.transparenciaLejos`, `trazo.desvanecerDe/A` |
| Recuadros | solo los **3 próximos giros**, con fundido de 0.25 s al aparecer | `marca.visibles`, `marca.aparecer` |
| Forma del recuadro | **esquinas simples** de latón (`marca_simple_*`); el detallado queda para el preset completo | `marca.detallada` |
| Etiqueta TOCA | **solo en el Tutorial** (y en los niveles que añadáis) y solo sobre el giro siguiente | `etiqueta.niveles = { Tutorial = true }`, `etiqueta.siempre`, `etiqueta.soloLaSiguiente` |
| Acierto | 0.35 s: el recuadro se vuelve oro y crece a ×1.35 mientras se desvanece, con una onda suave y **7 chispas**. **Sin destello** grande en pantalla | `acierto.*` (`destello = false`) |
| Fallo | casi invisible: el recuadro se apaga en 0.3 s; sin temblor, humo ni etiqueta | `fallo.*` |

**Presets** (se llaman una vez, antes de crear la guía, p. ej. al cargar el cliente):
```lua
local GuiaConfig = require(Modules:WaitForChild("LineaGuiaConfig"))
GuiaConfig.aplicar("minimo")    -- modo_minimo
-- GuiaConfig.aplicar("completo") -- el look rico de la hoja
```
- **`minimo`** (modo mínimo):
  - trazo de 0.55 studs al 50 % que desaparece a 3 s;
  - solo el recuadro del giro siguiente (4.2 studs), sin etiqueta ni recuadro de salida;
  - el acierto es solo un pulso del recuadro (0.25 s, ×1.2, sin onda ni chispas).

  Si queréis ofrecérselo al jugador, basta un ajuste más (por ejemplo `settings.guideMode`) que llame a `aplicar` antes de `refreshGuide()`.
- **`completo`**:
  - trazo ancho y opaco, recuadros detallados, TOCA en todos los giros;
  - destello, 14 chispas y esquinitas que saltan;
  - fallo con temblor y soplo.

  Es lo que se ve en la hoja.

Para añadir TOCA en los primeros niveles: `etiqueta.niveles = { Tutorial = true, ["<id del nivel>"] = true }`. El id es el mismo `currentLevelId` que usa LineClient.

## Lo que ya existe en el proyecto (y en lo que se apoya esto)
Leído de `Copia Mixing para Grok/dancing-line/`:

- **No hay camino precalculado** (README, «EL MODELO NUEVO»): el nivel son losas, la salida, la meta y triggers, y el juez es una **simulación determinista** (`Run.luau`, paso fijo `Run.STEP = 1/120`).
- **`level.solution`** guarda los segundos de los toques con que el autor completó el nivel. Lo pone el servidor al verificar. Sin solución no hay guía, igual que ahora.
- **`Run.play(world, taps, limit)`** devuelve `s`, y `s.path` es la lista de puntos del trazo: `{ kind = "start"|"turn"|"air"|"land", pos (Vector3 con Y = 0), y (altura del suelo), t, dir, source = "tap"|"trigger" }`.
- **La guía actual** (`LineClient.client.luau`, `refreshGuide()`, línea ~1782) corre `Run.play(play.world, level.solution, play.length + 5)`, se queda con los puntos `kind == "turn" and source == "tap"` y pone las flechas de `PathBuilder.buildArrows`. **Esta guía usa exactamente los mismos datos**: no se inventa nada.
- **El toque**: `turn()` mete `musicTime() - settings.offset` en `play.taps`. `step()` hace `Run.advance(s, t, play.taps)` y luego `syncTrail(s, false)`, que recorre los puntos nuevos de `s.path`. Ahí se engancha el acierto.
- **El primer toque no gira**: arranca la canción (`handleInput` → `startRun`). Por eso el recuadro de la **salida** (con una mariquita) no se toca y desaparece al arrancar.
- **Interruptor actual**: `settings.guide` se guarda en el servidor (`SetSettings`). Lo cambia `toggleGuide()` desde `home.guideButton` (menú de niveles, a la izquierda de JUGAR), desde `home.profileGuideButton` (Perfil) y con la tecla G. Se decide **antes** de jugar; en la pausa solo se informa.
- **Ventana del toque**: `Config.hitWindow = 0.2`. La lectura de ritmo usa `Run.beatOffset`.
- **Moneda**: las **notas** (`Premium.luau`). Por eso la variante de coste lleva una moneda de nota y no una gema (en el juego los diamantes son coleccionables del nivel).

## Archivos de este paquete
| Archivo | Qué es | Dónde va |
|---|---|---|
| `roblox/LineaGuia.lua` | Módulo cliente: construye trazo y recuadros, los saca de un pool por delante de la línea, juzga y hace los efectos | `src/ReplicatedStorage/DancingLine/LineaGuia.luau` |
| `roblox/LineaGuiaConfig.lua` | Todos los números: imágenes, tamaños, tiempos, look-ahead, ventana, coste, tooltip | `src/ReplicatedStorage/DancingLine/LineaGuiaConfig.luau` |
| `roblox/GuiaBoton.lua` | Medallón SÍ/NO (hover y presionado), insignia de coste, tooltip y fila de ajustes | `src/ReplicatedStorage/DancingLine/GuiaBoton.luau` |
| `roblox/PruebaLineaGuia.client.lua` | Prueba aislada con el Tutorial (no toca LineClient) | `src/StarterPlayer/StarterPlayerScripts/` (solo para probar; luego se borra) |
| `png/` + `png_index.json` | 35 PNG @2x con su medida, ScaleType y SliceCenter | se suben a Roblox |
| `render/` | `linea_guia_mockup.png`, `linea_guia_hoja.png`, `linea_guia_video.mp4` | solo para ver |
| `_gen/` | Los scripts que generan los PNG y las previas (Python + Blender) | — |

Los `.lua` compilan con `luau-compile`. Como el proyecto usa Rojo con `.luau`, solo hay que cambiarles la extensión.

## Paso a paso
### 1. Subir las imágenes
1. En Studio, abre **Asset Manager → Bulk Import** y sube todo `png/` (35 archivos).
2. Copia cada `rbxassetid://…` en `LineaGuiaConfig.imagenes`. Cada clave lleva al lado su PNG.
3. Mientras sigan en `rbxassetid://0` todo funciona, pero sin imagen.

### 2. Sustituir la guía de flechas en `LineClient.client.luau`
Arriba, junto a los otros `require`:
```lua
local LineaGuia = require(Modules:WaitForChild("LineaGuia"))
local GuiaBoton = require(Modules:WaitForChild("GuiaBoton"))
local guia = nil -- LineaGuia de la corrida actual
```
Reemplaza el cuerpo de `refreshGuide()` (~1782). La condición es la misma de ahora:
```lua
local function refreshGuide()
	if guia then guia:destruir(); guia = nil end
	if guideModel then guideModel:Destroy(); guideModel = nil end
	if not (settings.guide and play.world and level and level.solution) then
		return
	end
	local ruta = LineaGuia.rutaDesdeNivel(Run, play.world, level.solution, play.length)
	if not ruta then return end
	guia = LineaGuia.new(workspace, { tema = select(2, Theme.get(level)), activa = true })
	guia:construir(ruta, play.from or 0) -- play.from = segundo del checkpoint al continuar
end
```
- En la limpieza al salir del nivel (~1597, donde está `if guideModel then guideModel:Destroy() end`), añade `if guia then guia:destruir(); guia = nil end`.
- En `step()`, justo después de `Run.advance(s, t, play.taps)` y `syncTrail(s, false)` (~3906): `if guia then guia:actualizar(s.t) end`. Usa **el tiempo de la simulación**, que es el mismo reloj de `level.solution`.
- En `syncTrail` (~1963), dentro de `if p.kind == "turn" then … end`: `if guia and not quiet and p.source == "tap" then guia:alGirar(p) end`.
- Opcional: con la guía encendida el estallido de giro (`spawnBurst`) se suma al destello. Si se ve recargado, sáltalo cuando `guia:alGirar(p)` devuelva `"perfecto"` o `"bien"`.
- `PathBuilder.buildArrows` puede quedarse (no estorba) o borrarse.

### 3. El botón (menú de niveles) y la fila (Perfil)
Cambia `home.guideButton = UI.tile(…)` (~910) por:
```lua
home.guiaBoton = GuiaBoton.crear(home.levelsCanvas, {
	activa = settings.guide, anchor = Vector2.new(1, 0), posicion = UDim2.new(0.5, -132, 0, 380),
	alCambiar = function() toggleGuide() end, tooltip = true,
})
home.guideButton = home.guiaBoton.boton -- para el resto del código que lo busca
```
- En `refreshGuideButton()`: cambia `UI.setTileText`/`UI.retint` del tile por `home.guiaBoton:set(settings.guide)`.
- Las conexiones `home.guideButton.MouseButton1Click:Connect(toggleGuide)` (~4107) **se quitan**, porque el botón ya llama a `alCambiar`.
- El medallón mide 130×152 px. Si el hueco del tile antiguo es más bajo, ajusta `posicion`, porque el medallón es más alto que el tile.
- **Perfil**: `GuiaBoton.fila(home.profileCard, { activa = settings.guide, alCambiar = function() toggleGuide() end, orden = 4 })` en lugar de `profileGuideButton`, y `fila:set(settings.guide)` en `refreshGuideButton()`.
- **El botón dorado** de la pantalla sigue siendo JUGAR: el medallón es de madera y latón, no compite con él.

### 4. Coste (opcional)
`LineaGuiaConfig.coste.tipo = "notas"` (con `notas = 150`) o `"anuncio"`. El botón **solo lo pinta**: sale la insignia mientras la guía está apagada.

El cobro va en `alCambiar`:
1. Si `nueva == true` y no la ha pagado en esta partida, pide al servidor que descuente las notas. Hay que añadir un RemoteFunction nuevo; el servidor lo valida con el saldo que ya guarda `ProgressService`.
2. Si sale bien, `toggleGuide()`.
3. Para anuncio: `AdService` (Rewarded Video) y luego `toggleGuide()`.

Nunca descuentes desde el cliente.

### 5. Probar
1. `PruebaLineaGuia.client.lua` en StarterPlayerScripts y darle a Play. Construye el Tutorial en el aire (Y = 60) con la `solution` real. Si encuentra `Run`, `World` y `Levels.Tutorial`, usa `Run.play` de verdad.
   - Gira solo con errores al azar (perfectos, buenos y algún fallo).
   - Teclas: **G** guía, **R** reiniciar, **C** continuar a la mitad (checkpoint).
   - `MODO = "manual"` en la línea 13 para jugar con Espacio.
2. Mira que:
   - los guiones vayan **a lo largo** del tramo (si salen atravesados: `trazo.intercambiarUV = true`);
   - el recuadro asome alrededor de la línea (4.6 studs contra 2.8);
   - la etiqueta TOCA no tape la cabeza de la línea (`etiqueta.altura`).
3. Luego en el juego: Tutorial con la guía encendida, morir y continuar (no deben volver los recuadros ya pasados), y apagarla en el menú (la siguiente corrida sale sin guía).

## Cómo funciona `LineaGuia` (para tocar con cuidado)
- **Ruta**: `rutaDesdeNivel` → `rutaDesdeTrazo(s.path, s.pos, s.y, s.t)` da `{ tramos, giros, inicio }`.
  - Un **tramo** por segmento en el suelo; los saltos (`air` → `land`) no llevan trazo.
  - Un **giro** por cada `turn` de `source == "tap"`. Los giros forzados por trigger no se tocan, así que no llevan recuadro, pero el trazo sí los sigue.
- **Rendimiento**:
  - una Part invisible por tramo con un `Texture` repetido (no una Part por guion) y una Part con `Decal` por recuadro;
  - todo sale de **pools**: `adelante.maxTramos = 16` y `maxMarcas = 6` (y `marca.visibles = 3`), y solo existe lo que cae en los próximos `adelante.segundos = 6` s. Un nivel largo cuesta lo mismo que uno corto;
  - las partículas son **5 emisores compartidos**: se mueven al sitio y se llama a `:Emit(n)`, así que no se crea nada por acierto. CanCollide, CanQuery, CanTouch y CastShadow van en false.
- **Juez de la guía** (solo efectos; el de verdad sigue siendo `Run.judge` en el servidor):
  - acierto si |toque − giro| ≤ `juez.ventana` (0.2 = `Config.hitWindow`);
  - «perfecto» si ≤ 0.07 (color oro); si no, «bien» (latón y menos chispas);
  - si nadie tocó, «tarde» al pasar la ventana; un toque hasta 0.5 s antes del giro cuenta como «pronto».
- **Trazo**: se esconde 0.35 s después de acabar su tramo. Mientras, lo tapa la propia línea, que es más ancha.
- `setActiva(false)` quita la carpeta, y `reiniciar(desde)` reconstruye desde un segundo.

## Ajustes rápidos (LineaGuiaConfig)
| Qué | Clave |
|---|---|
| tamaño del recuadro y de la etiqueta | `marca.lado`, `etiqueta.tamano`, `etiqueta.altura` |
| ancho y ritmo de los guiones | `trazo.ancho`, `trazo.periodo` |
| cuánto se ve por delante | `adelante.segundos` |
| en qué niveles sale TOCA | `etiqueta.niveles`, `etiqueta.siempre` |
| cuántos giros con recuadro | `marca.visibles` |
| preset | `LineaGuiaConfig.aplicar("minimo" / "completo")` |
| etiqueta sin idioma (icono de toque) | `etiqueta.estilo = "dedo"` |
| fuerza del efecto | `acierto.escala`, `acierto.chispas`, `acierto.destello` |
| tinte por tema | `tintes[nombreTema] = Color3…` |
| sonido de acierto | `acierto.sonido` |

## PNG (`png_index.json`)
| Archivo | Medida @2x | ScaleType / SliceCenter | Uso |
|---|---|---|---|
| `png/ui/guia_boton_si.png` | 260×304 | Fit | botón de la guía encendida (ImageButton 130×152 px) |
| `png/ui/guia_boton_si_presionado.png` | 260×304 | Fit | mientras se pulsa |
| `png/ui/guia_boton_si_hover.png` | 260×304 | Fit | ratón encima (PC) |
| `png/ui/guia_boton_no.png` | 260×304 | Fit | botón de la guía apagada (ImageButton 130×152 px) |
| `png/ui/guia_boton_no_presionado.png` | 260×304 | Fit | mientras se pulsa |
| `png/ui/guia_boton_no_hover.png` | 260×304 | Fit | ratón encima (PC) |
| `png/ui/guia_insignia_notas.png` | 96×96 | Fit | insignia de coste en la esquina del botón (notas, la moneda del juego) |
| `png/ui/guia_insignia_anuncio.png` | 96×96 | Fit | insignia de coste (ver anuncio) |
| `png/ui/guia_coste_notas.png` | 188×76 | Fit | píldora de coste; el número va en un TextLabel a la derecha (x 80..176) |
| `png/ui/guia_coste_anuncio.png` | 188×76 | Fit | píldora 'ver anuncio'; texto a la derecha |
| `png/ui/interruptor_si.png` | 168×84 | Fit | interruptor de la fila de ajustes (84×42 px) |
| `png/ui/interruptor_no.png` | 168×84 | Fit | interruptor apagado |
| `png/ui/ic_guia.png` | 120×120 | Fit | icono de la guía para la fila de ajustes / menús (60×60 px) |
| `png/ui/fila_ajustes.png` | 744×128 | Slice · `Rect.new(50, 50, 694, 78)` · SliceScale 0.5 | fila de ajustes (9-slice) |
| `png/ui/guia_tooltip.png` | 560×224 | Slice · `Rect.new(70, 116, 494, 158)` · SliceScale 0.5 | tooltip de pergamino con puntero a la izquierda (9-slice) |
| `png/mundo/trazo_guia.png` | 256×64 | Fit | Texture en la cara Top de cada tramo: StudsPerTileU = periodo, StudsPerTileV = ancho |
| `png/mundo/trazo_diamantes.png` | 256×64 | Fit | variante: ruta de los diamantes (cuentas de latón) |
| `png/mundo/marca_giro_normal.png` | 512×512 | Fit | recuadro de giro: normal |
| `png/mundo/marca_giro_acierto.png` | 512×512 | Fit | recuadro de giro: acierto |
| `png/mundo/marca_giro_fallo.png` | 512×512 | Fit | recuadro de giro: fallo |
| `png/mundo/marca_giro_inicio.png` | 512×512 | Fit | recuadro de giro: inicio |
| `png/mundo/marca_simple_normal.png` | 512×512 | Fit | recuadro de partida (por defecto, solo esquinas): normal |
| `png/mundo/marca_simple_acierto.png` | 512×512 | Fit | recuadro de partida (por defecto, solo esquinas): acierto |
| `png/mundo/marca_simple_fallo.png` | 512×512 | Fit | recuadro de partida (por defecto, solo esquinas): fallo |
| `png/mundo/etiqueta_toca.png` | 264×156 | Fit | BillboardGui sobre cada recuadro (cola abajo) |
| `png/mundo/etiqueta_toca_dedo.png` | 264×156 | Fit | variante sin texto (icono de toque) |
| `png/mundo/etiqueta_tarde.png` | 264×156 | Fit | opcional: fallo tarde |
| `png/mundo/etiqueta_pronto.png` | 264×156 | Fit | opcional: fallo pronto |
| `png/efectos/destello.png` | 256×256 | Fit | flash del acierto (BillboardGui/ImageLabel o ParticleEmitter) |
| `png/efectos/anillo.png` | 256×256 | Fit | onda que se expande en el suelo (Decal en Part plana) |
| `png/efectos/chispa.png` | 64×64 | Fit | ParticleEmitter: chispas |
| `png/efectos/punto_luz.png` | 64×64 | Fit | ParticleEmitter: motas |
| `png/efectos/fragmento.png` | 64×64 | Fit | ParticleEmitter: esquinitas de latón (romperse) |
| `png/efectos/humo_fallo.png` | 128×128 | Fit | ParticleEmitter: soplo gris del fallo |
| `png/efectos/destello_hoja.png` | 1024×1024 | Flipbook 4×4 | ParticleEmitter flipbook 4x4 (FlipbookLayout Grid4x4, 16 fotogramas) |

Los botones van en `ImageButton` con `ScaleType = Fit` y la mitad del tamaño del PNG (están @2x). Los de 9-slice llevan `SliceScale = 0.5`.

## Compromisos y pendientes
- **No probado en Studio**: compila, y la lógica está repasada contra el código real (`Run`, `refreshGuide`, `syncTrail`, `step`).
- **Orientación del Texture**: puede que haya que activar `trazo.intercambiarUV`; se ve en 10 segundos con la prueba.
- **Saltos**: no llevan trazo en el aire. El tramo de aterrizaje sí lo lleva.
- **Destello**: el destello grande está apagado por defecto. En el preset completo usa `LightEmission` 0.9, y en suelos muy claros (Tutorial) se aclara.
- **Las previas** son Blender sobre el Tutorial real (losas, solución y diamantes del archivo), con la cámara aproximada a `GameCamera`: offset (−27, 20, −27), FOV 65 y 17 studs por delante. Las etiquetas y partículas se compusieron encima como harían los Billboard y ParticleEmitter. Faltan las coronas y la decoración del tema. Las previas usan el modo equilibrado y, como el nivel es el Tutorial, llevan TOCA solo en el giro siguiente.
