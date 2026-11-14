# Plan: historia, economía y primera publicación de Mixing Line

Escrito el 13/11/2026 a partir del pedido del dueño (`PEDIDO_FUTURO_DUENO.md`,
su texto íntegro). Es el plan "muy fuerte para nunca perder el hilo": qué se
hace, en qué orden, con qué números y cómo se sabe que está bien hecho.
**Nada de esto está construido todavía**: es el estudio y el plan. Cada fase
se aprueba con el dueño antes de empezarla.

Cómo usarlo:
- Antes de tocar cualquier fase, leer la sección 0 (calidad) y la fase entera.
- Al acabar una fase: marcarla HECHA aquí con fecha, apuntarla en el README
  y en la memoria, y anotar lo que dijo el dueño.
- Los números de la economía (sección 2) son la PRIMERA propuesta: se
  ajustan con lo que digan las métricas (2.9), no a ojo.

---

## 0. La regla de calidad: bien desde el primer intento

El dueño: "cuando haces diseños de UI o de animales 3D, se cumple con la
tarea pero el primer intento es bastante mediocre y requiere de varios
prompts adicionales". Para no repetirlo, TODA tarea visual sigue este
protocolo antes de enseñarse:

1. **Referencias primero.** Mirar lo que ya le gusta (memoria
   `estilo-visual-mixing-line`: nogal y latón en menús, vóxel, nada
   infantil; en niveles pastel vivo y contrastado) y 2-3 referencias del
   género. Escribir en 3 líneas la idea ANTES de construir.
2. **Componer, no repartir.** Pocas formas grandes, una idea por pantalla,
   lo importante a la vista (lección de las portadas: lo alto al fondo).
3. **Verlo con Play** (laptop nueva): capturas en pantalla baja (móvil
   apaisado ≈ 1094×410) y normal. Revisar contra esta lista:
   - ¿Se lee todo? (contraste, tamaño, nada tapado, nada cortado)
   - ¿Un solo estilo? (sin colores sueltos por sección, sin emojis crudos,
     sin símbolos que la fuente no dibuja: ✦ ↻ ▾ salen como cuadritos)
   - ¿Se ve vivo? (algo se mueve con intención, no adorno por adorno)
   - ¿Funciona en móvil, PC y mando?
4. **Una segunda vuelta propia** sobre lo que salga flojo, y solo entonces
   enseñarlo, con lo que se decidió y por qué.
5. Si hay que elegir un rumbo de arte, preguntar ANTES con 2-3 bocetos,
   no después de construir uno.

---

## 1. Lo que pide el dueño, en corto

1. Una **economía** de tres recursos ganados jugando: **notas** (moneda),
   **corazones** (revivir en un checkpoint) y **cubos** (jugar un intento de
   un nivel aún no desbloqueado). La **guía** de giros cuesta unas notas.
   Jugar los niveles que ya tienes es SIEMPRE gratis y sin vidas.
   Nadie casual se queda sin recursos; inflación moderada; minijuegos
   útiles, sociales y equilibrados; los Robux no deben dar ventaja de
   progreso.
2. Un **modo historia**: la línea recorre y sobrevive por un motivo; las
   skins tienen lore; cinemática y tutorial completo la primera vez (la
   historia y qué hace cada cosa del lobby); personajes; biomas que se
   desbloquean por capítulos con sus portales y niveles ocultos; sucesos de
   historia locales por jugador (como los animales).
3. El **editor** completo y pulido, abierto a todos desde el inicio; la
   interfaz de niveles y perfil pulida; la vista previa de cada nivel como
   portada ilustrada (HECHO el 13/11: `LevelCovers`).
4. **Tres niveles bien hechos** para la primera publicación, siguiendo el
   plan de aprendizaje de niveles.
5. A futuro, **modos de juego en el editor** sin salir del botón único
   (p. ej. dos líneas espejo con caminos distintos).
6. Un fallo visto por él: **montando una vaca, los demás te ven montando en
   el aire** (los animales son de cada jugador; tu personaje no).

---

## 2. Estudio de la economía

(Los números de "hoy" salen del código el 13/11/2026; ver 2.1.)

### 2.1 Cómo está hoy (leído del código)

**Lo que da notas:**
| Fuente | Cuánto | Límite | Dónde |
|---|---|---|---|
| Partida completada | 20 + 3 por diamante + 6 por corona (máx. 68) | **ninguno: cada vez** | `Skins.reward` |
| Partida sin acabar | hasta 12 por lo recorrido + 2/diamante + 4/corona | ninguno | `Skins.reward` |
| Cofre diario (racha) | 50, 75, 100, 150, 200, 300, 500 (día 1→7) | 1/día | `Daily.CHEST` |
| Desafío diario | 250 | 1/día | `Daily.CHALLENGE_REWARD` |
| Minijuegos de puntos (simón, baldosas, notas, mesa) | 0,5-2 por punto, tope por partida 12-40 | **200/día entre todos**, espera 30-120 s | `Minigames.GAMES`, `DAILY_CAP` |
| Laberinto | 25 | cada 10 min | `Minigames.GAMES.maze` |
| Torre del parkour | 120 la 1ª vez, luego 30 | cada 10 min | `Minigames.PARKOUR` |
| Pesca | 0-25 por pez (60 si repites un raro) | sin tope | `Minigames.fish` |
| Eventos de animales | 25-40 cada uno | con espera | `AnimalEvents` |
| Tareas con animales | 3 cada una | 20 al día (60) | `AnimalEvents.TASK_*` |
| Academia del editor | 100 | una vez | `Minigames.TUTOR_REWARD` |
| Logros (17) | 2.345 en total | una vez | `Achievements` |
| VIP (Robux) | ×1,5 a casi todo | para siempre | `Premium.VIP_BONUS` |
| Notas x2 (Robux) | ×2, 30 min | — | `Premium` |
| Paquetes (Robux) | 500 / 1.500 / 5.000 notas | — | `Premium` |

**En qué se gastan:**
- 59 líneas, estelas y adornos: de 150 a 1.800 (mediana 400): **25.500** todas.
- 36 personajes: Rara 2.500 (6), Épica 4.000 (16), Legendaria 6.500 (14):
  **170.000** todos.
- 5 títulos: 400 a 6.000: **11.300**.
- Ofertas: −30 a −50 % en tres cosas cada 6 h.
- **Nada más.** Continuar desde un checkpoint es gratis; la guía es gratis;
  todos los niveles están abiertos. No existen corazones ni cubos.

**Total para tenerlo todo: ≈ 206.800 notas.**

### 2.2 Qué dicen los números

- **Un jugador casual** (15-20 min al día: unas 8 partidas, el cofre, a
  veces el desafío, algún minijuego) junta **≈ 450-550 notas al día**:
  una línea barata el primer día, un personaje raro en una semana, todo en
  más de un año. Esa curva está **bien** para lo cosmético.
- **El agujero**: repetir un nivel que ya dominas paga lo mismo siempre,
  diamantes y coronas incluidos. Unos 2 min por 68 notas son **≈ 2.000 por
  hora** (3.000 con VIP): un jugador dedicado lo compra todo en 2-3 meses y
  las notas dejan de valer. Es lo primero que hay que cerrar.
- **No hay en qué gastar fuera de la tienda**: cuando alguien lo tiene
  todo, las notas se acumulan sin uso (inflación). Corazones, guía y cubos
  son justo los sumideros que faltan.
- **Los minijuegos están razonables** (tope de 200 al día), pero premian
  igual solo que acompañado, y la pesca no tiene tope.

### 2.3 Las reglas que propongo (correcciones y añadidos al pedido)

1. **Jugar siempre es gratis.** Ningún recurso hace falta para jugar un
   nivel desbloqueado, ni para reintentarlo (como pidió el dueño).
2. **Se paga por PROGRESAR, no por repetir**: completar un nivel por
   primera vez da un premio grande (**+150**); cada diamante y corona
   pagan **solo la primera vez** que los coges; repetir da **20** (o 10 sin
   acabar) y el **primer completado del día** de cada nivel, +20. Así
   repetir sigue valiendo algo, pero ya no es una fábrica.
3. **Desbloquear por COMPLETAR, no por "perfecto"** (corrección al
   pedido): exigir el perfecto para seguir frena justo al jugador casual que
   el dueño quiere cuidar. Lo PERFECTO abre lo **extra**: los niveles
   ocultos de cada bioma, un cubo y un sello del capítulo.
4. **Los Robux, sin ventaja** (cómo cumplir las dos cosas que pide): se
   pueden comprar corazones con Robux, PERO hay un **tope de 10 corazones**
   guardados, y una partida en la que reviviste **no cuenta** para récords,
   "perfecto", el desafío diario ni el salón de la fama. Así un corazón
   comprado es comodidad, no ventaja. El VIP ×1,5 se queda (ya está
   vendido), pero no aplica a premios de primera vez ni a logros.
5. **Nadie se queda sin nada**: cada día el cofre regala 1 corazón (3 el
   día 7 de racha); completar un nivel por primera vez regala 1; si tienes
   0 corazones y 0 notas, el primer reintento del día en ese nivel te da un
   corazón de cortesía. En el capítulo 1, revivir es gratis (aprender).
6. **Todo en el servidor** (como ya se hace con las corridas): premios,
   precios, topes y esperas los decide el servidor; el cliente solo pide.

### 2.4 Corazones (latidos)

- **Para qué**: revivir en el último checkpoint de una partida (hoy
  gratis). Una vez por checkpoint.
- **Cómo se ganan**: cofre (1/día, 3 en el 7º), primer completado de un
  nivel (1), logros, el desafío diario (1), y comprados.
- **Precio** (corregido por el dueño, 13/11: "un costo considerable"): **150 notas** uno, **650** el paquete
  de 5; con Robux, paquetes pequeños (respetando el tope de 10).
- **Tope**: 10 guardados.
- **Lo que NO hacen**: no cuentan para récords ni "perfecto" (ver 2.3.4).

### 2.5 La guía

- La guía de giros (hoy gratis) ayuda a aprender. Propuesta: **gratis en
  el capítulo 1 y en tus 3 primeros intentos de cada nivel**; después,
  **10 notas por partida con guía**, o **150 notas para tenerla siempre en
  ese nivel**. Es "poco pero notable", como pidió el dueño, y nunca bloquea
  a quien está aprendiendo.

### 2.6 Cubos (fragmentos de la Línea)

- **Para qué**: un **intento** de un nivel aún bloqueado (de tu mundo o de
  otro). No lo desbloquea; si lo completas, el récord queda guardado para
  cuando lo desbloquees.
- **Cómo se ganan**: 1 al completar un capítulo, 1 por cada nivel en
  perfecto (primera vez), 1 en el desafío semanal, logros. **Con notas:
  300** cada uno. Tope: 5.
- Nunca hacen falta para la historia: son para los curiosos.

### 2.7 Precios de la tienda: se quedan

La escala de la tienda está bien para la curva casual (2.2). Solo dos
ajustes: los **ecos (personajes) ganan su ficha de lore**, y se añaden
sumideros de prestigio que no inflan: **sellos de capítulo** (marco para
la placa) y **re-teñir** un eco ya tuyo (200 notas).

### 2.8 Minijuegos: sociales y equilibrados

- Se queda el tope de **200 al día** entre todos.
- **+25 % jugando con otra persona** (los de mesa ya pagan 15 contra una
  persona y 5 contra la máquina: llevarlo a todos).
- **Récords semanales entre amigos** con **títulos** de premio (no notas:
  dan orgullo sin inflar).
- **Pesca con tope** (100 al día), como los demás.

### 2.9 Medirlo para ajustarlo

Cada vez que entra o sale un recurso, registrarlo con
`AnalyticsService:LogEconomyEvent` (fuente/sumidero, cuánto, de qué). Roblox
lo enseña en el panel de la experiencia: así se ve si las notas suben sin
freno o si a alguien le faltan corazones, y los números se ajustan con
datos. Objetivos: casual 400-500 notas/día; un personaje raro en una
semana; nadie con 0 corazones más de un día.

### 2.10 La curva de un jugador nuevo (objetivo)

- **Día 1**: prólogo y primer nivel guiado; 2-3 niveles; ≈ 800 notas
  (primeros completados + Academia + logros fáciles) → su **primera línea**.
- **Semana 1**: capítulo 1 completo, entra al 2; ≈ 3.500 → su **primer
  eco (personaje raro)**; ha usado y recuperado corazones.
- **Mes 1**: capítulos 1-3; ha probado un nivel bloqueado con un cubo;
  2-3 ecos; algún título.

---

## 3. La historia

### 3.1 La idea (propuesta para que el dueño elija o cambie)

**"La Gran Mezcla".** El mundo de Mixing Line era una canción: cada bioma,
un canal de una mesa de mezclas (la primavera, la melodía; el desierto, el
ritmo; la nieve, la armonía; el volcán, los graves). Una noche llegó **el
Silencio**, una bruma gris que borra el color y el sonido, y cortó los
canales: los mundos se apagaron y su música se partió en notas sueltas.

**La Línea** es lo último que quedó sonando: un trazo vivo que solo existe
mientras avanza al pulso. No puede parar (por eso avanza sola) y solo gira
con el golpe (por eso un botón). Su viaje es devolver cada canal a la mesa:
cada nivel es un tramo de canción que vuelve a sonar al recorrerlo.

Encaja con lo que ya hay, sin rehacer nada:
- **Notas** = el sonido recuperado (la moneda ya se llama así).
- **Corazones** = **latidos**: la Línea vive del pulso; un latido guardado
  la devuelve al último checkpoint (los checkpoints ya son cajas con
  corazón o corona).
- **Cubos** = **fragmentos de la Línea** (el juego es de cubos y vóxeles):
  con uno, un portal cerrado deja pasar UNA vez, como un ensayo.
- **Diamantes y coronas** = lo que el Silencio no logró borrar.
- **El campamento** (el lobby) = el **Campamento de los Mezcladores**, la
  gente que viaja con la Línea y la ayuda; **la cúpula** protege el
  campamento del Silencio; **los portales de los mundos** ya existen.
- **Las skins** = **ecos**: personajes que la Línea fue despertando y que
  ahora pueden correr en su lugar. Cada uno con una ficha de lore (2-3
  frases) en la tienda: de dónde viene y qué canción guarda. Morita y la
  Pareja de gala (familia del dueño) como ecos especiales del campamento.
- **Los títulos y el salón de la fama** = los Mezcladores reconocidos.

### 3.2 Los personajes

- **La Afinadora** (o el Afinador; que elija el dueño): la vieja
  técnica de sonido de la cabaña, guía de la historia y del tutorial. Voz
  cálida, frases cortas. Vive en la cabaña de la plaza.
- **El Profe Noob**: ya existe (Academia del editor). En la historia, el
  **constructor de caminos**: enseña a hacer niveles ("caminos nuevos para
  la Línea"). Une el editor con el lore.
- **El Tendero**: ya existe (tu avatar en la tienda). Guarda los ecos.
- **El Silencio**: no es un monstruo; es ausencia. Se ve como bruma gris,
  niveles desaturados y el "apagón" que ya se usó como recurso. Al final de
  cada capítulo, un tramo donde el Silencio persigue a la Línea.
- **Guardianes de cada mundo** (uno por bioma): un animal grande de vóxel
  que custodia el portal (en la primavera un ciervo, en el desierto un
  camello viejo, en la nieve un zorro blanco, en el volcán una salamandra).
  Aparecen al completar su canal.

### 3.3 Por capítulos

- **Prólogo** (primera vez): cinemática + tutorial (3.4). Primer nivel
  guiado.
- **Capítulo 1 — La melodía (Primavera)**: Primera Luz + 1-2 niveles.
- **Capítulo 2 — El ritmo (Desierto)**: Ruta de Ámbar (rehecha) + las
  prácticas convertidas en niveles.
- **Capítulo 3 — La armonía (Nieve)**: Senda de Escarcha + …
- **Capítulo 4 — Los graves (Volcán)**: La Fragua + …
- **Final — La Gran Mezcla**: un nivel que cruza los cuatro mundos.
- Cada bioma con **niveles ocultos** tras su portal (se abren con la
  maestría del capítulo, ver 2.6) y lore suelto (notas de los Mezcladores
  escondidas en el lobby).

### 3.4 La primera vez: cinemática y tutorial

Objetivo: completo pero no sofocante (el dueño). Regla: **mostrar, no
explicar**; nunca más de una frase por pantalla; todo se puede saltar.

1. **Cinemática (60-90 s, saltable)**: cámara por la mesa de mezclas con
   los cuatro canales encendidos → llega el Silencio y los apaga → queda una
   chispa: la Línea → la Afinadora la recoge y la lleva al campamento.
2. **Primer nivel, guiado** (antes de ver el lobby): "toca al golpe" con la
   guía puesta, sin poder perder del todo (corazones gratis en el tutorial).
3. **El campamento, en 5 paradas cortas** (la Afinadora te lleva): la
   plaza y JUGAR; la tienda (los ecos); el cofre diario; el taller (el
   editor, con el Profe Noob); los portales de los mundos. Lo demás
   (minijuegos, pesca, animales) se descubre solo, con un aviso la primera
   vez que te acercas.
4. Se guarda en el progreso (`_story.prologue = true`); se puede repetir
   desde Perfil.

### 3.5 Cómo se hace técnicamente

Como los animales y los amigos: **cada jugador ve su propia historia** en
el lobby (cliente), y el servidor guarda en qué punto va (`_story`) y da
los premios. Un módulo `Story` (datos de capítulos, quién dice qué, qué
desbloquea) con pruebas, y un `StoryClient` que monta las escenas locales
(personajes, cámara, diálogos). Las cinemáticas, con la cámara por
puntos clave (lo mismo que las claves de cámara de los niveles).

---

## 4. El editor y los modos de juego

### 4.1 El editor para todos

Ya está abierto (`Config.editorOpen`) con fases 1-8 hechas. Falta, en este
orden: probarlo jugando entero (línea de tiempo, menú circular,
herramientas de zona), pulir lo que falle, y un **"Mis primeros pasos"**
dentro de la historia (el Profe Noob) para que un jugador nuevo haga un
camino de 30 s en 5 minutos. La sala de la Comunidad (hoy un cartel)
mostrará los niveles aprobados en revisión.

### 4.2 Modos de juego sin salir del botón único

Todos con UN botón y la misma regla (tocar = girar 90°). Se activan en el
editor por tramos, como triggers.

1. **Dos líneas espejo** (lo que propuso el dueño): un toque gira las dos;
   cada una tiene su camino. Hay que mirar las dos.
2. **El eco**: una línea fantasma repite tus giros medio golpe después;
   el camino está hecho para que el eco también sobreviva.
3. **Gravedad del revés**: un tramo donde la línea corre por el techo
   (la cámara rota 180°).
4. **A oscuras**: solo se ve un círculo de luz alrededor de la línea;
   la música avisa los giros.
5. **Puertas de color**: la línea cambia de color al pisar una placa y
   solo cruza las puertas de su color (el camino decide, no un botón).
6. **Camino que nace al ritmo**: el suelo aparece justo a tiempo, golpe
   a golpe (ya hay animaciones de construcción: es llevarlo al límite).
7. **Espejo de pantalla**: la imagen se voltea un tramo (izquierda es
   derecha); confunde la vista, no la regla.
8. **Tempo que cambia**: la canción acelera o frena y la línea con ella
   (ya hay triggers de velocidad).
9. **Doble giro**: placas donde un toque gira 180° (un giro en U).

Recomendación: empezar por 1 (lo pidió él), 6 y 8 (casi hechos con lo que
hay) y 4 (mucho efecto con poco código).

---

## 5. Los tres niveles de la primera publicación

Con el método de aprendizaje de niveles (`tools/levels/arquitecto/`,
MANUAL, memoria `indicaciones-niveles-dueno`): guion → validar → tira →
linter → `claude_check` PASS → Play → el dueño → promover.

Propuesta: **Primera Luz** (capítulo 1, pulido con lo aprendido),
**Ruta de Ámbar rehecha** (capítulo 2; lo que el dueño ya pidió "llevar a
Ámbar") y **Senda de Escarcha o La Fragua** (la que mejor salga al
probarla con Play). Cada uno con su portada, su música movida (memoria
`musica-niveles`) y sus 10 diamantes y 3 coronas.

---

## 6. El orden de trabajo (sin colapsar)

Cada fase acaba con algo que el dueño puede jugar y aprobar. Entre
paréntesis, lo pendiente de antes que se absorbe en ella.

- **Fase A — Cerrar lo de ahora** (pendiente del 13/11): probar los
  niveles con Play, el resto del editor, y arreglar lo que salga; el fallo
  de la vaca (3.5: el servidor marca "montando X" y cada cliente dibuja la
  montura bajo ese jugador).
- **Fase B — Los tres niveles** (sección 5). Es lo que más tarda; se
  intercala con C y D (mientras el dueño prueba un nivel, se avanza en otra
  cosa).
- **Fase C — La economía base** (HECHA 13/11: Economy + HeartsUI, ver README; faltan corazones con Robux): corazones (latidos), coste de
  la guía, las métricas de la economía y el reajuste de premios de
  minijuegos. Sin cubos todavía.
- **Fase D — El prólogo** (SEGUNDA VUELTA 13/11, sin dar por terminada: lore denso en LORE.md con Coda y Lira, planos rehechos, diálogos menos literales; y el Campamento herido que se cura, CampRestore. Ver README): la cinemática, el primer nivel guiado y las 5
  paradas del campamento (3.4). Personajes: la Afinadora y el Silencio.
- **Fase E — Capítulos y cubos**: el mapa de capítulos, desbloquear mundos
  al completar, los cubos (fragmentos) y los portales de los biomas con su
  guardián.
- **Fase F — Publicación**: la tienda con lore de los ecos, iconos y
  miniaturas, revisión de textos, pruebas en móvil y consola, y publicar.
- **Fase G — Después de publicar**: modos de juego del editor (4.2),
  niveles ocultos, más capítulos, la Comunidad con niveles aprobados.

---

## 7. Preguntas para el dueño — RESPONDIDAS el 13/11/2026

1. **Sí** a "La Gran Mezcla". (No eligió Afinadora/Afinador: se usa **la
   Afinadora** hasta que diga otra cosa.)
2. **Sí** a desbloquear por completar y el perfecto para lo extra, **pero
   también se puede COMPRAR el nivel con notas** ("a lo mejor hay gente que
   no logra progresar"): un desbloqueo permanente, caro pero alcanzable.
3. **Sí** a corazones con Robux con tope y sin contar para récords, **pero
   con notas deben costar un precio considerable** → corazón **150 notas**,
   paquete de 5 **650** (antes se proponía 60 / 250).
4. **Sí**: diamantes y coronas pagan solo la primera vez.
5. **Primero C (economía) y D (prólogo)**: A y B (niveles) llevan semanas.

Las preguntas tal como se hicieron:

1. **La historia**: ¿te sirve "La Gran Mezcla" (los mundos son canales
   de una mesa de mezclas, el Silencio los apagó, la Línea los devuelve), o
   prefieres otra idea? ¿La guía es la Afinadora o el Afinador?
2. **Desbloqueo**: ¿de acuerdo con avanzar por COMPLETAR y dejar el
   "perfecto" para lo extra (niveles ocultos, cubos, sellos)? (2.3.3)
3. **Robux y corazones**: ¿de acuerdo con el tope de 10 y que revivir no
   cuente para récords? (2.3.4)
4. **Repetir niveles**: ¿de acuerdo con que diamantes y coronas paguen
   solo la primera vez? Cambia cómo se juntan notas hoy. (2.3.2)
5. **Orden**: ¿empezamos por la Fase A (probar niveles) y la B (los tres
   niveles), o quieres antes la economía (C) o el prólogo (D)?
