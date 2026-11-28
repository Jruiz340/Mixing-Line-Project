## 13. Plan de producción por fases

Juan pidió **todo**: claves de cámara, animaciones, escenarios… Esto es el reparto en **fases**, cada una pensada para **caber en una sola ejecución** (corta, con guardado a disco continuo), con su entrega en un zip **por debajo de 18 MB**. Se hacen **en orden**; cada fase termina con `LISTO_fase_N.txt` y deja a la siguiente todo lo que necesita en `historia/`.

**Estado:** la **Fase 1** (esta biblia + `StoryData.lua` + mapas) está **hecha**. Las demás están por hacer. Los **dos pipelines de arte** ya existen y se reutilizan: el de personajes vóxel (`minijuegos-ritmo/*/_gen`: `personajes.py`, `clips_personajes.py`, `render_personajes.py`, `lua_datos.py`) y el de golems/zonas (`golems/_gen`, `render_zona.py`).

| Fase | Contenido | Entrega (zips < 18 MB) | Depende de |
|---|---|---|---|
| **1 · Biblia** *(hecha)* | Biblia `.md` + `.pdf`, `StoryData.lua` con pruebas, mapa del mundo, mapa de desbloqueos, hoja de golems y de personajes | `historia-biblia-v1.zip` | — |
| **2 · Personajes A: la sombra** | **Don Sordina**, los 3 **Mudos**, **Madama Batuta**: modelo vóxel (Parts), `PersonajesDataHistoria.lua`, 3 vistas y retrato, renders en escena | `personajes-sombra.zip`, `…-renders.zip` | 1 |
| **3 · Personajes B: los mentores** | **Doña Concha** (+ la concha), **Doña Tarabita**, **Capitana Diapasón**, **Maruja Cantera**, **Aníbal Barlovento**: modelos, datos Lua, vistas, renders; **Pinta** (voz) y **Lucero** (variantes de historia) | `personajes-mentores.zip`, `…-renders.zip` | 1 |
| **4 · Animaciones A** | Clips de Sordina, Mudos y Batuta (los 30 estándar + los de historia: `deslizar`, `shhh`, `apagar`, `escuchar`, `caer_la_capa`, `sentarse_en_la_butaca`, `llorar_pausa`, `marcar_compas`, `abrir_mangas`, `dar_la_entrada`, `silencio_de_corchea`…) y módulos `Clips/*.lua` | `animaciones-sombra.zip` | 2 |
| **5 · Animaciones B** | Clips de los 5 mentores (`soplar_texto`, `lampara`, `girar_manivela`, `golpear_diapason`, `tocar_roca`, `bufanda_al_viento`, `soltar`…), clips de Lucero y Pinta para historia, **clips de despertar de los 25 golems** si falta alguno, y un `GolemHistoria.lua` (`despertar`, `estatua`) | `animaciones-mentores.zip` | 3 |
| **6 · Escenarios del lobby 1** | **Gran Teclado** (25 teclas + pedestales + sellos de lacre), **Escenario en 5 estados** con la **concha** de Doña Concha, **niebla de fieltro** (zonas blandas), **Calderón en el cielo** (5 tamaños) | `lobby-teclado-escenario.zip` + renders | 1 |
| **7 · Escenarios del lobby 2** | **Muelle de la Capitana** + barca *La Corchea*, **Mirador del Calderón** (cima de la Torre) + Faro, **entrada al Foso** y trampilla, **Cámara del Eco**, props del Foso (15 faroles, mural), **Libreto** 3D | `lobby-zonas-nuevas.zip` + renders | 1 |
| **8 · Cámaras A: Actos I y II** | `EscenasData.lua` (formato de 12.4) con **keyframes por golpe** de **C00–C09** + plantilla de **despertar** (25 variantes por datos) + `EscenaRunner` puro (probado en Lune) + previsualizaciones (tiras de cuadros clave) | `escenas-a.zip` | 1, 4–7 en parte |
| **9 · Cámaras B: Actos III–V y finales** | Keyframes de **C10–C20 + Final B**, la secuencia de murales (6 piedras), la escena del silencio de 4 s | `escenas-b.zip` | 8 |
| **10 · Escenografía de niveles I–II** | Para cada capítulo del Acto I y II (+ Concertinos): **decorado en formato `LevelData`** (objetos con `Stage`: `rise`, `appear`, `Tint`…) ligado a su beat sheet; renders de comprobación | `escenografia-acto1.zip`, `…-acto2.zip` | 1 |
| **11 · Escenografía de niveles III–V** | Igual para III, IV y V + **La Última Nota** + Bis | `escenografia-acto3.zip` … `-acto5.zip` | 10 |
| **12 · Sonido de historia** | Voces de los nuevos (soplo de Sordina, susurro de Concha, polea, anillos del diapasón, toques de Cantera, viento), las **25 notas del Gran Teclado**, **leitmotivs** (tema de Lucero, de Sordina, del Calderón) y bucles de ambiente por acto (OGG sintetizados, ids vacíos) | `sonidos-historia.zip` | 2–3 |
| **13 · VFX y UI de historia** | VFX (`FieltroGris`, `Calderon`, `Despertar`, `Hilo`, `Estela×25`, `Sello×3`), **UI** del Libreto, selector de actos/capítulos, tarjeta de capítulo, burbuja gris de Sordina, marco gris (PNG, sin texto, formato v5) | `ui-historia.zip`, `vfx-historia.zip` | 1 |
| **14 · Arte clave y cierre** | Key art de 10 momentos (renders), miniaturas y banner, `IMPLEMENTACION_HISTORIA.md` final con la integración paso a paso y el `LISTO.txt` general | `arte-clave.zip`, `historia-final.zip` | 2–13 |

**Orden recomendado si hay poco tiempo:** 1 (hecha) → **2 y 3** (los personajes: son lo que Juan quiere ver) → **6** (el Gran Teclado, que da sentido a todo en el lobby) → **8–9** (las escenas) → el resto. Las fases 4, 5, 12 y 13 se pueden alternar.

### 13.1 Lo que lleva «un personaje completamente construido»
Cada uno de los 7 nuevos (más los Mudos) saldrá con, igual que los 12 personajes de los minijuegos:
1. **Modelo** vóxel de Parts (100–130 piezas, rig `Raiz → body → head/armL/armR/legL/legR` + grupos extra) y su `.json/.txt`.
2. **Módulo Lua de datos** (`PersonajesDataHistoria.lua`) y `Personajes<Nombre>.lua` con `crear(cf, padre, gestor)`.
3. **Clips**: los **30 estándar** (compatibles con `AnimalAnimator`) + los **de historia** (arriba) + 5 alias.
4. **Diálogos** (`DialogosHistoria.lua`, de `StoryData.DIALOGOS`) con anclas de burbuja.
5. **Renders**: héroe, 3 vistas, silueta en negro y una imagen en su escena.
6. **Prueba**: carga con `luau`, todas las pistas usan grupos existentes.

### 13.2 Cuánto pesa cada cosa (para las zips)
Los modelos Lua pesan unos 150–300 KB; los clips, 25–40 KB por personaje; los renders JPG de 1920×1080, unos 250 KB cada uno; las zips de escenografía y de sonido son las únicas que se acercan al límite: se parten por acto si hace falta.
