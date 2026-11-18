# Encargo para Grok: imágenes de los pases y productos de Mixing Line

(18/11/2026) Para hacer los ICONOS que Roblox enseña en la ventana de compra
de cada pase (Game Pass) y producto (Developer Product) de Mixing Line, y que
salen también en la página del juego. Hoy no tienen imagen propia o tienen
una de relleno.

## Cómo es el juego (para acertar con el estilo)

- Mixing Line es un juego de ritmo de Roblox: una línea (un cubo que deja
  estela) avanza sola y giras al golpe de la música.
- El estilo de los menús es **"cabaña"**: madera de nogal oscura, filos y
  piezas de **latón/oro viejo**, pergamino crema, tinta marrón. Nada
  infantil, nada chillón.
- En 3D todo es **vóxel** (bloques limpios, como piezas de juguete de
  madera y metal), con luz cálida de atardecer.
- **Sin emojis, sin texto, sin números, sin el logo de Roblox ni el de
  Robux.** Roblox pone el nombre y el precio al lado.

## Formato (igual para todas)

- PNG cuadrado de **512 × 512**, sin transparencia en el borde (Roblox lo
  recorta en círculo en algunas pantallas: lo importante, en el centro,
  dentro de un círculo de unos 420 px).
- Fondo: **azul noche o nogal muy oscuro** con un leve degradado y un
  **filete fino de latón** alrededor (como los iconos de
  `dancing-line/assets/productos/`, que ya existen y sirven de muestra).
- El objeto, **grande y centrado**, en 3D vóxel con buena luz, un brillo
  suave detrás (halo cálido) y sombra de contacto.
- Que se distinga a 64 px: siluetas claras, pocos elementos.
- Nombre del archivo: el de la tabla (en minúsculas).

## Las imágenes

### Pases (se compran una vez)

| Archivo | Qué es | Qué dibujar |
|---|---|---|
| `pase_vip.png` | VIP: +50 % de notas para siempre, título VIP y nombre dorado | Medallón redondo de latón con una estrella de cuatro puntas crema en el centro y una cinta granate; fondo azul noche. |

> **CAMBIO (18/11/2026, el dueño): "si no ponemos lo mismo estaríamos
> estafando a la gente".** Los pases que son un OBJETO del juego (Pack
> Premium, Aura dorada, Halo de luz, Capa real, Gafas estrella, Estela de
> notas) ya NO los dibuja Grok: su icono es una **foto real del objeto en
> 3D** sacada en Studio (`dancing-line/assets/pases/`, ya puesta en
> Roblox). Grok solo hace lo de abajo, que no es un objeto que se lleve
> puesto. Y si alguna vez dibuja algo que existe en el juego, tiene que ser
> **igual** que en el juego (se le pasan las fotos de `assets/pases/`).

### Productos (se compran las veces que se quiera)

| Archivo | Qué es | Qué dibujar |
|---|---|---|
| `prod_notas_x2_15.png` | Notas x2 durante 15 minutos | **Frasco pequeño** de poción ámbar con corcho y un rayo; un reloj de arena pequeño al lado. |
| `prod_notas_x2_30.png` | Notas x2 durante 30 minutos | El mismo frasco pero **más grande y turquesa**, con dos notas musicales dentro. |
| `prod_suerte_pesca.png` | Suerte de pesca x3, 30 min | Frasco violeta con un **pez dorado** dentro y un trébol de cuatro hojas en la etiqueta (sin letras). |
| `prod_notas_500.png` | 500 notas | Un **montoncito de monedas** de oro con una nota musical grabada. |
| `prod_notas_1500.png` | 1.500 notas | Una **bolsa de tela granate** atada con cordón de oro, llena de monedas-nota. |
| `prod_notas_3000.png` | 3.000 notas | Un **cofre pequeño de nogal** abierto, rebosante de monedas-nota. |
| `prod_notas_5000.png` | 5.000 notas | Un **cofre grande** desbordado de monedas-nota con una gema violeta encima. |
| `prod_fast_pass_siguiente.png` | Fast Pass: abre la siguiente Pista | Un **portal de piedra y latón** con una sola puerta abriéndose y una flecha de luz entrando. |
| `prod_fast_pass_todas.png` | Fast Pass: abre todas las Pistas | Siete **portales pequeños** en abanico (cada uno de un color apagado: verde, ámbar, azul, rojo, turquesa, violeta, plata) con un camino de latón que los une. |
| `prod_corazon_1.png` | 1 corazón (revivir en un checkpoint) | Un **corazón rojo vóxel** con brillo, sobre una caja-checkpoint de latón. |
| `prod_corazones_5.png` | 5 corazones | Cinco corazones vóxel apilados en pirámide sobre la misma caja. |

## Qué NO hacer

- Nada de estilo dibujos animados infantil ni colores neón saturados.
- Nada de texto, números, precios, "x2", "VIP" escrito, ni símbolos de
  Robux.
- Nada copiado de otro juego (ni Dancing Line ni otros): todo original.
- Ninguna persona real ni marca.

## Entrega

Una carpeta `pases_y_productos/` con los PNG con los nombres de la
tabla. El dueño la pondrá en `dancing-line/assets/pases/` y Claude los sube
y se los pone a cada pase y producto en Roblox.
