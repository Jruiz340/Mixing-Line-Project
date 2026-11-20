# marcas-v5 · Marcas sobre el tablero

Superposiciones transparentes para las casillas (256x256), del mismo latón, crema y tinta que `tablero-v5` y `fichas-v5`. Nada de neón ni de rojo salvo las bandas de hex.

## Piezas (11)
| id | tamaño | ScaleType | SliceCenter | uso |
|---|---|---|---|---|
| `ultimo_movimiento_esquinas` | 256x256 | Fit |  | Última jugada: 4 escuadras de latón en las esquinas de la casilla (no tapan la ficha). Encima de la casilla, debajo de la ficha. |
| `ultimo_movimiento_aro` | 256x256 | Fit |  | Última jugada (alternativa): aro fino de latón. En hex, alrededor de la ficha (130 % de la casilla); en go, pequeño ENCIMA de la piedra (55 % de la casilla). |
| `jugada_legal_punto` | 256x256 | Fit |  | Jugada legal: punto crema con contorno oscuro (~25 % de la casilla). Opcional: latido suave de escala 0.9-1.0. |
| `jugada_captura_aro` | 256x256 | Fit |  | Captura posible: aro crema con contorno oscuro alrededor de la ficha que se puede comer (no la tapa). |
| `jugada_captura_aro_pequeno` | 256x256 | Fit |  | Captura posible en casilla vacía de destino (salto de damas/alquerque/konane): aro pequeño. |
| `seleccion_brillo` | 256x256 | Fit |  | Ficha seleccionada: brillo cálido en anillo, DEBAJO de la ficha (BlendMode normal; si quieres más luz, duplica con transparencia 0.5). |
| `subtablero_ganado_claro` | 256x256 | Slice | [64, 64, 192, 192] | Subtablero ganado (tres en raya gigante), tinte claro (para tableros oscuros). 9-slice: estíralo sobre el subtablero; encima va marca_x_grande / marca_o_grande de fichas-v5. |
| `subtablero_ganado_oscuro` | 256x256 | Slice | [64, 64, 192, 192] | Subtablero ganado, tinte oscuro (para tableros claros / pergamino). 9-slice. |
| `banda_hex_roja` | 512x40 | Slice | [24, 0, 488, 40] | Banda de borde hex ROJA (arriba y abajo). 9-slice horizontal; gírala al ángulo del borde. |
| `banda_hex_azul` | 512x40 | Slice | [24, 0, 488, 40] | Banda de borde hex AZUL (izquierda y derecha). 9-slice horizontal; gírala al ángulo del borde (60°). |
| `bordes_hex_superpuesto` | 1610x1032 | Fit |  | Las 4 bandas ya colocadas: misma imagen y caja que marco_tablero_hex (tablero-v5). Ponla justo encima del marco y debajo de las casillas. Rojo arriba/abajo, azul izquierda/derecha. |

## Cómo se usan
- **Última jugada:** `ultimo_movimiento_esquinas` (4 escuadras finas en las esquinas; no tocan la ficha). En go / hex / tableros de intersección usa `ultimo_movimiento_aro` (aro fino al borde de la casilla).
- **Jugada legal:** `jugada_legal_punto` (punto crema con contorno oscuro, 25 % de la casilla). **Captura posible:** `jugada_captura_aro` alrededor de la ficha que se puede comer; `jugada_captura_aro_pequeno` en la casilla vacía de destino de un salto.
- **Ficha seleccionada:** `seleccion_brillo` debajo de la ficha (anillo cálido suave).
- **Subtablero ganado (tres en raya gigante):** `subtablero_ganado_claro` en tableros oscuros, `subtablero_ganado_oscuro` en tableros claros; 9-slice sobre los 3x3. Encima, la X / O grande de `fichas-v5`.
- **Hex:** `bordes_hex_superpuesto` es la superposición exacta para `marco_tablero_hex` (misma imagen, 1610x1032 @2x): rojo arriba/abajo, azul izquierda/derecha, a juego con `hex_ficha_roja` / `hex_ficha_azul`.

Config: `MarcasConfig.lua` (r relativo a una casilla de 64 px; escala con la casilla real). Vista previa: `previews/d1_marcas_tablero.jpg`.
