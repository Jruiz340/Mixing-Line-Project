# LineSkins — 36 skins para la línea (Roblox / Luau)

Paquete listo para Rojo con 36 skins detalladas para la cabeza de la línea de un juego estilo Dancing Line. Cada skin es un modelo 3D hecho con piezas de Roblox (de 88 a 760 piezas), con huesos, animación procedural, partículas, luces, estelas y una "huella" decorativa que va dejando en el suelo.

**Este documento está escrito para el agente (Claude Code) que va a integrar las skins en el juego.** Sigue la sección "Integración" en orden.

---

## Contenido

```
LineSkins/
├── src/LineSkins/               ← ModuleScript "LineSkins" (init.luau) con hijos
│   ├── init.luau                API pública + registro de las 36 skins
│   ├── Builder.luau             primitivas de geometría (cápsulas, conos, cristales, triángulos, ojos, píxeles…)
│   ├── Runtime.luau             instancia viva: animación, giros suaves, huellas, muerte
│   └── Skins/
│       ├── Animales/    OsoExplorador, ZorroArtico, Pinguino, Colibri, Rana,
│       │                OsoPolar, ChivaPatinadora, GatoRaton, Chiguiro,
│       │                Tucan, Ajolote, TRex
│       ├── Personajes/  Morita, ParejaGala, AbueloObrero, Astronauta
│       ├── Naturaleza/  FlorCerezo, HojaArce, CristalCueva, CopoNieve, SetaLuminosa
│       ├── Fantasia/    DragonBebe, Fenix, Fantasmita, ReySlime, Grimorio
│       ├── SciFi/       Platillo, Cohete, RobotMonociclo, NucleoAtomico, Satelite
│       └── Abstractas/  Tesseracto, HeliceADN, Galaxia, Ecualizador, Giroscopio
├── examples/LineSkinController.luau   adaptador de ejemplo (cliente)
├── catalogo.png                 miniaturas de las 36 skins
└── tests/                       pruebas offline con el intérprete de Luau (sin Roblox)
```

Cada skin trae su propia **estela plana sobre el suelo** (un `Trail` con sus colores: cemento para el abuelo, vino tinto para la chiva, etc.). Nace en punta y transparente detrás del personaje (sin corte recto) y es tenue a propósito para que se vean las huellas y partículas; su intensidad se ajusta con `estela.opacity` (por defecto `0.42`) y el ancho con `estela.width`. Por defecto el adaptador oculta los bloques del rastro del juego para que solo se vea la estela.

Todo está en Luau puro: no hay mallas ni texturas subidas (ningún `rbxassetid`). Las partículas usan las texturas que trae el motor (`rbxasset://textures/particles/...`).

## Catálogo

| id | Nombre | Temática | Estilo | Rareza | Piezas | Material de la línea |
|---|---|---|---|---|---|---|
| `oso_explorador` | Osito Explorador | Animales | Detallado | Rara | 266 | SmoothPlastic |
| `zorro_artico` | Zorro Ártico | Animales | Detallado | Épica | 193 | Ice |
| `pinguino_tobogan` | Pingüino Tobogán | Animales | Detallado | Rara | 227 | Glacier |
| `colibri_esmeralda` | Colibrí Esmeralda | Animales | Detallado | Épica | 134 | SmoothPlastic |
| `rana_saltarina` | Rana Saltarina | Animales | Vóxel | Rara | 114 | SmoothPlastic |
| `oso_polar` | Oso Polar con Gafas | Animales | Detallado | Épica | 310 | Snow |
| `chiva_patinadora` | Chiva Patinadora | Animales | Vóxel | Legendaria | 350 | SmoothPlastic |
| `gato_raton` | Gato y Ratón | Animales | Vóxel | Legendaria | 143 | SmoothPlastic |
| `chiguiro_zen` | Chigüiro Zen | Animales | Vóxel | Épica | 248 | SmoothPlastic |
| `tucan` | Tucán | Animales | Vóxel | Épica | 97 | SmoothPlastic |
| `ajolote` | Ajolote | Animales | Vóxel | Épica | 93 | SmoothPlastic |
| `t_rex` | T-Rex | Animales | Vóxel | Legendaria | 278 | SmoothPlastic |
| `morita` | Morita | Personajes | Vóxel | Legendaria | 682 | SmoothPlastic |
| `pareja_gala` | Pareja de Gala | Personajes | Vóxel | Legendaria | 760 | SmoothPlastic |
| `abuelo_obrero` | Abuelo Obrero | Personajes | Vóxel | Legendaria | 346 | Concrete |
| `astronauta` | Astronauta | Personajes | Vóxel | Legendaria | 125 | SmoothPlastic |
| `flor_cerezo` | Flor de Cerezo | Naturaleza | Detallado | Épica | 325 | SmoothPlastic |
| `bellota_surfista` | Bellota Surfista | Naturaleza | Detallado | Rara | 150 | SmoothPlastic |
| `geoda_amatista` | Geoda de Amatista | Naturaleza | Detallado | Legendaria | 504 | Glass |
| `copo_nieve` | Copo de Nieve | Naturaleza | Detallado | Épica | 317 | Ice |
| `seta_luminosa` | Seta Luminosa | Naturaleza | Vóxel | Épica | 280 | SmoothPlastic |
| `dragon_bebe` | Dragón Bebé | Fantasía | Detallado | Legendaria | 318 | SmoothPlastic |
| `fenix` | Fénix | Fantasía | Vóxel | Legendaria | 257 | Neon |
| `fantasmita` | Fantasmita | Fantasía | Detallado | Épica | 88 | Glass |
| `rey_slime` | Rey Slime | Fantasía | Detallado | Legendaria | 264 | Glass |
| `grimorio_arcano` | Grimorio Arcano | Fantasía | Detallado | Épica | 639 | SmoothPlastic |
| `platillo_volador` | Platillo Volador | Sci-Fi | Detallado | Épica | 371 | Neon |
| `cohete_retro` | Cohete Retro | Sci-Fi | Detallado | Rara | 291 | SmoothPlastic |
| `robot_monociclo` | Robot Monociclo | Sci-Fi | Detallado | Épica | 140 | DiamondPlate |
| `nucleo_atomico` | Núcleo Atómico | Sci-Fi | Detallado | Épica | 268 | Neon |
| `sonda_satelite` | Sonda Satélite | Sci-Fi | Detallado | Rara | 246 | Foil |
| `teseracto` | Teseracto | Abstractas | Detallado | Legendaria | 92 | Neon |
| `helice_adn` | Hélice de ADN | Abstractas | Detallado | Épica | 260 | Neon |
| `galaxia_espiral` | Galaxia Espiral | Abstractas | Detallado | Legendaria | 237 | Neon |
| `ecualizador` | Ecualizador | Abstractas | Detallado | Épica | 376 | Neon |
| `giroscopio` | Giroscopio | Abstractas | Detallado | Legendaria | 450 | Metal |

**Morita** es especial: la perrita del creador del juego. Cuando está quieta (por ejemplo en la tienda) se echa mirando hacia arriba con su pelota de tenis; conviene mostrarla así en la vitrina.

**Pareja de Gala** también es especial: dos personas reales (familia del creador) cogidas de la mano, así que es más ancha que las demás (~1.15 de ancho, la línea mide 1). Corren al mismo paso balanceando las manos juntas; quietas bailan despacio mirándose y él la hace dar una vuelta cada ~7 s. En los giros de la línea ella también da la vuelta (como mucho una vez cada 2 s). Es buena candidata para mostrarse quieta en la tienda.

Hay dos estilos: **Detallado** (formas suaves: cápsulas, elipsoides, conos, triángulos) y **Vóxel** (bloques con texturas de píxeles dibujadas en sus caras, con proporciones y diseños propios; los píxeles iguales se fusionan en rectángulos para usar pocas piezas).

Ojo: el nombre del archivo no siempre coincide con el id (por ejemplo `HojaArce.luau` es `bellota_surfista` y `CristalCueva.luau` es `geoda_amatista`). Usa siempre el **id**.

---

## Integración (pasos para Claude Code)

Resumen de lo que hay que hacer en el juego: copiar dos cosas, hacer 5 llamadas desde el script de la línea y una tienda opcional. No hace falta tocar ningún archivo de `Skins/`.

1. **Copiar la carpeta.** Copia `src/LineSkins/` dentro del árbol que Rojo sincroniza a `ReplicatedStorage` (por ejemplo `src/shared/LineSkins/`). Rojo convierte `init.luau` en el ModuleScript `LineSkins` y el resto en ModuleScripts hijos; las carpetas `Skins/<Tema>` quedan como Folders. No cambies los nombres de carpetas ni de archivos: `init.luau` los busca por nombre.
2. **Copiar el adaptador.** Copia `examples/LineSkinController.luau` al mismo sitio (por ejemplo `src/shared/LineSkinController.luau`) y corrige su `require` si la ruta no es `ReplicatedStorage.Shared.LineSkins`.
3. **Conectar con la línea (en el cliente).** En el script que mueve la línea:
   - Al crear la cabeza: `local ctl = LineSkinController.attach(head, { skin = idGuardado })`. Oculta el cubo original (`hideHead`, activado por defecto).
   - Cada frame, **después** de mover la cabeza: `ctl:step(dt)`. Si la línea está cayendo, `ctl:step(dt, { airborne = true })` (si no se pasa, se deduce de la velocidad vertical).
   - Cada vez que se cree un segmento del rastro: `ctl:styleSegment(segmento)`. Por defecto lo vuelve invisible (el segmento sigue existiendo para la lógica y las colisiones) y lo que se ve es la estela plana de la skin. Si algún día se quieren los bloques clásicos, `attach(head, { hideSegments = false })` los pinta con el color y material de la skin.
   - Al chocar o caer al vacío: `ctl:die()`. La skin estalla en pedazos con una ráfaga de chispas.
   - Al reiniciar: `ctl:restart()`.
4. **Los giros se detectan solos.** La skin calcula su dirección a partir del movimiento de la cabeza, así que funciona aunque la cabeza no esté rotada. Los giros de 90° se suavizan (sin saltos) y cada skin reacciona: se inclina, se sorprende, escupe fuego, lanza chispas, etc. Si el juego ya conoce la dirección, puede pasarla: `ctl:step(dt, { direction = Vector3.new(1, 0, 0) })`.
5. **Todo en el cliente.** Las skins son 100 % cosméticas (Anchored, sin colisión, `CanQuery = false`, `CanTouch = false`). Créalas en un LocalScript. La skin elegida se guarda/replica como un simple string (el id), por ejemplo en un atributo del jugador o en tu DataStore.

### Tienda / vitrina

```lua
-- Modelo girando y animándose en su sitio (en workspace o en un ViewportFrame + WorldModel)
local preview = LineSkins.create("dragon_bebe", { parent = worldModel, decor = false, scale = 2 })
local cf = CFrame.new(0, 1, 0)
RunService.RenderStepped:Connect(function(dt)
	cf = cf * CFrame.Angles(0, dt * 0.6, 0)
	preview:update(dt, cf, { speed = 8, direction = cf.LookVector })   -- speed fuerza la animación de correr
end)
```

`LineSkins.list()` devuelve `{ id, name, theme, rarity, description, lineColor, glow }` para pintar las tarjetas de la tienda. Si el padre no está dentro de `workspace` (ViewportFrame), el runtime lo detecta y mueve las piezas una a una en vez de usar `BulkMoveTo`.

---

## API

```lua
local LineSkins = require(ReplicatedStorage.Shared.LineSkins)

LineSkins.list()                 -- catálogo para la tienda
LineSkins.themes()               -- { "Animales", "Personajes", "Naturaleza", "Fantasía", "Sci-Fi", "Abstractas" }
LineSkins.get(id)                -- definición completa
LineSkins.lineStyle(id)          -- { color, material, transparency, reflectance }
local skin = LineSkins.create(id, opts)
```

`opts` de `create`:

| Campo | Por defecto | Para qué sirve |
|---|---|---|
| `parent` | `workspace` | Dónde se crea el modelo. |
| `scale` | `1` | Ancho de la línea en studs. Todo (piezas, partículas, luces, estelas) se escala. |
| `turnSpeed` | `22` | Rapidez del giro visual suavizado. |
| `refSpeed` | `8 * scale` | Velocidad (studs/s) a la que la animación de correr llega al máximo. |
| `decor` | `true` | `false` para no dejar huellas en el rastro. |
| `estela` | `true` | `false` para no dibujar la estela plana en el suelo. |
| `maxDecor` | según la skin | Máximo de huellas vivas a la vez (se reciclan). |
| `animPace` | `3.2` | Ritmo máximo de los ciclos de paso (anchos de línea por segundo). Aunque la línea vaya rápido, las patas, saltos y aleteos no se aceleran de forma exagerada. Súbelo si quieres animaciones más rápidas. |
| `animTime` | `0.8` | Velocidad del reloj de las animaciones (respiración, aleteos, parpadeos). `1` = más vivo, `0.6` = más calmado. |
| `debug` | `false` | Valida nombres de huesos y referencias (solo para pruebas). |

Métodos de la instancia: `update(dt, headCFrame, input?)`, `styleSegment(part)`, `notifyTurn(signo?)`, `die()`, `revive()`, `setVisible(bool)`, `destroy()`.

`input` de `update`: `direction` (Vector3), `speed` (studs/s forzados, para vitrinas), `airborne` (bool).

---

## Convenciones del "espacio unidad"

Las skins se diseñaron en un espacio donde la línea mide 1 × 1:

- `(0, 0, 0)` es el **centro** de la cabeza de la línea.
- El suelo está en `y = -0.5`; la cara superior del rastro en `y = +0.5`.
- La skin mira hacia **-Z** (el `LookVector` de Roblox). +X es su derecha.
- Las huellas (`decor`) se diseñan con `y = +0.5` como superficie y el runtime las baja automáticamente al suelo (`y = -0.5`). Si alguna debe quedar a otra altura, usa `decor.lift` (por defecto `1`).

Si la línea del juego mide otra cosa, pasa `scale` y todo encaja.

## Cómo está hecha una skin

Cada archivo de `Skins/` devuelve una tabla:

```lua
return {
	id = "mi_skin", name = "Mi Skin", theme = "Animales", rarity = "Rara",
	description = "…",
	line = { color = "#d9a066", material = "SmoothPlastic", transparency = 0 },
	estela = { color = { "#e0b080", "#d9a066" }, width = 0.55, life = 0.9, opacity = 0.42 },  -- opcional

	build = function(b)            -- geometría (una sola vez)
		b:bone("cuerpo", "root", Vector3.new(0, 0, 0))
		b:ellipsoid("cuerpo", Vector3.new(0.6, 0.6, 0.6), CFrame.new(), "#ff8800", "SmoothPlastic")
		b:collect("brillo", function() b:light("cuerpo", Vector3.new(), "#ffaa00", 8, 2) end)
	end,

	animate = function(p, t, s, fx) -- cada frame
		p.cuerpo = CFrame.new(0, math.sin(s.dist * 6) * 0.05, 0)   -- pose del hueso
		fx:stretch("cuerpo", Vector3.new(1, 1 + 0.05 * math.sin(t * 3), 1))
	end,

	onTurn = function(fx, s) end,  -- opcional
	onLand = function(fx, s) end,  -- opcional
	decor = { every = 1, life = 3, variants = 2, build = function(b, v) … end, animate = function(p, age, seed, fx) … end },
}
```

Primitivas de `Builder` (todas en espacio unidad; los colores aceptan `"#hex"` o `Color3`; el material es el nombre del `Enum.Material`):
`pixelBox`, `pixelFaces` y `pixels` (estilo vóxel: cajas con texturas pixeladas escritas como texto, ver `AbueloObrero.luau`), `Builder.grid`/`setPx`/`stamp` para generar texturas, `box`, `ball`, `ellipsoid`, `cyl`, `disc`, `wedge`, `rod` (barra entre 2 puntos), `capsule`, `tube` (por una lista de puntos), `taper` (cono escalonado), `tri`, `quad`, `fan`, `cone`, `crystal`, `ring`, `eye` (ojo completo con iris, pupila y brillos), `emitter` (presets: sparkle, glow, smoke, fire, ember, dust, snow, bubble, burst), `light`, `ribbon` (Trail), `collect`/`ref` (agrupar para `fx`) y el helper `Builder.bezier`.

Estado `s` que recibe `animate`: `t` (reloj de animación), `dt`, `speed`, `move` (0 quieto → 1 corriendo), `dist` (distancia de animación con ritmo suavizado, para ciclos de paso), `groundDist` (distancia real recorrida), `turn` (pulso 1→0 tras girar), `turnDir`, `lean` (inclinación suavizada), `air`, `airT`, `landT`, `dead`.

`fx`: `stretch(hueso, Vector3)`, `alpha(ref, n)`, `color(ref, c)`, `emit(ref, n)`, `rate(ref, r)`, `light(ref, brillo)`, `enable(ref, bool)`.

Para añadir la skin nº 37: crea el archivo en la carpeta de su tema y añade `{ "Tema", "NombreDeArchivo" }` a la lista `ORDER` de `init.luau`.

---

## Rendimiento

- Una skin activa = un solo `workspace:BulkMoveTo` por frame con todas sus piezas (88–639). En PC va sobrado; en móviles de gama baja conviene usar las skins más ligeras o desactivar huellas (`decor = false`).
- Las huellas se reciclan en un pool (no se crean instancias nuevas sin límite).
- Solo las piezas grandes y opacas proyectan sombra.
- Las propiedades (tamaño, color, transparencia, ritmo de partículas) solo se escriben cuando cambian.

## Pruebas offline

No hace falta abrir Studio para comprobar que nada se rompe:

```
python tests/run_tests.py ruta/a/luau            # todas
python tests/run_tests.py ruta/a/luau fenix      # solo una
```

`luau` se descarga de https://github.com/luau-lang/luau/releases. Las pruebas usan un simulador del API de Roblox con validación estricta (propiedades y enums inexistentes, NaN, nombres de huesos mal escritos) y ejercitan: correr, girar dos veces, caer, aterrizar, morir, revivir, escala ×2.5, modo vitrina y modo ViewportFrame. Estado actual: **36/36 OK, 0 avisos**.

## Cosas a revisar en Studio

- **Texturas de partículas**: se usan `rbxasset://textures/particles/sparkles_main.dds`, `smoke_main.dds`, `fire_main.dds` y `fire_sparks_main.dds`, que vienen con el cliente. Si alguna no carga, cambia la ruta en `Builder.TEXTURES` (afecta a todas las skins a la vez). Si quieres sprites propios con animación por fotogramas, sube una hoja de sprites y usa `FlipbookLayout`/`FlipbookMode` en `b:emitter(..., { Texture = "rbxassetid://…" })`.
- **Neón y cristal**: el aspecto final depende de la iluminación del lugar (Bloom de `Lighting` realza mucho las skins de neón).
- **Cámara**: las skins más altas (osito, seta, slime) miden ~1.7 veces el ancho de la línea; si la cámara del juego está muy cerca, prueba `scale` un poco menor que el ancho real.

## Checklist final para dar la integración por terminada

- [ ] `LineSkins` y `LineSkinController` copiados al árbol de Rojo y sincronizados sin errores en la salida de Studio.
- [ ] En Play: la skin elegida sigue a la cabeza de la línea, gira suave en cada giro y el cubo original no se ve.
- [ ] La estela plana aparece en el suelo detrás de la skin y los bloques del rastro del juego no se ven (salvo que se use `hideSegments = false`).
- [ ] Las huellas aparecen en el suelo y desaparecen solas.
- [ ] Las animaciones se ven fluidas a la velocidad real del juego; si se ven lentas o rápidas, ajustar `animPace`/`animTime` en `LineSkins.create` (ver tabla de opciones).
- [ ] Al chocar, la skin estalla; al reiniciar, vuelve completa y sin rayas de estela.
- [ ] La skin elegida se guarda por jugador (el id es un string) y la tienda usa `LineSkins.list()`.
- [ ] Probado en un móvil o con el emulador de dispositivos: si va lento, usar `decor = false` o skins más ligeras.
