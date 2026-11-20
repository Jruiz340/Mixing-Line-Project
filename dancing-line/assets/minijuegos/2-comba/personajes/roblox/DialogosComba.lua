--!strict
-- DialogosComba (ModuleScript) · líneas en español para BurbujasDialogo (PC.decir / GolemSonidos.decir).
-- Claves: quien -> situación -> lista de líneas (se elige una al azar).
-- {n} = nombre del jugador, {s} = saltos, {q} = quedan en pie, {t} = total, {b} = bpm, {r} = rango, {g} = ganador.
local D = {}

D.pita_cuentasaltos = {
	bienvenida = {
		"¡Comba oficial! Súbete al círculo antes del tres-dos-uno. Ni un segundo después.",
		"Pita Cuentasaltos, árbitra. Yo cuento, tú saltas. Así de fácil, así de serio.",
		"Bienvenido. Cronómetro listo, silbato listo… ¿y esas piernas?",
	},
	reglas = {
		"La cuerda toca el suelo en cada tiempo: ¡salta justo ahí!",
		"Si la música se calla, ¡quieto! Saltar en un silencio te enreda.",
		"Cada ocho saltos sube el tempo. El último en pie gana.",
	},
	cuenta = { "¡Tres… dos… uno… ¡ya!", "En posición… ¡tres, dos, uno!" },
	silencio = { "¡Silencio! ¡Nadie se mueve!", "¡Quietos! Eso no era un tiempo.", "Shhh… ¡pies en el suelo!" },
	tempo = { "¡Tempo arriba! {b} por minuto.", "Más rápido. Lo dice el cronómetro, no yo." },
	doble = { "¡Doble tiempo! La cuerda pasa dos veces: ¡salto alto!", "¡A doble! Un salto, dos vueltas. Que no se enreden los cordones." },
	eliminado = { "¡Fuera! {n} se ha enredado.", "Pitido: {n}, al banco. Bien saltado.", "¡Enredo! {n} queda de espectador." },
	quedan = { "Quedan {q} de {t}.", "{q} en pie. Esto se pone serio." },
	racha = { "{s} saltos sin fallo. Apuntado.", "Racha de {s}. Precisión de reloj." },
	ganador = { "¡Último en pie: {g}! Pies de Compás oficiales.", "Se acabó. Gana {g} con {s} saltos." },
	record = { "Nuevo récord del servidor: {s} saltos. Lo grabo en la placa.", "¡Récord! {s}. Mi cronómetro está temblando." },
	solo = { "Tú contra el récord. Que no te tiemble el pulso.", "Sin rivales, pero la placa mira." },
	idle = { "Cuarenta y tres… no, cuarenta y cuatro. Siempre cuento algo.", "Este silbato necesita una pausa. Yo no." },
}

D.tito_cordel = {
	invitar = {
		"¡Comba de los golems! ¡Hasta doce saltadores! ¡Pisa la alfombra y entras!",
		"¡Ven, ven! ¡Que esta cuerda la he trenzado yo y no muerde!",
		"¡Se buscan pies valientes! ¡La siguiente ronda empieza ya!",
	},
	presentar = { "¡Con ustedes… Tío Molinete y Doña Badajo, los giradores más famosos del barrio!", "¡Aplausos para los golems de la cuerda!" },
	animar = { "¡Vamos, vamos, vamos! ¡Ese salto es histórico!", "¡Arriba esas rodillas!", "¡Eso es! ¡Como un muelle!" },
	silencio = { "Uuuy… ¡aguanta, aguanta!", "¡No piques, que es un amago!" },
	eliminado = { "¡Noooo! Bueno, ¡desde el banco se anima igual!", "¡Ay, qué enredo! ¡A la próxima la clavas!", "¡Tropiezo de leyenda! ¡Eso también cuenta!" },
	tempo = { "¡Esto se acelera! ¡Que suene la matraca!", "¡Más rápido! ¡Me encanta!" },
	ganador = { "¡{g} es el último en pie! ¡HISTÓRICO!", "¡Campeón de la comba! ¡Que alguien traiga confeti!" },
	espectador = { "¡Desde aquí también se ve genial! ¡Anima a los que quedan!", "¡Siéntate en el banco y grita conmigo!" },
	idle = { "Esta cuerda tiene trescientas vueltas de trenza. Las conté.", "¿Tiza? ¿Alguien quiere tiza?" },
}

D.golem_cabrestante = {
	saludo = { "¡JO, JO! ¡A saltar!", "Molinete listo. ¡Brazos de cabrestante!" },
	girar = { "Una vuelta… y otra… y otra…", "¡Arriba la cuerda!" },
	reir = { "¡JO, JO, JO! ¡Qué enredo tan bonito!", "¡Ja! Perdona, perdona… ¡es que te has hecho un nudo!" },
	compadecer = { "Ay… ¿estás bien? La cuerda pide perdón.", "Tranquilo, a mí también me enreda a veces." },
	celebrar = { "¡Sigues en pie! ¡JO, JO!", "¡Eso es saltar, sí señor!" },
	esperar = { "¿Saltamos? Tengo los brazos calentitos.", "La rueda gira sola si nadie viene…" },
}

D.golem_campanario = {
	saludo = { "Ding. Bienvenidos a mi comba.", "Postura. Silencio. Y a saltar." },
	silencio = { "Shhh…", "…", "¿Lo oyes? Es el silencio. Respétalo." },
	amago = { "¿Picaste? Tilín.", "Ups. Casi, querido." },
	reir = { "Tilín, tilín… perdón, se me escapa.", "Je. Qué saltito tan impaciente." },
	compadecer = { "Ay, criatura. Mañana más.", "Mi campana llora un poquito por ti." },
	celebrar = { "¡Repique de honor!", "¡Ding-dong! ¡Qué elegancia!" },
	esperar = { "La cuerda está quieta. Como debe estar… por ahora.", "Mi veleta dice que viene alguien." },
}

D.TIPO = {
	invitar = "grito", presentar = "grito", animar = "grito", ganador = "grito", record = "grito", cuenta = "grito",
	silencio = "dialogo", eliminado = "dialogo", idle = "pensamiento", esperar = "pensamiento",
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
