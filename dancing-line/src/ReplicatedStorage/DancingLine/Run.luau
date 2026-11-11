--[[
	Run — la simulación de una corrida

	El corazón del juego. Una corrida no es una fórmula sobre una lista de
	tiempos de giro: es una SIMULACIÓN de pasos fijos, y la corren igual el
	jugador (LineClient), el "probar aquí" del editor (Playtest) y el juez del
	servidor (ProgressService). Con los mismos toques y el mismo nivel, los
	tres llegan al mismo sitio y al mismo veredicto, que es lo único que este
	juego necesita para no poder hacerse trampa.

	POR QUÉ SE TIRÓ EL MODELO ANTERIOR. Antes el nivel era una lista de
	segundos de giro, y el lado de tu giro número N salía de N. Eso ataba al
	jugador a ejecutar un guion: si te desviabas, los giros siguientes iban a
	donde el autor había escrito para otras esquinas y te morías. Aquí no hay
	camino. Hay un sitio donde empiezas, un sitio donde acabas, suelo, y cosas
	que te empujan. Y nada se genera solo: todo lo pone quien hace el nivel.

	LAS REGLAS, todas:

	  - La línea avanza sola, recta, a su velocidad.
	  - Tocar la gira 90 grados ALTERNANDO lado: la línea va y viene entre dos
	    direcciones perpendiculares, que es lo que hace el original. En el
	    aire tocar no hace nada.
	  - Un GIRO no gira solo: decide el lado. Si el jugador toca estando
	    DENTRO de su caja (giro de toque) o durante su tramo de la canción
	    (giro de momento), el giro va al lado que diga el trigger en vez de
	    alternar (y ése sí puede repetir lado). Otro trigger cambia la
	    velocidad al pisarlo, y uno de MOMENTO la cambia en un segundo.
	  - Un impulso la lanza hacia arriba. Desde ahí es una piedra: cae con la
	    gravedad arrastrando su velocidad y aterriza en lo que se encuentre.
	  - SIN SUELO NO SE MUERE: se cae, con la misma gravedad, planeando según
	    la velocidad que llevaba. Si abajo hay una plataforma, aterriza y
	    sigue. Se acaba cuando cae por debajo de todo el nivel.
	  - Chocar con algo marcado "Sólido" mata.
	  - Pasar por un diamante o una corona lo recoge; por una caja con corazón
	    (o una corona) guarda un punto desde el que se puede continuar.
	  - Tocar una marca de FINAL es ganar.

	Nada de esto mira el reloj de la canción para decidir si vives: la música
	es el ritmo y el ambiente, no el juez.

	EL PASO FIJO. `Run.STEP` es el paso de la simulación y no se negocia: si
	el cliente avanzara de 1/144 y el servidor de 1/60, los dos recorrerían
	caminos ligeramente distintos y el juez empezaría a mentir. Quien la usa
	acumula el tiempo real y gasta pasos enteros (Run.advance), y los toques
	se aplican en el paso en el que caen.
]]

local Run = {}

-- El paso de la simulación. Fino para que un giro caiga donde se tocó, y
-- grueso para que avanzar un minuto no cueste demasiado en el servidor.
Run.STEP = 1 / 120

--[[
	El peso. Es el mismo para todos los niveles a propósito: lo que hace que un
	juego así se pueda aprender es que la caída se sienta SIEMPRE igual, y que
	mirando un hueco sepas sin pensarlo si lo vas a cruzar.
	(05/11/2026: de 120 a 60. El dueño: "la gravedad al planear o caer es
	demasiado fuerte, se ve mal". Con la línea a 24 studs/s, caer 10 studs
	es un arco suave de algo más de medio segundo, no un desplome.)
	(06/11/2026: de 60 a 45. El dueño, tras jugar los tres niveles: "se
	sigue viendo algo de gravedad muy fuerte". La línea va ahora a ~28-32
	studs/s: caer 10 studs son 0,67 s y 20 studs de avance; un impulso de 3
	vuela 0,73 s.)
]]
Run.GRAVITY = 45

-- Cuánto perdona apoyarse. La línea tiene grosor y las piezas se colocan a
-- ojo: exigir que coincidan al milímetro sería una tortura para quien
-- construye.
Run.REACH = 1.5
-- Lo mínimo que cuenta como escalón al andar (ver "ESCALONES" en Run.step).
Run.STEP_MIN = 0.2

-- Cuánto por debajo del suelo más bajo del nivel se da por perdida la caída.
Run.FALL_OUT = 40

-- A qué distancia en planta se recoge algo (diamante, corona, corazón), y
-- cuánta diferencia de altura se perdona. Generoso en altura a propósito:
-- coger un diamante de un salto es parte del juego.
Run.PICK_REACH = 3
Run.PICK_HEIGHT = 6

-- Cuántos toques puede traer una corrida como mucho (el juez no se fía).
Run.MAX_TAPS = 6000

local EMPTY = table.freeze({})

----------------------------------------------------------------------
-- Geometría
----------------------------------------------------------------------

local function inside(box, x, z)
	return x >= box.x0 and x <= box.x1 and z >= box.z0 and z <= box.z1
end
Run.inside = inside

-- 90 grados. side = 1 es a la derecha de hacia donde va, -1 a la izquierda.
function Run.rotate(dir, side)
	if side < 0 then
		return Vector3.new(dir.Z, 0, -dir.X)
	end
	return Vector3.new(-dir.Z, 0, dir.X)
end

--[[
	EL ÍNDICE. Un nivel puede tener cientos de piezas de suelo, y la simulación
	pregunta "¿qué hay aquí debajo?" en cada paso: 120 veces por segundo. Mirar
	todas las piezas cada vez haría que el juez del servidor tardara segundos
	en revisar una corrida larga. Así que las cajas se reparten en celdas de
	CELL studs y cada pregunta mira solo las de su celda.

	No cambia el resultado: las preguntas que se le hacen (el suelo más alto,
	"¿hay algo sólido?") no dependen del orden en que se miren las cajas. Las
	cajas gigantes (más de MAX_CELLS celdas) van aparte, a una lista que se
	mira siempre: meter una losa de 2000 studs en miles de celdas sería peor.
]]
local CELL = 32
local MAX_CELLS = 256

local function buildIndex(boxes)
	local index = { cells = {}, big = {} }
	for _, box in ipairs(boxes or EMPTY) do
		local cx0, cx1 = math.floor(box.x0 / CELL), math.floor(box.x1 / CELL)
		local cz0, cz1 = math.floor(box.z0 / CELL), math.floor(box.z1 / CELL)
		if (cx1 - cx0 + 1) * (cz1 - cz0 + 1) > MAX_CELLS then
			table.insert(index.big, box)
		else
			for cx = cx0, cx1 do
				local column = index.cells[cx]
				if not column then
					column = {}
					index.cells[cx] = column
				end
				for cz = cz0, cz1 do
					local cell = column[cz]
					if not cell then
						cell = {}
						column[cz] = cell
					end
					table.insert(cell, box)
				end
			end
		end
	end
	return index
end

local function near(index, x, z)
	local column = index.cells[math.floor(x / CELL)]
	return (column and column[math.floor(z / CELL)]) or EMPTY, index.big
end

-- El índice de una lista, construido una vez y guardado en el mundo.
local function indexOf(world, key, list)
	local cached = world[key]
	if not cached then
		cached = buildIndex(list)
		world[key] = cached
	end
	return cached
end

--[[
	La cara de arriba del suelo más alto que hay en (x, z) por debajo (o a la
	altura) de `from`, o nil si ahí no hay nada. Es la pregunta que se hace al
	caer ("¿en qué aterrizo?") y al andar ("¿tengo suelo?").

	`floors` puede ser la lista o el mundo entero; con el mundo se usa su
	índice.
]]
function Run.floorUnder(floors, x, z, from)
	local best = nil
	local function look(list)
		for _, f in ipairs(list) do
			if inside(f, x, z) then
				local top = f.y or 0
				if (from == nil or top <= from + Run.REACH) and (best == nil or top > best) then
					best = top
				end
			end
		end
	end
	if floors and floors.floors then
		local cell, big = near(indexOf(floors, "_floorIndex", floors.floors), x, z)
		look(cell)
		look(big)
	else
		look(floors or EMPTY)
	end
	return best
end

-- Si la línea, a la altura `y`, está apoyada en algo en (x, z).
function Run.standing(floors, x, z, y)
	local top = Run.floorUnder(floors, x, z, y)
	return top ~= nil and math.abs(top - y) <= Run.REACH
end

--[[
	Si hay algo sólido aquí. Una pieza sólida solo mata si la línea le pasa POR
	DENTRO: volar por encima de unos pinchos no puede matarte. Las que salen o
	se van en un momento de la canción (ver Stage.judge) solo cuentan mientras
	están.
]]
local function hits(list, x, z, y, t)
	for _, box in ipairs(list) do
		local vivo = (not box.from or t >= box.from) and (not box.until_ or t < box.until_)
		local alto = box.y == nil or (y >= (box.y0 or -math.huge) - Run.REACH and y <= box.y + Run.REACH)
		if vivo and alto and inside(box, x, z) then
			return box
		end
	end
	return nil
end

function Run.blocked(solids, x, z, y, t)
	if solids and solids.solids then
		local cell, big = near(indexOf(solids, "_solidIndex", solids.solids), x, z)
		return hits(cell, x, z, y, t) or hits(big, x, z, y, t)
	end
	return hits(solids or EMPTY, x, z, y, t)
end

----------------------------------------------------------------------
-- Empezar
----------------------------------------------------------------------

--[[
	`world` es lo que hace falta para correr un nivel (lo arma World.forRun):
	  start     { x, z, y?, dir }  dónde y hacia dónde se empieza
	  finishes  { caja... }        tocar cualquiera es ganar
	  speed     studs por segundo de salida
	  floors    cajas con `y` (cara de arriba): donde se puede andar
	  solids    cajas que matan
	  turns     cajas de giro: tocar dentro gira a `side`: { caja..., side = 1 | -1 }
	  turnTimes giros por tiempo: tocar entre t y t1 gira a side: { t, t1, side }
	  boosts    triggers de toque que cambian la velocidad: { caja..., speed }
	  jumps     triggers de toque que lanzan: { caja..., rise }
	  times     cambios de velocidad por segundo: { t, speed } en orden
	  diamonds, crowns, hearts   { x, z, y } lo que se recoge al pasar
	  deathY    por debajo de esto, la caída se da por perdida
]]
function Run.new(world)
	local start = world.start or { x = 0, z = 0 }
	local dir = start.dir or Vector3.new(1, 0, 0)
	local y = Run.floorUnder(world, start.x, start.z, start.y) or start.y or 0
	local s = {
		world = world,
		t = 0,
		pos = Vector3.new(start.x, 0, start.z),
		y = y,
		dir = dir,
		speed = world.speed or 14,
		vy = 0,
		air = false,
		--[[
			A qué lado girará el próximo giro. Alterna después de CUALQUIER
			giro, venga del jugador o de un trigger: así la línea siempre va y
			viene entre dos direcciones perpendiculares, y después de un giro
			forzado sabes sin pensarlo hacia dónde te manda tu siguiente toque.
		]]
		side = 1,
		-- En qué triggers estaba el paso anterior: cada uno actúa al ENTRAR,
		-- no sesenta veces por segundo mientras lo pisas.
		inside = {},
		-- El siguiente cambio de velocidad por tiempo que queda por aplicar.
		nextTime = 1,
		over = nil, -- nil, "caida", "choque" o "meta"
		turns = 0,
		-- Los segundos de los toques que de verdad giraron (para medir el
		-- ritmo: ver Run.accuracy).
		hits = {},
		-- Lo recogido: índice -> segundo en que se recogió.
		got = { diamonds = {}, crowns = {}, hearts = {} },
		-- Los puntos desde los que se puede continuar, en orden.
		checkpoints = {},
		--[[
			El trazo: un punto cada vez que la línea cambia de dirección, se
			va al aire o vuelve al suelo. Con esto y la posición de ahora se
			dibuja la estela exacta que hizo la simulación, sin adivinar nada.
		]]
		path = { { kind = "start", pos = Vector3.new(start.x, 0, start.z), y = y, t = 0 } },
		tapIndex = 1,
	}
	return s
end

----------------------------------------------------------------------
-- Tocar
----------------------------------------------------------------------

-- Un punto del trazo. `source` dice quién giró: "tap" el jugador, "trigger"
-- un trigger de giro (la guía y la lectura del ritmo solo miran los del
-- jugador).
local function mark(s, kind, source)
	table.insert(s.path, { kind = kind, pos = s.pos, y = s.y, t = s.t, dir = s.dir, source = source })
end

--[[
	A qué lado gira un toque ahora. Lo normal es alternar (`s.side`), pero
	un GIRO puesto por el autor manda: si la cabeza está dentro de su caja
	(giro de toque) o el segundo cae en su tramo (giro de momento), el toque
	va al lado del trigger. La caja manda sobre el tramo si coinciden.
]]
function Run.sideFor(s)
	local w = s.world
	for _, trigger in ipairs(w.turns or EMPTY) do
		if inside(trigger, s.pos.X, s.pos.Z) then
			return trigger.side or 1, true
		end
	end
	for _, window in ipairs(w.turnTimes or EMPTY) do
		if s.t >= window.t - 1e-9 and s.t <= window.t1 + 1e-9 then
			return window.side or 1, true
		end
	end
	return s.side, false
end

--[[
	El toque del jugador: gira 90 grados (ver Run.sideFor para el lado). En
	el aire no hace nada —ya estás volando, y lo que decide dónde caes es de
	dónde saltaste—, y con la corrida acabada tampoco. Después de un giro
	forzado la alternancia sigue desde él: el siguiente toque va al otro lado.
]]
function Run.tap(s)
	if s.over or s.air then
		return false
	end
	local side = Run.sideFor(s)
	s.dir = Run.rotate(s.dir, side)
	s.side = -side
	s.turns += 1
	table.insert(s.hits, s.t)
	mark(s, "turn", "tap")
	return true
end

----------------------------------------------------------------------
-- Un paso
----------------------------------------------------------------------

local function enterTriggers(s)
	local w = s.world
	local was = s.inside
	local now = {}

	local function sweep(list, kind, apply)
		for i, trigger in ipairs(list or EMPTY) do
			if inside(trigger, s.pos.X, s.pos.Z) then
				local key = kind .. i
				now[key] = true
				if not was[key] then
					apply(trigger)
				end
			end
		end
	end

	-- Los giros no actúan al pisarlos: solo deciden el lado del toque que
	-- caiga dentro (ver Run.sideFor).
	-- Cambiar de velocidad (también en el aire: un acelerador a media caída
	-- cambia hasta dónde llegas, y eso es diseño).
	sweep(w.boosts, "b", function(trigger)
		s.speed = math.max(trigger.speed or s.speed, 0)
	end)
	-- Lanzar hacia arriba: desde aquí es una piedra (ver Run.step).
	sweep(w.jumps, "j", function(trigger)
		if not s.air then
			-- Para subir `rise` studs hace falta esta velocidad: v = raíz(2gh).
			s.vy = math.sqrt(2 * Run.GRAVITY * math.max(trigger.rise or 14, 0))
			s.air = true
			mark(s, "air")
		end
	end)

	s.inside = now
end

local function pickUp(s, list, got)
	local reach2 = Run.PICK_REACH * Run.PICK_REACH
	local picked = nil
	for i, item in ipairs(list or EMPTY) do
		if not got[i] then
			local dx, dz = item.x - s.pos.X, item.z - s.pos.Z
			if dx * dx + dz * dz <= reach2 and math.abs((item.y or s.y) - s.y) <= Run.PICK_HEIGHT then
				got[i] = s.t
				picked = picked or {}
				table.insert(picked, i)
			end
		end
	end
	return picked
end

--[[
	Una copia de lo que hace falta para seguir desde aquí (ver "Continuar" en
	LineClient). Las tablas se copian: la corrida que sigue no puede tocar la
	foto.
]]
function Run.snapshot(s)
	local copy = table.clone(s)
	copy.inside = table.clone(s.inside)
	copy.hits = table.clone(s.hits)
	copy.got = {
		diamonds = table.clone(s.got.diamonds),
		crowns = table.clone(s.got.crowns),
		hearts = table.clone(s.got.hearts),
	}
	copy.checkpoints = table.clone(s.checkpoints)
	copy.path = { { kind = "start", pos = s.pos, y = s.y, t = s.t, dir = s.dir } }
	copy.saved = nil
	return copy
end

-- Seguir desde una foto: una corrida nueva, idéntica a la de la foto.
function Run.restore(snap)
	return Run.snapshot(snap)
end

local function checkpoint(s, kind, index)
	local entry = { t = s.t, kind = kind, index = index }
	table.insert(s.checkpoints, entry)
	-- La foto se toma AQUÍ, en el paso exacto: si se tomara después, el
	-- jugador que continúa empezaría en otro sitio que el que el juez repite.
	entry.snap = Run.snapshot(s)
end

--[[
	Un paso de la simulación. El orden importa y es éste:

	  1. la velocidad que toque en este segundo (triggers de momento);
	  2. avanzar en horizontal;
	  3. la altura: caer, aterrizar, o seguir apoyada;
	  4. lo que haya aquí: triggers, lo que se recoge, sólidos, la meta.

	Avanzar antes de mirar qué hay es lo que hace que un trigger colocado justo
	en el borde actúe al pisarlo y no un paso antes.
]]
function Run.step(s)
	if s.over then
		return s
	end
	local w = s.world
	local dt = Run.STEP
	s.t += dt

	-- 1. Cambios de velocidad por momento de la canción.
	local timed = w.times
	while timed and timed[s.nextTime] and timed[s.nextTime].t <= s.t do
		s.speed = math.max(timed[s.nextTime].speed or s.speed, 0)
		s.nextTime += 1
	end

	-- 2. Horizontal. En el aire también: la línea arrastra su velocidad, que
	-- es lo que hace que un hueco se cruce o no.
	s.pos = s.pos + s.dir * s.speed * dt

	-- 3. La altura.
	if s.air then
		s.vy -= Run.GRAVITY * dt
		local before = s.y
		s.y += s.vy * dt
		if s.vy <= 0 then
			--[[
				Bajando: se aterriza en lo que haya entre donde estaba y donde
				está. Se mira el tramo y no solo el punto final porque, cayendo
				rápido, un paso puede atravesar una plataforma fina de lado a
				lado y el cubo seguiría de largo.
			]]
			local top = Run.floorUnder(w, s.pos.X, s.pos.Z, before)
			if top and top >= s.y - Run.REACH then
				s.y = top
				s.vy = 0
				s.air = false
				mark(s, "land")
			end
		end
		if s.y < (w.deathY or -Run.FALL_OUT) then
			s.over = "caida"
			return s
		end
	elseif not Run.standing(w, s.pos.X, s.pos.Z, s.y) then
		--[[
			SIN SUELO NO SE MUERE: SE CAE. Antes se moría en el instante en que
			el suelo faltaba, y eso convertía cada borde en una pared
			invisible. Ahora empieza a caer con la velocidad que llevaba, así
			que un hueco estrecho se cruza de carrerilla y una plataforma más
			baja se puede alcanzar. Morirse es caerse del nivel, no pisar mal.
		]]
		s.air = true
		s.vy = 0
		mark(s, "air")
	else
		--[[
			ESCALONES (11/11/2026). Andando, la línea SUBE Y BAJA los escalones
			que estén a su alcance (Run.REACH): pasa a la altura del suelo que
			pisa. Antes se quedaba a la suya: un escalón de 1,2 con su cuerpo
			sólido la estrellaba, y uno más bajo la dejaba flotando. El dueño
			quería que la senda "suba y baje" como en el original (The Winter),
			y con esto una rampa es una fila de escalones bajos. Un suelo más
			alto que el alcance sigue siendo una pared (o un vacío), y más
			bajo que el alcance, una caída. Diferencias de menos de STEP_MIN
			no cuentan (dos losas casi a ras).
		]]
		local top = Run.floorUnder(w, s.pos.X, s.pos.Z, s.y)
		if top and math.abs(top - s.y) >= Run.STEP_MIN then
			s.y = top
			mark(s, "step")
		end
	end

	-- 4. Lo que hay aquí.
	enterTriggers(s)

	pickUp(s, w.diamonds, s.got.diamonds)
	local crowns = pickUp(s, w.crowns, s.got.crowns)
	local hearts = pickUp(s, w.hearts, s.got.hearts)
	for _, i in ipairs(hearts or EMPTY) do
		checkpoint(s, "heart", i)
	end
	for _, i in ipairs(crowns or EMPTY) do
		checkpoint(s, "crown", i)
	end

	if Run.blocked(w, s.pos.X, s.pos.Z, s.y, s.t) then
		s.over = "choque"
		return s
	end
	if not s.air then
		for _, finish in ipairs(w.finishes or EMPTY) do
			if inside(finish, s.pos.X, s.pos.Z) then
				s.over = "meta"
				return s
			end
		end
	end
	return s
end

----------------------------------------------------------------------
-- Correr un rato
----------------------------------------------------------------------

--[[
	Avanza la simulación hasta el segundo `until_`, metiendo los toques en su
	paso. `taps` son los segundos en que el jugador tocó, en orden.

	Es lo que usa el juez: con los toques de una corrida y el nivel, repite la
	corrida entera. Y es lo que usan el juego y el editor cada frame, con el
	segundo de ahora y la lista de toques que llevan: así el toque entra
	exactamente en el mismo paso en los tres.
]]
--[[
	`s.tapIndex` es el primer toque de la lista que todavía no se usó, y se
	lleva al día DENTRO del bucle: la foto de un checkpoint se toma en mitad
	de un paso, y tiene que saber qué toques ya entraron. Por eso, al seguir
	desde una foto (Run.restore), la lista que se pasa es la de la corrida
	que llegó al checkpoint con los toques nuevos añadidos detrás.
]]
function Run.advance(s, until_, taps)
	s.tapIndex = s.tapIndex or 1
	while not s.over and s.t + Run.STEP <= until_ + 1e-9 do
		-- Los toques que caen en este paso, antes de darlo.
		while taps and taps[s.tapIndex] and taps[s.tapIndex] <= s.t + Run.STEP do
			Run.tap(s)
			s.tapIndex += 1
		end
		Run.step(s)
	end
	return s
end

-- La corrida entera, de una: para el juez y para las pruebas.
function Run.play(world, taps, limit)
	local s = Run.new(world)
	Run.advance(s, limit or 600, taps)
	return s
end

----------------------------------------------------------------------
-- El juez
----------------------------------------------------------------------

-- Una lista de toques que llega de un cliente: números de verdad, en orden
-- estricto, sin negativos, y no infinitos.
function Run.validTaps(taps)
	if typeof(taps) ~= "table" or #taps > Run.MAX_TAPS then
		return false
	end
	local previous = -math.huge
	for i = 1, #taps do
		local t = taps[i]
		-- t ~= t descarta NaN, que pasa por el remoto y envenena las sumas.
		if typeof(t) ~= "number" or t ~= t or t < 0 or t == math.huge or t <= previous then
			return false
		end
		previous = t
	end
	return true
end

local function countAfter(got, from)
	local n = 0
	for _, t in pairs(got) do
		if from == nil or t > from + 1e-6 then
			n += 1
		end
	end
	return n
end

--[[
	EL VEREDICTO de una corrida, para el servidor. Repite la corrida con sus
	toques hasta `until_` y dice qué pasó. El cliente no decide nada: si dice
	que ganó y la repetición no llega a la meta, no ganó.

	`from`: la corrida siguió desde un checkpoint en ese segundo ("Continuar").
	Los toques que llegan son los de la corrida que lo alcanzó hasta ese
	segundo, más los de después: como la simulación es la misma, repetirlos
	desde el principio pasa por el mismo checkpoint en el mismo paso. Si la
	repetición NO pasa por un checkpoint en `from`, la corrida se rechaza. Lo
	recogido antes de `from` no cuenta: al continuar se empieza de cero.
]]
function Run.judge(world, taps, until_, from)
	if not Run.validTaps(taps) then
		return nil
	end
	local s = Run.play(world, taps, until_)
	local checkpointOk = from == nil
	if from ~= nil then
		for _, c in ipairs(s.checkpoints) do
			if math.abs(c.t - from) <= Run.STEP * 0.5 then
				checkpointOk = true
				break
			end
		end
	end
	return {
		over = s.over,
		finished = s.over == "meta",
		t = s.t,
		checkpointOk = checkpointOk,
		diamonds = countAfter(s.got.diamonds, from),
		crowns = countAfter(s.got.crowns, from),
		hits = s.hits,
	}, s
end

----------------------------------------------------------------------
-- El ritmo
----------------------------------------------------------------------

--[[
	A cuánto de la música cae un toque. Ya no hay "giros del nivel" contra los
	que medir, pero el juego sigue siendo de ritmo: lo que se mide es a qué
	distancia queda cada toque del golpe más cercano de la canción, en una
	rejilla de medio beat (los giros caen en el golpe o en el contratiempo).
	Positivo es tarde, negativo pronto.
]]
function Run.beatOffset(t, bpm, firstBeat)
	if typeof(bpm) ~= "number" or bpm <= 0 then
		return nil
	end
	local grid = 60 / bpm / 2
	local from = firstBeat or 0
	local k = math.floor((t - from) / grid + 0.5)
	return t - (from + k * grid)
end

--[[
	Lo preciso que fue una corrida: la media de lo lejos del golpe que cayeron
	sus toques, en segundos (menos es mejor). Es lo que decide el fantasma, el
	logro de precisión y la puntuación del desafío. nil si no hubo toques.
]]
function Run.accuracy(hits, bpm, firstBeat)
	if typeof(hits) ~= "table" or #hits == 0 then
		return nil
	end
	local total = 0
	for _, t in ipairs(hits) do
		local offset = Run.beatOffset(t, bpm, firstBeat)
		if not offset then
			return nil
		end
		total += math.abs(offset)
	end
	return total / #hits
end

return Run
