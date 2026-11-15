# TIENDA PREMIUM v3: escaparate ilustrado

Es la misma tienda de la v2 (mismos productos y precios de ejemplo) convertida en un **escaparate de juego**: objetos renderizados en Blender sobre pedestales y estantes, con foco de luz, carteles de madera, sellos de cera, etiquetas colgantes y estandartes. Todo son **PNG** (no hay 3D en vivo, así que no se traba en el celular).

> Regla de diseño: **un solo foco por página**, que es el objeto con luz + el ÚNICO botón dorado. Todo lo demás es secundario (botón oscuro, sin luz).

## Qué hay en el zip

| Carpeta | Contenido |
|---|---|
| `00_VISTA_PREVIA.jpg` | Las 6 pantallas en una sola imagen (para verlas rápido en el celu) |
| `mockups/` | 01–06 pantallas a 1920×1080 · 01b Destacado ya comprado · 07a/07b prueba de teléfono 2376×1080 · 08 storyboard de movimiento · 09 hoja de piezas y arte · 10 antes/después |
| `ui_png/` | 55 piezas 2D (botones, cintas, etiquetas, sellos de tinta, foco, rayos, pared, tarima, cortina, cuerda…) + `ui_png_index.json` |
| `arte/` | 28 objetos renderizados (pack, insignia VIP, 3 pociones, accesorios, busto, placas, estandarte, pedestal, estante, cartel, sello de cera, tesoro…) |
| `iconos/` | Iconos blancos que se tiñen (nota, cerrar, más, check…) |
| `roblox/` | `TiendaPremiumV3Config.lua`, `Kit3.lua`, `TiendaPremiumV3.client.lua`, `TiendaPremiumV3Server.server.lua` |
| `scripts/` | Los scripts que generan mockups, arte y config (por si quieres cambiar algo y regenerar) |

## Las páginas

1. **Destacado.** El Pack Premium es un cofre abierto con corona y gema sobre un pedestal con foco y un sello de cera **“4 EN 1”**. Debajo lleva una cinta morada, 4 fichas con lo que trae y el botón dorado **R$ 499**. El **Pase VIP** va en un pedestal más pequeño, con luz suave, el sello **“+50 % NOTAS”** y un botón oscuro **R$ 299**.
2. **Potenciadores.** Tres pociones en un estante. La x3 (la más grande) tiene el foco y el botón dorado. La poción activa lleva un halo y una cinta verde **“ACTIVO · 42:10”**, que es el tiempo real que le queda. Arriba cuelga un tablón con “Tus notas ahora x1.5”.
3. **Accesorios.** A la izquierda, un maniquí con la corona equipada sobre una tarima, con placa y cinta “EQUIPADA”. A la derecha, 2 estantes con los objetos y una etiqueta colgante de precio en cada uno. Las etiquetas de lo que ya es tuyo dicen **TUYO** en verde. Lo bloqueado se ve oscuro, con candado y “Nivel 20”.
4. **Títulos.** El título equipado es un estandarte morado con foco, “Superestrella” en dorado y una vista del jugador con el título sobre su nombre. Los demás títulos son placas de madera colgadas en 2 columnas, cada una con su botón (precio o “Equipar”). La bloqueada está apagada, con candado y “Se desbloquea: 10 niveles”.
5. **Notas.** Un tesoro que crece de izquierda a derecha (monedas, bolsa, cofre, gema) sobre pedestales cada vez más altos. Los sellos de cera **+10 % / +20 % / +35 %** son reales: 1 200 por 99, 3 000 por 199 y 7 500 por 399 frente al paquete de 500 por 49. La gema tiene el foco, la cinta “MEJOR VALOR” y el botón dorado.
6. **Revelación de compra.** Al comprar el Pack, el cofre aparece con monedas y gemas volando, la cinta **“¡ES TUYO!”** y el botón dorado **“Equipar ahora”**.

El marco es igual en todas las páginas: una viga arriba, el cartel “TIENDA PREMIUM” colgando, las **pestañas como discos de madera en una cuerda** (cada una con su mini objeto), el saldo de notas con “+” (que lleva a Notas) y el botón de cerrar.

## Cómo montarlo en Roblox (sin 3D, solo PNG)

1. **Sube las imágenes** de `ui_png/`, `arte/` e `iconos/` (Asset Manager → Bulk Import) y pega cada `rbxassetid://…` en `C.Imagenes` de `TiendaPremiumV3Config.lua`. Si una queda vacía, se ve un hueco gris; así puedes probar antes de subir todo.
2. En **ReplicatedStorage** crea la carpeta `TiendaPremiumV3` y mete dentro `TiendaPremiumV3Config` y `Kit3` (ModuleScripts).
3. `TiendaPremiumV3.client.lua` va como LocalScript en **StarterPlayerScripts**.
4. `TiendaPremiumV3Server.server.lua` va como Script en **ServerScriptService**. Es opcional: sin él, la tienda funciona en modo DEMO con los datos de ejemplo.
5. Pon tus IDs en `C.Datos`: `gamepassId` para el Pack y el VIP, y `productId` para pociones, accesorios, títulos y notas.
6. Para abrir la tienda desde tu botón del HUD: `ReplicatedStorage.TiendaPremiumV3.Abrir:Fire("Destacado")`. También acepta `"Notas"`, `"Accesorios"`, etc.

### Cómo funciona por dentro (para Claude)
- `scripts/tienda3.py` dibuja cada mockup y **graba cada elemento** (pieza, arte, texto, precio, grupo, línea) con su rect en px de diseño. `make_config3.py` vuelca esos elementos a `C.Paginas`, `C.Marco`, `C.Pestanas`, `C.PaginasTuyo` y `C.Revelacion`. Así el juego tiene **exactamente** las mismas posiciones que los mockups.
- `Kit3.construir(parent, elementos)` los convierte en GuiObjects dentro de un marco de 1920×1080 con `UIScale` (k = min(ancho/1920, alto/1080)). La viga, la pared y el velo cubren todo el ancho.
- Los elementos con `id` se pueden tocar:
  - `Comprar_<id>` es el CTA de cada producto (botón, etiqueta colgante o cinta);
  - `Pestana_<Nombre>`, `Cerrar`, `MasNotas` y `EquiparAhora`;
  - y hay textos dinámicos: `Saldo`, `Multiplicador`, `Nombre_Equipado`, `Nombre_TituloEquipado` y `Vista_Titulo`.
- Los textos y precios que caen dentro de un botón pasan a ser sus hijos. Así `K.ponerTexto(cta, …)` cambia “R$ 149” por “TUYO”, “Equipar”, “Equipado” o “ACTIVO · mm:ss” según el **estado real**.
- **PUENTE** (arriba del cliente): `estado()`, `equipar(tipo,id)` y `comprar(item, esPase)`. Es el único sitio que habla con el servidor.

### Movimiento (ver `mockups/08_storyboard_movimiento.png`)
| Momento | Qué pasa | Tween |
|---|---|---|
| Abrir | Blur 0→18, la viga y el marco bajan 40 px | `velo` 0.25 s, `marco` 0.30 s Quint |
| Entrada | Los elementos con `anim` entran en escalera de 0.05 s | `pop` (héroe 0.6→1), `caer` (−60 px), `golpe` (sello 1.6→1 y +25°), `balanceo` (etiquetas y placas ±6°, Elastic) |
| Ambiente | Los rayos del foco giran 360° en 60 s, y el botón dorado late 1→1.04 cada 4 s | `girar`, `latido` |
| Tocar | El botón baja a 0.94 y rebota | `presion` / `soltar` |
| Cambiar pestaña | La página nueva entra con la misma escalera | — |
| Comprar Pack | Pantalla de revelación | `revelacion` |

Con **Movimiento reducido** activado (`GuiService.ReducedMotionEnabled`), todo aparece directo, sin pop, balanceo ni latido.

## Precios honestos (no romper)
- El precio que se ve es el **real** de `GetProductInfoAsync` (Product o GamePass). `precio` en `C.Datos` solo sirve para Studio. Si no hay precio real, el botón muestra “…” y **no vende**.
- No hay precios tachados ni temporizadores falsos. El único contador es el tiempo que de verdad le queda a un potenciador activo, y si compras otro, se **suma**.
- Los % de Notas se calculan sobre el paquete base. Si cambias cantidades o precios, recalcula los sellos.
- El logo de Robux no se dibuja: se usa el glifo `utf8.char(0xE002)`. En los mockups aparece un hueco “R$” en su lugar.
- El texto es apto para todas las edades: nada de “¡COMPRA YA!”.

## Antes y después (`mockups/10_antes_despues.png`)
| v2 | v3 |
|---|---|
| Panel con lista y tarjetas planas | Pack y VIP sobre pedestales iluminados |
| Pestañas de texto en una barra | Discos de madera colgados de una cuerda |
| Todo con el mismo peso visual | Un foco por página |
| Precio dentro de una caja | Etiquetas colgantes, sellos de cera y placas |

## Límites conocidos
- El **maniquí** de Accesorios muestra siempre la corona. Lo que cambia es el nombre de la placa. Si quieres ver el accesorio real equipado, renderiza un busto por accesorio o usa un `ViewportFrame` con el avatar.
- Roblox no tiene Lilita One ni Fredoka. Se usan **FredokaOne** (títulos) y **BuilderSans** (texto), que se parecen pero no son iguales. El dorado de los títulos es un `UIGradient`.
- La **capa real** se ve algo cónica y el **halo** es un aro dorado simple. Los dos se pueden mejorar en `scripts/comun/arte3.py`.
- El servidor es **de referencia**: el saldo de notas usa el atributo `Notas` como ejemplo, y los desbloqueos (Nivel 20, 10 niveles) quedan marcados para conectarlos a tu progreso real.
- Lo probé compilando con `luau-compile` y `luau-analyze` (sin errores fuera de los globales de Roblox). **No lo probé dentro de Roblox Studio.**
