# automata-v5 · El contrincante y sus globos

Un **pequeño autómata de latón** que se sienta en la otra silla cuando juegas contra la máquina. Amable pero no infantil: cabeza de caja con placa de esmalte crema, **un solo ojo grande de vidrio** con pupila ámbar y párpados de latón, ceja de cobre en dos piezas, boca de rejilla, mejillas de lamparita, **engranajes por orejas**, chimenea de cobre (echa vapor cuando piensa o se sorprende), antena con bolita, ventanita con engranajes en el pecho y **llave de cuerda en la espalda**. Modelado en Blender con formas de caja y cilindro, así que se pasa bien a vóxeles.

## Ánimos (retratos 512x512, círculo, fondo incluido)
| id | cuándo | lectura |
|---|---|---|
| `automata_retrato_neutral` | esperando / tu turno | párpado a media altura, ceja recta, boca recta |
| `automata_retrato_pensando` | su turno | mira arriba a la derecha, ceja ladeada, cabeza inclinada, vapor |
| `automata_retrato_contento` | gana / buena jugada suya | ojo sonriente (párpado inferior curvo), sonrisa, mejillas encendidas |
| `automata_retrato_sorpresa` | tu gran jugada | ojo muy abierto, pupila pequeña, boca en O, vapor |
| `automata_retrato_triste` | pierde | párpado caído en diagonal, ceja preocupada, cabeza gacha, antena apagada |

**Encaje en la tarjeta:** van en `tarjeta_*_retrato` de `tablero-v5` (68x68 en 1x escritorio, 74x74 móvil), entre `retrato_fondo` y `retrato_marco`, con el mismo encuadre que el retrato del jugador. El aro de latón tapa el borde: la ventana visible es el 79 % central, y la cabeza está encajada ahí. Las maquetas de `tablero-v5` ya los usan.

## Referencia 3D
`automata_referencia_3vistas.png` (3272x1104): frente, lado derecho y espalda en ortográfica a la misma escala, más una vista 3/4. Rejilla: **1 cuadro = 1 vóxel (0,1 u)**, línea gruesa cada 5. Las líneas punteadas marcan la tapa de la cabeza, el ojo y los hombros; la línea oscura es el suelo. Vistas sueltas transparentes: `automata_vista_*`.

Medidas en vóxeles (aprox.): alto total 29 (con chimenea) · cabeza 11 de ancho x 10 de fondo x 9 de alto, centro a 20,5 del suelo · ojo Ø 4,5 con bisel · torso 12 x 9 x 10 · brazos Ø 2, 8 de largo · piernas 3 x 3 x 4 · pies 3,5 x 5 x 1,5 · llave: eje de 3,5, dos lazos de Ø 3.
Paleta: latón `#A88E66`/`#7E6844`, latón pulido `#D9BE85`, cobre `#A8684A`, esmalte `#EDE2C8`, nogal `#4A3222`, iris `#1C262C`, pupila (luz) `#FFB25E`, mejillas `#E89A6A`.

## Globos (9-slice, SliceScale 0.5, @2x)
El mismo pergamino con aro de madera y filete de latón que las burbujas de diálogo que ya tenéis. Cola a la izquierda (`_izq`) y a la derecha (`_der`).
- `globo_normal_*`: diálogo normal.
- `globo_pensando_*` + `puntos_pensando_1..3`: los tres puntos se animan en 3 frames (0,25 s por frame); el punto activo sube y se oscurece.
- `globo_grito_*`: grito pequeño ("¡Tu turno!"); el estallido va en las esquinas, que no se estiran.

## Piezas (19)
| id | tamaño | ScaleType | SliceCenter | uso |
|---|---|---|---|---|
| `automata_retrato_neutral` | 512x512 | Fit |  | Neutral: esperando su turno. Va en tarjeta_*_retrato (68x68 en 1x; 74x74 móvil) entre retrato_fondo y retrato_marco de tablero-v5; la ventana visible es el 79 % central. |
| `automata_retrato_pensando` | 512x512 | Fit |  | Pensando: mira arriba, ceja ladeada, vapor por la chimenea. Va en tarjeta_*_retrato (68x68 en 1x; 74x74 móvil) entre retrato_fondo y retrato_marco de tablero-v5; la ventana visible es el 79 % central. |
| `automata_retrato_contento` | 512x512 | Fit |  | Contento: ganó o hizo una buena jugada (ojo sonriente, mejillas encendidas). Va en tarjeta_*_retrato (68x68 en 1x; 74x74 móvil) entre retrato_fondo y retrato_marco de tablero-v5; la ventana visible es el 79 % central. |
| `automata_retrato_sorpresa` | 512x512 | Fit |  | Sorpresa: hiciste una gran jugada (ojo abierto, pupila pequeña, boca en O, vapor). Va en tarjeta_*_retrato (68x68 en 1x; 74x74 móvil) entre retrato_fondo y retrato_marco de tablero-v5; la ventana visible es el 79 % central. |
| `automata_retrato_triste` | 512x512 | Fit |  | Triste: perdió (párpado caído, ceja preocupada, cabeza gacha, antena apagada). Va en tarjeta_*_retrato (68x68 en 1x; 74x74 móvil) entre retrato_fondo y retrato_marco de tablero-v5; la ventana visible es el 79 % central. |
| `automata_referencia_3vistas` | 3272x1104 | Fit |  | Hoja de referencia para vóxeles: frente, lado (derecho), espalda y 3/4. Ortográficas a la misma escala; rejilla: 1 cuadro = 1 vóxel (0,1 u), línea gruesa cada 5. Cotas punteadas: tapa de la cabeza, ojo, hombros. Línea oscura = suelo. |
| `automata_vista_frente` | 768x1024 | Fit |  | Vista frente suelta, fondo transparente. |
| `automata_vista_lado` | 768x1024 | Fit |  | Vista lado suelta, fondo transparente. |
| `automata_vista_espalda` | 768x1024 | Fit |  | Vista espalda suelta, fondo transparente. |
| `automata_vista_tres_cuartos` | 1024x1024 | Fit |  | Vista tres cuartos suelta, fondo transparente. |
| `globo_normal_izq` | 420x232 | Slice | [124, 70, 350, 130] | Globo normal del autómata, cola abajo a la izquierda. 9-slice (SliceScale 0.5). Texto dentro de la caja menos 40 px (1x) por lado. |
| `globo_pensando_izq` | 300x210 | Slice | [112, 72, 228, 86] | Globo 'pensando' (cola de burbujitas a la izquierda). 9-slice. Pon encima puntos_pensando_1..3 centrados (animación 3 frames, 0,25 s por frame). |
| `globo_grito_izq` | 360x250 | Slice | [112, 96, 264, 126] | Globo 'grito' pequeño (¡Tu turno!), cola a la izquierda. 9-slice; el estallido va en las esquinas y no se deforma. Texto 1 línea. |
| `globo_normal_der` | 420x232 | Slice | [70, 70, 296, 130] | Globo normal del autómata, cola abajo a la derecha. 9-slice (SliceScale 0.5). Texto dentro de la caja menos 40 px (1x) por lado. |
| `globo_pensando_der` | 300x210 | Slice | [72, 72, 188, 86] | Globo 'pensando' (cola de burbujitas a la derecha). 9-slice. Pon encima puntos_pensando_1..3 centrados (animación 3 frames, 0,25 s por frame). |
| `globo_grito_der` | 360x250 | Slice | [96, 96, 248, 126] | Globo 'grito' pequeño (¡Tu turno!), cola a la derecha. 9-slice; el estallido va en las esquinas y no se deforma. Texto 1 línea. |
| `puntos_pensando_1` | 136x56 | Fit |  | Puntos de 'pensando', frame 1/3 (el punto 1 sube y se oscurece). Fit, se coloca centrado en globo_pensando. |
| `puntos_pensando_2` | 136x56 | Fit |  | Puntos de 'pensando', frame 2/3 (el punto 2 sube y se oscurece). Fit, se coloca centrado en globo_pensando. |
| `puntos_pensando_3` | 136x56 | Fit |  | Puntos de 'pensando', frame 3/3 (el punto 3 sube y se oscurece). Fit, se coloca centrado en globo_pensando. |

Config: `AutomataConfig.lua`: retratos por ánimo, qué ánimo usar en cada momento y la posición de cada globo relativa a la tarjeta de la máquina (escritorio y móvil), con los mismos números que dibujan las maquetas.
