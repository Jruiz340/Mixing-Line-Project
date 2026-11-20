--!strict
-- DialogosTambor (ModuleScript) · líneas en español para BurbujasDialogo (PN.decir / GolemSonidos.decir).
-- Claves: quien -> situación -> lista de líneas (se elige una al azar). {n} = nombre del jugador, {p} = puntos, {r} = rango.
-- tipo sugerido por situación en TIPO (dialogo | grito | pensamiento).
local D = {}

D.maestra_celestina = {
	bienvenida = {
		"¡Bienvenido a mi escenario! Aquí se aprende con las orejas antes que con las manos.",
		"Pasa, pasa. El tambor no muerde… salvo si llegas tarde.",
		"¿Vienes a tocar? Siéntate derecho y escucha primero.",
	},
	reglas = {
		"El golem toca una frase. Tú la repites igualita: PUM en el centro, TAC en el aro.",
		"Cuatro tiempos para escuchar, cuatro para responder. Ni antes ni después.",
		"Si dudas, cuenta conmigo: un, dos, tres, cuatro.",
	},
	contar = { "Un… dos… tres… ¡cuatro!", "Y un, y dos, y tres, y…" },
	perfecto = { "¡Eso es! Justo en el pulso.", "¡Precioso! Así se toca.", "Ni un pelo de tarde. ¡Bravo!" },
	bien = { "Bien, bien. Un poquito más pegado al tiempo.", "Casi perfecto. Escucha el péndulo." },
	animar = { "No pasa nada, respira y vuelve al uno.", "¡Arriba esas baquetas! La siguiente es tuya.", "Un fallo no es una canción entera." },
	reganar = {
		"¡Ay, ay, ay! Te estás adelantando. Paciencia.",
		"Eso fue un TAC, cariño, no un PUM. Mira el aro.",
		"Las manos van con las orejas, no con los nervios.",
	},
	fiebre = { "¡Fiebre de compás! ¡Ahora doble de notas!", "¡Esto ya es una banda! ¡Sigue, sigue!" },
	resultado_S = { "Rango de oro. Me has dejado sin palabras… y eso es difícil.", "¡Sello de oro! Te guardo un sitio en mi banda." },
	resultado_A = { "Muy buen oído. Un par de ensayos más y es de oro.", "¡Rojo de honor! Estoy orgullosa." },
	resultado_B = { "Vas bien. El pulso ya lo tienes, falta la precisión.", "Sello de cobre. ¡A practicar escalas de PUM y TAC!" },
	resultado_C = { "Hoy el tambor ganó. Mañana ganas tú.", "Empezar es lo difícil. Vuelve cuando quieras." },
	despedida = { "¡Hasta el próximo ensayo!", "Practica en casa con las palmas. ¡Adiós!" },
	idle = { "¿Alguien ha visto mi otra baqueta? Ah, en el moño.", "Este péndulo va un pelín rápido… o soy yo." },
}

D.don_garzon = {
	invitar = {
		"¡Damas, caballeros y criaturas! ¡Suban al escenario del Tambor del Compás!",
		"¡Se busca valiente con buen oído! ¡Pase a la fila, no muerde nadie!",
		"¡Último aviso! ¡El golem está afinado y con ganas!",
	},
	presentar = {
		"¡Desde las entrañas de la cueva… el puntual, el exacto, el inigualable… GOLEM METRÓNOMO!",
		"¡Con ustedes, la maestra Celestina Redobles y su fiel péndulo andante!",
	},
	anunciar_jugador = { "¡En el tambor, {n}! ¡Un aplauso!", "¡{n} sube al escenario! ¡Silencio en la sala… bueno, no tanto!" },
	duo = { "¡Duelo de eco! ¡Dos tambores, un solo ganador!", "¡Cara a cara! ¡Que hable el compás!" },
	frase = { "¡Frase número {p}!", "¡Atención a esta, que viene con truco!" },
	fiebre = { "¡FIEBRE! ¡El público se levanta!", "¡Esto arde! ¡Doble puntuación!" },
	fallo = { "¡Uy! ¡El público contiene la respiración!", "¡Tranquilos, tranquilos, que el show continúa!" },
	record = { "¡NUEVO RÉCORD! ¡Que conste en acta!", "¡Récord del escenario! ¡Lo apunto en mi tarjetero!" },
	resultado = { "¡{p} puntos y sello {r}! ¡Ovación!", "¡Qué actuación! ¡{p} puntos!" },
	nervioso = { "Ejem… ¿sigue funcionando este megáfono?", "Un silencio dramático… demasiado dramático." },
	despedida = { "¡Gracias, gracias! ¡Vuelvan pronto al Tambor del Compás!", "¡El escenario les espera! ¡Buenas noches!" },
}

D.golem_metronomo = {
	escucha = { "Escucha.", "Atento al uno.", "Primero oír. Luego tocar." },
	tu_turno = { "Tu turno.", "Repite.", "Ahora tú. A tiempo." },
	aprobar = { "A tiempo. Como debe ser.", "Correcto.", "Mm. Aceptable. Muy aceptable." },
	decepcion = { "Medio tiempo tarde.", "Eso no estaba en la partitura.", "Otra vez. Desde el uno." },
	fiebre = { "…Tic. Tac. ¡TIC-TAC!", "Esto… me gusta." },
	victoria = { "Puntualidad impecable. Mis respetos.", "Hoy has marcado tú el compás." },
	esperar = { "Tic… tac… ¿nadie?", "El tiempo no espera. Yo sí, un poco." },
}

D.TIPO = {
	invitar = "grito", presentar = "grito", anunciar_jugador = "grito", duo = "grito", fiebre = "grito", record = "grito",
	reganar = "dialogo", animar = "dialogo", idle = "pensamiento", nervioso = "pensamiento", esperar = "pensamiento",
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
