# Pack de assets estilo Dancing Line para Roblox — v2 (originales)

Versión 2 del pack: **473 assets** rehechos con más detalle (biseles, insets, más segmentos, facetas orgánicas, zonas de color de 3–4 tonos, detalles pequeños) manteniendo el estilo low-poly limpio.

> **Derechos de autor.** Nada viene del juego Dancing Line: no se descargaron, calcaron ni reutilizaron modelos, texturas ni arte del juego. Todo se generó desde cero con código (Blender + Python/NumPy/PIL). Los nombres de temas son genéricos; no uses nombres ni música del juego oficial en tu experiencia.

## Resumen

| Tipo | Cantidad | Carpeta |
|---|---|---|
| Modelos 3D (FBX individual, paleta incrustada) | 300 | `modelos/<tema>/` |
| …de ellos con malla `_Glow` aparte (para Neon) | 97 | (dentro de la misma FBX) |
| Kits de Parts nativos (.rbxmx) | 11 archivos (130 modelos) | `roblox/` |
| Texturas PNG 1024 px | 90 | `texturas/<tema>/`, `texturas/degradados/`, `texturas/pbr/` |
| Cielos (6 caras PNG 1024 px) | 20 | `cielos/Sky_<nombre>/` |
| UI / 2D | 63 | `ui2d/` |
| **Total** | **473** | |

**Modelos por categoría:** Jugabilidad 36, Camino temático 30, Estructuras 97, Naturaleza 81, Animales 22, Música 19, Partículas 15.

**Modelos por tema:** bosque 31, comun 88, desierto 21, espacio 20, invierno 24, neon 14, oceano 28, otono 20, templo 19, volcan 18, voxel 17.

**Cómo se hizo cada modelo:** 109 con constructores v2 dedicados (héroes de la Fase 1 y familias paramétricas: caminos temáticos, árboles, pinos, palmeras, cactus, arbustos, rocas, cristales, nubes, gemas, coronas) y 191 con el adaptador v2 (misma forma base que v1, pero cada pieza reconstruida con biseles, insets, más segmentos, facetas orgánicas, zonas de color y basas/capiteles en pilares).

Hojas de vista previa (celular): `previews/hoja_*.png`. Miniatura de cada modelo: `previews/thumbs/`. Antes/después: `comparacion/`.

## Cómo usarlo en Roblox Studio

### Modelos FBX

- **Escala:** 1 unidad = 1 stud. En el importador 3D: *Scale Unit = Stud*, *World Forward = Front*, *World Up = Top*, **sin** *Merge Meshes*.
- **Pivote:** centro de la base (Y = 0). **Frente:** cara *Front* (−Z de Roblox).
- **Colores:** cada FBX trae incrustada su propia textura-paleta (`<Nombre>_pal.png`, 256 px, un color por cara vía UV). Si el importador no la aplica, sube el PNG y ponlo en `TextureID` con `Color` blanco.
- **Brillo / Neon:** 97 modelos tienen una segunda malla `<Nombre>_Glow` dentro de la misma FBX (trims, LEDs, lava, gemas de luz…). Al importar sin *Merge Meshes* sale como MeshPart aparte ya en su sitio: ponle `Material = Neon` (o usa `AssetCatalog.Apply`). Los modelos que brillan enteros (p. ej. gemas, cristales neón) vienen en una sola malla: ponle Neon a toda la pieza si quieres.
- **Triángulos:** el más pesado tiene 7260 (límite de Roblox: 20.000 por MeshPart).

### Kits de Parts (.rbxmx)

`roblox/DL_Parts_<Tema>.rbxmx`: 130 modelos hechos solo con Parts para arrastrar a Studio sin subir nada. Las Parts no admiten biseles ni insets, así que estos kits conservan la forma base (v1) y son una alternativa ligera, no la versión detallada.

### Texturas

PNG 1024×1024 sin costuras (los degradados solo en horizontal). v2 añade luz de bisel en bandas, oclusión en juntas, variación de tono, grano, motas y brillo en lava/neón. Usa `Texture` (StudsPerTile ~8–16) o `SurfaceAppearance`. `texturas/pbr/` trae Color + Normal + Roughness.

### Cielos

`cielos/Sky_<nombre>/SkyboxBk/Dn/Ft/Lf/Rt/Up.png` (1024 px, ya rotadas para Roblox). Inserta un `Sky` en `Lighting`, asigna las 6 imágenes y pon `CelestialBodiesShown = false` (sol/luna van pintados en `SkyboxFt`).

### UI / 2D

v2: bisel en relieve, sombreado vertical, brillo superior, contorno oscuro y sombra; gemas con más facetas y destellos; coronas con joyas; tarjetas con sol, nubes, dos capas de montañas y gemas en el camino. Los sprites *tintables* siguen siendo blancos. Los 9-slice de la barra/paneles mantienen sus márgenes.

### Asset IDs

Todos los campos `MeshId`, `TextureId`, `GlowMeshId`, `ImageId` y `Skybox*` están vacíos a propósito: sube con *Asset Manager › Bulk Import* y pega los IDs.

## Catálogo de modelos

### Jugabilidad (36)

| Nombre | Tema | Sub | Tamaño X×Y×Z | Tris | Glow | Origen | Kit Parts |
|---|---|---|---|---|---|---|---|
| `DL_Tile_Straight_4` | comun | Camino | 4.12×1.63×4.0 | 572 | 136 | dedicado | sí |
| `DL_Tile_Straight_8` | comun | Camino | 4.12×1.63×8.0 | 624 | 184 | dedicado | sí |
| `DL_Tile_Straight_16` | comun | Camino | 4.12×1.63×16.0 | 728 | 280 | dedicado | sí |
| `DL_Tile_Corner` | comun | Camino | 4.06×1.63×4.06 | 564 | 168 | dedicado | sí |
| `DL_Tile_T` | comun | Camino | 12.0×1.0×12.0 | 104 |  | adaptado | sí |
| `DL_Tile_Cross` | comun | Camino | 12.0×1.0×12.0 | 156 |  | adaptado | sí |
| `DL_Tile_Narrow` | comun | Camino | 2.52×1.63×8.0 | 624 | 184 | dedicado | sí |
| `DL_Tile_Wide` | comun | Camino | 12.12×1.63×8.0 | 624 | 184 | dedicado | sí |
| `DL_Tile_Ramp` | comun | Camino | 4.0×3.97×7.95 | 32 |  | adaptado |  |
| `DL_Tile_Stairs` | comun | Camino | 4.0×4.0×8.0 | 448 |  | adaptado | sí |
| `DL_Tile_Falling` | comun | Trampa | 4.0×1.0×4.0 | 176 | 44 | adaptado | sí |
| `DL_Tile_Cracked` | comun | Trampa | 4.03×1.12×3.99 | 208 |  | adaptado | sí |
| `DL_Tile_Moving_Platform` | comun | Mecánica | 4.0×1.8×4.0 | 104 | 88 | adaptado | sí |
| `DL_Teleporter_Pad` | comun | Mecánica | 4.8×0.95×4.8 | 312 | 448 | adaptado |  |
| `DL_Teleporter_Exit` | comun | Mecánica | 4.8×0.95×4.8 | 312 | 448 | adaptado |  |
| `DL_Jump_Pad` | comun | Mecánica | 4.0×0.8×4.0 | 52 | 32 | adaptado |  |
| `DL_Speed_Pad` | comun | Mecánica | 4.0×0.8×4.0 | 188 |  | adaptado |  |
| `DL_Tile_End_Cap` | comun | Camino | 4.0×2.0×4.0 | 96 |  | adaptado | sí |
| `DL_Bridge_Planks` | comun | Camino | 4.0×0.75×8.0 | 440 |  | adaptado | sí |
| `DL_Line_Head` | comun | Línea | 2.2×2.0×2.2 | 52 | 132 | adaptado | sí |
| `DL_Line_Trail_Segment` | comun | Línea | 2.0×2.0×4.0 | 132 |  | adaptado | sí |
| `DL_Line_Trail_Corner` | comun | Línea | 4.0×2.0×4.0 | 396 |  | adaptado | sí |
| `DL_Gem` | comun | Colección | 2.63×1.2×2.28 | 238 |  | dedicado |  |
| `DL_Gem_Large` | comun | Colección | 4.38×2.16×4.37 | 278 |  | dedicado |  |
| `DL_Gem_Blue` | comun | Colección | 2.63×1.2×2.28 | 238 |  | dedicado |  |
| `DL_Crown` | comun | Colección | 3.29×2.78×3.31 | 1736 | 390 | dedicado |  |
| `DL_Crown_Hollow` | comun | Colección | 3.0×1.56×0.52 | 176 |  | dedicado |  |
| `DL_Checkpoint_Pedestal` | comun | Colección | 3.6×4.64×3.6 | 2190 | 582 | dedicado |  |
| `DL_Gate_Start` | comun | Inicio/Fin | 11.6×9.55×2.6 | 1044 | 592 | dedicado | sí |
| `DL_Gate_Finish` | comun | Inicio/Fin | 8.6×8.9×1.6 | 896 |  | adaptado | sí |
| `DL_Percent_Marker_25` | comun | Marcador % | 6.8×3.3×1.2 | 1328 |  | adaptado | sí |
| `DL_Percent_Marker_50` | comun | Marcador % | 6.8×3.3×1.2 | 1372 |  | adaptado | sí |
| `DL_Percent_Marker_75` | comun | Marcador % | 6.8×3.3×1.2 | 1152 |  | adaptado | sí |
| `DL_Percent_Marker_100` | comun | Marcador % | 9.2×3.3×1.2 | 1768 |  | adaptado | sí |
| `DL_Arrow_Sign` | comun | Señal | 3.06×4.16×0.7 | 44 | 80 | adaptado |  |
| `DL_Tap_Ring_Marker` | comun | Señal | 3.1×0.3×3.1 | 448 |  | adaptado |  |

### Camino temático (30)

| Nombre | Tema | Sub | Tamaño X×Y×Z | Tris | Glow | Origen | Kit Parts |
|---|---|---|---|---|---|---|---|
| `Invierno_Tile_Straight` | invierno | Camino | 5.41×3.58×8.0 | 972 |  | dedicado | sí |
| `Invierno_Tile_Corner` | invierno | Camino | 4.75×3.58×4.06 | 352 |  | dedicado | sí |
| `Invierno_Ground_Block` | invierno | Suelo | 8.17×4.45×8.13 | 376 |  | dedicado | sí |
| `Desierto_Tile_Straight` | desierto | Camino | 5.33×3.58×8.0 | 1028 |  | dedicado | sí |
| `Desierto_Tile_Corner` | desierto | Camino | 4.74×3.58×4.06 | 380 |  | dedicado | sí |
| `Desierto_Ground_Block` | desierto | Suelo | 8.07×4.75×8.0 | 616 |  | dedicado | sí |
| `Bosque_Tile_Straight` | bosque | Camino | 5.1×3.58×8.0 | 964 |  | dedicado | sí |
| `Bosque_Tile_Corner` | bosque | Camino | 4.53×3.58×4.06 | 348 |  | dedicado | sí |
| `Bosque_Ground_Block` | bosque | Suelo | 8.1×4.82×8.1 | 572 |  | dedicado | sí |
| `Oceano_Tile_Straight` | oceano | Camino | 4.97×3.58×8.0 | 1332 |  | dedicado | sí |
| `Oceano_Tile_Corner` | oceano | Camino | 4.45×3.58×4.06 | 532 |  | dedicado | sí |
| `Oceano_Ground_Block` | oceano | Suelo | 8.0×4.39×8.0 | 1012 |  | dedicado | sí |
| `Espacio_Tile_Straight` | espacio | Camino | 5.01×3.58×8.0 | 668 | 352 | dedicado | sí |
| `Espacio_Tile_Corner` | espacio | Camino | 4.42×3.58×4.06 | 204 | 172 | dedicado | sí |
| `Espacio_Ground_Block` | espacio | Suelo | 8.0×4.45×8.0 | 372 | 224 | dedicado | sí |
| `Voxel_Tile_Straight` | voxel | Camino | 5.4×3.58×8.0 | 1116 |  | dedicado | sí |
| `Voxel_Tile_Corner` | voxel | Camino | 4.2×3.58×4.06 | 424 |  | dedicado | sí |
| `Voxel_Ground_Block` | voxel | Suelo | 8.0×4.65×8.0 | 724 |  | dedicado | sí |
| `Templo_Tile_Straight` | templo | Camino | 5.23×3.58×8.0 | 1188 |  | dedicado | sí |
| `Templo_Tile_Corner` | templo | Camino | 4.62×3.58×4.06 | 460 |  | dedicado | sí |
| `Templo_Ground_Block` | templo | Suelo | 8.0×4.97×8.0 | 820 |  | dedicado | sí |
| `Neon_Tile_Straight` | neon | Camino | 4.81×3.58×8.0 | 668 | 256 | dedicado | sí |
| `Neon_Tile_Corner` | neon | Camino | 4.43×3.58×4.06 | 204 | 124 | dedicado | sí |
| `Neon_Ground_Block` | neon | Suelo | 8.0×4.35×8.0 | 240 | 228 | dedicado | sí |
| `Otono_Tile_Straight` | otono | Camino | 5.3×3.58×8.0 | 1068 |  | dedicado | sí |
| `Otono_Tile_Corner` | otono | Camino | 4.53×3.58×4.06 | 400 |  | dedicado | sí |
| `Otono_Ground_Block` | otono | Suelo | 8.1×4.34×8.1 | 704 |  | dedicado | sí |
| `Volcan_Tile_Straight` | volcan | Camino | 5.17×3.58×8.0 | 788 | 280 | dedicado | sí |
| `Volcan_Tile_Corner` | volcan | Camino | 4.58×3.58×4.06 | 264 | 128 | dedicado | sí |
| `Volcan_Ground_Block` | volcan | Suelo | 8.0×4.51×8.0 | 400 | 212 | dedicado | sí |

### Estructuras (97)

| Nombre | Tema | Sub | Tamaño X×Y×Z | Tris | Glow | Origen | Kit Parts |
|---|---|---|---|---|---|---|---|
| `Invierno_Igloo` | invierno | Edificio | 7.0×5.55×7.4 | 748 |  | adaptado |  |
| `Invierno_Ice_Pillar` | invierno | Pilar | 2.6×10.0×2.6 | 172 |  | adaptado |  |
| `Invierno_Ice_Arch` | invierno | Arco | 9.54×10.61×1.54 | 676 |  | adaptado | sí |
| `Invierno_Snowman` | invierno | Decoración | 2.8×6.3×2.8 | 1334 |  | adaptado |  |
| `Invierno_Cabin` | invierno | Edificio | 6.71×7.4×5.6 | 340 |  | adaptado |  |
| `Invierno_Lamp_Post` | invierno | Decoración | 0.99×7.45×0.99 | 166 |  | adaptado |  |
| `Invierno_Fence` | invierno | Valla | 0.4×2.0×8.4 | 308 |  | adaptado | sí |
| `Invierno_Ice_Wall` | invierno | Muro | 1.5×4.4×8.4 | 624 |  | adaptado | sí |
| `Desierto_Pyramid` | desierto | Monumento | 12.0×8.0×12.0 | 364 |  | adaptado | sí |
| `Desierto_Obelisk` | desierto | Monumento | 3.0×11.2×3.0 | 102 |  | adaptado |  |
| `Desierto_Sandstone_Arch` | desierto | Arco | 9.79×9.71×1.79 | 676 |  | adaptado | sí |
| `Desierto_Ruin_Column` | desierto | Ruina | 3.63×5.0×3.07 | 312 |  | adaptado | sí |
| `Desierto_Mud_House` | desierto | Edificio | 6.0×5.6×5.6 | 624 |  | adaptado |  |
| `Desierto_Market_Stall` | desierto | Edificio | 5.0×3.56×3.78 | 448 |  | adaptado | sí |
| `Desierto_Wall` | desierto | Muro | 1.5×4.8×8.0 | 228 |  | adaptado | sí |
| `Desierto_Sphinx_Block` | desierto | Monumento | 3.2×4.9×8.4 | 404 |  | adaptado | sí |
| `Bosque_Wood_Bridge` | bosque | Puente | 6.0×5.67×18.49 | 3400 | 12 | dedicado | sí |
| `Bosque_Windmill` | bosque | Edificio | 10.79×13.54×6.79 | 2598 | 16 | dedicado |  |
| `Bosque_Stone_Well` | bosque | Decoración | 3.9×4.27×3.2 | 432 |  | adaptado |  |
| `Bosque_Log_Cabin_Small` | bosque | Edificio | 5.71×5.61×4.6 | 296 |  | adaptado |  |
| `Bosque_Fence` | bosque | Valla | 0.4×2.0×8.4 | 308 |  | adaptado | sí |
| `Bosque_Log_Pile` | bosque | Decoración | 2.97×2.7×3.05 | 960 |  | adaptado | sí |
| `Bosque_Mushroom_House` | bosque | Edificio | 6.0×5.25×6.0 | 980 |  | adaptado |  |
| `Bosque_Signpost` | bosque | Señal | 2.96×4.0×0.79 | 132 |  | adaptado | sí |
| `Oceano_Lighthouse` | oceano | Edificio | 4.8×14.4×4.8 | 780 | 350 | adaptado |  |
| `Oceano_Pier` | oceano | Puente | 4.18×2.2×9.9 | 1088 |  | adaptado | sí |
| `Oceano_Buoy` | oceano | Decoración | 2.0×3.3×2.0 | 372 |  | adaptado |  |
| `Oceano_Sailboat` | oceano | Vehículo | 5.0×7.0×4.76 | 120 |  | adaptado |  |
| `Oceano_Beach_Hut` | oceano | Edificio | 5.09×6.8×5.09 | 314 |  | adaptado |  |
| `Oceano_Coral_Arch` | oceano | Arco | 8.54×8.11×1.54 | 676 |  | adaptado | sí |
| `Oceano_Shipwreck` | oceano | Ruina | 10.01×6.41×7.66 | 88 |  | adaptado |  |
| `Oceano_Treasure_Chest` | oceano | Decoración | 2.5×1.98×1.67 | 204 |  | adaptado | sí |
| `Espacio_Rocket` | espacio | Vehículo | 3.78×9.1×4.35 | 506 |  | adaptado |  |
| `Espacio_Satellite` | espacio | Vehículo | 8.2×2.7×1.8 | 302 |  | adaptado |  |
| `Espacio_Planet_Ringed` | espacio | Planeta | 9.5×6.0×9.04 | 1168 |  | adaptado |  |
| `Espacio_Station_Module` | espacio | Edificio | 3.6×3.6×6.0 | 208 | 896 | adaptado |  |
| `Espacio_Antenna_Tower` | espacio | Torre | 3.0×10.15×3.0 | 494 |  | adaptado |  |
| `Espacio_UFO` | espacio | Vehículo | 6.0×2.39×6.0 | 1792 | 440 | adaptado |  |
| `Espacio_Moon_Base_Dome` | espacio | Edificio | 6.8×4.8×7.2 | 736 |  | adaptado |  |
| `Espacio_Portal_Ring` | espacio | Arco | 7.8×7.9×2.0 | 52 | 448 | adaptado |  |
| `Voxel_Building_01` | voxel | Edificio | 4.4×6.5×4.4 | 448 | 176 | adaptado | sí |
| `Voxel_Building_02` | voxel | Edificio | 6.4×10.5×4.4 | 316 | 836 | adaptado | sí |
| `Voxel_Building_03` | voxel | Edificio | 4.4×16.5×6.4 | 1108 | 572 | adaptado | sí |
| `Voxel_Building_04` | voxel | Edificio | 8.4×8.5×6.4 | 316 | 792 | adaptado | sí |
| `Voxel_Building_05` | voxel | Edificio | 6.4×20.5×6.4 | 1372 | 836 | adaptado | sí |
| `Voxel_Gold_Pyramid` | voxel | Monumento | 9.9×9.9×9.9 | 7260 |  | adaptado | sí |
| `Voxel_Wireframe_Cube` | voxel | Decoración | 4.3×4.3×4.3 | 528 |  | adaptado | sí |
| `Voxel_Tower` | voxel | Torre | 7.0×23.33×8.4 | 2812 | 1340 | dedicado | sí |
| `Voxel_Bridge` | voxel | Puente | 4.0×2.5×12.0 | 576 |  | adaptado | sí |
| `Voxel_Tree` | voxel | Árbol vóxel | 3.4×5.7×3.4 | 548 |  | adaptado | sí |
| `Voxel_Glitch_Cluster` | voxel | Decoración | 4.11×4.42×3.04 | 552 |  | adaptado | sí |
| `Voxel_Sun` | voxel | Decoración | 5.0×5.0×1.0 | 396 | 528 | adaptado | sí |
| `Templo_Pillar` | templo | Pilar | 2.6×10.0×2.6 | 260 |  | adaptado | sí |
| `Templo_Pillar_Broken` | templo | Ruina | 4.55×4.5×3.3 | 416 |  | adaptado | sí |
| `Templo_Gate` | templo | Arco | 9.6×7.5×1.0 | 348 |  | adaptado | sí |
| `Templo_Stairs` | templo | Escalera | 6.0×4.2×6.0 | 264 |  | adaptado | sí |
| `Templo_Pagoda` | templo | Edificio | 13.0×16.3×14.5 | 4126 | 16 | dedicado |  |
| `Templo_Stone_Lantern` | templo | Decoración | 1.7×3.85×1.7 | 178 |  | adaptado |  |
| `Templo_Ruined_Wall` | templo | Ruina | 1.4×4.75×9.95 | 468 |  | adaptado | sí |
| `Templo_Altar` | templo | Monumento | 5.0×4.42×5.0 | 234 |  | adaptado |  |
| `Templo_Bell` | templo | Decoración | 4.0×5.4×1.97 | 288 |  | adaptado |  |
| `Neon_Arch` | neon | Arco | 8.77×10.32×0.77 | 176 | 484 | adaptado | sí |
| `Neon_Ring_Gate` | neon | Arco | 7.6×7.6×0.6 | 896 |  | adaptado |  |
| `Neon_Pillar` | neon | Pilar | 2.05×10.0×2.05 | 220 | 176 | adaptado | sí |
| `Neon_Grid_Tower` | neon | Torre | 3.1×13.18×3.1 | 712 | 264 | adaptado | sí |
| `Neon_Holo_Cube` | neon | Decoración | 4.17×4.17×3.49 | 264 |  | adaptado | sí |
| `Neon_Triangle_Frame` | neon | Arco | 7.46×6.36×0.35 | 132 |  | adaptado | sí |
| `Neon_Billboard` | neon | Decoración | 6.0×8.5×0.49 | 88 | 72 | adaptado | sí |
| `Neon_Speaker_Wall` | neon | Muro | 8.9×5.9×2.07 | 792 | 936 | adaptado | sí |
| `Otono_Barn` | otono | Edificio | 7.71×7.61×6.6 | 296 |  | adaptado |  |
| `Otono_Haystack` | otono | Decoración | 3.58×3.6×3.58 | 194 |  | adaptado |  |
| `Otono_Hay_Bale` | otono | Decoración | 2.2×2.0×2.0 | 156 |  | adaptado | sí |
| `Otono_Scarecrow` | otono | Decoración | 3.6×6.1×1.8 | 458 |  | adaptado |  |
| `Otono_Wooden_Gate` | otono | Valla | 5.64×3.0×0.64 | 396 |  | adaptado | sí |
| `Otono_Lantern_Post` | otono | Decoración | 1.95×5.0×0.7 | 88 | 44 | adaptado | sí |
| `Otono_Well` | otono | Decoración | 3.7×4.07×3.0 | 276 |  | adaptado |  |
| `Otono_Cart` | otono | Vehículo | 3.0×2.65×4.0 | 1228 |  | adaptado | sí |
| `Volcan_Basalt_Columns` | volcan | Roca | 3.21×5.67×3.84 | 476 |  | adaptado |  |
| `Volcan_Lava_Bridge` | volcan | Puente | 4.4×2.0×10.0 | 260 | 52 | adaptado | sí |
| `Volcan_Obsidian_Spire` | volcan | Roca | 3.79×9.16×2.88 | 72 |  | adaptado |  |
| `Volcan_Ruined_Tower` | volcan | Ruina | 4.7×7.0×4.85 | 376 | 44 | adaptado | sí |
| `Volcan_Fire_Brazier` | volcan | Decoración | 2.75×4.8×2.75 | 224 | 20 | adaptado |  |
| `Volcan_Small_Volcano` | volcan | Monumento | 11.84×5.1×11.84 | 156 | 156 | adaptado |  |
| `Volcan_Lava_Pool` | volcan | Trampa | 6.8×1.0×6.8 | 156 | 176 | adaptado |  |
| `Volcan_Skull_Rock` | volcan | Roca | 4.26×3.8×4.09 | 614 |  | adaptado |  |
| `Castle_Tower` | comun | Castillo | 6.0×14.0×6.0 | 370 |  | adaptado |  |
| `Castle_Wall` | comun | Castillo | 2.0×7.0×10.0 | 352 |  | adaptado | sí |
| `Castle_Gate` | comun | Castillo | 11.84×8.0×3.84 | 616 |  | adaptado | sí |
| `Column_Classic` | comun | Pilar | 2.6×9.0×2.6 | 260 |  | adaptado | sí |
| `Arch_Round` | comun | Arco | 9.54×10.61×1.54 | 676 |  | adaptado | sí |
| `Stairs_Block` | comun | Escalera | 6.0×5.0×10.0 | 580 |  | adaptado | sí |
| `Bridge_Arch` | comun | Puente | 4.0×5.0×18.05 | 732 |  | adaptado | sí |
| `Wall_Brick` | comun | Muro | 1.0×4.95×10.95 | 1100 |  | adaptado | sí |
| `Fence_Generic` | comun | Valla | 0.4×2.0×8.4 | 308 |  | adaptado | sí |
| `House_Simple` | comun | Edificio | 6.71×6.66×5.6 | 296 |  | adaptado |  |
| `House_Tall` | comun | Edificio | 5.71×10.21×5.6 | 296 |  | adaptado |  |
| `Ruins_Corner` | comun | Ruina | 7.91×6.2×8.17 | 452 |  | adaptado | sí |

### Naturaleza (81)

| Nombre | Tema | Sub | Tamaño X×Y×Z | Tris | Glow | Origen | Kit Parts |
|---|---|---|---|---|---|---|---|
| `Invierno_Pine_Snow` | invierno | Árbol | 6.55×9.99×6.78 | 578 | 78 | dedicado |  |
| `Invierno_Pine_Snow_Tall` | invierno | Árbol | 6.15×10.31×6.3 | 678 | 78 | dedicado |  |
| `Invierno_Pine_Frozen` | invierno | Árbol | 6.23×8.56×6.29 | 390 | 188 | dedicado |  |
| `Invierno_Bare_Tree` | invierno | Árbol | 3.46×6.6×3.56 | 1008 |  | dedicado |  |
| `Bosque_Pine` | bosque | Árbol | 6.15×7.34×6.33 | 212 |  | dedicado |  |
| `Bosque_Pine_Tall` | bosque | Árbol | 6.22×8.96×6.34 | 288 |  | dedicado |  |
| `Bosque_Round_Tree` | bosque | Árbol | 6.93×9.28×6.34 | 952 |  | dedicado |  |
| `Bosque_Round_Tree_Big` | bosque | Árbol | 5.96×9.27×6.14 | 740 |  | dedicado |  |
| `Bosque_Birch` | bosque | Árbol | 6.02×9.09×5.87 | 776 |  | dedicado |  |
| `Bosque_Fruit_Tree` | bosque | Árbol | 6.12×8.06×5.64 | 920 |  | dedicado |  |
| `Otono_Round_Tree_Orange` | otono | Árbol | 6.09×8.12×5.91 | 740 |  | dedicado |  |
| `Otono_Round_Tree_Red` | otono | Árbol | 5.7×8.06×5.63 | 740 |  | dedicado |  |
| `Otono_Pine_Gold` | otono | Árbol | 6.18×8.23×6.25 | 248 |  | dedicado |  |
| `Otono_Tall_Tree` | otono | Árbol | 5.58×9.95×6.03 | 740 |  | dedicado |  |
| `Desierto_Palm` | desierto | Árbol | 6.47×6.52×6.47 | 1884 |  | dedicado |  |
| `Desierto_Palm_Bent` | desierto | Árbol | 6.95×6.52×6.47 | 1884 |  | dedicado |  |
| `Desierto_Cactus_Tall` | desierto | Árbol | 3.19×5.44×2.52 | 558 |  | dedicado |  |
| `Desierto_Cactus_Round` | desierto | Árbol | 2.8×2.58×2.73 | 350 |  | dedicado |  |
| `Desierto_Cactus_Small` | desierto | Árbol | 2.52×3.04×2.44 | 380 |  | dedicado |  |
| `Templo_Blossom_Tree` | templo | Árbol | 6.09×8.03×6.03 | 848 |  | dedicado |  |
| `Templo_Bonsai` | templo | Árbol | 3.74×3.42×3.3 | 620 |  | dedicado |  |
| `Volcan_Dead_Tree` | volcan | Árbol | 3.24×6.44×3.77 | 588 | 240 | dedicado |  |
| `Espacio_Crystal_Tree` | espacio | Árbol | 3.45×6.5×3.55 | 402 |  | adaptado |  |
| `Neon_Tree` | neon | Árbol | 5.9×8.16×5.74 | 260 | 480 | dedicado |  |
| `Voxel_Pine` | voxel | Árbol | 5.0×6.7×5.0 | 244 |  | adaptado | sí |
| `Bosque_Bush` | bosque | Arbusto | 3.48×1.95×2.46 | 540 |  | dedicado |  |
| `Otono_Bush` | otono | Arbusto | 3.38×1.84×2.46 | 400 |  | dedicado |  |
| `Invierno_Bush` | invierno | Arbusto | 3.38×1.86×2.45 | 780 |  | dedicado |  |
| `Desierto_Bush` | desierto | Arbusto | 3.34×1.84×2.44 | 540 |  | dedicado |  |
| `Templo_Bush` | templo | Arbusto | 3.48×1.83×2.53 | 540 |  | dedicado |  |
| `Comun_Rock` | comun | Roca | 5.8×2.55×4.98 | 652 |  | dedicado |  |
| `Comun_Rock_Big` | comun | Roca | 6.04×3.06×5.2 | 836 |  | dedicado |  |
| `Desierto_Rock` | desierto | Roca | 5.27×2.56×5.23 | 604 |  | dedicado |  |
| `Desierto_Rock_Big` | desierto | Roca | 5.49×2.97×5.44 | 836 |  | dedicado |  |
| `Invierno_Rock` | invierno | Roca | 5.27×2.56×5.23 | 604 |  | dedicado |  |
| `Invierno_Rock_Big` | invierno | Roca | 5.49×2.97×5.44 | 836 |  | dedicado |  |
| `Volcan_Rock` | volcan | Roca | 5.53×2.52×5.12 | 396 | 208 | dedicado |  |
| `Volcan_Rock_Big` | volcan | Roca | 5.53×2.97×5.08 | 523 | 313 | dedicado |  |
| `Bosque_Rock` | bosque | Roca | 5.53×2.52×5.12 | 604 |  | dedicado |  |
| `Bosque_Rock_Big` | bosque | Roca | 5.53×2.97×5.08 | 836 |  | dedicado |  |
| `Oceano_Rock` | oceano | Roca | 4.93×2.52×4.56 | 796 |  | dedicado |  |
| `Oceano_Rock_Big` | oceano | Roca | 5.63×2.97×5.45 | 1028 |  | dedicado |  |
| `Espacio_Rock` | espacio | Roca | 5.2×2.69×4.65 | 604 | 160 | dedicado |  |
| `Espacio_Rock_Big` | espacio | Roca | 5.87×3.06×4.41 | 836 | 160 | dedicado |  |
| `Templo_Rock` | templo | Roca | 5.53×2.52×5.12 | 652 |  | dedicado |  |
| `Templo_Rock_Big` | templo | Roca | 5.53×2.97×5.08 | 884 |  | dedicado |  |
| `Espacio_Crystals` | espacio | Cristal | 4.08×5.09×4.55 | 20 | 600 | dedicado |  |
| `Invierno_Crystals` | invierno | Cristal | 3.79×5.09×4.55 | 20 | 480 | dedicado |  |
| `Volcan_Crystals` | volcan | Cristal | 3.79×5.09×4.55 | 20 | 480 | dedicado |  |
| `Neon_Crystals` | neon | Cristal | 3.79×5.09×4.55 | 20 | 480 | dedicado |  |
| `Templo_Crystals` | templo | Cristal | 3.79×5.09×4.55 | 20 | 480 | dedicado |  |
| `Bosque_Flowers_Patch` | bosque | Flor | 3.2×1.5×3.2 | 6116 |  | adaptado |  |
| `Templo_Lotus` | templo | Flor | 3.0×1.17×3.0 | 448 |  | adaptado |  |
| `Desierto_Flower` | desierto | Flor | 0.97×1.4×1.01 | 1192 |  | adaptado |  |
| `Bosque_Mushroom_Red` | bosque | Hongo | 1.98×1.76×1.99 | 776 |  | adaptado |  |
| `Bosque_Mushroom_Cluster` | bosque | Hongo | 2.24×1.32×1.6 | 732 |  | adaptado |  |
| `Espacio_Glow_Mushroom` | espacio | Hongo | 2.18×2.15×2.18 | 108 | 80 | adaptado |  |
| `Cloud_01` | comun | Nube | 6.04×2.67×2.76 | 560 |  | dedicado |  |
| `Cloud_02` | comun | Nube | 6.06×2.67×2.86 | 560 |  | dedicado |  |
| `Cloud_03` | comun | Nube | 6.06×2.71×2.8 | 560 |  | dedicado |  |
| `Otono_Cloud_Sunset` | otono | Nube | 6.06×2.7×2.85 | 560 |  | dedicado |  |
| `Neon_Cloud` | neon | Nube | 6.05×2.74×2.81 | 560 |  | dedicado |  |
| `Invierno_Iceberg` | invierno | Hielo | 8.8×6.36×8.8 | 656 |  | adaptado |  |
| `Invierno_Iceberg_Tall` | invierno | Hielo | 5.15×7.0×5.09 | 124 |  | adaptado |  |
| `Invierno_Snow_Mound` | invierno | Hielo | 5.46×1.82×4.1 | 80 |  | adaptado |  |
| `Oceano_Coral_01` | oceano | Coral | 2.12×3.3×1.44 | 456 |  | adaptado |  |
| `Oceano_Coral_02` | oceano | Coral | 2.32×3.22×1.5 | 448 |  | adaptado |  |
| `Oceano_Coral_03` | oceano | Coral | 2.1×2.95×2.68 | 456 |  | adaptado |  |
| `Oceano_Seaweed` | oceano | Coral | 2.02×4.83×0.15 | 660 |  | adaptado | sí |
| `Oceano_Shell` | oceano | Coral | 2.38×0.38×1.22 | 224 |  | adaptado |  |
| `Oceano_Starfish` | oceano | Coral | 1.81×0.3×1.72 | 116 |  | adaptado |  |
| `Oceano_Lily_Pad` | oceano | Coral | 2.39×0.1×2.4 | 104 |  | adaptado |  |
| `Otono_Pumpkin` | otono | Decoración natural | 2.15×2.2×2.25 | 136 |  | adaptado |  |
| `Bosque_Log` | bosque | Decoración natural | 4.02×1.17×1.2 | 160 |  | adaptado | sí |
| `Bosque_Stump` | bosque | Decoración natural | 1.56×1.02×1.6 | 160 |  | adaptado | sí |
| `Bosque_Grass_Tuft` | bosque | Decoración natural | 0.9×1.31×0.86 | 36 |  | adaptado |  |
| `Espacio_Asteroid` | espacio | Roca | 3.91×3.87×3.75 | 268 |  | adaptado |  |
| `Espacio_Asteroid_Small` | espacio | Roca | 1.46×1.51×1.46 | 108 |  | adaptado |  |
| `Espacio_Planet_Small` | espacio | Planeta | 4.44×4.17×4.1 | 528 |  | adaptado |  |
| `Volcan_Lava_Rock` | volcan | Roca | 3.01×2.87×2.74 | 244 | 108 | adaptado |  |
| `Volcan_Smoke_Vent` | volcan | Roca | 3.09×4.44×3.09 | 484 |  | adaptado |  |

### Animales (22)

| Nombre | Tema | Sub | Tamaño X×Y×Z | Tris | Glow | Origen | Kit Parts |
|---|---|---|---|---|---|---|---|
| `Animal_Bird` | bosque | Animal | 4.14×2.85×3.08 | 1302 | 72 | dedicado |  |
| `Animal_Bird_Flying` | comun | Animal | 4.4×0.72×2.09 | 310 |  | adaptado |  |
| `Animal_Seagull` | oceano | Animal | 4.49×1.09×1.97 | 382 |  | adaptado |  |
| `Animal_Fish` | oceano | Animal | 0.85×1.45×3.0 | 504 |  | adaptado |  |
| `Animal_Fish_Tropical` | oceano | Animal | 0.82×2.22×2.72 | 592 |  | adaptado |  |
| `Animal_Whale` | oceano | Animal | 7.54×5.53×14.78 | 1168 | 132 | dedicado |  |
| `Animal_Dolphin` | oceano | Animal | 1.6×2.15×5.75 | 558 |  | adaptado |  |
| `Animal_Jellyfish` | oceano | Animal | 1.95×2.7×2.05 | 152 |  | adaptado |  |
| `Animal_Turtle` | oceano | Animal | 2.98×1.44×3.65 | 480 |  | adaptado |  |
| `Animal_Crab` | oceano | Animal | 3.28×1.49×1.88 | 1152 |  | adaptado |  |
| `Animal_Deer` | bosque | Animal | 1.93×6.41×5.51 | 1286 | 72 | dedicado | sí |
| `Animal_Rabbit` | bosque | Animal | 1.4×2.76×2.5 | 1544 |  | adaptado |  |
| `Animal_Fox` | otono | Animal | 1.39×3.1×5.81 | 1266 | 72 | dedicado |  |
| `Animal_Penguin` | invierno | Animal | 2.22×3.33×1.77 | 1022 |  | adaptado |  |
| `Animal_Polar_Bear` | invierno | Animal | 1.8×3.05×4.52 | 920 |  | adaptado | sí |
| `Animal_Butterfly` | bosque | Animal | 2.0×0.16×1.25 | 44 |  | adaptado |  |
| `Animal_Owl` | otono | Animal | 1.95×3.03×1.87 | 786 |  | adaptado |  |
| `Animal_Bat` | volcan | Animal | 4.2×1.2×1.0 | 332 | 392 | adaptado |  |
| `Animal_Camel` | desierto | Animal | 1.2×4.25×4.4 | 1156 |  | adaptado | sí |
| `Animal_Snail` | bosque | Animal | 0.7×1.8×2.2 | 516 |  | adaptado |  |
| `Animal_Cat_Voxel` | voxel | Animal | 1.2×2.65×3.48 | 428 |  | adaptado | sí |
| `Animal_Space_Jelly` | espacio | Animal | 2.24×2.6×2.24 | 588 |  | adaptado |  |

### Música (19)

| Nombre | Tema | Sub | Tamaño X×Y×Z | Tris | Glow | Origen | Kit Parts |
|---|---|---|---|---|---|---|---|
| `Music_Speaker_Cube` | comun | Reactivo | 4.2×5.68×3.6 | 1220 | 584 | dedicado | sí |
| `Music_Speaker_Tall` | comun | Reactivo | 3.0×8.0×3.13 | 552 | 332 | adaptado | sí |
| `Music_EQ_Bar` | comun | Reactivo | 1.2×4.0×1.2 | 52 | 44 | adaptado | sí |
| `Music_EQ_Bars_Row` | comun | Reactivo | 10.58×5.33×2.84 | 592 | 3500 | dedicado | sí |
| `Music_EQ_Segment_Bar` | comun | Reactivo | 1.2×6.25×1.2 | 104 | 312 | adaptado | sí |
| `Music_Piston` | comun | Reactivo | 3.62×4.12×3.62 | 1876 | 400 | dedicado | sí |
| `Music_Ring_Pulse` | comun | Reactivo | 6.6×0.6×6.6 | 448 |  | adaptado |  |
| `Music_Ring_Double` | comun | Reactivo | 6.5×0.5×6.5 | 448 | 448 | adaptado |  |
| `Music_Ring_Vertical` | comun | Reactivo | 6.6×6.6×0.6 | 448 |  | adaptado |  |
| `Music_Drum_Pad` | comun | Reactivo | 3.8×1.3×3.8 | 760 |  | adaptado |  |
| `Music_Beat_Pillar` | comun | Reactivo | 3.51×8.75×3.51 | 520 | 1148 | dedicado | sí |
| `Music_Note_Eighth` | comun | Reactivo | 3.3×4.81×0.9 | 528 |  | adaptado |  |
| `Music_Note_Double` | comun | Reactivo | 4.26×4.63×0.8 | 1012 |  | adaptado |  |
| `Music_Bass_Cone` | comun | Reactivo | 4.0×2.1×4.0 | 312 | 288 | adaptado |  |
| `Music_Disco_Ball` | comun | Reactivo | 4.0×6.0×4.0 | 732 |  | adaptado |  |
| `Music_Metronome` | comun | Reactivo | 2.24×5.0×2.24 | 132 |  | adaptado |  |
| `Music_Piano_Keys` | comun | Reactivo | 7.95×1.5×4.0 | 572 |  | adaptado | sí |
| `Music_Vinyl` | comun | Reactivo | 6.0×0.25×6.0 | 636 | 76 | adaptado |  |
| `Music_Pulse_Pyramid` | comun | Reactivo | 4.0×3.2×4.0 | 44 | 156 | adaptado | sí |

### Partículas (15)

| Nombre | Tema | Sub | Tamaño X×Y×Z | Tris | Glow | Origen | Kit Parts |
|---|---|---|---|---|---|---|---|
| `FX_Shard_Triangle` | comun | Malla partícula | 0.98×0.1×0.88 | 32 |  | adaptado |  |
| `FX_Cube_Debris` | comun | Malla partícula | 0.5×0.5×0.5 | 44 |  | adaptado | sí |
| `FX_Star_3D` | comun | Malla partícula | 1.43×0.3×1.36 | 116 |  | adaptado |  |
| `FX_Sparkle_4Point` | comun | Malla partícula | 1.71×0.2×1.71 | 92 |  | adaptado |  |
| `FX_Confetti_Quad` | comun | Malla partícula | 0.6×0.06×0.35 | 12 |  | adaptado | sí |
| `FX_Snowflake` | comun | Malla partícula | 1.45×0.1×1.6 | 660 |  | adaptado | sí |
| `FX_Leaf` | comun | Malla partícula | 0.7×0.05×1.2 | 20 |  | adaptado |  |
| `FX_Petal` | comun | Malla partícula | 0.47×0.1×0.8 | 196 |  | adaptado |  |
| `FX_Ember` | comun | Malla partícula | 0.35×0.4×0.34 | 20 |  | adaptado |  |
| `FX_Bubble` | comun | Malla partícula | 0.8×0.8×0.8 | 440 |  | adaptado | sí |
| `FX_Raindrop` | comun | Malla partícula | 0.39×0.7×0.4 | 206 |  | adaptado |  |
| `FX_Diamond_Small` | comun | Malla partícula | 0.62×0.44×0.72 | 78 |  | adaptado |  |
| `FX_Ring_Small` | comun | Malla partícula | 1.16×0.16×1.16 | 448 |  | adaptado |  |
| `FX_Heart` | comun | Malla partícula | 1.89×0.2×1.48 | 152 |  | adaptado |  |
| `FX_Music_Note_Flat` | comun | Malla partícula | 1.09×0.1×1.95 | 196 |  | adaptado | sí |

## Texturas (90)

| Archivo | Tema | Uso | Tipo | Material sugerido |
|---|---|---|---|---|
| `texturas/invierno/Tex_Invierno_Nieve.png` | invierno | suelo | albedo | Snow |
| `texturas/invierno/Tex_Invierno_Hielo_Grietas.png` | invierno | suelo/camino | albedo | Ice |
| `texturas/invierno/Tex_Invierno_Losas_Hielo.png` | invierno | camino | albedo | Ice |
| `texturas/invierno/Tex_Invierno_Ladrillo_Hielo.png` | invierno | muro | albedo | Ice |
| `texturas/invierno/Tex_Invierno_Madera_Fria.png` | invierno | madera | albedo | Wood |
| `texturas/invierno/Tex_Invierno_Tejas_Nevadas.png` | invierno | techo | albedo | Snow |
| `texturas/invierno/Tex_Invierno_Facetas_Glaciar.png` | invierno | decor | albedo | Ice |
| `texturas/desierto/Tex_Desierto_Arena.png` | desierto | suelo | albedo | Sand |
| `texturas/desierto/Tex_Desierto_Dunas.png` | desierto | suelo | albedo | Sand |
| `texturas/desierto/Tex_Desierto_Arenisca_Bloques.png` | desierto | muro | albedo | Sandstone |
| `texturas/desierto/Tex_Desierto_Losas_Templo.png` | desierto | camino | albedo | Sandstone |
| `texturas/desierto/Tex_Desierto_Baldosa_Hex.png` | desierto | camino | albedo | SmoothPlastic |
| `texturas/desierto/Tex_Desierto_Rayas_Tela.png` | desierto | decor | albedo | Fabric |
| `texturas/desierto/Tex_Desierto_Facetas_Roca.png` | desierto | roca | albedo | Rock |
| `texturas/bosque/Tex_Bosque_Cesped.png` | bosque | suelo | albedo | Grass |
| `texturas/bosque/Tex_Bosque_Cesped_Flores.png` | bosque | suelo | albedo | Grass |
| `texturas/bosque/Tex_Bosque_Tierra.png` | bosque | suelo | albedo | Ground |
| `texturas/bosque/Tex_Bosque_Camino_Piedras.png` | bosque | camino | albedo | Cobblestone |
| `texturas/bosque/Tex_Bosque_Tablones.png` | bosque | madera | albedo | WoodPlanks |
| `texturas/bosque/Tex_Bosque_Musgo_Facetas.png` | bosque | decor | albedo | Grass |
| `texturas/bosque/Tex_Bosque_Corteza.png` | bosque | madera | albedo | Wood |
| `texturas/oceano/Tex_Oceano_Agua_Olas.png` | oceano | agua | albedo | Glass |
| `texturas/oceano/Tex_Oceano_Agua_Profunda.png` | oceano | agua | albedo | Glass |
| `texturas/oceano/Tex_Oceano_Arena_Playa.png` | oceano | suelo | albedo | Sand |
| `texturas/oceano/Tex_Oceano_Muelle.png` | oceano | madera | albedo | WoodPlanks |
| `texturas/oceano/Tex_Oceano_Azulejo.png` | oceano | camino | albedo | SmoothPlastic |
| `texturas/oceano/Tex_Oceano_Escamas.png` | oceano | decor | albedo | SmoothPlastic |
| `texturas/oceano/Tex_Oceano_Coral_Puntos.png` | oceano | decor | albedo | SmoothPlastic |
| `texturas/espacio/Tex_Espacio_Panel_Metal.png` | espacio | muro | albedo | DiamondPlate |
| `texturas/espacio/Tex_Espacio_Panel_Hex.png` | espacio | muro | albedo | Metal |
| `texturas/espacio/Tex_Espacio_Estrellas.png` | espacio | fondo | albedo | SmoothPlastic |
| `texturas/espacio/Tex_Espacio_Suelo_Lunar.png` | espacio | suelo | albedo | Slate |
| `texturas/espacio/Tex_Espacio_Rejilla_Cian.png` | espacio | camino | albedo | Neon |
| `texturas/espacio/Tex_Espacio_Rayas_Aviso.png` | espacio | decor | albedo | SmoothPlastic |
| `texturas/espacio/Tex_Espacio_Facetas_Nebulosa.png` | espacio | decor | albedo | SmoothPlastic |
| `texturas/voxel/Tex_Voxel_Pixeles_Dia.png` | voxel | suelo | albedo | SmoothPlastic |
| `texturas/voxel/Tex_Voxel_Pixeles_Noche.png` | voxel | suelo | albedo | SmoothPlastic |
| `texturas/voxel/Tex_Voxel_Camino_Crema.png` | voxel | camino | albedo | SmoothPlastic |
| `texturas/voxel/Tex_Voxel_Alambre_Cian.png` | voxel | decor | albedo | Neon |
| `texturas/voxel/Tex_Voxel_Facetas_Coral.png` | voxel | decor | albedo | SmoothPlastic |
| `texturas/voxel/Tex_Voxel_Ladrillo_Voxel.png` | voxel | muro | albedo | SmoothPlastic |
| `texturas/voxel/Tex_Voxel_Oro_Pixel.png` | voxel | decor | albedo | Foil |
| `texturas/templo/Tex_Templo_Piedra_Losas.png` | templo | camino | albedo | Limestone |
| `texturas/templo/Tex_Templo_Muro_Bloques.png` | templo | muro | albedo | Limestone |
| `texturas/templo/Tex_Templo_Mosaico.png` | templo | camino | albedo | Marble |
| `texturas/templo/Tex_Templo_Teja_Roja.png` | templo | techo | albedo | Slate |
| `texturas/templo/Tex_Templo_Madera_Lacada.png` | templo | madera | albedo | Wood |
| `texturas/templo/Tex_Templo_Piedra_Musgo.png` | templo | muro | albedo | Limestone |
| `texturas/templo/Tex_Templo_Hex_Jade.png` | templo | decor | albedo | Marble |
| `texturas/neon/Tex_Neon_Rejilla_Magenta.png` | neon | suelo | albedo | Neon |
| `texturas/neon/Tex_Neon_Rejilla_Cian.png` | neon | suelo | albedo | Neon |
| `texturas/neon/Tex_Neon_Rayas_Neon.png` | neon | decor | albedo | Neon |
| `texturas/neon/Tex_Neon_Hex_Neon.png` | neon | muro | albedo | Neon |
| `texturas/neon/Tex_Neon_Puntos_Neon.png` | neon | decor | albedo | Neon |
| `texturas/neon/Tex_Neon_Facetas_Oscuras.png` | neon | decor | albedo | SmoothPlastic |
| `texturas/neon/Tex_Neon_Damero_Oscuro.png` | neon | camino | albedo | SmoothPlastic |
| `texturas/otono/Tex_Otono_Hojas_Suelo.png` | otono | suelo | albedo | Grass |
| `texturas/otono/Tex_Otono_Cesped_Seco.png` | otono | suelo | albedo | Grass |
| `texturas/otono/Tex_Otono_Tablones_Otono.png` | otono | madera | albedo | WoodPlanks |
| `texturas/otono/Tex_Otono_Camino_Adoquin.png` | otono | camino | albedo | Cobblestone |
| `texturas/otono/Tex_Otono_Tejas_Otono.png` | otono | techo | albedo | Slate |
| `texturas/otono/Tex_Otono_Facetas_Otono.png` | otono | decor | albedo | SmoothPlastic |
| `texturas/otono/Tex_Otono_Paja.png` | otono | decor | albedo | Fabric |
| `texturas/volcan/Tex_Volcan_Lava_Grietas.png` | volcan | suelo | albedo | CrackedLava |
| `texturas/volcan/Tex_Volcan_Basalto_Hex.png` | volcan | camino | albedo | Basalt |
| `texturas/volcan/Tex_Volcan_Ceniza.png` | volcan | suelo | albedo | Ground |
| `texturas/volcan/Tex_Volcan_Roca_Facetas.png` | volcan | roca | albedo | Rock |
| `texturas/volcan/Tex_Volcan_Obsidiana.png` | volcan | camino | albedo | Glass |
| `texturas/volcan/Tex_Volcan_Muro_Oscuro.png` | volcan | muro | albedo | Basalt |
| `texturas/volcan/Tex_Volcan_Lava_Flujo.png` | volcan | lava | albedo | Neon |
| `texturas/degradados/Tex_Degradado_Amanecer.png` | comun | degradado (vertical, 12 bandas) | albedo | SmoothPlastic |
| `texturas/degradados/Tex_Degradado_Cielo_Dia.png` | comun | degradado (vertical, 12 bandas) | albedo | SmoothPlastic |
| `texturas/degradados/Tex_Degradado_Atardecer.png` | comun | degradado (vertical, 12 bandas) | albedo | SmoothPlastic |
| `texturas/degradados/Tex_Degradado_Noche.png` | comun | degradado (vertical, 12 bandas) | albedo | SmoothPlastic |
| `texturas/degradados/Tex_Degradado_Neon.png` | comun | degradado (vertical, 12 bandas) | albedo | SmoothPlastic |
| `texturas/degradados/Tex_Degradado_Oceano.png` | comun | degradado (vertical, 12 bandas) | albedo | SmoothPlastic |
| `texturas/degradados/Tex_Degradado_Lava.png` | comun | degradado (vertical, 12 bandas) | albedo | SmoothPlastic |
| `texturas/degradados/Tex_Degradado_Bosque.png` | comun | degradado (vertical, 12 bandas) | albedo | SmoothPlastic |
| `texturas/pbr/Tex_PBR_Piedra_Color.png` | comun | PBR Piedra (Color) para SurfaceAppearance | color | Slate |
| `texturas/pbr/Tex_PBR_Piedra_Normal.png` | comun | PBR Piedra (Normal) para SurfaceAppearance | normal | Slate |
| `texturas/pbr/Tex_PBR_Piedra_Roughness.png` | comun | PBR Piedra (Roughness) para SurfaceAppearance | roughness | Slate |
| `texturas/pbr/Tex_PBR_Madera_Color.png` | comun | PBR Madera (Color) para SurfaceAppearance | color | WoodPlanks |
| `texturas/pbr/Tex_PBR_Madera_Normal.png` | comun | PBR Madera (Normal) para SurfaceAppearance | normal | WoodPlanks |
| `texturas/pbr/Tex_PBR_Madera_Roughness.png` | comun | PBR Madera (Roughness) para SurfaceAppearance | roughness | WoodPlanks |
| `texturas/pbr/Tex_PBR_Ladrillo_Color.png` | comun | PBR Ladrillo (Color) para SurfaceAppearance | color | Brick |
| `texturas/pbr/Tex_PBR_Ladrillo_Normal.png` | comun | PBR Ladrillo (Normal) para SurfaceAppearance | normal | Brick |
| `texturas/pbr/Tex_PBR_Ladrillo_Roughness.png` | comun | PBR Ladrillo (Roughness) para SurfaceAppearance | roughness | Brick |
| `texturas/pbr/Tex_PBR_Metal_Color.png` | comun | PBR Metal (Color) para SurfaceAppearance | color | Metal |
| `texturas/pbr/Tex_PBR_Metal_Normal.png` | comun | PBR Metal (Normal) para SurfaceAppearance | normal | Metal |
| `texturas/pbr/Tex_PBR_Metal_Roughness.png` | comun | PBR Metal (Roughness) para SurfaceAppearance | roughness | Metal |

## Cielos (20)

| Nombre | Carpeta |
|---|---|
| `Sky_Invierno_Dia` | `cielos/Sky_Invierno_Dia/` |
| `Sky_Invierno_Aurora` | `cielos/Sky_Invierno_Aurora/` |
| `Sky_Desierto_Dia` | `cielos/Sky_Desierto_Dia/` |
| `Sky_Desierto_Atardecer` | `cielos/Sky_Desierto_Atardecer/` |
| `Sky_Bosque_Dia` | `cielos/Sky_Bosque_Dia/` |
| `Sky_Bosque_Niebla` | `cielos/Sky_Bosque_Niebla/` |
| `Sky_Oceano_Dia` | `cielos/Sky_Oceano_Dia/` |
| `Sky_Oceano_Atardecer` | `cielos/Sky_Oceano_Atardecer/` |
| `Sky_Espacio_Nebulosa` | `cielos/Sky_Espacio_Nebulosa/` |
| `Sky_Espacio_Planeta` | `cielos/Sky_Espacio_Planeta/` |
| `Sky_Voxel_Noche` | `cielos/Sky_Voxel_Noche/` |
| `Sky_Voxel_Mediodia` | `cielos/Sky_Voxel_Mediodia/` |
| `Sky_Voxel_Amanecer` | `cielos/Sky_Voxel_Amanecer/` |
| `Sky_Templo_Dia` | `cielos/Sky_Templo_Dia/` |
| `Sky_Templo_Ocaso` | `cielos/Sky_Templo_Ocaso/` |
| `Sky_Neon_Synth` | `cielos/Sky_Neon_Synth/` |
| `Sky_Neon_Ciudad` | `cielos/Sky_Neon_Ciudad/` |
| `Sky_Otono_Tarde` | `cielos/Sky_Otono_Tarde/` |
| `Sky_Volcan_Ceniza` | `cielos/Sky_Volcan_Ceniza/` |
| `Sky_Volcan_Erupcion` | `cielos/Sky_Volcan_Erupcion/` |

## UI / 2D (63)

| Archivo | Categoría | Uso | Tamaño px | Tintable |
|---|---|---|---|---|
| `ui2d/hud/HUD_ProgressBar_Frame.png` | hud | Marco de la barra de progreso (9-slice: SliceCenter 30,30,994,66) | 1024×96 |  |
| `ui2d/hud/HUD_ProgressBar_Fill.png` | hud | Relleno (escalar en X según %) | 1024×96 | sí |
| `ui2d/hud/HUD_ProgressBar_Ejemplo.png` | hud | Mockup de referencia de la barra con coronas | 1024×192 |  |
| `ui2d/iconos/Icon_Crown.png` | iconos | Corona obtenida | 128×128 |  |
| `ui2d/iconos/Icon_Crown_Empty.png` | iconos | Corona pendiente (contorno) | 128×128 |  |
| `ui2d/iconos/Icon_Crowns_0de3.png` | iconos | 0 de 3 coronas | 384×128 |  |
| `ui2d/iconos/Icon_Crowns_1de3.png` | iconos | 1 de 3 coronas | 384×128 |  |
| `ui2d/iconos/Icon_Crowns_2de3.png` | iconos | 2 de 3 coronas | 384×128 |  |
| `ui2d/iconos/Icon_Crowns_3de3.png` | iconos | 3 de 3 coronas | 384×128 |  |
| `ui2d/iconos/Icon_Gem.png` | iconos | Gema | 128×128 |  |
| `ui2d/iconos/Icon_Gem_Empty.png` | iconos | Gema pendiente | 128×128 |  |
| `ui2d/iconos/Badge_25.png` | iconos | Insignia 25% | 256×256 |  |
| `ui2d/iconos/Badge_50.png` | iconos | Insignia 50% | 256×256 |  |
| `ui2d/iconos/Badge_75.png` | iconos | Insignia 75% | 256×256 |  |
| `ui2d/iconos/Badge_100.png` | iconos | Insignia 100% | 256×256 |  |
| `ui2d/botones/Btn_Play.png` | botones | Jugar | 256×256 |  |
| `ui2d/botones/Btn_Pause.png` | botones | Pausa | 256×256 |  |
| `ui2d/botones/Btn_Retry.png` | botones | Reintentar | 256×256 |  |
| `ui2d/botones/Btn_Home.png` | botones | Inicio | 256×256 |  |
| `ui2d/botones/Btn_Settings.png` | botones | Ajustes | 256×256 |  |
| `ui2d/botones/Btn_Next.png` | botones | Siguiente | 256×256 |  |
| `ui2d/botones/Btn_Back.png` | botones | Atrás | 256×256 |  |
| `ui2d/botones/Btn_Shop.png` | botones | Tienda | 256×256 |  |
| `ui2d/botones/Btn_Music_On.png` | botones | Música activada | 256×256 |  |
| `ui2d/botones/Btn_Music_Off.png` | botones | Música desactivada | 256×256 |  |
| `ui2d/botones/Btn_Close.png` | botones | Cerrar | 256×256 |  |
| `ui2d/botones/Btn_Check.png` | botones | Confirmar | 256×256 |  |
| `ui2d/botones/Btn_Lock.png` | botones | Nivel bloqueado | 256×256 |  |
| `ui2d/tarjetas/Card_Nivel_Invierno.png` | tarjetas | Tarjeta de nivel (añadir nombre con TextLabel encima) | 512×640 |  |
| `ui2d/tarjetas/Card_Nivel_Desierto.png` | tarjetas | Tarjeta de nivel (añadir nombre con TextLabel encima) | 512×640 |  |
| `ui2d/tarjetas/Card_Nivel_Bosque.png` | tarjetas | Tarjeta de nivel (añadir nombre con TextLabel encima) | 512×640 |  |
| `ui2d/tarjetas/Card_Nivel_Oceano.png` | tarjetas | Tarjeta de nivel (añadir nombre con TextLabel encima) | 512×640 |  |
| `ui2d/tarjetas/Card_Nivel_Espacio.png` | tarjetas | Tarjeta de nivel (añadir nombre con TextLabel encima) | 512×640 |  |
| `ui2d/tarjetas/Card_Nivel_Voxel.png` | tarjetas | Tarjeta de nivel (añadir nombre con TextLabel encima) | 512×640 |  |
| `ui2d/tarjetas/Card_Nivel_Templo.png` | tarjetas | Tarjeta de nivel (añadir nombre con TextLabel encima) | 512×640 |  |
| `ui2d/tarjetas/Card_Nivel_Neon.png` | tarjetas | Tarjeta de nivel (añadir nombre con TextLabel encima) | 512×640 |  |
| `ui2d/tarjetas/Card_Nivel_Otono.png` | tarjetas | Tarjeta de nivel (añadir nombre con TextLabel encima) | 512×640 |  |
| `ui2d/tarjetas/Card_Nivel_Volcan.png` | tarjetas | Tarjeta de nivel (añadir nombre con TextLabel encima) | 512×640 |  |
| `ui2d/particulas/FX_Sparkle.png` | particulas | Destello de 4 puntas | 128×128 | sí |
| `ui2d/particulas/FX_Star5.png` | particulas | Estrella | 128×128 | sí |
| `ui2d/particulas/FX_Star_Glow.png` | particulas | Estrella con halo | 128×128 | sí |
| `ui2d/particulas/FX_Glow_Circle.png` | particulas | Brillo suave | 128×128 | sí |
| `ui2d/particulas/FX_Ring.png` | particulas | Onda expansiva (beat) | 128×128 | sí |
| `ui2d/particulas/FX_Ring_Soft.png` | particulas | Onda suave | 128×128 | sí |
| `ui2d/particulas/FX_Snowflake.png` | particulas | Copo de nieve | 128×128 | sí |
| `ui2d/particulas/FX_Snow_Dot.png` | particulas | Nieve (punto) | 128×128 | sí |
| `ui2d/particulas/FX_Leaf.png` | particulas | Hoja de otoño | 128×128 |  |
| `ui2d/particulas/FX_Leaf_White.png` | particulas | Hoja (tintable) | 128×128 | sí |
| `ui2d/particulas/FX_Petal.png` | particulas | Pétalo | 128×128 |  |
| `ui2d/particulas/FX_Confetti_Rect.png` | particulas | Confeti rectángulo | 128×128 | sí |
| `ui2d/particulas/FX_Confetti_Tri.png` | particulas | Confeti triángulo | 128×128 | sí |
| `ui2d/particulas/FX_Confetti_Circle.png` | particulas | Confeti círculo | 128×128 | sí |
| `ui2d/particulas/FX_Smoke_Puff.png` | particulas | Humo | 128×128 | sí |
| `ui2d/particulas/FX_Square_Pixel.png` | particulas | Píxel/vóxel | 128×128 | sí |
| `ui2d/particulas/FX_Diamond.png` | particulas | Rombo | 128×128 | sí |
| `ui2d/particulas/FX_Ember.png` | particulas | Brasa | 128×128 |  |
| `ui2d/particulas/FX_Bubble.png` | particulas | Burbuja | 128×128 | sí |
| `ui2d/particulas/FX_Music_Note.png` | particulas | Nota musical | 128×128 | sí |
| `ui2d/hud/HUD_Tap_Indicator.png` | hud | Indicador de toque (tutorial) | 256×256 | sí |
| `ui2d/hud/HUD_Contador_Coronas_Gemas.png` | hud | Panel contador (mockup) | 512×160 |  |
| `ui2d/hud/HUD_Panel_Resultado.png` | hud | Panel de resultado (mockup; textos de ejemplo) | 1024×512 |  |
| `ui2d/hud/HUD_Boton_Ancho.png` | hud | Botón ancho vacío (poner TextLabel) | 512×128 |  |
| `ui2d/hud/HUD_Panel_Pequeno.png` | hud | Panel oscuro translúcido | 512×128 |  |

## Limitaciones

- No se probó dentro de Roblox Studio; escala, frente, paleta y caras del cielo siguen la documentación y se verificaron reimportando en Blender.
- Los modelos *adaptados* conservan la silueta de v1 mejorada pieza a pieza; los *dedicados* tienen construcción nueva. Animales y edificios adaptados quedan algo más simples que los héroes.
- Los kits .rbxmx usan Parts (sin biseles).
- Sin rigs ni animaciones: el movimiento va por script (TweenService).