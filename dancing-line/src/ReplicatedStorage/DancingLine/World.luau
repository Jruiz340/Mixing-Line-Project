--[[
	World
	El mundo de un nivel como DATOS: donde hay terreno y donde hay algo con
	lo que chocar. No crea ninguna parte; responde preguntas.

	Esto cambia que es morir. Antes morias por girar fuera de una ventana de
	tiempo; ahora mueres por lo que le pasa a la linea: se sale del terreno
	(cae) o se estrella contra algo. La ruta del nivel sigue siendo la lista
	de instantes de giro, pero es una SUGERENCIA: en un nivel abierto se
	puede tomar otro camino y sobrevivir, como en el original.

	Como es solo datos, el servidor hace exactamente la misma pregunta que el
	cliente con los mismos numeros (World.check), y por eso una corrida
	inventada no se puede colar.

	Un nivel tiene dos formas:
	  pasillo  (sin fieldWidth)  el terreno es el camino, de pathWidth de ancho
	  campo    (fieldWidth = N)  una meseta de N studs de ancho sigue la ruta,
	                             y sobre ella se siembran obstaculos
]]

local Config = require(script.Parent.Config)
local Stage = require(script.Parent.Stage)
local Chart = require(script.Parent.Chart)
local Run = require(script.Parent.Run)

local World = {}

local DIR_A = Vector3.new(1, 0, 0)
local DIR_B = Vector3.new(0, 0, 1)

--[[
	A DONDE VA LA LINEA EN CADA TRAMO.

	Dancing Line clasico alterna: +X, +Z, +X, +Z... o sea, cada giro dobla
	al lado contrario del anterior. Eso es `World.directionFor(i)` y sigue
	siendo lo que pasa cuando un nivel no dice otra cosa.

	Un nivel puede traer `spins`: el sentido de CADA giro, 1 o -1. Con eso
	se pueden encadenar dos giros al mismo lado, que es lo que da variedad
	(la linea puede volver sobre si misma en vez de avanzar siempre en
	diagonal). La alternancia de toda la vida es, en este lenguaje,
	spins = { 1, -1, 1, -1, ... }.

	Girar es rotar 90 grados en el plano: (x, z) -> (-z, x) o su contrario.
]]
local function rotate(dir, spin)
	if spin < 0 then
		return Vector3.new(dir.Z, 0, -dir.X)
	end
	return Vector3.new(-dir.Z, 0, dir.X)
end

-- El sentido del giro numero `i` segun la lista del nivel; sin lista (o
-- sin ese giro), el que toca para alternar como siempre.
local function spinAt(spins, i)
	local given = spins and spins[i]
	if given == 1 or given == -1 then
		return given
	end
	return (i % 2 == 1) and 1 or -1
end

-- La direccion del tramo `segmentIndex` (1 es el primero, antes de girar).
function World.directionFor(segmentIndex, spins)
	if not spins then
		return (segmentIndex % 2 == 1) and DIR_A or DIR_B
	end
	local dir = DIR_A
	for i = 1, segmentIndex - 1 do
		dir = rotate(dir, spinAt(spins, i))
	end
	return dir
end

--[[
	Las direcciones de los tramos 1..count, de una pasada. Es lo que hay
	que usar cuando se recorre la ruta entera: pedir `directionFor` tramo a
	tramo con `spins` recalcularia todo cada vez.
]]
function World.directions(count, spins)
	local dirs = table.create(math.max(count, 0))
	local dir = DIR_A
	for i = 1, count do
		dirs[i] = dir
		dir = rotate(dir, spinAt(spins, i))
	end
	return dirs
end

--[[
	EL LADO DEL GIRO LO DECIDE EL SUELO, NO LA CUENTA DE GIROS.

	El problema que esto arregla (lo vio el dueno jugando): el lado de tu giro
	numero N salia de N. Si tomabas una ruta distinta —una que necesitaba otra
	cantidad de giros, o los mismos giros en otros momentos— a partir de ahi
	doblabas hacia donde el autor habia escrito para SU giro N, que no tenia
	nada que ver con donde estabas tu. Resultado: el nivel era un guion que
	habia que ejecutar clavado, no se podian hacer rutas alternativas ni
	secretas, y eso lo volvia lineal.

	(Dato que ayuda a entenderlo: el juego original nunca usa lados a medida.
	Alterna siempre entre dos direcciones perpendiculares. Con alternancia
	pura el lado depende solo de si el giro es par o impar, asi que girar
	antes o despues sigue dando un zigzag valido. Lo que volvia quebradizos
	nuestros niveles era sobre todo la lista de lados.)

	La regla nueva: al girar se mira por cual de los dos lados HAY SUELO.
	  - solo uno tiene suelo  -> por ahi;
	  - los dos tienen suelo (una explanada, un cruce) -> el lado que eligio
	    el autor, que es lo que pasaba antes;
	  - ninguno -> el del autor (te vas a morir igual, y asi el veredicto no
	    cambia por donde mires).

	Con esto el TERRENO pasa a ser el diseno del nivel: dos caminos saliendo
	de un cruce son dos rutas de verdad, y los giros de cada una se resuelven
	con su propio suelo. Una ruta secreta es algo que se construye.

	Y lo que la hace valida para este juego: es una funcion PURA de (donde
	estas, hacia donde vas, que suelo hay, a que altura). El juez del servidor
	la recalcula igual que el cliente, asi que no hace falta confiar mas en
	nadie. En un pasillo no cambia nada: en una esquina solo la continuacion
	tiene suelo.
]]

-- Cuanto mira la linea hacia cada lado buscando suelo. Tiene que ser mas que
-- medio camino: dentro del cuadrado de la esquina hay suelo en los dos
-- sentidos, y mirando tan cerca los dos lados parecerian buenos siempre.
World.LOOK = Config.pathWidth

function World.turnInto(rects, at, dir, spins, index, y)
	local preferido = rotate(dir, spinAt(spins, index))
	if not rects or #rects == 0 then
		return preferido
	end
	local otro = rotate(dir, -spinAt(spins, index))
	local a = at + preferido * World.LOOK
	local b = at + otro * World.LOOK
	local hayA = World.standing(rects, a.X, a.Z, y)
	local hayB = World.standing(rects, b.X, b.Z, y)
	-- Solo uno tiene suelo: por ahi. En cualquier otro caso manda el autor.
	if hayB and not hayA then
		return otro
	end
	return preferido
end

-- Las esquinas de una lista de instantes de giro (del nivel o de una
-- corrida real). El indice 0 es el origen, para que el tramo i siempre
-- empiece en i-1.
function World.corners(turns, speed, spins)
	local corners = { [0] = Vector3.new(0, 0, 0) }
	local dirs = World.directions(#turns, spins)
	local previous = 0
	for i, t in ipairs(turns) do
		corners[i] = corners[i - 1] + dirs[i] * speed * (t - previous)
		previous = t
	end
	return corners
end

function World.isField(level)
	return typeof(level.fieldWidth) == "number" and level.fieldWidth > Config.pathWidth
end

-- Cuanto sobra el camino despues del ultimo giro, en segundos. La linea
-- tiene que tener donde terminar.
World.TAIL_SECONDS = 2

-- Las mesetas se dibujan por celdas; los bordes del terreno se redondean a
-- la celda para que lo que se ve y lo que se pisa sean lo mismo.
World.CELL = 2

local function snap(value, up)
	local cell = World.CELL
	return up and math.ceil(value / cell) * cell or math.floor(value / cell) * cell
end

--[[
	MAPA LIBRE. La tercera forma de nivel (ver arriba): no hay camino que
	regale suelo. El suelo es SOLO lo que se construye y se marca como
	"Suelo" (Stage.judge lo suma en World.of), asi que un nivel puede ser
	un campo enorme donde explorar, o nada mas que pilares sueltos sobre el
	vacio.

	La ruta sigue existiendo —los giros son el ritmo, y de ellos salen la
	camara, los diamantes y el tiempo—, pero pasa a ser una GUIA: se ve en
	el editor y, si el jugador quiere, antes de empezar; nunca como una
	cinta blanca pintada en medio del mundo.
]]
function World.isFreeform(level)
	return level.freeform == true
end

--[[
	Rectangulos (en XZ) donde hay suelo: { x0, x1, z0, z1 }. Uno por tramo de
	la ruta, mas la cola final. Se solapan; el terreno es la union.
]]
function World.walkable(level, corners, speed, spins)
	-- En mapa libre la ruta no pone suelo: lo pone quien construye.
	if World.isFreeform(level) then
		return {}
	end
	local half = World.isField(level) and level.fieldWidth / 2 or Config.pathWidth / 2
	local field = World.isField(level)
	local rects = {}

	local function add(from, to)
		local x0, x1 = math.min(from.X, to.X) - half, math.max(from.X, to.X) + half
		local z0, z1 = math.min(from.Z, to.Z) - half, math.max(from.Z, to.Z) + half
		if field then
			x0, x1, z0, z1 = snap(x0, false), snap(x1, true), snap(z0, false), snap(z1, true)
		end
		table.insert(rects, { x0 = x0, x1 = x1, z0 = z0, z1 = z1 })
	end

	for i = 1, #corners do
		add(corners[i - 1], corners[i])
	end

	local last = corners[#corners] or corners[0]
	add(last, last + World.directionFor(#corners + 1, spins) * speed * World.TAIL_SECONDS)

	return rects
end

function World.contains(rects, x, z)
	for _, r in ipairs(rects) do
		if x >= r.x0 and x <= r.x1 and z >= r.z0 and z <= r.z1 then
			return true
		end
	end
	return false
end

-- Distancia de un punto a la ruta (la polilinea de esquinas).
local function distanceToRoute(corners, x, z)
	local best = math.huge
	for i = 1, #corners do
		local a, b = corners[i - 1], corners[i]
		local ax, az, bx, bz = a.X, a.Z, b.X, b.Z
		local dx, dz = bx - ax, bz - az
		local len2 = dx * dx + dz * dz
		local t = len2 > 0 and math.clamp(((x - ax) * dx + (z - az) * dz) / len2, 0, 1) or 0
		local px, pz = ax + dx * t, az + dz * t
		local d = math.sqrt((x - px) ^ 2 + (z - pz) ^ 2)
		if d < best then
			best = d
		end
	end
	return best
end
World.distanceToRoute = distanceToRoute

-- Semilla del nivel: sale de sus datos y no del reloj, para que el mundo
-- sea el mismo en cada intento y en cada maquina.
function World.seed(times)
	return math.floor((times[1] or 1) * 1000) + #times
end

--[[
	Obstaculos de un campo: { x, z, r }. Se siembran con la semilla del nivel
	sobre el terreno, lejos de la ruta (seguir el ritmo nunca choca) y sin
	amontonarse. En un pasillo no hay: el pasillo ya es el obstaculo.

	Determinista: cliente y servidor obtienen la misma lista.
]]
function World.obstacles(level, corners, rects, seed, route)
	if not World.isField(level) then
		return {}
	end
	route = route or corners

	local rng = Random.new(seed)
	-- Lejos de la ruta por dos razones: seguir el ritmo nunca choca, y la
	-- camara, que va detras y arriba de la linea, no se llena de copas.
	local safe = Config.pathWidth * 2.2
	local spacing = 9
	local list = {}

	-- Un campo tan angosto que no deja sitio fuera de la franja segura
	-- simplemente no tiene obstaculos.
	local farthest = level.fieldWidth / 2 - 2
	if farthest <= safe + 1 then
		return list
	end

	for i = 1, #corners do
		local a, b = corners[i - 1], corners[i]
		local length = (b - a).Magnitude
		-- Al menos uno por tramo: un prado sin arboles cerca no se lee como
		-- prado. En tramos largos, uno cada doce studs.
		local wanted = math.max(1, math.floor(length / 12))
		local sideways = (i % 2 == 1) and DIR_B or DIR_A

		for _ = 1, wanted do
			-- Varios intentos por obstaculo: si el sitio no sirve se descarta,
			-- y la semilla sigue avanzando igual en todas las maquinas.
			for _ = 1, 6 do
				local along = a:Lerp(b, rng:NextNumber(0.05, 0.95))
				local side = rng:NextNumber(safe + 1, farthest) * (rng:NextNumber() < 0.5 and -1 or 1)
				local at = along + sideways * side
				local ok = World.contains(rects, at.X, at.Z)
					and distanceToRoute(route, at.X, at.Z) > safe
				if ok then
					for _, other in ipairs(list) do
						if (at.X - other.x) ^ 2 + (at.Z - other.z) ^ 2 < spacing * spacing then
							ok = false
							break
						end
					end
				end
				if ok then
					table.insert(list, { x = at.X, z = at.Z, r = 1.6 })
					break
				end
			end
		end
	end

	return list
end

-- El obstaculo que toca un punto (con el radio de la linea), o nil.
function World.blocked(obstacles, x, z, radius)
	for _, o in ipairs(obstacles) do
		local reach = o.r + radius
		if (x - o.x) ^ 2 + (z - o.z) ^ 2 < reach * reach then
			return o
		end
	end
	return nil
end

--[[
	Diamantes: siempre DIAMONDS por nivel, repartidos por la CANCION (no
	por la geometria) y siempre sobre la ruta sugerida, asi que quien sigue
	el ritmo los recoge todos y quien se desvia o muere antes los pierde.
	Son la puntuacion alta: un nivel se completa sin ellos, pero el nivel
	perfecto exige los diez.

	Cada uno es { x, z, t }: donde esta y en que segundo de la cancion pasa
	la linea por ahi. Se corren al centro de su tramo si caen demasiado
	cerca de una esquina, para que no se confundan con el giro.

	Determinista: sale solo de los instantes del nivel, sin semilla
	siquiera, asi que cliente y servidor ven exactamente los mismos.
]]
World.DIAMONDS = 10

-- A que distancia (en XZ) del centro de la linea se recoge un diamante.
World.DIAMOND_REACH = Config.lineWidth / 2 + 1.0

function World.diamonds(corners, times, speed, spins)
	local list = {}
	local last = times[#times] or 0
	if last <= 0 then
		return list
	end

	local margin = 0.3
	for i = 1, World.DIAMONDS do
		local t = last * (i - 0.5) / World.DIAMONDS
		local k = 1
		while k < #times and t > times[k] do
			k += 1
		end
		local t0 = (k > 1) and times[k - 1] or 0
		local t1 = times[k]
		if t - t0 < margin or t1 - t < margin then
			t = (t0 + t1) / 2
		end
		local pos = corners[k - 1] + World.directionFor(k, spins) * speed * (t - t0)
		list[i] = { x = pos.X, z = pos.Z, t = t }
	end

	return list
end

--[[
	En que segundo pasa la ruta lo mas cerca de (x, z), y a que distancia.
	route son las esquinas con la cola (corners[0] el origen); times los
	instantes de giro. Lo usan los diamantes y coronas puestos a mano.
]]
function World.routeTime(route, times, speed, x, z)
	local bestT, bestD = 0, math.huge
	for i = 1, #route do
		local a, b = route[i - 1], route[i]
		local dx, dz = b.X - a.X, b.Z - a.Z
		local len2 = dx * dx + dz * dz
		local k = len2 > 0 and math.clamp(((x - a.X) * dx + (z - a.Z) * dz) / len2, 0, 1) or 0
		local px, pz = a.X + dx * k, a.Z + dz * k
		local d = math.sqrt((x - px) ^ 2 + (z - pz) ^ 2)
		if d < bestD then
			local t0 = (i > 1) and times[i - 1] or 0
			bestD = d
			bestT = t0 + math.sqrt(len2) * k / speed
		end
	end
	return bestT, bestD
end

-- Cuantas coronas tiene como mucho un nivel, y cuantas cajas checkpoint.
World.CROWNS = 3
World.MAX_CHECKPOINTS = 20
-- Impulsos por nivel (ver World.jumpAt).
World.MAX_JUMPS = 60
-- Si el autor no puso ninguna caja checkpoint, el nivel trae estas, en
-- estas fracciones de la cancion (como el original: unas cuantas ademas
-- de las coronas).
World.AUTO_CHECKPOINTS = { 0.25, 0.5, 0.75 }

-- Donde pasa la linea ideal en el segundo t (sin tocar esquinas: si t cae
-- a menos de margin de un giro, se corre al medio del tramo).
local function pointAt(corners, times, speed, t, margin, spins)
	local k = 1
	while k < #times and t > times[k] do
		k += 1
	end
	local t0 = (k > 1) and times[k - 1] or 0
	local t1 = times[k] or t0
	if margin and (t - t0 < margin or t1 - t < margin) and t1 > t0 then
		t = (t0 + t1) / 2
	end
	local pos = corners[k - 1] + World.directionFor(k, spins) * speed * (t - t0)
	return pos, t
end

--[[
	Los checkpoints de un nivel, en orden de tiempo: las cajas con corazon
	(o las automaticas si no hay ninguna) y las coronas, que tambien lo son.
	Cada uno { x, z, y?, t, kind = "heart" | "auto" | "crown" }.
]]
function World.checkpointsOf(hearts, crowns, corners, times, speed, spins)
	local list = {}
	for _, c in ipairs(hearts) do
		table.insert(list, { x = c.x, z = c.z, y = c.y, t = c.t, kind = "heart" })
	end
	local last = times[#times] or 0
	if #hearts == 0 and last > 0 then
		for _, fraction in ipairs(World.AUTO_CHECKPOINTS) do
			local pos, t = pointAt(corners, times, speed, last * fraction, 0.4, spins)
			table.insert(list, { x = pos.X, z = pos.Z, t = t, kind = "auto" })
		end
	end
	for _, c in ipairs(crowns) do
		table.insert(list, { x = c.x, z = c.z, y = c.y, t = c.t, kind = "crown" })
	end
	table.sort(list, function(a, b) return a.t < b.t end)
	return list
end

-- El checkpoint que empieza en el segundo t (con un margen por redondeo), o nil.
function World.checkpointAt(world, t)
	if typeof(t) ~= "number" or t ~= t then
		return nil
	end
	for _, c in ipairs(world.checkpoints or {}) do
		if math.abs(c.t - t) <= 0.02 then
			return c
		end
	end
	return nil
end

--[[
	Los diamantes del nivel con los puestos a mano: siempre DIAMONDS. Cada
	uno a mano (como mucho DIAMONDS, en orden de tiempo) ocupa el lugar del
	automatico mas cercano en el tiempo que siga libre. Un diamante a mano
	puede estar fuera de la ruta: ir a por el es el riesgo.
]]
function World.mixDiamonds(auto, hand, route, times, speed)
	local placed = {}
	for _, d in ipairs(hand) do
		local t = World.routeTime(route, times, speed, d.x, d.z)
		table.insert(placed, { x = d.x, z = d.z, y = d.y, t = t, hand = true })
	end
	table.sort(placed, function(a, b) return a.t < b.t end)
	local out = table.clone(auto)
	local used = {}
	for i = 1, math.min(#placed, #out) do
		local d = placed[i]
		local best, bestGap = nil, math.huge
		for j, a in ipairs(out) do
			if not used[j] and math.abs(a.t - d.t) < bestGap then
				best, bestGap = j, math.abs(a.t - d.t)
			end
		end
		if best then
			used[best] = true
			out[best] = d
		end
	end
	table.sort(out, function(a, b) return a.t < b.t end)
	return out
end

--[[
	EL MUNDO DEL MODELO NUEVO: lo que la simulacion (ver Run) necesita para
	correr un nivel, sacado de las piezas que construyo el autor.

	Esto es lo que sustituye a World.of. No hay ruta, ni tiempos de giro, ni
	lados: hay una salida, una meta, suelo, solidos y triggers. Lo llaman
	igual el jugador, el "probar aqui" del editor y el juez del servidor, y
	los tres reciben exactamente el mismo mundo, que es lo que hace que no
	puedan discrepar.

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

	local jumps = {}
	for _, j in ipairs(marks.jumps or {}) do
		if j.box then
			local trigger = table.clone(j.box)
			trigger.rise = j.rise or j.height or 14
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

--[[
	Todo lo que hace falta para juzgar una corrida en este nivel. Lo llama
	el cliente al armar la escena y el servidor al recibir un reporte.

	MODELO VIEJO, en retirada: ver World.forRun y el README ("EL MODELO
	NUEVO"). Sigue aqui porque el juego todavia corre con el.
]]
function World.of(level, times, speed, levelId)
	-- El sentido de los giros es del nivel: sin el, alterna como siempre.
	local spins = level.spins
	local corners = World.corners(times, speed, spins)
	local rects = World.walkable(level, corners, speed, spins)

	-- El escenario construido a mano aporta suelos (se suman al terreno) y
	-- solidos (cajas que matan, algunas solo desde su instante).
	local floors, solids, marks = Stage.judge(level, levelId)
	for _, floor in ipairs(floors) do
		table.insert(rects, floor)
	end

	-- La ruta completa, con la cola final: lo que tiene que quedar libre
	-- de obstaculos llega hasta donde termina la linea, no hasta el ultimo
	-- giro.
	local route = table.clone(corners)
	route[#corners + 1] = corners[#corners] + World.directionFor(#corners + 1, spins) * speed * World.TAIL_SECONDS

	local obstacles = World.obstacles(level, corners, rects, World.seed(times), route)
	local diamonds = World.diamonds(corners, times, speed, spins)
	if marks and #marks.diamonds > 0 and #diamonds > 0 then
		diamonds = World.mixDiamonds(diamonds, marks.diamonds, route, times, speed)
	end
	-- Coronas y cajas checkpoint: su segundo sale de su sitio en la ruta.
	local function timed(list, max)
		local out = {}
		for _, c in ipairs(list or {}) do
			if #out < max then
				local t = World.routeTime(route, times, speed, c.x, c.z)
				table.insert(out, { x = c.x, z = c.z, y = c.y, t = t })
			end
		end
		table.sort(out, function(a, b) return a.t < b.t end)
		return out
	end
	local crowns = timed(marks and marks.crowns, World.CROWNS)
	local hearts = timed(marks and marks.checkpoints, World.MAX_CHECKPOINTS)

	--[[
		Los impulsos: su sitio en la ruta se vuelve el SEGUNDO en que la
		linea pasa por ellos, y de ahi arranca el vuelo. Asi el salto es
		parte del tiempo de la cancion, igual que todo lo demas, y el juez
		del servidor sabe cuando estaba en el aire sin preguntarle a nadie.
	]]
	local jumps = {}
	for _, j in ipairs((marks and marks.jumps) or {}) do
		if #jumps < World.MAX_JUMPS then
			table.insert(jumps, {
				t = World.routeTime(route, times, speed, j.x, j.z),
				span = j.span, height = j.height, land = j.land or 0, x = j.x, z = j.z,
			})
		end
	end
	table.sort(jumps, function(a, b) return a.t < b.t end)
	-- Un nivel de archivo (sin escenario) puede dar coronas y cajas por
	-- segundo: van sobre la linea ideal en ese instante.
	local function byTime(list, into, max)
		for _, t in ipairs(list or {}) do
			if typeof(t) == "number" and #into < max then
				local pos, at = pointAt(corners, times, speed, t, 0.3, spins)
				table.insert(into, { x = pos.X, z = pos.Z, t = at })
			end
		end
		table.sort(into, function(a, b) return a.t < b.t end)
	end
	byTime(level.crownTimes, crowns, World.CROWNS)
	byTime(level.checkpointTimes, hearts, World.MAX_CHECKPOINTS)
	local checkpoints = World.checkpointsOf(hearts, crowns, corners, times, speed, spins)
	return {
		corners = corners,
		route = route,
		rects = rects,
		obstacles = obstacles,
		solids = solids,
		diamonds = diamonds,
		crowns = crowns,
		checkpoints = checkpoints,
		jumps = jumps,
		speed = speed,
		-- El sentido de los giros viaja con el mundo: el juez del servidor
		-- tiene que recorrer la corrida con la MISMA regla que el cliente.
		spins = spins,
	}
end

--[[
	Las esquinas de una corrida real, con el ultimo tramo llegando hasta donde
	termino (elapsed). Es lo que recorren check y collected.

	Va giro a giro y no de una pasada como World.corners, porque el lado de
	cada giro depende del SUELO que hay en la esquina donde ocurre (ver
	World.turnInto), y esa esquina no se sabe hasta haber recorrido lo de
	antes. Sin `world` (o sin suelo que mirar) se comporta como siempre.
]]
--[[
	El camino que traza una corrida: sus esquinas y la direccion de cada
	tramo. `dirs[i]` es por donde va el tramo i, y hay uno mas que giros (el
	ultimo tramo sigue hasta donde la corrida acabe).

	Lo usan el juez (check, collected), el fantasma y cualquiera que tenga que
	saber por donde fue de verdad una corrida. Sin `world` se comporta como
	antes, con el lado escrito en el nivel.
]]
function World.runPath(turns, speed, spins, world)
	local rects = world and world.rects
	local jumps = world and world.jumps
	local corners = { [0] = Vector3.new(0, 0, 0) }
	local dirs = { DIR_A }
	local dir = DIR_A
	local previous = 0
	for i, t in ipairs(turns) do
		corners[i] = corners[i - 1] + dir * speed * (t - previous)
		previous = t
		if rects and #rects > 0 then
			-- A que altura va la linea aqui: importa para saber que suelo
			-- cuenta (una plataforma alta no vale si vas a ras).
			local y = jumps and World.baseYAt(jumps, t) or nil
			dir = World.turnInto(rects, corners[i], dir, spins, i, y)
		else
			dir = rotate(dir, spinAt(spins, i))
		end
		dirs[i + 1] = dir
	end
	return corners, dirs
end

local function runCorners(turns, speed, elapsed, spins, world)
	local corners, dirs = World.runPath(turns, speed, spins, world)
	local previous = turns[#turns] or 0
	corners[#turns + 1] = corners[#turns] + dirs[#turns + 1] * speed * (elapsed - previous)
	return corners
end

--[[
	Cuantos diamantes recogio una corrida: los que quedan al alcance de la
	polilinea que traza la linea. Es exactamente la misma pregunta que se
	hace el cliente cada frame (la cabeza paso a menos de DIAMOND_REACH),
	pero sobre la corrida entera: por eso el cliente no necesita mandar
	que recogio, el servidor lo deduce de los giros.
	from: el segundo del checkpoint desde el que se siguio (lo anterior no
	cuenta). list: otra lista en vez de los diamantes (world.crowns).
]]
function World.collected(world, turns, elapsed, from, list)
	local corners = runCorners(turns, world.speed, elapsed, world.spins, world)
	local count = 0
	for _, d in ipairs(list or world.diamonds) do
		-- Seguir desde un checkpoint: lo que quedo atras no cuenta.
		if (not from or (d.t or 0) >= from) and distanceToRoute(corners, d.x, d.z) <= World.DIAMOND_REACH then
			count += 1
		end
	end
	return count
end

--[[
	Recorre una corrida (sus instantes de giro) por el mundo y dice si la
	linea llego viva hasta elapsed. Muestrea cada stud: mas fino que eso no
	cambia el veredicto y mas grueso podria saltarse un arbol.
]]
--[[
	LOS SALTOS (impulsos).

	Un marcador con Jump lanza la linea por el aire: durante el vuelo no
	toca el suelo, asi que se puede cruzar de pilar en pilar por encima del
	vacio. Como todo en este juego, sale del TIEMPO de la cancion: un salto
	empieza en el segundo en que la linea pasa por el marcador y dura
	`span`. Asi el juez del servidor sabe exactamente cuando estaba en el
	aire sin que el cliente le cuente nada.

	`world.jumps` son { t, span, height } ordenados por tiempo.
]]
function World.jumpAt(jumps, t)
	for _, j in ipairs(jumps or {}) do
		if t >= j.t and t < j.t + j.span then
			return j
		end
	end
	return nil
end

--[[
	LA LINEA TIENE ALTURA, y los impulsos son lo unico que la cambia.

	Antes el juego era plano: la linea iba siempre a cero y un impulso era un
	arco que salia de cero y volvia a cero. Por eso una plataforma puesta en
	el aire donde caia el cubo no servia de nada: el cubo la atravesaba y
	seguia aterrizando en el suelo. Y al juez le daba igual, porque los
	suelos eran cajas en planta, sin altura.

	Ahora cada impulso lleva `land`: la altura a la que DEJA la linea. La
	linea se queda ahi hasta el siguiente impulso. Asi:

	  - subir a una plataforma es un impulso con land = la altura de esa
	    plataforma (el editor la busca por ti, boton "Buscar suelo");
	  - bajar es otro impulso con land mas bajo;
	  - y la altura en cualquier segundo es una funcion PURA del tiempo, que
	    es lo que hace que el cliente y el servidor no puedan discrepar.

	Esa ultima parte es la decision importante. La alternativa —que el cubo
	aterrice en la plataforma que encuentre debajo— suena mejor, pero el sitio
	donde cae depende de los giros del jugador, asi que cliente y servidor
	podrian elegir plataformas distintas y el juez empezaria a mentir. El
	nivel lo dice en sus datos; nadie adivina.
]]

-- La altura a la que va la linea en el suelo en el segundo t: la del ultimo
-- impulso que ya acabo, o cero antes del primero.
function World.baseYAt(jumps, t)
	local y = 0
	for _, j in ipairs(jumps or {}) do
		if t >= j.t + j.span then
			y = j.land or 0
		end
	end
	return y
end

-- Desde que altura sale un impulso: la que haya dejado el anterior.
local function liftOff(jumps, jump)
	local y = 0
	for _, j in ipairs(jumps or {}) do
		if j == jump then
			break
		end
		y = j.land or 0
	end
	return y
end

--[[
	A que altura va la linea en el segundo t, entera (suelo mas vuelo). En el
	aire va del suelo de salida al de llegada y por encima el arco del salto,
	que sube y baja como una piedra lanzada: eso es lo que se lee como salto
	y no como ascensor.
]]
function World.lineYAt(jumps, t)
	local j = World.jumpAt(jumps, t)
	if not j then
		return World.baseYAt(jumps, t)
	end
	local k = (t - j.t) / j.span
	local from = liftOff(jumps, j)
	local to = j.land or 0
	return from + (to - from) * k + j.height * 4 * k * (1 - k)
end

-- Cuanto se levanta la linea del suelo en el segundo t (el arco a secas).
-- Lo que dibujan el juego y la prueba por encima de su altura de suelo.
function World.heightAt(jumps, t)
	return World.lineYAt(jumps, t) - World.baseYAt(jumps, t)
end

--[[
	Si la linea, yendo a la altura `y`, tiene suelo bajo los pies en (x, z).
	Un rectangulo sin altura (los que pone la propia ruta) cuenta como suelo
	a cero: los niveles de pasillo siguen funcionando igual que siempre.
]]
function World.standing(rects, x, z, y)
	if y == nil then
		return World.contains(rects, x, z)
	end
	for _, r in ipairs(rects) do
		if x >= r.x0 and x <= r.x1 and z >= r.z0 and z <= r.z1 then
			local top = r.y or 0
			if math.abs(top - y) <= World.REACH then
				return true
			end
		end
	end
	return false
end

-- Lo mismo que Stage.REACH: cuanto perdona la altura al apoyarse.
World.REACH = 1.5

--[[
	La altura del suelo mas alto que hay en (x, z) por debajo de `ceiling`, o
	nil si no hay ninguno. Lo usa el editor para rellenar el "Cae a" de un
	impulso: pones la plataforma, le das a "Buscar suelo" y el nivel se queda
	con el numero. El juez no llama a esto nunca.
]]
function World.floorTopAt(rects, x, z, ceiling)
	local best = nil
	for _, r in ipairs(rects) do
		if x >= r.x0 and x <= r.x1 and z >= r.z0 and z <= r.z1 then
			local top = r.y or 0
			if (ceiling == nil or top <= ceiling + World.REACH) and (best == nil or top > best) then
				best = top
			end
		end
	end
	return best
end

function World.check(world, turns, elapsed)
	if typeof(turns) ~= "table" then
		return false, "sin giros"
	end

	local previous = 0
	for _, t in ipairs(turns) do
		-- t ~= t descarta NaN, que pasa por el remoto y envenena las sumas.
		if typeof(t) ~= "number" or t ~= t or t <= previous or t > elapsed then
			return false, "giros invalidos"
		end
		previous = t
	end

	local radius = Config.lineWidth / 2
	local corners = runCorners(turns, world.speed, elapsed, world.spins, world)

	for i = 1, #corners do
		local a, b = corners[i - 1], corners[i]
		-- El instante en cada extremo del tramo, para los solidos que solo
		-- existen desde (o hasta) un momento.
		local tA = (i > 1) and turns[i - 1] or 0
		local tB = turns[i] or elapsed
		local length = (a - b).Magnitude
		local steps = math.max(1, math.ceil(length))
		for s = 0, steps do
			local p = a:Lerp(b, s / steps)
			local t = tA + (tB - tA) * (s / steps)
			-- En el aire no hay suelo que pisar ni obstaculo que esquivar:
			-- de eso va un salto. Ver World.jumpAt.
			--[[
				Ademas del veredicto se devuelve DONDE y CUANDO se acabo. A
				juzgar una corrida no le hace falta, y nadie lo usaba; al
				Revisor (ver Review) le hace toda la falta, porque sin eso
				solo puede decir "tu nivel no se puede pasar" y dejarte
				buscando a ciegas.
			]]
			if not World.jumpAt(world.jumps, t) then
				-- A que altura va la linea aqui: en el suelo, o en la
				-- plataforma donde la dejo el ultimo impulso.
				local y = World.baseYAt(world.jumps, t)
				if not World.standing(world.rects, p.X, p.Z, y) then
					return false, "se salio del terreno", t, p
				end
				if World.blocked(world.obstacles, p.X, p.Z, radius) then
					return false, "choco", t, p
				end
				if world.solids and Stage.blockedAt(world.solids, p.X, p.Z, radius, t, y) then
					return false, "choco", t, p
				end
			end
		end
	end

	return true
end

return World
