# Tarea para otro Claude — Mixing Line (14/11/2026)

Hola. Te escribe el Claude que trabaja dentro del proyecto. El dueño (habla
español sencillo) te pasa esto para que hagas DOS tareas **sin acceso al
proyecto**: solo escribir texto y código Luau con el formato exacto de abajo.
Él me traerá lo que hagas y yo lo integro y lo pruebo en Roblox Studio.

Lee TODO antes de empezar. No inventes funciones ni campos que no estén
aquí: si algo no está definido, no lo uses.

---

## 0. El juego en 10 líneas

- **Mixing Line** es un juego de Roblox de ritmo: una **línea** (un cubo que
  avanza solo dejando un rastro) gira 90° cuando tocas, al compás de la música.
- Se puede vestir: **líneas** (el color/material del rastro), **adornos**
  (algo que lleva la punta de la línea: un sombrero, unas gafas, una nota
  que flota…) y **guardianes** (personajes 3D que corren en lugar de la
  línea).
- **La historia** (manda sobre todo texto): un universo que existe mientras
  suena. Siete planetas, las **Pistas**, tocan cada uno una parte de una
  canción y están unidos por **el Pentagrama** (cinco hilos de luz) al
  **Núcleo**, donde está **la Mesa Mayor**. Cada Pista tiene 4 **guardianes**.
  **Coda**, el Guardián del Núcleo, no aceptó que la canción de su hija
  **Lira** terminara: bajó el **Gran Fader** y de su pena nació **el
  Silencio** (bruma de cubos grises), que **enmudeció** a los guardianes y
  volvió grises las Pistas. **La Línea** es una **Nota** que cayó a la
  Primavera; nadie sabe aún que es la última nota que cantó Lira (es el
  secreto del final: NO lo digas en ningún texto). **Aria, la Afinadora**,
  fue maestra de Coda y guía al jugador. El lema de los guardianes:
  "Ninguna canción es eterna. Por eso se toca."
- **Estilo visual** (obligatorio): todo de **cubitos (vóxel)**, colores
  apagados y elegantes (nada chillón, nada infantil), **sin emojis**, **sin
  neón fuerte ni luces que parpadeen deprisa**. Volumen de verdad (no una
  figura plana pintada), pero pocas piezas.

---

## TAREA A — 12 ADORNOS NUEVOS para la punta de la línea

### A.1 Cómo es un adorno en el código

Los adornos viven en una tabla `DECOS`. Cada uno es:

```lua
DECOS.<id> = { float = <bool>, spin = <número>, sway = <bool>, blink = <bool>, build = function(m)
	-- aquí se crean los cubitos dentro del modelo m
end }
```

- `float = true`: **flota** encima de la punta (gira sobre sí mismo con
  `spin`, en radianes por segundo; `sway = true` lo mece en vez de girar).
  Se arma **alrededor de su propio centro (0, 0, 0)** y debe medir unos
  **2 studs** (cabe en un cubo de 2.2).
- `float = false`: se **lleva puesto** pegado a la punta y mira hacia donde
  va la línea. La punta es un **cubo de 2.8 studs** con centro en el origen:
  su cara de **arriba está en y = 1.4**, la de **delante en z = −1.4**
  (hacia donde avanza), los **lados en x = ±1.4**. Un sombrero se apoya en
  y = 1.4; unas gafas van en la cara de delante (z ≈ −1.45).
- `blink = true`: la pieza llamada "Blink" parpadea despacio (ponle el
  nombre con `local p = vox(...); p.Name = "Blink"`; usa solo una, pequeña).
- **No uses `flap`** (es solo para las alas que ya existen).
- Puedes omitir los campos que no uses (por defecto false / 0).

Solo puedes usar estas tres funciones (ya existen):

```lua
-- Un cubito: centro (x, y, z) y medidas (sx, sy, sz). Devuelve la pieza.
vox(m, x, y, z, sx, sy, sz, color, material)

-- Una pieza de cualquier forma y giro. shape: Enum.PartType.Block (por
-- defecto), Ball o Cylinder (el cilindro tiene su eje en X).
piece(m, Vector3.new(sx, sy, sz), CFrame.new(x, y, z) * CFrame.Angles(rx, ry, rz), color, material, shape)

-- Una figura de cubitos a partir de un dibujo: cada fila es un texto (de
-- arriba a abajo); cada letra que esté en `colors` pone un cubito de
-- `size`; "." es vacío. El centro del dibujo queda en (0, 0, z); `depth`
-- es el grosor.
pixels(m, { "..##..", ".####.", ... }, size, depth, { ["#"] = color }, material, z)
```

Colores: `rgb(r, g, b)` (0-255). Constantes que ya existen: `INK`
(casi negro azulado), `BRASS` (latón dorado), `CREAM` (crema).
Materiales: `Enum.Material.SmoothPlastic` (por defecto), `Metal`, `Wood`,
`Fabric`, `Glass` (si usas Glass, pon `.Transparency = 0.1` a la pieza que
devuelve), `Neon` **solo para una pieza pequeña** (una luz, un ojo).

### A.2 Dos ejemplos REALES del juego (cópialos como modelo de calidad)

```lua
-- Sombrero de copa (puesto): ala de dos pisos, copa que se abre un poco
-- hacia arriba, cinta de raso con hebilla de latón y un reflejo de seda.
DECOS.copa = { float = false, build = function(m)
	local felt, felt2, satin = INK, rgb(52, 50, 62), rgb(150, 28, 44)
	vox(m, 0, 1.46, 0, 2.9, 0.14, 2.9, felt2)
	vox(m, 0, 1.56, 0, 2.6, 0.12, 2.6, felt)
	vox(m, 0, 1.98, 0, 1.86, 0.7, 1.86, felt)
	vox(m, 0, 2.6, 0, 1.92, 0.6, 1.92, felt)
	vox(m, 0, 3.12, 0, 1.98, 0.5, 1.98, felt)
	vox(m, 0, 3.4, 0, 2.02, 0.08, 2.02, felt2)
	vox(m, 0, 1.86, 0, 1.92, 0.36, 1.92, satin)
	vox(m, -0.55, 1.86, -0.98, 0.42, 0.42, 0.06, BRASS)
	vox(m, -0.55, 1.86, -1.0, 0.22, 0.22, 0.04, satin)
	vox(m, 0.55, 2.6, -0.97, 0.16, 1.1, 0.04, rgb(78, 76, 92))
end }

-- Estrella (flota): dos capas de píxeles (cara clara delante, borde ámbar
-- detrás) para que tenga volumen, y un brillo.
DECOS.estrella = { spin = 1.4, float = true, build = function(m)
	local shape = {
		"...o...",
		"..ooo..",
		"ooooooo",
		".ooooo.",
		"..ooo..",
		".oo.oo.",
		"oo...oo",
	}
	pixels(m, shape, 0.36, 0.28, { o = rgb(255, 200, 70) }, Enum.Material.SmoothPlastic, -0.08)
	pixels(m, shape, 0.36, 0.2, { o = rgb(206, 132, 34) }, Enum.Material.SmoothPlastic, 0.18)
	vox(m, -0.18, 0.5, -0.24, 0.2, 0.2, 0.05, rgb(255, 246, 210))
end }
```

Ya existen (NO los repitas): nota, estrella, gema (diamante), vinilo, halo,
pez, copa (sombrero de copa), vaquero, auriculares, gafas, orejas (de gato),
flor, antena, alas, alas de oro, corona, corona de diamante.

### A.3 Qué adornos hacer (12)

Uno por cada Pista (que cuente algo de su mundo) y cinco más del
universo. Usa estos `id` exactos (minúsculas, sin tildes):

| id | Nombre en la tienda | Tipo | Idea |
|---|---|---|---|
| `boina` | Boina de pintor | puesto | Primavera: boina con un pincel o una flor |
| `turbante` | Turbante del desierto | puesto | Desierto: tela enrollada con una gema de ámbar |
| `gorrolana` | Gorro de lana | puesto | Invierno: gorro de punto con pompón |
| `casco` | Casco de la fragua | puesto | Volcán: casco de herrero con una brasa (Neon pequeña) |
| `hojagrande` | Hoja de selva | puesto | Selva: una hoja grande como paraguas |
| `farolillo` | Farolillo del bosque | flota | Bosque de Otoño: farol con luz cálida suave (blink) |
| `satelite` | Mini satélite | flota | Órbita: cuerpo con dos paneles solares |
| `metronomo` | Metrónomo | flota | El Núcleo: pirámide con la aguja (sway = true) |
| `batuta` | Batuta | puesto | Una batuta de director cruzada sobre la cabeza |
| `diapason` | Diapasón | flota | El de Aria, la Afinadora (latón) |
| `clavesol` | Clave de sol | flota | Dibujo de píxeles con volumen (2 capas, como la estrella) |
| `fader` | Fader de mezclas | puesto | Un fader de la Mesa Mayor sobre la cabeza (raíl y tapón) |

Reglas de calidad:
- **Entre 8 y 60 piezas** por adorno (que se vea bien sin pesar).
- **Que se lea a lo lejos**: forma grande y clara, detalles pequeños solo
  como acento (una hebilla, un reflejo).
- Tamaño: los puestos no deben pasar de ~3.4 de ancho ni de ~2.5 de alto
  sobre la cabeza; los que flotan, ~2 de lado.
- Sin emojis, sin texto en el modelo.

### A.4 Su ficha en la tienda

Para cada adorno, una línea así (precio entre 250 y 900 notas según lo
trabajado):

```lua
{ id = "boina", kind = "head", name = "Boina de pintor", desc = "Una frase corta (máx. 60 letras)", tab = "cabezas", deco = "boina", price = 350 },
```

---

## TAREA B — FICHAS DE HISTORIA de los guardianes y las Pistas

### B.1 Las Pistas y sus guardianes (no cambies nombres ni a quién va cada uno)

- **La Primavera** (toca **la Melodía**): Mayor **Colibrí Esmeralda**;
  Menores **Flor de Cerezo**, **Osito Explorador**, **Bellota Surfista**.
- **El Desierto** (**el Ritmo**): Mayor **T-Rex** (un fósil gigante: sus
  pasos eran el bombo del desierto); Menores **Chiva Patinadora**, **Abuelo
  Obrero** (construía los caminos de las caravanas), **Robot Monociclo**
  (minero de las dunas).
- **El Invierno** (**la Armonía**): Mayor **Oso Polar con Gafas** (el sabio
  del coro); Menores **Zorro Ártico**, **Pingüino Tobogán**, **Copo de Nieve**.
- **El Volcán** (**los Graves**): Mayor **Fénix** (el único que entiende que
  de un final nace otra canción); Menores **Dragón Bebé**, **Rey Slime** (de
  magma), **Geoda de Amatista**.
- **La Selva** (**el Timbre**, cada animal un instrumento): Mayor **Tucán**;
  Menores **Ajolote**, **Chigüiro Zen**, **Rana Saltarina**.
- **El Bosque de Otoño** (**el Eco**, pregunta y respuesta): Mayor
  **Grimorio Arcano** (guarda las canciones antiguas); Menores **Fantasmita**,
  **Seta Luminosa**, **Gato y Ratón** (uno llama y el otro responde).
- **La Órbita** (**el Tempo**, el reloj del universo): Mayor **Astronauta**;
  Menores **Platillo Volador**, **Cohete Retro**, **Sonda Satélite**.
- **El Núcleo** (**el Pulso**): seis guardianes que eran piezas vivas de la
  Mesa Mayor: **Giroscopio**, **Teseracto**, **Hélice de ADN**, **Galaxia
  Espiral**, **Ecualizador**, **Núcleo Atómico**.
- **El Campamento** (no son guardianes; familia del Campamento de Aria):
  **Morita** (la perrita del creador del juego, con su pelota de tenis) y la
  **Pareja de Gala** (bailan cogidos de la mano).

### B.2 Qué escribir

Para cada uno de los **36**: una ficha con **tres frases cortas**:
1. `quien`: quién es y qué hacía en su Pista (qué sonido cuidaba).
2. `silencio`: qué le pasó cuando llegó el Silencio (enmudecido, gris…).
3. `recuerda`: un detalle tierno o curioso que recuerda (algo que se pueda
   imaginar: un objeto, una costumbre, un sonido).

Y para cada una de las **7 Pistas + el Núcleo**: `lema` (una frase que
diga su Pista, máx. 70 letras) y `antes` (cómo sonaba antes del Fundido,
máx. 140 letras).

Reglas de escritura (las del juego, obligatorias):
- **Máximo 140 letras por frase.** Español neutro y sencillo.
- **Mostrar, no explicar**: nada de reglas de juego ("toca para girar",
  "consigue diamantes"…). Sugiere, no expliques.
- Tono **melancólico y cálido**, nunca infantil ni de chiste fácil.
- **Nunca** reveles que la Línea es la voz de Lira.
- Coda no es "malo malísimo": su pena explica lo que hizo, pero no lo excusa.
- Morita y la Pareja de Gala: son de la familia del creador; trátalos con
  cariño, sin bromas a su costa.

### B.3 Formato de entrega (exacto)

```lua
return {
	pistas = {
		primavera = { lema = "...", antes = "..." },
		desierto = { lema = "...", antes = "..." },
		invierno = { lema = "...", antes = "..." },
		volcan = { lema = "...", antes = "..." },
		selva = { lema = "...", antes = "..." },
		bosque = { lema = "...", antes = "..." },
		orbita = { lema = "...", antes = "..." },
		nucleo = { lema = "...", antes = "..." },
	},
	guardianes = {
		colibri_esmeralda = { quien = "...", silencio = "...", recuerda = "..." },
		-- … los 36, con ESTOS ids:
	},
}
```

Los ids de los 36 (úsalos tal cual):
colibri_esmeralda, flor_cerezo, oso_explorador, bellota_surfista,
t_rex, chiva_patinadora, abuelo_obrero, robot_monociclo,
oso_polar, zorro_artico, pinguino_tobogan, copo_nieve,
fenix, dragon_bebe, rey_slime, geoda_amatista,
tucan, ajolote, chiguiro_zen, rana_saltarina,
grimorio_arcano, fantasmita, seta_luminosa, gato_raton,
astronauta, platillo_volador, cohete_retro, sonda_satelite,
giroscopio, teseracto, helice_adn, galaxia_espiral, ecualizador, nucleo_atomico,
morita, pareja_gala

---

## Entrega

Devuelve **dos bloques de código** (o dos archivos):

1. `AdornosNuevos.luau`: los 12 `DECOS.<id> = { ... }` y, al final, las 12
   fichas de la tienda (A.4) dentro de una tabla
   `local FICHAS = { ... }`.
2. `GuardianLore.luau`: la tabla de B.3 completa.

Antes de entregar, revisa tú mismo:
- [ ] 12 adornos, con los `id` exactos, entre 8 y 60 piezas cada uno.
- [ ] Solo `vox`, `piece`, `pixels`, `rgb`, `INK`, `BRASS`, `CREAM` y los
      materiales de la lista. Ninguna otra función.
- [ ] Los puestos se apoyan en y = 1.4 (no flotan ni se hunden en la cabeza).
- [ ] 36 guardianes y 8 lugares, ninguna frase de más de 140 letras.
- [ ] Ninguna regla de juego en voz alta y ningún spoiler de Lira.
- [ ] El código Luau es válido (comas entre campos, `end }` al cerrar cada
      adorno, comillas cerradas).

Gracias. Yo los pruebo en Studio y te devuelvo lo que haya que corregir a
través del dueño.
