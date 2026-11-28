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
Minigames.WINDOW = 6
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
	-- (18/11/2026) la pesca nueva: más especies (tallas y dificultad en Pesca)
	{ id = "trucha", name = "Trucha arcoíris", icon = "🐟", rarity = "común", notas = 3, weight = 18 },
	{ id = "perca", name = "Perca del lago", icon = "🐠", rarity = "común", notas = 2, weight = 18 },
	{ id = "anguila", name = "Anguila", icon = "🐟", rarity = "poco común", notas = 7, weight = 6 },
	{ id = "koi", name = "Koi del jardín", icon = "🐠", rarity = "raro", notas = 12, weight = 2.6 },
	{ id = "lucio", name = "Lucio", icon = "🐟", rarity = "raro", notas = 14, weight = 2.2 },
	{ id = "esturion", name = "Esturión ancestral", icon = "🐟", rarity = "épico", notas = 45, weight = 0.7 },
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

--[[
	LOS MINIJUEGOS DEL PARQUE (06/10/2026): Eco del Ritmo (simon), Baldosas
	Locas (tiles), Lluvia de Notas (notes) y el Laberinto (maze). Los tres
	primeros pagan por puntos (rate por punto, hasta cap); el laberinto da
	un premio fijo. Cada juego tiene su espera entre premio y premio, y lo
	que se gana con los de puntos tiene un tope por dia (DAILY_CAP), para
	que no sean una fabrica de notas. El registro va en _games:
	{ day, earned, last = { [juego] = os.time } }.
]]
Minigames.GAMES = {
	-- (19/11/2026) Eco del ritmo, Baldosas locas, Lluvia de notas y el
	-- laberinto se quitaron; los minijuegos nuevos se añaden aquí.
	-- EL TAMBOR DEL COMPÁS: el cliente manda las frases superadas (0..12):
	-- 2 notas por frase, como mucho 24 por partida, 30 s entre premios.
	tambor = { rate = 2, cap = 12, cooldown = 30 },
	-- LA COMBA DE LOS GOLEMS: el cliente manda floor(saltos / 2) (+6 si gana),
	-- 24 como mucho = 12 notas por ronda; el servidor lo recorta además con lo
	-- que validó él (CombaServidor.scoreMaximo, en ProgressService)
	comba = { rate = 0.5, cap = 24, cooldown = 30 },
	-- EL DUELO DE LÍNEAS: el cliente manda lo que ganó en la partida
	-- (min(25, 2 + puntos // 6 + 7 si gana), DueloLogica); el servidor lo
	-- recorta con lo que simuló él (DueloServidor.scoreMaximo, en ProgressService)
	duelo = { rate = 1, cap = 25, cooldown = 60 },
	-- LA ORQUESTA DEL GRANERO: director hasta 40 (precisión y Armonía, +10 %
	-- con la Ovación llena), público hasta 8 por palmas; el servidor lo recorta
	-- con lo que juzgó él (OrquestaServidor.scoreMaximo, en ProgressService)
	orquesta = { rate = 1, cap = 40, cooldown = 30 },
	-- LA CAMPANERÍA: todo el coro cobra lo mismo (precisión de los humanos x 20
	-- + armonía x 10, hasta 30; 5 si acertó menos del 25 %); el servidor lo
	-- recorta con lo que juzgó él (CampanasServidor.scoreMaximo)
	campanas = { rate = 1, cap = 30, cooldown = 30 },
	-- Los juegos de mesa del club (los cobra el servidor, BoardService:
	-- ganar a una persona 15, empatar 5, ganar a la maquina 5).
	mesa = { rate = 1, cap = 15, cooldown = 120 },
}
Minigames.DAILY_CAP = 200

function Minigames.gamesRecord(raw, day)
	raw = typeof(raw) == "table" and raw or {}
	local rec = { day = day, earned = 0, last = {} }
	if raw.day == day and typeof(raw.earned) == "number" then
		rec.earned = raw.earned
	end
	if typeof(raw.last) == "table" then
		for id, t in pairs(raw.last) do
			if Minigames.GAMES[id] and typeof(t) == "number" then
				rec.last[id] = t
			end
		end
	end
	return rec
end

--[[
	Cobrar una partida. score: los puntos (el servidor no se los cree del
	todo: se recortan a cap). Devuelve el registro nuevo y las notas, o nil,
	el motivo y (si es la espera) los segundos que faltan.
]]
function Minigames.claimGame(raw, id, score, now, day)
	local game = Minigames.GAMES[id]
	if not game then
		return nil, "no existe"
	end
	local rec = Minigames.gamesRecord(raw, day)
	local last = rec.last[id]
	if last and now - last < game.cooldown then
		return nil, "espera", game.cooldown - (now - last)
	end
	local notas
	if game.fixed then
		notas = game.fixed
	else
		if typeof(score) ~= "number" or score ~= score or score < 0 then
			return nil, "puntos raros"
		end
		local points = math.min(math.floor(score), game.cap)
		notas = math.floor(points * game.rate)
		notas = math.min(notas, Minigames.DAILY_CAP - rec.earned)
		if notas <= 0 then
			if rec.earned >= Minigames.DAILY_CAP then
				return nil, "tope"
			end
			rec.last[id] = now
			return rec, 0
		end
		rec.earned += notas
	end
	rec.last[id] = now
	return rec, notas
end


-- El diploma de la Academia del Editor (una vez en la vida).
Minigames.TUTOR_REWARD = 100

-- "7:05" para los segundos que faltan.
function Minigames.clock(seconds)
	seconds = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

return Minigames
