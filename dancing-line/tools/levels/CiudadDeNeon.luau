--[[
	CIUDAD DE NEÓN — cómo se armó el nivel (05/10/2026).

	Este script NO es parte del juego: es el cuaderno de quien hizo el nivel.
	Coloca a mano, con números, cada pieza del nivel y lo escribe en
	src/ReplicatedStorage/DancingLine/Levels/CiudadDeNeon.luau, que es
	DATOS (un nivel como cualquier otro: se juega, se copia al editor y se
	retoca allí). Nada de esto corre al jugar.

	La canción: "Neon Beats" (Creator Store, 100211958181285), medida en
	Studio sin darle a Probar (AudioPlayer + AudioAnalyzer en modo edición):
	128.00 BPM, primer golpe a los 0.016 s, 142 s. Estructura en compases
	de 4 golpes: intro 0-3, subida 4-15, drop 16-31, drop 2 32-47, calma
	48-63, final 64-75.

	Cómo se hace: los toques (en golpes) y los saltos van en listas; la
	simulación DEL JUEGO (Run.luau) recorre el nivel con un suelo infinito y
	dice por dónde pasa la línea; con ese trazo se ponen las carreteras
	(anchas, con bordillos de neón que matan), los huecos de los saltos, el
	decorado, la cámara y el cielo. Al final se vuelve a correr con el suelo
	de verdad para comprobar que se completa recogiendo todo.

	Uso, desde dancing-line:   lune run tools/levels/CiudadDeNeon
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local Vector3 = roblox.Vector3

local function loadModule(path)
	local source = fs.readFile(path)
	local chunk = luau.load(source, {
		debugName = path,
		environment = { Vector3 = Vector3 },
	})
	return chunk()
end
local Run = loadModule("src/ReplicatedStorage/DancingLine/Run.luau")

----------------------------------------------------------------------
-- La canción y el ritmo
----------------------------------------------------------------------

local AUDIO = "rbxassetid://100211958181285"
local BPM = 128
local OFFSET = 0.016
local SPB = 8 -- studs por golpe a la velocidad de salida
local P = 60 / BPM
local SPEED = SPB * BPM / 60
local function beat(b)
	return OFFSET + b * P
end

-- Las secciones (en golpes), con su color de neón y el ancho de la carretera.
local SECTIONS = {
	{ id = "intro", b0 = 0, b1 = 16, color = { 90, 230, 255 }, width = 20, fog = { 12, 12, 30 } },
	{ id = "subida", b0 = 16, b1 = 64, color = { 170, 120, 255 }, width = 20, fog = { 26, 14, 50 } },
	{ id = "drop", b0 = 64, b1 = 128, color = { 255, 74, 170 }, width = 16, fog = { 34, 8, 44 } },
	{ id = "drop2", b0 = 128, b1 = 192, color = { 255, 150, 60 }, width = 16, fog = { 40, 16, 30 } },
	{ id = "calma", b0 = 192, b1 = 256, color = { 110, 180, 255 }, width = 20, fog = { 8, 12, 34 } },
	{ id = "final", b0 = 256, b1 = 400, color = { 255, 214, 70 }, width = 16, fog = { 44, 14, 40 } },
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

-- LOS TOQUES, en golpes (medio golpe = contratiempo). Cada uno gira 90°.
local TAPS = {
	-- intro: uno por compás
	4, 8, 12,
	-- subida: cada dos golpes, y el último compás a cada golpe
	16, 18, 20, 22, 24, 26, 28, 30, 32, 34, 36, 38, 40, 42, 44, 46, 48, 50, 52, 54, 56, 58, 60, 61, 62, 63,
	-- drop
	64, 65, 66, 67, 69, 71, 72, 73, 74, 75, 77, 79,
	83, 84, 86, 88, 89, 90, 91, 93, 95,
	96, 97, 98, 99, 100, 101, 102, 103, 105, 107, 109, 111,
	112, 113, 114, 115, 119, 120, 122, 124, 126,
	-- drop 2: con contratiempos
	128, 129, 130, 131, 132, 133.5, 135, 136, 137, 138, 139,
	143, 144, 145.5, 147, 148, 149, 150, 151, 152, 154, 156, 157, 158, 159,
	160, 161.5, 163, 164, 165, 166, 167, 168, 170, 172, 173, 174, 175,
	179, 180, 181.5, 183, 184, 185, 186, 187, 188, 190,
	-- calma: uno por compás
	192, 196, 200, 204, 208, 212, 216, 220, 224, 228, 232, 236, 240, 244, 248, 252,
	-- final
	256, 257, 258, 259, 260, 261, 262, 263,
	267, 268, 269, 270, 272, 274, 276, 277, 278, 279,
	283, 284, 285, 286, 287, 288, 290, 292, 294, 296,
}
-- (Tras cada salto se aterriza justo antes del golpe +2: el siguiente toque
-- va en el +3, para que quien toque un pelo antes no lo haga en el aire.)
-- LOS SALTOS: en el golpe en que se pisa el impulso; se vuela dos golpes.
local JUMPS = { 80, 116, 140, 176, 264, 280 }
-- Cambios de velocidad (en el segundo de la canción).
local SPEEDS = {
	{ b = 192, speed = SPEED * 0.85 },
	{ b = 256, speed = SPEED * 1.15 },
}
local END_BEAT = 300 -- la meta: donde está la línea en este golpe

-- Cuánto sube el impulso para volar dos golpes justos: v = g T / 2.
local AIR = 2 * P
local RISE = (Run.GRAVITY * AIR / 2) ^ 2 / (2 * Run.GRAVITY)

local tapTimes = {}
for _, b in ipairs(TAPS) do
	table.insert(tapTimes, beat(b))
end
for i = 2, #tapTimes do
	assert(tapTimes[i] > tapTimes[i - 1], "los toques van en orden: " .. i)
end

----------------------------------------------------------------------
-- 1. El trazo, con un suelo infinito
----------------------------------------------------------------------

local function baseWorld()
	local times = {}
	for _, s in ipairs(SPEEDS) do
		table.insert(times, { t = beat(s.b), speed = s.speed })
	end
	return {
		start = { x = 0, z = 0, y = 1, dir = Vector3.new(1, 0, 0) },
		finishes = {},
		speed = SPEED,
		floors = { { x0 = -1e5, x1 = 1e5, z0 = -1e5, z1 = 1e5, y = 0, y0 = -1 } },
		solids = {},
		turns = {},
		turnTimes = {},
		boosts = {},
		jumps = {},
		times = times,
		diamonds = {},
		crowns = {},
		hearts = {},
		deathY = -1000,
	}
end

local world = baseWorld()
-- Los impulsos, uno a uno: donde está la línea en su golpe.
local pads = {}
for _, jb in ipairs(JUMPS) do
	local s = Run.new(world)
	Run.advance(s, beat(jb) - 1e-6, tapTimes)
	assert(not s.air, "un salto empieza en el suelo: " .. jb)
	-- El impulso cubre TODO el ancho de la carretera (si no, quien gira un
	-- pelo antes o despues pasa a su lado y se cae al canal), y tiene 3 de
	-- fondo: se pisa justo en su golpe.
	local c = s.pos + s.dir * 1.6
	local across = sectionAt(beat(jb)).width - 1
	local hx = s.dir.X ~= 0 and 1.5 or across / 2
	local hz = s.dir.Z ~= 0 and 1.5 or across / 2
	local pad = { x0 = c.X - hx, x1 = c.X + hx, z0 = c.Z - hz, z1 = c.Z + hz, rise = RISE }
	table.insert(world.jumps, pad)
	table.insert(pads, { center = c, dir = s.dir, beat = jb, size = Vector3.new(hx * 2, 0.3, hz * 2) })
	-- Ningún toque mientras vuela, ni justo al aterrizar.
	for _, t in ipairs(tapTimes) do
		assert(not (t > beat(jb) - P * 0.5 and t < beat(jb) + AIR + P * 0.5), "toque pegado al salto " .. jb)
	end
end

local trace = Run.new(world)
Run.advance(trace, beat(END_BEAT), tapTimes)
assert(not trace.over, "el trazo no se acaba antes de tiempo")
local finishPos = trace.pos
local finishDir = trace.dir

-- Dónde está la línea en un segundo (para poner cosas en su camino).
local function at(t)
	local s = Run.new(world)
	Run.advance(s, t, tapTimes)
	return s.pos, s.y, s.dir
end

-- Los tramos: { a, b, dir, t0, t1, air, endKind, startKind }.
local points = table.clone(trace.path)
table.insert(points, { kind = "end", pos = finishPos, y = 0, t = trace.t, dir = finishDir })
local segments = {}
local inAir = false
for i = 1, #points - 1 do
	local p, q = points[i], points[i + 1]
	if p.kind == "air" then
		inAir = true
	elseif p.kind == "land" then
		inAir = false
	end
	local d = q.pos - p.pos
	if d.Magnitude > 1e-3 then
		table.insert(segments, {
			a = p.pos, b = q.pos, dir = d.Unit, t0 = p.t, t1 = q.t,
			air = inAir, startKind = p.kind, endKind = q.kind,
		})
	end
end

----------------------------------------------------------------------
-- 2. Las carreteras: rectángulos, y de ahí una rejilla de 1 stud
----------------------------------------------------------------------

local roads = {} -- { x0, x1, z0, z1, section }
local gaps = {} -- donde no hay suelo ni bordillo (los saltos)
for _, seg in ipairs(segments) do
	local sec, si = sectionAt((seg.t0 + seg.t1) / 2)
	local half = sec.width / 2
	if seg.air then
		-- El hueco del salto: del despegue + 3 al aterrizaje - 3.
		local a = seg.a + seg.dir * 3
		local b = seg.b - seg.dir * 3
		table.insert(gaps, {
			x0 = math.min(a.X, b.X) - (seg.dir.X == 0 and half or 0),
			x1 = math.max(a.X, b.X) + (seg.dir.X == 0 and half or 0),
			z0 = math.min(a.Z, b.Z) - (seg.dir.Z == 0 and half or 0),
			z1 = math.max(a.Z, b.Z) + (seg.dir.Z == 0 and half or 0),
			section = si,
		})
	else
		local back = (seg.startKind == "land") and 3 or half
		local front = (seg.endKind == "air") and 3 or (seg.endKind == "end" and 14 or half)
		local a = seg.a - seg.dir * back
		local b = seg.b + seg.dir * front
		table.insert(roads, {
			x0 = math.min(a.X, b.X) - (seg.dir.X == 0 and half or 0),
			x1 = math.max(a.X, b.X) + (seg.dir.X == 0 and half or 0),
			z0 = math.min(a.Z, b.Z) - (seg.dir.Z == 0 and half or 0),
			z1 = math.max(a.Z, b.Z) + (seg.dir.Z == 0 and half or 0),
			section = si,
		})
	end
end

local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
for _, r in ipairs(roads) do
	minX, maxX = math.min(minX, r.x0), math.max(maxX, r.x1)
	minZ, maxZ = math.min(minZ, r.z0), math.max(maxZ, r.z1)
end
local GX0, GZ0 = math.floor(minX) - 2, math.floor(minZ) - 2
local NX, NZ = math.ceil(maxX) - GX0 + 3, math.ceil(maxZ) - GZ0 + 3
-- cell[i][j]: sección de la carretera en la celda (centro en GX0+i-0.5, GZ0+j-0.5), o nil.
local cell, gapCell = {}, {}
local function inside(r, x, z)
	return x >= r.x0 and x <= r.x1 and z >= r.z0 and z <= r.z1
end
for i = 1, NX + 2 do
	cell[i], gapCell[i] = {}, {}
end
-- Cada rectangulo pinta solo sus celdas (centro dentro).
local function paint(r, grid, keepMin)
	local i0 = math.max(1, math.ceil(r.x0 - GX0 + 0.5))
	local i1 = math.min(NX, math.floor(r.x1 - GX0 + 0.5))
	local j0 = math.max(1, math.ceil(r.z0 - GZ0 + 0.5))
	local j1 = math.min(NZ, math.floor(r.z1 - GZ0 + 0.5))
	for i = i0, i1 do
		local col = grid[i]
		for j = j0, j1 do
			if keepMin then
				col[j] = col[j] and math.min(col[j], r.section) or r.section
			else
				col[j] = r.section
			end
		end
	end
end
for _, r in ipairs(roads) do
	paint(r, cell, true)
end
for _, g in ipairs(gaps) do
	paint(g, gapCell, false)
end
for i = 1, NX do
	for j = 1, NZ do
		if cell[i][j] then
			gapCell[i][j] = nil
		end
	end
end
local _ = inside
local function road(i, j)
	return cell[i] and cell[i][j]
end
local function gapAt(i, j)
	return gapCell[i] and gapCell[i][j]
end

----------------------------------------------------------------------
-- 3. Las piezas
----------------------------------------------------------------------

local objects = {}
local function r3(n)
	return math.floor(n * 1000 + 0.5) / 1000
end
local function part(t)
	local obj = {
		t = "part", shape = t.shape or "Block",
		p = { r3(t.p.X), r3(t.p.Y), r3(t.p.Z) },
		r = t.r or { 0, 0, 0 },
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
	return { math.floor(c[1] + (to[1] - c[1]) * k), math.floor(c[2] + (to[2] - c[2]) * k), math.floor(c[3] + (to[3] - c[3]) * k) }
end

-- 3a. El suelo de la carretera: baldosas de hasta 12x12 (mismo tramo),
-- que SUBEN desde abajo cuando la línea se acerca (Anim rise por Area).
local used = {}
for i = 1, NX do
	used[i] = {}
end
local TILE = 12
local tileCount = 0
for j = 1, NZ do
	for i = 1, NX do
		local sec = road(i, j)
		if sec and not used[i][j] then
			-- crecer en X
			local w = 1
			while w < TILE and road(i + w, j) == sec and not used[i + w][j] do
				w += 1
			end
			-- crecer en Z
			local h = 1
			local ok = true
			while ok and h < TILE do
				for k = 0, w - 1 do
					if road(i + k, j + h) ~= sec or used[i + k][j + h] then
						ok = false
						break
					end
				end
				if ok then
					h += 1
				end
			end
			for a = 0, w - 1 do
				for b = 0, h - 1 do
					used[i + a][j + b] = true
				end
			end
			tileCount += 1
			local cx = GX0 + i - 1 + w / 2
			local cz = GZ0 + j - 1 + h / 2
			-- Ajedrez muy suave: el suelo se lee como baldosas.
			local light = ((math.floor(cx / TILE) + math.floor(cz / TILE)) % 2 == 0)
			local base = light and { 240, 242, 252 } or { 220, 224, 244 }
			part({
				n = "Suelo", p = Vector3.new(cx, -0.5, cz), s = Vector3.new(w, 1, h),
				c = mix(base, 0.12, SECTIONS[sec].color),
				a = { Floor = true, Anim = "rise", Area = 46, Spread = 22, Easing = "back" },
			})
		end
	end
end

-- 3b. Los bordillos de neón: en cada borde entre carretera y lo que no es
-- carretera (salvo los huecos de los saltos). Sólidos: chocar es perder.
local CURB_H, CURB_T = 1.2, 0.8
local function curbRun(x0, z0, x1, z1, sec, horizontal)
	local c = SECTIONS[sec].color
	local len = horizontal and (x1 - x0) or (z1 - z0)
	local center = Vector3.new((x0 + x1) / 2, CURB_H / 2, (z0 + z1) / 2)
	local size = horizontal and Vector3.new(len, CURB_H, CURB_T) or Vector3.new(CURB_T, CURB_H, len)
	part({ n = "Bordillo", p = center, s = size, c = c, m = "Neon", a = { Solid = true } })
end
-- Bordes paralelos a X (entre j y j+1), recorridos en X y unidos.
for j = 0, NZ do
	local runStart, runSec, runOut = nil, nil, nil
	for i = 1, NX + 1 do
		local a, b = road(i, j), road(i, j + 1)
		local edge, sec, out = nil, nil, nil
		if a and not b and not gapAt(i, j + 1) then
			edge, sec, out = true, a, 1
		elseif b and not a and not gapAt(i, j) then
			edge, sec, out = true, b, -1
		end
		if edge and runStart and sec == runSec and out == runOut then
			-- sigue
		else
			if runStart then
				local z = GZ0 + j + runOut * CURB_T / 2
				curbRun(GX0 + runStart - 1, z, GX0 + i - 1, z, runSec, true)
			end
			runStart, runSec, runOut = nil, nil, nil
			if edge then
				runStart, runSec, runOut = i, sec, out
			end
		end
	end
end
for i = 0, NX do
	local runStart, runSec, runOut = nil, nil, nil
	for j = 1, NZ + 1 do
		local a, b = road(i, j), road(i + 1, j)
		local edge, sec, out = nil, nil, nil
		if a and not b and not gapAt(i + 1, j) then
			edge, sec, out = true, a, 1
		elseif b and not a and not gapAt(i, j) then
			edge, sec, out = true, b, -1
		end
		if edge and runStart and sec == runSec and out == runOut then
			-- sigue
		else
			if runStart then
				local x = GX0 + i + runOut * CURB_T / 2
				curbRun(x, GZ0 + runStart - 1, x, GZ0 + j - 1, runSec, false)
			end
			runStart, runSec, runOut = nil, nil, nil
			if edge then
				runStart, runSec, runOut = j, sec, out
			end
		end
	end
end

-- 3c. Los saltos: el impulso y, en el hueco, un canal de luz.
for _, pad in ipairs(pads) do
	part({
		n = "Impulso", p = pad.center + Vector3.new(0, 0.15, 0),
		s = pad.size, c = { 120, 220, 255 }, m = "Neon", tr = 0.1,
		a = { Jump = true, Rise = r3(RISE) },
	})
end
for _, g in ipairs(gaps) do
	local c = SECTIONS[g.section].color
	part({
		n = "Canal", p = Vector3.new((g.x0 + g.x1) / 2, -0.38, (g.z0 + g.z1) / 2),
		s = Vector3.new(g.x1 - g.x0, 0.1, g.z1 - g.z0), c = { 40, 150, 255 }, m = "Neon", tr = 0.2,
		a = { Anim = "pulse" },
	})
end

-- 3d. El suelo de la ciudad: grandes losas oscuras y una cuadrícula de
-- neón tenue cada 32 studs (no se pisa: es paisaje).
local M = 160
local gx0, gx1 = math.floor((minX - M) / 32) * 32, math.ceil((maxX + M) / 32) * 32
local gz0, gz1 = math.floor((minZ - M) / 32) * 32, math.ceil((maxZ + M) / 32) * 32
for x = gx0, gx1 - 1, 1024 do
	for z = gz0, gz1 - 1, 1024 do
		local w = math.min(1024, gx1 - x)
		local h = math.min(1024, gz1 - z)
		part({ n = "Ciudad", p = Vector3.new(x + w / 2, -0.9, z + h / 2), s = Vector3.new(w, 1, h), c = { 36, 32, 74 } })
	end
end
for x = gx0, gx1, 32 do
	part({ n = "Rejilla", p = Vector3.new(x, -0.38, (gz0 + gz1) / 2), s = Vector3.new(0.3, 0.05, gz1 - gz0), c = { 110, 90, 230 }, m = "Neon", tr = 0.45 })
end
for z = gz0, gz1, 32 do
	part({ n = "Rejilla", p = Vector3.new((gx0 + gx1) / 2, -0.38, z), s = Vector3.new(gx1 - gx0, 0.05, 0.3), c = { 110, 90, 230 }, m = "Neon", tr = 0.45 })
end

-- LAS ACERAS: una franja de 6 studs alrededor de toda la carretera, un
-- poco mas clara que la ciudad. Asi la carretera no flota sobre el vacio:
-- es una avenida de una ciudad.
local walk = {}
for i = 1, NX + 2 do
	walk[i] = {}
end
local WALK = 6
for i = 1, NX do
	for j = 1, NZ do
		if road(i, j) then
			for di = -WALK, WALK do
				for dj = -WALK, WALK do
					local a, b = i + di, j + dj
					if a >= 1 and a <= NX and b >= 1 and b <= NZ and not road(a, b) and not gapAt(a, b) then
						walk[a][b] = true
					end
				end
			end
		end
	end
end
local walkUsed = {}
for i = 1, NX + 2 do
	walkUsed[i] = {}
end
local walkCount = 0
for j = 1, NZ do
	for i = 1, NX do
		if walk[i][j] and not walkUsed[i][j] then
			local w = 1
			while w < 40 and walk[i + w] and walk[i + w][j] and not walkUsed[i + w][j] do
				w += 1
			end
			local h = 1
			local ok = true
			while ok and h < 40 do
				for k = 0, w - 1 do
					if not walk[i + k][j + h] or walkUsed[i + k][j + h] then
						ok = false
						break
					end
				end
				if ok then
					h += 1
				end
			end
			for a = 0, w - 1 do
				for b = 0, h - 1 do
					walkUsed[i + a][j + b] = true
				end
			end
			walkCount += 1
			part({ n = "Acera", p = Vector3.new(GX0 + i - 1 + w / 2, -0.45, GZ0 + j - 1 + h / 2), s = Vector3.new(w, 0.5, h), c = { 80, 72, 140 } })
		end
	end
end

-- Distancia (en celdas) de un punto a la carretera más cercana (hasta 6).
local function clearOfRoad(x, z, margin)
	local ci, cj = math.floor(x - GX0) + 1, math.floor(z - GZ0) + 1
	for di = -margin, margin do
		for dj = -margin, margin do
			if road(ci + di, cj + dj) or gapAt(ci + di, cj + dj) then
				return false
			end
		end
	end
	return true
end

-- Un número fijo "al azar" (siempre el mismo): el nivel sale igual siempre.
local seed = 20251005
local function rnd()
	seed = (seed * 1103515245 + 12345) % 2147483648
	return seed / 2147483648
end

-- 3e. Los rascacielos del fondo, a los dos lados de la diagonal.
local diag = (finishPos - Vector3.new(0, 0, 0))
local along = diag.Unit
local side = Vector3.new(-along.Z, 0, along.X)
local buildings = 0
for k = -3, math.ceil(diag.Magnitude / 26) + 3 do
	for _, sgn in ipairs({ -1, 1 }) do
		local dist = 80 + rnd() * 90
		local base = along * (k * 26 + rnd() * 12) + side * (sgn * dist)
		if clearOfRoad(base.X, base.Z, 10) then
			local w = 10 + rnd() * 12
			local d = 10 + rnd() * 12
			local h = 30 + rnd() * 110
			local tint = SECTIONS[1 + math.floor(rnd() * #SECTIONS)].color
			model("Rascacielos", nil, {
				{ n = "Torre", p = Vector3.new(base.X, h / 2 - 0.4, base.Z), s = Vector3.new(w, h, d), c = { 26, 24, 54 } },
				{ n = "Azotea", p = Vector3.new(base.X, h - 0.2, base.Z), s = Vector3.new(w + 0.6, 0.6, d + 0.6), c = tint, m = "Neon" },
				{ n = "Franja", p = Vector3.new(base.X - w / 2, h / 2, base.Z - d / 2), s = Vector3.new(0.5, h * 0.9, 0.5), c = tint, m = "Neon" },
				{ n = "Franja", p = Vector3.new(base.X + w / 2, h / 2, base.Z + d / 2), s = Vector3.new(0.5, h * 0.9, 0.5), c = tint, m = "Neon" },
			})
			buildings += 1
		end
	end
end

-- 3e'. LAS MANZANAS: edificios bajos y medianos cerca de la avenida, con
-- franjas de ventanas de neon. Mas bajos cuanto mas cerca (no tapan la
-- camara, que va detras de la linea en diagonal).
-- Distancia a la carretera en celdas de 4 studs (busqueda en anchura).
local CG = 4
local CNX, CNZ = math.ceil(NX / CG) + 1, math.ceil(NZ / CG) + 1
local dist = {}
local queue, head = {}, 1
for ci = 1, CNX do
	dist[ci] = {}
end
for i = 1, NX do
	for j = 1, NZ do
		if road(i, j) or gapAt(i, j) then
			local ci, cj = (i - 1) // CG + 1, (j - 1) // CG + 1
			if not dist[ci][cj] then
				dist[ci][cj] = 0
				table.insert(queue, { ci, cj })
			end
		end
	end
end
while head <= #queue do
	local c = queue[head]
	head += 1
	local d = dist[c[1]][c[2]]
	for _, o in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
		local a, b = c[1] + o[1], c[2] + o[2]
		if a >= 1 and a <= CNX and b >= 1 and b <= CNZ and dist[a][b] == nil and d < 14 then
			dist[a][b] = d + 1
			table.insert(queue, { a, b })
		end
	end
end
local function distAt(x, z)
	local ci, cj = math.floor((x - GX0) / CG) + 1, math.floor((z - GZ0) / CG) + 1
	return dist[ci] and dist[ci][cj] or 99
end
local blocks = 0
for x = GX0, GX0 + NX, 19 do
	for z = GZ0, GZ0 + NZ, 19 do
		local px, pz = x + (rnd() - 0.5) * 4, z + (rnd() - 0.5) * 4
		local d = distAt(px, pz)
		if d >= 4 and d <= 12 and clearOfRoad(px, pz, 12) then
			local w, dd = 8 + rnd() * 4, 8 + rnd() * 4
			local h = 5 + (d - 4) * 3 + rnd() * 10
			local sec = SECTIONS[1 + (blocks % #SECTIONS)]
			local glow = sec.color
			local parts = {
				{ n = "Edificio", p = Vector3.new(px, h / 2 - 0.4, pz), s = Vector3.new(w, h, dd), c = { 58, 52, 110 } },
				{ n = "Cornisa", p = Vector3.new(px, h - 0.1, pz), s = Vector3.new(w + 0.8, 0.5, dd + 0.8), c = glow, m = "Neon" },
			}
			-- Franjas de ventanas: una cada 4 studs de alto.
			for y = 3, h - 2, 6 do
				table.insert(parts, { n = "Ventanas", p = Vector3.new(px, y, pz), s = Vector3.new(w + 0.2, 0.6, dd + 0.2), c = mix(glow, 0.45), m = "Neon", tr = 0.25 })
			end
			model("Manzana", nil, parts)
			blocks += 1
		end
	end
end

-- 3f. Decorado junto a la carretera, por secciones.
local function sideSpots(seg, every)
	local spots = {}
	local len = (seg.b - seg.a).Magnitude
	local normal = Vector3.new(-seg.dir.Z, 0, seg.dir.X)
	local d = every / 2
	while d < len do
		table.insert(spots, { pos = seg.a + seg.dir * d, normal = normal })
		d += every
	end
	return spots
end
local pillars, bars, cubes, arches = 0, 0, 0, 0
for _, seg in ipairs(segments) do
	if not seg.air then
		local sec, si = sectionAt((seg.t0 + seg.t1) / 2)
		local half = sec.width / 2
		local secStart = beat(sec.b0)
		if sec.id == "drop" or sec.id == "drop2" or sec.id == "final" then
			-- Pilares con un cubo de neón que LATE con cada golpe.
			for _, spot in ipairs(sideSpots(seg, 16)) do
				for _, sgn in ipairs({ -1, 1 }) do
					local p = spot.pos + spot.normal * (sgn * (half + 4))
					if clearOfRoad(p.X, p.Z, 2) then
						local h = 6 + (pillars % 3) * 3
						part({ n = "Pilar", shape = "Cylinder", p = Vector3.new(p.X, h / 2 - 0.4, p.Z), r = { 0, 0, 90 }, s = Vector3.new(h, 1.6, 1.6), c = { 40, 36, 80 } })
						part({ n = "Latido", p = Vector3.new(p.X, h + 0.8, p.Z), r = { 45, 45, 0 }, s = Vector3.new(1.8, 1.8, 1.8), c = sec.color, m = "Neon", a = { Anim = "pulse", At = r3(secStart) } })
						pillars += 1
					end
				end
			end
			-- Ecualizadores: cinco barras que laten, a un lado.
			for _, spot in ipairs(sideSpots(seg, 40)) do
				local sgn = (bars % 2 == 0) and 1 or -1
				local base = spot.pos + spot.normal * (sgn * (half + 9))
				local ok = true
				for k = -2, 2 do
					local p = base + seg.dir * (k * 2.2)
					if not clearOfRoad(p.X, p.Z, 2) then
						ok = false
					end
				end
				if ok then
					local heights = { 4, 7, 10, 6, 3 }
					for k = -2, 2 do
						local p = base + seg.dir * (k * 2.2)
						local h = heights[k + 3] + (bars % 3)
						part({ n = "Ecualizador", p = Vector3.new(p.X, h / 2 - 0.4, p.Z), s = Vector3.new(1.6, h, 1.6), c = mix(sec.color, (k + 2) / 6), m = "Neon", tr = 0.1, a = { Anim = "pulse", At = r3(secStart + (k + 2) * P / 4) } })
					end
					bars += 1
				end
			end
		elseif sec.id == "calma" or sec.id == "intro" then
			-- Cubos de luz que flotan y se mecen, tranquilos.
			for _, spot in ipairs(sideSpots(seg, 14)) do
				local sgn = (cubes % 2 == 0) and 1 or -1
				local p = spot.pos + spot.normal * (sgn * (half + 6))
				if clearOfRoad(p.X, p.Z, 3) then
					part({ n = "CuboFlotante", p = Vector3.new(p.X, 5 + (cubes % 3), p.Z), r = { 30, 45, 0 }, s = Vector3.new(2.2, 2.2, 2.2), c = mix(sec.color, 0.25), m = "Neon", tr = 0.2, a = { Anim = "bob", Amplitude = 0.8, Speed = 1.4 } })
					cubes += 1
				end
			end
		else
			-- Subida: farolas de neón que se encienden (aparecen) al pasar.
			for _, spot in ipairs(sideSpots(seg, 12)) do
				for _, sgn in ipairs({ -1, 1 }) do
					local p = spot.pos + spot.normal * (sgn * (half + 3))
					if clearOfRoad(p.X, p.Z, 2) then
						part({ n = "Farola", p = Vector3.new(p.X, 2.6, p.Z), s = Vector3.new(0.5, 6, 0.5), c = { 50, 46, 90 } })
						part({ n = "Luz", shape = "Ball", p = Vector3.new(p.X, 6, p.Z), s = Vector3.new(1.4, 1.4, 1.4), c = sec.color, m = "Neon", a = { Anim = "appear", Area = 30, Spread = 10 } })
						pillars += 1
					end
				end
			end
		end
	end
end

-- Arcos de neón al empezar cada sección: suben al acercarse.
for i, sec in ipairs(SECTIONS) do
	if i > 1 and beat(sec.b0) < trace.t then
		local pos, _, dir = at(beat(sec.b0) + P / 2)
		local normal = Vector3.new(-dir.Z, 0, dir.X)
		local half = sec.width / 2 + 2
		local a, b = pos + normal * half, pos - normal * half
		local beam = (dir.X ~= 0) and Vector3.new(1.2, 1.2, sec.width + 5) or Vector3.new(sec.width + 5, 1.2, 1.2)
		model("Arco", { Anim = "rise", Area = 70, Spread = 30, Easing = "back" }, {
			{ n = "Poste", p = Vector3.new(a.X, 5, a.Z), s = Vector3.new(1.2, 10, 1.2), c = sec.color, m = "Neon" },
			{ n = "Poste", p = Vector3.new(b.X, 5, b.Z), s = Vector3.new(1.2, 10, 1.2), c = sec.color, m = "Neon" },
			{ n = "Viga", p = Vector3.new(pos.X, 10.4, pos.Z), s = beam, c = sec.color, m = "Neon" },
		})
		arches += 1
	end
end

----------------------------------------------------------------------
-- 4. Lo que se recoge, el inicio y la meta
----------------------------------------------------------------------

local diamonds = {}
-- En el suelo, a medio camino entre toques (no en las esquinas)...
for _, b in ipairs({ 10, 34, 52.5, 70, 100.5, 152.5, 202, 238, 290.5 }) do
	local pos = at(beat(b))
	table.insert(diamonds, Vector3.new(pos.X, 3.7, pos.Z))
end
-- ...y uno en lo alto de un salto: se coge volando.
do
	local pos, y = at(beat(176) + P)
	table.insert(diamonds, Vector3.new(pos.X, y + 1, pos.Z))
end
for _, d in ipairs(diamonds) do
	part({ n = "Diamante", p = d, s = Vector3.new(1.6, 1.6, 1.6), c = { 90, 230, 255 }, m = "Neon", tr = 0.35, a = { Diamond = true } })
end
for _, b in ipairs({ 125, 189.5, 287.5 }) do
	local pos = at(beat(b))
	part({ n = "Corona", shape = "Cylinder", p = Vector3.new(pos.X, 1.5, pos.Z), s = Vector3.new(0.6, 2.2, 2.2), c = { 255, 205, 70 }, m = "Neon", tr = 0.35, a = { Crown = true } })
end
for _, b in ipairs({ 62.5, 222 }) do
	local pos = at(beat(b))
	part({ n = "Checkpoint", p = Vector3.new(pos.X, 1.5, pos.Z), s = Vector3.new(3, 3, 3), c = { 255, 90, 110 }, m = "Glass", tr = 0.35, a = { Checkpoint = true } })
end
part({ n = "Inicio", p = Vector3.new(0, 1, 0), r = { 0, -90, 0 }, s = Vector3.new(4, 2, 4), c = { 120, 230, 160 }, m = "Neon", tr = 0.4, a = { Start = true } })
-- La META cubre todo el ancho de la carretera (6 de fondo).
do
	local across = sectionAt(trace.t).width - 1
	local size = finishDir.X ~= 0 and Vector3.new(6, 2, across) or Vector3.new(across, 2, 6)
	local c = finishPos + finishDir * 3
	part({ n = "Meta", p = Vector3.new(c.X, 1, c.Z), s = size, c = { 255, 196, 92 }, m = "Neon", tr = 0.4, a = { Finish = true } })
end
-- Un arco grande y dorado en la meta.
do
	local normal = Vector3.new(-finishDir.Z, 0, finishDir.X)
	local a, b = finishPos + normal * 8, finishPos - normal * 8
	local beam = (finishDir.X ~= 0) and Vector3.new(1.6, 1.6, 18) or Vector3.new(18, 1.6, 1.6)
	model("ArcoMeta", { Anim = "rise", Area = 80, Spread = 30, Easing = "back" }, {
		{ n = "Poste", p = Vector3.new(a.X, 7, a.Z), s = Vector3.new(1.6, 14, 1.6), c = { 255, 214, 70 }, m = "Neon" },
		{ n = "Poste", p = Vector3.new(b.X, 7, b.Z), s = Vector3.new(1.6, 14, 1.6), c = { 255, 214, 70 }, m = "Neon" },
		{ n = "Viga", p = Vector3.new(finishPos.X, 14.6, finishPos.Z), s = beam, c = { 255, 214, 70 }, m = "Neon" },
	})
end

----------------------------------------------------------------------
-- 5. Velocidad, cámara, cielo, partículas y textos (marcadores)
----------------------------------------------------------------------

local function marker(name, b, size, color, a)
	local pos = at(beat(b))
	part({ n = name, shape = "Ball", p = Vector3.new(pos.X, 6, pos.Z), s = size or Vector3.new(3, 3, 3), c = color or { 255, 255, 255 }, m = "Neon", tr = 0.35, a = a })
end
for _, s in ipairs(SPEEDS) do
	marker("Velocidad", s.b, Vector3.new(2, 2, 2), { 150, 205, 255 }, { SpeedWhen = r3(s.speed), At = r3(beat(s.b)) })
end
-- La cámara de siempre: offset (-27, 20, -27), mira 17 por delante, fov 65.
local CAM = {
	{ b = 0, fov = 65, offset = { -27, 20, -27 }, blend = 1 },
	{ b = 60, fov = 60, offset = { -24, 17, -24 }, blend = 1.6 }, -- la tensión antes del drop: más cerca
	{ b = 64, fov = 74, offset = { -29, 22, -29 }, blend = 0.25, shake = 0.35 }, -- ¡drop!
	{ b = 66, fov = 72, offset = { -29, 22, -29 }, blend = 1, shake = 0 },
	{ b = 128, fov = 76, offset = { -30, 23, -26 }, blend = 0.4, roll = 4 },
	{ b = 192, fov = 62, offset = { -25, 24, -25 }, blend = 3, roll = -3 }, -- la calma: alto y lento
	{ b = 252, fov = 58, offset = { -22, 17, -22 }, blend = 2.2, roll = 0 },
	{ b = 256, fov = 80, offset = { -30, 22, -30 }, blend = 0.25, shake = 0.45 }, -- el final
	{ b = 258, fov = 78, offset = { -30, 22, -30 }, blend = 1, shake = 0 },
	{ b = 296, fov = 66, offset = { -27, 20, -27 }, blend = 2, roll = 0 },
}
for _, k in ipairs(CAM) do
	marker("Camara", k.b, nil, { 255, 200, 70 }, {
		CameraKey = true, At = r3(beat(k.b)), Fov = k.fov, Offset = k.offset, LookAhead = 17,
		Blend = k.blend, Shake = k.shake, Roll = k.roll,
	})
end
for i, sec in ipairs(SECTIONS) do
	if beat(sec.b0) < trace.t then
		local drop = sec.id == "drop" or sec.id == "drop2" or sec.id == "final"
		marker("Cielo", sec.b0, nil, sec.fog, {
			SkyKey = true, At = r3(beat(sec.b0)), Fog = sec.fog, Ambient = mix(sec.color, 0.55, { 150, 154, 182 }),
			Blend = drop and 0.4 or 2.5, Bloom = drop and 1.1 or 0.6, Saturation = drop and 0.25 or 0.05,
		})
	end
end
for _, b in ipairs({ 64, 128, 256 }) do
	local pos = at(beat(b) + P * 2)
	part({ n = "Chispas", p = Vector3.new(pos.X, 1, pos.Z), s = Vector3.new(14, 2, 14), c = { 255, 226, 120 }, m = "Neon", tr = 0.35, a = { Emit = "sparks", At = r3(beat(b)), Duration = 2.5, Rate = 60 } })
end
part({ n = "Confeti", p = Vector3.new(finishPos.X, 3, finishPos.Z), s = Vector3.new(16, 2, 16), c = { 255, 214, 70 }, m = "Neon", tr = 0.35, a = { Emit = "confetti", At = r3(beat(END_BEAT - 3)), Duration = 5 } })
local TEXTS = {
	{ b = 0.5, dur = 3, text = "CIUDAD DE NEÓN" },
	{ b = 56, dur = 3.4, text = "Se acerca el drop… ¡sigue el golpe!" },
	{ b = 76, dur = 1.6, text = "¡Impulso! Vuelas dos golpes" },
	{ b = 130.5, dur = 2.2, text = "Ojo a los contratiempos" },
	{ b = 196, dur = 3, text = "Respira…" },
	{ b = 248, dur = 3.4, text = "¡El último drop!" },
}
for _, tx in ipairs(TEXTS) do
	marker("Texto", tx.b, Vector3.new(4, 1, 2), { 255, 200, 70 }, { Text = tx.text, At = r3(beat(tx.b)), Duration = tx.dur })
end

----------------------------------------------------------------------
-- 6. Comprobar con el suelo de verdad (lo mismo que hará el juez)
----------------------------------------------------------------------

local real = baseWorld()
real.floors, real.solids = {}, {}
real.jumps = world.jumps
for _, obj in ipairs(objects) do
	if obj.t == "part" and obj.a then
		local hx, hz = obj.s[1] / 2, obj.s[3] / 2
		local box = { x0 = obj.p[1] - hx, x1 = obj.p[1] + hx, z0 = obj.p[3] - hz, z1 = obj.p[3] + hz, y = obj.p[2] + obj.s[2] / 2, y0 = obj.p[2] - obj.s[2] / 2 }
		if obj.a.Floor then
			table.insert(real.floors, box)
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
real.deathY = -41
local check = Run.play(real, tapTimes, beat(END_BEAT) + 5)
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

-- La holgura: tocar un poco antes o despues tambien vale (es ancho).
for _, shift in ipairs({ -0.2, -0.12, 0.12, 0.2 }) do
	local moved = {}
	for _, t in ipairs(tapTimes) do
		table.insert(moved, t + shift)
	end
	local s = Run.play(real, moved, beat(END_BEAT) + 5)
	local where = ""
	if s.over ~= "meta" then
		local hit = Run.blocked(real, s.pos.X, s.pos.Z, s.y, s.t)
		local b = (s.t - OFFSET) / P
		where = string.format(" en t=%.2f (golpe %.1f) pos=(%.1f, %.1f) y=%.1f aire=%s dir=%s", s.t, b, s.pos.X, s.pos.Z, s.y, tostring(s.air), tostring(s.dir))
		if hit then
			where ..= string.format(" bordillo x[%.1f,%.1f] z[%.1f,%.1f]", hit.x0, hit.x1, hit.z0, hit.z1)
		end
	end
	print(string.format("  tocando %+.2f s: %s%s", shift, tostring(s.over), where))
end

----------------------------------------------------------------------
-- 7. Escribir el nivel
----------------------------------------------------------------------

local function encode(v, indent)
	indent = indent or ""
	local tv = type(v)
	if tv == "number" then
		if v == math.floor(v) then
			return tostring(math.floor(v))
		end
		local text = string.format("%.3f", v):gsub("0+$", ""):gsub("%.$", "")
		return text
	elseif tv == "string" then
		return string.format("%q", v)
	elseif tv == "boolean" then
		return tostring(v)
	elseif tv == "table" then
		if #v > 0 or next(v) == nil then
			local parts = {}
			for _, x in ipairs(v) do
				table.insert(parts, encode(x, indent))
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
			table.insert(parts, k .. " = " .. encode(v[k], indent))
		end
		return "{ " .. table.concat(parts, ", ") .. " }"
	end
	error("tipo " .. tv)
end

local solution = {}
for _, t in ipairs(tapTimes) do
	table.insert(solution, r3(t))
end
local length = r3(check.t)
local meta = {
	audioId = AUDIO, bpm = BPM, firstBeatOffset = OFFSET, length = length, name = "Ciudad de Neón",
	studsPerBeat = SPB, theme = "noche", updated = 0,
}
local lines = {}
table.insert(lines, "--[[")
table.insert(lines, "\tCiudad de Neón")
table.insert(lines, "\tUn nivel hecho por Claude a peticion del dueño (05/10/2026), con la")
table.insert(lines, "\tcancion \"Neon Beats\" (128 BPM, medida en Studio). Carreteras anchas con")
table.insert(lines, "\tbordillos de neon, saltos sobre canales de luz, contratiempos en el")
table.insert(lines, "\tsegundo drop, una calma lenta y un final mas rapido. Son DATOS: se")
table.insert(lines, "\tjuega como cualquier nivel y se puede copiar al editor para retocarlo.")
table.insert(lines, "\tLo armo tools/levels/CiudadDeNeon.luau (ver alli como).")
table.insert(lines, "]]")
table.insert(lines, "")
table.insert(lines, "return {")
table.insert(lines, "\taudioId = " .. encode(AUDIO) .. ",")
table.insert(lines, "\tbpm = " .. BPM .. ",")
table.insert(lines, "\tfirstBeatOffset = " .. encode(OFFSET) .. ",")
table.insert(lines, "\tlength = " .. encode(length) .. ",")
table.insert(lines, "\tname = \"Ciudad de Neón\",")
table.insert(lines, "\tsolution = " .. encode(solution) .. ",")
table.insert(lines, "\tstudsPerBeat = " .. SPB .. ",")
table.insert(lines, "\ttheme = \"noche\",")
table.insert(lines, "\tturns = {},")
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
fs.writeFile("src/ReplicatedStorage/DancingLine/Levels/CiudadDeNeon.luau", table.concat(lines, "\n") .. "\n")

local count = 0
for _, obj in ipairs(objects) do
	count += obj.t == "model" and #obj.parts or 1
end
print(string.format("aceras=%d manzanas=%d", walkCount, blocks))
print(string.format("piezas=%d (objetos %d)  baldosas=%d  edificios=%d pilares/farolas=%d ecualizadores=%d cubos=%d arcos=%d  toques=%d saltos=%d  duracion=%.1f s",
	count, #objects, tileCount, buildings, pillars, bars, cubes, arches, #tapTimes, #JUMPS, length))
