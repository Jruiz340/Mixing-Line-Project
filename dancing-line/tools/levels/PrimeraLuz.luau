--[[
	PRIMERA LUZ — cómo se armó el primer nivel del juego (04-05/11/2026).

	Este script NO es parte del juego: es el cuaderno de quien hizo el nivel.
	Coloca a mano, con números, cada pieza y lo escribe en
	src/ReplicatedStorage/DancingLine/Levels/PrimeraLuz.luau (DATOS: se juega
	como cualquier nivel y se puede copiar al editor). Nada corre al jugar.

	SEGUNDA VERSIÓN (05/11/2026). El dueño, tras jugar la primera: "entorno
	ultra simple y repetitivo, parece un sector de prueba; un camino
	predecible que ni se va formando; la gravedad demasiado fuerte; la
	velocidad hiper lenta". Comparado con el informe y sus capturas, lo que
	faltaba y ahora está:
	  - EL CAMINO ES UNA PIEZA DISEÑADA, no una franja de baldosas: una losa
	    gruesa por tramo (sin solaparse en las esquinas), de un material por
	    sección (piedra de noche, MUELLE de tablas sobre el lago al alba,
	    arenisca entre setos en los campos, mármol con latón en el huerto),
	    con paredes del estilo de cada sección.
	  - EL CAMINO SE FORMA delante de ti, de un modo distinto en cada
	    sección: sube del suelo, cae del cielo, cae desde muy alto en las
	    terrazas, llega de los lados.
	  - ESCENAS COMPUESTAS por capas (cerca, medio, fondo) pegadas al camino,
	    distintas en cada sección, y montañas al fondo que enmarcan.
	  - Velocidad 24,5 studs/s (antes 14) y la gravedad nueva (Run, 60).
	Y tras ver cuadro a cuadro el VIDEO del original que mandó el dueño:
	  - Camino ESTRECHO (8) y ELEVADO, sin paredes (eran un pasillo).
	  - TERRENO ESCULPIDO en terrazas, mesetas y cañones a su alrededor (4c),
	    con el agua del lago en las celdas (acaba en la cascada).
	  - Cámara más alta y empinada; la noche, azul y legible, no negra.

	LA CANCIÓN: "Early Morning Uplift (c)" (KPM Main Series, cortesía de APM
	Music; Creator Store 9045830879). Medida en Studio sin darle a Probar:
	105,00 BPM, primer golpe a 0,168 s. Por compases: entrada tranquila
	0-11, crece 12-23, casi silencio 24-25 (la respiración), segundo acto
	luminoso 26-49, se apaga 50-52.

	LAS SECCIONES (cada cambio de la canción, un cambio que se ve):
	  1. NOCHE (compases 0-11): el bosque de faroles. Losas de pizarra que
	     SUBEN del suelo, muro de piedra con musgo, pinos en tres capas,
	     faroles que se encienden al pasar, piedras que surgen en cada
	     golpe, luciérnagas, el campamento de la salida, la luna.
	  2. ALBA (12-23): el lago. Un MUELLE de tablas sobre el agua cuyas
	     tablas CAEN del cielo a su sitio, con pilotes, barandilla, nenúfares,
	     juncos, islotes con pino, y farolillos que flotan en el agua y
	     DESPEGAN al cielo cuando se vuelve rosa. Cuatro seguidos al final.
	  3. LA RESPIRACIÓN (24-25): el lago se derrama en cascada; la línea cae
	     por dos terrazas cuyas losas bajan desde muy alto; una bandada.
	  4. AMANECER (26-37): los campos dorados. Arenisca entre setos, trigo a
	     los lados que se mece, vallas, pacas, espantapájaros, faroles que
	     LATEN, estandartes que brotan en cada frase, el molino y el sol.
	  5. MAÑANA (38-49): el huerto. Mármol con filete de latón, frutales en
	     hileras, jardineras, guirnaldas de luces y arcos que se levantan.
	  6. LA META: puerta de nogal y latón, plaza y celebración.

	DIFICULTAD: el primer nivel. 86 toques en 1:55, siempre en el golpe;
	ráfaga máxima de 4, anunciada; camino de 8; coronas al 24/53/89 % y un
	corazón al 75 %; 10 diamantes (uno se coge cayendo). Marcadores 10-90 %
	pintados en el suelo.

	Uso, desde dancing-line:   lune run tools/levels/PrimeraLuz
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local Vector3 = roblox.Vector3

local function loadModule(path)
	local source = fs.readFile(path)
	local chunk = luau.load(source, { debugName = path, environment = { Vector3 = Vector3 } })
	return chunk()
end
local Run = loadModule("src/ReplicatedStorage/DancingLine/Run.luau")

local T0 = os.clock()
local function lap(label)
	print(string.format("[%.1f s] %s", os.clock() - T0, label))
end
local function V(x, y, z)
	return Vector3.new(x, y, z)
end

----------------------------------------------------------------------
-- La canción y el ritmo
----------------------------------------------------------------------

local AUDIO = "rbxassetid://9045830879"
local BPM = 105
local OFFSET = 0.168
local SPB = 14 -- studs por golpe (24,5 studs/s)
local P = 60 / BPM
local SPEED = SPB * BPM / 60
local function beat(b)
	return OFFSET + b * P
end

-- (05/11/2026, tras ver el original: su camino es una franja estrecha y
-- elevada, ~1,6 veces la línea; aquí 8 = 2,9 veces, para que el primer
-- nivel perdone 0,1 s de toque.)
local WIDTH = 8
local HALF = WIDTH / 2
local DEPTH = 3 -- lo que sobresale la losa del suelo

--[[
	Las secciones: material y colores de la losa, de la pared, y cómo se
	FORMA el camino (form: rise = sube del suelo; drop = cae del cielo;
	fall = cae desde muy alto; side = llega de los lados).
]]
local SECTIONS = {
	{ id = "noche", b0 = -10, b1 = 48, form = "rise",
		tile = { { 108, 114, 134 }, { 96, 102, 124 } }, tileMat = "Slate", thick = DEPTH,
		wall = { 78, 82, 96 }, wallMat = "Cobblestone", wallH = 1.2, cap = { 64, 86, 64 }, capMat = "Grass" },
	{ id = "alba", b0 = 48, b1 = 96, form = "float",
		tile = { { 150, 108, 72 }, { 136, 96, 62 } }, tileMat = "WoodPlanks", thick = 0.8,
		wall = { 112, 78, 52 }, wallMat = "WoodPlanks", wallH = 1.1, cap = { 140, 102, 68 }, capMat = "WoodPlanks" },
	{ id = "caida", b0 = 96, b1 = 104, form = "rise",
		tile = { { 150, 140, 128 }, { 138, 128, 116 } }, tileMat = "Slate", thick = DEPTH,
		wall = { 112, 104, 96 }, wallMat = "Slate", wallH = 1.2 },
	{ id = "amanecer", b0 = 104, b1 = 152, form = "rise",
		tile = { { 222, 196, 154 }, { 208, 182, 140 } }, tileMat = "Sandstone", thick = DEPTH,
		wall = { 72, 98, 58 }, wallMat = "Grass", wallH = 1.5 },
	{ id = "manana", b0 = 152, b1 = 400, form = "side",
		tile = { { 232, 222, 200 }, { 218, 206, 182 } }, tileMat = "Marble", thick = DEPTH,
		wall = { 214, 206, 190 }, wallMat = "Marble", wallH = 1.1, cap = { 217, 164, 65 }, capMat = "Metal" },
}
local function sectionAt(t)
	local b = (t - OFFSET) / P
	for i, s in ipairs(SECTIONS) do
		if b < s.b1 then
			return s, i
		end
	end
	return SECTIONS[#SECTIONS], #SECTIONS
end

-- LOS TOQUES, en golpes. Cada uno gira 90 grados alternando.
local TAPS = {}
local function add(list)
	for _, b in ipairs(list) do
		table.insert(TAPS, b)
	end
end
add({ 8, 16, 20, 24, 28, 32, 36, 40, 44 }) -- noche: uno por compás
for b = 48, 82, 2 do -- alba: cada dos golpes
	add({ b })
end
add({ 84, 85, 86, 87, 88, 90, 92 }) -- y cuatro seguidos
for k = 0, 5 do -- amanecer: frases (0, 2, 4, 6)
	local b = 104 + k * 8
	add({ b, b + 2, b + 4, b + 6 })
end
for k = 0, 4 do -- mañana: frases (0, 2, 4, 5, 6)
	local b = 152 + k * 8
	add({ b, b + 2, b + 4, b + 5, b + 6 })
end
add({ 192, 194, 196 })

local END_BEAT = 202
local DROP = 10
local FALLS = { 97, 100.5 }

local tapTimes = {}
for _, b in ipairs(TAPS) do
	table.insert(tapTimes, beat(b))
end
for i = 2, #tapTimes do
	assert(tapTimes[i] > tapTimes[i - 1], "los toques van en orden: " .. i)
end
local function levelAt(t)
	local y = 0
	for _, fb in ipairs(FALLS) do
		if t >= beat(fb) then
			y -= DROP
		end
	end
	return y
end

----------------------------------------------------------------------
-- 1. El trazo (en planta las caídas no cambian nada)
----------------------------------------------------------------------

local function baseWorld()
	return {
		start = { x = 0, z = 0, y = 1, dir = V(1, 0, 0) },
		finishes = {}, speed = SPEED,
		floors = { { x0 = -1e5, x1 = 1e5, z0 = -1e5, z1 = 1e5, y = 0, y0 = -1 } },
		solids = {}, turns = {}, turnTimes = {}, boosts = {}, jumps = {}, times = {},
		diamonds = {}, crowns = {}, hearts = {}, deathY = -1000,
	}
end
local world = baseWorld()
local trace = Run.new(world)
Run.advance(trace, beat(END_BEAT), tapTimes)
assert(not trace.over, "el trazo no se acaba antes de tiempo")
local finishPos, finishDir = trace.pos, trace.dir
for _, fb in ipairs(FALLS) do
	for _, t in ipairs(tapTimes) do
		assert(not (t > beat(fb) - P * 0.6 and t < beat(fb) + P * 1.6), "toque pegado a una caida " .. fb)
	end
end

-- La planta como lista de puntos (con su tiempo) y la línea por longitud.
local pts = {}
for _, p in ipairs(trace.path) do
	table.insert(pts, { pos = p.pos, t = p.t, kind = p.kind })
end
table.insert(pts, { pos = finishPos, t = trace.t, kind = "end" })
local cum = { 0 }
for i = 2, #pts do
	cum[i] = cum[i - 1] + (pts[i].pos - pts[i - 1].pos).Magnitude
end
local TOTAL = cum[#cum]
-- Dónde está la línea a una distancia del inicio: posición, dirección, tiempo.
local function routeAt(d)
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
local function at(t)
	local s = Run.new(world)
	Run.advance(s, t, tapTimes)
	return s.pos, s.dir
end
local diag = V(1, 0, 1).Unit
local DN = V(1, 0, -1).Unit -- de lado a la diagonal

-- Las caídas: en qué eje va el tramo recto y dónde está cada borde.
local fallDir
do
	local _, d = at(beat(FALLS[1]))
	fallDir = d
end
local fallEdges = {}
for i, fb in ipairs(FALLS) do
	fallEdges[i] = (at(beat(fb)))
end
local function along(p)
	return fallDir.X ~= 0 and p.X or p.Z
end
local FALL_SIGN = fallDir.X ~= 0 and fallDir.X or fallDir.Z

----------------------------------------------------------------------
-- 2. Los tramos y sus losas (rectángulos sin solaparse en las esquinas)
----------------------------------------------------------------------

-- Los tramos, partidos donde cambia la terraza.
local pieces = {}
for i = 1, #pts - 1 do
	local p, q = pts[i], pts[i + 1]
	local cuts = { { t = p.t, pos = p.pos, kind = p.kind } }
	for _, fb in ipairs(FALLS) do
		local tf = beat(fb)
		if tf > p.t and tf < q.t then
			table.insert(cuts, { t = tf, pos = p.pos:Lerp(q.pos, (tf - p.t) / (q.t - p.t)), kind = "edge" })
		end
	end
	table.insert(cuts, { t = q.t, pos = q.pos, kind = q.kind })
	for c = 1, #cuts - 1 do
		local a, b = cuts[c], cuts[c + 1]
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
end

-- El rectángulo de cada tramo: lo de delante y de detrás de sus puntas.
local rects = {}
for _, pc in ipairs(pieces) do
	local back = pc.startKind == "start" and HALF or (pc.startKind == "edge" and 6 or -HALF)
	local front = pc.endKind == "turn" and HALF or (pc.endKind == "edge" and 0 or 20)
	pc.back, pc.front = back, front
	local a = pc.a - pc.dir * back
	local b = pc.b + pc.dir * front
	pc.ra, pc.rb = a, b
	local r = {
		x0 = math.min(a.X, b.X) - (pc.dir.X == 0 and HALF or 0),
		x1 = math.max(a.X, b.X) + (pc.dir.X == 0 and HALF or 0),
		z0 = math.min(a.Z, b.Z) - (pc.dir.Z == 0 and HALF or 0),
		z1 = math.max(a.Z, b.Z) + (pc.dir.Z == 0 and HALF or 0),
		level = pc.level,
		sec = pc.sec,
	}
	pc.rect = r
	table.insert(rects, r)
end

-- Búsqueda rápida de "¿hay camino aquí?" (cubos de 48 studs).
local BUCKET = 48
local buckets = {}
local function bkey(i, j)
	return i * 100000 + j
end
for _, r in ipairs(rects) do
	for i = math.floor((r.x0 - 12) / BUCKET), math.floor((r.x1 + 12) / BUCKET) do
		for j = math.floor((r.z0 - 12) / BUCKET), math.floor((r.z1 + 12) / BUCKET) do
			local k = bkey(i, j)
			buckets[k] = buckets[k] or {}
			table.insert(buckets[k], r)
		end
	end
end
local function clearOfRoad(x, z, margin)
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
-- El borde real del camino junto a un punto, saliendo en diagonal.
local function besideRoad(pos, sgn, extra, margin)
	for d = 4, 60, 0.5 do
		local p = pos + DN * (sgn * d)
		if clearOfRoad(p.X, p.Z, margin or 1.2) then
			return pos + DN * (sgn * (d + (extra or 0))), d
		end
	end
	return nil
end

----------------------------------------------------------------------
-- 3. La cámara (decidida antes del decorado: nada se pone delante)
----------------------------------------------------------------------

-- (05/11/2026: más alta y empinada, como en el original: se ven las
-- terrazas de abajo y el camino que viene, no un pasillo.)
local CAM = {
	{ b = 0, fov = 58, offset = { -19, 27, -19 }, blend = 1 },
	{ b = 46, fov = 60, offset = { -22, 25, -22 }, blend = 3 },
	{ b = 92, fov = 70, offset = { -fallDir.X * 36 + (fallDir.X == 0 and -12 or 0), 36, -fallDir.Z * 36 + (fallDir.Z == 0 and -12 or 0) }, blend = 2.4 },
	{ b = 104, fov = 66, offset = { -21, 29, -21 }, blend = 0.9, shake = 0.25 },
	{ b = 106, fov = 62, offset = { -20, 28, -20 }, blend = 1.5, shake = 0 },
	{ b = 152, fov = 62, offset = { -22, 27, -18 }, blend = 2, roll = 2.5 },
	{ b = 190, fov = 60, offset = { -20, 27, -20 }, blend = 2, roll = 0 },
	{ b = 198, fov = 68, offset = { -30, 36, -30 }, blend = 2.4 },
}
local function camOffsetAt(t)
	local value = V(-19, 27, -19)
	for _, k in ipairs(CAM) do
		local at0, target = beat(k.b), V(k.offset[1], k.offset[2], k.offset[3])
		if t >= at0 + k.blend then
			value = target
		elseif t >= at0 then
			value = value:Lerp(target, (t - at0) / k.blend)
		end
	end
	return value
end
local sightNum = {}
do
	local s = Run.new(world)
	local t = 0
	while t < beat(END_BEAT) do
		Run.advance(s, t, tapTimes)
		local cam = s.pos + camOffsetAt(t)
		table.insert(sightNum, { cam.X, cam.Z, s.pos.X - cam.X, s.pos.Z - cam.Z })
		t += 0.4
	end
end
local function viewClear(p, r)
	local px, pz = p.X, p.Z
	local lim = (r + 4) * (r + 4)
	for _, s in ipairs(sightNum) do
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
lap("trazo, tramos y cámara")

----------------------------------------------------------------------
-- 4. Las piezas
----------------------------------------------------------------------

local objects = {}
local function r3(n)
	return math.floor(n * 1000 + 0.5) / 1000
end
local function part(t)
	local obj = {
		t = "part", shape = t.shape or "Block",
		p = { r3(t.p.X), r3(t.p.Y), r3(t.p.Z) }, r = t.r or { 0, 0, 0 },
		s = { r3(t.s.X), r3(t.s.Y), r3(t.s.Z) },
		c = t.c, m = t.m or "SmoothPlastic", tr = t.tr or 0, n = t.n, a = t.a,
	}
	table.insert(objects, obj)
	return obj
end
local function model(name, a, parts)
	local list = {}
	for _, t in ipairs(parts) do
		table.insert(list, {
			t = "part", shape = t.shape or "Block",
			p = { r3(t.p.X), r3(t.p.Y), r3(t.p.Z) }, r = t.r or { 0, 0, 0 },
			s = { r3(t.s.X), r3(t.s.Y), r3(t.s.Z) },
			c = t.c, m = t.m or "SmoothPlastic", tr = t.tr or 0, n = t.n,
		})
	end
	table.insert(objects, { t = "model", n = name, a = a, parts = list })
end
local function mix(c, k, to)
	to = to or { 255, 255, 255 }
	return { math.floor(c[1] + (to[1] - c[1]) * k + 0.5), math.floor(c[2] + (to[2] - c[2]) * k + 0.5), math.floor(c[3] + (to[3] - c[3]) * k + 0.5) }
end
local seed = 20261105
local function rnd()
	seed = (seed * 1103515245 + 12345) % 2147483648
	return seed / 2147483648
end
local function pick(list)
	return list[1 + math.floor(rnd() * #list)]
end
local counts = {}
local function count(name, n)
	counts[name] = (counts[name] or 0) + (n or 1)
end

-- Cómo se forma cada pieza del camino (la animación por cercanía).
local function formOf(sec, sideSign)
	if sec.form == "rise" then
		return { Anim = "rise", Area = 50, Spread = 22, Easing = "back" }
	elseif sec.form == "float" then
		-- (05/11/2026) el muelle SALE DEL AGUA, no cae del cielo (el dueño:
		-- "sale como del cielo y no de abajo, se ve mal")
		return { Anim = "slide", From = { 0, -6, 0 }, Area = 54, Spread = 24, Easing = "out" }
	elseif sec.form == "drop" then
		return { Anim = "slide", From = { 0, 16, 0 }, Area = 54, Spread = 24, Easing = "out" }
	elseif sec.form == "fall" then
		return { Anim = "slide", From = { 0, 34, 0 }, Area = 64, Spread = 26, Easing = "out" }
	else
		return { Anim = "slide", From = { DN.X * 12 * sideSign, 2, DN.Z * 12 * sideSign }, Area = 52, Spread = 22, Easing = "back" }
	end
end

-- 4a. LAS LOSAS: cada tramo en losas de 8 de largo, de todo el ancho.
local TILE_LEN = 8
local tileCount = 0
for pi, pc in ipairs(pieces) do
	local s = pc.sec
	local len = (pc.rb - pc.ra).Magnitude
	local n = math.max(1, math.floor(len / TILE_LEN + 0.5))
	local step = len / n
	for k = 0, n - 1 do
		local c = pc.ra + pc.dir * ((k + 0.5) * step)
		local light = ((pi + k) % 2 == 0)
		local size = pc.dir.X ~= 0 and V(step, s.thick, WIDTH) or V(WIDTH, s.thick, step)
		local a = formOf(s, (k % 2 == 0) and 1 or -1)
		a.Floor = true
		part({ n = "Losa", p = V(c.X, pc.level - s.thick / 2, c.Z), s = size, c = light and s.tile[1] or s.tile[2], m = s.tileMat, a = a })
		tileCount += 1
	end
end

-- 4b. SIN PAREDES (05/11/2026, tras ver el original con el dueño): el
-- camino es una losa estrecha y ELEVADA sobre el terreno, con sus cantos a
-- la vista; caerse es salirse de ella. Las paredes lo volvían un pasillo.
local wallCount = 0
lap("losas")

-- 4c. EL TERRENO ESCULPIDO. Lo que hace que el original "parezca un
-- nivel": el suelo no es un plano, son terrazas, mesetas y cañones a
-- distintas alturas, con el camino por encima. Celdas de 8 studs alrededor
-- del camino (hasta ~60-80 de su borde; más allá, el valle 24 más abajo),
-- con una altura que sale de un ruido suave (mesetas, no picos) y de la
-- sección: colinas de bosque de noche, el lecho del lago al alba, rocas en
-- la caída, bancales en los campos, prado con peñas en el huerto. Pegado
-- al camino, siempre llano (allí van los faroles, el trigo...). Lo que
-- taparía la cámara, no sube.
local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
for _, r in ipairs(rects) do
	minX, maxX = math.min(minX, r.x0), math.max(maxX, r.x1)
	minZ, maxZ = math.min(minZ, r.z0), math.max(maxZ, r.z1)
end
local CELL = 8
local SINK = 24 -- el fondo del valle, bajo cada terraza
local ZONE = 60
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
local function q2(x)
	return math.floor(x / 2 + 0.5) * 2
end
-- La losa más cercana a un punto: a qué distancia de su borde y su sección.
local function nearestRoad(x, z)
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

-- Los sitios del valle (molino y cabañas) se deciden ya: su terreno, llano.
local SITE_SPOTS = {}
for _, s in ipairs({ { 110, -1, 46, "molino" }, { 124, 1, 40, "cabana" }, { 140, -1, 44, "cabana" } }) do
	local pos = at(beat(s[1]))
	for far = s[3], s[3] + 40, 8 do
		local p = pos + DN * (s[2] * far)
		if clearOfRoad(p.X, p.Z, 12) and viewClear(p, 8) then
			table.insert(SITE_SPOTS, { p = p, kind = s[4] })
			break
		end
	end
end
local FLATS = { { x = 36, z = 30, r = 18 } } -- el campamento de la salida
for _, s in ipairs(SITE_SPOTS) do
	table.insert(FLATS, { x = s.p.X, z = s.p.Z, r = 13 })
end

local LOOK = {
	noche = { cap = { 66, 96, 76 }, body = { 74, 76, 90 }, bodyMat = "Slate" },
	caida = { cap = { 104, 134, 90 }, body = { 110, 104, 98 }, bodyMat = "Slate" },
	amanecer = { caps = { { 176, 170, 96 }, { 140, 160, 88 }, { 200, 172, 108 } }, body = { 146, 116, 84 }, bodyMat = "Sandstone" },
	manana = { cap = { 128, 164, 94 }, body = { 178, 164, 138 }, bodyMat = "Limestone" },
}
local WATER = { 84, 142, 150 }
local function look(top, cap, capMat, body, bodyMat)
	return {
		top = top, cap = cap, capMat = capMat, body = body, bodyMat = bodyMat,
		key = string.format("%.2f|%s|%s", top, cap and table.concat(cap, ",") or "-", table.concat(body, ",")),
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
	local d, r = nearestRoad(cx, cz)
	if not r and not flat then
		return nil
	end
	if not flat and d > ZONE + noise(cx, cz, 30, 7) * 22 then
		return nil
	end
	local id = r and r.sec.id or "amanecer"
	local n = noise(cx, cz, 36, 1)
	local m = noise(cx, cz, 20, 2)
	if id == "alba" then
		if m > 0.8 and d > 14 and not flat then
			return look(base + 1.6, { 100, 132, 82 }, "SmoothPlastic", { 120, 112, 90 }, "Sand")
		end
		local bed = look(base - 2.5, nil, nil, { 104, 98, 80 }, "Sand")
		bed.water = base + 0.7 -- el lago encima del lecho
		bed.key ..= "|agua"
		return bed
	end
	local L = LOOK[id]
	local near = id == "amanecer" and 16 or 7
	local ramp = math.clamp((d - near) / 16, 0, 1)
	local cap = L.cap or L.caps[1 + math.floor(m * 2.999)]
	local off = 0
	if flat or d < near then
		off = 0
	elseif id == "noche" then
		if m < 0.2 and d > near + 6 then
			return look(base - 10, WATER, "SmoothPlastic", L.body, L.bodyMat)
		end
		off = q2(ramp * (2 + n * 16))
	elseif id == "caida" then
		off = q2(ramp * (4 + n * 12))
	elseif id == "amanecer" then
		off = q2((n * 9 - 3) * ramp)
	else
		if m > 0.84 and d > near + 4 then
			off = q2(8 + hash(math.floor(cx), math.floor(cz), 9) * 12)
		else
			off = q2(ramp * n * 4)
		end
	end
	if off > 3 and not viewClear(V(cx, 0, cz), CELL * 0.7) then
		off = math.min(off, 2)
	end
	return look(base + off, mix(cap, math.clamp(off / 40, 0, 0.22)), "SmoothPlastic", L.body, L.bodyMat)
end

local cellTops = {}
local terrainParts = 0
do
	local edgesU = { along(fallEdges[1]), along(fallEdges[2]) }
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
		local capT = lk.cap and 0.8 or 0
		local function put(name, y0, y1, color, mat, tr)
			local p = uIsX and V(uc, (y0 + y1) / 2, wc) or V(wc, (y0 + y1) / 2, uc)
			local s = uIsX and V(su, y1 - y0, sw) or V(sw, y1 - y0, su)
			part({ n = name, p = p, s = s, c = color, m = mat, tr = tr })
			terrainParts += 1
		end
		put("Terraza", base - SINK, lk.top - capT, lk.body, lk.bodyMat)
		if lk.cap then
			put(lk.cap == WATER and "Arroyo" or "Cesped", lk.top - capT, lk.top, lk.cap, lk.capMat)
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
					table.insert(cellTops[key], { sa, sb, lk.top })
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
end
-- La altura del suelo en un punto (lo que pisa el decorado).
local function groundTop(p)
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
counts.terreno = terrainParts
lap("terreno")

-- El fondo del valle: tres bandas (una por terraza) 24 más abajo.
local M = 340
local gx0, gx1 = math.floor(minX - M), math.ceil(maxX + M)
local gz0, gz1 = math.floor(minZ - M), math.ceil(maxZ + M)
local BAND_COLORS = { { 30, 42, 44 }, { 58, 62, 60 }, { 74, 90, 64 } }
do
	local cuts = { along(fallEdges[1]), along(fallEdges[2]) }
	local lo = uIsX and gx0 or gz0
	local hi = uIsX and gx1 or gz1
	local bands
	if FALL_SIGN > 0 then
		bands = { { lo, cuts[1], 1 }, { cuts[1], cuts[2], 2 }, { cuts[2], hi, 3 } }
	else
		bands = { { cuts[1], hi, 1 }, { cuts[2], cuts[1], 2 }, { lo, cuts[2], 3 } }
	end
	for _, band in ipairs(bands) do
		local a, b, idx = band[1], band[2], band[3]
		local top = -DEPTH - DROP * (idx - 1) - SINK
		local depth = 60
		local o0 = uIsX and gz0 or gx0
		local o1 = uIsX and gz1 or gx1
		local o = o0
		while o < o1 do
			local olen = math.min(2048, o1 - o)
			local cx = uIsX and (a + b) / 2 or (o + olen / 2)
			local cz = uIsX and (o + olen / 2) or (a + b) / 2
			local size = uIsX and V(b - a, depth, olen) or V(olen, depth, b - a)
			part({ n = "Terreno", p = V(cx, top - depth / 2, cz), s = size, c = BAND_COLORS[idx], m = "Grass" })
			o += olen
		end
	end
end

----------------------------------------------------------------------
-- 5. El decorado, por secciones y por capas
----------------------------------------------------------------------

-- Lo que ya ocupa sitio (cubos de 16 para buscar rápido).
local placed = {}
local PB = 16
local function farEnough(p, gap)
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
local function take(p, r)
	local k = bkey(math.floor(p.X / PB), math.floor(p.Z / PB))
	placed[k] = placed[k] or {}
	table.insert(placed[k], { p.X, p.Z, r })
end

local GREENS = { { 58, 92, 72 }, { 66, 102, 76 }, { 50, 82, 70 }, { 72, 106, 70 } }
-- UN PINO de cubitos (4 piezas).
local function pine(x, z, h, tint)
	if not viewClear(V(x, 0, z), h * 0.26) then
		return false
	end
	local base = groundTop(V(x, 0, z))
	if base < bandBase(along(V(x, 0, z))) - 4 then
		return false -- en un cañón con agua o en el fondo del valle, no
	end
	local g = pick(GREENS)
	if tint then
		g = mix(g, tint[4] or 0.25, tint)
	end
	local yaw = math.floor(rnd() * 90)
	model("Pino", nil, {
		{ n = "Tronco", p = V(x, base + h * 0.14, z), s = V(h * 0.08, h * 0.28, h * 0.08), c = { 74, 54, 40 }, m = "Wood" },
		{ n = "Copa", p = V(x, base + h * 0.36, z), s = V(h * 0.5, h * 0.22, h * 0.5), r = { 0, yaw, 0 }, c = g, m = "SmoothPlastic" },
		{ n = "Copa", p = V(x, base + h * 0.58, z), s = V(h * 0.36, h * 0.22, h * 0.36), r = { 0, (yaw + 30) % 90, 0 }, c = mix(g, 0.06), m = "SmoothPlastic" },
		{ n = "Copa", p = V(x, base + h * 0.8, z), s = V(h * 0.2, h * 0.24, h * 0.2), r = { 0, (yaw + 60) % 90, 0 }, c = mix(g, 0.12), m = "SmoothPlastic" },
	})
	take(V(x, 0, z), h * 0.25)
	count("pinos")
	return true
end
local function rock(x, z, s, color)
	local base = groundTop(V(x, 0, z))
	color = color or { 108, 106, 100 }
	model("Roca", nil, {
		{ n = "Roca", p = V(x, base + s * 0.35, z), s = V(s * 1.3, s * 0.9, s * 1.1), r = { 0, math.floor(rnd() * 90), 0 }, c = mix(color, rnd() * 0.08), m = "Slate" },
		{ n = "Roca", p = V(x + s * 0.3, base + s * 0.75, z - s * 0.2), s = V(s * 0.8, s * 0.6, s * 0.7), r = { 0, math.floor(rnd() * 90), 0 }, c = mix(color, 0.08), m = "Slate" },
	})
	take(V(x, 0, z), s)
	count("rocas")
end

-- El recorrido, punto a punto, por longitud: f(pos, dir, t, sec, idx).
local function walk(step, from, to, fn)
	local idx = 0
	local d = from
	while d < to do
		local pos, dir, t = routeAt(d)
		idx += 1
		fn(pos, dir, t, sectionAt(t), idx, d)
		d += step
	end
end
local function distAtTime(t)
	-- distancia por el camino hasta el segundo t (búsqueda en los puntos)
	for i = 2, #pts do
		if pts[i].t >= t then
			local k = (t - pts[i - 1].t) / math.max(pts[i].t - pts[i - 1].t, 1e-6)
			return cum[i - 1] + (cum[i] - cum[i - 1]) * k
		end
	end
	return TOTAL
end
local D_ALBA, D_CAIDA, D_AMANECER, D_MANANA = distAtTime(beat(48)), distAtTime(beat(96)), distAtTime(beat(104)), distAtTime(beat(152))

-- 5a. NOCHE — el bosque de faroles.
do
	-- El campamento de la salida (a la vista, del otro lado del camino).
	local fire = V(36, -DEPTH, 30)
	model("Fogata", nil, {
		{ n = "Piedra", p = fire + V(1.6, 0.25, 0), s = V(0.9, 0.5, 0.9), c = { 108, 104, 98 }, m = "Slate" },
		{ n = "Piedra", p = fire + V(-1.6, 0.25, 0), s = V(0.9, 0.5, 0.9), c = { 100, 96, 92 }, m = "Slate" },
		{ n = "Piedra", p = fire + V(0, 0.25, 1.6), s = V(0.9, 0.5, 0.9), c = { 112, 106, 100 }, m = "Slate" },
		{ n = "Piedra", p = fire + V(0, 0.25, -1.6), s = V(0.9, 0.5, 0.9), c = { 96, 92, 88 }, m = "Slate" },
		{ n = "Leno", p = fire + V(0, 0.4, 0), s = V(2.4, 0.4, 0.4), r = { 0, 30, 0 }, c = { 70, 48, 32 }, m = "Wood" },
		{ n = "Leno", p = fire + V(0, 0.55, 0), s = V(2.4, 0.4, 0.4), r = { 0, -40, 0 }, c = { 64, 44, 30 }, m = "Wood" },
	})
	part({ n = "Llama", p = fire + V(0, 1.1, 0), s = V(1, 1.2, 1), r = { 0, 45, 0 }, c = { 255, 150, 64 }, m = "Neon", a = { Anim = "pulse", At = OFFSET } })
	part({ n = "Llama", p = fire + V(0.2, 1.9, 0.1), s = V(0.5, 0.7, 0.5), c = { 255, 206, 120 }, m = "Neon", a = { Anim = "pulse", At = OFFSET + P / 2 } })
	part({ n = "Brasas", p = fire + V(0, 2, 0), s = V(2, 1, 2), c = { 255, 160, 80 }, m = "Neon", tr = 0.35, a = { Emit = "embers", At = 0, Duration = 40 } })
	local function tent(c, yaw, color)
		local parts = {}
		local W, D, H = 6, 7, 4.4
		local ang = math.deg(math.atan(H / (W / 2)))
		local len = math.sqrt(H * H + (W / 2) ^ 2) + 0.3
		local ry = math.rad(yaw)
		local function rot(x, z)
			return V(c.X + x * math.cos(ry) + z * math.sin(ry), 0, c.Z - x * math.sin(ry) + z * math.cos(ry))
		end
		for _, side in ipairs({ -1, 1 }) do
			local p = rot(side * W / 4, 0)
			table.insert(parts, { n = "Lona", p = V(p.X, c.Y + H / 2, p.Z), s = V(0.25, len, D), r = { 0, yaw, side * (90 - ang) }, c = side == 1 and color or mix(color, 0.1, { 0, 0, 0 }), m = "Fabric" })
		end
		for st = 0, 3 do
			local w = W * (1 - (st + 0.5) / 4)
			local p = rot(0, D / 2)
			table.insert(parts, { n = "Trasera", p = V(p.X, c.Y + (st + 0.5) * H / 4, p.Z), s = V(w, H / 4, 0.2), r = { 0, yaw, 0 }, c = mix(color, 0.14, { 0, 0, 0 }), m = "Fabric" })
		end
		local inside = rot(0, 0)
		table.insert(parts, { n = "Farolillo", p = V(inside.X, c.Y + 1.2, inside.Z), s = V(0.6, 0.7, 0.6), c = { 255, 196, 120 }, m = "Neon" })
		model("Tienda", nil, parts)
	end
	tent(fire + V(-9, 0, 6), 200, { 150, 126, 92 })
	tent(fire + V(8, 0, 8), 165, { 128, 112, 84 })
	for _, lg in ipairs({ { -4, -4, 60 }, { 4, -4, -60 }, { 0, 4.5, 0 } }) do
		part({ n = "Tronco", shape = "Cylinder", p = fire + V(lg[1], 0.5, lg[2]), r = { 0, lg[3], 0 }, s = V(3.4, 1, 1), c = { 82, 60, 42 }, m = "Wood" })
	end
	take(fire, 16)
	-- Un arco de piedra a la salida: el umbral del nivel.
	do
		local parts = {}
		for _, sgn in ipairs({ -1, 1 }) do
			table.insert(parts, { n = "Pilar", p = V(14, 2.5, sgn * (HALF + 2)), s = V(2.2, 11, 2.2), c = { 98, 100, 110 }, m = "Cobblestone" })
			table.insert(parts, { n = "Farol", p = V(14, 8.6, sgn * (HALF + 2)), s = V(0.9, 1, 0.9), c = { 255, 196, 120 }, m = "Neon" })
		end
		table.insert(parts, { n = "Dintel", p = V(14, 8.1, 0), s = V(2.6, 1.4, WIDTH + 6.6), c = { 88, 90, 100 }, m = "Cobblestone" })
		table.insert(parts, { n = "Musgo", p = V(14, 8.9, 0), s = V(2.8, 0.3, WIDTH + 6.2), c = { 62, 86, 62 }, m = "Grass" })
		model("Umbral", nil, parts)
	end
	-- Por capas a los lados.
	walk(7, 4, D_ALBA, function(pos, _, t, _, i)
		local night = { 40, 52, 90, 0.15 }
		-- cerca: pinos a los lados, con claros (no un muro de árboles)
		for _, sgn in ipairs({ -1, 1 }) do
			local p = besideRoad(pos, sgn, 2.5 + rnd() * 2.5)
			if p and rnd() < 0.55 and farEnough(p, 2.5) then
				pine(p.X, p.Z, 9 + rnd() * 4, night)
			end
		end
		-- medio
		if i % 2 == 0 then
			for _, sgn in ipairs({ -1, 1 }) do
				local p = besideRoad(pos, sgn, 11 + rnd() * 6)
				if p and farEnough(p, 3) then
					pine(p.X, p.Z, 14 + rnd() * 5, night)
				end
			end
		end
		-- fondo
		if i % 3 == 0 then
			for _, sgn in ipairs({ -1, 1 }) do
				local p = besideRoad(pos, sgn, 24 + rnd() * 18)
				if p and farEnough(p, 4) then
					pine(p.X, p.Z, 20 + rnd() * 8, night)
				end
			end
		end
		-- faroles en el borde, alternando lado, que se encienden al pasar
		if i % 2 == 1 then
			local sgn = (i % 4 == 1) and 1 or -1
			local p = besideRoad(pos, sgn, 0.4, 0.8)
			if p and farEnough(p, 1) then
				local y = -DEPTH
				model("Farol", nil, {
					{ n = "Poste", p = V(p.X, y + 3.2, p.Z), s = V(0.45, 6.4, 0.45), c = { 70, 50, 34 }, m = "Wood" },
					{ n = "Tejadillo", p = V(p.X, y + 6.6, p.Z), s = V(1.3, 0.25, 1.3), c = { 168, 128, 62 }, m = "Metal" },
				})
				part({ n = "Luz", p = V(p.X, y + 6, p.Z), s = V(0.8, 0.9, 0.8), c = { 255, 196, 120 }, m = "Neon", a = { Anim = "appear", Area = 40, Spread = 14 } })
				take(p, 1)
				count("faroles")
			end
		end
		if i % 7 == 3 then
			local p = besideRoad(pos, (i % 2 == 0) and 1 or -1, 6 + rnd() * 6)
			if p and farEnough(p, 3) then
				rock(p.X, p.Z, 1.8 + rnd() * 1.4, { 92, 96, 104 })
			end
		end
		local _ = t
	end)
	-- Las piedras que SURGEN en cada golpe junto a la línea, alternando lado.
	for b = 1, 47 do
		local pos = at(beat(b))
		local sgn = (b % 2 == 0) and 1 or -1
		local p = besideRoad(pos, sgn, 0.5)
		if p then
			local h = 1.6 + (b % 3) * 0.5
			local y = -DEPTH
			model("Latido", { Anim = "rise", At = r3(beat(b) - 0.12), Duration = 0.3, Easing = "back" }, {
				{ n = "Piedra", p = V(p.X, y + h / 2, p.Z), s = V(1.6, h, 1.6), r = { 0, (b * 17) % 90, 0 }, c = mix({ 92, 96, 108 }, (b % 4) * 0.03), m = "Slate" },
				{ n = "Musgo", p = V(p.X, y + h + 0.12, p.Z), s = V(1.2, 0.25, 1.2), r = { 0, (b * 17) % 90, 0 }, c = { 58, 84, 62 }, m = "Grass" },
			})
			count("latidos")
		end
	end
	-- Niebla baja y luciérnagas.
	walk(70, 20, D_ALBA, function(pos)
		part({ n = "Niebla", p = V(pos.X, -1, pos.Z), s = V(60, 2, 60), c = { 200, 210, 230 }, m = "Neon", tr = 0.35, a = { Emit = "dust", At = 0, Duration = r3(beat(60)), Rate = 5 } })
		part({ n = "Luciernagas", p = V(pos.X, 2, pos.Z), s = V(50, 6, 50), c = { 255, 220, 140 }, m = "Neon", tr = 0.35, a = { Emit = "fireflies", At = 0, Duration = r3(beat(70)) } })
	end)
end
lap("noche")

-- 5b. ALBA — el lago y el muelle.
do
	-- El lago: un rectángulo girado a 45 a lo largo del tramo del alba.
	local pa = routeAt(D_ALBA - 10)
	local pb = routeAt(D_CAIDA + 4)
	local mid = (pa + pb) / 2
	local len = ((pb - pa) * V(1, 0, 1)).Magnitude + 70
	-- (el agua la ponen las celdas del terreno del alba: así acaba justo en
	-- el borde de la cascada y no tapa la caída)
	local _ = mid
	local _ = len
	walk(6, D_ALBA, D_CAIDA, function(pos, dir, t, _, i)
		-- Pilotes bajo el muelle (de las dos orillas del tramo).
		if i % 2 == 0 then
			for _, sgn in ipairs({ -1, 1 }) do
				local normal = V(-dir.Z, 0, dir.X)
				local p = pos + normal * (sgn * (HALF - 0.6))
				part({ n = "Pilote", p = V(p.X, -DEPTH - 1.65, p.Z), s = V(0.6, 4.7, 0.6), c = { 82, 58, 40 }, m = "Wood" })
			end
			count("pilotes", 2)
		end
		-- Nenúfares (a veces con flor) y juncos en grupos.
		for _, sgn in ipairs({ -1, 1 }) do
			if rnd() < 0.7 then
				local p = besideRoad(pos, sgn, 1 + rnd() * 22)
				if p and farEnough(p, 1.2) then
					part({ n = "Nenufar", p = V(p.X, -DEPTH + 0.76, p.Z), s = V(1.8, 0.1, 1.8), r = { 0, math.floor(rnd() * 90), 0 }, c = mix({ 70, 110, 72 }, rnd() * 0.1), m = "Grass" })
					if rnd() < 0.18 then
						part({ n = "Flor", p = V(p.X, -DEPTH + 1, p.Z), s = V(0.5, 0.4, 0.5), r = { 0, 45, 0 }, c = { 232, 196, 206 }, m = "SmoothPlastic" })
					end
					take(p, 0.9)
					count("nenufares")
				end
			end
		end
		if i % 3 == 0 then
			local sgn = (i % 6 == 0) and 1 or -1
			local p = besideRoad(pos, sgn, 0.8 + rnd() * 2)
			if p and farEnough(p, 1) then
				for k = -1, 1 do
					local q = p + DN * (k * 0.6) + V(0, 0, k * 0.3)
					part({ n = "Junco", p = V(q.X, -DEPTH + 1.5 + k * 0.2, q.Z), s = V(0.25, 2.4 + k * 0.4, 0.25), c = { 92, 112, 64 }, m = "Grass", a = { Anim = "bob", Amplitude = 0.06, Speed = r3(1.2 + rnd()) } })
				end
				take(p, 1.2)
				count("juncos")
			end
		end
		-- Islotes con un pino, y rocas en el agua.
		if i % 11 == 5 then
			local sgn = (i % 22 == 5) and 1 or -1
			local p = besideRoad(pos, sgn, 18 + rnd() * 14)
			if p and farEnough(p, 6) then
				part({ n = "Islote", p = V(p.X, -DEPTH + 0.7, p.Z), s = V(9, 1.4, 8), r = { 0, 45, 0 }, c = { 72, 96, 60 }, m = "Grass" })
				part({ n = "Islote", p = V(p.X, -DEPTH + 0.5, p.Z), s = V(11, 1, 10), r = { 0, 20, 0 }, c = { 140, 130, 104 }, m = "Sand" })
				take(p, 5)
				pine(p.X, p.Z, 12 + rnd() * 5, { 120, 90, 120, 0.15 })
			end
		end
		if i % 8 == 2 then
			local p = besideRoad(pos, (i % 16 == 2) and 1 or -1, 6 + rnd() * 10)
			if p and farEnough(p, 2) then
				rock(p.X, p.Z, 1.6 + rnd() * 1.2, { 104, 102, 108 })
			end
		end
		-- La otra orilla: pinos al fondo.
		if i % 3 == 1 then
			for _, sgn in ipairs({ -1, 1 }) do
				local p = besideRoad(pos, sgn, 46 + rnd() * 16)
				if p and farEnough(p, 4) then
					pine(p.X, p.Z, 18 + rnd() * 8, { 70, 52, 86, 0.2 })
				end
			end
		end
		local _ = t
	end)
	-- Las cuatro esquinas de "cuatro seguidos" se encienden en orden.
	for k, b in ipairs({ 84, 85, 86, 87 }) do
		local pos = at(beat(b))
		part({ n = "Esquina", p = V(pos.X, 0.06, pos.Z), r = { 0, 45, 0 }, s = V(2.6, 0.1, 2.6), c = { 236, 186, 92 }, m = "Neon", tr = 0.25, a = { Anim = "appear", At = r3(beat(80) + k * P), Duration = 0.4 } })
	end
	-- FAROLILLOS que flotan en el lago y despegan cuando el cielo se vuelve
	-- rosa (golpe 72), uno tras otro.
	local launched = 0
	walk(7, distAtTime(beat(56)), distAtTime(beat(92)), function(pos, _, _, _, i)
		local sgn = (i % 2 == 0) and 1 or -1
		local p = besideRoad(pos, sgn, 4 + rnd() * 24)
		if p and farEnough(p, 1.5) then
			local high = 34 + rnd() * 50
			local drift = V((rnd() - 0.5) * 24, 0, (rnd() - 0.5) * 24)
			local top = p + drift + V(0, high, 0)
			model("Farolillo", { Anim = "slide", From = { -drift.X, -(high + DEPTH - 1.6), -drift.Z }, At = r3(beat(72) + launched * 0.28), Duration = 9, Easing = "inout" }, {
				{ n = "Papel", p = top, s = V(1.5, 1.9, 1.5), c = { 255, 190, 118 }, m = "Neon", tr = 0.08 },
				{ n = "Aro", p = top + V(0, 1.05, 0), s = V(1.7, 0.2, 1.7), c = { 150, 102, 60 }, m = "Wood" },
			})
			take(p, 1.2)
			launched += 1
		end
	end)
	counts.farolillos = launched
end
lap("alba")

-- 5c. LA RESPIRACIÓN — la cascada, las rocas del acantilado y la bandada.
do
	local _, dir = at(beat(FALLS[1]))
	local normal = V(-dir.Z, 0, dir.X)
	for i, e in ipairs(fallEdges) do
		local yTop = -DEPTH - DROP * (i - 1)
		for _, sgn in ipairs({ -1, 1 }) do
			-- Cascada a cada lado del camino, del lago al valle.
			local p = e + normal * (sgn * (HALF + 7)) + dir * 0.6
			part({ n = "Cascada", p = V(p.X, yTop - DROP / 2, p.Z), s = dir.X ~= 0 and V(1, DROP, 9) or V(9, DROP, 1), c = { 160, 190, 210 }, m = "Glass", tr = 0.2 })
			part({ n = "Espuma", p = V(p.X, yTop - DROP + 0.3, p.Z) + dir * 3, s = V(8, 0.6, 8), c = { 214, 228, 236 }, m = "SmoothPlastic", tr = 0.3, a = { Emit = "dust", At = 0, Rate = 6 } })
			for k = 1, 3 do
				local q = e + normal * (sgn * (HALF + 14 + k * 5)) + dir * (rnd() * 4)
				model("RocaAcantilado", nil, {
					{ n = "Roca", p = V(q.X, yTop - DROP * 0.4, q.Z), s = V(5 + rnd() * 3, DROP * 0.9, 4 + rnd() * 2), r = { 0, math.floor(rnd() * 40), 0 }, c = { 110, 104, 98 }, m = "Slate" },
				})
			end
		end
	end
	for k = 1, 11 do
		local start = fallEdges[1] + V((rnd() - 0.5) * 30, -1, (rnd() - 0.5) * 30)
		local fly = diag * (60 + rnd() * 50) + V((rnd() - 0.5) * 40, 38 + rnd() * 26, (rnd() - 0.5) * 40)
		local p = start + fly
		local wing = rnd() < 0.5 and { 54, 48, 52 } or { 70, 62, 60 }
		model("Pajaro", { Anim = "slide", From = { -fly.X, -fly.Y, -fly.Z }, At = r3(beat(96.6) + k * 0.12), Duration = r3(3.2 + rnd()), Easing = "in" }, {
			{ n = "Cuerpo", p = p, s = V(0.8, 0.5, 1.2), r = { 0, 45, 0 }, c = wing },
			{ n = "Ala", p = p + V(-0.6, 0.25, 0.6), s = V(1.6, 0.15, 0.6), r = { 0, 45, 18 }, c = wing },
			{ n = "Ala", p = p + V(0.6, 0.25, -0.6), s = V(1.6, 0.15, 0.6), r = { 0, 45, -18 }, c = wing },
		})
	end
end

-- 5d. AMANECER — los campos dorados.
local function hayStack(p, yaw)
	local base = groundTop(p)
	model("Paca", nil, {
		{ n = "Paca", p = V(p.X, base + 1.1, p.Z), s = V(2.8, 2.2, 1.8), r = { 0, yaw, 0 }, c = { 196, 168, 100 }, m = "Fabric" },
		{ n = "Paca", p = V(p.X + 0.5, base + 3.2, p.Z + 0.3), s = V(2.8, 2, 1.8), r = { 0, yaw + 90, 0 }, c = { 186, 160, 96 }, m = "Fabric" },
	})
	take(p, 2.2)
	count("pacas")
end
local function cabin(x, z, yaw)
	local base = groundTop(V(x, 0, z))
	local ry = math.rad(yaw)
	local function off(dx, dz)
		return V(x + dx * math.cos(ry) + dz * math.sin(ry), 0, z - dx * math.sin(ry) + dz * math.cos(ry))
	end
	local parts = {
		{ n = "Zocalo", p = V(x, base + 0.4, z), s = V(11, 0.8, 8), r = { 0, yaw, 0 }, c = { 120, 114, 106 }, m = "Cobblestone" },
		{ n = "Paredes", p = V(x, base + 3.6, z), s = V(10, 5.6, 7), r = { 0, yaw, 0 }, c = { 150, 112, 78 }, m = "WoodPlanks" },
	}
	for _, sgn in ipairs({ -1, 1 }) do
		local p = off(0, sgn * 2.1)
		table.insert(parts, { n = "Tejado", p = V(p.X, base + 7.6, p.Z), s = V(11.4, 0.5, 5), r = { sgn * 30, yaw, 0 }, c = { 78, 70, 66 }, m = "Slate" })
	end
	local ch = off(3, 1.5)
	table.insert(parts, { n = "Chimenea", p = V(ch.X, base + 8.4, ch.Z), s = V(1.3, 3.6, 1.3), c = { 120, 114, 106 }, m = "Cobblestone" })
	for _, dx in ipairs({ -2.4, 2.4 }) do
		local w = off(dx, -3.55)
		table.insert(parts, { n = "Ventana", p = V(w.X, base + 3.8, w.Z), s = V(1.6, 1.4, 0.2), r = { 0, yaw, 0 }, c = { 240, 190, 120 }, m = "Neon" })
	end
	model("Cabana", nil, parts)
	part({ n = "Humo", p = V(ch.X, base + 11, ch.Z), s = V(1.4, 1, 1.4), c = { 200, 196, 190 }, tr = 0.5, a = { Emit = "dust", At = 0, Rate = 4 } })
	take(V(x, 0, z), 9)
	count("cabanas")
end
local function windmill(x, z)
	local base = groundTop(V(x, 0, z))
	local parts = {}
	for k = 0, 3 do
		local w = 9 - k * 1.4
		table.insert(parts, { n = "Torre", p = V(x, base + 2.5 + k * 5, z), s = V(w, 5, w), c = mix({ 214, 200, 176 }, k * 0.03, { 0, 0, 0 }), m = "Plaster" })
	end
	table.insert(parts, { n = "Tejado", p = V(x, base + 21.5, z), s = V(5.6, 3, 5.6), r = { 0, 45, 0 }, c = { 96, 74, 60 }, m = "Slate" })
	model("Molino", nil, parts)
	local hub = V(x, base + 18, z) - diag * 3.6
	model("Aspas", nil, {
		{ n = "Eje", p = hub, s = V(1.4, 1.4, 1.4), r = { 0, 45, 0 }, c = { 92, 66, 46 }, m = "Wood" },
		{ n = "Aspa", p = hub, s = V(1.4, 22, 0.4), r = { 0, 45, 0 }, c = { 196, 178, 150 }, m = "WoodPlanks" },
		{ n = "Aspa", p = hub, s = V(22, 1.4, 0.4), r = { 0, 45, 0 }, c = { 196, 178, 150 }, m = "WoodPlanks" },
	})
	take(V(x, 0, z), 10)
	count("molinos")
end
do
	local VALLEY = -DEPTH - 2 * DROP
	walk(8, D_AMANECER, D_MANANA, function(pos, dir, _, _, i)
		-- Dos hileras de trigo a cada lado, pegadas al seto, que se mecen.
		for _, sgn in ipairs({ -1, 1 }) do
			for row = 0, 1 do
				local p = besideRoad(pos, sgn, 1.6 + row * 3.6, 0.6)
				if p and farEnough(p, 0.4) then
					local tall = 2 + rnd() * 0.8
					part({ n = "Trigo", p = V(p.X, VALLEY + tall / 2, p.Z), s = V(6.5, tall, 3), r = { 0, 45, 0 }, c = mix({ 200, 172, 88 }, rnd() * 0.12, { 130, 140, 70 }), m = "Grass", a = { Anim = "bob", Amplitude = 0.12, Speed = r3(0.9 + rnd() * 0.5) } })
					take(p, 1.5)
					count("trigo")
				end
			end
		end
		-- Valla de madera detrás del trigo.
		for _, sgn in ipairs({ -1, 1 }) do
			local p = besideRoad(pos, sgn, 9.5, 0.6)
			if p and farEnough(p, 0.3) then
				part({ n = "Estaca", p = V(p.X, VALLEY + 1, p.Z), s = V(0.4, 2, 0.4), c = { 110, 80, 54 }, m = "Wood" })
				part({ n = "Travesano", p = V(p.X, VALLEY + 1.4, p.Z) + diag * 0, s = V(8.2, 0.3, 0.25), r = { 0, 45, 0 }, c = { 128, 94, 62 }, m = "WoodPlanks" })
				count("valla", 2)
			end
		end
		-- Faroles sobre el seto que LATEN con el golpe.
		if i % 2 == 0 then
			local sgn = (i % 4 == 0) and 1 or -1
			local p = besideRoad(pos, sgn, 0.6, 0.2)
			if p then
				part({ n = "Poste", p = V(p.X, VALLEY + 1.7, p.Z), s = V(0.4, 3.4, 0.4), c = { 82, 58, 40 }, m = "Wood" })
				part({ n = "Latido", p = V(p.X, VALLEY + 3.9, p.Z), s = V(1, 1, 1), r = { 0, 45, 0 }, c = { 236, 186, 92 }, m = "Neon", a = { Anim = "pulse", At = r3(beat(104)) } })
				count("latidos")
			end
		end
		-- Pacas, espantapájaros y árboles más allá.
		if i % 5 == 2 then
			local p = besideRoad(pos, (i % 10 == 2) and 1 or -1, 13 + rnd() * 6)
			if p and farEnough(p, 3) then
				hayStack(p, math.floor(rnd() * 90))
			end
		end
		if i % 11 == 6 then
			local p = besideRoad(pos, (i % 22 == 6) and 1 or -1, 15)
			if p and farEnough(p, 3) and viewClear(p, 2) then
				local y = groundTop(p)
				model("Espantapajaros", nil, {
					{ n = "Palo", p = V(p.X, y + 3, p.Z), s = V(0.4, 6, 0.4), c = { 120, 86, 58 }, m = "Wood" },
					{ n = "Brazos", p = V(p.X, y + 4.6, p.Z), s = V(5, 0.4, 0.4), r = { 0, 45, 0 }, c = { 120, 86, 58 }, m = "Wood" },
					{ n = "Camisa", p = V(p.X, y + 4.2, p.Z), s = V(2.4, 2.2, 1), r = { 0, 45, 0 }, c = { 92, 104, 124 }, m = "Fabric" },
					{ n = "Cabeza", p = V(p.X, y + 6.1, p.Z), s = V(1.5, 1.5, 1.5), r = { 0, 45, 0 }, c = { 206, 184, 138 }, m = "Fabric" },
					{ n = "Sombrero", p = V(p.X, y + 7.1, p.Z), s = V(2.6, 0.3, 2.6), r = { 0, 45, 0 }, c = { 160, 130, 76 }, m = "Fabric" },
				})
				take(p, 3)
			end
		end
		if i % 3 == 0 then
			for _, sgn in ipairs({ -1, 1 }) do
				local p = besideRoad(pos, sgn, 24 + rnd() * 20)
				if p and farEnough(p, 4) then
					pine(p.X, p.Z, 14 + rnd() * 10)
				end
			end
		end
		local _ = dir
	end)
	-- ESTANDARTES que brotan en cada frase.
	for k = 0, 5 do
		local b = 104 + k * 8
		local pos = at(beat(b + 3))
		for _, sgn in ipairs({ -1, 1 }) do
			local p = besideRoad(pos, sgn, 12.2, 1)
			if p then
				local y = VALLEY
				model("Estandarte", { Anim = "rise", At = r3(beat(b) - P), Duration = 0.55, Easing = "back" }, {
					{ n = "Asta", p = V(p.X, y + 5, p.Z), s = V(0.45, 10, 0.45), c = { 82, 56, 36 }, m = "Wood" },
					{ n = "Remate", p = V(p.X, y + 10.3, p.Z), s = V(0.7, 0.6, 0.7), c = { 217, 164, 65 }, m = "Metal" },
					{ n = "Pano", p = V(p.X, y + 7.4, p.Z), s = V(2.4, 3.8, 0.2), r = { 0, 45, 0 }, c = { 128, 38, 52 }, m = "Fabric" },
					{ n = "Bordado", p = V(p.X, y + 7.4, p.Z), s = V(0.5, 2.6, 0.3), r = { 0, 45, 0 }, c = { 217, 164, 65 }, m = "Fabric" },
				})
				count("estandartes")
			end
		end
	end
	-- Los sitios del valle (a la vista, lejos del camino).
	-- (decididos antes del terreno, que los deja en llano)
	for _, s in ipairs(SITE_SPOTS) do
		if s.kind == "molino" then
			windmill(s.p.X, s.p.Z)
		else
			cabin(s.p.X, s.p.Z, 45 + math.floor(rnd() * 3) * 90)
		end
	end
end
lap("amanecer")

-- 5e. MAÑANA — el huerto.
local function fruitTree(p, h)
	if not viewClear(p, h * 0.3) then
		return false
	end
	local base = groundTop(p)
	local leaf = pick({ { 92, 120, 64 }, { 104, 128, 68 }, { 84, 112, 62 } })
	model("Frutal", nil, {
		{ n = "Tronco", p = V(p.X, base + h * 0.25, p.Z), s = V(h * 0.12, h * 0.5, h * 0.12), c = { 92, 66, 46 }, m = "Wood" },
		{ n = "Copa", p = V(p.X, base + h * 0.64, p.Z), s = V(h * 0.62, h * 0.42, h * 0.62), r = { 0, 45, 0 }, c = leaf, m = "SmoothPlastic" },
		{ n = "Fruta", p = V(p.X + h * 0.18, base + h * 0.6, p.Z - h * 0.18), s = V(0.7, 0.7, 0.7), c = { 178, 70, 52 } },
	})
	take(p, h * 0.3)
	count("frutales")
	return true
end
do
	local VALLEY = -DEPTH - 2 * DROP
	walk(11, D_MANANA, TOTAL - 20, function(pos, _, _, _, i)
		-- Jardineras pegadas a la balaustrada.
		for _, sgn in ipairs({ -1, 1 }) do
			local p = besideRoad(pos, sgn, 1.4, 0.6)
			if p and farEnough(p, 0.6) then
				part({ n = "Jardinera", p = V(p.X, VALLEY + 0.6, p.Z), s = V(4, 1.2, 1.6), r = { 0, 45, 0 }, c = { 112, 78, 50 }, m = "WoodPlanks" })
				part({ n = "Flores", p = V(p.X, VALLEY + 1.35, p.Z), s = V(3.6, 0.5, 1.2), r = { 0, 45, 0 }, c = pick({ { 190, 120, 110 }, { 216, 190, 140 }, { 150, 120, 160 } }), m = "Grass" })
				take(p, 1.6)
				count("jardineras")
			end
		end
		-- Frutales en dos hileras ordenadas.
		for _, sgn in ipairs({ -1, 1 }) do
			local p = besideRoad(pos, sgn, 5)
			if p and farEnough(p, 2) then
				fruitTree(p, 9 + rnd() * 2)
			end
			if i % 2 == 0 then
				local q = besideRoad(pos, sgn, 15)
				if q and farEnough(q, 3) then
					fruitTree(q, 10 + rnd() * 3)
				end
			end
		end
		if i % 3 == 1 then
			for _, sgn in ipairs({ -1, 1 }) do
				local p = besideRoad(pos, sgn, 30 + rnd() * 16)
				if p and farEnough(p, 4) then
					pine(p.X, p.Z, 16 + rnd() * 8)
				end
			end
		end
	end)
	-- GUIRNALDAS de luces sobre el camino (se pasa por debajo) y ARCOS de
	-- nogal que se levantan, alternando por frase.
	for k = 0, 9 do
		local b = 152 + k * 4 + 1
		local pos, dir = at(beat(b))
		local normal = V(-dir.Z, 0, dir.X)
		local half = HALF + 1.6
		local a, c = pos + normal * half, pos - normal * half
		if clearOfRoad(a.X, a.Z, 0.8) and clearOfRoad(c.X, c.Z, 0.8) then
			local y = VALLEY + DEPTH
			if k % 2 == 0 then
				local beamLen = half * 2 + 2
				local beam = dir.X ~= 0 and V(1.2, 1.2, beamLen) or V(beamLen, 1.2, 1.2)
				local trim = dir.X ~= 0 and V(1.4, 0.25, beamLen + 0.2) or V(beamLen + 0.2, 0.25, 1.4)
				model("Arco", { Anim = "rise", Area = 64, Spread = 26, Easing = "back" }, {
					{ n = "Poste", p = V(a.X, y + 4.6 - DEPTH / 2, a.Z), s = V(1.2, 9.2 + DEPTH, 1.2), c = { 92, 62, 40 }, m = "WoodPlanks" },
					{ n = "Poste", p = V(c.X, y + 4.6 - DEPTH / 2, c.Z), s = V(1.2, 9.2 + DEPTH, 1.2), c = { 92, 62, 40 }, m = "WoodPlanks" },
					{ n = "Viga", p = V(pos.X, y + 9.6, pos.Z), s = beam, c = { 82, 54, 34 }, m = "WoodPlanks" },
					{ n = "Filete", p = V(pos.X, y + 10.3, pos.Z), s = trim, c = { 217, 164, 65 }, m = "Metal" },
					{ n = "Farol", p = V(pos.X, y + 8.4, pos.Z), s = V(0.8, 1, 0.8), c = { 255, 200, 130 }, m = "Neon" },
				})
				count("arcos")
			else
				local parts = {
					{ n = "Poste", p = V(a.X, y + 3.5 - DEPTH / 2, a.Z), s = V(0.5, 7 + DEPTH, 0.5), c = { 82, 56, 36 }, m = "Wood" },
					{ n = "Poste", p = V(c.X, y + 3.5 - DEPTH / 2, c.Z), s = V(0.5, 7 + DEPTH, 0.5), c = { 82, 56, 36 }, m = "Wood" },
				}
				for q = 1, 5 do
					local k2 = q / 6
					local pq = a:Lerp(c, k2)
					local sag = math.sin(k2 * math.pi) * 1.2
					table.insert(parts, { n = "Bombilla", p = V(pq.X, y + 6.6 - sag, pq.Z), s = V(0.55, 0.55, 0.55), c = { 255, 210, 140 }, m = "Neon" })
				end
				model("Guirnalda", { Anim = "appear", Area = 60, Spread = 24 }, parts)
				count("guirnaldas")
			end
		end
	end
	for _, b in ipairs({ 156, 172, 188 }) do
		local pos = at(beat(b))
		part({ n = "Petalos", p = V(pos.X, VALLEY + DEPTH + 6, pos.Z), s = V(40, 4, 40), c = { 255, 200, 200 }, m = "Neon", tr = 0.35, a = { Emit = "petals", At = r3(beat(152)), Rate = 8 } })
	end
end
lap("mañana")

-- 5e2. LA VIDA (05/11/2026, del video del original: un rebaño que camina
-- por los campos y un ave grande que vuela junto a la línea). Rebaños de
-- ovejas que cruzan un llano mientras pasas (solo donde el suelo es igual
-- en todo su paseo), y un ave rapaz que acompaña a la línea un rato.
do
	local function rotOff(yaw, dx, dz)
		local ry = math.rad(yaw)
		return V(dx * math.cos(ry) + dz * math.sin(ry), 0, -dx * math.sin(ry) + dz * math.cos(ry))
	end
	local function sheep(p, yaw, anim)
		local base = groundTop(p)
		local wool = mix({ 232, 228, 216 }, rnd() * 0.06, { 200, 190, 170 })
		local dark = { 56, 50, 48 }
		local parts = {
			{ n = "Lana", p = V(p.X, base + 1.45, p.Z), s = V(2.3, 1.5, 1.5), r = { 0, yaw, 0 }, c = wool, m = "SmoothPlastic" },
			{ n = "Lomo", p = V(p.X, base + 2.25, p.Z), s = V(1.8, 0.4, 1.2), r = { 0, yaw, 0 }, c = mix(wool, 0.08), m = "SmoothPlastic" },
		}
		local head = p + rotOff(yaw, 1.45, 0)
		table.insert(parts, { n = "Cabeza", p = V(head.X, base + 1.85, head.Z), s = V(0.9, 0.85, 0.75), r = { 0, yaw, 0 }, c = dark })
		for _, lg in ipairs({ { 0.75, 0.45 }, { 0.75, -0.45 }, { -0.75, 0.45 }, { -0.75, -0.45 } }) do
			local q = p + rotOff(yaw, lg[1], lg[2])
			table.insert(parts, { n = "Pata", p = V(q.X, base + 0.4, q.Z), s = V(0.3, 0.8, 0.3), c = dark })
		end
		model("Oveja", anim, parts)
		count("ovejas")
	end
	-- Un llano donde caminar: mismo suelo en todo el paseo y a la vista.
	local function flatWalk(p, d)
		local h = groundTop(p)
		for k = 0, 4 do
			local q = p - d * (k / 4)
			if math.abs(groundTop(q) - h) > 0.01 or not clearOfRoad(q.X, q.Z, 3) then
				return false
			end
		end
		return viewClear(p, 4)
	end
	local flocks = 0
	for _, fb in ipairs({ 18, 36, 110, 122, 134, 146, 160, 176 }) do
		local pos, dir = at(beat(fb))
		local sgn = (fb % 4 == 0) and 1 or -1
		for far = 14, 40, 4 do
			local p = besideRoad(pos, sgn, far)
			local walkDir = dir * 18
			if p and flatWalk(p, walkDir) and farEnough(p, 6) then
				local yaw = math.deg(math.atan2(-dir.Z, dir.X))
				local t0 = r3(beat(fb) - 2.5)
				for k = 1, 5 do
					local off = DN * ((k % 3 - 1) * 2.6 * sgn) + dir * (-(k - 1) * 1.9 + rnd() * 0.6)
					local q = p + off
					if clearOfRoad(q.X, q.Z, 2) then
						sheep(q, yaw + (rnd() - 0.5) * 16, { Anim = "slide", From = { -walkDir.X, 0, -walkDir.Z }, At = t0, Duration = r3(9 + rnd() * 2), Easing = "inout" })
					end
				end
				take(p, 6)
				flocks += 1
				break
			end
		end
	end
	counts.rebanos = flocks
	-- El ave: vuela junto a la línea por los campos y se adelanta.
	for _, ab in ipairs({ 60, 116, 164 }) do
		local pos, dir = at(beat(ab))
		local side = DN * ((ab % 2 == 0) and 9 or -9)
		local p = pos + side + diag * 26 + V(0, levelAt(beat(ab)) + 13, 0)
		local fly = diag * 70 + V(0, 4, 0)
		local yaw = 45
		local wing = { 92, 70, 52 }
		model("Ave", { Anim = "slide", From = { -fly.X, -fly.Y, -fly.Z }, At = r3(beat(ab) - 1.2), Duration = 5.5, Easing = "inout" }, {
			{ n = "Cuerpo", p = p, s = V(1.1, 0.8, 2.4), r = { 0, yaw, 0 }, c = wing },
			{ n = "Cabeza", p = p + diag * 1.5 + V(0, 0.25, 0), s = V(0.7, 0.7, 0.7), r = { 0, yaw, 0 }, c = { 236, 230, 214 } },
			{ n = "Ala", p = p + DN * 2 + V(0, 0.3, 0), s = V(1.3, 0.18, 3.4), r = { 0, yaw + 90, 8 }, c = mix(wing, 0.1, { 0, 0, 0 }) },
			{ n = "Ala", p = p - DN * 2 + V(0, 0.3, 0), s = V(1.3, 0.18, 3.4), r = { 0, yaw + 90, -8 }, c = mix(wing, 0.1, { 0, 0, 0 }) },
			{ n = "Cola", p = p - diag * 1.6, s = V(1, 0.15, 1.2), r = { 0, yaw, 0 }, c = mix(wing, 0.15, { 0, 0, 0 }) },
		})
		count("aves")
		local _ = dir
	end
end
lap("vida")

-- 5f. LAS MONTAÑAS del fondo, a los dos lados de todo el recorrido: el
-- marco del nivel (de noche se ven azuladas; de día, salvia).
walk(70, 0, TOTAL, function(pos, _, t, sec)
	for _, sgn in ipairs({ -1, 1 }) do
		local p = pos + DN * (sgn * (230 + rnd() * 100)) + diag * ((rnd() - 0.5) * 40)
		local base = groundTop(p)
		local w, h = 50 + rnd() * 60, 40 + rnd() * 70
		local color = sec.id == "noche" and { 52, 58, 76 } or (sec.id == "alba" and { 92, 78, 104 } or { 120, 128, 110 })
		model("Montana", nil, {
			{ n = "Montana", p = V(p.X, base + h * 0.35, p.Z), s = V(w, h * 0.7, w * 0.8), r = { 0, 45, 0 }, c = color, m = "Slate" },
			{ n = "Montana", p = V(p.X, base + h * 0.75, p.Z), s = V(w * 0.6, h * 0.5, w * 0.5), r = { 0, 45 + math.floor(rnd() * 20), 0 }, c = mix(color, 0.08), m = "Slate" },
			{ n = "Cumbre", p = V(p.X, base + h * 1.02, p.Z), s = V(w * 0.3, h * 0.12, w * 0.26), r = { 0, 45, 0 }, c = mix(color, 0.45), m = "Snow" },
		})
		count("montanas")
	end
	local _ = t
end)

-- La luna y las estrellas (se apagan con el alba); el sol sale en el
-- segundo acto sobre la meta.
do
	local moonAt = diag * 520 + V(-200, 170, 200)
	model("Luna", { Anim = "vanish", At = r3(beat(70)), Duration = 6 }, {
		{ n = "Luna", p = moonAt, s = V(26, 26, 2), r = { 0, 45, 0 }, c = { 236, 232, 214 }, m = "Neon" },
		{ n = "Luna", p = moonAt, s = V(20, 32, 1.6), r = { 0, 45, 0 }, c = { 236, 232, 214 }, m = "Neon" },
		{ n = "Luna", p = moonAt, s = V(32, 20, 1.6), r = { 0, 45, 0 }, c = { 236, 232, 214 }, m = "Neon" },
	})
	for _ = 1, 46 do
		local d = 140 + rnd() * 700
		local p = diag * d + DN * ((rnd() - 0.5) * 800) + V(0, 100 + rnd() * 160, 0)
		local s = 0.9 + rnd() * 1.5
		part({ n = "Estrella", p = p, s = V(s, s, s), r = { 45, 45, 0 }, c = { 240, 236, 220 }, m = "Neon", a = { Anim = "vanish", At = r3(beat(56 + rnd() * 30)), Duration = 3 } })
		count("estrellas")
	end
	local sunAt = finishPos + diag * 330 + V(0, 80, 0)
	model("Sol", { Anim = "slide", From = { 0, -170, 0 }, At = r3(beat(98)), Duration = r3(beat(150) - beat(98)), Easing = "out" }, {
		{ n = "Sol", p = sunAt, s = V(76, 76, 4), r = { 0, 45, 0 }, c = { 255, 196, 118 }, m = "Neon" },
		{ n = "Sol", p = sunAt, s = V(58, 92, 3.6), r = { 0, 45, 0 }, c = { 255, 196, 118 }, m = "Neon" },
		{ n = "Sol", p = sunAt, s = V(92, 58, 3.6), r = { 0, 45, 0 }, c = { 255, 196, 118 }, m = "Neon" },
		{ n = "Halo", p = sunAt - diag * 2, s = V(120, 120, 1), r = { 0, 45, 0 }, c = { 255, 220, 170 }, m = "Neon", tr = 0.8 },
	})
end
lap("fondo y cielo")

----------------------------------------------------------------------
-- 6. La meta
----------------------------------------------------------------------

do
	local y = -2 * DROP
	local size = finishDir.X ~= 0 and V(6, 2, WIDTH - 1) or V(WIDTH - 1, 2, 6)
	local c = finishPos + finishDir * 3
	part({ n = "Meta", p = V(c.X, y + 1, c.Z), s = size, c = { 255, 196, 92 }, m = "Neon", tr = 0.4, a = { Finish = true } })
	local normal = V(-finishDir.Z, 0, finishDir.X)
	local gate = finishPos + finishDir * 4
	local parts = {}
	for _, sgn in ipairs({ -1, 1 }) do
		local p = gate + normal * (sgn * (HALF + 2.4))
		table.insert(parts, { n = "Basa", p = V(p.X, y + 0.6, p.Z), s = V(3.4, 1.2 + DEPTH, 3.4) + V(0, 0, 0), c = { 128, 122, 114 }, m = "Cobblestone" })
		table.insert(parts, { n = "Columna", p = V(p.X, y + 7.5, p.Z), s = V(2.2, 13, 2.2), c = { 92, 62, 40 }, m = "WoodPlanks" })
		table.insert(parts, { n = "Remate", p = V(p.X, y + 14.4, p.Z), s = V(2.8, 0.8, 2.8), c = { 217, 164, 65 }, m = "Metal" })
		table.insert(parts, { n = "Farol", p = V(p.X, y + 15.5, p.Z), s = V(1.1, 1.3, 1.1), c = { 255, 200, 130 }, m = "Neon" })
	end
	local beamLen = WIDTH + 10
	local beam = finishDir.X ~= 0 and V(2.2, 2, beamLen) or V(beamLen, 2, 2.2)
	local trim = finishDir.X ~= 0 and V(2.5, 0.3, beamLen + 0.4) or V(beamLen + 0.4, 0.3, 2.5)
	table.insert(parts, { n = "Dintel", p = V(gate.X, y + 13.2, gate.Z), s = beam, c = { 82, 54, 34 }, m = "WoodPlanks" })
	table.insert(parts, { n = "FileteDintel", p = V(gate.X, y + 14.3, gate.Z), s = trim, c = { 217, 164, 65 }, m = "Metal" })
	table.insert(parts, { n = "FileteDintel", p = V(gate.X, y + 12.1, gate.Z), s = trim, c = { 217, 164, 65 }, m = "Metal" })
	model("Puerta", { Anim = "rise", Area = 90, Spread = 34, Easing = "back" }, parts)
	local plaza = finishPos + finishDir * 16
	part({ n = "Plaza", p = V(plaza.X, y - DEPTH / 2, plaza.Z), s = V(34, DEPTH, 34), r = { 0, 45, 0 }, c = { 214, 200, 172 }, m = "Marble" })
	part({ n = "Rosa", p = V(plaza.X, y + 0.03, plaza.Z), s = V(14, 0.1, 14), r = { 0, 45, 0 }, c = { 217, 164, 65 }, m = "Metal" })
	part({ n = "Celebracion", p = V(finishPos.X, y + 3, finishPos.Z), s = V(18, 2, 18), c = { 255, 214, 70 }, m = "Neon", tr = 0.35, a = { Emit = "celebration", At = r3(beat(END_BEAT - 3)), Duration = 6 } })
end

----------------------------------------------------------------------
-- 7. Lo que se recoge, la salida, cámara, cielo y textos
----------------------------------------------------------------------

part({ n = "Inicio", p = V(0, 1, 0), r = { 0, -90, 0 }, s = V(4, 2, 4), c = { 120, 230, 160 }, m = "Neon", tr = 0.4, a = { Start = true } })
local DIAMOND_COLOR = { 236, 186, 92 }
for _, b in ipairs({ 12, 30, 52.5, 75, 111, 129, 145, 163, 185 }) do
	local pos = at(beat(b))
	part({ n = "Diamante", p = V(pos.X, levelAt(beat(b)) + 3.7, pos.Z), s = V(1.6, 1.6, 1.6), c = DIAMOND_COLOR, m = "Neon", tr = 0.35, a = { Diamond = true } })
end
for _, b in ipairs({ 46, 106, 178 }) do
	local pos = at(beat(b))
	part({ n = "Corona", shape = "Cylinder", p = V(pos.X, levelAt(beat(b)) + 1.5, pos.Z), s = V(0.6, 2.2, 2.2), c = { 255, 205, 70 }, m = "Neon", tr = 0.35, a = { Crown = true } })
end
do
	local pos = at(beat(150))
	part({ n = "Checkpoint", p = V(pos.X, levelAt(beat(150)) + 1.5, pos.Z), s = V(3, 3, 3), c = { 255, 90, 110 }, m = "Glass", tr = 0.35, a = { Checkpoint = true } })
end
local function marker(name, b, color, a)
	local pos = at(beat(b))
	part({ n = name, shape = "Ball", p = V(pos.X, levelAt(beat(b)) + 6, pos.Z), s = V(3, 3, 3), c = color or { 255, 255, 255 }, m = "Neon", tr = 0.35, a = a })
end
for _, k in ipairs(CAM) do
	marker("Camara", k.b, { 255, 200, 70 }, {
		CameraKey = true, At = r3(beat(k.b)), Fov = k.fov, Offset = k.offset, LookAhead = 21,
		Blend = k.blend, Shake = k.shake, Roll = k.roll,
	})
end
local SKY = {
	-- (05/11/2026: más clara; de noche "azul", no negra: el camino y las
	-- terrazas tienen que leerse desde el primer segundo)
	{ b = 0, fog = { 66, 78, 122 }, ambient = { 182, 188, 226 }, blend = 0.1, bloom = 0.5, sat = -0.02, clock = 6.2 },
	{ b = 48, fog = { 96, 86, 134 }, ambient = { 190, 180, 214 }, blend = 6, bloom = 0.5, sat = 0, clock = 6.3 },
	{ b = 72, fog = { 152, 110, 132 }, ambient = { 204, 180, 190 }, blend = 8, bloom = 0.55, sat = 0, clock = 6.4 },
	{ b = 94, fog = { 186, 110, 82 }, ambient = { 196, 160, 140 }, blend = 4, bloom = 0.6, sat = 0.04, clock = 6.35 },
	{ b = 104, fog = { 232, 176, 116 }, ambient = { 214, 190, 160 }, blend = 1.2, bloom = 0.9, sat = 0.08, clock = 6.9 },
	{ b = 152, fog = { 238, 206, 156 }, ambient = { 222, 206, 182 }, blend = 5, bloom = 0.7, sat = 0.05, clock = 8.2 },
	{ b = 196, fog = { 244, 222, 184 }, ambient = { 226, 214, 194 }, blend = 4, bloom = 0.75, sat = 0.05, clock = 9.2 },
}
for _, s in ipairs(SKY) do
	marker("Cielo", s.b, s.fog, { SkyKey = true, At = r3(beat(s.b)), Fog = s.fog, Ambient = s.ambient, Blend = r3(s.blend), Bloom = s.bloom, Saturation = s.sat, Clock = s.clock })
end
do
	local pos = at(beat(104) + P)
	part({ n = "Destello", p = V(pos.X, -2 * DROP + 1, pos.Z), s = V(18, 2, 18), c = { 255, 226, 120 }, m = "Neon", tr = 0.35, a = { Emit = "sparks", At = r3(beat(104)), Duration = 1.6, Rate = 50 } })
	for _, b in ipairs({ 112, 136 }) do
		local q = at(beat(b))
		part({ n = "Polen", p = V(q.X, -2 * DROP + 4, q.Z), s = V(50, 6, 50), c = { 255, 226, 150 }, m = "Neon", tr = 0.35, a = { Emit = "pollen", At = r3(beat(104)), Rate = 10 } })
	end
end
-- (05/11/2026) Solo lo que enseña a jugar, y poco: el dueño, "hay exceso
-- de información". El original no pone nada; aquí, tres frases cortas.
local TEXTS = {
	{ b = 4, dur = 3, text = "Toca para girar, siempre con el golpe" },
	{ b = 80, dur = 2.2, text = "Cuatro seguidos" },
	{ b = 93, dur = 2.8, text = "En el aire no se gira" },
}
for _, tx in ipairs(TEXTS) do
	marker("Texto", tx.b, { 255, 200, 70 }, { Text = tx.text, At = r3(beat(tx.b)), Duration = tx.dur })
end
lap("meta, recogibles y marcadores")

----------------------------------------------------------------------
-- 8. Comprobar con el suelo de verdad (lo mismo que hará el juez)
----------------------------------------------------------------------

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
	end
end
real.deathY = lowest - Run.FALL_OUT
-- El diamante de la caída: en el aire, donde de verdad pasa la línea.
do
	local s = Run.new(real)
	Run.advance(s, beat(FALLS[1]) + 0.28, tapTimes)
	assert(s.air, "a ese segundo la linea va cayendo")
	part({ n = "Diamante", p = V(s.pos.X, s.y + 1, s.pos.Z), s = V(1.6, 1.6, 1.6), c = DIAMOND_COLOR, m = "Neon", tr = 0.35, a = { Diamond = true } })
	table.insert(real.diamonds, { x = r3(s.pos.X), z = r3(s.pos.Z), y = r3(s.y + 1) })
end
local check = Run.play(real, tapTimes, beat(END_BEAT) + 6)
local gotD, gotC = 0, 0
for _ in pairs(check.got.diamonds) do
	gotD += 1
end
for _ in pairs(check.got.crowns) do
	gotC += 1
end
print(string.format("resultado=%s t=%.2f (meta en %.2f) diamantes %d/%d coronas %d/%d", tostring(check.over), check.t, trace.t, gotD, #real.diamonds, gotC, #real.crowns))
if check.over ~= "meta" then
	print("  la linea acabo en", check.pos, "y=", check.y)
end
assert(check.over == "meta", "el nivel se completa con su solucion")
assert(gotD == #real.diamonds and gotC == #real.crowns, "y lo recoge todo")
local function report(name, moved)
	local s = Run.play(real, moved, beat(END_BEAT) + 6)
	local where = ""
	if s.over ~= "meta" then
		where = string.format(" en t=%.2f (golpe %.1f) pos=(%.1f, %.1f) y=%.1f", s.t, (s.t - OFFSET) / P, s.pos.X, s.pos.Z, s.y)
	end
	print(string.format("  %s: %s%s", name, tostring(s.over), where))
	return s.over == "meta"
end
local allOk = true
for _, shift in ipairs({ -0.1, -0.05, 0.05, 0.1 }) do
	local moved = {}
	for _, t in ipairs(tapTimes) do
		table.insert(moved, t + shift)
	end
	allOk = report(string.format("tocando %+.2f s", shift), moved) and allOk
end
-- Un jugador de verdad: mira el camino y toca en cada esquina con un error
-- al azar de hasta 0,13 s en cada toque.
local corners = {}
for k, t in ipairs(tapTimes) do
	corners[k] = at(t)
end
for trial = 1, 8 do
	local s = Run.new(real)
	local taps = {}
	for k = 1, #tapTimes do
		local ahead = (corners[k] - s.pos):Dot(s.dir)
		local tk = s.t + math.max(ahead, 0) / SPEED + (rnd() - 0.5) * 0.2
		tk = math.max(tk, (taps[#taps] or 0) + 0.06, s.t + 0.01)
		table.insert(taps, tk)
		Run.advance(s, tk + Run.STEP * 1.5, taps)
		if s.over then
			break
		end
	end
	allOk = report(string.format("jugador %d (+-0.10 s por toque)", trial), taps) and allOk
end
assert(allOk, "el nivel perdona el margen de toque")
lap("comprobaciones")

----------------------------------------------------------------------
-- 9. Los marcadores de % pintados en el suelo, junto a la línea
----------------------------------------------------------------------

local length = r3(check.t)
for k = 1, 9 do
	local t = length * k / 10
	local pos, dir = at(t)
	local normal = V(-dir.Z, 0, dir.X)
	local p = pos + normal * (HALF - 2.6)
	if not (not clearOfRoad(p.X, p.Z, -0.5)) then
		p = pos - normal * (HALF - 2.6)
	end
	part({ n = "Porcentaje", p = V(p.X, levelAt(t) + 0.03, p.Z), r = { 0, 225, 0 }, s = V(4.4, 0.06, 2.4), c = { 200, 190, 170 }, tr = 1, a = { Label = string.format("%d%%", k * 10) } })
end

----------------------------------------------------------------------
-- 10. Escribir el nivel
----------------------------------------------------------------------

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
local solution = {}
for _, t in ipairs(tapTimes) do
	table.insert(solution, r3(t))
end
-- La portada (la maqueta del menú): la salida con el campamento y el arco.
local cover = { x = 30, z = 14, radius = 62 }
local meta = { audioId = AUDIO, bpm = BPM, firstBeatOffset = OFFSET, length = length, name = "Primera Luz", studsPerBeat = SPB, theme = "alba", updated = 0 }
local lines = {
	"--[[",
	"\tPrimera Luz — el primer nivel del juego (04-05/11/2026).",
	"\tDe la noche en el campamento al amanecer en el valle, con \"Early Morning",
	"\tUplift\" (105 BPM). Son DATOS: se juega como cualquier nivel y se puede",
	"\tcopiar al editor para retocarlo. Lo armó tools/levels/PrimeraLuz.luau",
	"\t(ver allí cómo y por qué).",
	"]]",
	"",
	"return {",
	"\taudioId = " .. encode(AUDIO) .. ",",
	"\tbpm = " .. BPM .. ",",
	"\tcover = " .. encode(cover) .. ",",
	"\tcredits = " .. encode("Música: \"Early Morning Uplift\" · KPM Main Series (APM Music)") .. ",",
	"\tdifficulty = 1,",
	"\tfirstBeatOffset = " .. encode(OFFSET) .. ",",
	"\tlength = " .. encode(length) .. ",",
	"\tname = \"Primera Luz\",",
	"\torder = 1,",
	"\tsolution = " .. encode(solution) .. ",",
	"\tstudsPerBeat = " .. SPB .. ",",
	"\tsubtitle = " .. encode("De la noche en el campamento al amanecer en el valle") .. ",",
	"\ttheme = \"alba\",",
	"\tturns = {},",
	"\tworld = \"primavera\",",
	"\tscene = {",
	"\t\tversion = 1,",
	"\t\tmeta = " .. encode(meta) .. ",",
	"\t\tturns = {},",
	"\t\tobjects = {",
}
for _, obj in ipairs(objects) do
	table.insert(lines, "\t\t\t" .. encode(obj) .. ",")
end
table.insert(lines, "\t\t},")
table.insert(lines, "\t},")
table.insert(lines, "}")
fs.writeFile("src/ReplicatedStorage/DancingLine/Levels/PrimeraLuz.luau", table.concat(lines, "\n") .. "\n")

local total = 0
for _, obj in ipairs(objects) do
	total += obj.t == "model" and #obj.parts or 1
end
local summary = {}
for k, v in pairs(counts) do
	table.insert(summary, k .. "=" .. v)
end
table.sort(summary)
print(string.format("piezas=%d (objetos %d) losas=%d paredes=%d toques=%d duracion=%.1f s recorrido=%.0f studs  %s",
	total, #objects, tileCount, wallCount, #tapTimes, length, TOTAL, table.concat(summary, " ")))
lap("fin")
