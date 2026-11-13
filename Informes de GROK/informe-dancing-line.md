# Dancing Line — Informe de investigación enfocado 100% en NIVELES

> Documento preparado para Juan Ruiz, para que otra IA (Claude) aprenda a diseñar niveles al estilo *Dancing Line*. Idioma: español (es-CO). Fecha de compilación: 4 de noviembre de 2026 (hora de Colombia).
> **Regla de oro del informe:** solo se incluye lo que las fuentes citadas afirman. Lo que es inferencia mía está marcado como **[Inferencia]**; lo dudoso o contradictorio está marcado como **[Incierto]**. Las imágenes están en `images/` (rutas relativas).

## 0. Cómo usar este informe (instrucciones para Claude)

1. Lee primero la sección **12 (Guía de diseño / checklist)**: resume reglas y patrones accionables.
2. Usa la sección **4 (tabla de niveles)** y las **fichas por nivel (sección 5)** como "banco de ejemplos": cada ficha trae canción, BPM, duración, coronas, gimmicks, trampas y un enlace al video de gameplay completo.
3. Las imágenes (`images/montages/*.jpg` = 3 fotogramas por nivel al 25/50/75% del video; `images/wiki/*` = iconos y capturas de la wiki; `images/frames_crop/*` = fotogramas individuales recortados en vertical) sirven para calibrar el *look* visual: low-poly, colores planos, cámara y composición.
4. Para estudiar la sincronía música↔nivel, ve el video de cada nivel (sección 11) y compara con la ficha.
5. Para **crear** un nivel: usa la **sección 15** (plantilla canción → recorrido, con YAML y ejemplo trabajado), la **sección 16** (dos niveles analizados por secciones con tiempos derivados: *The Winter* y *The Chaos*) y la **sección 17** (fuentes de música libre verificadas y nota de derechos de autor).

**Resumen en una frase:** *Dancing Line* es un juego de ritmo "de un toque": una línea avanza sola y cada toque la gira bruscamente entre dos direcciones; el nivel es un recorrido 3D low-poly cuyos giros, ambiente y cámara están coreografiados con la música; cualquier choque o caída reinicia desde la última corona.

### Cifras del informe

- Niveles de la lista principal de la wiki cubiertos con ficha: **65** (incluye niveles eliminados y *The Mystery*). Más: el tutorial *The First*, el nivel exclusivo de WeChat *Secrets of the Night Clan*, los 7 niveles de *Through The Fog!* (juego precursor) y ~25 niveles fan-made/cancelados/perdidos mencionados en la sección 10 y apéndices.
- Imágenes en el paquete: **808** archivos en `images/` (75 montajes de 3 fotogramas, 225 fotogramas completos + 225 recortados, 75 miniaturas, 208 imágenes de la wiki); 206 están incrustadas en las fichas de este documento.
- Estadísticas derivadas de la tabla (n por métrica): BPM mediano **120** (n=49; rango 52–190); duración mediana **2:03** (n=64; rango 1:18–3:22); posición mediana de las 3 coronas **26% / 58% / 92%** (n=63).

---

## 1. Fuentes y fiabilidad

- **Wiki de Fandom** (la fuente principal; comunitaria): https://dancingline.fandom.com/ — la lista de niveles https://dancingline.fandom.com/wiki/Level (alias `Levels`) y una página por nivel (`https://dancingline.fandom.com/wiki/<Nombre_del_nivel>`). Se obtuvo vía su API pública de MediaWiki (`api.php`), porque las páginas HTML devuelven 403 a clientes automatizados.
- **Página de la edición Steam** (logros con % de jugadores que lograron "Perfect"): https://dancingline.fandom.com/wiki/Dancing_Line_Steam_Edition ; tienda: https://store.steampowered.com/app/4395300/Dancing_Line/ ; SteamDB: https://steamdb.info/app/4395300/
- **App Store** (descripción oficial): https://apps.apple.com/us/app/dancing-line-music-game/id1177953618
- **TV Tropes** (resumen de niveles y huevos de pascua): https://tvtropes.org/pmwiki/pmwiki.php/VideoGame/DancingLine
- **Análisis de diseño (Zhihu)**: https://www.zhihu.com/en/answer/297100690 ; **reseña de prensa (Reading Eagle, 2017)**: https://www.readingeagle.com/2017/08/29/graphics-and-music-morph-into-tricky-dancing-line/ ; reseña Steam: https://www.noobfeed.com/reviews/dancing-line-review ; reseñas de jugadores: https://steamcommunity.com/app/4395300/reviews/?browsefilter=toprated
- **Herramientas fan-made** (GitHub): https://github.com/Rhitomaic/DancingLineFanmadeTemplate , https://github.com/LAM0578/Dancing-Line-Fanmade-Template , https://github.com/peifengfu/DLFM-Template , https://github.com/dogdie233/DancingLineFMSample , https://github.com/meny2333/godot-line (GodotLine, vía https://store.godotengine.org/asset/meny/godotline/). Tutorial: https://blog.csdn.net/weixin_39986178/article/details/113518209 ; artículo general de sincronía en Unity: https://www.gamedeveloper.com/audio/coding-to-the-beat---under-the-hood-of-a-rhythm-game-in-unity

**Advertencias de fiabilidad [Incierto]:**

- La dificultad en estrellas (0.5★–6★) es **no oficial**: la acuerdan usuarios de la wiki (la propia wiki lo dice en https://dancingline.fandom.com/wiki/Levels y en la página *Stars (Difficulty)*). El juego no muestra dificultad real.
- Varias páginas de la wiki parecen haber sido ampliadas con texto genérico (por ejemplo, partes de las secciones de *Gem*, *Diamond* y consejos muy generales como "usa sensibilidad media"). Las usé solo cuando coinciden con otras fuentes o con hechos concretos (porcentajes, conteos).
- Hay contradicciones entre páginas (fechas de lanzamiento, compositor de *The Piano*, número de caídas de *The Mountains*, BPM de *The Earth (Color Remix)*). Se anotan donde aparecen; para fechas usé la tabla de la página *Levels*.
- Las posiciones de coronas (%) vienen del infobox de cada página y a veces cambiaron entre versiones del juego.

---

## 2. Contexto del juego (qué es y cómo evolucionó)

- *Dancing Line* (DL) es un juego de ritmo/acción co-desarrollado por **Cheetah Mobile** y **BoomBit**, lanzado el **12 de diciembre de 2016** en iOS y Android; llegó a **Steam (PC) el 31 de mayo de 2026** (página *Dancing Line* de la wiki; tienda Steam). Desarrollador en Steam: Somnartis / Cheetah Technology Corporation Limited; precio US$9.99; 92% de 1.714 reseñas positivas (Steam, consultado en esta investigación).
- **Origen:** nació como continuación de *Through The Fog!* de BoomBit (julio 2016), un juego donde también se guía una línea entre obstáculos, pero **sin necesidad de tapear al ritmo** (se seguían "Energy Cubes"). DL se centró en la entrada rítmica y limitó los coleccionables a 10 gemas y 3 coronas por nivel (TV Tropes; wiki *Through The Fog!*). Un análisis de Zhihu comenta que los niveles de *Through The Fog!* eran más libres pero menos jugables: más libertad no implica más diversión.
- **Descripción oficial (App Store):** "Guía una Línea cada vez más larga a través de múltiples entornos, escuchando atentamente la música. Toca la pantalla para hacer un giro brusco, evitando obstáculos y reaccionando al mundo que cambia ante tus ojos." Características: música original, múltiples niveles de dificultad creciente con sus propias historias, modo de práctica con un solo dedo, "la música es la clave que te guía".
- **Hitos:** niveles iniciales (Winter, Desert, Storm, Dec 2016) usaban música de librería con licencia; desde *The Piano* (Ene 2017) hay música original de Łukasz Michalski y otros compositores; remixes (desde 2017); niveles con letra (*All About Us*, 2017); niveles de festividades; niveles con música licenciada (Alan Walker, *Despacito*; luego retirados); niveles fan-made oficiales (*The End*, 2019; *The Space*, 2024); fin de actualizaciones (2020) y regreso (nov 2023 con *The Journey*; última actualización mayo 2024); Steam 2026 con *The Mystery* (wiki: *Dancing Line end-of-life*, *Levels*).
- **Edición Steam:** es un port de **Dancing Line Community Edition (DLCE)**, con UI nueva para horizontal; muestra más campo visual (widescreen) y revela detalles fuera de cámara; 67 logros; 50+ niveles según la tienda. Reseñas: muy positivas pero critican huecos visuales en widescreen y falta de guías en algunos niveles (Steam/weloveit/NoobFeed).

---

## 3. Mecánicas núcleo (todo lo que define un nivel)

### 3.1 Control y movimiento de la línea

- **Un toque = un giro.** Tocar la pantalla hace un giro brusco; la línea avanza sola (App Store). Las plantillas fan-made lo describen como "auto-move: tap/click para alternar entre dos direcciones" (GodotLine). **[Inferencia]** En la práctica los giros son de 90° alternando entre dos ejes (izquierda/derecha de la pantalla), lo que produce el característico zigzag; la wiki también documenta los *U-turn* como evento especial.
- **La línea deja rastro** y es "una línea cada vez más larga" (App Store). El camino por delante lo define el nivel; el rastro es lo que el jugador ve atrás.
- **Habilidades de la línea y su debut** (wiki, página *Line*):
  - *Caer* (falling): de una plataforma a otra; **durante la caída no se puede tapear**. Debut: The Storm / The Desert / The Chaos.
  - *Cambiar de color*: según el ritmo/ambiente (claro/oscuro). Debut: The Desert.
  - *Saltar* (jumping): sube a una plataforma más alta; puede activarse con balancín, bloque brillante o de forma natural. Debut: The Cathedral (una roca cae sobre una tabla y catapulta al cubo).
  - *Cambiar de velocidad*: no oficial en The Christmas Eve (trineo), oficial en The End.
  - *Teletransportarse*: debut oficial según la página *Line*: The Exodus; sin embargo la propia wiki cuenta como teletransportes con apagón a The Desert (primer blackout), The Sailor's Tale, The Christmas Eve y The West, y a The Football como "primer teletransporte real" **[Incierto: la wiki usa criterios distintos]**.
  - *U-turn* (la línea regresa): sutil en All About Us (dentro de la caja), oficial en The Maze (42 U-turns).
- **Fallar:** chocar con un obstáculo o caerse fuera del camino reinicia desde el último checkpoint (Zhihu lo llama "muerte de un solo golpe"). No hay vidas: hay revivir con coronas/corazones (ver 3.4).
- **Velocidad constante por nivel:** la mayoría de niveles mantiene velocidad fija; se citan excepciones (Christmas Eve trineo, The End +velocidad 40–70%, Winter House Remix = la más rápida sin contar el trineo). **[Incierto]** No encontré valores numéricos de velocidad (unidades/segundo) en ninguna fuente.

### 3.2 Cámara

- Por defecto sigue a la línea desde un ángulo alto; **la cámara es parte de la dificultad y del espectáculo**. Casos documentados (wiki):
  - **The Chinese Garden:** primer nivel con cámara **independiente de la posición del jugador**: se mece suavemente y sigue el camino que la línea tomará; ángulo inclinado/bajo al inicio.
  - **The Football:** primera cámara que no sigue al jugador; sección con TV (vista plana) a 55–80%. **The Halloween Puzzle:** primer nivel con "vistas planas".
  - **The Taurus:** primera cámara extremadamente inclinada e invertida; la 3ª corona se recoge sin verla.
  - **The Savanna:** zoom in/out. **The Earth:** la cámara se inclina para simular un globo girando. **The Basketball:** inclinaciones y zooms extremos. **The Legend of Assassin / The Cathedral (Rock Remix) / The End:** cámara temblorosa/giratoria. **The Maze / All About Us:** cámara que gira.
  - **The Racing:** "cámara incómoda"; escenas donde incluso morir muestra ángulos únicos.
- **Consejo recurrente de la wiki:** "ignora la cámara, mira el camino y escucha la música".

### 3.3 Gemas / diamantes

- **10 gemas por nivel** (TV Tropes; wiki *Special Crowns*; tabla "Notes for gems" en cada nivel con rangos 1–3, 4–6, 7–10). **Terminología:** en el juego, lo que se recoge dentro del nivel son *diamonds* (wiki) o *gems* (TV Tropes y jugadores); la **moneda** se llama *Gems* (antes *Stars*). Aquí uso **gemas = coleccionables dentro del nivel** y **gemas-moneda** cuando hablo de la tienda.
- Se recogen al tocarlas con la línea; la zona de recolección es algo mayor que el modelo 3D (wiki *Diamond*, **[Incierto]** por calidad de esa página). En calidad < Ultra no se rompen en fragmentos.
- **Diseño típico:** las gemas **tienden a estar sobre desvíos más estrechos o fuera del patrón obvio de la melodía**; la wiki califica la dificultad de ir por gemas por tramos (p. ej. The Cathedral: gemas 1–3 = 2.5★, 4–6 = 4★, 7–10 = 5★; The Piano: 0.5★/1★/1.5★; The Plains: 1★/2★/3★). Es decir: **la dificultad de las gemas escala dentro del nivel y suele ser mayor que la del camino principal.**
- **Gemas especiales/difíciles:** The Mountains 8ª gema (el águila la roba si tocas los pajaritos), The Chinese Garden 8ª (engranajes, 4 taps al ritmo), The Wizard of Oz 5ª (tap a la lata y luego al Hombre de Hojalata), The Spring Festival (gema secreta pateando un balón ~62%), The Space 8ª (esperar cambio de cámara). **Gemas móviles:** The Basketball (~41%) y The Romance (~47%).
- **Gemas falsas/trampa:** The Indian Journey (gema roja falsa en la cueva), The Hollowness (fan-made, secuencia de gemas falsas), The Plains (puente falso que parece camino a gema).
- **Gemas especiales (púrpura, triángulos):** introducidas el 20-dic-2017 con The Christmas Eve; llenan una barra para desbloquear regalos (wiki *Special Diamonds*).

### 3.4 Coronas, checkpoints y revivir

- **3 coronas por nivel** (wiki *Crowns*). Están en puntos fijos del camino, cada una con un contorno hueco de corona dibujado en el escenario; **las dos primeras suelen estar a mitad del nivel y la tercera a veces justo antes de la Pirámide final**.
- Se recoge una corona **pasando cerca** (con o sin contacto): desaparece y el contorno se llena de amarillo. **Se usa** al revivir en ese checkpoint (la corona pierde el color). **Revivir varias veces en el mismo checkpoint cuesta solo una corona**; revivir en checkpoints sin corona no gasta ninguna.
- Al completar, las coronas **no usadas** se dan como recompensa (1–3 coronas; "pase perfecto" = 3 *Special Crowns* con borde naranja) y se muestran en podios hexagonales en la selección de nivel.
- **Corazones (heart checkpoints):** minicheckpoints con forma de corazón en cajas de vidrio, introducidos con *The End*; no cuentan como recompensa pero a veces cuentan para la "Crown Box".
- **Posición de coronas — estadística derivada** (n=63 niveles con 3 coronas documentadas): mediana **26% / 58% / 92%**; media 27% / 58% / 89%. Extremos: primera corona muy temprana en *The Samurai* (7%) y *The Video Game* (8%); coronas 1 y 2 muy juntas en *The Racing* (39%/45%) y, en versiones antiguas, en *The Spring*. **[Inferencia]** Las coronas se colocan *antes* de los tramos más difíciles (p. ej. The Faded: 18/45/81% con tramos largos entre ellas; The Basketball 26/48/84%).
- **Pirámide final (Concluding Pyramid):** la "meta"; introducida en *Through The Fog!*. 12 niveles no la tienen (The Football, The Faded Original, The Legend of Assassin, The Christmas Party, The Spring Festival, The Alley, The Easter, The Basketball, The War, The Amusement Park, The Indian Journey, The Samurai). Hay **pirámides falsas** (The Desert, The Third Anniversary) y de colores (Mountains = marrón/blanco como montaña; Reggae = tricolor; Racing = a cuadros).
- **Truco documentado:** estrellarse junto a una corona al final puede usarse como checkpoint, pero causa glitches.

### 3.5 Porcentaje y marcadores

- Cada nivel muestra **marcadores 10%–90%** integrados en el escenario (nunca flotan como HUD): sobre el camino, sobre objetos animados (tecla de piano, árbol), en el aire, ocultos o incluso mal ubicados (The Faded Original, The Video Game). **El 100% solo existe en The Crystal y The Mystery** (wiki *Percentage Markers*). Fuente tipográfica estándar: Caviar Dreams (The Crystal usa otra).
- **[Inferencia de diseño]** Los marcadores son parte del arte del nivel: se integran en el set piece correspondiente en vez de superponerse.

### 3.6 Progresión, puntuación y economía (contexto)

- **Sin puntaje numérico por nivel:** el "marcador" es el **% de avance**, las **gemas (0–10)** y las **coronas restantes (0–3)**. "Perfect" = 10 gemas + 3 coronas (sin revivir) → 3 *Special Crowns* (wiki).
- **Dificultad por estrellas (no oficial):** 0.5★ a 6★ de la wiki; el orden en el juego lo fija el publisher de fácil a difícil, pero con reorganizaciones (p. ej. The Autumn, The Winter House Remix, The Faded se movieron junto a los más difíciles tras actualizaciones).
- **Daily Free Level:** cada día un nivel gratis; pasarlo perfecto lo desbloquea. Ciclo de 26 niveles (The Mountains, The Crystal, The Autumn, The Earth, The Savanna, The Cathedral, The Christmas Party, The Sailor's Tale, The Halloween, The Legend of Assassin, The Valentines, All About Us, The Exodus, The Chaos, The Maze, The Basketball, The Cathedral (Rock Remix), The Chinese Garden, The Christmas Eve, The Racing, The Football, The Spring Festival, The Desert, Dream of Sky, The Plains, The West).
- **Challenge** (v2.6.5, nov 2019): puntos por tareas (30%, 60%, 100%, "perfect") que desbloquean niveles, skins, cubos, corazones y gemas-moneda. **Lucky Box:** cajas con corazones, gemas, cubos, skins y niveles (The Spring Lullaby, antes Colorful Dream of Sky).
- **Desbloqueo histórico:** gemas-moneda (750–3000), dinero real o Lucky Box. Niveles de pago: The Samurai (US$3.99, solo iOS), etc.
- **Ajustes que afectan al diseño:** *Sincronización* de audio (−1.00 a +1.00; arregla desfases como los de The Amusement Park, sugerido −0.03), *Calidad* (Ultra/High/Medium/Low: sin sombras y sin efectos como anillos del Reggae, humo de colores de The Indian Journey, nieve de The Winter), *Línea guía* (guía visible; añadida en la actualización de The Racing a todos los niveles menos The Racing; los jugadores de Steam piden más guías).

---

## 4. Tabla maestra de niveles

Fuente: wiki *Levels* + página de cada nivel. "★" = dificultad no oficial de la tabla de la wiki (Levels). Coronas = % del nivel donde están las 3 coronas (infobox). "Caídas/Saltos/TP/U" = conteos del infobox cuando existen. "Steam %" = porcentaje de jugadores de Steam con el logro "Perfect" (según la página de la edición Steam, dato de la wiki; menor % = más difícil de perfeccionar). — significa "no encontrado en la fuente".

| # | Nivel | Lanzamiento (wiki) | ★ | Duración | Canción / fuente | Compositor / artista | BPM | Coronas % | Caídas/Saltos/TP/U | Steam % | Video completo |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | [The Winter](https://dancingline.fandom.com/wiki/The_Winter) | December 12th, 2016 | 1★ | 1:47 | "La Serenissima" (música de librería, AudioNetwork) | Igor Dvorkin, Duncan Pittock, Ellie Kidd | 70 | 20%/40%/70% | 0/0/0/0 | 52.1% | [ver](https://www.youtube.com/watch?v=OJfN6asIT0A) |
| 2 | [The Desert](https://dancingline.fandom.com/wiki/The_Desert) | December 12th, 2016 | 2★ | 1:58 | "High Flyer" (música de librería) | Dave James & Keith Beauvais | 120 | 32%/59%/100% | 1/0/1/0 | 42.6% | [ver](https://www.youtube.com/watch?v=hoIPU6T8ynA) |
| 3 | [The Storm](https://dancingline.fandom.com/wiki/The_Storm) | December 12th, 2016 | 2★ | 1:38 | "Storm Evolution" (también usada en Storm of Anger de Through The Fog! | Paul Mottram | 115 | 26%/59%/100% | 7/0/0/0 | 43.4% | [ver](https://www.youtube.com/watch?v=2Au_hR8lzog) |
| 4 | [The Beginning](https://dancingline.fandom.com/wiki/The_Beginning) | December 21st, 2016 | 0.5★ | 25 seconds | Sin pista documentada en la página | — | — | — | — | — | [ver](https://www.youtube.com/watch?v=trN0eM64JMs) |
| 5 | [The Chaos](https://dancingline.fandom.com/wiki/The_Chaos) | December 21st, 2016 | 4.5★ | 1:50 | "Guardians" (remix dubstep de "Light Year") | Bob Bradley & Terry Devine-King | 136 → 144 | 40%/53%/100% | 6 (5 sin ruta gema 7)/0/0/0 | 27.5% | [ver](https://www.youtube.com/watch?v=LWCXHy50inA) |
| 6 | [The Piano](https://dancingline.fandom.com/wiki/The_Piano) | January 21st, 2017 | 0.5★ | 1:20 [Incierto] | Pista original (Łukasz Michalski según la página; inspirada en 'Empire | Łukasz Michalski | 125 | 40%/85%/100% | — | 71.2% | [ver](https://www.youtube.com/watch?v=U8YT1HAWebY) |
| 7 | [The Autumn](https://dancingline.fandom.com/wiki/The_Autumn) | February 24th, 2017 | 1.5★ | 1:32 | "Gift of Life (Love Piano)" (música de librería; también en Tranquil S | SoundGrenade | 96 | 25%/60%/100% | 0/0/0/0 | 26.3% | [ver](https://www.youtube.com/watch?v=V5iEfPWRSds) |
| 8 | [The Plains](https://dancingline.fandom.com/wiki/The_Plains) | March 17th, 2017 | 1.5★ | 2:06 | Versión acelerada (speed-up) compuesta por Zhenhua He, 132 BPM; antes  | Zhenhua He | 132 | 30%/56%/100% | 0/0/0/0 | 34.3% | [ver](https://www.youtube.com/watch?v=E1PrMgnR_cs) |
| 9 | [The Cathedral](https://dancingline.fandom.com/wiki/The_Cathedral) | April 8th, 2017 | 4.5★ | 2:10 | Pista con coro, 180 BPM en compás 5/4 (único nivel en 5/4) | Do Huang Linh | 180 | 44%/80%/100% | — | 14.5% | [ver](https://www.youtube.com/watch?v=esXakncXRB8) |
| 10 | [The Earth](https://dancingline.fandom.com/wiki/The_Earth) | May 17th, 2017 | 2.5★ | 1:53 | Pista original | Łukasz Michalski | 100 | 33%/64%/95% | 0/0/0/0 | 31.9% | [ver](https://www.youtube.com/watch?v=fhuKIzKJ9_U) |
| 11 | [The Crystal](https://dancingline.fandom.com/wiki/The_Crystal) | June 14th, 2017 | 3.5★ | 1:53 | "The Crystal Chamber" (recortada) | Łukasz Michalski | 128 | 33%/64%/100% | 2/0/0/0 | 23% | [ver](https://www.youtube.com/watch?v=kz4dzO5UTT0) |
| 12 | [The Winter (House Remix)](https://dancingline.fandom.com/wiki/The_Winter_(House_Remix)) | June 14th, 2017 | 3★ | 1:19 | Remix house de La Serenissima (100 BPM, ≈1.38× el original) | (remix; compositor no indicado) | 100 | 31%/71%/99% | — | 39.8% | [ver](https://www.youtube.com/watch?v=3nO_5WmkvCc) |
| 13 | [The Mountains](https://dancingline.fandom.com/wiki/The_Mountains) | July 1st, 2017 | 3★ | 1:55 | Pista original, 6/8; tonalidades D mayor→E mayor→Si♭ menor | Łukasz Michalski | 115 | 30%/68%/100% | 13/0/0/0 | 24.8% | [ver](https://www.youtube.com/watch?v=tBfK5xjmwcU) |
| 14 | [The Chinese Garden](https://dancingline.fandom.com/wiki/The_Chinese_Garden) | August 3rd, 2017 | 5.5★ | 2:01 | Pista original 148 BPM, 6/8, G mayor→A mayor (73%) | Zhenhua He | 148 | 20%/55%/100% | 4/0/0/0 | 17.9% | [ver](https://www.youtube.com/watch?v=wST39kBKcf4) |
| 15 | [The Beach (Dance Remix)](https://dancingline.fandom.com/wiki/The_Beach_(Dance_Remix)) | August 3rd, 2017 | 1.5★ | 1:26 | Remix de The Piano (115 BPM, do menor) | Łukasz Poleszak | 115 | 40%/79%/99% | — | 51.5% | [ver](https://www.youtube.com/watch?v=fCPsczC1xCc) |
| 16 | [The Plains (Reggae Remix)](https://dancingline.fandom.com/wiki/The_Plains_(Reggae_Remix)) | August 25th, 2017 | 2.5★ | 2:29 | Remix reggae (105 BPM, E dorio) | Łukasz Michalski | 105 | 30%/56%/100% | 1/0/0/0 | 27.4% | [ver](https://www.youtube.com/watch?v=un8qi2UrTNo) |
| 17 | [The Sailor's Tale](https://dancingline.fandom.com/wiki/The_Sailor's_Tale) | September 28th, 2017 | 4.5★ | 1:59 | Pista original 6/8, fa mayor; 190 BPM (0–48%) → 180 BPM (48–100%) | Łukasz Michalski | 190 → 180 | 21%/53%/99% | 9/0/1/0 | — | [ver](https://www.youtube.com/watch?v=Z-Jp9GhLmkk) |
| 18 | [All About Us](https://dancingline.fandom.com/wiki/All_About_Us) | October 14th, 2017 | 4.5★ | 2:27 | "All About Us" (canción con letra) | Marta (cantante polaca) | — | 31%/66%/100% | — | 23.4% | [ver](https://www.youtube.com/watch?v=U-U7oFs9lUc) |
| 19 | [The Halloween](https://dancingline.fandom.com/wiki/The_Halloween) | October 27th, 2017 | 2.5★ | 1:56 | Pista original (A menor, 105 BPM) | Zhenhua He | 105 | 18%/27%/76% | 4/0/0/0 | 38.6% | [ver](https://www.youtube.com/watch?v=n5G-lbstwSE) |
| 20 | [The Time](https://dancingline.fandom.com/wiki/The_Time) | October 27th, 2017 | 0.5★ | 1:18 | Pista original (104.7 BPM; do menor→mi♭ menor→mi♭ mayor) | (no indicado en la página) | 104,7 | 46%/78%/97% | — | 71.7% | [ver](https://www.youtube.com/watch?v=VAyoOKmiWeI) |
| 21 | [The Maze](https://dancingline.fandom.com/wiki/The_Maze) | November 29th, 2017 | 3★ | 2:02 | Pista original, 135 BPM, sol menor | (no indicado) | 135 | 35%/65%/100% | 36 (35 sin gema tras 70%)/0/—/42 | 36.9% | [ver](https://www.youtube.com/watch?v=zAQ3qcKS_B0) |
| 22 | [The Christmas Eve](https://dancingline.fandom.com/wiki/The_Christmas_Eve) | December 20th, 2017 | 3★ | 2:08 | Pista original basada en 'Silent Night' (6/8, 140 BPM, sol mayor) y 'J | Łukasz Michalski | 140 | 38%/60%/100% | — | 16.6% | [ver](https://www.youtube.com/watch?v=MR2463DVuqU) |
| 23 | [The Savanna](https://dancingline.fandom.com/wiki/The_Savanna) | February 1st, 2018 | 1.5★ | 2:25 | Pista original (85 BPM) | (no indicado) | 85 | 19%/40%/69% | 2/0/0/0 | 50.4% | [ver](https://www.youtube.com/watch?v=kbTgT_DZZqk) |
| 24 | [The Valentines](https://dancingline.fandom.com/wiki/The_Valentines) | February 12th, 2018 | 1.5★ | 2:11 | "I Need A Love Story" (canción con letra) | Marta | — | 41%/69%/99% | 4/0/0/0 | 41.4% | [ver](https://www.youtube.com/watch?v=twaKdObc59E) |
| 25 | [The West](https://dancingline.fandom.com/wiki/The_West) | March 16th, 2018 | 1★ | 2:07 | Guitarra + voz masculina en teletransportes | Victor Mattos (voz) | — | 20%/60%/80% | 0/0/4/0 | 41.6% | [ver](https://www.youtube.com/watch?v=vQTQ6MfKqRo) |
| 26 | [The Faded - Alan Walker](https://dancingline.fandom.com/wiki/The_Faded_-_Alan_Walker) | March 23rd, 2018 | 3★ | 3:22 | "Faded" (remix de Cheetah Mobile; sin lista de compositores adicional) | Alan Walker (original) | — | 18%/45%/81% | — | — | [ver](https://www.youtube.com/watch?v=4FxD7L_eV4s) |
| 27 | [The Spring](https://dancingline.fandom.com/wiki/The_Spring) | April 23rd, 2018 | 0.5★ | 1:24 | Pista original (52 BPM a la blanca, 2/2, re mayor) | Łukasz Michalski | 52 | 17%/38%/70% | 0/0/0/0 | 78% | [ver](https://www.youtube.com/watch?v=-QTqtUKgyTA) |
| 28 | [The Storm (Blues Remix)](https://dancingline.fandom.com/wiki/The_Storm_(Blues_Remix)) | April 23rd, 2018 | 1★ | 2:04 | Remix blues (76 BPM, fa menor, shuffle 12/8) | Zhenhua He | 76 | 33%/60%/99% | 4/12/0/0 (9 en pre-alpha) | 64.9% | [ver](https://www.youtube.com/watch?v=4z7XhPsKMNU) |
| 29 | [Dream of Sky](https://dancingline.fandom.com/wiki/Dream_of_Sky) | May 18th, 2018 | 1.5★ | 2:10 | Pista original 3/4 do♯ menor | Łukasz Michalski | — | 18%/79%/98% | 1/0/0/0 | 43.2% | [ver](https://www.youtube.com/watch?v=Np4yrwoMX8E) |
| 30 | [The Hip Hop Evolution](https://dancingline.fandom.com/wiki/The_Hip_Hop_Evolution) | June 20th, 2018 | 1★ | 2:33 | ~93.5 BPM; D♭ mayor→E♭ menor→B♭ menor→do menor | (no indicado) | 93.5 | 21%/44%/72% | — | 51.1% | [ver](https://www.youtube.com/watch?v=oSKztXimuxQ) |
| 31 | [The Football](https://dancingline.fandom.com/wiki/The_Football) | July 6th, 2018 | 4★ | 2:31 | Mayormente instrumental con cánticos y público | Eugene Milovanov | — | 38%/76%/100% | — | 32.8% | [ver](https://www.youtube.com/watch?v=XdB3nTdezw4) |
| 32 | [The Faded Original](https://dancingline.fandom.com/wiki/The_Faded_Original) | July 27th, 2018 | 5★ | 2:12 | Versión instrumental de 'Faded' (90 BPM, mi♭ menor) | Alan Walker (original) | 90 | 25%/58%/100% | — | — | [ver](https://www.youtube.com/watch?v=-965fUYB0Fs) |
| 33 | [The Ugly Duckling](https://dancingline.fandom.com/wiki/The_Ugly_Duckling) | August 10th, 2018 | 1★ | 2.17 | Pista original 3/4 (do menor→si♭ menor→fa♯ menor) | Łukasz Michalski | — | 30%/50%/60% | 0/0/0/0 | 52.6% | [ver](https://www.youtube.com/watch?v=c0V2XCOg_j0) |
| 34 | [The Legend of Assassin](https://dancingline.fandom.com/wiki/The_Legend_of_Assassin) | August 29th, 2018 | 5★ | 2:20 | 180 BPM, 4/4, fa mayor; influenciada por 'Wine Wars' (The Witcher 3) | Łukasz Michalski | 180 | 29%/62%/100% | — | 15.2% | [ver](https://www.youtube.com/watch?v=VUSk05zPlWQ) |
| 35 | [The Despacito](https://dancingline.fandom.com/wiki/The_Despacito) | October 12th, 2018 | 4.5★ | 1:58 | Remix instrumental de "Despacito" | Luis Fonsi & Daddy Yankee (original) | — | 37%/68%/100% | — | — | [ver](https://www.youtube.com/watch?v=Jdlku5lG8Ug) |
| 36 | [The Halloween Puzzle](https://dancingline.fandom.com/wiki/The_Halloween_Puzzle) | October 25th, 2018 | 2★ | 2:04 | 116 BPM (voces 'la la la' y risas de niños) | (no indicado) | 116 | 31%/72%/100% | 1/0/0/0 | 45.7% | [ver](https://www.youtube.com/watch?v=xN81BIbOS1A) |
| 37 | [The Alone - Alan Walker](https://dancingline.fandom.com/wiki/The_Alone_-_Alan_Walker) | November 17th, 2018 | 1.5★ | 2:41 | "Alone" (original) | Alan Walker | — | 15%/30%/75% | — | — | [ver](https://www.youtube.com/watch?v=IyZiz-shBAw) |
| 38 | [The Racing](https://dancingline.fandom.com/wiki/The_Racing) | December 8th, 2018 | 6★ | 2:31 | Pista no documentada en la página | (no indicado) | — | 39%/45%/67% | 0/0/8/0 | 23.7% | [ver](https://www.youtube.com/watch?v=U3q4gubLMWY) |
| 39 | [The Christmas Party](https://dancingline.fandom.com/wiki/The_Christmas_Party) | December 19th, 2018 | 3★ | 2:18 | 75 BPM, do mayor | (no indicado) | 75 | 16%/33%/71% | — | 28.4% | [ver](https://www.youtube.com/watch?v=kgre7x2LKnQ) |
| 40 | [The Earth (Color Remix)](https://dancingline.fandom.com/wiki/The_Earth_(Color_Remix)) | December 19th, 2018 | 3★ | 1:42 | Remix (120 BPM, si menor) | Zhenhua He | 120 | 20%/40%/70% | — | 41.3% | [ver](https://www.youtube.com/watch?v=uHTkARb-uec) |
| 41 | [The End - Theo5970](https://dancingline.fandom.com/wiki/The_End_-_Theo5970) | January 9th, 2019 | 2.5★ | 1:58 | "Null"/"World End" (125 BPM, mi menor) | theo5970 (también autor del nivel) | 125 | 22%/50%/87% | — | 28.7% | [ver](https://www.youtube.com/watch?v=cmq1xOQAoOo) |
| 42 | [The Spring Festival](https://dancingline.fandom.com/wiki/The_Spring_Festival) | January 26th, 2019 | 5.5★ | 1:44 | 180 BPM, 4/4, sol mayor | 赵梦泽simon (Simon Zhao) | 180 | 26%/60%/83% | — | 22.8% | [ver](https://www.youtube.com/watch?v=r5pVY_MokW4) |
| 43 | [The Ocean](https://dancingline.fandom.com/wiki/The_Ocean) | February 14th, 2019 | 1★ | 1:37 | 80 BPM, 4/4, sol menor | Maek | 80 | — | 1/6/0/0 | 54.4% | [ver](https://www.youtube.com/watch?v=11CzBKg6Txg) |
| 44 | [The Spring Lullaby](https://dancingline.fandom.com/wiki/The_Spring_Lullaby) | February 27th, 2019 | 0.5★ | 1:24 | Misma pista que The Spring (52 BPM) | Łukasz Michalski | — | 17%/38%/70% | 0/0/0/0 | 68.6% | [ver](https://www.youtube.com/watch?v=O8QKV3d6MTY) |
| 45 | [The Alley](https://dancingline.fandom.com/wiki/The_Alley) | February 27th, 2019 | 1.5★ | 1:51 | "Bluestone Alley" (de Piano Tiles 2) | Congfei Wei (魏琮霏) | 124 | 21%/57%/99% | 1/0/0/0 | 40.1% | [ver](https://www.youtube.com/watch?v=rtaAQKTyEF4) |
| 46 | [Colorful Dream of Sky](https://dancingline.fandom.com/wiki/Colorful_Dream_of_Sky) | March 21st, 2019 | 2★ | 1:40 | Dream of Sky más rápido (120 BPM) | Łukasz Michalski | 120 | 18%/79%/98% | — | — | [ver](https://www.youtube.com/watch?v=_3yw6rlykgY) |
| 47 | [The Cathedral (Rock Remix)](https://dancingline.fandom.com/wiki/The_Cathedral_(Rock_Remix)) | April 3rd, 2019 | 3.5★ | 2:22 | Remix rock (♩.=60 en 6/8, fa♯ menor) | (no indicado) | 60 → 180 | 30%/55%/80% | — | 20.6% | [ver](https://www.youtube.com/watch?v=slDBBttmXs0) |
| 48 | [The Easter](https://dancingline.fandom.com/wiki/The_Easter) | April 18th, 2019 | 1.5★ | 1:35 | 80 BPM, sol mayor | Maek | 80 | 33%/65%/87% | — | 29.5% | [ver](https://www.youtube.com/watch?v=p1uSChv_SEs) |
| 49 | [The Taurus](https://dancingline.fandom.com/wiki/The_Taurus) | May 16th, 2019 | 4★ | 1:40 | 90 BPM, la menor | (no indicado) | 90 | 22%/58%/86% | — | 24.3% | [ver](https://www.youtube.com/watch?v=q9OoM-kwUOU) |
| 50 | [The Exodus](https://dancingline.fandom.com/wiki/The_Exodus) | May 30th, 2019 | 2★ | 2:30 | 145 BPM (4/4 y 3/4 alternados) → pulso 115 BPM en sección 6/8 | (no indicado) | 145 → 115 | 19%/57%/70% | 1/0/1/0 | 33.9% | [ver](https://www.youtube.com/watch?v=_E6FeTfDLFI) |
| 51 | [The Basketball](https://dancingline.fandom.com/wiki/The_Basketball) | June 13th, 2019 | 4★ | 2:25 | 140 BPM, 4/4, sol menor | 赵梦泽simon (Simon Zhao) | 140 | 26%/48%/84% | — | 22.9% | [ver](https://www.youtube.com/watch?v=HFZAIKMuFDY) |
| 52 | [The War](https://dancingline.fandom.com/wiki/The_War) | July 17th, 2019 | 4★ | 2:03 | 130 BPM, 4/4, re mayor | 赵梦泽simon (Simon Zhao) | 130 | 25%/50%/80% | 7/3/1/0 | 24.5% | [ver](https://www.youtube.com/watch?v=fb7B5US43Rs) |
| 53 | [The Amusement Park](https://dancingline.fandom.com/wiki/The_Amusement_Park) | August 22nd, 2019 | 4.5★ | 1:30 | 128 BPM, 4/4, sol mayor (estilo Future House) | Zhenhua He | 128 | 30%/65%/92% | 18 (26 con ruta delfines)/1 (2 con ruta delfines)/1 (2 con ruta acuario)/0 | 20.6% | [ver](https://www.youtube.com/watch?v=2K-bMbHyttU) |
| 54 | [The Indian Journey](https://dancingline.fandom.com/wiki/The_Indian_Journey) | September 26th, 2019 | 4★ | 2:55 | Música reemplazada: iba a ser 'Come & Get It' (Selena Gomez), cancelad | (ver página) | — | 20%/58%/86% | — | 15.2% | [ver](https://www.youtube.com/watch?v=z9kM_uFiirA) |
| 55 | [The Romance](https://dancingline.fandom.com/wiki/The_Romance) | November 22nd, 2019 | 4★ | 2:05 | 120 BPM, 4/4, fa mayor (saxofón) | Łukasz Michalski | 120 | 29%/58%/86% | — | 15.7% | [ver](https://www.youtube.com/watch?v=j7yQepmhUQQ) |
| 56 | [The Third Anniversary](https://dancingline.fandom.com/wiki/The_Third_Anniversary) | January 16th, 2020 | 3.5★ | 2:37 | 127 BPM, do menor (medley) | Łukasz Michalski | 127 | 27%/61%/88% | — | 19.7% | [ver](https://www.youtube.com/watch?v=F48uzY3wrVw) |
| 57 | [The Video Game](https://dancingline.fandom.com/wiki/The_Video_Game) | January 16th, 2020 | 4★ | 1:42 | 128 BPM, 4/4, sol menor | Maek | 128 | 8%/39%/75% | — | 24.3% | [ver](https://www.youtube.com/watch?v=B1MjsZWEX9Y) |
| 58 | [The Samurai](https://dancingline.fandom.com/wiki/The_Samurai) | April 2nd, 2020 | 3.5★ | 1:55 | "Shameless Hustler" (Rolling Sky 2 OST), compás 8/8, con xiao | Maek | — | 7%/36%/79% | — | 16.4% | [ver](https://www.youtube.com/watch?v=lcAIcMGO3Ls) |
| 59 | [Faded - Easy Mode](https://dancingline.fandom.com/wiki/Faded_-_Easy_Mode) | April 21st, 2020 | 1★ | 3:22 | Igual que The Faded - Alan Walker | Alan Walker (original) | — | 24%/67%/85% | — | — | [ver](https://www.youtube.com/watch?v=Q4pT8pfI6ME) |
| 60 | [The Journey](https://dancingline.fandom.com/wiki/The_Journey) | November 16th, 2023 | 2★ | 2:19 | 67 BPM, 4/4; do mayor→mi♭ menor (50%)→si mayor (80%) | Łukasz Michalski | 67 | 36%/56%/82% | — | 39.1% | [ver](https://www.youtube.com/watch?v=rLtQYWCem-k) |
| 61 | [The Wizard of Oz](https://dancingline.fandom.com/wiki/The_Wizard_of_Oz) | January 25th, 2024 (iOS) / Janua | 3.5★ | 2:43 | 128 BPM, 4/4, la mayor | Łukasz Michalski | 128 | 18%/52%/81% | — | 14.8% | [ver](https://www.youtube.com/watch?v=OoC8BEv_bls) |
| 62 | [The Space](https://dancingline.fandom.com/wiki/The_Space) | February 6th, 2024 | 3★ | 2:55 | Remix de "Comptine d'un autre été, l'après-midi" (Yann Tiersen), la me | Wooden (remix) | — | 24%/51%/81% | — | 22.5% | [ver](https://www.youtube.com/watch?v=WGj-02ikhu8) |
| 63 | [The Loong](https://dancingline.fandom.com/wiki/The_Loong) | May 21st, 2024 | 2.5★ | 2:15 | 125 BPM, 4/4, do menor | Wang Xuezhou (王雪舟) | 125 | 29%/61%/78% | — | 25.3% | [ver](https://www.youtube.com/watch?v=1qCcSFgJ8CU) |
| 64 | [Dream of Sky (Chamber Remix)](https://dancingline.fandom.com/wiki/Dream_of_Sky_(Chamber_Remix)) | May 21st, 2024 | 2★ | 2:11 | ~135 BPM (más lento), 3/4, mi mayor | 小陈x_chen (basado en Michalski) | 135 | 18%/79%/98% | — | 40.4% | [ver](https://www.youtube.com/watch?v=uzT7FvPCuwM) |
| 65 | [The Mystery](https://dancingline.fandom.com/wiki/The_Mystery) | June 1, 2026 (Steam: 31 May 2026 | 3★ | 2:01 | 120 BPM, 4/4, mi menor | Chronos (ChronosAeon) | 120 | 20%/63%/100% | — | 19.3% | [ver](https://www.youtube.com/watch?v=e0v54Q9-Qec) |

**Notas:** los BPM entre "→" indican cambio de tempo dentro del nivel. Los niveles *Dream of Sky*, *The Valentines*, *The West*, *The Football*, *The Ugly Duckling*, *The Despacito*, *The Alone*, *The Racing*, *The Indian Journey*, *The Samurai*, *The Faded* no tienen BPM numérico en su página **[Incierto/vacío]**.

---

## 5. Fichas por nivel

Cada ficha: imágenes (icono + 3 fotogramas del video al 25/50/75% + capturas de la wiki), datos, **tema/ambiente**, **gimmicks de diseño** y **dificultad/trampas**. Los textos son resúmenes en español de las páginas de la wiki citadas; la wiki original puede tener más detalle.

### 1. The Winter

![Icono de The Winter](images/wiki/the-winter-icon-the-winter.jpg)
![3 fotogramas de The Winter (25%/50%/75% del video)](images/montages/the-winter-montage-25-50-75.jpg)
![Captura wiki de The Winter](images/wiki/the-winter-pg-autumn-tree.jpg)
![Captura wiki de The Winter](images/wiki/the-winter-pg-blue-block-tall.jpg)

- **Fecha (wiki):** December 12th, 2016  |  **Dificultad wiki:** 1★  |  **Duración:** 1:47  |  **Steam Perfect:** 52.1%
- **Canción:** "La Serenissima" (música de librería, AudioNetwork)  |  **Compositor/artista:** Igor Dvorkin, Duncan Pittock, Ellie Kidd  |  **BPM:** 70
- **Coronas (% del nivel):** 20%/40%/70%  |  **Color de la línea/paleta (wiki):** Pale Blue and White  |  **Momento del día:** Day
- **Tema:** Invierno que termina en primavera (día)
- **Gimmicks / diseño:** Cubos que emergen alternando lados al ritmo; el camino sube y baja con el beat (~15%); rieles laterales estrechan el camino (58%); muchos cubos aparecen en el escenario (70%); a 83% cambia la estación: flores y pasto; el marcador 10% sale con un cubo.
- **Dificultad y trampas:** Tempo lento (70 BPM) = fácil; a ~70% aparecen muchos bloques que distraen. La nieve distrae (bajar gráficos la quita).
- **Video de gameplay:** [Dancing Line - The Winter — Benztar](https://www.youtube.com/watch?v=OJfN6asIT0A)
- Otro video (Gameplay): [Dancing Line - The Winter (Pre-Alpha) — Benztar](https://www.youtube.com/watch?v=1i9J2RNavdk)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Winter

### 2. The Desert

![Icono de The Desert](images/wiki/the-desert-icon-the-desert.jpg)
![3 fotogramas de The Desert (25%/50%/75% del video)](images/montages/the-desert-montage-25-50-75.jpg)
![Captura wiki de The Desert](images/wiki/the-desert-pg-screen-shot-2022-01-16-at-5-55-39-pm.jpg)
![Captura wiki de The Desert](images/wiki/the-desert-pg-screen-shot-2022-01-16-at-6-00-18-pm.jpg)

- **Fecha (wiki):** December 12th, 2016  |  **Dificultad wiki:** 2★  |  **Duración:** 1:58  |  **Steam Perfect:** 42.6%
- **Canción:** "High Flyer" (música de librería)  |  **Compositor/artista:** Dave James & Keith Beauvais  |  **BPM:** 120
- **Coronas (% del nivel):** 32%/59%/100%  |  **Color de la línea/paleta (wiki):** Red, Black  |  **Momento del día:** Day, Night
- **Tema:** Desierto, día→noche/espejismo
- **Gimmicks / diseño:** Cubos naranja que 'rebotan' al ritmo en el foso (20–30%); plantas que brotan (30–40%); pirámide FALSA con apagón (blackout) antes de 60% y cambio de paleta (suelo amarillo→verde, pilares naranja→rosa); pilares rosados aplastan el suelo (la sombra avisa); el camino aparece una fracción de segundo antes de pisarlo. La línea empieza a la izquierda.
- **Dificultad y trampas:** El apagón con giro oculto sorprende a novatos (si giras a la derecha en el apagón, la línea gira sola a la izquierda al volver). Al final hay que dar exactamente 8 taps o se choca contra la pirámide (muere al 98%).
- **Video de gameplay:** [Dancing Line - The Desert (Widescreen) — Benztar](https://www.youtube.com/watch?v=hoIPU6T8ynA)
- Otro video (Gameplay): [Dancing Line - The Desert (Pre-Alpha) — Benztar](https://www.youtube.com/watch?v=pqKpT_6IPZQ)
- Otro video (Glitch 2): [Dancing Line - How to glitch the camera (The Desert) — Benztar](https://www.youtube.com/watch?v=HRw9yf7r5Io)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Desert

### 3. The Storm

![Icono de The Storm](images/wiki/the-storm-icon-the-storm.jpg)
![3 fotogramas de The Storm (25%/50%/75% del video)](images/montages/the-storm-montage-25-50-75.jpg)
![Captura wiki de The Storm](images/wiki/the-storm-pg-08-03-2024-10-51-06-rec.jpg)

- **Fecha (wiki):** December 12th, 2016  |  **Dificultad wiki:** 2★  |  **Duración:** 1:38  |  **Steam Perfect:** 43.4%
- **Canción:** "Storm Evolution" (también usada en Storm of Anger de Through The Fog!)  |  **Compositor/artista:** Paul Mottram  |  **BPM:** 115
- **Coronas (% del nivel):** 26%/59%/100%  |  **Color de la línea/paleta (wiki):** White, Light Gray  |  **Momento del día:** Day
- **Tema:** Tormenta sobre islas/agua (día)
- **Gimmicks / diseño:** Tormenta que llega y pasa (parece ciclo día-noche pero es la tormenta); carril estrecho antes de la 2ª corona; tras la 2ª corona se cruzan muchas islas; 7 caídas.
- **Dificultad y trampas:** Tres taps rápidos seguidos; el tramo de islas confunde y se cae al agua. Fue más difícil en su primera versión (se ensanchó después).
- **Video de gameplay:** [Dancing Line - The Storm — Benztar](https://www.youtube.com/watch?v=2Au_hR8lzog)
- Otro video (Gameplay): [Dancing Line - The Storm (Pre-Alpha) — Benztar](https://www.youtube.com/watch?v=RvAeWeET9lo)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Storm

### 4. The Beginning

![Icono de The Beginning](images/wiki/the-beginning-icon-the-beginning.jpg)
![3 fotogramas de The Beginning (25%/50%/75% del video)](images/montages/the-beginning-montage-25-50-75.jpg)

- **Fecha (wiki):** December 21st, 2016  |  **Dificultad wiki:** 0.5★  |  **Duración:** 25 seconds  |  **Steam Perfect:** —
- **Canción:** Sin pista documentada en la página  |  **Compositor/artista:** —  |  **BPM:** —
- **Coronas (% del nivel):** —  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Tutorial minimalista (nivel eliminado)
- **Gimmicks / diseño:** 25 s, sin gemas, sin marcadores de %, sin coronas, solo taps a negras; al final aparece 'DANCING LINE'. Reemplazado por The Time.
- **Dificultad y trampas:** Prácticamente nula; guía visible.
- **Video de gameplay:** [Dancing Line - The Beginning (Original Version) — Benztar](https://www.youtube.com/watch?v=trN0eM64JMs)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Beginning

### 5. The Chaos

![Icono de The Chaos](images/wiki/the-chaos-icon-the-chaos.jpg)
![3 fotogramas de The Chaos (25%/50%/75% del video)](images/montages/the-chaos-montage-25-50-75.jpg)

- **Fecha (wiki):** December 21st, 2016  |  **Dificultad wiki:** 4.5★  |  **Duración:** 1:50  |  **Steam Perfect:** 27.5%
- **Canción:** "Guardians" (remix dubstep de "Light Year")  |  **Compositor/artista:** Bob Bradley & Terry Devine-King  |  **BPM:** 136 → 144
- **Coronas (% del nivel):** 40%/53%/100%  |  **Color de la línea/paleta (wiki):** Dark Maroon  |  **Momento del día:** N/A
- **Tema:** Mundo distorsionado/infernal, solo colores cálidos
- **Gimmicks / diseño:** Camino-puente amarillo que se forma cayendo del cielo; corredor de líneas rojas paralelas; caminos inclinados falsos; pilares marrones disparan hacia la línea y se detienen justo antes; pirámide 'reflejada'. Primer nivel sin niebla. Tempo sube de 136 a 144 BPM hacia el final (6/8, re menor).
- **Dificultad y trampas:** Muchos taps rápidos consecutivos (hasta 7 de ida y vuelta); de 42–50% el camino se forma <2 s antes; 60–100% muy estrecho; el salto de BPM final hace que su tasa de 100% sea baja. Atajos permiten 5 o 3 taps en lugar de 7.
- **Video de gameplay:** [Dancing Line - The Chaos (Widescreen) — Benztar](https://www.youtube.com/watch?v=LWCXHy50inA)
- Otro video (Glitch): [Dancing Line - Fog Glitch (The Chaos) — Benztar](https://www.youtube.com/watch?v=KKHR_a9wMiU)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Chaos

### 6. The Piano

![Icono de The Piano](images/wiki/the-piano-icon-the-piano.jpg)
![3 fotogramas de The Piano (25%/50%/75% del video)](images/montages/the-piano-montage-25-50-75.jpg)
![Captura wiki de The Piano](images/wiki/the-piano-pg-0-1024the-piano.jpg)
![Captura wiki de The Piano](images/wiki/the-piano-pg-1-1024the-piano.jpg)

- **Fecha (wiki):** January 21st, 2017  |  **Dificultad wiki:** 0.5★  |  **Duración:** 1:20 [Incierto]  |  **Steam Perfect:** 71.2%
- **Canción:** Pista original (Łukasz Michalski según la página; inspirada en 'Empire of Angels' según otras versiones — ver incertidumbres)  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** 125
- **Coronas (% del nivel):** 40%/85%/100%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Dentro y fuera de un piano
- **Gimmicks / diseño:** Teclas de piano a ambos lados que se hunden con cada tap; a mitad del nivel se ven las cuerdas vibrando y los martillos; a 80% vuelve al diseño de teclas y entra a la pirámide. El icono del nivel hunde los martillos al ritmo de la vista previa.
- **Dificultad y trampas:** Camino muy ancho al principio; 60–80% el camino 'se forma' al ritmo y distrae; taps rápidos iniciales pueden omitirse; sin rutas especiales para gemas (10 gemas muy fáciles). Se ensanchó en actualizaciones.
- **Video de gameplay:** [Dancing Line - The Piano — Benztar](https://www.youtube.com/watch?v=U8YT1HAWebY)
- Otro video (Trivia(link)): [Thomas Bergersen - Empire of Angels (Sun) — Two Steps From Hell](https://www.youtube.com/watch?v=izsjRpcgfmk)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Piano

### 7. The Autumn

![Icono de The Autumn](images/wiki/the-autumn-icon-the-autumn.jpg)
![3 fotogramas de The Autumn (25%/50%/75% del video)](images/montages/the-autumn-montage-25-50-75.jpg)

- **Fecha (wiki):** February 24th, 2017  |  **Dificultad wiki:** 1.5★  |  **Duración:** 1:32  |  **Steam Perfect:** 26.3%
- **Canción:** "Gift of Life (Love Piano)" (música de librería; también en Tranquil Settlement de Through The Fog!)  |  **Compositor/artista:** SoundGrenade  |  **BPM:** 96
- **Coronas (% del nivel):** 25%/60%/100%  |  **Color de la línea/paleta (wiki):** Pale Yellow  |  **Momento del día:** Day
- **Tema:** Otoño con rocas y agua (día)
- **Gimmicks / diseño:** Primer nivel que ENGAÑA al jugador con otros caminos; caminos que nacen del agua al final y a veces se bifurcan (solo uno es correcto); si miras bien se ve qué camino sube.
- **Dificultad y trampas:** Primer 60% fácil con taps rápidos; la 1ª gema pide taps rápidos; en el tramo de rocas 3 gemas cuesta; NO tapear al final o se obtiene 98% en vez de 100%.
- **Video de gameplay:** [Dancing Line - The Autumn — Benztar](https://www.youtube.com/watch?v=V5iEfPWRSds)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Autumn

### 8. The Plains

![Icono de The Plains](images/wiki/the-plains-icon-the-plains.jpg)
![3 fotogramas de The Plains (25%/50%/75% del video)](images/montages/the-plains-montage-25-50-75.jpg)
![Captura wiki de The Plains](images/wiki/the-plains-pg-green-platform.jpg)

- **Fecha (wiki):** March 17th, 2017  |  **Dificultad wiki:** 1.5★  |  **Duración:** 2:06  |  **Steam Perfect:** 34.3%
- **Canción:** Versión acelerada (speed-up) compuesta por Zhenhua He, 132 BPM; antes versión más grave  |  **Compositor/artista:** Zhenhua He  |  **BPM:** 132
- **Coronas (% del nivel):** 30%/56%/100%  |  **Color de la línea/paleta (wiki):** Pale Yellow  |  **Momento del día:** Day
- **Tema:** Llanura/granja, lago con cubos que emergen, terrazas verdes
- **Gimmicks / diseño:** Puente falso 'trampa' tras 20% (se rompe si giras hacia él); tronco en 24% (donde más mueren); peces que saltan a ~70% (no tapear cuando saltan); desde 80% el camino nace del suelo; marcador 30% oculto; modulaciones por zonas (E dorio, A dorio, F# dorio…).
- **Dificultad y trampas:** Camino ancho, ritmo fácil; las gemas son difíciles porque obligan a salirse del ritmo y a seguir caminos más estrechos.
- **Video de gameplay:** [Dancing Line - The Plains — Benztar](https://www.youtube.com/watch?v=E1PrMgnR_cs)
- Otro video (Gameplay): [Dancing Line Facts - The Plains — Augy Productions](https://www.youtube.com/watch?v=kE-Q4a95TGE)
- Otro video (Glitch 1): [[PATCHED] Dancing Line - Out of map glitch (The Plains) — Benztar](https://www.youtube.com/watch?v=boPXJ0JcPmw)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Plains

### 9. The Cathedral

![Icono de The Cathedral](images/wiki/the-cathedral-icon-the-cathedral.jpg)
![3 fotogramas de The Cathedral (25%/50%/75% del video)](images/montages/the-cathedral-montage-25-50-75.jpg)
![Captura wiki de The Cathedral](images/wiki/the-cathedral-pg-0-1024the-cathedral.jpg)
![Captura wiki de The Cathedral](images/wiki/the-cathedral-pg-the-cathedral.jpg)

- **Fecha (wiki):** April 8th, 2017  |  **Dificultad wiki:** 4.5★  |  **Duración:** 2:10  |  **Steam Perfect:** 14.5%
- **Canción:** Pista con coro, 180 BPM en compás 5/4 (único nivel en 5/4)  |  **Compositor/artista:** Do Huang Linh  |  **BPM:** 180
- **Coronas (% del nivel):** 44%/80%/100%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Catedral en ruinas, estatuas, vitrales, bosque
- **Gimmicks / diseño:** Primer SALTO de la línea (una roca cae sobre una tabla y catapulta al cubo); rutas separadas (≈40–57%) con camino verde estrecho 45–60%; vidrios que caen y se rompen; tablas/puentes; 2º nivel con cambio dramático de instrumento (piano→órgano); coro con letra.
- **Dificultad y trampas:** 9 taps rápidos a 20%; camino verde estrecho 45–60%; 60–80% 5–6 taps seguidos; después de 80% muchísimos taps (14 en ruta de gemas / 24 en ruta normal); guía añadida después ayuda. Fue el nivel más difícil del juego en su día.
- **Video de gameplay:** [Dancing Line - The Cathedral — Benztar](https://www.youtube.com/watch?v=esXakncXRB8)
- Otro video (<u>Glitch 1</u>): [Dancing Line - Out of map glitch (The Cathedral) — Benztar](https://www.youtube.com/watch?v=h1ZnE58pLyg)
- Otro video (<u>Glitch 2</u>): [Dancing Line - Out of map glitch V2 (The Cathedral) — Benztar](https://www.youtube.com/watch?v=Tmy4V-aIhcM)
- Otro video (<u>Glitch 3</u>): [Dancing Line - No Fog Glitch (The Cathedral) — Benztar](https://www.youtube.com/watch?v=ykG4q1QuD6A)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Cathedral

### 10. The Earth

![Icono de The Earth](images/wiki/the-earth-icon-the-earth.jpg)
![3 fotogramas de The Earth (25%/50%/75% del video)](images/montages/the-earth-montage-25-50-75.jpg)

- **Fecha (wiki):** May 17th, 2017  |  **Dificultad wiki:** 2.5★  |  **Duración:** 1:53  |  **Steam Perfect:** 31.9%
- **Canción:** Pista original  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** 100
- **Coronas (% del nivel):** 33%/64%/95%  |  **Color de la línea/paleta (wiki):** Grass Green, Dark Green  |  **Momento del día:** Daytime
- **Tema:** Planeta verde → destrucción → verde
- **Gimmicks / diseño:** La cámara se inclina y curva para simular un globo giratorio; escombros que caen, pilares rocosos que suben y géiseres; bolas de demolición encadenadas (referenciadas luego en The Third Anniversary); mensaje ecológico; la línea puede salir del mapa y reentrar.
- **Dificultad y trampas:** Piedras en las alcantarillas 66–78% son el punto de muerte; 79–100% es lo más fácil; la dificultad principal es la cámara y el desorden visual.
- **Video de gameplay:** [Dancing Line - The Earth — Benztar](https://www.youtube.com/watch?v=fhuKIzKJ9_U)
- Otro video (Glitch): [Dancing Line - Out of map glitch (The Earth) — Benztar](https://www.youtube.com/watch?v=XRQzledEBiA)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Earth

### 11. The Crystal

![Icono de The Crystal](images/wiki/the-crystal-icon-the-crystal.jpg)
![3 fotogramas de The Crystal (25%/50%/75% del video)](images/montages/the-crystal-montage-25-50-75.jpg)

- **Fecha (wiki):** June 14th, 2017  |  **Dificultad wiki:** 3.5★  |  **Duración:** 1:53  |  **Steam Perfect:** 23%
- **Canción:** "The Crystal Chamber" (recortada)  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** 128
- **Coronas (% del nivel):** 33%/64%/100%  |  **Color de la línea/paleta (wiki):** Orange, Red, Cyan  |  **Momento del día:** N/A
- **Tema:** Cueva con cristales azules
- **Gimmicks / diseño:** Luces guía que acompañan a la línea hasta el final (primer 'seguidor'); la línea y las luces cambian de color (amarillo→rojo→azul) en los saltos sobre grietas y rocas; cristales cada vez más grandes; ÚNICO nivel con marcador 100% y fuente distinta (junto con The Mystery).
- **Dificultad y trampas:** Camino y ritmo sencillos, pero rocas y cristales tapan la visión y el camino no es obvio; hay giros donde la música sugiere girar pero hay que esperar medio tiempo.
- **Video de gameplay:** [Dancing Line - The Crystal — Benztar](https://www.youtube.com/watch?v=kz4dzO5UTT0)
- Otro video (Trivia(link)): [Łukasz Michalski - The Crystal (Dancing Line OST) — Łukasz Michalski Composer](https://www.youtube.com/watch?v=Cn2cCuw9kVk)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Crystal

### 12. The Winter (House Remix)

![Icono de The Winter (House Remix)](images/wiki/the-winter-house-remix-icon-the-winter-house-remix.jpg)
![3 fotogramas de The Winter (House Remix) (25%/50%/75% del video)](images/montages/the-winter-house-remix-montage-25-50-75.jpg)
![Captura wiki de The Winter (House Remix)](images/wiki/the-winter-house-remix-pg-0-1024the-winter-house-remix.jpg)
![Captura wiki de The Winter (House Remix)](images/wiki/the-winter-house-remix-pg-house.jpg)

- **Fecha (wiki):** June 14th, 2017  |  **Dificultad wiki:** 3★  |  **Duración:** 1:19  |  **Steam Perfect:** 39.8%
- **Canción:** Remix house de La Serenissima (100 BPM, ≈1.38× el original)  |  **Compositor/artista:** (remix; compositor no indicado)  |  **BPM:** 100
- **Coronas (% del nivel):** 31%/71%/99%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Invierno de noche
- **Gimmicks / diseño:** Primer nivel remix; el más corto (1:19); línea más rápida del juego (sin contar el trineo de Christmas Eve); se oye el tema original de fondo.
- **Dificultad y trampas:** Mismo diseño que el original pero mucho más rápido; lag en algunos dispositivos.
- **Video de gameplay:** [Dancing Line - The Winter (House Remix) — Benztar](https://www.youtube.com/watch?v=3nO_5WmkvCc)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Winter_(House_Remix)

### 13. The Mountains

![Icono de The Mountains](images/wiki/the-mountains-icon-the-mountains.jpg)
![3 fotogramas de The Mountains (25%/50%/75% del video)](images/montages/the-mountains-montage-25-50-75.jpg)

- **Fecha (wiki):** July 1st, 2017  |  **Dificultad wiki:** 3★  |  **Duración:** 1:55  |  **Steam Perfect:** 24.8%
- **Canción:** Pista original, 6/8; tonalidades D mayor→E mayor→Si♭ menor  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** 115
- **Coronas (% del nivel):** 30%/68%/100%  |  **Color de la línea/paleta (wiki):** Yellow, Dark Blue  |  **Momento del día:** Day
- **Tema:** Montañas nevadas, águilas
- **Gimmicks / diseño:** Cuatro águilas siguen a la línea e intentan robar una gema; si tocas los pajaritos amarillos el águila se la lleva (8ª gema, 'la más difícil del juego'); tormenta de nieve más densa al subir; pirámide con forma de montaña; el menú cambió de color (único).
- **Dificultad y trampas:** 13 caídas; al final camino estrecho sin muros laterales y varios saltos; muchos jugadores lo encuentran más difícil que The Storm. Logro de Steam 'You startled the Eagle'.
- **Video de gameplay:** [Dancing Line - The Mountains — Benztar](https://www.youtube.com/watch?v=tBfK5xjmwcU)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Mountains

### 14. The Chinese Garden

![Icono de The Chinese Garden](images/wiki/the-chinese-garden-icon-the-chinese-garden.jpg)
![3 fotogramas de The Chinese Garden (25%/50%/75% del video)](images/montages/the-chinese-garden-montage-25-50-75.jpg)
![Captura wiki de The Chinese Garden](images/wiki/the-chinese-garden-pg-the-equatorial-sundial.jpg)

- **Fecha (wiki):** August 3rd, 2017  |  **Dificultad wiki:** 5.5★  |  **Duración:** 2:01  |  **Steam Perfect:** 17.9%
- **Canción:** Pista original 148 BPM, 6/8, G mayor→A mayor (73%)  |  **Compositor/artista:** Zhenhua He  |  **BPM:** 148
- **Coronas (% del nivel):** 20%/55%/100%  |  **Color de la línea/paleta (wiki):** Dark Teal, Light Green, Red  |  **Momento del día:** Day
- **Tema:** Jardín chino tradicional
- **Gimmicks / diseño:** PRIMER nivel con cámara independiente de la posición de la línea: se mece y sigue el camino que la línea tomará; ángulo inclinado/bajo al inicio; interruptor junto a la estatua de dragón libera la gema 2; engranajes (≈70%): 4 taps al ritmo suben la gema 8; bloques que aparecen de golpe tras el puente.
- **Dificultad y trampas:** El más difícil del juego en su momento (5.5★ en la wiki). Caída con la cámara aún alta tras el lago; lag en iOS al continuar desde la 1ª corona.
- **Video de gameplay:** [Dancing Line - The Chinese Garden — Benztar](https://www.youtube.com/watch?v=wST39kBKcf4)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Chinese_Garden

### 15. The Beach (Dance Remix)

![Icono de The Beach (Dance Remix)](images/wiki/the-beach-dance-remix-icon-the-beach-dance-remix.jpg)
![3 fotogramas de The Beach (Dance Remix) (25%/50%/75% del video)](images/montages/the-beach-dance-remix-montage-25-50-75.jpg)
![Captura wiki de The Beach (Dance Remix)](images/wiki/the-beach-dance-remix-pg-0-1024the-beach.jpg)
![Captura wiki de The Beach (Dance Remix)](images/wiki/the-beach-dance-remix-pg-beach-waves.jpg)

- **Fecha (wiki):** August 3rd, 2017  |  **Dificultad wiki:** 1.5★  |  **Duración:** 1:26  |  **Steam Perfect:** 51.5%
- **Canción:** Remix de The Piano (115 BPM, do menor)  |  **Compositor/artista:** Łukasz Poleszak  |  **BPM:** 115
- **Coronas (% del nivel):** 40%/79%/99%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Playa de verano, día→noche con luna y estrellas
- **Gimmicks / diseño:** Palmeras, sillas, sombrillas; pista de baile de cubos que cambia de color en patrón; puentes muy finos sobre el océano; único remix que no conserva nombre/tema del original.
- **Dificultad y trampas:** Obstáculos estáticos; la pista de baile desorienta; tras la 2ª corona los puentes son muy finos.
- **Video de gameplay:** [Dancing Line - The Beach (Dance Remix) — Benztar](https://www.youtube.com/watch?v=fCPsczC1xCc)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Beach_(Dance_Remix)

### 16. The Plains (Reggae Remix)

![Icono de The Plains (Reggae Remix)](images/wiki/the-plains-reggae-remix-icon-the-plains-reggae-remix.jpg)
![3 fotogramas de The Plains (Reggae Remix) (25%/50%/75% del video)](images/montages/the-plains-reggae-remix-montage-25-50-75.jpg)

- **Fecha (wiki):** August 25th, 2017  |  **Dificultad wiki:** 2.5★  |  **Duración:** 2:29  |  **Steam Perfect:** 27.4%
- **Canción:** Remix reggae (105 BPM, E dorio)  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** 105
- **Coronas (% del nivel):** 30%/56%/100%  |  **Color de la línea/paleta (wiki):** Dark Peach  |  **Momento del día:** Day
- **Tema:** Jamaica/verano
- **Gimmicks / diseño:** Primer nivel con nuevo medio de transporte (tabla de surf); pirámide tricolor (rojo-amarillo-verde); anillos que desaparecen en calidad < Ultra.
- **Dificultad y trampas:** Exige golpear contratiempos (síncopa): quien memorizó el original choca con las esquinas; la 6ª gema (47%) es muy precisa; luz dorada 'lava' el camino.
- **Video de gameplay:** [Dancing Line - The Plains (Reggae Remix) — Benztar](https://www.youtube.com/watch?v=un8qi2UrTNo)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Plains_(Reggae_Remix)

### 17. The Sailor's Tale

![Icono de The Sailor's Tale](images/wiki/the-sailor-s-tale-icon-the-sailor-s-tale.jpg)
![3 fotogramas de The Sailor's Tale (25%/50%/75% del video)](images/montages/the-sailor-s-tale-montage-25-50-75.jpg)

- **Fecha (wiki):** September 28th, 2017  |  **Dificultad wiki:** 4.5★  |  **Duración:** 1:59  |  **Steam Perfect:** —
- **Canción:** Pista original 6/8, fa mayor; 190 BPM (0–48%) → 180 BPM (48–100%)  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** 190 → 180
- **Coronas (% del nivel):** 21%/53%/99%  |  **Color de la línea/paleta (wiki):** Blue, Light Green, Scarlet  |  **Momento del día:** Late night, early morning
- **Tema:** Barco pirata, batalla naval, cueva, tesoro
- **Gimmicks / diseño:** Narrativa: mapa → provisiones → batalla naval → cueva → monstruos → tesoro; cañonazos destruyen tablas; violines guían (22–33% hay que sostener el patrón de cuerdas); 2º nivel con teletransportes en blackout; tempo que DESACELERA ('aceleración inversa').
- **Dificultad y trampas:** Camino tapado por cajas hasta la 1ª corona; lag; al final triple tap ×3. Tras bajar del barco el nivel se vuelve más fácil.
- **Video de gameplay:** [Dancing Line - The Sailor's Tale — SHAvibe](https://www.youtube.com/watch?v=Z-Jp9GhLmkk)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Sailor's_Tale

### 18. All About Us

![Icono de All About Us](images/wiki/all-about-us-icon-all-about-us.jpg)
![3 fotogramas de All About Us (25%/50%/75% del video)](images/montages/all-about-us-montage-25-50-75.jpg)
![Captura wiki de All About Us](images/wiki/all-about-us-pg-0-1024the-all-about-us.jpg)

- **Fecha (wiki):** October 14th, 2017  |  **Dificultad wiki:** 4.5★  |  **Duración:** 2:27  |  **Steam Perfect:** 23.4%
- **Canción:** "All About Us" (canción con letra)  |  **Compositor/artista:** Marta (cantante polaca)  |  **BPM:** —
- **Coronas (% del nivel):** 31%/66%/100%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Escuela/escenario con obstáculos de papel, avión de papel que acompaña
- **Gimmicks / diseño:** Primer nivel con letra: la letra cae al ritmo y es obstáculo (Ultra); primer U-turn sutil (la línea vuelve dentro de la caja); cámara en movimiento; formas de papel emergen en el 2º verso.
- **Dificultad y trampas:** 0–43% fácil; la cámara se mueve y al final se detiene (confunde); luces muy brillantes cerca de 80%. 84 BPM.
- **Video de gameplay:** [Dancing Line - All About Us — SHAvibe](https://www.youtube.com/watch?v=U-U7oFs9lUc)
- Otro video (Soundtrack(link)): [Marta - All About Us (song from Dancing Line) — Marta](https://www.youtube.com/watch?v=z2jaSl_SIAo)
- **Fuente:** https://dancingline.fandom.com/wiki/All_About_Us

### 19. The Halloween

![Icono de The Halloween](images/wiki/the-halloween-icon-the-halloween.jpg)
![3 fotogramas de The Halloween (25%/50%/75% del video)](images/montages/the-halloween-montage-25-50-75.jpg)

- **Fecha (wiki):** October 27th, 2017  |  **Dificultad wiki:** 2.5★  |  **Duración:** 1:56  |  **Steam Perfect:** 38.6%
- **Canción:** Pista original (A menor, 105 BPM)  |  **Compositor/artista:** Zhenhua He  |  **BPM:** 105
- **Coronas (% del nivel):** 18%/27%/76%  |  **Color de la línea/paleta (wiki):** Lavender (or White in Ultra Mode)  |  **Momento del día:** Night
- **Tema:** Halloween: cementerio, calabazas, cueva oscura, esqueletos con trompetas
- **Gimmicks / diseño:** Casi a oscuras con luz de velas; tumbas que colapsan si no tapeas a tiempo; esqueletos con trompetas; primer nivel de festividad y con muchas entidades.
- **Dificultad y trampas:** La poca visibilidad es el reto: giros aparecen de la nada; la música sube de golpe a mitad y asusta; pasaje muy estrecho. La parte más difícil: 1ª corona (calabazas y troncos + cámara).
- **Video de gameplay:** [Dancing Line - The Halloween — SHAvibe](https://www.youtube.com/watch?v=n5G-lbstwSE)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Halloween

### 20. The Time

![Icono de The Time](images/wiki/the-time-icon-the-clock.jpg)
![3 fotogramas de The Time (25%/50%/75% del video)](images/montages/the-time-montage-25-50-75.jpg)
![Captura wiki de The Time](images/wiki/the-time-pg-0-1024the-beginning.jpg)
![Captura wiki de The Time](images/wiki/the-time-pg-the-clock.jpg)

- **Fecha (wiki):** October 27th, 2017  |  **Dificultad wiki:** 0.5★  |  **Duración:** 1:18  |  **Steam Perfect:** 71.7%
- **Canción:** Pista original (104.7 BPM; do menor→mi♭ menor→mi♭ mayor)  |  **Compositor/artista:** (no indicado en la página)  |  **BPM:** 104,7
- **Coronas (% del nivel):** 46%/78%/97%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Engranajes azules y relojes dorados sobre blanco
- **Gimmicks / diseño:** Rediseño extendido de The Beginning (tutorial con guía activada por defecto); relojes enormes tras ~20%; tubo giratorio al final; sonidos de reloj sobre la melodía; aparece el texto 'DANCING LINE' al final. Algunos jugadores lo llaman 'The Crystal V2' por su música.
- **Dificultad y trampas:** Muy fácil; la 2ª mitad mete obstáculos visuales y taps rápidos.
- **Video de gameplay:** [Dancing Line - The Beginning — SHAvibe](https://www.youtube.com/watch?v=VAyoOKmiWeI)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Time

### 21. The Maze

![Icono de The Maze](images/wiki/the-maze-icon-the-maze.jpg)
![3 fotogramas de The Maze (25%/50%/75% del video)](images/montages/the-maze-montage-25-50-75.jpg)
![Captura wiki de The Maze](images/wiki/the-maze-pg-greetings-from-dev-team.jpg)
![Captura wiki de The Maze](images/wiki/the-maze-pg-the-maze-icon.jpg)

- **Fecha (wiki):** November 29th, 2017  |  **Dificultad wiki:** 3★  |  **Duración:** 2:02  |  **Steam Perfect:** 36.9%
- **Canción:** Pista original, 135 BPM, sol menor  |  **Compositor/artista:** (no indicado)  |  **BPM:** 135
- **Coronas (% del nivel):** 35%/65%/100%  |  **Color de la línea/paleta (wiki):** Dark Red  |  **Momento del día:** Late Afternoon
- **Tema:** Templo maya/laberinto (atardecer)
- **Gimmicks / diseño:** 42 U-turns y 36 caídas (mayor número en su momento); cámara que gira constantemente; caminos que cambian; niebla; 2 finales (final secreto: al terminar, girar a la izquierda en lugar de entrar a la pirámide lleva a una pared con mensaje/foto del equipo).
- **Dificultad y trampas:** Hay 2 caminos pero solo 1 termina; la línea a veces gira sola en dirección contraria; hay speedruns <1 min.
- **Video de gameplay:** [Dancing Line - The Maze — SHAvibe](https://www.youtube.com/watch?v=zAQ3qcKS_B0)
- Otro video (Shorter way): [The Maze • Tricky ways & Line's Direction Glitch • Dancing Line — Tuan Nguyen](https://www.youtube.com/watch?v=rg_pQ21FO-I)
- Otro video (Current world record of speedrun(link)): [[REAL 100%] Dancing Line - The Maze Speedrun [NEW WORLD RECORD | 38.24 seconds!!!] — Jerry Nguyễn 0403](https://www.youtube.com/watch?v=9V6FTO9mcmw)
- Otro video (Current world record of speedrun(link)): [Dancing Line - The Maze Speedrun (46.847 seconds) Fastest Run  | SHA — SHAvibe](https://www.youtube.com/watch?v=6romAvs34Qc)
- Otro video (Current world record of speedrun(link)): [WORLD RECORD TIME?! The Maze - Dancing Line — Benztar](https://www.youtube.com/watch?v=oDqG3MTznLo)
- Otro video (Current world record of speedrun(link)): [The Maze • Speed-run: 55.53 seconds • Dancing Line — Tuan Nguyen](https://www.youtube.com/watch?v=BMT6mwuZIU8)
- Otro video (Loops): [The Maze bugs & loops | Dancing Line 2026 — Denny Fajar Winata](https://www.youtube.com/watch?v=biYBgm9s4Yo)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Maze

### 22. The Christmas Eve

![Icono de The Christmas Eve](images/wiki/the-christmas-eve-icon-the-christmas-eve.jpg)
![3 fotogramas de The Christmas Eve (25%/50%/75% del video)](images/montages/the-christmas-eve-montage-25-50-75.jpg)
![Captura wiki de The Christmas Eve](images/wiki/the-christmas-eve-pg-the-christmas-eve.jpg)

- **Fecha (wiki):** December 20th, 2017  |  **Dificultad wiki:** 3★  |  **Duración:** 2:08  |  **Steam Perfect:** 16.6%
- **Canción:** Pista original basada en 'Silent Night' (6/8, 140 BPM, sol mayor) y 'Jingle Bells' al final  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** 140
- **Coronas (% del nivel):** 38%/60%/100%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Navidad: bosque, trineo, pueblo, casa con regalos
- **Gimmicks / diseño:** Tras la 1ª corona la línea va en TRINEO a gran velocidad (primer cambio de velocidad, no oficial); cambia a 4/4 al acelerar; estrella que acompaña; muros invisibles; pantalla blanca a ~94% donde hay que tapear a la vez; humanos por primera vez (cubos).
- **Dificultad y trampas:** Trineo con muchos muros invisibles sorprende; ángulos de cámara; lag al final.
- **Video de gameplay:** [Dancing Line - The Christmas Eve — SHAvibe](https://www.youtube.com/watch?v=MR2463DVuqU)
- Otro video (Gameplay): [Dancing Line Facts - The Christmas Eve — Augy Productions](https://www.youtube.com/watch?v=CjnPtBdm4RY)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Christmas_Eve

### 23. The Savanna

![Icono de The Savanna](images/wiki/the-savanna-icon-the-savanna.jpg)
![3 fotogramas de The Savanna (25%/50%/75% del video)](images/montages/the-savanna-montage-25-50-75.jpg)
![Captura wiki de The Savanna](images/wiki/the-savanna-pg-the-savanna.jpg)

- **Fecha (wiki):** February 1st, 2018  |  **Dificultad wiki:** 1.5★  |  **Duración:** 2:25  |  **Steam Perfect:** 50.4%
- **Canción:** Pista original (85 BPM)  |  **Compositor/artista:** (no indicado)  |  **BPM:** 85
- **Coronas (% del nivel):** 19%/40%/69%  |  **Color de la línea/paleta (wiki):** Scarlet  |  **Momento del día:** Afternoon, Late afternoon
- **Tema:** Sabana africana, guiño a El Rey León
- **Gimmicks / diseño:** La cámara hace zoom in/out durante el nivel; elefantes y aldea visibles solo en widescreen; final con animales inclinándose ante leones en una roca.
- **Dificultad y trampas:** Camino directo pero estrecho; cámara lejana al inicio.
- **Video de gameplay:** [Dancing Line - The Savanna — SHAvibe](https://www.youtube.com/watch?v=kbTgT_DZZqk)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Savanna

### 24. The Valentines

![Icono de The Valentines](images/wiki/the-valentines-icon-the-valentines.jpg)
![3 fotogramas de The Valentines (25%/50%/75% del video)](images/montages/the-valentines-montage-25-50-75.jpg)
![Captura wiki de The Valentines](images/wiki/the-valentines-pg-apple-music.jpg)
![Captura wiki de The Valentines](images/wiki/the-valentines-pg-youtube.jpg)

- **Fecha (wiki):** February 12th, 2018  |  **Dificultad wiki:** 1.5★  |  **Duración:** 2:11  |  **Steam Perfect:** 41.4%
- **Canción:** "I Need A Love Story" (canción con letra)  |  **Compositor/artista:** Marta  |  **BPM:** —
- **Coronas (% del nivel):** 41%/69%/99%  |  **Color de la línea/paleta (wiki):** Light Pink, Dark Pink, Pink  |  **Momento del día:** —
- **Tema:** San Valentín, rosa; mesa, lago, puente aéreo con equipaje
- **Gimmicks / diseño:** A diferencia de All About Us, los taps siguen la música y no la letra; salto desde una mesa al primer tronco a ~24% (hay que tapear inmediatamente).
- **Dificultad y trampas:** Fácil; equipaje y ángulo de cámara tapan algo el camino.
- **Video de gameplay:** [Dancing Line - The Valentines (Marta - I need a love story) — SHAvibe](https://www.youtube.com/watch?v=twaKdObc59E)
- Otro video (Soundtrack(link)): [Marta - I Need a Love Story (song from Dancing Line) — Marta](https://www.youtube.com/watch?v=qus9Ga_SZwk)
- Otro video (Gameplay): [Dancing Line Facts - The Valentines — Augy Productions](https://www.youtube.com/watch?v=d1t-UjaLvVQ)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Valentines

### 25. The West

![Icono de The West](images/wiki/the-west-icon-the-west.jpg)
![3 fotogramas de The West (25%/50%/75% del video)](images/montages/the-west-montage-25-50-75.jpg)

- **Fecha (wiki):** March 16th, 2018  |  **Dificultad wiki:** 1★  |  **Duración:** 2:07  |  **Steam Perfect:** 41.6%
- **Canción:** Guitarra + voz masculina en teletransportes  |  **Compositor/artista:** Victor Mattos (voz)  |  **BPM:** —
- **Coronas (% del nivel):** 20%/60%/80%  |  **Color de la línea/paleta (wiki):** Lilac, Red, Bright Yellow, Orange  |  **Momento del día:** Day, Night
- **Tema:** Salvaje Oeste, día/noche
- **Gimmicks / diseño:** 4 teletransportes con apagón; transiciones de paisaje rápidas; la línea empieza a la izquierda; cañones que parecen sombreros.
- **Dificultad y trampas:** Camino directo; los apagones (volver con giros) confunden.
- **Video de gameplay:** [Dancing Line - The West — SHAvibe](https://www.youtube.com/watch?v=vQTQ6MfKqRo)
- **Fuente:** https://dancingline.fandom.com/wiki/The_West

### 26. The Faded - Alan Walker

![Icono de The Faded - Alan Walker](images/wiki/the-faded-alan-walker-icon-the-faded-alan-walker.jpg)
![3 fotogramas de The Faded - Alan Walker (25%/50%/75% del video)](images/montages/the-faded-alan-walker-montage-25-50-75.jpg)
![Captura wiki de The Faded - Alan Walker](images/wiki/the-faded-alan-walker-pg-0-1024the-faded8bit.jpg)
![Captura wiki de The Faded - Alan Walker](images/wiki/the-faded-alan-walker-pg-the-faded-8bit-remix.jpg)

- **Fecha (wiki):** March 23rd, 2018  |  **Dificultad wiki:** 3★  |  **Duración:** 3:22  |  **Steam Perfect:** —
- **Canción:** "Faded" (remix de Cheetah Mobile; sin lista de compositores adicional)  |  **Compositor/artista:** Alan Walker (original)  |  **BPM:** —
- **Coronas (% del nivel):** 18%/45%/81%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Ciudad futurista, placa base, corazón (checkpoint)
- **Gimmicks / diseño:** Nivel más largo (3:22); sección de placa base 24–45%; ciudad que aparece 45–81%; coronas muy separadas (18/45/81%); 'heart' checkpoints; eliminado en 2020 (quien lo compró lo conserva).
- **Dificultad y trampas:** Caminos muy estrechos; salto fácil de mistiming; lag en gama baja.
- **Video de gameplay:** [Dancing Line - The Faded (Alan Walker) — SHAvibe](https://www.youtube.com/watch?v=4FxD7L_eV4s)
- Otro video (Soundtrack): [Alan Walker - Faded — Alan Walker](https://www.youtube.com/watch?v=60ItHLz5WEA)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Faded_-_Alan_Walker

### 27. The Spring

![Icono de The Spring](images/wiki/the-spring-icon-the-spring.jpg)
![3 fotogramas de The Spring (25%/50%/75% del video)](images/montages/the-spring-montage-25-50-75.jpg)

- **Fecha (wiki):** April 23rd, 2018  |  **Dificultad wiki:** 0.5★  |  **Duración:** 1:24  |  **Steam Perfect:** 78%
- **Canción:** Pista original (52 BPM a la blanca, 2/2, re mayor)  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** 52
- **Coronas (% del nivel):** 17%/38%/70%  |  **Color de la línea/paleta (wiki):** Orange  |  **Momento del día:** Day
- **Tema:** Fin del invierno / primavera con niebla
- **Gimmicks / diseño:** Lento y muy ancho; niebla sube ~70–80%; muñeco de nieve al inicio; originalmente 2 coronas muy cercanas (luego separadas).
- **Dificultad y trampas:** Muy fácil; camino abierto y perdona errores.
- **Video de gameplay:** [Dancing Line - The Spring — SHAvibe](https://www.youtube.com/watch?v=-QTqtUKgyTA)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Spring

### 28. The Storm (Blues Remix)

![Icono de The Storm (Blues Remix)](images/wiki/the-storm-blues-remix-icon-the-storm-blues-remix.jpg)
![3 fotogramas de The Storm (Blues Remix) (25%/50%/75% del video)](images/montages/the-storm-blues-remix-montage-25-50-75.jpg)

- **Fecha (wiki):** April 23rd, 2018  |  **Dificultad wiki:** 1★  |  **Duración:** 2:04  |  **Steam Perfect:** 64.9%
- **Canción:** Remix blues (76 BPM, fa menor, shuffle 12/8)  |  **Compositor/artista:** Zhenhua He  |  **BPM:** 76
- **Coronas (% del nivel):** 33%/60%/99%  |  **Color de la línea/paleta (wiki):** White  |  **Momento del día:** Day/Night
- **Tema:** Ciudad tormentosa
- **Gimmicks / diseño:** Primer remix con ritmo/melodía distintos al original; 12 saltos; corredores de 1 bloque de ancho; islas flotantes tras la 2ª corona.
- **Dificultad y trampas:** Camino casi siempre dado (se ensanchó con guías); la profundidad de cámara hace caer en las islas.
- **Video de gameplay:** [Dancing Line - The Storm (Blues Remix) — SHAvibe](https://www.youtube.com/watch?v=4z7XhPsKMNU)
- Otro video (Soundtrack(link)): [Storm Evolution - Mottram [Stings] — Made My Day Music](https://www.youtube.com/watch?v=5R0FhKDIeoA)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Storm_(Blues_Remix)

### 29. Dream of Sky

![Icono de Dream of Sky](images/wiki/dream-of-sky-icon-dream-of-sky.jpg)
![3 fotogramas de Dream of Sky (25%/50%/75% del video)](images/montages/dream-of-sky-montage-25-50-75.jpg)
![Captura wiki de Dream of Sky](images/wiki/dream-of-sky-pg-screenshot-20181021-130037.jpg)

- **Fecha (wiki):** May 18th, 2018  |  **Dificultad wiki:** 1.5★  |  **Duración:** 2:10  |  **Steam Perfect:** 43.2%
- **Canción:** Pista original 3/4 do♯ menor  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** —
- **Coronas (% del nivel):** 18%/79%/98%  |  **Color de la línea/paleta (wiki):** Red  |  **Momento del día:** Day
- **Tema:** Cielo, nubes, globos, campo
- **Gimmicks / diseño:** Caminos que aparecen de golpe (gema 4 a 30%; globos blancos a 70%); sin suelo de referencia; cámara lenta; primer nivel con evento para desbloquear gratis (Robot); 2 remixes oficiales.
- **Dificultad y trampas:** Tras la 2ª corona el camino en el campo es poco claro → depende de la música.
- **Video de gameplay:** [Dancing Line - Dream of Sky — SHAvibe](https://www.youtube.com/watch?v=Np4yrwoMX8E)
- **Fuente:** https://dancingline.fandom.com/wiki/Dream_of_Sky

### 30. The Hip Hop Evolution

![Icono de The Hip Hop Evolution](images/wiki/the-hip-hop-evolution-icon-the-hip-hop-evolution.jpg)
![3 fotogramas de The Hip Hop Evolution (25%/50%/75% del video)](images/montages/the-hip-hop-evolution-montage-25-50-75.jpg)
![Captura wiki de The Hip Hop Evolution](images/wiki/the-hip-hop-evolution-pg-0-1024the-hip-hop.jpg)
![Captura wiki de The Hip Hop Evolution](images/wiki/the-hip-hop-evolution-pg-the-hip-hop-evolution.jpg)

- **Fecha (wiki):** June 20th, 2018  |  **Dificultad wiki:** 1★  |  **Duración:** 2:33  |  **Steam Perfect:** 51.1%
- **Canción:** ~93.5 BPM; D♭ mayor→E♭ menor→B♭ menor→do menor  |  **Compositor/artista:** (no indicado)  |  **BPM:** 93.5
- **Coronas (% del nivel):** 21%/44%/72%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Hip-hop: grafitis 'Dancing Line', breakdancers, trompetas y teclados que caen
- **Gimmicks / diseño:** Referencias a The Piano y The Basketball; flashes de color; a 70–80% la cámara mira a los 2 bailarines.
- **Dificultad y trampas:** Fácil; movimientos de cámara y flashes distraen.
- **Video de gameplay:** [Dancing line - The Hip Hop Evolution — SHAvibe](https://www.youtube.com/watch?v=oSKztXimuxQ)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Hip_Hop_Evolution

### 31. The Football

![Icono de The Football](images/wiki/the-football-icon-the-football.jpg)
![3 fotogramas de The Football (25%/50%/75% del video)](images/montages/the-football-montage-25-50-75.jpg)
![Captura wiki de The Football](images/wiki/the-football-pg-0-1024the-football.jpg)
![Captura wiki de The Football](images/wiki/the-football-pg-the-football.jpg)

- **Fecha (wiki):** July 6th, 2018  |  **Dificultad wiki:** 4★  |  **Duración:** 2:31  |  **Steam Perfect:** 32.8%
- **Canción:** Mayormente instrumental con cánticos y público  |  **Compositor/artista:** Eugene Milovanov  |  **BPM:** —
- **Coronas (% del nivel):** 38%/76%/100%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Fútbol/Copa del Mundo
- **Gimmicks / diseño:** Primer nivel con cámara que no sigue al jugador y primer TELETRANSPORTE real; varias líneas del mismo color (distractor); a 55–80% el jugador se ve en una TV (vista plana).
- **Dificultad y trampas:** Difícil seguir TU línea (usa skin que no cambie de color).
- **Video de gameplay:** [Dancing Line - The Football — SHAvibe](https://www.youtube.com/watch?v=XdB3nTdezw4)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Football

### 32. The Faded Original

![Icono de The Faded Original](images/wiki/the-faded-original-icon-the-faded-original.jpg)
![3 fotogramas de The Faded Original (25%/50%/75% del video)](images/montages/the-faded-original-montage-25-50-75.jpg)
![Captura wiki de The Faded Original](images/wiki/the-faded-original-pg-0-1024the-faded.jpg)
![Captura wiki de The Faded Original](images/wiki/the-faded-original-pg-the-faded-original.jpg)

- **Fecha (wiki):** July 27th, 2018  |  **Dificultad wiki:** 5★  |  **Duración:** 2:12  |  **Steam Perfect:** —
- **Canción:** Versión instrumental de 'Faded' (90 BPM, mi♭ menor)  |  **Compositor/artista:** Alan Walker (original)  |  **BPM:** 90
- **Coronas (% del nivel):** 25%/58%/100%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Gris monocromo con color súbito, montañas
- **Gimmicks / diseño:** Niebla + cámara lejana + camino estrecho; esquema monocromo↔color en 50%; booster que gira la línea solo; marcadores de % mal colocados.
- **Dificultad y trampas:** 5 taps rápidos seguidos; poco contraste con el fondo. Fue el nivel más difícil del juego (hasta Legend of Assassin).
- **Video de gameplay:** [Dancing Line - The Faded Original (Alan Walker) — SHAvibe](https://www.youtube.com/watch?v=-965fUYB0Fs)
- Otro video (Soundtrack(link)): [Alan Walker - Faded — Alan Walker](https://www.youtube.com/watch?v=60ItHLz5WEA)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Faded_Original

### 33. The Ugly Duckling

![Icono de The Ugly Duckling](images/wiki/the-ugly-duckling-icon-the-ugly-duckling.jpg)
![3 fotogramas de The Ugly Duckling (25%/50%/75% del video)](images/montages/the-ugly-duckling-montage-25-50-75.jpg)

- **Fecha (wiki):** August 10th, 2018  |  **Dificultad wiki:** 1★  |  **Duración:** 2.17  |  **Steam Perfect:** 52.6%
- **Canción:** Pista original 3/4 (do menor→si♭ menor→fa♯ menor)  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** —
- **Coronas (% del nivel):** 30%/50%/60%  |  **Color de la línea/paleta (wiki):** Grey, White  |  **Momento del día:** —
- **Tema:** Cuento de hadas (patito feo)
- **Gimmicks / diseño:** Ángulos de cámara bajos nuevos; troncos que aparecen de golpe tras la 3ª gema; alas de cisne bloquean la vista; música simplificada con menos beats.
- **Dificultad y trampas:** Lento, sin taps rápidos y camino ancho = fácil.
- **Video de gameplay:** [Dancing Line - The Ugly Duckling — SHAvibe](https://www.youtube.com/watch?v=c0V2XCOg_j0)
- Otro video (Trivia(link)): [Łukasz Michalski - The Ugly Duckling (Dancing Line OST) — Łukasz Michalski Composer](https://www.youtube.com/watch?v=eFquGV2ccsM)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Ugly_Duckling

### 34. The Legend of Assassin

![Icono de The Legend of Assassin](images/wiki/the-legend-of-assassin-icon-the-legend-of-assassin.jpg)
![3 fotogramas de The Legend of Assassin (25%/50%/75% del video)](images/montages/the-legend-of-assassin-montage-25-50-75.jpg)
![Captura wiki de The Legend of Assassin](images/wiki/the-legend-of-assassin-pg-0-1024the-fantasy.jpg)
![Captura wiki de The Legend of Assassin](images/wiki/the-legend-of-assassin-pg-the-legend-of-assassin.jpg)

- **Fecha (wiki):** August 29th, 2018  |  **Dificultad wiki:** 5★  |  **Duración:** 2:20  |  **Steam Perfect:** 15.2%
- **Canción:** 180 BPM, 4/4, fa mayor; influenciada por 'Wine Wars' (The Witcher 3)  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** 180
- **Coronas (% del nivel):** 29%/62%/100%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Asesino árabe medieval, guerra, dragones, gigantes de árbol
- **Gimmicks / diseño:** Cámara temblorosa y a ras de suelo; rutas-trampa más fáciles aparentes (~15%); sin pirámide; único nivel retirado temporalmente por bug.
- **Dificultad y trampas:** Secuencia famosa de 13 taps rápidos al final (hay una micro-pausa musical antes); las rutas trampa castigan seguir lo visual.
- **Video de gameplay:** [Dancing Line - The Legend of Assassin — SHAvibe](https://www.youtube.com/watch?v=VUSk05zPlWQ)
- Otro video (Soundtrack(link)): [08  Wine Wars - Blood and Wine - The Witcher 3 - Soundtrack — Epic Step](https://www.youtube.com/watch?v=LDpK8A1t-O0)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Legend_of_Assassin

### 35. The Despacito

![Icono de The Despacito](images/wiki/the-despacito-icon-the-despacito.jpg)
![3 fotogramas de The Despacito (25%/50%/75% del video)](images/montages/the-despacito-montage-25-50-75.jpg)
![Captura wiki de The Despacito](images/wiki/the-despacito-pg-0-1024the-despacito.jpg)
![Captura wiki de The Despacito](images/wiki/the-despacito-pg-the-despacito.jpg)

- **Fecha (wiki):** October 12th, 2018  |  **Dificultad wiki:** 4.5★  |  **Duración:** 1:58  |  **Steam Perfect:** —
- **Canción:** Remix instrumental de "Despacito"  |  **Compositor/artista:** Luis Fonsi & Daddy Yankee (original)  |  **BPM:** —
- **Coronas (% del nivel):** 37%/68%/100%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** México/playa/fiesta
- **Gimmicks / diseño:** Teletransportes, 'gente-cubo', fuegos artificiales; cámara cerca del suelo; eliminado en 2019 (quien lo compró lo conserva).
- **Dificultad y trampas:** Muchos taps rápidos y teletransporte que confunde.
- **Video de gameplay:** [Dancing Line - The Despacito — SHAvibe](https://www.youtube.com/watch?v=Jdlku5lG8Ug)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Despacito

### 36. The Halloween Puzzle

![Icono de The Halloween Puzzle](images/wiki/the-halloween-puzzle-icon-the-halloween-puzzle.jpg)
![3 fotogramas de The Halloween Puzzle (25%/50%/75% del video)](images/montages/the-halloween-puzzle-montage-25-50-75.jpg)

- **Fecha (wiki):** October 25th, 2018  |  **Dificultad wiki:** 2★  |  **Duración:** 2:04  |  **Steam Perfect:** 45.7%
- **Canción:** 116 BPM (voces 'la la la' y risas de niños)  |  **Compositor/artista:** (no indicado)  |  **BPM:** 116
- **Coronas (% del nivel):** 31%/72%/100%  |  **Color de la línea/paleta (wiki):** Indigo, Purple, Pink  |  **Momento del día:** Late Afternoon
- **Tema:** Halloween 'puzzle', vistas planas
- **Gimmicks / diseño:** Primer nivel con vistas planas (2D); camino ya trazado pero cubierto por niebla; la cámara a veces gira.
- **Dificultad y trampas:** Muy fácil con guía; lo difícil es la vista plana y las decoraciones.
- **Video de gameplay:** [Dancing Line - The Halloween Puzzle — Tuan Nguyen](https://www.youtube.com/watch?v=xN81BIbOS1A)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Halloween_Puzzle

### 37. The Alone - Alan Walker

![Icono de The Alone - Alan Walker](images/wiki/the-alone-alan-walker-icon-the-alone.jpg)
![3 fotogramas de The Alone - Alan Walker (25%/50%/75% del video)](images/montages/the-alone-alan-walker-montage-25-50-75.jpg)
![Captura wiki de The Alone - Alan Walker](images/wiki/the-alone-alan-walker-pg-0-1024the-alone.jpg)
![Captura wiki de The Alone - Alan Walker](images/wiki/the-alone-alan-walker-pg-the-alone.jpg)

- **Fecha (wiki):** November 17th, 2018  |  **Dificultad wiki:** 1.5★  |  **Duración:** 2:41  |  **Steam Perfect:** —
- **Canción:** "Alone" (original)  |  **Compositor/artista:** Alan Walker  |  **BPM:** —
- **Coronas (% del nivel):** 15%/30%/75%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Ciudad/cubo-gente/skateboards
- **Gimmicks / diseño:** Semi-teletransportes por flash blanco; paths de skate que se mueven al final.
- **Dificultad y trampas:** No tapear antes del teletransporte (choque instantáneo); partes sin sincronía.
- **Video de gameplay:** [Dancing Line - The Alone (Alan Walker) — Tuan Nguyen](https://www.youtube.com/watch?v=IyZiz-shBAw)
- Otro video (Soundtrack): [Alan Walker - Alone — Alan Walker](https://www.youtube.com/watch?v=1-xGerv5FOk)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Alone_-_Alan_Walker

### 38. The Racing

![Icono de The Racing](images/wiki/the-racing-icon-the-racing.jpg)
![3 fotogramas de The Racing (25%/50%/75% del video)](images/montages/the-racing-montage-25-50-75.jpg)
![Captura wiki de The Racing](images/wiki/the-racing-pg-race25.jpg)

- **Fecha (wiki):** December 8th, 2018  |  **Dificultad wiki:** 6★  |  **Duración:** 2:31  |  **Steam Perfect:** 23.7%
- **Canción:** Pista no documentada en la página  |  **Compositor/artista:** (no indicado)  |  **BPM:** —
- **Coronas (% del nivel):** 39%/45%/67%  |  **Color de la línea/paleta (wiki):** Orange  |  **Momento del día:** Day, Night
- **Tema:** Carreras: autos, público, podio
- **Gimmicks / diseño:** El único nivel sin camino visible por delante ni por detrás: hay que guiarse por los movimientos de los coches y el ritmo; 8 teletransportes; escenas con TV (sin línea); 1ª y 2ª corona muy juntas (39%/45%) y 3ª corona la más temprana (67%).
- **Dificultad y trampas:** El más difícil de la wiki (6★): cámara 'incómoda', coches confunden, muchos taps rápidos (patrón 5-3-5-3 tras la 1ª corona). La guía se añadió luego.
- **Video de gameplay:** [The Racing 100% - All gems and crowns (Dancing Line) — Papa Stalin is watching](https://www.youtube.com/watch?v=U3q4gubLMWY)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Racing

### 39. The Christmas Party

![Icono de The Christmas Party](images/wiki/the-christmas-party-icon-the-christmas.jpg)
![3 fotogramas de The Christmas Party (25%/50%/75% del video)](images/montages/the-christmas-party-montage-25-50-75.jpg)
![Captura wiki de The Christmas Party](images/wiki/the-christmas-party-pg-0-1024the-christmas.jpg)
![Captura wiki de The Christmas Party](images/wiki/the-christmas-party-pg-the-christmas.jpg)

- **Fecha (wiki):** December 19th, 2018  |  **Dificultad wiki:** 3★  |  **Duración:** 2:18  |  **Steam Perfect:** 28.4%
- **Canción:** 75 BPM, do mayor  |  **Compositor/artista:** (no indicado)  |  **BPM:** 75
- **Coronas (% del nivel):** 16%/33%/71%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Fiesta navideña; bosque vs montaña; elfos, regalos
- **Gimmicks / diseño:** A 40%: giro → ruta Montaña (muchas caídas) / sin giro → ruta Bosque (saltos muy altos); estrella que acompaña; bola de nieve golpea la cámara a 79%; final secreto del 2º aniversario.
- **Dificultad y trampas:** Camino estrecho; los efectos de estrellas tapan la vista; la ruta montaña es algo más fácil según la wiki.
- **Video de gameplay:** [Dancing Line - The Christmas Party [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=kgre7x2LKnQ)
- Otro video (Gameplay): [Dancing Line The Christmas Party | Facts and Trivias — Zutek 3134](https://www.youtube.com/watch?v=SmZCgXF3iU0)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Christmas_Party

### 40. The Earth (Color Remix)

![Icono de The Earth (Color Remix)](images/wiki/the-earth-color-remix-icon-the-earth-color-remix.jpg)
![3 fotogramas de The Earth (Color Remix) (25%/50%/75% del video)](images/montages/the-earth-color-remix-montage-25-50-75.jpg)
![Captura wiki de The Earth (Color Remix)](images/wiki/the-earth-color-remix-pg-0-1024the-earthdayremix.jpg)
![Captura wiki de The Earth (Color Remix)](images/wiki/the-earth-color-remix-pg-the-earth-color-remix.jpg)

- **Fecha (wiki):** December 19th, 2018  |  **Dificultad wiki:** 3★  |  **Duración:** 1:42  |  **Steam Perfect:** 41.3%
- **Canción:** Remix (120 BPM, si menor)  |  **Compositor/artista:** Zhenhua He  |  **BPM:** 120
- **Coronas (% del nivel):** 20%/40%/70%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Espacio: asteroide marrón, planetas, naves
- **Gimmicks / diseño:** Historia: una línea sale de su nave a salvar la Tierra de un asteroide; planetas a ~20%; tramo de asteroides con taps exactos; pasajes de 1 baldosa de ancho con colores parpadeantes.
- **Dificultad y trampas:** Cámara baja; obstáculos aparecen de golpe; los synths añaden notas que engañan.
- **Video de gameplay:** [Dancing Line - The Earth (Color Remix) [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=uHTkARb-uec)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Earth_(Color_Remix)

### 41. The End - Theo5970

![Icono de The End - Theo5970](images/wiki/the-end-theo5970-icon-why.jpg)
![3 fotogramas de The End - Theo5970 (25%/50%/75% del video)](images/montages/the-end-theo5970-montage-25-50-75.jpg)
![Captura wiki de The End - Theo5970](images/wiki/the-end-theo5970-pg-25d790d2-872c-4956-98d0-07cad7b80bdd.jpg)
![Captura wiki de The End - Theo5970](images/wiki/the-end-theo5970-pg-b5d63179-75ac-468d-92c1-6dd9532a5a4c.jpg)

- **Fecha (wiki):** January 9th, 2019  |  **Dificultad wiki:** 2.5★  |  **Duración:** 1:58  |  **Steam Perfect:** 28.7%
- **Canción:** "Null"/"World End" (125 BPM, mi menor)  |  **Compositor/artista:** theo5970 (también autor del nivel)  |  **BPM:** 125
- **Coronas (% del nivel):** 22%/50%/87%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Fan-made hecho oficial
- **Gimmicks / diseño:** La velocidad de la línea sube de 40% a ~70%; apagón en ~40% con camino que aparece de golpe; cámara que tiembla/gira; introduce los 'heart' checkpoints (corazón en caja de vidrio).
- **Dificultad y trampas:** El camino se forma justo delante; cámara posicionada para despistar.
- **Video de gameplay:** [Dancing Line - The End (theo5970) — SHAvibe](https://www.youtube.com/watch?v=cmq1xOQAoOo)
- Otro video (Gameplay): [Dancing Line(댄싱 라인) - The End (Fanmade) — theo music](https://www.youtube.com/watch?v=R_IS_oY0xr4)
- Otro video (Trivia(link)): [theo5970 - null (Extended) — theo music](https://www.youtube.com/watch?v=P9djrkfDZso)
- **Fuente:** https://dancingline.fandom.com/wiki/The_End_-_Theo5970

### 42. The Spring Festival

![Icono de The Spring Festival](images/wiki/the-spring-festival-icon-the-springfestival.jpg)
![3 fotogramas de The Spring Festival (25%/50%/75% del video)](images/montages/the-spring-festival-montage-25-50-75.jpg)
![Captura wiki de The Spring Festival](images/wiki/the-spring-festival-pg-springfestival.jpg)
![Captura wiki de The Spring Festival](images/wiki/the-spring-festival-pg-the-springfestival.jpg)

- **Fecha (wiki):** January 26th, 2019  |  **Dificultad wiki:** 5.5★  |  **Duración:** 1:44  |  **Steam Perfect:** 22.8%
- **Canción:** 180 BPM, 4/4, sol mayor  |  **Compositor/artista:** 赵梦泽simon (Simon Zhao)  |  **BPM:** 180
- **Coronas (% del nivel):** 26%/60%/83%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Año Nuevo Chino, dragón, rojo
- **Gimmicks / diseño:** En mitad del nivel pasa de giros a negras a corcheas (1/8); gema secreta en la parte del dragón (~62%: patear el balón); spam de taps 70–100%.
- **Dificultad y trampas:** 5.5★: caminos muy estrechos y obstáculos.
- **Video de gameplay:** [Dancing Line - The Spring Festival [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=r5pVY_MokW4)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Spring_Festival

### 43. The Ocean

![Icono de The Ocean](images/wiki/the-ocean-icon-the-oceansprite.jpg)
![3 fotogramas de The Ocean (25%/50%/75% del video)](images/montages/the-ocean-montage-25-50-75.jpg)

- **Fecha (wiki):** February 14th, 2019  |  **Dificultad wiki:** 1★  |  **Duración:** 1:37  |  **Steam Perfect:** 54.4%
- **Canción:** 80 BPM, 4/4, sol menor  |  **Compositor/artista:** Maek  |  **BPM:** 80
- **Coronas (% del nivel):** —  |  **Color de la línea/paleta (wiki):** Indigo Blue  |  **Momento del día:** —
- **Tema:** Océano tropical, fauna submarina
- **Gimmicks / diseño:** Primer nivel con portal que NO teletransporta; no es posible sin niebla; 6 saltos; ~40% peces nadando sobre rayas forman un pasillo muy estrecho.
- **Dificultad y trampas:** Caminos anchos; en Android estaba mal sincronizado.
- **Video de gameplay:** [Dancing Line - The Ocean — SHAvibe](https://www.youtube.com/watch?v=11CzBKg6Txg)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Ocean

### 44. The Spring Lullaby

![Icono de The Spring Lullaby](images/wiki/the-spring-lullaby-icon-the-spring-lullaby.jpg)
![3 fotogramas de The Spring Lullaby (25%/50%/75% del video)](images/montages/the-spring-lullaby-montage-25-50-75.jpg)

- **Fecha (wiki):** February 27th, 2019  |  **Dificultad wiki:** 0.5★  |  **Duración:** 1:24  |  **Steam Perfect:** 68.6%
- **Canción:** Misma pista que The Spring (52 BPM)  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** —
- **Coronas (% del nivel):** 17%/38%/70%  |  **Color de la línea/paleta (wiki):** Orange  |  **Momento del día:** Day
- **Tema:** Rediseño de The Spring: hielo que se derrite, mariposas, cascada
- **Gimmicks / diseño:** Camino real que hay que seguir (no se puede 'practicar' fuera de él), más decoración; cámara se aleja a ~80% mostrando varios marcadores de % a la vez.
- **Dificultad y trampas:** Muy fácil (0.5★).
- **Video de gameplay:** [Dancing Line - The Spring Lullaby [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=O8QKV3d6MTY)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Spring_Lullaby

### 45. The Alley

![Icono de The Alley](images/wiki/the-alley-icon-thealley.jpg)
![3 fotogramas de The Alley (25%/50%/75% del video)](images/montages/the-alley-montage-25-50-75.jpg)

- **Fecha (wiki):** February 27th, 2019  |  **Dificultad wiki:** 1.5★  |  **Duración:** 1:51  |  **Steam Perfect:** 40.1%
- **Canción:** "Bluestone Alley" (de Piano Tiles 2)  |  **Compositor/artista:** Congfei Wei (魏琮霏)  |  **BPM:** 124
- **Coronas (% del nivel):** 21%/57%/99%  |  **Color de la línea/paleta (wiki):** Scarlet, Magenta, Palm Pink  |  **Momento del día:** Afternoon, Day
- **Tema:** Callejón, hadas/luces que acompañan, cueva
- **Gimmicks / diseño:** Primera canción de otro juego de Cheetah Mobile; al inicio el camino 'engaña' 3 veces antes del puente de tablas; rama de árbol que crece como camino; muro amarillo; el final entra a un castillo (sin pirámide).
- **Dificultad y trampas:** Taps a contratiempo; la cueva es algo más difícil.
- **Video de gameplay:** [Dancing Line - The Alley [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=rtaAQKTyEF4)
- Otro video (Soundtrack(link)): [Bluestone Alley: World Premiere with release of Piano Tiles 2 by Congfei Wei — Piano Tiles2](https://www.youtube.com/watch?v=o837_kFQZrs)
- Otro video (Trivia(link)): [Congfei Wei - Bluestone Alley [Original] — axiel7](https://www.youtube.com/watch?v=WepLh_e6Tns)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Alley

### 46. Colorful Dream of Sky

![Icono de Colorful Dream of Sky](images/wiki/colorful-dream-of-sky-icon-the-heaven-color.jpg)
![3 fotogramas de Colorful Dream of Sky (25%/50%/75% del video)](images/montages/colorful-dream-of-sky-montage-25-50-75.jpg)
![Captura wiki de Colorful Dream of Sky](images/wiki/colorful-dream-of-sky-pg-chamber-remix.jpg)

- **Fecha (wiki):** March 21st, 2019  |  **Dificultad wiki:** 2★  |  **Duración:** 1:40  |  **Steam Perfect:** —
- **Canción:** Dream of Sky más rápido (120 BPM)  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** 120
- **Coronas (% del nivel):** 18%/79%/98%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Dream of Sky recoloreado
- **Gimmicks / diseño:** Mismo nivel con música/ritmo más rápidos; pilares tapan camino ~23% (7 taps); eliminado en 2024 y reemplazado por Chamber Remix.
- **Dificultad y trampas:** Más rápido que el original.
- **Video de gameplay:** [Dancing Line - Dream Of Sky_color [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=_3yw6rlykgY)
- **Fuente:** https://dancingline.fandom.com/wiki/Colorful_Dream_of_Sky

### 47. The Cathedral (Rock Remix)

![3 fotogramas de The Cathedral (Rock Remix) (25%/50%/75% del video)](images/montages/the-cathedral-rock-remix-montage-25-50-75.jpg)
![Captura wiki de The Cathedral (Rock Remix)](images/wiki/the-cathedral-rock-remix-pg-epiccathedralrockremix.jpg)

- **Fecha (wiki):** April 3rd, 2019  |  **Dificultad wiki:** 3.5★  |  **Duración:** 2:22  |  **Steam Perfect:** 20.6%
- **Canción:** Remix rock (♩.=60 en 6/8, fa♯ menor)  |  **Compositor/artista:** (no indicado)  |  **BPM:** 60 → 180
- **Coronas (% del nivel):** 30%/55%/80%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Egipto/ruinas del desierto; faraones; jeroglíficos
- **Gimmicks / diseño:** Diseñado por diseñadores polacos; cámara muy temblorosa; llamas rojas a 25%; mismo coro que el original ~40%.
- **Dificultad y trampas:** Más fácil y corto que el original; camino confuso.
- **Video de gameplay:** [Dancing Line - The Cathedral (Rock Remix) [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=slDBBttmXs0)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Cathedral_(Rock_Remix)

### 48. The Easter

![Icono de The Easter](images/wiki/the-easter-icon-the-easter.jpg)
![3 fotogramas de The Easter (25%/50%/75% del video)](images/montages/the-easter-montage-25-50-75.jpg)
![Captura wiki de The Easter](images/wiki/the-easter-pg-screen-shot-2023-04-22-at-8-35-00-pm.jpg)
![Captura wiki de The Easter](images/wiki/the-easter-pg-easterday.jpg)

- **Fecha (wiki):** April 18th, 2019  |  **Dificultad wiki:** 1.5★  |  **Duración:** 1:35  |  **Steam Perfect:** 29.5%
- **Canción:** 80 BPM, sol mayor  |  **Compositor/artista:** Maek  |  **BPM:** 80
- **Coronas (% del nivel):** 33%/65%/87%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Alicia en el País de las Maravillas (fiesta del té, hongos, ajedrez)
- **Gimmicks / diseño:** Segundo nivel con portal que SÍ teletransporta; final entrando a un castillo; línea azul como el vestido de Alicia.
- **Dificultad y trampas:** Moderadamente fácil; ~50–60% algunas partes no sincronizan.
- **Video de gameplay:** [Dancing Line - The Easter [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=p1uSChv_SEs)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Easter

### 49. The Taurus

![Icono de The Taurus](images/wiki/the-taurus-icon-taurusv2.jpg)
![3 fotogramas de The Taurus (25%/50%/75% del video)](images/montages/the-taurus-montage-25-50-75.jpg)
![Captura wiki de The Taurus](images/wiki/the-taurus-pg-20taurus.jpg)
![Captura wiki de The Taurus](images/wiki/the-taurus-pg-dancing-line-2026-06-30-13-51-23.jpg)

- **Fecha (wiki):** May 16th, 2019  |  **Dificultad wiki:** 4★  |  **Duración:** 1:40  |  **Steam Perfect:** 24.3%
- **Canción:** 90 BPM, la menor  |  **Compositor/artista:** (no indicado)  |  **BPM:** 90
- **Coronas (% del nivel):** 22%/58%/86%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Signo zodiacal Tauro
- **Gimmicks / diseño:** Primer nivel con cámara extremadamente inclinada/invertida; la 3ª corona se recoge sin verla; íconos de corona hexagonal negros con rayas azules; diseñado por una sola persona.
- **Dificultad y trampas:** Cámara incómoda, camino estrecho, objetos que bloquean.
- **Video de gameplay:** [Dancing Line - The Taurus [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=q9OoM-kwUOU)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Taurus

### 50. The Exodus

![Icono de The Exodus](images/wiki/the-exodus-icon-exodusv2.jpg)
![3 fotogramas de The Exodus (25%/50%/75% del video)](images/montages/the-exodus-montage-25-50-75.jpg)

- **Fecha (wiki):** May 30th, 2019  |  **Dificultad wiki:** 2★  |  **Duración:** 2:30  |  **Steam Perfect:** 33.9%
- **Canción:** 145 BPM (4/4 y 3/4 alternados) → pulso 115 BPM en sección 6/8  |  **Compositor/artista:** (no indicado)  |  **BPM:** 145 → 115
- **Coronas (% del nivel):** 19%/57%/70%  |  **Color de la línea/paleta (wiki):** Cherry Red (old: Light Blue)  |  **Momento del día:** Late Afternoon
- **Tema:** Éxodo bíblico: Egipto, Moisés, zarza ardiente
- **Gimmicks / diseño:** Primer nivel con tema religioso; muchos efectos de partículas/escombros; giro a 18% invisible en algunos aspect ratios; teletransporte.
- **Dificultad y trampas:** Camino ancho pero ángulos de cámara súbitos y lag en gama media.
- **Video de gameplay:** [Dancing Line - The Exodus [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=_E6FeTfDLFI)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Exodus

### 51. The Basketball

![Icono de The Basketball](images/wiki/the-basketball-icon-the-basketballsprite.jpg)
![3 fotogramas de The Basketball (25%/50%/75% del video)](images/montages/the-basketball-montage-25-50-75.jpg)
![Captura wiki de The Basketball](images/wiki/the-basketball-pg-basketball.jpg)
![Captura wiki de The Basketball](images/wiki/the-basketball-pg-the-basketballsprite.jpg)

- **Fecha (wiki):** June 13th, 2019  |  **Dificultad wiki:** 4★  |  **Duración:** 2:25  |  **Steam Perfect:** 22.9%
- **Canción:** 140 BPM, 4/4, sol menor  |  **Compositor/artista:** 赵梦泽simon (Simon Zhao)  |  **BPM:** 140
- **Coronas (% del nivel):** 26%/48%/84%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Baloncesto, cartas/abstracto
- **Gimmicks / diseño:** El nivel con MÁS caídas; primer nivel con diamantes móviles; saltos grandes y caídas rápidas; cámara con inclinaciones y zoom extremos; baldosas que aparecen tarde; 2 rutas alternativas.
- **Dificultad y trampas:** Cámara engañosa, tramos muy estrechos; a ~60% la pista se atrasa un poco.
- **Video de gameplay:** [Dancing Line - The Basketball [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=HFZAIKMuFDY)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Basketball

### 52. The War

![Icono de The War](images/wiki/the-war-icon-thewar.jpg)
![3 fotogramas de The War (25%/50%/75% del video)](images/montages/the-war-montage-25-50-75.jpg)

- **Fecha (wiki):** July 17th, 2019  |  **Dificultad wiki:** 4★  |  **Duración:** 2:03  |  **Steam Perfect:** 24.5%
- **Canción:** 130 BPM, 4/4, re mayor  |  **Compositor/artista:** 赵梦泽simon (Simon Zhao)  |  **BPM:** 130
- **Coronas (% del nivel):** 25%/50%/80%  |  **Color de la línea/paleta (wiki):** Light blue, light green, Red  |  **Momento del día:** Day, Night, Foggy, Dawn (good ending)
- **Tema:** Guerra/paz, humo, explosiones, palomas
- **Gimmicks / diseño:** Dos finales: ruta izquierda (~10%, palomas) = final de paz; ruta derecha = bomba nuclear; efectos de sonido (primero); secuencias sostenidas de 1/16; cámara que tiembla mucho.
- **Dificultad y trampas:** Resistencia de taps; el humo y explosiones tapan; algunas partes no sincronizan.
- **Video de gameplay:** [Dancing Line - The War [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=fb7B5US43Rs)
- Otro video (Gameplay): [Differences you probably didn't notice in Dancing Line - The War — Zutek 3134](https://www.youtube.com/watch?v=DgXJSts65rs)
- **Fuente:** https://dancingline.fandom.com/wiki/The_War

### 53. The Amusement Park

![Icono de The Amusement Park](images/wiki/the-amusement-park-icon-the-park.jpg)
![3 fotogramas de The Amusement Park (25%/50%/75% del video)](images/montages/the-amusement-park-montage-25-50-75.jpg)

- **Fecha (wiki):** August 22nd, 2019  |  **Dificultad wiki:** 4.5★  |  **Duración:** 1:30  |  **Steam Perfect:** 20.6%
- **Canción:** 128 BPM, 4/4, sol mayor (estilo Future House)  |  **Compositor/artista:** Zhenhua He  |  **BPM:** 128
- **Coronas (% del nivel):** 30%/65%/92%  |  **Color de la línea/paleta (wiki):** Orange/Purple  |  **Momento del día:** Day, Evening
- **Tema:** Parque de diversiones, montañas rusas, parque acuático, acuario
- **Gimmicks / diseño:** Varias rutas (más con skin Clown: delfines/acuario); cameos de todas las skins; letras en tapas de cajas dicen DANCING LINE; si no tapeas al inicio entras a un autobús (huevo de Pascua).
- **Dificultad y trampas:** Se pone más difícil con el tiempo; en la parte acuática el sonido no sincroniza (sugerencia: ajustar sincronización a −0.03).
- **Video de gameplay:** [Dancing Line - The Amusement Park [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=2K-bMbHyttU)
- Otro video (Gameplay): [Dancing Line - The Amusement Park [HIDDEN PATHS] — Tuan Nguyen](https://www.youtube.com/watch?v=4S4n6A2d81w)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Amusement_Park

### 54. The Indian Journey

![Icono de The Indian Journey](images/wiki/the-indian-journey-icon-come-get-it.jpg)
![3 fotogramas de The Indian Journey (25%/50%/75% del video)](images/montages/the-indian-journey-montage-25-50-75.jpg)
![Captura wiki de The Indian Journey](images/wiki/the-indian-journey-pg-indianjourney.jpg)

- **Fecha (wiki):** September 26th, 2019  |  **Dificultad wiki:** 4★  |  **Duración:** 2:55  |  **Steam Perfect:** 15.2%
- **Canción:** Música reemplazada: iba a ser 'Come & Get It' (Selena Gomez), cancelada por licencias  |  **Compositor/artista:** (ver página)  |  **BPM:** —
- **Coronas (% del nivel):** 20%/58%/86%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** India, Taj Mahal al final, cueva con falsa gema roja
- **Gimmicks / diseño:** Humo de colores (se quita bajando calidad); 2 líneas de colores distintos; sin pirámide; sin guía.
- **Dificultad y trampas:** Cámara loca y humo; faro a 28% bloquea la línea; final parcialmente bajo el agua.
- **Video de gameplay:** [Dancing Line - The Indian Journey [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=z9kM_uFiirA)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Indian_Journey

### 55. The Romance

![Icono de The Romance](images/wiki/the-romance-icon-the-romance.jpg)
![3 fotogramas de The Romance (25%/50%/75% del video)](images/montages/the-romance-montage-25-50-75.jpg)
![Captura wiki de The Romance](images/wiki/the-romance-pg-screen-shot-2023-04-22-at-8-22-40-pm.jpg)
![Captura wiki de The Romance](images/wiki/the-romance-pg-lovestoryromance.jpg)

- **Fecha (wiki):** November 22nd, 2019  |  **Dificultad wiki:** 4★  |  **Duración:** 2:05  |  **Steam Perfect:** 15.7%
- **Canción:** 120 BPM, 4/4, fa mayor (saxofón)  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** 120
- **Coronas (% del nivel):** 29%/58%/86%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Romance; líneas acompañantes que bajan escaleras
- **Gimmicks / diseño:** Líneas acompañantes junto a la tuya; saxofón → taps rápidos síncopados; caminos falsos 44–57% que llevan a caída; un diamante móvil (~47%).
- **Dificultad y trampas:** Distinguir tu línea de las acompañantes; cámara lejana.
- **Video de gameplay:** [Dancing Line - The Romance [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=j7yQepmhUQQ)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Romance

### 56. The Third Anniversary

![Icono de The Third Anniversary](images/wiki/the-third-anniversary-icon-third-anniversary.jpg)
![3 fotogramas de The Third Anniversary (25%/50%/75% del video)](images/montages/the-third-anniversary-montage-25-50-75.jpg)
![Captura wiki de The Third Anniversary](images/wiki/the-third-anniversary-pg-bbb66ab5-493e-4a4b-a232-1f71c0be624e.jpg)
![Captura wiki de The Third Anniversary](images/wiki/the-third-anniversary-pg-the3rdanniversary.jpg)

- **Fecha (wiki):** January 16th, 2020  |  **Dificultad wiki:** 3.5★  |  **Duración:** 2:37  |  **Steam Perfect:** 19.7%
- **Canción:** 127 BPM, do menor (medley)  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** 127
- **Coronas (% del nivel):** 27%/61%/88%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Medley de niveles pasados (Peaceful Stagnation, The Piano, The Earth, The Mountains, Dream of Sky…)
- **Gimmicks / diseño:** Pirámide FALSA para cambiar de tema; saltos múltiples en cada beat; guía incluida; los ritmos cambian con cada sección.
- **Dificultad y trampas:** Muchos taps rápidos; en nieve el camino es más angosto; cámara tumbada en los saltos.
- **Video de gameplay:** [Dancing Line - The 3rd Anniversary [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=F48uzY3wrVw)
- Otro video (Trivia(link)): [Dancing Line - The Third Anniversary (Extended Soundtrack) — Gold Leaf](https://www.youtube.com/watch?v=jsyeeEHYOo0)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Third_Anniversary

### 57. The Video Game

![Icono de The Video Game](images/wiki/the-video-game-icon-the-video-game.jpg)
![3 fotogramas de The Video Game (25%/50%/75% del video)](images/montages/the-video-game-montage-25-50-75.jpg)
![Captura wiki de The Video Game](images/wiki/the-video-game-pg-static-assets-upload6251426572507103570.jpg)
![Captura wiki de The Video Game](images/wiki/the-video-game-pg-the-video-game-30.jpg)

- **Fecha (wiki):** January 16th, 2020  |  **Dificultad wiki:** 4★  |  **Duración:** 1:42  |  **Steam Perfect:** 24.3%
- **Canción:** 128 BPM, 4/4, sol menor  |  **Compositor/artista:** Maek  |  **BPM:** 128
- **Coronas (% del nivel):** 8%/39%/75%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Videojuego retro (Pac-Man, Tetris)
- **Gimmicks / diseño:** Marcadores de % invisibles; 1ª corona muy temprana (8%); líneas naranjas de neón; sin guía (solo Android).
- **Dificultad y trampas:** Cámara baja; tramo Pac-Man hasta Tetris requiere precisión con mucho desorden visual.
- **Video de gameplay:** [Dancing Line - The Video Game [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=B1MjsZWEX9Y)
- Otro video (Glitch): [Dancing Line [Out of Map Glitch]: The Video Game — Tito Dave 808](https://www.youtube.com/watch?v=nFQGZEKUrac)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Video_Game

### 58. The Samurai

![Icono de The Samurai](images/wiki/the-samurai-icon-thesamurailevelicon.jpg)
![3 fotogramas de The Samurai (25%/50%/75% del video)](images/montages/the-samurai-montage-25-50-75.jpg)
![Captura wiki de The Samurai](images/wiki/the-samurai-pg-.jpg)
![Captura wiki de The Samurai](images/wiki/the-samurai-pg-2.jpg)

- **Fecha (wiki):** April 2nd, 2020  |  **Dificultad wiki:** 3.5★  |  **Duración:** 1:55  |  **Steam Perfect:** 16.4%
- **Canción:** "Shameless Hustler" (Rolling Sky 2 OST), compás 8/8, con xiao  |  **Compositor/artista:** Maek  |  **BPM:** —
- **Coronas (% del nivel):** 7%/36%/79%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Japón: ninjas, pagodas, tejados
- **Gimmicks / diseño:** Primer nivel solo-iOS; 1ª corona a 7% (muy temprano); ninjas que se vuelven troncos; tejado fino; no seguir la melodía del xiao tras el tejado.
- **Dificultad y trampas:** Cámara torpe; algunos taps no sincronizan.
- **Video de gameplay:** [Dancing Line - The Samurai [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=lcAIcMGO3Ls)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Samurai

### 59. Faded - Easy Mode

![Icono de Faded - Easy Mode](images/wiki/faded-easy-mode-icon-20200421-172347.jpg)
![3 fotogramas de Faded - Easy Mode (25%/50%/75% del video)](images/montages/faded-easy-mode-montage-25-50-75.jpg)
![Captura wiki de Faded - Easy Mode](images/wiki/faded-easy-mode-pg-fadedeasy.jpg)

- **Fecha (wiki):** April 21st, 2020  |  **Dificultad wiki:** 1★  |  **Duración:** 3:22  |  **Steam Perfect:** —
- **Canción:** Igual que The Faded - Alan Walker  |  **Compositor/artista:** Alan Walker (original)  |  **BPM:** —
- **Coronas (% del nivel):** 24%/67%/85%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Versión fácil y gratis de Faded
- **Gimmicks / diseño:** Camino ancho; mismo trazado básico; eliminado en 2020.
- **Dificultad y trampas:** Muy accesible; vidrios rotos tapan la cámara.
- **Video de gameplay:** [Dancing Line - Faded - Easy Mode [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=Q4pT8pfI6ME)
- **Fuente:** https://dancingline.fandom.com/wiki/Faded_-_Easy_Mode

### 60. The Journey

![Icono de The Journey](images/wiki/the-journey-icon-journeyiconbgless.jpg)
![3 fotogramas de The Journey (25%/50%/75% del video)](images/montages/the-journey-montage-25-50-75.jpg)
![Captura wiki de The Journey](images/wiki/the-journey-pg-journey.jpg)
![Captura wiki de The Journey](images/wiki/the-journey-pg-journeyiconbgless.jpg)

- **Fecha (wiki):** November 16th, 2023  |  **Dificultad wiki:** 2★  |  **Duración:** 2:19  |  **Steam Perfect:** 39.1%
- **Canción:** 67 BPM, 4/4; do mayor→mi♭ menor (50%)→si mayor (80%)  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** 67
- **Coronas (% del nivel):** 36%/56%/82%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Agua, rocas, cueva y desierto
- **Gimmicks / diseño:** Primer nivel del regreso (2023); cambio de escena a ~48% (agua/rocas→desierto) y un tap pronto tras el fade-in; cámara muy dinámica con zoom.
- **Dificultad y trampas:** Estilo cambia de cuerdas a percusión; la cámara hacia abajo da 'ilusión de velocidad'.
- **Video de gameplay:** [Dancing Line 1st Level after revive, "The Journey"! Crossover of Lukasz and Dream of Sky desiger! — Noah 995S6](https://www.youtube.com/watch?v=rLtQYWCem-k)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Journey

### 61. The Wizard of Oz

![Icono de The Wizard of Oz](images/wiki/the-wizard-of-oz-icon-wizardofoziconv2.jpg)
![3 fotogramas de The Wizard of Oz (25%/50%/75% del video)](images/montages/the-wizard-of-oz-montage-25-50-75.jpg)
![Captura wiki de The Wizard of Oz](images/wiki/the-wizard-of-oz-pg-wizardofoz.jpg)
![Captura wiki de The Wizard of Oz](images/wiki/the-wizard-of-oz-pg-wizardofoziconv2.jpg)

- **Fecha (wiki):** January 25th, 2024 (iOS) / January 27th, 2024 (Android)  |  **Dificultad wiki:** 3.5★  |  **Duración:** 2:43  |  **Steam Perfect:** 14.8%
- **Canción:** 128 BPM, 4/4, la mayor  |  **Compositor/artista:** Łukasz Michalski  |  **BPM:** 128
- **Coronas (% del nivel):** 18%/52%/81%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** El Mago de Oz (cuento/película); línea rosa
- **Gimmicks / diseño:** Camino que cambia sin aviso; entre el Hombre de Hojalata y el Espantapájaros las líneas acompañantes giran cerca de la punta; gema 5: tap a la lata flotante (~25%) y luego al Hombre de Hojalata (~27%); ruta secreta del 7º aniversario por los puentes finales.
- **Dificultad y trampas:** No es muy difícil pero conviene ver un walkthrough.
- **Video de gameplay:** [Dancing Line - The Wizard of Oz [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=OoC8BEv_bls)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Wizard_of_Oz

### 62. The Space

![Icono de The Space](images/wiki/the-space-icon-screenshot-3734.jpg)
![3 fotogramas de The Space (25%/50%/75% del video)](images/montages/the-space-montage-25-50-75.jpg)
![Captura wiki de The Space](images/wiki/the-space-pg-screenshot-3734.jpg)
![Captura wiki de The Space](images/wiki/the-space-pg-the-space-official.jpg)

- **Fecha (wiki):** February 6th, 2024  |  **Dificultad wiki:** 3★  |  **Duración:** 2:55  |  **Steam Perfect:** 22.5%
- **Canción:** Remix de "Comptine d'un autre été, l'après-midi" (Yann Tiersen), la menor  |  **Compositor/artista:** Wooden (remix)  |  **BPM:** —
- **Coronas (% del nivel):** 24%/51%/81%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Espacio; nivel fan-made oficial
- **Gimmicks / diseño:** Primer nivel en la pestaña Creation; dificultad por ANCHO del camino: muy ancho (0–33%) → más fino con obstáculos densos (33–80%) → aún más fino; en 60–80% todo depende de taps rápidos; la 8ª gema pide esperar el cambio de cámara.
- **Dificultad y trampas:** Dificultad media.
- **Video de gameplay:** [Dancing Line - The Space [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=WGj-02ikhu8)
- Otro video (Soundtrack(link)): [Yann Tiersen - Comptine d`un autre ete - l`apres-midi — Iain Hemstock](https://www.youtube.com/watch?v=NvryolGa19A)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Space

### 63. The Loong

![3 fotogramas de The Loong (25%/50%/75% del video)](images/montages/the-loong-montage-25-50-75.jpg)
![Captura wiki de The Loong](images/wiki/the-loong-pg-leak1.jpg)
![Captura wiki de The Loong](images/wiki/the-loong-pg-loong-dragon.jpg)

- **Fecha (wiki):** May 21st, 2024  |  **Dificultad wiki:** 2.5★  |  **Duración:** 2:15  |  **Steam Perfect:** 25.3%
- **Canción:** 125 BPM, 4/4, do menor  |  **Compositor/artista:** Wang Xuezhou (王雪舟)  |  **BPM:** 125
- **Coronas (% del nivel):** 29%/61%/78%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Dragón chino, estilo tinta (blanco y negro)
- **Gimmicks / diseño:** Estética de pincelada: el camino negro se mezcla con el blanco (efecto de camino 'que se desvanece'); eventos de dragón sincronizados con taps rápidos (primer 10%); agua y botes en la parte media (Festival del Bote Dragón).
- **Dificultad y trampas:** Hay que memorizar la trayectoria porque faltan contrastes.
- **Video de gameplay:** [Dancing Line - The Loong [OFFICIAL] — Tuan Nguyen](https://www.youtube.com/watch?v=1qCcSFgJ8CU)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Loong

### 64. Dream of Sky (Chamber Remix)

![Icono de Dream of Sky (Chamber Remix)](images/wiki/dream-of-sky-chamber-remix-icon-color-chamber-remix.jpg)
![3 fotogramas de Dream of Sky (Chamber Remix) (25%/50%/75% del video)](images/montages/dream-of-sky-chamber-remix-montage-25-50-75.jpg)
![Captura wiki de Dream of Sky (Chamber Remix)](images/wiki/dream-of-sky-chamber-remix-pg-chamber-remix.jpg)
![Captura wiki de Dream of Sky (Chamber Remix)](images/wiki/dream-of-sky-chamber-remix-pg-chamber.jpg)

- **Fecha (wiki):** May 21st, 2024  |  **Dificultad wiki:** 2★  |  **Duración:** 2:11  |  **Steam Perfect:** 40.4%
- **Canción:** ~135 BPM (más lento), 3/4, mi mayor  |  **Compositor/artista:** 小陈x_chen (basado en Michalski)  |  **BPM:** 135
- **Coronas (% del nivel):** 18%/79%/98%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Dream of Sky con paleta atardecer
- **Gimmicks / diseño:** Reemplazó a Colorful Dream of Sky (mismo level data); primer nivel reemplazado por uno más calmado/lento.
- **Dificultad y trampas:** El ritmo más lento rompe la memoria muscular.
- **Video de gameplay:** [Dancing Line - Dream of Sky (Chamber Remix) — GP0108](https://www.youtube.com/watch?v=uzT7FvPCuwM)
- Otro video (Piano Line Video): [Demo Version of the Music of Dream of Sky (Chamber Remix) | Dancing Line — Dancing Line](https://www.youtube.com/watch?v=JVQJdIdJGpE)
- **Fuente:** https://dancingline.fandom.com/wiki/Dream_of_Sky_(Chamber_Remix)

### 65. The Mystery

![Icono de The Mystery](images/wiki/the-mystery-icon-steamthemystery.jpg)
![3 fotogramas de The Mystery (25%/50%/75% del video)](images/montages/the-mystery-montage-25-50-75.jpg)
![Captura wiki de The Mystery](images/wiki/the-mystery-pg-30.jpg)
![Captura wiki de The Mystery](images/wiki/the-mystery-pg-cuplikan-layar-2026-05-21-164011.jpg)

- **Fecha (wiki):** June 1, 2026 (Steam: 31 May 2026)  |  **Dificultad wiki:** 3★  |  **Duración:** 2:01  |  **Steam Perfect:** 19.3%
- **Canción:** 120 BPM, 4/4, mi menor  |  **Compositor/artista:** Chronos (ChronosAeon)  |  **BPM:** 120
- **Coronas (% del nivel):** 20%/63%/100%  |  **Color de la línea/paleta (wiki):** —  |  **Momento del día:** —
- **Tema:** Pasillos de piedra oscuros
- **Gimmicks / diseño:** Lanzado con la versión de Steam (2026); estaba planeado como fan-level oficial en 2019 pero se canceló; marcador 100% y fuente distinta (como The Crystal); paredes que se mueven justo antes de la línea.
- **Dificultad y trampas:** Ritmos a contratiempo y caminos que se confunden con el entorno oscuro.
- **Video de gameplay:** [Dancing Line - The Mystery (Official) — The Wizard Royal](https://www.youtube.com/watch?v=e0v54Q9-Qec)
- **Fuente:** https://dancingline.fandom.com/wiki/The_Mystery

---

## 6. Sincronía música ↔ nivel (el corazón del género)

> Los datos de esta sección salen de las páginas de cada nivel en la wiki (ver fichas de la sección 5). Lo que no está en una fuente se marca **[Inferencia]**.

### 6.1 Principio base
- El juego se vende como "la música es la clave que te guía" (descripción de la App Store, ver Sección 2). El jugador no ve un mapa; **los toques del jugador son las notas**. Cada giro (tap) debe caer en un evento musical audible: melodía, percusión o un acento.
- El camino por delante a veces no se ve (aparece una fracción de segundo antes de pisarlo: *The Desert*; se "forma" al ritmo: *The Piano* 60–80%, *The Chaos* 42–50%; *The End*). Ahí **el oído sustituye a la vista** y el diseñador cuenta con que el jugador toque con la música.
- **[Inferencia]** Lo normal es que cada tap caiga sobre un evento musical; cuando el diseño pide taps fuera del ritmo (p. ej. las gemas de *The Plains*, que obligan a "salirse del ritmo"), la wiki lo señala como lo difícil.

### 6.2 ¿A qué elemento de la canción se atan los giros?
| Estrategia | Ejemplos documentados en la wiki |
|---|---|
| Seguir la melodía principal | *The Desert* 5–30% (melodía), luego pasa a seguir los tambores (~33%) y vuelve a melodía con 3 taps rápidos (~37%); *The Samurai* tras el tejado "no seguir la melodía del xiao"; *The Forgotten Haven* (fan) giros en las notas más agudas del piano |
| Seguir la percusión | *The Legend of Assassin* (perseguir la percusión para las gemas); *The Desert* ~33% |
| Pulso regular (negras) | *The Beginning* ("solo taps a negras") |
| Corcheas (1/8) / semicorcheas (1/16) | *The Chaos* (ritmo de corcheas), *The Spring Festival* (cambia de negras a corcheas a mitad), *The War* (secuencias sostenidas de 1/16) |
| Contratiempo / síncopa | *The Mystery* (ritmos a contratiempo) |
| Micro-pausa musical antes de ráfaga | *The Legend of Assassin*: secuencia de 13 taps rápidos al final, precedida por una micro-pausa |
| Cambio de instrumento ⇒ cambio de patrón | *The Cathedral* (piano→órgano en su 2º tramo); *The Sailor's Tale* (22–33%: sostener el patrón de las cuerdas) |

### 6.3 Compás y tempo (datos de la tabla, no inventados)
- Mayoría de niveles en 4/4. Excepciones documentadas en las fichas: 6/8 (*The Chaos*, *The Crystal*, *The Mountains*, *The Chinese Garden*, *The Sailor's Tale*), 5/4 (*The Cathedral*, único), y varios niveles con compases ternarios o compuestos citados en cada ficha (p. ej. 12/8, 3/4, 2/2 y 8/8 en algunos — ver ficha de cada nivel).
- **Cambios de tempo dentro del nivel:** *The Chaos* 136→144 BPM al final (por eso su % de "Perfect" en Steam es bajo); *The Sailor's Tale* 190→180 BPM (48%) ("aceleración inversa"); *The Earth Color Remix* tiene 100 o 120 BPM según la fuente [Incierto].
- **Relación BPM ↔ dificultad (cálculo propio con la tabla maestra, n = 49 niveles con BPM y ★ conocidos):**

| Banda de BPM | Niveles | Dificultad media (★ wiki) |
|---|---|---|
| < 90 | 9 | 1.67 |
| 90–119 | 13 | 2.38 |
| 120–139 | 19 | 2.89 |
| ≥ 140 | 8 | 4.25 |

  **[Inferencia]** A más BPM, los taps están más juntos y la tolerancia baja; el BPM es el mejor predictor simple de dificultad en el corpus. No es causalidad: los niveles de 140+ BPM también tienen caminos más estrechos y cámaras más agresivas.

### 6.4 Cambios en el mundo disparados por la música
Elementos que se mueven con el pulso (la wiki los describe en las fichas):
- *The Desert*: cubos naranja que "rebotan" al ritmo en el foso (20–30%); plantas que brotan (30–40%).
- *The Piano*: las teclas se hunden con cada tap; el icono hunde martillos al ritmo de la vista previa.
- *Peaceful Stagnation* (Through The Fog!): bloques azules que suben y bajan "según la música".
- **[Inferencia]** Estos "latidos" sirven de metrónomo visual que el jugador usa sin saberlo; el diseñador los pone en secciones donde el camino es largo y sin referencias.

### 6.5 Secciones de la canción → "piezas" de nivel
Patrón repetido (observable en las fichas):
1. **Intro** (0–20%): camino ancho, pocos taps, el entorno se presenta (*The Space*: muy ancho de 0 a 33%).
2. **Primera estrofa/progresión** (20–45%): primera corona (mediana del corpus ≈ 26%), primer set-piece (puente falso, tronco, calabazas).
3. **Puente/cambio de textura** (45–65%): cambio de paleta/instrumento/cámara; segunda corona (mediana ≈ 58%). Ejemplos: *The Desert* apagón+cambio de paleta antes de 60%; *The Faded Original* monocromo↔color a 50%.
4. **Clímax/drop** (65–90%): más taps, caminos más estrechos, cámara más agresiva; tercera corona (mediana ≈ 92%).
5. **Coda** (90–100%): suele relajarse (*The Earth* 79–100% es lo más fácil; *The Halloween* termina tranquilo) o hacer una última trampa (*The Desert*: exactamente 8 taps antes de la pirámide; *The Autumn*: NO tapear al final para obtener 100%).

### 6.6 Fake-outs sonoros y visuales
- **Pirámide falsa** (*The Desert*, *The Third Anniversary*) tras un apagón: el jugador cree que acabó, pero el nivel sigue.
- **Giro oculto en apagón** (*The Desert*): si giras a la derecha en el apagón, la línea gira sola a la izquierda al volver la luz.
- **Rutas-trampa más fáciles aparentes** (*The Legend of Assassin* ~15%), **caminos falsos** (*The Chaos*, *The Autumn*, *The Plains*): castigan "seguir lo visual".
- **Finales alternativos**: *The Maze* (girar a la izquierda en vez de entrar a la pirámide), *The War* (ruta izquierda ~10% = paz; derecha = bomba), *The Christmas Party* y *The Wizard of Oz* (huevos de pascua por no entrar a la pirámide, según sus páginas).

### 6.7 Cámara y sonido
- **[Inferencia]** Por defecto la cámara sigue a la línea desde un ángulo 3/4 elevado (se ve en todos los fotogramas). Excepciones que sirven de "instrumentos": *The Chinese Garden* (primer nivel con cámara independiente que se mece y anticipa el camino), *The Earth* (se inclina y curva como globo giratorio), *The Maze* (gira constantemente), *The Legend of Assassin* (a ras de suelo y temblorosa), *The War* (tiembla con las explosiones), *The Racing* (sin camino visible; escenas con TV).
- **Efectos de sonido sobre la música**: *The War* fue el primer nivel con efectos de sonido (explosiones) además de la música.

### 6.8 Sincronización técnica en el juego y en herramientas de fans
- El juego tiene un ajuste de **sincronización de audio (−1 a 1)** y niveles de calidad gráfica (ver Sección 3); hay quejas de desincronía en Android y en dispositivos lentos (p. ej. *The Ocean*, lag en *The Sailor's Tale* y *The Faded*).
- Las plantillas de fans (Sección 10) construyen el camino **a partir de los instantes de cada tap** y usan **tiempo de audio (dspTime)** para disparar eventos; añaden un **offset de audio** configurable y permiten importar mapas de ritmo de osu! (.osu) y Arcaea (.aff). **[Inferencia]** Es la forma más fiable de que un nivel nuevo "suene" bien: partir del archivo de audio y de los timestamps de los toques, no al revés.

---

## 7. Estructura y ritmo (pacing) de un nivel

### 7.1 Forma típica (datos derivados de la tabla maestra)
- Duración: de 0:25 (*The Beginning*, tutorial) a 3:22 (*The Faded*); la mediana de los niveles de campaña ronda **2:03**; no depende de la dificultad (fácil ≈ 2:04, medio ≈ 2:03, difícil ≈ 2:04 de mediana).
- Coronas (checkpoints): por convención 3 por nivel; posición media del corpus **≈ 26% / 58% / 92%**. Los niveles difíciles mueven la 3ª corona más tarde (mediana 87% fácil, 92% medio, 96% difícil), es decir: *el final difícil queda sin checkpoint cercano*.
- Gemas: 10 por nivel y 3 coronas. En *The Piano* no hay rutas especiales para gemas; en otros obligan a rutas más estrechas o desvíos (*The Plains*, *The Mountains*, *The Chaos* gema 7 con atajo).
- Marcadores de % cada 10% dentro del mundo (se usan como objetos de escenografía; el de 100% sólo en *The Crystal* y *The Mystery*).
- Pirámide final en casi todos (12 niveles no la tienen: *The Football*, *The Faded Original*, *The Legend of Assassin*, *The Christmas Party*, *The Spring Festival*, *The Alley*, *The Easter*, *The Basketball*, *The War*, *The Amusement Park*, *The Indian Journey*, *The Samurai*).

### 7.2 Curvas de tensión documentadas
| Nivel | Curva |
|---|---|
| *The Chaos* | Fácil al inicio → pico desde ~10% → camino "formándose" 42–50% → muy estrecho 60–100%, con subida de BPM final |
| *The Cathedral* | 9 taps rápidos a 20%; camino estrecho 45–60%; ráfagas a 60–80%; >80% decenas de taps (14 ruta de gemas, 24 normal) |
| *The Earth* | Pico en 66–78% (piedras); 79–100% el tramo más fácil (bajada de tensión final) |
| *The Sailor's Tale* | Difícil hasta bajar del barco; luego más fácil (tempo decrece) |
| *The Space* | Dificultad por ancho de camino en tres escalones (0–33 muy ancho, 33–80 más fino, 80–100 aún más fino) |
| *The Piano* | Muy ancho al inicio; 60–80% el camino se forma al ritmo; final apacible dentro de las teclas |
| *The Plains* | Fácil en general; muertes concentradas en el tronco de 24% y el puente falso |

### 7.3 Principios de ritmo observables
1. **Enseñar → probar → girar la regla → combinar.** *The Beginning* enseña con negras; niveles posteriores introducen una mecánica por nivel: salto (*The Cathedral*), cámara independiente (*The Chinese Garden*), U-turns (*The Maze*), teletransporte (*The Sailor's Tale*, *The Racing*), corazón-checkpoint (*The End*), efectos de sonido (*The War*), vistas planas (*The Halloween Puzzle*).
2. **Aviso antes de la ráfaga.** La ráfaga de 13 taps de *The Legend of Assassin* va precedida de una micro-pausa musical (wiki). **[Inferencia]** Conviene avisar con la música antes de una ráfaga y dar un tramo más ancho después (como el final fácil de *The Earth*).
3. **Checkpoint antes del muro.** La corona se coloca justo antes del tramo que más mata (*The Halloween* 1ª corona: la parte más difícil). **[Inferencia]** Las coronas separadas (18/45/81 en *The Faded*) hacen que el nivel se perciba largo y justo.
4. **Cierre con firma.** Pirámide o desenlace temático (palomas de *The War*, "DANCING LINE" al final de *The Beginning*).

---

## 8. Dificultad: cómo se construye y cómo se mide

### 8.1 Dos fuentes de medida (no oficiales ni oficiales)
- **Estrellas de la wiki** (0.5 a 6; no oficial, consenso de editores). Contradicciones entre infobox y tabla en *The Cathedral* (5 vs 4.5), *The Faded Original* y *The Legend of Assassin* (5 vs 6) → se usa la tabla de la wiki "Levels" y se marca [Incierto].
- **% de "Perfect" en Steam** (57 niveles): proxy empírico. **Correlación entre ★ wiki y % Steam: r = −0.81 (n = 57)** (cálculo propio): ambas medidas coinciden en el orden. Más ★ ⇒ menos jugadores con Perfect.

### 8.2 Palancas de dificultad (qué hace difícil un nivel)
| Palanca | Ejemplos |
|---|---|
| Tempo alto / taps densos | *The Chaos*, *The Chinese Garden* (148 BPM), *The Racing* (patrón 5-3-5-3), *The Spring Festival* (spam 70–100%) |
| Camino estrecho | *The Space* 33–100%, *The Faded*, *The Faded Original*, *The Spring Festival* |
| Información oculta/tardía | *The Desert* (camino aparece al pisar), *The Chaos*, *The End*, *The Mystery*, *Visions of Tragedy* (TTF) |
| Cámara hostil | *The Racing* ("incómoda"), *The Samurai* (torpe), *The Earth*, *The Legend of Assassin* |
| Desorden visual | *The Earth*, *The War* (humo), *The Halloween* (oscuridad) |
| Engaño de rutas | *The Autumn*, *The Plains*, *The Legend of Assassin* |
| Resistencia | *The War* (1/16 sostenidas), *The Cathedral* (24 taps) |
| Cambios de tempo | *The Chaos*, *The Sailor's Tale* |
| Gemas que obligan a salirse del ritmo | *The Plains*, *The Mountains*, *The Chaos* |

### 8.3 Escalada a lo largo del tiempo
- Los primeros niveles (2016–2017) son mayormente 0.5–2★ (*The Winter* 1★, *The Piano* 0.5★, *The Time* 0.5★) con picos esporádicos (*The Chaos* 4.5★, *The Cathedral* 4.5★, *The Chinese Garden* 5.5★).
- Después de *The Faded Original*/*The Legend of Assassin* (≈5–6★), el estudio sube el tope con *The Racing* (6★). Con los años aparecen **ayudas**: línea-guía (desde la actualización de Racing), **Easy Mode** (*Faded - Easy Mode*), checkpoints "heart" (*The End*), alternativas de camino más ancho.
- **Parches post-lanzamiento** documentados: caminos más anchos en *The Piano* y guías añadidas en *The Cathedral*. Moraleja de diseño: **el nivel se "afina" con datos de jugadores** (la wiki y Steam lo registran).

### 8.4 Puntos de muerte clásicos (muy citados por jugadores)
*The Plains* tronco 24% y puente falso tras 20%; *The Desert* final de 8 taps; *The Chaos* 42–50%; *The Cathedral* 20% y >80%; *The Earth* piedras 66–78%; *The Halloween* 1ª corona; *The Legend of Assassin* 13 taps; *The Racing* tras la 1ª corona; *The Maze* confusión de U-turns.

### 8.5 Quejas frecuentes (señal de qué NO hacer)
- Desincronía de audio en algunos dispositivos y lag (*The Ocean*, *The Sailor's Tale*, *The Faded*).
- Guías ausentes en niveles raros (*The Racing* antes de la actualización).
- Contraste insuficiente (*The Faded Original*, *The Mystery*).
- Cámara que oculta el camino sin dar pista musical.

---

## 9. Dirección de arte y diseño visual

### 9.1 Estilo general
- **Low-poly plano**, de bloques; sombras simples; los **marcadores de % son objetos del mundo** (wiki: "Percentage Markers"), no sólo texto superpuesto. La wiki y reseñas lo describen como "blocky"; una reseña de Steam lo llama "low poly desactualizado" (opinión).
- La **línea** es un cubo cuyo rastro es el hilo conductor; su **color cambia por nivel** (campo "color" de la infobox, ver fichas). Cada nivel tiene un **icono** propio (ver imágenes de cada ficha) y paleta propia.
- **Un nivel = un tema/lugar reconocible** + una paleta de 2–4 colores + un momento del día.

### 9.2 Paletas y momento del día (de la infobox)
Se encuentran en cada ficha (campo "Color de la línea/paleta" y "Momento del día"). Patrones observables:
- Paleta restringida por tema (*The Chaos*: solo colores cálidos).
- Niveles oscuros o de baja visibilidad (*The Halloween*, *The Mystery*, *Visions of Tragedy*) usan luz puntual (velas en *The Halloween*; minas verdes brillantes y gas en *Visions of Tragedy*) para guiar la vista.
- **Cambios de paleta a mitad de nivel** como puntuación musical (*The Desert*, *The Faded Original*).

### 9.3 Elementos recurrentes
- **Seguidores/guías luminosas** (cubos de energía, luces tipo farolas en *Storm of Anger*).
- **Obstáculos que "reaccionan"**: pilares que suben/bajan, plantas que brotan, tablas que se hunden.
- **Transiciones**: apagón (*The Desert*), pirámide falsa, caída a otra plataforma (*Winter of Doubt*).
- **Marcadores % integrados en el decorado** (p. ej. en un bloque verde, una cascada o la entrada de un túnel en *Lake of Opportunity*; ver más ejemplos en las páginas de la wiki).
- **Texto "DANCING LINE" como firma** (*The Beginning*, *Hip Hop Evolution*, *Amusement Park*).

### 9.4 Iluminación y calidad gráfica
- Niveles de calidad (Low/High/Ultra); sombras sólo en Ultra (iOS) según la wiki; la calidad cambia la legibilidad (*The Halloween*, *The Racing*).
- **[Inferencia]** Para legibilidad: contraste alto entre camino y fondo (el problema de *The Faded Original* y *The Mystery*), y una luz o color único que marque "dónde mirar" en secciones oscuras.

### 9.5 Cámara (cinematografía)
- La cámara anticipa giros y puede inclinar/rotar como un tercer instrumento (ver 6.7).
- Los niveles recientes (*The Space*, *The Mystery*) utilizan **cambios de cámara como evento** (la 8ª gema de *The Space* pide esperar el cambio de cámara).

---

## 10. Comunidad, niveles de fans y herramientas

### 10.1 Dancing Line Community Edition (DLCE)
- Edición de comunidad con niveles creados por fans (aparecen en la wiki como "Levels released in …" + categoría DLCE). La wiki enlaza videos en YouTube (ver Sección 11/14). Creadores citados: GP0108, Max Studio, Winder Studio, Azure/Haru, Fractured (portes iOS), Theo5970 (autor de *The End*), etc.
- **Conversión oficial de fan-levels**: *The End* (Theo5970) se publicó como nivel oficial; *The Space* (Max Studio) fue el primer nivel de la pestaña "Creation"; *The Mystery* iba a ser fan-level oficial en 2019 y se publicó en 2026 con la versión de Steam (ver sus fichas).

### 10.2 Herramientas de fans (repositorios públicos en GitHub)
Las plantillas/herramientas revisadas (repositorios abajo) coinciden en la siguiente arquitectura (**útil para diseñar un nivel desde cero**):
1. **Road builder**: se da una lista de timestamps de tap; el generador crea segmentos rectos alternando dirección (izquierda/derecha) con longitud = velocidad × Δt y ancho configurable.
2. **Triggers** por tiempo o posición: salto, velocidad, teletransporte, muerte, cambio de dirección, niebla, cámara, eventos de entorno.
3. **Checkpoints**: guardan el estado (posición, tiempo de audio, cámara, triggers ya disparados) y restauran al revivir.
4. **Guidance boxes** (cajas de guía): objetos que indican dónde tocar.
5. **Importadores de beatmaps** (.osu, Arcaea .aff) para generar el camino a partir de un mapa de ritmo existente.
6. **Offset de audio** y reloj de audio (dspTime) para eliminar desincronía entre física y música.
- **[Inferencia]** Estos pasos son directamente imitables: para que Claude "diseñe un nivel", lo ideal es generar un **mapa temporal de taps** (JSON) + una **lista de eventos** y un **perfil de dificultad** (Sección 12).

Repositorios públicos revisados (por descripción/resultados de búsqueda; no se auditó el código línea a línea):
- https://github.com/LAM0578/Dancing-Line-Fanmade-Template (Unity; conversión chart→road, RoadDisplay, BeatlineDisplay, puntos de camino con tiempo y delta)
- https://github.com/Rhitomaic/DancingLineFanmadeTemplate (juego básico, checkpoints, gemas, cámara, triggers)
- https://github.com/nfr1e/dancinglinesamplerenewed (plantilla Unity con generación de línea guía y manejo de tiempo de la banda sonora)
- https://github.com/peifengfu/DLFM-Template y https://github.com/dogdie233/DancingLineFMSample (plantillas/ejemplos)
- https://github.com/meny2333/godot-line (GodotLine, para Godot)
- https://github.com/SoraSushi776/MaxDLFM-Template (plantilla "Max")

### 10.3 Otras comunidades
- Wiki en Fandom (fuente primaria de esta investigación; ver Sección 14), speedruns de *The Maze* (un video de 38.24 s titulado "nuevo récord mundial", ver Sección 11), glitches (fuera del mapa en *The Earth*, *The Cathedral*, *The Plains*), videos de "Facts" (Augy Productions) y comunidad china (chinadlrs.com; no se pudo abrir [Incierto]).
- **Steam**: el juego se publicó en Steam; hay reseñas que piden más ayudas y critican el estilo visual (opiniones, no hechos).


---

## 11. Videos por nivel (URL completas)

Títulos y autores vienen del endpoint público oEmbed de YouTube. "Gameplay" = video de recorrido completo enlazado por la wiki. No se descargaron los videos (YouTube bloqueó la herramienta de descarga; no se eludió); los fotogramas del informe provienen de las miniaturas/frames públicos de YouTube (`i.ytimg.com`). Un video marcado `[no disponible]` devolvió 404 al consultar su título.

| Nivel | Tipo | Título | Canal | URL |
|---|---|---|---|---|
| The Winter | Gameplay | Dancing Line - The Winter | Benztar | https://www.youtube.com/watch?v=OJfN6asIT0A |
| The Winter | Gameplay | Dancing Line - The Winter (Pre-Alpha) | Benztar | https://www.youtube.com/watch?v=1i9J2RNavdk |
| The Desert | Gameplay | Dancing Line - The Desert (Widescreen) | Benztar | https://www.youtube.com/watch?v=hoIPU6T8ynA |
| The Desert | Gameplay | Dancing Line - The Desert (Pre-Alpha) | Benztar | https://www.youtube.com/watch?v=pqKpT_6IPZQ |
| The Desert | Glitch 2 | Dancing Line - How to glitch the camera (The Desert) | Benztar | https://www.youtube.com/watch?v=HRw9yf7r5Io |
| The Storm | Gameplay | Dancing Line - The Storm | Benztar | https://www.youtube.com/watch?v=2Au_hR8lzog |
| The Storm | Gameplay | Dancing Line - The Storm (Pre-Alpha) | Benztar | https://www.youtube.com/watch?v=RvAeWeET9lo |
| The Beginning | Gameplay | Dancing Line - The Beginning (Original Version) | Benztar | https://www.youtube.com/watch?v=trN0eM64JMs |
| The Chaos | Gameplay | Dancing Line - The Chaos (Widescreen) | Benztar | https://www.youtube.com/watch?v=LWCXHy50inA |
| The Chaos | Glitch | Dancing Line - Fog Glitch (The Chaos) | Benztar | https://www.youtube.com/watch?v=KKHR_a9wMiU |
| The Piano | Gameplay | Dancing Line - The Piano | Benztar | https://www.youtube.com/watch?v=U8YT1HAWebY |
| The Piano | Trivia | Thomas Bergersen - Empire of Angels (Sun) | Two Steps From Hell | https://www.youtube.com/watch?v=izsjRpcgfmk |
| The Autumn | Gameplay | Dancing Line - The Autumn | Benztar | https://www.youtube.com/watch?v=V5iEfPWRSds |
| The Plains | Gameplay | Dancing Line - The Plains | Benztar | https://www.youtube.com/watch?v=E1PrMgnR_cs |
| The Plains | Gameplay | Dancing Line Facts - The Plains | Augy Productions | https://www.youtube.com/watch?v=kE-Q4a95TGE |
| The Plains | Glitch 1 | [PATCHED] Dancing Line - Out of map glitch (The Plains) | Benztar | https://www.youtube.com/watch?v=boPXJ0JcPmw |
| The Cathedral | Gameplay | Dancing Line - The Cathedral | Benztar | https://www.youtube.com/watch?v=esXakncXRB8 |
| The Cathedral | Glitch 1 | Dancing Line - Out of map glitch (The Cathedral) | Benztar | https://www.youtube.com/watch?v=h1ZnE58pLyg |
| The Cathedral | Glitch 2 | Dancing Line - Out of map glitch V2 (The Cathedral) | Benztar | https://www.youtube.com/watch?v=Tmy4V-aIhcM |
| The Cathedral | Glitch 3 | Dancing Line - No Fog Glitch (The Cathedral) | Benztar | https://www.youtube.com/watch?v=ykG4q1QuD6A |
| The Earth | Gameplay | Dancing Line - The Earth | Benztar | https://www.youtube.com/watch?v=fhuKIzKJ9_U |
| The Earth | Glitch | Dancing Line - Out of map glitch (The Earth) | Benztar | https://www.youtube.com/watch?v=XRQzledEBiA |
| The Crystal | Gameplay | Dancing Line - The Crystal | Benztar | https://www.youtube.com/watch?v=kz4dzO5UTT0 |
| The Crystal | Trivia | Łukasz Michalski - The Crystal (Dancing Line OST) | Łukasz Michalski Composer | https://www.youtube.com/watch?v=Cn2cCuw9kVk |
| The Winter (House Remix) | Gameplay | Dancing Line - The Winter (House Remix) | Benztar | https://www.youtube.com/watch?v=3nO_5WmkvCc |
| The Mountains | Gameplay | Dancing Line - The Mountains | Benztar | https://www.youtube.com/watch?v=tBfK5xjmwcU |
| The Chinese Garden | Gameplay | Dancing Line - The Chinese Garden | Benztar | https://www.youtube.com/watch?v=wST39kBKcf4 |
| The Beach (Dance Remix) | Gameplay | Dancing Line - The Beach (Dance Remix) | Benztar | https://www.youtube.com/watch?v=fCPsczC1xCc |
| The Plains (Reggae Remix) | Gameplay | Dancing Line - The Plains (Reggae Remix) | Benztar | https://www.youtube.com/watch?v=un8qi2UrTNo |
| The Sailor's Tale | Gameplay | Dancing Line - The Sailor's Tale | SHAvibe | https://www.youtube.com/watch?v=Z-Jp9GhLmkk |
| All About Us | Soundtrack | Marta - All About Us (song from Dancing Line) | Marta | https://www.youtube.com/watch?v=z2jaSl_SIAo |
| All About Us | Gameplay | Dancing Line - All About Us | SHAvibe | https://www.youtube.com/watch?v=U-U7oFs9lUc |
| The Halloween | Gameplay | Dancing Line - The Halloween | SHAvibe | https://www.youtube.com/watch?v=n5G-lbstwSE |
| The Time | Gameplay | Dancing Line - The Beginning | SHAvibe | https://www.youtube.com/watch?v=VAyoOKmiWeI |
| The Maze | Gameplay | Dancing Line - The Maze | SHAvibe | https://www.youtube.com/watch?v=zAQ3qcKS_B0 |
| The Maze | Shorter way | The Maze • Tricky ways & Line's Direction Glitch • Dancing Line | Tuan Nguyen | https://www.youtube.com/watch?v=rg_pQ21FO-I |
| The Maze | Current world record of speedrun | [REAL 100%] Dancing Line - The Maze Speedrun [NEW WORLD RECORD / 38.24 seconds!!!] | Jerry Nguyễn 0403 | https://www.youtube.com/watch?v=9V6FTO9mcmw |
| The Maze | Current world record of speedrun | Dancing Line - The Maze Speedrun (46.847 seconds) Fastest Run  / SHA | SHAvibe | https://www.youtube.com/watch?v=6romAvs34Qc |
| The Maze | Current world record of speedrun | WORLD RECORD TIME?! The Maze - Dancing Line | Benztar | https://www.youtube.com/watch?v=oDqG3MTznLo |
| The Maze | Current world record of speedrun | The Maze • Speed-run: 55.53 seconds • Dancing Line | Tuan Nguyen | https://www.youtube.com/watch?v=BMT6mwuZIU8 |
| The Maze | Loops | The Maze bugs & loops / Dancing Line 2026 | Denny Fajar Winata | https://www.youtube.com/watch?v=biYBgm9s4Yo |
| The Christmas Eve | Gameplay | Dancing Line - The Christmas Eve | SHAvibe | https://www.youtube.com/watch?v=MR2463DVuqU |
| The Christmas Eve | Gameplay | Dancing Line Facts - The Christmas Eve | Augy Productions | https://www.youtube.com/watch?v=CjnPtBdm4RY |
| The Savanna | Gameplay | Dancing Line - The Savanna | SHAvibe | https://www.youtube.com/watch?v=kbTgT_DZZqk |
| The Valentines | Soundtrack | Marta - I Need a Love Story (song from Dancing Line) | Marta | https://www.youtube.com/watch?v=qus9Ga_SZwk |
| The Valentines | Gameplay | Dancing Line - The Valentines (Marta - I need a love story) | SHAvibe | https://www.youtube.com/watch?v=twaKdObc59E |
| The Valentines | Gameplay | Dancing Line Facts - The Valentines | Augy Productions | https://www.youtube.com/watch?v=d1t-UjaLvVQ |
| The West | Gameplay | Dancing Line - The West | SHAvibe | https://www.youtube.com/watch?v=vQTQ6MfKqRo |
| The Faded - Alan Walker | Soundtrack | Alan Walker - Faded | Alan Walker | https://www.youtube.com/watch?v=60ItHLz5WEA |
| The Faded - Alan Walker | Gameplay | Dancing Line - The Faded (Alan Walker) | SHAvibe | https://www.youtube.com/watch?v=4FxD7L_eV4s |
| The Spring | Gameplay | Dancing Line - The Spring | SHAvibe | https://www.youtube.com/watch?v=-QTqtUKgyTA |
| The Storm (Blues Remix) | Soundtrack | Storm Evolution - Mottram [Stings] | Made My Day Music | https://www.youtube.com/watch?v=5R0FhKDIeoA |
| The Storm (Blues Remix) | Gameplay | Dancing Line - The Storm (Blues Remix) | SHAvibe | https://www.youtube.com/watch?v=4z7XhPsKMNU |
| Dream of Sky | Gameplay | Dancing Line - Dream of Sky | SHAvibe | https://www.youtube.com/watch?v=Np4yrwoMX8E |
| The Hip Hop Evolution | Gameplay | Dancing line - The Hip Hop Evolution | SHAvibe | https://www.youtube.com/watch?v=oSKztXimuxQ |
| The Football | Gameplay | Dancing Line - The Football | SHAvibe | https://www.youtube.com/watch?v=XdB3nTdezw4 |
| The Football | Trivia | [no disponible] |  | https://www.youtube.com/watch?v=pb-pvngpJCs |
| The Faded Original | Soundtrack | Alan Walker - Faded | Alan Walker | https://www.youtube.com/watch?v=60ItHLz5WEA |
| The Faded Original | Gameplay | Dancing Line - The Faded Original (Alan Walker) | SHAvibe | https://www.youtube.com/watch?v=-965fUYB0Fs |
| The Ugly Duckling | Gameplay | Dancing Line - The Ugly Duckling | SHAvibe | https://www.youtube.com/watch?v=c0V2XCOg_j0 |
| The Ugly Duckling | Trivia | [no disponible] |  | https://www.youtube.com/watch?v=EECGT_JJolk |
| The Ugly Duckling | Trivia | Łukasz Michalski - The Ugly Duckling (Dancing Line OST) | Łukasz Michalski Composer | https://www.youtube.com/watch?v=eFquGV2ccsM |
| The Legend of Assassin | Soundtrack | 08  Wine Wars - Blood and Wine - The Witcher 3 - Soundtrack | Epic Step | https://www.youtube.com/watch?v=LDpK8A1t-O0 |
| The Legend of Assassin | Gameplay | Dancing Line - The Legend of Assassin | SHAvibe | https://www.youtube.com/watch?v=VUSk05zPlWQ |
| The Despacito | Gameplay | Dancing Line - The Despacito | SHAvibe | https://www.youtube.com/watch?v=Jdlku5lG8Ug |
| The Halloween Puzzle | Gameplay | Dancing Line - The Halloween Puzzle | Tuan Nguyen | https://www.youtube.com/watch?v=xN81BIbOS1A |
| The Alone - Alan Walker | Soundtrack | Alan Walker - Alone | Alan Walker | https://www.youtube.com/watch?v=1-xGerv5FOk |
| The Alone - Alan Walker | Gameplay | Dancing Line - The Alone (Alan Walker) | Tuan Nguyen | https://www.youtube.com/watch?v=IyZiz-shBAw |
| The Racing | Gameplay | The Racing 100% - All gems and crowns (Dancing Line) | Papa Stalin is watching | https://www.youtube.com/watch?v=U3q4gubLMWY |
| The Christmas Party | Gameplay | Dancing Line - The Christmas Party [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=kgre7x2LKnQ |
| The Christmas Party | Gameplay | Dancing Line The Christmas Party / Facts and Trivias | Zutek 3134 | https://www.youtube.com/watch?v=SmZCgXF3iU0 |
| The Earth (Color Remix) | Gameplay | Dancing Line - The Earth (Color Remix) [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=uHTkARb-uec |
| The End - Theo5970 | Gameplay | Dancing Line - The End (theo5970) | SHAvibe | https://www.youtube.com/watch?v=cmq1xOQAoOo |
| The End - Theo5970 | Gameplay | Dancing Line(댄싱 라인) - The End (Fanmade) | theo music | https://www.youtube.com/watch?v=R_IS_oY0xr4 |
| The End - Theo5970 | Trivia | theo5970 - null (Extended) | theo music | https://www.youtube.com/watch?v=P9djrkfDZso |
| The Spring Festival | Gameplay | Dancing Line - The Spring Festival [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=r5pVY_MokW4 |
| The Ocean | Gameplay | Dancing Line - The Ocean | SHAvibe | https://www.youtube.com/watch?v=11CzBKg6Txg |
| The Spring Lullaby | Gameplay | Dancing Line - The Spring Lullaby [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=O8QKV3d6MTY |
| The Alley | Soundtrack | Bluestone Alley: World Premiere with release of Piano Tiles 2 by Congfei Wei | Piano Tiles2 | https://www.youtube.com/watch?v=o837_kFQZrs |
| The Alley | Gameplay | Dancing Line - The Alley [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=rtaAQKTyEF4 |
| The Alley | Trivia | Congfei Wei - Bluestone Alley [Original] | axiel7 | https://www.youtube.com/watch?v=WepLh_e6Tns |
| Colorful Dream of Sky | Gameplay | Dancing Line - Dream Of Sky_color [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=_3yw6rlykgY |
| The Cathedral (Rock Remix) | Gameplay | Dancing Line - The Cathedral (Rock Remix) [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=slDBBttmXs0 |
| The Easter | Gameplay | Dancing Line - The Easter [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=p1uSChv_SEs |
| The Taurus | Gameplay | Dancing Line - The Taurus [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=q9OoM-kwUOU |
| The Exodus | Gameplay | Dancing Line - The Exodus [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=_E6FeTfDLFI |
| The Basketball | Gameplay | Dancing Line - The Basketball [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=HFZAIKMuFDY |
| The War | Gameplay | Dancing Line - The War [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=fb7B5US43Rs |
| The War | Gameplay | Differences you probably didn't notice in Dancing Line - The War | Zutek 3134 | https://www.youtube.com/watch?v=DgXJSts65rs |
| The Amusement Park | Gameplay | Dancing Line - The Amusement Park [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=2K-bMbHyttU |
| The Amusement Park | Gameplay | Dancing Line - The Amusement Park [HIDDEN PATHS] | Tuan Nguyen | https://www.youtube.com/watch?v=4S4n6A2d81w |
| The Indian Journey | Gameplay | Dancing Line - The Indian Journey [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=z9kM_uFiirA |
| The Romance | Gameplay | Dancing Line - The Romance [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=j7yQepmhUQQ |
| The Third Anniversary | Gameplay | Dancing Line - The 3rd Anniversary [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=F48uzY3wrVw |
| The Third Anniversary | Trivia | Dancing Line - The Third Anniversary (Extended Soundtrack) | Gold Leaf | https://www.youtube.com/watch?v=jsyeeEHYOo0 |
| The Video Game | Gameplay | Dancing Line - The Video Game [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=B1MjsZWEX9Y |
| The Video Game | Glitch | Dancing Line [Out of Map Glitch]: The Video Game | Tito Dave 808 | https://www.youtube.com/watch?v=nFQGZEKUrac |
| The Samurai | Gameplay | Dancing Line - The Samurai [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=lcAIcMGO3Ls |
| Faded - Easy Mode | Gameplay | Dancing Line - Faded - Easy Mode [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=Q4pT8pfI6ME |
| The Journey | Level Teaser | Dancing Line 1st Level after revive, "The Journey"! Crossover of Lukasz and Dream of Sky desiger! | Noah 995S6 | https://www.youtube.com/watch?v=rLtQYWCem-k |
| The Wizard of Oz | Gameplay | Dancing Line - The Wizard of Oz [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=OoC8BEv_bls |
| The Space | Soundtrack | Yann Tiersen - Comptine d`un autre ete - l`apres-midi | Iain Hemstock | https://www.youtube.com/watch?v=NvryolGa19A |
| The Space | Gameplay | Dancing Line - The Space [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=WGj-02ikhu8 |
| The Loong | Gameplay | Dancing Line - The Loong [OFFICIAL] | Tuan Nguyen | https://www.youtube.com/watch?v=1qCcSFgJ8CU |
| Dream of Sky (Chamber Remix) | Piano Line Video | Demo Version of the Music of Dream of Sky (Chamber Remix) / Dancing Line | Dancing Line | https://www.youtube.com/watch?v=JVQJdIdJGpE |
| Dream of Sky (Chamber Remix) | Gameplay | Dancing Line - Dream of Sky (Chamber Remix) | GP0108 | https://www.youtube.com/watch?v=uzT7FvPCuwM |
| The Mystery | Gameplay | Dancing Line - The Mystery (Official) | The Wizard Royal | https://www.youtube.com/watch?v=e0v54Q9-Qec |
| The First | Gameplay | Dancing Line - The First (Tutorial level) | Gold Leaf | https://www.youtube.com/watch?v=YQQSg7vQ0sw |
| Zen Garden | Music Video | Dancing Line Community Edition - The China (iOS Port) | Fractured | https://www.youtube.com/watch?v=w4HcoiuVzxo |
| The Forgotten Haven | Gameplay | The Forgotten Haven - Dancing Line Community Edition | The Gen Z Penguin | https://www.youtube.com/watch?v=C2FO2hf3snA |
| The Hollowness | Soundtrack | 37th Avenue- 하우스룰즈,클래식팩토리 (House Rulez, Classic Factory) | HouseRulez TV | https://www.youtube.com/watch?v=Qluxnf8dqkE |
| The Hollowness | Gameplay | [Dancing line community Edition] The Hollowness 跳舞的線社群 迷度 100%+4K+全冠+全鑽 | HGBG | https://www.youtube.com/watch?v=Ux1e8IuKKiM |
| The Wandering | Music Video | The Wandering - by Quantumilk & CXY-辰 / Dancing Line Community Edition | GP0108 | https://www.youtube.com/watch?v=K0fc9vs5Rxo |
| The Memory | Gameplay | The Memory / Dancing Line Community Edition | GP0108 | https://www.youtube.com/watch?v=u_azChXPJq8 |
| The Mathematics | — | (sin video enlazado en la wiki) | | |
| The Duet (Lo-fi Remix) | — | (sin video enlazado en la wiki) | | |
| The Ranch (Country Remix) | — | (sin video enlazado en la wiki) | | |
| The Firework Paradise | Music Video | The Firework Paradise / Dancing Line Community Edition | GP0108 | https://www.youtube.com/watch?v=hv9B-Z93Zl8 |
| The Samurai HD | Gameplay | Dancing Line Community Edition: The Samurai HD | Augy Productions | https://www.youtube.com/watch?v=ajB9zX25OQ4 |
| The Drizzle (Soft Orchestral Remix) | Music Video | Drizzle (Soft Orchestral) / Dancing Line Community Edition | GP0108 | https://www.youtube.com/watch?v=6Ybv7lItqLo |
| The Adventure | Lake Path | Dancing Line Community Edition - The Adventure (Lake) | Fractured | https://www.youtube.com/watch?v=t9fzcE2c_D4 |
| The Adventure | Cave Path | Dancing Line Community Edition - The Adventure (Cave) | Fractured | https://www.youtube.com/watch?v=Vjk855dJaB8 |
| The Morning | — | (sin video enlazado en la wiki) | | |
| The Tales of Dragonia | — | (sin video enlazado en la wiki) | | |
| Secrets of the Night Clan | — | (sin video enlazado en la wiki) | | |
| Coming Soon | — | (sin video enlazado en la wiki) | | |

Total de videos listados en esta tabla: 119.

---

## 12. Guía de diseño para crear un nivel al estilo Dancing Line

> Esta sección destila los hechos de las Secciones 3–10. Cada regla indica su base (nivel o dato). Las reglas marcadas **[Inferencia]** son síntesis razonada, no un hecho publicado por el estudio.

### 12.1 Reglas de oro (resumen)
1. **Música primero.** Elegir la pista (con BPM, compás y secciones conocidas) antes de dibujar un solo bloque. Los taps son las notas. *(Sección 6.1)*
2. **Un tap = un evento audible.** Cada giro debe coincidir con melodía, percusión o acento; los giros "libres" son raros y deben avisarse (gemas). *(*The Plains*, *The Legend of Assassin*)*
3. **Una idea nueva por nivel** y desarrollarla (salto, cámara independiente, U-turns, teletransporte, final alternativo…). *(Sección 7.3)*
4. **Curva de tensión explícita**: intro ancha → primera prueba → cambio de textura → clímax → coda (relajada o con una última trampa). *(Sección 6.5)*
5. **Tres coronas** como checkpoints: ≈ 25% / 60% / 90% como punto de partida; adelantar la 1ª antes del primer muro y evitar que el clímax quede sin checkpoint cercano. *(Datos de la tabla: medianas 26/58/92)*
6. **10 gemas por nivel**, con 2–3 de ellas en rutas alternativas más difíciles; deben ser visibles y justas. *(Sección 3)*
7. **Legibilidad antes que espectáculo**: contraste camino/fondo, cámara que no tape el siguiente giro, guía visual (línea guía, objetos que apuntan). *(quejas por *The Faded Original*, *The Mystery*, *The Racing*)*
8. **Hacer que el entorno cuente la historia de la canción**: un tema reconocible + paleta de 2–4 colores + momento del día. *(Sección 9)*
9. **Afinar con datos**: ensanchar caminos y añadir guías tras playtests (*The Piano*, *The Cathedral*). *(Sección 8.3)*
10. **Cerrar con firma**: pirámide final o final temático (palomas, bomba, huevo de pascua). *(Sección 6.6)*

### 12.2 Reglas de diseño por componente

**A. Música y tempo**
- Elegir BPM según la dificultad objetivo: <90 BPM ≈ 1.7★; 90–119 ≈ 2.4★; 120–139 ≈ 2.9★; ≥140 ≈ 4.3★ (promedios del corpus). **[Inferencia]** Usar como punto de partida, no como regla rígida.
- Duración objetivo ≈ 1:45–2:30 (mediana del corpus ≈ 2:03). La duración no sube con la dificultad. Evitar >3:00 salvo con coronas muy separadas (*The Faded*, 3:22, 18/45/81%).
- Compases no 4/4 (6/8, 5/4, 3/4…) son posibles y refuerzan identidad (*The Cathedral* 5/4), pero cambian el patrón de taps: marcar en la spec.
- Cambios de tempo: pocos y justificados (*The Chaos* 136→144). Hay que avisar con música y con cámara.

**B. Camino (el "mapa de taps")**
- Alternancia estricta: cada tap invierte la dirección (izquierda/derecha); el camino debe construirse como secuencia de segmentos rectos de longitud proporcional al tiempo entre taps. *(arquitectura de plantillas, Sección 10.2)*
- Ancho de camino como palanca principal de dificultad: muy ancho (intro), medio (cuerpo), estrecho (clímax). *(*The Space*)*
- Ráfagas: máx. 5–7 taps seguidos en niveles medios; 13–24 sólo en niveles tope y precedidas de un aviso musical (micro-pausa). *(*The Chaos* 7; *The Legend of Assassin* 13; *The Cathedral* 14–24)*
- Trampas de rutas: sólo si la música desmiente el camino visual (el jugador atento a la música las evita). *(*The Autumn*, *The Legend of Assassin* ≈15%)*
- Caídas/saltos/teletransportes/U-turns: usarlos como puntuación; el infobox de cada nivel da el conteo (ver tabla).

**C. Cámara**
- Defecto: 3/4 elevada siguiendo a la línea. Cambios (inclinación, giro, temblor, cámara independiente) se usan como "instrumento" y deben tener causa musical (drop, acento). *(*The Chinese Garden*, *The Earth*, *The War*)*
- Nunca tapar el siguiente giro con la cámara por más de ~1 s sin pista sonora. **[Inferencia]**

**D. Checkpoints, gemas y coronas**
- Coronas: la primera antes de la primera prueba seria; la tercera lo más cerca posible del clímax (los niveles difíciles ponen la 3ª ≈ 96%).
- Revivir cuesta una corona por checkpoint; el diseño debe ser justo desde cada corona (reaparecer con ≥ 2 s de camino fácil). **[Inferencia]**
- Gemas: 10; evitar que una gema fuerce un tap fuera de la música salvo en rutas marcadas como "desafío".

**E. Arte y atmósfera**
- Estilo low-poly plano; objetos reactivos al ritmo (pilares, teclas, plantas) como metrónomo visual.
- Apagón/cambio de paleta a mitad de canción como signo de puntuación (*The Desert*, *The Faded Original*).
- Marcadores de % integrados en el decorado (10–90%).
- Final: pirámide (o final alternativo) + título.

**F. Accesibilidad y calidad**
- Línea guía opcional (Racing update), modo fácil (*Faded - Easy Mode*), checkpoints "heart" (*The End*).
- Ajuste de sincronización de audio (−1…1) y niveles de calidad. Probar en dispositivos lentos (lag en *The Sailor's Tale*, *The Faded*).

### 12.3 Plantilla de especificación de nivel (para que Claude la complete)
```yaml
nivel:
  nombre: ""
  tema: ""               # lugar/historia reconocible
  cancion: {titulo: "", artista: "", bpm: 0, compas: "4/4", duracion: "m:ss", secciones: []}
  dificultad_objetivo: 0  # ★ 0.5–6
  paleta: {linea: "", suelo: "", acento: "", momento_del_dia: ""}
  gimmick_principal: ""   # una idea nueva
  curva_tension:          # % del nivel -> descripción -> ancho de camino
    - {pct: [0, 20], rol: "intro", ancho: "muy ancho", taps_por_s: 1}
    - {pct: [20, 45], rol: "primera prueba", ancho: "ancho"}
    - {pct: [45, 65], rol: "cambio de textura", ancho: "medio"}
    - {pct: [65, 90], rol: "clímax", ancho: "estrecho"}
    - {pct: [90, 100], rol: "coda", ancho: "ancho"}
  coronas_pct: [25, 60, 92]
  gemas: 10
  rutas_alternativas: []
  eventos: []             # {tiempo_s, tipo: camara|niebla|paleta|trampa|salto, descripcion}
  final: "piramide"       # o final alternativo
  guia: {linea_guia: true, modo_facil: false}
  riesgos_de_legibilidad: []
```

### 12.4 Procedimiento paso a paso
1. Analizar la pista: BPM, compás, mapa de secciones (intro, estrofa, puente, drop, coda) con tiempos.
2. Escribir la **lista de taps** (timestamps) a partir de melodía/percusión; marcar ráfagas y silencios.
3. Convertir taps → camino (segmentos con ancho variable según la curva de tensión). *(Herramientas de la Sección 10.2)*
4. Colocar coronas (25/60/92), 10 gemas y 2–3 rutas alternativas.
5. Añadir eventos de cámara y entorno anclados a tiempo de audio (no a frames).
6. Dirección de arte: tema, paleta, objetos reactivos, marcadores de %.
7. Playtest: medir dónde mueren los jugadores y ensanchar/añadir guías; revisar latencia y offset de audio.
8. Documentar "desafíos" (gemas, rutas trampa) y el final.

### 12.5 Perfiles de dificultad (cálculos propios sobre el corpus de la tabla maestra)
| Perfil | ★ wiki | Niveles | BPM medio | Duración mediana | Coronas (medianas %) |
|---|---|---|---|---|---|
| Fácil | ≤ 1.5 | 21 | ≈ 95 | 2:04 | 24 / 60 / 87 |
| Medio | 2 – 3.5 | 26 | ≈ 114 | 2:03 | 26 / 59 / 92 |
| Difícil | ≥ 4 | 18 | ≈ 142 | 2:04 | 28 / 58 / 96 |

(BPM sólo con los niveles que lo tienen documentado: 13, 23 y 13 niveles respectivamente.)

### 12.6 Checklist de revisión final
- [ ] ¿Cada tap cae en un evento musical identificable?
- [ ] ¿El camino es legible (contraste, cámara) en cada giro?
- [ ] ¿Hay una única idea nueva, desarrollada y variada?
- [ ] ¿La curva de tensión tiene intro, prueba, cambio, clímax y coda?
- [ ] ¿Coronas ≈ 25/60/92 y justas desde cada una?
- [ ] ¿Hay 10 gemas con rutas alternativas razonables?
- [ ] ¿Las ráfagas están anunciadas por la música?
- [ ] ¿El arte tiene tema, paleta y momento del día coherentes?
- [ ] ¿Hay marcadores de 10–90% y pirámide/final?
- [ ] ¿Se probó la sincronía en dispositivos lentos (offset)?
- [ ] ¿Se documentaron trampas y rutas alternativas?

### 12.7 Antipatrones (aprendidos de quejas y parches)
- Camino que se forma <2 s antes sin ayuda musical (*The Chaos* 42–50%, *The Piano* 60–80%) → frustración.
- Cámara incómoda que oculta el siguiente giro (*The Racing*, *The Samurai*).
- Poco contraste (*The Faded Original*) y entornos oscuros sin luz guía (*The Mystery*).
- Marcadores de % mal colocados o decoración que confunde con el camino.
- Gemas que obligan a tocar fuera de la música sin aviso.
- Sin forma de calibrar la latencia (el juego trae un ajuste de sincronización −1…1; las plantillas, un offset de audio).


---

## 13. Lagunas e incertidumbres (honestidad de fuentes)

- **No se descargaron clips de video** (yt-dlp fue bloqueado por la verificación anti-bot de YouTube; no se usaron cookies ni se eludió). En su lugar: 3 fotogramas por nivel (≈25/50/75% del video) obtenidos de las imágenes automáticas públicas de YouTube, miniaturas y capturas de la wiki. Para "clips", usar las URL de la Sección 11.
- **Wiki no oficial**: dificultad (★), muchos conteos y "trivia" son contribuciones de fans; algunas páginas tienen texto genérico/ampliado. Hay contradicciones documentadas (*The Piano* compositor y duración —el infobox mostraba "Orange"—, *The Mountains* caídas, *The Earth Color Remix* BPM 120 vs 100, ★ de *The Faded Original*/*The Legend of Assassin*/*The Cathedral*).
- **Sin datos** para algunos niveles: compositor/duración de varios niveles (marcado "—" o "no indicado"). *The Beginning* (eliminado) no tiene pista documentada.
- **Fechas**: usé la tabla de la página *Levels*; difieren entre iOS/Android/Steam.
- **chinadlrs.com** y la página HTML de Fandom no se pudieron abrir (403/timeout); se usó la API pública de MediaWiki.
- **Imágenes de la Page**: las imágenes de la Page se cargan desde URL públicas remotas; pueden no mostrarse según la política de seguridad del visor. El ZIP contiene todas las imágenes locales.
- **Derechos**: capturas y fotogramas pertenecen a sus autores (Dancing Line / Tuan Nguyen, YouTubers citados, wiki de Fandom bajo CC-BY-SA). Uso interno para aprendizaje.
- Los **niveles futuros/cancelados** (*The Morning*, *Coming Soon*, *The First Anniversary*, etc.) tienen poca información verificable.

---

## 14. Apéndices

### 14.1 Through The Fog! (juego precursor, 7 niveles)
Fuente: wiki `Through The Fog!` y páginas de cada nivel (https://dancingline.fandom.com/wiki/Through_The_Fog!). Los videos que aparecen son los incrustados en la wiki (no se verificó cada uno como gameplay).

| # | Nivel | Música (wiki) | Resumen de diseño | Dificultad según wiki | Video enlazado |
|---|---|---|---|---|---|
| 1 | Lake of Opportunity | "Reunited Again" (Dan & Adam Skinner; Audio Network), 132 BPM, 4/4, Mi♭ menor | Lago con bloques verdes y lotos; túneles con cascada; tutorial de 2 taps; final con camino obvio; es el único con 6 checkpoints | Fácil (primer nivel) | https://www.youtube.com/watch?v=cdJizBI10Xs |
| 2 | Peaceful Stagnation | "Emotional Piano" (JDMusic) | Plataforma amarilla con bloques azules que suben/bajan con la música; pilares que caen; 9 bloques giratorios al final; único con otro color de UI (teal) | Fácil–medio | https://www.youtube.com/watch?v=4T8QqGLXPps |
| 3 | Winter of Doubt | "Introspective" (Terry Devine-King, Tom Peters, Gavin Harrison) | Plataforma nevada, laberinto de hielo, plataforma fina con partes que caen, pilares de hielo; primer nivel de TTF con los 10 marcadores y con caídas | Medio | https://www.youtube.com/watch?v=lHVX6ttBWPg |
| 4 | Storm of Anger | "Storm Evolution" (Paul Mottram), 115 BPM | Día nublado, océano con niebla y pinchos giratorios, lluvia, ciudad con tormenta; cámara incómoda; obstáculos aparecen tarde; único con U-turns y final a 90° | Similar a Tranquil Settlement | https://www.youtube.com/watch?v=hH6QCAOEj1o |
| 5 | Tranquil Settlement | "Gift Of Life (Love Piano)" (SoundGrenade) | Otoño, bosque, campos que se achican; niebla; inspiró *The Autumn*; último nivel hecho para TTF | Camino ancho, obstáculos evidentes | https://www.youtube.com/watch?v=ZkfUl2yE0i0 |
| 6 | Head in the Clouds | "Tall Tales" (Luke Richards) | Plataformas de nubes que se mueven, camino estrecho, nubes rotando como trampas, caída entre plataformas | (no indicada) | https://www.youtube.com/watch?v=C1hJFnzwd2w |
| 7 | Visions of Tragedy | "Cinematic Tension Builder" (Luca Francini) | Ruinas oscuras, púas que caen, sótano bajo, gas verde, minas verdes; único con 4 checkpoints; inspiró *The Crystal*, *The Cathedral*, *The Legend of Assassin* según la wiki | "Extremadamente difícil" (poca visibilidad, caminos estrechos) | https://www.youtube.com/watch?v=vegWQQU3N2s |

Lecciones de diseño de TTF: (a) enseñar con 2 taps y cubos de colores; (b) cada nivel una atmósfera (lago, hielo, tormenta, otoño, nubes, ruina); (c) niebla como mecánica; (d) la dificultad extrema se logra con **poca visibilidad + camino estrecho + obstáculos que aparecen tarde**.

### 14.2 Niveles de fans (DLCE) y otros niveles no-campaña

| Nivel | Autor/origen | Música / BPM / duración (wiki) | Videos |
|---|---|---|---|
| Zen Garden (beta de The Chinese Garden) | — | 2:01, 148 BPM, 5.5★; coronas 20/58/100 | https://www.youtube.com/watch?v=w4HcoiuVzxo |
| The Forgotten Haven | GP0108 | 1:43, 121 BPM, Mi menor, 3.5★; coronas 36/77/100 | https://www.youtube.com/watch?v=C2FO2hf3snA |
| The Hollowness | Max Studio | "37th Avenue" (House Rulez, Classic Factory), 170 BPM, 1:59, 3.5★; coronas 29/72/100 | https://www.youtube.com/watch?v=Ux1e8IuKKiM |
| The Wandering | Quantumilk & CXY | Música "Triple Spade", 150 BPM, 2:04, 4★; coronas 30/45/66 | https://www.youtube.com/watch?v=K0fc9vs5Rxo |
| The Memory | GP0108 | 121 BPM, Re mayor, 3:52, 4★; coronas 25/52/88 | https://www.youtube.com/watch?v=u_azChXPJq8 |
| The Mathematics | LiGaYb | 140 BPM, Do mayor, 2:27, 4★; coronas 45/75/100 | (sin video enlazado) |
| The Duet (Lo-fi Remix) | A-Kula | 84 BPM, Mi mayor, 3:29, 4★; coronas 39/76/100 | (sin video enlazado) |
| The Ranch (Country Remix) | Azure / Haru | 128 BPM, Do mayor, 1:48, 3★; coronas 42/74/98 | (sin video enlazado) |
| The Firework Paradise | GP0108 | 2:22, 3★; coronas 21/43/72 | https://www.youtube.com/watch?v=hv9B-Z93Zl8 |
| The Samurai HD | Comunidad | 1:55, 4★; coronas 8/41/89 | https://www.youtube.com/watch?v=ajB9zX25OQ4 |
| The Drizzle (Soft Orchestral Remix) | GP0108 | 1:43, 3★; coronas 31/57/82 | https://www.youtube.com/watch?v=6Ybv7lItqLo |
| The Adventure | Azure / Fractured | 128 BPM, 2:12, 3★; coronas 26/46/71; dos rutas (Lago / Cueva) | https://www.youtube.com/watch?v=t9fzcE2c_D4 ; https://www.youtube.com/watch?v=Vjk855dJaB8 |
| Dessert Wonderland | Winder Studio | 1:32; 4.5★; coronas 50/83/100 | https://www.youtube.com/watch?v=awmNWL1YwbQ |
| The Apocalypse | Max Studio | 2:08; 4★; coronas 20/48/80 | (sin video enlazado) |
| The Discovery - Chronos | Max Studio | 2:05; 4★; coronas 43/64/100 | https://www.youtube.com/watch?v=ifJ4a9zF4DY |
| The Space (versión Max Studio) | Max Studio | 2:07; 3★; coronas 35/66/100 (nivel que pasó a oficial) | https://www.youtube.com/watch?v=_vn6qlgbAFU |
| Storm of Anger (DLCE) | DLCE | 2:33; 115 BPM; 6★ según la wiki | https://www.youtube.com/watch?v=cuMPseBYJAY ; https://www.youtube.com/watch?v=txFOQni4UBI |
| Head in the Clouds (DLCE) | DLCE | 2:50 | https://www.youtube.com/watch?v=PC2iymTIXD0 |
| The Evolution (P13) | DLCE | 0:24, 0.0★ (wiki) | https://www.youtube.com/watch?v=fneUaZj7ZgA |
| The Samsara | fanmade | 2:23; 5★; lanzado 9 may 2018 (wiki) | (sin video enlazado) |
| The Tales of Dragonia | BrunuhVille | 190 BPM, 3:14, 4.5★; coronas 15/53/100 | (sin video enlazado) |

Nota: las cifras de esta tabla vienen de las infoboxes de las páginas de la wiki; algunas están incompletas y no se verificaron contra el juego. Los datos de The Samsara, The Wandering y similares son menos fiables [Incierto].

### 14.3 Niveles cancelados / inéditos / especiales
- **The Morning**, **The First Anniversary**, **Come & Get It** (Selena Gomez; video: https://www.youtube.com/watch?v=n-D1EB74Ckg), **Coming Soon**: niveles cancelados o sin lanzar (poca información).
- **The First** (tutorial) y **Secrets of the Night Clan**: ver sus páginas de la wiki; video de *The First*: https://www.youtube.com/watch?v=YQQSg7vQ0sw.
- **Emotional Piano, Restless Sleep, Deep Breath, Annoying Forest**: niveles/pruebas del universo Through The Fog! (restos de archivos; "Restless Sleep" y "Deep Breath" aparecieron en archivos de TTF 1.4 en 2026 según la wiki). Videos: https://www.youtube.com/watch?v=723Y2xSf4Ks (Annoying Forest, TTF Legacy), https://www.youtube.com/watch?v=owb9xn0EZnM (Deep Breath, Legacy).

### 14.4 Inventario de imágenes del paquete
Todas bajo `images/`:
- `images/montages/` — 1 montaje por nivel con 3 fotogramas (25/50/75% del video).
- `images/frames/` y `images/frames_crop/` — fotogramas individuales (completos y recortados al área de juego).
- `images/thumbs/` — miniatura de cada video.
- `images/wiki/` — iconos de nivel y capturas de las páginas de la wiki.
- `images/wiki/markers/` — imágenes de marcadores de porcentaje.


---

## 15. Plantilla de mapeo canción → recorrido (cómo convertir una canción en un nivel)

> **Cómo leer esta sección.** Los hechos vienen de las Secciones 3–10 (wiki, videos, plantillas de fans). Lo que es una propuesta de método mío se marca **[Inferencia]**. El juego no publica su herramienta interna ni su velocidad de línea; por eso la velocidad y el ancho son **parámetros que se calibran**, no datos conocidos. Script de apoyo: `tools/taps_to_path.py` (se incluye en el ZIP de la parte completa).

### 15.1 Resumen del flujo (8 pasos)
1. **Elegir y analizar la pista** (BPM, compás, duración, secciones). Criterios en la Sección 17.3.
2. **Fijar la rejilla de tiempo (beat grid):** BPM constante + *offset* del primer pulso. Duración de un pulso = 60 / BPM; de un compás = pulsos × 60 / BPM.
3. **Marcar los eventos musicales candidatos a giro** (onsets): tiempos del bombo, caja, melodía, acentos.
4. **Elegir cuáles se vuelven taps** según la dificultad objetivo (Sección 15.4).
5. **Convertir tiempo en distancia:** cada segmento recto mide `velocidad × Δt` (15.5).
6. **Mapear las secciones de la canción a zonas del nivel** y poner las piezas de escenografía (15.6).
7. **Colocar coronas y gemas** (15.7) y **dibujar la curva de dificultad** (15.8).
8. **Playtest, ajustar ancho/guías y revisar el offset de audio** (15.9).

### 15.2 Obtener BPM y rejilla de pulsos
- **Hechos de la investigación:** los niveles oficiales documentan BPM, compás y tonalidad (p. ej. *The Winter* 70 BPM constante, *The Chaos* 136→144 BPM en 6/8, *The Sailor's Tale* 190→180, *The Cathedral* 180 en 5/4; ver Sección 4). Las plantillas de fans construyen el camino a partir de **marcas de tiempo de cada tap** y usan el **reloj de audio** (`dspTime`) con un **offset** configurable; algunas importan mapas de ritmo `.osu` y `.aff` (Sección 10.2).
- **Procedimiento [Inferencia]:**
  1. Abrir la pista en un editor de audio (p. ej. Audacity) o un detector de tempo y anotar BPM y el tiempo del primer pulso fuerte (*offset*, en segundos).
  2. Verificar con *click track*: superponer un metrónomo al BPM y confirmar que no deriva al final. Si el tempo no es fijo (rubato, piano en vivo), mapear cada compás a mano o elegir otra pista.
  3. Anotar cambios de compás/tempo (como *The Chaos* o *The Sailor's Tale*) como **segmentos separados** de la rejilla.
- **Fórmulas:** `t_pulso = offset + n × 60 / BPM`; `t_tap(compás c, pulso p) = offset + ((c−1) × pulsos_por_compás + (p−1)) × 60 / BPM` (p admite fracciones: 1.5 = «y» del pulso 1).

### 15.3 Qué eventos musicales se vuelven giros
| Elemento musical | Cuándo usarlo como tap | Evidencia en niveles oficiales |
|---|---|---|
| Tiempos fuertes (pulso 1 de cada compás) | Dificultad baja: giros espaciados cada 1–2 compases o cada 2 pulsos | *The Beginning*: «solo taps a negras»; *The Winter* (70 BPM, fácil) |
| Cada pulso (negras) | Cuerpo del nivel medio | *The Desert* 5–30% sigue la melodía; *The Chaos* tras 10% «sigue la melodía principal» (wiki, estrategia) |
| Caja / percusión | Zonas rítmicas; cambia el «foco» del jugador de melodía a percusión | *The Desert* ~33% pasa a los tambores; *The Legend of Assassin* persigue la percusión para las gemas |
| Notas de melodía (incluidas corcheas) | Clímax y niveles difíciles | *The Chaos* mantiene el ritmo de corcheas (1/8); *The Spring Festival* pasa de negras a corcheas; *The War* secuencias de 1/16 |
| Síncopas / contratiempos | Sólo en niveles medios-altos, con aviso musical previo | *The Mystery*, *The Alley*, *The Plains (Reggae Remix)* |
| Silencios y micro-pausas | Para separar ráfagas y dar aire | *The Legend of Assassin*: micro-pausa antes de 13 taps rápidos |

**Reglas prácticas [Inferencia]:** (1) un giro por evento audible, nunca entre eventos; (2) no cambiar de «instrumento guía» (melodía ↔ percusión) sin un aviso sonoro o visual; (3) las ráfagas de más de 5–7 taps seguidos sólo en niveles difíciles (Sección 12); (4) dejar al menos un compás de respiro después de una ráfaga.

### 15.4 Densidad de taps según la dificultad objetivo
Basado en el corpus (Sección 6.3 y 12.5): BPM medio de ≈95 (fácil), ≈114 (medio) y ≈142 (difícil). **[Inferencia]** densidad inicial recomendada:

| Perfil | Taps por compás (4/4) | Subdivisión predominante | Ancho de camino | Ráfaga máxima |
|---|---|---|---|---|
| Fácil (≤1.5★) | 1–2 | Blanca/negra | Muy ancho a ancho | 2–3 |
| Medio (2–3.5★) | 2–4 | Negra, algunas corcheas | Ancho a medio | 5–7 |
| Difícil (≥4★) | 4–8 | Corcheas y semicorcheas | Medio a estrecho | 7+ (con aviso) |

### 15.5 Del tiempo a la distancia (longitud de segmentos)
- **Regla:** longitud del segmento entre dos taps = `velocidad × (t_tap_siguiente − t_tap_anterior)`. Las plantillas de fans ya funcionan así: la línea avanza a velocidad (configurable) y el generador crea segmentos entre marcas de tiempo (Sección 10.2). Con velocidad constante, el **% de nivel avanza linealmente con el tiempo**: `% ≈ t / duración` (usado en la Sección 16 para derivar tiempos; la wiki documenta niveles con cambios de velocidad: *The End* sube la velocidad de ≈40% a ≈70%, y el trineo de *The Christmas Eve*).
- **Rumbos [Inferencia]:** la línea alterna entre dos rumbos separados 90° (cada uno a 45° del eje principal). Es una deducción de la nota de la wiki de *Storm of Anger* (Through The Fog!): único nivel que termina con un ángulo de 90° en lugar de 45°. Con ello, el avance en el eje principal por segmento = `L × cos45°` y el desplazamiento lateral = `± L × sin45°`.
- **Calibración de la velocidad [Inferencia]:** cronometrar, en un video de gameplay, el tiempo entre dos marcadores de % consecutivos (p. ej. 10% y 20%) y compararlo con la longitud medida en unidades de tu motor; `v = distancia / tiempo`. La duración del nivel y el % se obtienen de la tabla de la Sección 4.
- **Ancho de camino:** parámetro por zona. Ejemplo oficial de escalones de ancho: *The Space* (muy ancho 0–33% → más fino 33–80% → aún más fino).

### 15.6 Secciones de la canción → zonas del nivel → piezas de escenografía
| Sección musical | Rango típico (% del nivel) | Zona de nivel | Pieza de diseño (ejemplos oficiales) |
|---|---|---|---|
| Intro | 0–20% | Camino ancho, introducción del tema y de la mecánica | *The Winter*: cubos que emergen alternando lados; *The Space*: muy ancho |
| Verso / estrofa | 20–45% | Primera prueba, primer set-piece | *The Plains*: tronco en 24%; *The Winter*: cubos con el mismo ritmo (22–40%) |
| Puente / cambio | 45–65% | Cambio de textura, paleta o cámara | *The Desert*: apagón y cambio de paleta antes de 60%; *The Winter*: rieles que estrechan el camino (58%) |
| Build (preparación) | 60–75% | Estrechar camino, subir densidad | *The Chaos* 60–100%: «dificultad aumenta drásticamente por el camino estrecho» |
| Drop / clímax | 65–90% | Máxima densidad, cámara agresiva | *The Cathedral* >80%: decenas de taps; *The Winter* 70%: muchos cubos |
| Outro / coda | 90–100% | Relajar o última trampa; pirámide | *The Winter* 83–100%: cambio de estación; *The Earth* 79–100%: tramo más fácil; *The Desert*: 8 taps exactos |

**Regla [Inferencia]:** cada cambio de sección musical debe tener un cambio perceptible (paleta, cámara, escenografía, ancho) en el **mismo compás**. Convertir los límites de sección a compases: `compás = t_sección × BPM / (60 × pulsos_por_compás) + 1`.

### 15.7 Coronas y gemas
- **Coronas (checkpoints):** posición mediana en el corpus 26% / 58% / 92% (Sección 7.1); los niveles difíciles mueven la 3ª hacia ≈96%. Procedimiento **[Inferencia]**: calcular el tiempo `t = % × duración`, **ajustar al pulso fuerte más cercano** y colocar la corona justo **antes** de la parte que más mata (como la 1ª corona de *The Halloween*). Revivir cuesta una corona por checkpoint, así que cada checkpoint debe permitir reaparecer con ≥ 2 s de camino fácil.
- **Gemas (10 por nivel):** el diseño oficial combina gemas en el camino principal (*The Piano*: 10 gemas muy fáciles) con gemas en rutas alternativas o difíciles (*The Chaos*: atajo de 5 o 3 taps y gema 7 en desvío; *The Mountains*: gema 8 «la más difícil»; *The Plains*: gemas que obligan a salirse del ritmo). La wiki puntúa por gema: p. ej. *The Chaos* gema 2 = 1.5★, gema 5 = 3★, gema 10 = 4★; *The Winter* gema 2 = 0.5★, gema 5 = 1★, gema 10 = 1.5★. **[Inferencia]** Regla: la dificultad de gemas crece hacia el final del nivel; 6–7 gemas fáciles, 2–3 medias, 1–2 difíciles.

### 15.8 Curva de dificultad por zona
Se define por zona: `ancho`, `taps_por_compás`, `ráfaga_máx`, `cámara`, `trampas`. Referencias oficiales: *The Chaos* (fácil <10%, ráfagas desde 10%, sin tiempo de reacción 42–50%, estrecho 60–100%), *The Earth* (pico 66–78%, coda fácil), *The Space* (escalones de ancho).

### 15.9 Playtest y sincronía
Medir muertes por zona, ensanchar o añadir guías (*The Piano* y *The Cathedral* recibieron cambios así), y probar con latencia de audio distinta: el juego trae un ajuste de sincronización (−1 a 1) y las plantillas de fans, un offset de audio.

### 15.10 Plantilla rellenable (YAML)
```yaml
cancion:
  titulo: ""
  artista: ""
  licencia: ""          # ver Seccion 17
  bpm: 0                # constante; si cambia, usar tramos
  compas: "4/4"
  pulsos_por_compas: 4
  offset_s: 0.0         # tiempo del primer pulso fuerte
  duracion_s: 0.0
  tramos_tempo: []      # [{desde_compas: 1, bpm: 120}, ...]
nivel:
  nombre: ""
  tema: ""
  dificultad_objetivo: 0   # estrellas wiki 0.5-6
  velocidad_u_s: 0         # calibrar (15.5)
  ancho_linea_u: 1
  rumbo_deg: 45            # [Inferencia] 45 grados a cada lado
secciones:                 # una por cada seccion musical
  - {nombre: intro,  compas: [1, 0], pct: [0, 0],   ancho_u: 0, taps_por_compas: 0, pieza: ""}
  - {nombre: verso,  compas: [0, 0], pct: [0, 0],   ancho_u: 0, taps_por_compas: 0, pieza: ""}
  - {nombre: build,  compas: [0, 0], pct: [0, 0],   ancho_u: 0, taps_por_compas: 0, pieza: ""}
  - {nombre: drop,   compas: [0, 0], pct: [0, 0],   ancho_u: 0, taps_por_compas: 0, pieza: ""}
  - {nombre: coda,   compas: [0, 0], pct: [0, 0],   ancho_u: 0, taps_por_compas: 0, pieza: ""}
taps: []                   # lista de [compas, pulso], p.ej. [3, 1.5]
coronas: []                # tres [compas, pulso] ajustados a pulso fuerte
gemas: []                  # [{tap: n, ruta: principal|alterna, dificultad: 0.5-4}]
eventos: []                # [{compas, pulso, tipo: camara|paleta|niebla|trampa|salto, nota}]
final: piramide            # o final alternativo
```

Tabla de planificación rápida (copiar y rellenar):

| Zona | Sección musical | Compases | % | t inicio–fin (s) | Ancho (u) | Taps/compás | Ráfaga máx. | Pieza / cámara | Corona | Gemas |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Intro | | | | | | | | | |
| 2 | Verso | | | | | | | | | |
| 3 | Puente | | | | | | | | | |
| 4 | Build | | | | | | | | | |
| 5 | Drop | | | | | | | | | |
| 6 | Coda | | | | | | | | | |

### 15.11 Ejemplo trabajado (nivel reducido de 16 s) **[Inferencia: ejemplo propio, no es un nivel real]**
Canción hipotética: 120 BPM, 4/4, 8 compases (16.0 s, un pulso = 0.5 s), velocidad supuesta 6 u/s. Se generó con `python3 tools/taps_to_path.py`.

| Sección | Compases | t (s) | % | Ancho | Taps | Pieza propuesta |
|---|---|---|---|---|---|---|
| Intro | 1–2 | 0–4 | 0–25 | 8 u | cada 2 pulsos | Camino ancho, cubos que emergen alternando lados (como *The Winter*) |
| Verso | 3–4 | 4–8 | 25–50 | 6 u | cada pulso | Primera prueba: obstáculo lateral que se mueve con el bombo |
| Build | 5–6 | 8–12 | 50–75 | 5 u | pulsos y luego corcheas (compás 6) | Rieles laterales que estrechan; cambio de paleta al compás 6 |
| Drop | 7–8 | 12–15 | 75–94 | 4 u | cada pulso | Cámara se inclina; muchos objetos |
| Coda | 8.3–8.4 | 15–16 | 94–100 | 8 u | sin taps | Tramo recto y pirámide |

Coronas: 25% = 4.0 s → compás 3 pulso 1 (ya cae en pulso fuerte); 58% ≈ 9.3 s → ajustada al compás 5 pulso 3 (9.0 s, 56.3%), justo antes de las corcheas; 92% ≈ 14.7 s → ajustada al compás 8 pulso 1 (14.0 s, 87.5%) para que la coda quede con tiempo de respiro. Gemas (ejemplo reducido: 4 en lugar de 10): tap 4 (fácil), tap 11 (fácil), tap 18 en las corcheas (difícil, borde del camino), tap 28 (media).

Salida del script (tiempo, longitud de segmento y coordenadas; D = rumbo derecha, I = izquierda; x e y en unidades):

| # tap | compás.pulso | t (s) | Δt (s) | segmento (u) | % nivel | x | y | rumbo |
|---|---|---|---|---|---|---|---|---|
| 1 | 1.3 | 1.0 | 1.0 | 6.0 | 6.2 | 4.24 | 4.24 | D |
| 2 | 2.1 | 2.0 | 1.0 | 6.0 | 12.5 | 0.0 | 8.49 | I |
| 3 | 2.3 | 3.0 | 1.0 | 6.0 | 18.8 | 4.24 | 12.73 | D |
| 4 | 3.1 | 4.0 | 1.0 | 6.0 | 25.0 | 0.0 | 16.97 | I |
| 5 | 3.2 | 4.5 | 0.5 | 3.0 | 28.1 | 2.12 | 19.09 | D |
| 6 | 3.3 | 5.0 | 0.5 | 3.0 | 31.2 | 0.0 | 21.21 | I |
| 7 | 3.4 | 5.5 | 0.5 | 3.0 | 34.4 | 2.12 | 23.33 | D |
| 8 | 4.1 | 6.0 | 0.5 | 3.0 | 37.5 | 0.0 | 25.46 | I |
| 9 | 4.2 | 6.5 | 0.5 | 3.0 | 40.6 | 2.12 | 27.58 | D |
| 10 | 4.3 | 7.0 | 0.5 | 3.0 | 43.8 | 0.0 | 29.7 | I |
| 11 | 4.4 | 7.5 | 0.5 | 3.0 | 46.9 | 2.12 | 31.82 | D |
| 12 | 5.1 | 8.0 | 0.5 | 3.0 | 50.0 | 0.0 | 33.94 | I |
| 13 | 5.2 | 8.5 | 0.5 | 3.0 | 53.1 | 2.12 | 36.06 | D |
| 14 | 5.3 | 9.0 | 0.5 | 3.0 | 56.2 | 0.0 | 38.18 | I |
| 15 | 5.4 | 9.5 | 0.5 | 3.0 | 59.4 | 2.12 | 40.31 | D |
| 16 | 6.1.0 | 10.0 | 0.5 | 3.0 | 62.5 | 0.0 | 42.43 | I |
| 17 | 6.1.5 | 10.25 | 0.25 | 1.5 | 64.1 | 1.06 | 43.49 | D |
| 18 | 6.2.0 | 10.5 | 0.25 | 1.5 | 65.6 | 0.0 | 44.55 | I |
| 19 | 6.2.5 | 10.75 | 0.25 | 1.5 | 67.2 | 1.06 | 45.61 | D |
| 20 | 6.3.0 | 11.0 | 0.25 | 1.5 | 68.8 | 0.0 | 46.67 | I |
| 21 | 6.3.5 | 11.25 | 0.25 | 1.5 | 70.3 | 1.06 | 47.73 | D |
| 22 | 6.4.0 | 11.5 | 0.25 | 1.5 | 71.9 | 0.0 | 48.79 | I |
| 23 | 6.4.5 | 11.75 | 0.25 | 1.5 | 73.4 | 1.06 | 49.85 | D |
| 24 | 7.1 | 12.0 | 0.25 | 1.5 | 75.0 | 0.0 | 50.91 | I |
| 25 | 7.2 | 12.5 | 0.5 | 3.0 | 78.1 | 2.12 | 53.03 | D |
| 26 | 7.3 | 13.0 | 0.5 | 3.0 | 81.2 | 0.0 | 55.15 | I |
| 27 | 7.4 | 13.5 | 0.5 | 3.0 | 84.4 | 2.12 | 57.28 | D |
| 28 | 8.1 | 14.0 | 0.5 | 3.0 | 87.5 | 0.0 | 59.4 | I |
| 29 | 8.2 | 14.5 | 0.5 | 3.0 | 90.6 | 2.12 | 61.52 | D |

Cómo se usa esta tabla: cada fila es un giro; el segmento anterior mide `segmento (u)`; el camino real se dibuja a partir de (x, y) con el ancho de la zona. **Todos los números son del ejemplo hipotético**: la velocidad, el ancho y el rumbo de 45° son supuestos a calibrar con el juego o con tu motor.


---

## 16. Dos niveles analizados por secciones con tiempos

> **Método y límites.** Se eligieron dos niveles con descripciones y porcentajes bien documentados: **The Winter** (fácil, 1★, 70 BPM) y **The Chaos** (difícil, 4.5★, 136→144 BPM). Los **porcentajes y su descripción vienen de la wiki** (Sección 5); los **tiempos son DERIVADOS**: `t = % × duración del nivel`, asumiendo velocidad constante, así que son aproximados (±1–3 s) y no se midieron en el video. Los compases y pulsos también se derivan: `compás = t / (pulsos × 60 / BPM) + 1`. Los fotogramas del informe se tomaron al 25/50/75% **del video de YouTube**, no del nivel, y el video de *The Winter* tiene un intro de animación (se ve en el fotograma 25%), por lo que **no equivalen a los % del nivel**; donde un fotograma muestra un marcador de % (p. ej. «40%»), se usa como ancla. Todo lo derivado está marcado como «derivado».

### 16.1 Ejemplo fácil: The Winter (1★)

**Ficha (wiki):** Lanzamiento 12 dic 2016 · duración 1:47 (107 s) · 70 BPM constante («para toda la canción») · pista con licencia «La Serenissima» (Igor Dvorkin, Duncan Pittock, Ellie Kidd) · coronas actuales 20% / 40% / 70% · dificultad de gemas: gema 2 = 0.5★, gema 5 = 1★, gema 10 = 1.5★ · tema: invierno que termina en primavera, día.

**Rejilla derivada:** pulso = 60/70 = 0.857 s; compás 4/4 = 3.43 s; 107 s ≈ 31 compases (≈125 pulsos) **[derivado]**.

![The Winter: montaje con 3 fotogramas del video (25/50/75% del video)](images/montages/the-winter-montage-25-50-75.jpg)
![The Winter: fotograma al 50% del video; se ve el marcador «40%» sobre el camino](images/frames/the-winter-f50-OJfN6asIT0A.jpg)
![The Winter: fotograma al 75% del video; primavera con flores y árbol](images/frames/the-winter-f75-OJfN6asIT0A.jpg)
![The Winter: icono en la wiki](images/wiki/the-winter-icon-the-winter.jpg)

*Qué muestran:* el fotograma 25% es el intro de animación del video (cubos violeta sobre negro, no es el nivel); el 50% muestra el camino azul zigzagueando entre bloques blancos con el texto «40%» y la corona en el panel lateral; el 75% muestra la fase de primavera (suelo verde, flores y un árbol que crece). Las bandas laterales son relleno del video vertical.

**Línea de tiempo (porcentajes y descripción de la wiki; tiempos y compases derivados):**

| % nivel | t derivado | Compás (derivado) | Qué ocurre (wiki) | Fuente |
|---|---|---|---|---|
| 0% | 0:00 (0 s) | 1.0 | Escena nevada; cubos que emergen alternando lados. Una hoja se desprende de un árbol (otoño que termina) | Wiki: Scenery y Trivia |
| 10% | 0:11 (11 s) | 4.1 | Marcador 10% sobre un bloque emergente a la izquierda del camino | Wiki: Percentage markers |
| 15% | 0:16 (16 s) | 5.7 | El camino sube y baja lentamente al ritmo | Wiki: Scenery |
| 20% | 0:21 (21 s) | 7.2 | **1ª corona** (versión actual). Marcador 20% sobre un bloque a la izquierda | Wiki: Trivia (20/40/70) y markers |
| 22% | 0:24 (24 s) | 7.9 | Vuelven a emerger los cubos con el mismo ritmo de antes (hasta 40%) | Wiki: Scenery |
| 30% | 0:32 (32 s) | 10.4 | Marcador 30% sobre un bloque emergente a la derecha | Wiki: Percentage markers |
| 40% | 0:43 (43 s) | 13.5 | **2ª corona**. El camino vuelve a elevarse y ya no baja; pilares laterales que bajan al ritmo. Marcador 40% sobre el camino (visible en el fotograma 50% del video) | Wiki + fotograma |
| 50% | 0:54 (54 s) | 16.6 | Marcador 50% sobre un pilar a la derecha | Wiki: Percentage markers |
| 58% | 1:02 (62 s) | 19.1 | Mismo ritmo, pero aparecen rieles laterales que estrechan la plataforma | Wiki: Scenery |
| 60% | 1:04 (64 s) | 19.7 | Marcador 60% sobre el camino | Wiki: Percentage markers |
| 70% | 1:15 (75 s) | 22.8 | **3ª corona**. Aparecen muchos cubos en el escenario (el tramo que más distrae); marcador 70% en el muro antes de la zona de bloques pequeños | Wiki: Scenery, Difficulty y markers |
| 80% | 1:26 (86 s) | 26.0 | Marcador 80% sobre un bloque pequeño (el marcador más pequeño de todo el juego) | Wiki: Trivia y markers |
| 83% | 1:29 (89 s) | 26.9 | Cambio de estación: invierno → primavera; flores y pasto hasta el final | Wiki: Scenery |
| 90% | 1:36 (96 s) | 29.1 | Marcador 90% a la derecha del camino, sobre un bloque con pasto | Wiki: Percentage markers |
| 100% | 1:47 (107 s) | 32.2 | Final; la wiki anota que el final «tiene muchos huecos y se puede salir del mapa»; marcador 100% no se muestra | Wiki: Trivia |

**Zonas (derivadas de los % de la wiki):**

| Zona | % | Tiempo derivado | Compases derivados | Rol | Dificultad percibida |
|---|---|---|---|---|---|
| Intro | 0–20% | 0:00–0:21 | 1–7 | Presenta cubos alternos; camino que sube/baja desde 15% | Muy baja |
| Verso 1 | 20–40% | 0:21–0:43 | 7–13 | Cubos al mismo ritmo (22–40%); 1ª corona al inicio | Baja |
| Puente | 40–58% | 0:43–1:02 | 13–19 | Camino sigue subiendo; pilares laterales al ritmo; 2ª corona al inicio | Baja |
| Estrechamiento | 58–70% | 1:02–1:15 | 19–23 | Rieles laterales que estrechan; mismo ritmo | Baja a media |
| Clímax visual | 70–83% | 1:15–1:29 | 23–27 | Muchos cubos distraen; 3ª corona al inicio | **La más alta del nivel** (según la wiki) |
| Coda | 83–100% | 1:29–1:47 | 27–32 | Primavera: flores y pasto | Baja |

**Por qué es un buen primer nivel (análisis):**
- **Tempo lento (70 BPM):** la wiki lo señala como la razón de su facilidad: pulsos de 0.857 s dan mucho tiempo entre taps.
- **Un solo gimmick rítmico, repetido:** cubos que emergen alternando lados y el camino que sube y baja «al ritmo» actúan como metrónomo visual (la misma idea reaparece en 22–40%).
- **La dificultad no viene de los taps sino de la distracción visual:** a 70% «aparecen muchos más bloques rápidamente, haciendo más difícil concentrarse en la línea»; la nieve que cae distrae y la wiki recomienda bajar gráficos.
- **Cierre con transición temática:** el cambio de estación a 83% marca el final como una «coda» y es el recurso de puntuación más claro del nivel.
- **Las coronas se movieron con los parches (historial de la wiki):** 29/69/99 → 29/60/69 → 24/56/83 → **20/40/70** (actual). Las posiciones actuales (20/40/70) son más tempranas que la mediana del corpus (26/58/92); **[Inferencia]** en un nivel fácil conviene tener checkpoints frecuentes para que ningún tramo largo quede sin ellos.
- **Versión inicial más difícil:** la wiki indica que en la primera versión el camino era más estrecho.

**Lo que Claude puede copiar de aquí [Inferencia]:** usar un BPM bajo, repetir un solo patrón visual al pulso, concentrar la dificultad en un tramo (70–83%) y cerrar con una transición temática. Videos: https://www.youtube.com/watch?v=OJfN6asIT0A (Benztar) y https://www.youtube.com/watch?v=1i9J2RNavdk (versión Pre-Alpha, para comparar el camino más estrecho). Wiki: https://dancingline.fandom.com/wiki/The_Winter

### 16.2 Ejemplo difícil: The Chaos (4.5★)

**Ficha (wiki):** Duración 1:50 (110 s) · compás 6/8, re menor · empieza «Eighth note = 136 BPM» y acelera hasta 144 BPM hacia el final · pista con licencia «Guardians» (Bob Bradley & Terry Devine-King; remix dubstep de «Light Year», acortada por Cheetah Mobile) · coronas (tabla Levels) 40% / 53% / 100% · caídas: 6 (5 si no se toma el desvío de la gema 7) · dificultad de gemas: gema 2 = 1.5★, gema 5 = 3★, gema 10 = 4★ · primer nivel en 6/8, primer nivel sin niebla, solo colores cálidos.

**Rejilla derivada [Incierto: la wiki dice «Eighth note = 136 BPM»; se interpreta que el pulso contado es la corchea]:** corchea = 60/136 = 0.441 s (al inicio) → 60/144 = 0.417 s (al final); un compás de 6/8 = 6 corcheas ≈ 2.65 s → 2.50 s; el nivel contiene ≈ 250 corcheas ≈ 42 compases **[derivado]**. Con ese ritmo, las «7 taps seguidas» ocupan ≈ 3 s si cada tap cae en una corchea **[Inferencia]**.

![The Chaos: montaje con 3 fotogramas (25/50/75% del video)](images/montages/the-chaos-montage-25-50-75.jpg)
![The Chaos: fotograma al 25% del video](images/frames/the-chaos-f25-LWCXHy50inA.jpg)
![The Chaos: fotograma al 50% del video; se ve una corona sobre el camino amarillo con líneas rojas](images/frames/the-chaos-f50-LWCXHy50inA.jpg)
![The Chaos: fotograma al 75% del video; camino rojo en zigzag y pilares](images/frames/the-chaos-f75-LWCXHy50inA.jpg)
![The Chaos: marcador 40% (captura de la wiki)](images/wiki/markers/the-chaos-pg-the-40-marker-in-the-chaos.jpg)
![The Chaos: marcador 30% (captura de la wiki)](images/wiki/markers/the-chaos-pg-the-30-marker-in-the-chaos.jpg)
![The Chaos: icono en la wiki](images/wiki/the-chaos-icon-the-chaos.jpg)

*Qué muestran:* fondo marrón-naranja con bloques planos flotando y un haz de luz dorada (25%); un camino amarillo con tramos de líneas rojas paralelas y una corona (50%); un camino estrecho rojo en zigzag junto a pilares escalonados (75%). Son fotogramas del video, no equivalen exactamente a los % del nivel.

**Línea de tiempo (porcentajes y descripción de la wiki; tiempos y compases derivados):**

| % nivel | t derivado | Compás aprox. (derivado) | Qué ocurre (wiki) | Fuente |
|---|---|---|---|---|
| 0% | 0:00 (0 s) | 1 | Camino en forma de puente amarillo que se forma cayendo del cielo; bajo él, bloques grandes de tonos amarillo/naranja; bloques planos naranja oscuro flotando en ángulos extraños. Caminos anchos y patrón de taps simple | Wiki: Landscape y Difficulty |
| 10% | 0:11 (11 s) | 5 | Desde aquí empiezan los **taps rápidos consecutivos**; la estrategia de la wiki: «después del 10% sigue la melodía principal» | Wiki: Difficulty y Strategy |
| 30% | 0:33 (33 s) | 14 | Marcador 30% sobre el camino antes de una caída (en la versión 2017 el camino era más delgado en 0–33%) | Wiki: markers y versión 2017 |
| 40% | 0:44 (44 s) | 18 | **1ª corona** (tabla Levels). Marcador 40% sobre el camino | Wiki: tabla y markers |
| 42% | 0:46 (46 s) | 19 | Empieza el tramo donde **el camino se forma a menos de 2 s del cubo** (difícil de predecir) | Wiki: Difficulty |
| 50% | 0:55 (55 s) | 22 | Fin del tramo anterior (42–50%). La mitad inicial es «forma de puente»; el marcador 50% flota sobre pilares móviles (sólo visible con glitches de widescreen) | Wiki: Landscape y markers |
| 53% | 0:58 (58 s) | 23 | **2ª corona** (tabla Levels) | Wiki: tabla Levels |
| 60% | 1:06 (66 s) | 26 | Desde aquí hasta 100% «la dificultad aumenta drásticamente por el camino estrecho»: si no se toca a tiempo, el cubo cae al abismo | Wiki: Difficulty |
| 80% | 1:28 (88 s) | 35 | Comienza el último 20% («practica el último 20%»): taps al ritmo que sube hacia 144 BPM | Wiki: Strategy |
| 100% | 1:50 (110 s) | 43 | Pirámide final con otra pirámide debajo (efecto de reflejo). **3ª corona** al 100% según la tabla | Wiki: Landscape y tabla Levels |

**Secuencia de escenografía en orden narrativo (la wiki da el orden, NO los porcentajes):** (1) puente amarillo que se forma desde el cielo; (2) pasillo de líneas rojas paralelas; (3) el puente se estrecha y se vuelve marrón, con líneas beige y marrones cruzadas debajo; (4) aparecen varios caminos falsos inclinados a ambos lados; (5) pilares marrones disparan hacia la línea y se detienen justo antes de aplastarla; (6) pirámide «reflejada». **Los porcentajes de cada uno no están documentados en el texto**; no se asignan para no inventarlos. **Una excepción visible:** la captura del marcador «40%» de la wiki muestra ese marcador sobre el pasillo de líneas rojas paralelas, o sea que ese pasillo está en torno a 40% (≈ 0:44 derivado); la captura del marcador 30% está antes de una caída.

**Zonas (derivadas de los % de la wiki):**

| Zona | % | Tiempo derivado | Rol | Dificultad (wiki) |
|---|---|---|---|---|
| Intro | 0–10% | 0:00–0:11 | Camino ancho, patrón simple, puente que se forma | Baja |
| Desarrollo | 10–42% | 0:11–0:46 | Taps rápidos consecutivos; seguir la melodía; 1ª corona a 40% | Media-alta |
| Prueba de lectura | 42–50% | 0:46–0:55 | El camino aparece a < 2 s | Alta (información tardía) |
| Puente | 50–60% | 0:55–1:06 | 2ª corona a 53%; transición a camino estrecho | Media-alta |
| Clímax | 60–80% | 1:06–1:28 | Camino estrecho; la ráfaga de 7 taps (posición exacta no documentada) | **Muy alta** |
| Final | 80–100% | 1:28–1:50 | Taps al ritmo que acelera (144 BPM); pilares y pirámide | **Muy alta** |

**Por qué es difícil (análisis):**
- **Densidad de taps, no sorpresa:** la wiki dice que el camino suele ser obvio y relativamente ancho; la dificultad es la «cantidad extrema de taps rápidos consecutivos» (hasta 7 de ida y vuelta).
- **Aceleración como mecánica central:** el tempo pasa de 136 a 144 BPM en los últimos taps; la wiki afirma que su % de completado es notablemente menor que el de otros niveles de 130+ BPM por ese salto final; su Steam «Perfect» es 27.5% (Sección 4).
- **Información tardía (42–50%):** el camino se forma a < 2 s; el jugador debe seguir la música, no el camino.
- **Rutas y atajos:** hay atajos que reducen 7 taps a 5 o 3 y se puede tocar 1–2 veces cuando deberían ser 4, pero sólo en las partes tempranas.
- **Guías y rendimiento:** con la actualización de The Racing se añadieron guías a todos los niveles (excepto Racing), lo que lo hace «mucho más fácil»; el lag en dispositivos antiguos y la calidad Ultra empeoran la experiencia.
- **Primer nivel sin niebla, 6/8 y paleta cálida:** identidad visual fuerte (wiki: «sólo colores cálidos», inspirado posiblemente en el infierno o un mundo distorsionado).

**Lo que Claude puede copiar de aquí [Inferencia]:** crecer en densidad en vez de en trampas, usar el tempo como palanca final, dar una prueba de «información tardía» en la mitad y mantener una paleta restringida. Video: https://www.youtube.com/watch?v=LWCXHy50inA (Benztar, widescreen); glitch de niebla: https://www.youtube.com/watch?v=KKHR_a9wMiU. Wiki: https://dancingline.fandom.com/wiki/The_Chaos

### 16.3 Comparación lado a lado
| Rasgo | The Winter | The Chaos |
|---|---|---|
| Dificultad wiki | 1★ | 4.5★ |
| Steam «Perfect» | 52.1% | 27.5% |
| BPM / compás | 70 (constante) / 4/4 | 136→144 (corcheas) / 6/8 |
| Duración | 1:47 | 1:50 |
| Coronas % | 20 / 40 / 70 | 40 / 53 / 100 |
| Fuente de dificultad | Distracción visual en 70–83% | Densidad de taps y estrechez en 60–100%; tempo final |
| Gimmick | Cubos y camino que laten al pulso; cambio de estación | Puente que se forma, caminos falsos, pilares; aceleración |
| Paleta | Blancos/azules pálidos → verde y flores | Sólo cálidos (amarillo, naranja, marrón, rojo) |

**Lección común:** con casi la misma duración (≈1:48) la diferencia de dificultad sale del BPM, de la densidad de taps y del ancho; por eso la plantilla de la Sección 15 parametriza esas tres variables.


---

## 17. Fuentes de música libre (royalty-free / Creative Commons) para un nivel propio

> **Verificación (4 nov 2026, hora de Colombia):** cada enlace se abrió con curl o con la herramienta de lectura de páginas web. Los datos de licencia salen de las páginas oficiales citadas. **Las licencias son por pista**: antes de usar cualquier archivo, abre su página y confirma la licencia exacta. Esto no es asesoría legal.

### 17.1 Fuentes verificadas
| Fuente | Enlace | Licencia | ¿Uso comercial? | ¿Atribución? | Notas verificadas |
|---|---|---|---|---|---|
| Incompetech (Kevin MacLeod) | https://incompetech.com/music/royalty-free/music.html | Creative Commons Atribución 4.0 (CC BY 4.0); licencia comercial de pago sin crédito | Sí (su FAQ: «Is this music free to use? Yes»; permite monetizar videos) | **Sí**, con el texto: `Título Kevin MacLeod (incompetech.com) Licensed under Creative Commons: By Attribution 4.0 https://creativecommons.org/licenses/by/4.0/`; en videojuegos va en la pantalla de créditos | El catálogo lista **BPM, duración, género y «feel»** de cada pista y permite filtrar por género y «feel»; se puede cambiar la música (hay que indicar qué partes son tuyas). FAQ: https://incompetech.com/music/royalty-free/faq.html |
| Free Music Archive (FMA) | https://freemusicarchive.org/ | Creative Commons, **distinta por pista** (se ve a la izquierda de la página de cada pista; hay filtro de licencia) | Depende: CC BY y CC BY-SA sí; las CC BY-NC no (un juego de pago o monetizado es comercial) | Sí en todas las CC (título, artista, origen y licencia) | Guía de licencias: https://freemusicarchive.org/License_Guide; ayuda: https://freemusicarchive.org/help; términos: https://freemusicarchive.org/Terms_of_Use |
| ccMixter | https://ccmixter.org/ | Creative Commons, **distinta por pista** | Depende de cada pista (revisar la licencia) | Sí, en la forma que pida el autor | Términos: https://ccmixter.org/terms («Different Creative Commons licenses may apply to different tracks»). Útil para remixes y *stems* |
| OpenGameArt (música) | https://opengameart.org/art-search-advanced?keys=&field_art_type_tid%5B%5D=12 | CC0, CC-BY 3.0/4.0, OGA-BY 3.0, CC-BY-SA 3.0/4.0, GPL (según cada obra) | Sí en todas, respetando la licencia | CC0: no. CC-BY, OGA-BY y CC-BY-SA: sí. | FAQ: https://opengameart.org/content/faq. **CC-BY y CC-BY-SA no permiten DRM** (plataformas como iOS o Xbox lo usan; Steam y Android pueden usarlo o no); **OGA-BY** quita esa restricción: https://opengameart.org/content/oga-by-30-faq. CC-BY-SA exige distribuir derivados con la misma licencia |
| Pixabay Music | https://pixabay.com/music/ | Pixabay Content License | Sí | **No** es obligatoria (se agradece) | Resumen: https://pixabay.com/service/license-summary/. Se puede modificar; **no** se puede vender ni distribuir la pista de forma independiente (*standalone*) ni usarla de modo engañoso. Nota: curl devuelve 403 (bloqueo anti-bots) pero las páginas cargan con la herramienta de lectura |
| YouTube Audio Library | https://www.youtube.com/audiolibrary | Licencia de la biblioteca (sin atribución) o Creative Commons (con atribución), según la pista | La ayuda oficial habla de **videos** monetizados; el uso dentro de un videojuego **no está aclarado en esa página** **[Incierto]** | Según la pista (filtro «Attribution required / not required») | Requiere iniciar sesión en YouTube Studio (el enlace redirige al inicio de sesión). Ayuda: https://support.google.com/youtube/answer/3376882. Filtros por género, mood, duración y atribución. Para un juego, preferir las fuentes de arriba |
| Musopen | https://musopen.org/ | Dominio público o Creative Commons **según cada grabación** (iconos de licencia por pista) | Sí si es dominio público (su FAQ: aun «sold for profit»); CC-BY-NC no | Dominio público/CC0: no; CC-BY: sí | FAQ: https://musopen.org/faq/ (aclara que **composición y grabación son derechos distintos** y que el usuario debe verificar el estado); términos: https://musopen.org/tos/. curl devuelve 403 pero las páginas cargan con la herramienta de lectura. Ideal para clásica |

**Descartadas tras comprobar:** FreePD (https://freepd.com/ muestra «Site Closed»; el servicio cerró), Uppbeat (respondió 429 y no pude verificar sus condiciones) y otras fuentes de las que no pude confirmar la licencia en una página oficial.

### 17.2 Qué licencia elegir para un juego propio
- **Lo más simple:** CC0 (OpenGameArt) o Pixabay (sin atribución), o CC BY (Incompetech) con pantalla de créditos.
- **Evitar CC BY-NC** si el juego será de pago, con anuncios o monetizado.
- **CC BY-SA:** obliga a que las versiones modificadas de la música se compartan con la misma licencia (no suele afectar al código del juego, pero consulta cada caso).
- **DRM/plataformas cerradas:** con CC-BY puede haber conflicto; usar OGA-BY o CC0.
- **Guardar evidencia:** captura de la página de la pista con la licencia y la fecha, y copia del texto de atribución (Incompetech lo recomienda).

### 17.3 Cómo elegir una pista que funcione como nivel de Dancing Line
Derivado de la investigación (Secciones 4, 6, 12 y 16):
1. **Pulso claro y constante:** percusión o notas bien marcadas; evita el rubato (piano con tempo libre), porque los taps se anclan a una rejilla fija.
2. **BPM de 100–150:** el BPM mediano del corpus es 120 y la dificultad sube con el BPM (promedios 1.7★ si <90, 2.4★ en 90–119, 2.9★ en 120–139, 4.3★ si ≥140). Para un primer nivel, 70–100 BPM (*The Winter*, 70 BPM) y para uno exigente 140+ (*The Chinese Garden*, 148 BPM).
3. **Estructura dinámica:** intro suave → estrofa → build → drop → coda, con cambios audibles que se puedan mapear a zonas (Sección 15.6).
4. **Duración de 1:45–2:30** (la mediana del corpus es 2:03); si es más larga, recórtala o usa una versión editada (como hizo el juego con «Guardians» o «The Crystal Chamber», recortadas).
5. **Compás conocido:** 4/4 es lo más simple; 6/8 o 3/4 funcionan pero cambian el patrón de taps (*The Chaos*, *The Cathedral*).
6. **Capas separables:** melodía + percusión distinguibles, para escoger qué se sigue en cada zona.
7. **Cambios de tempo o compás:** sólo si los documentas como tramos (Sección 15.2).
8. **Licencia verificada y anotada** antes de empezar a diseñar.

**Dónde buscar rápido [Inferencia]:** en Incompetech, filtrar por género y «feel» y revisar la columna BPM; en la YouTube Audio Library, filtrar por género, mood y duración; en FMA, filtrar por licencia; en OpenGameArt, buscar música con licencia CC0 u OGA-BY.

### 17.4 Nota sobre derechos de autor
Las canciones de los niveles originales **tienen derechos de autor** y no deben reutilizarse en un juego o nivel propio. La wiki las describe como música con licencia (p. ej. «La Serenissima» de Igor Dvorkin, Duncan Pittock y Ellie Kidd en *The Winter*; «Guardians» de Bob Bradley y Terry Devine-King en *The Chaos*, que Cheetah Mobile acortó), y otras son canciones comerciales (p. ej. «Faded» y «Alone» de Alan Walker, «Despacito»). Usarlas en un proyecto propio o distribuirlas requiere permiso o licencia de sus titulares; las plantillas de fans y los niveles de la Community Edition no cambian esa situación. Para aprender, analiza los niveles y sus videos; para crear, usa música con licencia verificada. Esto es información general, no asesoría legal.
