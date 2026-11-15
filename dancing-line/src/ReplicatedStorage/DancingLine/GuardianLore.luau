-- GuardianLore.luau — Mixing Line (14/11/2026)
-- Fichas de historia: 7 Pistas + el Núcleo, y los 36 de la lista.
-- Cada campo es una sola frase de 140 letras como máximo (lema: 70).
-- Comprobado: 8 lugares, 36 guardianes con los ids exactos, la frase más
-- larga tiene 122 letras; sin reglas de juego y sin nombrar a Lira.
-- Dos guiños suaves al final, sin revelar nada: la página en blanco del
-- Grimorio ("una canción que todavía no ha terminado") y la melodía que
-- Coda tarareaba junto al Núcleo Atómico. Si te parecen demasiado, cámbialos.

return {
	pistas = {
		primavera = {
			lema = "Aquí nace la melodía, como nace una flor: sin pedir permiso.",
			antes = "Los pétalos caían a tiempo, los colibríes dibujaban la melodía en el aire y hasta el viento silbaba afinado.",
		},
		desierto = {
			lema = "La arena recuerda cada paso, y cada paso es un tambor.",
			antes = "Las dunas latían bajo las caravanas y el bombo del gigante marcaba el compás de un horizonte a otro.",
		},
		invierno = {
			lema = "Ninguna voz es bonita sola. Por eso cantamos juntos.",
			antes = "El hielo vibraba en acordes largos y el coro del norte llenaba la noche de voces que se sostenían unas a otras.",
		},
		volcan = {
			lema = "Lo que suena hondo nunca se apaga del todo.",
			antes = "La montaña retumbaba con graves que se sentían en el pecho, y la lava corría despacio al ritmo de un bajo.",
		},
		selva = {
			lema = "Cada criatura tiene su voz, y ninguna sobra.",
			antes = "Cada animal era un instrumento: picos de madera, ranas de cuerda, alas de viento; la selva entera era una orquesta.",
		},
		bosque = {
			lema = "Si llamas con cariño, el bosque siempre responde.",
			antes = "Una voz preguntaba entre los árboles y otra respondía desde lejos, mientras las hojas caían despacio, como si escucharan.",
		},
		orbita = {
			lema = "Todo gira, todo vuelve, todo a su tiempo.",
			antes = "Los planetas daban vueltas a compás y las estrellas contaban los segundos: nadie llegaba tarde a ninguna canción.",
		},
		nucleo = {
			lema = "Mientras haya un pulso, la canción sigue viva.",
			antes = "La Mesa Mayor brillaba y su pulso viajaba por los cinco hilos del Pentagrama hasta el último rincón de cada Pista.",
		},
	},

	guardianes = {
		-- LA PRIMAVERA (la Melodía)
		colibri_esmeralda = {
			quien = "Guardián Mayor de la Primavera, volaba tan rápido que dejaba la melodía dibujada en el aire, nota por nota.",
			silencio = "Cuando llegó el Silencio, sus alas siguieron batiendo sin zumbar, y se quedó quieto sobre una flor gris.",
			recuerda = "Recuerda que tomaba la primera nota de cada mañana de una gota de rocío, antes de que el sol la secara.",
		},
		flor_cerezo = {
			quien = "Cuidaba las notas largas de la melodía y soltaba cada pétalo justo cuando terminaba una frase.",
			silencio = "El Silencio le cerró los pétalos de golpe, y desde entonces guarda una canción entera apretada en el capullo.",
			recuerda = "Recuerda a los pájaros que dormían en sus ramas y, al despertar, le devolvían la nota que ella les había prestado.",
		},
		oso_explorador = {
			quien = "Recorría los caminos de la Primavera buscando melodías perdidas y las guardaba en su mochila como piedras bonitas.",
			silencio = "El Silencio lo dejó a mitad de un sendero, con el mapa abierto y sus líneas volviéndose grises una a una.",
			recuerda = "Recuerda una cantimplora que sonaba distinto según el agua que le quedaba, y con la que afinaba al atardecer.",
		},
		bellota_surfista = {
			quien = "Bajaba por los arroyos montada en una hoja, y el agua a su paso tocaba las notas más ligeras de la melodía.",
			silencio = "El arroyo se detuvo bajo su tabla, y ella se quedó de pie esperando una ola que no termina de llegar.",
			recuerda = "Recuerda que cada piedra del arroyo tenía su propia nota, y que se las sabía todas de memoria.",
		},

		-- EL DESIERTO (el Ritmo)
		t_rex = {
			quien = "Guardián Mayor del Desierto, un fósil gigante cuyos pasos eran el bombo que llevaba el compás de todas las dunas.",
			silencio = "El Silencio lo encontró a mitad de un paso, y lleva desde entonces con una pata en el aire, sin atreverse a bajarla.",
			recuerda = "Recuerda a los pequeños del desierto subidos a su lomo, sintiendo el ritmo desde dentro, como un corazón muy grande.",
		},
		chiva_patinadora = {
			quien = "Patinaba por las rocas lisas del cañón y sus pezuñas marcaban los contratiempos que hacían bailar a todos.",
			silencio = "Cuando llegó el Silencio, sus ruedas siguieron girando sin ruido hasta que se detuvo sola al borde de una duna.",
			recuerda = "Recuerda las tardes de viento a favor en que bajaba tan rápido que ni el eco del cañón podía alcanzarla.",
		},
		abuelo_obrero = {
			quien = "Construía los caminos de las caravanas, y cada golpe de su palustre sobre la piedra era un tiempo fuerte del Ritmo.",
			silencio = "El Silencio lo dejó con el balde de cemento en la mano y el último camino a medio terminar.",
			recuerda = "Recuerda que silbaba mientras trabajaba y que al final de cada camino dejaba una piedra plana para descansar.",
		},
		robot_monociclo = {
			quien = "Minero de las dunas, excavaba en busca de los golpes más secos del Ritmo, los que se esconden bajo la arena.",
			silencio = "Cuando llegó el Silencio, su rueda se quedó quieta y empezó a perder el equilibrio muy, muy despacio.",
			recuerda = "Recuerda un tornillo que le sobró al nacer y que guarda porque no sabe dónde va, aunque sabe que es suyo.",
		},

		-- EL INVIERNO (la Armonía)
		oso_polar = {
			quien = "Guardián Mayor del Invierno y sabio del coro, escuchaba cada voz y sabía cuál faltaba para completar el acorde.",
			silencio = "El Silencio le empañó las gafas, y sin ver bien a su coro ya no sabe a quién darle la entrada.",
			recuerda = "Recuerda que limpiaba sus gafas con la bufanda antes de cada canto, siempre dos veces, por si acaso.",
		},
		zorro_artico = {
			quien = "Cantaba la voz más aguda del coro y corría sobre la nieve sin dejar huellas, para no ensuciar la pausa entre notas.",
			silencio = "Cuando llegó el Silencio, su pelaje blanco se volvió gris y se escondió en una madriguera, avergonzado de no cantar.",
			recuerda = "Recuerda las auroras, que para él eran el coro visto desde lejos, y las noches enteras que pasaba despierto mirándolas.",
		},
		pinguino_tobogan = {
			quien = "Se deslizaba por las laderas heladas, y su barriga sobre el hielo hacía una nota larga que sostenía a todo el coro.",
			silencio = "El Silencio lo detuvo en mitad de la bajada, tumbado sobre un hielo que ya no canta al rozarlo.",
			recuerda = "Recuerda que siempre volvía a subir la cuesta, aunque estuviera cansado, porque la mejor nota era la última bajada.",
		},
		copo_nieve = {
			quien = "Era la nota más pequeña del coro, y al posarse cerraba cada acorde como quien apaga una vela.",
			silencio = "Cuando llegó el Silencio, se quedó flotando sin poder caer, girando en el aire sin hacer ningún sonido.",
			recuerda = "Recuerda que no hay dos copos iguales, y que por eso en el coro nadie cantaba exactamente la misma nota.",
		},

		-- EL VOLCÁN (los Graves)
		fenix = {
			quien = "Guardián Mayor del Volcán, su canto era el más grave de todos y sabía que de un final siempre nace otra canción.",
			silencio = "Cuando llegó el Silencio, sus llamas se volvieron ceniza gris, aunque bajo las plumas algo sigue tibio.",
			recuerda = "Recuerda haber ardido y vuelto a nacer muchas veces, y haber aprendido cada vez una canción que no sabía.",
		},
		dragon_bebe = {
			quien = "Era muy pequeño para echar fuego, pero su ronquido al dormir era el bajo más profundo de toda la montaña.",
			silencio = "El Silencio lo encontró dormido, y sigue acurrucado sobre una roca tibia, roncando sin que se oiga nada.",
			recuerda = "Recuerda el día en que logró su primera chispa, que guardó en una piedra y todavía mira cuando tiene frío.",
		},
		rey_slime = {
			quien = "Rey de magma de los túneles del volcán, burbujeaba despacio y cada burbuja al estallar era una nota grave y redonda.",
			silencio = "Cuando llegó el Silencio, se enfrió de golpe y se quedó duro como una piedra gris, con la corona hundida.",
			recuerda = "Recuerda que la corona le quedaba grande y que no le importaba, porque un rey de magma necesita sitio para crecer.",
		},
		geoda_amatista = {
			quien = "Guardaba los graves más hondos dentro de sus cristales, como un eco que tarda mucho en salir de una cueva.",
			silencio = "El Silencio la cerró por dentro, y sus cristales morados se volvieron opacos y dejaron de devolver el sonido.",
			recuerda = "Recuerda que, si alguien le hablaba muy cerca, respondía días después con la misma frase, pero más bonita.",
		},

		-- LA SELVA (el Timbre)
		tucan = {
			quien = "Guardián Mayor de la Selva, golpeaba con el pico troncos, hojas y piedras, y sabía de memoria cómo sonaba cada uno.",
			silencio = "Cuando llegó el Silencio, sus colores se apagaron, y la madera que golpea solo le devuelve un ruido sordo.",
			recuerda = "Recuerda que ayudaba a cada animal recién nacido a elegir su instrumento, y que nunca se equivocó.",
		},
		ajolote = {
			quien = "Vivía en los estanques y cuidaba el timbre del agua, el de cada gota, distinto según desde dónde caía.",
			silencio = "Cuando llegó el Silencio, el estanque se volvió gris y quieto, y él se quedó en el fondo con su sonrisa de siempre.",
			recuerda = "Recuerda que podía curarse de casi todo, y por eso cree más que nadie que la Selva puede volver a sonar.",
		},
		chiguiro_zen = {
			quien = "Era la pausa de la orquesta, y se quedaba tan quieto en el río que los demás afinaban escuchando su respiración.",
			silencio = "Al llegar el Silencio siguió quieto, como siempre; la diferencia es que ahora nadie afina a su lado.",
			recuerda = "Recuerda a los pájaros que se le posaban en la cabeza, y que los dejaba quedarse aunque llegara la noche.",
		},
		rana_saltarina = {
			quien = "Cada salto suyo era una nota corta y cada charco que tocaba sonaba como un tambor de agua.",
			silencio = "El Silencio la sorprendió en el aire, cayó en un charco que no hizo ningún ruido y ya no se atreve a saltar.",
			recuerda = "Recuerda a sus renacuajos, que todavía no sabían cantar pero ya llevaban el ritmo con la cola.",
		},

		-- EL BOSQUE DE OTOÑO (el Eco)
		grimorio_arcano = {
			quien = "Guardián Mayor del Bosque de Otoño, guarda en sus páginas las canciones antiguas que ya nadie canta pero alguien recuerda.",
			silencio = "Cuando llegó el Silencio, la tinta de sus páginas se volvió gris, aunque las canciones siguen ahí, esperando.",
			recuerda = "Recuerda una página que nunca se dejó escribir, guardada para una canción que todavía no ha terminado.",
		},
		fantasmita = {
			quien = "Era el eco del bosque y repetía en voz bajita lo último que alguien cantaba, para que nadie se sintiera solo.",
			silencio = "Cuando llegó el Silencio, ya no tuvo nada que repetir, y ahora flota entre los árboles esperando una voz, la que sea.",
			recuerda = "Recuerda que le daban miedo los ruidos fuertes, pero nunca la oscuridad, porque en ella se escucha mejor.",
		},
		seta_luminosa = {
			quien = "Alumbraba los senderos del bosque con una luz suave que se encendía cada vez que el eco le devolvía una nota.",
			silencio = "Cuando llegó el Silencio, su luz bajó hasta casi apagarse, y todavía parpadea despacio, como quien no se rinde.",
			recuerda = "Recuerda que crecía mejor después de la lluvia y que en otoño las hojas caídas la tapaban como una manta.",
		},
		gato_raton = {
			quien = "El gato llamaba y el ratón respondía, y así cuidaban juntos el eco del bosque, aunque nadie creyera que eran amigos.",
			silencio = "El Silencio los separó: el gato llama, el ratón no lo oye, y cada uno cree que el otro dejó de responder.",
			recuerda = "Recuerdan una tarde en que respondieron los dos a la vez y se rieron tanto que se les olvidó la canción.",
		},

		-- LA ÓRBITA (el Tempo)
		astronauta = {
			quien = "Guardián Mayor de la Órbita, contaba en voz baja los tiempos del universo para que ningún planeta se adelantara.",
			silencio = "Cuando llegó el Silencio, se quedó flotando lejos de su nave, contando sin oír su propia voz dentro del casco.",
			recuerda = "Recuerda que desde la Órbita se veían todas las Pistas a la vez, como siete luces que tocaban juntas.",
		},
		platillo_volador = {
			quien = "Giraba sobre sí mismo a un ritmo exacto, y cada vuelta completa marcaba un compás para toda la Órbita.",
			silencio = "Cuando llegó el Silencio, sus luces se apagaron una a una y su giro se fue frenando hasta quedar casi quieto.",
			recuerda = "Recuerda que a veces bajaba a otras Pistas solo para escuchar sin que nadie lo viera, y volvía con canciones nuevas.",
		},
		cohete_retro = {
			quien = "Era un cohete antiguo que hacía la cuenta atrás antes de cada canción, y en el cero empezaba la música.",
			silencio = "El Silencio lo dejó en la plataforma a mitad de una cuenta atrás, esperando poder decir el siguiente número.",
			recuerda = "Recuerda que su pintura roja era de un tono que ya nadie fabrica, y que la retocaba con cuidado cada vez que se rayaba.",
		},
		sonda_satelite = {
			quien = "Viajaba hasta los bordes del universo y enviaba de vuelta un pitido a tiempo para que todos supieran dónde estaba.",
			silencio = "Cuando llegó el Silencio, su pitido se perdió por el camino, y sigue enviándolo sin saber si alguien lo recibe.",
			recuerda = "Recuerda la placa dorada que lleva, con un sonido de cada Pista grabado, por si algún día alguien la encuentra.",
		},

		-- EL NÚCLEO (el Pulso)
		giroscopio = {
			quien = "Pieza viva de la Mesa Mayor, giraba sin descanso para mantenerla en equilibrio por fuerte que sonara la música.",
			silencio = "Cuando Coda bajó el Gran Fader, sus anillos se trabaron, y ahora gira en falso, un poco inclinado, como mareado.",
			recuerda = "Recuerda que nunca se caía, pasara lo que pasara, y que el secreto era no dejar de moverse.",
		},
		teseracto = {
			quien = "Pieza viva de la Mesa Mayor, guardaba los compases que no cabían en ningún sitio, doblados en lados que nadie veía.",
			silencio = "El Silencio lo plegó sobre sí mismo, y ahora parece más pequeño de lo que es y a veces ni él mismo se encuentra.",
			recuerda = "Recuerda que dentro de él una canción se oía desde todos sus lados a la vez, y dice que así sonaba de verdad.",
		},
		helice_adn = {
			quien = "Pieza viva de la Mesa Mayor, guardaba el orden de las notas de cada canción para que ninguna olvidara cómo era.",
			silencio = "Cuando llegó el Silencio, sus dos hilos se soltaron un poco, y aunque siguen unidos ya no giran juntos.",
			recuerda = "Recuerda que toda canción del universo tenía algo de otra más antigua, como un parecido de familia.",
		},
		galaxia_espiral = {
			quien = "Pieza viva de la Mesa Mayor, su espiral mezclaba los sonidos de las siete Pistas hasta que sonaban como uno solo.",
			silencio = "Cuando llegó el Silencio, sus brazos dejaron de girar y sus estrellas se apagaron de fuera hacia dentro.",
			recuerda = "Recuerda el nombre de cada una de sus estrellas, aunque sean tantas que nadie más se los sabe.",
		},
		ecualizador = {
			quien = "Pieza viva de la Mesa Mayor, subía y bajaba sus barras para que ningún sonido tapara a otro, ni grave ni agudo.",
			silencio = "Cuando llegó el Silencio, todas sus barras cayeron a la vez hasta el fondo, y nunca las había visto tan quietas.",
			recuerda = "Recuerda que le gustaba bailar con sus propias barras cuando nadie lo miraba, aunque eso no fuera su trabajo.",
		},
		nucleo_atomico = {
			quien = "Corazón vivo de la Mesa Mayor, latía en el centro, y de su latido salía el Pulso que llegaba a todas las Pistas.",
			silencio = "Cuando Coda bajó el Gran Fader, su latido se hizo tan débil que hay que acercarse mucho para sentirlo, pero late.",
			recuerda = "Recuerda los días en que Coda trabajaba a su lado tarareando, y aún guarda esa melodía, aunque no sepa su nombre.",
		},

		-- EL CAMPAMENTO (familia del Campamento de Aria)
		morita = {
			quien = "La perrita del Campamento de Aria, cobriza y de orejas largas y crespas, recibe a cada viajero como si lo esperara.",
			silencio = "Cuando llegó el Silencio, su ladrido dejó de oírse, pero su cola nunca dejó de moverse, y eso nadie se lo pudo quitar.",
			recuerda = "Recuerda dónde dejó cada pelota de tenis, y siempre trae una, con su pañoleta rosada, por si alguien quiere jugar.",
		},
		pareja_gala = {
			quien = "Bailan en el Campamento de Aria tomados de la mano, y llevan tanto tiempo juntos que ya no cuentan los pasos.",
			silencio = "Cuando llegó el Silencio, la música se apagó, pero ellos no se soltaron y siguieron bailando la canción que se saben.",
			recuerda = "Recuerdan la primera canción que bailaron, y aunque no le dicen a nadie cuál fue, a veces se la tararean.",
		},
	},
}
