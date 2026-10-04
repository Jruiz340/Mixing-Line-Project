--[[
	Run — la simulación de una corrida

	El corazón del juego nuevo. Una corrida ya no es una fórmula sobre una
	lista de tiempos de giro: es una SIMULACIÓN que se da pasos fijos, y la
	corren igual el jugador, el "probar aquí" del editor y el juez del
	servidor. Con los mismos toques y el mismo nivel, los tres llegan al mismo
	sitio y al mismo veredicto, que es lo único que este juego necesita para
	no poder hacerse trampa.

	POR QUÉ SE TIRÓ EL SISTEMA ANTERIOR. Antes el nivel era una lista de
	segundos de giro, y el lado de tu giro número N salía de N. Eso ataba al
	jugador a ejecutar un guion: si te desviabas, los giros siguientes iban a
	donde el autor había escrito para otras esquinas y te morías. Tres
	sesiones de parches después (lados a medida, el lado según el suelo, ver
	los cruces) el diagnóstico quedó claro: el problema era el modelo. Aquí no
	hay camino. Hay un sitio donde empiezas, un sitio donde acabas, suelo, y
	cosas que te empujan.

	LAS REGLAS, todas:

	  - La línea avanza sola, recta, a su velocidad.
	  - Tocar la gira 90 grados, ALTERNANDO lado. Alternar significa que la
	    línea va y viene entre dos direcciones perpendiculares, que es
	    exactamente lo que hace el original. En el aire tocar no hace nada.
	  - Un trigger de TOQUE la gira 90 grados al lado que diga el trigger (y
	    ése sí puede repetir lado). Otro cambia su velocidad. Un trigger de
	    MOMENTO cambia la velocidad en un segundo de la canción.
	  - Un impulso la lanza hacia arriba. Desde ahí es una piedra: cae con la
	    gravedad arrastrando su velocidad, y aterriza en lo que se encuentre.
	  - SIN SUELO NO SE MUERE: se cae. Con la misma gravedad, planeando según
	    la velocidad que llevaba. Si abajo hay una plataforma, aterriza y
	    sigue viva. Se acaba cuando cae por debajo de todo el nivel.
	  - Chocar con algo marcado "Sólido" mata.
	  - Tocar la marca de FINAL es ganar.

	Nada de esto mira el reloj de la canción para decidir si vives: la música
	es ambiente y referencia para construir, no el juez.

	EL PASO FIJO. `Run.STEP` es el paso de la simulación y no se negocia: si
	el cliente avanzara de 1/144 y el servidor de 1/60, los dos recorrerían
	caminos ligeramente distintos y el juez empezaría a mentir. Quien la use
	acumula el tiempo real y gasta pasos enteros (ver Run.advance).
]]

local Run = {}

-- El paso de la simulación. Fino para que un giro caiga donde se tocó, y
-- grueso para que avanzar un segundo no cueste mil cuentas.
Run.STEP = 1 / 120

--[[
	El peso. Es el mismo para todos los niveles a propósito: lo que hace que
	un juego así se pueda aprender es que la caída se sienta SIEMPRE igual, y
	que mirando un hueco sepas sin pensarlo si lo vas a cruzar.

	120 studs/s² con la línea a 14-30 studs/s deja un arco que cruza entre 14
	y 30 studs por cada segundo de caída: un salto que se lee.
]]
Run.GRAVITY = 120

-- Cuánto perdona apoyarse: la línea tiene grosor y las piezas se colocan a
-- ojo. Exigir que coincidan al milímetro sería una tortura para quien
-- construye.
Run.REACH = 1.5

-- Cuánto por debajo del suelo más bajo del nivel se da por perdida la caída.
Run.FALL_OUT = 40

----------------------------------------------------------------------
-- Geometría: qué hay debajo
----------------------------------------------------------------------

local function inside(box, x, z)
	return x >= box.x0 and x <= box.x1 and z >= box.z0 and z <= box.z1
end
Run.inside = inside

--[[
	La cara de arriba del suelo más alto que hay en (x, z) por debajo (o a la
	altura) de `from`, o nil si ahí no hay nada. Es la pregunta que se hace al
	caer ("¿en qué aterrizo?") y al andar ("¿tengo suelo?").
]]
function Run.floorUnder(floors, x, z, from)
	local best = nil
	for _, f in ipairs(floors or {}) do
		if inside(f, x, z) then
			local top = f.y or 0
			if (from == nil or top <= from + Run.REACH) and (best == nil or top > best) then
				best = top
			end
		end
	end
	return best
end

-- Si la línea, a la altura `y`, está apoyada en algo en (x, z).
function Run.standing(floors, x, z, y)
	local top = Run.floorUnder(floors, x, z, y)
	return top ~= nil and math.abs(top - y) <= Run.REACH
end

----------------------------------------------------------------------
-- Girar
----------------------------------------------------------------------

-- 90 grados. side = 1 es hacia un lado, -1 hacia el otro.
function Run.rotate(dir, side)
	if side < 0 then
		return Vector3.new(dir.Z, 0, -dir.X)
	end
	return Vector3.new(-dir.Z, 0, dir.X)
end

----------------------------------------------------------------------
-- Empezar
----------------------------------------------------------------------

--[[
	`world` es lo que hace falta para correr un nivel, y nada más:
	  start   { x, z, dir }      donde y hacia dónde empieza
	  finish  { x0, x1, z0, z1 } la caja de la marca de final (o nil)
	  speed   studs por segundo de salida
	  floors  cajas con `y` (cara de arriba) donde se puede andar
	  solids  cajas que matan (ver Stage.blockedAt)
	  turns   triggers de toque que giran: { caja..., side = 1 | -1 }
	  boosts  triggers de toque que cambian la velocidad: { caja..., speed }
	  jumps   triggers de toque que lanzan hacia arriba: { caja..., rise }
	  times   cambios de velocidad por segundo: { t, speed } ordenados
	  deathY  por debajo de esto, la caída se da por perdida
]]
function Run.new(world)
	local start = world.start or { x = 0, z = 0 }
	local dir = start.dir or Vector3.new(1, 0, 0)
	local y = Run.floorUnder(world.floors, start.x, start.z) or 0
	return {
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
		-- En qué triggers estaba el paso anterior, para que cada uno actúe al
		-- ENTRAR y no sesenta veces por segundo mientras lo pisas.
		inside = {},
		-- El siguiente cambio de velocidad por tiempo que queda por aplicar.
		nextTime = 1,
		over = nil, -- nil, "caida", "choque" o "meta"
		turns = 0,
	}
end

----------------------------------------------------------------------
-- Tocar
----------------------------------------------------------------------

--[[
	El toque del jugador: gira 90 grados al lado que toque. En el aire no hace
	nada —ya estás volando, y lo que decide dónde caes es de dónde saltaste—,
	y con la corrida acabada tampoco.
]]
function Run.tap(s)
	if s.over or s.air then
		return false
	end
	s.dir = Run.rotate(s.dir, s.side)
	s.side = -s.side
	s.turns += 1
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
		for i, trigger in ipairs(list or {}) do
			local key = kind .. i
			if inside(trigger, s.pos.X, s.pos.Z) then
				now[key] = true
				if not was[key] then
					apply(trigger)
				end
			end
		end
	end

	-- Girar: el trigger dice el lado, y la alternancia del jugador sigue
	-- despues de el (ver `side` en Run.new).
	sweep(w.turns, "t", function(trigger)
		if not s.air then
			s.dir = Run.rotate(s.dir, trigger.side or 1)
			s.side = -(trigger.side or 1)
			s.turns += 1
		end
	end)
	-- Cambiar de velocidad.
	sweep(w.boosts, "b", function(trigger)
		s.speed = math.max(trigger.speed or s.speed, 0)
	end)
	-- Lanzar hacia arriba: desde aqui es una piedra (ver Run.step).
	sweep(w.jumps, "j", function(trigger)
		if not s.air then
			-- Para subir `rise` studs hace falta esta velocidad: v = raiz(2gh).
			s.vy = math.sqrt(2 * Run.GRAVITY * math.max(trigger.rise or 14, 0))
			s.air = true
		end
	end)

	s.inside = now
end

--[[
	Un paso de la simulación. Devuelve el estado, y `s.over` dice si se acabó
	y por qué. El orden importa y es éste:

	  1. la velocidad que toque en este segundo (triggers de momento);
	  2. avanzar en horizontal;
	  3. la altura: caer, aterrizar, o seguir apoyada;
	  4. lo que haya aquí: triggers, sólidos, la meta.

	Avanzar antes de mirar qué hay es lo que hace que un trigger colocado
	justo en el borde actúe al pisarlo y no un paso antes.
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
				lado y el cubo seguiría de largo (que es justo el fallo que
				tenía el impulso antes).
			]]
			local top = Run.floorUnder(w.floors, s.pos.X, s.pos.Z, before + Run.REACH)
			if top and top >= s.y - Run.REACH then
				s.y = top
				s.vy = 0
				s.air = false
			end
		end
		if s.y < (w.deathY or -Run.FALL_OUT) then
			s.over = "caida"
			return s
		end
	elseif not Run.standing(w.floors, s.pos.X, s.pos.Z, s.y) then
		--[[
			SIN SUELO NO SE MUERE: SE CAE. Antes se moría en el instante en que
			el suelo faltaba, y eso convertía cada borde en una pared
			invisible. Ahora empieza a caer con la velocidad que llevaba, así
			que un hueco estrecho se cruza de carrerilla y una plataforma más
			baja se puede alcanzar. Morirse es caerse del nivel, no pisar mal.
		]]
		s.air = true
		s.vy = 0
	end

	-- 4. Lo que hay aquí.
	enterTriggers(s)

	if w.finish and inside(w.finish, s.pos.X, s.pos.Z) and not s.air then
		s.over = "meta"
		return s
	end
	if Run.blocked(w.solids, s.pos.X, s.pos.Z, s.y, s.t) then
		s.over = "choque"
		return s
	end
	return s
end

--[[
	Si hay algo sólido aquí. Una pieza sólida solo mata si la línea le pasa
	POR DENTRO: volar por encima de unos pinchos no puede matarte.
]]
function Run.blocked(solids, x, z, y, t)
	for _, box in ipairs(solids or {}) do
		local vivo = (not box.from or t >= box.from) and (not box.until_ or t < box.until_)
		local alto = box.y == nil or (y >= (box.y0 or -math.huge) - Run.REACH and y <= box.y + Run.REACH)
		if vivo and alto and inside(box, x, z) then
			return box
		end
	end
	return nil
end

----------------------------------------------------------------------
-- Correr un rato
----------------------------------------------------------------------

--[[
	Avanza la simulación hasta el segundo `until_`, metiendo los toques en su
	paso. `taps` son los segundos en que el jugador tocó, en orden.

	Es lo que usa el juez: con los toques de una corrida y el nivel, repite la
	corrida entera y dice en qué acabó. Y es lo que usan el juego y el editor
	cada frame, pasándoles el segundo de ahora.

	Un toque se aplica en el paso en el que cae. Ésa es la precisión del
	juego: Run.STEP, igual para todos.
]]
function Run.advance(s, until_, taps, from)
	local i = from or s.tapIndex or 1
	while not s.over and s.t + Run.STEP <= until_ do
		-- Los toques que caen en este paso, antes de darlo.
		while taps and taps[i] and taps[i] <= s.t + Run.STEP do
			Run.tap(s)
			i += 1
		end
		Run.step(s)
	end
	s.tapIndex = i
	return s
end

-- La corrida entera, de una: para el juez y para las pruebas.
function Run.play(world, taps, limit)
	local s = Run.new(world)
	Run.advance(s, limit or 600, taps)
	return s
end

return Run
