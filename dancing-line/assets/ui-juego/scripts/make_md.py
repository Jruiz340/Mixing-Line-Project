import sys,os,json; sys.path.insert(0,os.path.dirname(__file__))
import pantallas as P
from ds import COL,TYPE,SPACE
ROOT="/workspace/ui-juego"; IDX=json.load(open(f"{ROOT}/ui_png/ui_png_index.json")); ic=sorted(f[3:-4] for f in os.listdir(f"{ROOT}/iconos"))
colrows="\n".join(f"| `{k}` | {v} | {u} |" for k,(v,u) in COL.items() if k not in("plata","bronce"))
typerows="\n".join(f"| `{n}` | {s}/{l} px | {w} | {'FredokaOne' if n in ('display','h1','h2','h3') else 'BuilderSans '+('Bold' if n=='etiqueta' else 'Medium')} | {u} |" for n,s,w,l,u in TYPE)
pz="\n".join(f"| `{n}` | {e['grupo']} | {e['tamano_px'][0]}×{e['tamano_px'][1]} | {e['pad_px']} | {e['scale_type']} | {('Rect.new(%d, %d, %d, %d)'%tuple(e['slice_center'])) if e.get('slice_center') else '—'} |" for n,e in IDX.items())
def tabla(name,els):
    rows=[]
    for e in els:
        if e["t"] in("ico",) or e["a"]=="FULL": continue
        x,y,w,h=e["r"]; rows.append(f"| {e['n']} | {e['t']} | {e['a']} | {x}, {y}, {w}, {h} | `{x/1920:.4f}, {y/1080:.4f}, {w/1920:.4f}, {h/1080:.4f}` |")
    return f"\n**{name}**\n\n| Elemento | Tipo | Ancla | x, y, ancho, alto (px) | UDim2.fromScale |\n|---|---|---|---|---|\n"+"\n".join(rows)+"\n"
lay="".join(tabla(n,f()) for n,f in [("HUD (ofertas abiertas)",lambda:P.hud(True,False)),("Menú · Niveles",P.niveles),("Menú · Perfil",P.perfil)])
md=f"""# UI del juego: rediseño con sistema de diseño (solo PNG)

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
| `ui_png/` | Biblioteca de componentes ({len(IDX)} PNG). `ui_png_index.json` = tamaño, pad, ScaleType y SliceCenter |
| `iconos/` | {len(ic)} íconos de línea **blancos** de 128 px. Se tiñen con `ImageColor3` |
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
{colrows}

### Tipografía (px de diseño a 1080 de alto)

| Estilo | Tamaño/línea | Peso (mockup) | Fuente Roblox | Uso |
|---|---|---|---|---|
{typerows}

Los mockups usan Fredoka. En Roblox se sugiere **FredokaOne** para títulos y **BuilderSans** para texto (ya está en `C.FUENTES`). Espaciado: {', '.join(map(str,SPACE))} px.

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
7. **Ofertas.** Los precios usan `slot_robux` + `C.ROBUX_ICONO`. Si lo dejas vacío, se usa el glifo `\\u{{E002}}`, que Roblox muestra como el ícono de Robux. Conecta `Oferta_Notas500` y `Oferta_NotasX2` a `MarketplaceService:PromptProductPurchase`.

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
{pz}

Estados de botones: `_presionado` (labio inferior más bajo, se hunde 4 px) y `_desactivado` (gris). Botones disponibles: `boton_primario`, `boton_secundario`, `boton_destructivo`, `boton_fantasma`, `boton_icono` y `boton_circular`.

## 7. Layout (extracto; todas las pantallas están en UIConfig.lua y en los diagramas)
{lay}
## 8. Limitaciones

- Los IDs están vacíos hasta que subas los PNG.
- Los datos son de ejemplo, tomados de tus capturas: Atheus, 13 267 notas, récords, cifras. Dos cosas son inventadas: la fecha del tercer nivel guardado y el texto "Sé el primero" de La Fragua, porque no se veían en las capturas.
- Las fuentes de Roblox no son idénticas a Fredoka, así que algunos textos pueden quedar un poco más anchos. UIKit corta con "…" en lugar de desbordar.
- UIKit vuelve a construir la pantalla al cambiar de pestaña o de estado. Es simple y suficiente para este tamaño de menú.
- El menú ⋯ y el diálogo son superposiciones independientes, con DisplayOrder 40 y 50.
- Nada se ha probado aún en Roblox Studio. El código compila con `luau-compile`, pero las posiciones de íconos dentro de botones centrados pueden necesitar un ajuste de pocos píxeles.
- El texto de etiquetas en mayúsculas tiene un espaciado entre letras en el mockup que Roblox no ofrece directamente.
"""
open(f"{ROOT}/diseno-ui-juego.md","w").write(md); print(len(md))
