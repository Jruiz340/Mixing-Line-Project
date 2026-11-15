# UI del juego: rediseño con sistema de diseño (solo PNG)

Rediseño del HUD de la plaza y del menú principal (Niveles, Comunidad, Récords, Perfil, Editor). Sigue la misma familia que TIENDA y TIENDA PREMIUM (madera de cabaña, oro, verde bosque), pero con **mucha menos saturación visual**:
- jerarquía clara;
- 2 acentos;
- rejilla de 8 px;
- una sola escala tipográfica;
- ornamento solo en el panel principal.

Todo es 2D: ScreenGui + ImageLabel con PNG en 9-slice. No usa ViewportFrame ni 3D. Todo el arte es original, hecho desde cero con código (texturas propias de la tienda de cabaña e íconos dibujados a mano en código). **No se incluye el logo de Robux**: hay un hueco (`slot_robux`) para el ícono oficial.

## 1. Qué hay en la carpeta

| Ruta | Contenido |
|---|---|
| `mockups/01…08` | Cada pantalla a 1920×1080. 01 = HUD con ofertas abiertas · 02 = HUD con ofertas cerradas y bandeja Creador abierta · 03 = Niveles · 04 = Récords · 05 = Comunidad · 06 = Editor arriba · 07 = Editor con la lista · 07b = menú ⋯ abierto · 07c = confirmar Borrar · 08 = Perfil |
| `mockups/09_antes_despues.png` | Comparación de cada pantalla, antes y después |
| `mockups/10_prueba_movil.png` | Prueba en pantalla 2376×1080 (22:9, como tus capturas): botones de Roblox y zonas táctiles |
| `mockups/11_piezas_png.png` | Hoja de contactos con todas las piezas e íconos |
| `mockups/12_sistema_diseno.png` | Sistema de diseño: colores, tipografía, espaciado, radios y componentes |
| `mockups/13_diagrama_*.png` | Diagrama de cada pantalla: nombre, ancla y `UDim2.fromScale` de cada elemento |
| `ui_png/` | Biblioteca de componentes (56 PNG). `ui_png_index.json` = tamaño, pad, ScaleType y SliceCenter |
| `iconos/` | 53 íconos de línea **blancos** de 128 px. Se tiñen con `ImageColor3` |
| `roblox/UIConfig.lua` | ModuleScript **generado** con IDs, piezas, tokens y todas las pantallas como datos |
| `roblox/UIKit.lua` | ModuleScript que construye cualquier pantalla desde esos datos: anclas, escala, 9-slice, botones, toggle, slider, campo de texto, scroll, avatar, menú ⋯ y diálogo |
| `roblox/HudEjemplo.client.lua` | LocalScript del HUD (abre y cierra Ofertas y Creador) |
| `roblox/MenuEjemplo.client.lua` | LocalScript del menú: pestañas, selector de nivel, toggles, slider, menú ⋯ y confirmar Borrar |
| `ejemplos/` | Fondo del mundo e imagen del nivel tomados de tus capturas, solo para los mockups |
| `scripts/` | Generadores en Python (`pipeline.sh` regenera todo) |

## 2. Sistema de diseño (reglas)

1. **Jerarquía:**
   - Un solo botón **primario (oro)** por pantalla: JUGAR, Nivel nuevo o el precio de una oferta.
   - Lo demás es **secundario** (madera) o **fantasma** (solo borde).
2. **Colores con significado:**
   - **Oro** = acción principal, moneda y selección.
   - **Verde** = éxito: tuyo, completado, activado.
   - **Rojo** = solo para borrar (y los corazones).
   - Nada más usa color fuerte.
3. **Ornamento solo arriba:** el filete dorado y las 4 tachuelas van únicamente en `panel_principal`, que es el panel de nivel superior y los diálogos. Botones, filas y tarjetas son lisos.
4. **HUD liviano:**
   - Sobre el mundo se usan paneles oscuros translúcidos (`hud_panel`, `hud_pildora`) sin madera ni oro, para que el juego se vea detrás.
   - Las ofertas se pueden plegar a una píldora.
   - Los botones de creador (Editor, Revisar, Mapear, Dueño) quedan dentro de una bandeja "Creador" plegable.
5. **Rejilla de 8 px:** márgenes de 24/32/48, separaciones de 16 y alturas de 64/72/88/104/112/128.
6. **Táctil:** cada control tiene una zona invisible de al menos `HIT_MIN = 132` px de diseño, que son 44 pt en un celular de 360 pt de alto.
7. **Zona de Roblox:** arriba a la izquierda (0,0 a 640×150 px de diseño, anclada a la izquierda) no hay nada. Por eso el chip del jugador en el menú empieza en x=664 y la tarjeta del HUD en y=168.
8. **Íconos:** estilo de línea redondeada de 10 px sobre 128, blancos y teñidos. Los tamaños estándar son 24, 32, 40 y 48.

### Colores

| Token | Hex | Uso |
|---|---|---|
| `fondo` | #140E0A | Fondo de menús (más profundo) |
| `superficie_1` | #2A1D15 | Panel principal |
| `superficie_2` | #36261C | Tarjetas, filas |
| `superficie_3` | #46322A | Elevado / presionado / campos |
| `hud` | #1A120D | HUD sobre el mundo (82 % opaco) |
| `linea` | #5A4434 | Bordes y divisores sutiles |
| `texto_1` | #F4E6CC | Texto principal |
| `texto_2` | #C4AE90 | Texto secundario |
| `texto_3` | #8C7864 | Texto terciario / desactivado |
| `oro` | #E2B04A | ACENTO 1: acción principal, moneda, selección |
| `oro_oscuro` | #A87A22 | Labio inferior del botón dorado |
| `oro_claro` | #F6D58A | Brillo del oro |
| `verde` | #5E9A4B | ACENTO 2: éxito, tuyo, activado |
| `verde_oscuro` | #3C6A30 | Labio del verde |
| `rojo` | #D0574A | Solo acciones destructivas (Borrar) |
| `rojo_oscuro` | #8E2F24 | Labio del rojo |

### Tipografía (px de diseño a 1080 de alto)

| Estilo | Tamaño/línea | Peso (mockup) | Fuente Roblox | Uso |
|---|---|---|---|---|
| `display` | 56/64 px | Bold | FredokaOne | Título de pantalla / nombre de nivel |
| `h1` | 40/48 px | Bold | FredokaOne | Título de panel |
| `h2` | 32/40 px | SemiBold | FredokaOne | Título de tarjeta / valores grandes |
| `h3` | 26/32 px | SemiBold | FredokaOne | Nombre en fila, botón |
| `cuerpo` | 24/32 px | Medium | BuilderSans Medium | Texto normal |
| `pie` | 20/24 px | Medium | BuilderSans Medium | Ayudas, fechas, créditos |
| `etiqueta` | 18/24 px | Bold | BuilderSans Bold | ETIQUETA DE SECCIÓN (mayúsculas) |

Los mockups usan Fredoka. En Roblox se sugiere **FredokaOne** para títulos y **BuilderSans** para texto (ya está en `C.FUENTES`). Espaciado: 4, 8, 16, 24, 32, 48, 64 px.

## 3. Cómo funciona el escalado (importante para Claude)

- Cada elemento tiene un **ancla**:
  - `L`: pegado a la izquierda (tarjeta del jugador, menú del HUD, chip del jugador);
  - `R`: pegado a la derecha (Ofertas, Plaza);
  - `C`: centrado (JUGAR, panel principal, barra de pestañas);
  - `FULL`: todo el ancho (fondo, velo).
- `UIKit` calcula `k = min(alto/1080, ancho/1440)`. Las posiciones se calculan como `UDim2.new(ancla, (x - ancla·1920)·k, 0, y·k)` y los tamaños como `w·k, h·k`.
  - Así, en un celular 22:9 (2376×1080, como tus capturas) los bordes se separan y el centro queda igual.
  - En una tablet 4:3 el contenido central (1440 de ancho) cabe completo.
- `SliceScale = k` y `TextSize = tamaño·k` se recalculan cada vez que cambia el tamaño de la pantalla.
- `ScreenGui.IgnoreGuiInset = true` + `ScreenInsets = DeviceSafeInsets` respetan el notch.
- Los elementos con `scroll = true` (Editor) van dentro de un `ScrollingFrame` en `C.CONTENIDO` (288,208 1344×632). El tamaño del lienzo se calcula solo.
- La columna `udim` de cada elemento en `UIConfig.lua` es el `UDim2.fromScale` de referencia para 16:9. Sirve si Claude prefiere armarlo a mano en Studio.

## 4. Pasos para montarlo

1. **Subir las imágenes.** Ve a Studio > Asset Manager > Bulk Import y sube `ui_png/` y `iconos/`. Pega los IDs en `C.ASSETS` de `UIConfig.lua` (las claves se llaman igual que los archivos).
   - `ref_vista_nivel.png` es solo de ejemplo: usa la imagen real de cada nivel.
2. **Colocar los scripts.**
   - `UIConfig` y `UIKit` van en **ReplicatedStorage** como ModuleScripts.
   - `HudEjemplo` y `MenuEjemplo` van en **StarterPlayerScripts** como LocalScripts.
3. **Probar.** Al darle Play aparece el HUD. JUGAR y los botones del HUD disparan `ReplicatedStorage.AbrirPantalla:Fire("Niveles")` (también "Records", "Comunidad", "Perfil", "Editor"). El menú se cierra con **Plaza**.
4. **Conectar datos reales.**
   - Cada elemento queda en `ui.refs[nombre]`. Por ejemplo `ui.refs.NotasValor.Text`, `ui.refs.NivelNombre.Text`, `ui.refs.Fila1Ms.Text` o `ui.refs.Cifra1Valor.Text`.
   - Los nombres están en los diagramas `13_*` y en `UIConfig.PANTALLAS`.
   - El avatar se carga solo con `Players:GetUserThumbnailAsync`.
5. **Manejadores.**
   - Cada botón tiene un `id` (`Jugar`, `AlternarOfertas`, `Pestana1…5`, `Editar1`, `Opciones2`, `AlternarGuiaGiros`, `VolumenMusica`…), y `UIKit.construir(pantalla, manejadores)` llama a `manejadores[id](valor)`.
   - El toggle pasa `true`/`false` y el slider pasa un valor de 0 a 1.
6. **Editor.**
   - Cada fila tiene **Editar** (secundario con texto dorado), **Jugar** (fantasma) y **⋯**.
   - ⋯ abre `UIKit.menuOpciones` con *Hacer oficial*, *Copiar código* y *Borrar* (en rojo).
   - Borrar **siempre** pide confirmación con `UIKit.confirmar`: Cancelar (secundario) y Borrar (destructivo rojo). Así no hay 5 botones por fila ni borrados por accidente.
   - Si hay más de 3 niveles, agrega filas con `_fila_nivel` en `scripts/pantallas.py` y vuelve a generar, o clónalas desde Lua usando las mismas medidas (alto 112, separación 16).
7. **Ofertas.** Los precios usan `slot_robux` + `C.ROBUX_ICONO`. Si lo dejas vacío, se usa el glifo `\u{E002}`, que Roblox muestra como el ícono de Robux. Conecta `Oferta_Notas500` y `Oferta_NotasX2` a `MarketplaceService:PromptProductPurchase`.

## 5. Recomendación: TIENDA PREMIUM más sobria (opcional)

Para que todas las pantallas combinen, sugiero estos cambios a la TIENDA PREMIUM que ya tienes:
- Reemplazar el terciopelo de las tarjetas por `superficie_2`.
- Usar `panel_principal` como marco único.
- Dejar el oro solo en el botón de precio y en la pestaña elegida.
- Quitar las hojas de los costados del título.
- Usar estos mismos íconos de línea en las pestañas.

Las medidas (pestañas a la izquierda, tarjetas) pueden quedar igual. No lo generé en esta entrega.

## 6. Piezas (SliceCenter en px del PNG)

| Pieza | Grupo | PNG | pad | ScaleType | SliceCenter |
|---|---|---|---|---|---|
| `panel_principal` | superficies | 1488×768 | 24 | Slice | Rect.new(60, 60, 1428, 708) |
| `hud_panel` | superficies | 480×672 | 16 | Slice | Rect.new(42, 42, 438, 630) |
| `hud_pildora` | superficies | 352×104 | 16 | Slice | Rect.new(54, 51, 298, 53) |
| `tarjeta` | superficies | 408×248 | 4 | Slice | Rect.new(22, 22, 386, 226) |
| `tarjeta_seleccionada` | superficies | 408×248 | 4 | Slice | Rect.new(22, 22, 386, 226) |
| `tarjeta_punteada` | superficies | 408×248 | 4 | Slice | Rect.new(22, 22, 386, 226) |
| `pozo` | superficies | 408×248 | 4 | Slice | Rect.new(22, 22, 386, 226) |
| `tarjeta_dato` | superficies | 304×120 | 4 | Slice | Rect.new(22, 22, 282, 98) |
| `fila_lista` | listas | 1368×112 | 4 | Slice | Rect.new(22, 22, 1346, 90) |
| `fila_lista_presionado` | listas | 1368×112 | 4 | Slice | Rect.new(22, 22, 1346, 90) |
| `menu_flotante` | superficies | 392×312 | 16 | Slice | Rect.new(34, 34, 358, 278) |
| `boton_primario` | botones | 432×144 | 16 | Slice | Rect.new(44, 44, 388, 100) |
| `boton_primario_presionado` | botones | 432×144 | 16 | Slice | Rect.new(44, 44, 388, 100) |
| `boton_primario_desactivado` | botones | 432×144 | 16 | Slice | Rect.new(44, 44, 388, 100) |
| `boton_secundario` | botones | 432×144 | 16 | Slice | Rect.new(44, 44, 388, 100) |
| `boton_secundario_presionado` | botones | 432×144 | 16 | Slice | Rect.new(44, 44, 388, 100) |
| `boton_secundario_desactivado` | botones | 432×144 | 16 | Slice | Rect.new(44, 44, 388, 100) |
| `boton_destructivo` | botones | 432×144 | 16 | Slice | Rect.new(44, 44, 388, 100) |
| `boton_destructivo_presionado` | botones | 432×144 | 16 | Slice | Rect.new(44, 44, 388, 100) |
| `boton_destructivo_desactivado` | botones | 432×144 | 16 | Slice | Rect.new(44, 44, 388, 100) |
| `boton_fantasma` | botones | 432×144 | 16 | Slice | Rect.new(38, 38, 394, 106) |
| `boton_fantasma_presionado` | botones | 432×144 | 16 | Slice | Rect.new(38, 38, 394, 106) |
| `boton_fantasma_desactivado` | botones | 432×144 | 16 | Slice | Rect.new(38, 38, 394, 106) |
| `boton_icono` | botones | 160×160 | 16 | Slice | Rect.new(42, 42, 118, 118) |
| `boton_icono_presionado` | botones | 160×160 | 16 | Slice | Rect.new(42, 42, 118, 118) |
| `boton_circular` | botones | 96×96 | 16 | Slice | Rect.new(47, 47, 49, 49) |
| `boton_circular_presionado` | botones | 96×96 | 16 | Slice | Rect.new(47, 47, 49, 49) |
| `barra_pestanas` | pestanas | 992×160 | 16 | Slice | Rect.new(50, 50, 942, 110) |
| `pestana_seleccionada` | pestanas | 184×112 | 4 | Slice | Rect.new(30, 30, 154, 82) |
| `pestana_presionada` | pestanas | 184×112 | 4 | Slice | Rect.new(30, 30, 154, 82) |
| `indicador_pestana` | pestanas | 48×6 | 0 | Slice | Rect.new(5, 2, 43, 4) |
| `toggle_pista_off` | controles | 104×64 | 4 | Slice | Rect.new(34, 31, 70, 33) |
| `toggle_pista_on` | controles | 104×64 | 4 | Slice | Rect.new(34, 31, 70, 33) |
| `toggle_perilla` | controles | 56×56 | 6 | Fit | — |
| `slider_pista` | controles | 400×16 | 0 | Slice | Rect.new(10, 7, 390, 9) |
| `progreso_pista` | controles | 400×16 | 0 | Slice | Rect.new(10, 7, 390, 9) |
| `slider_relleno` | controles | 400×16 | 0 | Slice | Rect.new(10, 7, 390, 9) |
| `progreso_relleno` | controles | 400×16 | 0 | Slice | Rect.new(10, 7, 390, 9) |
| `progreso_relleno_verde` | controles | 400×16 | 0 | Slice | Rect.new(10, 7, 390, 9) |
| `slider_perilla` | controles | 52×52 | 6 | Fit | — |
| `campo_texto` | controles | 648×96 | 4 | Slice | Rect.new(22, 22, 626, 74) |
| `campo_texto_enfocado` | controles | 648×96 | 4 | Slice | Rect.new(22, 22, 626, 74) |
| `insignia_rango_1` | insignias | 80×80 | 4 | Slice | Rect.new(22, 22, 58, 58) |
| `insignia_rango_n` | insignias | 80×80 | 4 | Slice | Rect.new(22, 22, 58, 58) |
| `insignia_rango_2` | insignias | 80×80 | 4 | Slice | Rect.new(22, 22, 58, 58) |
| `insignia_rango_3` | insignias | 80×80 | 4 | Slice | Rect.new(22, 22, 58, 58) |
| `chip_neutro` | insignias | 124×44 | 2 | Slice | Rect.new(24, 21, 100, 23) |
| `chip_exito` | insignias | 124×44 | 2 | Slice | Rect.new(24, 21, 100, 23) |
| `chip_oro` | insignias | 124×44 | 2 | Slice | Rect.new(24, 21, 100, 23) |
| `chip_oro_lleno` | insignias | 124×44 | 2 | Slice | Rect.new(24, 21, 100, 23) |
| `marco_icono` | insignias | 92×92 | 2 | Slice | Rect.new(24, 24, 68, 68) |
| `avatar_aro` | insignias | 104×104 | 0 | Fit | — |
| `avatar_vacio` | insignias | 256×256 | 0 | Fit | — |
| `separador` | superficies | 400×2 | 0 | Stretch | — |
| `slot_robux` | insignias | 40×40 | 0 | Fit | — |
| `fondo_menu` | superficies | 1920×1080 | 0 | Crop | — |

Estados de botones: `_presionado` (labio inferior más bajo, se hunde 4 px) y `_desactivado` (gris). Botones disponibles: `boton_primario`, `boton_secundario`, `boton_destructivo`, `boton_fantasma`, `boton_icono` y `boton_circular`.

## 7. Layout (extracto; todas las pantallas están en UIConfig.lua y en los diagramas)

**HUD (ofertas abiertas)**

| Elemento | Tipo | Ancla | x, y, ancho, alto (px) | UDim2.fromScale |
|---|---|---|---|---|
| Pista | img | C | 700, 32, 520, 64 | `0.3646, 0.0296, 0.2708, 0.0593` |
| PistaTexto | txt | C | 700, 32, 520, 64 | `0.3646, 0.0296, 0.2708, 0.0593` |
| Jugador | img | L | 32, 168, 448, 120 | `0.0167, 0.1556, 0.2333, 0.1111` |
| Avatar | avatar | L | 52, 188, 80, 80 | `0.0271, 0.1741, 0.0417, 0.0741` |
| Nombre | txt | L | 152, 190, 310, 36 | `0.0792, 0.1759, 0.1615, 0.0333` |
| TituloJugador | txt | L | 152, 230, 310, 28 | `0.0792, 0.2130, 0.1615, 0.0259` |
| Notas | img | L | 32, 304, 288, 64 | `0.0167, 0.2815, 0.1500, 0.0593` |
| NotasValor | txt | L | 96, 304, 150, 64 | `0.0500, 0.2815, 0.0781, 0.0593` |
| NotasMas | btn | L | 256, 312, 48, 48 | `0.1333, 0.2889, 0.0250, 0.0444` |
| Vidas | img | L | 336, 304, 144, 64 | `0.1750, 0.2815, 0.0750, 0.0593` |
| VidasValor | txt | L | 396, 304, 70, 64 | `0.2062, 0.2815, 0.0365, 0.0593` |
| Menu_Tienda | btn | L | 32, 392, 128, 128 | `0.0167, 0.3630, 0.0667, 0.1185` |
| Menu_Premium | btn | L | 176, 392, 128, 128 | `0.0917, 0.3630, 0.0667, 0.1185` |
| Menu_Logros | btn | L | 32, 536, 128, 128 | `0.0167, 0.4963, 0.0667, 0.1185` |
| Menu_Récords | btn | L | 176, 536, 128, 128 | `0.0917, 0.4963, 0.0667, 0.1185` |
| Menu_Comunidad | btn | L | 32, 680, 128, 128 | `0.0167, 0.6296, 0.0667, 0.1185` |
| Menu_Perfil | btn | L | 176, 680, 128, 128 | `0.0917, 0.6296, 0.0667, 0.1185` |
| Creador | btn | L | 32, 840, 272, 72 | `0.0167, 0.7778, 0.1417, 0.0667` |
| Jugar | btn | C | 744, 912, 432, 120 | `0.3875, 0.8444, 0.2250, 0.1111` |
| Ofertas | img | R | 1440, 168, 448, 632 | `0.7500, 0.1556, 0.2333, 0.5852` |
| OfertasTitulo | txt | R | 1464, 188, 300, 36 | `0.7625, 0.1741, 0.1562, 0.0333` |
| OfertasTiempo | txt | R | 1492, 226, 300, 28 | `0.7771, 0.2093, 0.1562, 0.0259` |
| OfertasCerrar | btn | R | 1808, 188, 56, 56 | `0.9417, 0.1741, 0.0292, 0.0519` |
| OfertasSep | img | R | 1464, 272, 400, 2 | `0.7625, 0.2519, 0.2083, 0.0019` |
| Destacada1 | img | R | 1464, 292, 400, 120 | `0.7625, 0.2704, 0.2083, 0.1111` |
| Destacada1Marco | img | R | 1480, 316, 72, 72 | `0.7708, 0.2926, 0.0375, 0.0667` |
| Destacada1Etiqueta | txt | R | 1568, 308, 170, 24 | `0.8167, 0.2852, 0.0885, 0.0222` |
| Destacada1Titulo | txt | R | 1568, 332, 180, 36 | `0.8167, 0.3074, 0.0938, 0.0333` |
| Destacada1Detalle | txt | R | 1568, 368, 200, 28 | `0.8167, 0.3407, 0.1042, 0.0259` |
| Destacada1Precio | btn | R | 1744, 320, 104, 64 | `0.9083, 0.2963, 0.0542, 0.0593` |
| Destacada2 | img | R | 1464, 424, 400, 120 | `0.7625, 0.3926, 0.2083, 0.1111` |
| Destacada2Marco | img | R | 1480, 448, 72, 72 | `0.7708, 0.4148, 0.0375, 0.0667` |
| Destacada2Etiqueta | txt | R | 1568, 440, 170, 24 | `0.8167, 0.4074, 0.0885, 0.0222` |
| Destacada2Titulo | txt | R | 1568, 464, 180, 36 | `0.8167, 0.4296, 0.0938, 0.0333` |
| Destacada2Detalle | txt | R | 1568, 500, 200, 28 | `0.8167, 0.4630, 0.1042, 0.0259` |
| Destacada2Precio | btn | R | 1744, 452, 104, 64 | `0.9083, 0.4185, 0.0542, 0.0593` |
| ConNotas | txt | R | 1464, 564, 400, 24 | `0.7625, 0.5222, 0.2083, 0.0222` |
| Fila1Marco | img | R | 1464, 600, 48, 48 | `0.7625, 0.5556, 0.0250, 0.0444` |
| Fila1Nombre | txt | R | 1528, 598, 200, 30 | `0.7958, 0.5537, 0.1042, 0.0278` |
| Fila1PrecioViejo | txt | R | 1548, 626, 60, 24 | `0.8063, 0.5796, 0.0312, 0.0222` |
| Fila1Descuento | txt | R | 1608, 626, 80, 24 | `0.8375, 0.5796, 0.0417, 0.0222` |
| Fila1Estado | chip | R | 1752, 606, 112, 40 | `0.9125, 0.5611, 0.0583, 0.0370` |
| Fila2Sep | img | R | 1464, 656, 400, 2 | `0.7625, 0.6074, 0.2083, 0.0019` |
| Fila2Marco | img | R | 1464, 664, 48, 48 | `0.7625, 0.6148, 0.0250, 0.0444` |
| Fila2Nombre | txt | R | 1528, 662, 200, 30 | `0.7958, 0.6130, 0.1042, 0.0278` |
| Fila2PrecioViejo | txt | R | 1548, 690, 60, 24 | `0.8063, 0.6389, 0.0312, 0.0222` |
| Fila2Descuento | txt | R | 1608, 690, 80, 24 | `0.8375, 0.6389, 0.0417, 0.0222` |
| Fila2Estado | chip | R | 1752, 670, 112, 40 | `0.9125, 0.6204, 0.0583, 0.0370` |
| Fila3Sep | img | R | 1464, 720, 400, 2 | `0.7625, 0.6667, 0.2083, 0.0019` |
| Fila3Marco | img | R | 1464, 728, 48, 48 | `0.7625, 0.6741, 0.0250, 0.0444` |
| Fila3Nombre | txt | R | 1528, 726, 200, 30 | `0.7958, 0.6722, 0.1042, 0.0278` |
| Fila3PrecioViejo | txt | R | 1548, 754, 60, 24 | `0.8063, 0.6981, 0.0312, 0.0222` |
| Fila3Descuento | txt | R | 1608, 754, 80, 24 | `0.8375, 0.6981, 0.0417, 0.0222` |
| Fila3Estado | chip | R | 1752, 734, 112, 40 | `0.9125, 0.6796, 0.0583, 0.0370` |

**Menú · Niveles**

| Elemento | Tipo | Ancla | x, y, ancho, alto (px) | UDim2.fromScale |
|---|---|---|---|---|
| ChipJugador | img | L | 664, 32, 456, 104 | `0.3458, 0.0296, 0.2375, 0.0963` |
| ChipAvatar | avatar | L | 684, 48, 72, 72 | `0.3563, 0.0444, 0.0375, 0.0667` |
| ChipNombre | txt | L | 776, 46, 320, 36 | `0.4042, 0.0426, 0.1667, 0.0333` |
| ChipEstado | txt | L | 776, 82, 320, 28 | `0.4042, 0.0759, 0.1667, 0.0259` |
| Plaza | btn | R | 1648, 32, 240, 104 | `0.8583, 0.0296, 0.1250, 0.0963` |
| Panel | img | C | 240, 160, 1440, 728 | `0.1250, 0.1481, 0.7500, 0.6741` |
| BarraPestanas | img | C | 488, 920, 944, 128 | `0.2542, 0.8519, 0.4917, 0.1185` |
| Pestana_Niveles_Fondo | img | C | 504, 932, 176, 104 | `0.2625, 0.8630, 0.0917, 0.0963` |
| Pestana_Niveles_Indicador | img | C | 568, 1024, 48, 6 | `0.2958, 0.9481, 0.0250, 0.0056` |
| Pestana_Niveles | btn | C | 504, 932, 176, 104 | `0.2625, 0.8630, 0.0917, 0.0963` |
| Pestana_Comunidad | btn | C | 688, 932, 176, 104 | `0.3583, 0.8630, 0.0917, 0.0963` |
| Pestana_Récords | btn | C | 872, 932, 176, 104 | `0.4542, 0.8630, 0.0917, 0.0963` |
| Pestana_Perfil | btn | C | 1056, 932, 176, 104 | `0.5500, 0.8630, 0.0917, 0.0963` |
| Pestana_Editor | btn | C | 1240, 932, 176, 104 | `0.6458, 0.8630, 0.0917, 0.0963` |
| Vista | foto | C | 288, 208, 784, 408 | `0.1500, 0.1926, 0.4083, 0.3778` |
| Anterior | btn | C | 304, 380, 64, 64 | `0.1583, 0.3519, 0.0333, 0.0593` |
| Siguiente | btn | C | 992, 380, 64, 64 | `0.5167, 0.3519, 0.0333, 0.0593` |
| Selector1 | btn | C | 288, 640, 184, 104 | `0.1500, 0.5926, 0.0958, 0.0963` |
| Selector1Num | txt | C | 304, 650, 60, 30 | `0.1583, 0.6019, 0.0312, 0.0278` |
| Selector1Nombre | txt | C | 304, 680, 156, 28 | `0.1583, 0.6296, 0.0813, 0.0259` |
| Selector1Estado | txt | C | 328, 710, 130, 26 | `0.1708, 0.6574, 0.0677, 0.0241` |
| Selector2 | btn | C | 488, 640, 184, 104 | `0.2542, 0.5926, 0.0958, 0.0963` |
| Selector2Num | txt | C | 504, 650, 60, 30 | `0.2625, 0.6019, 0.0312, 0.0278` |
| Selector2Nombre | txt | C | 504, 680, 156, 28 | `0.2625, 0.6296, 0.0813, 0.0259` |
| Selector2Estado | txt | C | 528, 710, 130, 26 | `0.2750, 0.6574, 0.0677, 0.0241` |
| Selector3 | btn | C | 688, 640, 184, 104 | `0.3583, 0.5926, 0.0958, 0.0963` |
| Selector3Num | txt | C | 704, 650, 60, 30 | `0.3667, 0.6019, 0.0312, 0.0278` |
| Selector3Nombre | txt | C | 704, 680, 156, 28 | `0.3667, 0.6296, 0.0813, 0.0259` |
| Selector3Estado | txt | C | 728, 710, 130, 26 | `0.3792, 0.6574, 0.0677, 0.0241` |
| Selector4 | btn | C | 888, 640, 184, 104 | `0.4625, 0.5926, 0.0958, 0.0963` |
| Selector4Num | txt | C | 904, 650, 60, 30 | `0.4708, 0.6019, 0.0312, 0.0278` |
| Selector4Nombre | txt | C | 904, 680, 156, 28 | `0.4708, 0.6296, 0.0813, 0.0259` |
| Selector4Estado | txt | C | 928, 710, 130, 26 | `0.4833, 0.6574, 0.0677, 0.0241` |
| RecordAvatar | avatar | C | 288, 768, 40, 40 | `0.1500, 0.7111, 0.0208, 0.0370` |
| RecordTexto | txt | C | 340, 768, 732, 40 | `0.1771, 0.7111, 0.3812, 0.0370` |
| Credito | txt | C | 288, 812, 784, 28 | `0.1500, 0.7519, 0.4083, 0.0259` |
| NivelEtiqueta | txt | C | 1120, 208, 512, 24 | `0.5833, 0.1926, 0.2667, 0.0222` |
| NivelNombre | txt | C | 1120, 234, 512, 64 | `0.5833, 0.2167, 0.2667, 0.0593` |
| NivelSub | txt | C | 1120, 302, 512, 32 | `0.5833, 0.2796, 0.2667, 0.0296` |
| Dato1 | img | C | 1120, 352, 160, 96 | `0.5833, 0.3259, 0.0833, 0.0889` |
| Dato1Etiqueta | txt | C | 1136, 364, 140, 24 | `0.5917, 0.3370, 0.0729, 0.0222` |
| Dificultad | estrellas | C | 1136, 400, 128, 24 | `0.5917, 0.3704, 0.0667, 0.0222` |
| Dato2 | img | C | 1296, 352, 160, 96 | `0.6750, 0.3259, 0.0833, 0.0889` |
| Dato2Etiqueta | txt | C | 1312, 364, 140, 24 | `0.6833, 0.3370, 0.0729, 0.0222` |
| Dato2Valor | txt | C | 1312, 390, 140, 44 | `0.6833, 0.3611, 0.0729, 0.0407` |
| Dato3 | img | C | 1472, 352, 160, 96 | `0.7667, 0.3259, 0.0833, 0.0889` |
| Dato3Etiqueta | txt | C | 1488, 364, 140, 24 | `0.7750, 0.3370, 0.0729, 0.0222` |
| Dato3Valor | txt | C | 1488, 390, 140, 44 | `0.7750, 0.3611, 0.0729, 0.0407` |
| ProgresoEtiqueta | txt | C | 1120, 468, 300, 32 | `0.5833, 0.4333, 0.1562, 0.0296` |
| ProgresoValor | txt | C | 1432, 468, 200, 32 | `0.7458, 0.4333, 0.1042, 0.0296` |
| Progreso | barra | C | 1120, 508, 512, 12 | `0.5833, 0.4704, 0.2667, 0.0111` |
| ProgresoNota | txt | C | 1120, 528, 512, 28 | `0.5833, 0.4889, 0.2667, 0.0259` |
| GemasValor | txt | C | 1164, 568, 140, 48 | `0.6062, 0.5259, 0.0729, 0.0444` |
| CoronasEtiqueta | txt | C | 1352, 568, 120, 48 | `0.7042, 0.5259, 0.0625, 0.0444` |
| Guias | btn | C | 1120, 632, 248, 64 | `0.5833, 0.5852, 0.1292, 0.0593` |
| Linea | btn | C | 1384, 632, 248, 64 | `0.7208, 0.5852, 0.1292, 0.0593` |
| JugarNivel | btn | C | 1120, 728, 512, 112 | `0.5833, 0.6741, 0.2667, 0.1037` |

**Menú · Perfil**

| Elemento | Tipo | Ancla | x, y, ancho, alto (px) | UDim2.fromScale |
|---|---|---|---|---|
| ChipJugador | img | L | 664, 32, 456, 104 | `0.3458, 0.0296, 0.2375, 0.0963` |
| ChipAvatar | avatar | L | 684, 48, 72, 72 | `0.3563, 0.0444, 0.0375, 0.0667` |
| ChipNombre | txt | L | 776, 46, 320, 36 | `0.4042, 0.0426, 0.1667, 0.0333` |
| ChipEstado | txt | L | 776, 82, 320, 28 | `0.4042, 0.0759, 0.1667, 0.0259` |
| Plaza | btn | R | 1648, 32, 240, 104 | `0.8583, 0.0296, 0.1250, 0.0963` |
| Panel | img | C | 240, 160, 1440, 728 | `0.1250, 0.1481, 0.7500, 0.6741` |
| BarraPestanas | img | C | 488, 920, 944, 128 | `0.2542, 0.8519, 0.4917, 0.1185` |
| Pestana_Niveles | btn | C | 504, 932, 176, 104 | `0.2625, 0.8630, 0.0917, 0.0963` |
| Pestana_Comunidad | btn | C | 688, 932, 176, 104 | `0.3583, 0.8630, 0.0917, 0.0963` |
| Pestana_Récords | btn | C | 872, 932, 176, 104 | `0.4542, 0.8630, 0.0917, 0.0963` |
| Pestana_Perfil_Fondo | img | C | 1056, 932, 176, 104 | `0.5500, 0.8630, 0.0917, 0.0963` |
| Pestana_Perfil_Indicador | img | C | 1120, 1024, 48, 6 | `0.5833, 0.9481, 0.0250, 0.0056` |
| Pestana_Perfil | btn | C | 1056, 932, 176, 104 | `0.5500, 0.8630, 0.0917, 0.0963` |
| Pestana_Editor | btn | C | 1240, 932, 176, 104 | `0.6458, 0.8630, 0.0917, 0.0963` |
| PerfilAvatar | avatar | C | 384, 216, 208, 208 | `0.2000, 0.2000, 0.1083, 0.1926` |
| PerfilNombre | txt | C | 288, 448, 400, 64 | `0.1500, 0.4148, 0.2083, 0.0593` |
| PerfilUsuario | txt | C | 288, 512, 400, 28 | `0.1500, 0.4741, 0.2083, 0.0259` |
| PerfilResumen | txt | C | 288, 560, 400, 32 | `0.1500, 0.5185, 0.2083, 0.0296` |
| PerfilBarra | barra | C | 336, 604, 304, 12 | `0.1750, 0.5593, 0.1583, 0.0111` |
| PerfilGemas | txt | C | 436, 630, 200, 40 | `0.2271, 0.5833, 0.1042, 0.0370` |
| Divisor | img | C | 719, 208, 2, 632 | `0.3745, 0.1926, 0.0010, 0.5852` |
| CifrasEtiqueta | txt | C | 752, 208, 600, 24 | `0.3917, 0.1926, 0.3125, 0.0222` |
| Cifra1 | img | C | 752, 244, 208, 112 | `0.3917, 0.2259, 0.1083, 0.1037` |
| Cifra1Etiqueta | txt | C | 800, 260, 150, 24 | `0.4167, 0.2407, 0.0781, 0.0222` |
| Cifra1Valor | txt | C | 768, 296, 180, 48 | `0.4000, 0.2741, 0.0938, 0.0444` |
| Cifra2 | img | C | 976, 244, 208, 112 | `0.5083, 0.2259, 0.1083, 0.1037` |
| Cifra2Etiqueta | txt | C | 1024, 260, 150, 24 | `0.5333, 0.2407, 0.0781, 0.0222` |
| Cifra2Valor | txt | C | 992, 296, 180, 48 | `0.5167, 0.2741, 0.0938, 0.0444` |
| Cifra3 | img | C | 1200, 244, 208, 112 | `0.6250, 0.2259, 0.1083, 0.1037` |
| Cifra3Etiqueta | txt | C | 1248, 260, 150, 24 | `0.6500, 0.2407, 0.0781, 0.0222` |
| Cifra3Valor | txt | C | 1216, 296, 180, 48 | `0.6333, 0.2741, 0.0938, 0.0444` |
| Cifra4 | img | C | 1424, 244, 208, 112 | `0.7417, 0.2259, 0.1083, 0.1037` |
| Cifra4Etiqueta | txt | C | 1472, 260, 150, 24 | `0.7667, 0.2407, 0.0781, 0.0222` |
| Cifra4Valor | txt | C | 1440, 296, 180, 48 | `0.7500, 0.2741, 0.0938, 0.0444` |
| Cifra5 | img | C | 752, 372, 208, 112 | `0.3917, 0.3444, 0.1083, 0.1037` |
| Cifra5Etiqueta | txt | C | 800, 388, 150, 24 | `0.4167, 0.3593, 0.0781, 0.0222` |
| Cifra5Valor | txt | C | 768, 424, 180, 48 | `0.4000, 0.3926, 0.0938, 0.0444` |
| Cifra6 | img | C | 976, 372, 208, 112 | `0.5083, 0.3444, 0.1083, 0.1037` |
| Cifra6Etiqueta | txt | C | 1024, 388, 150, 24 | `0.5333, 0.3593, 0.0781, 0.0222` |
| Cifra6Valor | txt | C | 992, 424, 180, 48 | `0.5167, 0.3926, 0.0938, 0.0444` |
| Cifra7 | img | C | 1200, 372, 208, 112 | `0.6250, 0.3444, 0.1083, 0.1037` |
| Cifra7Etiqueta | txt | C | 1248, 388, 150, 24 | `0.6500, 0.3593, 0.0781, 0.0222` |
| Cifra7Valor | txt | C | 1216, 424, 180, 48 | `0.6333, 0.3926, 0.0938, 0.0444` |
| Cifra8 | img | C | 1424, 372, 208, 112 | `0.7417, 0.3444, 0.1083, 0.1037` |
| Cifra8Etiqueta | txt | C | 1472, 388, 150, 24 | `0.7667, 0.3593, 0.0781, 0.0222` |
| Cifra8Valor | txt | C | 1440, 424, 180, 48 | `0.7500, 0.3926, 0.0938, 0.0444` |
| AjustesEtiqueta | txt | C | 752, 524, 600, 24 | `0.3917, 0.4852, 0.3125, 0.0222` |
| AjusteGuia | img | C | 752, 560, 880, 104 | `0.3917, 0.5185, 0.4583, 0.0963` |
| AjusteGuiaTitulo | txt | C | 776, 578, 600, 36 | `0.4042, 0.5352, 0.3125, 0.0333` |
| AjusteGuiaSub | txt | C | 776, 618, 600, 28 | `0.4042, 0.5722, 0.3125, 0.0259` |
| AjusteGuiaToggle | toggle | C | 1512, 584, 96, 56 | `0.7875, 0.5407, 0.0500, 0.0519` |
| AjusteMusica | img | C | 752, 680, 880, 104 | `0.3917, 0.6296, 0.4583, 0.0963` |
| AjusteMusicaTitulo | txt | C | 832, 698, 200, 36 | `0.4333, 0.6463, 0.1042, 0.0333` |
| AjusteMusicaValor | txt | C | 832, 738, 200, 28 | `0.4333, 0.6833, 0.1042, 0.0259` |
| AjusteMusicaSlider | slider | C | 1072, 724, 536, 16 | `0.5583, 0.6704, 0.2792, 0.0148` |

## 8. Limitaciones

- Los IDs están vacíos hasta que subas los PNG.
- Los datos son de ejemplo, tomados de tus capturas: Atheus, 13 267 notas, récords, cifras. Dos cosas son inventadas: la fecha del tercer nivel guardado y el texto "Sé el primero" de La Fragua, porque no se veían en las capturas.
- Las fuentes de Roblox no son idénticas a Fredoka, así que algunos textos pueden quedar un poco más anchos. UIKit corta con "…" en lugar de desbordar.
- UIKit vuelve a construir la pantalla al cambiar de pestaña o de estado. Es simple y suficiente para este tamaño de menú.
- El menú ⋯ y el diálogo son superposiciones independientes, con DisplayOrder 40 y 50.
- Nada se ha probado aún en Roblox Studio. El código compila con `luau-compile`, pero las posiciones de íconos dentro de botones centrados pueden necesitar un ajuste de pocos píxeles.
- El texto de etiquetas en mayúsculas tiene un espaciado entre letras en el mockup que Roblox no ofrece directamente.
