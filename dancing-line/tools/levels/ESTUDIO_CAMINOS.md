# Estudio de caminos (la "tesis")

**Qué es esto.** El dueño (05/11/2026, después de La Fragua):
"nosotros no hemos innovado y siempre el camino de la línea es lo mismo de
siempre". Pidió estudiar a fondo el juego original y sacar: los tipos de
camino y cómo armarlos, un tutorial paso a paso para mí mismo (sin
saturar, sin choques de objetos, sin texturas rotas), cómo usar cada tipo
según la dificultad, triggers y animaciones, decoración de fondos y
ambientes, color a nivel profesional, temáticas, y caminos secretos u
opcionales más difíciles con diamantes.

**De dónde sale.** Todo el archivo de Grok (`Informes de GROK/`, ~800
imágenes):
- 25 hojas de fotogramas: 9 fotogramas por nivel, del 25, 50 y 75 % de
  cada video.
- 15 hojas de la wiki: capturas e iconos.
- 3 hojas de marcadores de %.
- 7 hojas de miniaturas de nivel.
- Las 65 fichas del informe: los gimmicks, las trampas y las gemas de cada
  nivel.

Las notas sueltas, hoja por hoja, se resumen en el anexo A.

**Cómo usarlo.** Antes de diseñar un nivel nuevo, o una sección nueva,
léete por lo menos:
- §2, el vocabulario;
- §3, el catálogo, para elegir los tipos de camino;
- §4, las reglas para que no haya fallos;
- §12, el tutorial.

Lo que el kit aún no tiene está apuntado en §13, la hoja de ruta. **Nunca
copiar niveles del original**: de aquí salen principios y formas, no
trazados, nombres, música ni arte.

---

## 1. Lo que enseñan las 800 imágenes, en una página

1. **El camino del original casi nunca es "una tira sobre el suelo".** Es
   una COSA del mundo con su propia identidad. Puede ser:
   - el lomo de una muralla, una rama, una cinta transportadora;
   - las teclas de un piano, unas vías de tren, una alfombra sobre el agua;
   - piedras para cruzar un río, una cornisa en un cañón;
   - la azotea de un edificio, un canal de riego.

   El jugador entiende dónde puede pisar porque reconoce el objeto, no
   porque haya una franja pintada.
2. **Cada nivel cambia de tipo de camino 3 a 6 veces**, y casi siempre con
   la música. Por ejemplo: calle → tejado → muelle → tablas sueltas sobre
   el mar. El cambio de tipo es lo que hace que un tramo se sienta nuevo,
   más que el cambio de color.
3. **La dificultad no la ponen los adornos, la pone el camino.** Las
   palancas son:
   - el ancho;
   - lo pronto que se ve (información tardía);
   - la densidad de toques;
   - el contratiempo;
   - lo que tapa;
   - los caminos falsos.

   Se ve en la tabla de §5.
4. **El fondo es un solo color con siluetas.** Cielo, niebla y fondo son
   del mismo tono. El suelo es un tono hermano. La línea es el único acento
   fuerte y siempre contrasta (casi siempre de tono complementario).
5. **Hay rutas opcionales y secretas** en muchos niveles:
   - desvíos con gemas más estrechos o fuera de ritmo;
   - atajos;
   - dos finales;
   - gemas que se mueven;
   - gemas que se ganan tocando a un objeto en el momento justo.

   Se recompensa a quien mira y escucha, nunca a quien adivina.
6. **Los % y las coronas forman parte del mundo.** Van pintados en una
   pared, en la arena, en un tejado o en el fondo de una piscina. Nunca
   flotan como un letrero aparte.
7. **Cada nivel cabe en una maqueta.** Las miniaturas son dioramas con UN
   objeto héroe (una catedral, una noria, un barco, una torre de reloj) y
   el camino del nivel serpenteando detrás. Si un nivel no se puede
   resumir en una maqueta con su objeto héroe, le falta identidad.

---

## 2. Vocabulario: la anatomía de un camino

Todo camino, del tipo que sea, se describe con seis cosas. Al diseñar una
sección, rellenar las seis.

| Parte | Pregunta | Ejemplos |
|---|---|---|
| **Soporte** | ¿Sobre qué está? | Meseta maciza, pilares, vacío, agua, nada (flota) |
| **Superficie** | ¿Qué pisa la línea? | Pasto, losas, tablas, piedra, teclas, luz, alfombra |
| **Borde** | ¿Cómo se ve dónde acaba? | Acantilado, bordillo de piedras, barandilla, cuneta, nada |
| **Entorno inmediato** | ¿Qué hay a menos de 10 studs? | Trigo, faroles, llamas, agua, otras líneas |
| **Llegada** | ¿Cómo aparece? | Ya está, sube de abajo, sale del agua, se arma en el aire, se dibuja |
| **Salida** | ¿Qué le pasa cuando la línea se va? | Se queda, se desmorona, se hunde, se apaga |

Y tres preguntas que el jugador se hace sin saberlo. Si una de ellas no
tiene respuesta clara, la sección es injusta.

1. **¿Dónde puedo pisar?** La superficie tiene que leerse distinta del
   vacío o de lo que mata.
2. **¿Dónde giro?** Las esquinas tienen que verse antes de llegar, con al
   menos ~1 golpe de antelación. Pueden ser más tardías solo si la música
   lo anuncia.
3. **¿Qué me mata?** El agua, el vacío y lo sólido tienen que verse como
   tales: agua azul, vacío del color del cielo, paredes con cara oscura.

### Las cifras de nuestro juego (para hacer cuentas)

- **Grosor de la línea:** `Config.lineWidth` 2,8.
- **Ancho del camino crema:** `spec.width`, 8 de normal. **Lo que se pisa
  de verdad es la meseta**, `mesa.width` (de 8 a 20).
- **Paso del juez:** `Run.STEP` = 1/120 s.
- **Desniveles:** `Run.REACH` 1,5 es lo que el juez da por "estar
  apoyado". Pero **andando, la línea nunca cambia de altura**: solo lo
  hace al aterrizar de una caída o de un salto (comprobado, ver E2). Un
  sólido a menos de 1,5 de los pies (por debajo o por encima) cuenta como
  choque, por eso el césped mide 1,8.
- **Gravedad:** `Run.GRAVITY` 45.
- **Velocidad:** nunca menos de 28 studs/s (`L.MIN_SPEED`); lo normal, de
  28 a 32.
- **Ventana de un toque:** es lo que se puede adelantar o atrasar sin
  caerse. Sale de la mitad del ancho que se pisa entre la velocidad:

  | Ancho que se pisa | a 28 studs/s | a 32 | a 40 |
  |---|---|---|---|
  | 5 (muy estrecho) | ±0,09 s | ±0,08 | ±0,06 |
  | 8 (el camino) | ±0,14 | ±0,125 | ±0,10 |
  | 12 (meseta media) | ±0,21 | ±0,19 | ±0,15 |
  | 20 (meseta ancha) | ±0,36 | ±0,31 | ±0,25 |

  Regla: **por debajo de ±0,08 s es "frame perfect"**, y eso no se hace
  nunca. El kit comprueba ±0,1 s y 8 jugadores con error al azar.
  Con un error se queda descentrado todo el tramo siguiente: los errores
  SE SUMAN si el jugador no corrige mirando.
- **Salto:** el vuelo dura `2·√(2·rise/45)`. Con rise 3,2 son 0,75 s
  (~23 studs a 30); con rise 4, 0,84 s (~25 studs). Ningún toque puede caer
  dentro del vuelo, con 0,12 s de margen.
- **Caída de una terraza (drop 10):** son 0,67 s en el aire (~20 studs de
  avance). El kit no deja ningún toque desde 0,6 golpes antes hasta 1,6
  golpes después.

---

## 3. El catálogo: 9 familias, 44 tipos de camino

Cada tipo lleva:
- *Visto en*: dónde aparece en el original. Es solo para recordarlo, no
  para copiarlo.
- *Lectura*: por qué el jugador entiende dónde pisar.
- *Dificultad*: de ★ a ★★★★★, la que pone el tipo por sí solo.
- *Receta*: cómo se arma con NUESTRO kit. Dice si ya existe o si hay que
  hacerlo (§13).
- *Cuidado*: lo que lo rompe.

Medidas en studs. "Floor" y "Solid" son los atributos que lee el juez
(`Stage.judge`).

### Familia A — El suelo es el camino (terreno)

**A1. Meseta-cinta (la base del género).**
- *Visto en*: tutorial, Spring, Plains (el icono es un bloque grueso en L).
- *Lectura*: un bloque macizo con su cara de arriba clara y el acantilado
  oscuro.
- *Dificultad*: ★ (ancha) a ★★★ (estrecha).
- *Receta*: `L.mesas()` con `route.style = "path"`; el ancho, en
  `mesa.width`. **Ya existe.**
- *Cuidado*: que no sea lo ÚNICO del nivel. Es el "de siempre" del que se
  quejó el dueño.

**A2. Franja de pasto o de tierra sin borde.**
- *Visto en*: Spring y Football (el camino es un césped más claro sobre el
  césped).
- *Lectura*: solo cambia el tono. Es peligroso porque fuera de la franja
  TAMBIÉN se pisa.
- *Dificultad*: ★.
- *Receta*: una meseta ancha (20 o más) y encima la franja crema 0,3 más
  alta. Sirve para respirar entre tramos difíciles.
- *Cuidado*: no hay castigo por salirse, así que el ritmo es lo único que
  guía. Úsalo poco y solo en tramos de calma.

**A3. Sendero con bordillo.**
- *Visto en*: Earth (cantos rodados en fila), Spring Lullaby (dos cunetas y
  la franja del medio).
- *Lectura*: el borde marca el carril; da sensación de camino de verdad.
- *Dificultad*: ★★.
- *Receta*: meseta + camino + a cada lado, cada 3 o 4 studs, una piedra
  baja (`P.facetRock`, de 0,6 a 1,2 de alto) a `HALF + 0,6` del centro.
  Las piedras son **decorado, sin Solid** (el juez no las ve). Tienen que
  ser más bajas que la línea para que no tapen.
- *Cuidado*:
  - si el bordillo es Solid y la meseta es más ancha, el que se pasa choca;
    está bien, pero que se vea venir;
  - nunca pongas piedras dentro de la caja de una esquina: a menos de
    HALF + 2 del vértice;
  - no hacer el bordillo continuo de piezas que se solapan: z-fighting en
    las caras de arriba.

**A4. Surco, acequia o canal hundido.**
- *Visto en*: Winter (canal gris-azul hundido entre bloques de nieve),
  Indian Journey (acequia de madera).
- *Lectura*: el camino va MÁS BAJO que su entorno; las paredes son el
  borde.
- *Dificultad*: ★★★. Salirse es chocar contra la pared, no caer.
- *Receta*: es al revés que la meseta. El suelo del camino va al nivel 0 y,
  a cada lado, desde HALF hasta HALF + 6, un bloque Solid que sube 2 o 3
  por encima, con su cara de arriba Floor. Las esquinas del surco tienen
  que quedar abiertas en el lado de fuera del giro, o la línea choca al
  girar tarde. **YA EXISTE (05/11/2026): `route.style = "trench"`**: muros
  de grosor `rs.wall` (2) sobre una meseta de ancho WIDTH + 2·muro o más;
  el del lado de la cámara, de `rs.lowWall` (1,2), y el lejano, de
  `rs.wallHeight` (2,6). En la esquina, el muro de enfrente cierra y los
  rincones no se solapan.
- *Cuidado*:
  - la pared tapa la línea si la cámara está baja; con nuestra cámara
    empinada (offset ~ -17, 34, -17) no pasa con paredes de 3 o menos;
  - la pared del lado de la cámara, mejor más baja (1,5) o de cristal
    (`tr` 0,5).

**A5. Calle, acera o plaza.**
- *Visto en*: Christmas Eve, Despacito, West, Earth (empedrado con farolas
  y bancos).
- *Lectura*: la calle es ancha y las fachadas son las paredes.
- *Dificultad*: ★★.
- *Receta*: una meseta ancha de tono piedra y, en el borde del lado
  contrario a la cámara, fachadas (`Decor` casas) como Solid altos.
  Delante, farolas cada 12 a 16 studs (decorado). La "línea de puntos" de
  la calle del oeste es un buen guía: losetas pequeñas a 0,05 sobre el
  camino. **Hay que hacer la fachada como pieza de catálogo.**
- *Cuidado*:
  - fachadas solo en el lado lejano (la cámara mira de -X -Z);
  - en el lado cercano, nada más alto que 2.

**A6. Pista de carreras o carretera.**
- *Visto en*: Racing (chevrones, pianos rojiblancos), Spring Lullaby (vías
  de tren).
- *Lectura*: las rayas y las traviesas dicen la dirección y el ritmo, con
  una traviesa por golpe.
- *Dificultad*: ★★.
- *Receta*:
  - pianos: losetas alternas blanco/coral de 1 × 2 en los dos bordes, 0,05
    sobre la superficie;
  - vías: traviesas de 1 × 0,2 × (WIDTH + 2) cada `SPB / 2` studs (dos por
    golpe), más dos raíles finos de 0,3.

  **YA EXISTEN (05/11/2026): `route.style = "rails"` y `"racing"`.** Vías:
  traviesas de 1,5 donde la línea pasa en cada medio golpe, y una placa
  en cada esquina. Pista: pianos de 2 en los dos bordes y en los de fuera
  de la esquina.
- *Cuidado*: las traviesas, con el MISMO espaciado que el golpe, hacen de
  metrónomo visual (lo que el informe llama "cubos que emergen al ritmo").
  Es una ayuda de verdad; no romperla con espaciados al azar.

### Familia B — Estructuras elevadas (el camino ES la estructura)

**B1. Espina de pilares.**
- *Visto en*: Colorful Dream of Sky (el lomo de pilares altos y finos),
  Faded (columnas lila en el vacío), Space.
- *Lectura*: no hay nada a los lados, solo el vacío del color del cielo.
- *Dificultad*: ★★★★. Es el camino más castigador: sin margen.
- *Receta*: es `L.mesas` con `mesa.width = WIDTH` (8) y un SINK hondo
  (100). Para que se lea como "pilares", lo visible se parte en piezas de
  8 de largo con una rendija de 0,4 a 0,6 entre ellas. **El suelo del juez
  va CONTINUO**: un Floor invisible de todo el tramo, y los pilares
  visibles son su decorado (su cuerpo, Solid, empieza 1,8 por debajo,
  como siempre). **YA EXISTE (05/11/2026): `mesa.style = "pillars"`**, con
  `route.style = "none"`: pilares de `mesa.pillar` (8), rendijas de
  `mesa.gap` (0,8) y cuerpos de dos tonos.
- *Cuidado*: lo probé con `Run` (05/11/2026). Con rendijas DE VERDAD de
  0,4, la línea no se cae (la caída de un paso es diminuta), pero cada
  rendija cuenta como un despegue y un aterrizaje: 9 aterrizajes en 11
  pilares, y en el juego cada uno levanta el polvo de aterrizar. Por eso,
  Floor continuo.

**B2. Lo alto de una muralla (almenada o no).**
- *Visto en*: Chinese Garden (tipo Gran Muralla, crema con la línea roja),
  Cathedral (el final, por las murallas almenadas), Legend of Assassin.
- *Lectura*: las almenas del borde marcan el carril y la muralla baja hasta
  el suelo de abajo.
- *Dificultad*: ★★★.
- *Receta*:
  - la meseta, de tono piedra, con `mesa.width` igual a WIDTH + 2;
  - almenas: bloques de 1,2 × 1,6 × 1,2 cada 3 studs, en el borde lejano
    (decorado) y, en el borde cercano, solo un murete de 0,5;
  - torreones en las esquinas: un bloque de 12 × 12 que sube 4, **fuera**
    de la caja de la esquina;
  - la cara de la muralla con hiladas: tiras de 0,1 más oscuras cada 2 de
    alto, separadas de la cara 0,05.
- *Cuidado*: las almenas en las esquinas tapan el giro. Se quitan en la
  salida de la esquina.
- **YA EXISTE (05/11/2026): `mesa.style = "wall"`**: almenas Solid de
  1,3 × 1,8 cada 2,6 en el lado lejano y un parapeto de 0,5 en el de la
  cámara. La meseta, de ancho del camino + 2,6 o más. Junto a un desvío
  no se ponen.

**B3. Acueducto o canal elevado.**
- *Visto en*: Legend of Assassin, Exodus (el muro del canal al lado del
  agua).
- *Lectura*: arcos debajo, agua al lado.
- *Dificultad*: ★★★.
- *Receta*: una meseta estrecha y, debajo, arcos (`P.arch`) cada 16 studs
  en la cara que ve la cámara. Una lámina de agua (`tr` 0,3, tono del
  cielo con más azul) al lado del camino, a -0,4: se ve, pero es Floor no,
  Solid no; el que se cae, cae.
- *Cuidado*: el agua NO puede ser Floor (si no, se pisa), y tampoco una
  pieza que el juez lea como sólida dentro del camino.

**B4. Pasarela entre torres.**
- *Visto en*: Hollowness (lo alto de una pasarela estrecha entre torres
  lila), Faded (azoteas con borde de neón).
- *Lectura*: tramos rectos de pasarela fina y, en cada giro, una torre.
- *Dificultad*: ★★★★.
- *Receta*:
  - en cada esquina, una torre de 14 × 14 desde el fondo (Floor arriba y
    Solid el cuerpo);
  - entre torres, la pasarela: una pieza de WIDTH × 0,8 sin cuerpo
    (Floor), como las tablas de `planks`, con dos barandillas finas
    (decorado).

  **YA EXISTE (05/11/2026): `route.style = "walkway"`**: tablas
  (WoodPlanks) con postes y barandilla, y una torre de piedra (Floor
  arriba, 0,1 más baja que las tablas, y el cuerpo Solid hasta
  `rs.towerDepth`) en cada esquina.
- *Cuidado*: la torre de una esquina no puede tapar la pasarela siguiente
  (comprobar con `L.viewClear`). Torres de 8 o menos sobre el camino.

**B5. Azoteas.**
- *Visto en*: Despacito, Faded, Storm Blues, Christmas Party (un tejado
  nevado).
- *Lectura*: cada edificio es una isla; los saltos van de una azotea a
  otra.
- *Dificultad*: ★★★ a ★★★★.
- *Receta*: es el lugar natural de los SALTOS (`spec.jumps`): cada azotea
  es una meseta corta, y entre azoteas hay un hueco de 12 a 20 con un
  impulso antes. Los edificios bajan hasta el fondo con ventanas: losetas
  de 0,05 de grosor sobre la cara, del color del cielo mezclado con
  amarillo para la noche.
- *Cuidado*: las ventanas, siempre separadas de la cara (0,05) y nunca dos
  en el mismo plano solapadas.

**B6. Cornisa en un acantilado.**
- *Visto en*: Savanna (el camino corre por la cara de un cañón dorado),
  Mountains (puentes entre peñas).
- *Lectura*: pared alta en un lado y vacío en el otro.
- *Dificultad*: ★★★.
- *Receta*: meseta estrecha (8 o 10) y, en el lado LEJANO, una pared de
  roca que sube 20 o 30 (Solid, facetada con `P.facetRock` grandes). En el
  lado cercano, vacío. Es de las mejores para la sensación de altura.
- *Cuidado*: la pared solo en el lado lejano de la cámara. En las esquinas
  donde la cornisa cambia de lado, la pared pasa a ser un saliente que hay
  que rodear (una herradura, `uturns`).

**B7. Una rama de árbol.**
- *Visto en*: The Alley (¡el camino va por una rama!), Plains (una rama que
  crece como camino).
- *Lectura*: corteza marrón, hojas en la punta, el tronco al fondo.
- *Dificultad*: ★★★.
- *Receta*:
  - tramos de "tablas" sin cuerpo, de color corteza, con ancho 6;
  - en cada esquina, un nudo (una esfera aplastada de 9);
  - debajo, ramas secundarias que bajan (cuñas giradas, decorado);
  - el tronco, a 40 o 60 del camino.
  - que **la rama crezca** delante (`Anim = "grow"` por Area): es el
    "camino que crece" del original.
- *Cuidado*: con ancho 6 la ventana baja a ±0,1 s a 30. Tiene que ser un
  tramo corto (de 4 a 8 toques).

**B8. El pedestal aislado.**
- *Visto en*: The End (un bloque alto suelto en el vacío con el %).
- *Lectura*: una isla pequeña, un respiro, un momento.
- *Dificultad*: ★.
- *Receta*: una meseta corta de 16 × 16 al final de un tramo, con el %
  pintado (`L.paintTop`) o con una corona. Es perfecto para poner las
  coronas.

### Familia C — Pasos sueltos (el camino está roto en piezas)

**C1. Losas sueltas en el suelo.**
- *Visto en*: Faded Original (baldosas grises separadas), Desert (baldosas
  amarillas), Secrets of the Night (losas rosas en diagonal), Wandering
  (losas blancas).
- *Lectura*: cada losa es un paso; el ritmo se ve.
- *Dificultad*: ★★ si hay suelo debajo; ★★★★ si debajo hay vacío.
- *Receta*, en dos variantes:
  - **sobre el suelo** (solo visual): losas de 6 × 0,3 × 6, separadas 1 o
    2, a +0,05 sobre la meseta, con colores alternos. El juez no las
    necesita;
  - **sobre el vacío**: el Floor del juez, continuo e invisible por el
    centro del camino (ancho WIDTH), y las losas visibles, sin cuerpo y de
    grosor 1, con sus rendijas. Lo que se pisa es la franja continua, así
    que no hay polvo en cada rendija (ver B1). Si se quiere que una rendija
    MATE, que sea de 3 o más y con su caída de verdad.

  **YA EXISTE (05/11/2026): `route.style = "stones"`**: losas de
  `rs.pitch` (medio golpe) con rendijas de `rs.gap` (1) y su raíz debajo;
  lo que se pisa es la franja invisible.
- *Cuidado*:
  - losas giradas 45° (como en Secrets of the Night) se ven preciosas,
    pero el juez lee cajas alineadas a los ejes: si una losa va girada, su
    Floor es una caja alineada invisible y la losa girada es solo
    decorado;
  - **ninguna losa decorativa encima de otra en el mismo plano**: las
    alternas se ponen todas a la misma altura y sin tocarse.

**C2. Pasaderas en un río.**
- *Visto en*: Memory, Ugly Duckling (piedras y troncos que cruzan el agua).
- *Lectura*: el agua mata y las piedras salvan.
- *Dificultad*: ★★★.
- *Receta*:
  - el agua, una lámina `tr` 0,25 a -0,5 bajo el camino, a todo lo ancho;
  - las piedras: Floor de 7 × 7 de forma redondeada (una caja alineada
    invisible + un cilindro o una roca facetada visible, más pequeña que la
    caja por 0,5), separadas lo que dure un paso de golpe;
  - troncos atravesados como pasaderas largas.
- *Cuidado*: si la piedra visible es MÁS GRANDE que el Floor, el jugador
  muere pisando algo que ve. **Lo visible, siempre igual o más pequeño que
  lo que se pisa.**

**C3. Témpanos, placas de hielo o tablas que flotan.**
- *Visto en*: Journey (placas de hielo sobre agua oscura), Beach Dance
  (tablas blancas sueltas en el mar de noche, con farolillos), Senda de
  Escarcha (nuestros icebergs).
- *Lectura*: piezas grandes de borde irregular que se mecen.
- *Dificultad*: ★★★.
- *Receta*: islas Floor de 10 a 14 con la forma irregular por encima
  (piezas visibles más pequeñas que la caja). Se mecen con `bob` de
  amplitud 0,2 **solo en lo visible**: el Floor del juez no se mueve.
- *Cuidado*: ver §4.3. Una pieza que se mueve y que el juez trata como
  quieta tiene que estar **en su sitio de reposo cuando la línea pasa**.

**C4. Islas flotantes.**
- *Visto en*: Dream of Sky (islas pastel en el cielo), Storm (islas tras la
  2ª corona), Third Anniversary.
- *Lectura*: trozos de mundo con su base invertida (una pirámide hacia
  abajo).
- *Dificultad*: ★★★ (con saltos o caídas entre islas).
- *Receta*: una meseta corta con el cuerpo en **pirámide invertida** (en
  lugar del acantilado recto: 3 o 4 bloques cada vez más pequeños hacia
  abajo, Solid) y nubes de cubos debajo. Entre islas, saltos o caídas.
  **YA EXISTE (05/11/2026): `mesa.style = "island"`** (`mesa.tiers` 3 de
  `mesa.tierHeight` 5).
- *Cuidado*: las pirámides invertidas de islas vecinas no pueden cruzarse
  (comprobar las cajas; si se cruzan, la de atrás un poco más abajo).

**C5. Hexágonos o baldosas con huecos.**
- *Visto en*: Taurus (hexágonos de neón), Earth Color Remix (suelo de
  hexágonos), Storm (baldosas con agujeros cuadrados negros).
- *Lectura*: un mosaico en el que faltan piezas.
- *Dificultad*: ★★★★ si los huecos son de verdad.
- *Receta*: el Floor, en cajas alineadas (las que hay). Lo visible son
  prismas hexagonales (Cylinder de 6 caras no hay: 3 bloques girados 60°,
  o un MeshPart si llega a haberlo) **más pequeños** que su caja. Los
  huecos se ven negros (cara de abajo oscura) o del color del cielo.
- *Cuidado*: z-fighting entre los 3 bloques girados de un hexágono:
  hacerlos de alturas 0,30, 0,31 y 0,32.

### Familia D — Puentes, muelles y alfombras (sobre el agua o el vacío)

**D1. Puente de tablas.**
- *Visto en*: Chinese Garden, Samurai, Zen Garden.
- *Lectura*: tablas alternas y postes con cuerda.
- *Dificultad*: ★★.
- *Receta*: `spec.bridges = { { b0, b1 } }` → `planks` + postes. **Ya
  existe.**
- *Cuidado*: los postes van a HALF + 0,3. Con la meseta más ancha que el
  camino, el puente tiene que ser tan ancho como la meseta o el jugador
  cae en la juntura.

**D2. Puente que se desmorona.**
- *Visto en*: The Autumn ("puente trampa" tras el 20 %), Ruta de Ámbar
  (nuestro).
- *Lectura*: las tablas caen detrás de la línea y no hay vuelta.
- *Dificultad*: ★★ (solo emoción).
- *Receta*: `bridge.crumble = true` o `sec.crumble`. **Ya existe.**

**D3. Puente colgante de cuerda.**
- *Visto en*: Mountains (puentes de madera colgados entre peñas), Forgotten
  Haven (puentes de cuerda con faroles).
- *Lectura*: la catenaria: el puente baja en el centro.
- *Dificultad*: ★★★.
- *Receta*: el Floor del juez es una sola caja plana a la altura del
  borde, y la línea va siempre a esa altura. Lo visible: las tablas bajan
  muy poco en el centro (como mucho 0,4) y lo que cuelga de verdad son
  las CUERDAS: cilindros finos a cada lado, desde un poste alto (4) en
  cada punta hasta 1 por encima de las tablas en el centro. La curva se
  lee en las cuerdas, no en el suelo.
- *Cuidado*: si las tablas bajan más de 0,4, la línea "flota" sobre ellas
  y se nota (`Run` no la baja: andando se queda a su altura).

**D4. Puente cubierto o pórtico.**
- *Visto en*: Samurai HD (el pórtico rojo sobre el agua).
- *Lectura*: un techo que pasa por encima a ritmo.
- *Dificultad*: ★★.
- *Receta*: tablas + pórticos cada 8 studs: dos postes rojos y una viga a
  6 de alto. **La viga no puede tapar el camino a la cámara**: con la
  cámara empinada, una viga a 6 o más tapa unos 2 studs del camino detrás;
  hacerla fina (0,6) y que no esté en las esquinas.
- *Cuidado*: los postes, decorado sin Solid, o Solid solo si están fuera
  de la meseta.

**D5. Muelle.**
- *Visto en*: Valentines (muelle de tablas con postes sobre nubes), Beach
  Dance.
- *Lectura*: una tarima larga y recta y luego un giro.
- *Dificultad*: ★.
- *Receta*: `planks` sobre el lago (perfil `lake`). **Ya existe** (Primera
  Luz).

**D6. Alfombra sobre el agua.**
- *Visto en*: Spring Festival (alfombra roja sobre el agua entre faroles
  flotantes hasta un portón).
- *Lectura*: una cinta de tela fina, ceremonial, que acaba en un momento.
- *Dificultad*: ★★.
- *Receta*: `planks` de grosor 0,2, color tela y material Fabric, con
  farolillos que flotan a los lados (`bob`). Al final, la puerta o el
  momento de la sección. Ideal para el TRAMO FINAL antes del túnel.
- *Cuidado*: Fabric se ve sucio de cerca. Usarlo solo en tela, nunca en
  césped (memoria de estilo: liso).

### Familia E — Verticales (subir, bajar, girar alrededor)

**E1. Terrazas que bajan (caídas).**
- *Visto en*: Mountains (terrazas de nieve), Primera Luz y La Fragua (las
  nuestras).
- *Lectura*: el camino se acaba y abajo hay otra meseta.
- *Dificultad*: ★★.
- *Receta*: `spec.falls`. **Ya existe.**
- *Cuidado*: sin uturns (el kit lo prohíbe) y lejos de toques (el kit lo
  comprueba).

**E2. Escalera que sube.**
- *Visto en*: Basketball (bloques naranja que suben en escalones), Winter
  House (escalera rosa entre bloques de hielo), Loong (cubos blancos en
  zigzag hacia arriba).
- *Lectura*: escalones que suben de uno en uno.
- *Dificultad*: ★★.
- *Receta*: **hoy la línea NO sube escalones andando.** Lo probé con
  `Run` (05/11/2026): tres escalones de 1,2 con su césped de 1,8 y la
  línea choca contra el primero. `Run` solo cambia la altura al aterrizar
  de una caída; andando, se queda a la suya, aunque el suelo de delante
  esté dentro de REACH. Hay dos maneras:
  - **Con impulsos pequeños**: un `Jump` con rise 1,6 antes de cada
    escalón (0,53 s de vuelo, ~16 studs a 30). Probado con `Run`: con el
    impulso entre 3 y 7 studs antes del borde, sube 4 escalones de 1,2
    seguidos (escalones de 20 de largo); a 9 studs del borde, choca. Con
    rise 2 funciona de 3 a 9. Se juega como una escalera "a saltitos", y
    los toques tienen que respetar el vuelo (el kit lo comprueba). Ojo: el
    kit de hoy pone los impulsos con un hueco debajo (`spec.jumps`). Para
    escaleras, hace falta una variante sin hueco.
  - **Cambiando `Run`** para que, andando sobre un suelo más alto dentro
    de REACH, la línea suba a él (como un escalón de verdad). Es un cambio
    del juez: lo usan el juego, el editor y el servidor a la vez, así que
    hay que pasar todas las pruebas y avisar al dueño. Entonces sí:
    **`spec.steps = { { b0, b1, rise = 1.2 } }`**, como falls al revés.
    Va en la hoja de ruta.
- *Cuidado*: hasta que exista lo segundo, una escalera "andando" solo
  puede ser VISUAL: escalones decorativos al lado del camino, o una cara
  inclinada con la cámara (E4).

**E3. Espiral alrededor de una torre.**
- *Visto en*: The End (bloques escalonados en espiral alrededor de una
  torre).
- *Lectura*: la torre es el objeto héroe y el camino da vueltas subiendo.
- *Dificultad*: ★★★.
- *Receta*: es una herradura tras otra (`uturns` en pares) con la torre
  en medio. Para que suba de verdad: impulsos pequeños o los escalones
  cuando existan (E2). Mientras tanto, plana y con la torre que crece
  hacia arriba alrededor (`grow` por Area): parece que sube. Cada lado del cuadrado es un tramo; en cada
  esquina, un cambio de rumbo (la caja TurnHere). Con 4 cambios de rumbo
  del mismo lado se da una vuelta entera a la torre.
- *Cuidado*: la torre tapa el lado de atrás de la vuelta. La torre tiene
  que ser estrecha (8 o 10) y el camino quedar a 10 de ella. En el lado de
  atrás, la cámara rota (`CameraKey`) o la torre se vuelve transparente
  (`fade` a 0,6 por tiempo).

**E4. La cara inclinada.**
- *Visto en*: The Chaos (el camino sube por la cara de una pirámide o de
  una hoja gigante), Cathedral Rock (losas que suben en retícula).
- *Lectura*: todo el mundo se inclina.
- *Dificultad*: ★★★ (desorienta).
- *Receta*: el juez no sabe de rampas (Floor = caja con su cara de arriba
  plana) y hoy no sube escalones (E2). Se hace **sin subir de verdad**:
  inclinando la CÁMARA (roll de 8 a 15° en `CameraKey`) y el decorado (la
  gran cara inclinada al fondo, con las losas del camino pintadas en
  ella). Cuando existan los escalones, con escalones de 0,6 y una rampa
  visible por debajo de los pies.
- *Cuidado*: una cuña visible que sobresale del Floor por arriba hace que
  la línea se hunda en ella. Las cuñas, siempre POR DEBAJO de la altura de
  los pies.

**E5. Teclas que se hunden.**
- *Visto en*: Piano (teclas a los lados que se hunden con cada toque), Hip
  Hop (teclas gigantes al fondo), Forgotten Haven (teclas que ascienden).
- *Lectura*: el camino es un teclado y cada toque es una nota.
- *Dificultad*: ★★.
- *Receta*: el camino de teclas blancas (losas de 4 de ancho y 8 de
  largo, a lo largo del camino, con rendija de 0,3) y las negras encima,
  más altas, a los lados. **La tecla que pisa la línea en cada toque se
  hunde 0,4** (`Anim = "move"`, `Move = (0, -0,4, 0)`, At = el segundo del
  toque, Duration 0,12, y luego otra move de vuelta). Visual, el Floor no
  baja.
- *Cuidado*: el hundimiento, menor que REACH, para que no se note la
  diferencia con el juez. Las teclas negras, decorado y FUERA del ancho
  que se pisa.
- **YA EXISTE (05/11/2026): `route.style = "keys"`**, sobre el vacío: las
  teclas blancas, de `rs.key` (2,6), atraviesan el camino; lo que se pisa
  es una franja invisible. Cada tecla se hunde 0,3 cuando pasa la línea y
  se queda hundida, así que deja un rastro de teclas pulsadas. Las negras
  van en el lado lejano, sobre su lecho oscuro.

### Familia F — Luz y abstracto

**F1. Camino de luz o neón.**
- *Visto en*: Crystal (tramo rojo de luz y luces que siguen a la línea),
  Faded (borde de neón cian), Earth Color Remix (camino de luz sobre el
  vacío).
- *Lectura*: lo que brilla se pisa.
- *Dificultad*: ★★★.
- *Receta*: la superficie en Neon con `tr` 0,1, de un tono SOLO, sobre un
  fondo oscuro (noche). **Bloom bajo** (0,3 a 0,5): en La Fragua el neón
  se volvió amarillo y caótico.
- *Cuidado*: el estilo del dueño dice "nada de neón chillón". Que sea un
  momento corto (una sección) y de un tono apagado: lila, cian pálido o
  coral.

**F2. Camino-contorno.**
- *Visto en*: Faded Easy Mode (contornos blancos que dibujan el camino
  sobre el suelo negro).
- *Lectura*: solo se ve el borde y el interior es del color del fondo.
- *Dificultad*: ★★★.
- *Receta*: la meseta del color del cielo (casi no se ve) y, en sus
  bordes, tiras finas de 0,3 × 0,2 a +0,05, en Neon suave. Es elegante y
  muy barato (pocas piezas).
- *Cuidado*: las tiras de las dos mesetas que se tocan en una esquina se
  solapan. Cortarlas en la esquina.

**F3. Túnel cilíndrico con anillos.**
- *Visto en*: Time (túnel rojo con anillos dorados), nuestro final
  (`L.tunnel`).
- *Lectura*: los anillos pasan a ritmo; la cámara va dentro.
- *Dificultad*: ★★.
- *Receta*: `L.tunnel` (al final). **Ya existe.** En medio de un nivel
  hace falta que la cámara entre (`CameraKey` cerca) y que los anillos no
  tapen el camino: anillos abiertos por el lado de la cámara (octógonos
  sin las 3 caras de ese lado).
- *Cuidado*: los anillos, por tiempo (no por Area), para que no se
  "deshagan" al irse la línea (ya aprendido).

**F4. Placa de circuito.**
- *Visto en*: Faded (pistas doradas bajo la ciudad), The End (engranajes).
- *Lectura*: pistas finas que van de un nodo a otro; el camino es una
  pista gruesa.
- *Dificultad*: ★★.
- *Receta*: una meseta verde oscura o negra, y pistas doradas finas (0,6)
  en ángulos de 45° y 90° a los lados (decorado a +0,05), con nodos
  (cilindros planos). **Las pistas se iluminan** al pasar la línea
  (`tint` por Area).

**F5. Cinta musical o pentagrama.**
- *Visto en*: Romance (un pentagrama arcoíris que se curva en un corazón
  gigante).
- *Lectura*: cinco hilos paralelos y notas.
- *Dificultad*: ★★.
- *Receta*: cinco tiras finas de colores a lo largo del camino, a +0,05,
  sobre una meseta de 10; en cada toque, una nota de bloques que sale del
  pentagrama (`rise` por tiempo al segundo del toque).
- *Cuidado*: la nota, fuera del ancho que se pisa (a un lado).

### Familia G — Escala gigante (el mundo es un objeto)

**G1. Sobre una mesa.**
- *Visto en*: Christmas Eve (mesa con galletas y taza), Hip Hop (mesa de
  DJ), Easter (la merienda de té).
- *Lectura*: los objetos de casa enormes y el camino entre ellos.
- *Dificultad*: ★★.
- *Receta*: una meseta enorme (la mesa: 80 × 200, de madera) y el camino
  crema sobre ella. Los objetos (taza, libro, vinilo) son terrazas con
  forma, Solid, a 6 o más del camino. Que se vea el BORDE de la mesa y,
  muy abajo, el suelo de la casa.
- *Cuidado*: los objetos gigantes tapan. Todos los altos, en el lado
  lejano, y en el cercano solo cosas planas (un plato, una servilleta).

**G2. Tablero de ajedrez o suelo a cuadros.**
- *Visto en*: Easter (tablero gigante con piezas), Spring Lullaby (tablero
  celeste y blanco), Cathedral (baldosas a cuadros).
- *Lectura*: la cuadrícula da medida y ritmo.
- *Dificultad*: ★★.
- *Receta*: casillas de 8 × 8 (igual que SPB a 8, o la mitad de SPB) a
  +0,05 sobre la meseta, en dos tonos hermanos (no blanco y negro: menta y
  crema). Las piezas del juego, a los lados (Solid si están dentro de la
  meseta).
- *Cuidado*: con 2 tonos muy distintos se pierde la línea. La diferencia
  de valor entre casillas tiene que ser pequeña (10 a 15 %).

**G3. Cinta transportadora o fábrica.**
- *Visto en*: Christmas Party (una cinta entre brazos de fábrica y cajas de
  regalo).
- *Lectura*: la cinta se mueve (rayas que corren) y las cajas van encima.
- *Dificultad*: ★★★.
- *Receta*: la meseta gris con rodillos (cilindros a lo ancho cada 2 studs,
  a +0,05, que giran con `spin`). Las cajas son Solid que se mueven en la
  dirección de la cinta (`move` por tiempo), y el juez ya entiende sólidos
  que se mueven (`move` / `key`).
- *Cuidado*: una caja que se mueve hacia el camino tiene que dejar
  SIEMPRE una ventana clara (mínimo 1 golpe entero sin caja en la casilla
  por la que pasa la línea). Comprobarlo con el juez y los 8 jugadores.

**G4. Cubierta de un barco.**
- *Visto en*: Sailor's Tale (la cubierta de madera con barriles y cajas).
- *Lectura*: tablas, la borda alrededor y carga en medio.
- *Dificultad*: ★★★.
- *Receta*: una meseta de tablas (WoodPlanks en las tablas, no en el
  césped), la borda como Solid baja alrededor, barriles y cajas como
  sólidos que forman el pasillo. El mástil, en el centro.
- *Cuidado*: sólidos a más de 1,5 del borde de lo que se pisa (o el que va
  justo choca sin verlo).

### Familia H — Engaños, carriles y ramas

**H1. Carriles paralelos y líneas acompañantes.**
- *Visto en*: Colorful Dream of Sky (carriles de colores en paralelo),
  Video Game (dos líneas de colores en la rejilla), Indian Journey, Wizard
  of Oz (líneas acompañantes).
- *Lectura*: hay más caminos y más líneas; la tuya es la de tu color.
- *Dificultad*: ★★★ (distrae).
- *Receta*:
  - mesetas paralelas a 12 o 16 de la tuya, con su propio zigzag;
  - "líneas fantasma": bloques que crecen por tiempo siguiendo otros
    trazos, que son decorado.

  El trazo de una línea fantasma sale de los MISMOS toques desplazados
  medio golpe, o de otros toques. Se calcula con `Run` sobre un mundo de
  suelo infinito y se dibuja como estela con `grow`.
  **Hay que hacerlo: `L.ghostLine(taps, offset, color)`.**
- *Cuidado*:
  - las fantasmas, de color distinto y apagado (la tuya es el único
    acento);
  - nunca encima de tu camino;
  - el dueño desactivó los fantasmas del juego (`Config.showGhost =
    false`). Estas son decorado y van solo donde la sección lo pide.

**H2. Camino falso.**
- *Visto en*: The Chaos, The Autumn, The Plains, Legend of Assassin (rutas
  trampa más fáciles aparentes).
- *Lectura*: un camino que parece seguir, pero la música dice otra cosa.
- *Dificultad*: ★★★★.
- *Receta*: una meseta que sigue recta donde el camino bueno gira, y que
  acaba en el vacío (o en una caída a ninguna parte). El informe pone la
  regla de oro: **solo si la música desmiente el camino visual** (el que
  escucha, gira). El falso tiene que ser más corto y acabar a la vista (que
  se vea que acaba después de 1 o 2 golpes).
- *Cuidado*: nunca en los primeros niveles. Nunca justo después de un
  checkpoint (sería injusto repetirlo). Como mucho, 1 o 2 por nivel.

**H3. Bifurcación con gemas (la ruta opcional).** Va en §11.

**H4. Cambio de rumbo, la herradura.**
- *Visto en*: Christmas (el primer cambio de rumbo sutil), The Maze (42
  cambios de rumbo), Senda de Escarcha (nuestro).
- *Receta*: `spec.uturns`. **Ya existe.**

### Familia I — Cambios de vista (lo que el original hace con la cámara)

**I1. Vista plana o tele.**
- *Visto en*: Halloween Puzzle (laberinto visto desde arriba), Football
  (la línea en la pantalla del marcador), Racing y Video Game (escenas en
  una tele).
- *Lectura*: el mundo se aplana y es otro juego.
- *Dificultad*: ★★★.
- *Receta*: `CameraKey` con offset vertical casi puro (0, 80, -2) y fov
  bajo (20 a 25), que da una vista casi ortográfica. Al volver, una
  transición de 0,8 s.
- *Cuidado*: con fov bajo la línea se ve diminuta. Un tramo corto y ancho.

**I2. Apagón o teletransporte.**
- *Visto en*: The Chaos (apagón), Sailor's Tale, Legend of Assassin y
  Racing (teletransportes).
- *Lectura*: la pantalla se va a negro y la línea aparece en otro sitio.
- *Dificultad*: ★★★★ (desorienta).
- *Receta*: **no existe en `Run`**: la línea no puede saltar de sitio. Lo
  que sí se puede:
  - un apagón visual (SkyKey a negro 0,3 s y un fade del decorado);
  - mientras está a oscuras, el camino de delante se FORMA de golpe.

  Para un teletransporte de verdad haría falta un trigger nuevo en Run
  (`Portal`: caja → posición nueva), en el juego, el editor y el juez a la
  vez. Si se pide, va a la hoja de ruta.

---

## 4. Cómo construir sin fallos: colisiones, juez y texturas

Esto es lo que más se rompe. Va antes que lo bonito.

### 4.1 Las dos verdades: lo que se ve y lo que juzga el juez

El juez (`Stage.judge` → `Run`) solo ve **cajas alineadas a los ejes**, a
partir de las piezas con estos atributos:
- `Floor = true`: su caja (x0..x1, z0..z1) con `y` = su cara de arriba.
  Se pisa.
- `Solid = true`: su caja con `y0..y` (de abajo a arriba). Mata si la
  línea pasa POR DENTRO (con REACH de margen en la altura).
- Marcadores:
  - `TurnHere` / `TurnWhen`: giros;
  - `SpeedHere` / `SpeedWhen`: velocidad;
  - `Jump` + `Rise`: impulso;
  - `Diamond`, `Crown`, `Checkpoint`, `Start`, `Finish`.

**Todo lo demás es decorado**, y el juez no lo ve. De ahí las reglas:

1. **Lo visible, igual o más pequeño que lo que se pisa.** Si se ve suelo
   y no hay Floor, el jugador muere "pisando algo". Esto cubre las piedras
   redondas, los hexágonos y las losas giradas.
2. **Lo que mata, igual o más grande que lo que se ve.** Si se ve una
   pared y la caja Solid es más pequeña, la línea la atraviesa. Para una
   forma girada o redonda: una caja Solid invisible que la cubra entera
   (`tr` 1, sin `CanCollide`, con el atributo), y la forma visible como
   decorado.
3. **Girar algo que el juez mide rompe el juez.** Floor y Solid,
   **siempre sin girar** (`r` en 0, 0, 0 o en giros de 90° alrededor de Y,
   que siguen siendo cajas). Lo girado va siempre como decorado sobre una
   caja.
4. **El césped mide 1,8 (`capT`) de grosor**, más que REACH (1,5). Si el
   cuerpo sólido de debajo quedara a menos de 1,5 de los pies, el juez lo
   contaría como choque. Cualquier meseta nueva hereda esta regla: Floor
   de 1,8 arriba y el cuerpo Solid debajo.
5. **Andando no se sube ni se baja nada.** Un suelo más alto con su
   cuerpo sólido es una pared, aunque sea de 0,5. Un suelo hasta 1,5 más
   bajo no baja la línea: sigue a su altura y se la ve flotar. Todo
   desnivel del camino va con una **caída** (más de 1,5: el kit usa 10) o
   con un **impulso**. Las juntas entre dos piezas del camino, siempre a
   la misma altura exacta.
6. **Nada sólido a menos de 1,5 por encima del camino** en la zona por la
   que pasa la línea. Las vigas, los pórticos y las ramas que cuelgan van
   a 4 o más de alto, o como decorado.
7. **El agua no es Floor.** Es una lámina de decorado (o `Solid` si tiene
   que matar al tocarla en el aire, pero casi nunca hace falta: caer es
   morir).

### 4.2 No pisar otras cosas (solapes)

El kit ya trae las preguntas:
- `L.clearOfRoad(x, z, margin)`: ¿está lejos del camino?
- `L.besideRoad(pos, sgn, extra, margin)`: un punto al lado del camino.
- `L.nearestRoad(x, z)`, `L.farFromRoad(p, d)`.
- `L.viewClear(p, r)`: ¿esto taparía la línea a la cámara?
- `L.farEnough(p, gap)` y `L.take(p, r)`: reservar el sitio, para que dos
  objetos no caigan en el mismo.
- `L.terraceFits(center, sx, sz, margin)`: ¿cabe la terraza sin pisar el
  camino ni tapar?

**Toda pieza de decorado pasa por `L.take`** (o por un `farEnough` con su
radio) antes de ponerse. Es lo que evita que un árbol salga dentro de una
roca. Los Decor llevan `yaw = 0` cuando tienen que mirar al camino (si no,
giran al azar: aprendido en el lobby).

Márgenes que funcionan:

| Qué | Distancia al borde de lo que se pisa |
|---|---|
| Decorado bajo (< 1) | 0,5 |
| Decorado medio (1 a 4) | 2 (que no tape la línea al lado) |
| Sólido (pared, tronco) | 1,5 o más y bien visible |
| Algo alto (> 6), lado lejano | 4 |
| Algo alto, lado de la cámara | **nunca** a menos de 25 (tapa) |
| Caja de una esquina | nada dentro: HALF + 2 alrededor del vértice |

### 4.3 Lo que se mueve

- **Los Floor del juez NO se mueven.** `Stage.judge` lee su caja en la pose
  base. Una plataforma que se mece, una tecla que se hunde o una losa que
  sube: **tiene que estar en su pose base cuando la línea pasa**. Lo
  demás es teatro.
  - En las animaciones por Area (rise, slide), la pieza llega a su sitio
    **antes** de que llegue la línea: `Area - Spread` > la distancia de
    frenado visual (con Area 80 y Spread 30, está hecha 50 studs antes).
  - En las animaciones por tiempo (At), que la pieza esté quieta desde
    0,3 s antes del paso hasta 0,3 s después.
- **Los Solid sí pueden moverse** (`move` / `key`) o salir y entrar por
  tiempo (entrada → `from`, salida → `until_`). Es el pilar que aplasta,
  la caja de la cinta o el péndulo, en §6.
- Una animación por **Area se deshace** cuando la línea se aleja (es
  simétrica). Para lo que debe quedarse (los anillos del final, algo que
  "se rompe"), **usar el tiempo** (At).
- Lo que se desmorona (`drop` por At) sigue en el juez. Por eso solo se
  usa DETRÁS de la línea.

### 4.4 Texturas y caras: que no parpadee nada

- **Z-fighting**: dos caras en el mismo plano parpadean.
  - Todo lo que va "pintado" encima (camino crema, losetas, rayas,
    ventanas, pianos, %) va **+0,05 o más** por encima de la cara de
    abajo. El camino crema va a +0,3.
  - Dos piezas de decorado que se tocan de lado: una de ellas 0,02 más
    corta.
  - En los hexágonos y estrellas hechos de bloques girados, cada bloque a
    una altura distinta (+0,01).
- **Materiales**: SmoothPlastic para casi todo (memoria de estilo: liso).
  - Slate en los cuerpos de roca.
  - WoodPlanks solo en tablas.
  - Fabric solo en telas.
  - Neon solo en acentos y con bloom bajo.
  - Glass casi nunca: en Roblox se ve oscuro con bruma.
- **SurfaceGui** (los % y los sellos):
  - `PixelsPerStud` 8 cuando hay color: TextScaled se queda en 100 px y
    con más píxeles la letra sale pequeña;
  - la cara de arriba gira 90°, y el kit lo compensa (`readYaw - 90`);
  - nunca en una pieza que se mueve por Area: el texto flotaría al subir
    la terraza (aprendido).
- **Transparencias apiladas**: dos piezas con `tr` > 0 una detrás de otra
  se ordenan mal en Roblox (parpadeo de orden). Como mucho una capa
  transparente por línea de vista: agua O bruma de partículas, no las dos
  en el mismo sitio.

### 4.5 No saturar (rendimiento y vista)

- **El presupuesto, por pantalla**: lo que se ve a la vez es lo que pesa.
  - `Stage.cull` quita lo que está a más de 340 por delante o 110 por
    detrás;
  - en cada ventana de ~450 studs de camino, no más de ~1 500 piezas;
  - los niveles ya hechos van de 6 000 a 9 000 piezas en total.
- **Una idea por sección, no diez.** El original no tiene "caos visual"
  (lo dijo el dueño). En cada sección:
  - un tipo de camino;
  - un momento (el objeto héroe);
  - una cosa que se mueve con la música;
  - un fondo.
- **Lo cercano, poco y llano.** A menos de 10 del camino, solo lo que
  ayuda a leerlo (bordillo, traviesas, faroles bajos, trigo bajo). Lo
  alto, al fondo.
- **Densidad en degradado**: de casi vacío junto al camino a lleno en el
  medio, y siluetas al fondo. No al revés.

### 4.6 La comprobación (no se commitea sin esto)

1. `L.verify()`:
   - se completa;
   - lo recoge todo;
   - perdona ±0,1 s;
   - 8 jugadores con error al azar.
2. Las rutas opcionales, comprobadas igual (§11.5).
3. `lune run tools/test` (World.spec carga el nivel y lo juzga).
4. Capturas en Studio de cada sección (MANUAL, "Mirar un nivel en
   Studio"), mirando:
   - que nada tape la línea;
   - que no haya parpadeos;
   - que lo que se pisa se vea;
   - que no se repita.

---

## 5. La dificultad: qué tipo de camino para qué nivel

### 5.1 Las palancas (de la más suave a la más dura)

| Palanca | Suave | Duro | Ejemplo del original |
|---|---|---|---|
| Ancho que se pisa | 20 | 5 | The Space: la dificultad la pone el ANCHO (muy ancho → fino → más fino) |
| Densidad de toques | 1 por compás | corcheas | Spring Festival: pasa de negras a corcheas a mitad |
| Ráfagas | 2-3 seguidos | 13 seguidos | Legend of Assassin, 13 al final (con una micro-pausa antes) |
| Contratiempo | en el golpe | síncopa | Beach Dance: quien sigue el pulso choca |
| Información tardía | se ve 3 s antes | se forma < 1 s antes | The Chaos 42-50 % |
| Lo que tapa | nada | humo, cristales, rocas | The Crystal, The Romance |
| Cámara | fija y alta | baja, gira, tiembla | The Maze, Legend of Assassin |
| Caminos falsos | ninguno | varios | The Autumn, The Plains |
| Velocidad | 28 | 40+ | el trineo de Christmas Eve |
| Caídas y saltos | pocos, avisados | encadenados | The Space, Christmas |

**El original sube la dificultad en densidad, no en trampas** (el informe,
sobre The Chaos). La regla para nosotros: **en cada nivel, como mucho 2
palancas duras a la vez**, y nunca "información tardía" + "lo que tapa"
juntas (eso es injusto, no difícil).

### 5.2 Los tipos de camino por dificultad

| Nivel (estrellas) | Tipos base | Tipos de momento (1 sección) | Ancho que se pisa |
|---|---|---|---|
| 1 (Primera Luz) | A1, A2, D1, D5, E1 | B8, G2, E5 | 14-20 |
| 2 (Ruta de Ámbar) | A1, A3, D1, D2, E1, B5 | C1 sobre suelo, A6, F5 | 12-16 |
| 3 (Escarcha) | A1, H4, C3, A4 | B2, C2, E3, F3 | 10-14 |
| 4 (La Fragua) | A1, B6, E1, B5 | B1, C4, F1 | 8-14 |
| 5 (futuro, el más difícil) | B1, B4, C1 sobre vacío, C5 | H2, G3, I1 | 6-10 |

Que un nivel fácil tenga un "tipo de momento" de nivel alto no está mal:
**el tipo da la estética y el ancho da la dificultad.** Una espina de
pilares de ancho 14 es fácil y se ve espectacular.

### 5.3 La curva dentro de un nivel (dientes de sierra)

Lo que hacen los oficiales (el informe, §5, y la tabla de The Chaos):

```
dificultad
  │                                        ▲ pico (75-90 %)
  │                          ▲            ╱ ╲
  │            ▲            ╱ ╲  respiro ╱   ╲ coda fácil
  │  entrada  ╱ ╲  respiro ╱   ╲───────╱      ╲___
  │ ─────────╱   ╲────────╱
  └──────────────────────────────────────────────── tiempo
     0 %    20 %  corona1  50 %  corona2   80 %  corona3
```

- **Cada corona va DESPUÉS de un pico**, en un respiro (es el premio y el
  checkpoint).
- **Después de un checkpoint, nunca un truco nuevo**: el que repite desde
  ahí no tiene que volver a aprender.
- **El tipo de camino cambia en cada valle.** Es lo que da la sensación de
  que "pasa algo nuevo" sin subir la dificultad.
- **La coda (90-100 %) es fácil** y de cine (el túnel). Se muere poco al
  final, para que acabar se sienta bien.

### 5.4 Cómo enseñar un tipo nuevo (sin textos)

El dueño quitó los textos de guía: lo enseña el camino. Cada tipo nuevo se
presenta en tres pasos.
1. **Primero, seguro**: el tipo nuevo con el ancho grande y un toque fácil.
2. **Después, normal**: el ancho de la sección.
3. **Al final, la variación**: más estrecho, o con ráfaga, o combinado con
   el anterior.

Ejemplo: las pasaderas (C2). Primero unas piedras grandes juntas con agua
poco honda, después piedras de un golpe, y al final piedras más pequeñas
con un salto.

---

## 6. Triggers y animaciones procedurales

### 6.1 Los triggers que hay (juego, editor y juez los entienden igual)

| Trigger | Qué hace | En el kit | Uso de diseño |
|---|---|---|---|
| Toque normal | gira 90° alternando | `spec.taps` | todo |
| `TurnHere` (caja) | si toca dentro, gira a ese lado | `spec.uturns` | cambios de rumbo, herraduras, espirales |
| `TurnWhen` (tiempo) | lo mismo por ventana de tiempo | (no se usa: el jugador simulado lo tumbó) | solo si la caja no sirve |
| `SpeedHere` (al pisar) | cambia la velocidad | (hay que hacerlo: `spec.boosts`) | pasillo rápido, booster |
| `SpeedWhen` (tiempo) | cambia la velocidad en el segundo `At` | `spec.speeds` | el drop de la canción |
| `Jump` + `Rise` | lanza hacia arriba | `spec.jumps` | huecos, azoteas, islas |
| Caída (sin suelo) | cae con la gravedad | `spec.falls` | terrazas, cascadas |
| `Checkpoint` / `Crown` | guarda el sitio para Continuar | `L.checkpoint`, `L.crowns` | tras cada pico |
| Sólido por tiempo | existe entre `from` y `until_` | piezas con `Anim` de entrada/salida por At | pilares que caen, puertas |
| Sólido que se mueve | `move` / `key` | piezas con `Anim = "move"` | péndulos, cajas en cinta |
| Trigger de grupo (`Target`) | anima a todo un grupo | `Group = N` + pieza `Target = N` | escenas enteras que cambian a la vez |

### 6.2 Recetas de mecánicas (con su seguridad)

**El pilar que aplasta.**
- *Visto en*: The Chaos (pilares rosas que aplastan el suelo; la sombra
  avisa).
- Un Solid alto encima del camino. Baja (`move`, `Move = (0, -H, 0)`) en
  un segundo `At` que cae **justo entre dos pasos de la línea**. La sombra
  (una losa oscura a +0,05, que se oscurece con `fade` desde At - 1 s)
  avisa.
- Seguridad: comprobar con el juez que la línea, con ±0,1 s, no está
  debajo entre `At` y `At + Duration`. Si cae DESPUÉS de que la línea pase,
  es solo emoción (lo más común en el original: "se detienen justo antes").

**Los pilares que disparan hacia la línea.**
- *Visto en*: The Chaos (se paran justo antes).
- Solids que salen de lado (`slide` por Area con `From` lejos) y se paran
  a 2 del borde de lo que se pisa. No matan nunca. Es pura tensión, y muy
  barata.

**El péndulo.**
- *Visto en*: The Earth (bolas de demolición encadenadas), The Beginning
  (cristales que cuelgan).
- Visual: una bola en una cadena que oscila (`key` alternando `Turn` ±35°
  cada golpe).
- Si es Solid: la bola cruza el camino con el periodo de 2 golpes, y la
  línea pasa cuando está arriba. Comprobar con el juez.
- Mejor dejarla como decorado, a 2 del borde, y que se vea cerca.

**El camino que se forma al ritmo.**
- *Visto en*: The Piano (el camino "se forma" al ritmo), The Chaos (el
  puente amarillo cae del cielo; nosotros: sube de abajo).
- Cada losa con `Anim = "rise"` por **tiempo**, con At = el segundo del
  golpe en que la línea está 2 o 3 golpes antes. Así las losas suben de
  dos en dos con la música.
- El dueño: que suba de abajo o salga del agua; nunca que caiga del cielo.

**El camino que se arma en el aire.**
- *Visto en*: The Chaos (losas que vuelan y se recolocan).
- Losas con `key`: clave 1 lejos y girada (Move (±20, 8, ±20), Turn (40,
  90, 0)), clave 2 en su sitio, en At = paso de la línea - 1,2 s.
- Seguridad: el Floor está en su pose base (la clave 2 es la base).

**Cubos que emergen alternando al ritmo.**
- *Visto en*: The Winter (cubos que emergen alternando lados; metrónomo
  visual).
- A los dos lados del camino, cubos que suben (`rise` por tiempo, At = cada
  golpe), uno a la izquierda y otro a la derecha. Es la ayuda de ritmo más
  barata que existe. **Ponerla en todos los niveles fáciles.**

**El booster.**
- *Visto en*: Faded Original (un booster que gira la línea sola), el
  trineo de Christmas Eve.
- Una losa `SpeedHere` de color, con flechas, como el impulso. El tramo
  siguiente, más largo y más ancho (a más velocidad, la ventana baja).
  Volver a la velocidad normal con otro `SpeedHere` o con un `SpeedWhen`.

**Las teclas que suenan.**
- *Visto en*: The Piano.
- La tecla que pisa la línea en cada toque se hunde 0,4 (§3, E5).

**El apagón.**
- *Visto en*: The Chaos (el apagón con giro oculto).
- `SkyKey` a negro 0,25 s. Mientras dura, el decorado hace `fade` a 1 y
  vuelve, y lo de delante se forma de golpe.
- **Nunca con un toque dentro del apagón** (el original lo hace y la wiki
  lo cuenta como lo que "sorprende a novatos"; para nosotros sería
  injusto).

**La gema que se gana con una acción.**
- *Visto en*: Chinese Garden (4 toques al ritmo suben la gema), Wizard of
  Oz (tocar a la lata).
- No hay "toques sin girar" en nuestro juego: cada toque gira. Se puede
  hacer así: la gema está en una ruta opcional (§11) que solo existe si se
  toca en el momento justo. **Es la ruta opcional.**

### 6.3 Animaciones procedurales: la gramática

- **Por cercanía (Area)**: para lo que "se forma" al llegar (camino,
  mesetas, terrazas, decorado de las terrazas). Es simétrica: se deshace
  al irse. Valores que funcionan:
  - camino: Area 80, Spread 30 (hecho 50 antes, unos 2 s);
  - mesetas: Area 140, Spread 50, slide desde -30;
  - lo que surge alrededor: `L.RISE_NEAR`, Area 150, Spread 70, rise
    back.
- **Por tiempo (At)**: para lo que va con la música y para lo que no debe
  deshacerse (pulsos, estandartes por frase, anillos del final, lo que se
  rompe). At = `L.beat(b)` del golpe.
- **Con escalonado (stagger)**: en una fila de cosas iguales, el At de
  cada una = el anterior + 1/2 o 1/4 de golpe. La ola recorre la fila con
  la música. Una fila que sube toda a la vez es plana; escalonada, es de
  cine.
- **Easing**:
  - "back" para lo que llega con alegría (sube y se pasa un poco);
  - "out" para lo que se posa;
  - "in" para lo que se va o cae;
  - "linear" solo para giros continuos (spin).
- **El pulso**: `pulse` en el golpe en las secciones con energía (las
  terrazas que laten). Nunca en todo: en 1 de cada 3 objetos, o en un solo
  tipo (los cristales, los faroles).
- **Lo que vive siempre** (bob, spin lento): animales, nubes, farolillos.
  Amplitudes pequeñas (bob 0,2 a 0,6; spin 0,2 a 0,5 rad/s).
- **Cada sección cambia de animación**, no solo de color. Si la sección A
  "sube", la B "sale de los lados" (`side`) y la C "sale del agua"
  (`float`).

---

## 7. Fondos y ambientes

### 7.1 Las tres capas (y una cuarta)

| Capa | Distancia | Qué va | Cómo |
|---|---|---|---|
| Cercana | 0-15 del camino | lo que ayuda a leer: bordillo, traviesas, faroles bajos, trigo, flores | bajo (< 2), llano, pocos colores |
| Media | 15-80 | la escena: terrazas con grupos (bosquecillo, bancal, rocas), los animales, el objeto héroe | `L.terrace`, en GRUPOS, nunca sueltos |
| Fondo | 230-400 | siluetas: montañas, mesetas lejanas, torres, el sol | `P.mountains`, `P.farMesas`, mezcladas con el cielo |
| Telón | 420+ | un plano liso del color del cielo | `L.backdrop()` (Stage lo pinta del color de la clave de cielo) |

### 7.2 El objeto héroe (la maqueta)

Lo que enseñan las miniaturas: **cada sección tiene UN objeto que la
resume** y se ve desde lejos. Es el "momento" del manual. Reglas:

1. Es grande (30 a 80 de alto) y está en la capa media, **en el lado
   lejano** (la cámara mira desde -X -Z).
2. Se ve venir: aparece en la bruma 3 a 5 s antes de pasar a su lado.
   Sale de la bruma o se forma (`rise` por Area 250).
3. Hace algo con la música: el molino gira, el faro barre, la noria da
   vueltas, la torre de reloj marca el golpe.
4. El camino pasa CERCA de él, una vez y de lado, no por delante.

### 7.3 Ambientes que funcionan (y los que no)

Lo que hace que un ambiente se sienta vivo, en orden de lo que más rinde:

1. **El cielo cambia con la canción** (`SkyKey`): el atardecer en el
   puente, la noche en el drop, el amanecer en la coda.
2. **Una partícula suave** por sección: polen, pétalos, nieve, brasas o
   luciérnagas. Como mucho una a la vez, con `Rate` bajo.
3. **Algo que cruza el fondo**: bandadas, globos, un barco, un tren.
   `P.caravans` comprueba todo el recorrido.
4. **Lo que surge al pasar** (`ambientAnim`).
5. **El momento** (el objeto héroe).

Lo que NO funciona (aprendido con el dueño):
- cosas sueltas por todas partes;
- celdas pequeñas (el "caos");
- texturas de Grass en todo;
- caer del cielo;
- neón chillón;
- carteles de texto;
- repetir el mismo árbol 200 veces sin variar;
- un "sector de prueba" (mundo vacío con un camino).

### 7.4 La repetición ordenada (no es lo mismo que repetir)

Third Anniversary pone dos ejércitos de bloques en filas a los lados de la
senda; Video Game, una rejilla. **La repetición en orden (filas, rejillas,
columnatas) da ritmo**; la repetición al azar da ruido. Si algo se va a
repetir mucho:
- que sea en filas, al paso del golpe (cada SPB o SPB/2), como las
  traviesas o los cubos que emergen;
- y que varíe con suavidad a lo largo: altura, tono o escala.

### 7.5 La cámara como parte del ambiente

- **El encuadre de siempre**: la cabeza en el centro y ~2,5 s por delante
  (`L.SEE_AHEAD` 75). Nada más; lo de lejos se pierde en la bruma.
- **Los momentos de cámara** (CameraKey) van con la canción: más alta y
  lejos en la calma, más baja y cerca en el drop, de lado al pasar junto
  al héroe.
- Como mucho, un movimiento de cámara grande por sección. Lo dicen la wiki
  y la experiencia: la cámara que no para es la queja número uno ("cámara
  incómoda").

---

## 8. El color, a nivel profesional

### 8.1 Las reglas (lo que hacen todas las miniaturas)

1. **Una familia por escena**: cielo, bruma y fondo son del mismo tono
   (melocotón, menta, lavanda, dorado...).
2. **60-30-10**:
   - 60 % el tono del ambiente (cielo, fondo, lejos);
   - 30 % el tono hermano (suelo, mesetas, terrazas);
   - 10 % el acento (la línea, los diamantes, el héroe).
3. **La línea es el único acento fuerte**, y casi siempre del tono
   COMPLEMENTARIO del suelo:
   - suelo amarillo → línea roja o naranja (Desert, Chaos);
   - suelo azul → línea naranja (Ocean);
   - violeta → naranja (Halloween);
   - gris verdoso → rojo (War);
   - rosa → rojo oscuro (Valentines).
4. **El contraste de VALOR (claro/oscuro) importa más que el de tono.** La
   línea tiene que estar clara sobre oscuro u oscura sobre claro, no solo
   ser "de otro color". La prueba: si la captura en blanco y negro deja ver
   la línea, está bien.
5. **La perspectiva del aire**: cuanto más lejos, más se parece al cielo
   (menos saturación, valor más cerca del cielo). `P.farMesas` y
   `P.mountains` ya mezclan con el cielo. Hacerlo con TODO lo que esté a
   más de 150: `mix(color, k, cielo)` con k de 0,3 a 0,7 según la
   distancia.
6. **La cara de arriba es clara y los lados, oscuros.** Las mesetas del
   original: arriba el tono claro; el acantilado, el mismo tono más oscuro
   y más saturado (o un tono hermano más cálido). Así la forma se lee sin
   sombras.
7. **La noche no es negra**: azul hondo o violeta legible (MANUAL).
8. **Pocas tintas por nivel**: 2 dominantes + 1 acento por sección, y
   como mucho 4 secciones de color por nivel.

### 8.2 Paletas por tema

En RGB. Son punto de partida, no copia: cada nivel ajusta la suya.

| Tema | Cielo/fondo (60) | Suelo cara (30) | Suelo lado | Acento línea (10) | Momento |
|---|---|---|---|---|---|
| Valle de primavera | 214 236 222 menta | 168 214 140 | 120 150 96 | 236 112 92 coral | 250 220 120 sol |
| Desierto | 250 222 160 dorado | 240 196 120 | 206 140 84 | 196 64 52 rojo | 120 200 210 oasis |
| Nieve | 222 234 246 hielo | 244 248 252 | 160 186 214 | 236 96 120 rosa | 120 170 220 |
| Volcán | 252 214 190 melocotón | 120 96 96 | 70 56 60 | 255 160 80 naranja | 236 84 72 lava |
| Océano | 120 186 214 | 88 140 186 | 60 96 140 | 250 168 72 naranja | 250 240 200 |
| Noche de festival | 70 64 120 violeta | 120 100 160 | 60 50 96 | 250 190 90 farol | 236 96 110 |
| Ciudad al atardecer | 252 200 170 | 210 186 176 | 150 130 140 | 80 170 200 cian | 250 230 160 ventanas |
| Bosque de otoño | 250 210 150 | 220 150 90 | 160 96 64 | 120 60 90 ciruela | 250 230 160 |
| Abstracto (luz) | 40 44 70 | 56 60 96 | 30 32 54 | 160 220 240 cian pálido | 236 160 200 |
| Jardín de té | 236 222 240 lavanda | 200 220 180 | 150 170 140 | 200 70 70 laca | 250 250 240 |

### 8.3 Las transiciones de color

- El cambio de paleta va **en un cambio de la canción**, nunca a mitad de
  frase.
- **Se mezcla en 2 a 4 golpes** (SkyKey interpola). Lo del suelo puede
  cambiar de golpe en un sitio que "lo justifica": una puerta, un túnel,
  un apagón, la caída de una terraza.
- El original usa un **cambio de paleta de golpe tras una pirámide falsa**
  (The Chaos: suelo amarillo → verde, pilares naranja → rosa). Para
  nosotros, el equivalente es pasar bajo un arco o salir de un túnel.

---

## 9. Las temáticas

### 9.1 Lo que hace el original (agrupado)

| Grupo | Ejemplos | Qué camino le da identidad |
|---|---|---|
| Estaciones y naturaleza | Spring, Autumn, Winter, Mountains, Plains, Savanna | meseta, sendero, terrazas, puentes entre peñas, cornisa |
| Agua | Ocean, Journey, Ugly Duckling, Drizzle | pasaderas, témpanos, muelle, cresta submarina |
| Ciudad | Storm, Faded, Despacito, Alone | calle, azoteas, rampas, medio tubo |
| Culturas | Chinese Garden, Samurai, Indian Journey, Exodus | muralla, puente cubierto, acequia, canal |
| Fiestas | Christmas, Halloween, Valentines, Spring Festival | calle nevada, cinta de fábrica, alfombra roja |
| Objetos gigantes | Piano, Hip Hop, Basketball, Easter | teclas, mesa, tablero, cancha |
| Abstracto y luz | Faded, Crystal, Taurus, Video Game, Earth Color | neón, contorno, hexágonos, rejilla |
| Historias | Sailor's Tale (mapa → batalla → cueva → tesoro), War (dos finales), Third Anniversary (el pasado) | el camino cuenta un viaje por escenas |

### 9.2 La regla de la temática: un tema = una historia = 4-6 escenas

El original no hace "un nivel de nieve": hace "un viaje que empieza en un
pueblo nevado, sube por la montaña, cruza un puente colgante y acaba en la
cumbre". **Cada escena tiene su tipo de camino.** Al diseñar, escribir la
historia en una frase y sacar de ella las escenas:

> *"La línea sale del pueblo (calle, A5), cruza el río por las pasaderas
> (C2), sube la cornisa del cañón (B6), salta de azotea en azotea en la
> ciudad de la cumbre (B5) y entra en el templo (túnel, F3)."*

### 9.3 Ideas de temas propios para Mixing Line (no copiados)

Cada idea con sus escenas y los tipos de camino del catálogo. Son
propuestas para el dueño: ninguna se hace sin que la elija él.

1. **El Puerto** (ciudad marinera al alba): muelle D5 → cubierta de un
   carguero G4 → grúas y contenedores (B4, pasarelas entre torres) → faro
   en el acantilado (B6) → túnel.
2. **La Biblioteca** (escala gigante): sobre la mesa G1 → por el lomo de
   los libros (B1, la espina) → teclas de una máquina de escribir (E5) →
   una escalera de libros (E2) → un mapa desplegado (A2).
3. **El Tren de Medianoche**: vías A6 por el valle → puente de hierro D1 →
   túnel con anillos F3 → techo del tren (B5, saltos entre vagones) →
   estación.
4. **Jardín de Té** (sin copiar el chino ni el zen): arena rastrillada (A2
   con surcos) → pasaderas en el estanque (C2) → puente cubierto (D4) →
   terrazas de té (E1) → pabellón.
5. **Los Tejados** (ciudad de tejas al atardecer): calle A5 → azoteas B5 →
   cornisa B6 → cables con farolillos (D3, el puente colgante) → campanario
   en espiral (E3).
6. **La Mina de Cristal**: raíles de vagoneta (A6) → surco A4 → cristales
   que brotan al ritmo → camino de luz F1 → salida al sol.
7. **El Taller del Relojero**: engranajes (cubos que giran, G3) → espiral
   en una torre de reloj (E3) → péndulos (§6.2) → circuito F4.
8. **Islas del Cielo**: islas flotantes C4 → espina de pilares B1 →
   puentes de nubes (D3) → un globo que se ve en el fondo.

---

## 10. Las miniaturas, los % y las coronas como mundo

- **Los % se pintan en una cara del mundo** (`L.paintTop`, `L.paintSide`):
  una pared, la arena, una losa redonda, un tejado, el fondo de una
  piscina (visto al revés: un detalle bonito).
  - Letra fina, del color de la superficie un poco más oscuro.
  - Nunca flotando.
  - Nunca en algo que se mueve.
- **Una losa especial para cada %** es un buen recurso: el pedestal B8 o
  una loseta redonda (como la de Despacito, 30 %).
- **Los sellos de corona** (`L.crownEmblem`) se encienden al cogerla. La
  corona, en el respiro después de un pico (§5.3).
- **El icono del nivel**: una maqueta con su objeto héroe. Al acabar un
  nivel, pensar cuál sería su maqueta. Si no sale, al nivel le falta
  identidad (§1.7).

---

## 11. Caminos secretos y opcionales (con diamantes)

### 11.1 Lo que hace el original

- **Rutas de gemas**: desvíos más estrechos u obligados a salirse del
  ritmo:
  - The Autumn: "las gemas son difíciles porque obligan a salirse del
    ritmo y a seguir caminos más estrechos";
  - The Cathedral: 14 toques en la ruta de gemas contra 24 en la normal;
  - The Chaos: la gema 7 está en un desvío que añade una caída.
- **Atajos**: The Chaos deja hacer 5 o 3 toques donde tocan 7, pero solo
  en las partes tempranas.
- **Rutas alternas enteras**: The Mountains, al 40 %, se parte en ruta
  Montaña (muchas caídas) y ruta Bosque (saltos muy altos); The
  Adventure, Lago / Cueva.
- **Finales alternos**:
  - The War: izquierda, la paz; derecha, la bomba;
  - The Maze: girar a la izquierda en lugar de entrar a la pirámide lleva
    a un mensaje del equipo;
  - Wizard of Oz y Christmas Party: secretos por no entrar a la pirámide.
- **Gemas que se mueven** (Basketball, Romance) y **gemas por acción**
  (Chinese Garden: 4 toques al ritmo; Wizard of Oz: tocar a la lata).
- **La regla de reparto** (el informe):
  - 10 gemas;
  - 6 o 7 fáciles en el camino principal, 2 o 3 en desvíos, 1 o 2 muy
    difíciles;
  - la dificultad de las gemas crece hacia el final;
  - deben ser visibles y justas.

### 11.2 La matemática que lo hace posible en nuestro juego: el ROMBO

En nuestro zigzag, la línea siempre avanza en una de dos direcciones (por
ejemplo +X y +Z), a una velocidad que depende **del segundo de la canción,
no del sitio**. De ahí sale una propiedad muy útil:

> **Todas las escaleras (zigzags) que van del punto F al punto M tardan lo
> mismo**, porque recorren la misma distancia: |dx| + |dz|. Y si llegan
> en la misma dirección, llegan con el mismo lado de giro.

Es decir: dos rutas que salen de la misma esquina F y vuelven a juntarse
en la esquina M **llegan en el mismo segundo**, sin importar cuántos
toques tenga cada una. La música sigue en su sitio, los toques de después
de M son los mismos y el resto del nivel no cambia. **Es la bifurcación
que no rompe nada.**

Lo comprobé con `Run` (05/11/2026), saliendo a 30 studs/s:

| Ruta | Toques entre F (1,0 s) y M (4,0 s) | Dónde está a los 4,2 s |
|---|---|---|
| Normal (A) | 1,5 · 2,0 · 2,5 · 3,0 · 3,5 (zigzag de medio segundo) | (65,75; 60,25), mirando a +X |
| Desvío (B) | 2,5 (una sola esquina) | (65,75; 60,25), mirando a +X |

Las dos van **al mismo sitio y en el mismo segundo**. Las condiciones son
estas:
1. **El mismo tiempo en cada eje** entre F y M. La normal hace 3 tramos de
   0,5 s en X y 3 en Z: 1,5 s y 1,5 s. El desvío hace un tramo de 1,5 s en
   X y otro de 1,5 s en Z.
2. **Llegar en la misma dirección**, que equivale a que la paridad de
   toques entre F y M sea la misma.
3. **Sin cambios de velocidad DENTRO del rombo.** Con un `SpeedWhen` en
   medio, la prueba dio (69,75; 64,25) frente a (67,75; 66,25): ya no
   coinciden, porque la velocidad nueva cae en un eje distinto en cada
   ruta. Los `SpeedWhen` van antes de F o después de M.
4. **Sin impulsos ni caídas que cambien la altura de forma distinta** en
   las dos rutas: tienen que llegar a M a la misma altura.
5. Los cambios de rumbo (uturns) se pueden usar, pero solo si las dos rutas
   tienen los mismos (se complica: mejor sin ellos dentro del rombo).

### 11.3 Los tipos de ruta opcional (de la más fácil de hacer a la más difícil)

**R1. El rombo** (lo de arriba).
- Desde la esquina F, la ruta normal hace su zigzag. El desvío sigue recto
  más tiempo, gira una vez (o pocas) y vuelve a M.
- Dentro del rombo, vacío o agua (que no se pueda cortar camino).
- Sus toques son **otros**: más largos (las esquinas del desvío caen en
  sitios donde la música NO marca), o al contrario, más densos (el desvío
  es un zigzag apretado de corcheas mientras la normal va a negras).
- **Así es como "obliga a salirse del ritmo"** el original.

**R2. El atajo.**
- Es un rombo al revés: la normal es el camino largo y lento de toques
  fáciles, y el atajo es el zigzag apretado.
- Recompensa: un diamante, y menos toques si acierta (el que va bien de
  ritmo se arriesga).

**R3. La ruta alta.**
- Una losa de impulso (`Jump`) a un lado de la esquina F, fuera de la
  ruta normal, a la que solo se llega girando un golpe antes.
- Lanza a una terraza más alta que corre en paralelo con diamantes, y que
  acaba en una caída que devuelve a la ruta normal en M.
- La distancia en planta es la misma y el tiempo también (el salto
  conserva la velocidad horizontal).
- Regla: la caída de vuelta debe aterrizar en M a la misma altura que la
  ruta normal. Sin toques en el aire.

**R4. El diamante en el aire.**
- Un diamante sobre un hueco que solo se coge saltando por un impulso
  opcional (el impulso está a un lado; quien no lo pisa pasa por debajo
  por la ruta normal).
- Es un rombo de un solo tramo. Ya hay `airDiamonds` en `L.verify` para
  los de las caídas.

**R5. El carril paralelo** (herradura doble).
- La ruta normal hace una herradura (dos cambios de rumbo) y el desvío
  sigue recto un rato por un carril paralelo y se junta después.
- Aquí las distancias NO son iguales: el desvío es más largo o más corto.
  Solo vale si se junta en un tramo largo y recto con toques que caigan
  igual en las dos (difícil). **Mejor no; usar R1.**

**R6. El final secreto.**
- `world.finishes` admite varias metas ("tocar cualquiera es ganar").
- En el último tramo, la ruta normal entra en el túnel y, si se toca en
  un momento que la música no pide, se va por un camino que lleva a un
  segundo final (otra puerta, una vista especial, un logro).
- Las dos cuentan como completado.
- **Necesita que el dueño lo decida** (cambia el logro y la pantalla
  final).

### 11.4 Cómo diseñar una ruta opcional que sea justa

1. **Que se vea, pero que no grite.** Se ven la entrada (una losa de otro
   tono, un brillo, el diamante a la vista) y un trozo del desvío. No se
   ve entero.
2. **Que la música lo cuente.** Los toques del desvío caen en algo de la
   canción: contratiempos, un adorno, una frase de otro instrumento. Si un
   desvío obliga a tocar donde la música no dice nada, solo se puede
   memorizar: pasa a ser un desafío "de memoria", y que sea el último del
   nivel.
3. **Más difícil, de verdad.**
   - Ancho que se pisa: de 5 a 6 (la normal, de 8 a 14).
   - Información más tardía: se forma 1 s antes en lugar de 2.
   - O una ráfaga de 3 a 5.
   - Nunca más de 2 palancas a la vez (§5.1).
4. **El premio, al final del desvío**, no al principio. Así arriesgarse
   tiene precio. El diamante del desvío está en el último tercio del
   rombo.
5. **El castigo es solo el riesgo.** El que no va por el desvío no pierde
   nada (sigue la normal y llega al final). El que va y falla, muere y
   sigue desde el checkpoint.
6. **Nunca justo antes de una corona ni dentro del tramo de un checkpoint.**
   El rombo se cierra en M **antes** de la siguiente corona (si no, el
   Continuar de las dos rutas sería distinto).
7. **Las coronas, en la ruta normal**, o en los dos caminos. Los
   checkpoints, nunca en un desvío.
8. **Los % pintados, solo en la ruta normal.**
9. **Pocos.** Por nivel: 1 o 2 rombos, 1 diamante en el aire y, como
   mucho, un final secreto.

### 11.5 Cómo comprobarlo (el juez y el kit)

- El juez **ya lo acepta**: `Run.judge` repite los toques del jugador y
  mira si llega a la meta. No sabe ni le importa qué ruta tomó. Los
  diamantes se cuentan por corrida.
- **YA EXISTE (05/11/2026): `spec.branches`**, en el kit. Probado en el
  muestrario (`tools/levels/Muestrario.luau`): un desvío de ancho 7 con 3
  toques a cada golpe donde el camino va a dos. Se completa, coge su
  diamante y perdona ±0,1 s con los 8 jugadores. Se escribe así:

  ```lua
  branches = {
  	{ fork = 112, merge = 120, taps = { 114.5, 116, 117.5 },
  	  width = 6, diamonds = { 117 }, form = "float" },
  }
  ```

  Con eso, el kit:
  1. calcula el trazo B con `Run` (los toques normales hasta `fork`, los
     del desvío, y los normales desde `merge`);
  2. comprueba que B pasa por la esquina M en el mismo segundo, en la
     misma dirección y con el mismo lado que A (si no, lo dice: "el
     desvío NO CIERRA: llega desviado X studs en X y Z en Z");
  3. comprueba que dentro del rombo no hay caídas, saltos, cambios de
     velocidad ni cambios de rumbo;
  4. construye el suelo de B: sus mesetas de `width`, recortadas
     exactamente donde empieza la del camino, para que no se solapen ni
     parpadeen. Comprueba que B no pisa el camino, no lo cruza y no pasa a
     menos de 3 studs de él;
  5. pone los diamantes del desvío sobre su trazo y comprueba que no se
     cogen desde el camino;
  6. comprueba con el juez que A y B se completan, que cada uno coge lo
     suyo, que perdonan ±0,1 s y los 8 jugadores, y que no hay coronas
     ni corazones dentro del rombo.

  Falta (no se hizo): buscar un tercer camino por error (un jugador que
  toca "entre medias"). `meta.solution` guarda solo la ruta A, y al
  servidor le da igual: juzga cualquier corrida que llegue.
- **Las cajas TurnHere no pueden caer en F**: allí las dos rutas tocan de
  forma distinta, y la caja obligaría a una de ellas.
- La meseta de F tiene que servir a las dos: el que gira tarde en A sigue
  recto y entra en B. Eso es justo (es el desvío), pero tiene que poder
  sobrevivirlo: el principio de B no puede ser lo más difícil.

### 11.6 Los niveles del dueño (sus mapeos)

**"Nada se genera solo"**: en los niveles que mapea el dueño, él decide
dónde van los diamantes y si hay desvíos. Lo que sí puedo hacer es
**proponer**: marcar en su mapeo dónde cabría un rombo (tramos de 4 a 8
toques sin caídas ni saltos ni cambios de velocidad) y enseñárselo para
que elija.

---

## 12. El tutorial paso a paso (el "hilo" para mí)

Cada vez que se diseña un nivel, o una sección, recorrer esto en orden.
Cada paso tiene su salida concreta (lo que debe quedar escrito en el
cuaderno).

**Paso 0. Leer.** MANUAL (lo del dueño y la bitácora) → este estudio §1,
§2, §4 → el cuaderno del último nivel. *Salida: nada; la cabeza fresca.*

**Paso 1. La canción en secciones.** BPM, primer golpe y energía por
compás (`tools/levels/tempo/`). Partir en 6 a 10 secciones por frases (de
8 a 16 compases). *Salida: `SECTIONS` con b0/b1 y una palabra de energía
por sección (calma, crece, drop, respiro, pico, coda).*

**Paso 2. La historia.** Una frase con el viaje (§9.2). De ella, una
escena por sección. *Salida: en la cabecera del cuaderno, la frase y la
lista de escenas.*

**Paso 3. El tipo de camino por escena.** De §3, uno por escena, que
cambie en cada valle de la curva (§5.3), y nunca el mismo dos secciones
seguidas. Para cada uno, las 6 partes de §2 (soporte, superficie, borde,
entorno, llegada, salida). *Salida: en cada sección, `route.style` /
`mesa.style` y un comentario con las 6 partes.*

**Paso 4. La curva de dificultad.** Por sección:
- el ancho que se pisa;
- la densidad de toques;
- la ráfaga máxima;
- las palancas (como mucho 2).

Las coronas en los respiros de después de cada pico; el checkpoint, hacia
el 75 %. *Salida: una tabla en el comentario de `SECTIONS`.*

**Paso 5. Los toques.** De la música, o del mapeo del dueño
(`Kit.loadMap`). Las reglas de saltos y caídas (MANUAL, "Los mapeos del
dueño"). Las herraduras en pares. *Salida: `TAPS`, `FALLS`, `JUMPS`,
`UTURNS`, `SPEEDS`.*

**Paso 6. Las rutas opcionales.** Buscar tramos de 4 a 8 toques sin
caídas, saltos ni cambios de velocidad. Elegir 1 o 2 para rombos (§11).
Poner los toques del desvío en la música (contratiempos, adornos).
*Salida: `branches`, cuando el kit lo tenga; mientras tanto, apuntarlo en
el cuaderno.*

**Paso 7. Construir el camino.** `L.route()`, `L.mesas()` y los tipos
nuevos. Repasar §4.1 (lo visible frente a lo que se pisa) en cada tipo.
*Salida: el trazo corre y `L.verify` pasa SIN decorado.* Importante:
comprobar primero el camino desnudo, porque si falla con decorado no se
sabe qué lo rompe.

**Paso 8. Triggers y mecánicas.** De §6.2, como mucho una mecánica nueva
por sección, presentada en tres pasos (§5.4). Cada una, comprobada con el
juez. *Salida: `L.verify` pasa.*

**Paso 9. El objeto héroe y las capas.** Por sección, un héroe (§7.2),
la capa media en grupos y el fondo. Todo por `L.take` / `terraceFits` /
`viewClear`. *Salida: el decorado, sección a sección.*

**Paso 10. El color.** Una paleta por sección con 60-30-10 (§8). La
línea, complementaria y con contraste de valor. Lo lejano, mezclado con
el cielo. *Salida: `PAL` y `SKY`.*

**Paso 11. La vida.** Una animación de llegada distinta por sección
(§6.3), un pulso con la música, una partícula y algo que cruza el fondo.
*Salida: `form`, las `anim` del decorado, `Emit`.*

**Paso 12. Cámara, % y coronas.** `L.camera` (el encuadre con
`frameKey`), un movimiento grande por sección como mucho, `percentLabels`
y `crownEmblem`. *Salida: `CAM`.*

**Paso 13. Comprobar.** `L.verify` (y las rutas), `lune run tools/test` y
capturas de cada sección en Studio. Repasar la lista de §4.6. *Salida:
todo verde y las capturas miradas.*

**Paso 14. Apuntar.** En la bitácora del MANUAL: lo nuevo, lo que falló y
lo que dijo el dueño. Lo que sirva para otros niveles, al kit o al
catálogo. *Salida: MANUAL, README y commit.*

### La lista corta antes del commit

- [ ] ¿Cada sección tiene un tipo de camino distinto del de la anterior?
- [ ] ¿Ningún tramo tiene la ventana por debajo de ±0,08 s?
- [ ] ¿Nunca hay más de 2 palancas duras a la vez?
- [ ] ¿Lo visible es igual o más pequeño que lo que se pisa, y lo que mata
      igual o más grande que lo que se ve?
- [ ] ¿Ningún Floor ni Solid está girado?
- [ ] ¿Lo pintado va a +0,05 o más? ¿Hay caras solapadas?
- [ ] ¿Nada alto en el lado de la cámara a menos de 25?
- [ ] ¿Un héroe por sección, en el lado lejano?
- [ ] ¿La línea se ve en la captura en blanco y negro?
- [ ] ¿Las rutas opcionales se cierran antes de la corona y pasan el juez?
- [ ] ¿Bitácora y README al día?

---

## 13. Hoja de ruta del kit (lo que falta para hacer todo esto)

Por orden de lo que más cambia los niveles con menos trabajo:

**HECHO el 05/11/2026 (1 a 3)**, probado en `tools/levels/Muestrario.luau`
(un tramo de cada uno y un rombo; mirado en Studio).

1. **`route.style` nuevos**:
   - `"stones"` (C1, losas sueltas);
   - `"rails"` (A6, vías con traviesas al golpe);
   - `"racing"` (A6, pianos);
   - `"trench"` (A4, surco);
   - `"walkway"` (B4, pasarela con barandillas);
   - `"keys"` (E5, teclas).

   Cada uno con su receta de §3, con el Floor en cajas alineadas y lo
   visible más pequeño.
2. **`mesa.style` nuevos**:
   - `"pillars"` (B1, la espina con rendijas comprobadas por el juez);
   - `"island"` (C4, el cuerpo en pirámide invertida);
   - `"wall"` (B2, muralla con almenas en el lado lejano).
3. **`spec.branches`** (§11.5): los rombos con su comprobación. Es lo que
   el dueño pidió con más ganas: "agarrarlos no es tan sencillo".
4. **Escalones de verdad** (E2): que `Run`, andando sobre un suelo más
   alto dentro de REACH, suba a él. Es un cambio del juez (juego, editor y
   servidor a la vez): con todas las pruebas y avisando al dueño. Después,
   `spec.steps` en el kit: escaleras de 1,2 en 1,2, como falls al revés.
   Mientras tanto, escaleras "a saltitos" con impulsos de rise 1,6.
5. **`L.ghostLine`** (H1): líneas acompañantes de decorado.
6. **Mecánicas** (§6.2): `L.crusher` (pilar con sombra), `L.metronome`
   (cubos que emergen alternando), `L.pendulum`. Cada una con su
   comprobación con el juez.
7. **`spec.boosts`** (SpeedHere): el booster de losa.
8. **Para más adelante, si el dueño lo pide**: un teletransporte de verdad
   (un trigger nuevo `Portal` en Run, el juego, el editor y el juez) y un
   final secreto (dos metas con su logro).

---

## Anexo A. Lo visto, nivel por nivel (para buscar ideas, no para copiar)

Resumen de las hojas de fotogramas, de la wiki y del informe. Cada línea:
el tipo de camino (con su código de §3) y la idea que deja.

| Nivel | Tipos | La idea |
|---|---|---|
| All About Us | A2, G1 | senda de papel, letras recortadas; diorama de libro pop-up |
| Colorful Dream of Sky | B1, H1, C4 | la espina de pilares; carriles de colores con líneas fantasma |
| Dream of Sky | E1, F3 | terrazas de baldosas; pasillo de luz hacia una puerta |
| Faded | B1, B5, F1, F4 | columnas en el vacío; azoteas con borde de neón; circuito |
| Faded Easy Mode | F2, C1 | camino-contorno blanco; rejilla de cuadros |
| Faded Original | C1, A5 | baldosas sueltas en la calle; % en el fondo de una piscina |
| The Adventure | A3, R | dos rutas (lago y cueva) |
| The Alley | B7, D1, A2 | ¡la rama de árbol!; campo de trigo con la senda abierta |
| The Alone | A5, E4 | rampas curvas en medio tubo; cintas de luz en el aire |
| Amusement Park | B5, G | tejados, tobogán, tambores colgados; noria de héroe |
| The Autumn | A1, H2, D2 | ramas que cuelgan sobre el camino; puente trampa; peces que saltan |
| Basketball | E2, G | escalera de bloques naranja; gema móvil |
| Beach Dance | D5, C3, G2 | muelle con pista de baile; tablas sueltas en el mar de noche |
| The Beginning | A1 | ciudad celeste con cristales colgando |
| The Cathedral | B2, A5 | pasillo de baldosas hacia una puerta; murallas almenadas al final |
| Cathedral Rock | A4, E4 | muro de llamas a los lados; retícula de losas que suben |
| The Chaos | E4, H2, §6.2 | la cara inclinada; pilares que aplastan con sombra; apagón; caminos falsos; el puente que se forma |
| Chinese Garden | B2, D1 | muralla con la línea roja; engranajes de la gema 8 |
| Christmas Eve | A5, G1 | calle nevada; la mesa gigante; el trineo rápido |
| Christmas Party | G3, B5 | la cinta transportadora; tejado nevado; cubos de luz que suben |
| The Crystal | F1 | luces que siguen a la línea; cristales que brotan en abanico |
| The Desert | C1, A1 | baldosas sueltas; bloques gigantes que caen |
| Despacito | B5, A5 | tejados de pueblo; % en una loseta redonda |
| Drizzle | A2, D5 | franja clara sobre el agua con nenúfares |
| The Earth | A3, §6.2 | bordillo de cantos; bolas de demolición; la cámara que se curva |
| Earth Color Remix | F1, C5 | camino de luz en el espacio; hexágonos |
| The Easter | G1, G2 | tablero de ajedrez gigante; merienda de té |
| The End | E3, B8, F4 | espiral en la torre; pedestal; entre dientes de engranaje |
| Exodus | B3, C4 | el camino al borde del canal; bajar por la cara de una isla |
| Firework Paradise | A5, C1 | farolillos; cubos de colores sueltos |
| The First (tutorial) | A1 | la meseta-cinta verde que serpentea |
| Football | A2, I1 | la franja del césped; la línea en el marcador |
| Forgotten Haven | E5, D3 | teclas que ascienden; puentes de cuerda con faroles |
| Halloween / Puzzle | A1, I1 | casi a oscuras; laberinto visto desde arriba |
| Hip Hop Evolution | G1 | mesa de DJ y objetos gigantes al lado |
| Hollowness | B4 | pasarela entre torres; tentáculos de tinta |
| Indian Journey | A4, B3 | la acequia; el canal en el jardín; humo de colores |
| Journey | C3 | placas de hielo con un velero |
| Legend of Assassin | B2, B3, H2 | acueducto; rutas trampa; 13 toques al final |
| Loong | F2, E2 | estilo tinta; escalera de cubos en vertical |
| The Maze | H4, R6 | 42 cambios de rumbo; final secreto |
| Memory | C2, A2 | pasaderas en el río |
| Mountains | D3, E1, R | puentes colgantes; terrazas de nieve; dos rutas al 40 %; el águila que roba la gema |
| Mystery | B1, A3 | espinazo de roca sobre la lava; bosque dorado |
| Ocean | A1 | cresta submarina; peces que forman un pasillo |
| Piano | E5 | las teclas que se hunden; las cuerdas vibrando |
| Plains | C1, B7, H2 | bloques sueltos sobre el agua; la rama; gemas fuera de ritmo |
| Racing | A6, I2 | la carretera; sin camino visible; teletransportes |
| Romance | F5 | el pentagrama en corazón; gema móvil |
| Sailor's Tale | G4, I2 | la cubierta; una historia en 6 escenas |
| Samurai | D4, A3 | puente cubierto rojo; calzada de losas con faroles |
| Savanna | B6, A3 | la cornisa del cañón; senda con vallas |
| The Space | C4, B1 | la dificultad por el ancho; pasillos de una baldosa |
| Spring | A1, A2 | % pintado en el pasto con la sombra de un árbol |
| Spring Festival | D6, A5 | alfombra roja sobre el agua; negras → corcheas |
| Spring Lullaby | A3, A6, G2 | cunetas; vías de tren; tablero celeste |
| Storm / Blues | C5, B5 | baldosas con huecos; azoteas en una ciudad que gira |
| Taurus | C5, F1 | hexágonos de neón; escalera de neón |
| Third Anniversary | C4, §7.4 | ejércitos en filas; el camino por los años |
| The Time | F3, A1 | túnel con anillos; relojes y engranajes |
| Ugly Duckling | C2 | río con troncos; cisnes de origami |
| Valentines | D5 | muelle sobre un mar de nubes |
| Video Game | H1, F1 | dos líneas en la rejilla; museo de etiquetas |
| Wandering | C1, C4 | losas blancas sueltas; pirámide con cascadas |
| The War | A5, R6 | trincheras; dos finales |
| The West | A5 | calle con la línea de puntos |
| The Winter / House | A4, E2 | canal hundido en la nieve; escalera entre hielo |
| Wizard of Oz | A3, H1 | baldosas amarillas; líneas acompañantes; gema por acción |
| Zen Garden / The China | A2, D1 | arena rastrillada; puentecito en el vacío |

(R = ruta alterna; R6 = final secreto; §6.2 = la mecánica en su receta.)

## Anexo B. Fuentes

- `Informes de GROK/informe-dancing-line.md`: §3 (reglas), §4 (tabla de
  niveles), §5 (fichas: gimmicks, trampas, gemas) y §10 (antipatrones).
- Las hojas de contacto de las imágenes de Grok: fotogramas, wiki,
  marcadores y miniaturas (~800 imágenes).
- Nuestro código: `Run.luau` (el juez), `Stage.luau` (las animaciones y
  `Stage.judge`), `LevelData.luau` (los atributos), `tools/lib/LevelKit.luau`
  y `LevelProps.luau`.
- La prueba del rombo: un script de Lune de usar y tirar con `Run`
  (05/11/2026); el resultado está en §11.2.

---

## 14. The Winter, de principio a fin (visto en video el 11/11/2026)

**Por qué.** El dueño, tras ver Ruta de Ámbar con modelos: "tener buenos
modelos y objetos es genial, pero ponerlos a lo loco o sin sentido o
repetir el mismo muchas veces, no hace nada... no deja de ser repetitivo...
existen variaciones y transiciones en el gameplay. Un buen nivel que hace
esto es The Winter: pese a que sea un camino sencillo, este sube y baja, se
va transformando, los obstáculos aparecen con el ritmo y no es predecible
solo visualmente; es una excelente ejecución de principio a fin."

**Cómo se miró.** El video de Benztar (YouTube, OJfN6asIT0A), con un
fotograma cada 2,8 s del segundo 12 al 104 (el nivel empieza en el 12; el
final, del 104 al 125, no se pudo capturar entero: se vio su primer
fotograma). La tabla del informe (§16.1) venía de la wiki y nadie la había
medido contra el video; esto sí está visto.

### 14.1 Lo que pasa, escena a escena (segundos del video)

| Seg. | El terreno de la senda | Alrededor | Cámara |
|---|---|---|---|
| 12-24 | Un canal entre DOS FILAS de cubos de hielo pegados a la senda, que salen alternando lados al golpe | Un árbol seco; todo blanco | Cerca, inclinada |
| 26-37 | La senda sale a campo abierto: una cresta elevada sobre una ladera de nieve; un momento de meseta ancha con reborde | Casi vacío; pocos bloques altos lejos | Se aleja; el mundo se ladea |
| 40-52 | Vuelven los cubos pegados, ahora entre PILARES que empiezan a crecer | El primer color: un pino con base verde. El dibujo de la corona, en un bloque más adelante | Media |
| 54-72 | La senda va MUY ALTA por una cresta estrecha entre pilares como rascacielos | Empieza a nevar | Baja y hacia delante: mucha profundidad |
| 73-78 | De golpe, vacío: la senda con dos rieles blancos en la nada | Nada | Lejos; respiro |
| 79-88 | Una escalera de mesetas anchas, a distintas alturas | Pinos; los pilares se quedan atrás | Media, girada |
| 90-100 | Una REJILLA de cubos pequeños hasta el horizonte, con la senda abierta en medio | La rejilla pasa de blanco a verde claro, como una ola | Casi cenital |
| 101-fin | Prado de losas verdes; la senda se aclara | Flores rosas grandes | Baja, cerca |

### 14.2 Lo que hace bien (y nosotros no)

1. **Ocho terrenos en 107 segundos: uno cada ~13 s.** Y no cambia el
   decorado: cambia LA SENDA Y SU SUELO. Canal entre cubos, cresta en
   ladera, cresta entre rascacielos, rieles en el vacío, escalera de
   mesetas, rejilla, prado. Ruta de Ámbar tiene 7 secciones, pero casi
   todas son "meseta alargada con cosas a los lados".
2. **Un solo vocabulario: el cubo.** Cubos pequeños en fila, cubos altos
   como pilares, cubos en rejilla. No hay 17 objetos distintos: hay UNO,
   a distintas escalas y ordenado de formas distintas. El árbol, el pino y
   las flores aparecen una vez cada uno y por eso significan algo (otoño
   que se va, invierno, primavera). Nosotros pusimos vasijas, pozos,
   puestos y faroles repartidos por turnos: eso es "a lo loco".
3. **Lleno y vacío se alternan.** Tras el cañón de rascacielos y la nevada
   (lo más denso), viene la nada con dos rieles. El vacío hace que lo
   lleno pese. En Ruta de Ámbar todo tiene la misma densidad.
4. **La cámara es parte del nivel.** Cambia de distancia, de inclinación y
   de altura en cada escena: cerca al empezar, lejos en campo abierto,
   baja y hacia delante entre rascacielos, cenital en la rejilla. La
   nuestra es casi la misma de principio a fin.
5. **Una sola transformación, larga, es la historia:** del final del otoño
   (el árbol seco) al invierno más duro (la nevada entre torres) y a la
   primavera (la ola verde, las flores). No hay "escenas sueltas".
6. **Una paleta hasta el final.** Todo es blanco y azul pálido durante 90
   segundos; el verde llega como premio y como ola. Nosotros cambiamos de
   paleta en cada sección, y entonces ninguna pesa.
7. **Lo que aparece, aparece al golpe y pegado a la senda.** Los cubos
   salen a un lado y a otro justo donde va la línea: son metrónomo y, a la
   vez, lo que estrecha o tapa. No se puede jugar solo mirando.
8. **La senda cambia de altura** (sube y baja) y de ancho (canal, meseta
   ancha, cresta estrecha, con rieles).

### 14.3 Cómo se traduce a nuestro juego

Con lo que ya hay:
- Terrenos distintos por escena: los estilos del kit (canal `trench`,
  cresta estrecha, `pillars`, `stones`, `walkway`, mesetas anchas) más dos
  que faltan: **filas de cubos pegadas a la senda que salen al golpe** y
  **rejilla de cubos** con la senda abierta en medio.
- Lleno y vacío: quitar todo el decorado en una escena (solo la senda).
- Cámara por escena: claves de `L.camera` con distancia, altura y giro
  distintos (hoy `L.frameKey` las iguala todas: darle una excepción).
- Una ola de color: `tint` por canal o por cercanía.
- Obstáculos al golpe: sólidos por tiempo (el juez ya los entiende).

**Subir andando: HECHO el 11/11/2026.** La línea ya sube y baja escalones
de hasta 1,5 (`Run`, "ESCALONES"), y el kit hace rampas con
`spec.steps = { { b0, b1, rise, every } }`. Lo que dice §3 (E2) y §4.1
sobre que "andando no se sube ni se baja nada" ya no vale: una rampa es
una fila de escalones bajos.

### 14.4 La regla que sale de aquí

Antes de poner un objeto: **¿qué cuenta?** Si no cuenta nada, no va. Un
nivel se diseña como UNA transformación con 6 a 8 terrenos, un vocabulario
de una o dos formas, una paleta con un solo cambio grande, y lleno y vacío
alternados. Los modelos son para los 3 o 4 momentos que significan algo.

---

## 15. The Desert, de principio a fin (visto en video el 11/11/2026)

**Por qué.** El dueño, tras jugar Ruta de Ámbar rehecha: "el camino mejora
pero no deja de ser lo mismo. Vas a ver el video de El Desierto de Dancing
Line y otros niveles y vas a escanearlos para seguir aprendiendo". Video
de Benztar (YouTube, hoIPU6T8ynA, panorámico), un fotograma cada 4 s del
segundo 12 al 128. El final (la pirámide, 130-150) no se capturó.

### 15.1 Escena a escena (segundos del video)

| Seg. | El suelo de la línea | Alrededor | Cámara |
|---|---|---|---|
| 12-20 | Un PLANO liso enorme: la línea dibuja sobre él, sin senda marcada | Púas y pirámides gigantes inclinadas, lejos | Baja, con horizonte |
| 24-32 | El mismo plano; a los lados brotan CONOS verdes al ritmo | Campos de cubitos al fondo | Igual |
| 36-44 | Un MONTÍCULO de bloques (una duna de escalones) por cuya cresta va la línea | Pilares cortos | Más cerca |
| 48 | Una RAMPA lisa (un plano inclinado) con el 10 % pintado | Nada | Ladeada |
| 52-60 | LOSAS sueltas giradas 45°, flotando sobre un vacío más claro | Brotes verdes que crecen | Casi cenital |
| 64-76 | NADA: un plano en la bruma, solo la línea y polvo | Nada | Lejos |
| 80 | APAGÓN: pantalla negra, solo se ve la línea roja | — | — |
| 84-108 | OTRO MUNDO: suelo verde menta, bloques magenta gigantes, la línea NEGRA, cubos azules | Todo cambia de color a la vez | Cerca, girada |
| 112 | Vuelve el amarillo: una pirámide grande | — | Baja |
| 116-128 | Un plano a FRANJAS horizontales que la línea cruza | Nada | Cenital |

### 15.2 Lo que enseña (además de lo de The Winter)

1. **La línea es la protagonista, no la senda.** En más de la mitad del
   nivel NO hay "camino elevado": hay un plano liso, o losas, o franjas, y
   lo que dibuja el recorrido es la estela. Nosotros ponemos SIEMPRE una
   meseta alargada con su senda crema: por eso "no deja de ser lo mismo"
   aunque cambie lo de alrededor.
2. **Un solo color durante un minuto.** Todo es amarillo: suelo, cielo,
   formas. La línea roja es lo único distinto. Es más radical que nuestra
   "paleta cálida".
3. **Diez suelos en dos minutos**, y ninguno es un decorado: plano, plano
   con conos, montículo, rampa, losas giradas, bruma, negro, mundo
   invertido, pirámide, franjas.
4. **Un gran golpe de efecto a mitad:** el apagón y, al volver, el mundo
   con los colores cambiados (magenta, menta, línea negra) durante 25 s.
   Luego regresa. Es un SUCESO que nadie espera, y es el recuerdo del
   nivel.
5. **Formas enormes y pocas** (púas, pirámides, bloques gigantes), no
   muchos objetos pequeños.
6. **Lo que brota al ritmo es abstracto** (conos, brotes): no hace falta
   que sea un objeto reconocible.

### 15.3 Lo que cambia para nosotros

- Hacen falta suelos que NO sean "meseta alargada": un plano ancho donde
  la línea va libre (con el vacío solo en los bordes lejanos), una duna
  de bloques, un campo de losas giradas, un plano a franjas.
- Hace falta un SUCESO grande por nivel (un apagón con cambio de mundo, o
  algo de ese peso), no solo cambios suaves.
- Menos objetos y más grandes.
- Pendiente de ver: The Plains, The Mountains, The Chaos.

---

## 16. Más niveles vistos en video (11/11/2026)

**Por qué.** El dueño: "como veo que leyendo niveles es la forma que más
avanzas, busca en YouTube unos 7 niveles más y los escaneas completamente".
Y un aviso: "estás copiando algunas ideas literalmente de los niveles que
investigas; la idea es implementar su lógica y dinámicas". De cada nivel
se apunta la LÓGICA (la forma, los ritmos de cambio), no el recurso.

### 16.1 The Plains (Benztar, E1PrMgnR_cs; 24 fotogramas, 12-138 s)

| Seg. | Suelo | Qué pasa |
|---|---|---|
| 12-23 | Senda clara entre parcelas de trigo, con bordillo de piedras | El tema A |
| 28-45 | Sobre el AGUA: un puente fino; losas amarillas flotando | Episodio B (vacío) |
| 50-61 | Las parcelas otra vez, vistas desde más alto: un mosaico de terrazas | A, variado |
| 67-78 | Tormenta de cubos naranjas que vuelan; torres altas | Episodio C (lo más lleno) |
| 83-89 | El mosaico otra vez | A, breve |
| 94-105 | Agua otra vez, con esquirlas verdes volando; la senda es solo una cinta | B, variado |
| 111-127 | Un prado en terrazas concéntricas (curvas de nivel), árboles, flores | D (calma) |
| 133 | La pirámide | Final |

**La lógica: un RONDÓ.** Un tema (los campos) que VUELVE tres veces, cada
vez desde otra altura o con otro detalle, y entre vuelta y vuelta un
episodio que contrasta (el agua vacía, la tormenta llena). El jugador
reconoce "ya estuve aquí, pero ha cambiado". Los dos episodios de agua son
los respiros, y están a los dos lados del clímax.

Lo que esto dice de Ruta de Ámbar: sus 8 escenas son todas distintas y
ninguna vuelve; no hay un "hogar" al que regresar cambiado.

### 16.2 The Mountains (Benztar, tBfK5xjmwcU; 24 fotogramas, 12-125 s)

| Seg. | Suelo | Qué pasa |
|---|---|---|
| 12-35 | Prados verdes con peñas grises y arbustos; la senda, amarilla | El valle |
| 40-63 | Un arroyo corre junto a la senda; la roca gris crece y va cerrando: del prado solo quedan retazos sobre la senda | La garganta |
| 68-97 | De golpe, nieve: bloques blancos; la LÍNEA pasa a azul | La cumbre |
| 103 | Una gran escalinata ancha hasta una torre | El momento |
| 108-125 | Una cresta estrecha entre nubes que pasan | El final |

**La lógica: UN SOLO VIAJE con dirección** (hacia arriba). Cada escena es
consecuencia de la anterior: el mundo se va endureciendo y estrechando. No
hay escenas "sueltas"; hay una pregunta ("¿a dónde sube esto?") que se
contesta al final. El color de la línea cambia cuando cambia el mundo.

### 16.3 The Chaos (Benztar, LWCXHy50inA, panorámico; 16 fotogramas, 12-128 s)

| Seg. | Suelo | Qué pasa |
|---|---|---|
| 12-45 | Un suelo de cubos revueltos e inclinados; la senda es una grieta oscura | El desorden |
| 53 | Una placa lisa y clara con líneas rojas paralelas | El único momento de ORDEN |
| 62-70 | Vigas que salen disparadas en abanico; la senda va por vigas finas | Crece |
| 78-103 | Púas y pilares gigantes en radios | Crece más |
| 111-128 | Todo converge a un punto de fuga; más oscuro | El final |

**La lógica: ESCALADA dentro de una sola paleta.** La tensión no sube por
cambiar de color ni de tema: sube porque LA MISMA forma se hace más grande
y se mueve más (cubo → viga → púa). Y en medio hay un único contraste, el
contrario exacto del tema (orden en mitad del caos), que hace que lo demás
pese.

### 16.4 The Piano (Benztar, U8YT1HAWebY; 12 fotogramas; dura ~75 s)

Teclas por fuera (19-36) → el interior, con las cuerdas en radios (44-70)
→ teclas otra vez (78-87).

**La lógica: UN OBJETO ES EL MUNDO, visto desde dos sitios.** Forma A-B-A.
No hace falta más de una idea si se enseña por fuera y por dentro.

### 16.5 The Autumn (Benztar, V5iEfPWRSds; 12 fotogramas, 12-105 s)

Suelo de losas cuadradas amarillas y naranjas con arbustos oscuros en las
esquinas (12-31) → ramas secas grandes que cruzan POR ENCIMA de la senda
(40-68) → un vacío con hojas cayendo (77) → el suelo ya es verde (86-95).

**La lógica:** (1) una **deriva lenta** de color durante todo el nivel (de
amarillo a verde), sin cortes: se nota al final, no en ningún momento. (2)
Una **capa por encima**: cosas entre la cámara y la línea que dan
profundidad y tapan un poco. (3) Los obstáculos marcan las ESQUINAS: dicen
dónde girar.

### 16.6 The Ocean (Benztar, 11CzBKg6Txg; 12 fotogramas, 12-94 s)

Fondo marino casi negro, la línea naranja (12) → una ballena pasa por
encima (21-30) → un pecio (39) → una raya enorme, vista desde arriba (48) →
haces de luz y delfines (57) → un bosque de algas, la senda ancha (67-76)
→ un arrecife LUMINOSO (85-94).

**La lógica:** (1) cada escena la marca **un ser enorme que pasa**, no un
obstáculo: es un suceso que se mira. (2) **De la oscuridad a la luz**: el
nivel entero guarda el color para el final. (3) La línea es lo único
cálido en un mundo frío.

(No se pudieron ver The Crystal ni The Storm: sus enlaces no abren.)

### 16.7 Lo que tienen en común los ocho niveles vistos (la lógica, no los recursos)

| Principio | Cómo lo hace cada uno |
|---|---|
| **Una sola idea de viaje** | Winter: una estación que pasa. Mountains: subir. Ocean: de lo hondo a la luz. Plains: volver a casa cambiado. Chaos: cada vez más. |
| **El suelo cambia cada 10-15 s** | Siempre: es la senda la que cambia, no el adorno. |
| **Un solo vocabulario de formas** | Winter el cubo; Chaos el cubo que crece; Piano la tecla; Desert la pirámide. |
| **Contraste, una vez** | Chaos: el orden. Desert: el otro color. Winter: el vacío. Plains: el agua. Autumn: el claro. |
| **El color se guarda** | Uno o dos tonos casi todo el nivel; el cambio grande llega tarde y es un premio (Winter, Ocean) o una sorpresa (Desert). |
| **La cámara cuenta** | Cerca al empezar, lejos en lo abierto, baja en lo alto, cenital en lo plano. |
| **Algo que se mira** | Un ser o una forma enorme que pasa o aparece (ballena, torre, pirámide). |
| **Forma musical** | Rondó (Plains), A-B-A (Piano), escalada (Chaos), viaje (Mountains, Ocean), transformación (Winter). |

### 16.8 Cómo usarlo SIN copiar (lo pidió el dueño)

De cada nivel se toma la PREGUNTA, no la respuesta:
1. ¿Cuál es el viaje, en una frase con dirección? (subir, bajar, volver,
   crecer, amanecer).
2. ¿Cuál es la forma única del nivel, y de cuántas maneras se ordena?
3. ¿Qué forma musical tiene? (¿vuelve algo? ¿escala? ¿se transforma?)
4. ¿Cuál es su contraste, y dónde va?
5. ¿Qué color se guarda, y para cuándo?
6. ¿Qué se mira en cada escena?
7. ¿Qué hace la cámara en cada escena?

Y las respuestas salen del TEMA PROPIO del nivel. En Ruta de Ámbar copié
respuestas: el apagón con mundo de otro color (The Desert), el plano con
bloques al golpe (The Desert / The Winter), la rejilla con ola de luces
(The Winter). Hay que cambiarlas por respuestas del desierto y la
caravana: por ejemplo, el contraste puede ser una tormenta de arena que lo
borra todo, el vacío puede ser el mediodía sin sombra, lo que se mira
puede ser la caravana que te acompaña y a la que adelantas y vuelves a
encontrar (un rondó), y el color guardado, el primer verde del oasis o las
luces del campamento al llegar.
