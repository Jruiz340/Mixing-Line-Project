# MIXING LINE · «La Última Nota»
### Biblia de historia · versión 1.0 (27/11/2026)

> Para Juan y para Claude. Todo en español de Colombia, todo original. Es un juego que se **muestra, no se lee**:
> el mundo cambia con cada giro que aciertas, los golems balbucean (sin palabras reales) y los textos humanos son de una o dos líneas.

---

## 0. La historia en una página

**Logline.** Hace mucho, una Gran Directora dirigía la Canción del Mundo; la noche que iba a terminarla para empezar otra,
su telonero, Don Sordina, no soportó que acabara y bajó sobre el mundo un **calderón** (la pausa eterna). Los 25 golems
guardianes se volvieron piedra y todo quedó sosteniendo el último acorde. Solo un hilo de luz siguió sonando: **tu línea**.
Con **Lucero** y sus mariquitas (cada una lleva una nota en el lomo) tienes que despertar a los golems, tecla por tecla,
subir el mundo por el día (alba, mediodía, atardecer, noche, cima) y llegar al Calderón para tocar la única nota que
faltaba: **la última**.

**Idea central (el tema).** *Terminar una canción no es perderla: es dejarle sitio a la siguiente. El silencio también es música.*
El «malo» no es cruel: tiene miedo a que las cosas bellas se acaben. No se le derrota: se le da un final que sí puede escuchar.

**Cómo se cuenta (pilares).**
1. **El nivel es el capítulo.** Cada nivel es un lugar y un golem; el escenario se *construye alrededor de la línea* al ritmo de la
   música (así cuenta Dancing Line: la historia viaja en el paisaje y la música, sin cuadros de texto).
2. **Los golems no hablan.** Balbucean (sílabas inventadas, ya sintetizadas en el pack de sonidos). Se entienden por el gesto y la silueta.
3. **Poco texto, siempre corto.** Humanos y animales: máximo 2 burbujas de ≤ 9 palabras por escena. Nada de pergaminos largos.
4. **La historia se desbloquea jugando** y se cuenta también en el lobby: la plaza pasa de gris y apagada a viva, nivel a nivel.
5. **Lo opcional guarda el lore.** Como los murales de Sky: 10 *Páginas de la Partitura* escondidas en los minijuegos, la pesca,
   la Torre y el club de mesa cuentan la parte que no sale en las escenas.
6. **Cada cinco, un remix** (el «Concertino»): la mezcla de los cinco niveles del acto, como los remixes de Rhythm Heaven.

**Números.** 5 actos · 25 capítulos (uno por golem) · Prólogo + 5 Concertinos + Final + Bis = **33 niveles** · 10 Páginas secretas ·
8 cielos del domo · 25 teclas en el Gran Teclado · 7 personajes nuevos (más 3 tipos de Mudos) · 20 escenas con cámara (más los 25 despertares de golem).

**Estética.** Cabaña al atardecer: nogal oscuro, latón envejecido, pergamino, lacre rojo y verde, foco cálido, baja saturación.
La historia se lee en **color y sonido**: lo apagado es gris fieltro y silencio; lo vivo, su color de bioma y su nota.
Voxel de Parts, con presencia, **sin terror y sin «ternura de juguete»**.

---

## 1. Qué hay y qué es nuevo (lo que revisé del proyecto)

| Ya existe (no se toca, se aprovecha) | Cómo entra en la historia |
|---|---|
| **25 golems de bioma v2** (con voz de balbuceo, 30 clips, estatua/despertar) | Son los **Guardianes**: las 25 teclas del Gran Teclado. Un capítulo cada uno. |
| **Novia** (afro, mariquitas) | **Lucero**: la compañera de la línea. Dúo, voz y corazón de la historia. |
| **62 animales del lobby** | El público de la Canción: se «apagan» y vuelven con cada acto; músicos de la Orquesta. |
| **Línea guía** (trazo de latón, recuadros TOCA) | El «hilo» de la Directora: la guía es literalmente su partitura de giros. |
| **Domo + palanca + 8 cielos** | Cada cielo se **gana** con un acto. El cielo es el reloj de la historia (el día entero). |
| **Teclas de Marfil** (nivel piano, 120 bpm, 80 s) | **Capítulo 1** (Golem del Compás). |
| **Tutorial** (~128 bpm real) y **Ciudad de Neón** (128 bpm, 140 s) | **Prólogo** y **capítulo 15** (Luciérnagas). |
| **Torre del Ritmo** (parkour) | La **antena**: el *Primer Pulso*. Desde su cima se ve crecer o encogerse el Calderón. |
| **Galería de juegos bajo tierra** (15 mesas) + **autómata de latón** | **El Foso**: la zona subterránea donde está el ancla del Calderón. El autómata es su guardián solitario. |
| **5 minijuegos** y sus 6 golems-artesano + 12 personajes | **La orquesta de la plaza**: tocan en el final. Cada uno guarda una Página secreta. |
| **Pesca, club de mesa, Profe Noob (Academia del Editor), cofre diario, logros, títulos** | Se reutilizan como vías de lo opcional y de recompensa. |
| **Editor de niveles abierto a todos** | El **Bis**: la partitura en blanco que te entrega la Directora. |

**Nuevo (lo que creo en este proyecto):** el mundo y su mito, el antagonista **Don Sordina** y **el Calderón**, **Los Mudos**,
cinco mentores, uno por acto (**Doña Concha, Doña Tarabita, Capitana Diapasón, Maruja Cantera, Aníbal Barlovento**) y la Gran Directora (**Madama Batuta**), el **Gran Teclado**,
la estructura de actos y desbloqueos, las 19 escenas y el `StoryData.lua`.

> **Aviso honesto sobre lo que no pude ver.** El código de Juan que hay en disco es una copia antigua: tiene Tutorial, Ciudad de Neón,
> editor, minijuegos y lobby, pero **no** contiene la zona subterránea construida, ni el modo Espejo, ni el Dúo de pareja. Los trato
> como sistemas que existen (o existirán) y marco con **[CONFIRMAR CON CLAUDE]** cada punto que depende de cómo estén hechos.
