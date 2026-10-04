--[[
	Convert — leer los niveles del modelo viejo

	El modelo viejo guardaba un nivel como una LISTA DE SEGUNDOS DE GIRO, y de
	ahí se derivaba todo: el camino, el suelo, los diamantes, los checkpoints.
	El nuevo no tiene camino: tiene una salida, una meta, suelo de verdad y
	triggers (ver Run y el README, "EL MODELO NUEVO").

	Este archivo es el ÚNICO sitio del juego que todavía sabe cómo era el
	modelo viejo. Lo usa para convertir, al cargarlos, los niveles que ya
	existían (el Tutorial, los de la comunidad, los borradores del editor), así
	que nadie tiene que migrar nada a mano y ningún nivel se pierde. La
	conversión es pura y determinista: el cliente y el servidor la hacen cada
	uno por su lado y llegan a los mismos datos, que es lo que hace falta para
	que el juez no discrepe.

	Lo que hace con un nivel viejo:

	  - recorre la ruta vieja y deja una LOSA DE SUELO debajo de cada tramo
	    (con el borde oscuro del camino de antes), del ancho del camino;
	  - pone la MARCA DE INICIO en el origen, mirando hacia donde salía, y la
	    MARCA DE FINAL al acabar la cola, que es donde terminaba de verdad;
	  - pone como piezas los 10 diamantes automáticos, las coronas y los
	    checkpoints que antes salían de la ruta o de segundos de la canción;
	  - y SOLO DONDE HACE FALTA, un trigger de giro.

	Ese último punto es el importante: en el modelo nuevo el toque del jugador
	gira alternando lado, que es exactamente lo que hacía el viejo cuando el
	nivel no traía lados a medida. Así que un nivel normal convertido no tiene
	ni un trigger: se juega igual que antes, tocando. Solo los giros que el
	autor había marcado "al mismo lado" (`spins`) necesitan uno.
]]

local Config = require(script.Parent.Config)
local Theme = require(script.Parent.Theme)

local Convert = {}

-- Lo que sobra el camino después del último giro, en segundos.
Convert.TAIL_SECONDS = 2
-- Los diamantes automáticos de un nivel viejo.
Convert.DIAMONDS = 10
-- Si un nivel viejo no traía cajas checkpoint, traía estas tres.
Convert.AUTO_CHECKPOINTS = { 0.25, 0.5, 0.75 }

local DIR_A = Vector3.new(1, 0, 0)

local function round(n)
	return math.floor(n * 1000 + 0.5) / 1000
end

----------------------------------------------------------------------
-- El modelo viejo: de segundos de giro a una ruta
----------------------------------------------------------------------

local function rotate(dir, side)
	if side < 0 then
		return Vector3.new(dir.Z, 0, -dir.X)
	end
	return Vector3.new(-dir.Z, 0, dir.X)
end

local function spinAt(spins, i)
	local given = spins and spins[i]
	if given == 1 or given == -1 then
		return given
	end
	return (i % 2 == 1) and 1 or -1
end

-- Los segundos de giro de un nivel viejo: a mano (`turns`) o por compases
-- (`sections`, los niveles de archivo de antes del editor).
function Convert.times(level)
	if typeof(level.turns) == "table" and #level.turns > 0 then
		return table.clone(level.turns)
	end
	if typeof(level.sections) ~= "table" then
		return {}
	end
	local spb = 60 / (level.bpm or 120)
	local beat, times = 0, {}
	for _, section in ipairs(level.sections) do
		for _ = 1, section.turns or 0 do
			beat += section.beats or 1
			table.insert(times, (level.firstBeatOffset or 0) + beat * spb)
		end
	end
	return times
end

local function speedOf(level)
	return (level.studsPerBeat or 7) * (level.bpm or 120) / 60
end
Convert.speed = speedOf

-- La dirección de cada tramo (1..count) y las esquinas (0 es el origen).
local function route(times, speed, spins)
	local dirs, corners = {}, { [0] = Vector3.zero }
	local dir = DIR_A
	local previous = 0
	for i = 1, #times + 1 do
		dirs[i] = dir
		if i <= #times then
			corners[i] = corners[i - 1] + dir * speed * (times[i] - previous)
			previous = times[i]
			dir = rotate(dir, spinAt(spins, i))
		end
	end
	return dirs, corners
end

-- Dónde pasaba la línea ideal en el segundo t (si t cae a menos de `margin`
-- de un giro, se corre al medio del tramo, como hacía el modelo viejo).
local function pointAt(dirs, corners, times, speed, t, margin)
	local k = 1
	while k <= #times and t > times[k] do
		k += 1
	end
	local t0 = (k > 1) and times[k - 1] or 0
	local t1 = times[k] or (t0 + Convert.TAIL_SECONDS)
	if margin and (t - t0 < margin or t1 - t < margin) and t1 > t0 then
		t = (t0 + t1) / 2
	end
	return corners[k - 1] + dirs[k] * speed * (t - t0), t
end

-- En qué segundo pasaba la ruta más cerca de (x, z).
local function routeTime(dirs, corners, times, speed, x, z)
	local bestT, bestD = 0, math.huge
	for i = 1, #times + 1 do
		local a = corners[i - 1]
		local b = corners[i] or (a + dirs[i] * speed * Convert.TAIL_SECONDS)
		local dx, dz = b.X - a.X, b.Z - a.Z
		local len2 = dx * dx + dz * dz
		local k = len2 > 0 and math.clamp(((x - a.X) * dx + (z - a.Z) * dz) / len2, 0, 1) or 0
		local d = math.sqrt((x - (a.X + dx * k)) ^ 2 + (z - (a.Z + dz * k)) ^ 2)
		if d < bestD then
			bestD = d
			bestT = ((i > 1) and times[i - 1] or 0) + math.sqrt(len2) * k / speed
		end
	end
	return bestT
end

-- Yaw para que la cara frontal de una pieza mire hacia `dir` (la cara frontal
-- sin girar apunta a -Z: -Z es 0, +X es -90, +Z es 180 y -X es 90).
function Convert.yawFor(dir)
	if math.abs(dir.X) > 0.5 then
		return dir.X > 0 and -90 or 90
	end
	return dir.Z > 0 and 180 or 0
end

----------------------------------------------------------------------
-- Piezas
----------------------------------------------------------------------

local function rgb(color)
	return { math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5) }
end

local function part(fields)
	return {
		t = "part",
		shape = fields.shape or "Block",
		n = fields.n,
		p = { round(fields.p.X), round(fields.p.Y), round(fields.p.Z) },
		r = { 0, fields.yaw or 0, 0 },
		s = { round(fields.s.X), round(fields.s.Y), round(fields.s.Z) },
		c = fields.c or { 200, 200, 200 },
		m = fields.m or "SmoothPlastic",
		tr = fields.tr or 0,
		a = fields.a,
	}
end

-- Si unos datos ya tienen marca de inicio (o sea, ya son del modelo nuevo).
local function hasStart(objects)
	for _, obj in ipairs(objects or {}) do
		if typeof(obj) == "table" and typeof(obj.a) == "table" and obj.a.Start == true then
			return true
		end
	end
	return false
end

local function hasMarker(objects, attr)
	for _, obj in ipairs(objects or {}) do
		if typeof(obj) == "table" and typeof(obj.a) == "table" and obj.a[attr] == true then
			return true
		end
	end
	return false
end

-- Las marcas de un tipo que ya traía el nivel, con su sitio.
local function markers(objects, attr)
	local out = {}
	for _, obj in ipairs(objects or {}) do
		if typeof(obj) == "table" and typeof(obj.a) == "table" and obj.a[attr] == true and typeof(obj.p) == "table" then
			table.insert(out, { x = obj.p[1], z = obj.p[3] })
		end
	end
	return out
end

----------------------------------------------------------------------
-- Convertir
----------------------------------------------------------------------

--[[
	Si un nivel (sus datos de editor, o un nivel de archivo) es del modelo
	viejo: trae giros (o compases) y no trae marca de inicio. Un nivel NUEVO
	sin marca de inicio todavía (recién creado) no es viejo: no tiene giros.
]]
function Convert.isOldData(data)
	return typeof(data) == "table"
		and typeof(data.turns) == "table" and #data.turns > 0
		and not hasStart(data.objects)
end

--[[
	Los datos de un nivel viejo, pasados al modelo nuevo. `extra` son cosas
	que solo traen los niveles de archivo: { crownTimes, checkpointTimes,
	sections }. Devuelve los datos nuevos y un resumen de lo que hizo.
]]
function Convert.data(data, extra)
	extra = extra or {}
	local meta = data.meta or {}
	local level = {
		bpm = meta.bpm, studsPerBeat = meta.studsPerBeat, firstBeatOffset = meta.firstBeatOffset,
		turns = data.turns, sections = extra.sections,
	}
	local times = Convert.times(level)
	local speed = speedOf(level)
	local spins = data.spins
	local dirs, corners = route(times, speed, spins)
	local theme = Theme.get({ theme = meta.theme })

	local objects = {}
	-- Lo que ya tenía el nivel se queda: no dependía de la ruta.
	for _, obj in ipairs(data.objects or {}) do
		table.insert(objects, obj)
	end

	--[[
		EL SUELO. Una losa por tramo, más la cola. Del ancho del camino (o del
		campo, si el nivel era de campo), con la cara de arriba en 0 como
		antes, los colores alternos del camino viejo y su borde oscuro debajo:
		convertido, el nivel se ve como se veía.
	]]
	local width = math.max(Config.pathWidth, typeof(meta.fieldWidth) == "number" and meta.fieldWidth or 0)
	local half = Config.pathWidth / 2
	local thick = Config.pathHeight
	for i = 1, #times + 1 do
		local from = corners[i - 1]
		local length = (i <= #times) and (corners[i] - from).Magnitude or speed * Convert.TAIL_SECONDS
		local dir = dirs[i]
		local alongX = math.abs(dir.X) > 0.5
		-- Cada losa se queda con la esquina en la que termina: así las
		-- esquinas quedan cerradas sin que dos losas compartan cara (dos caras
		-- iguales a la misma altura parpadean).
		local back = (i == 1) and half or -half
		local long = math.max(length + half + back, 0.1)
		local mid = from + dir * ((long / 2) - back)
		local size = alongX and Vector3.new(long, thick, width) or Vector3.new(width, thick, long)
		table.insert(objects, part({
			n = "Suelo", p = mid + Vector3.new(0, -thick / 2, 0), s = size,
			c = rgb((i % 2 == 0) and theme.pathAlt or theme.path), a = { Floor = true },
		}))
		table.insert(objects, part({
			n = "Borde", p = mid + Vector3.new(0, -thick / 2 - 0.45, 0),
			s = size + Vector3.new(1.1, 0, 1.1), c = rgb(theme.edge),
		}))
	end

	--[[
		LOS GIROS QUE NECESITAN TRIGGER. En el modelo nuevo la alternancia
		sigue al ÚLTIMO giro, venga del jugador o de un trigger (ver `side` en
		Run.new): después de girar a un lado, el siguiente toque gira al otro.
		Así que un giro solo necesita trigger si va AL MISMO LADO QUE EL
		ANTERIOR; todos los demás los hace el jugador tocando, igual que antes.

		(Comparar con "el giro N alterna según si N es par", que era la regla
		vieja, pondría triggers de más: después de un trigger la cuenta del
		jugador ya no es la del índice.)

		`taps` son los segundos en que el jugador tiene que tocar en el nivel
		convertido: los de sus giros viejos menos los que hace un trigger.
	]]
	local triggers = 0
	local taps = {}
	local natural = 1
	for i = 1, #times do
		local side = spinAt(spins, i)
		if side == natural then
			table.insert(taps, times[i])
		else
			local dir = dirs[i]
			local alongX = math.abs(dir.X) > 0.5
			-- La caja empieza EN la esquina: el giro salta justo al llegar.
			table.insert(objects, part({
				n = "Giro", p = corners[i] + dir * 1 + Vector3.new(0, 1, 0),
				s = alongX and Vector3.new(2, 2, width) or Vector3.new(width, 2, 2),
				c = { 255, 196, 92 }, m = "Neon", tr = 0.4, a = { TurnHere = side },
			}))
			triggers += 1
		end
		natural = -side
	end

	--[[
		LO QUE SE RECOGE. Los diez diamantes automáticos (repartidos por la
		canción, corridos al medio del tramo si caían en una esquina) pasan a
		ser piezas, salvo los que el autor ya había sustituido por uno puesto a
		mano (cada uno a mano ocupaba el sitio del automático más cercano en el
		tiempo). Las coronas y cajas que un nivel de archivo daba por segundo,
		y los tres checkpoints automáticos de los niveles sin cajas, igual.
	]]
	local last = times[#times] or 0
	local function diamondAt(pos)
		table.insert(objects, part({
			n = "Diamante", p = pos + Vector3.new(0, Config.lineHeight + 0.9, 0),
			s = Vector3.new(1.6, 1.6, 1.6), c = rgb(theme.corner), m = "Neon", tr = 0.35,
			a = { Diamond = true },
		}))
	end
	if last > 0 then
		local auto = {}
		for i = 1, Convert.DIAMONDS do
			local pos, t = pointAt(dirs, corners, times, speed, last * (i - 0.5) / Convert.DIAMONDS, 0.3)
			auto[i] = { pos = pos, t = t }
		end
		local hand = markers(data.objects, "Diamond")
		local placed = {}
		for _, d in ipairs(hand) do
			table.insert(placed, routeTime(dirs, corners, times, speed, d.x, d.z))
		end
		table.sort(placed)
		local used = {}
		for i = 1, math.min(#placed, #auto) do
			local best, gap = nil, math.huge
			for j, a in ipairs(auto) do
				if not used[j] and math.abs(a.t - placed[i]) < gap then
					best, gap = j, math.abs(a.t - placed[i])
				end
			end
			if best then
				used[best] = true
			end
		end
		for j, a in ipairs(auto) do
			if not used[j] then
				diamondAt(a.pos)
			end
		end
	end

	local function atTimes(list, attr, n, shape, size, color, material)
		for _, t in ipairs(list or {}) do
			if typeof(t) == "number" then
				local pos = pointAt(dirs, corners, times, speed, t, 0.3)
				table.insert(objects, part({
					n = n, shape = shape, p = pos + Vector3.new(0, 1.5, 0), s = size,
					c = color, m = material, tr = 0.35, a = { [attr] = true },
				}))
			end
		end
	end
	atTimes(extra.crownTimes, "Crown", "Corona", "Cylinder", Vector3.new(0.6, 2.2, 2.2), { 255, 205, 70 }, "Neon")
	local hearts = extra.checkpointTimes
	if (not hearts or #hearts == 0) and not hasMarker(data.objects, "Checkpoint") and last > 0 then
		hearts = {}
		for _, fraction in ipairs(Convert.AUTO_CHECKPOINTS) do
			local _, t = pointAt(dirs, corners, times, speed, last * fraction, 0.4)
			table.insert(hearts, t)
		end
	end
	atTimes(hearts, "Checkpoint", "Checkpoint", "Block", Vector3.new(3, 3, 3), { 255, 90, 110 }, "Glass")

	-- La salida, mirando hacia donde arrancaba la línea, y la meta al final de
	-- la cola, que es donde el nivel acababa de verdad.
	table.insert(objects, part({
		n = "Inicio", p = Vector3.new(0, 1, 0), s = Vector3.new(4, 2, 4), yaw = Convert.yawFor(dirs[1]),
		c = { 120, 230, 160 }, m = "Neon", tr = 0.4, a = { Start = true },
	}))
	local lastCorner = corners[#times]
	local finishAt = lastCorner + dirs[#times + 1] * (speed * Convert.TAIL_SECONDS)
	local endAlongX = math.abs(dirs[#times + 1].X) > 0.5
	table.insert(objects, part({
		n = "Final", p = finishAt + Vector3.new(0, 1, 0),
		s = endAlongX and Vector3.new(4, 2, width) or Vector3.new(width, 2, 4),
		c = { 255, 196, 92 }, m = "Neon", tr = 0.4, a = { Finish = true },
	}))

	local newMeta = table.clone(meta)
	newMeta.freeform = nil
	newMeta.fieldWidth = nil
	-- Lo que dura: hasta tocar la meta (ver World.lengthOf).
	if typeof(newMeta.length) ~= "number" then
		newMeta.length = round(last + Convert.TAIL_SECONDS)
	end
	return {
		version = data.version,
		meta = newMeta,
		objects = objects,
		-- Ya no hay ruta: eso es todo el cambio.
		turns = {},
	}, { triggers = triggers, slabs = #times + 1, speed = speed, taps = taps }
end

-- Lo que un nivel convertido NO conserva: lo que solo tenía sentido con ruta.
local ROUTE_ONLY = {
	turns = true, sections = true, spins = true, crownTimes = true,
	checkpointTimes = true, fieldWidth = true, freeform = true,
}

--[[
	Un NIVEL (la tabla que usan el juego y el juez: la de Chart.getLevel o la
	de LevelData.toLevel) pasado al modelo nuevo si hace falta. Si ya es
	nuevo, devuelve el mismo, sin tocarlo. Se guarda lo convertido: convertir
	es barato pero no gratis, y se pide en cada partida.
]]
local cache = setmetatable({}, { __mode = "k" })

function Convert.level(level)
	if typeof(level) ~= "table" then
		return level
	end
	if cache[level] then
		return cache[level]
	end
	local scene = typeof(level.scene) == "table" and level.scene or nil
	local isOld
	if scene then
		isOld = Convert.isOldData(scene)
	else
		-- Un nivel de archivo de antes: giros o compases, y nada construido.
		isOld = (typeof(level.turns) == "table" and #level.turns > 0) or typeof(level.sections) == "table"
	end
	if not isOld then
		cache[level] = level
		return level
	end

	local data = scene or {
		version = 1,
		meta = {
			name = level.name, theme = level.theme, audioId = level.audioId, bpm = level.bpm,
			firstBeatOffset = level.firstBeatOffset, studsPerBeat = level.studsPerBeat,
			fieldWidth = level.fieldWidth, updated = 0,
		},
		turns = Convert.times(level),
		spins = level.spins,
		objects = {},
	}

	local converted, info = Convert.data(data, {
		crownTimes = level.crownTimes,
		checkpointTimes = level.checkpointTimes,
	})

	local out = {}
	for key, value in pairs(level) do
		if not ROUTE_ONLY[key] then
			out[key] = value
		end
	end
	out.length = out.length or converted.meta.length
	out.turns = {}
	out.scene = converted
	out.dataId = level.dataId
	--[[
		La SOLUCIÓN: los segundos en que hay que tocar para completarlo (sus
		giros viejos menos los que hace un trigger). Es la prueba de que el
		nivel convertido se puede pasar, y lo que usan las pruebas para
		comprobarlo con cada nivel del juego.
	]]
	out.solution = info.taps
	cache[level] = out
	return out
end

return Convert
