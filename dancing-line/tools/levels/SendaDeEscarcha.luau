--[[
	SENDA DE ESCARCHA — el tercer nivel del juego (05/11/2026, de noche).

	El cuaderno de quien hizo el nivel (ver tools/levels/MANUAL.md). Escribe
	src/ReplicatedStorage/DancingLine/Levels/SendaDeEscarcha.luau con el kit
	(tools/lib/LevelKit.luau), las formas de Shapes.luau (las de nieve son
	nuevas: abeto nevado, cristales, roca nevada, cabaña, farol, ciervo) y el
	catálogo (tools/lib/LevelProps.luau).

	LA CANCIÓN: "Glitter Pulse Parade" (Creator Store 89782618179034,
	DistroKid oficial, gratis). Medida en Studio sin darle a Probar
	(tools/levels/tempo): 99,98 BPM, primer golpe a 0,010 s, 116,1 s (48
	compases). El pulso más firme de todas las que se midieron (5,3; las
	canciones "de invierno" lentas no llegaban a 1,5). La energía por compás:
	entrada pareja 0-11, sube 12-23, crece 24-35, pico 36-41, final 42-47.

	LA IDEA DEL NIVEL (una nueva): CAMBIA DE RUMBO. Dos toques seguidos del
	mismo lado y el zigzag gira 90° (la cámara gira con él); dos cambios
	iguales, una HERRADURA: la senda rodea la montaña y vuelve por un carril
	paralelo. Se presenta solo (uno en el bosque), se repite al revés en el
	lago, se hace herradura en el centro y vuelve, ya con prisa, en la cumbre.
	Sin caídas (las terrazas de las caídas van a lo largo de un eje fijo); la
	altura la dan los saltos de la ventisca y las grietas.

	LAS SECCIONES (paleta / escena / juego):
	  1. ALBA HELADA (0-5): cielo melocotón-lila, abetos nevados, un arco de
	     hielo. Un toque por compás. Meseta ancha.
	  2. EL BOSQUE (6-13): cielo menta; abetos en grupos que brotan al
	     golpe; cada dos golpes; el PRIMER CAMBIO DE RUMBO.
	  3. EL LAGO (14-21): cielo celeste; senda de losas de hielo sobre el
	     agua, témpanos e islotes con cabañas; frases; el segundo cambio.
	  4. LA HERRADURA (22-29): cielo lila; faroles que se encienden; ciervos;
	     dos cambios seguidos: media vuelta a la montaña.
	  5. LA VENTISCA (30-35): cielo gris azulado y nieve que cae; saltos
	     sobre grietas cada cuatro golpes.
	  6. LA CUMBRE (36-41, pico): cielo rosa de atardecer; cristales; el
	     hielo se desmorona detrás; frases rápidas; el último cambio.
	  7. LA AURORA (42-47): noche índigo con cintas de aurora, faroles y la
	     puerta de hielo.

	DIFICULTAD: 3. Coronas ~25/60/92 %, un corazón antes de la ventisca, 10
	diamantes (dos en el aire).

	Uso, desde dancing-line:   lune run tools/levels/SendaDeEscarcha
	(con el argumento "trazo" solo hace el trazo y lo describe, sin escribir)
]]

local process = require("@lune/process")
local Kit = require("../lib/LevelKit")
local LevelProps = require("../lib/LevelProps")
local ONLY_TRACE = process.args[1] == "trazo"

----------------------------------------------------------------------
-- Los toques
----------------------------------------------------------------------

local TAPS = {}
local function add(list)
	for _, b in ipairs(list) do
		table.insert(TAPS, b)
	end
end
--[[
	(06/11/2026) MÁS DIFÍCIL Y SIN REPETIR (el dueño: "absurdamente
	fáciles"). Ojo: hacia dónde gira cada cambio de rumbo depende de cuántos
	toques hay antes: los nuevos van de DOS EN DOS entre cambio y cambio.
]]
add({ 8, 12, 14, 16, 20, 22 }) -- alba
add({ 24, 26, 27, 28, 30, 32, 34, 35, 36, 38 }) -- bosque
add({ 40 }) -- el primer cambio de rumbo
add({ 42, 43, 44, 46, 48, 49, 50, 52, 54 })
add({ 56, 57, 58, 59, 60, 62, 64, 65.5, 66, 67, 68, 70 }) -- lago
add({ 72 }) -- el segundo
add({ 74, 75, 76, 77, 78, 80, 81, 82, 83, 84, 86, 88, 90 })
add({ 92 }) -- la herradura
add({ 94, 95, 96, 98, 99, 100 })
add({ 102 })
add({ 104, 105, 106, 108, 109, 110, 112 })
add({ 114 }) -- la salida de la herradura
-- la ventisca: tres giros y un salto (saltos en 122,4 ... 138,4)
add({ 116, 118 })
for b = 120, 140, 4 do
	add({ b, b + 1, b + 2 })
end
-- la cumbre: ráfagas
add({ 144, 145, 146, 147, 148, 150, 152, 153, 154, 155, 156, 158, 159, 160 })
add({ 162 }) -- el último cambio
add({ 163, 164, 165, 166 })
add({ 168, 170, 172, 173, 174, 176, 178, 180 }) -- la aurora

-- Los cambios de rumbo (toques que repiten el lado del anterior).
local UTURNS = { 40, 72, 92, 102, 114, 162 }

-- Los saltos de la ventisca: sobre grietas, entre giro y giro.
local JUMPS = {}
for b = 122, 138, 4 do
	table.insert(JUMPS, { b = b + 0.4, rise = 3 })
end

----------------------------------------------------------------------
-- Las paletas y las secciones
----------------------------------------------------------------------

local SNOW = { 250, 252, 255 }
local PAL = {
	alba = { sky = { 248, 214, 216 }, cap = { 246, 244, 255 }, path = { 190, 172, 232 }, body = { 172, 160, 214 }, pine = { 92, 150, 150 }, rock = { 196, 184, 222 } },
	bosque = { sky = { 204, 236, 226 }, cap = { 244, 250, 252 }, path = { 136, 200, 194 }, body = { 132, 172, 190 }, pine = { 60, 128, 120 }, rock = { 170, 196, 206 } },
	lago = { sky = { 198, 224, 250 }, cap = { 206, 222, 248 }, body = { 140, 164, 210 }, pine = { 70, 132, 140 }, water = { 140, 196, 228 }, ice = { 228, 242, 255 }, rock = { 180, 196, 228 } },
	herradura = { sky = { 222, 208, 246 }, cap = { 246, 244, 255 }, path = { 180, 160, 232 }, body = { 160, 142, 206 }, pine = { 84, 128, 140 }, rock = { 196, 180, 228 } },
	ventisca = { sky = { 214, 222, 238 }, cap = { 244, 248, 255 }, path = { 150, 176, 226 }, body = { 150, 160, 192 }, pine = { 92, 130, 136 }, rock = { 190, 196, 216 } },
	cumbre = { sky = { 250, 200, 212 }, cap = { 255, 246, 250 }, path = { 232, 160, 200 }, body = { 196, 146, 182 }, pine = { 110, 130, 150 }, crystal = { 190, 226, 246 }, rock = { 226, 186, 210 } },
	aurora = { sky = { 118, 122, 196 }, cap = { 226, 228, 250 }, path = { 150, 146, 226 }, body = { 110, 104, 170 }, pine = { 60, 96, 118 }, rock = { 150, 146, 200 } },
}
-- (1ª vuelta en Studio: el camino blanco sobre la nieve no se veía; ahora la
-- nieve va en las mesetas y el camino es una SENDA de color, la de la sección)
local function sec(id, pal, b0, b1, form, width, crumble)
	return { id = id, pal = pal, b0 = b0, b1 = b1, form = form, crumble = crumble, route = { style = "path", color = pal.path }, mesa = { cap = pal.cap, body = pal.body, width = width } }
end
local SECTIONS = {
	sec("alba", PAL.alba, -10, 24, "rise", 18),
	sec("bosque", PAL.bosque, 24, 56, "rise", 14),
	{ id = "lago", pal = PAL.lago, b0 = 56, b1 = 88, form = "float",
		route = { style = "planks", tile = { PAL.lago.ice, { 210, 230, 250 } }, mat = "SmoothPlastic", thick = 0.8 }, mesa = { style = "lake" } },
	sec("herradura", PAL.herradura, 88, 120, "side", 14),
	sec("ventisca", PAL.ventisca, 120, 144, "rise", 14),
	sec("cumbre", PAL.cumbre, 144, 168, "rise", 12, true), -- (el hielo se cae al dejarlo)
	sec("aurora", PAL.aurora, 168, 400, "rise", 18),
}

local L = Kit.begin({
	-- (06/11/2026: nunca lenta; de 28,3 a 31,7 studs/s)
	id = "SendaDeEscarcha", bpm = 99.98, offset = 0.010, spb = 17,
	width = 8, depth = 3,
	speeds = { { b = 56, spb = 18 }, { b = 88, spb = 17 }, { b = 120, spb = 18 }, { b = 144, spb = 19 }, { b = 168, spb = 17 } },
	uturns = UTURNS,
	jumps = JUMPS,
	taps = TAPS, endBeat = 184, sections = SECTIONS, seed = 20261107,
})
local AUDIO = "rbxassetid://89782618179034"

local V, r3, mix, lap = L.V, L.r3, L.mix, L.lap
local P, beat, at, levelAt = L.P, L.beat, L.at, L.levelAt
local WIDTH, HALF, DEPTH, END_BEAT = L.WIDTH, L.HALF, L.DEPTH, L.END_BEAT
local part, model, rnd, pick = L.part, L.model, L.rnd, L.pick
local take, farEnough, besideRoad = L.take, L.farEnough, L.besideRoad
local walk, distAtTime, TOTAL = L.walk, L.distAtTime, L.TOTAL
local finishPos, finishDir = L.finishPos, L.finishDir
local Shapes = L.Shapes

if ONLY_TRACE then
	-- el plano: dónde va la línea al empezar cada sección y hacia dónde
	for _, s in ipairs(SECTIONS) do
		local b = math.max(s.b0, 0)
		if b < END_BEAT then
			local pos = at(beat(b))
			local h = L.headAt(beat(b))
			print(string.format("  %-10s golpe %3d  (%7.1f, %7.1f)  rumbo (%5.2f, %5.2f)", s.id, b, pos.X, pos.Z, h.X, h.Z))
		end
	end
	print(string.format("  meta (%7.1f, %7.1f); recorrido %d studs; %d tramos", finishPos.X, finishPos.Z, TOTAL, #L.pieces))
	return
end

----------------------------------------------------------------------
-- La cámara, el camino, las mesetas y el fondo
----------------------------------------------------------------------

-- (los offsets son de la diagonal de siempre: el juego los gira con el rumbo)
L.camera({
	{ b = 0, fov = 58, offset = { -19, 27, -19 }, blend = 1 },
	{ b = 24, fov = 58, offset = { -18, 29, -18 }, blend = 2 },
	{ b = 56, fov = 62, offset = { -21, 31, -21 }, blend = 3 },
	{ b = 88, fov = 64, offset = { -22, 35, -22 }, blend = 2 }, -- la herradura, desde más alto
	{ b = 120, fov = 60, offset = { -18, 29, -18 }, blend = 1.5, shake = 0.15 },
	{ b = 124, fov = 60, offset = { -18, 29, -18 }, blend = 1, shake = 0 },
	{ b = 144, fov = 62, offset = { -18, 32, -18 }, blend = 1.5, roll = 2 },
	{ b = 168, fov = 68, offset = { -28, 34, -28 }, blend = 3, roll = 0 },
})
L.route()
L.mesas()
L.backdrop()
local Props = LevelProps.bind(L)

local function sideAt(t)
	return L.sideAt(t)
end
local function snowPine(name, p, h, pal, anim)
	return Props.shape(name, p, Shapes.snowPine(h, mix(pal.pine, (rnd() - 0.5) * 0.12), SNOW, rnd), h * 0.2, anim)
end

----------------------------------------------------------------------
-- 1. EL LAGO: agua (mata), témpanos, islotes con cabañas
----------------------------------------------------------------------

do
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, pc in ipairs(L.pieces) do
		if pc.sec.id == "lago" then
			x0, x1 = math.min(x0, pc.rect.x0), math.max(x1, pc.rect.x1)
			z0, z1 = math.min(z0, pc.rect.z0), math.max(z1, pc.rect.z1)
		end
	end
	x0, x1, z0, z1 = x0 - 50, x1 + 50, z0 - 50, z1 + 50
	local cx, cz, sx, sz = (x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0
	part({ n = "Agua", p = V(cx, -2.6, cz), s = V(sx, 0.8, sz), c = PAL.lago.water, tr = 0.05 })
	part({ n = "Lecho", p = V(cx, -5 - 30, cz), s = V(sx, 60, sz), c = { 96, 120, 160 }, a = { Solid = true } })
	-- TÉMPANOS: losas blancas que flotan (y se mecen) junto a la senda
	local D0, D1 = distAtTime(beat(56)), distAtTime(beat(88))
	walk(7, D0, D1, function(pos, _, t, _, i)
		local p = besideRoad(pos, (i % 2 == 0) and 1 or -1, 2 + rnd() * 16, 0.4)
		if p and farEnough(p, 2.5) and p.X > x0 + 4 and p.X < x1 - 4 and p.Z > z0 + 4 and p.Z < z1 - 4 then
			-- (pequeños, a ras del agua y azulados: los blancos se confundían con las losas)
			local w = 1.8 + rnd() * 2.6
			part({ n = "Tempano", p = V(p.X, -2.1, p.Z), s = V(w, 0.3, w * (0.6 + rnd() * 0.5)), r = { 0, math.floor(rnd() * 90), 0 }, c = mix(PAL.lago.water, 0.45 + rnd() * 0.15, SNOW),
				a = { Anim = "bob", At = r3(t - 2), Speed = r3(1 + rnd() * 0.8), Amplitude = 0.15 } })
			take(p, w * 0.5)
		end
	end)
	-- ISLOTES de nieve con una cabaña o abetos (pocos, grandes)
	local islets = 0
	walk(46, D0 + 20, D1 - 20, function(pos, _, t, _, i)
		local sgn = (i % 2 == 0) and 1 or -1
		for far = 18, 40, 4 do
			local size = 18 + rnd() * 10
			local c = pos + sideAt(t) * (sgn * (far + size / 2))
			if L.terraceFits(c, size, size, 2) then
				L.terrace(c, size, size, -1.4, { cap = SNOW, body = PAL.lago.rock, depth = 8 })
				L.ambientAnim = L.RISE_NEAR
				if i == 4 then
					-- (06/11) LA HISTORIA: un faro que guía por el lago (Decor)
					Props.decor("faro", c, { scale = 1.6, palette = "nieve" }, 6)
				elseif i % 3 == 0 then
					Props.shape("Cabana", c, Shapes.cabin(8 + rnd() * 2, { 176, 120, 104 }, { 120, 100, 140 }, rnd), 6)
					Props.decor("fogata", c + V(size * 0.3, 0, -size * 0.2), { scale = 1.2 }, 2)
				else
					for _ = 1, 2 + math.floor(rnd() * 2) do
						local q = c + V((rnd() - 0.5) * size * 0.5, 0, (rnd() - 0.5) * size * 0.5)
						snowPine("Abeto", q, 11 + rnd() * 6, PAL.lago)
					end
				end
				L.ambientAnim = nil
				islets += 1
				break
			end
		end
	end)
	L.counts.islotes = islets
	-- (06/11) ICEBERGS del catálogo Decor, en el agua y lejos de la senda;
	-- salen del agua al acercarse
	walk(70, D0 + 30, D1 - 30, function(pos, _, t, _, i)
		local sgn = (i % 2 == 0) and -1 or 1
		local p = pos + sideAt(t) * (sgn * (34 + rnd() * 10))
		if L.clearOfRoad(p.X, p.Z, 10) and farEnough(p, 8) and p.X > x0 + 8 and p.X < x1 - 8 and p.Z > z0 + 8 and p.Z < z1 - 8 then
			Props.place("Iceberg", p, -3, L.decor("iceberg", { seed = 70 + i, scale = 1.3 + rnd() * 0.5 }), table.clone(L.RISE_NEAR))
			take(p, 8)
			L.count("icebergs")
		end
	end)
	-- CRISTALES que brotan del agua al empezar cada frase
	for _, b in ipairs({ 56, 64, 72, 80 }) do
		local pos = at(beat(b + 2))
		for _, sgn in ipairs({ -1, 1 }) do
			local p = besideRoad(pos, sgn, 3 + rnd() * 3, 0.4)
			if p and farEnough(p, 3) then
				Props.place("Cristal", p, -2.2, Shapes.iceCrystal(6 + rnd() * 3, { 150, 206, 236 }, rnd), { Anim = "rise", At = r3(beat(b) - 0.1), Duration = 0.4, Easing = "back" })
				take(p, 3)
				L.count("cristales")
			end
		end
	end
end
lap("lago")

----------------------------------------------------------------------
-- Las terrazas: una escena por terraza, en grupos, según la sección
----------------------------------------------------------------------

local function spot(c, size)
	return c + V((rnd() - 0.5) * size * 0.6, 0, (rnd() - 0.5) * size * 0.6)
end
-- Unas piezas giradas `yaw` grados alrededor de su pie (para los ciervos).
local function turned(parts, yaw)
	local ry = math.rad(yaw)
	for _, q in ipairs(parts) do
		local x, z = q.p.X, q.p.Z
		q.p = V(x * math.cos(ry) + z * math.sin(ry), q.p.Y, -x * math.sin(ry) + z * math.cos(ry))
		local r = q.r or { 0, 0, 0 }
		q.r = { r[1], r[2] + yaw, r[3] }
	end
	return parts
end
-- Una pareja de ciervos quietos en la terraza (las manadas que cruzan no
-- caben en terrazas tan pequeñas).
local function deerPair(c, size)
	local yaw = math.floor(rnd() * 360)
	Props.shape("Ciervo", spot(c, size * 0.5), turned(Shapes.deer(nil, 1.3), yaw), 3)
	if rnd() < 0.7 then
		Props.shape("Ciervo", spot(c, size * 0.5), turned(Shapes.deer({ 196, 150, 120 }, 1.1), yaw + 40 + math.floor(rnd() * 60)), 3)
	end
end
local function vignette(s, c, size)
	local pal = s.pal
	if s.id == "alba" or s.id == "bosque" then
		local n = s.id == "bosque" and 3 + math.floor(rnd() * 3) or 2 + math.floor(rnd() * 2)
		for _ = 1, n do
			snowPine("Abeto", spot(c, size), 9 + rnd() * 9, pal)
		end
		if rnd() < 0.5 then
			Props.shape("Roca", spot(c, size), Shapes.snowRock(2.5 + rnd() * 2, pal.rock, SNOW, rnd), 2)
		end
		if s.id == "bosque" and rnd() < 0.3 then
			deerPair(c, size)
		end
	elseif s.id == "herradura" then
		if rnd() < 0.35 then
			deerPair(c, size)
		end
		if rnd() < 0.55 then
			Props.shape("Cabana", spot(c, size * 0.3), Shapes.cabin(8 + rnd() * 3, { 186, 128, 108 }, mix(pal.body, 0.1, { 0, 0, 0 }), rnd), 6)
			Props.shape("Farol", spot(c, size), Shapes.lantern(5), 1)
		end
		for _ = 1, 1 + math.floor(rnd() * 2) do
			snowPine("Abeto", spot(c, size), 10 + rnd() * 8, pal)
		end
	elseif s.id == "ventisca" then
		Props.shape("Monticulo", spot(c, size * 0.3), Shapes.drift(size * 0.7, 3 + rnd() * 2, SNOW, rnd))
		for _ = 1, 2 do
			Props.shape("Roca", spot(c, size), Shapes.snowRock(2.5 + rnd() * 2.5, pal.rock, SNOW, rnd), 2.5)
		end
	elseif s.id == "cumbre" then
		for _ = 1, 2 + math.floor(rnd() * 2) do
			Props.shape("Cristal", spot(c, size), Shapes.iceCrystal(7 + rnd() * 7, pal.crystal, rnd), 3)
		end
	else
		for _ = 1, 2 do
			snowPine("Abeto", spot(c, size), 9 + rnd() * 8, pal)
		end
		if rnd() < 0.4 then
			Props.shape("Farol", spot(c, size), Shapes.lantern(5), 1)
		end
	end
end
do
	-- (06/11/2026) las terrazas y su escena SUBEN al acercarse; en el bosque
	-- y la cumbre algunas laten con el golpe ("árboles con ritmo")
	L.ambientAnim = L.RISE_NEAR
	local k = 0
	walk(34, 30, TOTAL - 30, function(pos, _, t, s)
		if s.id == "lago" then
			return
		end
		k += 1
		local sgn = (k % 2 == 0) and 1 or -1
		local base = L.bandBase(pos) + DEPTH
		local drops = { -6, -14, -10, -22, -4, -12 }
		for far = 12, 50, 4 do
			local sx, sz = 18 + rnd() * 30, 18 + rnd() * 30
			local size = math.min(sx, sz)
			local c = pos + sideAt(t) * (sgn * (10 + far + math.max(sx, sz) / 2))
			if L.terraceFits(c, sx, sz, 3) then
				local top = base + drops[1 + (k % #drops)]
				L.terrace(c, sx, sz, top, { cap = mix(s.pal.cap, 0.35, SNOW), body = s.pal.body })
				if (s.id == "bosque" or s.id == "cumbre") and rnd() < 0.45 then
					L.ambientAnim = { Anim = "pulse", At = r3(beat(s.b0)) }
				end
				vignette(s, c, size)
				if s.id == "herradura" and rnd() < 0.3 then
					Props.decor("fogata", spot(c, size * 0.6), { scale = 1.1 }, 2)
				end
				L.ambientAnim = L.RISE_NEAR
				break
			end
		end
	end)
	L.ambientAnim = nil
end
lap("terrazas")

----------------------------------------------------------------------
-- Los momentos
----------------------------------------------------------------------

-- ALBA: un arco de hielo a la salida; abetos grandes en las esquinas de fuera.
Props.arch(V(16, 0, 0), V(1, 0, 0), { 230, 240, 252 }, { 160, 170, 222 }, -0.3)
for i, pc in ipairs(L.pieces) do
	local id = pc.sec.id
	if pc.endKind == "turn" and pc.next and i % 3 == 0 and (id == "alba" or id == "bosque" or id == "aurora") then
		local normal = V(-pc.dir.Z, 0, pc.dir.X)
		local turnSide = pc.next.dir:Dot(normal) > 0 and 1 or -1
		local width = (pc.sec.mesa.width or 14) / 2
		local q = pc.b + pc.dir * (HALF + 1.5) - normal * (turnSide * (width - 2.5))
		if farEnough(q, 3) then
			snowPine("Abeto", q, 10 + rnd() * 5, pc.sec.pal)
		end
	end
end

-- BOSQUE: un abeto pequeño brota a un lado del camino en cada golpe.
for b = 26, 54, 2 do
	local pos = at(beat(b))
	local p = besideRoad(pos, (b % 4 == 0) and 1 or -1, 1.4, 0.2)
	if p and farEnough(p, 1.5) then
		Props.place("Latido", p, levelAt(beat(b)) - 0.3, Shapes.snowPine(4.5 + rnd() * 1.5, PAL.bosque.pine, SNOW, rnd), { Anim = "rise", At = r3(beat(b) - 0.1), Duration = 0.3, Easing = "back" })
		take(p, 1.2)
		L.count("latidos")
	end
end

-- HERRADURA: faroles que se encienden a los lados de la curva y ciervos que
-- cruzan.
do
	local d0, d1 = distAtTime(beat(88)), distAtTime(beat(120))
	walk(12, d0, d1, function(pos, _, t, _, i)
		local p = besideRoad(pos, (i % 2 == 0) and 1 or -1, 2.5, 0.2)
		if p and farEnough(p, 1.5) then
			Props.place("Farol", p, levelAt(t) - 0.3, Shapes.lantern(4.5), { Anim = "rise", Area = 50, Spread = 16, Easing = "back" })
			take(p, 1)
			L.count("faroles")
		end
	end)
end

-- VENTISCA: nieve que cae alrededor y chispas blancas al saltar.
walk(60, distAtTime(beat(119)), distAtTime(beat(145)), function(pos)
	part({ n = "Ventisca", p = V(pos.X, 18, pos.Z), s = V(70, 6, 70), c = SNOW, m = "Neon", tr = 0.35, a = { Emit = "snow", At = r3(beat(119)), Duration = r3(beat(145) - beat(119)), Rate = 90 } })
end)
for _, j in ipairs(L.jumps) do
	part({ n = "Chispas", p = V(j.pos.X, levelAt(j.t0) + 1, j.pos.Z), s = V(6, 2, 6), c = SNOW, m = "Neon", tr = 0.35, a = { Emit = "sparks", At = r3(j.t0 - 0.05), Duration = 0.5, Rate = 40 } })
end

-- CUMBRE: cristales a los lados que laten con la música.
walk(14, distAtTime(beat(144)), distAtTime(beat(168)), function(pos, _, t, _, i)
	local p = besideRoad(pos, (i % 2 == 0) and 1 or -1, 1.6, 0.2)
	if p and farEnough(p, 1.5) then
		Props.place("Cristal", p, levelAt(t) - 0.3, Shapes.iceCrystal(3 + rnd() * 2, PAL.cumbre.crystal, rnd), { Anim = "pulse", At = r3(beat(144)) })
		take(p, 1.2)
		L.count("cristales")
	end
end)

-- AURORA: cintas de luz en el cielo, estrellas y faroles que laten.
do
	local d0 = distAtTime(beat(168))
	local colors = { { 140, 240, 200 }, { 170, 200, 255 }, { 236, 168, 236 } }
	local k = 0
	walk(70, d0 - 140, TOTAL, function(pos, _, t)
		local head, side = L.headAt(t), sideAt(t)
		local yaw = math.deg(math.atan2(-head.Z, head.X))
		for _, sgn in ipairs({ -1, 1 }) do
			k += 1
			-- (1ª vuelta: arriba y a los lados no entraban en la cámara; ahora
			-- delante, más bajas y de cara, como cortinas sobre el horizonte)
			local p = pos + head * (170 + rnd() * 130) + side * (sgn * (30 + rnd() * 130)) + V(0, 24 + rnd() * 30, 0)
			part({ n = "Aurora", p = p, s = V(90 + rnd() * 70, 8 + rnd() * 10, 1), r = { 0, yaw + 90 + (rnd() - 0.5) * 40, (rnd() - 0.5) * 16 }, c = colors[1 + k % 3], m = "Neon", tr = 0.45,
				a = { Anim = "appear", At = r3(beat(166) + k * 0.15), Duration = 2.5 } })
			L.count("aurora")
		end
	end)
	walk(10, d0, TOTAL - 6, function(pos, _, t, _, i)
		local p = besideRoad(pos, (i % 2 == 0) and 1 or -1, 4, 0.2)
		if p and farEnough(p, 1) then
			local y = levelAt(t) - 0.3
			model("Farol", nil, { { n = "Poste", p = V(p.X, y + 2.6, p.Z), s = V(0.4, 5.2, 0.4), c = { 110, 106, 150 } } })
			part({ n = "Luz", p = V(p.X, y + 5.4, p.Z), s = V(1, 1, 1), r = { 0, 45, 0 }, c = { 255, 222, 170 }, m = "Neon", a = { Anim = "pulse", At = r3(beat(168)) } })
			take(p, 1)
		end
	end)
	for _ = 1, 40 do
		local d = d0 - 300 + rnd() * (TOTAL - d0 + 300)
		local pos, _, t = L.routeAt(d)
		local p = pos + sideAt(t) * ((rnd() - 0.5) * 500) + V(0, 80 + rnd() * 120, 0)
		local s = 1 + rnd() * 1.5
		part({ n = "Estrella", p = p, s = V(s, s, s), r = { 45, 45, 0 }, c = { 255, 250, 236 }, m = "Neon", a = { Anim = "appear", At = r3(beat(164 + rnd() * 8)), Duration = 2 } })
	end
end
lap("momentos")

-- PICOS nevados lejanos del color de cada sección.
Props.peaks(80, function(s)
	return { body = mix(s.pal.body, 0.35, s.pal.sky), cap = SNOW }
end)

-- DETALLES junto al camino: rocas nevadas y abetitos (pocos).
walk(22, 10, TOTAL - 10, function(pos, _, t, s, i)
	if s.id == "lago" or s.id == "cumbre" then
		return
	end
	local p = besideRoad(pos, (i % 2 == 0) and 1 or -1, 0.8 + rnd() * 1.4, 0.2)
	if p and farEnough(p, 1) then
		if i % 3 == 0 then
			Props.place("Abetito", p, levelAt(t) - 0.3, Shapes.snowPine(3 + rnd() * 1.5, s.pal.pine, SNOW, rnd))
		else
			Props.place("Piedra", p, levelAt(t) - 0.3, Shapes.snowRock(1 + rnd() * 0.6, s.pal.rock, SNOW, rnd))
		end
		take(p, 0.8)
		L.count("detalles")
	end
end)
lap("fondo")

----------------------------------------------------------------------
-- La meta: una puerta de hielo con tejado nevado
----------------------------------------------------------------------

do
	-- (06/11/2026) no una puerta: la senda entra en la montaña nevada y la
	-- línea sigue por el túnel y se va
	local y = levelAt(L.trace.t)
	L.tunnel({ stone = { 226, 236, 252 }, inner = PAL.aurora.body, path = PAL.aurora.path, rim = { 226, 64, 96 }, light = { 170, 230, 255 }, peak = mix(PAL.aurora.body, 0.12), snow = SNOW })
end

----------------------------------------------------------------------
-- Lo que se recoge, cámara, cielo y textos
----------------------------------------------------------------------

L.startMarker()
L.diamonds({ 14, 34, 50, 66, 84, 108, 156, 176 }) -- + dos en el aire
L.crowns({ 46, 110, 170 }) -- ~25 / 60 / 92 %
L.checkpoint(118)
L.cameraKeys(21)
local function sky(b, pal, blend, extra)
	local key = { b = b, fog = pal.sky, ambient = mix(pal.sky, 0.3, { 150, 150, 190 }), blend = blend, bloom = 0.35, sat = 0.12 }
	for k, v in pairs(extra or {}) do
		key[k] = v
	end
	return key
end
L.skyKeys({
	sky(-0.5, PAL.alba, 0.1),
	sky(24, PAL.bosque, 4),
	sky(56, PAL.lago, 3),
	sky(88, PAL.herradura, 3),
	sky(119, PAL.ventisca, 1.5, { bloom = 0.5 }),
	sky(144, PAL.cumbre, 2, { bloom = 0.55 }),
	sky(166, PAL.aurora, 4, { bloom = 0.6 }),
})
-- (06/11/2026: sin textos de guía; el dueño: "todo es intuitivo visualmente")
lap("marcadores")

----------------------------------------------------------------------
-- Comprobar, % y escribir
----------------------------------------------------------------------

local length = L.verify({ airDiamonds = { L.jumps[1].t0 + 0.3, L.jumps[4].t0 + 0.3 } })
L.percentLabels(length)
L.write({
	name = "Senda de Escarcha", length = length, audio = AUDIO, theme = "escarcha", world = "nieve",
	order = 3, difficulty = 3,
	subtitle = "Del alba helada a la aurora, rodeando la montaña",
	credits = "Música: \"Glitter Pulse Parade\" (DistroKid, Creator Store)",
	cover = { x = 30, z = 14, radius = 62 },
	header = {
		"Senda de Escarcha — el tercer nivel del juego (05/11/2026).",
		"Siete paletas de la nieve con \"Glitter Pulse Parade\" (99,98 BPM).",
		"Son DATOS. Lo armó tools/levels/SendaDeEscarcha.luau con el kit de tools/lib.",
	},
})
local _ = { pick, P }
