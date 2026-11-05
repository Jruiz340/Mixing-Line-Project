--[[
	PRIMERA LUZ — cómo se armó el primer nivel del juego (04-05/11/2026).

	Este script NO es parte del juego: es el cuaderno de quien hizo el nivel.
	Coloca a mano, con números, cada pieza y lo escribe en
	src/ReplicatedStorage/DancingLine/Levels/PrimeraLuz.luau (DATOS: se juega
	como cualquier nivel y se puede copiar al editor). Nada corre al jugar.

	Lo que repiten todos los niveles está en el KIT (tools/lib/LevelKit.luau:
	ritmo, trazo, cámara, camino, terreno, marcadores, comprobación,
	escribir) y el decorado que sirve para más de uno en el CATÁLOGO
	(tools/lib/LevelProps.luau). Cómo se diseña un nivel y lo aprendido:
	tools/levels/MANUAL.md. Aquí solo queda lo de ESTE nivel.

	HISTORIA. 1ª versión (04/11): losas sobre un plano; el dueño: "ultra
	simple, parece un sector de prueba; la gravedad fuerte; la velocidad
	hiper lenta". 2ª (05/11): camino que se forma, escenas por capas, 24,5
	studs/s, gravedad 60, camino estrecho sin paredes, terreno en terrazas,
	cámara alta (tras ver el video del original). 3ª (05/11): entrada como
	el original, menos textos, muelle que sale del agua, ovejas y ave. 4ª
	(05/11, ESTA): EL TERRENO ES EL SUELO. El camino ya no son losas: es una
	franja más del terreno (césped y tierra) y lo dibuja la ESTELA de la
	línea; salirse es caer a la terraza de abajo o chocar con la de arriba;
	caer al agua es perder. Solo el muelle del lago es de tablas.

	LA CANCIÓN: "Early Morning Uplift (c)" (KPM Main Series, cortesía de APM
	Music; Creator Store 9045830879). Medida en Studio sin darle a Probar:
	105,00 BPM, primer golpe a 0,168 s. Por compases: entrada tranquila
	0-11, crece 12-23, casi silencio 24-25 (la respiración), segundo acto
	luminoso 26-49, se apaga 50-52.

	LAS SECCIONES (cada cambio de la canción, un cambio que se ve):
	  1. NOCHE (compases 0-11): el bosque de faroles. Colinas con cañones de
	     agua, pinos en tres capas, faroles que se encienden al pasar,
	     piedras que surgen en cada golpe, luciérnagas, el campamento de la
	     salida y su arco, la luna.
	  2. ALBA (12-23): el lago. Un MUELLE de tablas que sale del agua, con
	     pilotes, nenúfares, juncos, islotes con pino, y farolillos que
	     flotan y DESPEGAN al cielo cuando se vuelve rosa. Cuatro seguidos.
	  3. LA RESPIRACIÓN (24-25): el lago se derrama en cascada; la línea cae
	     por dos terrazas de roca; una bandada.
	  4. AMANECER (26-37): los campos dorados en bancales. Trigo que se mece,
	     vallas, pacas, espantapájaros, faroles que LATEN, estandartes que
	     brotan en cada frase, el molino, cabañas, rebaños y el sol.
	  5. MAÑANA (38-49): el huerto en un prado con mesetas de piedra.
	     Frutales en hileras, jardineras, guirnaldas y arcos que se levantan.
	  6. LA META: puerta de nogal y latón, plaza y celebración.

	DIFICULTAD: el primer nivel. 86 toques en 1:55, siempre en el golpe;
	ráfaga máxima de 4, anunciada; camino de 8; coronas al 24/53/89 % y un
	corazón al 75 %; 10 diamantes (uno se coge cayendo). Marcadores 10-90 %
	pintados en el camino.

	Uso, desde dancing-line:   lune run tools/levels/PrimeraLuz
]]

local Kit = require("../lib/LevelKit")
local LevelProps = require("../lib/LevelProps")

----------------------------------------------------------------------
-- La canción, los toques y las secciones
----------------------------------------------------------------------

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

--[[
	Las secciones: cómo se FORMA el camino (form), de qué es (route) y qué
	terreno lo rodea (terrain; ver LevelKit, sculpt).
]]
local SECTIONS = {
	{ id = "noche", b0 = -10, b1 = 48, form = "rise",
		route = { cap = { 74, 104, 82 }, body = { 74, 76, 90 }, bodyMat = "Slate" },
		terrain = { profile = "hills", cap = { 66, 96, 76 }, body = { 74, 76, 90 }, bodyMat = "Slate" } },
	{ id = "alba", b0 = 48, b1 = 96, form = "float",
		route = { style = "planks", tile = { { 150, 108, 72 }, { 136, 96, 62 } }, mat = "WoodPlanks", thick = 0.8 },
		terrain = { profile = "lake" } },
	{ id = "caida", b0 = 96, b1 = 104, form = "rise",
		route = { cap = { 112, 140, 96 }, body = { 110, 104, 98 }, bodyMat = "Slate" },
		terrain = { profile = "rocks", cap = { 104, 134, 90 }, body = { 110, 104, 98 }, bodyMat = "Slate" } },
	{ id = "amanecer", b0 = 104, b1 = 152, form = "rise",
		route = { cap = { 156, 166, 96 }, body = { 146, 116, 84 }, bodyMat = "Sandstone" },
		terrain = { profile = "fields", near = 16, caps = { { 176, 170, 96 }, { 140, 160, 88 }, { 200, 172, 108 } }, body = { 146, 116, 84 }, bodyMat = "Sandstone" } },
	{ id = "manana", b0 = 152, b1 = 400, form = "side",
		route = { cap = { 136, 172, 100 }, body = { 178, 164, 138 }, bodyMat = "Limestone" },
		terrain = { profile = "meadow", cap = { 128, 164, 94 }, body = { 178, 164, 138 }, bodyMat = "Limestone" } },
}

local L = Kit.begin({
	id = "PrimeraLuz", bpm = 105, offset = 0.168, spb = 14,
	width = 8, depth = 3, drop = 10, falls = { 97, 100.5 },
	taps = TAPS, endBeat = 202, sections = SECTIONS, seed = 20261105,
})
local AUDIO = "rbxassetid://9045830879"

-- Los nombres cortos que usa el decorado de abajo.
local V, r3, mix, lap = L.V, L.r3, L.mix, L.lap
local P, OFFSET, beat, at, levelAt = L.P, L.OFFSET, L.beat, L.at, L.levelAt
local WIDTH, HALF, DEPTH, DROP, FALLS, END_BEAT = L.WIDTH, L.HALF, L.DEPTH, L.DROP, L.FALLS, L.END_BEAT
local part, model, rnd, pick, count, counts = L.part, L.model, L.rnd, L.pick, L.count, L.counts
local take, farEnough, besideRoad, clearOfRoad = L.take, L.farEnough, L.besideRoad, L.clearOfRoad
local walk, routeAt, distAtTime, TOTAL = L.walk, L.routeAt, L.distAtTime, L.TOTAL
local diag, DN, fallDir, fallEdges = L.diag, L.DN, L.fallDir, L.fallEdges
local finishPos, finishDir = L.finishPos, L.finishDir

----------------------------------------------------------------------
-- La cámara (alta y empinada, como el original), el camino y el terreno
----------------------------------------------------------------------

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
L.camera(CAM)
local viewClear = L.viewClear
L.route()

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
L.sculpt({ flats = FLATS })
local groundTop = L.groundTop

-- El catálogo de decorado.
local Props = LevelProps.bind(L)
local pine, rock, hayStack, cabin, windmill, fruitTree = Props.pine, Props.rock, Props.hayStack, Props.cabin, Props.windmill, Props.fruitTree

local D_ALBA, D_CAIDA, D_AMANECER, D_MANANA = distAtTime(beat(48)), distAtTime(beat(96)), distAtTime(beat(104)), distAtTime(beat(152))

----------------------------------------------------------------------
-- El decorado, por secciones y por capas
----------------------------------------------------------------------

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

-- 5e2. LA VIDA (del video del original; del catálogo): rebaños de ovejas
-- que cruzan un llano mientras pasas, y un ave que acompaña a la línea.
Props.flocks({ 18, 36, 110, 122, 134, 146, 160, 176 })
Props.birds({ 60, 116, 164 })
lap("vida")

-- 5f. LAS MONTAÑAS del fondo (catálogo): de noche azuladas, al alba malva,
-- de día salvia.
Props.mountains(function(sec)
	return sec.id == "noche" and { 52, 58, 76 } or (sec.id == "alba" and { 92, 78, 104 } or { 120, 128, 110 })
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

L.startMarker()
L.diamonds({ 12, 30, 52.5, 75, 111, 129, 145, 163, 185 })
L.crowns({ 46, 106, 178 })
L.checkpoint(150)
L.cameraKeys(21)
L.skyKeys({
	-- (05/11/2026: más clara; de noche "azul", no negra: el camino y las
	-- terrazas tienen que leerse desde el primer segundo)
	{ b = 0, fog = { 66, 78, 122 }, ambient = { 182, 188, 226 }, blend = 0.1, bloom = 0.5, sat = -0.02, clock = 6.2 },
	{ b = 48, fog = { 96, 86, 134 }, ambient = { 190, 180, 214 }, blend = 6, bloom = 0.5, sat = 0, clock = 6.3 },
	{ b = 72, fog = { 152, 110, 132 }, ambient = { 204, 180, 190 }, blend = 8, bloom = 0.55, sat = 0, clock = 6.4 },
	{ b = 94, fog = { 186, 110, 82 }, ambient = { 196, 160, 140 }, blend = 4, bloom = 0.6, sat = 0.04, clock = 6.35 },
	{ b = 104, fog = { 232, 176, 116 }, ambient = { 214, 190, 160 }, blend = 1.2, bloom = 0.9, sat = 0.08, clock = 6.9 },
	{ b = 152, fog = { 238, 206, 156 }, ambient = { 222, 206, 182 }, blend = 5, bloom = 0.7, sat = 0.05, clock = 8.2 },
	{ b = 196, fog = { 244, 222, 184 }, ambient = { 226, 214, 194 }, blend = 4, bloom = 0.75, sat = 0.05, clock = 9.2 },
})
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
L.texts({
	{ b = 4, dur = 3, text = "Toca para girar, siempre con el golpe" },
	{ b = 80, dur = 2.2, text = "Cuatro seguidos" },
	{ b = 93, dur = 2.8, text = "En el aire no se gira" },
})
lap("meta, recogibles y marcadores")

----------------------------------------------------------------------
-- 8. Comprobar con el juez, los % y escribir
----------------------------------------------------------------------

-- Un diamante en el aire, donde de verdad pasa la línea en la primera caída.
local length = L.verify({ airDiamonds = { beat(FALLS[1]) + 0.28 } })
L.percentLabels(length)
L.write({
	name = "Primera Luz", length = length, audio = AUDIO, theme = "alba", world = "primavera",
	order = 1, difficulty = 1,
	subtitle = "De la noche en el campamento al amanecer en el valle",
	credits = "Música: \"Early Morning Uplift\" · KPM Main Series (APM Music)",
	-- La portada (la maqueta del menú): la salida con el campamento y el arco.
	cover = { x = 30, z = 14, radius = 62 },
	header = {
		"Primera Luz — el primer nivel del juego (04-05/11/2026).",
		"De la noche en el campamento al amanecer en el valle, con \"Early Morning",
		"Uplift\" (105 BPM). Son DATOS: se juega como cualquier nivel y se puede",
		"copiar al editor para retocarlo. Lo armó tools/levels/PrimeraLuz.luau",
		"(ver allí cómo y por qué) con el kit de tools/lib.",
	},
})
local _ = { WIDTH, HALF, DEPTH, END_BEAT, OFFSET, levelAt, routeAt, mix, pick, counts, finishDir, fallEdges, count }
