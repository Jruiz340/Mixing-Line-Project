--!strict
-- DialogosCampanas (ModuleScript) · líneas en español para BurbujasDialogo (PC.decir / GolemSonidos.decir).
-- Claves: quien -> situación -> lista de líneas (se elige una al azar).
-- {n} = jugador, {c} = canción, {b} = campana (Do, Re, Mi, Sol, La, Do agudo), {a} = armonía %, {k} = rango, {x} = notas, {h} = humanos.
local D = {}

D.golem_fundidor = {
	saludo = { "¡Hmmm! Tío Crisol, fundidor. Seis campanas, ninguna desafinada. Jamás. Nunca. ¡Hmmm!", "¿Vienes a tocar? Pisa un círculo y esa campana es tuya. Trátala bien: la fundí yo." },
	reglas = {
		"Cada uno es una campana. Cuando tu nota baje por el carril y toque la línea… ¡TAÑE!",
		"Las notas largas se mantienen pulsadas hasta que acaben. No me sueltes antes, ¿eh?",
		"Si nadie falla una frase entera, la campana mayor repica y nos da armonía a todos.",
		"¿Faltan campaneros? Mis autómatas de latón cubren las campanas vacías. Fallan poco… casi nada… a veces.",
	},
	cuenta = { "Martillo arriba… ¡din, don, din… YA!", "Hmmm… afinadas… preparadas… ¡a repicar!" },
	nota = { "Hmmmmm… {b}. Perfecto. Como siempre.", "Escucha cómo canta el {b}. Eso es bronce de verdad." },
	perfecta = { "¡Clavada! Eso suena a campana nueva.", "¡Hmmm! Ni yo la habría tocado mejor. Bueno, sí. Pero casi." },
	fallo = { "¡Te adelantaste! El bronce no perdona… pero yo sí. Por esta vez.", "Hmmm… esa sonó a cazuela. Siguiente." },
	armonia = { "¡FRASE PERFECTA! ¡Me arden los mofletes!", "¡Eso! ¡Todo el coro a una! ¡Que suene la mayor!" },
	bravo = { "¡REPIQUE COMPLETO! Lo apunto en el muro del taller.", "¡Hmmm! ¡Hmmm! …Estoy orgulloso. No se lo digáis a nadie." },
	aplausos = { "Buen toque. Mañana, mejor. El bronce siempre quiere más.", "No está mal… para no ser fundidores." },
	silencio = { "Hmmm. Las campanas también descansan. Volved mañana.", "Hasta la mejor campana se raja una vez. Se refunde y listo." },
	esperar = { "Las campanas esperan campaneros…", "¿Quién toca hoy «{c}»? Hmmm…" },
	idle = { "Este horno no se apaga desde hace cien años. Ni en verano.", "La campanita del cinturón da un La perfecto. La uso para afinar a los pájaros." },
}

D.adelina_repiques = {
	bienvenida = { "¡¿QUÉ?! ¡AH, QUE VIENES A TOCAR! ¡PASA, CORAZÓN!", "¡BIENVENIDO A LA CAMPANERÍA! ¡HABLA FUERTE, QUE LAS CAMPANAS ME DEJARON SORDA!" },
	contar = { "¡DIN… DON… DIN… DON! ¡ASÍ, CON EL CORAZÓN!", "¡UN, DOS… DIN-DON! ¡SIN PRISA, QUE LAS CAMPANAS NO CORREN!" },
	armonia = { "¡ESO ES UN REPIQUE! ¡COMO EN LA BODA DE LA PANADERA!", "¡QUÉ BIEN SUENA! ¡Hasta lo he oído yo!" },
	fallo = { "¡¿CÓMO?! ¡Ah, que se te escapó! ¡Tranquilo, a mí en el cuarenta y dos se me cayó la soga!", "¡OTRA VEZ, CARIÑO! ¡CON CALMA!" },
	boda = { "Esta canción la toqué en la boda de mis vecinos… ¡llovió confeti tres días!", "¡En mi boda repicaron las seis! Y mi marido no oyó el «sí, quiero» por culpa del campanario…" },
	bravo = { "¡QUÉ ALEGRÍA! ¡Os habéis ganado un chocolate caliente!", "¡ESO! ¡A ESTE PASO ME JUBILO!" },
	silencio = { "¡NO PASA NADA! ¡Yo tardé veinte años en aprender!", "¡MAÑANA MÁS, CORAZONES!" },
	esperar = { "¡¿Alguien más?! ¡Faltan campaneros!", "Din… don… ¿se oye algo? ¡No oigo nada!" },
	idle = { "¡¿EH?! ¡Ah, nada, era el viento!", "Setenta años tocando… ¡y aún me pongo nerviosa!" },
}

D.gaspar_cigueno = {
	saludo = { "Gaspar Cigüeño, cartero oficial de la torre. Llego un minuto antes. Siempre. Clac-clac.", "Buenos días. Traigo la partitura de hoy: «{c}». Firme aquí… con el pie, si quiere." },
	partitura = { "Partitura entregada a las {h} campanas. Ni una arruga. Clac-clac.", "Esta viene de muy lejos… *suspiro*… como yo." },
	cuenta = { "Clac… clac… clac… ¡clac!", "Puntuales, por favor. La música es correo urgente." },
	armonia = { "¡Clac-clac-clac! ¡Qué precisión! Ni el correo del rey.", "¡Eso sí que es llegar a tiempo!" },
	fallo = { "Un pelín tarde. Como un sello mal pegado.", "*suspiro* …Le pasa hasta a las mejores cigüeñas." },
	nostalgia = { "Esta melodía me recuerda a mi nido del sur… *suspiro larguísimo*", "Cuando suena lenta, me entran ganas de emigrar. Pero me quedo. Por vosotros." },
	bravo = { "¡Repique completo! Lo mando por correo certificado a todo el pueblo.", "¡Clac-clac! ¡Aleteo de honor para los campaneros!" },
	silencio = { "Devuelto al remitente… mañana lo reenviamos mejor.", "No se preocupen: yo también perdí una carta. Una. En 1997." },
	esperar = { "Correo para quien pise un círculo…", "Faltan {h} minutos para… no, segundos. Clac." },
	idle = { "Mi nido tiene vistas a las seis campanas. Duermo poco.", "Una vez repartí una partitura a un búho. Desafinaba de noche." },
}

D.TIPO = {
	saludo = "dialogo", bienvenida = "grito", reglas = "dialogo", cuenta = "grito", nota = "dialogo", perfecta = "grito", fallo = "dialogo",
	armonia = "grito", bravo = "grito", aplausos = "grito", silencio = "dialogo", contar = "grito", boda = "dialogo", partitura = "dialogo",
	nostalgia = "pensamiento", esperar = "pensamiento", idle = "pensamiento",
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
