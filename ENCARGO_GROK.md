# Encargo para Grok: imágenes y videos de Mixing Line

**Cómo usarlo**
1. Pega primero en Grok el **BLOQUE 0** (la guía de estilo), en la misma
   conversación donde vayas a generar todo.
2. Después pega los encargos **de uno en uno** (cada `###` es una imagen o
   un video). Una imagen por mensaje sale mucho mejor que pedirlas todas a
   la vez.
3. Si un encargo pide fondo MAGENTA, es a propósito: yo quito ese color y la
   imagen queda transparente. Si Grok pone sombras, degradados o brillos
   magenta en el fondo, pídele que lo repita.
4. Guarda cada archivo con **el nombre exacto** que está en el título, en la
   carpeta:
   `C:\Users\namen\Desktop\Mixing-Line-Project\dancing-line\assets\grok\`
   (PNG para imágenes y MP4 para videos). Si un encargo sale mal, genera
   varias versiones y guarda la mejor; si dudas entre dos, guarda las dos
   con `_a` y `_b` al final.
5. Yo me encargo del resto: recortar, quitar el magenta, achicar a 1024 px
   (el máximo de Roblox), subirlas y ponerlas en el juego.

**Lo que NO hace falta pedirle a Grok**
- Los **iconos** (las 93 pegatinas): ya son nuestros. Los dibujo con código,
  así que yo mismo les cambio los colores a la paleta nueva, más elegante.
  Dibujos sueltos de Grok no saldrían iguales entre sí.
- Los **modelos 3D** (personajes, animales, piezas de ajedrez 3D, muebles):
  los armo yo en Roblox. De Grok solo pido **referencias** (sección G) para
  guiarme.
- Los **sonidos** y la **música**: Grok no los hace. Los busco yo en la
  biblioteca de Roblox.

**Prioridad**: si no da tiempo para todo, haz primero A, E y C, y luego el
resto en orden.

---

## BLOQUE 0: guía de estilo (pegar primero)

```
You are the art director for "Mixing Line", a Roblox rhythm game. A glowing
line runs forward on its own and the player taps to make it turn 90 degrees
on the beat of the music. The game was too childish (pastel, bubbly), so we
are redesigning it.

NEW ART DIRECTION:
- Elegant, rustic, cozy, minimalist. Not childish, but warm and fun.
- Think: a mountain wood cabin at night with warm lamp light, a music room
  with walnut wood, brass details, cream paper, vinyl records.
- The hero element is always THE LINE: a clean, thick, glowing coral-red
  path (#E8574A) that zigzags at right angles.
- Low-poly / voxel (small cubes) for anything 3D-looking. NEVER round,
  blobby, inflated or "clay" shapes.
- Clean, readable shapes, soft cinematic lighting, subtle film grain allowed.
- No real brands, no logos of other games, no real people, no text unless I
  ask for it explicitly.

PALETTE (use these, nothing neon-pastel):
- Night navy      #1B1E2B
- Charcoal        #2A2838
- Walnut wood     #6B4429
- Honey wood      #B07A45
- Cream paper     #F2EAD8
- Brass gold      #D9A441
- Line coral-red  #E8574A
- Deep teal       #2FA59A
- Burgundy        #7A2333

TRANSPARENCY RULE: when I say "MAGENTA BACKGROUND", put the object alone,
centered, on a perfectly flat pure #FF00FF background: no shadow on the
background, no gradient, no vignette, no reflections, no magenta or pink
inside the object, crisp clean edges, nothing touching the borders.
```

---

## A. Pantalla de carga y entrada al juego

### A1 `carga_fondo.png` (16:9, lo más grande posible)
```
Key art for a game loading screen, 16:9, no text. A dark, misty alpine
valley at blue hour: layered voxel-style mountains in night navy and
charcoal, a few pine trees, a tiny warm-lit wooden cabin in the distance.
A single thick glowing coral-red line (#E8574A) runs from the bottom-left
toward the horizon, zigzagging in sharp 90-degree turns over floating
square stone tiles, leaving a soft glow on the fog. Small floating golden
diamonds along the path. Cinematic, calm, elegant, high detail. Keep the
LEFT THIRD of the image darker and calmer (the logo will go there). Use the
style guide palette.
```

### A2 `logo_mixing_line.png` (3:1 o 16:9) — MAGENTA BACKGROUND
```
Game logo wordmark that reads exactly "MIXING LINE" (two words, all caps,
spelled exactly like that). Bold geometric sans-serif letters in cream
(#F2EAD8) with a thin brass-gold (#D9A441) outline and a subtle bevel. A
thick coral-red (#E8574A) line passes under the words, making two
right-angle zigzag turns like a path, ending in a small glowing square
head. Elegant, premium, not childish, no mascots. MAGENTA BACKGROUND.
```
*(Si las letras salen mal escritas, no pasa nada: guarda también una versión
sin letras, solo con la línea, como `logo_linea.png`. Las letras las pongo
yo con una fuente.)*

### A3 `aviso_icono.png` (1:1) — MAGENTA BACKGROUND
```
A minimal flat icon for a photosensitivity warning: a stylized eye made of
clean cream (#F2EAD8) strokes with three short brass-gold flash rays above
it. Thick uniform line weight, rounded line ends, no fill, no text.
MAGENTA BACKGROUND.
```

### A4 `carga_loop.mp4` (video, 16:9, 6 a 10 s, que se pueda repetir en bucle)
```
Animate this loading-screen scene [attach carga_fondo.png]: very slow
camera push-in, fog drifting gently, the coral-red line pulses softly with
light traveling along it like a heartbeat, golden diamonds slowly rotate,
tiny snow particles. Calm, seamless loop (the last frame must match the
first), no text, no cuts.
```
*(Ojo: en Roblox, subir videos pide tener la cuenta verificada con
documento. Si no se puede, uso A1 quieta con animación hecha en código.)*

---

## B. Bienvenida (sustituye al avatar saludando)

### B1 `bienvenida_vinilo.png` (1:1) — MAGENTA BACKGROUND
```
A top-down vinyl record, glossy black grooves, center label in burgundy
(#7A2333) with a thin brass ring and a small coral-red zigzag line symbol
in the middle (no text). Elegant, realistic lighting, slight reflection
streak. MAGENTA BACKGROUND.
```

### B2 `bienvenida_rayos.png` (16:9)
```
Abstract background: dark night navy (#1B1E2B) with soft volumetric stage
light beams in warm brass and coral coming from the bottom, faint dust
particles, subtle film grain. Empty center (text will go there), no
objects, no text.
```

---

## C. La tienda: cabaña de madera

**Texturas**: TODAS cuadradas (1:1), **"seamless tileable"** (que se
repitan sin que se note el borde), vistas de frente, planas, sin sombras de
perspectiva y sin objetos encima.

### C1 `tex_suelo_tablones.png`
```
Seamless tileable texture, flat orthographic top view: warm walnut wood
floor planks (#6B4429 to #8A5A36), long boards with subtle grain, small
dark gaps between boards, satin finish, evenly lit, no perspective, no
vignette.
```
### C2 `tex_pared_troncos.png`
```
Seamless tileable texture, flat front view: horizontal log-cabin wall,
round honey-wood logs (#B07A45) stacked, with darker chinking between them,
visible bark-free grain, evenly lit, no perspective.
```
### C3 `tex_techo_tejas.png`
```
Seamless tileable texture, flat view: rustic wooden roof shingles in rows,
weathered dark brown and charcoal, slightly irregular, evenly lit.
```
### C4 `tex_alfombra.png`
```
Seamless tileable texture, flat top view: elegant rug pattern, burgundy
(#7A2333) base with a brass-gold (#D9A441) geometric border motif made of
right-angle zigzag lines and tiny music-note shapes, woven fabric look,
evenly lit.
```
### C5 `tex_papel_pared.png`
```
Seamless tileable texture: vintage wallpaper, deep teal-green (#1F4A44)
with a subtle repeating brass damask pattern built from small treble clefs
and zigzag lines, slightly aged paper, evenly lit.
```
### C6 `tex_piedra.png`
```
Seamless tileable texture: rustic stacked fieldstone wall for a fireplace,
warm grey stones with mortar, evenly lit, flat front view.
```

**Interfaz de la tienda (pantalla)**
### C7 `ui_panel_madera.png` (1:1) — MAGENTA BACKGROUND
```
A flat UI panel frame for a game menu, front view: rectangle with a 40px
border of polished walnut wood with visible grain, small brass corner
plates with screws on all four corners, inside a plain flat cream (#F2EAD8)
paper area with no texture in the middle. Perfectly symmetric, straight
edges, no perspective, no text. MAGENTA BACKGROUND outside the frame.
```
### C8 `ui_boton_madera.png` (3:1) — MAGENTA BACKGROUND
```
A flat game UI button, front view: rounded rectangle of honey wood with a
brass rim and a darker wood lip underneath (pressed-button depth), plain
center, no text, no icon, perfectly symmetric. MAGENTA BACKGROUND.
```
### C9 `letrero_tienda.png` (2:1) — MAGENTA BACKGROUND
```
A hanging carved wooden shop sign, front view, walnut with brass chains on
top. Carved cream letters that read exactly "TIENDA", with a small
coral-red zigzag line under the word. Rustic but elegant. MAGENTA
BACKGROUND.
```

---

## D. El lobby (cuadros y carteles)

### D1 `cuadro_1.png` (3:4)
```
A framed painting for a cozy cabin wall: oil-painting style landscape of a
mountain lake at sunset with a glowing coral-red zigzag path crossing the
water. Thick ornate walnut frame with brass inner edge. Front view, no
background outside the frame (crop tightly to the frame).
```
### D2 `cuadro_2.png` (3:4)
```
A framed vintage concert poster style painting (no readable text): a
gramophone and vinyl records on a stage with warm spotlights, burgundy
curtains, brass tones. Walnut frame, front view, cropped tightly to the
frame.
```
### D3 `cuadro_3.png` (1:1)
```
A framed minimalist art print: a single coral-red line making right-angle
turns across cream paper, forming an abstract skyline of mountains, one
small golden diamond. Thin black wooden frame with white mat. Front view,
cropped to the frame.
```
### D4 `estandarte.png` (1:3, vertical) — MAGENTA BACKGROUND
```
A tall hanging fabric banner, burgundy with brass-gold trim and tassels at
the bottom, centered emblem: a coral-red zigzag line forming a stylized
music note, inside a thin brass circle. No text. Front view. MAGENTA
BACKGROUND.
```

---

## E. Juegos de mesa (lo más importante de esta lista)

**Las 12 piezas de ajedrez 2D.** Usa esta plantilla 12 veces, cambiando
`[PIEZA]` y `[COLOR]`. Todas deben verse **de la misma colección**: genera
primero el rey blanco, y si sale bien, pídele a Grok: *"same style, same
lighting, same base, now the [PIEZA] [COLOR]"*.

```
A single chess piece, [PIEZA], from an elegant music-themed chess set, 3/4
front view, centered, full piece visible. Material: [COLOR]. Every piece
stands on the same round base shaped like a vinyl record with a thin brass
ring. Music motif per piece: KING = tall piece topped with a crown whose
points end in tiny music notes; QUEEN = slender piece with a crown shaped
like a treble clef; ROOK = tower shaped like a vintage speaker/amp with a
grille; BISHOP = piece shaped like a metronome with its pendulum; KNIGHT =
horse head wearing small headphones; PAWN = simple piece whose head is an
eighth-note shape. Clean, premium, product-shot lighting, no text.
MAGENTA BACKGROUND.
```
- [COLOR] blanco = `polished cream ivory (#F2EAD8) with brass accents`
- [COLOR] negro = `polished dark walnut / charcoal (#2A2838) with brass accents`

Nombres de los archivos:
`ajedrez_rey_blanco.png`, `ajedrez_dama_blanco.png`, `ajedrez_torre_blanco.png`,
`ajedrez_alfil_blanco.png`, `ajedrez_caballo_blanco.png`, `ajedrez_peon_blanco.png`
y los mismos con `_negro`.

### E2 Damas: `damas_blanca.png`, `damas_negra.png`, `damas_reina_blanca.png`, `damas_reina_negra.png` (1:1) — MAGENTA BACKGROUND
```
A single checkers piece seen from above at a slight angle, styled as a
small vinyl record disc with grooves, center label [COLOR LABEL], thin
brass rim. [For the KING version: two discs stacked with a tiny brass crown
on top.] Product-shot lighting, no text. MAGENTA BACKGROUND.
```
- blanca: `cream ivory disc with coral-red label`
- negra: `black glossy disc with brass-gold label`

### E3 Tres en raya: `tresenraya_x.png`, `tresenraya_o.png` (1:1) — MAGENTA BACKGROUND
```
A game mark for tic-tac-toe: an "X" built from two thick glowing coral-red
(#E8574A) line segments, like the game's line, with small square ends and
a soft glow. (O version: a ring built from the same thick line in deep
teal #2FA59A, made of 8 straight segments, so it looks like an octagon.)
Front view, no text. MAGENTA BACKGROUND.
```

### E4 Cuatro en raya: `cuatro_ficha_roja.png`, `cuatro_ficha_dorada.png` (1:1) — MAGENTA BACKGROUND
```
A single connect-four game disc, front view, thick coin shape. [Red
version: coral-red #E8574A] [Gold version: brass gold #D9A441], with an
embossed small zigzag line symbol in the center and a beveled rim. Product
lighting, no text. MAGENTA BACKGROUND.
```

### E5 Tableros (1:1, vista desde arriba, sin perspectiva)
- `tablero_ajedrez.png`:
```
Perfect top-down orthographic view of an 8x8 chessboard, squares in maple
cream and dark walnut inlay, thin brass border with small music-note
engravings in the corners, no pieces, no text, no perspective, the board
fills the whole image edge to edge.
```
- `tablero_tresenraya.png`:
```
Perfect top-down view of a tic-tac-toe board: square walnut wood slab with
the 3x3 grid carved in as thin brass-inlaid lines, empty cells, no pieces,
no text, fills the image edge to edge.
```
- `tablero_cuatro.png`:
```
Front view of an empty connect-four frame: 7 columns by 6 rows of round
holes, frame in dark walnut wood with brass bolts, no discs, no text,
perfectly straight, fills the image.
```

### E6 Referencia 3D (solo para guiarme) `ref_ajedrez_3d.png` (16:9)
```
Concept sheet: the full music-themed chess set (king, queen, rook, bishop,
knight, pawn) lined up side by side, front view, built in a VOXEL /
blocky low-poly style (made of small cubes) with brass, walnut and cream
materials, neutral grey background, even lighting.
```

---

## F. Insignias de los logros (1:1, para las insignias de Roblox, en círculo)

Usa esta plantilla 17 veces, cambiando `[SÍMBOLO]`:

```
A circular game achievement badge, flat front view: brass-gold (#D9A441)
outer ring with small engraved notches, inner disc in night navy
(#1B1E2B), in the center a [SÍMBOLO] drawn in cream (#F2EAD8) with a
coral-red (#E8574A) accent, clean bold shapes, subtle emboss, no text.
The circle fills the image; the corners outside the circle are pure
#FF00FF magenta.
```

| Archivo | Logro | [SÍMBOLO] |
|---|---|---|
| `logro_primer_paso.png` | Primer paso | a single footprint next to a short zigzag line |
| `logro_primera_victoria.png` | ¡Lo lograste! | a checkered finish flag |
| `logro_segunda_oportunidad.png` | Segunda oportunidad | a heart inside a small box (checkpoint) |
| `logro_coleccionista.png` | Coleccionista | three small diamonds stacked |
| `logro_perfecto.png` | Perfecto | ten tiny diamonds in a ring around a big one |
| `logro_realeza.png` | Realeza | a crown with three points |
| `logro_ritmo_puro.png` | Ritmo puro | a metronome with a lightning bolt |
| `logro_persistente.png` | Persistente | a cracked block being rebuilt with an arrow looping back |
| `logro_maratonista.png` | Maratonista | a winged running shoe |
| `logro_ahorrador.png` | Ahorrador | a stack of coins with a music note |
| `logro_con_estilo.png` | Con estilo | a top hat with a star |
| `logro_creador.png` | Creador | a hammer crossed with a pencil over a grid |
| `logro_amigo_animales.png` | Amigo de los animales | a paw print with a small heart |
| `logro_cuidador.png` | Cuidador | a brush and a carrot crossed |
| `logro_jinete.png` | Jinete | a horseshoe |
| `logro_ladron_pollitos.png` | Ladrón de pollitos | a small chick with a mask over its eyes |
| `logro_guardabosques.png` | Guardabosques | a pine tree with a ranger hat |

---

## G. Referencias voxel de los 6 personajes que voy a rehacer (para guiarme)

El estilo que quieres es el de Morita, el Chigüiro, el T-Rex y la Pareja de
Gala. Si puedes, **adjunta en Grok una captura de Morita o del T-Rex** de la
tienda para que copie el estilo. Plantilla:

```
Character turnaround concept sheet for a voxel game character (made only of
small cubes, Minecraft-like but more detailed and cute-elegant, NOT round):
[PERSONAJE]. Show FRONT view, SIDE view and 3/4 view side by side, same
scale, neutral light grey background, even lighting, no text. The character
is small and chunky (about as tall as it is long), designed to run.
```

| Archivo | [PERSONAJE] |
|---|---|
| `ref_zorro.png` | an arctic fox, white fur, teal scarf, fluffy blocky tail |
| `ref_pinguino.png` | a penguin wearing a red winter hat with a white pompom, sliding pose |
| `ref_colibri.png` | an emerald hummingbird with a long thin beak, wings mid-flap |
| `ref_oso_polar.png` | a polar bear wearing round glasses and a blue scarf |
| `ref_fantasmita.png` | a small cute ghost holding a lantern, square shape with a wavy bottom |
| `ref_rey_slime.png` | a green translucent slime king with a golden crown and a red cape |

---

## H. Videos promocionales (para la página del juego y redes)

Formato 16:9, de 8 a 10 s, sin texto (lo pongo yo). Puedes adjuntar las
imágenes A1 y los cuadros para mantener el estilo.

### H1 `promo_valle.mp4`
```
Cinematic flythrough: a glowing coral-red line races across floating
stone tiles over a misty voxel mountain valley at night, turning sharply
at 90 degrees on every beat, collecting golden diamonds that burst into
light, the camera follows behind and slightly above. Elegant, energetic,
no text.
```
### H2 `promo_cabana.mp4`
```
Slow cinematic dolly through a cozy voxel wooden cabin shop at night:
warm lamp light, walnut shelves, glass display cases with small voxel
characters inside, a vinyl record spinning on a gramophone, snow outside
the window. Calm, elegant, no text.
```
### H3 `promo_logo.mp4`
```
Logo reveal: on a dark night navy background, a coral-red glowing line
draws itself with sharp right-angle turns, then the line wraps under the
words "MIXING LINE" (cream letters, brass outline) which fade in; soft
light sweep, ends on a still frame. 6 seconds.
```

---

## Resumen: archivos que necesito

- **A** (4): `carga_fondo`, `logo_mixing_line` (y/o `logo_linea`), `aviso_icono`, `carga_loop.mp4`
- **B** (2): `bienvenida_vinilo`, `bienvenida_rayos`
- **C** (9): 6 texturas `tex_*`, `ui_panel_madera`, `ui_boton_madera`, `letrero_tienda`
- **D** (4): `cuadro_1`, `cuadro_2`, `cuadro_3`, `estandarte`
- **E** (24): 12 piezas de ajedrez, 4 de damas, 2 de tres en raya, 2 de cuatro en raya, 3 tableros, `ref_ajedrez_3d`
- **F** (17): insignias `logro_*`
- **G** (6): referencias `ref_*`
- **H** (3): videos `promo_*`

Mientras tanto sigo con el trabajo que no depende de esto (catálogo de
líneas, adornos, personajes voxel, animales...). Cuando las imágenes estén
en la carpeta, me avisas y las meto.
