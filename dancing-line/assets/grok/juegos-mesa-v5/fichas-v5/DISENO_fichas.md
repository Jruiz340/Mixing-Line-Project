# fichas-v5 · Fichas de los juegos de mesa (Mixing Line)

Sprites cenitales Blender (Cycles), 44 piezas: 512x512 (X/O grandes 1024x1024, almacén de mancala 512x1024), fondo transparente,
sombra de contacto suave, luz arriba-izquierda. Materiales: pizarra, concha, arce, nogal, ébano, latón, cera, vidrio. Sin texto.

## Archivos
- `png/` — todas las piezas. `png_index.json` — archivo, w, h, uso, juego, ScaleType (Fit), SliceCenter (null), pad (0), cuerpo (ancho/alto del cuerpo sin sombra, fracción del sprite).
- `FichasConfig.lua` — cada pieza `{ t, p, r = {x, y, w, h}, id, anim, png }`, p = juego. **r en unidades de casilla**: Position = celda + r.xy·tam, Size = r.wh·tam.
  Así el cuerpo queda centrado y ocupa ~86 % de la casilla (rey de tablut 94 %, semillas 24 % del hoyo, X/O grandes 92 % del subtablero).

## Notas
- Reversi: `reversi_oscura` → `reversi_giro_1` → `reversi_giro_2` (de canto) → `reversi_giro_3` → `reversi_clara` (40 ms por fotograma, y al revés para volver).
- Damas/alquerque/hasami comparten `dama_*`; los reyes llevan corona y aro de latón pulido.
- Clobber y konane usan `canto_claro` / `canto_oscuro`; avance usa `avance_peon_*`.
- Tablut: el rey es claro, con corona de latón y claramente más grande.
- Mancala: `mancala_hoyo` y `mancala_almacen` son el hueco vacío tallado (ponlos sobre `fondo_madera_media` del tablero); semillas en 4 tonos, repártelas al azar dentro.
- Dado: `dado_1` … `dado_6` (anim tirar: alterna caras al azar y frena).
- `insignia_pila`: aro de latón vacío para "2", "3"… (número en Nunito ExtraBold crema con sombra).

## Piezas
| id | juego | px | cuerpo (fracción del sprite) | uso |
|---|---|---|---|---|
| `go_piedra_negra` | go_cinco | 512x512 | [0.691, 0.697] | Piedra negra (pizarra) |
| `go_piedra_blanca` | go_cinco | 512x512 | [0.684, 0.684] | Piedra blanca (concha) |
| `hex_ficha_roja` | hex | 512x512 | [0.629, 0.711] | Ficha hexagonal roja (punta arriba) |
| `hex_ficha_azul` | hex | 512x512 | [0.629, 0.711] | Ficha hexagonal azul (punta arriba) |
| `reversi_oscura` | reversi | 512x512 | [0.684, 0.686] | Disco, cara oscura |
| `reversi_clara` | reversi | 512x512 | [0.688, 0.689] | Disco, cara clara |
| `reversi_giro_1` | reversi | 512x512 | [0.684, 0.473] | Giro 1/3 (50°) |
| `reversi_giro_2` | reversi | 512x512 | [0.684, 0.1] | Giro 2/3 (canto) |
| `reversi_giro_3` | reversi | 512x512 | [0.703, 0.521] | Giro 3/3 (130°) |
| `dama_clara` | damas | 512x512 | [0.711, 0.715] | Pieza clara (arce) |
| `dama_oscura` | damas | 512x512 | [0.717, 0.719] | Pieza oscura (nogal) |
| `dama_clara_rey` | damas | 512x512 | [0.711, 0.715] | Rey claro: corona y aro de latón |
| `dama_oscura_rey` | damas | 512x512 | [0.717, 0.719] | Rey oscuro: corona y aro de latón |
| `avance_peon_claro` | avance | 512x512 | [0.533, 0.533] | Peón claro |
| `avance_peon_oscuro` | avance | 512x512 | [0.533, 0.535] | Peón oscuro |
| `canto_claro` | clobber_konane | 512x512 | [0.676, 0.58] | Canto rodado claro |
| `canto_oscuro` | clobber_konane | 512x512 | [0.668, 0.564] | Canto rodado oscuro |
| `tablut_atacante` | tablut | 512x512 | [0.518, 0.52] | Atacante (oscuro) |
| `tablut_defensor` | tablut | 512x512 | [0.518, 0.518] | Defensor (claro) |
| `tablut_rey` | tablut | 512x512 | [0.732, 0.732] | Rey (claro, más grande, corona de latón) |
| `zorro` | zorro_ocas | 512x512 | [0.703, 0.705] | Zorro (cabeza vista desde arriba) |
| `oca` | zorro_ocas | 512x512 | [0.67, 0.701] | Oca (blanca, pico naranja) |
| `nim_palito` | nim | 512x512 | [0.521, 0.648] | Palito de madera (sin fuego), en diagonal |
| `semilla_ambar` | mancala | 512x512 | [0.518, 0.443] | Semilla ámbar |
| `semilla_verde` | mancala | 512x512 | [0.52, 0.445] | Semilla verde |
| `semilla_azul` | mancala | 512x512 | [0.52, 0.443] | Semilla azul |
| `semilla_rubi` | mancala | 512x512 | [0.521, 0.445] | Semilla rubí |
| `mancala_hoyo` | mancala | 512x512 | [0.738, 0.742] | Hoyo vacío tallado |
| `mancala_almacen` | mancala | 512x1024 | [0.723, 0.823] | Almacén vacío tallado (alto) |
| `ataxx_gema_verde` | ataxx | 512x512 | [0.592, 0.527] | Gema verde |
| `ataxx_gema_morada` | ataxx | 512x512 | [0.57, 0.525] | Gema morada |
| `marca_x` | tres_en_raya | 512x512 | [0.494, 0.498] | X de latón |
| `marca_o` | tres_en_raya | 512x512 | [0.592, 0.592] | O crema |
| `marca_x_grande` | tres_en_raya | 1024x1024 | [0.494, 0.497] | X grande: cubre un subtablero ganado |
| `marca_o_grande` | tres_en_raya | 1024x1024 | [0.592, 0.592] | O grande: cubre un subtablero ganado |
| `serpientes_peon_claro` | serpientes | 512x512 | [0.482, 0.482] | Peón cónico claro |
| `serpientes_peon_oscuro` | serpientes | 512x512 | [0.484, 0.484] | Peón cónico oscuro |
| `dado_1` | serpientes | 512x512 | [0.473, 0.488] | Dado de madera, cara 1 |
| `dado_2` | serpientes | 512x512 | [0.492, 0.486] | Dado de madera, cara 2 |
| `dado_3` | serpientes | 512x512 | [0.482, 0.496] | Dado de madera, cara 3 |
| `dado_4` | serpientes | 512x512 | [0.473, 0.473] | Dado de madera, cara 4 |
| `dado_5` | serpientes | 512x512 | [0.492, 0.506] | Dado de madera, cara 5 |
| `dado_6` | serpientes | 512x512 | [0.484, 0.479] | Dado de madera, cara 6 |
| `insignia_pila` | comun | 512x512 | [0.643, 0.645] | Insignia de pila: aro de latón vacío (el número lo escribes tú) |
