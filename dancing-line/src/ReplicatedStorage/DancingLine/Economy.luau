--[[
	Economy (13/11/2026) — LA ECONOMÍA, FASE C de PLAN_HISTORIA_Y_ECONOMIA.md.

	Las reglas que aprobó el dueño, en un solo sitio y sin tocar Roblox (se
	prueban en Lune). El servidor (ProgressService) las aplica; el cliente
	solo las enseña.

	1. SE PAGA POR PROGRESAR, NO POR REPETIR. Antes cada partida completada
	   pagaba 20 + 3 por diamante + 6 por corona SIEMPRE (≈ 2.000 notas por
	   hora repitiendo un nivel dominado). Ahora:
	     - completar por PRIMERA vez:            +150
	     - completar otra vez:                   +20, y +20 más si es la
	                                             primera vez HOY en ese nivel
	     - sin acabar:                           hasta 10 por lo recorrido
	     - diamantes y coronas: SOLO los nuevos (lo que supera tu mejor marca
	       en ese nivel): 3 y 6 cada uno.
	2. CORAZONES (los "latidos" de la historia): revivir en el checkpoint
	   cuesta uno. Se empieza con 3, se guardan 10 como mucho. Se ganan con el
	   cofre (1; 3 el día 7 de racha), al completar un nivel por primera vez
	   (1) y con el desafío diario (1). Con notas son CAROS (el dueño): 150
	   uno, 650 cinco. En el nivel de aprender (Primera Luz) revivir es
	   gratis. Si no tienes corazones ni notas para uno, el primer revivir
	   del día va de cortesía: nadie casual se queda atascado.
	3. LA GUÍA de giros: gratis en el nivel de aprender y en tus 3 primeros
	   intentos con guía de cada nivel; después, 10 notas por un PASE de 10
	   minutos en ese nivel, o 150 para tenerla siempre en él.
	4. LA PESCA, con tope de 100 notas al día (era la única sin tope).

	Las partidas en las que reviviste no cuentan para récords, "perfecto",
	el desafío diario ni el salón de la fama: eso ya lo hacía el servidor
	(`from`), y así un corazón comprado es comodidad, no ventaja.
]]

local Economy = {}

Economy.FIRST_CLEAR = 150
Economy.REPEAT_CLEAR = 20
Economy.DAILY_FIRST = 20
Economy.PARTIAL_MAX = 10
Economy.PER_DIAMOND = 3
Economy.PER_CROWN = 6

Economy.HEART_START = 3
Economy.HEART_CAP = 10
Economy.HEART_PRICE = 150
Economy.HEART_PACK = { count = 5, price = 650 }
Economy.HEARTS_FIRST_CLEAR = 1
Economy.HEARTS_CHALLENGE = 1

Economy.GUIDE_FREE_TRIES = 3
Economy.GUIDE_PASS_PRICE = 10
Economy.GUIDE_PASS_SECONDS = 600
Economy.GUIDE_LEVEL_PRICE = 150

Economy.FISH_DAILY_CAP = 100

-- Donde se aprende: revivir y la guía, gratis.
Economy.LEARNING = { PrimeraLuz = true }

function Economy.isLearning(levelId)
	return Economy.LEARNING[levelId or ""] == true
end

----------------------------------------------------------------------
-- 1. Lo que paga una partida
----------------------------------------------------------------------

--[[
	entry: el registro del nivel ANTES de esta partida (done, diamonds,
	crowns, clearDay). run: { finished, fraction, diamonds, crowns }.
	Devuelve las notas y un desglose (para el mensaje y las métricas), y el
	clearDay nuevo (el día de hoy si completó).
]]
function Economy.runReward(entry, run, today)
	entry = entry or {}
	local parts = {}
	local total = 0
	local function add(key, n)
		if n > 0 then
			parts[key] = n
			total += n
		end
	end
	if run.finished then
		if not entry.done then
			add("firstClear", Economy.FIRST_CLEAR)
		else
			add("clear", Economy.REPEAT_CLEAR)
			if entry.clearDay ~= today then
				add("daily", Economy.DAILY_FIRST)
			end
		end
	else
		add("partial", math.floor(math.clamp(run.fraction or 0, 0, 1) * Economy.PARTIAL_MAX))
	end
	local newDiamonds = math.max(0, (run.diamonds or 0) - (entry.diamonds or 0))
	local newCrowns = math.max(0, (run.crowns or 0) - (entry.crowns or 0))
	add("diamonds", newDiamonds * Economy.PER_DIAMOND)
	add("crowns", newCrowns * Economy.PER_CROWN)
	return total, parts, run.finished and today or entry.clearDay
end

----------------------------------------------------------------------
-- 2. Corazones
----------------------------------------------------------------------

-- Lo que guarda el jugador: { hearts, courtesyDay }.
function Economy.heartsRecord(raw)
	local r = { hearts = Economy.HEART_START, courtesyDay = -1 }
	if typeof(raw) == "table" then
		if typeof(raw.hearts) == "number" and raw.hearts == raw.hearts then
			r.hearts = math.clamp(math.floor(raw.hearts), 0, Economy.HEART_CAP)
		end
		if typeof(raw.courtesyDay) == "number" then
			r.courtesyDay = raw.courtesyDay
		end
	end
	return r
end

-- Suma corazones sin pasar del tope. Devuelve el registro y cuántos entraron.
function Economy.addHearts(record, n)
	local out = table.clone(record)
	local before = out.hearts
	out.hearts = math.clamp(before + math.max(0, n or 0), 0, Economy.HEART_CAP)
	return out, out.hearts - before
end

-- Los corazones que da el cofre según la racha (3 el séptimo día).
function Economy.chestHearts(streak)
	return (streak or 0) >= 7 and 3 or 1
end

--[[
	Revivir en un nivel. Devuelve (registro nuevo, cómo):
	  "free"     el nivel de aprender
	  "heart"    gastó un corazón
	  "courtesy" sin corazones ni notas para uno: el de cortesía del día
	o (nil, "need") si hace falta comprar uno.
]]
function Economy.revive(record, levelId, notas, today)
	if Economy.isLearning(levelId) then
		return record, "free"
	end
	if record.hearts > 0 then
		local out = table.clone(record)
		out.hearts -= 1
		return out, "heart"
	end
	if (notas or 0) < Economy.HEART_PRICE and record.courtesyDay ~= today then
		local out = table.clone(record)
		out.courtesyDay = today
		return out, "courtesy"
	end
	return nil, "need"
end

--[[
	Comprar corazones con notas: count 1 (150) o 5 (650). Devuelve
	(registro, notas que quedan) o (nil, por qué).
]]
function Economy.buyHearts(record, notas, count)
	local price
	if count == 1 then
		price = Economy.HEART_PRICE
	elseif count == Economy.HEART_PACK.count then
		price = Economy.HEART_PACK.price
	else
		return nil, "no se vende"
	end
	if record.hearts + count > Economy.HEART_CAP then
		return nil, "lleno"
	end
	if (notas or 0) < price then
		return nil, "notas"
	end
	local out = Economy.addHearts(record, count)
	return out, notas - price, price
end

----------------------------------------------------------------------
-- 3. La guía
----------------------------------------------------------------------

-- Lo que guarda el jugador: { tries = { [nivel] = n }, owned = { [nivel] = true } }.
function Economy.guideRecord(raw)
	local r = { tries = {}, owned = {} }
	if typeof(raw) == "table" then
		if typeof(raw.tries) == "table" then
			for k, v in pairs(raw.tries) do
				if typeof(k) == "string" and typeof(v) == "number" then
					r.tries[k] = math.max(0, math.floor(v))
				end
			end
		end
		if typeof(raw.owned) == "table" then
			for k, v in pairs(raw.owned) do
				if typeof(k) == "string" and v == true then
					r.owned[k] = true
				end
			end
		end
	end
	return r
end

--[[
	Pedir la guía para un nivel. passUntil: hasta cuándo dura un pase ya
	pagado (os.time) o nil. Devuelve (registro, cómo, precio):
	  "learning" | "owned" | "pass" (ya pagado) | "free" (de los 3 primeros)
	  | "paid" (cobra el pase)  — o (nil, "notas") si no le alcanza.
]]
function Economy.useGuide(record, levelId, notas, now, passUntil)
	if Economy.isLearning(levelId) then
		return record, "learning", 0
	end
	if record.owned[levelId] then
		return record, "owned", 0
	end
	if passUntil and now < passUntil then
		return record, "pass", 0
	end
	local tries = record.tries[levelId] or 0
	if tries < Economy.GUIDE_FREE_TRIES then
		local out = { tries = table.clone(record.tries), owned = record.owned }
		out.tries[levelId] = tries + 1
		return out, "free", 0
	end
	if (notas or 0) < Economy.GUIDE_PASS_PRICE then
		return nil, "notas", Economy.GUIDE_PASS_PRICE
	end
	return record, "paid", Economy.GUIDE_PASS_PRICE
end

-- Tener la guía siempre en un nivel. Devuelve (registro, notas) o (nil, por qué).
function Economy.buyGuide(record, levelId, notas)
	if record.owned[levelId] or Economy.isLearning(levelId) then
		return nil, "ya"
	end
	if (notas or 0) < Economy.GUIDE_LEVEL_PRICE then
		return nil, "notas"
	end
	local owned = table.clone(record.owned)
	owned[levelId] = true
	return { tries = record.tries, owned = owned }, notas - Economy.GUIDE_LEVEL_PRICE
end

----------------------------------------------------------------------
-- 4. La pesca, con tope diario
----------------------------------------------------------------------

-- record: { day, earned }. Devuelve (registro, notas que sí paga).
function Economy.fishPay(record, notas, today)
	local r = { day = today, earned = 0 }
	if typeof(record) == "table" and record.day == today and typeof(record.earned) == "number" then
		r.earned = record.earned
	end
	local pay = math.clamp(notas or 0, 0, math.max(0, Economy.FISH_DAILY_CAP - r.earned))
	r.earned += pay
	return r, pay
end

----------------------------------------------------------------------
-- 5. LOS CUBOS (fragmentos de la Línea), 18/11/2026
----------------------------------------------------------------------
--[[
	El pedido del dueño: "para jugar niveles no desbloqueados o de otros
	biomas no conseguidos, gastándose por intento (no desbloqueando el nivel
	por siempre) y siendo también en precio de notas. No es obligatorio:
	es para los curiosos". PLAN_HISTORIA_Y_ECONOMIA.md, 2.6.
	  - Un cubo = UN intento de un nivel de una Pista aún cerrada. No la
	    abre; lo que consigas (récord, diamantes, coronas) se guarda.
	    Continuar con un corazón dentro de ese intento sí vale.
	  - Se gastan al pedirlo (UseCube) y el intento dura CUBE_TRIAL_SECONDS
	    para empezar; la primera partida desde el inicio lo consume.
	  - Se ganan: 1 la primera vez que haces un nivel PERFECTO (sin
	    revivir) y 1 al completar una Pista entera. Se empieza con 1.
	  - Con notas: CUBE_PRICE cada uno. Tope: CUBE_CAP guardados.
	  - Nunca con Robux (no dan ventaja de progreso).
]]
Economy.CUBE_START = 1
Economy.CUBE_CAP = 5
Economy.CUBE_PRICE = 300
Economy.CUBE_TRIAL_SECONDS = 20 * 60
Economy.CUBES_PERFECT = 1
Economy.CUBES_PISTA = 1

-- Lo que guarda el jugador: { cubes, trial = { level, untilT, runs } | nil }.
function Economy.cubesRecord(raw)
	local r = { cubes = Economy.CUBE_START, trial = nil }
	if typeof(raw) == "table" then
		if typeof(raw.cubes) == "number" and raw.cubes == raw.cubes then
			r.cubes = math.clamp(math.floor(raw.cubes), 0, Economy.CUBE_CAP)
		end
		local t = raw.trial
		if typeof(t) == "table" and typeof(t.level) == "string" and typeof(t.untilT) == "number" then
			r.trial = { level = t.level, untilT = t.untilT, runs = typeof(t.runs) == "number" and t.runs or 0 }
		end
	end
	return r
end

-- Suma cubos sin pasar del tope. Devuelve (registro, cuántos entraron).
function Economy.addCubes(record, n)
	local out = Economy.cubesRecord(record)
	local before = out.cubes
	out.cubes = math.clamp(before + math.max(0, n or 0), 0, Economy.CUBE_CAP)
	return out, out.cubes - before
end

-- Comprar uno con notas. Devuelve (registro, notas que quedan) o (nil, por qué).
function Economy.buyCube(record, notas)
	local r = Economy.cubesRecord(record)
	if r.cubes >= Economy.CUBE_CAP then
		return nil, "tope"
	end
	if (notas or 0) < Economy.CUBE_PRICE then
		return nil, "notas"
	end
	r.cubes += 1
	return r, notas - Economy.CUBE_PRICE
end

--[[
	Gastar un cubo en `levelId` (el servidor ya comprobó que su Pista está
	cerrada). Si ya hay un intento sin empezar en ese nivel, no gasta otro.
	Devuelve (registro, "nuevo"|"ya") o (nil, por qué).
]]
function Economy.useCube(record, levelId, now)
	local r = Economy.cubesRecord(record)
	local t = r.trial
	if t and t.level == levelId and t.runs == 0 and now <= t.untilT then
		return r, "ya"
	end
	if r.cubes <= 0 then
		return nil, "sin"
	end
	r.cubes -= 1
	r.trial = { level = levelId, untilT = now + Economy.CUBE_TRIAL_SECONDS, runs = 0 }
	return r, "nuevo"
end

--[[
	¿Vale esta partida de un nivel cerrado? `continuing` = continúa desde un
	checkpoint (con su corazón) dentro del mismo intento. La primera partida
	desde el inicio consume el intento; otra desde el inicio ya no vale.
	Devuelve (vale, registro nuevo).
]]
function Economy.trialOk(record, levelId, now, continuing)
	local r = Economy.cubesRecord(record)
	local t = r.trial
	if not t or t.level ~= levelId then
		return false, r
	end
	if continuing then
		return t.runs >= 1 and now <= t.untilT + Economy.CUBE_TRIAL_SECONDS, r
	end
	if t.runs >= 1 or now > t.untilT then
		return false, r
	end
	r.trial = { level = t.level, untilT = t.untilT, runs = 1 }
	return true, r
end

return Economy
