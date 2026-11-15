import json
OUT="/workspace/tienda-cabana"
S=json.load(open(f"{OUT}/modelo/mesh_stats.json")); R=json.load(open(f"{OUT}/scripts/ui_rects.json")); U=json.load(open(f"{OUT}/ui_png/ui_png_index.json"))
tot=sum(v["tris"] for v in S.values()); mx=max(S.items(),key=lambda kv:kv[1]["tris"])
md=f"""# TIENDA: interfaz 3D estilo cabaña (diseño para Roblox)

Este documento describe el diseño. El código lo escribe Claude.

**Qué es:** la **interfaz de la tienda que se abre en pantalla** (desde un botón, en cualquier parte del mapa). No reemplaza la tienda física del lobby.
Es un **diorama 3D frontal**: un marco de madera tipo puesto de cabaña con poca profundidad (unos 5 studs) y sin parte trasera, compuesto para **llenar una pantalla 16:9**, como la imagen de referencia.

![Maqueta con UI](renders/07_mock_ui_frontal.png)

## 1. Archivos

| Archivo | Para qué |
|---|---|
| `modelo/tienda_cabana.fbx` | **Principal.** {len(S)} mallas con nombre, una por MeshPart y un solo material cada una. Lleva las texturas de madera incrustadas y UVs. |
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
- **Triángulos:** **{tot:,} en total.** La malla más pesada es `{mx[0]}` con {mx[1]['tris']:,} (límite: 20.000 por MeshPart).

## 3. Cámara por defecto (la que encuadra la pantalla 16:9)

- **FieldOfView = 30** (vertical).
- **Modelo sin rotar en el origen:** `CFrame.lookAt(Vector3.new(0, 13.9, -53), Vector3.new(0, 13.9, 0))`.
- **En general** (el modelo en cualquier sitio o rotado): `cam.CFrame = model:GetBoundingBox() * CFrame.new(0, 0, -53) * CFrame.Angles(0, math.pi, 0)`. Así no importa dónde quedó el pivote al importar.
- En la versión `.rbxmx` basta con `cam.CFrame = modelo.Camara_UI.CFrame` (la Part tiene Transparency 1 y CanCollide/CanQuery/CanTouch en false).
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
"""
for n,r in R.items(): md+=f"| `{n}` | {r['ui']} | {r['x']:.4f} | {r['y']:.4f} | {r['w']:.4f} | {r['h']:.4f} | {r['h']*390:.0f} |\n"
md+="""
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
"""
for n,e in U.items(): md+=f"| `{e['archivo']}` | {e['tamano_px'][0]}×{e['tamano_px'][1]} | {e.get('nota_9slice','')} |\n"
md+="""
- **Variantes:** `_presionado` (más oscura, encogida un 3,5 % y bajada un poco) para el estado pulsado. `_seleccion_brillo` es un halo dorado que va detrás de la pestaña o tarjeta activa.
- **9-slice:** pon `ScaleType = Slice` y el `SliceCenter` indicado. El borde de madera, con sus clavos, conserva su tamaño y el centro se estira. Como la veta del centro se estira, no conviene estirar una pieza más del doble; para paneles muy anchos usa `barra_inferior`.
- Las piezas con detalles (cartel, monedas, arco, linterna) van con `ScaleType = Fit`.
- `arco_preview.png` tiene la pantalla transparente: debajo va el ViewportFrame o la imagen del personaje corriendo en su línea.

## 7. Mallas principales

| Malla | Tris | Tamaño (studs) | Material Roblox | Uso |
|---|---|---|---|---|
"""
for n,v in S.items(): md+=f"| `{n}` | {v['tris']} | {' × '.join(str(x) for x in v['size_studs'])} | {v['material_roblox']} | {v.get('uso','')} |\n"
md+="""
## 8. Limitaciones

- No se ha probado dentro de Roblox Studio.
  - Los rectángulos de pantalla se calcularon con la misma cámara en Blender (FOV vertical 30). Si en Studio el modelo se ve un poco desplazado, revisa que el CFrame se calcule desde `GetBoundingBox()`.
- **Multi-textura:** cada malla tiene un solo material. Roblox puede no aplicar solo la textura incrustada del FBX; en ese caso, sube las 7 texturas y asígnalas como `TextureID` (columna `textura` en mesh_stats).
- **La versión de Parts (.rbxmx) no tiene biseles ni veta propia** (usa el material Wood de Roblox). El cartel muestra TIENDA con un SurfaceGui en vez de letras 3D, el pedestal es una caja aplanada y las hojas no están incluidas.
- **ViewportFrame:** sin sombras ni PointLight y sin SurfaceGui visibles. Por eso, para la opción A, los textos y botones son GUI superpuesta.
- **Piezas 2D:** la madera del centro se estira con 9-slice. Las sombras están horneadas con luz desde arriba a la izquierda.
- **Contenido de ejemplo:** los personajes de las tarjetas y el zorro del pedestal son modelos originales de nuestro pack v2. La imagen de la pantalla es un render de nuestra escena v2. Todo es original; no hay arte de Dancing Line ni de la imagen de referencia.
"""
open(f"{OUT}/diseno-tienda.md","w").write(md); print("md ok")
