--[[
	Convert — pasar un nivel del modelo viejo al nuevo

	El modelo viejo guardaba un nivel como una LISTA DE SEGUNDOS DE GIRO, y de
	ahí se derivaba todo: el camino, el suelo, la cámara. El nuevo no tiene
	camino: tiene una salida, una meta, suelo de verdad, y triggers (ver Run y
	el README, "EL MODELO NUEVO").

	Esto convierte lo primero en lo segundo, para no perder los niveles que ya
	existen. Lo que hace:

	  - recorre la ruta vieja y deja una LOSA DE SUELO debajo de cada tramo,
	    del ancho del camino: el pasillo que antes se derivaba ahora son
	    piezas, como cualquier otra cosa del nivel;
	  - pone la MARCA DE INICIO en el origen, mirando hacia donde salía;
	  - pone la MARCA DE FINAL al acabar la cola, que es donde el nivel
	    terminaba de verdad;
	  - y **solo donde hace falta**, un trigger de giro.

	Ese último punto es lo importante y conviene entenderlo: en el modelo nuevo
	el toque del jugador gira alternando lado, que es exactamente lo que hacía
	el modelo viejo cuando el nivel no traía lados a medida. Así que en un
	nivel normal **no hace falta ningún trigger**: el jugador lo juega igual
	que antes, tocando. Solo los giros que el autor había marcado "al mismo
	lado" (`spins`) necesitan un trigger, porque la alternancia sola no los
	reproduce.

	Lo demás del nivel (decorado, diamantes, coronas, checkpoints, triggers,
	animaciones) se copia tal cual: eso no dependía de la ruta.
]]

local Config = require(script.Parent.Config)
local World = require(script.Parent.World)
local Chart = require(script.Parent.Chart)

local Convert = {}

-- Lo gruesas que salen las losas del suelo convertido. Suficiente para que el
-- borde se lea como un escalón y no como una hoja de papel.
Convert.SLAB = 2

-- Lo que sobresale la losa por cada punta del tramo: media anchura, para que
-- las esquinas queden cerradas y no haya un agujero donde se juntan.
local function overhang()
	return Config.pathWidth / 2
end

local function slab(x, z, sx, sz, top)
	return {
		t = "part",
		shape = "Block",
		n = "Suelo",
		p = {
			math.floor(x * 1000 + 0.5) / 1000,
			top - Convert.SLAB / 2,
			math.floor(z * 1000 + 0.5) / 1000,
		},
		r = { 0, 0, 0 },
		s = { sx, Convert.SLAB, sz },
		c = { 226, 232, 240 },
		m = "SmoothPlastic",
		tr = 0,
		a = { Floor = true },
	}
end

local function marker(x, z, sx, sz, attrs, yaw, name)
	return {
		t = "part",
		shape = "Block",
		n = name,
		p = { x, 1, z },
		r = { 0, yaw or 0, 0 },
		s = { sx, 2, sz },
		c = { 120, 230, 160 },
		m = "Neon",
		tr = 0.4,
		a = attrs,
	}
end

--[[
	El yaw que hace que la cara frontal de una pieza mire hacia `dir`. La cara
	frontal sin girar apunta a -Z, asi que: -Z es 0, +X es -90, +Z es 180 y
	-X es 90.
]]
local function yawFor(dir)
	if math.abs(dir.X) > 0.5 then
		return dir.X > 0 and -90 or 90
	end
	return dir.Z > 0 and 180 or 0
end
Convert.yawFor = yawFor

--[[
	`data` es un nivel del editor (meta + turns + spins + objects) o los datos
	de un nivel de archivo pasados a esa forma. Devuelve unos datos nuevos:
	los mismos objetos mas el suelo, las marcas y los triggers que hagan falta,
	y ya sin `turns` ni `spins`.
]]
function Convert.route(data)
	local level = {
		bpm = data.meta.bpm,
		studsPerBeat = data.meta.studsPerBeat,
		firstBeatOffset = data.meta.firstBeatOffset,
		turns = data.turns or {},
	}
	local times = Chart.build(level)
	local speed = Chart.speed(level)
	local spins = data.spins
	local corners = World.corners(times, speed, spins)
	local dirs = World.directions(#times + 1, spins)

	local objects = {}
	-- Lo que ya tenia el nivel se queda: no dependia de la ruta.
	for _, obj in ipairs(data.objects or {}) do
		table.insert(objects, obj)
	end

	-- El suelo: una losa por tramo, mas la cola del final.
	local over = overhang()
	local width = Config.pathWidth
	for i = 1, #times + 1 do
		local from = corners[i - 1]
		local length = (i <= #times)
			and (corners[i] - from).Magnitude
			or speed * World.TAIL_SECONDS
		local dir = dirs[i]
		local mid = from + dir * (length / 2)
		local alongX = math.abs(dir.X) > 0.5
		local long = length + over * 2
		table.insert(objects, alongX
			and slab(mid.X, mid.Z, long, width, 0)
			or slab(mid.X, mid.Z, width, long, 0))
	end

	--[[
		Los triggers de giro, SOLO donde la alternancia no basta. Ver la
		cabecera: el toque del jugador alterna lado, igual que hacia el modelo
		viejo sin `spins`, asi que un nivel normal se juega igual sin un solo
		trigger.
	]]
	local triggers = 0
	for i = 1, #times do
		local alterna = (i % 2 == 1) and 1 or -1
		local suyo = spins and spins[i]
		if suyo == 1 or suyo == -1 then
			if suyo ~= alterna then
				local at = corners[i]
				local dir = dirs[i]
				local alongX = math.abs(dir.X) > 0.5
				-- La caja empieza EN la esquina y sigue dos studs: asi el giro
				-- salta justo al llegar, no antes.
				local mid = at + dir * 1
				table.insert(objects, marker(
					math.floor(mid.X * 1000 + 0.5) / 1000,
					math.floor(mid.Z * 1000 + 0.5) / 1000,
					alongX and 2 or width, alongX and width or 2,
					{ TurnHere = suyo }, 0, "Giro"))
				triggers += 1
			end
		end
	end

	-- La salida, mirando hacia donde arrancaba la linea.
	table.insert(objects, marker(0, 0, 4, 4, { Start = true }, yawFor(dirs[1]), "Inicio"))
	-- La meta, al final de la cola: donde el nivel acababa de verdad.
	local last = corners[#times] or corners[0]
	local endAt = last + dirs[#times + 1] * (speed * World.TAIL_SECONDS)
	local alongX = math.abs(dirs[#times + 1].X) > 0.5
	table.insert(objects, marker(
		math.floor(endAt.X * 1000 + 0.5) / 1000,
		math.floor(endAt.Z * 1000 + 0.5) / 1000,
		alongX and 4 or width, alongX and width or 4,
		{ Finish = true }, 0, "Final"))

	local meta = table.clone(data.meta)
	meta.freeform = nil
	return {
		version = data.version,
		meta = meta,
		objects = objects,
		-- Ya no hay ruta: eso es todo el cambio.
		turns = {},
		spins = nil,
	}, { triggers = triggers, slabs = #times + 1, speed = speed }
end

return Convert
