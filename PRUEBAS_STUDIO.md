# Lista de pruebas en Studio

Todo esto se hizo en la nube sin poder abrir Studio. Las pruebas
automáticas pasan (308), pero hay que verlo con los ojos. Ve marcando
[x] y anota lo que falle, con captura si puedes; luego se lo pasas a
Claude.

**Antes de empezar:** en la carpeta `dancing-line` ejecuta
`rojo serve default.project.json`, abre tu .rbxl, Rojo → Connect y dale a
Play. En Output debe salir `[Pruebas] 308/308 bien` (solo con
`Config.runTests = true`). En "Game Settings → Security" activa "Enable
Studio Access to API Services" (sin eso no se guarda nada).

> **Probado el 01/10/2026** (jugando el juego publicado, no en Studio: el
> PC del dueño no aguanta Play). Lo que falló está arreglado y anotado en
> `dancing-line/README.md`, sección "El lobby".

## 000000000000000000000000000000. Ruta de Ámbar con modelos de verdad (11/11/2026)

- [ ] ANTES DE NADA: guarda el place (Ctrl+S). Los modelos nuevos viven solo
      dentro del place, en ReplicatedStorage > Prefabs.
- [ ] Junto a la senda hay objetos de verdad en balcones: cactus con flores,
      vasijas, carga, puestos, pozos, ruinas, faroles. Ninguno tapa la línea
      ni se mete en otro.
- [ ] Se ven los grandes al pasar: campamento y globos al alba, el zorro de
      piedra en el cañón, camellos, palmerales, el templo y el observatorio
      en las ruinas, un barco cruzando el abismo en los pilares, el faro de
      noche.
- [ ] Al coger una corona, su dibujo se enciende MÁS ADELANTE, a la vista.
- [ ] El cubo ya no da vueltas en el aire.

## 00000000000000000000000000000. Ruta de Ámbar con caminos distintos (06/11/2026)

- [ ] El cañón es un desfiladero: la senda va entre muros de roca (bajos del
      lado de la cámara) y las piedras caen al ritmo encima de los muros.
      Que los muros no tapen la línea.
- [ ] En el oasis, a un lado de la senda, sale un camino de losas de
      terracota: es un desvío secreto. Si giras a cada golpe, te lleva por
      las losas, coges un diamante (solo está ahí) y vuelves a la senda sin
      perder el ritmo. Prueba ir por la senda y también por el desvío.
- [ ] Las ruinas van por lo alto de una muralla con almenas al fondo y un
      murete bajo delante.
- [ ] Los pilares del clímax son pilares sueltos (sin camino encima): suben
      uno a uno y se caen detrás. Saltar de uno a otro no hace caer la línea.
- [ ] Primera Luz y Senda de Escarcha: se arregló un fallo viejo en los
      tramos cortados por un salto (eran 2 y 1). Deberían jugarse igual que
      antes.

## 0000000000000000000000000000. La Fragua, tu mapeo hecho nivel (06/11/2026)

- [ ] Sale cuarta en el menú de niveles, con "Powerful Engine".
- [ ] Los giros caen donde los tocaste al mapear (es tu mapeo tal cual).
- [ ] En lo rápido el camino es ancho: cuesta pero no es "al fotograma".
- [ ] La erupción del volcán en tu silencio de los 42 s, con la caída en
      cascada; los saltos de los géiseres; el gran salto de los 96 s.
- [ ] El selector de líneas ya sale en el celular (Línea, en la plataforma).
- [ ] La cámara: la línea en el centro y se ve poco de lo que viene.

## 000000000000000000000000000. Segunda vuelta y herramientas del dueño (06/11/2026, noche)

- [ ] Al entrar a un nivel, el camino de la salida ya está formado (no sale
      todo de golpe al tocar). La plataforma: pedestal con aro de luz, luces
      girando; baja suave al primer toque.
- [ ] Guía y Línea abajo a la derecha. Línea abre TUS líneas y accesorios
      (4 pestañas); al tocar una, la línea de la plataforma cambia.
- [ ] Ya no se ve el horizonte ni lo de muy lejos; el juego va más fluido.
- [ ] Los niveles cuestan más (contratiempos, ráfagas) y cada tramo es
      distinto.
- [ ] Sin sonido al recoger ni al morir. Diamantes como gemas talladas;
      coronas con puntas y perlas, girando.
- [ ] El final: una hilera de arcos que se levantan y una luz al fondo.
- [ ] (Solo tú) En la plaza, "Mapear": elige canción, mapea, guarda. Dime
      el nombre del mapeo y lo convierto en nivel.
- [ ] (Solo tú) "Dueño": volar, rápido, y "Sacar" a un jugador (dos toques).

## 00000000000000000000000000. Niveles de cine (06/11/2026, tras jugar los tres)

- [ ] Al entrar a un nivel la línea está ARRIBA en una plataforma; el primer
      toque la baja (con un rebote y polvo); el segundo empieza la canción.
- [ ] La línea nunca va lenta en ninguno de los tres niveles.
- [ ] Al caer o aterrizar de un salto: caída más suave, anillo y polvo al
      tocar el suelo; en el aire el cubo rueda.
- [ ] Los % se ven grandes pintados en terrazas (arriba o en su cara), con
      letra fina del color de la piedra.
- [ ] Al coger una corona, una luz dorada vuela a la corona dibujada en una
      terraza cercana y la enciende. Al reintentar vuelven a estar apagadas.
- [ ] Los árboles y cosas de las terrazas salen al acercarte; las montañas
      lejanas suben de la bruma; en partes con energía algunos laten.
- [ ] Sucesos: globos al amanecer (Primera Luz), arcos de roca (Ruta de
      Ámbar), faro, icebergs y fogatas (Senda de Escarcha).
- [ ] El final: la línea entra en un túnel en una montaña y sigue sola hasta
      perderse; luego sale la tarjeta.
- [ ] Ya no salen textos de guía en los niveles.

## 0000000000000000000000000. Senda de Escarcha, el tercer nivel (06/11/2026)

- [ ] En el menú de niveles sale tercero, mundo Nieve, con su canción
      ("Glitter Pulse Parade") que va AL GOLPE de los giros.
- [ ] El camino es una senda de color (menta, lila, rosa) sobre mesetas de
      nieve, y se ve bien en todas las partes.
- [ ] Los CAMBIOS DE RUMBO: a veces el camino gira dos veces al mismo lado;
      tocando donde gira el camino, la línea lo sigue. La cámara gira con
      él, suave (no de golpe, no marea).
- [ ] La herradura (hacia el 50 %) se entiende y se puede pasar.
- [ ] El lago con losas de hielo, témpanos y cabañas; la ventisca con nieve
      cayendo y saltos; la cumbre rosa con cristales que laten y el hielo
      que se cae detrás; la aurora de noche con cintas de luz y faroles.
- [ ] En el editor, la categoría nueva **Nieve** (abetos, cristales,
      cabaña con ventana encendida, farol, ciervo...).

## 000000000000000000000000. Primera Luz y la pantalla de niveles (05/11/2026)

- [ ] Al darle a Jugar sale la pantalla nueva: maqueta del nivel girando
      sobre su isla a la izquierda, ficha a la derecha (nombre, frase,
      estrellas, duración, BPM, tu marca, diamantes, coronas, récord,
      créditos). JUGAR, Guía y Línea funcionan; ← → y Enter también.
- [ ] En el móvil se ve entera (se escala) y los botones se pueden tocar.
- [ ] La línea va más rápida y ligera (¿como el original?), y al caer en
      la cascada la caída es suave, no un desplome.
- [ ] El camino es estrecho y va elevado sobre terrazas, colinas, cañones
      con agua y mesetas; se forma delante de ti distinto en cada parte
      (sube, cae del cielo, llega de los lados).
- [ ] La noche se lee (azul, no negra); el lago acaba en la cascada y no
      tapa la caída; amanece en los campos y es de día en el huerto.
- [ ] Se puede completar; los textos explican a girar al ritmo.
- [ ] (2ª vuelta) Al entrar: el nivel a pantalla completa, Guía y Línea
      finos abajo, "toca para jugar" y ← para volver. Al tocar empieza
      enseguida (sin 3-2-1) y no se ve nada encima mientras juegas, salvo
      la pausa.
- [ ] Al acabar: mundo oscurecido, nombre, coronas, %, barra, diamantes y
      botones de contorno. Reintentar vuelve a "toca para jugar".
- [ ] El muelle del lago sale del agua (no cae del cielo); se ven ovejas
      cruzando los campos y un ave volando junto a la línea.

## 00000000000000000000000. Las zonas de animales, ordenadas (fase 8, 04/11/2026)

> **Revisado por el dueño el 04/11/2026: "se ve bien".**

- [ ] Recorre las ocho zonas: ¿se ven ordenadas, sin flores, setas ni
      piedrecitas sueltas por el suelo, y con colores apagados que casan
      con el campamento (ni chillones ni grises)?
- [ ] Otoño: nada dentro del arroyo (ni faroles, ni bancas, ni árboles);
      el camino lo cruza por su puente. La cabaña es de troncos y pizarra,
      con porche y ventanas con luz, y mira al camino; la tienda del
      campamento es de lona (no morada).
- [ ] Granja: la casa de campo nueva mira al camino; el silo es de chapa
      gris a cubitos (no un cilindro); pacas de heno cuadradas; el
      espantapájaros de cubos.
- [ ] Bambú: la pagoda de revoque con tejados de pizarra; el torii y los
      faroles bien de frente al camino.
- [ ] Selva: la cascada mira a su laguna. ¿Se ve demasiado vacía?
- [ ] Oeste: el depósito de agua de duelas con aros. Desierto: las jaimas
      de lona miran a su fogata y el portal de los noobs no está tapado
      por una duna. Sabana: acacias con ramas y copa plana. Invierno:
      iglús de bloques de nieve (no bolas).
- [ ] Los portales de los noobs: de piedra, sin gemas de neón; los noobs
      siguen saliendo y entrando por ellos.
- [ ] Las bancas de las zonas son las de nogal y hierro del parque.
- [ ] ¿Va más fluido al entrar en las zonas? (Pesan un tercio menos.)

## 0000000000000000000000. Escenario, cúpula, túneles, tienda y top 3 (04/11/2026)

- [ ] El escenario es de madera y pizarra con piano, batería y
      contrabajo; la pista de tablones brilla suave al ritmo; la prueba
      de canción delante del escenario sigue abriéndose.
- [ ] La cúpula: contrafuertes de piedra, portales con arco en cada
      puerta (se pasa por ellos), ventilas, linterna con cupulita y la
      lámpara de araña sobre la plaza. ¿Va fluido?
- [ ] Ya no hay línea dando vueltas a la plaza.
- [ ] En el bosque hay tres túneles; cada rato sale una línea (o un
      personaje) de uno, hace su zigzag por el rastro de tierra y entra en
      el otro. No atraviesa nada.
- [ ] Tienda: las vitrinas, el destacado y la pasarela tienen su placa en
      el mueble con nombre, rareza y precio; ya no flota ningún cartel.
      "Ver en la tienda" sigue apareciendo al acercarse.
- [ ] Top 3: podios separados, cada uno con su atril (puesto, nombre y
      puntos) y su foco; sin carteles sobre las estatuas.

## 000000000000000000000. Jardines, roca de los amigos y bancas (04/11/2026)

- [ ] La fuente: patio de adoquines, pilón octogonal de piedra, agua
      oscura, chorro suave, jardineras de madera, faroles y bancas.
- [ ] El merendero: claro de tierra, dos mesas de picnic (se puede subir
      y sentar en los bancos), parrilla con brasas y humo, luces cálidas.
- [ ] El molino: patio de tierra, girasoles con cerca, pacas y carretilla.
- [ ] La roca de los amigos: piedra clara cálida con la puertecita; los
      amigos siguen saliendo y entrando por ella.
- [ ] Todas las bancas del parque son de nogal con patas de hierro y los
      amigos se sientan bien en las suyas.

## 00000000000000000000. El lobby campamento: cielo, lago, pasto y caminos (04/11/2026)

> **Revisado por el dueño el 04/11/2026: "va bien".**

- [ ] Es de tarde casi noche (sol bajo, cielo anaranjado arriba azul), sin
      sol de dibujo con rayos.
- [ ] En el cielo solo hay nubes de cubos rosadas/malva, lejos, y dos
      bandadas de pájaros oscuros. Nada de mariposas, líneas de neón ni
      pájaros de colores. Ya no aparecen remolinos blancos de viento.
- [ ] Todo el suelo del parque tiene el pasto de Roblox (como en las
      zonas), y no atraviesa caminos, plazas ni suelos de las salas. Si se
      ve demasiado alto: en Studio, Terrain → la casilla Decoration (y el
      largo del pasto, si tu Studio lo enseña).
- [ ] El pasto queda al ras de los caminos (ni hundidos ni flotando).
- [ ] Solo hay pinos, de varias formas y verdes (altos, anchos, jóvenes,
      de copa plana).
- [ ] LA CÚPULA: de vidrio, con costillas de madera, aros de latón y una
      linterna arriba; por fuera del seto; en cada puerta de zona un portal
      abierto por el que se pasa. ¿Va fluido dentro?
- [ ] Los caminos son de losas de piedra y llegan enteros hasta cada
      puerta de las zonas; ningún pino tapa una puerta.
- [ ] EL LAGO está pasada la avenida (noreste, entre la sabana y el
      invierno): agua de verdad, honda, se puede nadar; muelle con
      faroles, caseta del pescador, barca y patos. Pescar en la punta del
      muelle funciona (el corcho cae al agua).
- [ ] La Lluvia de notas está donde estaba el lago viejo y funciona.
- [ ] Los rincones de acampada (fogata, tiendas, troncos) se ven bien.

## 0000000000000000000. Robux: pases y productos ya a la venta (03/11/2026)

- [ ] En la tienda Premium ya no pone "Pronto": VIP (299), Pack Premium
      (249), Tu avatar corriendo (199), Notas x2 (49), Suerte x3 (39) y
      500/1500/5000 notas (59/149/399).
- [ ] Una compra de prueba en Studio (no cobra) da lo que dice: el pase
      se nota (título, notas x1,5, avatar corriendo...) y las notas llegan.

## 000000000000000000. El gran rediseño, fases 1 y 2 (03/11/2026)

- [ ] Con un personaje 3D, al girar NO hace ninguna animación (ni se
      inclina, ni escupe fuego): solo corre, cae y salta.
- [ ] En la tienda las fichas de personajes ya no dicen "3D".
- [ ] No hay sección de Estelas. Las líneas salen por familias (Clásicas,
      Neón, Metales y piedra, Cristal, Rayas, Degradados) y cuestan poco.
- [ ] Al elegir una línea o un adorno, la vitrina lo enseña DE CERCA y
      grande (se puede girar y acercar). Las rayas y degradados se notan.
- [ ] Los adornos se ven bien en el juego, del tamaño justo: sombreros,
      auriculares, gafas, orejas, flor, antena, alas, corona; y los que
      flotan: corchea, estrella, diamante, vinilo, halo, pez.
- [ ] Si tenías un diseño que se quitó (Eléctrica, Tóxica, Cubo, Órbita,
      Gorro, estelas de logro), tienes su reemplazo.
- [ ] Al entrar sale primero el aviso de luces fuertes (se puede saltar
      tocando), luego la carga de noche con montañas y la línea; al
      terminar NO entra sola: hay que pulsar ENTRAR (o tocar/tecla/mando).
- [ ] La bienvenida es la de cine (franjas, BIENVENIDO, tu nombre, la
      línea con pulsos) con un sonido acústico, no el avatar saludando.
- [ ] La música del lobby es guitarra/jazz tranquilo. ¿Te gustan los 6
      temas? Dime cuáles cambiar. Abrir ventanas ya no hace "pop".
- [ ] La interfaz ya no es pastel: botones burdeos, terracota, latón,
      verde azulado, azul, ciruela, coral y carbón, con letra Gotham; los
      menús oscuros y cálidos. ¿Se lee todo bien? ¿Algún texto no cabe?
- [ ] La tienda parece una cabaña (madera y pergamino), sin blanco.
- [ ] Los árboles del parque son de cubitos, el césped de un verde más
      cálido y las flores menos chillonas: ¿combina todo?
- [ ] Los animales del mapa son de cubitos (como Morita): se mueven, montan
      y hacen sus tareas igual que antes. ¿Cuáles quieres más trabajados?
- [ ] La plaza: piedra, adoquines, vinilo burdeos, arcos de madera en cada
      calle con su letrero (TIENDA, ESCENARIO...), guirnaldas de bombillas
      y bancos. El Salón de la fama oscuro con mármol y latón, el podio de
      oro, plata y bronce. Farolas nuevas de hierro con farol ámbar.
- [ ] En el lobby, la TIENDA es una cabaña de madera grande con porche,
      chimenea con humo, faroles y letrero; dentro, hogar encendido,
      estanterías, mostrador con el tendero, el destacado en una vitrina
      redonda pequeña y 8 vitrinas. La pasarela de líneas está a la
      izquierda del camino y las líneas son pequeñas. ¿Se entra bien?
- [ ] Zorro, Pingüino, Colibrí, Oso Polar, Fantasmita y Rey Slime son de
      cubitos (como Morita) y se mueven bien; su foto en la tienda es la
      nueva.

## 00000000000000000. Iconos propios y fotos de personajes (03/11/2026)

- [ ] Las pastillas de la plaza (Tienda, Perfil, Editor...) muestran los
      dibujos nuevos (pegatinas pastel con contorno), no emojis.
- [ ] En la tienda, las fichas de los personajes tienen su FOTO (no un
      emoji) y las estelas/adornos sus iconos nuevos; "sin estela" es una
      señal roja de prohibido.
- [ ] Los botones del editor (cuentagotas, pincel, papelera, ✓ de la barra
      de la pieza...) llevan los dibujos nuevos y se ven del tamaño justo.
- [ ] Las burbujas de los animales (🥕, 💧, ♪...) salen con dibujo propio.
- [ ] Nada se ve doble (dibujo + emoji encima) ni cortado. Si algún icono
      queda raro o grande, dime cuál.

## 0000000000000000. Segunda vuelta: tamaño, saltos, tienda fluida y tienda del lobby (03/11/2026)

- [ ] Al empezar un nivel con un personaje NO se ve el cubo de la línea.
- [ ] En un impulso (salto) no aparece el bloque: vuela el personaje.
- [ ] El personaje se ve grande (1,75 veces la línea) y debajo hay una
      huella cuadrada tenue del ancho de la línea; los choques son justos.
- [ ] Teseracto, Galaxia, Hélice, Ecualizador, Giroscopio, Núcleo y Copo
      NO giran en cada toque; su estela sigue el camino.
- [ ] La tienda va fluida en el móvil, con colores pastel y fichas con
      relieve; vitrina grande a la izquierda; precio en rojo si no alcanza.
- [ ] "Destacado del día" grande arriba; las secciones arriba a la derecha.
- [ ] En el lobby, la tienda nueva: letrero TIENDA grande, cristal, el
      destacado girando en el centro, 8 vitrinas con personajes (Morita y la
      Pareja de Gala siempre), carteles con precio, y "Ver en la tienda"
      (E o tocar) abre la tienda con ese personaje.
- [ ] Fuera, la pasarela: corren líneas/estelas/adornos de uno en uno y el
      cartel dice cuál es; "Ver en la tienda" abre ese.
- [ ] Sigue pudiéndose abrir la tienda acercándose al mostrador.

## 000000000000000. Personajes 3D y la tienda nueva (03/11/2026)

- [ ] La tienda abre grande, con fondo violeta y el menú a la izquierda
      (Destacados, Personajes 3D, Líneas, Estelas, Adornos, Especiales, Lo mío).
- [ ] En Personajes 3D salen los 36 EN 3D en sus fichas; al pasar el ratón
      por una, corre. Los temas (Animales, Personajes…) filtran.
- [ ] La vitrina: el personaje en su pedestal, SIN línea detrás; gira solo,
      se gira arrastrando, ＋ − y la rueda acercan; Correr/Quieto, Girar y
      Choque hacen lo suyo (Morita quieta se echa con su pelota).
- [ ] Buscar "dragon" o "oso" encuentra; Ordenar cambia el orden.
- [ ] Comprar un personaje (con notas) celebra con confeti y lo pone.
- [ ] Jugando con un personaje: él ES la línea (no se ve ninguna línea de
      bloques detrás ni el cubo al saltar); gira suave, deja su estela plana
      y sus huellas; los destellos salen de su color; al chocar estalla.
- [ ] Quitar el personaje (botón Quitar) deja la línea sola otra vez.
- [ ] Líneas, estelas y adornos se ven corriendo en el zigzag como antes.
- [ ] El modo "elegir antes de jugar" y los Logros siguen funcionando.
- [ ] En el móvil la tienda cabe y va fluida (si no, avisar: se pueden
      quitar las huellas o las miniaturas 3D).

## 00000000000000. Silla y Noob fuera, color, fantasma y copiar piezas (10/10/2026)

- [ ] En el editor ya no salen la silla, los asientos ni el Noob (en la
      consola sale "[GameSetup] Quito ..."); no te sientas sin querer.
- [ ] El editor tiene colores nuevos: violeta noche con turquesa; se lee bien.
- [ ] En PC, con una pieza elegida, al pasar el ratón se ve la pieza
      transparente con contorno turquesa, del color y material elegidos.
- [ ] Con decorado, pirámides, tubos o arcos el fantasma es la pieza de
      verdad (no una caja) y coincide con lo que se coloca.
- [ ] 💧 sobre una pieza → vuelves a Poner con copias iguales (tamaño, giro,
      color); Q/E las giran; el fantasma enseña la copia.
- [ ] 💧 desde el pincel solo copia el color (y vuelve a pintar).
- [ ] 🔎 Buscar con la caja vacía enseña las últimas piezas usadas.

## 0000000000000. Herramientas y barra de la pieza (10/10/2026)

- [ ] A la izquierda, 6 fichas con icono: 🧱 Poner, ✋ Mano, 💧 Copiar,
      🖌 Pintar, 🗑 Borrar, 🎵 Ritmo; la activa se marca y los iconos se ven.
- [ ] Con la Mano, al elegir una pieza sale encima la barra: ↻ ▼ ▲, altura
      en metros, ⇔ paso, giro 90°, Se pisa, ✕, ✓. Cada botón hace lo suyo.
- [ ] El giro cambia de 90 a 45, 15 y 5; R, Q/E y "Girar pieza" usan ese paso.
- [ ] La barra sigue a la pieza al mover la cámara y no se sale de la pantalla.
- [ ] En el móvil: al poner una pieza sale la barra sobre ella; ✓ la suelta.
- [ ] 💧: tocar una pieza copia su color y material y vuelve a lo de antes.
- [ ] 🖌: abajo sale Color y material; tocar piezas las pinta; Ctrl+Z deshace.
- [ ] 🔎 Buscar: escribir "tubo" o "arbol" enseña las piezas; tocar una la elige.
- [ ] La guía (botón Guía) y la ayuda (?) hablan de las herramientas nuevas.

## 000000000000. Los primitivos (10/10/2026)

- [ ] En Construir, después de Básicos hay 5 pestañas: Cubos, Cuñas,
      Redondos, Tubos y curvas, Inclinados; las fichas salen en celeste.
- [ ] Cada pieza se coloca apoyada en el suelo o en la capa, sin
      hundirse ni flotar (mirar sobre todo cilindros de pie, discos e
      inclinados).
- [ ] El fantasma tiene la misma forma y giro que lo que se coloca.
- [ ] Q / E giran también las inclinadas (la inclinación gira con ellas).
- [ ] Las compuestas salen del color y material elegidos: pirámide con
      punta en el centro, tejado con la cumbrera en medio, prismas de 6 y
      8 caras sin huecos, tubos en T y X, codo, aros y arcos redondos
      sin grietas.
- [ ] Guardar y volver a abrir el nivel deja todo igual (cuñas de esquina
      incluidas).
- [ ] Se pueden pintar, mover, copiar y animar como cualquier pieza.

## 00000000000. Construir andando y volando (10/10/2026)

- [ ] Al abrir el editor apareces con tu personaje en tu nivel (no en el
      lobby), de pie sobre el suelo o encima de tus piezas.
- [ ] Arriba al centro: 🚶 Caminar · 🕊 Volar · 🎥 Cámara; el activo se marca.
- [ ] Caminando: WASD mueve, Espacio salta, Shift corre; puedes subirte a
      tus piezas; los diamantes y marcadores se atraviesan.
- [ ] Clic derecho gira la cámara alrededor de ti; la rueda la aleja mucho.
- [ ] Colocar, editar y borrar piezas funciona igual que antes mientras caminas.
- [ ] Volar (botón o J): Espacio sube, Ctrl baja, Shift más rápido; no te caes.
- [ ] En el móvil: la palanca mueve, el botón de saltar sube volando y
      aparece ▼ para bajar; tocar el mundo sigue colocando piezas.
- [ ] Cámara: vuelve la cámara libre de siempre; la palanca desaparece;
      G encuadra el nivel. Al volver a Caminar apareces donde mirabas.
- [ ] Probar (P) esconde tu personaje y, al terminar, sigue donde estaba.
- [ ] Ya NO se ve el lobby (ni sus montañas) al fondo, ni muy lejos.
- [ ] Salir del editor te devuelve al lobby normal, con tu cámara de siempre.
- [ ] Shift no bloquea el ratón dentro del editor (aunque tengas el bloqueo
      con Shift activado en los ajustes de Roblox).
- [ ] El lobby se ve igual que antes (se movió entero a otro sitio del mapa).

## 0000000000. Los noobs de las zonas (10/10/2026)

- [ ] En cada zona hay un portal pequeño (dos pilares, remolino morado)
      pegado a los peñascos del borde, sin árboles ni rocas encima.
- [ ] De cada portal salen noobs (como tu modelo: amarillo, azul, verde,
      con su cara) que saludan y caminan sin atravesar lagunas.
- [ ] Van hacia un animal y hacen una tarea (globo de comida, cepillo,
      corazón); el animal se queda quieto mientras.
- [ ] Alguno se sube a un caballo, camello, elefante o reno y pasea
      montado (sentado, sin hundirse ni flotar).
- [ ] Después de unas tareas vuelven al portal y desaparecen; al rato salen.
- [ ] Mueven brazos y piernas al andar; no se ven raros de cerca.

## 000000000. Zonas como escenas, seto con puertas y animales nuevos (09/10/2026)

- [ ] El seto alrededor del parque, alto, con pilares y faroles; no se salta.
- [ ] En cada zona, una puerta grande con su nombre: al acercarte las dos
      hojas se abren hacia fuera; al irte se cierran. Pasas por la rampa.
- [ ] Cada zona se ve ordenada: suelo de terreno con textura, caminos con
      faroles y bancas, árboles en bosquecillos, un bosque al fondo.
- [ ] Las lagunas: agua de verdad, honda (se nada), con orilla, juncos,
      nenúfares; las grandes con muelle y banca.
- [ ] Los puentes cruzan el agua de orilla a orilla (el rojo del estanque de
      las carpas en el bambú, el del arroyo en el otoño).
- [ ] Los animales se ven redondeados y con textura (no cajas) y pisan bien
      el suelo nuevo.
- [ ] El botón "Interactuar" no aparece cuando el animal va contigo (pollito
      en la cabeza, cría que te sigue, el que montas).
- [ ] Interactuar abre el menú: dar de comer, cepillar, ordeñar una vaca,
      recoger huevos, esquilar una oveja, lanzar el palo a un perro.
- [ ] Montar un caballo (o mustang, camello, elefante, reno): vas encima y
      te lleva; saltar te baja.
- [ ] Que el juego vaya fluido por las zonas (si va lento, avisa).

## 00000000. Los animales y sus eventos (08/10/2026)

- [ ] Los animales se ven más detallados (ojos con brillo, narices,
      pezuñas, manchas...), parpadean, mueven orejas y cola, miran
      alrededor, se sientan, se tumban y se duermen (💤).
- [ ] Llega corriendo hacia un conejo o una ardilla: huye (❗). Un perro o
      una cabra te miran y se acercan (❓).
- [ ] "Acariciar" (E) en varios: ❤️ y saltito; el perro, el gato y la
      cabra te siguen un rato.
- [ ] 🐥 En la granja, "Robar pollito": la gallina te persigue; aguanta 25 s
      → notas y logro secreto "Ladrón de pollitos".
- [ ] 🍯 Otoño: el tarro de miel junto al campamento → la osa te persigue.
- [ ] 🐷 Granja: el saco de comida junto al barro → atrapa a los cerditos.
- [ ] 🐒 Selva: el cesto de plátanos delante del templo → alcanza al mono.
- [ ] 🎋 Bambú: "Dar de comer" a un panda → recoge los 4 brotes que brillan.
- [ ] 🐪 Desierto: "¿Qué te pasa?" al primer camello → busca al camellito.
- [ ] 🐧 Invierno: "¡Echar una carrera!" a un pingüino → llega a la bandera.
- [ ] 📷 Sabana: la cámara junto a la charca → fotos a seis animales.
- [ ] 🤠 Oeste: "Domar" a un mustang → corre a su lado 8 s.
- [ ] En Logros, los secretos salen como "🔒 Logro secreto" hasta tenerlos.
- [ ] Que vaya fluido (si no, avisa: se pueden quitar animales o detalle).

## 0000000. Segunda vuelta del 07/10/2026

- [ ] Ajedrez en pantalla: todas las piezas salen, fichas blancas y
      negras con su letra (R, D, T, A, C, P).
- [ ] Los pingüinos se deslizan por el lago helado sin parpadear.
- [ ] Las montañas del fondo ya no tapan las zonas.
- [ ] El borde del mapa: peñascos alrededor de todo, del color de cada
      zona, y no se pueden saltar.

## 000000. Lo del 07/10/2026

Detalle en el README: "Los minijuegos, rehechos", "El club de juegos de
mesa", "Los círculos ya no se reabren solos", "Las zonas temáticas
alrededor del parque" y "Los animales de las zonas".

**Arreglos:**
- [ ] Pescar: el panel sale a la DERECHA, no en el centro.
- [ ] Pisa el círculo del Taller (o el del Tutorial), cierra el menú con
      Esc: ya NO se vuelve a abrir mientras sigas encima. Sal del círculo
      y vuelve a entrar: ahí sí se abre.

**Minijuegos** (más grandes; entrada del lado del camino):
- [ ] Al pisar el círculo sale una tarjeta a la derecha con cómo se juega
      y "¡Empezar!" (o E); luego 3-2-1. Arriba, el marcador con una X para
      salir.
- [ ] Eco del Ritmo: la baldosa que se enciende es la que cuenta al
      pisarla (antes contaba otra). La pantalla del fondo dice MIRA / ¡TU
      TURNO!.
- [ ] Baldosas Locas (5x5): la amarilla se pone roja cuando le queda poco.
- [ ] Laberinto: los setos son altos y no se saltan; el haz de luz marca
      el cofre; al llegar te saca a la entrada.
- [ ] Lluvia de notas: cada nota tiene su sombra en el suelo; las de
      arcoíris valen 3.

**Club de juegos de mesa** (al suroeste, sendero desde el jardín de la
fuente):
- [ ] Siéntate en una silla: sale el tablero a la derecha. Solo: "🤖 Contra
      la máquina". Prueba las cuatro mesas (ajedrez, damas, 4 en línea,
      tres en raya).
- [ ] Las fichas se ven en la mesa de verdad (las ve quien pase).
- [ ] Con dos cuentas (o con tu tester): uno en cada silla, juegan entre
      ellos; ganar da 15 notas. Saltar a media partida es rendirse.

**Zonas temáticas** (alrededor de todo, pasados los minijuegos):
- [ ] Granja, Otoño, Bambú, Selva, Oeste, Desierto, Sabana e Invierno, cada
      una con su suelo, su vegetación y su sitio especial (granero, templo,
      saloon, pirámide, iglú...).
- [ ] Los animales: que se vean bien (sin flotar ni hundirse) y hagan lo
      suyo: el zorro persigue a los conejos, la osa con sus oseznos, las
      gallinas con pollitos, la caravana de camellos, la leona y las cebras
      huyendo, los pingüinos tirándose de panza en el lago helado...
- [ ] El tiempo de cada zona: nieve en el invierno, hojas en otoño, pétalos
      en el bambú, luciérnagas en la selva, polvo en el oeste y el desierto.
- [ ] Que el juego vaya fluido por las zonas (si va lento, avisa: se puede
      quitar detalle o animales).

## 00000. Lo del 06/10/2026

Detalle de todo en el README: "Arreglos del 06/10/2026", "El parque,
tercera vuelta", "El editor, abierto a todos" y "Enviar niveles a
revisión".

**Arreglos:**
- [ ] Al empezar un nivel ya no sale ningún texto "Friend" ni fantasmas.
- [ ] Pescar en la punta del muelle funciona y es más fácil (zona verde
      grande, aguja lenta, 3 intentos).
- [ ] No hay botón de Bailar (usa los emotes de Roblox).
- [ ] Los nombres flotantes y el cartel del Tutorial son más pequeños.

**El parque:**
- [ ] No te puedes tirar del mapa (pared invisible en el borde).
- [ ] Los árboles no se montan unos sobre otros.
- [ ] Los caminos son de losas de grava redondas, no rectángulos.
- [ ] El lago es de agua de verdad, grande y hondo: se puede nadar.
- [ ] El sol es amarillo, con rayos que giran y halos que laten.
- [ ] Pájaros variados (bandadas, gaviotas, golondrinas, un águila) y
      cinco patos en el lago.
- [ ] Césped que se mece, flores, hojas que caen, remolinos de viento y
      animales de bloques (conejos, pollitos, zorros, ciervos).
- [ ] Escenario: en el panel de música, pega el número de una canción y
      dale a Escuchar.
- [ ] El cofre diario nuevo: al reclamarlo se abre la tapa y saltan monedas.
- [ ] Los amigos: más a la vez; se sientan en bancas, pescan en la orilla
      y bailan en el escenario.
- [ ] Los cuatro minijuegos pasada la avenida: Eco del Ritmo, Baldosas
      Locas, Laberinto de setos y Lluvia de Notas (dan notas).
- [ ] La zona de los mundos al norte (sendero detrás de la Tienda): tres
      portales (Montañas y primavera, Desierto, Nieve); pisar uno abre sus
      niveles.
- [ ] El Taller: dentro, las maquetas de tus tres últimos niveles girando.

**Editor abierto a todos y revisión** (mejor con una segunda cuenta que
NO esté en `Config.editors`):
- [ ] La segunda cuenta ve la pastilla Editor, crea un nivel y lo guarda;
      no ve "Hacer oficial" ni la pastilla 📋 Revisar.
- [ ] Con esa cuenta: completa el nivel desde el INICIO, luego en su
      ficha **Enviar** → elige dificultad → "¡Enviado!". La ficha dice
      "📨 En revisión". Prueba también "Retirar de la revisión".
- [ ] Con tu cuenta: pastilla **📋 Revisar** → pestaña Enviados → ahí
      está. **Jugar** lo abre. Ponle estrellas, dificultad, mundo y
      "Diario: Sí", y **Aceptar**.
- [ ] Ahora aparece en su portal del mundo elegido y en la pestaña
      ⭐ Oficiales (con 📅). La otra cuenta ve "✅ ¡Aceptado! ★★★★☆".
- [ ] Rechazar otro con una nota: el autor ve "❌ No aceptado: …".
- [ ] Al día siguiente, el desafío diario es uno de los marcados Diario.

## 0000. La gran mejora (05/10/2026, por la tarde)

**Antes de nada:** en Studio, Rojo → **Connect** (el servidor ya corre
desde la carpeta `dancing-line`). Si Studio sigue con lo viejo, es que no
está conectado.

**La interfaz pastel:**
- [ ] En la plaza: tu tarjeta arriba a la izquierda (cara, nombre, notas
      en amarillo con un "+", cuántos hay).
- [ ] A la izquierda, la rejilla de pastillas de colores con icono:
      Tienda, Premium, Logros, Récords, Comunidad, Perfil, Editor.
- [ ] Abajo al centro JUGAR (verde menta) con un aro que late, y Bailar al
      lado (cambia a "Baile 2", "Baile 3", "Parar").
- [ ] Al pasar el ratón un botón crece y hace un tic; al apretarlo se hunde
      y rebota; suena el clic. Cada pocos segundos les pasa un brillo.
- [ ] Al entrar a la plaza los botones aparecen uno tras otro con rebote.
- [ ] Los iconos (emoji) se ven bien, no como cuadritos.
- [ ] Menú de niveles: manchas de colores y notas ♪ que suben por el fondo;
      fichas de colores; JUGAR menta, Línea rosa, flechas redondas.
- [ ] Barra de pestañas con iconos; la elegida se pinta de su color.
- [ ] "🏠 Plaza" arriba a la derecha vuelve a la plaza.
- [ ] Pausa y resultados con botones pastel.
- [ ] En el emulador de móvil (Test → Device) todo cabe y se puede tocar.
- [ ] En el editor los botones NO crecen ni suenan al pasar (solo al apretar).

**La Torre del Ritmo (parkour), al sur, pasada la avenida:**
- [ ] Se ve desde la plaza: columna blanca con anillos y escalones de colores.
- [ ] El sendero de grava lleva hasta el arco "TORRE DEL RITMO".
- [ ] Al pisar la salida aparece el cronómetro lila arriba.
- [ ] Se puede subir entera (postes, pasarelas, la escalera de rejilla, el
      descansillo "¡Mitad!"), y cuesta un poco. Di si es muy difícil o muy fácil.
- [ ] Arriba, al llegar a la nota dorada: tarjeta "¡PRIMERA CIMA!", tu
      tiempo, +120 ♪ contando, confeti y fanfarria. Las notas suben.
- [ ] Subir otra vez enseguida: aviso "el próximo premio en 9:xx".
- [ ] La nube "Bajar ⬇" te deja abajo, en la salida.

**Ciudad de Neón (el nivel nuevo):**
- [ ] Sale en el menú de niveles (mundo noche) con su maqueta.
- [ ] Junto a JUGAR: "🧭 Guía" (enciende/apaga las flechas antes de jugar)
      y "🎨 Línea" (elegir el diseño). Con la guía encendida, flechas en cada giro.
- [ ] La música va a tempo con los giros (128 BPM): si notas que todo va
      un poquito antes o después, se ajusta el "desfase" en Ritmo.
- [ ] Avenida ancha con aceras y bordillos de neón, la ciudad alrededor,
      baldosas que suben al acercarte, pilares que laten en los drops.
- [ ] Los 6 saltos: plataforma celeste, vuelas sobre el canal azul.
- [ ] Cámara y cielo cambian en cada drop; textos en pantalla.
- [ ] Se puede terminar (dura 2:20) y recoger 10 diamantes y 3 coronas.
- [ ] Pestaña Editor → elegir Ciudad de Neón en el carrusel → "Copiar":
      se abre una copia editable.
- [ ] Dime qué te parece la dificultad y qué cambiarías.

**La Academia del Editor (al oeste, pasada la avenida, detrás del Templo de la fama):**
- [ ] El pabellón se ve bien: pizarra, columnas de colores, pupitres, el
      frontis "ACADEMIA DEL EDITOR", el sendero hasta él.
- [ ] El profe es TU avatar (con un puntero en la mano), lo ven todos;
      está de pie con su animación, te mira cuando te acercas, te saluda y
      su bocadillo cambia. En la clase señala la pizarra, celebra y asiente
      al hablar; en el diálogo salen tu foto y "Profe <tu nombre>".
- [ ] E abre la clase: la cámara va al profe (él a la derecha, la pizarra a
      la izquierda), tu personaje y los botones de la plaza se esconden.
- [ ] El texto se escribe solo; el primer toque lo completa, el segundo pasa.
- [ ] Cada paso tiene su dibujo animado en la pizarra y el profe hace su gesto.
- [ ] Los capítulos de arriba saltan; ← vuelve; Esc o ✕ salen y todo vuelve
      a la normalidad (cámara, personaje, botones, caminar).
- [ ] Al final: diploma, +100 ♪ y el título "Arquitecto 🎓" (solo la primera vez).
- [ ] En el móvil, la pizarra y el diálogo caben y se leen.

**La pesca, en la punta del muelle del lago:**
- [ ] La banca ya no está en el muelle (está en la arena); en la punta hay
      una alfombrilla azul, un arco "🎣 Pesca", un cubo y una caja.
- [ ] Al pisar la alfombrilla sale el panel de pesca abajo.
- [ ] "Lanzar": te giras al agua, sale una caña en tu mano, el corcho vuela
      con su hilo, salpica y se mece.
- [ ] Al picar: salpica, botón "¡TIRA!" y la barra con la aguja. Tocar en lo
      verde = premio (tarjeta con el pez y las notas); fuera = "se escapó".
- [ ] Espacio o E también sirven para lanzar y tirar.
- [ ] Al alejarte del muelle se recoge todo y vuelves a caminar.
- [ ] Di si es muy fácil o muy difícil, y si se ve bien la caña en la mano.

**La tienda Premium y los títulos:**
- [ ] La pastilla "Premium" de la plaza abre la tienda: noche lila con
      destellos, título dorado, tus notas, la X (y Esc) cierran.
- [ ] Las cinco pestañas cambian de color al elegirlas y las fichas entran
      con rebote.
- [ ] Destacado: Pack Premium y VIP en grande, "Tus notas ahora: x1".
- [ ] Como aún no hay números en `Config.premium`, comprar dice "Pronto".
- [ ] Accesorios: Nebulosa, Cometa y Corona de diamante salen tuyos (eres
      cuenta de prueba) y "Ponérmelo" los pone. El Pececito dice "Se pesca".
- [ ] En la tienda normal, pestaña Especiales: los tres premium y el
      Pececito. Probar a jugar con la Nebulosa, la Cometa y la Corona.
- [ ] Títulos: todos tuyos (cuenta de prueba). "Llevar" uno: aparece
      flotando sobre tu cabeza y debajo de tu nombre en tu tarjeta. "Quitar" lo quita.
- [ ] El botón "🏷️ Títulos" de la tienda normal lleva a la pestaña Títulos.
- [ ] El "+" junto a tus notas abre la pestaña Notas.

**La bienvenida:**
- [ ] Al terminar la pantalla de carga sale la bienvenida: halo de colores
      girando, confeti, y TU personaje (con tu ropa) saludándote con la mano.
- [ ] El letrero rosa "¡Hola, tu nombre!" entra letra a letra.
- [ ] "¡A jugar!" la cierra; si no tocas nada, se va sola a los 10 segundos.
- [ ] Solo sale una vez (no al volver de un nivel).

## 000. Lo de hoy (05/10/2026) — antes

**El giro, corregido:**
- [ ] Un **Giro de toque** NO gira solo al pisarlo.
- [ ] Si tocas con la línea **dentro de su caja**, gira hacia el lado del
      giro (aunque por la alternancia tocara el otro).
- [ ] Después de ese toque, el siguiente va al lado contrario (alterna desde él).
- [ ] **Giro de momento** (Marcadores, bolita): nace en el segundo del
      cursor; si tocas entre ese segundo y medio segundo después, gira a su
      lado. Su etiqueta dice "toca de X a Y s". En la pestaña Marcador se
      cambian el segundo (At) y lo que dura.
- [ ] Probar con P los dos dentro del editor.

**La tienda:**
- [ ] La tienda tiene una **X arriba a la derecha** que cierra. Esc también.
- [ ] Sale la pastilla "Cuenta de prueba: todo tuyo" y puedes ponerte
      **cualquier** diseño sin comprarlo (incluido Tu avatar corriendo).
- [ ] La vista previa enseña la línea con la **estela** (cinta y chispas),
      el **adorno** y **tu avatar corriendo** encima, todo junto.
- [ ] Probar cada línea nueva (Hielo, Oro, Acero, Mármol, Eléctrica,
      Tóxica, Galaxia, Lava...): se ven distintas, las que brillan iluminan.
- [ ] Probar cada estela al JUGAR: Cinta, Humo, Chispas, Nieve, Burbujas,
      Rayos, Fuego, Arcoíris, Confeti, Polvo.
- [ ] Probar cada adorno al JUGAR: Cubo, Nota, Órbita, Diamante, Estrella,
      Auriculares, Gorro, Alas (aletean), Halo, Corona.
- [ ] **Tu avatar corriendo** al jugar: corre encima de la línea, mira
      hacia donde va, salta al ir por el aire. (Si sale un noob de bloques,
      es que no cargó tu avatar: dímelo.)
- [ ] El anuncio de arriba con tu cara; con otra cuenta dice "Aún no está a
      la venta" (hasta que crees el pase y pongas su número en
      `Config.avatarPassId`).
- [ ] Las fichas tienen borde de color según rareza y la etiqueta correcta
      (precio, tuya, ✓ puesta).

**Tu avatar ES la línea (corregido):**
- [ ] En la tienda, Especiales → "Tu avatar": al jugar NO se ve la línea,
      corre tu personaje en su lugar, con los pies en el suelo.
- [ ] Con el avatar, la estela y el adorno siguen saliendo.
- [ ] En la vista previa de la tienda pasa lo mismo.

**El parque, segunda vuelta (lo último):**
- [ ] Ya no están las salas de los mundos ni los letreros de madera.
- [ ] Escenario, Pabellón del desafío, Taller y Templo de la fama se ven
      tan cuidados como la Tienda, cada uno con su letrero.
- [ ] Los cuatro jardines: fuente con chorro de agua, lago con muelle y
      patos, picnic, molino con girasoles. Se llega por senderos.
- [ ] El césped con franjas y matices, flores, arboledas.
- [ ] Montañas de verdad al fondo y nubes grandes; globos y pájaros
      moviéndose.
- [ ] El mapa se siente más recogido pero no pequeño.
- [ ] La roca con la puertecita redonda junto al sendero de la fuente: los
      amigos salen y entran por ella (la puerta se abre y se cierra), y van
      variando: no son siempre los mismos.
- [ ] Los amigos caminan con los pies en el suelo (ni flotan ni se hunden),
      también al pasar del césped a la plaza o a un sendero.
- [ ] Tus amigos (hasta 4) pasean de forma natural. Al acercarte sale
      "Hablar": te miran, saludan y te dan un consejo. Otra persona en el
      servidor ve a SUS amigos, no a los tuyos.
- [ ] Se mueve bien (con el ajuste de gráficos de Roblox).

**El lobby, ahora un parque:**
- [ ] Todo a ras del césped: ya no hay islas flotando ni baldosas de colores.
- [ ] Calles con bordillo y farolas; bancas en las diagonales.
- [ ] La plaza rodeada de setos con flores, con hueco en cada calle (no se
      atraviesan).
- [ ] Cada mundo con su decorado ordenado (bosque, noche que brilla, cueva,
      desierto).
- [ ] Avenida de árboles alrededor (robles y cerezos rosas).
- [ ] El lago con muelle, banca, juncos, nenúfares y barquito.
- [ ] Globos en el cielo; ya no hay formas de colores flotando.
- [ ] Sala de música con bola de disco y ecualizador.
- [ ] Se mueve fluido (sobre todo en el celular).
- [ ] Nada de lo de antes se rompió: tienda, música, desafío, taller, salón
      de la fama, cofre, pedestales de los mundos y el tutorial del centro.

**La casita de la plaza:**
- [ ] En la isla de la Tienda hay una casita rosa con tejado, toldo de
      rayas, letrero "♪ TIENDA ♪", estanterías y mostrador.
- [ ] Detrás del mostrador está **tu avatar**, con tu nombre encima, y
      saluda cada pocos segundos.
- [ ] Acercarte al mostrador abre la tienda; no se atraviesan paredes.

## 00. EL MODELO NUEVO (04/10/2026)

Todo el juego cambió de modelo (ver `dancing-line/README.md`, "EL MODELO
NUEVO"): ya no hay camino marcado. 220 pruebas automáticas pasan, pero
**nadie lo ha visto todavía**. Las secciones 0 a 0f de abajo son del modelo
viejo (Camino, Mapa libre, Cruces, giros marcados en Ritmo): **sáltalas**,
eso ya no existe.

> En este PC no se le da a Play en Studio (se cuelga). Que lo pruebe tu
> tester, o como lo venías probando.

**Jugar (el Tutorial):**
- [ ] La línea sale del INICIO hacia donde debe y avanza sola.
- [ ] Cada toque gira 90°, un lado y luego el otro.
- [ ] Saltando con un impulso, tocar en el aire **no** gira.
- [ ] Al salirse del suelo **cae** (no muere de golpe); si cae a otro suelo,
      sigue; si cae al vacío, muere.
- [ ] Al pisar la META se gana; los diamantes y coronas están donde estaban.
- [ ] Morir después de una corona o caja: **Continuar** sale desde ahí.
- [ ] Las flechas de la guía (G) caen donde hay que tocar.
- [ ] El resultado se guarda (récord, notas): el servidor acepta la corrida.

**Editor — lo que pidió el dueño:**
- [ ] **Revisar**: tiene una **X arriba a la derecha** y cierra. **Esc**
      también. La Ayuda (?) igual.
- [ ] Ya no están: modo Camino, Mapa libre, Cruces, Zonas, Ayudas, Paisaje.
- [ ] Construir → Marcadores: **Inicio** (con flecha verde: la línea sale
      hacia ahí; R la gira), **Meta**, **Giro de toque / de momento → / ←**, **Velocidad (al
      pisar)**, **Velocidad (en el segundo)**, Impulso, Diamante, Corona,
      Checkpoint. Cada uno con su etiqueta encima (INICIO, META, GIRO ↱...).
- [ ] Poner un segundo Inicio quita el primero.
- [ ] Editar → elegir un marcador → pestaña **Marcador**: el Giro cambia de
      lado con los botones (y la etiqueta cambia), la Velocidad se escribe,
      el Impulso tiene "Sube".
- [ ] Deshacer (Ctrl+Z) un cambio de marcador: la etiqueta vuelve también.
- [ ] **P** prueba desde el INICIO. **Shift+P**, desde el último checkpoint
      de la prueba anterior. Sin INICIO dice que falta y no arranca.
- [ ] Después de probar: la línea de tiempo enseña los giros de la prueba,
      `,` y `.` saltan entre ellos, y "Cám. juego" / "Vista jugador" siguen
      el recorrido.
- [ ] Ritmo: poner canción, **M** marca golpes (verdes), Detectar, Cuadrar,
      Borrar todas. Dice "La línea sale a N studs/s".
- [ ] Revisar con un nivel vacío: errores "Falta la marca de INICIO" y
      "Falta la META"; cada uno lleva al sitio si tiene sitio.
- [ ] Pestaña Editor del menú: **Copiar** el Tutorial da un nivel con sus
      piezas, que se puede probar con P de entrada.
- [ ] Guía (botón Guía): ya no habla de Camino ni Cruces; explica cómo se
      mueve la línea.

## 0. (Modelo viejo) Pendiente de probar (lo del 02/10)

Todo esto está hecho y con pruebas automáticas (209), pero **nadie lo ha
visto todavía**. En el editor:

- [ ] **Impulso** (categoría Marcadores): colócalo sobre el camino, y en
      **Editar** elige el impulso → columna **Impulso**: "Sube" y
      "Dura (s)". No hay que activarlo: salta solo al pasar la línea.
      Pruébalo con **P**: debe volar solo el cubo, la estela se queda
      donde despegó y al caer el camino sigue. (En el juego publicado
      **todavía no vuela**: falta `LineClient`.)
- [ ] **Sólido / Suelo**: las piezas que matan salen con **borde rojo** y
      las que se pisan con **borde verde**. El botón dice cuántas partes
      quedaron marcadas. Si una está en rojo y aun así no mata, avisar.
- [ ] **Decorado** (106 diseños nuevos, 11 pestañas): mirar sobre todo los
      que se hacen con triángulos — **pinos, abetos, montañas, rocas**—,
      que es lo que no se ha visto nunca en Studio. Los pesados (isla
      flotante, cordillera, volcán) pasan de 100 partes: pocos por nivel.
- [ ] **Pestañas del dock**: ahora se desplazan en horizontal (son más de
      veinte). ¿Se llega a todas?
- [ ] **Camino**: pinchar sobre una esquina ya puesta la quita.
- [ ] **Ayudas** y **Zonas 10%** (botones de la columna izquierda).
- [ ] **Capas**: subir y bajar con ▲▼ ya va de medio stud en medio stud y
      el número sale limpio.
- [ ] **Al probar dos veces seguidas** ya no se queda todo blanco.
- [ ] **Superponer piezas**: ya no debería parpadear al encajarlas.
- [ ] **Giros libres**: en Ritmo, tecla **J** ("Girar al otro lado") sobre
      un giro: la línea puede doblar dos veces al mismo lado.
- [ ] **Nivel nuevo**: nace en blanco, sin camino.

## 0b. Lo más nuevo (tercera vuelta del 02/10) — 218 pruebas

Mapa libre, el Taller, las marcas de los extremos y el final del nivel.
Nada de esto se ha visto en Studio.

- [ ] **El Taller**: al abrir el editor, debajo tiene que haber un suelo de
      **baldosas a cuadros** que se va desvaneciendo hacia los bordes (sin
      orilla recta), y que te sigue cuando mueves la cámara con WASD. Vete
      lejos: siempre debe haber suelo.
- [ ] **La plaza no se ve** desde el editor por ningún lado del horizonte.
      Y al **salir** del editor, la plaza tiene que volver igual que
      estaba (luces, carteles, partículas). Esto es lo que hay que mirar
      con más cuidado: si algo se queda apagado, avísame.
- [ ] **Clima** (botón nuevo en la columna izquierda): Sin clima → Nieve →
      Motas. Los copos caen alrededor de donde miras.
- [ ] **Lienzo** (botón nuevo al lado): lo quita y lo pone.
- [ ] **INICIO y META**: dos marcas nuevas, verde al principio del camino
      (con flecha) y naranja al final, con un **arco** y el segundo en que
      acaba el nivel. Comprueba que el arco cae justo donde termina la
      línea.
- [ ] **Mapa libre** (pestaña **Camino**, columna "El suelo del nivel"):
      enciéndelo. El camino se vuelve translúcido. Pon unas losas con
      "Suelo" y prueba con **P**: debe andar por tus losas y **caerse
      fuera de ellas**. Apágalo y el camino vuelve a ser el suelo.
- [ ] **Deshacer** después de usar "Girar al otro lado" (J): el camino
      tiene que volver exactamente al de antes (esto estaba roto).
- [ ] **Túnel final** y **Boca de montaña** (categoría *Estructuras*):
      colócalos al final del camino, pegados al arco de META, y mira con
      **V** (vista jugador) si la línea pasa por dentro. El túnel ya trae
      su suelo.
- [ ] **En el juego** (no en el editor): la guía ya **no** se puede
      encender a mitad de nivel. El interruptor está en **Perfil**, y la
      tecla **G** solo funciona en el menú. En la pausa solo dice con qué
      entraste. El botón de pausa está ahora en la esquina de arriba a la
      derecha.

## 0c. El ratón nuevo y lo que faltaba (02/10, cuarta vuelta) — 222 pruebas

- [ ] **El cursor**: ya no sale la cuadrícula azul. Sale el **contorno de la
      pieza** que vas a colocar (del tamaño exacto, girado como la vas a
      poner) y, si está en el aire, un **palo** hasta el suelo. Súbela de
      capa y mira si el palo te deja leer la altura.
- [ ] **Capa aquí (tecla C)**: apunta a la cara de una pieza ya puesta y
      pulsa **C**. La capa tiene que saltar a esa altura y lo siguiente que
      coloques debe quedar justo encima, sin tocar ▲▼.
- [ ] **Pintar arrastrando**: elige "Losa" o "Suelo (se pisa)", mantén
      pulsado y arrastra. Debe ir dejando una pieza por celda. Suelta y
      **Ctrl+Z**: tiene que quitar **toda la pasada de una vez**.
- [ ] Prueba también a arrastrar con un diseño del catálogo (un árbol): el
      tope es 20 y avisa. Y con un **marcador** (diamante, trigger): esos
      **no** se pintan, un clic pone uno y ya.
- [ ] **Y mantenida borra**: sin cambiar de modo, el contorno bajo el ratón
      se pone rojo y al hacer clic desaparece la pieza. Al soltar la Y,
      vuelves a construir.
- [ ] **X** cambia el paso de rejilla (0,1 → 0,25 → 0,5 → 1 → 2 → 4).
- [ ] **Rejilla** (botón nuevo): devuelve las líneas y el plano de antes,
      por si te sirven para alinear a ojo.
- [ ] **EL IMPULSO YA VUELA EN EL JUEGO** (esto es lo más importante de
      probar): pon un impulso en el Tutorial, guarda, y juégalo **de
      verdad** (no con P). Al pasar por él debe volar **solo el cubo**, la
      estela quedarse plantada donde despegó, y al caer el camino seguir
      desde ahí. Prueba también a **girar en el aire**: la estela no debe
      estirarse hasta debajo del cubo.
- [ ] **Mapa libre sin suelo**: enciende Mapa libre en un nivel sin losas y
      mira que el panel de Camino avise en naranja, y que al darle a P salga
      el aviso en vez de caerte sin saber por qué.

## 0d. El Revisor (02/10, quinta vuelta) — 233 pruebas

- [ ] **Botón «Revisar»** (arriba a la izquierda, al lado de Guía). Ábrelo
      en el Tutorial: debería decir "El nivel está limpio" y, arriba,
      cuántas partes y objetos lleva de las que caben.
- [ ] Pon una pieza **marcada «Sólido»** justo encima del camino y vuelve a
      revisar: tiene que salir en rojo "el nivel es imposible" con el
      segundo. Pincha el problema: el cursor debe irse a ese segundo y la
      cámara al sitio.
- [ ] Con ese error puesto, dale a **Probar**: no debe salir del editor, debe
      abrir el Revisor. **Probar aquí (P) sí debe funcionar.**
- [ ] Quita la pieza, revisa otra vez: el error desaparece.
- [ ] **Mapa libre sin suelo**: enciéndelo y revisa. Error en rojo que te
      lleva al INICIO.
- [ ] **Giros apretados**: marca dos giros muy seguidos y revisa: aviso
      naranja (no rojo) con el segundo.
- [ ] **El tope de partes** (esto es lo que arreglé): llena un nivel de
      piezas hasta pasar de 6000 (con el pintar arrastrando y algún diseño
      grande del catálogo se llega rápido; Revisar te dice cuántas llevas).
      Al darle a **Guardar** debe decir que NO se ha guardado y cuánto
      sobra, y **el nivel debe seguir entero en pantalla**. Antes se
      guardaba y perdías las partes de más sin enterarte.

## 0e. La altura, y el ratón otra vez (02/10, sexta vuelta) — 239 pruebas

- [ ] **Pintar arrastrando ya no se dispara con un clic.** Un clic suelto debe
      poner **una** pieza. Solo al mover el ratón de verdad empieza a pintar,
      y las piezas salen **pegadas una detrás de otra**, no encimadas.
      Pruébalo con la rejilla fina (0,1), que era donde peor se portaba.
- [ ] **EL IMPULSO CON PLATAFORMA** (el bug que me contaste): pon un impulso,
      pon un bloque marcado **«Suelo»** en el aire donde cae el cubo, elige el
      impulso y en su panel dale a **«Buscar suelo»**. Debe escribir la altura
      en «Cae a». Prueba con **P**: el cubo tiene que **quedarse encima** de la
      plataforma y seguir el camino desde ahí, a esa altura.
- [ ] Si te olvidas de «Buscar suelo», **Revisar** debe decirte en rojo que el
      impulso cae al vacío, con el segundo.
- [ ] Prueba a **volar por encima de un pincho** (pieza marcada «Sólido») hasta
      una plataforma alta: ya no debería matarte.
- [ ] Baja con otro impulso con «Cae a» = 0: debe volver al suelo.
- [ ] **El Tutorial de siempre tiene que seguir igual.** Esto tocó el juez, así
      que júgalo entero: si algo se porta raro ahí, avísame enseguida.
- [ ] **Mapa libre**: el camino ahora es una **raya fina** por el medio, no una
      cinta. ¿Se siente menos pasillo?

## 0f. El giro lo decide el suelo (02/10, séptima vuelta) — 244 pruebas

Esto toca el corazón del juego, así que **lo primero es comprobar que nada
viejo cambió**:

- [ ] **El Tutorial, entero, jugado de verdad.** Tiene que sentirse
      exactamente igual que siempre. Si en alguna esquina la línea dobla
      hacia donde no debe, avísame enseguida y para de probar lo demás.
- [ ] Un nivel tuyo del editor con «Girar al otro lado» (J) usado: también
      igual que antes.

Y ahora lo nuevo, que es lo que pediste:

- [ ] **Un nivel con dos rutas.** En mapa libre: haz un pasillo de losas
      «Suelo» hacia delante, y cuélgale **dos ramales** en sitios distintos,
      uno hacia un lado y otro hacia el otro. Marca un solo giro en el camino.
      Al jugar: si tocas **pronto** debes irte por el primer ramal; si tocas
      **tarde**, por el segundo. **Las dos rutas tienen que poder pasarse.**
      Antes una de las dos te mataba.
- [ ] **Una ruta secreta**: cuelga un ramal corto que vuelva al camino
      principal, con un diamante dentro. Comprueba que puedes tomarlo,
      recoger el diamante y volver.
- [ ] En una **explanada ancha** (suelo a los dos lados) la línea debe seguir
      doblando como siempre, hacia el lado que marcaste en el editor.
- [ ] **Botón «Cruces»** (columna izquierda, nuevo). Enciéndelo en el nivel de
      dos rutas: el camino tiene que quedar marcado en **cian** donde dobla
      como siempre, en **magenta** justo donde cuelgan los ramales, y en
      **rojo** donde doblar mata. Abajo te dice cuántos de cada uno. Esa es la
      herramienta para construir las bifurcaciones sin ir a ciegas: cuelga
      suelo a un lado y mira dónde se pone magenta.
- [ ] En el **Tutorial** enciende Cruces: debería salir casi todo **rojo**
      (en un pasillo doblar fuera de la esquina mata) y **cian** en las
      esquinas. Si sale magenta en algún sitio del Tutorial, avísame: querría
      decir que ahí la línea dobla hacia donde no debe.
- [ ] **Revisar** en un nivel con un ramal: debe salir un aviso naranja de que
      hay giros donde el terreno manda al otro lado. Es un aviso, no un error:
      sirve para que no coloques diamantes en una ruta que nadie va a pisar.

## 1. Entrada — ✓ bien
- [x] Pantalla de carga: logo de Mixing Line latiendo, la línea recorre el
      camino, recoge diamantes, llega a la corona y cae. Nada cortado.
- [x] El porcentaje sube y los 4 pasos (Mundo, Música, Escenario,
      Jugadores) se van marcando con ✓.
- [x] Los consejos de abajo cambian solos.
- [ ] Se ve bien en vista de teléfono (Studio: Test → Device).

## 2. La plaza
- [x] Apareces al sur del tocadiscos, mirando al pedestal "Empieza aquí".
- [x] El disco gira (el brillo de la etiqueta) y las baldosas de colores
      laten.
- [x] La línea viva da la vuelta a la plaza, recoge diamantes y vuelve a
      empezar. **Rehecha**: ahora las cuatro esquinas se turnan, una cada
      vez, del color de su mundo, con giros redondeados y 10 diamantes.
- [x] Caerse ya no deja sin avatar: te rescata antes de morir.
- [x] Alrededor hay un parque pisable al nivel de la plaza, con montañas
      en tres filas. **Pendiente**: darle más vida (detalles, plantas).
- [ ] Los carteles de madera miran a quien llega y se leen (rehechos el
      01/10: antes daban la espalda).
- [ ] Nubes grandes cruzando el cielo y un sol con brillo.
- [ ] Las 4 salas de mundo: arco, letrero, pedestales ("Pronto" porque
      aún no hay niveles), tablero de récords.
- [ ] Tienda, Pista de baile (baldosas que cambian de color), Salón de la
      fama, Desafío diario y Taller: se puede llegar caminando a todas.
- [ ] Nada flota raro, nada parpadea, no hay huecos para caerse en las
      pasarelas. Si te caes, reapareces en la plaza.
- [ ] Botones de abajo: Jugar, Tienda, Logros, Comunidad, Récords, Perfil.
- [ ] Botón **💃 Bailar** (encima de la barra): cada toque cambia de baile,
      el tercero dice "✋ Parar". Al caminar deja de bailar. Con otra
      cuenta (Test → 2 jugadores) se ve bailar al otro.
- [ ] Salón de la fama: después de jugar el tutorial y salir del juego
      (para que guarde), al volver a entrar tu avatar aparece como estatua
      en el podio, de pie sobre el escalón, mirando a la plaza, con
      "🥇 tu nombre / N puntos". (Tarda hasta 5 minutos en renovarse.)

## 3. Lo diario
- [ ] Pisar delante del cofre (junto al tocadiscos): sale "🎁 Cofre
      diario · racha de 1 día" y suben las notas.
- [ ] Pisarlo otra vez: "Ya abriste el cofre hoy".
- [ ] Entrar al arco de la sala Desafío: panel con el nivel, la regla y el
      premio. "Jugar" abre ese nivel. Cumplir la regla: sale "⭐ Desafío
      diario" con el premio, y el panel dice "Cumplido hoy".
- [ ] Al volver a abrir el panel del desafío: sale "🏆 Los mejores de hoy"
      con tu nombre "(tú)" y tus puntos. Si lo cumples mejor (más
      diamantes, más preciso), los puntos suben; si lo haces peor, no
      bajan.

## 4. Tutorial (el único nivel)
- [ ] Pisar el círculo "Empieza aquí" lo abre.
- [ ] Tema de sala de práctica (suelo claro, cubos de colores, pizarras).
- [ ] Los textos salen en el momento justo y no se pisan.
- [ ] Hay 3 coronas y las cajas con corazón en el recorrido.
- [ ] Morir después de una caja: sale **Continuar**. Al continuar empiezas
      con 0 diamantes y 0 coronas; si llegas al final cuenta como
      completado.
- [ ] Al completarlo: logros "Primer paso" y "¡Lo lograste!" (pastilla
      dorada) y "+N notas" en los resultados.

## 5. Líneas, tienda y logros
- [ ] Botón **Línea** junto a JUGAR: eliges y ves la línea correr en la
      vista previa.
- [ ] Tienda: pestañas Líneas / Estelas / Cabezas / Especiales; comprar
      con notas; "Ponérmela".
- [ ] Jugar con una línea de patrón (Caramelo), una estela (Fuego, con
      luz) y una cabeza (Diamante girando sobre la punta).
- [ ] Botón **Logros**: la lista con barras de progreso; los cumplidos con ✓.

## 5b. Perfil
- [ ] Perfil muestra 8 cuadritos: Partidas, Completadas, Caídas, Coronas,
      Notas ganadas, Logros, Racha del cofre, Puntos de fama. Juega una
      partida, vuelve a Perfil y el número de Partidas sube.
- [ ] Caben bien (dos columnas), también en vista de teléfono.

## 5c. Mando y teclado en la plaza
- [ ] Con mando (o emulador de mando de Studio): **X** abre Jugar, **Y**
      baila. Con teclado, **B** baila.

## 6. Modo oscuro
- [ ] Perfil → Modo oscuro: los menús se oscurecen y la plaza pasa a ser
      de noche. Al volver a entrar al juego, la carga también sale oscura.

## 6b. Calibrar ritmo
- [ ] Perfil → **Calibrar ritmo**: suenan 12 clics; tocas el botón o
      Espacio en cada uno. Sale "Tu retraso: N ms".
- [ ] Con audífonos Bluetooth el número debe salir más alto que con
      parlantes. Los giros en el juego se sienten más justos.
- [ ] "Sin retraso" lo deja en 0; al volver a entrar se recuerda.

## 7. Editor (lo más importante)
- [ ] Botón **Guía**: los 30 pasos marcan bien cada botón (el borde que
      late cae justo encima) y la tarjeta no tapa lo que explica.
- [ ] Pasar el ratón por los botones: sale la descripción con el atajo.
- [ ] Cámara: WASD, rueda acerca **hacia el ratón**, F encuadra, doble
      clic encuadra una pieza, Ctrl+S guarda **sin** mover la cámara.
- [ ] **P** (probar aquí): juegas sin salir del editor desde el INICIO; al
      morir vuelves justo antes, con tu línea dibujada y una bola roja.
- [ ] Resaltado bajo el ratón en Editar (blanco) y Borrar (rojo).
- [ ] **V**: el recuadro dorado de lo que ve el jugador; se mueve con el
      cursor de la línea de tiempo.
- [ ] Ritmo: poner la canción (número del audio), **Detectar golpes**
      (marcas verdes) y Cuadrar.
- [ ] Marcador **Texto**: sale arriba al mover la línea de tiempo y en el
      juego.
- [ ] Ctrl+Shift+C / V: copiar y pegar estado. Ctrl+Shift+1 guarda la
      cámara, Ctrl+1 vuelve.
- [ ] Velocidad 0.5x al probar.
- [ ] En pantalla de teléfono: la interfaz cabe y los botones se pueden
      tocar.

## 7b. Compartir niveles por código
- [ ] Pestaña Editor → en un nivel tuyo, botón **Código**: sale
      "Código de …: ABC-123" y el código aparece en la casilla.
- [ ] Pedirlo otra vez da el **mismo** código.
- [ ] Borra la casilla, escribe el código (en minúsculas o sin guion
      también vale) y pulsa **Abrir código**: aparece en tu lista una copia
      llamada "… (de TuNombre)". Editarla no cambia el original.
- [ ] Un código inventado dice "no hay ningún nivel con ese código".
- [ ] Los botones de cada nivel (Editar, Jugar, Oficial, Código, Borrar)
      caben en la tarjeta, también en vista de teléfono.

## 8. Si algo falla
Copia el error de Output (en rojo) y dile a Claude qué estabas haciendo.
Los archivos de cada parte están listados en `CLAUDE.md`.
