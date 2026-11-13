--[[
	LevelKit — la caja de herramientas para HACER NIVELES (05/11/2026).

	El dueño: "que te programes algo que tenga memoria para futuros niveles y
	lo vayas perfeccionando; así cada nivel no es empezar de 0". Esto es lo
	que todos los niveles repiten, sacado del cuaderno de Primera Luz:

	  - el ritmo (BPM, primer golpe, studs por golpe) y los TOQUES en golpes;
	  - el TRAZO que sale de esos toques con la misma simulación del juego
	    (Run), con sus caídas, y las preguntas sobre él (dónde va la línea a
	    tal segundo, a tal distancia, qué hay junto al camino);
	  - la CÁMARA y lo que no puede taparla (viewClear);
	  - las PIEZAS (part, model) y el azar con semilla (siempre igual);
	  - el CAMINO (route) en tramos que se FORMAN delante de la línea;
	  - el TERRENO ESCULPIDO (sculpt): el suelo del nivel son celdas de
	    terreno a distintas alturas, pisables por arriba y sólidas por los
	    lados, con "perfiles" (colinas, lago, rocas, bancales, prado);
	  - los marcadores (salida, diamantes, coronas, cámara, cielo, textos);
	  - la COMPROBACIÓN con el juez (se completa, lo recoge todo, perdona
	    0,1 s de toque, y 8 jugadores con error al azar);
	  - los % pintados y ESCRIBIR el nivel como datos.

	Lo que es de CADA nivel (su canción, sus toques, sus secciones, su
	decorado y su historia) queda en su cuaderno, en tools/levels/. El
	manual de cómo se diseña (lo aprendido de cada nivel) está en
	tools/levels/MANUAL.md: leerlo antes de hacer uno, y ponerle lo nuevo.

	Uso, en un cuaderno (desde dancing-line, `lune run tools/levels/X`):

		local Kit = require("../lib/LevelKit")
		local L = Kit.begin({ id = "X", bpm = 105, offset = 0.168, spb = 14,
			taps = { 8, 16, ... }, endBeat = 202, sections = { ... } })
		L.camera(CAM); L.route(); L.sculpt({ flats = ... })
		-- ... el decorado del nivel con L.part / L.model / Props ...
		local length = L.verify()
		L.percentLabels(length)
		L.write({ name = "...", subtitle = "...", ... })
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local Vector3 = roblox.Vector3

local Kit = {}

local function loadModule(path)
	local source = fs.readFile(path)
	local chunk = luau.load(source, { debugName = path, environment = { Vector3 = Vector3 } })
	return chunk()
end
Kit.Run = loadModule("src/ReplicatedStorage/DancingLine/Run.luau")
-- Las formas del arte (las mismas del editor del juego: ver Shapes.luau).
Kit.Shapes = loadModule("src/ReplicatedStorage/DancingLine/Shapes.luau")

--[[
	EL CATÁLOGO DE DISEÑOS (Decor, 06/11/2026): los 106 diseños que ya tenía
	el juego (árboles, cristales, faros, molinos, barcos, globos, farolillos,
	icebergs, cascadas...), los mismos del editor. El dueño: "aprovecha lo
	que tenemos para integrarlo y animarlo". Decor arma Instances; aquí se
	arma en un Model de Lune y se pasa a piezas de nivel (Kit.decor). Se
	carga la primera vez que se pide (tarda un poco).
]]
local DecorModule = nil
local function decorModule()
	if DecorModule then
		return DecorModule
	end
	local env = {}
	for key, value in roblox do
		env[key] = value
	end
	-- (Random de Lune no existe: un xorshift con semilla, siempre igual)
	local Random = {}
	Random.__index = Random
	function Random.new(seed)
		local state = math.floor(tonumber(seed) or 12345) % 4294967296
		return setmetatable({ state = state == 0 and 2463534242 or state }, Random)
	end
	function Random:_next()
		local x = self.state
		x = bit32.bxor(x, bit32.lshift(x, 13))
		x = bit32.bxor(x, bit32.rshift(x, 17))
		x = bit32.bxor(x, bit32.lshift(x, 5))
		self.state = x
		return x / 4294967296
	end
	function Random:NextNumber(min, max)
		min, max = min or 0, max or 1
		return min + (max - min) * self:_next()
	end
	function Random:NextInteger(min, max)
		return math.floor(min + (max - min + 1) * self:_next())
	end
	env.Random = Random
	local source = fs.readFile("src/ReplicatedStorage/DancingLine/Decor.luau")
	DecorModule = luau.load(source, { debugName = "Decor", environment = env })()
	return DecorModule
end
--[[
	Kit.decor(id, opts) → las piezas del diseño en coordenadas LOCALES (el pie
	en 0,0,0), como las de Shapes: { n, shape, p, s, r, c, m, tr }. opts son
	las de Decor (seed, scale, yaw, palette, detail, tint, tintAmount...);
	tint/color pueden ir como { r, g, b }.
]]
function Kit.decor(id, opts)
	local Decor = decorModule()
	opts = table.clone(opts or {})
	for _, key in ipairs({ "tint", "fruit" }) do
		if type(opts[key]) == "table" then
			local c = opts[key]
			opts[key] = roblox.Color3.fromRGB(c[1], c[2], c[3])
		end
	end
	opts.seed = opts.seed or 1
	local model = roblox.Instance.new("Model")
	Decor.build(id, model, roblox.CFrame.new(0, 0, 0), opts)
	local parts = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			local cf = d.CFrame
			local rx, ry, rz = cf:ToOrientation()
			local shape = "Block"
			if d.ClassName == "WedgePart" then
				shape = "Wedge"
			elseif d.ClassName == "CornerWedgePart" then
				shape = "CornerWedge"
			elseif d.ClassName == "Part" then
				shape = d.Shape.Name
			end
			local c = d.Color
			table.insert(parts, {
				n = d.Name, shape = shape, p = cf.Position, s = d.Size,
				r = { math.floor(math.deg(rx) * 100 + 0.5) / 100, math.floor(math.deg(ry) * 100 + 0.5) / 100, math.floor(math.deg(rz) * 100 + 0.5) / 100 },
				c = { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) },
				m = d.Material.Name, tr = d.Transparency > 0 and d.Transparency or nil,
			})
		end
	end
	return parts
end
function Kit.decorList()
	return decorModule().list()
end

--[[
	LOS MAPEOS DEL DUEÑO (06/11/2026). Él mapea los giros de un nivel nuevo
	en el juego (botón "Mapear", MapTool) y se guardan en el DataStore; se
	leen desde Studio (tools/levels/studio/leer_mapeo.luau) y se guardan en
	tools/levels/mapeos/<clave>.json. Kit.loadMap los abre; Kit.tapsFromSeconds
	pasa los segundos de sus toques a golpes de la canción ya medida. Sus
	marcas (salto, caída, momento) dicen dónde quiere algo especial. Lo que
	no tocó (un silencio largo) NO es solo una recta: una caída planeando,
	un vuelo de plataforma en plataforma, algo que pasa en el fondo...
]]
function Kit.loadMap(path)
	local serde = require("@lune/serde")
	return serde.decode("json", fs.readFile(path))
end
function Kit.tapsFromSeconds(seconds, bpm, offset, snap)
	local P = 60 / bpm
	local out = {}
	for _, t in ipairs(seconds) do
		local b = (t - (offset or 0)) / P
		if snap then
			-- (opcional) al 1/snap de golpe más cercano: corrige el pulso de la mano
			b = math.floor(b * snap + 0.5) / snap
		end
		b = math.floor(b * 1000 + 0.5) / 1000
		if #out == 0 or b > out[#out] then
			table.insert(out, b)
		end
	end
	return out
end

local function V(x, y, z)
	return Vector3.new(x, y, z)
end
local function r3(n)
	return math.floor(n * 1000 + 0.5) / 1000
end
local function mix(c, k, to)
	to = to or { 255, 255, 255 }
	return { math.floor(c[1] + (to[1] - c[1]) * k + 0.5), math.floor(c[2] + (to[2] - c[2]) * k + 0.5), math.floor(c[3] + (to[3] - c[3]) * k + 0.5) }
end
Kit.V, Kit.r3, Kit.mix = V, r3, mix

--[[
	Las FORMAS en que una pieza del camino llega a su sitio cuando la línea
	se acerca (animación por cercanía, Area). Lo aprendido: que suba de
	abajo o salga del agua se ve bien; que caiga del cielo, no (lo dijo el
	dueño del muelle de Primera Luz). "side" llega de los lados.
]]
-- (05/11/2026: Area 80 / Spread 30 = el camino acaba de formarse ~50 studs
-- antes, unos 2 s; el informe, antipatrones: "camino que se forma <2 s
-- antes, sin ayuda musical → frustración".)
Kit.FORMS = {
	rise = function()
		-- (11/11/2026) El dueño, tras jugarlo: "las animaciones de construcción
		-- del camino todavía ocurren muy adelante del jugador, debe ser más
		-- cerca". Antes Area 80 / Spread 30 (hecho 50 studs antes); ahora
		-- 46 / 20: acaba de formarse a 26 studs, menos de un segundo.
		-- Y es un "slide" con su distancia FIJA, no un "rise": "rise" sube
		-- cada pieza su propia altura + 2, así que una tapa fina casi no se
		-- movía y se quedaba flotando mientras su cuerpo subía (el dueño:
		-- "su base ya está arriba flotando y solo sube su cuerpo").
		return { Anim = "slide", From = { 0, -3.2, 0 }, Area = 46, Spread = 20, Easing = "back" }
	end,
	float = function()
		return { Anim = "slide", From = { 0, -6, 0 }, Area = 46, Spread = 20, Easing = "out" }
	end,
	side = function(DN, sideSign)
		return { Anim = "slide", From = { DN.X * 12 * sideSign, 2, DN.Z * 12 * sideSign }, Area = 46, Spread = 20, Easing = "back" }
	end,
	none = function()
		return {}
	end,
}

--[[
	spec:
	  id, bpm, offset (primer golpe, s), spb (studs por golpe)
	  taps      golpes en los que se toca (cada toque gira 90° alternando)
	  endBeat   golpe en que acaba el trazo (la meta)
	  width     ancho del camino (8: 2,9 veces la línea; perdona 0,1 s)
	  depth     lo que el camino sobresale de su suelo (3)
	  drop      cuánto baja cada caída (10)
	  falls     golpes en que el camino se acaba y se cae a la terraza de abajo
	  sections  { id, b0, b1, form, route = {...}, terrain = {...} } (ver
	            route y sculpt)
	  seed      la semilla del azar (el nivel sale siempre igual)
	  tail      lo que sigue el camino tras la meta (20)
	  speeds    { { b, spb } } cambios de velocidad
	  jumps     { { b, rise } } impulsos (con hueco de verdad debajo)
	  bridges   { { b0, b1, crumble? } } puentes de tablas
	  branches  { { fork, merge, taps, width, diamonds } } DESVÍOS EN ROMBO:
	            rutas opcionales más difíciles con diamantes que vuelven al
	            camino en el mismo segundo (ver "LOS DESVÍOS EN ROMBO" y
	            ESTUDIO_CAMINOS.md §11). L.verify comprueba cada uno.
	  (y en cada sección: route.style "path" | "planks" | "rails" | "racing"
	   | "stones" | "walkway" | "trench" | "keys" | "none", y mesa.style
	   "pillars" | "island" | "wall" | "lake": ver L.route y L.mesas)
	  uturns    { golpes } CAMBIOS DE RUMBO: ese toque repite el lado del
	            anterior (el zigzag gira 90°; dos iguales, una herradura).
	            Sin caídas. El decorado "de lado" usa L.sideAt(t) /
	            L.sideNear(p) en vez de L.DN.
]]
function Kit.begin(spec)
	local Run = Kit.Run
	local L = { spec = spec, Run = Run, Shapes = Kit.Shapes, V = V, r3 = r3, mix = mix, decor = Kit.decor }
	local T0 = os.clock()
	function L.lap(label)
		print(string.format("[%.1f s] %s", os.clock() - T0, label))
	end

	------------------------------------------------------------------
	-- El ritmo
	------------------------------------------------------------------
	local BPM, OFFSET, SPB = spec.bpm, spec.offset or 0, spec.spb or 12
	local P = 60 / BPM
	local SPEED = SPB * BPM / 60
	local function beat(b)
		return OFFSET + b * P
	end
	local WIDTH = spec.width or 8
	local HALF = WIDTH / 2
	local DEPTH = spec.depth or 3
	local DROP = spec.drop or 10
	local FALLS = spec.falls or {}
	local END_BEAT = spec.endBeat
	local SECTIONS = spec.sections
	L.BPM, L.OFFSET, L.SPB, L.P, L.SPEED, L.beat = BPM, OFFSET, SPB, P, SPEED, beat
	L.WIDTH, L.HALF, L.DEPTH, L.DROP, L.FALLS, L.END_BEAT, L.SECTIONS = WIDTH, HALF, DEPTH, DROP, FALLS, END_BEAT, SECTIONS

	local function sectionAt(t)
		local b = (t - OFFSET) / P
		for i, s in ipairs(SECTIONS) do
			if b < s.b1 then
				return s, i
			end
		end
		return SECTIONS[#SECTIONS], #SECTIONS
	end
	L.sectionAt = sectionAt

	local tapTimes = {}
	for _, b in ipairs(spec.taps) do
		table.insert(tapTimes, beat(b))
	end
	for i = 2, #tapTimes do
		assert(tapTimes[i] > tapTimes[i - 1], "los toques van en orden: " .. i)
	end
	L.tapTimes = tapTimes
	--[[
		ESCALONES (11/11/2026): spec.steps = { { b0, b1, rise, every } }. Del
		golpe b0 al b1, cada `every` golpes (1) la senda SUBE `rise` studs
		(1,2; negativo, baja): una rampa de escalones que la línea sube
		andando (ver Run, "ESCALONES"; antes solo podía bajar, con caídas).
		Se puede tocar en mitad de la rampa: no es un vuelo. Cada escalón va
		lejos de un toque (0,2 golpes): no cae en una esquina.
	]]
	local STEPS = {}
	for _, st in ipairs(spec.steps or {}) do
		local rise = st.rise or -1.2
		-- (11/11/2026) SOLO HACIA ABAJO. El dueño, tras jugarlo: "que la línea
		-- baje escaleras funciona, pero que suba se ve mal, eso no está en
		-- el original". Run sabe subir, pero los niveles no lo usan.
		assert(rise < 0 or st.allowUp, "los escalones solo bajan (lo decidió el dueño: subir se ve mal); golpe " .. tostring(st.b0))
		assert(math.abs(rise) <= Run.REACH - 0.1, "un escalón de más de " .. (Run.REACH - 0.1) .. " es una pared")
		local b = st.b0
		while b <= st.b1 + 1e-6 do
			for _, tb in ipairs(spec.taps) do
				assert(math.abs(tb - b) >= 0.2, "el escalón del golpe " .. b .. " cae pegado a un toque (" .. tb .. "): muévelo medio golpe")
			end
			table.insert(STEPS, { t = beat(b), dy = rise, b = b })
			b += st.every or 1
		end
	end
	table.sort(STEPS, function(x, y)
		return x.t < y.t
	end)
	L.STEPS = STEPS
	local function levelAt(t)
		local y = 0
		for _, fb in ipairs(FALLS) do
			if t >= beat(fb) then
				y -= DROP
			end
		end
		for _, st in ipairs(STEPS) do
			if t >= st.t then
				y += st.dy
			end
		end
		return y
	end
	L.levelAt = levelAt

	------------------------------------------------------------------
	-- El trazo (en planta; las caídas no cambian la planta)
	------------------------------------------------------------------
	--[[
		spec.speeds = { { b, spb } }: desde ese golpe, otros studs por golpe
		(más energía en el segundo acto; el informe: "pocos y justificados").
	]]
	local TIMES = {}
	for _, sp in ipairs(spec.speeds or {}) do
		table.insert(TIMES, { t = beat(sp.b), speed = sp.spb * BPM / 60 })
	end
	table.sort(TIMES, function(a, b)
		return a.t < b.t
	end)
	L.TIMES = TIMES
	--[[
		LA VELOCIDAD MÍNIMA (06/11/2026). El dueño: "hay partes donde la línea
		es muy lenta, y no puede ser así; siempre debe tener una velocidad semi
		normal o semi rápida, eso es lo que hace que estemos al tanto de todo".
		Ningún tramo por debajo de MIN_SPEED studs/s (28).
	]]
	L.MIN_SPEED = spec.minSpeed or 28
	assert(SPEED >= L.MIN_SPEED - 0.01, string.format("la línea va lenta al empezar: %.1f studs/s (mínimo %d)", SPEED, L.MIN_SPEED))
	for _, tm in ipairs(TIMES) do
		assert(tm.speed >= L.MIN_SPEED - 0.01, string.format("la línea va lenta en el segundo %.1f: %.1f studs/s (mínimo %d)", tm.t, tm.speed, L.MIN_SPEED))
	end
	local function baseWorld()
		return {
			start = { x = 0, z = 0, y = 1, dir = V(1, 0, 0) },
			finishes = {}, speed = SPEED,
			floors = { { x0 = -1e5, x1 = 1e5, z0 = -1e5, z1 = 1e5, y = 0, y0 = -1 } },
			solids = {}, turns = {}, turnTimes = {}, boosts = {}, jumps = {}, times = TIMES,
			diamonds = {}, crowns = {}, hearts = {}, deathY = -1000,
		}
	end
	L.baseWorld = baseWorld
	local world = baseWorld()
	--[[
		CAMBIOS DE RUMBO (05/11/2026). spec.uturns = { golpes }: en ese toque
		(tiene que estar en spec.taps) la línea gira AL MISMO LADO que en el
		toque anterior, en vez de alternar. Dos giros iguales seguidos: la
		diagonal por la que va el zigzag gira 90° (y la cámara con ella, ver
		GameCamera.diagonal); dos cambios de rumbo iguales, una HERRADURA (la
		línea vuelve por un carril paralelo). En el nivel es un marcador
		TurnHere: una CAJA en la esquina (ver Run.sideFor); quien toca dentro
		gira al lado bueno. Primero fue una ventana de TIEMPO (TurnWhen), pero
		el jugador simulado lo tumbó: quien sigue bien el camino pero se va
		adelantando o atrasando poco a poco (sin salirse) acaba fuera de la
		ventana. La caja va por SITIO, como mira el jugador.
		El lado de cada uno sale de cómo va el zigzag en ese momento (el kit
		dice hacia dónde gira el rumbo: si es al revés, mover el cambio un
		toque). Con cambios de rumbo NO puede haber caídas (spec.falls): las
		terrazas de las caídas van a lo largo de un eje fijo.
	]]
	L.uturns = {}
	for _, ub in ipairs(spec.uturns or {}) do
		local k = table.find(spec.taps, ub)
		assert(k, "el cambio de rumbo va en un toque: " .. ub)
		local t = tapTimes[k]
		local s = Run.new(world)
		Run.advance(s, t - Run.STEP * 2, tapTimes)
		local side = -s.side -- el del toque anterior
		-- la caja: desde `back` studs antes de la esquina (sin llegar a la
		-- anterior) hasta HALF + 2 después, y HALF + 2 a cada lado
		local corner, d = s.pos, s.dir
		local segIn = (t - (tapTimes[k - 1] or 0)) * s.speed
		local back = math.min(8, segIn - 4)
		assert(back >= 3, "el cambio de rumbo necesita tramo antes: " .. ub)
		local a = corner - d * back
		local b2 = corner + d * (HALF + 2)
		local side2 = HALF + 2
		local box = {
			x0 = math.min(a.X, b2.X) - (d.X == 0 and side2 or 0), x1 = math.max(a.X, b2.X) + (d.X == 0 and side2 or 0),
			z0 = math.min(a.Z, b2.Z) - (d.Z == 0 and side2 or 0), z1 = math.max(a.Z, b2.Z) + (d.Z == 0 and side2 or 0),
			side = side,
		}
		table.insert(world.turns, box)
		local w = 0
		-- hacia dónde gira el rumbo: la diagonal antes y después
		local function diagonal(dir, sd)
			return (dir + Run.rotate(dir, sd)).Unit
		end
		local before = diagonal(s.dir, s.side)
		local after = diagonal(Run.rotate(s.dir, side), -side)
		local cross = before.X * after.Z - before.Z * after.X
		table.insert(L.uturns, { b = ub, t = t, w = w, side = side, before = before, after = after, box = box })
		print(string.format("  cambio de rumbo en el golpe %s: el zigzag gira a la %s (de %s a %s)", tostring(ub),
			cross > 0 and "derecha" or "izquierda", tostring(before), tostring(after)))
	end
	assert(#L.uturns == 0 or #FALLS == 0, "con cambios de rumbo no puede haber caídas")
	--[[
		spec.jumps = { { b, rise } }: un IMPULSO donde va la línea en ese golpe
		(lanza `rise` studs; ver Run). Debajo del vuelo, el camino tiene un
		HUECO de verdad (ver los tramos). Ningún toque puede caer en el aire.
	]]
	L.jumps = {}
	for _, j in ipairs(spec.jumps or {}) do
		local s = Run.new(world)
		Run.advance(s, beat(j.b), tapTimes)
		local pos, dir, speed = s.pos, s.dir, s.speed
		local PAD = 3
		local box = dir.X ~= 0 and { x0 = pos.X - PAD / 2, x1 = pos.X + PAD / 2, z0 = pos.Z - 7, z1 = pos.Z + 7 }
			or { x0 = pos.X - 7, x1 = pos.X + 7, z0 = pos.Z - PAD / 2, z1 = pos.Z + PAD / 2 }
		box.rise = j.rise or 4
		table.insert(world.jumps, box)
		local flight = 2 * math.sqrt(2 * box.rise / Run.GRAVITY)
		local t0 = beat(j.b) - (PAD / 2) / speed
		for _, t in ipairs(tapTimes) do
			assert(not (t > t0 - 0.12 and t < t0 + flight + 0.12), "toque en el aire de un salto (golpe " .. j.b .. ")")
		end
		table.insert(L.jumps, { b = j.b, pos = pos, dir = dir, rise = box.rise, t0 = t0, t1 = t0 + flight, box = box, pad = PAD })
	end
	local trace = Run.new(world)
	Run.advance(trace, beat(END_BEAT), tapTimes)
	assert(not trace.over, "el trazo no se acaba antes de tiempo")
	local finishPos, finishDir = trace.pos, trace.dir
	for _, fb in ipairs(FALLS) do
		for _, t in ipairs(tapTimes) do
			assert(not (t > beat(fb) - P * 0.6 and t < beat(fb) + P * 1.6), "toque pegado a una caida " .. fb)
		end
	end
	L.trace, L.finishPos, L.finishDir = trace, finishPos, finishDir

	local pts = {}
	for _, p in ipairs(trace.path) do
		-- (los saltos dejan marcas "air"/"land": en planta no cambian nada)
		if p.kind == "start" or p.kind == "turn" then
			table.insert(pts, { pos = p.pos, t = p.t, kind = p.kind })
		end
	end
	table.insert(pts, { pos = finishPos, t = trace.t, kind = "end" })
	local cum = { 0 }
	for i = 2, #pts do
		cum[i] = cum[i - 1] + (pts[i].pos - pts[i - 1].pos).Magnitude
	end
	local TOTAL = cum[#cum]
	L.pts, L.TOTAL = pts, TOTAL
	-- Dónde está la línea a una distancia del inicio: posición, dirección, tiempo.
	function L.routeAt(d)
		d = math.clamp(d, 0, TOTAL)
		for i = 2, #pts do
			if cum[i] >= d then
				local seg = cum[i] - cum[i - 1]
				local k = seg > 0 and (d - cum[i - 1]) / seg or 0
				local a, b = pts[i - 1], pts[i]
				local dir = seg > 0 and (b.pos - a.pos).Unit or finishDir
				return a.pos:Lerp(b.pos, k), dir, a.t + (b.t - a.t) * k
			end
		end
		return finishPos, finishDir, trace.t
	end
	-- Dónde está la línea (en planta) al segundo t, y hacia dónde va.
	function L.at(t)
		local s = Run.new(world)
		Run.advance(s, t, tapTimes)
		return s.pos, s.dir
	end
	-- Cuánto camino lleva la línea al segundo t.
	function L.distAtTime(t)
		for i = 2, #pts do
			if pts[i].t >= t then
				local k = (t - pts[i - 1].t) / math.max(pts[i].t - pts[i - 1].t, 1e-6)
				return cum[i - 1] + (cum[i] - cum[i - 1]) * k
			end
		end
		return TOTAL
	end
	-- Recorre el camino cada `step` studs: fn(pos, dir, t, sección, índice, d).
	function L.walk(step, from, to, fn)
		local idx = 0
		local d = from
		while d < to do
			local pos, dir, t = L.routeAt(d)
			idx += 1
			fn(pos, dir, t, sectionAt(t), idx, d)
			d += step
		end
	end
	local diag = V(1, 0, 1).Unit
	local DN = V(1, 0, -1).Unit -- de lado a la diagonal
	L.diag, L.DN = diag, DN
	--[[
		EL RUMBO: hacia dónde va el zigzag en cada segundo (la diagonal de
		GameCamera.diagonal) y su lado (lo que era DN). Sin cambios de rumbo
		es siempre diag y DN. El decorado que va "a los lados" o "delante"
		usa L.sideAt / L.headAt (o L.sideNear con solo un punto).
	]]
	local heads, HSTEP = {}, 0.25
	if #L.uturns > 0 then
		local s = Run.new(world)
		local t = 0
		while t <= trace.t + HSTEP do
			Run.advance(s, t, tapTimes)
			table.insert(heads, (s.dir + Run.rotate(s.dir, s.side)).Unit)
			t += HSTEP
		end
	end
	L.heads = heads
	function L.headAt(t)
		if #heads == 0 then
			return diag
		end
		-- la media de ±1,5 s: en las curvas el rumbo gira suave
		local i0 = math.clamp(math.floor((t - 1.5) / HSTEP) + 1, 1, #heads)
		local i1 = math.clamp(math.floor((t + 1.5) / HSTEP) + 1, 1, #heads)
		local sum = V(0, 0, 0)
		for i = i0, i1 do
			sum += heads[i]
		end
		if sum.Magnitude < 1e-3 then
			return heads[math.clamp(math.floor(t / HSTEP) + 1, 1, #heads)]
		end
		return sum.Unit
	end
	function L.sideAt(t)
		if #heads == 0 then
			return DN
		end
		local h = L.headAt(t)
		return V(h.Z, 0, -h.X)
	end

	-- Las caídas: en qué eje va el tramo y dónde está cada borde.
	local fallDir = V(1, 0, 0)
	if #FALLS > 0 then
		local _, d = L.at(beat(FALLS[1]))
		fallDir = d
	end
	local fallEdges = {}
	for i, fb in ipairs(FALLS) do
		fallEdges[i] = (L.at(beat(fb)))
	end
	local function along(p)
		return fallDir.X ~= 0 and p.X or p.Z
	end
	local FALL_SIGN = fallDir.X ~= 0 and fallDir.X or fallDir.Z
	L.fallDir, L.fallEdges, L.along, L.FALL_SIGN = fallDir, fallEdges, along, FALL_SIGN

	------------------------------------------------------------------
	-- Los tramos y sus rectángulos (sin solaparse en las esquinas)
	------------------------------------------------------------------
	local pieces = {}
	local bentPieces = 0
	for i = 1, #pts - 1 do
		local p, q = pts[i], pts[i + 1]
		local cuts = { { t = p.t, pos = p.pos, kind = p.kind } }
		local function cutAt(tf, kind)
			if tf > p.t and tf < q.t then
				table.insert(cuts, { t = tf, pos = p.pos:Lerp(q.pos, (tf - p.t) / (q.t - p.t)), kind = kind })
			end
		end
		for _, fb in ipairs(FALLS) do
			cutAt(beat(fb), "edge")
		end
		for _, st in ipairs(STEPS) do
			cutAt(st.t, "step")
		end
		-- el HUECO bajo cada salto: del 12 % al 80 % del vuelo no hay suelo
		for _, j in ipairs(L.jumps) do
			cutAt(j.t0 + (j.t1 - j.t0) * 0.12, "gapStart")
			cutAt(j.t0 + (j.t1 - j.t0) * 0.8, "gapEnd")
		end
		table.sort(cuts, function(x, y)
			return x.t < y.t
		end)
		table.insert(cuts, { t = q.t, pos = q.pos, kind = q.kind })
		for c = 1, #cuts - 1 do
			local a, b = cuts[c], cuts[c + 1]
			if a.kind == "gapStart" then
				continue -- el hueco: ahí no hay tramo
			end
			if (b.pos - a.pos).Magnitude > 1e-3 then
				--[[
					(05/11/2026) La dirección, DERECHA en su eje: donde un salto
					corta el tramo, la resta salía torcida una millonésima
					(-0,0000146, 0, 1) y `dir.X ~= 0` la tomaba por un tramo en X:
					su suelo salía de ancho cero (lo destapó la espina de pilares
					de Ruta de Ámbar: la línea aterrizaba y se caía).
				]]
				local d = b.pos - a.pos
				local dir = math.abs(d.X) >= math.abs(d.Z) and V(math.sign(d.X), 0, 0) or V(0, 0, math.sign(d.Z))
				if math.abs(d.X) > 1e-6 and math.abs(d.Z) > 1e-6 then
					bentPieces += 1
				end
				table.insert(pieces, {
					a = a.pos, b = b.pos, dir = dir, t0 = a.t, t1 = b.t,
					level = levelAt((a.t + b.t) / 2), startKind = a.kind, endKind = b.kind,
				})
			end
		end
	end
	if bentPieces > 0 then
		print("  tramos enderezados: " .. bentPieces)
	end
	for i, pc in ipairs(pieces) do
		pc.next = pieces[i + 1]
		pc.sec = sectionAt((pc.t0 + pc.t1) / 2)
		-- spec.bridges = { { b0, b1 } }: ahí el camino es un PUENTE de tablas
		-- sobre el vacío (sin meseta debajo): el tramo estrecho de verdad.
		local mid = (pc.t0 + pc.t1) / 2
		for _, br in ipairs(spec.bridges or {}) do
			if mid >= beat(br.b0) and mid <= beat(br.b1) then
				pc.bridge = br
			end
		end
	end
	local rects = {}
	for _, pc in ipairs(pieces) do
		local back = pc.startKind == "start" and HALF or (pc.startKind == "edge" and 6 or ((pc.startKind == "gapEnd" or pc.startKind == "step") and 0 or -HALF))
		local front = pc.endKind == "turn" and HALF or ((pc.endKind == "edge" or pc.endKind == "gapStart" or pc.endKind == "step") and 0 or (spec.tail or 20))
		pc.back, pc.front = back, front
		local a = pc.a - pc.dir * back
		local b = pc.b + pc.dir * front
		pc.ra, pc.rb = a, b
		local r = {
			x0 = math.min(a.X, b.X) - (pc.dir.X == 0 and HALF or 0),
			x1 = math.max(a.X, b.X) + (pc.dir.X == 0 and HALF or 0),
			z0 = math.min(a.Z, b.Z) - (pc.dir.Z == 0 and HALF or 0),
			z1 = math.max(a.Z, b.Z) + (pc.dir.Z == 0 and HALF or 0),
			level = pc.level, sec = pc.sec, t = (pc.t0 + pc.t1) / 2,
		}
		pc.rect = r
		table.insert(rects, r)
	end
	L.pieces, L.rects = pieces, rects
	for i, pc in ipairs(pieces) do
		pc.prev = pieces[i - 1]
	end

	--[[
		LA MESETA DE UN TRAMO (lo que se pisa de verdad: el camino crema y su
		borde de pradera). A lo ancho, siempre `mesa.width`; a lo largo, se
		alarga en las esquinas (no en el borde de una caída: ahí acaba en
		seco). La usan L.mesas y los desvíos. Un tramo puede traer la suya
		hecha (pc.mesaRect: los de los desvíos).
	]]
	local function mesaRectOf(pc)
		if pc.mesaRect then
			return pc.mesaRect
		end
		local M = pc.sec.mesa or {}
		local MW = M.width or 14
		local extra = (MW - (pc.width or WIDTH)) / 2
		local r = pc.rect
		local x0, x1, z0, z1 = r.x0, r.x1, r.z0, r.z1
		local backX = (pc.startKind ~= "edge" and pc.startKind ~= "gapEnd" and pc.startKind ~= "step") and extra or 0
		local frontX = (pc.endKind ~= "edge" and pc.endKind ~= "gapStart" and pc.endKind ~= "step") and extra or 0
		if pc.dir.X ~= 0 then
			z0, z1 = z0 - extra, z1 + extra
			if pc.dir.X > 0 then x0, x1 = x0 - backX, x1 + frontX else x0, x1 = x0 - frontX, x1 + backX end
		else
			x0, x1 = x0 - extra, x1 + extra
			if pc.dir.Z > 0 then z0, z1 = z0 - backX, z1 + frontX else z0, z1 = z0 - frontX, z1 + backX end
		end
		return { x0 = x0, x1 = x1, z0 = z0, z1 = z1, extra = extra }
	end
	L.mesaRectOf = mesaRectOf

	------------------------------------------------------------------
	-- LOS DESVÍOS EN ROMBO (spec.branches, 05/11/2026)
	------------------------------------------------------------------
	--[[
		El dueño quería "caminos secretos o más difíciles opcionales donde
		estarán algunos diamantes, así agarrarlos no es tan sencillo". Ver
		ESTUDIO_CAMINOS.md, §11.

		LA IDEA (el ROMBO): en el zigzag, la línea solo avanza en dos
		direcciones y su velocidad depende del SEGUNDO, no del sitio. Así que
		dos zigzags entre las mismas dos esquinas tardan lo mismo
		(|dx| + |dz|): un desvío que sale de la esquina del toque `fork` y
		vuelve a la del toque `merge` llega en el mismo segundo, con la misma
		dirección, y los toques de después son los mismos. La música no se
		descoloca.

		spec.branches = { {
			fork = 112, merge = 120,   -- dos toques del camino (spec.taps)
			taps = { 114.5, 117.5 },   -- los toques del desvío, entre los dos
			width = 6,                 -- lo que se pisa (la meseta); el
			                           -- camino crema, 1 menos (o pathWidth)
			diamonds = { 116 },        -- golpes del desvío con un diamante
			form, route, mesa,         -- (opcional) como los de una sección
		} }

		Reglas (el kit las comprueba y, si no, dice qué falla):
		  - el desvío CIERRA: llega a la esquina de `merge` en el mismo sitio,
		    con la misma dirección y el mismo lado;
		  - dentro del rombo no hay caídas, saltos, cambios de velocidad ni
		    cambios de rumbo;
		  - el desvío no pisa ni roza el camino (salvo donde sale y entra) y
		    no lo cruza;
		  - no hay coronas ni corazones dentro del rombo (L.verify);
		  - L.verify comprueba el camino Y cada desvío: se completan, el
		    desvío coge sus diamantes, y perdonan ±0,1 s y 8 jugadores.
	]]
	L.branches, L.branchPieces = {}, {}
	local branchRects = {}
	-- Dónde está la línea con estos toques al segundo t (y su estado).
	local function stateWith(taps, t)
		local s = Run.new(world)
		Run.advance(s, t, taps)
		return s
	end
	L.stateWith = stateWith
	local function axisOf(dir)
		return dir.X ~= 0 and "X" or "Z"
	end
	-- Los tramos [u0, u1] de un segmento (de p en dir, largo len) que NO
	-- caen dentro de ninguno de los rectángulos.
	local function outside(p, dir, len, from, to, list)
		local ax = axisOf(dir)
		local cross = ax == "X" and p.Z or p.X
		local sign = ax == "X" and dir.X or dir.Z
		local base = ax == "X" and p.X or p.Z
		local cuts = {}
		for _, r in ipairs(list) do
			local c0, c1 = (ax == "X" and r.z0 or r.x0), (ax == "X" and r.z1 or r.x1)
			if cross > c0 + 1e-6 and cross < c1 - 1e-6 then
				local a0, a1 = (ax == "X" and r.x0 or r.z0), (ax == "X" and r.x1 or r.z1)
				-- a coordenada del segmento: u = (coord - base) * sign
				local u0, u1 = (a0 - base) * sign, (a1 - base) * sign
				if u0 > u1 then
					u0, u1 = u1, u0
				end
				table.insert(cuts, { u0, u1 })
			end
		end
		table.sort(cuts, function(x, y)
			return x[1] < y[1]
		end)
		local out, cur = {}, from
		for _, c in ipairs(cuts) do
			if c[2] > cur then
				if c[1] > cur + 1e-6 then
					table.insert(out, { math.max(cur, from), math.min(c[1], to) })
				end
				cur = math.max(cur, c[2])
			end
		end
		if cur < to - 1e-6 then
			table.insert(out, { cur, to })
		end
		local keep = {}
		for _, o in ipairs(out) do
			if o[2] - o[1] > 1e-3 then
				table.insert(keep, o)
			end
		end
		return keep
	end
	local function rectAlong(p, dir, u0, u1, half)
		local a, b = p + dir * u0, p + dir * u1
		return {
			x0 = math.min(a.X, b.X) - (dir.X == 0 and half or 0), x1 = math.max(a.X, b.X) + (dir.X == 0 and half or 0),
			z0 = math.min(a.Z, b.Z) - (dir.Z == 0 and half or 0), z1 = math.max(a.Z, b.Z) + (dir.Z == 0 and half or 0),
		}
	end
	local mainMesas = {}
	for _, pc in ipairs(pieces) do
		table.insert(mainMesas, mesaRectOf(pc))
	end
	for bi, br in ipairs(spec.branches or {}) do
		local kf = table.find(spec.taps, br.fork)
		local km = table.find(spec.taps, br.merge)
		assert(kf and km and km > kf, "el desvío " .. bi .. ": fork y merge son dos toques del camino, en orden")
		local tf, tm = tapTimes[kf], tapTimes[km]
		local alt = {}
		for k = 1, kf do
			table.insert(alt, tapTimes[k])
		end
		for _, b in ipairs(br.taps or {}) do
			local t = beat(b)
			assert(t > alt[#alt] + 0.05 and t < tm - 0.05, "el desvío " .. bi .. ": sus toques van entre fork y merge, en orden (golpe " .. b .. ")")
			table.insert(alt, t)
		end
		for k = km, #tapTimes do
			table.insert(alt, tapTimes[k])
		end
		-- nada que cambie el tiempo o la altura dentro del rombo
		for _, fb in ipairs(FALLS) do
			assert(not (beat(fb) > tf - P and beat(fb) < tm + P), "el desvío " .. bi .. ": no puede haber caídas dentro (golpe " .. fb .. ")")
		end
		for _, j in ipairs(L.jumps) do
			assert(not (j.t1 > tf - 0.2 and j.t0 < tm + 0.2), "el desvío " .. bi .. ": no puede haber saltos dentro (golpe " .. j.b .. ")")
		end
		for _, tmx in ipairs(TIMES) do
			assert(not (tmx.t > tf - 0.05 and tmx.t < tm + 0.05), string.format("el desvío %d: no puede haber cambios de velocidad dentro (segundo %.1f)", bi, tmx.t))
		end
		for _, u in ipairs(L.uturns) do
			assert(not (u.t >= tf - 0.05 and u.t <= tm + 0.05), "el desvío " .. bi .. ": no puede haber cambios de rumbo dentro (golpe " .. u.b .. ")")
		end
		-- ¿cierra? (justo antes del toque de merge, los dos en el mismo sitio)
		local sa = stateWith(tapTimes, tm - Run.STEP * 2)
		local sb = stateWith(alt, tm - Run.STEP * 2)
		local miss = sb.pos - sa.pos
		-- (margen: unos pasos del juez. Los toques entran en el paso de 1/120 s
		-- siguiente, y si el golpe no cae justo en un paso, cada ruta redondea
		-- distinto: con 113,35 BPM, 0,24 studs. Eso no se ve ni se juega.)
		local tol = sa.speed * Run.STEP * 3 + 0.05
		assert(miss.Magnitude < tol and (sa.dir - sb.dir).Magnitude < 1e-3 and sa.side == sb.side, string.format(
			"el desvío %d NO CIERRA: llega a la esquina de merge (golpe %s) desviado %.2f studs en X y %.2f en Z, mirando a %s (el camino, a %s). "
				.. "Tiene que pasar el mismo tiempo en cada eje que el camino entre fork y merge (y los mismos toques pares/impares)",
			bi, tostring(br.merge), miss.X, miss.Z, tostring(sb.dir), tostring(sa.dir)))
		-- su trazo: de la esquina de fork a la de merge
		local full = stateWith(alt, tm + Run.STEP * 2)
		local corners = { { pos = sa.pos, t = tf } }
		for _, p in ipairs(full.path) do
			if p.kind == "turn" and math.abs(p.t - tf) < Run.STEP * 3 then
				corners[1] = { pos = p.pos, t = p.t }
			end
		end
		for _, p in ipairs(full.path) do
			if p.kind == "turn" and p.t > tf + Run.STEP * 3 and p.t < tm - Run.STEP * 3 then
				table.insert(corners, { pos = p.pos, t = p.t })
			end
		end
		local lastM = nil
		for _, p in ipairs(full.path) do
			if p.kind == "turn" and math.abs(p.t - tm) < Run.STEP * 3 then
				lastM = p
			end
		end
		assert(lastM, "el desvío " .. bi .. ": no encuentro la esquina de merge")
		table.insert(corners, { pos = lastM.pos, t = lastM.t })
		local level = levelAt(tf)
		local base = sectionAt(tf)
		local mesa = table.clone(base.mesa or {})
		for k, v in pairs(br.mesa or {}) do
			mesa[k] = v
		end
		mesa.width = br.width or 8
		local pw = br.pathWidth or math.min(WIDTH, mesa.width - 1)
		local phw = pw / 2
		local extra = (mesa.width - pw) / 2
		local sec = setmetatable({ route = br.route or base.route, mesa = mesa, form = br.form or base.form, crumble = false }, { __index = base })
		local made = {}
		local n = #corners - 1
		for i = 1, n do
			local P0, P1 = corners[i].pos, corners[i + 1].pos
			local seg = P1 - P0
			local len = seg.Magnitude
			if len < 1e-3 then
				continue
			end
			local dir = math.abs(seg.X) >= math.abs(seg.Z) and V(math.sign(seg.X), 0, 0) or V(0, 0, math.sign(seg.Z)) -- (derecha en su eje)
			local turnStart, turnEnd = i > 1, i < n
			-- lo que pisaría (crema y meseta) si no hubiera camino
			local c0, c1 = turnStart and phw or 0, turnEnd and (len + phw) or len
			local m0, m1 = turnStart and (phw - extra) or 0, turnEnd and (len + phw + extra) or len
			local cream = outside(P0, dir, len, c0, c1, rects)
			local ground = outside(P0, dir, len, m0, m1, mainMesas)
			assert(#cream <= 1 and #ground <= 1, "el desvío " .. bi .. " CRUZA el camino (tramo " .. i .. ")")
			if #ground == 0 then
				continue -- este tramo va entero por el camino
			end
			local g = ground[1]
			local c = cream[1] or g
			local pc = {
				a = P0, b = P1, dir = dir, t0 = corners[i].t, t1 = corners[i + 1].t, level = level, sec = sec,
				width = pw, branch = br, branchIndex = bi,
				startKind = (c[1] > c0 + 1e-3 or not turnStart) and "join" or "turn",
				endKind = (c[2] < c1 - 1e-3 or not turnEnd) and "join" or "turn",
			}
			pc.ra, pc.rb = P0 + dir * c[1], P0 + dir * c[2]
			pc.back, pc.front = -c[1], c[2] - len
			local cr = rectAlong(P0, dir, c[1], c[2], phw)
			cr.level, cr.sec, cr.t = level, sec, (pc.t0 + pc.t1) / 2
			pc.rect = cr
			local mr = rectAlong(P0, dir, g[1], g[2], mesa.width / 2)
			mr.extra = extra
			pc.mesaRect = mr
			table.insert(made, pc)
		end
		for i, pc in ipairs(made) do
			pc.prev = made[i - 1]
			pc.next = made[i + 1]
			table.insert(L.branchPieces, pc)
			-- no pisa ni roza el camino (salvo tocarlo donde sale y entra)
			local m = pc.mesaRect
			for _, r in ipairs(mainMesas) do
				local ox = math.min(m.x1, r.x1) - math.max(m.x0, r.x0)
				local oz = math.min(m.z1, r.z1) - math.max(m.z0, r.z0)
				assert(not (ox > 0.01 and oz > 0.01), string.format("el desvío %d PISA el camino cerca de (%.0f, %.0f)", bi, (m.x0 + m.x1) / 2, (m.z0 + m.z1) / 2))
				if ox < -0.01 or oz < -0.01 then
					local gap = math.sqrt(math.max(-ox, 0) ^ 2 + math.max(-oz, 0) ^ 2)
					assert(gap >= 3, string.format("el desvío %d pasa PEGADO al camino (a %.1f studs) cerca de (%.0f, %.0f)", bi, gap, (m.x0 + m.x1) / 2, (m.z0 + m.z1) / 2))
				end
			end
			local r = table.clone(m)
			r.level, r.sec, r.t = level, sec, (pc.t0 + pc.t1) / 2
			table.insert(branchRects, r)
		end
		local entry = { spec = br, alt = alt, tf = tf, tm = tm, pieces = made, diamonds = {} }
		table.insert(L.branches, entry)
		print(string.format("  desvío %d: del golpe %s al %s, %d toques (el camino, %d), %d tramos propios, ancho %s",
			bi, tostring(br.fork), tostring(br.merge), #(br.taps or {}), km - kf - 1, #made, tostring(mesa.width)))
	end

	-- ¿Hay camino aquí? (cubos de 48 studs)
	local BUCKET = 48
	local buckets = {}
	local function bkey(i, j)
		return i * 100000 + j
	end
	L.bkey = bkey
	-- (los desvíos también son camino: lo de alrededor los respeta)
	local bucketRects = table.clone(rects)
	for _, r in ipairs(branchRects) do
		table.insert(bucketRects, r)
	end
	for _, r in ipairs(bucketRects) do
		for i = math.floor((r.x0 - 12) / BUCKET), math.floor((r.x1 + 12) / BUCKET) do
			for j = math.floor((r.z0 - 12) / BUCKET), math.floor((r.z1 + 12) / BUCKET) do
				local k = bkey(i, j)
				buckets[k] = buckets[k] or {}
				table.insert(buckets[k], r)
			end
		end
	end
	function L.clearOfRoad(x, z, margin)
		local list = buckets[bkey(math.floor(x / BUCKET), math.floor(z / BUCKET))]
		if not list then
			return true
		end
		for _, r in ipairs(list) do
			if x > r.x0 - margin and x < r.x1 + margin and z > r.z0 - margin and z < r.z1 + margin then
				return false
			end
		end
		return true
	end
	-- El borde real del camino junto a un punto, saliendo de lado (sgn ±1),
	-- y `extra` studs más allá.
	function L.besideRoad(pos, sgn, extra, margin)
		local side = L.sideNear(pos)
		for d = 4, 60, 0.5 do
			local p = pos + side * (sgn * d)
			if L.clearOfRoad(p.X, p.Z, margin or 1.2) then
				return pos + side * (sgn * (d + (extra or 0))), d
			end
		end
		return nil
	end
	-- La losa más cercana a un punto: a qué distancia de su borde y cuál.
	function L.nearestRoad(x, z)
		local bi, bj = math.floor(x / BUCKET), math.floor(z / BUCKET)
		local best, bestR = math.huge, nil
		for i = bi - 2, bi + 2 do
			for j = bj - 2, bj + 2 do
				local list = buckets[bkey(i, j)]
				if list then
					for _, r in ipairs(list) do
						local dx = math.max(r.x0 - x, 0, x - r.x1)
						local dz = math.max(r.z0 - z, 0, z - r.z1)
						local d = dx * dx + dz * dz
						if d < best then
							best, bestR = d, r
						end
					end
				end
			end
		end
		return math.sqrt(best), bestR
	end
	-- El lado del rumbo junto a un punto (el del tramo más cercano).
	function L.sideNear(p)
		if #heads == 0 then
			return DN
		end
		local _, r = L.nearestRoad(p.X, p.Z)
		return L.sideAt(r and r.t or 0)
	end
	function L.headNear(p)
		if #heads == 0 then
			return diag
		end
		local _, r = L.nearestRoad(p.X, p.Z)
		return L.headAt(r and r.t or 0)
	end
	--[[
		¿Lejos de TODO el camino? (para lo grande: picos, mesetas lejanas;
		con cambios de rumbo, lo que va al lado de un tramo puede caer
		encima de otro). Mira a `d` studs a la redonda.
	]]
	function L.farFromRoad(p, d)
		local reach = math.ceil(d / BUCKET) + 1
		local bi, bj = math.floor(p.X / BUCKET), math.floor(p.Z / BUCKET)
		for i = bi - reach, bi + reach do
			for j = bj - reach, bj + reach do
				for _, r in ipairs(buckets[bkey(i, j)] or {}) do
					local dx = math.max(r.x0 - p.X, 0, p.X - r.x1)
					local dz = math.max(r.z0 - p.Z, 0, p.Z - r.z1)
					if dx * dx + dz * dz < d * d then
						return false
					end
				end
			end
		end
		return true
	end
	-- El camino no se cruza consigo mismo (con cambios de rumbo podría):
	-- dos tramos a más de 4 segundos el uno del otro quedan a más de 24 studs.
	if #heads > 0 then
		for i = 1, #rects do
			local a = rects[i]
			for j = i + 1, #rects do
				local b = rects[j]
				if b.t - a.t < 4 then
					continue
				end
				local dx = math.max(a.x0 - b.x1, 0, b.x0 - a.x1)
				local dz = math.max(a.z0 - b.z1, 0, b.z0 - a.z1)
				assert(dx * dx + dz * dz > 24 * 24, string.format("el camino pasa cerca de sí mismo (segundos %.1f y %.1f)", a.t, b.t))
			end
		end
	end

	------------------------------------------------------------------
	-- Las piezas, el azar y lo que ya ocupa sitio
	------------------------------------------------------------------
	local objects = {}
	L.objects = objects
	local function pack(t)
		return {
			t = "part", shape = t.shape or "Block",
			p = { r3(t.p.X), r3(t.p.Y), r3(t.p.Z) }, r = t.r or { 0, 0, 0 },
			s = { r3(t.s.X), r3(t.s.Y), r3(t.s.Z) },
			c = t.c, m = t.m or "SmoothPlastic", tr = t.tr or 0, n = t.n, a = t.a,
		}
	end
	function L.part(t)
		local obj = pack(t)
		table.insert(objects, obj)
		return obj
	end
	function L.model(name, a, parts)
		local list = {}
		for _, t in ipairs(parts) do
			local obj = pack(t)
			obj.a = nil
			table.insert(list, obj)
		end
		table.insert(objects, { t = "model", n = name, a = a, parts = list })
	end
	--[[
		MODELOS DE VERDAD (11/11/2026). El dueño: "seguimos teniendo un nivel 0
		innovador, aburrido". Las cajas no dan para un faro, un barco o un
		camello: ahora los niveles llevan MODELOS (mallas hechas con el
		generador de Studio), guardados en ReplicatedStorage.Prefabs y
		apuntados en tools/levels/modelos/modelos.json (nombre, tamaño, ids).
		L.prefab("barco", pos, { yaw = 30, scale = 1.5, a = { Anim = ... } })
		pone uno con el PIE en pos (el pivote de un prefab es el centro de su
		base). Es decorado: el juez no lo ve (si hace falta que mate o se
		pise, una caja invisible con Solid / Floor al lado).
	]]
	function L.prefab(name, p, opts)
		opts = opts or {}
		local obj = {
			t = "prefab", name = name,
			p = { r3(p.X), r3(p.Y), r3(p.Z) },
			r = opts.r or { 0, opts.yaw or 0, 0 },
			sc = opts.scale, a = opts.a,
		}
		table.insert(objects, obj)
		L.count("modelos")
		return obj
	end
	local seed = spec.seed or 1
	function L.rnd()
		seed = (seed * 1103515245 + 12345) % 2147483648
		return seed / 2147483648
	end
	function L.pick(list)
		return list[1 + math.floor(L.rnd() * #list)]
	end
	L.counts = {}
	function L.count(name, n)
		L.counts[name] = (L.counts[name] or 0) + (n or 1)
	end
	local placed = {}
	local PB = 16
	function L.farEnough(p, gap)
		local bi, bj = math.floor(p.X / PB), math.floor(p.Z / PB)
		for i = bi - 2, bi + 2 do
			for j = bj - 2, bj + 2 do
				for _, q in ipairs(placed[bkey(i, j)] or {}) do
					local dx, dz = p.X - q[1], p.Z - q[2]
					local need = gap + q[3]
					if dx * dx + dz * dz < need * need then
						return false
					end
				end
			end
		end
		return true
	end
	function L.take(p, r)
		local k = bkey(math.floor(p.X / PB), math.floor(p.Z / PB))
		placed[k] = placed[k] or {}
		table.insert(placed[k], { p.X, p.Z, r })
	end

	------------------------------------------------------------------
	-- La cámara (se decide ANTES del decorado: nada se pone delante)
	------------------------------------------------------------------
	--[[
		CAM: { { b, fov, offset = {x,y,z}, blend, shake?, roll? }, ... }.
		Lo aprendido: alta y empinada (offset ~ -20, 27, -20; fov ~60), como
		el original: se ven las terrazas de abajo y lo que viene.
	]]
	local sight = {}
	L.CAM = {}
	function L.camOffsetAt(t)
		local first = L.CAM[1]
		local value = first and V(first.offset[1], first.offset[2], first.offset[3]) or V(-20, 27, -20)
		for _, k in ipairs(L.CAM) do
			local at0, target = beat(k.b), V(k.offset[1], k.offset[2], k.offset[3])
			if t >= at0 + k.blend then
				value = target
			elseif t >= at0 then
				value = value:Lerp(target, (t - at0) / k.blend)
			end
		end
		return value
	end
	--[[
		EL ENCUADRE DEL ORIGINAL (06/11/2026, 2ª vuelta). El dueño: "aún se
		puede ver demasiado de lo que va a pasar y quita gracia". Mirando los
		fotogramas del archivo (The Spring, The Autumn, The Mountains): la
		CABEZA de la línea va en el centro de la pantalla o un poco arriba; la
		estela llena la mitad de abajo y lo que viene, solo la de arriba, y se
		pierde pronto en la bruma o tras las cosas. Aquí: la cámara mira a la
		cabeza (lookAhead 4, antes 21 y 18) y cada clave del cuaderno se
		recoloca (L.frameKey) para que el borde de arriba de la pantalla toque
		el suelo a L.SEE_AHEAD studs por delante de la línea (75: unos 2,5 s).
		Se conserva la dirección y lo lejos que la puso el cuaderno (entre 18 y
		30 studs de lado), y su fov (hasta 64).
	]]
	L.LOOK_AHEAD = 4
	L.SEE_AHEAD = spec.seeAhead or 75
	function L.frameKey(k)
		local o = k.offset
		local fov = math.min(k.fov or 60, 64)
		k.fov = fov
		local hx, hz = o[1], o[3]
		local h = math.max(math.sqrt(hx * hx + hz * hz), 1e-3)
		local hc = math.clamp(h, 18, 30)
		local sx, sz = hx * hc / h, hz * hc / h
		local function ahead(y)
			local pitch = math.atan(y / (hc + L.LOOK_AHEAD))
			local top = pitch - math.rad(fov / 2)
			if top <= 0.01 then
				return 1e9
			end
			return y / math.tan(top) - hc
		end
		local lo, hi = 8, 120
		for _ = 1, 50 do
			local mid = (lo + hi) / 2
			if ahead(mid) > L.SEE_AHEAD then
				lo = mid
			else
				hi = mid
			end
		end
		k.offset = { r3(sx), r3(hi), r3(sz) }
	end
	function L.steep(o) -- (lo de antes; se queda por si un cuaderno lo usa)
		local k = { offset = o, fov = 60 }
		L.frameKey(k)
		return k.offset
	end
	function L.camera(CAM)
		for _, k in ipairs(CAM) do
			-- (k.raw: esta clave va tal cual; la cámara es parte del nivel y
			-- cada escena la quiere distinta: cerca, lejos, baja, cenital)
			if not k.raw then
				L.frameKey(k)
			end
		end
		L.CAM = CAM
		local s = Run.new(world)
		local t = 0
		while t < beat(END_BEAT) do
			Run.advance(s, t, tapTimes)
			local off = L.camOffsetAt(t)
			if #heads > 0 then
				-- la cámara gira con el rumbo (lo mismo que GameCamera.turnLike)
				local look = (s.dir + Run.rotate(s.dir, s.side)).Unit
				local a = math.atan2(look.X, look.Z) - math.atan2(diag.X, diag.Z)
				local c, sn = math.cos(a), math.sin(a)
				off = V(off.X * c + off.Z * sn, off.Y, off.Z * c - off.X * sn)
			end
			local cam = s.pos + off
			table.insert(sight, { cam.X, cam.Z, s.pos.X - cam.X, s.pos.Z - cam.Z })
			t += 0.4
		end
	end
	-- ¿Se puede poner algo de radio r en p sin tapar la vista de la cámara?
	function L.viewClear(p, r)
		local px, pz = p.X, p.Z
		local lim = (r + 4) * (r + 4)
		for _, s in ipairs(sight) do
			local ax, az = s[1], s[2]
			if math.abs(px - ax) < 80 and math.abs(pz - az) < 80 then
				local dx, dz = s[3], s[4]
				local k = math.clamp(((px - ax) * dx + (pz - az) * dz) / math.max(dx * dx + dz * dz, 1e-6), -0.15, 1)
				local qx, qz = ax + dx * k - px, az + dz * k - pz
				if qx * qx + qz * qz < lim then
					return false
				end
			end
		end
		return true
	end

	------------------------------------------------------------------
	-- EL CAMINO: tramos que se forman delante de la línea
	------------------------------------------------------------------
	-- t (opcional): el segundo de esa pieza, para el lado del rumbo.
	function L.formOf(sec, sideSign, t)
		local f = Kit.FORMS[sec.form or "rise"] or Kit.FORMS.rise
		return f(t and L.sideAt(t) or DN, sideSign)
	end
	--[[
		Cada sección dice cómo es su camino (sec.route):
		  { style = "terrain", cap, body, bodyMat }  una franja más del
		      terreno: césped arriba (se pisa) y tierra a los lados (sólida).
		      Lo que dibuja el camino es la ESTELA de la línea, como en el
		      original. Es lo de por defecto.
		  { style = "planks", tile = {c1, c2}, mat, thick }  tablas finas
		      (un muelle, un puente): solo se pisan.
	]]
	L.tileCount = 0
	--[[
		LOS ESTILOS NUEVOS DEL CAMINO (05/11/2026, del estudio de caminos:
		ESTUDIO_CAMINOS.md §3). Todos siguen la regla de oro: LO QUE SE PISA
		(Floor) son cajas alineadas sin girar, y lo que se ve es IGUAL O MÁS
		PEQUEÑO; lo que mata (Solid) es igual o más grande que lo que se ve.
		Lo de los bordes (traviesas, pianos, barandillas, muros) va solo en
		el TRAMO RECTO: en la esquina, una placa (si no, se cruzan y
		parpadean).
		  "rails"    vías: el camino + traviesas a cada medio golpe (el ritmo
		             se ve) y dos raíles. rs.color, rs.sleeper, rs.rail.
		  "racing"   pista: el camino (asfalto, rs.color) + pianos de colores
		             alternos en los dos bordes. rs.curb = { c1, c2 }.
		  "stones"   losas sueltas SOBRE EL VACÍO (sin meseta): se pisa una
		             franja invisible continua; las losas (rs.tile = {c1, c2},
		             rs.pitch, rs.gap) y sus raíces son el dibujo.
		  "walkway"  pasarela de tablas sobre el vacío con barandillas y una
		             TORRE en cada esquina (rs.tower = color, rs.towerDepth).
		  "trench"   SURCO: el camino entre dos muros (Solid); el del lado de
		             la cámara más bajo. Pide meseta de ancho >= WIDTH + 2·muro.
		             rs.wall (grosor 2), rs.wallHeight (2,6), rs.lowWall (1,2),
		             rs.wallColor.
		  "keys"     TECLAS de piano sobre el vacío: blancas que se hunden al
		             pasar la línea (y se quedan: un rastro de teclas), negras
		             al lado lejano, sobre su lecho oscuro.
		  "none"     nada: lo que se pisa es la meseta (con mesa.style =
		             "pillars", la espina de pilares).
	]]
	local VOID_STYLES = { stones = true, walkway = true, keys = true }
	L.VOID_STYLES = VOID_STYLES
	local function allPieces()
		local list = table.clone(pieces)
		for _, pc in ipairs(L.branchPieces) do
			table.insert(list, pc)
		end
		return list
	end
	L.allPieces = allPieces
	local function sizeOn(dir, along, h, across)
		return dir.X ~= 0 and V(along, h, across) or V(across, h, along)
	end
	-- Un trozo de pieza: de u0 a u1 a lo largo (desde pc.a), a `off` de lado.
	local function onPiece(pc, u0, u1, off, across, y0, y1)
		local nrm = V(-pc.dir.Z, 0, pc.dir.X)
		local c = pc.a + pc.dir * ((u0 + u1) / 2) + nrm * off
		return V(c.X, (y0 + y1) / 2, c.Z), sizeOn(pc.dir, u1 - u0, y1 - y0, across)
	end
	-- El segundo en que la línea pasa por u (a lo largo desde pc.a).
	local function timeOn(pc, u)
		local len = (pc.b - pc.a).Magnitude
		if len < 1e-3 then
			return pc.t0
		end
		return pc.t0 + (pc.t1 - pc.t0) * (u / len)
	end
	-- Trozos de hasta `maxLen` entre u0 y u1.
	local function chunks(u0, u1, maxLen)
		local out = {}
		local len = u1 - u0
		if len <= 1e-3 then
			return out
		end
		local n = math.max(1, math.floor(len / maxLen + 0.5))
		for k = 0, n - 1 do
			table.insert(out, { u0 + len * k / n, u0 + len * (k + 1) / n, k })
		end
		return out
	end
	local function shade3(c, k)
		return { math.clamp(math.floor(c[1] * k + 0.5), 0, 255), math.clamp(math.floor(c[2] * k + 0.5), 0, 255), math.clamp(math.floor(c[3] * k + 0.5), 0, 255) }
	end
	local STYLES = {}
	-- lo común: dónde empieza y acaba el tramo recto, y la forma de llegar
	local function spanOf(pc, cornerHalf)
		local hw = (pc.width or WIDTH) / 2
		local len = (pc.b - pc.a).Magnitude
		local ua = (pc.ra - pc.a):Dot(pc.dir)
		local ub = (pc.rb - pc.a):Dot(pc.dir)
		local ch = cornerHalf or hw
		local s0 = (pc.startKind == "turn") and math.max(ua, ch) or ua
		local s1 = (pc.endKind == "turn") and (len - ch) or ub
		return { hw = hw, len = len, ua = ua, ub = ub, s0 = s0, s1 = s1, corner = pc.endKind == "turn" }
	end
	local function animFor(pc, k)
		if pc.sec.crumble then
			return { Anim = "drop", At = r3(pc.t1 + 0.45), Duration = 1.4, Easing = "in" }
		end
		return L.formOf(pc.sec, (k % 2 == 0) and 1 or -1, pc.t0)
	end
	local function withAnim(a, extra)
		local out = table.clone(a or {})
		for key, v in pairs(extra or {}) do
			out[key] = v
		end
		return out
	end
	-- el camino crema (lo que se pisa) de ua a ub, en trozos de 8
	local function creamTiles(pc, color, tr, mat)
		local sp = spanOf(pc)
		for _, ch in ipairs(chunks(sp.ua, sp.ub, 8)) do
			local p, s = onPiece(pc, ch[1], ch[2], 0, sp.hw * 2, pc.level - 0.6, pc.level)
			L.part({ n = tr and "Pisada" or "Camino", p = p, s = s, c = color or { 253, 242, 224 }, m = mat or "SmoothPlastic", tr = tr,
				a = tr and { Floor = true } or withAnim(animFor(pc, ch[3]), { Floor = true }) })
			L.tileCount += 1
		end
		return sp
	end
	-- la placa de la esquina (al final del tramo, si gira)
	local function cornerPlate(pc, sp, color, h, inset, y)
		if not sp.corner then
			return
		end
		local size = sp.hw * 2 - (inset or 0.8)
		local p, s = onPiece(pc, sp.len - size / 2, sp.len + size / 2, 0, size, (y or pc.level), (y or pc.level) + (h or 0.1))
		L.part({ n = "Placa", p = p, s = s, c = color, a = animFor(pc, 0) })
	end
	function STYLES.rails(pc, rs)
		local sp = creamTiles(pc, rs.color or { 214, 200, 180 })
		local MW = ((pc.sec.mesa or {}).width) or 14
		local sleeperW = math.min(sp.hw * 2 + 1.4, MW)
		local half = P / 2
		for _, ch in ipairs(chunks(sp.s0, sp.s1, 8)) do
			local a = animFor(pc, ch[3])
			-- traviesas: donde la línea pasa en cada medio golpe (metrónomo)
			local tA, tB = timeOn(pc, ch[1]), timeOn(pc, ch[2])
			local hb = math.ceil((tA - OFFSET) / half)
			while OFFSET + hb * half < tB do
				local tt = OFFSET + hb * half
				local u = ch[1] + (ch[2] - ch[1]) * (tt - tA) / math.max(tB - tA, 1e-6)
				if u > ch[1] + 0.75 and u < ch[2] - 0.75 then
					local p, s = onPiece(pc, u - 0.75, u + 0.75, 0, sleeperW, pc.level, pc.level + 0.25)
					L.part({ n = "Traviesa", p = p, s = s, c = rs.sleeper or { 132, 94, 72 }, a = table.clone(a) })
				end
				hb += 1
			end
			for _, sgn in ipairs({ -1, 1 }) do
				local p, s = onPiece(pc, ch[1], ch[2], sgn * (sp.hw - 1.6), 0.35, pc.level + 0.25, pc.level + 0.55)
				L.part({ n = "Rail", p = p, s = s, c = rs.rail or { 176, 180, 192 }, a = table.clone(a) })
			end
		end
		cornerPlate(pc, sp, rs.plate or { 196, 182, 164 }, 0.1)
	end
	function STYLES.racing(pc, rs)
		local sp = creamTiles(pc, rs.color or { 128, 130, 142 })
		local curb = rs.curb or { { 246, 244, 240 }, { 226, 96, 88 } }
		for _, ch in ipairs(chunks(sp.s0, sp.s1, 8)) do
			local a = animFor(pc, ch[3])
			for _, c2 in ipairs(chunks(ch[1], ch[2], 2)) do
				for _, sgn in ipairs({ -1, 1 }) do
					local p, s = onPiece(pc, c2[1], c2[2], sgn * (sp.hw - 0.45), 0.9, pc.level, pc.level + 0.08)
					L.part({ n = "Piano", p = p, s = s, c = curb[(c2[3] % 2) + 1], a = table.clone(a) })
				end
			end
		end
		-- en la esquina, los dos bordes de fuera (el de enfrente y el lateral)
		if sp.corner and pc.next then
			local hw = sp.hw
			local a = animFor(pc, 0)
			local nrm = V(-pc.dir.Z, 0, pc.dir.X)
			local toNext = pc.next.dir:Dot(nrm) > 0 and 1 or -1
			for _, c2 in ipairs(chunks(-hw, hw, 2)) do
				local p, s = onPiece(pc, sp.len + hw - 0.9, sp.len + hw, (c2[1] + c2[2]) / 2, c2[2] - c2[1], pc.level, pc.level + 0.08)
				L.part({ n = "Piano", p = p, s = s, c = curb[(c2[3] % 2) + 1], a = table.clone(a) })
			end
			for _, c2 in ipairs(chunks(sp.len - hw, sp.len + hw - 0.9, 2)) do
				local p, s = onPiece(pc, c2[1], c2[2], -toNext * (hw - 0.45), 0.9, pc.level, pc.level + 0.08)
				L.part({ n = "Piano", p = p, s = s, c = curb[((c2[3] + 1) % 2) + 1], a = table.clone(a) })
			end
		end
	end
	function STYLES.stones(pc, rs)
		-- lo que se pisa: una franja invisible continua (sin polvo en cada rendija)
		local sp = creamTiles(pc, nil, 1)
		local tile = rs.tile or { { 236, 226, 208 }, { 222, 210, 190 } }
		local root = rs.root or shade3(tile[2], 0.78)
		local pitch = rs.pitch or (SPB / 2)
		local gap = rs.gap or 1.0
		local across = sp.hw * 2 - 0.6
		local function slab(u0, u1, k, w)
			local a = animFor(pc, k)
			local p, s = onPiece(pc, u0, u1, 0, w, pc.level - 1, pc.level)
			L.part({ n = "Losa", p = p, s = s, c = tile[(k % 2) + 1], a = a })
			local l = (u1 - u0) * 0.7
			local m = (u0 + u1) / 2
			local p2, s2 = onPiece(pc, m - l / 2, m + l / 2, 0, w * 0.7, pc.level - 3.6, pc.level - 1)
			L.part({ n = "Raiz", p = p2, s = s2, c = root, a = table.clone(a) })
			L.count("losas")
		end
		for _, ch in ipairs(chunks(sp.s0, sp.s1, pitch)) do
			if ch[2] - ch[1] - gap > 1 then
				slab(ch[1] + gap / 2, ch[2] - gap / 2, ch[3], across)
			end
		end
		if sp.corner then
			slab(sp.len - across / 2, sp.len + across / 2, 1, across)
		end
	end
	function STYLES.walkway(pc, rs)
		local towerHalf = (pc.width or WIDTH) / 2 + (rs.towerExtra or 1.5)
		local sp = spanOf(pc, towerHalf)
		if pc.startKind == "start" then
			sp.s0 = towerHalf -- empieza en su torre
		elseif pc.startKind == "turn" and not (pc.prev and (pc.prev.sec.route or {}).style == "walkway") then
			sp.s0 = sp.ua -- (sin torre detrás: las tablas llegan hasta la esquina de antes)
		end
		local tile = rs.tile or { { 222, 168, 112 }, { 210, 156, 102 } }
		for _, ch in ipairs(chunks(sp.s0, sp.s1, 8)) do
			local a = animFor(pc, ch[3])
			local p, s = onPiece(pc, ch[1], ch[2], 0, sp.hw * 2, pc.level - 0.8, pc.level)
			L.part({ n = "Tabla", p = p, s = s, c = tile[(ch[3] % 2) + 1], m = rs.mat or "WoodPlanks", a = withAnim(a, { Floor = true }) })
			L.tileCount += 1
			for _, sgn in ipairs({ -1, 1 }) do
				local pr, srr = onPiece(pc, ch[1], ch[2], sgn * (sp.hw + 0.25), 0.25, pc.level + 1.3, pc.level + 1.55)
				L.part({ n = "Baranda", p = pr, s = srr, c = rs.rail or { 176, 120, 82 }, a = table.clone(a) })
				local postAt = ch[1] + 0.3
				while postAt < ch[2] - 0.2 do
					local pp, sps = onPiece(pc, postAt - 0.18, postAt + 0.18, sgn * (sp.hw + 0.25), 0.36, pc.level - 0.8, pc.level + 1.3)
					L.part({ n = "Poste", p = pp, s = sps, c = rs.rail or { 176, 120, 82 }, a = table.clone(a) })
					postAt += 4
				end
			end
		end
		-- la torre de la esquina (y la del principio si el tramo empieza solo)
		local function tower(u)
			local a = { Anim = "slide", From = { 0, -16, 0 }, Area = 66, Spread = 26, Easing = "out" }
			-- (0,1 más baja que las tablas: lo que sigue a la torre no parpadea con ella)
			local top = pc.level - 0.1
			local p, s = onPiece(pc, u - towerHalf, u + towerHalf, 0, towerHalf * 2, top - 1.8, top)
			L.part({ n = "Torre", p = p, s = s, c = rs.towerCap or { 214, 204, 190 }, a = withAnim(a, { Floor = true }) })
			local p2, s2 = onPiece(pc, u - towerHalf, u + towerHalf, 0, towerHalf * 2, top - (rs.towerDepth or 60), top - 1.8)
			L.part({ n = "TorreCuerpo", p = p2, s = s2, c = rs.tower or { 168, 150, 140 }, a = withAnim(a, { Solid = true }) })
			L.count("torres")
		end
		if sp.corner then
			tower(sp.len)
		end
		if pc.startKind == "start" then
			tower(0)
		end
	end
	function STYLES.trench(pc, rs)
		local sp = creamTiles(pc, rs.color)
		local W = rs.wall or 2
		local MW = ((pc.sec.mesa or {}).width) or 14
		assert(MW >= sp.hw * 2 + 2 * W - 1e-3, string.format("el surco necesita una meseta de ancho %.0f o más (tiene %.0f)", sp.hw * 2 + 2 * W, MW))
		local nrm = V(-pc.dir.Z, 0, pc.dir.X)
		local head = L.headAt((pc.t0 + pc.t1) / 2)
		local hw = sp.hw
		local function wallH(n)
			return n:Dot(head) < 0 and (rs.lowWall or 1.2) or (rs.wallHeight or 2.6)
		end
		local color = rs.wallColor or shade3(((pc.sec.mesa or {}).body) or { 180, 150, 130 }, 1)
		local function wall(u0, u1, off, across, h, k)
			for _, ch in ipairs(chunks(u0, u1, 8)) do
				local p, s = onPiece(pc, ch[1], ch[2], off, across, pc.level - 0.3, pc.level + h)
				L.part({ n = "Muro", p = p, s = s, c = color, a = withAnim(animFor(pc, k + ch[3]), { Solid = true }) })
			end
		end
		for _, sgn in ipairs({ -1, 1 }) do
			local n = nrm * sgn
			local u0, u1 = sp.ua, sp.ub
			local prevTrench = pc.prev and ((pc.prev.sec.route or {}).style == "trench")
			if pc.startKind == "turn" and prevTrench and n:Dot(-pc.prev.dir) > 0.5 then
				u0 = hw + W -- el rincón de dentro ya lo tiene el muro del tramo de antes
			elseif pc.startKind == "turn" then
				u0 = hw
			end
			if sp.corner and pc.next then
				u1 = n:Dot(pc.next.dir) > 0.5 and (sp.len - hw) or (sp.len + hw)
			end
			wall(u0, u1, sgn * (hw + W / 2), W, wallH(n), sgn > 0 and 0 or 1)
		end
		-- el muro de enfrente en la esquina (lo que sigue recto)
		if sp.corner and pc.next then
			local toNext = pc.next.dir:Dot(nrm) > 0 and 1 or -1
			local lo, hi = -(hw + W), hw -- a lo ancho, en coordenadas de "hacia el siguiente"
			local off = toNext * (lo + hi) / 2
			wall(sp.len + hw, sp.len + hw + W, off, hi - lo, wallH(pc.dir), 0)
		end
	end
	function STYLES.keys(pc, rs)
		local sp = creamTiles(pc, nil, 1)
		local nrm = V(-pc.dir.Z, 0, pc.dir.X)
		local head = L.headAt((pc.t0 + pc.t1) / 2)
		local far = nrm:Dot(head) > 0 and 1 or -1
		local hw = sp.hw
		local pitch = rs.key or 2.6
		local white = rs.white or { 246, 242, 232 }
		local black = rs.black or { 58, 54, 70 }
		local bed = rs.bed or { 84, 76, 96 }
		local i = 0
		for _, ch in ipairs(chunks(sp.s0, sp.s1, pitch)) do
			local u0, u1 = ch[1] + 0.14, ch[2] - 0.14
			local p, s = onPiece(pc, u0, u1, 0, hw * 2, pc.level - 1, pc.level)
			-- se hunde cuando pasa la línea, y se queda hundida (el rastro)
			L.part({ n = "Tecla", p = p, s = s, c = white,
				a = { Anim = "move", Move = { 0, -0.3, 0 }, At = r3(timeOn(pc, (u0 + u1) / 2) + 0.02), Duration = 0.12, Easing = "out" } })
			-- las negras: entre blancas, menos tras la 3ª y la 7ª de cada 7
			if (i % 7) ~= 2 and (i % 7) ~= 6 and ch[2] < sp.s1 - 0.5 then
				local pb, sb = onPiece(pc, ch[2] - pitch * 0.28, ch[2] + pitch * 0.28, far * (hw + 1.2), 2.4, pc.level - 0.9, pc.level + 0.55)
				L.part({ n = "TeclaNegra", p = pb, s = sb, c = black })
			end
			i += 1
			L.count("teclas")
		end
		for _, ch in ipairs(chunks(sp.ua, sp.ub, 8)) do
			local p, s = onPiece(pc, ch[1], ch[2], far * 1.3, hw * 2 + 2.6, pc.level - 2.4, pc.level - 1)
			L.part({ n = "Lecho", p = p, s = s, c = bed })
		end
		if sp.corner then
			local size = hw * 2
			local p, s = onPiece(pc, sp.len - size / 2 + 0.14, sp.len + size / 2 - 0.14, 0, size - 0.28, pc.level - 1, pc.level)
			L.part({ n = "Tecla", p = p, s = s, c = white })
		end
	end
	--[[
		EL PUENTE DE CABALLETES (11/11/2026, route.style = "bridge"; es el de
		spec.bridges). El dueño, del de antes (unas losas de tablas y cuatro
		postes): "es horrible, todo debe estar bien construido y detallado".
		Ahora: tablas sueltas de tres tonos (alguna más larga), dos largueros
		debajo, travesaños cada 6 studs sobre pilotes que bajan al abismo,
		postes con remate y una cuerda que cuelga entre poste y poste. Lo que
		se pisa es una franja invisible continua. Con crumble, cada trozo se
		cae poco después de pisarlo.
	]]
	function STYLES.bridge(pc, rs)
		local sp = creamTiles(pc, nil, 1)
		local hw = sp.hw
		local W = { { 214, 160, 108 }, { 198, 144, 96 }, { 226, 176, 124 } }
		local dark = rs.wood or { 150, 104, 74 }
		local L0 = pc.level
		local function animAt(u, k)
			if rs.crumble then
				return { Anim = "drop", At = r3(timeOn(pc, u) + 0.45), Duration = 1.4, Easing = "in" }
			end
			return L.formOf(pc.sec, (k % 2 == 0) and 1 or -1, pc.t0)
		end
		local function put(n, u0, u1, off, across, y0, y1, c, a, r, mat)
			local p, s = onPiece(pc, u0, u1, off, across, y0, y1)
			L.part({ n = n, p = p, s = s, c = c, a = a, r = r, m = mat })
		end
		local i = 0
		-- tablas (de 1,3 con rendija; una de cada cinco, más larga)
		local u = sp.ua + 0.1
		while u < sp.ub - 0.3 do
			local u1 = math.min(u + 1.3, sp.ub - 0.1)
			local over = (i % 5 == 2) and 0.9 or 0.3
			put("Tabla", u, u1, 0, hw * 2 + over * 2, L0 - 0.35, L0, W[(i * 7 % 3) + 1], animAt((u + u1) / 2, i), nil, "WoodPlanks")
			u = u1 + 0.18
			i += 1
		end
		-- largueros, travesaños con sus pilotes, postes y cuerda: por vanos de 6
		local SPAN = 6
		local n = math.max(1, math.floor((sp.ub - sp.ua) / SPAN + 0.5))
		local span = (sp.ub - sp.ua) / n
		for k = 0, n - 1 do
			local a0, a1 = sp.ua + k * span, sp.ua + (k + 1) * span
			local mid = (a0 + a1) / 2
			local an = animAt(mid, k)
			for _, sgn in ipairs({ -1, 1 }) do
				put("Larguero", a0, a1, sgn * (hw - 0.9), 0.6, L0 - 1.05, L0 - 0.35, dark, table.clone(an))
				-- el poste, su remate y el pilote que baja
				put("Poste", a0 + 0.1, a0 + 0.65, sgn * (hw + 0.55), 0.55, L0 - 1.6, L0 + 2.3, dark, table.clone(an))
				put("Remate", a0 - 0.02, a0 + 0.77, sgn * (hw + 0.55), 0.8, L0 + 2.3, L0 + 2.55, W[3], table.clone(an))
				put("Pilote", a0 + 0.05, a0 + 0.7, sgn * (hw - 0.6), 0.65, L0 - 30, L0 - 1.65, shade3(dark, 0.86), table.clone(an))
				-- la cuerda: baja, llano, sube (tres trozos, los de los lados inclinados)
				local third = (span - 0.75) / 3
				local r0 = a0 + 0.7
				local tilt = math.deg(math.atan2(0.42, third))
				local function rope(k3, y, ang)
					local p, s = onPiece(pc, r0 + k3 * third, r0 + (k3 + 1) * third + 0.05, sgn * (hw + 0.55), 0.16, y - 0.08, y + 0.08)
					local rr = { 0, 0, 0 }
					if ang ~= 0 then
						-- (inclinar alrededor del eje de lado: Z si el puente va en X, X si va en Z)
						if pc.dir.X ~= 0 then
							rr = { 0, 0, ang * pc.dir.X }
						else
							rr = { -ang * pc.dir.Z, 0, 0 }
						end
					end
					L.part({ n = "Cuerda", p = p, s = s, c = { 236, 222, 190 }, r = rr, a = table.clone(an) })
				end
				rope(0, L0 + 1.9, -tilt)
				rope(1, L0 + 1.69, 0)
				rope(2, L0 + 1.9, tilt)
			end
			put("Travesano", a0 + 0.05, a0 + 0.7, 0, hw * 2 + 1.7, L0 - 1.65, L0 - 1.05, shade3(dark, 0.92), table.clone(an))
		end
		-- los postes del final
		for _, sgn in ipairs({ -1, 1 }) do
			local an = animAt(sp.ub, n)
			put("Poste", sp.ub - 0.65, sp.ub - 0.1, sgn * (hw + 0.55), 0.55, L0 - 1.6, L0 + 2.3, dark, table.clone(an))
			put("Remate", sp.ub - 0.77, sp.ub + 0.02, sgn * (hw + 0.55), 0.8, L0 + 2.3, L0 + 2.55, W[3], table.clone(an))
		end
		L.count("puentes")
	end
	VOID_STYLES.bridge = true
	function L.route()
		local TILE = 8
		for pi, pc in ipairs(allPieces()) do
			local s = pc.sec
			local rs = s.route or {}
			if pc.bridge then
				rs = { style = "bridge", crumble = pc.bridge.crumble, wood = pc.bridge.wood }
			end
			if rs.style == "none" then
				continue
			end
			if STYLES[rs.style] then
				STYLES[rs.style](pc, rs, pi)
				continue
			end
			local len = (pc.rb - pc.ra).Magnitude
			local n = math.max(1, math.floor(len / TILE + 0.5))
			local step = len / n
			for k = 0, n - 1 do
				local c = pc.ra + pc.dir * ((k + 0.5) * step)
				local function size(h)
					local w = pc.width or WIDTH
					return pc.dir.X ~= 0 and V(step, h, w) or V(w, h, step)
				end
				local sideSign = (k % 2 == 0) and 1 or -1
				--[[
					SE DESMORONA (05/11/2026): con sec.crumble o bridge.crumble, la
					losa no se forma: ya está, y se CAE justo después de que la
					línea pase por ella (Anim "drop" a su segundo). Para el juez
					sigue ahí (la línea ya pasó): no cambia el juego, pero no
					hay vuelta atrás y se nota.
				]]
				local crumble = s.crumble or (pc.bridge and pc.bridge.crumble)
				local function anim()
					if crumble then
						local along = math.clamp((c - pc.a):Dot(pc.dir) / math.max((pc.b - pc.a).Magnitude, 1e-3), 0, 1)
						local tt = pc.t0 + (pc.t1 - pc.t0) * along
						return { Anim = "drop", At = r3(tt + 0.45), Duration = 1.4, Easing = "in" }
					end
					return L.formOf(s, sideSign, pc.t0)
				end
				if rs.style == "path" then
					-- (arte v2) el camino CREMA sobre la meseta: lo que se pisa.
					-- Sube de debajo del césped al acercarse (se forma).
					local a = anim()
					a.Floor = true
					local cream = rs.color or { 253, 242, 224 }
					--[[
						(11/11/2026) rs.trim: la senda con LOSAS (dos tonos casi
						iguales, alternos) y un BORDE más oscuro a cada lado. El
						dueño: "mejorar el mismo terreno de camino de la línea".
						Una tira lisa de un color se ve de prueba.
					]]
					if rs.trim and k % 2 == 1 then
						cream = shade3(cream, 0.965)
					end
					L.part({ n = "Camino", p = V(c.X, pc.level - 0.3, c.Z), s = size(0.6), c = cream, m = "SmoothPlastic", a = a })
					if rs.trim then
						local w = pc.width or WIDTH
						local nrm = V(-pc.dir.Z, 0, pc.dir.X)
						for _, sgn in ipairs({ -1, 1 }) do
							local q = c + nrm * (sgn * (w / 2 - 0.3))
							local ta = anim()
							L.part({ n = "Borde", p = V(q.X, pc.level + 0.04, q.Z), s = sizeOn(pc.dir, step, 0.08, 0.6), c = rs.trimColor or shade3(rs.color or { 253, 242, 224 }, 0.8), a = ta })
						end
					end
				elseif rs.style == "planks" then
					local thick = rs.thick or 0.8
					local a = anim()
					a.Floor = true
					local light = ((pi + k) % 2 == 0)
					L.part({ n = "Tabla", p = V(c.X, pc.level - thick / 2, c.Z), s = size(thick), c = light and rs.tile[1] or rs.tile[2], m = rs.mat or "WoodPlanks", a = a })
				else
					-- más grueso que Run.REACH (1,5): la tierra sólida no puede quedar
					-- a menos de eso bajo los pies, o el juez lo cuenta como choque
					local capT = 1.8
					local a = L.formOf(s, sideSign, pc.t0)
					a.Floor = true
					L.part({ n = "Suelo", p = V(c.X, pc.level - capT / 2, c.Z), s = size(capT), c = rs.cap or { 96, 128, 84 }, m = rs.capMat or "SmoothPlastic", a = a })
					local b = L.formOf(s, sideSign, pc.t0)
					b.Solid = true
					local h = DEPTH - capT
					L.part({ n = "Ladera", p = V(c.X, pc.level - capT - h / 2, c.Z), s = size(h), c = rs.body or { 120, 104, 84 }, m = rs.bodyMat or "Slate", a = b })
				end
				L.tileCount += 1
			end
		end
		-- Los IMPULSOS: una losa que se ve (a propósito: el jugador sabe dónde
		-- va a saltar), de todo el ancho de la meseta.
		for _, j in ipairs(L.jumps) do
			local b = j.box
			local y = levelAt(j.t0) + 0.05
			-- (blanco con una flecha coral: en un suelo claro, el amarillo no se veía)
			local cx, cz = (b.x0 + b.x1) / 2, (b.z0 + b.z1) / 2
			-- (si su sección se desmorona, el impulso se cae con su pilar)
			local fall = sectionAt(j.t0).crumble and { Anim = "drop", At = r3(j.t1 + 0.4), Duration = 1.4, Easing = "in" } or nil
			local pad = { Jump = true, Rise = j.rise }
			for k, v in pairs(fall or {}) do
				pad[k] = v
			end
			L.part({ n = "Impulso", p = V(cx, y, cz), s = V(b.x1 - b.x0, 0.3, b.z1 - b.z0), c = { 255, 255, 255 }, m = "Neon", tr = 0.05, a = pad })
			-- la flecha: dos cuñas planas que apuntan hacia donde se salta
			local normal = V(-j.dir.Z, 0, j.dir.X)
			local yaw = math.deg(math.atan2(-j.dir.Z, j.dir.X))
			for _, sgn in ipairs({ -1, 1 }) do
				local q = V(cx, y + 0.25, cz) + normal * (sgn * 1.6) - j.dir * 0.2
				L.part({ n = "Flecha", p = q, s = V(1.4, 0.2, 3.2), r = { 0, yaw + sgn * 45, 0 }, c = { 236, 84, 72 }, m = "Neon", a = fall and table.clone(fall) or nil })
			end
			L.count("impulsos")
		end
		L.lap("camino")
	end

	------------------------------------------------------------------
	-- EL TERRENO ESCULPIDO
	------------------------------------------------------------------
	--[[
		Celdas de CELL studs alrededor del camino (hasta ZONE de su borde, con
		el filo irregular); más allá, el valle SINK más abajo (más hondo que
		donde el juez da la caída por perdida, para que la línea no lo
		atraviese al caer). Cada celda: césped arriba (SE PISA) y tierra
		hasta el valle (SÓLIDA): el suelo del nivel es el terreno, como en el
		original; salirse del camino es caer a la terraza de abajo o chocar
		con la de arriba. El agua mata (lago, arroyos).

		Pegado al camino (near) siempre llano y DEPTH más abajo: el camino se
		ve como una franja que sobresale. Lo que taparía la cámara no sube.

		sec.terrain = { profile, cap | caps, body, bodyMat, near }
		  profile: "hills"  colinas que suben al alejarse y cañones con agua
		           "rocks"  escalones de roca
		           "lake"   el lecho bajo el agua, con islotes
		           "fields" bancales arriba y abajo
		           "meadow" prado casi llano con mesetas de piedra
		opts.flats = { { x, z, r } }  sitios que deben quedar llanos
	]]
	local CELL = 8
	local WATER = { 84, 142, 150 }
	L.WATER = WATER
	function L.sculpt(opts)
		opts = opts or {}
		local SINK = opts.sink or 70
		local ZONE = opts.zone or 60
		local FLATS = opts.flats or {}
		L.SINK = SINK
		local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
		for _, r in ipairs(rects) do
			minX, maxX = math.min(minX, r.x0), math.max(maxX, r.x1)
			minZ, maxZ = math.min(minZ, r.z0), math.max(maxZ, r.z1)
		end
		L.bounds = { minX = minX, maxX = maxX, minZ = minZ, maxZ = maxZ }
		local uIsX = fallDir.X ~= 0
		local function bandBase(u)
			local y = -DEPTH
			for _, e in ipairs(fallEdges) do
				if (u - along(e)) * FALL_SIGN > 0 then
					y -= DROP
				end
			end
			return y
		end
		L.bandBase = function(p)
			return bandBase(along(p))
		end
		local function hash(i, j, s)
			local h = math.sin(i * 127.1 + j * 311.7 + s * 74.7) * 43758.5453
			return h - math.floor(h)
		end
		local function noise(x, z, scale, s)
			local fx, fz = x / scale, z / scale
			local i, j = math.floor(fx), math.floor(fz)
			local a, b = fx - i, fz - j
			a = a * a * (3 - 2 * a)
			b = b * b * (3 - 2 * b)
			local h00, h10, h01, h11 = hash(i, j, s), hash(i + 1, j, s), hash(i, j + 1, s), hash(i + 1, j + 1, s)
			return (h00 * (1 - a) + h10 * a) * (1 - b) + (h01 * (1 - a) + h11 * a) * b
		end
		L.noise = noise
		local function q2(x)
			return math.floor(x / 2 + 0.5) * 2
		end
		local function look(top, cap, capMat, body, bodyMat, water)
			return {
				top = top, cap = cap, capMat = capMat, body = body, bodyMat = bodyMat, water = water,
				key = string.format("%.2f|%s|%s|%s", top, cap and table.concat(cap, ",") or "-", table.concat(body, ","), tostring(water)),
			}
		end
		local function cellLook(cx, cz, base)
			local flat = false
			for _, f in ipairs(FLATS) do
				if (cx - f.x) ^ 2 + (cz - f.z) ^ 2 < f.r * f.r then
					flat = true
					break
				end
			end
			local d, r = L.nearestRoad(cx, cz)
			if not r and not flat then
				return nil
			end
			if not flat and d > ZONE + noise(cx, cz, 30, 7) * 22 then
				return nil
			end
			local sec = r and r.sec or SECTIONS[#SECTIONS]
			local T = sec.terrain or { profile = "meadow" }
			local profile = T.profile or "meadow"
			local n = noise(cx, cz, 36, 1)
			local m = noise(cx, cz, 20, 2)
			local body, bodyMat = T.body or { 120, 104, 84 }, T.bodyMat or "Slate"
			if profile == "lake" then
				if m > 0.8 and d > 14 and not flat then
					return look(base + 1.6, T.islet or { 100, 132, 82 }, "SmoothPlastic", T.isletBody or { 120, 112, 90 }, "Sand")
				end
				return look(base - 2.5, nil, nil, T.bed or { 104, 98, 80 }, "Sand", base + 0.7)
			end
			local near = T.near or 7
			local ramp = math.clamp((d - near) / 16, 0, 1)
			local cap = T.cap or (T.caps and T.caps[1 + math.floor(m * (#T.caps - 0.001))]) or { 110, 140, 84 }
			local off = 0
			if flat or d < near then
				-- Pegado al camino: hundido y OLIVA, como en el original. Si fuera
				-- del mismo verde que el camino no se vería por dónde sigue.
				off = 0
				cap = T.nearCap or mix(cap, 0.45, { 84, 74, 48 })
			elseif profile == "hills" then
				if m < 0.2 and d > near + 6 then
					return look(base - 10, WATER, "SmoothPlastic", body, bodyMat)
				end
				off = q2(ramp * (2 + n * 16))
			elseif profile == "rocks" then
				off = q2(ramp * (4 + n * 12))
			elseif profile == "fields" then
				off = q2((n * 9 - 3) * ramp)
			else -- meadow
				if m > 0.84 and d > near + 4 then
					off = q2(8 + hash(math.floor(cx), math.floor(cz), 9) * 12)
				else
					off = q2(ramp * n * 4)
				end
			end
			if off > 3 and not L.viewClear(V(cx, 0, cz), CELL * 0.7) then
				off = math.min(off, 2)
			end
			return look(base + off, mix(cap, math.clamp(off / 40, 0, 0.22)), "SmoothPlastic", body, bodyMat)
		end

		local cellTops = {}
		local terrainParts = 0
		local edgesU = {}
		for _, e in ipairs(fallEdges) do
			table.insert(edgesU, along(e))
		end
		local reach = ZONE + 30
		local uMin, uMax = uIsX and minX or minZ, uIsX and maxX or maxZ
		local wMin, wMax = uIsX and minZ or minX, uIsX and maxZ or maxX
		for _, f in ipairs(FLATS) do
			local fu, fw = uIsX and f.x or f.z, uIsX and f.z or f.x
			uMin, uMax = math.min(uMin, fu - f.r), math.max(uMax, fu + f.r)
			wMin, wMax = math.min(wMin, fw - f.r), math.max(wMax, fw + f.r)
		end
		local function emit(sa, sb, wa, wb, lk, base)
			local uc, wc, su, sw = (sa + sb) / 2, (wa + wb) / 2, sb - sa, wb - wa
			local capT = lk.cap and 1.8 or 0 -- (más que Run.REACH, ver route)
			local function put(name, y0, y1, color, mat, tr, a)
				local p = uIsX and V(uc, (y0 + y1) / 2, wc) or V(wc, (y0 + y1) / 2, uc)
				local s = uIsX and V(su, y1 - y0, sw) or V(sw, y1 - y0, su)
				L.part({ n = name, p = p, s = s, c = color, m = mat, tr = tr, a = a })
				terrainParts += 1
			end
			-- La tierra: sólida (chocar con una terraza más alta es perder; y
			-- el lecho bajo el agua también: caer al lago es perder).
			put("Terraza", base - SINK, lk.top - capT, lk.body, lk.bodyMat, nil, { Solid = true })
			if lk.cap then
				if lk.cap == WATER then
					put("Arroyo", lk.top - capT, lk.top, lk.cap, lk.capMat, nil, { Solid = true })
				else
					-- El césped se pisa: salirse del camino es caer aquí.
					put("Cesped", lk.top - capT, lk.top, lk.cap, lk.capMat, nil, { Floor = true })
				end
			end
			if lk.water then
				put("Lago", lk.top, lk.water, { 72, 96, 126 }, "Glass", 0.25)
			end
		end
		for iu = math.floor((uMin - reach) / CELL), math.ceil((uMax + reach) / CELL) do
			local ua, ub = iu * CELL, (iu + 1) * CELL
			local cuts = { ua }
			for _, eu in ipairs(edgesU) do
				if eu > ua + 0.01 and eu < ub - 0.01 then
					table.insert(cuts, eu)
				end
			end
			table.sort(cuts)
			table.insert(cuts, ub)
			for k = 1, #cuts - 1 do
				local sa, sb = cuts[k], cuts[k + 1]
				local base = bandBase((sa + sb) / 2)
				local run = nil
				for iw = math.floor((wMin - reach) / CELL), math.ceil((wMax + reach) / CELL) do
					local wa = iw * CELL
					local cu, cw = (ua + ub) / 2, wa + CELL / 2
					local lk = cellLook(uIsX and cu or cw, uIsX and cw or cu, base)
					if lk then
						local key = bkey(iu, iw)
						cellTops[key] = cellTops[key] or {}
						table.insert(cellTops[key], { sa, sb, lk.top, lk.water })
					end
					if run and lk and run.lk.key == lk.key then
						run.w1 = wa + CELL
					else
						if run then
							emit(sa, sb, run.w0, run.w1, run.lk, base)
						end
						run = lk and { lk = lk, w0 = wa, w1 = wa + CELL } or nil
					end
				end
				if run then
					emit(sa, sb, run.w0, run.w1, run.lk, base)
				end
			end
		end
		-- La altura del suelo en un punto (lo que pisa el decorado).
		function L.groundTop(p)
			local u = along(p)
			local w = uIsX and p.Z or p.X
			local list = cellTops[bkey(math.floor(u / CELL), math.floor(w / CELL))]
			if list then
				for _, c in ipairs(list) do
					if u >= c[1] and u <= c[2] then
						return c[3]
					end
				end
			end
			return bandBase(u) - SINK
		end
		L.count("terreno", terrainParts)

		-- El fondo del valle: una banda por terraza, SINK más abajo.
		local M = 340
		local gx0, gx1 = math.floor(minX - M), math.ceil(maxX + M)
		local gz0, gz1 = math.floor(minZ - M), math.ceil(maxZ + M)
		local colors = opts.valley or { { 30, 42, 44 }, { 58, 62, 60 }, { 74, 90, 64 } }
		local lo = uIsX and gx0 or gz0
		local hi = uIsX and gx1 or gz1
		local cutsU = {}
		for _, e in ipairs(fallEdges) do
			table.insert(cutsU, along(e))
		end
		table.sort(cutsU)
		local bounds = { lo }
		for _, c in ipairs(cutsU) do
			table.insert(bounds, c)
		end
		table.insert(bounds, hi)
		for i = 1, #bounds - 1 do
			local a, b = bounds[i], bounds[i + 1]
			local top = bandBase((a + b) / 2) - SINK
			local idx = math.clamp(math.floor((-DEPTH - (top + SINK)) / DROP + 0.5) + 1, 1, #colors)
			local depth = 60
			local o0 = uIsX and gz0 or gx0
			local o1 = uIsX and gz1 or gx1
			local o = o0
			while o < o1 do
				local olen = math.min(2048, o1 - o)
				local cx = uIsX and (a + b) / 2 or (o + olen / 2)
				local cz = uIsX and (o + olen / 2) or (a + b) / 2
				local size = uIsX and V(b - a, depth, olen) or V(olen, depth, b - a)
				L.part({ n = "Terreno", p = V(cx, top - depth / 2, cz), s = size, c = colors[idx], m = "Grass" })
				o += olen
			end
		end
		L.lap("terreno")
	end

	------------------------------------------------------------------
	-- Marcadores: salida, diamantes, coronas, checkpoint, cámara, cielo, textos
	------------------------------------------------------------------
	function L.marker(name, b, color, a)
		local pos = L.at(beat(b))
		L.part({ n = name, shape = "Ball", p = V(pos.X, levelAt(beat(b)) + 6, pos.Z), s = V(3, 3, 3), c = color or { 255, 255, 255 }, m = "Neon", tr = 0.35, a = a })
	end
	function L.startMarker()
		L.part({ n = "Inicio", p = V(0, 1, 0), r = { 0, -90, 0 }, s = V(4, 2, 4), c = { 120, 230, 160 }, m = "Neon", tr = 0.4, a = { Start = true } })
		-- y los cambios de velocidad (marcadores SpeedWhen, ver spec.speeds)
		for _, tm in ipairs(TIMES) do
			L.part({ n = "Velocidad", shape = "Ball", p = V(0, 8, 0), s = V(2, 2, 2), c = { 255, 255, 255 }, m = "Neon", tr = 0.35, a = { SpeedWhen = r3(tm.speed), At = r3(tm.t) } })
		end
		-- y los cambios de rumbo (cajas TurnHere, ver spec.uturns)
		for _, u in ipairs(L.uturns) do
			local b = u.box
			L.part({ n = "Giro", p = V((b.x0 + b.x1) / 2, levelAt(u.t) + 1, (b.z0 + b.z1) / 2), s = V(b.x1 - b.x0, 2, b.z1 - b.z0), c = { 255, 255, 255 }, m = "Neon", tr = 0.35,
				a = { TurnHere = u.side } })
		end
	end
	L.DIAMOND_COLOR = { 236, 186, 92 }
	function L.diamonds(beats)
		for _, b in ipairs(beats) do
			local pos = L.at(beat(b))
			L.part({ n = "Diamante", p = V(pos.X, levelAt(beat(b)) + 3.7, pos.Z), s = V(1.6, 1.6, 1.6), c = L.DIAMOND_COLOR, m = "Neon", tr = 0.35, a = { Diamond = true } })
		end
	end
	function L.crowns(beats)
		for _, b in ipairs(beats) do
			local pos = L.at(beat(b))
			L.part({ n = "Corona", shape = "Cylinder", p = V(pos.X, levelAt(beat(b)) + 1.5, pos.Z), s = V(0.6, 2.2, 2.2), c = { 255, 205, 70 }, m = "Neon", tr = 0.35, a = { Crown = true } })
			L.crownEmblem(V(pos.X, levelAt(beat(b)) + 1.5, pos.Z), beat(b))
		end
	end
	function L.checkpoint(b)
		local pos = L.at(beat(b))
		L.part({ n = "Checkpoint", p = V(pos.X, levelAt(beat(b)) + 1.5, pos.Z), s = V(3, 3, 3), c = { 255, 90, 110 }, m = "Glass", tr = 0.35, a = { Checkpoint = true } })
	end
	function L.cameraKeys(lookAhead)
		for _, k in ipairs(L.CAM) do
			L.marker("Camara", k.b, { 255, 200, 70 }, {
				CameraKey = true, At = r3(beat(k.b)), Fov = k.fov, Offset = k.offset, LookAhead = math.min(lookAhead or L.LOOK_AHEAD, L.LOOK_AHEAD),
				Blend = k.blend, Shake = k.shake, Roll = k.roll,
			})
		end
	end
	function L.skyKeys(SKY)
		for _, s in ipairs(SKY) do
			-- (12/11/2026) también blur/tint/bright/contrast: una RÁFAGA que tapa
			-- la vista un instante es una clave con blur alto y otra que lo
			-- devuelve a 0 (el dueño: en el original la interfaz y la cámara
			-- tapan un momento la línea; es dificultad sin toques apretados)
			L.marker("Cielo", s.b, s.fog or s.tint, { SkyKey = true, At = r3(beat(s.b)), Fog = s.fog, Ambient = s.ambient, Blend = r3(s.blend), Bloom = s.bloom, Saturation = s.sat, Clock = s.clock,
				Blur = s.blur, Tint = s.tint, Brightness = s.bright, Contrast = s.contrast })
		end
	end
	function L.texts(TEXTS)
		for _, tx in ipairs(TEXTS) do
			L.marker("Texto", tx.b, { 255, 200, 70 }, { Text = tx.text, At = r3(beat(tx.b)), Duration = tx.dur })
		end
	end

	------------------------------------------------------------------
	-- Comprobar con el suelo de verdad (lo mismo que hará el juez)
	------------------------------------------------------------------
	--[[
		opts.airDiamonds = { segundos }: un diamante en el aire donde de verdad
		pasa la línea cayendo a ese segundo (tiene que ir cayendo).
		opts.shifts (por defecto ±0,05 y ±0,1 s) y opts.players (8) con
		opts.error (±0,1 s): el nivel tiene que perdonarlos.
		Devuelve lo que dura (hasta tocar la meta).
	]]
	function L.verify(opts)
		opts = opts or {}
		-- los diamantes de los desvíos (spec.branches[i].diamonds: golpes del desvío)
		for bi, b in ipairs(L.branches) do
			if not b.placed then
				b.placed = true
				for _, db in ipairs(b.spec.diamonds or {}) do
					local t = beat(db)
					assert(t > b.tf and t < b.tm, "el diamante del desvío " .. bi .. " va entre fork y merge (golpe " .. db .. ")")
					local s = stateWith(b.alt, t)
					L.part({ n = "Diamante", p = V(s.pos.X, levelAt(b.tf) + 3.7, s.pos.Z), s = V(1.6, 1.6, 1.6), c = L.DIAMOND_COLOR, m = "Neon", tr = 0.35, a = { Diamond = true } })
					table.insert(b.diamonds, { x = s.pos.X, z = s.pos.Z })
				end
			end
		end
		local real = baseWorld()
		real.floors, real.solids = {}, {}
		local lowest = 0
		for _, obj in ipairs(objects) do
			if obj.t == "part" and obj.a then
				local hx, hz = obj.s[1] / 2, obj.s[3] / 2
				local box = { x0 = obj.p[1] - hx, x1 = obj.p[1] + hx, z0 = obj.p[3] - hz, z1 = obj.p[3] + hz, y = obj.p[2] + obj.s[2] / 2, y0 = obj.p[2] - obj.s[2] / 2 }
				if obj.a.Floor then
					table.insert(real.floors, box)
					lowest = math.min(lowest, box.y)
				end
				if obj.a.Solid then
					table.insert(real.solids, box)
				end
				if obj.a.Finish then
					table.insert(real.finishes, box)
				end
				if obj.a.Diamond then
					table.insert(real.diamonds, { x = obj.p[1], z = obj.p[3], y = obj.p[2] })
				end
				if obj.a.Crown then
					table.insert(real.crowns, { x = obj.p[1], z = obj.p[3], y = obj.p[2] })
				end
				if obj.a.TurnWhen then
					table.insert(real.turnTimes, { t = obj.a.At, t1 = obj.a.At + obj.a.Duration, side = obj.a.TurnWhen })
				end
				if obj.a.TurnHere then
					local tb = table.clone(box)
					tb.side = obj.a.TurnHere
					table.insert(real.turns, tb)
				end
				if obj.a.Jump then
					local j = table.clone(box)
					j.rise = obj.a.Rise or 14
					table.insert(real.jumps, j)
				end
			end
		end
		table.sort(real.turnTimes, function(x, y)
			return x.t < y.t
		end)
		real.deathY = lowest - Run.FALL_OUT
		L.deathY = real.deathY
		for _, ta in ipairs(opts.airDiamonds or {}) do
			local s = Run.new(real)
			Run.advance(s, ta, tapTimes)
			assert(s.air, "a ese segundo la linea va cayendo")
			L.part({ n = "Diamante", p = V(s.pos.X, s.y + 1, s.pos.Z), s = V(1.6, 1.6, 1.6), c = L.DIAMOND_COLOR, m = "Neon", tr = 0.35, a = { Diamond = true } })
			table.insert(real.diamonds, { x = r3(s.pos.X), z = r3(s.pos.Z), y = r3(s.y + 1) })
		end
		local limit = beat(END_BEAT) + 6
		local check = Run.play(real, tapTimes, limit)
		local gotD, gotC = 0, 0
		for _ in pairs(check.got.diamonds) do
			gotD += 1
		end
		for _ in pairs(check.got.crowns) do
			gotC += 1
		end
		print(string.format("resultado=%s t=%.2f (meta en %.2f) diamantes %d/%d coronas %d/%d  (suelos %d, solidos %d)",
			tostring(check.over), check.t, trace.t, gotD, #real.diamonds, gotC, #real.crowns, #real.floors, #real.solids))
		if check.over ~= "meta" then
			print("  la linea acabo en", check.pos, "y=", check.y)
		end
		assert(check.over == "meta", "el nivel se completa con su solucion")
		-- los diamantes de los desvíos no son del camino
		local isBranchD = {}
		local nBranchD = 0
		for i, d in ipairs(real.diamonds) do
			for _, b in ipairs(L.branches) do
				for _, bd in ipairs(b.diamonds) do
					if math.abs(bd.x - d.x) < 0.01 and math.abs(bd.z - d.z) < 0.01 then
						isBranchD[i] = b
					end
				end
			end
			if isBranchD[i] then
				nBranchD += 1
			end
		end
		for i in pairs(check.got.diamonds) do
			assert(not isBranchD[i], "un diamante de un desvío se coge desde el camino (ponlo más lejos)")
		end
		assert(gotD == #real.diamonds - nBranchD and gotC == #real.crowns, "y lo recoge todo")
		local function report(name, moved, goodTaps)
			goodTaps = goodTaps or tapTimes
			local s = Run.play(real, moved, limit)
			local where = ""
			if s.over ~= "meta" then
				where = string.format(" en t=%.2f (golpe %.1f) pos=(%.1f, %.1f) y=%.1f", s.t, (s.t - OFFSET) / P, s.pos.X, s.pos.Z, s.y)
			end
			print(string.format("  %s: %s%s", name, tostring(s.over), where))
			if s.over ~= "meta" then
				-- (diagnóstico) qué hay alrededor de donde acabó: los suelos y
				-- sólidos a menos de 10 studs, y dónde iba la línea buena
				local x, z = s.pos.X, s.pos.Z
				local function near(list, label)
					for _, b in ipairs(list) do
						if x > b.x0 - 10 and x < b.x1 + 10 and z > b.z0 - 10 and z < b.z1 + 10 then
							print(string.format("      %s x %.1f..%.1f z %.1f..%.1f y %.1f..%.1f", label, b.x0, b.x1, b.z0, b.z1, b.y0 or 0, b.y or 0))
						end
					end
				end
				near(real.floors, "suelo")
				near(real.solids, "solido")
				local good = Run.new(real)
				Run.advance(good, s.t, goodTaps)
				print(string.format("      la buena iba en (%.1f, %.1f) y=%.1f hacia %s; esta, hacia %s", good.pos.X, good.pos.Z, good.y, tostring(good.dir), tostring(s.dir)))
				local list = {}
				for i, tk in ipairs(moved) do
					if tk > s.t - 6 and tk < s.t + 0.5 then
						table.insert(list, string.format("%.2f(golpe %.2f; buena %.2f)", tk, (tk - OFFSET) / P, ((goodTaps[i] or 0) - OFFSET) / P))
					end
				end
				print("      toques cerca: " .. table.concat(list, "  "))
			end
			return s.over == "meta"
		end
		-- El margen: toques adelantados y atrasados, y jugadores con error.
		local function tolerance(good, label)
			local ok = true
			for _, shift in ipairs(opts.shifts or { -0.1, -0.05, 0.05, 0.1 }) do
				local moved = {}
				for _, t in ipairs(good) do
					table.insert(moved, t + shift)
				end
				ok = report(string.format("%stocando %+.2f s", label, shift), moved, good) and ok
			end
			-- Un jugador de verdad: mira el camino y toca en cada esquina con un
			-- error al azar en cada toque.
			local err = opts.error or 0.1
			local corners = {}
			for k, t in ipairs(good) do
				corners[k] = good == tapTimes and L.at(t) or stateWith(good, t).pos
			end
			for trial = 1, opts.players or 8 do
				local s = Run.new(real)
				local taps = {}
				for k = 1, #good do
					--[[
						Cuándo llega a la esquina: se adelanta una COPIA de la línea,
						sin tocar, hasta pasarla (así cuentan los cambios de velocidad
						y los saltos; con la velocidad del momento, un cambio justo
						después del toque hacía tocar 0,25 s tarde).
					]]
					local copy = Run.restore(Run.snapshot(s))
					local guard = 0
					while (corners[k] - copy.pos):Dot(copy.dir) > 0 and guard < 2400 and not copy.over do
						Run.step(copy)
						guard += 1
					end
					local tk = copy.t + (L.rnd() - 0.5) * 2 * err
					tk = math.max(tk, (taps[#taps] or 0) + 0.06, s.t + 0.01)
					table.insert(taps, tk)
					Run.advance(s, tk + Run.STEP * 1.5, taps)
					if s.over then
						break
					end
				end
				ok = report(string.format("%sjugador %d (+-%.2f s por toque)", label, trial, err), taps, good) and ok
			end
			return ok
		end
		-- (opts.quick: sin el margen, para mirar deprisa; lo que se guarda, entero)
		local allOk = opts.quick or tolerance(tapTimes, "")
		-- LOS DESVÍOS: cada uno se completa, coge lo suyo y perdona igual.
		for bi, b in ipairs(L.branches) do
			for _, list in ipairs({ check.got.crowns, check.got.hearts }) do
				for _, t in pairs(list) do
					assert(not (t > b.tf - 0.05 and t < b.tm + 0.05), "el desvío " .. bi .. ": no puede haber coronas ni corazones dentro del rombo")
				end
			end
			local sb = Run.play(real, b.alt, limit)
			local inWindow, mine, other = 0, 0, 0
			for i, t in pairs(check.got.diamonds) do
				if t > b.tf and t < b.tm then
					inWindow += 1
				end
			end
			for i in pairs(sb.got.diamonds) do
				if isBranchD[i] == b then
					mine += 1
				elseif isBranchD[i] then
					other += 1
				end
			end
			local want = gotD - inWindow + #b.diamonds
			local got = 0
			for _ in pairs(sb.got.diamonds) do
				got += 1
			end
			print(string.format("desvío %d: resultado=%s diamantes %d (esperados %d; suyos %d/%d)", bi, tostring(sb.over), got, want, mine, #b.diamonds))
			assert(sb.over == "meta", "el desvío " .. bi .. " se completa")
			assert(mine == #b.diamonds and other == 0 and got == want, "el desvío " .. bi .. " coge sus diamantes (y los del camino de fuera del rombo)")
			allOk = (opts.quick or tolerance(b.alt, string.format("[desvío %d] ", bi))) and allOk
		end
		assert(allOk, "el nivel perdona el margen de toque")
		L.lap("comprobaciones")
		return r3(check.t)
	end

	-- Los % pintados en el camino, junto a la línea (10..90 %).
	--[[
		LOS % Y LOS SELLOS, COMO EN EL ORIGINAL (06/11/2026). El dueño: "el
		mismo mapa juega con el arte de los porcentajes: se ven grandes en una
		montaña, en algún bloque". El informe (3.5): marcadores 10-90 %
		integrados en el escenario, nunca flotando. Aquí: con letra fina, del
		color de la superficie más oscuro, GRANDES, en una terraza cercana:
		uno en su cara de arriba, el siguiente en la cara que mira a la cámara
		(alternando). Sin terraza cerca, junto al camino como antes.
	]]
	local usedTerr = {}
	local function shade(c, k)
		return { math.floor(c[1] * k + 0.5), math.floor(c[2] * k + 0.5), math.floor(c[3] * k + 0.5) }
	end
	L.shade = shade
	-- La yaw con la que algo pintado en el suelo se lee desde la cámara. (En
	-- la cara de arriba, el texto corre a lo largo del eje Z de la pieza:
	-- probado en Studio el 06/11, salía girado 90°. Por eso el -90 y que lo
	-- largo de la placa vaya en Z.)
	local function readYaw(head)
		return r3(math.deg(math.atan2(-head.X, -head.Z)) - 90)
	end
	L.readYaw = readYaw
	-- La terraza libre más cercana a pos (a menos de maxD), de al menos `size`.
	local function freeTerrace(pos, maxD, size)
		local best, bestD, bestI = nil, maxD, nil
		for i, tr in ipairs(L.terraces) do
			if not usedTerr[i] and math.min(tr.x1 - tr.x0, tr.z1 - tr.z0) >= size then
				local d = (V(tr.c.X, 0, tr.c.Z) - V(pos.X, 0, pos.Z)).Magnitude
				if d < bestD then
					best, bestD, bestI = tr, d, i
				end
			end
		end
		if bestI then
			usedTerr[bestI] = true
		end
		return best
	end
	L.freeTerrace = freeTerrace
	--[[
		Despeja la cara de arriba de una terraza (para pintar en ella): quita
		los modelos del decorado que estén encima (1ª vuelta en Studio: el
		sello de corona quedaba tapado por los abetos de su terraza).
	]]
	local function clearTop(tr, margin)
		local m = margin or 2
		for i = #objects, 1, -1 do
			local obj = objects[i]
			if obj.t == "model" and obj.parts and #obj.parts > 0 then
				local sx, sy, sz, n = 0, math.huge, 0, 0
				for _, q in ipairs(obj.parts) do
					sx += q.p[1]
					sz += q.p[3]
					sy = math.min(sy, q.p[2] - q.s[2] / 2)
					n += 1
				end
				local cx, cz = sx / n, sz / n
				if cx > tr.x0 - m and cx < tr.x1 + m and cz > tr.z0 - m and cz < tr.z1 + m and sy > tr.top - 3 and sy < tr.top + 40 then
					table.remove(objects, i)
				end
			end
		end
	end
	L.clearTop = clearTop
	-- Aparece cuando su terraza sube (si sube).
	local function appearWith(tr, a)
		if tr.anim and tr.anim.Area then
			a.Anim, a.Area, a.Spread = "appear", tr.anim.Area, tr.anim.Spread
		end
		return a
	end
	-- Pinta `text` en la cara de arriba de la terraza tr, leíble desde la cámara.
	function L.paintTop(tr, text, head, scale)
		clearTop(tr)
		local w = math.min(math.min(tr.x1 - tr.x0, tr.z1 - tr.z0) * 0.8 * (scale or 1), 22)
		L.part({ n = "Porcentaje", p = V((tr.x0 + tr.x1) / 2, tr.top + 0.04, (tr.z0 + tr.z1) / 2), r = { 0, readYaw(head), 0 }, s = V(w * 0.46, 0.06, w), c = tr.cap, tr = 1,
			a = appearWith(tr, { Label = text, LabelColor = shade(tr.cap, 0.55), LabelFace = "Top" }) })
	end
	-- Pinta `text` en la cara de la terraza que mira a la cámara (como en una
	-- montaña o un bloque del original).
	function L.paintSide(tr, text, head)
		-- las caras que ve la cámara: las que miran hacia atrás del rumbo
		local nx, nz = head.X > 0 and -1 or 1, head.Z > 0 and -1 or 1
		local lenX, lenZ = tr.z1 - tr.z0, tr.x1 - tr.x0 -- lo ancha que es cada cara
		local useX = lenX >= lenZ
		local n = useX and V(nx, 0, 0) or V(0, 0, nz)
		local faceLen = useX and lenX or lenZ
		local w = math.min(faceLen * 0.8, 24)
		local h = math.min(w * 0.46, (tr.top - tr.bottom) - 4)
		local cx, cz = (tr.x0 + tr.x1) / 2, (tr.z0 + tr.z1) / 2
		local face = useX and V(nx > 0 and tr.x1 or tr.x0, 0, cz) or V(cx, 0, nz > 0 and tr.z1 or tr.z0)
		local p = face + n * 0.08 + V(0, tr.top - 1.8 - 1.2 - h / 2, 0)
		local yaw = r3(math.deg(math.atan2(-n.X, -n.Z)))
		L.part({ n = "Porcentaje", p = p, r = { 0, yaw, 0 }, s = V(w, h, 0.06), c = tr.body, tr = 1,
			a = appearWith(tr, { Label = text, LabelColor = shade(tr.body, 0.5), LabelFace = "Front" }) })
	end
	function L.percentLabels(length)
		for k = 1, 9 do
			local t = length * k / 10
			local pos, dir = L.at(t)
			local text = string.format("%d%%", k * 10)
			local tr = freeTerrace(pos, 70, 12)
			if tr then
				if k % 2 == 1 then
					L.paintTop(tr, text, L.headAt(t))
				else
					L.paintSide(tr, text, L.headAt(t))
				end
				L.count("porcentajes en el decorado")
			else
				local normal = V(-dir.Z, 0, dir.X)
				local p = pos + normal * (HALF - 2.6)
				if L.clearOfRoad(p.X, p.Z, -0.5) then
					p = pos - normal * (HALF - 2.6)
				end
				-- (12/11/2026) sin suelo debajo (losas sueltas, pasarelas sobre el
				-- vacío), el % flotaba: entonces va pintado en la propia senda
				local under = L.groundTop and L.groundTop(p)
				if not under or math.abs(under - levelAt(t)) > 1.6 then
					p = pos
				end
				L.part({ n = "Porcentaje", p = V(p.X, levelAt(t) + 0.03, p.Z), r = { 0, readYaw(L.headAt(t)), 0 }, s = V(3, 0.06, 6), c = { 200, 190, 170 }, tr = 1,
					a = { Label = text, LabelColor = { 120, 112, 130 }, LabelFace = "Top" } })
			end
		end
	end
	--[[
		EL SELLO DE CADA CORONA (06/11/2026): la corona dibujada, apagada, en
		la terraza más cercana; al cogerla, una luz vuela a él y lo enciende
		(LineFx). El informe (3.4): "cada una con un contorno hueco de corona
		dibujado en el escenario".
	]]
	function L.crownEmblem(crownPos, t)
		--[[
			(11/11/2026) EL SELLO, MÁS ADELANTE QUE SU CORONA. El dueño: "para
			cuando pasa eso, la corona que se pinta el jugador ya la pasó; la
			idea es que esté algo más adelante para lograr ver ese cambio". Se
			busca su sitio junto a donde la línea estará 1,6 s después de
			coger la corona: cuando se enciende, aún está delante, en pantalla.
		]]
		local ahead = L.at(math.min(t + 1.6, trace.t))
		local where = V(ahead.X, crownPos.Y, ahead.Z)
		local tr = freeTerrace(where, 70, 10)
		local a = { Emblem = { r3(crownPos.X), r3(crownPos.Y), r3(crownPos.Z) } }
		if tr then
			clearTop(tr)
			local w = math.min(math.min(tr.x1 - tr.x0, tr.z1 - tr.z0) * 0.8, 18)
			L.part({ n = "SelloCorona", p = V((tr.x0 + tr.x1) / 2, tr.top + 0.05, (tr.z0 + tr.z1) / 2), r = { 0, readYaw(L.headAt(t)), 0 }, s = V(w, 0.06, w), c = tr.cap, tr = 1,
				a = appearWith(tr, a) })
		else
			local p = L.besideRoad(where, 1, 5, 0.2) or where
			L.part({ n = "SelloCorona", p = V(p.X, L.groundTop(p) + 0.05, p.Z), r = { 0, readYaw(L.headAt(t)), 0 }, s = V(8, 0.06, 8), c = { 255, 255, 255 }, tr = 1, a = a })
		end
		L.count("sellos de corona")
	end

	------------------------------------------------------------------
	-- Escribir el nivel (DATOS: se juega como cualquier nivel)
	------------------------------------------------------------------
	local function encode(v)
		local tv = type(v)
		if tv == "number" then
			if v == math.floor(v) then
				return tostring(math.floor(v))
			end
			return (string.format("%.3f", v):gsub("0+$", ""):gsub("%.$", ""))
		elseif tv == "string" then
			return string.format("%q", v)
		elseif tv == "boolean" then
			return tostring(v)
		elseif tv == "table" then
			if #v > 0 or next(v) == nil then
				local parts = {}
				for _, x in ipairs(v) do
					table.insert(parts, encode(x))
				end
				return "{ " .. table.concat(parts, ", ") .. " }"
			end
			local keys = {}
			for k in pairs(v) do
				table.insert(keys, k)
			end
			table.sort(keys)
			local parts = {}
			for _, k in ipairs(keys) do
				table.insert(parts, k .. " = " .. encode(v[k]))
			end
			return "{ " .. table.concat(parts, ", ") .. " }"
		end
		error("tipo " .. tv)
	end
	L.encode = encode
	--[[
		info: name, length, audio, theme, world, order, difficulty, subtitle,
		credits, cover = { x, z, radius }, header = { líneas del comentario }.
	]]
	function L.write(info)
		local solution = {}
		for _, t in ipairs(tapTimes) do
			table.insert(solution, r3(t))
		end
		-- (12/11/2026) el juego pone audioId tal cual en Sound.SoundId: solo
		-- el número no suena (pasó con las prácticas promovidas)
		if type(info.audio) == "string" and string.match(info.audio, "^%d+$") then
			info.audio = "rbxassetid://" .. info.audio
		end
		local meta = { audioId = info.audio, bpm = BPM, firstBeatOffset = OFFSET, length = info.length, name = info.name, studsPerBeat = SPB, theme = info.theme, updated = 0 }
		local lines = { "--[[" }
		for _, h in ipairs(info.header or {}) do
			table.insert(lines, "\t" .. h)
		end
		table.insert(lines, "]]")
		table.insert(lines, "")
		table.insert(lines, "return {")
		-- las soluciones de los desvíos (las pruebas comprueban que entre todas
		-- se coge cada diamante)
		local branchSolutions = nil
		for _, b in ipairs(L.branches) do
			branchSolutions = branchSolutions or {}
			local list = {}
			for _, t in ipairs(b.alt) do
				table.insert(list, r3(t))
			end
			table.insert(branchSolutions, list)
		end
		local fields = {
			{ "audioId", info.audio }, { "bpm", BPM }, { "branchSolutions", branchSolutions }, { "cover", info.cover }, { "credits", info.credits },
			{ "difficulty", info.difficulty or 1 }, { "firstBeatOffset", OFFSET }, { "length", info.length },
			{ "name", info.name }, { "order", info.order }, { "solution", solution }, { "studsPerBeat", SPB },
			{ "subtitle", info.subtitle }, { "theme", info.theme }, { "turns", {} }, { "world", info.world },
		}
		for _, f in ipairs(fields) do
			if f[2] ~= nil then
				table.insert(lines, "\t" .. f[1] .. " = " .. encode(f[2]) .. ",")
			end
		end
		table.insert(lines, "\tscene = {")
		table.insert(lines, "\t\tversion = 1,")
		table.insert(lines, "\t\tmeta = " .. encode(meta) .. ",")
		table.insert(lines, "\t\tturns = {},")
		table.insert(lines, "\t\tobjects = {")
		for _, obj in ipairs(objects) do
			table.insert(lines, "\t\t\t" .. encode(obj) .. ",")
		end
		table.insert(lines, "\t\t},")
		table.insert(lines, "\t},")
		table.insert(lines, "}")
		-- (info.out: escribirlo en otro sitio, p. ej. el muestrario de pruebas,
		-- que no es un nivel del juego)
		local path = info.out or ("src/ReplicatedStorage/DancingLine/Levels/" .. spec.id .. ".luau")
		fs.writeFile(path, table.concat(lines, "\n") .. "\n")
		local total = 0
		for _, obj in ipairs(objects) do
			total += obj.t == "model" and #obj.parts or 1
		end
		local summary = {}
		for k, v in pairs(L.counts) do
			table.insert(summary, k .. "=" .. v)
		end
		table.sort(summary)
		print(string.format("%s: piezas=%d (objetos %d) tramos=%d toques=%d duracion=%.1f s recorrido=%.0f studs  %s",
			path, total, #objects, L.tileCount, #tapTimes, info.length, TOTAL, table.concat(summary, " ")))
		L.lap("fin")
	end

	------------------------------------------------------------------
	-- ARTE v2 (05/11/2026): mesetas, terrazas y fondo liso
	------------------------------------------------------------------
	--[[
		Tras estudiar TODAS las capturas del informe: pocas formas grandes y
		limpias, una familia de color por escena, el fondo liso del color del
		cielo, y mucho aire entre las cosas. Las celdas de 8 studs de sculpt
		eran ruido visual; esto las sustituye:

		L.mesas()   una MESETA por tramo del camino: césped arriba (se pisa,
		            un poco más bajo que el camino crema) y acantilado debajo
		            (sólido) hasta el valle. sec.mesa = { cap, body, width }.
		            Las secciones con sec.mesa.style = "lake" no llevan meseta:
		            agua (mata) con el lecho debajo.
		L.terrace(center, size, top, look)  una TERRAZA (plataforma) a un lado:
		            el escenario del decorado (árboles, molino, río...). Se
		            pisa y es sólida, como todo.
		L.backdrop()  el FONDO: un plano muy hondo y paredes lejanas que
		            Stage pinta del color del cielo (Backdrop).
		L.groundTop(p)  la altura del suelo bajo un punto (mesetas y terrazas).
	]]
	local grounds = {}
	local function addGround(x0, x1, z0, z1, top)
		table.insert(grounds, { x0 = x0, x1 = x1, z0 = z0, z1 = z1, top = top })
	end
	function L.groundTop(p)
		local best = nil
		for _, g in ipairs(grounds) do
			if p.X >= g.x0 and p.X <= g.x1 and p.Z >= g.z0 and p.Z <= g.z1 and (best == nil or g.top > best) then
				best = g.top
			end
		end
		return best or (L.bandBase(p) - (L.SINK or 70))
	end
	function L.bandBase(p)
		local y = -DEPTH
		for _, e in ipairs(fallEdges) do
			if (along(p) - along(e)) * FALL_SIGN > 0 then
				y -= DROP
			end
		end
		return y
	end
	-- Un bloque de tierra con su césped: césped que se pisa, tierra sólida.
	-- anim (opcional): una animación para las dos piezas (p. ej. que se caiga).
	function L.block(name, x0, x1, z0, z1, top, cap, body, bottom, capMat, anim)
		local capT = 1.8 -- más que Run.REACH (ver route)
		local cx, cz, sx, sz = (x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0
		local function with(extra)
			local a = table.clone(anim or {})
			for k, v in pairs(extra) do
				a[k] = v
			end
			return a
		end
		L.part({ n = name, p = V(cx, top - capT / 2, cz), s = V(sx, capT, sz), c = cap, m = capMat or "SmoothPlastic", a = with({ Floor = true }) })
		local h = (top - capT) - bottom
		if h > 0.05 then
			L.part({ n = name .. "Ladera", p = V(cx, bottom + h / 2, cz), s = V(sx, h, sz), c = body, m = "SmoothPlastic", a = with({ Solid = true }) })
		end
		addGround(x0, x1, z0, z1, top)
	end
	--[[
		LAS MESETAS NUEVAS (05/11/2026, ESTUDIO_CAMINOS.md §3): sec.mesa.style
		  "pillars"  la ESPINA DE PILARES: la meseta partida en pilares (de
		             mesa.pillar = 8 con rendijas de mesa.gap = 0,8) que suben
		             uno a uno. Lo que se pisa es una franja invisible continua
		             (con rendijas de verdad, cada una levantaría el polvo de
		             aterrizar). Va con route.style = "none" (o "path").
		  "island"   ISLA FLOTANTE: la meseta con el cuerpo en pirámide al
		             revés (mesa.tiers = 3 escalones de mesa.tierHeight = 5),
		             sin bajar hasta el valle.
		  "wall"     MURALLA: almenas (Solid) en el lado lejano y un parapeto
		             bajo en el de la cámara, fuera de las esquinas. Pide
		             meseta de ancho >= camino + 2,6.
	]]
	local function alongRange(pc, r)
		local d = pc.dir
		local function u(x, z)
			return (x - pc.a.X) * d.X + (z - pc.a.Z) * d.Z
		end
		local p, q = u(r.x0, r.z0), u(r.x1, r.z1)
		return math.min(p, q), math.max(p, q)
	end
	local function acrossOf(pc, r)
		return pc.dir.X ~= 0 and (r.z1 - r.z0) or (r.x1 - r.x0)
	end
	local function nearBranch(p, m)
		for _, r in ipairs(branchRects) do
			if p.X > r.x0 - m and p.X < r.x1 + m and p.Z > r.z0 - m and p.Z < r.z1 + m then
				return true
			end
		end
		return false
	end
	local function mesaPillars(pc, M, r, top, cap, body, bottom, fall)
		local capT = 1.8
		local cx, cz = (r.x0 + r.x1) / 2, (r.z0 + r.z1) / 2
		L.part({ n = "SueloPilares", p = V(cx, top - capT / 2, cz), s = V(r.x1 - r.x0, capT, r.z1 - r.z0), c = cap, tr = 1, a = { Floor = true } })
		addGround(r.x0, r.x1, r.z0, r.z1, top)
		local u0, u1 = alongRange(pc, r)
		if pc.prev and pc.startKind == "turn" then
			local _, pu1 = alongRange(pc, mesaRectOf(pc.prev))
			u0 = math.max(u0, pu1) -- la esquina es del pilar del tramo de antes
		end
		local across = acrossOf(pc, r)
		local gap = M.gap or 0.8
		for _, ch in ipairs(chunks(u0, u1, M.pillar or 8)) do
			local a0, a1 = ch[1] + gap / 2, ch[2] - gap / 2
			local p, s = onPiece(pc, a0, a1, 0, across, top - capT, top)
			L.part({ n = "Pilar", p = p, s = s, c = (ch[3] % 2 == 0) and cap or shade3(cap, 0.93), a = table.clone(fall) })
			local p2, s2 = onPiece(pc, a0, a1, 0, across, bottom, top - capT)
			L.part({ n = "PilarCuerpo", p = p2, s = s2, c = (ch[3] % 2 == 0) and body or shade3(body, 0.92), a = withAnim(fall, { Solid = true }) })
			L.count("pilares")
		end
	end
	local function mesaIsland(pc, M, r, top, cap, body, fall)
		local th = M.tierHeight or 5
		local y = top - 1.8 - (M.rim or 2.5)
		L.block("Isla", r.x0, r.x1, r.z0, r.z1, top, cap, body, y, nil, fall)
		local cx, cz = (r.x0 + r.x1) / 2, (r.z0 + r.z1) / 2
		local sx, sz = r.x1 - r.x0, r.z1 - r.z0
		for k = 1, M.tiers or 3 do
			local f = 1 - 0.24 * k
			L.part({ n = "IslaRaiz", p = V(cx, y - th / 2, cz), s = V(sx * f, th, sz * f), c = shade3(body, 1 - 0.09 * k), a = withAnim(fall, { Solid = true }) })
			y -= th
		end
	end
	local function mesaWall(pc, M, r, top, fall)
		local MW = M.width or 14
		local pw = pc.width or WIDTH
		assert(MW >= pw + 2.6 - 1e-3, string.format("la muralla necesita meseta de ancho %.1f o más (tiene %.1f)", pw + 2.6, MW))
		local nrm = V(-pc.dir.Z, 0, pc.dir.X)
		local far = nrm:Dot(L.headAt((pc.t0 + pc.t1) / 2)) > 0 and 1 or -1
		local len = (pc.b - pc.a).Magnitude
		local u0, u1 = alongRange(pc, r)
		local clear = MW / 2 + 0.6 -- (la salida de la esquina: la meseta que sigue)
		if pc.startKind ~= "start" and pc.startKind ~= "edge" and pc.startKind ~= "gapEnd" then
			u0 = math.max(u0, clear)
		end
		if pc.endKind == "turn" or pc.endKind == "join" then
			u1 = math.min(u1, len - clear)
		end
		local stone = shade3(M.cap or { 220, 210, 190 }, 0.8)
		local function free(p, m)
			return pc.branch ~= nil or not nearBranch(p, m or 2)
		end
		local u = u0 + 0.7
		while u < u1 - 0.6 do
			local p, s = onPiece(pc, u - 0.65, u + 0.65, far * (MW / 2 - 0.65), 1.3, top, top + 1.8)
			if free(p) then
				L.part({ n = "Almena", p = p, s = s, c = M.merlon or stone, a = withAnim(fall, { Solid = true }) })
				L.count("almenas")
			end
			u += 2.6
		end
		for _, ch in ipairs(chunks(u0, u1, 8)) do
			local p, s = onPiece(pc, ch[1], ch[2], -far * (MW / 2 - 0.3), 0.6, top, top + 0.5)
			if free(p, 6) then
				L.part({ n = "Parapeto", p = p, s = s, c = M.merlon or stone, a = withAnim(fall, { Solid = true }) })
			end
		end
	end
	function L.mesas(opts)
		opts = opts or {}
		local SINK = opts.sink or 70
		L.SINK = SINK
		for _, pc in ipairs(allPieces()) do
			local M = pc.sec.mesa or {}
			if M.style == "lake" or pc.bridge or VOID_STYLES[(pc.sec.route or {}).style] then
				continue
			end
			local r = mesaRectOf(pc)
			-- (si el tramo de antes es de OTRO estilo de meseta, esta empieza
			-- donde acaba aquella: si se solapan, las caras de arriba parpadean)
			local prevM = pc.prev and pc.startKind == "turn" and (pc.prev.sec.mesa or {})
			if prevM and prevM.style ~= M.style and not VOID_STYLES[(pc.prev.sec.route or {}).style] then
				local u0, u1 = alongRange(pc, r)
				local _, pu1 = alongRange(pc, mesaRectOf(pc.prev))
				if pu1 > u0 then
					local keep = r.extra
					r = rectAlong(pc.a, pc.dir, math.min(pu1, u1), u1, acrossOf(pc, r) / 2)
					r.extra = keep
				end
			end
			local x0, x1, z0, z1 = r.x0, r.x1, r.z0, r.z1
			-- (sec.crumble: el pilar se cae al vacío poco después de dejarlo)
			-- (06/11/2026) y si no, SE FORMA al acercarse: sube de abajo con
			-- la losa (antes estaba hecha de lejos y delataba por dónde iba el
			-- camino: el dueño, "se puede ver demasiado de lo que va a pasar")
			local fall = pc.sec.crumble and { Anim = "drop", At = r3(pc.t1 + 0.7), Duration = 1.8, Easing = "in" }
				or { Anim = "slide", From = { 0, -16, 0 }, Area = 66, Spread = 26, Easing = "out" } -- (más cerca: ver Kit.FORMS)
			-- (sin camino crema encima, la meseta ES lo que se pisa: a la altura
			-- del camino, para que la línea no flote ni se hunda al pasar)
			local top = pc.level - (((pc.sec.route or {}).style == "none") and 0 or 0.3)
			local cap, body = M.cap or { 152, 210, 118 }, M.body or { 232, 154, 120 }
			if M.style == "pillars" then
				mesaPillars(pc, M, r, top, cap, body, pc.level - SINK, fall)
			elseif M.style == "island" then
				mesaIsland(pc, M, r, top, cap, body, fall)
			elseif M.style == "wall" then
				L.block("Muralla", x0, x1, z0, z1, top, cap, body, pc.level - SINK, nil, fall)
				mesaWall(pc, M, r, top, fall)
			else
				L.block("Meseta", x0, x1, z0, z1, top, cap, body, pc.level - SINK, nil, fall)
				--[[
					(11/11/2026) M.strata: el acantilado con ESTRATOS: repisas de
					roca que sobresalen a distintas alturas, de tonos hermanos.
					Una pared lisa de 70 studs se ve de prueba; con capas se lee
					como roca. Es decorado (va por fuera de lo sólido).
				]]
				if M.strata then
					local cx, cz, sx, sz = (x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0
					for i, st in ipairs({ { 2.6, 1.4, 0.7, 1.08 }, { 9, 2.2, 1.1, 0.9 }, { 19, 3, 1.6, 1.05 }, { 33, 4, 2.2, 0.86 } }) do
						L.part({ n = "Estrato", p = V(cx, top - st[1] - st[2] / 2, cz), s = V(sx + st[3] * 2, st[2], sz + st[3] * 2), c = shade3(body, st[4]), a = table.clone(fall) })
					end
				end
			end
		end
		L.lap("mesetas")
	end
	-- Una terraza a un lado del camino. look = { cap, body, top (altura), water? }
	--[[
		(06/11/2026) Cada terraza queda apuntada en L.terraces (para pintar
		en ella los % y los sellos de corona) y puede SURGIR al acercarse la
		línea: look.anim, o L.ambientAnim si el cuaderno lo pone (lo mismo
		para Props.place / Props.shape). El dueño: "que todo se vaya generando
		a medida que pasamos". L.RISE_NEAR es la de siempre.
	]]
	L.terraces = {}
	L.RISE_NEAR = { Anim = "rise", Area = 96, Spread = 44, Easing = "back" } -- (más cerca: ver Kit.FORMS)
	function L.terrace(center, sx, sz, top, look)
		local x0, x1, z0, z1 = center.X - sx / 2, center.X + sx / 2, center.Z - sz / 2, center.Z + sz / 2
		-- (solo look.anim: la terraza en sí no sube con L.ambientAnim; lo que
		-- lleva encima sí. Si subiera, los % y sellos pintados flotarían)
		local anim = look.anim
		local bottom = top - (look.depth or 60)
		L.block("Terraza", x0, x1, z0, z1, top, look.cap, look.body, bottom, nil, anim and table.clone(anim) or nil)
		-- (look.strata o L.terraceStrata: repisas de roca en su acantilado, como las mesetas)
		if look.strata or L.terraceStrata then
			for _, st in ipairs({ { 3, 1.6, 0.8, 1.07 }, { 11, 2.4, 1.3, 0.9 }, { 24, 3.2, 1.9, 1.04 } }) do
				if top - st[1] - st[2] > bottom then
					L.part({ n = "Estrato", p = V(center.X, top - st[1] - st[2] / 2, center.Z), s = V(sx + st[3] * 2, st[2], sz + st[3] * 2),
						c = { math.min(255, math.floor(look.body[1] * st[4] + 0.5)), math.min(255, math.floor(look.body[2] * st[4] + 0.5)), math.min(255, math.floor(look.body[3] * st[4] + 0.5)) }, a = anim and table.clone(anim) or nil })
				end
			end
		end
		table.insert(L.terraces, { x0 = x0, x1 = x1, z0 = z0, z1 = z1, top = top, bottom = bottom, cap = look.cap, body = look.body, anim = anim, c = center })
		L.count("terrazas")
	end
	-- ¿Cabe una terraza aquí sin pisar el camino ni tapar la cámara?
	function L.terraceFits(center, sx, sz, margin)
		local m = margin or 4
		for _, g in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 }, { 0, 0 } }) do
			local q = center + V(g[1] * sx / 2, 0, g[2] * sz / 2)
			if not L.clearOfRoad(q.X, q.Z, m + 4) then
				return false
			end
		end
		local hx, hz = sx / 2 + m + 4, sz / 2 + m + 4
		for _, r in ipairs(rects) do
			if r.x1 > center.X - hx and r.x0 < center.X + hx and r.z1 > center.Z - hz and r.z0 < center.Z + hz then
				return false
			end
		end
		return true
	end
	--[[
		UNA PIRÁMIDE de cuatro cuñas de esquina (CornerWedge): conos de pino,
		picos de montaña, tejados. Devuelve las piezas (para un model). El pico
		de una CornerWedge está en su esquina (+X, -Z): cada cuarto se gira 90°
		y se corre hacia dentro para que los cuatro picos se junten en el centro
		(probado en Studio el 05/11/2026).
	]]
	function L.pyramidParts(name, base, w, h, color, yaw)
		local parts = {}
		for k = 0, 3 do
			local deg = k * 90 + (yaw or 0)
			local ry = math.rad(deg)
			local lx, lz = -w / 4, w / 4
			local off = V(lx * math.cos(ry) + lz * math.sin(ry), h / 2, -lx * math.sin(ry) + lz * math.cos(ry))
			table.insert(parts, { n = name, shape = "CornerWedge", p = base + off, s = V(w / 2, h, w / 2), r = { 0, deg, 0 }, c = color })
		end
		return parts
	end

	--[[
		EL FINAL: UN TÚNEL DE ARCOS (v2, 06/11/2026). La 1ª versión (una
		montaña de bloques con una boca) al dueño le pareció "horrible, muy
		mal diseñada". Ahora: la senda sigue recta y pasa por una hilera de
		ARCOS octogonales (pilares, esquinas en chaflán y dintel) que se
		levantan uno tras otro según llega la línea; los primeros, más grandes
		(una boca que embudo), con un filo de luz del color de la línea en uno
		de cada dos; al fondo, una LUZ blanca por la que la línea se va (el
		juego la deja seguir: LineClient, play.outro). Sin techo: la cámara,
		desde arriba, ve a la línea alejarse entre los arcos.
		o = { stone, inner, path, rim, light, count, gap, width, height }.
	]]
	function L.tunnel(o)
		o = o or {}
		local d = finishDir
		local n = V(-d.Z, 0, d.X)
		local y = levelAt(trace.t)
		local COUNT = o.count or 15
		local GAP = o.gap or 9
		local W = o.width or 13 -- el hueco por dentro
		local H = o.height or 12
		local stone = o.stone or { 236, 226, 246 }
		local inner = o.inner or mix(stone, 0.25, { 60, 50, 80 })
		local rim = o.rim or { 255, 214, 120 }
		local mouth = finishPos + d * 6
		-- un bloque orientado: a lo largo de d (len), de lado (w), de alto (h)
		local function oriented(len, w, h)
			return d.X ~= 0 and V(len, h, w) or V(w, h, len)
		end
		-- girar alrededor del eje del túnel (para los chaflanes)
		local function roll(deg)
			return d.X ~= 0 and { deg, 0, 0 } or { 0, 0, deg }
		end
		-- la meta, donde empieza la hilera (entrar es ganar)
		local mc = finishPos + d * 3
		L.part({ n = "Meta", p = V(mc.X, y + 1, mc.Z), s = oriented(6, WIDTH - 1, 2), c = { 255, 210, 120 }, m = "Neon", tr = 0.4, a = { Finish = true } })
		-- la senda sigue, sobre su base, hasta la luz
		local LEN = COUNT * GAP + 30
		local sc = mouth + d * (LEN / 2 - 6)
		L.part({ n = "Senda", p = V(sc.X, y - 0.3, sc.Z), s = oriented(LEN + 12, WIDTH, 0.6), c = o.path or { 255, 250, 240 } })
		L.part({ n = "Base", p = V(sc.X, y - 0.6 - 15, sc.Z), s = oriented(LEN + 12, W + 1, 30), c = inner })
		for k = 0, COUNT - 1 do
			local along = k * GAP
			local grow = 1 + math.max(0, 3 - k) * 0.14 -- los primeros, más grandes
			local w, h = W * grow, H * grow
			local c = mouth + d * along
			local tone = (k % 2 == 0) and stone or mix(stone, 0.12, { 40, 30, 60 })
			local parts = {}
			local P = 2.2 * grow -- grosor del pilar
			for _, sgn in ipairs({ -1, 1 }) do
				local q = c + n * (sgn * (w / 2 + P / 2))
				table.insert(parts, { n = "Pilar", p = V(q.X, y + h * 0.42, q.Z), s = oriented(P, P, h * 0.84), c = tone })
				-- el chaflán de la esquina
				local cq = c + n * (sgn * (w / 2 - P * 0.15))
				table.insert(parts, { n = "Chaflan", p = V(cq.X, y + h * 0.88, cq.Z), s = oriented(P, P * 1.9, P), r = roll(sgn * 45), c = tone })
				table.insert(parts, { n = "Basa", p = V(q.X, y + 0.5, q.Z), s = oriented(P * 1.35, P * 1.35, 1), c = inner })
			end
			table.insert(parts, { n = "Dintel", p = V(c.X, y + h + P * 0.2, c.Z), s = oriented(P, w * 0.8, P), c = tone })
			if k % 2 == 0 then
				-- el filo de luz por dentro del arco
				for _, sgn in ipairs({ -1, 1 }) do
					local q = c + n * (sgn * (w / 2 - 0.15))
					table.insert(parts, { n = "Filo", p = V(q.X, y + h * 0.42, q.Z), s = oriented(P * 0.5, 0.3, h * 0.84), c = rim, m = "Neon" })
				end
				table.insert(parts, { n = "Filo", p = V(c.X, y + h + P * 0.2 - P / 2 - 0.15, c.Z), s = oriented(P * 0.5, w * 0.8, 0.3), c = rim, m = "Neon" })
			end
			-- cada arco CRECE en su sitio, uno tras otro, poco antes de que llegue
			-- la línea (por TIEMPO, no por cercanía: así no se deshace cuando la
			-- línea se va por el túnel; y crece desde su centro: no atraviesa el
			-- suelo, que al dueño "se ve cuando traspasan el suelo")
			L.model("Arco", { Anim = "grow", At = r3(trace.t - 3 + k * 0.09), Duration = 0.55, Easing = "back" }, parts)
			-- una luz en el suelo entre arcos, que late
			local g = c + d * (GAP / 2)
			L.part({ n = "Luz", p = V(g.X, y + 0.05, g.Z), s = oriented(1.2, WIDTH * 0.7, 0.1), c = o.light or rim, m = "Neon", tr = 0.3,
				a = { Anim = "pulse", At = r3(beat(END_BEAT - 16)) } })
		end
		-- al fondo, la luz por la que se va la línea
		local endC = mouth + d * (COUNT * GAP + 4)
		L.part({ n = "LuzDelFondo", p = V(endC.X, y + H * 0.55, endC.Z), s = oriented(1, W * 1.6, H * 1.4), c = { 255, 252, 244 }, m = "Neon", tr = 0.05,
			a = { Anim = "appear", At = r3(trace.t - 1.4), Duration = 1 } })
		L.part({ n = "Celebracion", p = V(mouth.X, y + 3, mouth.Z), s = V(18, 2, 18), c = { 255, 214, 70 }, m = "Neon", tr = 0.35, a = { Emit = "celebration", At = r3(beat(END_BEAT - 3)), Duration = 6 } })
		L.count("tunel")
	end

	function L.backdrop()
		local cx, cz = 0, 0
		for _, r in ipairs(rects) do
			cx += (r.x0 + r.x1) / 2
			cz += (r.z0 + r.z1) / 2
		end
		cx, cz = cx / #rects, cz / #rects
		local span = 0
		for _, r in ipairs(rects) do
			span = math.max(span, math.abs(r.x0 - cx), math.abs(r.x1 - cx), math.abs(r.z0 - cz), math.abs(r.z1 - cz))
		end
		local R = span + 500
		-- (cerca: a mucha distancia la bruma lo vuelve del azul del cielo)
		local low = -DEPTH - DROP * #FALLS - 150
		--[[
			El CIELO que se ve arriba: un pasillo de paredes altas a los dos
			lados del recorrido (a 420 studs) y en las dos puntas. Lejos, la
			bruma de Roblox tira al azul del cielo; a esta distancia manda el
			color de la pared, que Stage pinta del color de cada momento.
		]]
		if #heads == 0 then
			local d = 0
			while d < TOTAL + 1400 do
				local pos = L.routeAt(math.min(d, TOTAL))
				for _, sgn in ipairs({ -1, 1 }) do
					local c = pos + diag * 500 + DN * (sgn * 420)
					L.part({ n = "Fondo", p = V(c.X, low + 450, c.Z), r = { 0, -45, 0 }, s = V(2048, 900, 2), c = { 252, 208, 174 }, a = { Backdrop = true } })
				end
				d += 1300
			end
		else
			--[[
				Con cambios de rumbo: paredes más cortas (700) a los lados del
				rumbo de cada tramo, y solo donde no tapan ni cortan el camino
				(ninguna parte del recorrido a menos de 300 de la pared).
			]]
			local samples = {}
			L.walk(40, 0, TOTAL, function(pos)
				table.insert(samples, pos)
			end)
			local function clear(c, along, half)
				for _, q in ipairs(samples) do
					local rel = q - c
					local u = math.clamp(rel:Dot(along), -half, half)
					if (rel - along * u).Magnitude < 300 then
						return false
					end
				end
				return true
			end
			local d = 0
			while d < TOTAL + 700 do
				local pos, _, t = L.routeAt(math.min(d, TOTAL))
				local head, side = L.headAt(t), L.sideAt(t)
				local yaw = math.deg(math.atan2(-head.Z, head.X))
				for _, sgn in ipairs({ -1, 1 }) do
					local c = pos + side * (sgn * 420)
					if clear(c, head, 350) then
						L.part({ n = "Fondo", p = V(c.X, low + 450, c.Z), r = { 0, yaw, 0 }, s = V(700, 900, 2), c = { 252, 208, 174 }, a = { Backdrop = true } })
					end
				end
				d += 600
			end
		end
		for _, e in ipairs({ { V(0, 0, 0), -1, 0 }, { finishPos, 1, trace.t } }) do
			local head = L.headAt(e[3])
			local c = e[1] + head * (e[2] * 420)
			local yaw = math.deg(math.atan2(-head.Z, head.X)) + 90
			L.part({ n = "Fondo", p = V(c.X, low + 450, c.Z), r = { 0, yaw, 0 }, s = V(1000, 900, 2), c = { 252, 208, 174 }, a = { Backdrop = true } })
		end
		-- el plano de abajo, en baldosas de 2048 (lo más grande que admite Roblox)
		local n = math.ceil(2 * R / 2048)
		for i = 0, n - 1 do
			for j = 0, n - 1 do
				L.part({ n = "Fondo", p = V(cx - R + (i + 0.5) * 2048, low, cz - R + (j + 0.5) * 2048), s = V(2048, 2, 2048), c = { 252, 208, 174 }, a = { Backdrop = true } })
			end
		end
		-- y un anillo de paredes lejanas
		local count = math.max(8, math.ceil(2 * math.pi * R / 1900))
		for k = 0, count - 1 do
			local ang = 2 * math.pi * k / count
			L.part({ n = "Fondo", p = V(cx + math.sin(ang) * R, low + 450, cz + math.cos(ang) * R), r = { 0, math.deg(ang), 0 }, s = V(2048, 900, 2), c = { 252, 208, 174 }, a = { Backdrop = true } })
		end
	end

	L.lap("trazo y tramos")
	return L
end

return Kit
