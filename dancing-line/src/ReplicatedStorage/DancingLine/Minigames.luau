--[[
	MINIJUEGOS DE LA PLAZA (05/10/2026): las cuentas, sin nada de Roblox
	(se prueban en Lune). Las usa el servidor para decidir los premios; el
	cliente solo muestra.

	LA TORRE DEL RITMO (parkour): llegar arriba da notas. La primera vez de
	tu vida, un premio grande; despues, uno normal cada `cooldown`
	segundos (subir otra vez antes no da nada, para que no sea una fabrica
	de notas). El registro va en _parkour: { last, count }.
]]

local Minigames = {}

Minigames.PARKOUR = { reward = 30, first = 120, cooldown = 600 }

function Minigames.parkourRecord(raw)
	raw = typeof(raw) == "table" and raw or {}
	return {
		last = typeof(raw.last) == "number" and raw.last or 0,
		count = typeof(raw.count) == "number" and raw.count or 0,
	}
end

-- Reclamar la cima en el instante `now` (os.time()). Devuelve el registro
-- nuevo y las notas, o nil y los segundos que faltan.
function Minigames.parkour(raw, now)
	local record = Minigames.parkourRecord(raw)
	local rules = Minigames.PARKOUR
	if record.count > 0 and now - record.last < rules.cooldown then
		return nil, rules.cooldown - (now - record.last)
	end
	local notas = record.count == 0 and rules.first or rules.reward
	return { last = now, count = record.count + 1 }, notas
end

--[[
	LA PESCA, en la punta del muelle del lago. Se lanza (el servidor elige
	cuando pica: entre BITE[1] y BITE[2] segundos), y cuando pica hay
	WINDOW segundos para tocar con la aguja en la zona verde. Si se toca
	bien, el servidor tira los dados (Minigames.fish) y da lo que salga.

	Lo que puede picar: { id, name, icon, rarity, notas, weight }. Lo raro
	(peso pequeno) se multiplica por la suerte (el potenciador de pesca).
	Dos premios especiales: el diseño "Pececito" y el titulo "Pescador
	Legendario"; si ya los tienes, salen como un cofre de notas.

	El registro va en _fishing: { count, caught = { [id] = n } }.
]]
Minigames.BITE = { 2, 6 }
Minigames.WINDOW = 4
Minigames.RARE_WEIGHT = 5

Minigames.FISH = {
	{ id = "plateado", name = "Pececito plateado", icon = "🐟", rarity = "común", notas = 1, weight = 40 },
	{ id = "carpa", name = "Carpa naranja", icon = "🐠", rarity = "común", notas = 2, weight = 25 },
	{ id = "globo", name = "Pez globo", icon = "🐡", rarity = "poco común", notas = 4, weight = 14 },
	{ id = "bota", name = "Una bota vieja", icon = "👢", rarity = "¿basura?", notas = 0, weight = 10 },
	{ id = "cangrejo", name = "Cangrejo", icon = "🦀", rarity = "poco común", notas = 5, weight = 6 },
	{ id = "pulpo", name = "Pulpo", icon = "🐙", rarity = "raro", notas = 8, weight = 3 },
	{ id = "dorado", name = "Pez dorado", icon = "✨", rarity = "épico", notas = 25, weight = 1.5 },
	{ id = "tesoro", name = "Cofre del lago", icon = "💰", rarity = "épico", notas = 60, weight = 0.6 },
	{ id = "pececito", name = "¡El Pececito mágico!", icon = "🐟", rarity = "legendario", notas = 0, weight = 0.35, skin = "pez" },
	{ id = "titulo", name = "¡Título: Pescador Legendario!", icon = "🎣", rarity = "legendario", notas = 0, weight = 0.35, title = "pescador" },
}

function Minigames.fishRecord(raw)
	raw = typeof(raw) == "table" and raw or {}
	local rec = { count = typeof(raw.count) == "number" and raw.count or 0, caught = {} }
	if typeof(raw.caught) == "table" then
		for id, n in pairs(raw.caught) do
			if typeof(id) == "string" and typeof(n) == "number" then
				rec.caught[id] = n
			end
		end
	end
	return rec
end

-- Lo que pesa cada cosa con una suerte dada (lo raro sube con la suerte).
function Minigames.fishWeights(luck)
	local list = {}
	for _, fish in ipairs(Minigames.FISH) do
		local w = fish.weight
		if w < Minigames.RARE_WEIGHT then
			w *= (luck or 1)
		end
		table.insert(list, w)
	end
	return list
end

-- Que pica, con un numero de 0 a 1 (`roll`) y la suerte.
function Minigames.fish(roll, luck)
	local weights = Minigames.fishWeights(luck)
	local total = 0
	for _, w in ipairs(weights) do
		total += w
	end
	local at = math.clamp(roll, 0, 0.999999) * total
	for i, w in ipairs(weights) do
		if at < w then
			return Minigames.FISH[i]
		end
		at -= w
	end
	return Minigames.FISH[#Minigames.FISH]
end

-- Si el toque llega a tiempo: despues de picar y antes de que se escape
-- (con medio segundo de gracia por el viaje de la red).
function Minigames.reelInTime(castAt, bite, now)
	return now >= castAt + bite - 0.5 and now <= castAt + bite + Minigames.WINDOW + 0.5
end

-- El diploma de la Academia del Editor (una vez en la vida).
Minigames.TUTOR_REWARD = 100

-- "7:05" para los segundos que faltan.
function Minigames.clock(seconds)
	seconds = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

return Minigames
