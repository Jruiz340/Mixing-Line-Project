--[[
	LA FRAGUA — el cuarto nivel del juego (06/11/2026). EL PRIMERO MAPEADO
	POR EL DUEÑO: los giros son los suyos (MapTool, "prueba 1",
	tools/levels/mapeos/prueba_1.json), tal cual; todo lo demás, del kit.

	El dueño: "hazlo con el mapeo de prueba, y si es un nivel difícil, haz el
	camino en unas partes medianamente ancho pero no tanto, para que no sea
	frame perfect".

	LA CANCIÓN: "Powerful Engine" (APM, Creator Store 9042020196), electro
	house. Medida en Studio sin Probar: 130,00 BPM, primer golpe 0,325 s
	(fuerza 4,3; pareja de principio a fin). El mapeo dura 114,8 s.

	EL MAPEO (444 giros, 3,9 por segundo; 293 huecos de menos de 0,2 s):
	  0-40 s muy rápido · 41-45 silencio con "momentos" · 45-75 rápido ·
	  75-100 un giro por segundo con un SALTO entre cada dos · 100-115
	  rápido, con caídas y momentos al final.
	Sus marcas: salto → impulso (rise 1,5: un saltito que cabe en su hueco;
	si no cabe, no se pone); caída → caída (si cabe sin pisar sus giros);
	momento → un suceso del decorado.

	LO ANCHO: donde va rápido, MESETAS DE 16 (la línea se puede desviar
	media anchura sin caerse: no es "al fotograma"); en los géiseres (los
	saltos), 12; el camino que se ve, de 8.

	LA ESCENA: una montaña volcánica del atardecer a la noche. Pastel cálido
	(coral, melocotón, lila) con lava de coral que brilla abajo y la línea
	turquesa.
	  1. BRASAS (0-30 s): ocaso melocotón, terrazas de basalto con grietas de
	     lava, rocas y columnas.
	  2. ERUPCIÓN (30-45 s): cielo coral; una caída al empezar y, en su
	     silencio, el volcán revienta al fondo y la senda cae en cascada.
	  3. RÍO DE LAVA (45-75 s): la lava corre abajo, a los lados; géiseres de
	     luz en sus "momentos" (56 y 59,6 s).
	  4. GÉISERES (75-100 s): pilares que se caen detrás; salta y gira; al
	     final, un GRAN SALTO sobre el abismo.
	  5. CUMBRE (100-115 s): noche malva; el hielo... no: la roca se
	     desmorona detrás; la erupción final y el túnel de arcos.

	Uso, desde dancing-line:   lune run tools/levels/LaFragua
]]

local Kit = require("../lib/LevelKit")
local LevelProps = require("../lib/LevelProps")

----------------------------------------------------------------------
-- El mapeo del dueño y la canción
----------------------------------------------------------------------

local MAP = Kit.loadMap("tools/levels/mapeos/prueba_1.json")
local BPM, OFFSET = 130, 0.325
local P = 60 / BPM
local SPEED = 32 -- (la del mapeo)
local SPB = SPEED * P
local GRAV = Kit.Run.GRAVITY
local secs = MAP.taps
local TAPS = Kit.tapsFromSeconds(secs, BPM, OFFSET)
local function toBeat(t)
	return (t - OFFSET) / P
end

-- El hueco de giros alrededor de un segundo: el giro de antes y el de después.
local function around(t)
	local prev, nxt = -1, 1e9
	for _, s in ipairs(secs) do
		if s <= t then
			prev = s
		elseif s > t then
			nxt = s
			break
		end
	end
	return prev, nxt
end

-- LOS SALTOS de sus marcas: un impulso poco después del giro de antes, si el
-- vuelo cabe en el hueco con margen (que un toque 0,1 s antes o después no
-- caiga en el aire). Uno por hueco.
local JUMPS, used = {}, {}
local function addJump(prev, nxt, rise)
	local flight = 2 * math.sqrt(2 * rise / GRAV)
	local t0 = prev + 0.16
	if used[prev] or t0 + flight + 0.25 > nxt then
		return false
	end
	used[prev] = true
	-- (el kit pone el impulso PAD/2 antes del golpe: aquí se deshace)
	table.insert(JUMPS, { b = Kit.r3(toBeat(t0 + 1.5 / SPEED)), rise = rise })
	return true
end
local skipped = 0
for _, mk in ipairs(MAP.marks) do
	if mk.kind == "salto" then
		local prev, nxt = around(mk.t)
		if not addJump(prev, nxt, 1.5) then
			skipped += 1
		end
	end
end
-- el GRAN SALTO del silencio de los 96 s (su "momento")
do
	local prev, nxt = around(96.2)
	addJump(prev, nxt, 5)
end
table.sort(JUMPS, function(a, b)
	return a.b < b.b
end)

-- LAS CAÍDAS: sus marcas, si caben (ni 0,28 s antes ni 0,74 s después hay
-- un giro), y la cascada del silencio de la erupción (42,3 y 43,5 s).
local FALLS = {}
local function addFall(t)
	local prev, nxt = around(t)
	local tf = math.max(t, prev + 0.3)
	if tf - prev >= 0.3 and nxt - tf >= 0.8 then
		table.insert(FALLS, Kit.r3(toBeat(tf)))
		return true
	end
	return false
end
for _, mk in ipairs(MAP.marks) do
	if mk.kind == "caida" then
		addFall(mk.t)
	end
end
addFall(42.3)
addFall(43.5)
table.sort(FALLS)
print(string.format("  del mapeo: %d giros, %d saltos (%d marcas de salto sin hueco), %d caídas", #TAPS, #JUMPS, skipped, #FALLS))

----------------------------------------------------------------------
-- Las paletas y las secciones
----------------------------------------------------------------------

local CREAM = { 255, 246, 236 }
local PAL = {
	brasas = { sky = { 250, 200, 176 }, cap = { 232, 206, 214 }, body = { 168, 122, 150 }, rock = { 190, 150, 170 }, lava = { 255, 140, 100 }, crystal = { 255, 170, 120 } },
	erupcion = { sky = { 250, 170, 150 }, cap = { 236, 196, 196 }, body = { 160, 104, 128 }, rock = { 182, 128, 150 }, lava = { 255, 120, 90 }, crystal = { 255, 150, 110 } },
	lava = { sky = { 240, 176, 186 }, cap = { 226, 200, 220 }, body = { 150, 108, 150 }, rock = { 176, 136, 170 }, lava = { 255, 150, 110 }, crystal = { 255, 186, 140 } },
	geiseres = { sky = { 214, 170, 214 }, cap = { 220, 200, 230 }, body = { 132, 104, 160 }, rock = { 166, 136, 190 }, lava = { 255, 160, 120 }, crystal = { 180, 230, 240 } },
	cumbre = { sky = { 150, 120, 190 }, cap = { 206, 190, 230 }, body = { 110, 88, 150 }, rock = { 150, 126, 186 }, lava = { 255, 150, 120 }, crystal = { 150, 230, 240 } },
}
local function sec(id, pal, t0, t1, form, width, crumble)
	return { id = id, pal = pal, b0 = toBeat(t0), b1 = toBeat(t1), form = form, crumble = crumble,
		route = { style = "path", color = CREAM }, mesa = { cap = pal.cap, body = pal.body, width = width } }
end
local SECTIONS = {
	sec("brasas", PAL.brasas, -10, 30, "rise", 16),
	sec("erupcion", PAL.erupcion, 30, 45, "rise", 16),
	sec("lava", PAL.lava, 45, 75, "side", 16),
	sec("geiseres", PAL.geiseres, 75, 100, "rise", 12, true), -- (los pilares se caen detrás)
	sec("cumbre", PAL.cumbre, 100, 400, "rise", 16, true),
}
local END_BEAT = math.ceil(toBeat(secs[#secs] + 1.4))

local L = Kit.begin({
	id = "LaFragua", bpm = BPM, offset = OFFSET, spb = SPB,
	width = 8, depth = 3, drop = 10, falls = FALLS,
	jumps = JUMPS,
	taps = TAPS, endBeat = END_BEAT, sections = SECTIONS, seed = 20261109,
})
local AUDIO = "rbxassetid://9042020196"

local V, r3, mix, lap = L.V, L.r3, L.mix, L.lap
local beat, at, levelAt = L.beat, L.at, L.levelAt
local DEPTH = L.DEPTH
local part, rnd, pick = L.part, L.rnd, L.pick
local take, farEnough, besideRoad = L.take, L.farEnough, L.besideRoad
local walk, distAtTime, TOTAL = L.walk, L.distAtTime, L.TOTAL
local DN = L.DN
local Shapes = L.Shapes
local function B(t)
	return toBeat(t)
end

----------------------------------------------------------------------
-- La cámara, el camino, las mesetas y el fondo
----------------------------------------------------------------------

L.camera({
	{ b = 0, fov = 60, offset = { -19, 30, -19 }, blend = 1 },
	{ b = B(29.5), fov = 62, offset = { -22, 30, -22 }, blend = 1.5, shake = 0.15 },
	{ b = B(31), fov = 62, offset = { -22, 30, -22 }, blend = 1, shake = 0 },
	{ b = B(41.2), fov = 64, offset = { -24, 30, -24 }, blend = 1.5, shake = 0.35, roll = 2 }, -- la erupción
	{ b = B(45), fov = 60, offset = { -20, 30, -20 }, blend = 2, shake = 0, roll = 0 },
	{ b = B(75), fov = 60, offset = { -18, 30, -18 }, blend = 2, roll = -2 },
	{ b = B(96), fov = 64, offset = { -24, 30, -24 }, blend = 1, shake = 0.2 }, -- el gran salto
	{ b = B(98.5), fov = 60, offset = { -20, 30, -20 }, blend = 1.5, shake = 0, roll = 0 },
	{ b = B(110.5), fov = 64, offset = { -24, 30, -24 }, blend = 2, shake = 0.25 },
})
L.route()
L.mesas()
L.backdrop()
local Props = LevelProps.bind(L)

----------------------------------------------------------------------
-- La lava, abajo: un río de luz a lo largo de todo el recorrido
----------------------------------------------------------------------

do
	local k = 0
	-- (1ª vuelta en Studio: placas de 70 cada 90 studs a los dos lados, y el
	-- brillo las volvía amarillas: caos. Ahora menos, más pequeñas, de un
	-- lado cada vez y de un coral más hondo, que con el brillo queda coral.)
	walk(150, 0, TOTAL, function(pos, _, t, s)
		k += 1
		for _, sgn in ipairs({ (k % 2 == 0) and 1 or -1 }) do
			local p = pos + DN * (sgn * (70 + (k % 3) * 16))
			local y = L.bandBase(p) - 40
			part({ n = "Lava", p = V(p.X, y, p.Z), s = V(44, 1, 44), r = { 0, 45 + (k % 2) * 20, 0 }, c = mix(s.pal.lava, 0.25, { 150, 40, 60 }), m = "Neon", tr = 0.35,
				a = { Anim = "pulse", At = r3(beat(0)) } })
		end
	end)
	-- brasas que suben de la lava, todo el nivel
	walk(140, 0, TOTAL, function(pos, _, t)
		part({ n = "Brasas", p = V(pos.X, levelAt(t) - 6, pos.Z), s = V(80, 4, 80), c = { 255, 150, 90 }, m = "Neon", tr = 0.35,
			a = { Emit = "embers", At = 0, Duration = r3(beat(END_BEAT)), Rate = 12 } })
	end)
end
lap("lava")

----------------------------------------------------------------------
-- Las terrazas: escenas de basalto que surgen al acercarse
----------------------------------------------------------------------

local function spot(c, size)
	return c + V((rnd() - 0.5) * size * 0.6, 0, (rnd() - 0.5) * size * 0.6)
end
local function vignette(s, c, size, top)
	local pal = s.pal
	-- una grieta de lava en la terraza (una franja de luz)
	if rnd() < 0.5 then
		part({ n = "Grieta", p = V(c.X, top + 0.03, c.Z), s = V(size * 0.7, 0.06, 1.2), r = { 0, math.floor(rnd() * 180), 0 }, c = mix(pal.lava, 0.2, { 150, 40, 60 }), m = "Neon", a = { Anim = "pulse", At = 0 } })
	end
	if s.id == "brasas" or s.id == "lava" then
		Props.decor("pilar_roca", spot(c, size * 0.5), { scale = 1.2 + rnd() * 0.6, tint = pal.rock, tintAmount = 0.5 }, 4)
		for _ = 1, 2 do
			Props.shape("Roca", spot(c, size), Shapes.facetRock(2.5 + rnd() * 2, pal.rock, rnd), 2)
		end
	elseif s.id == "erupcion" then
		Props.decor("estalagmita", spot(c, size * 0.5), { scale = 1.4, tint = pal.rock, tintAmount = 0.5 }, 3)
		Props.shape("Cristal", spot(c, size), Shapes.iceCrystal(5 + rnd() * 4, pal.crystal, rnd), 2)
	elseif s.id == "geiseres" then
		Props.shape("Cristal", spot(c, size), Shapes.iceCrystal(6 + rnd() * 6, pal.crystal, rnd), 3)
	else
		Props.decor("cristales", spot(c, size * 0.5), { scale = 1.3, tint = pal.crystal, tintAmount = 0.4 }, 3)
		Props.shape("Roca", spot(c, size), Shapes.facetRock(2 + rnd() * 2, pal.rock, rnd), 2)
	end
end
do
	L.ambientAnim = L.RISE_NEAR
	local k = 0
	walk(34, 30, TOTAL - 30, function(pos, _, t, s)
		k += 1
		local sgn = (k % 2 == 0) and 1 or -1
		local base = L.bandBase(pos) + DEPTH
		local drops = { -6, -14, -10, -22, -4, -12 }
		for far = 14, 50, 4 do
			local sx, sz = 18 + rnd() * 26, 18 + rnd() * 26
			local size = math.min(sx, sz)
			local c = pos + DN * (sgn * (12 + far + math.max(sx, sz) / 2))
			if L.terraceFits(c, sx, sz, 3) then
				local top = base + drops[1 + (k % #drops)]
				L.terrace(c, sx, sz, top, { cap = mix(s.pal.cap, 0.06), body = s.pal.body })
				-- (en la lava y los géiseres, la mitad laten con el golpe)
				if (s.id == "lava" or s.id == "geiseres") and rnd() < 0.5 then
					L.ambientAnim = { Anim = "pulse", At = r3(beat(s.b0)) }
				end
				vignette(s, c, size, top)
				L.ambientAnim = L.RISE_NEAR
				break
			end
		end
	end)
	L.ambientAnim = nil
end
lap("terrazas")

----------------------------------------------------------------------
-- Los momentos (sus marcas)
----------------------------------------------------------------------

-- LA ERUPCIÓN (41,2-44 s): un volcán grande al fondo que sube y revienta:
-- bolas de lava que salen disparadas, brasas y el cielo que se enciende.
do
	local t = 41.2
	local pos = at(t)
	local head = L.headAt(t)
	local vp = pos + head * 150 + DN * 90
	Props.place("Volcan", vp, L.bandBase(vp) - 50, L.decor("volcan", { seed = 9, scale = 7 }),
		{ Anim = "rise", At = r3(t - 4), Duration = 3, Easing = "out" })
	for k = 1, 9 do
		local q = vp + V((rnd() - 0.5) * 30, 0, (rnd() - 0.5) * 30)
		local up = 60 + rnd() * 50
		part({ n = "Bomba", shape = "Ball", p = V(q.X, L.bandBase(vp) + up, q.Z), s = V(5, 5, 5), c = { 255, 150, 100 }, m = "Neon",
			a = { Anim = "slide", From = { 0, -up + 10, 0 }, At = r3(t + 0.15 * k), Duration = 1.2, Easing = "out" } })
	end
	part({ n = "Erupcion", p = V(vp.X, L.bandBase(vp) + 40, vp.Z), s = V(40, 10, 40), c = { 255, 160, 100 }, m = "Neon", tr = 0.35,
		a = { Emit = "embers", At = r3(t), Duration = 6, Rate = 120 } })
end

-- LOS GÉISERES de luz (56 y 59,6 s, sus "momentos"): columnas de lava que
-- brotan a los lados del camino.
for _, t in ipairs({ 56.0, 59.6 }) do
	local pos = at(t)
	for _, sgn in ipairs({ -1, 1 }) do
		local p = besideRoad(pos, sgn, 6, 0.4)
		if p then
			local y = L.groundTop(p)
			part({ n = "Geiser", p = V(p.X, y + 9, p.Z), s = V(2.4, 18, 2.4), c = { 255, 170, 110 }, m = "Neon", tr = 0.1,
				a = { Anim = "rise", At = r3(t - 0.1), Duration = 0.35, Easing = "back" } })
			part({ n = "Chispas", p = V(p.X, y + 18, p.Z), s = V(4, 2, 4), c = { 255, 220, 160 }, m = "Neon", tr = 0.35, a = { Emit = "sparks", At = r3(t), Duration = 0.8, Rate = 60 } })
		end
	end
end

-- LOS SALTOS: chispas al despegar.
for _, j in ipairs(L.jumps) do
	part({ n = "Chispas", p = V(j.pos.X, levelAt(j.t0) + 1, j.pos.Z), s = V(6, 2, 6), c = { 255, 220, 160 }, m = "Neon", tr = 0.35,
		a = { Emit = "sparks", At = r3(j.t0 - 0.05), Duration = 0.4, Rate = 40 } })
end

-- LA CUMBRE (111-114 s, sus "momentos"): la erupción final, columnas de
-- luz a los dos lados que se encienden una tras otra hasta la meta.
do
	local k = 0
	walk(18, distAtTime(111), TOTAL - 4, function(pos, _, t)
		k += 1
		for _, sgn in ipairs({ -1, 1 }) do
			local p = besideRoad(pos, sgn, 5, 0.3)
			if p and farEnough(p, 2) then
				local y = L.groundTop(p)
				part({ n = "Faro", p = V(p.X, y + 6, p.Z), s = V(1.6, 12, 1.6), c = PAL.cumbre.crystal, m = "Neon", tr = 0.1,
					a = { Anim = "rise", At = r3(111 + k * 0.12), Duration = 0.4, Easing = "back" } })
				take(p, 2)
			end
		end
	end)
end
lap("momentos")

-- PICOS lejanos del color de cada sección.
Props.peaks(80, function(s)
	return { body = mix(s.pal.body, 0.35, s.pal.sky), cap = mix(s.pal.lava, 0.3, { 255, 255, 255 }) }
end)
lap("fondo")

----------------------------------------------------------------------
-- La meta: el túnel de arcos
----------------------------------------------------------------------

L.tunnel({ stone = { 240, 222, 236 }, inner = PAL.cumbre.body, path = CREAM, rim = { 30, 196, 204 }, light = { 255, 200, 150 } })

----------------------------------------------------------------------
-- Lo que se recoge, cámara, cielo
----------------------------------------------------------------------

L.startMarker()
L.diamonds({ B(9), B(21), B(36), B(50), B(60), B(70), B(104), B(112) }) -- + dos en el aire
L.crowns({ B(29), B(66), B(105) }) -- ~26 / 58 / 92 %
L.checkpoint(B(74.4))
L.cameraKeys()
local function sky(t, pal, blend, extra)
	local key = { b = B(t), fog = pal.sky, ambient = mix(pal.sky, 0.3, { 150, 120, 140 }), blend = blend, bloom = 0.4, sat = 0.12 }
	for k, v in pairs(extra or {}) do
		key[k] = v
	end
	return key
end
L.skyKeys({
	sky(-0.2, PAL.brasas, 0.1),
	sky(30, PAL.erupcion, 2),
	sky(41.2, { sky = { 255, 150, 130 } }, 0.6, { bloom = 0.5 }),
	sky(45, PAL.lava, 3),
	sky(75, PAL.geiseres, 3),
	sky(100, PAL.cumbre, 3, { bloom = 0.6 }),
})
lap("marcadores")

----------------------------------------------------------------------
-- Comprobar, % y escribir
----------------------------------------------------------------------

local length = L.verify({ airDiamonds = { L.jumps[1].t0 + 0.2, L.jumps[math.min(6, #L.jumps)].t0 + 0.2 } })
L.percentLabels(length)
L.write({
	name = "La Fragua", length = length, audio = AUDIO, theme = "fragua", world = "primavera",
	order = 4, difficulty = 4,
	subtitle = "El volcán del ocaso a la noche, mapeado a mano",
	credits = "Mapeo: el dueño · Música: \"Powerful Engine\" (APM Music)",
	cover = { x = 30, z = 14, radius = 62 },
	header = {
		"La Fragua — el cuarto nivel del juego (06/11/2026), mapeado por el dueño.",
		"\"Powerful Engine\" (130 BPM). Son DATOS. Lo armó tools/levels/LaFragua.luau.",
	},
})
local _ = { pick, P }
