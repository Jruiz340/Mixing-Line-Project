--[[
	LOS EVENTOS CON ANIMALES (08/10/2026): lo que se comparte entre el
	cliente (AnimalEventsClient, que los juega con la fauna de LobbyFauna)
	y el servidor (ProgressService, que paga). Sin nada de Roblox: se
	prueba en Lune.

	Los animales viven solo en el cliente, asi que el servidor no los ve:
	se fia lo justo. Al empezar un evento el cliente avisa ("start") y el
	servidor apunta la hora y mira que estes en la zona del evento; al
	acabar ("finish") mira que haya pasado al menos `minTime` (nadie lo
	hace antes), que no se haya pasado `maxTime`, que sigas en la zona, y
	la espera entre premio y premio de ese evento (COOLDOWN). El primer
	evento de cada tipo cuenta para el logro secreto "Guardabosques"; el
	del pollito, ademas, para el secreto "Ladron de pollitos".
]]

local AnimalEvents = {}

AnimalEvents.LIST = {
	{ id = "pollito", biome = "granja", icon = "🐥", name = "¡Roba un pollito!", reward = 40, minTime = 24, maxTime = 120,
		how = "Coge un pollito... ¡y la gallina irá a por ti! Aguanta 25 segundos sin que te alcance (y sin salir de la granja)." },
	{ id = "miel", biome = "otono", icon = "🍯", name = "La miel del oso", reward = 40, minTime = 19, maxTime = 120,
		how = "Te llevaste la miel de la osa. ¡Corre! Aguanta 20 segundos sin que te atrape." },
	{ id = "cerditos", biome = "granja", icon = "🐷", name = "¡Cerditos escapados!", reward = 30, minTime = 5, maxTime = 90,
		how = "Los cerdos se emocionaron con la comida y se escaparon. Atrapa a los tres antes de 45 segundos." },
	{ id = "mono", biome = "selva", icon = "🐒", name = "El mono ladrón", reward = 30, minTime = 3, maxTime = 90,
		how = "¡Un mono te robó el plátano! Alcánzalo antes de 40 segundos." },
	{ id = "bambu", biome = "bambu", icon = "🎋", name = "Comida para el panda", reward = 30, minTime = 8, maxTime = 150,
		how = "Recoge los cuatro brotes de bambú que brillan y tráeselos al panda (90 segundos)." },
	{ id = "camellito", biome = "desierto", icon = "🐪", name = "El camellito perdido", reward = 35, minTime = 8, maxTime = 180,
		how = "Un camellito se perdió en el desierto. Encuéntralo y tráelo con la caravana (2 minutos)." },
	{ id = "pinguinos", biome = "invierno", icon = "🐧", name = "Carrera de pingüinos", reward = 25, minTime = 2, maxTime = 60,
		how = "¡Una carrera por el lago helado! Llega a la bandera antes que el pingüino." },
	{ id = "safari", biome = "sabana", icon = "📷", name = "Safari", reward = 40, minTime = 12, maxTime = 240,
		how = "Hazle una foto a seis animales distintos de la sabana: acércate a cada uno (2 minutos y medio)." },
	{ id = "rodeo", biome = "oeste", icon = "🤠", name = "Rodeo", reward = 35, minTime = 7, maxTime = 90,
		how = "¡Doma al mustang! Corre a su lado: tienes que estar cerca de él 8 segundos en total (45 segundos)." },
}
AnimalEvents.BY_ID = {}
for _, e in ipairs(AnimalEvents.LIST) do
	AnimalEvents.BY_ID[e.id] = e
end

-- Entre premio y premio del mismo evento (se puede repetir antes, sin premio).
AnimalEvents.COOLDOWN = 480

-- Los nombres de los animales (lo que sale al acercarte) y los que se
-- pueden acariciar (cuentan para el logro "Amigo de los animales").
AnimalEvents.NAMES = {
	vaca = "Vaca", caballo = "Caballo", oveja = "Oveja", perro = "Perro pastor", cerdo = "Cerdito", gallina = "Gallina", pollito = "Pollito",
	pato = "Pata", patito = "Patito", ardilla = "Ardilla", erizo = "Erizo", oso = "Osa", osezno = "Osezno", jabali = "Jabalí", zorro = "Zorro",
	conejo = "Conejo", panda = "Panda", pandita = "Pandita", grulla = "Grulla", koi = "Carpa koi", ciervo = "Ciervo", tanuki = "Tanuki",
	mono = "Mono", tucan = "Tucán", loro = "Loro", rana = "Rana", tortuga = "Tortuga", capibara = "Capibara", jaguar = "Jaguar",
	mariposa = "Mariposa", mustang = "Mustang", longhorn = "Vaca de cuernos largos", buitre = "Buitre", coyote = "Coyote",
	correcaminos = "Correcaminos", serpiente = "Serpiente", armadillo = "Armadillo", rodadora = "Rodadora", camello = "Camello",
	camellito = "Camellito", escorpion = "Escorpión", lagartija = "Lagartija", fenec = "Fénec", suricata = "Suricata", jirafa = "Jirafa",
	elefante = "Elefanta", elefantito = "Elefantito", cebra = "Cebra", leona = "Leona", leon = "León", nu = "Ñu", avestruz = "Avestruz",
	rinoceronte = "Rinoceronte", pinguino = "Pingüino", osopolar = "Osa polar", oseznopolar = "Osezno polar", foca = "Foca",
	reno = "Reno", zorroartico = "Zorro ártico", liebre = "Liebre", gato = "Gato", cabra = "Cabra", noob = "Noob",
}

--[[
	Lo que decide el servidor al acabar un evento. rec: el registro del
	jugador para los eventos { last = {[id] = os.time}, done = {[id] = true} }.
	startedAt/now: os.clock del servidor. Devuelve el registro nuevo y las
	notas (0 si aun esta en espera), o nil y el motivo.
]]
function AnimalEvents.record(raw)
	raw = typeof(raw) == "table" and raw or {}
	local rec = { last = {}, done = {} }
	for id, t in pairs(typeof(raw.last) == "table" and raw.last or {}) do
		if AnimalEvents.BY_ID[id] and typeof(t) == "number" then
			rec.last[id] = t
		end
	end
	for id, v in pairs(typeof(raw.done) == "table" and raw.done or {}) do
		if AnimalEvents.BY_ID[id] and v == true then
			rec.done[id] = true
		end
	end
	return rec
end

function AnimalEvents.finish(raw, id, startedAt, nowClock, nowTime)
	local def = AnimalEvents.BY_ID[id]
	if not def then
		return nil, "no existe"
	end
	if typeof(startedAt) ~= "number" then
		return nil, "no empezado"
	end
	local took = nowClock - startedAt
	if took < def.minTime then
		return nil, "muy rapido"
	end
	if took > def.maxTime then
		return nil, "muy tarde"
	end
	local rec = AnimalEvents.record(raw)
	rec.done[id] = true
	local last = rec.last[id]
	if last and nowTime - last < AnimalEvents.COOLDOWN then
		return rec, 0, AnimalEvents.COOLDOWN - (nowTime - last)
	end
	rec.last[id] = nowTime
	return rec, def.reward
end

--[[
	LAS TAREAS (09/10/2026): lo del menu de Interactuar (dar de comer,
	cepillar, ordeñar, recoger huevos, esquilar, lanzar el palo, montar).
	Cada una da TASK_NOTAS notas, como mucho TASK_DAILY al dia, y entre una
	y otra TASK_GAP segundos. Todas cuentan para "Cuidador"; montar cuenta
	las especies distintas para "Jinete". rec: { day, paid, total,
	rides = {[especie] = true} }.
]]
AnimalEvents.TASKS = { pet = true, feed = true, brush = true, milk = true, eggs = true, shear = true, fetch = true, ride = true }
AnimalEvents.TASK_NOTAS = 3
AnimalEvents.TASK_DAILY = 20
AnimalEvents.TASK_GAP = 3

function AnimalEvents.taskRecord(raw, day)
	raw = typeof(raw) == "table" and raw or {}
	local rec = { day = day, paid = 0, total = typeof(raw.total) == "number" and raw.total or 0, rides = {} }
	if raw.day == day and typeof(raw.paid) == "number" then
		rec.paid = raw.paid
	end
	for k, v in pairs(typeof(raw.rides) == "table" and raw.rides or {}) do
		if AnimalEvents.NAMES[k] and v == true then
			rec.rides[k] = true
		end
	end
	return rec
end

-- Hacer una tarea: el registro nuevo y las notas (0 si hoy ya se cobro el
-- tope o si es acariciar, que no paga), o nil si no vale.
function AnimalEvents.task(raw, taskId, kind, day)
	if not AnimalEvents.TASKS[taskId] or not AnimalEvents.NAMES[kind] then
		return nil
	end
	local rec = AnimalEvents.taskRecord(raw, day)
	rec.total += 1
	if taskId == "ride" then
		rec.rides[kind] = true
	end
	local notas = 0
	if taskId ~= "pet" and rec.paid < AnimalEvents.TASK_DAILY then
		rec.paid += 1
		notas = AnimalEvents.TASK_NOTAS
	end
	return rec, notas
end

function AnimalEvents.rideCount(rec)
	local n = 0
	for _ in pairs(rec.rides or {}) do
		n += 1
	end
	return n
end

-- Cuantos eventos distintos ha hecho alguna vez.
function AnimalEvents.doneCount(raw)
	local n = 0
	for _ in pairs(AnimalEvents.record(raw).done) do
		n += 1
	end
	return n
end

return AnimalEvents
