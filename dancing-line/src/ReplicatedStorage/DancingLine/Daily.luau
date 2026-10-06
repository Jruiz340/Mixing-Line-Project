--[[
	Daily
	Lo que cambia cada dia (dia = dia UTC, el mismo para todos los
	servidores): el COFRE diario con racha y el DESAFIO diario. Datos y
	reglas, sin interfaz; el servidor (ProgressService) cobra y paga, el
	cliente lo muestra en la plaza (sala Desafio y cofre del tocadiscos).

	Registro del jugador: _daily = { last, streak, challenge }
	  last      ultimo dia en que abrio el cofre
	  streak    dias seguidos abriendolo
	  challenge ultimo dia en que cumplio el desafio
	  best      sus mejores puntos en el desafio de bestDay (la tabla del dia)
]]

local Daily = {}

-- Notas del cofre segun la racha (el dia 7 y siguientes, lo maximo).
Daily.CHEST = { 50, 75, 100, 150, 200, 300, 500 }
Daily.CHALLENGE_REWARD = 250

--[[
	Las reglas del desafio. need: lo que tiene que cumplir una corrida
	completada (desde el inicio, sin continuar): diamonds y crowns, cuantos
	como minimo (nil = no importa).
]]
--[[
	Cada nivel trae los diamantes que puso su autor (antes eran siempre diez),
	así que las reglas de diamantes dicen "todos" o "la mitad", y al elegir el
	desafío del día se convierten en el número de ESE nivel (ver
	Daily.challenge): el jugador lee "con los 14 diamantes", no "con todos".
]]
Daily.RULES = {
	{ id = "completar", text = "Complétalo de principio a fin, sin continuar" },
	{ id = "diamantes", text = "Complétalo con los %d diamantes", diamonds = "todos" },
	{ id = "coronas", text = "Complétalo con las 3 coronas", crowns = 3 },
	{ id = "medio", text = "Complétalo con al menos %d diamantes", diamonds = "mitad" },
}

function Daily.day(now)
	return math.floor((now or os.time()) / 86400)
end

function Daily.record(raw)
	local r = { last = -1, streak = 0, challenge = -1, best = 0, bestDay = -1 }
	if typeof(raw) == "table" then
		for key in pairs(r) do
			if typeof(raw[key]) == "number" and raw[key] == raw[key] then
				r[key] = math.floor(raw[key])
			end
		end
	end
	return r
end

-- Lo que daria el cofre hoy con esa racha (1 = primer dia).
function Daily.chestReward(streak)
	return Daily.CHEST[math.clamp(streak, 1, #Daily.CHEST)]
end

--[[
	Abrir el cofre en el dia `today`. Devuelve el registro nuevo y las
	notas, o nil y el motivo. Un dia sin abrir rompe la racha.
]]
function Daily.claim(record, today)
	if record.last == today then
		return nil, "ya"
	end
	local out = table.clone(record)
	out.streak = (record.last == today - 1) and record.streak + 1 or 1
	out.last = today
	return out, Daily.chestReward(out.streak)
end

--[[
	LOS NIVELES DEL DESAFIO (06/10/2026): si el dueño marco alguno como
	"Diario" (al aceptarlo en la revision, o en la pestana Oficiales del
	panel Revisar), solo esos; si no, todos. Ordenados por id para que
	todos los servidores repartan igual el mismo dia.
	isDaily(id) -> true si ese nivel esta marcado.
]]
function Daily.pool(levels, isDaily)
	local marked = {}
	for _, id in ipairs(levels) do
		if isDaily and isDaily(id) then
			table.insert(marked, id)
		end
	end
	local out = table.clone(#marked > 0 and marked or levels)
	table.sort(out)
	return out
end

--[[
	El desafio del dia: un nivel de la lista (que se reparte por dia) y una
	regla. Si el nivel no tiene coronas, la regla de coronas no toca.
	levels: ids en orden; crownsOf(id): cuantas coronas tiene ese nivel.
]]
function Daily.challenge(today, levels, crownsOf)
	if #levels == 0 then
		return nil
	end
	local levelId = levels[today % #levels + 1]
	--[[
		Lo que tiene el nivel. `crownsOf` devuelve { crowns, diamonds }; por
		compatibilidad, si devuelve solo un número es el de coronas (y los
		diamantes, los diez de antes).
	]]
	local info = crownsOf and crownsOf(levelId) or 0
	if typeof(info) ~= "table" then
		info = { crowns = tonumber(info) or 0, diamonds = 10 }
	end
	local crowns, diamonds = info.crowns or 0, info.diamonds or 0

	local rules = {}
	for _, rule in ipairs(Daily.RULES) do
		local resolved = nil
		if rule.diamonds == "todos" then
			if diamonds >= 1 then
				resolved = { id = rule.id, diamonds = diamonds, text = string.format(rule.text, diamonds) }
			end
		elseif rule.diamonds == "mitad" then
			if diamonds >= 2 then
				local half = math.ceil(diamonds / 2)
				resolved = { id = rule.id, diamonds = half, text = string.format(rule.text, half) }
			end
		elseif not rule.crowns or crowns >= rule.crowns then
			resolved = rule
		end
		if resolved then
			table.insert(rules, resolved)
		end
	end
	return { day = today, levelId = levelId, rule = rules[(today * 7) % #rules + 1], reward = Daily.CHALLENGE_REWARD }
end

--[[
	Puntos de una corrida que cumple el desafio, para la tabla del dia:
	diamantes y coronas, y hasta 100 por precision (accuracy = a cuanto del
	golpe de la cancion cayeron los toques, de media, en segundos; ver
	Run.accuracy. nil = no se pudo medir, sin bonus).
]]
function Daily.score(diamonds, crowns, accuracy)
	local precision = 0
	if typeof(accuracy) == "number" and accuracy == accuracy then
		precision = math.floor(math.clamp(100 - accuracy * 1000, 0, 100))
	end
	return (diamonds or 0) * 10 + (crowns or 0) * 30 + precision
end

-- Si una corrida cumple la regla (completada desde el inicio).
function Daily.passes(rule, finished, fromCheckpoint, diamonds, crowns)
	if not finished or fromCheckpoint then
		return false
	end
	if rule.diamonds and (diamonds or 0) < rule.diamonds then
		return false
	end
	if rule.crowns and (crowns or 0) < rule.crowns then
		return false
	end
	return true
end

return Daily
