--[[
	Achievements
	Los logros: metas que dan notas y, algunos, un diseño unico (estelas y
	cabezas que no se compran). Datos y reglas, sin interfaz: el servidor
	los otorga (ProgressService) y el cliente los muestra (SkinShop, modo
	"logros"). Ver README, Fase V.

	Cada logro mide un numero de las estadisticas del jugador (Stats) y se
	cumple al llegar a su meta:
	  { id, name, desc, stat, goal, reward (notas), skin? }

	Las estadisticas salen del registro del jugador: contadores que lleva
	el servidor (_stats: corridas, muertes...) y lo que se deduce del
	progreso por nivel (diamantes, coronas, niveles perfectos...).
]]

local Achievements = {}

Achievements.LIST = {
	{ id = "primer-paso", name = "Primer paso", desc = "Completa el primer nivel", stat = "tutorial", goal = 1, reward = 50 },
	{ id = "primera-victoria", name = "¡Lo lograste!", desc = "Completa un nivel", stat = "finishes", goal = 1, reward = 50 },
	{ id = "segunda-oportunidad", name = "Segunda oportunidad", desc = "Completa un nivel continuando desde un checkpoint", stat = "continues", goal = 1, reward = 75 },
	{ id = "coleccionista", name = "Coleccionista", desc = "Junta 25 diamantes (tus mejores marcas)", stat = "diamonds", goal = 25, reward = 100 },
	{ id = "perfecto", name = "Perfecto", desc = "Recoge los 10 diamantes de un nivel", stat = "perfects", goal = 1, reward = 150, skin = "vinilo" },
	{ id = "rey", name = "Realeza", desc = "Recoge las 3 coronas de un nivel", stat = "threeCrowns", goal = 1, reward = 150, skin = "corona" },
	{ id = "ritmo-puro", name = "Ritmo puro", desc = "Completa un nivel con menos de 40 ms de error medio", stat = "precise", goal = 1, reward = 200, skin = "lava" },
	{ id = "persistente", name = "Persistente", desc = "Falla 50 veces (¡no te rindas!)", stat = "deaths", goal = 50, reward = 100 },
	{ id = "maratonista", name = "Maratonista", desc = "Juega 100 partidas", stat = "runs", goal = 100, reward = 200, skin = "aurora" },
	{ id = "ahorrador", name = "Ahorrador", desc = "Gana 2000 notas jugando", stat = "notasEarned", goal = 2000, reward = 200, skin = "estrellas" },
	{ id = "estiloso", name = "Con estilo", desc = "Consigue 5 diseños", stat = "skinsOwned", goal = 5, reward = 100, skin = "halo" },
	{ id = "creador", name = "Creador", desc = "Verifica un nivel tuyo en el editor", stat = "verified", goal = 1, reward = 150 },
	-- Los animales (08/10/2026). Los `secret` no dicen que son hasta que
	-- se consiguen (en la lista salen como "Logro secreto").
	{ id = "amigo-animales", name = "Amigo de los animales", desc = "Acaricia 15 animales de especies distintas", stat = "animalFriends", goal = 15, reward = 100 },
	{ id = "cuidador", name = "Cuidador", desc = "Haz 30 tareas con los animales (dar de comer, cepillar, ordeñar...)", stat = "animalTasks", goal = 30, reward = 150 },
	{ id = "jinete", name = "Jinete", desc = "Monta a tres animales distintos", stat = "rides", goal = 3, reward = 120 },
	{ id = "ladron-pollitos", name = "Ladrón de pollitos", desc = "Roba un pollito y aguanta 25 segundos sin que la gallina te alcance", stat = "pollito", goal = 1, reward = 150, secret = true },
	{ id = "guardabosques", name = "Guardabosques", desc = "Completa los nueve eventos de animales", stat = "animalEvents", goal = 9, reward = 300, secret = true },

	--[[
		(18/11/2026) MÁS LOGROS, MÁS VARIADOS (el dueño: "nuevos logros más
		dinámicos y variados"). Escalones de los de siempre (II y III, para
		que siempre haya una meta cerca) y metas de todo lo que hay en el
		juego: la ruleta, el cofre de racha, el desafío, los minijuegos, la
		pesca, los cubos y las Pistas. `badge`: también es una insignia de
		Roblox (Config.badges; se dan desde ProgressService).
	]]
	{ id = "niveles-4", name = "Trotamundos", desc = "Completa 4 niveles distintos", stat = "levelsDone", goal = 4, reward = 200 },
	{ id = "coleccionista-2", name = "Cazador de diamantes", desc = "Junta 100 diamantes (tus mejores marcas)", stat = "diamonds", goal = 100, reward = 250 },
	{ id = "coleccionista-3", name = "Mina de diamantes", desc = "Junta 300 diamantes", stat = "diamonds", goal = 300, reward = 500 },
	{ id = "coronas-10", name = "Diez coronas", desc = "Junta 10 coronas", stat = "crowns", goal = 10, reward = 150 },
	{ id = "coronas-30", name = "Corte real", desc = "Junta 30 coronas", stat = "crowns", goal = 30, reward = 400 },
	{ id = "perfecto-3", name = "Perfeccionista", desc = "Haz 3 niveles perfectos (todos sus diamantes)", stat = "perfects", goal = 3, reward = 300 },
	{ id = "ritmo-10", name = "Metrónomo humano", desc = "Completa 10 niveles con menos de 40 ms de error medio", stat = "precise", goal = 10, reward = 400 },
	{ id = "maratonista-2", name = "Incansable", desc = "Juega 500 partidas", stat = "runs", goal = 500, reward = 500 },
	{ id = "ahorrador-2", name = "Gran ahorro", desc = "Gana 20 000 notas jugando", stat = "notasEarned", goal = 20000, reward = 600 },
	{ id = "estiloso-2", name = "Armario lleno", desc = "Consigue 25 diseños", stat = "skinsOwned", goal = 25, reward = 300 },
	{ id = "creador-3", name = "Arquitecto", desc = "Verifica 3 niveles tuyos en el editor", stat = "verified", goal = 3, reward = 300 },
	{ id = "ruleta-1", name = "¡Gira la rueda!", desc = "Gira la Ruleta del ritmo", stat = "ruleta", goal = 1, reward = 30 },
	{ id = "ruleta-25", name = "Rueda de la fortuna", desc = "Gira la Ruleta 25 veces", stat = "ruleta", goal = 25, reward = 250 },
	{ id = "ruleta-cofre", name = "¡El cofre grande!", desc = "Gana el cofre de la Ruleta", stat = "ruletaCofre", goal = 1, reward = 150 },
	{ id = "racha-7", name = "Semana perfecta", desc = "Llega a 7 días de racha en el cofre diario", stat = "streakMax", goal = 7, reward = 300 },
	{ id = "desafio-1", name = "Retado", desc = "Supera un desafío diario", stat = "challenges", goal = 1, reward = 100 },
	{ id = "desafio-10", name = "Campeón del día", desc = "Supera 10 desafíos diarios", stat = "challenges", goal = 10, reward = 400 },
	{ id = "minijuegos-20", name = "Jugón de la plaza", desc = "Juega 20 partidas en el club o en la Galería de juegos", stat = "minigames", goal = 20, reward = 150 },
	{ id = "pesca-25", name = "Pescador", desc = "Pesca 25 peces en el lago", stat = "fish", goal = 25, reward = 150 },
	{ id = "cubo-1", name = "Curioso", desc = "Usa un cubo para probar un nivel cerrado", stat = "cubes", goal = 1, reward = 100 },
	{ id = "pista-1", name = "Pista completa", desc = "Completa todos los niveles de una Pista", stat = "pistas", goal = 1, reward = 300 },
	{ id = "caidas-500", name = "Inquebrantable", desc = "Cae 500 veces y sigue jugando", stat = "deaths", goal = 500, reward = 300, secret = true },
}

-- (18/11/2026) Los que también son INSIGNIAS de Roblox (las que existen
-- tienen su número en Config.badges; Roblox da 5 gratis al día por juego).
Achievements.BADGES = {
	"primera-victoria", "perfecto", "rey", "ritmo-puro", "racha-7",
	"maratonista", "pista-1", "creador", "coleccionista-2", "guardabosques",
}

local byId = {}
for _, a in ipairs(Achievements.LIST) do
	byId[a.id] = a
end
function Achievements.byId(id)
	return byId[id]
end

-- Los contadores que lleva el servidor (en _stats del registro).
Achievements.COUNTERS = { "runs", "deaths", "finishes", "continues", "notasEarned", "precise", "verified", "animalFriends", "pollito", "animalEvents", "animalTasks", "rides",
	-- (18/11/2026) los nuevos
	"ruleta", "ruletaCofre", "streakMax", "challenges", "minigames", "fish", "cubes", "pistas" }

function Achievements.counters(raw)
	local out = {}
	for _, key in ipairs(Achievements.COUNTERS) do
		local v = typeof(raw) == "table" and raw[key]
		out[key] = (typeof(v) == "number" and v == v) and math.max(0, math.floor(v)) or 0
	end
	return out
end

--[[
	Todas las estadisticas a partir del registro del jugador (data: lo que
	guarda ProgressService, con _stats y _wallet) y del id del tutorial.
]]
function Achievements.stats(data, tutorialId)
	local st = Achievements.counters(data and data._stats)
	st.diamonds, st.crowns, st.perfects, st.threeCrowns, st.tutorial, st.skinsOwned = 0, 0, 0, 0, 0, 0
	st.levelsDone = 0
	for id, entry in pairs(data or {}) do
		if typeof(id) == "string" and id:sub(1, 1) ~= "_" and typeof(entry) == "table" then
			local d = typeof(entry.diamonds) == "number" and entry.diamonds or 0
			local c = typeof(entry.crowns) == "number" and entry.crowns or 0
			st.diamonds += d
			st.crowns += c
			--[[
				Perfecto = TODOS los diamantes del nivel. Cada nivel trae los
				que puso su autor (`of`, lo guarda ProgressService); los
				registros de antes, sin `of`, eran de niveles de diez.
			]]
			local total = typeof(entry.of) == "number" and entry.of or 10
			if total > 0 and d >= total then
				st.perfects += 1
			end
			if c >= 3 then
				st.threeCrowns += 1
			end
			if entry.done == true then
				st.levelsDone += 1
			end
			if id == tutorialId and entry.done == true then
				st.tutorial = 1
			end
		end
	end
	local wallet = data and data._wallet
	if typeof(wallet) == "table" and typeof(wallet.skins) == "table" then
		for _, owned in pairs(wallet.skins) do
			if owned == true then
				st.skinsOwned += 1
			end
		end
	end
	return st
end

--[[
	Puntos del Salon de la fama (las estatuas del podio). Los records de
	cada nivel (diamantes y coronas, que no se pueden repetir) y cuantas
	veces se ha completado algo, para que con un solo nivel no empaten todos.
]]
function Achievements.fame(st)
	return (st.diamonds or 0) + 3 * (st.crowns or 0) + 2 * (st.finishes or 0)
end

-- Cuanto lleva de un logro: actual (sin pasarse de la meta) y meta.
function Achievements.progress(def, st)
	return math.min(st[def.stat] or 0, def.goal), def.goal
end

-- Los logros que se cumplen ahora y no estaban en `done` ({ [id] = true }).
function Achievements.newlyDone(st, done)
	local out = {}
	for _, def in ipairs(Achievements.LIST) do
		if not (done and done[def.id]) and (st[def.stat] or 0) >= def.goal then
			table.insert(out, def)
		end
	end
	return out
end

return Achievements
