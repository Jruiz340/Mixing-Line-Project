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
