## 7. Progresión y desbloqueos

### 7.1 Principios (las reglas del diseño de progreso)

1. **Se desbloquea completando, no puliendo.** Como en Rhythm Heaven (con un «Ok» pasa al siguiente), **llegar a la meta** abre lo siguiente (en el juego, llegar al final cuenta como completado, aun usando checkpoints). La maestría (diamantes y coronas) da **extras bonitos**, nunca cierra la puerta de la historia.
2. **La historia nunca quita lo que ya se tiene.** Los modos (Espejo, Dúo), los minijuegos, los juegos de mesa, el editor y las zonas actuales siguen abiertos desde el primer día. La historia solo **cambia su estado visual** (apagado → vivo) y **abre lo nuevo**.
3. **Dos tipos de zona:** *blanda* (la zona ya existe: pasa de gris/silenciosa a viva; se puede entrar siempre) y *dura* (zona nueva que aparece de verdad). Así no se castiga a quien ya jugaba.
4. **Cada acto abre algo grande** (un cielo, una zona, un modo) y **cada capítulo, algo pequeño** (una tecla, un golem en la plaza, una estela).
5. **Se enseña lo que se abre.** Cada desbloqueo se acompaña de una escena corta o un cambio visible en la plaza (no un cartel de texto).
6. **No hay obligación de pagar ni de esperar.** Nada del hilo principal depende de notas, Robux ni relojes; los cosméticos de historia son por logro.

### 7.2 Estados de un capítulo

| Estado | Cómo se llega | Qué se ve |
|---|---|---|
| `bloqueado` | no cumple los requisitos | puerta con candado de latón y fieltro gris; sin nombre (solo la silueta del golem) |
| `abierto` | cumple los requisitos | la silueta del golem se ve de color suave; el nombre aparece |
| `completado` | llegaste a la meta | **sello de lacre rojo** en su tecla; el golem despierta |
| `afinado` | recogiste los 10 diamantes | **sello de lacre verde** |
| `coronado` | recogiste las 3 coronas | **sello dorado** y su **estela** |
| `maestro` | afinado + coronado | los dos sellos y un destello en la tecla |

### 7.3 Cuándo se abre cada cosa (el orden)

- **Prólogo (Tutorial):** abierto desde el principio. Al completarlo se abre el **Acto I**.
- **Acto I (El Alba), lineal:** 1 → 2 → 3 → 4 → 5. El capítulo n se abre al completar el n−1. El **Concertino del Alba** se abre al completar los cinco.
- **Actos II, III y V (elige tu camino):** los **cuatro primeros** capítulos del acto se abren a la vez (ordena como quieras, con la dificultad creciente indicada en las fichas); el **quinto** capítulo del acto pide **completar al menos tres de los cuatro**. El Concertino pide **los cinco**. *(Esto da libertad sin dejar el mundo «con vacío».)*
- **Acto IV (La Noche), lineal:** es el acto del silencio y del descenso; el orden importa. 16 → 17 → 18 → 19 → 20.
- **Acto N+1** se abre al completar el **Concertino N**.
- **La Última Nota** se abre al completar el **Gran Concertino**. El **Bis** se abre al completar **La Última Nota**.
- **Final B (El Bis completo):** las **10 Páginas** + completar La Última Nota.

### 7.4 Hitos: qué abre cada uno

| Al completar… | Se abre / cambia |
|---|---|
| Escena C00 (primera vez) | Nada: es la apertura. Después empieza el Tutorial. |
| Prólogo · Tutorial | Acto I; escena C02; Doña Concha asoma; el **Gran Teclado** aparece en gris (visible desde el principio, apagado). |
| 1 · Teclas de Marfil | Tecla 1 encendida y suena Do; el Compás anuncia desde el Escenario; **Concha emerge del todo** (puede dar las Páginas); estado 1 del Escenario. |
| 2 · Terrazas de Primavera | Zona blanda **La Granja**; el jardín crece. |
| 4 · Pétalos en el Aire | **Dúo de pareja** con escena C05 (el modo ya existe en el juego: aquí solo se *presenta*) [CONFIRMAR CON CLAUDE]; cerezo florece junto a la fuente. |
| 5 · Bosque de Bambú | Zona blanda **Jardín de Bambú**; el Golem de Bambú guarda la Torre. |
| ★ Concertino del Alba | **Acto II**; cielo `amanecer`; **Primer Pulso** (la Torre cuenta la Página 1 al subir); modo **Espejo** presentado (la «partitura al revés», cada nivel completado ofrece su Espejo) [CONFIRMAR CON CLAUDE]; título «Afinador del Alba»; **Hilo del Alba**. |
| 6 · Selva Inquieta | Zona blanda **La Selva**. |
| 7 · Sabana de Acacias | Zona blanda **La Sabana** y **vuelven las voces de los animales** (ambientes de fauna encendidos). |
| 8 · Dunas que Susurran | Zona blanda **El Desierto**. |
| 9 · Oasis sin Prisa | El **cielo de descanso** y la música de descanso se pueden elegir en el domo. |
| 10 · Cañón del Eco Rojo | Zona blanda **El Lejano Oeste**; el eco repite tu última nota. |
| ★ Concertino del Mediodía | **Acto III**; cielo `dia`; **Mirador del Calderón** (cima de la Torre); título «Viajero del Mediodía»; **Hilo del Mediodía**. |
| Empezar el Acto III (cap. 11) | **Muelle de la Capitana** (zona nueva dura) con su barca; escena C10. |
| 14 · Otoño Dorado | Zona blanda **El Bosque de Otoño**. |
| 15 · Ciudad de Neón | La plaza luce neones de noche; el farol del Luciérnagas queda encendido. |
| ★ Concertino del Atardecer | **Acto IV**; **el Foso** (zona subterránea dura); Lucero queda muda; cielo `atardecer`; título «Despedidor del Atardecer»; **Hilo del Atardecer**; cielo `noche` (se activa al entrar en el Acto IV). |
| 19 · Ruinas del Gran Teatro | Pared de seis piedras (murales) en la plaza junto a la concha; Página del Foso (la de Cantera) deja de ser secreta *(solo la 4 sigue oculta)*. |
| ★ El Concierto del Foso | **Acto V**; la **voz de Lucero** vuelve; cielo `tormenta` se desbloquea al llegar al 21 (ver cielos); título «Oyente de la Noche»; **Hilo de la Noche**. |
| 22 · Valle Invernal | Zona blanda **El Invierno**. |
| 24 · Aurora Boreal | Cielo `aurora`. |
| 25 · La Montaña Anciana | **La octava se cierra** (Do agudo); Barlovento se asienta en el Mirador. |
| ★ El Gran Concertino | **La Última Nota**; escena C17; título «Voz de la Cima»; **Hilo de la Cima**. |
| La Última Nota | **Final A**; cielo `cosmos`; **Bis**; el Calderón desaparece del cielo de la plaza; título «Última Nota»; **Hilo de la Última Nota**. |
| Bis + 10 Páginas | **Final B**; **Cámara del Eco**; título «Guardián del Silencio»; el diseño **Sordina**; el **modo Descanso/Noche** del lobby. |

### 7.5 Zonas del lobby

| Zona | Tipo | Se abre / cambia con | Nota |
|---|---|---|---|
| **La Granja** | Zona del lobby (anillo) | golem primavera despierto | Blando: la niebla de fieltro se levanta y vuelve la música; siempre se puede entrar. |
| **El Bosque de Otoño** | Zona del lobby (anillo) | golem otoño despierto | Blando |
| **El Jardín de Bambú** | Zona del lobby (anillo) | golem bambú despierto | Blando |
| **La Selva** | Zona del lobby (anillo) | golem selva despierto | Blando |
| **El Lejano Oeste** | Zona del lobby (anillo) | golem cañón despierto | Blando |
| **El Desierto** | Zona del lobby (anillo) | golem desierto despierto | Blando |
| **La Sabana** | Zona del lobby (anillo) | golem sabana despierto | Blando (con él vuelven las voces de los animales) |
| **El Invierno** | Zona del lobby (anillo) | golem invierno despierto | Blando |
| **Muelle de la Capitana** | Zona nueva | Empezar el Acto III (capítulo 11) | Duro: aparece el muelle y la barca. |
| **El Foso** | Zona subterránea (la Galería de juegos) | Terminar el Concertino del Atardecer | Duro: se abre la trampilla bajo el Escenario. Los juegos de mesa de la Galería ya existentes siguen accesibles por su entrada actual. |
| **La Cámara del Eco** | Zona secreta del Foso | Página 4 (15 faroles) | Duro: sala con el mural completo y Final B. |
| **Mirador del Calderón** | Torre del Ritmo (cima) | Terminar el Concertino del Mediodía | Duro: la plataforma de arriba cambia a un mirador; Barlovento llega en el Acto V. |
| **El Gran Teclado** | Plaza | Visible desde el inicio | Las 25 teclas se encienden una a una; la tecla suena al pisarla. |
| **El Escenario restaurado** | Plaza | Un estado por acto | 5 estados: gris, telón, luces, butacas, orquesta. |

**El Escenario en 5 estados** (cada acto sube un estado, sin costo de juego): 0 gris y polvo (inicio) → 1 con telón (Acto I) → 2 con luces (Acto II) → 3 con butacas (Acto III) → 4 con orquesta de animales (Acto IV) → 5 completo con los golems en fila (Acto V). **El Calderón en el cielo** encoge acto a acto: 100 % → 80 % → 60 % → 40 % → 25 % → desaparece.

### 7.6 Cielos, modos, cosméticos y títulos

**Cielos del domo** (ya existen los 8; aquí solo se *ganan*):

| Cielo | Nombre | Se gana con |
|---|---|---|
| `primavera` | El de siempre (menta y durazno) | Siempre |
| `amanecer` | Amanecer | Concertino del Alba |
| `dia` | Día soleado | Concertino del Mediodía |
| `atardecer` | Atardecer | Concertino del Atardecer |
| `noche` | Noche estrellada | Inicio del Acto IV (tras la voz perdida) |
| `tormenta` | Tormenta | Capítulo 21 «Nubes de Tormenta» |
| `aurora` | Aurora boreal | Capítulo 24 «Aurora Boreal» |
| `cosmos` | Cosmos musical | Completar «La Última Nota» |

**Modos:**
- **Espejo** [CONFIRMAR CON CLAUDE]: la «partitura al revés». Se presenta tras el Concertino del Alba; cada nivel completado ofrece su versión espejo; no se bloquea nada que ya se tenga.
- **Dúo de pareja** [CONFIRMAR CON CLAUDE]: se presenta en el capítulo 4. En el Acto IV (Lucero muda) el Dúo sigue existiendo; la historia solo lo *calla* en las escenas.
- **Descanso (nuevo, opcional):** modo del lobby con luz cálida baja y música de nana, **ganado con el Final B**; es la herencia de Sordina («el silencio también es música»).

**Cosméticos de historia** (todos por logro, ninguno comprable; nombres propuestos, hay que dibujarlos con el sistema `LineSkins`):

| Qué | Cuándo | Lista |
|---|---|---|
| **Estela** del capítulo | las 3 coronas del capítulo | Estela de Marfil, Estela de Pétalos, Estela de Girasol, Estela de Cerezo, Estela de Hojas de Bambú, Estela de Lianas, Estela de Acacia, Estela de Arena, Estela de Palma, Estela de Roca Roja, Estela de Espuma, Estela de Coral, Estela de Manglar, Estela de Hojas, Estela de Neón, Estela de Libélulas, Estela de Esporas, Estela de Cristal, Estela de Piedras, Estela de Brasas, Estela de Relámpagos, Estela de Nieve, Estela de Hielo, Estela de Aurora, Estela de Cumbre |
| **Hilo** (diseño de línea) | cada Concertino y el Final | Hilo del Alba, Hilo del Mediodía, Hilo del Atardecer, Hilo de la Noche, Hilo de la Cima, Hilo de la Última Nota |
| **Sello** en la tecla | completado / afinado / coronado | lacre rojo / verde / dorado |
| **Diseño Sordina** | Final B | línea de fieltro con ojos de luz |
| **Batuta** (adorno de cabeza) | Bis | batuta de marfil |

**Títulos nuevos** (a sumar a `Titles.LIST` con `how = "achievement"` o `"story"`): Afinador del Alba, Viajero del Mediodía, Despedidor del Atardecer, Oyente de la Noche, Voz de la Cima, Última Nota, Guardián del Silencio, Teclado Completo (25 teclas coronadas).

### 7.7 Las 10 Páginas de la Partitura (lo opcional que guarda el lore)

Cada una usa un sistema que **ya existe** (minijuegos, pesca, club de mesa, eventos de animales, Torre). Doña Concha las guarda en el libreto. Se ven en un **Libreto** (un panel nuevo, parecido al diario) con la silueta de cada página.

| # | Página | Cómo se consigue | Qué cuenta |
|---|---|---|---|
| 1 | cartel | **Torre del Ritmo:** Subir la Torre por primera vez después del Concertino del Alba | «Gran Función de Despedida. Mañana, última nota. Entrada libre.» |
| 2 | bota | **Pesca:** Pescar la «Una bota vieja» (ya existe en la pesca) | Dentro de la bota: «Sor, no te quedes tras el telón. Ven a ver la función. — C.» |
| 3 | partida | **Club de mesa:** Ganarle una partida a Tictac (el autómata) | «Perder también es terminar. Tictac lo sabe y sigue jugando.» |
| 4 | plano | **Galería del Foso (zona subterránea):** Encender los 15 faroles (ganar cada uno de los 15 juegos una vez) | Plano del Foso: «Para guardar el telón. Pedido de Sor. No pregunté para qué.» Abre la Cámara del Eco. |
| 5 | pendulo | **Tambor del Compás:** Terminar una pieza con 90 % o más (Perfecto/Bien) | «Sor nunca perdió el compás. Por eso me dolió que lo detuviera.» |
| 6 | badajo | **La Comba de los Golems:** Aguantar 40 saltos seguidos | «Esa noche las campanas sonaron una sola vez. Y se quedó el eco.» |
| 7 | agujas | **Duelo de Líneas:** Ganar 3 rondas en una sesión | «Nunca descarrilé un tren. Menos el de esa noche: se quedó parado en la vía.» |
| 8 | fuelle | **La Orquesta del Granero:** Sacar «Bravo» en las 3 piezas | «El último acorde era hermoso. Ese era el problema: nadie quería que acabara.» |
| 9 | crisol | **La Campanería:** Tocar la melodía completa sin fallar una campana | «Fundí la campana grande del Calderón sin saber para qué. Ella tampoco.» |
| 10 | animales | **Eventos de animales:** Logro «Guardabosques»: los 9 eventos de animales | «Los animales no dejaron de cantar. Solo bajaron la voz para no molestar.» |

Al juntar las 10, Doña Concha cose el compás que faltaba: una línea de la Directora, «Si lees esto: termina bien, con cariño. — B.». Habilita el Final B (El Bis completo).

### 7.8 Logros nuevos (propuestos, con el mismo formato de `Achievements.LIST`)

| id | Nombre | Descripción | stat | meta | notas |
|---|---|---|---|---|---|
| `primera-tecla` | Primera tecla | Despierta al primer golem | `storyKeys` | 1 | 50 |
| `una-octava` | Una octava | Enciende 13 teclas | `storyKeys` | 13 | 150 |
| `dos-octavas` | Dos octavas | Enciende las 25 teclas | `storyKeys` | 25 | 300 |
| `concertinos` | Directora de orquesta | Completa los 5 Concertinos | `storyConcertinos` | 5 | 300 |
| `duo-nace` | Dúo | Completa un nivel en Dúo | `storyDuo` | 1 | 100 |
| `espejo-mirado` | Al revés | Completa un nivel en Espejo | `storyMirror` | 1 | 100 |
| `paginas-5` | Lectora del libreto | Encuentra 5 Páginas | `storyPages` | 5 | 150 |
| `paginas-10` | La partitura entera | Encuentra las 10 Páginas (secreto) | `storyPages` | 10 | 300 |
| `terminar-bien` | Terminar bien | Completa La Última Nota | `storyFinal` | 1 | 500 |
| `teclado-dorado` | Teclado dorado | 25 teclas con sello dorado | `storyGold` | 25 | 500 |

### 7.9 Recompensas de notas (propuesta; Claude las ajusta a la economía)
- Completar un capítulo **por primera vez:** 60 notas. Concertino: 150. La Última Nota: 500. El Bis: 200.
- Repetir un nivel ya completado no da más (anti-fábrica, como la Torre y los minijuegos).
- No tocan el tope diario de 200 notas de los minijuegos (`Minigames.DAILY_CAP`): son otra bolsa, la de «historia». **[CONFIRMAR CON CLAUDE]** cómo la cuenta `ProgressService`.

### 7.10 Diagrama
El mapa visual del mundo y el flujo de desbloqueos están en `previews/01_mapa_del_mundo.jpg` y `previews/02_mapa_de_desbloqueos.jpg`.

