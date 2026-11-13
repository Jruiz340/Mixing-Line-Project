# Dancing-Line-style v2 — Fase 1 (muestra de 21 modelos héroe + 2 texturas + 2 cielos)

Todo creado desde cero (Blender por script + numpy/PIL procedural). No se usó ni se trazó ningún asset del juego original.

## Contenido
- `modelos/<Categoria>/<Nombre>.fbx` + `<Nombre>_pal.png` (paleta embebida en el FBX, 256 px, 1 color por cara vía UV).
- `renders/<Nombre>.png` render de estudio 900 px (3 luces de área, sombras suaves, ciclorama).
- `renders/escena_01_bosque.png`, `escena_02_templo.png`, `escena_03_neon.png` escenas héroe sobre un camino zigzag.
- `texturas/Tex_Bosque_Camino_Piedras.png`, `Tex_Templo_Piedra_Losas.png` (1024, seamless) + vista 2×2.
- `cielos/Sky_Bosque_Dia/`, `cielos/Sky_Voxel_Noche/` (6 caras Roblox 1024 px + previews).
- `comparacion/` hojas antes/después y hoja de todos los v2.
- `scripts/` generadores (kit.py, assets_v2.py, build_v2.py, scenes_v2.py, make_textures_v2.py, make_skies_v2.py, compare_v2.py).

## Importar en Roblox Studio
Importador 3D: Scale Unit = Stud, World Forward = Front, World Up = Top, sin "Merge Meshes". Pivote en la base (centro). Frente del modelo = cara Front (-Z) en Roblox.
Las partes emisivas (neón) se ven con el color de la paleta; para brillo real añade PointLight/SurfaceLight o un duplicado Neon. Todas las mallas < 4.200 tris (límite Roblox 20k).

## Tris por modelo
| Asset | Categoría | Tris v2 | Tamaño (studs X×Y×Z Blender) | FBX |
|---|---|---|---|---|
| DL_Tile_Straight_8 | Jugabilidad | 1064 | 4.12 × 8.0 × 1.63 | modelos/Jugabilidad/DL_Tile_Straight_8.fbx |
| DL_Tile_Corner | Jugabilidad | 732 | 4.06 × 4.06 × 1.63 | modelos/Jugabilidad/DL_Tile_Corner.fbx |
| DL_Gem | Jugabilidad | 238 | 2.63 × 2.28 × 1.2 | modelos/Jugabilidad/DL_Gem.fbx |
| DL_Crown | Jugabilidad | 2126 | 3.29 × 3.31 × 2.78 | modelos/Jugabilidad/DL_Crown.fbx |
| DL_Gate_Start | Jugabilidad | 1636 | 11.6 × 2.6 × 9.55 | modelos/Jugabilidad/DL_Gate_Start.fbx |
| Templo_Pagoda | Estructuras | 4142 | 13.0 × 14.5 × 16.3 | modelos/Estructuras/Templo_Pagoda.fbx |
| Voxel_Tower | Estructuras | 4152 | 7.0 × 8.4 × 23.33 | modelos/Estructuras/Voxel_Tower.fbx |
| Bosque_Windmill | Estructuras | 2614 | 10.79 × 6.79 × 13.54 | modelos/Estructuras/Bosque_Windmill.fbx |
| Bosque_Wood_Bridge | Estructuras | 3412 | 6.0 × 18.49 × 5.67 | modelos/Estructuras/Bosque_Wood_Bridge.fbx |
| Bosque_Round_Tree | Naturaleza | 952 | 6.93 × 6.34 × 9.28 | modelos/Naturaleza/Bosque_Round_Tree.fbx |
| Invierno_Pine_Snow | Naturaleza | 656 | 6.55 × 6.78 × 9.99 | modelos/Naturaleza/Invierno_Pine_Snow.fbx |
| Comun_Rock | Naturaleza | 652 | 5.8 × 4.98 × 2.55 | modelos/Naturaleza/Comun_Rock.fbx |
| Espacio_Crystals | Naturaleza | 620 | 4.08 × 4.55 × 5.09 | modelos/Naturaleza/Espacio_Crystals.fbx |
| Animal_Whale | Animales | 1300 | 7.54 × 14.78 × 5.53 | modelos/Animales/Animal_Whale.fbx |
| Animal_Deer | Animales | 1358 | 1.93 × 5.51 × 6.41 | modelos/Animales/Animal_Deer.fbx |
| Animal_Fox | Animales | 1338 | 1.39 × 5.81 × 3.1 | modelos/Animales/Animal_Fox.fbx |
| Animal_Bird | Animales | 1374 | 4.14 × 3.08 × 2.85 | modelos/Animales/Animal_Bird.fbx |
| Music_Speaker_Cube | Musica | 1804 | 4.2 × 3.6 × 5.68 | modelos/Musica/Music_Speaker_Cube.fbx |
| Music_EQ_Bars_Row | Musica | 4092 | 10.58 × 2.84 × 5.33 | modelos/Musica/Music_EQ_Bars_Row.fbx |
| Music_Piston | Musica | 2036 | 3.62 × 3.62 × 4.05 | modelos/Musica/Music_Piston.fbx |
| Music_Beat_Pillar | Musica | 1668 | 3.51 × 3.51 × 8.75 | modelos/Musica/Music_Beat_Pillar.fbx |
