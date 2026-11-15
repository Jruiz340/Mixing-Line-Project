# Encargo para Grok: lo que falta por rediseñar en la interfaz

(15/11/2026) El dueño: "Grok hace un salto gigantesco y mejora todos
nuestros diseños; analiza lo que se puede mejorar siendo franco y lo que
está demasiado mal, para que Grok se encargue del apartado artístico".

Este archivo tiene dos partes:
1. **El análisis franco** (para el dueño): qué pantallas están bien, cuáles
   flojean y cuáles están mal, en orden de prioridad.
2. **Los encargos para Grok**: uno por pantalla, listos para pegar.

---

## 1. El análisis, siendo franco

Con los tres paquetes de Grok (ui-juego v1, Ofertas v2, Premium y HUD v3)
hay un listón nuevo: **escenario ilustrado** (objetos renderizados, foco,
madera, cera, etiquetas colgantes, un solo botón dorado). Todo lo que no
está a ese nivel ahora se nota mucho más. Por orden:

### Ya están al nivel (no tocar)
- HUD de la plaza (v3), Cofre y pantalla de Ofertas (v2), Tienda Premium
  (v3), tienda de cabaña (del dueño), puesto de corazones (ui-juego).
- Los **menús v3** (Niveles, Récords, Comunidad, Editor, Perfil) ya están
  diseñados por Grok: solo falta que yo los monte. No hace falta pedir más.

### Demasiado mal (lo primero para Grok)
1. **El final de un nivel (resultados) y la pausa.** Es lo que más se ve
   después de JUGAR y es lo más pobre: textos blancos con borde fino sobre
   el mundo oscurecido, botones de contorno. Se pidió "como el original" en
   noviembre, pero al lado del HUD nuevo parece otro juego. Necesita
   coronas y diamantes de verdad (arte), el porcentaje con presencia, el
   récord, "¡Nuevo récord!", y los botones (Reintentar, Continuar con
   corazón, Siguiente, Menú) con el lenguaje de madera y cera.
   (`PlayScreens.luau`, pausa en `LineClient`)
2. **La celebración de premios y logros.** Tarjeta pastel de antes
   (`LobbyGames.celebrate`) y la pastilla amarilla de logro desbloqueado
   (`home.achievementToast`). Son el "momento de recompensa" del juego y
   hoy son lo más infantil que queda. Deberían parecerse a la revelación de
   compra de la Premium v3 (foco, objeto, cinta "¡ES TUYO!").
3. **Los minijuegos del lobby** (Simón, baldosas, laberinto, pesca) y su
   tarjeta "Cómo se juega": pastillas pastel de colores. Chocan con todo lo
   demás. (`LobbyMinigames.luau`, `LobbyGames.luau`)
4. **El menú de los animales** (Acariciar, Dar de comer, Montar…): una
   columna de pastillas pastel. Se usa mucho. (`AnimalTasksClient.luau`)
5. **El desafío diario** (panel liso con texto) y **el cofre diario**
   (solo un mensaje). Son el gancho para volver cada día y no tienen arte
   propio. (`lobbyUI.openDaily` en `LineClient`)

### Flojo (después)
6. **La pantalla de carga** (`ReplicatedFirst/Loading.client.luau`): cielo
   negro, montañas de bloques y la línea. Funciona, pero es lo primero que
   se ve y no tiene el nivel del resto (sin logo trabajado ni escena).
7. **Los diálogos del prólogo y de la historia** (`StoryClient.luau`):
   bocadillos y subtítulos sencillos. La historia ya está aprobada; su
   "caja de diálogo" (retrato del personaje, nombre, texto) merece el mismo
   cariño.
8. **Los juegos de mesa** (`BoardGamesUI.luau`): tableros y fichas planas.
   Ya había un encargo (`ENCARGO_GROK.md`) que nunca se hizo.
9. **El aviso de Pista cerrada y el Pentagrama** en la pantalla de niveles
   (fichas pequeñas con candado). Si el Niveles v3 de Grok no lo cubre,
   hace falta su versión.
10. **Los títulos sobre la cabeza** (`TitleTags`): texto con degradado
    sobre el personaje. Podrían ser una cinta o placa pequeña.
11. **Los iconos**: conviven dos juegos (la hoja de 93 pegatinas pastel de
    `Icons.luau` y los iconos de línea de ui-juego). Lo correcto es uno
    solo: que Grok complete el juego de línea con lo que falte (animales,
    minijuegos, logros) y retirar las pegatinas.

### Para más adelante (no urge)
12. **El editor de niveles** por dentro (barras, paletas, línea de
    tiempo): es una herramienta y funciona, pero tiene aspecto de programa.
    Es enorme; mejor cuando lo demás esté hecho.
13. **La Academia del Editor** (Profe Noob): sus dibujos de pasos son
    simples.
14. **Panel de revisión del dueño** (`ReviewPanel`) y **calibrar ritmo**
    (`Calibrate`): solo los usa poca gente.
15. **Las letras 3D del mundo** (carteles de edificios): están bien; solo
    si sobra tiempo.

---

## 2. Cómo pedírselo a Grok

### Bloque 0 (pegar primero, una vez)

```
You are the UI art director for "Mixing Line", a Roblox rhythm game. You
already designed for us: the Offers v2 screen (the "rhythm chest"), the
Premium Shop v3 (illustrated shop window) and the UI v3 (HUD and menus as
an illustrated stage). KEEP EXACTLY THAT SAME VISUAL LANGUAGE: dark warm
wood, brass/gold, red wax seals, hanging parchment tags, green/purple
ribbons, spotlight with slow rays, Blender-rendered objects, ONE gold
button per screen, nothing that looks like a form or a flat list.

Deliver each screen the same way as before:
- mockups at 1920x1080 (and one phone test at 2376x1080),
- ui_png/ pieces with a ui_png_index.json (ScaleType, SliceCenter, pad),
- arte/ renders with transparent background,
- a Config .lua with every element as { t, p, r = {x,y,w,h}, id, anim }
  exported from the SAME numbers that draw the mockups (like
  UIJuegoV3Config / TiendaPremiumV3Config), plus a short design .md.
Rules: real data only (no fake prices, no fake timers, no fake
discounts), Robux shown with the glyph utf8.char(0xE002), fonts
FredokaOne (titles) and BuilderSans (text), all ages, no "BUY NOW".
Reuse the pieces you already made (same file names) when they fit.
```

### Los encargos (uno por mensaje, en este orden)

**A. Final del nivel y pausa** — `resultados-v4`
```
Design the END OF LEVEL screen and the PAUSE screen. End of level shows
over the level (blurred): level name, the % reached with a progress bar
(100 % = completed), the 3 crowns collected (lit or empty), diamonds
x/10, accuracy in ms, "New record!" when it applies, the notes earned
this run, and the buttons: Retry, Continue with a heart (only if the
player died and has a checkpoint; shows the heart cost), Next level and
Menu. Variants: completed / died / perfect (all collected). Pause shows
Resume (the gold button), Restart, Guide on/off, Music volume and Exit.
```

**B. Celebraciones** — `celebraciones-v4`
```
Design the REWARD moments: achievement unlocked (small banner at the top
that slides in and leaves), and the reward card (big, centered) for:
daily chest opened (streak day N), daily challenge completed, minigame
won, title unlocked, new line/skin unlocked. Same style as the Premium v3
purchase reveal (spotlight, object, "¡ES TUYO!" ribbon) but lighter and
faster (2-3 seconds, tap to close).
```

**C. Minijuegos** — `minijuegos-v4`
```
Design the lobby minigames UI: the "How to play" card with Start, the
3-2-1 countdown, the in-game top bar (score, time, lives) and the
win/lose card, for 4 games: Simon (memory of colored pads), Tiles (step
on the lit tiles), Maze (find the exit before time ends) and Fishing
(cast, wait, reel with a tension bar). Keep the pads/tiles readable for
color-blind players (shape + color).
```

**D. Menú de los animales** — `animales-menu-v4`
```
Design the radial or vertical menu that appears next to an animal when
the player talks to it: the animal's name and portrait, and its actions
(Pet, Feed, Brush, Milk, Shear, Fetch, Ride) with their own small object
art, plus a special event action. Max 6 actions. Must be usable with a
thumb on a phone.
```

**E. Desafío y cofre diario** — `diario-v4`
```
Design the DAILY screen: today's challenge (level, rule, reward, your
best today, top 5 of today) and the daily chest with its 7-day streak
calendar (day 7 = big reward with 3 hearts). Real countdown to the next
day. One gold button: Play the challenge (or Open the chest if ready).
```

**F. Pantalla de carga** — `carga-v4`
```
Design the LOADING screen and the game logo "MIXING LINE": an
illustrated night scene of the camp with the glowing line drawing a
zigzag, a progress bar in the same wood/brass style and the ENTER
button. Also a small square logo for the game icon.
```

**G. Diálogos de la historia** — `dialogos-v4`
```
Design the story DIALOGUE BOX: character portrait (Coda the conductor,
Lira, the Line), name plate, text area with typewriter text, "next"
indicator, and a cinematic subtitle style (letterbox bars). Plus a
"chapter title" card.
```

**H. Juegos de mesa** — ver `ENCARGO_GROK.md` (ajedrez, damas…): pedirlo
con el Bloque 0 de arriba para que salga en este estilo nuevo.

**I. Iconos de línea que faltan** — `iconos-v4`
```
Complete the white line-icon set (same stroke and grid as ic_*.png you
made): animals (horse, cow, sheep, chicken, fish), minigames (simon,
tiles, maze, fishing rod), daily (calendar, chest streak), achievements,
heart, guide, calibrate, dark mode, story, share code, import, review,
submit, official, trash, lock, settings. 128x128 PNG, white on
transparent.
```

---

## 3. Qué hago yo cuando Grok lo entregue

Como con las Ofertas, la Premium v3 y el HUD v3: subo las piezas, monto
sus maquetas con su Kit3 y **las conecto a lo que ya funciona** (datos de
verdad, mismos botones y reglas), escondiendo lo viejo. Lo que su diseño
traiga de ejemplo y no exista de verdad, se queda de escaparate ("Pronto")
o se adapta, nunca se inventa.
