## 12. Notas de implementación para Claude

> Todo lo de esta sección está pensado para **no tocar el núcleo** (`Run`, `World`, `Stage`, `LevelData`). La historia vive **al lado** del juego: datos, un par de servicios y escenas.

### 12.1 Qué se entrega y dónde va
| Archivo | Va en | Qué es |
|---|---|---|
| `StoryData.lua` | `ReplicatedStorage.DancingLine.StoryData` | Datos puros + cuentas de progreso (sin Roblox; se prueba con Lune/Luau). |
| `test_story.luau` | `ServerScriptService/Tests/Story.spec.luau` (adaptar al formato `Spec`) | Pruebas: 33 niveles completables, 25 teclas (10 negras), requisitos válidos, desbloqueos y escenas. |
| `HISTORIA_MIXING_LINE.md` / `.pdf` | `dancing-line/assets/grok/historia/` | La biblia. |

**Lo que ya existe y no hay que escribir de nuevo:** golems (`Golem.crear`, `Golem.estatua`, `Golem.dormir`), novia (`PersonajeNovia`), burbujas (`BurbujasDialogo`), cielos (`DomoCielos`), skins (`LineSkins`), minijuegos (`Minigames.GAMES`, `RitmoCore`).

### 12.2 `StoryData`: lo que contiene
```lua
StoryData.ACTOS[1..5]        -- { nombre, sub, cielo, mentor, miedo, forma = "lineal"|"libre", capitulos = {ids}, concertino = id }
StoryData.NIVELES[id]        -- { tipo = "prologo"|"capitulo"|"concertino"|"final"|"bis", n, act, nombre, golem, nota (MIDI),
                             --   tecla = "blanca"|"negra", lugar, cielo, bpm = {lo,hi}, foco, levelId = false, existente,
                             --   audioId = "", requiere = { completa = {ids}, algunos = { n, de = {ids} } },
                             --   recompensa = { notas, estela?, hilo? }, despierta, babble, beats = {5 textos}, mezcla? (Concertinos) }
StoryData.ORDEN              -- los 33 niveles en orden de historia
StoryData.DESBLOQUEOS        -- zonas, cielos y modos con su `cuando` ({ completa = id } | { abierto = id } | { pagina = id } | { final_b = true } | { siempre = true })
StoryData.PAGINAS            -- las 10 Páginas (vía, condición, texto)
StoryData.ESCENAS            -- C00…C20 + FB, con `cuando` y duración
StoryData.DIALOGOS           -- frases cortas por personaje y situación
StoryData.LOGROS / TITULOS   -- para sumar a Achievements.LIST y Titles.LIST
StoryData.CALDERON_ESCALA, ESCENARIO_ESTADO
```
**Funciones puras:** `abierto(id, progreso)`, `estado(id, progreso)` (`bloqueado | abierto | completado | afinado | coronado | maestro`), `teclas(progreso)`, `actosCompletos`, `paginas`, `finalB`, `desbloqueados(progreso)`, `nuevos(antes, despues)`, `escenasPendientes(progreso, seen)`, `siguiente(progreso)`, `stats(progreso)`, `validar()`.

**Cómo conectar `levelId`.** Cada nivel nuevo que se haga en el editor/`Levels/` se enlaza poniendo su id real en `NIVELES[id].levelId`. Ya existen tres: `prologo_tutorial` (Tutorial), `teclas_de_marfil` (`nivel/TeclasDeMarfil.luau`) y `ciudad_de_neon` (`Levels/CiudadDeNeon.luau`). **Ojo:** el Tutorial dura ~128 bpm reales aunque lo anotaba como 100; la biblia usa 128.

**El registro de la historia** (`progreso._story`), que guarda `ProgressService` junto al resto:
```lua
_story = {
  flags = { apertura_vista = true, prologo_visto = true, lucero_muda = true, ... },
  pages = { cartel = true, bota = true, ... },       -- las Páginas halladas
  seen  = { C00 = true, C01 = true, ... },            -- escenas vistas
  counters = { duo = 3, mirror = 1 },                -- niveles completados en Dúo / Espejo
}
```
**Regla:** el servidor decide qué se desbloquea (calcula con `StoryData` desde `done/diamonds/crowns`); el cliente solo muestra. Nada de la historia se confía al cliente.

### 12.3 Cómo se conecta con lo que ya hay
| Sistema | Qué hacer |
|---|---|
| **ProgressService** | Al completar un nivel con `levelId`, calcular `StoryData.nuevos(antes, despues)` y `escenasPendientes`; pagar la recompensa de historia **una sola vez** (60 / 150 / 500 / 200 notas; ver 7.9); guardar `_story`. |
| **Lobby / Decor** | Zonas *blandas*: una **niebla de fieltro** (partículas grises + `Atmosphere` desaturada + música apagada) sobre la zona hasta que se cumpla su `cuando`; **no bloquear** el paso. Zonas *duras* (`Muelle`, `Foso`, `Mirador`, `Cámara del Eco`): se construyen **ocultas** y aparecen al cumplirse. El **Escenario** y el **Calderón** del cielo usan `ESCENARIO_ESTADO` y `CALDERON_ESCALA` por actos completos. |
| **Golems en la plaza** | Cada golem se instancia sobre su tecla del **Gran Teclado**: de **estatua** (`Golem.estatua(m, a, true)`) a **vivo** (`estatua(m, a, false)`, clip `despertar`) al completarse su capítulo. Pisar la tecla toca su nota (`SonidosCore` `ding` + MIDI de `NIVELES[id].nota`). |
| **Minijuegos** | **Sin cambios de economía.** Solo se añade la entrega de **Páginas** (condiciones de 7.7) y líneas nuevas por acto en los NPC (`StoryData.DIALOGOS`). |
| **Pesca / Club de mesa / Eventos de animales** | Enganchar las Páginas 2, 3 y 10 en los eventos que ya existen (`bota`, victoria contra la máquina, logro `guardabosques`). |
| **Achievements / Titles** | Añadir `StoryData.LOGROS` y `TITULOS`; las `stats` salen de `StoryData.stats(progreso)`. |
| **DomoCielos** | Un cielo se puede elegir solo si `desbloqueados[«cielo_<id>»]`. El cielo de un nivel de historia lo pone el propio nivel (`SkyKey`). |
| **LineSkins** | Estelas, Hilos y diseño Sordina como skins de logro (`how = "achievement"`). |
| **Daily** | Vestir el desafío diario como «Pedido de Doña Concha» (solo texto/ícono; no cambia la lógica). |
| **Editor** | Tras el Bis, el botón del editor se presenta como «Partitura en blanco» (solo cambia la etiqueta/arte). |
| **GameCamera / Stage** | Las escenas dentro de un nivel usan `CameraKey/SkyKey`; las escenas del lobby usan una cámara de escena (12.4). |

### 12.4 Lenguaje de cámara de las escenas
**Reglas:** (1) **los cortes caen en el golpe** del compás de la escena; (2) un plano dura **al menos 4 golpes**; (3) **letterbox** 2.35:1 que entra en 0.5 s y sale en 0.5 s; (4) `Fov` entre 35 y 65; (5) **Shake** solo en golpes de Concertino y de «despertar» (0.3 s, suave); (6) la cámara **nunca** atraviesa piezas (raycast y retroceso); (7) siempre hay **saltar** (mantener); (8) en móvil, mismos planos (los textos ya van abajo, los controles táctiles se ocultan).

| Plano | Para qué | dist | alto | Fov | Notas |
|---|---|---|---|---|---|
| **PG** (general) | situar el lugar y el Calderón | 60–90 | 20–30 | 55–65 | casi siempre el primero de una escena |
| **PM** (medio) | personajes hablando | 10–14 | 3.5–5 | 45 | altura de ojos |
| **PP** (primer plano) | un gesto, un objeto, una mano | 4–6 | 3–4 | 35–38 | el plano de «emoción» |
| **CONTRA** (contrapicado) | **Sordina**, golems enormes, el Calderón | 12–16 | 0–1 mirando arriba | 50 | Sordina siempre en contra, con `Roll` ±3° |
| **PICADO** | estatuas dormidas, Teclado, trampillas | 12–16 | 12–16 mirando abajo | 50 | para lo pequeño y frágil |
| **DOLLY** | revelar | de `d1` a `d2` en N golpes | – | – | ease `inout`; N ≥ 8 |
| **ÓRBITA** | el Dúo, la despedida | 10–12 | 4 | 45 | 40–90° en 8–16 golpes |
| **PAN** | seguir un cable, una fila | 40 | 8 | 50 | de ancla a ancla |
| **RESPIRO** | pausa emocional | PM con avance de 1 stud por golpe | | | casi sin movimiento |

**Formato de datos** (para las escenas; las rellena la fase de cámaras):
```lua
{ id = "C03", bpm = 120,
  planos = {
    { t = 0,  dur = 8,  plano = "PG",     sujeto = "Plaza",     fov = 60 },
    { t = 8,  dur = 8,  plano = "PICADO", sujeto = "Teclado",   fov = 50, mov = { dolly = {16, 12} } },
    { t = 16, dur = 4,  plano = "PP",     sujeto = "Tecla1",    fov = 36, shake = 0.3 },
    { t = 20, dur = 8,  plano = "PM",     sujeto = "Compas",    fov = 45 },
  } }
```
`t` y `dur` son en **golpes**. Los `sujeto` son nombres de `Attachments` en una Part `Anclas` de cada escenario (como ya hacen los minijuegos: `PuntoNPC_*`).

### 12.5 Del beat sheet al nivel (`SkyKey`, `CameraKey`, partículas)
Cada nivel trae 5 beats con porcentaje del recorrido (`beats[1..5]` = 0–10 / 10–40 / 40–60 / 60–90 / 90–100 %). Claude los traduce así:
- **0–10 %:** `SkyKey` inicial **desaturado** (gris fieltro) y cámara estándar.
- **10–40 %:** cada giro acertado `Tint`/`Fade` **devuelve color** al paisaje cercano (atributos de `Stage`: `Tint`, `Area`, `Spread`).
- **40–60 %:** la **pausa**: cámara más alta (`CameraKey` con `Offset` y `Fov` mayor), `Blend` 2–2.5 s, y la corona del medio.
- **60–90 %:** el **clímax**: `Blend` rápido (0.5–0.8 s), `Shake` suave en los golpes fuertes, partículas (`Emit`) de su bioma.
- **90–100 %:** **despertar**: el golem aparece en la meta; al tocarla se dispara la escena C04.
Regla del repo que se mantiene: **el obstáculo avisa, no sorprende; un truco nuevo por nivel, presentado 3–4 golpes antes** (ver el escaneo de «Teclas de Marfil»).

### 12.6 El marco gris (el silencio en los niveles)
Cuando se falla mucho, un **marco de fieltro gris** se cierra suave en los bordes de la pantalla (opacidad 0 → 25 % máx. en 6 s) y la música baja 3 dB; al acertar, se abre. Es **solo una pista visual**: no quita vidas ni cambia la jugabilidad, y se apaga en **Ajustes → Accesibilidad**. En el nivel final, el marco es el *Calderón*.

### 12.7 Pruebas (que ya pasan)
`lune run tools/test` debería cargar `Story.spec` (adaptación de `test_story.luau`). Lo que verifica: los 33 niveles se pueden completar en orden; ningún requisito apunta a un nivel inexistente; hay 25 golems únicos, 25 notas MIDI 48–72, 10 teclas negras; Actos II/III/V abren cuatro y el quinto pide tres; los desbloqueos se calculan bien antes y después; y el Final B exige las 10 Páginas.

### 12.8 Lo que NO se debe hacer
- **Nada aleatorio** en los niveles ni en las escenas (regla del dueño).
- **Ningún texto largo.** Si una escena necesita más de 2 burbujas, se rehace con imagen.
- **No bloquear** lo que el jugador ya tenía (modos, minijuegos, mesa, editor, zonas actuales).
- **No cobrar** por la historia. Los cosméticos son por logro.
- **No poner voz** a los golems ni a Sordina: balbuceo y soplo, respectivamente.

### 12.9 Lo que hay que confirmar con Claude (no lo vi en el código)
1. **Modo Espejo** y **Dúo de pareja**: cómo funcionan hoy y si se pueden presentar así (7.6).
2. **Zona subterránea (Galería de juegos)**: dónde cuelga la entrada actual y si la trampilla del Escenario encaja (7.5).
3. **Ids reales** de los niveles (`levelId`) y del Tutorial en `ProgressService`.
4. **Economía** de las notas de historia (7.9): si caben dentro del flujo actual.
5. **Torre del Ritmo**: dónde colgar el cartel de la Página 1 y el Mirador.
