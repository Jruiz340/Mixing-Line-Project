# Encargo para Grok: el diseño de los juegos de mesa

(18/11/2026) El dueño: "la UI de los juegos la veo muy simple; que esté
bien decorado todo dentro, bonito y de calidad, bien trabajado". Y luego:
"envíame el archivo para decirle a Grok que se ocupe del tema del diseño,
que él lo hace mejor".

**Qué hay hoy (para que sepas qué cambia)**
- **El club de juegos** (en la plaza, bajo la pérgola): 8 mesas con
  ajedrez, damas, reversi, 4 en línea y tres en raya.
- **La Galería de juegos** (bajo tierra, donde estaba el laberinto): una
  sala de ladrillo con 15 mesas, una por juego: cinco en línea, hex, tres
  en raya gigante, go, mancala, nim, el zorro y las ocas, hasami, avance,
  clobber, konane, alquerque, tablut, ataxx y serpientes y escaleras.
- **La pantalla del tablero** (`BoardGamesUI.luau`): un tablón de madera
  con texto Nunito, casillas de colores planos y botones de pergamino. Las
  fichas son círculos de color, y en algunos juegos letras ("R" para el
  rey, "X"/"O", números). Funciona, pero se ve simple.
- **En la mesa 3D**, la última jugada se marca con un cuadrado de neón
  demasiado fuerte.

**Cómo usarlo**
1. Pega en Grok el **BLOQUE 0** una sola vez.
2. Luego los encargos **A, B, C, D y E**, de uno en uno.
3. Lo que entregue, guárdalo en
   `dancing-line\assets\grok\juegos-mesa-v5\`, con la misma estructura que
   los paquetes v5 (las carpetas `png`, el índice `png_index.json`, el
   Config `.lua` y un `.md` corto). Yo lo recorto, lo subo y lo monto en
   `BoardGamesUI` y en las mesas.

**Prioridad**: A y B (la pantalla y las fichas) son lo que más se nota.
Después C (el contrincante y los globos), D (las marcas) y E (los
cuadros de la sala).

---

## BLOQUE 0 (pegar primero, una vez)

```
You are the UI art director for "Mixing Line", a Roblox rhythm game. You
already designed our v5 packages (typography "Mixing Rótulo", loading
screen, pause & settings, the rhythm wheel). KEEP EXACTLY THAT VISUAL
LANGUAGE: a cozy cabin at dusk — dark walnut wood, aged brass, cream
parchment, red/green wax seals, soft warm light, Blender-rendered
objects, voxel-friendly but NOT childish, low saturation. Titles in cream
"Mixing Rótulo" lettering (brass/gold ONLY for prizes and records), body
text Nunito. One main button per screen. No emojis anywhere.

Deliver like the v5 packages:
- mockups 1920x1080 + one phone test 2376x1080,
- png/ pieces at @2x with png_index.json (ScaleType, SliceCenter, pad),
- a Config .lua with every element as { t, p, r = {x,y,w,h}, id, anim }
  from the SAME numbers that draw the mockups, plus a short design .md,
- transparent PNGs, NO text baked into images (I render all text),
- original art only (no real-world brands, no copied board designs).
```

---

## A. La pantalla del tablero — `tablero-v5`

```
Design the BOARD GAME PANEL that opens when the player sits at a table. It
sits on the right side of the screen (the 3D table stays visible on the
left). Elements:
- a carved walnut panel with brass corners, a parchment header for the
  game name and a small subtitle line ("You (light) vs Machine (dark)");
- two PLAYER CARDS (left player / right player): round portrait frame,
  name plate, the side's piece color as a small token, and a glow when it
  is that player's turn; the machine opponent uses the portrait from C;
- a TURN BAR with a timer (brass arc or sand-glass that empties; real
  seconds, I fill the number);
- the BOARD FRAME: one 9-slice frame that fits square boards (3x3 up to
  19x19), plus a hexagonal variant (11x11 hex, rhombus shape) and a long
  variant for mancala (2 rows of pits + 2 stores) and for snakes & ladders
  (10x10 path);
- board backgrounds (tileable): light wood, dark wood, green felt, slate,
  parchment grid (for go: lines on wood);
- BUTTONS (normal / hover / pressed / disabled), wood-and-parchment like
  the pause buttons: "Play vs the machine" (the main one, the only gold
  one), "Resign", "Play again", "Pass", "Roll the die" (with a die icon);
- a small INFO/HINT strip at the bottom (rules in one line, captured
  count, score), parchment ribbon style;
- the END card: win / lose / draw over the panel, with a ribbon and a
  small trophy for the win (brass), plus "Play again".
Phone: the panel becomes a bottom sheet (board centered, buttons in one
row under it).
```

## B. Las fichas de cada juego — `fichas-v5`

```
Design top-down PIECE SPRITES (512x512, transparent, soft contact shadow,
light from top-left) for these games, two sides each unless noted:
- go / five-in-a-row: black and white stones (slate and shell);
- hex: red and blue hexagonal tokens;
- reversi: a disc with dark and light faces (also a 3-frame flip);
- checkers & alquerque & hasami: round wooden men, light and dark, and a
  KING version (crowned, brass ring);
- breakthrough (avance) and clobber and konane: pawns/stones, two sides;
- tablut: dark attackers, light defenders and the KING (light, with a
  small brass crown, clearly bigger);
- fox and geese: ONE FOX (rust-orange, unmistakably a fox head from
  above) and the GEESE (white with orange beak);
- nim: a single wooden STICK (matchstick-like, no fire);
- mancala: SEEDS (small glass/stone beads, 4 tints) and an empty pit and
  store texture;
- ataxx: two blob-like gems (green and purple);
- big tic-tac-toe (ultimate): brass X and cream O marks, plus a BIG mark
  version that covers a whole won sub-board;
- snakes & ladders: 2 player pawns (cone shape, light and dark) and a die
  (6 faces, pips, wood).
Also a stacked-piece badge ("2" pieces in one cell) as an empty brass ring
(I write the number).
```

## C. El contrincante y los globos — `automata-v5`

```
When you play against the machine, a small brass AUTOMATON sits on the
other chair (clockwork, voxel-friendly, friendly but not childish: round
glass eye, key on its back, tiny gears). Deliver:
- its PORTRAIT for the player card in 5 moods: neutral, thinking,
  happy (it won / good move), surprised (you made a great move), sad
  (it lost);
- a front/side/back REFERENCE sheet so I can build it in 3D voxels;
- SPEECH BUBBLES for the board screen in the same parchment as our
  existing dialogue bubbles: a normal bubble, a "thinking" bubble (three
  dots that animate: 3 frames) and a small "shout" bubble (for "Your
  turn!"), all 9-slice, tail left and tail right.
```

## D. Marcas en el tablero — `marcas-v5`

```
Small overlays drawn on top of a cell (transparent, 256x256):
- LAST MOVE: a subtle brass corner bracket or thin ring (must NOT cover the
  piece and must be calm, not neon);
- LEGAL MOVE: a small soft dot (cream with dark outline), and a variant
  for "capture possible" (a small ring);
- SELECTED piece: a warm glow ring under the piece;
- WON SUB-BOARD tint for big tic-tac-toe (light and dark versions);
- hex EDGE bands: red top/bottom and blue left/right border strips that
  frame the hex board so each player knows which sides to connect.
```

## E. Los cuadros de la Galería — `galeria-arte-v5`

```
Wall art for the underground "Games Gallery" (a warm brick hall with
wooden beams and lamps): 15 framed PAINTINGS, one per game, each showing
that game in an evocative way (no text): five-in-a-row, hex, ultimate
tic-tac-toe, go, mancala, nim, fox and geese, hasami, breakthrough,
clobber, konane, alquerque, tablut, ataxx, snakes and ladders. Also:
2 long BANNERS (cloth, wax seal, no text) for the entrance and the back
wall, and 3 small decorative posters (dice, a trophy, a clockwork
automaton). Square 1024x1024 for paintings, 512x1536 for banners.
```

---

**Lo que NO hace falta pedirle a Grok**
- Los tableros y las mesas 3D: los hago yo en Roblox con estas texturas.
- Los textos: los pongo yo con la letra del juego (nada de texto dentro de
  las imágenes, así sirve para cualquier idioma).
- Los sonidos de las fichas: ya los busco yo.
