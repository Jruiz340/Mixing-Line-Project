--!strict
-- DialogosDuelo (ModuleScript) · líneas en español para BurbujasDialogo (PD.decir / GolemSonidos.decir).
-- Claves: quien -> situación -> lista de líneas (se elige una al azar).
-- {n} = jugador, {g} = ganador, {q} = líneas en pista, {t} = total, {b} = bpm, {d} = giros dorados, {p} = puntos, {r} = ronda, {k} = rango.
local D = {}

D.paco_bocina = {
	bienvenida = {
		"¡Buenas tardes, queridos oyentes! Les habla Paco Bocina desde la pista del Duelo de Líneas.",
		"¡Pasen, pasen! Hasta cuatro líneas, una pista, ¡y un solo superviviente!",
		"¡Micrófono abierto! Pisen una marca de cola y entran en la próxima ronda.",
	},
	reglas = {
		"Toca para girar y tu línea gira en el siguiente tiempo. ¡Ni antes ni después!",
		"Si tocas justo en el tiempo, ese tramo sale dorado. ¡Brillo y puntos extra!",
		"Chocas con un muro o con una línea… ¡y fuera! La última línea en pie gana la ronda.",
		"Recoge las notas doradas de la pista, pero ojo: el camino corto suele ser una trampa.",
	},
	bots = {
		"¿Faltan rivales? Activo a los autómatas de Tomasa. ¡Muerden poco, pero muerden!",
		"Con la palanca en verde, los huecos vacíos los llenan bots. ¡Nunca jugarás solo!",
	},
	cuenta = { "¡Tres… dos… uno… ¡VÍA LIBRE!", "Motores en marcha… ¡tres, dos, uno, ya!" },
	giro_dorado = {
		"¡GIRO DORADO de {n}! ¡Clavado al compás!",
		"¡Qué precisión! {n} pinta la pista de oro.",
		"¡Dorado! Lo apunto en la libreta con tinta de la buena.",
	},
	choque = {
		"¡Uuuy! ¡{n} se estrella! ¡Fin del trayecto!",
		"¡CRASH! {n} no vio venir esa línea.",
		"¡Contra el muro! {n} pasa a la grada.",
	},
	choque_doble = { "¡Choque frontal! ¡Los dos a la grada! ¡Esto no lo había visto ni mi abuela!", "¡Cabeza contra cabeza! ¡Nadie cede, nadie sobrevive!" },
	quedan = { "Quedan {q} de {t} líneas en pista.", "¡{q} supervivientes! ¡La pista se estrecha!" },
	tempo = { "¡El metrónomo acelera! {b} por minuto.", "¡Sube el tempo! ¡Los reflejos al rojo vivo!" },
	ronda = { "¡Fin de la ronda {r}! Gana {g}.", "¡Ronda para {g}! Esto se decide en la siguiente." },
	ganador = {
		"¡{g} es la última línea en pie! ¡GANADOR DEL DUELO!",
		"¡Tenemos campeón! ¡{g}, con {d} giros dorados!",
		"¡Histórico, señoras y señores! ¡{g} se lleva el duelo!",
	},
	record = { "¡Récord del servidor! {p} puntos. ¡Que lo graben en latón!", "¡Nuevo récord! Mi monóculo se ha empañado." },
	espectador = { "Desde la grada se ve todo, ¿eh? ¡Anima a tu favorito!", "¡Siéntate, que aún queda duelo!" },
	idle = { "Probando, probando… uno, dos, tres… ¡sí, se me oye hasta en la plaza!", "Mi libreta tiene trescientos giros dorados apuntados. Quiero el trescientos uno." },
}

D.tomasa_remaches = {
	invitar = { "La pista está recién pintada. Si vas a chocar, que sea con estilo.", "Pisa la marca. Y no me rayes el borde." },
	reglas = { "Gira en el tiempo, no en el pánico.", "Los muros no se mueven. Tú sí. Piénsalo.", "Deja hueco detrás de ti. El hueco es vida." },
	bots = { "Mis autómatas no se cansan, pero tampoco tienen corazón. Gánales.", "Bots listos. Engrasados, que conste." },
	choque = { "Otro rastro que borrar… ay, mis rodillas.", "Eso ha dejado marca. En el suelo y en tu orgullo.", "¡Mi borde! Bueno… se remacha." },
	entre_rondas = { "Un momento, que borro la pista.", "Rodillo, tiza, y como nueva.", "Dejadme cinco segundos y un poco de aceite." },
	animar = { "Vamos, que lo tienes. Respira y gira.", "Tú tranquila, tú tranquilo: tiempo, giro, tiempo." },
	ganador = { "Bien jugado, {g}. Eso ha sido de los buenos.", "Final apretado. Se me ha metido tiza en el ojo, no es nada." },
	perdedor = { "Toma un caramelo. Los que pierden siempre se llevan uno.", "Cuarenta años aquí y aún choco al aparcar. Ánimo." },
	idle = { "Cuarenta años pintando rayas. Y todas rectas.", "Este remache baila. Lo noto.", "Si alguien ve mi lápiz… ah, está en el moño." },
}

D.golem_guardagujas = {
	saludo = { "Fsss… Don Agujas, guardagujas jefe. Puntualidad, por favor.", "Fsss. Agujas a punto. Vías libres." },
	cuenta = { "Semáforo arriba… ¡vía libre!", "Fsss… tres, dos, uno… ¡salida!" },
	giro_dorado = { "¡FIIIU! Un giro en hora. Me emociono.", "Fsss… exacto como un horario. Bravo." },
	choque = { "¡Descarrilamiento! Fsss… qué disgusto.", "Ay, ay, ay… eso no estaba en el horario." },
	ganador = { "La aguja no miente: gana {g}.", "Fsss… última línea en servicio: {g}." },
	esperar = { "El próximo duelo sale… cuando lleguéis.", "Fsss… la aguja busca norte. Y jugadores." },
	tempo = { "Aumento de velocidad. Agarraos.", "Fsss… más compás, más vapor." },
}

D.TIPO = {
	bienvenida = "grito", invitar = "grito", cuenta = "grito", giro_dorado = "grito", choque = "grito", choque_doble = "grito",
	ganador = "grito", record = "grito", tempo = "grito", ronda = "grito",
	reglas = "dialogo", bots = "dialogo", quedan = "dialogo", animar = "dialogo", entre_rondas = "dialogo", perdedor = "dialogo",
	idle = "pensamiento", esperar = "pensamiento", espectador = "dialogo",
}

local rng = Random.new()
function D.linea(quien: string, situacion: string, datos: { [string]: any }?): string?
	local q = D[quien]
	local lista = q and q[situacion]
	if type(lista) ~= "table" or #lista == 0 then return nil end
	local s: string = lista[rng:NextInteger(1, #lista)]
	if datos then
		s = s:gsub("{(%w+)}", function(k) return if datos[k] ~= nil then tostring(datos[k]) else "" end)
	end
	return s
end

return D
