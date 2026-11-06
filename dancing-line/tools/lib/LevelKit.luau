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
		return { Anim = "rise", Area = 80, Spread = 30, Easing = "back" }
	end,
	float = function()
		return { Anim = "slide", From = { 0, -6, 0 }, Area = 80, Spread = 30, Easing = "out" }
	end,
	side = function(DN, sideSign)
		return { Anim = "slide", From = { DN.X * 12 * sideSign, 2, DN.Z * 12 * sideSign }, Area = 80, Spread = 30, Easing = "back" }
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
	local function levelAt(t)
		local y = 0
		for _, fb in ipairs(FALLS) do
			if t >= beat(fb) then
				y -= DROP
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
				table.insert(pieces, {
					a = a.pos, b = b.pos, dir = (b.pos - a.pos).Unit, t0 = a.t, t1 = b.t,
					level = levelAt((a.t + b.t) / 2), startKind = a.kind, endKind = b.kind,
				})
			end
		end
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
		local back = pc.startKind == "start" and HALF or (pc.startKind == "edge" and 6 or (pc.startKind == "gapEnd" and 0 or -HALF))
		local front = pc.endKind == "turn" and HALF or ((pc.endKind == "edge" or pc.endKind == "gapStart") and 0 or (spec.tail or 20))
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

	-- ¿Hay camino aquí? (cubos de 48 studs)
	local BUCKET = 48
	local buckets = {}
	local function bkey(i, j)
		return i * 100000 + j
	end
	L.bkey = bkey
	for _, r in ipairs(rects) do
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
			L.frameKey(k)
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
	function L.route()
		local TILE = 8
		for pi, pc in ipairs(pieces) do
			local s = pc.sec
			local rs = s.route or {}
			if pc.bridge then
				rs = { style = "planks", tile = pc.bridge.tile or { { 222, 168, 112 }, { 210, 156, 102 } }, mat = "WoodPlanks", thick = 0.8 }
			end
			local len = (pc.rb - pc.ra).Magnitude
			local n = math.max(1, math.floor(len / TILE + 0.5))
			local step = len / n
			for k = 0, n - 1 do
				local c = pc.ra + pc.dir * ((k + 0.5) * step)
				local function size(h)
					return pc.dir.X ~= 0 and V(step, h, WIDTH) or V(WIDTH, h, step)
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
					L.part({ n = "Camino", p = V(c.X, pc.level - 0.3, c.Z), s = size(0.6), c = rs.color or { 253, 242, 224 }, m = "SmoothPlastic", a = a })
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
		-- Postes con cuerda a los lados de los puentes.
		for _, pc in ipairs(pieces) do
			if pc.bridge then
				local normal = V(-pc.dir.Z, 0, pc.dir.X)
				local len = (pc.rb - pc.ra).Magnitude
				for d = 0, len, 6 do
					for _, sgn in ipairs({ -1, 1 }) do
						local q = pc.ra + pc.dir * d + normal * (sgn * (HALF + 0.3))
						L.part({ n = "Poste", p = V(q.X, pc.level + 0.6, q.Z), s = V(0.5, 2.6, 0.5), c = { 176, 120, 82 }, a = L.formOf(pc.sec, sgn, pc.t0) })
					end
				end
			end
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
			L.marker("Cielo", s.b, s.fog, { SkyKey = true, At = r3(beat(s.b)), Fog = s.fog, Ambient = s.ambient, Blend = r3(s.blend), Bloom = s.bloom, Saturation = s.sat, Clock = s.clock })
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
		assert(gotD == #real.diamonds and gotC == #real.crowns, "y lo recoge todo")
		local function report(name, moved)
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
				Run.advance(good, s.t, tapTimes)
				print(string.format("      la buena iba en (%.1f, %.1f) y=%.1f hacia %s; esta, hacia %s", good.pos.X, good.pos.Z, good.y, tostring(good.dir), tostring(s.dir)))
				local list = {}
				for i, tk in ipairs(moved) do
					if tk > s.t - 6 and tk < s.t + 0.5 then
						table.insert(list, string.format("%.2f(golpe %.2f; buena %.2f)", tk, (tk - OFFSET) / P, ((tapTimes[i] or 0) - OFFSET) / P))
					end
				end
				print("      toques cerca: " .. table.concat(list, "  "))
			end
			return s.over == "meta"
		end
		local allOk = true
		for _, shift in ipairs(opts.shifts or { -0.1, -0.05, 0.05, 0.1 }) do
			local moved = {}
			for _, t in ipairs(tapTimes) do
				table.insert(moved, t + shift)
			end
			allOk = report(string.format("tocando %+.2f s", shift), moved) and allOk
		end
		-- Un jugador de verdad: mira el camino y toca en cada esquina con un
		-- error al azar en cada toque.
		local err = opts.error or 0.1
		local corners = {}
		for k, t in ipairs(tapTimes) do
			corners[k] = L.at(t)
		end
		for trial = 1, opts.players or 8 do
			local s = Run.new(real)
			local taps = {}
			for k = 1, #tapTimes do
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
			allOk = report(string.format("jugador %d (+-%.2f s por toque)", trial, err), taps) and allOk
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
		local tr = freeTerrace(crownPos, 80, 10)
		local a = { Emblem = { r3(crownPos.X), r3(crownPos.Y), r3(crownPos.Z) } }
		if tr then
			clearTop(tr)
			local w = math.min(math.min(tr.x1 - tr.x0, tr.z1 - tr.z0) * 0.8, 18)
			L.part({ n = "SelloCorona", p = V((tr.x0 + tr.x1) / 2, tr.top + 0.05, (tr.z0 + tr.z1) / 2), r = { 0, readYaw(L.headAt(t)), 0 }, s = V(w, 0.06, w), c = tr.cap, tr = 1,
				a = appearWith(tr, a) })
		else
			local p = L.besideRoad(crownPos, 1, 5, 0.2) or crownPos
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
		local meta = { audioId = info.audio, bpm = BPM, firstBeatOffset = OFFSET, length = info.length, name = info.name, studsPerBeat = SPB, theme = info.theme, updated = 0 }
		local lines = { "--[[" }
		for _, h in ipairs(info.header or {}) do
			table.insert(lines, "\t" .. h)
		end
		table.insert(lines, "]]")
		table.insert(lines, "")
		table.insert(lines, "return {")
		local fields = {
			{ "audioId", info.audio }, { "bpm", BPM }, { "cover", info.cover }, { "credits", info.credits },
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
		local path = "src/ReplicatedStorage/DancingLine/Levels/" .. spec.id .. ".luau"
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
	function L.mesas(opts)
		opts = opts or {}
		local SINK = opts.sink or 70
		L.SINK = SINK
		for _, pc in ipairs(pieces) do
			local M = pc.sec.mesa or {}
			if M.style == "lake" or pc.bridge then
				continue
			end
			local MW = M.width or 14
			local extra = (MW - WIDTH) / 2
			local r = pc.rect
			local x0, x1, z0, z1 = r.x0, r.x1, r.z0, r.z1
			-- a lo ancho, siempre; a lo largo, en las esquinas (no en el borde
			-- de una caída: ahí la meseta acaba en seco)
			local backX = (pc.startKind ~= "edge" and pc.startKind ~= "gapEnd") and extra or 0
			local frontX = (pc.endKind ~= "edge" and pc.endKind ~= "gapStart") and extra or 0
			if pc.dir.X ~= 0 then
				z0, z1 = z0 - extra, z1 + extra
				if pc.dir.X > 0 then x0, x1 = x0 - backX, x1 + frontX else x0, x1 = x0 - frontX, x1 + backX end
			else
				x0, x1 = x0 - extra, x1 + extra
				if pc.dir.Z > 0 then z0, z1 = z0 - backX, z1 + frontX else z0, z1 = z0 - frontX, z1 + backX end
			end
			-- (sec.crumble: el pilar se cae al vacío poco después de dejarlo)
			-- (06/11/2026) y si no, SE FORMA al acercarse: sube de abajo con
			-- la losa (antes estaba hecha de lejos y delataba por dónde iba el
			-- camino: el dueño, "se puede ver demasiado de lo que va a pasar")
			local fall = pc.sec.crumble and { Anim = "drop", At = r3(pc.t1 + 0.7), Duration = 1.8, Easing = "in" }
				or { Anim = "slide", From = { 0, -30, 0 }, Area = 140, Spread = 50, Easing = "out" }
			L.block("Meseta", x0, x1, z0, z1, pc.level - 0.3, M.cap or { 152, 210, 118 }, M.body or { 232, 154, 120 }, pc.level - SINK, nil, fall)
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
	L.RISE_NEAR = { Anim = "rise", Area = 150, Spread = 70, Easing = "back" }
	function L.terrace(center, sx, sz, top, look)
		local x0, x1, z0, z1 = center.X - sx / 2, center.X + sx / 2, center.Z - sz / 2, center.Z + sz / 2
		-- (solo look.anim: la terraza en sí no sube con L.ambientAnim; lo que
		-- lleva encima sí. Si subiera, los % y sellos pintados flotarían)
		local anim = look.anim
		local bottom = top - (look.depth or 60)
		L.block("Terraza", x0, x1, z0, z1, top, look.cap, look.body, bottom, nil, anim and table.clone(anim) or nil)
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
