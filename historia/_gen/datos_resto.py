# Resto de datos: prólogo, concertinos, final, bis, páginas, escenas, desbloqueos, cosméticos.
PROLOGO = dict(id="prologo_tutorial", nivel="Tutorial", existente="Levels/Tutorial.luau", bpm=(128,128),
 lugar="La plaza gris, de noche, con la Canción en pausa", cielo="primavera",
 rol="Lucero te enseña a girar. Es el único nivel con texto en pantalla (ya existe).",
 beats=["Plaza gris y quieta; una mariquita zumba (Pinta).","Lucero muestra el primer giro (sin palabras).","Primeros diamantes: cada uno enciende una nota.","Coronas: «hay tres en cada sitio».","Meta: se enciende la primera luz del parque."])

CONCERTINOS = [
 dict(n=1, act=1, id="concertino_alba", nombre="Concertino del Alba", mezcla=["terrazas_de_primavera","campo_de_girasoles","petalos_en_el_aire","bosque_de_bambu","teclas_de_marfil"], bpm=(96,112), duracion="≈ 100 s",
  jefe="Mudo Raso (muchos)", pasa="Los Mudos tapan el Escenario con trapos grises; las 5 teclas del Alba suenan juntas y los espantan. Al final, en el horizonte, una silueta alta con un cono: Sordina, de lejos.", premio="Hilo del Alba (diseño de línea); cielo amanecer; título «Afinador del Alba»; la Torre dispara «Primer Pulso»."),
 dict(n=2, act=2, id="concertino_mediodia", nombre="Concertino del Mediodía", mezcla=["selva_inquieta","sabana_de_acacias","dunas_que_susurran","oasis_sin_prisa","canon_del_eco_rojo"], bpm=(100,130), duracion="≈ 110 s",
  jefe="Mudo Plomo (lentos) + Raso", pasa="Los Mudos Plomo aplastan el ritmo; el Cañón devuelve el eco; Tarabita carga a los 10 golems en su cabina hacia la plaza. El Calderón se ve de día, como una luna gris.", premio="Hilo del Mediodía; cielo día; título «Viajero del Mediodía»; Mirador de la Torre."),
 dict(n=3, act=3, id="concertino_atardecer", nombre="Concertino del Atardecer", mezcla=["bahia_de_la_playa","arrecife_de_campanillas","manglar_de_zancos","otono_dorado","ciudad_de_neon"], bpm=(96,128), duracion="≈ 120 s",
  jefe="Don Sordina (en persona, sin pelea)", pasa="El teatro se enciende de naranja. Sordina aparece, camina sin pisar y le pone un dedo de fieltro en los labios a Lucero. Las mariquitas se vuelven grises. La música se corta cuatro golpes antes del final del nivel.", premio="Hilo del Atardecer; cielo atardecer; título «Despedidor del Atardecer»; se abre el Foso."),
 dict(n=4, act=4, id="concertino_foso", nombre="El Concierto del Foso", mezcla=["pantano_sin_luna","cueva_de_los_hongos","camara_de_cristal","ruinas_del_gran_teatro","corazon_del_volcan"], bpm=(78,124), duracion="≈ 120 s",
  jefe="Mudo Polilla (comen el color) + el fieltro del techo", pasa="Todo el Foso suena a medias; Lucero tararea con Pinta y la voz empieza a volver. La campana del Calderón, rota, cae y el fieltro se derrite. Lucero dice: «Sigue.»", premio="Hilo de la Noche; cielos noche y tormenta; título «Oyente de la Noche»; vuelve la voz de Lucero."),
 dict(n=5, act=5, id="gran_concertino", nombre="El Gran Concertino", mezcla=["nubes_de_tormenta","valle_invernal","glaciar_gigante","aurora_boreal","la_montana_anciana"], bpm=(88,144), duracion="≈ 150 s",
  jefe="Los tres tipos de Mudos, y las motas de fieltro", pasa="Los 25 golems despiertan a la vez y tocan su tecla en el Gran Teclado de la plaza. Madama Batuta, dorada, aparece como silueta dentro del Calderón.", premio="Hilo de la Cima; cielo aurora; título «Voz de la Cima»; se abre «La Última Nota»."),
]

FINAL = dict(id="la_ultima_nota", nombre="La Última Nota", lugar="Dentro del Calderón, sobre el Gran Teatro entero", cielo="cosmos", bpm=(100,60), duracion="≈ 150 s",
 mood="de una orquesta llena a un solo acorde largo", partes=[
  ("I. Ritardando","El tempo baja de 100 a 60: el mundo se hace lento. Los Mudos muestran falsas entradas (luces que parpadean sin compás). Aprendes a fiarte del oído."),
  ("II. Fermata","Ocho golpes SIN GIRAR mientras la música se queda en un acorde. El camino es recto, el cielo se calla. Los Mudos dan falsas señales; quien se quede quieto lo supera. «El silencio también es música.»"),
  ("III. La Última","Un solo giro final, a destiempo de lo que el jugador esperaba: la línea marca el compás y Lucero toca la nota (la nota 26: la que faltaba). El Calderón se abre.")],
 premio="Hilo de la Última Nota; título «Última Nota»; logro «Terminar bien»; se abre el Bis.")

BIS = dict(id="bis", nombre="Bis: Canción Nueva", lugar="La plaza al amanecer, con todos", cielo="primavera", bpm=(110,110), duracion="≈ 60 s",
 rol="Nivel de celebración, corto y fácil. Al terminar, Madama Batuta entrega la Batuta en blanco (el editor) y empieza lo de las temporadas.")

PAGINAS = [
 dict(n=1, id="cartel", via="Torre del Ritmo", cond="Subir la Torre por primera vez después del Concertino del Alba", texto="«Gran Función de Despedida. Mañana, última nota. Entrada libre.»", quien="Cartel pegado en lo alto"),
 dict(n=2, id="bota", via="Pesca", cond="Pescar la «Una bota vieja» (ya existe en la pesca)", texto="Dentro de la bota: «Sor, no te quedes tras el telón. Ven a ver la función. — C.»", quien="Doña Concha"),
 dict(n=3, id="partida", via="Club de mesa", cond="Ganarle una partida a Tictac (el autómata)", texto="«Perder también es terminar. Tictac lo sabe y sigue jugando.»", quien="Tictac"),
 dict(n=4, id="plano", via="Galería del Foso (zona subterránea)", cond="Encender los 15 faroles (ganar cada uno de los 15 juegos una vez)", texto="Plano del Foso: «Para guardar el telón. Pedido de Sor. No pregunté para qué.» Abre la Cámara del Eco.", quien="Maruja Cantera"),
 dict(n=5, id="pendulo", via="Tambor del Compás", cond="Terminar una pieza con 90 % o más (Perfecto/Bien)", texto="«Sor nunca perdió el compás. Por eso me dolió que lo detuviera.»", quien="Maese Péndulo"),
 dict(n=6, id="badajo", via="La Comba de los Golems", cond="Aguantar 40 saltos seguidos", texto="«Esa noche las campanas sonaron una sola vez. Y se quedó el eco.»", quien="Doña Badajo"),
 dict(n=7, id="agujas", via="Duelo de Líneas", cond="Ganar 3 rondas en una sesión", texto="«Nunca descarrilé un tren. Menos el de esa noche: se quedó parado en la vía.»", quien="Don Agujas"),
 dict(n=8, id="fuelle", via="La Orquesta del Granero", cond="Sacar «Bravo» en las 3 piezas", texto="«El último acorde era hermoso. Ese era el problema: nadie quería que acabara.»", quien="Maese Fuelle"),
 dict(n=9, id="crisol", via="La Campanería", cond="Tocar la melodía completa sin fallar una campana", texto="«Fundí la campana grande del Calderón sin saber para qué. Ella tampoco.»", quien="Tío Crisol"),
 dict(n=10, id="animales", via="Eventos de animales", cond="Logro «Guardabosques»: los 9 eventos de animales", texto="«Los animales no dejaron de cantar. Solo bajaron la voz para no molestar.»", quien="Los animales"),
]
PAGINA_FINAL = "Al juntar las 10, Doña Concha cose el compás que faltaba: una línea de la Directora, «Si lees esto: termina bien, con cariño. — B.». Habilita el Final B (El Bis completo)."

ESCENAS = [
 ("C00","apertura_la_nota_ultima","Apertura (sin palabras)","Primera vez que se abre el juego, antes del Tutorial","30 s","Teatro lleno, la Directora dirige, el último acorde suena; baja el Calderón; los golems se vuelven piedra; un hilo de luz huye."),
 ("C01","prologo_plaza_gris","La plaza gris","Tras C00, antes del Tutorial","25 s","Lucero y Pinta encuentran el hilo. «Mira. Las mariquitas se mueven.» Comienza el Tutorial."),
 ("C02","concha_emerge","«Chisss.»","Al terminar el Tutorial, cuando la línea pisa el Escenario","20 s","Doña Concha asoma de su concha polvorienta: «Chisss. Que hay función.» Entrega la primera hoja del libreto."),
 ("C03","despertar_compas","Primera tecla","Al terminar «Teclas de Marfil»","25 s","El Compás despierta; la primera tecla del Gran Teclado se ilumina en la plaza; suena el Do. La plaza gana su primer color."),
 ("C04","despertar_golem","Despertar de golem (plantilla)","Al completar cada capítulo 2–25","10–14 s","Plantilla de cámara con el clip propio del golem, su babble y su nota en el Gran Teclado. 25 variantes por datos."),
 ("C05","primer_duo","El primer Dúo","Al terminar «Pétalos en el Aire»","25 s","Lucero toma la «mano» de la línea; los pétalos caen en espiral; en el cielo el Calderón se agrieta un instante. Se activa el Dúo."),
 ("C06","primer_pulso","Primer Pulso","Primera subida a la Torre después del Concertino del Alba","30 s","Desde la cima se ve el Calderón: un arco gris sobre el teatro. Lucero y la línea lanzan un pulso de luz que cruza el mundo."),
 ("C07","sordina_de_lejos","Una silueta","Final del Concertino del Alba","15 s","Entre la niebla, un cono torcido y una capa de telón. Se apaga una luz. Pinta se esconde en el afro."),
 ("C08","tarabita_se_presenta","La cabina","Inicio del Acto II","20 s","Doña Tarabita gira su manivela y la cabina llega vacía. «¡Móntate, mija, que el cable aguanta!»"),
 ("C09","cruce_de_los_golems","Cabina llena","Final del Concertino del Mediodía","25 s","La cabina de Tarabita cruza el cielo cargada de golems hacia la plaza; el Compás les da la bienvenida."),
 ("C10","la_corchea_zarpa","La Corchea","Inicio del Acto III","20 s","La Capitana Diapasón golpea el diapasón; el mar se afina. «¡La mar también tiene su La!»"),
 ("C11","lo_que_vio_el_arrecife","El recuerdo del arrecife","Capítulo 12","30 s","El cangrejo abre un nicho: la imagen de Sordina bajando el telón esa noche, lentamente, con las manos temblando."),
 ("C12","era_un_buen_hombre","«Era un buen hombre»","Capítulo 13","25 s","La Capitana, de espaldas al mar: «Era un buen hombre. Solo tenía miedo.» Lucero mira el suelo."),
 ("C13","el_dedo_de_fieltro","Un dedo de fieltro","Final del Concertino del Atardecer","40 s","Sordina aparece, se desliza sin tocar el suelo, mira a Lucero, pone un dedo en sus labios. «Shhh.» Las mariquitas se apagan. La música se corta."),
 ("C14","descenso_al_foso","El Foso","Inicio del Acto IV","30 s","Maruja Cantera golpea la trampilla bajo el Escenario: tac, tac-tac. Baja una escalera de piedra. Tictac, el autómata, abre un ojo de latón."),
 ("C15","murales_de_las_ruinas","Seis piedras","Capítulo 19","50 s","El Golem de las Ruinas levanta seis piedras: seis murales que cuentan, sin una palabra, lo que pasó (Directora, telonero, despedida, Calderón, golems en piedra, el hilo que huye)."),
 ("C16","la_voz_de_lucero","«Sigue.»","Final de El Concierto del Foso","35 s","Lucero abre la boca y no sale nada… luego un zumbido de Pinta… luego su voz. «Sigue.» El fieltro del techo se derrite."),
 ("C17","los_veinticinco","Los veinticinco","Final del Gran Concertino","40 s","Los 25 golems y los 6 artesanos se alinean frente al Gran Teclado. Cada uno toca su nota; suena la escala de dos octavas completa."),
 ("C18","el_calderon","El Calderón","Inicio de «La Última Nota»","45 s","Sordina frente al telón gris: «Quédate.» Lucero: «No.» La línea avanza. Sordina baja el apagavelas sobre una luz… y no la apaga."),
 ("C19","la_ultima_nota","La última nota","Final de «La Última Nota»","60 s","La nota suena y se acaba. Silencio de verdad (4 s). Madama Batuta despierta. Sordina escucha: «…Qué hermoso. Se acabó. Y no duele.» Se sienta en la primera butaca."),
 ("C20","epilogo_bis","Bis","Tras el Bis","60 s","La plaza al amanecer. Doña Concha sale de la concha por primera vez y se sienta al frente. Madama Batuta entrega la Batuta en blanco. Créditos con mariquitas."),
]

# Desbloqueos: id, tipo, nombre, condicion (texto) , dura (True = bloquea de verdad; False = blando / cambia de estado)
DESBLOQUEOS_ZONAS = [
 ("zona_granja","Zona del lobby (anillo)","La Granja","golem primavera despierto","Blando: la niebla de fieltro se levanta y vuelve la música; siempre se puede entrar."),
 ("zona_otono","Zona del lobby (anillo)","El Bosque de Otoño","golem otoño despierto","Blando"),
 ("zona_bambu","Zona del lobby (anillo)","El Jardín de Bambú","golem bambú despierto","Blando"),
 ("zona_selva","Zona del lobby (anillo)","La Selva","golem selva despierto","Blando"),
 ("zona_oeste","Zona del lobby (anillo)","El Lejano Oeste","golem cañón despierto","Blando"),
 ("zona_desierto","Zona del lobby (anillo)","El Desierto","golem desierto despierto","Blando"),
 ("zona_sabana","Zona del lobby (anillo)","La Sabana","golem sabana despierto","Blando (con él vuelven las voces de los animales)"),
 ("zona_invierno","Zona del lobby (anillo)","El Invierno","golem invierno despierto","Blando"),
 ("zona_muelle","Zona nueva","Muelle de la Capitana","Empezar el Acto III (capítulo 11)","Duro: aparece el muelle y la barca."),
 ("zona_foso","Zona subterránea (la Galería de juegos)","El Foso","Terminar el Concertino del Atardecer","Duro: se abre la trampilla bajo el Escenario. Los juegos de mesa de la Galería ya existentes siguen accesibles por su entrada actual."),
 ("zona_camara_eco","Zona secreta del Foso","La Cámara del Eco","Página 4 (15 faroles)","Duro: sala con el mural completo y Final B."),
 ("zona_mirador","Torre del Ritmo (cima)","Mirador del Calderón","Terminar el Concertino del Mediodía","Duro: la plataforma de arriba cambia a un mirador; Barlovento llega en el Acto V."),
 ("zona_teclado","Plaza","El Gran Teclado","Visible desde el inicio","Las 25 teclas se encienden una a una; la tecla suena al pisarla."),
 ("zona_escenario","Plaza","El Escenario restaurado","Un estado por acto","5 estados: gris, telón, luces, butacas, orquesta."),
]
CIELOS = [
 ("primavera","El de siempre (menta y durazno)","Siempre"),
 ("amanecer","Amanecer","Concertino del Alba"),
 ("dia","Día soleado","Concertino del Mediodía"),
 ("atardecer","Atardecer","Concertino del Atardecer"),
 ("noche","Noche estrellada","Inicio del Acto IV (tras la voz perdida)"),
 ("tormenta","Tormenta","Capítulo 21 «Nubes de Tormenta»"),
 ("aurora","Aurora boreal","Capítulo 24 «Aurora Boreal»"),
 ("cosmos","Cosmos musical","Completar «La Última Nota»"),
]
MINIJUEGOS = [
 ("Tambor del Compás","simon","Maese Péndulo · Celestina · Don Garzón","Siempre abierto. Cuenta cómo el Compás intentó mantener el tiempo.","Acto I: tarima polvorienta → Acto V: tarima con luces. Página 5."),
 ("La Comba de los Golems","tiles","Molinete · Doña Badajo · Pita · Tito Cordel","Siempre abierto. Saltar es el ritmo del cuerpo.","Tarabita pasa a saludar en el Acto II. Página 6."),
 ("Duelo de Líneas","maze","Don Agujas · Paco Bocina · Tomasa","Siempre abierto. Compite con las líneas de los demás.","Paco narra la historia de «los giros» como si fuera un partido. Página 7."),
 ("La Orquesta del Granero","notes","Maese Fuelle · Remigio · Lula","Siempre abierto. Dirigir a los animales.","Los animales de la orquesta son los que vuelven con la Sabana. Página 8."),
 ("La Campanería","campanas","Tío Crisol · Adelina · Gaspar","Siempre abierto. Cada jugador es una campana (coop).","En el Acto III suenan seis campanas por primera vez. Página 9."),
]
