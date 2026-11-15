# TIENDA: interfaz 3D estilo cabaña (diseño para Roblox)

Este documento describe el diseño. El código lo escribe Claude.

**Qué es:** la **interfaz de la tienda que se abre en pantalla** (desde un botón, en cualquier parte del mapa). No reemplaza la tienda física del lobby.
Es un **diorama 3D frontal**: un marco de madera tipo puesto de cabaña con poca profundidad (unos 5 studs) y sin parte trasera, compuesto para **llenar una pantalla 16:9**, como la imagen de referencia.

![Maqueta con UI](renders/07_mock_ui_frontal.png)

## 1. Archivos

| Archivo | Para qué |
|---|---|
| `modelo/tienda_cabana.fbx` | **Principal.** 92 mallas con nombre, una por MeshPart y un solo material cada una. Lleva las texturas de madera incrustadas y UVs. |
| `modelo/tienda_cabana.obj` + `.mtl` / `.glb` | Las mismas mallas en otros formatos. |
| `modelo/tienda_cabana_parts.rbxmx` | **Versión con Parts nativos** (sin importar mallas). Incluye 23 SurfaceGui con botones y textos de ejemplo, PointLight en la linterna y una Part invisible `Camara_UI` con el CFrame exacto de la cámara. |
| `modelo/tienda_cabana.blend` | Archivo fuente de Blender 4.2 (texturas empaquetadas). |
| `modelo/mesh_stats.json` | Por malla: triángulos, tamaño, centro (coordenadas de Roblox), material, textura y datos del SurfaceGui. |
| `texturas/*.png` | 7 texturas originales de 512 px: 4 maderas, pergamino y 2 lonas. En Studio, súbelas y ponlas como `TextureID` de cada MeshPart según su `textura` en mesh_stats. |
| `ui_png/*.png` | **Piezas 2D con fondo transparente** para hacer la tienda como ScreenGui normal (ver sección 6). |
| `ui_mock/*.png` | Contenido de ejemplo de cada placa (texto, iconos, precios) usado en las maquetas. |
| `roblox/TiendaUIConfig.lua` | Módulo Luau con la cámara, los rectángulos normalizados de cada placa y los SliceCenter de las piezas. |
| `roblox/TiendaUIEjemplo.client.lua` | Ejemplo de referencia con las dos formas de uso (A: ViewportFrame, B: delante de la cámara). Compila con luau-compile. |
| `renders/` | Vistas del modelo, maquetas con UI, diagrama de zonas y prueba en teléfono. |
| `scripts/` | Generadores: `build_tienda.py`, `render.py`, `render_pieces.py`, `make_ui_mock.py`, `make_rbxmx.py`, `make_luau.py` y otros. |

## 2. Escala, orientación y composición

- **1 unidad = 1 stud.** El frente del modelo mira a **−Z de Roblox** (la cara Front). Origen: base del marco en Y = 0, centro en X = 0 y Z = 0.
- **Tamaño total ≈ 49,6 × 27,7 × 5,2 studs** (ancho × alto × fondo). La proporción ancho:alto es ≈ 16:9 (con el toldo).
- **Zonas** (igual que la referencia):
  - **Arriba:** botón volver (izquierda), cartel TIENDA con letras talladas (centro), saldo de monedas con botón + (derecha). Encima, un toldo corto a rayas crema y verde.
  - **Fila de pestañas:** Destacado, Personajes, Líneas, Adornos, Mascotas, Emotes.
  - **Izquierda:** arco de madera con la pantalla de vista previa (12 × 12,6 studs), pedestal, placa de nombre y linterna colgante a la izquierda.
  - **Derecha:** estante de 2 × 3 tarjetas de ítem, con la cabecera de la categoría.
  - **Abajo:** mostrador con el panel de ayuda y los botones DETALLES, EQUIPAR y COMPRAR (el principal, en verde).
- **Paleta:** madera #3E2A1F / #6B4F3A / #8B5E3C, pergamino #EAD9B5, dorado #D9A441, verde bosque #3F6B35 y #4F7F3A, luz cálida #FFB347.
- **Triángulos:** **29,900 en total.** La malla más pesada es `Sign_Title_Text` con 2,180 (límite: 20.000 por MeshPart).

## 3. Cámara por defecto (la que encuadra la pantalla 16:9)

- **FieldOfView = 30** (vertical).
- **Modelo sin rotar en el origen:** `CFrame.lookAt(Vector3.new(0, 13.9, -53), Vector3.new(0, 13.9, 0))`.
- **En general** (el modelo en cualquier sitio o rotado): `cam.CFrame = model:GetBoundingBox() * CFrame.new(0, 0, -53) * CFrame.Angles(0, math.pi, 0)`. Así no importa dónde quedó el pivote al importar.
- En la versión `.rbxmx` basta con `cam.CFrame = modelo.Camara_UI.CFrame` (la Part tiene Transparency 1 y CanCollide/CanQuery/CanTouch en false).
- En Luau todo esto está en `roblox/TiendaUIConfig.lua`: `Config.CameraFOV` (30), `Config.CameraCFrame` (modelo en el origen), `Config.CameraDistance` (53) y `Config.CameraOffsetFromBBox`. `roblox/TiendaUIEjemplo.client.lua` aplica las opciones A y B con esos valores.
- **Otras proporciones de pantalla:** pon todo dentro de un contenedor con `UIAspectRatioConstraint` = 16/9 (`FitWithinMaxSize`). Los rectángulos normalizados de la sección 5 siguen valiendo; solo aparecen franjas a los lados o arriba y abajo.

## 4. Dos formas de usarlo como interfaz

### A) ViewportFrame a pantalla completa (recomendada)

1. Crea una `ScreenGui` con `IgnoreGuiInset = true` y `ScreenInsets = DeviceSafeInsets`.
2. Dentro, un `Frame` contenedor de 16:9 centrado; dentro de él, un `ViewportFrame` de tamaño (1, 1).
3. Clona el modelo dentro del ViewportFrame y crea una `Camera` con FOV 30 y el CFrame de la sección 3.
   - Iluminación sugerida: `Ambient` (200, 180, 150), `LightColor` (255, 226, 176), `LightDirection` (−0,4, −0,6, 0,7).
4. Encima del ViewportFrame, en el mismo contenedor, pon **TextButton, ImageButton o ImageLabel** en los rectángulos de la tabla de abajo, en escala 0-1. Usa `hx, hy, hw, hh` como zona táctil.
5. Para la vista previa del personaje, pon un segundo `ViewportFrame` (o una ImageLabel) sobre el rect `Preview_Screen`.
6. Ventajas: no choca con el mapa y se ve igual en cualquier lugar. Limitaciones: los ViewportFrame no tienen sombras ni luces dinámicas (la linterna no proyecta luz) y los SurfaceGui no se ven dentro de un ViewportFrame. Por eso los textos y botones van como GUI superpuesta.

### B) El modelo real delante de la CurrentCamera (local)

1. Clona el modelo en el cliente y escálalo a 0,1 con `model:ScaleTo(0.1)`. Así queda a 5,3 studs de la cámara y no se mete dentro de paredes cercanas.
2. Cada frame (`BindToRenderStep` con prioridad `Camera + 1`), colócalo así: `centroBBox = camera.CFrame * CFrame.new(0, 0, -53 * escala) * CFrame.Angles(0, math.pi, 0)`. Mientras la tienda está abierta, pon `FieldOfView = 30` y restáuralo al cerrar.
3. Con esta opción sí se ven la luz real, las sombras y los SurfaceGui de la versión `.rbxmx`. Los clics funcionan con `SurfaceGui.Adornee` desde PlayerGui, o con los mismos botones superpuestos de la opción A.
4. Riesgos: el escenario puede verse a través de los huecos (el arco y el toldo), el desenfoque o la niebla del mapa le afectan, y en móvil cuesta un poco más de rendimiento.

## 5. Rectángulos de pantalla (cámara por defecto, contenedor 16:9)

`x, y, w, h` son la cara visible de la placa, normalizada 0-1 desde arriba a la izquierda. La columna **pt** es el alto visible en un iPhone horizontal (390 pt de alto). Lo mismo está en `roblox/TiendaUIConfig.lua` (`Config.Rects`), que añade la zona táctil ampliada a un mínimo de 44 pt.

| Placa | Tipo | x | y | w | h | pt |
|---|---|---|---|---|---|---|
| `Sign_Title` | TextLabel | 0.3308 | 0.0789 | 0.3384 | 0.1196 | 47 |
| `Btn_Back` | TextButton | 0.0551 | 0.0793 | 0.0853 | 0.0867 | 34 |
| `Coin_Display` | TextLabel | 0.8108 | 0.0793 | 0.1341 | 0.0867 | 34 |
| `Coin_AddButton` | TextButton | 0.9093 | 0.0834 | 0.0409 | 0.0728 | 28 |
| `Tab_01` | TextButton | 0.0869 | 0.2268 | 0.1214 | 0.0731 | 29 |
| `Tab_02` | TextButton | 0.2279 | 0.2268 | 0.1214 | 0.0731 | 29 |
| `Tab_03` | TextButton | 0.3688 | 0.2268 | 0.1214 | 0.0731 | 29 |
| `Tab_04` | TextButton | 0.5098 | 0.2268 | 0.1214 | 0.0731 | 29 |
| `Tab_05` | TextButton | 0.6507 | 0.2268 | 0.1214 | 0.0731 | 29 |
| `Tab_06` | TextButton | 0.7917 | 0.2268 | 0.1214 | 0.0731 | 29 |
| `Preview_Screen` | ViewportFrame | 0.1249 | 0.3537 | 0.2296 | 0.4287 | 167 |
| `Preview_NamePlate` | TextLabel | 0.1275 | 0.7207 | 0.1913 | 0.0651 | 25 |
| `Shelf_Header` | TextLabel | 0.4961 | 0.3373 | 0.1618 | 0.0411 | 16 |
| `Card_01` | ImageButton | 0.4292 | 0.3890 | 0.1376 | 0.1697 | 66 |
| `Card_02` | ImageButton | 0.5995 | 0.3890 | 0.1384 | 0.1697 | 66 |
| `Card_03` | ImageButton | 0.7691 | 0.3890 | 0.1398 | 0.1697 | 66 |
| `Card_04` | ImageButton | 0.4292 | 0.5936 | 0.1376 | 0.1714 | 67 |
| `Card_05` | ImageButton | 0.5995 | 0.5936 | 0.1384 | 0.1714 | 67 |
| `Card_06` | ImageButton | 0.7691 | 0.5936 | 0.1398 | 0.1714 | 67 |
| `Info_Panel` | TextLabel | 0.0403 | 0.8399 | 0.2929 | 0.1157 | 45 |
| `Btn_Detalles` | TextButton | 0.3556 | 0.8399 | 0.1342 | 0.1157 | 45 |
| `Btn_Equipar` | TextButton | 0.5142 | 0.8399 | 0.1342 | 0.1157 | 45 |
| `Btn_Comprar` | TextButton | 0.6749 | 0.8363 | 0.2766 | 0.1229 | 48 |

![Zonas](renders/10_diagrama_nombres_y_zonas.png)

### Revisión en teléfono

![Prueba en teléfono](renders/11_prueba_movil.png)

- En un iPhone 14 horizontal, el contenedor 16:9 cabe dentro del área segura (descontando el notch y la barra de inicio: queda en 656 × 369 pt). El botón de menú de Roblox queda a la izquierda, fuera de la tienda.
- Las **tarjetas (≈63 pt) y COMPRAR (≈45 pt)** ya cumplen los 44 pt. **DETALLES y EQUIPAR quedan en ≈43 pt**, prácticamente en el límite.
- Se quedan cortos: **las pestañas (≈27 pt), el botón volver (≈32 pt) y el botón + (≈27 pt).** Usa la zona táctil ampliada (`hx/hy/hw/hh`), que crece hasta 44 pt sin chocar con lo de alrededor.
- **Diseño móvil más compacto (recomendado si `ViewportSize.Y < 400`):**
  - Oculta el texto del `Info_Panel` y deja solo el icono. Usa ese espacio para agrandar COMPRAR.
  - Pestañas con solo icono, o en una fila con scroll.
  - Monedas sin el botón + (abre la compra de monedas tocando el panel completo).
  - Con las piezas 2D de la sección 6 es fácil, porque cada pieza se mueve libremente.

## 6. Piezas 2D (ScreenGui normal, sin ViewportFrame)

Se renderizaron desde el mismo modelo con cámara ortográfica, a 80 px por stud y con **fondo transparente**. Están vacías (sin texto) para poner encima un TextLabel o una ImageLabel.
`fondo_tienda_1920x1080.png` es el marco completo **sin placas**, renderizado con la cámara por defecto. Las placas van encima, en los rectángulos de la sección 5.

| Pieza | Tamaño (px) | 9-slice |
|---|---|---|
| `ui_png/titulo_cartel.png` | 1573×376 | Sin 9-slice: usar ScaleType=Fit (tiene detalles que no deben estirarse) |
| `ui_png/titulo_cartel_sin_texto.png` | 1573×376 | Sin 9-slice: usar ScaleType=Fit (tiene detalles que no deben estirarse) |
| `ui_png/pestana.png` | 538×210 | ScaleType=Slice, SliceCenter=Rect.new(28,28,510,182) |
| `ui_png/pestana_presionado.png` | 538×210 | ScaleType=Slice, SliceCenter=Rect.new(28,28,510,182) |
| `ui_png/pestana_seleccion_brillo.png` | 574×246 | Capa de brillo dorado para poner detrás de la pieza seleccionada (18 px de margen extra por lado); ScaleType=Fit |
| `ui_png/pestana_seleccionada.png` | 538×210 | ScaleType=Slice, SliceCenter=Rect.new(28,28,510,182) |
| `ui_png/pestana_seleccionada_presionado.png` | 538×210 | ScaleType=Slice, SliceCenter=Rect.new(28,28,510,182) |
| `ui_png/tarjeta_item.png` | 602×434 | ScaleType=Slice, SliceCenter=Rect.new(28,28,574,406) |
| `ui_png/tarjeta_item_presionado.png` | 602×434 | ScaleType=Slice, SliceCenter=Rect.new(28,28,574,406) |
| `ui_png/tarjeta_item_seleccion_brillo.png` | 638×470 | Capa de brillo dorado para poner detrás de la pieza seleccionada (18 px de margen extra por lado); ScaleType=Fit |
| `ui_png/boton.png` | 570×298 | ScaleType=Slice, SliceCenter=Rect.new(28,28,542,270) |
| `ui_png/boton_presionado.png` | 570×298 | ScaleType=Slice, SliceCenter=Rect.new(28,28,542,270) |
| `ui_png/boton_principal.png` | 1130×314 | ScaleType=Slice, SliceCenter=Rect.new(28,28,1102,286) |
| `ui_png/boton_principal_presionado.png` | 1130×314 | ScaleType=Slice, SliceCenter=Rect.new(28,28,1102,286) |
| `ui_png/boton_volver.png` | 378×234 | ScaleType=Slice, SliceCenter=Rect.new(28,28,350,206) |
| `ui_png/boton_volver_presionado.png` | 378×234 | ScaleType=Slice, SliceCenter=Rect.new(28,28,350,206) |
| `ui_png/panel_monedas.png` | 570×234 | Sin 9-slice: usar ScaleType=Fit (tiene detalles que no deben estirarse) |
| `ui_png/panel_info.png` | 1194×298 | ScaleType=Slice, SliceCenter=Rect.new(28,28,1166,270) |
| `ui_png/placa_nombre.png` | 794×186 | ScaleType=Slice, SliceCenter=Rect.new(28,28,766,158) |
| `ui_png/cabecera_estante.png` | 714×143 | ScaleType=Slice, SliceCenter=Rect.new(28,28,686,115) |
| `ui_png/arco_preview.png` | 1154×1102 | Sin 9-slice: usar ScaleType=Fit (tiene detalles que no deben estirarse) |
| `ui_png/barra_inferior.png` | 3730×395 | ScaleType=Slice, SliceCenter=Rect.new(56,56,3674,339) |
| `ui_png/estante_fondo.png` | 2274×1098 | ScaleType=Slice, SliceCenter=Rect.new(64,64,2210,1034) |
| `ui_png/linterna.png` | 165×439 | Sin 9-slice: usar ScaleType=Fit (tiene detalles que no deben estirarse) |
| `ui_png/moneda_icono.png` | 154×154 | Sin 9-slice: usar ScaleType=Fit (tiene detalles que no deben estirarse) |
| `ui_png/boton_mas.png` | 162×162 | Sin 9-slice: usar ScaleType=Fit (tiene detalles que no deben estirarse) |
| `ui_png/fondo_tienda_1920x1080.png` | 1920×1080 | Fondo completo sin placas, renderizado con la cámara UI: los rectángulos de ui_rects aplican directo. ScaleType=Fit en un contenedor 16:9 |

- **Variantes:** `_presionado` (más oscura, encogida un 3,5 % y bajada un poco) para el estado pulsado. `_seleccion_brillo` es un halo dorado que va detrás de la pestaña o tarjeta activa.
- **9-slice:** pon `ScaleType = Slice` y el `SliceCenter` indicado. El borde de madera, con sus clavos, conserva su tamaño y el centro se estira. Como la veta del centro se estira, no conviene estirar una pieza más del doble; para paneles muy anchos usa `barra_inferior`.
- Las piezas con detalles (cartel, monedas, arco, linterna) van con `ScaleType = Fit`.
- En Luau, `Config.Pieces[nombre].SliceCenter` ya trae el `Rect` de cada pieza (vale `nil` si la pieza no admite 9-slice). En las variantes `_presionado` el contenido está encogido un 3,5 %, así que el borde puede variar 1-2 px respecto al SliceCenter; no se nota.
- **Cómo armar la tienda solo con PNG:**
  1. `fondo_tienda_1920x1080.png` a pantalla completa, dentro del contenedor 16:9.
  2. Encima, cada pieza en su rect de `Config.Rects`, ampliado unos 0,25 studs por lado para incluir el marco: pestañas → `pestana`, tarjetas → `tarjeta_item`, botones → `boton` / `boton_principal`, volver → `boton_volver`, monedas → `panel_monedas`, cabecera → `cabecera_estante`, nombre → `placa_nombre`.
  3. Textos con TextLabel (fuente FredokaOne o LuckiestGuy).
  4. El cartel del fondo no tiene letras: el título puede ir con `titulo_cartel.png` o con un TextLabel encima.
- Vista general de todas las piezas: `renders/12_piezas_png.png`.
- `arco_preview.png` tiene la pantalla transparente: debajo va el ViewportFrame o la imagen del personaje corriendo en su línea.

## 7. Mallas principales

| Malla | Tris | Tamaño (studs) | Material Roblox | Uso |
|---|---|---|---|---|
| `Wall_Back_A` | 1728 | 44.91 × 26.34 × 0.45 | Wood | Fondo de tablas (impares). Sin parte trasera: es un diorama frontal |
| `Wall_Back_B` | 1728 | 44.91 × 26.35 × 0.46 | Wood | Fondo de tablas (pares, tono claro) |
| `Frame_Posts` | 216 | 49.0 × 26.6 × 3.4 | Wood |  |
| `Frame_PostFeet` | 216 | 49.5 × 0.9 × 3.8 | Wood |  |
| `Frame_Sill` | 108 | 49.0 × 0.7 × 3.8 | Wood |  |
| `Frame_TopBeam` | 108 | 49.0 × 0.9 × 2.5 | Wood |  |
| `Frame_Braces` | 216 | 46.81 × 2.21 × 1.0 | Wood |  |
| `Frame_TabRail` | 108 | 45.8 × 2.4 × 0.5 | Wood |  |
| `Awning_Crema` | 1728 | 48.07 × 1.11 × 4.62 | Fabric | Toldo corto a rayas (crema) |
| `Awning_Valance_Crema` | 256 | 48.05 × 0.81 × 0.1 | Fabric |  |
| `Awning_Verde` | 1728 | 48.07 × 1.11 × 4.62 | Fabric | Toldo corto a rayas (verde) |
| `Awning_Valance_Verde` | 256 | 48.05 × 0.81 × 0.1 | Fabric |  |
| `Frame_AwningBeam` | 108 | 49.6 × 0.5 × 0.7 | Wood |  |
| `Sign_Title` | 324 | 16.6 × 3.32 × 0.5 | Wood |  |
| `Sign_Title_Frame` | 432 | 17.55 × 4.05 × 0.75 | Wood |  |
| `Sign_Studs` | 144 | 17.34 × 3.91 × 0.12 | Metal |  |
| `Sign_Title_Text` | 2180 | 7.86 × 1.43 × 0.3 | SmoothPlastic | Letras talladas en 3D. Si prefieres texto editable, bórralo y usa el SurfaceGui de Sign_Title |
| `Sign_Leaves_Claras` | 280 | 19.29 × 4.53 × 1.17 | Grass |  |
| `Sign_Leaves` | 200 | 19.64 × 4.14 × 0.91 | Grass |  |
| `Btn_Back_Frame` | 108 | 4.7 × 2.9 × 0.22 | Wood |  |
| `Btn_Back` | 108 | 4.2 × 2.4 × 0.12 | Wood |  |
| `Detail_Nails` | 1068 | 45.18 × 24.73 × 3.02 | Metal |  |
| `Coin_Display_Frame` | 108 | 7.1 × 2.9 × 0.22 | Wood |  |
| `Coin_Display` | 108 | 6.6 × 2.4 × 0.12 | SmoothPlastic | Saldo: número a la derecha de la moneda 3D |
| `Top_PlaqueLegs` | 432 | 42.9 × 0.5 × 0.4 | Wood |  |
| `Coin_Icon` | 280 | 1.9 × 1.9 × 0.37 | Metal |  |
| `Coin_AddButton` | 156 | 2.0 × 2.0 × 0.3 | SmoothPlastic | Botón + para comprar monedas |
| `Coin_AddButton_Plus` | 216 | 1.2 × 1.2 × 0.13 | SmoothPlastic |  |
| `Decor_Leaves_Claras` | 640 | 48.99 × 19.76 × 1.26 | Grass |  |
| `Decor_Leaves` | 440 | 49.38 × 19.33 × 1.23 | Grass |  |
| `Tab_Frames` | 648 | 42.7 × 2.6 × 0.22 | Wood |  |
| `Tab_01` | 108 | 6.2 × 2.1 × 0.12 | Wood | Pestaña de categoría: Destacado |
| `Tab_02` | 108 | 6.2 × 2.1 × 0.12 | SmoothPlastic | Pestaña de categoría: Personajes |
| `Tab_03` | 108 | 6.2 × 2.1 × 0.12 | Wood | Pestaña de categoría: Líneas |
| `Tab_04` | 108 | 6.2 × 2.1 × 0.12 | Wood | Pestaña de categoría: Adornos |
| `Tab_05` | 108 | 6.2 × 2.1 × 0.12 | Wood | Pestaña de categoría: Mascotas |
| `Tab_06` | 108 | 6.2 × 2.1 × 0.12 | Wood | Pestaña de categoría: Emotes |
| `Arch_Frame` | 1944 | 14.4 × 13.57 × 1.4 | Wood |  |
| `Arch_Reveal` | 1620 | 12.41 × 12.76 × 1.7 | Wood |  |
| `Arch_Keystone` | 108 | 2.16 × 1.3 × 1.5 | Wood |  |
| `Arch_Spandrel` | 72 | 14.0 × 7.0 × 1.2 | Wood |  |
| `Arch_Leaves_Claras` | 120 | 11.71 × 1.27 × 1.01 | Grass |  |
| `Arch_Leaves` | 120 | 11.89 × 1.4 × 0.91 | Grass |  |
| `Preview_Screen` | 108 | 12.0 × 12.6 × 0.2 | SmoothPlastic | Pantalla del arco: aquí va el personaje corriendo en su línea (ViewportFrame/ImageLabel). El arco tapa las esquinas superiores |
| `Preview_Stump` | 124 | 3.38 × 1.5 × 1.08 | Wood |  |
| `Preview_Pedestal` | 252 | 5.8 × 0.45 × 1.86 | Wood |  |
| `Preview_PedestalTrim` | 124 | 5.4 × 0.12 × 1.73 | Metal |  |
| `Preview_CharacterSpot` | 108 | 2.4 × 0.1 × 0.9 | SmoothPlastic | Dónde pararía un modelo 3D real del personaje (si no usas la pantalla). Y=8.05 |
| `Preview_NamePlate_Frame` | 108 | 9.9 × 2.3 × 0.22 | Wood |  |
| `Preview_NamePlate` | 108 | 9.4 × 1.8 × 0.12 | Wood |  |
| `Lantern_Arm` | 216 | 1.4 × 0.51 × 1.4 | Metal |  |
| `Lantern_Chain` | 80 | 0.1 × 1.58 × 0.12 | Metal |  |
| `Lantern_Frame` | 720 | 1.45 × 3.77 × 1.45 | Metal |  |
| `Lantern_Glow` | 108 | 1.0 × 2.0 × 1.0 | Neon | Vidrio de la linterna: Material Neon + PointLight cálido |
| `Shelf_Backboard` | 108 | 27.2 × 13.5 × 0.3 | SmoothPlastic |  |
| `Shelf_Sides` | 324 | 28.4 × 13.7 × 2.8 | Wood |  |
| `Shelf_Board_1` | 108 | 27.2 × 0.4 × 2.6 | Wood |  |
| `Shelf_Board_2` | 108 | 27.2 × 0.4 × 2.5 | Wood |  |
| `Shelf_Lip` | 108 | 27.2 × 0.6 × 0.25 | Wood |  |
| `Shelf_Brackets` | 324 | 17.6 × 1.29 × 1.29 | Wood |  |
| `Shelf_Header_Frame` | 108 | 8.9 × 1.7 × 0.22 | Wood |  |
| `Shelf_Header` | 108 | 8.4 × 1.2 × 0.12 | Wood | Título de la categoría activa |
| `Card_Frames` | 648 | 24.9 × 11.29 × 0.68 | Wood |  |
| `Card_01` | 108 | 7.0 × 4.89 × 0.54 | SmoothPlastic | Tarjeta de ítem 1: icono + nombre + precio. Ejemplo: Zorro Veloz |
| `Shelf_CardStops` | 648 | 22.4 × 6.1 × 0.3 | Wood |  |
| `Card_02` | 108 | 7.0 × 4.89 × 0.54 | SmoothPlastic | Tarjeta de ítem 2: icono + nombre + precio. Ejemplo: Búho Sabio |
| `Card_03` | 108 | 7.0 × 4.89 × 0.54 | SmoothPlastic | Tarjeta de ítem 3: icono + nombre + precio. Ejemplo: Ciervo del Bosque |
| `Card_04` | 108 | 7.0 × 4.89 × 0.54 | SmoothPlastic | Tarjeta de ítem 4: icono + nombre + precio. Ejemplo: Conejo Saltarín |
| `Card_05` | 108 | 7.0 × 4.89 × 0.54 | SmoothPlastic | Tarjeta de ítem 5: icono + nombre + precio. Ejemplo: Pingüino Polar |
| `Card_06` | 108 | 7.0 × 4.89 × 0.54 | SmoothPlastic | Tarjeta de ítem 6: icono + nombre + precio. Ejemplo: Tortuga del Río |
| `Shelf_Leaves_Claras` | 140 | 29.35 × 1.76 × 0.86 | Grass |  |
| `Shelf_Leaves` | 100 | 29.3 × 1.49 × 1.08 | Grass |  |
| `Counter_Front` | 432 | 46.1 × 4.38 × 0.4 | Wood |  |
| `Counter_Top` | 108 | 46.6 × 0.5 × 2.6 | Wood | Mostrador inferior (barra de acciones) |
| `Counter_Trim` | 108 | 46.4 × 0.35 × 0.35 | Wood |  |
| `Bottom_Frames` | 432 | 45.3 × 3.9 × 0.22 | Wood |  |
| `Info_Panel` | 108 | 14.4 × 3.2 × 0.12 | SmoothPlastic | Ayuda / descripción del ítem seleccionado |
| `Btn_Detalles` | 108 | 6.6 × 3.2 × 0.12 | Wood |  |
| `Btn_Equipar` | 108 | 6.6 × 3.2 × 0.12 | Wood |  |
| `Btn_Comprar` | 108 | 13.6 × 3.4 × 0.12 | SmoothPlastic | Botón principal: comprar el ítem seleccionado |
| `Decor_Compass` | 128 | 1.3 × 0.28 × 1.41 | Metal |  |
| `Decor_Compass_Face` | 92 | 1.1 × 0.03 × 1.1 | SmoothPlastic |  |
| `Decor_Compass_Needle` | 12 | 0.12 × 0.04 × 0.45 | SmoothPlastic |  |
| `Decor_Compass_Needle_S` | 12 | 0.12 × 0.04 × 0.45 | Metal |  |
| `Decor_Sack` | 156 | 1.35 × 1.68 × 1.33 | Fabric |  |
| `Decor_Sack_Tie` | 36 | 0.59 × 0.15 × 0.62 | Leather |  |
| `Decor_Coins` | 520 | 14.45 × 0.59 × 1.24 | Metal |  |
| `Decor_Vines` | 320 | 48.84 × 16.1 × 0.11 | Grass |  |
| `Ropes` | 304 | 49.22 × 18.9 × 3.91 | Fabric |  |
| `Decor_Mushrooms` | 84 | 46.3 × 0.5 × 0.6 | SmoothPlastic |  |
| `Decor_Mushrooms_Caps` | 60 | 46.57 × 0.29 × 0.9 | SmoothPlastic |  |
| `Decor_Moss` | 120 | 45.55 × 0.37 × 1.99 | Grass |  |

## 8. Renders

| Archivo | Qué muestra |
|---|---|
| `01_frontal_camara_ui.png` | Modelo limpio con la cámara UI por defecto (1920×1080) |
| `02_tres_cuartos_izq.png` / `03_tres_cuartos_der.png` | Profundidad del diorama (sin parte trasera) |
| `04_detalle_tarjetas.png` / `05_detalle_arco_linterna.png` | Detalles |
| `06_noche.png` | Versión cálida de noche |
| `07_mock_ui_frontal.png` / `08_mock_ui_tres_cuartos.png` / `09_mock_ui_noche.png` | **Maqueta con la UI puesta** (pestañas, tarjetas, precios, botones, vista previa) |
| `10_diagrama_nombres_y_zonas.png` | Rects de cada placa con su nombre y tipo |
| `11_prueba_movil.png` | Prueba en un iPhone horizontal con área segura y alto en pt de cada botón |
| `12_piezas_png.png` | Hoja con todas las piezas 2D |

## 9. Limitaciones

- No se ha probado dentro de Roblox Studio.
  - Los rectángulos de pantalla se calcularon con la misma cámara en Blender (FOV vertical 30). Si en Studio el modelo se ve un poco desplazado, revisa que el CFrame se calcule desde `GetBoundingBox()`.
- **Multi-textura:** cada malla tiene un solo material. Roblox puede no aplicar solo la textura incrustada del FBX; en ese caso, sube las 7 texturas y asígnalas como `TextureID` (columna `textura` en mesh_stats).
- **La versión de Parts (.rbxmx) no tiene biseles ni veta propia** (usa el material Wood de Roblox). El cartel muestra TIENDA con un SurfaceGui en vez de letras 3D, el pedestal es una caja aplanada y las hojas no están incluidas.
- **ViewportFrame:** sin sombras ni PointLight y sin SurfaceGui visibles. Por eso, para la opción A, los textos y botones son GUI superpuesta.
- **Piezas 2D:** la madera del centro se estira con 9-slice. Las sombras están horneadas con luz desde arriba a la izquierda.
- **Contenido de ejemplo:** los personajes de las tarjetas y el zorro del pedestal son modelos originales de nuestro pack v2. La imagen de la pantalla es un render de nuestra escena v2. Todo es original; no hay arte de Dancing Line ni de la imagen de referencia.
