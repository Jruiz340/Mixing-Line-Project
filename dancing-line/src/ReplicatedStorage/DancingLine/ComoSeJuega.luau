--[[
	CÓMO SE JUEGA cada juego de mesa (18/11/2026). El dueño: "recuerda que
	debe haber un mini tutorial o nota que diga cómo se juegan los juegos".

	Una ficha por juego (los 5 del club y los 15 de la Galería), con frases
	cortas y sencillas, para todas las edades:
	  meta   de qué va (una frase),
	  pasos  cómo se juega (de 2 a 4 frases),
	  gana   cómo se gana,
	  toca   qué tocar en la pantalla.
	La enseña BoardGamesUI: sola la primera vez que te sientas en ese juego
	(en cada visita) y siempre con el botón "?" del tablero. Las reglas de
	verdad están en BoardGames / JuegosMesa: si se cambian allí, cambiar
	también esto.
]]

local TOCA_PONER = "Toca una casilla libre para poner tu ficha."
local TOCA_MOVER = "Toca tu ficha (se marcan sus destinos) y luego adónde va."

return {
	-- EL CLUB (la plaza)
	ajedrez = {
		meta = "Dos ejércitos: atrapa al rey del otro.",
		pasos = {
			"Cada pieza se mueve a su manera: el peón avanza, la torre en recto, el alfil en diagonal, el caballo en L, la dama a todos lados y el rey de uno en uno.",
			"Comes una pieza al ocupar su casilla.",
			"Hay enroque, captura al paso, y el peón que llega al final se vuelve dama.",
		},
		gana = "Jaque mate: el rey del otro está amenazado y no puede escapar. Si no puede mover y no está en jaque, son tablas.",
		toca = TOCA_MOVER,
	},
	damas = {
		meta = "Come todas las fichas del otro o déjalo sin jugadas.",
		pasos = {
			"Tus fichas avanzan en diagonal, de una en una.",
			"Comes saltando una ficha del otro. Comer es obligatorio, y si después puedes volver a comer, sigues.",
			"Si una ficha llega al final, se corona: la dama va y come hacia los dos lados.",
		},
		gana = "Gana quien deja al otro sin fichas o sin jugadas.",
		toca = TOCA_MOVER,
	},
	cuatro = {
		meta = "Junta cuatro fichas de tu color en línea.",
		pasos = {
			"Por turnos, deja caer una ficha en una columna: cae hasta abajo.",
			"La línea puede ser de lado, de pie o en diagonal.",
		},
		gana = "Gana quien junta cuatro seguidas. Si se llena el tablero, es empate.",
		toca = "Toca cualquier casilla de la columna donde quieres soltar la ficha.",
	},
	tres = {
		meta = "Pon tres marcas tuyas en línea.",
		pasos = {
			"Por turnos, cada uno pone su X o su O en una casilla libre.",
			"La línea puede ser de lado, de pie o en diagonal.",
		},
		gana = "Gana quien hace tres en raya. Si se llenan las nueve casillas, es empate.",
		toca = TOCA_PONER,
	},
	reversi = {
		meta = "Termina con más fichas de tu color en el tablero.",
		pasos = {
			"Pon tu ficha de modo que encierre fichas del otro en línea recta entre ella y otra tuya.",
			"Las fichas encerradas se dan la vuelta y pasan a ser tuyas.",
			"Si no puedes poner en ningún sitio, pasas.",
		},
		gana = "Cuando nadie puede poner, gana quien tiene más fichas.",
		toca = "Toca una casilla con punto: ahí sí puedes poner.",
	},

	-- LA GALERÍA (bajo tierra)
	gomoku = {
		meta = "Junta cinco piedras tuyas seguidas.",
		pasos = {
			"Por turnos, pon una piedra en un cruce libre.",
			"Las piedras no se mueven ni se comen.",
			"La línea puede ir de lado, de pie o en diagonal.",
		},
		gana = "Gana quien junta cinco seguidas.",
		toca = "Toca un cruce libre para poner tu piedra.",
	},
	hex = {
		meta = "Haz un camino de fichas que una tus dos lados.",
		pasos = {
			"Las rojas unen el borde de arriba con el de abajo; las azules, los dos lados (mira los bordes de color).",
			"Por turnos, pon una ficha en un hexágono libre. Las fichas no se mueven.",
			"Cada hexágono toca a seis vecinos: el camino puede torcer.",
		},
		gana = "Gana quien une sus dos bordes. En el Hex nunca hay empate.",
		toca = TOCA_PONER,
	},
	ultimate = {
		meta = "Nueve tres en raya dentro de uno grande.",
		pasos = {
			"Ganas un tablero pequeño haciendo tres en raya en él.",
			"La casilla donde juegas manda al otro al tablero pequeño que está en ese mismo sitio.",
			"Si ese tablero ya está ganado o lleno, el otro juega donde quiera.",
		},
		gana = "Gana quien hace tres en raya con los tableros pequeños ganados.",
		toca = "Toca una casilla con punto (son las que puedes usar).",
	},
	go = {
		meta = "Rodea más terreno que el otro.",
		pasos = {
			"Por turnos, pon una piedra en un cruce libre.",
			"Si rodeas piedras del otro hasta dejarlas sin ningún cruce libre al lado, te las llevas.",
			"Cuando ya no quede nada útil, toca Pasar. Si los dos pasan seguidos, se acaba.",
		},
		gana = "Se cuentan piedras y terreno rodeado; las blancas suman 6,5 de ventaja por empezar segundas.",
		toca = "Toca un cruce libre, o el botón Pasar.",
	},
	mancala = {
		meta = "Junta en tu granero más semillas que el otro.",
		pasos = {
			"Toca un hoyo de tu fila: coges sus semillas y las vas dejando de una en una hacia tu granero.",
			"Si la última cae en tu granero, vuelves a jugar.",
			"Si cae en un hoyo tuyo vacío, te llevas también las semillas del hoyo de enfrente.",
		},
		gana = "Cuando una fila se queda vacía, se acaba: gana quien tiene más semillas.",
		toca = "Toca uno de tus hoyos con semillas.",
	},
	nim = {
		meta = "No te lleves el último palito.",
		pasos = {
			"Hay cuatro filas de palitos (1, 3, 5 y 7).",
			"En tu turno, toca un palito: te llevas ese y todos los de su derecha en esa fila.",
			"Solo puedes coger de una fila cada vez.",
		},
		gana = "Quien se lleva el último palito, pierde.",
		toca = "Toca el palito desde el que quieres llevarte.",
	},
	zorro = {
		meta = "Trece gansos contra un zorro.",
		pasos = {
			"Los gansos se mueven por las líneas de punto en punto, nunca hacia atrás.",
			"El zorro va por las líneas hacia cualquier lado (también atrás) y come saltando sobre un ganso a un punto libre; puede encadenar saltos.",
		},
		gana = "Los gansos ganan si encierran al zorro. El zorro gana si se come ocho gansos.",
		toca = TOCA_MOVER,
	},
	hasami = {
		meta = "Atrapa fichas del otro entre dos tuyas.",
		pasos = {
			"Mueve una ficha en línea recta, tantas casillas como quieras, como la torre del ajedrez.",
			"Si dejas fichas del otro en medio de dos tuyas (en recto), te las llevas.",
		},
		gana = "Gana quien se lleva cinco fichas del otro.",
		toca = TOCA_MOVER,
	},
	avance = {
		meta = "Llega con una ficha a la última fila.",
		pasos = {
			"Tus fichas avanzan una casilla: recto o en diagonal.",
			"Solo puedes comer en diagonal.",
		},
		gana = "Gana quien llega primero al otro lado (o deja al otro sin fichas).",
		toca = TOCA_MOVER,
	},
	clobber = {
		meta = "Sé el último que puede mover.",
		pasos = {
			"El tablero empieza lleno.",
			"En tu turno, mueve una piedra tuya encima de una del otro que esté al lado (no en diagonal): la del otro se va.",
			"Siempre hay que comer: no se puede mover a un hueco.",
		},
		gana = "Quien no puede mover, pierde.",
		toca = TOCA_MOVER,
	},
	konane = {
		meta = "Sé el último que puede saltar.",
		pasos = {
			"El tablero empieza lleno, con dos huecos en el centro.",
			"Salta en línea recta sobre una piedra del otro a un hueco; puedes seguir saltando en la misma dirección.",
			"Cada piedra saltada se va del tablero.",
		},
		gana = "Quien no puede saltar, pierde.",
		toca = TOCA_MOVER,
	},
	alquerque = {
		meta = "Las damas de hace mil años: come las fichas del otro.",
		pasos = {
			"Muévete por las líneas a un punto libre de al lado, nunca hacia atrás.",
			"Comes saltando una ficha del otro. Si puedes comer, tienes que hacerlo, y los saltos se encadenan.",
		},
		gana = "Gana quien deja al otro sin fichas o sin jugadas.",
		toca = TOCA_MOVER,
	},
	tablut = {
		meta = "El ajedrez vikingo: el rey quiere escapar.",
		pasos = {
			"Todas las fichas, el rey también, se mueven en línea recta, como la torre.",
			"Te llevas una ficha del otro si la dejas entre dos tuyas (en recto).",
			"Al rey hay que rodearlo por los cuatro lados.",
		},
		gana = "Los defensores ganan si el rey llega a un borde. Los atacantes, si lo rodean.",
		toca = TOCA_MOVER,
	},
	ataxx = {
		meta = "Termina con más fichas de tu color.",
		pasos = {
			"Mueve a una casilla de al lado y te clonas (sale una ficha nueva).",
			"Mueve a dos casillas y saltas (la ficha se va de donde estaba).",
			"Las fichas del otro que queden pegadas a la tuya se vuelven tuyas.",
		},
		gana = "Cuando nadie puede mover o se acaban las fichas de uno, gana quien tiene más.",
		toca = TOCA_MOVER,
	},
	serpientes = {
		meta = "Llega el primero a la casilla 100.",
		pasos = {
			"Tira el dado y avanza esas casillas.",
			"Si caes al pie de una escalera, subes. Si caes en la cabeza de una serpiente, bajas.",
			"Para ganar hay que caer justo en la 100.",
		},
		gana = "Gana quien llega primero a la 100.",
		toca = "Toca el botón Tirar el dado.",
	},
}
