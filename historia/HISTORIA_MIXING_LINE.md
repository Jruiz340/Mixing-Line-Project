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

## 2. Premisa, mundo y tono

### 2.1 El mito (lo que pasó)

**El Cancionero** es un mundo hecho de canción. No hay «magia»: todo lo que existe suena, y lo que suena existe. Su música, **la
Canción del Mundo**, se tocaba en el **Gran Teatro del Compás**, un teatro enorme con el escenario en el centro de todo.
Ahí dirigía **Madama Batuta**, la Gran Directora. Cada bioma tenía su **golem guardián**, una *tecla* viva del **Gran Teclado**
(25 teclas, de un Do a otro Do, dos octavas) que sostenía su nota. Y en las sombras, detrás del telón, trabajaba **Sordina**, el telonero:
el que baja el telón y apaga las luces cuando todo termina.

Madama Batuta ya era vieja. Decidió **cerrar la Canción con un último acorde para empezar otra, nueva**. Esa noche, Sordina,
que amaba demasiado el instante de silencio después de la última nota —y le tenía pánico a que se acabara—, hizo algo
que nadie había hecho: **sostuvo el acorde**. Bajó sobre el teatro **el Calderón** (en música, el arco con un punto encima que dice «aguanta
esta nota todo lo que quieras»; también se llama *fermata*). El acorde se quedó **colgando para siempre**. Los golems se volvieron estatua. La Directora
quedó **dormida dentro de la pausa**. Los animales dejaron de cantar. El teatro se convirtió en la plaza gris que hoy conocemos.

Lo único que siguió moviéndose fue **un hilo de luz**: la última nota viva que se había escapado a tiempo, **tu línea**.
Un hilo no puede detener el Calderón. Pero un hilo que gira *justo en el compás* puede **despertar** lo que toca.

### 2.2 Las reglas del mundo (para que todo sea coherente)

| Regla | Qué significa en pantalla |
|---|---|
| **Lo vivo suena, lo apagado calla.** | Cada giro acertado devuelve color y sonido al paisaje en un radio. Un fallo no «mata»: el color retrocede un poco. |
| **Gris fieltro = silencio.** | El color del Calderón es un gris cálido, de fieltro, sin brillo. Nunca negro puro, nunca terror. |
| **Cada golem es una nota (una tecla).** | Se despiertan con su nota (el `ding` del pack de sonidos), que queda en el Gran Teclado. |
| **El hilo gira en el compás.** | Es la mecánica del juego: tocar es girar. La historia no necesita reglas nuevas. |
| **Las mariquitas llevan una nota en el lomo.** | Cada punto negro es una nota. Una mariquita es una *semilla de canción*. |
| **Un final bien dado no duele.** | Es la regla que resuelve el conflicto. Se dice poco; se enseña mucho (sección 9). |

### 2.3 El conflicto, en una frase
**Sordina quiere que nada termine; la línea necesita que todo pueda terminar.** Cada acto tiene su cara de ese miedo:
Alba (empezar), Mediodía (avanzar), Atardecer (despedirse), Noche (escuchar en la oscuridad), Cima (soltar).

### 2.4 Tono y reglas de escritura
- **Cálido, melancólico, esperanzador.** Un cuento de cabaña, no una épica de guerra. Humor suave en los golems; emoción en el silencio.
- **Se muestra más de lo que se dice.** Una escena importante cabe en 20–45 segundos con 0–2 burbujas.
- **Los golems balbucean.** Se escriben con sílabas inventadas entre signos de exclamación, p. ej. *«¡Ta-ra-RÁN!»*, y nunca se traducen. El jugador entiende por gesto y por clip.
- **Texto humano y animal:** frases de 3–9 palabras, en español de Colombia sencillo (*«¡Qué chévere!», «mija/mijo», «vea pues», «parce»* solo en quien le queda). Sin groserías ni modismos pesados.
- **Sordina no usa voz.** Cuando «habla», la música baja a casi nada y sale una burbuja gris, fina, sin lacre. Sus frases son cortas y suaves (*«Shhh.», «Quédate.»*).
- **No hay crueldad.** Nadie muere. Lo peor que pasa es el silencio. Nada de sangre, de sustos ni de música estridente.
- **Todo original.** Los nombres, las formas y los motivos son propios; no se toma ningún personaje, lugar ni melodía de otro juego.

### 2.5 Cómo cuentan otros juegos de ritmo (lo que aprendí y lo que tomé)
| Juego | Qué hace | Lo que tomo |
|---|---|---|
| **Dancing Line** | Sin diálogo ni cuadros de texto: cada nivel es un viaje emocional; el escenario se construye al paso de la línea y con la música. | Cada nivel = capítulo; el mundo se levanta con los aciertos; cada cambio de cielo y cámara marca un cambio de ánimo. |
| **Rhythm Heaven** | Rango «Ok» desbloquea el siguiente; cada cinco, un **remix** que mezcla los anteriores y es el pico de dificultad; la historia casi no existe pero el mundo es coherente. | Desbloqueo por **completar** (no por puntería perfecta); **Concertino** cada cinco; el remix como jefe. |
| **Patapon** | Llamada y respuesta: las órdenes se recuerdan por el *sonido* («pata-pata-pata-pon»); peregrinaje hacia un destino; el rival se humaniza. | El **golem despierta con su nota**; la melodía del Gran Teclado es la «orden» que se recuerda; Sordina es comprensible, no un monstruo. |
| **Sky** | Narración por murales, espíritus y vistazos al pasado; **temporadas** que cuentan una historia nueva cada semana; la capa de lo opcional recompensa al que mira. | Las **10 Páginas**, las murales de las Ruinas, y las **temporadas** (sección 11). |
| **Alto's Adventure / Odyssey** | El entorno es el protagonista; ciclo del día/luna; objetivos que desbloquean personajes. | Los **5 actos como un día completo**, el cielo del domo como reloj, y los objetivos de «corona/diamante» que desbloquean cosas. |

### 2.6 El día como estructura
Los cinco actos recorren **un día entero** y, de paso, los cielos del domo que ya existen:

| Acto | Momento | Cielo del domo | Emoción | Cara del miedo de Sordina |
|---|---|---|---|---|
| I · El Alba | amanecer | `amanecer` | asombro, empezar | «¿para qué empezar?» |
| II · El Mediodía | sol alto | `dia` | aventura, avanzar | «¿para qué ir lejos?» |
| III · El Atardecer | luz dorada | `atardecer` | nostalgia, despedirse | «todo se acaba» |
| IV · La Noche | oscuridad | `noche` y `tormenta` | escuchar, miedo suave | «quédate conmigo en silencio» |
| V · La Cima | aurora y cosmos | `aurora`, `cosmos` | soltar, terminar bien | «no sueltes» |
| (Inicio y Epílogo) | plaza | `primavera` (el de siempre) | hogar | |

## 3. La línea y Lucero

### 3.1 La línea (el jugador)
- **Qué es:** el último hilo vivo de la Canción. No habla, no tiene cara: **es quien juega**. Cada jugador tiene el diseño de línea que haya elegido (skin); la historia nunca lo cambia.
- **Lo que hace en la historia:** gira en el compás (= cada giro «devuelve» un compás al mundo), despierta golems, lleva a Lucero.
- **Cómo se siente que crece:** cada acto trae una **mejora visual de la propia línea** (no de poder): estela del alba, brillo del día, etc. (sección 7.6).
- **Regla de oro:** el jugador nunca es «el elegido». La Directora lo dice al final: *«No eras la única nota. Eras la que no se quedó quieta.»*

### 3.2 Lucero (la novia)
> **Nombre propuesto: Lucero** (la estrella de la mañana: la primera luz del Alba). Es solo una etiqueta de datos
> (`story.lucero.name`): Juan puede cambiarla sin tocar nada más. En el juego ya es «la novia»; aquí la tratamos como **la otra mitad del dúo**.

**Quién es.** Una chica afro de unos veinte años, con un afro grande con el que sus **mariquitas** viven. Ella era, antes del Calderón,
la **afinadora de mariquitas** del Gran Teatro: cada mariquita llevaba una nota, y ella las colocaba en el pelo para que el teatro
afinara. Cuando todo quedó en pausa, sus mariquitas se quedaron quietas, menos una: la **mariquita compañera**, la más grande, que la
sacó volando de la plaza y la acercó a tu línea.

**Carácter.** Valiente por encima de lo que cree; tímida cuando alguien la mira de frente (su clip `timida`); curiosa, de las que tocan lo que no deben.
Toca su afro cuando piensa (`tocar_afro`, su gesto firma). Nunca está sola: sus mariquitas la rodean.
**Gesto emocional:** la mariquita compañera se posa en su mano cuando está triste (`mirar_mariquita`); se levanta de golpe cuando está feliz.

**Su papel (agencia, no «damisela»):**
1. **Guía y voz.** Habla poco y siempre al grano. Es quien lee el mundo: entiende las mariquitas, los mapas y las frases de los golems.
2. **Dúo.** La línea y Lucero son un dúo: cuando suenan **juntos**, el Calderón *tiembla*. Es la razón de ser del modo **Dúo de pareja** [CONFIRMAR CON CLAUDE: dos jugadores, uno la línea y otro Lucero, o la línea con Lucero controlada por la IA].
3. **Su prueba (Acto III–IV).** Al final del Acto III, Sordina le pone un dedo de fieltro en los labios y le **quita la voz**. Sus mariquitas se quedan grises.
   No «la raptan»: ella sigue contigo, **muda**, y el Acto IV es **el acto del silencio**: ella ya no puede hablar, solo hacer gestos y tararear con las mariquitas; tú tienes que aprender a **escuchar**. Es el acto más íntimo.
4. **Su victoria (Acto IV, final).** Recupera la voz *ella misma*: no se la devuelves tú; la encuentra cuando cantas con ella en el Foso. Su primera palabra es **«Sigue.»**
5. **En el final.** Es quien, en el momento clave, **toca la nota que tú no puedes**: la línea marca el compás y Lucero da la nota. La última nota la tocáis juntos.

**Relación con la línea.** Es cariño sin cursilería: se nota en los gestos (se sienta a tu lado en el lobby, se apoya en el borde de la pantalla cuando pausas, te «guiña» una mariquita).
Nunca se dicen «te quiero». El corazón del juego está en el **Dúo**.

**Lo que dice (muestra, para fijar la voz).**
- *«Mira. Las mariquitas se mueven.»* (primera vez que algo cobra vida)
- *«Otra vez. Tú pones el compás, yo la nota.»*
- *«…»* (Acto IV: solo gestos y el zumbido de la mariquita compañera)
- *«Sigue.»* (la voz regresa)

## 4. Personajes nuevos (siete con nombre, más Los Mudos)

Regla de diseño: cada uno se reconoce **solo por la silueta** (en negro sobre blanco), tiene una **pieza firma** que nadie más tiene,
vive en el estilo vóxel de Parts de los golems y la novia (con presencia y detalle, **no** tierno de juguete) y su oficio explica por qué
está donde está (**contexto humano**, aunque no sean humanos). Las medidas son studs, suelo en Y = 0, miran a −Z, como el resto del pack.
Todos usan rig de Motor6D con los grupos humanoides (`body, head, armL, armR, legL, legR`) más los extras que se indican.

### 4.1 Lo que NO se repite (comprobación contra los personajes que ya existen)
| Existente (silueta clave) | Nuevo | Por qué no se confunden |
|---|---|---|
| Maese Péndulo (pirámide), Maese Fuelle (armonio), Tío Crisol (horno), Don Agujas (ruedas), Molinete, Badajo | Don Sordina | Sordina es **cono alto + capa de telón que cae al suelo**, sin piernas visibles; ningún artesano tiene capa ni cono. |
| Celestina (moño con baquetas), Lula (luthier), Tomasa (mecánica), Adelina (diminuta con trompetilla) | Doña Concha, Tarabita, Cantera | Cada una lleva un **objeto-silueta distinto**: concha-escenario, polea-sombrero con cabina a la espalda, casco-lámpara con martillo. |
| Don Garzón (frac y chistera), Paco (cuervo), Gaspar (cigüeña), Pita (liebre), Remigio, Tito | Capitana Diapasón, Barlovento, Madama Batuta | Diapasón es un **tridente en Y** sobre un abrigo de capitana; Barlovento, una **bufanda de 10 studs**; Batuta, **mangas de campana y una batuta de su misma altura**. |
| Novia (afro con mariquitas) | Lucero (la misma) | Es la misma persona: aquí solo le damos nombre y papel. |
| 25 golems | (ninguno nuevo) | Los antagonistas **no son golems**: Sordina y Los Mudos son de fieltro y tela, no de piedra ni de bioma. |

### 4.2 DON SORDINA · el telonero (antagonista)
- **Qué es:** una figura alta y silenciosa de fieltro y telón. Fue el telonero del Gran Teatro (el que baja el telón al final). **Humano en origen, ahora más pausa que persona.**
- **Silueta:** 12 studs. **Cabeza cónica** larga, torcida un poco, como la sordina recta de una trompeta, con un reborde ancho abajo; los hombros se pierden en una **capa de telón** de pliegues verticales que cae al suelo y se abre en campana, así que **no se le ven los pies: se desliza**. Brazos muy largos; en vez de dedos, **dos discos de fieltro** (como la almohadilla de una sordina). En la mano derecha, un **apagavelas**: vara larga con una copa cónica de latón. Cuelga de la cintura un **reloj de bolsillo sin agujas**.
- **Paleta (baja saturación):** fieltro gris ceniza `#7A746E`, forro del telón vino apagado `#4F2B35`, galón y apagavelas de latón envejecido `#8E7447`, ojos de luz blanca cálida `#F2E6CF` (dos puntos pequeños y cansados bajo el reborde; no son rojos ni amenazantes). Material: Fabric y Slate; Neon solo en los ojos.
- **Pieza firma:** el cono torcido + la capa de telón. Su «efecto» es el **silencio**: cerca de él la música baja (duck del audio al 15 %), caen **motas de fieltro** hacia arriba muy despacio y los colores se desaturan en un radio (VFX `FieltroGris`).
- **Personalidad:** cansado, tierno, asustado. No grita nunca. Habla bajito y corto. Le duele terminar las cosas. Se mueve con cuidado, como quien no quiere despertar a nadie.
- **Contexto humano:** 40 años de telonero. Su gesto de oficio es bajar el telón con las dos manos y quedarse un segundo escuchando el silencio. Eso fue lo que amó… y lo que no pudo dejar acabar.
- **Gestos firma (clips):** `deslizar` (sin pasos, capa que ondea), `shhh` (disco de fieltro al cono), `apagar` (el apagavelas baja sobre una luz), `escuchar` (inclina el cono hacia el sonido), `caer_la_capa` (se le abre la capa al sentirse descubierto), `sentarse_en_la_butaca`, `llorar_pausa` (el cono se hunde, las motas se detienen).
- **Voz:** ninguna. Sus frases salen como burbujas grises sin lacre; se oye un *soplido* de aire suave (`Sonido: soplo_fieltro`). Nunca balbucea como los golems.
- **Frases:** *«Shhh.» · «Quédate.» · «Todo lo que suena se acaba.» · «¿Para qué terminar?» · «…Qué hermoso. Se acabó. Y no duele.»*
- **Arco:** miedo → negación → escucha → descanso. Al final **no es derrotado**: se sienta en la primera butaca y se queda a escuchar. Pasa a ser el **Guardián del Descanso** (el modo noche y el cielo `cosmos`).

### 4.3 EL CALDERÓN (la fuerza) y LOS MUDOS
- **El Calderón:** no es un personaje; es un **arco enorme con un punto debajo** (el signo de «aguanta») suspendido sobre el teatro. Se ve desde el lobby: **una sombra de arco gris que cruza el cielo**, y su tamaño depende del progreso (se encoge acto a acto).
  En los niveles aparece como **el marco gris** que se cierra en los bordes de la pantalla cuando fallas mucho (muy suave; ver 12.6).
- **Los Mudos** (enemigos-ambiente, no atacan): muñecos de fieltro encapuchados de 3 studs, con **un botón grande de latón cosido donde iría la boca**. Siempre en silencio, siempre en grupos pequeños, cubriendo cosas con trapos grises. Al acertar el compás se **deshacen en pelusa** y vuelan como semillas de diente de león (no mueren, se van).
  - **Mudo Raso:** el básico, gris, encapuchado.
  - **Mudo Plomo:** más bajo y ancho, con las botas de plomo y una plancha de plomo en el pecho; camina muy despacio; aparece en los tramos lentos.
  - **Mudo Polilla:** capa con alas de polilla; vuela; *come el color* de lo que roza. Es el que aparece en los Concertinos.

### 4.4 DOÑA CONCHA · la apuntadora (mentora del Acto I y guardiana de las Páginas)
- **Qué es:** la apuntadora del Gran Teatro: la que se esconde en la **concha** (la cabina bajo el escenario) y sopla el texto a quien lo olvida.
- **Silueta:** solo se ve de la cintura para arriba, dentro de una **gran concha de vieira** (cabina de nogal y crema con bisagras de latón, como medio abanico de 6 studs de ancho). Pelo blanco en un coque alto con una **pluma de ganso** clavada, un **brazo de latón con una lamparita de lectura** sobre la cabeza y manos enormes manchadas de tinta que sostienen el **libreto** (un cuaderno gordo y gastado).
- **Paleta:** concha `#C9B79C` y `#8A6B47`, latón `#8E7447`, chal verde musgo apagado `#58654A`, luz de la lámpara `#FFE2A8`.
- **Personalidad:** susurra todo; seca, aguda y cariñosa; contesta con preguntas (*«¿Y la página siete?»*). Sabe todo y lo dice a medias.
- **Contexto humano:** 40 años sin salir de la concha. Fue **la única que no se quedó dormida** porque la concha estaba aislada del sonido. Era la amiga de Sordina (sus cabinas estaban pegadas, la suya y la cuerda del telón): lo llamaba «Sor».
- **Dónde vive:** en el **Escenario del parque** (lobby): la concha emerge al despertar el Compás (capítulo 1). Entrega las **Páginas de la Partitura**.
- **Gestos firma:** `soplar_texto` (se lleva la mano a la boca y sopla; salen letras-mota), `pasar_pagina`, `lampara` (baja el brazo de latón para alumbrar al jugador), `asomarse`, `reir_bajito`.
- **Frases:** *«Chisss. Que hay función.» · «Esa página la tenía yo… ¿dónde la dejé?» · «Se me ocurre que ya te sabes tu parte.»*
- **Arco:** de esconderse a salir. En el Epílogo **sale de la concha por primera vez** y se sienta en la fila de delante.

### 4.5 DOÑA TARABITA · la tarabitera (mentora del Acto II)
- **Qué es:** la operaria de la **tarabita**, el cable con cabina que cruza los cañones. En el mundo, ella es la que lleva a los viajeros de un lado a otro.
- **Silueta:** mujer ancha y fuerte (6 studs) con **sombrero de ala ancha que lleva una polea de madera con su cable arriba** (la polea gira), y a la espalda, como mochila, una **cabinita de teleférico** de madera con ventana. Un brazo con una **manivela** enorme. Poncho corto.
- **Paleta:** poncho ocre apagado `#9A7A4E` con rayas terracota `#9C5A3C`, madera `#6B4A2E`, cable de acero `#6F6A66`, cinta del sombrero verde `#58654A`.
- **Personalidad:** brusca por fuera y tierna por dentro; canta bajito mientras trabaja; no le teme a las alturas; llama a todos «mijo/mija».
- **Contexto humano:** cruzaba al Teatro con gente y con instrumentos. Lleva años con la cabina vacía: *«Nadie cruza si no suena nada.»*
- **Dónde vive:** en el **Cañón / Selva** del lobby, y luego en el **Mirador** de la Torre. En el juego es la que «hace» las transiciones del Acto II: la línea cruza los huecos en su cabina.
- **Gestos firma:** `girar_manivela` (la polea gira de verdad), `silbar_cable`, `asomar_por_ventana`, `senalar_al_otro_lado`.
- **Frases:** *«¡Móntate, mija, que el cable aguanta!» · «Del otro lado se oye algo.»*
- **Arco:** pasa de cabina vacía a cabina llena: al final del acto transporta a **los golems**.

### 4.6 CAPITANA DIAPASÓN · la afinadora del mar (mentora del Acto III)
- **Qué es:** la que afinaba la orquesta del teatro antes de cada función, y ahora, capitana de la barca **La Corchea**.
- **Silueta:** 6.5 studs. **Sombrero de tres picos** con una pluma corta, **abrigo largo de capitana** con botones de latón y vuelo ancho, y a la espalda un **diapasón gigante en Y** (su arpón y su bastón). Cuando lo golpea contra la bota, **anillos de vibración** salen de las puntas.
- **Paleta:** abrigo azul petróleo apagado `#3F5560`, galones y botones de latón `#8E7447`, camisa crema `#E9DFC8`, diapasón de acero brillante `#B7B0A6`.
- **Personalidad:** teatral, ruidosa, leal; se ríe a carcajadas; **nunca falla una nota**. Llora fácil y lo disimula con otra carcajada.
- **Contexto humano:** compañera de oficio de Sordina; tocó a su puerta mil noches. *«Era un buen hombre. Solo tenía miedo.»* (frase clave del Acto III).
- **Dónde vive:** el **Muelle de la Capitana** (lobby, junto al lago) y su barca. En los niveles del Acto III la línea «navega» entre ellos.
- **Gestos firma:** `golpear_diapason` (el anillo de vibración sale y *afina* a lo que toca), `brindar`, `mirar_horizonte`, `carcajada`, `timon`.
- **Frases:** *«¡La mar también tiene su La!» · «Afinar es escuchar con cariño.»*
- **Arco:** de alegría ruidosa a la primera verdad dolorosa: es quien revela que Sordina no es un monstruo.

### 4.7 MARUJA CANTERA · la que escucha las piedras (mentora del Acto IV)
- **Qué es:** cantera y afinadora de piedras. Excavó **el Foso** (la zona subterránea) por encargo del teatro: «un lugar para guardar el telón».
- **Silueta:** 5.2 studs, ancha de hombros. **Casco con una lámpara grande** (el haz sale en cono), **martillo de afinar** enorme al hombro y **soga enrollada en bandolera**. Botas altas, delantal de cuero.
- **Paleta:** casco ocre `#A67C3E`, lámpara luz cálida `#FFE2A8`, delantal cuero `#6B4A2E`, camisa gris azulada `#5E6A70`.
- **Personalidad:** práctica, seca, maternal sin decirlo. Odia las palabras de más.
- **Cómo habla (clave del Acto IV):** golpea las rocas con el martillo y **habla en toques**. Lucero, muda, la entiende perfecto. El jugador aprende a leer **el ritmo como idioma**: los toques se muestran como pulsos de luz.
- **Contexto humano:** siente culpa: el Foso fue la jaula que Sordina usó para guardar el Calderón.
- **Dónde vive:** la **entrada al Foso** (lobby, trampilla bajo el Escenario) y la **Galería de juegos** (zona subterránea).
- **Gestos firma:** `tocar_roca` (con un pulso de luz que se queda en la piedra), `alumbrar`, `cargar_soga`, `asentir_seca`.
- **Frases (casi todo en toques):** *«…tac, tac-tac, tac.»* (= «Sigue por aquí»). Cuando habla: *«Aquí abajo se oye todo. Todo.»*
- **Arco:** de la culpa a la ayuda: **abre la puerta del Foso** y sostiene el techo cuando Lucero recupera la voz.

### 4.8 ANÍBAL BARLOVENTO · el vigía de los vientos (mentor del Acto V)
- **Qué es:** el viejo del **Faro de los Vientos**, en la cima. Mide el viento, lee las nubes y sabe despedirse.
- **Silueta:** muy alto y encorvado (8 studs si se estirara), con **una bufanda de lana de 10 studs** que ondea como bandera y muestra para dónde sopla; **sombrero con una veleta de flecha**; un **farolito-barómetro** colgando de un bastón de rama. Barba corta.
- **Paleta:** bufanda color teja apagado `#9C5A3C` con franjas crema, abrigo gris pizarra `#5E6A70`, farolillo latón.
- **Personalidad:** manso, lento, filosófico, con humor seco. Dice poco y mirando lejos.
- **Contexto humano:** perdió a su compañera hace años; sabe qué es despedir: *«El viento no se queda con nada. Por eso llega a todas partes.»*
- **Dónde vive:** el **Mirador del Calderón** (la cima de la Torre del Ritmo, lobby) y el Faro de los Vientos (Acto V).
- **Gestos firma:** `bufanda_al_viento` (la bufanda es un hilo animado de Parts), `leer_nubes`, `soltar` (abre la mano y deja ir algo), `sonreir_despacio`.
- **Frases:** *«Hoy sopla del Sur. Buen día para soltar.» · «Terminar bien es un arte, mijo.»*
- **Arco:** le entrega la bufanda a Lucero: se vuelve el **hilo** con el que se sube al Calderón. Al final se despide del Faro y baja a la plaza.

### 4.9 MADAMA BATUTA · la Gran Directora
- **Qué es:** quien dirigía la Canción. Dormida dentro del Calderón, en forma de **estatua dorada**.
- **Silueta:** 9 studs, **muy delgada y erguida**. **Bata de directora** con cuello alto y **mangas de campana** que se abren como alas al dirigir; el pelo, blanco y largo, **sale hacia atrás como la cola de un cometa** atado con un aro de latón. Su **batuta** mide casi lo que ella: marfil con la punta de latón.
- **Paleta (dormida):** dorado envejecido `#B58E4A` y patina `#7C8E6E`; **despierta:** bata burdeos apagado `#6B3A44`, forro crema, pelo blanco hueso `#E9E2D0`, batuta marfil `#E3D7BE`.
- **Personalidad:** cálida, divertida, directa; le gusta que le contesten. No es una santa: se equivoca. Sabía que Sordina tenía miedo y no supo ayudarlo.
- **Gestos firma:** `marcar_compas` (la batuta dibuja el hilo de la línea), `abrir_mangas`, `dar_la_entrada` (a los 25 golems), `silencio_de_corchea` (levanta la mano: y todo calla *a propósito*, para enseñar que un silencio bueno es música).
- **Frases:** *«Gracias por escuchar hasta el final.» · «Una canción que termina deja sitio a la siguiente.» · «No eras la única nota. Eras la que no se quedó quieta.»*
- **Papel:** al despertar entrega la **Batuta en blanco** (= el editor) y la autoriza a **cerrar la Canción**.

### 4.10 PINTA (la mariquita compañera de Lucero) y otros pequeños
- **Pinta** es la mariquita grande de la novia (ya modelada como `bugSide`). Aquí tiene nombre, personalidad (curiosa, cabezona) y **un clip de «voz»** cuando Lucero no habla (zumbidos en el ritmo de lo que quiere decir).
- **El Autómata de latón** (club de mesa) se llama **«Tictac»** en el lobby y guarda el **Foso**: es el que, solo, siguió jugando contra el silencio para no olvidar. Habla en globos (ya diseñados) con frases de una línea.

## 5. Actos y capítulos

Cada capítulo = **un nivel** + **una zona** + **un golem**. Las canciones aún no existen: se dan **ánimo y rango de bpm** para que Juan las elija o las componga; el `audioId` queda vacío. Los bpm de los dos niveles que ya existen son los reales.

**Estructura de un acto (cinco capítulos + un remix):**  
`cap 1 → cap 2 → cap 3 → cap 4 → cap 5 → Concertino (remix de los cinco)`. Dentro de cada acto, la **forma** del orden cambia (ver sección 7): Actos I y IV son lineales; II, III y V dejan elegir.

### 5.1 Prólogo

| Nivel | Lugar | Cielo | bpm | Qué pasa |
|---|---|---|---|---|
| **Tutorial** (ya existe: `Levels/Tutorial.luau`) | La plaza gris, de noche, con la Canción en pausa | `primavera` | 128 | Lucero te enseña a girar. Es el único nivel con texto en pantalla (ya existe). |


### 5.2 ACTO I · EL ALBA — «La Canción despierta»

*Cielo:* `amanecer` · *Mentor/a:* **Doña Concha** · *Cara del miedo de Sordina:* «¿para qué empezar?»

| # | Nivel | Golem guardián | Lugar | Ánimo de la canción | bpm | Foco de diseño | Tecla |
|---|---|---|---|---|---|---|---|
| 1 | **Teclas de Marfil** *(ya existe)* | Golem del Compás | La sala del piano, dentro del Gran Teatro | piano claro y luminoso, con un pulso de metrónomo | 120 | giros en el golpe; impulso final | Do3 (blanca) |
| 2 | **Terrazas de Primavera** | Golem de Primavera | Terrazas de pasto con un cerezo diminuto en la cima | folk acústico tranquilo, guitarra y flauta | 92–96 | un giro por compás; primeras corcheas | Do♯3 (negra) |
| 3 | **Campo de Girasoles** | Golem de los Girasoles | Un mar de girasoles congelados girando a un solo lado | pop alegre, ukelele y palmas | 100–104 | un giro por golpe; primera ráfaga de 4 | Re3 (blanca) |
| 4 | **Pétalos en el Aire** | Golem del Cerezo | Un cerezo gigante con los pétalos quietos en el aire | balada de piano y cuerdas, romántica | 88–92 | llamada y respuesta (giros que se contestan); debut del Dúo | Re♯3 (negra) |
| 5 | **Bosque de Bambú** | Golem de Bambú | Un bosque de bambú altísimo con la niebla de fieltro entre los troncos | percusión marcial serena, flautas de bambú | 108–112 | ráfagas cortas con pausa; cambios de velocidad | Mi3 (blanca) |
| ★ | **Concertino del Alba** (remix) | — | el Escenario, a la hora del acto | mezcla de los 5 niveles del acto | 96–112 | transiciones entre motivos; es el jefe | — |

**Concertino:** Los Mudos tapan el Escenario con trapos grises; las 5 teclas del Alba suenan juntas y los espantan. Al final, en el horizonte, una silueta alta con un cono: Sordina, de lejos.  
**Jefe:** Mudo Raso (muchos)  
**Premio:** Hilo del Alba (diseño de línea); cielo amanecer; título «Afinador del Alba»; la Torre dispara «Primer Pulso».


### 5.3 ACTO II · EL MEDIODÍA — «El camino se abre»

*Cielo:* `dia` · *Mentor/a:* **Doña Tarabita** · *Cara del miedo de Sordina:* «¿para qué ir lejos?»

| # | Nivel | Golem guardián | Lugar | Ánimo de la canción | bpm | Foco de diseño | Tecla |
|---|---|---|---|---|---|---|---|
| 6 | **Selva Inquieta** | Golem de la Selva | La selva, con lianas que cuelgan sin balancearse | percusión juguetona, marimba y tambores | 118–122 | síncopas (a contratiempo) | Fa3 (blanca) |
| 7 | **Sabana de Acacias** | Golem de la Sabana | La sabana al mediodía con acacias y una manada de piedra | guitarra cálida, marimba y palmas suaves | 110–114 | tramos largos y rectos con saltos | Fa♯3 (negra) |
| 8 | **Dunas que Susurran** | Golem del Desierto | Dunas de arena con viento sin sonido | arpa y percusión de cuenco, hipnótica | 98–102 | cambios de velocidad (lento / rápido) | Sol3 (blanca) |
| 9 | **Oasis sin Prisa** | Golem del Oasis | Un oasis con palmeras, un estanque y mucho silencio sereno | laúd suave, casi una nana de mediodía | 94–98 | respiro: patrón sencillo; coronas fáciles | Sol♯3 (negra) |
| 10 | **Cañón del Eco Rojo** | Golem del Cañón | Un cañón rojo donde el eco llega tarde | guitarra con palmas, aire de western original | 126–130 | saltos y ráfagas de corchea; patrón que se repite con eco | La3 (blanca) |
| ★ | **Concertino del Mediodía** (remix) | — | el Escenario, a la hora del acto | mezcla de los 5 niveles del acto | 100–130 | transiciones entre motivos; es el jefe | — |

**Concertino:** Los Mudos Plomo aplastan el ritmo; el Cañón devuelve el eco; Tarabita carga a los 10 golems en su cabina hacia la plaza. El Calderón se ve de día, como una luna gris.  
**Jefe:** Mudo Plomo (lentos) + Raso  
**Premio:** Hilo del Mediodía; cielo día; título «Viajero del Mediodía»; Mirador de la Torre.


### 5.4 ACTO III · EL ATARDECER — «Lo que se despide»

*Cielo:* `atardecer` · *Mentor/a:* **Capitana Diapasón** · *Cara del miedo de Sordina:* «todo se acaba»

| # | Nivel | Golem guardián | Lugar | Ánimo de la canción | bpm | Foco de diseño | Tecla |
|---|---|---|---|---|---|---|---|
| 11 | **Bahía de la Playa** | Golem de la Playa | Una bahía con olas quietas y castillos de arena | surf suave, ukelele y caja de ritmos de mar | 116–120 | medio golpe (swing) | La♯3 (negra) |
| 12 | **Arrecife de Campanillas** | Golem del Arrecife | Un arrecife con corales que suenan como campanillas | celesta y marimba, burbujas rítmicas | 106–110 | saltos encadenados a distintas alturas | Si3 (blanca) |
| 13 | **Manglar de Zancos** | Golem del Manglar | Un manglar de raíces como zancos sobre agua quieta | cuerdas lentas, flauta y agua | 88–92 | tempo lento, tramos largos; paciencia | Do4 (blanca) |
| 14 | **Otoño Dorado** | Golem de Otoño | Un bosque de otoño con hojas colgadas en el aire | jazz cálido, trompeta con sordina y contrabajo | 98–102 | giros a contratiempo en cuesta abajo | Do♯4 (negra) |
| 15 | **Ciudad de Neón** *(ya existe)* | Golem de las Luciérnagas | Una ciudad de neón al caer la noche, con los letreros apagados | synth nocturno con bajo profundo | 128 | ráfagas y cámara; el nivel que ya existe | Re4 (blanca) |
| ★ | **Concertino del Atardecer** (remix) | — | el Escenario, a la hora del acto | mezcla de los 5 niveles del acto | 96–128 | transiciones entre motivos; es el jefe | — |

**Concertino:** El teatro se enciende de naranja. Sordina aparece, camina sin pisar y le pone un dedo de fieltro en los labios a Lucero. Las mariquitas se vuelven grises. La música se corta cuatro golpes antes del final del nivel.  
**Jefe:** Don Sordina (en persona, sin pelea)  
**Premio:** Hilo del Atardecer; cielo atardecer; título «Despedidor del Atardecer»; se abre el Foso.


### 5.5 ACTO IV · LA NOCHE — «Escuchar en la oscuridad»

*Cielo:* `noche` · *Mentor/a:* **Maruja Cantera** · *Cara del miedo de Sordina:* «quédate conmigo en silencio»

| # | Nivel | Golem guardián | Lugar | Ánimo de la canción | bpm | Foco de diseño | Tecla |
|---|---|---|---|---|---|---|---|
| 16 | **Pantano Sin Luna** | Golem del Pantano | Un pantano de noche con ruidos que no están | bajo y percusión escasa; silencios de verdad | 90–94 | silencios de dos golpes | Re♯4 (negra) |
| 17 | **Cueva de los Hongos** | Golem de los Hongos | Una cueva con hongos que se encienden de a poco | celesta onírica y un pulso lento | 82–86 | frases de 5 golpes (5/4) | Mi4 (blanca) |
| 18 | **Cámara de Cristal** | Golem de Cristal | Una cámara de cristales con el eco más largo del mundo | arpa de cristal, notas largas y brillantes | 110–114 | precisión: frases de 3 golpes (3/4) | Fa4 (blanca) |
| 19 | **Ruinas del Gran Teatro** | Golem de las Ruinas | Lo que queda del Gran Teatro, bajo tierra: butacas, telones, el foso de la orquesta | piano lento y violonchelo, muy emotivo | 74–78 | pocos giros, cámara larga: el nivel más emocional | Fa♯4 (negra) |
| 20 | **Corazón del Volcán** | Golem del Volcán | Las fraguas del Foso, donde se fundió la campana del Calderón | percusión fuerte, bajo y metales, el nivel más duro | 122–126 | máxima densidad de giros del acto | Sol4 (blanca) |
| ★ | **El Concierto del Foso** (remix) | — | el Escenario, a la hora del acto | mezcla de los 5 niveles del acto | 78–124 | transiciones entre motivos; es el jefe | — |

**Concertino:** Todo el Foso suena a medias; Lucero tararea con Pinta y la voz empieza a volver. La campana del Calderón, rota, cae y el fieltro se derrite. Lucero dice: «Sigue.»  
**Jefe:** Mudo Polilla (comen el color) + el fieltro del techo  
**Premio:** Hilo de la Noche; cielos noche y tormenta; título «Oyente de la Noche»; vuelve la voz de Lucero.


### 5.6 ACTO V · LA CIMA — «Aprender a soltar»

*Cielo:* `aurora` · *Mentor/a:* **Aníbal Barlovento** · *Cara del miedo de Sordina:* «no sueltes»

| # | Nivel | Golem guardián | Lugar | Ánimo de la canción | bpm | Foco de diseño | Tecla |
|---|---|---|---|---|---|---|---|
| 21 | **Nubes de Tormenta** | Golem de la Tormenta | Nubes enormes con relámpagos detenidos a mitad de camino | orquesta con tambores y cuerdas rápidas | 130–134 | tempo alto; truenos en el golpe | Sol♯4 (negra) |
| 22 | **Valle Invernal** | Golem de Invierno | Un valle blanco con copos congelados en el aire | piano y cuerdas, frío pero acogedor | 98–102 | giros dobles en el mismo compás (hielo resbaladizo) | La4 (blanca) |
| 23 | **Glaciar Gigante** | Golem del Glaciar | Un glaciar enorme con un golem tan grande que parece una montaña | cuerdas graves, golpes lentos como pasos | 86–90 | golpes pesados y lentos | La♯4 (negra) |
| 24 | **Aurora Boreal** | Golem de la Aurora | Un cielo de auroras congeladas en cintas de luz | coros y cuerdas etéreas, el nivel más bello | 106–110 | curvas largas y flujo | Si4 (blanca) |
| 25 | **La Montaña Anciana** | Golem Anciano de la Montaña | La cumbre: el golem más viejo, con tres picos nevados y el Faro de los Vientos en su hombro | de lento a épico: empieza casi parado y termina a toda orquesta | 84–144 | acelerando: la velocidad sube en escalones | Do5 (blanca) |
| ★ | **El Gran Concertino** (remix) | — | el Escenario, a la hora del acto | mezcla de los 5 niveles del acto | 88–144 | transiciones entre motivos; es el jefe | — |

**Concertino:** Los 25 golems despiertan a la vez y tocan su tecla en el Gran Teclado de la plaza. Madama Batuta, dorada, aparece como silueta dentro del Calderón.  
**Jefe:** Los tres tipos de Mudos, y las motas de fieltro  
**Premio:** Hilo de la Cima; cielo aurora; título «Voz de la Cima»; se abre «La Última Nota».


### 5.7 El final y el Bis

**La Última Nota** — Dentro del Calderón, sobre el Gran Teatro entero. Cielo `cosmos`, bpm 100 → 60, ≈ 150 s. Ánimo: de una orquesta llena a un solo acorde largo.

- **I. Ritardando.** El tempo baja de 100 a 60: el mundo se hace lento. Los Mudos muestran falsas entradas (luces que parpadean sin compás). Aprendes a fiarte del oído.
- **II. Fermata.** Ocho golpes SIN GIRAR mientras la música se queda en un acorde. El camino es recto, el cielo se calla. Los Mudos dan falsas señales; quien se quede quieto lo supera. «El silencio también es música.»
- **III. La Última.** Un solo giro final, a destiempo de lo que el jugador esperaba: la línea marca el compás y Lucero toca la nota (la nota 26: la que faltaba). El Calderón se abre.

*Premio:* Hilo de la Última Nota; título «Última Nota»; logro «Terminar bien»; se abre el Bis.

**Bis: Canción Nueva** — La plaza al amanecer, con todos. Cielo `primavera`, 110 bpm, ≈ 60 s. Nivel de celebración, corto y fácil. Al terminar, Madama Batuta entrega la Batuta en blanco (el editor) y empieza lo de las temporadas.


**Total: 1 Prólogo + 25 capítulos + 5 Concertinos + 1 Final + 1 Bis = 33 niveles.** Con el Tutorial, «Teclas de Marfil» y «Ciudad de Neón» ya hechos, faltan **30 niveles nuevos** (los Concertinos reutilizan tramos de los de su acto: bajan el trabajo).


### 5.8 Fichas de capítulo (beat sheet)
Cinco golpes de historia por nivel, con el **porcentaje del nivel** en que caen: **0–10 %** entrada, **10–40 %** desarrollo, **40–60 %** pausa/giro, **60–90 %** clímax, **90–100 %** despertar. Claude los usa para colocar `SkyKey`, `CameraKey` y partículas (formato en la sección 12).


**Prólogo · Tutorial**

- *0–10 %* — Plaza gris y quieta; una mariquita zumba (Pinta).
- *10–40 %* — Lucero muestra el primer giro (sin palabras).
- *40–60 %* — Primeros diamantes: cada uno enciende una nota.
- *60–90 %* — Coronas: «hay tres en cada sitio».
- *90–100 %* — Meta: se enciende la primera luz del parque.

**1. Teclas de Marfil** · Golem del Compás · `amanecer`

- *0–10 %* — Plaza gris: la línea y Lucero entran al Teatro por la puerta lateral.
- *10–40 %* — Pasillo de teclas: cada acierto levanta una tecla y suena su nota.
- *40–60 %* — Escalera de teclas negras: el único tramo oscuro; Lucero mira atrás.
- *60–90 %* — Sala del piano: los pliegues de fieltro caen del techo; la cámara sube.
- *90–100 %* — El Compás, congelado en su reverencia; el último giro lo despierta.

**2. Terrazas de Primavera** · Golem de Primavera · `amanecer`

- *0–10 %* — Terrazas grises; una abeja inmóvil en el aire.
- *10–40 %* — Cada giro bien dado pinta una terraza: pasto, flores, agua.
- *40–60 %* — Descanso en la cima: el cerezo diminuto sin una flor.
- *60–90 %* — Las abejas arrancan a volar con el compás.
- *90–100 %* — Despierta el jardinero; las abejas lo coronan.

**3. Campo de Girasoles** · Golem de los Girasoles · `amanecer`

- *0–10 %* — Los girasoles miran todos a la nada.
- *10–40 %* — Cada giro les devuelve la cara al sol, hilera por hilera.
- *40–60 %* — Un claro sin música: Lucero tararea sola.
- *60–90 %* — Ráfaga alegre de 4: el campo entero baila.
- *90–100 %* — La bola sonriente se despierta y rueda de contento.

**4. Pétalos en el Aire** · Golem del Cerezo · `amanecer`

- *0–10 %* — Pétalos quietos en el aire como una foto.
- *10–40 %* — Giros que se responden: cada frase tiene eco.
- *40–60 %* — Lucero toma la mano de la línea (primer Dúo).
- *60–90 %* — Los pétalos caen en espiral; el cielo se parte (el Calderón tiembla).
- *90–100 %* — El cerezo se inclina y les da una flor.

**5. Bosque de Bambú** · Golem de Bambú · `amanecer`

- *0–10 %* — Bambú tieso; una niebla gris entre los troncos.
- *10–40 %* — Tramos marciales: ráfaga de cuatro, descanso, ráfaga.
- *40–60 %* — Los primeros Mudos se asoman entre las cañas.
- *60–90 %* — La velocidad sube: los troncos se van cayendo al paso.
- *90–100 %* — El gran bambú se dobla; la niebla se abre.

**6. Selva Inquieta** · Golem de la Selva · `dia`

- *0–10 %* — Lianas colgando quietas; Doña Tarabita llega con la cabina.
- *10–40 %* — Giros a contratiempo: las lianas se balancean.
- *40–60 %* — Cruce del primer hueco en la tarabita.
- *60–90 %* — Los monos de piedra despiertan y siguen el ritmo.
- *90–100 %* — El golem de cuatro brazos se une al tambor.

**7. Sabana de Acacias** · Golem de la Sabana · `dia`

- *0–10 %* — La sabana quieta, los animales congelados.
- *10–40 %* — Tramo largo: el sol corre por el horizonte.
- *40–60 %* — Salto sobre el río seco; el agua vuelve al caer.
- *60–90 %* — La manada de piedra se pone en marcha.
- *90–100 %* — El rinoceronte-acacia levanta la cabeza.

**8. Dunas que Susurran** · Golem del Desierto · `dia`

- *0–10 %* — Dunas mudas, el viento sin sonido.
- *10–40 %* — Velocidad lenta: la arena se mueve como agua.
- *40–60 %* — Un espejismo: el teatro en el horizonte.
- *60–90 %* — Velocidad alta: la tormenta de arena persigue el compás.
- *90–100 %* — El saguaro-brazo señala hacia arriba.

**9. Oasis sin Prisa** · Golem del Oasis · `dia`

- *0–10 %* — Oasis dorado, el agua en pausa.
- *10–40 %* — Camino fácil entre palmeras: ritmo de nana.
- *40–60 %* — Parada: Lucero y la línea se sientan a beber.
- *60–90 %* — Cuatro compases de silencio sin giro (el silencio como regalo).
- *90–100 %* — El estanque se llena, la tortuga asoma la cabeza.

**10. Cañón del Eco Rojo** · Golem del Cañón · `dia`

- *0–10 %* — Cañón en pausa; el eco aún no llegó.
- *10–40 %* — Saltos entre mesetas con el eco repitiendo los giros.
- *40–60 %* — La cabina de Tarabita cruza el abismo sobre la pausa.
- *60–90 %* — Eco doble: el cañón entero devuelve el patrón.
- *90–100 %* — El golem se toca el sombrero y sonríe de medio lado.

**11. Bahía de la Playa** · Golem de la Playa · `atardecer`

- *0–10 %* — Olas congeladas en el aire como vidrio.
- *10–40 %* — Giros con swing: cada ola rompe en el medio golpe.
- *40–60 %* — La Corchea llega; la capitana golpea el diapasón.
- *60–90 %* — Salto por una ola gigante.
- *90–100 %* — El castillo-cabeza se levanta y suelta una carcajada.

**12. Arrecife de Campanillas** · Golem del Arrecife · `atardecer`

- *0–10 %* — Peces colgados en el agua como lámparas apagadas.
- *10–40 %* — Los corales suenan al pisarlos: una melodía.
- *40–60 %* — Un nicho secreto: el recuerdo de la noche del Calderón.
- *60–90 %* — Los peces vuelan y siguen el compás.
- *90–100 %* — El cangrejo cierra la pinza con orgullo.

**13. Manglar de Zancos** · Golem del Manglar · `atardecer`

- *0–10 %* — Agua de espejo sin una ondulación.
- *10–40 %* — Tramos largos donde cada giro dibuja una ondulación.
- *40–60 %* — La capitana: «Era un buen hombre. Solo tenía miedo.»
- *60–90 %* — Las raíces se levantan como una escalera.
- *90–100 %* — La garza-golem da su primer paso.

**14. Otoño Dorado** · Golem de Otoño · `atardecer`

- *0–10 %* — Hojas en el aire; un golem dormido bajo el montón.
- *10–40 %* — Cuesta abajo: giros perezosos a contratiempo.
- *40–60 %* — Lucero se acurruca a su lado: «Es tentador. Pero no.»
- *60–90 %* — La cuesta sube de golpe: el ritmo despierta.
- *90–100 %* — El golem bosteza y se sacude las hojas.

**15. Ciudad de Neón** · Golem de las Luciérnagas · `atardecer`

- *0–10 %* — Neones apagados; una luciérnaga prende un solo letrero.
- *10–40 %* — Ráfagas por avenidas: cada giro enciende una manzana.
- *40–60 %* — Aire alto: la ciudad se ve entera desde arriba.
- *60–90 %* — La música sube; un neón rojo parpadea.
- *90–100 %* — El farol se enciende. Algo se apaga detrás.

**16. Pantano Sin Luna** · Golem del Pantano · `noche`

- *0–10 %* — Niebla de fieltro; Lucero ya no habla.
- *10–40 %* — Ruidos falsos: los silencios son reales (2 golpes).
- *40–60 %* — Pinta zumba a ritmo: «por aquí».
- *60–90 %* — El pantano se levanta como un telón.
- *90–100 %* — El golem sale de su escondite y croa.

**17. Cueva de los Hongos** · Golem de los Hongos · `noche`

- *0–10 %* — Cueva oscura; hongos apagados.
- *10–40 %* — Frases de 5 golpes: raro, pero el cuerpo lo aprende.
- *40–60 %* — Maruja golpea una roca: tac-tac-tac. Lucero entiende.
- *60–90 %* — Un sueño compartido: la voz de Lucero en una burbuja.
- *90–100 %* — El sombrero se enciende como una lámpara.

**18. Cámara de Cristal** · Golem de Cristal · `noche`

- *0–10 %* — Cámara oscura; cristales que no reflejan nada.
- *10–40 %* — Frases de tres: valsecito exacto.
- *40–60 %* — El cristal grande suena, pero falta una nota.
- *60–90 %* — El golem ofrece la punta de su hombro: se parte.
- *90–100 %* — La nota viaja por toda la cámara.

**19. Ruinas del Gran Teatro** · Golem de las Ruinas · `noche`

- *0–10 %* — Butacas cubiertas de polvo y fieltro.
- *10–40 %* — Un pasillo largo: cada giro enciende una butaca.
- *40–60 %* — Seis piedras flotan y muestran seis escenas (sin texto).
- *60–90 %* — Madama Batuta, dorada y dormida, entre telones.
- *90–100 %* — El golem baja la cabeza: perdona sin decirlo.

**20. Corazón del Volcán** · Golem del Volcán · `noche`

- *0–10 %* — Una fragua gigante, fría; el fieltro cubre todo.
- *10–40 %* — Ráfagas densas: cada acierto enciende una llama.
- *40–60 %* — La campana del Calderón, rota, cuelga del techo.
- *60–90 %* — Todo estalla en la corchea: el Volcán ruge.
- *90–100 %* — El golem respira: ya no quema, calienta.

**21. Nubes de Tormenta** · Golem de la Tormenta · `tormenta`

- *0–10 %* — Rayos detenidos, nubes sin moverse.
- *10–40 %* — Cada acierto es un trueno en el golpe.
- *40–60 %* — Barlovento asoma por un claro: «Hoy sopla del Sur».
- *60–90 %* — La tormenta se vuelve orquesta.
- *90–100 %* — El golem sonríe: la lluvia suena a aplauso.

**22. Valle Invernal** · Golem de Invierno · `aurora`

- *0–10 %* — Copos quietos; Lucero tiembla.
- *10–40 %* — Hielo resbaladizo: giros dobles.
- *40–60 %* — El golem la carga sin decir palabra.
- *60–90 %* — Los copos caen a ritmo.
- *90–100 %* — Refunfuña… y se le escapa una sonrisa.

**23. Glaciar Gigante** · Golem del Glaciar · `aurora`

- *0–10 %* — Un iceberg inmóvil que parece una montaña.
- *10–40 %* — Pasos lentos y pesados, en los golpes graves.
- *40–60 %* — Las grietas: hay que saltar entre bloques.
- *60–90 %* — El gigante se agacha: es un puente.
- *90–100 %* — Se le cae un pingüino del hombro; lo atrapa.

**24. Aurora Boreal** · Golem de la Aurora · `aurora`

- *0–10 %* — Cintas de aurora inmóviles como seda.
- *10–40 %* — Flujo largo: cada giro mueve una cinta.
- *40–60 %* — Las cintas forman un pentagrama.
- *60–90 %* — El golem canta (un coro de una sola voz).
- *90–100 %* — Las cintas se hacen camino.

**25. La Montaña Anciana** · Golem Anciano de la Montaña · `aurora`

- *0–10 %* — La montaña casi inmóvil; el viento detenido.
- *10–40 %* — Escalones de velocidad: cada uno es un tramo más rápido.
- *40–60 %* — Barlovento entrega su bufanda: el hilo.
- *60–90 %* — Se ve el Calderón: un arco gris enorme.
- *90–100 %* — La montaña levanta la cabeza: Do agudo.

## 6. Los 25 Guardianes: papel y arco

Los 25 golems son **las 25 teclas del Gran Teclado** (Do3 a Do5, dos octavas): **15 blancas y 10 negras**. Empiezan como **estatua** (la pose que ya traen: `Golem.estatua(modelo, a, true)`), y despiertan con su clip de `despertar_estatua`, su balbuceo y su nota (el `ding` de su pack de sonidos). Ninguno habla con palabras; **todo se entiende por el gesto**.

**Distinción importante:** los **25 Guardianes** son *la naturaleza* (bioma, estación). Los **6 Artesanos** de los minijuegos (Péndulo, Molinete, Badajo, Agujas, Fuelle, Crisol) son *el oficio* de la plaza: no se volvieron piedra porque estaban en sus talleres; cuando el Calderón cayó, siguieron trabajando para que el parque no se apagara del todo. Los dos grupos se juntan en la escena «Los veinticinco» (C17).

| Cap. | Golem | Tecla | Papel en la historia | Arco | Cómo despierta | Qué hace en el lobby después | Estela (3 coronas) |
|---|---|---|---|---|---|---|---|
| 1 | **Golem del Compás** | Do3 (blanca) | Maestro de ceremonias. La primera tecla (Do). Anuncia todo lo que pasa. | Showman que no calla nunca → aprende a dejar silencios; en el final dará la entrada de los 25. | Se levanta de su reverencia congelada; la barriga-tambor hace «¡pa-pa-RAM!» y la bocina toca la fanfarria del teatro. Se ilumina la 1.ª tecla del Gran Teclado. | Anunciador del Escenario: aplaude cuando alguien completa un nivel. | Estela de Marfil |
| 2 | **Golem de Primavera** | Do♯3 (negra) | El jardinero: la primera semilla de color. | Paciente hasta la exasperación → planta el primer brote que no se puede esperar. | Estira los brazos de nudillos y de sus hombros brotan flores; la abeja se posa en su cabeza. | Cuida el jardín cerca del Escenario; las flores del parque crecen con el progreso. | Estela de Pétalos |
| 3 | **Golem de los Girasoles** | Re3 (blanca) | La alegría que no se rindió. | Siempre sonriente → entiende que se puede sonreír estando triste; enseña a Lucero a tararear. | Su girasol-aureola gira hacia el sol por primera vez; se oye una risita en cuatro notas. | Su aureola ilumina la plaza al amanecer. | Estela de Girasol |
| 4 | **Golem del Cerezo** | Re♯3 (negra) | El maestro del Dúo. | Romántico y delicado: cree que el amor es cosa de cuentos → lo ve en la línea y Lucero. | Los pétalos caen solo cuando la línea y Lucero suenan juntas; el árbol suspira. | Su cerezo florece junto a la fuente: sitio favorito para el Dúo. | Estela de Cerezo |
| 5 | **Golem de Bambú** | Mi3 (blanca) | El que cuida la puerta del primer Concertino. | Disciplinado hasta la rigidez → aprende a doblarse sin romperse. | Un nudo de su cuerpo cruje: se dobla en reverencia y no se rompe. | Guardián de la puerta de la Torre del Ritmo. | Estela de Hojas de Bambú |
| 6 | **Golem de la Selva** | Fa3 (blanca) | Primera parada del Mediodía; el que enseña la síncopa. | No puede quedarse quieto → aprende que esperar el golpe también es bailar. | Sus 4 brazos tocan 4 ritmos distintos a la vez y de repente se sincronizan. | En la puerta de la Selva del lobby. | Estela de Lianas |
| 7 | **Golem de la Sabana** | Fa♯3 (negra) | El protector de los animales: al despertar, vuelve la fauna. | Protector silencioso → carga con las voces de los animales y las devuelve. | Los pájaros de la acacia de su lomo cantan; las voces de la fauna del lobby regresan. | Cuida a los animales del lobby; con él vuelven sus voces y ambientes. | Estela de Acacia |
| 8 | **Golem del Desierto** | Sol3 (blanca) | El que escucha: encuentra la primera pista del Calderón. | Tímido y callado → es quien oye que «el silencio tiene dirección». | Asoma la cabeza de lejos, apoya la oreja en la arena y señala hacia arriba (el Calderón). | Mira al horizonte desde las dunas; señala la sombra del Calderón. | Estela de Arena |
| 9 | **Golem del Oasis** | Sol♯3 (negra) | El respiro del acto. Enseña que los silencios son parte de la música. | Hospitalario y sin prisa → es el primer golem que dice «sí, quédate… pero no para siempre». | El estanque de su caparazón se llena y la palmera da sombra; los peces se asoman. | Zona de descanso: el cielo y la música de descanso se eligen aquí. | Estela de Palma |
| 10 | **Golem del Cañón** | La3 (blanca) | El Eco: repite lo que la línea toca; jefe del Mediodía. | Relajado y socarrón → deja el disimulo y reconoce que sí le importaba. | Se toca el ala de su sombrero-meseta; su eco responde a la línea dos compases tarde. | Se apoya en la pared del Oeste; su eco repite la última nota que toques. | Estela de Roca Roja |
| 11 | **Golem de la Playa** | La♯3 (negra) | Presenta a la Capitana Diapasón y el mar. | Despreocupado y bromista: usa los chistes para no sentir tristeza → termina contando el chiste más serio. | Su cabeza de castillo se deshace en arena y se rehace con la ola. | Cuenta chistes en el Muelle de la Capitana. | Estela de Espuma |
| 12 | **Golem del Arrecife** | Si3 (blanca) | El testigo: vio la noche del Calderón y la muestra. | Curioso y entrometido → su fisgoneo se vuelve responsabilidad. | Una pinza abre un nicho donde guardaba un recuerdo; los peces nadan por el aire. | Le enseña a los jugadores un recuerdo del Calderón (primer tableau). | Estela de Coral |
| 13 | **Golem del Manglar** | Do4 (blanca) | Maestro de la paciencia. | Contemplativo: mira sin actuar → por primera vez da un paso. | Estira el cuello como garza y da UN paso lento que mueve todo el manglar. | Se queda de pie en la orilla del lago. | Estela de Manglar |
| 14 | **Golem de Otoño** | Do♯4 (negra) | El espejo de Sordina: él SÍ quería quedarse dormido para siempre. | Perezoso: la pausa le pareció cómoda → Lucero lo despierta y entiende por qué hay que seguir. | Bosteza, se estira y las hojas que le cubrían el cuerpo caen en remolino. | Duerme la siesta en el Bosque de Otoño del lobby. | Estela de Hojas |
| 15 | **Golem de las Luciérnagas** | Re4 (blanca) | La luz del final del acto: su farol será la única luz cuando Lucero pierda la voz. | Tímido y nocturno → se atreve a brillar en grande. | Su farol-panza se enciende y las luciérnagas encienden los neones de la ciudad, uno por uno. | Se esconde en el farol más lejano del parque y brilla de noche. | Estela de Neón |
| 16 | **Golem del Pantano** | Re♯4 (negra) | El miedo: abre el Acto IV. | Nervioso y asustadizo → da el primer paso adelante aunque tiemble. | Asoma los ojos de torreta; las libélulas titilan una a una. | Vigía nervioso: avisa con un croar cuando hay algo nuevo. | Estela de Libélulas |
| 17 | **Golem de los Hongos** | Mi4 (blanca) | El que sueña lo que otros olvidan: sabe dónde está la voz. | Soñador y despistado → su sueño es el mapa del Foso. | Su sombrero de seta se infla y suelta esporas de luz que forman un mapa. | Duerme en un rincón del Foso y regala una vista de sus sueños. | Estela de Esporas |
| 18 | **Golem de Cristal** | Fa4 (blanca) | La caja de resonancia: amplifica la voz que viene. | Orgulloso y elegante → ofrece lo más suyo: la punta de su cristal. | Su cristal de hombro vibra con una nota pura y la lanza al aire. | Su cristal canta al pasar; falta su punta (vuelve en el final). | Estela de Cristal |
| 19 | **Golem de las Ruinas** | Fa♯4 (negra) | El narrador de piedra: muestra los murales de lo que pasó. | Melancólico y poeta → perdona. | Sus piedras flotantes forman, una a una, los 6 murales de la historia. | Su mural de seis piedras cuelga junto a Doña Concha. | Estela de Piedras |
| 20 | **Golem del Volcán** | Sol4 (blanca) | El orgulloso al que obligaron a enfriarse; derrite el fieltro. | Temperamental y orgulloso → vuelve a arder sin quemar. | Su cráter humea y lanza un chorro de brasas que derrite el fieltro del techo. | Calienta la entrada al Foso en invierno. | Estela de Brasas |
| 21 | **Golem de la Tormenta** | Sol♯4 (negra) | El que rompe el techo gris con truenos. | Irritable → su lluvia se vuelve aplauso. | Estalla un trueno en el golpe y la lluvia empieza como un aplauso. | Se queda de nube sobre el parque cuando llueve. | Estela de Relámpagos |
| 22 | **Golem de Invierno** | La4 (blanca) | Carga a Lucero por la nieve. | Gruñón pero tierno → admite que le gusta tener compañía. | Se le caen los carámbanos de la barba y refunfuña con los brazos cruzados… sonriendo. | Gruñe cariñoso en el Invierno del lobby. | Estela de Nieve |
| 23 | **Golem del Glaciar** | La♯4 (negra) | El puente: se tiende como camino hacia la cima. | Torpe y amable → hace lo más preciso de su vida en el momento justo. | Se endereza (crujen los hielos) y extiende el iceberg-hombro como puente. | Su iceberg-hombro sirve de banco gigante. | Estela de Hielo |
| 24 | **Golem de la Aurora** | Si4 (blanca) | Teje el camino de luz hacia el Calderón con las cintas del hilo de la Directora. | Silenciosa y mística → por primera vez canta (voz de coro). | La capucha se abre; el único ojo brilla; las cintas de aurora empiezan a moverse como una partitura. | Sus cintas ondulan sobre el Escenario de noche. | Estela de Aurora |
| 25 | **Golem Anciano de la Montaña** | Do5 (blanca) | La tecla 25 (Do agudo). Recuerda el primer pulso. | Sabio y lentísimo → apura el paso por primera vez en mil años. | Levanta la cabeza (tardó una eternidad), mira al Calderón y su nota cierra la octava. | Su cumbre es el Mirador de la Torre. | Estela de Cumbre |

### 6.1 Los 6 Artesanos y el reparto de los minijuegos

| Minijuego | Clave de premio | Quién | Papel en la historia | Cambios por acto |
|---|---|---|---|---|
| Tambor del Compás | `simon` | Maese Péndulo · Celestina · Don Garzón | Siempre abierto. Cuenta cómo el Compás intentó mantener el tiempo. | Acto I: tarima polvorienta → Acto V: tarima con luces. Página 5. |
| La Comba de los Golems | `tiles` | Molinete · Doña Badajo · Pita · Tito Cordel | Siempre abierto. Saltar es el ritmo del cuerpo. | Tarabita pasa a saludar en el Acto II. Página 6. |
| Duelo de Líneas | `maze` | Don Agujas · Paco Bocina · Tomasa | Siempre abierto. Compite con las líneas de los demás. | Paco narra la historia de «los giros» como si fuera un partido. Página 7. |
| La Orquesta del Granero | `notes` | Maese Fuelle · Remigio · Lula | Siempre abierto. Dirigir a los animales. | Los animales de la orquesta son los que vuelven con la Sabana. Página 8. |
| La Campanería | `campanas` | Tío Crisol · Adelina · Gaspar | Siempre abierto. Cada jugador es una campana (coop). | En el Acto III suenan seis campanas por primera vez. Página 9. |

*Nota:* «La Campanería» usa una clave nueva (`campanas`) porque ya no queda ninguna de las cuatro viejas libre (la deja así el trabajo anterior).

### 6.2 Los demás
- **Tictac** (autómata de latón, club de mesa y Foso): guardián solitario del Foso; su arco es *perder bien*.
- **Los 62 animales:** son el público de la Canción. Se «apagan» (quedan quietos y en silencio) según el acto y vuelven con la Sabana (cap. 7); en el final, aplauden.
- **Profe Noob** (Academia del Editor): sigue igual; en el Bis es el primero en recibir una batuta en blanco.
- **Los amigos que pasean** (NPC de cada jugador): no cambian; reciben una línea nueva por acto.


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


## 8. Escenas y diálogos

### 8.1 Cómo se escribe una escena (convenciones)
- **Duración:** 10–60 s, siempre con botón de **saltar** (mantener pulsado). Una escena importante se puede ver otra vez desde el **Libreto**.
- **Texto:** burbujas del estilo del juego (pergamino, marco de nogal, filete de latón; sin lacre salvo el grito). **Máximo 2 burbujas por escena** y cada una de **3–9 palabras**.
- **Golems:** nunca texto real; **balbuceo** escrito entre signos de exclamación, con su sonido propio. Se subtitula solo con una nota ♪ y el gesto.
- **Sordina:** burbuja **gris, fina, sin lacre**, y la música baja casi a cero.
- **Cámara:** en el compás. Los cortes caen **en el golpe**; el lenguaje completo está en la sección 12.4.
- **Resultado de cada escena:** apunta un *flag* y puede abrir algo (ver StoryData).

### 8.2 El balbuceo de cada golem (para los despertares)
| Cap. | Golem | Su balbuceo | Cómo suena (del pack de voces) |
|---|---|---|---|
| 1 | Golem del Compás | *¡Pa-pa-RAM, tin-tin-TÍN!* | notas de escala, cantarín |
| 2 | Golem de Primavera | *Mmo-ro, mmo-ro… ¡mmo-ROOO!* | calmo, grave cálido |
| 3 | Golem de los Girasoles | *¡Ji-ji-jii-LÍ!* | agudito alegre |
| 4 | Golem del Cerezo | *Aaah-lu… lu-lai… lai.* | suspiro suave |
| 5 | Golem de Bambú | *¡Toc. Toc-toc. TOC!* | tubo hueco, seco |
| 6 | Golem de la Selva | *¡Uu-a-a-UU! Ka-ka-KAA!* | saltarín, doble |
| 7 | Golem de la Sabana | *Rrrom-bo… rrom-BO.* | grave, tranquilo |
| 8 | Golem del Desierto | *S-s-su… sss-suu?* | tímido, bajito |
| 9 | Golem del Oasis | *Glu-glu… glooo.* | burbujeo |
| 10 | Golem del Cañón | *Jey-jo… jeyyy-JO.* | arrastrado, socarrón |
| 11 | Golem de la Playa | *¡Pfff-ja-ja-JAA!* | risa de olas |
| 12 | Golem del Arrecife | *¡Clic-clic! ¿Clic-CLAC?* | clics curiosos |
| 13 | Golem del Manglar | *Uuum… uuum-mmm.* | zumbido lento |
| 14 | Golem de Otoño | *Hhh-aaa-ahmm… zzz.* | bostezo largo |
| 15 | Golem de las Luciérnagas | *Pi-pi… pi-PI-pi.* | campanitas diminutas |
| 16 | Golem del Pantano | *¡Kro! ¡Kro-kro-kro!* | croar nervioso |
| 17 | Golem de los Hongos | *Pomf… po-po-pomf…?* | esporas, blandito |
| 18 | Golem de Cristal | *¡Tiiin-ling! Ti-ling.* | campanita fina |
| 19 | Golem de las Ruinas | *Mmmh… arr-oo… mmhh.* | murmullo de piedra |
| 20 | Golem del Volcán | *¡RRRUM-ba-BUM!* | retumbo y chisporroteo |
| 21 | Golem de la Tormenta | *¡Bzzt-KRAK! Bzzt!* | zumbido eléctrico |
| 22 | Golem de Invierno | *Grrrmf. Hmpf. …Grmf.* | gruñido áspero |
| 23 | Golem del Glaciar | *Brrr-RUUM… bruu.* | muy grave |
| 24 | Golem de la Aurora | *Aaa-ooo-iii (coro)* | coro brillante |
| 25 | Golem Anciano de la Montaña | *Muuuu… mmmm… ¡MUUU!* | el más grave y lento |

### 8.3 Las 20 escenas clave (guiones)
Formato: **Dónde / cuándo** · **Quién** · **Cámara** · **Guion** · **Sonido y efectos** · **Al terminar**.

#### C00 · Apertura: «La nota última» (sin palabras, 30 s)
- **Dónde / cuándo:** primera vez que se abre el juego, antes del Tutorial. **Quién:** la Directora (dorada de luz), 25 golems en miniatura, Sordina de espaldas, animales de público.
- **Cámara:** PG del Gran Teatro lleno → DOLLY hacia la Directora → PM de su batuta → PICADO del telonero junto a la cuerda del telón → PP de sus manos temblando → CONTRA del Calderón bajando como un arco gris.
- **Guion:** la Directora dirige el acorde final. Sordina mira su reloj sin agujas, cierra los ojos y baja el telón *a medias*… y lo detiene. El acorde no se apaga. Los golems se quedan quietos y se vuelven piedra uno por uno (en orden de teclas). Una mariquita sale volando; detrás de ella, un **hilo de luz**.
- **Sonido:** el acorde final de una orquesta; al bajar el Calderón, todo se **corta** menos una nota aguda (el hilo). Un único latido de metrónomo.
- **Al terminar:** flag `apertura_vista`. Pasa a C01.

#### C01 · La plaza gris (25 s)
- **Quién:** Lucero, Pinta, la línea. **Cámara:** PG de la plaza gris (el Calderón enorme arriba) → PM de Lucero sentada en el borde de la fuente → PP de Pinta posándose en su mano → la línea entra por un lado; DOLLY-IN en Lucero.
- **Guion:** Lucero toca su afro (`tocar_afro`). Pinta zumba. **Lucero:** *«Mira. Las mariquitas se mueven.»* — se pone de pie y señala el camino. **Lucero:** *«Vamos.»*
- **Al terminar:** `prologo_visto`. Empieza el Tutorial.

#### C02 · «Chisss.» (20 s)
- **Cuándo:** al terminar el Tutorial, al pisar el Escenario. **Quién:** Doña Concha.
- **Cámara:** PG del Escenario apagado → PICADO a la concha polvorienta → PM al abrirse → PP de la mano manchada de tinta con el libreto.
- **Guion:** la concha cruje y se abre; asoma Doña Concha y baja el dedo a los labios. **Concha:** *«Chisss. Que hay función.»* Mira a Lucero. **Concha:** *«Esa página la tenía yo… ¿dónde la dejé?»* (ríe bajito y cierra la concha).
- **Al terminar:** `concha_conocida`; se abre el Acto I.

#### C03 · Primera tecla (25 s)
- **Cuándo:** tras «Teclas de Marfil». **Quién:** Golem del Compás, Doña Concha, Lucero.
- **Cámara:** PG de la plaza → PICADO al Gran Teclado (25 teclas grises) → PP de la primera tecla que se hunde y suena → DOLLY por la fila → PM del Compás que sale de la sala del piano y hace su reverencia.
- **Guion:** suena el **Do**. Una mancha de color corre desde la primera tecla por la plaza (el suelo gris se vuelve nogal y latón). El Compás: *«¡Pa-pa-RAM, tin-tin-TÍN!»* y señala las otras 24 teclas. **Concha:** *«Faltan veinticuatro.»*
- **Sonido:** su nota + una fanfarria breve. **Al terminar:** `tecla_1`, estado 1 del Escenario.

#### C04 · Despertar de golem (plantilla, 10–14 s)
- **Cámara en 4 planos:** (1) PG del lugar con el golem de piedra → (2) PICADO/CONTRA lento hacia su cara → (3) PM al abrir los ojos y hacer su clip de despertar → (4) CORTE en el golpe a la plaza: su tecla se hunde en el Gran Teclado y suena su nota.
- **Guion:** el golem balbucea su frase (tabla 8.2), hace su gesto de «feliz» y mira a la línea. Lucero asiente.
- **Datos:** `clip_despertar`, `babble`, `nota` y `camara_template` por capítulo (ver StoryData).

#### C05 · El primer Dúo (25 s)
- **Cuándo:** tras «Pétalos en el Aire». **Quién:** Lucero, la línea, Golem del Cerezo.
- **Cámara:** PG del cerezo → ÓRBITA lenta alrededor de Lucero y la línea → PP de la mano de Lucero y el hilo de la línea → PICADO al cielo: el Calderón se agrieta.
- **Guion:** los pétalos caen solo cuando suenan juntas. **Lucero:** *«Otra vez. Tú pones el compás, yo la nota.»* El cielo hace «crac»; una grieta de luz cruza el arco gris y se cierra.
- **Al terminar:** `duo_presentado`.

#### C06 · Primer Pulso (30 s)
- **Cuándo:** primera subida a la Torre del Ritmo tras el Concertino del Alba. **Quién:** Lucero y la línea. (El cartel de la Página 1 está pegado arriba.)
- **Cámara:** subida en PICADO por la espiral de plataformas → llega arriba: PG de todo el mundo, el Calderón enorme al fondo → PP del cartel → CONTRA de la línea lanzando un pulso.
- **Guion:** *Cartel:* «Gran Función de Despedida. Mañana, última nota.» **Lucero:** *«Eso ya estaba escrito.»* El pulso de luz cruza el mundo y hace temblar todas las estatuas.
- **Al terminar:** `primer_pulso`; Página 1.

#### C07 · Una silueta (15 s)
- **Cuándo:** final del Concertino del Alba. **Cámara:** PG de la plaza en niebla → lejos, entre los trapos grises, un cono torcido y una capa de telón (CONTRA muy lejano) → una luz del Escenario se apaga.
- **Guion:** sin palabras. Pinta se esconde en el afro de Lucero.
- **Al terminar:** `sordina_visto`; Acto II.

#### C08 · La cabina (20 s)
- **Cuándo:** inicio del Acto II. **Quién:** Doña Tarabita.
- **Cámara:** PG del cañón → PAN lateral siguiendo el cable → PM de la cabina vacía que llega sola → PP de Tarabita girando la manivela.
- **Guion:** **Tarabita:** *«¡Móntate, mija, que el cable aguanta!»* La cabina se balancea, la polea del sombrero gira. **Tarabita (bajito):** *«Del otro lado se oye algo.»*

#### C09 · Cabina llena (25 s)
- **Cuándo:** final del Concertino del Mediodía. **Cámara:** PG del cielo → la cabina, llena de golems, cruza el arco del Calderón → PM de la cabina con los 10 golems asomados → llegada a la plaza: DOLLY-IN al Compás, que baja la mano para recibirlos.
- **Guion:** el Compás: *«¡Pa-pa-RAM!»* (los golems le contestan cada uno con su balbuceo). **Tarabita:** *«Vean pues.»*

#### C10 · La Corchea (20 s)
- **Cuándo:** inicio del Acto III. **Quién:** Capitana Diapasón.
- **Cámara:** PG del mar quieto → CONTRA de la capitana en la proa → PP del diapasón al golpear la bota → anillos de vibración que corren por el agua y la afinan.
- **Guion:** **Diapasón:** *«¡La mar también tiene su La!»* (carcajada). Las olas suenan: el mar entero afinado.

#### C11 · El recuerdo del arrecife (30 s)
- **Cuándo:** capítulo 12. **Quién:** Golem del Arrecife; recuerdo de Sordina.
- **Cámara:** PM de la pinza que abre un nicho → entra la luz → la imagen (en tono sepia desaturado, borde redondeado) del teatro: Sordina bajando el telón *despacio* con las manos temblando → CORTE al PP de sus ojos de luz.
- **Guion:** sin palabras. La línea baja la «mirada» (la cámara) al suelo.

#### C12 · «Era un buen hombre» (25 s)
- **Cuándo:** capítulo 13. **Quién:** Diapasón, Lucero.
- **Cámara:** PG del manglar al atardecer → PM de la Capitana de espaldas al mar → PP de Lucero mirando al suelo.
- **Guion:** **Diapasón:** *«Era un buen hombre. Solo tenía miedo.»* **Lucero:** *«¿De qué?»* **Diapasón:** *«De que se acabara.»*

#### C13 · Un dedo de fieltro (40 s)
- **Cuándo:** final del Concertino del Atardecer. **Quién:** Sordina, Lucero, Pinta, la línea.
- **Cámara:** PG del Escenario naranja → CONTRA lento de Sordina que se desliza → PM de Lucero → PP de su dedo de fieltro (disco) acercándose a los labios de ella → PP de Pinta, que se apaga (gris).
- **Guion:** **Sordina:** *«Shhh.»* **Sordina:** *«Quédate.»* Lucero abre la boca y no sale sonido. Sordina inclina el cono, como pidiendo perdón, y se va. La música **se corta**; solo queda el zumbido de Pinta, cada vez más bajo.
- **Al terminar:** `lucero_muda`; Acto IV; **Foso**.

#### C14 · El Foso (30 s)
- **Cuándo:** inicio del Acto IV. **Quién:** Maruja Cantera, Tictac, Lucero (muda).
- **Cámara:** PG del Escenario de noche → PICADO a la trampilla → PM de Cantera golpeando: «tac, tac-tac, tac» → baja la escalera, PP del ojo de latón de Tictac que se abre.
- **Guion:** Cantera habla en toques (pulsos de luz sobre la piedra); **Lucero** los entiende y asiente. **Tictac:** *«Llegan tarde. Pero llegan.»*

#### C15 · Seis piedras (50 s)
- **Cuándo:** capítulo 19. **Quién:** Golem de las Ruinas; la Directora y Sordina (como imagen).
- **Cámara:** PG de las ruinas → seis planos de seis murales (cada uno en un marco de piedra flotante, ligera ÓRBITA).
- **Murales (sin palabras):** (1) la Directora dirige y los golems tocan; (2) Sordina baja el telón cada noche y sonríe al silencio; (3) un cartel de «Última Función»; (4) Sordina con las manos en la cabeza; (5) el Calderón baja, los golems se vuelven piedra; (6) un hilo de luz sale corriendo por la puerta.
- **Al terminar:** `murales_vistos`; Maruja y Lucero bajan la cabeza.

#### C16 · «Sigue.» (35 s)
- **Cuándo:** final de El Concierto del Foso. **Quién:** Lucero, Pinta, Cantera, la línea.
- **Cámara:** PM de Lucero → PP de su boca → PP de Pinta zumbando a ritmo → PM de las dos juntas → PICADO hacia el techo de fieltro que se derrite.
- **Guion:** Lucero abre la boca: nada. Pinta zumba. Lucero tararea, primero bajito, luego su voz. **Lucero:** *«Sigue.»* Cantera golpea la roca una sola vez. El fieltro del techo cae como lluvia gris.
- **Al terminar:** `lucero_voz`.

#### C17 · Los veinticinco (40 s)
- **Cuándo:** final del Gran Concertino. **Quién:** los 25 golems, los 6 artesanos, los animales, Concha, Tarabita, Diapasón, Cantera, Barlovento.
- **Cámara:** PG de la plaza → recorrido DOLLY por las 25 teclas, cada golem tocando su tecla → PG de todos juntos y, al fondo, la silueta dorada de la Directora dentro del Calderón.
- **Guion:** suena la **escala de dos octavas**, tecla por tecla. **Compás:** *«¡Pa-pa-RAM!»* **Concha:** *«Ya casi.»*

#### C18 · El Calderón (45 s)
- **Cuándo:** inicio de «La Última Nota». **Quién:** Sordina, Lucero, la línea.
- **Cámara:** PG del interior del Calderón (un teatro de fieltro gris, el telón a medio bajar) → CONTRA de Sordina → PM de Lucero → PP del apagavelas sobre una luz.
- **Guion:** **Sordina:** *«Quédate.»* **Lucero:** *«No.»* Sordina baja el apagavelas sobre la luz… y no la apaga. **Sordina:** *«¿Para qué terminar?»* La línea avanza.

#### C19 · La última nota (60 s)
- **Cuándo:** final de «La Última Nota». **Quién:** todos.
- **Cámara:** PG del teatro → PP de la línea y Lucero en la última nota → cámara que sube y se aleja → silencio → PM de la Directora, que abre los ojos → PM de Sordina.
- **Guion:** la nota suena, **se acaba**. **Cuatro segundos de silencio de verdad.** Madama Batuta despierta y sonríe. **Batuta:** *«Gracias por escuchar hasta el final.»* Sordina, de pie, inclina el cono. **Sordina:** *«…Qué hermoso. Se acabó. Y no duele.»* Se sienta en la primera butaca. Los animales aplauden; los golems, uno a uno.
- **Al terminar:** `final_a`; Bis; el Calderón desaparece del cielo.

#### C20 · Bis (60 s)
- **Cuándo:** tras el Bis. **Quién:** Concha, Batuta, todos, Lucero.
- **Cámara:** PG de la plaza al amanecer → PM de Doña Concha saliendo de la concha por primera vez → PM de Batuta que entrega la batuta en blanco → ÓRBITA de todos mirando al cielo; créditos sobre la plaza, con mariquitas.
- **Guion:** **Concha:** *«Siempre quise ver la función de frente.»* **Batuta:** *«Una canción que termina deja sitio a la siguiente.»* **Batuta (a la línea):** *«No eras la única nota. Eras la que no se quedó quieta.»*
- **Al terminar:** `final_bis`; abre el editor como «Partitura en blanco» y las temporadas.

#### Final B (solo con las 10 Páginas) · «Un compás de silencio» (40 s)
Tras C19: Doña Concha cose el compás que faltaba en el libreto («Si lees esto: termina bien. Con cariño. — B.»). Madama Batuta le tiende **la batuta a Sordina**. Sordina, temblando, **dirige un compás de silencio**: todo el teatro calla *a propósito* (4 s), y después estalla el aplauso. Es la imagen final del juego: **el silencio dirigido es música**.

## 9. Finales

### 9.1 Final A · «La Última Nota» (todos)
**Qué pasa.** El último nivel es **tocar lo que parece imposible: no hacer nada**. Primero el tempo baja (*ritardando*); luego, ocho golpes en los que **no hay que girar** mientras Los Mudos dan señales falsas (*fermata*: el silencio como prueba de oído); al final, **un solo giro** que cae en el último compás. Lucero toca **la nota que faltaba** (la nota 26, sobre el Do agudo). El Calderón se abre.
**Qué se ve.** Cuatro segundos de silencio de verdad; Madama Batuta abre los ojos; Sordina, sin que nadie lo haya vencido, **escucha** y dice: *«…Qué hermoso. Se acabó. Y no duele.»* Se sienta en la primera butaca y se queda. El Calderón desaparece del cielo; la plaza amanece a color completo.
**Qué significa.** Sordina nunca fue «el malo»: tenía miedo a que lo bello se acabe. Se le da lo que necesitaba: *un final que sí puede escuchar.* La victoria no es romper nada, es **terminar bien**.

### 9.2 Final B · «Un compás de silencio» (con las 10 Páginas)
Es el mismo final con **una escena extra** (40 s): Madama Batuta le da la batuta a Sordina y él **dirige un compás de silencio**. La sala calla a propósito, y ese silencio es el aplauso más grande del juego. **Se gana:** el diseño **Sordina**, el modo **Descanso**, el título **Guardián del Silencio**, la **Cámara del Eco** y la escena en el Libreto.

### 9.3 Qué queda en el mundo después
- La plaza, a color y sonando; los 25 golems **de pie en sus teclas**, cada uno con su gesto; los 6 artesanos y los animales de público en el Escenario.
- Doña Concha **fuera de su concha**; Barlovento, en el Mirador; Tarabita, con la cabina llena de pasajeros; la Capitana, en el muelle; Cantera, en el Foso (que pasa a ser **la sala de juegos y del eco**).
- **Sordina**, en la primera butaca del Escenario: se le puede hablar (una línea nueva cada día, siempre muy corta y muy suave).

## 10. Después de la historia (post-juego)

1. **El Bis y la Partitura en Blanco.** La Directora entrega la **Batuta en blanco**: el editor de niveles se presenta como *la partitura en blanco*. Los niveles creados por jugadores se convierten en **«Funciones»** que se pueden llevar al Escenario. Es el puente natural con el editor ya abierto a todos.
2. **Maestría.** Las coronas y diamantes de cada capítulo dan **sellos y estelas** (sección 7.6). Los 25 sellos dorados dan «Teclado dorado».
3. **La Función de la Semana.** Cada semana, un Concertino (o un tramo de nivel) con un **modificador**: Espejo, velocidad +10 %, sin guía, o Dúo. Reutiliza el ranking semanal (`OrderedDataStore` con `Semana_AAAA_SS`).
4. **El Pedido de Doña Concha.** El desafío diario ya existente (`Daily.luau`) se viste de «pedido»: *«Hoy me falta una página: ¿puedes subir la Torre / ganar a Tictac / pescar algo?»*. Sin cambiar la economía.
5. **Cámara del Eco** (Final B): sala silenciosa para ver las escenas y los murales otra vez.

## 11. Temporadas y ganchos de actualización

Cada temporada es **una historia corta** (≈ 3 meses, un capítulo nuevo cada semana, como las temporadas de Sky) que se queda para siempre en el Libreto. Siempre **gratis para jugar**; lo cosmético, por logro; si se quiere un pase, que solo traiga *versiones alternativas* de los cosméticos.

| Temporada | Idea | Qué trae |
|---|---|---|
| **1 · «Los Oficios»** | Cada Artesano tiene su tecla secreta. | 6 mini-capítulos (uno por Maese/Doña) con su minijuego como jefe. Cada uno cuenta su noche del Calderón. |
| **2 · «La Gira de Madama»** | La Directora quiere llevar la nueva Canción a otros lugares. | 5 biomas **nuevos** fuera de los 25 (Ciudad de Papel, Lago de Espejos, Taller de Relojes, Mercado de Ecos, Faro Sumergido), con 5 golems nuevos y un Concertino. |
| **3 · «El Telón de Sordina»** | Qué hacía Sordina cuando no apagaba luces. | Niveles de su infancia en el teatro; la historia de Concha y Sor. Un modo **Descanso** más rico. |
| **4 · «Cartelera de la Comunidad»** | El Gran Teatro abre sus puertas a los creadores. | Los mejores niveles del editor suben al Escenario por votos; cada semana, una **Función de la Comunidad** con su cartel. |
| **5 · «La Orquesta de Animales»** | Los 62 animales aprenden instrumentos. | El minijuego de la Orquesta se vuelve campaña; un animal secreto nuevo por semana. |

**Ganchos ya plantados en la historia:** la **nota 26** (¿qué más suena después del Do agudo?), el **cartel de la «Función de Despedida»** (¿qué se iba a tocar después?), **el mural 7** que Barlovento menciona y nadie ha visto, y el **Faro de los Vientos**, que sigue encendido.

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

## 14. Apéndice

### 14.1 Glosario
**Calderón** (fermata): signo musical que manda *sostener* una nota. · **Concertino:** remix de los cinco niveles de un acto. · **Gran Teclado:** las 25 teclas (golems) de la plaza. · **Foso:** zona subterránea (orquesta del teatro / Galería de juegos). · **Hilo:** la línea del jugador (y su diseño por acto). · **Libreto:** el panel donde se ven las Páginas y las escenas. · **Mudos:** los muñecos de fieltro de Sordina. · **Páginas de la Partitura:** las 10 piezas secretas del lore. · **Pinta:** la mariquita compañera de Lucero. · **Sellos:** lacre rojo/verde/dorado de cada capítulo.

### 14.2 Nombres que se usan (para no repetir al crear contenido)
**Guardianes (25):** Compás, Primavera, Girasoles, Cerezo, Bambú, Selva, Sabana, Desierto, Oasis, Cañón, Playa, Arrecife, Manglar, Otoño, Luciérnagas, Pantano, Hongos, Cristal, Ruinas, Volcán, Tormenta, Invierno, Glaciar, Aurora, Montaña.
**Artesanos (6):** Maese Péndulo, Tío Molinete, Doña Badajo, Don Agujas, Maese Fuelle, Tío Crisol.
**Personajes de minijuegos (12):** Celestina Redobles, Don Garzón Altavoz, Pita Cuentasaltos, Tito Cordel, Paco Bocina, Tomasa Remaches, Remigio Pajares, Lula Clavijas, Adelina Repiques, Gaspar Cigüeño (y el autómata **Tictac**).
**Nuevos de la historia:** Don Sordina, Los Mudos (Raso, Plomo, Polilla), Doña Concha, Doña Tarabita, Capitana Diapasón, Maruja Cantera, Aníbal Barlovento, Madama Batuta; Lucero (la novia) y su mariquita Pinta.
**Lugares nuevos:** Gran Teatro del Compás, Gran Teclado, Escenario (restaurado), Muelle de la Capitana (*La Corchea*), Mirador del Calderón, Faro de los Vientos, el Foso, Cámara del Eco, el Libreto.

### 14.3 Fuentes de la investigación
- Dancing Line, narración ambiental sin diálogos: [NoobFeed](https://www.noobfeed.com/reviews/dancing-line-review); estructura emocional de cada nivel y retroalimentación visual de los aciertos: [Zhihu](https://www.zhihu.com/en/answer/297100690).
- Sky: narración por murales, espíritus y temporadas: [Game Developer](https://www.gamedeveloper.com/design/crafting-the-mobile-friendly-atmospheric-storytelling-of-i-sky-children-of-the-light-i-), [Nintendo Life](https://www.nintendolife.com/news/2021/07/feature_thatgamecompany_on_sky_children_of_the_light_and_seeking_humanitys_brighter_side).
- Patapon: llamada y respuesta, órdenes que se recuerdan por el sonido: [PlayStation Blog](https://blog.playstation.com/archive/2017/08/01/the-complete-story-behind-rhythm-action-classic-patapon-as-told-by-the-games-creators).
- Rhythm Heaven: desbloqueo por rango y remix cada cinco niveles: [Wiki](https://rhythmheaven.fandom.com/wiki/Rhythm_Game), [Kotaku](https://kotaku.com/rhythm-heaven-s-remix-stages-are-genius-1712462339).
- Alto's Odyssey: el entorno como protagonista y paisajes que sugieren una historia mayor: [Game Developer](https://www.gamedeveloper.com/business/road-to-the-igf-team-alto-s-i-alto-s-odyssey-i-).
- Del propio proyecto: `PLAN_GOLEMS.md`, `PLAN_PERSONAJE.md` (novia), `PLAN_DOMO.md`, `ESCANEO_NIVEL1.md`, `PROPUESTA_MINIJUEGOS.md`, `ENCARGO_CLAUDE.md` (juegos de mesa) y el código en `dancing-line/src` (`Lobby.luau`, `Minigames.luau`, `Achievements.luau`, `Titles.luau`, `Levels/*`).

### 14.4 Originalidad
Todos los nombres, formas, frases y motivos de esta historia son propios. De las referencias solo se toma **cómo se hace** (estructura, ritmo de desbloqueo, narración ambiental), nunca personajes, mundos, melodías ni diálogos de otros juegos. Las canciones de cada capítulo **no existen aún**: se describe su ánimo y su bpm; el audio lo elige o compone Juan.

### 14.5 Limitaciones honestas
- No he probado nada dentro de Roblox Studio. `StoryData.lua` sí se probó con Luau (pasa sus pruebas).
- El código de Juan que tengo en disco es una copia antigua: **no incluye** la zona subterránea construida, ni el modo Espejo, ni el Dúo de pareja. Por eso están marcados **[CONFIRMAR CON CLAUDE]**.
- Los nombres de los cosméticos (estelas, hilos) y los títulos son **propuestas**; hay que dibujarlos con el sistema de `LineSkins`.
- Los cálculos de recompensa en notas son una propuesta que Claude debe ajustar a la economía real.

