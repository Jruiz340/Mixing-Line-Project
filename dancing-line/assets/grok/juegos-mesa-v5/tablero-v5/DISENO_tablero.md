# tablero-v5 · La pantalla del tablero (Mixing Line)

Estilo v5: cabaña al anochecer. Nogal oscuro tallado, filetes y escuadras de latón envejecido (Blender), pergamino crema,
sellos de cera, luz cálida. Títulos en Mixing Rótulo (tinta sobre pergamino, crema sobre madera); cuerpo en Nunito.
Un solo botón dorado: **Jugar contra la máquina**. Ningún PNG lleva texto.

## Archivos
- `png/` — 78 piezas @2x (SliceScale = 0.5 en Roblox). `png/fondos`, `png/botones`, `png/iconos`.
- `png_index.json` — por pieza: archivo, w, h, uso, ScaleType (Slice / Fit / Tile), SliceCenter (px de la imagen @2x, como Rect(l, t, r, b)), pad (px @2x de sombra alrededor de la caja visible).
- `TableroConfig.lua` — pantallas `inicio`, `partida`, `final_victoria`, `final_derrota`, `final_empate`, `hex`, `mancala`, `serpientes` (1920x1080) y `movil` (2376x1080).
  Cada elemento `{ t, p, r = {x, y, w, h}, id, anim }` con r relativo al padre en px 1x. Las imágenes ya incluyen su pad: colócalas tal cual.
- `mockups/` — 01 inicio · 02 partida · 03-05 finales · 06 móvil · 07-09 variantes (hex, mancala, serpientes). El texto de las maquetas es de ejemplo.

## Cómo se monta
- **Panel** (escritorio): x 1056, y 24, 840x1032 a la derecha; la mesa 3D queda visible a la izquierda.
- **Móvil**: el panel pasa a hoja inferior (`hoja_inferior` + `hoja_asa`), tablero centrado de 640, tarjetas y barra de turno a los lados, tres botones en fila debajo.
- **Brillo de turno**: `tarjeta_jugador_turno` va ENCIMA de `tarjeta_jugador` (centro transparente). anim `brillo_turno`: transparencia 0.15 ↔ 0.45, 1.6 s, seno.
- **Reloj**: `reloj_esfera` + `reloj_arco_XXX` encima (11 pasos, 100 → 0 %, vacía en sentido horario). Cambia de imagen según segundos/total. Número en Mixing Rótulo crema.
- **Barra de turno**: `turno_pista` + `turno_relleno` (9-slice horizontal; encoge el ancho con el tiempo).
- **Marco de tablero cuadrado** (`marco_tablero_cuadrado`, 3x3 a 19x19): el hueco interior empieza a **30 px (1x)** del borde de la caja visible. Pon el fondo (Tile) a 28 px para que quede bajo el labio.
  `marco_tablero_serpientes` y `marco_tablero_mancala` usan la misma medida.
- **Fondos Tile** (512 @2x): `fondo_madera_clara`, `fondo_madera_oscura`, `fondo_madera_media`, `fondo_fieltro_verde`, `fondo_pizarra`, `fondo_pergamino`, y las rejillas
  `rejilla_go_madera` (líneas por el centro de la casilla: TileSize = tamaño de casilla) y `rejilla_pergamino` (borde de casilla). `punto_estrella_go` para los hoshi.
- **Hex 11x11** (`marco_tablero_hex`, Fit, 1610x1032 @2x = 805x516 a 1x incluida la sombra):
  casillas con punta arriba, ancho 40.0 px a 1x. Rombo interior (1x, coordenadas de la imagen) [[56.0, 56.0], [516.0, 56.0], [749.3, 460.1], [289.3, 460.1]].
  Centro de la casilla (q, r) = origen [102.7, 84.9] + (40.0·(q + r/2), 40.0·√3/2·r). Escala todo por igual si cambias el tamaño.
  `casilla_hex_clara` / `casilla_hex_media` miden 88x100 @2x (44x50 a 1x: 40 + 2 de margen por lado).
- **Botones** (4 estados cada uno, 9-slice): `boton_oro_*` solo para Jugar contra la máquina; `boton_pergamino_*` (Pasar, Tirar el dado, Jugar otra vez); `boton_madera_*` (Rendirse).
  Icono a la izquierda del texto: `icono_maquina`, `icono_pasar`, `icono_dado`, `icono_bandera`, `icono_reiniciar`, `icono_jugar`, `icono_trofeo` (versiones `_tinta` para oro/pergamino y `_crema` para madera).
  Texto Nunito ExtraBold, tinta #3A281B (crema #EFE3C8 sobre madera; gris #786E60 desactivado). Presionado: el PNG ya baja la cara.
- **Cinta de ayuda**: `cinta_info` (9-slice, colas fijas). **Separador**: `separador_laton` (Fit 600x24).
- **Bandejas**: `bandeja_capturas` (9-slice; en móvil se gira 90°). Las fichas capturadas/restantes van apiladas dentro.
- **Final**: velo negro 55 % sobre el panel, `final_tarjeta` (9-slice), `final_cinta_victoria|derrota|empate` (Fit) con el título en Mixing Rótulo crema,
  victoria = `final_destello` (girando lento) + `final_trofeo_laton`; derrota = `final_sello_oscuro`; empate = `final_sello_verde` (`final_sello_rojo` de reserva para récords). Botón Jugar otra vez (pergamino).
- **Retratos**: `retrato_fondo` + foto + `retrato_marco`. En las maquetas hay un marcador provisional; la máquina usará el retrato de C.

## anim (sugerencias)
entrar_derecha (panel 0.35 s desde x+60, Quad Out) · subir (hoja móvil) · brillo_turno · vaciar / vaciar_arco · pulso_suave (botón oro: escala 1 ↔ 1.03, 2 s) ·
tirar (botón dado) · aparecer (velo 0 → 0.55) · caer_rebote (tarjeta final, Back Out) · desplegar (cinta: ancho 0.6 → 1) · girar_lento (destello 12 s/vuelta) · brillo (trofeo) · sellar (sello: escala 1.4 → 1, 0.2 s).

## Piezas
| id | archivo | px @2x | ScaleType | SliceCenter | pad | uso |
|---|---|---|---|---|---|---|
| `panel_tablero` | png/panel_tablero.png | 864x864 | Slice | [208, 208, 656, 656] | 52 | Panel de nogal tallado con escuadras de latón (escritorio). 9-slice. |
| `hoja_inferior` | png/hoja_inferior.png | 864x864 | Slice | [208, 208, 656, 656] | 52 | Hoja inferior del móvil: mismo nogal, solo esquinas de arriba. 9-slice (el borde de abajo queda fuera de pantalla). |
| `hoja_asa` | png/hoja_asa.png | 264x52 | Fit | - | 0 | Asa de arrastre de la hoja inferior (móvil). |
| `cabecera_pergamino` | png/cabecera_pergamino.png | 896x264 | Slice | [100, 100, 796, 164] | 28 | Cabecera de pergamino para el nombre del juego y el subtítulo. 9-slice. |
| `tarjeta_jugador` | png/tarjeta_jugador.png | 816x304 | Slice | [104, 104, 712, 200] | 40 | Tarjeta de jugador (nogal). 9-slice. |
| `tarjeta_jugador_turno` | png/tarjeta_jugador_turno.png | 816x304 | Slice | [100, 100, 716, 204] | 40 | Brillo cálido alrededor de la tarjeta del jugador que tiene el turno (mismo tamaño que la tarjeta, encima). 9-slice. |
| `placa_nombre` | png/placa_nombre.png | 432x112 | Slice | [48, 48, 384, 64] | 16 | Placa de latón y pergamino para el nombre del jugador. 9-slice. |
| `retrato_fondo` | png/retrato_fondo.png | 224x224 | Fit | - | 16 | Fondo del retrato (debajo de la foto o del autómata de C). |
| `retrato_marco` | png/retrato_marco.png | 224x224 | Fit | - | 16 | Aro de latón perlado del retrato (encima de la foto; centro transparente). |
| `hueco_ficha` | png/hueco_ficha.png | 96x96 | Fit | - | 8 | Hueco de latón para la ficha de color del jugador (pon encima el sprite de fichas-v5). |
| `medallon_vs` | png/medallon_vs.png | 152x152 | Fit | - | 16 | Medallón de nogal y latón entre las dos tarjetas (escribe 'VS' o deja vacío). |
| `turno_pista` | png/turno_pista.png | 624x76 | Slice | [42, 36, 582, 40] | 12 | Pista de la barra de turno (hundida). 9-slice horizontal. |
| `turno_relleno` | png/turno_relleno.png | 624x76 | Slice | [42, 36, 582, 40] | 12 | Relleno de pergamino de la barra de turno (se vacía con el tiempo). 9-slice horizontal. |
| `reloj_esfera` | png/reloj_esfera.png | 152x152 | Fit | - | 12 | Esfera del reloj de turno (latón y nogal). El número de segundos va encima. |
| `reloj_arco_000` | png/reloj_arco_000.png | 152x152 | Fit | - | 12 | Arco de latón del reloj al 0 % (se vacía en sentido horario). Encima de la esfera. |
| `reloj_arco_010` | png/reloj_arco_010.png | 152x152 | Fit | - | 12 | Arco de latón del reloj al 10 % (se vacía en sentido horario). Encima de la esfera. |
| `reloj_arco_020` | png/reloj_arco_020.png | 152x152 | Fit | - | 12 | Arco de latón del reloj al 20 % (se vacía en sentido horario). Encima de la esfera. |
| `reloj_arco_030` | png/reloj_arco_030.png | 152x152 | Fit | - | 12 | Arco de latón del reloj al 30 % (se vacía en sentido horario). Encima de la esfera. |
| `reloj_arco_040` | png/reloj_arco_040.png | 152x152 | Fit | - | 12 | Arco de latón del reloj al 40 % (se vacía en sentido horario). Encima de la esfera. |
| `reloj_arco_050` | png/reloj_arco_050.png | 152x152 | Fit | - | 12 | Arco de latón del reloj al 50 % (se vacía en sentido horario). Encima de la esfera. |
| `reloj_arco_060` | png/reloj_arco_060.png | 152x152 | Fit | - | 12 | Arco de latón del reloj al 60 % (se vacía en sentido horario). Encima de la esfera. |
| `reloj_arco_070` | png/reloj_arco_070.png | 152x152 | Fit | - | 12 | Arco de latón del reloj al 70 % (se vacía en sentido horario). Encima de la esfera. |
| `reloj_arco_080` | png/reloj_arco_080.png | 152x152 | Fit | - | 12 | Arco de latón del reloj al 80 % (se vacía en sentido horario). Encima de la esfera. |
| `reloj_arco_090` | png/reloj_arco_090.png | 152x152 | Fit | - | 12 | Arco de latón del reloj al 90 % (se vacía en sentido horario). Encima de la esfera. |
| `reloj_arco_100` | png/reloj_arco_100.png | 152x152 | Fit | - | 12 | Arco de latón del reloj al 100 % (se vacía en sentido horario). Encima de la esfera. |
| `marco_tablero_cuadrado` | png/marco_tablero_cuadrado.png | 688x688 | Slice | [140, 140, 548, 548] | 44 | Marco del tablero cuadrado (3x3 a 19x19). Centro transparente con sombra interior. 9-slice. |
| `marco_tablero_serpientes` | png/marco_tablero_serpientes.png | 688x688 | Slice | [140, 140, 548, 548] | 44 | Marco de serpientes y escaleras (10x10): cerezo con filete de fieltro verde. 9-slice. |
| `marco_tablero_mancala` | png/marco_tablero_mancala.png | 1208x548 | Slice | [140, 140, 1068, 408] | 44 | Marco largo de mancala (2 filas de hoyos + 2 almacenes). 9-slice. |
| `marco_tablero_hex` | png/marco_tablero_hex.png | 1610x1032 | Fit | - | 44 | Marco en rombo para hex 11x11 (casillas con punta arriba). Fit; geometría interior en el .md. |
| `casilla_hex_clara` | png/casilla_hex_clara.png | 88x100 | Fit | - | 0 | Casilla hexagonal (punta arriba) de arce, 40 px de ancho a 1x. |
| `casilla_hex_media` | png/casilla_hex_media.png | 88x100 | Fit | - | 0 | Casilla hexagonal de madera media (alternativa). |
| `fondo_madera_clara` | png/fondos/fondo_madera_clara.png | 512x512 | Tile | - | 0 | Fondo tileable de arce (512 px). ScaleType Tile, TileSize 256 a 1x. |
| `fondo_madera_oscura` | png/fondos/fondo_madera_oscura.png | 512x512 | Tile | - | 0 | Fondo tileable de nogal. |
| `fondo_madera_media` | png/fondos/fondo_madera_media.png | 512x512 | Tile | - | 0 | Fondo tileable de madera media (casillas oscuras de damas/ajedrez). |
| `fondo_fieltro_verde` | png/fondos/fondo_fieltro_verde.png | 512x512 | Tile | - | 0 | Fondo tileable de fieltro verde. |
| `fondo_pizarra` | png/fondos/fondo_pizarra.png | 512x512 | Tile | - | 0 | Fondo tileable de pizarra. |
| `fondo_pergamino` | png/fondos/fondo_pergamino.png | 512x512 | Tile | - | 0 | Fondo tileable de pergamino. |
| `rejilla_go_madera` | png/fondos/rejilla_go_madera.png | 512x512 | Tile | - | 0 | Casilla tileable de go: arce con líneas de tinta por el centro (TileSize = tamaño de casilla). |
| `rejilla_pergamino` | png/fondos/rejilla_pergamino.png | 512x512 | Tile | - | 0 | Casilla tileable de pergamino con borde de tinta (rejilla). |
| `punto_estrella_go` | png/punto_estrella_go.png | 80x80 | Fit | - | 0 | Punto de estrella (hoshi) del go. |
| `boton_oro_normal` | png/botones/boton_oro_normal.png | 552x216 | Slice | [88, 88, 464, 108] | 36 | Botón PRINCIPAL dorado (solo 'Jugar contra la máquina') · normal. 9-slice. |
| `boton_oro_hover` | png/botones/boton_oro_hover.png | 552x216 | Slice | [88, 88, 464, 108] | 36 | Botón PRINCIPAL dorado (solo 'Jugar contra la máquina') · hover. 9-slice. |
| `boton_oro_presionado` | png/botones/boton_oro_presionado.png | 552x216 | Slice | [88, 88, 464, 108] | 36 | Botón PRINCIPAL dorado (solo 'Jugar contra la máquina') · presionado. 9-slice. |
| `boton_oro_desactivado` | png/botones/boton_oro_desactivado.png | 552x216 | Slice | [88, 88, 464, 108] | 36 | Botón PRINCIPAL dorado (solo 'Jugar contra la máquina') · desactivado. 9-slice. |
| `boton_pergamino_normal` | png/botones/boton_pergamino_normal.png | 552x216 | Slice | [88, 88, 464, 108] | 36 | Botón de pergamino (Jugar de nuevo, Pasar, Tirar el dado) · normal. 9-slice. |
| `boton_pergamino_hover` | png/botones/boton_pergamino_hover.png | 552x216 | Slice | [88, 88, 464, 108] | 36 | Botón de pergamino (Jugar de nuevo, Pasar, Tirar el dado) · hover. 9-slice. |
| `boton_pergamino_presionado` | png/botones/boton_pergamino_presionado.png | 552x216 | Slice | [88, 88, 464, 108] | 36 | Botón de pergamino (Jugar de nuevo, Pasar, Tirar el dado) · presionado. 9-slice. |
| `boton_pergamino_desactivado` | png/botones/boton_pergamino_desactivado.png | 552x216 | Slice | [88, 88, 464, 108] | 36 | Botón de pergamino (Jugar de nuevo, Pasar, Tirar el dado) · desactivado. 9-slice. |
| `boton_madera_normal` | png/botones/boton_madera_normal.png | 552x216 | Slice | [88, 88, 464, 108] | 36 | Botón de madera (Rendirse) · normal. 9-slice. |
| `boton_madera_hover` | png/botones/boton_madera_hover.png | 552x216 | Slice | [88, 88, 464, 108] | 36 | Botón de madera (Rendirse) · hover. 9-slice. |
| `boton_madera_presionado` | png/botones/boton_madera_presionado.png | 552x216 | Slice | [88, 88, 464, 108] | 36 | Botón de madera (Rendirse) · presionado. 9-slice. |
| `boton_madera_desactivado` | png/botones/boton_madera_desactivado.png | 552x216 | Slice | [88, 88, 464, 108] | 36 | Botón de madera (Rendirse) · desactivado. 9-slice. |
| `icono_dado_crema` | png/iconos/icono_dado_crema.png | 128x128 | Fit | - | 0 | Icono dado (crema) para botones. |
| `icono_dado_tinta` | png/iconos/icono_dado_tinta.png | 128x128 | Fit | - | 0 | Icono dado (tinta) para botones. |
| `icono_bandera_crema` | png/iconos/icono_bandera_crema.png | 128x128 | Fit | - | 0 | Icono bandera (crema) para botones. |
| `icono_bandera_tinta` | png/iconos/icono_bandera_tinta.png | 128x128 | Fit | - | 0 | Icono bandera (tinta) para botones. |
| `icono_reiniciar_crema` | png/iconos/icono_reiniciar_crema.png | 128x128 | Fit | - | 0 | Icono reiniciar (crema) para botones. |
| `icono_reiniciar_tinta` | png/iconos/icono_reiniciar_tinta.png | 128x128 | Fit | - | 0 | Icono reiniciar (tinta) para botones. |
| `icono_pasar_crema` | png/iconos/icono_pasar_crema.png | 128x128 | Fit | - | 0 | Icono pasar (crema) para botones. |
| `icono_pasar_tinta` | png/iconos/icono_pasar_tinta.png | 128x128 | Fit | - | 0 | Icono pasar (tinta) para botones. |
| `icono_maquina_crema` | png/iconos/icono_maquina_crema.png | 128x128 | Fit | - | 0 | Icono maquina (crema) para botones. |
| `icono_maquina_tinta` | png/iconos/icono_maquina_tinta.png | 128x128 | Fit | - | 0 | Icono maquina (tinta) para botones. |
| `icono_trofeo_crema` | png/iconos/icono_trofeo_crema.png | 128x128 | Fit | - | 0 | Icono trofeo (crema) para botones. |
| `icono_trofeo_tinta` | png/iconos/icono_trofeo_tinta.png | 128x128 | Fit | - | 0 | Icono trofeo (tinta) para botones. |
| `icono_jugar_crema` | png/iconos/icono_jugar_crema.png | 128x128 | Fit | - | 0 | Icono jugar (crema) para botones. |
| `icono_jugar_tinta` | png/iconos/icono_jugar_tinta.png | 128x128 | Fit | - | 0 | Icono jugar (tinta) para botones. |
| `separador_laton` | png/separador_laton.png | 1224x72 | Fit | - | 12 | Regla ornamental de latón con rombo de cera central (separa secciones). Fit, 600x24 a 1x. |
| `cinta_info` | png/cinta_info.png | 800x128 | Slice | [104, 62, 696, 66] | 20 | Cinta de pergamino de la tira de ayuda/capturas/puntos. 9-slice. |
| `bandeja_capturas` | png/bandeja_capturas.png | 208x440 | Slice | [64, 64, 144, 376] | 20 | Bandeja de fieltro con borde de latón para las fichas capturadas. 9-slice. |
| `final_tarjeta` | png/final_tarjeta.png | 736x736 | Slice | [168, 168, 568, 568] | 48 | Tarjeta del final (pergamino con marco de nogal y latón). 9-slice. |
| `final_cinta_victoria` | png/final_cinta_victoria.png | 1304x256 | Fit | - | 32 | Banda de tela del final (victoria) para el título. Fit. |
| `final_cinta_derrota` | png/final_cinta_derrota.png | 1304x256 | Fit | - | 32 | Banda de tela del final (derrota) para el título. Fit. |
| `final_cinta_empate` | png/final_cinta_empate.png | 1304x256 | Fit | - | 32 | Banda de tela del final (empate) para el título. Fit. |
| `final_destello` | png/final_destello.png | 600x600 | Fit | - | 0 | Resplandor cálido detrás del trofeo. |
| `final_trofeo_laton` | png/final_trofeo_laton.png | 386x668 | Fit | - | 0 | Trofeo de latón (solo victoria). |
| `final_sello_rojo` | png/final_sello_rojo.png | 427x424 | Fit | - | 0 | Sello de cera roja (victoria). |
| `final_sello_verde` | png/final_sello_verde.png | 427x424 | Fit | - | 0 | Sello de cera verde (empate). |
| `final_sello_oscuro` | png/final_sello_oscuro.png | 427x424 | Fit | - | 0 | Sello de cera oscura (derrota). |

## ids de la maqueta (TableroConfig)
`pantalla`, `panel`, `panel_fondo`, `cabecera`, `cabecera_titulo`, `cabecera_subtitulo`, `tarjeta_izq`, `tarjeta_izq_fondo`, `tarjeta_izq_retrato_fondo`, `tarjeta_izq_retrato`, `tarjeta_izq_retrato_marco`, `tarjeta_izq_placa`, `tarjeta_izq_nombre`, `tarjeta_izq_hueco`, `tarjeta_izq_ficha`, `tarjeta_izq_dato`, `tarjeta_der`, `tarjeta_der_fondo`, `tarjeta_der_retrato_fondo`, `tarjeta_der_retrato`, `tarjeta_der_retrato_marco`, `tarjeta_der_placa`, `tarjeta_der_nombre`, `tarjeta_der_hueco`, `tarjeta_der_ficha`, `tarjeta_der_dato`, `medallon_vs`, `medallon_vs_texto`, `turno`, `turno_pista`, `turno_relleno`, `turno_texto`, `reloj_esfera`, `reloj_arco`, `reloj_segundos`, `bandeja_izq`, `bandeja_izq_fichas`, `bandeja_der`, `bandeja_der_fichas`, `separador`, `tablero`, `tablero_fondo`, `tablero_casillas`, `tablero_marco`, `boton_jugar`, `boton_jugar_icono`, `boton_jugar_texto`, `cinta_ayuda`, `cinta_ayuda_texto`, `tarjeta_izq_brillo`, `boton_pasar`, `boton_pasar_icono`, `boton_pasar_texto`, `boton_tirar`, `boton_tirar_icono`, `boton_tirar_texto`, `boton_rendirse`, `boton_rendirse_icono`, `boton_rendirse_texto`, `final`, `final_tarjeta`, `final_cinta`, `final_titulo`, `final_destello`, `final_trofeo`, `final_marcador`, `final_frase`, `final_boton_otra`, `final_boton_otra_icono`, `final_boton_otra_texto`, `final_sello`, `hoja`, `hoja_fondo`, `hoja_asa`, `separador_izq`, `separador_der`
