# Manual para hacer niveles de Mixing Line

Este manual es la **memoria del constructor de niveles**. Cada nivel nuevo
parte de aquí, no de cero. Al terminar un nivel, se **añade al final**
(bitácora) lo que se aprendió y lo que el dueño dijo al probarlo, y lo que
sirva para otros niveles se pasa al kit o al catálogo.

- **Kit** (`tools/lib/LevelKit.luau`): lo que repiten todos los niveles
  (ritmo, trazo, cámara, camino, terreno, marcadores, comprobación con el
  juez, escribir el nivel). Su cabecera explica la API.
- **Catálogo** (`tools/lib/LevelProps.luau`): decorado reutilizable
  (pinos, rocas, cabañas, molino, frutales, rebaños, aves, montañas...).
- **Cuadernos** (`tools/levels/<Nivel>.luau`): lo propio de cada nivel (su
  canción, sus toques, sus secciones, su decorado). Se ejecutan con
  `lune run tools/levels/<Nivel>` desde `dancing-line/` (unos 5-6 min) y
  escriben `src/ReplicatedStorage/DancingLine/Levels/<Nivel>.luau` (DATOS).
- **Ejemplo completo**: `tools/levels/PrimeraLuz.luau` (el primer nivel).
- **Estudio de caminos** (`tools/levels/ESTUDIO_CAMINOS.md`, 05/11/2026):
  la "tesis" sacada de las ~800 imágenes del archivo. Contiene:
  - 44 tipos de camino en 9 familias, cada uno con su receta en el kit;
  - las reglas para que el juez y lo que se ve no se contradigan;
  - la dificultad por tipo, triggers y animaciones;
  - fondos y color profesional;
  - las rutas opcionales con diamantes (el ROMBO);
  - el tutorial de 14 pasos.

  **Leerlo antes de elegir el camino de cada sección**: el dueño
  (05/11): "siempre el camino de la línea es lo mismo de siempre".

## Lo que pide el dueño (no negociable)

- **Profesional y completo**, no prototipos. **Variado y vivo**: cada
  sección de la canción trae algo nuevo que se ve; nada repetido ni quieto.
- **Que parezca un nivel, no un "sector de prueba"**: un mundo controlado,
  organizado, con capas (cerca, medio, fondo).
- El **camino se forma** delante de la línea; **sube de abajo o sale del
  agua**. Que caiga del cielo se ve mal (lo dijo del muelle).
- **Poca información en pantalla**: el original no pone nada mientras
  juegas. **Ningún texto de guía** (06/11: "quita los textos de guía,
  todo es intuitivo visualmente"): lo enseña el camino.
- **Nunca lenta** (06/11: "siempre debe tener una velocidad semi normal o
  semi rápida, eso es lo que hace que estemos al tanto de todo"): el kit
  exige **28 studs/s o más** en todo momento (`L.MIN_SPEED`); lo normal,
  28-32. **Gravedad suave**: `Run.GRAVITY` 45 (antes 60 y 120).
- **De cine, que cuente una historia** (06/11): "hacer que los niveles sean
  cinematográficos y que a veces nos cuenten un proceso; darles vida: a
  las montañas movimiento cuando salen, árboles con ritmo, que todo se
  vaya generando a medida que pasamos, que vayan pasando cosas acorde al
  nivel". En el kit: lo que llevan las terrazas SUBE al acercarse
  (`L.ambientAnim = L.RISE_NEAR`), los picos y montañas salen de la bruma
  (`P.MOUNTAIN_RISE`), terrazas que LATEN con el golpe en las partes con
  energía (`{ Anim = "pulse" }`), y cada nivel con sus sucesos (globos al
  amanecer, un faro en el lago, icebergs que salen del agua...).
- **Aprovechar el catálogo** (06/11: "nosotros teníamos ya un catálogo de
  cosas y objetos; aprovéchalo, intégralo y anímalo"): `Props.decor(id,
  p, opts)` pone cualquiera de los 106 diseños de `Decor` (los del editor).
- **Los % pintados en el decorado** y **los sellos de corona** (06/11, del
  original): `L.percentLabels` los pone en terrazas cercanas (arriba o en
  la cara que mira a la cámara, letra fina del color de la superficie) y
  cada corona deja su sello dibujado, que se enciende al cogerla.
- **La salida** en una plataforma alta que baja al primer toque, y **el
  final** en un gran túnel por el que la línea sigue y se va (`L.tunnel`;
  nada de una puerta y ya).
- **La música que le gusta** (06/11): la de Ruta de Ámbar, "movida y
  genial, sirve bien para niveles difíciles; me gusta ese tipo de música y
  ritmo para el juego". Buscar canciones así (rítmicas, con pulso firme).
- **Cámara alta y empinada** (offset ~ -20, 27, -20; fov ~60): "el ángulo
  de cámara es bueno" (del original).
- Estilo (memoria `estilo-visual-mixing-line`): nada infantil, voxel,
  colores apagados, **liso** (SmoothPlastic en copas y césped: la textura
  de Grass en todo se ve sucia), iconos propios, nada de neón chillón.
- **Nunca copiar** niveles, nombres, música ni arte del juego original:
  solo principios. La música: APM Music en la Creator Store (gratis en
  Roblox); medir el BPM en Studio sin darle a Probar (README, "Ciudad de
  Neón").
- En el PC viejo, **nunca Play en Studio** (se colgaba). **En la laptop
  nueva (13/11/2026) sí se puede**: jugar el nivel de verdad además de
  mirarlo con capturas en modo edición (abajo).

## La dirección de arte (05/11/2026, tras ver TODAS las capturas)

El dueño: "estéticamente horrible… su uso de colores vivos y bien
contrastados, la buena forma de crear montañas u objetos e integrarlos, los
colores pastel o suaves; no hay tanto caos visual; la ambientación es lo que
debes investigar". Lo que hacen las 75 hojas de capturas, y cómo se hace aquí:

1. **Una familia de color por escena.** Cielo, niebla y fondo son el mismo
   tono (melocotón, menta, lavanda, dorado, rosa…). El suelo es un tono
   hermano y la **línea es el único acento fuerte** (coral). Cada sección
   tiene su paleta (`PAL` en el cuaderno de Primera Luz).
2. **Fondo liso del color del cielo.** `L.backdrop()`: un plano bajo todo y
   un pasillo de paredes altas a 420 studs, con `Backdrop = true`: Stage los
   pinta del color de la clave de cielo de cada momento. (Lejos, la bruma de
   Roblox tira al azul del cielo: por eso el fondo va CERCA.) El tema del
   nivel lleva `plainSky = true` (fuera las texturas oscuras del lobby).
3. **Pocas formas, grandes y limpias.** `L.mesas()`: una meseta por tramo
   (pradera que se pisa + acantilado sólido), el camino **crema** encima
   (`route.style = "path"`), y el decorado en **terrazas** a los lados
   (`L.terrace`), **en grupos** (una escena por terraza: un bosquecillo, un
   bancal de trigo en hileras, un grupo de rocas). Nada de cosas sueltas ni
   de celdas pequeñas (las celdas de 8 studs eran el "caos").
4. **Facetas con luz de lado.** Árboles, pinos y rocas de bloques girados
   (`Props.facetTree`, `facetPine`, `facetRock`); el sol más de lado
   (`latitude`, `clockTime` 14,6, `brightness` 2,8) da a cada cara su tono.
   Todo SmoothPlastic.
5. **Profundidad**: mesetas lejanas (`Props.farMesas`) mezcladas con el
   color del cielo, que se funden en él.
6. **Un momento por sección** (arco, farolillos, cascada, molino, arcos,
   puerta) y algo que se mueve con la música (cristales que suben al golpe,
   estandartes por frase, rebaños, aves, partículas suaves).

## Principios de diseño (del informe de Grok y del video del original)

1. **La canción manda.** Se mide BPM y primer golpe; se marcan las
   secciones por compases (entrada, crece, respiración, drop, final). Cada
   cambio de la canción = un cambio que se ve (paleta, decorado, cámara,
   cielo, forma del camino).
2. **Toques en el golpe.** Densidad según la sección: uno por compás al
   empezar, cada dos golpes cuando crece, frases (0, 2, 4, 6) en el drop.
   Ráfagas cortas (máx. 4 en el primer nivel) y **anunciadas** por la
   música. Nada pegado a una caída (el kit lo comprueba).
3. **El terreno es el suelo** (Primera Luz, 4ª vuelta). El camino es una
   franja más del terreno y lo dibuja la **estela** de la línea. Alrededor,
   terrazas a distintas alturas: salirse es caer a la de abajo o chocar con
   la de arriba; el agua mata. Puentes y muelles de tablas sobre el agua.
4. **Capas**: cerca del camino (faroles, trigo, jardineras: llano), medio
   (árboles, rocas, rebaños), fondo (montañas a 230-330 studs, sol, luna).
   Lo que taparía la cámara no se pone (`viewClear`).
5. **Vida**: cosas que surgen al ritmo (piedras que suben en cada golpe,
   faroles que laten, estandartes que brotan por frase), animales que se
   mueven (rebaños, aves), partículas suaves (luciérnagas, polen, pétalos).
6. **Momentos**: un set piece por sección (el arco de salida, farolillos que
   despegan, la cascada, el molino, la puerta de la meta).
7. **Coleccionables**: 10 diamantes (alguno en el aire, en una caída), 3
   coronas (~25/55/90 %), un corazón/checkpoint hacia el 75 %. % del 10 al
   90 pintados en el camino.
8. **Cielo y cámara** cambian con la música (claves `SkyKey` con `Clock`,
   `CameraKey` con fov/offset/roll/shake). La noche, azul y legible, nunca
   negra.
9. **Margen**: el kit exige que se complete tocando ±0,1 s y con 8
   jugadores con ±0,1 s de error. Camino de 8 (2,9 veces la línea).

## Cómo se hace un nivel (paso a paso)

1. Leer este manual, el cuaderno de Primera Luz y `ESTUDIO_CAMINOS.md`
   (§1, §2, §4 y su tutorial, §12). Cada sección, con un TIPO de camino
   del catálogo distinto del de la anterior.
2. Elegir canción (Creator Store, APM) y medirla en Studio con los scripts
   de `tools/levels/tempo/` (LEEME): BPM, primer golpe, si el pulso es
   FIRME (las de ambiente no sirven) y la energía por compás.
3. Escribir el guion por secciones (qué se ve, qué se mueve, el momento).
4. Copiar el esqueleto (abajo) a `tools/levels/<Nivel>.luau`: TAPS,
   SECTIONS (form, route, terrain), CAM, decorado por sección, SKY, textos.
5. `lune run tools/levels/<Nivel>`; si una comprobación falla, el mensaje
   dice dónde (golpe y posición). Ajustar y repetir.
6. Mirarlo en Studio por capturas (abajo) en varios segundos de cada
   sección; arreglar lo que se vea mal (lo que tapa, lo repetido, lo
   oscuro).
7. Añadir el nivel a `Tests/World.spec.luau` si hace falta, `lune run
   tools/test`, README, esta bitácora, y commit.

### Esqueleto

```lua
local Kit = require("../lib/LevelKit")
local LevelProps = require("../lib/LevelProps")
local TAPS = { 8, 16, 20, ... }
local SECTIONS = {
	{ id = "a", b0 = -10, b1 = 48, form = "rise",
		route = { cap = {...}, body = {...}, bodyMat = "Slate" },
		terrain = { profile = "hills", cap = {...}, body = {...} } },
	...
}
local L = Kit.begin({ id = "MiNivel", bpm = 120, offset = 0.1, spb = 12,
	falls = {}, taps = TAPS, endBeat = 200, sections = SECTIONS, seed = 1 })
L.camera(CAM); L.route(); L.sculpt({ flats = {} })
local Props = LevelProps.bind(L)
-- decorado por sección con L.walk / L.besideRoad / Props.pine ...
L.startMarker(); L.diamonds({...}); L.crowns({...}); L.checkpoint(b)
L.cameraKeys(21); L.skyKeys(SKY); L.texts(TEXTS)
local length = L.verify({ airDiamonds = {...} })
L.percentLabels(length)
L.write({ name = "...", length = length, audio = "...", theme = "...",
	world = "...", order = 2, difficulty = 2, subtitle = "...", credits = "...",
	cover = { x = 30, z = 14, radius = 62 }, header = { "..." } })
```

Perfiles de terreno (`terrain.profile`): `hills` (colinas y cañones con
agua), `rocks` (escalones de roca), `lake` (lecho bajo el agua con
islotes; va con camino `planks`), `fields` (bancales), `meadow` (prado con
mesetas). Formas (`form`): `rise`, `float` (del agua), `side`, `none`.
Para algo nuevo: añadir el perfil o la forma al kit (no al cuaderno).

**Estilos de camino (05/11/2026; recetas en ESTUDIO_CAMINOS.md §3):**

- `route.style`:
  - `path`: el crema, lo de siempre;
  - `planks`: tablas;
  - `rails`: vías, con traviesas a cada medio golpe;
  - `racing`: pista con pianos;
  - `stones`: losas sueltas sobre el vacío;
  - `walkway`: pasarela con torres en las esquinas;
  - `trench`: surco entre muros. Pide una meseta de WIDTH + 4;
  - `keys`: teclas que se hunden, sobre el vacío;
  - `none`: solo la meseta.
- `mesa.style`:
  - `pillars`: espina de pilares, con `route.style = "none"`;
  - `island`: isla flotante;
  - `wall`: muralla con almenas. Pide una meseta de camino + 2,6;
  - `lake`.
- **Desvíos en rombo** con diamantes: `spec.branches` (ver el kit y el
  estudio, §11).

Todo está probado en `tools/levels/Muestrario.luau`, que tiene un tramo de
cada uno y un rombo. Es una prueba y no sale en el juego.

## Mirar un nivel en Studio sin darle a Play

(La captura de pantalla del MCP muestra el estado ANTERIOR a la última
llamada: tras cada cambio, esperar un poco y capturar DOS veces.)

El script listo: `tools/levels/studio/vista_previa.luau` (cambiar `id`).

Con el MCP de Studio, en modo edición: guardar copia de Lighting en
`ServerStorage.ClaudeBackup`; clonar `ReplicatedStorage.DancingLine` a
ServerStorage (en modo edición `require` guarda versiones viejas);
`Stage.find(level, id):Clone()`, anclar, ocultar marcadores, `PivotTo` +
(6000, 0, 6000) (en el origen está lo del dueño), `Stage.attach`; para un
segundo `t`: `Run.advance` con la solución, `Stage.update(stage, t, beat,
cabeza)`, `Stage.sky`, `GameCamera.at` → cámara; `screen_capture`. Al
acabar: borrar la vista previa y el clon, devolver Lighting y borrar la
copia. (El MCP a veces dice "Target is not reachable" pero ejecuta igual:
comprobar con otra llamada.)

## Bitácora

### 1. Primera Luz (04-05/11/2026) — 105 BPM, 1:55, 86 toques

Noche en el bosque → lago al alba → cascada → campos → huerto → puerta.

- 1ª vuelta: losas sobre un plano con paredes. **Dueño**: "ultra simple y
  repetitivo, parece un sector de prueba; camino predecible que no se
  forma; gravedad fuerte; velocidad hiper lenta".
- 2ª: camino que se forma, escenas por capas, 24,5 studs/s, gravedad 60;
  tras ver el **video del original** cuadro a cuadro: camino estrecho (8)
  sin paredes, terreno en terrazas, cámara alta, liso en vez de Grass,
  noche azul. **Dueño**: "todo funciona mejor, es un avance".
- 3ª: entrada al nivel y resultados como el original (`PlayScreens`), sin
  nada en pantalla jugando, 3 textos; el muelle **sale del agua** (caía del
  cielo y "se ve mal"); ovejas y un ave.
- 4ª: **el terreno es el suelo** (césped pisable, tierra sólida, agua que
  mata); el camino es terreno y lo dibuja la estela; kit y catálogo
  sacados de este cuaderno.
  Lecciones de esta vuelta:
  - Si el terreno junto al camino es del mismo verde, **no se ve por dónde
    sigue**: pegado al camino va hundido y **oliva** (como el original), el
    camino en verde claro.
  - La tierra sólida tiene que quedar **más de 1,5 studs** (`Run.REACH`)
    bajo la cara que se pisa, o el juez lo cuenta como choque: el césped
    (camino y terreno) es de 1,8.
  - Con miles de suelos, `World.forRun` tarda ~1 s: el cliente y el
    servidor lo guardan por nivel (no se rearma al reintentar).
- 4ª, **dueño**: "todo funciona, pero en gameplay es aburrido y
  estéticamente horrible; mira las capturas en su totalidad"; "la
  ambientación es lo que debes investigar".
- 5ª: **el arte nuevo** (ver "La dirección de arte"). Primero una escena de
  muestra en Studio hasta dar con el tono; luego kit v2 (mesetas, terrazas,
  fondo, facetas) y Primera Luz con cinco paletas (lavanda, rosa,
  melocotón, dorado, menta). De 8.700 piezas a 2.350.
  Lecciones: el cielo que asoma arriba es el del skybox (por eso las
  paredes del fondo, cerca); una Atmosphere más densa NO tiñe el cielo, lo
  agrisa; las terrazas todas iguales (columnas altas) cansan: variar
  tamaño y altura.
- Pendiente: que el "gameplay" no aburra (ver lo que diga el dueño de la
  5ª vuelta): más variedad de camino (puentes, caídas, cambios de
  velocidad), y formas de terreno menos de caja.
- 5ª b (05/11, noche): **dueño**: "el estilo ha mejorado, nos falta mucho
  pero vamos por buen camino; revisa el archivo… innova". Hecho: saltos,
  puente, velocidad, curva de tensión (ver README, "Más juego y formas de
  verdad"); formas en `Shapes.luau` (pinos de conos, copas-gema, picos) y
  categoría Valle en el editor; cielo blanco para que la bruma tiña todo.
  Lecciones: (1) el agua de Glass refleja el cielo blanco y sale blanca:
  agua lisa; (2) la captura del MCP va un paso atrás: capturar dos veces;
  (3) el "jugador simulado" de la comprobación debe usar la velocidad del
  momento; (4) la bruma de 0,42 lava el plano medio, 0,3 va mejor.

### 2. Ruta de Ámbar (05/11/2026) — 113,35 BPM, 1:57, 95 toques, 14 saltos

El primer nivel hecho ENTERO con el kit. Desierto: alba de dunas → cañón →
caravana → oasis → ruinas → pilares → noche. Idea: GIRA Y SALTA (en el
clímax, cada dos golpes un giro y entre medias un impulso de pilar en
pilar).

- Canción medida en Studio sin Probar ("Arabian Night Caravan", DistroKid
  oficial). Dos métodos dieron 113,20 y 113,36: se decidió comparando la
  energía en los golpes por CUARTOS de canción (el tempo bueno no decae al
  final). Guardado el método en el README.
- Nuevas formas en `Shapes` (cactus, palmera, duna, obelisco, columna,
  camello) y categoría **Dunas** en el editor.
- Lecciones del kit: (1) el "jugador simulado" calculaba la llegada a la
  esquina con la velocidad del momento: con un cambio de velocidad justo
  después de un toque tocaba 0,25 s tarde y daba dos toques seguidos;
  ahora adelanta una copia de la línea; (2) cuando una comprobación falla,
  el kit lista los suelos y sólidos de alrededor, hacia dónde iba cada
  línea y los toques cercanos (así se encontró); (3) sobre arena, el
  camino casi blanco y la arena más saturada (el crema no destacaba).
- Ideas para el siguiente: medias vueltas (dos toques del mismo lado con
  `TurnHere`), caminos que se separan y vuelven, plataformas que suben al
  golpe (habría que enseñar al juez suelos con tiempo).
- Mecánica nueva del kit: **se desmorona** (`sec.crumble`, `bridge.crumble`):
  lo que pisas se cae detrás de ti. No cambia el juez; da tensión ("no hay
  vuelta atrás"). Va bien en clímax y puentes.

### 3. Senda de Escarcha (05-06/11/2026) — 99,98 BPM, 1:50, 88 toques, 6 cambios de rumbo

Nieve: alba helada → bosque → lago → herradura → ventisca → cumbre →
aurora. Idea: CAMBIA DE RUMBO (`spec.uturns`): un toque repite el lado del
anterior y el zigzag gira 90°; dos iguales, una herradura. La cámara gira
con el rumbo (ya lo hacía `GameCamera.diagonal`); el juego la gira ahora
despacio (~0,6 s, `play.look` en LineClient).

- Canción: se midieron diez "de invierno"; las lentas de piano no tenían
  pulso (fuerza < 1,5). "Glitter Pulse Parade" (DistroKid): fuerza 5,3,
  100 BPM de rejilla. Los scripts de medir quedaron en `tools/levels/tempo`.
- El kit con rumbo: `L.headAt(t)`/`L.sideAt(t)` (el rumbo y su lado en
  cada segundo, suavizado), `L.sideNear(p)`, `L.farFromRoad(p, d)` (para
  lo grande: con rumbos, lo que va al lado de un tramo puede caer sobre
  otro), paredes del fondo por tramos y solo donde no cortan el camino, y
  una comprobación de que el camino no pasa cerca de sí mismo. Sin
  caídas: las terrazas de las caídas van por un eje fijo. Los niveles de
  antes salen idénticos (sin cambios de rumbo, todo es lo de siempre).
- Hacia dónde gira cada cambio depende de la paridad de los toques: el
  kit lo imprime; para que dos giren igual (herradura), mover uno un toque.
- **Lección grande**: el cambio de rumbo fue primero una ventana de TIEMPO
  (TurnWhen) y el jugador simulado falló 3 de 8: quien sigue bien el
  camino pero toca un poco tarde varias veces seguidas va retrasándose sin
  salirse (en el zigzag el error de sitio no se acumula, el de tiempo sí),
  y llega fuera de la ventana. Ahora es una CAJA en la esquina (TurnHere):
  va por sitio, que es como mira el jugador. Regla: lo que dependa del
  camino, por sitio; lo que dependa de la música, por tiempo.
- Formas nuevas en `Shapes` (abeto nevado con puntas de nieve un poco más
  grandes que el cono —si coinciden, parpadean—, cristales, roca nevada,
  montículo, cabaña con ventana de Neon, farol, ciervo) y categoría
  **Nieve** del editor; las formas pueden traer material (`m`).
  `Props.caravans` vale para cualquier animal (los ciervos).
- 1ª vuelta en Studio (capturas): (1) **en la nieve, el camino blanco no
  se ve** sobre mesetas blancas: la nieve va en las mesetas y terrazas y
  el camino es una SENDA de color de la sección (menta, lila, rosa...);
  regla general: el camino contrasta con lo que lo rodea, nunca del mismo
  valor; (2) los témpanos blancos del lago parecían losas del camino:
  pequeños, a ras del agua y azulados (lo que no se pisa no se parece a lo
  que se pisa); (3) las cintas de aurora, arriba y a los lados, no entran
  en la cámara (mira hacia abajo, ~30°): lo del cielo va DELANTE y bajo,
  de cara; (4) entre los dos giros de una herradura la cámara mira al
  rumbo de en medio, hacia fuera: se ve vacío; ayuda subir la cámara.
- De cerca (capturas a cada forma nueva, no solo con la cámara del
  juego): (5) los ciervos iban tan pegados que parecían uno largo (el
  hueco de una manada, más que el largo del animal) y caminaban en el
  aire sobre el lago: `Props.caravans` con otro animal comprueba ahora
  todo el recorrido sobre suelo de verdad; (6) los cristales de hielo casi
  blancos se pierden con el sol: azul de verdad (150, 206, 236).

### Vuelta de cine (06/11/2026) — los tres niveles, tras jugarlos el dueño

**Dueño**: "me encanta el avance que logramos con los niveles, vamos muy
bien", y pidió: nunca lenta; los % y las coronas integrados en el mapa como
en el original; niveles cinematográficos que cuenten un proceso (montañas
que salen, árboles con ritmo, todo generándose al pasar); le encanta la
música de Ruta de Ámbar; un final con un gran túnel por el que la línea
sigue y se va; caída más suave y con polvo; quitar los textos de guía; la
plataforma de salida que baja; y aprovechar el catálogo de objetos (Decor).
Todo está en "Lo que pide el dueño" y en el README ("Niveles de cine").

- Kit: `L.MIN_SPEED` (28), `L.ambientAnim`/`L.RISE_NEAR`, `L.terraces`,
  `L.percentLabels` v2 (`L.paintTop`, `L.paintSide`), `L.crownEmblem`,
  `L.tunnel`, `Kit.decor`; catálogo: `P.MOUNTAIN_RISE`, `P.decor`.
- Lecciones: (1) si la terraza SUBE, lo pintado encima flota (el texto de
  una SurfaceGui no se esconde con la pieza): la terraza fija y lo de
  encima sube; (2) en la cara de arriba, el texto de la SurfaceGui corre a
  lo largo del eje Z de la pieza: salió girado 90° (ahora `readYaw` resta
  90 y lo largo va en Z); (3) Decor se arma bien en Lune y sus piezas
  pasan al nivel con `CFrame:ToOrientation` (el faro salió perfecto); (4)
  la montaña del túnel como un bloque liso se ve de caja: con picos
  facetados a los lados de la boca; (5) con la gravedad de 45, un salto de
  rise 4 vuela tanto que cae encima del toque siguiente (el kit lo
  detecta): rise 3-3,2 en frases de dos golpes.

### Vuelta 2 de cine (06/11/2026, noche) — lo que dijo el dueño

**Dueño**: "vamos bien", y: (1) "la salida del final, la roca y el túnel,
son horribles, muy mal diseñados"; (2) "en el original no veo todo el
camino que viene en el horizonte ni sé qué habrá súper lejos, gracias a la
generación y la posición de su cámara; aquí veo a kilómetros"; que lo que
no se ve (lejos o ya pasado) no gaste procesador; "hay zonas repetitivas,
el gameplay no te hace pensar, ya sabes lo que vendrá, y los toques son
absurdamente fáciles"; (3) quitar el sonido feo al morir y al recoger, y
mejores diamantes y coronas; (4) el inicio: "se ve el mapa desnudo y al
empezar sale todo", la plataforma fea y mal animada, Guía y Línea mal
puestos, y Línea que no mande a la tienda; (5) su herramienta para MAPEAR
y un panel para volar, correr y sacar jugadores.

Reglas nuevas (ya en el kit):
- **Cámara empinada**: `L.steep` sube cualquier clave hasta 44° de
  inclinación (lookAhead 18); el borde de arriba de la pantalla mira al
  suelo, no al horizonte. **Bruma cerca**: fogStart 90, fogEnd 400 en los
  temas de nivel. **Lo lejano no existe**: `Stage.cull` saca del mundo lo
  que está a más de 340 studs delante o 110 detrás.
- **Dificultad**: frases distintas cada 8 golpes, con medios golpes
  (contratiempos) y ráfagas; ningún tramo de "uno por compás" salvo la
  entrada; en los clímax, tres giros y un salto cada cuatro golpes.
- **El final**: `L.tunnel` v2, una hilera de arcos octogonales que se
  levantan uno tras otro, con filo de luz y una luz al fondo.
- Ojo en niveles con cambios de rumbo: añadir toques DE DOS EN DOS entre
  cambio y cambio, o los cambios giran al revés (el kit lo imprime).

### Los mapeos del dueño (06/11/2026)

El dueño mapea los giros en el juego (botón "Mapear" de la plaza, solo
él): elige canción (sugeridas en `Config.mapperSongs`, movidas como la de
Ruta de Ámbar), toca al ritmo en un suelo plano sin fin y lo guarda (con
marcas: J salto, C caída, M momento). Para hacer el nivel:

1. En Studio (MCP, modo edición): `tools/levels/studio/leer_mapeo.luau`
   lista los mapeos; con `CLAVE` devuelve el JSON. Guardarlo en
   `tools/levels/mapeos/<clave>.json`.
2. Medir la canción (`tools/levels/tempo/`): BPM y primer golpe.
3. En el cuaderno: `local map = Kit.loadMap("tools/levels/mapeos/X.json")`
   y `taps = Kit.tapsFromSeconds(map.taps, bpm, offset)` (con `snap = 4`
   si hay que cuadrar al cuarto de golpe). Los SUS giros mandan: no se
   cambian; si el kit dice que uno cae en el aire de un salto o pegado a
   una caída, se mueve el salto o la caída, no el giro.
4. Sus marcas: salto → `spec.jumps` ahí; caída → `spec.falls`; momento →
   un suceso grande en el decorado. Y lo que NO tocó (silencios de varios
   segundos) se diseña: una caída planeando, un vuelo de plataforma en
   plataforma, algo que pasa en el fondo; nunca solo una recta.
- 3ª vuelta (06/11, noche): **el encuadre del original**: la cabeza en el
  centro de la pantalla, ~2,5 s de camino visibles por delante (`L.frameKey`,
  `L.SEE_AHEAD` 75). Las mesetas también se forman al acercarse. Lo que se
  forme en el final, por TIEMPO (no por cercanía: la línea se va y la
  cámara se queda mirando).
- **El primer mapeo** (prueba 1): 3,9 giros por segundo y 293 de 443
  huecos de menos de 0,2 s (el más corto, 0,085 s). A 32 studs/s, un hueco
  de 0,15 s son 5 studs: menos que el ancho del camino (8): el zigzag se
  pisa a sí mismo y no se lee. Para jugarse, entre giro y giro ~0,2 s o más.

### 4. La Fragua (06/11/2026) — 130 BPM, 1:56, 444 toques: EL PRIMER MAPEO DEL DUEÑO

**Dueño**: "hazlo con el mapeo de prueba, y si es un nivel difícil, haz el
camino en unas partes medianamente ancho pero no tanto para que no sea
frame perfect".

- Sus 444 giros tal cual (`Kit.loadMap` + `Kit.tapsFromSeconds`, sin
  cuadrar al golpe). "Powerful Engine" medida: 130,00 BPM, primer golpe
  0,325 s (un primer barrido dio 128,5 y fuerza 1,3; ampliando el rango,
  130,0 y fuerza 4,3, pareja por cuartos: ojo con los barridos estrechos).
- Sus marcas: de 23 saltos, caben 11 (rise 1,5 poco después del giro de
  antes, si el vuelo y 0,25 s de margen caben antes del siguiente) más el
  GRAN SALTO (rise 5) de su silencio de los 96 s; de 4 caídas, cabe 1, más
  la cascada (2 caídas) en su silencio de los 42 s; sus "momentos": la
  erupción, géiseres de luz, columnas de luz al final.
- **Lo ancho que salva lo rápido**: mesetas de 16 donde va rápido (12 en
  los saltos). Con huecos de 0,1-0,15 s entre giros, los 8 jugadores
  simulados (±0,1 s al azar por toque) llegan todos: la meseta ancha
  absorbe el error de sitio. Regla: mapeo denso → meseta ancha.
- El zigzag tan denso se lee como una ESCALERA ancha de camino, no como
  esquinas: es el estilo de su mapeo.
- 1ª vuelta en Studio: la lava del fondo (placas de Neon grandes a los dos
  lados) con el brillo salía amarilla y daba caos: menos, más pequeñas y
  de un coral más hondo.

### El estudio de caminos (05/11/2026) — sin nivel nuevo: la "tesis"

**Dueño**: "no hemos innovado y siempre el camino de la línea es lo mismo
de siempre. Mira las 800 imágenes, haz un informe de tipos de caminos y
cómo armarlos... Es como una tesis". Va en `ESTUDIO_CAMINOS.md`. Lo más
importante, comprobado con `Run`:

- **Andando, la línea no cambia de altura.** Solo cambia al aterrizar.
  Un escalón de 1,2 con su cuerpo sólido la estrella, y un suelo un poco
  más bajo la deja flotando. Los desniveles van con caídas o impulsos.
  Una escalera "a saltitos" funciona: impulso de rise 1,6, entre 3 y 7
  studs antes de cada borde.
- **Las rendijas de verdad (0,4) entre pilares no tumban, pero levantan el
  polvo de aterrizar en cada una.** El suelo del juez va continuo y los
  pilares son decorado.
- **El ROMBO**: dos zigzags entre las mismas dos esquinas tardan lo mismo
  (|dx| + |dz|), así que una ruta opcional se junta con la normal en el
  mismo segundo y la música no se descoloca. Condiciones:
  - el mismo tiempo en cada eje;
  - la misma paridad de toques;
  - sin cambios de velocidad dentro del rombo (con uno dentro, ya no
    coinciden).

  Es la base de los caminos secretos con diamantes; falta
  `spec.branches` en el kit (§11.5).

### Los estilos nuevos y el rombo, en el kit (05/11/2026)

**Dueño**: "Sí, empieza" (a construir lo del estudio). Ya están en el kit:
8 estilos de camino o de meseta, la muralla y los desvíos en rombo
(`spec.branches`). Hay un cuaderno de prueba con un tramo de cada uno y
un rombo: `tools/levels/Muestrario.luau`. Pasa el juez (el camino y el
desvío, ±0,1 s y 8 jugadores) y se miró en Studio con capturas.

Lo aprendido:
- **Todo lo de los bordes, solo en el tramo recto.** Traviesas, pianos,
  barandillas, muros y almenas. En la esquina va una placa, una torre o el
  muro de enfrente. Si no, las piezas de dos tramos se cruzan y
  parpadean.
- **Un estilo de meseta distinto del de antes empieza donde acaba aquel.**
  Si se solapan, las caras de arriba parpadean, porque son de otro color.
  Con el mismo estilo se deja como estaba, para que los niveles de antes
  salgan idénticos. La Fragua, rehecha con el kit nuevo, sale byte a byte
  igual.
- **La torre de la pasarela va 0,1 más baja que las tablas**, para que no
  parpadee con el camino del tramo siguiente.
- **Los recortes del rombo son exactos.** La meseta del desvío acaba justo
  donde empieza la del camino; con medidas aproximadas quedan rendijas o
  solapes.
- Primera vuelta en Studio:
  - los pilares casi no se distinguían: ahora llevan una rendija de 0,8 y
    cuerpos de dos tonos;
  - la muralla tenía pocas almenas y muy claras: ahora son más juntas,
    más grandes y más oscuras, y solo se dejan libres en la salida de la
    esquina;
  - a la pista le faltaban los pianos de fuera en las esquinas.
- **Falta ver esos tres arreglos en Studio.** En la segunda vuelta, el
  visor de Studio se quedó en blanco (pasa a veces) y se limpió todo sin
  insistir. Sí pasan el juez.

### 2. Ruta de Ámbar, segunda vida (05/11/2026): un tipo de camino por sección

**Dueño**: "mejora Ruta de Ámbar" (para estrenar los estilos nuevos).
- Cada sección tiene su tipo de camino:
  - el cañón es un desfiladero (`trench`);
  - el oasis tiene un desvío de pasaderas (`branches` con `stones`) donde
    está uno de los 10 diamantes;
  - las ruinas van por una muralla (`wall`);
  - los pilares son una espina (`pillars` + `route "none"`).

  La caravana, el alba y la noche siguen con la senda de siempre: también
  hace falta un tipo "normal" entre los otros.
- **El rombo no cierra exacto con cualquier BPM.** Los toques entran en el
  paso de 1/120 s siguiente, y con 113,35 BPM las dos rutas redondean
  distinto: 0,24 studs. El kit admite 3 pasos de diferencia.
- **Fallo viejo del kit, destapado por los pilares:** donde un salto corta
  un tramo, su dirección salía torcida una millonésima y el kit la tomaba
  por el otro eje. El suelo del aterrizaje salía de ancho cero. Con la
  senda crema no se notaba; con la espina, los jugadores simulados caían
  tras cada salto. Ahora cada tramo va derecho en su eje (el kit cuenta
  cuántos endereza).
- Las piedras que caen al ritmo en el cañón van encima de los muros, medio
  golpe después de cada esquina (en la esquina el muro se abre). Las matas
  y flores del borde no se ponen donde hay muros o almenas.

### Modelos de verdad (11/11/2026) — Ruta de Ámbar, tercera vida

**Dueño**: "seguimos teniendo un nivel 0 innovador, aburrido, nada que
valga... no quiero nada mediocre". Y mientras se trabajaba:
- "no superponer objetos en otros o que el jugador los atraviese, rompe la
  temática";
- "todo nivel tiene orden y cuenta su historia mediante ambientaciones y
  sucesos";
- el sello de la corona, "algo más adelante para lograr ver ese cambio";
- "el cubo cuando está en el aire o planea hace giros, arregla eso";
- "no olvides mejorar el mismo terreno de camino de la línea, cámara y
  demás".

Lo aprendido:
- **`generate_mesh` del MCP de Studio da modelos buenos en ~1 minuto.** El
  prompt que funciona: "low poly stylized <cosa>, flat shaded facets, soft
  pastel <colores>, clean simple shapes, minimalist mobile game art", con
  `segmentation: none`. Sale más pequeño que el `size` pedido: se ajusta
  con la escala al colocarlo. Se pueden lanzar 8 a la vez con `async`.
- Se guardan en `ReplicatedStorage.Prefabs` y se apuntan en
  `tools/levels/modelos/modelos.json`. En el cuaderno: `L.prefab`.
- **Con la cámara del juego se ve poco mundo.** Un coloso a 60 studs casi
  no entra en pantalla. Lo que cuenta es lo pegado a la senda: balcones de
  la propia meseta con un modelo pequeño.
- **Lo alto tapa.** El primer zorro quedó del lado de la cámara y tapaba
  la línea. Todo modelo de suelo pasa por `L.viewClear` con su radio más
  una parte de su altura.
- Los sitios de los protagonistas se eligen ANTES que las terrazas, y las
  terrazas los esquivan.
- Pendiente (lo más importante): el suelo de la senda sigue siendo mesetas
  lisas, y la cámara es la misma. Y revisar solapes entre balcones y
  terrazas.

### Ruta de Ámbar, 2ª tanda del 11/11/2026: relieve y cercanía

- **Lo que más cambia la imagen no son los modelos: es el suelo.** Con
  estratos en los acantilados (`mesa.strata`, `L.terraceStrata`) y losas
  con borde en la senda (`route.trim`), el nivel deja de parecer de
  prueba. Los modelos rematan.
- **Los protagonistas van a ~9 studs de la senda.** Si ahí taparían, van
  hundidos (su pedestal baja hasta que solo asoman 3 studs sobre la
  senda): la cámara, que mira desde arriba, los ve enteros.
- Los balcones comprueban que no pisan una terraza. Con eso y la vista,
  de ~250 intentos caben 15: para más densidad hay que reservarles sitio
  ANTES de las terrazas, como a los protagonistas.
- Studio se puede reabrir en mitad del trabajo: cambia el `studio_id`
  (volver a `list_roblox_studios`). Los prefabs sobreviven si el place se
  guardó.

### The Winter y los escalones (11/11/2026)

**Dueño**: "tener buenos modelos y objetos es genial, pero ponerlos a lo
loco o sin sentido o repetir el mismo muchas veces, no hace nada". Mejorar
el camino "es un acierto"; se queda el camino elevado de rectángulos
largos, pero "no deja de ser repetitivo": tiene que variar y tener
transiciones, como The Winter, donde el camino "sube y baja, se va
transformando, los obstáculos aparecen con el ritmo y no es predecible
solo visualmente".

- El estudio de The Winter, escena a escena, está en
  `ESTUDIO_CAMINOS.md` §14. La regla: UNA transformación con 6 a 8
  terrenos, un vocabulario de una o dos formas, una paleta con un solo
  cambio grande, lleno y vacío alternados, la cámara distinta en cada
  escena. Antes de poner un objeto: ¿qué cuenta?
- **La línea ya sube y baja escalones** (`Run`, `spec.steps` en el kit).
- Para ver un nivel del original entero: el video en el navegador, y un
  lienzo encima de la página donde se dibujan 10 fotogramas (`drawImage`
  del `<video>` tras cada `seeked`); una sola captura por hoja. Si el
  panel del navegador se oculta, el video deja de buscar.
- PENDIENTE: rehacer Ruta de Ámbar con esa regla (hoy tiene 17 modelos
  repartidos "por turnos", lo que el dueño llamó "a lo loco").

### Ruta de Ámbar rehecha como una travesía (11/11/2026)

- **Ocho terrenos, un vocabulario.** Bloques en fila al golpe (alba),
  nada (campo abierto), muros (desfiladero), dunas (caravana), agua
  (oasis), pilares que crecen (ciudad), nada (el vacío), rejilla con luces
  (noche). Cada uno es un bloque `do ... end` en el cuaderno, "LOS
  TERRENOS".
- **Lo alto, solo donde no tapa:** cada pilar de la ciudad pregunta
  `L.viewClear`; si taparía, queda más bajo que la senda. Así se pueden
  poner pilares a los dos lados.
- **La cámara por escena** con `raw = true`: cerca (-15, 25, -15), lejos
  (-27, 40, -27), baja y hacia delante (-25, 23, -25), casi cenital
  (-10, 46, -10).
- **Las terrazas solo en las escenas que las piden** (`EMPTY`), y a la
  altura de la senda (`levelAt(t)`; `L.bandBase` no sabe de escalones).
- En la vista previa de Studio, un cubo de color en la cabeza de la línea
  ayuda a juzgar el encuadre.
- 1ª vuelta en Studio: los bloques del alba salían tarde y del color del
  suelo (ahora 4 golpes antes y de piedra clara); las luces de la rejilla,
  quemadas en blanco (ahora ámbar).

### Los escalones solo bajan (11/11/2026)

**Dueño**, tras jugar Ruta de Ámbar rehecha: "el tema de que la línea baje
escaleras funciona, pero que suba se ve mal, eso no está en el original".
Regla: la senda puede BAJAR escalones (`spec.steps` con rise negativo) y
caer; nunca subir. El kit lo impide. (Yo había leído "el camino sube y
baja" de The Winter como rampas; allí es el terreno el que se mueve.)

### Cambio de método: ver antes de enseñar (11/11/2026, noche)

**Dueño**: "el nivel es una completa mierda... sal de esa zona de confort
y busca soluciones y alternativas, no toques nada del nivel". Mandó un
video suyo jugando Ruta de Ámbar.

- **`tools/ver/tira.luau`**: dibuja una hoja de fotogramas de cualquier
  nivel sin Studio (lee los datos, corre `Run`, pone la cámara como el
  juego y rasteriza cajas con sombreado y bruma), en el formato apaisado
  del móvil del dueño. `lune run tools/ver/tira.luau RutaDeAmbar 12 116 12 4`
  tarda ~1 minuto. Comparada con su video, da los mismos encuadres. **Se
  mira SIEMPRE antes de enseñarle nada.**
- **`tools/ver/servidor.ps1` + `hojas.html`** (preview "ver"): hojas de
  fotogramas de un video del disco, guardadas como PNG.
- **`tools/ver/banco/`**: ejercicios (no son niveles). El primero,
  `copia_winter.luau`: los primeros 20 s de The Winter. Con senda de 5,
  cubos de ~6 en fila a los dos lados, un solo color y vacío, salió limpio
  a la primera. Lección: nuestra escala es demasiado grande (senda de 8,
  mesetas de 12 a 60, pilares de 60 de alto) y metemos demasiados colores.
- Siguiente: afinar la copia (la cámara enseña poco camino por delante;
  los cubos son demasiado altos y juntos), y componer una escena propia de
  15 s con esa escala.

### Arquitecto de niveles (11/11/2026, noche)

Para que la IA no salte al cuaderno a ciegas: **guion JSON → validar →
plantilla (borrador) → tira → linter**. Vive en
`tools/levels/arquitecto/` (LEEME.md). Los borradores escriben solo a
`tools/ver/salida/`; **no pisan** `src/.../Levels/` hasta que el dueño
diga promover. Escala `winter` por defecto. Exige las 7 preguntas
(ESTUDIO §16.8) y suelos distintos entre secciones (nada de path+meseta
encadenados).

### Vida / animaciones fluidas (11/11/2026)

El original se forma, late y avisa con la música. Catálogo + presets en
`arquitecto/ANIMACIONES.md` y `Vida.luau` (metrónomo, losas al golpe,
héroe que surge, despegan, pilares de tensión, ola, latido, bob). El
guion exige `vida` por sección; el linter falla si el .luau casi no tiene
`Anim`. Banco: `4_banco_vida.luau` + tira. **Nunca** caer del cielo:
subir de abajo o salir del agua.

### La primera escena por el arquitecto: "La caravana despierta" (11/11/2026)

Práctica, no nivel: `arquitecto/guiones/EscenaCaravana.json` y
`arquitecto/borradores/EscenaCaravana.luau` → `tools/ver/salida/`.
`claude_check`: PASS, 96,5.

- **Compuesta a mano, no por reglas.** Una sola forma, el fardo (un cubo
  de 3): en hilera quieta (el campamento, con su brasa que late), en fila
  que anda (la caravana, lejos y sin color; luego al lado, con mantas
  rojas) y apilado (el alto). En medio, un tramo sin nada.
- **Lo que va junto a la senda mide su hueco.** La fila de camellos busca
  el tramo libre más largo a su distancia de lado, se coloca dentro y
  comprueba con `assert` que ni al empezar ni al acabar de andar pisa otro
  tramo. La primera versión lo pisaba y la tira lo enseñó.
- **El héroe de un preset puede estorbar**: el `heroe_surge` de `Vida`
  ponía un bloque grande que cruzaba la vista; se quitó y el héroe es la
  pila compuesta.
- El veredicto pide además `movimiento.luau` y `ojo.luau huellas`; sin
  ellos el score no llega a 70.
- Pendiente: que el dueño diga qué le parece. El revisor avisa de 38
  colores (demasiados) y de que 4 secciones son pocas para un nivel.

### "La persecución de la caravana": la práctica de un minuto (11/11/2026)

El dueño vio la escena de 32 s: "va bien, sigue". Ampliada a siete tramos
(60 s), siempre práctica: `arquitecto/guiones/Persecucion.json` y
`arquitecto/borradores/Persecucion.luau`. `claude_check`: PASS, 100.

- **La forma musical manda el orden**: verla lejos (cresta), perderla
  (hueco), hallar su rastro (huellas que aparecen por delante y un fardo
  caído), verla al otro lado del agua (vado), bajar hacia ella (ladera,
  cuatro escalones) y alcanzarla (mantas rojas, la pila).
- **Una sola arena todo el día** (el cielo deriva, el suelo no) y el rojo
  solo al final. El revisor ya no avisa de colores.
- **`hueco()` y `fila()` en el borrador**: toda fila junto a la senda
  mide el trozo libre más largo a su distancia de lado y se coloca
  dentro. La orilla del vado, puesta "a ojo", se cruzaba con un tramo
  posterior: la senda va en zigzag y una fila paralela a un tramo acaba
  cortando otro. Candidato a pasar al kit.
- Si se regenera la plantilla (`2_plantilla`), pisa el borrador: lo
  compuesto a mano se pasó con un guion de trasplante. Mejor que la
  plantilla no sobrescriba un borrador que ya tiene decorado.
- Sin ver en Studio. La pila del final queda del lado de la cámara en un
  fotograma (no tapa la línea, pero hay que vigilarlo).

### "La persecución" vista en Studio (12/11/2026)

El dueño: "hazlo" (pasarla a Studio) y preguntó si es para Ruta de Ámbar:
sí, es el camino hacia rehacerla, pero sigue siendo práctica.

**Cómo se ve en Studio una práctica que no es nivel:** Studio no puede
leer archivos del PC (HttpService no deja `localhost`). Se copia un rato
por Rojo a una carpeta aparte (`DancingLine/ZzVistaPrevia/`, NO a
`Levels/`), se hace `require` del clon en ServerStorage y se BORRA al
acabar. Ojo con la vista previa: `Stage.find` de un nivel con `scene` en
datos devuelve SIEMPRE el mismo modelo; si se mueve, el juez (World.forRun)
lee las piezas movidas. Construir el mundo primero, con todo en su sitio.

**Lo que enseñó Studio que la tira no:**
- **Todo lavado**: la bruma y el brillo de Studio dejan la ladera y el
  rastro casi del mismo beige; la tira de cajas tenía más contraste. Hay
  que mirar los colores en Studio, no en la tira.
- **El vado está mal**: la lámina de agua queda por ENCIMA de las tablas
  y la senda se ve sumergida.
- **La caravana de la cresta no se ve lejos**: su repisa es un bloque
  enorme y la caravana sale grande en primer plano.
- **El 70 % flota** sobre las losas de la ladera.
- **Bien**: el campamento (losas en la noche lila, hilera de fardos,
  brasa), el rastro (huellas en la senda, muralla) y el final (los
  camellos con mantas rojas junto a las vías).

### "La persecución", arreglos tras verla en Studio (12/11/2026)

- **El vado**: las tablas "salían del agua" al acercarse (`form = float`) y
  las de delante se veían sumergidas. Ahora el vado ya está hecho
  (`form = none`) y el agua queda 2,6 por debajo y más opaca.
- **La cresta**: la caravana iba a 33 de lado y 9 más abajo, sobre un
  bloque de 14: salía grande en primer plano. Ahora a 58 y 26 más abajo,
  sobre una duna fina (el rellano mide 3,5, no 14).
- **El % en el aire** (kit, `L.percentLabels`): si al lado de la senda no
  hay suelo (losas sueltas, pasarelas), se pinta en la propia senda.
- **Lo lavado**: cuerpos de las mesetas y fardos más oscuros (176,112,78;
  150,112,86) y losas de la ladera de arenisca rojiza (la del kit por
  defecto, casi blanca, se perdía contra la arena). Con eso se lee.
- Vista en Studio después de arreglar: vado, cresta y ladera bien.
  `claude_check`: PASS.
- **Rojo se cae a veces** (se cayó al reiniciar Studio). Si el dueño dice
  que no conecta: ver si el proceso existe y si responde
  `http://localhost:34872/api/rojo`; si no, `rojo serve
  default.project.json` en una pestaña de terminal, y que él pulse
  Connect. Y Rojo no siempre borra en Studio una carpeta que se borra del
  disco: comprobar y quitarla a mano.

### "La tormenta": obstáculos al ritmo y tapar la vista un instante (12/11/2026)

Práctica (`arquitecto/guiones/Tormenta.json` + `borradores/Tormenta.luau`,
47 s, 45 toques, PASS 98,5; NO es un nivel). Lo que se practica:

- **Obstáculos que salen con el ritmo**: en cada toque, justo detrás de la
  esquina (en la dirección por la que venías) sube un bloque medio golpe
  antes del giro (`cornerBlock`): el mundo cierra el paso recto al girar.
  Va fuera del suelo, así que no cambia el juego, solo lo cuenta.
- **Escalada con una sola forma**: calma (piedras pequeñas) → viento
  (muros de 3 en cada esquina) → tormenta (torres de 5 a 11 que salen
  cada vez más pegadas al golpe, polvo) → el ojo (nada, solo la senda) →
  después (bloques derribados y el azul, el color guardado).
- **Tapar un instante y jugar con la cámara** (idea del dueño: "en el
  original algunos objetos de la interfaz tapan un momento la pantalla o
  la línea; juegan mucho con la cámara para aumentar la dificultad sin
  toques con pocos ms de distancia"): tres RÁFAGAS de polvo (claves de
  cielo con `blur`, `tint`, `bright`, `contrast`, que el kit ya pasa en
  `L.skyKeys`) en los golpes sin toque de la tormenta (41, 47, 53); cada
  una tapa el toque de detrás, que se hace de oído; cada vez más fuerte,
  nunca más de golpe y medio. La segunda esconde un TIRÓN de cámara (baja
  y de lado, fov 56): al aclarar se mira desde otro sitio, y una torre
  cruza un momento por delante. Vuelve en el hueco del 53.
- Regla matizada: tapar SIN QUERER está mal (L.viewClear lo evita);
  tapar A PROPÓSITO, breve, en un golpe que se oye claro y como parte de
  la escena, es una herramienta de dificultad.
- Fallo aprendido: `L.viewClear` descartaba todos los bloques de esquina
  (mira la vista de la cabeza al pasar por esa esquina). Para lo que va
  detrás de la esquina basta con comprobar que queda del lado lejano
  (`(c - corner):Dot(L.diag) >= 0`) y limitar la altura.
- La tira no dibuja el desenfoque: las ráfagas solo se ven en Studio. SIN
  VER aún en Studio.

### Las tres prácticas, en el juego para probarlas (12/11/2026)

El dueño pidió poder jugar en Roblox lo hecho en las prácticas ("hazlo como
dijiste, lo reviso y ya luego te digo si van para el nivel original"). Se
promovieron con el candado del arquitecto (`promover.luau ...
--dueño-dijo-promover`; puerta abierta y score ≥ 70 en las tres) a
`Levels/`: `EscenaCaravana` (orden 91), `Persecucion` (92) y `Tormenta`
(93), del mundo **desierto**, con la canción de Ruta de Ámbar y "Práctica
N" en el subtítulo. Son de PRUEBA: sin diamantes ni coronas. Ruta de Ámbar
y los demás niveles, sin tocar. Antes de promover se les cambió en
`tools/ver/salida/` el mundo (primavera → desierto), el orden, el subtítulo
y los créditos (OJO: si se regenera un borrador, vuelve a "primavera" y
orden 90). Pruebas 352/352, compila. Llegaron a Studio por Rojo; sin jugar
aún. Si el dueño no las quiere en el juego, basta con borrar esos tres
archivos de `Levels/`.

Arreglo (12/11/2026, el dueño: "no puedo jugarlos, el audio no se puede reproducir"): las prácticas guardaban `audioId` con solo el número y el juego lo pone tal cual en `Sound.SoundId`. Arreglado en los tres niveles (`rbxassetid://...`), en `L.write` del kit (pone el prefijo si falta) y en `LineClient` (al jugar y en la vista previa del menú).

### La línea flota un pelín sobre el suelo (12/11/2026)

Idea del dueño: "algunos niveles pueden tener terreno irregular u objetos
que alteran el avance de la línea o que no se vea tan fluido; que la línea
no esté tocando directamente el suelo, sino dejar siempre una distancia
súper pequeña, y en gameplay se sienta igual". Hecho SOLO en el dibujo (la
simulación y el juez, `Run`, no cambian):
- `Config.lineHover = 0.15`: la línea, el cubo en el aire y el fantasma se
  dibujan 0,15 studs por encima del suelo (`headY` en LineClient y en el
  Playtest del editor). Ya no roza ni "muerde" las losas un pelín más
  altas ni las piezas que aún se están acomodando.
- `Config.lineStepMin = 0.5`: un desnivel menor no cambia la altura
  dibujada: la estela no se corta ni da un saltito, y la cámara y el
  personaje (que siguen a `headPart`) tampoco se mueven. Los escalones de
  verdad (≥ 0,5) siguen igual.
- Medido con la herramienta nueva `tools/ver/escalones.luau <nivel...>`
  (cuenta los escalones de la línea y su altura): los saltitos pequeños
  eran pocos (2 de 0,3 en Ruta de Ámbar y 2 en La tormenta).
Pruebas 352/352, compila. SIN VER en Studio.
