--[[
	World
	El mundo de un nivel como DATOS, para la simulacion (ver Run): de donde
	sale la linea, donde esta la meta, que se pisa, con que se choca, los
	triggers y lo que se recoge. No crea ninguna parte; responde preguntas.

	Lo arman igual el jugador (LineClient), el "probar aqui" del editor
	(Playtest), el Revisor (Review) y el juez del servidor (ProgressService),
	y los cuatro reciben exactamente el mismo mundo: por eso no pueden
	discrepar, y por eso una corrida inventada no se puede colar.

	EL MODELO NUEVO (ver el README): no hay ruta, ni tiempos de giro, ni
	lados. Todo lo pone el autor con piezas: INICIO, META, suelo, solidos,
	giros, velocidades, impulsos, diamantes, coronas y checkpoints.
]]

local Stage = require(script.Parent.Stage)
local Chart = require(script.Parent.Chart)
local Run = require(script.Parent.Run)

local World = {}

-- Los topes de lo que se recoge: coronas tres, como siempre.
World.CROWNS = 3
World.MAX_CHECKPOINTS = 20

--[[
	El mundo de un nivel, sacado de las piezas que construyo el autor.

	El suelo mas bajo del nivel decide a partir de donde una caida se da por
	perdida: asi un nivel que pasa a 300 studs de altura funciona igual que uno
	a ras, sin que el autor tenga que configurar nada.
]]
function World.forRun(level, levelId)
	local _floors, solids, marks = Stage.judge(level, levelId)
	local floors = _floors

	local lowest = nil
	for _, f in ipairs(floors) do
		local bottom = f.y0 or f.y or 0
		if lowest == nil or bottom < lowest then
			lowest = bottom
		end
	end

	local speedTimes = table.clone(marks.speedTimes or {})
	table.sort(speedTimes, function(a, b) return a.t < b.t end)
	local turnTimes = table.clone(marks.turnTimes or {})
	table.sort(turnTimes, function(a, b) return a.t < b.t end)

	local jumps = {}
	for _, j in ipairs(marks.jumps or {}) do
		if j.box then
			local trigger = table.clone(j.box)
			trigger.rise = j.rise or 14
			table.insert(jumps, trigger)
		end
	end

	-- Lo que se recoge, con sus topes (las coronas son tres, como siempre).
	local function capped(list, max)
		local out = {}
		for i, item in ipairs(list or {}) do
			if i > max then
				break
			end
			table.insert(out, { x = item.x, z = item.z, y = item.y })
		end
		return out
	end

	return {
		start = marks.start or { x = 0, z = 0, dir = Vector3.new(1, 0, 0) },
		-- Cuantas marcas de inicio hay de verdad (el Revisor avisa si no es 1).
		starts = marks.starts or 0,
		finishes = marks.finishes or {},
		speed = Chart.speed(level),
		floors = floors,
		solids = solids,
		turns = marks.turns or {},
		-- Giros por tiempo: { t, t1, side } (tocar entre t y t1 gira a side).
		turnTimes = turnTimes,
		boosts = marks.boosts or {},
		jumps = jumps,
		times = speedTimes,
		deathY = (lowest or 0) - Run.FALL_OUT,
		-- Lo que se recoge al pasar. Su sitio es su sitio: ya no sale de
		-- ninguna ruta.
		diamonds = capped(marks.diamonds, World.MAX_DIAMONDS),
		crowns = capped(marks.crowns, World.CROWNS),
		hearts = capped(marks.checkpoints, World.MAX_CHECKPOINTS),
		-- El tempo, para medir el ritmo de los toques (ver Run.accuracy).
		bpm = level.bpm,
		firstBeatOffset = level.firstBeatOffset or 0,
		-- Lo que dura el nivel cuando se completa (ver World.lengthOf).
		length = World.lengthOf(level),
	}
end

-- Cuantos diamantes puede tener un nivel como mucho.
World.MAX_DIAMONDS = 40

--[[
	LO QUE DURA UN NIVEL. Antes lo decía el último giro; ahora no hay giros, y
	el nivel se acaba cuando la línea toca la meta. Para el porcentaje del HUD
	y para el récord ("llegaste al 60 %") hace falta saberlo, y la mejor fuente
	es la de verdad: el tiempo de la corrida con la que el autor COMPLETÓ el
	nivel al verificarlo (EditorStore.verify lo guarda en meta.length). Si no
	lo hay, lo que dura la canción si se sabe, y si no, nada: el porcentaje se
	calcula contra la canción en el cliente.
]]
function World.lengthOf(level)
	local length = level.length
	if typeof(length) ~= "number" or length ~= length or length <= 0 then
		local scene = level.scene
		length = typeof(scene) == "table" and typeof(scene.meta) == "table" and scene.meta.length or nil
	end
	if typeof(length) ~= "number" or length ~= length or length <= 0 then
		return nil
	end
	return length
end

return World
