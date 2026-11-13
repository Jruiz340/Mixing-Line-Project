# Leaderboard de donaciones estilo cabaña: diseño 3D para Roblox

Este documento es el diseño. Claude hace la programación. El modelo ya está construido y exportado, listo para importarlo a Roblox Studio.

![Vista frontal](renders/01_frontal.png)

## 1. Archivos

| Archivo | Para qué |
|---|---|
| `modelo/leaderboard_cabana.fbx` | **Principal para Roblox.** 75 mallas separadas con nombre propio. Cada una entra como un MeshPart. |
| `modelo/leaderboard_cabana.obj` + `.mtl` | Alternativa a FBX con las mismas mallas y materiales. |
| `modelo/leaderboard_cabana.glb` | glTF binario (Roblox también lo importa, igual que three.js, Godot y Unity con plugin). |
| `modelo/leaderboard_cabana_parts.rbxmx` | **Versión hecha con Parts nativos de Roblox.** Arrástralo a Studio y ya trae SurfaceGuis con texto de ejemplo y PointLights en los faroles. No necesita el importador. |
| `modelo/leaderboard_cabana.blend` | Archivo fuente de Blender 4.2 por si hay que editar algo. |
| `modelo/mesh_stats.json` | Por cada malla: triángulos, tamaño en studs, centro en coordenadas de Roblox y material. |
| `renders/*.png` | Vistas del modelo real: frontal, 3/4 izquierda, 3/4 derecha, podio, aérea, noche y diagrama con nombres. |
| `concepto/*.jpg` | Arte conceptual hecho con IA (mood, **no** es el modelo exacto). |
| `scripts/` | Scripts de Blender y Python que generan todo (`build_leaderboard.py`, `render.py`, `make_rbxmx.py`). |

## 2. Escala y orientación

- **Unidad: 1 unidad = 1 stud de Roblox.** En la física de Roblox, 1 stud ≈ 0,28 m, así que 1 m ≈ 3,57 studs. Un avatar R15 mide unos 5 a 5,5 studs.
- **Frente del modelo = −Z de Roblox**, que es la cara *Front* de un Part sin rotar. El jugador mira el tablero desde −Z hacia +Z.
- **Izquierda y derecha (L/R) siempre desde el punto de vista del jugador mirando el tablero.** Cuidado: en Roblox, la izquierda del jugador es **+X**.
- Origen: el suelo está en Y = 0 (Y hacia arriba) y el centro del podio en X = 0. Al importar con *Insert Using Scene Position*, todo queda en su sitio.

### Medidas generales (studs)

| Elemento | Ancho (X) × Alto (Y) × Fondo (Z) | Notas |
|---|---|---|
| Conjunto completo (sin decoración) | ≈ 40 × 35 × 40 | Deck + cabaña + aleros |
| Cabaña (troncos) | 36,4 × 22,3 de pared × 18,4 | Troncos de Ø 1,6, 14 por pared. Cumbrera a Y ≈ 34 |
| Techo a dos aguas | 2 placas de 20,4 × 0,9 × 21 | Pendiente de ≈ 29°, alero frontal de 3 |
| Tablero (`Board_Back`) | 20 × 20 | Desde Y = 7,5 hasta 27,5, pegado a la fachada (Z ≈ −1,1) |
| Fila (`Row_XX`) | 17 × 1,18 × 0,2 | Paso vertical de 1,38 |
| Podio 1 / 2 / 3 | 6 × 6 de base, altura 3,6 / 2,6 / 1,7 | Centro en Z = −12. #2 a la izquierda del jugador (X = +6,2), #3 a la derecha (X = −6,2) |
| Deck | 40 × 1 × 18 | Superficie en Y = 1 |
| Suelo nevado (`Decor_Ground`) | Disco Ø 84 | Superficie en Y = 0, opcional |

## 3. Mallas (nombres) y para qué sirve cada una

Triángulos: **7.588 en total. La malla más pesada tiene 2.016** (`Cabin_LogEnds`), muy por debajo del límite de 20.000 por MeshPart. Todo cabe de sobra en los 2.048 studs por eje.

### Leaderboard (contenido dinámico)

| Malla | Tamaño (studs) | Uso | SurfaceGui |
|---|---|---|---|
| `Board_Back` | 20 × 20 × 0,6 | Fondo oscuro del tablero | (no) |
| `Board_Frame` | 21 × 20,2 | Marco de madera oscura + listón bajo el título | (no) |
| `Board_Title` | 17,6 × 3 | Título “TOP DONADORES” | **Face = Front** |
| `Board_TitleDecor` | (pequeño) | Dos rombos dorados a los lados del título | (no) |
| `RowRank_01` … `RowRank_10` | 1,3 × 1,18 | Insignia del puesto (1-10). 01 = oro, 02 = plata, 03 = bronce, 04-10 = madera clara | **Face = Front**, número centrado |
| `Row_01` … `Row_10` | 17 × 1,18 | Fila: nombre (izquierda) + monto (derecha). Opcional: miniatura del avatar a la izquierda | **Face = Front** |
| `Board_Footer` | 18,6 × 0,55 | “Total recaudado: R$ X” o “Actualiza en 60 s” | **Face = Front** |

Los paneles miden 0,2 de grosor y su cara frontal queda en Z ≈ −1,6, mirando al jugador. Como son cajas alineadas a los ejes, la cara *Front* es siempre la que da al jugador.

### Podio

| Malla | Uso |
|---|---|
| `Podium_1`, `Podium_2`, `Podium_3` | Bloque de madera de cada escalón |
| `Podium_N_Top` | Tapa metálica: oro, plata o bronce |
| `Podium_N_Trim` | Zócalo metálico abajo |
| `Podium_N_Number` | Número 3D (1, 2, 3) en la cara frontal |
| `Spot_1`, `Spot_2`, `Spot_3` | **Marcadores** de 4 × 0,2 × 4 sobre cada escalón, donde va el avatar del donador. En Roblox: `Transparency = 1`, `CanCollide = false`, `CanQuery = false`. Superficie superior: Y = 4,6 / 3,6 / 2,7 |

Para poner un avatar: clona el modelo del jugador (`Players:CreateHumanoidModelFromUserId` o `CreateHumanoidModelFromDescription`), anclado, con el `HumanoidRootPart` en `Spot_N.Position + (0, 0.1 + HipHeight + RootPart.Size.Y/2, 0)` (unos 3 studs sobre el marcador en R15) y rotado 180° para que mire a −Z, hacia el jugador. Encima de cada avatar, un `BillboardGui` (o un SurfaceGui en un Part invisible) con nombre y monto.

### Donación

| Malla | Uso |
|---|---|
| `Donate_Kiosk` | Atril de madera a la derecha del jugador (X ≈ −16, Z ≈ −11). Lugar para el `ProximityPrompt` “Donar” |
| `Donate_Panel` | Letrero vertical de 2,3 × 1,6, **Face = Front**. SurfaceGui con botones de montos (Developer Products: 10, 50, 100, 500 R$) |
| `Donate_Coins` | Monedas de oro decorativas en el piso |

### Cabaña y decoración

`Cabin_Wall_Front/Back/Left/Right` (paredes de troncos), `Cabin_LogEnds` (cortes claros de los troncos en las esquinas), `Cabin_Gable_Front/Back` (hastiales), `Roof_Left/Right` + `Roof_Snow_Left/Right` + `Roof_Ridge` (techo, nieve y cumbrera), `Cabin_Chimney` (chimenea, sirve para humo), `Cabin_Door` (puerta en la pared lateral derecha del jugador, con pomo dorado), `Cabin_Window_Frame` + `Cabin_Window_Glow` (ventana con luz cálida en la pared lateral izquierda), `Cabin_Foundation` (piedra), `Base_Deck` (piso de tablones), `Decor_Ground` (disco de nieve) y `Decor_Tree_01…04` (pinos con punta nevada, cada uno con 3 materiales).

### Luces

| Malla | Uso |
|---|---|
| `Lantern_Wall_L/R` (hierro) + `Lantern_Wall_L/R_Glow` (vidrio) | Faroles de pared a los lados del tablero (Y = 19) |
| `LanternPost_L/R` + `LanternPost_L/R_Glow` | Postes con farol a los lados del podio |
| `Eave_Lights` | Guirnalda de bombillos: sobre el borde superior del tablero y en los aleros |
| `Cabin_Window_Glow` | Luz interior de la ventana |

Recomendación: en cada `*_Glow` y en la ventana, poner `Material = Neon` y un **PointLight** hijo (`Color = 255,179,102`, `Brightness = 2`, `Range = 16`, `Shadows = true`). A `Eave_Lights` basta con ponerle Neon, sin luces, para no gastar rendimiento. El `.rbxmx` ya trae esto armado.

## 4. Materiales y colores (asignarlos en Roblox)

El importador de Roblox **no siempre trae el color base** de FBX/OBJ sin textura. Si una pieza llega gris, asigna `Color` y `Material` con esta tabla (por prefijo de nombre):

| Material del modelo | Hex | Material de Roblox | Piezas |
|---|---|---|---|
| Madera_Tronco | `#8B5A2B` | Wood | Paredes, hastiales, `Podium_N` |
| Madera_Corte | `#C8925A` | Wood | `Cabin_LogEnds`, `Board_Title`, `Board_Footer`, `RowRank_04-10`, `Donate_Panel` |
| Madera_Oscura | `#5A3A1E` | Wood | `Board_Frame`, `Row_XX`, puerta, marcos, postes, troncos de pino |
| Panel_Tablero | `#3B2614` | Wood | `Board_Back` |
| Madera_Deck | `#A0703F` | WoodPlanks | `Base_Deck` |
| Techo | `#6B3E26` | WoodPlanks | `Roof_Left/Right` |
| Nieve | `#F2F6FA` | Snow | `Roof_Snow_*`, puntas de pinos |
| Suelo_Nieve | `#E8EEF4` | Snow | `Decor_Ground` |
| Piedra | `#8A8D91` | Slate | Cimiento, chimenea |
| Oro | `#FFC83D` | Metal (o Foil) | Podio 1, `RowRank_01`, adornos, monedas |
| Plata | `#C9CED6` | Metal | Podio 2, `RowRank_02` |
| Bronce | `#CD7F32` | Metal | Podio 3, `RowRank_03` |
| Hierro | `#2E2E2E` | Metal | Estructura de los faroles |
| Luz_Calida | `#FFB347` | Neon | `*_Glow`, `Eave_Lights` |
| Ventana_Luz | `#FFD27F` | Neon | `Cabin_Window_Glow` |
| Pino | `#2F6B3A` | Grass o SmoothPlastic | Copas de pinos |
| Marcador | `#3DDC84` | SmoothPlastic, Transparency 1 | `Spot_N` |

Tipografía sugerida para los SurfaceGui: **Fredoka One** (redonda, se ve “de cabaña”) o **Luckiest Guy** para el título. Texto crema `#FFE9C4` sobre las filas oscuras, monto en dorado `#FFD15C`, texto café `#3B2614` sobre los paneles claros.

## 5. Importar en Roblox Studio (FBX con el 3D Importer)

1. *Home › Import 3D* (o *File › Import 3D*) y elegir `leaderboard_cabana.fbx`.
2. En la vista previa:
   - **File General:** activar *Import Only as a Model* (todo entra agrupado en un Model) e *Insert Using Scene Position*.
   - **File Transform:** *World Forward = Front*, *World Up = Top*.
   - **File Geometry:** *Scale Unit = **Stud***, factor 1.0. **No** activar *Merge Meshes*: así cada malla queda como un MeshPart con su nombre.
3. Importar y comprobar el tamaño: el Model debe medir unos **40 × 35 × 40 studs** sin `Decor_Ground` (el disco agrega 84 × 84). Si llega 100 veces más grande o más pequeño, en el importador cambia *Scale Unit* o usa el campo de factor de escala (0.01 o 100) y vuelve a importar.
4. Después de importar:
   - Selecciona todo y marca **Anchored = true**.
   - `Spot_N`, `Eave_Lights`, `*_Glow`, `Board_TitleDecor` y `Decor_*`: **CanCollide = false**. A `Spot_N` ponle además `Transparency = 1`.
   - Escalones del podio, deck, paredes y kiosco: CanCollide true. Si quieres colisiones simples, usa `CollisionFidelity = Box` en paredes y podio.
   - Paneles de texto: `RenderFidelity = Precise` (son cajas, pesan casi nada).
   - Asigna colores y materiales con la tabla de la sección 4 si no llegaron.
5. Alternativa sin importador: arrastra `leaderboard_cabana_parts.rbxmx` a la ventana de Studio (o *Insert from File*). Es la misma cabaña hecha con 283 Parts nativos (cilindros para los troncos), ya anclados, con SurfaceGuis de ejemplo y PointLights. Los pinos son bloques escalonados, porque Roblox no tiene conos, y los números 3D del podio se reemplazan por SurfaceGuis.

### Configurar SurfaceGui en cada panel

Por cada panel (`Board_Title`, `RowRank_XX`, `Row_XX`, `Board_Footer`, `Donate_Panel`):

- Un `SurfaceGui` hijo del panel (o en `StarterGui` con `Adornee = panel`, que es lo mejor si hay botones clicables, como en `Donate_Panel`).
- `Face = Front`, `SizingMode = PixelsPerStud`, `PixelsPerStud = 50`, `LightInfluence = 0` (el texto se ve bien de noche) y `AlwaysOnTop = false`.
- En las filas, dos `TextLabel`: **Nombre** (X 3-65 %, alineado a la izquierda) y **Monto** (X 66-97 %, alineado a la derecha) con `TextScaled = true`. Opcional: un `ImageLabel` cuadrado a la izquierda con la miniatura del avatar (`Players:GetUserThumbnailAsync`).
- En `RowRank_XX`, un `TextLabel` centrado con el número del puesto.
- El `.rbxmx` ya trae estos SurfaceGuis como plantilla, así que Claude puede copiarlos.

## 6. Conectar los datos (notas de diseño para Claude, sin código completo)

- **Guardar:** un `OrderedDataStore` (p. ej. `"Donaciones_Total_v1"`). La clave es el `UserId` en texto y el valor, el total donado en Robux (entero).
- **Donar:** Developer Products (uno por monto) en `Donate_Panel` / `ProximityPrompt` del kiosco. En `MarketplaceService.ProcessReceipt`: sumar con `UpdateAsync`, guardar el `PurchaseId` para no contar doble y devolver `PurchaseGranted` solo si se guardó bien.
- **Leer:** `GetSortedAsync(false, 10)` cada 60-120 s (respetando los límites de DataStore) en un solo script de servidor. Con los 10 primeros se llenan `Row_01…10` y con los 3 primeros, el podio.
- **Nombres:** `Players:GetNameFromUserIdAsync` (con caché) y formatear montos con separador de miles (`R$ 12.345`).
- **Podio:** comparar el top 3 nuevo con el anterior y solo reconstruir los avatares que cambiaron. Si no hay nadie en un puesto, dejar el `Spot` vacío o poner un maniquí de madera.
- Un solo servidor escribe la UI. Si la UI es local (SurfaceGui con Adornee en `StarterGui`), el servidor publica los datos en atributos o un `RemoteEvent`.

## 7. Animaciones y efectos sugeridos

| Efecto | Dónde | Idea |
|---|---|---|
| Brillo del #1 | `Podium_1_Top`, `RowRank_01`, avatar del #1 | `Highlight` dorado o PointLight que “respira” (TweenService, Brightness 1↔3, cada 2 s). `ParticleEmitter` de destellos sobre `Spot_1` |
| Confeti | Sobre el podio | Ráfaga de `ParticleEmitter` de colores cuando hay una donación o cambia el top 3 |
| Monedas cayendo | `Donate_Coins` / kiosco | Partículas de monedas y sonido de caja registradora al comprar |
| Fila nueva | `Row_XX` | Al cambiar una fila: fundido + desplazamiento corto del texto, o un flash dorado en el fondo |
| Humo | `Cabin_Chimney` | `Smoke` o `ParticleEmitter` gris suave en la parte superior (Y ≈ 38) |
| Faroles | `*_Glow` | Parpadeo leve de PointLight (±10 % de brillo) para que parezcan velas |
| Nieve | Zona del deck | `ParticleEmitter` de copos en un Part invisible sobre el área |
| Giro del avatar #1 | `Spot_1` | Rotación lenta o emote de celebración (Animation) |
| Noche | Lighting | `ClockTime = 19-20`, `Ambient` azul oscuro y `Atmosphere`, para que luzcan las luces cálidas |

## 8. Otros motores (por si acaso)

- **Unity:** importa el `.fbx` o el `.glb` (con glTFast). Escala: 1 unidad = 1 stud. Para tamaño real, escala 0,28 (1 stud ≈ 0,28 m). Texto con TextMeshPro sobre los paneles.
- **Godot 4:** arrastra el `.glb`. Cada malla es un `MeshInstance3D` con su nombre. Texto con `Label3D` o un `SubViewport` en los paneles.
- **three.js:** `GLTFLoader` + `scene.getObjectByName('Row_01')`. Texto con `CanvasTexture` o troika-three-text.

## 9. Limitaciones conocidas

- El modelo se generó por código en Blender (sin API de IA 3D), con estilo low-poly limpio y **sin texturas**: solo colores planos y materiales PBR simples. En Roblox, los materiales nativos (Wood, Slate, Snow) le dan la textura.
- El arte conceptual de `concepto/` es una referencia de ambiente hecha con IA. En `concepto_01` la lista se salta el “8”: es un error de la imagen, el modelo sí tiene 10 filas.
- No se pudo probar dentro de Roblox Studio. La orientación (Front = −Z) y la escala siguen la documentación oficial del importador y se verificaron al generar el `.rbxmx`, pero conviene revisar el tamaño en la vista previa del importador.
