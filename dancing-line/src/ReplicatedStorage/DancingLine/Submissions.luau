--[[
	ENVIAR NIVELES A REVISION (06/10/2026). Un jugador con un nivel suyo
	VERIFICADO (lo completo desde el inicio despues del ultimo guardado) lo
	ENVIA al dueño con la dificultad que cree que tiene. El dueño, desde el
	boton "📋 Revisar" del lobby, ve la cola: lo juega, le pone ESTRELLAS
	(1 a 5), la dificultad final, y lo ACEPTA (pasa a oficial, en un mundo,
	y si quiere, a la lista del DESAFIO DIARIO) o lo RECHAZA (con una nota
	para el autor). El autor ve en su lista del editor como va.

	Aqui solo las reglas, sin DataStore (las prueba Submissions.spec): la
	cola es una lista de entradas
	  { id, userId, author, name, difficulty, at, status,
	    stars, final, note, decidedAt }
	status: "pending" | "accepted" | "rejected". `difficulty` es la del
	autor; `final`, la que pone el dueño. EditorService la guarda en
	MixingLine_Review_v1 (clave "queue") con UpdateAsync.
]]

local Submissions = {}

Submissions.DIFFICULTIES = {
	{ id = "facil", text = "Fácil", icon = "🟢", tint = "mint" },
	{ id = "normal", text = "Normal", icon = "🟡", tint = "butter" },
	{ id = "dificil", text = "Difícil", icon = "🟠", tint = "peach" },
	{ id = "experto", text = "Experto", icon = "🔴", tint = "coral" },
	{ id = "demonio", text = "Demonio", icon = "😈", tint = "lilac" },
}

-- Cuantos envios pendientes puede tener una cuenta a la vez.
Submissions.MAX_PENDING = 3
-- Cuantos pendientes caben en la cola entera (para no llenar el DataStore).
Submissions.MAX_QUEUE = 150
-- Cuantas decisiones viejas se guardan (para que el autor vea la suya).
Submissions.KEEP_DONE = 80
Submissions.MAX_NOTE = 120

function Submissions.difficulty(id)
	for _, d in ipairs(Submissions.DIFFICULTIES) do
		if d.id == id then
			return d
		end
	end
	return nil
end

-- "★★★☆☆"
function Submissions.starText(stars)
	stars = math.clamp(math.floor(tonumber(stars) or 0), 0, 5)
	return string.rep("★", stars) .. string.rep("☆", 5 - stars)
end

local function find(queue, id)
	for i, e in ipairs(queue) do
		if e.id == id then
			return e, i
		end
	end
	return nil
end
Submissions.find = find

-- La cola tal como llega del DataStore, sin nada raro.
function Submissions.clean(raw)
	local out = {}
	if typeof(raw) ~= "table" then
		return out
	end
	for _, e in ipairs(raw) do
		if typeof(e) == "table" and typeof(e.id) == "string" and typeof(e.userId) == "number"
			and (e.status == "pending" or e.status == "accepted" or e.status == "rejected") then
			table.insert(out, e)
		end
	end
	return out
end

-- Pendientes primero (el mas viejo arriba: se revisa por orden de
-- llegada), y luego las decisiones (la mas nueva arriba).
function Submissions.sorted(queue)
	local pending, done = {}, {}
	for _, e in ipairs(queue) do
		table.insert(e.status == "pending" and pending or done, e)
	end
	table.sort(pending, function(a, b)
		return (a.at or 0) < (b.at or 0)
	end)
	table.sort(done, function(a, b)
		return (a.decidedAt or 0) > (b.decidedAt or 0)
	end)
	return pending, done
end

-- Quita las decisiones de mas (las mas viejas).
function Submissions.trim(queue)
	local pending, done = Submissions.sorted(queue)
	for i = #done, Submissions.KEEP_DONE + 1, -1 do
		done[i] = nil
	end
	local out = {}
	for _, e in ipairs(pending) do
		table.insert(out, e)
	end
	for _, e in ipairs(done) do
		table.insert(out, e)
	end
	return out
end

--[[
	Enviar (o reenviar). entry: { id, userId, author, name, difficulty, at }.
	Devuelve la cola nueva, o nil y el motivo. Reenviar uno pendiente
	cambia su dificultad sin perder su sitio; uno rechazado vuelve a la
	cola; uno aceptado ya es oficial y no se reenvia.
]]
function Submissions.submit(queue, entry)
	if not Submissions.difficulty(entry.difficulty) then
		return nil, "elige una dificultad"
	end
	local existing = find(queue, entry.id)
	if existing and existing.userId ~= entry.userId then
		return nil, "ese nivel es de otra cuenta"
	end
	if existing and existing.status == "accepted" then
		return nil, "ya está aceptado: es oficial"
	end
	if existing and existing.status == "pending" then
		existing.difficulty = entry.difficulty
		existing.name = entry.name
		return queue
	end
	local mine, total = 0, 0
	for _, e in ipairs(queue) do
		if e.status == "pending" then
			total += 1
			if e.userId == entry.userId then
				mine += 1
			end
		end
	end
	if mine >= Submissions.MAX_PENDING then
		return nil, string.format("ya tienes %d niveles esperando revisión", Submissions.MAX_PENDING)
	end
	if total >= Submissions.MAX_QUEUE then
		return nil, "la cola de revisión está llena: prueba más tarde"
	end
	local fresh = {
		id = entry.id,
		userId = entry.userId,
		author = entry.author,
		name = entry.name,
		difficulty = entry.difficulty,
		at = entry.at,
		status = "pending",
	}
	if existing then
		local _, i = find(queue, entry.id)
		queue[i] = fresh
	else
		table.insert(queue, fresh)
	end
	return Submissions.trim(queue)
end

-- Retirar un envio pendiente (solo su autor).
function Submissions.cancel(queue, id, userId)
	local e, i = find(queue, id)
	if not e or e.userId ~= userId or e.status ~= "pending" then
		return nil, "no está en revisión"
	end
	table.remove(queue, i)
	return queue
end

--[[
	La decision del dueño. decision: { action = "accept"|"reject", stars,
	difficulty, note, at }. Devuelve la cola y la entrada, o nil y motivo.
]]
function Submissions.decide(queue, id, decision)
	local e = find(queue, id)
	if not e then
		return nil, "ese envío ya no está"
	end
	if decision.action ~= "accept" and decision.action ~= "reject" then
		return nil, "decisión rara"
	end
	local stars = math.floor(tonumber(decision.stars) or 0)
	if decision.action == "accept" and (stars < 1 or stars > 5) then
		return nil, "ponle de 1 a 5 estrellas"
	end
	e.status = decision.action == "accept" and "accepted" or "rejected"
	e.stars = math.clamp(stars, 0, 5)
	e.final = Submissions.difficulty(decision.difficulty) and decision.difficulty or e.difficulty
	e.note = typeof(decision.note) == "string" and decision.note:sub(1, Submissions.MAX_NOTE) or nil
	e.decidedAt = decision.at
	return Submissions.trim(queue), e
end

-- Lo que ve el autor en su lista: { status, difficulty, stars, note }.
function Submissions.statusOf(queue, id)
	local e = find(queue, id)
	if not e then
		return nil
	end
	return { status = e.status, difficulty = e.final or e.difficulty, stars = e.stars, note = e.note }
end

-- El texto corto de ese estado para la ficha del nivel.
function Submissions.label(review)
	if not review then
		return nil
	end
	local d = Submissions.difficulty(review.difficulty)
	local dText = d and (d.icon .. " " .. d.text) or ""
	if review.status == "pending" then
		return "📨 En revisión · " .. dText
	elseif review.status == "accepted" then
		return "✅ ¡Aceptado! " .. Submissions.starText(review.stars) .. " · " .. dText
	else
		local note = review.note and review.note ~= "" and (": " .. review.note) or ""
		return "❌ No aceptado" .. note
	end
end

return Submissions
